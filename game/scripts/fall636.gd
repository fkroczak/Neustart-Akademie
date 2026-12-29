class_name Fall636
extends FallAdmin
## Auftrag 6.36: „Videotermin: ‚Kamera wird von einer anderen App verwendet‘“ – Am Werkstatt-PC hängen die Webcam
## und die Dokumentenkamera DK-10 für Lieferscheine. Das Scanprogramm KronScan startet bei der Anmeldung im Infobereich
## und hat seit dem letzten Update als Kamera „Kronwerk Webcam“ statt der DK-10 eingestellt. Es hält die Webcam belegt,
## die Besprechungs-App meldet 0xA00F4243. Methode: Testanruf (Fehler), Einstellungen > Datenschutz > Kamera über den
## Werkstatt-PC („Wird gerade verwendet: KronScan“), Task-Manager (kronscan.exe), KronScan > Einstellungen: Kamera auf
## Dokumentenkamera DK-10; Testanruf und Lieferschein-Scan. Notlösung: KronScan beenden (nach der nächsten Anmeldung
## wieder belegt, Bronze). Falle: Kameratreiber deinstallieren (−5, kommt beim Neustart wieder). Fangfrage: neue Webcam.
## Fehlerbild: per-kamera-belegt. Koordinaten: Werkstatt-PC WB2.
const FRAGEN_636 := [
	{"id": "was", "frage": "Was zeigt die Besprechungs-App?",
		"antwort": "Statt meinem Bild steht da: „Kamera wird von einer anderen App verwendet. 0xA00F4243“. Mikrofon geht.",
		"notiz": "Fehler 0xA00F4243, Kamera belegt."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit gestern. Vorher ging es. Gestern kam ein Update für KronScan, unser Lieferschein-Programm.",
		"notiz": "Seit dem KronScan-Update."},
	{"id": "scan", "frage": "Womit fotografiert KronScan die Lieferscheine?",
		"antwort": "Mit der Dokumentenkamera auf dem Schwanenhals, der DK-10. Die brauchen wir den ganzen Tag.",
		"notiz": "KronScan soll die DK-10 nutzen und muss laufen."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Die Webcam ist wohl kaputt, ich bestelle eine neue.",
		"antwort": "In der Kamera-App von Fenster geht sie doch, wenn KronScan zu ist. Hat Jonas probiert.",
		"notiz": "Falle: Webcam ist in Ordnung."},
]

const ZEILEN_636 := [
	{"id": "fa", "text": "Auftrag: Webcam im Videotermin „wird von einer anderen App verwendet“"},
	{"id": "befund", "text": "Befund: KronScan hält seit dem Update die Webcam statt der Dokumentenkamera DK-10"},
	{"id": "neu", "text": "Neue Webcam eingebaut"},
	{"id": "inst", "text": "KronScan auf Dokumentenkamera DK-10 umgestellt, Webcam frei"},
	{"id": "test1", "text": "Test: Testanruf mit Bild, Lieferschein über die DK-10 gescannt"},
	{"id": "kunde", "text": "Meister informiert: nach KronScan-Updates die Kamera prüfen"},
]

var kronscan_kamera := "webcam"
var laeuft := true
var autostart := true
var treiber_weg := false
var befund_anruf := false
var befund_datenschutz := false
var befund_app := false
var test_anruf := false
var test_scan := false
var test_ok := false


func _init() -> void:
	last_line = "Ich habe gleich einen Videotermin, und die Kamera sagt, sie wird schon benutzt. Von wem denn? Kannst du nachsehen?"


func auftrag_id() -> String:
	return "6.36"


func titel() -> String:
	return "Auftrag 6.36: „Videotermin: ‚Kamera wird von einer anderen App verwendet‘“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_636


func ticket_zeilen() -> Array:
	return ZEILEN_636


func ticket_nr() -> String:
	return "#20261225-636"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat heute Nachmittag einen Videotermin mit einem Lieferanten.", "farbe": Color(0.25, 0.35, 0.3)}


func domaene_bauen() -> Kundendomaene:
	return null


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	ad_geoeffnet_flag = true
	var b: Workbench = Game.benches[1]
	pc_on_bench = true
	bench = b
	Game.bench = b
	Game.strip = b.duct
	pc.global_position = b.pc_spot()
	pc.rotation.y = b.global_rotation.y
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	b.duct.sockets[0].try_insert(c13.cable.other(c13))
	b.duct.sockets[1].try_insert(b.cables["mpower"].plug_a)
	pc.port("dp").try_insert(b.cables["dp"].plug_a)
	b.monitor.port_by_type("dp").try_insert(b.cables["dp"].plug_b)
	pc.port("usb2_1").try_insert(b.cables["kbd"].plug_a)
	pc.port("usb2_2").try_insert(b.cables["mouse"].plug_a)
	var patch: Cable = b.spawn_patch(null)
	pc.port("rj45").try_insert(patch.plug_a)
	b.duct.jacks[0].try_insert(patch.plug_b)
	_werkstatt_rangieren()


