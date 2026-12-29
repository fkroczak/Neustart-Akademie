class_name Fall637
extends FallAdmin
## Auftrag 6.37: „Auf jeder Rechnung steht quer ‚ENTWURF‘“ – Azubi Jonas wollte für seine Probeausdrucke ein
## Wasserzeichen und hat es in der Druckverwaltung unter Eigenschaften > Erweitert > Standardwerte des Werkstatt-Lasers
## eingetragen. Damit drucken alle Benutzer an allen PCs mit „ENTWURF“. Methode: Testrechnung am Werkstatt-PC und im
## Büro (Gespräch), Druckeinstellungen des Benutzers (erbt ENTWURF), Druckverwaltung > Standardwerte (ENTWURF), dort
## Wasserzeichen „Kein“; Sonderleistung: eigene Druckerfreigabe „Werkstatt-Laser (Entwurf)“ für Jonas mit Wasserzeichen.
## Notlösung: nur die eigenen Druckeinstellungen ändern (Büro druckt weiter ENTWURF, Bronze). Falle: Drucker löschen
## und neu anlegen (−5, Anschluss und Fachzuordnung weg). Fangfrage: Firmware. Fehlerbild: per-wasserzeichen.
## Koordinaten: Werkstatt-PC WB2.
const FRAGEN_637 := [
	{"id": "was", "frage": "Wie sieht das genau aus?",
		"antwort": "Schräg über die ganze Seite, in Grau: ENTWURF. Auf Rechnungen! Der Kunde hat schon angerufen, ob das gilt.",
		"notiz": "Wasserzeichen ENTWURF auf allen Seiten."},
	{"id": "wer", "frage": "Bei wem passiert das?",
		"antwort": "Bei mir hier, und Frau Weber im Büro hat es auch. Egal aus welchem Programm.",
		"notiz": "Alle Benutzer, alle Programme."},
	{"id": "jonas", "frage": "Hat jemand am Drucker etwas eingestellt?",
		"antwort": "Jonas wollte seine Probeausdrucke kennzeichnen, damit die nicht mit echten verwechselt werden. Hat er gestern gemacht.",
		"notiz": "Jonas braucht ein Wasserzeichen für Proben."},
	# Fangfrage
	{"id": "firmware", "falle": true, "frage": "Das kommt aus der Drucker-Firmware, ich spiele ein Update ein.",
		"antwort": "Firmware? Das sieht eher aus wie eine Einstellung, oder?",
		"notiz": "Falle: Treibereinstellung, keine Firmware."},
]

const ZEILEN_637 := [
	{"id": "fa", "text": "Auftrag: alle Ausdrucke mit Wasserzeichen ENTWURF"},
	{"id": "befund", "text": "Befund: Wasserzeichen in den Druckerstandardwerten (für alle Benutzer) eingetragen"},
	{"id": "firmware", "text": "Firmware-Update am Drucker eingespielt"},
	{"id": "inst", "text": "Standardwerte: Wasserzeichen Kein"},
	{"id": "test1", "text": "Test: Testrechnung am Werkstatt-PC und im Büro ohne Wasserzeichen"},
	{"id": "kunde", "text": "Meister/Jonas informiert: Probeausdrucke über eigenen Drucker „Werkstatt-Laser (Entwurf)“"},
]

var std_wz := "ENTWURF"
var user_wz := ""
var entwurf_drucker := false
var neu_angelegt := false
var befund_druck := false
var befund_user := false
var befund_std := false
var test_ok := false


func _init() -> void:
	last_line = "Auf jeder Rechnung steht plötzlich quer „ENTWURF“. Bei mir und bei Frau Weber im Büro. Das muss sofort weg!"


func auftrag_id() -> String:
	return "6.37"


func titel() -> String:
	return "Auftrag 6.37: „Auf jeder Rechnung steht quer ‚ENTWURF‘“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_637


func ticket_zeilen() -> Array:
	return ZEILEN_637


func ticket_nr() -> String:
	return "#20261225-637"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder druckt am Werkstatt-PC die Rechnungen, Frau Weber im Büro.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Drucker und Scanner > Werkstatt-Laser > Druckeinstellungen", druckeinstellungen], ["Druckverwaltung > Werkstatt-Laser > Eigenschaften > Erweitert > Standardwerte", standardwerte]]


## Wasserzeichen auf einer Seite vom Werkstatt-PC (Meister) bzw. aus dem Büro.
func wz_werkstatt() -> String:
	return user_wz if user_wz != "" else std_wz


func wz_buero() -> String:
	return std_wz


func druckeinstellungen() -> void:
	Game.add_time(15, "sicht")
	if not befund_user:
		befund_user = true
		log_event("Druckeinstellungen: Wasserzeichen %s" % wz_werkstatt())
	var t := "Werkstatt-Laser – Druckeinstellungen (Benutzer schroeder)\n\nPapier: A4    Beidseitig: Nein\nWasserzeichen: %s\n\n(Diese Einstellungen gelten nur für Sie.)" % ("Kein" if wz_werkstatt() == "-" else wz_werkstatt())
	var opts: Array = []
	if wz_werkstatt() != "-":
		opts.append(["Wasserzeichen: Kein – Übernehmen", _user_kein])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Druckeinstellungen")


