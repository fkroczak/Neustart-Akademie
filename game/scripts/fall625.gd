class_name Fall625
extends FallAdmin
## Auftrag 6.25: „Scans per E-Mail kommen nicht an“ – Nach dem Firmware-Update des Werkstatt-Lasers steht das
## Scanprofil „Lieferscheine“ (Scan an buchhaltung@…) auf 600 dpi Farbe, PDF ohne Kompression. Ein Stapel von zwölf
## Lieferscheinen wird gut 35 MB groß; der Mailanbieter nimmt höchstens 25 MB an und weist die Mail mit
## „552 5.3.4 Message size exceeds fixed maximum message size“ ab. Hausregel: Anhänge höchstens 10 MB.
## Methode: Weboberfläche des Geräts am Stehpult (`werkstatt_pc_optionen()`): Sendeprotokoll lesen, Profil auf 300 dpi,
## Graustufen, PDF mit hoher Kompression, Testscan im Gespräch. 200 dpi oder Schwarzweiß = Stempel und Kleingedrucktes
## unleserlich (kein Silber), „Große Scans aufteilen“ = Bronze, Limit beim Mailanbieter erhöhen = Fangfrage.
## Fehlerbild: peri-scan-groesse. Koordinaten: Drucker neben dem Serverschrank, Weboberfläche am Stehpult.

const SEITEN := 12
const MB_600_FARBE := 2.9
const LIMIT_ANBIETER := 25.0
const LIMIT_HAUS := 10.0
const DPI := [600, 300, 200]
const MODI := ["Farbe", "Graustufen", "Schwarzweiß"]
const MODUS_FAKTOR := {"Farbe": 1.0, "Graustufen": 0.4, "Schwarzweiß": 0.08}

const FRAGEN_625 := [
	{"id": "was", "frage": "Was passiert beim Scannen?",
		"antwort": "Jonas scannt die Lieferscheine an die Buchhaltung, das Gerät piept zufrieden – aber bei der Buchhaltung kommt nichts an.",
		"notiz": "Scan an E-Mail: Gerät meldet keinen Fehler, Mail kommt nicht an."},
	{"id": "seit", "frage": "Seit wann? Wurde am Gerät etwas gemacht?",
		"antwort": "Seit dem Firmware-Update am Montag. Einzelne Seiten kommen übrigens an, nur der große Stapel nicht.",
		"notiz": "Seit Firmware-Update; einzelne Seiten gehen, große Stapel nicht – Größe?"},
	{"id": "regel", "frage": "Wie groß dürfen Anhänge bei uns sein?",
		"antwort": "Die Buchhaltung will höchstens 10 MB pro Mail, sonst läuft ihr Postfach voll. Lesbar muss es aber sein, auch der Stempel.",
		"notiz": "Hausregel: höchstens 10 MB, Stempel und Kleingedrucktes lesbar."},
	# Fangfrage
	{"id": "limit", "falle": true, "frage": "Ich lasse beim Mailanbieter einfach das Größenlimit hochsetzen.",
		"antwort": "Damit die Buchhaltung 35-MB-Mails bekommt? Dann ist ihr Postfach nach einer Woche voll.",
		"notiz": "Falle: Limit erhöhen statt Scans verkleinern."},
]

const ZEILEN_625 := [
	{"id": "fa", "text": "Auftrag: Scans der Lieferscheine per E-Mail kommen bei der Buchhaltung nicht an"},
	{"id": "befund", "text": "Befund: Sendeprotokoll 552 5.3.4, Scan 34,8 MB (600 dpi Farbe, PDF unkomprimiert) über dem Limit von 25 MB"},
	{"id": "limit", "text": "Größenlimit beim Mailanbieter auf 50 MB erhöht"},
	{"id": "inst", "text": "Scanprofil „Lieferscheine“: 300 dpi, Graustufen, PDF mit hoher Kompression"},
	{"id": "test1", "text": "Test: Stapel mit 12 Lieferscheinen kommt in einer Mail unter 10 MB lesbar an"},
	{"id": "kunde", "text": "Meister informiert: nach Firmware-Updates Scanprofile prüfen"},
]

var dpi := 600
var modus := "Farbe"
var kompression := false
var aufteilen := false
var befund_log := false
var test_ok := false
var gescannt := false


