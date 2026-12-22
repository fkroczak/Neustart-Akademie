class_name Cable
extends Node3D
## Kabel zwischen zwei Enden als ruhige, durchhängende Kurve.
## Die Kurve verlässt jeden Stecker in Steckrichtung, hängt je nach Kabellänge durch,
## liegt auf Tisch/Tresen auf und folgt Bewegungen weich (kein Zappeln).
## Ende B kann ein Stecker oder ein fester Punkt am Gerät sein (Tastatur, Maus).

const FOLLOW := 14.0    ## Nachführgeschwindigkeit (höher = direkter)

var kind := ""          ## "power", "video" oder "usb"
var color := Color.BLACK
var radius := 0.0035
var length := 1.5
var seg_count := 24
var plug_a = null
var plug_b = null
var fixed_b: Node3D = null
## Netzwerkkabel: unterbrochene Adern 1–8 (z. B. gequetscht). Gigabit braucht alle vier Paare; fehlt Paar 4/5
## oder 7/8, handeln die Netzwerkkarten nur 100 Mbit/s aus (Downshift), fehlt 1/2 oder 3/6, gibt es keinen Link.
var adern_offen: Array = []

var _pts := PackedVector3Array()
var _segs: Array = []


func setup(kind_: String, color_: Color, length_: float, radius_ := 0.0035) -> Cable:
	kind = kind_
	color = color_
	length = length_
	radius = radius_
	return self


func _ready() -> void:
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = 1.0
	cm.radial_segments = 8
	cm.rings = 1
	var m := Build.mat(color)
	for i in seg_count:
		var mi := MeshInstance3D.new()
		mi.mesh = cm
		mi.material_override = m
		add_child(mi)
		_segs.append(mi)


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
	for i in n + 1:
		var t := float(i) / n
		var base := _bezier(a, c1, c2, b, t)
		var p := base
		p.y -= sin(PI * t) * sag
		# auf Tisch/Tresen aufliegen (Fläche anhand der ungesenkten Kurve bestimmen)
		var floor_h: float = Game.surface_height(Vector3(p.x, maxf(base.y, p.y), p.z)) + radius
		p.y = maxf(p.y, floor_h)
		if i == 0 or i == n or first:
			_pts[i] = p
		else:
			_pts[i] = _pts[i].lerp(p, k)
	_pts[0] = a
	_pts[n] = b
	_update_meshes()


func _update_meshes() -> void:
	for i in seg_count:
		var p0 := _pts[i]
		var p1 := _pts[i + 1]
		var d := p1 - p0
		var l := d.length()
		var mi: MeshInstance3D = _segs[i]
		if l < 0.0001:
			mi.visible = false
			continue
		mi.visible = true
		var y := d / l
		var x := y.cross(Vector3.FORWARD) if absf(y.z) < 0.9 else y.cross(Vector3.RIGHT)
		x = x.normalized()
		var z := x.cross(y)
		mi.global_transform = Transform3D(Basis(x, y * (l + radius), z), (p0 + p1) * 0.5)
