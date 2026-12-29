class_name Fall622
extends FallAdmin
## Auftrag 6.22: „Etikettendrucker lässt nach dem Rollenwechsel jedes zweite Etikett leer“ – Im Lager wurde die Rolle des
## Thermo-Etikettendruckers (fiktiv „Kronwerk LP-4“) von 100 × 150 mm auf 100 × 50 mm gewechselt. Der Drucker hat die
## alte Etikettenlänge gespeichert (`kalib` 150 mm), der Treiber am Werkstatt-PC (Werkbank 2) steht noch auf 100 × 150.
## Ergebnis: Druck läuft über die Lücke, danach bleibt ein Etikett leer. Methode: Rolle ansehen (100 × 50, Lücke 3 mm),
## Konfigurationsetikett drucken (Vorschubtaste halten, einmal blinken), Medienkalibrierung (Vorschubtaste halten,
## zweimal blinken), Treiber-Etikettenformat 100 × 50 mm (`werkstatt_pc_optionen()`), Testetikett drucken und mit dem
## Handscanner prüfen. „An Etikett anpassen“ mit altem Format = Bronze (Barcode zu klein), Falle: Medientyp
## „Endlos“ (Druck über die Lücken, Abzug). Fangfrage: neuer Drucker. Fehlerbild: peri-etikett-kalibrierung.
## Koordinaten: Werkbank 2, Drucker im Gespräch.

const FRAGEN_622 := [
	{"id": "was", "frage": "Wie sehen die Etiketten aus?",
		"antwort": "Das erste ist halb bedruckt, der Rest läuft über die Lücke aufs nächste, und dann kommt eins ganz leer raus. Immer abwechselnd.",
		"notiz": "Druck über die Lücke, jedes zweite Etikett leer."},
	{"id": "seit", "frage": "Seit wann ist das so – wurde etwas getauscht?",
		"antwort": "Seit heute früh. Für das neue Versandprogramm haben wir die kleineren Etiketten eingelegt, 100 mal 50. Vorher waren es die großen.",
		"notiz": "Heute Rolle von 100 × 150 auf 100 × 50 mm gewechselt."},
	{"id": "anleitung", "frage": "Gibt es die Kurzanleitung zum Drucker?",
		"antwort": "Klebt innen im Deckel: Vorschubtaste halten – einmal Blinken Konfigurationsetikett, zweimal Blinken Kalibrierung.",
		"notiz": "Vorschubtaste: 1× blinken = Konfigurationsetikett, 2× = Kalibrierung."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Der Drucker ist hin, ich bestelle einen neuen.",
		"antwort": "Der hat gestern noch einwandfrei gedruckt. Mit den großen Etiketten.",
		"notiz": "Falle: Hardware tauschen, obwohl nur die Rolle gewechselt wurde."},
]

const ZEILEN_622 := [
	{"id": "fa", "text": "Auftrag: Etikettendrucker Lager druckt über die Lücke, jedes zweite Etikett leer"},
	{"id": "befund", "text": "Befund: Drucker kalibriert auf 150 mm, Treiber 100 × 150 mm, eingelegt 100 × 50 mm (Lücke 3 mm)"},
	{"id": "neu", "text": "Etikettendrucker defekt, Ersatz bestellt"},
	{"id": "inst", "text": "Medienkalibrierung durchgeführt, Treiber-Etikettenformat 100 × 50 mm"},
	{"id": "test1", "text": "Test: Testetikett passgenau, Barcode mit Handscanner gelesen"},
	{"id": "kunde", "text": "Meister informiert: nach jedem Rollenwechsel kalibrieren und Format prüfen"},
]

var kalib := 150
var format := "100x150"
var anpassen := false
var endlos := false
var befund_rolle := false
var befund_konfig := false
var befund_treiber := false
var befund_druck := false
var gedruckt_ok := false
var test_ok := false


func _init() -> void:
	last_line = "Der Etikettendrucker im Lager spinnt, seit wir die neuen Etiketten haben. Er hängt am Werkstatt-PC an Werkbank 2 – schaust du mal?"


func auftrag_id() -> String:
	return "6.22"


