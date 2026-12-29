class_name Fall635
extends FallAdmin
## Auftrag 6.35: „Neuer Toner drin – Drucker druckt nur leere Seiten“ – Azubi Jonas hat am Werkstatt-Laser die
## Tonerkartusche TN-400 getauscht und den Versiegelungsstreifen (orange Lasche, Folie über der Tonerausgabe) nicht
## gezogen. Der Chip meldet 100 %, die Seiten kommen leer oder fast leer heraus.
## Methode: Testseite (fast leer), Weboberfläche über den Werkstatt-PC (Toner 100 %, „Tonerkartusche ersetzt heute 09:12“),
## Frontklappe öffnen, Trommeleinheit mit Toner herausnehmen und ansehen (Lasche), Streifen ganz herausziehen, Kartusche
## waagerecht schwenken (Sonderleistung: sonst blasse erste Seiten), einsetzen, Klappe zu, Testseite.
## Fallen: Tonerzähler zurücksetzen (−5, ändert nichts), Bildtrommel abwischen (−10, Fingerabdruck = Fleck).
## Fangfrage: Toner leer, neuen bestellen. Fehlerbild: per-toner-siegel. Koordinaten: Werkstatt-Laser neben dem Rack.
const FRAGEN_635 := [
	{"id": "was", "frage": "Was passiert, wenn du druckst?",
		"antwort": "Das Blatt kommt raus, aber es ist leer. Ganz schwach sieht man vielleicht die Überschrift.",
		"notiz": "Leere bzw. fast leere Seiten."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit heute früh. Der Drucker hat „Toner ersetzen“ gemeldet, und ich habe den neuen aus dem Karton eingesetzt.",
		"notiz": "Seit dem Tonerwechsel heute früh (Jonas)."},
	{"id": "wie", "frage": "Wie genau hast du die Kartusche eingesetzt?",
		"antwort": "Aus der Tüte raus, in die Trommel geklickt, rein in den Drucker. Da war noch so eine orange Lasche dran, die habe ich gelassen.",
		"notiz": "Orange Lasche nicht entfernt."},
	# Fangfrage
	{"id": "leer", "falle": true, "frage": "Der neue Toner ist wohl auch leer, ich bestelle einen anderen.",
		"antwort": "Der Drucker sagt doch 100 %. Und der war original verpackt.",
		"notiz": "Falle: Toner ist voll."},
]

const ZEILEN_635 := [
	{"id": "fa", "text": "Auftrag: Werkstatt-Laser druckt nach dem Tonerwechsel leere Seiten"},
	{"id": "befund", "text": "Befund: Toner 100 %, Versiegelungsstreifen der neuen Kartusche nicht gezogen"},
	{"id": "zaehler", "text": "Tonerzähler zurückgesetzt"},
	{"id": "inst", "text": "Versiegelungsstreifen gezogen, Kartusche geschwenkt und wieder eingesetzt"},
	{"id": "test1", "text": "Test: Testseite gleichmäßig schwarz und scharf"},
	{"id": "kunde", "text": "Meister/Jonas informiert: beim Tonerwechsel die Lasche ganz herausziehen"},
]

var siegel := true
var geschwenkt := false
var draussen := false
var klappe_offen := false
var fleck := false
var zaehler := false
var befund_druck := false
var befund_web := false
var befund_sicht := false
var test_ok := false


func _init() -> void:
	last_line = "Jonas hat heute früh den Toner gewechselt, und jetzt kommen nur noch leere Seiten raus. Kannst du da mal draufschauen?"


func auftrag_id() -> String:
	return "6.35"


func titel() -> String:
	return "Auftrag 6.35: „Neuer Toner drin – Drucker druckt nur leere Seiten“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_635


func ticket_zeilen() -> Array:
	return ZEILEN_635


func ticket_nr() -> String:
	return "#20261225-635"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder ist für den Werkstatt-Laser zuständig, Azubi Jonas hat den Toner gewechselt.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Weboberfläche Werkstatt-Laser > Verbrauchsmaterial", weboberflaeche]]


