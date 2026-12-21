class_name PowerStrip
extends Node3D
## Steckdosenleiste mit Schalter und 4 Schuko-Plätzen (Buchsen zeigen nach oben).

var on := true
var sockets: Array = []
var _lamp: StandardMaterial3D


func is_on() -> bool:
	return on


func _ready() -> void:
	var white := Color(0.9, 0.9, 0.88)
	Build.box(self, Vector3(0.32, 0.04, 0.06), Vector3(0, 0.02, 0), white)
	for i in 4:
		var p := Port.new()
		p.port_type = "schuko"
		p.label_text = "Steckdosenleiste – Platz %d (Schuko)" % (i + 1)
		p.display_name = p.label_text
		p.device = self
		p.info = "230 V Schutzkontakt-Steckdose."
		p.position = Vector3(-0.09 + i * 0.06, 0.04, 0)
		p.rotation_degrees.x = -90
		add_child(p)
		p.build_face(Vector2(0.036, 0.036), Color(0.8, 0.8, 0.78), true)
		Build.box(p, Vector3(0.003, 0.002, 0.003), Vector3(-0.0095, 0, 0.0015), Color(0.1, 0.1, 0.1))
		Build.box(p, Vector3(0.003, 0.002, 0.003), Vector3(0.0095, 0, 0.0015), Color(0.1, 0.1, 0.1))
		sockets.append(p)
	var sw := Clickable.new()
	sw.position = Vector3(0.145, 0.045, 0)
	add_child(sw)
	_lamp = StandardMaterial3D.new()
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.018, 0.012, 0.03)
	m.mesh = bm
	m.material_override = _lamp
	sw.add_child(m)
	Build.collider(sw, Vector3(0.025, 0.02, 0.04))
	sw.prompt_cb = func(_p): return "Schalter Steckdosenleiste (%s) – [E] umschalten" % ("ein" if on else "aus")
	sw.on_interact = func(_p): _toggle()
	sw.inspect_cb = func(): return "Beleuchteter Schalter der Steckdosenleiste.\nLeuchtet rot = eingeschaltet. Aktuell: %s" % ("ein" if on else "aus")
	_update()


func _toggle() -> void:
	on = not on
	Game.add_time(2)
	Game.msg("Steckdosenleiste %s." % ("eingeschaltet" if on else "ausgeschaltet"))
	_update()


func _update() -> void:
	_lamp.albedo_color = Color(1.0, 0.2, 0.15) if on else Color(0.35, 0.1, 0.1)
	_lamp.emission_enabled = on
	_lamp.emission = Color(1.0, 0.2, 0.15)
	_lamp.emission_energy_multiplier = 1.5
