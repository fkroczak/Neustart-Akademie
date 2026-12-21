extends Node
## Automatischer Durchlauf von Fall 1 ohne Spielereingaben.
## Start: godot --headless --path game -- --test=gold   (oder silber, bronze, keine, shot)

var mode := "gold"
var fails: Array = []


func _ready() -> void:
	Engine.time_scale = 4.0
	Game.speed = Game.FAST
	_run.call_deferred()


func wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func wait_state(s: int, timeout := 30.0) -> bool:
	var t := 0.0
	while Game.pc.state != s and t < timeout:
		await wait(0.1)
		t += 0.1
	return Game.pc.state == s


func check(cond: bool, text: String) -> void:
	if cond:
		print("ok    ", text)
	else:
		print("FAIL  ", text)
		fails.append(text)


## Spieler an pos stellen und auf ziel blicken.
func aim(pos: Vector3, ziel: Vector3) -> void:
	var p = Game.player
	p.global_position = pos
	var d: Vector3 = (ziel - (pos + Vector3(0, 1.65, 0))).normalized()
	p.rotation.y = atan2(-d.x, -d.z)
	p._pitch = asin(d.y)
	p.camera.rotation.x = p._pitch
	p.force_update_transform()
	p.camera.force_update_transform()


func _boot_and_shutdown(monitor) -> void:
	Game.pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC erreicht Desktop")
	await wait(0.3)
	check(monitor.shows_desktop(), "Monitor zeigt Desktop")
	Game.pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "PC fährt herunter")


func _run() -> void:
	await wait(0.3)
	var f: Fall1 = Game.fall
	var pc: OfficePC = Game.pc
	var pw: Cable = Game.cables["power"]
	var hd: Cable = Game.cables["hdmi"]
	var m2: Monitor = Game.monitors[1]

	f.ask_question("was")
	f.ask_question("seit")
	f.accept_device()
	f.carry_pc()
	await wait(1.0)
	check(f.pc_on_bench, "PC steht auf der Werkbank")
	check(Game.strip.sockets[0].try_insert(pw.plug_a), "Schuko in Steckdosenleiste")

	# Fehler: Kabel lose -> keine Reaktion
	pc.press_power()
	await wait(0.3)
	check(pc.state == OfficePC.S.OFF, "Loses Kaltgerätekabel: PC bleibt aus")

	# Falsche Stecker werden abgewiesen
	check(not pc.port("hdmi").try_insert(Game.cables["vga"].plug_a), "VGA passt nicht in HDMI")
	check(not pc.port("dp").try_insert(Game.cables["hdmi"].plug_a), "HDMI passt nicht in DP")

	if mode == "keine":
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		_finish()
		return

	pw.plug_b.seat()
	check(not pc.has_power(), "Kabel fest, aber Netzteilschalter auf O: kein Strom")
	pc.press_power()
	check(pc.state == OfficePC.S.OFF, "Schalter auf O: PC bleibt aus")
	pc.toggle_psu()
	check(pc.has_power(), "Nach Andrücken liegt Strom an")

	if mode == "bronze":
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING), "PC läuft (ohne Monitor)")
		pc.press_power()
		check(await wait_state(OfficePC.S.OFF), "Kurzer Druck fährt herunter")
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_finish()
		return

	# Zielhilfe: 2 cm neben der HDMI-Buchse zielen -> Buchse wird gewählt
	await wait(0.6)
	var hp: Port = pc.port("hdmi")
	var ziel := hp.global_position + Vector3(0.02, 0.0, 0.0)
	aim(Vector3(hp.global_position.x, 0, hp.global_position.z + 0.75), ziel)
	await get_tree().process_frame
	var t = Game.player.pick_target()
	check(t == hp, "Zielhilfe fängt HDMI-Buchse 2 cm daneben ein (%s)" % (t.display_name if t else "nichts"))
	Game.player.held_plug = null

	# USB-C am PC ist nur Daten: kein Bild
	var uc: Cable = Game.cables["usbc"]
	check(pc.port("usbc").try_insert(uc.plug_a), "USB-C in PC")
	check(Game.monitors[2].port_by_type("usbc").try_insert(uc.plug_b), "USB-C in Monitor 3")

	check(pc.port("hdmi").try_insert(hd.plug_a), "HDMI in PC")
	check(m2.port_by_type("hdmi").try_insert(hd.plug_b), "HDMI in Monitor 2")
	check(pc.port("usb2_1").try_insert(Game.cables["kbd"].plug_a), "Tastatur an USB")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING), "Start 1: Desktop")
	await wait(0.3)
	check(m2.shows_desktop(), "Monitor 2 (HDMI) zeigt Desktop")
	check(not Game.monitors[2].shows_desktop(), "Monitor 3 an USB-C-Datenport zeigt kein Bild")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Start 1: heruntergefahren")

	if mode == "gold" or mode == "shot":
		for p in [pw.plug_b, pw.plug_a, hd.plug_a, hd.plug_b]:
			p.pull_out(null)
		check(not pc.has_power(), "Abgesteckt: kein Strom")
		pc.c14.try_insert(pw.plug_b)
		Game.strip.sockets[1].try_insert(pw.plug_a)
		pc.port("dp").try_insert(hd.plug_a) # absichtlich falsch: wird abgewiesen
		Game.cables["dp"].plug_a.insert_into(pc.port("dp"))
		Game.cables["dp"].plug_b.insert_into(m2.port_by_type("dp"))
		await _boot_and_shutdown(m2)

	if mode == "shot":
		await _screenshots()
		_finish()
		return

	f.save_doc({"fa": true, "sicht": true, "inst": true, "schalter": true, "test1": true, "test2": mode == "gold", "kunde": true})
	f.inform()
	var r := f.handover()
	print("Ergebnis: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	check(r["medal"] == ("gold" if mode == "gold" else "silber"), "Medaille %s (%s)" % [mode, r["medal"]])
	_finish()


func _screenshots() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	if dir == "":
		dir = "user://"
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	var p = Game.player
	Game.pc.press_power()
	await wait_state(OfficePC.S.RUNNING)
	var pc: OfficePC = Game.pc
	var box := Vector3(-0.9, 0.904, 1.21)
	var views := [
		["01_tresen", Vector3(0, 0, -1.6), Vector3(0, 1.3, -3.2), ""],
		["02_werkbank", Vector3(-0.1, 0, 0.15), Vector3(-0.1, 0.9, 1.6), ""],
		["03_rueckseite", Vector3(1.0, 0, 2.3), pc.port("usb3_1").global_position, ""],
		["04_kabelkiste", Vector3(-0.9, 0, 0.75), box, ""],
		["05_zielhilfe", Vector3(1.0, 0, 2.15), pc.port("dp").global_position + Vector3(0.01, 0.006, 0), "vga"],
		["06_nah_hdmi", Vector3(1.0, 0, 2.2), pc.port("hdmi").global_position + Vector3(0.012, 0.004, 0), "hdmi"],
		["07_power_taste", Vector3(1.0, 0, 0.75), pc.global_position + Vector3(0, 0.325, -0.2), ""],
	]
	for v in views:
		if p.held_plug:
			p.held_plug.go_rest()
			p.held_plug = null
		if v[3] != "":
			Game.cables[v[3]].plug_a.take(p)
		p.inspecting = v[0].begins_with("06") or v[0].begins_with("07")
		aim(v[1], v[2])
		await wait(1.5)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(dir.path_join(v[0] + ".png"))
		print("Screenshot ", v[0])


func _finish() -> void:
	print("FERTIG: %d Fehler" % fails.size())
	get_tree().quit(1 if fails.size() > 0 else 0)
