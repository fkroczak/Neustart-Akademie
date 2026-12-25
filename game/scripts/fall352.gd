class_name Fall352
extends FallAdmin
## Auftrag 3.52: „Die Suche findet meine Projektordner nicht mehr“ – Seit dem Umzug der Projektdaten auf die zweite Platte
## (D:\Projekte) findet die Startmenü-Suche am Werkstatt-PC dort nichts mehr. Der Indexdienst läuft, aber D:\Projekte steht
## nicht in den indizierten Orten; die Suche zeigt nur Treffer aus dem Index.
## Methode: Suche im Gespräch („Angebot Hofmann“: keine Treffer), `sc query wsearch` (läuft), Indizierungsoptionen über den
## Werkstatt-PC (indizierte Orte: Startmenü, Benutzer; D:\Projekte fehlt), Ort hinzufügen, Indizierung abwarten (Status),
## erneut suchen. Falle: „Erweiterter Modus“ (ganzer PC wird indiziert, Bronze, −5); Index neu erstellen ohne neuen Ort
## (kostet 20 min, hilft nicht); Indexdienst deaktivieren (Falle, −10). Fangfrage: Ordner zurück nach C: kopieren.
## Fehlerbild: os-index-ort. Koordinaten: Werkstatt-PC auf Werkbank 2.
const FRAGEN_352 := [
	{"id": "was", "frage": "Wonach haben Sie gesucht, und was kommt?",
		"antwort": "„Angebot Hofmann“ – das liegt in D:\\Projekte\\Hofmann. Die Suche sagt „Keine Ergebnisse“. Früher kam es sofort.",
		"notiz": "Suche findet nichts in D:\\Projekte."},
	{"id": "seit", "frage": "Seit wann? Wurde etwas umgezogen?",
		"antwort": "Seit Jonas die Projekte von C: auf die neue Platte D: verschoben hat, damit C: nicht vollläuft.",
		"notiz": "Projekte von C:\\Users\\… nach D:\\Projekte verschoben."},
	{"id": "andere", "frage": "Findet die Suche andere Dinge noch, zum Beispiel Programme oder Dateien auf dem Desktop?",
		"antwort": "Ja, Programme und alles auf dem Desktop findet sie. Nur die Projekte nicht.",
		"notiz": "Index arbeitet, nur der neue Ort fehlt."},
	# Fangfrage
	{"id": "zurueck", "falle": true, "frage": "Dann kopiere ich die Projekte einfach zurück nach C:.",
		"antwort": "Dann ist C: wieder voll – genau deswegen haben wir doch die zweite Platte gekauft!",
		"notiz": "Falle: C: läuft wieder voll."},
]

const ZEILEN_352 := [
	{"id": "fa", "text": "Auftrag: Startmenü-Suche findet nichts in D:\\Projekte"},
	{"id": "befund", "text": "Befund: Indexdienst läuft, D:\\Projekte fehlt in den indizierten Orten (nach Umzug von C:)"},
	{"id": "zurueck", "text": "Projektordner zurück nach C: kopiert"},
	{"id": "inst", "text": "D:\\Projekte in die indizierten Orte aufgenommen, Indizierung abgeschlossen"},
	{"id": "test1", "text": "Test: Suche „Angebot Hofmann“ findet die Datei"},
	{"id": "kunde", "text": "Meister informiert: neue Datenorte in die Indizierung aufnehmen"},
]

const INDEX_SEK := 240.0

var ort_drin := false
var erweitert := false
var dienst_aus := false
var neu_erstellt := false
var seit_ort := -1.0
var befund_suche := false
var befund_dienst := false
var befund_orte := false
var test_ok := false


func _init() -> void:
	last_line = "Die Suche am Werkstatt-PC findet meine Projekte nicht mehr. Ich muss mich jedes Mal durchklicken. Kannst du das richten?"


func auftrag_id() -> String:
	return "3.52"


func titel() -> String:
	return "Auftrag 3.52: „Die Suche findet meine Projektordner nicht mehr“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_352


func ticket_zeilen() -> Array:
	return ZEILEN_352


func ticket_nr() -> String:
	return "#20261225-352"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder sucht Angebote und Pläne über die Startmenü-Suche.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Systemsteuerung > Indizierungsoptionen", indizierung]]


## Ist D:\Projekte im Index (Ort aufgenommen und fertig indiziert)?
func im_index() -> bool:
	if dienst_aus:
		return false
	if erweitert:
		return game_time - seit_ort >= INDEX_SEK * 3 or seit_ort < 0.0
	return ort_drin and game_time - seit_ort >= INDEX_SEK


func _status() -> String:
	if dienst_aus:
		return "Die Indizierung wird nicht ausgeführt (Dienst deaktiviert)."
	if (ort_drin or erweitert) and not im_index():
		return "Indizierung läuft. 18 412 Elemente indiziert, weitere werden verarbeitet."
	return "Indizierung abgeschlossen. %s Elemente indiziert." % ("412 118" if erweitert else ("22 904" if ort_drin else "4 492"))


