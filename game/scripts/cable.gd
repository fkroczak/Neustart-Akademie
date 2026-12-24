class_name Cable
extends Node3D
## Kabel zwischen zwei Enden als ruhige, durchhängende Kurve.
## Die Kurve verlässt jeden Stecker in Steckrichtung, hängt je nach Kabellänge durch,
## liegt auf Tisch/Tresen auf und folgt Bewegungen weich (kein Zappeln).
## Ende B kann ein Stecker oder ein fester Punkt am Gerät sein (Tastatur, Maus).
## Gezeichnet wird ein einziger durchgehender Schlauch (ein Mesh, RINGSEITEN Ecken je Ring), der nur neu
## gebaut wird, wenn sich die Kurve bewegt; ruhende Kabel kosten keine Rechenzeit.

const FOLLOW := 14.0    ## Nachführgeschwindigkeit (höher = direkter)

var kind := ""          ## "power", "video" oder "usb"
var color := Color.BLACK
var radius := 0.0035
var length := 1.5
var seg_count := 24
const RINGSEITEN := 8
var plug_a = null
var plug_b = null
var fixed_b: Node3D = null
## Netzwerkkabel: unterbrochene Adern 1–8 (z. B. gequetscht). Gigabit braucht alle vier Paare; fehlt Paar 4/5
## oder 7/8, handeln die Netzwerkkarten nur 100 Mbit/s aus (Downshift), fehlt 1/2 oder 3/6, gibt es keinen Link.
var adern_offen: Array = []

var _pts := PackedVector3Array()
var _mi: MeshInstance3D = null
var _mesh: ArrayMesh = null
## Lage der Enden im letzten Bild und ob die Kurve zur Ruhe gekommen ist
var _ende_alt := PackedVector3Array()
var _ruhig := false


func setup(kind_: String, color_: Color, length_: float, radius_ := 0.0035) -> Cable:
	kind = kind_
	color = color_
	length = length_
	radius = radius_
	return self


func _ready() -> void:
	_mesh = ArrayMesh.new()
	_mi = MeshInstance3D.new()
	_mi.mesh = _mesh
	_mi.material_override = Build.mat(color)
	add_child(_mi)


func add_plug(conn: String, lbl: String, col: Color, rest: Transform3D) -> Plug:
	var p := Plug.new()
	add_child(p)
	p.setup(self, conn, lbl, col)
	p.set_rest(rest)
	p.global_transform = p.rest_xform
	if plug_a == null:
		plug_a = p
	else:
		plug_b = p
	return p


func other(p) -> Variant:
	return plug_b if p == plug_a else plug_a


static func _bezier(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var u := 1.0 - t
	return p0 * (u * u * u) + p1 * (3.0 * u * u * t) + p2 * (3.0 * u * t * t) + p3 * (t * t * t)


func _process(delta: float) -> void:
	if plug_a == null or (plug_b == null and fixed_b == null):
		return
	var a: Vector3 = plug_a.cable_point()
	var da: Vector3 = plug_a.cable_dir()
	var b: Vector3
	var db: Vector3
	if plug_b:
		b = plug_b.cable_point()
		db = plug_b.cable_dir()
	else:
		b = fixed_b.global_position
		db = fixed_b.global_transform.basis.z.normalized()
	var ende := PackedVector3Array([a, da, b, db, global_position])
	if _ruhig and ende == _ende_alt:
		return
	_ende_alt = ende
	var d := a.distance_to(b)
	var slack := maxf(0.0, length - d)
	var sag := minf(slack * 0.45, 0.7)
	var lead := clampf(d * 0.3, 0.04, 0.22)
	var c1 := a + da * lead
	var c2 := b + db * lead
	var n := seg_count
	var first := _pts.size() != n + 1
	if first:
		_pts.resize(n + 1)
	var k := 1.0 - exp(-delta * FOLLOW)
	var bewegung := 0.0
	for i in n + 1:
		var t := float(i) / n
		var base := _bezier(a, c1, c2, b, t)
		var p := base
		p.y -= sin(PI * t) * sag
		# auf Tisch/Tresen aufliegen (Fläche anhand der ungesenkten Kurve bestimmen)
		var floor_h: float = Game.surface_height(Vector3(p.x, maxf(base.y, p.y), p.z)) + radius
		p.y = maxf(p.y, floor_h)
		var alt := _pts[i]
		if i == 0 or i == n or first:
			_pts[i] = p
		else:
			_pts[i] = _pts[i].lerp(p, k)
		bewegung = maxf(bewegung, alt.distance_squared_to(_pts[i]))
	_pts[0] = a
	_pts[n] = b
	# unter 0,05 mm Bewegung gilt das Kabel als ruhend, bis sich ein Ende bewegt
	_ruhig = not first and bewegung < 0.00005 * 0.00005
	_update_meshes()


## Baut den Schlauch entlang _pts: Ringe senkrecht zur Kurve, mitgeführter Bezugsvektor (kein Verdrehen).
func _update_meshes() -> void:
	var n := _pts.size()
	if n < 2:
		return
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	verts.resize(n * RINGSEITEN)
	norms.resize(n * RINGSEITEN)
	var ref := Vector3.UP
	var inv := global_transform.affine_inverse()
	for i in n:
		var t: Vector3 = _pts[mini(i + 1, n - 1)] - _pts[maxi(i - 1, 0)]
		if t.length_squared() < 1e-12:
			t = Vector3.FORWARD
		t = t.normalized()
		var x := ref - t * ref.dot(t)
		if x.length_squared() < 1e-8:
			x = t.cross(Vector3.RIGHT if absf(t.x) < 0.9 else Vector3.FORWARD)
		x = x.normalized()
		ref = x
		var y := t.cross(x)
		var mitte := inv * _pts[i]
		for j in RINGSEITEN:
			var w := TAU * j / RINGSEITEN
			var r := inv.basis * (x * cos(w) + y * sin(w))
			verts[i * RINGSEITEN + j] = mitte + r * radius
			norms[i * RINGSEITEN + j] = r
	idx.resize((n - 1) * RINGSEITEN * 6)
	var k := 0
	for i in n - 1:
		for j in RINGSEITEN:
			var a := i * RINGSEITEN + j
			var b := i * RINGSEITEN + (j + 1) % RINGSEITEN
			var c := a + RINGSEITEN
			var d := b + RINGSEITEN
			# Godot zeichnet im Uhrzeigersinn umlaufende Dreiecke als Vorderseite (von außen gesehen)
			idx[k] = a
			idx[k + 1] = c
			idx[k + 2] = b
			idx[k + 3] = b
			idx[k + 4] = c
			idx[k + 5] = d
			k += 6
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_INDEX] = idx
	_mesh.clear_surfaces()
	_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