## Was steht auf einer Testseite?
func druckbild() -> String:
	if draussen or klappe_offen:
		return "fehler"
	if siegel:
		return "leer"
	if fleck:
		return "fleck"
	if not geschwenkt:
		return "blass"
	return "gut"


func weboberflaeche() -> void:
	Game.add_time(15, "sicht")
	if not befund_web:
		befund_web = true
		log_event("Weboberfläche: Toner 100 %")
	var t := "Werkstatt-Laser · Verbrauchsmaterial\n\nToner TN-400 (schwarz): %s\nTrommel DR-400: 38 %% Restlebensdauer\n\nEreignisse:\n  heute 09:12  Tonerkartusche ersetzt (neue Kartusche erkannt)\n  heute 09:03  Toner ersetzen" % ("100 % (Zähler zurückgesetzt)" if zaehler else "100 %")
	var opts: Array = []
	if not zaehler:
		opts.append(["Tonerzähler zurücksetzen", _zaehler])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Werkstatt-Laser")


func _zaehler() -> void:
	Game.add_time(10, "sicht")
	zaehler = true
	malus.append([-5, "Tonerzähler zurückgesetzt – die Restmengenanzeige stimmt nicht mehr, gedruckt wird trotzdem nichts."])
	log_event("Tonerzähler zurückgesetzt (Falle)")
	weboberflaeche()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not klappe_offen:
		opts.append(["Testseite drucken", testseite])
		opts.append(["Frontklappe öffnen", _klappe.bind(true)])
	elif not draussen:
		opts.append(["Trommeleinheit mit Toner herausnehmen und ansehen", _herausnehmen])
		opts.append(["Frontklappe schließen", _klappe.bind(false)])
	else:
		if siegel:
			opts.append(["Orange Lasche fassen, Versiegelungsstreifen ganz herausziehen", _streifen])
		if not geschwenkt:
			opts.append(["Kartusche fünf- bis sechsmal waagerecht schwenken", _schwenken])
		if not fleck:
			opts.append(["Grüne Bildtrommel mit dem Finger sauber wischen", _wischen])
		opts.append(["Einheit wieder einsetzen", _einsetzen])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testseite() -> void:
	Game.add_time(40, "sicht")
	match druckbild():
		"leer":
			last_line = "Testseite: weiß. Nur ganz blass ahnt man die Überschrift „Druckqualität“."
			if not befund_druck:
				befund_druck = true
				log_event("Testseite: leer")
		"fleck":
			last_line = "Testseite: schwarz und scharf – aber alle 94 mm ein grauer Fleck. Der Fingerabdruck auf der Trommel."
		"blass":
			last_line = "Testseite: lesbar, aber links blass und streifig. Der Toner ist noch nicht verteilt."
		"gut":
			last_line = "Testseite: gleichmäßig schwarz, Raster und Schrift scharf. Passt."
			if _behoben() and not test_ok:
				test_ok = true
				log_event("Testseite: gut")
		_:
			last_line = "Display: „Abdeckung offen“ bzw. „Keine Trommel“."
	talk_customer()


func _klappe(offen: bool) -> void:
	Game.add_time(10, "sicht")
	klappe_offen = offen
	last_line = "Frontklappe offen. Die Trommeleinheit mit der Kartusche sitzt mittig." if offen else "Frontklappe zu. Display: „Bereit“."
	talk_customer()


func _herausnehmen() -> void:
	Game.add_time(20, "sicht")
	draussen = true
	if siegel:
		last_line = "An der Kartusche hängt seitlich eine orange Lasche, darunter verschließt eine Folie den Tonerschlitz. Kein Toner auf der Walze."
		if not befund_sicht:
			befund_sicht = true
			log_event("Sichtprüfung: Versiegelungsstreifen noch drin")
	else:
		last_line = "Kartusche und Trommel liegen auf einem Blatt Papier vor dir."
	talk_customer()


