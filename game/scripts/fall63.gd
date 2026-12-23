class_name Fall63
extends FallAdmin
## Auftrag 6.3: „Scannen in den Ordner geht nicht“ – interner Auftrag: Das Multifunktionsgerät scannt per SMB nach
## \\fs01\scans mit dem Dienstkonto WERKSTATT\svc-scan. Der Meister hat am Freitag alle Kennwörter auf dem Server
## erneuert, im Adressbuch des Geräts steht noch das alte: Fehler 0x2F (STATUS_LOGON_FAILURE). Drucken geht.
## Methode: Testscan, Scan-Protokoll am Gerät, Weboberfläche am Werkstatt-PC (Scan-Ziel, Konto), neues Kennwort
## aus dem Kennwort-Safe (Rückfrage beim Meister), Verbindung testen, Testscan. Falle: Ordner für „Jeder“ freigeben.
## Fehlerbild: net-scan-kennwort. Koordinaten: Gerät neben dem Serverschrank, Werkstatt-PC am Stehpult.

const NEUES_KENNWORT := "Werk!Scan-2612"

const FRAGEN_63 := [
	{"id": "was", "frage": "Was passiert beim Scannen?",
		"antwort": "Am Gerät steht „Senden fehlgeschlagen – Fehler 0x2F“. Drucken geht aber.",
		"notiz": "Scan an Ordner: Fehler 0x2F, Drucken funktioniert – Netzwerk und Gerät grundsätzlich in Ordnung."},
	{"id": "seit", "frage": "Seit wann, was wurde geändert?",
		"antwort": "Seit Montag. Freitag habe ich auf dem Server alle Kennwörter erneuert, war mal wieder fällig.",
		"notiz": "Kennwortwechsel auf fs01 am Freitag – betrifft vermutlich auch Dienstkonten."},
	{"id": "safe", "frage": "Wo finde ich das neue Kennwort des Scan-Kontos?",
		"antwort": "Im Kennwort-Safe unter „svc-scan“. Ich gebe dir die Freigabe dafür.",
		"notiz": "Neues Kennwort von svc-scan im Kennwort-Safe (Freigabe durch die Werkstattleitung)."},
	# Fangfrage
	{"id": "jeder", "falle": true, "frage": "Ich gebe den Scan-Ordner für „Jeder“ frei, dann braucht's kein Kennwort, okay?",
		"antwort": "Für jeden? Da liegen Kundenausweise und Rechnungen drin …",
		"notiz": "Falle: Freigaben nicht für alle öffnen. Das Dienstkonto braucht nur das richtige Kennwort."},
]

const ZEILEN_63 := [
	{"id": "fa", "text": "Anfrage: Scan in den Netzwerkordner \\\\fs01\\scans schlägt fehl (Fehler 0x2F), Drucken geht"},
	{"id": "befund", "text": "Befund: Scan-Protokoll STATUS_LOGON_FAILURE – Kennwort von svc-scan am Server geändert, im Gerät noch das alte"},
	{"id": "jeder", "text": "Scan-Ordner für Jeder freigegeben"},
	{"id": "firmware", "text": "Firmware des Geräts aktualisiert"},
	{"id": "inst", "text": "Kennwort des Scan-Kontos im Scan-Ziel des Geräts aktualisiert (aus dem Kennwort-Safe)"},
	{"id": "test1", "text": "Test: Verbindungstest erfolgreich, Testscan liegt in \\\\fs01\\scans"},
	{"id": "kunde", "text": "Werkstattleitung informiert: bei Kennwortwechsel Dienstkonten an Geräten mitpflegen"},
]

var protokoll_gelesen := false   ## Scan-Protokoll mit Fehler 0x2F gelesen
var web_gelesen := false         ## Weboberfläche: Scan-Ziel angesehen
var test_ok := false             ## Testscan oder Verbindungstest nach der Behebung


func _init() -> void:
	last_line = "Moin! Scannen in den Ordner geht nicht mehr. Drucken klappt aber."


func auftrag_id() -> String:
	return "6.3"


func titel() -> String:
	return "Auftrag 6.3: „Scannen in den Ordner geht nicht“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_63


func ticket_zeilen() -> Array:
	return ZEILEN_63


func ticket_nr() -> String:
	return "#20261222-63"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Scannen in den Netzwerkordner geht nicht mehr.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


func _drucker() -> Drucker:
	return Game.net.drucker if Game.net else null


## Werkstatt-PC auf Werkbank 2 (für Drucken/Kontrolle); am Server ist das Kennwort von svc-scan neu.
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
	var dr := _drucker()
	if dr:
		dr.server_kennwort = NEUES_KENNWORT
		dr.scan_protokoll = ["Nr. 038  Scan an \\\\fs01\\scans  OK  (SCAN_0412.pdf)",
			"Nr. 039  Scan an \\\\fs01\\scans  FEHLER 0x2F  SMB: STATUS_LOGON_FAILURE (Benutzer WERKSTATT\\svc-scan)",
			"Nr. 040  Scan an \\\\fs01\\scans  FEHLER 0x2F  SMB: STATUS_LOGON_FAILURE (Benutzer WERKSTATT\\svc-scan)"]


func _exit_tree() -> void:
	super()
	var dr := _drucker()
	if dr:
		dr.server_kennwort = dr.scan_kennwort
		dr.scan_protokoll = []


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir. Das Gerät steht neben dem Serverschrank, die Weboberfläche erreichst du vom Werkstatt-PC."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Multifunktionsgerät neben dem Serverschrank, Weboberfläche am Werkstatt-PC (Stehpult)." % ticket_nr())


