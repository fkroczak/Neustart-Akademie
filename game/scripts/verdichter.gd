class_name Verdichter
extends RefCounted
## Fasst statische Einzel-Meshes nach dem Aufbau der Szene zu wenigen großen Meshes zusammen (Static Batching).
## Der Compatibility-Renderer zeichnet jedes MeshInstance3D einzeln (und je Schattenlicht noch einmal); die
## Werkstatt besteht aus Tausenden kleiner Boxen. Gleich aussehende Materialien (nur die Farbe unterscheidet
## sich) werden dabei zu einem Material mit Vertexfarben, die Farbe wandert in die Eckpunkte.
##
## Zwei Arten:
## - Welt: unbewegliche Kulisse (Raum, Ladenfront, Außenbereich, Werkbank-Korpus, Serverschrank) in Zellen
##   von ZELLE Metern, damit Frustum-Culling weiter greift. Die zusammengefassten Meshes hängen unter dem
##   Knoten "Verdichtet" der Hauptszene (Weltkoordinaten, Raum wie in main.gd).
## - Baugruppe: alle Teile einer Buchse (Port) oder eines Steckers (Plug) werden zu einem Mesh im lokalen
##   Koordinatensystem der Baugruppe (Kind der Baugruppe, wandert also mit).
##
## Nicht angefasst wird alles, was sich ändern kann: Knoten mit eigenem Skript (Geräte, Clickables, Schubladen)
## samt Unterbaum, Gruppen, die ein Skript enthalten (z. B. Schranktür am Scharnier), Knoten, auf die ein
## Skript per Variable, Array, Dictionary oder Meta verweist (LEDs, Hervorhebungen, Werkzeugwand), versteckte
## Knoten, transparente, leuchtende und texturierte Materialien. Die Originale werden entfernt; Kollisionen
## (StaticBody3D/CollisionShape3D) bleiben unverändert stehen.

const ZELLE := 4.0
## Klassen, deren Unterbau als unbewegliche Kulisse gilt (Wurzeln der Welt-Verdichtung)
const WELT_KLASSEN := ["Ladenfront", "Aussenbereich", "Workbench", "Kabelkanal", "ServerRack", "WerkstattShop"]

static var _vc_mats := {}
static var _standard: StandardMaterial3D = null
## Zähler der letzten Verdichtung (für Messung und Tests)
static var statistik := {}


## Verdichtet die fertig aufgebaute Hauptszene.
static func szene(main: Node3D) -> void:
	var t0 := Time.get_ticks_msec()
	statistik = {"vorher": 0, "welt": 0, "baugruppen": 0, "meshes_neu": 0}
	var refs := _referenzen(main.get_tree().root)
	# Baugruppen zuerst: Ports und Stecker überall, auch in Geräten (sie bewegen sich nur als Ganzes)
	for n in main.get_tree().get_nodes_in_group("ports") + main.get_tree().get_nodes_in_group("plugs"):
		if n is Node3D and n.is_inside_tree():
			_baugruppe(n, refs, true)
	# Welt: direkte Kulisse der Hauptszene und die Kulissenklassen
	var ziel := Node3D.new()
	ziel.name = "Verdichtet"
	var gruppen := {}
	var weg: Array[Node] = []
	_sammeln(main, main, refs, gruppen, weg, true)
	for c in main.get_children():
		if _ist_kulisse(c):
			_sammeln(c, main, refs, gruppen, weg, true)
			# Werkbank: eine Ebene tiefer liegen weitere Kulissen (Kabelkanal)
			for k in c.get_children():
				if _ist_kulisse(k):
					_sammeln(k, main, refs, gruppen, weg, true)
	_entfernen(weg)
	statistik["welt"] = weg.size()
	main.add_child(ziel)
	for key in gruppen:
		var mi := _bauen(gruppen[key])
		mi.name = "Zelle"
		ziel.add_child(mi)
		statistik["meshes_neu"] += 1
	statistik["ms"] = Time.get_ticks_msec() - t0


## Verdichtet ein frisch gebautes Modell ohne bewegliche Teile (z. B. Tastatur aus PeripherieModell) in
## seinem eigenen Koordinatensystem. Für Modelle, die erst nach dem Szenenaufbau entstehen.
static func modell(n: Node3D) -> void:
	if not statistik.has("meshes_neu"):
		statistik = {"vorher": 0, "welt": 0, "baugruppen": 0, "meshes_neu": 0}
	_baugruppe(n, {}, false)


# ---------------------------------------------------------------- Sammeln

## Ein Teil: Mesh-Fläche mit Transformation relativ zum Ziel und Farbe.
## gruppen[key] = {"mat": Material, "schatten": int, "layers": int, "teile": [[Mesh, Fläche, Transform3D, Color]]}

