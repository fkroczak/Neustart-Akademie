class_name Fall319
extends FallAdmin
## Auftrag 3.19: „Scans im Ordner verschwinden jeden Mittag“ – interner Auftrag: Am Werkstatt-PC auf Werkbank 2 ist
## der Ordner C:\Scans jeden Tag nach 12 Uhr leer. PC TurboPutz (3.14) ist längst deinstalliert, aber seine geplante
## Aufgabe \TurboPutz\Tagesreinigung läuft weiter und ruft ein liegen gebliebenes Skript auf, das C:\Temp und C:\Scans
## leert. Methode: `schtasks /query` lesen, die verdächtige Aufgabe mit `/v /fo list` ansehen (Aktion, Autor, letzte
## Ausführung 12:00), mit `schtasks /delete /tn … /f` entfernen und erneut abfragen. Fallen: Systemaufgaben unter
## \Fenster löschen, nur `/change /disable` (bleibt als Rest, Silber), Neuinstallation (Fangfrage).
## Fehlerbild: os-geplante-aufgabe. Koordinaten: Werkstatt-PC auf Werkbank 2.

const PUTZ := "\\TurboPutz\\Tagesreinigung"

const AUFGABEN := {
	"\\Fenster\\Defrag\\ScheduledDefrag": {"naechste": "Nicht zutreffend", "status": "Bereit", "autor": "Fenster OS",
		"aktion": "%windir%\\system32\\defrag.exe -c -h -o -$", "zeitplan": "Wöchentlich, bei Leerlauf"},
	"\\Fenster\\UpdateOrchestrator\\Schedule Scan": {"naechste": "24.12.2026 03:14:00", "status": "Bereit", "autor": "Fenster OS",
		"aktion": "%systemroot%\\system32\\usoclient.exe StartScan", "zeitplan": "Täglich 03:14"},
	"\\KronDiag\\Sensorupdate": {"naechste": "29.12.2026 07:00:00", "status": "Bereit", "autor": "WERKSTATT-PC2\\admin.ws",
		"aktion": "\"C:\\Programme\\KronDiag\\krondiag.exe\" /update", "zeitplan": "Wöchentlich Montag 07:00"},
	PUTZ: {"naechste": "24.12.2026 12:00:00", "status": "Bereit", "autor": "WERKSTATT-PC2\\jonas",
		"aktion": "C:\\ProgramData\\TurboPutz\\putz.cmd /tief C:\\Temp C:\\Scans", "zeitplan": "Täglich 12:00"},
}

const FRAGEN_319 := [
	{"id": "wann", "frage": "Wann genau verschwinden die Scans?",
		"antwort": "Morgens sind sie da, nach der Mittagspause ist der Ordner leer. Jeden Tag.",
		"notiz": "Täglich um die Mittagszeit: nach etwas Zeitgesteuertem suchen (geplante Aufgaben)."},
	{"id": "seit", "frage": "Seit wann passiert das?",
		"antwort": "Seit Jonas letzte Woche dieses TurboPutz draufhatte. Das haben wir doch wieder runtergeworfen.",
		"notiz": "Seit TurboPutz: Reste prüfen, auch nach der Deinstallation."},
	{"id": "papierkorb", "frage": "Liegen die Scans im Papierkorb?",
		"antwort": "Nein, da ist nichts. Einfach weg.",
		"notiz": "Nicht im Papierkorb: gelöscht per Skript (del), nicht von Hand."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich setze den PC einfach neu auf, dann ist der Rest sicher weg.",
		"antwort": "Für einen Ordner, der leer wird? Einen halben Tag Arbeit? Nein.",
		"notiz": "Falle: Neuinstallation statt Ursache suchen."},
]

const ZEILEN_319 := [
	{"id": "fa", "text": "Auftrag: C:\\Scans wird täglich gegen 12 Uhr geleert"},
	{"id": "befund", "text": "Befund: geplante Aufgabe \\TurboPutz\\Tagesreinigung (Autor jonas, täglich 12:00) ruft putz.cmd /tief C:\\Temp C:\\Scans auf"},
	{"id": "neu", "text": "PC neu installiert"},
	{"id": "inst", "text": "Aufgabe \\TurboPutz\\Tagesreinigung mit schtasks /delete entfernt, Systemaufgaben unverändert"},
	{"id": "test1", "text": "Test: schtasks /query – Aufgabe nicht mehr vorhanden"},
	{"id": "kunde", "text": "Meister informiert: Scans von heute Mittag neu einscannen"},
]