func indizierung() -> void:
	Game.add_time(20, "sicht")
	if not befund_orte and not ort_drin:
		befund_orte = true
		log_event("Indizierungsoptionen: D:\\Projekte fehlt")
	var orte := "Startmenü\nBenutzer (C:\\Users)"
	if ort_drin:
		orte += "\nProjekte (D:\\Projekte)"
	var t := "Indizierungsoptionen\n\n%s\n\nIndizierte Orte:\n%s\n\nSuchmodus (Einstellungen > Fenster durchsuchen): %s" % [_status(), orte, "Erweitert (gesamter PC)" if erweitert else "Klassisch"]
	var opts: Array = []
	if not ort_drin:
		opts.append(["„Ändern“: D:\\Projekte hinzufügen", _ort])
	if not erweitert:
		opts.append(["Suchmodus „Erweitert“ (gesamten PC indizieren)", _erweitert])
	opts.append(["„Erweitert“ > Index neu erstellen", _neu])
	if not dienst_aus:
		opts.append(["Dienst „Windows Search“ deaktivieren", _dienst_aus])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Indizierungsoptionen")


func _ort() -> void:
	Game.add_time(15, "sicht")
	ort_drin = true
	seit_ort = game_time
	test_ok = false
	log_event("D:\\Projekte zur Indizierung hinzugefügt")
	indizierung()


func _erweitert() -> void:
	Game.add_time(10, "sicht")
	erweitert = true
	seit_ort = game_time
	test_ok = false
	malus.append([-5, "Gesamten PC indiziert – Dauerlast auf der Platte, Systemordner im Suchergebnis."])
	log_event("Suchmodus Erweitert (Falle)")
	indizierung()


func _neu() -> void:
	Game.add_time(1200, "sicht")
	neu_erstellt = true
	if ort_drin or erweitert:
		seit_ort = game_time - INDEX_SEK * 3
	log_event("Index neu erstellt (20 min)")
	indizierung()


func _dienst_aus() -> void:
	Game.add_time(10, "sicht")
	dienst_aus = true
	test_ok = false
	malus.append([-10, "Indexdienst deaktiviert – die Suche durchsucht jetzt alles langsam von Hand oder gar nicht."])
	log_event("Windows Search deaktiviert (Falle)")
	indizierung()


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower()
	if p == "sc" and "wsearch" in al and "query" in al:
		Game.add_time(5, "sicht")
		if not befund_dienst:
			befund_dienst = true
			log_event("sc query wsearch: läuft")
		return "\nSERVICE_NAME: WSearch\n        TYP                : 10  WIN32_OWN_PROCESS\n        STATUS             : %s" % ("1  STOPPED" if dienst_aus else "4  RUNNING")
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Meister im Startmenü nach „Angebot Hofmann“ suchen lassen", suche])
	opts.append(["Kurz warten (Indizierung, 2 Minuten)", warten])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func suche() -> void:
	Game.add_time(30, "sicht")
	if im_index():
		last_line = "„Angebot Hofmann“ – sofort da: Angebot_Hofmann_2026-11.pdf in D:\\Projekte\\Hofmann. Sehr gut!"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Suche findet Angebot Hofmann")
	elif ort_drin or erweitert:
		last_line = "„Einige Ergebnisse fehlen möglicherweise, weil die Indizierung noch läuft.“ – nichts gefunden."
	else:
		last_line = "„Keine Ergebnisse für ‚Angebot Hofmann‘.“"
		if not befund_suche:
			befund_suche = true
			log_event("Suche: keine Ergebnisse")
	talk_customer()


func warten() -> void:
	Game.add_time(120, "sicht")
	last_line = "Zwei Minuten später. %s" % _status()
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (neue Datenorte in die Indizierung)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also: Wenn Daten umziehen, muss der Index das wissen. Das sag ich Jonas für die nächste Platte."
	log_event("Meister informiert (Indizierung)")
	talk_customer()


func _behoben() -> bool:
	return ort_drin and not erweitert and not dienst_aus and im_index()


func _ursache_bekannt() -> bool:
	return befund_suche and befund_orte and befund_dienst


func admin_ziel() -> String:
	if not befund_suche:
		return "Gespräch: Suche ausprobieren lassen"
	if not befund_dienst:
		return "Werkstatt-PC, cmd: sc query wsearch"
	if not ort_drin:
		return "Indizierungsoptionen: D:\\Projekte hinzufügen"
	if not im_index():
		return "Indizierung abwarten (Gespräch: kurz warten)"
	if not test_ok:
		return "Gespräch: erneut suchen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_orte:
		return "Die Startmenü-Suche zeigt nur, was im Index steht. Läuft der Dienst – und welche Orte sind indiziert?"
	return "Nur den neuen Ort aufnehmen und die Indizierung abwarten – nicht gleich den ganzen PC indizieren."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"zurueck":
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
	var bronze: bool = im_index()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and not neu_erstellt and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Suche findet die Projekte"],
		[_behoben(), "Nur D:\\Projekte aufgenommen, Index fertig"],
		[test_ok, "Funktionstest: Suche „Angebot Hofmann“"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Suche, Dienst und fehlender Ort belegt"],
		[not neu_erstellt, "Kein unnötiger Neuaufbau des Index"],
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
	var s := "Fragen: wonach gesucht (Angebot Hofmann), seit wann (Umzug nach D:), findet sie anderes (ja). Nicht zurück nach C: kopieren. "
	s += "Suche ausprobieren (keine Ergebnisse), cmd: sc query wsearch (läuft), Indizierungsoptionen: D:\\Projekte fehlt, hinzufügen. "
	s += "Indizierung abwarten (ein paar Minuten), nicht den ganzen PC indizieren, Index nicht neu erstellen. Erneut suchen, Ticket, Meister informieren."
	return s