func werkstatt_pc_optionen() -> Array:
	return [["Einstellungen > Datenschutz > Kamera", datenschutz], ["Task-Manager > Prozesse", task_manager], ["Geräte-Manager > Kameras", geraete]]


func webcam_frei() -> bool:
	return treiber_weg == false and (not laeuft or kronscan_kamera != "webcam")


func datenschutz() -> void:
	Game.add_time(15, "sicht")
	var t := "Datenschutz und Sicherheit > Kamera\n\nKamerazugriff: Ein\nApps den Zugriff auf die Kamera erlauben: Ein\n\nZuletzt verwendet:\n"
	if laeuft and kronscan_kamera == "webcam":
		t += "  KronScan – wird gerade verwendet (Kronwerk Webcam)\n  Besprechungen – heute 13:58 (Zugriff fehlgeschlagen)"
		if not befund_datenschutz:
			befund_datenschutz = true
			log_event("Datenschutz: KronScan verwendet die Webcam")
	else:
		t += "  Besprechungen – heute\n  KronScan – %s" % ("verwendet Dokumentenkamera DK-10" if laeuft else "nicht aktiv")
	Game.hud.show_dialog("Werkstatt-PC", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Einstellungen")


func task_manager() -> void:
	Game.add_time(15, "sicht")
	var t := "Task-Manager > Prozesse\n\nexplorer.exe       Windows-Explorer\nbesprechungen.exe  Besprechungen\n"
	if laeuft:
		t += "kronscan.exe       KronScan (Infobereich)\n"
	t += "\nAutostart-Apps: KronScan %s" % ("Aktiviert" if autostart else "Deaktiviert")
	var opts: Array = []
	if laeuft:
		opts.append(["kronscan.exe: Task beenden", _beenden])
	if autostart:
		opts.append(["Autostart KronScan deaktivieren", _autostart_aus])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Task-Manager")


func _beenden() -> void:
	Game.add_time(5, "sicht")
	laeuft = false
	test_ok = false
	log_event("KronScan beendet")
	task_manager()


func _autostart_aus() -> void:
	Game.add_time(5, "sicht")
	autostart = false
	log_event("Autostart KronScan aus")
	task_manager()


func geraete() -> void:
	Game.add_time(15, "sicht")
	var t := "Geräte-Manager > Kameras\n\n%s\nDokumentenkamera DK-10" % ("(Kronwerk Webcam deinstalliert)" if treiber_weg else "Kronwerk Webcam")
	var opts: Array = []
	if not treiber_weg:
		opts.append(["Kronwerk Webcam: Gerät deinstallieren", _treiber_weg])
	opts.append(["Nach geänderter Hardware suchen", _scan_hw])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Geräte-Manager")


func _treiber_weg() -> void:
	Game.add_time(20, "sicht")
	treiber_weg = true
	malus.append([-5, "Kameratreiber deinstalliert – das Problem liegt nicht am Treiber, die Kamera ist erst einmal ganz weg."])
	log_event("Webcam deinstalliert (Falle)")
	geraete()


func _scan_hw() -> void:
	Game.add_time(20, "sicht")
	treiber_weg = false
	geraete()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testanruf in der Besprechungs-App", testanruf])
	opts.append(["KronScan öffnen > Einstellungen > Kamera", app])
	opts.append(["Lieferschein mit KronScan scannen", scan])
	opts.append(["Ab- und wieder anmelden", anmelden])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testanruf() -> void:
	Game.add_time(60, "sicht")
	if treiber_weg:
		last_line = "Besprechungen: „Keine Kamera gefunden.“"
	elif not webcam_frei():
		last_line = "Besprechungen: „Kamera wird von einer anderen App verwendet. 0xA00F4243“."
		if not befund_anruf:
			befund_anruf = true
			log_event("Testanruf: Kamera belegt")
	else:
		last_line = "Testanruf: Bild da, scharf, Ton gut."
		test_anruf = true
		_test_pruefen()
	talk_customer()


func app() -> void:
	Game.add_time(20, "sicht")
	laeuft = true
	if not befund_app:
		befund_app = true
		log_event("KronScan: Kamera %s" % kronscan_kamera)
	var t := "KronScan > Einstellungen > Kamera\n\nAufnahmegerät: %s\n(Update 4.2: Standard auf erste gefundene Kamera gesetzt)" % ("Kronwerk Webcam" if kronscan_kamera == "webcam" else "Dokumentenkamera DK-10")
	var opts: Array = []
	if kronscan_kamera == "webcam":
		opts.append(["Aufnahmegerät: Dokumentenkamera DK-10", _dk10])
	opts.append(["Zurück", talk_customer])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "KronScan")


