class_name Fall630
extends FallAdmin
## Auftrag 6.30: „Im Videotermin laufen dunkle Streifen durchs Bild“ – Die neue USB-Webcam am Werkstatt-PC (Werkbank 2)
## ist ab Werk auf 60 Hz Netzfrequenz (Flimmerschutz) eingestellt. Unter den LED-Deckenleuchten, die mit 100 Hz
## flimmern (50-Hz-Netz), laufen dunkle Querstreifen durchs Bild.
## Methode: Vorschau ansehen (Streifen wandern), Deckenlicht aus (Streifen weg), Kamera-Einstellungen über
## `werkstatt_pc_optionen()` (Netzfrequenz 60 Hz), auf 50 Hz stellen, Licht an, Testanruf (Gespräch).
## Deckenlicht aus lassen = Bronze; Monitor auf 50 Hz = Falle (wirkt nicht, Abzug); Fangfrage: neue Webcam.
## Fehlerbild: peri-webcam-flimmern. Koordinaten: Werkbank 2.
const FRAGEN_630 := [
	{"id": "was", "frage": "Wie sehen die Streifen aus?",
		"antwort": "Dunkle Balken quer durchs Bild, die langsam nach oben wandern. Der Kunde im Termin hat gefragt, ob mein Fernseher kaputt ist.",
		"notiz": "Wandernde dunkle Querstreifen."},
	{"id": "licht", "frage": "Ist das auch bei Tageslicht so?",
		"antwort": "Hm – morgens, wenn ich das Licht noch nicht anhabe, ist es mir nicht aufgefallen.",
		"notiz": "Nur bei Kunstlicht – Flimmern der Leuchten."},
	{"id": "kamera", "frage": "Woher stammt die Kamera?",
		"antwort": "Günstig aus einem Onlineshop, Lieferung kam direkt aus den USA.",
		"notiz": "US-Ware: Netzfrequenz ab Werk 60 Hz."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Die Kamera taugt nichts – wir kaufen eine bessere.",
		"antwort": "Die hat doch erst zwei Wochen und macht sonst ein gutes Bild.",
		"notiz": "Falle: Einstellung, kein Defekt."},
]

const ZEILEN_630 := [
	{"id": "fa", "text": "Auftrag: Webcam am Werkstatt-PC zeigt wandernde dunkle Streifen"},
	{"id": "befund", "text": "Befund: Flimmerschutz der Kamera auf 60 Hz, LED-Deckenlicht flimmert mit 100 Hz (50-Hz-Netz); ohne Kunstlicht keine Streifen"},
	{"id": "neu", "text": "Webcam gegen ein besseres Modell getauscht"},
	{"id": "inst", "text": "Netzfrequenz (Flimmerschutz) der Kamera auf 50 Hz gestellt"},
	{"id": "test1", "text": "Test: Testanruf bei eingeschaltetem Deckenlicht ohne Streifen"},
	{"id": "kunde", "text": "Meister informiert: Importgeräte auf 50 Hz einstellen"},
]

var hz := 60
var licht := true
var monitor_50 := false
var befund_bild := false
var befund_licht := false
var befund_einst := false
var test_ok := false


func _init() -> void:
	last_line = "Meine neue Webcam macht dunkle Streifen ins Bild. Total peinlich im Kundentermin. Kannst du mal schauen?"


func auftrag_id() -> String:
	return "6.30"


func titel() -> String:
	return "Auftrag 6.30: „Im Videotermin laufen dunkle Streifen durchs Bild“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_630


func ticket_zeilen() -> Array:
	return ZEILEN_630


func ticket_nr() -> String:
	return "#20261225-630"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder berät Kunden neuerdings per Videotermin.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Kamera-App: Einstellungen der Webcam", einstellungen], ["Anzeigeeinstellungen: Bildwiederholrate", monitor]]


func streifen() -> bool:
	return licht and hz != 50


func einstellungen() -> void:
	Game.add_time(30, "sicht")
	if not befund_einst and hz == 60:
		befund_einst = true
		log_event("Kamera: Netzfrequenz 60 Hz")
	var t := "Kamera · Einstellungen (Kronwerk CamOne HD)\n\nAuflösung: 1920 × 1080, 30 Bilder/s\nBelichtung: automatisch\nNetzfrequenz (Flimmerschutz): %d Hz\n\nVorschau: %s" % [hz, "dunkle Querstreifen wandern nach oben" if streifen() else "ruhiges Bild"]
	var opts: Array = []
	if hz != 50:
		opts.append(["Netzfrequenz: 50 Hz", _hz.bind(50)])
	if hz != 60:
		opts.append(["Netzfrequenz: 60 Hz", _hz.bind(60)])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Kamera")