func _streifen() -> void:
	Game.add_time(20, "sicht")
	siegel = false
	test_ok = false
	last_line = "Ein gut 60 cm langer Folienstreifen kommt heraus, etwas Tonerstaub auf dem Papier. Der Schlitz ist frei."
	log_event("Versiegelungsstreifen gezogen")
	talk_customer()


func _schwenken() -> void:
	Game.add_time(15, "sicht")
	geschwenkt = true
	test_ok = false
	last_line = "Kartusche fünfmal sanft von links nach rechts geschwenkt, damit sich der Toner verteilt."
	log_event("Kartusche geschwenkt")
	talk_customer()


func _wischen() -> void:
	Game.add_time(10, "sicht")
	fleck = true
	test_ok = false
	malus.append([-10, "Bildtrommel mit dem Finger berührt – Hautfett auf der Trommel druckt alle 94 mm einen Fleck."])
	last_line = "Auf der grünen Walze bleibt ein matter Fingerabdruck."
	log_event("Bildtrommel angefasst (Falle)")
	talk_customer()


func _einsetzen() -> void:
	Game.add_time(15, "sicht")
	draussen = false
	last_line = "Trommeleinheit eingerastet. Klappe noch offen."
	talk_customer()


func informieren_text() -> String:
	return "Meister und Jonas informieren (Lasche beim Wechsel ziehen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Jonas sagt, die Lasche sah aus wie ein Griff. Ich klebe einen Zettel in den Tonerkarton."
	log_event("Meister informiert (Versiegelungsstreifen)")
	talk_customer()


func _behoben() -> bool:
	return druckbild() == "gut" or druckbild() == "blass"


func _ursache_bekannt() -> bool:
	return befund_druck and befund_web and befund_sicht


func admin_ziel() -> String:
	if not befund_druck:
		return "Gespräch: Testseite drucken"
	if not befund_web:
		return "Werkstatt-PC: Weboberfläche > Verbrauchsmaterial"
	if not befund_sicht:
		return "Gespräch: Frontklappe öffnen, Einheit herausnehmen und ansehen"
	if siegel:
		return "Versiegelungsstreifen ganz herausziehen"
	if klappe_offen or draussen:
		return "Einheit einsetzen, Klappe schließen"
	if not test_ok:
		return "Gespräch: Testseite"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_sicht:
		return "Der Chip sagt 100 %, die Seite ist leer. Kommt der Toner überhaupt aus der Kartusche? Schau sie dir an."
	return "Neue Kartuschen sind versiegelt: Lasche ganz herausziehen, Kartusche schwenken, Trommel nicht anfassen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"zaehler":
			return zaehler
		"inst":
			return not siegel and geschwenkt and not draussen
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
	var bronze: bool = not siegel and not draussen and not klappe_offen
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and geschwenkt and not fleck and asked.has("wie") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Drucker druckt wieder"],
		[_behoben(), "Versiegelungsstreifen gezogen, Einheit eingesetzt"],
		[test_ok, "Funktionstest: Testseite"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Testseite, Anzeige 100 % und Lasche belegt"],
		[geschwenkt and not fleck and asked.has("wie"), "Toner verteilt, Trommel unberührt, Ablauf erfragt"],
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
	var s := "Fragen: was (leere Seiten), seit wann (Tonerwechsel heute früh), wie eingesetzt (orange Lasche gelassen). Toner nicht neu bestellen. "
	s += "Testseite (leer), Weboberfläche (Toner 100 %, Kartusche ersetzt 09:12), Klappe öffnen, Einheit herausnehmen: Versiegelungsstreifen. "
	s += "Streifen ganz herausziehen, Kartusche schwenken, Trommel nicht anfassen, einsetzen, Klappe zu. Zähler nicht zurücksetzen. Testseite, Ticket, Meister informieren."
	return s
