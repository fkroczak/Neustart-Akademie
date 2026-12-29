class_name Fall632
extends FallAdmin
## Auftrag 6.32: „Rechnungen kommen auf Normalpapier statt auf dem Briefbogen“ – Im Werkstatt-Laser liegt seit gestern
## in Fach 2 Briefbogenpapier mit dem Firmenkopf. KronFaktura druckt Rechnungen mit Papiertyp „Briefbogen“ und Quelle
## „Automatisch“. Fach 2 ist am Gerät aber noch als „Normalpapier“ eingestellt; findet der Drucker kein Fach mit
## Briefbogen, druckt er aus dem Standardfach (Fach 1). Rechnungen sind zweiseitig: Ohne Briefbogenmodus steht der Kopf
## auf der Rückseite.
## Methode: Testrechnung im Gespräch (Normalpapier aus Fach 1), Weboberfläche des Werkstatt-Lasers über den Werkstatt-PC:
## Papierfächer (Fach 2 = Normalpapier), Papiertyp auf „Briefbogen“, Briefbogenmodus (alternativ) ein, Fach 2 aus der
## automatischen Auswahl nehmen; Testrechnung und normales Dokument im Gespräch. Falle: Treiber fest auf Fach 2 (alles auf
## Briefbogen, Bronze, −10); Fangfrage: Papier in den Fächern tauschen. Fehlerbild: per-briefbogen-fach.
## Koordinaten: Werkstatt-PC auf Werkbank 2, Werkstatt-Laser neben dem Serverschrank.
const FRAGEN_632 := [
	{"id": "was", "frage": "Wie sehen die Rechnungen aus, die rauskommen?",
		"antwort": "Weißes Papier, ganz ohne Kopf. Der Briefbogen in Fach 2 wird gar nicht angerührt.",
		"notiz": "Rechnung auf Normalpapier aus Fach 1."},
	{"id": "seit", "frage": "Seit wann liegt der Briefbogen in Fach 2? Wer hat ihn eingelegt?",
		"antwort": "Seit gestern, hat Jonas reingelegt. Vorher haben wir den Briefbogen immer von Hand in den Einzelblatteinzug gelegt.",
		"notiz": "Fach 2 gestern neu befüllt, Fachtyp vermutlich nicht angepasst."},
	{"id": "duplex", "frage": "Drucken Sie die Rechnungen ein- oder zweiseitig?",
		"antwort": "Zweiseitig, hinten stehen die AGB. Der Kopf muss natürlich vorne auf Seite 1 sein.",
		"notiz": "Duplex: Briefbogenmodus nötig."},
	# Fangfrage
	{"id": "tauschen", "falle": true, "frage": "Ich lege den Briefbogen einfach in Fach 1, das nimmt der Drucker ja.",
		"antwort": "Und dann druckt Jonas seine Einkaufslisten auf unseren teuren Briefbogen? Der kostet das Dreifache.",
		"notiz": "Falle: dann landet alles auf Briefbogen."},
]

const ZEILEN_632 := [
	{"id": "fa", "text": "Auftrag: Rechnungen werden auf Normalpapier statt auf Briefbogen gedruckt"},
	{"id": "befund", "text": "Befund: Fach 2 am Gerät als Normalpapier eingestellt, Auftrag mit Papiertyp Briefbogen fällt auf Fach 1 zurück"},
	{"id": "tausch", "text": "Briefbogen in Fach 1 umgelegt"},
	{"id": "inst", "text": "Fach 2 Papiertyp Briefbogen, Briefbogenmodus ein, Fach 2 nicht in der automatischen Auswahl"},
	{"id": "test1", "text": "Test: Rechnung zweiseitig mit Kopf auf Seite 1, normales Dokument auf Normalpapier"},
	{"id": "kunde", "text": "Meister informiert: beim Nachfüllen den Fachtyp am Gerät prüfen"},
]

var fach2_typ := "Normalpapier"
var bb_modus := false
var fach2_auto := true
var treiber_fach2 := false
var getauscht := false
var befund_rechnung := false
var befund_fach := false
var test_ok := false
var test_normal := false


