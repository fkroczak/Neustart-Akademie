class_name Fall65
extends FallAdmin
## Auftrag 6.5: „Druckauftrag hängt, nichts kommt raus“ – interner Auftrag: Am Werkstatt-PC auf Werkbank 2 hängt eine
## beschädigte Rechnung in der Druckwarteschlange („Fehler – Wird gedruckt“), zwei Lieferscheine warten dahinter.
## Abbrechen bleibt bei „Wird gelöscht“ stehen, ein PC-Neustart lädt die Spool-Datei wieder. Der Drucker selbst ist in
## Ordnung (vom Laptop des Meisters druckt er). Methode: Druckverwaltung > Warteschlange, Dienst Druckwarteschlange
## beenden (services.msc oder „net stop spooler“), Spool-Ordner leeren („del %systemroot%\system32\spool\printers\*.*“),
## Dienst starten, Testseite, die zwei Lieferscheine neu drucken lassen. Falle: Treiber neu installieren.
## Fehlerkatalog: per-spooler. Koordinaten: Werkstatt-PC am Stellplatz von Werkbank 2 an Dose WB2-1.

const FRAGEN_65 := [
	{"id": "was", "frage": "Was genau passiert?",
		"antwort": "Seit heute früh kommt aus dem Laser nichts mehr. In der Warteschlange hängt eine Rechnung, Abbrechen bringt nichts.",
		"notiz": "Ein Auftrag hängt und blockiert alle folgenden; Abbrechen wirkt nicht."},
	{"id": "andere", "frage": "Drucken andere Geräte auf dem Laser?",
		"antwort": "Ja, der Meister druckt vom Laptop ganz normal.",
		"notiz": "Drucker und Netz in Ordnung: Fehler in der Warteschlange am Werkstatt-PC."},
	{"id": "neustart", "frage": "Was wurde schon versucht?",
		"antwort": "Ich hab den PC zweimal neu gestartet. Die Rechnung ist danach immer noch drin.",
		"notiz": "Neustart hilft nicht: Der Auftrag liegt als Spool-Datei auf der Platte und wird neu geladen."},
	{"id": "welche", "frage": "Was wartet noch in der Schlange?",
		"antwort": "Hinter der Rechnung zwei Lieferscheine, die brauche ich heute noch.",
		"notiz": "Nach dem Leeren die Lieferscheine LS-4471 und LS-4472 erneut drucken."},
	# Fangfrage
	{"id": "treiber", "falle": true, "frage": "Soll ich den Druckertreiber neu installieren?",
		"antwort": "Hat der Meister gestern schon gemacht. Hat nichts gebracht.",
		"notiz": "Falle: Der Treiber ist in Ordnung; der Auftrag hängt in der Warteschlange."},
]

const ZEILEN_65 := [
	{"id": "fa", "text": "Anfrage: Werkstatt-PC druckt nicht, Auftrag hängt in der Warteschlange"},
	{"id": "befund", "text": "Befund: Drucker vom Laptop erreichbar, beschädigter Auftrag blockiert die Druckwarteschlange am PC"},
	{"id": "treiber", "text": "Druckertreiber neu installiert"},
	{"id": "inst", "text": "Dienst Druckwarteschlange beendet, Spool-Ordner geleert, Dienst gestartet"},
	{"id": "toner", "text": "Tonerkartusche getauscht"},
	{"id": "test1", "text": "Test: Testseite gedruckt"},
	{"id": "kunde", "text": "Jonas informiert: die zwei Lieferscheine erneut drucken"},
]

var sp: Druckspooler = null
var angesehen := false        ## Warteschlange mit dem hängenden Auftrag gesehen
var geleert := false
var test_ok := false


func _init() -> void:
	last_line = "Hi! Der Werkstatt-PC druckt nicht mehr. Da hängt eine Rechnung fest, und die lässt sich nicht löschen."


func auftrag_id() -> String:
	return "6.5"


func titel() -> String:
	return "Auftrag 6.5: „Druckauftrag hängt, nichts kommt raus“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_65


func ticket_zeilen() -> Array:
	return ZEILEN_65


func ticket_nr() -> String:
	return "#20261222-65"