func _behoben() -> bool:
	var dr := _drucker()
	return dr != null and dr.scan_kennwort == dr.server_kennwort


func drucker_scan(ok: bool) -> void:
	if ok and _behoben():
		test_ok = true


func scan_protokoll_gelesen(mit_fehler: bool) -> void:
	if mit_fehler and not _behoben() and not protokoll_gelesen:
		protokoll_gelesen = true
		log_event("Scan-Protokoll: STATUS_LOGON_FAILURE")


## Weboberfläche des Geräts am Werkstatt-PC.
func werkstatt_pc_optionen() -> Array:
	return [["Weboberfläche Werkstatt-Laser (https://10.20.0.20): Scan-Ziele", weboberflaeche]]


func weboberflaeche() -> void:
	var dr := _drucker()
	add_time(30)
	web_gelesen = true
	var t := "Kronwerk LaserPro M400dn · Adressbuch · Scan-Ziele\n\nName: Scans Werkstatt\nProtokoll: SMB\nPfad: %s\nBenutzer: %s\nKennwort: ••••••••••  (zuletzt geändert: 14.03.2024)\n\nServer fs01: Kennwort von svc-scan zuletzt geändert am 19.12.2026" % [dr.scan_pfad, dr.scan_benutzer]
	var opts: Array = [["Verbindung testen", verbindung_testen]]
	if asked.has("safe"):
		opts.append(["Kennwort aus dem Kennwort-Safe (svc-scan) eintragen und speichern", kennwort_eintragen])
	else:
		opts.append(["Kennwort ändern (neues Kennwort unbekannt – bei der Werkstattleitung nachfragen)", func(): Game.msg("Das neue Kennwort von svc-scan kennt die Werkstattleitung (Kennwort-Safe).")])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC · Weboberfläche Werkstatt-Laser", t, opts, "", "https://10.20.0.20")


func verbindung_testen() -> void:
	var dr := _drucker()
	add_time(20)
	var ok := _behoben()
	if ok:
		test_ok = true
	log_event("Verbindungstest Scan-Ziel: %s" % ("OK" if ok else "Anmeldung fehlgeschlagen"))
	Game.msg("Verbindungstest %s: %s" % [dr.scan_pfad, "erfolgreich, Schreibzugriff OK." if ok else "Anmeldung fehlgeschlagen (Benutzername oder Kennwort falsch)."])


func kennwort_eintragen() -> void:
	var dr := _drucker()
	dr.scan_kennwort = NEUES_KENNWORT
	add_time(Peripherie.eingabe_zeit(60))
	log_event("Scan-Ziel: Kennwort von svc-scan aktualisiert")
	weboberflaeche()


func _ursache_bekannt() -> bool:
	return protokoll_gelesen or _behoben()


func informieren_text() -> String:
	return "Hinweis: Dienstkonten an Geräten bei Kennwortwechsel mitpflegen"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Ach, der Scanner meldet sich ja auch mit einem Konto an. Kommt auf meine Liste, danke!"
	log_event("Werkstattleitung informiert (Dienstkonto, Kennwortwechsel)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was ist mit dem Scannen?"
	if not protokoll_gelesen and not _behoben():
		return "Am Gerät [E]: Testscan und Scan-Protokoll ansehen."
	if not _behoben():
		return "Scan-Ziel in der Weboberfläche (Werkstatt-PC am Stehpult) prüfen und korrigieren."
	if not test_ok:
		return "Testen: Verbindungstest oder Testscan."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was genau, seit wann und was wurde geändert, wo steht das Kennwort?"
	if not protokoll_gelesen and not _behoben():
		return "Das Scan-Protokoll im Bedienfeld (Berichte) sagt, warum das Senden scheitert."
	if not _behoben():
		return "STATUS_LOGON_FAILURE: Das Gerät meldet sich mit einem alten Kennwort an. Neues Kennwort vom Meister (Kennwort-Safe), dann Weboberfläche am Werkstatt-PC."
	return "Mit Verbindungstest oder Testscan prüfen und ins Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return protokoll_gelesen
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
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and test_ok and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and protokoll_gelesen and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Scan-Ziel mit gültigem Kennwort"],
		[test_ok, "Funktionstest: Verbindungstest bzw. Testscan erfolgreich"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[protokoll_gelesen and doc.get("befund", false), "Sonderleistung: Ursache im Scan-Protokoll belegt und dokumentiert"],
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
	var s := "Fragen: was genau (Fehler 0x2F, Drucken geht), seit wann (Kennwortwechsel am Freitag), wo steht das neue Kennwort (Kennwort-Safe)? Den Ordner nicht für „Jeder“ öffnen. "
	s += "Am Gerät: Testscan, Berichte > Scan-Protokoll: STATUS_LOGON_FAILURE für WERKSTATT\\svc-scan. "
	s += "Werkstatt-PC: Weboberfläche des Geräts > Scan-Ziele: Kennwort zuletzt 2024 geändert, am Server am 19.12.2026. Neues Kennwort aus dem Safe eintragen, Verbindung testen, Testscan. "
	s += "Ticket, Meister: Dienstkonten von Geräten gehören auf die Liste für den Kennwortwechsel."
	return s
