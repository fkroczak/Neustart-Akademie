class_name Fall350
extends FallAdmin
## Auftrag 3.50: „Preisliste vom Lieferanten: Makros wurden blockiert“ – Meister Schröder hat die neue Preisliste
## (Preisliste_2027.xlsm) aus der Mail des Lieferanten Teilekontor in den Download-Ordner gespeichert. KronOffice Tabelle
## zeigt eine rote Leiste „SICHERHEITSRISIKO: Makros aus dem Internet wurden blockiert“, „Preise aktualisieren“ geht nicht.
## Ursache: Die Datei trägt die Internet-Markierung (alternativer Datenstrom Zone.Identifier, ZoneId=3).
## Methode: Herkunft erfragen, `dir /r` bzw. `powershell Get-Item … -Stream *` und `Get-Content … -Stream Zone.Identifier`,
## Datei mit `fsscan` prüfen, gezielt entsperren (`powershell Unblock-File -Path …` oder Eigenschaften > „Zulassen“),
## Test im Gespräch. Falle: Trust Center „Alle Makros aktivieren“ (Bronze, −15); den ganzen Download-Ordner entsperren
## (−5). Fangfrage: Makros in eine neue Datei abtippen. Fehlerbild: os-makro-motw.
## Koordinaten: Werkstatt-PC auf Werkbank 2.
const FRAGEN_350 := [
	{"id": "was", "frage": "Was genau passiert beim Öffnen?",
		"antwort": "Oben eine rote Leiste: „SICHERHEITSRISIKO: Makros aus dem Internet wurden blockiert.“ Der Knopf „Preise aktualisieren“ tut dann nichts.",
		"notiz": "Makros wegen Internet-Herkunft blockiert."},
	{"id": "woher", "frage": "Woher kommt die Datei? Haben Sie sie erwartet?",
		"antwort": "Vom Teilekontor, wie jedes Jahr im Dezember. Herr Öztürk hat vorher angerufen, dass sie kommt. Absender ist auch der richtige.",
		"notiz": "Erwartete Datei vom Stammlieferanten, telefonisch angekündigt."},
	{"id": "andere", "frage": "Liegen im Download-Ordner noch andere Dateien aus Mails?",
		"antwort": "Bestimmt, da landet alles. Auch so ein komisches „Rechnung.zip“ von letzter Woche, das hab ich nicht aufgemacht.",
		"notiz": "Download-Ordner enthält weitere, unbekannte Anhänge."},
	# Fangfrage
	{"id": "abtippen", "falle": true, "frage": "Ich tippe die Makros einfach in eine neue Datei ab, dann sind sie nicht mehr gesperrt.",
		"antwort": "Das sind zig Seiten Code – und nächstes Jahr wieder? Das muss doch einfacher gehen.",
		"notiz": "Falle: unverhältnismäßiger Aufwand."},
]

const ZEILEN_350 := [
	{"id": "fa", "text": "Auftrag: Makros in der Preisliste des Lieferanten werden blockiert"},
	{"id": "befund", "text": "Befund: Datei mit Internet-Markierung (Zone.Identifier, ZoneId=3), Makros deshalb gesperrt"},
	{"id": "makro", "text": "Makroeinstellungen im Trust Center auf „Alle Makros aktivieren“ gestellt"},
	{"id": "inst", "text": "Herkunft geprüft, Datei gescannt und gezielt entsperrt (Unblock-File)"},
	{"id": "test1", "text": "Test: Preisliste geöffnet, „Preise aktualisieren“ läuft"},
	{"id": "kunde", "text": "Meister informiert: nur erwartete Dateien bekannter Absender entsperren"},
]

const DATEI := "preisliste_2027.xlsm"

var markiert := true
var makros_alle := false
var alle_entsperrt := false
var gescannt := false
var befund_stream := false
var befund_zone := false
var test_ok := false


func _init() -> void:
	last_line = "Die neue Preisliste vom Teilekontor ist da, aber die Makros gehen nicht – da kommt so eine rote Sicherheitsleiste. Schaust du mal?"


func auftrag_id() -> String:
	return "3.50"


func titel() -> String:
	return "Auftrag 3.50: „Preisliste vom Lieferanten: Makros wurden blockiert“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_350


func ticket_zeilen() -> Array:
	return ZEILEN_350


