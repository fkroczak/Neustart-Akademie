extends Node3D
## Baut das Systemhaus (Graybox) per Code auf und startet Fall 1.
## Koordinaten: Tresen bei z = -3, Kundenbereich dahinter, Werkbank frei stehend bei z = 1,5.

const BENCH_TOP := 0.904
const COUNTER_TOP := 1.05

var mode := ""


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--test="):
			mode = a.substr(7)
	Game.cables = {}
	Game.monitors = []
	Game.surfaces = []
	_environment()
	_room()
	_counter()
	_bench()
	var hud := HUD.new()
	add_child(hud)
	Game.hud = hud
	var fall := Fall1.new()
	add_child(fall)
	Game.fall = fall
	_customer()
	_power_strip()
	_pc(fall)
	_monitors()
	_cables()
	_player()
	hud.show_help(true)
	if mode != "":
		var r = load("res://tests/test_runner.gd").new()
		r.mode = mode
		add_child(r)


func _environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.5, 0.55, 0.6)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.78, 0.82)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 35, 0)
	sun.light_energy = 0.35
	add_child(sun)
	for p in [Vector3(0, 2.8, -2.6), Vector3(-3.0, 2.8, 0.5), Vector3(3.0, 2.8, 0.5)]:
		var o := OmniLight3D.new()
		o.position = p
		o.omni_range = 7.0
		o.light_energy = 0.9
		add_child(o)
	var bench_light := OmniLight3D.new()
	bench_light.position = Vector3(0, 2.2, 1.3)
	bench_light.omni_range = 4.0
	bench_light.light_energy = 1.4
	bench_light.shadow_enabled = true
	add_child(bench_light)


func _room() -> void:
	var wall := Color(0.86, 0.86, 0.83)
	Build.solid(self, Vector3(10, 0.1, 9), Vector3(0, -0.05, -0.5), Color(0.55, 0.57, 0.6))
	# Teppich im Kundenbereich (später relevant für ESD-Aufladung)
	Build.box(self, Vector3(9.9, 0.01, 1.6), Vector3(0, 0.005, -4.2), Color(0.35, 0.22, 0.2))
	Build.solid(self, Vector3(10, 3, 0.1), Vector3(0, 1.5, -5.0), wall)
	Build.solid(self, Vector3(10, 3, 0.1), Vector3(0, 1.5, 4.0), wall)
	Build.solid(self, Vector3(0.1, 3, 9), Vector3(-5.0, 1.5, -0.5), wall)
	Build.solid(self, Vector3(0.1, 3, 9), Vector3(5.0, 1.5, -0.5), wall)
	Build.box(self, Vector3(10, 0.05, 9), Vector3(0, 3.02, -0.5), Color(0.93, 0.93, 0.92))
	# Eingangstür (Optik)
	Build.box(self, Vector3(1.0, 2.1, 0.03), Vector3(-3.5, 1.05, -4.94), Color(0.45, 0.6, 0.7))
	Build.label(self, "NEUSTART-AKADEMIE  ·  IT-Systemhaus", Vector3(0, 2.6, -4.94), 96, Color(0.1, 0.25, 0.45), 0.0022)
	var sign2 := Build.label(self, "Werkstatt", Vector3(0, 2.4, 3.94), 72, Color(0.15, 0.15, 0.2), 0.003)
	sign2.rotation_degrees.y = 180
	# Lager-Regal (Optik)
	for i in 4:
		Build.solid(self, Vector3(0.5, 0.03, 1.6), Vector3(4.65, 0.4 + i * 0.5, 1.8), Color(0.5, 0.4, 0.3))
	for i in 6:
		Build.box(self, Vector3(0.35, 0.22, 0.3), Vector3(4.65, 0.53 + (i % 3) * 0.5, 1.3 + (i / 3) * 0.8), Color(0.7, 0.6, 0.4))
	var lager := Build.label(self, "Lager (später freischaltbar)", Vector3(4.94, 2.3, 1.8), 48, Color(0.2, 0.2, 0.2), 0.0025)
	lager.rotation_degrees.y = -90
	# Werkzeugwand mit dem Startwerkzeug
	Build.box(self, Vector3(1.6, 1.0, 0.02), Vector3(0, 1.55, 3.94), Color(0.75, 0.68, 0.55))
	for i in 5:
		Build.cylinder(self, 0.008 + i * 0.001, 0.2, Vector3(-0.3 + i * 0.12, 1.55, 3.9), Color(0.85, 0.2, 0.15))
	var tw := Build.label(self, "Werkzeugwand: Schraubendreher-Set\n(ESD-Armband, Piezo-Speaker ... im Shop)", Vector3(0, 1.2, 3.92), 32, Color(0.2, 0.15, 0.1), 0.0018)
	tw.rotation_degrees.y = 180