func _init() -> void:
	last_line = "Die Scans per Mail an die Buchhaltung kommen nicht mehr an. Kannst du dir den Drucker mal anschauen?"


func auftrag_id() -> String:
	return "6.25"


func titel() -> String:
	return "Auftrag 6.25: „Scans per E-Mail kommen nicht an“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_625


func ticket_zeilen() -> Array:
	return ZEILEN_625


func ticket_nr() -> String:
	return "#20261224-625"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder will die Lieferscheine jeden Abend bei der Buchhaltung haben.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Weboberfläche Werkstatt-Laser (10.20.0.20)", weboberflaeche]]


## Größe des Stapels in MB mit dem aktuellen Profil.
func groesse() -> float:
	var f: float = MODUS_FAKTOR[modus]
	var k := 0.3 if kompression else 1.0
	return SEITEN * MB_600_FARBE * pow(dpi / 600.0, 2) * f * k


func lesbar() -> bool:
	return dpi >= 300 and modus != "Schwarzweiß"


static func _mb(x: float) -> String:
	return ("%.1f" % x).replace(".", ",")


func _behoben() -> bool:
	return groesse() <= LIMIT_HAUS and lesbar() and not aufteilen


func _geaendert() -> void:
	test_ok = false
	gescannt = false


func weboberflaeche() -> void:
	Game.add_time(30, "sicht")
	var t := "Werkstatt-Laser · Weboberfläche · Scannen > Scan an E-Mail\n\nProfil „Lieferscheine“ (an buchhaltung@systemhaus.example)\n"
	t += "Auflösung:      %d dpi\nFarbmodus:      %s\nDateityp:       %s\nGroße Scans aufteilen: %s\n\nGeschätzte Größe für %d Seiten: %s MB" % [dpi, modus, "PDF (hohe Kompression)" if kompression else "PDF", "ab 10 MB" if aufteilen else "aus", SEITEN, _mb(groesse())]
	var opts: Array = []
	opts.append(["Sendeprotokoll anzeigen", _protokoll])
	for d in DPI:
		if d != dpi:
			opts.append(["Auflösung %d dpi" % d, _dpi_setzen.bind(d)])
	for m in MODI:
		if m != modus:
			opts.append(["Farbmodus %s" % m, _modus_setzen.bind(m)])
	opts.append(["Dateityp: %s" % ("PDF" if kompression else "PDF (hohe Kompression)"), _kompression_umschalten])
	opts.append(["Große Scans aufteilen: %s" % ("aus" if aufteilen else "ab 10 MB"), _aufteilen_umschalten])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Weboberfläche Werkstatt-Laser")


func _protokoll() -> void:
	Game.add_time(20, "sicht")
	var t := "Sendeprotokoll · Scan an E-Mail\n\nZeit   Ziel                       Seiten  Größe     Ergebnis\n"
	t += "08:12  buchhaltung@systemhaus…    1       2,9 MB    OK (250 Queued)\n"
	t += "11:47  buchhaltung@systemhaus…    12      34,8 MB   Fehler: 552 5.3.4 Message size exceeds fixed maximum message size\n"
	t += "16:03  buchhaltung@systemhaus…    12      34,8 MB   Fehler: 552 5.3.4 Message size exceeds fixed maximum message size\n\n"
	t += "Hinweis: Der Mailserver (smtp.mailanbieter.example) nimmt Nachrichten bis 25 MB an."
	if not befund_log:
		befund_log = true
		log_event("Sendeprotokoll: 552 5.3.4 bei 34,8 MB (Limit 25 MB)")
	Game.hud.show_dialog("Werkstatt-PC", t, [["Zurück", weboberflaeche]], "", "Weboberfläche Werkstatt-Laser")


func _dpi_setzen(d: int) -> void:
	Game.add_time(10, "sicht")
	dpi = d
	_geaendert()
	log_event("Scanprofil: %d dpi" % d)
	weboberflaeche()


func _modus_setzen(m: String) -> void:
	Game.add_time(10, "sicht")
	modus = m
	_geaendert()
	log_event("Scanprofil: %s" % m)
	weboberflaeche()


func _kompression_umschalten() -> void:
	Game.add_time(10, "sicht")
	kompression = not kompression
	_geaendert()
	log_event("Scanprofil: %s" % ("PDF mit hoher Kompression" if kompression else "PDF ohne Kompression"))
	weboberflaeche()


