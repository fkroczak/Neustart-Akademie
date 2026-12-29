class_name Fall639
extends FallAdmin
## Auftrag 6.39: „Gespräche kommen aus den Lautsprechern statt aus dem Headset“ – Am Werkstatt-PC: Standardgerät
## Wiedergabe = Lautsprecher (für Musik und Videos gewollt), Standardkommunikationsgerät = USB-Headset. Die
## Besprechungs-App „KronMeet“ ist nach dem Update auf „Standardgerät“ gestellt und nimmt deshalb Lautsprecher und
## Webcam-Mikrofon. Methode: Sound-Einstellungen und KronMeet-Audio über werkstatt_pc_optionen vergleichen, in KronMeet
## Lautsprecher und Mikrofon auf „Standardkommunikationsgerät“ (oder Headset) stellen, Testanruf im Gespräch, Musik
## prüfen. Notlösung: Headset als Standardgerät für alles (Musik im Headset, Bronze). Falle: Lautsprecher deaktivieren
## (−5). Fehlerbild: per-audio-kommunikation.
const FRAGEN_639 := [
	{"id": "was", "frage": "Was passiert bei einem Anruf genau?",
		"antwort": "Der Kunde ist aus den Lautsprechern zu hören, die ganze Werkstatt hört mit. Und er versteht mich schlecht.",
		"notiz": "Ton aus Lautsprechern, Mikro schlecht."},
	{"id": "musik", "frage": "Wo soll Musik oder ein Erklärvideo laufen?",
		"antwort": "Über die Lautsprecher, wie bisher. Nur Gespräche sollen ins Headset.",
		"notiz": "Musik Lautsprecher, Gespräche Headset."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit gestern, da hat sich KronMeet aktualisiert.",
		"notiz": "Seit dem KronMeet-Update."},
	# Fangfrage
	{"id": "kaputt", "falle": true, "frage": "Das Headset ist kaputt, ich bestelle ein neues.",
		"antwort": "Im Sound-Fenster schlägt der Pegel doch aus, wenn ich reinspreche.",
		"notiz": "Falle: Headset funktioniert."},
]

const ZEILEN_639 := [
	{"id": "fa", "text": "Auftrag: Gespräche kommen aus den Lautsprechern"},
	{"id": "befund", "text": "Befund: KronMeet nutzt „Standardgerät“ (Lautsprecher, Webcam-Mikro), Headset ist Kommunikationsgerät"},
	{"id": "kaputt", "text": "Headset ersetzt"},
	{"id": "inst", "text": "KronMeet: Lautsprecher und Mikrofon auf Standardkommunikationsgerät (Headset)"},
	{"id": "test1", "text": "Test: Testanruf im Headset, Musik über Lautsprecher"},
	{"id": "kunde", "text": "Meister informiert: nach App-Updates Audio-Einstellung prüfen"},
]

var app_aus := "standard"
var app_mic := "standard"
var win_standard := "lautsprecher"
var lautsprecher_aus := false
var befund_sound := false
var befund_app := false
var test_ok := false


func _init() -> void:
	last_line = "Seit gestern kommen meine Kundengespräche aus den Lautsprechern, obwohl das Headset dran ist. Kannst du das richten?"


func auftrag_id() -> String:
	return "6.39"


func titel() -> String:
	return "Auftrag 6.39: „Gespräche kommen aus den Lautsprechern statt aus dem Headset“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_639


func ticket_zeilen() -> Array:
	return ZEILEN_639


func ticket_nr() -> String:
	return "#20261225-639"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder telefoniert über KronMeet mit Kunden.", "farbe": Color(0.25, 0.35, 0.3)}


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


const NAMEN := {"standard": "Standardgerät", "komm": "Standardkommunikationsgerät", "headset": "Headset (USB)", "lautsprecher": "Lautsprecher (Onboard)", "webcam": "Mikrofon (Webcam)"}


func werkstatt_pc_optionen() -> Array:
	return [["Sound-Einstellungen (mmsys.cpl)", sound], ["KronMeet > Einstellungen > Audio", app_audio]]


## Wohin geht der Ton eines Anrufs / der Musik, woher kommt das Mikro?
func anruf_ausgabe() -> String:
	match app_aus:
		"standard":
			return win_standard if not (win_standard == "lautsprecher" and lautsprecher_aus) else "headset"
		"komm", "headset":
			return "headset"
	return "lautsprecher"


func anruf_mic() -> String:
	match app_mic:
		"standard":
			return "webcam"
	return "headset"


func musik() -> String:
	if lautsprecher_aus:
		return "aus"
	return win_standard


func sound() -> void:
	Game.add_time(15, "sicht")
	befund_sound = true
	log_event("Sound-Einstellungen gelesen")
	var t := "Sound · Wiedergabe\n\nLautsprecher (Onboard)   %s\nHeadset (USB)            %s\n\nAufnahme\n\nMikrofon (Webcam)        Standardgerät\nHeadset (USB)            Standardkommunikationsgerät" % [
		"deaktiviert" if lautsprecher_aus else ("Standardgerät" if win_standard == "lautsprecher" else "Bereit"),
		"Standardgerät und -kommunikationsgerät" if win_standard == "headset" else "Standardkommunikationsgerät"]
	var opts: Array = []
	if win_standard != "headset":
		opts.append(["Headset (USB): Als Standardgerät festlegen", _win_headset])
	else:
		opts.append(["Lautsprecher (Onboard): Als Standardgerät festlegen", _win_lautsprecher])
	if not lautsprecher_aus:
		opts.append(["Lautsprecher (Onboard): Deaktivieren", _lautsprecher_deaktivieren])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Sound")