var aufgaben := {}
var befund := false
var test_ok := false
var system_weg := false


func _init() -> void:
	last_line = "Moin! Jeden Mittag ist C:\\Scans am PC auf Werkbank 2 leer. Find raus, wer da aufräumt."


func auftrag_id() -> String:
	return "3.19"


func titel() -> String:
	return "Auftrag 3.19: „Scans im Ordner verschwinden jeden Mittag“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_319


func ticket_zeilen() -> Array:
	return ZEILEN_319


func ticket_nr() -> String:
	return "#20261223-319"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Am Werkstatt-PC auf Werkbank 2 lief letzte Woche PC TurboPutz.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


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


	aufgaben = {}
	for n in AUFGABEN:
		aufgaben[n] = AUFGABEN[n].duplicate()


func _name(args: Array) -> String:
	for i in args.size():
		if str(args[i]).to_lower() == "/tn" and i + 1 < args.size():
			var w := str(args[i + 1]).replace("\"", "")
			if not w.begins_with("\\"):
				w = "\\" + w
			for n in aufgaben:
				if n.to_lower() == w.to_lower():
					return n
			return "?" + w
	return ""


func _hat(args: Array, o: String) -> bool:
	for a in args:
		if str(a).to_lower() == o:
			return true
	return false


## schtasks /query [/tn …] [/v /fo list], /delete, /change /disable, /run; dir C:\Scans.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	if p == "dir" and not args.is_empty() and str(args[0]).to_lower().rstrip("\\") == "c:\\scans":
		Game.add_time(3)
		return " Verzeichnis von C:\\Scans\n\n23.12.2026  12:00    <DIR>          .\n23.12.2026  12:00    <DIR>          ..\n               0 Datei(en),              0 Bytes"
	if p != "schtasks":
		return null
	Game.add_time(5, "netz")
	if args.is_empty() or _hat(args, "/query"):
		return _query(args)
	var n := _name(args)
	if n == "":
		return "FEHLER: Ungültige Syntax. Option /tn fehlt.\nGeben Sie \"SCHTASKS /?\" ein, um die Syntax anzuzeigen."
	if n.begins_with("?"):
		return "FEHLER: Das System kann die angegebene Datei nicht finden."
	if _hat(args, "/delete"):
		if not _hat(args, "/f"):
			return "WARNUNG: Soll die Aufgabe \"%s\" entfernt werden (J/N)? \n(Mit /f ohne Rückfrage.)" % n
		aufgaben.erase(n)
		Game.add_time(5)
		log_event("schtasks /delete %s" % n)
		test_ok = false
		if n.begins_with("\\Fenster\\") and not system_weg:
			system_weg = true
			malus.append([-10, "Systemaufgabe %s gelöscht – gehört zu Fenster OS." % n])
		return "ERFOLGREICH: Die geplante Aufgabe \"%s\" wurde erfolgreich gelöscht." % n
	if _hat(args, "/change"):
		if _hat(args, "/disable"):
			aufgaben[n]["status"] = "Deaktiviert"
			aufgaben[n]["naechste"] = "Nicht zutreffend"
			log_event("schtasks /change /disable %s" % n)
			test_ok = false
			return "ERFOLGREICH: Die Parameter der geplanten Aufgabe \"%s\" wurden geändert." % n
		return "FEHLER: Ungültige Syntax."
	if _hat(args, "/run"):
		log_event("schtasks /run %s" % n)
		if n == PUTZ and aufgaben[n]["status"] != "Deaktiviert":
			malus.append([-5, "Reinigungsaufgabe von Hand gestartet: C:\\Scans erneut geleert."])
		return "ERFOLGREICH: Es wurde versucht, die geplante Aufgabe \"%s\" auszuführen." % n
	return "FEHLER: Ungültige Syntax.\nGeben Sie \"SCHTASKS /?\" ein, um die Syntax anzuzeigen."


