class_name Fall628
extends FallAdmin
## Auftrag 6.28: „Etikettendrucker druckt einen weißen Strich durch alle Barcodes“ – Am Thermo-Etikettendrucker im
## Lager (fiktiv „Kronwerk LP-4“, 203 dpi, 832 Heizpunkte) ist ein Heizpunkt des Druckkopfs ausgefallen (Punkt 412):
## Jedes Etikett hat einen dünnen weißen Längsstrich, der quer liegende Barcode wird an derselben Stelle unterbrochen
## und ist nicht mehr lesbar. Methode: Etikett ansehen, Konfigurationsetikett (Punktmuster mit Lücke), Druckkopfstatus
## in den Druckeinstellungen am Werkstatt-PC (`werkstatt_pc_optionen()`: Punkt 412 offen, Laufleistung 41 km), Reinigen
## mit Isopropanol (hilft nicht), Druckkopf aus dem Ersatzteilkarton tauschen – Gerät aus, ESD-Armband (sonst je −5),
## danach kalibrieren, Testetikett und Scan.
## Barcode im Versandprogramm drehen (Strich läuft dann parallel zu den Balken) = Bronze. Fangfrage: neuer Drucker.
## Fehlerbild: peri-druckkopf-punkt. Koordinaten: Werkbank 2, Drucker im Gespräch.

const PUNKT := 412
const PUNKTE := 832

const FRAGEN_628 := [
	{"id": "seit", "frage": "Seit wann ist der Strich da?",
		"antwort": "Seit letzter Woche. Erst war er ganz fein, jetzt lesen die Scanner beim Paketdienst die Etiketten nicht mehr.",
		"notiz": "Seit einer Woche, immer an derselben Stelle."},
	{"id": "rolle", "frage": "Wurde die Rolle oder das Material gewechselt?",
		"antwort": "Nein, dieselben Etiketten wie immer. Jonas hat schon zwei neue Rollen probiert – gleicher Strich.",
		"notiz": "Material ausgeschlossen."},
	{"id": "alter", "frage": "Wie alt ist der Drucker, wie viel druckt er?",
		"antwort": "Drei Jahre, jeden Tag ein paar hundert Etiketten. Gereinigt hat ihn, glaube ich, noch nie einer.",
		"notiz": "Hohe Laufleistung, nie gereinigt."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Der ist hin – wir kaufen einen neuen Drucker.",
		"antwort": "Für einen Strich? Der hat 600 Euro gekostet. Gibt es da kein Ersatzteil?",
		"notiz": "Falle: Druckkopf ist ein Verschleißteil."},
]

const ZEILEN_628 := [
	{"id": "fa", "text": "Auftrag: Etikettendrucker LP-4 druckt weißen Längsstrich, Barcodes nicht lesbar"},
	{"id": "befund", "text": "Befund: Heizpunkt 412 des Druckkopfs offen (Konfigurationsetikett, Druckkopfstatus), Reinigung ohne Erfolg"},
	{"id": "rolle", "text": "Etikettenrolle getauscht, Fehler behoben"},
	{"id": "inst", "text": "Druckkopf getauscht (Gerät aus, ESD-Armband), Medium neu kalibriert"},
	{"id": "test1", "text": "Test: Testetikett ohne Strich, Barcode mit dem Handscanner gelesen"},
	{"id": "kunde", "text": "Meister informiert: Druckkopf regelmäßig mit Isopropanol reinigen"},
]

var kopf_neu := false
var gereinigt := false
var aus := false
var esd := false
var gedreht := false
var kalibriert := true
var befund_etikett := false
var befund_konfig := false
var befund_status := false
var test_ok := false


func _init() -> void:
	last_line = "Der Etikettendrucker im Lager druckt einen weißen Strich durch jeden Barcode. Der Paketdienst kann die Etiketten nicht scannen. Kriegst du das hin?"


func auftrag_id() -> String:
	return "6.28"


func titel() -> String:
	return "Auftrag 6.28: „Etikettendrucker druckt einen weißen Strich durch alle Barcodes“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_628


func ticket_zeilen() -> Array:
	return ZEILEN_628


