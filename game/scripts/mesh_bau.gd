class_name MeshBau
extends RefCounted
## Sammelt viele kleine Quader, Zylinder und Profile und liefert daraus EIN Mesh mit Vertexfarben: eine Oberfläche
## für matte Teile, eine für blankes Metall. So kostet ein Bauteil mit hunderten Details nur ein bis zwei
## Zeichenaufrufe. `verschmelzen()` fasst außerdem fertige, einfarbige Meshes unter einem Knoten zusammen.
## Koordinaten: Meter, lokale Achsen des Aufrufers.

static var _mat_matt: StandardMaterial3D
static var _mat_metall: StandardMaterial3D
static var _fertige := {}

## Je Oberfläche: Punkte, Normalen, Farben (0 = matt, 1 = Metall)
var _p := [PackedVector3Array(), PackedVector3Array()]
var _n := [PackedVector3Array(), PackedVector3Array()]
var _c := [PackedColorArray(), PackedColorArray()]


## Dreieck mit gemeinsamer Normale; die Umlaufrichtung richtet sich nach der Normale (Vorderseite in Godot: im
## Uhrzeigersinn von außen gesehen).
func dreieck(a: Vector3, b: Vector3, c: Vector3, normale: Vector3, farbe: Color, metall := false) -> void:
	var k := 1 if metall else 0
	if (b - a).cross(c - a).dot(normale) > 0.0:
		var t := b
		b = c
		c = t
	for v in [a, b, c]:
		_p[k].append(v)
		_n[k].append(normale)
		_c[k].append(farbe)


func viereck(a: Vector3, b: Vector3, c: Vector3, d: Vector3, normale: Vector3, farbe: Color, metall := false) -> void:
	dreieck(a, b, c, normale, farbe, metall)
	dreieck(a, c, d, normale, farbe, metall)


## Quader um `m` mit Kantenlängen `g`, optional gedreht.
func quader(m: Vector3, g: Vector3, farbe: Color, metall := false, b := Basis.IDENTITY) -> void:
	for achse in 3:
		var u := (achse + 1) % 3
		var v := (achse + 2) % 3
		for s in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[achse] = s
			var e: Array[Vector3] = []
			for w in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				var q := Vector3.ZERO
				q[achse] = s * g[achse] / 2
				q[u] = w[0] * g[u] / 2
				q[v] = w[1] * g[v] / 2
				e.append(m + b * q)
			viereck(e[0], e[1], e[2], e[3], b * n, farbe, metall)


## Zylinder um `m` entlang der Achse 0 = X, 1 = Y, 2 = Z; `deckel` färbt die Stirnflächen.
func zylinder(m: Vector3, achse: int, r: float, h: float, farbe: Color, metall := false, seg := 12, deckel: Variant = null) -> void:
	var u := (achse + 1) % 3
	var v := (achse + 2) % 3
	var d: Color = farbe if deckel == null else deckel
	for i in seg:
		var r0 := Vector3.ZERO
		var r1 := Vector3.ZERO
		r0[u] = cos(TAU * i / seg)
		r0[v] = sin(TAU * i / seg)
		r1[u] = cos(TAU * (i + 1) / seg)
		r1[v] = sin(TAU * (i + 1) / seg)
		var hv := Vector3.ZERO
		hv[achse] = h / 2
		viereck(m + r0 * r - hv, m + r1 * r - hv, m + r1 * r + hv, m + r0 * r + hv, (r0 + r1).normalized(), farbe, metall)
		for s in [-1.0, 1.0]:
			dreieck(m + hv * s, m + r0 * r + hv * s, m + r1 * r + hv * s, hv.normalized() * s, d, metall)


## Konvexer Umriss (Punkte in der Ebene senkrecht zu `achse`, Reihenfolge der beiden übrigen Achsen X, Y, Z),
## ausgezogen von a bis b.
func profil(umriss: PackedVector2Array, achse: int, a: float, b: float, farbe: Color, metall := false) -> void:
	var u := 1 if achse == 0 else 0
	var v := 1 if achse == 2 else 2
	var mitte := Vector2.ZERO
	for q in umriss:
		mitte += q / umriss.size()
	var pkt := func(q: Vector2, t: float) -> Vector3:
		var w := Vector3.ZERO
		w[u] = q.x
		w[v] = q.y
		w[achse] = t
		return w
	for i in umriss.size():
		var q0 := umriss[i]
		var q1 := umriss[(i + 1) % umriss.size()]
		var quer := (q1 - q0).orthogonal().normalized()
		if quer.dot((q0 + q1) / 2 - mitte) < 0.0:
			quer = -quer
		viereck(pkt.call(q0, a), pkt.call(q1, a), pkt.call(q1, b), pkt.call(q0, b), pkt.call(quer, 0.0), farbe, metall)
		for s in [[a, -1.0], [b, 1.0]]:
			dreieck(pkt.call(mitte, s[0]), pkt.call(q0, s[0]), pkt.call(q1, s[0]), pkt.call(Vector2.ZERO, s[1]), farbe, metall)


