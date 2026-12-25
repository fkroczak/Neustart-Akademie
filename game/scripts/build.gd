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
	l.visibility_range_end = sichtweite(font_size * pixel)
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # Aufschriften liegen auf Flächen
	parent.add_child(l)
	return l


## Entfernung, ab der ein Objekt dieser Größe (m) nur noch wenige Pixel groß wäre und nicht mehr
## gezeichnet wird (0 = immer). Spart Draw-Calls für Beschriftungen, Buchsen und Kleinteile.
static func sichtweite(groesse: float) -> float:
	var d := groesse * 400.0
	return 0.0 if d > 40.0 else maxf(d, 2.5)


static var _glows := {}


## Leuchtendes, unbeleuchtetes Material für Hervorhebungen (immer sichtbar).
static func glow(color: Color, through := true) -> StandardMaterial3D:
	var key := color.to_html() + str(through)
	if _glows.has(key):
		return _glows[key]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.no_depth_test = through
	m.render_priority = 10
	if color.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glows[key] = m
	return m


## Rechteckiger Rahmen aus 4 Leisten (für Port-Hervorhebung).
static func frame(parent: Node3D, size: Vector2, z: float, thick: float) -> Node3D:
	var n := Node3D.new()
	n.position.z = z
	parent.add_child(n)
	var w := size.x + thick * 2
	var h := size.y + thick * 2
	for spec in [[Vector3(w, thick, 0.001), Vector3(0, size.y / 2 + thick / 2, 0)],
			[Vector3(w, thick, 0.001), Vector3(0, -size.y / 2 - thick / 2, 0)],
			[Vector3(thick, h, 0.001), Vector3(size.x / 2 + thick / 2, 0, 0)],
			[Vector3(thick, h, 0.001), Vector3(-size.x / 2 - thick / 2, 0, 0)]]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = spec[0]
		mi.mesh = bm
		mi.position = spec[1]
		n.add_child(mi)
	return n


static func set_frame_material(f: Node3D, m: Material) -> void:
	for c in f.get_children():
		c.material_override = m


## Box mit eigenem Material (z. B. Textur).
static func box_m(parent: Node3D, size: Vector3, pos: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	return mi


## Kleine LED mit eigenem Material (Farbe/Leuchten per set_led umschaltbar).
static func led(parent: Node3D, pos: Vector3, size := 0.003) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(size, size, 0.002)
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.1, 0.12, 0.1)
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	return mi


static func set_led(mi: MeshInstance3D, on: bool, color := Color(0.2, 1.0, 0.3)) -> void:
	var m: StandardMaterial3D = mi.material_override
	m.albedo_color = color if on else Color(0.1, 0.12, 0.1)
	m.emission_enabled = on
	m.emission = color
	m.emission_energy_multiplier = 2.5
