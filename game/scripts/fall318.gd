class_name Fall318
extends FallAdmin
## Auftrag 3.18: „Diagnoseprogramm geht ohne Admin-Rechte nicht mehr“ – interner Auftrag, Folge von 3.17: Seit Azubi
## Jonas kein lokaler Admin mehr ist, bricht das Werkstatt-Diagnoseprogramm KronDiag am Werkstatt-PC (Werkbank 2) mit
## „Zugriff verweigert: C:\Programme\KronDiag\logs\diag.log“ ab. Das Programm schreibt sein Protokoll in den eigenen
## Programmordner, auf den die Gruppe Benutzer nur Lesen darf. Methode: Fehlermeldung lesen, `icacls` auf den Ordner,
## Ändern-Recht nur für Benutzer auf logs (mit Vererbung (OI)(CI)), Programm erneut starten. Fallen: Jonas wieder zum
## Admin machen, Jeder:Vollzugriff auf den Programmordner, Admin-Kennwort an Jonas weitergeben (Fangfrage).
## Fehlerbild: os-programmordner-rechte. Koordinaten: Werkstatt-PC auf Werkbank 2.

const PROG := "C:\\Programme\\KronDiag"
const LOGS := "C:\\Programme\\KronDiag\\logs"

const FRAGEN_318 := [
	{"id": "seit", "frage": "Seit wann geht KronDiag nicht mehr?",
		"antwort": "Seit gestern – seit Jonas keine Admin-Rechte mehr hat. Bei admin.ws läuft es.",
		"notiz": "Fehler seit der Rechte-Änderung (3.17), mit admin.ws geht es: Rechteproblem, kein Programmfehler."},
	{"id": "meldung", "frage": "Was genau meldet das Programm?",
		"antwort": "Irgendwas mit „Zugriff verweigert“ und einer Log-Datei.",
		"notiz": "Meldung: Zugriff verweigert auf diag.log im Programmordner."},
	{"id": "admin", "frage": "Darf Jonas wieder Admin werden?",
		"antwort": "Auf keinen Fall. Das haben wir gerade erst aufgeräumt.",
		"notiz": "Keine Admin-Rechte für Jonas. Nur gezielt Rechte vergeben."},
	# Fangfrage
	{"id": "kennwort", "falle": true, "frage": "Soll ich Jonas einfach das Kennwort von admin.ws geben?",
		"antwort": "Dann können wir die Admin-Rechte auch gleich wieder eintragen. Nein.",
		"notiz": "Falle: Admin-Kennwort weitergeben hebelt die Aufräumaktion aus."},
]

const ZEILEN_318 := [
	{"id": "fa", "text": "Auftrag: KronDiag startet für Standardbenutzer nicht (Zugriff verweigert)"},
	{"id": "befund", "text": "Befund: icacls logs – Benutzer nur Lesen/Ausführen (RX), Programm schreibt diag.log in den Programmordner"},
	{"id": "admin", "text": "jonas wieder in Administratoren aufgenommen"},
	{"id": "inst", "text": "icacls logs /grant Benutzer:(OI)(CI)M – nur der Ordner logs, keine Admin-Rechte"},
	{"id": "test1", "text": "Test: KronDiag als jonas gestartet, Diagnose läuft, diag.log geschrieben"},
	{"id": "kunde", "text": "Meister informiert: Recht nur auf den Protokollordner, Hersteller-Hinweis notiert"},
]

## Rechte je Ordner: Liste [Prinzipal, Recht, Vererbung]
var acl := {}
var befund := false
var meldung := false
var test_ok := false
var jonas_admin := false
var zu_weit := false


func _init() -> void:
	last_line = "Moin! Seit Jonas kein Admin mehr ist, startet KronDiag bei ihm nicht mehr. Krieg das bitte hin – aber ohne Admin-Rechte."


func auftrag_id() -> String:
	return "3.18"


func titel() -> String:
	return "Auftrag 3.18: „Diagnoseprogramm geht ohne Admin-Rechte nicht mehr“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_318


func ticket_zeilen() -> Array:
	return ZEILEN_318


