class_name Cable
extends Node3D
## Kabel als einfache Verlet-Seilsimulation zwischen zwei Enden.
## Ende B kann ein Stecker oder ein fester Punkt am Gerät sein (Tastatur, Maus).

var kind := ""          ## "power", "video" oder "usb"
var color := Color.BLACK
var radius := 0.0035
var length := 1.5
var seg_count := 20
var plug_a = null
var plug_b = null
var fixed_b: Node3D = null

var _pts := PackedVector3Array()
var _prev := PackedVector3Array()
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
	cm.radial_segments = 6
	cm.rings = 1
	var m := Build.mat(color)
	for i in seg_count:
		var mi := MeshInstance3D.new()
		mi.mesh = cm
		mi.material_override = m
		add_child(mi)
		_segs.append(mi)


func add_plug(conn: String, lbl: String, size: Vector3, col: Color, rest: Transform3D) -> Plug:
	var p := Plug.new()
	add_child(p)
	p.setup(self, conn, lbl, col, size)
	p.rest_xform = rest
	p.global_transform = rest
	if plug_a == null:
		plug_a = p
	else:
		plug_b = p
	return p


func other(p) -> Variant:
	return plug_b if p == plug_a else plug_a


func _end_b() -> Vector3:
	return plug_b.cable_point() if plug_b else fixed_b.global_position


func _physics_process(delta: float) -> void:
	if plug_a == null or (plug_b == null and fixed_b == null):
		return
	var a: Vector3 = plug_a.cable_point()
	var b: Vector3 = _end_b()
	var n := seg_count
	if _pts.size() != n + 1:
		_pts.resize(n + 1)
		_prev.resize(n + 1)
		for i in n + 1:
			_pts[i] = a.lerp(b, float(i) / n)
			_prev[i] = _pts[i]
	var g := Vector3(0, -9.8, 0) * delta * delta
	for i in range(1, n):
		var p := _pts[i]
		var v := (p - _prev[i]) * 0.92
		_prev[i] = p
		_pts[i] = p + v + g
	var seg := length / n
	for _it in 12:
		_pts[0] = a
		_pts[n] = b
		for i in n:
			var d := _pts[i + 1] - _pts[i]
			var l := d.length()
			if l < 0.00001:
				continue
			var corr := d * ((l - seg) / l) * 0.5
			if i != 0:
				_pts[i] += corr
			if i + 1 != n:
				_pts[i + 1] -= corr
		# leichte Biegesteifigkeit gegen Zickzack
		for i in range(1, n):
			_pts[i] = _pts[i].lerp((_pts[i - 1] + _pts[i + 1]) * 0.5, 0.15)
		for i in range(1, n):
			var h: float = Game.surface_height(_pts[i]) + radius
			if _pts[i].y < h:
				_pts[i].y = h
				# Reibung auf der Fläche
				_prev[i].x = lerpf(_prev[i].x, _pts[i].x, 0.5)
				_prev[i].z = lerpf(_prev[i].z, _pts[i].z, 0.5)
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