func _aufteilen_umschalten() -> void:
	Game.add_time(10, "sicht")
	aufteilen = not aufteilen
	_geaendert()
	log_event("Scanprofil: große Scans aufteilen %s" % ("ein" if aufteilen else "aus"))
	weboberflaeche()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Jonas den Stapel Lieferscheine scannen lassen", testscan])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testscan() -> void:
	Game.add_time(120, "sicht")
	gescannt = true
	var g := groesse()
	if aufteilen and g > LIMIT_HAUS:
		var n := int(ceil(g / LIMIT_HAUS))
		last_line = "Die Buchhaltung hat %d Mails bekommen, „Teil 1 von %d“ und so weiter. Angekommen ist alles, aber begeistert ist sie nicht." % [n, n]
		log_event("Testscan: in %d Teilen angekommen" % n)
	elif g > LIMIT_ANBIETER:
		last_line = "Wieder nichts angekommen. Jonas sagt, das Gerät hat ganz normal gepiept."
		log_event("Testscan: %s MB, abgewiesen" % _mb(g))
	elif not lesbar():
		last_line = "Angekommen, %s MB. Aber der Stempel ist ein grauer Fleck, und das Kleingedruckte kann keiner lesen." % _mb(g)
		log_event("Testscan: %s MB, unleserlich" % _mb(g))
	elif g > LIMIT_HAUS:
		last_line = "Angekommen und lesbar – aber %s MB. Die Buchhaltung sagt, über 10 MB will sie nicht." % _mb(g)
		log_event("Testscan: %s MB, über der Hausregel" % _mb(g))
	else:
		last_line = "Angekommen, eine Mail mit %s MB, Stempel und Kleingedrucktes gut lesbar. Prima." % _mb(g)
		if not test_ok:
			test_ok = true
			log_event("Testscan: %s MB, lesbar, eine Mail" % _mb(g))
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Scanprofile nach Firmware-Updates prüfen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Das Update hat also die Profile auf Werkseinstellung gesetzt. Beim nächsten Mal schauen wir da gleich mit nach."
	log_event("Meister informiert (Scanprofile nach Firmware-Update)")
	talk_customer()


func _optimiert() -> bool:
	return kompression and modus == "Graustufen" and dpi == 300


func admin_ziel() -> String:
	if not befund_log:
		return "Stehpult, Weboberfläche des Druckers: Sendeprotokoll anzeigen"
	if not _behoben():
		return "Scanprofil verkleinern: 300 dpi, Graustufen, PDF mit hoher Kompression"
	if not test_ok:
		return "Testscan (Gespräch)."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_log:
		return "Das Gerät piept zufrieden, aber der Mailserver kann ablehnen. Das Sendeprotokoll zeigt die Antwort."
	return "Auflösung zählt quadratisch: 300 statt 600 dpi ist ein Viertel. Graustufen und Kompression sparen noch mehr."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_log
		"limit":
			return false
		"inst":
			return _optimiert() and not aufteilen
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
	var doc_core: bool = doc.get("fa", false) and doc.get("test1", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = groesse() <= LIMIT_ANBIETER or aufteilen
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _optimiert() and befund_log and doc.get("befund", false) and doc.get("inst", false) and asked.has("regel") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Scans kommen wieder an"],
		[_behoben(), "Eine Mail unter 10 MB, Stempel und Kleingedrucktes lesbar"],
		[test_ok, "Funktionstest: Stapel gescannt und geprüft"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag und Test dokumentiert, keine falschen Angaben"],
		[_optimiert() and befund_log and doc.get("befund", false), "Sonderleistung: Ablehnung belegt, Profil optimal (300 dpi, Graustufen, Kompression)"],
		[asked.has("regel"), "Hausregel zur Anhanggröße erfragt"],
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
	var s := "Fragen: was passiert (Gerät piept, nichts kommt an), seit wann (Firmware-Update, große Stapel), Hausregel (10 MB, lesbar). Limit nicht erhöhen. "
	s += "Weboberfläche: Sendeprotokoll – 552 5.3.4 bei 34,8 MB. Profil: 300 dpi, Graustufen, PDF mit hoher Kompression (gut 1 MB). "
	s += "Testscan des Stapels, Ticket, Meister informieren."
	return s