func titel() -> String:
	return "Auftrag 6.22: „Etikettendrucker lässt nach dem Rollenwechsel jedes zweite Etikett leer“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_622


func ticket_zeilen() -> Array:
	return ZEILEN_622


func ticket_nr() -> String:
	return "#20261224-622"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder druckt im Lager die Versandetiketten.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Druckeinstellungen „Kronwerk LP-4“", treiber]]


func _format_text(f: String) -> String:
	return f.replace("x", " × ") + " mm"


func treiber() -> void:
	Game.add_time(30, "sicht")
	if not befund_treiber:
		befund_treiber = true
		log_event("Treiber: Etikettenformat %s" % _format_text(format))
	var t := "Druckeinstellungen – Kronwerk LP-4 (USB001)\n\nEtikettenformat:  %s\nMedientyp:        %s\nSkalierung:       %s\nDruckgeschwindigkeit: 102 mm/s   Schwärzung: 15" % [_format_text(format), "Endlos" if endlos else "Etiketten mit Lücke (3 mm)", "An Etikett anpassen" if anpassen else "Keine (100 %)"]
	var opts: Array = []
	for f in ["100x50", "100x150", "62x29"]:
		if f != format:
			opts.append(["Etikettenformat %s" % _format_text(f), _format_setzen.bind(f)])
	opts.append(["Skalierung: %s" % ("Keine (100 %)" if anpassen else "An Etikett anpassen"), _anpassen_umschalten])
	opts.append(["Medientyp: %s" % ("Etiketten mit Lücke" if endlos else "Endlos"), _endlos_umschalten])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Druckeinstellungen")


func _format_setzen(f: String) -> void:
	Game.add_time(15, "sicht")
	format = f
	test_ok = false
	log_event("Treiber: Etikettenformat %s" % _format_text(f))
	treiber()


func _anpassen_umschalten() -> void:
	Game.add_time(10, "sicht")
	anpassen = not anpassen
	test_ok = false
	log_event("Treiber: Skalierung %s" % ("an Etikett anpassen" if anpassen else "keine"))
	treiber()


func _endlos_umschalten() -> void:
	Game.add_time(10, "sicht")
	endlos = not endlos
	test_ok = false
	if endlos:
		malus.append([-5, "Medientyp „Endlos“: Der Drucker ignoriert die Lücken und druckt darüber."])
	log_event("Treiber: Medientyp %s" % ("Endlos (Falle)" if endlos else "Etiketten mit Lücke"))
	treiber()


## Was kommt aus dem Drucker? "ok", "klein" (angepasst), "lauf" (über Lücke) oder "endlos".
func _ergebnis() -> String:
	if endlos:
		return "endlos"
	if kalib != 50:
		return "lauf"
	if format == "100x50":
		return "ok"
	if anpassen and format == "100x150":
		return "klein"
	return "lauf"


func _behoben() -> bool:
	return _ergebnis() == "ok"


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Rolle und Etiketten ansehen", rolle])
	opts.append(["Vorschubtaste halten, bis es einmal blinkt (Konfigurationsetikett)", konfig_etikett])
	opts.append(["Vorschubtaste halten, bis es zweimal blinkt (Kalibrierung)", kalibrieren])
	opts.append(["Testetikett aus dem Versandprogramm drucken", testdruck])
	opts.append(["Testetikett mit dem Handscanner prüfen", scannen])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func rolle() -> void:
	Game.add_time(30, "sicht")
	befund_rolle = true
	last_line = "Auf dem Rollenkern steht: „100 × 50 mm, Lücke 3 mm, 1000 Etiketten, Thermodirekt“. Die alte Rolle im Regal: 100 × 150 mm."
	log_event("Rolle: 100 × 50 mm, Lücke 3 mm")
	talk_customer()


func konfig_etikett() -> void:
	Game.add_time(30, "sicht")
	befund_konfig = true
	last_line = "Konfigurationsetikett: „Medium: Lücke · Etikettenlänge %d mm · Sensor: Durchlicht · Firmware 3.2“." % kalib
	log_event("Konfigurationsetikett: Etikettenlänge %d mm" % kalib)
	talk_customer()


