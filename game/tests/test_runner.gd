extends Node
## Automatischer Durchlauf von Auftrag 1.1 ohne Spielereingaben.
## Start: godot --headless --path game -- --test=gold   (oder silber, bronze, keine, shot, menu)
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
	if mode == "menu":
		fails = menu_fails
		_menu_test.call_deferred()
		return
	Auftraege.zuruecksetzen()
	_run.call_deferred()


func wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func wait_state(s: int, timeout := 30.0) -> bool:
	var t := 0.0
	while Game.pc.state != s and t < timeout:
		await wait(0.1)
		t += 0.1
	return Game.pc.state == s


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
	await wait(1.0)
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
	check(absf(ab.y - Workbench.TOP) < 0.05, "Abgelegter Stecker liegt auf der Werkbank (y = %.2f)" % ab.y)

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
	await wait(0.6)
	check(m2.swiveled, "Monitor am Arm geschwenkt")
	m2.swivel()
	await wait(0.6)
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
	bs.taste(KEY_META, true)
	check(bs.menue_offen, "Windows-Taste öffnet das Startmenü")
	bs.taste(KEY_ESCAPE, true)
	bs.taste(KEY_ESCAPE, false)
	check(not bs.menue_offen and bs.aktiv, "Kurzes Esc geht an das OS: Startmenü zu, Modus bleibt")
	bs.taste(KEY_ESCAPE, true)
	await wait(1.3)
	bs.taste(KEY_ESCAPE, false)
	check(not bs.aktiv and not Game.hud.is_modal(), "Esc 1 s halten: aufgestanden, Spieltasten wieder aktiv")
	f.on_monitor_click(m2)
	bs.taste(KEY_META, true)
	bs.taste(KEY_DOWN, true)
	bs.taste(KEY_UP, true)
	bs.taste(KEY_ENTER, true)
	check(await wait_state(OfficePC.S.OFF), "Start 1: per Tastatur heruntergefahren")
	check(not bs.menue_offen, "Startmenü nach dem Herunterfahren geschlossen")
	bs.verlassen()
	kab["kbd"].plug_a.pull_out(null)
	check(not pc.has_keyboard(), "Tastatur abgezogen")
	bs.taste(KEY_META, true)
	check(not bs.menue_offen, "Ohne Tastatur keine Tastenanschläge")
	pc.port("usb2_1").try_insert(kab["kbd"].plug_a)
	_peripherie_test(wb)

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
		_finish()
		return

	f.carry_pc()
	check(f.carrying and pc.port("hdmi").plug == null, "Aufnehmen zieht Kabel an der Werkbank ab")
	f.place_pc(wb)
	await wait(0.5)
	f.save_doc({"fa": true, "sicht": true, "inst": true, "schalter": true, "test1": true, "test2": mode == "gold", "kunde": true})
	f.inform()
	var r := f.handover()
	print("Ergebnis: ", r["medal"], "  Zeit ", Fall1.mmss(r["time"]), "  Punkte ", r["points"])
	check(r["medal"] == ("gold" if mode == "gold" else "silber"), "Medaille %s (%s)" % [mode, r["medal"]])
	_check_fortschritt(r["medal"])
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
			Einstellungen.maus = 1.0
			Einstellungen.laden()
			check(is_equal_approx(Einstellungen.maus, 1.7) and Einstellungen.lautstaerke == 40, "Einstellungen gespeichert und geladen")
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
			check(m.start_buttons["1.2"].disabled and m.start_buttons["1.2"].text == "Bald", "1.2 frei, aber noch nicht spielbar")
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
			await _shot("12b_tagesauftraege")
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
	await wait(1.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join("16_bildschirmmodus.png"))
	print("Screenshot 16_bildschirmmodus")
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
	check(Game.hud.dialog_panel.visible and Game.hud.dialog_buttons.get_child_count() == 4, "Shop-Dialog mit drei Sets und Schließen")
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
	shop.oeffnen()
	await wait(1.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join("25_shop.png"))
	print("Screenshot 25_shop")
	Game.hud.close_dialog()