func ticket_nr() -> String:
	return "#20261224-628"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder braucht den Versand bis zur Abholung am Nachmittag.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Druckeinstellungen LP-4: Druckkopfstatus", druckkopf_status]]


func druckkopf_status() -> void:
	Game.add_time(30, "sicht")
	var t := "Kronwerk LP-4 · Wartung · Druckkopf\n\nAuflösung: 203 dpi, %d Heizpunkte\n" % PUNKTE
	if kopf_neu:
		t += "Laufleistung: 0,1 km\nPunkteprüfung: alle Punkte in Ordnung"
	else:
		t += "Laufleistung: 41,3 km (Herstellerangabe: 50 km)\nPunkteprüfung: Punkt %d offen (Widerstand unendlich)" % PUNKT
		if not befund_status:
			befund_status = true
			log_event("Druckkopfstatus: Punkt %d offen" % PUNKT)
	Game.hud.show_dialog("Werkstatt-PC", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Druckeinstellungen")


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Gedrucktes Etikett ansehen", etikett])
	if not aus:
		opts.append(["Vorschubtaste halten, bis es einmal blinkt (Konfigurationsetikett)", konfig_etikett])
		opts.append(["Testetikett aus dem Versandprogramm drucken und scannen", testdruck])
		opts.append(["Drucker ausschalten", ausschalten])
	else:
		opts.append(["Drucker einschalten", einschalten])
	if not esd:
		opts.append(["ESD-Armband anlegen", armband])
	if not gereinigt:
		opts.append(["Druckkopf mit Isopropanol-Reinigungsstift reinigen", reinigen])
	if not kopf_neu:
		opts.append(["Druckkopf aus dem Ersatzteilkarton tauschen (Stecker lösen, Kopf ausklipsen)", tauschen])
	if not aus and not kalibriert:
		opts.append(["Vorschubtaste halten, bis es zweimal blinkt (Kalibrierung)", kalibrieren])
	if not gedreht and not kopf_neu:
		opts.append(["Barcode im Versandprogramm um 90° drehen", drehen])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func etikett() -> void:
	Game.add_time(30, "sicht")
	if kopf_neu:
		last_line = "Das Etikett ist sauber, schwarz und gleichmäßig."
	else:
		last_line = "Ein haarfeiner weißer Strich läuft in Druckrichtung durch das ganze Etikett – immer an derselben Stelle, mitten durch die Balken."
		befund_etikett = true
	talk_customer()


func konfig_etikett() -> void:
	Game.add_time(40, "messen")
	if kopf_neu:
		last_line = "Konfigurationsetikett: Das Punktmuster ist durchgehend."
	else:
		last_line = "Konfigurationsetikett: Im Treppenmuster der Heizpunkte fehlt eine Spalte – überall an derselben Stelle. Der Druckkopf, nicht das Material."
		if not befund_konfig:
			befund_konfig = true
			log_event("Konfigurationsetikett: Spalte im Punktmuster fehlt")
	talk_customer()


func ausschalten() -> void:
	Game.add_time(10, "schrauben")
	aus = true
	last_line = "Drucker ist aus, Netzstecker gezogen."
	talk_customer()


func einschalten() -> void:
	Game.add_time(15, "schrauben")
	aus = false
	last_line = "Drucker ist an, die LED leuchtet grün." if kalibriert else "Drucker ist an. Nach dem Kopftausch sollte man neu kalibrieren."
	talk_customer()


func armband() -> void:
	Game.add_time(15, "esd")
	esd = true
	last_line = "ESD-Armband sitzt, Klemme am Gehäuse."
	talk_customer()


func reinigen() -> void:
	Game.add_time(90, "reinigen")
	gereinigt = true
	last_line = "Die Heizzeile ist jetzt sauber. Ein Testdruck zeigt, ob es reicht."
	log_event("Druckkopf gereinigt")
	talk_customer()


func tauschen() -> void:
	Game.add_time(240, "schrauben")
	if not aus:
		malus.append([-5, "Druckkopf unter Spannung getauscht."])
		log_event("Druckkopf unter Spannung getauscht (Abzug)")
	if not esd:
		malus.append([-5, "Druckkopf ohne ESD-Armband angefasst."])
		log_event("Druckkopf ohne ESD-Armband getauscht (Abzug)")
	kopf_neu = true
	kalibriert = false
	test_ok = false
	last_line = "Neuer Druckkopf sitzt, Flachbandstecker eingerastet, Andruckhebel geschlossen."
	log_event("Druckkopf getauscht")
	talk_customer()


func kalibrieren() -> void:
	Game.add_time(30, "messen")
	kalibriert = true
	last_line = "Der Drucker zieht drei Etiketten durch und bleibt an der Lücke stehen. Kalibriert."
	log_event("Medium kalibriert")
	talk_customer()


func drehen() -> void:
	Game.add_time(60, "ticket")
	gedreht = true
	last_line = "Barcode steht jetzt längs – der Strich läuft parallel zu den Balken. Für den Paketdienst ist das Etikett aber nicht mehr normgerecht."
	log_event("Barcode gedreht (Notlösung)")
	talk_customer()


func _ergebnis() -> String:
	if kopf_neu and kalibriert:
		return "ok"
	if kopf_neu:
		return "versatz"
	if gedreht:
		return "gedreht"
	return "strich"


func testdruck() -> void:
	Game.add_time(45, "messen")
	match _ergebnis():
		"ok":
			last_line = "Testetikett ohne Strich, der Handscanner piept sofort."
			if not test_ok:
				test_ok = true
				log_event("Testetikett: gelesen")
		"versatz":
			last_line = "Kein Strich mehr, aber der Druck beginnt mitten auf dem Etikett. Erst kalibrieren."
		"gedreht":
			last_line = "Der Handscanner liest das gedrehte Etikett, der Strich ist aber noch da."
		_:
			last_line = "Wieder der weiße Strich%s. Der Handscanner gibt auf." % (" – auch nach dem Reinigen" if gereinigt else "")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Druckkopf als Verschleißteil, Reinigung)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also bei jedem Rollenwechsel einmal den Reinigungsstift drüber. Schreib ich ans Gerät."
	log_event("Meister informiert (Reinigung)")
	talk_customer()


