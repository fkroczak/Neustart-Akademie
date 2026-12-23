class_name Fall75
extends FallAdmin
## Auftrag 7.5: „Datensicherung schlägt seit Tagen fehl“ – interner Auftrag (Kapitel 7 Server): Die nächtliche
## Sicherung von fs01 auf das Sicherungs-NAS ist seit drei Nächten rot, gemeldet hat es niemand. Nach dem Update der
## Sicherungssoftware steht die Aufbewahrung auf „unbegrenzt“, 61 Punkte füllen das NAS. Methode: Weboberfläche der
## Sicherung am Werkstatt-PC (Verlauf, Speicher), Aufbewahrung laut Datensicherungskonzept auf 30 Tage, Bereinigung,
## Job von Hand starten, Wiederherstellung testen, E-Mail-Benachrichtigung einschalten.
## Fallen: alle Punkte löschen (keine Historie mehr), 90 Tage (hilft nicht). Fehlerkatalog: srv-sicherung.
## Koordinaten: Werkstatt-PC am Stellplatz von Werkbank 2.

const KONZEPT := 30

const FRAGEN_75 := [
	{"id": "was", "frage": "Was ist mit der Sicherung?",
		"antwort": "Ich habe zufällig gesehen, dass die Sicherung von fs01 seit Tagen rot ist. Gemeldet hat sich keiner.",
		"notiz": "Nächtliche Sicherung von fs01 seit mehreren Tagen fehlgeschlagen, keine Meldung erhalten."},
	{"id": "seit", "frage": "Seit wann, was wurde geändert?",
		"antwort": "Letzte Woche hat Jonas die Sicherungssoftware aktualisiert. Danach haben wir nicht mehr hingeschaut.",
		"notiz": "Update der Sicherungssoftware: Einstellungen (Aufbewahrung, Benachrichtigung) prüfen."},
	{"id": "konzept", "frage": "Wie lange sollen Sicherungen aufbewahrt werden?",
		"antwort": "Laut unserem Datensicherungskonzept 30 Tage, jeden Tag eine.",
		"notiz": "Datensicherungskonzept: tägliche Sicherung, Aufbewahrung 30 Tage."},
	{"id": "mail", "frage": "Sollte bei Fehlern nicht eine Mail kommen?",
		"antwort": "Doch, eigentlich an it@werkstatt.local. Da kam aber nichts.",
		"notiz": "Benachrichtigung bei Fehlern an it@werkstatt.local prüfen."},
	# Fangfrage
	{"id": "alle", "falle": true, "frage": "Soll ich die alten Sicherungen einfach alle löschen, dann ist wieder Platz?",
		"antwort": "Alle? Und wenn wir nächste Woche eine Datei von vor zwei Wochen brauchen?",
		"notiz": "Falle: Ohne alte Punkte gibt es keine Wiederherstellung älterer Stände."},
]

const ZEILEN_75 := [
	{"id": "fa", "text": "Anfrage: Datensicherung fs01 seit drei Nächten fehlgeschlagen"},
	{"id": "befund", "text": "Befund: Sicherungsziel voll (61 Punkte), Aufbewahrung nach dem Update auf „unbegrenzt“"},
	{"id": "inst", "text": "Aufbewahrung laut Konzept auf 30 Tage gesetzt, ältere Punkte bereinigt"},
	{"id": "alle", "text": "Alle alten Sicherungen gelöscht"},
	{"id": "nas", "text": "NAS um zwei Festplatten erweitert"},
	{"id": "test1", "text": "Test: Job von Hand erfolgreich, Wiederherstellung einer Testdatei geprüft"},
	{"id": "mail", "text": "E-Mail-Benachrichtigung bei Fehlern an it@werkstatt.local eingeschaltet"},
	{"id": "kunde", "text": "Werkstattleitung informiert: Sicherung läuft, Meldungen kommen wieder"},
]

var s: WerkstattSicherung = null
var gelesen := false


func _init() -> void:
	last_line = "Moin! Unsere Datensicherung ist seit Tagen rot. Kannst du dir das anschauen?"


func auftrag_id() -> String:
	return "7.5"


func titel() -> String:
	return "Auftrag 7.5: „Datensicherung schlägt seit Tagen fehl“"


func richtzeit() -> float:
	return 3600.0


func fragen() -> Array:
	return FRAGEN_75


func ticket_zeilen() -> Array:
	return ZEILEN_75


func ticket_nr() -> String:
	return "#20261222-75"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Die Sicherung von fs01 ist seit Tagen rot.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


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
	s = WerkstattSicherung.neu()


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir. Die Oberfläche der Sicherung erreichst du am Werkstatt-PC."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Weboberfläche der Datensicherung am Werkstatt-PC (Stehpult)." % ticket_nr())


## Seiten am Werkstatt-PC (Stehpult): Weboberfläche der Sicherungssoftware.
func werkstatt_pc_optionen() -> Array:
	return [["Datensicherung (Weboberfläche): Jobs, Speicher, Einstellungen", konsole]]