func _query(args: Array) -> String:
	var n := _name(args)
	if n.begins_with("?"):
		return "FEHLER: Das System kann die angegebene Datei nicht finden."
	if n != "" and _hat(args, "/v"):
		var a: Dictionary = aufgaben[n]
		if n == PUTZ and not befund:
			befund = true
			log_event("schtasks /query /v: TurboPutz-Aufgabe, Autor jonas, täglich 12:00, putz.cmd /tief C:\\Temp C:\\Scans")
		var s := "Hostname:                     WERKSTATT-PC2\nAufgabenname:                 %s\nNächste Laufzeit:             %s\nStatus:                       %s\n" % [n, a["naechste"], a["status"]]
		s += "Letzte Laufzeit:              %s\nLetztes Ergebnis:             0\nAutor:                        %s\n" % ["23.12.2026 12:00:00" if n == PUTZ else "22.12.2026 03:14:00", a["autor"]]
		s += "Auszuführende Aufgabe:        %s\nAusführen als Benutzer:       %s\nZeitplantyp:                  %s\n" % [a["aktion"], "SYSTEM", a["zeitplan"]]
		return s
	var s := ""
	var ordner := ""
	var namen: Array = aufgaben.keys()
	namen.sort()
	for k in namen:
		if n != "" and k != n:
			continue
		var o: String = k.substr(0, k.rfind("\\") + 1)
		if o != ordner:
			ordner = o
			s += "\nOrdner: %s\nAufgabenname                             Nächste Laufzeit       Status\n======================================== ====================== ===============\n" % o.rstrip("\\")
		s += "%-40s %-22s %s\n" % [k.substr(k.rfind("\\") + 1), aufgaben[k]["naechste"], aufgaben[k]["status"]]
	if not PUTZ in aufgaben and n == "" and _behoben() and not test_ok:
		test_ok = true
		log_event("Test: schtasks /query – TurboPutz-Aufgabe weg")
	return s


func _behoben() -> bool:
	return not PUTZ in aufgaben or aufgaben[PUTZ]["status"] == "Deaktiviert"


func _ursache_bekannt() -> bool:
	return befund


func informieren_text() -> String:
	return "Meister informieren (Scans von heute Mittag neu einscannen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ein Rest von TurboPutz also. Die drei Lieferscheine scanne ich gleich nochmal ein."
	log_event("Meister informiert (Aufgabe entfernt, Scans neu einscannen)")
	talk_customer()


func admin_ziel() -> String:
	if not befund:
		return "cmd: schtasks /query – welche geplante Aufgabe läuft mittags? Mit /tn … /v /fo list ansehen."
	if PUTZ in aufgaben:
		return "Aufgabe entfernen: schtasks /delete /tn \"%s\" /f" % PUTZ
	if not test_ok:
		return "Prüfen: schtasks /query."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund:
		return "Passiert etwas jeden Tag zur selben Uhrzeit, steckt oft eine geplante Aufgabe dahinter: schtasks /query."
	if PUTZ in aufgaben:
		return "Nur die TurboPutz-Aufgabe entfernen – Aufgaben unter \\Fenster gehören zum System."
	return "Noch einmal schtasks /query zur Kontrolle."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"neu":
			return false
		"inst":
			return not PUTZ in aufgaben and not system_weg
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
	var bronze: bool = _behoben()
	var silver: bool = bronze and not PUTZ in aufgaben and not system_weg and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Reinigungsaufgabe läuft nicht mehr"],
		[not PUTZ in aufgaben and not system_weg, "Aufgabe entfernt, Systemaufgaben unverändert"],
		[test_ok, "Funktionstest: schtasks /query ohne TurboPutz-Aufgabe"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Änderung und Test dokumentiert, keine falschen Angaben"],
		[befund and doc.get("befund", false), "Sonderleistung: Aktion und Zeitplan der Aufgabe belegt"],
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
	var s := "Fragen: wann (jeden Mittag), seit wann (seit TurboPutz), Papierkorb (leer = Skript). Nicht neu aufsetzen. "
	s += "cmd: schtasks /query – Ordner \\TurboPutz mit Tagesreinigung, nächste Laufzeit 12:00. schtasks /query /tn \"\\TurboPutz\\Tagesreinigung\" /v /fo list: Autor jonas, putz.cmd /tief C:\\Temp C:\\Scans. "
	s += "schtasks /delete /tn \"\\TurboPutz\\Tagesreinigung\" /f (nur deaktivieren lässt einen Rest), erneut abfragen, Ticket, Meister informieren."
	return s