func _dk10() -> void:
	Game.add_time(10, "sicht")
	kronscan_kamera = "dk10"
	test_ok = false
	log_event("KronScan: Dokumentenkamera DK-10")
	app()


func scan() -> void:
	Game.add_time(40, "sicht")
	laeuft = true
	if kronscan_kamera == "dk10":
		last_line = "KronScan: Lieferschein 0815 von oben aufgenommen, scharf, gespeichert."
		test_scan = true
		_test_pruefen()
	else:
		last_line = "KronScan zeigt dein Gesicht von vorn statt des Lieferscheins. Und die Webcam ist wieder belegt."
	talk_customer()


func anmelden() -> void:
	Game.add_time(60, "sicht")
	laeuft = autostart
	test_ok = false
	test_anruf = false
	test_scan = false
	last_line = "Neu angemeldet. " + ("KronScan sitzt wieder im Infobereich." if autostart else "KronScan startet nicht mehr automatisch.")
	log_event("Neu angemeldet")
	talk_customer()


func _test_pruefen() -> void:
	if _behoben() and test_anruf and test_scan and not test_ok:
		test_ok = true
		log_event("Test: Anruf mit Bild, Scan über DK-10")


func informieren_text() -> String:
	return "Meister informieren (KronScan auf die DK-10)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Das Update hat also die Kamera verstellt. Gut, dass beides gleichzeitig geht."
	log_event("Meister informiert (Kamera)")
	talk_customer()


func _behoben() -> bool:
	return kronscan_kamera == "dk10" and not treiber_weg


func _ursache_bekannt() -> bool:
	return befund_anruf and befund_datenschutz and befund_app


func admin_ziel() -> String:
	if not befund_anruf:
		return "Gespräch: Testanruf"
	if not befund_datenschutz:
		return "Werkstatt-PC: Datenschutz > Kamera (wer verwendet sie?)"
	if not _behoben():
		return "Gespräch: KronScan > Einstellungen > Kamera auf DK-10"
	if not test_ok:
		return "Gespräch: Testanruf und Lieferschein-Scan"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_datenschutz:
		return "Eine Kamera kann nur eine App gleichzeitig benutzen. Fenster zeigt unter Datenschutz > Kamera, wer sie gerade hat."
	return "KronScan soll die Dokumentenkamera benutzen, nicht die Webcam. Umstellen statt beenden, dann beides testen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return _behoben()
		"test1":
			return test_ok
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false) and doc.get("test1", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = webcam_frei()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("scan") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Webcam im Videotermin frei"],
		[_behoben(), "KronScan nutzt die DK-10, beide Kameras gleichzeitig nutzbar"],
		[test_ok, "Funktionstest: Testanruf und Lieferschein-Scan"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Fehler, Kameranutzung und KronScan-Einstellung belegt"],
		[asked.has("scan"), "Bedarf der Dokumentenkamera geklärt"],
		[informed, "Meister informiert"],
		[in_time, "Innerhalb der Richtzeit (%s / %s)" % [mmss(game_time), mmss(richtzeit())]],
	]
	var points: int = {"gold": 100, "silber": 75, "bronze": 50, "keine": 0}[medal]
	for q in fragen():
		if asked.has(q["id"]) and not q.get("falle", false):
			points += 2
	for m in malus:
		points += m[0]
	var aw := int(ceil(game_time / (AW_MINUTEN * 60.0)))
	return {"medal": medal, "criteria": crit, "false_claims": false_claims, "points": points,
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": 0, "time": game_time}


func _idealer_weg() -> String:
	var s := "Fragen: was (0xA00F4243), seit wann (KronScan-Update), womit scannt KronScan (DK-10, läuft den ganzen Tag). Webcam ist nicht kaputt. "
	s += "Testanruf, Datenschutz > Kamera (KronScan verwendet die Webcam), KronScan > Einstellungen > Kamera: Dokumentenkamera DK-10. "
	s += "Nicht nur beenden (nach der Anmeldung wieder belegt), Treiber nicht deinstallieren. Testanruf und Lieferschein-Scan, Ticket, Meister informieren."
	return s