func _counter() -> void:
	Build.solid(self, Vector3(4, COUNTER_TOP - 0.03, 0.6), Vector3(0, (COUNTER_TOP - 0.03) / 2, -3.0), Color(0.3, 0.4, 0.5))
	Build.box(self, Vector3(4.1, 0.03, 0.7), Vector3(0, COUNTER_TOP - 0.015, -3.0), Color(0.85, 0.85, 0.82))
	var l := Build.label(self, "Annahme", Vector3(0, 0.7, -2.69), 64, Color(1, 1, 1), 0.002)
	l.rotation_degrees.y = 0
	Game.surfaces.append([Rect2(-2.05, -3.35, 4.1, 0.7), COUNTER_TOP])
	# Ticket-PC am Tresen (Optik)
	Build.box(self, Vector3(0.5, 0.3, 0.03), Vector3(-1.4, COUNTER_TOP + 0.3, -3.1), Color(0.08, 0.08, 0.09))
	Build.box(self, Vector3(0.46, 0.26, 0.005), Vector3(-1.4, COUNTER_TOP + 0.3, -3.082), Color(0.2, 0.45, 0.6), 0.6)


func _bench() -> void:
	var wood := Color(0.62, 0.5, 0.36)
	Build.solid(self, Vector3(2.8, 0.04, 0.8), Vector3(0, 0.88, 1.5), wood)
	for p in [Vector3(-1.35, 0.43, 1.15), Vector3(1.35, 0.43, 1.15), Vector3(-1.35, 0.43, 1.85), Vector3(1.35, 0.43, 1.85)]:
		Build.solid(self, Vector3(0.05, 0.86, 0.05), p, Color(0.3, 0.3, 0.32))
	Build.box(self, Vector3(2.6, 0.004, 0.7), Vector3(0, BENCH_TOP - 0.002, 1.5), Color(0.3, 0.33, 0.36))
	var l := Build.label(self, "Werkbank 1", Vector3(-1.1, 0.875, 1.098), 48, Color(0.15, 0.1, 0.05), 0.0012)
	l.rotation_degrees.y = 180
	Game.surfaces.append([Rect2(-1.4, 1.1, 2.8, 0.8), BENCH_TOP])
	Game.bench_pc_pos = Vector3(1.05, BENCH_TOP, 1.45)
	Game.bench_schuko_rest = Transform3D(Basis(Vector3.UP, 2.6), Vector3(0.78, BENCH_TOP, 1.62))
	# Kabelkiste
	Build.box(self, Vector3(0.95, 0.004, 0.2), Vector3(-0.85, BENCH_TOP + 0.001, 1.2), Color(0.2, 0.22, 0.25))
	var kl := Build.label(self, "Kabelkiste", Vector3(-0.85, BENCH_TOP + 0.003, 1.29), 40, Color(0.9, 0.9, 0.9), 0.0008)
	kl.rotation_degrees.x = -90
	kl.rotation_degrees.z = 180