func kalibrieren() -> void:
	Game.add_time(25, "sicht")
	kalib = 50
	test_ok = false
	last_line = "Der Drucker schiebt drei Etiketten vor und stoppt genau an der Abrisskante. LED grün."
	log_event("Medienkalibrierung: Etikettenlänge 50 mm gelernt")
	talk_customer()


func testdruck() -> void:
	Game.add_time(30, "sicht")
	match _ergebnis():
		"ok":
			last_line = "Das Etikett sitzt genau: Adresse, Sendungsnummer, Barcode – alles drauf, nichts über die Lücke."
			gedruckt_ok = true
		"klein":
			last_line = "Alles auf einem Etikett – aber winzig, auf ein Drittel geschrumpft. Der Barcode ist kaum zu erkennen."
		"endlos":
			last_line = "Der Drucker druckt stur durch, mitten über die Lücken. Zwei halbe Etiketten pro Adresse."
		_:
			last_line = "Wieder: Oben das halbe Etikett, der Rest über die Lücke, dann " + ("ein leeres." if kalib != 50 else "zwei Etiketten mit dem Rest.")
	if not befund_druck:
		befund_druck = true
		log_event("Testdruck: %s" % _ergebnis())
	talk_customer()


func scannen() -> void:
	Game.add_time(20, "sicht")
	if not gedruckt_ok and _ergebnis() != "klein":
		last_line = "Der Scanner piept nicht – auf dem Etikett ist kein ganzer Barcode."
	elif _ergebnis() == "klein":
		last_line = "Der Scanner brummt nur: Barcode zu klein, Striche verlaufen."
	elif _behoben():
		last_line = "Piep – „SN 4401 2026 1224 07“. Passt zur Sendung."
		if not test_ok:
			test_ok = true
			log_event("Testetikett: Barcode gelesen")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (nach Rollenwechsel kalibrieren)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also bei jeder neuen Rollengröße: Taste halten bis zweimal blinken und das Format im Treiber anpassen. Schreib ich auf den Drucker."
	log_event("Meister informiert (Kalibrierung nach Rollenwechsel)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_rolle and befund_konfig and befund_treiber


func admin_ziel() -> String:
	if not befund_druck:
		return "Testetikett drucken (Gespräch)."
	if not befund_rolle:
		return "Rolle ansehen (Gespräch)."
	if not befund_konfig:
		return "Konfigurationsetikett drucken: Vorschubtaste halten, einmal blinken."
	if kalib != 50:
		return "Drucker kalibrieren: Vorschubtaste halten, zweimal blinken."
	if format != "100x50":
		return "Stehpult, Werkstatt-PC: Druckeinstellungen, Etikettenformat 100 × 50 mm."
	if not test_ok:
		return "Testetikett drucken und scannen (Gespräch)."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if kalib != 50:
		return "Ein Etikettendrucker merkt sich die Etikettenlänge. Nach einer neuen Rollengröße muss er sie neu lernen (Kalibrierung)."
	return "Der Treiber muss dasselbe Format kennen wie die Rolle – sonst passt der Inhalt nicht aufs Etikett."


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
	var bronze: bool = _ergebnis() in ["ok", "klein"]
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("seit") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Etiketten laufen nicht mehr über die Lücke"],
		[_behoben(), "Kalibriert und Treiber auf 100 × 50 mm (nicht skaliert, nicht endlos)"],
		[test_ok, "Funktionstest: Barcode mit dem Handscanner gelesen"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Rolle, Konfigurationsetikett und Treiber verglichen"],
		[asked.has("seit"), "Rollenwechsel erfragt"],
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
	var s := "Fragen: wie sehen die Etiketten aus, seit wann (Rollenwechsel 100 × 150 auf 100 × 50), wo ist die Kurzanleitung. Keinen neuen Drucker bestellen. "
	s += "Testetikett drucken, Rolle ansehen, Konfigurationsetikett (Länge 150 mm). Vorschubtaste bis zweimal blinken = Kalibrierung. "
	s += "Werkstatt-PC: Druckeinstellungen Etikettenformat 100 × 50 mm (nicht skalieren, nicht endlos). Testetikett drucken, Barcode scannen. Ticket, Meister informieren."
	return s