func konsole() -> void:
	add_time(30)
	var t := "Datensicherung · Job „fs01 täglich“ (22:00, Ziel: Sicherungs-NAS)\n\nVerlauf:\n"
	for v in s.verlauf.slice(0, 5):
		t += "  %s  %s\n" % [v[0], v[1]]
	t += "\nSpeicher: %s TB von %s TB belegt, %s TB frei · Wiederherstellungspunkte: %d\n" % [_tb(s.belegt()), _tb(WerkstattSicherung.KAPAZITAET), _tb(s.frei()), s.punkte]
	t += "Aufbewahrung: %s · E-Mail-Benachrichtigung: %s" % [WerkstattSicherung.tage_text(s.aufbewahrung), "an it@werkstatt.local" if s.benachrichtigung else "aus"]
	if not gelesen and s.letzter_status().begins_with("Fehler"):
		gelesen = true
		log_event("Sicherung: Verlauf und Speicher gelesen (Ziel voll, Aufbewahrung unbegrenzt)")
	var opts: Array = []
	for tage in [7, 30, 90]:
		if s.aufbewahrung != tage:
			var tg: int = tage
			opts.append(["Aufbewahrung auf %d Tage setzen" % tage, func():
				s.aufbewahrung_setzen(tg)
				konsole()])
	opts.append(["Job jetzt starten", func():
		s.job_starten()
		konsole()])
	opts.append(["Wiederherstellung testen (Prüfdatei in Testordner)", func():
		Game.msg(s.wiederherstellung_testen())
		konsole()])
	if not s.benachrichtigung:
		opts.append(["E-Mail-Benachrichtigung einschalten", func():
			s.benachrichtigung_setzen(true)
			konsole()])
	opts.append(["Alle Wiederherstellungspunkte löschen", func():
		s.alle_loeschen()
		konsole()])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC · Datensicherung", t, opts, "", "Weboberfläche")


static func _tb(x: float) -> String:
	return ("%.2f" % x).replace(".", ",")


func sicherung_geaendert(art: String) -> void:
	if art == "alle":
		malus.append([-20, "Alle Wiederherstellungspunkte gelöscht: Ältere Stände lassen sich nicht mehr wiederherstellen."])
	if art != "job":
		s.manuell_ok = false
		s.test_ok = false


func _behoben() -> bool:
	return s != null and s.letzter_status() == "Erfolgreich"


func _konzept_ok() -> bool:
	return s.aufbewahrung == KONZEPT and not s.alle_geloescht


func _ursache_bekannt() -> bool:
	return gelesen


func informieren_text() -> String:
	return "Hinweis: Sicherung läuft, Meldungen kommen wieder"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Und wenn sie wieder ausfällt, bekomme ich eine Mail. So soll es sein. Danke!"
	log_event("Werkstattleitung informiert (Sicherung, Benachrichtigung)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was ist mit der Sicherung?"
	if not gelesen:
		return "Weboberfläche der Datensicherung am Werkstatt-PC (Stehpult): Verlauf und Speicher."
	if not _behoben():
		return "Platz schaffen, wie es das Konzept vorsieht, dann den Job von Hand starten."
	if not s.test_ok:
		return "Eine Sicherung ist erst gut, wenn sie sich zurückspielen lässt: Wiederherstellung testen."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: seit wann, was wurde geändert, wie lange wird aufbewahrt, wer wird benachrichtigt?"
	if not gelesen:
		return "Die Oberfläche der Sicherung erreichst du am Werkstatt-PC am Stehpult."
	if s.aufbewahrung != KONZEPT:
		return "Das Ziel ist voll, weil nach dem Update nichts mehr gelöscht wird (Aufbewahrung unbegrenzt). Das Konzept sagt 30 Tage."
	if not _behoben():
		return "Platz ist frei: den Job jetzt von Hand starten (Zeitraffer [Z])."
	if not s.test_ok:
		return "Wiederherstellung testen: eine Prüfdatei in einen Testordner zurückholen."
	if not s.benachrichtigung:
		return "Damit Fehler nicht wieder tagelang unbemerkt bleiben: E-Mail-Benachrichtigung einschalten."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return gelesen
		"inst":
			return _konzept_ok()
		"alle":
			return s.alle_geloescht
		"test1":
			return _behoben() and s.test_ok
		"mail":
			return s.benachrichtigung
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _konzept_ok() and s.test_ok and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and gelesen and doc.get("befund", false) and s.benachrichtigung and doc.get("mail", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Sicherung läuft wieder (Job erfolgreich)"],
		[_konzept_ok(), "Aufbewahrung laut Konzept (30 Tage), Historie erhalten"],
		[s.test_ok, "Wiederherstellung getestet"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[gelesen and doc.get("befund", false), "Sonderleistung: Ursache belegt (Ziel voll, Aufbewahrung unbegrenzt)"],
		[s.benachrichtigung, "Sonderleistung: Benachrichtigung bei Fehlern eingeschaltet"],
		[informed, "Werkstattleitung informiert"],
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
	var t := "Fragen: was, seit wann (Update der Sicherungssoftware), Aufbewahrung laut Konzept (30 Tage), Benachrichtigung (it@werkstatt.local). "
	t += "Weboberfläche am Werkstatt-PC: drei Fehler „Zielspeicher voll“, 61 Punkte, Aufbewahrung „unbegrenzt“, Benachrichtigung aus. "
	t += "Aufbewahrung auf 30 Tage: Die Bereinigung entfernt 31 alte Punkte (90 Tage würde nichts löschen). Nicht alle Punkte löschen. "
	t += "Job von Hand starten (erfolgreich), Wiederherstellung einer Prüfdatei testen, E-Mail-Benachrichtigung einschalten. Ticket, Meister informieren."
	return t