func _init() -> void:
	last_line = "Jonas hat den Briefbogen in Fach 2 gelegt, aber die Rechnungen kommen trotzdem auf weißem Papier. Kriegst du das hin?"


func auftrag_id() -> String:
	return "6.32"


func titel() -> String:
	return "Auftrag 6.32: „Rechnungen kommen auf Normalpapier statt auf dem Briefbogen“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_632


func ticket_zeilen() -> Array:
	return ZEILEN_632


func ticket_nr() -> String:
	return "#20261225-632"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder druckt die Werkstattrechnungen aus KronFaktura.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Weboberfläche Werkstatt-Laser > Papierfächer", papierfaecher],
		["Drucker und Scanner > Werkstatt-Laser > Druckeinstellungen", treiber]]


## Woraus druckt eine Rechnung (Papiertyp Briefbogen)?
func rechnung_auf_briefbogen() -> bool:
	return treiber_fach2 or getauscht or fach2_typ == "Briefbogen"


## Landen normale Dokumente auf dem Briefbogen?
func normal_auf_briefbogen() -> bool:
	return treiber_fach2 or getauscht or (fach2_typ == "Briefbogen" and fach2_auto)


func papierfaecher() -> void:
	Game.add_time(20, "sicht")
	if not befund_fach and fach2_typ == "Normalpapier":
		befund_fach = true
		log_event("Weboberfläche: Fach 2 = Normalpapier")
	var t := "Werkstatt-Laser · Papierfächer\n\nFach 1: A4, Normalpapier, automatische Auswahl: ein\nFach 2: A4, %s, automatische Auswahl: %s\nBriefbogenmodus (alternativ): %s\nKein passendes Fach: aus Standardfach (Fach 1) drucken" % [fach2_typ, "ein" if fach2_auto else "aus (nur bei Anforderung)", "ein" if bb_modus else "aus"]
	var opts: Array = []
	if fach2_typ != "Briefbogen":
		opts.append(["Fach 2: Papiertyp „Briefbogen“", _typ_briefbogen])
	if not bb_modus:
		opts.append(["Briefbogenmodus (alternativ) einschalten", _bb])
	if fach2_auto:
		opts.append(["Fach 2: automatische Auswahl aus", _auto_aus])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Werkstatt-Laser")


func _typ_briefbogen() -> void:
	Game.add_time(10, "sicht")
	fach2_typ = "Briefbogen"
	test_ok = false
	log_event("Fach 2: Briefbogen")
	papierfaecher()


func _bb() -> void:
	Game.add_time(10, "sicht")
	bb_modus = true
	test_ok = false
	log_event("Briefbogenmodus ein")
	papierfaecher()


func _auto_aus() -> void:
	Game.add_time(10, "sicht")
	fach2_auto = false
	test_normal = false
	log_event("Fach 2 aus automatischer Auswahl")
	papierfaecher()


func treiber() -> void:
	Game.add_time(15, "sicht")
	var t := "Druckeinstellungen · Werkstatt-Laser\n\nPapierquelle: %s\nPapiertyp: Vom Drucker bestimmt\nBeidseitig: Lange Kante\n(KronFaktura-Vorlage „Rechnung“: Papiertyp Briefbogen, Quelle Automatisch)" % ("Fach 2" if treiber_fach2 else "Automatisch")
	var opts: Array = []
	if not treiber_fach2:
		opts.append(["Papierquelle fest auf „Fach 2“", _treiber_fach2])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Druckeinstellungen")


func _treiber_fach2() -> void:
	Game.add_time(10, "sicht")
	treiber_fach2 = true
	test_ok = false
	test_normal = false
	malus.append([-10, "Treiber fest auf Fach 2 – jeder Ausdruck landet auf dem teuren Briefbogen."])
	log_event("Treiber fest auf Fach 2 (Falle)")
	treiber()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testrechnung (zwei Seiten) aus KronFaktura drucken lassen", testrechnung])
	opts.append(["Normales Dokument (Einkaufsliste) drucken lassen", testnormal])
	if not getauscht:
		opts.append(["Briefbogen aus Fach 2 in Fach 1 umlegen, Normalpapier in Fach 2", tauschen])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testrechnung() -> void:
	Game.add_time(60, "sicht")
	if not rechnung_auf_briefbogen():
		last_line = "Rechnung kommt aus Fach 1 – weißes Papier, kein Kopf."
		if not befund_rechnung:
			befund_rechnung = true
			log_event("Testrechnung auf Normalpapier")
	elif not bb_modus:
		last_line = "Briefbogen ja – aber der Kopf steht auf Seite 2 hinter den AGB, Seite 1 ist die Rückseite."
	else:
		last_line = "Seite 1 mit Firmenkopf, Rückseite AGB. Meister: „Genau so!“"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Testrechnung richtig")
	talk_customer()


