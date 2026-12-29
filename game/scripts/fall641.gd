class_name Fall641
extends FallAdmin
## Auftrag 6.41: „Unterschrift auf dem Touchmonitor landet auf dem anderen Bildschirm“ – Am Werkstatt-PC hängt neben
## dem Hauptmonitor ein Touchmonitor, auf dem Kunden das Annahmeprotokoll unterschreiben. Nach dem Umstecken der Kabel
## ordnet Fenster die Toucheingabe dem Hauptbildschirm zu: Tippt man auf den Touchmonitor, springt der Zeiger auf
## Monitor 1. Methode über werkstatt_pc_optionen: Geräte-Manager (HID-konformer Touchscreen in Ordnung), Anzeige
## (Identifizieren: 1 = Hauptmonitor, 2 = Touch), Tablet-PC-Einstellungen > Einrichten > Toucheingabe: die Meldung mit
## Enter auf Monitor 2 weiterschalten und dort tippen; Unterschrift im Gespräch. Notlösung: Touchmonitor zum
## Hauptbildschirm machen (Bronze, Ticketsystem zeigt zum Kunden). Falle: „Kalibrieren“ bei falscher Zuordnung
## (Versatz, −5), Treiber-Neuinstallation als Fangfrage. Fehlerbild: per-touch-zuordnung.
const FRAGEN_641 := [
	{"id": "was", "frage": "Was passiert, wenn der Kunde unterschreibt?",
		"antwort": "Die Linie erscheint nicht auf seinem Bildschirm, sondern bei mir auf dem großen Monitor – mitten im Ticketsystem.",
		"notiz": "Touch wirkt auf Monitor 1."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit Jonas gestern die Kabel neu gesteckt hat, damit der Tisch ordentlicher aussieht.",
		"notiz": "Seit Umstecken der Kabel."},
	{"id": "haupt", "frage": "Welcher Bildschirm soll der Hauptbildschirm bleiben?",
		"antwort": "Natürlich meiner. Auf dem Touchmonitor soll nur das Protokoll stehen, der zeigt zum Kunden.",
		"notiz": "Monitor 1 bleibt Hauptbildschirm."},
	# Fangfrage
	{"id": "treiber", "falle": true, "frage": "Der Touch-Treiber ist kaputt, ich installiere ihn neu.",
		"antwort": "Aber der Touch geht doch – nur am falschen Bildschirm.",
		"notiz": "Falle: Treiber ist in Ordnung."},
]

const ZEILEN_641 := [
	{"id": "fa", "text": "Auftrag: Touchmonitor am Annahmeplatz wirkt auf den falschen Bildschirm"},
	{"id": "befund", "text": "Befund: Toucheingabe dem Hauptbildschirm (1) zugeordnet, Touchscreen-Gerät in Ordnung"},
	{"id": "treiber", "text": "Touchscreen-Treiber neu installiert"},
	{"id": "inst", "text": "Tablet-PC-Einstellungen: Toucheingabe Monitor 2 zugeordnet"},
	{"id": "test1", "text": "Test: Unterschrift erscheint auf dem Touchmonitor, Hauptmonitor unverändert"},
	{"id": "kunde", "text": "Meister informiert: nach dem Umstecken Zuordnung prüfen"},
]

var zuordnung := 1
var haupt := 1
var kalib_falsch := false
var befund_geraet := false
var befund_anzeige := false
var test_ok := false


func _init() -> void:
	last_line = "Wenn der Kunde auf dem Touchmonitor unterschreibt, malt er mir quer durchs Ticketsystem. Kannst du das richten?"


func auftrag_id() -> String:
	return "6.41"


func titel() -> String:
	return "Auftrag 6.41: „Unterschrift auf dem Touchmonitor landet auf dem anderen Bildschirm“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_641


func ticket_zeilen() -> Array:
	return ZEILEN_641


func ticket_nr() -> String:
	return "#20261225-641"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder nimmt am Werkstatt-PC Geräte an.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Geräte-Manager: Eingabegeräte (HID)", geraete], ["Anzeige: Identifizieren", anzeige], ["Systemsteuerung: Tablet-PC-Einstellungen", tablet]]


