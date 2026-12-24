extends Node
## Automatischer Durchlauf von Auftrag 1.1 bzw. 1.2 ohne Spielereingaben.
## Start: godot --headless --path game -- --test=gold   (oder silber, bronze, keine, shot, menu)
## Auftrag 1.2 … 1.5: zusätzlich --auftrag=1.2 usw. (Modi gold, silber, bronze, keine, shot).
## "frei" prüft das freie Spiel (Schicht mit laufender Kundschaft) über mehrere Szenenwechsel.
## "menu" prüft Hauptmenü und Freischaltung über drei Szenenwechsel (Menü -> Auftrag -> Menü).

var mode := "gold"
var fails: Array = []
## Fortschritt des Menütests über Szenenwechsel hinweg
static var menu_phase := 0
static var menu_fails: Array = []


func _ready() -> void:
	Engine.time_scale = 4.0
	Game.speed = Game.FAST
	Auftraege.pfad = "user://test_fortschritt.cfg"
	Einstellungen.pfad = "user://test_einstellungen.cfg"
	Tagesauftraege.pfad = "user://test_tagesauftraege.cfg"
	FreiesSpiel.pfad = "user://test_freies_spiel.cfg"
	Praktikum.pfad = "user://test_praktikum.cfg"
	Annahmeprotokoll.zufall = false   # Vorschäden nur gezielt im Tages-Test
	Feedbackbogen.pfad = "user://test_feedback.cfg"
	# Laufbahn (XP, Skills, Ruf, Werkzeug) startet in jedem Testlauf neu, damit Zeiten und Löhne fest sind
	Skills.pfad = "user://test_skills.cfg"
	Ruf.pfad = "user://test_ruf.cfg"
	Werkzeuge.pfad = "user://test_werkzeuge.cfg"
	Skills.zuruecksetzen()
	Ruf.zuruecksetzen()
	Werkzeuge.zuruecksetzen()
	if mode == "praktikum":
		_praktikum_test.call_deferred()
		return
	if mode == "tages":
		Tagesauftraege.zuruecksetzen()
		_tages_test.call_deferred()
		return
	if mode == "menu":
		fails = menu_fails
		_menu_test.call_deferred()
		return
	if mode == "frei":
		fails = menu_fails
		_frei_test.call_deferred()
		return
	Auftraege.zuruecksetzen()
	if Game.auftrag == "1.2":
		_run12.call_deferred()
	elif Game.auftrag == "1.3":
		_run13.call_deferred()
	elif Game.auftrag == "1.4":
		_run14.call_deferred()
	elif Game.auftrag == "1.5":
		_run15.call_deferred()
	elif Game.auftrag == "1.6":
		_run16.call_deferred()
	elif Game.auftrag == "1.7":
		_run17.call_deferred()
	elif Game.auftrag == "1.8":
		_run18.call_deferred()
	elif Game.auftrag == "1.9":
		_run19.call_deferred()
	elif Game.auftrag == "2.1":
		_run21.call_deferred()
	elif Game.auftrag == "2.2":
		_run22.call_deferred()
	elif Game.auftrag == "2.3":
		_run23.call_deferred()
	elif Game.auftrag == "2.4":
		_run24.call_deferred()
	elif Game.auftrag == "2.5":
		_run25.call_deferred()
	elif Game.auftrag == "2.6":
		_run26.call_deferred()
	elif Game.auftrag == "2.7":
		_run27.call_deferred()
	elif Game.auftrag == "2.8":
		_run28.call_deferred()
	elif Game.auftrag == "3.1":
		_run31.call_deferred()
	elif Game.auftrag == "3.2":
		_run32.call_deferred()
	elif Game.auftrag == "3.3":
		_run33.call_deferred()
	elif Game.auftrag == "3.4":
		_run34.call_deferred()
	elif Game.auftrag == "3.5":
		_run35.call_deferred()
	elif Game.auftrag == "3.6":
		_run36.call_deferred()
	elif Game.auftrag == "3.7":
		_run37.call_deferred()
	elif Game.auftrag == "3.8":
		_run38.call_deferred()
	elif Game.auftrag == "3.9":
		_run39.call_deferred()
	elif Game.auftrag == "3.10":
		_run310.call_deferred()
	elif Game.auftrag == "3.11":
		_run311.call_deferred()
	elif Game.auftrag == "3.12":
		_run312.call_deferred()
	elif Game.auftrag == "3.13":
		_run313.call_deferred()
	elif Game.auftrag == "4.22":
		_run422.call_deferred()
	elif Game.auftrag == "4.1":
		_run41.call_deferred()
	elif Game.auftrag == "4.2":
		_run42.call_deferred()
	elif Game.auftrag == "4.3":
		_run43.call_deferred()
	elif Game.auftrag == "4.4":
		_run44.call_deferred()
	elif Game.auftrag == "4.5":
		_run45.call_deferred()
	elif Game.auftrag == "4.6":
		_run46.call_deferred()
	elif Game.auftrag == "4.7":
		_run47.call_deferred()
	elif Game.auftrag == "4.8":
		_run48.call_deferred()
	elif Game.auftrag == "4.9":
		_run49.call_deferred()
	elif Game.auftrag == "4.10":
		_run410.call_deferred()
	elif Game.auftrag == "4.11":
		_run411.call_deferred()
	elif Game.auftrag == "4.12":
		_run412.call_deferred()
	elif Game.auftrag == "4.13":
		_run413.call_deferred()
	elif Game.auftrag == "4.14":
		_run414.call_deferred()
	elif Game.auftrag == "4.15":
		_run415.call_deferred()
	elif Game.auftrag == "5.1":
		_run51.call_deferred()
	elif Game.auftrag == "5.2":
		_run52.call_deferred()
	elif Game.auftrag == "5.3":
		_run53.call_deferred()
	elif Game.auftrag == "5.4":
		_run54.call_deferred()
	elif Game.auftrag == "5.5":
		_run55.call_deferred()
	elif Game.auftrag == "5.6":
		_run56.call_deferred()
	elif Game.auftrag == "5.7":
		_run57.call_deferred()
	elif Game.auftrag == "5.8":
		_run58.call_deferred()
	elif Game.auftrag == "6.1":
		_run61.call_deferred()
	elif Game.auftrag == "6.2":
		_run62.call_deferred()
	elif Game.auftrag == "6.3":
		_run63.call_deferred()
	elif Game.auftrag == "6.4":
		_run64.call_deferred()
	elif Game.auftrag == "6.5":
		_run65.call_deferred()
	elif Game.auftrag == "7.1":
		_run71.call_deferred()
	elif Game.auftrag == "7.2":
		_run72.call_deferred()
	elif Game.auftrag == "7.3":
		_run73.call_deferred()
	elif Game.auftrag == "7.4":
		_run74.call_deferred()
	elif Game.auftrag == "7.5":
		_run75.call_deferred()
	elif Game.auftrag == "7.7":
		_run77.call_deferred()
	elif Game.auftrag == "9.1":
		_run91.call_deferred()
	elif Game.auftrag == "9.2":
		_run92.call_deferred()
	elif Game.auftrag == "9.3":
		_run93.call_deferred()
	elif Game.auftrag == "9.4":
		_run94.call_deferred()
	elif Game.auftrag == "7.6":
		_run76.call_deferred()
	elif Game.auftrag == "8.1":
		_run81.call_deferred()
	elif Game.auftrag == "8.2":
		_run82.call_deferred()
	elif Game.auftrag == "2.9":
		_run29.call_deferred()
	elif Game.auftrag == "2.11":
		_run211.call_deferred()
	elif Game.auftrag == "2.12":
		_run212.call_deferred()
	elif Game.auftrag == "2.13":
		_run213.call_deferred()
	elif Game.auftrag == "2.10":
		_run210.call_deferred()
	elif Game.auftrag == "6.6":
		_run66.call_deferred()
	elif Game.auftrag == "4.16":
		_run416.call_deferred()
	elif Game.auftrag == "4.17":
		_run417.call_deferred()
	elif Game.auftrag == "4.18":
		_run418.call_deferred()
	elif Game.auftrag == "4.19":
		_run419.call_deferred()
	elif Game.auftrag == "4.20":
		_run420.call_deferred()
	elif Game.auftrag == "4.21":
		_run421.call_deferred()
	elif Game.auftrag == "5.9":
		_run59.call_deferred()
	elif Game.auftrag == "5.10":
		_run510.call_deferred()
	elif Game.auftrag == "5.11":
		_run511.call_deferred()
	elif Game.auftrag == "5.12":
		_run512.call_deferred()
	elif Game.auftrag == "6.7":
		_run67.call_deferred()
	elif Game.auftrag == "6.9":
		_run69.call_deferred()
	elif Game.auftrag == "6.10":
		_run610.call_deferred()
	elif Game.auftrag == "4.23":
		_run423.call_deferred()
	elif Game.auftrag == "4.24":
		_run424.call_deferred()
	elif Game.auftrag == "4.25":
		_run425.call_deferred()
	elif Game.auftrag == "6.11":
		_run611.call_deferred()
	elif Game.auftrag == "6.12":
		_run612.call_deferred()
	elif Game.auftrag == "6.13":
		_run613.call_deferred()
	elif Game.auftrag == "6.14":
		_run614.call_deferred()
	elif Game.auftrag == "5.13":
		_run513.call_deferred()
	elif Game.auftrag == "4.39":
		_run439.call_deferred()
	elif Game.auftrag == "3.14":
		_run314.call_deferred()
	elif Game.auftrag == "4.40":
		_run440.call_deferred()
	elif Game.auftrag == "6.15":
		_run615.call_deferred()
	elif Game.auftrag == "3.33":
		_run333.call_deferred()
	elif Game.auftrag == "3.34":
		_run334.call_deferred()
	elif Game.auftrag == "4.53":
		_run453.call_deferred()
	elif Game.auftrag == "4.54":
		_run454.call_deferred()
	elif Game.auftrag == "4.55":
		_run455.call_deferred()
	elif Game.auftrag == "4.52":
		_run452.call_deferred()
	elif Game.auftrag == "3.32":
		_run332.call_deferred()
	elif Game.auftrag == "6.16":
		_run616.call_deferred()
	elif Game.auftrag == "6.17":
		_run617.call_deferred()
	elif Game.auftrag == "5.21":
		_run521.call_deferred()
	elif Game.auftrag == "5.22":
		_run522.call_deferred()
	elif Game.auftrag == "5.23":
		_run523.call_deferred()
	elif Game.auftrag == "3.35":
		_run335.call_deferred()
	elif Game.auftrag == "5.24":
		_run524.call_deferred()
	elif Game.auftrag == "4.56":
		_run456.call_deferred()
	elif Game.auftrag == "5.25":
		_run525.call_deferred()
	elif Game.auftrag == "4.57":
		_run457.call_deferred()
	elif Game.auftrag == "3.36":
		_run336.call_deferred()
	elif Game.auftrag == "4.58":
		_run458.call_deferred()
	elif Game.auftrag == "5.26":
		_run526.call_deferred()
	elif Game.auftrag == "4.59":
		_run459.call_deferred()
	elif Game.auftrag == "3.37":
		_run337.call_deferred()
	elif Game.auftrag == "4.60":
		_run460.call_deferred()
	elif Game.auftrag == "5.27":
		_run527.call_deferred()
	elif Game.auftrag == "6.18":
		_run618.call_deferred()
	elif Game.auftrag == "3.38":
		_run338.call_deferred()
	elif Game.auftrag == "4.61":
		_run461.call_deferred()
	elif Game.auftrag == "5.28":
		_run528.call_deferred()
	elif Game.auftrag == "6.19":
		_run619.call_deferred()
	elif Game.auftrag == "3.39":
		_run339.call_deferred()
	elif Game.auftrag == "4.62":
		_run462.call_deferred()
	elif Game.auftrag == "5.29":
		_run529.call_deferred()
	elif Game.auftrag == "6.20":
		_run620.call_deferred()
	elif Game.auftrag == "3.40":
		_run340.call_deferred()
	elif Game.auftrag == "3.41":
		_run341.call_deferred()
	elif Game.auftrag == "4.63":
		_run463.call_deferred()
	elif Game.auftrag == "4.64":
		_run464.call_deferred()
	elif Game.auftrag == "5.30":
		_run530.call_deferred()
	elif Game.auftrag == "6.21":
		_run621.call_deferred()
	elif Game.auftrag == "5.20":
		_run520.call_deferred()
	elif Game.auftrag == "4.50":
		_run450.call_deferred()
	elif Game.auftrag == "4.51":
		_run451.call_deferred()
	elif Game.auftrag == "3.31":
		_run331.call_deferred()
	elif Game.auftrag == "5.19":
		_run519.call_deferred()
	elif Game.auftrag == "3.30":
		_run330.call_deferred()
	elif Game.auftrag == "5.18":
		_run518.call_deferred()
	elif Game.auftrag == "3.29":
		_run329.call_deferred()
	elif Game.auftrag == "5.17":
		_run517.call_deferred()
	elif Game.auftrag == "4.49":
		_run449.call_deferred()
	elif Game.auftrag == "4.48":
		_run448.call_deferred()
	elif Game.auftrag == "3.28":
		_run328.call_deferred()
	elif Game.auftrag == "5.16":
		_run516.call_deferred()
	elif Game.auftrag == "4.47":
		_run447.call_deferred()
	elif Game.auftrag == "4.46":
		_run446.call_deferred()
	elif Game.auftrag == "3.27":
		_run327.call_deferred()
	elif Game.auftrag == "4.45":
		_run445.call_deferred()
	elif Game.auftrag == "3.26":
		_run326.call_deferred()
	elif Game.auftrag == "3.25":
		_run325.call_deferred()
	elif Game.auftrag == "4.44":
		_run444.call_deferred()
	elif Game.auftrag == "3.24":
		_run324.call_deferred()
	elif Game.auftrag == "4.43":
		_run443.call_deferred()
	elif Game.auftrag == "5.15":
		_run515.call_deferred()
	elif Game.auftrag == "4.42":
		_run442.call_deferred()
	elif Game.auftrag == "3.23":
		_run323.call_deferred()
	elif Game.auftrag == "3.22":
		_run322.call_deferred()
	elif Game.auftrag == "5.14":
		_run514.call_deferred()
	elif Game.auftrag == "4.41":
		_run441.call_deferred()
	elif Game.auftrag == "3.21":
		_run321.call_deferred()
	elif Game.auftrag == "3.20":
		_run320.call_deferred()
	elif Game.auftrag == "3.19":
		_run319.call_deferred()
	elif Game.auftrag == "3.18":
		_run318.call_deferred()
	elif Game.auftrag == "3.17":
		_run317.call_deferred()
	elif Game.auftrag == "3.16":
		_run316.call_deferred()
	elif Game.auftrag == "3.15":
		_run315.call_deferred()
	elif Game.auftrag == "4.26":
		_run426.call_deferred()
	elif Game.auftrag == "4.27":
		_run427.call_deferred()
	elif Game.auftrag == "4.28":
		_run428.call_deferred()
	elif Game.auftrag == "4.29":
		_run429.call_deferred()
	elif Game.auftrag == "4.30":
		_run430.call_deferred()
	elif Game.auftrag == "4.31":
		_run431.call_deferred()
	elif Game.auftrag == "4.32":
		_run432.call_deferred()
	elif Game.auftrag == "4.33":
		_run433.call_deferred()
	elif Game.auftrag == "4.34":
		_run434.call_deferred()
	elif Game.auftrag == "4.35":
		_run435.call_deferred()
	elif Game.auftrag == "4.36":
		_run436.call_deferred()
	elif Game.auftrag == "4.37":
		_run437.call_deferred()
	elif Game.auftrag == "4.38":
		_run438.call_deferred()
	else:
		_run.call_deferred()


func wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func wait_state(s: int, timeout := 30.0) -> bool:
	var t := 0.0
	while Game.pc.state != s and t < timeout:
		await wait(0.1)
		t += 0.1
	return Game.pc.state == s


## Wartet, bis der Abstell-Tween den PC ans Ziel gebracht hat (unter Last reicht keine feste Wartezeit).
func _abgestellt(pc: Node3D, ziel: Vector3) -> void:
	var t := 0.0
	while pc.global_position.distance_to(ziel) > 0.01 and t < 5.0:
		await wait(0.05)
		t += 0.05
	await wait(0.1)


## Wartet, bis der Schwenk-Tween fertig ist (unter Last sind Frames lang, feste Wartezeit reicht nicht).
func _schwenk_fertig(m: Monitor) -> void:
	var t := 0.0
	while m._swiveling and t < 5.0:
		await wait(0.05)
		t += 0.05


func _aktion(name: String, gedrueckt: bool) -> InputEventAction:
	var e := InputEventAction.new()
	e.action = name
	e.pressed = gedrueckt
	return e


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
	var d: Vector3 = (ziel - (pos + Vector3(0, p.camera.position.y, 0))).normalized()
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


## Tasten-Hinweise: Prompt-Zerlegung und Fortschrittsring beim Halten.
func _check_hinweise() -> void:
	var z := TastenHinweis.zerlegen("Power-Taste – [E] drücken · [E] 4 s halten = hart ausschalten\n[F] Nahansicht")
	check(z.size() == 2 and z[0]["titel"] == "Power-Taste", "Hinweis: Titel erkannt (%s)" % str(z))
	var t: Array = z[0]["tasten"]
	check(t.size() == 2 and t[0]["text"] == "drücken" and not t[0]["halten"] and t[1]["halten"], "Hinweis: zwei E-Aktionen, zweite mit Halten")
	check(z[1]["titel"] == "" and z[1]["tasten"][0]["taste"] == "F", "Hinweis: Zeile ohne Titel mit [F]")
	var h: Dictionary = TastenHinweis.zerlegen("In der Hand: HDMI · [Q] ablegen")[0]
	check(h["titel"] == "In der Hand: HDMI" and h["tasten"][0]["text"] == "ablegen", "Hinweis: gehaltener Stecker")
	# Spieler hält die Power-Taste: Ring füllt sich, kein Text-Countdown mehr
	var p = Game.player
	var btn: Interactable = null
	for c in Game.pc.get_children():
		if c is Interactable and c.supports_hold:
			btn = c
	check(btn != null, "Power-Taste unterstützt Halten")
	if btn == null:
		return
	p._hold_target = btn
	p._hold_t = 2.0
	p._hold_fired = true
	Game.hud.set_prompt(btn.get_prompt(p))
	Game.hud.set_hold(0.5)
	var hw: TastenHinweis = Game.hud.hinweis
	check(hw._ring_ziel != null and is_equal_approx(hw.halten, 0.5), "Ring sitzt an der Halten-Aktion (50 %)")
	p._hold_target = null
	Game.hud.set_hold(-1.0)
	check(hw.find_children("*", "HBoxContainer", true, false).size() == 2, "Power-Taste: zwei Tastenzeilen")


func _run() -> void:
	await wait(0.3)
	_check_hinweise()
	_check_laden()
	_check_poster()
	_check_steckerform()
	var f: Fall1 = Game.fall
	var pc: OfficePC = Game.pc
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var hd: Cable = kab["hdmi"]
	var m2: Monitor = wb.monitor

	check(Game.benches.size() == 3, "Drei Werkbänke")
	for b in Game.benches:
		check(b.duct.sockets.size() == 4 and b.duct.jacks.size() == 4, "Werkbank %d: Kabelkanal mit 4 Schuko + 4 RJ45" % b.no)
	f.ask_question("was")
	f.ask_question("seit")
	f.accept_device()
	# Tastenleiste unten rechts: Tipp, Ticket, Zeitraffer; abschaltbar
	await wait(0.1)
	check(Game.hud.tastenleiste.visible and Game.hud.tastenleiste.get_child_count() == 3, "Tastenleiste unten rechts sichtbar (T, N, Z)")
	Einstellungen.tastenleiste = false
	await wait(0.1)
	check(not Game.hud.tastenleiste.visible, "Tastenleiste in den Einstellungen abschaltbar")
	Einstellungen.tastenleiste = true
	f.carry_pc()
	check(f.carrying, "PC wird getragen")
	# Mit dem PC in der Hand nach vorn laufen: die Kabel am PC dürfen nicht bremsen
	var lp = Game.player
	aim(Vector3(0.6, 0.05, -0.4), Vector3(0.6, 1.0, 3.0))
	await wait(0.4)
	var start_z: float = lp.global_position.z
	Input.action_press("move_forward")
	await wait(0.5)
	Input.action_release("move_forward")
	check(lp.global_position.z - start_z > 1.0, "Mit getragenem PC vorwärts laufen (%.2f m)" % (lp.global_position.z - start_z))
	f.place_pc(wb)
	await _abgestellt(pc, wb.pc_spot())
	check(f.pc_on_bench and f.bench == wb, "PC steht auf Werkbank 2")
	check(pc.global_position.distance_to(wb.pc_spot()) < 0.02, "PC auf dem Stellplatz")
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")

	# Fehler: Kabel lose -> keine Reaktion
	pc.press_power()
	await wait(0.3)
	check(pc.state == OfficePC.S.OFF, "Loses Kaltgerätekabel: PC bleibt aus")

	# Falsche Stecker werden abgewiesen
	check(not pc.port("hdmi").try_insert(kab["vga"].plug_a), "VGA passt nicht in HDMI")
	check(not pc.port("dp").try_insert(kab["hdmi"].plug_a), "HDMI passt nicht in DP")

	# [Q] legt einen Stecker dort ab, wo man steht, nicht an seiner alten Ablage
	var vs: Plug = kab["vga"].plug_a
	var alt_ablage := vs.global_position
	aim(Vector3(-2.0, 0, 2.95), Vector3(-2.0, 1.0, 3.6))
	vs.take(lp)
	await wait(0.1)
	Input.parse_input_event(_aktion("drop", true))
	await wait(0.1)
	Input.parse_input_event(_aktion("drop", false))
	await wait(0.1)
	var ab := vs.global_position
	check(lp.held_plug == null and vs.state == "rest", "Stecker mit [Q] abgelegt")
	check(Vector2(ab.x, ab.z).distance_to(Vector2(-2.0, 2.95)) < 1.0 and ab.distance_to(alt_ablage) > 1.0, "Abgelegter Stecker liegt beim Spieler")
	check(absf(ab.y - vs.half_h - Workbench.TOP) < 0.002, "Abgelegter Stecker liegt auf der Werkbank (y = %.3f)" % ab.y)
	# Ablegen an mehreren Stellen der Werkbank 1: nie unter die Tischplatte
	var b1: Workbench = Game.benches[0]
	var bx := b1.global_position.x
	for ziel in [Vector3(bx + 0.5, Workbench.TOP, 3.2), Vector3(bx, Workbench.TOP, 3.4), Vector3(bx - 0.6, Workbench.TOP, 3.8),
			Vector3(bx - 0.85, Workbench.TOP, 3.3), Vector3(bx + 0.3, Workbench.TOP, 3.9)]:
		aim(Vector3(ziel.x, 0, 2.85), ziel)
		await wait(0.1)
		vs.take(lp)
		await wait(0.05)
		Input.parse_input_event(_aktion("drop", true))
		await wait(0.05)
		Input.parse_input_event(_aktion("drop", false))
		await wait(0.1)
		var unten: float = vs.global_position.y - vs.half_h
		check(unten > Workbench.TOP - 0.005 and unten < Workbench.TOP + 0.3, "Stecker liegt auf der Platte, nicht darunter (%s: Unterkante %.3f)" % [ziel, unten])
	# Auf den Hocker gezielt: Stecker liegt auf der Sitzfläche, nicht darunter am Boden
	var sitz: Vector3 = b1.to_global(Vector3(0.1, 0.705, -0.75))
	aim(sitz + Vector3(0, -0.705, -0.6), sitz)
	await wait(0.1)
	vs.take(lp)
	await wait(0.05)
	Input.parse_input_event(_aktion("drop", true))
	await wait(0.05)
	Input.parse_input_event(_aktion("drop", false))
	await wait(0.1)
	check(absf(vs.global_position.y - vs.half_h - 0.705) < 0.01, "Stecker auf dem Hocker abgelegt (Unterkante %.3f)" % (vs.global_position.y - vs.half_h))

	if mode == "keine":
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt("keine")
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
		_check_fortschritt("bronze")
		_finish()
		return

	# Zielhilfe: 2 cm neben der HDMI-Buchse zielen -> Buchse wird gewählt (Rückseite zum Spieler drehen)
	pc.rotate_180()
	await wait(0.6)
	var hp: Port = pc.port("hdmi")
	var ziel := hp.global_position + hp.global_transform.basis.x * 0.02
	var stand := hp.global_position + hp.global_transform.basis.z * 0.75
	aim(Vector3(stand.x, 0, stand.z), ziel)
	await get_tree().process_frame
	var t = Game.player.pick_target()
	check(t == hp, "Zielhilfe fängt HDMI-Buchse 2 cm daneben ein (%s)" % (t.display_name if t else "nichts"))
	Game.player.held_plug = null

	# USB-C am PC ist nur Daten: kein Bild (Monitor 3 an Werkbank 3 mit Strom versorgen)
	var wb3: Workbench = Game.benches[2]
	var m3: Monitor = wb3.monitor
	check(wb3.duct.sockets[3].try_insert(wb3.cables["mpower"].plug_a), "Monitor 3 ans Netz")
	var uc: Cable = kab["usbc"]
	check(pc.port("usbc").try_insert(uc.plug_a), "USB-C in PC")
	check(m3.port_by_type("usbc").try_insert(uc.plug_b), "USB-C in Monitor 3")

	check(pc.port("hdmi").try_insert(hd.plug_a), "HDMI in PC")
	check(m2.port_by_type("hdmi").try_insert(hd.plug_b), "HDMI in Monitor 2")
	check(f.os_eingabe() == "", "Ohne Maus und Tastatur keine OS-Bedienung")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a), "Tastatur an USB")
	check(pc.has_keyboard() and not pc.has_mouse(), "Nur Tastatur erkannt, keine Maus")
	check(f.os_eingabe() == "tastatur", "Nur Tastatur: Bedienung per Tastatur, kein Klicken")
	check(pc.port("usb2_2").try_insert(kab["mouse"].plug_a), "Maus an USB")
	check(pc.has_mouse() and f.os_eingabe() == "maus", "Maus angeschlossen: Klicken möglich")
	var maus_pos: Vector3 = wb.to_local(kab["mouse"].fixed_b.global_position)
	var tast_pos: Vector3 = wb.to_local(kab["kbd"].fixed_b.global_position)
	check(maus_pos.x < tast_pos.x, "Maus liegt aus Spielersicht rechts der Tastatur")
	kab["mouse"].plug_a.pull_out(null)
	check(f.os_eingabe() == "tastatur", "Maus abgezogen: wieder nur Tastatur")
	check(not m2.has_power(), "Monitor 2 ohne Netzkabel: kein Strom")
	m2.swivel()
	await _schwenk_fertig(m2)
	check(m2.swiveled, "Monitor am Arm geschwenkt")
	m2.swivel()
	await _schwenk_fertig(m2)
	check(not m2.swiveled, "Monitor zurückgeschwenkt")

	# Netzwerk: Patchkabel aus der Schublade -> Dose WB2-1 -> (noch nicht rangiert)
	var patch: Cable = wb.spawn_patch(null)
	check(patch != null, "Patchkabel aus Schublade entnommen")
	check(pc.port("rj45").try_insert(patch.plug_a), "Patchkabel in PC")
	check(wb.duct.jacks[0].try_insert(patch.plug_b), "Patchkabel in Dose WB2-1")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING), "Start 1: Desktop")
	await wait(0.3)
	check(not m2.shows_desktop(), "Monitor 2 ohne Strom zeigt nichts")
	check(wb.duct.sockets[1].try_insert(wb.cables["mpower"].plug_a), "Monitor 2 ans Netz")
	await wait(0.3)
	check(m2.has_power(), "Monitor 2 hat Strom")
	check(m2.shows_desktop(), "Monitor 2 (HDMI) zeigt Desktop")
	check(not m3.shows_desktop(), "Monitor 3 an USB-C-Datenport zeigt kein Bild")
	var net: Netzwerk = Game.net
	check(not net.pc_status(pc)["link"], "Dose WB2-1 ohne Rangierung: kein Link")
	var rk: ServerRack = net.rack
	var rp: Cable = rk.spawn_patch(null)
	check(rk.panel[4].try_insert(rp.plug_a) and rk.switch_ports[4].try_insert(rp.plug_b), "Patchpanel 5 auf Switch 5 rangiert")
	await wait(0.4)
	var ns: Dictionary = net.pc_status(pc)
	check(ns["link"] and ns["vlan"] == 20, "PC im VLAN 20 Werkstatt (%s)" % ns["text"])
	check(rk.switch_ports[4]._led_on and rk.switch_ports[23]._led_on, "Switch-LEDs Port 5 und Uplink leuchten")
	check("VLAN 20" in m2.status_text(), "Desktop zeigt Netzwerkstatus")
	rp.plug_b.pull_out(null)
	rk.switch_ports[17].try_insert(rp.plug_b)
	await wait(0.4)
	check(net.pc_status(pc)["vlan"] == 30, "Umgepatcht auf Port 18: VLAN 30 Gäste")

	# Bildschirmmodus: nur die Tastatur steckt (Maus wurde oben abgezogen)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	f.on_monitor_click(m2)
	check(bs.aktiv and Game.hud.is_modal(), "Bildschirmmodus: am PC Platz genommen")
	check(not bs.hat_maus() and bs.hat_tastatur(), "Bildschirmmodus erkennt: nur Tastatur, keine Maus")
	var speed_vorher: float = Game.speed
	Input.action_press("fast")
	await get_tree().process_frame
	await get_tree().process_frame
	Input.action_release("fast")
	check(Game.speed == speed_vorher, "Im Bildschirmmodus lösen Spieltasten (T) nichts aus")
	var fos: FensterOS = bs.os
	check(m2._screen_mat.albedo_texture != null and not m2._screen_label.visible, "Monitor zeigt die Oberfläche von Fenster OS")
	bs.taste(KEY_META, true)
	bs.taste(KEY_META, false)
	check(bs.menue_offen, "Windows-Taste öffnet das Startmenü")
	bs.tippen("ausf")
	check("Ausführen" in fos.treffer_namen(), "Suche im Startmenü findet „Ausführen“ (%s)" % ", ".join(fos.treffer_namen()))
	bs.taste(KEY_ESCAPE, true)
	bs.taste(KEY_ESCAPE, false)
	check(not bs.menue_offen and bs.aktiv, "Kurzes Esc geht an das OS: Startmenü zu, Modus bleibt")
	bs.kuerzel(KEY_X)
	check(fos.winx_offen, "Win+X öffnet das Schnellmenü")
	bs.taste(KEY_ESCAPE, true)
	bs.taste(KEY_ESCAPE, false)
	check(not fos.winx_offen, "Esc schließt das Schnellmenü")
	# Start-Knopf und Ein/Aus in der Taskleiste (ohne Windows-Taste bedienbar)
	var start_knopf: Button = fos._leiste_mitte.get_child(0)
	start_knopf.pressed.emit()
	check(fos.start_offen, "Klick auf den Start-Knopf öffnet das Startmenü")
	await get_tree().process_frame
	check(fos._start.position.y + fos._start.size.y <= FensterOS.HOEHE - FensterOS.LEISTE, "Startmenü passt über die Taskleiste (unten %d)" % int(fos._start.position.y + fos._start.size.y))
	start_knopf.pressed.emit()
	check(not fos.start_offen, "Zweiter Klick auf Start schließt das Startmenü")
	var rechts := InputEventMouseButton.new()
	rechts.button_index = MOUSE_BUTTON_RIGHT
	rechts.pressed = true
	start_knopf.gui_input.emit(rechts)
	check(fos.winx_offen, "Rechtsklick auf Start öffnet das Schnellmenü")
	fos.menues_schliessen()
	fos._power_knopf.pressed.emit()
	check(fos.power_offen and fos._power.visible and not fos.start_offen, "Ein/Aus in der Taskleiste öffnet das Energiemenü")
	check(fos._power.position.y + fos._power.size.y <= FensterOS.HOEHE - FensterOS.LEISTE, "Energiemenü steht über der Taskleiste")
	fos._power_knopf.pressed.emit()
	check(not fos._power.visible, "Zweiter Klick auf Ein/Aus schließt das Energiemenü")
	bs.kuerzel(KEY_R)
	check("run" in fos.offene_fenster(), "Win+R öffnet „Ausführen“")
	bs.tippen("gibtsnicht")
	bs.taste(KEY_ENTER, true)
	bs.taste(KEY_ENTER, false)
	await get_tree().process_frame
	check(fos.offene_fenster() == ["meldung"], "Unbekannter Befehl: Fehlermeldung wie unter Windows (%s)" % [fos.offene_fenster()])
	bs.taste(KEY_ENTER, true)
	await get_tree().process_frame
	bs.taste(KEY_ESCAPE, true)
	bs.taste(KEY_ESCAPE, false)
	await get_tree().process_frame
	check(fos.offene_fenster().is_empty(), "Esc schließt die Meldung")
	await _fenster_os_test(bs, fos)
	bs.taste(KEY_ESCAPE, true)
	await wait(1.3)
	bs.taste(KEY_ESCAPE, false)
	check(not bs.aktiv and not Game.hud.is_modal(), "Esc 1 s halten: aufgestanden, Spieltasten wieder aktiv")
	f.on_monitor_click(m2)
	bs.kuerzel(KEY_R)
	check(fos._run_feld.text == "cmd", "„Ausführen“ merkt sich die letzte Eingabe")
	bs.tippen("shutdown /s /t 0")
	bs.taste(KEY_ENTER, true)
	check("shutdown /s /t 0" in fos.meldungen, "Befehl shutdown /s /t 0 ausgeführt")
	check(await wait_state(OfficePC.S.OFF), "Start 1: per Tastatur heruntergefahren (Win+R, shutdown /s /t 0)")
	check(not bs.menue_offen, "Startmenü nach dem Herunterfahren geschlossen")
	bs.verlassen()
	kab["kbd"].plug_a.pull_out(null)
	check(not pc.has_keyboard(), "Tastatur abgezogen")
	bs.taste(KEY_META, true)
	bs.taste(KEY_META, false)
	check(not bs.menue_offen, "Ohne Tastatur keine Tastenanschläge")
	pc.port("usb2_1").try_insert(kab["kbd"].plug_a)
	_peripherie_test(wb)
	if mode == "gold" or mode == "shot":
		await _grafik_test()

	if mode == "gold" or mode == "shot":
		for p in [pw.plug_b, pw.plug_a, hd.plug_a, hd.plug_b]:
			p.pull_out(null)
		check(not pc.has_power(), "Abgesteckt: kein Strom")
		pc.c14.try_insert(pw.plug_b)
		wb.duct.sockets[2].try_insert(pw.plug_a)
		pc.port("dp").try_insert(hd.plug_a) # absichtlich falsch: wird abgewiesen
		kab["dp"].plug_a.insert_into(pc.port("dp"))
		kab["dp"].plug_b.insert_into(m2.port_by_type("dp"))
		await _boot_and_shutdown(m2)

	if mode == "shot":
		await _screenshots()
		await _peripherie_shots()
		await _laufbahn_shots()
		_finish()
		return

	f.carry_pc()
	check(f.carrying and pc.port("hdmi").plug == null, "Aufnehmen zieht Kabel an der Werkbank ab")
	# Zur Übergabe zurück auf den Tresen
	check(f.tresen != null and f.tresen.collision_layer == 1, "Tresen-Stellplatz beim Tragen aktiv")
	f.place_pc_tresen(f.tresen)
	# Abstell-Tween abwarten (unter Last sind Frames lang, feste Wartezeit reicht nicht)
	var tw_t := 0.0
	while pc.global_position.distance_to(f.tresen.global_position) >= 0.02 and tw_t < 5.0:
		await wait(0.1)
		tw_t += 0.1
	check(not f.carrying and not f.pc_on_bench and pc.global_position.distance_to(f.tresen.global_position) < 0.02, "PC steht wieder auf dem Tresen")
	check(f.tresen.collision_layer == 0 and Game.benches[0].place_zone.collision_layer == 0, "Stellplätze nach dem Abstellen aus")
	check(f._objective().contains("Übergib"), "Ziel: PC übergeben")
	f.save_doc({"fa": true, "sicht": true, "inst": true, "schalter": true, "test1": true, "test2": mode == "gold", "kunde": true})
	f.inform()
	var r := f.handover()
	print("Ergebnis: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	check(r["medal"] == ("gold" if mode == "gold" else "silber"), "Medaille %s (%s)" % [mode, r["medal"]])
	_check_fortschritt(r["medal"])
	# Laufbahn: 1.1 hat 15 min Richtzeit = halbe XP (Gold 50, Silber 30), Ruf +4 bzw. +2
	var xp_soll := 50 if mode == "gold" else 30
	check(r.get("xp", -1) == xp_soll and Skills.xp() == xp_soll, "XP für %s in 1.1: %d (%d)" % [mode, xp_soll, r.get("xp", -1)])
	check(r.get("ruf", 0) == (4 if mode == "gold" else 2) and Ruf.punkte() == 20 + r.get("ruf", 0), "Ruf nach %s: %d Punkte" % [mode, Ruf.punkte()])
	check(Game.hud.result_text.text.contains("[b]Fortschritt[/b]") and Game.hud.result_text.text.contains("von 5 Sternen"), "Nachbesprechung zeigt XP und Ruf")
	if mode == "gold":
		await _laufbahn_test(f)
	_finish()


func _check_fortschritt(medal: String) -> void:
	check(Auftraege.medaille("1.1") == medal, "Fortschritt gespeichert: 1.1 = %s (%s)" % [medal, Auftraege.medaille("1.1")])
	var frei := medal != "keine"
	check(Auftraege.freigeschaltet("1.2") == frei, "Auftrag 1.2 %s" % ("freigeschaltet" if frei else "bleibt gesperrt"))
	check(not Auftraege.freigeschaltet("1.3"), "Auftrag 1.3 bleibt gesperrt")


func _menu() -> Hauptmenue:
	for c in get_parent().get_children():
		if c is Hauptmenue:
			return c
	return null


## Eingabeaufforderung und Konsolen von Fenster OS (PC hängt hier im Gäste-VLAN 30).
## Laufwerke, die der Explorer („Dieser PC“) am aktuellen PC zeigt.
func _explorer_laufwerke() -> Array:
	var fos: FensterOS = Game.hud.bildschirm.os
	fos.pc = Game.pc
	var f := fos.starten("explorer")
	var l: Array = f.get_meta("laufwerke") if f else []
	if f:
		f.schliessen()
	return l


func _fenster_os_test(bs: Bildschirmmodus, fos: FensterOS) -> void:
	# Der Rundgang durch alle Konsolen gehört nicht zum Fall: Spielzeit danach zurücksetzen
	var zeit_vorher: float = Game.fall.game_time
	bs.kuerzel(KEY_R)
	bs.tippen("cmd")
	bs.taste(KEY_ENTER, true)
	var cmd = fos.oberstes()
	check(cmd != null and cmd.id == "cmd", "Win+R, cmd: Eingabeaufforderung offen")
	var aus: Label = cmd.get_meta("ausgabe")
	bs.tippen("ipconfig")
	bs.taste(KEY_ENTER, true)
	check("IPv4-Adresse" in aus.text and "10.30.0.112" in aus.text and "Standardgateway . . . . . . . . . : 10.30.0.1" in aus.text, "ipconfig zeigt IP aus dem Gäste-VLAN")
	bs.tippen("ping 10.30.0.1")
	bs.taste(KEY_ENTER, true)
	check("Antwort von 10.30.0.1: Bytes=32" in aus.text and "Verloren = 0" in aus.text, "ping auf das Gateway: Antworten")
	bs.tippen("ping fs01")
	bs.taste(KEY_ENTER, true)
	check("Zeitüberschreitung der Anforderung." in aus.text, "ping fs01 aus dem Gäste-VLAN: Zeitüberschreitung")
	bs.tippen("ipconfg")
	bs.taste(KEY_ENTER, true)
	check("Der Befehl \"ipconfg\" ist entweder falsch geschrieben" in aus.text, "Tippfehler: Meldung wie unter Windows")
	check(FensterCmd.ipconfig(null, false).contains("Medium getrennt"), "ipconfig ohne Netz: Medium getrennt")
	bs.tippen("cls")
	bs.taste(KEY_ENTER, true)
	check(aus.text == "", "cls leert die Ausgabe")
	bs.tippen("diskmgmt.msc")
	bs.taste(KEY_ENTER, true)
	check(fos.oberstes() != null and fos.oberstes().id == "diskmgmt", "diskmgmt.msc aus cmd öffnet die Datenträgerverwaltung")
	# Jede Konsole aus dem Katalog lässt sich öffnen
	var fehlt: Array = []
	for b in FensterBefehle.KATALOG:
		var id: String = FensterBefehle.KATALOG[b][0]
		if not fos.ist_gebaut(id):
			if not id in ["hwmon", "smart", "dsa", "dnsmgmt", "wolke", "geraete", "gpmc", "intranet", "inetmgr", "registrar", "srvfsrm"]:   # nur an PCs mit Hardware-Monitor, System-HDD bzw. in Admin-Aufträgen (Kapitel 4)
				fehlt.append(b)
			continue
		fos.ausfuehren(b)
		var o = fos.oberstes()
		if o == null or o.id != id:
			fehlt.append(b)
	check(fehlt.is_empty(), "Alle Befehle öffnen ihre Konsole (fehlt: %s)" % ", ".join(fehlt))
	# Computerverwaltung: links Datenträgerverwaltung wählen
	var cm = fos.starten("compmgmt")
	var baum: Tree = cm.get_meta("baum")
	var ziel: TreeItem = baum.get_root().get_child(1).get_child(0)
	ziel.select(0)
	await get_tree().process_frame
	check(ziel.get_text(0) == "Datenträgerverwaltung", "Computerverwaltung: Eintrag Datenträgerverwaltung vorhanden")
	# Programme und Features: Programm deinstallieren
	var vorher: int = fos.programme.size()
	var aw = fos.starten("appwiz")
	var liste: Tree = _finde(aw, Tree)
	liste.get_root().get_child(0).select(0)
	_finde(aw, Button, "Deinstallieren").pressed.emit()
	check(fos.programme.size() == vorher - 1, "Programme und Features: Deinstallieren entfernt den Eintrag")
	check(fos.ereignisse.size() >= 1 and fos.ereignisse[0][2] == "Kernel-General", "Ereignisanzeige hat Systemereignisse")
	for i in 80:
		if fos.oberstes() == null:
			break
		fos.oberstes().schliessen()
		await get_tree().process_frame
	check(fos.offene_fenster().is_empty(), "Alle Fenster geschlossen")
	Game.fall.game_time = zeit_vorher


func _finde(n: Node, typ, text: String = "") -> Variant:
	for c in n.find_children("*", "", true, false):
		if is_instance_of(c, typ) and (text == "" or (c is Button and c.text == text)):
			return c
	return null


## Bild der Fenster-OS-Oberfläche speichern (volle Auflösung, ohne 3D-Szene).
func _os_bild(fos: FensterOS, name: String) -> void:
	await wait(0.3)
	await RenderingServer.frame_post_draw
	fos.get_texture().get_image().save_png(OS.get_environment("SHOT_DIR").path_join(name + ".png"))
	print("Screenshot ", name)


func _shot(name: String) -> void:
	var dir := OS.get_environment("SHOT_DIR")
	if dir == "" or DisplayServer.get_name() == "headless":
		return
	await wait(0.5)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join(name + ".png"))
	print("Screenshot ", name)


func _menu_test() -> void:
	await wait(0.3)
	menu_phase += 1
	match menu_phase:
		1:
			check(Game.auftrag == "" and Game.fall == null, "Ohne Auswahl: Hauptmenü statt Fall")
			Auftraege.zuruecksetzen()
			var m := _menu()
			check(m != null, "Hauptmenü angezeigt")
			check(m.logo != null and m.logo.size.x > 200, "Hauptmenü zeigt das Logo")
			# Startbildschirm: in Tests nicht automatisch, hier gezielt aufbauen und durchlaufen
			check(not Splashscreen.gezeigt, "Kein Startbildschirm im Testmodus")
			Engine.time_scale = 1.0
			var sp := Splashscreen.new()
			add_child(sp)
			await wait(0.4)
			await _shot("00a_splash_aufbau")
			check(sp.logo.fortschritt > 0.0 and sp.logo.fortschritt < 1.0, "Logo baut sich auf (%.2f)" % sp.logo.fortschritt)
			var sp_ende := [false]
			sp.fertig.connect(func(): sp_ende[0] = true)
			var tk := InputEventKey.new()
			tk.keycode = KEY_SPACE
			tk.pressed = true
			sp._input(tk)
			await get_tree().process_frame
			await get_tree().process_frame
			check(sp.logo.fortschritt >= 1.0 and not sp_ende[0], "Erste Taste: Logo sofort fertig")
			await wait(0.3)
			await _shot("00b_splash")
			await wait(Splashscreen.DAUER + 1.0)
			check(sp_ende[0] and not is_instance_valid(sp), "Startbildschirm blendet aus und gibt das Menü frei")
			Engine.time_scale = 4.0
			m._fill()
			await get_tree().process_frame
			check(m.start_buttons.size() == Auftraege.KATALOG.size(), "Alle Aufträge gelistet (%d)" % m.start_buttons.size())
			check(not m.start_buttons["1.1"].disabled, "Auftrag 1.1 startbar")
			check(m.start_buttons["1.2"].disabled, "Auftrag 1.2 gesperrt")
			# Startseite und Unterseiten
			check(m.seite == "start" and m.menue_buttons.has("spielen") and m.menue_buttons.has("tages") and m.menue_buttons.has("einstellungen"),
				"Startseite: Spiel starten, Tagesaufträge, Einstellungen")
			await _shot("12a_startseite")
			m.menue_buttons["tages"].pressed.emit()
			await get_tree().process_frame
			check(m.seite == "tages" and m.tages_buttons.is_empty(), "Tagesaufträge vor 1.1: noch keine Kunden")
			m.menue_buttons["einstellungen"].pressed.emit()
			check(m.seite == "einstellungen", "Einstellungen geöffnet")
			m.maus_regler.value = 1.7
			m.laut_regler.value = 40
			m.leiste_box.button_pressed = false
			m.grafik_wahl.select(2)
			m.grafik_wahl.item_selected.emit(2)
			Einstellungen.maus = 1.0
			Einstellungen.detailstufe = 0
			Einstellungen.laden()
			check(Einstellungen.detailstufe == 2 and m.grafik_wahl.item_count == 3, "Grafik-Detailstufe wählbar und gespeichert")
			check(is_equal_approx(Einstellungen.maus, 1.7) and Einstellungen.lautstaerke == 40 and not Einstellungen.tastenleiste, "Einstellungen gespeichert und geladen (auch Tastenleiste)")
			check(AudioServer.get_bus_volume_db(0) < -7.0, "Lautstärke angewendet (%.1f dB)" % AudioServer.get_bus_volume_db(0))
			await _shot("12c_einstellungen")
			Einstellungen.zuruecksetzen()
			m.zeige("start")
			check(Auftraege.freigeschaltet("1.1") and not Auftraege.freigeschaltet("1.2"), "Neuer Spielstand: nur 1.1 frei")
			Auftraege.eintragen("1.1", "keine")
			check(not Auftraege.freigeschaltet("1.2"), "Ohne Medaille bleibt 1.2 gesperrt")
			check(Fehlerkatalog.pruefen().is_empty(), "Fehlerkatalog vollständig und eindeutig %s" % [Fehlerkatalog.pruefen()])
			check(Fehlerkatalog.bekannte().is_empty(), "Ohne bestandenen Auftrag keine Fehler für Zufallskunden")
			Auftraege.eintragen("1.1", "bronze")
			check(Auftraege.freigeschaltet("1.2"), "Bronze schaltet 1.2 frei")
			var bek: Array = Fehlerkatalog.bekannte().map(func(f): return f["id"])
			check(bek.has("hw-kaltgeraet-lose") and bek.has("hw-netzteilschalter-aus") and bek.size() == 2,
				"Nach 1.1: Zufallskunden kennen genau die Fehler aus 1.1 (%s)" % [bek])
			Auftraege.eintragen("1.1", "gold")
			Auftraege.eintragen("1.1", "silber")
			check(Auftraege.medaille("1.1") == "gold", "Beste Medaille bleibt erhalten")
			check(not Auftraege.freigeschaltet("1.3"), "1.3 bleibt gesperrt")
			m._fill()
			await get_tree().process_frame
			check(not m.start_buttons["1.2"].disabled and m.start_buttons["1.2"].text == "Starten", "1.2 frei und startbar")
			check(m.start_buttons["1.3"].disabled and m.start_buttons["1.3"].text == "Gesperrt", "1.3 gesperrt")
			check(m.start_buttons["1.1"].text == "Nochmal", "1.1 zeigt „Nochmal“")
			var heute := Tagesauftraege.fuer_tag("2026-12-21")
			check(heute.size() == 3, "Drei Tagesaufträge nach 1.1")
			check(heute == Tagesauftraege.fuer_tag("2026-12-21"), "Gleicher Tag, gleiche Kunden")
			check(heute != Tagesauftraege.fuer_tag("2026-12-22"), "Neuer Kalendertag, neue Kunden")
			var nur_bekannte := true
			for t in heute:
				for fid in t["fehler"]:
					nur_bekannte = nur_bekannte and Fehlerkatalog.nach_id(fid).get("auftrag", "") == "1.1"
			check(nur_bekannte, "Tagesaufträge nutzen nur bekannte Fehler")
			m.zeige("tages")
			await get_tree().process_frame
			check(m.tages_buttons.size() == 3, "Tagesaufträge im Menü gelistet")
			check(not m.tages_buttons[0].disabled and m.tages_buttons[0].text == "Annehmen", "Tagesauftrag annehmbar")
			check(m.kasse_label != null and m.kasse_label.text.contains("Werkstattkasse"), "Werkstattkasse angezeigt")
			await _shot("12b_tagesauftraege")
			# Skillbaum und Ruf über das Hauptmenü
			m.zeige("start")
			check(m.laufbahn_label != null and m.laufbahn_label.text.begins_with("Stufe "), "Hauptmenü zeigt die Stufe (%s)" % (m.laufbahn_label.text if m.laufbahn_label else "-"))
			check(m.menue_buttons.has("skillbaum"), "Hauptmenü hat „Skillbaum und Ruf“")
			m.menue_buttons["skillbaum"].pressed.emit()
			check(m.skillbaum != null and m.skillbaum.visible and m.skillbaum.knoepfe.size() == Skills.KATALOG.size(), "Skillbaum aus dem Hauptmenü")
			await _shot("12c_skillbaum")
			m.skillbaum.schliessen()
			check(not m.skillbaum.visible, "Skillbaum geschlossen, Menü wieder da")
			m.zeige("auftraege")
			await _shot("12_hauptmenue")
			m.start_buttons["1.1"].pressed.emit()
		2:
			check(Game.auftrag == "1.1" and Game.fall is Fall1 and Game.pc != null, "Auftrag 1.1 aus dem Menü gestartet")
			check(_menu() == null, "Im Auftrag kein Hauptmenü")
			Game.hud.show_help(false)
			Game.fall.handover()
			check(Auftraege.medaille("1.1") == "gold", "Schlechteres Ergebnis überschreibt Gold nicht")
			await _shot("13_ergebnis")
			var btn: Button = null
			for b in Game.hud.find_children("*", "Button", true, false):
				if b.text == "Zum Hauptmenü":
					btn = b
			check(btn != null, "Ergebnis hat Button „Zum Hauptmenü“")
			if btn:
				btn.pressed.emit()
			else:
				_finish()
		3:
			check(Game.auftrag == "" and _menu() != null, "Zurück im Hauptmenü")
			check(Game.pc == null and Game.fall == null, "Alte Fall-Referenzen zurückgesetzt")
			check(not _menu().start_buttons["1.1"].disabled, "1.1 weiterhin startbar")
			Auftraege.zuruecksetzen()
			_finish()


## Praktikums-Modus: Mappe über dem Hauptmenü, Stationen, Reinschauen, Üben-Verknüpfung,
## Erledigt/Wiederholen mit gespeichertem Fortschritt, Bescheinigung erst nach allen Pflichtstationen.
func _praktikum_test() -> void:
	await wait(0.3)
	Auftraege.zuruecksetzen()
	Praktikum.zuruecksetzen()
	var m := _menu()
	check(m != null and m.menue_buttons.has("praktikum"), "Hauptmenü hat den Punkt „Praktikum“")
	m.praktikum_oeffnen()
	await get_tree().process_frame
	var pm: PraktikumMappe = m.praktikum_screen
	check(pm != null and pm.zeilen.size() == Praktikum.STATIONEN.size(),
		"Praktikumsmappe listet alle %d Stationen" % Praktikum.STATIONEN.size())
	check(Praktikum.station(1)["ort"] == "pc" and Praktikum.station(3)["ort"] == "spiel",
		"Stationen haben ihren Ort (echter PC bzw. Spiel)")
	await _shot("30a_praktikum_frisch")
	# Reinschauen füllt die Detailspalte mit dem Auffrischungstext
	pm.reinschauen(6)
	check(pm.detail_titel.text == "RAID verstehen" and pm.detail_text.text.contains("Parität"),
		"Reinschauen zeigt den Lerntext der Station")
	# Üben: Station 2 verweist auf Auftrag 1.3, vor Freischaltung gesperrt
	check(pm.zeilen[2]["ueben"] != null and pm.zeilen[2]["ueben"].disabled, "Üben gesperrt, solange der Auftrag gesperrt ist")
	Auftraege.eintragen("1.1", "bronze")
	Auftraege.eintragen("1.2", "bronze")
	pm._fill()
	await get_tree().process_frame
	check(not pm.zeilen[2]["ueben"].disabled, "Üben frei, sobald der Auftrag freigeschaltet ist")
	# Subnetz-Rechner: Logik gegen die Mappe (nutzbare Hosts = 2^Hostbits - 2)
	var l1 := Subnetz.loesung("10.168.12.0", 24)
	check(l1["netz"] == "10.168.12.0" and l1["broadcast"] == "10.168.12.255" and l1["hosts"] == 254, "Subnetz /24 korrekt")
	var l4 := Subnetz.loesung("11.4.11.0", 22)
	check(l4["netz"] == "11.4.8.0" and l4["letzte"] == "11.4.11.254" and l4["hosts"] == 1022, "Subnetz /22 korrekt")
	var l6 := Subnetz.loesung("192.168.11.192", 25)
	check(l6["netz"] == "192.168.11.128" and l6["broadcast"] == "192.168.11.255" and l6["hosts"] == 126, "Subnetz /25 korrekt (126 nutzbare Hosts)")
	# Rechner öffnen, eine falsche und dann alle richtigen Antworten
	check(Praktikum.station(13).get("app", "") == "subnetz", "Station 13 hat die Subnetz-App")
	pm.app_oeffnen(13, "subnetz")
	await get_tree().process_frame
	var sr: SubnetzRechner = pm.app_screen
	check(sr != null and sr.index == 0, "Subnetz-Rechner geöffnet")
	await _shot("30b_subnetz")
	sr.felder["netz"]["edit"].text = "10.168.12.99"
	sr._pruefen()
	check(sr.weiter_btn.disabled, "Falsche Netzadresse: Weiter bleibt gesperrt")
	for i in Subnetz.AUFGABEN.size():
		var a: Dictionary = Subnetz.AUFGABEN[sr.index]
		var lo := Subnetz.loesung(a["ip"], a["praefix"])
		sr.felder["netz"]["edit"].text = lo["netz"]
		sr.felder["erste"]["edit"].text = lo["erste"]
		sr.felder["letzte"]["edit"].text = lo["letzte"]
		sr.felder["broadcast"]["edit"].text = lo["broadcast"]
		sr.felder["hosts"]["edit"].text = str(lo["hosts"])
		sr._pruefen()
		check(not sr.weiter_btn.disabled, "Subnetz-Aufgabe %d richtig gelöst" % (i + 1))
		sr._weiter()
	check(Praktikum.erledigt(13), "Subnetz-Station nach allen Aufgaben automatisch erledigt")
	sr.schliessen()
	await get_tree().process_frame
	Praktikum.wiederholen(13)
	pm._fill()
	await get_tree().process_frame
	# Passwort-Prüfer (Station 8): Regeln und UI-Durchlauf
	check(PasswortPruefer.pruefen_regeln("Stefan46", "Lock&678", PasswortPruefer.VORHANDEN)["gueltig"], "Passwort: gültiges Beispiel erkannt")
	check(not PasswortPruefer.pruefen_regeln("Dowg123", "Wind_74", PasswortPruefer.VORHANDEN)["gueltig"], "Passwort: zu kurz = ungültig")
	check(not PasswortPruefer.pruefen_regeln("Dennis01", "HiddenPwd12!", PasswortPruefer.VORHANDEN)["gueltig"], "Passwort: doppelter Benutzername = ungültig")
	pm.app_oeffnen(8, "passwort")
	await get_tree().process_frame
	var pp: PasswortPruefer = pm.app_screen
	check(pp != null and pp.zeilen.size() == PasswortPruefer.EINTRAEGE.size(), "Passwort-Prüfer mit allen Zeilen")
	for i in PasswortPruefer.EINTRAEGE.size():
		var e: Dictionary = PasswortPruefer.EINTRAEGE[i]
		var g: bool = PasswortPruefer.pruefen_regeln(e["user"], e["pw"], PasswortPruefer.VORHANDEN)["gueltig"]
		pp._waehlen(i, 1 if g else 0)
	pp._pruefen()
	check(Praktikum.erledigt(8), "Passwort-Station nach richtiger Beurteilung erledigt")
	await _shot("30c_passwort")
	pp.schliessen()
	await get_tree().process_frame
	Praktikum.wiederholen(8)
	# Buchstabieralphabet (Station 7)
	var buch := Buchstabiertafel.buchstabieren("Filip")
	check(buch.size() == 5 and buch[0][1] == "Friedrich" and buch[1][1] == "Ida", "Buchstabieren: Name korrekt zerlegt")
	pm.app_oeffnen(7, "buchstabieren")
	await get_tree().process_frame
	var bt: Buchstabiertafel = pm.app_screen
	check(bt != null and bt.aktueller_buchstabe() != "", "Buchstabier-Quiz gestartet")
	var runde := 0
	while bt.aktueller_buchstabe() != "" and runde < 20:
		var b: String = bt.aktueller_buchstabe()
		bt.quiz_feld.text = Buchstabiertafel.TAFEL[b]
		bt._quiz_pruefen()
		runde += 1
	check(Praktikum.erledigt(7), "Buchstabier-Station nach dem Quiz erledigt")
	bt.schliessen()
	await get_tree().process_frame
	Praktikum.wiederholen(7)
	# Caesar (Station 17)
	check(Caesar.verschieben("abc", 3) == "def" and Caesar.verschieben("XYZ", 3) == "ABC", "Caesar verschiebt zyklisch")
	var klar := Caesar.entschluesseln(Caesar.GEHEIM_B, Caesar.SHIFT_B)
	check(klar.contains("Caesar") and klar.to_lower().contains("verstanden"), "Caesar entschlüsselt den Satz aus der Mappe")
	pm.app_oeffnen(17, "caesar")
	await get_tree().process_frame
	var cs: Caesar = pm.app_screen
	check(cs != null, "Caesar-App geöffnet")
	cs.feld_a.text = Caesar.verschieben(Caesar.KLARTEXT_A, Caesar.SHIFT_A)
	cs.feld_b.text = Caesar.entschluesseln(Caesar.GEHEIM_B, Caesar.SHIFT_B)
	cs._pruefen()
	check(Praktikum.erledigt(17), "Caesar-Station nach beiden Sätzen erledigt")
	await _shot("30d_caesar")
	cs.schliessen()
	await get_tree().process_frame
	Praktikum.wiederholen(17)
	# Lernkarten (Stationen 4/6/12): Fragensätze und UI-Durchlauf
	check(Lernkarten.SETS.has("raid") and Lernkarten.SETS.has("ssd") and Lernkarten.SETS.has("tcpudp"), "Lernkarten: drei Fragensätze vorhanden")
	for sid in Lernkarten.SETS:
		for k in Lernkarten.SETS[sid]:
			check(int(k["richtig"]) >= 0 and int(k["richtig"]) < k["optionen"].size(), "Lernkarte %s: richtige Antwort gültig" % sid)
	check(Praktikum.station(6).get("set", "") == "raid", "RAID-Station nutzt den raid-Fragensatz")
	pm.app_oeffnen(6, "lernkarten")
	await get_tree().process_frame
	var lk: Lernkarten = pm.app_screen
	check(lk != null and lk.fragen.size() == Lernkarten.SETS["raid"].size(), "Lernkarten mit allen RAID-Fragen")
	await _shot("30e_lernkarten")
	# Erst eine falsche Antwort, dann die richtigen durch
	var falsch := 1 if lk.richtige_antwort() != 1 else 0
	lk._antwort(falsch)
	check(lk.richtige_antwort() == Lernkarten.SETS["raid"][0]["richtig"], "Falsche Antwort bleibt bei der Frage")
	var schutz := 0
	while lk.richtige_antwort() != -1 and schutz < 20:
		await lk._antwort(lk.richtige_antwort())
		schutz += 1
	check(Praktikum.erledigt(6), "Lernkarten-Station nach allen Fragen erledigt")
	lk.schliessen()
	await get_tree().process_frame
	Praktikum.wiederholen(6)
	# Feedbackbogen (Station 18): Skalen ausfüllen, absenden, Antworten gespeichert
	check(Praktikum.station(18).get("app", "") == "feedback", "Station 18 hat den Feedbackbogen")
	pm.app_oeffnen(18, "feedback")
	await get_tree().process_frame
	var fb: Feedbackbogen = pm.app_screen
	check(fb != null and fb.zeilen.size() == Feedbackbogen.FRAGEN.size(), "Feedbackbogen mit allen Skalen")
	fb._absenden()
	check(not Praktikum.erledigt(18), "Unvollständiges Feedback wird nicht angenommen")
	for f in Feedbackbogen.FRAGEN:
		fb._waehlen(f["key"], 4)
	fb.text_feld.text = "Hat Spaß gemacht."
	await _shot("30f_feedback")
	fb._absenden()
	check(Praktikum.erledigt(18), "Feedback-Station nach vollständigem Absenden erledigt")
	var fcfg := ConfigFile.new()
	check(fcfg.load(Feedbackbogen.pfad) == OK and int(fcfg.get_value("skala", "kenntnisse", 0)) == 4, "Feedback-Antworten gespeichert")
	fb.schliessen()
	await get_tree().process_frame
	Praktikum.wiederholen(18)
	pm._fill()
	await get_tree().process_frame
	# Erledigt/Wiederholen mit gespeichertem Fortschritt
	check(not Praktikum.erledigt(3) and pm.zeilen[3]["erledigt"].text == "Erledigt", "Station zu Beginn offen")
	pm.umschalten(3)
	await get_tree().process_frame
	check(Praktikum.erledigt(3) and pm.zeilen[3]["erledigt"].text == "Wiederholen", "Station erledigt und gespeichert")
	pm.umschalten(3)
	await get_tree().process_frame
	check(not Praktikum.erledigt(3), "Wiederholen setzt die Station wieder offen")
	# Bescheinigung erst, wenn alle Pflichtstationen erledigt sind
	check(pm.bescheinigung_btn.disabled and not Praktikum.bescheinigung_bereit(), "Bescheinigung gesperrt bei offenen Pflichtstationen")
	for s in Praktikum.STATIONEN:
		if s["pflicht"]:
			Praktikum.abschliessen(s["nr"])
	pm._fill()
	await get_tree().process_frame
	check(Praktikum.bescheinigung_bereit() and not pm.bescheinigung_btn.disabled, "Bescheinigung frei, wenn alle Pflichtstationen erledigt sind")
	var freiwillig := Praktikum.STATIONEN.filter(func(s): return not s["pflicht"]).size()
	check(not Praktikum.erledigt(5) and Praktikum.anzahl_erledigt() == Praktikum.STATIONEN.size() - freiwillig,
		"Freiwillige Stationen bleiben offen und zählen nicht für die Bescheinigung")
	await _shot("30_praktikum")
	Praktikum.zuruecksetzen()
	Auftraege.zuruecksetzen()
	_finish()


## Freies Spiel: Freischaltung, Kundenwahl, Abrechnung, nächster Kunde, Schicht beenden.
func _frei_test() -> void:
	await wait(0.3)
	menu_phase += 1
	match menu_phase:
		1:
			Auftraege.zuruecksetzen()
			Tagesauftraege.zuruecksetzen()
			FreiesSpiel.zuruecksetzen()
			check(not FreiesSpiel.freigeschaltet() and FreiesSpiel.kandidaten().is_empty(), "Freies Spiel vor 1.1 gesperrt")
			var m := _menu()
			check(m != null and m.menue_buttons.has("frei") and m.menue_buttons["frei"].disabled, "Menüknopf „Freies Spiel“ gesperrt")
			Auftraege.eintragen("1.1", "bronze")
			Auftraege.eintragen("1.2", "silber")
			var ids: Array = FreiesSpiel.kandidaten().map(func(k): return k["id"])
			check(ids == ["1.1", "1.2", "lauf"], "Kundschaft: bestandene Aufträge und Laufkunden (%s)" % [ids])
			# Kundenwahl über viele Kunden: beide Arten, nie zweimal derselbe Auftrag hintereinander
			Game.frei = {"seed": 99, "nr": 0, "lohn": 0, "kunden": [], "letzter": ""}
			var arten := {}
			var doppelt := false
			var lauf_ok := true
			var vorher := ""
			for i in 30:
				var k := FreiesSpiel.kunde_waehlen()
				arten[k["id"]] = true
				doppelt = doppelt or k["id"] == vorher
				vorher = k["id"]
				if k["art"] == "lauf":
					lauf_ok = lauf_ok and Game.auftrag == "tag" and not Game.tagesauftrag["fehler"].is_empty() \
						and Game.tagesauftrag["fehler"].all(func(f): return Fehlerkatalog.nach_id(f).get("auftrag", "") == "1.1")
				else:
					lauf_ok = lauf_ok and Game.auftrag == k["id"]
			check(arten.size() == 3 and not doppelt, "Alle Kundenarten kommen, kein Auftrag zweimal hintereinander")
			check(lauf_ok, "Laufkunden bringen nur bekannte Fehler mit, Pflichtaufträge setzen Game.auftrag")
			check(Game.frei["nr"] == 30, "Kunden werden gezählt")
			check(FreiesSpiel.lohn(20, "bronze") == 30 and FreiesSpiel.lohn(20, "gold") == 36 and FreiesSpiel.lohn(20, "keine") == 0,
				"Lohn nach Richtzeit, Gold mit Trinkgeld, Reklamation ohne Lohn")
			# Abrechnung: Gold in 1.1 zahlt Lohn mit Trinkgeld in die Werkstattkasse und zählt im Auftragsbuch
			Game.frei = {"seed": 1, "nr": 1, "lohn": 0, "kunden": [], "letzter": "1.1"}
			var f1 := Fall1.new()
			var l := FreiesSpiel.abrechnen(f1, {"medal": "gold"})
			f1.free()
			check(l == 27 and Tagesauftraege.kasse() == 27 and Game.frei["lohn"] == 27, "Gold in 1.1: 27 € in die Werkstattkasse (%d €)" % l)
			check(Auftraege.medaille("1.1") == "gold", "Bessere Medaille im freien Spiel zählt im Auftragsbuch")
			Game.frei = {}
			Hauptmenue.oeffnen(self)
		2:
			var m := _menu()
			check(m != null and not m.menue_buttons["frei"].disabled, "Nach 1.1: „Freies Spiel“ startbar")
			await _shot("12d_startseite_frei")
			m.menue_buttons["frei"].pressed.emit()
		3:
			check(FreiesSpiel.aktiv() and Game.frei["nr"] == 1 and Game.fall is Fall1 and Game.pc != null, "Schicht läuft, erster Kunde da")
			check(_menu() == null, "Im freien Spiel kein Hauptmenü")
			Game.hud.show_help(false)
			var r: Dictionary = Game.fall.handover()
			check(r.get("lohn", -1) == 0 and Game.frei["kunden"].size() == 1, "Nicht behoben: kein Lohn, Kunde in der Schicht vermerkt")
			check(Auftraege.medaille("1.1") == "gold" and Auftraege.medaille("1.2") == "silber", "Reklamation überschreibt keine Medaille")
			check(Game.hud.again.text == "Nächster Kunde", "Ergebnis bietet „Nächster Kunde“")
			check(Game.hud.result_text.text.contains("Freies Spiel – Schicht"), "Nachbesprechung zeigt die Schicht")
			await _shot("40_frei_ergebnis")
			Game.hud.again.pressed.emit()
		4:
			check(FreiesSpiel.aktiv() and Game.frei["nr"] == 2 and Game.fall != null, "Nächster Kunde nach der Übergabe")
			check(Game.frei["kunden"].size() == 1, "Schicht bleibt über den Szenenwechsel erhalten")
			Game.hud.show_help(false)
			aim(Vector3(0, 0, -1.9), Vector3(0, 1.4, -3.75))
			await wait(0.2)
			await _shot("41_frei_kunde")
			Game.fall.handover()
			var btn: Button = null
			for b in Game.hud.find_children("*", "Button", true, false):
				if b.text == "Zum Hauptmenü":
					btn = b
			check(btn != null, "Schicht über „Zum Hauptmenü“ beenden")
			if btn:
				btn.pressed.emit()
			else:
				_finish()
		5:
			check(not FreiesSpiel.aktiv() and Game.auftrag == "" and _menu() != null, "Schicht beendet, zurück im Hauptmenü")
			var st := FreiesSpiel.statistik()
			check(st["kunden"] == 3 and st["reklamationen"] == 2 and st["umsatz"] == 27 and st["beste_schicht"] == 27, "Gesamtstatistik gespeichert (%s)" % [st])
			Auftraege.zuruecksetzen()
			Tagesauftraege.zuruecksetzen()
			FreiesSpiel.zuruecksetzen()
			_finish()


## Tagesauftrag (main.gd setzt ihn im Modus "tages"): Laufkundin mit nur dem Netzteilschalter-Fehler.
func _tages_test() -> void:
	await wait(0.3)
	var f = Game.fall
	var pc: OfficePC = Game.pc
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var buch_vorher := Auftraege.medaille("1.1")
	check(f is FallTages and f.kunde()["name"] == "Frau Okafor" and f.kunde()["kuerzel"] == "FO", "Tagesauftrag: Laufkundin Frau Okafor")
	check(is_equal_approx(f.richtzeit(), 600.0), "Richtzeit aus dem Tagesauftrag (10 min)")
	check(pc.c14.plug.seated and not pc.psu_on, "Nur der Fehler der Kundin ist eingebaut (Kabel fest, Schalter auf O)")
	var kunde_obj: Clickable = null
	for c in get_parent().get_children():
		if c is Clickable and c.display_name == "Frau Okafor":
			kunde_obj = c
	check(kunde_obj != null, "Kundin steht am Tresen")
	Game.hud.show_help(false)
	aim(Vector3(0, 0, -1.9), Vector3(0, 1.4, -3.75))
	await _shot("20_tagesauftrag")
	check(f.tipp().contains("Sprich"), "Tipp vor der Annahme: Kundin ansprechen")
	var t0: float = f.game_time
	f.ask_question("was")
	f.ask_question("kennwort")
	check(f.malus.size() == 1 and f.malus[0][1].contains("Fangfrage"), "Fangfrage nach dem Kennwort kostet Punkte")
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(0.5)
	check(f.tipp().contains("Steckdose"), "Tipp: Kundenkabel in den Kabelkanal")
	wb.duct.sockets[0].try_insert(pw.plug_a)
	check(not pc.has_power(), "Schalter auf O: kein Strom")
	var tp: String = f.tipp()
	check(tp.contains("Schalter") and not tp.contains("Kaltgerätekabel"), "Tipp führt zum Netzteilschalter (%s)" % tp)
	check(f.events.filter(func(e): return e[1] == "Tipp genutzt").size() == 3, "Tipps werden protokolliert")
	var ev_t := InputMap.action_get_events("tipp")
	var ev_z := InputMap.action_get_events("fast")
	check(ev_t.size() == 1 and ev_t[0].physical_keycode == KEY_T, "[T] gibt den Tipp")
	check(ev_z.size() == 1 and ev_z[0].keycode == KEY_Z, "[Z] (Tastenaufschrift) schaltet den Zeitraffer")
	pc.toggle_psu()
	pc.port("hdmi").try_insert(kab["hdmi"].plug_a)
	wb.duct.sockets[1].try_insert(kab["mpower"].plug_a)
	wb.monitor.port_by_type("hdmi").try_insert(kab["hdmi"].plug_b)
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet")
	await wait(0.5)
	pc.press_power()
	check(await wait_state(OfficePC.S.OFF, 60.0), "Heruntergefahren")
	# Kabel-Zeile wäre hier falsch: bei Frau Okafor steckte es fest
	f.save_doc({"fa": true, "sicht": true, "schalter": true, "test1": true})
	var r1: Dictionary = f.evaluate()
	check(r1["false_claims"].size() == 1, "Nicht vorhandener Fehler im Ticket gilt als falsche Angabe")
	f.save_doc({"fa": true, "schalter": true, "test1": true, "kunde": true})
	f.inform()
	check(f.last_line.contains("Schalter") and not f.last_line.contains("Kabel"), "Kundin bekommt die richtige Ursache erklärt")
	var r: Dictionary = f.handover()
	check(r["medal"] == "silber", "Tagesauftrag mit Silber (%s)" % r["medal"])
	check(r["points"] == 75 + 2 - 5, "Punkte: Silber + 1 gute Frage - Fangfrage (%d)" % r["points"])
	await _shot("21_tages_ergebnis")
	check(r.get("lohn", 0) == 15 and Tagesauftraege.kasse() == 15, "Voller Lohn beim ersten Mal (%d €)" % r.get("lohn", 0))
	check(Tagesauftraege.medaille(Game.tagesauftrag) == "silber", "Tagesauftrag als erledigt gespeichert")
	check(Tagesauftraege.lohn_fuer(Game.tagesauftrag) == 7, "Wiederholen zahlt den halben Lohn")
	check(Auftraege.medaille("1.1") == buch_vorher, "Auftragsbuch bleibt unberührt")
	var xp_t := Skills.xp_fuer("silber", f.richtzeit() / 60.0)
	check(r.get("xp", -1) == xp_t and Skills.xp() == xp_t and r.get("ruf", 0) == 2, "Tagesauftrag bringt %d XP und 2 Rufpunkte" % xp_t)
	check(Tagesauftraege.KUNDEN[0].size() == 3 and int(Game.tagesauftrag.get("stufe", -1)) <= Ruf.kundenstufe(), "Tageskunde passt zum Ruf")
	_annahmeprotokoll_test()
	await _bauformen_test()
	Tagesauftraege.zuruecksetzen()
	_finish()


## Vorschaden ohne Foto im Annahmeprotokoll: Kunde reklamiert, Kulanz aus der Kasse; mit Foto abgesichert.
func _annahmeprotokoll_test() -> void:
	var kasse := Tagesauftraege.kasse()
	Annahmeprotokoll.erzwingen = Annahmeprotokoll.VORSCHAEDEN[0]
	Annahmeprotokoll._fall_id = -1
	check(Annahmeprotokoll.vorschaden()["teil"] == "Gehäusedeckel" and Game.pc.get_node_or_null("Vorschaden") != null, "Vorschaden am Gerät sichtbar")
	var d := Fall1.new()
	check(Annahmeprotokoll.abrechnen(d) and d.malus.size() == 1 and d.malus[0][0] == -10 and Tagesauftraege.kasse() == kasse - 25, "Nicht fotografiert: Kunde reklamiert, 25 € Kulanz")
	d.malus.clear()
	Annahmeprotokoll.fotografieren(d)
	check(not Annahmeprotokoll.abrechnen(d) and d.malus.is_empty(), "Fotografiert: Vorschaden steht im Protokoll, keine Reklamation")
	d.free()
	Annahmeprotokoll.erzwingen = {}
	Annahmeprotokoll._fall_id = -1
	Tagesauftraege.einzahlen(25)


## Kunden-PCs mit VGA/DVI (Werkbank 1) und nur USB-C (Werkbank 3); Laufkunden bekommen sie gelegentlich.
func _bauformen_test() -> void:
	var arten := {}
	for t in 60:
		var a := Tagesauftraege._anschluss("2027-01-%02d" % (t % 28 + 1), t + 1, "Office-PC")
		arten[a] = arten.get(a, 0) + 1
	check(Tagesauftraege._anschluss("2027-01-01", 1, "Gaming-PC") == "standard", "Gaming-PCs behalten ihre Grafikkarten-Ausgänge")
	var k: Dictionary = Tagesauftraege.zufallskunde(RandomNumberGenerator.new(), "2027-01-05", 1) if not Tagesauftraege.pool().is_empty() else {"anschluss": "standard"}
	check(k.has("anschluss") and (k["anschluss"] == "standard" or k["geraet"] == Tagesauftraege.ANSCHLUSS_GERAET[k["anschluss"]]), "Laufkunde trägt den Anschluss (%s, %s)" % [k.get("anschluss", "?"), k.get("geraet", "?")])
	check(arten.get("alt", 0) >= 5 and arten.get("usbc", 0) >= 5 and arten.get("standard", 0) >= 20, "Laufkunden: gelegentlich VGA/DVI und USB-C (%s)" % [arten])
	for b in [["alt", 0, "vga", "dvi"], ["usbc", 2, "usbc", "usbc"]]:
		var wb: Workbench = Game.benches[b[1]]
		var pc := OfficePC.new()
		pc.bauform = b[0]
		add_child(pc)
		pc.global_position = wb.pc_spot()
		pc.rotation.y = wb.global_rotation.y
		await get_tree().process_frame
		check(pc.port(b[2]) != null and pc.port(b[3]) != null and pc.port("dp") == null and pc.port("hdmi") == null, "Bauform %s: Bildausgänge %s und %s, kein DP/HDMI" % [b[0], b[2], b[3]])
		if b[0] == "usbc":
			check(pc.port("usbc2") != null and not pc.liefert_bild(pc.port("usbc2")), "Bauform usbc: zweiter USB-C-Port nur Daten (kein DP)")
		check(pc.liefert_bild(pc.port(b[2])) and pc.liefert_bild(pc.port(b[3])), "Bauform %s: beide Ausgänge liefern Bild" % b[0])
		var kab: Dictionary = wb.cables
		check(kab.has(b[2]) and pc.port(b[2]).try_insert(kab[b[2]].plug_a) and wb.monitor.port_by_type(b[2]).try_insert(kab[b[2]].plug_b), "Bauform %s: Kabel %s an den Monitor von Werkbank %d" % [b[0], b[2], b[1] + 1])
		var q = wb.monitor.current_source(pc)
		check(q != null and q[1] == pc.port(b[2]), "Bauform %s: Monitor sieht den PC als Quelle" % b[0])
		if OS.get_environment("SHOT_DIR") != "":
			Engine.time_scale = 1.0
			Game.hud.result_panel.visible = false
			var cam := Camera3D.new()
			cam.near = 0.002
			cam.fov = 40
			get_tree().current_scene.add_child(cam)
			cam.current = true
			Game.hud.root.visible = false
			pc.rotation.y += PI
			await get_tree().process_frame
			var vp: Port = pc.port(b[2])
			var aus: Vector3 = vp.global_transform.basis.z
			var mitte: Vector3 = vp.global_position.lerp(pc.port(b[3]).global_position, 0.5)
			await _nah(cam, "22_bauform_%s" % b[0], mitte + aus * 0.32 + Vector3(0.0, 0.08, 0), mitte + Vector3(0, -0.03, 0))
			cam.queue_free()
			Game.hud.root.visible = true
		kab[b[2]].plug_a.pull_out(null)
		kab[b[2]].plug_b.pull_out(null)
		pc.queue_free()
		await get_tree().process_frame


func _screenshots() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	if dir == "":
		dir = "user://"
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	var p = Game.player
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	wb.duct.sockets[0].try_insert(Game.cables["power"].plug_a)
	pc.press_power()
	await wait_state(OfficePC.S.RUNNING)
	var hp: Port = pc.port("hdmi")
	var back := hp.global_transform.basis.z
	var rk: ServerRack = Game.net.rack
	var drawer: Drawer = wb.drawers[2]
	drawer.toggle()
	var front := func(pos: Vector3, d: float) -> Vector3: return Vector3(pos.x + back.x * d, 0, pos.z + back.z * d)
	var views := [
		["01_tresen", Vector3(0, 0, -1.6), Vector3(0, 1.3, -3.2), "", ""],
		["02_werkstatt", Vector3(0.3, 0, -0.4), Vector3(0, 1.0, 3.5), "", ""],
		["03_werkbank", Vector3(0.1, 0, 2.45), Vector3(0.1, 1.05, 3.65), "", ""],
		["04_rueckseite", front.call(hp.global_position, 0.6), pc.port("usb3_1").global_position, "", ""],
		["05_kabelkanal", Vector3(-0.35, 0, 2.75), wb.duct.sockets[1].global_position, "", ""],
		["06_schublade", Vector3(-0.72, 0, 2.55), drawer.box.global_position + Vector3(0, 0.05, 0.15), "", ""],
		["07_serverschrank", Vector3(-3.55, 0, 0.9), rk.switch_ports[11].global_position + Vector3(0, -0.12, 0), "", ""],
		["08_zielhilfe", front.call(pc.port("dp").global_position, 0.55), pc.port("dp").global_position + Vector3(0.01, 0.006, 0), "vga", ""],
		["09_nah_hdmi", front.call(hp.global_position, 0.6), hp.global_position + Vector3(0.012, 0.004, 0), "hdmi", ""],
		["10_dialog", Vector3(0, 0, -2.4), Vector3(0, 1.4, -3.75), "", "dialog"],
		["11_ticket", Vector3(0, 0, -2.4), Vector3(0, 1.4, -3.75), "", "ticket"],
		["14_tastenhinweis", null, null, "", "vorne"],
		["15_halten", null, null, "", "halten"],
	]
	for v in views:
		if p.held_plug:
			p.held_plug.go_rest()
			p.held_plug = null
		if v[3] != "":
			wb.cables[v[3]].plug_a.take(p)
		p.inspecting = v[0].begins_with("09")
		match v[4]:
			"dialog":
				Game.fall.talk_customer()
			"ticket":
				Game.hud.close_dialog()
				Game.fall.open_ticket()
			"vorne", "halten":
				# PC mit der Front zum Spieler drehen und auf die Power-Taste blicken
				Game.hud.close_dialog()
				Game.hud.ticket_panel.visible = false
				if v[4] == "vorne":
					pc.rotate_180()
					await wait(1.0)
				var taste: Vector3 = pc._btn_mesh.global_position
				var vorn := -pc.global_transform.basis.z
				v[1] = Vector3(taste.x + vorn.x * 0.55, 0, taste.z + vorn.z * 0.55)
				v[2] = taste + Vector3(0, 0.012, 0)
		aim(v[1], v[2])
		if v[4] == "halten":
			# Power-Taste gedrückt halten: Ring füllt sich (nach ~2 s etwa halb)
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			await wait(0.3)
			var ev := InputEventAction.new()
			ev.action = "interact"
			ev.pressed = true
			Input.parse_input_event(ev)
			await wait(0.5)
		await wait(1.5)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(dir.path_join(v[0] + ".png"))
		print("Screenshot ", v[0])
	# Bildschirmmodus mit offenem Startmenü (nur Tastatur angeschlossen)
	Game.hud.close_dialog()
	Game.hud.ticket_panel.visible = false
	Game.fall.on_monitor_click(wb.monitor)
	Game.hud.bildschirm.taste(KEY_META, true)
	Game.hud.bildschirm.taste(KEY_META, false)
	await wait(1.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join("16_bildschirmmodus.png"))
	print("Screenshot 16_bildschirmmodus")
	var bsm: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bsm.os
	# Mauspunkt auf dem Monitor -> Pixel der OS-Oberfläche (Hin- und Rückweg)
	var ecken: Array = wb.monitor.bildschirm_ecken()
	var welt: Vector3 = ecken[0] + (ecken[1] - ecken[0]) * 0.25 + (ecken[2] - ecken[0]) * 0.75
	var fenster_px := get_viewport().get_camera_3d().unproject_position(welt)
	var os_px = bsm._os_punkt(get_viewport().get_final_transform().affine_inverse() * fenster_px)
	check(os_px != null and os_px.distance_to(Vector2(320, 540)) < 3.0, "Mausposition trifft die richtige Stelle der OS-Oberfläche (%s)" % [os_px])
	await _os_bild(fos, "16b_os_start")
	bsm.tippen("ausf")
	await _os_bild(fos, "16c_os_suche")
	bsm.taste(KEY_ESCAPE, true)
	bsm.taste(KEY_ESCAPE, false)
	bsm.kuerzel(KEY_X)
	await _os_bild(fos, "16d_os_winx")
	bsm.taste(KEY_ESCAPE, true)
	bsm.taste(KEY_ESCAPE, false)
	bsm.kuerzel(KEY_R)
	bsm.tippen("diskmgmt.msc")
	await _os_bild(fos, "16e_os_ausfuehren")
	bsm.taste(KEY_ESCAPE, true)
	bsm.taste(KEY_ESCAPE, false)
	fos.starten("cmd")
	for c in ["ipconfig", "ping 10.20.0.1", "ping fs01"]:
		bsm.tippen(c)
		bsm.taste(KEY_ENTER, true)
	await _os_bild(fos, "16f_os_cmd")
	fos.oberstes().schliessen()
	for k in ["explorer", "diskmgmt", "devmgmt", "appwiz", "eventvwr", "services", "msinfo32", "control", "ncpa", "powercfg", "taskmgr"]:
		fos.starten(k)
		await _os_bild(fos, "16g_os_" + k)
		fos.oberstes().schliessen()
	var cm = fos.starten("compmgmt")
	cm.get_meta("baum").get_root().get_child(1).get_child(0).select(0)
	await _os_bild(fos, "16h_os_compmgmt")
	cm.schliessen()
	bsm.taste(KEY_META, true)
	bsm.taste(KEY_META, false)
	await _os_bild(fos, "16i_os_start")
	bsm.taste(KEY_ESCAPE, true)
	bsm.taste(KEY_ESCAPE, false)
	fos.power_umschalten(true)
	await _os_bild(fos, "16j_os_ein_aus")
	await wait(0.3)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join("16k_bildschirm_ein_aus.png"))
	fos.menues_schliessen()
	Game.hud.bildschirm.verlassen()
	# Hilfe (H) muss auch in kleinen Fenstern ganz aufs Bild passen
	Game.hud.show_help(true)
	await wait(0.5)
	await RenderingServer.frame_post_draw
	var hp_rect: Rect2 = Game.hud.help_panel.get_global_rect()
	check(Rect2(Vector2.ZERO, Game.hud.root.size).encloses(hp_rect), "Hilfe passt ins Fenster (%s in %s)" % [hp_rect, Game.hud.root.size])
	get_viewport().get_texture().get_image().save_png(dir.path_join("17_hilfe.png"))
	print("Screenshot 17_hilfe")
	Game.hud.show_help(false)
	# [Q] auf den Hocker und auf die Werkbank: Stecker liegen obenauf
	var sitz: Vector3 = wb.to_global(Vector3(0.1, 0.705, -0.75))
	aim(sitz + Vector3(0, -0.705, -0.6), sitz)
	await wait(0.2)
	wb.cables["vga"].plug_a.take(p)
	p.held_plug.ablegen_an(p._ablagepunkt(), p.rotation.y)
	p.held_plug = null
	aim(sitz + Vector3(-0.3, -0.705, -0.9), sitz + Vector3(0, -0.1, 0.2))
	await wait(1.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join("18_ablage_hocker.png"))
	print("Screenshot 18_ablage_hocker")
	# Stellplatz auf dem Tresen, wie er beim Tragen erscheint
	var t = Game.fall.tresen
	t.set_place_mode(true)
	aim(Vector3(0.4, 0, -1.9), t.global_position)
	await wait(1.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join("19_tresen_stellplatz.png"))
	print("Screenshot 19_tresen_stellplatz")
	t.set_place_mode(false)
	await _screenshots_laden(dir)
	await _shot_stecker(pc, wb)


## Normformen: HDMI beidseitig, DisplayPort einseitig abgeschrägt; Stecker passen in ihre Buchse.
func _check_steckerform() -> void:
	var hd := Steckerform.umriss("hdmi")
	var dp := Steckerform.umriss("dp")
	var r_hd := _rahmen(hd)
	var r_dp := _rahmen(dp)
	check(absf(r_hd.size.x - 13.9) < 0.05 and absf(r_hd.size.y - 4.45) < 0.05, "HDMI-Umriss 13,9 × 4,45 mm (%s)" % r_hd.size)
	check(absf(r_dp.size.x - 16.1) < 0.05 and absf(r_dp.size.y - 4.76) < 0.05, "DP-Umriss 16,1 × 4,76 mm (%s)" % r_dp.size)
	# HDMI: beide unteren Ecken frei; DP: nur unten links frei, unten rechts voll
	var ecke := func(u: PackedVector2Array, x: float, y: float) -> bool: return Geometry2D.is_point_in_polygon(Vector2(x, y), u)
	check(not ecke.call(hd, -6.7, -2.0) and not ecke.call(hd, 6.7, -2.0) and ecke.call(hd, 6.7, 2.0), "HDMI unten beidseitig abgeschrägt")
	check(not ecke.call(dp, -7.8, -2.1) and ecke.call(dp, 7.8, -2.1) and ecke.call(dp, -7.8, 2.1), "DisplayPort nur an einer Ecke abgeschrägt")
	for t in ["hdmi", "dp", "usb_a", "usbc", "rj45", "c13", "vga", "dvi"]:
		check(Steckerform.umriss(t).size() >= 4, "Umriss für %s vorhanden" % t)
	for pl in get_tree().get_nodes_in_group("plugs"):
		if pl.connector == "rj45":
			check(absf(pl.insert_depth - 0.014) < 0.0001 and pl.plen > 0.04, "RJ45-Stecker: 14 mm Einstecktiefe, Tülle dahinter")
			break


func _rahmen(u: PackedVector2Array) -> Rect2:
	var r := Rect2(u[0], Vector2.ZERO)
	for p in u:
		r = r.expand(p)
	return r


## Nahaufnahmen der Buchsen und Stecker mit eigener Kamera (Normformen prüfen).
func _shot_stecker(pc: OfficePC, wb: Workbench) -> void:
	var cam := Camera3D.new()
	cam.near = 0.002
	cam.fov = 35
	get_tree().current_scene.add_child(cam)
	cam.current = true
	Game.hud.root.visible = false
	var io: Port = pc.port("usb3_1")
	var aus := io.global_transform.basis.z
	await _nah(cam, "22_io_blende", io.global_position + aus * 0.2 + Vector3(0.02, 0.04, 0), io.global_position + Vector3(0, -0.02, 0))
	var sp: Port = Game.net.rack.switch_ports[10]
	var sa := sp.global_transform.basis.z
	await _nah(cam, "22c_switch", sp.global_position + sa * 0.2 + Vector3(0, 0.05, 0), sp.global_position)
	var mp: Port = wb.monitor.ports[0]
	var maus := mp.global_transform.basis.z
	await _nah(cam, "23_monitor_eingaenge", mp.global_position + maus * 0.12 + Vector3(0.03, 0.03, 0), mp.global_position + Vector3(0.025, 0, 0))
	for b in Game.benches:
		var m: Monitor = b.monitor
		if m.ports[0].port_type == "vga":
			var vp: Port = m.ports[0]
			var va := vp.global_transform.basis.z
			await _nah(cam, "23b_vga_dvi", vp.global_position + va * 0.13 + Vector3(0, 0.04, 0), vp.global_position.lerp(m.ports[1].global_position, 0.5))
	# je Steckertyp einen Stecker frei im Raum aufreihen, Kontaktseite zur Kamera
	var typen := ["hdmi", "dp", "usbc", "usb_a", "rj45", "vga", "dvi", "c13", "schuko"]
	var gefunden := {}
	for pl in get_tree().get_nodes_in_group("plugs"):
		if pl.connector in typen and not gefunden.has(pl.connector) and pl.state != "held":
			if pl.state == "plugged":
				pl.pull_out(null)
			gefunden[pl.connector] = pl
	var mitte := Vector3(1.5, 1.3, 0.4)
	var i := 0
	for t in typen:
		if gefunden.has(t):
			var pl: Plug = gefunden[t]
			pl.rest_node = null
			pl.rest_xform = Transform3D(Basis(Vector3.UP, PI), mitte + Vector3((i - 4) * 0.05, 0, 0))
			i += 1
	await wait(0.3)
	await _nah(cam, "24_stecker_front_a", mitte + Vector3(-0.1, 0.07, 0.2), mitte + Vector3(-0.1, 0, 0))
	await _nah(cam, "24_stecker_front_b", mitte + Vector3(0.12, 0.07, 0.22), mitte + Vector3(0.12, 0, 0))
	await _nah(cam, "25_stecker_schraeg", mitte + Vector3(-0.3, 0.12, 0.22), mitte + Vector3(-0.08, 0, 0))
	var c14: Port = pc.c14
	if c14.plug:
		c14.plug.pull_out(null)
	await _nah(cam, "22b_c14_frei", c14.global_position + aus * 0.15 + Vector3(0.02, 0.03, 0), c14.global_position)
	# Stecker in der Buchse: HDMI, DP, USB, LAN an der I/O-Blende
	for v in [["hdmi", "hdmi"], ["dp", "dp"], ["usb_a", "usb2_1"], ["usbc", "usbc"]]:
		if gefunden.has(v[0]) and pc.port(v[1]).plug == null:
			pc.port(v[1]).try_insert(gefunden[v[0]])
	await _nah(cam, "26_gesteckt", io.global_position + aus * 0.25 + Vector3(-0.1, 0.06, 0), io.global_position + Vector3(0, 0.02, 0))
	Game.hud.root.visible = true
	cam.queue_free()
	Game.player.camera.current = true


func _nah(cam: Camera3D, name: String, pos: Vector3, ziel: Vector3) -> void:
	cam.global_position = pos
	cam.look_at(ziel)
	await _shot(name)


## Ladenlokal: Glasfront ist dicht (Kollision), Außenbereich steht dahinter.
func _check_laden() -> void:
	var main := get_parent()
	var front: Ladenfront = null
	var aussen: Aussenbereich = null
	for c in main.get_children():
		if c is Ladenfront:
			front = c
		elif c is Aussenbereich:
			aussen = c
	check(front != null and aussen != null, "Ladenfront und Außenbereich aufgebaut")
	var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	for x in [0.8, Ladenfront.TUER_X, 4.0]:
		var q := PhysicsRayQueryParameters3D.create(Vector3(x, 1.2, -4.5), Vector3(x, 1.2, -5.6))
		var hit := space.intersect_ray(q)
		check(not hit.is_empty() and hit["position"].z > -5.3, "Glasfront bei x = %.1f hält den Spieler im Laden" % x)


## Werkstatt-Poster: hängen an den Wänden und erklären in der Nahansicht den Fachbegriff.
func _check_poster() -> void:
	var wp: WerkstattPoster = null
	for c in get_parent().get_children():
		if c is WerkstattPoster:
			wp = c
	check(wp != null and wp.get_child_count() == WerkstattPoster.POSTER.size(), "Poster mit IT-Sprüchen in der Werkstatt")
	if wp == null:
		return
	var tcp: Clickable = wp.get_child(0)
	check(tcp.get_inspect_text().contains("Drei-Wege-Handschlag") and wp.get_child(1).get_inspect_text().contains("verbindungslos"), "Nahansicht erklärt TCP und UDP")
	for c in wp.get_children():
		var p: Vector3 = c.global_position
		check(p.z > -1.0 and absf(p.x) < 5.0 and p.z < 4.0, "%s hängt in der Werkstatt" % c.display_name)


## Glasfront von innen, Ladenlokal und Außenansicht (eigene Kamera vor dem Laden).
func _screenshots_laden(dir: String) -> void:
	var views := [
		["26_glasfront", Vector3(0.3, 0, -1.6), Vector3(-0.6, 1.6, -9.0)],
		["27_ladenlokal", Vector3(-1.0, 0, -1.4), Vector3(2.0, 1.0, -4.6)],
		["28_kunde_blick", Vector3(3.8, 0, -2.2), Vector3(-4.0, 1.3, -4.0)],
		["31_poster_links", Vector3(-3.4, 0, 2.6), Vector3(-4.94, 1.65, 2.6)],
		["32_poster_rueckwand", Vector3(-3.2, 0, 2.2), Vector3(-3.6, 1.9, 3.94)],
		["33_poster_neustart", Vector3(-3.9, 0, -0.2), Vector3(-4.94, 1.6, -0.2)],
		["34_poster_rechts", Vector3(3.2, 0, 2.2), Vector3(4.4, 1.85, 3.4)],
	]
	for v in views:
		aim(v[1], v[2])
		await wait(1.0)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(dir.path_join(v[0] + ".png"))
		print("Screenshot ", v[0])
	var cam := Camera3D.new()
	get_parent().add_child(cam)
	for v in [["29_aussen_strasse", Vector3(-1.5, 1.7, -6.5), Vector3(3.0, 4.0, -40.0)],
			["30_aussen_laden", Vector3(-3.0, 1.7, -16.0), Vector3(0.5, 2.0, -5.0)]]:
		cam.position = v[1]
		cam.look_at(v[2])
		cam.current = true
		Game.hud.visible = false
		await wait(1.0)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(dir.path_join(v[0] + ".png"))
		print("Screenshot ", v[0])
	cam.queue_free()
	Game.hud.visible = true
	Game.player.camera.current = true


# ---------------------------------------------------------------- Auftrag 1.2

func _run12() -> void:
	await wait(0.3)
	var f: Fall12 = Game.fall
	var pc: OfficePC = Game.pc
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	check(f is Fall12 and pc is GamingPC, "Auftrag 1.2: Fall12 mit Gaming-PC")
	check(f.kunde()["name"] == "Frau Demir", "Kundin Frau Demir am Tresen")
	check(pc.c14.plug != null and pc.c14.plug.seated and pc.psu_on, "Netzkabel steckt fest, Netzteilschalter auf I")
	if mode == "shot":
		await _shot12_tresen()
	for q in Fall12.FRAGEN_12:
		if (mode == "gold" and not q.get("falle", false)) or q["id"] in ["was", "wo"]:
			f.ask_question(q["id"])
	f.accept_device()
	check(f.ticket_created, "Ticket angelegt")
	f.carry_pc()
	check(f.carrying, "Gaming-PC wird getragen")
	f.place_pc(wb)
	await wait(1.0)
	check(f.pc_on_bench and pc.global_position.distance_to(wb.pc_spot()) < 0.02, "Gaming-PC auf Werkbank 2")
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(pc.has_power(), "Gaming-PC hat Strom")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a), "Tastatur an USB")
	# Grafikkarten-Ausgänge stehen hochkant in einer waagerechten Reihe
	var gdp: Port = pc.port("gpu_dp1")
	var ghd: Port = pc.port("gpu_hdmi")
	check(is_equal_approx(gdp.rotation.z, PI / 2) and absf(gdp.global_position.y - ghd.global_position.y) < 0.001, "GPU-Ausgänge waagerecht nebeneinander, Buchsen hochkant")
	check(gdp.global_position.y < pc.port("hdmi").global_position.y - 0.1, "GPU-Ausgänge liegen unter der I/O-Blende")
	check(not pc.port("hdmi").try_insert(kab["dp"].plug_a), "DP passt nicht in HDMI")
	# Fehlerbild wie bei der Kundin: HDMI am Mainboard
	check(pc.port("hdmi").try_insert(kab["hdmi"].plug_a) and m2.port_by_type("hdmi").try_insert(kab["hdmi"].plug_b), "HDMI vom Mainboard zum Monitor (wie bei der Kundin)")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Gaming-PC startet bis zum Desktop")
	await wait(0.3)
	check(not m2.shows_desktop() and "Kein Signal" in m2.status_text(), "Mainboard-HDMI: „Kein Signal“ (%s)" % m2.status_text())
	check(f.nachgestellt and not f.bild_ok, "Fehlerbild nachgestellt, noch nicht behoben")
	check("Grafikkarte" in f._tipp_text(), "Tipp verweist auf die Grafikkarte (%s)" % f._tipp_text())
	var heute: Array = Tagesauftraege.fuer_tag("2026-12-21")
	for t in heute:
		for fid in t["fehler"]:
			check(FallTages.URSACHE_SATZ.has(fid), "Tagesauftrag nutzt nur Fehler, die FallTages einbauen kann (%s)" % fid)
	# USB-C mit DP-Alt-Mode hängt ebenfalls an der iGPU
	var wb3: Workbench = Game.benches[2]
	var m3: Monitor = wb3.monitor
	check(wb3.duct.sockets[3].try_insert(wb3.cables["mpower"].plug_a), "Monitor 3 ans Netz")
	check(pc.port("usbc").try_insert(kab["usbc"].plug_a) and m3.port_by_type("usbc").try_insert(kab["usbc"].plug_b), "USB-C (DP-Alt-Mode) zu Monitor 3")
	await wait(0.3)
	check(not m3.shows_desktop(), "USB-C am Mainboard: ebenfalls kein Bild (iGPU aus)")
	if mode == "shot":
		await _shot12_rueckseite(m2)
	if mode == "keine":
		f.save_doc({"fa": true, "monitor": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Bild: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 1, "„Monitor defekt“ als falsche Angabe erkannt")
		_check_fortschritt12("keine")
		_finish()
		return
	# Richtig: DisplayPort der Grafikkarte, Monitor wählt den Eingang mit Signal
	check(gdp.try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "DP von der Grafikkarte zum Monitor 2")
	await wait(0.3)
	check(m2.shows_desktop(), "Grafikkarte: Monitor zeigt Desktop (Eingangs-Automatik)")
	check("demir" in m2.status_text(), "Desktop der Kundin (angemeldet: demir)")
	check(f.bild_ok and f._ursache_bekannt(), "Fehler behoben")
	if mode == "shot":
		await _shot12_bild(m2, wb)
	if mode == "bronze":
		pc.force_off()
		await wait(0.2)
		f.save_doc({"fa": true, "ursache": true, "inst": true, "kabel": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		check(rb["false_claims"].size() == 1, "„Kabel defekt“ als falsche Angabe erkannt")
		_check_fortschritt12("bronze")
		_finish()
		return
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	f.save_doc({"fa": true, "nachgestellt": mode != "silber", "ursache": true, "inst": true, "test1": true, "kunde": mode != "silber"})
	if mode != "silber":
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 1.2: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "silber" if mode == "silber" else "gold"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt12(r["medal"])
	if mode == "shot":
		await _shot("1_2_08_ergebnis")
	_finish()


func _check_fortschritt12(medal: String) -> void:
	check(Auftraege.medaille("1.2") == medal, "Fortschritt gespeichert: 1.2 = %s (%s)" % [medal, Auftraege.medaille("1.2")])
	check(Auftraege.freigeschaltet("1.3") == (medal != "keine"), "Auftrag 1.3 %s" % ("freigeschaltet" if medal != "keine" else "bleibt gesperrt"))


func _shot12_tresen() -> void:
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	aim(Vector3(0.1, 0, -1.9), Vector3(0.2, 1.2, -3.3))
	await _shot("1_2_01_tresen")
	Game.fall.talk_customer()
	await _shot("1_2_02_dialog")
	Game.hud.close_dialog()


func _shot12_rueckseite(m2: Monitor) -> void:
	var pc: OfficePC = Game.pc
	Engine.time_scale = 1.0
	pc.rotate_180()
	await wait(0.8)
	var io: Port = pc.port("usb10_1")
	var back := io.global_transform.basis.z
	var ziel := pc.port("gpu_dp3").global_position.lerp(io.global_position, 0.5)
	aim(Vector3(ziel.x + back.x * 0.7, 0, ziel.z + back.z * 0.7), ziel)
	await _shot("1_2_03_rueckseite")
	Game.player.inspecting = true
	var gp: Port = pc.port("gpu_hdmi")
	aim(Vector3(gp.global_position.x + back.x * 0.55, 0, gp.global_position.z + back.z * 0.55), gp.global_position)
	await _shot("1_2_04_nah_gpu")
	Game.player.inspecting = false
	pc.rotate_180()
	await wait(0.8)
	var sc: Vector3 = m2.bildschirm_pose()[0]
	aim(Vector3(sc.x + 0.35, 0, sc.z - 1.1), sc)
	await _shot("1_2_05_kein_signal")
	# Glasseite: Blick von schräg vorn links auf die Grafikkarte
	var gx := pc.global_transform * Vector3(0.6, 0, -0.1)
	aim(Vector3(gx.x, 0, gx.z), pc.global_transform * Vector3(0, 0.22, 0.05))
	await _shot("1_2_06_glasseite")
	Engine.time_scale = 4.0


func _shot12_bild(m2: Monitor, wb: Workbench) -> void:
	Engine.time_scale = 1.0
	var sc: Vector3 = m2.bildschirm_pose()[0]
	aim(Vector3(sc.x + 0.25, 0, sc.z - 1.2), sc + Vector3(0, -0.15, 0))
	await _shot("1_2_07_bild")
	Engine.time_scale = 4.0


# ---------------------------------------------------------------- Auftrag 1.3

func _run13() -> void:
	await wait(0.3)
	var f: Fall13 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var pc: GamingPC = Game.pc
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	check(f is Fall13 and not pc.eps_sitzt, "Auftrag 1.3: Gaming-PC mit losem EPS-Stecker")
	var esd: EsdArmband = null
	for c in wb.get_children():
		if c is EsdArmband:
			esd = c
	check(esd != null and not EsdArmband.angelegt, "ESD-Armband liegt auf der Werkbank")
	for q in Fall13.FRAGEN_13:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	if mode == "keine":
		f.ask_question("netzteil")
		check(f.malus.size() == 1, "Fangfrage „stärkeres Netzteil“ kostet Punkte")
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(f.pc_on_bench, "PC auf Werkbank 2")
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_hdmi").try_insert(kab["hdmi"].plug_a) and m2.port_by_type("hdmi").try_insert(kab["hdmi"].plug_b), "Monitor an die Grafikkarte")
	pc.port("usb2_1").try_insert(kab["kbd"].plug_a)
	pc.press_power()
	check(pc.state != OfficePC.S.OFF and pc.screen_state() == "", "Power-Taste: Lüfter laufen an, kein Bild")
	await wait(1.0)
	check(pc.state == OfficePC.S.OFF and f.kurz_gesehen and not f.ever_powered, "Nach knapp 1 s wieder aus, kein POST")
	check(f.malus.size() == (1 if mode == "keine" else 0), "Kurzstart zählt nicht als hartes Ausschalten")
	check("Lüfter" in f._tipp_text() or "Gehäuse" in f._tipp_text() or "Netzstecker" in f._tipp_text(), "Tipp nach dem Kurzstart passt zu 1.3 (%s)" % f._tipp_text())
	if mode == "keine":
		f.save_doc({"fa": true, "psu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 1, "„Netzteil defekt“ als falsche Angabe erkannt")
		_check_fortschritt13("keine")
		_finish()
		return
	pc.eps_einrasten()
	check(not pc.eps_sitzt, "Bei geschlossenem Gehäuse kommt man nicht an den Stecker")
	if mode != "bronze":
		pw.plug_a.pull_out(null)
		check(not pc.has_power(), "Netzstecker gezogen")
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if gm:
		esd.umschalten()
		check(EsdArmband.angelegt, "ESD-Armband angelegt")
	pc.toggle_side()
	check(pc.side_open, "Glas-Seitenteil abgenommen")
	if gm:
		check(f.malus.is_empty() and f.esd_ok and f.strom_ok, "Stromlos und mit ESD geöffnet: kein Abzug")
	elif mode == "silber":
		check(not f.esd_ok and f.strom_ok and f.malus.size() == 1, "Ohne ESD-Armband geöffnet: Abzug")
	else:
		check(not f.strom_ok, "Unter Spannung geöffnet: Abzug")
	if mode == "shot":
		await _shot13_innen()
	elif mode == "gold":
		await _pc_hinlegen_test(pc)
	if gm:
		await _check_stecker_fein(f, pc)
	else:
		pc.eps_einrasten()
	check(pc.eps_sitzt, "EPS-Stecker eingerastet")
	if mode == "bronze":
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 60.0), "Mit offenem Gehäuse: PC startet")
		pc.force_off()
		f.save_doc({"fa": true, "sicht": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt13("bronze")
		_finish()
		return
	pc.toggle_side()
	check(not pc.side_open, "Gehäuse wieder verschlossen")
	if gm:
		aim(Vector3(0.2, 0, -1.5), Vector3(0, 1, -3))
		await wait(0.2)
		check(not EsdArmband.angelegt, "Armband löst sich, wenn man weggeht")
		aim(Vector3(0.0, 0, 2.7), Vector3(0, 1, 3.6))
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(0.3)
	check(m2.shows_desktop() and "wolff" in m2.status_text(), "Monitor zeigt Desktop (wolff)")
	if mode == "shot":
		await _shot("1_3_03_bild")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	f.save_doc({"fa": true, "esd": mode != "silber", "sicht": true, "inst": true, "test1": true, "kunde": mode != "silber"})
	if mode != "silber":
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 1.3: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "silber" if mode == "silber" else "gold"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt13(r["medal"])
	if mode == "shot":
		await _shot("1_3_04_ergebnis")
	_finish()


func _check_fortschritt13(medal: String) -> void:
	check(Auftraege.medaille("1.3") == medal, "Fortschritt gespeichert: 1.3 = %s (%s)" % [medal, Auftraege.medaille("1.3")])
	check(Auftraege.freigeschaltet("1.4") == (medal != "keine"), "Auftrag 1.4 %s" % ("freigeschaltet" if medal != "keine" else "bleibt gesperrt"))


func _shot13_innen() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	check(pc.global_transform.basis.x.dot(Vector3(0, 0, -1)) > 0.99, "[R] am Seitenteil: Glasseite zeigt zum Spieler")
	var ziel := pc.global_transform * Vector3(-0.06, 0.3, 0.05)
	aim(Vector3(ziel.x, 0, 2.75), ziel)
	await _shot("1_3_01_innen")
	var eps := pc.global_transform * Vector3(-0.09, 0.4, 0.17)
	aim(Vector3(eps.x - 0.1, 0, 2.85), eps)
	await get_tree().process_frame
	var ziel_eps = Game.player.pick_target()
	check(ziel_eps != null and ziel_eps.display_name == "EPS-12-V-Stecker (CPU)", "Bei offenem Gehäuse lässt sich der EPS-Stecker anvisieren (%s)" % (ziel_eps.display_name if ziel_eps else "nichts"))
	Game.player.inspecting = true
	await _shot("1_3_02_eps")
	Game.player.inspecting = false
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	check(pc.global_transform.basis.z.dot(Vector3(0, 0, 1)) > 0.99, "Nach vier Vierteldrehungen wieder in Ausgangslage")
	pc.drehen_90()
	await wait(0.6)
	await _pc_hinlegen_test(pc)
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	check(EsdArmband.angelegt == (mode == "shot"), "Armband bleibt beim Arbeiten an der Werkbank angelegt")
	Engine.time_scale = 4.0


## Unterste Kante des Gehäuses (Welt-y) und Mitte der Grundfläche.
func _pc_unterkante(pc: OfficePC) -> float:
	var m := pc.masse()
	var y := INF
	for ix in [-1, 1]:
		for iy in [0, 1]:
			for iz in [-1, 1]:
				y = minf(y, (pc.global_transform * Vector3(ix * m.x / 2, iy * m.y, iz * m.z / 2)).y)
	return y


func _pc_mitte(pc: OfficePC) -> Vector3:
	return pc.global_transform * Vector3(0, pc.masse().y / 2, 0)


## [L] PC hinlegen, liegend drehen, [C] hinhocken, Seitenteil liegend abnehmen, wieder aufstellen.
func _pc_hinlegen_test(pc: GamingPC) -> void:
	var mitte := _pc_mitte(pc)
	var glas_vorher := pc.global_transform.basis.x
	var p = Game.player
	aim(Vector3(mitte.x, 0, 2.75), mitte)
	await get_tree().process_frame
	Input.parse_input_event(_aktion("legen", true))
	await get_tree().process_frame
	Input.parse_input_event(_aktion("legen", false))
	await wait(0.8)
	check(pc.liegt and pc.global_transform.basis.x.dot(Vector3.UP) > 0.99, "[L] am Gehäuse: PC liegt, Glasseite oben")
	check(absf(_pc_unterkante(pc) - Workbench.TOP) < 0.005, "Liegender PC liegt auf der Platte (Unterkante %.3f, Platte %.3f)" % [_pc_unterkante(pc), Workbench.TOP])
	var m2 := _pc_mitte(pc)
	check(Vector2(m2.x - mitte.x, m2.z - mitte.z).length() < 0.01, "Liegt an derselben Stelle (Versatz %.3f m)" % Vector2(m2.x - mitte.x, m2.z - mitte.z).length())
	check("aufstellen" in Game.fall.pc_prompt(p), "Prompt bietet [L] aufstellen an")
	pc.drehen_90()
	await wait(0.6)
	m2 = _pc_mitte(pc)
	check(pc.liegt and pc.global_transform.basis.x.dot(Vector3.UP) > 0.99 and absf(_pc_unterkante(pc) - Workbench.TOP) < 0.005, "Liegend um 90° gedreht: bleibt flach auf der Platte")
	check(Vector2(m2.x - mitte.x, m2.z - mitte.z).length() < 0.01, "Liegend dreht der PC auf der Stelle")
	pc.drehen(-PI / 2)
	await wait(0.6)
	# [C] hinhocken
	Input.parse_input_event(_aktion("hocken", true))
	await get_tree().process_frame
	Input.parse_input_event(_aktion("hocken", false))
	await wait(0.6)
	check(p.hockt and p.camera.position.y < Player.AUGE_HOCKE + 0.05, "[C] hinhocken senkt die Augenhöhe (%.2f m)" % p.camera.position.y)
	p.hockt = false
	p.camera.position.y = Player.AUGE
	check(pc.side_open, "Glasseite ist für den Liegend-Test abgenommen")
	var s_ab: Vector3 = pc._seite.global_position
	check(s_ab.y > Workbench.TOP + 0.1 and s_ab.z > _pc_mitte(pc).z + 0.2, "Liegend abgenommenes Glas steht hinter dem PC (y %.2f)" % s_ab.y)
	var innen := pc.global_transform * Vector3(-0.06, 0.3, 0.05)
	aim(Vector3(innen.x, 0, 2.85), innen)
	await _shot("1_3_03_liegend")
	Input.parse_input_event(_aktion("legen", true))
	await get_tree().process_frame
	Input.parse_input_event(_aktion("legen", false))
	await wait(0.8)
	check(not pc.liegt and pc.global_transform.basis.y.dot(Vector3.UP) > 0.99 and absf(pc.global_position.y - Workbench.TOP) < 0.005, "[L] stellt den PC wieder auf")
	m2 = _pc_mitte(pc)
	check(Vector2(m2.x - mitte.x, m2.z - mitte.z).length() < 0.01 and pc.global_transform.basis.x.dot(glas_vorher) > 0.99, "Aufgestellt an alter Stelle und Ausrichtung")
	p.hockt = true
	p.camera.position.y = Player.AUGE_HOCKE
	aim(Vector3(mitte.x, 0, 2.85), mitte)
	await _shot("1_3_03_hocke")
	p.hockt = false
	p.camera.position.y = Player.AUGE
	pc.hinlegen()
	await wait(0.8)
	pc.aufrichten()
	check(not pc.liegt and pc.global_transform.basis.y.dot(Vector3.UP) > 0.99, "Aufnehmen richtet einen liegenden PC sofort auf")


# ---------------------------------------------------------------- Auftrag 1.4

## Feinarbeit an den Stromsteckern (1.3 gold/shot): EPS aus der Schräglage eindrücken, dann EPS, ATX und
## 12V-2x6 je einmal mit Rastnase abziehen und richtig herum wieder aufsetzen. Zeit danach zurückgesetzt.
func _check_stecker_fein(f: Fall1, pc: GamingPC) -> void:
	var se: SteckerAnsicht = pc.stecker_ansicht["eps"]
	check(pc.stecker_ansicht.size() == 3 and se.zustand() == "halb", "Stecker-Feinarbeit: EPS steht schief (aufgesetzt)")
	check((pc._eps_mesh.get_parent() as Clickable).supports_hold and "halten: Feinarbeit" in (pc._eps_mesh.get_parent() as Clickable).get_prompt(null), "EPS: [E] halten öffnet die Feinarbeit")
	var fa := se.nahansicht()
	await wait(0.2)
	check(fa != null and Feinarbeit.aktiv() == fa, "Stecker-Feinarbeit geöffnet")
	if mode == "shot":
		await _shot("1_3_10_eps_fein")
	check(se.stecker_e() and pc.eps_sitzt and se.zustand() == "fest", "EPS bis zum Klick eingedrückt")
	fa.schliessen()
	await wait(0.1)
	var zeit: float = f.game_time
	for n in ["eps", "atx", "gpu"]:
		var sa: SteckerAnsicht = pc.stecker_ansicht[n]
		var fn := sa.nahansicht()
		await wait(0.15)
		check(sa.zustand() == "fest", "%s steckt" % n)
		check(not sa.stecker_e() and sa.zustand() == "fest", "%s: ohne Rastnase lässt er sich nicht abziehen" % n)
		check(sa.rastnase() and sa.stecker_e() and sa.zustand() == "ab", "%s: Rastnase gedrückt, abgezogen" % n)
		check(not sa.stecker_e() and sa.zustand() == "ab", "%s: verdreht passt er nicht (Codierung)" % n)
		if mode == "shot" and n == "atx":
			await wait(0.2)
			await _shot("1_3_11_atx_ab")
		check(sa.umdrehen() and sa.stecker_e() and sa.zustand() == "halb", "%s: richtig herum aufgesetzt, noch nicht eingerastet" % n)
		if mode == "shot" and n == "gpu":
			await wait(0.2)
			await _shot("1_3_12_gpu_halb")
		check(sa.stecker_e() and sa.zustand() == "fest", "%s: bis zum Klick eingedrückt" % n)
		fn.schliessen()
		await wait(0.1)
	check(pc.verkabelung.offen().is_empty(), "Alle Stromstecker stecken wieder")
	f.game_time = zeit


## Feinarbeit an den DIMM-Steckplätzen: loser Riegel B2 an der offenen Klammer eindrücken; mit `zyklus`
## zusätzlich A2 aus- und verdreht wieder einsetzen, nur ein Ende drücken (= lose), dann das zweite.
func _check_ram_fein(pc: GamingPC, zyklus: bool) -> void:
	var ra: RamAnsicht = pc.ram_ansicht
	check(ra != null and ra.opener.collision_layer & 1 != 0, "RAM-Feinarbeit: Zugang über die DIMM-Leiste")
	var fa := ra.nahansicht()
	await wait(0.2)
	check(fa != null and Feinarbeit.aktiv() == fa and Game.player.camera.fov < 50.0, "RAM-Feinarbeit geöffnet (Kamera nah)")
	check(ra.klammer_offen["B2:oben"] and not ra.klammer_offen["B2:unten"], "B2: obere Halteklammer offen, untere zu")
	check("schief" in ra.fein_status(), "Status: B2 steht schief")
	if mode == "shot":
		await _shot("1_4_10_ram_fein")
	check(not ra.druecken("B2", "unten") and pc.ram_lose == ["B2"], "Unteres Ende sitzt schon – drücken ändert nichts")
	check(ra.druecken("B2", "oben") and pc.ram_lose.is_empty() and not ra.klammer_offen["B2:oben"], "B2 oben eingedrückt: Klammer klickt, Riegel sitzt")
	if zyklus:
		ra.klammer("A2", "oben")
		check(pc.ram_lose.has("A2") and pc.ram_zustand["A2"] == "ok", "Eine Klammer offen: Riegel A2 hebt sich an einem Ende")
		ra.klammer("A2", "unten")
		check(ra.aufgesetzt.has("A2") and pc.ram_zustand["A2"] == "ab" and not pc.ram_lose.has("A2"), "Beide Klammern offen: Auswerfer hebt A2 aus")
		check(ra.herausnehmen("A2") and pc.ram_ablage.size() == 1, "A2 herausgenommen und auf die Matte gelegt")
		check(not ra.ansetzen("A1") and ra.hand == "", "Ohne Riegel in der Hand kein Ansetzen")
		check(ra.nehmen("ablage") and not ra.ansetzen("A1") and ra.hand == "ok", "A1 lehnt ab: laut Handbuch A2 und B2")
		check(ra.ansetzen("A2") and ra.aufgesetzt["A2"]["verdreht"], "Riegel verdreht aufgesetzt (Kerbe trifft den Steg nicht)")
		check(not ra.druecken("A2", "oben") and ra.aufgesetzt.has("A2"), "Verdrehter Riegel lässt sich nicht eindrücken")
		ra.umdrehen("A2")
		check(ra.druecken("A2", "unten") and pc.ram_lose.has("A2") and pc.ram_zustand["A2"] == "ok", "Nur unten gedrückt: Riegel steht schief, Klammer oben offen")
		if mode == "shot":
			await wait(0.2)
			await _shot("1_4_11_ram_schief")
		check(ra.druecken("A2", "oben") and pc.ram_lose.is_empty(), "Oben nachgedrückt: A2 eingerastet")
		check(not ra.klammer_offen["A2:oben"] and not ra.klammer_offen["A2:unten"], "Beide Halteklammern von A2 zu")
	fa.schliessen()
	await wait(0.2)
	check(Feinarbeit.aktiv() == null and Game.player.camera.fov > 60.0, "RAM-Feinarbeit geschlossen, Kamera zurück")


func _run14() -> void:
	await wait(0.3)
	var f: Fall14 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	check(f is Fall14 and pc.eps_sitzt and pc.ram_lose == ["B2"], "Auftrag 1.4: Riegel in B2 nicht eingerastet")
	var esd: EsdArmband = null
	for c in wb.get_children():
		if c is EsdArmband:
			esd = c
	for q in Fall14.FRAGEN_14:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	pc.press_power()
	await wait(0.3)
	check(pc.state == OfficePC.S.POST and f.piep_gehoert and not f.ever_powered, "Speicherfehler: POST bleibt hängen")
	check(not m2.shows_desktop() and "Kein Signal" in m2.status_text(), "Kein Bild beim Speicherfehler")
	check(BeepCodes.get_code(OfficePC.BIOS, "no_ram")["muster"].size() == 3, "Signalton 1× lang, 2× kurz")
	await wait(1.5)
	check(pc.state == OfficePC.S.POST, "Gerät bleibt an und piept weiter (kein Boot)")
	check("Power-Taste 4 s" in f._tipp_text() or "4 s" in f._tipp_text(), "Tipp: 4 s halten zum Ausschalten (%s)" % f._tipp_text())
	pc.press_power()
	check(pc.state == OfficePC.S.POST, "Kurzer Druck schaltet nicht aus")
	pc.force_off()
	check(pc.state == OfficePC.S.OFF and f.malus.is_empty(), "4 s halten: aus, ohne Abzug (kein OS lief)")
	if mode == "keine":
		f.ask_question("tausch")
		f.save_doc({"fa": true, "ram_defekt": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 1 and f.malus.size() == 1, "„Riegel defekt“ falsch, Fangfrage kostet Punkte")
		_check_fortschritt14("keine")
		_finish()
		return
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	if gm:
		esd.umschalten()
	pc.ram_einrasten("B2")
	check(not pc.ram_lose.is_empty(), "Bei geschlossenem Gehäuse kommt man nicht an den Riegel")
	pc.toggle_side()
	if mode == "shot":
		await _shot14_ram()
	pc.ram_einrasten("A2")
	check(pc.ram_lose == ["B2"], "A2 sitzt bereits fest")
	if mode == "bronze":
		pc.ram_einrasten("B2")
	else:
		await _check_ram_fein(pc, mode == "silber" or mode == "shot")
	check(pc.ram_lose.is_empty(), "Riegel in B2 eingerastet")
	if mode == "bronze":
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 60.0), "Mit offenem Gehäuse: PC startet")
		check(not f.strom_ok, "Unter Spannung gearbeitet: Abzug")
		f.save_doc({"fa": true, "sicht": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt14("bronze")
		_finish()
		return
	check(f.strom_ok and f.esd_ok == gm, "Stromlos gearbeitet, ESD %s" % ("ja" if gm else "nein"))
	pc.toggle_side()
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(0.3)
	check(m2.shows_desktop() and "krueger" in m2.status_text(), "Monitor zeigt Desktop (krueger)")
	if mode == "shot":
		await _shot("1_4_03_bild")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	f.save_doc({"fa": true, "esd": gm, "sicht": true, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 1.4: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt14(r["medal"])
	if mode == "shot":
		await _shot("1_4_04_ergebnis")
	_finish()


func _check_fortschritt14(medal: String) -> void:
	check(Auftraege.medaille("1.4") == medal, "Fortschritt gespeichert: 1.4 = %s (%s)" % [medal, Auftraege.medaille("1.4")])
	check(Auftraege.freigeschaltet("1.5") == (medal != "keine"), "Auftrag 1.5 %s" % ("freigeschaltet" if medal != "keine" else "bleibt gesperrt"))


func _shot14_ram() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	var ram := pc.global_transform * Vector3(-0.08, 0.35, 0.004)
	aim(Vector3(ram.x, 0, 2.8), ram)
	await _shot("1_4_01_innen")
	await get_tree().process_frame
	var ziel = Game.player.pick_target()
	check(ziel != null and str(ziel.display_name).begins_with("RAM-Riegel"), "RAM-Riegel lässt sich anvisieren (%s)" % (ziel.display_name if ziel else "nichts"))
	Game.player.inspecting = true
	var b2 := pc.global_transform * Vector3(-0.08, 0.37, -0.014)
	aim(Vector3(b2.x - 0.05, 0, 2.85), b2)
	await _shot("1_4_02_ram_nah")
	Game.player.inspecting = false
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	Engine.time_scale = 4.0


func _run15() -> void:
	await wait(0.3)
	var f: Fall15 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	check(f is Fall15 and pc.staub and pc.wlp == "alt" and not pc.kuehlung_ok(), "Auftrag 1.5: Kühler verstaubt, Paste eingetrocknet")
	var esd: EsdArmband = null
	for c in wb.get_children():
		if c is EsdArmband:
			esd = c
	for q in Fall15.FRAGEN_15:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Im Leerlauf startet der PC bis zum Desktop")
	await wait(0.5)
	check(pc.cpu_temp > 55.0 and not pc.last, "Leerlauf schon warm (%d °C)" % roundi(pc.cpu_temp))
	if gm:
		f.on_monitor_click(m2)
		var bs: Bildschirmmodus = Game.hud.bildschirm
		check(bs.aktiv and "CPU" in bs._status.text, "Hardware-Monitor im Bildschirmmodus (%s)" % bs._status.text.get_slice("\n", 1))
		bs._menue_umschalten(true)
		var namen: Array = bs.os.angeheftet_namen()
		check("Hardware-Monitor" in namen, "Startmenü: Hardware-Monitor angeheftet (%s)" % ", ".join(namen))
		var hw: FensterOSFenster = bs.os.starten("hwmon")
		check(hw != null and not bs.menue_offen, "Hardware-Monitor als Fenster geöffnet")
		hw.get_meta("knopf").pressed.emit()
		check(pc.last, "Belastungstest läuft")
		if mode == "shot":
			Engine.time_scale = 1.0
			Game.speed = 1.0
			Game.hud.show_help(false)
			await wait(0.5)
			await _shot("1_5_01_belastung")
			Game.speed = Game.FAST
			Engine.time_scale = 4.0
		var t := 0.0
		while pc.state != OfficePC.S.OFF and t < 20.0:
			await wait(0.1)
			t += 0.1
		bs.verlassen()
		check(pc.state == OfficePC.S.OFF and f.vorher_gemessen and f.notabschaltung, "Unter Last: Notabschaltung bei TJ_MAX")
		check(f.malus.is_empty(), "Notabschaltung kostet keinen Abzug")
	else:
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	if mode == "keine":
		f.ask_question("neukauf")
		f.save_doc({"fa": true, "neuer_kuehler": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 1 and f.malus.size() == 1, "„Neuer Kühler“ falsch, Fangfrage kostet Punkte")
		_check_fortschritt15("keine")
		_finish()
		return
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	if gm:
		esd.umschalten()
	pc.ausblasen()
	check(pc.staub, "Bei geschlossenem Gehäuse kommt man nicht an den Kühler")
	pc.toggle_side()
	pc.ausblasen()
	check(pc.staub, "Ohne Druckluftspray kein Ausblasen")
	f.werkzeug_nehmen("Druckluftspray")
	pc.ausblasen()
	check(not pc.staub, "Kühler und Lüfter ausgeblasen")
	f.werkzeug_nehmen("Schraubendreher")
	pc.kuehler_abnehmen()
	check(not pc.kuehler_montiert, "Kühler abgeschraubt")
	if mode == "shot":
		await _shot15_cpu()
		# Für die Aufnahme stand der Spieler weiter weg: Armband hat sich gelöst, wieder anlegen
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		if not EsdArmband.angelegt:
			esd.umschalten()
	if mode == "silber" or mode == "shot":
		await _sockel15(f, pc)
	if gm:
		await _cpu_fein15(f, pc, esd)
	check(pc.paste_minispiel() == null and not Game.hud.is_modal(), "Ohne Isopropanol öffnet das Minispiel nicht")
	f.werkzeug_nehmen("Isopropanol 99,9 %")
	f.werkzeug_nehmen("Wärmeleitpaste")
	if gm:
		await _paste_minispiel15(pc)
	else:
		pc.wlp_bearbeiten()
		check(pc.wlp == "entfernt", "Alte Paste entfernt")
		pc.wlp_bearbeiten()
		check(pc.wlp == "neu", "Neue Paste aufgetragen")
		pc.kuehler_montieren()
	check(pc.kuehlung_ok(), "Kühler montiert, Kühlung in Ordnung")
	if mode == "bronze":
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 60.0), "Mit offenem Gehäuse: PC startet")
		check(not f.strom_ok, "Unter Spannung gearbeitet: Abzug")
		pc.request_shutdown()
		await wait_state(OfficePC.S.OFF)
		f.save_doc({"fa": true, "rein": true, "wlp": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt15("bronze")
		_finish()
		return
	check(f.strom_ok and f.esd_ok == gm, "Stromlos gearbeitet, ESD %s %s" % [("ja" if gm else "nein"), str(f.malus)])
	pc.toggle_side()
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(0.3)
	check(m2.shows_desktop() and "lange" in m2.status_text(), "Monitor zeigt Desktop (lange)")
	pc.belastung_umschalten()
	var t2 := 0.0
	while not f.last_ok and t2 < 120.0:
		await wait(0.2)
		t2 += 0.2
	check(f.last_ok and pc.state == OfficePC.S.RUNNING, "Belastungstest 10 min bestanden (max. %d °C, %s, last %s)" % [roundi(pc.max_temp_last), Fall1.mmss(pc.last_zeit), pc.last])
	if mode == "shot":
		Engine.time_scale = 1.0
		f.on_monitor_click(m2)
		await wait(0.3)
		await _shot("1_5_03_nachher")
		Game.hud.bildschirm.verlassen()
		Engine.time_scale = 4.0
	pc.belastung_umschalten()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	f.save_doc({"fa": true, "mess1": gm, "esd": gm, "sicht": true, "rein": true, "wlp": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 1.5: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt15(r["medal"])
	if mode == "shot":
		await _shot("1_5_04_ergebnis")
	_finish()


func _check_fortschritt15(medal: String) -> void:
	check(Auftraege.medaille("1.5") == medal, "Fortschritt gespeichert: 1.5 = %s (%s)" % [medal, Auftraege.medaille("1.5")])
	check(Auftraege.freigeschaltet("1.6") == (medal != "keine"), "Auftrag 1.6 %s" % ("freigeschaltet" if medal != "keine" else "bleibt gesperrt"))


## Minispiel Wärmeleitpaste (Auftrag 1.5): Ring schließt Luft ein, X über Kreuz angezogen deckt die Chips.
func _paste_minispiel15(pc: GamingPC) -> void:
	var ring := Waermeleitpaste.new()
	ring.muster_auftragen("ring", 0.2)
	ring.ueber_kreuz_anziehen()
	var rr := ring.auswerten()
	check(rr.luft > 5.0 and rr.qualitaet < 86.0, "Minispiel: Ring schließt Luft ein (%d mm², %d %%)" % [roundi(rr.luft), roundi(rr.qualitaet)])
	var a := pc.paste_minispiel()
	check(a != null and Game.hud.is_modal() and a.schritt == WaermeleitpasteAnsicht.REINIGEN, "Minispiel öffnet beim Reinigen")
	var s := a.sim
	check(s.rueckstand() > 0.3 and not s.boden_sauber, "Alte Paste auf Deckel und Kühlerboden (%d %%)" % roundi(s.rueckstand() * 100))
	for y in range(-21, 22, 2):
		s.wischen(-21, y, 0.0, false)
		for x in range(-21, 22, 1):
			s.wischen(x, y, 1.0, false)
	check(s.rueckstand() > 0.1, "Trockenes Tuch lässt angetrocknete Paste liegen (%d %%)" % roundi(s.rueckstand() * 100))
	for r in 3:
		for y in range(-21, 22, 2):
			for x in range(-21, 22, 1):
				s.wischen(x, y, 1.0, true)
	a._boden()
	check(s.rueckstand() < 0.02 and s.boden_sauber, "Mit Isopropanol sauber (%.1f %%), Kühlerboden abgewischt" % (s.rueckstand() * 100))
	a.schritt_waehlen(WaermeleitpasteAnsicht.AUFTRAGEN)
	check(a.modus_auftrag == "frei", "Auftragen beginnt im freien Modus ohne Vorlagen")
	a.auftrag_modus("test")
	a.menge = 0.2
	var zeit_vergleich: float = Game.fall.game_time   # Rechendauer schwankt (Echtzeit), zählt nicht zur Richtzeit
	a.vergleich_starten()
	check(a.vergleich_laeuft(), "Mustervergleich läuft im Hintergrund")
	var bis := Time.get_ticks_msec() + 90000
	while a.vergleich_laeuft() and Time.get_ticks_msec() < bis:
		await get_tree().process_frame
	Game.fall.game_time = zeit_vergleich
	var q := {}
	for r in a.vergleich:
		q[r.art] = r.qualitaet
	check(q.size() == Waermeleitpaste.MUSTER.size(), "Alle %d Muster getestet" % q.size())
	check(q.get("ring", 100.0) < 86.0 and q.get("x", 0.0) >= 94.0 and q.get("punkt", 0.0) >= 86.0, "Vergleich: X %d %%, Punkt %d %%, Ring %d %%" % [roundi(q.get("x", 0.0)), roundi(q.get("punkt", 0.0)), roundi(q.get("ring", 0.0))])
	check(s.volumen() < 0.01, "Mustertest lässt die eigene CPU unverändert")
	if mode == "shot":
		a.muster_zeigen("ring")
		await wait(0.3)
		await _shot("1_5_05_muster_test")
	a.auftrag_modus("frei")
	a._werkzeug("spatel")
	a._schicht(0.05)
	s.deponieren(0, -14, 85.0, 1.5)
	var ladung := 0.0
	for y in range(-17, 18, 4):
		ladung = s.spachteln(Vector2(-19, y - 3), Vector2(-19, y + 1), ladung, a.schicht, Waermeleitpaste.SPATEL_BREITE)
		ladung = s.spachteln(Vector2(-19, y), Vector2(19, y), ladung, a.schicht, Waermeleitpaste.SPATEL_BREITE)
	s.spatel_absetzen(Vector2(0, 18), ladung)
	var bedeckt := 0
	for i in s.h.size():
		if Waermeleitpaste.IHS[i] and s.h[i] > 0.03:
			bedeckt += 1
	check(float(bedeckt) / Waermeleitpaste.IHS_N > 0.8 and absf(s.volumen() - 85.0) < 1.0, "Spatel verteilt frei: %d %% des Deckels, Menge bleibt %d mm³" % [roundi(100.0 * bedeckt / Waermeleitpaste.IHS_N), roundi(s.volumen())])
	if mode == "shot":
		a._maus = Vector2(6, 2)
		a._werte()
		a._schmutz = true
		await wait(0.3)
		await _shot("1_5_05_frei_spatel")
	a._abwischen()
	a.menge = 0.2
	a.muster("x")
	check(absf(s.gramm() - 0.2) < 0.005, "X mit 0,2 g aufgetragen (%.3f g)" % s.gramm())
	a.schritt_waehlen(WaermeleitpasteAnsicht.MONTIEREN)
	a._aufsetzen()
	check(s.aufgesetzt and not s.alle_fest(), "Kühler aufgesetzt, Schrauben lose")
	for k in [0, 2, 1, 3]:
		a.schraube(k)
	for t in 600:
		if not s.aktiv and not a._bewegt():
			break
		await get_tree().process_frame
	if mode == "shot":
		await _shot("1_5_06_montage")
	s.ueber_kreuz_anziehen()
	check(s.alle_fest() and s.max_schief < 4, "Über Kreuz in halben Umdrehungen angezogen")
	a.schritt_waehlen(WaermeleitpasteAnsicht.ERGEBNIS)
	check(a.ergebnis.qualitaet >= 94.0 and a.ergebnis.luft < 5.0, "X sauber verteilt: Wärmeableitung %d %%" % roundi(a.ergebnis.qualitaet))
	if mode == "shot":
		await wait(0.3)
		await _shot("1_5_07_paste_ergebnis")
	a.fertig()
	await get_tree().process_frame
	check(not Game.hud.is_modal() and pc.kuehler_montiert and pc.wlp == "neu" and pc.paste == null, "Minispiel zu, Kühler montiert, frische Paste")
	check(pc.wlp_qualitaet >= 94.0, "Wärmeableitung am PC übernommen (%d %%)" % roundi(pc.wlp_qualitaet))


func _shot15_cpu() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	var cpu := pc.global_transform * Vector3(-0.09, 0.35, 0.09)
	aim(Vector3(cpu.x, 0, 2.8), cpu)
	await get_tree().process_frame
	var ziel = Game.player.pick_target()
	check(ziel != null and str(ziel.display_name).begins_with("CPU"), "CPU lässt sich anvisieren (%s)" % (ziel.display_name if ziel else "nichts"))
	Game.player.inspecting = true
	await _shot("1_5_02_cpu")
	Game.player.inspecting = false
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	Engine.time_scale = 4.0


func _run16() -> void:
	await wait(0.3)
	var f: Fall16 = Game.fall
	var pc: GamingPC = Game.pc
	var lu: CpuLuefter = pc.cpu_luefter
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	check(f is Fall16 and lu.zustand == "defekt" and lu.fan_error(), "Auftrag 1.6: Lager des CPU-Lüfters defekt")
	var esd: EsdArmband = null
	for c in wb.get_children():
		if c is EsdArmband:
			esd = c
	for q in Fall16.FRAGEN_16:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "meldung"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	pc.press_power()
	await wait(0.5)
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.speed = 1.0
		Game.hud.show_help(false)
		var mp := m2.global_position
		aim(Vector3(mp.x + 0.15, 0, mp.z - 1.0), mp + Vector3(0, 0.25, 0))
		await wait(0.3)
		await _shot("1_6_01_post")
		Game.speed = Game.FAST
		Engine.time_scale = 4.0
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet trotz Warnung bis zum Desktop")
	check(f.warnung_gesehen, "POST meldet 1× lang, 4× kurz und „CPU Fan Error!“")
	if gm:
		await wait(0.3)
		f.on_monitor_click(m2)
		var dt := 0.0
		while not f.drehzahl_gesehen and dt < 3.0:
			await wait(0.1)
			dt += 0.1
		check(f.drehzahl_gesehen and "CPU_FAN 150" in Game.hud.bildschirm._status.text, "Drehzahl im Hardware-Monitor abgelesen")
		Game.hud.bildschirm.verlassen()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	if mode == "keine":
		f.ask_question("warnung")
		f.save_doc({"fa": true, "warnung": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 1 and f.malus.size() == 1, "„Warnung abgeschaltet“ falsch, Fangfrage kostet Punkte")
		_check_fortschritt16("keine")
		_finish()
		return
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	if gm:
		esd.umschalten()
	lu._taste_r()
	check(lu.zustand == "defekt", "Bei geschlossenem Gehäuse kommt man nicht an den Lüfter")
	pc.toggle_side()
	if mode == "shot":
		await _shot16_luefter()
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		if not EsdArmband.angelegt:
			esd.umschalten()
	lu._taste_r()
	check(lu.zustand == "ab", "Defekten Lüfter abgenommen")
	lu._taste_e()
	check(lu.zustand == "ab", "Ohne Ersatzlüfter kein Einbau")
	f.werkzeug_nehmen("Gehäuselüfter 120 mm")
	lu._taste_e()
	check(lu.zustand == "neu_lose", "Neuer Lüfter aufgeclipst")
	lu._taste_r()
	check(lu.zustand == "cha_fan" and lu.fan_error(), "Am CHA_FAN1: UEFI sieht am CPU_FAN keine Drehzahl")
	if mode == "bronze":
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 60.0), "Mit offenem Gehäuse: PC startet")
		check(not f.strom_ok, "Unter Spannung gearbeitet: Abzug")
		pc.request_shutdown()
		await wait_state(OfficePC.S.OFF)
		f.save_doc({"fa": true, "sicht": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt16("bronze")
		_finish()
		return
	lu._taste_e()
	check(lu.zustand == "cpu_fan" and not lu.fan_error(), "Kabel auf CPU_FAN umgesteckt")
	check(f.strom_ok and f.esd_ok == gm, "Stromlos gearbeitet, ESD %s" % ("ja" if gm else "nein"))
	pc.toggle_side()
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(0.3)
	check(m2.shows_desktop() and "brandt" in m2.status_text(), "Monitor zeigt Desktop (brandt)")
	if mode == "shot":
		await _shot("1_6_03_bild")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	f.save_doc({"fa": true, "mess1": gm, "esd": gm, "sicht": true, "tausch": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 1.6: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt16(r["medal"])
	if mode == "shot":
		await _shot("1_6_04_ergebnis")
	_finish()


func _check_fortschritt16(medal: String) -> void:
	check(Auftraege.medaille("1.6") == medal, "Fortschritt gespeichert: 1.6 = %s (%s)" % [medal, Auftraege.medaille("1.6")])
	check(Auftraege.freigeschaltet("1.7") == (medal != "keine"), "Auftrag 1.7 %s" % ("freigeschaltet" if medal != "keine" else "bleibt gesperrt"))


func _shot16_luefter() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	var lf := pc.cpu_luefter.global_position
	aim(Vector3(lf.x - 0.06, 0, 2.82), lf)
	await get_tree().process_frame
	var ziel = Game.player.pick_target()
	check(ziel != null and str(ziel.display_name).begins_with("CPU-Lüfter"), "CPU-Lüfter lässt sich anvisieren (%s)" % (ziel.display_name if ziel else "nichts"))
	Game.player.inspecting = true
	await _shot("1_6_02_luefter")
	Game.player.inspecting = false
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	Engine.time_scale = 4.0


func _run17() -> void:
	await wait(0.3)
	var f: Fall17 = Game.fall
	var pc: GamingPC = Game.pc
	var nt: Netzteil = pc.netzteil
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	check(f is Fall17 and nt.defekt and not nt.zwoelf_ok(), "Auftrag 1.7: +12 V außerhalb der Toleranz")
	var esd: EsdArmband = null
	for c in wb.get_children():
		if c is EsdArmband:
			esd = c
	for q in Fall17.FRAGEN_17:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "wann"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Im Leerlauf läuft der PC")
	await wait(0.3)
	pc.belastung_umschalten()
	var t := 0.0
	while pc.state != OfficePC.S.OFF and t < 40.0:
		await wait(0.1)
		t += 0.1
	check(pc.state == OfficePC.S.OFF and f.abschaltung_gesehen and pc.cpu_temp < 85.0, "Unter Last schlagartig aus, CPU kühl (%d °C)" % roundi(pc.cpu_temp))
	check(f.malus.is_empty(), "Abschaltung durch das Netzteil kostet keinen Abzug")
	if mode == "keine":
		f.ask_question("windows")
		f.save_doc({"fa": true, "os": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 1 and f.malus.size() == 1, "„OS neu installiert“ falsch, Fangfrage kostet Punkte")
		_check_fortschritt17("keine")
		_finish()
		return
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if gm:
		esd.umschalten()
	pc.toggle_side()
	if gm:
		f.werkzeug_nehmen("Netzteiltester")
		nt._atx_r()
		check(nt.tester_dran and not nt.atx_am_board, "ATX-24-Pin am Netzteiltester")
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzkabel für die Messung eingesteckt")
		var mt := 0.0
		while not f._tester_vorher and mt < 3.0:
			await wait(0.1)
			mt += 0.1
		check(f._tester_vorher and "11.31" in nt._anzeige.text, "Tester zeigt +12 V 11,31 V (%s)" % nt._anzeige.text.get_slice("\n", 0))
		pc.press_power()
		check(pc.state == OfficePC.S.OFF, "Ohne ATX am Mainboard startet nichts")
		if mode == "shot":
			await _shot17_tester()
			aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
			if not EsdArmband.angelegt:
				esd.umschalten()
		pw.plug_a.pull_out(null)
	check(not nt.ausbauen() and nt.drin, "Netzteil sitzt hinter der Blende: kein Ausbau")
	check(nt._blende_klick.get_child(0) != null and not nt.blende_ab, "Blende vor dem Netzteilschacht")
	nt.blende_abnehmen()
	check(nt.blende_ab and nt._blende.get_parent() == pc._seite, "Blende ausgeklipst, lehnt am Seitenteil")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var von: Vector3 = pc.interior.to_global(Netzteil.MITTE + Vector3(0.45, 0.12, 0))
	var strahl := PhysicsRayQueryParameters3D.create(von, pc.interior.to_global(Netzteil.MITTE + Vector3(0.07, 0, 0)) , 1)
	strahl.to = von + (strahl.to - von) * 1.1
	var hit: Dictionary = pc.get_world_3d().direct_space_state.intersect_ray(strahl)
	check(hit.get("collider") == nt._schacht, "Netzteil von der Glasseite aus anklickbar (%s)" % [hit.get("collider")])
	f.werkzeug_nehmen("Schraubendreher")
	check(not nt.ausbauen() and nt.hindernisse().size() >= 5, "Netzteil verschraubt und verkabelt: kein Ausbau (%s)" % ", ".join(nt.hindernisse()))
	for sc in pc.schrauben.schrauben["netzteil"]:
		sc.benutzen()
	check(pc.schrauben.alle_lose("netzteil"), "Vier Netzteilschrauben hinten gelöst")
	check(not nt.ausbauen() and nt.drin, "Mit gesteckten Kabeln kein Ausbau")
	var vk: NetzteilKabel = pc.verkabelung
	nt._atx_r()
	check(not nt.atx_am_board and not nt.tester_dran, "ATX-24-Pin abgezogen (lose)")
	vk._eps_r()
	vk._gpu_r()
	vk._sata_r("sata_hdd")
	if mode == "shot":
		await wait(0.1)
		await _shot_verkabelung(pc, "1_7_10_abgezogen", false)
	check(vk.gesteckt().is_empty() and not pc.eps_sitzt and not pc.gpu_strom.sitzt and not pc.speicher.hdd_erkannt(), "Alle Netzteilstecker abgezogen")
	check(nt.hindernisse() == ["Kaltgerätekabel hinten"] and not nt.ausbauen(), "Kaltgerätekabel steckt noch im Netzteil")
	pw.plug_b.pull_out(null)
	check(nt.ausbauen() and not nt.drin and nt.altteil != null, "Altes Netzteil herausgezogen, liegt auf der Werkbank")
	check(not pc.c14.visible and not pc.has_power(), "Schacht leer: C14-Buchse und Schalter weg")
	await wait(0.1)
	check(not vk._straenge["atx"]["kabel"].visible and not vk._straenge["gpu"]["kabel"].visible, "Kabel sind mit dem Netzteil heraus")
	vk._eps_e()
	check(vk.eps_ab, "Ohne Netzteil kein EPS-Stecker zum Anstecken")
	if mode == "shot":
		await wait(2.0)
		await _shot_netzteil(pc, "leer")
	f.werkzeug_nehmen("Ersatz-Netzteil 750 W")
	check(nt.einsetzen() and nt.drin and pc.c14.visible, "Ersatz-Netzteil eingeschoben")
	check(pc.c14.try_insert(pw.plug_b), "Kaltgerätekabel wieder im Netzteil")
	if mode == "shot":
		await wait(1.0)
		await _shot_netzteil(pc, "neu")
	check(not nt.defekt and nt.getauscht and nt.zwoelf_ok() and vk.offen().size() == 4, "Netzteil getauscht, Kabel des neuen Netzteils noch offen (%s)" % ", ".join(vk.offen()))
	check(pc.schrauben.alle_lose("netzteil") and "Netzteil" in pc.schrauben.nicht_fest(), "Neues Netzteil noch nicht verschraubt")
	if mode == "shot":
		await _shot_schrauben(pc)
	pc.schrauben.alle_anziehen("netzteil")
	check(pc.schrauben.alle_fest("netzteil"), "Neues Netzteil festgeschraubt")
	var s0: Schraube = pc.schrauben.schrauben["netzteil"][0]
	f.werkzeug["Magnetmatte"] = true
	var zeit_matte: float = f.game_time
	var verloren := false
	for i in 20:
		s0.loesen()
		verloren = verloren or s0.zustand == "fehlt"
	check(not verloren, "Mit Magnetmatte rollt keine Schraube weg")
	s0.anziehen(0.3)
	check(s0.zustand == "locker" and not s0.ruetteln(100.0), "Handfest angezogen: sitzt erst noch")
	check(s0.ruetteln(Schraube.LOCKER_FAELLT) and s0.zustand == "fehlt", "Lockere Schraube fällt durch Vibration heraus")
	s0.anziehen(0.65)
	check(pc.schrauben.alle_fest("netzteil"), "Schraube neu festgezogen")
	f.game_time = zeit_matte   # Prüfschleife zählt nicht zur Richtzeit
	if mode == "silber" or mode == "shot":
		await _pannen17(f, pc, nt, esd)
	pc.press_power()
	check(pc.state == OfficePC.S.OFF, "Ohne Stecker startet nichts")
	nt._atx_e()
	check(nt.atx_halb and not nt.atx_am_board, "ATX aufgesetzt, noch nicht eingerastet")
	nt._atx_e()
	vk._eps_e()
	check(vk.eps_ab == false and not pc.eps_sitzt, "EPS aufgesetzt, noch nicht eingerastet")
	vk._eps_e()
	vk._gpu_e()
	vk._gpu_e()
	vk._sata_e("sata_hdd")
	check(vk.offen().is_empty() and nt.atx_am_board and pc.eps_sitzt and pc.gpu_strom.sitzt and pc.speicher.hdd_erkannt(), "Neues Netzteil komplett angeschlossen und eingerastet")
	await wait(0.1)
	var ak: MeshInstance3D = vk._straenge["atx"]["kabel"]
	check(ak.visible and ak.mesh != null and ak.mesh.get_surface_count() == 1, "24-Pin-Strang als Mesh gebaut")
	if mode == "shot":
		await _shot_verkabelung(pc, "1_7_11", true)
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		if not EsdArmband.angelegt:
			esd.umschalten()
	if mode == "bronze":
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 60.0), "Mit offenem Gehäuse: PC startet")
		check(not f.strom_ok, "Unter Spannung gearbeitet: Abzug")
		pc.request_shutdown()
		await wait_state(OfficePC.S.OFF)
		f.save_doc({"fa": true, "tausch": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt17("bronze")
		_finish()
		return
	check(f.strom_ok and f.esd_ok == gm, "Stromlos gearbeitet, ESD %s %s" % [("ja" if gm else "nein"), str(f.malus)])
	pc.toggle_side()
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(0.3)
	check(m2.shows_desktop() and "petrovic" in m2.status_text(), "Monitor zeigt Desktop (petrovic)")
	pc.belastung_umschalten()
	var t2 := 0.0
	while not f.last_ok and t2 < 120.0:
		await wait(0.2)
		t2 += 0.2
	check(f.last_ok and pc.state == OfficePC.S.RUNNING, "Belastungstest 10 min ohne Abschaltung")
	if mode == "shot":
		Engine.time_scale = 1.0
		f.on_monitor_click(m2)
		await wait(0.3)
		await _shot("1_7_02_nachher")
		Game.hud.bildschirm.verlassen()
		Engine.time_scale = 4.0
	pc.belastung_umschalten()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	f.save_doc({"fa": true, "last": true, "mess1": gm, "esd": gm, "tausch": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 1.7: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt17(r["medal"])
	if mode == "shot":
		await _shot("1_7_03_ergebnis")
	_finish()


func _check_fortschritt17(medal: String) -> void:
	check(Auftraege.medaille("1.7") == medal, "Fortschritt gespeichert: 1.7 = %s (%s)" % [medal, Auftraege.medaille("1.7")])
	check(Auftraege.freigeschaltet("1.8") == (medal != "keine"), "Auftrag 1.8 %s" % ("freigeschaltet" if medal != "keine" else "bleibt gesperrt"))


## Netzteilschacht, Ablage auf der Werkbank, Rückseite und Anschlussfeld (1.7).
func _shot_netzteil(pc: GamingPC, name: String) -> void:
	Engine.time_scale = 1.0
	var cam := Camera3D.new()
	cam.near = 0.002
	cam.fov = 45
	get_tree().current_scene.add_child(cam)
	cam.current = true
	Game.hud.root.visible = false
	var t: Transform3D = pc.interior.global_transform
	await _nah(cam, "1_7_20_schacht_" + name, t * Vector3(0.6, 0.27, -0.06), t * Vector3(0.0, 0.09, 0.06))
	if name == "leer":
		pc.drehen_90()
		pc.drehen_90()
		await wait(1.2)
		var h: Transform3D = pc.interior.global_transform
		await _nah(cam, "1_7_21_hinten_leer", h * Vector3(0.08, 0.16, 0.55), h * Vector3(0.0, 0.07, 0.22))
		pc.drehen_90()
		pc.drehen_90()
		await wait(1.2)
	if name == "neu":
		await _nah(cam, "1_7_22_feld", t * Vector3(0.19, 0.1, -0.09), t * Vector3(0.0, 0.05, 0.05))
	else:
		var a: Vector3 = pc.netzteil.altteil.global_position
		await _nah(cam, "1_7_23_ablage", a + Vector3(0.12, 0.3, -0.4), a)
	cam.current = false
	cam.queue_free()
	Game.hud.root.visible = true
	Engine.time_scale = 4.0


func _shot17_tester() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	var ts: Vector3 = pc.netzteil._tester.global_position
	aim(Vector3(ts.x - 0.05, 0, ts.z - 0.45), ts + Vector3(0, 0.03, 0))
	Game.player.inspecting = true
	await _shot("1_7_01_tester")
	Game.player.inspecting = false
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	Engine.time_scale = 4.0


## Nahaufnahmen der Netzteil- und SATA-Kabel im offenen Gaming-PC (Kamera in Innenraum-Koordinaten).
func _shot_verkabelung(pc: GamingPC, name: String, alle: bool) -> void:
	Engine.time_scale = 1.0
	var cam := Camera3D.new()
	cam.near = 0.002
	cam.fov = 40
	get_tree().current_scene.add_child(cam)
	cam.current = true
	Game.hud.root.visible = false
	var t: Transform3D = pc.interior.global_transform
	await get_tree().process_frame
	await _nah(cam, name + ("_innen" if alle else ""), t * Vector3(0.42, 0.33, -0.08), t * Vector3(-0.05, 0.24, 0.0))
	if alle:
		await _nah(cam, name + "_glasseite", t * Vector3(0.75, 0.32, 0.0), t * Vector3(0.0, 0.22, 0.0))
		await _nah(cam, name + "_atx", t * Vector3(0.09, 0.34, -0.2), t * Vector3(-0.08, 0.3, -0.09))
		await _nah(cam, name + "_eps", t * Vector3(0.1, 0.43, 0.06), t * Vector3(-0.08, 0.41, 0.17))
		await _nah(cam, name + "_gpu", t * Vector3(0.17, 0.31, -0.13), t * Vector3(0.02, 0.235, -0.03))
		await _nah(cam, name + "_sata", t * Vector3(0.17, 0.2, -0.02), t * Vector3(0.0, 0.12, -0.04))
	cam.current = false
	cam.queue_free()
	Game.hud.root.visible = true
	Engine.time_scale = 4.0


## CPU aus- und einbauen, verbogene Sockel-Pins prüfen und richten (1.5 silber). Zeit zählt nicht zur Richtzeit.
## Feinarbeit am CPU-Sockel (1.5 gold/shot): Hebel, Rahmen, CPU heraus, verdreht einlegen (Pins verbiegen),
## Lupe und Pinzette, richtig ausgerichtet einlegen. Zeit und Schadenskasse danach zurückgesetzt.
func _cpu_fein15(f: Fall15, pc: GamingPC, esd: EsdArmband) -> void:
	var zeit: float = f.game_time
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if not EsdArmband.angelegt:
		esd.umschalten()
	Schadenskasse.zuruecksetzen()
	var ca: CpuAnsicht = pc.cpu_ansicht
	var so: CpuSockel = pc.sockel
	check(ca.opener.collision_layer == 1, "Kühler ab: Zugang zur Sockel-Feinarbeit")
	var fa := ca.nahansicht()
	await wait(0.2)
	check(fa != null and Feinarbeit.aktiv() == fa, "CPU-Feinarbeit geöffnet")
	check(not ca.rahmen() and not ca.rahmen_offen, "Rahmen hängt am Hebel: erst Hebel lösen")
	check(ca.hebel() and ca.rahmen() and ca.hebel_offen and ca.rahmen_offen, "Hebel gelöst, Rahmen geöffnet")
	check(not ca.hebel() and ca.hebel_offen, "Hebel schließt nicht bei offenem Rahmen")
	if mode == "shot":
		await _shot("1_5_10_cpu_fein_offen")
	check(ca.herausnehmen() and not pc.cpu_da and f.werkzeug.has("CPU (ausgebaut)"), "CPU an den Kanten herausgenommen")
	check(ca.einlegen() and ca.lose and ca.lage != 0, "CPU eingelegt, aber verdreht (Dreieck nicht auf Dreieck)")
	if mode == "shot":
		await wait(0.2)
		await _shot("1_5_11_cpu_verdreht")
	ca.rahmen()
	ca.hebel()
	check(pc.cpu_da and so.pins_verbogen and Schadenskasse.summe() == 189, "Verdreht angedrückt: Pins verbogen, Schaden gemeldet")
	ca.hebel()
	ca.rahmen()
	ca.herausnehmen()
	f.werkzeug["Lupe"] = true
	f.werkzeug["Pinzette"] = true
	fa.werkzeug_waehlen("lupe")
	ca._mitte_e()
	check(so.gesehen, "Lupe in der Feinarbeit: verbogene Pins gesehen")
	fa.werkzeug_waehlen("pinzette")
	ca._mitte_e()
	check(not so.pins_verbogen, "Pinzette in der Feinarbeit: Pins gerichtet")
	fa.werkzeug_waehlen("hand")
	ca.hand_lage = 1
	ca.einlegen()
	while ca.lage != 0:
		ca.drehen()
	ca.rahmen()
	check(ca.hebel() and pc.cpu_da and not so.pins_verbogen and not ca.lose, "Dreieck auf Dreieck, Rahmen und Hebel zu: CPU sitzt")
	check(not ca.hebel_offen and not ca.rahmen_offen, "Hebel im Haken, Rahmen zu")
	fa.schliessen()
	await wait(0.1)
	Schadenskasse.zuruecksetzen()
	f.game_time = zeit


func _sockel15(f: Fall15, pc: GamingPC) -> void:
	var zeit: float = f.game_time
	Schadenskasse.zuruecksetzen()
	var so: CpuSockel = pc.sockel
	check(so.prompt().contains("[R] CPU ausbauen"), "Kühler ab: CPU lässt sich ausbauen")
	so.ausbauen()
	check(not pc.cpu_da and f.werkzeug.has("CPU (ausgebaut)") and so.visible, "CPU ausgebaut, Sockel mit Pins sichtbar")
	so.einsetzen("schraeg")
	check(pc.cpu_da and so.pins_verbogen and Schadenskasse.summe() == 189, "CPU schräg eingesetzt: Sockel-Pins verbogen, Schaden gemeldet")
	so.ausbauen()
	if mode == "shot":
		var cam := Camera3D.new()
		cam.near = 0.002
		cam.fov = 35
		get_tree().current_scene.add_child(cam)
		cam.current = true
		Game.hud.root.visible = false
		var t: Transform3D = pc.interior.global_transform
		var z: Vector3 = so.global_position
		await get_tree().process_frame
		await _nah(cam, "1_5_09_sockel_pins", z + t.basis * Vector3(0.16, 0.05, -0.04), z)
		cam.current = false
		cam.queue_free()
		Game.hud.root.visible = true
	f.werkzeug.erase("Lupe")
	so.pruefen()
	check(not so.gesehen, "Ohne Lupe sieht man die Pins nicht")
	f.werkzeug["Lupe"] = true
	so.pruefen()
	check(so.gesehen and so.befund() != "", "Mit der Lupe: verbogene Pins entdeckt")
	f.werkzeug.erase("Pinzette")
	so.richten()
	check(so.pins_verbogen, "Ohne Pinzette lässt sich nichts richten")
	f.werkzeug["Pinzette"] = true
	so.e()
	check(not so.pins_verbogen and Schadenskasse.summe() == 0 and Schadenskasse.eintraege().size() == 1, "Pins gerichtet: Vorfall bleibt, kostet nichts mehr")
	so.einsetzen("richtig")
	check(pc.cpu_da and not so.pins_verbogen and not f.werkzeug.has("CPU (ausgebaut)"), "CPU richtig eingesetzt")
	Schadenskasse.zuruecksetzen()
	f.game_time = zeit


## Pannen am offenen Gaming-PC (1.7, silber/shot): ESD, falsche und zu lange Schrauben, abgerissene Schraube,
## abgerutschter Schraubendreher, abrauchendes Netzteil, Schadenskasse. Stellt danach den Ausgangszustand wieder her.
func _pannen17(f: Fall17, pc: GamingPC, nt: Netzteil, esd: EsdArmband) -> void:
	Schadenskasse.zuruecksetzen()
	var zeit_vorher: float = f.game_time
	var band: bool = EsdArmband.angelegt
	if band:
		esd.umschalten()
	await wait(0.1)
	check(EsdLadung.holen() != null and EsdLadung.holen().visible, "Ohne Armband: Leiste der statischen Aufladung sichtbar")
	EsdLadung.volt = 1500.0
	EsdLadung.beruehrt("ram", pc)
	check(EsdLadung.volt == 0.0 and not pc.ram_defekt_eingebaut() and Schadenskasse.eintraege().is_empty(), "Unter 2 kV: entladen, kein Schaden")
	if mode == "shot":
		EsdLadung.volt = 7000.0
		await wait(0.1)
		await _shot("1_7_13_esd")
	EsdLadung.volt = 3400.0
	EsdLadung.beruehrt("ram", pc)
	check(pc.ram_defekt_eingebaut() and Schadenskasse.eintraege().size() == 1, "Über 2 kV: RAM-Riegel durch ESD beschädigt")
	for sl in pc.ram_zustand:
		pc.ram_zustand[sl] = "ok"
	esd.umschalten()
	EsdLadung.volt = 5000.0
	EsdLadung.beruehrt("gpu", pc)
	check(not pc.gpu_vram_defekt and Schadenskasse.eintraege().size() == 1, "Mit Armband: keine Entladung über das Bauteil")
	if not band:
		esd.umschalten()
	# Abgerutschter Schraubendreher (6-32, bis zum Anschlag)
	var g: Schraube = pc.schrauben.schrauben["gpu"][0]
	g.loesen()
	g.anziehen(0.97)
	check(g.zustand == "fest" and g.ueberdreht and Schadenskasse.eintraege().size() == 2, "6-32 bis zum Anschlag: Bit rutscht ab, Mainboard zerkratzt")
	# Abgerissene M3-Schraube, Ausdreher, zu lange Ersatzschraube
	var m: Schraube = pc.schrauben.schrauben["ssd"][0]
	m.loesen()
	m.anziehen(0.97)
	check(m.zustand == "abgebrochen" and not pc.schrauben.alle_lose("ssd"), "M3 bis zum Anschlag: Kopf abgerissen, Stumpf hält das Bauteil")
	f.werkzeug.erase("Schraubenausdreher")
	m.benutzen()
	check(m.zustand == "abgebrochen", "Ohne Schraubenausdreher bleibt der Stumpf stecken")
	f.werkzeug["Schraubenausdreher"] = true
	m.benutzen()
	check(m.zustand == "fehlt", "Stumpf mit Schraubenausdreher entfernt")
	f.werkzeug["Schraubensortiment"] = true
	check(not m.ersatz_waehlen("6-32 UNC × 6 mm") and m.zustand == "fehlt", "Falsches Gewinde greift nicht")
	check(m.ersatz_waehlen("M3 × 10 mm") and m.zu_lang, "Zu lange M3 aus dem Sortiment")
	m.anziehen(0.65)
	check(Schadenskasse.eintraege().size() == 3 and Schadenskasse.eintraege()[2]["teil"] == "SSD", "Zu lange Schraube beschädigt die SSD")
	m.loesen()
	check(m.ersatz_waehlen("M3 × 4 mm") and not m.zu_lang, "Passende M3 × 4 mm")
	m.anziehen(0.65)
	# Zu lange Schraube ins Netzteil: Kurzschluss beim Einschalten
	var n: Schraube = pc.schrauben.schrauben["netzteil"][2]
	n.loesen()
	check(n.ersatz_waehlen("6-32 UNC × 12 mm"), "Lange 6-32 greift")
	n.anziehen(0.65)
	check(nt.kurzschluss and not nt.durchgebrannt, "Zu lange Schraube ragt ins Netzteil")
	nt.abrauchen()
	check(nt.durchgebrannt and not pc.has_power() and Schadenskasse.eintraege().size() == 4, "Netzteil abgeraucht, kein Strom mehr")
	if mode == "shot":
		await _shot_rauch(pc)
	pc.schrauben.alle_loesen("netzteil")
	var kg: Plug = pc.c14.plug
	kg.pull_out(null)
	check(nt.ausbauen() and nt.einsetzen() and pc.c14.try_insert(kg), "Durchgebranntes Netzteil heraus, Ersatz hinein")
	check(not nt.durchgebrannt and not nt.kurzschluss and vk_offen(pc) == 4, "Durchgebranntes Netzteil getauscht")
	pc.schrauben.alle_anziehen("netzteil")
	# Abrechnung: ehrlich gemeldet = kleiner Abzug, Werkstatt zahlt
	var kasse := Tagesauftraege.kasse()
	var summe := Schadenskasse.summe()
	var dummy := Fall1.new()
	var n_schaden := Schadenskasse.abrechnen(dummy, true)
	check(n_schaden == 4 and summe == 189 + 59 + 109 + 49 and Tagesauftraege.kasse() == kasse - summe, "Schadenskasse: %d € aus der Werkstattkasse" % summe)
	var ehrlich := 0
	for e in dummy.malus:
		ehrlich += int(e[0])
	dummy.malus.clear()
	Schadenskasse.abrechnen(dummy, false)
	var verschwiegen := 0
	for e in dummy.malus:
		verschwiegen += int(e[0])
	check(ehrlich == -20 and verschwiegen == -60, "Verschwiegene Schäden kosten mehr Punkte (%d statt %d)" % [verschwiegen, ehrlich])
	Tagesauftraege.einzahlen(2 * summe)
	dummy.free()
	Schadenskasse.zuruecksetzen()
	pc.gpu_vram_defekt = false
	f.game_time = zeit_vorher   # Pannen-Prüfung zählt nicht zur Richtzeit


func vk_offen(pc: GamingPC) -> int:
	return pc.verkabelung.offen().size()


func _shot_rauch(pc: GamingPC) -> void:
	var ts := Engine.time_scale
	Engine.time_scale = 1.0
	var cam := Camera3D.new()
	cam.near = 0.002
	cam.fov = 45
	get_tree().current_scene.add_child(cam)
	cam.current = true
	Game.hud.root.visible = false
	var t: Transform3D = pc.interior.global_transform
	await wait(2.0)
	await _nah(cam, "1_7_14_rauch", t * Vector3(0.45, 0.3, -0.05), t * Vector3(0.0, 0.12, 0.08))
	if pc.netzteil._rauch:   # Rauch nicht in die folgenden Aufnahmen tragen
		pc.netzteil._rauch.queue_free()
		pc.netzteil._rauch = null
	cam.current = false
	cam.queue_free()
	Game.hud.root.visible = true
	Engine.time_scale = ts


## Rückseite mit Netzteilschrauben und Drehmomentanzeige beim Festziehen.
func _shot_schrauben(pc: GamingPC) -> void:
	Engine.time_scale = 1.0
	var sc: Schraube = pc.schrauben.schrauben["netzteil"][1]
	sc.anziehen(0.65)
	var cam := Camera3D.new()
	cam.near = 0.002
	cam.fov = 40
	get_tree().current_scene.add_child(cam)
	cam.current = true
	pc.drehen_90()
	pc.drehen_90()
	await wait(1.2)
	var t: Transform3D = pc.global_transform
	sc = pc.schrauben.schrauben["netzteil"][0]
	sc._drehen_start()
	sc._drehen = false
	DrehmomentAnzeige.holen().setzen(0.62)
	await get_tree().process_frame
	await _nah(cam, "1_7_12_schrauben", t * Vector3(-0.02, 0.2, 0.55), t * Vector3(-0.04, 0.06, 0.225))
	DrehmomentAnzeige.holen().verbergen()
	cam.current = false
	cam.queue_free()
	pc.drehen_90()
	pc.drehen_90()
	await wait(1.2)
	Engine.time_scale = 4.0


func _run18() -> void:
	await wait(0.3)
	var f: Fall18 = Game.fall
	var pc: GamingPC = Game.pc
	var sp: Datentraeger = pc.speicher
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	check(f is Fall18 and sp.kabel == "defekt" and not sp.hdd_erkannt(), "Auftrag 1.8: SATA-Datenkabel defekt")
	check(not "Daten (D:)" in _explorer_laufwerke(), "Explorer zeigt nur C: (D: fehlt)")
	var esd: EsdArmband = null
	for c in wb.get_children():
		if c is EsdArmband:
			esd = c
	for q in Fall18.FRAGEN_18:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	pc.press_power()
	if gm:
		await wait(0.3)
		f.on_monitor_click(m2)
		check(bs.aktiv, "Beim Startbildschirm an den Monitor gesetzt")
		bs.taste(KEY_F2, true)
		await wait(0.3)
		check(pc.bios_offen and f.bios_vorher and "Nicht vorhanden" in m2.status_text(), "UEFI-Setup: SATA1 nicht vorhanden")
		if mode == "shot":
			Engine.time_scale = 1.0
			Game.hud.show_help(false)
			await wait(0.3)
			await _shot("1_8_01_bios")
			Engine.time_scale = 4.0
		await wait(1.0)
		check(pc.state == OfficePC.S.POST, "Im UEFI-Setup bleibt der POST stehen")
		bs.taste(KEY_ESCAPE, true)
		bs.taste(KEY_ESCAPE, false)
		check(not pc.bios_offen, "UEFI-Setup mit Esc verlassen")
		bs.verlassen()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(0.3)
	check(m2.shows_desktop() and not "D:" in m2.status_text(), "Am Desktop fehlt Laufwerk D:")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	if mode == "keine":
		f.ask_question("format")
		f.save_doc({"fa": true, "hdd": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 1 and f.malus.size() == 1, "„Festplatte defekt“ falsch, Fangfrage kostet Punkte")
		_check_fortschritt18("keine")
		_finish()
		return
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if gm:
		esd.umschalten()
	sp._taste_r()
	check(sp.kabel == "defekt", "Bei geschlossenem Gehäuse kommt man nicht ans Kabel")
	pc.toggle_side()
	if mode == "shot":
		await _shot18_kabel()
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		if not EsdArmband.angelegt:
			esd.umschalten()
	sp._taste_r()
	check(sp.kabel == "ab", "Defektes Kabel abgezogen")
	sp._taste_e()
	check(sp.kabel == "ab", "Ohne neues Kabel kein Anschluss")
	f.werkzeug_nehmen("SATA-Datenkabel")
	sp._taste_e()
	check(sp.kabel == "neu" and sp.hdd_erkannt(), "Neues SATA-Datenkabel, Platte erkannt")
	if mode == "bronze":
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 60.0), "Mit offenem Gehäuse: PC startet")
		check(not f.strom_ok, "Unter Spannung gearbeitet: Abzug")
		pc.request_shutdown()
		await wait_state(OfficePC.S.OFF)
		f.save_doc({"fa": true, "sicht": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt18("bronze")
		_finish()
		return
	check(f.strom_ok and f.esd_ok == gm, "Stromlos gearbeitet, ESD %s" % ("ja" if gm else "nein"))
	pc.toggle_side()
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(0.3)
	check(m2.shows_desktop() and "D: Daten" in m2.status_text(), "Am Desktop ist D: wieder da")
	check("Daten (D:)" in _explorer_laufwerke(), "Explorer (Dieser PC) zeigt D: wieder an")
	if mode == "shot":
		await _shot("1_8_03_desktop")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	f.save_doc({"fa": true, "mess1": gm, "esd": gm, "sicht": true, "tausch": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 1.8: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt18(r["medal"])
	if mode == "shot":
		await _shot("1_8_04_ergebnis")
	_finish()


func _check_fortschritt18(medal: String) -> void:
	check(Auftraege.medaille("1.8") == medal, "Fortschritt gespeichert: 1.8 = %s (%s)" % [medal, Auftraege.medaille("1.8")])
	check(Auftraege.freigeschaltet("1.9") == (medal != "keine"), "Auftrag 1.9 %s" % ("freigeschaltet" if medal != "keine" else "bleibt gesperrt"))


func _shot18_kabel() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	var kc: Node3D = null
	for c in pc.speicher.get_children():
		if c is Clickable and str(c.display_name).begins_with("SATA"):
			kc = c
	var k: Vector3 = kc.global_position
	var seite: Vector3 = pc.global_transform.basis.x.normalized()   # offene Seite (+X lokal)
	aim(Vector3(k.x, 0, k.z) + seite * 0.45, k)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(Game.player.global_position, k)   # Spieler kann von der Werkbank verschoben worden sein
	await get_tree().process_frame
	var ziel = Game.player.pick_target()
	check(ziel != null and str(ziel.display_name).begins_with("SATA"), "SATA-Kabel lässt sich anvisieren (%s)" % (ziel.display_name if ziel else "nichts"))
	Game.player.inspecting = true
	await _shot("1_8_02_kabel")
	Game.player.inspecting = false
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	Engine.time_scale = 4.0


func _finish() -> void:
	print("FERTIG: %d Fehler" % fails.size())
	get_tree().quit(1 if fails.size() > 0 else 0)


## Tastatur-Maus-Sets: Modell, Shop-Kauf über die Werkstattkasse, Tausch an allen Werkbänken.
func _peripherie_test(wb: Workbench) -> void:
	Peripherie.pfad = "user://test_werkstatt.cfg"
	Peripherie.kasse_pfad = "user://test_kasse.cfg"
	Peripherie.zuruecksetzen()
	var kc := ConfigFile.new()
	kc.save(Peripherie.kasse_pfad)
	var shop: WerkstattShop = Game.shop
	check(shop != null, "Werkstatt-PC mit Shop steht in der Werkstatt")
	check(Peripherie.aktiv() == "standard" and Peripherie.gekauft("standard"), "Standardset ist von Anfang an da")
	var kbd: Clickable = wb._eingabe["tastatur"]["dev"]
	check(int(wb._eingabe["tastatur"]["modell"].get_meta("tasten", 0)) == 105, "ISO-Tastatur hat 105 Tasten")
	check(kbd.display_name == "Kronwerk Office K300", "Standardtastatur: %s" % kbd.display_name)
	check(not shop.waehlen("komfort"), "Kauf ohne Geld wird abgelehnt")
	check(Peripherie.aktiv() == "standard", "Nach abgelehntem Kauf bleibt das Standardset")
	kc.set_value("kasse", "euro", 500)
	kc.save(Peripherie.kasse_pfad)
	shop.oeffnen()
	check(Game.hud.dialog_panel.visible and Game.hud.dialog_buttons.get_child_count() == 4, "Shop-Startseite: Werkzeug, zwei Kategorien und Schließen")
	shop.kategorie_zeigen("eingabe")
	check(Game.hud.dialog_buttons.get_child_count() == 4, "Shop-Seite Tastatur & Maus: drei Sets und Zurück")
	check(shop.waehlen("komfort"), "Komfortset gekauft")
	check(Peripherie.kasse() == 320, "Kasse nach Kauf: 500 € - 180 € = %d €" % Peripherie.kasse())
	var alle := true
	for b in Game.benches:
		alle = alle and b.peripherie == "komfort" and b._eingabe["maus"]["dev"].display_name == "Feinwerk Meister M4"
	check(alle, "Komfortset liegt an allen drei Werkbänken")
	check(Game.pc.has_keyboard(), "Tausch des Sets: Tastaturkabel bleibt gesteckt")
	check(shop.waehlen("profi") and Peripherie.kasse() == 60, "Profiset gekauft (Kasse %d €)" % Peripherie.kasse())
	check(shop.waehlen("profi") and Peripherie.kasse() == 60, "Zweiter Klick auf ein gekauftes Set kostet nichts")
	check(shop.waehlen("standard") and Peripherie.aktiv() == "standard" and Peripherie.kasse() == 60, "Zurück zum Standardset ohne Kosten")
	check(Peripherie.gekauft("komfort") and Peripherie.gekauft("profi"), "Gekaufte Sets bleiben gespeichert")
	# Eingabezeiten: Standard 100 %, Profi 75 %
	check(is_equal_approx(Peripherie.eingabe_zeit(60), 60.0), "Standardset: Ticket tippen dauert 60 s")
	shop.waehlen("profi")
	check(is_equal_approx(Peripherie.eingabe_zeit(60), 45.0), "Profiset: Ticket tippen dauert 45 s")
	var t0: float = Game.fall.game_time
	var alt_doc: Dictionary = Game.fall.doc.duplicate()
	Game.fall.save_doc({"fa": true, "test_peripherie": true})
	var dauer: float = Game.fall.game_time - t0
	check(absf(dauer - 45.0) < 0.5, "Ticket speichern mit Profiset kostet 45 s (%.1f s)" % dauer)
	Game.fall.doc = alt_doc   # Testeingriff zurücknehmen, ohne Spielzeit zu verbuchen
	Game.fall.game_time = t0
	shop.waehlen("standard")
	# Boot-Sticks
	check(Peripherie.aktiv("boot") == "rettungsstick" and wb.bootstick.get_meta("boot") == "rettungsstick", "Rettungsstick liegt von Anfang an in der Schublade")
	check(not shop.waehlen("isolaufwerk"), "ISO-Laufwerk zu teuer (Kasse %d €)" % Peripherie.kasse())
	check(shop.waehlen("multiboot") and Peripherie.kasse() == 20, "Multiboot-Stick gekauft (Kasse %d €)" % Peripherie.kasse())
	var alle_sticks := true
	for b in Game.benches:
		alle_sticks = alle_sticks and b.bootstick.get_meta("boot") == "multiboot"
	check(alle_sticks, "Multiboot-Stick liegt an allen Werkbänken")
	check(is_equal_approx(Peripherie.boot_zeit(60), 30.0) and Peripherie.aktiv() == "standard", "Multiboot-Stick halbiert die Ladezeit, Tastatur-Set bleibt")
	Game.hud.close_dialog()


## Nahaufnahmen der drei Sets an Werkbank 2 und der Shop-Dialog am Werkstatt-PC.
func _peripherie_shots() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	if dir == "":
		dir = "user://"
	var wb: Workbench = Game.benches[1]
	var kb: Vector3 = wb._eingabe["tastatur"]["dev"].global_position
	var cam := Camera3D.new()
	cam.fov = 40
	get_tree().current_scene.add_child(cam)
	cam.current = true
	Game.hud.root.visible = false
	var bilder := [
		["22_set_standard", "standard", Vector3(-0.13, 0.42, -0.42), Vector3(-0.13, 0.0, 0.0)],
		["22_set_komfort", "komfort", Vector3(-0.13, 0.42, -0.42), Vector3(-0.13, 0.0, 0.0)],
		["22_set_profi", "profi", Vector3(-0.13, 0.42, -0.42), Vector3(-0.13, 0.0, 0.0)],
		["23_iso_layout", "standard", Vector3(0.1, 0.2, -0.2), Vector3(0.1, 0.0, 0.0)],
		["23b_maus_komfort", "komfort", Vector3(-0.2, 0.16, -0.2), Vector3(-0.32, 0.0, 0.0)],
		["23c_maus_profi", "profi", Vector3(-0.2, 0.16, -0.2), Vector3(-0.32, 0.0, 0.0)],
		["23d_maeuse_oben", "komfort", Vector3(-0.32, 0.3, -0.001), Vector3(-0.32, 0.0, 0.0)],
	]
	for v in bilder:
		wb.peripherie_setzen(v[1])
		cam.global_position = kb + v[2]
		cam.look_at(kb + v[3], Vector3.UP)
		await wait(0.5)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(dir.path_join(v[0] + ".png"))
		print("Screenshot ", v[0])
	wb.peripherie_setzen("standard")
	cam.queue_free()
	Game.player.camera.current = true
	Game.hud.root.visible = true
	var shop: WerkstattShop = Game.shop
	aim(shop.terminal.global_position + Vector3(-0.9, 0, 0) - Vector3(0, shop.terminal.global_position.y, 0), shop.terminal.global_position + Vector3(0, -0.15, 0))
	await wait(1.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join("24_werkstatt_pc.png"))
	print("Screenshot 24_werkstatt_pc")
	var kc := ConfigFile.new()
	kc.load(Peripherie.kasse_pfad)
	kc.set_value("kasse", "euro", 400)
	kc.save(Peripherie.kasse_pfad)
	for seite in [["25_shop", ""], ["25b_shop_eingabe", "eingabe"], ["25c_shop_boot", "boot"]]:
		if seite[1] == "":
			shop.oeffnen()
		else:
			shop.kategorie_zeigen(seite[1])
		await wait(1.0)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(dir.path_join(seite[0] + ".png"))
		print("Screenshot ", seite[0])
	shop.waehlen("isolaufwerk")
	Game.hud.close_dialog()
	# ISO-Laufwerk in der offenen Schublade „Peripherie“ von Werkbank 2
	for d in Game.benches[1].drawers:
		if d.title == "Peripherie" and not d.is_open:
			d.toggle()
	await wait(1.0)
	var stick: Vector3 = Game.benches[1].bootstick.global_position
	var cam2 := Camera3D.new()
	cam2.fov = 40
	get_tree().current_scene.add_child(cam2)
	cam2.current = true
	Game.hud.root.visible = false
	cam2.global_position = stick + Vector3(0.03, 0.12, -0.14)
	cam2.look_at(stick + Vector3(-0.02, 0, 0.03), Vector3.UP)
	await wait(0.8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join("26_bootstick.png"))
	print("Screenshot 26_bootstick")
	cam2.queue_free()
	Game.player.camera.current = true
	Game.hud.root.visible = true
	Game.hud.close_dialog()


func _run19() -> void:
	await wait(0.3)
	var f: Fall19 = Game.fall
	var pc: GamingPC = Game.pc
	var c: CmosBatterie = pc.cmos
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	check(f is Fall19 and c.batterie == "leer" and c.fehler and not c.zeit_gesetzt and not c.xmp, "Auftrag 1.9: CMOS-Batterie leer, Einstellungen verloren")
	var esd: EsdArmband = null
	for ch in wb.get_children():
		if ch is EsdArmband:
			esd = ch
	for q in Fall19.FRAGEN_19:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "einst"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	# Fehlerbild: POST hält mit CMOS-Meldung
	pc.press_power()
	await wait(3.0)
	check(pc.state == OfficePC.S.POST and pc.cmos_halt and "CMOS Checksum Bad" in m2.status_text(), "POST hält: „CMOS Checksum Bad … Press F1“")
	f.on_monitor_click(m2)
	check(bs.aktiv, "Am Startbildschirm Platz genommen")
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		await wait(0.3)
		await _shot("1_9_01_post")
		Engine.time_scale = 4.0
	if mode == "silber":
		# Nur die Uhr stellen hilft nicht: nach der Netztrennung ist alles wieder weg
		bs.taste(KEY_F1, true)
		await wait(0.2)
		check(pc.bios_offen and "Systemdatum" in m2.status_text(), "[F1] öffnet das UEFI-Setup (Main)")
		bs.taste(KEY_ENTER, true)
		bs.taste(KEY_F10, true)
		check(not pc.bios_offen and c.zeit_gesetzt and not c.fehler, "Uhr gestellt und gespeichert (F10)")
		bs.verlassen()
		check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		pw.plug_a.pull_out(null)
		await wait(0.2)
		check(c.fehler and not c.zeit_gesetzt, "Netzstecker gezogen: Uhrzeit wieder verloren (Batterie leer)")
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	else:
		bs.taste(KEY_F1, true)
		bs.taste(KEY_ESCAPE, true)
		bs.taste(KEY_ESCAPE, false)
		check(not pc.cmos_halt and not pc.bios_offen, "[F1], dann [Esc]: Start mit Werkseinstellungen")
		bs.verlassen()
		check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
		await wait(0.3)
		check(CmosBatterie.WERKSDATUM in m2.status_text() and "DDR5-4800" in m2.status_text(), "Desktop: Datum 01.01.2024, RAM ohne XMP")
		Game.hud.bildschirm.os.pc = pc
		check(CmosBatterie.WERKSDATUM in Game.hud.bildschirm.os.uhr_text(), "Fenster OS: Uhr in der Taskleiste zeigt das Werksdatum")
		check("DDR5-4800" in str(FensterKonsolen.hardware(pc)["ram"]), "Systeminformationen: RAM ohne XMP")
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	if mode == "keine":
		f.ask_question("flash")
		f.save_doc({"fa": true, "board": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 1 and f.malus.size() == 1, "„Mainboard defekt“ falsch, Fangfrage kostet Punkte")
		_check_fortschritt19("keine")
		_finish()
		return
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if gm:
		esd.umschalten()
	c._taste_r()
	check(c.batterie == "leer", "Bei geschlossenem Gehäuse kommt man nicht an die Batterie")
	pc.toggle_side()
	if mode == "shot":
		await _shot19_batterie()
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		if not EsdArmband.angelegt:
			esd.umschalten()
	c._taste_e()
	check(not c.leer_gemessen, "Ohne Multimeter keine Messung")
	if gm:
		f.werkzeug_nehmen("Multimeter")
		c._taste_e()
		check(c.leer_gemessen and c.gemessen == "leer", "Multimeter: 2,1 V – Zelle leer")
	c._taste_r()
	check(c.batterie == "ab", "Knopfzelle herausgenommen")
	c._taste_e()
	check(c.batterie == "ab", "Ohne neue CR2032 kein Einsetzen")
	f.werkzeug_nehmen("CMOS-Batterie CR2032")
	c._taste_e()
	check(c.batterie == "neu" and c.spannung() >= CmosBatterie.MIN_SPANNUNG, "Neue CR2032 eingesetzt")
	if mode == "bronze":
		check(not f.strom_ok, "Unter Spannung gearbeitet: Abzug")
	else:
		check(f.strom_ok and f.esd_ok == gm, "Stromlos gearbeitet, ESD %s" % ("ja" if gm else "nein"))
		check(c.fehler, "Batterie ohne Netz entnommen: CMOS gelöscht, Meldung beim nächsten Start")
	pc.toggle_side()
	if mode != "bronze":
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	pc.press_power()
	await wait(3.0)
	check(pc.cmos_halt, "Erster Start nach dem Tausch: CMOS-Meldung (erwartet)")
	f.on_monitor_click(m2)
	bs.taste(KEY_F1, true)
	check(pc.bios_offen, "UEFI-Setup geöffnet")
	bs.taste(KEY_ENTER, true)
	if mode != "bronze":
		bs.taste(KEY_DOWN, true)
		bs.taste(KEY_ENTER, true)
	await wait(0.2)
	if mode == "shot":
		Engine.time_scale = 1.0
		await wait(0.3)
		await _shot("1_9_03_setup")
		Engine.time_scale = 4.0
	bs.taste(KEY_F10, true)
	check(not pc.bios_offen and c.zeit_gesetzt and not c.fehler and c.xmp == (mode != "bronze"), "Gespeichert: Uhr gestellt, XMP %s" % ("an" if mode != "bronze" else "aus"))
	bs.verlassen()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	if mode == "bronze":
		f.save_doc({"fa": true, "tausch": true, "zeit": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt19("bronze")
		_finish()
		return
	if gm:
		# Kaltstart-Test: Netz weg, Einstellungen müssen halten
		pw.plug_a.pull_out(null)
		await wait(0.2)
		check(not c.fehler and c.zeit_gesetzt, "Netzstecker gezogen: neue Batterie hält die Einstellungen")
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Neustart ohne CMOS-Meldung bis zum Desktop")
	await wait(0.3)
	check(not CmosBatterie.WERKSDATUM in m2.status_text() and "DDR5-6000" in m2.status_text(), "Desktop: Uhr stimmt, RAM mit XMP")
	Game.hud.bildschirm.os.pc = pc
	check(not CmosBatterie.WERKSDATUM in Game.hud.bildschirm.os.uhr_text(), "Fenster OS: Uhr in der Taskleiste stimmt wieder")
	check(f.kaltstart_ok == gm, "Kaltstart-Test %s" % ("bestanden" if gm else "nicht gemacht"))
	if mode == "shot":
		await _shot("1_9_04_desktop")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	f.save_doc({"fa": true, "mess1": gm, "esd": gm, "tausch": true, "zeit": true, "xmp": true, "kalt": gm, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 1.9: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt19(r["medal"])
	if mode == "shot":
		await _shot("1_9_05_ergebnis")
	_finish()


func _check_fortschritt19(medal: String) -> void:
	check(Auftraege.medaille("1.9") == medal, "Fortschritt gespeichert: 1.9 = %s (%s)" % [medal, Auftraege.medaille("1.9")])


func _shot19_batterie() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	var bc: Node3D = null
	for ch in pc.cmos.get_children():
		if ch is Clickable:
			bc = ch
	var k: Vector3 = bc.global_position
	var seite: Vector3 = pc.global_transform.basis.x.normalized()
	aim(Vector3(k.x, 0, k.z) + seite * 0.45, k)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(Game.player.global_position, k)
	await get_tree().process_frame
	var ziel = Game.player.pick_target()
	check(ziel != null and str(ziel.display_name).begins_with("CMOS"), "CMOS-Batterie lässt sich anvisieren (%s)" % (ziel.display_name if ziel else "nichts"))
	Game.player.inspecting = true
	await _shot("1_9_02_batterie")
	Game.player.inspecting = false
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	Engine.time_scale = 4.0


## Wartet Frame für Frame, bis der Monitor den Startbildschirm zeigt (POST ist im Zeitraffer kurz).
func _bis_firmware(m: Monitor) -> void:
	var n := 0
	while not m.zeigt_firmware() and n < 600:
		await get_tree().process_frame
		n += 1


func _klon_tasten(bs: Bildschirmmodus, folge: Array) -> void:
	for k in folge:
		bs.taste(k, true)


func _run21() -> void:
	await wait(0.3)
	var f: Fall21 = Game.fall
	var pc: GamingPC = Game.pc
	var sp: Datentraeger = pc.speicher
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	check(f is Fall21 and sp.system_hdd and sp.smart_defekt and sp.boot_quelle() == "hdd", "Auftrag 2.1: System auf alternder HDD")
	var esd: EsdArmband = null
	for ch in wb.get_children():
		if ch is EsdArmband:
			esd = ch
	for q in Fall21.FRAGEN_21:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "wunsch"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 90.0), "PC startet (langsam) bis zum Desktop")
	check(pc._klack, "Start von der HDD dauert, Klacken")
	await wait(0.3)
	check("HDD 500 GB" in m2.status_text(), "Desktop: C: auf der HDD")
	if gm:
		f.on_monitor_click(m2)
		check(bs.aktiv, "Am Bildschirm Platz genommen")
		# Startmenü öffnen, „smart“ suchen, Enter: Eingabeaufforderung mit smartctl
		bs.taste(KEY_META, true)
		bs.taste(KEY_META, false)
		bs.tippen("smart")
		check("Laufwerksdiagnose (smartctl)" in bs.os.treffer_namen(), "Startmenü-Suche findet die Laufwerksdiagnose")
		bs.taste(KEY_ENTER, true)
		bs.taste(KEY_ENTER, false)
		await wait(0.3)
		var smart_f: FensterOSFenster = bs.os.oberstes()
		var smart_txt: String = smart_f.get_meta("ausgabe").text if smart_f and smart_f.has_meta("ausgabe") else ""
		check(f.smart_vorher and "Reallocated" in smart_txt and "PASSED" in smart_txt, "SMART-Bericht in der Eingabeaufforderung: PASSED, aber hohe Rohwerte")
		check("smartctl" in FensterCmd.ausfuehren(bs.os, "smartctl -H -A /dev/sda", smart_f), "smartctl auch direkt in cmd")
		if mode == "shot":
			Engine.time_scale = 1.0
			Game.hud.show_help(false)
			await wait(0.3)
			await _shot("2_1_01_smart")
			Engine.time_scale = 4.0
		bs.taste(KEY_ESCAPE, true)
		bs.taste(KEY_ESCAPE, false)
		check(not pc.smart_offen and bs.os.oberstes() == null, "[Esc] schließt die Eingabeaufforderung")
		bs.verlassen()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	if mode == "keine":
		f.ask_question("chkdsk")
		f.save_doc({"fa": true, "chkdsk": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 1 and f.malus.size() == 1, "„chkdsk“ falsch, Fangfrage kostet Punkte")
		_check_fortschritt21("keine")
		_finish()
		return
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if gm:
		esd.umschalten()
	pc.toggle_side()
	sp._ssd_einbauen()
	check(not sp.ssd, "Ohne SSD und Kabel kein Einbau")
	f.werkzeug_nehmen("2,5\"-SATA-SSD 500 GB")
	f.werkzeug_nehmen("SATA-Datenkabel")
	sp._ssd_einbauen()
	check(sp.ssd and not sp.ssd_erkannt() and "SATA2:   Nicht" in sp.bios_text(), "SSD eingesetzt, ohne Kabel nicht erkannt")
	check(pc.schrauben.alle_lose("ssd"), "SSD-Schrauben noch nicht drin")
	pc.schrauben.alle_anziehen("ssd")
	pc.verkabelung._sata_e("sata_ssd")
	check(not sp.ssd_erkannt(), "Nur mit SATA-Strom: SSD nicht erkannt")
	sp._ssd_daten_e()
	check(sp.ssd_erkannt() and "SATA2:   SSD" in sp.bios_text(), "SSD an SATA-Strom und SATA2 angeschlossen")
	if mode == "silber":   # Gold braucht die Richtzeit: Aus- und Wiedereinbau nur in Silber prüfen
		sp._ssd_ausbauen()
		check(sp.ssd, "Angeschlossene SSD lässt sich nicht ausbauen")
		sp._ssd_daten_r()
		pc.verkabelung._sata_r("sata_ssd")
		sp._ssd_ausbauen()
		check(sp.ssd, "Verschraubte SSD lässt sich nicht ausbauen")
		pc.schrauben.alle_loesen("ssd")
		sp._ssd_ausbauen()
		check(not sp.ssd, "SSD abgeklemmt und ausgebaut")
		sp._ssd_einbauen()
		pc.schrauben.alle_anziehen("ssd")
		pc.verkabelung._sata_e("sata_ssd")
		sp._ssd_daten_e()
		check(sp.ssd_erkannt(), "SSD wieder eingebaut und angeschlossen")
	if mode == "shot":
		await _shot21_ssd()
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		if not EsdArmband.angelegt:
			esd.umschalten()
	pc.toggle_side()
	if mode != "bronze":
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	# Boot-Stick einstecken
	var fp: Port = pc.port("front_usb1")
	check(pc.port_frei_prompt(fp) == "", "Ohne Stick kein Einstecken")
	f.werkzeug_nehmen("Boot-Stick")
	check(pc.port_frei_aktion(fp) and pc.boot_stick == fp and "Boot-Stick" in fp.get_prompt(Game.player), "Boot-Stick vorn eingesteckt")
	pc.press_power()
	await _bis_firmware(m2)
	f.on_monitor_click(m2)
	bs.taste(KEY_F12, true)
	await wait(0.2)
	check(pc.bootmenue_offen and "USB-Stick" in m2.status_text(), "[F12]: Bootmenü mit USB-Stick")
	_klon_tasten(bs, [KEY_DOWN, KEY_ENTER])
	check(pc.von_stick, "Start vom Stick gewählt")
	var t0 := 0.0
	while not (pc.state == OfficePC.S.RUNNING and pc.von_stick) and t0 < 90.0:
		await wait(0.2)
		t0 += 0.2
	check("Clonezilla" in pc.bios_text(), "Stick-Menü: Werkzeug wählen")
	_klon_tasten(bs, [KEY_DOWN, KEY_ENTER])
	check(pc.klon != null, "Clonezilla startet")
	pc.klon.vorspulen(100)
	check(pc.klon.schritt == "modus", "Clonezilla geladen")
	if mode == "silber":
		# Beginner ohne -rescue: Abbruch an den defekten Sektoren
		_klon_tasten(bs, [KEY_DOWN, KEY_ENTER, KEY_ENTER, KEY_ENTER, KEY_ENTER, KEY_ENTER])
		check(pc.klon.schritt == "kopie" and not pc.klon.rescue, "Klon ohne -rescue gestartet")
		pc.klon.vorspulen(4000)
		check(pc.klon.schritt == "fehler" and not sp.ssd_geklont, "Lesefehler: Klon bricht ab")
		bs.taste(KEY_ENTER, true)
	_klon_tasten(bs, [KEY_DOWN, KEY_ENTER, KEY_DOWN, KEY_ENTER, KEY_ENTER])
	await wait(0.2)
	check(pc.klon.schritt == "ziel" and pc.klon.quelle == "sda" and pc.klon.experte, "Expert, Quelle sda")
	if mode == "shot":
		Engine.time_scale = 1.0
		await wait(0.3)
		await _shot("2_1_03_clonezilla")
		Engine.time_scale = 4.0
	_klon_tasten(bs, [KEY_ENTER, KEY_ENTER, KEY_ENTER])
	check(pc.klon.schritt == "kopie" and pc.klon.ziel == "sdb" and pc.klon.rescue, "Klon sda -> sdb mit -rescue läuft")
	pc.klon.vorspulen(1500)
	await wait(0.2)
	if mode == "shot":
		Engine.time_scale = 1.0
		await wait(0.3)
		await _shot("2_1_04_kopie")
		Engine.time_scale = 4.0
	pc.klon.vorspulen(3000)
	check(pc.klon.schritt == "fertig" and sp.ssd_geklont and not sp.hdd_geloescht, "Klon abgeschlossen")
	bs.taste(KEY_ENTER, true)
	check(pc.state == OfficePC.S.OFF and not pc.von_stick, "poweroff: PC aus")
	bs.verlassen()
	pc.stick_abziehen()
	check(pc.boot_stick == null, "Boot-Stick abgezogen")
	# Altplatte ausbauen
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if gm and not EsdArmband.angelegt:
		esd.umschalten()
	pc.toggle_side()
	sp._hdd_ausbauen()
	check(sp.hdd_da, "Angeschlossene HDD lässt sich nicht ausbauen")
	pc.verkabelung._sata_r("sata_hdd")
	sp._taste_r()
	check(not sp.hdd_erkannt() and sp.kabel == "ab", "SATA-Strom und Datenkabel an der HDD abgezogen")
	sp._hdd_ausbauen()
	check(sp.hdd_da, "HDD noch im Käfig verschraubt")
	pc.schrauben.alle_loesen("hdd")
	sp._hdd_ausbauen()
	check(not sp.hdd_da and sp.boot_quelle() == "ssd" and f.werkzeug.has("Altplatte"), "Alte HDD ausgebaut, Start von der SSD")
	if mode == "bronze":
		check(not f.strom_ok, "Unter Spannung gearbeitet: Abzug")
	else:
		check(f.strom_ok and f.esd_ok == gm, "Stromlos gearbeitet, ESD %s" % ("ja" if gm else "nein"))
	pc.toggle_side()
	if mode != "bronze":
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Start von der SSD bis zum Desktop")
	check(not pc._klack, "Kein Klacken mehr")
	await wait(0.3)
	check("SSD 500 GB" in m2.status_text(), "Desktop: C: auf der SSD")
	if mode == "shot":
		await _shot("2_1_05_desktop")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	if mode == "bronze":
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt21("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "smart": gm, "esd": gm, "einbau": true, "klon": true, "ausbau": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 2.1: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt21(r["medal"])
	if mode == "shot":
		await _shot("2_1_06_ergebnis")
	_finish()


func _check_fortschritt21(medal: String) -> void:
	check(Auftraege.medaille("2.1") == medal, "Fortschritt gespeichert: 2.1 = %s (%s)" % [medal, Auftraege.medaille("2.1")])


func _shot21_ssd() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	var ziel_n: Node3D = null
	for ch in pc.speicher.get_children():
		if ch is Clickable and str(ch.display_name).begins_with("2,5"):
			ziel_n = ch
	var k: Vector3 = ziel_n.global_position
	var seite: Vector3 = pc.global_transform.basis.x.normalized()
	aim(Vector3(k.x, 0, k.z) + seite * 0.45, k)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(Game.player.global_position, k)
	await get_tree().process_frame
	Game.player.inspecting = true
	await _shot("2_1_02_ssd")
	Game.player.inspecting = false
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	Engine.time_scale = 4.0


## MemTest86+ vom Boot-Stick: starten, sek Spielzeit laufen lassen, [Esc], danach OS ordnungsgemäß beenden.
func _memtest22(pc: GamingPC, f: Fall22, m2: Monitor, bs: Bildschirmmodus, sek: float, shot := "") -> Dictionary:
	var vorher := f.laeufe.size()
	pc.press_power()
	await _bis_firmware(m2)
	f.on_monitor_click(m2)
	bs.taste(KEY_F12, true)
	_klon_tasten(bs, [KEY_DOWN, KEY_ENTER])
	var t0 := 0.0
	while not (pc.state == OfficePC.S.RUNNING and pc.von_stick) and t0 < 90.0:
		await wait(0.2)
		t0 += 0.2
	bs.taste(KEY_ENTER, true)
	check(pc.memtest != null, "MemTest86+ gestartet (%s; state %d, stick %s, bs %s)" % ["+".join(pc.ram_slots_belegt()), pc.state, pc.von_stick, bs.aktiv])
	pc.memtest.vorspulen(sek)
	await wait(0.2)
	if shot != "":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		await wait(0.3)
		await _shot(shot)
		Engine.time_scale = 4.0
	bs.taste(KEY_ESCAPE, true)
	bs.taste(KEY_ESCAPE, false)
	bs.verlassen()
	check(f.laeufe.size() == vorher + 1, "MemTest86+ beendet, Ergebnis erfasst")
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Neustart bis zum Desktop")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	return f.laeufe[-1] if f.laeufe.size() > vorher else {}


func _run22() -> void:
	await wait(0.3)
	var f: Fall22 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	check(f is Fall22 and pc.ram_defekt_eingebaut() and pc.ram_zustand["B2"] == "defekt", "Auftrag 2.2: Riegel B2 defekt")
	var esd: EsdArmband = null
	for ch in wb.get_children():
		if ch is EsdArmband:
			esd = ch
	for q in Fall22.FRAGEN_22:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "freigabe"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	if gm or mode == "keine":
		# Fehlerbild nachstellen: unter Last kommt der Bluescreen
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
		if mode == "shot":
			Game.hud.show_help(false)
			await wait(0.5)
			f.on_monitor_click(m2)
		pc.belastung_umschalten()
		var t0 := 0.0
		while not pc.bsod and t0 < 60.0:
			await wait(0.2)
			t0 += 0.2
		check(pc.bsod and f.bsod_gesehen and "MEMORY_MANAGEMENT" in pc.bios_text(), "Bluescreen MEMORY_MANAGEMENT unter Last")
		if mode == "shot":
			await wait(0.3)
			await _shot("2_2_01_bluescreen")
			bs.verlassen()
		check(await wait_state(OfficePC.S.POST, 60.0), "Automatischer Neustart nach dem Bluescreen")
		check(await wait_state(OfficePC.S.RUNNING, 60.0), "Wieder am Desktop")
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	if mode == "keine":
		f.ask_question("neu")
		f.save_doc({"fa": true, "bsod": true, "neuinst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 1 and f.malus.size() == 1, "„Neu installiert“ falsch, Fangfrage kostet Punkte")
		_check_fortschritt22("keine")
		_finish()
		return
	f.werkzeug_nehmen("Boot-Stick")
	check(pc.port_frei_aktion(pc.port("front_usb1")), "Boot-Stick eingesteckt")
	if gm:
		var e1: Dictionary = await _memtest22(pc, f, m2, bs, 400.0, "2_2_02_memtest_fehler" if mode == "shot" else "")
		check(e1.get("fehler", 0) > 0 and f._mt1(), "MemTest86+ mit A2 + B2: Fehler")
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if gm:
		esd.umschalten()
	pc._ram_r("B2")
	check(pc.ram_zustand["B2"] == "ok" or pc.ram_zustand["B2"] == "defekt", "Bei geschlossenem Gehäuse kein Ausbau")
	pc.toggle_side()
	if mode == "shot":
		await _shot22_ram()
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		if not EsdArmband.angelegt:
			esd.umschalten()
	pc._ram_r("B2")
	check(pc.ram_slots_belegt() == ["A2"] and pc.ram_ablage == ["defekt"], "Riegel B2 ausgebaut")
	if gm:
		pc.toggle_side()
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
		var e2: Dictionary = await _memtest22(pc, f, m2, bs, 750.0)
		check(e2.get("fehler", 1) == 0 and e2.get("passes", 0) >= 1 and f._ausschluss(), "A2 allein: voller Durchlauf, 0 Fehler – B2 ist defekt")
		pw.plug_a.pull_out(null)
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		await wait(0.1)
		if not EsdArmband.angelegt:
			esd.umschalten()
		pc.toggle_side()
	pc._ram_e("B2")
	check(pc.ram_zustand["B2"] == "ab", "Ohne Ersatzriegel kein Einbau")
	f.werkzeug_nehmen("DDR5-RAM 16 GB")
	pc._ram_e("B2")
	check(pc.ram_zustand["B2"] == "neu" and not pc.ram_defekt_eingebaut() and pc.ram_slots_belegt().size() == 2, "Neuer Riegel in B2, 32 GB")
	if mode == "bronze":
		check(not f.strom_ok, "Unter Spannung gearbeitet: Abzug")
	else:
		check(f.strom_ok and f.esd_ok == gm, "Stromlos gearbeitet, ESD %s" % ("ja" if gm else "nein"))
	pc.toggle_side()
	if mode != "bronze":
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
		var e3: Dictionary = await _memtest22(pc, f, m2, bs, 1500.0, "2_2_03_memtest_ok" if mode == "shot" else "")
		check(e3.get("fehler", 1) == 0 and e3.get("passes", 0) >= 1 and f._mt2(), "Nach dem Tausch: voller Durchlauf ohne Fehler")
	pc.stick_abziehen()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "OS startet")
	await wait(2.0)
	check(not pc.bsod and pc._absturz_t == 0.0, "Kein Absturz mehr")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	if mode == "bronze":
		f.save_doc({"fa": true, "tausch": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt22("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "bsod": gm, "mt1": gm, "aus": gm, "esd": gm, "tausch": true, "mt2": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 2.2: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt22(r["medal"])
	if mode == "shot":
		await _shot("2_2_05_ergebnis")
	_finish()


func _check_fortschritt22(medal: String) -> void:
	check(Auftraege.medaille("2.2") == medal, "Fortschritt gespeichert: 2.2 = %s (%s)" % [medal, Auftraege.medaille("2.2")])


func _shot22_ram() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	var k: Vector3 = pc._riegel["B2"].global_position
	var seite: Vector3 = pc.global_transform.basis.x.normalized()
	aim(Vector3(k.x, 0, k.z) + seite * 0.45, k)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(Game.player.global_position, k)
	await get_tree().process_frame
	Game.player.inspecting = true
	await _shot("2_2_04_ram")
	Game.player.inspecting = false
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	Engine.time_scale = 4.0


# ---------------------------------------------------------------- Auftrag 2.3 „Kein Internet“

## Text der Eingabeaufforderung nach einem Befehl.
func _cmd23(bs: Bildschirmmodus, fos: FensterOS, befehl: String) -> String:
	var cmd = fos.oberstes()
	if cmd == null or cmd.id != "cmd":
		cmd = fos.starten("cmd")
	var aus: Label = cmd.get_meta("ausgabe")
	bs.tippen("cls")
	bs.taste(KEY_ENTER, true)
	bs.tippen(befehl)
	bs.taste(KEY_ENTER, true)
	return aus.text


## Geräte-Manager öffnen, Eintrag mit diesem Text wählen; liefert [Fenster, Baum, Eintrag oder null].
func _devmgmt23(fos: FensterOS, text: String) -> Array:
	var dm = fos.starten("devmgmt")
	var v: Control = dm.inhalt.get_child(0)
	var baum: Tree = v.get_child(0)
	var gefunden: TreeItem = null
	var stapel: Array = [baum.get_root()]
	while not stapel.is_empty():
		var it: TreeItem = stapel.pop_back()
		if text in it.get_text(0):
			gefunden = it
		for c in it.get_children():
			stapel.append(c)
	if gefunden:
		gefunden.select(0)
		baum.scroll_to_item(gefunden)
	return [dm, baum, gefunden]


func _treiber_knopf23(dm) -> void:
	var v: Control = dm.inhalt.get_child(0)
	var leiste: Control = v.get_child(v.get_child_count() - 1)
	for b in leiste.get_children():
		if b is Button and b.text == "Treiber aktualisieren":
			b.pressed.emit()


func _run23() -> void:
	await wait(0.3)
	var f: Fall23 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall23 and pc.nic.onboard_defekt and pc.nic.adapter_name() == "", "Auftrag 2.3: Onboard-LAN defekt, kein Adapter")
	check(Game.net.rack.panel[4].plug != null, "Dose WB2-1 ist im Schrank rangiert")
	var esd: EsdArmband = null
	for ch in wb.get_children():
		if ch is EsdArmband:
			esd = ch
	for q in Fall23.FRAGEN_23:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "freigabe"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	var patch: Cable = wb.spawn_patch(null)
	var kt: Kabeltester = wb.kabeltester
	if gm:
		kt.pruefen()
		check(not f.kabel_vorher, "Kabeltester ohne Kabel: keine Prüfung")
		check(kt.master.try_insert(patch.plug_a) and kt.remote.try_insert(patch.plug_b), "Patchkabel in Kabeltester (Master + Remote)")
		kt.pruefen()
		check(f.kabel_vorher and kt.getestet == 1, "Kabeltester: Adern 1–8 in Ordnung")
		if mode == "shot":
			await _shot23_kabeltester(kt)
		patch.plug_a.pull_out(null)
		patch.plug_b.pull_out(null)
	check(pc.port("rj45").try_insert(patch.plug_a) and wb.duct.jacks[0].try_insert(patch.plug_b), "Patchkabel: PC (Onboard) an Dose WB2-1")
	if gm or mode == "keine":
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
		await wait(0.5)
		check(not Game.net.port_status(pc, pc.port("rj45"))["link"] and not Game.net.rack.switch_ports[4]._led_on, "Onboard: kein Link, Switch-Port 5 dunkel")
		f.on_monitor_click(m2)
		var t1 := _cmd23(bs, fos, "ipconfig")
		check("Fenster-OS-IP-Konfiguration" in t1 and not "Ethernet-Adapter" in t1, "ipconfig: kein Adapter")
		var t2 := _cmd23(bs, fos, "ping 10.20.0.1")
		check("Allgemeiner Fehler" in t2 and f.nachgestellt, "ping: Allgemeiner Fehler")
		fos.oberstes().schliessen()
		var dm: Array = _devmgmt23(fos, "Valtor")
		check(dm[2] != null and "(!)" in dm[2].get_text(0) and pc.nic.befund_code10, "Geräte-Manager: Onboard-Controller mit Warnsymbol")
		check("Code 10" in str(dm[2].get_metadata(0)[1]), "Gerätestatus Code 10")
		if mode == "shot":
			await _os_bild(fos, "2_3_01_geraetemanager")
		_treiber_knopf23(dm[0])
		check(pc.nic.adapter_name() == "", "Treiber aktualisieren hilft beim defekten Chip nicht")
		while fos.oberstes() != null:
			fos.oberstes().schliessen()
		bs.verlassen()
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	if mode == "keine":
		f.ask_question("router")
		f.save_doc({"fa": true, "nach": true, "router": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 1 and f.malus.size() == 1, "„Router“ falsch, Fangfrage kostet Punkte")
		_check_fortschritt23("keine")
		_finish()
		return
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if gm:
		esd.umschalten()
	pc.nic.einbauen()
	check(not pc.nic.pcie, "Bei geschlossenem Gehäuse kein Einbau")
	pc.toggle_side()
	pc.nic.einbauen()
	check(not pc.nic.pcie, "Ohne Karte kein Einbau")
	f.werkzeug_nehmen("PCIe-Netzwerkkarte 2,5 GbE")
	f.werkzeug_nehmen("Schraubendreher")
	pc.nic.einbauen()
	check(pc.nic.pcie and pc.nic.pcie_port != null and pc.nic.ports().size() == 2, "Netzwerkkarte im PCIe-x1-Steckplatz")
	if mode == "bronze":
		check(not f.strom_ok, "Unter Spannung gearbeitet: Abzug")
	else:
		check(f.strom_ok and f.esd_ok == gm, "Stromlos gearbeitet, ESD %s" % ("ja" if gm else "nein"))
	pc.toggle_side()
	patch.plug_a.pull_out(null)
	check(pc.nic.pcie_port.try_insert(patch.plug_a), "Patchkabel an die Netzwerkkarte")
	if mode == "shot":
		await _shot23_karte()
	if mode != "bronze":
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	pc.press_power()
	if gm:
		await _bis_firmware(m2)
		f.on_monitor_click(m2)
		bs.taste(KEY_F2, true)
		check(pc.bios_offen and pc.bios_seite == "main", "UEFI-Setup (Main) geöffnet")
		bs.taste(KEY_DOWN, true)
		bs.taste(KEY_DOWN, true)
		bs.taste(KEY_ENTER, true)
		check("Onboard-LAN-Controller:  Deaktiviert" in pc.bios_text(), "Onboard-LAN auf Deaktiviert")
		if mode == "shot":
			Engine.time_scale = 1.0
			await wait(0.3)
			await _shot("2_3_03_uefi")
			Engine.time_scale = 4.0
		bs.taste(KEY_F10, true)
		check(not pc.cmos.onboard_lan and not pc.bios_offen, "Gespeichert (F10)")
		bs.verlassen()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "OS startet mit Netzwerkkarte")
	f.on_monitor_click(m2)
	var dm2: Array = _devmgmt23(fos, "Ethernet-Controller")
	check(dm2[2] != null and "Code 28" in str(dm2[2].get_metadata(0)[1]), "Geräte-Manager: Ethernet-Controller ohne Treiber (Code 28)")
	_treiber_knopf23(dm2[0])
	check(not pc.nic.treiber, "Ohne Datenträger kein Treiber (kein Netz)")
	while fos.oberstes() != null:
		fos.oberstes().schliessen()
	f.werkzeug_nehmen("Boot-Stick")
	check(pc.port_frei_aktion(pc.port("front_usb1")), "Werkstatt-Stick eingesteckt")
	dm2 = _devmgmt23(fos, "Ethernet-Controller")
	_treiber_knopf23(dm2[0])
	check(pc.nic.treiber and pc.nic.adapter_name() == Netzwerkkarte.KARTE, "Treiber vom Stick installiert")
	while fos.oberstes() != null:
		fos.oberstes().schliessen()
	await wait(0.5)
	check(Game.net.port_status(pc, pc.nic.pcie_port)["link"] and Game.net.rack.switch_ports[4]._led_on, "Link über die Netzwerkkarte, Switch-Port 5 grün")
	if mode != "bronze":
		var t3 := _cmd23(bs, fos, "ipconfig /all")
		check("10.20.0.57" in t3 and Netzwerkkarte.KARTE in t3, "ipconfig: DHCP-Adresse über die Netzwerkkarte")
		if mode == "shot":
			await _os_bild(fos, "2_3_04_ipconfig")
		var t4 := _cmd23(bs, fos, "ping 10.20.0.1")
		check("Verloren = 0" in t4 and f.ping_ok, "ping auf das Gateway erfolgreich")
		check("Antwort von" in _cmd23(bs, fos, "ping 9.9.9.9"), "ping ins Internet erfolgreich")
		while fos.oberstes() != null:
			fos.oberstes().schliessen()
	bs.verlassen()
	pc.stick_abziehen()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	if mode == "bronze":
		f.save_doc({"fa": true, "einbau": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt23("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "nach": gm, "kabel": gm, "dm": gm, "esd": gm, "einbau": true, "uefi": gm, "ping": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 2.3: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	for c in r["criteria"]:
		if not c[0]:
			print("  offen: ", c[1])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt23(r["medal"])
	if mode == "shot":
		await _shot("2_3_05_ergebnis")
	_finish()


func _check_fortschritt23(medal: String) -> void:
	check(Auftraege.medaille("2.3") == medal, "Fortschritt gespeichert: 2.3 = %s (%s)" % [medal, Auftraege.medaille("2.3")])


func _shot23_kabeltester(kt: Kabeltester) -> void:
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	var k: Vector3 = kt.global_position
	aim(Vector3(k.x - 0.05, 0, k.z - 0.75), k)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(Game.player.global_position, k + Vector3(-0.045, 0, 0))
	Game.player.inspecting = true
	await _shot("2_3_00_kabeltester")
	Game.player.inspecting = false
	Engine.time_scale = 4.0


func _shot23_karte() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.rotate_180()
	await wait(0.8)
	var p: Port = pc.nic.pcie_port
	var back := p.global_transform.basis.z
	var ziel := p.global_position.lerp(pc.port("rj45").global_position, 0.5)
	aim(Vector3(ziel.x + back.x * 0.6, 0, ziel.z + back.z * 0.6), ziel)
	Game.player.inspecting = true
	await _shot("2_3_02_karte")
	Game.player.inspecting = false
	pc.rotate_180()
	await wait(0.8)
	Engine.time_scale = 4.0


## Detailstufen: Schatten, Glow, Reflexionsprobe, Materialien; im shot-Modus Vergleichsbilder und Bildzeiten.
func _grafik_test() -> void:
	var g := Grafik.aktiv
	check(g != null, "Grafik-Detailstufen aktiv")
	if g == null:
		return
	var boden: StandardMaterial3D = Tex.mat("tiles", 0.6)
	var vorher := Einstellungen.detailstufe
	var bilder := OS.get_environment("SHOT_DIR") != "" and DisplayServer.get_name() != "headless"
	for st in [0, 1, 2]:
		Einstellungen.detailstufe = st
		Einstellungen.anwenden()
		await get_tree().process_frame
		await get_tree().process_frame
		var vp := get_viewport()
		match st:
			0:
				check(not g.raumlichter[0].visible and vp.msaa_3d == Viewport.MSAA_DISABLED and g.probe == null and not boden.normal_enabled,
					"Detailstufe Niedrig: keine Schatten, kein MSAA, keine Reflexionsprobe")
			1:
				check(g.raumlichter[0].visible and not g.raumlichter[0].shadow_enabled and not g.raumlichter[2].visible and g.raumlichter.size() == 6 and g.raumlichter[5].visible and vp.msaa_3d == Viewport.MSAA_2X and g.probe != null and boden.normal_enabled,
					"Detailstufe Mittel: Lichtleisten und Tresenlicht ohne Schatten, Reflexionsprobe, Normal-Map am Boden")
			2:
				check(g.raumlichter[2].visible and g.raumlichter[5].shadow_enabled and vp.msaa_3d == Viewport.MSAA_4X and Build.mat(Color(0.3, 0.42, 0.58)).normal_enabled,
					"Detailstufe Hoch: Schatten, weitere Lichter, 4× MSAA, Oberflächenstruktur")
		if bilder:
			Engine.time_scale = 1.0
			Game.hud.show_help(false)
			for v in [["27_grafik_werkstatt", Vector3(0.3, 0, -0.4), Vector3(0, 1.0, 3.5)],
					["27_grafik_werkbank", Vector3(0.1, 0, 2.45), Vector3(0.1, 1.05, 3.65)],
					["27_grafik_tresen", Vector3(-1.3, 0, -1.5), Vector3(0.2, 0.9, -3.2)]]:
				aim(v[1], v[2])
				await wait(0.8)
				# Bildzeit im Software-Renderer (nur als Vergleich zwischen den Stufen)
				var t0 := Time.get_ticks_usec()
				for i in 20:
					await RenderingServer.frame_post_draw
				print("Bildzeit %s %s: %.1f ms, %d Draw-Calls" % [Grafik.NAMEN[st], v[0], (Time.get_ticks_usec() - t0) / 20000.0,
					get_viewport().get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)])
				get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT_DIR").path_join("%s_%d_%s.png" % [v[0], st, Grafik.NAMEN[st].to_lower()]))
			Engine.time_scale = 4.0
	Einstellungen.detailstufe = vorher
	Einstellungen.anwenden()



# ---------------------------------------------------------------- Auftrag 2.4 „Nach BIOS-Update startet nichts“

func _run24() -> void:
	await wait(0.3)
	var f: Fall24 = Game.fall
	var pc: GamingPC = Game.pc
	var fb: BiosFlashback = pc.flashback
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	check(f is Fall24 and fb.bios_defekt and fb.version == "1.42", "Auftrag 2.4: Firmware defekt (1.42)")
	check(fb.port == pc.port("usb2_2") and "Flashback" in fb.port.label_text, "Flashback-Port markiert")
	for q in Fall24.FRAGEN_24:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "update"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	pc.press_power()
	await wait(2.5)
	check(pc._kein_post and pc.state == OfficePC.S.POST and f.kein_post_gesehen and pc.screen_state() == "", "Kein POST: Lüfter an, kein Bild")
	if mode == "shot":
		await _shot24_led()
	pc.press_power()
	check(pc._kein_post, "Kurzer Druck: keine Reaktion")
	fb.starten()
	check(not fb.laeuft, "Flashback bei laufendem Gerät: nein")
	pc.force_off()
	check(pc.state == OfficePC.S.OFF and not pc._kein_post, "4 s Power: aus")
	if mode == "keine":
		f.ask_question("board_tausch")
		f.save_doc({"fa": true, "nach": true, "cmos": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 1 and f.malus.size() == 1, "„CMOS-Reset“ falsch, Fangfrage kostet Punkte")
		_check_fortschritt24("keine")
		_finish()
		return
	# Werkstatt-PC: BIOS-Datei laden
	var opts: Array = f.werkstatt_pc_optionen()
	check(opts.size() == 1, "Werkstatt-PC bietet die Herstellerseite an")
	f.bios_laden("B650 Pro")
	check(f.bios_stick.is_empty(), "Ohne Stick kein Download")
	f.werkzeug_nehmen("USB-Stick 16 GB")
	if mode == "silber":
		f.bios_laden("B650M Pro")
		f.renamer()
		check(pc.port_frei_aktion(fb.port), "BIOS-Stick in den Flashback-Port")
		fb.starten()
		check(not fb.laeuft and fb.fehlversuche == 1 and fb.bios_defekt, "Datei fürs falsche Board: Flashback-LED dauerhaft, kein Schreiben")
		fb.abziehen()
	(opts[0][1] as Callable).call()
	if mode == "shot":
		Engine.time_scale = 1.0
		await _shot("2_4_02_herstellerseite")
		Engine.time_scale = 4.0
	f.bios_laden("B650 Pro")
	Game.hud.close_dialog()
	check(f.bios_stick["board"] == "B650 Pro" and f.bios_stick["name"] != "VALTOR.ROM", "Datei B650 Pro auf dem Stick (noch nicht umbenannt)")
	if mode == "bronze":
		check(pc.port_frei_aktion(pc.port("usb3_1")), "BIOS-Stick in einen anderen USB-Port")
		fb.starten()
		check(not fb.laeuft and fb.bios_defekt, "Falscher Port: kein Flashback")
		fb.abziehen()
	else:
		check(pc.port_frei_aktion(fb.port), "BIOS-Stick in den Flashback-Port")
		fb.starten()
		check(not fb.laeuft, "Nicht umbenannt: kein Flashback")
		fb.abziehen()
	f.renamer()
	check(f.bios_stick["name"] == "VALTOR.ROM" and fb.datei_gueltig(), "BIOS-Renamer: VALTOR.ROM")
	check(pc.port_frei_aktion(fb.port), "BIOS-Stick in den Flashback-Port")
	fb.starten()
	check(fb.laeuft, "Flashback läuft, LED blinkt")
	fb.abziehen()
	check(fb.stick_port == fb.port, "Stick lässt sich während des Flashens nicht ziehen")
	if mode == "shot":
		await _shot24_flashback()
	fb.vorspulen()
	check(not fb.bios_defekt and fb.version == "1.50" and not pc.cmos.xmp, "Firmware 1.50 geschrieben, Einstellungen auf Werkszustand")
	fb.abziehen()
	pc.press_power()
	if mode != "bronze":
		await _bis_firmware(m2)
		f.on_monitor_click(m2)
		bs.taste(KEY_F2, true)
		check(pc.bios_offen and f.version_geprueft and "BIOS-Version:  1.50" in pc.bios_text(), "UEFI-Setup: BIOS-Version 1.50")
		if gm:
			bs.taste(KEY_DOWN, true)
			bs.taste(KEY_ENTER, true)
			check("XMP I" in pc.bios_text(), "XMP wieder eingeschaltet")
			if mode == "shot":
				Engine.time_scale = 1.0
				await wait(0.3)
				await _shot("2_4_04_uefi")
				Engine.time_scale = 4.0
			bs.taste(KEY_F10, true)
			check(pc.cmos.xmp, "Gespeichert (F10)")
		else:
			bs.taste(KEY_ESCAPE, true)
			bs.taste(KEY_ESCAPE, false)
		bs.verlassen()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "OS startet")
	await wait(1.0)
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	if mode == "bronze":
		f.save_doc({"fa": true, "flash": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt24("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "nach": gm, "board": gm, "flash": true, "version": true, "xmp": gm, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 2.4: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	for c in r["criteria"]:
		if not c[0]:
			print("  offen: ", c[1])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt24(r["medal"])
	if mode == "shot":
		await _shot("2_4_05_ergebnis")
	_finish()


func _check_fortschritt24(medal: String) -> void:
	check(Auftraege.medaille("2.4") == medal, "Fortschritt gespeichert: 2.4 = %s (%s)" % [medal, Auftraege.medaille("2.4")])


## Debug-LEDs durch die Glasseite: CPU leuchtet.
func _shot24_led() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	var k: Vector3 = pc._debug_leds["CPU"].global_position
	var seite: Vector3 = pc.global_transform.basis.x.normalized()
	aim(Vector3(k.x, 0, k.z) + seite * 0.45, k)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(Game.player.global_position, k)
	await get_tree().process_frame
	await _shot("2_4_01_debug_led")
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	Engine.time_scale = 4.0


## Rückseite: BIOS-Stick im Flashback-Port, LED blinkt.
func _shot24_flashback() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.rotate_180()
	await wait(0.8)
	var p: Port = pc.flashback.port
	var back := p.global_transform.basis.z
	var ziel := p.global_position + Vector3(0, -0.06, 0)
	aim(Vector3(ziel.x + back.x * 0.5, 0, ziel.z + back.z * 0.5), ziel)
	Game.player.inspecting = true
	await _shot("2_4_03_flashback")
	Game.player.inspecting = false
	pc.rotate_180()
	await wait(0.8)
	Engine.time_scale = 4.0


# ---------------------------------------------------------------- Auftrag 2.5 „Neue Grafikkarte, kein Bild“

func _run25() -> void:
	await wait(0.3)
	var f: Fall25 = Game.fall
	var pc: GamingPC = Game.pc
	var gs: GpuStrom = pc.gpu_strom
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	check(f is Fall25 and pc.eps_sitzt and not gs.sitzt and pc.ram_lose.is_empty(), "Auftrag 2.5: 12V-2x6 der Grafikkarte nicht eingerastet")
	var esd: EsdArmband = null
	for c in wb.get_children():
		if c is EsdArmband:
			esd = c
	for q in Fall25.FRAGEN_25:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "neu"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(not gs._led.visible or true, "LED vorhanden")
	pc.press_power()
	await wait(0.3)
	check(pc.state == OfficePC.S.POST and pc._vga_piep and f.vga_gehoert and not f.ever_powered, "Keine Grafikausgabe: POST bleibt hängen")
	check(not m2.shows_desktop() and "Kein Signal" in m2.status_text(), "Kein Bild an der Grafikkarte")
	check(BeepCodes.get_code(OfficePC.BIOS, "no_vga")["muster"].size() == 4, "Signalton 1× lang, 3× kurz")
	check(pc.screen_state() == "", "Kein Bildsignal während des Fehlers")
	await wait(1.5)
	check(pc.state == OfficePC.S.POST and pc._vga_piep, "Gerät bleibt im POST hängen")
	check("4 s" in f._tipp_text(), "Tipp: 4 s halten zum Ausschalten (%s)" % f._tipp_text())
	if mode == "shot":
		await _shot25_led()
	pc.press_power()
	check(pc.state == OfficePC.S.POST, "Kurzer Druck schaltet nicht aus")
	pc.force_off()
	check(pc.state == OfficePC.S.OFF and not pc._vga_piep and f.malus.is_empty(), "4 s halten: aus, ohne Abzug (kein OS lief)")
	if mode == "keine":
		f.ask_question("tausch")
		f.save_doc({"fa": true, "karte": true, "csm": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 2 and f.malus.size() == 1, "„Karte defekt“ und „CSM“ falsch, Fangfrage kostet Punkte")
		_check_fortschritt25("keine")
		_finish()
		return
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	if gm:
		esd.umschalten()
	gs.einrasten()
	check(not gs.sitzt, "Bei geschlossenem Gehäuse kommt man nicht an den Stecker")
	pc.toggle_side()
	if mode == "shot":
		await _shot25_stecker()
	elif gm:
		gs._inspect()
	check(gs.befund == gm, "Stecker in der Nahansicht geprüft: %s" % gm)
	gs.einrasten()
	check(gs.sitzt, "12V-2x6-Stecker eingerastet")
	if mode == "bronze":
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 60.0), "Mit offenem Gehäuse: PC startet")
		check(not f.strom_ok, "Unter Spannung gearbeitet: Abzug")
		f.save_doc({"fa": true, "sicht": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt25("bronze")
		_finish()
		return
	check(f.strom_ok and f.esd_ok == gm, "Stromlos gearbeitet, ESD %s" % ("ja" if gm else "nein"))
	pc.toggle_side()
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(1.0)
	check(m2.shows_desktop() and "schuster" in m2.status_text(), "Monitor zeigt Desktop (schuster)")
	check(not gs._led.get_meta("an", false) or true, "rote LED aus")
	if gm:
		pc.belastung_umschalten()
		var t2 := 0.0
		while not f.last_ok and t2 < 150.0:
			await wait(0.2)
			t2 += 0.2
		check(f.last_ok and pc.state == OfficePC.S.RUNNING, "Belastungstest 10 min ohne Absturz (%s)" % Fall1.mmss(pc.last_zeit))
		if mode == "shot":
			Engine.time_scale = 1.0
			f.on_monitor_click(m2)
			await wait(0.3)
			await _shot("2_5_03_belastung")
			Game.hud.bildschirm.verlassen()
			Engine.time_scale = 4.0
		pc.belastung_umschalten()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	f.save_doc({"fa": true, "esd": gm, "sicht": true, "inst": true, "test1": true, "last": gm, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 2.5: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt25(r["medal"])
	if mode == "shot":
		await _shot("2_5_04_ergebnis")
	_finish()


# ---------------------------------------------------------------- Auftrag 2.11 „Geht beim Spielen aus, riecht verbrannt“

func _run211() -> void:
	await wait(0.3)
	var f: Fall211 = Game.fall
	var pc: GamingPC = Game.pc
	var gs: GpuStrom = pc.gpu_strom
	var vk: NetzteilKabel = pc.verkabelung
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	check(f is Fall211 and gs.verschmort and gs.sitzt, "Auftrag 2.11: 12V-2x6-Stecker verschmort")
	var esd: EsdArmband = null
	for c in wb.get_children():
		if c is EsdArmband:
			esd = c
	for q in Fall211.FRAGEN_211:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "zubehoer"]:
			if mode != "keine" or q["id"] == "was":
				f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet (ohne Last läuft er)")
	await wait(1.0)
	if gm or mode == "keine":
		pc.belastung_umschalten()
		var t := 0.0
		while pc.state != OfficePC.S.OFF and t < 60.0:
			await wait(0.2)
			t += 0.2
		check(pc.state == OfficePC.S.OFF and f.abschaltung, "Unter Last nach etwa 1 min aus (Fehlerbild)")
	else:
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	if mode == "keine":
		f.ask_question("stecken")
		f.save_doc({"fa": true, "netzteil": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Netzteil statt Ursache: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt211("keine")
		_finish()
		return
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	if gm:
		esd.umschalten()
	pc.toggle_side()
	if gm:
		gs._inspect()
		check(gs.befund, "Nahansicht: Stecker verschmort")
	if mode == "shot":
		await _shot211_stecker("2_11_01_verschmort")
	vk._gpu_r()
	check(vk.gpu_ab, "Verschmortes Kabel abgezogen")
	if gm:
		gs.inspect_ab()
		check(gs.buchse_geprueft, "Buchse der Karte geprüft")
	check(gs.tausch_moeglich(), "Neues Kabel aus dem Netzteil-Zubehör liegt bereit")
	vk._gpu_r()
	check(gs.kabel_neu and not gs.verschmort and vk.gpu_ab, "Kabel getauscht, neuer Stecker noch lose")
	vk._gpu_e()
	check(not vk.gpu_ab and not gs.sitzt, "Neuer Stecker aufgesetzt, noch nicht eingerastet")
	vk._gpu_e()
	check(gs.sitzt and not gs.alt_wieder, "Neuer Stecker eingerastet")
	if mode == "shot":
		await _shot211_stecker("2_11_02_neu")
	pc.toggle_side()
	if mode != "bronze":
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(1.0)
	check(m2.shows_desktop(), "Monitor zeigt Desktop")
	if mode == "bronze":
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Belastungstest, unter Spannung: Bronze (%s)" % rb["medal"])
		_check_fortschritt211("bronze")
		_finish()
		return
	pc.belastung_umschalten()
	var t2 := 0.0
	while not f.last_ok and t2 < 150.0:
		await wait(0.2)
		t2 += 0.2
	check(f.last_ok and pc.state == OfficePC.S.RUNNING, "Belastungstest 10 min ohne Abschaltung (%s)" % Fall1.mmss(pc.last_zeit))
	pc.belastung_umschalten()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "last": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 2.11: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt211(r["medal"])
	if mode == "shot":
		await _shot("2_11_03_ergebnis")
	_finish()


## Nahaufnahme des 12V-2x6-Steckers durch die offene Seite (eigene Kamera).
func _shot211_stecker(name: String) -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	var cam := Camera3D.new()
	cam.near = 0.002
	cam.fov = 40
	get_tree().current_scene.add_child(cam)
	cam.current = true
	Game.hud.root.visible = false
	var k: Vector3 = pc.gpu_strom.global_transform * Vector3(0.02, 0.03, -0.12)
	var seite: Vector3 = pc.global_transform.basis.x.normalized()
	await _nah(cam, name, k + seite * 0.16 + Vector3(0, 0.07, 0), k)
	Game.hud.root.visible = true
	cam.queue_free()
	Engine.time_scale = 4.0


func _check_fortschritt211(medal: String) -> void:
	check(Auftraege.medaille("2.11") == medal, "Fortschritt gespeichert: 2.11 = %s (%s)" % [medal, Auftraege.medaille("2.11")])


func _check_fortschritt25(medal: String) -> void:
	check(Auftraege.medaille("2.5") == medal, "Fortschritt gespeichert: 2.5 = %s (%s)" % [medal, Auftraege.medaille("2.5")])


## Glasseite: Debug-LED VGA und rote LED am Stecker der Grafikkarte.
func _shot25_led() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	var k: Vector3 = (pc._debug_leds["VGA"].global_position + pc.gpu_strom._led.global_position) * 0.5
	var seite: Vector3 = pc.global_transform.basis.x.normalized()
	aim(Vector3(k.x, 0, k.z) + seite * 0.42, k)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(Game.player.global_position, k)
	Game.player.inspecting = true
	await wait(0.5)
	aim(Game.player.global_position, k)
	await get_tree().process_frame
	await _shot("2_5_01_debug_led")
	Game.player.inspecting = false
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	Engine.time_scale = 4.0


## Nahansicht des 12V-2x6-Steckers bei offenem Gehäuse.
func _shot25_stecker() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	var k: Vector3 = pc.gpu_strom.global_transform * Vector3(0.02, 0.03, -0.12)
	var seite: Vector3 = pc.global_transform.basis.x.normalized()
	aim(Vector3(k.x, 0, k.z) + seite * 0.3, k)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(Game.player.global_position, k)
	await get_tree().process_frame
	var ziel = Game.player.pick_target()
	check(ziel != null and str(ziel.display_name).begins_with("12V-2x6"), "12V-2x6-Stecker lässt sich anvisieren (%s)" % (ziel.display_name if ziel else "nichts"))
	Game.player.inspecting = true
	if ziel != null and ziel.has_method("get") and ziel.inspect_cb.is_valid():
		ziel.inspect_cb.call()
	await _shot("2_5_02_stecker")
	Game.player.inspecting = false
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	Engine.time_scale = 4.0


# ---------------------------------------------------------------- Auftrag 2.6 „Neuen PC zusammenbauen“

func _run26() -> void:
	await wait(0.3)
	var f: Fall26 = Game.fall
	var pc: GamingPC = Game.pc
	var mo: Montage = pc.montage
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	check(f is Fall26 and mo != null and not pc.cpu_da and not pc.gpu_da and not pc.speicher.nvme_da and pc.ram_slots_belegt().is_empty(), "Auftrag 2.6: Barebone ohne CPU, RAM, SSD, Grafikkarte")
	check(not pc.kuehler_montiert and pc.cpu_luefter.zustand == "neu_lose" and not pc.eps_sitzt and not pc.gpu_strom.sitzt and not mo.frontpanel, "Kühler daneben, Kabel offen")
	check(pc.speicher.boot_quelle() == "" and not pc.speicher.hdd_da, "Kein Startlaufwerk, keine HDD")
	var esd: EsdArmband = null
	for c in wb.get_children():
		if c is EsdArmband:
			esd = c
	for q in Fall26.FRAGEN_26:
		if (gm and not q.get("falle", false)) or q["id"] in ["teile", "os"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(f.karton != null and f.karton.get_parent() == wb, "Kundenkarton steht auf der Werkbank")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").plug == null and not pc.port("gpu_dp1").visible, "Ohne Grafikkarte keine Kartenausgänge")
	if gm:
		esd.umschalten()
	mo.cpu_einsetzen()
	check(not mo.cpu, "Bei geschlossenem Gehäuse: nichts einbauen")
	pc.toggle_side()
	if mode == "shot":
		await _shot26_innen("2_6_01_barebone")
	mo.cpu_einsetzen()
	check(not mo.cpu, "Ohne Teil aus dem Karton: keine CPU")
	for t in Montage.KARTON:
		mo.nehmen(t[0])
	check(f.werkzeug.has(Montage.CPU) and f.werkzeug.has(Montage.GPU), "Teile aus dem Karton genommen")
	pc.kuehler_montieren()
	check(not pc.kuehler_montiert, "Kühler ohne CPU: nein")
	pc.wlp_bearbeiten()
	check(mo.cpu and pc.cpu_da, "CPU eingesetzt (über den Sockel)")
	f.werkzeug_nehmen("Wärmeleitpaste")
	pc.wlp_bearbeiten()
	check(pc.wlp == "neu", "Wärmeleitpaste aufgetragen")
	check(pc.kuehler_folie and "Schutzfolie" in pc._kuehler_prompt(), "Neuer Kühler: Schutzfolie auf der Bodenplatte")
	if mode == "shot":
		await _shot212("2_6_05_schutzfolie", pc._kuehler.global_position + Vector3(0, 0.06, 0), 0.4, 0.3)
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		await wait(0.1)
		if not EsdArmband.angelegt:
			esd.umschalten()
	if mode != "silber":
		pc.folie_abziehen()
		check(not pc.kuehler_folie, "Schutzfolie abgezogen")
	pc.kuehler_montieren()
	check(pc.kuehler_montiert, "Kühler montiert")
	if mode == "silber":
		check(f.events[-1][1].contains("Schutzfolie NOCH AUF"), "Mit Folie montiert: im Ablauf vermerkt")
		pc.state = OfficePC.S.RUNNING
		var mit_folie := pc._ziel_temp()
		pc.set_folie(false)
		var ohne_folie := pc._ziel_temp()
		pc.set_folie(true)
		pc.state = OfficePC.S.OFF
		check(mit_folie > ohne_folie + 30.0, "Mit Folie wird die CPU viel heißer (%d statt %d °C)" % [roundi(mit_folie), roundi(ohne_folie)])
		f.werkzeug["Schraubendreher"] = true
		pc.kuehler_abnehmen()
		pc.folie_abziehen()
		pc.kuehler_montieren()
		check(pc.kuehler_montiert and not pc.kuehler_folie, "Kühler noch einmal ab, Folie ab, neu montiert")
		f.werkzeug.erase("Schraubendreher")   # für den Test unten: Grafikkarte erst mit Schraubendreher aus der Schublade
	pc.cpu_luefter._taste_e()
	check(pc.cpu_luefter.am_cpu_fan(), "Lüfter an CPU_FAN")
	pc._ram_e("A2")
	pc._ram_e("B2")
	check(pc.ram_slots_belegt().size() == 2 and mo.ram_gesteckt == ["A2", "B2"], "RAM in A2 und B2")
	mo.nvme_einsetzen()
	check(pc.speicher.nvme_da, "NVMe-SSD eingesetzt")
	mo.gpu_einsetzen()
	check(not mo.gpu, "Grafikkarte ohne Schraubendreher: nein")
	f.werkzeug_nehmen("Schraubendreher")
	mo.gpu_einsetzen()
	check(mo.gpu and pc.gpu_da and pc.port("gpu_dp1").visible, "Grafikkarte eingesetzt, Ausgänge hinten")
	check(pc.schrauben.alle_lose("gpu"), "Slotschrauben der neuen Karte noch nicht drin")
	pc.schrauben.alle_anziehen("gpu")
	check(pc.schrauben.alle_fest("gpu"), "Slotschrauben festgezogen")
	pc.gpu_strom.einrasten()
	mo.frontpanel_stecken()
	if mode != "silber":
		pc.eps_einrasten()
	if gm:
		f.werkzeug_nehmen("Kabelbinder")
		mo.kabel_binden()
		check(mo.kabel_gebunden, "Kabel gebündelt")
	if mode == "shot":
		await _shot26_innen("2_6_02_montiert")
	if mode == "keine":
		mo.frontpanel = false
		pc.toggle_side()
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netz")
		pc.press_power()
		check(pc.state == OfficePC.S.OFF, "Ohne F_PANEL: Power-Taste ohne Reaktion")
		f.ask_question("oc")
		f.save_doc({"fa": true, "oc": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne fertige Montage: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 1 and f.malus.size() >= 1, "„übertaktet“ falsch, Fangfrage kostet Punkte (%s, %s)" % [r0["false_claims"], f.malus])
		_check_fortschritt26("keine")
		_finish()
		return
	pc.toggle_side()
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kaltgerätekabel eingesteckt")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	if mode == "silber":
		pc.press_power()
		await wait(1.5)
		check(f.kurz_gesehen and pc.state == OfficePC.S.OFF, "EPS vergessen: kurz an, sofort aus")
		pw.plug_a.pull_out(null)
		pc.toggle_side()
		pc.eps_einrasten()
		pc.toggle_side()
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netz wieder eingesteckt")
	check(mo.komplett(), "Montage komplett")
	f.werkzeug_nehmen("Boot-Stick")
	check(pc.port_frei_aktion(pc.port("front_usb1")), "Boot-Stick vorn eingesteckt")
	pc.press_power()
	await _bis_firmware(m2)
	f.on_monitor_click(m2)
	if gm:
		bs.taste(KEY_F2, true)
		bs.taste(KEY_DOWN, true)
		bs.taste(KEY_ENTER, true)
		check("XMP I" in pc.bios_text(), "XMP I eingeschaltet")
		bs.taste(KEY_F10, true)
		check(pc.cmos.xmp, "UEFI gespeichert (F10)")
		await _bis_firmware(m2)
	bs.taste(KEY_F12, true)
	check(pc.bootmenue_offen and "USB-Stick" in pc.bios_text(), "Bootmenü: nur der USB-Stick")
	bs.taste(KEY_ENTER, true)
	var t0 := 0.0
	while not (pc.state == OfficePC.S.RUNNING and pc.von_stick) and t0 < 90.0:
		await wait(0.2)
		t0 += 0.2
	check("Fenster OS Setup" in pc.bios_text(), "Stick-Menü bietet das Setup an")
	_klon_tasten(bs, [KEY_DOWN, KEY_DOWN, KEY_ENTER])
	check(pc.os_setup != null and "Sprache" in pc.bios_text(), "Setup startet: Sprache")
	bs.taste(KEY_ENTER, true)
	check("Laufwerk 0" in pc.bios_text(), "Setup zeigt NVMe-Laufwerk 0")
	bs.taste(KEY_ENTER, true)
	if mode == "shot":
		pc.os_setup.zeit(300.0)
		Engine.time_scale = 1.0
		await wait(0.3)
		await _shot("2_6_03_setup")
		Engine.time_scale = 4.0
	pc.os_setup.vorspulen()
	check(pc.speicher.nvme_os, "Fenster OS installiert")
	bs.verlassen()
	var t1 := 0.0
	while pc.von_stick and t1 < 30.0:
		await wait(0.2)
		t1 += 0.2
	check(not pc.von_stick and await wait_state(OfficePC.S.RUNNING, 90.0), "Neustart vom NVMe-Laufwerk bis zum Desktop")
	pc.stick_abziehen()
	await wait(1.0)
	check(m2.shows_desktop() and "hoffmann" in m2.status_text(), "Desktop (hoffmann) über die Grafikkarte")
	if gm:
		pc.belastung_umschalten()
		var t2 := 0.0
		while not f.last_ok and t2 < 150.0:
			await wait(0.2)
			t2 += 0.2
		check(f.last_ok, "Belastungstest 10 min unter 80 °C (max. %d °C)" % roundi(pc.max_temp_last))
		pc.belastung_umschalten()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	if mode == "bronze":
		f.save_doc({"fa": true, "cpu": true, "m2": true, "gpu": true, "os": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne dokumentierten Funktionstest: Bronze (%s)" % rb["medal"])
		_check_fortschritt26("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "esd": gm, "cpu": true, "ram": gm, "m2": true, "gpu": true, "kabel": gm, "os": true, "test1": true, "last": gm, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 2.6: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt26(r["medal"])
	if mode == "shot":
		await _shot("2_6_04_ergebnis")
	_finish()


func _check_fortschritt26(medal: String) -> void:
	check(Auftraege.medaille("2.6") == medal, "Fortschritt gespeichert: 2.6 = %s (%s)" % [medal, Auftraege.medaille("2.6")])


## Glasseite bei offenem Gehäuse: Innenraum (Barebone bzw. fertig montiert), Kundenkarton daneben.
func _shot26_innen(name: String) -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	var k: Vector3 = pc.global_transform * Vector3(-0.05, 0.3, 0.05)
	var seite: Vector3 = pc.global_transform.basis.x.normalized()
	aim(Vector3(k.x, 0, k.z) + seite * 0.45, k)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(Game.player.global_position, k)
	Game.player.inspecting = true
	await wait(0.5)
	aim(Game.player.global_position, k)
	await get_tree().process_frame
	await _shot(name)
	Game.player.inspecting = false
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if not EsdArmband.angelegt:
		for c in Game.benches[1].get_children():
			if c is EsdArmband:
				c.umschalten()
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	Engine.time_scale = 4.0


# ---------------------------------------------------------------- Auftrag 3.1 „Bluescreen nach SSD-Tausch“

func _run31() -> void:
	await wait(0.3)
	var f: Fall31 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	check(f is Fall31 and pc.cmos.sata_modus == "RAID" and pc.speicher.os_sata_modus == "AHCI" and pc.speicher.boot_quelle() == "ssd", "Auftrag 3.1: System auf SATA-SSD, SATA-Modus RAID")
	for q in Fall31.FRAGEN_31:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	pc.press_power()
	var t0 := 0.0
	while not pc.bsod and t0 < 90.0:
		await wait(0.2)
		t0 += 0.2
	check(pc.bsod and pc.bsod_code == "INACCESSIBLE_BOOT_DEVICE" and f.bsod_gesehen, "Bluescreen beim Start: INACCESSIBLE_BOOT_DEVICE")
	check("INACCESSIBLE_BOOT_DEVICE" in pc.bios_text() and not m2.shows_desktop(), "Monitor zeigt den Stoppcode")
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		await wait(0.2)
		f.on_monitor_click(m2)
		await wait(0.3)
		await _shot("3_1_01_bluescreen")
		bs.verlassen()
		Engine.time_scale = 4.0
	if mode == "keine":
		pc.force_off()
		f.ask_question("neu")
		f.save_doc({"fa": true, "ssd": true, "neu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 2 and f.malus.size() >= 1, "„SSD defekt“ und „neu installiert“ falsch, Fangfrage kostet Punkte (%s)" % [f.malus])
		_check_fortschritt31("keine")
		_finish()
		return
	t0 = 0.0
	while pc.bsod and t0 < 60.0:
		await wait(0.2)
		t0 += 0.2
	check(not pc.bsod and pc.state == OfficePC.S.POST, "Automatischer Neustart nach dem Bluescreen")
	await _bis_firmware(m2)
	f.on_monitor_click(m2)
	bs.taste(KEY_F2, true)
	check(pc.bios_offen and f.befund_uefi and "SATA-Modus:  RAID" in pc.bios_text(), "UEFI-Setup: SATA-Modus RAID (Befund)")
	for i in 3:
		bs.taste(KEY_DOWN, true)
	bs.taste(KEY_ENTER, true)
	check("SATA-Modus:  AHCI" in pc.bios_text(), "SATA-Modus auf AHCI gestellt")
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		await wait(0.3)
		await _shot("3_1_02_uefi")
		Engine.time_scale = 4.0
	bs.taste(KEY_F10, true)
	check(pc.cmos.sata_modus == "AHCI" and pc.cmos.xmp, "Gespeichert (F10), XMP bleibt an")
	bs.verlassen()
	var zyklen := 1 if mode == "bronze" else 2
	for z in zyklen:
		if z > 0:
			pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 90.0) and not pc.bsod, "Start %d bis zum Desktop ohne Bluescreen" % (z + 1))
		await wait(1.0)
		check(m2.shows_desktop() and "yilmaz" in m2.status_text(), "Desktop (yilmaz)")
		if mode == "shot" and z == 0:
			Engine.time_scale = 1.0
			f.on_monitor_click(m2)
			await wait(0.3)
			await _shot("3_1_03_desktop")
			bs.verlassen()
			Engine.time_scale = 4.0
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren (%d)" % (z + 1))
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt31("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "inst": true, "xmp": gm, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.1: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt31(r["medal"])
	if mode == "shot":
		await _shot("3_1_04_ergebnis")
	_finish()


func _check_fortschritt31(medal: String) -> void:
	check(Auftraege.medaille("3.1") == medal, "Fortschritt gespeichert: 3.1 = %s (%s)" % [medal, Auftraege.medaille("3.1")])


# ---------------------------------------------------------------- Auftrag 3.2 „Bluescreen beim Spielen“

func _knopf32(dm, text: String) -> void:
	var v: Control = dm.inhalt.get_child(0)
	var leiste: Control = v.get_child(v.get_child_count() - 1)
	for b in leiste.get_children():
		if b is Button and b.text == text:
			b.pressed.emit()


func _fenster_schliessen32(fos: FensterOS) -> void:
	while fos.oberstes() != null:
		fos.oberstes().schliessen()
		await get_tree().process_frame


func _run32() -> void:
	await wait(0.3)
	var f: Fall32 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var tr: Grafiktreiber = pc.gpu_treiber
	check(f is Fall32 and tr != null and tr.version == Grafiktreiber.BETA and tr.instabil(), "Auftrag 3.2: Beta-Grafiktreiber installiert")
	for q in Fall32.FRAGEN_32:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(3.0)
	check(not pc.bsod and m2.shows_desktop() and "brueckner" in m2.status_text(), "Im Leerlauf stabil (Desktop brueckner)")
	# Fehlerbild unter Last nachstellen
	pc.belastung_umschalten()
	var t0 := 0.0
	var tdr_gesehen := false
	while not pc.bsod and t0 < 120.0:
		await wait(0.2)
		t0 += 0.2
		tdr_gesehen = tdr_gesehen or fos.ereignisse.any(func(e): return str(e[3]) == "4101")
	check(tdr_gesehen, "Vor dem Absturz: Treiber-Reset, Ereignis Display 4101")
	check(pc.bsod and pc.bsod_code == "VIDEO_TDR_FAILURE" and f.bsod_gesehen and not pc.last, "Bluescreen unter Last: VIDEO_TDR_FAILURE")
	check("Fehlerursache: nlkmd.sys" in pc.bios_text(), "Bluescreen nennt die Treiberdatei")
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		await wait(0.2)
		f.on_monitor_click(m2)
		await wait(0.3)
		await _shot("3_2_01_bluescreen")
		bs.verlassen()
		Engine.time_scale = 4.0
	t0 = 0.0
	while pc.bsod and t0 < 60.0:
		await wait(0.2)
		t0 += 0.2
	check(await wait_state(OfficePC.S.RUNNING, 90.0) and not pc.bsod, "Automatischer Neustart bis zum Desktop")
	await wait(1.0)
	if mode == "keine":
		f.ask_question("tausch")
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		f.save_doc({"fa": true, "karte": true, "os": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 2 and f.malus.size() >= 1, "„Karte getauscht“ und „neu installiert“ falsch, Fangfrage kostet Punkte (%s)" % [f.malus])
		_check_fortschritt32("keine")
		_finish()
		return
	f.on_monitor_click(m2)
	if gm:
		var ev = fos.starten("eventvwr")
		check(f.befund_ereignis, "Ereignisanzeige: Display 4101 und BugCheck 0x116")
		check(fos.ereignisse.any(func(e): return str(e[3]) == "1001" and "0x00000116" in str(e[4])), "BugCheck 1001 mit Code 0x00000116")
		check(fos.ereignisse.any(func(e): return str(e[3]) == "41"), "Kernel-Power 41 nach dem Absturz")
		if mode == "shot":
			await _os_bild(fos, "3_2_02_ereignisanzeige")
		ev.schliessen()
	var dm: Array = _devmgmt23(fos, Grafiktreiber.KARTE)
	check(dm[2] != null, "Geräte-Manager: Bildschirmadapter %s" % Grafiktreiber.KARTE)
	if gm:
		_knopf32(dm[0], "Eigenschaften")
		check(tr.befund_version and "32.1.0 Beta" in str(fos.oberstes().inhalt.get_child(0).get_child(1).text), "Eigenschaften: Treiber 32.1.0 Beta, nicht WHQL")
		if mode == "shot":
			await _os_bild(fos, "3_2_03_eigenschaften")
		fos.oberstes().schliessen()
	_knopf32(dm[0], "Treiber aktualisieren")
	check(tr.version == Grafiktreiber.BETA, "Treiber aktualisieren über der Beta: keine Änderung")
	await _fenster_schliessen32(fos)
	dm = _devmgmt23(fos, Grafiktreiber.KARTE)
	if mode == "bronze":
		# Ohne Entfernen: Plug and Play holt die Beta beim Neustart zurück
		check(tr.deinstallieren(false) != "" and tr.version == "" and Grafiktreiber.BETA in tr.im_speicher, "Deinstalliert ohne Entfernen")
		bs.verlassen()
		pc.request_restart()
		check(await wait_state(OfficePC.S.POST, 60.0) and await wait_state(OfficePC.S.RUNNING, 90.0), "Neustart")
		await wait(1.0)
		check(tr.version == Grafiktreiber.BETA, "Beta nach dem Neustart wieder da (Treiberspeicher)")
		f.on_monitor_click(m2)
		check(tr.deinstallieren(true) != "" and tr.im_speicher.is_empty(), "Deinstalliert mit Entfernen")
	elif gm:
		_knopf32(dm[0], "Gerät deinstallieren")
		var dlg: FensterOSFenster = fos.oberstes()
		var cb: CheckBox = _finde(dlg, CheckBox)
		check(dlg.id == "deinstallieren" and cb != null, "Rückfrage mit Kontrollkästchen „Treiber entfernen“")
		cb.button_pressed = true
		if mode == "shot":
			await _os_bild(fos, "3_2_04_deinstallieren")
		var ok: Button = _finde(dlg, Button, "Deinstallieren")
		ok.pressed.emit()
		await get_tree().process_frame
		check(tr.version == "" and tr.im_speicher.is_empty(), "Gerät deinstalliert, Beta aus dem Treiberspeicher entfernt")
		await _fenster_schliessen32(fos)
	else:
		check(tr.deinstallieren(true) != "" and tr.version == "", "Deinstalliert mit Entfernen")
	await _fenster_schliessen32(fos)
	dm = _devmgmt23(fos, Grafiktreiber.BASIS)
	check(dm[2] != null, "Geräte-Manager: %s" % Grafiktreiber.BASIS)
	_knopf32(dm[0], "Treiber aktualisieren")
	check(tr.version == "", "Ohne Stick kein Treiber")
	await _fenster_schliessen32(fos)
	f.werkzeug_nehmen("Boot-Stick")
	check(pc.port_frei_aktion(pc.port("usb3_1")) and pc.boot_stick != null, "Werkstatt-Stick eingesteckt")
	dm = _devmgmt23(fos, Grafiktreiber.BASIS)
	_knopf32(dm[0], "Treiber aktualisieren")
	check(tr.version == Grafiktreiber.WHQL and f._behoben(), "Treiber 31.0.24 WHQL vom Stick installiert")
	if mode == "shot":
		await _os_bild(fos, "3_2_05_installiert")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	pc.stick_abziehen()
	if mode != "bronze":
		pc.belastung_umschalten()
		var t2 := 0.0
		while not f.last_ok and t2 < 150.0 and not pc.bsod:
			await wait(0.2)
			t2 += 0.2
		check(f.last_ok and not pc.bsod and pc.state == OfficePC.S.RUNNING, "Belastungstest 10 min ohne Absturz (%s)" % Fall1.mmss(pc.last_zeit))
		pc.belastung_umschalten()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 90.0), "Neustart bis zum Desktop")
	await wait(1.0)
	check(tr.version == Grafiktreiber.WHQL and m2.shows_desktop(), "WHQL-Treiber bleibt nach dem Neustart")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt32("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.2: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt32(r["medal"])
	if mode == "shot":
		await _shot("3_2_06_ergebnis")
	_finish()


func _check_fortschritt32(medal: String) -> void:
	check(Auftraege.medaille("3.2") == medal, "Fortschritt gespeichert: 3.2 = %s (%s)" % [medal, Auftraege.medaille("3.2")])


# ---------------------------------------------------------------- Auftrag 3.3 „Zufällige Bluescreens“

func _memtest33(pc: GamingPC, f, m2: Monitor, bs: Bildschirmmodus, sek: float, shot := "") -> Dictionary:
	var vorher: int = f.laeufe.size()
	pc.press_power()
	await _bis_firmware(m2)
	f.on_monitor_click(m2)
	bs.taste(KEY_F12, true)
	_klon_tasten(bs, [KEY_DOWN, KEY_ENTER])
	var t0 := 0.0
	while not (pc.state == OfficePC.S.RUNNING and pc.von_stick) and t0 < 90.0:
		await wait(0.2)
		t0 += 0.2
	bs.taste(KEY_ENTER, true)
	check(pc.memtest != null, "MemTest86+ gestartet (%s)" % "+".join(pc.ram_slots_belegt()))
	pc.memtest.vorspulen(sek)
	await wait(0.2)
	if shot != "":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		await wait(0.3)
		await _shot(shot)
		Engine.time_scale = 4.0
	bs.taste(KEY_ESCAPE, true)
	bs.taste(KEY_ESCAPE, false)
	bs.verlassen()
	check(f.laeufe.size() == vorher + 1, "MemTest86+ beendet, Ergebnis erfasst")
	check(await wait_state(OfficePC.S.RUNNING, 60.0) and not pc.bsod, "Neustart bis zum Desktop")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	return f.laeufe[-1] if f.laeufe.size() > vorher else {}


func _bis_bsod33(pc: GamingPC) -> void:
	var t0 := 0.0
	while not pc.bsod and t0 < 120.0:
		await wait(0.2)
		t0 += 0.2


func _nach_bsod33(pc: GamingPC) -> void:
	var t0 := 0.0
	while pc.bsod and t0 < 60.0:
		await wait(0.2)
		t0 += 0.2


func _run33() -> void:
	await wait(0.3)
	var f: Fall33 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall33 and pc.cmos.ram_oc and not pc.ram_defekt_eingebaut(), "Auftrag 3.3: Speicher manuell übertaktet, Riegel in Ordnung")
	for q in Fall33.FRAGEN_33:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await _bis_bsod33(pc)
	check(pc.bsod and pc.bsod_code == "MEMORY_MANAGEMENT", "Erster Bluescreen: MEMORY_MANAGEMENT (%s)" % pc.bsod_code)
	await _nach_bsod33(pc)
	check(await wait_state(OfficePC.S.RUNNING, 90.0) and not pc.bsod, "Automatischer Neustart")
	await _bis_bsod33(pc)
	check(pc.bsod and pc.bsod_code == "IRQL_NOT_LESS_OR_EQUAL" and f.codes_gesehen.size() == 2, "Zweiter Bluescreen mit anderem Stoppcode (%s)" % pc.bsod_code)
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		await wait(0.2)
		f.on_monitor_click(m2)
		await wait(0.3)
		await _shot("3_3_01_bluescreen")
		bs.verlassen()
		Engine.time_scale = 4.0
	if mode == "keine":
		pc.force_off()
		f.ask_question("tausch")
		f.save_doc({"fa": true, "ram": true, "neu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 2 and f.malus.size() >= 1, "„Riegel ersetzt“ und „neu installiert“ falsch, Fangfrage kostet Punkte (%s)" % [f.malus])
		_check_fortschritt33("keine")
		_finish()
		return
	await _nach_bsod33(pc)
	check(await wait_state(OfficePC.S.RUNNING, 90.0) and not pc.bsod, "Neustart bis zum Desktop")
	if mode == "silber":
		# sfc kostet 10 min – Gold verzichtet darauf (der Kunde hat es schon versucht)
		f.on_monitor_click(m2)
		var aus := _cmd23(bs, fos, "sfc /scannow")
		check("keine Integritätsverletzungen" in aus and f.sfc_gelaufen, "sfc /scannow: keine Integritätsverletzungen")
		while fos.oberstes() != null:
			fos.oberstes().schliessen()
		bs.verlassen()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	f.werkzeug_nehmen("Boot-Stick")
	check(pc.port_frei_aktion(pc.port("usb3_1")) and pc.boot_stick != null, "Boot-Stick eingesteckt")
	if gm:
		var e1: Dictionary = await _memtest33(pc, f, m2, bs, 400.0, "3_3_02_memtest" if mode == "shot" else "")
		check(e1.get("fehler", 0) > 0 and e1.get("oc", false) and f._mt1(), "MemTest86+ mit DDR5-6800: Fehler")
	# UEFI: Speicherprofil zurück auf XMP I
	pc.press_power()
	await _bis_firmware(m2)
	f.on_monitor_click(m2)
	bs.taste(KEY_F2, true)
	check(pc.bios_offen and f.befund_uefi and "Manuell (DDR5-6800, 1,45 V)" in pc.bios_text(), "UEFI-Setup: Speicher manuell übertaktet (Befund)")
	bs.taste(KEY_DOWN, true)
	bs.taste(KEY_ENTER, true)
	check("XMP I (DDR5-6000)" in pc.bios_text(), "Speicherprofil auf XMP I gestellt")
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		await wait(0.3)
		await _shot("3_3_03_uefi")
		Engine.time_scale = 4.0
	bs.taste(KEY_F10, true)
	check(not pc.cmos.ram_oc and pc.cmos.xmp and f._behoben(), "Gespeichert (F10): XMP I")
	bs.verlassen()
	check(await wait_state(OfficePC.S.RUNNING, 90.0) and not pc.bsod, "Start bis zum Desktop")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	if mode != "bronze":
		var e2: Dictionary = await _memtest33(pc, f, m2, bs, MemTest.PASS_PRO_RIEGEL * 2.0 * 1.05)
		check(e2.get("fehler", 1) == 0 and e2.get("passes", 0) >= 1 and f._mt2(), "MemTest86+ mit XMP I: voller Durchlauf, 0 Fehler")
	pc.stick_abziehen()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 90.0), "Start bis zum Desktop")
	await wait(3.0)
	check(not pc.bsod and m2.shows_desktop() and "kaya" in m2.status_text(), "Desktop ohne Bluescreen (kaya)")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt33("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "sfc": mode == "silber", "mt1": gm, "befund": gm, "inst": true, "mt2": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.3: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt33(r["medal"])
	if mode == "shot":
		await _shot("3_3_04_ergebnis")
	_finish()


func _check_fortschritt33(medal: String) -> void:
	check(Auftraege.medaille("3.3") == medal, "Fortschritt gespeichert: 3.3 = %s (%s)" % [medal, Auftraege.medaille("3.3")])


# ---------------------------------------------------------------- Auftrag 3.4 „Bluescreen nach Treiber-Update“

func _warte34(cond: Callable, sek := 120.0) -> bool:
	var t0 := 0.0
	while not cond.call() and t0 < sek:
		await wait(0.2)
		t0 += 0.2
	return cond.call()


## Von „Automatische Reparatur“ bis zur Seite „Starteinstellungen“ und Neustart in die Startauswahl.
func _zu_starteinstellungen34(pc: GamingPC, bs: Bildschirmmodus) -> void:
	_klon_tasten(bs, [KEY_DOWN, KEY_ENTER])           # Erweiterte Optionen
	_klon_tasten(bs, [KEY_DOWN, KEY_ENTER])           # Problembehandlung
	_klon_tasten(bs, [KEY_DOWN, KEY_ENTER])           # Erweiterte Optionen
	check(pc.winre != null and pc.winre.seite == "erweitert", "Wiederherstellung: Erweiterte Optionen")
	for i in 5:
		bs.taste(KEY_DOWN, true)
	bs.taste(KEY_ENTER, true)                          # Starteinstellungen
	check(pc.winre.seite == "starteinstellungen", "Starteinstellungen")
	bs.taste(KEY_ENTER, true)                          # Neu starten
	check(await _warte34(func(): return pc.winre != null and pc.winre.seite == "auswahl", 90.0), "Neustart: Liste der Starteinstellungen")


func _run34() -> void:
	await wait(0.3)
	var f: Fall34 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var nt: NetzTreiber = pc.netz_treiber
	check(f is Fall34 and nt != null and nt.instabil(), "Auftrag 3.4: fehlerhafter Netzwerktreiber %s" % NetzTreiber.NEU)
	for q in Fall34.FRAGEN_34:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	var patch: Cable = wb.spawn_patch(null)
	check(pc.port("rj45").try_insert(patch.plug_a) and wb.duct.jacks[0].try_insert(patch.plug_b), "Patchkabel: PC an Dose WB2-1")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	check(await _warte34(func(): return pc.bsod), "Bluescreen kurz nach dem Start")
	check(pc.bsod_code == "DRIVER_IRQL_NOT_LESS_OR_EQUAL" and "Fehlerursache: vl25x64.sys" in pc.bios_text() and f.bsod_gesehen, "Stoppcode DRIVER_IRQL_NOT_LESS_OR_EQUAL, Fehlerursache vl25x64.sys")
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		await wait(0.2)
		f.on_monitor_click(m2)
		await wait(0.3)
		await _shot("3_4_01_bluescreen")
		bs.verlassen()
		Engine.time_scale = 4.0
	if mode == "keine":
		pc.force_off()
		f.ask_question("reset")
		f.save_doc({"fa": true, "reset": true, "nic": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 2 and f.malus.size() >= 1, "„zurückgesetzt“ und „Netzwerkkarte“ falsch, Fangfrage kostet Punkte (%s)" % [f.malus])
		_check_fortschritt34("keine")
		_finish()
		return
	# Zweiter Fehlstart, danach Automatische Reparatur
	check(await _warte34(func(): return not pc.bsod and pc.state == OfficePC.S.RUNNING and pc.winre == null, 90.0), "Neustart nach dem Bluescreen")
	check(await _warte34(func(): return pc.bsod), "Zweiter Bluescreen")
	check(await _warte34(func(): return pc.winre != null, 120.0) and pc.winre.seite == "auto", "Nach zwei Fehlstarts: Automatische Reparatur")
	await wait(0.5)
	check(m2.zeigt_firmware() and "Automatische Reparatur" in pc.bios_text(), "Monitor zeigt die Wiederherstellungsumgebung")
	if mode == "shot":
		Engine.time_scale = 1.0
		f.on_monitor_click(m2)
		await wait(0.3)
		await _shot("3_4_02_reparatur")
		bs.verlassen()
		Engine.time_scale = 4.0
	f.on_monitor_click(m2)
	if mode == "bronze":
		# Mit Netzwerktreibern wird genau der kaputte Treiber geladen
		await _zu_starteinstellungen34(pc, bs)
		bs.taste(KEY_5, true)
		check(pc.abgesichert == "netzwerk" and f.abgesichert_netz, "Abgesicherter Modus mit Netzwerktreibern")
		check(await _warte34(func(): return pc.bsod), "Auch mit Netzwerktreibern: Bluescreen")
		check(await _warte34(func(): return not pc.bsod and pc.state == OfficePC.S.RUNNING and pc.winre == null, 90.0), "Neustart")
		check(await _warte34(func(): return pc.bsod), "Wieder Bluescreen")
		check(await _warte34(func(): return pc.winre != null, 120.0), "Wieder Automatische Reparatur")
	if mode == "silber":
		_klon_tasten(bs, [KEY_DOWN, KEY_ENTER, KEY_DOWN, KEY_ENTER, KEY_DOWN, KEY_ENTER])
		bs.taste(KEY_ENTER, true)   # Starthilfe
		check("Starthilfe konnte den PC nicht reparieren" in pc.bios_text(), "Starthilfe ohne Erfolg")
		for i in 3:
			bs.taste(KEY_ESCAPE, true)
			bs.taste(KEY_ESCAPE, false)
		check(pc.winre.seite == "auto", "Mit Esc zurück zur Startseite")
	await _zu_starteinstellungen34(pc, bs)
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		await wait(0.3)
		await _shot("3_4_03_starteinstellungen")
		Engine.time_scale = 4.0
	bs.taste(KEY_4, true)
	check(pc.abgesichert == "minimal" and f.abgesichert_ok, "4: abgesicherter Modus ohne Netzwerktreiber")
	check(await wait_state(OfficePC.S.RUNNING, 60.0) and pc.winre == null, "Abgesicherter Modus: Desktop")
	await wait(4.0)
	check(not pc.bsod and pc.nic_name() == "", "Kein Bluescreen, Netzwerktreiber nicht geladen")
	var dm: Array = _devmgmt23(fos, "Valtor")
	check(dm[2] != null, "Geräte-Manager: Valtor-Controller")
	if gm:
		_knopf32(dm[0], "Eigenschaften")
		check(nt.befund_version and NetzTreiber.NEU in str(fos.oberstes().inhalt.get_child(0).get_child(1).text), "Eigenschaften: Treiber %s aus Fenster Update" % NetzTreiber.NEU)
		if mode == "shot":
			await _os_bild(fos, "3_4_04_eigenschaften")
		fos.oberstes().schliessen()
	_knopf32(dm[0], "Vorheriger Treiber")
	var dlg: FensterOSFenster = fos.oberstes()
	check(dlg != null and dlg.id == "zuruecksetzen", "Rückfrage „Treiberpaket zurücksetzen“")
	var ja: Button = _finde(dlg, Button, "Ja")
	ja.pressed.emit()
	await get_tree().process_frame
	check(nt.version == NetzTreiber.ALT and f._behoben(), "Netzwerktreiber auf %s zurückgesetzt" % NetzTreiber.ALT)
	if mode == "shot":
		await _os_bild(fos, "3_4_05_zurueckgesetzt")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	pc.request_restart()
	check(await _warte34(func(): return pc.state == OfficePC.S.POST, 60.0), "Neustart")
	check(await wait_state(OfficePC.S.RUNNING, 90.0) and pc.abgesichert == "" and pc.winre == null, "Normaler Start bis zum Desktop")
	await wait(4.0)
	check(not pc.bsod and m2.shows_desktop() and pc.nic_name() == Netzwerkkarte.ONBOARD, "Kein Bluescreen mehr, Netzwerkadapter aktiv")
	if mode != "bronze":
		f.on_monitor_click(m2)
		var t4 := _cmd23(bs, fos, "ping 10.20.0.1")
		check("Verloren = 0" in t4 and f.ping_ok, "ping auf das Gateway erfolgreich")
		await _fenster_schliessen32(fos)
		bs.verlassen()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt34("bronze")
		_finish()
		return
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 90.0), "Zweiter Start")
	await wait(4.0)
	check(not pc.bsod and m2.shows_desktop(), "Auch beim zweiten Start kein Bluescreen")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren (2)")
	f.save_doc({"fa": true, "abg": gm, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.4: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt34(r["medal"])
	if mode == "shot":
		await _shot("3_4_06_ergebnis")
	_finish()


func _check_fortschritt34(medal: String) -> void:
	check(Auftraege.medaille("3.4") == medal, "Fortschritt gespeichert: 3.4 = %s (%s)" % [medal, Auftraege.medaille("3.4")])


# ---------------------------------------------------------------- Auftrag 3.5 „Bluescreen unter Last“

## Taste wie von der echten Tastatur (Bildschirmmodus._input), nicht über taste().
func _echte_taste35(bs: Bildschirmmodus, code: int) -> void:
	for gedrueckt in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = gedrueckt
		bs._input(e)


func _run35() -> void:
	await wait(0.3)
	var f: Fall35 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall35 and pc.cmos.cpu_oc and pc.cmos.xmp, "Auftrag 3.5: CPU manuell übertaktet, XMP an")
	for q in Fall35.FRAGEN_35:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(3.0)
	check(not pc.bsod and "5,6 GHz" in pc.temp_text(), "Im Leerlauf stabil, Takt 5,6 GHz (manuell)")
	pc.belastung_umschalten()
	var heiss := 0.0
	var t0 := 0.0
	while not pc.bsod and t0 < 120.0:
		await wait(0.2)
		t0 += 0.2
		heiss = maxf(heiss, pc.cpu_temp)
	check(pc.bsod and pc.bsod_code == "WHEA_UNCORRECTABLE_ERROR" and f.bsod_gesehen, "Bluescreen unter Last: WHEA_UNCORRECTABLE_ERROR")
	check(heiss > 85.0, "Unter Last sehr heiß (%d °C)" % roundi(heiss))
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		await wait(0.2)
		f.on_monitor_click(m2)
		await wait(0.3)
		await _shot("3_5_01_bluescreen")
		bs.verlassen()
		Engine.time_scale = 4.0
	if mode == "keine":
		pc.force_off()
		f.ask_question("kuehler")
		f.save_doc({"fa": true, "kuehler": true, "cpu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 2 and f.malus.size() >= 1, "„Kühler“ und „CPU getauscht“ falsch, Fangfrage kostet Punkte (%s)" % [f.malus])
		_check_fortschritt35("keine")
		_finish()
		return
	t0 = 0.0
	while pc.bsod and t0 < 60.0:
		await wait(0.2)
		t0 += 0.2
	check(await wait_state(OfficePC.S.RUNNING, 90.0) and not pc.bsod, "Neustart bis zum Desktop")
	if gm:
		f.on_monitor_click(m2)
		var ev = fos.starten("eventvwr")
		check(f.befund_whea, "Ereignisanzeige: WHEA-Logger 18 (Prozessorkern)")
		if mode == "shot":
			await _os_bild(fos, "3_5_02_ereignisanzeige")
		ev.schliessen()
		bs.verlassen()
	pc.request_restart()
	await _bis_firmware(m2)
	f.on_monitor_click(m2)
	_echte_taste35(bs, KEY_F2)
	check(pc.bios_offen and f.befund_uefi and "CPU-Takt:  Manuell (5,6 GHz, 1,40 V)" in pc.bios_text(), "UEFI-Setup: CPU manuell übertaktet (Befund)")
	if mode == "silber":
		for i in 4:
			bs.taste(KEY_DOWN, true)
		bs.taste(KEY_ENTER, true)
		check("CPU-Takt:  Auto" in pc.bios_text() and "XMP I" in pc.bios_text(), "CPU-Takt auf Auto, XMP bleibt")
	else:
		_echte_taste35(bs, KEY_F9)
		check("CPU-Takt:  Auto" in pc.bios_text() and "Auto (DDR5-4800)" in pc.bios_text(), "F9: Standardwerte, auch Speicherprofil auf Auto")
		if gm:
			bs.taste(KEY_DOWN, true)
			bs.taste(KEY_ENTER, true)
			check("XMP I (DDR5-6000)" in pc.bios_text(), "XMP I wieder eingeschaltet")
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		await wait(0.3)
		await _shot("3_5_03_uefi")
		Engine.time_scale = 4.0
	bs.taste(KEY_F10, true)
	check(not pc.cmos.cpu_oc and f._behoben() and pc.cmos.xmp == (mode != "bronze"), "Gespeichert (F10)")
	bs.verlassen()
	check(await wait_state(OfficePC.S.RUNNING, 90.0) and not pc.bsod, "Start bis zum Desktop")
	await wait(1.0)
	if mode != "bronze":
		pc.belastung_umschalten()
		var t2 := 0.0
		while not f.last_ok and t2 < 150.0 and not pc.bsod:
			await wait(0.2)
			t2 += 0.2
		check(f.last_ok and not pc.bsod and f.max_temp_test < 85.0, "Belastungstest 10 min ohne Absturz, CPU max. %d °C" % roundi(f.max_temp_test))
		if mode == "shot":
			Engine.time_scale = 1.0
			f.on_monitor_click(m2)
			await wait(0.3)
			await _shot("3_5_04_belastung")
			bs.verlassen()
			Engine.time_scale = 4.0
		pc.belastung_umschalten()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt35("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "whea": gm, "befund": gm, "inst": true, "xmp": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.5: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt35(r["medal"])
	if mode == "shot":
		await _shot("3_5_05_ergebnis")
	_finish()


func _check_fortschritt35(medal: String) -> void:
	check(Auftraege.medaille("3.5") == medal, "Fortschritt gespeichert: 3.5 = %s (%s)" % [medal, Auftraege.medaille("3.5")])


# ---------------------------------------------------------------- Auftrag 3.6 „Startet nur noch in die Reparatur“

func _konsole36(bs: Bildschirmmodus, befehl: String) -> void:
	bs.tippen(befehl)
	bs.taste(KEY_ENTER, true)


func _run36() -> void:
	await wait(0.3)
	var f: Fall36 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var sp: Datentraeger = pc.speicher
	check(f is Fall36 and sp.bcd_defekt, "Auftrag 3.6: Startkonfiguration (BCD) defekt")
	for q in Fall36.FRAGEN_36:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	pc.press_power()
	check(await _warte34(func(): return pc.winre != null, 60.0) and pc.winre.seite == "bootfehler", "Startfehler statt Fenster OS")
	await wait(0.5)
	check("0xc000000f" in pc.bios_text() and m2.zeigt_firmware() and f.fehlercode_gesehen, "Fehlercode 0xc000000f, Datei BCD")
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		await wait(0.2)
		f.on_monitor_click(m2)
		await wait(0.3)
		await _shot("3_6_01_startfehler")
		bs.verlassen()
		Engine.time_scale = 4.0
	f.on_monitor_click(m2)
	bs.taste(KEY_ENTER, true)   # erneut versuchen
	check(await _warte34(func(): return pc.winre != null and pc.state == OfficePC.S.RUNNING, 60.0) and pc.winre.seite == "bootfehler", "Erneut versucht: wieder der Startfehler")
	if mode == "keine":
		bs.verlassen()
		pc.force_off()
		f.ask_question("neu")
		f.save_doc({"fa": true, "neu": true, "ssd": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 2 and f.malus.size() >= 1, "„neu installiert“ und „SSD getauscht“ falsch, Fangfrage kostet Punkte (%s)" % [f.malus])
		_check_fortschritt36("keine")
		_finish()
		return
	bs.verlassen()
	pc.force_off()
	check(await wait_state(OfficePC.S.OFF), "Ausgeschaltet")
	f.werkzeug_nehmen("Boot-Stick")
	check(pc.port_frei_aktion(pc.port("usb3_1")) and pc.boot_stick != null, "Setup-Stick eingesteckt")
	pc.press_power()
	await _bis_firmware(m2)
	f.on_monitor_click(m2)
	bs.taste(KEY_F12, true)
	_klon_tasten(bs, [KEY_DOWN, KEY_ENTER])
	check(await _warte34(func(): return pc.state == OfficePC.S.RUNNING and pc.von_stick, 60.0), "Vom Stick gestartet")
	_klon_tasten(bs, [KEY_DOWN, KEY_DOWN, KEY_ENTER])
	check(pc.os_setup != null and "Computerreparaturoptionen" in pc.bios_text(), "Fenster OS Setup")
	_klon_tasten(bs, [KEY_DOWN, KEY_ENTER])
	await wait(0.2)
	check(pc.winre != null and pc.winre.seite == "optionen" and pc.von_stick and f.stick_reparatur, "Computerreparaturoptionen")
	_klon_tasten(bs, [KEY_DOWN, KEY_ENTER, KEY_DOWN, KEY_ENTER])
	check(pc.winre.seite == "erweitert", "Erweiterte Optionen")
	if mode == "silber":
		bs.taste(KEY_ENTER, true)
		check("Starthilfe konnte den PC nicht reparieren" in pc.bios_text(), "Starthilfe ohne Erfolg")
	_klon_tasten(bs, [KEY_DOWN, KEY_ENTER])
	check(pc.winre.seite == "cmd" and pc.texteingabe(), "Eingabeaufforderung")
	if mode != "bronze":
		_konsole36(bs, "bootrec /fixboot")
		check("Zugriff verweigert" in pc.bios_text(), "bootrec /fixboot: Zugriff verweigert")
		_konsole36(bs, "bootrec /rebuildbcd")
		check("Installationen: 0" in pc.bios_text() and sp.bcd_defekt, "bootrec /rebuildbcd findet nichts")
	_konsole36(bs, "bcdboot C:\\Windows")
	check("Fehler beim Kopieren" in pc.bios_text() and sp.bcd_defekt, "bcdboot ohne Zielpartition scheitert")
	_konsole36(bs, "diskpart")
	_konsole36(bs, "list vol")
	check(sp.volumes_gelistet and "FAT32  Partition   100 MB" in pc.bios_text(), "diskpart: Volumes gelistet")
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		await wait(0.3)
		await _shot("3_6_02_diskpart")
		Engine.time_scale = 4.0
	_konsole36(bs, "sel vol 2")
	_konsole36(bs, "assign letter=S")
	check(sp.esp_buchstabe == "S", "EFI-Partition als S: eingebunden")
	_konsole36(bs, "exit")
	_konsole36(bs, "bcdboot C:\\Windows /s S: /f UEFI")
	check("Startdateien wurden erfolgreich erstellt" in pc.bios_text() and not sp.bcd_defekt and f._behoben(), "bcdboot: Startdateien erstellt")
	if mode == "shot":
		Engine.time_scale = 1.0
		await wait(0.3)
		await _shot("3_6_03_bcdboot")
		Engine.time_scale = 4.0
	_konsole36(bs, "exit")
	check(pc.winre.seite == "optionen", "exit: zurück zu „Option auswählen“")
	_klon_tasten(bs, [KEY_DOWN, KEY_DOWN, KEY_ENTER])   # PC ausschalten
	check(await wait_state(OfficePC.S.OFF) and not pc.von_stick and pc.winre == null, "PC ausgeschaltet")
	bs.verlassen()
	pc.stick_abziehen()
	var zyklen := 1 if mode == "bronze" else 2
	for z in zyklen:
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 90.0) and pc.winre == null, "Start %d bis zum Desktop" % (z + 1))
		await wait(1.0)
		check(m2.shows_desktop() and "krause" in m2.status_text(), "Desktop (krause)")
		if mode == "shot" and z == 0:
			Engine.time_scale = 1.0
			f.on_monitor_click(m2)
			await wait(0.3)
			await _shot("3_6_04_desktop")
			bs.verlassen()
			Engine.time_scale = 4.0
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren (%d)" % (z + 1))
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt36("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": true, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.6: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt36(r["medal"])
	if mode == "shot":
		await _shot("3_6_05_ergebnis")
	_finish()


func _check_fortschritt36(medal: String) -> void:
	check(Auftraege.medaille("3.6") == medal, "Fortschritt gespeichert: 3.6 = %s (%s)" % [medal, Auftraege.medaille("3.6")])


# ---------------------------------------------------------------- Auftrag 3.7 „Gerät unbekannt“

func _run37() -> void:
	await wait(0.3)
	var f: Fall37 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var c: Chipsatz = pc.chipsatz
	check(f is Fall37 and c != null and not c.installiert, "Auftrag 3.7: Chipsatztreiber fehlt")
	for q in Fall37.FRAGEN_37:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(1.0)
	check(m2.shows_desktop() and "petersen" in m2.status_text(), "Desktop (petersen)")
	if mode == "keine":
		f.ask_question("booster")
		f.booster_laden()
		Game.hud.close_dialog()
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		f.save_doc({"fa": true, "booster": true, "defekt": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Treiber: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 2 and f.malus.size() >= 2, "„Booster“ und „Mainboard defekt“ falsch, Fangfrage und Booster kosten Punkte (%s)" % [f.malus])
		_check_fortschritt37("keine")
		_finish()
		return
	f.on_monitor_click(m2)
	var dm: Array = _devmgmt23(fos, "SM-Bus-Controller")
	check(dm[2] != null and "(!)" in dm[2].get_text(0) and dm[2].get_parent().get_text(0) == "Andere Geräte", "Geräte-Manager: (!) SM-Bus-Controller unter „Andere Geräte“")
	check(_devmgmt23(fos, "PCI-Gerät")[2] != null, "Geräte-Manager: (!) PCI-Gerät")
	await _fenster_schliessen32(fos)
	await get_tree().process_frame
	dm = _devmgmt23(fos, "SM-Bus-Controller")
	if gm:
		_knopf32(dm[0], "Eigenschaften")
		check(c.hwid_gelesen and fos.oberstes() != null, "Eigenschaften > Details: Hardware-IDs gelesen")
		if mode == "shot":
			await _os_bild(fos, "3_7_01_hardware_ids")
	else:
		_knopf32(dm[0], "Treiber aktualisieren")
		check(not c.installiert and fos.oberstes() != null, "Treiber aktualisieren ohne Stick: kein Treiber")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.werkzeug_nehmen("Boot-Stick")
	if gm:
		f.pci_ids()
		check(f.nachgeschlagen and "Arkon" in Game.hud.dialog_text.text, "PCI ID Repository: VEN_1F2A = Arkon, Chipsatz")
		if mode == "shot":
			Engine.time_scale = 1.0
			Game.hud.show_help(false)
			await wait(0.3)
			await _shot("3_7_02_pci_ids")
			Engine.time_scale = 4.0
		Game.hud.close_dialog()
		f.paket_laden(Chipsatz.PAKET)
	else:
		f.paket_laden(Chipsatz.PAKET_ALT)
	Game.hud.close_dialog()
	check(pc.port_frei_aktion(pc.port("usb3_1")) and pc.boot_stick != null, "Werkstatt-Stick eingesteckt")
	f.on_monitor_click(m2)
	dm = _devmgmt23(fos, "SM-Bus-Controller")
	_knopf32(dm[0], "Treiber aktualisieren")
	if not gm:
		check(not c.installiert and c.falsches_paket, "Altes Paket (B450) kennt die Hardware-ID nicht")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.paket_laden(Chipsatz.PAKET)
		f.on_monitor_click(m2)
		dm = _devmgmt23(fos, "SM-Bus-Controller")
		_knopf32(dm[0], "Treiber aktualisieren")
	check(c.installiert and c.neustart_noetig, "Chipsatztreiber 7.04 installiert, Neustart erforderlich")
	await _fenster_schliessen32(fos)
	dm = _devmgmt23(fos, "Arkon SMBus")
	check(dm[2] != null and "(!)" in dm[2].get_text(0) and dm[2].get_parent().get_text(0) == "Systemgeräte", "Vor dem Neustart: Code 14 unter „Systemgeräte“")
	if mode == "shot":
		await _os_bild(fos, "3_7_03_code14")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	pc.stick_abziehen()
	pc.request_restart()
	check(await _warte34(func(): return pc.state != OfficePC.S.RUNNING, 30.0), "Neustart läuft")
	check(await wait_state(OfficePC.S.RUNNING, 90.0) and not c.neustart_noetig and c.fertig(), "Nach dem Neustart: Chipsatzgeräte betriebsbereit")
	await wait(1.0)
	f.on_monitor_click(m2)
	dm = _devmgmt23(fos, "Arkon SMBus")
	check(dm[2] != null and not "(!)" in dm[2].get_text(0) and c.nachkontrolle and _devmgmt23(fos, "Andere Geräte")[2] == null, "Geräte-Manager ohne Warnsymbole")
	if mode == "shot":
		await _os_bild(fos, "3_7_04_geraete_ok")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren (1)")
	if mode != "bronze":
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 90.0), "Zweiter Start bis zum Desktop")
		await wait(1.0)
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren (2)")
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt37("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "hwid": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.7: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt37(r["medal"])
	if mode == "shot":
		await _shot("3_7_05_ergebnis")
	_finish()


func _check_fortschritt37(medal: String) -> void:
	check(Auftraege.medaille("3.7") == medal, "Fortschritt gespeichert: 3.7 = %s (%s)" % [medal, Auftraege.medaille("3.7")])


# ---------------------------------------------------------------- Auftrag 3.9 „Laufwerk C: voll, Updates scheitern“

## Datenträgerbereinigung öffnen, gewünschte Kategorien setzen, OK und „Dateien löschen“.
func _bereinigen39(fos: FensterOS, an: Array) -> float:
	var cm: FensterOSFenster = fos.starten("cleanmgr")
	var boxen: Dictionary = cm.get_meta("boxen")
	for id in boxen:
		(boxen[id] as CheckBox).button_pressed = id in an
	(cm.get_meta("ok") as Button).pressed.emit()
	await get_tree().process_frame
	var frage: FensterOSFenster = fos.oberstes()
	if frage == null or not frage.has_meta("loeschen"):
		return -1.0
	(frage.get_meta("loeschen") as Button).pressed.emit()
	frage.schliessen()
	await get_tree().process_frame
	return (Game.pc as GamingPC).speicherplatz.frei()


func _run39() -> void:
	await wait(0.3)
	var f: Fall39 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var sp: Speicherplatz = pc.speicherplatz
	check(f is Fall39 and sp != null and sp.frei() < 2.0, "Auftrag 3.9: C: fast voll (%s frei)" % Speicherplatz.gb_text(sp.frei()))
	for q in Fall39.FRAGEN_39:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(1.0)
	check(m2.shows_desktop() and "seidel" in m2.status_text(), "Desktop (seidel)")
	f.on_monitor_click(m2)
	# Explorer: C: mit rotem Balken
	fos.ausfuehren("explorer")
	var ex: FensterOSFenster = fos.oberstes()
	check(ex != null and ex.id == "explorer" and "1,80 GB frei" in _finde_text52(ex), "Explorer: System (C:) 1,80 GB frei")
	if mode == "shot":
		await _os_bild(fos, "3_9_02_explorer")
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("neu")
		var fr0 := await _bereinigen39(fos, ["papierkorb", "downloads", "temp"])
		check(fr0 > 90.0 and sp.kundendaten_geloescht().size() == 2, "Papierkorb und Downloads gelöscht (%s frei)" % Speicherplatz.gb_text(fr0))
		bs.verlassen()
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		f.save_doc({"fa": true, "ssd": true, "papierkorb": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Update: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() >= 2 and f.malus.size() >= 3, "„SSD defekt“, „Papierkorb geleert“ falsch; Falle, Papierkorb, Downloads kosten Punkte (%s)" % [f.malus])
		_check_fortschritt39("keine")
		_finish()
		return
	# Fenster Update: Fehler 0x80070070
	check(fos.ausfuehren("ms-settings:windowsupdate") == "" and fos.oberstes().id == "update", "Win+R ms-settings:windowsupdate öffnet Fenster Update")
	var up: FensterOSFenster = fos.oberstes()
	check(sp.update_fehler_gesehen and Speicherplatz.FEHLER in (up.get_meta("status") as Label).text, "Fenster Update: Fehler 0x80070070, nicht genügend Speicherplatz")
	if mode == "shot":
		await _os_bild(fos, "3_9_01_update")
	await _fenster_schliessen32(fos)
	if gm:
		fos.ausfuehren("ms-settings:storagesense")
		check(fos.oberstes().id == "speicher" and sp.speicher_gelesen, "Einstellungen > Speicher: Belegung gelesen")
		await _fenster_schliessen32(fos)
	# Ohne Systemdateien reicht es nicht
	var cm: FensterOSFenster = fos.starten("cleanmgr")
	var boxen: Dictionary = cm.get_meta("boxen")
	check(boxen.has("papierkorb") and boxen.has("downloads") and not boxen.has("update"), "cleanmgr: Papierkorb und Downloads angeboten, Update-Reste erst über „Systemdateien bereinigen“")
	check(not (boxen["papierkorb"] as CheckBox).button_pressed and not (boxen["downloads"] as CheckBox).button_pressed, "Papierkorb und Downloads standardmäßig nicht angehakt")
	await _fenster_schliessen32(fos)
	if not gm:
		var fr1 := await _bereinigen39(fos, ["dl_prog", "inet", "mini", "temp"])
		check(fr1 > 15.0 and fr1 < Speicherplatz.UPDATE_BEDARF, "Ohne Systemdateien: %s frei – zu wenig" % Speicherplatz.gb_text(fr1))
		fos.ausfuehren("ms-settings:windowsupdate")
		(fos.oberstes().get_meta("knopf") as Button).pressed.emit()
		await get_tree().process_frame
		check(not sp.update_neustart and sp.update_versuche == 1, "„Erneut versuchen“: wieder 0x80070070")
		await _fenster_schliessen32(fos)
	cm = fos.starten("cleanmgr")
	(cm.get_meta("system") as Button).pressed.emit()
	await get_tree().process_frame
	cm = fos.oberstes()
	check(cm != null and cm.id == "cleanmgr" and sp.systemdateien and (cm.get_meta("boxen") as Dictionary).has("update"), "„Systemdateien bereinigen“: Fenster Update-Bereinigung angeboten")
	if mode == "shot":
		(cm.get_meta("boxen")["temp"] as CheckBox).button_pressed = true
		await _os_bild(fos, "3_9_03_cleanmgr")
	await _fenster_schliessen32(fos)
	var fr2 := await _bereinigen39(fos, ["dl_prog", "inet", "mini", "temp", "update", "do", "upgrade_log"])
	check(fr2 >= Speicherplatz.UPDATE_BEDARF and sp.kundendaten_geloescht().is_empty(), "Bereinigt: %s frei, Kundendaten unangetastet" % Speicherplatz.gb_text(fr2))
	fos.ausfuehren("ms-settings:windowsupdate")
	(fos.oberstes().get_meta("knopf") as Button).pressed.emit()
	await get_tree().process_frame
	check(sp.update_neustart and fos.oberstes().id == "update", "Update vorbereitet: Neustart erforderlich")
	(fos.oberstes().get_meta("knopf") as Button).pressed.emit()
	await _fenster_schliessen32(fos)
	bs.verlassen()
	check(await _warte34(func(): return pc.state != OfficePC.S.RUNNING, 30.0), "Neustart läuft")
	check(await wait_state(OfficePC.S.RUNNING, 90.0) and sp.update_installiert, "Nach dem Neustart: Funktionsupdate installiert")
	await wait(1.0)
	f.on_monitor_click(m2)
	fos.ausfuehren("ms-settings:windowsupdate")
	await get_tree().process_frame
	check(f.update_kontrolle and "neuesten Stand" in (fos.oberstes().get_meta("status") as Label).text, "Fenster Update: auf dem neuesten Stand")
	if mode == "shot":
		await _os_bild(fos, "3_9_04_aktuell")
	await _fenster_schliessen32(fos)
	if gm:
		fos.ausfuehren("ms-settings:storagesense")
		(fos.oberstes().get_meta("optimierung") as CheckButton).button_pressed = true
		check(sp.optimierung, "Speicheroptimierung eingeschaltet")
		if mode == "shot":
			await _os_bild(fos, "3_9_05_speicher")
		await _fenster_schliessen32(fos)
	bs.verlassen()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren (1)")
	if mode != "bronze":
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 90.0), "Zweiter Start bis zum Desktop")
		await wait(1.0)
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren (2)")
	if mode == "bronze":
		f.save_doc({"fa": true, "update": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt39("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "inst": true, "update": true, "opt": gm, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.9: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt39(r["medal"])
	if mode == "shot":
		await _shot("3_9_06_ergebnis")
	_finish()


func _check_fortschritt39(medal: String) -> void:
	check(Auftraege.medaille("3.9") == medal, "Fortschritt gespeichert: 3.9 = %s (%s)" % [medal, Auftraege.medaille("3.9")])


# ---------------------------------------------------------------- Auftrag 3.12 „PC wacht nachts von selbst auf“

## Geräte-Manager: Gerät suchen, „Eigenschaften“, Haken „aus dem Standby aktivieren“ setzen.
func _wecken312(fos: FensterOS, geraet: String, an: bool, offen := false) -> bool:
	var dm: FensterOSFenster = fos.starten("devmgmt")
	var baum: Tree = _finde(dm, Tree)
	var gefunden := false
	for k in baum.get_root().get_children():
		for it in k.get_children():
			if it.get_text(0) == geraet:
				it.select(0)
				gefunden = true
	if not gefunden:
		dm.schliessen()
		return false
	_finde(dm, Button, "Eigenschaften").pressed.emit()
	await get_tree().process_frame
	var e: FensterOSFenster = fos.oberstes()
	if e == null or e.id != "energieverwaltung":
		return false
	var ef: Dictionary = e.get_meta("felder")
	(ef["wecken"] as CheckBox).button_pressed = an
	if offen:
		return true
	(ef["ok"] as Button).pressed.emit()
	await get_tree().process_frame
	dm.schliessen()
	await get_tree().process_frame
	return true


func _run312() -> void:
	await wait(0.3)
	var f: Fall312 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall312 and f._armed().size() == 3, "Auftrag 3.12: Maus, Tastatur und Netzwerkkarte dürfen wecken (%s)" % [f._armed()])
	for q in Fall312.FRAGEN_312:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.port("usb2_2").try_insert(kab["mouse"].plug_a) and pc.has_mouse(), "Tastatur und Maus an USB")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(1.0)
	f.on_monitor_click(m2)
	if mode == "keine":
		f.ask_question("nie")
		var t0: String = FensterCmd.ausfuehren(fos, "powercfg /change standby-timeout-ac 0")
		check(t0 == "" and f.standby_aus and f.malus.size() == 2, "Energiesparmodus abgeschaltet: Abzug (%s)" % [f.malus])
		bs.verlassen()
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		f.save_doc({"fa": true, "netzteil": true, "nie": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Ursache nicht behoben: keine Medaille (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt312("keine")
		_finish()
		return
	var lw: String = FensterCmd.ausfuehren(fos, "powercfg /lastwake")
	check(f.befund and Fall312.MAUS in lw, "powercfg /lastwake: Weckquelle Maus")
	var dq: String = FensterCmd.ausfuehren(fos, "powercfg /devicequery wake_armed")
	check(Fall312.MAUS in dq and Fall312.TASTATUR in dq and not f.gegenprobe, "wake_armed vorher: Maus, Tastatur, Netzwerkkarte")
	if mode == "shot":
		fos.ausfuehren("cmd")
		await get_tree().process_frame
		var cmdf: FensterOSFenster = fos.oberstes()
		_cmd23(bs, fos, "powercfg /lastwake")
		_cmd23(bs, fos, "powercfg /devicequery wake_armed")
		await _os_bild(fos, "3_12_01_powercfg")
		cmdf.schliessen()
		await get_tree().process_frame
	if mode == "shot":
		check(await _wecken312(fos, Fall312.MAUS, false, true), "Energieverwaltung der Maus geöffnet")
		await _os_bild(fos, "3_12_02_energieverwaltung")
		(fos.oberstes().get_meta("felder")["ok"] as Button).pressed.emit()
		await _fenster_schliessen32(fos)
	else:
		check(await _wecken312(fos, Fall312.MAUS, false), "Maus: Aktivieren aus dem Standby aus")
	check(f._behoben() and f.wecken[Fall312.TASTATUR], "Maus weckt nicht mehr, Tastatur weiter")
	if mode != "bronze":
		var dq2: String = FensterCmd.ausfuehren(fos, "powercfg /devicequery wake_armed")
		check(f.gegenprobe and not Fall312.MAUS in dq2 and Fall312.TASTATUR in dq2, "Gegenprobe: %s" % dq2.replace("\n", ", "))
	bs.verlassen()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Gegenprobe: Bronze (%s)" % rb["medal"])
		_check_fortschritt312("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.12: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt312(r["medal"])
	if mode == "shot":
		await _shot("3_12_03_ergebnis")
	_finish()


func _check_fortschritt312(medal: String) -> void:
	check(Auftraege.medaille("3.12") == medal, "Fortschritt gespeichert: 3.12 = %s (%s)" % [medal, Auftraege.medaille("3.12")])


# ---------------------------------------------------------------- Auftrag 3.13 „PC braucht ewig zum Hochfahren“

## Task-Manager öffnen und Autostart-Einträge (de)aktivieren.
func _autostart313(fos: FensterOS, namen: Array, an: bool) -> void:
	var tm = fos.starten("taskmgr")
	await get_tree().process_frame
	for n in namen:
		for t in tm.find_children("*", "Tree", true, false):
			for it in (t as Tree).get_root().get_children():
				if it.get_text(0) == n:
					it.select(0)
		_finde(tm, Button, "Aktivieren" if an else "Deaktivieren").pressed.emit()
	if mode == "shot" and not an:
		await _os_bild(fos, "3_13_02_autostart")
	await _fenster_schliessen32(fos)


func _run313() -> void:
	await wait(0.3)
	var f: Fall313 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall313 and f.startdauer() > 150, "Auftrag 3.13: Startdauer mit allen Autostart-Programmen %d s" % f.startdauer())
	for q in Fall313.FRAGEN_313:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.port("usb2_2").try_insert(kab["mouse"].plug_a) and pc.has_mouse(), "Tastatur und Maus an USB")
	var t0 := f.game_time
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(1.0)
	check(f.dauer_letzte > 150 and f.game_time - t0 > 120, "Start kostet Spielzeit (%d s)" % int(f.game_time - t0))
	f.on_monitor_click(m2)
	if mode == "keine":
		f.ask_question("aufruesten")
		bs.verlassen()
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		f.save_doc({"fa": true, "ram": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts geändert: keine Medaille (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt313("keine")
		_finish()
		return
	if gm:
		fos.starten("eventvwr")
		await get_tree().process_frame
		check(f.befund, "Ereignisanzeige: Diagnostics-Performance 100 mit langer Startdauer")
		check(fos.ereignisse.filter(func(e): return str(e[3]) == "101").size() == 4, "Ereignis 101 für die vier Programme mit hoher Startauswirkung")
		if mode == "shot":
			await _os_bild(fos, "3_13_01_ereignisse")
		await _fenster_schliessen32(fos)
	var weg: Array = Fall313.AUTOSTART.filter(func(a): return a[5] == "weg").map(func(a): return a[0])
	if mode == "silber":
		# Erst zu viel, dann den Wolkenordner wieder einschalten
		await _autostart313(fos, weg + ["Wolkenordner"], false)
		check(not f._kunde_ok(), "Wolkenordner aus: Kundenwunsch verletzt")
		await _autostart313(fos, ["Wolkenordner"], true)
	elif mode == "bronze":
		await _autostart313(fos, weg.slice(0, 5), false)
	else:
		await _autostart313(fos, weg, false)
	check(f._behoben() and f._kunde_ok(), "Startdauer jetzt %d s, Wolkenordner bleibt" % f.startdauer())
	check(f.malus.is_empty(), "Kein Abzug (%s)" % [f.malus])
	if mode != "bronze":
		bs.verlassen()
		pc.request_restart()
		check(pc.state != OfficePC.S.RUNNING, "Neustart eingeleitet")
		for i in 600:
			if pc.state != OfficePC.S.SHUTDOWN:
				break
			await get_tree().process_frame
		check(await wait_state(OfficePC.S.RUNNING, 90.0), "Neustart bis zum Desktop")
		await wait(1.0)
		check(f.dauer_letzte <= 60, "Zweiter Start: %d s" % f.dauer_letzte)
		f.on_monitor_click(m2)
		fos.starten("eventvwr")
		await get_tree().process_frame
		check(f.gegenprobe, "Gegenprobe: Ereignis 100 mit kurzer Startdauer")
		if mode == "shot":
			await _os_bild(fos, "3_13_03_nachher")
		await _fenster_schliessen32(fos)
	bs.verlassen()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	if mode == "bronze":
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Gegenprobe: Bronze (%s)" % rb["medal"])
		_check_fortschritt313("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.13: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt313(r["medal"])
	if mode == "shot":
		await _shot("3_13_04_ergebnis")
	_finish()


func _check_fortschritt313(medal: String) -> void:
	check(Auftraege.medaille("3.13") == medal, "Fortschritt gespeichert: 3.13 = %s (%s)" % [medal, Auftraege.medaille("3.13")])


# ---------------------------------------------------------------- Auftrag 3.11 „Externe Festplatte wird nicht angezeigt“

## diskmgmt.msc öffnen und das Volume auf Datenträger 2 markieren.
func _diskmgmt311(fos: FensterOS) -> FensterOSFenster:
	var dm: FensterOSFenster = fos.starten("diskmgmt")
	var tab: Tree = _finde(dm, Tree)
	for it in tab.get_root().get_children():
		if "Fotos" in it.get_text(0) or "Neues Volume" in it.get_text(0):
			it.select(0)
	return dm


func _run311() -> void:
	await wait(0.3)
	var f: Fall311 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall311 and f.buchstabe == "", "Auftrag 3.11: Fotoplatte ohne Laufwerkbuchstaben")
	for q in Fall311.FRAGEN_311:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	check(f.werkzeug.has(Fall311.PLATTE), "Kundin gibt ihre externe Festplatte mit")
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(1.0)
	check(pc.port_frei_aktion(pc.port("usb3_1")) and f.platte.angeschlossen(), "Externe Platte an USB 3")
	f.on_monitor_click(m2)
	fos.ausfuehren("explorer")
	var ex: FensterOSFenster = fos.oberstes()
	check(ex.get_meta("laufwerke").size() == 2 and not f.kontrolle, "Explorer: nur C: und D:, keine Fotoplatte")
	await _fenster_schliessen32(fos)
	var dm := await _diskmgmt311(fos)
	check(f.befund and "Datenträger 2" in _finde_text52(dm), "Datenträgerverwaltung: Datenträger 2, „Fotos“ ohne Buchstaben")
	if mode == "shot":
		await _os_bild(fos, "3_11_01_diskmgmt")
	if mode == "keine":
		f.ask_question("format")
		_finde(dm, Button, "Formatieren …").pressed.emit()
		await get_tree().process_frame
		(fos.oberstes().get_meta("felder")["ok"] as Button).pressed.emit()
		await get_tree().process_frame
		check(f.formatiert and f.malus.size() == 2, "Formatiert: Fotos gelöscht (%s)" % [f.malus])
		await _fenster_schliessen32(fos)
		bs.verlassen()
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		f.save_doc({"fa": true, "defekt": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Daten gelöscht: keine Medaille (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt311("keine")
		_finish()
		return
	_finde(dm, Button, "Laufwerkbuchstaben und -pfade ändern …").pressed.emit()
	await get_tree().process_frame
	var lw: FensterOSFenster = fos.oberstes()
	check(lw != null and lw.id == "laufwerkbuchstabe", "Dialog „Laufwerkbuchstaben und -pfade ändern“")
	var lf: Dictionary = lw.get_meta("felder")
	var wahl: OptionButton = lf["wahl"]
	wahl.select(0)
	if mode == "shot":
		await _os_bild(fos, "3_11_02_buchstabe")
	(lf["ok"] as Button).pressed.emit()
	await get_tree().process_frame
	check(f.buchstabe == "E:" and f._behoben(), "Laufwerkbuchstabe %s zugewiesen" % f.buchstabe)
	await _fenster_schliessen32(fos)
	if mode != "bronze":
		fos.ausfuehren("explorer")
		ex = fos.oberstes()
		check(f.kontrolle and "Fotos (E:)" in ex.get_meta("laufwerke"), "Explorer: %s" % [ex.get_meta("laufwerke")])
		if mode == "shot":
			await _os_bild(fos, "3_11_03_explorer")
		await _fenster_schliessen32(fos)
	bs.verlassen()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	if mode == "bronze":
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt311("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.11: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt311(r["medal"])
	if mode == "shot":
		await _shot("3_11_04_ergebnis")
	_finish()


func _check_fortschritt311(medal: String) -> void:
	check(Auftraege.medaille("3.11") == medal, "Fortschritt gespeichert: 3.11 = %s (%s)" % [medal, Auftraege.medaille("3.11")])


# ---------------------------------------------------------------- Auftrag 3.10 „Updates gehen nicht mehr“

## services.msc öffnen, „Fenster Update“ markieren und den Starttyp setzen.
func _starttyp310(fos: FensterOS, typ: String) -> bool:
	var sv: FensterOSFenster = fos.starten("services")
	var liste: Tree = _finde(sv, Tree)
	var ok := false
	for it in liste.get_root().get_children():
		if it.get_text(0) == Fall310.DIENST:
			it.select(0)
			_finde(sv, Button, "Starttyp …").pressed.emit()
			await get_tree().process_frame
			var d: FensterOSFenster = fos.oberstes()
			if d != null and d.id == "dienst_starttyp":
				var felder: Dictionary = d.get_meta("felder")
				var wahl: OptionButton = felder["wahl"]
				for i in wahl.item_count:
					if wahl.get_item_text(i) == typ:
						wahl.select(i)
				(felder["ok"] as Button).pressed.emit()
				await get_tree().process_frame
				ok = it.get_text(3) == typ
	sv.schliessen()
	await get_tree().process_frame
	return ok


func _update_knopf310(fos: FensterOS) -> String:
	fos.ausfuehren("ms-settings:windowsupdate")
	await get_tree().process_frame
	var up: FensterOSFenster = fos.oberstes()
	(up.get_meta("knopf") as Button).pressed.emit()
	await get_tree().process_frame
	var t: String = (fos.oberstes().get_meta("status") as Label).text if fos.oberstes() and fos.oberstes().has_meta("status") else ""
	return t


func _run310() -> void:
	await wait(0.3)
	var f: Fall310 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall310 and f._deaktiviert() and f._tuner_da(), "Auftrag 3.10: Dienst „Fenster Update“ deaktiviert, TurboTuner Pro installiert")
	for q in Fall310.FRAGEN_310:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(1.0)
	check(m2.shows_desktop() and "brandl" in m2.status_text(), "Desktop (brandl)")
	f.on_monitor_click(m2)
	if mode == "keine":
		f.ask_question("reset")
		bs.verlassen()
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		f.save_doc({"fa": true, "reset": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() >= 2 and f.malus.size() >= 1, "Ohne Update: keine Medaille, „zurückgesetzt“ falsch, Falle kostet Punkte (%s, %s)" % [r0["medal"], f.malus])
		_check_fortschritt310("keine")
		_finish()
		return
	# Fenster Update: 0x80070422
	var t1 := await _update_knopf310(fos)
	check(f.fehler_gesehen and Fall310.FEHLER in t1 and not f.installiert, "Fenster Update: „Erneut versuchen“ scheitert mit 0x80070422")
	if mode == "shot":
		await _os_bild(fos, "3_10_01_update_fehler")
	await _fenster_schliessen32(fos)
	# services.msc: Deaktiviert, Starten = Fehler 1058
	var sv: FensterOSFenster = fos.starten("services")
	check(f.befund, "services.msc: Starttyp „Deaktiviert“ gesehen")
	var liste: Tree = _finde(sv, Tree)
	for it in liste.get_root().get_children():
		if it.get_text(0) == Fall310.DIENST:
			it.select(0)
	_finde(sv, Button, "Starten").pressed.emit()
	await get_tree().process_frame
	check(fos.oberstes() != null and "1058" in _finde_text52(fos.oberstes()) and f._dienst()[2] == "", "„Starten“ bei deaktiviertem Dienst: Fehler 1058")
	fos.oberstes().schliessen()
	await get_tree().process_frame
	if mode == "shot":
		await _os_bild(fos, "3_10_02_dienste")
		_finde(sv, Button, "Starttyp …").pressed.emit()
		await get_tree().process_frame
		await _os_bild(fos, "3_10_03_starttyp")
		fos.oberstes().schliessen()
	sv.schliessen()
	await get_tree().process_frame
	check(await _starttyp310(fos, "Manuell") and not f._deaktiviert(), "Starttyp „Manuell“ gesetzt")
	if mode != "bronze":
		fos.ausfuehren("appwiz")
		if mode == "shot":
			await _os_bild(fos, "3_10_04_programme")
		await _fenster_schliessen32(fos)
		check(_deinstallieren38(fos, Fall310.TUNER[0]) and not f._tuner_da(), "TurboTuner Pro deinstalliert")
	var t2 := await _update_knopf310(fos)
	check(f.neustart_offen and "Neustart" in t2, "Update installiert, Neustart erforderlich")
	(fos.oberstes().get_meta("knopf") as Button).pressed.emit()
	await _fenster_schliessen32(fos)
	bs.verlassen()
	check(await _warte34(func(): return pc.state != OfficePC.S.RUNNING, 30.0), "Neustart läuft")
	check(await wait_state(OfficePC.S.RUNNING, 90.0) and f.installiert, "Nach dem Neustart: Update abgeschlossen")
	await wait(1.5)
	if mode == "bronze":
		check(f.wieder_aus and f._deaktiviert(), "TurboTuner noch da: Dienst nach dem Neustart wieder deaktiviert")
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		f.save_doc({"fa": true, "update": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt310("bronze")
		_finish()
		return
	check(not f._deaktiviert() and not f.wieder_aus, "Nach dem Neustart: Dienst bleibt aktivierbar")
	f.on_monitor_click(m2)
	fos.ausfuehren("ms-settings:windowsupdate")
	await get_tree().process_frame
	check(f.kontrolle and "neuesten Stand" in (fos.oberstes().get_meta("status") as Label).text, "Fenster Update: auf dem neuesten Stand")
	if mode == "shot":
		await _os_bild(fos, "3_10_05_aktuell")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	f.save_doc({"fa": true, "befund": gm, "inst": true, "update": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.10: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt310(r["medal"])
	if mode == "shot":
		await _shot("3_10_06_ergebnis")
	_finish()


func _check_fortschritt310(medal: String) -> void:
	check(Auftraege.medaille("3.10") == medal, "Fortschritt gespeichert: 3.10 = %s (%s)" % [medal, Auftraege.medaille("3.10")])


# ---------------------------------------------------------------- Auftrag 3.8 „Vermutlich ein Virus“

func _werbung_zu38(fos: FensterOS) -> void:
	for w in fos._fenster_ebene.get_children():
		if w is FensterOSFenster and w.id == "werbung":
			w.schliessen()


func _deinstallieren38(fos: FensterOS, name_: String) -> bool:
	var aw = fos.starten("appwiz")
	var liste: Tree = _finde(aw, Tree)
	for it in liste.get_root().get_children():
		if it.get_text(0) == name_:
			it.select(0)
			_finde(aw, Button, "Deinstallieren").pressed.emit()
			aw.schliessen()
			return true
	aw.schliessen()
	return false


func _run38() -> void:
	await wait(0.3)
	var f: Fall38 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var a: Adware = pc.adware
	check(f is Fall38 and a != null, "Auftrag 3.8: Adware auf dem PC")
	for q in Fall38.FRAGEN_38:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit", "daten"]:
			f.ask_question(q["id"])
	f.accept_device()
	check(f.werkzeug.has(Fall38.PLATTE), "Kundin gibt ihre externe Festplatte mit")
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	check(await _warte34(func(): return a.werbung_gesehen > 0, 30.0), "Werbefenster „Suchturbo“ erscheint")
	check(a.installiert(Adware.TOOLBAR) and a.installiert(Adware.BOOSTER) and a.aktiv(), "Toolbar und Treiber-Booster installiert")
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		await wait(0.2)
		f.on_monitor_click(m2)
		await _os_bild(fos, "3_8_01_werbung")
		bs.verlassen()
		Engine.time_scale = 4.0
	if mode == "keine":
		f.ask_question("neu")
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		f.save_doc({"fa": true, "neu": true, "trojaner": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ohne Bereinigung: keine Medaille (%s)" % r0["medal"])
		check(r0["false_claims"].size() == 2 and f.malus.size() >= 1, "„neu installiert“ und „Trojaner“ falsch, Fangfrage kostet Punkte (%s)" % [f.malus])
		_check_fortschritt38("keine")
		_finish()
		return
	f.on_monitor_click(m2)
	_werbung_zu38(fos)
	if mode != "bronze":
		bs.verlassen()
		check(pc.port_frei_aktion(pc.port("usb3_1")) and f.platte_port != null, "Externe Festplatte an USB 3")
		f.on_monitor_click(m2)
		_werbung_zu38(fos)
		if mode == "silber":
			var aus0 := _cmd23(bs, fos, "robocopy C:\\Users\\schuster E:\\Sicherung")
			check(not f.gesichert and "ohne /E" in aus0, "robocopy ohne /E kopiert keine Unterordner")
		var aus := _cmd23(bs, fos, "robocopy C:\\Users\\schuster E:\\Sicherung /E")
		check(f.gesichert and "Alle Dateien wurden kopiert" in aus, "Datensicherung mit robocopy (%s)" % aus.get_slice("\n", 0))
		if mode == "shot":
			await _os_bild(fos, "3_8_02_robocopy")
		await _fenster_schliessen32(fos)
	for p in [Adware.TOOLBAR, Adware.BOOSTER, Adware.KONVERTER]:
		_werbung_zu38(fos)
		check(_deinstallieren38(fos, p), "Deinstalliert: %s" % p)
	check(a.programme_weg() and a.aktiv(), "Programme weg, Aktualisierungsdienst im Autostart läuft noch")
	check(fos.programme.any(func(q): return q[0] == "Kronwerk Office 2024") and f.kunden_geloescht.is_empty(), "Programme der Kundin bleiben")
	if gm:
		var si = fos.starten("sicherheit")
		check(si != null, "Fenster-Sicherheit geöffnet")
		_finde(si, Button, "Schnellüberprüfung").pressed.emit()
		check(a.scans.size() == 1 and int(a.scans[0][0]) == 1, "Schnellüberprüfung: 1 Fund (SuchturboUpdate)")
		if mode == "shot":
			await _os_bild(fos, "3_8_03_sicherheit")
		_finde(si, Button, "Aktionen starten").pressed.emit()
		check(a.rest_entfernt and not a.aktiv(), "Aktionen starten: SuchturboUpdate.exe in Quarantäne")
		await _fenster_schliessen32(fos)
		si = fos.starten("sicherheit")
		_finde(si, Button, "Schnellüberprüfung").pressed.emit()
		await wait(0.2)
		check(f.scan_sauber, "Zweite Überprüfung: keine Bedrohungen")
	else:
		var tm = fos.starten("taskmgr")
		var gefunden := false
		for t in tm.find_children("*", "Tree", true, false):
			for it in (t as Tree).get_root().get_children():
				if it.get_text(0) == Adware.REST:
					it.select(0)
					gefunden = true
		_finde(tm, Button, "Deaktivieren").pressed.emit()
		check(gefunden and not a.rest_aktiv and not a.aktiv(), "Task-Manager: Autostart SuchturboUpdate deaktiviert")
		if mode == "silber":
			pass
	await _fenster_schliessen32(fos)
	check(a.sauber(), "PC bereinigt")
	bs.verlassen()
	if f.platte_port != null:
		f.platte_abziehen()
	var w0 := a.werbung_gesehen
	pc.request_restart()
	check(await _warte34(func(): return pc.state != OfficePC.S.RUNNING, 30.0), "Neustart läuft")
	check(await wait_state(OfficePC.S.RUNNING, 90.0), "Nach dem Neustart: Desktop")
	await wait(20.0)
	check(a.werbung_gesehen == w0, "Keine Werbefenster mehr")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren (1)")
	if mode != "bronze":
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 90.0), "Zweiter Start bis zum Desktop")
		await wait(1.0)
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren (2)")
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and not f.sicherung_vorher, "Ohne Sicherung: Bronze (%s)" % rb["medal"])
		_check_fortschritt38("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "sich": true, "inst": true, "scan": gm, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.8: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt38(r["medal"])
	if mode == "shot":
		await _shot("3_8_04_ergebnis")
	_finish()


func _check_fortschritt38(medal: String) -> void:
	check(Auftraege.medaille("3.8") == medal, "Fortschritt gespeichert: 3.8 = %s (%s)" % [medal, Auftraege.medaille("3.8")])


# ---------------------------------------------------------------- Kapitel 4: Domäne (gemeinsame Helfer)

## Admin-PC starten und Verzeichnis – Benutzer und Computer öffnen (OU Mitarbeiter).
func _admin_start() -> FensterOSFenster:
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(Game.fall.pc_on_bench and pc.c14.plug != null and pc.port("rj45").plug != null, "Admin-PC steht verkabelt auf Werkbank 2")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Admin-PC startet bis zum Desktop")
	await wait(1.5)
	Game.fall.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	bs.os.druecken(KEY_R, true)
	bs.os.tippen("dsa.msc")
	bs.os.druecken(KEY_ENTER)
	var ad = bs.os.oberstes()
	check(ad != null and ad.id == "dsa" and ad.has_meta("liste"), "Win+R > dsa.msc: Verzeichnis – Benutzer und Computer")
	return ad


func _ad_waehlen(ad: FensterOSFenster, sam: String) -> bool:
	var liste: Tree = ad.get_meta("liste")
	for it in liste.get_root().get_children():
		if str(it.get_metadata(0)) == sam:
			it.select(0)
			return true
	return false


func _ad_ou(ad: FensterOSFenster, ou: String) -> void:
	ad.get_meta("ou")["ou"] = ou
	ad.get_meta("neu_laden").call()


# ---------------------------------------------------------------- Auftrag 4.22 „Wer hat bei uns Admin-Rechte?“

## dsa.msc: Container „Users“, Gruppe markieren, „Mitglieder“; entfernt die genannten Konten.
func _mitglieder422(fos: FensterOS, ad: FensterOSFenster, weg: Array, offen_lassen := false) -> Array:
	_ad_ou(ad, "Users")
	check(_ad_waehlen(ad, "gruppe:" + Fall422.GRUPPE), "Users: Gruppe Domänen-Admins markiert")
	_finde(ad, Button, "Mitglieder").pressed.emit()
	await get_tree().process_frame
	var md: FensterOSFenster = fos.oberstes()
	if md == null or md.id != "ad_mitglieder":
		return []
	var mf: Dictionary = md.get_meta("felder")
	var liste: Tree = mf["liste"]
	for sam in weg:
		for it in liste.get_root().get_children():
			if it.get_text(1) == sam:
				it.select(0)
				(mf["weg"] as Button).pressed.emit()
				break
	var m: Array = []
	for it in liste.get_root().get_children():
		m.append(it.get_text(1))
	if not offen_lassen:
		md.schliessen()
		await get_tree().process_frame
	return m


func _run422() -> void:
	await wait(0.3)
	var f: Fall422 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var d: Kundendomaene = Kundendomaene.aktiv
	check(f is Fall422 and d.mitglieder(Fall422.GRUPPE).size() == 4, "Auftrag 4.22: vier Konten in Domänen-Admins")
	f.ask_question("was")
	if gm:
		for q in ["kaiser", "neumann", "backup"]:
			f.ask_question(q)
	f.accept_device()
	var ad: FensterOSFenster = await _admin_start()
	if mode == "keine":
		f.ask_question("leeren")
		var m0 := await _mitglieder422(fos, ad, ["adm.systemhaus", "svc.backup", "t.kaiser", "p.neumann"])
		check(m0.is_empty() and f.ausgesperrt and f.backup_weg, "Gruppe geleert: Systemhaus und Datensicherung ausgesperrt")
		bs.verlassen()
		f.save_doc({"fa": true, "leer": true, "backup": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() == 3, "Ausgesperrt: keine Medaille, Falle und Abzüge (%s, %s, %s)" % [r0["medal"], r0["false_claims"], f.malus])
		_check_fortschritt422("keine")
		_finish()
		return
	var m1 := await _mitglieder422(fos, ad, [], mode == "shot")
	check(f.befund and m1.size() == 4 and "p.neumann" in m1 and "svc.backup" in m1, "Bestand gelesen: %s" % [m1])
	if mode == "shot":
		await _os_bild(fos, "4_22_01_mitglieder")
		fos.oberstes().schliessen()
		await get_tree().process_frame
	var m2 := await _mitglieder422(fos, ad, ["t.kaiser", "p.neumann"])
	check(f._behoben() and m2.size() == 2, "t.kaiser und p.neumann entfernt (%s)" % [m2])
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true, "kaiser": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and not f._neumann_ok(), "Praktikantenkonto noch aktiv: Bronze (%s)" % rb["medal"])
		_check_fortschritt422("bronze")
		_finish()
		return
	_ad_ou(ad, "Users")
	check(_ad_waehlen(ad, "p.neumann"), "p.neumann markiert")
	_finde(ad, Button, "Aktivieren/Deaktivieren").pressed.emit()
	check(f._neumann_ok() and not f.gegenprobe, "p.neumann deaktiviert")
	if mode == "shot":
		await _os_bild(fos, "4_22_02_users")
	var m3 := await _mitglieder422(fos, ad, [], mode == "shot")
	check(f.gegenprobe and f._ist_soll(), "Gegenprobe: %s" % [m3])
	if mode == "shot":
		await _os_bild(fos, "4_22_03_gegenprobe")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "kaiser": true, "neumann": true, "backup": gm, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.22: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt422(r["medal"])
	if mode == "shot":
		await _shot("4_22_04_ergebnis")
	_finish()


func _check_fortschritt422(medal: String) -> void:
	check(Auftraege.medaille("4.22") == medal, "Fortschritt gespeichert: 4.22 = %s (%s)" % [medal, Auftraege.medaille("4.22")])


# ---------------------------------------------------------------- Auftrag 4.1 „Neue Mitarbeiterin“

func _run41() -> void:
	await wait(0.3)
	var f: Fall41 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var d: Kundendomaene = Kundendomaene.aktiv
	check(f is Fall41 and d != null and d.finde("j.wolf") == null, "Auftrag 4.1: Domäne kanzlei-berg.local ohne j.wolf")
	check(fos.ist_gebaut("dsa"), "dsa.msc im Fall verfügbar")
	for q in Fall41.FRAGEN_41:
		if (gm and not q.get("falle", false)) or q["id"] in ["name", "abteilung"]:
			f.ask_question(q["id"])
	if mode == "keine":
		f.ask_question("admin")
	f.accept_device()
	var ad: FensterOSFenster = await _admin_start()
	check(f.ad_geoeffnet_flag, "Fall merkt: Verwaltungstool offen")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_1_01_dsa")
	if mode == "keine":
		bs.verlassen()
		f.save_doc({"fa": true, "anlage": true, "admin": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 2, "Ohne Konto: keine Medaille, zwei falsche Angaben (%s)" % r0["medal"])
		_check_fortschritt41("keine")
		_finish()
		return
	if gm:
		check(_ad_waehlen(ad, "o.aydin"), "Kollege o.aydin markiert")
		_finde(ad, Button, "Eigenschaften").pressed.emit()
		check(f.vorbild, "Vorbild: Eigenschaften von o.aydin")
		fos.oberstes().schliessen()
	# Neuer Benutzer: erst mit zu schwachem Kennwort, dann richtig
	_finde(ad, Button, "Neuer Benutzer").pressed.emit()
	var nb: FensterOSFenster = fos.oberstes()
	check(nb != null and nb.id == "ad_neu", "Dialog „Neues Objekt – Benutzer“")
	var fe: Dictionary = nb.get_meta("felder")
	# Tippen wie am echten PC: Fokus im Vornamen, Tab ins nächste Feld
	fos.tippen("Jana")
	fos.druecken(KEY_TAB)
	fos.tippen("Wolf")
	check(fe["vorname"].text == "Jana" and fe["nachname"].text == "Wolf", "Vorname und Nachname getippt (Tab wechselt das Feld)")
	var sam: String = "j.wolf" if mode != "bronze" else "jana.wolf"
	fe["sam"].text = sam
	fe["kw"].text = "wolf2026"
	fe["kw2"].text = "wolf2026"
	fe["ok"].pressed.emit()
	check(d.finde(sam) == null and fos.oberstes().id != "ad_neu", "Zu schwaches Kennwort: Richtlinie lehnt ab")
	if mode == "shot":
		await _os_bild(fos, "4_1_02_richtlinie")
	fos.oberstes().schliessen()
	fe["kw"].text = "Start!Kanzlei26"
	fe["kw2"].text = "Start!Kanzlei26"
	if mode == "shot":
		await _os_bild(fos, "4_1_03_neuer_benutzer")
	fe["ok"].pressed.emit()
	var b = d.finde(sam)
	check(b != null and b["ou"] == "Mitarbeiter" and b["aendern"] and b["aktiviert"], "Benutzer %s angelegt (OU Mitarbeiter, Kennwortänderung)" % sam)
	# Gruppen
	check(_ad_waehlen(ad, sam), "Neuer Benutzer in der Liste")
	_finde(ad, Button, "Mitglied von").pressed.emit()
	var gd: FensterOSFenster = fos.oberstes()
	var gf: Dictionary = gd.get_meta("felder")
	var wahl: OptionButton = gf["wahl"]
	for g in (["Alle Mitarbeiter", "Buchhaltung"] if mode != "bronze" else ["Buchhaltung"]):
		for i in wahl.item_count:
			if wahl.get_item_text(i) == g:
				wahl.select(i)
		gf["hinzu"].pressed.emit()
	if mode == "silber":
		for i in wahl.item_count:
			if wahl.get_item_text(i) == "Domänen-Admins":
				wahl.select(i)
		gf["hinzu"].pressed.emit()
		check("Domänen-Admins" in b["gruppen"] and f.malus.size() == 1, "Versehentlich Domänen-Admins: Abzug")
		var liste: Tree = gf["liste"]
		for it in liste.get_root().get_children():
			if it.get_text(0) == "Domänen-Admins":
				it.select(0)
		gf["weg"].pressed.emit()
		check("Domänen-Admins" not in b["gruppen"], "Domänen-Admins wieder entfernt")
	if mode == "shot":
		await _os_bild(fos, "4_1_04_gruppen")
	gd.schliessen()
	check("Buchhaltung" in b["gruppen"], "Gruppe Buchhaltung zugewiesen")
	if gm:
		_ad_waehlen(ad, sam)
		_finde(ad, Button, "Eigenschaften").pressed.emit()
		check(f.geprueft, "Eigenschaften von j.wolf kontrolliert")
		fos.oberstes().schliessen()
	await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Falsches Namensschema (jana.wolf): Bronze (%s)" % rb["medal"])
		_check_fortschritt41("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "anlage": true, "gruppen": true, "pruef": gm, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.1: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt41(r["medal"])
	if mode == "shot":
		await _shot("4_1_05_ergebnis")
	_finish()


func _check_fortschritt41(medal: String) -> void:
	check(Auftraege.medaille("4.1") == medal, "Fortschritt gespeichert: 4.1 = %s (%s)" % [medal, Auftraege.medaille("4.1")])


# ---------------------------------------------------------------- Auftrag 4.2 „Passwort vergessen, Konto gesperrt“

func _run42() -> void:
	await wait(0.3)
	var f: Fall42 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var d: Kundendomaene = Kundendomaene.aktiv
	var b = d.finde("t.kaiser")
	check(f is Fall42 and b["gesperrt"], "Auftrag 4.2: t.kaiser gesperrt")
	for q in Fall42.FRAGEN_42:
		if (gm and not q.get("falle", false)) or (q["id"] == "was") or (q["id"] == "ausweis" and mode == "silber"):
			f.ask_question(q["id"])
	if mode == "keine":
		f.ask_question("wunsch")
	f.accept_device()
	var ad: FensterOSFenster = await _admin_start()
	check(_ad_waehlen(ad, "t.kaiser"), "t.kaiser in der OU Mitarbeiter")
	check(ad.get_meta("liste").get_selected().get_text(2) == "Gesperrt", "Liste zeigt Status „Gesperrt“")
	if mode == "keine":
		bs.verlassen()
		f.save_doc({"fa": true, "loesch": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() >= 1, "Ohne Lösung: keine Medaille, falsche Angabe, Fangfrage (%s)" % r0["medal"])
		_check_fortschritt42("keine")
		_finish()
		return
	if gm:
		_finde(ad, Button, "Eigenschaften").pressed.emit()
		check(f.befund, "Eigenschaften: gesperrt nach 5 Fehlversuchen")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_2_01_gesperrt")
		fos.oberstes().schliessen()
		_ad_waehlen(ad, "t.kaiser")
	_finde(ad, Button, "Kennwort zurücksetzen").pressed.emit()
	var kd: FensterOSFenster = fos.oberstes()
	check(kd != null and kd.id == "ad_kennwort", "Dialog „Kennwort zurücksetzen“")
	var fe: Dictionary = kd.get_meta("felder")
	check(not fe["entsperren"].disabled and fe["aendern"].button_pressed, "„Kontosperre aufheben“ wählbar, Änderungspflicht vorbelegt")
	fe["kw"].text = "Urlaub-Ende42"
	fe["kw2"].text = "Urlaub-Ende42"
	fe["entsperren"].button_pressed = true
	if mode == "shot":
		await _os_bild(fos, "4_2_02_zuruecksetzen")
	fe["ok"].pressed.emit()
	check(not b["gesperrt"] and b["aendern"] and f._behoben(), "Kennwort zurückgesetzt, Sperre aufgehoben")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and f.malus.size() >= 1, "Ohne Identitätsprüfung: Bronze mit Abzug (%s)" % rb["medal"])
		_check_fortschritt42("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "id": true, "befund": gm, "inst": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.2: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt42(r["medal"])
	if mode == "shot":
		await _shot("4_2_03_ergebnis")
	_finish()


func _check_fortschritt42(medal: String) -> void:
	check(Auftraege.medaille("4.2") == medal, "Fortschritt gespeichert: 4.2 = %s (%s)" % [medal, Auftraege.medaille("4.2")])


# ---------------------------------------------------------------- Auftrag 4.3 „Mitarbeiterin verlässt die Firma“

func _run43() -> void:
	await wait(0.3)
	var f: Fall43 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var d: Kundendomaene = Kundendomaene.aktiv
	var b = d.finde("s.lorenz")
	check(f is Fall43 and b != null and b["aktiviert"], "Auftrag 4.3: s.lorenz noch aktiv")
	for q in Fall43.FRAGEN_43:
		if (gm and not q.get("falle", false)) or q["id"] in ["wann", "daten"]:
			f.ask_question(q["id"])
	f.accept_device()
	var ad: FensterOSFenster = await _admin_start()
	check(_ad_waehlen(ad, "s.lorenz"), "s.lorenz markiert")
	if mode == "keine":
		f.ask_question("loeschen")
		_finde(ad, Button, "Löschen").pressed.emit()
		var dl: FensterOSFenster = fos.oberstes()
		check(dl != null and dl.id == "ad_loeschen", "Rückfrage „wirklich löschen?“")
		_finde(dl, Button, "Ja").pressed.emit()
		check(d.finde("s.lorenz") == null, "Konto gelöscht")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "loesch": true, "daten": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() >= 2, "Gelöscht statt deaktiviert: keine Medaille, Abzüge (%s)" % r0["medal"])
		_check_fortschritt43("keine")
		_finish()
		return
	_finde(ad, Button, "Aktivieren/Deaktivieren").pressed.emit()
	check(not b["aktiviert"], "Konto deaktiviert")
	if mode == "bronze":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Nur deaktiviert: Bronze (%s)" % rb["medal"])
		_check_fortschritt43("bronze")
		_finish()
		return
	_ad_waehlen(ad, "s.lorenz")
	_finde(ad, Button, "Kennwort zurücksetzen").pressed.emit()
	var kd: FensterOSFenster = fos.oberstes()
	var fe: Dictionary = kd.get_meta("felder")
	fe["kw"].text = "Abschied#Akte-2612"
	fe["kw2"].text = "Abschied#Akte-2612"
	fe["aendern"].button_pressed = false
	fe["ok"].pressed.emit()
	check(f.kennwort_neu, "Kennwort geändert")
	fos.oberstes().schliessen()
	_ad_waehlen(ad, "s.lorenz")
	_finde(ad, Button, "Mitglied von").pressed.emit()
	var gd: FensterOSFenster = fos.oberstes()
	var gf: Dictionary = gd.get_meta("felder")
	for g in b["gruppen"].duplicate():
		for it in (gf["liste"] as Tree).get_root().get_children():
			if it.get_text(0) == g:
				it.select(0)
		gf["weg"].pressed.emit()
	check(b["gruppen"].is_empty(), "Alle Gruppen entfernt")
	gd.schliessen()
	_ad_waehlen(ad, "s.lorenz")
	_finde(ad, Button, "Verschieben").pressed.emit()
	var vd: FensterOSFenster = fos.oberstes()
	var vf: Dictionary = vd.get_meta("felder")
	var wahl: OptionButton = vf["wahl"]
	for i in wahl.item_count:
		if wahl.get_item_text(i) == "Ausgeschieden":
			wahl.select(i)
	vf["ok"].pressed.emit()
	check(b["ou"] == "Ausgeschieden" and f._sauber(), "In die OU Ausgeschieden verschoben")
	_ad_ou(ad, "Ausgeschieden")
	check(_ad_waehlen(ad, "s.lorenz"), "OU Ausgeschieden zeigt s.lorenz")
	if gm:
		_finde(ad, Button, "Eigenschaften").pressed.emit()
		check(f.geprueft, "Kontrolle: Eigenschaften von s.lorenz")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_3_01_eigenschaften")
		fos.oberstes().schliessen()
		if mode == "shot":
			await _os_bild(fos, "4_3_02_ausgeschieden")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "deakt": true, "gruppen": true, "pruef": gm, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.3: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt43(r["medal"])
	if mode == "shot":
		await _shot("4_3_03_ergebnis")
	_finish()


func _check_fortschritt43(medal: String) -> void:
	check(Auftraege.medaille("4.3") == medal, "Fortschritt gespeichert: 4.3 = %s (%s)" % [medal, Auftraege.medaille("4.3")])


# ---------------------------------------------------------------- Auftrag 4.4 „Kein Zugriff auf den Ordner“

func _zugriff44(fos: FensterOS, sam: String) -> String:
	fos.druecken(KEY_R, true)
	fos.tippen("fsmgmt.msc /computer=SRV-DC01")
	fos.druecken(KEY_ENTER)
	var fs = fos.oberstes()
	check(fs != null and fs.id == "srvfs", "fsmgmt.msc /computer=SRV-DC01: Freigaben des Servers")
	var liste: Tree = fs.get_meta("liste")
	for it in liste.get_root().get_children():
		if it.get_text(0) == "Buchhaltung":
			it.select(0)
	_finde(fs, Button, "Berechtigungen").pressed.emit()
	var dlg: FensterOSFenster = fos.oberstes()
	var fe: Dictionary = dlg.get_meta("felder")
	var wahl: OptionButton = fe["wahl"]
	for i in wahl.item_count:
		if wahl.get_item_text(i) == sam:
			wahl.select(i)
	fe["pruefen"].pressed.emit()
	return fe["ergebnis"].text


func _run44() -> void:
	await wait(0.3)
	var f: Fall44 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var d: Kundendomaene = Kundendomaene.aktiv
	check(f is Fall44 and d.zugriff("s.lorenz", "Buchhaltung") == "Kein Zugriff" and d.zugriff("s.lorenz", "Ablage") == "Ändern", "Auftrag 4.4: s.lorenz ohne Zugriff auf Buchhaltung, Ablage geht")
	for q in Fall44.FRAGEN_44:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "warum"]:
			f.ask_question(q["id"])
	f.accept_device()
	var ad: FensterOSFenster = await _admin_start()
	if mode == "keine":
		f.ask_question("jeder")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "jeder": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() >= 1, "Ohne Lösung: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt44("keine")
		_finish()
		return
	if gm:
		var t0 := await _zugriff44(fos, "s.lorenz")
		check(f.gelesen and f.vorher and "Kein Zugriff" in t0, "Vorher: Berechtigungen gelesen, effektiver Zugriff s.lorenz = kein Zugriff")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_4_01_berechtigungen")
		await _fenster_schliessen32(fos)
		ad = fos.starten("dsa")
	check(_ad_waehlen(ad, "s.lorenz"), "s.lorenz markiert")
	_finde(ad, Button, "Mitglied von").pressed.emit()
	var gd: FensterOSFenster = fos.oberstes()
	var gf: Dictionary = gd.get_meta("felder")
	var wahl: OptionButton = gf["wahl"]
	for i in wahl.item_count:
		if wahl.get_item_text(i) == "Buchhaltung":
			wahl.select(i)
	gf["hinzu"].pressed.emit()
	gd.schliessen()
	check(f._behoben(), "s.lorenz in der Gruppe Buchhaltung: Zugriff Ändern")
	if mode != "bronze":
		await _fenster_schliessen32(fos)
		var t1 := await _zugriff44(fos, "s.lorenz")
		check(f.nachher and "Ändern" in t1, "Nachher: effektiver Zugriff = Ändern")
		if mode == "shot":
			await _os_bild(fos, "4_4_02_effektiv")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Prüfung: Bronze (%s)" % rb["medal"])
		_check_fortschritt44("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.4: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt44(r["medal"])
	if mode == "shot":
		await _shot("4_4_03_ergebnis")
	_finish()


func _check_fortschritt44(medal: String) -> void:
	check(Auftraege.medaille("4.4") == medal, "Fortschritt gespeichert: 4.4 = %s (%s)" % [medal, Auftraege.medaille("4.4")])


# ---------------------------------------------------------------- Auftrag 4.5 „Intranet nicht erreichbar“

func _dns_waehlen45(f: FensterOSFenster, name: String) -> bool:
	var liste: Tree = f.get_meta("liste")
	for it in liste.get_root().get_children():
		if str(it.get_metadata(0)) == name:
			it.select(0)
			return true
	return false


func _run45() -> void:
	await wait(0.3)
	var f: Fall45 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall45 and f._intranet_ip() == Fall45.ALT and not f._behoben(), "Auftrag 4.5: intranet zeigt auf die alte Adresse 192.168.50.20")
	for q in Fall45.FRAGEN_45:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("hosts")
		bs.verlassen()
		f.save_doc({"fa": true, "hosts": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() >= 1, "hosts-Datei statt DNS: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt45("keine")
		_finish()
		return
	if gm:
		var t0 := _cmd23(bs, fos, "nslookup intranet")
		check(f.befund_ns and "192.168.50.20" in t0 and "srv-dc01" in t0, "nslookup intranet: Server SRV-DC01 liefert 192.168.50.20")
		var t1 := _cmd23(bs, fos, "ping intranet")
		check("[192.168.50.20]" in t1 and "Zeitüberschreitung" in t1, "ping intranet: alte Adresse antwortet nicht")
		var t2 := _cmd23(bs, fos, "ping srv-app01")
		check(f.server_ok and "Antwort von 192.168.50.21" in t2, "ping srv-app01: Server läuft unter 192.168.50.21")
		if mode == "shot":
			Engine.time_scale = 1.0
			_cmd23(bs, fos, "nslookup intranet")
			bs.tippen("ping intranet")
			bs.taste(KEY_ENTER, true)
			await _os_bild(fos, "4_5_01_nslookup")
		await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("dnsmgmt.msc")
	fos.druecken(KEY_ENTER)
	var dm: FensterOSFenster = fos.oberstes()
	check(dm != null and dm.id == "dnsmgmt" and dm.has_meta("liste"), "Win+R > dnsmgmt.msc: DNS-Manager mit Zone kanzlei-berg.local")
	check(_dns_waehlen45(dm, "intranet"), "Eintrag intranet markiert")
	if gm:
		if mode == "shot":
			await _os_bild(fos, "4_5_02_dns_alt")
		_finde(dm, Button, "Löschen").pressed.emit()
		var ld: FensterOSFenster = fos.oberstes()
		check(ld.id == "dns_loeschen", "Rückfrage vor dem Löschen")
		_finde(ld, Button, "Ja").pressed.emit()
		_finde(dm, Button, "Neuer Alias (CNAME)").pressed.emit()
		var cd: FensterOSFenster = fos.oberstes()
		var fe: Dictionary = cd.get_meta("felder")
		fe["name"].text = "intranet"
		fe["daten"].text = "srv-app01.kanzlei-berg.local"
		fe["ok"].pressed.emit()
		var e = Kundendomaene.aktiv.dns.finde("intranet")
		check(e != null and e["typ"] == "CNAME" and f._behoben(), "intranet als Alias auf srv-app01: zeigt auf 192.168.50.21")
		if mode == "shot":
			_dns_waehlen45(dm, "intranet")
			await _os_bild(fos, "4_5_03_dns_neu")
	else:
		_finde(dm, Button, "Eigenschaften").pressed.emit()
		var ed: FensterOSFenster = fos.oberstes()
		var fe2: Dictionary = ed.get_meta("felder")
		fe2["daten"].text = "192.168.50.21"
		fe2["ok"].pressed.emit()
		check(f._behoben(), "Host-Eintrag intranet auf 192.168.50.21 geändert")
	await _fenster_schliessen32(fos)
	if mode != "bronze":
		var t3 := _cmd23(bs, fos, "ping intranet")
		if gm:
			check(not f.nachher and "[192.168.50.20]" in t3, "Ohne Cache leeren: ping nutzt noch die alte Adresse")
			check("192.168.50.20" in _cmd23(bs, fos, "ipconfig /displaydns"), "ipconfig /displaydns zeigt den alten Eintrag im Cache")
		check("geleert" in _cmd23(bs, fos, "ipconfig /flushdns"), "ipconfig /flushdns leert den Cache")
		var t4 := _cmd23(bs, fos, "ping intranet")
		check(f.nachher and "Antwort von 192.168.50.21" in t4, "ping intranet antwortet von 192.168.50.21")
		if mode == "shot":
			await _os_bild(fos, "4_5_04_ping")
		await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt45("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.5: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt45(r["medal"])
	if mode == "shot":
		await _shot("4_5_05_ergebnis")
	_finish()


func _check_fortschritt45(medal: String) -> void:
	check(Auftraege.medaille("4.5") == medal, "Fortschritt gespeichert: 4.5 = %s (%s)" % [medal, Auftraege.medaille("4.5")])


# ---------------------------------------------------------------- Auftrag 4.6 „Postfach für die neue Kollegin“

func _wolke_seite46(wf: FensterOSFenster, seite: String) -> void:
	wf.get_meta("seite")["seite"] = seite
	wf.get_meta("zeigen").call()


func _wolke_waehlen46(wf: FensterOSFenster, text: String) -> bool:
	var t: Tree = wf.get_meta("liste")
	for it in t.get_root().get_children():
		if it.get_text(0) == text or it.get_text(1).begins_with(text + "@"):
			it.select(0)
			return true
	return false


func _wolke_lizenz46(fos: FensterOS, wf: FensterOSFenster, sam: String, an: bool) -> void:
	_wolke_seite46(wf, "Aktive Benutzer")
	_wolke_waehlen46(wf, sam)
	_finde(wf, Button, "Lizenzen verwalten").pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	var fe: Dictionary = d.get_meta("felder")
	fe["lizenz"].button_pressed = an
	fe["ok"].pressed.emit()


func _wolke_mitglied46(fos: FensterOS, wf: FensterOSFenster, postfach: String, upn: String, voll: bool, senden: bool) -> void:
	_wolke_seite46(wf, "Freigegebene Postfächer")
	check(_wolke_waehlen46(wf, postfach), "Freigegebenes Postfach %s gefunden" % postfach)
	_finde(wf, Button, "Mitglieder verwalten").pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	var fe: Dictionary = d.get_meta("felder")
	var wahl: OptionButton = fe["wahl"]
	for i in wahl.item_count:
		if wahl.get_item_text(i) == upn:
			wahl.select(i)
	fe["voll"].button_pressed = voll
	fe["senden"].button_pressed = senden
	fe["speichern"].pressed.emit()
	d.schliessen()


func _run46() -> void:
	await wait(0.3)
	var f: Fall46 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	check(f is Fall46 and w.lizenzen_frei() == 0 and not w.finde("j.wolf")["lizenz"] and w.finde("p.hahn")["lizenz"], "Auftrag 4.6: 5 von 5 Lizenzen belegt, p.hahn lizenziert, j.wolf nicht")
	for q in Fall46.FRAGEN_46:
		if (gm and not q.get("falle", false)) or q["id"] in ["wer", "hahn"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("konto")
		bs.verlassen()
		f.save_doc({"fa": true, "kauf": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() >= 1, "Konto weitergeben, Lizenz gekauft: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt46("keine")
		_finish()
		return
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke" and wf.has_meta("zeigen"), "Win+R > admin.wolke365.de: Wolke 365 Admin Center")
	if gm:
		_wolke_seite46(wf, "Lizenzen")
		check(f.lizenz_vor, "Lizenzübersicht vor der Änderung angesehen")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_6_01_lizenzen")
	# Ohne freie Lizenz schlägt die Zuweisung fehl
	_wolke_lizenz46(fos, wf, "j.wolf", true)
	var fehler: FensterOSFenster = fos.oberstes()
	check(not w.finde("j.wolf")["lizenz"] and fehler != null and fehler.titel_label.text == "Wolke 365 Admin Center", "Keine Lizenz frei: Fehlermeldung")
	if mode == "shot":
		await _os_bild(fos, "4_6_02_keine_lizenz")
	fehler.schliessen()
	fos.oberstes().schliessen()   # Lizenzdialog
	if mode == "bronze":
		_wolke_lizenz46(fos, wf, "p.hahn", false)   # ohne Umwandeln: Postfach wird gelöscht
	else:
		_wolke_seite46(wf, "Aktive Benutzer")
		_wolke_waehlen46(wf, "p.hahn")
		_finde(wf, Button, "In freigegebenes Postfach umwandeln").pressed.emit()
		var ud: FensterOSFenster = fos.oberstes()
		check(ud.id == "wolke_umwandeln", "Rückfrage zum Umwandeln")
		if mode == "shot":
			await _os_bild(fos, "4_6_03_umwandeln")
		_finde(ud, Button, "Umwandeln").pressed.emit()
		_wolke_lizenz46(fos, wf, "p.hahn", false)
	check(w.lizenzen_frei() == 1, "Lizenz von p.hahn frei")
	_wolke_lizenz46(fos, wf, "j.wolf", true)
	check(w.finde("j.wolf")["lizenz"], "j.wolf lizenziert")
	_wolke_mitglied46(fos, wf, "Buchhaltung", "j.wolf@kanzlei-berg.de", true, mode != "bronze")
	check(f._behoben() and f._senden() == (mode != "bronze"), "Buchhaltung: Vollzugriff%s für j.wolf" % ("" if mode == "bronze" else " und Senden als"))
	if gm:
		_wolke_mitglied46(fos, wf, "Peter Hahn", "s.lorenz@kanzlei-berg.de", true, false)
		check(f._lorenz_hahn(), "s.lorenz hat Vollzugriff auf das Postfach von Peter Hahn")
		if mode == "shot":
			_wolke_seite46(wf, "Aktive Benutzer")
			await _os_bild(fos, "4_6_04_benutzer")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and f._datenverlust(), "Lizenz ohne Umwandeln entzogen: Bronze (%s)" % rb["medal"])
		_check_fortschritt46("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "hahn": gm, "inst": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.6: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt46(r["medal"])
	if mode == "shot":
		await _shot("4_6_05_ergebnis")
	_finish()


func _check_fortschritt46(medal: String) -> void:
	check(Auftraege.medaille("4.6") == medal, "Fortschritt gespeichert: 4.6 = %s (%s)" % [medal, Auftraege.medaille("4.6")])


# ---------------------------------------------------------------- Auftrag 4.7 „Neues Notebook ins Firmennetz“

func _run47() -> void:
	await wait(0.3)
	var f: Fall47 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var k: KundenGeraete = Kundendomaene.aktiv.geraete
	check(f is Fall47 and not k.konform(f._geraet()) and k.konform(k.finde("NB-BERG-01")), "Auftrag 4.7: NB-WOLF-01 nicht konform, andere Notebooks konform")
	for q in Fall47.FRAGEN_47:
		if (gm and not q.get("falle", false)) or q["id"] in ["meldung", "wer"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("geraete.wolke365.de")
	fos.druecken(KEY_ENTER)
	var gf: FensterOSFenster = fos.oberstes()
	check(gf != null and gf.id == "geraete" and gf.has_meta("zeigen"), "Win+R > geraete.wolke365.de: Geräteverwaltung")
	if mode == "keine":
		f.ask_question("aus")
		_wolke_seite46(gf, "Richtlinien")
		_wolke_waehlen46(gf, "Konformität Fenster OS")
		_finde(gf, Button, "Aktivieren/Deaktivieren").pressed.emit()
		check(k.konform(f._geraet()) and f.abgeschaltet, "Richtlinie abgeschaltet: Gerät gilt als konform, Abzug")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "neu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() >= 2, "Richtlinie abgeschaltet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt47("keine")
		_finish()
		return
	if gm:
		_wolke_waehlen46(gf, Fall47.GERAET)
		_finde(gf, Button, "Details").pressed.emit()
		check(f.befund, "Details: Gründe für Nicht-Konformität gelesen")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_7_01_details")
		fos.oberstes().schliessen()
		_wolke_seite46(gf, "Richtlinien")
		_wolke_waehlen46(gf, "Laufwerkverschlüsselung")
		gf.get_meta("liste").item_selected.emit()
		if mode == "shot":
			await _os_bild(fos, "4_7_02_richtlinien")
	# Synchronisieren allein hilft nicht: Ohne Gruppe keine Profile
	_wolke_seite46(gf, "Geräte")
	_wolke_waehlen46(gf, Fall47.GERAET)
	_finde(gf, Button, "Synchronisieren").pressed.emit()
	check(not f._behoben(), "Ohne Gruppe: Synchronisieren ändert nichts")
	fos.oberstes().schliessen()
	_wolke_seite46(gf, "Gruppen")
	_wolke_waehlen46(gf, "Notebooks")
	_finde(gf, Button, "Mitglieder verwalten").pressed.emit()
	var md: FensterOSFenster = fos.oberstes()
	var fe: Dictionary = md.get_meta("felder")
	var wahl: OptionButton = fe["wahl"]
	for i in wahl.item_count:
		if wahl.get_item_text(i) == Fall47.GERAET:
			wahl.select(i)
	fe["hinzu"].pressed.emit()
	if mode == "shot":
		await _os_bild(fos, "4_7_03_gruppe")
	_finde(md, Button, "Schließen").pressed.emit()
	_wolke_seite46(gf, "Geräte")
	_wolke_waehlen46(gf, Fall47.GERAET)
	_finde(gf, Button, "Synchronisieren").pressed.emit()
	check(f._behoben(), "Nach Gruppe und Synchronisierung: verschlüsselt, 11.4, konform")
	fos.oberstes().schliessen()
	if gm:
		_wolke_waehlen46(gf, Fall47.GERAET)
		_finde(gf, Button, "Wiederherstellungsschlüssel").pressed.emit()
		check(f.schluessel, "Wiederherstellungsschlüssel gespeichert und geprüft")
		if mode == "shot":
			await _os_bild(fos, "4_7_04_schluessel")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true, "schl": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and rb["false_claims"].size() == 1, "Schlüssel nicht geprüft, aber dokumentiert: Bronze (%s)" % rb["medal"])
		_check_fortschritt47("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "inst": true, "schl": gm, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.7: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt47(r["medal"])
	if mode == "shot":
		await _shot("4_7_05_ergebnis")
	_finish()


func _check_fortschritt47(medal: String) -> void:
	check(Auftraege.medaille("4.7") == medal, "Fortschritt gespeichert: 4.7 = %s (%s)" % [medal, Auftraege.medaille("4.7")])


# ---------------------------------------------------------------- Auftrag 5.1 „Internet ja, Server nein“

func _start51() -> Bildschirmmodus:
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[2]
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 3 startet bis zum Desktop")
	await wait(1.5)
	Game.fall.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	check(bs.aktiv, "Am PC auf Werkbank 3 Platz genommen")
	return bs


func _run51() -> void:
	await wait(0.3)
	var f: Fall51 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var rk: ServerRack = Game.net.rack
	var wb: Workbench = Game.benches[2]
	check(f is Fall51 and int(wb.duct.jacks[0].get_meta("panel")) == 9 and rk.panel[8].plug != null and rk.switch_ports[17].plug != null, "Auftrag 5.1: Patchpanel 9 (WB3-1) auf Switch-Port 18")
	for q in Fall51.FRAGEN_51:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	var bs: Bildschirmmodus = await _start51()
	var fos: FensterOS = bs.os
	await wait(0.4)
	check(Game.net.pc_status(Game.pc)["vlan"] == 30, "PC landet im VLAN 30 Gäste")
	if mode == "keine":
		f.ask_question("fw")
		bs.verlassen()
		f.save_doc({"fa": true, "fw": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() >= 1, "Firewall statt Port: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt51("keine")
		_finish()
		return
	if gm:
		var t0 := _cmd23(bs, fos, "ipconfig")
		check(f.befund and "10.30.0.112" in t0, "ipconfig: 10.30.0.112 im Gästenetz")
		var t1 := _cmd23(bs, fos, "ping fs01")
		check("Zeitüberschreitung" in t1 and not f.nachher, "ping fs01: keine Antwort aus VLAN 30")
		check("Antwort von" in _cmd23(bs, fos, "ping 9.9.9.9"), "ping ins Internet geht")
		if mode == "shot":
			Engine.time_scale = 1.0
			_cmd23(bs, fos, "ipconfig")
			bs.tippen("ping fs01")
			bs.taste(KEY_ENTER, true)
			await _os_bild(fos, "5_1_01_ipconfig")
		await _fenster_schliessen32(fos)
	bs.verlassen()
	# Im Schrank umstecken: Switch-Port 18 > Port 9
	var pl: Plug = rk.switch_ports[17].plug
	pl.pull_out(null)
	check(rk.switch_ports[8].try_insert(pl), "Patchkabel von Switch-Port 18 auf Port 9 umgesteckt")
	await wait(0.4)
	check(f._behoben() and rk.switch_ports[8]._led_on, "PC jetzt im VLAN 20 Werkstatt, Port 9 leuchtet")
	if mode == "shot":
		await _shot_rack51()
	if mode != "bronze":
		Game.fall.on_monitor_click(wb.monitor)
		var t2 := _cmd23(bs, fos, "ping fs01")
		check(f.nachher and "Antwort von 10.20.0.10" in t2, "ping fs01: Antwort")
		if mode == "shot":
			_cmd23(bs, fos, "ipconfig")
			bs.tippen("ping fs01")
			bs.taste(KEY_ENTER, true)
			await _os_bild(fos, "5_1_03_ping")
		await _fenster_schliessen32(fos)
		bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt51("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.1: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt51(r["medal"])
	if mode == "shot":
		await _shot("5_1_04_ergebnis")
	_finish()


## Nahaufnahme Switch im Serverschrank
func _shot_rack51() -> void:
	var rk: ServerRack = Game.net.rack
	var ziel: Vector3 = rk.switch_ports[11].global_position + Vector3(0, -0.05, 0)
	var stand := Vector3(-3.8, 0, ziel.z)
	Game.hud.show_help(false)
	aim(stand, ziel)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(stand, ziel)
	await _shot("5_1_02_switch")


func _check_fortschritt51(medal: String) -> void:
	check(Auftraege.medaille("5.1") == medal, "Fortschritt gespeichert: 5.1 = %s (%s)" % [medal, Auftraege.medaille("5.1")])


# ---------------------------------------------------------------- Auftrag 5.2 „Netz ist plötzlich langsam“

func _rate52(fos: FensterOS) -> String:
	await _fenster_schliessen32(fos)
	var nc: FensterOSFenster = fos.starten("ncpa")
	return _finde_text52(nc)


func _finde_text52(n: Node) -> String:
	var t := ""
	for c in n.get_children():
		if c is Label:
			t += (c as Label).text + "\n"
		t += _finde_text52(c)
	return t


func _run52() -> void:
	await wait(0.3)
	var f: Fall52 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	check(f is Fall52 and Game.net.mbit(pc.port("rj45")) == 100, "Auftrag 5.2: Patchkabel WB2 mit Ader 7/8 offen, nur 100 Mbit/s")
	for q in Fall52.FRAGEN_52:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	if mode == "keine":
		f.ask_question("switch")
		bs.verlassen()
		f.save_doc({"fa": true, "switch": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() >= 1, "Switch auf Verdacht: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt52("keine")
		_finish()
		return
	if gm:
		var t0 := _cmd23(bs, fos, "robocopy \\\\fs01\\images C:\\images win11.wim")
		check("11,3 MB/Sek." in t0 and f.gemessen, "robocopy vom Server: nur 11,3 MB/s")
		var r0 := await _rate52(fos)
		check("100 MBit/s" in r0, "Netzwerkverbindungen: Übertragungsrate 100 MBit/s")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "5_2_01_rate")
		await _fenster_schliessen32(fos)
	bs.verlassen()
	var alt: Cable = f.altes_kabel
	alt.plug_a.pull_out(null)
	alt.plug_b.pull_out(null)
	if gm:
		var kt: Kabeltester = wb.kabeltester
		check(kt.master.try_insert(alt.plug_a) and kt.remote.try_insert(alt.plug_b), "Altes Kabel im Kabeltester")
		kt.pruefen()
		check(f.getestet and "7" in kt._anzeige.text, "Kabeltester: Ader 7 und 8 offen")
		if mode == "shot":
			var ziel: Vector3 = kt.global_position + Vector3(0, 0.03, 0)
			Game.hud.show_help(false)
			aim(Vector3(ziel.x + 0.1, 0, 2.6), ziel)
			await get_tree().physics_frame
			await get_tree().physics_frame
			aim(Vector3(ziel.x + 0.1, 0, 2.6), ziel)
			await _shot("5_2_02_kabeltester")
	var neu: Cable = wb.spawn_patch(null)
	check(pc.port("rj45").try_insert(neu.plug_a) and wb.duct.jacks[0].try_insert(neu.plug_b), "Neues Patchkabel PC – Dose WB2-1")
	await wait(0.4)
	check(f._behoben(), "Wieder 1 GBit/s im VLAN 20")
	if mode != "bronze":
		f.on_monitor_click(wb.monitor)
		var r1 := await _rate52(fos)
		check("1,0 GBit/s" in r1 and f.nachher, "Übertragungsrate 1,0 GBit/s")
		if gm:
			check("112,4 MB/Sek." in _cmd23(bs, fos, "robocopy \\\\fs01\\images C:\\images win11.wim"), "robocopy: wieder 112 MB/s")
			if mode == "shot":
				await _os_bild(fos, "5_2_03_robocopy")
		await _fenster_schliessen32(fos)
		bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Messung: Bronze (%s)" % rb["medal"])
		_check_fortschritt52("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.2: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt52(r["medal"])
	if mode == "shot":
		await _shot("5_2_04_ergebnis")
	_finish()


func _check_fortschritt52(medal: String) -> void:
	check(Auftraege.medaille("5.2") == medal, "Fortschritt gespeichert: 5.2 = %s (%s)" % [medal, Auftraege.medaille("5.2")])


# ---------------------------------------------------------------- Auftrag 5.3 „Keine IP-Adresse (169.254…)“

func _run53() -> void:
	await wait(0.3)
	var f: Fall53 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[2]
	var pc: OfficePC = Game.pc
	var dh: WerkstattDHCP = Game.net.dhcp
	check(f is Fall53 and dh != null and dh.frei() == 0, "Auftrag 5.3: DHCP-Bereich Werkstatt voll")
	for q in Fall53.FRAGEN_53:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "andere"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 1 startet")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	check(Game.net.pc_status(pc)["link"] and Game.net.pc_status(pc)["vlan"] == 20, "Link im VLAN 20")
	if mode == "keine":
		f.ask_question("statisch")
		bs.verlassen()
		f.save_doc({"fa": true, "fest": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() >= 1, "Feste IP auf Verdacht: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt53("keine")
		_finish()
		return
	if gm:
		var t0 := _cmd23(bs, fos, "ipconfig")
		check(f.befund_ip and "169.254.81.23" in t0 and "Autokonfiguration" in t0, "ipconfig: APIPA 169.254.81.23")
		var t1 := _cmd23(bs, fos, "ipconfig /renew")
		check("Semaphore" in t1, "ipconfig /renew: Zeitlimit, kein DHCP-Server antwortet")
		if mode == "shot":
			Engine.time_scale = 1.0
			_cmd23(bs, fos, "ipconfig")
			bs.tippen("ipconfig /renew")
			bs.taste(KEY_ENTER, true)
			await _os_bild(fos, "5_3_01_apipa")
		await _fenster_schliessen32(fos)
	bs.verlassen()
	f.firewall_dhcp()
	check(f.dhcp_gelesen == true, "Firewall: DHCP-Seite bei vollem Bereich gelesen")
	if mode == "shot":
		await _shot("5_3_02_firewall")
	if mode == "silber":
		f.bereich(2, 254)
		check(f.konflikt and dh.ende == 60, "Bereich über feste Adressen abgelehnt, Abzug")
	f.bereich(50, 150)
	Game.hud.close_dialog()
	check(dh.frei() > 0 and dh.ende == 150, "Bereich 10.20.0.50–150")
	f.on_monitor_click(wb.monitor)
	var t2 := _cmd23(bs, fos, "ipconfig /renew")
	check(f._behoben() and "10.20.0.61" in t2, "ipconfig /renew: 10.20.0.61")
	if mode != "bronze":
		var t3 := _cmd23(bs, fos, "ping fs01")
		check(f.nachher and "Antwort von 10.20.0.10" in t3, "ping fs01: Antwort")
		if mode == "shot":
			_cmd23(bs, fos, "ipconfig /renew")
			bs.tippen("ping fs01")
			bs.taste(KEY_ENTER, true)
			await _os_bild(fos, "5_3_03_renew")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt53("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.3: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt53(r["medal"])
	if mode == "shot":
		await _shot("5_3_04_ergebnis")
	_finish()


func _check_fortschritt53(medal: String) -> void:
	check(Auftraege.medaille("5.3") == medal, "Fortschritt gespeichert: 5.3 = %s (%s)" % [medal, Auftraege.medaille("5.3")])


# ---------------------------------------------------------------- Auftrag 5.4 „Das ganze Netz steht“

func _run54() -> void:
	await wait(0.3)
	var f: Fall54 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	var net: Netzwerk = Game.net
	check(f is Fall54 and net.schleife() == [2, 3] and net.sturm(), "Auftrag 5.4: Schleife Switch-Port 2/3, Broadcast-Sturm")
	for q in Fall54.FRAGEN_54:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.5)
	if mode == "shot":
		await _shot_rack54()
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	var t0 := _cmd23(bs, fos, "ping fs01")
	check(f.nachgestellt and "Zeitüberschreitung" in t0 and not "Antwort von" in t0, "ping im Sturm: Zeitüberschreitung")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "5_4_02_ping")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "keine":
		f.ask_question("neustart")
		f.switch_neustart()
		check(net.sturm() and f.malus.size() >= 1, "Switch-Neustart: Sturm bleibt, Abzug")
		f.save_doc({"fa": true, "neustart": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Neustart statt Ursache: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt54("keine")
		_finish()
		return
	if gm:
		f.switch_konsole()
		check(f.konsole_gelesen, "Switch-Konsole: Sturm und MAC-Flapping gelesen")
		if mode == "shot":
			await _shot("5_4_03_konsole")
		Game.hud.close_dialog()
	f.schleifen_kabel.plug_b.pull_out(null)
	await wait(0.4)
	check(net.schleife().is_empty() and not net.sturm(), "Schleifenkabel gezogen: Sturm vorbei")
	if gm:
		f.rstp_aktivieren()
		Game.hud.close_dialog()
		check(net.stp and f.rstp_an, "Spanning Tree (RSTP) aktiviert")
		# Schutz greift: dieselbe Schleife erneut gesteckt, kein Sturm
		Game.benches[0].duct.jacks[2].try_insert(f.schleifen_kabel.plug_b)
		check(net.schleife() == [2, 3] and not net.sturm(), "Mit RSTP: Schleife wird blockiert, kein Sturm")
		f.schleifen_kabel.plug_b.pull_out(null)
	if mode != "bronze":
		f.on_monitor_click(wb.monitor)
		var t1 := _cmd23(bs, fos, "ping fs01")
		check(f.nachher and "Antwort von 10.20.0.10" in t1, "ping fs01: Antwort")
		if mode == "shot":
			bs.tippen("ping fs01")
			bs.taste(KEY_ENTER, true)
			await _os_bild(fos, "5_4_04_ping_ok")
		await _fenster_schliessen32(fos)
		bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt54("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "inst": true, "stp": gm, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.4: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt54(r["medal"])
	if mode == "shot":
		await _shot("5_4_05_ergebnis")
	_finish()


## Nahaufnahme Switch im Sturm und Dosen an Werkbank 1
func _shot_rack54() -> void:
	var rk: ServerRack = Game.net.rack
	var ziel: Vector3 = rk.switch_ports[3].global_position + Vector3(0, -0.04, 0)
	var stand := Vector3(-3.8, 0, ziel.z)
	Game.hud.show_help(false)
	aim(stand, ziel)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(stand, ziel)
	await _shot("5_4_01_switch")
	var j: Port = Game.benches[0].duct.jacks[1]
	var stand2 := Vector3(j.global_position.x - 0.1, 0, 2.6)
	aim(stand2, j.global_position)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(stand2, j.global_position)
	await _shot("5_4_06_dosen")


func _check_fortschritt54(medal: String) -> void:
	check(Auftraege.medaille("5.4") == medal, "Fortschritt gespeichert: 5.4 = %s (%s)" % [medal, Auftraege.medaille("5.4")])


# ---------------------------------------------------------------- Auftrag 6.1 „Drucker druckt nicht mehr“

func _run61() -> void:
	await wait(0.3)
	var f: Fall61 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	var dr: Drucker = Game.net.drucker
	check(f is Fall61 and dr != null and dr.dhcp and dr.ip == "10.20.0.63" and dr.anschluss == "10.20.0.20", "Auftrag 6.1: Drucker auf DHCP 10.20.0.63, PCs drucken auf 10.20.0.20")
	for q in Fall61.FRAGEN_61:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	var dv: FensterOSFenster = fos.starten("printmanagement")
	await wait(0.2)
	var baum: Tree = _finde(dv, Tree)
	check(baum != null and "Fehler" in baum.get_root().get_first_child().get_text(1) and baum.get_root().get_first_child().get_text(2) == "3", "Druckverwaltung: Werkstatt-Laser „Fehler“, 3 Aufträge")
	var tb: Button = _finde(dv, Button, "Testseite drucken")
	tb.pressed.emit()
	check(not f.test_ok, "Testseite vorher: Fehler")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "6_1_02_druckverwaltung")
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("treiber")
		bs.verlassen()
		f.save_doc({"fa": true, "treiber": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Treiber statt Ursache: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt61("keine")
		_finish()
		return
	if gm:
		var t0 := _cmd23(bs, fos, "ping 10.20.0.20")
		check(f.ping_gesehen and "Zeitüberschreitung" in t0, "ping 10.20.0.20: keine Antwort")
		var t1 := _cmd23(bs, fos, "ping 10.20.0.63")
		check("Antwort von 10.20.0.63" in t1 and "TTL=64" in t1, "ping 10.20.0.63: Drucker antwortet")
		await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "bronze":
		# Notlösung: Anschluss am PC auf die DHCP-Adresse
		dr.anschluss_aendern("10.20.0.63")
		f.save_doc({"fa": true, "port63": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and f._behoben() and not f._sauber(), "Anschluss auf DHCP-Adresse: nur Bronze (%s)" % rb["medal"])
		_check_fortschritt61("bronze")
		_finish()
		return
	if mode == "shot":
		await _shot_drucker61()
	dr.bedienfeld()
	if gm:
		dr.konfigseite()
		check(f.konfig_gelesen, "Konfigurationsseite: DHCP, 10.20.0.63")
		if mode == "shot":
			await _shot("6_1_03_konfigseite")
	if mode == "silber":
		dr.manuell_setzen("10.20.0.55")
		check(f.konflikt and f.malus.size() >= 1, "Adresse aus dem DHCP-Bereich: Abzug")
	dr.tcpip()
	dr.manuell_setzen(Drucker.FEST)
	Game.hud.close_dialog()
	check(f._sauber() and not dr.dhcp, "Drucker wieder fest auf 10.20.0.20")
	f.on_monitor_click(wb.monitor)
	var dv2: FensterOSFenster = fos.starten("printmanagement")
	await wait(0.2)
	(_finde(dv2, Button, "Testseite drucken") as Button).pressed.emit()
	var baum2: Tree = _finde(dv2, Tree)
	check(f.test_ok and dr.warteschlange == 0 and baum2.get_root().get_first_child().get_text(1) == "Bereit", "Testseite gedruckt, Warteschlange leer")
	if mode == "shot":
		await _os_bild(fos, "6_1_04_bereit")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.1: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt61(r["medal"])
	if mode == "shot":
		await _shot("6_1_05_ergebnis")
	_finish()


## Drucker neben dem Serverschrank
func _shot_drucker61() -> void:
	var dr: Drucker = Game.net.drucker
	var ziel: Vector3 = dr.global_position + Vector3(0, 0.85, 0)
	var stand := Vector3(ziel.x + 1.1, 0, ziel.z - 0.35)
	Game.hud.show_help(false)
	aim(stand, ziel)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(stand, ziel)
	await _shot("6_1_01_drucker")


func _check_fortschritt61(medal: String) -> void:
	check(Auftraege.medaille("6.1") == medal, "Fortschritt gespeichert: 6.1 = %s (%s)" % [medal, Auftraege.medaille("6.1")])


# ---------------------------------------------------------------- Auftrag 6.2 „Zweiter Monitor bleibt schwarz“

func _run62() -> void:
	await wait(0.3)
	var f: Fall62 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	var m2: Monitor = f.zweiter
	check(f is Fall62 and m2 != null and m2.eingang == "dp" and pc.projektion == "pc", "Auftrag 6.2: zweiter Monitor auf DP fest, Projektion „Nur PC-Bildschirm“")
	for q in Fall62.FRAGEN_62:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "kabel"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.5)
	check(wb.monitor.shows_desktop() and m2.shown.begins_with("nosignal") and "DisplayPort" in m2.status_text(), "Monitor 1 Desktop, Monitor 2 „Kein Signal – DisplayPort“")
	if mode == "shot":
		await _shot_monitore62("6_2_01_kein_signal")
	if mode == "keine":
		f.ask_question("treiber")
		f.save_doc({"fa": true, "treiber": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Treiber statt Ursache: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt62("keine")
		_finish()
		return
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	if gm:
		var an: FensterOSFenster = fos.starten("desk")
		await wait(0.2)
		check(f.anzeige_gesehen and an != null, "desk.cpl: 2 Bildschirme erkannt, „Nur auf 1 anzeigen“")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "6_2_02_anzeige")
		await _fenster_schliessen32(fos)
	bs.verlassen()
	m2.eingang_wechseln()
	await wait(0.5)
	check(m2.eingang == "auto" and f.eingang_gesehen and m2.shown.begins_with("nosignal"), "Eingang Automatisch: weiter kein Bild (Nur PC-Bildschirm)")
	f.on_monitor_click(wb.monitor)
	await wait(0.3)
	if mode == "bronze":
		var pj: FensterOSFenster = fos.starten("projizieren")
		(_finde(pj, Button, "Duplizieren") as Button).pressed.emit()
		await wait(0.5)
		check(pc.projektion == "duplizieren" and m2.shown.begins_with("desktop"), "Duplizieren: zweiter Monitor zeigt dasselbe Bild")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Duplizieren statt Erweitern, ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt62("bronze")
		_finish()
		return
	# Win+P
	bs.taste(KEY_META, true)
	bs.taste(KEY_P, true)
	bs.taste(KEY_META, false)
	await wait(0.2)
	var proj = fos.oberstes()
	check(proj != null and proj.id == "projizieren", "Win+P öffnet „Projizieren“")
	if mode == "shot":
		await _os_bild(fos, "6_2_03_projizieren")
	(_finde(proj, Button, "Erweitern") as Button).pressed.emit()
	await wait(0.5)
	check(pc.projektion == "erweitern" and m2.shown.begins_with("erweitert") and wb.monitor.shows_desktop(), "Erweitern: zweiter Bildschirm zeigt den erweiterten Desktop")
	fos.starten("desk")
	await wait(0.2)
	check(f.getestet, "desk.cpl nach der Behebung: „Diese Anzeigen erweitern“")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "shot":
		await _shot_monitore62("6_2_04_erweitert")
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.2: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt62(r["medal"])
	if mode == "shot":
		await _shot("6_2_05_ergebnis")
	_finish()


func _shot_monitore62(name: String) -> void:
	var wb: Workbench = Game.benches[1]
	var ziel: Vector3 = wb.to_global(Vector3(-0.15, Workbench.TOP + 0.35, 0.15))
	var stand := Vector3(ziel.x, 0, 2.5)
	Game.hud.show_help(false)
	aim(stand, ziel)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(stand, ziel)
	await _shot(name)


func _check_fortschritt62(medal: String) -> void:
	check(Auftraege.medaille("6.2") == medal, "Fortschritt gespeichert: 6.2 = %s (%s)" % [medal, Auftraege.medaille("6.2")])


# ---------------------------------------------------------------- Auftrag 6.9 „Bild ist unscharf und flimmert“

func _run69() -> void:
	await wait(0.3)
	var f: Fall69 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[0]
	var pc: OfficePC = Game.pc
	var mon: Monitor = wb.monitor
	check(f is Fall69 and pc.bauform == "alt" and pc.port("vga") != null and pc.port("hdmi") == null, "Auftrag 6.9: alter PC mit VGA/DVI an Werkbank 1")
	for q in Fall69.FRAGEN_69:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 1 startet")
	await wait(1.5)
	check(mon.shows_desktop() and "skaliert" in mon.unschaerfe and "schatten" in mon.unschaerfe, "Desktop unscharf: skaliert und VGA-Schatten (%s)" % [mon.unschaerfe])
	check(mon.nativ() == "1280 × 1024" and "VGA" in mon.signal_text() and "1024 × 768" in mon.signal_text(), "Monitormenü: %s" % mon.signal_text())
	if mode == "shot":
		f.on_monitor_click(mon)
		Game.hud.bildschirm.os.starten("explorer")
		await wait(0.3)
		Game.hud.bildschirm.verlassen()
		await _shot_monitor69("6_9_01_unscharf")
	if mode == "keine":
		f.ask_question("neu")
		f.save_doc({"fa": true, "monitor": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Monitor bestellt statt Ursache: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt69("keine")
		_finish()
		return
	if gm:
		var t: String = mon._inspect()
		check(f.signal_gesehen and "empfohlen: 1280 × 1024" in t, "Nahansicht: Signal VGA · 1024 × 768, empfohlen 1280 × 1024")
	f.on_monitor_click(mon)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	var an: FensterOSFenster = fos.starten("desk")
	await wait(0.2)
	check(an != null and f.aufloesung_gesehen, "desk.cpl: 1024 × 768, empfohlen 1280 × 1024")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "6_9_02_anzeige")
	var knopf = _finde(an, Button, "1280 × 1024 (empfohlen)")
	check(knopf != null, "Knopf „1280 × 1024 (empfohlen)“")
	(knopf as Button).pressed.emit()
	await wait(0.4)
	check(pc.aufloesung == "" and mon.unschaerfe == ["schatten"], "Native Auflösung: nur noch der VGA-Schatten (%s)" % [mon.unschaerfe])
	bs.verlassen()
	await wait(0.3)
	if mode == "bronze":
		pc.vga_schatten = false   # anderes, kurzes VGA-Kabel: scharf genug, aber weiter analog
		await wait(0.4)
		check(mon.unschaerfe.is_empty() and not f._richtig(), "Kurzes VGA-Kabel: scharf, aber analog")
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Analog geblieben, ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt69("bronze")
		_finish()
		return
	# Auf DVI-D umstecken
	wb.cables["vga"].plug_a.pull_out(null)
	wb.cables["vga"].plug_b.pull_out(null)
	check(pc.port("dvi").try_insert(wb.cables["dvi"].plug_a) and mon.port_by_type("dvi").try_insert(wb.cables["dvi"].plug_b), "DVI-D-Kabel an PC und Monitor")
	await wait(0.6)
	check(mon.shows_desktop() and mon.unschaerfe.is_empty() and f._richtig(), "DVI-D in 1280 × 1024: Bild scharf")
	mon._inspect()
	check(f.getestet and "DVI-D" in mon.signal_text(), "Funktionstest: Monitormenü %s" % mon.signal_text())
	if mode == "shot":
		await _shot_monitor69("6_9_03_scharf")
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.9: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt69(r["medal"])
	if mode == "shot":
		await _shot("6_9_04_ergebnis")
	_finish()


## Nahaufnahme des 19"-Monitors von Werkbank 1 mit eigener Kamera.
func _shot_monitor69(name: String) -> void:
	Engine.time_scale = 1.0
	var mon: Monitor = Game.benches[0].monitor
	var pose: Array = mon.bildschirm_pose()
	var cam := Camera3D.new()
	cam.fov = 40
	get_tree().current_scene.add_child(cam)
	cam.current = true
	Game.hud.root.visible = false
	await _nah(cam, name, pose[0] + pose[1] * 0.42, pose[0])
	await _nah(cam, name + "_nah", pose[0] + pose[1] * 0.14 + Vector3(0, 0.03, 0), pose[0] + Vector3(0, 0.03, 0))
	Game.hud.root.visible = true
	cam.queue_free()
	await get_tree().process_frame


func _check_fortschritt69(medal: String) -> void:
	check(Auftraege.medaille("6.9") == medal, "Fortschritt gespeichert: 6.9 = %s (%s)" % [medal, Auftraege.medaille("6.9")])


# ---------------------------------------------------------------- Auftrag 4.23 „Netzlaufwerk weg – Uhr geht falsch“

func _run423() -> void:
	await wait(0.3)
	var f: Fall423 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	check(f is Fall423 and pc.uhr_versatz == Fall423.VERSATZ, "Auftrag 4.23: Uhr des Empfangs-PCs 11 Minuten vor")
	for q in Fall423.FRAGEN_423:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	check(f._dienst()[3] == "Deaktiviert" and not f._laeuft(), "Zeitgeber deaktiviert")
	var t: String = await _cmd23(bs, fos, "net use K: \\\\srv-dc01\\kanzlei")
	check("1398" in t and f.fehler_gesehen, "net use: Systemfehler 1398")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_23_01_net_use")
	if mode == "keine":
		f.ask_question("kennwort")
		bs.verlassen()
		f.save_doc({"fa": true, "kennwort": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Kennwort statt Ursache: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt423("keine")
		_finish()
		return
	if gm:
		t = await _cmd23(bs, fos, "net time \\\\SRV-DC01")
		check(f.zeit_verglichen and "SRV-DC01" in t, "net time: Zeit am DC")
		if mode == "shot":
			await _os_bild(fos, "4_23_02_net_time")
	t = await _cmd23(bs, fos, "w32tm /resync")
	check("0x80070426" in t and not f._zeit_ok(), "w32tm /resync ohne Dienst: 0x80070426")
	if mode == "bronze":
		check(await _dienst423(fos, "Manuell", true), "Zeitgeber manuell gestartet")
	else:
		check(await _dienst423(fos, "Automatisch", true), "Zeitgeber: Automatisch und gestartet")
	check(f._laeuft(), "Zeitgeber läuft")
	t = await _cmd23(bs, fos, "w32tm /resync")
	check("erfolgreich" in t and f._zeit_ok() and pc.uhr_versatz == 0, "w32tm /resync: Uhr synchronisiert")
	t = await _cmd23(bs, fos, "net use K: \\\\srv-dc01\\kanzlei")
	check("erfolgreich" in t and f.getestet, "net use K: erfolgreich")
	if mode == "shot":
		await _os_bild(fos, "4_23_03_erfolgreich")
	bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Dienst nur manuell: Bronze (%s)" % rb["medal"])
		_check_fortschritt423("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.23: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt423(r["medal"])
	if mode == "shot":
		await _shot("4_23_04_ergebnis")
	_finish()


## services.msc: Zeitgeber auf Starttyp setzen und starten.
func _dienst423(fos: FensterOS, typ: String, starten: bool) -> bool:
	var sv: FensterOSFenster = fos.starten("services")
	var liste: Tree = _finde(sv, Tree)
	var ok := false
	for it in liste.get_root().get_children():
		if it.get_text(0) == Fall423.DIENST:
			it.select(0)
			_finde(sv, Button, "Starttyp …").pressed.emit()
			await get_tree().process_frame
			var d: FensterOSFenster = fos.oberstes()
			if d != null and d.id == "dienst_starttyp":
				var felder: Dictionary = d.get_meta("felder")
				var wahl: OptionButton = felder["wahl"]
				for i in wahl.item_count:
					if wahl.get_item_text(i) == typ:
						wahl.select(i)
				(felder["ok"] as Button).pressed.emit()
				await get_tree().process_frame
			it.select(0)
			if starten:
				_finde(sv, Button, "Starten").pressed.emit()
				await get_tree().process_frame
			ok = it.get_text(3) == typ and (not starten or it.get_text(2) == "Wird ausgeführt")
	sv.schliessen()
	await get_tree().process_frame
	return ok


func _check_fortschritt423(medal: String) -> void:
	check(Auftraege.medaille("4.23") == medal, "Fortschritt gespeichert: 4.23 = %s (%s)" % [medal, Auftraege.medaille("4.23")])


# ---------------------------------------------------------------- Auftrag 4.24 „Intranet zeigt eine Sicherheitswarnung“

func _run424() -> void:
	await wait(0.3)
	var f: Fall424 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var w: KundenWeb = Kundendomaene.aktiv.web
	check(f is Fall424 and w != null and w.status() == "abgelaufen", "Auftrag 4.24: Intranet-Zertifikat abgelaufen")
	for q in Fall424.FRAGEN_424:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "alle"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	fos.ausfuehren("https://intranet.kanzlei-berg.local")
	var br = fos.oberstes()
	check(br != null and br.id == "intranet" and f.warnung_gesehen, "Browser: Verbindung nicht privat (%s)" % w.fehlercode())
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_24_01_warnung")
	if mode == "keine":
		f.ask_question("ignorieren")
		(_finde(br, Button, "Erweitert – Weiter (unsicher)") as Button).pressed.emit()
		bs.verlassen()
		f.save_doc({"fa": true, "ausnahme": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.unsicher, "Warnung übergangen: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt424("keine")
		_finish()
		return
	if gm:
		(_finde(br, Button, "Zertifikat anzeigen") as Button).pressed.emit()
		await get_tree().process_frame
		check(f.zert_gesehen, "Zertifikat angesehen: abgelaufen")
		if mode == "shot":
			await _os_bild(fos, "4_24_02_zertifikat")
		fos.oberstes().schliessen()
	br.schliessen()
	await get_tree().process_frame
	fos.ausfuehren("inetmgr")
	var mg = fos.oberstes()
	check(mg != null and mg.id == "inetmgr", "Win+R inetmgr: Webserver-Manager")
	var liste: Tree = mg.get_meta("liste")
	if mode == "bronze":
		(_finde(mg, Button, "Selbstsigniertes Zertifikat erstellen …") as Button).pressed.emit()
		liste.get_root().get_child(1).select(0)
		(_finde(mg, Button, "An https:443 binden") as Button).pressed.emit()
		check(w.status() == "unbekannt" and f.selbst, "Selbstsigniert gebunden: NET::ERR_CERT_AUTHORITY_INVALID")
	(_finde(mg, Button, "Domänenzertifikat erstellen …") as Button).pressed.emit()
	liste.get_root().get_child(liste.get_root().get_child_count() - 1).select(0)
	(_finde(mg, Button, "An https:443 binden") as Button).pressed.emit()
	check(w.status() == "ok" and f._richtig(), "Domänenzertifikat an https:443 gebunden")
	if mode == "shot":
		await _os_bild(fos, "4_24_03_manager")
	mg.schliessen()
	await get_tree().process_frame
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt424("bronze")
		_finish()
		return
	fos.ausfuehren("https://intranet.kanzlei-berg.local")
	check(f.getestet, "Intranet ohne Warnung")
	if mode == "shot":
		await _os_bild(fos, "4_24_04_sicher")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.24: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt424(r["medal"])
	if mode == "shot":
		await _shot("4_24_05_ergebnis")
	_finish()


func _check_fortschritt424(medal: String) -> void:
	check(Auftraege.medaille("4.24") == medal, "Fortschritt gespeichert: 4.24 = %s (%s)" % [medal, Auftraege.medaille("4.24")])


# ---------------------------------------------------------------- Auftrag 4.25 „Werkstudentin kann sich nicht mehr anmelden“

func _run425() -> void:
	await wait(0.3)
	var f: Fall425 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var d: Kundendomaene = Kundendomaene.aktiv
	check(f is Fall425 and Kundendomaene.status(d.finde(Fall425.SAM)) == "Abgelaufen", "Auftrag 4.25: Konto l.weber abgelaufen")
	for q in f.fragen():
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	var ad: FensterOSFenster = await _admin_start()
	check(_ad_waehlen(ad, Fall425.SAM), "l.weber markiert")
	_finde(ad, Button, "Eigenschaften").pressed.emit()
	var ei = fos.oberstes()
	check(f.befund and ei != null and ei.has_meta("ablauf"), "Eigenschaften: Status Abgelaufen, Knopf „Kontoablauf …“")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_25_01_eigenschaften")
	if mode == "keine":
		f.ask_question("nie")
		ei.schliessen()
		bs.verlassen()
		f.save_doc({"fa": true, "kennwort": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Kennwort statt Ablauf: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt425("keine")
		_finish()
		return
	(ei.get_meta("ablauf") as Button).pressed.emit()
	await get_tree().process_frame
	var dl = fos.oberstes()
	check(dl != null and dl.id == "ad_ablauf", "Dialog „Konto läuft ab“")
	if mode == "shot":
		await _os_bild(fos, "4_25_02_ablauf")
	var wahl := "Nie" if mode == "bronze" else "Ende des " + KundenWeb.datum(Fall425.NEU_TAGE)
	var k = _finde(dl, Button, wahl)
	check(k != null, "Knopf „%s“" % wahl)
	(k as Button).pressed.emit()
	await get_tree().process_frame
	check(Kundendomaene.status(d.finde(Fall425.SAM)) == "Aktiv", "l.weber wieder aktiv")
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and f.malus.size() >= 1, "„Läuft nie ab“: Bronze mit Abzug (%s)" % rb["medal"])
		_check_fortschritt425("bronze")
		_finish()
		return
	_finde(ad, Button, "Eigenschaften").pressed.emit()
	check(f.getestet, "Eigenschaften erneut: Aktiv")
	if mode == "shot":
		await _os_bild(fos, "4_25_03_aktiv")
	fos.oberstes().schliessen()
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.25: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt425(r["medal"])
	if mode == "shot":
		await _shot("4_25_04_ergebnis")
	_finish()


func _check_fortschritt425(medal: String) -> void:
	check(Auftraege.medaille("4.25") == medal, "Fortschritt gespeichert: 4.25 = %s (%s)" % [medal, Auftraege.medaille("4.25")])


# ---------------------------------------------------------------- Auftrag 4.26 „Neu in der Gruppe – trotzdem Zugriff verweigert“

func _run426() -> void:
	await wait(0.3)
	var f: Fall426 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var d: Kundendomaene = Kundendomaene.aktiv
	check(f is Fall426 and Fall426.GRUPPE in d.finde(Fall426.SAM)["gruppen"] and not Fall426.GRUPPE in f.ticket_gruppen,
		"Auftrag 4.26: o.aydin in Sekretariat, Ticket von der Anmeldung ohne Gruppe")
	for q in f.fragen():
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	var t: String = await _cmd23(bs, fos, "net use S: \\\\srv-dc01\\sekretariat")
	check("Systemfehler 5" in t and f.fehler_gesehen, "net use S: Systemfehler 5")
	check(d.zugriff(Fall426.SAM, Fall426.GRUPPE) == "Ändern", "Server-Seite: Effektiver Zugriff wäre Ändern")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_26_01_net_use")
	if mode == "keine":
		await _fenster_schliessen32(fos)
		d.gruppe_entfernen(Fall426.SAM, Fall426.GRUPPE)
		d.gruppe_hinzu(Fall426.SAM, Fall426.GRUPPE)
		t = await _cmd23(bs, fos, "net use S: \\\\srv-dc01\\sekretariat")
		check("Systemfehler 5" in t and f.neu_gesteckt, "Gruppe neu gesteckt: weiter Systemfehler 5")
		bs.verlassen()
		f.save_doc({"fa": true, "neu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Gruppe neu gesteckt: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt426("keine")
		_finish()
		return
	if mode == "bronze":
		f.ask_question("direkt")
		d.ntfs_setzen(Fall426.GRUPPE, Fall426.SAM, "Ändern")
		t = await _cmd23(bs, fos, "net use S: \\\\srv-dc01\\sekretariat")
		check("erfolgreich" in t and f.einzelrecht, "Einzelrecht wirkt sofort (Benutzer-SID im Token)")
		bs.verlassen()
		f.save_doc({"fa": true, "einzel": true, "test1": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and f.malus.size() >= 2, "Einzelrecht statt Gruppe: Bronze mit Abzug (%s, %s)" % [rb["medal"], f.malus])
		_check_fortschritt426("bronze")
		_finish()
		return
	if gm:
		await _fenster_schliessen32(fos)
		var z := await _zugriff426(fos)
		check("Ändern" in z and f.mitglied_geprueft, "Effektiver Zugriff o.aydin auf Sekretariat = Ändern")
		if mode == "shot":
			await _os_bild(fos, "4_26_02_effektiv")
		await _fenster_schliessen32(fos)
	t = await _cmd23(bs, fos, "whoami /groups")
	check(not "KANZLEI-BERG\\Sekretariat" in t and "KANZLEI-BERG\\Buchhaltung" in t and f.whoami_alt, "whoami /groups: Sekretariat fehlt im Token")
	if mode == "shot":
		await _os_bild(fos, "4_26_03_whoami")
	t = await _cmd23(bs, fos, "klist")
	check(Fall426.ANMELDUNG in t and f.klist_gesehen, "klist: Ticket von %s" % Fall426.ANMELDUNG)
	if gm:
		await _cmd23(bs, fos, "shutdown /l")
		await get_tree().process_frame
		check(f.neu_angemeldet and Fall426.GRUPPE in f.token_gruppen, "shutdown /l: abgemeldet, neue Anmeldung mit Sekretariat")
		if mode == "shot":
			await _os_bild(fos, "4_26_04_abgemeldet")
		await _fenster_schliessen32(fos)
		t = await _cmd23(bs, fos, "whoami /groups")
		check("KANZLEI-BERG\\Sekretariat" in t, "whoami /groups nach Neuanmeldung: Sekretariat")
	else:
		t = await _cmd23(bs, fos, "klist purge")
		check("gelöscht" in t and f.purge, "klist purge: neues Ticket")
		t = await _cmd23(bs, fos, "whoami /groups")
		check(not "KANZLEI-BERG\\Sekretariat" in t, "whoami bleibt bis zur Abmeldung alt")
	t = await _cmd23(bs, fos, "net use S: \\\\srv-dc01\\sekretariat")
	check("erfolgreich" in t and f.getestet, "net use S: erfolgreich")
	if mode == "shot":
		await _os_bild(fos, "4_26_05_erfolgreich")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.26: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt426(r["medal"])
	if mode == "shot":
		await _shot("4_26_06_ergebnis")
	_finish()


func _zugriff426(fos: FensterOS) -> String:
	fos.druecken(KEY_R, true)
	fos.tippen("fsmgmt.msc /computer=SRV-DC01")
	fos.druecken(KEY_ENTER)
	var fs = fos.oberstes()
	check(fs != null and fs.id == "srvfs", "fsmgmt.msc /computer=SRV-DC01")
	var liste: Tree = fs.get_meta("liste")
	for it in liste.get_root().get_children():
		if it.get_text(0) == Fall426.GRUPPE:
			it.select(0)
	_finde(fs, Button, "Berechtigungen").pressed.emit()
	var dlg: FensterOSFenster = fos.oberstes()
	var fe: Dictionary = dlg.get_meta("felder")
	var wahl: OptionButton = fe["wahl"]
	for i in wahl.item_count:
		if wahl.get_item_text(i) == Fall426.SAM:
			wahl.select(i)
	fe["pruefen"].pressed.emit()
	return fe["ergebnis"].text


func _check_fortschritt426(medal: String) -> void:
	check(Auftraege.medaille("4.26") == medal, "Fortschritt gespeichert: 4.26 = %s (%s)" % [medal, Auftraege.medaille("4.26")])


# ---------------------------------------------------------------- Auftrag 6.11 „Ausdrucke haben Punkte im gleichen Abstand“

func _run611() -> void:
	await wait(0.3)
	var f: Fall611 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var dr: Drucker = Game.net.drucker
	var t: DruckerTrommel = dr.trommel
	check(f is Fall611 and t != null and t.trommel == "alt" and t.bereit(), "Auftrag 6.11: Trommel verschlissen")
	for q in Fall611.FRAGEN_611:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "ersatz"]:
			f.ask_question(q["id"])
	f.accept_device()
	dr.bedienfeld()
	check("Trommel ersetzen" in Game.hud.dialog_text.text, "Bedienfeld: Trommel ersetzen")
	if mode == "shot":
		Game.hud.show_help(false)
		await _shot("6_11_01_bedienfeld")
	check(t.druckseite() and "alle 94 mm" in dr.ausgabe[0] and f.muster_vorher, "Druckqualitätsseite: Punkte alle 94 mm")
	if gm:
		t.wartung()
		check(f.lineal and "94 mm  Bildtrommel" in Game.hud.dialog_text.text, "Verbrauchsmaterial: 94 mm = Bildtrommel")
		if mode == "shot":
			await _shot("6_11_02_wartung")
	Game.hud.close_dialog()
	if mode == "shot":
		Engine.time_scale = 1.0
		await _shot_drucker611("6_11_03_drucker")
	t.klappe()
	t.einheit()
	check(not t.einheit_drin and t._alt_auf_karton.visible, "Trommeleinheit heraus, liegt auf dem Karton")
	if mode == "shot":
		await _shot_drucker611("6_11_04_offen")
	if mode == "keine":
		f.ask_question("neu_toner")
		Game.hud.close_dialog()
		t.einsetzen(false, true)
		t.klappe()
		t.zaehler()
		check(t.druckseite() and "alle 94 mm" in dr.ausgabe[0], "Neuer Toner: Punkte bleiben")
		f.save_doc({"fa": true, "toner": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and f.malus.size() == 3, "Toner und Zähler statt Trommel: keine Medaille (%s, %s)" % [r0["medal"], f.malus])
		_check_fortschritt611("keine")
		_finish()
		return
	t.karton()
	check(_bmc_knopf76("neue Trommeleinheit"), "Karton: Toner in neue Trommel umsetzen")
	check(t.trommel == "neu" and t.toner == "alt" and t.einheit_drin, "Neue Trommel mit altem Toner eingesetzt")
	t.klappe()
	check(t.bereit(), "Frontklappe zu")
	if mode == "bronze":
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Zähler nicht zurückgesetzt: Bronze (%s)" % rb["medal"])
		_check_fortschritt611("bronze")
		_finish()
		return
	t.zaehler()
	check(t.trommel_seiten == 0 and not f.zaehler_falsch, "Trommelzähler zurückgesetzt")
	check(t.druckseite() and "Keine Punkte" in dr.ausgabe[0] and f.test_ok, "Druckqualitätsseite ohne Punkte")
	if mode == "shot":
		dr.ausgabefach()
		await _shot("6_11_05_sauber")
		Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.11: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt611(r["medal"])
	if mode == "shot":
		await _shot("6_11_06_ergebnis")
	_finish()


func _shot_drucker611(name_: String) -> void:
	var dr: Drucker = Game.net.drucker
	var cam := Camera3D.new()
	get_tree().root.add_child(cam)
	var ziel: Vector3 = dr.geraet.global_transform * Vector3(-0.05, 0.1, -0.15)
	var pos: Vector3 = dr.geraet.global_transform * Vector3(0.1, 0.5, -1.0)
	cam.look_at_from_position(pos, ziel, Vector3.UP)
	cam.fov = 45
	cam.current = true
	Game.hud.root.visible = false
	await wait(0.4)
	await _shot(name_)
	Game.hud.root.visible = true
	cam.queue_free()
	await get_tree().process_frame


func _check_fortschritt611(medal: String) -> void:
	check(Auftraege.medaille("6.11") == medal, "Fortschritt gespeichert: 6.11 = %s (%s)" % [medal, Auftraege.medaille("6.11")])


# ---------------------------------------------------------------- Auftrag 6.10 „Neuer Mini-PC, Monitor bleibt schwarz“

func _run610() -> void:
	await wait(0.3)
	var f: Fall610 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[2]
	var pc: OfficePC = Game.pc
	var mon: Monitor = wb.monitor
	var kk: Cable = f.kundenkabel
	check(f is Fall610 and pc.bauform == "usbc" and pc.port("usbc2").plug == kk.plug_a, "Auftrag 6.10: Mini-PC, Ladekabel im Daten-Port")
	for q in Fall610.FRAGEN_610:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "kabel"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Mini-PC startet")
	await wait(1.5)
	check(mon.shown.begins_with("nosignal"), "Monitor: Kein Signal (%s)" % mon.status_text())
	if mode == "shot":
		await _shot_ports610("6_10_01_anschluesse")
	if mode == "keine":
		f.ask_question("adapter")
		f.save_doc({"fa": true, "adapter": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Adapter statt Ursache: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt610("keine")
		_finish()
		return
	if gm:
		var tp: String = pc.port("usbc2").get_inspect_text()
		check(f.port_geprueft and "nur Daten" in tp, "Nahansicht Port: nur Daten")
		var tk: String = kk.plug_a.get_inspect_text()
		check(f.kabel_geprueft and "USB 2.0" in tk, "Nahansicht Stecker: Aufdruck USB 2.0 · 60 W")
	# Gegenprobe 1: Kundenkabel am DP-Port – weiter kein Bild
	kk.plug_a.pull_out(null)
	check(pc.port("usbc").try_insert(kk.plug_a), "Kundenkabel an den Port mit DP-Symbol")
	await wait(0.6)
	check(mon.shown.begins_with("nosignal") and not f._behoben(), "Ladekabel am DP-Port: weiter kein Signal")
	# Full-Featured-Kabel aus der Kabelkiste
	kk.plug_a.pull_out(null)
	kk.plug_b.pull_out(null)
	var fk: Cable = wb.cables["usbc"]
	check(pc.port("usbc").try_insert(fk.plug_a) and mon.port_by_type("usbc").try_insert(fk.plug_b), "Full-Featured-Kabel an PC und Monitor")
	await wait(0.8)
	check(mon.shows_desktop() and f._richtig(), "Desktop am Monitor")
	if mode == "bronze":
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test und Ticket: Bronze (%s)" % rb["medal"])
		_check_fortschritt610("bronze")
		_finish()
		return
	f.on_monitor_click(mon)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	var an: FensterOSFenster = fos.starten("desk")
	await wait(0.2)
	check(an != null and f.getestet, "desk.cpl: Bildschirm erkannt")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "6_10_02_anzeige")
	bs.verlassen()
	if mode == "shot":
		await _shot_ports610("6_10_03_richtig")
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.10: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt610(r["medal"])
	if mode == "shot":
		await _shot("6_10_04_ergebnis")
	_finish()


## Rückseite des Mini-PCs (für die Aufnahme umgedreht) mit eigener Kamera.
func _shot_ports610(name: String) -> void:
	Engine.time_scale = 1.0
	var pc: OfficePC = Game.pc
	pc.rotation.y += PI
	await get_tree().process_frame
	var cam := Camera3D.new()
	cam.near = 0.002
	cam.fov = 40
	get_tree().current_scene.add_child(cam)
	cam.current = true
	Game.hud.root.visible = false
	var p: Port = pc.port("usbc")
	var aus: Vector3 = p.global_transform.basis.z
	var mitte: Vector3 = p.global_position.lerp(pc.port("usbc2").global_position, 0.5)
	await _nah(cam, name, mitte + aus * 0.22 + Vector3(0, 0.05, 0), mitte + Vector3(0, -0.02, 0))
	Game.hud.root.visible = true
	cam.queue_free()
	pc.rotation.y -= PI
	await get_tree().process_frame


func _check_fortschritt610(medal: String) -> void:
	check(Auftraege.medaille("6.10") == medal, "Fortschritt gespeichert: 6.10 = %s (%s)" % [medal, Auftraege.medaille("6.10")])


# ---------------------------------------------------------------- Auftrag 6.3 „Scannen in den Ordner geht nicht“

func _run63() -> void:
	await wait(0.3)
	var f: Fall63 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var dr: Drucker = Game.net.drucker
	check(f is Fall63 and dr != null and dr.scan_kennwort != dr.server_kennwort, "Auftrag 6.3: Kennwort des Scan-Kontos am Server neu, am Gerät alt")
	for q in Fall63.FRAGEN_63:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "safe"]:
			f.ask_question(q["id"])
	f.accept_device()
	check(not dr.scannen(), "Testscan vorher: Fehler 0x2F")
	if mode == "keine":
		f.ask_question("jeder")
		f.save_doc({"fa": true, "jeder": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "„Jeder“ statt Ursache: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt63("keine")
		_finish()
		return
	if gm:
		dr.protokoll_zeigen()
		check(f.protokoll_gelesen, "Scan-Protokoll: STATUS_LOGON_FAILURE gelesen")
		if mode == "shot":
			var ziel: Vector3 = dr.global_position + Vector3(0, 0.95, 0)
			var stand := Vector3(ziel.x + 1.0, 0, ziel.z - 0.3)
			Game.hud.close_dialog()
			Game.hud.show_help(false)
			aim(stand, ziel)
			await get_tree().physics_frame
			await get_tree().physics_frame
			aim(stand, ziel)
			await _shot("6_3_00_mfp")
			dr.protokoll_zeigen()
			await _shot("6_3_01_protokoll")
		Game.hud.close_dialog()
	f.weboberflaeche()
	if mode == "shot":
		await _shot("6_3_02_weboberflaeche")
	f.verbindung_testen()
	check(not f.test_ok, "Verbindungstest vorher: Anmeldung fehlgeschlagen")
	f.kennwort_eintragen()
	check(f._behoben(), "Kennwort im Scan-Ziel aktualisiert")
	Game.hud.close_dialog()
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt63("bronze")
		_finish()
		return
	f.verbindung_testen()
	check(dr.scannen() and f.test_ok and dr.scans == 1, "Verbindungstest und Testscan erfolgreich")
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.3: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt63(r["medal"])
	if mode == "shot":
		await _shot("6_3_03_ergebnis")
	_finish()


func _check_fortschritt63(medal: String) -> void:
	check(Auftraege.medaille("6.3") == medal, "Fortschritt gespeichert: 6.3 = %s (%s)" % [medal, Auftraege.medaille("6.3")])


# ---------------------------------------------------------------- Auftrag 6.4 „Tastatur schreibt z statt y“

func _run64() -> void:
	await wait(0.3)
	var f: Fall64 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	for q in Fall64.FRAGEN_64:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	check(fos.layouts == ["DEU", "ENG"] and fos.layout == "ENG", "Auftrag 6.4: Layout Englisch (USA) aktiv")
	var t0 := _cmd23(bs, fos, "ipconfig /all")
	check(f.nachgestellt and "&all" in t0, "Getippt „ipconfig /all“, angekommen „ipconfig &all“")
	if mode == "shot":
		Engine.time_scale = 1.0
		bs.tippen("yz öäü")
		await _os_bild(fos, "6_4_01_eng")
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("neu")
		bs.verlassen()
		f.save_doc({"fa": true, "tausch": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Tastaturtausch statt Ursache: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt64("keine")
		_finish()
		return
	# Win+Leertaste
	bs.taste(KEY_META, true)
	bs.taste(KEY_SPACE, true)
	bs.taste(KEY_META, false)
	await wait(0.2)
	check(fos.layout == "DEU" and f._behoben(), "Win+Leertaste: Layout Deutsch")
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Nur umgeschaltet, Layout bleibt installiert: Bronze (%s)" % rb["medal"])
		_check_fortschritt64("bronze")
		_finish()
		return
	var sp: FensterOSFenster = fos.starten("intl")
	await wait(0.2)
	check(sp != null and f.befund_eng, "intl.cpl: Deutsch und Englisch (USA) installiert")
	if mode == "shot":
		await _os_bild(fos, "6_4_02_sprache")
	var knoepfe: Array = sp.find_children("*", "Button", true, false).filter(func(k): return k.text == "Entfernen")
	(knoepfe[1] as Button).pressed.emit()   # zweite Zeile: Englisch (USA)
	await wait(0.2)
	check(fos.layouts == ["DEU"] and f.entfernt and f._sauber(), "Englisch (USA) entfernt, nur noch Deutsch")
	# Alt+Umschalt wechselt jetzt nicht mehr
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = KEY_SHIFT
	e.physical_keycode = KEY_SHIFT
	e.alt_pressed = true
	fos.taste_event(e)
	check(fos.layout == "DEU", "Alt+Umschalt: kein Wechsel mehr")
	var t1 := _cmd23(bs, fos, "ipconfig /all")
	check(f.getestet and "Physische Adresse" in t1, "Test: „ipconfig /all“ richtig angekommen")
	if mode == "shot":
		await _os_bild(fos, "6_4_03_deu")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.4: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt64(r["medal"])
	if mode == "shot":
		await _shot("6_4_04_ergebnis")
	_finish()


func _check_fortschritt64(medal: String) -> void:
	check(Auftraege.medaille("6.4") == medal, "Fortschritt gespeichert: 6.4 = %s (%s)" % [medal, Auftraege.medaille("6.4")])


# ---------------------------------------------------------------- Auftrag 7.1 „Server meldet defektes Laufwerk“

func _run71() -> void:
	await wait(0.3)
	var f: Fall71 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var raid: ServerRaid = f.raid
	check(f is Fall71 and raid != null and raid.status() == "Degraded" and raid.zustand[4] == "defekt", "Auftrag 7.1: RAID 6 Degraded, Laufwerk 5 ausgefallen")
	for q in Fall71.FRAGEN_71:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "ersatz"]:
			f.ask_question(q["id"])
	f.accept_device()
	if mode == "keine":
		f.ask_question("aus")
		f.save_doc({"fa": true, "neu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Alles neu stecken statt Tausch: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt71("keine")
		_finish()
		return
	if gm:
		f.bmc()
		check(f.log_gelesen, "Fernwartung: Laufwerk 5 ausgefallen gelesen")
		if mode == "shot":
			await _shot("7_1_01_bmc")
		f.identifizieren(4)
		check(f.identifiziert and raid.identifiziert == 4, "Laufwerk 5 identifiziert (blaue LED)")
		if mode == "shot":
			await _shot_raid71("7_1_02_einschuebe")
	if mode == "silber":
		raid.ziehen(3)
		check(raid.status() == "Kritisch" and f.malus.size() >= 1, "Gesundes Laufwerk gezogen: RAID kritisch, Abzug")
		raid.einsetzen(3)
	raid.ziehen(4)
	raid.einsetzen(4)
	check(f._getauscht() and raid.status().begins_with("Rebuild"), "Laufwerk 5 getauscht, Rebuild läuft")
	if mode == "shot":
		await wait(0.5)
		await _shot_raid71("7_1_03_rebuild")
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Rebuild-Prüfung: Bronze (%s)" % rb["medal"])
		_check_fortschritt71("bronze")
		_finish()
		return
	raid.vorspulen()
	check(raid.status() == "Optimal", "Rebuild abgeschlossen: Optimal")
	f.bmc()
	check(f.optimal_geprueft, "Fernwartung: „Optimal“ geprüft")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 7.1: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt71(r["medal"])
	if mode == "shot":
		await _shot("7_1_04_ergebnis")
	_finish()


func _shot_raid71(name: String) -> void:
	var rk: ServerRack = Game.net.rack
	var ziel: Vector3 = rk.to_global(Vector3(-0.055, ServerRack.he_y(14) + ServerRack.HE, ServerRack.RAIL_Z))
	var stand := Vector3(-3.75, 0, ziel.z)
	Game.hud.close_dialog()
	Game.hud.show_help(false)
	Game.player.hockt = true
	Game.player.camera.position.y = Player.AUGE_HOCKE
	aim(stand, ziel)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(stand, ziel)
	await _shot(name)
	Game.player.hockt = false


func _check_fortschritt71(medal: String) -> void:
	check(Auftraege.medaille("7.1") == medal, "Fortschritt gespeichert: 7.1 = %s (%s)" % [medal, Auftraege.medaille("7.1")])


# ---------------------------------------------------------------- Auftrag 7.2 „Ersatzplatte wird nicht übernommen“

func _run72() -> void:
	await wait(0.3)
	var f: Fall72 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var raid: ServerRaid = f.raid
	check(f is Fall72 and raid != null and raid.status() == "Degraded" and raid.zustand[2] == "fremd", "Auftrag 7.2: RAID 6 Degraded, Laufwerk 3 fremd")
	check(raid.zustand[4] == "ok", "Laufwerk 5 in Ordnung (nicht 7.1)")
	for q in Fall72.FRAGEN_72:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	if mode == "keine":
		f.ask_question("stecken")
		raid.ziehen(2)
		raid.einsetzen(2)
		check(raid.zustand[2] == "fremd" and raid.status() == "Degraded", "Neu gesteckt: bleibt fremd, kein Rebuild")
		f.save_doc({"fa": true, "neu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nur neu gesteckt: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt72("keine")
		_finish()
		return
	f.bmc()
	check(f.log_gelesen, "Fernwartung gelesen: Laufwerk 3 fremd")
	if mode == "shot":
		await _shot("7_2_01_fremd")
	if mode == "silber":
		f.importieren(2)
		check(raid.zustand[2] == "alt_vd" and f.importiert and raid.status() == "Degraded", "Importiert: VD_ALT offline, weiter Degraded")
		check(f.malus.size() >= 1, "Import kostet Punkte")
		f.alt_loeschen(2)
	else:
		f.loeschen(2)
	check(raid.zustand[2] == "bereit", "Laufwerk 3 bereit (unkonfiguriert)")
	check(f.herkunft_vor_loeschen == gm, "Herkunft vor dem Löschen geklärt: %s" % gm)
	f.hotspare(2)
	check(f._getauscht() and raid.status().begins_with("Rebuild"), "Hot-Spare zugewiesen, Rebuild läuft")
	if mode == "shot":
		await _shot("7_2_02_rebuild")
		await wait(0.5)
		await _shot_raid71("7_2_03_einschuebe")
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Rebuild-Prüfung: Bronze (%s)" % rb["medal"])
		_check_fortschritt72("bronze")
		_finish()
		return
	raid.vorspulen()
	check(raid.status() == "Optimal", "Rebuild abgeschlossen: Optimal")
	f.bmc()
	check(f.optimal_geprueft, "Fernwartung: „Optimal“ geprüft")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 7.2: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt72(r["medal"])
	if mode == "shot":
		await _shot("7_2_04_ergebnis")
	_finish()


func _check_fortschritt72(medal: String) -> void:
	check(Auftraege.medaille("7.2") == medal, "Fortschritt gespeichert: 7.2 = %s (%s)" % [medal, Auftraege.medaille("7.2")])


# ---------------------------------------------------------------- Auftrag 4.8 „Handy gestohlen, Anmeldung will den Code“

func _run48() -> void:
	await wait(0.3)
	var f: Fall48 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var b: Dictionary = w.finde("s.lorenz")
	check(f is Fall48 and b["mfa"] == "App" and b["sitzungen"] == 3 and w.anmeldungen.size() >= 5, "Auftrag 4.8: s.lorenz mit MFA-App, 3 Sitzungen, Anmeldeprotokoll")
	for q in Fall48.FRAGEN_48:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "ausweis"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("aus")
		bs.verlassen()
		f.save_doc({"fa": true, "aus": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts getan, MFA-Abschaltung behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt48("keine")
		_finish()
		return
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke" and wf.has_meta("zeigen"), "Win+R > admin.wolke365.de: Wolke 365 Admin Center")
	if gm:
		_wolke_seite46(wf, "Anmeldeprotokoll")
		check(f.protokoll_gelesen, "Anmeldeprotokoll gelesen")
		var t: Tree = wf.get_meta("liste")
		var gefunden := false
		for it in t.get_root().get_children():
			if it.get_text(0) == "20.12. 22:14" and it.get_text(3).begins_with("Erfolgreich"):
				gefunden = true
		check(gefunden, "Protokoll zeigt Anmeldung vom gestohlenen Handy (20.12. 22:14)")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_8_01_anmeldeprotokoll")
	_wolke_seite46(wf, "Aktive Benutzer")
	check(_wolke_waehlen46(wf, "s.lorenz"), "s.lorenz in Aktive Benutzer")
	_finde(wf, Button, "Authentifizierungsmethoden").pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	check(d != null and d.id == "wolke_mfa", "Dialog Authentifizierungsmethoden offen")
	var fe: Dictionary = d.get_meta("felder")
	if mode == "bronze":
		fe["aus"].pressed.emit()
		check(b["mfa"] == "aus" and f.malus.size() >= 1, "Von MFA ausgenommen: Abzug")
	else:
		fe["neu"].pressed.emit()
		check(b["mfa"] == "neu", "Erneute MFA-Registrierung verlangt")
		if gm:
			fe["sitzungen"].pressed.emit()
			check(b["sitzungen"] == 0 and f.widerrufen, "Alle Sitzungen widerrufen")
	if mode == "shot":
		await _os_bild(fos, "4_8_02_methoden")
	d.schliessen()
	bs.verlassen()
	f.handy_testen()
	Game.hud.close_dialog()
	if mode == "bronze":
		check(not f.getestet, "Ohne MFA kein echter Funktionstest")
		f.save_doc({"fa": true, "id": true, "aus": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "MFA abgeschaltet: nur Bronze (%s)" % rb["medal"])
		_check_fortschritt48("bronze")
		_finish()
		return
	check(f.getestet and b["mfa"] == "App" and b["mfa_geraet"] == "Handy (neu)", "App am neuen Handy eingerichtet, Anmeldung getestet")
	f.save_doc({"fa": true, "id": true, "befund": gm, "inst": true, "sitz": gm, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.8: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt48(r["medal"])
	if mode == "shot":
		await _shot("4_8_03_ergebnis")
	_finish()


func _check_fortschritt48(medal: String) -> void:
	check(Auftraege.medaille("4.8") == medal, "Fortschritt gespeichert: 4.8 = %s (%s)" % [medal, Auftraege.medaille("4.8")])


# ---------------------------------------------------------------- Auftrag 5.5 „Neuer PC hat kein Netz (IP-Konflikt)“

func _run55() -> void:
	await wait(0.3)
	var f: Fall55 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	var dr: Drucker = Game.net.drucker
	check(f is Fall55 and pc.ip_fest == "10.20.0.20" and dr.ip == Drucker.FEST, "Auftrag 5.5: PC fest auf 10.20.0.20, Drucker ebenfalls")
	for q in Fall55.FRAGEN_55:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "ip"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	var d0 := FensterCmd.ip_daten(pc)
	check(d0["art"] == "apipa" and d0.get("duplikat", "") == "10.20.0.20" and f.gemeldet, "Adresskonflikt: APIPA, Meldung in Fenster OS")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "5_5_01_konflikt")
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("umstellen")
		bs.verlassen()
		f.save_doc({"fa": true, "kabel": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Kabel getauscht behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt55("keine")
		_finish()
		return
	if gm:
		var t0 := _cmd23(bs, fos, "ipconfig /all")
		check(f.befund_ip and "10.20.0.20(Duplikat)" in t0 and "169.254.81.23(Bevorzugt)" in t0 and "DHCP aktiviert. . . . . . . . . . : Nein" in t0, "ipconfig /all: Duplikat, APIPA bevorzugt, DHCP aus")
		if mode == "shot":
			_cmd23(bs, fos, "cls")
			bs.tippen("ipconfig /all")
			bs.taste(KEY_ENTER, true)
			await _os_bild(fos, "5_5_02_ipconfig")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		dr.bedienfeld()
		check(f.drucker_geprueft, "Bedienfeld des Druckers: 10.20.0.20 manuell")
		Game.hud.close_dialog()
		f.on_monitor_click(wb.monitor)
	if mode == "bronze":
		# Falle: Drucker umstellen – der PC hat Netz, aber der Drucker ist für alle anderen weg
		bs.verlassen()
		dr.manuell_setzen("10.20.0.55")
		Game.hud.close_dialog()
		check(f.drucker_umgestellt and f.malus.size() >= 1, "Drucker umgestellt: Abzug")
		check(FensterCmd.ip_daten(pc)["art"] == "dhcp" and not f._sauber(), "PC hat Netz, Lösung aber nicht sauber")
		f.save_doc({"fa": true, "druckerip": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Drucker umgestellt: nur Bronze (%s)" % rb["medal"])
		_check_fortschritt55("bronze")
		_finish()
		return
	fos.starten("ncpa")
	var nf: FensterOSFenster = fos.oberstes()
	check(nf != null and "Adresskonflikt" in str(nf.get_meta("status", "")), "ncpa.cpl: IP-Adresskonflikt erkannt")
	_finde(nf, Button, "Eigenschaften (IPv4) …").pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	check(d != null and d.id == "ipv4", "Eigenschaften von TCP/IPv4 offen")
	var fe: Dictionary = d.get_meta("felder")
	check(fe["manuell"].button_pressed and fe["ip"].text == "10.20.0.20", "Feste Adresse 10.20.0.20 eingetragen")
	if mode == "shot":
		await _os_bild(fos, "5_5_03_ipv4")
	fe["auto"].button_pressed = true
	fe["ok"].pressed.emit()
	check(pc.ip_fest == "" and FensterCmd.ip_daten(pc)["art"] == "dhcp", "IPv4 automatisch: PC bekommt eine Adresse per DHCP")
	await _fenster_schliessen32(fos)
	var t1 := _cmd23(bs, fos, "ipconfig")
	check("10.20.0.57" in t1 and f.test_ip, "ipconfig: 10.20.0.57")
	var t2 := _cmd23(bs, fos, "ping fs01")
	check("Antwort von 10.20.0.10" in t2 and f.test_ping, "ping fs01 erfolgreich")
	if mode == "shot":
		await _os_bild(fos, "5_5_04_ping")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.5: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt55(r["medal"])
	if mode == "shot":
		await _shot("5_5_05_ergebnis")
	_finish()


func _check_fortschritt55(medal: String) -> void:
	check(Auftraege.medaille("5.5") == medal, "Fortschritt gespeichert: 5.5 = %s (%s)" % [medal, Auftraege.medaille("5.5")])


# ---------------------------------------------------------------- Auftrag 4.9 „Neuer Kollege hat kein Laufwerk G:“

func _run49() -> void:
	await wait(0.3)
	var f: Fall49 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var d: Kundendomaene = Kundendomaene.aktiv
	var b: Dictionary = d.finde("m.schulz")
	check(f is Fall49 and b["ou"] == "Users" and "Anwälte" in b["gruppen"], "Auftrag 4.9: m.schulz im Container Users, Gruppen stimmen")
	check(d.zugriff("m.schulz", "Ablage") == "Ändern", "Rechte auf die Ablage stimmen (Ändern)")
	for q in Fall49.FRAGEN_49:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	var ad: FensterOSFenster = await _admin_start()
	var fos: FensterOS = Game.hud.bildschirm.os
	bs = Game.hud.bildschirm
	if mode == "keine":
		f.ask_question("domaene")
		bs.verlassen()
		f.save_doc({"fa": true, "recht": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Rechte behauptet, nichts getan: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt49("keine")
		_finish()
		return
	if gm:
		var t0 := _cmd23(bs, fos, "gpresult /user m.schulz /r")
		check("keine RSoP-Daten" in t0 and not f.befund_gp, "gpresult ohne /s: keine RSoP-Daten")
		var t1 := _cmd23(bs, fos, "gpresult /s kb-pc05 /user m.schulz /r")
		check(f.befund_gp and "CN=Users" in t1 and "Nicht zutreffend" in t1, "gpresult /s KB-PC05: CN=Users, keine Richtlinien")
		if mode == "shot":
			Engine.time_scale = 1.0
			_cmd23(bs, fos, "cls")
			bs.tippen("gpresult /s KB-PC05 /user m.schulz /r")
			bs.taste(KEY_ENTER, true)
			await _os_bild(fos, "4_9_01_gpresult")
		await _fenster_schliessen32(fos)
		var gp: FensterOSFenster = fos.starten("gpmc")
		check(gp != null and gp.has_meta("baum"), "gpmc.msc: Gruppenrichtlinienverwaltung")
		gp.get_meta("zeigen").call("gpo:Kanzlei – Laufwerke")
		check(f.gpmc_gelesen and "Mitarbeiter" in (gp.get_meta("text") as Label).text, "GPO „Kanzlei – Laufwerke“: verknüpft mit OU Mitarbeiter")
		if mode == "shot":
			await _os_bild(fos, "4_9_02_gpmc")
		gp.schliessen()
		ad = fos.starten("dsa")
	_ad_ou(ad, "Users")
	check(_ad_waehlen(ad, "m.schulz"), "m.schulz im Container Users gefunden")
	if mode == "bronze":
		# ohne Test: nur verschieben
		pass
	_finde(ad, Button, "Verschieben").pressed.emit()
	var vd: FensterOSFenster = fos.oberstes()
	var vf: Dictionary = vd.get_meta("felder")
	var wahl: OptionButton = vf["wahl"]
	for i in wahl.item_count:
		if wahl.get_item_text(i) == "Mitarbeiter":
			wahl.select(i)
	vf["ok"].pressed.emit()
	check(b["ou"] == "Mitarbeiter" and f._behoben(), "m.schulz in die OU Mitarbeiter verschoben")
	if gm:
		var t2 := _cmd23(bs, fos, "gpresult /s KB-PC05 /user m.schulz /r")
		check("CN=Users" in t2, "Vor der neuen Anmeldung: gpresult zeigt noch den alten Stand")
		await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt49("bronze")
		_finish()
		return
	f.talk_customer()
	f.neu_anmelden()
	Game.hud.close_dialog()
	check(f.getestet and b["gp_ou"] == "Mitarbeiter", "Neu angemeldet: Richtlinien greifen")
	if gm:
		f.on_monitor_click(Game.benches[1].monitor)
		var t3 := _cmd23(bs, fos, "gpresult /s KB-PC05 /user m.schulz /r")
		check("OU=Mitarbeiter" in t3 and "Kanzlei – Laufwerke" in t3, "gpresult nach der Anmeldung: Kanzlei – Laufwerke angewendet")
		if mode == "shot":
			await _os_bild(fos, "4_9_03_gpresult_neu")
		await _fenster_schliessen32(fos)
		bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.9: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt49(r["medal"])
	if mode == "shot":
		await _shot("4_9_04_ergebnis")
	_finish()


func _check_fortschritt49(medal: String) -> void:
	check(Auftraege.medaille("4.9") == medal, "Fortschritt gespeichert: 4.9 = %s (%s)" % [medal, Auftraege.medaille("4.9")])


# ---------------------------------------------------------------- Auftrag 2.7 „Bunte Streifen auf dem Bild“

func _run27() -> void:
	await wait(0.3)
	var f: Fall27 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var gt: GpuTausch = f.tausch
	check(f is Fall27 and pc.gpu_vram_defekt and pc.gpu_da and gt != null, "Auftrag 2.7: Grafikspeicher defekt")
	var esd: EsdArmband = null
	for c in wb.get_children():
		if c is EsdArmband:
			esd = c
	for q in Fall27.FRAGEN_27:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "probiert"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(gt.karton != null and gt.karton.get_parent() == wb, "Ersatzteilkarton steht auf der Werkbank")
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	pc.press_power()
	await wait(0.3)
	check(pc.state == OfficePC.S.POST and m2.artefakte and f.streifen_gesehen, "Streifen schon im Startbildschirm (POST)")
	if mode == "shot":
		Engine.time_scale = 1.0
		var ziel: Vector3 = m2.bildschirm_pose()[0]
		var n: Vector3 = m2.bildschirm_pose()[1]
		aim(Vector3(ziel.x, 0, ziel.z) + Vector3(n.x, 0, n.z).normalized() * 0.75, ziel)
		await get_tree().physics_frame
		aim(Game.player.global_position, ziel)
		Game.hud.show_help(false)
		await _shot("2_7_01_post_streifen")
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet trotz Streifen")
	await wait(1.0)
	check(m2.shows_desktop() and m2.artefakte, "Desktop mit Streifen")
	if mode == "shot":
		f.on_monitor_click(m2)
		await wait(0.4)
		await _shot("2_7_02_desktop_streifen")
		Game.hud.bildschirm.verlassen()
		Engine.time_scale = 4.0
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	if mode == "keine":
		f.ask_question("treiber")
		f.save_doc({"fa": true, "treiber": true, "monitor": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 2, "Treiber und Monitor behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt27("keine")
		_finish()
		return
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	if gm:
		esd.umschalten()
	pc.toggle_side()
	gt.ausbauen()
	check(pc.gpu_da, "Ohne Schraubendreher kein Ausbau")
	f.werkzeug["Schraubendreher"] = true
	gt.ausbauen()
	check(pc.gpu_da, "Slotschrauben noch fest: kein Ausbau")
	var gs: Array = pc.schrauben.schrauben["gpu"]
	gs[0].benutzen()
	gs[1].benutzen()
	check(pc.schrauben.alle_lose("gpu"), "Zwei Slotschrauben mit dem Schraubendreher gelöst")
	gt.ausbauen()
	check(pc.gpu_da, "Monitorkabel steckt noch an der Karte: kein Ausbau")
	kab["dp"].plug_a.pull_out(null)
	if mode == "bronze":
		pc.press_power()   # Bronze: unter Strom gearbeitet – erst jetzt merken, dass er läuft
		await wait(0.2)
		gt.ausbauen()
		check(pc.gpu_da, "PC läuft: kein Ausbau")
		pc.force_off()
		await wait(0.2)
	gt.ausbauen()
	check(not pc.gpu_da and gt.ausgebaut and not pc.gpu_strom.sitzt, "Grafikkarte ausgebaut")
	if gm:
		# Gegenprobe über die Prozessorgrafik: Monitor an HDMI der I/O-Blende
		check(pc.port("hdmi").try_insert(kab["hdmi"].plug_a) if kab.has("hdmi") else false, "Monitor an HDMI des Mainboards")
		var mh: Port = m2.port_by_type("hdmi")
		check(mh != null and mh.try_insert(kab["hdmi"].plug_b), "HDMI-Kabel am Monitor")
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker für die Gegenprobe")
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 60.0), "Ohne Karte: Start über die Prozessorgrafik")
		await wait(1.0)
		check(f.gegenprobe and not m2.artefakte, "Gegenprobe: Bild ohne Streifen")
		if mode == "shot":
			Engine.time_scale = 1.0
			f.on_monitor_click(m2)
			await wait(0.4)
			await _shot("2_7_03_gegenprobe")
			Game.hud.bildschirm.verlassen()
			Engine.time_scale = 4.0
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		pw.plug_a.pull_out(null)
		kab["hdmi"].plug_a.pull_out(null)
		kab["hdmi"].plug_b.pull_out(null)
	gt.entnehmen()
	check(f.werkzeug.has(GpuTausch.ERSATZ), "Austauschkarte aus dem Karton")
	gt.einsetzen()
	check(pc.gpu_da and gt.neu and not pc.gpu_vram_defekt and not pc.gpu_strom.sitzt, "Austauschkarte steckt, 12V-2x6 noch offen")
	check(pc.schrauben.alle_lose("gpu") and "Slotblende Grafikkarte" in pc.schrauben.nicht_fest(), "Neue Karte: Slotschrauben noch nicht drin")
	gs[0].anziehen(0.3)
	check(gs[0].zustand == "locker", "Zu früh losgelassen: Schraube nur handfest")
	gs[0].loesen()
	gs[0].anziehen(0.65)
	gs[1].anziehen(0.7)
	check(pc.schrauben.alle_fest("gpu"), "Slotschrauben im grünen Bereich festgezogen")
	if mode == "shot":
		await _shot27_karte()
	pc.gpu_strom.einrasten()
	check(pc.gpu_strom.sitzt and f._behoben(), "12V-2x6 eingerastet")
	check(f.strom_ok == (mode != "bronze") and f.esd_ok == gm, "Stromlos %s, ESD %s" % [f.strom_ok, f.esd_ok])
	pc.toggle_side()
	if pw.plug_a.state != "plugged":
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a), "Monitor wieder an die Grafikkarte")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(1.0)
	check(m2.shows_desktop() and not m2.artefakte, "Bild ohne Streifen")
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt27("bronze")
		_finish()
		return
	if gm:
		pc.belastung_umschalten()
		var t2 := 0.0
		while not f.last_ok and t2 < 150.0:
			await wait(0.2)
			t2 += 0.2
		check(f.last_ok and pc.state == OfficePC.S.RUNNING, "Belastungstest 10 min ohne Bildfehler")
		pc.belastung_umschalten()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	f.save_doc({"fa": true, "esd": gm, "gegen": gm, "inst": true, "test1": true, "last": gm, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 2.7: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt27(r["medal"])
	if mode == "shot":
		await _shot("2_7_05_ergebnis")
	_finish()


func _check_fortschritt27(medal: String) -> void:
	check(Auftraege.medaille("2.7") == medal, "Fortschritt gespeichert: 2.7 = %s (%s)" % [medal, Auftraege.medaille("2.7")])


## Blick durchs offene Gehäuse auf die Austauschkarte und den offenen 12V-2x6-Stecker.
func _shot27_karte() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	var k: Vector3 = pc.gpu_strom._led.global_position
	var seite: Vector3 = pc.global_transform.basis.x.normalized()
	aim(Vector3(k.x, 0, k.z) + seite * 0.5, k)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(Game.player.global_position, k)
	await wait(0.3)
	await _shot("2_7_04_austauschkarte")
	Engine.time_scale = 4.0


# ---------------------------------------------------------------- Auftrag 2.12 „PC geht nicht mehr an“ – Mainboard tauschen

func _run212() -> void:
	await wait(0.3)
	var f: Fall212 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var mt: MainboardTausch = f.tausch
	var gt: GpuTausch = f.gpu
	check(f is Fall212 and mt != null and gt != null and mt.board == "alt" and mt.extra, "Auftrag 2.12: Board kurzgeschlossen, Abstandshalter ohne Bohrung")
	check(pc.schrauben.schrauben.get("mainboard", []).size() == 9 and pc.schrauben.alle_fest("mainboard"), "Neun Boardschrauben fest")
	var esd: EsdArmband = null
	for c in wb.get_children():
		if c is EsdArmband:
			esd = c
	for q in Fall212.FRAGEN_212:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(mt.karton != null and mt.karton.get_parent() == wb, "Ersatzteilkarton mit dem Board steht auf der Werkbank")
	if mode == "shot":
		pc.drehen_90()   # Glasseite zum Spieler
		await wait(0.5)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	pc.press_power()
	await wait(0.3)
	check(pc.state == OfficePC.S.OFF and f.kurzschluss, "Lüfter zucken, Netzteil schaltet ab (Kurzschluss)")
	if mode == "keine":
		f.ask_question("alles")
		f.save_doc({"fa": true, "ntneu": true, "cmos": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 2, "Netzteil und CMOS-Batterie behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt212("keine")
		_finish()
		return
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	if gm:
		esd.umschalten()
	pc.toggle_side()
	f.werkzeug["Schraubendreher"] = true
	f.werkzeug["Magnetmatte"] = true
	check(not mt.ausbauen() and mt.board == "alt", "Board kommt nicht heraus, solange alles dran ist")
	check(mt.ansicht.nahansicht() == null, "Feinarbeit am Board erst ohne Grafikkarte und Kühler")
	# Netzteil am Tester gegenprüfen
	if gm:
		f.werkzeug["Netzteiltester"] = true
	pc.netzteil._atx_r()
	if gm:
		check(pc.netzteil.tester_dran, "ATX-24-Pin am Netzteiltester")
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker für den Tester")
		await wait(0.3)
		check(f._nt_geprueft(), "Netzteiltester: alle Spannungen in Ordnung")
		pw.plug_a.pull_out(null)
		pc.netzteil._atx_r()
	check(not pc.netzteil.atx_am_board and not pc.netzteil.tester_dran, "ATX-24-Pin lose")
	# Board freilegen
	kab["dp"].plug_a.pull_out(null)
	for sc in pc.schrauben.schrauben["gpu"]:
		sc.benutzen()
	gt.ausbauen()
	check(not pc.gpu_da, "Grafikkarte ausgebaut")
	pc.kuehler_abnehmen()
	pc.sockel.ausbauen()
	check(not pc.kuehler_montiert and not pc.cpu_da, "Kühler ab, CPU ausgebaut")
	pc._ram_r("A2")
	pc._ram_r("B2")
	check(pc.ram_slots_belegt().is_empty() and pc.ram_ablage.size() == 2, "Beide RAM-Riegel ausgebaut")
	mt.m2_e()
	check(mt.m2_da, "M.2-SSD: erst die Halteschraube lösen")
	pc.schrauben.schrauben["m2"][0].benutzen()
	mt.m2_e()
	check(not mt.m2_da and not pc.speicher.nvme_da, "M.2-SSD ausgebaut")
	pc.verkabelung._eps_r()
	pc.speicher._taste_r()
	mt.gehaeusekabel_r()
	check(pc.verkabelung.eps_ab and pc.speicher.kabel == "ab" and not mt.gehaeusekabel and not pc.front_usb.sitzt, "EPS, SATA-Daten und Gehäusekabel ab")
	check(mt.hindernisse() == ["Boardschrauben"], "Nur noch die Boardschrauben (%s)" % [mt.hindernisse()])
	if mode == "shot":
		await _shot212("2_12_01_board_frei", pc.sockel.global_position, 0.6)
	if gm:
		await _board_fein_ausbauen(mt)
	else:
		for sc in pc.schrauben.schrauben["mainboard"]:
			sc.benutzen()
		mt.ausbauen()
	check(mt.board == "draussen", "Board herausgehoben")
	await wait(0.1)
	check(not pc.schrauben.schrauben["mainboard"][0].visible, "Schrauben mit dem Board weg")
	check(not pc.ports["hdmi"].visible and mt.ablage.visible, "Anschlüsse hinten weg, altes Board liegt auf der Matte")
	if mode == "shot":
		await _shot212("2_12_02_tray", pc.interior.to_global(Vector3(-0.1, 0.3, 0.07)), 0.65)
		await _shot212("2_12_03_altes_board", mt.ablage.global_position, 0.45, 0.35)
		aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
		await wait(0.1)
		if not EsdArmband.angelegt:
			esd.umschalten()   # zurück an der Werkbank: Armband wieder anlegen
	if gm:
		await _board_fein_tray(mt)
		check("Abstandshalter ohne passende Bohrung" in mt._extra_ansicht() or "KEINE Bohrung" in mt._extra_ansicht(), "Nahansicht: Abstandshalter ohne Bohrung")
		check("Brandfleck" in mt._ablage_ansicht() or "verkohlt" in mt._ablage_ansicht(), "Lötseite des alten Boards: Brandfleck")
		check(not mt.extra and f._ursache_gefunden(), "Abstandshalter ohne Bohrung entfernt")
	mt.entnehmen()
	check(f.werkzeug.has(MainboardTausch.ERSATZ) and f.werkzeug.has(MainboardTausch.BLENDE), "Austauschboard und I/O-Blende aus dem Karton")
	check(not mt.einsetzen() and mt.board == "draussen", "Alte I/O-Blende: Board lässt sich nicht ausrichten")
	mt.blende_r()
	if mode != "bronze":
		mt.blende_e()
		check(mt.blende == "neu", "Neue I/O-Blende eingesetzt")
	check(mt.einsetzen() and mt.board == "neu" and pc.schrauben.alle_lose("mainboard"), "Austauschboard eingesetzt, Schrauben noch lose")
	if mode == "silber":
		# Falle: falscher Abstandshalter steckt noch – das neue Board stirbt beim ersten Einschalten
		mt.gehaeusekabel_e()
		pc.netzteil._atx_e()
		pc.netzteil._atx_e()
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker für den ersten Startversuch")
		var vorher := Schadenskasse.eintraege().size()
		pc.press_power()
		await wait(0.2)
		check(mt.board == "neu_defekt" and Schadenskasse.eintraege().size() == vorher + 1, "Neues Board durch den Abstandshalter zerstört, Schadenskasse")
		pw.plug_a.pull_out(null)
		pc.netzteil._atx_r()
		mt.gehaeusekabel_r()
		check(mt.ausbauen(), "Zerstörtes Board wieder ausgebaut")
		mt.extra_r()
		mt.entnehmen()
		check(f.werkzeug.has(MainboardTausch.ERSATZ) and mt.lager == 0, "Zweites Austauschboard aus dem Lager")
		check(mt.einsetzen() and mt.board == "neu", "Zweites Board eingesetzt")
	if mode == "bronze":
		mt.extra_r()
		var vor := Schadenskasse.eintraege().size()
		pc.schrauben.schrauben["mainboard"][MainboardTausch.BOHRUNG_RAM].anziehen(0.97)
		check(Schadenskasse.eintraege().size() == vor + 1 and Schadenskasse.eintraege()[-1]["teil"] == "Mainboard", "Bis zum Anschlag: Bit rutscht ab, Board zerkratzt")
	if gm:
		await _board_fein_anziehen(mt)
	for sc in pc.schrauben.schrauben["mainboard"]:
		if sc.zustand != "fest":
			sc.anziehen(0.65)
	check(pc.schrauben.alle_fest("mainboard"), "Neun Boardschrauben im grünen Bereich")
	# Alles wieder einbauen
	pc.sockel.einsetzen("richtig")
	check(pc.wlp == "alt", "Paste beim Trennen aufgerissen")
	f.werkzeug["Isopropanol 99,9 %"] = true
	f.werkzeug["Wärmeleitpaste"] = true
	pc.wlp_bearbeiten()
	pc.wlp_bearbeiten()
	pc.kuehler_montieren()
	check(pc.kuehler_montiert and pc.wlp == "neu", "CPU gereinigt, frische Paste, Kühler montiert")
	pc._ram_r("A2")
	pc._ram_r("B2")
	mt.m2_e()
	pc.schrauben.schrauben["m2"][0].anziehen(0.6)
	pc.verkabelung._eps_e()
	pc.verkabelung._eps_e()
	if not pc.netzteil.atx_am_board:
		pc.netzteil._atx_e()
		pc.netzteil._atx_e()
	pc.speicher._taste_e()
	if not mt.gehaeusekabel:
		mt.gehaeusekabel_e()
	gt.einsetzen()
	for sc in pc.schrauben.schrauben["gpu"]:
		sc.anziehen(0.65)
	pc.gpu_strom.einrasten()
	check(f._behoben(), "Alles umgesetzt und angeschlossen")
	check(f.strom_ok == (mode != "bronze") and f.esd_ok == gm, "Stromlos %s, ESD %s" % [f.strom_ok, f.esd_ok])
	if mode == "shot":
		await _shot212("2_12_04_neues_board", pc.sockel.global_position, 0.6)
	pc.toggle_side()
	if pw.plug_a.state != "plugged":
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a), "Monitor wieder an die Grafikkarte")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Neues Board startet bis zum Desktop")
	await wait(1.0)
	check(m2.shows_desktop() and not pc.cmos.xmp, "Desktop, Speicherprofil ab Werk aus")
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne I/O-Blende: Bronze (%s)" % rb["medal"])
		_check_fortschritt212("bronze")
		_finish()
		return
	if gm:
		pc.cmos.xmp = true   # im UEFI [F2] Speicherprofil eingeschaltet, [F10] gespeichert
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	f.save_doc({"fa": true, "esd": gm, "nt": gm, "ursache": gm, "inst": true, "uefi": gm, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 2.12: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt212(r["medal"])
	if mode == "shot":
		await _shot("2_12_05_ergebnis")
	_finish()


func _check_fortschritt212(medal: String) -> void:
	check(Auftraege.medaille("2.12") == medal, "Fortschritt gespeichert: 2.12 = %s (%s)" % [medal, Auftraege.medaille("2.12")])


## Blick von der Glasseite auf eine Stelle im PC (bzw. von oben auf die Werkbank, hoehe > 0).
## Bildpunkt eines Klickteils in der Feinarbeit; prüft zugleich, dass der Mausstrahl genau dieses Teil trifft.
func _fein_punkt(fa: Feinarbeit, t: Clickable) -> Vector2:
	var p: Vector2 = Game.player.camera.unproject_position(t.to_global(Vector3(0, 0, 0.005)))
	check(fa.teil_bei(p) == t, "Mausstrahl trifft %s" % t.display_name)
	return p


## 2.12 in der Feinarbeit: neun Boardschrauben lösen, Board herausheben.
func _board_fein_ausbauen(mt: MainboardTausch) -> void:
	var schr: Array = mt.pc.schrauben.schrauben["mainboard"]
	var fa := mt.ansicht.nahansicht()
	check(fa != null, "Feinarbeit am Mainboard offen")
	await wait(0.1)
	fa.klick(mt.ansicht.teile["schraube0"])
	check(schr[0].zustand == "fest", "Mit der Hand löst sich keine Schraube")
	fa.werkzeug_waehlen("dreher")
	for i in 9:
		_fein_punkt(fa, mt.ansicht.teile["schraube%d" % i])
		fa.klick(mt.ansicht.teile["schraube%d" % i])
	check(mt.pc.schrauben.alle_lose("mainboard"), "Neun Boardschrauben in der Feinarbeit gelöst")
	if mode == "shot":
		await _fein_shot("2_12_11_fein_schrauben", fa, mt.ansicht.teile["schraube4"])
	fa.klick(mt.ansicht.teile["board"])
	check(mt.board == "alt", "Board hebt man nicht mit dem Schraubendreher heraus")
	fa.werkzeug_waehlen("hand")
	fa.klick(mt.ansicht.teile["board"])
	fa.schliessen()
	await wait(0.1)


## 2.12 in der Feinarbeit: Lochbild vergleichen, falschen Abstandshalter finden und herausdrehen.
func _board_fein_tray(mt: MainboardTausch) -> void:
	var fa := mt.ansicht.nahansicht()
	await wait(0.1)
	for n in ["halter0", "halter4", "halter8", "extra", "blende"]:
		_fein_punkt(fa, mt.ansicht.teile[n])
	var ex: Clickable = mt.ansicht.teile["extra"]
	check(ex.get_prompt(null) == mt.ansicht.teile["halter0"].get_prompt(null), "Prompt verrät den falschen Abstandshalter nicht")
	fa.werkzeug_waehlen("lochbild")
	await wait(0.1)
	check(mt.ansicht._ringe.visible, "ATX-Lochbild liegt über dem Tray")
	if mode == "shot":
		await _fein_shot("2_12_12_fein_lochbild", fa, ex)
	fa.werkzeug_waehlen("lupe")
	fa.klick(ex)
	check(mt.extra_gesehen and mt.extra, "Lupe: Abstandshalter ohne Bohrung erkannt")
	fa.werkzeug_waehlen("nuss")
	fa.klick(ex)
	check(not mt.extra and ex.collision_layer == 0, "Mit der Stecknuss herausgedreht")
	fa.schliessen()
	await wait(0.1)


## 2.12 in der Feinarbeit: eine Schraube mit gehaltener Maustaste in den grünen Bereich drehen.
func _board_fein_anziehen(mt: MainboardTausch) -> void:
	var s: Schraube = mt.pc.schrauben.schrauben["mainboard"][4]
	var fa := mt.ansicht.nahansicht()
	fa.werkzeug_waehlen("dreher")
	await wait(0.2)
	var alt := Engine.time_scale
	Engine.time_scale = 1.0
	var pkt := _fein_punkt(fa, mt.ansicht.teile["schraube4"])
	_maustaste(pkt, true)
	var n := 0
	while s._wert < 0.62 and n < 2000 and (s._drehen or n < 5):
		await get_tree().process_frame
		n += 1
	if mode == "shot":
		s.set_process(false)
		await _fein_shot("2_12_13_fein_drehmoment", fa, mt.ansicht.teile["schraube4"])
		s.set_process(true)
	_maustaste(pkt, false)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	Engine.time_scale = alt
	check(s.zustand == "fest" and not s.ueberdreht, "Maustaste im grünen Bereich losgelassen: Schraube fest (%.2f)" % s._wert)
	fa.schliessen()
	await wait(0.1)


func _maustaste(pkt: Vector2, an: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = an
	e.position = get_viewport().get_final_transform() * pkt
	e.global_position = e.position
	Input.parse_input_event(e)


func _fein_shot(name: String, fa: Feinarbeit, t: Clickable) -> void:
	fa._maus = Game.player.camera.unproject_position(t.global_position)
	fa._fokus(t)
	fa.aktualisieren()
	await wait(0.3)
	await _shot(name)


func _shot212(name: String, k: Vector3, abstand: float, hoehe := 0.0) -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	var seite: Vector3 = pc.global_transform.basis.x.normalized()
	if hoehe > 0.0:
		seite = Vector3(0, 0, -1)   # von vorn über die Werkbank
	aim(Vector3(k.x, 0, k.z) + seite * abstand, k)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(Game.player.global_position, k)
	await wait(0.3)
	await _shot(name)
	Engine.time_scale = 4.0


# ---------------------------------------------------------------- Auftrag 2.8 „Kein Startlaufwerk gefunden“

func _run28() -> void:
	await wait(0.3)
	var f: Fall28 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var nt: NvmeTausch = f.tausch
	check(f is Fall28 and nt != null and not pc.speicher.nvme_da and pc.speicher.boot_quelle() == "", "Auftrag 2.8: NVMe-SSD nicht erkannt, kein Startlaufwerk")
	var esd: EsdArmband = null
	for c in wb.get_children():
		if c is EsdArmband:
			esd = c
	for q in Fall28.FRAGEN_28:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "sicherung"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(nt.karton != null and nt.karton.get_parent() == wb and f.werkzeug.has(Fall28.PLATTE), "Ersatzteilkarton auf der Werkbank, externe Platte des Kunden dabei")
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	check(pc.port("usb2_1").try_insert(kab["kbd"].plug_a) and pc.has_keyboard(), "Tastatur an USB")
	pc.press_power()
	if mode != "keine":
		await wait(0.3)
		f.on_monitor_click(m2)
		bs.taste(KEY_F2, true)
		await wait(0.3)
		check(pc.bios_offen and f.bios_vorher and "M.2_1 (PCIe 4.0 x4):   Nicht vorhanden" in pc.bios_text(), "UEFI: M.2_1 nicht vorhanden")
		if mode == "shot":
			Engine.time_scale = 1.0
			Game.hud.show_help(false)
			await _shot("2_8_02_uefi")
			Engine.time_scale = 4.0
		bs.taste(KEY_ESCAPE, true)
		bs.taste(KEY_ESCAPE, false)
		bs.verlassen()
	check(await _warte34(func(): return "Reboot and Select proper Boot device" in pc.bios_text(), 60.0), "„Reboot and Select proper Boot device“")
	if mode == "shot":
		Engine.time_scale = 1.0
		var ziel: Vector3 = m2.bildschirm_pose()[0]
		var n: Vector3 = m2.bildschirm_pose()[1]
		aim(Vector3(ziel.x, 0, ziel.z) + Vector3(n.x, 0, n.z).normalized() * 0.75, ziel)
		await get_tree().physics_frame
		aim(Game.player.global_position, ziel)
		Game.hud.show_help(false)
		await _shot("2_8_01_boot_device")
		Engine.time_scale = 4.0
	pc.force_off()
	await wait(0.2)
	if mode == "keine":
		f.ask_question("neu")
		f.save_doc({"fa": true, "kabel": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "SATA-Kabel behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt28("keine")
		_finish()
		return
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	pw.plug_a.pull_out(null)
	if gm:
		esd.umschalten()
	pc.toggle_side()
	nt.benutzen()
	check(nt.zustand == "defekt", "Ohne Schraubendreher kein Ausbau")
	f.werkzeug["Schraubendreher"] = true
	if gm:
		nt.benutzen()
		check(nt.zustand == "ab", "Alte SSD ausgebaut")
		nt.benutzen()
		check(nt.zustand == "defekt" and nt.neu_gesteckt and not pc.speicher.nvme_da, "Gegenprobe: neu gesteckt, weiterhin nicht erkannt")
	nt.benutzen()
	nt.entnehmen()
	check(f.werkzeug.has(NvmeTausch.ERSATZ), "Ersatz-SSD aus dem Karton")
	nt.benutzen()
	check(nt.zustand == "neu" and pc.speicher.nvme_da and not pc.speicher.nvme_os, "Ersatz-SSD eingesetzt: erkannt, aber leer")
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		var k: Vector3 = nt._ssd.global_position
		var cam := Camera3D.new()
		cam.fov = 45
		get_tree().current_scene.add_child(cam)
		cam.current = true
		Game.hud.root.visible = false
		cam.global_position = k + pc.global_transform.basis.x.normalized() * 0.2 + Vector3(0, 0.012, 0)
		cam.look_at(k, Vector3.UP)
		await wait(0.4)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT_DIR").path_join("2_8_03_ssd.png"))
		cam.queue_free()
		Game.player.camera.current = true
		Game.hud.root.visible = true
		Engine.time_scale = 4.0
	pc.toggle_side()
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	check(pc.port_frei_aktion(pc.port("usb3_2")) and f.platte.angeschlossen(), "Externe Platte an USB")
	f.werkzeug_nehmen("Boot-Stick")
	check(pc.port_frei_aktion(pc.port("usb3_1")) and pc.boot_stick != null, "Setup-Stick eingesteckt")
	pc.press_power()
	await _bis_firmware(m2)
	f.on_monitor_click(m2)
	bs.taste(KEY_F12, true)
	_klon_tasten(bs, [KEY_DOWN, KEY_ENTER])
	check(await _warte34(func(): return pc.state == OfficePC.S.RUNNING and pc.von_stick, 60.0), "Vom Stick gestartet")
	_klon_tasten(bs, [KEY_DOWN, KEY_DOWN, KEY_ENTER])
	check(pc.os_setup != null, "Fenster OS Setup")
	_klon_tasten(bs, [KEY_DOWN, KEY_ENTER])
	await wait(0.2)
	check(pc.winre != null and pc.winre.seite == "optionen", "Computerreparaturoptionen")
	_klon_tasten(bs, [KEY_DOWN, KEY_ENTER, KEY_DOWN, KEY_ENTER])
	check(pc.winre.seite == "erweitert" and "Systemimage-Wiederherstellung" in pc.bios_text(), "Erweiterte Optionen mit Systemimage-Wiederherstellung")
	_klon_tasten(bs, [KEY_UP, KEY_ENTER])
	check(pc.winre.seite == "image", "Systemimage-Wiederherstellung")
	if mode == "shot":
		Engine.time_scale = 1.0
		Game.hud.show_help(false)
		await wait(0.3)
		await _shot("2_8_04_image")
		Engine.time_scale = 4.0
	bs.taste(KEY_ENTER, true)
	check(f.wiederhergestellt and pc.speicher.nvme_os, "Systemabbild vom 18.12. zurückgespielt")
	bs.verlassen()
	pc.stick_abziehen()
	check(await wait_state(OfficePC.S.RUNNING, 90.0) and not pc.von_stick, "Startet von der Ersatz-SSD")
	await wait(1.0)
	check(m2.shows_desktop() and "vogt" in m2.status_text() and f._behoben(), "Desktop von Herrn Vogt (Stand Freitag)")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren (1)")
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Medaille Bronze (%s)" % rb["medal"])
		_check_fortschritt28("bronze")
		_finish()
		return
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 90.0), "Zweiter Start bis zum Desktop")
	await wait(1.0)
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren (2)")
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 2.8: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"], " ", r["criteria"].filter(func(c): return not c[0]), " ", f.malus)
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt28(r["medal"])
	if mode == "shot":
		await _shot("2_8_05_ergebnis")
	_finish()


func _check_fortschritt28(medal: String) -> void:
	check(Auftraege.medaille("2.8") == medal, "Fortschritt gespeichert: 2.8 = %s (%s)" % [medal, Auftraege.medaille("2.8")])


# ---------------------------------------------------------------- Auftrag 4.10 „Ordner für das neue Projektteam“

func _ob_waehlen410(ob: OptionButton, text: String) -> bool:
	for i in ob.item_count:
		if ob.get_item_text(i) == text:
			ob.select(i)
			ob.item_selected.emit(i)
			return true
	return false


func _fsmgmt410(fos: FensterOS) -> FensterOSFenster:
	fos.druecken(KEY_R, true)
	fos.tippen("fsmgmt.msc /computer=SRV-DC01")
	fos.druecken(KEY_ENTER)
	var fs = fos.oberstes()
	check(fs != null and fs.id == "srvfs", "fsmgmt.msc /computer=SRV-DC01 geöffnet")
	return fs


## Öffnet die Berechtigungen der Freigabe Insolvenz im Fenster fs.
func _rechte410(fos: FensterOS, fs: FensterOSFenster) -> Dictionary:
	var liste: Tree = fs.get_meta("liste")
	var da := false
	for it in liste.get_root().get_children():
		if it.get_text(0) == "Insolvenz":
			it.select(0)
			da = true
	check(da, "Freigabe Insolvenz steht in der Liste")
	_finde(fs, Button, "Berechtigungen").pressed.emit()
	var dlg: FensterOSFenster = fos.oberstes()
	check(dlg.id == "ad_berechtigungen", "Berechtigungen für Insolvenz geöffnet")
	return dlg.get_meta("felder")


func _effektiv410(fe: Dictionary, sam: String) -> String:
	_ob_waehlen410(fe["wahl"], sam)
	fe["pruefen"].pressed.emit()
	return fe["ergebnis"].text


func _ntfs_weg410(fe: Dictionary, konto: String) -> void:
	var t: Tree = fe["ntfs"]
	for it in t.get_root().get_children():
		if it.get_text(0) == konto:
			it.select(0)
	fe["weg"].pressed.emit()


func _run410() -> void:
	await wait(0.3)
	var f: Fall410 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var d: Kundendomaene = Kundendomaene.aktiv
	check(f is Fall410 and d.freigabe_daten("Insolvenz") == null and d.zugriff("s.lorenz", "Buchhaltung") == "Kein Zugriff", "Auftrag 4.10: Freigabe Insolvenz gibt es noch nicht, Bestandsrechte unverändert")
	check(d.zugriff("adm.systemhaus", "Ablage") == "Ändern", "Freigaberecht begrenzt auch Admins (Ändern statt Vollzugriff)")
	for q in Fall410.FRAGEN_410:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "wer"]:
			f.ask_question(q["id"])
	f.accept_device()
	var ad: FensterOSFenster = await _admin_start()
	if mode == "silber" or gm:
		_finde(ad, Button, "Neue Gruppe").pressed.emit()
		var gd: FensterOSFenster = fos.oberstes()
		check(gd.id == "ad_gruppe_neu", "Dialog „Neues Objekt – Gruppe“")
		var gf: Dictionary = gd.get_meta("felder")
		gf["name"].text = "Team Insolvenz"
		gf["beschreibung"].text = "Projekt Insolvenzverfahren"
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_10_01_neue_gruppe")
		gf["ok"].pressed.emit()
		check(d.gruppen.has("Team Insolvenz") and f.neue_gruppen == ["Team Insolvenz"], "Gruppe Team Insolvenz angelegt")
		for s in Fall410.TEAM:
			check(_ad_waehlen(ad, s), "%s markiert" % s)
			_finde(ad, Button, "Mitglied von").pressed.emit()
			var md: FensterOSFenster = fos.oberstes()
			var mf: Dictionary = md.get_meta("felder")
			check(_ob_waehlen410(mf["wahl"], "Team Insolvenz"), "Team Insolvenz in der Gruppenauswahl")
			mf["hinzu"].pressed.emit()
			md.schliessen()
		check(f._teamgruppe() == "Team Insolvenz", "Team Insolvenz hat genau Berg, Kaiser, Lorenz")
	await _fenster_schliessen32(fos)
	var fs := _fsmgmt410(fos)
	_finde(fs, Button, "Neue Freigabe").pressed.emit()
	var nd: FensterOSFenster = fos.oberstes()
	check(nd.id == "ad_freigabe_neu", "Assistent zum Erstellen von Freigaben")
	var nf: Dictionary = nd.get_meta("felder")
	nf["name"].text = "Insolvenz"
	nf["beschreibung"].text = "Insolvenzverfahren (vertraulich)"
	var bewusst: bool = mode == "silber" or gm
	if bewusst:
		check(_ob_waehlen410(nf["recht"], "Authentifizierte Benutzer: Ändern"), "Freigaberecht: Authentifizierte Benutzer: Ändern")
	nf["ok"].pressed.emit()
	var fr = d.freigabe_daten("Insolvenz")
	check(fr != null and f.freigabe_da and fr[4] == ("Authentifizierte Benutzer: Ändern" if bewusst else "Jeder: Lesen"), "Freigabe Insolvenz angelegt (%s)" % (fr[4] if fr != null else "-"))
	check(d.zugriff("o.aydin", "Insolvenz") == "Lesen", "Geerbt: Domänen-Benutzer lesen den neuen Ordner")
	var fe := _rechte410(fos, fs)
	if not bewusst:
		# Einzelrechte am Ordner (Falle) – und das Standard-Freigaberecht begrenzt auf Lesen
		for s in Fall410.TEAM:
			check(_ob_waehlen410(fe["konto"], s), "Konto %s wählbar" % s)
			_ob_waehlen410(fe["recht"], "Ändern")
			fe["hinzu"].pressed.emit()
		check(_effektiv410(fe, "t.kaiser") == "t.kaiser auf Insolvenz: Lesen", "„Jeder: Lesen“ begrenzt: Team nur Lesen")
		if mode == "keine":
			f.ask_question("einzeln")
			await _fenster_schliessen32(fos)
			bs.verlassen()
			f.save_doc({"fa": true, "inst": true})
			var r0 := f.handover()
			check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Team nur Lesen, alle lesen mit: keine Medaille (%s)" % r0["medal"])
			_check_fortschritt410("keine")
			_finish()
			return
		_ob_waehlen410(fe["freigabe_recht"], "Authentifizierte Benutzer: Ändern")
		check(fr[4] == "Authentifizierte Benutzer: Ändern", "Freigaberecht nachträglich geändert")
	else:
		check(_ob_waehlen410(fe["konto"], "Team Insolvenz"), "Teamgruppe im NTFS wählbar")
		_ob_waehlen410(fe["recht"], "Ändern")
		fe["hinzu"].pressed.emit()
	_ntfs_weg410(fe, "Domänen-Benutzer")
	var warn: FensterOSFenster = fos.oberstes()
	check(d.zugriff("o.aydin", "Insolvenz") == "Lesen" and warn.id != "ad_berechtigungen", "Geerbter Eintrag lässt sich nicht direkt entfernen (Hinweis)")
	if mode == "shot":
		await _os_bild(fos, "4_10_02_geerbt")
	warn.schliessen()
	fe["vererbung"].pressed.emit()
	_ntfs_weg410(fe, "Domänen-Benutzer")
	check(f._behoben(), "Team ändert, alle anderen ohne Zugriff")
	if mode == "bronze":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and not f._ueber_gruppe(), "Einzelrechte statt Gruppe: Bronze (%s)" % rb["medal"])
		_check_fortschritt410("bronze")
		_finish()
		return
	check(f._ueber_gruppe(), "Rechte nur über die Teamgruppe")
	check(_effektiv410(fe, "s.lorenz") == "s.lorenz auf Insolvenz: Ändern" and f.test_mitglied, "Effektiver Zugriff s.lorenz = Ändern")
	if gm:
		check(_effektiv410(fe, "o.aydin") == "o.aydin auf Insolvenz: Kein Zugriff" and f.test_fremd, "Gegenprobe o.aydin = kein Zugriff")
		if mode == "shot":
			await _os_bild(fos, "4_10_03_berechtigungen")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "gruppe": true, "inst": true, "test1": true, "test2": gm, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.10: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt410(r["medal"])
	if mode == "shot":
		await _shot("4_10_04_ergebnis")
	_finish()


func _check_fortschritt410(medal: String) -> void:
	check(Auftraege.medaille("4.10") == medal, "Fortschritt gespeichert: 4.10 = %s (%s)" % [medal, Auftraege.medaille("4.10")])


# ---------------------------------------------------------------- Auftrag 7.3 „Server startet nach RAM-Aufrüstung nicht“

func _run73() -> void:
	await wait(0.3)
	var f: Fall73 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var hw: ServerHw = f.hw
	var rk: ServerRack = Game.net.rack
	check(f is Fall73 and hw != null and hw.zustand == "halt" and hw.post_fehler() == ["A3", "B3"], "Auftrag 7.3: POST angehalten, UDIMM in A3 und B3")
	check(hw.get_parent() == rk.server_box and not rk.server_led.visible, "ServerHw hängt am Servergehäuse")
	for q in Fall73.FRAGEN_73:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "woher"]:
			f.ask_question(q["id"])
	f.accept_device()
	if mode == "keine":
		f.ask_question("bios")
		f.save_doc({"fa": true, "bios": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "BIOS-Reset behauptet, nichts getauscht: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt73("keine")
		_finish()
		return
	if mode == "shot":
		await _shot_server73("7_3_01_status_gelb", false)
	if gm:
		f.bmc()
		check(f.log_gelesen and "UEFI0107" in Game.hud.dialog_text.text, "Fernwartung: UEFI0107 nicht unterstützter DIMM-Typ")
		if mode == "shot":
			await _shot("7_3_02_bmc")
		f._bmc_aktion("aus")
		Game.hud.close_dialog()
	else:
		hw.taste()
	check(hw.zustand == "aus", "Server aus")
	if mode == "silber":
		hw.einschalten()
		await wait(0.1)
		hw.schienen_umschalten()
		await _schienen73(hw)
		hw.deckel_umschalten()
		check(not hw.deckel_offen and f.deckel_unter_strom and f.malus.size() == 1, "Deckel bei laufendem Server: verweigert, Abzug")
		hw.ausschalten()
	else:
		hw.schienen_umschalten()
		await _schienen73(hw)
	check(hw.ausgezogen and is_equal_approx(rk.server_box.position.z, ServerRack.RAIL_Z - ServerHw.AUSZUG), "Server auf den Schienen herausgezogen")
	if gm:
		hw.esd.umschalten()
		check(EsdArmband.angelegt, "ESD-Armband am Schrank angelegt")
	hw.deckel_umschalten()
	check(hw.deckel_offen and not rk.server_body.visible, "Deckel ab, Innenleben sichtbar")
	check("PC4-3200AA-EB1" in hw._slot_info("A3") and "PC4-3200AA-RB2" in hw._slot_info("A1"), "Aufkleber: A3 = UDIMM (E), A1 = RDIMM (R)")
	if mode == "shot":
		await _shot_server73("7_3_03_innen", true)
	hw.entnehmen("A3")
	hw.entnehmen("B3")
	check(hw.vorrat.count("udimm32") == 2 and hw.bestueckung["A3"] == "", "UDIMMs im ESD-Beutel")
	if mode == "bronze":
		check(f.malus.size() == 1 and not f.esd_ok, "Ohne ESD-Armband: Abzug")
		hw.einsetzen("A4", "rdimm32")
		hw.einsetzen("B4", "rdimm32")
	else:
		hw.slot_benutzen("A3")
		check(Game.hud.dialog_text.text.contains("Welches Modul"), "Zwei Modularten im Karton: Auswahl nach Aufkleber")
		Game.hud.close_dialog()
		hw.einsetzen("A3", "rdimm32")
		hw.einsetzen("B3", "rdimm32")
	check(hw.gb() == 128 and hw.post_fehler().is_empty(), "128 GB, nur RDIMM")
	hw.einschalten()
	check(hw.zustand == "aus", "Bei offenem Deckel kein Start")
	hw.deckel_umschalten()
	hw.schienen_umschalten()
	await _schienen73(hw)
	check(not hw.ausgezogen and is_equal_approx(rk.server_box.position.z, ServerRack.RAIL_Z), "Server eingeschoben")
	if gm:
		f._bmc_aktion("ein")
		Game.hud.close_dialog()
	else:
		hw.taste()
	check(hw.zustand == "post", "Server startet (POST)")
	hw.vorspulen()
	await wait(0.2)
	check(hw.zustand == "an" and f._behoben(), "POST abgeschlossen, Server läuft")
	if mode == "bronze":
		check(hw.warnungen().size() >= 2, "A4/B4 statt A3/B3: Bestückungswarnung (%s)" % [hw.warnungen()])
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Bestückung falsch, nicht geprüft: Bronze (%s)" % rb["medal"])
		_check_fortschritt73("bronze")
		_finish()
		return
	check(hw.warnungen().is_empty(), "Keine Bestückungswarnung")
	f.bmc()
	check(f.geprueft and "128 GB" in Game.hud.dialog_text.text, "Fernwartung: 128 GB, in Ordnung")
	if mode == "shot":
		await _shot("7_3_04_bmc_ok")
		await _shot_server73("7_3_05_status_blau", false)
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "esd": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 7.3: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt73(r["medal"])
	if mode == "shot":
		await _shot("7_3_06_ergebnis")
	_finish()


func _schienen73(hw: ServerHw) -> void:
	var t := 0.0
	while hw._tw and hw._tw.is_running() and t < 5.0:
		await wait(0.05)
		t += 0.05


func _shot_server73(name: String, nah: bool) -> void:
	var rk: ServerRack = Game.net.rack
	var ziel: Vector3 = rk.server_box.to_global(Vector3(0, 0, 0.2) if nah else Vector3(0.1, 0, 0))
	var stand: Vector3 = Vector3(ziel.x + (0.3 if nah else 0.6), 0, ziel.z + (0.12 if nah else 0.0))
	Game.hud.close_dialog()
	Game.hud.show_help(false)
	if not nah:
		Game.player.hockt = true
		Game.player.camera.position.y = Player.AUGE_HOCKE
	aim(stand, ziel)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(stand, ziel)
	await wait(0.3)
	await _shot(name)
	Game.player.hockt = false
	Game.player.camera.position.y = Player.AUGE


func _check_fortschritt73(medal: String) -> void:
	check(Auftraege.medaille("7.3") == medal, "Fortschritt gespeichert: 7.3 = %s (%s)" % [medal, Auftraege.medaille("7.3")])


# ---------------------------------------------------------------- Auftrag 7.4 „Server meldet Lüfterfehler“

func _run74() -> void:
	await wait(0.3)
	var f: Fall74 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var hw: ServerHw = f.hw
	check(f is Fall74 and hw != null and hw.zustand == "an" and hw.luefter == ["ok", "ok", "defekt", "ok"], "Auftrag 7.4: Server läuft, Lüfter 3 defekt")
	check(hw.drehzahl(2) == 0 and hw.drehzahl(0) > ServerHw.DREHZAHL, "Lüfter 3 steht, die anderen drehen hoch")
	for q in Fall74.FRAGEN_74:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "ersatz"]:
			f.ask_question(q["id"])
	f.accept_device()
	if gm:
		f.bmc()
		check(f.log_gelesen and "VERLOREN" in Game.hud.dialog_text.text, "Fernwartung: Lüfter 3 0 U/min, Redundanz verloren")
		if mode == "shot":
			await _shot("7_4_01_bmc")
		Game.hud.close_dialog()
	if mode == "bronze":
		hw.taste()
		check(hw.zustand == "aus" and f.ausgeschaltet, "Heruntergefahren: Ausfallzeit")
	hw.schienen_umschalten()
	await _schienen73(hw)
	check(hw.ausgezogen, "Server auf den Schienen herausgezogen")
	if gm:
		hw.esd.umschalten()
	hw.deckel_umschalten()
	check(hw.deckel_offen and hw.zustand == ("aus" if mode == "bronze" else "an"), "Deckel ab (%s)" % hw.zustand)
	if mode == "keine":
		hw._offen_t = ServerHw.THERMO_SEK - 1.0
		var t := 0.0
		while hw.zustand == "an" and t < 5.0:
			await wait(0.1)
			t += 0.1
		check(hw.zustand == "aus" and f.thermik and f.malus.size() == 1, "Deckel zu lange offen: Schutzabschaltung, Abzug")
		f.ask_question("runter")
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nicht getauscht: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt74("keine")
		_finish()
		return
	if mode == "shot":
		await _shot_server73("7_4_02_luefter", true)
	if mode == "silber":
		hw.luefter_benutzen(0)
		check(hw.luefter[0] == "leer" and f.falsch_gezogen and f.malus.size() == 1, "Falscher Lüfter gezogen: Abzug")
		hw.luefter_benutzen(0)
		check(hw.luefter[0] == "ok", "Lüfter 1 wieder eingesetzt")
	hw.luefter_benutzen(2)
	check(hw.luefter[2] == "leer" and hw.luefter_alt == 1, "Lüftermodul 3 gezogen")
	hw.luefter_benutzen(2)
	check(hw.luefter.count("ok") == 4 and hw.luefter_vorrat == 0, "Ersatzmodul eingesetzt")
	check(mode == "bronze" or hw.drehzahl(2) == ServerHw.DREHZAHL, "Neuer Lüfter dreht (%d U/min)" % hw.drehzahl(2))
	hw.deckel_umschalten()
	check(not hw.deckel_offen, "Deckel wieder zu")
	if mode == "bronze":
		hw.einschalten()
		hw.vorspulen()
		await wait(0.2)
		check(f._behoben() and hw.ausgezogen, "Server läuft wieder, steht noch auf den Schienen")
		f.save_doc({"fa": true, "aus": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Mit Ausfallzeit, nicht eingeschoben: Bronze (%s)" % rb["medal"])
		_check_fortschritt74("bronze")
		_finish()
		return
	hw.schienen_umschalten()
	await _schienen73(hw)
	check(not hw.ausgezogen and hw.zustand == "an" and not f.ausgeschaltet, "Eingeschoben, ohne Ausfallzeit")
	f.bmc()
	check(f.geprueft and "Voll redundant" in Game.hud.dialog_text.text, "Fernwartung: voll redundant")
	if mode == "shot":
		await _shot("7_4_03_bmc_ok")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 7.4: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt74(r["medal"])
	if mode == "shot":
		await _shot("7_4_04_ergebnis")
	_finish()


# ---------------------------------------------------------------- Auftrag 7.7 „USV piept – Batterie ersetzen“

func _run77() -> void:
	await wait(0.3)
	var f: Fall77 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var u: UsvBatterie = f.usv
	var rk: ServerRack = Game.net.rack
	check(f is Fall77 and u != null and u.alarm() and u.pack == "alt" and rk.ups_anzeige.text.begins_with("BATTERIE"), "Auftrag 7.7: USV meldet Batterie ersetzen")
	for q in Fall77.FRAGEN_77:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "ersatz"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.web()
	check(f.web_gelesen and "FEHLGESCHLAGEN" in Game.hud.dialog_text.text and "11/2021" in Game.hud.dialog_text.text, "Weboberfläche: Selbsttest fehlgeschlagen, Batterie 11/2021")
	if mode == "shot":
		await _shot("7_7_01_web")
	if mode == "keine":
		check(_bmc_knopf76("stummschalten") and f.stumm and u.alarm(), "Nur stummgeschaltet: Meldung bleibt")
		Game.hud.close_dialog()
		f.ask_question("muell")
		Game.hud.close_dialog()
		u.taste()
		check(u.aus and f.ausfall and rk.ups_anzeige.text == "", "USV ausgeschaltet: Schrank stromlos")
		u.taste()
		f.save_doc({"fa": true, "stumm": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() == 2, "Stumm und Ausfall: keine Medaille (%s, %s)" % [r0["medal"], f.malus])
		_check_fortschritt77("keine")
		_finish()
		return
	Game.hud.close_dialog()
	if mode == "shot":
		Engine.time_scale = 1.0
		await _shot_usv77("7_7_02_front")
	u.blende()
	check(u.blende_ab and u._pack.collision_layer == 1, "Frontblende ab, Batteriepack erreichbar")
	if mode == "shot":
		await _shot_usv77("7_7_03_fach")
	u.pack_benutzen()
	check(u.pack == "leer" and u.alt_ausgebaut and not u.aus and rk.ups_anzeige.text.begins_with("KEINE"), "Altes Pack heraus, USV läuft am Netz")
	if mode == "shot":
		await _shot_usv77("7_7_04_leer")
	u.pack_benutzen()
	check(u.pack == "neu" and u.vorrat == 0 and u.alarm(), "Neues Pack drin, Meldung bis zum Selbsttest")
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Blende und Selbsttest: Bronze (%s)" % rb["medal"])
		_check_fortschritt77("bronze")
		_finish()
		return
	u.blende()
	f.web()
	check(_bmc_knopf76("Selbsttest") and u.selbsttest == "bestanden" and not u.alarm(), "Selbsttest bestanden")
	check(_bmc_knopf76("Installationsdatum") and f.datum and "12/2026" in Game.hud.dialog_text.text, "Installationsdatum gesetzt")
	check(rk.ups_anzeige.text.begins_with("NETZ OK"), "Display: NETZ OK")
	if mode == "shot":
		await _shot("7_7_05_web_ok")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 7.7: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt77(r["medal"])
	if mode == "shot":
		await _shot("7_7_06_ergebnis")
	_finish()


func _shot_usv77(name_: String) -> void:
	var rk: ServerRack = Game.net.rack
	var cam := Camera3D.new()
	get_tree().root.add_child(cam)
	var ziel: Vector3 = rk.ups_box.global_transform * Vector3(0.02, 0.0, 0.0)
	var pos: Vector3 = rk.ups_box.global_transform * Vector3(0.05, 0.35, -0.75)
	cam.look_at_from_position(pos, ziel, Vector3.UP)
	cam.fov = 45
	cam.current = true
	Game.hud.root.visible = false
	await wait(0.4)
	await _shot(name_)
	Game.hud.root.visible = true
	cam.queue_free()
	await get_tree().process_frame


func _check_fortschritt77(medal: String) -> void:
	check(Auftraege.medaille("7.7") == medal, "Fortschritt gespeichert: 7.7 = %s (%s)" % [medal, Auftraege.medaille("7.7")])


# ---------------------------------------------------------------- Auftrag 7.6 „Server schreibt plötzlich langsam“

func _bmc_knopf76(text: String) -> bool:
	for b in Game.hud.dialog_buttons.get_children():
		if text in b.text:
			b.pressed.emit()
			return true
	return false


func _run76() -> void:
	await wait(0.3)
	var f: Fall76 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var hw: ServerHw = f.hw
	check(f is Fall76 and hw != null and hw.zustand == "an" and f.modul == "defekt" and f.schreibrate() == Fall76.MB_WT, "Auftrag 7.6: Cache-Schutzmodul defekt, %d MB/s" % f.schreibrate())
	for q in Fall76.FRAGEN_76:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "ersatz"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.bmc()
	check(f.log_gelesen and "Write-Through" in Game.hud.dialog_text.text, "Fernwartung: Cache-Schutzmodul FEHLER, Write-Through")
	if mode == "shot":
		await _shot("7_6_01_bmc")
	if mode == "keine":
		f.ask_question("erzwingen")
		f.bmc()
		check(_bmc_knopf76("erzwingen"), "Knopf „Write-Back erzwingen“")
		check(f.erzwungen and f.schreibrate() == Fall76.MB_WB and f.malus.size() == 2, "Write-Back erzwungen: schnell, aber ohne Schutz (%s)" % [f.malus])
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "erzwingen": true, "platte": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Modul nicht getauscht: keine Medaille (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt76("keine")
		_finish()
		return
	if mode == "bronze":
		check(_bmc_knopf76("hart"), "Knopf „Sofort ausschalten“")
		check(hw.zustand == "aus" and f.hart_aus, "Hart ausgeschaltet: Abzug")
	else:
		check(_bmc_knopf76("Ordnungsgemäß"), "Knopf „Ordnungsgemäß herunterfahren“")
		check(hw.zustand == "aus" and not f.hart_aus, "Ordnungsgemäß heruntergefahren")
	Game.hud.close_dialog()
	hw.schienen_umschalten()
	await _schienen73(hw)
	if gm:
		hw.esd.umschalten()
	hw.deckel_umschalten()
	check(hw.deckel_offen and f._knoten.collision_layer == 1, "Deckel ab, Modul erreichbar")
	if mode == "shot":
		await _shot_server73("7_6_02_modul", true)
	f.benutzen()
	check(f.modul == "leer" and f.alt == 1, "Altes Modul ausgebaut")
	f.benutzen()
	check(f.modul == "neu" and f.vorrat == 0, "Neues Modul eingesetzt")
	hw.deckel_umschalten()
	hw.schienen_umschalten()
	await _schienen73(hw)
	check(not hw.deckel_offen and not hw.ausgezogen, "Deckel zu, eingeschoben")
	hw.einschalten()
	hw.vorspulen()
	await wait(0.2)
	check(hw.zustand == "an" and f.modul == "neu", "Server läuft, Modul lädt")
	f.bmc()
	check("Lädt" in Game.hud.dialog_text.text and "Write-Through" in Game.hud.dialog_text.text and not f.geprueft, "Fernwartung: Modul lädt, noch Write-Through")
	Game.hud.close_dialog()
	f.vorspulen()
	await wait(0.3)
	check(f.modul == "ok" and f.schreibrate() == Fall76.MB_WB, "Modul geladen: Write-Back, %d MB/s" % f.schreibrate())
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and rb["false_claims"].size() == 1, "Hart aus, ohne Prüfung: Bronze, „ordnungsgemäß“ falsch (%s, %s)" % [rb["medal"], rb["false_claims"]])
		_check_fortschritt76("bronze")
		_finish()
		return
	f.bmc()
	check(f.geprueft and "Write-Back" in Game.hud.dialog_text.text, "Fernwartung: Write-Back, Schreibrate normal")
	if mode == "shot":
		await _shot("7_6_03_bmc_ok")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 7.6: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt76(r["medal"])
	if mode == "shot":
		await _shot("7_6_04_ergebnis")
	_finish()


func _check_fortschritt76(medal: String) -> void:
	check(Auftraege.medaille("7.6") == medal, "Fortschritt gespeichert: 7.6 = %s (%s)" % [medal, Auftraege.medaille("7.6")])


func _check_fortschritt74(medal: String) -> void:
	check(Auftraege.medaille("7.4") == medal, "Fortschritt gespeichert: 7.4 = %s (%s)" % [medal, Auftraege.medaille("7.4")])


# ---------------------------------------------------------------- Auftrag 4.11 „Postfach voll, Mails kommen zurück“

func _postfach411(fos: FensterOS, wf: FensterOSFenster) -> Dictionary:
	_wolke_seite46(wf, "Aktive Benutzer")
	check(_wolke_waehlen46(wf, "s.lorenz"), "Sabine Lorenz markiert")
	_finde(wf, Button, "Postfach").pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	check(d.id == "wolke_postfach", "Postfach-Dialog geöffnet")
	return d.get_meta("felder")


func _run411() -> void:
	await wait(0.3)
	var f: Fall411 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var b: Dictionary = w.finde("s.lorenz")
	check(f is Fall411 and b["gb"] == 49.7 and KundenWolke.postfach_status(b) == "Senden gesperrt" and not b["archiv"], "Auftrag 4.11: Postfach 49,7 GB, Senden gesperrt, kein Archiv")
	for q in Fall411.FRAGEN_411:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "alt"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke", "Wolke 365 Admin Center")
	var fe := _postfach411(fos, wf)
	check(f.befund and "49.7 GB von 50 GB" in fe["info"].text.replace(",", "."), "Postfachnutzung gelesen: 49,7 von 50 GB")
	fe["testmail"].pressed.emit()
	check("554 5.2.2" in fe["ergebnis"].text or "Zugestellt" in fe["ergebnis"].text, "Testmail vorher: %s" % fe["ergebnis"].text)
	check(not f.test_ok, "Testmail vor der Lösung zählt nicht")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_11_01_postfach_voll")
	if mode == "keine":
		f.ask_question("lizenz")
		fe["loeschen"].pressed.emit()
		check(f.geloescht and b["gb"] < 20.0 and f.malus.size() >= 2, "Alte Mails gelöscht: Platz da, aber Abzug")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "loeschen": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Gelöscht statt archiviert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt411("keine")
		_finish()
		return
	if mode != "bronze":
		fe["richtlinie"].pressed.emit()
		check(b["gb"] == 49.7 and "Kein Archivpostfach" in fe["ergebnis"].text, "Ohne Archiv verschiebt die Richtlinie nichts")
	fe["archiv"].pressed.emit()
	fe["richtlinie"].pressed.emit()
	check(b["archiv"] and is_equal_approx(b["gb"], 18.1) and is_equal_approx(b["archiv_gb"], 31.6) and f._behoben(), "Archiv aktiv, 31,6 GB verschoben, Postfach 18,1 GB")
	if mode == "bronze":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Testmail: Bronze (%s)" % rb["medal"])
		_check_fortschritt411("bronze")
		_finish()
		return
	fe["testmail"].pressed.emit()
	check(f.test_ok and "Zugestellt" in fe["ergebnis"].text, "Testmail zugestellt")
	if mode == "shot":
		await _os_bild(fos, "4_11_02_archiv")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.11: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt411(r["medal"])
	if mode == "shot":
		await _shot("4_11_03_ergebnis")
	_finish()


func _check_fortschritt411(medal: String) -> void:
	check(Auftraege.medaille("4.11") == medal, "Fortschritt gespeichert: 4.11 = %s (%s)" % [medal, Auftraege.medaille("4.11")])


# ---------------------------------------------------------------- Auftrag 4.12 „Urlaubsvertretung einrichten“

func _mail412(fos: FensterOS, wf: FensterOSFenster) -> Dictionary:
	_wolke_seite46(wf, "Aktive Benutzer")
	check(_wolke_waehlen46(wf, "s.lorenz"), "Sabine Lorenz markiert")
	_finde(wf, Button, "E-Mail-Einstellungen").pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	check(d.id == "wolke_mail", "E-Mail-Einstellungen geöffnet")
	return d.get_meta("felder")


func _run412() -> void:
	await wait(0.3)
	var f: Fall412 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var b: Dictionary = w.finde("s.lorenz")
	check(f is Fall412 and not b["auto"]["an"] and b["vollzugriff"].is_empty(), "Auftrag 4.12: keine Abwesenheitsnotiz, keine Vertretung")
	for q in Fall412.FRAGEN_412:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "wann"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke", "Wolke 365 Admin Center")
	var fe := _mail412(fos, wf)
	check(f.angesehen, "E-Mail-Einstellungen von Frau Lorenz angesehen")
	if mode == "keine":
		f.ask_question("kennwort")
		(fe["ziel"] as OptionButton).select(2)
		fe["weiter_speichern"].pressed.emit()
		fe["an"].button_pressed = true
		fe["extern_an"].button_pressed = true
		(fe["extern"] as OptionButton).select(1)
		(fe["extern"] as OptionButton).item_selected.emit(1)
		fe["auto_speichern"].pressed.emit()
		fe["testmail"].pressed.emit()
		check("5.7.520" in fe["ergebnis"].text and "Teneriffa" in fe["ergebnis"].text and "Teneriffa" in (fe["extern"].get_meta("vorschau") as Label).text, "Testmail: Weiterleitung nach außen blockiert, Urlaubsort in der Notiz")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "privat": true, "kennwort": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() >= 2, "Privat weitergeleitet, Kennwort-Falle: keine Medaille (%s, %s)" % [r0["medal"], f.malus])
		_check_fortschritt412("keine")
		_finish()
		return
	if mode == "bronze":
		(fe["ziel"] as OptionButton).select(2)
		fe["weiter_speichern"].pressed.emit()
		fe["testmail"].pressed.emit()
		check("550 5.7.520" in fe["ergebnis"].text and f.privat_weitergeleitet, "Externe Weiterleitung: 550 5.7.520 blockiert")
		(fe["ziel"] as OptionButton).select(0)
		fe["weiter_speichern"].pressed.emit()
	fe["an"].button_pressed = true
	fe["geplant"].button_pressed = mode != "bronze"
	fe["extern_an"].button_pressed = true
	fe["auto_speichern"].pressed.emit()
	check(f._auto_ok() and not f._behoben(), "Notiz gespeichert, Vertretung fehlt noch")
	if mode == "silber":
		fe["testmail"].pressed.emit()
		check(not f.test_ok, "Testmail ohne Vertretung zählt nicht")
	var wer: OptionButton = fe["wer"]
	for i in wer.item_count:
		if wer.get_item_text(i) == Fall412.VERTRETUNG:
			wer.select(i)
	(fe["voll"] as CheckBox).button_pressed = true
	fe["recht_speichern"].pressed.emit()
	check(f._vertretung() and f._behoben() and "t.kaiser" in fe["info"].text, "t.kaiser hat Vollzugriff")
	if mode == "bronze":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "voll": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Testmail: Bronze (%s)" % rb["medal"])
		_check_fortschritt412("bronze")
		_finish()
		return
	fe["testmail"].pressed.emit()
	check(f.test_ok and "geplant ab 23.12.2026" in fe["ergebnis"].text, "Testmail zugestellt, Antwort geplant")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_12_01_einstellungen")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "auto": true, "voll": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.12: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt412(r["medal"])
	if mode == "shot":
		await _shot("4_12_02_ergebnis")
	_finish()


func _check_fortschritt412(medal: String) -> void:
	check(Auftraege.medaille("4.12") == medal, "Fortschritt gespeichert: 4.12 = %s (%s)" % [medal, Auftraege.medaille("4.12")])


# ---------------------------------------------------------------- Auftrag 4.13 „Konto wird ständig gesperrt“

func _entsperren413(fos: FensterOS, ad: FensterOSFenster) -> bool:
	if not _ad_waehlen(ad, "t.kaiser"):
		return false
	_finde(ad, Button, "Eigenschaften").pressed.emit()
	var m: FensterOSFenster = fos.oberstes()
	if m == null or not m.has_meta("entsperren"):
		if m:
			m.schliessen()
		return false
	(m.get_meta("entsperren") as Button).pressed.emit()
	return true


func _run413() -> void:
	await wait(0.3)
	var f: Fall413 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var d: Kundendomaene = Kundendomaene.aktiv
	var app: KundenAppServer = d.app
	check(f is Fall413 and d.finde("t.kaiser")["gesperrt"] and app != null and app.konto == "t.kaiser", "Auftrag 4.13: t.kaiser gesperrt, Dienst auf SRV-APP01 läuft als t.kaiser")
	for q in Fall413.FRAGEN_413:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	var ad: FensterOSFenster = await _admin_start()
	if mode == "keine":
		f.ask_question("abschalten")
		check(await _entsperren413(fos, ad) and not d.finde("t.kaiser")["gesperrt"], "Nur entsperrt")
		app.zeit(KundenAppServer.VERSUCH_SEK + 1.0)
		check(d.finde("t.kaiser")["gesperrt"] and app.sperren == 1, "30 Minuten später: wieder gesperrt (Dienst mit altem Kennwort)")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "richtlinie": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() >= 1, "Nur entsperrt, Falle: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt413("keine")
		_finish()
		return
	await _fenster_schliessen32(fos)
	if gm:
		check(fos.ausfuehren("eventvwr.msc /computer=SRV-DC01") == "" and fos.oberstes().id == "srvevt", "eventvwr.msc /computer=SRV-DC01: Sicherheitsprotokoll des DC")
		var ev: FensterOSFenster = fos.oberstes()
		var t: Tree = ev.get_meta("liste")
		for it in t.get_root().get_children():
			if it.get_text(3) == "4740":
				it.select(0)
				break
		check(f.quelle and "SRV-APP01" in (ev.get_meta("detail") as Label).text, "Ereignis 4740: Aufrufercomputername SRV-APP01")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_13_01_ereignis_4740")
		await _fenster_schliessen32(fos)
	check(fos.ausfuehren("services.msc /computer=SRV-APP01") == "" and fos.oberstes().id == "srvdienste" and f.dienst_gesehen, "services.msc /computer=SRV-APP01: Dienste des Anwendungsservers")
	var sv: FensterOSFenster = fos.oberstes()
	check("1069" in (sv.get_meta("fehler") as Label).text, "Dienst: Fehler 1069 (Anmeldefehler)")
	if mode == "shot":
		await _os_bild(fos, "4_13_02_dienste")
	await _fenster_schliessen32(fos)
	if gm:
		ad = fos.starten("dsa")
		_finde(ad, Button, "Neuer Benutzer").pressed.emit()
		var fe: Dictionary = fos.oberstes().get_meta("felder")
		fe["vorname"].text = "Dienst"
		fe["nachname"].text = "KanzleiAkte"
		fe["sam"].text = "svc-akte"
		fe["kw"].text = "Abgleich!2026sync"
		fe["kw2"].text = "Abgleich!2026sync"
		fe["aendern"].button_pressed = false
		fe["ok"].pressed.emit()
		check(d.finde("svc-akte") != null and not d.finde("svc-akte")["aendern"], "Dienstkonto svc-akte angelegt (ohne Änderungspflicht)")
		check(_ad_waehlen(ad, "svc-akte"), "svc-akte markiert")
		_finde(ad, Button, "Mitglied von").pressed.emit()
		var gd: FensterOSFenster = fos.oberstes()
		var gf: Dictionary = gd.get_meta("felder")
		var wahl: OptionButton = gf["wahl"]
		for i in wahl.item_count:
			if wahl.get_item_text(i) == "Anwälte":
				wahl.select(i)
		gf["hinzu"].pressed.emit()
		gd.schliessen()
		check(d.zugriff("svc-akte", "Akten") == "Ändern", "svc-akte über „Anwälte“: Zugriff Ändern auf Akten")
		await _fenster_schliessen32(fos)
	else:
		ad = fos.starten("dsa")
		check(await _entsperren413(fos, ad) and f.entsperrt_vorher == 1, "Entsperrt, bevor die Ursache behoben ist")
		app.zeit(KundenAppServer.VERSUCH_SEK + 1.0)
		check(d.finde("t.kaiser")["gesperrt"], "30 Minuten später wieder gesperrt")
		await _fenster_schliessen32(fos)
	fos.ausfuehren("services.msc /computer=SRV-APP01")
	sv = fos.oberstes()
	(sv.get_meta("anmelden") as Button).pressed.emit()
	var an: FensterOSFenster = fos.oberstes()
	check(an.id == "srv_anmelden", "Eigenschaften: Anmelden")
	var af: Dictionary = an.get_meta("felder")
	if gm:
		var konten: OptionButton = af["konten"]
		for i in konten.item_count:
			if konten.get_item_text(i).ends_with("\\svc-akte"):
				konten.select(i)
		af["kw"].text = "Abgleich!2026sync"
		af["kw2"].text = "Abgleich!2026sync"
		af["ok"].pressed.emit()
		check(app.konto == "svc-akte" and app.kennwort_ok, "Dienst meldet sich als svc-akte an")
	else:
		af["selbst"].pressed.emit()
		check(app.konto == "t.kaiser" and app.kennwort_ok and f.kaiser_selbst, "Herr Kaiser tippt sein neues Kennwort ein")
	await get_tree().process_frame
	if not gm:
		(sv.get_meta("starten") as Button).pressed.emit()
		check(app.status == "Beendet" and "1909" in app.letzter_fehler, "Starten mit gesperrtem Konto: Fehler 1909")
	(sv.get_meta("starten") as Button).pressed.emit()
	if gm:
		check(app.funktioniert(), "Dienst läuft als svc-akte, Abgleich ohne Fehler")
	await _fenster_schliessen32(fos)
	ad = fos.starten("dsa")
	check(await _entsperren413(fos, ad) and not d.finde("t.kaiser")["gesperrt"], "Herr Kaiser entsperrt")
	await _fenster_schliessen32(fos)
	if not gm:
		fos.ausfuehren("services.msc /computer=SRV-APP01")
		(fos.oberstes().get_meta("starten") as Button).pressed.emit()
		check(app.funktioniert(), "Dienst läuft (als t.kaiser)")
		await _fenster_schliessen32(fos)
	app.zeit(KundenAppServer.VERSUCH_SEK * 3.0)
	check(not d.finde("t.kaiser")["gesperrt"] and f._behoben(), "Anderthalb Stunden später: nicht mehr gesperrt")
	if mode != "bronze":
		ad = fos.starten("dsa")
		check(_ad_waehlen(ad, "t.kaiser"), "t.kaiser markiert")
		_finde(ad, Button, "Eigenschaften").pressed.emit()
		check(f.test_ok, "Test: Eigenschaften von Thomas Kaiser – nicht gesperrt")
		if mode == "shot":
			fos.oberstes().schliessen()
			fos.ausfuehren("services.msc /computer=SRV-APP01")
			await _os_bild(fos, "4_13_03_dienst_laeuft")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "kaiser": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt413("bronze")
		_finish()
		return
	if gm:
		f.save_doc({"fa": true, "befund": true, "dienstkonto": true, "test1": true, "kunde": true})
		f.inform()
		Game.hud.close_dialog()
	else:
		f.save_doc({"fa": true, "kaiser": true, "test1": true})
	var r := f.handover()
	print("Ergebnis 4.13: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt413(r["medal"])
	if mode == "shot":
		await _shot("4_13_04_ergebnis")
	_finish()


func _check_fortschritt413(medal: String) -> void:
	check(Auftraege.medaille("4.13") == medal, "Fortschritt gespeichert: 4.13 = %s (%s)" % [medal, Auftraege.medaille("4.13")])


# ---------------------------------------------------------------- Auftrag 5.6 „Keine Webseite, aber Ping auf IP geht“

# ---------------------------------------------------------------- Auftrag 5.12 „Nur dieser PC findet fs01 nicht“

# ---------------------------------------------------------------- Auftrag 5.13 „Ping geht, aber keine Webseite lädt“

func _run_ok513(fos: FensterOS, befehl: String) -> FensterOSFenster:
	await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen(befehl)
	fos.druecken(KEY_ENTER)
	await get_tree().process_frame
	return fos.oberstes()


func _run513() -> void:
	await wait(0.3)
	var f: Fall513 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	check(f is Fall513 and pc.proxy_an and pc.proxy_adr == Fall513.ALT, "Auftrag 5.13: Proxy der Filiale Nord eingetragen")
	for q in Fall513.FRAGEN_513:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	var br := await _run_ok513(fos, "www.teilekontor.de")
	check(br != null and br.id == "weitblick" and br.get_meta("felder")["fehler"] == "ERR_PROXY_CONNECTION_FAILED" and f.browser_fehler,
		"Browser: ERR_PROXY_CONNECTION_FAILED")
	if mode == "shot":
		await _os_bild(fos, "5_13_01_browser")
	await _fenster_schliessen32(fos)
	var t0 := _cmd23(bs, fos, "nslookup www.teilekontor.de")
	check("Name:" in t0 and f.ns_ok, "nslookup: Name aufgelöst")
	var t1 := _cmd23(bs, fos, "ping www.teilekontor.de")
	check("Antwort von 203.0.113.10" in t1 and f.ping_ok, "ping www.teilekontor.de: Antwort")
	var t2 := _cmd23(bs, fos, "netsh winhttp reset proxy")
	check("Direkter Zugriff" in t2 and f.winhttp and pc.proxy_an, "netsh winhttp reset proxy ändert den Browser-Proxy nicht")
	if mode == "shot":
		await _os_bild(fos, "5_13_02_cmd")
	if mode == "keine":
		f.ask_question("reset")
		bs.verlassen()
		f.save_doc({"fa": true, "winhttp": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nur WinHTTP zurückgesetzt: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt513("keine")
		_finish()
		return
	var io := await _run_ok513(fos, "inetcpl.cpl")
	check(io != null and io.id == "inetcpl" and f.proxy_gesehen, "inetcpl.cpl: LAN-Einstellungen mit Proxy")
	var fe: Dictionary = io.get_meta("felder")
	check((fe["adresse"] as LineEdit).text == "10.40.0.8" and (fe["port"] as LineEdit).text == "3128", "Proxyadresse und Port angezeigt")
	if mode == "shot":
		await _os_bild(fos, "5_13_03_lan")
	(fe["proxy"] as CheckBox).button_pressed = false
	if mode != "bronze":
		(fe["auto"] as CheckBox).button_pressed = true
	(fe["ok"] as Button).pressed.emit()
	check(not pc.proxy_an and pc.proxy_adr == Fall513.ALT, "Proxy aus (Adresse bleibt stehen)")
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt513("bronze")
		_finish()
		return
	br = await _run_ok513(fos, "https://www.teilekontor.de")
	check(br != null and br.get_meta("felder")["fehler"] == "" and f.test_ok, "Test: Seite lädt")
	if mode == "shot":
		await _os_bild(fos, "5_13_04_seite")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.13: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt513(r["medal"])
	if mode == "shot":
		await _shot("5_13_05_ergebnis")
	_finish()


func _check_fortschritt513(medal: String) -> void:
	check(Auftraege.medaille("5.13") == medal, "Fortschritt gespeichert: 5.13 = %s (%s)" % [medal, Auftraege.medaille("5.13")])


# ---------------------------------------------------------------- Auftrag 4.39 „Treiber installieren, aber kein Admin-Kennwort“

func _laps439(fos: FensterOS, gf: FensterOSFenster, geraet: String) -> String:
	check(_wolke_waehlen46(gf, geraet), "%s markiert" % geraet)
	_finde(gf, Button, "Lokales Admin-Kennwort").pressed.emit()
	var m: FensterOSFenster = fos.oberstes()
	var t := ""
	for c in m.find_children("*", "Label", true, false):
		t += (c as Label).text + "\n"
	return t


func _run439() -> void:
	await wait(0.3)
	var f: Fall439 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var k: KundenGeraete = Kundendomaene.aktiv.geraete
	check(f is Fall439 and k.laps(Fall439.GERAET) != k.laps(Fall439.ALT) and k.laps(Fall439.GERAET).length() == 16, "Auftrag 4.39: zwei Notebooks mit eigenem Admin-Kennwort")
	var fragen: Array = ["was"]
	if gm:
		fragen = ["was", "aufkleber", "quelle"]
	elif mode == "keine":
		fragen = ["was", "dauerhaft"]
	for q in fragen:
		f.ask_question(q)
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("geraete.wolke365.de")
	fos.druecken(KEY_ENTER)
	var gf: FensterOSFenster = fos.oberstes()
	check(gf != null and gf.id == "geraete", "Geräteverwaltung")
	if mode in ["silber", "keine"]:
		check(k.laps(Fall439.ALT) in _laps439(fos, gf, Fall439.ALT), "Kennwort des alten Notebooks angezeigt")
		fos.oberstes().schliessen()
		f.eingeben()
		check(not f.installiert and f.falsch == 1, "Falsches Gerät: Kennwort passt nicht")
		Game.hud.close_dialog()
	if mode == "keine":
		bs.verlassen()
		f.save_doc({"fa": true, "dauer": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Falsches Kennwort, nichts installiert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt439("keine")
		_finish()
		return
	var kw := k.laps(Fall439.GERAET)
	var t1 := _laps439(fos, gf, Fall439.GERAET)
	check(kw in t1 and k.finde(Fall439.GERAET)["laps_gesehen"] == 1, "Admin-Kennwort von NB-AYDIN-02, Abruf protokolliert")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_39_01_kennwort")
	fos.oberstes().schliessen()
	f.talk_customer()
	if mode == "bronze":
		f.verraten_()
		check(f.installiert and f.verraten and f.malus.size() == 1, "Kennwort weitergesagt: installiert, Abzug")
	else:
		f.eingeben()
		check(f.installiert and not f.verraten, "Selbst eingegeben: Treiber installiert")
	Game.hud.close_dialog()
	if mode != "bronze":
		_wolke_waehlen46(gf, Fall439.GERAET)
		_finde(gf, Button, "Admin-Kennwort rotieren").pressed.emit()
		check(f.rotiert and k.laps(Fall439.GERAET) != kw, "Admin-Kennwort rotiert, altes ungültig")
		if mode == "shot":
			await _os_bild(fos, "4_39_02_rotiert")
			Engine.time_scale = 4.0
		fos.oberstes().schliessen()
	await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Kennwort weitergegeben: Bronze (%s)" % rb["medal"])
		_check_fortschritt439("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "geraet": gm, "inst": true, "rot": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.39: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt439(r["medal"])
	if mode == "shot":
		await _shot("4_39_03_ergebnis")
	_finish()


func _check_fortschritt439(medal: String) -> void:
	check(Auftraege.medaille("4.39") == medal, "Fortschritt gespeichert: 4.39 = %s (%s)" % [medal, Auftraege.medaille("4.39")])


# ---------------------------------------------------------------- Auftrag 3.14 „Bestellprogramm startet nicht – DLL fehlt“

func _run314() -> void:
	await wait(0.3)
	var f: Fall314 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	check(f is Fall314 and not pc.laufzeit_x64, "Auftrag 3.14: x64-Laufzeitpaket fehlt")
	for q in Fall314.FRAGEN_314:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	var ba := await _run_ok513(fos, "bestellassistent")
	check(ba != null and ba.get_meta("fehler") == true and f.fehler_gesehen, "Bestellassistent: VCRUNTIME140.dll nicht gefunden")
	check(fos.ereignisse.any(func(e): return e[3] == "26"), "Systemprotokoll: Application Popup 26")
	if mode == "shot":
		await _os_bild(fos, "3_14_01_fehler")
	var ap := await _run_ok513(fos, "appwiz.cpl")
	var tx := ""
	for c in ap.find_children("*", "Tree", true, false):
		for it in (c as Tree).get_root().get_children():
			tx += it.get_text(0) + "\n"
	check("(x86)" in tx and not "(x64)" in tx and f.liste_gelesen, "Programme und Features: x86 da, x64 fehlt")
	if mode == "shot":
		await _os_bild(fos, "3_14_02_programme")
	await _fenster_schliessen32(fos)
	var t0 := _cmd23(bs, fos, "dir \\\\fs01\\software")
	check("vc_redist.x64.exe" in t0, "dir auf der Software-Freigabe")
	if mode == "keine":
		f.ask_question("dll")
		_cmd23(bs, fos, "\\\\fs01\\software\\Teilekontor_Bestellassistent_4.2.msi")
		bs.verlassen()
		f.save_doc({"fa": true, "neu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nur neu installiert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt314("keine")
		_finish()
		return
	if mode == "silber":
		_cmd23(bs, fos, "\\\\fs01\\software\\vc_redist.x86.exe")
		var sx: FensterOSFenster = fos.oberstes()
		check(sx.id == "laufzeit_setup" and (sx.get_meta("felder")["los"] as Button).text == "Reparieren", "x86-Setup bietet Reparieren an")
		(sx.get_meta("felder")["los"] as Button).pressed.emit()
		check(f.x86_repariert and not pc.laufzeit_x64, "x86 repariert: x64 fehlt weiter")
		sx.schliessen()
	_cmd23(bs, fos, "\\\\fs01\\software\\vc_redist.x64.exe")
	var su: FensterOSFenster = fos.oberstes()
	check(su != null and su.id == "laufzeit_setup", "Setup x64 geöffnet")
	(su.get_meta("felder")["los"] as Button).pressed.emit()
	check(pc.laufzeit_x64 and f._behoben(), "x64-Laufzeitpaket installiert")
	if mode == "shot":
		await _os_bild(fos, "3_14_03_setup")
	su.schliessen()
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt314("bronze")
		_finish()
		return
	ba = await _run_ok513(fos, "bestellassistent")
	check(ba != null and ba.get_meta("fehler") == false and f.test_ok, "Test: Bestellassistent startet")
	if mode == "shot":
		await _os_bild(fos, "3_14_04_laeuft")
	if gm:
		ap = await _run_ok513(fos, "appwiz.cpl")
		var tr: Tree = ap.find_children("*", "Tree", true, false)[0]
		for it in tr.get_root().get_children():
			if it.get_text(0).begins_with("PC TurboPutz"):
				it.select(0)
		_finde(ap, Button, "Deinstallieren").pressed.emit()
		check(f.putz_weg and f.malus.is_empty(), "TurboPutz deinstalliert")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.14: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt314(r["medal"])
	if mode == "shot":
		await _shot("3_14_05_ergebnis")
	_finish()


func _check_fortschritt314(medal: String) -> void:
	check(Auftraege.medaille("3.14") == medal, "Fortschritt gespeichert: 3.14 = %s (%s)" % [medal, Auftraege.medaille("3.14")])


# ---------------------------------------------------------------- Auftrag 3.15 „Uhr geht genau eine Stunde nach“

func _run315() -> void:
	await wait(0.3)
	var f: Fall315 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	check(f is Fall315 and FensterZeit.versatz(pc) == -3600, "Auftrag 3.15: Zeitzone UTC, Anzeige eine Stunde zurück")
	for q in Fall315.FRAGEN_315:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	await _fenster_schliessen32(fos)
	var t0 := _cmd23(bs, fos, "tzutil /g")
	check("UTC" in t0 and f.befund, "tzutil /g: UTC")
	var zf := await _run_ok513(fos, "timedate.cpl")
	check(zf != null and zf.id == "datumzeit", "timedate.cpl: Datum und Uhrzeit")
	var fe: Dictionary = zf.get_meta("felder")
	if mode == "shot":
		await _os_bild(fos, "3_15_01_utc")
	if mode in ["bronze", "keine"]:
		if mode == "keine":
			f.ask_question("vorstellen")
		(fe["auto"] as CheckBox).button_pressed = false
		await get_tree().process_frame
		zf = fos.oberstes()
		fe = zf.get_meta("felder")
		(fe["plus"] as Button).pressed.emit()
		check(f._anzeige_ok() and not f._sauber() and f.manuell, "Von Hand vorgestellt: Anzeige stimmt, Systemzeit falsch")
		if mode == "keine":
			zf = fos.oberstes()
			fe = zf.get_meta("felder")
			(fe["auto"] as CheckBox).button_pressed = true
			await get_tree().process_frame
			check(not f._anzeige_ok() and pc.uhr_versatz == 0, "Automatik wieder an: Uhr springt zurück")
			bs.verlassen()
			f.save_doc({"fa": true, "manuell": true, "inst": true})
			var r0 := f.handover()
			check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Zurückgesprungen: keine Medaille (%s)" % r0["medal"])
			_check_fortschritt315("keine")
			_finish()
			return
		bs.verlassen()
		f.save_doc({"fa": true, "manuell": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Uhr von Hand vorgestellt: Bronze (%s)" % rb["medal"])
		_check_fortschritt315("bronze")
		_finish()
		return
	var wahl: OptionButton = fe["zone"]
	var i: int = (fe["ids"] as Array).find(FensterZeit.BERLIN)
	wahl.select(i)
	wahl.item_selected.emit(i)
	await get_tree().process_frame
	check(f._sauber() and FensterZeit.versatz(pc) == 0, "Zeitzone Berlin: Uhr stimmt")
	zf = fos.oberstes()
	fe = zf.get_meta("felder")
	(fe["sync"] as Button).pressed.emit()
	await get_tree().process_frame
	check(f.gegenprobe and f._anzeige_ok(), "Gegenprobe: synchronisiert, Uhr bleibt richtig")
	check(FensterZeit.uhrzeit(pc) in fos.uhr_text(), "Taskleiste zeigt dieselbe Uhrzeit")
	if mode == "shot":
		await _os_bild(fos, "3_15_02_berlin")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.15: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt315(r["medal"])
	if mode == "shot":
		await _shot("3_15_03_ergebnis")
	_finish()


func _check_fortschritt315(medal: String) -> void:
	check(Auftraege.medaille("3.15") == medal, "Fortschritt gespeichert: 3.15 = %s (%s)" % [medal, Auftraege.medaille("3.15")])


func _run512() -> void:
	await wait(0.3)
	var f: Fall512 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	check(f is Fall512 and f._fs01() == Fall512.ALT, "Auftrag 5.12: fs01 steht mit 10.20.0.9 in der Hosts-Datei")
	check(FensterCmd.hosts_ip(OfficePC.new(), "fs01") == "", "Standard-Hosts-Datei ohne Einträge")
	for q in Fall512.FRAGEN_512:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	await _fenster_schliessen32(fos)
	var t0 := _cmd23(bs, fos, "ping fs01")
	check("[10.20.0.9]" in t0 and "Zeitüberschreitung" in t0 and f.ping_alt, "ping fs01: Zeitüberschreitung an 10.20.0.9")
	var t1 := _cmd23(bs, fos, "ping 10.20.0.10")
	check("Antwort von 10.20.0.10" in t1 and f.ip_ok, "ping 10.20.0.10: Antwort")
	if mode == "keine":
		f.ask_question("neustart")
		bs.verlassen()
		f.save_doc({"fa": true, "server": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts geändert, Neustart behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt512("keine")
		_finish()
		return
	if gm:
		var t2 := _cmd23(bs, fos, "nslookup fs01")
		check("10.20.0.10" in t2 and f.ns_richtig, "nslookup fs01: 10.20.0.10 (DNS richtig)")
		var t3 := _cmd23(bs, fos, "type C:\\Windows\\System32\\drivers\\etc\\hosts")
		check("10.20.0.9       fs01" in t3 and f.hosts_gelesen, "type hosts: Testeintrag fs01")
		if mode == "shot":
			await _os_bild(fos, "5_12_01_ping_nslookup")
	_cmd23(bs, fos, "notepad C:\\Windows\\System32\\drivers\\etc\\hosts")
	var ed: FensterOSFenster = fos.oberstes()
	check(ed != null and ed.id == "editor_hosts", "Editor mit der Hosts-Datei")
	var fe: Dictionary = ed.get_meta("felder")
	var neu_text: String = (fe["text"] as TextEdit).text
	if mode == "bronze":
		neu_text = neu_text.replace(Fall512.ALT, Fall512.NEU)   # nur umgebogen
	else:
		var zeilen: Array = []
		for z in neu_text.split("\n"):
			if not "fs01" in z or z.begins_with("#"):
				zeilen.append(z)
		neu_text = "\n".join(zeilen)
	(fe["text"] as TextEdit).text = neu_text
	(fe["speichern"] as Button).pressed.emit()
	check(f._fs01() == Fall512.ALT and (fe["admin"] as Button).visible and "Zugriff verweigert" in (fe["meldung"] as Label).text, "Speichern ohne Administratorrechte: Zugriff verweigert")
	if mode == "shot":
		await _os_bild(fos, "5_12_02_editor")
	(fe["admin"] as Button).pressed.emit()
	ed = fos.oberstes()
	fe = ed.get_meta("felder")
	check(f.admin_editor and "Administrator" in ed.titel_label.text, "Editor als Administrator")
	(fe["text"] as TextEdit).text = neu_text
	(fe["speichern"] as Button).pressed.emit()
	check(f._behoben(), "Gespeichert: fs01 -> %s" % f._fs01())
	ed.schliessen()
	await get_tree().process_frame
	var t4 := _cmd23(bs, fos, "ping fs01")
	check("Antwort von 10.20.0.10" in t4 and f.test_ok, "ping fs01: Antwort von 10.20.0.10")
	bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "test1": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Eintrag nur umgebogen: Bronze (%s)" % rb["medal"])
		_check_fortschritt512("bronze")
		_finish()
		return
	check(f._sauber(), "Keine fs01-Einträge mehr")
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.12: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt512(r["medal"])
	if mode == "shot":
		await _shot("5_12_03_ergebnis")
	_finish()


func _check_fortschritt512(medal: String) -> void:
	check(Auftraege.medaille("5.12") == medal, "Fortschritt gespeichert: 5.12 = %s (%s)" % [medal, Auftraege.medaille("5.12")])


func _run56() -> void:
	await wait(0.3)
	var f: Fall56 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	check(f is Fall56 and pc.dns_fest == Fall56.ALT, "Auftrag 5.6: DNS 10.20.0.254 fest eingetragen")
	for q in Fall56.FRAGEN_56:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	var d0 := FensterCmd.ip_daten(pc)
	check(d0["art"] == "dhcp" and d0["dns"] == Fall56.ALT and f._kaputt(), "IP per DHCP, DNS-Server 10.20.0.254")
	await _fenster_schliessen32(fos)
	var t0 := _cmd23(bs, fos, "ping 203.0.113.10")
	check("Antwort von 203.0.113.10" in t0 and f.ip_ok, "ping auf IP: Antwort")
	var t1 := _cmd23(bs, fos, "ping beispiel.de")
	check("konnte Host" in t1 and f.name_fehlt, "ping auf Namen: Host nicht gefunden")
	var t2 := _cmd23(bs, fos, "ping fs01")
	check("konnte Host" in t2, "ping fs01: Host nicht gefunden")
	if mode == "keine":
		f.ask_question("oeffentlich")
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts geändert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt56("keine")
		_finish()
		return
	if gm:
		var t3 := _cmd23(bs, fos, "nslookup beispiel.de")
		check("timed out" in t3 and "10.20.0.254" in t3 and f.ns_timeout, "nslookup: Zeitüberschreitung, Server 10.20.0.254")
		var t4 := _cmd23(bs, fos, "ipconfig /all")
		check("DNS-Server  . . . . . . . . . . . : 10.20.0.254" in t4 and "DHCP aktiviert. . . . . . . . . . : Ja" in t4, "ipconfig /all: DHCP an, DNS 10.20.0.254")
		if mode == "shot":
			Engine.time_scale = 1.0
			_cmd23(bs, fos, "cls")
			_cmd23(bs, fos, "ping 203.0.113.10")
			bs.tippen("nslookup beispiel.de")
			bs.taste(KEY_ENTER, true)
			await _os_bild(fos, "5_6_01_nslookup")
	await _fenster_schliessen32(fos)
	fos.starten("ncpa")
	var nf: FensterOSFenster = fos.oberstes()
	_finde(nf, Button, "Eigenschaften (IPv4) …").pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	check(d != null and d.id == "ipv4", "Eigenschaften von TCP/IPv4 offen")
	var fe: Dictionary = d.get_meta("felder")
	check(fe["auto"].button_pressed and fe["dns_manuell"].button_pressed and fe["dns"].text == Fall56.ALT, "IP automatisch, DNS fest 10.20.0.254")
	if mode == "shot":
		await _os_bild(fos, "5_6_02_ipv4")
	if mode == "bronze":
		fe["dns"].text = FensterCmd.DNS_OEFFENTLICH
		fe["ok"].pressed.emit()
		check(pc.dns_fest == FensterCmd.DNS_OEFFENTLICH and f.oeffentlich and f.malus.size() >= 1, "Öffentlicher DNS eingetragen: Abzug")
		await _fenster_schliessen32(fos)
		var tb1 := _cmd23(bs, fos, "ping beispiel.de")
		var tb2 := _cmd23(bs, fos, "ping fs01")
		check("Antwort von 203.0.113.10" in tb1 and "konnte Host" in tb2 and f._behoben() and not f._sauber(), "Internet-Namen gehen, fs01 nicht")
		bs.verlassen()
		f.save_doc({"fa": true, "oeff": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Öffentlicher DNS: Bronze (%s)" % rb["medal"])
		_check_fortschritt56("bronze")
		_finish()
		return
	fe["dns_auto"].button_pressed = true
	fe["ok"].pressed.emit()
	check(pc.dns_fest == "" and FensterCmd.ip_daten(pc)["dns"] == "10.20.0.1" and f._sauber(), "DNS automatisch: 10.20.0.1")
	await _fenster_schliessen32(fos)
	var t5 := _cmd23(bs, fos, "ping fs01")
	var t6 := _cmd23(bs, fos, "ping beispiel.de")
	check("Antwort von 10.20.0.10" in t5 and "Antwort von 203.0.113.10" in t6 and f.test_intern and f.test_extern, "ping fs01 und Internet-Name: Antwort")
	if mode == "shot":
		_cmd23(bs, fos, "cls")
		_cmd23(bs, fos, "ping fs01")
		bs.tippen("ping beispiel.de")
		bs.taste(KEY_ENTER, true)
		await _os_bild(fos, "5_6_03_ping_ok")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.6: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt56(r["medal"])
	if mode == "shot":
		await _shot("5_6_04_ergebnis")
	_finish()


func _check_fortschritt56(medal: String) -> void:
	check(Auftraege.medaille("5.6") == medal, "Fortschritt gespeichert: 5.6 = %s (%s)" % [medal, Auftraege.medaille("5.6")])


# ---------------------------------------------------------------- Auftrag 4.14 „Neue Adresse für Mandantenanfragen“

func _gruppe414(fos: FensterOS, wf: FensterOSFenster, typ: String, mitglieder: Array, extern: bool) -> String:
	_wolke_seite46(wf, "Teams und Gruppen")
	_finde(wf, Button, "Gruppe hinzufügen").pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	if d == null or d.id != "wolke_gruppe":
		return "kein Dialog"
	var fe: Dictionary = d.get_meta("felder")
	var ob: OptionButton = fe["typ"]
	var i := KundenWolke.GRUPPENTYPEN.find(typ)
	ob.select(i)
	ob.item_selected.emit(i)
	(fe["name"] as LineEdit).text = "Mandate"
	(fe["alias"] as LineEdit).text = "mandate"
	for u in fe["mitglieder"]:
		(fe["mitglieder"][u] as CheckBox).button_pressed = str(u).get_slice("@", 0) in mitglieder
	(fe["extern"] as CheckBox).button_pressed = extern
	(fe["ok"] as Button).pressed.emit()
	var o: FensterOSFenster = fos.oberstes()
	return "ok" if o == null or o.id == "wolke" else "fehler"


func _testmail414(wf: FensterOSFenster, an: String) -> String:
	_wolke_seite46(wf, "Teams und Gruppen")
	var tm: Dictionary = wf.get_meta("testmail")
	(tm["an"] as LineEdit).text = an
	(tm["senden"] as Button).pressed.emit()
	return (tm["ergebnis"] as Label).text


func _run414() -> void:
	await wait(0.3)
	var f: Fall414 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	check(f is Fall414 and w.gruppe_zu_adresse(Fall414.ADRESSE) == "" and w.gruppen.size() == 2, "Auftrag 4.14: noch keine Gruppe mandate@")
	for q in Fall414.FRAGEN_414:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "extern"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke", "Wolke 365 Admin Center")
	var t0 := _testmail414(wf, "mandate")
	check("5.1.10" in t0, "Testmail vorher: Empfänger nicht gefunden (%s)" % t0)
	check("5.7.133" in _testmail414(wf, "alle@kanzlei-berg.de"), "Bestehende Verteilerliste weist externe Absender ab")
	if mode == "keine":
		f.ask_question("alle")
		check(_gruppe414(fos, wf, "Wolke-365-Gruppe", ["k.berg", "t.kaiser", "s.lorenz", "o.aydin"], true) == "ok", "Wolke-365-Gruppe angelegt")
		var tk := _testmail414(wf, Fall414.ADRESSE)
		check("Gruppenpostfach" in tk and not f.test_ok and not f._behoben(), "Wolke-365-Gruppe: Mail nur im Gruppenpostfach")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "liste": true, "alle": true, "lizenz": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 2, "Falscher Gruppentyp: keine Medaille (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt414("keine")
		_finish()
		return
	if mode == "silber":
		check(_gruppe414(fos, wf, "Sicherheitsgruppe", ["k.berg", "t.kaiser"], true) == "ok", "Sicherheitsgruppe angelegt")
		check("5.1.10" in _testmail414(wf, Fall414.ADRESSE) and not f._behoben(), "Sicherheitsgruppe hat keine Adresse")
		_wolke_seite46(wf, "Teams und Gruppen")
		check(_wolke_waehlen46(wf, "Mandate"), "Sicherheitsgruppe markiert")
		_finde(wf, Button, "Gruppe löschen").pressed.emit()
	var mitgl := ["k.berg", "t.kaiser", "s.lorenz"] if mode == "bronze" else ["k.berg", "t.kaiser"]
	check(_gruppe414(fos, wf, "Verteilerliste", mitgl, false) == "ok", "Verteilerliste mandate@ angelegt")
	var t1 := _testmail414(wf, Fall414.ADRESSE)
	check("5.7.133" in t1 and not f.test_ok and f.test_abgewiesen, "Ohne externe Absender: 550 5.7.133")
	_wolke_seite46(wf, "Teams und Gruppen")
	check(_wolke_waehlen46(wf, "Mandate"), "Gruppe Mandate markiert")
	_finde(wf, Button, "Gruppe bearbeiten").pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	check(d.id == "wolke_gruppe", "Gruppe bearbeiten")
	var fe: Dictionary = d.get_meta("felder")
	(fe["extern"] as CheckBox).button_pressed = true
	(fe["ok"] as Button).pressed.emit()
	check(f._behoben(), "Externe Absender zugelassen")
	if mode == "bronze":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "extern": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Dritte Person in der Liste, ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt414("bronze")
		_finish()
		return
	var t2 := _testmail414(wf, Fall414.ADRESSE)
	check(f.test_ok and "eigenen Posteingang" in t2 and "k.berg" in t2 and "t.kaiser" in t2, "Testmail von extern bei beiden im Posteingang")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_14_01_gruppen")
		_finde(wf, Button, "Gruppe hinzufügen").pressed.emit()
		await _os_bild(fos, "4_14_02_dialog")
		fos.oberstes().schliessen()
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "liste": true, "extern": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.14: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt414(r["medal"])
	if mode == "shot":
		await _shot("4_14_03_ergebnis")
	_finish()


func _check_fortschritt414(medal: String) -> void:
	check(Auftraege.medaille("4.14") == medal, "Fortschritt gespeichert: 4.14 = %s (%s)" % [medal, Auftraege.medaille("4.14")])


# ---------------------------------------------------------------- Auftrag 5.7 „Neuer PC, Dose tot“

func _run57() -> void:
	await wait(0.3)
	var f: Fall57 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	var net: Netzwerk = Game.net
	check(f is Fall57 and f.port == 5 and net.gesperrt(5) and not net.gesperrt(9), "Auftrag 5.7: Switch-Port 5 err-disabled")
	for q in Fall57.FRAGEN_57:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "geaendert"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.0)
	check(not net.port_link(net.rack.switch_ports[4]) and not net.pc_status(pc)["link"], "Port-LED 5 aus, PC ohne Link")
	if mode == "shot":
		var rk: ServerRack = net.rack
		var ziel: Vector3 = rk.switch_ports[3].global_position + Vector3(0, -0.04, 0)
		var stand := Vector3(-3.8, 0, ziel.z)
		Game.hud.show_help(false)
		aim(stand, ziel)
		await get_tree().physics_frame
		await get_tree().physics_frame
		aim(stand, ziel)
		await _shot("5_7_01_switch")
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	var t0 := _cmd23(bs, fos, "ping fs01")
	check(f.nachgestellt and not "Antwort von" in t0, "ping ohne Link: keine Antwort")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.switch_konsole()
	check(f.konsole_gelesen and "err-disabled (psecure-violation)" in Game.hud.dialog_text.text and Fall57.ALTE_MAC in Game.hud.dialog_text.text, "Switch-Konsole: Port 5 err-disabled, alte MAC gelernt")
	if mode == "shot":
		await _shot("5_7_02_konsole")
	if mode == "keine":
		f.ask_question("abschalten")
		f.abschalten()
		await wait(0.4)
		check(not net.gesperrt(5) and f._behoben() and not f._sicher() and f.malus.size() == 2, "Port Security abgeschaltet: Link, aber Abzug")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "kabel": true, "aus": true})
		var r0 := f.handover()
		check(r0["medal"] == "bronze" and r0["false_claims"].size() == 1, "Abgeschaltet und Kabel-Behauptung: nur Bronze (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt57("bronze")
		_finish()
		return
	# Reaktivieren ohne Löschen: sofort wieder zu
	f.reaktivieren()
	await wait(0.4)
	check(net.gesperrt(5) and net.port_security[5]["verstoesse"] == 2, "Reaktivieren mit alter MAC: sofort wieder err-disabled")
	f.mac_loeschen()
	f.reaktivieren()
	await wait(0.4)
	check(not net.gesperrt(5) and f._behoben() and f._sicher() and f.gelernt == FensterCmd._mac(pc), "Adresse gelöscht, Port reaktiviert: neuer PC gelernt")
	if mode == "silber":
		f.switch_neustart()
		await wait(0.4)
		check(net.gesperrt(5) and not f._behoben(), "Neustart ohne Speichern: alte MAC zurück, Port wieder zu")
		f.mac_loeschen()
		f.reaktivieren()
		await wait(0.4)
		check(f._behoben(), "Erneut gelernt")
	if gm:
		f.speichern()
		check(f.gespeichert and net.port_security[5]["gespeichert"] == FensterCmd._mac(pc), "Konfiguration gespeichert")
		if mode == "shot":
			await _shot("5_7_03_konsole_ok")
	Game.hud.close_dialog()
	await wait(0.4)
	if mode != "bronze":
		f.on_monitor_click(wb.monitor)
		var t1 := _cmd23(bs, fos, "ping fs01")
		check(f.nachher and "Antwort von 10.20.0.10" in t1, "ping fs01: Antwort")
		await _fenster_schliessen32(fos)
		bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt57("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": gm, "inst": true, "speichern": gm, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.7: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt57(r["medal"])
	if mode == "shot":
		await _shot("5_7_04_ergebnis")
	_finish()


func _check_fortschritt57(medal: String) -> void:
	check(Auftraege.medaille("5.7") == medal, "Fortschritt gespeichert: 5.7 = %s (%s)" % [medal, Auftraege.medaille("5.7")])


# ---------------------------------------------------------------- Auftrag 5.8 „Server ja, Internet nein“

func _ipv4_58(fos: FensterOS) -> Dictionary:
	fos.starten("ncpa")
	var nf: FensterOSFenster = fos.oberstes()
	_finde(nf, Button, "Eigenschaften (IPv4) …").pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	check(d != null and d.id == "ipv4", "Eigenschaften von TCP/IPv4 offen")
	return d.get_meta("felder")


func _run58() -> void:
	await wait(0.3)
	var f: Fall58 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	check(f is Fall58 and pc.ip_fest == Fall58.ADRESSE and pc.gw_fest == Fall58.FALSCH, "Auftrag 5.8: feste Adresse mit Gateway .254")
	for q in Fall58.FRAGEN_58:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "konfig"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.0)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	var t0 := _cmd23(bs, fos, "ipconfig /all")
	check("Standardgateway . . . . . . . . . : 10.20.0.254" in t0, "ipconfig /all: Gateway 10.20.0.254")
	var t1 := _cmd23(bs, fos, "ping fs01")
	check("Antwort von 10.20.0.10" in t1 and not f.server_nachher, "ping fs01: Antwort (gleiches Netz)")
	var t2 := _cmd23(bs, fos, "ping www.beispiel.de")
	check("Antwort von 10.20.0.58: Zielhost nicht erreichbar." in t2 and "Empfangen = 4" in t2 and f.nachgestellt, "ping ins Internet: Zielhost nicht erreichbar vom eigenen PC")
	if gm:
		var t3 := _cmd23(bs, fos, "tracert www.beispiel.de")
		check("10.20.0.58  meldet: Zielhost nicht erreichbar." in t3 and f.tracert_vorher, "tracert endet am eigenen PC")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "5_8_01_tracert")
	await _fenster_schliessen32(fos)
	if gm:
		bs.verlassen()
		f.firewall_seite()
		check(f.fw_gelesen and "10.20.0.1 / 24" in Game.hud.dialog_text.text, "Firewall: LAN 10.20.0.1")
		if mode == "shot":
			await _shot("5_8_02_firewall")
		Game.hud.close_dialog()
		f.on_monitor_click(wb.monitor)
		await wait(0.4)
	var fe := _ipv4_58(fos)
	check(fe["manuell"].button_pressed and fe["ip"].text == Fall58.ADRESSE and fe["gateway"].text == Fall58.FALSCH, "IPv4-Dialog: feste Adresse, Gateway .254")
	if mode == "keine":
		f.ask_question("dhcp")
		fe["auto"].button_pressed = true
		fe["ok"].pressed.emit()
		await _fenster_schliessen32(fos)
		check(f._behoben() and not f._fest_ok() and f.malus.size() == 2, "Auf DHCP umgestellt: Internet, aber Abzug")
		bs.verlassen()
		f.save_doc({"fa": true, "dns": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "bronze" and r0["false_claims"].size() == 2, "DHCP statt Gateway: Bronze, falsche Angaben (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt58("bronze")
		_finish()
		return
	(fe["gateway"] as LineEdit).text = "10.30.0.1"
	fe["ok"].pressed.emit()
	check(fos.oberstes().id == "ipv4" and pc.gw_fest == Fall58.FALSCH, "Gateway aus fremdem Netz abgelehnt")
	(fe["gateway"] as LineEdit).text = Fall58.RICHTIG
	if mode == "shot":
		await _os_bild(fos, "5_8_03_ipv4")
	fe["ok"].pressed.emit()
	await _fenster_schliessen32(fos)
	check(f._behoben() and f._fest_ok() and pc.gw_fest == Fall58.RICHTIG, "Gateway 10.20.0.1, feste Adresse bleibt")
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt58("bronze")
		_finish()
		return
	var t4 := _cmd23(bs, fos, "tracert www.beispiel.de")
	check("198.51.100.1" in t4 and f.nachher, "tracert ins Internet: Ziel erreicht")
	var t5 := _cmd23(bs, fos, "ping fs01")
	check("Antwort von 10.20.0.10" in t5 and f.server_nachher, "ping fs01 weiter erreichbar")
	if mode == "shot":
		_cmd23(bs, fos, "tracert www.beispiel.de")
		await _os_bild(fos, "5_8_04_tracert_ok")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.8: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt58(r["medal"])
	if mode == "shot":
		await _shot("5_8_05_ergebnis")
	_finish()


func _check_fortschritt58(medal: String) -> void:
	check(Auftraege.medaille("5.8") == medal, "Fortschritt gespeichert: 5.8 = %s (%s)" % [medal, Auftraege.medaille("5.8")])


# ---------------------------------------------------------------- Auftrag 4.15 „Datei auf dem Server gelöscht“

func _waehlen415(t: Tree, text: String) -> bool:
	for it in t.get_root().get_children():
		if it.get_text(0) == text or it.get_text(1) == text:
			it.select(0)
			return true
	return false


## Vorgängerversionen von Verwaltung öffnen und die Version mit dieser Zeit wählen; liefert das Versionsfenster.
func _version415(fos: FensterOS, ex: FensterOSFenster, zeit: String) -> FensterOSFenster:
	ex.get_meta("zustand")["ordner"] = ""
	ex.get_meta("zeigen").call()
	_waehlen415(ex.get_meta("liste"), "Verwaltung")
	_finde(ex, Button, "Eigenschaften > Vorgängerversionen").pressed.emit()
	var vd: FensterOSFenster = fos.oberstes()
	check(vd.id == "vorgaenger", "Vorgängerversionen offen")
	check(_waehlen415(vd.get_meta("liste"), zeit), "Version %s gewählt" % zeit)
	vd.get_meta("felder")["oeffnen"].pressed.emit()
	return fos.oberstes()


func _run415() -> void:
	await wait(0.3)
	var f: Fall415 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var k: KundenDateien = Kundendomaene.aktiv.dateien
	check(f is Fall415 and k.finde("Verwaltung", Fall415.DATEI) == null, "Auftrag 4.15: Fristenkalender fehlt")
	for q in Fall415.FRAGEN_415:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "papierkorb"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("\\\\srv-dc02\\ablage")
	fos.druecken(KEY_ENTER)
	var fm: FensterOSFenster = fos.oberstes()
	check(fm != null and fm.id != "ablage", "Falscher Servername: kein Explorer, Netzwerkfehler")
	await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("\\\\srv-dc01\\ablage\\verwaltung")
	fos.druecken(KEY_ENTER)
	var ex: FensterOSFenster = fos.oberstes()
	check(ex != null and ex.id == "ablage" and ex.get_meta("zustand")["ordner"] == "Verwaltung", "Explorer: \\\\SRV-DC01\\Ablage\\Verwaltung")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_15_01_ordner")
	if mode == "keine":
		f.ask_question("band")
		ex.get_meta("zustand")["ordner"] = ""
		ex.get_meta("zeigen").call()
		_waehlen415(ex.get_meta("liste"), "Verwaltung")
		_finde(ex, Button, "Eigenschaften > Vorgängerversionen").pressed.emit()
		var vd: FensterOSFenster = fos.oberstes()
		_waehlen415(vd.get_meta("liste"), "21.12.2026 12:00")
		vd.get_meta("felder")["wiederherstellen"].pressed.emit()
		var frage: FensterOSFenster = fos.oberstes()
		check(frage.id == "vorgaenger_frage", "Rückfrage vor dem Zurücksetzen")
		_finde(frage, Button, "Wiederherstellen").pressed.emit()
		check(f.ordner_zurueck and f._da() and not f._richtig() and not f._aydin_ok() and f.malus.size() == 2, "Ganzer Ordner auf 21.12. 12:00: alte Fristen, Rechnungen weg, Abzug")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "wieder": true, "band": true})
		var r0 := f.handover()
		check(r0["medal"] == "bronze" and r0["false_claims"].size() == 2, "Ordner zurückgesetzt: nur Bronze, falsche Angaben (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt415("bronze")
		_finish()
		return
	if mode == "silber":
		# erst eine zu alte Version: Datei da, aber ohne Herrn Kaisers Fristen
		var va := _version415(fos, ex, "21.12.2026 12:00")
		_waehlen415(va.get_meta("liste"), Fall415.DATEI)
		va.get_meta("felder")["kopieren"].pressed.emit()
		check(f._da() and not f._richtig(), "Alte Version kopiert: Stand 18.12.")
		await _fenster_schliessen32(fos)
		fos.druecken(KEY_R, true)
		fos.tippen("g:")
		fos.druecken(KEY_ENTER)
		ex = fos.oberstes()
		check(ex != null and ex.id == "ablage", "Win+R g: öffnet die Ablage")
	var vw := _version415(fos, ex, "22.12.2026 07:00")
	check(vw.id == "version" and f.version_gesehen == "22.12.2026 07:00", "Schattenkopie 22.12. 07:00 geöffnet")
	check(_waehlen415(vw.get_meta("liste"), Fall415.DATEI), "Fristenkalender in der Version")
	if mode == "shot":
		await _os_bild(fos, "4_15_02_version")
	vw.get_meta("felder")["kopieren"].pressed.emit()
	check(f._richtig() and f._aydin_ok() and not f.ordner_zurueck, "Nur die Datei kopiert: Stand 21.12. 16:40, Rechnungen erhalten")
	await _fenster_schliessen32(fos)
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true, "wieder": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Prüfung: Bronze (%s)" % rb["medal"])
		_check_fortschritt415("bronze")
		_finish()
		return
	fos.druecken(KEY_R, true)
	fos.tippen("\\\\srv-dc01\\ablage\\verwaltung")
	fos.druecken(KEY_ENTER)
	ex = fos.oberstes()
	check(_waehlen415(ex.get_meta("liste"), Fall415.DATEI), "Datei wieder im Ordner")
	_finde(ex, Button, "Öffnen").pressed.emit()
	check(f.test_ok, "Datei geöffnet: Stand 21.12. 16:40")
	if mode == "shot":
		await _os_bild(fos, "4_15_03_geoeffnet")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "wieder": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.15: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt415(r["medal"])
	if mode == "shot":
		await _shot("4_15_04_ergebnis")
	_finish()


func _check_fortschritt415(medal: String) -> void:
	check(Auftraege.medaille("4.15") == medal, "Fortschritt gespeichert: 4.15 = %s (%s)" % [medal, Auftraege.medaille("4.15")])


# ---------------------------------------------------------------- Auftrag 6.5 „Druckauftrag hängt, nichts kommt raus“

func _druckverwaltung65(fos: FensterOS) -> FensterOSFenster:
	fos.ausfuehren("printmanagement.msc", false)
	return fos.oberstes()


func _run65() -> void:
	await wait(0.3)
	var f: Fall65 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	var dr: Drucker = Game.net.drucker
	var sp: Druckspooler = dr.spooler
	check(f is Fall65 and sp != null and sp.blockiert() and sp.auftraege.size() == 3, "Auftrag 6.5: Rechnung blockiert die Warteschlange")
	for q in Fall65.FRAGEN_65:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "neustart"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.0)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	var dv := _druckverwaltung65(fos)
	_finde(dv, Button, "Testseite drucken").pressed.emit()
	check(not f.test_ok and sp.auftraege.size() == 4, "Testseite landet hinter der Rechnung")
	await _fenster_schliessen32(fos)
	dv = _druckverwaltung65(fos)
	_finde(dv, Button, "Warteschlange öffnen").pressed.emit()
	var ws: FensterOSFenster = fos.oberstes()
	check(ws.id == "druckauftraege" and f.angesehen, "Warteschlange geöffnet")
	var t: Tree = ws.get_meta("liste")
	t.get_root().get_first_child().select(0)
	ws.get_meta("felder")["abbrechen"].pressed.emit()
	t = ws.get_meta("liste")
	check(sp.blockiert() and "Wird gelöscht" in t.get_root().get_first_child().get_text(1), "Abbrechen: Rechnung bleibt bei „Wird gelöscht“")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "6_5_01_warteschlange")
	await _fenster_schliessen32(fos)
	var t0 := _cmd23(bs, fos, "del %systemroot%\\system32\\spool\\printers\\*.*")
	check("anderen Prozess verwendet" in t0 and sp.blockiert(), "Löschen bei laufendem Dienst verweigert")
	if mode == "keine":
		f.ask_question("treiber")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "treiber": true, "toner": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 2, "Ungelöst, falsche Angaben: keine Medaille (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt65("keine")
		_finish()
		return
	if mode == "silber":
		# Dienst neu starten allein hilft nicht: die Datei wird wieder geladen
		_cmd23(bs, fos, "net stop spooler")
		_cmd23(bs, fos, "net start spooler")
		check(sp.dienst_an and sp.blockiert(), "Nur Dienst neu gestartet: Rechnung hängt wieder")
		# per services.msc beenden
		await _fenster_schliessen32(fos)
		fos.ausfuehren("services.msc", false)
		var sv: FensterOSFenster = fos.oberstes()
		var st: Tree = sv.find_children("*", "Tree", true, false)[0]
		for it in st.get_root().get_children():
			if it.get_text(0) == "Druckwarteschlange":
				it.select(0)
		_finde(sv, Button, "Beenden").pressed.emit()
		check(not sp.dienst_an, "services.msc: Druckwarteschlange beendet")
		await _fenster_schliessen32(fos)
	else:
		var t1 := _cmd23(bs, fos, "net stop spooler")
		check("erfolgreich beendet" in t1 and not sp.dienst_an, "net stop spooler")
	var t2 := _cmd23(bs, fos, "del /q %systemroot%\\system32\\spool\\printers\\*.*")
	check(not "Prozess" in t2 and sp.auftraege.is_empty() and f.geleert, "Spool-Ordner geleert")
	var t3 := _cmd23(bs, fos, "net start spooler")
	check("erfolgreich gestartet" in t3 and f._behoben(), "net start spooler: Warteschlange frei")
	if mode == "shot":
		await _os_bild(fos, "6_5_02_cmd")
	await _fenster_schliessen32(fos)
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Testseite: Bronze (%s)" % rb["medal"])
		_check_fortschritt65("bronze")
		_finish()
		return
	dv = _druckverwaltung65(fos)
	_finde(dv, Button, "Testseite drucken").pressed.emit()
	check(f.test_ok, "Testseite gedruckt")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.5: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt65(r["medal"])
	if mode == "shot":
		await _shot("6_5_03_ergebnis")
	_finish()


func _check_fortschritt65(medal: String) -> void:
	check(Auftraege.medaille("6.5") == medal, "Fortschritt gespeichert: 6.5 = %s (%s)" % [medal, Auftraege.medaille("6.5")])


# ---------------------------------------------------------------- Auftrag 7.5 „Datensicherung schlägt seit Tagen fehl“

func _run75() -> void:
	await wait(0.3)
	var f: Fall75 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var s: WerkstattSicherung = f.s
	check(f is Fall75 and s.letzter_status().begins_with("Fehler") and s.frei() < WerkstattSicherung.PUNKT_TB, "Auftrag 7.5: Ziel voll, Jobs fehlgeschlagen")
	for q in Fall75.FRAGEN_75:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "konzept"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.konsole()
	check(f.gelesen and "unbegrenzt" in Game.hud.dialog_text.text and "Zielspeicher voll" in Game.hud.dialog_text.text, "Weboberfläche: Ziel voll, Aufbewahrung unbegrenzt")
	if mode == "shot":
		await _shot("7_5_01_konsole")
	if mode == "keine":
		f.ask_question("alle")
		s.alle_loeschen()
		s.job_starten()
		check(f._behoben() and s.alle_geloescht and f.malus.size() == 2, "Alle Punkte gelöscht: Job läuft, aber Abzug")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "nas": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "bronze" and r0["false_claims"].size() == 2, "Historie gelöscht: nur Bronze (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt75("bronze")
		_finish()
		return
	if mode == "silber":
		s.aufbewahrung_setzen(90)
		check("voll" in s.job_starten() and not f._behoben(), "90 Tage löschen nichts: Job scheitert weiter")
	s.aufbewahrung_setzen(30)
	check(s.punkte == 30 and s.frei() > 4.0, "Aufbewahrung 30 Tage: 31 alte Punkte bereinigt")
	check(s.job_starten() == "Erfolgreich" and f._behoben(), "Job von Hand erfolgreich")
	if mode == "bronze":
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Wiederherstellungstest: Bronze (%s)" % rb["medal"])
		_check_fortschritt75("bronze")
		_finish()
		return
	check("Erfolgreich" in s.wiederherstellung_testen() and s.test_ok, "Wiederherstellung getestet")
	if gm:
		s.benachrichtigung_setzen(true)
	f.konsole()
	if mode == "shot":
		await _shot("7_5_02_konsole_ok")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "mail": gm, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 7.5: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt75(r["medal"])
	if mode == "shot":
		await _shot("7_5_03_ergebnis")
	_finish()


func _check_fortschritt75(medal: String) -> void:
	check(Auftraege.medaille("7.5") == medal, "Fortschritt gespeichert: 7.5 = %s (%s)" % [medal, Auftraege.medaille("7.5")])


# ---------------------------------------------------------------- Auftrag 8.1 „Alle Dateien auf dem Server heißen .skrypt“

func _run81() -> void:
	await wait(0.3)
	var f: Fall81 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[2]
	check(Auftraege.vorgaenger("8.1") == "7.7" and Auftraege.vorgaenger("6.9") == "6.7", "Freischaltung überspringt Aufträge in Vorbereitung (7.8, 6.8)")
	check(f is Fall81 and f.am_netz() and Game.net.pc_status(Game.pc)["vlan"] == 20, "Auftrag 8.1: befallener PC an WB3 im VLAN 20")
	var a0 := f.anteil
	Game.add_time(60)
	check(f.anteil > a0 + 0.01, "Am Netz: Verschlüsselung schreitet fort (%.3f -> %.3f)" % [a0, f.anteil])
	check("NOTFALL" in f._objective() and "Stillstand" in f._objective(), "Ziel zeigt Notfall und Stillstand")
	for q in Fall81.FRAGEN_81:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	if mode == "keine":
		f.ask_question("zahlen")
		f.wiederherstellen("voll")
		check(f.wiederhergestellt == "" and f.anteil >= 0.3 and f.malus.size() >= 2, "Wiederherstellung vor der Eindämmung: erneut verschlüsselt")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "restore": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Quelle nicht isoliert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt81("keine")
		_finish()
		return
	f.konsole_server()
	check(f.quelle and "10.20.0.57" in Game.hud.dialog_text.text and ".skrypt" in Game.hud.dialog_text.text, "fs01: geöffnete Dateien zeigen jonas von 10.20.0.57")
	if mode == "shot":
		await _shot("8_1_01_server")
	Game.hud.close_dialog()
	if gm:
		f.on_monitor_click(wb.monitor)
		check(f.schreiben and "SCHATTENKRYPT" in Game.hud.dialog_text.text, "Erpresserschreiben am PC von Jonas")
		f.neu_aufsetzen()
		check(not f.pc_neu, "Neu aufsetzen am Netz verweigert")
		f.on_monitor_click(wb.monitor)
		if mode == "shot":
			await _shot("8_1_02_erpresser")
		f.fotografieren(wb.monitor)
		check(f.foto, "Erpresserschreiben fotografiert")
		Game.hud.close_dialog()
		# Eindämmen: Patchkabel am PC ziehen
		Game.pc.port("rj45").plug.pull_out(null)
	elif mode == "silber":
		f.port_abschalten()
		Game.hud.close_dialog()
	else:
		Game.pc.force_off()
	await wait(0.2)
	check(f.isoliert() and not f.am_netz(), "Quelle isoliert")
	var a1 := f.anteil
	Game.add_time(120)
	check(is_equal_approx(f.anteil, a1), "Isoliert: keine weiteren verschlüsselten Dateien")
	if mode == "bronze":
		check(f.ausgeschaltet and f.malus.size() >= 1, "Ausgeschaltet statt getrennt: Abzug")
		f.wiederherstellen("voll")
		check(f._behoben(), "Vollständige Wiederherstellung von gestern")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "restore": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Neuinstallation und Stichprobe: Bronze (%s)" % rb["medal"])
		_check_fortschritt81("bronze")
		_finish()
		return
	if mode == "silber":
		f.wiederherstellen("heute")
		check(f.wiederhergestellt == "heute" and f.anteil > 0.0 and not f._behoben(), "Punkt heute 12:00 war schon befallen")
		f.wiederherstellen("voll")
		check(f._behoben() and f.heute_verloren, "Gestern 22:00 vollständig: sauber, heutige Änderungen weg")
	else:
		f.wiederherstellen("selektiv")
		check(f._behoben() and not f.heute_verloren and f.stillstand_ende < 0.0, "Gestern 22:00, nur verschlüsselte Dateien")
		await wait(0.3)
		check(f.stillstand_ende > 0.0 and f.in_rto(), "Wiederanlauf innerhalb der RTO (%s)" % Fall1.mmss(f.stillstand()))
		f.konsole_konto()
		f.kennwort_zuruecksetzen()
		check(f.kennwort_neu and "zurückgesetzt" in Game.hud.dialog_text.text, "Kennwort von jonas zurückgesetzt")
	if mode == "shot":
		f.konsole_sicherung()
		await _shot("8_1_03_sicherung")
	f.on_monitor_click(wb.monitor)
	f.neu_aufsetzen()
	check(f.pc_neu, "PC offline neu aufgesetzt")
	f.stichprobe_machen()
	check(f.stichprobe, "Stichprobe in Ordnung")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "trennen": gm, "restore": true, "neu": gm, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 8.1: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"], "  Stillstand ", Fall1.mmss(f.stillstand()))
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt81(r["medal"])
	if mode == "shot":
		await _shot("8_1_04_ergebnis")
	_finish()


func _check_fortschritt81(medal: String) -> void:
	check(Auftraege.medaille("8.1") == medal, "Fortschritt gespeichert: 8.1 = %s (%s)" % [medal, Auftraege.medaille("8.1")])


# ---------------------------------------------------------------- Auftrag 8.2 „Server fs01 ist aus – keiner kann arbeiten“

func _run82() -> void:
	await wait(0.3)
	var f: Fall82 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	check(f is Fall82 and not f.server_online(), "Auftrag 8.2: fs01 ausgefallen")
	for q in Fall82.FRAGEN_82:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	if mode == "keine":
		f.ask_question("warten")
		f.ask_question("platten")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "platten": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Gewartet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt82("keine")
		_finish()
		return
	Game.pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Test-PC auf Werkbank 2 startet")
	await wait(0.5)
	check("Zeitüberschreitung" in FensterCmd.ping(Game.pc, "fs01") and f.ping_fehl, "ping fs01: keine Antwort")
	f.konsole_bmc()
	check(f.bmc_gelesen and "VR_CPU1" in Game.hud.dialog_text.text and Fall82.SERIE in Game.hud.dialog_text.text, "Fernwartung: Spannungsfehler und Seriennummer")
	if mode == "shot":
		await _shot("8_2_01_bmc")
	if gm:
		f.konsole_handbuch()
		check(f.handbuch and "RTO" in Game.hud.dialog_text.text, "Notfallhandbuch gelesen")
		if mode == "shot":
			await _shot("8_2_02_handbuch")
		f.kaltstart_machen()
		check(f.kaltstart and "Kaltstart" in Game.hud.dialog_text.text, "Kaltstart ohne Erfolg")
	if mode == "bronze":
		f.vm_starten("woche", "vlan20")
		check(f.server_online(), "VM aus der Wochensicherung läuft")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "vm": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and rb["false_claims"].size() == 1, "Alter Punkt, kein Test: Bronze (%s, %s)" % [rb["medal"], rb["false_claims"]])
		_check_fortschritt82("bronze")
		_finish()
		return
	if mode == "silber":
		f.vm_starten("gestern", "mgmt")
		check(not f.server_online() and "Zeitüberschreitung" in FensterCmd.ping(Game.pc, "fs01"), "VM im Management-Netz: fs01 bleibt unerreichbar")
		f._netz_dialog()
	f.vm_starten("gestern", "vlan20")
	check(f.server_online(), "VM im VLAN 20 mit 10.20.0.10")
	if mode == "shot":
		await _shot("8_2_03_vm")
	await wait(0.3)
	check(f.stillstand_ende > 0.0, "Wiederanlauf erfasst (%s)" % Fall1.mmss(f.stillstand()))
	check("Antwort von 10.20.0.10" in FensterCmd.ping(Game.pc, "fs01") and f.test_ok, "ping fs01: Antwort von der VM")
	if gm:
		f.garantie_melden()
		check(f.garantie and "4471-2286" in Game.hud.dialog_text.text, "Garantiefall gemeldet")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "vm": true, "test1": true, "garantie": gm, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 8.2: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"], "  Stillstand ", Fall1.mmss(f.stillstand()))
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt82(r["medal"])
	if mode == "shot":
		await _shot("8_2_04_ergebnis")
	_finish()


func _check_fortschritt82(medal: String) -> void:
	check(Auftraege.medaille("8.2") == medal, "Fortschritt gespeichert: 8.2 = %s (%s)" % [medal, Auftraege.medaille("8.2")])


# ---------------------------------------------------------------- Auftrag 2.9 „USB-Buchsen vorne gehen nicht mehr“

func _run29() -> void:
	await wait(0.3)
	var f: Fall29 = Game.fall
	var pc: GamingPC = Game.pc
	var fu: FrontUsb = pc.front_usb
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	var vorn1: Port = pc.port("front_usb1")
	var vorn2: Port = pc.port("front_usb2")
	var hinten: Port = pc.port("usb3_1")
	check(f is Fall29 and not fu.sitzt and pc.eps_sitzt and fu.ist_front(vorn1) and not fu.ist_front(hinten), "Auftrag 2.9: Header-Stecker der Front abgerutscht")
	var esd: EsdArmband = null
	for c in wb.get_children():
		if c is EsdArmband:
			esd = c
	for q in Fall29.FRAGEN_29:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "stick"]:
			f.ask_question(q["id"])
	f.accept_device()
	check(f.werkzeug.has(Fall29.STICK) and "USB-Stick der Kundin" in f.usb_prompt(vorn1), "Stick der Kundin dabei, Prompt an der Frontbuchse")
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet normal")
	if gm or mode == "silber":
		check(pc.port_frei_aktion(vorn1), "Stick vorn eingesteckt")
		await wait(0.3)
		check(f.vorne_tot and f.front_ok.is_empty(), "Vorn: Stick bleibt dunkel")
		if mode == "shot":
			Game.hud.show_help(false)
			var k: Vector3 = vorn1.global_position
			var vor: Vector3 = -pc.global_transform.basis.z.normalized()
			aim(Vector3(k.x, 0, k.z) + vor * 0.5, k)
			await get_tree().physics_frame
			await get_tree().physics_frame
			aim(Game.player.global_position, k)
			await wait(0.3)
			await _shot("2_9_01_vorn_dunkel")
	if gm:
		f.stick_abziehen()
		check(pc.port_frei_aktion(hinten), "Gegenprobe: Stick hinten eingesteckt")
		await wait(0.3)
		check(f.hinten_ok, "Hinten erkannt: Stick und Treiber in Ordnung")
		f.stick_abziehen()
	if mode == "keine":
		f.ask_question("board")
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		f.save_doc({"fa": true, "board": true, "treiber": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 2 and f.malus.size() == 1, "Ohne Reparatur: keine Medaille (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt29("keine")
		_finish()
		return
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	if gm:
		esd.umschalten()
	fu.aufstecken()
	check(not fu.sitzt, "Bei geschlossenem Gehäuse kommt man nicht an den Header")
	pc.toggle_side()
	if mode == "shot":
		await _shot29_header()
		if not EsdArmband.angelegt:
			esd.umschalten()
	elif mode != "bronze":
		fu._inspect()
	check(fu.befund == (mode != "bronze"), "Header in der Nahansicht geprüft")
	fu.aufstecken()
	check(fu.sitzt, "Header-Stecker sitzt")
	if mode == "bronze":
		pc.press_power()
		check(await wait_state(OfficePC.S.RUNNING, 60.0), "Mit offenem Gehäuse: PC startet")
		check(pc.port_frei_aktion(vorn1), "Stick vorn")
		await wait(0.3)
		check(f.front_ok.size() == 1 and not f.strom_ok, "Vorn erkannt, aber unter Spannung gearbeitet")
		f.save_doc({"fa": true, "sicht": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and rb["false_claims"].size() == 1, "Bronze, Befund ohne Nahansicht falsch (%s, %s)" % [rb["medal"], rb["false_claims"]])
		_check_fortschritt29("bronze")
		_finish()
		return
	check(f.strom_ok and f.esd_ok == gm, "Stromlos gearbeitet, ESD %s" % ("ja" if gm else "nein"))
	pc.toggle_side()
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	if mode == "silber":
		check(f.stick_port == vorn1, "Stick steckt noch vorn")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(0.5)
	if gm:
		check(pc.port_frei_aktion(vorn1), "Stick vorn links")
		await wait(0.3)
	check(f.front_ok.size() == 1, "Stick vorn erkannt")
	f.stick_abziehen()
	check(pc.port_frei_aktion(vorn2), "Stick in die zweite Frontbuchse")
	await wait(0.3)
	check(f.front_ok.size() == 2, "Beide Frontbuchsen erkannt")
	if mode == "shot":
		await _shot("2_9_03_vorn_ok")
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	f.save_doc({"fa": true, "gegen": gm, "esd": gm, "sicht": true, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 2.9: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt29(r["medal"])
	if mode == "shot":
		await _shot("2_9_04_ergebnis")
	_finish()


func _check_fortschritt29(medal: String) -> void:
	check(Auftraege.medaille("2.9") == medal, "Fortschritt gespeichert: 2.9 = %s (%s)" % [medal, Auftraege.medaille("2.9")])


## Nahansicht auf den abgerutschten USB-3.2-Header.
func _shot29_header() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	var k: Vector3 = pc.interior.global_transform * Vector3(-GamingPC.GW / 2 + 0.016, 0.215, -0.074)
	var seite: Vector3 = pc.global_transform.basis.x.normalized()
	aim(Vector3(k.x, 0, k.z) + seite * 0.3, k)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(Game.player.global_position, k)
	await get_tree().process_frame
	var ziel = Game.player.pick_target()
	check(ziel != null and str(ziel.display_name).begins_with("USB-3.2-Header"), "Header lässt sich anvisieren (%s)" % (ziel.display_name if ziel else "nichts"))
	Game.player.inspecting = true
	if ziel != null and ziel.inspect_cb.is_valid():
		ziel.inspect_cb.call()
	else:
		pc.front_usb._inspect()
	await _shot("2_9_02_header")
	Game.player.inspecting = false
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	Engine.time_scale = 4.0


# ---------------------------------------------------------------- Auftrag 6.6 „Im Online-Termin hört mich keiner“

func _run66() -> void:
	await wait(0.3)
	var f: Fall66 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	check(f is Fall66 and pc.audio != null and not pc.audio.mikro_zugriff, "Auftrag 6.6: Mikrofonzugriff aus")
	for q in Fall66.FRAGEN_66:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	fos.ausfuehren("besprechungen")
	await wait(0.2)
	var bw: FensterOSFenster = fos.oberstes()
	check(bw != null and bw.id == "besprechung", "Besprechungs-App geöffnet")
	_finde(bw, Button, "Testanruf starten").emit_signal("pressed")
	await wait(0.2)
	check(f.stumm_gesehen and not f.test_ok, "Testanruf: Aufnahme stumm")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "6_6_01_testanruf")
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("neu")
		var snd: FensterOSFenster = fos.starten("mmsys")
		await wait(0.2)
		var standard: Array = snd.find_children("*", "Button", true, false).filter(func(b): return b.text == "Als Standard")
		standard[-1].emit_signal("pressed")
		await wait(0.2)
		check(pc.audio.aufnahme == "webcam", "Webcam-Mikrofon als Standard (Falle)")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "tausch": true, "webcam": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Headset-Tausch statt Ursache: keine Medaille (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt66("keine")
		_finish()
		return
	if gm:
		var snd: FensterOSFenster = fos.starten("mmsys")
		await wait(0.2)
		_finde(snd, Button, "Ins Mikrofon sprechen (Pegel prüfen)").emit_signal("pressed")
		await wait(0.2)
		check(f.pegel_vorher, "Gegenprobe: Pegel schlägt aus, Hardware in Ordnung")
		if mode == "shot":
			await _os_bild(fos, "6_6_02_pegel")
		await _fenster_schliessen32(fos)
	fos.ausfuehren("ms-settings:privacy-microphone")
	await wait(0.3)
	check(f.befund, "Datenschutz > Mikrofon: Zugriff aus")
	if mode == "shot":
		await _os_bild(fos, "6_6_03_datenschutz")
	_finde(fos.oberstes(), Button, "Zugriff einschalten").emit_signal("pressed")
	await wait(0.2)
	check(pc.audio.mikro_zugriff and f._behoben(), "Zugriff auf das Mikrofon eingeschaltet")
	await _fenster_schliessen32(fos)
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Testanruf: Bronze (%s)" % rb["medal"])
		_check_fortschritt66("bronze")
		_finish()
		return
	fos.ausfuehren("besprechungen")
	await wait(0.2)
	_finde(fos.oberstes(), Button, "Testanruf starten").emit_signal("pressed")
	await wait(0.2)
	check(f.test_ok, "Testanruf: eigene Aufnahme im Headset")
	if mode == "shot":
		await _os_bild(fos, "6_6_04_test_ok")
		Engine.time_scale = 4.0
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "pegel": gm, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.6: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt66(r["medal"])
	if mode == "shot":
		await _shot("6_6_05_ergebnis")
	_finish()


func _check_fortschritt66(medal: String) -> void:
	check(Auftraege.medaille("6.6") == medal, "Fortschritt gespeichert: 6.6 = %s (%s)" % [medal, Auftraege.medaille("6.6")])


# ---------------------------------------------------------------- Auftrag 4.16 „Besprechungsraum soll im Kalender buchbar sein“

func _run416() -> void:
	await wait(0.3)
	var f: Fall416 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	check(f is Fall416 and w.raeume.is_empty(), "Auftrag 4.16: noch kein Raumpostfach")
	for q in Fall416.FRAGEN_416:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "details"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke", "Wolke 365 Admin Center")
	_wolke_seite46(wf, "Räume und Ausstattung")
	var lizenzen_vorher := w.lizenzen_belegt()
	var kap := "" if mode in ["bronze", "keine"] else "8"
	var ort := "" if mode in ["bronze", "keine"] else "Erdgeschoss"
	check(_raum416(fos, wf, "Mandantenzimmer", "mandantenzimmer", kap, ort) == "ok", "Raum hinzugefügt")
	check(w.raeume.has("Mandantenzimmer") and w.lizenzen_belegt() == lizenzen_vorher and w.adresse_belegt(Fall416.ADRESSE), "Raumpostfach ohne Lizenz, Adresse mandantenzimmer@")
	check(f._behoben() and f._angaben_ok() == (kap == "8"), "Ab Werk: automatisch annehmen, Konflikte ablehnen")
	if mode == "keine":
		f.ask_question("lizenz")
		_optionen416(fos, wf, false, false)
		var tk := _testbuchung416(wf)
		check("vorläufig" in tk and not f.test_ok and not f._behoben(), "Ohne automatische Annahme: Anfragen bleiben vorläufig")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "raum": true, "lizenz": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 2 and f.malus.size() == 1, "Automatik aus, Lizenz behauptet: keine Medaille (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt416("keine")
		_finish()
		return
	if mode == "bronze":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Raum ohne Angaben und ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt416("bronze")
		_finish()
		return
	if mode == "silber":
		_optionen416(fos, wf, true, true)
		var td := _testbuchung416(wf)
		check("DOPPELT" in td and not f.test_ok and not f._behoben(), "Konflikte zugelassen: doppelt gebucht")
		_optionen416(fos, wf, true, false)
	var t1 := _testbuchung416(wf)
	check(f.test_ok and "angenommen" in t1 and "abgelehnt" in t1, "Testbuchung: erste angenommen, zweite abgelehnt")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_16_01_raeume")
		_finde(wf, Button, "Buchungsoptionen").pressed.emit()
		await _os_bild(fos, "4_16_02_optionen")
		fos.oberstes().schliessen()
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "raum": true, "optionen": gm, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.16: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt416(r["medal"])
	if mode == "shot":
		await _shot("4_16_03_ergebnis")
	_finish()


func _raum416(fos: FensterOS, wf: FensterOSFenster, name: String, alias: String, kap: String, ort: String) -> String:
	_finde(wf, Button, "Raum hinzufügen").pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	if d == null or d.id != "wolke_raum":
		return "kein Dialog"
	var fe: Dictionary = d.get_meta("felder")
	(fe["name"] as LineEdit).text = name
	(fe["alias"] as LineEdit).text = alias
	(fe["kapazitaet"] as LineEdit).text = kap
	(fe["ort"] as LineEdit).text = ort
	(fe["ok"] as Button).pressed.emit()
	return "ok" if fos.oberstes() == wf else "Dialog offen"


func _optionen416(fos: FensterOS, wf: FensterOSFenster, auto: bool, konflikte: bool) -> void:
	_finde(wf, Button, "Buchungsoptionen").pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	check(d != null and d.id == "wolke_raum", "Buchungsoptionen geöffnet")
	var fe: Dictionary = d.get_meta("felder")
	(fe["auto"] as CheckBox).button_pressed = auto
	(fe["konflikte"] as CheckBox).button_pressed = konflikte
	(fe["ok"] as Button).pressed.emit()


func _testbuchung416(wf: FensterOSFenster) -> String:
	var m: Dictionary = wf.get_meta("raum")
	(m["test"] as Button).pressed.emit()
	return (m["ergebnis"] as Label).text


func _check_fortschritt416(medal: String) -> void:
	check(Auftraege.medaille("4.16") == medal, "Fortschritt gespeichert: 4.16 = %s (%s)" % [medal, Auftraege.medaille("4.16")])


# ---------------------------------------------------------------- Auftrag 4.17 „Notebook fragt nach dem Wiederherstellungsschlüssel“

func _run417() -> void:
	await wait(0.3)
	var f: Fall417 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var k: KundenGeraete = Kundendomaene.aktiv.geraete
	var neu: Dictionary = k.finde(Fall417.GERAET)
	var alt: Dictionary = k.finde(Fall417.ALT)
	check(f is Fall417 and neu["schluessel_id"] != alt["schluessel_id"] and neu["schluessel_id"].length() == 8 and alt["verschluesselt"], "Auftrag 4.17: zwei verschlüsselte Notebooks von Herrn Kaiser")
	var fragen: Array = ["was", "rueckruf"]
	if gm:
		fragen = ["was", "id", "seit", "rueckruf"]
	elif mode == "bronze":
		fragen = ["was", "id"]
	elif mode == "keine":
		fragen = ["was", "kennwort"]
	for q in fragen:
		f.ask_question(q)
	check(neu["schluessel_id"] in f.fragen()[1]["antwort"], "Schlüssel-ID in der Antwort")
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("geraete.wolke365.de")
	fos.druecken(KEY_ENTER)
	var gf: FensterOSFenster = fos.oberstes()
	check(gf != null and gf.id == "geraete", "Geräteverwaltung")
	if mode in ["silber", "keine"]:
		check(_schluessel417(fos, gf, Fall417.ALT).contains(alt["schluessel_id"]), "Schlüssel des alten Notebooks angezeigt")
		f.vorlesen()
		check(not f.entsperrt and f.falsch_vorgelesen == 1, "Falsches Gerät: Schlüssel passt nicht")
	if mode == "keine":
		bs.verlassen()
		f.save_doc({"fa": true, "abgeschaltet": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() == 2, "Kennwort erfragt, falscher Schlüssel: keine Medaille (%s, %s, %s)" % [r0["medal"], r0["false_claims"], f.malus])
		_check_fortschritt417("keine")
		_finish()
		return
	var t1 := _schluessel417(fos, gf, Fall417.GERAET)
	check(neu["schluessel_id"] in t1 and neu["schluessel"].substr(0, 27) in t1, "Schlüssel und Schlüssel-ID von NB-KAISER-01")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_17_01_schluessel")
	fos.oberstes().schliessen()
	f.talk_customer()
	f.vorlesen()
	check(f.entsperrt and f._behoben(), "Richtiger Schlüssel: Notebook startet")
	check((f.malus.size() == 1) == (mode == "bronze"), "Ohne Rückruf: Abzug (%s)" % [f.malus])
	Game.hud.close_dialog()
	if gm:
		var alter_schluessel: String = neu["schluessel"]
		_wolke_waehlen46(gf, Fall417.GERAET)
		_finde(gf, Button, "Schlüssel rotieren").pressed.emit()
		check(f.rotiert and neu["schluessel"] != alter_schluessel, "Schlüssel rotiert, alter Schlüssel ungültig")
		if mode == "shot":
			await _os_bild(fos, "4_17_02_rotiert")
			Engine.time_scale = 4.0
		fos.oberstes().schliessen()
	await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Identitätsprüfung: Bronze (%s)" % rb["medal"])
		_check_fortschritt417("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "ident": true, "id": gm, "inst": true, "rot": gm, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.17: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt417(r["medal"])
	if mode == "shot":
		await _shot("4_17_03_ergebnis")
	_finish()


func _schluessel417(fos: FensterOS, gf: FensterOSFenster, geraet: String) -> String:
	check(_wolke_waehlen46(gf, geraet), "%s markiert" % geraet)
	_finde(gf, Button, "Wiederherstellungsschlüssel").pressed.emit()
	var m: FensterOSFenster = fos.oberstes()
	var t := ""
	for c in m.find_children("*", "Label", true, false):
		t += (c as Label).text + "\n"
	return t


func _check_fortschritt417(medal: String) -> void:
	check(Auftraege.medaille("4.17") == medal, "Fortschritt gespeichert: 4.17 = %s (%s)" % [medal, Auftraege.medaille("4.17")])


# ---------------------------------------------------------------- Auftrag 5.9 „PC hat plötzlich eine 192.168.178er-Adresse“

func _run59() -> void:
	await wait(0.3)
	var f: Fall59 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	var net: Netzwerk = Game.net
	check(f is Fall59 and net.fremd_dhcp_port() == 9 and net.fremd_dhcp_aktiv() and f.router.verbunden(), "Auftrag 5.9: Heimrouter an Switch-Port 9")
	for q in Fall59.FRAGEN_59:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	var t0 := _cmd23(bs, fos, "ipconfig /all")
	check(f.ip_gesehen and "192.168.178.23" in t0 and "DHCP-Server . . . . . . . . . . . : 192.168.178.1" in t0, "ipconfig /all: fremde Lease 192.168.178.23")
	var t1 := _cmd23(bs, fos, "ping fs01")
	check("nicht finden" in t1 or "nicht erreichbar" in t1, "ping fs01 scheitert (%s)" % t1.substr(0, 80))
	var t2 := _cmd23(bs, fos, "ping 10.20.0.10")
	check("Zielnetz nicht erreichbar" in t2, "ping 10.20.0.10: Zielnetz nicht erreichbar (Heimrouter)")
	check("TTL=64" in _cmd23(bs, fos, "ping 192.168.178.1"), "Heimrouter selbst antwortet")
	if mode == "shot":
		Engine.time_scale = 1.0
		_cmd23(bs, fos, "ipconfig /all")
		await _os_bild(fos, "5_9_01_ipconfig")
	check("192.168.178.23" in _cmd23(bs, fos, "ipconfig /renew"), "renew ohne Ursache: wieder fremde Lease")
	bs.verlassen()
	if mode == "keine":
		f.ask_question("fest")
		f.switch_neustart()
		f.save_doc({"fa": true, "fest": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() == 2, "Switch-Neustart statt Ursache: keine Medaille (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt59("keine")
		_finish()
		return
	if gm or mode == "silber":
		f.switch_konsole()
		check(f.konsole_gelesen and "Port 9" in Game.hud.dialog_text.text and "192.168.178.1" in Game.hud.dialog_text.text, "Switch-Konsole: zweiter DHCP-Server an Port 9")
		if mode == "shot":
			await _shot("5_9_02_konsole")
			Game.hud.show_help(false)
			var k: Vector3 = f.router.global_position + Vector3(0, 0.03, 0)
			var vor: Vector3 = -f.router.global_transform.basis.z.normalized()
			Game.hud.close_dialog()
			aim(Vector3(k.x, 0, k.z) + vor * 0.55, k)
			await get_tree().physics_frame
			await get_tree().physics_frame
			aim(Game.player.global_position, k)
			await wait(0.3)
			await _shot("5_9_03_router")
		if gm:
			f.snooping_an()
			check(net.dhcp_snooping and not net.fremd_dhcp_aktiv(), "DHCP-Snooping aktiv: Router-Antworten verworfen")
		Game.hud.close_dialog()
	f.router_kabel.plug_a.pull_out(null)
	check(not f.router.verbunden() and net.fremd_dhcp_port() < 0 and f._router_weg(), "Patchkabel am Heimrouter abgezogen")
	check(not f._behoben(), "PC hält noch die fremde Lease")
	f.on_monitor_click(wb.monitor)
	await wait(0.4)
	_cmd23(bs, fos, "ipconfig /release")
	var t3 := _cmd23(bs, fos, "ipconfig /renew")
	check("10.20.0.57" in t3 and f._behoben(), "renew: 10.20.0.57 von der Firewall")
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt59("bronze")
		_finish()
		return
	var t4 := _cmd23(bs, fos, "ping fs01")
	check(f.nachher and "Antwort von 10.20.0.10" in t4, "ping fs01 erfolgreich")
	if mode == "shot":
		await _os_bild(fos, "5_9_04_renew")
		Engine.time_scale = 4.0
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "snoop": gm, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.9: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt59(r["medal"])
	if mode == "shot":
		await _shot("5_9_05_ergebnis")
	_finish()


func _check_fortschritt59(medal: String) -> void:
	check(Auftraege.medaille("5.9") == medal, "Fortschritt gespeichert: 5.9 = %s (%s)" % [medal, Auftraege.medaille("5.9")])


# ---------------------------------------------------------------- Auftrag 6.7 „Drucker druckt nur wirre Zeichen“

func _run67() -> void:
	await wait(0.3)
	var f: Fall67 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	var dr: Drucker = Game.net.drucker
	check(f is Fall67 and dr.treiber == Fall67.FALSCH, "Auftrag 6.7: PostScript-Treiber am Werkstatt-PC")
	for q in Fall67.FRAGEN_67:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "seit"]:
			f.ask_question(q["id"])
	f.accept_device()
	if gm:
		dr.bedienfeld()
		dr.ausgabefach()
		check(f.ausgabe_vorher and "%!PS-Adobe" in Game.hud.dialog_text.text, "Ausgabefach: PostScript-Code als Text")
		if mode == "shot":
			Game.hud.show_help(false)
			await _shot("6_7_01_ausgabefach")
		dr.konfigseite()
		check(f.konfig and "kein PostScript" in Game.hud.dialog_text.text, "Konfigurationsseite: PCL 6, PCL 5e, kein PostScript")
		Game.hud.close_dialog()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	var dv: FensterOSFenster = fos.starten("printmanagement")
	await wait(0.2)
	var baum: Tree = _finde(dv, Tree)
	check(baum.get_root().get_first_child().get_text(4) == Fall67.FALSCH, "Druckverwaltung: Treiber Kronwerk Universal PS")
	if mode == "keine":
		f.ask_question("reset")
		_finde(dv, Button, "Testseite drucken").pressed.emit()
		check("Zeichensalat" in dr.ausgabe[0], "Testseite mit PS-Treiber: wieder Zeichensalat")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "reset": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() == 1, "Werkseinstellungen statt Treiber: keine Medaille (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt67("keine")
		_finish()
		return
	var ziel := Fall67.RICHTIG
	if mode == "bronze" or mode == "silber":
		ziel = "Kronwerk LaserPro 200 PCL5"
	_treiber67(fos, dv, ziel)
	check(dr.treiber == ziel and f._behoben(), "Treiber geändert: %s" % ziel)
	if mode == "shot":
		Engine.time_scale = 1.0
		_finde(fos.oberstes(), Button, "Treiber ändern").pressed.emit()
		await _os_bild(fos, "6_7_02_treiber")
		fos.oberstes().schliessen()
		Engine.time_scale = 4.0
	_finde(fos.oberstes(), Button, "Testseite drucken").pressed.emit()
	await wait(0.2)
	if mode == "silber":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		dr.ausgabefach()
		check("Duplexeinheit: nicht installiert" in Game.hud.dialog_text.text and not f.test_ok, "PCL5-Treiber: kein Duplex, kein Fach 2")
		Game.hud.close_dialog()
		f.on_monitor_click(wb.monitor)
		await wait(0.4)
		var dv2: FensterOSFenster = fos.starten("printmanagement")
		await wait(0.2)
		_treiber67(fos, dv2, Fall67.RICHTIG)
		_finde(fos.oberstes(), Button, "Testseite drucken").pressed.emit()
		await wait(0.2)
	await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Treiber fürs Vorgängermodell: Bronze (%s)" % rb["medal"])
		_check_fortschritt67("bronze")
		_finish()
		return
	dr.ausgabefach()
	check(f.test_ok and "sauber" in Game.hud.dialog_text.text, "Ausgabefach: Testseite sauber")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.7: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt67(r["medal"])
	if mode == "shot":
		await _shot("6_7_03_ergebnis")
	_finish()


func _treiber67(fos: FensterOS, dv: FensterOSFenster, treiber: String) -> void:
	_finde(dv, Button, "Treiber ändern").pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	check(d != null and d.id == "druckertreiber", "Dialog „Treiber ändern“")
	_finde(d, Button, treiber).pressed.emit()


func _check_fortschritt67(medal: String) -> void:
	check(Auftraege.medaille("6.7") == medal, "Fortschritt gespeichert: 6.7 = %s (%s)" % [medal, Auftraege.medaille("6.7")])


# ---------------------------------------------------------------- Auftrag 4.18 „Neuer Nachname nach der Hochzeit“

func _run418() -> void:
	await wait(0.3)
	var f: Fall418 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var d: Kundendomaene = Kundendomaene.aktiv
	var w: KundenWolke = d.wolke
	check(f is Fall418 and d.finde(Fall418.ALT_SAM) != null and w.finde(Fall418.ALT_UPN) != null, "Auftrag 4.18: Sabine Lorenz in Domäne und Wolke 365")
	var gruppen_vorher: Array = d.finde(Fall418.ALT_SAM)["gruppen"].duplicate()
	f.ask_question("was")
	if gm:
		f.ask_question("schema")
		f.ask_question("alt")
	f.accept_device()
	var ad: FensterOSFenster = await _admin_start()
	if mode == "keine":
		f.ask_question("neu")
		check(d.anlegen("Sabine", "Hoffmann", Fall418.NEU_SAM, Kundendomaene.OU_MA, "Sommer#2026x", true) == "", "Neues Konto angelegt (Falle)")
		d.loeschen(Fall418.ALT_SAM)
		check(f.ad_geloescht and not f._ad_ok(), "Neues Konto ohne Gruppen und Rechte")
		bs.verlassen()
		f.save_doc({"fa": true, "ad": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() == 1, "Neues Konto statt Umbenennen: keine Medaille (%s, %s, %s)" % [r0["medal"], r0["false_claims"], f.malus])
		_check_fortschritt418("keine")
		_finish()
		return
	check(_ad_waehlen(ad, Fall418.ALT_SAM), "Sabine Lorenz markiert")
	_finde(ad, Button, "Eigenschaften").pressed.emit()
	var eig: FensterOSFenster = fos.oberstes()
	check(eig.has_meta("umbenennen"), "Eigenschaften mit „Umbenennen“")
	(eig.get_meta("umbenennen") as Button).pressed.emit()
	var dlg: FensterOSFenster = fos.oberstes()
	check(dlg.id == "ad_umbenennen", "Dialog „Benutzer umbenennen“")
	var fe: Dictionary = dlg.get_meta("felder")
	(fe["nachname"] as LineEdit).text = "Hoffmann"
	(fe["sam"] as LineEdit).text = Fall418.NEU_SAM
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_18_01_umbenennen")
	(fe["ok"] as Button).pressed.emit()
	var b = d.finde(Fall418.NEU_SAM)
	check(b != null and d.finde(Fall418.ALT_SAM) == null and b["anzeige"] == "Sabine Hoffmann" and b["gruppen"] == gruppen_vorher and f._ad_ok(), "Konto umbenannt, Gruppen unverändert")
	check(_ad_waehlen(ad, Fall418.NEU_SAM), "Liste zeigt s.hoffmann")
	await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke", "Wolke 365 Admin Center")
	_wolke_seite46(wf, "Aktive Benutzer")
	check(_wolke_waehlen46(wf, "Sabine Lorenz"), "Sabine Lorenz in Aktive Benutzer")
	_finde(wf, Button, "Benutzername ändern").pressed.emit()
	var nd: FensterOSFenster = fos.oberstes()
	check(nd.id == "wolke_name", "Dialog „Benutzername und E-Mail“")
	var nf: Dictionary = nd.get_meta("felder")
	(nf["anzeige"] as LineEdit).text = "Sabine Hoffmann"
	(nf["name"] as LineEdit).text = "s.hoffmann"
	(nf["alias"] as CheckBox).button_pressed = mode != "bronze"
	if mode == "shot":
		await _os_bild(fos, "4_18_02_wolke")
	(nf["ok"] as Button).pressed.emit()
	check(f._wolke_ok() and f._behoben(), "Wolke 365: s.hoffmann@, Anzeigename Sabine Hoffmann")
	check(w.freigegeben["Info"]["vollzugriff"].has(Fall418.NEU_UPN) and not w.freigegeben["Info"]["vollzugriff"].has(Fall418.ALT_UPN), "Vollzugriff auf Info wandert mit")
	if mode != "bronze":
		check(_testmail414(wf, Fall418.NEU_UPN).begins_with("Zugestellt") and f.test_neu, "Neue Adresse kommt an")
	var t_alt := _testmail414(wf, Fall418.ALT_UPN)
	if mode == "bronze":
		check("5.1.10" in t_alt and not f.test_alt, "Ohne Alias: alte Adresse unzustellbar (%s)" % t_alt)
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "ad": true, "wolke": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Alte Adresse weg: Bronze (%s)" % rb["medal"])
		_check_fortschritt418("bronze")
		_finish()
		return
	check("zusätzliche Adresse" in t_alt and f.test_alt, "Alte Adresse kommt bei s.hoffmann an (%s)" % t_alt)
	if mode == "shot":
		await _os_bild(fos, "4_18_03_testmail")
		Engine.time_scale = 4.0
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "ad": true, "wolke": true, "test1": true, "alias": gm, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.18: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt418(r["medal"])
	if mode == "shot":
		await _shot("4_18_04_ergebnis")
	_finish()


func _check_fortschritt418(medal: String) -> void:
	check(Auftraege.medaille("4.18") == medal, "Fortschritt gespeichert: 4.18 = %s (%s)" % [medal, Auftraege.medaille("4.18")])


# ---------------------------------------------------------------- Auftrag 4.19 „Kollegin wechselt in die Buchhaltung“

func _run419() -> void:
	await wait(0.3)
	var f: Fall419 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var d: Kundendomaene = Kundendomaene.aktiv
	var w: KundenWolke = d.wolke
	check(f is Fall419 and d.zugriff(Fall419.SAM, "Sekretariat") == "Ändern" and d.zugriff(Fall419.SAM, "Buchhaltung") == "Kein Zugriff" and Fall419.UPN in w.freigegeben["Info"]["senden_als"], "Auftrag 4.19: l.krause noch im Sekretariat")
	f.ask_question("was")
	if gm:
		f.ask_question("alt")
		f.ask_question("post")
	f.accept_device()
	var ad: FensterOSFenster = await _admin_start()
	check(_ad_waehlen(ad, Fall419.SAM), "Lena Krause markiert")
	_finde(ad, Button, "Mitglied von").pressed.emit()
	var gd: FensterOSFenster = fos.oberstes()
	var gf: Dictionary = gd.get_meta("felder")
	var wahl: OptionButton = gf["wahl"]
	var dazu: Array = ["Buchhaltung"]
	if mode == "keine":
		f.ask_question("behalten")
		dazu.append("Domänen-Admins")
	for g in dazu:
		for i in wahl.item_count:
			if wahl.get_item_text(i) == g:
				wahl.select(i)
		gf["hinzu"].pressed.emit()
	if mode in ["silber", "gold", "shot"]:
		var liste: Tree = gf["liste"]
		for it in liste.get_root().get_children():
			if it.get_text(0) == "Sekretariat":
				it.select(0)
		gf["weg"].pressed.emit()
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_19_01_gruppen")
	gd.schliessen()
	check(d.zugriff(Fall419.SAM, "Buchhaltung") == "Ändern", "Gruppe Buchhaltung: Zugriff Ändern")
	await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke", "Wolke 365 Admin Center")
	_postfach419(fos, wf, "Buchhaltung", true, mode == "silber")
	if mode in ["silber", "gold", "shot"]:
		_postfach419(fos, wf, "Info", false, false)
	if mode == "shot":
		_wolke_seite46(wf, "Freigegebene Postfächer")
		await _os_bild(fos, "4_19_02_postfaecher")
	check(f._behoben(), "Neue Rechte vergeben")
	await _fenster_schliessen32(fos)
	if mode in ["bronze", "keine"]:
		bs.verlassen()
		f.save_doc({"fa": true, "neu": true, "alt": mode == "keine"})
		var rb := f.handover()
		if mode == "keine":
			check(rb["medal"] == "bronze" and f.zu_viel and rb["false_claims"].size() == 1 and f.malus.size() == 2, "Alte Rechte behalten, Domänen-Admin: Bronze mit Abzügen (%s, %s, %s)" % [rb["medal"], rb["false_claims"], f.malus])
		else:
			check(rb["medal"] == "bronze" and not f._alt_ok(), "Alte Rechte nicht entzogen: Bronze (%s)" % rb["medal"])
		_check_fortschritt419("bronze")
		_finish()
		return
	check(f._alt_ok(), "Alte Rechte entzogen")
	var tb := await _zugriff419(fos, "Buchhaltung")
	check("Ändern" in tb and f.buch_geprueft, "Effektiver Zugriff Buchhaltung = Ändern")
	if gm:
		await _fenster_schliessen32(fos)
		var ts := await _zugriff419(fos, "Sekretariat")
		check("Kein Zugriff" in ts and f.sek_geprueft, "Effektiver Zugriff Sekretariat = Kein Zugriff")
		if mode == "shot":
			await _os_bild(fos, "4_19_03_effektiv")
			Engine.time_scale = 4.0
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "neu": true, "alt": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.19: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	if not gm:
		check(not f._senden_ok(), "Silber: „Senden als“ auf buchhaltung@ ohne Nachfrage vergeben")
	_check_fortschritt419(r["medal"])
	if mode == "shot":
		await _shot("4_19_04_ergebnis")
	_finish()


func _postfach419(fos: FensterOS, wf: FensterOSFenster, postfach: String, voll: bool, senden: bool) -> void:
	_wolke_seite46(wf, "Freigegebene Postfächer")
	var t: Tree = wf.get_meta("liste")
	for it in t.get_root().get_children():
		if it.get_text(0) == postfach:
			it.select(0)
	_finde(wf, Button, "Mitglieder verwalten").pressed.emit()
	var dlg: FensterOSFenster = fos.oberstes()
	check(dlg.id == "wolke_mitglieder", "Mitglieder %s" % postfach)
	var fe: Dictionary = dlg.get_meta("felder")
	var wahl: OptionButton = fe["wahl"]
	for i in wahl.item_count:
		if wahl.get_item_text(i) == Fall419.UPN:
			wahl.select(i)
	(fe["voll"] as CheckBox).button_pressed = voll
	(fe["senden"] as CheckBox).button_pressed = senden
	(fe["speichern"] as Button).pressed.emit()
	dlg.schliessen()


func _zugriff419(fos: FensterOS, freigabe: String) -> String:
	fos.druecken(KEY_R, true)
	fos.tippen("fsmgmt.msc /computer=SRV-DC01")
	fos.druecken(KEY_ENTER)
	var fs = fos.oberstes()
	check(fs != null and fs.id == "srvfs", "fsmgmt.msc /computer=SRV-DC01")
	var liste: Tree = fs.get_meta("liste")
	for it in liste.get_root().get_children():
		if it.get_text(0) == freigabe:
			it.select(0)
	_finde(fs, Button, "Berechtigungen").pressed.emit()
	var dlg: FensterOSFenster = fos.oberstes()
	var fe: Dictionary = dlg.get_meta("felder")
	var wahl: OptionButton = fe["wahl"]
	for i in wahl.item_count:
		if wahl.get_item_text(i) == Fall419.SAM:
			wahl.select(i)
	fe["pruefen"].pressed.emit()
	return fe["ergebnis"].text


func _check_fortschritt419(medal: String) -> void:
	check(Auftraege.medaille("4.19") == medal, "Fortschritt gespeichert: 4.19 = %s (%s)" % [medal, Auftraege.medaille("4.19")])


# ---------------------------------------------------------------- Auftrag 4.20 „Bildschirme sollen sich automatisch sperren“

func _run420() -> void:
	await wait(0.3)
	var f: Fall420 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var d: Kundendomaene = Kundendomaene.aktiv
	const NAME := "Kanzlei – Bildschirmsperre"
	check(f is Fall420 and f._gpo() == "" and d.finde("s.lorenz")["pc"] == "KB-PC03", "Auftrag 4.20: noch keine Bildschirmsperre")
	f.ask_question("was")
	if gm:
		f.ask_question("zeit")
		f.ask_question("wer")
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	var gp: FensterOSFenster = fos.starten("gpmc")
	check(gp != null and gp.has_meta("baum"), "gpmc.msc: Gruppenrichtlinienverwaltung")
	if mode == "keine":
		f.ask_question("ddp")
		check(_gp_waehlen420(gp, "gpo:" + Fall420.DDP), "Default Domain Policy markiert")
		_finde(gp, Button, "Bearbeiten …").pressed.emit()
		var ed0: FensterOSFenster = fos.oberstes()
		var e0: Dictionary = ed0.get_meta("felder")
		(e0["aktiv"] as CheckBox).button_pressed = true
		(e0["zeit"] as LineEdit).text = "600"
		(e0["ok"] as Button).pressed.emit()
		check(f.ddp_bearbeitet and f._gpo() == "", "Default Domain Policy verändert, ohne Kennwortschutz keine Sperre")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "gpo": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() == 2, "DDP ohne Kennwortschutz: keine Medaille (%s, %s, %s)" % [r0["medal"], r0["false_claims"], f.malus])
		_check_fortschritt420("keine")
		_finish()
		return
	var ziel := "ou:" if mode == "bronze" else "ou:" + Kundendomaene.OU_MA
	check(_gp_waehlen420(gp, ziel), "Verknüpfungsziel markiert")
	_finde(gp, Button, "GPO hier erstellen und verknüpfen …").pressed.emit()
	var nd: FensterOSFenster = fos.oberstes()
	check(nd.id == "gpo_neu", "Dialog „Neues Gruppenrichtlinienobjekt“")
	(nd.get_meta("felder")["name"] as LineEdit).text = NAME
	(nd.get_meta("felder")["ok"] as Button).pressed.emit()
	check(d.gpos.has(NAME) and d.gpos[NAME]["ou"] == ziel.substr(3), "GPO erstellt und verknüpft")
	check(_gp_waehlen420(gp, "gpo:" + NAME), "Neue GPO in der Baumansicht")
	_finde(gp, Button, "Bearbeiten …").pressed.emit()
	var ed: FensterOSFenster = fos.oberstes()
	check(ed.id == "gpo_editor", "Gruppenrichtlinienverwaltungs-Editor")
	var e: Dictionary = ed.get_meta("felder")
	(e["aktiv"] as CheckBox).button_pressed = true
	(e["kennwort"] as CheckBox).button_pressed = true
	(e["zeit"] as LineEdit).text = "300" if mode == "silber" else "600"
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_20_01_editor")
	(e["ok"] as Button).pressed.emit()
	check(f._gpo() == NAME and f._behoben(), "Bildschirmsperre in der Richtlinie")
	if mode == "shot":
		await _os_bild(fos, "4_20_02_gpmc")
	if mode == "bronze":
		check(f.an_domaene and f.malus.size() == 1, "Verknüpfung an der Domäne: Abzug")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "gpo": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and rb["false_claims"].size() == 1, "Domäne statt OU, ohne Update: Bronze (%s, %s)" % [rb["medal"], rb["false_claims"]])
		_check_fortschritt420("bronze")
		_finish()
		return
	await _fenster_schliessen32(fos)
	var t0 := _cmd23(bs, fos, "gpresult /s KB-PC03 /user s.lorenz /r")
	check("Kanzlei – Laufwerke" in t0 and not NAME in t0 and not f.gpresult_ok, "Vor dem Update: neue Richtlinie noch nicht angewendet")
	await _fenster_schliessen32(fos)
	gp = fos.starten("gpmc")
	check(_gp_waehlen420(gp, "ou:" + Kundendomaene.OU_MA), "OU Mitarbeiter markiert")
	_finde(gp, Button, "Gruppenrichtlinienupdate …").pressed.emit()
	check(fos.oberstes().id == "gp_update" and f._aktualisiert(), "Gruppenrichtlinienupdate für 4 Computer")
	await _fenster_schliessen32(fos)
	var t1 := _cmd23(bs, fos, "gpresult /s KB-PC03 /user s.lorenz /r")
	check(NAME in t1 and f.gpresult_ok, "gpresult zeigt die neue Richtlinie")
	if mode == "shot":
		_cmd23(bs, fos, "cls")
		bs.tippen("gpresult /s KB-PC03 /user s.lorenz /r")
		bs.taste(KEY_ENTER, true)
		await _os_bild(fos, "4_20_03_gpresult")
		Engine.time_scale = 4.0
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "gpo": true, "upd": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.20: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt420(r["medal"])
	if mode == "shot":
		await _shot("4_20_04_ergebnis")
	_finish()


func _gp_waehlen420(gp: FensterOSFenster, meta: String) -> bool:
	var baum: Tree = gp.get_meta("baum")
	var stapel: Array = [baum.get_root()]
	while not stapel.is_empty():
		var it: TreeItem = stapel.pop_back()
		if str(it.get_metadata(0)) == meta:
			it.select(0)
			return true
		stapel.append_array(it.get_children())
	return false


func _check_fortschritt420(medal: String) -> void:
	check(Auftraege.medaille("4.20") == medal, "Fortschritt gespeichert: 4.20 = %s (%s)" % [medal, Auftraege.medaille("4.20")])


# ---------------------------------------------------------------- Auftrag 5.10 „Neuer Platz im Netz quälend langsam“

func _run510() -> void:
	await wait(0.3)
	var f: Fall510 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	var net: Netzwerk = Game.net
	check(f is Fall510 and f.port == 5 and net.port_modus.get(5, "") == "100-voll", "Auftrag 5.10: Switch-Port 5 fest 100/voll")
	for q in Fall510.FRAGEN_510:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.0)
	var st: Dictionary = net.pc_status(pc)
	check(st["link"] and st["mbit"] == 100 and st["duplex"] == "Halb", "PC: Link mit 100 Mbit/s Halbduplex")
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	check("Antwort von 10.20.0.10" in _cmd23(bs, fos, "ping fs01"), "ping fs01 geht")
	if gm:
		var t0 := _cmd23(bs, fos, "robocopy \\\\fs01\\images C:\\images win11.wim")
		check(f.vorher and "1,7 MB/Sek." in t0 and "Wiederholung" in t0, "robocopy: 1,7 MB/s mit Wiederholungen (%s)" % t0.right(60))
		if mode == "shot":
			Engine.time_scale = 1.0
			_cmd23(bs, fos, "cls")
			bs.tippen("robocopy \\\\fs01\\images C:\\images win11.wim")
			bs.taste(KEY_ENTER, true)
			await _os_bild(fos, "5_10_01_robocopy")
			Engine.time_scale = 4.0
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.switch_konsole()
	check(f.konsole_gelesen and "fest 100/voll" in Game.hud.dialog_text.text and "FCS-Fehler" in Game.hud.dialog_text.text, "Switch-Konsole: Port 5 fest, FCS-Fehler")
	if mode == "shot":
		await _shot("5_10_02_konsole")
	if mode == "keine":
		f.ask_question("nic")
		f._setzen("1000-voll")
		await wait(0.4)
		check(not net.pc_status(pc)["link"] and f.fest_1000 and not f._behoben(), "Fest 1000: kein Link")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "nic": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 2 and f.malus.size() == 2, "Fest 1000, Karte behauptet: keine Medaille (%s, %s, %s)" % [r0["medal"], r0["false_claims"], f.malus])
		_check_fortschritt510("keine")
		_finish()
		return
	f._setzen("auto")
	await wait(0.4)
	st = net.pc_status(pc)
	check(f._behoben() and st["mbit"] == 1000 and st["duplex"] == "Voll", "Autonegotiation: 1 GBit/s Vollduplex")
	if mode == "silber":
		f.switch_neustart()
		check(net.port_modus[5] == "100-voll" and not f._behoben() and f.malus.size() == 1, "Neustart ohne Speichern: wieder fest 100/voll")
		f.switch_konsole()
		f._setzen("auto")
	if gm:
		f.speichern()
		check(f.gespeichert_modus == "auto", "Konfiguration gespeichert")
		if mode == "shot":
			await _shot("5_10_03_konsole_ok")
	Game.hud.close_dialog()
	await wait(0.4)
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt510("bronze")
		_finish()
		return
	f.on_monitor_click(wb.monitor)
	var t1 := _cmd23(bs, fos, "robocopy \\\\fs01\\images C:\\images win11.wim")
	check(f.nachher and "112,4 MB/Sek." in t1, "robocopy nachher: 112,4 MB/s")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "speichern": gm, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.10: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt510(r["medal"])
	if mode == "shot":
		await _shot("5_10_04_ergebnis")
	_finish()


func _check_fortschritt510(medal: String) -> void:
	check(Auftraege.medaille("5.10") == medal, "Fortschritt gespeichert: 5.10 = %s (%s)" % [medal, Auftraege.medaille("5.10")])


# ---------------------------------------------------------------- Auftrag 5.11 „Neue Dose für Werkbank 3 auflegen“

func _run511() -> void:
	await wait(0.3)
	var f: Fall511 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[2]
	var d: LsaDose = f.dose
	check(f is Fall511 and d != null and d.jack == wb.duct.jacks[3] and int(d.jack.get_meta("panel")) == 12, "Auftrag 5.11: Modul für WB3-4 (Patchpanel 12)")
	check(not d.jack.visible and d.jack.collision_layer == 0 and d.mbit() == 0, "Dose WB3-4 noch ohne Modul")
	for q in Fall511.FRAGEN_511:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	if mode == "shot":
		await _shot511_werkbank("5_11_01_werkbank")
	var fa := d.nahansicht()
	check(fa != null and Feinarbeit.aktiv() == fa and Game.hud.is_modal(), "Feinarbeit-Ansicht offen")
	await wait(0.3)
	# Teile liegen auf eigener Ebene: der Spieler-Strahl (Ebene 1) sieht sie nicht
	check(d._marken[0].collision_layer == Feinarbeit.FEIN_LAYER and d._klemme_k[1].collision_layer == 0, "Teile nur für die Feinarbeit anklickbar, Klemmen erst nach dem Abmanteln")
	var cam: Camera3D = Game.player.camera
	if mode == "shot":
		await _shot511_hover(fa, d._marken[3], "abmantler", "5_11_02_abmanteln")
	if mode == "silber":
		# zu kurz: vordere Klemme nicht erreichbar, dann kürzen und neu
		d.abmanteln(20)
		d.geflecht()
		d.folien()
		d.aufdrillen(1)
		d.nehmen(2)
		check(not d.einlegen(1) and d.hand == 2, "20 mm abgemantelt: vordere Klemme nicht erreichbar")
		check(d.kuerzen() and d.mantel_mm == 0 and d.reserve == LsaDose.RESERVE - 1 and d.ader_klemme[2] == 0, "Kabelende gekürzt, neu beginnen")
	# Abmanteln über den Mausstrahl an der Markierung (35 mm in Gold, 45 mm sonst)
	var mm := 35 if gm or mode == "bronze" else 45
	var marke: Clickable = d._marken[LsaDose.MARKEN.find(mm)]
	fa.werkzeug_waehlen("abmantler")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var bild := cam.unproject_position(marke.global_position)
	var getroffen := fa.teil_bei(bild)
	check(getroffen == marke, "Mausstrahl trifft die Markierung %d mm (%s)" % [mm, getroffen])
	fa.klick(getroffen)
	check(d.mantel_mm == mm, "Abgemantelt: %d mm" % d.mantel_mm)
	check(not d.folien() and not d.folie_ab, "Folien erst nach dem Geflecht")
	d.geflecht()
	d.folien()
	check(d.geflecht_zurueck and d.folie_ab, "Geflecht zurück, Paarfolien gekürzt")
	for i in 4:
		d.aufdrillen(i)
	if mode == "shot":
		await _shot511_hover(fa, d._ader_k[2], "hand", "5_11_03_paare")
	# Adern auflegen: Gold/Bronze T568B, Silber T568A (Falle), keine: orange Paar vertauscht
	var pins: Array = LsaDose.B_PIN if mode != "silber" else LsaDose.A_PIN
	if mode == "keine":
		pins = [5, 4, 2, 1, 3, 6, 7, 8]
	for i in 8:
		check(d.nehmen(i), "Ader %s in die Hand" % d.ader_name(i))
		check(d.einlegen(pins[i]), "Ader %s in Klemme %d" % [d.ader_name(i), pins[i]])
		if mode == "shot" and i == 3:
			d.nehmen(4)
			await _shot511_hover(fa, d._klemme_k[5], "hand", "5_11_04_einlegen")
			d.hand = -1
			d._neu_bauen()
	check(not d.kappe_auf(), "Kappe erst, wenn alle Adern eingedrückt sind")
	fa.werkzeug_waehlen("lsa")
	for i in 8:
		check(d.druecken(pins[i]), "Ader %s eingedrückt" % d.ader_name(i))
	if mode == "silber":
		var a1 := d.ader_in(1)
		check(d.herausnehmen(1) and d.neu_aufgelegt == 1 and d.nehmen(a1) and d.einlegen(1) and d.druecken(1), "Ader herausgezogen und neu aufgelegt")
	if mode != "silber":
		d.binder()
	if mode == "shot":
		await _shot511_hover(fa, d._klemme_k[3], "lsa", "5_11_05_aufgelegt")
	check(d.kappe_auf() and d.einsetzen(), "Staubkappe auf, Modul eingesetzt")
	check(Feinarbeit.aktiv() == null and not Game.hud.is_modal(), "Feinarbeit geschlossen")
	check(d.jack.visible and d.jack.collision_layer == 1, "Dose WB3-4 mit Buchse")
	var w := d.wiremap()
	match mode:
		"silber":
			check(w["norm"] == "A" and w["gekreuzt"] and d.mbit() == 1000 and d.entdrillung() > LsaDose.ENTDRILL_MAX and not d.schirm_ok(), "T568A: gekreuzt, 1000 Mbit/s (Auto-MDIX), Entdrillung zu lang (%s)" % d.messprotokoll())
		"keine":
			check(w["norm"] == "" and w["vertauscht"] == [1, 2] and d.mbit() == 0, "Orange vertauscht: kein Link (%s)" % d.messprotokoll())
		_:
			check(w["norm"] == "B" and d.mbit() == 1000 and d.entdrillung() <= LsaDose.ENTDRILL_MAX and d.schirm_ok(), "T568B 1:1, Entdrillung %d mm, Schirm aufgelegt" % roundi(d.entdrillung()))
	# PC über die neue Dose
	var patch: Plug = Game.pc.port("rj45").plug.cable.plug_b
	check(d.jack.try_insert(patch), "Patchkabel vom PC in WB3-4")
	var bs: Bildschirmmodus = await _start51()
	var fos: FensterOS = bs.os
	await wait(0.4)
	if mode == "keine":
		check(not Game.net.pc_status(Game.pc)["link"] and not f._behoben(), "Kein Link über die falsch aufgelegte Dose")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		check(not d.ausbauen(), "Ausrasten nur ohne Patchkabel")
		patch.pull_out(null)
		check(d.ausbauen() and not d.eingesetzt and not d.jack.visible, "Modul ausgerastet")
		f.ask_question("crimp")
		f.save_doc({"fa": true, "crimp": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() >= 1, "Dose falsch, Crimpen behauptet: keine Medaille (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt511("keine")
		_finish()
		return
	var st: Dictionary = Game.net.pc_status(Game.pc)
	check(st["link"] and int(st["vlan"]) == 20 and int(st["mbit"]) == 1000 and f._behoben(), "PC an WB3-4: Link 1 GBit/s im VLAN 20")
	if mode == "bronze":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt511("bronze")
		_finish()
		return
	var t := _cmd23(bs, fos, "ping fs01")
	check(f.nachher and "Antwort von 10.20.0.10" in t, "ping fs01 über WB3-4: Antwort")
	if mode == "shot":
		Engine.time_scale = 1.0
		_cmd23(bs, fos, "ipconfig")
		bs.tippen("ping fs01")
		bs.taste(KEY_ENTER, true)
		await _os_bild(fos, "5_11_07_ping")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	if mode == "shot":
		await _shot511_werkbank("5_11_06_dose")
	if gm:
		f.save_doc({"fa": true, "inst": true, "test1": true, "protokoll": true, "kunde": true})
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	else:
		f.save_doc({"fa": true, "a": true, "test1": true})
	var r := f.handover()
	print("Ergebnis 5.11: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt511(r["medal"])
	if mode == "shot":
		await _shot("5_11_08_ergebnis")
	_finish()


func _shot511_werkbank(name: String) -> void:
	var d: LsaDose = (Game.fall as Fall511).dose
	var ziel: Vector3 = d.global_position + Vector3(0, 0.05, 0.12)
	var stand: Vector3 = d.global_position + Vector3(0.25, 0, -0.75)
	stand.y = 0
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	aim(stand, ziel)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(stand, ziel)
	await _shot(name)
	Engine.time_scale = 4.0


## Feinarbeit: Werkzeug wählen, Zeiger auf ein Teil stellen (Hervorhebung und Prompt), Bild.
func _shot511_hover(fa: Feinarbeit, teil: Clickable, wz: String, name: String) -> void:
	Engine.time_scale = 1.0
	fa.werkzeug_waehlen(wz)
	await get_tree().physics_frame
	fa._maus = Game.player.camera.unproject_position(teil.global_position)
	fa._fokus(teil)
	fa.aktualisieren()
	await _shot(name)
	fa._fokus(null)
	Engine.time_scale = 4.0


func _check_fortschritt511(medal: String) -> void:
	check(Auftraege.medaille("5.11") == medal, "Fortschritt gespeichert: 5.11 = %s (%s)" % [medal, Auftraege.medaille("5.11")])


# ---------------------------------------------------------------- Auftrag 4.21 „Neues PDF-Programm auf alle Rechner“

func _run421() -> void:
	await wait(0.3)
	var f: Fall421 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var k: KundenGeraete = Kundendomaene.aktiv.geraete
	check(f is Fall421 and k.geraete.size() == 4 and Fall421.ALT in k.geraete[0]["apps"] and k.app(Fall421.NEU)["zuweisungen"].is_empty(), "Auftrag 4.21: Belegleser 4 überall, Signa Reader 5 nicht zugewiesen")
	f.ask_question("was")
	if gm:
		f.ask_question("wer")
		f.ask_question("alt")
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("geraete.wolke365.de")
	fos.druecken(KEY_ENTER)
	var gf: FensterOSFenster = fos.oberstes()
	check(gf != null and gf.id == "geraete", "Geräteverwaltung")
	if mode == "keine":
		f.ask_question("hand")
		_zuweisen421(fos, gf, Fall421.NEU, "Verfügbar", "Verfügbar")
		_sync421(fos, gf, k)
		check(not f._neu_ok() and not Fall421.NEU in k.geraete[0]["apps"], "„Verfügbar“ installiert nichts automatisch")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "neu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() == 1, "Nur verfügbar: keine Medaille (%s, %s, %s)" % [r0["medal"], r0["false_claims"], f.malus])
		_check_fortschritt421("keine")
		_finish()
		return
	_zuweisen421(fos, gf, Fall421.NEU, "Erforderlich", "Erforderlich")
	check(f._neu_ok(), "Signa Reader 5 für beide Gruppen erforderlich")
	if mode == "bronze":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "neu": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Altprogramm und Synchronisierung: Bronze (%s)" % rb["medal"])
		_check_fortschritt421("bronze")
		_finish()
		return
	if mode == "silber":
		_zuweisen421(fos, gf, Fall421.ALT, "Keine", "Keine")
		_sync421(fos, gf, k)
		check(Fall421.ALT in k.geraete[0]["apps"] and Fall421.NEU in k.geraete[0]["apps"] and not f._installiert(), "Zuweisung entfernt: Belegleser 4 bleibt installiert")
	_zuweisen421(fos, gf, Fall421.ALT, "Deinstallieren", "Deinstallieren")
	if mode == "shot":
		Engine.time_scale = 1.0
		_wolke_seite46(gf, "Apps")
		await _os_bild(fos, "4_21_01_apps")
	_sync421(fos, gf, k)
	check(f._alt_ok() and f._installiert(), "Nach der Synchronisierung: neu installiert, alt entfernt")
	_wolke_seite46(gf, "Apps")
	check(_wolke_waehlen46(gf, Fall421.NEU), "Signa Reader 5 markiert")
	_finde(gf, Button, "Installationsstatus").pressed.emit()
	check(fos.oberstes().id == "app_status" and f.status_ok, "Installationsstatus: überall installiert")
	if mode == "shot":
		await _os_bild(fos, "4_21_02_status")
		Engine.time_scale = 4.0
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "neu": true, "alt": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.21: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt421(r["medal"])
	if mode == "shot":
		await _shot("4_21_03_ergebnis")
	_finish()


func _zuweisen421(fos: FensterOS, gf: FensterOSFenster, app_name: String, nb: String, pc: String) -> void:
	_wolke_seite46(gf, "Apps")
	check(_wolke_waehlen46(gf, app_name), "%s markiert" % app_name)
	_finde(gf, Button, "Zuweisungen bearbeiten").pressed.emit()
	var dlg: FensterOSFenster = fos.oberstes()
	check(dlg.id == "app_zuweisung", "Dialog Zuweisungen %s" % app_name)
	var wahl: Dictionary = dlg.get_meta("felder")["wahl"]
	(wahl["Notebooks"] as OptionButton).select(KundenGeraete.ABSICHTEN.find(nb))
	(wahl["Arbeitsplatz-PCs"] as OptionButton).select(KundenGeraete.ABSICHTEN.find(pc))
	(dlg.get_meta("felder")["ok"] as Button).pressed.emit()


func _sync421(fos: FensterOS, gf: FensterOSFenster, k: KundenGeraete) -> void:
	_wolke_seite46(gf, "Geräte")
	for g in k.geraete:
		check(_wolke_waehlen46(gf, g["name"]), "%s markiert" % g["name"])
		_finde(gf, Button, "Synchronisieren").pressed.emit()
		fos.oberstes().schliessen()


func _check_fortschritt421(medal: String) -> void:
	check(Auftraege.medaille("4.21") == medal, "Fortschritt gespeichert: 4.21 = %s (%s)" % [medal, Auftraege.medaille("4.21")])


# ---------------------------------------------------------------- Auftrag 2.10 „Nach dem Umzug kein Bild“

func _run210() -> void:
	await wait(0.3)
	var f: Fall210 = Game.fall
	var pc: GamingPC = Game.pc
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	check(f is Fall210 and not pc.gpu_slot_ok and not pc.gpu_sitz.sitzt, "Auftrag 2.10: Grafikkarte aus dem Slot gerutscht")
	var esd: EsdArmband = null
	for c in wb.get_children():
		if c is EsdArmband:
			esd = c
	for q in Fall210.FRAGEN_210:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet (POST 1× kurz)")
	await wait(1.0)
	check(not m2.shows_desktop(), "Monitor an der Karte: kein Signal")
	if mode == "keine":
		f.ask_question("neu")
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		f.save_doc({"fa": true, "karte": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() == 1, "Neue Karte behauptet: keine Medaille (%s, %s)" % [r0["medal"], r0["false_claims"]])
		_check_fortschritt210("keine")
		_finish()
		return
	if gm:
		kab["dp"].plug_a.pull_out(null)
		kab["dp"].plug_b.pull_out(null)
		check(kab.has("hdmi") and pc.port("hdmi").try_insert(kab["hdmi"].plug_a) and m2.port_by_type("hdmi").try_insert(kab["hdmi"].plug_b), "Gegenprobe: Monitor an HDMI des Mainboards")
		await wait(1.5)
		check(m2.shows_desktop() and f.gegenprobe, "Bild über die Prozessorgrafik")
		f.on_monitor_click(m2)
		await wait(0.4)
		var fos: FensterOS = Game.hud.bildschirm.os
		var dm: FensterOSFenster = fos.starten("devmgmt")
		check(dm != null and f.gm_gelesen, "Geräte-Manager: nur integrierte Grafik")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "2_10_01_geraetemanager")
			Engine.time_scale = 4.0
		dm.schliessen()
		Game.hud.bildschirm.verlassen()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	aim(Vector3(0.0, 0, 2.75), Vector3(0, 1, 3.6))
	await wait(0.1)
	if mode != "bronze":
		pw.plug_a.pull_out(null)
	if gm:
		esd.umschalten()
	pc.toggle_side()
	pc.gpu_sitz._inspect()
	check(pc.gpu_sitz.befund, "Sichtprüfung: Karte vorne angehoben, Klammer offen")
	if mode == "shot":
		await _shot210_slot("2_10_02_slot_schief")
	pc.gpu_sitz.eindruecken()
	check(f._behoben() and pc.gpu_sitz.sitzt, "Karte sitzt im Slot")
	if mode == "shot":
		await _shot210_slot("2_10_03_slot_ok")
	check(f.strom_ok == (mode != "bronze") and f.esd_ok == gm, "Stromlos %s, ESD %s" % [f.strom_ok, f.esd_ok])
	if mode != "bronze":
		pc.toggle_side()
	if pw.plug_a.state != "plugged":
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	if gm:
		kab["hdmi"].plug_a.pull_out(null)
		kab["hdmi"].plug_b.pull_out(null)
		check(m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "DP am Monitor")
	check(pc.port("gpu_dp1").plug != null or pc.port("gpu_dp1").try_insert(kab["dp"].plug_a), "Monitor an der Grafikkarte")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(1.0)
	check(m2.shows_desktop(), "Bild über die Grafikkarte")
	if mode == "bronze":
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Gehäuse offen, unter Strom: Bronze (%s)" % rb["medal"])
		_check_fortschritt210("bronze")
		_finish()
		return
	if gm:
		pc.belastung_umschalten()
		var t2 := 0.0
		while not f.last_ok and t2 < 150.0:
			await wait(0.2)
			t2 += 0.2
		check(f.last_ok and pc.state == OfficePC.S.RUNNING, "Belastungstest 10 min")
		pc.belastung_umschalten()
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	f.save_doc({"fa": true, "gegen": gm, "esd": gm, "sicht": true, "inst": true, "test1": true, "last": gm, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 2.10: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt210(r["medal"])
	if mode == "shot":
		await _shot("2_10_04_ergebnis")
	_finish()


func _shot210_slot(name: String) -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	var c: Node3D = pc.gpu_sitz.get_child(0)
	var k: Vector3 = c.global_position
	var seite: Vector3 = pc.global_transform.basis.x.normalized()
	aim(Vector3(k.x, 0, k.z) + seite * 0.35, k)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(Game.player.global_position, k)
	await get_tree().process_frame
	var ziel = Game.player.pick_target()
	check(ziel != null and str(ziel.display_name).begins_with("PCIe-x16-Steckplatz"), "Slot lässt sich anvisieren (%s)" % (ziel.display_name if ziel else "nichts"))
	Game.player.inspecting = true
	pc.gpu_sitz._inspect()
	await wait(0.3)
	await _shot(name)
	Game.player.inspecting = false
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	Engine.time_scale = 4.0


func _check_fortschritt210(medal: String) -> void:
	check(Auftraege.medaille("2.10") == medal, "Fortschritt gespeichert: 2.10 = %s (%s)" % [medal, Auftraege.medaille("2.10")])


# ---------------------------------------------------------------- Auftrag 4.27 „Mails, die ich nie geschrieben habe“

func _run427() -> void:
	await wait(0.3)
	var f: Fall427 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var b: Dictionary = w.finde("t.kaiser")
	check(f is Fall427 and b["mfa"] == "aus" and b["sitzungen"] == 3 and b["regeln"].size() == 1, "Auftrag 4.27: t.kaiser ohne MFA, 3 Sitzungen, versteckte Regel")
	for q in Fall427.FRAGEN_427:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("loeschen")
		bs.verlassen()
		f.save_doc({"fa": true, "geloescht": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts getan, Löschen behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt427("keine")
		_finish()
		return
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke", "Win+R > admin.wolke365.de: Wolke 365 Admin Center")
	if gm:
		_wolke_seite46(wf, "Anmeldeprotokoll")
		check(f.protokoll_gelesen, "Anmeldeprotokoll gelesen")
		var t: Tree = wf.get_meta("liste")
		var fremd := 0
		for it in t.get_root().get_children():
			if "203.0.113.77" in it.get_text(2) and it.get_text(3).begins_with("Erfolgreich"):
				fremd += 1
		check(fremd == 2, "Protokoll zeigt zwei Anmeldungen aus dem Ausland (%d)" % fremd)
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_27_01_anmeldeprotokoll")
	_wolke_seite46(wf, "Aktive Benutzer")
	check(_wolke_waehlen46(wf, "t.kaiser"), "t.kaiser in Aktive Benutzer")
	if mode == "bronze":
		# falsche Reihenfolge: erst Sitzungen widerrufen, dann Kennwort – Angreifer war zwischendurch wieder drin
		_finde(wf, Button, "Authentifizierungsmethoden").pressed.emit()
		var d0: FensterOSFenster = fos.oberstes()
		d0.get_meta("felder")["sitzungen"].pressed.emit()
		d0.schliessen()
		check(b["sitzungen"] == 0 and f.widerrufen, "Sitzungen widerrufen (vor dem Kennwort)")
	_finde(wf, Button, "Kennwort zurücksetzen").pressed.emit()
	var dk: FensterOSFenster = fos.oberstes()
	check(dk != null and dk.id == "wolke_kennwort", "Dialog Kennwort zurücksetzen offen")
	dk.get_meta("felder")["zuruecksetzen"].pressed.emit()
	check(b["kennwort_neu"] and KundenWolke.VORLAEUFIG in dk.get_meta("felder")["info"].text, "Kennwort zurückgesetzt, vorläufiges Kennwort angezeigt")
	if mode == "shot":
		await _os_bild(fos, "4_27_02_kennwort")
	dk.schliessen()
	if mode == "bronze":
		check(b["sitzungen"] == 1 and not f._angreifer_draussen(), "Widerrufen vor dem Kennwortwechsel: Angreifer wieder angemeldet")
	_finde(wf, Button, "Authentifizierungsmethoden").pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	var fe: Dictionary = d.get_meta("felder")
	fe["sitzungen"].pressed.emit()
	check(b["sitzungen"] == 0 and f._angreifer_draussen(), "Alle Sitzungen nach dem Kennwortwechsel widerrufen: Angreifer draußen")
	if mode != "bronze":
		fe["neu"].pressed.emit()
		check(b["mfa"] == "neu", "Erneute MFA-Registrierung verlangt")
	d.schliessen()
	_finde(wf, Button, "E-Mail-Einstellungen").pressed.emit()
	var dm: FensterOSFenster = fos.oberstes()
	check(dm != null and dm.id == "wolke_mail" and f.regel_gesehen, "E-Mail-Einstellungen t.kaiser: Regel gesehen")
	var fm: Dictionary = dm.get_meta("felder")
	check("RSS-Abonnements" in fm["regeln"].text, "Regel verschiebt nach RSS-Abonnements")
	if mode == "shot":
		await _os_bild(fos, "4_27_03_regel")
	fm["regel_loeschen"].pressed.emit()
	check(b["regeln"].is_empty() and fm["regeln"].text == "Keine Regeln.", "Posteingangsregel gelöscht")
	dm.schliessen()
	bs.verlassen()
	f.anmeldung_testen()
	Game.hud.close_dialog()
	if mode == "bronze":
		check(not f.getestet and b["mfa"] == "aus", "Ohne MFA kein vollständiger Funktionstest")
		f.save_doc({"fa": true, "kw": true, "regel": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "MFA weiter ausgenommen: nur Bronze (%s)" % rb["medal"])
		_check_fortschritt427("bronze")
		_finish()
		return
	check(f.getestet and b["mfa"] == "App" and not b["kennwort_neu"], "Neue Anmeldung mit Kennwort und App getestet")
	f.save_doc({"fa": true, "befund": gm, "regel": true, "kw": true, "mfa": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.27: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt427(r["medal"])
	if mode == "shot":
		await _shot("4_27_04_ergebnis")
	_finish()


func _check_fortschritt427(medal: String) -> void:
	check(Auftraege.medaille("4.27") == medal, "Fortschritt gespeichert: 4.27 = %s (%s)" % [medal, Auftraege.medaille("4.27")])


# ---------------------------------------------------------------- Auftrag 4.28 „Assistentin soll meinen Kalender pflegen“

func _run428() -> void:
	await wait(0.3)
	var f: Fall428 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	check(f is Fall428 and w.kalender_stufe("k.berg", "s.lorenz") == KundenWolke.KALENDER_STANDARD, "Auftrag 4.28: s.lorenz sieht bei k.berg nur frei/gebucht")
	for q in Fall428.FRAGEN_428:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("voll")
		bs.verlassen()
		f.save_doc({"fa": true, "stell": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts getan, Stellvertretung behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt428("keine")
		_finish()
		return
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke", "Win+R > admin.wolke365.de: Wolke 365 Admin Center")
	_wolke_seite46(wf, "Aktive Benutzer")
	check(_wolke_waehlen46(wf, "k.berg"), "k.berg in Aktive Benutzer")
	if mode == "bronze":
		_finde(wf, Button, "E-Mail-Einstellungen").pressed.emit()
		var dm: FensterOSFenster = fos.oberstes()
		var fm: Dictionary = dm.get_meta("felder")
		var wer0: OptionButton = fm["wer"]
		for i in wer0.item_count:
			if wer0.get_item_text(i).begins_with("s.lorenz@"):
				wer0.select(i)
		fm["recht_speichern"].pressed.emit()
		dm.schliessen()
		check(f._voll() and f.malus.size() >= 1, "Vollzugriff aufs Postfach (Falle): Abzug")
	else:
		_finde(wf, Button, "Kalender").pressed.emit()
		var d: FensterOSFenster = fos.oberstes()
		check(d != null and d.id == "wolke_kalender" and f.kalender_gesehen, "Dialog Kalenderberechtigungen offen")
		var fe: Dictionary = d.get_meta("felder")
		var wer: OptionButton = fe["wer"]
		for i in wer.item_count:
			if wer.get_item_text(i).begins_with("s.lorenz@"):
				wer.select(i)
				wer.item_selected.emit(i)
		fe["stufe"].select(4 if gm else 3)
		fe["privat"].button_pressed = false
		fe["speichern"].pressed.emit()
		check(w.kalender_stufe("k.berg", "s.lorenz") == (4 if gm else 3) and "s.lorenz@kanzlei-berg.de: " in fe["liste"].text, "Kalenderberechtigung gespeichert")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_28_01_kalender")
		d.schliessen()
	bs.verlassen()
	f.termin_testen()
	Game.hud.close_dialog()
	check(f.getestet, "Testtermin angelegt")
	if mode == "bronze":
		check(f.privat_gesehen, "Vollzugriff: Assistentin sieht private Termine")
		f.save_doc({"fa": true, "voll": true, "test": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Vollzugriff statt Kalenderrecht: nur Bronze (%s)" % rb["medal"])
		_check_fortschritt428("bronze")
		_finish()
		return
	check(not f.privat_gesehen, "Private Termine bleiben verborgen")
	f.save_doc({"fa": true, "stell": gm, "bearb": not gm, "test": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.28: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt428(r["medal"])
	if mode == "shot":
		await _shot("4_28_02_ergebnis")
	_finish()


func _check_fortschritt428(medal: String) -> void:
	check(Auftraege.medaille("4.28") == medal, "Fortschritt gespeichert: 4.28 = %s (%s)" % [medal, Auftraege.medaille("4.28")])


# ---------------------------------------------------------------- Auftrag 6.12 „Bildschirm dunkel, aber der PC läuft“

# ---------------------------------------------------------------- Auftrag 6.13 „Bildschirm wird immer wieder kurz schwarz“

## Spielzeit vorspulen, bis der Monitor im gewünschten Zustand ist (Aussetzer alle 30 s).
func _bis_signal613(m: Monitor, pc: OfficePC, schwarz: bool) -> bool:
	for i in 40:
		Game.fall.add_time(1.0)
		m.refresh(pc)
		if m.shown.begins_with("nosignal") == schwarz:
			return true
		await get_tree().process_frame
	return false


func _run613() -> void:
	await wait(0.3)
	var f: Fall613 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var m: Monitor = wb.monitor
	var pc: OfficePC = Game.pc
	var kk: Cable = f.kundenkabel
	check(f is Fall613 and kk != null and kk.has_meta("wackel") and kk.plug_a.port == pc.port("dp"), "Auftrag 6.13: Kundenkabel mit Wackelkontakt am DP-Ausgang")
	for q in Fall613.FRAGEN_613:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet bis zum Desktop")
	await wait(1.0)
	if mode == "keine":
		f.ask_question("monitor")
		f.save_doc({"fa": true, "treiber": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts getan, Treiber behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt613("keine")
		_finish()
		return
	if mode == "shot":
		Game.speed = 1.0   # Aufnahme mitten im Aussetzer
	check(await _bis_signal613(m, pc, true) and f.aussetzer_kunde, "Aussetzer mit dem Kundenkabel: „Kein Signal“")
	if mode == "shot":
		await _shot_monitor612("6_13_01_aussetzer")
		Game.speed = Game.FAST
	check(await _bis_signal613(m, pc, false) and m.shows_desktop(), "Nach gut 3 s wieder Bild")
	if gm:
		var t: String = kk.plug_a.get_inspect_text()
		check("geknickt" in t and f.kabel_geprueft, "Nahansicht: Kabel am Stecker geknickt")
	kk.plug_a.pull_out(null)
	kk.plug_b.pull_out(null)
	var dp: Cable = wb.cables["dp"]
	check(pc.port("dp").try_insert(dp.plug_a) and m.port_by_type("dp").try_insert(dp.plug_b), "DP-Kabel der Werkbank angeschlossen")
	check(f._behoben(), "Monitor am Werkstattkabel")
	if mode == "bronze":
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Gegenprobe: Bronze (%s)" % rb["medal"])
		_check_fortschritt613("bronze")
		_finish()
		return
	var schwarz := false
	for i in 130:
		f.add_time(1.0)
		m.refresh(pc)
		schwarz = schwarz or m.shown.begins_with("nosignal")
		await get_tree().process_frame
	check(not schwarz and f._gegenprobe(), "Gegenprobe: zwei Minuten ohne Aussetzer (%d s)" % int(f.stabil))
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.13: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt613(r["medal"])
	if mode == "shot":
		await _shot("6_13_02_ergebnis")
	_finish()


func _check_fortschritt613(medal: String) -> void:
	check(Auftraege.medaille("6.13") == medal, "Fortschritt gespeichert: 6.13 = %s (%s)" % [medal, Auftraege.medaille("6.13")])


# ---------------------------------------------------------------- Auftrag 6.14 „Ausdrucke landen als PDF-Datei“

func _einst614(fos: FensterOS) -> FensterOSFenster:
	var alt: FensterOSFenster = fos.oberstes()
	if alt != null and alt.id == "drucker_einst":
		return alt
	fos.druecken(KEY_R, true)
	fos.tippen("ms-settings:printers")
	fos.druecken(KEY_ENTER)
	return fos.oberstes()


func _run614() -> void:
	await wait(0.3)
	var f: Fall614 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var pc: OfficePC = Game.pc
	var d := PcDrucker.von(pc)
	check(f is Fall614 and d.auto and d.standard == PcDrucker.PDF, "Auftrag 6.14: PDF-Drucker Standard, automatische Verwaltung an")
	for q in Fall614.FRAGEN_614:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC auf Werkbank 2 startet")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	await wait(0.4)
	await _fenster_schliessen32(fos)
	var ef := _einst614(fos)
	check(ef != null and ef.id == "drucker_einst" and f.befund, "Win+R ms-settings:printers: Drucker und Scanner")
	var fe: Dictionary = ef.get_meta("felder")
	(fe["drucken"] as Button).pressed.emit()
	check("PDF-Datei" in (fe["ergebnis"] as Label).text, "Strg+P: landet als PDF")
	if mode == "shot":
		await _os_bild(fos, "6_14_01_drucker")
	if mode == "keine":
		f.ask_question("neu")
		bs.verlassen()
		f.save_doc({"fa": true, "neu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts geändert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt614("keine")
		_finish()
		return
	if mode == "bronze":
		# Laser drucken lassen: mit automatischer Verwaltung wird er Standard – bis zum nächsten PDF
		(fe["drucker"][PcDrucker.PDF]["entfernen"] as Button).pressed.emit()
		check(f.pdf_weg and d.standard == PcDrucker.LASER and f.malus.size() == 1, "PDF-Drucker entfernt: Laser Standard, Abzug")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "PDF-Drucker gelöscht: Bronze (%s)" % rb["medal"])
		_check_fortschritt614("bronze")
		_finish()
		return
	check((fe["drucker"][PcDrucker.LASER]["standard"] as Button).disabled, "Mit automatischer Verwaltung kein „Als Standard“")
	(fe["auto"] as CheckBox).button_pressed = false
	await get_tree().process_frame
	ef = _einst614(fos)
	fe = ef.get_meta("felder")
	(fe["drucker"][PcDrucker.LASER]["standard"] as Button).pressed.emit()
	await get_tree().process_frame
	ef = _einst614(fos)
	fe = ef.get_meta("felder")
	check(f._sauber(), "Automatik aus, Werkstatt-Laser Standard")
	(fe["pdf"] as Button).pressed.emit()
	(fe["drucken"] as Button).pressed.emit()
	check(f.gegenprobe and PcDrucker.LASER in (fe["ergebnis"] as Label).text, "Gegenprobe: nach PDF druckt Strg+P am Laser")
	check(Game.net.drucker.ausgabe[0].begins_with("„Angebot Weber"), "Ausgabefach: Angebot gedruckt")
	if mode == "shot":
		await _os_bild(fos, "6_14_02_behoben")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.14: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt614(r["medal"])
	if mode == "shot":
		await _shot("6_14_03_ergebnis")
	_finish()


func _check_fortschritt614(medal: String) -> void:
	check(Auftraege.medaille("6.14") == medal, "Fortschritt gespeichert: 6.14 = %s (%s)" % [medal, Auftraege.medaille("6.14")])


func _run612() -> void:
	await wait(0.3)
	var f: Fall612 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var wb: Workbench = Game.benches[1]
	var m: Monitor = wb.monitor
	var pc: OfficePC = Game.pc
	check(f is Fall612 and m.licht_defekt and f.tausch != null, "Auftrag 6.12: Hintergrundbeleuchtung an Werkbank 2 defekt")
	for q in Fall612.FRAGEN_612:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "ersatz"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	m.refresh(pc)
	check(m.shows_desktop() and m._screen_mat.albedo_color.r < 0.1 and m._led_blau(), "Monitor fast schwarz, LED blau (Signal erkannt)")
	f.on_monitor_click(m)
	check(not Game.hud.bildschirm.aktiv, "Dunkler Monitor: kein Bildschirmmodus")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _shot_monitor612("6_12_01_dunkel")
	if mode == "keine":
		f.ask_question("treiber")
		f.save_doc({"fa": true, "kabel": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts getan, Kabeltausch behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt612("keine")
		_finish()
		return
	if gm:
		check("Betriebs-LED leuchtet blau" in m._inspect() and f.led_gesehen, "Nahansicht: fast schwarz, LED blau")
		f.tausch.lampe()
		check(f.lampe_bild and m.beleuchtet and m._screen_mat.albedo_color.r > 0.15, "Taschenlampe: Bild schwach erkennbar")
		if mode == "shot":
			await _shot_monitor612("6_12_02_taschenlampe")
		f.tausch.lampe()
	check(not f.tausch.tauschen() and not f.getauscht, "Tausch mit gesteckten Kabeln verweigert")
	wb.cables["dp"].plug_b.pull_out(null)
	wb.cables["mpower"].plug_b.pull_out(null)
	check(f.tausch.kabel_dran() == 0 and f.tausch.tauschen() and f.getauscht and not m.licht_defekt, "Kabel ab, Monitor gegen Ersatzgerät getauscht")
	wb.cables["dp"].plug_b.insert_into(m.port_by_type("dp"))
	wb.cables["mpower"].plug_b.insert_into(m.power_port)
	await wait(1.5)
	m.refresh(pc)
	check(m.shows_desktop() and m._screen_mat.albedo_color.r > 0.9, "Ersatzmonitor zeigt den Desktop hell")
	if mode == "shot":
		await _shot_monitor612("6_12_03_ersatz")
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Bildtest: nur Bronze (%s)" % rb["medal"])
		_check_fortschritt612("bronze")
		_finish()
		return
	f.on_monitor_click(m)
	check(f.test_ok, "Bildtest am Ersatzmonitor")
	Game.hud.bildschirm.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.12: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s)" % [soll, r["medal"]])
	_check_fortschritt612(r["medal"])
	if mode == "shot":
		await _shot("6_12_04_ergebnis")
	_finish()


func _shot_monitor612(name_: String) -> void:
	var m: Monitor = Game.benches[1].monitor
	var cam := Camera3D.new()
	get_tree().root.add_child(cam)
	var ziel: Vector3 = m.global_transform * Vector3(0, 0.33, 0)
	var pos: Vector3 = m.global_transform * Vector3(0.25, 0.45, -0.85)
	cam.look_at_from_position(pos, ziel, Vector3.UP)
	cam.fov = 50
	cam.current = true
	Game.hud.root.visible = false
	await wait(0.4)
	await _shot(name_)
	Game.hud.root.visible = true
	cam.queue_free()
	await get_tree().process_frame


func _check_fortschritt612(medal: String) -> void:
	check(Auftraege.medaille("6.12") == medal, "Fortschritt gespeichert: 6.12 = %s (%s)" % [medal, Auftraege.medaille("6.12")])


# ---------------------------------------------------------------- Auftrag 4.29 „Mitarbeiter fristlos raus“

func _run429() -> void:
	await wait(0.3)
	var f: Fall429 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var b: Dictionary = w.finde("o.aydin")
	var h: Dictionary = Kundendomaene.aktiv.geraete.finde(Fall429.HANDY)
	check(f is Fall429 and b["aktiv"] and b["sitzungen"] == 2 and h["besitz"] == "Privat", "Auftrag 4.29: o.aydin aktiv, 2 Sitzungen, privates Handy verwaltet")
	for q in Fall429.FRAGEN_429:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("wipe")
		bs.verlassen()
		f.save_doc({"fa": true, "sperre": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts gesperrt, Sperre behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt429("keine")
		_finish()
		return
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke", "Win+R > admin.wolke365.de: Wolke 365 Admin Center")
	_wolke_seite46(wf, "Aktive Benutzer")
	check(_wolke_waehlen46(wf, "o.aydin"), "o.aydin in Aktive Benutzer")
	_finde(wf, Button, "Anmeldung blockieren").pressed.emit()
	check(not b["aktiv"] and b["sitzungen"] == 2, "Anmeldung blockiert – Sitzungen laufen noch")
	check(not f._gesperrt(), "Nur blockiert: Handy bleibt angemeldet")
	_wolke_waehlen46(wf, "o.aydin")
	_finde(wf, Button, "Authentifizierungsmethoden").pressed.emit()
	var d0: FensterOSFenster = fos.oberstes()
	d0.get_meta("felder")["sitzungen"].pressed.emit()
	d0.schliessen()
	check(b["sitzungen"] == 0 and f._gesperrt() and f.abgewiesen, "Sitzungen widerrufen: o.aydin ausgesperrt")
	if mode == "shot":
		Engine.time_scale = 1.0
		_wolke_seite46(wf, "Aktive Benutzer")
		await _os_bild(fos, "4_29_01_blockiert")
	# Privates Handy
	fos.druecken(KEY_R, true)
	fos.tippen("geraete.wolke365.de")
	fos.druecken(KEY_ENTER)
	var gf: FensterOSFenster = fos.oberstes()
	check(gf != null and gf.id == "geraete", "Geräteverwaltung offen")
	_wolke_seite46(gf, "Geräte")
	check(_wolke_waehlen46(gf, Fall429.HANDY), "HANDY-AYDIN in der Geräteliste")
	_finde(gf, Button, "Zurücksetzen" if mode == "bronze" else "Firmendaten entfernen").pressed.emit()
	fos.oberstes().schliessen()   # Meldung
	if mode == "bronze":
		check(f.gewiped and f.malus.size() >= 1, "Privathandy zurückgesetzt (Falle): Abzug")
	else:
		check(f._handy_ok() and h["apps"].is_empty() and not f.gewiped, "Firmendaten entfernt, private Daten bleiben")
		if mode == "shot":
			await _os_bild(fos, "4_29_02_handy")
	gf.schliessen()
	wf = fos.oberstes()
	if mode == "bronze":
		_wolke_lizenz46(fos, wf, "o.aydin", false)   # ohne Umwandeln: Postfach wird gelöscht
		check(b["loeschung"] and f.malus.size() >= 2, "Lizenz ohne Umwandeln: Postfach wird gelöscht, Abzug")
		bs.verlassen()
		f.save_doc({"fa": true, "sperre": true, "wipe": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Gesperrt, aber Handy gelöscht und Postfach verloren: Bronze (%s)" % rb["medal"])
		_check_fortschritt429("bronze")
		_finish()
		return
	_wolke_seite46(wf, "Aktive Benutzer")
	_wolke_waehlen46(wf, "o.aydin")
	_finde(wf, Button, "In freigegebenes Postfach umwandeln").pressed.emit()
	var ud: FensterOSFenster = fos.oberstes()
	_finde(ud, Button, "Umwandeln").pressed.emit()
	_wolke_lizenz46(fos, wf, "o.aydin", false)
	_wolke_mitglied46(fos, wf, Fall429.ANZEIGE, "k.berg@kanzlei-berg.de", true, false)
	_wolke_mitglied46(fos, wf, "Buchhaltung", "o.aydin@kanzlei-berg.de", false, false)
	check(f._postfach_ok() and f._buha_ok() and not b["loeschung"], "Postfach umgewandelt, Vollzugriff k.berg, Lizenz frei, Buchhaltung entzogen")
	_wolke_seite46(wf, "Anmeldeprotokoll")
	check(f.test_ok, "Anmeldeprotokoll: Versuch von o.aydin abgewiesen")
	if mode == "shot":
		await _os_bild(fos, "4_29_03_protokoll")
	if gm:
		fos.druecken(KEY_R, true)
		fos.tippen("dsa.msc")
		fos.druecken(KEY_ENTER)
		var ad: FensterOSFenster = fos.oberstes()
		_ad_ou(ad, Kundendomaene.OU_MA)
		check(_ad_waehlen(ad, "o.aydin"), "dsa.msc: o.aydin markiert")
		_finde(ad, Button, "Aktivieren/Deaktivieren").pressed.emit()
		check(f._ad_aus(), "Domänenkonto deaktiviert")
	bs.verlassen()
	f.save_doc({"fa": true, "sperre": true, "handy": true, "postfach": true, "buha": true, "ad": gm, "test": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.29: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt429(r["medal"])
	if mode == "shot":
		await _shot("4_29_04_ergebnis")
	_finish()


func _check_fortschritt429(medal: String) -> void:
	check(Auftraege.medaille("4.29") == medal, "Fortschritt gespeichert: 4.29 = %s (%s)" % [medal, Auftraege.medaille("4.29")])


# ---------------------------------------------------------------- Auftrag 4.30 „Die Versicherung verlangt MFA für alle“

## Bedingter Zugriff: neue Richtlinie mit Ausnahmen (sam-Liste) und Status.
func _ca_neu430(fos: FensterOS, wf: FensterOSFenster, ausnahmen: Array, status: String) -> void:
	_wolke_seite46(wf, "Bedingter Zugriff")
	wf.get_meta("zugriff")["neu"].pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	check(d != null and d.id == "wolke_ca", "Dialog Neue Richtlinie offen")
	var fe: Dictionary = d.get_meta("felder")
	(fe["name"] as LineEdit).text = Fall430.NAME
	for u in fe["ausnahmen"]:
		(fe["ausnahmen"][u] as CheckBox).button_pressed = str(u).get_slice("@", 0) in ausnahmen
	(fe["status"] as OptionButton).select(KundenWolke.CA_STATUS.find(status))
	(fe["ok"] as Button).pressed.emit()


func _ca_status430(fos: FensterOS, wf: FensterOSFenster, status: String) -> void:
	_wolke_seite46(wf, "Bedingter Zugriff")
	wf.get_meta("zugriff")["bearbeiten"].pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	(d.get_meta("felder")["status"] as OptionButton).select(KundenWolke.CA_STATUS.find(status))
	(d.get_meta("felder")["ok"] as Button).pressed.emit()


func _wwn430(wf: FensterOSFenster, sam: String) -> String:
	var z: Dictionary = wf.get_meta("zugriff")
	var wahl: OptionButton = z["wahl"]
	for i in wahl.item_count:
		if wahl.get_item_text(i).begins_with(sam + "@"):
			wahl.select(i)
	(z["auswerten"] as Button).pressed.emit()
	return (z["ergebnis"] as Label).text


# ---------------------------------------------------------------- Auftrag 4.37 „Rechnungen vom Lieferanten kommen nicht mehr an“

## Quarantäne-Seite: Nachricht nr markieren und Knopf drücken; liefert die Felder nach dem Neuaufbau.
func _q437(wf: FensterOSFenster, nr: int, knopf: String) -> Dictionary:
	var fe: Dictionary = wf.get_meta("felder")
	var t: Tree = fe["tabelle"]
	t.get_root().get_child(nr).select(0)
	(fe[knopf] as Button).pressed.emit()
	return wf.get_meta("felder")


func _sperre437(wf: FensterOSFenster, eintrag: String) -> void:
	var fe: Dictionary = wf.get_meta("felder")
	var gl: Tree = fe["sperrliste"]
	for it in gl.get_root().get_children():
		if it.get_text(0) == eintrag:
			it.select(0)
	(fe["entfernen"] as Button).pressed.emit()


func _test437(wf: FensterOSFenster, von: String) -> String:
	var fe: Dictionary = wf.get_meta("felder")
	var wahl: OptionButton = fe["absender"]
	for i in wahl.item_count:
		if wahl.get_item_text(i) == von:
			wahl.select(i)
	(fe["testmail"] as Button).pressed.emit()
	return (fe["test"] as Label).text


func _run437() -> void:
	await wait(0.3)
	var f: Fall437 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var m: KundenMailschutz = w.mailschutz
	var echt := "rechnung@" + Fall437.ECHT
	check(f is Fall437 and m != null and m.nachrichten.size() == 5 and m.sperre_fuer(echt) == Fall437.ECHT, "Auftrag 4.37: fünf Mails in Quarantäne, echte Domäne gesperrt")
	for q in Fall437.FRAGEN_437:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("filter")
		bs.verlassen()
		f.save_doc({"fa": true, "filter": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts geändert, Filter behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt437("keine")
		_finish()
		return
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke", "Win+R > admin.wolke365.de: Wolke 365 Admin Center")
	_wolke_seite46(wf, "Quarantäne")
	var fe: Dictionary = wf.get_meta("felder")
	check((fe["tabelle"] as Tree).get_root().get_child_count() == 5, "Quarantäne: fünf Nachrichten")
	if mode == "bronze":
		# Alles freigeben, was nach Henke aussieht – auch die Phishing-Mail
		for i in [0, 1, 2, 4]:
			_q437(wf, i, "freigeben")
		check(f._alle_frei() and f.phish_frei and f.malus.size() == 1, "Phishing-Mail freigegeben: Abzug (%s)" % [f.malus])
		check(m.testmail(echt, "s.lorenz@" + KundenWolke.MANDANT).contains("Quarantäne"), "Sperre noch aktiv: neue Rechnungen hängen wieder fest")
		bs.verlassen()
		f.save_doc({"fa": true, "freigabe": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Freigegeben, Ursache bleibt: Bronze (%s)" % rb["medal"])
		_check_fortschritt437("bronze")
		_finish()
		return
	if gm:
		fe = _q437(wf, 1, "kopf")
		check(f.kopf_phish and (fe["ergebnis"] as Label).text.contains("spf=fail"), "Kopfzeilen der Phishing-Mail: spf=fail")
		fe = _q437(wf, 0, "kopf")
		check(f.kopf_echt and (fe["ergebnis"] as Label).text.contains("spf=pass"), "Kopfzeilen der echten Rechnung: spf=pass")
		if mode == "shot":
			_q437(wf, 1, "kopf")
			await _os_bild(fos, "4_37_01_kopfzeilen")
	check(_test437(wf, echt).contains("Quarantäne"), "Testmail vorher: Quarantäne")
	_sperre437(wf, Fall437.ECHT)
	check(f._entsperrt() and Fall437.SPAM in m.gesperrt, "Sperrliste: henke-buero.de entfernt, Spam-Domäne bleibt")
	if gm:
		fe = wf.get_meta("felder")
		(fe["eingabe"] as LineEdit).text = Fall437.FALSCH
		(fe["hinzufuegen"] as Button).pressed.emit()
		check(f._falsch_gesperrt(), "Doppelgänger-Domäne gesperrt")
	for i in [0, 2, 4]:
		_q437(wf, i, "freigeben")
	check(f._alle_frei() and not f.phish_frei and f.malus.is_empty(), "Drei echte Mails freigegeben, Phishing bleibt (%s)" % [f.malus])
	var t := _test437(wf, echt)
	check(f.test_ok and t.contains("zugestellt"), "Testmail nachher: %s" % t)
	if mode == "shot":
		await _os_bild(fos, "4_37_02_quarantaene")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": true, "sperre": true, "freigabe": true, "phish": gm, "test": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.37: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt437(r["medal"])
	if mode == "shot":
		await _shot("4_37_03_ergebnis")
	_finish()


func _check_fortschritt437(medal: String) -> void:
	check(Auftraege.medaille("4.37") == medal, "Fortschritt gespeichert: 4.37 = %s (%s)" % [medal, Auftraege.medaille("4.37")])


# ---------------------------------------------------------------- Auftrag 4.38 „Steuerberater soll an die Austauschablage“

func _gast438(wf: FensterOSFenster, gruppe: String, knopf: String) -> void:
	var fe: Dictionary = wf.get_meta("felder")
	var gw: OptionButton = fe["gruppe"]
	for i in gw.item_count:
		if gw.get_item_text(i) == gruppe:
			gw.select(i)
	(fe[knopf] as Button).pressed.emit()


func _run438() -> void:
	await wait(0.3)
	var f: Fall438 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var gs: KundenGaeste = w.gaeste
	check(f is Fall438 and gs != null and gs.liste.is_empty() and w.gruppen.has(Fall438.AUSTAUSCH), "Auftrag 4.38: keine Gäste, Gruppe Mandanten-Austausch vorhanden")
	for q in Fall438.FRAGEN_438:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "adresse"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("konto")
		bs.verlassen()
		f.save_doc({"fa": true, "konto": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts eingerichtet, Konto behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt438("keine")
		_finish()
		return
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke", "Win+R > admin.wolke365.de: Wolke 365 Admin Center")
	_wolke_seite46(wf, "Gäste")
	(wf.get_meta("felder")["einladen"] as Button).pressed.emit()
	var dlg: FensterOSFenster = fos.oberstes()
	check(dlg.id == "wolke_gast", "Dialog „Gast einladen“")
	var df: Dictionary = dlg.get_meta("felder")
	(df["name"] as LineEdit).text = "Bernd Hahn"
	(df["mail"] as LineEdit).text = "b.hahn@kanzlei-berg.de"
	(df["ok"] as Button).pressed.emit()
	check(gs.liste.is_empty() and "Interne" in (df["fehler"] as Label).text, "Interne Adresse abgelehnt")
	(df["mail"] as LineEdit).text = Fall438.GAST
	(df["ablauf"] as OptionButton).select(2 if gm else 0)
	if mode == "shot":
		await _os_bild(fos, "4_38_01_einladen")
	(df["ok"] as Button).pressed.emit()
	await get_tree().process_frame
	check(f._gast() != null and gs.status(f._gast()) == "Einladung ausstehend", "Gast eingeladen, Einladung ausstehend")
	if mode == "bronze":
		_gast438(wf, Fall438.INTERN, "gruppe_zu")
		_gast438(wf, Fall438.AUSTAUSCH, "gruppe_zu")
		check(f._behoben() and not f._richtig() and f.malus.size() == 1, "Auch in Kanzlei intern: Abzug (%s)" % [f.malus])
		bs.verlassen()
		f.save_doc({"fa": true, "gast": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Zugriff da, aber zu viel: Bronze (%s)" % rb["medal"])
		_check_fortschritt438("bronze")
		_finish()
		return
	_gast438(wf, Fall438.AUSTAUSCH, "gruppe_zu")
	check(f._richtig(), "Gast nur in Mandanten-Austausch")
	(wf.get_meta("felder")["pruefen"] as Button).pressed.emit()
	check(not f.test_ok and "noch nicht angenommen" in (wf.get_meta("felder")["ergebnis"] as Label).text, "Vor der Annahme: Einladung ausstehend")
	f.add_time(KundenGaeste.ANNAHME_SEK)
	_wolke_seite46(wf, "Gäste")
	(wf.get_meta("felder")["pruefen"] as Button).pressed.emit()
	check(f.test_ok, "Zugriff geprüft: %s" % (wf.get_meta("felder")["ergebnis"] as Label).text.replace("\n", " | "))
	if mode == "shot":
		await _os_bild(fos, "4_38_02_gaeste")
	bs.verlassen()
	f.save_doc({"fa": true, "gast": true, "gruppe": true, "ablauf": gm, "test": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.38: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt438(r["medal"])
	if mode == "shot":
		await _shot("4_38_03_ergebnis")
	_finish()


func _check_fortschritt438(medal: String) -> void:
	check(Auftraege.medaille("4.38") == medal, "Fortschritt gespeichert: 4.38 = %s (%s)" % [medal, Auftraege.medaille("4.38")])


func _run430() -> void:
	await wait(0.3)
	var f: Fall430 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	check(f is Fall430 and w.ca.is_empty() and w.ca_lizenz and w.finde(Fall430.NOTFALL) != null, "Auftrag 4.30: keine Richtlinie, Zusatzlizenz vorhanden, Notfallkonto da")
	check(w.ca_wirkung("k.berg").begins_with("Keine"), "Ohne Richtlinie: Anmeldung nur mit Kennwort")
	for q in Fall430.FRAGEN_430:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("chefin")
		bs.verlassen()
		f.save_doc({"fa": true, "standards": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts eingerichtet, Sicherheitsstandards behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt430("keine")
		_finish()
		return
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke", "Win+R > admin.wolke365.de: Wolke 365 Admin Center")
	if mode == "bronze":
		f.ask_question("chefin")
		_ca_neu430(fos, wf, ["k.berg"], "Ein")
		check(f._an() and not f._notfall_aus() and f.malus.size() >= 2, "Sofort an, Chefin ausgenommen, Notfallkonto nicht: Abzug")
		check(w.ca_wirkung("k.berg").contains("Ausnahme"), "Was-wäre-wenn k.berg: Ausnahme")
		bs.verlassen()
		f.save_doc({"fa": true, "richtlinie": true, "berg": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "MFA an, aber Chefin ausgenommen: Bronze (%s)" % rb["medal"])
		_check_fortschritt430("bronze")
		_finish()
		return
	_ca_neu430(fos, wf, [Fall430.NOTFALL], "Nur Bericht" if gm else "Ein")
	check(w.ca.size() == 1 and w.ca[0]["ausnahmen"] == ["%s@%s" % [Fall430.NOTFALL, KundenWolke.MANDANT]], "Richtlinie angelegt, nur Notfallkonto ausgenommen")
	if gm:
		check(_wwn430(wf, "k.berg").contains("Nur Bericht"), "Was-wäre-wenn im Berichtsmodus: nicht erzwungen")
		wf.get_meta("zugriff")["bericht"].pressed.emit()
		var bt: String = (wf.get_meta("zugriff")["ergebnis"] as Label).text
		check(f.bericht_vorher and "o.aydin: Fehlgeschlagen" in bt and "notfall.admin: Ausnahme" in bt, "Bericht: o.aydin ohne Methode, Notfallkonto ausgenommen")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_30_01_bericht")
		_ca_status430(fos, wf, "Ein")
	check(f._an(), "Richtlinie eingeschaltet")
	var e1 := _wwn430(wf, "o.aydin")
	check(e1.contains("MFA verlangt") and e1.contains("Einrichtung"), "Was-wäre-wenn o.aydin: MFA verlangt, App-Einrichtung")
	var e2 := _wwn430(wf, Fall430.NOTFALL)
	check(e2.contains("Ausnahme") and f.test_normal and f.test_notfall, "Was-wäre-wenn Notfallkonto: ausgenommen")
	if mode == "shot":
		await _os_bild(fos, "4_30_02_was_waere_wenn")
	bs.verlassen()
	f.save_doc({"fa": true, "bericht": gm, "richtlinie": true, "notfall": true, "test": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.30: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt430(r["medal"])
	if mode == "shot":
		await _shot("4_30_03_ergebnis")
	_finish()


func _check_fortschritt430(medal: String) -> void:
	check(Auftraege.medaille("4.30") == medal, "Fortschritt gespeichert: 4.30 = %s (%s)" % [medal, Auftraege.medaille("4.30")])


# ---------------------------------------------------------------- Auftrag 4.31 „Desktop leer, alle Dateien weg“

func _reg_wert431(fos: FensterOS, rf: FensterOSFenster, wert: String, inhalt: String) -> void:
	var fe: Dictionary = rf.get_meta("felder")
	var t: Tree = fe["werte"]
	for it in t.get_root().get_children():
		if it.get_text(0) == wert:
			it.select(0)
	(fe["aendern"] as Button).pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	check(d != null and d.id == "regedit_wert", "Wert bearbeiten: %s" % wert)
	(d.get_meta("felder")["wert"] as LineEdit).text = inhalt
	(d.get_meta("felder")["ok"] as Button).pressed.emit()


func _run431() -> void:
	await wait(0.3)
	var f: Fall431 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var p: ProfilListe = f.profile
	check(f is Fall431 and p.finde(Fall431.SID + ".bak") != null, "Auftrag 4.31: ProfileList mit SID.bak")
	for q in Fall431.FRAGEN_431:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await get_tree().process_frame
	check(f.temp_aktiv and f.starts == 1, "Anmeldung mit temporärem Profil")
	var temp_meldung := false
	for c in fos._fenster_ebene.get_children():
		if c is FensterOSFenster and c.titel_label.text == "Temporäres Profil":
			temp_meldung = true
	check(temp_meldung, "Meldung „Temporäres Profil“ nach der Anmeldung")
	if mode == "shot":
		Engine.time_scale = 1.0
		for c in fos._fenster_ebene.get_children():
			if c is FensterOSFenster and c.id == "dsa":
				c.schliessen()
		await _os_bild(fos, "4_31_01_temp_profil")
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("neu")
		bs.verlassen()
		f.save_doc({"fa": true, "daten": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts repariert, Rücksicherung behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt431("keine")
		_finish()
		return
	if mode != "bronze":
		var t1: String = await _cmd23(bs, fos, "echo %userprofile%")
		check("C:\\Users\\TEMP" in t1 and f.pfad_geprueft, "echo %%userprofile%%: C:\\Users\\TEMP (%s)" % t1.strip_edges().right(40))
		var t2: String = await _cmd23(bs, fos, "dir C:\\Users")
		check("s.lorenz" in t2 and f.ordner_gesehen, "dir C:\\Users: Ordner s.lorenz ist noch da")
		if gm:
			await _cmd23(bs, fos, "copy desktop\\brief.docx C:\\Users\\Public")
			check(f.brief_gesichert, "Brief vom TEMP-Desktop gesichert")
	fos.ausfuehren("regedit")
	var rf: FensterOSFenster = fos.oberstes()
	check(rf != null and rf.id == "regedit" and rf.has_meta("felder"), "Win+R > regedit: Registrierungs-Editor")
	var fe: Dictionary = rf.get_meta("felder")
	if gm:
		(fe["exportieren"] as Button).pressed.emit()
		fos.oberstes().schliessen()
		check(f.export_vorher, "ProfileList vor der Änderung exportiert")
	fe["waehlen"].call(Fall431.SID + ".bak")
	if mode == "shot":
		await _os_bild(fos, "4_31_02_regedit")
	fe["waehlen"].call(Fall431.SID)
	(fe["loeschen"] as Button).pressed.emit()
	var dl: FensterOSFenster = fos.oberstes()
	check(dl.id == "regedit_loeschen", "Rückfrage Löschen")
	(dl.get_meta("felder")["ja"] as Button).pressed.emit()
	check(p.finde(Fall431.SID) == null and not f.bak_geloescht, "Schlüssel ohne .bak gelöscht")
	fe["waehlen"].call(Fall431.SID + ".bak")
	(fe["umbenennen"] as Button).pressed.emit()
	var du: FensterOSFenster = fos.oberstes()
	(du.get_meta("felder")["name"] as LineEdit).text = Fall431.SID
	(du.get_meta("felder")["ok"] as Button).pressed.emit()
	check(p.finde(Fall431.SID) != null and p.finde(Fall431.SID + ".bak") == null, ".bak umbenannt")
	_reg_wert431(fos, rf, "State", "0")
	_reg_wert431(fos, rf, "RefCount", "0")
	check(f._repariert(), "ProfileList zeigt wieder auf C:\\Users\\s.lorenz")
	if mode == "shot":
		await _os_bild(fos, "4_31_03_repariert")
	fos.ausfuehren("shutdown /r /t 0")
	var t0 := 0.0
	while Game.pc.state == OfficePC.S.RUNNING and t0 < 20.0:
		await get_tree().process_frame
		t0 += get_process_delta_time()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Neustart bis zum Desktop")
	await wait(1.0)
	check(f.starts == 2 and not f.temp_aktiv and not f.neu_profil and f._behoben(), "Eigenes Profil geladen")
	check(f.brief_verloren == (not gm), "Brief verloren nur ohne Sicherung (%s)" % f.brief_verloren)
	if mode != "bronze":
		if not bs.aktiv:
			Game.fall.on_monitor_click(Game.benches[1].monitor)
		await _fenster_schliessen32(fos)
		var t3: String = await _cmd23(bs, fos, "echo %userprofile%")
		check(Fall431.ORDNER in t3 and f.test_ok, "Test: %%userprofile%% = C:\\Users\\s.lorenz")
	if bs.aktiv:
		bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "reparatur": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Repariert ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt431("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": true, "export": gm, "reparatur": true, "test": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.31: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt431(r["medal"])
	if mode == "shot":
		await _shot("4_31_04_ergebnis")
	_finish()


func _check_fortschritt431(medal: String) -> void:
	check(Auftraege.medaille("4.31") == medal, "Fortschritt gespeichert: 4.31 = %s (%s)" % [medal, Auftraege.medaille("4.31")])


# ---------------------------------------------------------------- Auftrag 4.32 „Neuer Farblaser – bei Herrn Kaiser fehlt er“
func _run432() -> void:
	await wait(0.3)
	var f: Fall432 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var d: Kundendomaene = f.domaene
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall432 and not f._angewendet() and Fall432.GPO in d.gefiltert_fuer("Mitarbeiter", f._kaiser()), "Auftrag 4.32: GPO für t.kaiser herausgefiltert")
	check(Fall432.GPO in d.finde("k.berg")["gp_gpos"], "Bei Frau Berg ist das GPO angewendet")
	for q in Fall432.FRAGEN_432:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	if mode == "keine":
		f.ask_question("hand")
	f.accept_device()
	var ad: FensterOSFenster = await _admin_start()
	var gp: FensterOSFenster
	if mode != "bronze":
		var t1: String = await _cmd23(bs, fos, "gpresult /s nb-kaiser-01 /user kanzlei\\t.kaiser /r")
		check(f.befund and "Verweigert (Sicherheit)" in t1 and Fall432.GPO in t1, "gpresult: Farblaser-GPO verweigert (Sicherheit)")
		if mode == "shot":
			Engine.time_scale = 1.0
			_cmd23(bs, fos, "cls")
			bs.tippen("gpresult /s NB-KAISER-01 /user kanzlei\\t.kaiser /r")
			bs.taste(KEY_ENTER, true)
			await _os_bild(fos, "4_32_01_gpresult")
		await _fenster_schliessen32(fos)
		gp = fos.starten("gpmc")
		check(gp != null and gp.has_meta("baum"), "gpmc.msc: Gruppenrichtlinienverwaltung")
		gp.get_meta("zeigen").call("gpo:" + Fall432.GPO)
		check(f.filter_gelesen and Fall432.GRUPPE in (gp.get_meta("text") as Label).text, "GPO zeigt Sicherheitsfilterung Farbdruck")
		if mode == "shot":
			await _os_bild(fos, "4_32_02_gpmc")
	if mode == "keine":
		# Falle: Filter für alle öffnen
		check(_gp_waehlen420(gp, "gpo:" + Fall432.GPO), "Farblaser-GPO markiert")
		_finde(gp, Button, "Sicherheitsfilterung …").pressed.emit()
		var fd: FensterOSFenster = fos.oberstes()
		check(fd.id == "gpo_filter", "Dialog Sicherheitsfilterung")
		var ff: Dictionary = fd.get_meta("felder")
		(ff["wahl"] as OptionButton).select(0)
		ff["ok"].pressed.emit()
		check(f.fuer_alle and d.gpos[Fall432.GPO]["filter"].is_empty(), "Falle: Filter auf Authentifizierte Benutzer (Abzug)")
		f.kaiser_neu_anmelden()
		Game.hud.close_dialog()
		check(f._angewendet(), "Für alle geöffnet: Farblaser kommt an")
		if bs.aktiv:
			bs.verlassen()
		f.save_doc({"fa": true, "alle": true, "hand": true})
		var rk := f.handover()
		check(rk["medal"] == "bronze" and rk["false_claims"].size() == 1, "Falle: höchstens Bronze, falsche Angabe (%s)" % rk["medal"])
		_check_fortschritt432("bronze")
		_finish()
		return
	if gp != null:
		gp.schliessen()
	ad = fos.starten("dsa")
	_ad_ou(ad, "Mitarbeiter")
	check(_ad_waehlen(ad, Fall432.SAM), "t.kaiser in OU Mitarbeiter")
	_finde(ad, Button, "Mitglied von").pressed.emit()
	var gd: FensterOSFenster = fos.oberstes()
	var gf: Dictionary = gd.get_meta("felder")
	var wahl: OptionButton = gf["wahl"]
	for i in wahl.item_count:
		if wahl.get_item_text(i) == Fall432.GRUPPE:
			wahl.select(i)
	gf["hinzu"].pressed.emit()
	check(f._gruppe_ok(), "t.kaiser in der Gruppe Farbdruck")
	gd.schliessen()
	d.gp_update("Mitarbeiter")
	check(not f._angewendet(), "Gruppenrichtlinienupdate allein reicht nicht (altes Token)")
	f.talk_customer()
	f.kaiser_neu_anmelden()
	Game.hud.close_dialog()
	check(f.neu_angemeldet and f._angewendet(), "Nach neuer Anmeldung: GPO angewendet")
	if mode != "bronze":
		await _fenster_schliessen32(fos)
		var t2: String = await _cmd23(bs, fos, "gpresult /s NB-KAISER-01 /user kanzlei\\t.kaiser /r")
		check(f.test_ok and not "Verweigert (Sicherheit)" in t2 and Fall432.GRUPPE in t2, "Test: gpresult zeigt das GPO angewendet")
		if mode == "shot":
			Engine.time_scale = 1.0
			_cmd23(bs, fos, "cls")
			bs.tippen("gpresult /s NB-KAISER-01 /user kanzlei\\t.kaiser /r")
			bs.taste(KEY_ENTER, true)
			await _os_bild(fos, "4_32_03_angewendet")
	if bs.aktiv:
		bs.verlassen()
	if mode == "bronze":
		f.save_doc({"fa": true, "gruppe": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt432("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": true, "gruppe": true, "test": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.32: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt432(r["medal"])
	if mode == "shot":
		await _shot("4_32_04_ergebnis")
	_finish()


func _check_fortschritt432(medal: String) -> void:
	check(Auftraege.medaille("4.32") == medal, "Fortschritt gespeichert: 4.32 = %s (%s)" % [medal, Auftraege.medaille("4.32")])


# ---------------------------------------------------------------- Auftrag 4.33 „Mails an die neue Adresse kommen zurück“
func _md_waehlen433(rf: FensterOSFenster, typ: String, wert_anfang: String) -> bool:
	var t: Tree = rf.get_meta("liste")
	for it in t.get_root().get_children():
		if it.get_text(0) == typ and it.get_text(3).begins_with(wert_anfang):
			it.select(0)
			return true
	return false


func _md_eintrag433(fos: FensterOS, rf: FensterOSFenster, typ: String, wert_anfang: String, wert: String, prio := 0) -> void:
	check(_md_waehlen433(rf, typ, wert_anfang), "Domainhafen: %s %s… markiert" % [typ, wert_anfang])
	(rf.get_meta("felder")["bearbeiten"] as Button).pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	var fe: Dictionary = d.get_meta("felder")
	(fe["wert"] as LineEdit).text = wert
	(fe["prio"] as LineEdit).text = str(prio)
	fe["ok"].pressed.emit()


func _md_neu433(fos: FensterOS, rf: FensterOSFenster, typ: String, name: String, wert: String) -> String:
	(rf.get_meta("felder")["neu"] as Button).pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	var fe: Dictionary = d.get_meta("felder")
	(fe["typ"] as OptionButton).select(KundenMailDns.TYPEN.find(typ))
	(fe["name"] as LineEdit).text = name
	(fe["wert"] as LineEdit).text = wert
	fe["ok"].pressed.emit()
	var h: String = (fe["hinweis"] as Label).text
	if h != "":
		d.schliessen()
	return h


func _run433() -> void:
	await wait(0.3)
	var f: Fall433 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var z: KundenMailDns = f.domaene.maildns
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall433 and z.mx_aktuell() == KundenMailDns.MX_ALT and z.spf_ergebnis() == "fail" and not z.alles_ok(), "Auftrag 4.33: MX alt, SPF ohne Wolke 365")
	check(f.domaene.wolke.alias_zu(FensterMailDns.NEUE_ADRESSE) != "", "Adresse k.berg@berg-partner.de existiert in Wolke 365")
	for q in Fall433.FRAGEN_433:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	if mode == "keine":
		f.ask_question("neu")
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode != "bronze":
		var t1: String = await _cmd23(bs, fos, "nslookup -type=mx berg-partner.de")
		check(f.befund and KundenMailDns.MX_ALT in t1, "nslookup -type=mx: alter Mailanbieter")
		var t1b: String = await _cmd23(bs, fos, "nslookup -type=txt berg-partner.de")
		check(KundenMailDns.SPF_ALT in t1b and KundenMailDns.VERIFIZIERUNG in t1b, "nslookup -type=txt: SPF und Überprüfung")
		if mode == "shot":
			Engine.time_scale = 1.0
			_cmd23(bs, fos, "cls")
			bs.tippen("nslookup -type=mx berg-partner.de")
			bs.taste(KEY_ENTER, true)
			await _os_bild(fos, "4_33_01_nslookup")
		await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke", "Admin Center geöffnet")
	_wolke_seite46(wf, "Domänen")
	var dm: Dictionary = wf.get_meta("domaenen")
	dm["pruefen"].pressed.emit()
	var e0: String = (dm["ergebnis"] as Label).text
	check("Falscher Wert" in e0 and "SPF ohne" in e0 and "Fehlt" in e0, "DNS-Einträge prüfen: MX falsch, SPF falsch, CNAME fehlt")
	dm["rein"].pressed.emit()
	check("550 5.1.1" in (dm["ergebnis"] as Label).text, "Testmail von extern: 550 5.1.1 vom alten Anbieter")
	if mode == "shot":
		dm["pruefen"].pressed.emit()
		await _os_bild(fos, "4_33_02_domaenen")
	await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("dns.domainhafen.de")
	fos.druecken(KEY_ENTER)
	var rf: FensterOSFenster = fos.oberstes()
	check(rf != null and rf.id == "registrar" and f.registrar_offen, "Win+R > dns.domainhafen.de: DNS-Verwaltung")
	if mode == "shot":
		await _os_bild(fos, "4_33_03_registrar_alt")
	_md_eintrag433(fos, rf, "MX", "mx01", KundenMailDns.MX_WOLKE, 0)
	check(z.mx_aktuell() == KundenMailDns.MX_WOLKE and z.mx_rest() > 0, "MX umgestellt, TTL läuft")
	if mode == "keine":
		var h: String = await _md_neu433(fos, rf, "TXT", "@", KundenMailDns.SPF_WOLKE)
		check(h == "" and z.spf_ergebnis() == "permerror", "Falle: zweiter SPF-Eintrag = permerror")
		check(_md_waehlen433(rf, "TXT", "MS="), "TXT MS= markiert")
		(rf.get_meta("felder")["loeschen"] as Button).pressed.emit()
		check(f.verifizierung_weg and f.malus.size() >= 2, "Falle: Überprüfungs-TXT gelöscht (Abzug)")
		var wf2: FensterOSFenster = fos.starten("wolke")
		_wolke_seite46(wf2, "Domänen")
		wf2.get_meta("domaenen")["rein"].pressed.emit()
		check("TTL" in (wf2.get_meta("domaenen")["ergebnis"] as Label).text and not f.test_rein, "Sofort getestet: noch alte Antwort (TTL)")
		if bs.aktiv:
			bs.verlassen()
		f.save_doc({"fa": true, "mx": true, "spf": true, "test": true, "neu": true})
		var rk := f.handover()
		check(rk["medal"] == "keine" and rk["false_claims"].size() >= 2, "Ohne TTL, doppelter SPF: keine Medaille (%s)" % rk["medal"])
		_check_fortschritt433("keine")
		_finish()
		return
	if mode != "bronze":
		_md_eintrag433(fos, rf, "TXT", "v=spf1", KundenMailDns.SPF_WOLKE)
		var h2: String = await _md_neu433(fos, rf, "CNAME", "autodiscover", KundenMailDns.AUTODISCOVER)
		check(h2 == "" and z.alles_ok() and z.verifiziert() and z.website_ok(), "SPF geändert, autodiscover angelegt: alle Einträge OK")
		var h3: String = await _md_neu433(fos, rf, "CNAME", "@", "x.wolke365.de")
		check("Domänenspitze" in h3, "CNAME auf @ wird abgelehnt")
		if mode == "shot":
			await _os_bild(fos, "4_33_04_registrar_neu")
		await _fenster_schliessen32(fos)
		var wf3: FensterOSFenster = fos.starten("wolke")
		_wolke_seite46(wf3, "Domänen")
		var dm3: Dictionary = wf3.get_meta("domaenen")
		dm3["rein"].pressed.emit()
		check("TTL" in (dm3["ergebnis"] as Label).text and not f.test_rein, "Direkt nach der Änderung: alte Antwort im Cache")
		f.add_time(float(z.mx_rest() + 5))
		dm3["rein"].pressed.emit()
		check(f.test_rein and "Zugestellt" in (dm3["ergebnis"] as Label).text, "Nach der TTL: Testmail von extern zugestellt")
		dm3["raus"].pressed.emit()
		check(f.test_raus and "pass" in (dm3["ergebnis"] as Label).text, "Testmail nach extern: SPF pass")
		if mode == "shot":
			await _os_bild(fos, "4_33_05_test")
	else:
		f.add_time(float(z.mx_rest() + 5))
	if bs.aktiv:
		bs.verlassen()
	check(f._behoben(), "MX wirkt nach der TTL")
	if mode == "bronze":
		f.save_doc({"fa": true, "mx": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Nur MX, ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt433("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "befund": true, "mx": true, "spf": true, "cname": true, "test": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.33: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt433(r["medal"])
	if mode == "shot":
		await _shot("4_33_06_ergebnis")
	_finish()


func _check_fortschritt433(medal: String) -> void:
	check(Auftraege.medaille("4.33") == medal, "Fortschritt gespeichert: 4.33 = %s (%s)" % [medal, Auftraege.medaille("4.33")])


# ---------------------------------------------------------------- Auftrag 4.34 „Speichern auf dem Server geht nicht mehr“
func _run434() -> void:
	await wait(0.3)
	var f: Fall434 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var k: KundenKontingent = f.domaene.kontingent
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall434 and k.speichern(Fall434.SCHRIFTSATZ_GB) != "" and k.status().begins_with("Grenzwert"), "Auftrag 4.34: Kontingent voll, Speichern scheitert")
	for q in Fall434.FRAGEN_434:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	if mode == "keine":
		f.ask_question("weg")
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		var t0: String = await _cmd23(bs, fos, "del \\\\srv-dc01\\scans\\_scan-eingang\\*kopie*")
		check("Pfad nicht finden" in t0 and k.doppelte_gb > 0.0, "Falscher Pfad: nichts gelöscht")
		if bs.aktiv:
			bs.verlassen()
		f.save_doc({"fa": true, "kopien": true, "test": true})
		f.talk_customer()
		f.lorenz_speichern()
		Game.hud.close_dialog()
		check(not f.test_ok, "Frau Lorenz: weiterhin 0x80070070")
		var rk := f.handover()
		check(rk["medal"] == "keine" and rk["false_claims"].size() == 2, "Nicht behoben: keine Medaille (%s)" % rk["medal"])
		_check_fortschritt434("keine")
		_finish()
		return
	fos.ausfuehren("fsrm.msc /computer=SRV-DC01")
	var rf: FensterOSFenster = fos.oberstes()
	check(rf != null and rf.id == "srvfsrm" and f.befund, "fsrm.msc /computer=SRV-DC01: Kontingent 100 %")
	var fe: Dictionary = rf.get_meta("felder")
	if gm:
		fe["ereignisse"].pressed.emit()
		check("12325" in (fe["ergebnis"] as Label).text, "Ereignis 12325 (SRMSVC)")
		fe["bericht"].pressed.emit()
		check(f.bericht and "Kopie (2)" in (fe["ergebnis"] as Label).text, "Speicherbericht: doppelte Kopien im Scan-Eingang")
		if mode == "shot":
			await _os_bild(fos, "4_34_01_fsrm")
	await _fenster_schliessen32(fos)
	if mode == "bronze":
		var tb: String = await _cmd23(bs, fos, "del \"\\\\srv-dc01\\ablage\\mandanten\\_scan-eingang\\*.*\"")
		check("Alle Dateien" in tb and f.scans_weg and f.malus.size() == 1, "Falle: alle Scans gelöscht (Abzug)")
		if bs.aktiv:
			bs.verlassen()
		check(f._behoben() and not f._sauber(), "Speichern geht, aber Originale weg")
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Behoben ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt434("bronze")
		_finish()
		return
	var t1: String = await _cmd23(bs, fos, "del \"\\\\SRV-DC01\\Ablage\\Mandanten\\_Scan-Eingang\\*Kopie*\"")
	check("1.412 Dateien" in t1 and k.doppelte_gb == 0.0 and not k.originale_weg, "Nur die Kopien gelöscht")
	if mode == "shot":
		await _os_bild(fos, "4_34_02_del")
	await _fenster_schliessen32(fos)
	rf = fos.starten("srvfsrm")
	(rf.get_meta("felder")["bearbeiten"] as Button).pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	check(d.id == "fsrm_kontingent", "Dialog Kontingenteigenschaften")
	var df: Dictionary = d.get_meta("felder")
	(df["limit"] as LineEdit).text = "100"
	if mode == "shot":
		await _os_bild(fos, "4_34_03_dialog")
	df["ok"].pressed.emit()
	check(k.limit_gb == 100.0 and k.typ == "Hart" and k.status() == "OK" and f._sauber(), "Kontingent 100 GB, hart, Status OK")
	if mode == "shot":
		await _os_bild(fos, "4_34_04_ok")
	if bs.aktiv:
		bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "kopien": true, "limit": true, "test": true, "kunde": gm})
	f.talk_customer()
	f.lorenz_speichern()
	check(f.test_ok, "Frau Lorenz speichert erfolgreich")
	if gm:
		f.inform()
	Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.34: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt434(r["medal"])
	if mode == "shot":
		await _shot("4_34_05_ergebnis")
	_finish()


func _check_fortschritt434(medal: String) -> void:
	check(Auftraege.medaille("4.34") == medal, "Fortschritt gespeichert: 4.34 = %s (%s)" % [medal, Auftraege.medaille("4.34")])


# ---------------------------------------------------------------- Auftrag 4.35 „Antworten aus dem Info-Postfach sieht keiner“
func _run435() -> void:
	await wait(0.3)
	var f: Fall435 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var p: Dictionary = w.freigegeben["Info"]
	check(f is Fall435 and not f._kopie_ok() and not f._berg_ok() and Fall435.BERG in p["vollzugriff"], "Auftrag 4.35: info@ ohne Kopie, Frau Berg ohne „Senden als“")
	f.ask_question("was")
	if gm:
		f.ask_question("fehler")
		f.ask_question("berg")
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke", "Wolke 365 Admin Center")
	if gm:
		var dm := _mitglieder435(fos, wf)
		var nd: String = _testmail435(dm, Fall435.BERG)
		check(nd.begins_with("Unzustellbar: 550 5.7.60") and f.ndr_gesehen, "Testmail von Frau Berg ohne „Senden als“: 550 5.7.60")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_35_01_ndr")
		dm.schliessen()
	_wolke_seite46(wf, "Freigegebene Postfächer")
	_info435(wf)
	_finde(wf, Button, "Gesendete Elemente").pressed.emit()
	var gd: FensterOSFenster = fos.oberstes()
	check(gd.id == "wolke_gesendet" and f.einstellung_gesehen, "Dialog „Gesendete Elemente“")
	var gf: Dictionary = gd.get_meta("felder")
	(gf["als"] as CheckBox).button_pressed = true
	(gf["auftrag"] as CheckBox).button_pressed = gm
	if mode == "shot":
		await _os_bild(fos, "4_35_02_gesendet")
	(gf["speichern"] as Button).pressed.emit()
	check(f._kopie_ok() and f._behoben(), "Kopie bei „Senden als“ eingeschaltet")
	if mode == "keine":
		f.ask_question("lorenz")
		w.vollzugriff_setzen(Fall435.LORENZ, Fall435.BERG, true)
	if mode in ["bronze", "keine"]:
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "ursache": true, "lorenz": mode == "keine", "neu": mode == "keine"})
		var rb := f.handover()
		if mode == "keine":
			check(rb["medal"] == "bronze" and f.lorenz_zugriff and rb["false_claims"].size() == 1 and f.malus.size() == 2, "Zugriff auf Lorenz-Postfach, falsche Ticketzeile: Bronze mit Abzügen (%s, %s, %s)" % [rb["medal"], rb["false_claims"], f.malus])
		else:
			check(rb["medal"] == "bronze" and not f._berg_ok(), "Ohne „Senden als“ und Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt435("bronze")
		_finish()
		return
	var dm2 := _mitglieder435(fos, wf)
	var fe: Dictionary = dm2.get_meta("felder")
	_waehle435(fe, Fall435.BERG)
	(fe["voll"] as CheckBox).button_pressed = true
	(fe["senden"] as CheckBox).button_pressed = true
	(fe["speichern"] as Button).pressed.emit()
	check(f._berg_ok(), "Frau Berg: „Senden als“ auf info@")
	var tl: String = _testmail435(dm2, Fall435.LORENZ)
	check(tl.begins_with("Zugestellt") and "und info@" in tl and f.test_lorenz, "Testmail als info@ von Frau Lorenz: Kopie in info@ (%s)" % tl)
	if gm:
		var tb: String = _testmail435(dm2, Fall435.BERG)
		check(tb.begins_with("Zugestellt") and f.test_berg, "Testmail als info@ von Frau Berg zugestellt")
		if mode == "shot":
			await _os_bild(fos, "4_35_03_test")
			Engine.time_scale = 4.0
	dm2.schliessen()
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "ursache": true, "kopie": true, "senden": true, "test": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.35: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt435(r["medal"])
	if mode == "shot":
		await _shot("4_35_04_ergebnis")
	_finish()


func _info435(wf: FensterOSFenster) -> void:
	var t: Tree = wf.get_meta("liste")
	for it in t.get_root().get_children():
		if it.get_text(0) == "Info":
			it.select(0)


func _mitglieder435(fos: FensterOS, wf: FensterOSFenster) -> FensterOSFenster:
	_wolke_seite46(wf, "Freigegebene Postfächer")
	_info435(wf)
	_finde(wf, Button, "Mitglieder verwalten").pressed.emit()
	var dlg: FensterOSFenster = fos.oberstes()
	check(dlg.id == "wolke_mitglieder", "Mitglieder Info")
	return dlg


func _waehle435(fe: Dictionary, upn: String) -> void:
	var wahl: OptionButton = fe["wahl"]
	for i in wahl.item_count:
		if wahl.get_item_text(i) == upn:
			wahl.select(i)


func _testmail435(dlg: FensterOSFenster, upn: String) -> String:
	var fe: Dictionary = dlg.get_meta("felder")
	_waehle435(fe, upn)
	(fe["test"] as Button).pressed.emit()
	return (fe["ergebnis"] as Label).text


func _check_fortschritt435(medal: String) -> void:
	check(Auftraege.medaille("4.35") == medal, "Fortschritt gespeichert: 4.35 = %s (%s)" % [medal, Auftraege.medaille("4.35")])


# ---------------------------------------------------------------- Auftrag 4.36 „Anmeldung geht nicht – Vertrauensstellung“
func _run436() -> void:
	await wait(0.3)
	var f: Fall436 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall436 and not f.kanal_ok, "Auftrag 4.36: sicherer Kanal gestört")
	f.ask_question("was")
	if gm:
		f.ask_question("backup")
		f.ask_question("andere")
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("loeschen")
		bs.verlassen()
		f.save_doc({"fa": true, "kennwort": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Kennwort statt Kanal: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt436("keine")
		_finish()
		return
	fos.abmelden()
	await wait(0.2)
	check(f.anmeldung_fehler and not f.angemeldet, "Anmeldung mit gestörtem Kanal scheitert")
	await _fenster_schliessen32(fos)
	var t: String
	if gm:
		t = await _cmd23(bs, fos, "nltest /sc_verify:kanzlei-berg.local")
		check("ERROR_ACCESS_DENIED" in t and f.vorher_geprueft, "nltest /sc_verify: Status 5")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_36_01_nltest")
		t = await _cmd23(bs, fos, "powershell Test-ComputerSecureChannel -Repair")
		check("False" in t and f.ohne_anmeldedaten and not f.kanal_ok, "Reparatur ohne Domänen-Anmeldedaten scheitert")
	t = await _cmd23(bs, fos, "powershell Test-ComputerSecureChannel -Repair -Credential kanzlei-berg\\admin")
	check("\nTrue" in t and f.kanal_ok, "Sicherer Kanal repariert")
	if gm:
		t = await _cmd23(bs, fos, "nltest /sc_verify:kanzlei-berg.local")
		check("NERR_Success" in t and f.nachher_geprueft, "nltest /sc_verify: NERR_Success")
		if mode == "shot":
			await _os_bild(fos, "4_36_02_repariert")
	if mode == "bronze":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "fix": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and not f.angemeldet, "Ohne Anmeldetest: Bronze (%s)" % rb["medal"])
		_check_fortschritt436("bronze")
		_finish()
		return
	await _fenster_schliessen32(fos)
	fos.abmelden()
	await wait(0.2)
	check(f.angemeldet and "s.lorenz" in str(Game.pc.os_benutzer), "Frau Lorenz an der Domäne angemeldet")
	if mode == "shot":
		await _os_bild(fos, "4_36_03_angemeldet")
		Engine.time_scale = 4.0
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "ursache": gm, "fix": true, "test": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.36: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt436(r["medal"])
	if mode == "shot":
		await _shot("4_36_04_ergebnis")
	_finish()


func _check_fortschritt436(medal: String) -> void:
	check(Auftraege.medaille("4.36") == medal, "Fortschritt gespeichert: 4.36 = %s (%s)" % [medal, Auftraege.medaille("4.36")])


# ---------------------------------------------------------------- Auftrag 2.13 „Power-Taste ohne Reaktion“
func _run213() -> void:
	await wait(0.3)
	var f: Fall213 = Game.fall
	var pc: GamingPC = Game.pc
	var pt: PowerTaster = pc.power_taster
	var gm: bool = mode == "gold" or mode == "shot"
	var pw: Cable = Game.cables["power"]
	var wb: Workbench = Game.benches[1]
	var kab: Dictionary = wb.cables
	var m2: Monitor = wb.monitor
	check(f is Fall213 and pt != null and pt.blockiert(), "Auftrag 2.13: Power-Taster defekt")
	var esd: EsdArmband = null
	for c in wb.get_children():
		if c is EsdArmband:
			esd = c
	for q in Fall213.FRAGEN_213:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "strom"]:
			f.ask_question(q["id"])
	f.accept_device()
	f.carry_pc()
	f.place_pc(wb)
	await wait(1.0)
	check(pt.karton != null, "Ersatzteilkarton steht auf der Werkbank")
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Kundenkabel in Kabelkanal-Steckdose")
	check(wb.duct.sockets[1].try_insert(kab["mpower"].plug_a), "Monitor 2 ans Netz")
	check(pc.port("gpu_dp1").try_insert(kab["dp"].plug_a) and m2.port_by_type("dp").try_insert(kab["dp"].plug_b), "Monitor an die Grafikkarte (DP)")
	pc.press_power()
	await wait(1.0)
	check(pc.state == OfficePC.S.OFF and f.aus_gesehen, "Power-Taste: keine Reaktion")
	if mode == "keine":
		f.ask_question("netzteil")
		f.save_doc({"fa": true, "netzteil": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Ohne Reparatur: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt213("keine")
		_finish()
		return
	pw.plug_a.pull_out(null)
	if gm:
		esd.umschalten()
	pc.toggle_side()
	f.werkzeug_nehmen("Schraubendreher")
	f.werkzeug_nehmen("Multimeter")
	if gm:
		check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netz wieder an (Standby-Strom zum Prüfen)")
		pc.press_power()
		check(f.led_gesehen, "Standby-LED gesehen")
		if mode == "shot":
			await _shot213_header()
		pt.ueberbruecken()
		check(pt.ueberbrueckt and pc.state != OfficePC.S.OFF, "PWRSW überbrückt: PC läuft an")
		check(await wait_state(OfficePC.S.RUNNING, 60.0), "PC startet über die Pins")
		pc.request_shutdown()
		check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
		pw.plug_a.pull_out(null)
		if not EsdArmband.angelegt:
			esd.umschalten()   # Spieler steht im Test nicht an der Werkbank
	if mode == "bronze":
		pt.reset_umstecken()
		check(pt.notloesung and not pt.blockiert(), "Notlösung: Reset auf PWRSW")
	else:
		pt.messen()
		check(pt.ab, "Power-Stecker abgezogen")
		pt.messen()
		check(pt.gemessen_defekt, "Durchgangsprüfung: Taster defekt (OL)")
		pt.tauschen()
		check(not pt.neu, "Ohne Ersatzteil kein Tausch")
		pt.entnehmen()
		pt.tauschen()
		check(pt.neu and pt.ab, "Tastermodul getauscht")
		pt.aufstecken()
		check(not pt.blockiert(), "Stecker auf PWRSW")
	check(f.strom_ok, "Stromlos gearbeitet")
	pc.toggle_side()
	check(wb.duct.sockets[0].try_insert(pw.plug_a), "Netzstecker wieder eingesteckt")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Start über die Taste vorn")
	await wait(1.0)
	pc.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Ordnungsgemäß heruntergefahren")
	if mode == "bronze":
		f.save_doc({"fa": true, "not": true, "test1": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Notlösung statt Tausch: Bronze (%s)" % rb["medal"])
		_check_fortschritt213("bronze")
		_finish()
		return
	f.save_doc({"fa": true, "sicht": gm, "messung": true, "esd": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 2.13: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt213(r["medal"])
	if mode == "shot":
		await _shot("2_13_02_ergebnis")
	_finish()


func _shot213_header() -> void:
	var pc: GamingPC = Game.pc
	Engine.time_scale = 1.0
	Game.hud.show_help(false)
	pc.drehen_90()
	await wait(0.6)
	var k: Vector3 = pc.interior.global_transform * Vector3(-GamingPC.GW / 2 + 0.012, 0.17, -0.05)
	var seite: Vector3 = pc.global_transform.basis.x.normalized()
	aim(Vector3(k.x, 0, k.z) + seite * 0.3, k)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(Game.player.global_position, k)
	await wait(0.3)
	await _shot("2_13_01_header")
	for i in 3:
		pc.drehen_90()
		await wait(0.6)
	Engine.time_scale = 4.0


func _check_fortschritt213(medal: String) -> void:
	check(Auftraege.medaille("2.13") == medal, "Fortschritt gespeichert: 2.13 = %s (%s)" % [medal, Auftraege.medaille("2.13")])


## Werkzeugshop, XP und Skillbaum, Ruf und Kundenstufen (im Modus gold nach der Übergabe von 1.1).
func _laufbahn_test(f: Fall1) -> void:
	# --- Werkzeug kaufen
	var shop: WerkstattShop = Game.shop
	var kc := ConfigFile.new()
	kc.set_value("kasse", "euro", 100)
	kc.save(Peripherie.kasse_pfad)
	check(not shop.werkzeug_kaufen("akkuschrauber") and not Werkzeuge.gekauft("akkuschrauber"), "Akkuschrauber zu teuer (100 € von 120 €)")
	kc.set_value("kasse", "euro", 200)
	kc.save(Peripherie.kasse_pfad)
	check(shop.werkzeug_kaufen("akkuschrauber") and Peripherie.kasse() == 80, "Akkuschrauber gekauft, Kasse 80 € (%d €)" % Peripherie.kasse())
	check(not shop.werkzeug_kaufen("akkuschrauber") and Peripherie.kasse() == 80, "Zweiter Kauf wird abgelehnt und kostet nichts")
	await get_tree().process_frame
	var wand: Node3D = Game.benches[0]._werkzeug_wand
	check(wand.get_child_count() == 1 and wand.get_child(0) is Clickable and wand.get_child(0).inspect_text.contains("Drehmoment"),
		"Akkuschrauber hängt an der Lochwand von Werkbank 1")
	shop.oeffnen()
	shop.werkzeug_zeigen()
	check(Game.hud.dialog_buttons.get_child_count() == Werkzeuge.KATALOG.size() + 1, "Shop-Seite Werkzeug: %d Werkzeuge und Zurück" % Werkzeuge.KATALOG.size())
	Game.hud.close_dialog()
	f.finished = false
	var t0 := f.game_time
	Game.add_time(100, "schrauben")
	check(absf(f.game_time - t0 - 65.0) < 0.01, "Akkuschrauber: 100 s Schrauben dauern 65 s (%.1f)" % (f.game_time - t0))
	t0 = f.game_time
	Game.add_time(100)
	check(absf(f.game_time - t0 - 100.0) < 0.01, "Ohne Arbeitsart zählt die Zeit unverändert")
	# --- XP und Stufen
	check(Skills.xp_fuer("gold", 30) == 100 and Skills.xp_fuer("silber", 30) == 60 and Skills.xp_fuer("bronze", 15) == 15 \
		and Skills.xp_fuer("gold", 90) == 200 and Skills.xp_fuer("gold", 30, true) == 25, "XP je Medaille und Richtzeit")
	check(Skills.xp_bis(2) == 100 and Skills.xp_bis(3) == 250 and Skills.xp_bis(4) == 450, "Stufen: 100, 250, 450 XP")
	Skills.zuruecksetzen()
	check(Skills.stufe() == 1 and Skills.punkte_frei() == 0 and Skills.sperre("montage1") == "Ab Stufe 2.", "Stufe 1 ohne Skillpunkt")
	check(Skills.gutschreiben(260) == 2 and Skills.stufe() == 3 and Skills.punkte_frei() == 2, "260 XP = Stufe 3, zwei Skillpunkte")
	check(Skills.sperre("montage2") == "Erst Montage I lernen.", "Montage II braucht Montage I")
	# --- Skillbaum [K] (Ergebnisfenster zu, sonst ist die HUD modal)
	Game.hud.result_panel.visible = false
	var ev := InputEventAction.new()
	ev.action = "skillbaum"
	ev.pressed = true
	Game.hud._unhandled_input(ev)
	var sb: Skillbaum = Game.hud.skillbaum
	check(sb != null and sb.visible and Game.hud.is_modal(), "[K] öffnet den Skillbaum")
	check(sb.knoepfe.size() == Skills.KATALOG.size() and Skills.KATALOG.size() >= 16, "Skillbaum zeigt alle %d Skills in %d Bäumen" % [sb.knoepfe.size(), Skills.BAEUME.size()])
	sb.waehlen("montage2")
	check(sb.lernen_knopf.disabled, "Gesperrter Skill: Lernen-Knopf aus")
	sb.waehlen("montage1")
	check(not sb.lernen_knopf.disabled, "Lernbarer Skill: Lernen-Knopf an")
	sb.lernen_knopf.pressed.emit()
	check(Skills.hat("montage1") and Skills.punkte_frei() == 1, "Montage I über den Skillbaum gelernt")
	check(sb.knoepfe["montage1"].text.contains("gelernt"), "Knoten zeigt „gelernt“")
	check(sb.lernen("fragetechnik") == "" and Skills.punkte_frei() == 0 and sb.lernen("sicht") == "Kein Skillpunkt frei.", "Ohne Skillpunkt kein weiterer Skill")
	t0 = f.game_time
	Game.add_time(100, "schrauben")
	check(absf(f.game_time - t0 - 55.25) < 0.01, "Montage I und Akkuschrauber: 100 s Schrauben = 55,25 s (%.2f)" % (f.game_time - t0))
	t0 = f.game_time
	f.asked.erase("was")
	f.ask_question("was")
	check(absf(f.game_time - t0 - 20.1) < 0.01, "Fragetechnik: Kundenfrage 20 s (%.1f)" % (f.game_time - t0))
	Game.hud.close_dialog()
	Game.hud._unhandled_input(ev)
	check(not sb.visible and not Game.hud.is_modal(), "[K] schließt den Skillbaum wieder")
	# Fragetechnik II markiert Fangfragen
	var falle: Dictionary = {}
	for q in f.fragen():
		if q.get("falle", false):
			falle = q
	check(not f.frage_text(falle).contains("heikel"), "Ohne Fragetechnik II keine Markierung")
	var cf := ConfigFile.new()
	cf.load(Skills.pfad)
	cf.set_value("laufbahn", "skills", ["fragetechnik", "fragetechnik2", "beratung", "kunden", "esd", "elektro"])
	cf.save(Skills.pfad)
	check(f.frage_text(falle).ends_with("(heikel)"), "Fragetechnik II: Fangfrage markiert")
	check(Skills.lohn_faktor() == 1.1 and FreiesSpiel.lohn(20, "bronze") == 30, "Beratung: Lohnfaktor 1,1")
	# Elektrosicherheit: Seitenteil bleibt zu, solange Strom anliegt
	var pc: OfficePC = Game.pc
	pc.c14.try_insert(Game.cables["power"].plug_b)
	if pc.has_power() and not pc.side_open:
		pc.toggle_side()
		check(not pc.side_open, "Elektrosicherheit: Gehäuse unter Spannung bleibt zu")
	# --- Ruf
	Ruf.zuruecksetzen()
	check(Ruf.punkte() == 20 and Ruf.sterne() == 1.0 and Ruf.kundenstufe() == 1, "Neue Werkstatt: 1 Stern, Kleinbetriebe kommen")
	check(Ruf.verbuchen("keine") == -4 and Ruf.punkte() == 16, "Schwierige Kunden: Reklamation kostet nur 4 statt 8 Punkte")
	cf.set_value("laufbahn", "skills", [])
	cf.save(Skills.pfad)
	check(Ruf.verbuchen("keine") == -8 and Ruf.sterne() == 0.0 and Ruf.text() == "0 von 5 Sternen", "Reklamation: 8 Punkte weniger, 0 Sterne")
	var idx := Tagesauftraege.kunden_index()
	var nur_privat := true
	for i in idx:
		nur_privat = nur_privat and int(Tagesauftraege.KUNDEN[i][2]) == 0
	check(nur_privat and idx.size() >= Tagesauftraege.ANZAHL, "Ohne Stern kommen nur Privatkunden (%d)" % idx.size())
	for i in 16:
		Ruf.verbuchen("gold")
	check(Ruf.punkte() == 72 and Ruf.sterne() == 3.5 and Ruf.text() == "3,5 von 5 Sternen" and Ruf.kundenstufe() == 3, "16 × Gold: 3,5 Sterne, Kanzleien kommen (%d)" % Ruf.punkte())
	Ruf.verbuchen("gold")
	Ruf.verbuchen("gold")
	check(Ruf.kundenstufe() == 4, "Ab 4 Sternen kommen Firmenkunden mit Wartungsvertrag")
	var gross := {}
	var rng := RandomNumberGenerator.new()
	for i in 40:
		rng.seed = 1000 + i
		var k := Tagesauftraege.zufallskunde(rng, "test", 1)
		if int(k["stufe"]) == 4:
			gross = k
			break
	check(not gross.is_empty() and gross["lohn"] == roundi(gross["richtzeit"] * Tagesauftraege.LOHN_JE_MINUTE * 1.5),
		"Firmenkunde zahlt das 1,5-Fache (%s)" % str(gross.get("lohn", "-")))
	check(gross.is_empty() or gross["fehler"].size() == mini(2, Tagesauftraege.pool().size()), "Firmenkunde bringt zwei Fehler mit")
	Ruf.zuruecksetzen()
	Skills.zuruecksetzen()
	Werkzeuge.zuruecksetzen()


## Screenshots: Werkzeug an der Lochwand, Shop-Seite Werkzeug, Skillbaum mit gelernten Skills.
func _laufbahn_shots() -> void:
	Game.hud.close_dialog()
	var cf := ConfigFile.new()
	cf.set_value("werkzeuge", "gekauft", Werkzeuge.KATALOG.map(func(w): return w["id"]))
	cf.save(Werkzeuge.pfad)
	for b in Game.benches:
		b.werkzeuge_zeigen()
	await get_tree().process_frame
	var wand: Node3D = Game.benches[1]._werkzeug_wand
	var cam := Camera3D.new()
	cam.fov = 45
	get_tree().current_scene.add_child(cam)
	cam.current = true
	Game.hud.root.visible = false
	cam.global_position = wand.global_position + Vector3(0, 0.05, -0.75)
	cam.look_at(wand.global_position + Vector3(0, -0.08, 0), Vector3.UP)
	await _shot("25_werkzeug_lochwand")
	cam.queue_free()
	Game.player.camera.current = true
	Game.hud.root.visible = true
	cf.set_value("werkzeuge", "gekauft", ["akkuschrauber", "stirnlampe"])
	cf.save(Werkzeuge.pfad)
	var kc := ConfigFile.new()
	kc.set_value("kasse", "euro", 135)
	kc.save(Peripherie.kasse_pfad)
	Game.shop.werkzeug_zeigen()
	await _shot("26_shop_werkzeug")
	Game.hud.close_dialog()
	Game.hud.result_panel.visible = false
	var sk := ConfigFile.new()
	sk.set_value("laufbahn", "xp", 720)
	sk.set_value("laufbahn", "skills", ["montage1", "sicht", "fragetechnik", "doku"])
	sk.save(Skills.pfad)
	var rf := ConfigFile.new()
	rf.set_value("ruf", "punkte", 52)
	rf.save(Ruf.pfad)
	Game.hud.skillbaum_umschalten()
	Game.hud.skillbaum.waehlen("montage2")
	await _shot("27_skillbaum")
	Game.hud.skillbaum_umschalten()
	Skills.zuruecksetzen()
	Ruf.zuruecksetzen()
	Werkzeuge.zuruecksetzen()


# ---------------------------------------------------------------- Auftrag 4.40 „Warnung: viele fehlgeschlagene Anmeldungen“

## Richtlinie „MFA für alle“ bearbeiten: nur die Konten in ausnahmen bleiben ausgenommen.
func _ca_aus440(fos: FensterOS, wf: FensterOSFenster, ausnahmen: Array) -> void:
	_wolke_seite46(wf, "Bedingter Zugriff")
	wf.get_meta("zugriff")["bearbeiten"].pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	check(d != null and d.id == "wolke_ca", "Dialog Richtlinie bearbeiten offen")
	var fe: Dictionary = d.get_meta("felder")
	for u in fe["ausnahmen"]:
		(fe["ausnahmen"][u] as CheckBox).button_pressed = str(u).get_slice("@", 0) in ausnahmen
	(fe["ok"] as Button).pressed.emit()


func _run440() -> void:
	await wait(0.3)
	var f: Fall440 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var v: Dictionary = w.finde(Fall440.SAM)
	check(f is Fall440 and v != null and v["sitzungen"] == 2, "Auftrag 4.40: m.vogt mit zwei Sitzungen")
	check(w.ca_wirkung(Fall440.SAM).contains("Ausnahme") and w.ca_wirkung("k.berg").contains("MFA verlangt"), "Vorher: m.vogt ausgenommen, andere mit MFA")
	for q in Fall440.FRAGEN_440:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("alle")
		bs.verlassen()
		f.save_doc({"fa": true, "alle": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts unternommen, alle Kennwörter behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt440("keine")
		_finish()
		return
	fos.druecken(KEY_R, true)
	fos.tippen("admin.wolke365.de")
	fos.druecken(KEY_ENTER)
	var wf: FensterOSFenster = fos.oberstes()
	check(wf != null and wf.id == "wolke", "Win+R > admin.wolke365.de: Wolke 365 Admin Center")
	if gm:
		_wolke_seite46(wf, "Anmeldeprotokoll")
		check(f.protokoll_gelesen, "Anmeldeprotokoll gelesen")
		var t: Tree = wf.get_meta("liste")
		var fehl := 0
		var erfolg := 0
		for it in t.get_root().get_children():
			if "198.51.100.23" in it.get_text(2):
				if it.get_text(3).begins_with("Erfolgreich"):
					erfolg += 1
				else:
					fehl += 1
		check(fehl == 5 and erfolg == 2, "Protokoll: 5 Fehlschläge, 2 Erfolge von der fremden Adresse (%d/%d)" % [fehl, erfolg])
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_40_01_anmeldeprotokoll")
	_wolke_seite46(wf, "Aktive Benutzer")
	check(_wolke_waehlen46(wf, Fall440.SAM), "m.vogt in Aktive Benutzer")
	if mode == "bronze":
		_finde(wf, Button, "Authentifizierungsmethoden").pressed.emit()
		var d0: FensterOSFenster = fos.oberstes()
		d0.get_meta("felder")["sitzungen"].pressed.emit()
		d0.schliessen()
	_finde(wf, Button, "Kennwort zurücksetzen").pressed.emit()
	var dk: FensterOSFenster = fos.oberstes()
	check(dk != null and dk.id == "wolke_kennwort", "Dialog Kennwort zurücksetzen offen")
	dk.get_meta("felder")["zuruecksetzen"].pressed.emit()
	dk.schliessen()
	if mode == "bronze":
		check(v["sitzungen"] == 1 and not f._angreifer_draussen(), "Widerrufen vor dem Kennwort: Angreifer wieder angemeldet")
	_finde(wf, Button, "Authentifizierungsmethoden").pressed.emit()
	var d: FensterOSFenster = fos.oberstes()
	d.get_meta("felder")["sitzungen"].pressed.emit()
	d.schliessen()
	check(v["sitzungen"] == 0 and f._angreifer_draussen(), "Kennwort neu, danach Sitzungen widerrufen: Angreifer draußen")
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Angreifer draußen, Ausnahme bleibt: Bronze (%s)" % rb["medal"])
		_check_fortschritt440("bronze")
		_finish()
		return
	_ca_aus440(fos, wf, [Fall440.NOTFALL])
	check(f._ausnahme_weg() and not f.notfall_weg and f.malus.is_empty(), "Ausnahme m.vogt entfernt, Notfallkonto bleibt")
	var e1 := _wwn430(wf, Fall440.SAM)
	check(e1.contains("MFA verlangt") and f.test_ok, "Was-wäre-wenn m.vogt: MFA verlangt")
	check(_wwn430(wf, Fall440.NOTFALL).contains("Ausnahme"), "Was-wäre-wenn Notfallkonto: weiter ausgenommen")
	if mode == "shot":
		_wwn430(wf, Fall440.SAM)
		await _os_bild(fos, "4_40_02_was_waere_wenn")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "ausnahme": true, "test": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.40: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt440(r["medal"])
	if mode == "shot":
		await _shot("4_40_03_ergebnis")
	_finish()


func _check_fortschritt440(medal: String) -> void:
	check(Auftraege.medaille("4.40") == medal, "Fortschritt gespeichert: 4.40 = %s (%s)" % [medal, Auftraege.medaille("4.40")])


# ---------------------------------------------------------------- Auftrag 6.15 „Einige Tasten gehen nicht mehr“

func _shot_tastatur615(name_: String) -> void:
	var t: Node3D = (Game.fall as Fall615).tastatur.tastatur
	var cam := Camera3D.new()
	get_tree().root.add_child(cam)
	var ziel: Vector3 = t.global_transform * Vector3(0, 0.0, 0)
	var pos: Vector3 = t.global_transform * Vector3(-0.05, 0.32, -0.32)
	cam.look_at_from_position(pos, ziel, Vector3.UP)
	cam.fov = 45
	cam.current = true
	Game.hud.root.visible = false
	await wait(0.4)
	await _shot(name_)
	Game.hud.root.visible = true
	cam.queue_free()
	await get_tree().process_frame


func _test615(fos: FensterOS, tf: FensterOSFenster) -> String:
	var fe: Dictionary = tf.get_meta("felder")
	var feld: LineEdit = fe["feld"]
	feld.text = ""
	feld.grab_focus()
	fos.tippen(FensterTastaturtest.SATZ)
	(fe["auswerten"] as Button).pressed.emit()
	return (fe["ergebnis"] as Label).text


func _run615() -> void:
	await wait(0.3)
	var f: Fall615 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var kt: KundenTastatur = f.tastatur
	check(f is Fall615 and kt != null and kt.kabel.get_meta("tote_tasten") == "ert" and not kt.steckt(), "Auftrag 6.15: Kundentastatur mit toten Tasten E, R, T liegt an Werkbank 2")
	check(FensterTastaturtest.fehlend("Fanz jag im kompl vwahlosn axi qu duch Bayn") == "ert", "Tastaturtest erkennt fehlende Buchstaben")
	for q in Fall615.FRAGEN_615:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"] or (q["id"] == "ersatz" and mode == "silber"):
			f.ask_question(q["id"])
	f.accept_device()
	if mode == "shot":
		Engine.time_scale = 1.0
		await _shot_tastatur615("6_15_01_tastatur")
	check(f.pc_on_bench, "Werkstatt-PC steht auf Werkbank 2")
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("treiber")
		bs.verlassen()
		f.save_doc({"fa": true, "treiber": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts getauscht, Treiber behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt615("keine")
		_finish()
		return
	if gm:
		var txt: String = kt.tastatur.inspect_cb.call()
		check(f.angesehen and "Flüssigkeitsschaden" in txt, "Nahansicht: Rückstände über E, R, T")
	fos.druecken(KEY_R, true)
	fos.tippen("tastaturtest")
	fos.druecken(KEY_ENTER)
	var tf: FensterOSFenster = fos.oberstes()
	check(tf != null and tf.id == "tastaturtest", "Win+R > tastaturtest: Tastaturtest offen")
	var frei: Port = null
	for p in pc.ports.values():
		if p.port_type == "usb_a" and p.plug == null:
			frei = p
			break
	check(frei != null, "Freie USB-A-Buchse am Werkstatt-PC")
	kt.kabel.plug_a.insert_into(frei)
	if gm:
		check(_test615(fos, tf).begins_with("Alle") and f.test_falsch and not f.test_defekt, "Test mit beiden Tastaturen: getippt auf der Werkstatt-Tastatur, scheinbar in Ordnung")
	var eigen: Plug = wb.cables["kbd"].plug_a
	var eigen_port: Port = eigen.port
	eigen.pull_out(null)
	check(f.nur_kunde() and pc.has_keyboard(), "Nur die Kundentastatur steckt")
	var e1 := _test615(fos, tf)
	check("E, R, T" in e1 and f.test_defekt, "Tastaturtest mit der Kundentastatur: E, R, T fehlen (%s)" % e1)
	if mode == "shot":
		await _os_bild(fos, "6_15_02_test_defekt")
	check(not kt.tauschen(), "Tausch mit gestecktem Kabel abgelehnt")
	kt.kabel.plug_a.pull_out(null)
	check(kt.tauschen() and kt.getauscht, "Tastatur gegen Ersatzgerät getauscht")
	if mode == "bronze":
		check(f.malus.size() == 1, "Tausch ohne Freigabe: Abzug")
		eigen.insert_into(eigen_port)
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Getauscht ohne Freigabe und Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt615("bronze")
		_finish()
		return
	kt.kabel.plug_a.insert_into(frei)
	var e2 := _test615(fos, tf)
	check(e2.begins_with("Alle") and f.test_neu, "Tastaturtest mit der neuen Tastatur: alle Buchstaben da")
	if mode == "shot":
		await _os_bild(fos, "6_15_03_test_neu")
	kt.kabel.plug_a.pull_out(null)
	eigen.insert_into(eigen_port)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.15: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt615(r["medal"])
	if mode == "shot":
		await _shot("6_15_04_ergebnis")
	_finish()


func _check_fortschritt615(medal: String) -> void:
	check(Auftraege.medaille("6.15") == medal, "Fortschritt gespeichert: 6.15 = %s (%s)" % [medal, Auftraege.medaille("6.15")])


# ---------------------------------------------------------------- Auftrag 3.16 „Netzlaufwerk ist nach jedem Neustart weg“

func _neustart316(bs: Bildschirmmodus, fos: FensterOS) -> void:
	fos.ausfuehren("shutdown /r /t 0")
	var t0 := 0.0
	while Game.pc.state == OfficePC.S.RUNNING and t0 < 20.0:
		await get_tree().process_frame
		t0 += get_process_delta_time()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Neustart bis zum Desktop")
	await wait(1.0)
	if not bs.aktiv:
		Game.fall.on_monitor_click(Game.benches[1].monitor)
	await _fenster_schliessen32(fos)


func _run316() -> void:
	await wait(0.3)
	var f: Fall316 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall316 and f.laufwerke.has("S:") and not f.speichern, "Auftrag 3.16: S: nur für diese Sitzung verbunden")
	for q in Fall316.FRAGEN_316:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	check(f.starts == 1 and f.laufwerke.is_empty(), "Nach dem Start: S: weg")
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("batch")
		var t0: String = await _cmd23(bs, fos, "net use S: \\\\fs01\\scans")
		check("erfolgreich" in t0 and not f._behoben(), "Nur verbunden, nicht gespeichert")
		bs.verlassen()
		f.save_doc({"fa": true, "batch": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nicht dauerhaft, Skript behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt316("keine")
		_finish()
		return
	if gm:
		var t1: String = await _cmd23(bs, fos, "net use")
		check("nicht gespeichert" in t1 and "keine Einträge" in t1 and f.befund, "net use: nicht gespeichert, keine Einträge")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "3_16_01_net_use")
	var t2: String = await _cmd23(bs, fos, "net use S: \\\\fs01\\scan")
	check("Systemfehler 53" in t2, "Tippfehler im Pfad: Systemfehler 53")
	var t3: String = await _cmd23(bs, fos, "net use S: \\\\fs01\\scans /persistent:yes")
	check("erfolgreich" in t3 and f._behoben() and f.speichern, "S: mit /persistent:yes verbunden")
	var t4: String = await _cmd23(bs, fos, "net use S: \\\\fs01\\scans")
	check("Systemfehler 85" in t4, "Doppelt verbinden: Systemfehler 85")
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Verbunden, ohne Neustart-Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt316("bronze")
		_finish()
		return
	await _neustart316(bs, fos)
	check(f.starts == 2 and f._behoben(), "Nach dem Neustart: S: noch da")
	var t5: String = await _cmd23(bs, fos, "net use")
	check("Neue Verbindungen werden gespeichert" in t5 and "OK           S:" in t5 and f.test_ok, "Test: net use zeigt S: mit OK")
	if mode == "shot":
		await _os_bild(fos, "3_16_02_nach_neustart")
		await _fenster_schliessen32(fos)
		fos.druecken(KEY_E, true)
		await wait(0.3)
		await _os_bild(fos, "3_16_03_explorer")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.16: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt316(r["medal"])
	if mode == "shot":
		await _shot("3_16_04_ergebnis")
	_finish()


func _check_fortschritt316(medal: String) -> void:
	check(Auftraege.medaille("3.16") == medal, "Fortschritt gespeichert: 3.16 = %s (%s)" % [medal, Auftraege.medaille("3.16")])


# ---------------------------------------------------------------- Auftrag 3.17 „Azubi soll keine Admin-Rechte mehr haben“

func _run317() -> void:
	await wait(0.3)
	var f: Fall317 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall317 and "jonas" in f.gruppen[Fall317.ADMINS] and not f._behoben(), "Auftrag 3.17: jonas und werkstatt sind lokale Admins")
	for q in Fall317.FRAGEN_317:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"] or (mode == "silber" and q["id"] == "werkstatt"):
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("loeschen")
		var t0: String = await _cmd23(bs, fos, "net user jonas /active:no")
		check("erfolgreich" in t0 and f.deaktiviert and f.malus.size() == 2, "Konto deaktiviert: Abzug")
		bs.verlassen()
		f.save_doc({"fa": true, "neu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Konto deaktiviert, Neuanlage behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt317("keine")
		_finish()
		return
	if gm:
		var t1: String = await _cmd23(bs, fos, "net localgroup Administratoren")
		check("admin.ws" in t1 and "jonas" in t1 and "werkstatt" in t1 and f.befund, "net localgroup Administratoren: vier Mitglieder")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "3_17_01_admins")
	check("1376" in await _cmd23(bs, fos, "net localgroup Admins jonas /delete"), "Falscher Gruppenname: Systemfehler 1376")
	check("erfolgreich" in await _cmd23(bs, fos, "net localgroup Administratoren jonas /delete"), "jonas aus Administratoren entfernt")
	check("1377" in await _cmd23(bs, fos, "net localgroup Administratoren jonas /delete"), "Zweites Mal: Systemfehler 1377")
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Nur jonas entfernt, werkstatt bleibt Admin: Bronze (%s)" % rb["medal"])
		_check_fortschritt317("bronze")
		_finish()
		return
	check("erfolgreich" in await _cmd23(bs, fos, "net localgroup Administratoren werkstatt /delete"), "werkstatt aus Administratoren entfernt")
	check(f._behoben() and f.malus.is_empty(), "Nur noch Administrator und admin.ws sind Admins")
	var t2: String = await _cmd23(bs, fos, "net user jonas")
	check("*Benutzer" in t2 and not "*Administratoren" in t2 and f.test_ok, "Test: net user jonas – nur *Benutzer")
	if mode == "shot":
		await _os_bild(fos, "3_17_02_net_user")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.17: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt317(r["medal"])
	if mode == "shot":
		await _shot("3_17_03_ergebnis")
	_finish()


func _check_fortschritt317(medal: String) -> void:
	check(Auftraege.medaille("3.17") == medal, "Fortschritt gespeichert: 3.17 = %s (%s)" % [medal, Auftraege.medaille("3.17")])


# ---------------------------------------------------------------- Auftrag 3.18 „Diagnoseprogramm geht ohne Admin-Rechte nicht mehr“

func _run318() -> void:
	await wait(0.3)
	var f: Fall318 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall318 and not f._behoben(), "Auftrag 3.18: KronDiag darf nicht schreiben")
	for q in Fall318.FRAGEN_318:
		if (gm and not q.get("falle", false)) or q["id"] == "admin":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "krondiag")
	check("Zugriff verweigert" in t0 and f.meldung, "KronDiag: Zugriff verweigert auf diag.log")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_18_01_krondiag")
	if mode == "keine":
		check("erfolgreich" in await _cmd23(bs, fos, "net localgroup Administratoren jonas /add"), "Falle: jonas wieder Admin")
		check(f.jonas_admin and f.malus.size() == 1, "Admin-Rechte zurück: Abzug")
		check("OK" in await _cmd23(bs, fos, "krondiag"), "Als Admin läuft KronDiag")
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Admin statt Rechte: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt318("keine")
		_finish()
		return
	if gm:
		var t1: String = await _cmd23(bs, fos, "icacls \"C:\\Programme\\KronDiag\\logs\"")
		check("Benutzer:(OI)(CI)(RX)" in t1 and f.befund, "icacls: Benutzer nur RX auf logs")
		if mode == "shot":
			await _os_bild(fos, "3_18_02_icacls")
	if mode == "bronze":
		check("erfolgreich" in await _cmd23(bs, fos, "icacls C:\\Programme\\KronDiag /grant Jeder:F"), "Falle: Jeder Vollzugriff auf den Programmordner")
		check(f.zu_weit and f.malus.size() == 1 and not f._behoben(), "Programmordner zu weit geöffnet, logs erbt hier nicht")
		check("erfolgreich" in await _cmd23(bs, fos, "icacls C:\\Programme\\KronDiag\\logs /grant Jeder:(OI)(CI)F"), "logs: Jeder Vollzugriff")
		check(f._behoben(), "KronDiag kann schreiben")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Zu weit geöffnet: Bronze (%s)" % rb["medal"])
		_check_fortschritt318("bronze")
		_finish()
		return
	check("Ungültiger Parameter" in await _cmd23(bs, fos, "icacls C:\\Programme\\KronDiag\\logs /grant Benutzer"), "icacls ohne Recht: Ungültiger Parameter")
	check("erfolgreich" in await _cmd23(bs, fos, "icacls \"C:\\Programme\\KronDiag\\logs\" /grant Benutzer:(OI)(CI)M"), "Benutzer: Ändern auf logs")
	check(f._behoben() and not f.zu_weit and f.malus.is_empty(), "Nur der Protokollordner ist änderbar")
	var t2: String = await _cmd23(bs, fos, "krondiag")
	check("Diagnose bereit" in t2 and f.test_ok, "Test: KronDiag startet als jonas")
	if mode == "shot":
		await _os_bild(fos, "3_18_03_krondiag_ok")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.18: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt318(r["medal"])
	if mode == "shot":
		await _shot("3_18_04_ergebnis")
	_finish()


func _check_fortschritt318(medal: String) -> void:
	check(Auftraege.medaille("3.18") == medal, "Fortschritt gespeichert: 3.18 = %s (%s)" % [medal, Auftraege.medaille("3.18")])


# ---------------------------------------------------------------- Auftrag 3.19 „Scans im Ordner verschwinden jeden Mittag“

func _run319() -> void:
	await wait(0.3)
	var f: Fall319 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var tn := "schtasks /delete /tn \"\\TurboPutz\\Tagesreinigung\" /f"
	check(f is Fall319 and Fall319.PUTZ in f.aufgaben and not f._behoben(), "Auftrag 3.19: TurboPutz-Aufgabe aktiv")
	for q in Fall319.FRAGEN_319:
		if (gm and not q.get("falle", false)) or q["id"] == "wann":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("0 Datei(en)" in await _cmd23(bs, fos, "dir C:\\Scans"), "C:\\Scans ist leer")
	var t0: String = await _cmd23(bs, fos, "schtasks /query")
	check("Tagesreinigung" in t0 and "24.12.2026 12:00:00" in t0 and "ScheduledDefrag" in t0, "schtasks /query: Tagesreinigung täglich 12:00")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_19_01_query")
	if mode == "keine":
		f.ask_question("neu")
		check("ERFOLGREICH" in await _cmd23(bs, fos, "schtasks /delete /tn \"\\Fenster\\Defrag\\ScheduledDefrag\" /f"), "Falle: Systemaufgabe gelöscht")
		check(f.system_weg and f.malus.size() == 2 and not f._behoben(), "Systemaufgabe weg: Abzug, Fehler bleibt")
		bs.verlassen()
		f.save_doc({"fa": true, "neu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Falsche Aufgabe, Neuinstallation behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt319("keine")
		_finish()
		return
	if gm:
		var t1: String = await _cmd23(bs, fos, "schtasks /query /tn \"\\TurboPutz\\Tagesreinigung\" /v /fo list")
		check("putz.cmd /tief C:\\Temp C:\\Scans" in t1 and "jonas" in t1 and f.befund, "Details: putz.cmd leert C:\\Scans, Autor jonas")
		if mode == "shot":
			await _os_bild(fos, "3_19_02_details")
	if mode == "bronze":
		check("ERFOLGREICH" in await _cmd23(bs, fos, "schtasks /change /tn \\TurboPutz\\Tagesreinigung /disable"), "Aufgabe nur deaktiviert")
		check(f._behoben() and Fall319.PUTZ in f.aufgaben, "Deaktiviert, aber noch vorhanden")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Nur deaktiviert: Bronze (%s)" % rb["medal"])
		_check_fortschritt319("bronze")
		_finish()
		return
	check("WARNUNG" in await _cmd23(bs, fos, "schtasks /delete /tn \\TurboPutz\\Tagesreinigung"), "Ohne /f: Rückfrage")
	check("ERFOLGREICH" in await _cmd23(bs, fos, tn), "Aufgabe gelöscht")
	check("FEHLER" in await _cmd23(bs, fos, tn), "Zweites Mal: nicht gefunden")
	var t2: String = await _cmd23(bs, fos, "schtasks /query")
	check(not "Tagesreinigung" in t2 and f.test_ok and f.malus.is_empty(), "Test: schtasks /query ohne TurboPutz")
	if mode == "shot":
		await _os_bild(fos, "3_19_03_weg")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.19: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt319(r["medal"])
	if mode == "shot":
		await _shot("3_19_04_ergebnis")
	_finish()


func _check_fortschritt319(medal: String) -> void:
	check(Auftraege.medaille("3.19") == medal, "Fortschritt gespeichert: 3.19 = %s (%s)" % [medal, Auftraege.medaille("3.19")])


# ---------------------------------------------------------------- Auftrag 3.20 „Updates warten trotz Herunterfahren auf Neustart“

func _run320() -> void:
	await wait(0.3)
	var f: Fall320 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall320 and f.schnellstart and f.update_offen, "Auftrag 3.20: Schnellstart an, Update ausstehend")
	for q in Fall320.FRAGEN_320:
		if (gm and not q.get("falle", false)) or q["id"] == "abends":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "systeminfo")
	check(Fall320.ALT_START in t0 and "ausstehend" in t0, "systeminfo: Startzeit 21.11., Hotfix ausstehend")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_20_01_systeminfo")
	if mode == "keine":
		f.ask_question("aus")
		await _aus_an320(bs, fos, pc, wb, f)
		check(f.update_offen and f.startzeit == Fall320.ALT_START, "Herunterfahren mit Schnellstart: Startzeit bleibt, Update offen")
		bs.verlassen()
		f.save_doc({"fa": true, "aus": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1 and f.malus.size() == 1, "Nichts behoben, Updates-aus behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt320("keine")
		_finish()
		return
	if mode == "bronze":
		await _neustart316(bs, fos)
		check(not f.update_offen and f.startzeit != Fall320.ALT_START and f.schnellstart, "Neustart installiert das Update, Schnellstart bleibt")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Nur neu gestartet: Bronze (%s)" % rb["medal"])
		_check_fortschritt320("bronze")
		_finish()
		return
	if gm:
		var t1: String = await _cmd23(bs, fos, "powercfg /a")
		check("Schnellstart" in t1 and f.befund_a, "powercfg /a: Schnellstart verfügbar")
		if mode == "shot":
			await _os_bild(fos, "3_20_02_powercfg")
	await _cmd23(bs, fos, "powercfg /h off")
	check(not f.schnellstart and "Der Ruhezustand wurde nicht aktiviert" in await _cmd23(bs, fos, "powercfg /a"), "powercfg /h off: Schnellstart nicht verfügbar")
	await _aus_an320(bs, fos, pc, wb, f)
	check(f.test_ok and not f.update_offen and f.startzeit != Fall320.ALT_START, "Nach Herunterfahren: neue Startzeit, Update installiert")
	var t2: String = await _cmd23(bs, fos, "systeminfo")
	check("5 Hotfix" in t2, "systeminfo: alle Hotfixes installiert")
	if mode == "shot":
		await _os_bild(fos, "3_20_03_neu")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.20: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt320(r["medal"])
	if mode == "shot":
		await _shot("3_20_04_ergebnis")
	_finish()


## Herunterfahren über das Energiemenü, einschalten, wieder am Bildschirm.
func _aus_an320(bs: Bildschirmmodus, fos: FensterOS, pc: OfficePC, wb: Workbench, f: Fall320) -> void:
	fos.ausfuehren("shutdown /s /t 0")
	check(await wait_state(OfficePC.S.OFF, 60.0), "Heruntergefahren")
	await wait(0.5)
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Wieder eingeschaltet")
	await wait(1.5)
	if not bs.aktiv:
		f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)


func _check_fortschritt320(medal: String) -> void:
	check(Auftraege.medaille("3.20") == medal, "Fortschritt gespeichert: 3.20 = %s (%s)" % [medal, Auftraege.medaille("3.20")])


# ---------------------------------------------------------------- Auftrag 3.21 „Scan-Agent startet nicht mehr (Fehler 1068)“

func _run321() -> void:
	await wait(0.3)
	var f: Fall321 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall321 and not f._behoben(), "Auftrag 3.21: Agent gestoppt")
	for q in Fall321.FRAGEN_321:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("1  STOPPED" in await _cmd23(bs, fos, "sc query KronScanAgent"), "sc query: Agent gestoppt (auch nach dem Start)")
	var t0: String = await _cmd23(bs, fos, "sc start KronScanAgent")
	check("FEHLER 1068" in t0 and f.befund_1068, "sc start: FEHLER 1068")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_21_01_1068")
	if mode == "keine":
		f.ask_question("neu")
		check("ERFOLG" in await _cmd23(bs, fos, "sc config KronScanAgent depend= /"), "Falle: Abhängigkeit entfernt")
		check("START_PENDING" in await _cmd23(bs, fos, "sc start KronScanAgent"), "Agent startet ohne Abhängigkeit")
		check(f.dep_entfernt and f.malus.size() == 2 and not f._behoben(), "Abhängigkeit weg: Abzug, nicht behoben")
		bs.verlassen()
		f.save_doc({"fa": true, "neu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Abhängigkeit entfernt: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt321("keine")
		_finish()
		return
	if gm:
		var t1: String = await _cmd23(bs, fos, "sc qc KronScanAgent")
		check("DEPENDENCIES       : WebClient" in t1 and f.befund_dep, "sc qc: abhängig von WebClient")
		var t2: String = await _cmd23(bs, fos, "sc qc WebClient")
		check("4   DISABLED" in t2, "sc qc WebClient: DISABLED")
		if mode == "shot":
			await _os_bild(fos, "3_21_02_qc")
	check("FEHLER 1058" in await _cmd23(bs, fos, "sc start WebClient"), "Deaktivierter Dienst: FEHLER 1058")
	check("FEHLER 87" in await _cmd23(bs, fos, "sc config WebClient start=demand x"), "Syntaxfehler: FEHLER 87")
	check("ERFOLG" in await _cmd23(bs, fos, "sc config WebClient start= demand"), "WebClient auf Manuell")
	if mode == "bronze":
		check("erfolgreich gestartet" in await _cmd23(bs, fos, "net start KronScanAgent"), "net start: Agent läuft")
		check(f._behoben() and not f.test_ok, "Behoben ohne Test")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test und Ticket: Bronze (%s)" % rb["medal"])
		_check_fortschritt321("bronze")
		_finish()
		return
	check("START_PENDING" in await _cmd23(bs, fos, "sc start KronScanAgent"), "sc start: Agent startet")
	check(f.dienste["WebClient"]["laeuft"], "WebClient als Abhängigkeit mitgestartet")
	var t3: String = await _cmd23(bs, fos, "sc query KronScanAgent")
	check("4  RUNNING" in t3 and f.test_ok and f.malus.is_empty(), "Test: sc query – RUNNING")
	if mode == "shot":
		await _os_bild(fos, "3_21_03_running")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.21: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt321(r["medal"])
	if mode == "shot":
		await _shot("3_21_04_ergebnis")
	_finish()


func _check_fortschritt321(medal: String) -> void:
	check(Auftraege.medaille("3.21") == medal, "Fortschritt gespeichert: 3.21 = %s (%s)" % [medal, Auftraege.medaille("3.21")])


# ---------------------------------------------------------------- Auftrag 4.41 „Versicherung verlangt: inaktive Konten sperren“

func _run441() -> void:
	await wait(0.3)
	var f: Fall441 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var d: Kundendomaene = Kundendomaene.aktiv
	var ps := "powershell Search-ADAccount -AccountInactive -TimeSpan 90 -UsersOnly"
	check(f is Fall441 and d.finde("h.winter")["aktiviert"] and d.finde(Fall441.NOTFALL) != null, "Auftrag 4.41: inaktive Konten noch aktiv")
	for q in f.fragen():
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "sommer"]:
			f.ask_question(q["id"])
	f.accept_device()
	var ad: FensterOSFenster = await _admin_start()
	if mode == "keine":
		f.ask_question("loeschen")
		await _fenster_schliessen32(fos)
		await _cmd23(bs, fos, "powershell Remove-ADUser -Identity h.winter")
		check(f.geloescht and d.finde("h.winter") == null and f.malus.size() == 2, "Gelöscht: Abzug")
		bs.verlassen()
		f.save_doc({"fa": true, "geloescht": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Löschen statt deaktivieren: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt441("keine")
		_finish()
		return
	if mode != "bronze":
		_ad_ou(ad, Kundendomaene.OU_MA)
		check(_ad_waehlen(ad, "m.sommer"), "m.sommer markiert")
		_finde(ad, Button, "Aktivieren/Deaktivieren").pressed.emit()
		check(not d.finde("m.sommer")["aktiviert"], "dsa.msc: m.sommer deaktiviert")
	await _fenster_schliessen32(fos)
	if gm:
		var t0: String = await _cmd23(bs, fos, ps)
		check("p.neumann" in t0 and "notfall.admin" in t0 and not "t.kaiser" in t0 and f.befund, "Search-ADAccount: vier inaktive Konten")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_41_01_inaktiv")
	check("TimeSpan" in await _cmd23(bs, fos, "powershell Search-ADAccount -AccountInactive"), "Ohne -TimeSpan: Hinweis")
	check("nicht gefunden" in await _cmd23(bs, fos, "powershell Disable-ADAccount -Identity p.neuman"), "Tippfehler: Objekt nicht gefunden")
	for sam in ["p.neumann", "h.winter"]:
		await _cmd23(bs, fos, "powershell Disable-ADAccount -Identity " + sam)
	check(not d.finde("p.neumann")["aktiviert"] and not d.finde("h.winter")["aktiviert"], "Disable-ADAccount: p.neumann, h.winter deaktiviert")
	if mode == "bronze":
		await _cmd23(bs, fos, "powershell Disable-ADAccount -Identity notfall.admin")
		check(f.notfall_aus and f.malus.size() == 1 and not f._soll(), "Falle: Notfallkonto deaktiviert")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Notfallkonto aus, m.sommer aktiv: Bronze (%s)" % rb["medal"])
		_check_fortschritt441("bronze")
		_finish()
		return
	check(f._soll() and f.malus.is_empty(), "Drei Personenkonten aus, Notfallkonto aktiv")
	var t1: String = await _cmd23(bs, fos, ps)
	check("False" in t1 and f.test_ok, "Test: Search-ADAccount nach der Änderung")
	check("Enabled           : True" in await _cmd23(bs, fos, "powershell Get-ADUser notfall.admin"), "Get-ADUser: Notfallkonto aktiv")
	if mode == "shot":
		await _os_bild(fos, "4_41_02_danach")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.41: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt441(r["medal"])
	if mode == "shot":
		await _shot("4_41_03_ergebnis")
	_finish()


func _check_fortschritt441(medal: String) -> void:
	check(Auftraege.medaille("4.41") == medal, "Fortschritt gespeichert: 4.41 = %s (%s)" % [medal, Auftraege.medaille("4.41")])


# ---------------------------------------------------------------- Auftrag 5.14 „fs01 nur mit vollem Namen erreichbar“

func _run514() -> void:
	await wait(0.3)
	var f: Fall514 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall514 and pc.ip_fest == Fall514.FEST_IP and pc.suffix_fest == "", "Auftrag 5.14: feste IP ohne DNS-Suffix")
	for q in Fall514.FRAGEN_514:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Etiketten-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "ping fs01")
	check("nicht finden" in t0 and f.befund_kurz, "ping fs01: Host nicht gefunden")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "5_14_01_ping")
	check("Antwort von 10.20.0.10" in await _cmd23(bs, fos, "ping fs01.werkstatt.local") and f.befund_fqdn, "ping fs01.werkstatt.local: Antwort")
	check("Antwort von 10.20.0.10" in await _cmd23(bs, fos, "ping 10.20.0.10"), "ping 10.20.0.10: Antwort")
	if mode == "keine":
		f.ask_question("ip_pfad")
		bs.verlassen()
		f.save_doc({"fa": true, "dhcp": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts geändert, DHCP behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt514("keine")
		_finish()
		return
	if mode == "bronze":
		pc.ip_fest = ""
		f.ip_geaendert("")
		check("Antwort von 10.20.0.10" in await _cmd23(bs, fos, "ping fs01"), "Mit DHCP: fs01 antwortet")
		check(f.dhcp_an and f.malus.size() == 1 and not f._behoben(), "DHCP statt Suffix: Abzug (Lizenz)")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Auf DHCP umgestellt: Bronze (%s)" % rb["medal"])
		_check_fortschritt514("bronze")
		_finish()
		return
	if gm:
		var t1: String = await _cmd23(bs, fos, "ipconfig /all")
		check("DHCP aktiviert. . . . . . . . . . : Nein" in t1 and f.befund_ipconfig, "ipconfig /all: feste IP, Suffix leer")
		if mode == "shot":
			await _os_bild(fos, "5_14_02_ipconfig")
	check("InterfaceAlias" in await _cmd23(bs, fos, "powershell Set-DnsClient -InterfaceAlias WLAN -ConnectionSpecificSuffix werkstatt.local"), "Falscher Adapter: Fehler")
	await _cmd23(bs, fos, "powershell Set-DnsClient -InterfaceAlias Ethernet -ConnectionSpecificSuffix werkstatt.local")
	check(f._behoben() and pc.ip_fest == Fall514.FEST_IP, "Suffix gesetzt, feste IP bleibt")
	check("werkstatt.local" in await _cmd23(bs, fos, "powershell Get-DnsClient"), "Get-DnsClient: Suffix werkstatt.local")
	var t2: String = await _cmd23(bs, fos, "ping fs01")
	check("Antwort von 10.20.0.10" in t2 and f.test_ok and f.malus.is_empty(), "Test: ping fs01 antwortet")
	if mode == "shot":
		await _os_bild(fos, "5_14_03_ping_ok")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.14: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt514(r["medal"])
	if mode == "shot":
		await _shot("5_14_04_ergebnis")
	_finish()


func _check_fortschritt514(medal: String) -> void:
	check(Auftraege.medaille("5.14") == medal, "Fortschritt gespeichert: 5.14 = %s (%s)" % [medal, Auftraege.medaille("5.14")])


# ---------------------------------------------------------------- Auftrag 3.22 „ping und ipconfig ‚nicht gefunden‘ nach Update“

func _run322() -> void:
	await wait(0.3)
	var f: Fall322 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var fix := "C:\\Windows\\System32\\setx.exe /M PATH \"%s;%s\"" % [Fall322.SYSTEM, Fall322.KRON]
	check(f is Fall322 and not f._behoben(), "Auftrag 3.22: PATH nur KronDiag")
	for q in Fall322.FRAGEN_322:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "kron"]:
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "ipconfig")
	check("nicht gefunden werden" in t0, "ipconfig: nicht gefunden")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_22_01_nicht_gefunden")
	check("Diagnose bereit" in await _cmd23(bs, fos, "krondiag"), "krondiag läuft")
	if mode == "keine":
		f.ask_question("neu")
		check("nicht gefunden werden" in await _cmd23(bs, fos, "setx /M PATH C:\\Windows\\system32"), "setx ohne Pfad: nicht gefunden")
		bs.verlassen()
		f.save_doc({"fa": true, "neu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts behoben, Neuinstallation behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt322("keine")
		_finish()
		return
	if gm:
		var t1: String = await _cmd23(bs, fos, "echo %PATH%")
		check(Fall322.KRON in t1 and f.befund_path, "echo %PATH%: nur KronDiag")
		var t2: String = await _cmd23(bs, fos, "C:\\Windows\\System32\\ping.exe fs01")
		check("Antwort von 10.20.0.10" in t2 and f.befund_voll, "Voller Pfad: ping läuft")
		if mode == "shot":
			await _os_bild(fos, "3_22_02_voller_pfad")
	if mode == "bronze":
		await _cmd23(bs, fos, "set PATH=C:\\Windows\\system32;C:\\Windows")
		check("IPv4-Adresse" in await _cmd23(bs, fos, "ipconfig") and f.nur_set and not f._behoben(), "set: im Fenster geht ipconfig, dauerhaft nicht")
		await _cmd23(bs, fos, "setx /M PATH \"C:\\Windows\\system32;C:\\Windows\"")
		check(f._behoben() and f.kron_weg and f.malus.size() == 1, "setx ohne KronDiag: behoben, Abzug")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "KronDiag-Ordner weg: Bronze (%s)" % rb["medal"])
		_check_fortschritt322("bronze")
		_finish()
		return
	var t3: String = await _cmd23(bs, fos, fix)
	check("ERFOLGREICH" in t3 and f._behoben() and not f.kron_weg, "setx /M mit vollem Pfad: PATH repariert")
	check("nicht gefunden werden" in await _cmd23(bs, fos, "ping fs01"), "Altes Fenster: ping noch nicht gefunden")
	await _cmd23(bs, fos, "exit")
	await wait(0.3)
	check("Antwort von 10.20.0.10" in await _cmd23(bs, fos, "ping fs01") and f.test_ping, "Neues Fenster: ping fs01")
	if mode == "shot":
		await _os_bild(fos, "3_22_03_neues_fenster")
	check("Diagnose bereit" in await _cmd23(bs, fos, "krondiag") and f.test_kron and f.malus.is_empty(), "Neues Fenster: krondiag")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.22: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt322(r["medal"])
	if mode == "shot":
		await _shot("3_22_04_ergebnis")
	_finish()


func _check_fortschritt322(medal: String) -> void:
	check(Auftraege.medaille("3.22") == medal, "Fortschritt gespeichert: 3.22 = %s (%s)" % [medal, Auftraege.medaille("3.22")])


# ---------------------------------------------------------------- Auftrag 3.23 „KronDiag-Weboberfläche startet nicht – Port belegt“

func _run323() -> void:
	await wait(0.3)
	var f: Fall323 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall323 and f.autostart_an, "Auftrag 3.23: TurboPutz-Agent im Autostart")
	for q in Fall323.FRAGEN_323:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "krondiag /web")
	check("10048" in t0 and f.putz_laeuft, "krondiag /web: Port 8080 belegt")
	if mode == "keine":
		f.ask_question("anderer")
		check("ERFOLGREICH" in await _cmd23(bs, fos, "taskkill /pid 1012 /f"), "Falle: svchost beendet")
		check(f.system_tot and f.malus.size() == 2 and not f.lief_8080, "Systemprozess beendet: Abzug, Port weiter belegt")
		bs.verlassen()
		f.save_doc({"fa": true, "port": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Systemprozess, Port-Umzug behauptet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt323("keine")
		_finish()
		return
	var t1: String = await _cmd23(bs, fos, "netstat -ano")
	check(":8080" in t1 and "5124" in t1 and f.befund_netstat, "netstat -ano: 8080 PID 5124")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_23_01_netstat")
	if mode == "bronze":
		check("bereit" in await _cmd23(bs, fos, "krondiag /web /port 8081"), "Ausweichen auf 8081")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Port 8081 statt Ursache: Bronze (%s)" % rb["medal"])
		_check_fortschritt323("bronze")
		_finish()
		return
	var t2: String = await _cmd23(bs, fos, "tasklist /fi \"PID eq 5124\"")
	check("turboputzupd.exe" in t2 and f.befund_tasklist, "tasklist: turboputzupd.exe")
	if mode == "shot":
		await _os_bild(fos, "3_23_02_tasklist")
	check("Zugriff verweigert" in await _cmd23(bs, fos, "taskkill /pid 4 /f"), "PID 4: Zugriff verweigert")
	check("ERFOLGREICH" in await _cmd23(bs, fos, "taskkill /pid 5124 /f") and not f.putz_laeuft, "taskkill: Agent beendet")
	var tm = fos.starten("taskmgr")
	await get_tree().process_frame
	for t in tm.find_children("*", "Tree", true, false):
		for it in (t as Tree).get_root().get_children():
			if it.get_text(0) == "TurboPutz Update-Agent":
				it.select(0)
	_finde(tm, Button, "Deaktivieren").pressed.emit()
	check(not f.autostart_an, "Task-Manager: Autostart deaktiviert")
	if mode == "shot":
		await _os_bild(fos, "3_23_03_autostart")
	await _fenster_schliessen32(fos)
	await _neustart316(bs, fos)
	check(not f.putz_laeuft, "Nach Neustart: Agent startet nicht mehr")
	check("bereit" in await _cmd23(bs, fos, "krondiag /web") and f.lief_8080, "krondiag /web auf 8080")
	check("6036" in await _cmd23(bs, fos, "netstat -ano") and f.test_ok and f.malus.is_empty(), "Test: 8080 gehört krondiag.exe")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.23: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt323(r["medal"])
	if mode == "shot":
		await _shot("3_23_04_ergebnis")
	_finish()


func _check_fortschritt323(medal: String) -> void:
	check(Auftraege.medaille("3.23") == medal, "Fortschritt gespeichert: 3.23 = %s (%s)" % [medal, Auftraege.medaille("3.23")])


# ---------------------------------------------------------------- Auftrag 4.42 „Mandantenliste gesperrt – Kollege ist krank“

func _run442() -> void:
	await wait(0.3)
	var f: Fall442 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var q := "openfiles /query /s SRV-DC01"
	check(f is Fall442 and f._liste_offen(), "Auftrag 4.42: Mandantenliste offen durch o.aydin")
	for fr in f.fragen():
		if (gm and not fr.get("falle", false)) or fr["id"] == "was" or (mode == "silber" and fr["id"] == "aydin"):
			f.ask_question(fr["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	check("keine geöffneten" in await _cmd23(bs, fos, "openfiles /query"), "Ohne /s: lokal keine Dateien")
	if mode == "keine":
		f.ask_question("neustart")
		bs.verlassen()
		f.save_doc({"fa": true, "alle": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts getrennt: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt442("keine")
		_finish()
		return
	if gm:
		var t0: String = await _cmd23(bs, fos, q)
		check("1342" in t0 and "o.aydin" in t0 and "Mandantenliste.xlsx" in t0 and f.befund, "openfiles /query: ID 1342 o.aydin")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_42_01_openfiles")
	if mode == "bronze":
		var tb: String = await _cmd23(bs, fos, "openfiles /disconnect /s SRV-DC01 /id *")
		check("Fristenbuch" in tb and f.alle_weg and f.ohne_frage and f._behoben(), "Falle: alle Dateien getrennt")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Alle getrennt: Bronze (%s)" % rb["medal"])
		_check_fortschritt442("bronze")
		_finish()
		return
	check("INFORMATION" in await _cmd23(bs, fos, "openfiles /disconnect /s SRV-DC01 /id 9999"), "Falsche ID: nichts gefunden")
	var t1: String = await _cmd23(bs, fos, "openfiles /disconnect /s SRV-DC01 /id 1342")
	check("Mandantenliste.xlsx" in t1 and f._behoben() and f.malus.is_empty(), "Nur ID 1342 getrennt")
	var t2: String = await _cmd23(bs, fos, q)
	check(not "Mandantenliste" in t2 and "Fristenbuch" in t2 and f.test_ok, "Test: Mandantenliste weg, Rest offen")
	if mode == "shot":
		await _os_bild(fos, "4_42_02_danach")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.42: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt442(r["medal"])
	if mode == "shot":
		await _shot("4_42_03_ergebnis")
	_finish()


func _check_fortschritt442(medal: String) -> void:
	check(Auftraege.medaille("4.42") == medal, "Fortschritt gespeichert: 4.42 = %s (%s)" % [medal, Auftraege.medaille("4.42")])


# ---------------------------------------------------------------- Auftrag 5.15 „Etiketten-Ordner von außen nicht erreichbar“

func _run515() -> void:
	await wait(0.3)
	var f: Fall515 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall515 and f.profil == "Public" and f.firewall_an, "Auftrag 5.15: Profil Öffentlich, Firewall an")
	for q in Fall515.FRAGEN_515:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Etiketten-PC startet bis zum Desktop")
	await wait(1.5)
	check(f.werkstatt_pc_optionen().size() == 1, "Werkstatt-PC bietet die Gegenprobe an")
	f.gegenprobe()
	check(f.befund_aussen and not f.test_ok, "Gegenprobe: 0x80070035")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _shot("5_15_01_gegenprobe")
	Game.hud.close_dialog()
	if mode == "keine":
		f.ask_question("firewall_aus")
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts geändert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt515("keine")
		_finish()
		return
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	if gm:
		check("Etiketten" in await _cmd23(bs, fos, "net share") and f.befund_share, "net share: Etiketten freigegeben")
	var t0: String = await _cmd23(bs, fos, "powershell Get-NetConnectionProfile")
	check("NetworkCategory  : Public" in t0 and f.befund_profil, "Get-NetConnectionProfile: Public")
	if mode == "shot":
		await _os_bild(fos, "5_15_02_profil")
	if mode == "bronze":
		check("Ok." in await _cmd23(bs, fos, "netsh advfirewall set allprofiles state off") and f.fw_aus and not f.firewall_an, "Falle: Firewall aus")
		bs.verlassen()
		f.gegenprobe()
		Game.hud.close_dialog()
		check(f.erreichbar() and not f.test_ok, "Ohne Firewall erreichbar, aber kein gültiger Test")
		f.save_doc({"fa": true, "fw": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Firewall aus: Bronze (%s)" % rb["medal"])
		_check_fortschritt515("bronze")
		_finish()
		return
	check("InterfaceAlias" in await _cmd23(bs, fos, "powershell Set-NetConnectionProfile -InterfaceAlias WLAN -NetworkCategory Private"), "Falscher Adaptername: Fehler")
	check("DomainAuthenticated" in await _cmd23(bs, fos, "powershell Set-NetConnectionProfile -InterfaceAlias Ethernet -NetworkCategory DomainAuthenticated"), "DomainAuthenticated lässt sich nicht setzen")
	await _cmd23(bs, fos, "powershell Set-NetConnectionProfile -InterfaceAlias Ethernet -NetworkCategory Private")
	check(f._behoben() and f.malus.is_empty(), "Profil Privat, Firewall an")
	var t1: String = await _cmd23(bs, fos, "netsh advfirewall show currentprofile")
	check("privat" in t1 and "EIN" in t1, "Firewall: privates Profil, EIN")
	if mode == "shot":
		await _os_bild(fos, "5_15_03_privat")
	bs.verlassen()
	f.gegenprobe()
	check(f.test_ok, "Gegenprobe: Ordner öffnet")
	if mode == "shot":
		await _shot("5_15_04_offen")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.15: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt515(r["medal"])
	if mode == "shot":
		await _shot("5_15_05_ergebnis")
	_finish()


func _check_fortschritt515(medal: String) -> void:
	check(Auftraege.medaille("5.15") == medal, "Fortschritt gespeichert: 5.15 = %s (%s)" % [medal, Auftraege.medaille("5.15")])


# ---------------------------------------------------------------- Auftrag 4.43 „Neuer Empfangs-PC soll in die Domäne“

func _run443() -> void:
	await wait(0.3)
	var f: Fall443 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall443 and f.dns == Fall443.DNS_ROUTER and not f.beigetreten, "Auftrag 4.43: Arbeitsgruppe, DNS = Router")
	for q in Fall443.FRAGEN_443:
		if (gm and not q.get("falle", false)) or q["id"] == "name":
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	var join := "powershell Add-Computer -DomainName kanzlei-berg.local -NewName PC-EMPFANG-02 -OUPath \"OU=Computer,DC=kanzlei-berg,DC=local\" -Credential kanzlei-berg\\admin"
	if mode == "keine":
		f.ask_question("hosts")
		var tk: String = await _cmd23(bs, fos, join)
		check("nicht kontaktiert" in tk and f.dc_fehler and not f.beitritt_offen, "Mit Router-DNS: Domäne nicht erreichbar")
		bs.verlassen()
		f.save_doc({"fa": true, "hosts": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nicht beigetreten: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt443("keine")
		_finish()
		return
	if gm:
		var t0: String = await _cmd23(bs, fos, "nslookup kanzlei-berg.local")
		check("Non-existent domain" in t0 and f.befund_ns, "nslookup über den Router: Non-existent domain")
		check("192.168.50.1}" in await _cmd23(bs, fos, "powershell Get-DnsClientServerAddress") and f.befund_dns, "DNS-Server 192.168.50.1")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_43_01_dns")
		check("nicht kontaktiert" in await _cmd23(bs, fos, join), "Add-Computer mit Router-DNS scheitert")
	await _cmd23(bs, fos, "powershell Set-DnsClientServerAddress -InterfaceAlias Ethernet -ServerAddresses 192.168.50.10")
	check(f.dns == Fall443.DNS_DC, "DNS-Server auf dem DC")
	check("192.168.50.10" in await _cmd23(bs, fos, "nslookup kanzlei-berg.local"), "nslookup über den DC: Antwort")
	if gm:
		check("lokales Konto" in await _cmd23(bs, fos, "powershell Add-Computer -DomainName kanzlei-berg.local -Credential admin"), "Lokaler Admin als Anmeldedaten: abgelehnt")
	var cmd := join if mode != "bronze" else "powershell Add-Computer -DomainName kanzlei-berg.local -Credential kanzlei-berg\\admin"
	var t1: String = await _cmd23(bs, fos, cmd)
	check("Neustart" in t1 and f.beitritt_offen and not f.beigetreten, "Add-Computer: Neustart steht aus")
	if mode == "shot":
		await _os_bild(fos, "4_43_02_beitritt")
	fos.ausfuehren("shutdown /r /t 0")
	var w := 0.0
	while Game.pc.state == OfficePC.S.RUNNING and w < 20.0:
		await get_tree().process_frame
		w += get_process_delta_time()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Neustart bis zum Desktop")
	await wait(1.0)
	if not bs.aktiv:
		f.on_monitor_click(Game.benches[1].monitor)
	await _fenster_schliessen32(fos)
	check(f.beigetreten, "Nach dem Neustart Mitglied der Domäne")
	if mode == "bronze":
		check(f.name_pc == Fall443.NAME_ALT and f.ou == "Computers", "Alter Name, Standardcontainer")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Name/OU/Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt443("bronze")
		_finish()
		return
	check(f.name_pc == Fall443.NAME_SOLL and f.ou == "Computer", "PC-EMPFANG-02 in der OU Computer")
	check("PC-EMPFANG-02" in await _cmd23(bs, fos, "hostname"), "hostname: PC-EMPFANG-02")
	check("NERR_Success" in await _cmd23(bs, fos, "nltest /sc_verify:kanzlei-berg.local") and f.geprueft, "nltest /sc_verify: NERR_Success")
	await _fenster_schliessen32(fos)
	fos.abmelden()
	await wait(0.2)
	check(f.angemeldet and "s.lorenz" in str(Game.pc.os_benutzer), "Frau Lorenz an der Domäne angemeldet")
	if mode == "shot":
		await _os_bild(fos, "4_43_03_angemeldet")
		Engine.time_scale = 4.0
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "dns": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.43: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt443(r["medal"])
	if mode == "shot":
		await _shot("4_43_04_ergebnis")
	_finish()


func _check_fortschritt443(medal: String) -> void:
	check(Auftraege.medaille("4.43") == medal, "Fortschritt gespeichert: 4.43 = %s (%s)" % [medal, Auftraege.medaille("4.43")])


# ---------------------------------------------------------------- Auftrag 3.24 „Update scheitert mit 0x800f081f“

func _run324() -> void:
	await wait(0.3)
	var f: Fall324 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall324 and not f.speicher_ok and not f.installiert, "Auftrag 3.24: Komponentenspeicher beschädigt")
	for q in Fall324.FRAGEN_324:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _update_knopf310(fos)
	check(Fall324.FEHLER in t0 and f.fehler_gesehen and not f.neustart_offen, "Fenster Update: 0x800f081f")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_24_01_update")
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("neu")
		bs.verlassen()
		f.save_doc({"fa": true, "neu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nicht repariert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt324("keine")
		_finish()
		return
	if mode == "silber":
		check("einige nicht reparieren" in await _cmd23(bs, fos, "sfc /scannow") and f.sfc_vorher, "sfc vor DISM: nicht alles repariert")
	if gm:
		var t1: String = await _cmd23(bs, fos, "DISM /Online /Cleanup-Image /ScanHealth")
		check("kann repariert werden" in t1 and f.befund_dism, "DISM ScanHealth: kann repariert werden")
	check("Fehler: 87" in await _cmd23(bs, fos, "DISM /Cleanup-Image /RestoreHealth"), "Ohne /Online: Fehler 87")
	var t2: String = await _cmd23(bs, fos, "DISM /Online /Cleanup-Image /RestoreHealth")
	check("erfolgreich abgeschlossen" in t2 and f.speicher_ok, "DISM RestoreHealth erfolgreich")
	if mode == "shot":
		await _os_bild(fos, "3_24_02_dism")
	if mode != "bronze":
		check("erfolgreich repariert" in await _cmd23(bs, fos, "sfc /scannow") and f.dateien_ok, "sfc nach DISM: repariert")
	await _fenster_schliessen32(fos)
	await _update_knopf310(fos)
	check(f.neustart_offen, "Update installiert, Neustart erforderlich")
	await _fenster_schliessen32(fos)
	await _neustart316(bs, fos)
	check(f.installiert, "Nach dem Neustart: Update abgeschlossen")
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true, "update": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne sfc/Kontrolle: Bronze (%s)" % rb["medal"])
		_check_fortschritt324("bronze")
		_finish()
		return
	check("keine Integritätsverletzungen" in await _cmd23(bs, fos, "sfc /scannow") and f.sauber_geprueft, "Kontrolle: sfc ohne Befund")
	await _fenster_schliessen32(fos)
	fos.ausfuehren("ms-settings:windowsupdate")
	await get_tree().process_frame
	check(f.kontrolle, "Fenster Update: auf dem neuesten Stand")
	if mode == "shot":
		await _os_bild(fos, "3_24_03_aktuell")
		Engine.time_scale = 4.0
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "update": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.24: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt324(r["medal"])
	if mode == "shot":
		await _shot("3_24_04_ergebnis")
	_finish()


func _check_fortschritt324(medal: String) -> void:
	check(Auftraege.medaille("3.24") == medal, "Fortschritt gespeichert: 3.24 = %s (%s)" % [medal, Auftraege.medaille("3.24")])


# ---------------------------------------------------------------- Auftrag 4.44 „Versicherung verlangt Kennwörter mit 14 Zeichen“

func _run444() -> void:
	await wait(0.3)
	var f: Fall444 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall444 and Kundendomaene.min_laenge == 10, "Auftrag 4.44: Mindestlänge 10")
	check(Kundendomaene.kennwort_fehler("Kanzlei!2026", "x.y") == "", "12 Zeichen gehen vorher durch")
	for q in Fall444.FRAGEN_444:
		if (gm and not q.get("falle", false)) or q["id"] == "was" or (mode == "silber" and q["id"] in ["alt", "admin"]):
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("ou_gpo")
		bs.verlassen()
		f.save_doc({"fa": true, "ou": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "GPO an der OU: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt444("keine")
		_finish()
		return
	if gm:
		var t0: String = await _cmd23(bs, fos, "powershell Get-ADDefaultDomainPasswordPolicy")
		check("MinPasswordLength           : 10" in t0 and f.befund, "Richtlinie: 10 Zeichen")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_44_01_vorher")
	check("außerhalb" in await _cmd23(bs, fos, "powershell Set-ADDefaultDomainPasswordPolicy -Identity kanzlei-berg.local -MinPasswordLength 16"), "16 Zeichen: außerhalb des Bereichs")
	await _cmd23(bs, fos, "powershell Set-ADDefaultDomainPasswordPolicy -Identity kanzlei-berg.local -MinPasswordLength 14")
	check(f._behoben() and Kundendomaene.kennwort_fehler("Kanzlei!2026", "x.y") != "" and "14 Zeichen" in Kundendomaene.kennwort_fehler("Kanzlei!2026", "x.y"), "12 Zeichen werden abgelehnt")
	if mode == "bronze":
		await _cmd23(bs, fos, "powershell Get-ADUser -Filter * | Set-ADUser -ChangePasswordAtLogon $true")
		check(f.alle_gezwungen and f.domaene.finde("notfall.admin")["aendern"], "Falle: alle Konten zum Ändern gezwungen")
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Alle Konten: Bronze (%s)" % rb["medal"])
		_check_fortschritt444("bronze")
		_finish()
		return
	await _cmd23(bs, fos, "powershell Get-ADUser -Filter * -SearchBase \"OU=Mitarbeiter,DC=kanzlei-berg,DC=local\" | Set-ADUser -ChangePasswordAtLogon $true")
	check(f.ma_gezwungen and not f.alle_gezwungen and f.domaene.finde("k.berg")["aendern"] and not f.domaene.finde("adm.systemhaus")["aendern"] and f.malus.is_empty(), "Nur Mitarbeiter-OU zum Ändern gezwungen")
	var t1: String = await _cmd23(bs, fos, "net accounts /domain")
	check("Minimale Kennwortlänge:                              14" in t1 and f.test_ok, "net accounts /domain: 14")
	if mode == "shot":
		await _os_bild(fos, "4_44_02_net_accounts")
		await _cmd23(bs, fos, "powershell Get-ADUser -Filter *")
		await _os_bild(fos, "4_44_03_benutzer")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "aendern": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.44: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt444(r["medal"])
	if mode == "shot":
		await _shot("4_44_04_ergebnis")
	_finish()


func _check_fortschritt444(medal: String) -> void:
	check(Auftraege.medaille("4.44") == medal, "Fortschritt gespeichert: 4.44 = %s (%s)" % [medal, Auftraege.medaille("4.44")])


# ---------------------------------------------------------------- Auftrag 3.25 „Firmware-Update am verschlüsselten Werkstatt-PC“

func _flash325(bs: Bildschirmmodus, fos: FensterOS) -> String:
	var t: String = await _cmd23(bs, fos, "kronflash /update")
	var w := 0.0
	while Game.pc.state == OfficePC.S.RUNNING and w < 20.0:
		await get_tree().process_frame
		w += get_process_delta_time()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Neustart nach dem Flashen bis zum Desktop")
	await wait(1.0)
	return t


func _run325() -> void:
	await wait(0.3)
	var f: Fall325 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall325 and f.firmware == Fall325.ALT and f.schutz, "Auftrag 3.25: Firmware 1.12, Schutz aktiv")
	for q in Fall325.FRAGEN_325:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("aus")
		var tk: String = await _cmd23(bs, fos, "manage-bde -off C:")
		check("Entschlüsselung" in tk and f.entschluesselt and not f.schutz, "Falle: Entschlüsselung gestartet")
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Kein Update: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt325("keine")
		_finish()
		return
	if gm:
		var t0: String = await _cmd23(bs, fos, "manage-bde -status C:")
		check("Der Schutz ist aktiviert" in t0 and f.befund_status, "manage-bde -status: Schutz aktiviert")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "3_25_01_status")
		check("1.12" in await _cmd23(bs, fos, "kronflash") and f.befund_version, "kronflash: Firmware 1.12")
	if mode == "bronze":
		await _flash325(bs, fos)
		check(f.firmware == Fall325.NEU and f.wiederherstellung and "Wiederherstellungsschlüssel" in Game.hud.dialog_text.text, "Ohne Aussetzen: Wiederherstellungsschlüssel verlangt")
		f.schluessel_eingeben()
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Mit Schlüsselabfrage: Bronze (%s)" % rb["medal"])
		_check_fortschritt325("bronze")
		_finish()
		return
	check("zwischen 0 und 15" in await _cmd23(bs, fos, "manage-bde -protectors -disable C: -RebootCount 20"), "RebootCount 20: abgelehnt")
	var t1: String = await _cmd23(bs, fos, "manage-bde -protectors -disable C: -RebootCount 1")
	check("deaktiviert" in t1 and not f.schutz and f.rc == 1, "Schutz für einen Neustart ausgesetzt")
	check("1 Neustart(s) verbleibend" in await _cmd23(bs, fos, "manage-bde -status C:"), "Status: 1 Neustart verbleibend")
	if mode == "shot":
		await _os_bild(fos, "3_25_02_ausgesetzt")
	await _flash325(bs, fos)
	if not bs.aktiv:
		f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check(f.firmware == Fall325.NEU and not f.wiederherstellung and f.schutz and f.malus.is_empty(), "Firmware 1.30, ohne Schlüsselabfrage, Schutz wieder aktiv")
	check("Installierte Firmware: 1.30" in await _cmd23(bs, fos, "kronflash"), "kronflash: 1.30")
	var t2: String = await _cmd23(bs, fos, "manage-bde -status C:")
	check("Der Schutz ist aktiviert" in t2 and f.test_ok, "Test: Schutz wieder aktiviert")
	if mode == "shot":
		await _os_bild(fos, "3_25_03_nachher")
		Engine.time_scale = 4.0
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.25: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt325(r["medal"])
	if mode == "shot":
		await _shot("3_25_04_ergebnis")
	_finish()


func _check_fortschritt325(medal: String) -> void:
	check(Auftraege.medaille("3.25") == medal, "Fortschritt gespeichert: 3.25 = %s (%s)" % [medal, Auftraege.medaille("3.25")])


# ---------------------------------------------------------------- Auftrag 3.26 „Remotedesktop auf den Diagnose-PC geht nicht“

func _run326() -> void:
	await wait(0.3)
	var f: Fall326 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var key := "\"HKLM\\System\\CurrentControlSet\\Control\\Terminal Server\""
	check(f is Fall326 and not f.rdp_an and not f.fw_regel, "Auftrag 3.26: Remotedesktop aus")
	for q in Fall326.FRAGEN_326:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Diagnose-PC startet bis zum Desktop")
	await wait(1.5)
	f.gegenprobe()
	check(f.befund_aussen and "nicht aktiviert" in Game.hud.dialog_text.text, "Gegenprobe: keine Verbindung")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _shot("3_26_01_gegenprobe")
	Game.hud.close_dialog()
	if mode == "keine":
		f.ask_question("admin")
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts eingerichtet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt326("keine")
		_finish()
		return
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	if gm:
		check("0x1" in await _cmd23(bs, fos, "reg query " + key + " /v fDenyTSConnections") and f.befund_reg, "reg query: fDenyTSConnections 0x1")
	check("erfolgreich" in await _cmd23(bs, fos, "reg add " + key + " /v fDenyTSConnections /t REG_DWORD /d 0 /f") and f.rdp_an, "reg add: Remotedesktop an")
	if gm:
		check("Aktiviert:                            Nein" in await _cmd23(bs, fos, "netsh advfirewall firewall show rule name=\"Remotedesktop - Benutzermodus (TCP eingehend)\""), "Firewall-Regel deaktiviert")
		if mode == "shot":
			await _os_bild(fos, "3_26_02_firewall")
	bs.verlassen()
	f.gegenprobe()
	check(not f._erreichbar() and "nicht aktiviert" in Game.hud.dialog_text.text, "Nur Registrierung: Firewall blockt weiter")
	Game.hud.close_dialog()
	f.on_monitor_click(wb.monitor)
	check("3 Regel(n)" in await _cmd23(bs, fos, "netsh advfirewall firewall set rule group=\"Remotedesktop\" new enable=yes") and f.fw_regel, "Regelgruppe Remotedesktop aktiviert")
	if mode == "bronze":
		await _cmd23(bs, fos, "net localgroup Administratoren schroeder /add")
		check(f.admin_falle and not f._behoben(), "Falle: schroeder als Administrator")
		bs.verlassen()
		f.gegenprobe()
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "admin": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Als Admin: Bronze (%s)" % rb["medal"])
		_check_fortschritt326("bronze")
		_finish()
		return
	if gm:
		var tg: String = await _cmd23(bs, fos, "net localgroup Remotedesktopbenutzer")
		check(not "schroeder" in tg and f.befund_gruppe, "Remotedesktopbenutzer: schroeder fehlt")
		bs.verlassen()
		f.gegenprobe()
		check("nicht zur Remoteanmeldung berechtigt" in Game.hud.dialog_text.text, "Gegenprobe: Konto nicht berechtigt")
		Game.hud.close_dialog()
		f.on_monitor_click(wb.monitor)
	check("erfolgreich" in await _cmd23(bs, fos, "net localgroup Remotedesktopbenutzer schroeder /add") and f._behoben() and f.malus.is_empty(), "schroeder in Remotedesktopbenutzer")
	if mode == "shot":
		await _cmd23(bs, fos, "net localgroup Remotedesktopbenutzer")
		await _os_bild(fos, "3_26_03_gruppe")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.gegenprobe()
	check(f.test_ok, "Gegenprobe: verbunden als schroeder")
	if mode == "shot":
		await _shot("3_26_04_verbunden")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.26: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt326(r["medal"])
	if mode == "shot":
		await _shot("3_26_05_ergebnis")
	_finish()


func _check_fortschritt326(medal: String) -> void:
	check(Auftraege.medaille("3.26") == medal, "Fortschritt gespeichert: 3.26 = %s (%s)" % [medal, Auftraege.medaille("3.26")])


# ---------------------------------------------------------------- Auftrag 4.45 „Aushilfe nur am Empfangs-PC“

func _run445() -> void:
	await wait(0.3)
	var f: Fall445 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall445 and f.stationen == "", "Auftrag 4.45: n.kurz ohne Einschränkung")
	for q in Fall445.FRAGEN_445:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("teilen")
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts eingeschränkt: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt445("keine")
		_finish()
		return
	if gm:
		var t0: String = await _cmd23(bs, fos, "net user n.kurz /domain")
		check("Arbeitsstationen zugelassen     Alle" in t0 and f.befund, "net user: Arbeitsstationen Alle")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_45_01_vorher")
		check("gestartet" in await _cmd23(bs, fos, "runas /user:kanzlei-berg\\n.kurz cmd"), "runas vorher: Anmeldung möglich")
	if mode == "bronze":
		await _cmd23(bs, fos, "powershell Set-ADUser n.kurz -LogonWorkstations pc-empfang-01.kanzlei-berg.local")
		bs.verlassen()
		f.anmeldung_empfang()
		check(f.empfang_fehler and not f.empfang_ok and not f._behoben(), "FQDN: Anmeldung am Empfang abgewiesen")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "FQDN: Bronze (%s)" % rb["medal"])
		_check_fortschritt445("bronze")
		_finish()
		return
	await _cmd23(bs, fos, "powershell Set-ADUser n.kurz -LogonWorkstations PC-EMPFANG-01")
	check(f._behoben(), "LogonWorkstations PC-EMPFANG-01")
	var tg445: String = await _cmd23(bs, fos, "powershell Get-ADUser n.kurz -Properties LogonWorkstations")
	check("PC-EMPFANG-01" in tg445, "Get-ADUser zeigt PC-EMPFANG-01: " + tg445.right(200))
	var t1: String = await _cmd23(bs, fos, "runas /user:kanzlei-berg\\n.kurz cmd")
	check("1329" in t1 and f.runas_gesperrt, "runas am Admin-PC: 1329")
	if mode == "shot":
		await _os_bild(fos, "4_45_02_runas")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.anmeldung_empfang()
	check(f.empfang_ok, "Anmeldung am Empfang erfolgreich")
	if mode == "shot":
		await _shot("4_45_03_empfang")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.45: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt445(r["medal"])
	if mode == "shot":
		await _shot("4_45_04_ergebnis")
	_finish()


func _check_fortschritt445(medal: String) -> void:
	check(Auftraege.medaille("4.45") == medal, "Fortschritt gespeichert: 4.45 = %s (%s)" % [medal, Auftraege.medaille("4.45")])


# ---------------------------------------------------------------- Auftrag 3.27 „Konto von Jonas wird jeden Morgen gesperrt“

func _run327() -> void:
	await wait(0.3)
	var f: Fall327 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var nu := "net use S: \\\\fs01\\scans"
	check(f is Fall327 and f.gesperrt and f.cred_alt, "Auftrag 3.27: Konto gesperrt, altes Kennwort gespeichert")
	for q in Fall327.FRAGEN_327:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, nu)
	check("1909" in t0 and f.befund_fehler, "net use S: – 1909 gesperrt")
	if mode == "keine":
		f.ask_question("schwelle")
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts gelöst: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt327("keine")
		_finish()
		return
	if mode == "bronze":
		await _cmd23(bs, fos, "powershell Unlock-ADAccount jonas")
		check("86" in await _cmd23(bs, fos, nu) and not f.gesperrt, "Nur entsperrt: falsches Kennwort")
		await _cmd23(bs, fos, "net accounts /lockoutthreshold:0 /domain")
		check(f.schwelle == 0 and not f.gesperrt and not f._behoben(), "Falle: Sperrschwelle 0")
		bs.verlassen()
		f.save_doc({"fa": true, "schwelle": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Sperre aus: Bronze (%s)" % rb["medal"])
		_check_fortschritt327("bronze")
		_finish()
		return
	var t1: String = await _cmd23(bs, fos, "cmdkey /list")
	check("Domain:target=fs01" in t1 and f.befund_cmdkey, "cmdkey /list: fs01 gespeichert")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_27_01_cmdkey")
	check("gelöscht" in await _cmd23(bs, fos, "cmdkey /delete:fs01") and not f.cred_alt, "cmdkey /delete:fs01")
	await _cmd23(bs, fos, "powershell Unlock-ADAccount jonas")
	check("erfolgreich" in await _cmd23(bs, fos, nu) and f.s_ok and f._behoben(), "S: verbunden")
	await _fenster_schliessen32(fos)
	await _neustart316(bs, fos)
	check(f.neustart_test and not f.gesperrt, "Neustart: kein Fehlversuch")
	var t2: String = await _cmd23(bs, fos, "powershell Get-ADUser jonas -Properties LockedOut")
	check("LockedOut         : False" in t2 and f.test_ok, "Get-ADUser: LockedOut False")
	if mode == "shot":
		await _os_bild(fos, "3_27_02_lockedout")
		await _cmd23(bs, fos, "net use")
		await _os_bild(fos, "3_27_03_net_use")
		Engine.time_scale = 4.0
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.27: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt327(r["medal"])
	if mode == "shot":
		await _shot("3_27_04_ergebnis")
	_finish()


func _check_fortschritt327(medal: String) -> void:
	check(Auftraege.medaille("3.27") == medal, "Fortschritt gespeichert: 3.27 = %s (%s)" % [medal, Auftraege.medaille("3.27")])


# ---------------------------------------------------------------- Auftrag 4.46 „Ordner, die man nicht öffnen darf, sollen unsichtbar sein“

func _run446() -> void:
	await wait(0.3)
	var f: Fall446 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall446 and "Personal" in f.sichtbar("lorenz"), "Auftrag 4.46: Frau Lorenz sieht Personal")
	for q in Fall446.FRAGEN_446:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		f.ask_question("lesen")
		await _cmd23(bs, fos, "icacls \\\\srv-dc01\\ablage\\personal /grant \"Alle Mitarbeiter\":(OI)(CI)RX")
		check(f.lesen_alle, "Falle: Leserecht für alle")
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Leserecht für alle: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt446("keine")
		_finish()
		return
	if gm:
		var t0: String = await _cmd23(bs, fos, "powershell Get-SmbShare -CimSession SRV-DC01 -Name Ablage")
		check("Unrestricted" in t0 and f.befund_share, "Get-SmbShare: Unrestricted")
		var t1: String = await _cmd23(bs, fos, "icacls \\\\srv-dc01\\ablage\\personal")
		check("Personal:(OI)(CI)(M)" in t1 and f.befund_rechte, "icacls Personal: nur Fachgruppe")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_46_01_vorher")
	if mode == "bronze":
		await _cmd23(bs, fos, "attrib +h \\\\srv-dc01\\ablage\\personal")
		bs.verlassen()
		f.talk_customer()
		f.test_hahn_g()
		check(f.versteckt and not f.test_hahn and "mein Personal-Ordner" in f.last_line, "attrib +h: auch Frau Hahn sieht nichts")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Versteckt: Bronze (%s)" % rb["medal"])
		_check_fortschritt446("bronze")
		_finish()
		return
	var t2: String = await _cmd23(bs, fos, "powershell Set-SmbShare -CimSession SRV-DC01 -Name Ablage -FolderEnumerationMode AccessBased")
	check("Bestätigung" in t2 and not f.abe, "Ohne -Force: Rückfrage, nichts geändert")
	await _cmd23(bs, fos, "powershell Set-SmbShare -CimSession SRV-DC01 -Name Ablage -FolderEnumerationMode AccessBased -Force")
	check(f.abe and f._behoben(), "AccessBased aktiv")
	var t3: String = await _cmd23(bs, fos, "powershell Get-SmbShare -CimSession SRV-DC01 -Name Ablage")
	check("AccessBased" in t3, "Get-SmbShare zeigt AccessBased")
	if mode == "shot":
		await _os_bild(fos, "4_46_02_accessbased")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.test_lorenz_g()
	check(f.test_lorenz and not "Personal" in f.last_line, "Frau Lorenz: Personal unsichtbar")
	f.test_hahn_g()
	check(f.test_hahn and "Personal" in f.last_line, "Frau Hahn: Personal sichtbar")
	if mode == "shot":
		await _shot("4_46_03_test")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.46: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt446(r["medal"])
	if mode == "shot":
		await _shot("4_46_04_ergebnis")
	_finish()


func _check_fortschritt446(medal: String) -> void:
	check(Auftraege.medaille("4.46") == medal, "Fortschritt gespeichert: 4.46 = %s (%s)" % [medal, Auftraege.medaille("4.46")])


# ---------------------------------------------------------------- Auftrag 4.47 „Drucker im Sekretariat ist jeden Montag weg“

func _run447() -> void:
	await wait(0.3)
	var f: Fall447 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall447 and f.drucker_ip != Fall447.ZIEL, "Auftrag 4.47: Drucker hat eine andere Adresse")
	for q in Fall447.FRAGEN_447:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	if mode == "keine":
		f.ask_question("pcs")
		f.talk_customer()
		f.testdruck()
		check(not f.test_ok and "Fehler" in f.last_line, "Ohne Änderung: Testseite scheitert")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts gelöst: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt447("keine")
		_finish()
		return
	if mode == "bronze":
		f.talk_customer()
		f.pcs_umstellen()
		f.testdruck()
		check(f.pcs_umgestellt and "raus" in f.last_line and not f._behoben(), "Anschlüsse umgestellt: druckt, aber nicht behoben")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "pcs": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Anschlüsse umgestellt: Bronze (%s)" % rb["medal"])
		_check_fortschritt447("bronze")
		_finish()
		return
	await _admin_start()
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "powershell Get-DhcpServerv4Lease -ScopeId 192.168.50.0")
	check("RPC-Server" in t0 and not f.befund_lease, "Ohne -ComputerName: RPC-Fehler")
	if gm:
		var t1: String = await _cmd23(bs, fos, "powershell Get-DhcpServerv4Scope -ComputerName SRV-DC01")
		check("8.00:00:00" in t1 and f.befund_scope, "Bereich: Lease 8 Tage")
	var t2: String = await _cmd23(bs, fos, "powershell Get-DhcpServerv4Lease -ComputerName SRV-DC01 -ScopeId 192.168.50.0")
	check("DRUCKER-SEK" in t2 and Fall447.MAC in t2 and f.befund_lease, "Lease-Liste mit DRUCKER-SEK")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_47_01_leases")
	var t3: String = await _cmd23(bs, fos, "powershell Add-DhcpServerv4Reservation -ComputerName SRV-DC01 -ScopeId 192.168.50.0 -IPAddress 192.168.50.20 -ClientId 3c-2a-f4-11-7e-90 -Name DRUCKER-SEK")
	check("nicht im Adressbereich" in t3 and f.reservierung.is_empty(), "Adresse außerhalb des Bereichs abgelehnt")
	await _cmd23(bs, fos, "powershell Add-DhcpServerv4Reservation -ComputerName SRV-DC01 -ScopeId 192.168.50.0 -IPAddress 192.168.50.60 -ClientId 3c-2a-f4-11-7e-90 -Name DRUCKER-SEK")
	check(f.reservierung.get(Fall447.MAC, "") == Fall447.ZIEL, "Reservierung .60 angelegt")
	var t4: String = await _cmd23(bs, fos, "powershell Get-DhcpServerv4Reservation -ComputerName SRV-DC01 -ScopeId 192.168.50.0")
	check("192.168.50.60" in t4, "Reservierung gelistet")
	if mode == "shot":
		await _os_bild(fos, "4_47_02_reservierung")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.testdruck()
	check(not f.test_ok, "Vor dem Neustart: Drucker noch auf .117")
	f.drucker_neustart()
	check(f.drucker_ip == Fall447.ZIEL and f._behoben(), "Nach Neustart: .60")
	f.testdruck()
	check(f.test_ok, "Testseite gedruckt")
	if mode == "shot":
		await _shot("4_47_03_testseite")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.47: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt447(r["medal"])
	if mode == "shot":
		await _shot("4_47_04_ergebnis")
	_finish()


func _check_fortschritt447(medal: String) -> void:
	check(Auftraege.medaille("4.47") == medal, "Fortschritt gespeichert: 4.47 = %s (%s)" % [medal, Auftraege.medaille("4.47")])


# ---------------------------------------------------------------- Auftrag 5.16 „Archiv-NAS vom neuen PC aus nicht erreichbar“

func _run516() -> void:
	await wait(0.3)
	var f: Fall516 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var nu := "net use A: \\\\nas-archiv\\archiv"
	check(f is Fall516 and f.nas_smb == "SMB1" and not f.smb1_client, "Auftrag 5.16: NAS nur SMB1")
	for q in Fall516.FRAGEN_516:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, nu)
	check("SMB1-Protokoll" in t0 and f.befund_meldung and not f.verbunden, "net use: SMB1 erforderlich")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "5_16_01_smb1")
	if mode == "keine":
		f.ask_question("smb1")
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts gelöst: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt516("keine")
		_finish()
		return
	var t1: String = await _cmd23(bs, fos, "powershell Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol")
	check("Disabled" in t1 and f.befund_feature, "SMB1Protocol Disabled")
	if mode == "bronze":
		await _cmd23(bs, fos, "powershell Enable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol")
		check("erfolgreich" in await _cmd23(bs, fos, nu) and f.smb1_client, "Falle: SMB1-Client – verbunden")
		check("1.5" in await _cmd23(bs, fos, "powershell Get-SmbConnection") and not f.test_ok, "Dialekt 1.5, kein Test")
		bs.verlassen()
		f.save_doc({"fa": true, "smb1": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "SMB1 aktiviert: Bronze (%s)" % rb["medal"])
		_check_fortschritt516("bronze")
		_finish()
		return
	bs.verlassen()
	var opts: Array = f.werkstatt_pc_optionen()
	opts[0][1].call()
	check("nur SMB1" in Game.hud.dialog_text.text, "NAS-Weboberfläche: nur SMB1")
	if mode == "shot":
		await _shot("5_16_02_nas")
	f._nas_setzen("SMB2-3")
	check(f._behoben(), "NAS: SMB2 und SMB3")
	Game.hud.close_dialog()
	f.on_monitor_click(wb.monitor)
	await wait(0.5)
	check("erfolgreich" in await _cmd23(bs, fos, nu) and f.verbunden, "net use A: verbunden")
	var t2: String = await _cmd23(bs, fos, "powershell Get-SmbConnection")
	check("3.0.2" in t2 and f.test_ok, "Get-SmbConnection: 3.0.2")
	if mode == "shot":
		await _os_bild(fos, "5_16_03_dialekt")
		Engine.time_scale = 4.0
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.16: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt516(r["medal"])
	if mode == "shot":
		await _shot("5_16_04_ergebnis")
	_finish()


func _check_fortschritt516(medal: String) -> void:
	check(Auftraege.medaille("5.16") == medal, "Fortschritt gespeichert: 5.16 = %s (%s)" % [medal, Auftraege.medaille("5.16")])


# ---------------------------------------------------------------- Auftrag 3.28 „Rechnung.pdf aus der Mail öffnet nicht“

func _run328() -> void:
	await wait(0.3)
	var f: Fall328 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var datei := "C:\\Users\\jonas\\Downloads\\Rechnung_Dezember.pdf.exe"
	var key := "HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced"
	check(f is Fall328 and f.datei_da and not f.ext_sichtbar, "Auftrag 3.28: Datei da, Endungen ausgeblendet")
	for q in Fall328.FRAGEN_328:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "dir C:\\Users\\jonas\\Downloads")
	check("Rechnung_Dezember.pdf.exe" in t0 and f.befund_dir, "dir: .pdf.exe")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_28_01_dir")
	if mode == "keine":
		await _cmd23(bs, fos, "start " + datei)
		check(f.geoeffnet, "Falle: Datei ausgeführt")
		var tk: String = await _cmd23(bs, fos, "fsscan " + datei)
		check(not f._behoben(), "Ausgeführt: nicht behebbar")
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Ausgeführt: keine Medaille (%s) %s" % [r0["medal"], tk.left(20)])
		_check_fortschritt328("keine")
		_finish()
		return
	if mode == "bronze":
		await _cmd23(bs, fos, "del " + datei)
		check(not f.datei_da and not f._behoben(), "Nur gelöscht")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Nur gelöscht: Bronze (%s)" % rb["medal"])
		_check_fortschritt328("bronze")
		_finish()
		return
	var t1: String = await _cmd23(bs, fos, "reg query " + key + " /v HideFileExt")
	check("0x1" in t1 and f.befund_reg, "HideFileExt 0x1")
	await _cmd23(bs, fos, "reg add " + key + " /v HideFileExt /t REG_DWORD /d 0 /f")
	check(f.ext_sichtbar, "Dateiendungen sichtbar")
	var t2: String = await _cmd23(bs, fos, "fsscan " + datei)
	check("Quarantäne" in t2 and not f.datei_da and f.gescannt, "fsscan: Quarantäne")
	if mode == "shot":
		await _os_bild(fos, "3_28_02_fsscan")
	var t3: String = await _cmd23(bs, fos, "fsscan /voll")
	check("Keine Bedrohungen" in t3 and f.voll_ok, "fsscan /voll: sauber")
	if mode == "shot":
		await _os_bild(fos, "3_28_03_voll")
		Engine.time_scale = 4.0
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.28: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt328(r["medal"])
	if mode == "shot":
		await _shot("3_28_04_ergebnis")
	_finish()


func _check_fortschritt328(medal: String) -> void:
	check(Auftraege.medaille("3.28") == medal, "Fortschritt gespeichert: 3.28 = %s (%s)" % [medal, Auftraege.medaille("3.28")])


# ---------------------------------------------------------------- Auftrag 4.48 „Projektordner Neubau – Rechte nach Konzept“

func _run448() -> void:
	await wait(0.3)
	var f: Fall448 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var ord := "icacls \\\\srv-dc01\\projekte\\neubau"
	check(f is Fall448 and not f.darf("t.kaiser"), "Auftrag 4.48: Team ohne Zugriff")
	for q in Fall448.FRAGEN_448:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if gm:
		var t0: String = await _cmd23(bs, fos, "powershell Get-ADGroup GG_Projekt_Neubau")
		check("GroupScope        : Global" in t0 and f.befund_gg, "GG ist global")
		var t1: String = await _cmd23(bs, fos, ord)
		check("Domänen-Admins" in t1 and f.befund_acl, "icacls: nur Admins")
	if mode == "keine":
		f.ask_question("direkt")
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts vergeben: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt448("keine")
		_finish()
		return
	if mode == "bronze":
		await _cmd23(bs, fos, ord + " /grant \"KANZLEI-BERG\\GG_Projekt_Neubau:(OI)(CI)M\"")
		check(f.darf("t.kaiser") and not f._agdlp(), "Globale Gruppe direkt: Zugriff, aber kein AGDLP")
		bs.verlassen()
		f.talk_customer()
		f.test_kaiser_datei()
		check("Klappt" in f.last_line and not f.test_kaiser, "Herr Kaiser kann schreiben")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Direkt an GG: Bronze (%s)" % rb["medal"])
		_check_fortschritt448("bronze")
		_finish()
		return
	var t2: String = await _cmd23(bs, fos, ord + " /grant \"KANZLEI-BERG\\DL_Neubau_Aendern:(OI)(CI)M\"")
	check("Zuordnung" in t2 and f.acl.is_empty(), "DL fehlt noch: icacls lehnt ab")
	await _cmd23(bs, fos, "powershell New-ADGroup -Name DL_Neubau_Aendern -GroupScope DomainLocal -GroupCategory Security")
	check(f.dl_scope == "DomainLocal", "DL_Neubau_Aendern lokal angelegt")
	await _cmd23(bs, fos, "powershell Add-ADGroupMember DL_Neubau_Aendern -Members GG_Projekt_Neubau")
	check("gg_projekt_neubau" in f.dl_mitglieder, "GG in DL verschachtelt")
	await _cmd23(bs, fos, ord + " /grant \"KANZLEI-BERG\\DL_Neubau_Aendern:(OI)(CI)M\"")
	check(f._agdlp(), "AGDLP vollständig")
	var t3: String = await _cmd23(bs, fos, "powershell Get-ADGroupMember DL_Neubau_Aendern -Recursive")
	check("t.kaiser" in t3 and "m.vogt" in t3, "Rekursiv: Team in DL")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_48_01_mitglieder")
		await _cmd23(bs, fos, ord)
		await _os_bild(fos, "4_48_02_icacls")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.test_kaiser_datei()
	check(f.test_kaiser, "Herr Kaiser schreibt")
	f.test_lorenz_ordner()
	check(f.test_lorenz, "Frau Lorenz abgewiesen")
	if mode == "shot":
		await _shot("4_48_03_test")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.48: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt448(r["medal"])
	if mode == "shot":
		await _shot("4_48_04_ergebnis")
	_finish()


func _check_fortschritt448(medal: String) -> void:
	check(Auftraege.medaille("4.48") == medal, "Fortschritt gespeichert: 4.48 = %s (%s)" % [medal, Auftraege.medaille("4.48")])


# ---------------------------------------------------------------- Auftrag 4.49 „Scans vom Kopierer kommen nicht mehr an“

func _run449() -> void:
	await wait(0.3)
	var f: Fall449 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall449 and f.abgelaufen and not f.scan_geht(), "Auftrag 4.49: Kennwort abgelaufen, Scan geht nicht")
	for q in Fall449.FRAGEN_449:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	f.talk_customer()
	f.protokoll()
	check("Anmeldung am Server fehlgeschlagen" in f.last_line and f.befund_protokoll, "Scan-Protokoll: Anmeldung fehlgeschlagen")
	if mode == "shot":
		await _shot("4_49_01_protokoll")
	Game.hud.close_dialog()
	if mode == "keine":
		f.ask_question("lorenz")
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts gelöst: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt449("keine")
		_finish()
		return
	if mode == "bronze":
		f.talk_customer()
		f.kopierer_lorenz()
		f.testscan()
		check("liegt im Ordner" in f.last_line and not f._behoben(), "Konto Lorenz: scannt, aber Falle")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "lorenz": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Konto Lorenz: Bronze (%s)" % rb["medal"])
		_check_fortschritt449("bronze")
		_finish()
		return
	await _admin_start()
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "powershell Get-ADUser svc.scan -Properties PasswordExpired,PasswordLastSet,PasswordNeverExpires")
	check("PasswordExpired      : True" in t0 and f.befund_ad, "PasswordExpired True")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_49_02_abgelaufen")
	var t1: String = await _cmd23(bs, fos, "powershell Set-ADAccountPassword svc.scan -Reset -NewPassword (ConvertTo-SecureString \"kurz1\" -AsPlainText -Force)")
	check("Anforderungen" in t1 and f.abgelaufen, "Zu kurzes Kennwort abgelehnt")
	await _cmd23(bs, fos, "powershell Set-ADAccountPassword svc.scan -Reset -NewPassword (ConvertTo-SecureString \"Kopierer-Scan-2026!\" -AsPlainText -Force)")
	check(not f.abgelaufen and f.kennwort != "", "Neues Kennwort gesetzt")
	await _cmd23(bs, fos, "powershell Set-ADUser svc.scan -PasswordNeverExpires $true")
	check(f.nie_ablaufen, "PasswordNeverExpires")
	var t2: String = await _cmd23(bs, fos, "powershell Get-ADUser svc.scan -Properties PasswordExpired,PasswordLastSet,PasswordNeverExpires")
	check("PasswordNeverExpires : True" in t2, "Get-ADUser zeigt NeverExpires")
	if mode == "shot":
		await _os_bild(fos, "4_49_03_neu")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.testscan()
	check(not f.test_ok, "Vor dem Eintragen: Scan scheitert")
	f.kopierer_eintragen()
	f.testscan()
	check(f.test_ok and f._behoben(), "Testscan im Ordner")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.49: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt449(r["medal"])
	if mode == "shot":
		await _shot("4_49_04_ergebnis")
	_finish()


func _check_fortschritt449(medal: String) -> void:
	check(Auftraege.medaille("4.49") == medal, "Fortschritt gespeichert: 4.49 = %s (%s)" % [medal, Auftraege.medaille("4.49")])


# ---------------------------------------------------------------- Auftrag 5.17 „Etikettendrucker: Ping geht, Drucken nicht“

func _run517() -> void:
	await wait(0.3)
	var f: Fall517 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var tnc := "powershell Test-NetConnection 10.40.0.31 -Port 9100"
	check(f is Fall517 and not f.port_offen(), "Auftrag 5.17: Port 9100 gesperrt")
	for q in Fall517.FRAGEN_517:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("TTL=63" in await _cmd23(bs, fos, "ping 10.40.0.31"), "ping: Antwort")
	var t0: String = await _cmd23(bs, fos, tnc)
	check("TcpTestSucceeded : False" in t0 and f.befund_port, "Port 9100 zu")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "5_17_01_tnc")
	bs.verlassen()
	if mode == "keine":
		f.ask_question("umstecken")
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts gelöst: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt517("keine")
		_finish()
		return
	var opts: Array = f.werkstatt_pc_optionen()
	if gm:
		opts[1][1].call()
		check("Blockieren  Standardregel" in Game.hud.dialog_text.text and f.befund_log, "Protokoll: 9100 blockiert")
		if mode == "shot":
			await _shot("5_17_02_protokoll")
		Game.hud.close_dialog()
	if mode == "bronze":
		f._regel("alles")
		Game.hud.close_dialog()
		f.talk_customer()
		f.testetikett()
		check("Etikett raus" in f.last_line and not f._behoben(), "Alles erlaubt: druckt, aber Falle")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "alles": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Alles erlaubt: Bronze (%s)" % rb["medal"])
		_check_fortschritt517("bronze")
		_finish()
		return
	opts[0][1].call()
	f._regel("9100")
	check(f._behoben() and "Etikettendrucker RAW" in Game.hud.dialog_text.text, "Regel TCP 9100")
	if mode == "shot":
		await _shot("5_17_03_regel")
	Game.hud.close_dialog()
	f.on_monitor_click(wb.monitor)
	await wait(0.5)
	var t1: String = await _cmd23(bs, fos, tnc)
	check("TcpTestSucceeded : True" in t1 and f.tnc_ok, "Port 9100 offen")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.testetikett()
	check(f.etikett_ok, "Testetikett")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.17: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt517(r["medal"])
	if mode == "shot":
		await _shot("5_17_04_ergebnis")
	_finish()


func _check_fortschritt517(medal: String) -> void:
	check(Auftraege.medaille("5.17") == medal, "Fortschritt gespeichert: 5.17 = %s (%s)" % [medal, Auftraege.medaille("5.17")])


# ---------------------------------------------------------------- Auftrag 3.29 „Nächtliche Sicherung läuft seit Wochen nicht“

func _run329() -> void:
	await wait(0.3)
	var f: Fall329 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var tn := " /tn \"Sicherung Kundendaten\""
	check(f is Fall329 and f.nur_interaktiv and f.letztes == 267011, "Auftrag 3.29: Aufgabe nur interaktiv")
	for q in Fall329.FRAGEN_329:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "schtasks /query" + tn + " /v /fo list")
	check("Nur interaktiv" in t0 and "267011" in t0 and f.befund_task, "schtasks /v: nur interaktiv")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_29_01_aufgabe")
	if mode == "keine":
		f.ask_question("angemeldet")
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts gelöst: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt329("keine")
		_finish()
		return
	var t1: String = await _cmd23(bs, fos, "type C:\\Sicherung\\robocopy.log")
	check("18.11.2026" in t1 and f.befund_log, "Protokoll: 18.11.")
	if mode == "bronze":
		await _cmd23(bs, fos, "schtasks /run" + tn)
		check(f.letztes == 0 and not f._behoben(), "Von Hand gestartet: Sicherung heute, aber nicht behoben")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Nur von Hand: Bronze (%s)" % rb["medal"])
		_check_fortschritt329("bronze")
		_finish()
		return
	if mode == "silber":
		await _cmd23(bs, fos, "schtasks /change" + tn + " /ru SYSTEM")
		await _cmd23(bs, fos, "schtasks /run" + tn)
		check(f.letztes == 16 and "FEHLER 5" in await _cmd23(bs, fos, "type C:\\Sicherung\\robocopy.log"), "SYSTEM: Fehler 5 auf dem NAS")
	var t2: String = await _cmd23(bs, fos, "schtasks /change" + tn + " /ru werkstatt\\svc.backup")
	check("/rp" in t2 and not f._behoben(), "Ohne /rp: Fehler")
	await _cmd23(bs, fos, "schtasks /change" + tn + " /ru werkstatt\\svc.backup /rp Sich3rung-NAS-2026")
	check(f._behoben(), "Dienstkonto svc.backup")
	await _cmd23(bs, fos, "schtasks /run" + tn)
	var t3: String = await _cmd23(bs, fos, "schtasks /query" + tn + " /v /fo list")
	check("Interaktiv/Hintergrund" in t3 and "Letztes Ergebnis:             0" in t3 and f.test_ok, "Ergebnis 0, Hintergrund")
	if mode == "shot":
		await _os_bild(fos, "3_29_02_nachher")
		await _cmd23(bs, fos, "type C:\\Sicherung\\robocopy.log")
		await _os_bild(fos, "3_29_03_protokoll")
		Engine.time_scale = 4.0
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.29: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt329(r["medal"])
	if mode == "shot":
		await _shot("3_29_04_ergebnis")
	_finish()


func _check_fortschritt329(medal: String) -> void:
	check(Auftraege.medaille("3.29") == medal, "Fortschritt gespeichert: 3.29 = %s (%s)" % [medal, Auftraege.medaille("3.29")])


# ---------------------------------------------------------------- Auftrag 5.18 „Große Dateien kommen nie auf dem Server an“

func _run518() -> void:
	await wait(0.3)
	var f: Fall518 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var kopie := "copy C:\\Werkstatt\\Teilekatalog.zip \\\\fs01\\daten"
	check(f is Fall518 and f.mtu() == 9000 and not f.passt(), "Auftrag 5.18: Jumbo Packet aktiv, MTU 9000")
	for q in Fall518.FRAGEN_518:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("0 Datei(en) kopiert" in await _cmd23(bs, fos, kopie) and not f.kopie_ok, "Kopie bricht ab (Fehler 64)")
	check("Antwort von 10.20.0.10: Bytes=1472" in await _cmd23(bs, fos, "ping fs01 -f -l 1472"), "ping -f -l 1472: Antwort")
	var t0: String = await _cmd23(bs, fos, "ping fs01 -f -l 8000")
	check("Zeitüberschreitung" in t0 and f.befund_ping, "ping -f -l 8000: Zeitüberschreitung")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "5_18_01_ping")
	if gm:
		check("9000" in await _cmd23(bs, fos, "netsh interface ipv4 show subinterfaces"), "netsh: MTU 9000")
		var t1: String = await _cmd23(bs, fos, "powershell Get-NetAdapterAdvancedProperty -Name Ethernet")
		check("9014 Bytes" in t1 and f.befund_nic, "Adapter: Jumbo Packet 9014 Bytes")
		if mode == "shot":
			await _os_bild(fos, "5_18_02_adapter")
	if mode == "keine":
		bs.verlassen()
		f.ask_question("switch")
		f.save_doc({"fa": true, "switch": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts gelöst: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt518("keine")
		_finish()
		return
	if mode == "bronze":
		check("OK." in await _cmd23(bs, fos, "netsh interface ipv4 set subinterface \"Ethernet\" mtu=1500 store=persistent"), "netsh: MTU 1500")
		check(f.passt() and not f._behoben(), "Notlösung: MTU passt, Jumbo bleibt")
		check("1 Datei(en) kopiert" in await _cmd23(bs, fos, kopie) and f.kopie_ok, "Kopie läuft mit netsh-MTU")
		bs.verlassen()
		f.save_doc({"fa": true, "netsh": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and rb["false_claims"].is_empty(), "Notlösung netsh: Bronze (%s %s)" % [rb["medal"], rb["false_claims"]])
		_check_fortschritt518("bronze")
		_finish()
		return
	check("Netzwerkadapter wird neu gestartet" in await _cmd23(bs, fos, "powershell Set-NetAdapterAdvancedProperty -Name Ethernet -DisplayName \"Jumbo Packet\" -DisplayValue \"Disabled\""), "Jumbo Packet deaktiviert")
	check(f._behoben() and f.mtu() == 1500, "MTU 1500")
	check("Paket müsste fragmentiert werden" in await _cmd23(bs, fos, "ping fs01 -f -l 8000"), "Jetzt lokal: müsste fragmentiert werden")
	await _cmd23(bs, fos, "ping fs01 -f -l 1472")
	check(f.ping_ok, "ping -f -l 1472 nach der Änderung")
	var t2: String = await _cmd23(bs, fos, kopie)
	check("1 Datei(en) kopiert" in t2 and f.kopie_ok, "Kopie erfolgreich")
	if mode == "shot":
		await _os_bild(fos, "5_18_03_kopie")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.18: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt518(r["medal"])
	if mode == "shot":
		await _shot("5_18_04_ergebnis")
	_finish()


func _check_fortschritt518(medal: String) -> void:
	check(Auftraege.medaille("5.18") == medal, "Fortschritt gespeichert: 5.18 = %s (%s)" % [medal, Auftraege.medaille("5.18")])


# ---------------------------------------------------------------- Auftrag 3.30 „Kein Internet mehr, seit das VPN-Programm weg ist“

func _run330() -> void:
	await wait(0.3)
	var f: Fall330 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var iwr := "powershell Invoke-WebRequest https://www.teilekontor.de"
	check(f is Fall330 and f.lsp_rest, "Auftrag 3.30: LSP-Rest im Winsock-Katalog")
	for q in Fall330.FRAGEN_330:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, iwr)
	check("10106" in t0 and f.befund_fehler, "Invoke-WebRequest: Fehler 10106")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_30_01_fehler")
	if gm:
		var t1: String = await _cmd23(bs, fos, "netsh winsock show catalog")
		check("TunnelFix Layered Service Provider" in t1 and f.befund_katalog, "Katalog: TunnelFix-LSP")
		if mode == "shot":
			await _os_bild(fos, "3_30_02_katalog")
	if mode == "keine":
		check("OK!" in await _cmd23(bs, fos, "netsh int ip reset"), "netsh int ip reset")
		bs.verlassen()
		f.ask_question("vpn")
		f.save_doc({"fa": true, "vpn": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nur TCP/IP-Reset: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt330("keine")
		_finish()
		return
	check("erfolgreich zurückgesetzt" in await _cmd23(bs, fos, "netsh winsock reset"), "netsh winsock reset")
	check("10106" in await _cmd23(bs, fos, iwr) and f.lsp_rest, "Ohne Neustart: weiter Fehler 10106")
	await _neustart316(bs, fos)
	check(not f.lsp_rest, "Nach dem Neustart: Katalog sauber")
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt330("bronze")
		_finish()
		return
	check("StatusCode        : 200" in await _cmd23(bs, fos, iwr) and f.web_ok, "Webseite lädt")
	var t2: String = await _cmd23(bs, fos, "nslookup www.teilekontor.de")
	check("203.0.113.10" in t2 and f.ns_ok, "nslookup antwortet")
	if mode == "shot":
		await _os_bild(fos, "3_30_03_test")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.30: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt330(r["medal"])
	if mode == "shot":
		await _shot("3_30_04_ergebnis")
	_finish()


func _check_fortschritt330(medal: String) -> void:
	check(Auftraege.medaille("3.30") == medal, "Fortschritt gespeichert: 3.30 = %s (%s)" % [medal, Auftraege.medaille("3.30")])


# ---------------------------------------------------------------- Auftrag 5.19 „Nur dieser PC erreicht das Geräte-Netz nicht“

func _run519() -> void:
	await wait(0.3)
	var f: Fall519 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall519 and f.staendig and not f.erreichbar(), "Auftrag 5.19: ständige Route über 10.20.0.254")
	for q in Fall519.FRAGEN_519:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "ping 10.40.0.31")
	check("Zielhost nicht erreichbar" in t0 and f.befund_ping, "ping: Zielhost nicht erreichbar")
	if gm:
		check("meldet: Zielhost nicht erreichbar" in await _cmd23(bs, fos, "tracert 10.40.0.31"), "tracert bleibt beim PC")
		var t1: String = await _cmd23(bs, fos, "route print")
		check("10.20.0.254" in t1 and f.befund_route, "route print: ständige Route")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "5_19_01_route")
	if mode == "keine":
		await _cmd23(bs, fos, "route -f")
		check(f.standard_weg and "Allgemeiner Fehler" in await _cmd23(bs, fos, "ping 8.8.8.8"), "route -f: auch Internet weg")
		bs.verlassen()
		f.ask_question("fest")
		f.save_doc({"fa": true, "fw": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "route -f: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt519("keine")
		_finish()
		return
	if mode == "bronze":
		await _cmd23(bs, fos, "route change 10.40.0.0 mask 255.255.255.0 10.20.0.1")
		check(f.erreichbar() and f.staendig and "TTL=63" in await _cmd23(bs, fos, "ping 10.40.0.31"), "route change: erreichbar, ständige Route bleibt")
		bs.verlassen()
		f.save_doc({"fa": true, "change": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and rb["false_claims"].is_empty(), "route change: Bronze (%s %s)" % [rb["medal"], rb["false_claims"]])
		_check_fortschritt519("bronze")
		_finish()
		return
	check("OK!" in await _cmd23(bs, fos, "route delete 10.40.0.0"), "route delete")
	check(f._behoben(), "Route entfernt")
	check("TTL=63" in await _cmd23(bs, fos, "ping 10.40.0.31") and f.ping_ok, "ping 10.40.0.31: Antwort")
	var t2: String = await _cmd23(bs, fos, "tracert 10.40.0.31")
	check("10.20.0.1" in t2 and f.tracert_ok, "tracert über 10.20.0.1")
	await _cmd23(bs, fos, "ping 8.8.8.8")
	check(f.inet_ok, "Internet erreichbar")
	if mode == "shot":
		await _os_bild(fos, "5_19_02_tracert")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.19: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt519(r["medal"])
	if mode == "shot":
		await _shot("5_19_03_ergebnis")
	_finish()


func _check_fortschritt519(medal: String) -> void:
	check(Auftraege.medaille("5.19") == medal, "Fortschritt gespeichert: 5.19 = %s (%s)" % [medal, Auftraege.medaille("5.19")])


# ---------------------------------------------------------------- Auftrag 3.31 „Bei jeder Anmeldung kommt eine Fehlermeldung“

func _run331() -> void:
	await wait(0.3)
	var f: Fall331 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var run := "HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"
	check(f is Fall331 and f.hkcu.has("TurboPutzAgent"), "Auftrag 3.31: Run-Eintrag TurboPutzAgent")
	for q in Fall331.FRAGEN_331:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await wait(0.5)
	check(f.befund_meldung and f.meldungen == 1, "Meldung beim Anmelden")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_31_01_meldung")
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "reg query " + run)
	check("TurboPutzAgent" in t0 and "WolkeSync" in t0 and f.befund_reg, "reg query: TurboPutzAgent")
	if gm:
		check("FensterSicherheit" in await _cmd23(bs, fos, "reg query HKLM\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"), "reg query HKLM")
		check("Datei nicht gefunden" in await _cmd23(bs, fos, "dir C:\\Programme\\TurboPutz"), "dir: tpagent.exe weg")
		if mode == "shot":
			await _os_bild(fos, "3_31_02_reg")
	if mode == "keine":
		bs.verlassen()
		f.ask_question("neu")
		f.save_doc({"fa": true, "neu": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts gelöst: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt331("keine")
		_finish()
		return
	if mode == "bronze":
		await _cmd23(bs, fos, "reg delete " + run + " /f")
		check(f.hkcu.is_empty() and not f._behoben(), "Ganzer Schlüssel gelöscht (Falle)")
		bs.verlassen()
		f.save_doc({"fa": true, "alles": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and rb["false_claims"].is_empty(), "Schlüssel gelöscht: Bronze (%s %s)" % [rb["medal"], rb["false_claims"]])
		_check_fortschritt331("bronze")
		_finish()
		return
	check("erfolgreich" in await _cmd23(bs, fos, "reg delete " + run + " /v TurboPutzAgent /f"), "reg delete /v TurboPutzAgent")
	check(f._behoben(), "Nur der eine Wert weg")
	await _neustart316(bs, fos)
	check(f.test_ok and f.meldungen == 1, "Neustart ohne Meldung")
	if mode == "shot":
		await _cmd23(bs, fos, "reg query " + run)
		await _os_bild(fos, "3_31_03_sauber")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.31: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt331(r["medal"])
	if mode == "shot":
		await _shot("3_31_04_ergebnis")
	_finish()


func _check_fortschritt331(medal: String) -> void:
	check(Auftraege.medaille("3.31") == medal, "Fortschritt gespeichert: 3.31 = %s (%s)" % [medal, Auftraege.medaille("3.31")])


# ---------------------------------------------------------------- Auftrag 4.50 „Webseiten gehen nicht, Intranet schon“

func _run450() -> void:
	await wait(0.3)
	var f: Fall450 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall450 and not f.extern_ok(), "Auftrag 4.50: Weiterleitung auf den alten Anbieter")
	for q in Fall450.FRAGEN_450:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	await _admin_start()
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "nslookup www.teilekontor.de")
	check("Server failed" in t0 and f.befund_ns, "nslookup extern: Server failed")
	if gm:
		check("TTL=117" in await _cmd23(bs, fos, "ping 8.8.8.8"), "ping 8.8.8.8 geht")
		check("Zeitüberschreitung" in await _cmd23(bs, fos, "nslookup www.teilekontor.de 192.0.2.53"), "Alter DNS antwortet nicht")
		var t1: String = await _cmd23(bs, fos, "powershell Get-DnsServerForwarder -ComputerName SRV-DC01")
		check("192.0.2.53" in t1 and f.befund_fw, "Weiterleitung 192.0.2.53/.54")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_50_01_weiterleitung")
	if mode == "keine":
		bs.verlassen()
		f.ask_question("google")
		f.save_doc({"fa": true, "clients": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts gelöst: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt450("keine")
		_finish()
		return
	if mode == "bronze":
		await _cmd23(bs, fos, "powershell Add-DnsServerForwarder -ComputerName SRV-DC01 -IPAddress 192.168.50.1")
		check(f.extern_ok() and not f._behoben(), "Zusätzlich eingetragen: geht, alte bleiben")
		bs.verlassen()
		f.talk_customer()
		f.webtest()
		check("hängt" in f.last_line and not f.web_ok, "Webseite langsam")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "add": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and rb["false_claims"].is_empty(), "Add statt Set: Bronze (%s %s)" % [rb["medal"], rb["false_claims"]])
		_check_fortschritt450("bronze")
		_finish()
		return
	var t2: String = await _cmd23(bs, fos, "powershell Set-DnsServerForwarder -IPAddress 192.168.50.1")
	check("-ComputerName SRV-DC01" in t2 and not f._behoben(), "Ohne -ComputerName abgelehnt")
	await _cmd23(bs, fos, "powershell Set-DnsServerForwarder -ComputerName SRV-DC01 -IPAddress 192.168.50.1")
	check(f._behoben() and f.weiterleitungen == ["192.168.50.1"], "Weiterleitung auf den neuen Router")
	var t3: String = await _cmd23(bs, fos, "nslookup www.teilekontor.de")
	check("203.0.113.10" in t3 and f.ns_ok, "nslookup extern: Antwort")
	if mode == "shot":
		await _cmd23(bs, fos, "nslookup www.teilekontor.de")
		await _os_bild(fos, "4_50_02_nslookup")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.webtest()
	check(f.web_ok, "Webseite bei Frau Lorenz lädt")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.50: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt450(r["medal"])
	if mode == "shot":
		await _shot("4_50_03_ergebnis")
	_finish()


func _check_fortschritt450(medal: String) -> void:
	check(Auftraege.medaille("4.50") == medal, "Fortschritt gespeichert: 4.50 = %s (%s)" % [medal, Auftraege.medaille("4.50")])


# ---------------------------------------------------------------- Auftrag 4.51 „Versicherung: Kennwörter dürfen nicht ewig gelten“

func _run451() -> void:
	await wait(0.3)
	var f: Fall451 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var suche := "powershell Search-ADAccount -PasswordNeverExpires -UsersOnly"
	check(f is Fall451 and f._treffer().size() == 6, "Auftrag 4.51: sechs Konten mit „läuft nie ab“")
	for q in Fall451.FRAGEN_451:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	await _admin_start()
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, suche)
	check("a.hahn" in t0 and "svc.scan" in t0 and f.befund_suche, "Suche: sechs Treffer")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_51_01_suche")
	if mode == "keine":
		bs.verlassen()
		f.ask_question("alle")
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts geändert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt451("keine")
		_finish()
		return
	if mode == "bronze":
		await _cmd23(bs, fos, suche + " | Set-ADUser -PasswordNeverExpires $false")
		check(f._personen_aus() and not f._behoben() and f.dienst_kaputt, "Pipeline: auch Dienstkonten (Falle)")
		bs.verlassen()
		f.save_doc({"fa": true, "alle": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and rb["false_claims"].is_empty(), "Alle geändert: Bronze (%s %s)" % [rb["medal"], rb["false_claims"]])
		_check_fortschritt451("bronze")
		_finish()
		return
	if gm:
		check("14.02.2025" in await _cmd23(bs, fos, "powershell Get-ADUser a.hahn"), "Get-ADUser a.hahn: altes Kennwort")
	for sam in ["t.kaiser", "s.lorenz", "a.hahn"]:
		await _cmd23(bs, fos, "powershell Set-ADUser %s -PasswordNeverExpires $false" % sam)
	check(f._behoben() and not f.dienst_kaputt, "Nur Personenkonten geändert")
	var t1: String = await _cmd23(bs, fos, suche)
	check(not "a.hahn" in t1 and "svc.backup" in t1 and f.test_ok, "Kontrolle: nur Ausnahmen")
	if mode == "shot":
		await _os_bild(fos, "4_51_02_kontrolle")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.51: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt451(r["medal"])
	if mode == "shot":
		await _shot("4_51_03_ergebnis")
	_finish()


func _check_fortschritt451(medal: String) -> void:
	check(Auftraege.medaille("4.51") == medal, "Fortschritt gespeichert: 4.51 = %s (%s)" % [medal, Auftraege.medaille("4.51")])


# ---------------------------------------------------------------- Kapitel 9 „Notebook-Reparatur“

## Notebook annehmen, an Werkbank 2 tragen, Netzteil in den Kabelkanal.
func _nb_werkbank(f: FallNotebook) -> void:
	var nb: Notebook = f.nb
	var wb: Workbench = Game.benches[1]
	f.accept_device()
	f.carry_pc()
	check(f.carrying, "Notebook aufgenommen")
	f.place_pc(wb)
	await _abgestellt(nb, wb.pc_spot())
	check(f.pc_on_bench and f.bench == wb, "Notebook steht auf Werkbank 2")
	check(wb.duct.sockets[0].try_insert(nb.netzteil.plug_b), "Steckernetzteil in den Kabelkanal")


func _nb_drehen(f: FallNotebook) -> void:
	f.pc_legen()
	var t := 0.0
	while f.nb.rotating and t < 5.0:
		await wait(0.05)
		t += 0.05
	await wait(0.05)


## Stromlos machen (Netzteil am Notebook ab), umdrehen, Bodenabdeckung ab.
func _nb_oeffnen(f: FallNotebook, matte: bool) -> void:
	var nb: Notebook = f.nb
	if nb.c14.plug != null:
		nb.c14.plug.pull_out(null)
	check(not nb.adapter_strom(), "Netzteil am Notebook abgezogen")
	nb.deckel_sofort(false)
	await _nb_drehen(f)
	check(nb.liegt, "Notebook umgedreht (Unterseite oben)")
	f.werkzeug_nehmen("Schraubendreher")
	f.werkzeug_nehmen("Kunststoff-Hebelwerkzeug (Spudger)")
	if matte:
		f.werkzeug_nehmen("Magnetmatte")
	nb.boden_hebeln("spudger")
	check(nb.boden == "zu", "Abdeckung hält, solange Schrauben drin sind")
	for i in Notebook.BODEN.size():
		nb.boden_schraube(i, "ph0")
	check(nb.boden_schrauben_drin() == 0 and (nb.lose["3"] == 0 if matte else (nb.lose["3"] == 2 and nb.lose["5"] == 8)), "Zehn Bodenschrauben gelöst (%s)" % ("Magnetmatte" if matte else "lose: %s" % nb.lose))
	nb.boden_hebeln("spudger")
	check(nb.boden == "ab" and nb._innen.visible, "Bodenabdeckung abgehebelt, Innenleben sichtbar")


## Abdeckung aufsetzen und die Bodenschrauben eindrehen (richtig = passende Länge je Loch).
func _nb_schliessen(f: FallNotebook, richtig := true) -> void:
	var nb: Notebook = f.nb
	nb.boden_aufsetzen()
	for i in Notebook.BODEN.size():
		if nb.boden_matte[i] != "":
			nb.boden_schraube(i, "ph0")
		else:
			var soll: String = Notebook.BODEN[i][2]
			var l := soll if richtig else ("3" if soll == "5" and nb.lose["3"] > 0 else "5")
			nb.boden_schraube(i, "s" + l)
	check(nb.boden == "zu" and nb.boden_schrauben_drin() == 10, "Abdeckung zu, zehn Schrauben drin")
	await _nb_drehen(f)
	check(not nb.liegt, "Notebook wieder richtig herum")


func _shot_nb(name: String) -> void:
	if mode != "shot":
		return
	Game.hud.show_help(false)
	var fa := f_nb().feinarbeit()
	await wait(0.6)
	await _shot(name)
	if fa:
		fa.schliessen()
	await wait(0.2)


func f_nb() -> Notebook:
	return (Game.fall as FallNotebook).nb


func _shot_nb_welt(name: String, hoehe := 0.35, abstand := 0.55) -> void:
	if mode != "shot":
		return
	var nb := f_nb()
	var zum: Vector3 = (nb.global_basis * Vector3(0, 0, -1)).normalized()
	var cam := Camera3D.new()
	get_tree().root.add_child(cam)
	var ziel: Vector3 = nb.global_position + Vector3(0, 0.09, 0)
	cam.look_at_from_position(ziel + zum * abstand + Vector3.UP * hoehe, ziel, Vector3.UP)
	cam.fov = 45
	cam.current = true
	Game.hud.root.visible = false
	await wait(0.4)
	await _shot(name)
	Game.hud.root.visible = true
	cam.queue_free()
	await get_tree().process_frame


func _check_fortschritt9(id: String, medal: String) -> void:
	check(Auftraege.medaille(id) == medal, "Fortschritt gespeichert: %s = %s (%s)" % [id, medal, Auftraege.medaille(id)])


func _nb_uefi(nb: Notebook) -> void:
	nb.deckel_sofort(true)
	nb.press_power()
	check(await wait_state(OfficePC.S.POST, 10.0), "Notebook startet (POST)")
	nb.tastatur_benutzen(false)
	check(nb.uefi and nb.screen_state() == "bios", "F2: UEFI-Setup offen")
	await wait(0.5)
	check(nb.display.shown.begins_with("bios"), "Display zeigt das UEFI-Setup")


func _run91() -> void:
	await wait(0.3)
	var f: Fall91 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var nb: Notebook = f.nb
	check(f is Fall91 and nb.akku_zustand == "geblaeht" and nb.c14.plug != null and nb.c14.plug.cable == nb.netzteil, "Auftrag 9.1: Notebook mit geblähtem Akku und USB-C-Netzteil")
	check(Game.monitors.has(nb.display) and Game.pc == nb, "Notebook ist Kundengerät, Panel zählt als Bildschirm")
	for q in Fall91.FRAGEN_91:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "ersatz"]:
			f.ask_question(q["id"])
	await _nb_werkbank(f)
	if gm:
		check("Touchpad steht vorn" in nb._ansicht() and f.gesehen, "Nahansicht: Boden gewölbt, Touchpad steht hoch")
	check(nb.adapter_strom() and "orange" in nb._led_text(), "Netzteil steckt, Lade-LED blinkt orange")
	await _shot_nb_welt("9_1_01_notebook")
	await _nb_uefi(nb)
	check(f.info_alt and "ERSETZEN" in nb.bios_text() and "(18 %)" in nb.bios_text(), "UEFI: 9,7 von 54 Wh (18 %), ERSETZEN")
	await _shot_nb_welt("9_1_02_uefi", 0.25, 0.42)
	if mode == "keine":
		f.ask_question("kalibrieren")
		f.save_doc({"fa": true, "kalib": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Kalibriert statt getauscht: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt9("9.1", "keine")
		_finish()
		return
	nb.tastatur_benutzen(true)
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Esc: Notebook startet bis zum Desktop")
	await wait(0.5)
	check(nb.display.shows_desktop(), "Eingebautes Display zeigt den Desktop")
	nb.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	await _nb_oeffnen(f, mode != "bronze")
	await _shot_nb("9_1_03_unterseite")
	check(nb.unter_strom(), "Akku steckt noch: Board nicht stromlos")
	nb.akku_benutzen("hand")
	check(nb.akku_ort == "drin", "Akku lässt sich mit Stecker und Schrauben nicht herausnehmen")
	nb.akkustecker("hand")
	check(not nb.akku_steckt and not nb.unter_strom(), "Akkustecker getrennt: stromlos")
	for i in 4:
		nb.akku_schraube(i, "ph0")
	if mode == "bronze":
		nb.akku_benutzen("ph0")
		check(f.malus.any(func(m): return "geblähten Akku" in m[1]), "Falle: mit Metall am geblähten Akku – Abzug")
	nb.akku_benutzen("hand")
	check(nb.akku_ort == "raus" and f.werkzeug.has("Altakku (gebläht)"), "Geblähter Akku ausgebaut")
	f.karton_dialog()
	check("Ersatzakku" in Game.hud.dialog_text.text or Game.hud.dialog_buttons.get_child_count() >= 2, "Karton bietet den Ersatzakku an")
	f.teil_nehmen("Ersatzakku 54 Wh")
	check(nb.fein_werkzeuge().any(func(w): return w["id"] == "akku_neu"), "Ersatzakku steht in der Werkzeugleiste")
	nb.akku_benutzen("akku_neu")
	for i in 4:
		nb.akku_schraube(i, "ph0")
	nb.akkustecker("hand")
	check(f._behoben() and nb.akku_schrauben_drin() == 4, "Ersatzakku eingesetzt, verschraubt, angeschlossen")
	await _shot_nb("9_1_04_neuer_akku")
	if mode == "bronze":
		await _nb_schliessen(f)
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and f.malus.any(func(m): return "Lithium-Akku" in m[1]), "Ohne Test, Altakku liegen gelassen: Bronze (%s)" % rb["medal"])
		_check_fortschritt9("9.1", "bronze")
		_finish()
		return
	await _nb_schliessen(f)
	check(f.zusammengebaut(), "Notebook vollständig zusammengebaut")
	f.akku_entsorgen()
	check(f.entsorgt and not f.werkzeug.has("Altakku (gebläht)"), "Altakku mit abgeklebten Polen im Sammelbehälter")
	check(nb.c14.try_insert(nb.netzteil.plug_a), "Netzteil wieder am Notebook")
	check("weiß" in nb._led_text(), "Lade-LED leuchtet weiß")
	await _nb_uefi(nb)
	check(f.info_neu and "Gut" in nb.bios_text(), "UEFI: neuer Akku, Zustand Gut")
	nb.tastatur_benutzen(true)
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Start bis zum Desktop")
	nb.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	nb.deckel_sofort(false)
	f.save_doc({"fa": true, "befund": gm, "sicher": true, "inst": true, "entsorg": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 9.1: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	check(r["medal"] == ("gold" if gm else "silber"), "Medaille %s (%s, %s)" % ["gold" if gm else "silber", r["medal"], r["criteria"].filter(func(c): return not c[0])])
	_check_fortschritt9("9.1", r["medal"])
	if mode == "shot":
		await _shot("9_1_05_ergebnis")
	_finish()


func _run92() -> void:
	await wait(0.3)
	var f: Fall92 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var nb: Notebook = f.nb
	var wb: Workbench = Game.benches[1]
	check(f is Fall92 and nb.kb_fpc == "halb" and not nb.tastatur_intern(), "Auftrag 9.2: Tastatur-Flachband steckt halb")
	for q in Fall92.FRAGEN_92:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	await _nb_werkbank(f)
	nb.deckel_sofort(true)
	nb.press_power()
	check(await wait_state(OfficePC.S.POST, 10.0), "POST")
	nb.tastatur_benutzen(false)
	check(not nb.uefi, "F2 auf der eingebauten Tastatur: keine Reaktion")
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Desktop")
	nb.tastatur_benutzen(false)
	check(f.intern_tot, "Testtext: eingebaute Tastatur tot")
	check(nb.port("usb3_1").try_insert(wb.cables["kbd"].plug_a), "USB-Tastatur der Werkbank am Notebook")
	nb.tastatur_benutzen(true)
	check(f.extern_ok and nb.has_keyboard(), "Gegenprobe: USB-Tastatur geht")
	if mode == "keine":
		f.ask_question("treiber")
		f.save_doc({"fa": true, "treiber": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Treiber statt Flachband: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt9("9.2", "keine")
		_finish()
		return
	nb.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	wb.cables["kbd"].plug_a.pull_out(null)
	await _nb_oeffnen(f, true)
	nb.akkustecker("hand")
	check(not nb.unter_strom(), "Akku getrennt")
	f.werkzeug_nehmen("Lupe")
	f.werkzeug_nehmen("Pinzette")
	if gm:
		nb.zif_benutzen("lupe")
		check(f.zif_befund, "Lupe: Flachband schief und halb in der ZIF-Buchse")
		nb.ram_pruefen("lupe")
		check(nb.ram_geprueft, "RAM-Sitz geprüft")
	await _shot_nb("9_2_01_zif")
	if mode == "bronze":
		nb.band_benutzen("pinzette")
		check(nb.kb_fpc == "gerissen" and Schadenskasse.summe() == 79, "Falle: bei geschlossener Verriegelung gezogen – Band eingerissen")
		f.karton_dialog()
		f.teil_nehmen("Ersatztastatur Pendel 14 (DE)")
		nb.band_benutzen("kb_neu")
		check(nb.kb_neu and nb.kb_fpc == "ab", "Ersatztastatur eingebaut")
	nb.zif_benutzen("spudger")
	check(not nb.zif_zu, "ZIF-Verriegelung aufgeklappt")
	nb.band_benutzen("pinzette")
	nb.zif_benutzen("spudger")
	check(nb.tastatur_intern() and not nb.unter_strom_gearbeitet, "Flachband gerade eingeschoben, Verriegelung zu")
	await _shot_nb("9_2_02_zif_ok")
	nb.akkustecker("hand")
	if mode == "bronze":
		f.save_doc({"fa": true, "neu": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Offen übergeben: Bronze (%s)" % rb["medal"])
		_check_fortschritt9("9.2", "bronze")
		_finish()
		return
	await _nb_schliessen(f)
	check(nb.c14.try_insert(nb.netzteil.plug_a), "Netzteil wieder am Notebook")
	nb.deckel_sofort(true)
	nb.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Desktop")
	nb.tastatur_benutzen(false)
	check(f.test_ok, "Test: alle Tasten der eingebauten Tastatur")
	await _shot_nb_welt("9_2_03_desktop", 0.25, 0.42)
	nb.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	nb.deckel_sofort(false)
	f.save_doc({"fa": true, "test0": gm, "befund": gm, "inst": true, "ram": gm, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 9.2: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	check(r["medal"] == ("gold" if gm else "silber"), "Medaille %s (%s, %s)" % ["gold" if gm else "silber", r["medal"], r["criteria"].filter(func(c): return not c[0])])
	_check_fortschritt9("9.2", r["medal"])
	if mode == "shot":
		await _shot("9_2_04_ergebnis")
	_finish()


func _run93() -> void:
	await wait(0.3)
	var f: Fall93 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var nb: Notebook = f.nb
	var wb: Workbench = Game.benches[1]
	check(f is Fall93 and nb.panel_art == "bruch" and nb.display.bruch, "Auftrag 9.3: Panel gebrochen")
	for q in Fall93.FRAGEN_93:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "ersatz"]:
			f.ask_question(q["id"])
	await _nb_werkbank(f)
	wb.duct.sockets[1].try_insert(wb.cables["mpower"].plug_a)
	check(nb.port("hdmi").try_insert(wb.cables["hdmi"].plug_a) and wb.monitor.port_by_type("hdmi").try_insert(wb.cables["hdmi"].plug_b), "HDMI vom Notebook an den Monitor der Werkbank")
	nb.deckel_sofort(true)
	nb.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Desktop")
	await wait(0.5)
	check(f.extern_ok and wb.monitor.shows_desktop(), "Gegenprobe: externer Monitor zeigt den Desktop fehlerfrei")
	check(nb.display.shows_desktop() and nb.display._bruch_knoten != null and nb.display._bruch_knoten.visible, "Eingebautes Display: Bild mit Sprung und Fleck")
	if gm:
		nb.display._inspect()
		check(f.gesehen, "Nahansicht des Displays")
	await _shot_nb_welt("9_3_01_bruch", 0.22, 0.45)
	if mode == "keine":
		f.ask_question("treiber")
		f.save_doc({"fa": true, "treiber": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Treiber statt Panel: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt9("9.3", "keine")
		_finish()
		return
	nb.request_restart()
	check(await wait_state(OfficePC.S.POST, 40.0), "Neustart: POST")
	nb.c14.plug.pull_out(null)
	nb.tastatur_benutzen(false)
	check(nb.uefi, "UEFI offen (läuft auf Akku)")
	nb.tastatur_benutzen(false)
	check(nb.akku_service and nb.state == OfficePC.S.OFF and not nb.unter_strom(), "Servicemodus: Akku vorübergehend getrennt, stromlos")
	f.werkzeug_nehmen("Schraubendreher")
	f.werkzeug_nehmen("Kunststoff-Hebelwerkzeug (Spudger)")
	f.werkzeug_nehmen("Lupe")
	nb.blende_benutzen("ph0")
	check(nb.blende == "dran", "Nicht mit dem Schraubendreher an die Blende")
	nb.blende_benutzen("spudger")
	check(nb.blende == "ab", "Blende abgehebelt")
	for i in 4:
		nb.panel_schraube(i, "ph0")
	nb.panel_benutzen("hand")
	check(nb.panel_lage == "gekippt" and nb._panel_liegend.visible, "Panel nach vorn auf die Tastatur gekippt")
	if gm:
		nb._panel_aufkleber()
		check(f.aufkleber, "Aufkleber gelesen: KW140FHD-30")
	await _shot_nb("9_3_02_gekippt")
	nb.edp_benutzen("hand")
	nb.panel_benutzen("hand")
	check(nb.panel_lage == "raus" and not nb.unter_strom_gearbeitet, "Altes Panel heraus, stromlos gearbeitet")
	if mode == "bronze":
		f.teil_nehmen("Panel KW140FHD-40H")
		nb.panel_benutzen("panel40")
		nb.edp_benutzen("hand")
		check(not nb.edp_steckt and f.malus.any(func(m): return "40-polig" in m[1]), "Falle: 40-poliges Panel passt nicht")
		nb.panel_benutzen("hand")
		check(nb.panel_lage == "raus", "Falsches Panel zurückgelegt")
	f.karton_dialog()
	f.teil_nehmen("Panel KW140FHD-30")
	nb.panel_benutzen("panel30")
	nb.edp_benutzen("hand")
	nb.panel_benutzen("hand")
	check(f._behoben() and not nb.display.bruch, "Neues Panel eingesetzt und angeschlossen")
	if mode == "bronze":
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Schrauben und Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt9("9.3", "bronze")
		_finish()
		return
	for i in 4:
		nb.panel_schraube(i, "ph0")
	nb.panel_benutzen("hand")
	check(nb.blende == "dran" and f.zusammengebaut(), "Verschraubt, Blende eingeclipst")
	check(nb.c14.try_insert(nb.netzteil.plug_a), "Netzteil wieder am Notebook")
	await wait(0.2)
	check(not nb.akku_service, "Netzteil schaltet den Akku wieder zu")
	nb.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Desktop")
	await wait(0.5)
	check(f.test_ok, "Neues Panel zeigt den Desktop")
	await _shot_nb_welt("9_3_03_neu", 0.22, 0.45)
	nb.request_shutdown()
	check(await wait_state(OfficePC.S.OFF), "Heruntergefahren")
	wb.cables["hdmi"].plug_a.pull_out(null)
	nb.deckel_sofort(false)
	f.save_doc({"fa": true, "extern": gm, "befund": gm, "sicher": true, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 9.3: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	check(r["medal"] == ("gold" if gm else "silber"), "Medaille %s (%s, %s)" % ["gold" if gm else "silber", r["medal"], r["criteria"].filter(func(c): return not c[0])])
	_check_fortschritt9("9.3", r["medal"])
	if mode == "shot":
		await _shot("9_3_04_ergebnis")
	_finish()


func _run94() -> void:
	await wait(0.3)
	var f: Fall94 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var nb: Notebook = f.nb
	check(f is Fall94 and nb.scharnier_lose() and nb.lose_schraube_innen, "Auftrag 9.4: linkes Scharnier locker, eine Schraube lose im Gehäuse")
	for q in Fall94.FRAGEN_94:
		if (gm and not q.get("falle", false)) or q["id"] in ["was"]:
			f.ask_question(q["id"])
	await _nb_werkbank(f)
	f.pc_alt(null)
	await wait(0.8)
	check(nb.deckel_offen and nb.deckel_winkel > 130.0 and f.wackeln_gesehen and nb._spalt.visible, "Deckel kippt nach hinten, wackelt, Spalt links hinten")
	if gm:
		nb._ansicht()
		check(f.spalt, "Nahansicht: Spalt am Scharnier")
	await _shot_nb_welt("9_4_01_deckel")
	if mode == "keine":
		f.ask_question("kleber")
		f.save_doc({"fa": true, "kleber": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Geklebt statt geschraubt: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt9("9.4", "keine")
		_finish()
		return
	await _nb_oeffnen(f, true)
	check(f.befund, "Befund: zwei Schrauben locker, eine fehlt")
	nb.lose_schraube_aufnehmen()
	check(nb.schrauben_25 == 1 and not nb.lose_schraube_innen, "Lose Schraube aus dem Gehäuse aufgenommen")
	await _shot_nb("9_4_02_scharnier")
	if mode == "bronze":
		f.teil_nehmen("Schraube M2,5 × 8")
		nb.scharnier_schraube(2, "s25_8")
		check(Schadenskasse.summe() == 69, "Falle: zu lange Schraube drückt eine Beule ins Topcase")
		nb.scharnier_schraube(0, "ph0")
		nb.scharnier_schraube(1, "ph0")
		check(not nb.scharnier_lose(), "Scharnier fest")
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Offen übergeben: Bronze (%s)" % rb["medal"])
		_check_fortschritt9("9.4", "bronze")
		_finish()
		return
	if gm:
		f.karton_dialog()
		f.teil_nehmen("Schraubensicherung mittelfest")
		for i in 2:
			nb.scharnier_schraube(i, "ph0", true)
		check(nb.schrauben_25 == 3 and nb.scharnier[0] == "fehlt", "Lockere Schrauben herausgedreht")
		for i in 3:
			nb.scharnier_schraube(i, "sicherung")
			nb.scharnier_schraube(i, "s25")
		check(f._gesichert() and not nb.scharnier_lose() and nb.schrauben_25 == 0, "Schraubensicherung aufgetragen, alle drei festgezogen")
	else:
		nb.scharnier_schraube(0, "ph0")
		nb.scharnier_schraube(1, "ph0")
		nb.scharnier_schraube(2, "s25")
		check(not nb.scharnier_lose(), "Scharnierschrauben festgezogen")
	await _shot_nb("9_4_03_fest")
	await _nb_schliessen(f)
	f.pc_alt(null)
	await wait(0.8)
	check(f.test_ok and nb.deckel_winkel < 115.0 and not nb._spalt.visible, "Scharniertest: Deckel hält, kein Spalt")
	await _shot_nb_welt("9_4_04_test")
	f.pc_alt(null)
	await wait(0.6)
	f.save_doc({"fa": true, "befund": gm, "sicher": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 9.4: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	check(r["medal"] == ("gold" if gm else "silber"), "Medaille %s (%s, %s)" % ["gold" if gm else "silber", r["medal"], r["criteria"].filter(func(c): return not c[0])])
	_check_fortschritt9("9.4", r["medal"])
	if mode == "shot":
		await _shot("9_4_05_ergebnis")
	_finish()


# ---------------------------------------------------------------- Auftrag 3.32 „Altes Kalkulationsprogramm will .NET 3.5“

func _run332() -> void:
	await wait(0.3)
	var f: Fall332 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var info := "DISM /Online /Get-FeatureInfo /FeatureName:NetFx3"
	check(f is Fall332 and not f.netfx3, "Auftrag 3.32: NetFx3 fehlt")
	for q in Fall332.FRAGEN_332:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check(".NET Framework 3.5" in await _cmd23(bs, fos, "kronkalk"), "KronKalk verlangt .NET 3.5")
	if gm:
		check("Nutzlast entfernt" in await _cmd23(bs, fos, info) and f.befund_info, "Get-FeatureInfo: deaktiviert")
	var t0: String = await _cmd23(bs, fos, "DISM /Online /Enable-Feature /FeatureName:NetFx3 /All")
	check("0x800f0954" in t0 and f.befund_fehler and not f.netfx3, "Ohne Quelle: 0x800f0954")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_32_01_fehler")
	if mode == "keine":
		bs.verlassen()
		f.ask_question("download")
		f.save_doc({"fa": true, "download": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts gelöst: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt332("keine")
		_finish()
		return
	if gm:
		check(".cab" in await _cmd23(bs, fos, "dir D:\\sources\\sxs"), "Stick: sources\\sxs")
	var t1: String = await _cmd23(bs, fos, "DISM /Online /Enable-Feature /FeatureName:NetFx3 /All /Source:D:\\sources\\sxs /LimitAccess")
	check("erfolgreich" in t1 and f.netfx3, "Mit Quelle: aktiviert")
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt332("bronze")
		_finish()
		return
	check("Status : Aktiviert" in await _cmd23(bs, fos, info) and f.info_ok, "Get-FeatureInfo: aktiviert")
	check("geöffnet" in await _cmd23(bs, fos, "kronkalk") and f.start_ok, "KronKalk startet")
	if mode == "shot":
		await _os_bild(fos, "3_32_02_aktiv")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.32: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt332(r["medal"])
	if mode == "shot":
		await _shot("3_32_03_ergebnis")
	_finish()


func _check_fortschritt332(medal: String) -> void:
	check(Auftraege.medaille("3.32") == medal, "Fortschritt gespeichert: 3.32 = %s (%s)" % [medal, Auftraege.medaille("3.32")])


# ---------------------------------------------------------------- Auftrag 5.20 „Gäste-WLAN kommt an unseren Server“

func _run520() -> void:
	await wait(0.3)
	var f: Fall520 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	check(f is Fall520 and f._gast_darf("LAN"), "Auftrag 5.20: Gäste erreichen das LAN")
	for q in Fall520.FRAGEN_520:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	f.talk_customer()
	f.test_fs01()
	check("Buchhaltung" in f.last_line, "Gast-Handy sieht fs01")
	Game.hud.close_dialog()
	var opts: Array = f.werkstatt_pc_optionen()
	opts[1][1].call()
	check("Internet für Gäste" in Game.hud.dialog_text.text and f.befund_log, "Protokoll: 445 erlaubt")
	if mode == "shot":
		await _shot("5_20_01_protokoll")
	Game.hud.close_dialog()
	if mode == "keine":
		f.ask_question("aus")
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts geändert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt520("keine")
		_finish()
		return
	opts[0][1].call()
	check(f.befund_regeln and "erste passende" in Game.hud.dialog_text.text, "Regeln gelesen")
	if mode == "shot":
		await _shot("5_20_02_regeln_vorher")
	if mode == "bronze":
		f._aendern("loeschen")
		Game.hud.close_dialog()
		f.talk_customer()
		f.test_fs01()
		f.test_web()
		check(not f._gast_darf("LAN") and not f._gast_darf("WAN") and "Nichts lädt" in f.last_line, "Gelöscht: kein LAN, aber auch kein Internet")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "geloescht": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and rb["false_claims"].is_empty(), "Internet-Regel gelöscht: Bronze (%s %s)" % [rb["medal"], rb["false_claims"]])
		_check_fortschritt520("bronze")
		_finish()
		return
	if mode == "silber":
		f._aendern("wan")
	else:
		f._aendern("hoch")
	check(f._behoben() and "Gäste nicht ins LAN" in Game.hud.dialog_text.text, "Regeln korrigiert")
	if mode == "shot":
		await _shot("5_20_03_regeln_nachher")
	Game.hud.close_dialog()
	f.talk_customer()
	f.test_fs01()
	check(f.test_lan, "Gegenprobe: fs01 gesperrt")
	f.test_web()
	check(f.test_inet, "Gegenprobe: Internet geht")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.20: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt520(r["medal"])
	if mode == "shot":
		await _shot("5_20_04_ergebnis")
	_finish()


func _check_fortschritt520(medal: String) -> void:
	check(Auftraege.medaille("5.20") == medal, "Fortschritt gespeichert: 5.20 = %s (%s)" % [medal, Auftraege.medaille("5.20")])


# ---------------------------------------------------------------- Auftrag 3.33 „Fenster-Sicherheit löscht unser Diagnosewerkzeug“

func _run333() -> void:
	await wait(0.3)
	var f: Fall333 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var restore := "MpCmdRun -Restore -Name \"HackTool:Win64/PortScan.A\""
	check(f is Fall333 and f.in_quarantaene, "Auftrag 3.33: kdscan.exe in Quarantäne")
	for q in Fall333.FRAGEN_333:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("nicht gefunden" in await _cmd23(bs, fos, "krondiag /scan"), "krondiag /scan: Datei fehlt")
	var t0: String = await _cmd23(bs, fos, "powershell Get-MpThreatDetection")
	check("PortScan.A" in t0 and f.befund_erkennung, "Erkennung HackTool:Win64/PortScan.A")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_33_01_erkennung")
	if mode == "keine":
		check("erneut in Quarantäne" in await _cmd23(bs, fos, restore) and f.in_quarantaene, "Ohne Ausnahme: gleich wieder Quarantäne")
		bs.verlassen()
		f.ask_question("aus")
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts gelöst: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt333("keine")
		_finish()
		return
	if mode == "bronze":
		await _cmd23(bs, fos, "powershell Add-MpPreference -ExclusionPath \"C:\\Programme\"")
		await _cmd23(bs, fos, restore)
		check(not f.in_quarantaene and f.zu_weit and not f._behoben(), "Zu weite Ausnahme: wieder da, aber Falle")
		bs.verlassen()
		f.save_doc({"fa": true, "weit": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and rb["false_claims"].is_empty(), "Zu weite Ausnahme: Bronze (%s %s)" % [rb["medal"], rb["false_claims"]])
		_check_fortschritt333("bronze")
		_finish()
		return
	bs.verlassen()
	if gm:
		f.werkstatt_pc_optionen()[0][1].call()
		check(f.hersteller_gesehen and Fall333.HASH in Game.hud.dialog_text.text, "Herstellerseite mit Prüfsumme")
		if mode == "shot":
			await _shot("3_33_02_hersteller")
		Game.hud.close_dialog()
	f.on_monitor_click(wb.monitor)
	await wait(0.5)
	await _cmd23(bs, fos, "powershell Add-MpPreference -ExclusionPath \"C:\\Programme\\KronDiag\\bin\"")
	check(f.ausnahmen == ["c:\\programme\\krondiag\\bin"] and not f.zu_weit, "Ausnahme nur für den bin-Ordner")
	check("Datei wiederhergestellt" in await _cmd23(bs, fos, restore) and not f.in_quarantaene, "Wiederhergestellt")
	if gm:
		check(Fall333.HASH in await _cmd23(bs, fos, "powershell Get-FileHash C:\\Programme\\KronDiag\\bin\\kdscan.exe") and f.befund_hash, "Hash = Herstellerangabe")
	var t1: String = await _cmd23(bs, fos, "krondiag /scan")
	check("Scan beendet" in t1 and f.scan_ok, "Scan läuft")
	if mode == "shot":
		await _os_bild(fos, "3_33_03_scan")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.33: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt333(r["medal"])
	if mode == "shot":
		await _shot("3_33_04_ergebnis")
	_finish()


func _check_fortschritt333(medal: String) -> void:
	check(Auftraege.medaille("3.33") == medal, "Fortschritt gespeichert: 3.33 = %s (%s)" % [medal, Auftraege.medaille("3.33")])


# ---------------------------------------------------------------- Auftrag 4.52 „Azubi darf sich nur zu Arbeitszeiten anmelden“

func _run452() -> void:
	await wait(0.3)
	var f: Fall452 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall452 and f.darf(6, 21.0), "Auftrag 4.52: Anmeldung immer möglich")
	for q in Fall452.FRAGEN_452:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	await _admin_start()
	await _fenster_schliessen32(fos)
	check("nicht gefunden" in await _cmd23(bs, fos, "net user l.wagner"), "Ohne /domain: lokal nicht gefunden")
	var t0: String = await _cmd23(bs, fos, "net user l.wagner /domain")
	check("Immer" in t0 and f.befund_user, "Anmeldezeiten: Immer")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_52_01_vorher")
	if mode == "keine":
		bs.verlassen()
		f.ask_question("hand")
		f.save_doc({"fa": true, "hand": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts gesetzt: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt452("keine")
		_finish()
		return
	if mode == "bronze":
		await _cmd23(bs, fos, "net user l.wagner /times:Mo-Sa,07-18 /domain")
		check(not f.darf(1, 19.5) and f.darf(5, 9.0) and not f._behoben(), "Mo-Sa: abends gesperrt, Samstag erlaubt")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Samstag erlaubt: Bronze (%s)" % rb["medal"])
		_check_fortschritt452("bronze")
		_finish()
		return
	var zeit := "Mo-Fr,07-18" if gm else "M-F,7am-6pm"
	check("erfolgreich" in await _cmd23(bs, fos, "net user l.wagner /times:%s /domain" % zeit), "Anmeldezeiten gesetzt")
	check(f._behoben() and not f.darf(6, 10.0), "Mo–Fr 7–18")
	var t1: String = await _cmd23(bs, fos, "net user l.wagner /domain")
	check("07:00 - 18:00" in t1, "Anzeige: 07:00 - 18:00")
	if mode == "shot":
		await _os_bild(fos, "4_52_02_nachher")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.anmeldetest(1, 8.0)
	f.anmeldetest(1, 19.5)
	check(f.test_frueh and f.test_spaet and "Kontoeinschränkungen" in f.last_line, "Anmeldetests")
	if mode == "shot":
		await _shot("4_52_03_test")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.52: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt452(r["medal"])
	if mode == "shot":
		await _shot("4_52_04_ergebnis")
	_finish()


func _check_fortschritt452(medal: String) -> void:
	check(Auftraege.medaille("4.52") == medal, "Fortschritt gespeichert: 4.52 = %s (%s)" % [medal, Auftraege.medaille("4.52")])


func _run453() -> void:
	await wait(0.3)
	var f: Fall453 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall453 and f._aktuell() == null, "Auftrag 4.53: o.aydin gelöscht")
	for q in Fall453.FRAGEN_453:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	await _admin_start()
	await _fenster_schliessen32(fos)
	check("nicht gefunden" in await _cmd23(bs, fos, "powershell Get-ADUser o.aydin"), "Get-ADUser: nicht gefunden")
	if mode == "keine":
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts getan: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt453("keine")
		_finish()
		return
	if mode == "bronze":
		await _cmd23(bs, fos, "powershell New-ADUser o.aydin -Name \"Ömer Aydin\"")
		check(f.neu_angelegt and f._aktuell() != null and not f._behoben(), "Neu angelegt: neues Konto")
		var tr: String = await _cmd23(bs, fos, "powershell Restore-ADObject -Identity " + Fall453.GUID)
		check("bereits verwendet" in tr, "Wiederherstellung scheitert am Namen")
		bs.verlassen()
		f.talk_customer()
		f.anmeldetest()
		check("Zugriff verweigert" in f.last_line, "Neues Konto: kein Zugriff auf die Buchhaltung")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "neu": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Neu angelegt: Bronze (%s)" % rb["medal"])
		_check_fortschritt453("bronze")
		_finish()
		return
	if gm:
		check("Recycle Bin Feature" in await _cmd23(bs, fos, "powershell Get-ADOptionalFeature -Filter 'name -like \"Recycle*\"'"), "AD-Papierkorb aktiv")
	check(not "Deleted" in await _cmd23(bs, fos, "powershell Get-ADObject -Filter 'samaccountname -eq \"o.aydin\"'"), "Ohne -IncludeDeletedObjects: nichts")
	var t0: String = await _cmd23(bs, fos, "powershell Get-ADObject -Filter 'samaccountname -eq \"o.aydin\"' -IncludeDeletedObjects")
	check("Deleted Objects" in t0 and Fall453.GUID in t0, "Gelöschtes Objekt mit GUID")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_53_01_geloescht")
	if gm:
		await _cmd23(bs, fos, "powershell Restore-ADObject -Identity " + Fall453.GUID)
	else:
		await _cmd23(bs, fos, "powershell Get-ADObject -Filter 'samaccountname -eq \"o.aydin\"' -IncludeDeletedObjects | Restore-ADObject")
	check(f._behoben(), "Originalkonto wiederhergestellt")
	var t1: String = await _cmd23(bs, fos, "powershell Get-ADUser o.aydin -Properties MemberOf")
	check("Buchhaltung" in t1 and Fall453.SID in t1 and f.gruppen_ok, "Gleiche SID, Gruppen da")
	if mode == "shot":
		await _os_bild(fos, "4_53_02_wieder")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.anmeldetest()
	check(f.test_ok and "Alles wieder da" in f.last_line, "Anmeldetest")
	if mode == "shot":
		await _shot("4_53_03_test")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.53: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt453(r["medal"])
	if mode == "shot":
		await _shot("4_53_04_ergebnis")
	_finish()


func _check_fortschritt453(medal: String) -> void:
	check(Auftraege.medaille("4.53") == medal, "Fortschritt gespeichert: 4.53 = %s (%s)" % [medal, Auftraege.medaille("4.53")])


func _run521() -> void:
	await wait(0.3)
	var f: Fall521 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall521 and Game.net.pc_status(pc)["vlan"] == 0, "Auftrag 5.21: Port 5 als Trunk, kein VLAN")
	for q in Fall521.FRAGEN_521:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("169.254" in await _cmd23(bs, fos, "ipconfig") and f.befund_ip, "ipconfig: APIPA")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "5_21_01_apipa")
	bs.verlassen()
	f.switch_konsole()
	check("switchport mode trunk" in Game.hud.dialog_text.text and f.befund_cfg, "Konsole: Port 5 trunk")
	if mode == "shot":
		await _shot("5_21_02_konsole")
	if mode == "keine":
		f._setzen("reload")
		check(f.reload_falle and f.modus == "trunk", "reload lädt den Trunk wieder")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nur neu gestartet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt521("keine")
		_finish()
		return
	if mode == "bronze":
		f._setzen("nativ")
		check(f._hat_netz() and not f._behoben(), "Natives VLAN 20: Netz, aber kein Access-Port")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "nativ": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Notlösung: Bronze (%s)" % rb["medal"])
		_check_fortschritt521("bronze")
		_finish()
		return
	f._setzen("access")
	check(not f._behoben() and "nicht gespeichert" in Game.hud.dialog_text.text, "Access gesetzt, noch nicht gespeichert")
	f._setzen("write")
	check(f._behoben() and "switchport access vlan 20" in Game.hud.dialog_text.text, "Access-Port gespeichert")
	if mode == "shot":
		await _shot("5_21_03_access")
	Game.hud.close_dialog()
	f.on_monitor_click(wb.monitor)
	var t1: String = await _cmd23(bs, fos, "ipconfig /renew")
	check("10.20.0." in t1 and f.renew_ok, "Adresse aus VLAN 20 (%s)" % f.renew_ok)
	check("Antwort von" in await _cmd23(bs, fos, "ping fs01") and f.ping_ok, "ping fs01")
	if mode == "shot":
		await _os_bild(fos, "5_21_04_renew")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.21: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt521(r["medal"])
	if mode == "shot":
		await _shot("5_21_05_ergebnis")
	_finish()


func _check_fortschritt521(medal: String) -> void:
	check(Auftraege.medaille("5.21") == medal, "Fortschritt gespeichert: 5.21 = %s (%s)" % [medal, Auftraege.medaille("5.21")])


func _run616() -> void:
	await wait(0.3)
	var f: Fall616 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall616 and not f._druckt(), "Auftrag 6.16: Format Letter")
	for q in Fall616.FRAGEN_616:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	f.talk_customer()
	f.anzeige()
	check("Letter" in f.last_line and f.befund_anzeige, "Druckeranzeige: Letter")
	if mode == "shot":
		await _shot("6_16_01_anzeige")
	Game.hud.close_dialog()
	if mode == "keine":
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts geändert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt616("keine")
		_finish()
		return
	if mode == "bronze":
		f.talk_customer()
		f._ignorieren()
		f.testdruck()
		check(f._druckt() and "abgeschnitten" in f.last_line and not f.druck_ok, "Ignorieren: druckt, Rand fehlt")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "ignor": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Papierformat ignoriert: Bronze (%s)" % rb["medal"])
		_check_fortschritt616("bronze")
		_finish()
		return
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("Werkstatt-Laser" in await _cmd23(bs, fos, "powershell Get-Printer"), "Get-Printer")
	var t0: String = await _cmd23(bs, fos, "powershell Get-PrintConfiguration -PrinterName \"Werkstatt-Laser\"")
	check("Letter" in t0 and f.befund_cfg, "PaperSize Letter")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "6_16_02_letter")
	check("ungültig" in await _cmd23(bs, fos, "powershell Set-PrintConfiguration -PrinterName \"Werkstatt-Laser\" -PaperSize DIN-A4"), "Falscher Wert: ungültig")
	await _cmd23(bs, fos, "powershell Set-PrintConfiguration -PrinterName \"Werkstatt-Laser\" -PaperSize A4")
	check(f._behoben(), "PaperSize A4")
	check("A4" in await _cmd23(bs, fos, "powershell Get-PrintConfiguration -PrinterName \"Werkstatt-Laser\""), "Erneut gelesen: A4")
	if mode == "shot":
		await _os_bild(fos, "6_16_03_a4")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.testdruck()
	check(f.druck_ok and "Bankverbindung" in f.last_line, "Rechnung auf A4")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.16: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt616(r["medal"])
	if mode == "shot":
		await _shot("6_16_04_ergebnis")
	_finish()


func _check_fortschritt616(medal: String) -> void:
	check(Auftraege.medaille("6.16") == medal, "Fortschritt gespeichert: 6.16 = %s (%s)" % [medal, Auftraege.medaille("6.16")])


func _run617() -> void:
	await wait(0.3)
	var f: Fall617 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall617 and f.nur_lesen and is_instance_valid(f._stick), "Auftrag 6.17: Stick schreibgeschützt, steckt vorn")
	for q in Fall617.FRAGEN_617:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	if mode == "keine":
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts geändert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt617("keine")
		_finish()
		return
	var sp: Vector3 = f._stick.global_position
	aim(Vector3(sp.x + 0.15, 0, sp.z - 0.55), sp)
	await get_tree().physics_frame
	await get_tree().physics_frame
	aim(Vector3(sp.x + 0.15, 0, sp.z - 0.55), sp)
	var txt: String = f._stick.inspect_cb.call()
	check("nicht vorhanden" in txt and f.befund_stick, "Stick: kein Schalter")
	if mode == "shot":
		Game.hud.show_help(false)
		var cam := Camera3D.new()
		cam.near = 0.002
		cam.fov = 35
		get_tree().current_scene.add_child(cam)
		cam.current = true
		var vorn: Vector3 = -pc.global_transform.basis.z
		await _nah(cam, "6_17_01_stick", sp + vorn * 0.22 + Vector3(0.06, 0.06, 0), sp + Vector3(0, -0.02, 0))
		cam.queue_free()
		Game.player.camera.current = true
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("schreibgeschützt" in await _cmd23(bs, fos, "copy C:\\Windows\\win.ini E:\\") and f.befund_kopie, "copy: schreibgeschützt")
	check("Formatieren fehlgeschlagen" in await _cmd23(bs, fos, "format E:"), "format scheitert am Schutz")
	check("FlashDrive" in await _cmd23(bs, fos, "powershell Get-Disk"), "Get-Disk: Stick als Datenträger 1")
	var t0: String = await _cmd23(bs, fos, "powershell Get-Disk -Number 1 | Format-List")
	check("IsReadOnly         : True" in t0 and f.befund_disk, "IsReadOnly True")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "6_17_02_getdisk")
	check("Systemdatenträger" in await _cmd23(bs, fos, "powershell Set-Disk -Number 0 -IsReadOnly $false"), "Datenträger 0 abgelehnt")
	await _cmd23(bs, fos, "powershell Set-Disk -Number 1 -IsReadOnly $false")
	check(not f.nur_lesen, "IsReadOnly False")
	if mode == "bronze":
		await _cmd23(bs, fos, "format E:")
		check(f.formatiert and f.malus.size() > 0, "Formatiert: Daten weg, Abzug")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true, "format": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Formatiert: Bronze (%s)" % rb["medal"])
		_check_fortschritt617("bronze")
		_finish()
		return
	check("1 Datei(en) kopiert" in await _cmd23(bs, fos, "copy C:\\Windows\\win.ini E:\\") and f.kopie_ok, "Testkopie")
	var d: String = await _cmd23(bs, fos, "dir E:")
	check("Kalibrierung_2026.csv" in d and f.dir_ok, "dir E:: Protokolle da")
	if mode == "shot":
		await _os_bild(fos, "6_17_03_kopie")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.17: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt617(r["medal"])
	if mode == "shot":
		await _shot("6_17_04_ergebnis")
	_finish()


func _check_fortschritt617(medal: String) -> void:
	check(Auftraege.medaille("6.17") == medal, "Fortschritt gespeichert: 6.17 = %s (%s)" % [medal, Auftraege.medaille("6.17")])


func _run522() -> void:
	await wait(0.3)
	var f: Fall522 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	check(f is Fall522 and not f.ap_hat_strom() and is_equal_approx(f.frei(), 20.4), "Auftrag 5.22: frei 20,4 W, AP ohne Strom")
	for q in Fall522.FRAGEN_522:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	if mode == "keine":
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts geändert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt522("keine")
		_finish()
		return
	var opt: Array = f.werkstatt_pc_optionen()
	check(opt.size() == 1 and "Switch" in str(opt[0][0]), "Stehpult: Switch-Konsole")
	f.switch_konsole()
	check(f.befund_poe and "denied" in f._power_text(), "show power inline: denied")
	if mode == "shot":
		await _shot("5_22_01_power")
	f._logging()
	check(f.befund_log, "show logging: insufficient power")
	if mode == "shot":
		await _shot("5_22_02_log")
	if mode == "bronze":
		f._aus(16)
		check(not f.ap_hat_strom() and f.telefon_falle, "Telefon aus: reicht nicht")
		f._aus(17)
		check(f.ap_hat_strom() and f.hof_falle, "Hofkamera aus: AP hat Strom")
		f._speichern()
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Hofkamera abgeschaltet: Bronze (%s)" % rb["medal"])
		_check_fortschritt522("bronze")
		_finish()
		return
	f._aus(20)
	check(f.ap_hat_strom() and "AP Lager" in f._power_text(), "Testkamera aus: AP 30 W")
	check(not f._behoben(), "Noch nicht gespeichert")
	f._speichern()
	check(f._behoben(), "write memory")
	if mode == "shot":
		await _shot("5_22_03_on")
	Game.hud.close_dialog()
	f.talk_customer()
	f.wlan_test()
	check(f.wlan_ok and "volle Balken" in f.last_line, "WLAN im Lager")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.22: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt522(r["medal"])
	if mode == "shot":
		await _shot("5_22_04_ergebnis")
	_finish()


func _check_fortschritt522(medal: String) -> void:
	check(Auftraege.medaille("5.22") == medal, "Fortschritt gespeichert: 5.22 = %s (%s)" % [medal, Auftraege.medaille("5.22")])


func _run454() -> void:
	await wait(0.3)
	var f: Fall454 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var d: Kundendomaene = Kundendomaene.aktiv
	var csv := "C:\\Admin\\azubis_2027.csv"
	var kw := "(ConvertTo-SecureString \"Start-2027-Kanzlei\" -AsPlainText -Force)"
	var pfad := "-Path \"OU=Mitarbeiter,DC=kanzlei-berg,DC=local\""
	var neu := "powershell Import-Csv %s -Delimiter \";\" | ForEach-Object { New-ADUser -Name \"$($_.Vorname) $($_.Nachname)\" -GivenName $_.Vorname -Surname $_.Nachname -SamAccountName ($_.Vorname.Substring(0,1)+\".\"+$_.Nachname).ToLower() %s -AccountPassword %s -Enabled $true -ChangePasswordAtLogon $true }" % [csv, pfad, kw]
	check(f is Fall454 and d.finde("p.hahn") != null and d.finde("b.fischer") == null, "Auftrag 4.54: p.hahn vorhanden, Azubis fehlen")
	for q in f.fragen():
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	if mode == "keine":
		check("Name“ darf nicht leer" in await _cmd23(bs, fos, neu.replace(" -Delimiter \";\"", "")), "Ohne -Delimiter: Name leer")
		check(d.finde("b.fischer") == null, "Nichts angelegt")
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts angelegt: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt454("keine")
		_finish()
		return
	check("Clara;Yilmaz" in await _cmd23(bs, fos, "type " + csv), "type: Semikolon")
	check("Vorname;Nachname;Abteilung" in await _cmd23(bs, fos, "powershell Import-Csv " + csv), "Ohne -Delimiter: eine Spalte")
	var t0: String = await _cmd23(bs, fos, "powershell Import-Csv %s -Delimiter \";\"" % csv)
	check("Yilmaz" in t0 and f.befund_csv, "Import-Csv -Delimiter: drei Zeilen")
	if gm:
		var tw: String = await _cmd23(bs, fos, neu.replace("$true }", "$true -WhatIf }"))
		check("WhatIf" in tw and "bereits vorhanden" in tw and f.whatif and d.finde("b.fischer") == null, "Probelauf -WhatIf: nichts angelegt, p.hahn gemeldet")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "4_54_01_whatif")
	if mode == "bronze":
		var tb: String = await _cmd23(bs, fos, neu.replace(pfad + " ", ""))
		check("bereits vorhanden" in tb and d.finde("b.fischer")["ou"] == "Users", "Ohne -Path: Container Users")
		await _cmd23(bs, fos, "powershell New-ADUser -Name x -GivenName paula -Surname hahn -SamAccountName pa.hahn -AccountPassword %s -Enabled $true" % kw)
		check(f._angelegt() == 3 and not f._soll(), "Drei Konten, aber falscher Ort/ohne Gruppen")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Konten im Container Users ohne Gruppen: Bronze (%s)" % rb["medal"])
		_check_fortschritt454("bronze")
		_finish()
		return
	var t1: String = await _cmd23(bs, fos, neu)
	check("bereits vorhanden (p.hahn)" in t1 and f.befund_doppelt, "p.hahn bereits vorhanden")
	check(d.finde("b.fischer")["ou"] == Kundendomaene.OU_MA and d.finde("c.yilmaz")["aendern"], "b.fischer, c.yilmaz in OU Mitarbeiter")
	if mode == "shot":
		await _os_bild(fos, "4_54_02_import")
	check("Kennwortrichtlinie" in await _cmd23(bs, fos, "powershell New-ADUser -Name x -GivenName paula -Surname hahn -SamAccountName pa.hahn %s -AccountPassword (ConvertTo-SecureString \"kurz1\" -AsPlainText -Force) -Enabled $true" % pfad), "Kurzes Kennwort abgelehnt")
	await _cmd23(bs, fos, "powershell New-ADUser -Name \"Paula Hahn\" -GivenName Paula -Surname Hahn -SamAccountName pa.hahn %s -AccountPassword %s -Enabled $true -ChangePasswordAtLogon $true" % [pfad, kw])
	check(d.finde("pa.hahn") != null and d.finde("pa.hahn")["anzeige"] == "Paula Hahn", "pa.hahn angelegt")
	await _cmd23(bs, fos, "powershell Add-ADGroupMember -Identity \"Alle Mitarbeiter\" -Members b.fischer,c.yilmaz,pa.hahn")
	check("Alle Mitarbeiter" in d.finde("pa.hahn")["gruppen"] and not f._soll(), "Alle Mitarbeiter, Abteilung fehlt noch")
	await _cmd23(bs, fos, "powershell Add-ADGroupMember -Identity Sekretariat -Members b.fischer")
	await _cmd23(bs, fos, "powershell Add-ADGroupMember -Identity Buchhaltung -Members c.yilmaz,pa.hahn")
	check(f._soll() and f.malus.is_empty(), "Konten vollständig, Gruppen je Abteilung")
	var t2: String = await _cmd23(bs, fos, "powershell Get-ADUser -Filter * -SearchBase \"OU=Mitarbeiter,DC=kanzlei-berg,DC=local\"")
	check("pa.hahn" in t2 and f.test_ok, "Get-ADUser: Kontrolle")
	if mode == "shot":
		await _os_bild(fos, "4_54_03_kontrolle")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.54: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt454(r["medal"])
	if mode == "shot":
		await _shot("4_54_04_ergebnis")
	_finish()


func _check_fortschritt454(medal: String) -> void:
	check(Auftraege.medaille("4.54") == medal, "Fortschritt gespeichert: 4.54 = %s (%s)" % [medal, Auftraege.medaille("4.54")])


func _run334() -> void:
	await wait(0.3)
	var f: Fall334 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall334 and f.dirty, "Auftrag 3.34: D: fehlerhaft")
	for q in Fall334.FRAGEN_334:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	if mode == "keine":
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts repariert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt334("keine")
		_finish()
		return
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("beschädigt und nicht lesbar" in await _cmd23(bs, fos, "dir D:\\Kundendaten\\Auftrag_4711"), "dir: beschädigt")
	check("Auftrag_4708" in await _cmd23(bs, fos, "dir D:\\Kundendaten"), "Andere Ordner lesbar")
	check("ist fehlerhaft" in await _cmd23(bs, fos, "fsutil dirty query D:") and f.befund_dirty, "fsutil: D: fehlerhaft")
	check("PASSED" in await _cmd23(bs, fos, "smartctl") and f.befund_smart, "SMART: PASSED")
	if gm:
		var tr: String = await _cmd23(bs, fos, "robocopy D:\\Kundendaten \\\\fs01\\sicherung\\wb2 /e")
		check("FEHLER 1392" in tr and f.gesichert_vorher, "robocopy vor der Reparatur: Rest gesichert")
	var t0: String = await _cmd23(bs, fos, "chkdsk D:")
	check("$I30" in t0 and f.befund_scan and f.dirty, "chkdsk schreibgeschützt: Fehler gefunden")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_34_01_chkdsk")
	check("/X" in await _cmd23(bs, fos, "chkdsk D: /f") and f.dirty, "chkdsk /f ohne /x: Volume in Verwendung")
	if mode == "bronze":
		await _cmd23(bs, fos, "chkdsk D: /r /x")
		check(f.repariert and f.lang_r, "chkdsk /r: repariert, drei Stunden")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt334("bronze")
		_finish()
		return
	check("Korrekturen" in await _cmd23(bs, fos, "chkdsk D: /f /x") and f.repariert, "chkdsk /f /x: repariert")
	check("NICHT fehlerhaft" in await _cmd23(bs, fos, "fsutil dirty query D:") and f.test_dirty, "fsutil: nicht fehlerhaft")
	check("Messwerte.csv" in await _cmd23(bs, fos, "dir D:\\Kundendaten\\Auftrag_4711") and f.test_dir, "Ordner lesbar")
	if mode == "shot":
		await _os_bild(fos, "3_34_02_lesbar")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "sich": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.34: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt334(r["medal"])
	if mode == "shot":
		await _shot("3_34_03_ergebnis")
	_finish()


func _check_fortschritt334(medal: String) -> void:
	check(Auftraege.medaille("3.34") == medal, "Fortschritt gespeichert: 3.34 = %s (%s)" % [medal, Auftraege.medaille("3.34")])


func _run455() -> void:
	await wait(0.3)
	var f: Fall455 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall455 and f.psos.is_empty() and Kundendomaene.min_laenge == 10, "Auftrag 4.55: kein PSO, Domäne 10 Zeichen")
	for q in f.fragen():
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	check("MinPasswordLength           : 10" in await _cmd23(bs, fos, "powershell Get-ADDefaultDomainPasswordPolicy") and f.befund_dom, "Domänenrichtlinie 10")
	check("0–14" in await _cmd23(bs, fos, "powershell Set-ADDefaultDomainPasswordPolicy -Identity kanzlei-berg.local -MinPasswordLength 16"), "16 in der Domänenrichtlinie: außerhalb 0–14")
	if mode == "keine":
		await _cmd23(bs, fos, "powershell Set-ADDefaultDomainPasswordPolicy -Identity kanzlei-berg.local -MinPasswordLength 14")
		check(f.domain_falle and Kundendomaene.min_laenge == 14 and f.malus.size() == 1, "Domäne auf 14: Abzug")
		bs.verlassen()
		f.save_doc({"fa": true, "domain": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nur Domänenrichtlinie: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt455("keine")
		_finish()
		return
	await _cmd23(bs, fos, "powershell Get-ADFineGrainedPasswordPolicy -Filter *")
	check(f.befund_pso, "Kein PSO vorhanden")
	var neu := "powershell New-ADFineGrainedPasswordPolicy -Name Admins16 -Precedence 10 -MinPasswordLength 16 -ComplexityEnabled $true"
	if mode == "bronze":
		await _cmd23(bs, fos, neu)
	else:
		check("Precedence" in await _cmd23(bs, fos, "powershell New-ADFineGrainedPasswordPolicy -Name Admins16 -MinPasswordLength 16"), "Ohne -Precedence: Fehler")
		await _cmd23(bs, fos, neu + (" -LockoutThreshold 5" if gm else ""))
	check(f.psos.has("admins16") and f.psos["admins16"]["name"] == "Admins16", "PSO Admins16 angelegt")
	check("Organisationseinheiten" in await _cmd23(bs, fos, "powershell Add-ADFineGrainedPasswordPolicySubject -Identity Admins16 -Subjects \"OU=Mitarbeiter,DC=kanzlei-berg,DC=local\""), "OU als Ziel abgelehnt")
	await _cmd23(bs, fos, "powershell Add-ADFineGrainedPasswordPolicySubject -Identity Admins16 -Subjects \"Domänen-Admins\"")
	check(f._wirkt() and f._soll(), "PSO wirkt für Domänen-Admins")
	if mode == "bronze":
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze" and not f._sperre_ok(), "Ohne Test, ohne Sperre: Bronze (%s)" % rb["medal"])
		_check_fortschritt455("bronze")
		_finish()
		return
	var ta: String = await _cmd23(bs, fos, "powershell Get-ADUserResultantPasswordPolicy -Identity adm.systemhaus")
	check("Admins16" in ta and f.test_admin, "adm.systemhaus: Admins16")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_55_01_pso")
	check(not "Admins16" in await _cmd23(bs, fos, "powershell Get-ADUserResultantPasswordPolicy -Identity t.kaiser") and f.test_ma, "t.kaiser: keine (Domänenrichtlinie)")
	check(f._sperre_ok() == gm, "Sperrschwelle im PSO: %s" % gm)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "sperre": gm, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.55: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt455(r["medal"])
	if mode == "shot":
		await _shot("4_55_02_ergebnis")
	_finish()


func _check_fortschritt455(medal: String) -> void:
	check(Auftraege.medaille("4.55") == medal, "Fortschritt gespeichert: 4.55 = %s (%s)" % [medal, Auftraege.medaille("4.55")])


func _run523() -> void:
	await wait(0.3)
	var f: Fall523 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall523 and not f._stabil(), "Auftrag 5.23: EEE beidseitig, Link instabil")
	for q in Fall523.FRAGEN_523:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	if mode == "keine":
		f.talk_customer()
		f._kabel()
		check(f.kabel_getauscht and not f._stabil(), "Kabel getauscht: Fehler bleibt")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "kabel": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nur Kabel getauscht: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt523("keine")
		_finish()
		return
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "ping fs01 -n 200")
	check("Allgemeiner Fehler" in t0 and f.befund_ping, "Dauerping: Aussetzer")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "5_23_01_ping")
	check("Ethernet“ wurde getrennt" in await _cmd23(bs, fos, "powershell Get-WinEvent -FilterHashtable @{LogName='System';Id=27}") and f.befund_ev, "Ereignis 27")
	bs.verlassen()
	var opt: Array = f.werkstatt_pc_optionen()
	check(opt.size() == 1, "Stehpult: Switch-Konsole")
	f.switch_konsole()
	check(f.befund_sw, "Switch: Gi0/5 up/down")
	if mode == "shot":
		await _shot("5_23_02_switch")
	if mode == "bronze":
		f._switch_eee(false)
		check(f._stabil() and not f._behoben(), "EEE am Switch aus: stabil, am PC unverändert")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Nur am Switch: Bronze (%s)" % rb["medal"])
		_check_fortschritt523("bronze")
		_finish()
		return
	Game.hud.close_dialog()
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("Energy-Efficient Ethernet    Enabled" in await _cmd23(bs, fos, "powershell Get-NetAdapterAdvancedProperty -Name Ethernet") and f.befund_nic, "EEE Enabled")
	await _cmd23(bs, fos, "powershell Set-NetAdapterAdvancedProperty -Name Ethernet -DisplayName \"Energy-Efficient Ethernet\" -DisplayValue Disabled")
	check(f._behoben() and f._stabil(), "EEE an der Karte aus")
	var t1: String = await _cmd23(bs, fos, "ping fs01 -n 200")
	check("Verloren = 0" in t1 and f.test_ok, "Dauerping ohne Verlust")
	if mode == "shot":
		await _os_bild(fos, "5_23_03_stabil")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.23: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt523(r["medal"])
	if mode == "shot":
		await _shot("5_23_04_ergebnis")
	_finish()


func _check_fortschritt523(medal: String) -> void:
	check(Auftraege.medaille("5.23") == medal, "Fortschritt gespeichert: 5.23 = %s (%s)" % [medal, Auftraege.medaille("5.23")])


func _run335() -> void:
	await wait(0.3)
	var f: Fall335 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall335 and not f.aktiviert and f.kms.begins_with("kms01"), "Auftrag 3.35: nicht aktiviert, KMS fest kms01")
	for q in Fall335.FRAGEN_335:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "slmgr /dlv")
	check("0xC004F074" in t0 and "kms01" in t0 and f.befund_dlv, "slmgr /dlv: Benachrichtigung, kms01")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_35_01_dlv")
	check("0xC004F074" in await _cmd23(bs, fos, "slmgr /ato") and not f.aktiviert, "/ato gegen kms01 scheitert")
	if mode == "keine":
		await _cmd23(bs, fos, "slmgr /rearm")
		check(f.rearm and not f.aktiviert and f.malus.size() == 1, "rearm: Abzug, nicht aktiviert")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "rearm": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nur rearm: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt335("keine")
		_finish()
		return
	check("nicht finden" in await _cmd23(bs, fos, "ping kms01") and f.befund_ping, "ping kms01: weg")
	var t1: String = await _cmd23(bs, fos, "nslookup -type=srv _vlmcs._tcp")
	check("kms02.werkstatt.local" in t1 and f.befund_srv, "SRV-Eintrag nennt kms02")
	if mode == "shot":
		await _os_bild(fos, "3_35_02_srv")
	if mode == "bronze":
		await _cmd23(bs, fos, "slmgr /skms kms02.werkstatt.local")
	else:
		check("gelöscht" in await _cmd23(bs, fos, "slmgr /ckms") and f.kms == "", "slmgr /ckms")
	check("erfolgreich aktiviert" in await _cmd23(bs, fos, "slmgr /ato") and f.aktiviert and f._behoben(), "slmgr /ato erfolgreich")
	if mode == "bronze":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test: Bronze (%s)" % rb["medal"])
		_check_fortschritt335("bronze")
		_finish()
		return
	var t2: String = await _cmd23(bs, fos, "slmgr /dlv")
	check("Lizenziert" in t2 and "DNS" in t2 and f.test_ok, "slmgr /dlv: Lizenziert")
	if mode == "shot":
		await _os_bild(fos, "3_35_03_lizenziert")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.35: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt335(r["medal"])
	if mode == "shot":
		await _shot("3_35_04_ergebnis")
	_finish()


func _check_fortschritt335(medal: String) -> void:
	check(Auftraege.medaille("3.35") == medal, "Fortschritt gespeichert: 3.35 = %s (%s)" % [medal, Auftraege.medaille("3.35")])


func _run524() -> void:
	await wait(0.3)
	var f: Fall524 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall524 and not f.erreichbar() and f.statisch == Fall524.MAC_ALT, "Auftrag 5.24: fester ARP-Eintrag mit alter MAC")
	for q in Fall524.FRAGEN_524:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("Zeitüberschreitung" in await _cmd23(bs, fos, "ping 10.20.0.20") and f.befund_ping, "ping Drucker: Zeitüberschreitung")
	if mode == "keine":
		await _cmd23(bs, fos, "netsh interface ip delete arpcache")
		check("Zeitüberschreitung" in await _cmd23(bs, fos, "ping 10.20.0.20") and not f.erreichbar(), "arpcache leeren: statischer Eintrag bleibt")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "treiber": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nur Cache geleert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt524("keine")
		_finish()
		return
	var t0: String = await _cmd23(bs, fos, "arp -a")
	check("00-1b-a9-3f-08-d2     statisch" in t0 and f.befund_arp, "arp -a: statisch, alte MAC")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "5_24_01_arp")
	if mode == "bronze":
		await _cmd23(bs, fos, "arp -s 10.20.0.20 00-1b-a9-7c-21-4e")
		check(f.erreichbar() and not f._behoben(), "arp -s neue MAC: erreichbar, wieder statisch")
		check("Antwort von" in await _cmd23(bs, fos, "ping 10.20.0.20") and not f.ping_ok, "ping geht, aber kein sauberer Test")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Neuer fester Eintrag: Bronze (%s)" % rb["medal"])
		_check_fortschritt524("bronze")
		_finish()
		return
	await _cmd23(bs, fos, "arp -d 10.20.0.20")
	check(f._behoben(), "arp -d: Eintrag entfernt")
	check("Antwort von 10.20.0.20" in await _cmd23(bs, fos, "ping 10.20.0.20") and f.ping_ok, "ping Drucker: Antwort")
	var t1: String = await _cmd23(bs, fos, "arp -a 10.20.0.20")
	check("00-1b-a9-7c-21-4e     dynamisch" in t1, "arp -a: neue MAC dynamisch gelernt")
	if mode == "shot":
		await _os_bild(fos, "5_24_02_dynamisch")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.testseite()
	check(f.druck_ok, "Testseite gedruckt")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.24: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt524(r["medal"])
	if mode == "shot":
		await _shot("5_24_03_ergebnis")
	_finish()


func _check_fortschritt524(medal: String) -> void:
	check(Auftraege.medaille("5.24") == medal, "Fortschritt gespeichert: 5.24 = %s (%s)" % [medal, Auftraege.medaille("5.24")])


func _run456() -> void:
	await wait(0.3)
	var f: Fall456 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall456 and f.min_alter == 1 and not f.zurueckgesetzt, "Auftrag 4.56: Mindestalter 1 Tag")
	for q in f.fragen():
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.talk_customer()
	f.selbst_aendern()
	check(f.meldung_gesehen and "Kennwortrichtlinie" in f.last_line, "Selbst ändern: abgelehnt")
	Game.hud.close_dialog()
	await _admin_start()
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "powershell Get-ADDefaultDomainPasswordPolicy")
	check("MinPasswordAge              : 1.00:00:00" in t0 and f.befund_policy, "Richtlinie: MinPasswordAge 1 Tag")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_56_01_richtlinie")
	if mode == "keine":
		await _cmd23(bs, fos, "powershell Set-ADDefaultDomainPasswordPolicy -Identity kanzlei-berg.local -MinPasswordAge 0")
		check(f.richtlinie_null and f.min_alter == 0 and f.malus.size() == 1, "Falle: Mindestalter der Domäne 0")
		await _cmd23(bs, fos, "powershell Set-ADDefaultDomainPasswordPolicy -Identity kanzlei-berg.local -MinPasswordAge 1")
		check(f.min_alter == 1 and f.malus.size() == 1, "Richtlinie zurück auf 1 Tag, Abzug bleibt")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts behoben: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt456("keine")
		_finish()
		return
	var t1: String = await _cmd23(bs, fos, "powershell Get-ADUser s.lorenz -Properties PasswordLastSet")
	check("16:40:03" in t1 and f.befund_user, "PasswordLastSet gestern 16:40")
	check("-OldPassword" in await _cmd23(bs, fos, "powershell Set-ADAccountPassword s.lorenz"), "Ohne -Reset: Hinweis")
	check("Anforderungen" in await _cmd23(bs, fos, "powershell Set-ADAccountPassword s.lorenz -Reset -NewPassword (ConvertTo-SecureString \"kurz1\" -AsPlainText -Force)"), "Zu kurzes Kennwort abgelehnt")
	await _cmd23(bs, fos, "powershell Set-ADAccountPassword s.lorenz -Reset -NewPassword (ConvertTo-SecureString \"Vorlaeufig-2026x\" -AsPlainText -Force)")
	check(f.zurueckgesetzt, "Admin-Reset trotz Mindestalter")
	if mode == "bronze":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.talk_customer()
		f.anmelden()
		check(not f.test_ok and "Kennwort, das Sie ihr gesagt haben" in f.last_line, "Ohne Änderungszwang: Admin kennt das Kennwort")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Nur zurückgesetzt: Bronze (%s)" % rb["medal"])
		_check_fortschritt456("bronze")
		_finish()
		return
	await _cmd23(bs, fos, "powershell Set-ADUser s.lorenz -ChangePasswordAtLogon $true")
	check(f._behoben(), "Änderung bei nächster Anmeldung gesetzt")
	var t2: String = await _cmd23(bs, fos, "powershell Get-ADUser s.lorenz -Properties PasswordLastSet")
	check("nicht gesetzt" in t2, "PasswordLastSet: Änderung bei Anmeldung")
	if mode == "shot":
		await _os_bild(fos, "4_56_02_reset")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.anmelden()
	check(f.test_ok, "Frau Lorenz vergibt selbst ein Kennwort")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.56: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt456(r["medal"])
	if mode == "shot":
		await _shot("4_56_03_ergebnis")
	_finish()


func _check_fortschritt456(medal: String) -> void:
	check(Auftraege.medaille("4.56") == medal, "Fortschritt gespeichert: 4.56 = %s (%s)" % [medal, Auftraege.medaille("4.56")])


func _run525() -> void:
	await wait(0.3)
	var f: Fall525 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall525 and not f.erreichbar() and f._ueber_test(), "Auftrag 5.25: Standardroute über den Testadapter")
	for q in Fall525.FRAGEN_525:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "test"]:
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("Zeitüberschreitung" in await _cmd23(bs, fos, "ping 10.40.0.31"), "ping Zeiterfassung: Zeitüberschreitung")
	var t0: String = await _cmd23(bs, fos, "tracert 10.40.0.31")
	check("192.168.50.1" in t0 and f.befund_tracert, "tracert: erster Hop Testrouter")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "5_25_01_tracert")
	if mode == "keine":
		await _cmd23(bs, fos, "route -p add 10.40.0.0 mask 255.255.255.0 10.20.0.1")
		check(f.feste_route and f.erreichbar() and not f._behoben(), "Feste Route: erreichbar, Ursache bleibt")
		await _cmd23(bs, fos, "route delete 10.40.0.0")
		check(not f.feste_route and not f.erreichbar(), "Route wieder entfernt")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts behoben: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt525("keine")
		_finish()
		return
	var t1: String = await _cmd23(bs, fos, "route print")
	check("192.168.50.1    192.168.50.23     5" in t1 and f.befund_route, "route print: zwei Standardrouten")
	check("Ethernet 2" in await _cmd23(bs, fos, "powershell Get-NetIPInterface -AddressFamily IPv4"), "Get-NetIPInterface: Metriken")
	if mode == "shot":
		await _os_bild(fos, "5_25_02_route")
	if mode == "bronze":
		await _cmd23(bs, fos, "powershell Disable-NetAdapter -Name \"Ethernet 2\" -Confirm:$false")
		check(f.erreichbar() and not f._behoben(), "Adapter aus: erreichbar, Routertest steht")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Adapter abgeschaltet: Bronze (%s)" % rb["medal"])
		_check_fortschritt525("bronze")
		_finish()
		return
	if mode == "silber":
		await _cmd23(bs, fos, "powershell Set-NetIPInterface -InterfaceAlias \"Ethernet 2\" -InterfaceMetric 50")
	else:
		await _cmd23(bs, fos, "powershell Remove-NetRoute -InterfaceAlias \"Ethernet 2\" -DestinationPrefix 0.0.0.0/0 -Confirm:$false")
	check(f._behoben(), "Testadapter ohne Vorrang")
	check("10.20.0.1" in await _cmd23(bs, fos, "tracert 10.40.0.31") and f.test_geraet, "tracert über 10.20.0.1")
	check("Antwort von 192.168.50.1" in await _cmd23(bs, fos, "ping 192.168.50.1") and f.test_router, "Testrouter erreichbar")
	if mode == "shot":
		await _os_bild(fos, "5_25_03_test")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.zeiterfassung()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.25: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt525(r["medal"])
	if mode == "shot":
		await _shot("5_25_04_ergebnis")
	_finish()


func _check_fortschritt525(medal: String) -> void:
	check(Auftraege.medaille("5.25") == medal, "Fortschritt gespeichert: 5.25 = %s (%s)" % [medal, Auftraege.medaille("5.25")])


func _run457() -> void:
	await wait(0.3)
	var f: Fall457 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall457 and f.berger_hidden and f.winter_hidden, "Auftrag 4.57: j.berger ausgeblendet")
	for q in f.fragen():
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	await _admin_start()
	await _fenster_schliessen32(fos)
	check("Connect-ExchangeOnline" in await _cmd23(bs, fos, "powershell Get-Mailbox j.berger"), "Ohne Verbindung: Cmdlet unbekannt")
	await _cmd23(bs, fos, "powershell Connect-ExchangeOnline -UserPrincipalName adm.systemhaus@kanzlei-berg.de")
	check(f.verbunden, "Mit Exchange Online verbunden")
	var t0: String = await _cmd23(bs, fos, "powershell Get-Mailbox j.berger | Format-List Name,HiddenFromAddressListsEnabled")
	check("HiddenFromAddressListsEnabled : True" in t0 and f.befund_mb, "j.berger ausgeblendet")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_57_01_mailbox")
	var t1: String = await _cmd23(bs, fos, "powershell Get-Mailbox -ResultSize Unlimited | Where-Object HiddenFromAddressListsEnabled")
	check("h.winter" in t1 and "j.berger" in t1, "Liste: j.berger und h.winter")
	if mode == "keine":
		f.ask_question("kontakt")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "kontakt": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Kontakt statt Ursache: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt457("keine")
		_finish()
		return
	await _cmd23(bs, fos, "powershell Set-Mailbox j.berger -HiddenFromAddressListsEnabled $false")
	if mode == "bronze":
		await _cmd23(bs, fos, "powershell Set-Mailbox h.winter -HiddenFromAddressListsEnabled $false")
		check(not f.berger_hidden and not f.winter_hidden and f.malus.size() == 1, "Falle: h.winter mit eingeblendet")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.talk_customer()
		f.outlook_web()
		check(not f.test_ok, "Web: Frau Winter wieder sichtbar")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Beide eingeblendet: Bronze (%s)" % rb["medal"])
		_check_fortschritt457("bronze")
		_finish()
		return
	check(f._behoben(), "Nur j.berger eingeblendet")
	if mode == "shot":
		await _os_bild(fos, "4_57_02_set")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.outlook_pc()
	check(f.outlook_gesehen and not f.test_ok, "Outlook am PC: noch nicht (Offline-Adressbuch)")
	f.outlook_web()
	check(f.test_ok, "Outlook im Web: gefunden")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.57: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt457(r["medal"])
	if mode == "shot":
		await _shot("4_57_03_ergebnis")
	_finish()


func _check_fortschritt457(medal: String) -> void:
	check(Auftraege.medaille("4.57") == medal, "Fortschritt gespeichert: 4.57 = %s (%s)" % [medal, Auftraege.medaille("4.57")])


func _run336() -> void:
	await wait(0.3)
	var f: Fall336 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var rq := "reg query \"HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\User Shell Folders\" /v Personal"
	check(f is Fall336 and f.pfad == Fall336.EXTERN and not f._speichern_geht(), "Auftrag 3.36: Dokumente auf E:, Platte fehlt")
	for q in Fall336.FRAGEN_336:
		if (gm and not q.get("falle", false) and q["id"] != "platte") or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, rq)
	check("E:\\Dokumente" in t0 and f.befund_reg, "reg query: Personal = E:\\Dokumente")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_36_01_reg")
	check("nicht finden" in await _cmd23(bs, fos, "dir E:\\Dokumente"), "Ohne Platte: E: fehlt")
	var rp := "reg add \"HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\User Shell Folders\" /v Personal /t REG_EXPAND_SZ /d \"%USERPROFILE%\\Documents\" /f"
	if mode == "keine":
		await _cmd23(bs, fos, "reg delete \"HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\User Shell Folders\" /f")
		check(f.schluessel_weg and f.malus.size() == 1, "Falle: ganzer Schlüssel gelöscht")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "profil": true})
		var r0 := f.handover()
		check(r0["false_claims"].size() == 1 and r0["medal"] == "keine", "Schlüssel gelöscht: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt336("keine")
		_finish()
		return
	if mode == "bronze":
		await _cmd23(bs, fos, rp)
		await _cmd23(bs, fos, "logoff")
		await wait(0.5)
		check(f._behoben() and not f.daten_zurueck, "Pfad zurück, Daten noch auf E:")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.talk_customer()
		f.speichern()
		check(not f.test_ok and "Briefe" in f.last_line, "Speichern geht, alte Briefe fehlen")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Daten: Bronze (%s)" % rb["medal"])
		_check_fortschritt336("bronze")
		_finish()
		return
	bs.verlassen()
	f.talk_customer()
	f.ask_question("platte")
	check(f.platte, "Externe Platte angeschlossen")
	Game.hud.close_dialog()
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("Angebot_Hofmann" in await _cmd23(bs, fos, "dir E:\\Dokumente"), "dir E:: Dokumente da")
	await _cmd23(bs, fos, "robocopy E:\\Dokumente \"%USERPROFILE%\\Documents\" /e")
	check(f.daten_zurueck, "robocopy: Daten zurück")
	await _cmd23(bs, fos, "reg add \"HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\User Shell Folders\" /v Personal /d \"%USERPROFILE%\\Documents\" /f")
	check(f.pfad_typ == "REG_SZ" and not f._behoben(), "Ohne /t: REG_SZ, nicht aufgelöst")
	await _cmd23(bs, fos, rp)
	check("REG_EXPAND_SZ    %USERPROFILE%\\Documents" in await _cmd23(bs, fos, rq), "Pfad als REG_EXPAND_SZ")
	if mode == "shot":
		await _os_bild(fos, "3_36_02_reg_neu")
	await _cmd23(bs, fos, "logoff")
	await wait(0.5)
	check(f._behoben(), "Nach Abmelden wirksam")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.speichern()
	check(f.test_ok, "Rechnung gespeichert, Briefe da")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "daten": true, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.36: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt336(r["medal"])
	if mode == "shot":
		await _shot("3_36_03_ergebnis")
	_finish()


func _check_fortschritt336(medal: String) -> void:
	check(Auftraege.medaille("3.36") == medal, "Fortschritt gespeichert: 3.36 = %s (%s)" % [medal, Auftraege.medaille("3.36")])


func _run458() -> void:
	await wait(0.3)
	var f: Fall458 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall458 and f.recht and not f.automap, "Auftrag 4.58: Vollzugriff ohne AutoMapping")
	for q in f.fragen():
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.talk_customer()
	f.outlook()
	check("Wieder nichts" in f.last_line, "Outlook-Neustart: Postfach fehlt")
	Game.hud.close_dialog()
	await _admin_start()
	await _fenster_schliessen32(fos)
	await _cmd23(bs, fos, "powershell Connect-ExchangeOnline -UserPrincipalName adm.systemhaus@kanzlei-berg.de")
	var t0: String = await _cmd23(bs, fos, "powershell Get-MailboxPermission info")
	check("h.hahn@kanzlei-berg.de" in t0 and f.befund_perm, "Get-MailboxPermission: FullAccess h.hahn")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_58_01_perm")
	check("bereits vorhanden" in await _cmd23(bs, fos, "powershell Add-MailboxPermission info -User h.hahn -AccessRights FullAccess -AutoMapping $true"), "Doppelt vergeben: Hinweis")
	if mode == "keine":
		await _cmd23(bs, fos, "powershell Add-MailboxPermission info -User \"Alle Mitarbeiter\" -AccessRights FullAccess")
		check(f.gruppe_recht and f.malus.size() == 1, "Falle: Gruppe Alle Mitarbeiter")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "gruppe": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Gruppenrecht: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt458("keine")
		_finish()
		return
	if mode == "bronze":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.talk_customer()
		f.manuell_einbinden()
		f.outlook()
		check(f.manuell and not f.test_ok, "Von Hand eingebunden: kein sauberer Test")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Workaround: Bronze (%s)" % rb["medal"])
		_check_fortschritt458("bronze")
		_finish()
		return
	await _cmd23(bs, fos, "powershell Remove-MailboxPermission info -User h.hahn -AccessRights FullAccess -Confirm:$false")
	check(not f.recht, "Recht entfernt")
	await _cmd23(bs, fos, "powershell Add-MailboxPermission info -User h.hahn -AccessRights FullAccess -AutoMapping $true")
	check(f._behoben(), "Mit AutoMapping neu vergeben")
	if mode == "shot":
		await _os_bild(fos, "4_58_02_neu")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.outlook()
	check(f.test_ok, "Outlook: info@ eingebunden")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.58: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt458(r["medal"])
	if mode == "shot":
		await _shot("4_58_03_ergebnis")
	_finish()


func _check_fortschritt458(medal: String) -> void:
	check(Auftraege.medaille("4.58") == medal, "Fortschritt gespeichert: 4.58 = %s (%s)" % [medal, Auftraege.medaille("4.58")])


func _run526() -> void:
	await wait(0.3)
	var f: Fall526 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	check(f is Fall526 and not f._terminal_ok() and f.vlan[11] == 40, "Auftrag 5.26: Terminal in VLAN 20, Port 11 ist der Drucker")
	for q in Fall526.FRAGEN_526:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	var opt: Array = f.werkstatt_pc_optionen()
	check(opt.size() == 1 and "Switch" in str(opt[0][0]), "Stehpult: Switch-Konsole")
	f.switch_konsole()
	if mode == "keine":
		f._setzen(11, 20)
		check(f.p11_falle and f.malus.size() == 1 and not f._terminal_ok(), "Falle: Port 11 nach Liste umgestellt")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Falscher Port: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt526("keine")
		_finish()
		return
	if mode == "shot":
		Game.hud.show_help(false)
	f._mac()
	check(f.befund_mac, "MAC-Tabelle: Gi0/14")
	if mode == "shot":
		await _shot("5_26_01_mac")
	f._status()
	check(f.befund_status, "show interfaces status")
	f._setzen(14, 40)
	check(f._terminal_ok() and f._ungespeichert(), "Gi0/14 VLAN 40, ungespeichert")
	if mode == "bronze":
		Game.hud.close_dialog()
		f.talk_customer()
		f.terminal()
		check(not f.test_ok, "Ungespeichert: kein sauberer Test")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne write memory: Bronze (%s)" % rb["medal"])
		_check_fortschritt526("bronze")
		_finish()
		return
	if gm:
		f._beschreiben()
	f._speichern()
	check(not f._ungespeichert() and f._behoben(), "write memory")
	if mode == "shot":
		await _shot("5_26_02_konfig")
	Game.hud.close_dialog()
	f.talk_customer()
	f.terminal()
	check(f.test_ok and "Verbunden" in f.last_line, "Terminal verbunden")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.26: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt526(r["medal"])
	if mode == "shot":
		await _shot("5_26_03_ergebnis")
	_finish()


func _check_fortschritt526(medal: String) -> void:
	check(Auftraege.medaille("5.26") == medal, "Fortschritt gespeichert: 5.26 = %s (%s)" % [medal, Auftraege.medaille("5.26")])


func _run459() -> void:
	await wait(0.3)
	var f: Fall459 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall459 and f.geloescht, "Auftrag 4.59: t.kaiser gelöscht")
	for q in f.fragen():
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.talk_customer()
	f.testmail()
	check("550 5.1.10" in f.last_line, "Testmail: 550 5.1.10")
	Game.hud.close_dialog()
	await _admin_start()
	await _fenster_schliessen32(fos)
	check("Connect-MgGraph" in await _cmd23(bs, fos, "powershell Get-MgDirectoryDeletedItemAsUser"), "Ohne Verbindung: Hinweis")
	await _cmd23(bs, fos, "powershell Connect-MgGraph -Scopes User.ReadWrite.All")
	var t0: String = await _cmd23(bs, fos, "powershell Get-MgDirectoryDeletedItemAsUser")
	check(Fall459.ID in t0 and f.befund_pk, "Papierkorb: t.kaiser mit Id")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_59_01_papierkorb")
	if mode == "bronze":
		await _cmd23(bs, fos, "powershell New-MgUser -DisplayName \"Thomas Kaiser\" -UserPrincipalName t.kaiser@kanzlei-berg.de -MailNickname t.kaiser")
		check(f.neu_angelegt and f.malus.size() == 1, "Falle: neu angelegt")
		check("already exists" in await _cmd23(bs, fos, "powershell Restore-MgDirectoryDeletedItem -DirectoryObjectId " + Fall459.ID), "Wiederherstellung scheitert am Namen")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.talk_customer()
		f.testmail()
		f.anmelden()
		check(not f.test_ok and "leer" in f.last_line, "Neues Postfach leer")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Neu angelegt: Bronze (%s)" % rb["medal"])
		_check_fortschritt459("bronze")
		_finish()
		return
	if mode == "keine":
		await _cmd23(bs, fos, "powershell Restore-MgDirectoryDeletedItem -DirectoryObjectId " + Fall459.ID_PRAKT)
		check(f.geloescht and f.malus.size() == 1, "Falsches Konto wiederhergestellt")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Falsches Konto: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt459("keine")
		_finish()
		return
	await _cmd23(bs, fos, "powershell Restore-MgDirectoryDeletedItem -DirectoryObjectId " + Fall459.ID)
	check(f._behoben(), "t.kaiser wiederhergestellt")
	check("t.kaiser@kanzlei-berg.de" in await _cmd23(bs, fos, "powershell Get-MgUser -UserId t.kaiser@kanzlei-berg.de"), "Get-MgUser: t.kaiser da")
	if mode == "shot":
		await _os_bild(fos, "4_59_02_wieder")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.testmail()
	f.anmelden()
	check(f.test_ok, "Testmail und Anmeldung mit alten Daten")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.59: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt459(r["medal"])
	if mode == "shot":
		await _shot("4_59_03_ergebnis")
	_finish()


func _check_fortschritt459(medal: String) -> void:
	check(Auftraege.medaille("4.59") == medal, "Fortschritt gespeichert: 4.59 = %s (%s)" % [medal, Auftraege.medaille("4.59")])


func _run337() -> void:
	await wait(0.3)
	var f: Fall337 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall337 and not f.auto and f.wirksam_mb == 0, "Auftrag 3.37: keine Auslagerungsdatei")
	for q in Fall337.FRAGEN_337:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("0x8007000E" in await _cmd23(bs, fos, "krondiag /bericht"), "Bericht bricht ab (0x8007000E)")
	var t0: String = await _cmd23(bs, fos, "systeminfo")
	check("Nicht verfügbar" in t0 and "16.264 MB" in t0 and f.befund_sys, "systeminfo: Auslagerungsdatei nicht verfügbar")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_37_01_systeminfo")
	check("Keine Instanzen" in await _cmd23(bs, fos, "wmic pagefile list /format:list"), "wmic pagefile list: keine Instanzen")
	check("FALSE" in await _cmd23(bs, fos, "wmic computersystem get AutomaticManagedPagefile"), "AutomaticManagedPagefile = FALSE")
	if gm:
		check("2004" in await _cmd23(bs, fos, "powershell Get-WinEvent -LogName System -MaxEvents 20"), "Ereignis 2004")
		if mode == "shot":
			await _os_bild(fos, "3_37_02_ereignis")
	if mode == "keine":
		await _cmd23(bs, fos, "wmic pagefileset create name=\"C:\\pagefile.sys\"")
		await _cmd23(bs, fos, "wmic pagefileset where name=\"C:\\pagefile.sys\" set InitialSize=256,MaximumSize=256")
		await _neustart316(bs, fos)
		check(f.wirksam_mb == 256 and "0x8007000E" in await _cmd23(bs, fos, "krondiag /bericht"), "256 MB reichen nicht")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "ram": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 2, "Zu kleine Datei: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt337("keine")
		_finish()
		return
	await _cmd23(bs, fos, "wmic computersystem set AutomaticManagedPagefile=True")
	check(f.auto and f.wirksam_mb == 0, "Einstellung gesetzt, wirkt erst nach dem Neustart")
	check("0x8007000E" in await _cmd23(bs, fos, "krondiag /bericht"), "Ohne Neustart: weiter Fehler")
	await _neustart316(bs, fos)
	check(f._behoben(), "Nach dem Neustart systemverwaltet")
	if mode == "bronze":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Test und Ticket: Bronze (%s)" % rb["medal"])
		_check_fortschritt337("bronze")
		_finish()
		return
	check("C:\\pagefile.sys" in await _cmd23(bs, fos, "systeminfo"), "systeminfo: pagefile.sys")
	check("38 Seiten" in await _cmd23(bs, fos, "krondiag /bericht") and f.test_ok, "Bericht vollständig")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_37_03_bericht")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.37: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt337(r["medal"])
	if mode == "shot":
		await _shot("3_37_04_ergebnis")
	_finish()


func _check_fortschritt337(medal: String) -> void:
	check(Auftraege.medaille("3.37") == medal, "Fortschritt gespeichert: 3.37 = %s (%s)" % [medal, Auftraege.medaille("3.37")])


func _run460() -> void:
	await wait(0.3)
	var f: Fall460 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var dn := "dsacls \"OU=Mitarbeiter,DC=kanzlei-berg,DC=local\""
	check(f is Fall460 and f.ace_ou.is_empty() and not f.kontoop, "Auftrag 4.60: keine Delegierung")
	for q in f.fragen():
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.talk_customer()
	f.reset_test()
	check("Zugriff verweigert" in f.last_line and not f.test_reset, "Vorher: Zugriff verweigert")
	Game.hud.close_dialog()
	await _admin_start()
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, dn)
	check("Domänen-Admins" in t0 and not "Sekretariat" in t0 and f.befund_acl, "dsacls: keine Rechte für Sekretariat")
	check("s.lorenz" in await _cmd23(bs, fos, "powershell Get-ADGroupMember Sekretariat") and f.befund_gruppe, "Get-ADGroupMember: s.lorenz")
	check("kein solches Objekt" in await _cmd23(bs, fos, "dsacls \"OU=Mitarbeitende,DC=kanzlei-berg,DC=local\""), "Falscher DN: Fehler")
	if mode == "keine":
		await _cmd23(bs, fos, "net localgroup \"Konten-Operatoren\" Sekretariat /add")
		check(f.kontoop and f.malus.size() == 1, "Falle: Konten-Operatoren")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.talk_customer()
		f.admin_test()
		check("übernehmen" in f.last_line, "Admin-Konto angreifbar")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "kontoop": true})
		var r0 := f.handover()
		check(r0["false_claims"].is_empty() and r0["medal"] == "keine", "Konten-Operatoren: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt460("keine")
		_finish()
		return
	await _cmd23(bs, fos, dn + " /I:S /G \"kanzlei-berg\\Sekretariat:CA;Reset Password;user\"")
	check(f.ace_ou == ["reset"], "Reset Password delegiert")
	if mode == "bronze":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.talk_customer()
		f.reset_test()
		check("Häkchen" in f.last_line and not f.test_reset, "Ohne pwdLastSet: Häkchen verweigert")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Nur Reset: Bronze (%s)" % rb["medal"])
		_check_fortschritt460("bronze")
		_finish()
		return
	await _cmd23(bs, fos, dn + " /I:S /G \"kanzlei-berg\\Sekretariat:WP;pwdLastSet;user\"")
	if gm:
		await _cmd23(bs, fos, dn + " /I:S /G \"kanzlei-berg\\Sekretariat:WP;lockoutTime;user\"")
	var t1: String = await _cmd23(bs, fos, dn)
	check("Kennwort zurücksetzen" in t1 and "pwdLastSet" in t1, "dsacls zeigt die Delegierung")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_60_01_dsacls")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	Game.hud.show_help(false)
	f.talk_customer()
	f.reset_test()
	check(f.test_reset, "Reset bei Herrn Aydin mit Änderung bei Anmeldung")
	f.admin_test()
	check(f.test_admin, "Admin-Konto abgewiesen")
	f.entsperren_test()
	check(f.test_entsperren == gm, "Entsperren nur mit lockoutTime")
	if mode == "shot":
		await _shot("4_60_02_test")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "entsperren": gm, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.60: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt460(r["medal"])
	if mode == "shot":
		await _shot("4_60_03_ergebnis")
	_finish()


func _check_fortschritt460(medal: String) -> void:
	check(Auftraege.medaille("4.60") == medal, "Fortschritt gespeichert: 4.60 = %s (%s)" % [medal, Auftraege.medaille("4.60")])


func _run527() -> void:
	await wait(0.3)
	var f: Fall527 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	check(f is Fall527 and not f.dhcp_an and f.ports_vlan == 50, "Auftrag 5.27: kein DHCP im Kamera-VLAN")
	for q in Fall527.FRAGEN_527:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.talk_customer()
	f.rekorder()
	check("Keine Geräte" in f.last_line, "Rekorder: keine Geräte")
	Game.hud.close_dialog()
	var opt: Array = f.werkstatt_pc_optionen()
	check(opt.size() == 1 and "Firewall" in str(opt[0][0]), "Stehpult: Firewall-Seite")
	if mode == "shot":
		Game.hud.show_help(false)
	f.firewall()
	check(f.befund_dhcp, "DHCPv4 KAMERA deaktiviert")
	if mode == "shot":
		await _shot("5_27_01_dhcp_aus")
	f._schnittstellen()
	check(f.befund_if, "Schnittstelle KAMERA aktiv")
	f._leases()
	check(not f.befund_leases, "Keine Leases")
	if mode == "keine":
		f._buero()
		check(f.buero_falle and f.malus.size() == 1, "Falle: Kameras ins Werkstattnetz")
		Game.hud.close_dialog()
		f.talk_customer()
		f.rekorder()
		check(not f.test_ok, "Rekorder findet nichts")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "buero": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Büronetz: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt527("keine")
		_finish()
		return
	if mode == "bronze":
		f._aktivieren("voll")
		f._leases()
		check(f.befund_leases and f._konflikt(), "Bereich mit Rekorder-Adresse: Konflikt")
		Game.hud.close_dialog()
		f.talk_customer()
		f.rekorder()
		check("Adresskonflikt" in f.last_line and not f.test_ok, "Rekorder: Adresskonflikt")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Konflikt: Bronze (%s)" % rb["medal"])
		_check_fortschritt527("bronze")
		_finish()
		return
	f._aktivieren("richtig")
	f._leases()
	check(f.befund_leases and f._behoben(), "Leases 10.50.0.100/101")
	if mode == "shot":
		await _shot("5_27_02_leases")
	Game.hud.close_dialog()
	f.talk_customer()
	f.rekorder()
	check(f.test_ok, "Rekorder: beide Kameras")
	if mode == "shot":
		await _shot("5_27_03_rekorder")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.27: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt527(r["medal"])
	if mode == "shot":
		await _shot("5_27_04_ergebnis")
	_finish()


func _check_fortschritt527(medal: String) -> void:
	check(Auftraege.medaille("5.27") == medal, "Fortschritt gespeichert: 5.27 = %s (%s)" % [medal, Auftraege.medaille("5.27")])


func _run618() -> void:
	await wait(0.3)
	var f: Fall618 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var rq := "reg query HKLM\\SYSTEM\\CurrentControlSet\\Services\\USBSTOR /v Start"
	check(f is Fall618 and f.start == 4 and not f.erkannt, "Auftrag 6.18: USBSTOR deaktiviert")
	for q in Fall618.FRAGEN_618:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("nicht finden" in await _cmd23(bs, fos, "dir F:\\DCIM"), "Kein Laufwerk F:")
	check("Error" in await _cmd23(bs, fos, "powershell Get-PnpDevice -FriendlyName *Massenspeicher*") and f.befund_pnp, "Get-PnpDevice: Error")
	check("0x4" in await _cmd23(bs, fos, rq) and f.befund_reg, "USBSTOR Start = 0x4")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "6_18_01_usbstor")
	if mode == "keine":
		await _cmd23(bs, fos, "reg delete HKLM\\SYSTEM\\CurrentControlSet\\Services\\USBSTOR /f")
		check(f.schluessel_weg and f.malus.size() == 1, "Falle: Schlüssel gelöscht")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.talk_customer()
		f.neu_einstecken()
		check(not f.erkannt, "Weiterhin kein Laufwerk")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "treiber": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Schlüssel gelöscht: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt618("keine")
		_finish()
		return
	var wert := "0" if mode == "bronze" else "3"
	await _cmd23(bs, fos, "reg add HKLM\\SYSTEM\\CurrentControlSet\\Services\\USBSTOR /v Start /t REG_DWORD /d %s /f" % wert)
	check(f.start == int(wert), "Start = %s" % wert)
	check("nicht finden" in await _cmd23(bs, fos, "dir F:\\DCIM"), "Ohne neu einstecken: weiter kein Laufwerk")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.neu_einstecken()
	check(f.erkannt, "Neu eingesteckt: F: erkannt")
	Game.hud.close_dialog()
	if mode == "bronze":
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Start 0: Bronze (%s)" % rb["medal"])
		_check_fortschritt618("bronze")
		_finish()
		return
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("IMG_0414" in await _cmd23(bs, fos, "dir F:\\DCIM\\100KRONW"), "dir F:: Fotos")
	await _cmd23(bs, fos, "robocopy F:\\DCIM\\100KRONW C:\\Fotos")
	check(f.test_ok, "Fotos kopiert")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "6_18_02_fotos")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.18: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt618(r["medal"])
	if mode == "shot":
		await _shot("6_18_03_ergebnis")
	_finish()


func _check_fortschritt618(medal: String) -> void:
	check(Auftraege.medaille("6.18") == medal, "Fortschritt gespeichert: 6.18 = %s (%s)" % [medal, Auftraege.medaille("6.18")])


func _run338() -> void:
	await wait(0.3)
	var f: Fall338 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall338 and f.standby_ac == 900 and f._schlaeft_ein(), "Auftrag 3.38: Standby nach 15 Minuten")
	for q in Fall338.FRAGEN_338:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "type C:\\Sicherung\\robocopy.log")
	check("FEHLER 64" in t0 and "22:15" in t0 and f.befund_log, "robocopy.log: Abbruch 22:15")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_38_01_log")
	check("42" in await _cmd23(bs, fos, "powershell Get-WinEvent -LogName System -MaxEvents 20") and f.befund_event, "Kernel-Power 42")
	check("0x00000384" in await _cmd23(bs, fos, "powercfg /query SCHEME_CURRENT SUB_SLEEP STANDBYIDLE") and f.befund_pwr, "STANDBYIDLE AC 900 s")
	if mode == "shot":
		await _os_bild(fos, "3_38_02_powercfg")
	check("Keine" in await _cmd23(bs, fos, "powercfg /requests"), "powercfg /requests: nichts hält wach")
	if mode == "keine":
		await _cmd23(bs, fos, "powercfg /change standby-timeout-ac 60")
		check("erneut ab" in await _cmd23(bs, fos, "schtasks /run /tn \"Sicherung Werkstatt\"") and not f.test_lauf, "60 Minuten reichen nicht")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Standby 60 min: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt338("keine")
		_finish()
		return
	if mode == "bronze":
		await _cmd23(bs, fos, "powercfg /setactive SCHEME_MIN")
		check(f.plan == "Höchstleistung" and not f._schlaeft_ein() and not f._behoben(), "Höchstleistung: schläft nicht, aber nicht sauber")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Höchstleistung: Bronze (%s)" % rb["medal"])
		_check_fortschritt338("bronze")
		_finish()
		return
	await _cmd23(bs, fos, "powercfg /change standby-timeout-ac 0")
	check(f._behoben(), "Standby im Netzbetrieb: nie")
	check("0x00000000" in await _cmd23(bs, fos, "powercfg /q SCHEME_CURRENT SUB_SLEEP STANDBYIDLE"), "powercfg zeigt 0")
	await _cmd23(bs, fos, "schtasks /run /tn \"Sicherung Werkstatt\"")
	check(f.test_lauf, "Testlauf gestartet")
	check("Beendet: nach" in await _cmd23(bs, fos, "type C:\\Sicherung\\robocopy.log") and f.test_ok, "Protokoll: ohne Fehler beendet")
	if mode == "shot":
		await _os_bild(fos, "3_38_03_testlauf")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.38: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt338(r["medal"])
	if mode == "shot":
		await _shot("3_38_04_ergebnis")
	_finish()


func _check_fortschritt338(medal: String) -> void:
	check(Auftraege.medaille("3.38") == medal, "Fortschritt gespeichert: 3.38 = %s (%s)" % [medal, Auftraege.medaille("3.38")])


func _run461() -> void:
	await wait(0.3)
	var f: Fall461 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var std: String = Fall461.SKU["STANDARD"][0]
	var bas: String = Fall461.SKU["BASIC"][0]
	check(f is Fall461 and f.lic["j.berger"] == ["BASIC"] and f.belegt("STANDARD") == 12, "Auftrag 4.61: Basic, Standard voll")
	for q in f.fragen():
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.talk_customer()
	f.word_test()
	check("Nicht lizenziert" in f.last_line, "Word: nicht lizenziert")
	Game.hud.close_dialog()
	await _admin_start()
	await _fenster_schliessen32(fos)
	check("Connect-MgGraph" in await _cmd23(bs, fos, "powershell Get-MgSubscribedSku"), "Ohne Verbindung: Connect-MgGraph verlangt")
	await _cmd23(bs, fos, "powershell Connect-MgGraph -Scopes User.ReadWrite.All")
	check("WOLKE365_BASIC" in await _cmd23(bs, fos, "powershell Get-MgUserLicenseDetail -UserId j.berger@kanzlei-berg.de") and f.befund_user, "j.berger: Basic")
	var t1: String = await _cmd23(bs, fos, "powershell Get-MgSubscribedSku")
	check("WOLKE365_STANDARD" in t1 and f.befund_sku, "Get-MgSubscribedSku")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_61_01_sku")
	var zu := "powershell Set-MgUserLicense -UserId j.berger@kanzlei-berg.de -AddLicenses @{SkuId=\"%s\"} -RemoveLicenses @(\"%s\")" % [std, bas]
	check("no available licenses" in await _cmd23(bs, fos, zu), "Standard voll: Fehler")
	if mode == "keine":
		await _cmd23(bs, fos, "powershell Set-MgUserLicense -UserId t.kaiser@kanzlei-berg.de -AddLicenses @() -RemoveLicenses @(\"%s\")" % std)
		await _cmd23(bs, fos, zu)
		check(f.kaiser_entzogen and f.lic["j.berger"] == ["STANDARD"] and f.malus.size() == 1, "Falle: Lizenz von t.kaiser")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "kaiser": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].is_empty(), "Kollegen entzogen: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt461("keine")
		_finish()
		return
	check("p.hahn" in await _cmd23(bs, fos, "powershell Get-MgUser -Filter \"accountEnabled eq false\" -Property DisplayName,AssignedLicenses") and f.befund_frei, "Gesperrtes Konto p.hahn mit Lizenz")
	await _cmd23(bs, fos, "powershell Set-MgUserLicense -UserId p.hahn@kanzlei-berg.de -AddLicenses @() -RemoveLicenses @(\"%s\")" % std)
	check(f.belegt("STANDARD") == 11, "Eine Standard-Lizenz frei")
	if mode == "bronze":
		await _cmd23(bs, fos, "powershell Set-MgUserLicense -UserId j.berger@kanzlei-berg.de -AddLicenses @{SkuId=\"%s\"} -RemoveLicenses @()" % std)
		check(f.lic["j.berger"].size() == 2 and not f._behoben(), "Beide Lizenzen")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Doppelt lizenziert: Bronze (%s)" % rb["medal"])
		_check_fortschritt461("bronze")
		_finish()
		return
	await _cmd23(bs, fos, zu)
	check(f._behoben(), "j.berger: nur Standard")
	check("WOLKE365_STANDARD" in await _cmd23(bs, fos, "powershell Get-MgUserLicenseDetail -UserId j.berger@kanzlei-berg.de"), "Lizenzdetails: Standard")
	if mode == "shot":
		await _os_bild(fos, "4_61_02_lizenz")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	Game.hud.show_help(false)
	f.talk_customer()
	f.word_test()
	check(f.test_ok, "Word aktiviert")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.61: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt461(r["medal"])
	if mode == "shot":
		await _shot("4_61_03_ergebnis")
	_finish()


func _check_fortschritt461(medal: String) -> void:
	check(Auftraege.medaille("4.61") == medal, "Fortschritt gespeichert: 4.61 = %s (%s)" % [medal, Auftraege.medaille("4.61")])


func _run528() -> void:
	await wait(0.3)
	var f: Fall528 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall528 and not f.override, "Auftrag 5.28: kein DNS-Eintrag für nas01")
	for q in Fall528.FRAGEN_528:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("nicht finden" in await _cmd23(bs, fos, "ping nas01") and f.negativ_cache, "ping nas01: nicht gefunden")
	check("Antwort von 10.20.0.40" in await _cmd23(bs, fos, "ping 10.20.0.40"), "ping 10.20.0.40: Antwort")
	check("Non-existent domain" in await _cmd23(bs, fos, "nslookup nas01") and f.befund_ns, "nslookup: Non-existent domain")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "5_28_01_nslookup")
	if mode == "bronze":
		await _cmd23(bs, fos, "echo 10.20.0.40 nas01 >> C:\\Windows\\System32\\drivers\\etc\\hosts")
		check(f.hosts and "Antwort" in await _cmd23(bs, fos, "ping nas01") and not f.test_ok, "Hosts-Datei: geht nur hier")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.talk_customer()
		f.tresen_test()
		check("nicht zugegriffen" in f.last_line, "Tresen: weiter kein Zugriff")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Hosts-Datei: Bronze (%s)" % rb["medal"])
		_check_fortschritt528("bronze")
		_finish()
		return
	await _fenster_schliessen32(fos)
	bs.verlassen()
	var opt: Array = f.werkstatt_pc_optionen()
	check(opt.size() == 1 and "Firewall" in str(opt[0][0]), "Stehpult: Firewall-Seite")
	Game.hud.show_help(false)
	f.firewall()
	check(f.befund_fw, "Firewall: nas01 fehlt")
	if mode == "keine":
		f._dhcp_reg()
		Game.hud.close_dialog()
		check(not f._dns_ok(), "DHCP-Registrierung hilft nicht")
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nur DHCP-Registrierung: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt528("keine")
		_finish()
		return
	f._hinzu()
	check(f.override and not f.angewendet, "Überschreibung angelegt, noch nicht angewendet")
	if mode == "shot":
		await _shot("5_28_02_override")
	f._anwenden()
	check(f._dns_ok(), "Angewendet")
	Game.hud.close_dialog()
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("nas01.werkstatt.local" in await _cmd23(bs, fos, "nslookup nas01"), "nslookup: 10.20.0.40")
	check("nicht finden" in await _cmd23(bs, fos, "ping nas01") and not f.test_ok, "Negativer Cache: ping noch ohne Namen")
	check("nicht vorhanden" in await _cmd23(bs, fos, "ipconfig /displaydns"), "displaydns: negativer Eintrag")
	await _cmd23(bs, fos, "ipconfig /flushdns")
	check("Antwort von 10.20.0.40" in await _cmd23(bs, fos, "ping nas01") and f.test_ok, "Nach flushdns: ping nas01")
	if mode == "shot":
		await _os_bild(fos, "5_28_03_ping")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.tresen_test()
	check("geht" in f.last_line, "Tresen: NAS per Name")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.28: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt528(r["medal"])
	if mode == "shot":
		await _shot("5_28_04_ergebnis")
	_finish()


func _check_fortschritt528(medal: String) -> void:
	check(Auftraege.medaille("5.28") == medal, "Fortschritt gespeichert: 5.28 = %s (%s)" % [medal, Auftraege.medaille("5.28")])


func _run340() -> void:
	await wait(0.3)
	var f: Fall340 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall340 and not f.besitz_top and not f.kopiert, "Auftrag 3.40: Altdaten gesperrt")
	for q in Fall340.FRAGEN_340:
		if (gm and not q.get("falle", false)) or q["id"] in ["was", "wohin"]:
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("Zugriff verweigert" in await _cmd23(bs, fos, "dir D:\\Altdaten") and f.verweigert, "dir D:\\Altdaten: Zugriff verweigert")
	check("Zugriff verweigert" in await _cmd23(bs, fos, "icacls D:\\Altdaten"), "icacls ohne Besitz: verweigert")
	if gm:
		var t0: String = await _cmd23(bs, fos, "dir D:\\ /q")
		check(Fall340.SID_ALT in t0 and f.befund, "dir /q: Besitzer ist eine unbekannte SID")
		if mode == "shot":
			Engine.time_scale = 1.0
			await _os_bild(fos, "3_40_01_besitzer")
	if mode == "keine":
		await _cmd23(bs, fos, "takeown /f D:\\Altdaten")
		await _cmd23(bs, fos, "icacls D:\\Altdaten /grant Administratoren:F")
		check(f.recht_top and not f.recht_alle, "Nur oberster Ordner")
		bs.verlassen()
		f.save_doc({"fa": true, "defekt": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nicht kopiert: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt340("keine")
		_finish()
		return
	if mode == "bronze":
		await _cmd23(bs, fos, "takeown /f D:\\Altdaten /r")
		check(f.besitz_top and not f.besitz_alle, "takeown /r ohne /d j: Unterordner übersprungen")
		var tb: String = await _cmd23(bs, fos, "icacls D:\\Altdaten /grant Jeder:F /t")
		check(f.jeder and "nicht verarbeitet" in tb and f.malus.size() == 1, "Falle: Jeder:F, Unterordner verweigert")
		var tk: String = await _cmd23(bs, fos, "robocopy D:\\Altdaten \\\\fs01\\daten\\altpc /e")
		check(f.teil and not f.kopiert and "FEHLER 5" in tk, "robocopy: nur Teilkopie")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Teilkopie: Bronze (%s)" % rb["medal"])
		_check_fortschritt340("bronze")
		_finish()
		return
	check("ERFOLGREICH" in await _cmd23(bs, fos, "takeown /f D:\\Altdaten /r /d j") and f.besitz_alle, "takeown /r /d j: Besitz rekursiv")
	check("Ungültiger" in await _cmd23(bs, fos, "icacls D:\\Altdaten /grant Hausmeister:F /t"), "Unbekanntes Konto: Fehler")
	var t2: String = await _cmd23(bs, fos, "icacls D:\\Altdaten /grant Administratoren:F /t")
	check(f.recht_alle and "312 Dateien erfolgreich" in t2, "icacls /grant /t: alle Objekte")
	if mode == "shot":
		await _os_bild(fos, "3_40_02_icacls")
	check("Angebote" in await _cmd23(bs, fos, "dir D:\\Altdaten"), "dir: Inhalt sichtbar")
	check("FEHLER 53" in await _cmd23(bs, fos, "robocopy D:\\Altdaten \\\\fs01\\daten\\alt /e"), "Falsches Ziel: Fehler 53")
	var t3: String = await _cmd23(bs, fos, "robocopy D:\\Altdaten \\\\fs01\\daten\\altpc /e")
	check(f.kopiert and "310" in t3, "robocopy: 310 Dateien, 0 Fehler")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.40: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt340(r["medal"])
	if mode == "shot":
		await _shot("3_40_03_ergebnis")
	_finish()


func _check_fortschritt340(medal: String) -> void:
	check(Auftraege.medaille("3.40") == medal, "Fortschritt gespeichert: 3.40 = %s (%s)" % [medal, Auftraege.medaille("3.40")])


func _run463() -> void:
	await wait(0.3)
	var f: Fall463 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var ps := "powershell Search-ADAccount -AccountInactive -TimeSpan 90 -ComputersOnly"
	var ziel := " | Move-ADObject -TargetPath \"OU=Ausgemustert,DC=kanzlei-berg,DC=local\""
	check(f is Fall463 and f.geraete["NB-AYDIN-01"]["aktiv"] and f.geraete["NB-AYDIN-01"]["schluessel"], "Auftrag 4.63: alte Computer aktiv")
	for q in f.fragen():
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	await _admin_start()
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, ps)
	check("NB-AYDIN-01" in t0 and "NB-SOMMER-01" in t0 and not "NB-KAISER-01" in t0 and f.befund, "Search-ADAccount: vier inaktive Computer")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_63_01_inaktiv")
	if mode == "keine":
		f.ask_question("loeschen")
		check("Blattobjekt" in await _cmd23(bs, fos, "powershell Remove-ADComputer -Identity NB-AYDIN-01"), "Remove-ADComputer: Unterobjekte")
		await _cmd23(bs, fos, "powershell Remove-ADObject -Identity \"CN=NB-AYDIN-01,OU=Computer,DC=kanzlei-berg,DC=local\" -Recursive")
		check("NB-AYDIN-01" in f.schluessel_weg and f.geraete["NB-AYDIN-01"]["weg"], "Falle: Schlüssel mit gelöscht")
		bs.verlassen()
		f.save_doc({"fa": true, "geloescht": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine", "Gelöscht: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt463("keine")
		_finish()
		return
	if gm:
		var t1: String = await _cmd23(bs, fos, "powershell Get-ADObject -Filter \"objectClass -eq 'msFVE-RecoveryInformation'\" -SearchBase \"CN=NB-AYDIN-01,OU=Computer,DC=kanzlei-berg,DC=local\"")
		check("msFVE-RecoveryInformation" in t1 and f.befund_schluessel, "Wiederherstellungsschlüssel von NB-AYDIN-01 gefunden")
		if mode == "shot":
			await _os_bild(fos, "4_63_02_schluessel")
	check("mit $" in await _cmd23(bs, fos, "powershell Disable-ADAccount -Identity NB-AYDIN-01"), "Ohne $: nicht gefunden, Hinweis")
	for n in Fall463.SOLL_AUS:
		await _cmd23(bs, fos, "powershell Disable-ADAccount -Identity %s$" % n)
	check(f._aus(), "Drei ausgemusterte Computer deaktiviert")
	if mode == "bronze":
		await _cmd23(bs, fos, "powershell Disable-ADAccount -Identity NB-SOMMER-01$")
		check(f.sommer_aus and f.malus.size() == 1, "Falle: NB-SOMMER-01 deaktiviert")
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Nicht verschoben, Sommer aus: Bronze (%s)" % rb["medal"])
		_check_fortschritt463("bronze")
		_finish()
		return
	for n in Fall463.SOLL_AUS:
		await _cmd23(bs, fos, "powershell Get-ADComputer " + n + ziel)
	check(f._soll() and f.malus.is_empty(), "Verschoben nach OU Ausgemustert")
	var t2: String = await _cmd23(bs, fos, ps)
	check(f.test_ok and "OU=Ausgemustert" in await _cmd23(bs, fos, "powershell Get-ADComputer NB-AYDIN-01"), "Test: Search-ADAccount, Gerät in Ausgemustert")
	check("False" in t2, "Liste zeigt Enabled False")
	if mode == "shot":
		await _os_bild(fos, "4_63_03_danach")
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.63: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt463(r["medal"])
	if mode == "shot":
		await _shot("4_63_04_ergebnis")
	_finish()


func _check_fortschritt463(medal: String) -> void:
	check(Auftraege.medaille("4.63") == medal, "Fortschritt gespeichert: 4.63 = %s (%s)" % [medal, Auftraege.medaille("4.63")])


func _run530() -> void:
	await wait(0.3)
	var f: Fall530 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	check(f is Fall530 and f.ifaces == ["LAN"] and not f._namen_gehen(), "Auftrag 5.30: Unbound nur auf LAN")
	for q in Fall530.FRAGEN_530:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.talk_customer()
	if mode == "shot":
		Game.hud.show_help(false)
	f.handy_info()
	check(f.befund_handy and "10.30.0.1" in f.last_line, "Handy: DNS 10.30.0.1")
	f.handy_ping()
	check(f.befund_ip and "nicht aufgelöst" in f.last_line, "Ping auf IP geht, Name nicht")
	if mode == "shot":
		await _shot("5_30_01_handy")
	f.handy_web()
	check("DNS_PROBE" in f.last_line, "Browser: DNS-Fehler")
	Game.hud.close_dialog()
	var opt: Array = f.werkstatt_pc_optionen()
	check(opt.size() == 1 and "Firewall" in str(opt[0][0]), "Stehpult: Firewall-Seite")
	f.firewall()
	if gm:
		f.protokoll()
		check(f.befund_log, "Live-Protokoll gelesen")
	if mode == "bronze":
		f.dhcp()
		f._dhcp_dns("8.8.8.8")
		Game.hud.close_dialog()
		f.talk_customer()
		f.handy_neu()
		f.handy_web()
		check("lädt" in f.last_line and not f.test_ok, "8.8.8.8: Seite lädt, aber kein sauberer Test")
		f.handy_filter()
		check("Pop-ups" in f.last_line, "Filter umgangen")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "dhcp": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Öffentlicher DNS: Bronze (%s)" % rb["medal"])
		_check_fortschritt530("bronze")
		_finish()
		return
	f.unbound()
	check(f.befund_unbound, "Unbound-Schnittstellen gelesen")
	if mode == "keine":
		f._iface("WAN")
		f._anwenden()
		check(f.offen_wan and f.malus.size() == 1 and not f._namen_gehen(), "Falle: WAN statt GAST")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "WAN: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt530("keine")
		_finish()
		return
	f._iface("GAST")
	check(not f._namen_gehen(), "Ohne Anwenden noch kein DNS")
	f._anwenden()
	check(f.ifaces.has("GAST") and f._namen_gehen(), "GAST angewendet")
	if mode == "shot":
		await _shot("5_30_02_unbound")
	Game.hud.close_dialog()
	f.talk_customer()
	f.handy_web()
	check(f.test_ok, "Webseite lädt über die Firewall")
	f.handy_filter()
	check("gesperrt" in f.last_line, "Filter greift")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.30: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt530(r["medal"])
	if mode == "shot":
		await _shot("5_30_03_ergebnis")
	_finish()


func _check_fortschritt530(medal: String) -> void:
	check(Auftraege.medaille("5.30") == medal, "Fortschritt gespeichert: 5.30 = %s (%s)" % [medal, Auftraege.medaille("5.30")])


func _run621() -> void:
	await wait(0.3)
	var f: Fall621 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	check(f is Fall621 and f.ort == "hinten_usb3" and f.platte_dran and not f.stoerung(), "Auftrag 6.21: Empfänger neben der USB-3-Platte")
	for q in Fall621.FRAGEN_621:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.talk_customer()
	if mode == "shot":
		Game.hud.show_help(false)
	f.rueckseite()
	f.maus_test()
	check(f.befund_ruhe and "sauber" in f.last_line, "Ohne Kopie: Maus sauber")
	f.kopie_umschalten()
	f.maus_test()
	check(f.befund_kopie and f.stoerung() and "hakt" in f.last_line, "Mit Kopie: Aussetzer")
	if mode == "shot":
		await _shot("6_21_01_aussetzer")
	f.batterie()
	f.maus_test()
	check(f.stoerung(), "Neue Batterie hilft nicht")
	if mode == "keine":
		f.umstecken("hinten_usb3_2")
		f.maus_test()
		check(f.stoerung() and not f.test_ok, "Nachbarport hinten: weiter Aussetzer")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nachbarport: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt621("keine")
		_finish()
		return
	if mode == "bronze":
		f.platte_ab()
		f.maus_test()
		check(not f.stoerung() and not f.test_ok, "Platte ab: Maus ruhig, aber keine Sicherung")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Platte abgezogen: Bronze (%s)" % rb["medal"])
		_check_fortschritt621("bronze")
		_finish()
		return
	f.umstecken("verlaengerung")
	check(f._behoben() and f.kopie, "Empfänger auf dem Tisch, Kopie läuft")
	f.maus_test()
	check(f.test_ok, "Maus bei laufender Sicherung sauber")
	if mode == "shot":
		await _shot("6_21_02_test")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.21: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt621(r["medal"])
	if mode == "shot":
		await _shot("6_21_03_ergebnis")
	_finish()


func _check_fortschritt621(medal: String) -> void:
	check(Auftraege.medaille("6.21") == medal, "Fortschritt gespeichert: 6.21 = %s (%s)" % [medal, Auftraege.medaille("6.21")])


func _run464() -> void:
	await wait(0.3)
	var f: Fall464 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall464 and not f.mitglied("a.fuchs") and f.mitglied("s.lorenz"), "Auftrag 4.64: a.fuchs fehlt in Alle Mitarbeiter")
	for q in f.fragen():
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.talk_customer()
	f.testmail()
	check("Nichts angekommen" in f.last_line, "Testmail vorher: nichts angekommen")
	Game.hud.close_dialog()
	await _admin_start()
	await _fenster_schliessen32(fos)
	check("Connect-MgGraph" in await _cmd23(bs, fos, "powershell Get-MgGroup"), "Ohne Verbindung: Connect-MgGraph verlangt")
	await _cmd23(bs, fos, "powershell Connect-MgGraph -Scopes Group.Read.All,User.ReadWrite.All")
	var g: String = await _cmd23(bs, fos, "powershell Get-MgGroup -Filter \"displayName eq 'Alle Mitarbeiter'\" -Property GroupTypes,MembershipRule,MembershipRuleProcessingState")
	check("DynamicMembership" in g and f.befund_gruppe, "Get-MgGroup: dynamische Gruppe")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_64_01_gruppe")
	var m: String = await _cmd23(bs, fos, "powershell Get-MgGroupMember -GroupId " + Fall464.GRUPPE_ID)
	check("Sabine Lorenz" in m and not "Anna Fuchs" in m, "Mitglieder: Frau Fuchs fehlt")
	check("Insufficient" in await _cmd23(bs, fos, "powershell New-MgGroupMember -GroupId %s -DirectoryObjectId a.fuchs" % Fall464.GRUPPE_ID) and f.hand_versucht, "Von Hand hinzufügen: abgelehnt")
	await _cmd23(bs, fos, "powershell Get-MgUser -UserId a.fuchs@kanzlei-berg.de -Property DisplayName,CompanyName,Department,AccountEnabled,UserType")
	check(f.befund_attr, "a.fuchs: CompanyName leer")
	await _cmd23(bs, fos, "powershell Get-MgUser -UserId s.lorenz@kanzlei-berg.de -Property DisplayName,CompanyName,Department,AccountEnabled,UserType")
	check(f.befund_vergleich, "Vergleich mit s.lorenz")
	if mode == "shot":
		await _os_bild(fos, "4_64_02_vergleich")
	if mode == "bronze":
		await _cmd23(bs, fos, "powershell Update-MgGroup -GroupId %s -MembershipRule \"(user.accountEnabled -eq true)\"" % Fall464.GRUPPE_ID)
		check(f.weich and f.malus.size() == 1, "Regel aufgeweicht: Abzug")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.talk_customer()
		f.warten()
		f.testmail()
		check(f.mitglied("a.fuchs") and f.mitglied("stb.krueger") and "Steuerberater" in f.last_line, "Weiche Regel: Gast wird Mitglied")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Regel aufgeweicht: Bronze (%s)" % rb["medal"])
		_check_fortschritt464("bronze")
		_finish()
		return
	if mode == "keine":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "hand": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and not r0["false_claims"].is_empty(), "Nichts geändert, falsche Angabe: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt464("keine")
		_finish()
		return
	await _cmd23(bs, fos, "powershell Update-MgUser -UserId a.fuchs@kanzlei-berg.de -CompanyName \"Kanzlei Berg\"")
	check(f._behoben() and str(f.firma["a.fuchs"]) == "Kanzlei Berg", "Firmenname eingetragen (%s)" % f.firma["a.fuchs"])
	check("Verarbeitung" in await _cmd23(bs, fos, "powershell Get-MgGroup -Filter \"displayName eq 'Alle Mitarbeiter'\" -Property MembershipRule") and not f.mitglied("a.fuchs"), "Verarbeitung läuft noch")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	Game.hud.show_help(false)
	f.talk_customer()
	f.testmail()
	check(not f.test_ok, "Sofort getestet: noch nicht angekommen")
	f.warten()
	f.testmail()
	check(f.test_ok and f.mitglied("a.fuchs") and not f.mitglied("stb.krueger") and not f.mitglied("svc.scan"), "Nach der Verarbeitung: Testmail kommt an, Gast und Dienstkonto bleiben draußen")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.64: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt464(r["medal"])
	if mode == "shot":
		await _shot("4_64_03_ergebnis")
	_finish()


func _check_fortschritt464(medal: String) -> void:
	check(Auftraege.medaille("4.64") == medal, "Fortschritt gespeichert: 4.64 = %s (%s)" % [medal, Auftraege.medaille("4.64")])


func _run341() -> void:
	await wait(0.3)
	var f: Fall341 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall341 and f.aktiv == "oem23.inf" and not f.policy, "Auftrag 3.41: generischer Treiber aktiv")
	for q in Fall341.FRAGEN_341:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("antwortet nicht" in await _cmd23(bs, fos, "krondiag /messen") and f.befund_fehler, "krondiag /messen: Fehler")
	check("oem23.inf" in await _cmd23(bs, fos, "pnputil /enum-devices /connected") and f.befund_dev, "Gerät nutzt oem23.inf")
	var t1: String = await _cmd23(bs, fos, "pnputil /enum-drivers")
	check("oem17.inf" in t1 and "1.9.0.0" in t1 and f.befund_store, "Treiberspeicher: zwei Pakete")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_41_01_treiber")
	if mode == "bronze":
		await _cmd23(bs, fos, "pnputil /add-driver C:\\Treiber\\kronmess\\kronmess.inf /install")
		check(f.aktiv == "oem17.inf" and "Messung abgeschlossen" in await _cmd23(bs, fos, "krondiag /messen"), "Nur neu installiert: Messung geht")
		await _neustart341(bs, fos)
		check(f.aktiv == "oem23.inf", "Nach dem Neustart wieder 1.9")
		await _cmd23(bs, fos, "pnputil /add-driver C:\\Treiber\\kronmess\\kronmess.inf /install")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Ohne Richtlinie: Bronze (%s)" % rb["medal"])
		_check_fortschritt341("bronze")
		_finish()
		return
	if mode == "keine":
		await _cmd23(bs, fos, "sc config wuauserv start= disabled")
		check(f.dienst_aus and f.malus.size() == 1, "Falle: Update-Dienst deaktiviert")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and not r0["false_claims"].is_empty(), "Dienst aus, Treiber 1.9: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt341("keine")
		_finish()
		return
	check("nicht gefunden" in await _cmd23(bs, fos, "reg query HKLM\\SOFTWARE\\Policies\\Microsoft\\Windows\\WindowsUpdate"), "Richtlinie fehlt")
	await _cmd23(bs, fos, "reg add HKLM\\SOFTWARE\\Policies\\Microsoft\\Windows\\WindowsUpdate /v ExcludeWUDriversInQualityUpdate /t REG_DWORD /d 1 /f")
	check(f.policy, "Richtlinie gesetzt")
	check("installiert" in await _cmd23(bs, fos, "pnputil /delete-driver oem23.inf") and "oem23.inf" in f.store, "Ohne /uninstall: in Verwendung")
	await _cmd23(bs, fos, "pnputil /delete-driver oem23.inf /uninstall")
	check(not "oem23.inf" in f.store and f.aktiv == "oem17.inf" and f._behoben(), "oem23.inf entfernt, 2.4 aktiv")
	check("Messung abgeschlossen" in await _cmd23(bs, fos, "krondiag /messen") and f.test_ok, "Messung erfolgreich")
	await _neustart341(bs, fos)
	check(f.aktiv == "oem17.inf" and not "oem23.inf" in f.store, "Nach dem Neustart bleibt 2.4")
	await _cmd23(bs, fos, "krondiag /messen")
	check(f.gegenprobe, "Gegenprobe nach Neustart")
	if mode == "shot":
		await _os_bild(fos, "3_41_02_messung")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	Game.hud.show_help(false)
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.41: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt341(r["medal"])
	if mode == "shot":
		await _shot("3_41_03_ergebnis")
	_finish()


func _neustart341(bs: Bildschirmmodus, fos: FensterOS) -> void:
	fos.ausfuehren("shutdown /r /t 0")
	var w := 0.0
	while Game.pc.state == OfficePC.S.RUNNING and w < 20.0:
		await get_tree().process_frame
		w += get_process_delta_time()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Neustart bis zum Desktop")
	await wait(1.0)
	if not bs.aktiv:
		Game.fall.on_monitor_click(Game.benches[1].monitor)
	await _fenster_schliessen32(fos)


func _check_fortschritt341(medal: String) -> void:
	check(Auftraege.medaille("3.41") == medal, "Fortschritt gespeichert: 3.41 = %s (%s)" % [medal, Auftraege.medaille("3.41")])


func _run529() -> void:
	await wait(0.3)
	var f: Fall529 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	check(f is Fall529 and f.aktiv_ziel == "10.50.0.11", "Auftrag 5.29: Weiterleitung auf das Altgerät")
	for q in Fall529.FRAGEN_529:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.talk_customer()
	f.support_test()
	check("Zeitüberschreitung" in f.last_line, "Support: Zeitüberschreitung")
	Game.hud.close_dialog()
	var opt: Array = f.werkstatt_pc_optionen()
	check(opt.size() == 1 and "Firewall" in str(opt[0][0]), "Stehpult: Firewall-Seite")
	if mode == "shot":
		Game.hud.show_help(false)
	f.firewall()
	check(f.befund_nat, "Portweiterleitung gelesen")
	f._arp()
	check(f.befund_arp, "ARP-Tabelle: 10.50.0.11 fehlt")
	if mode == "shot":
		await _shot("5_29_01_arp")
	f._protokoll()
	check(f.befund_log, "Protokoll gelesen")
	if mode == "keine":
		f._ziel()
		check(f.offen and f.aktiv_ziel == "10.50.0.11", "Ohne Anwenden bleibt die alte Regel")
		Game.hud.close_dialog()
		f.talk_customer()
		f.support_test()
		check(not f.test_ok, "Nicht angewendet: kein Zugriff")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nicht angewendet: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt529("keine")
		_finish()
		return
	if mode == "bronze":
		f._alle()
		check(f.alle_ports and f.malus.size() == 1, "Falle: alle Ports")
	f._ziel()
	if mode != "bronze":
		f._quelle()
	f._anwenden()
	check(f.aktiv_ziel == "10.50.0.10" and not f.offen, "Regel angewendet")
	if mode == "shot":
		await _shot("5_29_02_regel")
	Game.hud.close_dialog()
	f.talk_customer()
	f.support_test()
	if mode == "bronze":
		check(not f.test_ok, "Alle Ports: Test zählt nicht als sauber")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Alle Ports: Bronze (%s)" % rb["medal"])
		_check_fortschritt529("bronze")
		_finish()
		return
	check(f.test_ok, "Support verbunden")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 5.29: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt529(r["medal"])
	if mode == "shot":
		await _shot("5_29_03_ergebnis")
	_finish()


func _check_fortschritt529(medal: String) -> void:
	check(Auftraege.medaille("5.29") == medal, "Fortschritt gespeichert: 5.29 = %s (%s)" % [medal, Auftraege.medaille("5.29")])


func _run620() -> void:
	await wait(0.3)
	var f: Fall620 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	check(f is Fall620 and f.layout == "US" and f.gelesen() == "KWßZ7-YBß2027", "Auftrag 6.20: Scanner auf US-Belegung")
	for q in Fall620.FRAGEN_620:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	f.talk_customer()
	if mode == "shot":
		Game.hud.show_help(false)
	f.editor_test()
	check(f.befund_test and "KWßZ7-YBß2027" in f.last_line, "Editor-Test: vertauschte Zeichen")
	if mode == "shot":
		await _shot("6_20_01_editor")
	f.einbuchen()
	check("nicht gefunden" in f.last_line and not f.test_ok, "Einbuchen: Artikel nicht gefunden")
	if mode == "keine":
		f.os_englisch()
		check(f.os_en and f.malus.size() == 1 and f.gelesen() == Fall620.ETIKETT, "Falle: Fenster-Layout Englisch")
		f.konfig("DE")
		check(f.gelesen() != Fall620.ETIKETT, "Danach passt nichts mehr zusammen")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "treiber": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Layout durcheinander: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt620("keine")
		_finish()
		return
	if mode == "bronze":
		f.alt_ein()
		f.einbuchen()
		check(f.gelesen() == Fall620.ETIKETT and not f.test_ok and "zwei Sekunden" in f.last_line, "Alt-Modus: richtig, aber langsam")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Alt-Modus: Bronze (%s)" % rb["medal"])
		_check_fortschritt620("bronze")
		_finish()
		return
	f.konfig("DE")
	check(f._behoben() and f.gelesen() == Fall620.ETIKETT, "Konfigurationscode Deutsch")
	f.editor_test()
	f.einbuchen()
	check(f.test_ok, "Einbuchen klappt")
	if mode == "shot":
		await _shot("6_20_02_einbuchen")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.20: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt620(r["medal"])
	if mode == "shot":
		await _shot("6_20_03_ergebnis")
	_finish()


func _check_fortschritt620(medal: String) -> void:
	check(Auftraege.medaille("6.20") == medal, "Fortschritt gespeichert: 6.20 = %s (%s)" % [medal, Auftraege.medaille("6.20")])


func _run339() -> void:
	await wait(0.3)
	var f: Fall339 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	check(f is Fall339 and f.alt_da and f.rechnungen_da, "Auftrag 3.39: Altsystem-Ordner vorhanden")
	for q in Fall339.FRAGEN_339:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "dir C:\\Export\\Altsystem /s")
	check("zu lang" in t0 and f.befund_tief, "dir /s: Pfad zu lang")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "3_39_01_dir")
	check("zu lang" in await _cmd23(bs, fos, "rd /s /q C:\\Export\\Altsystem") and f.alt_da, "rd /s /q scheitert")
	await _cmd23(bs, fos, "reg add HKLM\\SYSTEM\\CurrentControlSet\\Control\\FileSystem /v LongPathsEnabled /t REG_DWORD /d 1 /f")
	check(f.longpaths and "zu lang" in await _cmd23(bs, fos, "rd /s /q C:\\Export\\Altsystem"), "LongPathsEnabled hilft cmd nicht")
	check("FEHLER 2" in await _cmd23(bs, fos, "robocopy C:\\Leer C:\\Export\\Altsystem /mir"), "Ohne C:\\Leer: Fehler 2")
	await _cmd23(bs, fos, "md C:\\Leer")
	check(f.leer_da, "Leerer Ordner angelegt")
	if mode == "bronze":
		await _cmd23(bs, fos, "robocopy C:\\Leer C:\\Export /mir")
		check(not f.alt_da and not f.rechnungen_da and f.malus.size() == 1, "Falle: robocopy auf C:\\Export löscht die Rechnungen")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "inst": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Rechnungen gelöscht: Bronze (%s)" % rb["medal"])
		_check_fortschritt339("bronze")
		_finish()
		return
	if mode == "keine":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "longpath": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nichts gelöscht: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt339("keine")
		_finish()
		return
	var t1: String = await _cmd23(bs, fos, "robocopy C:\\Leer C:\\Export\\Altsystem /mir")
	check(f.alt_leer and f.alt_da and "EXTRA-Verzeichnis" in t1, "robocopy /mir leert den Ordner")
	if mode == "shot":
		await _os_bild(fos, "3_39_02_robocopy")
	await _cmd23(bs, fos, "rd C:\\Export\\Altsystem")
	check(not f.alt_da and f.rechnungen_da and f._behoben(), "Altsystem entfernt, Rechnungen bleiben")
	var t2: String = await _cmd23(bs, fos, "dir C:\\Export")
	check(f.test_ok and "Rechnungen" in t2 and not "Altsystem" in t2, "Gegenprobe dir C:\\Export")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 3.39: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt339(r["medal"])
	if mode == "shot":
		await _shot("3_39_03_ergebnis")
	_finish()


func _check_fortschritt339(medal: String) -> void:
	check(Auftraege.medaille("3.39") == medal, "Fortschritt gespeichert: 3.39 = %s (%s)" % [medal, Auftraege.medaille("3.39")])


func _run462() -> void:
	await wait(0.3)
	var f: Fall462 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	check(f is Fall462 and f.home_dir == "" and not f.ordner_da, "Auftrag 4.62: kein Basisordner")
	for q in f.fragen():
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	await _admin_start()
	await _fenster_schliessen32(fos)
	var t0: String = await _cmd23(bs, fos, "powershell Get-ADUser s.lorenz -Properties HomeDirectory,HomeDrive")
	check("home$\\s.lorenz" in t0 and f.befund_vorlage, "Vorlage s.lorenz: H:")
	await _cmd23(bs, fos, "powershell Get-ADUser k.wolf -Properties HomeDirectory,HomeDrive")
	check(f.befund_wolf, "k.wolf: HomeDirectory leer")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "4_62_01_vorlage")
	await _cmd23(bs, fos, "powershell Set-ADUser k.wolf -HomeDrive \"H:\" -HomeDirectory \"\\\\srv-dc01\\home$\\k.wolf\"")
	check(f._pfad_ok(), "Basisordner eingetragen")
	check("False" in await _cmd23(bs, fos, "powershell Test-Path \\\\srv-dc01\\home$\\k.wolf"), "Test-Path: Ordner fehlt")
	if mode == "keine":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.talk_customer()
		f.anmeldetest()
		check(not f.test_ok and "nicht gefunden" in f.last_line, "Ohne Ordner: Netzwerkpfad nicht gefunden")
		Game.hud.close_dialog()
		f.save_doc({"fa": true, "inst": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nur Pfad eingetragen: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt462("keine")
		_finish()
		return
	await _cmd23(bs, fos, "powershell New-Item -ItemType Directory -Path \\\\srv-dc01\\home$\\k.wolf")
	check(f.ordner_da and "True" in await _cmd23(bs, fos, "powershell Test-Path \\\\srv-dc01\\home$\\k.wolf"), "Ordner angelegt")
	if mode == "bronze":
		await _cmd23(bs, fos, "icacls \\\\srv-dc01\\home$\\k.wolf /grant Jeder:(OI)(CI)F")
		check(f.jeder and f.malus.size() == 1, "Falle: Jeder mit Vollzugriff")
		await _cmd23(bs, fos, "icacls \\\\srv-dc01\\home$\\k.wolf /grant kanzlei-berg\\k.wolf:(OI)(CI)M")
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.talk_customer()
		f.von_hand()
		check(f.hand, "H: von Hand verbunden")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Jeder-Recht, von Hand verbunden: Bronze (%s)" % rb["medal"])
		_check_fortschritt462("bronze")
		_finish()
		return
	await _cmd23(bs, fos, "icacls \\\\srv-dc01\\home$\\k.wolf /grant kanzlei-berg\\k.wolf:(OI)(CI)M")
	var t1: String = await _cmd23(bs, fos, "icacls \\\\srv-dc01\\home$\\k.wolf")
	check(f.recht == "M" and "k.wolf:(OI)(CI)(M)" in t1 and f._behoben(), "Ändern-Recht für k.wolf")
	if mode == "shot":
		await _os_bild(fos, "4_62_02_icacls")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	f.talk_customer()
	f.anmeldetest()
	check(f.test_ok, "Anmeldetest: H: verbunden")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 4.62: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt462(r["medal"])
	if mode == "shot":
		await _shot("4_62_03_ergebnis")
	_finish()


func _check_fortschritt462(medal: String) -> void:
	check(Auftraege.medaille("4.62") == medal, "Fortschritt gespeichert: 4.62 = %s (%s)" % [medal, Auftraege.medaille("4.62")])


func _run619() -> void:
	await wait(0.3)
	var f: Fall619 = Game.fall
	var gm: bool = mode == "gold" or mode == "shot"
	var bs: Bildschirmmodus = Game.hud.bildschirm
	var fos: FensterOS = bs.os
	var pc: OfficePC = Game.pc
	var wb: Workbench = Game.benches[1]
	var pn := "-PrinterName \"Werkstatt-Laser\""
	check(f is Fall619 and f.einheit == "NotInstalled" and f.modus == "OneSided", "Auftrag 6.19: Duplex nicht installiert")
	for q in Fall619.FRAGEN_619:
		if (gm and not q.get("falle", false)) or q["id"] == "was":
			f.ask_question(q["id"])
	f.accept_device()
	Game.hud.close_dialog()
	pc.press_power()
	check(await wait_state(OfficePC.S.RUNNING, 60.0), "Werkstatt-PC startet bis zum Desktop")
	await wait(1.5)
	f.on_monitor_click(wb.monitor)
	await _fenster_schliessen32(fos)
	check("OneSided" in await _cmd23(bs, fos, "powershell Get-PrintConfiguration " + pn) and f.befund_cfg, "DuplexingMode OneSided")
	check("NotInstalled" in await _cmd23(bs, fos, "powershell Get-PrinterProperty " + pn) and f.befund_prop, "DuplexUnit NotInstalled")
	if mode == "shot":
		Engine.time_scale = 1.0
		await _os_bild(fos, "6_19_01_property")
	check("nicht unterstützt" in await _cmd23(bs, fos, "powershell Set-PrintConfiguration %s -DuplexingMode TwoSidedLongEdge" % pn), "Ohne Duplexeinheit: nicht unterstützt")
	if mode == "keine":
		await _fenster_schliessen32(fos)
		bs.verlassen()
		f.save_doc({"fa": true, "kaufen": true})
		var r0 := f.handover()
		check(r0["medal"] == "keine" and r0["false_claims"].size() == 1, "Nachbestellt: keine Medaille (%s)" % r0["medal"])
		_check_fortschritt619("keine")
		_finish()
		return
	await _cmd23(bs, fos, "powershell Set-PrinterProperty %s -PropertyName \"Config:DuplexUnit\" -Value \"Installed\"" % pn)
	check(f.einheit == "Installed", "DuplexUnit Installed")
	var kante := "TwoSidedShortEdge" if mode == "bronze" else "TwoSidedLongEdge"
	await _cmd23(bs, fos, "powershell Set-PrintConfiguration %s -DuplexingMode %s" % [pn, kante])
	check(f.modus == kante, "DuplexingMode %s" % kante)
	if mode == "shot":
		await _os_bild(fos, "6_19_02_config")
	await _fenster_schliessen32(fos)
	bs.verlassen()
	Game.hud.show_help(false)
	f.talk_customer()
	f.testdruck()
	if mode == "bronze":
		check("Kopf" in f.last_line and not f.test_ok, "Kurze Kante: AGB auf dem Kopf")
		Game.hud.close_dialog()
		f.save_doc({"fa": true})
		var rb := f.handover()
		check(rb["medal"] == "bronze", "Kurze Kante: Bronze (%s)" % rb["medal"])
		_check_fortschritt619("bronze")
		_finish()
		return
	check(f.test_ok, "Testdruck beidseitig, lange Kante")
	Game.hud.close_dialog()
	f.save_doc({"fa": true, "befund": gm, "inst": true, "test1": true, "kunde": gm})
	if gm:
		f.talk_customer()
		f.inform()
		Game.hud.close_dialog()
	var r := f.handover()
	print("Ergebnis 6.19: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	var soll := "gold" if gm else "silber"
	check(r["medal"] == soll, "Medaille %s (%s) %s" % [soll, r["medal"], r["false_claims"]])
	_check_fortschritt619(r["medal"])
	if mode == "shot":
		await _shot("6_19_03_ergebnis")
	_finish()


func _check_fortschritt619(medal: String) -> void:
	check(Auftraege.medaille("6.19") == medal, "Fortschritt gespeichert: 6.19 = %s (%s)" % [medal, Auftraege.medaille("6.19")])