static func _ist_kulisse(n: Node) -> bool:
	return n.get_script() != null and WELT_KLASSEN.has((n.get_script() as Script).get_global_name())


static func _baugruppe(wurzel: Node3D, refs: Dictionary, streng: bool) -> void:
	var gruppen := {}
	var weg: Array[Node] = []
	_sammeln(wurzel, wurzel, refs, gruppen, weg, false, streng)
	if weg.size() < 2:
		return   # einzelnes Mesh: nichts zu gewinnen, Original bleibt
	_entfernen(weg)
	for key in gruppen:
		var mi := _bauen(gruppen[key])
		mi.name = "Verdichtet"
		# Kleinteile (Buchse, Stecker) aus der Ferne nicht zeichnen; ihr Schatten wäre nur wenige Pixel groß
		var groesse := mi.mesh.get_aabb().get_longest_axis_size()
		mi.visibility_range_end = Build.sichtweite(groesse)
		if groesse < 0.05:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wurzel.add_child(mi)
		statistik["meshes_neu"] += 1
	statistik["baugruppen"] += 1


## Sucht unter n verdichtbare Meshes; Transformationen relativ zu bezug, welt = nach Zellen aufteilen.
## streng: Knoten mit Meta auslassen (andere Skripte finden sie darüber wieder).
static func _sammeln(n: Node, bezug: Node3D, refs: Dictionary, gruppen: Dictionary, weg: Array[Node], welt: bool, streng := true) -> void:
	for c in n.get_children():
		if not (c is Node3D):
			continue
		if c.get_script() != null or refs.has(c.get_instance_id()) or not (c as Node3D).visible:
			continue
		if streng and c.get_meta_list().size() > 0:
			continue
		if c is MeshInstance3D and _mesh_aufnehmen(c, _relativ(c, bezug), gruppen, welt):
			weg.append(c)
		if c.get_child_count() > 0 and not _hat_skript_darunter(c):
			_sammeln(c, bezug, refs, gruppen, weg, welt, streng)


static func _entfernen(weg: Array[Node]) -> void:
	for mi in weg:
		mi.get_parent().remove_child(mi)
		mi.queue_free()


