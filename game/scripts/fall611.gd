class_name Fall611
extends FallAdmin
## Auftrag 6.11: „Ausdrucke haben Punkte im gleichen Abstand“ – interner Auftrag: Auf allen Seiten des Werkstatt-
## Lasers stehen graue Punkte, die sich senkrecht alle 94 mm wiederholen. Ein Wiederholfehler kommt von einer Walze,
## deren Umfang dem Abstand entspricht – hier die Bildtrommel (30 214 Seiten, Ende der Lebensdauer). Der Toner hat noch
## 35 %. Methode: Druckqualitätsseite, Abstand mit dem Wiederholfehler-Lineal (Verbrauchsmaterial und Wartung)
## abgleichen, Frontklappe auf, Einheit heraus, Toner in die neue Trommeleinheit umsetzen, einsetzen, Trommelzähler
## zurücksetzen, Druckqualitätsseite prüfen. Fallen: Toner tauschen (hilft nicht, kostet), nur den Zähler
## zurücksetzen. Fehlerbild: peri-trommel. Koordinaten: DruckerTrommel am Werkstatt-Laser, PC auf Werkbank 2.

const FRAGEN_611 := [
	{"id": "was", "frage": "Wie sehen die Ausdrucke aus?",
		"antwort": "Lesbar, aber überall kleine graue Punkte, immer untereinander. Kunden haben schon nach dem Angebot gefragt, ob das Fliegendreck ist.",
		"notiz": "Punkte senkrecht untereinander, gleichmäßig: Wiederholfehler – Abstand messen."},
	{"id": "toner", "frage": "Wurde der Toner kürzlich gewechselt?",
		"antwort": "Im Oktober, da war eine neue Kassette dran. Die Trommel? Keine Ahnung, ob die je getauscht wurde.",
		"notiz": "Toner 10/2026 neu, Trommel vermutlich noch die erste."},
	{"id": "ersatz", "frage": "Haben wir Verbrauchsmaterial da?",
		"antwort": "Im Karton vor dem Drucker liegen eine Trommel und ein Toner.",
		"notiz": "Ersatz-Trommeleinheit DR-400 und Toner TN-400 im Karton."},
	# Fangfrage
	{"id": "neu_toner", "falle": true, "frage": "Ich setze einfach den neuen Toner ein, das ist doch meistens der Toner, oder?",
		"antwort": "Der ist doch erst zwei Monate alt? Der neue kostet über 80 Euro …",
		"notiz": "Falle: Erst den Wiederholfehler zuordnen, nicht auf Verdacht tauschen."},
]

const ZEILEN_611 := [
	{"id": "fa", "text": "Meldung: Werkstatt-Laser druckt graue Punkte in gleichem Abstand"},
	{"id": "befund", "text": "Befund: Wiederholfehler alle 94 mm = Bildtrommel, Trommel 30 214 Seiten (Ende der Lebensdauer)"},
	{"id": "toner", "text": "Tonerkassette getauscht"},
	{"id": "inst", "text": "Trommeleinheit DR-400 getauscht (Toner umgesetzt), Trommelzähler zurückgesetzt"},
	{"id": "test1", "text": "Test: Druckqualitätsseite ohne Punkte"},
	{"id": "kunde", "text": "Meister informiert: alte Trommel zur Rücknahme, Trommel nachbestellen"},
]

var muster_vorher := false   ## Druckqualitätsseite mit Punkten gesehen
var lineal := false          ## Verbrauchsmaterial/Wiederholfehler-Lineal gelesen
var toner_getauscht := false
var zaehler_falsch := false  ## Zähler bei alter Trommel zurückgesetzt
var test_ok := false


func _init() -> void:
	last_line = "Moin! Der Laser druckt auf jede Seite graue Punkte. Immer untereinander, wie mit dem Lineal."


func auftrag_id() -> String:
	return "6.11"


func titel() -> String:
	return "Auftrag 6.11: „Ausdrucke haben Punkte im gleichen Abstand“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_611


func ticket_zeilen() -> Array:
	return ZEILEN_611


func ticket_nr() -> String:
	return "#20261222-611"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der Werkstatt-Laser druckt graue Punkte.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


func _drucker() -> Drucker:
	return Game.net.drucker if Game.net else null


func _t() -> DruckerTrommel:
	var dr := _drucker()
	return dr.trommel if dr else null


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
	var dr := _drucker()
	if dr:
		DruckerTrommel.new().baue(dr)
		dr.ausgabe = ["Angebot Nr. 2026-1187, 2 Seiten, lesbar. Darüber kleine graue Punkte senkrecht übereinander in gleichem Abstand."]


func _exit_tree() -> void:
	super()
	var dr := _drucker()
	if dr:
		if is_instance_valid(dr.trommel):
			dr.trommel.queue_free()
		dr.trommel = null
		dr.ausgabe = []


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir! Der Drucker steht neben dem Serverschrank, der Karton davor."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Drucker neben dem Serverschrank, Bedienfeld [E]." % ticket_nr())