func ticket_nr() -> String:
	return "#20261225-350"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder pflegt die Preise der Ersatzteile in der Preisliste des Lieferanten.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["KronOffice Tabelle: Datei > Optionen > Trust Center", trust_center],
		["Datei-Explorer: Downloads > Preisliste_2027.xlsm > Eigenschaften", eigenschaften]]


func trust_center() -> void:
	Game.add_time(20, "sicht")
	var t := "Trust Center · Makroeinstellungen\n\n%s\n\nMakros in Dateien aus dem Internet blockieren: %s" % ["( ) Alle Makros mit Benachrichtigung deaktivieren\n(x) Alle Makros aktivieren (nicht empfohlen)" if makros_alle else "(x) Alle Makros mit Benachrichtigung deaktivieren\n( ) Alle Makros aktivieren (nicht empfohlen)", "aus" if makros_alle else "ein"]
	var opts: Array = []
	if not makros_alle:
		opts.append(["„Alle Makros aktivieren“ wählen und OK", _alle_makros])
	else:
		opts.append(["Zurück auf „Alle Makros mit Benachrichtigung deaktivieren“", _makros_zurueck])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "KronOffice Tabelle")


func _alle_makros() -> void:
	Game.add_time(10, "sicht")
	makros_alle = true
	test_ok = false
	malus.append([-15, "Alle Makros aktiviert – jede Datei aus jeder Mail darf jetzt Code ausführen."])
	log_event("Trust Center: alle Makros aktiviert (Falle)")
	trust_center()


func _makros_zurueck() -> void:
	Game.add_time(10, "sicht")
	makros_alle = false
	test_ok = false
	log_event("Trust Center zurückgestellt")
	trust_center()


func eigenschaften() -> void:
	Game.add_time(15, "sicht")
	var t := "Eigenschaften von Preisliste_2027.xlsm\n\nTyp: KronOffice-Tabelle mit Makros (.xlsm)\nGröße: 412 KB"
	var opts: Array = []
	if markiert:
		t += "\n\nSicherheit: Die Datei stammt von einem anderen Computer. Der Zugriff wurde aus Sicherheitsgründen eventuell blockiert.\n[ ] Zulassen"
		if not befund_stream:
			befund_stream = true
			log_event("Eigenschaften: Datei stammt von einem anderen Computer")
		opts.append(["„Zulassen“ anhaken und OK", _zulassen])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Datei-Explorer")


func _zulassen() -> void:
	Game.add_time(10, "sicht")
	_entsperren("Eigenschaften: Zulassen")
	eigenschaften()


func _entsperren(wie: String) -> void:
	markiert = false
	test_ok = false
	log_event(wie)


func _pfad_ok(al: String) -> bool:
	return DATEI in al