## Transformation von n relativ zum Vorfahren bis (über die lokalen Transformationen, ohne globale Werte).
static func _relativ(n: Node3D, bis: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var a: Node = n
	while a != bis and a != null:
		if a is Node3D:
			t = (a as Node3D).transform * t
		a = a.get_parent()
	return t


static func _hat_skript_darunter(n: Node) -> bool:
	for c in n.get_children():
		if c.get_script() != null or _hat_skript_darunter(c):
			return true
	return false


## Nimmt ein MeshInstance3D auf, wenn alle Flächen verdichtbar sind (das Original entfernt der Aufrufer).
static func _mesh_aufnehmen(mi: MeshInstance3D, xf: Transform3D, gruppen: Dictionary, welt: bool) -> bool:
	var mesh := mi.mesh
	if mesh == null or mesh.get_surface_count() == 0 or mi.skin != null or mi.material_overlay != null:
		return false
	if mi.visibility_range_end > 0.0 or mi.transparency > 0.0 or mi.get_child_count() > 0:
		return false
	var flaechen := []
	for s in mesh.get_surface_count():
		if mesh is ArrayMesh and (mesh as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
			return false
		var m: Material = mi.material_override
		if m == null:
			m = mi.get_surface_override_material(s)
		if m == null:
			m = mesh.surface_get_material(s)
		var vc := _vc_material(m, Grafik.ist_metall((m as StandardMaterial3D).albedo_color) if m is StandardMaterial3D else false)
		if vc == null:
			return false
		flaechen.append([s, vc, (m as StandardMaterial3D).albedo_color])
	statistik["vorher"] += 1
	for f in flaechen:
		var key := "%d|%d|%d" % [(f[1] as Material).get_instance_id(), mi.cast_shadow, mi.layers]
		if welt:
			var p := xf * mesh.get_aabb().get_center()
			key += "|%d|%d" % [floori(p.x / ZELLE), floori(p.z / ZELLE)]
		if not gruppen.has(key):
			gruppen[key] = {"mat": f[1], "schatten": mi.cast_shadow, "layers": mi.layers, "teile": []}
		gruppen[key]["teile"].append([mesh, f[0], xf, f[2]])
	return true


# ---------------------------------------------------------------- Materialien

## Vertexfarben-Material, das dieselbe Oberfläche wie m beschreibt (nur die Albedo-Farbe fehlt), sonst null.
## metall: eigenes Material mit Meta "metall", das Grafik ab Mittel metallisch macht.
static func _vc_material(m: Material, metall := false) -> StandardMaterial3D:
	if not (m is StandardMaterial3D):
		return null
	var s := m as StandardMaterial3D
	if s.next_pass != null or s.render_priority != 0 or s.albedo_color.a < 1.0:
		return null
	if s.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or s.shading_mode != BaseMaterial3D.SHADING_MODE_PER_PIXEL:
		return null
	if s.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED or s.grow or s.uv1_triplanar or s.no_depth_test:
		return null
	if s.vertex_color_use_as_albedo:
		return null
	for i in BaseMaterial3D.TEXTURE_MAX:
		if s.get_texture(i) != null:
			return null
	for i in BaseMaterial3D.FEATURE_MAX:
		if s.get_feature(i):
			return null
	if _standard == null:
		_standard = StandardMaterial3D.new()
	for i in BaseMaterial3D.FLAG_MAX:
		if s.get_flag(i) != _standard.get_flag(i):
			return null
	var key := "%.3f|%.3f|%.3f|%d|%d|%d|%s" % [s.roughness, s.metallic, s.metallic_specular, s.cull_mode, s.diffuse_mode, s.specular_mode, metall]
	if _vc_mats.has(key):
		return _vc_mats[key]
	var vc := StandardMaterial3D.new()
	vc.vertex_color_use_as_albedo = true
	vc.vertex_color_is_srgb = true   # Vertexfarben bleiben wie albedo_color in sRGB
	vc.albedo_color = Color.WHITE
	vc.roughness = s.roughness
	vc.metallic = s.metallic
	vc.metallic_specular = s.metallic_specular
	vc.cull_mode = s.cull_mode
	vc.diffuse_mode = s.diffuse_mode
	vc.specular_mode = s.specular_mode
	if metall:
		vc.set_meta("metall", true)
	_vc_mats[key] = vc
	return vc


# ---------------------------------------------------------------- Bauen

static func _bauen(g: Dictionary) -> MeshInstance3D:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var farben := PackedColorArray()
	var idx := PackedInt32Array()
	for t in g["teile"]:
		var mesh: Mesh = t[0]
		var arr := mesh.surface_get_arrays(t[1])
		var xf: Transform3D = t[2]
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var basis_n := Transform3D(xf.basis.inverse().transposed(), Vector3.ZERO)
		var nrm = arr[Mesh.ARRAY_NORMAL]
		var start := verts.size()
		verts.append_array(xf * v)
		if nrm is PackedVector3Array and (nrm as PackedVector3Array).size() == v.size():
			norms.append_array(basis_n * (nrm as PackedVector3Array))
		else:
			var leer := PackedVector3Array()
			leer.resize(v.size())
			leer.fill(Vector3.UP)
			norms.append_array(leer)
		var f := PackedColorArray()
		f.resize(v.size())
		f.fill(t[3])
		farben.append_array(f)
		var spiegel := xf.basis.determinant() < 0.0
		var ix = arr[Mesh.ARRAY_INDEX]
		if not (ix is PackedInt32Array) or (ix as PackedInt32Array).is_empty():
			ix = PackedInt32Array(range(v.size()))
		var ii: PackedInt32Array = ix
		var neu := PackedInt32Array()
		neu.resize(ii.size())
		for k in range(0, ii.size() - 2, 3):
			neu[k] = ii[k] + start
			if spiegel:
				neu[k + 1] = ii[k + 2] + start
				neu[k + 2] = ii[k + 1] + start
			else:
				neu[k + 1] = ii[k + 1] + start
				neu[k + 2] = ii[k + 2] + start
		idx.append_array(neu)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = verts
	a[Mesh.ARRAY_NORMAL] = norms
	a[Mesh.ARRAY_COLOR] = farben
	a[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	am.surface_set_material(0, g["mat"])
	var mi := MeshInstance3D.new()
	mi.mesh = am
	mi.cast_shadow = g["schatten"]
	mi.layers = g["layers"]
	return mi


# ---------------------------------------------------------------- Verweise

## Instanz-IDs aller Knoten, auf die ein Skript verweist (Variablen, Arrays, Dictionaries, Meta).
static func _referenzen(root: Node) -> Dictionary:
	var out := {}
	var stapel: Array[Node] = [root]
	while not stapel.is_empty():
		var n: Node = stapel.pop_back()
		stapel.append_array(n.get_children())
		if n.get_script() != null:
			for p in n.get_property_list():
				if p["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
					_merken(n.get(p["name"]), out, 0)
		for k in n.get_meta_list():
			_merken(n.get_meta(k), out, 0)
	return out


static func _merken(v: Variant, out: Dictionary, tiefe: int) -> void:
	if v is Node:
		out[(v as Node).get_instance_id()] = true
	elif tiefe < 3 and v is Array:
		for e in v:
			_merken(e, out, tiefe + 1)
	elif tiefe < 3 and v is Dictionary:
		for k in v:
			_merken(k, out, tiefe + 1)
			_merken(v[k], out, tiefe + 1)