func trommel_geaendert(was: String, wert: bool) -> void:
	match was:
		"seite":
			if wert and not muster_vorher:
				muster_vorher = true
				log_event("Druckqualitätsseite: graue Punkte alle 94 mm")
			test_ok = not wert and _t().trommel == "neu"
			if test_ok:
				log_event("Druckqualitätsseite ohne Punkte")
		"wartung":
			if not lineal:
				lineal = true
				log_event("Verbrauchsmaterial gelesen: Trommel Ende der Lebensdauer, 94 mm = Bildtrommel")
		"toner":
			if not toner_getauscht:
				toner_getauscht = true
				malus.append([-5, "Toner ohne Not getauscht (35 % Rest, 80 Euro)."])
				log_event("Neue Tonerkassette eingesetzt")
		"trommel":
			test_ok = false
			log_event("Toner in die neue Trommeleinheit umgesetzt")
		"zaehler":
			if not wert and not zaehler_falsch:
				zaehler_falsch = true
				malus.append([-10, "Trommelzähler ohne Tausch zurückgesetzt: Warnung weg, Fehler bleibt."])
			log_event("Trommelzähler zurückgesetzt%s" % ("" if wert else " (alte Trommel!)"))
		"raus":
			log_event("Trommeleinheit aus dem Drucker genommen")


func _behoben() -> bool:
	var t := _t()
	return t != null and t.trommel == "neu" and t.bereit()


func _sauber() -> bool:
	var t := _t()
	return _behoben() and t.zaehler_reset and t.trommel_seiten < 1000


func _ursache_bekannt() -> bool:
	return lineal or muster_vorher


func informieren_text() -> String:
	return "Meister informieren (Rücknahme, Trommel nachbestellen)"


func inform() -> void:
	informed = true
	add_time(40)
	last_line = "Trommel, nicht Toner – gut zu wissen. Ich bestelle gleich eine neue auf Vorrat. Danke!"
	log_event("Meister informiert (Trommel, Rücknahme, Nachbestellung)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Wie sehen die Ausdrucke aus?"
	var t := _t()
	if not muster_vorher and t.trommel == "alt":
		return "Am Drucker [E]: Druckqualitätsseite drucken und den Abstand der Punkte ansehen."
	if not lineal and t.trommel == "alt":
		return "Bedienfeld: Verbrauchsmaterial und Wartung – welches Teil hat 94 mm Umfang?"
	if t.trommel == "alt":
		return "Frontklappe öffnen, Trommeleinheit herausziehen, am Karton Toner in die neue Trommel umsetzen."
	if not t.bereit():
		return "Einheit einsetzen, Frontklappe schließen."
	if not t.zaehler_reset or t.trommel_seiten > 1000:
		return "Bedienfeld: Trommelzähler zurücksetzen."
	if not test_ok:
		return "Druckqualitätsseite drucken und prüfen."
	return "Ticket [N], Meister informieren, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not lineal:
		return "Gleiche Fehler in gleichem Abstand kommen von einer Walze. Der Abstand entspricht ihrem Umfang – die Tabelle steht unter „Verbrauchsmaterial und Wartung“."
	if _t().trommel == "alt":
		return "94 mm = Bildtrommel. Der Toner (35 %) bleibt: grüner Hebel, Toner in die neue Trommeleinheit setzen."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return lineal and muster_vorher
		"toner":
			return toner_getauscht
		"inst":
			return _sauber()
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
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = _sauber() and test_ok and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var methode: bool = muster_vorher and lineal and doc.get("befund", false) and not toner_getauscht
	var gold: bool = silver and methode and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Neue Trommeleinheit eingesetzt, Klappe zu"],
		[_sauber(), "Trommelzähler zurückgesetzt"],
		[test_ok, "Funktionstest: Druckqualitätsseite ohne Punkte"],
		[doc_core, "Ticket: Meldung und Tausch dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[methode, "Sonderleistung: Wiederholfehler gemessen und zugeordnet, Toner nicht unnötig getauscht"],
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
	var s := "Fragen: wie sehen die Ausdrucke aus (Punkte untereinander), wann kam der Toner (Oktober), Ersatz da (Trommel und Toner im Karton). "
	s += "Bedienfeld: Druckqualitätsseite – Punkte alle 94 mm. Verbrauchsmaterial und Wartung: 94 mm = Bildtrommel, Trommel 30 214 Seiten, Toner 35 %. "
	s += "Frontklappe auf, Einheit herausziehen, Toner per grünem Hebel in die neue Trommeleinheit umsetzen, einsetzen, Klappe zu, Trommelzähler zurücksetzen. "
	s += "Druckqualitätsseite: keine Punkte. Toner nicht tauschen, nicht nur den Zähler zurücksetzen. Ticket, Meister informieren (Rücknahme, Nachbestellung)."
	return s