## Kreuzschlitzschraube: Linsenkopf mit dunklem Kreuz, Kopf zeigt entlang `achse` in Richtung `s`.
func schraube(m: Vector3, achse: int, s: float, r: float) -> void:
	var a := Vector3.ZERO
	a[achse] = s
	zylinder(m + a * r * 0.25, achse, r, r * 0.5, Color(0.6, 0.61, 0.64), true, 14)
	for i in 2:
		var g := Vector3.ONE * r * 0.24
		g[(achse + 1 + i) % 3] = r * 1.15
		g[achse] = r * 0.08
		quader(m + a * r * 0.52, g, Color(0.05, 0.05, 0.055))


## Hängt ein bereits gebautes Mesh gleichen Namens an `parent` (jeder PC sieht gleich aus, gebaut wird nur einmal).
static func vorhanden(parent: Node3D, name: String) -> MeshInstance3D:
	if not _fertige.has(name):
		return null
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = _fertige[name]
	parent.add_child(mi)
	return mi


## Baut das Mesh, merkt es sich unter `name` für weitere Geräte und hängt es an `parent`.
func fertig(parent: Node3D, name := "Details") -> MeshInstance3D:
	var am := ArrayMesh.new()
	for k in 2:
		if _p[k].is_empty():
			continue
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = _p[k]
		arr[Mesh.ARRAY_NORMAL] = _n[k]
		arr[Mesh.ARRAY_COLOR] = _c[k]
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		am.surface_set_material(am.get_surface_count() - 1, _material(k == 1))
	_fertige[name] = am
	return vorhanden(parent, name)


static func _material(metall: bool) -> StandardMaterial3D:
	if _mat_matt == null:
		_mat_matt = StandardMaterial3D.new()
		_mat_matt.roughness = 0.65
		_mat_metall = StandardMaterial3D.new()
		_mat_metall.roughness = 0.35
		_mat_metall.metallic = 0.6
		for m in [_mat_matt, _mat_metall]:
			m.vertex_color_use_as_albedo = true
			m.vertex_color_is_srgb = true
	return _mat_metall if metall else _mat_matt


## Fasst alle einfarbigen, undurchsichtigen Meshes unter `wurzel` zu einem Mesh zusammen (gleiche Rauheit und gleiches
## Metall = eine Oberfläche). Nur für Teile verwenden, die sich gegeneinander nie bewegen, umfärben oder ausblenden.
## Beschriftungen, durchsichtige, leuchtende und texturierte Flächen sowie Knoten mit Skript bleiben, wie sie sind.
static func verschmelzen(wurzel: Node3D) -> void:
	var gruppen := {}
	_sammeln(wurzel, Transform3D.IDENTITY, gruppen)
	if gruppen.is_empty():
		return
	var am := ArrayMesh.new()
	for k in gruppen:
		var g: Dictionary = gruppen[k]
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = g["p"]
		arr[Mesh.ARRAY_NORMAL] = g["n"]
		arr[Mesh.ARRAY_COLOR] = g["c"]
		arr[Mesh.ARRAY_INDEX] = g["i"]
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = g["mat"].roughness
		m.metallic = g["mat"].metallic
		m.cull_mode = g["mat"].cull_mode
		am.surface_set_material(am.get_surface_count() - 1, m)
	var mi := MeshInstance3D.new()
	mi.name = "Verschmolzen"
	mi.mesh = am
	wurzel.add_child(mi)


static func _sammeln(k: Node, t: Transform3D, gruppen: Dictionary) -> void:
	for c in k.get_children():
		if not c is Node3D or c.get_script() != null or not c.visible:
			continue
		var ct: Transform3D = t * (c as Node3D).transform
		_sammeln(c, ct, gruppen)
		if c is MeshInstance3D and _aufnehmen(c, ct, gruppen):
			if c.get_child_count() == 0:
				k.remove_child(c)
				c.free()
			else:
				(c as MeshInstance3D).mesh = null   # trägt noch Beschriftungen


static func _aufnehmen(mi: MeshInstance3D, t: Transform3D, gruppen: Dictionary) -> bool:
	if mi.mesh == null:
		return false
	var mats: Array = []
	for s in mi.mesh.get_surface_count():
		var m: Material = mi.get_active_material(s)
		if not m is StandardMaterial3D or m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or m.emission_enabled \
				or m.albedo_texture != null or m.shading_mode != BaseMaterial3D.SHADING_MODE_PER_PIXEL or m.no_depth_test:
			return false
		mats.append(m)
	var nb := t.basis.orthonormalized()   # alle Bauteile sind höchstens gleichmäßig skaliert
	for s in mats.size():
		var m: StandardMaterial3D = mats[s]
		var key := "%.2f_%.2f_%d" % [m.roughness, m.metallic, m.cull_mode]
		if not gruppen.has(key):
			gruppen[key] = {"p": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "i": PackedInt32Array(), "mat": m}
		var g: Dictionary = gruppen[key]
		var arr := mi.mesh.surface_get_arrays(s)
		var pv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var nv: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var cv: Variant = arr[Mesh.ARRAY_COLOR] if m.vertex_color_use_as_albedo else null
		var start: int = g["p"].size()
		g["p"].append_array(t * pv)
		g["n"].append_array(Transform3D(nb, Vector3.ZERO) * nv)
		if cv == null:
			cv = PackedColorArray()
			cv.resize(pv.size())
			cv.fill(m.albedo_color)
		g["c"].append_array(cv)
		if arr[Mesh.ARRAY_INDEX] == null:
			for i in pv.size():
				g["i"].append(start + i)
		else:
			for i in arr[Mesh.ARRAY_INDEX]:
				g["i"].append(start + i)
	return true
