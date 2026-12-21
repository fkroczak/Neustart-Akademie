class_name Build
extends RefCounted
## Hilfsfunktionen, um einfache Geometrie per Code zu erzeugen.

static var _mats := {}


static func mat(color: Color, emissive := 0.0) -> StandardMaterial3D:
	var key := "%s_%s" % [color.to_html(), emissive]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.7
	if emissive > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emissive
	_mats[key] = m
	return m


static func box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, emissive := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat(color, emissive)
	mi.position = pos
	parent.add_child(mi)
	return mi


## Zylinder; along_z = Achse zeigt entlang Z statt Y.
static func cylinder(parent: Node3D, radius: float, height: float, pos: Vector3, color: Color, along_z := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = 20
	mi.mesh = cm
	mi.material_override = mat(color)
	mi.position = pos
	if along_z:
		mi.rotation_degrees.x = 90
	parent.add_child(mi)
	return mi


static func collider(body: CollisionObject3D, size: Vector3, pos := Vector3.ZERO) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	cs.position = pos
	body.add_child(cs)
	return cs


## Statischer Block mit Kollision (Wände, Möbel).
static func solid(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.position = pos
	parent.add_child(sb)
	box(sb, size, Vector3.ZERO, color)
	collider(sb, size)
	return sb


static func label(parent: Node3D, text: String, pos: Vector3, font_size := 32, color := Color.WHITE, pixel := 0.0006) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = font_size
	l.pixel_size = pixel
	l.modulate = color
	l.outline_size = 0
	l.position = pos
	parent.add_child(l)
	return l