func geraete() -> void:
	Game.add_time(15, "sicht")
	befund_geraet = true
	log_event("Geräte-Manager: Touchscreen in Ordnung")
	Game.hud.show_dialog("Werkstatt-PC", "Geräte-Manager · Eingabegeräte (Human Interface Devices)\n\nHID-konformer Touchscreen – Dieses Gerät funktioniert einwandfrei.\nUSB-Eingabegerät (Touch-Controller, angeschlossen an USB 3)\nHID-Tastatur, HID-konforme Maus",
		[["Schließen", func(): Game.hud.close_dialog()]], "", "Geräte-Manager")


func anzeige() -> void:
	Game.add_time(15, "sicht")
	befund_anzeige = true
	log_event("Anzeige identifiziert")
	var t := "Anzeige · Identifizieren\n\nGroße Ziffer auf dem 27-Zoll-Monitor: %d\nGroße Ziffer auf dem Touchmonitor (zum Kunden): %d\n\nHauptanzeige: Monitor %d" % [1, 2, haupt]
	var opts: Array = []
	if haupt == 1:
		opts.append(["Monitor 2 (Touch) als Hauptanzeige festlegen", _haupt2])
	else:
		opts.append(["Monitor 1 wieder als Hauptanzeige festlegen", _haupt1])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Anzeige")


func _haupt2() -> void:
	Game.add_time(20, "sicht")
	haupt = 2
	test_ok = false
	log_event("Touchmonitor als Hauptanzeige (Notlösung)")
	anzeige()


func _haupt1() -> void:
	Game.add_time(20, "sicht")
	haupt = 1
	test_ok = false
	log_event("Monitor 1 wieder Hauptanzeige")
	anzeige()


func tablet() -> void:
	Game.add_time(15, "sicht")
	var t := "Tablet-PC-Einstellungen · Anzeige\n\nBildschirmkonfiguration: Stift- und Toucheingabebildschirme konfigurieren\n[Einrichten …]\n\nAnzeigeoptionen: [Kalibrieren …] [Zurücksetzen …]"
	if kalib_falsch:
		t += "\n\nKalibrierungsdaten: benutzerdefiniert"
	var opts: Array = []
	opts.append(["Einrichten … > Toucheingabe", _einrichten])
	opts.append(["Kalibrieren …", _kalibrieren])
	if kalib_falsch:
		opts.append(["Zurücksetzen … (Kalibrierung)", _zuruecksetzen])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Tablet-PC-Einstellungen")


func _einrichten() -> void:
	Game.add_time(10, "sicht")
	var t := "Auf dem 27-Zoll-Monitor (Monitor 1) erscheint weiß hinterlegt:\n\n„Tippen Sie mit einem einzelnen Finger auf diesen Bildschirm, um ihn als Touchscreen zu identifizieren.\nWenn es sich hierbei nicht um den Tablet-PC-Bildschirm handelt, drücken Sie die EINGABETASTE, um zum nächsten Bildschirm zu wechseln.“"
	Game.hud.show_dialog("Werkstatt-PC", t, [["Hier auf Monitor 1 tippen", func(): _tippen(1)], ["EINGABETASTE: Meldung wechselt auf den Touchmonitor – dort tippen", func(): _tippen(2)], ["ESC (abbrechen)", tablet]], "", "Toucheingabe")


func _tippen(mon: int) -> void:
	Game.add_time(20, "sicht")
	if mon == 1:
		log_event("Toucheingabe: auf Monitor 1 getippt (nichts geändert)")
		Game.hud.show_dialog("Werkstatt-PC", "Monitor 1 ist kein Touchscreen – das Tippen auf das Glas bewirkt nichts. Die Meldung wartet weiter.", [["Zurück", _einrichten]], "", "Toucheingabe")
		return
	zuordnung = 2
	test_ok = false
	log_event("Toucheingabe Monitor 2 zugeordnet")
	tablet()