## dir /r, Get-Item/Get-Content -Stream, Unblock-File und fsscan auf die Preisliste.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "")
	if p == "dir" and "/r" in al and "downloads" in al:
		Game.add_time(5, "sicht")
		var t := " Verzeichnis von C:\\Users\\schroeder\\Downloads\n\n18.12.2026  09:12           201.344 Rechnung.zip\n                                     26 Rechnung.zip:Zone.Identifier:$DATA\n24.12.2026  08:41           421.888 Preisliste_2027.xlsm\n"
		if markiert:
			t += "                                    148 Preisliste_2027.xlsm:Zone.Identifier:$DATA\n"
			if not befund_stream:
				befund_stream = true
				log_event("dir /r: Zone.Identifier an der Preisliste")
		return t + "               2 Datei(en),        623.232 Bytes"
	if p == "fsscan" and _pfad_ok(al):
		Game.add_time(30, "sicht")
		gescannt = true
		log_event("fsscan Preisliste: keine Bedrohung")
		return "Werkstatt-Scanner 4.2 – Prüfe C:\\Users\\schroeder\\Downloads\\Preisliste_2027.xlsm ...\n\nMakros: 6 Module, signiert: nein\nBekannte Schadmuster: keine\nErgebnis: Keine Bedrohung gefunden."
	if p != "powershell" or args.is_empty():
		return null
	var cmdlet := str(args[0]).to_lower()
	if cmdlet == "get-childitem" and "| unblock-file" in al:
		Game.add_time(8, "sicht")
		alle_entsperrt = true
		_entsperren("Download-Ordner komplett entsperrt (Falle)")
		malus.append([-5, "Ganzen Download-Ordner entsperrt – auch die unbekannte Rechnung.zip."])
		return ""
	if not _pfad_ok(al):
		return null
	Game.add_time(6, "sicht")
	if cmdlet == "get-item" and "-stream" in al:
		var t2 := "\n   FileName: C:\\Users\\schroeder\\Downloads\\Preisliste_2027.xlsm\n\nStream                   Length\n------                   ------\n:$DATA                   421888\n"
		if markiert:
			t2 += "Zone.Identifier             148"
			if not befund_stream:
				befund_stream = true
				log_event("Get-Item -Stream: Zone.Identifier")
		return t2
	if cmdlet == "get-content" and "zone.identifier" in al:
		if not markiert:
			return "Get-Content : Der Datenstrom „Zone.Identifier“ wurde nicht gefunden."
		if not befund_zone:
			befund_zone = true
			log_event("Zone.Identifier: ZoneId=3")
		return "[ZoneTransfer]\nZoneId=3\nReferrerUrl=https://mail.wolke365.de/\nHostUrl=https://anhang.wolke365.de/teilekontor/Preisliste_2027.xlsm"
	if cmdlet == "unblock-file":
		_entsperren("Unblock-File Preisliste")
		return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Meister die Preisliste öffnen und „Preise aktualisieren“ klicken lassen", preis_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func preis_test() -> void:
	Game.add_time(45, "sicht")
	if markiert and not makros_alle:
		last_line = "Wieder die rote Leiste: „Makros aus dem Internet wurden blockiert.“"
	else:
		last_line = "Keine rote Leiste mehr. „Preise aktualisieren“ – 1 284 Artikel übernommen. Super!"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Test: Preise aktualisiert")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (nur erwartete Dateien entsperren)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also nur entsperren, wenn ich weiß, von wem es kommt – und die Rechnung.zip lösche ich gleich."
	log_event("Meister informiert (Internet-Markierung)")
	talk_customer()


func _behoben() -> bool:
	return not markiert and not makros_alle


func _ursache_bekannt() -> bool:
	return befund_stream and befund_zone


func admin_ziel() -> String:
	if not befund_stream:
		return "Werkstatt-PC, cmd: dir /r C:\\Users\\schroeder\\Downloads"
	if not befund_zone:
		return "cmd: powershell Get-Content …\\Preisliste_2027.xlsm -Stream Zone.Identifier"
	if not gescannt and markiert:
		return "cmd: fsscan C:\\Users\\schroeder\\Downloads\\Preisliste_2027.xlsm"
	if markiert:
		return "cmd: powershell Unblock-File -Path …\\Preisliste_2027.xlsm"
	if not test_ok:
		return "Gespräch: Preise aktualisieren lassen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_stream:
		return "Woran merkt KronOffice, dass die Datei aus dem Internet kommt? Schau dir die Datenströme der Datei an."
	return "Herkunft klären, Datei prüfen, dann nur diese Datei entsperren – die Makrosperre selbst bleibt an."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"makro":
			return makros_alle
		"inst":
			return _behoben() and gescannt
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
	var bronze: bool = not markiert or makros_alle
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and gescannt and asked.has("woher") and not alle_entsperrt and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Preisliste läuft wieder"],
		[_behoben(), "Nur diese Datei entsperrt, Makrosperre bleibt an"],
		[test_ok, "Funktionstest: Preise aktualisiert"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Zone.Identifier (ZoneId=3) belegt"],
		[gescannt and asked.has("woher") and not alle_entsperrt, "Herkunft geklärt, Datei gescannt, nur diese Datei entsperrt"],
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
	var s := "Fragen: was passiert (rote Leiste), woher (Teilekontor, angekündigt), andere Anhänge (Rechnung.zip). Nichts abtippen. "
	s += "cmd: dir /r C:\\Users\\schroeder\\Downloads bzw. powershell Get-Item … -Stream * (Zone.Identifier), Get-Content … -Stream Zone.Identifier (ZoneId=3). "
	s += "fsscan auf die Datei, dann nur sie entsperren: powershell Unblock-File -Path … oder Eigenschaften > Zulassen. Trust Center nicht anfassen. Test, Ticket, Meister informieren."
	return s