func _behoben() -> bool:
	return kopf_neu and kalibriert


func _ursache_bekannt() -> bool:
	return befund_konfig and befund_status


func admin_ziel() -> String:
	if not befund_konfig:
		return "Gespräch: Konfigurationsetikett drucken"
	if not befund_status:
		return "Stehpult/Werkstatt-PC: Druckkopfstatus ansehen"
	if not kopf_neu:
		return "Gespräch: ausschalten, ESD-Armband, Druckkopf tauschen"
	if aus:
		return "Gespräch: Drucker einschalten"
	if not kalibriert:
		return "Gespräch: kalibrieren"
	if not test_ok:
		return "Gespräch: Testetikett drucken und scannen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_konfig:
		return "Ein Strich immer an derselben Stelle in Druckrichtung – das Punktmuster des Konfigurationsetiketts zeigt, ob ein Heizpunkt fehlt."
	return "Ein offener Heizpunkt lässt sich nicht wegputzen. Druckkopf nur ausgeschaltet und mit ESD-Armband tauschen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"rolle":
			return false
		"inst":
			return kopf_neu and kalibriert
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
	var bronze: bool = _ergebnis() in ["ok", "gedreht"]
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("seit") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Versandetiketten sind wieder lesbar"],
		[_behoben(), "Druckkopf getauscht und neu kalibriert"],
		[test_ok, "Funktionstest: Barcode mit dem Handscanner gelesen"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Konfigurationsetikett und Druckkopfstatus belegen den offenen Heizpunkt"],
		[asked.has("seit"), "Verlauf erfragt"],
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
	var s := "Fragen: seit wann (eine Woche, immer gleiche Stelle), Rolle gewechselt (nein, neue Rollen probiert), Alter (drei Jahre, nie gereinigt). Kein neuer Drucker. "
	s += "Etikett ansehen, Konfigurationsetikett (Spalte fehlt im Punktmuster), Druckkopfstatus am Werkstatt-PC (Punkt 412 offen). "
	s += "Ausschalten, ESD-Armband, Druckkopf aus dem Karton tauschen, einschalten, kalibrieren, Testetikett scannen. Ticket, Meister zur Reinigung informieren."
	return s