func ticket_nr() -> String:
	return "#20261223-318"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Azubi Jonas ist seit gestern kein lokaler Admin mehr.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "jonas"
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


	acl = {
		PROG: [["NT AUTHORITY\\SYSTEM", "F", true], ["VORDEFINIERT\\Administratoren", "F", true], ["VORDEFINIERT\\Benutzer", "RX", true]],
		LOGS: [["NT AUTHORITY\\SYSTEM", "F", true], ["VORDEFINIERT\\Administratoren", "F", true], ["VORDEFINIERT\\Benutzer", "RX", true]],
	}


func _darf_schreiben() -> bool:
	if jonas_admin:
		return true
	for e in acl[LOGS]:
		if e[0] in ["VORDEFINIERT\\Benutzer", "Jeder", "WERKSTATT-PC2\\jonas"] and e[1] in ["M", "F", "W"]:
			return true
	return false


func _ordner(p: String) -> String:
	var l := p.replace("\"", "").rstrip("\\").to_lower()
	if l == PROG.to_lower():
		return PROG
	if l == LOGS.to_lower():
		return LOGS
	return ""


func _rechte_text(r: String, erbt: bool) -> String:
	return ("(OI)(CI)" if erbt else "") + "(%s)" % r


func _prinzipal(n: String) -> String:
	var l := n.to_lower()
	if l in ["benutzer", "users", "vordefiniert\\benutzer"]:
		return "VORDEFINIERT\\Benutzer"
	if l in ["jeder", "everyone"]:
		return "Jeder"
	if l in ["jonas", "werkstatt-pc2\\jonas"]:
		return "WERKSTATT-PC2\\jonas"
	if l in ["administratoren", "administrators"]:
		return "VORDEFINIERT\\Administratoren"
	return ""


## KronDiag, icacls, net localgroup … jonas /add (Falle) über cmd. Die Eingabeaufforderung läuft als Administrator
## (admin.ws über „Als Administrator ausführen“), KronDiag startet als angemeldeter Benutzer jonas.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	if p in ["krondiag", "krondiag.exe"]:
		return _krondiag()
	if p == "icacls":
		return _icacls(args)
	if p == "net" and args.size() >= 4 and str(args[0]).to_lower() == "localgroup" and str(args[2]).to_lower() == "jonas" \
			and str(args[3]).to_lower() == "/add" and str(args[1]).to_lower() in ["administratoren", "administrators"]:
		Game.add_time(10)
		admin_rechte_geben()
		return "Der Befehl wurde erfolgreich ausgeführt."
	return null


func _krondiag() -> String:
	Game.add_time(20, "sicht")
	if not _darf_schreiben():
		if not meldung:
			meldung = true
			log_event("KronDiag: Zugriff verweigert auf %s\\diag.log" % LOGS)
		return "KronDiag 4.2 – Werkstattdiagnose\nInitialisiere Protokoll ...\n\nFEHLER: Zugriff verweigert: %s\\diag.log\nDas Programm wird beendet. (Code 5)" % LOGS
	if not test_ok:
		test_ok = true
		log_event("Test: KronDiag als jonas gestartet, diag.log geschrieben")
	return "KronDiag 4.2 – Werkstattdiagnose\nInitialisiere Protokoll ... OK (%s\\diag.log)\nSensoren ... 14 gefunden\nDiagnose bereit." % LOGS