func _customer() -> void:
	var c := Clickable.new()
	c.display_name = "Herr Albers"
	c.position = Vector3(0.0, 0, -3.75)
	add_child(c)
	var mi := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.22
	cap.height = 1.2
	mi.mesh = cap
	mi.position.y = 0.95
	mi.material_override = Build.mat(Color(0.25, 0.35, 0.55))
	c.add_child(mi)
	var head := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.12
	sm.height = 0.24
	head.mesh = sm
	head.position.y = 1.66
	head.material_override = Build.mat(Color(0.9, 0.75, 0.62))
	c.add_child(head)
	Build.box(c, Vector3(0.12, 0.4, 0.14), Vector3(-0.09, 0.2, 0), Color(0.2, 0.2, 0.25))
	Build.box(c, Vector3(0.12, 0.4, 0.14), Vector3(0.09, 0.2, 0), Color(0.2, 0.2, 0.25))
	Build.collider(c, Vector3(0.6, 1.8, 0.4), Vector3(0, 0.9, 0))
	var name_l := Build.label(c, "Herr Albers (Kunde)", Vector3(0, 1.95, 0), 48, Color(1, 1, 1), 0.002)
	name_l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_l.outline_size = 8
	c.prompt_cb = func(_p): return "Herr Albers (Kunde) – [E] ansprechen"
	c.on_interact = func(_p): Game.fall.talk_customer()
	c.inspect_text = "Herr Albers, Privatkunde. Hat seinen Office-PC mitgebracht."


func _power_strip() -> void:
	var s := PowerStrip.new()
	s.position = Vector3(0.62, BENCH_TOP, 1.22)
	add_child(s)
	Game.strip = s


func _pc(fall: Fall1) -> void:
	var pc := OfficePC.new()
	pc.position = Vector3(0.55, COUNTER_TOP, -3.0)
	pc.rotation.y = PI
	add_child(pc)
	Game.pc = pc
	pc.post_started.connect(fall.on_post_start)
	pc.os_started.connect(fall.on_os_started)
	pc.powered_off.connect(fall.on_pc_off)


func _monitors() -> void:
	var defs := [
		["Altgerät 19\" 4:3", Vector2(0.36, 0.28), [["vga", "VGA (D-Sub)"], ["dvi", "DVI-D"]],
			"Analoger VGA- und digitaler DVI-D-Eingang. Kein HDMI/DP.", -1.05],
		["Office 24\"", Vector2(0.52, 0.29), [["hdmi", "HDMI"], ["dp", "DisplayPort"]],
			"Standard-Büromonitor, Full HD.", -0.4],
		["Modern 27\" USB-C", Vector2(0.6, 0.34), [["usbc", "USB-C (DP-Alt-Mode)"], ["hdmi", "HDMI 2.0"], ["dp", "DisplayPort 1.4"]],
			"WQHD. USB-C mit DisplayPort-Alt-Mode und 65 W Power Delivery.", 0.32],
	]
	for d in defs:
		var m := Monitor.new().setup(d[0], d[1], d[2], d[3])
		m.position = Vector3(d[4], BENCH_TOP, 1.72)
		add_child(m)
		Game.monitors.append(m)


func _rest(x: float, z: float, angle := PI, h := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, angle), Vector3(x, BENCH_TOP + h, z))


