class_name PcOptik
## Detailreichere Bauteile für den Gaming-PC, alle per Code als ArrayMesh gebaut: Lüfterrotor mit gewölbten
## Sichelblättern, 120-mm-Lüfterrahmen mit runder Öffnung, Lamellenpakete (Kühler, Grafikkarte, Spannungswandler)
## und Heatpipes. Ein Lamellenpaket ist ein einziges Mesh (ein Draw-Call), damit der Compatibility-Renderer
## nicht leidet. Koordinaten: Meter, lokale Achsen des Aufrufers; Rotor und Rahmen drehen um ihre lokale Z-Achse.

const ALU := Color(0.6, 0.62, 0.64)
const KUPFER := Color(0.78, 0.45, 0.28)
const NICKEL := Color(0.82, 0.82, 0.8)
const SCHWARZ := Color(0.07, 0.07, 0.08)


## Lüfterrotor: Nabe und `anzahl` gewölbte, angestellte Blätter in der XY-Ebene (Drehachse Z).
## Liefert den Knoten, den der Aufrufer zum Drehen benutzt.
static func rotor(parent: Node3D, pos: Vector3, b: Basis, r: float, anzahl: int = 7, farbe: Color = Color(0.16, 0.16, 0.18), steigung: float = 0.22) -> Node3D:
	var hub := Node3D.new()
	hub.transform = Transform3D(b, pos)
	parent.add_child(hub)
	var nabe := Build.cylinder(hub, r * 0.32, r * steigung * 0.55, Vector3.ZERO, Color(0.2, 0.2, 0.22), true)
	nabe.name = "Nabe"
	# Aufkleber auf der Nabe (heller Ring), sieht man beim Drehen
	Build.cylinder(hub, r * 0.2, 0.0004, Vector3(0, 0, -r * steigung * 0.28), Color(0.55, 0.56, 0.6), true)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r0 := r * 0.3
	var nr := 6
	var nc := 4
	for k in anzahl:
		var basis_w := k * TAU / anzahl
		var punkte: Array = []
		for i in nr + 1:
			var t := float(i) / nr
			var rad := lerpf(r0, r * 0.97, t)
			var mitte := basis_w + 0.55 * t * t   # Sichel: Blatt läuft nach außen nach hinten
			var breite := lerpf(0.42, 0.62, t) * TAU / anzahl
			var reihe: Array = []
			for j in nc + 1:
				var u := float(j) / nc - 0.5
				var w := mitte + u * breite
				# Anstellwinkel: Vorderkante vorn, Hinterkante hinten, leicht gewölbt
				var z := -u * r * steigung * (1.0 - 0.3 * t) + (0.25 - u * u) * r * steigung * 0.27
				reihe.append(Vector3(cos(w) * rad, sin(w) * rad, z))
			punkte.append(reihe)
		for i in nr:
			for j in nc:
				var a: Vector3 = punkte[i][j]
				var b1: Vector3 = punkte[i + 1][j]
				var c: Vector3 = punkte[i + 1][j + 1]
				var d: Vector3 = punkte[i][j + 1]
				_quad(st, a, b1, c, d)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat(farbe, true, 0.55)
	hub.add_child(mi)
	return hub


## Quadratischer Lüfterrahmen (Kantenlänge a, Tiefe t) mit runder Öffnung (Radius r_loch), Schraublöchern
## und vier Streben mit Motorhalter auf der Rückseite (+Z).
static func rahmen(parent: Node3D, pos: Vector3, b: Basis, a: float, r_loch: float, t: float, farbe: Color = SCHWARZ) -> Node3D:
	var n := Node3D.new()
	n.transform = Transform3D(b, pos)
	parent.add_child(n)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 48
	var h := a / 2
	for i in seg:
		var w0 := TAU * i / seg
		var w1 := TAU * (i + 1) / seg
		var i0 := Vector2(cos(w0), sin(w0)) * r_loch
		var i1 := Vector2(cos(w1), sin(w1)) * r_loch
		var o0 := _quadrat(w0, h)
		var o1 := _quadrat(w1, h)
		for z in [-t / 2, t / 2]:
			var v := [Vector3(i0.x, i0.y, z), Vector3(o0.x, o0.y, z), Vector3(o1.x, o1.y, z), Vector3(i1.x, i1.y, z)]
			if z > 0:
				v.reverse()
			_quad(st, v[0], v[1], v[2], v[3])
		# Innenwand der Öffnung
		_quad(st, Vector3(i0.x, i0.y, t / 2), Vector3(i0.x, i0.y, -t / 2), Vector3(i1.x, i1.y, -t / 2), Vector3(i1.x, i1.y, t / 2))
	# Außenseiten
	var ecken := [Vector2(h, h), Vector2(-h, h), Vector2(-h, -h), Vector2(h, -h)]
	for i in 4:
		var e0: Vector2 = ecken[i]
		var e1: Vector2 = ecken[(i + 1) % 4]
		_quad(st, Vector3(e0.x, e0.y, -t / 2), Vector3(e0.x, e0.y, t / 2), Vector3(e1.x, e1.y, t / 2), Vector3(e1.x, e1.y, -t / 2))
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat(farbe, true, 0.7)
	n.add_child(mi)
	# Schraublöcher in den Ecken (dunkle Scheiben vorn)
	for e in ecken:
		Build.cylinder(n, a * 0.028, 0.0006, Vector3(e.x * 0.87, e.y * 0.87, -t / 2 - 0.0002), Color(0.02, 0.02, 0.02), true)
	# Streben und Motorhalter hinten
	for i in 4:
		var w := PI / 4 + i * PI / 2
		var s := Build.box(n, Vector3(r_loch * 0.75, a * 0.035, t * 0.18), Vector3(cos(w), sin(w), 0) * r_loch * 0.6 + Vector3(0, 0, t * 0.4), farbe)
		s.rotation.z = w
	Build.cylinder(n, r_loch * 0.33, t * 0.18, Vector3(0, 0, t * 0.4), farbe, true)
	return n