func _user_kein() -> void:
	Game.add_time(10, "sicht")
	user_wz = "-"
	test_ok = false
	log_event("Eigene Druckeinstellungen: kein Wasserzeichen")
	druckeinstellungen()


func standardwerte() -> void:
	Game.add_time(20, "sicht")
	if not befund_std:
		befund_std = true
		log_event("Standardwerte: Wasserzeichen %s" % std_wz)
	var t := "Druckverwaltung > Werkstatt-Laser > Erweitert > Standardwerte\n(gelten für alle Benutzer, die nichts Eigenes gespeichert haben)\n\nWasserzeichen: %s\nAnschluss: IP_10.20.0.20    Fach 2: Briefbogen\n\nWeitere Drucker: %s" % ["Kein" if std_wz == "-" else std_wz, "Werkstatt-Laser (Entwurf)" if entwurf_drucker else "–"]
	var opts: Array = []
	if std_wz != "-":
		opts.append(["Wasserzeichen: Kein – Übernehmen", _std_kein])
	if not entwurf_drucker:
		opts.append(["Drucker hinzufügen: „Werkstatt-Laser (Entwurf)“, gleicher Anschluss, Wasserzeichen ENTWURF", _entwurf])
	if not neu_angelegt:
		opts.append(["Werkstatt-Laser löschen und neu anlegen", _neu])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Druckverwaltung")


func _std_kein() -> void:
	Game.add_time(10, "sicht")
	std_wz = "-"
	test_ok = false
	log_event("Standardwerte: kein Wasserzeichen")
	standardwerte()


func _entwurf() -> void:
	Game.add_time(60, "sicht")
	entwurf_drucker = true
	log_event("Drucker „Werkstatt-Laser (Entwurf)“ angelegt")
	standardwerte()


func _neu() -> void:
	Game.add_time(240, "sicht")
	neu_angelegt = true
	std_wz = "-"
	test_ok = false
	malus.append([-5, "Drucker gelöscht und neu angelegt – Fachzuordnung Briefbogen und Freigabe mussten neu eingerichtet werden."])
	log_event("Drucker neu angelegt (Falle)")
	standardwerte()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testrechnung am Werkstatt-PC und bei Frau Weber im Büro drucken", testdruck])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func _seite(wz: String) -> String:
	return "mit ENTWURF quer über der Seite" if wz != "-" else "sauber, ohne Wasserzeichen"


func testdruck() -> void:
	Game.add_time(90, "sicht")
	last_line = "Werkstatt-PC: %s. Büro (Frau Weber): %s." % [_seite(wz_werkstatt()), _seite(wz_buero())]
	if wz_werkstatt() != "-" and not befund_druck:
		befund_druck = true
		log_event("Testrechnung: ENTWURF")
	if _behoben() and not test_ok:
		test_ok = true
		log_event("Testrechnungen sauber")
	talk_customer()


func informieren_text() -> String:
	return "Meister und Jonas informieren (Wasserzeichen nur noch am Entwurf-Drucker)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Jonas nimmt für Proben jetzt den Entwurf-Drucker. Und die Rechnungen von heute drucken wir neu."
	log_event("Meister informiert (Wasserzeichen)")
	talk_customer()


func _behoben() -> bool:
	return wz_werkstatt() == "-" and wz_buero() == "-"


func _ursache_bekannt() -> bool:
	return befund_druck and befund_std


func admin_ziel() -> String:
	if not befund_druck:
		return "Gespräch: Testrechnung drucken"
	if not befund_std:
		return "Druckverwaltung > Eigenschaften > Erweitert > Standardwerte"
	if std_wz != "-":
		return "Standardwerte: Wasserzeichen Kein"
	if not test_ok:
		return "Gespräch: Testrechnung an beiden PCs"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_std:
		return "Alle Benutzer, alle Programme: Die Einstellung sitzt nicht beim Benutzer, sondern am Drucker selbst. Wo stehen die Standardwerte?"
	return "In den Druckerstandardwerten das Wasserzeichen entfernen. Für Jonas’ Proben einen zweiten Drucker mit Wasserzeichen anlegen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"firmware":
			return false
		"inst":
			return std_wz == "-"
		"test1":
			return test_ok
		"kunde":
			return informed and entwurf_drucker
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false) and doc.get("test1", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = wz_werkstatt() == "-"
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and entwurf_drucker and asked.has("jonas") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Werkstatt-PC druckt ohne Wasserzeichen"],
		[_behoben(), "Standardwerte für alle Benutzer korrigiert"],
		[test_ok, "Funktionstest: Testrechnung an beiden PCs"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Ausdruck und Druckerstandardwerte belegt"],
		[entwurf_drucker and asked.has("jonas"), "Eigener Entwurf-Drucker für Jonas"],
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
	var s := "Fragen: was (ENTWURF quer), wer (alle Benutzer), wer hat etwas eingestellt (Jonas, Probeausdrucke). Keine Firmware. "
	s += "Testrechnung, Druckeinstellungen (erbt ENTWURF), Druckverwaltung > Erweitert > Standardwerte: Wasserzeichen Kein. "
	s += "Zweiten Drucker „Werkstatt-Laser (Entwurf)“ mit Wasserzeichen für Jonas. Nicht löschen und neu anlegen. Testrechnung an beiden PCs, Ticket, Meister informieren."
	return s