func _hz(h: int) -> void:
	Game.add_time(10, "sicht")
	hz = h
	test_ok = false
	log_event("Kamera: Netzfrequenz %d Hz" % h)
	einstellungen()


func monitor() -> void:
	Game.add_time(20, "sicht")
	var t := "Anzeigeeinstellungen · Erweitert\n\nBildschirm 1: Office 24\"\nBildwiederholrate: %s" % ("50 Hz" if monitor_50 else "60 Hz")
	var opts: Array = []
	if not monitor_50:
		opts.append(["Bildwiederholrate: 50 Hz", _monitor_50])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Anzeige")


func _monitor_50() -> void:
	Game.add_time(15, "sicht")
	monitor_50 = true
	malus.append([-5, "Bildwiederholrate des Monitors verstellt – hat mit der Kamera nichts zu tun, der Monitor flimmert jetzt sichtbar."])
	log_event("Monitor auf 50 Hz (wirkt nicht)")
	monitor()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Kameravorschau ansehen", vorschau])
	opts.append(["Deckenlicht %s" % ("ausschalten" if licht else "einschalten"), licht_schalten])
	opts.append(["Testanruf mit Meister Schröder", testanruf])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func vorschau() -> void:
	Game.add_time(20, "sicht")
	if streifen():
		befund_bild = true
		last_line = "In der Vorschau wandern breite dunkle Querstreifen langsam nach oben – gleichmäßig, wie Wellen."
	elif not licht:
		last_line = "Ohne Deckenlicht: ruhiges Bild, aber ziemlich dunkel – nur das Fenster hellt auf."
	else:
		last_line = "Klares, ruhiges Bild bei vollem Licht."
	talk_customer()


func licht_schalten() -> void:
	Game.add_time(10, "sicht")
	licht = not licht
	if not licht and hz != 50 and befund_bild:
		befund_licht = true
		log_event("Deckenlicht aus: Streifen weg")
	last_line = "Deckenlicht ist %s." % ("an" if licht else "aus")
	talk_customer()


func testanruf() -> void:
	Game.add_time(60, "sicht")
	if streifen():
		last_line = "Testanruf: „Ich sehe dich – mit Zebrastreifen.“"
	elif not licht:
		last_line = "Testanruf: „Streifen sind weg, aber du sitzt im Dunkeln.“"
	else:
		last_line = "Testanruf bei vollem Licht: „Gestochen scharf, keine Streifen.“"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Testanruf: keine Streifen bei Licht")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Importgeräte auf 50 Hz)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "US-Ware auf 50 Hz umstellen – merk ich mir. Hätte ich nie drauf getippt."
	log_event("Meister informiert (50 Hz)")
	talk_customer()


func _behoben() -> bool:
	return hz == 50 and licht


func _ursache_bekannt() -> bool:
	return befund_bild and befund_licht and befund_einst


func admin_ziel() -> String:
	if not befund_bild:
		return "Gespräch: Kameravorschau ansehen"
	if not befund_licht:
		return "Gespräch: Deckenlicht aus – Streifen weg?"
	if not befund_einst:
		return "Stehpult/Werkstatt-PC: Kamera-Einstellungen"
	if hz != 50:
		return "Kamera: Netzfrequenz 50 Hz"
	if not licht:
		return "Gespräch: Deckenlicht wieder einschalten"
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
	if not befund_licht:
		return "Wandernde Querstreifen nur bei Kunstlicht: Die Leuchten flimmern mit doppelter Netzfrequenz."
	return "In Europa hat das Netz 50 Hz. Kameras aus den USA stehen oft auf 60 Hz."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return hz == 50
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
	var bronze: bool = not streifen()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Keine Streifen mehr im Bild"],
		[_behoben(), "Flimmerschutz auf 50 Hz, Deckenlicht bleibt an"],
		[test_ok, "Funktionstest: Testanruf bei Kunstlicht"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Lichtprobe und Kameraeinstellung belegt"],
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
	var s := "Fragen: wie sehen die Streifen aus (wandern), auch bei Tageslicht (nein), woher die Kamera (USA). Keine neue Kamera. "
	s += "Vorschau ansehen, Deckenlicht aus (Streifen weg), Kamera-Einstellungen: Netzfrequenz 60 Hz – auf 50 Hz stellen. Licht wieder an, Testanruf. Ticket, Meister informieren."
	return s