func _kalibrieren() -> void:
	Game.add_time(60, "sicht")
	if zuordnung == 1 and not kalib_falsch:
		kalib_falsch = true
		malus.append([-5, "Kalibriert, solange der Touch dem falschen Bildschirm zugeordnet war – Punkte sitzen versetzt."])
		log_event("Kalibriert bei falscher Zuordnung (Falle)")
	else:
		log_event("Kalibriert")
	tablet()


func _zuruecksetzen() -> void:
	Game.add_time(15, "sicht")
	kalib_falsch = false
	log_event("Kalibrierung zurückgesetzt")
	tablet()


func _touch_ok() -> bool:
	return (zuordnung == 2 or haupt == 2) and not kalib_falsch


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Probe-Unterschrift auf dem Touchmonitor", unterschrift_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func unterschrift_test() -> void:
	Game.add_time(60, "sicht")
	if kalib_falsch:
		last_line = "Die Linie erscheint ein paar Zentimeter neben dem Finger – verzerrt. So unterschreibt keiner."
	elif not _touch_ok():
		last_line = "Wieder quer durch mein Ticketsystem!"
	elif haupt == 2:
		last_line = "Die Unterschrift sitzt. Aber jetzt steht mein Ticketsystem auf dem Kundenbildschirm – mit allen Kundendaten!"
	else:
		last_line = "Die Unterschrift erscheint genau unter dem Finger auf dem Touchmonitor. Mein Bildschirm bleibt, wie er war."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Probe-Unterschrift auf Monitor 2")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Toucheingabe neu zugeordnet)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Fenster merkt sich also, welcher Bildschirm der Touch ist. Ich sag Jonas, er soll das nach dem Umstecken prüfen."
	log_event("Meister informiert (Touch-Zuordnung)")
	talk_customer()


func _behoben() -> bool:
	return zuordnung == 2 and haupt == 1 and not kalib_falsch


func _ursache_bekannt() -> bool:
	return befund_geraet and befund_anzeige


func admin_ziel() -> String:
	if not befund_geraet:
		return "Werkstatt-PC: Geräte-Manager"
	if not befund_anzeige:
		return "Werkstatt-PC: Anzeige identifizieren"
	if zuordnung != 2:
		return "Tablet-PC-Einstellungen: Einrichten > Toucheingabe"
	if kalib_falsch:
		return "Tablet-PC-Einstellungen: Kalibrierung zurücksetzen"
	if haupt != 1:
		return "Anzeige: Monitor 1 wieder Hauptanzeige"
	if not test_ok:
		return "Gespräch: Probe-Unterschrift"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_anzeige:
		return "Der Touch funktioniert, nur am falschen Ort. Welcher Bildschirm ist welcher – und wem hat Fenster den Touch zugeordnet?"
	return "Tablet-PC-Einstellungen > Einrichten > Toucheingabe: mit Enter zum Touchmonitor wechseln und dort tippen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"treiber":
			return false
		"inst":
			return zuordnung == 2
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
	var bronze: bool = _touch_ok()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("seit") and asked.has("haupt") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Unterschrift auf dem Touchmonitor"],
		[_behoben(), "Touch Monitor 2 zugeordnet, Hauptbildschirm unverändert"],
		[test_ok, "Funktionstest: Probe-Unterschrift"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Gerät und Anzeigen geprüft"],
		[asked.has("seit") and asked.has("haupt"), "Auslöser und Hauptbildschirm geklärt"],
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
	var s := "Fragen: was (Linie auf Monitor 1), seit (Kabel umgesteckt), haupt (Monitor 1 bleibt). Treiber ist in Ordnung. "
	s += "Geräte-Manager (Touchscreen funktioniert), Anzeige identifizieren (2 = Touch), "
	s += "Tablet-PC-Einstellungen > Einrichten > Toucheingabe: Enter, auf dem Touchmonitor tippen. Nicht vorher kalibrieren, "
	s += "Touchmonitor nicht zur Hauptanzeige machen. Probe-Unterschrift, Ticket, Meister informieren."
	return s