func kunde() -> Dictionary:
	return {"name": "Jonas", "kuerzel": "JA", "rolle": "Auszubildender (intern)",
		"info": "Jonas ist Azubi im ersten Lehrjahr. Am Werkstatt-PC hängt ein Druckauftrag.", "farbe": Color(0.3, 0.3, 0.45)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


func _drucker() -> Drucker:
	return Game.net.drucker if Game.net else null


## Werkstatt-PC auf Werkbank 2 an Dose WB2-1; Spooler mit hängendem Auftrag am Werkstatt-Laser.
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
	sp = Druckspooler.neu_mit_haenger()
	pc.os_started.connect(sp.pc_neustart)
	var dr := _drucker()
	if dr:
		dr.spooler = sp


func _exit_tree() -> void:
	super()
	var dr := _drucker()
	if dr:
		dr.spooler = null


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke! Der PC auf Werkbank 2 ist an, der Laser steht neben dem Serverschrank."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Werkstatt-PC auf Werkbank 2, Druckverwaltung: printmanagement.msc." % ticket_nr())


func warteschlange_angesehen() -> void:
	if sp.blockiert() and not angesehen:
		angesehen = true
		log_event("Warteschlange: Rechnung RE-2026-1288 hängt (Fehler – Wird gedruckt)")


func spool_geleert(_n: int) -> void:
	geleert = true
	test_ok = false


func spooler_dienst(_an: bool) -> void:
	test_ok = false


func drucker_testseite(ok: bool) -> void:
	if ok and _behoben() and not test_ok:
		test_ok = true
		log_event("Testseite gedruckt")


func _behoben() -> bool:
	return sp != null and sp.dienst_an and not sp.blockiert()


func _ursache_bekannt() -> bool:
	return angesehen


func informieren_text() -> String:
	return "Hinweis: Lieferscheine erneut drucken"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Ach so, die Lieferscheine sind mit weg. Die drucke ich gleich noch mal. Danke!"
	log_event("Jonas informiert (Warteschlange geleert, Lieferscheine neu drucken)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Jonas am Tresen ansprechen: Was geht nicht?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	if not angesehen:
		return "Druckverwaltung (printmanagement.msc) > Warteschlange öffnen."
	if not _behoben():
		return "Die Warteschlange leeren: Dienst beenden, Spool-Dateien löschen, Dienst starten."
	if not test_ok:
		return "Testseite drucken."
	return "Ticket [N], Hinweis an Jonas, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was genau, drucken andere Geräte, was wurde schon versucht, was wartet noch?"
	if not angesehen:
		return "In der Druckverwaltung „Warteschlange öffnen“: Was steht ganz oben, und lässt es sich abbrechen?"
	if not _behoben():
		if sp.dienst_an and not geleert:
			return "Hängt ein Auftrag fest, hält der Dienst „Druckwarteschlange“ seine Datei offen. Erst den Dienst beenden (services.msc oder „net stop spooler“), dann „del %systemroot%\\system32\\spool\\printers\\*.*“."
		if not sp.dienst_an:
			return "Der Dienst ist beendet: Spool-Dateien löschen, dann den Dienst wieder starten (services.msc oder „net start spooler“)."
		return "Die Spool-Datei liegt noch da: Dienst beenden, löschen, starten."
	return "In der Druckverwaltung eine Testseite drucken."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return angesehen and asked.has("andere")
		"inst":
			return geleert and _behoben()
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
	var silver: bool = bronze and test_ok and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and angesehen and doc.get("befund", false) and asked.has("welche") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Warteschlange frei, Dienst läuft"],
		[test_ok, "Funktionstest: Testseite gedruckt"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[angesehen and doc.get("befund", false), "Sonderleistung: Befund belegt (Warteschlange, Gegenprobe vom Laptop)"],
		[asked.has("welche"), "Geklärt, welche Aufträge mit gelöscht werden"],
		[informed, "Jonas informiert (Lieferscheine neu drucken)"],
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
	var s := "Fragen: was passiert, drucken andere Geräte (ja: Drucker in Ordnung), was wurde versucht (Neustart hilft nicht), was wartet noch (zwei Lieferscheine). "
	s += "printmanagement.msc > Warteschlange öffnen: Rechnung „Fehler – Wird gedruckt“, Abbrechen bleibt bei „Wird gelöscht“. "
	s += "Dienst Druckwarteschlange beenden (services.msc oder „net stop spooler“), „del %systemroot%\\system32\\spool\\printers\\*.*“, Dienst starten („net start spooler“). "
	s += "Testseite drucken. Ticket, Jonas: Lieferscheine erneut drucken. Kein Treiber neu installieren."
	return s