func _win_headset() -> void:
	Game.add_time(10, "sicht")
	win_standard = "headset"
	test_ok = false
	log_event("Headset als Standardgerät für alles")
	sound()


func _win_lautsprecher() -> void:
	Game.add_time(10, "sicht")
	win_standard = "lautsprecher"
	test_ok = false
	sound()


func _lautsprecher_deaktivieren() -> void:
	Game.add_time(10, "sicht")
	lautsprecher_aus = true
	test_ok = false
	malus.append([-5, "Lautsprecher deaktiviert – Musik und Videos haben jetzt gar keinen Ton mehr."])
	log_event("Lautsprecher deaktiviert (Falle)")
	sound()


func app_audio() -> void:
	Game.add_time(15, "sicht")
	befund_app = true
	log_event("KronMeet-Audio gelesen: %s / %s" % [app_aus, app_mic])
	var t := "KronMeet · Einstellungen · Audio\n\nLautsprecher: %s\nMikrofon:     %s" % [NAMEN[app_aus], NAMEN[app_mic]]
	var opts: Array = []
	for k in ["standard", "komm", "headset"]:
		if app_aus != k:
			opts.append(["Lautsprecher: %s" % NAMEN[k], _app_setzen.bind("aus", k)])
	for k in ["standard", "komm", "headset"]:
		if app_mic != k:
			opts.append(["Mikrofon: %s" % NAMEN[k], _app_setzen.bind("mic", k)])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "KronMeet")


func _app_setzen(was: String, k: String) -> void:
	Game.add_time(10, "sicht")
	if was == "aus":
		app_aus = k
	else:
		app_mic = k
	test_ok = false
	log_event("KronMeet %s: %s" % [was, k])
	app_audio()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testanruf in KronMeet und danach ein Erklärvideo abspielen", testanruf])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testanruf() -> void:
	Game.add_time(90, "fragen")
	var a := "Anruf: Ton aus %s, Mikrofon %s." % ["dem Headset" if anruf_ausgabe() == "headset" else "den Lautsprechern", "klar (Headset)" if anruf_mic() == "headset" else "hallig (Webcam)"]
	var m: String = {"lautsprecher": " Video: über die Lautsprecher.", "headset": " Video: nur im Headset – die Kollegen hören nichts mit.", "aus": " Video: kein Ton."}[musik()]
	last_line = a + m
	if _behoben() and not test_ok:
		test_ok = true
		log_event("Testanruf im Headset, Video über Lautsprecher")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (KronMeet nutzt das Kommunikationsgerät)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Kommunikationsgerät – merke ich mir. Nach dem nächsten Update schaue ich zuerst in KronMeet."
	log_event("Meister informiert (Audio)")
	talk_customer()


func _behoben() -> bool:
	return anruf_ausgabe() == "headset" and anruf_mic() == "headset" and musik() == "lautsprecher"


func _ursache_bekannt() -> bool:
	return befund_sound and befund_app


func admin_ziel() -> String:
	if not befund_sound:
		return "Werkstatt-PC: Sound-Einstellungen"
	if not befund_app:
		return "Werkstatt-PC: KronMeet > Audio"
	if not _behoben():
		return "KronMeet: Lautsprecher und Mikrofon auf Standardkommunikationsgerät"
	if not test_ok:
		return "Gespräch: Testanruf"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_app:
		return "Fenster kennt zwei Standards: Standardgerät und Standardkommunikationsgerät. Welches nimmt KronMeet?"
	return "Musik soll auf die Lautsprecher. Also nicht das Windows-Standardgerät ändern, sondern KronMeet aufs Kommunikationsgerät stellen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"kaputt":
			return false
		"inst":
			return app_aus != "standard" and app_mic != "standard" and _behoben()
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
	var bronze: bool = anruf_ausgabe() == "headset"
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("musik") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Anrufe im Headset"],
		[_behoben(), "Headset für Gespräche, Musik über Lautsprecher"],
		[test_ok, "Funktionstest: Anruf und Video"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Windows- und App-Einstellung verglichen"],
		[asked.has("musik"), "Wunsch für Musik erfragt"],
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
	var s := "Fragen: was (Ton aus Lautsprechern), Musik (Lautsprecher), seit (KronMeet-Update). Headset ist nicht defekt. "
	s += "Sound-Einstellungen: Lautsprecher = Standardgerät, Headset = Standardkommunikationsgerät. KronMeet: beide auf „Standardgerät“ – "
	s += "Lautsprecher und Mikrofon auf Standardkommunikationsgerät stellen. Windows-Standard nicht ändern, Lautsprecher nicht deaktivieren. "
	s += "Testanruf und Video, Ticket, Meister informieren."
	return s