## Lamellenpaket: `anzahl` dünne Platten, gestapelt entlang der lokalen Achse `achse` (0 = X, 1 = Y, 2 = Z) über die
## Länge `groesse[achse]`. Ein Mesh.
static func lamellen(parent: Node3D, pos: Vector3, groesse: Vector3, achse: int, anzahl: int, farbe: Color = ALU, dicke: float = 0.0004) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var laenge: float = groesse[achse]
	for i in anzahl:
		var mitte := Vector3.ZERO
		mitte[achse] = -laenge / 2 + laenge * (i + 0.5) / anzahl
		var g := groesse
		g[achse] = dicke
		_quader(st, mitte, g)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat(farbe, false, 0.35, 0.6)
	mi.position = pos
	parent.add_child(mi)
	return mi


## Wabengitter: dunkle Sechsecke (Radius r) auf der Fläche `groesse` in der XY-Ebene, Blick nach +Z. Ein Mesh.
static func waben(parent: Node3D, pos: Vector3, groesse: Vector2, r: float, farbe: Color = Color(0.02, 0.02, 0.025)) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.BACK)
	var dx := r * 2.0
	var dy := r * 1.75
	var zeilen := int(groesse.y / dy)
	var spalten := int(groesse.x / dx)
	for j in zeilen:
		for i in spalten - (j % 2):
			var m := Vector3(-groesse.x / 2 + dx * (i + 0.5 + 0.5 * (j % 2)), -groesse.y / 2 + dy * (j + 0.5), 0)
			for k in 6:
				var w0 := PI / 6 + k * PI / 3
				var w1 := w0 + PI / 3
				# Uhrzeigersinn von vorn = Vorderseite in Godot
				st.add_vertex(m)
				st.add_vertex(m + Vector3(cos(w1), sin(w1), 0) * r * 0.86)
				st.add_vertex(m + Vector3(cos(w0), sin(w0), 0) * r * 0.86)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat(farbe, false, 0.9)
	mi.position = pos
	parent.add_child(mi)
	return mi


## Heatpipe als Zylinder entlang der lokalen X-Achse von x0 bis x1.
static func heatpipe(parent: Node3D, x0: float, x1: float, y: float, z: float, r: float = 0.003) -> MeshInstance3D:
	var p := Build.cylinder(parent, r, absf(x1 - x0), Vector3((x0 + x1) / 2, y, z), KUPFER)
	p.rotation_degrees.z = 90
	p.material_override = _mat(KUPFER, false, 0.3, 0.8)
	return p


## Material mit Rauheit/Metall; doppelseitig für dünne Flächen.
static func _mat(c: Color, doppelseitig: bool, rauheit: float, metall: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rauheit
	m.metallic = metall
	if doppelseitig:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Punkt auf dem Rand eines Quadrats (halbe Kante h) in Richtung w.
static func _quadrat(w: float, h: float) -> Vector2:
	var d := Vector2(cos(w), sin(w))
	return d * (h / maxf(absf(d.x), absf(d.y)))


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for v in [a, c, b, a, d, c]:
		st.add_vertex(v)


static func _quader(st: SurfaceTool, m: Vector3, g: Vector3) -> void:
	var h := g / 2
	var p := func(x: float, y: float, z: float) -> Vector3: return m + Vector3(x * h.x, y * h.y, z * h.z)
	_quad(st, p.call(-1, -1, 1), p.call(1, -1, 1), p.call(1, 1, 1), p.call(-1, 1, 1))
	_quad(st, p.call(1, -1, -1), p.call(-1, -1, -1), p.call(-1, 1, -1), p.call(1, 1, -1))
	_quad(st, p.call(1, -1, 1), p.call(1, -1, -1), p.call(1, 1, -1), p.call(1, 1, 1))
	_quad(st, p.call(-1, -1, -1), p.call(-1, -1, 1), p.call(-1, 1, 1), p.call(-1, 1, -1))
	_quad(st, p.call(-1, 1, 1), p.call(1, 1, 1), p.call(1, 1, -1), p.call(-1, 1, -1))
	_quad(st, p.call(-1, -1, -1), p.call(1, -1, -1), p.call(1, -1, 1), p.call(-1, -1, 1))