func _icacls(args: Array) -> String:
	if args.is_empty():
		return "ICACLS Name /save Aclfile [/T] [/C] [/L] [/Q]\nICACLS Name [/grant[:r] Sid:Perm[...]] [/remove Sid] [/T] [/C]\n\n  Perm: F Vollzugriff, M Ändern, RX Lesen und Ausführen, R Lesen, W Schreiben\n  (OI) Objektvererbung, (CI) Containervererbung"
	var o := _ordner(str(args[0]))
	if o == "":
		return "%s: Das System kann die angegebene Datei nicht finden.\n%d Dateien erfolgreich verarbeitet, 1 Dateien nicht verarbeitet." % [args[0], 0]
	Game.add_time(6, "netz")
	if args.size() == 1:
		if o == LOGS and not befund:
			befund = true
			log_event("icacls logs: Benutzer nur (RX)")
		var s := ""
		var erste := true
		for e in acl[o]:
			s += ("%s " % o if erste else " ".repeat(o.length() + 1)) + "%s:%s\n" % [e[0], _rechte_text(e[1], e[2])]
			erste = false
		return s + "\n1 Dateien erfolgreich verarbeitet, 0 Dateien nicht verarbeitet."
	var op := str(args[1]).to_lower()
	if op.begins_with("/grant") and args.size() >= 3:
		var spec := str(args[2])
		var i := spec.rfind(":")
		if i < 0:
			return "Ungültiger Parameter: \"%s\"" % spec
		var pr := _prinzipal(spec.substr(0, i))
		var rest := spec.substr(i + 1).to_upper()
		var erbt := "(OI)" in rest and "(CI)" in rest
		var recht := rest.replace("(OI)", "").replace("(CI)", "").replace("(", "").replace(")", "")
		if pr == "" or not recht in ["F", "M", "RX", "R", "W"]:
			return "Ungültiger Parameter: \"%s\"\nZwischen Kontennamen und Sicherheitskennungen wurde keine Zuordnung durchgeführt." % spec
		var neu := true
		for e in acl[o]:
			if e[0] == pr:
				e[1] = recht
				e[2] = erbt
				neu = false
		if neu:
			acl[o].append([pr, recht, erbt])
		Game.add_time(10)
		log_event("icacls %s /grant %s" % [o, spec])
		test_ok = false
		if (pr == "Jeder" and recht in ["F", "M", "W"]) or (o == PROG and recht in ["F", "M", "W"]) or recht == "F":
			if not zu_weit:
				zu_weit = true
				malus.append([-10, "Zu weit geöffnet: %s auf %s – Programmdateien wären für alle beschreibbar." % [spec, o]])
		return "Bearbeitete Datei: %s\n1 Dateien erfolgreich verarbeitet, 0 Dateien nicht verarbeitet." % o
	return "Ungültiger Parameter: \"%s\"" % args[1]


## Falle: Jonas wieder in Administratoren.
func admin_rechte_geben() -> void:
	if jonas_admin:
		return
	jonas_admin = true
	malus.append([-15, "jonas wieder zum lokalen Admin gemacht – genau das sollte nicht passieren."])
	log_event("jonas wieder in Administratoren")


func _behoben() -> bool:
	return _darf_schreiben() and not jonas_admin


func _ursache_bekannt() -> bool:
	return befund


func informieren_text() -> String:
	return "Meister informieren (Recht nur auf den Protokollordner)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Sauber. Und dem Hersteller schreib ich, dass Logs nach ProgramData gehören."
	log_event("Meister informiert (Ändern nur auf logs)")
	talk_customer()


func admin_ziel() -> String:
	if not meldung:
		return "cmd: krondiag – Fehlermeldung lesen."
	if not befund:
		return "Rechte des Ordners prüfen: icacls \"%s\"" % LOGS
	if not _behoben():
		return "Benutzer Ändern auf logs geben: icacls \"%s\" /grant Benutzer:(OI)(CI)M" % LOGS
	if not test_ok:
		return "KronDiag erneut starten."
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
	if not meldung:
		return "Starte krondiag in cmd und lies die Meldung genau."
	if not befund:
		return "icacls zeigt die NTFS-Rechte eines Ordners. RX = nur Lesen und Ausführen."
	if not _behoben():
		return "Nur der Protokollordner braucht Schreibrecht – nicht der ganze Programmordner, nicht Jeder."
	return "Programm noch einmal starten."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"admin":
			return jonas_admin
		"inst":
			return _behoben() and not zu_weit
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
	var silver: bool = bronze and not zu_weit and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "KronDiag kann schreiben, Jonas bleibt Standardbenutzer"],
		[_behoben() and not zu_weit, "Nur der Protokollordner ist für Benutzer änderbar"],
		[test_ok, "Funktionstest: KronDiag startet als jonas"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Änderung und Test dokumentiert, keine falschen Angaben"],
		[befund and doc.get("befund", false), "Sonderleistung: Ursache mit icacls belegt"],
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
	var s := "Fragen: seit wann (seit der Rechte-Änderung), welche Meldung, darf Jonas Admin werden (nein). Kein Admin-Kennwort weitergeben. "
	s += "cmd: krondiag – Zugriff verweigert auf logs\\diag.log. icacls auf logs: Benutzer nur (RX). "
	s += "icacls \"C:\\Programme\\KronDiag\\logs\" /grant Benutzer:(OI)(CI)M – nur dieser Ordner, nicht Jeder, nicht Vollzugriff. KronDiag erneut starten, Ticket, Meister informieren."
	return s