func _cables() -> void:
	var pc: OfficePC = Game.pc
	# Kundenkabel: Schuko -> C13, steckt nur halb im Netzteil (der Fehler!)
	var pw: Cable = Cable.new().setup("power", Color(0.05, 0.05, 0.05), 1.8, 0.0045)
	add_child(pw)
	pw.add_plug("schuko", "Schuko-Stecker (Kundenkabel)", Vector3(0.036, 0.03, 0.045), Color(0.08, 0.08, 0.08),
		Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.3, COUNTER_TOP + 0.015, -3.2)))
	var c13 := pw.add_plug("c13", "Kaltgerätestecker C13 (Kundenkabel)", Vector3(0.027, 0.02, 0.038), Color(0.08, 0.08, 0.08), _rest(0.9, 1.6))
	c13.insert_into(pc.c14, false, true)
	Game.cables["power"] = pw

	# Kabelkiste: Videokabel mit unterschiedlichen Steckern
	var vids := [
		["hdmi", "HDMI-Kabel", "HDMI-Stecker", Vector3(0.021, 0.008, 0.035), Color(0.12, 0.12, 0.12), -1.28],
		["dp", "DisplayPort-Kabel", "DisplayPort-Stecker", Vector3(0.019, 0.008, 0.032), Color(0.1, 0.1, 0.18), -1.1],
		["vga", "VGA-Kabel", "VGA-Stecker (D-Sub 15)", Vector3(0.033, 0.013, 0.03), Color(0.15, 0.25, 0.7), -0.92],
		["dvi", "DVI-D-Kabel", "DVI-D-Stecker", Vector3(0.04, 0.013, 0.03), Color(0.85, 0.85, 0.85), -0.72],
		["usbc", "USB-C-Kabel", "USB-C-Stecker", Vector3(0.0095, 0.004, 0.026), Color(0.4, 0.4, 0.42), -0.52],
	]
	for v in vids:
		var c: Cable = Cable.new().setup("video", Color(0.1, 0.1, 0.1), 1.6, 0.003)
		add_child(c)
		c.add_plug(v[0], "%s (Ende A)" % v[2], v[3], v[4], _rest(v[5], 1.17, PI, v[3].y / 2))
		c.add_plug(v[0], "%s (Ende B)" % v[2], v[3], v[4], _rest(v[5] + 0.07, 1.23, PI, v[3].y / 2))
		Game.cables[v[0]] = c

	# Tastatur und Maus (USB-A, Kabel fest am Gerät)
	var kb := Clickable.new()
	kb.display_name = "USB-Tastatur"
	kb.position = Vector3(-0.15, BENCH_TOP, 1.3)
	add_child(kb)
	Build.box(kb, Vector3(0.44, 0.022, 0.14), Vector3(0, 0.011, 0), Color(0.12, 0.12, 0.13))
	for row in 5:
		Build.box(kb, Vector3(0.4, 0.004, 0.018), Vector3(0, 0.024, -0.05 + row * 0.024), Color(0.22, 0.22, 0.24))
	Build.collider(kb, Vector3(0.44, 0.03, 0.14), Vector3(0, 0.015, 0))
	kb.inspect_text = "USB-Tastatur, deutsches Layout (QWERTZ)."
	var kb_end := Node3D.new()
	kb_end.position = Vector3(0, 0.012, 0.075)
	kb.add_child(kb_end)
	var kc: Cable = Cable.new().setup("usb", Color(0.1, 0.1, 0.1), 1.5, 0.0025)
	add_child(kc)
	kc.add_plug("usb_a", "USB-A-Stecker (Tastatur)", Vector3(0.013, 0.0065, 0.03), Color(0.15, 0.15, 0.16), _rest(0.1, 1.2, PI, 0.003))
	kc.fixed_b = kb_end
	Game.cables["kbd"] = kc

	var mouse := Clickable.new()
	mouse.display_name = "USB-Maus"
	mouse.position = Vector3(0.22, BENCH_TOP, 1.3)
	add_child(mouse)
	Build.box(mouse, Vector3(0.06, 0.035, 0.105), Vector3(0, 0.0175, 0), Color(0.12, 0.12, 0.13))
	Build.collider(mouse, Vector3(0.06, 0.035, 0.105), Vector3(0, 0.0175, 0))
	mouse.inspect_text = "Optische USB-Maus."
	var m_end := Node3D.new()
	m_end.position = Vector3(0, 0.015, 0.055)
	mouse.add_child(m_end)
	var mc: Cable = Cable.new().setup("usb", Color(0.1, 0.1, 0.1), 1.5, 0.0025)
	add_child(mc)
	mc.add_plug("usb_a", "USB-A-Stecker (Maus)", Vector3(0.013, 0.0065, 0.03), Color(0.15, 0.15, 0.16), _rest(0.32, 1.18, PI, 0.003))
	mc.fixed_b = m_end
	Game.cables["mouse"] = mc


func _player() -> void:
	var p := Player.new()
	p.position = Vector3(0, 0, -1.9)
	add_child(p)
	Game.player = p