func testnormal() -> void:
	Game.add_time(45, "sicht")
	if normal_auf_briefbogen():
		last_line = "Die Einkaufsliste kommt auf dem Briefbogen. „Das ist Verschwendung!“"
	else:
		last_line = "Einkaufsliste auf weißem Normalpapier aus Fach 1."
		if _behoben() and not test_normal:
			test_normal = true
			log_event("Normales Dokument auf Normalpapier")
	talk_customer()


func tauschen() -> void:
	Game.add_time(90, "schrauben")
	getauscht = true
	test_ok = false
	test_normal = false
	malus.append([-10, "Briefbogen ins Standardfach gelegt – normale Ausdrucke landen auf dem Briefbogen."])
	last_line = "Briefbogen liegt jetzt in Fach 1."
	log_event("Papier getauscht (Falle)")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Fachtyp beim Nachfüllen prüfen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Papier rein heißt auch: am Gerät sagen, was drin liegt. Das schreibe ich Jonas auf den Drucker."
	log_event("Meister informiert (Fachtyp)")
	talk_customer()


func _behoben() -> bool:
	return fach2_typ == "Briefbogen" and bb_modus and not treiber_fach2 and not getauscht


func _ursache_bekannt() -> bool:
	return befund_rechnung and befund_fach


func admin_ziel() -> String:
	if not befund_rechnung:
		return "Gespräch: Testrechnung drucken"
	if not befund_fach:
		return "Werkstatt-PC: Weboberfläche Werkstatt-Laser > Papierfächer"
	if fach2_typ != "Briefbogen":
		return "Weboberfläche: Fach 2 Papiertyp Briefbogen"
	if not bb_modus:
		return "Weboberfläche: Briefbogenmodus ein"
	if fach2_auto:
		return "Weboberfläche: Fach 2 aus der automatischen Auswahl"
	if not test_ok or not test_normal:
		return "Gespräch: Testrechnung und normales Dokument"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_fach:
		return "Die Rechnung verlangt Papiertyp Briefbogen. Weiß der Drucker, dass in Fach 2 Briefbogen liegt?"
	return "Fachtyp am Gerät auf Briefbogen, für zweiseitige Rechnungen den Briefbogenmodus – und Fach 2 aus der Automatik für normale Ausdrucke."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"tausch":
			return getauscht
		"inst":
			return _behoben() and not fach2_auto
		"test1":
			return test_ok and test_normal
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
	var bronze: bool = rechnung_auf_briefbogen()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and not fach2_auto and test_normal and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Rechnungen kommen auf dem Briefbogen"],
		[_behoben(), "Fachtyp und Briefbogenmodus am Gerät, Treiber unverändert"],
		[test_ok, "Funktionstest: Testrechnung mit Kopf auf Seite 1"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Rückfall auf Fach 1 und Fachtyp belegt"],
		[not fach2_auto and test_normal, "Normale Ausdrucke bleiben auf Normalpapier"],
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
	var s := "Fragen: wie sieht die Rechnung aus (weiß), seit wann (gestern Fach 2 befüllt), ein- oder zweiseitig (zweiseitig). Papier nicht tauschen. "
	s += "Testrechnung (Fach 1), Weboberfläche: Fach 2 = Normalpapier, auf Briefbogen stellen, Briefbogenmodus ein, Fach 2 aus der automatischen Auswahl. "
	s += "Treiber nicht fest auf Fach 2. Testrechnung und normales Dokument drucken, Ticket, Meister informieren."
	return s
