class_name Fall322
extends FallAdmin
## Auftrag 3.22: „ping und ipconfig ‚nicht gefunden‘ nach Update“ – interner Auftrag: Das Setup von KronDiag 4.3 hat am
## Werkstatt-PC auf Werkbank 2 die Systemvariable PATH mit seinem eigenen Ordner überschrieben statt ihn anzuhängen.
## Jedes Programm aus C:\Windows\System32 (ping, ipconfig, setx …) meldet in einer neuen Eingabeaufforderung „… ist
## entweder falsch geschrieben oder konnte nicht gefunden werden“; interne Befehle (echo, set, dir) gehen. Methode:
## `echo %PATH%`, mit vollem Pfad gegenprüfen (C:\Windows\System32\ping.exe), PATH dauerhaft mit `setx /M PATH "…"`
## reparieren (setx selbst nur mit vollem Pfad oder nach `set PATH=…` im Fenster), neue Eingabeaufforderung öffnen und
## testen. `set` wirkt nur im Fenster (Bronze bleibt aus). Fallen: KronDiag-Ordner weglassen, Neuinstallation
## (Fangfrage). Umgebung je Fenster über FensterCmd.fenster_aktuell und den Hook cmd_geoeffnet().
## Fehlerbild: os-path-variable. Koordinaten: Werkstatt-PC auf Werkbank 2.

const KRON := "C:\\Programme\\KronDiag\\bin"
const SYSTEM := "C:\\Windows\\system32;C:\\Windows;C:\\Windows\\System32\\Wbem;C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\"
const EXTERN := ["ping", "ipconfig", "nslookup", "tracert", "net", "sc", "powershell", "robocopy", "chkdsk", "sfc", "where",
	"setx", "whoami", "netsh", "schtasks", "systeminfo", "powercfg", "tzutil", "w32tm", "klist", "nltest", "icacls", "tasklist",
	"taskkill", "find", "findstr", "hostname", "netstat", "route", "arp", "getmac", "gpresult", "gpupdate", "xcopy", "smartctl", "shutdown", "timeout", "more", "sort"]

const FRAGEN_322 := [
	{"id": "was", "frage": "Was passiert genau?",
		"antwort": "In der Eingabeaufforderung geht nichts mehr: ping, ipconfig – alles „konnte nicht gefunden werden“. Die Kollegen im Netz sind aber erreichbar.",
		"notiz": "Programme aus System32 werden nicht gefunden, Netz an sich in Ordnung: Suchpfad (PATH) verdächtig."},
	{"id": "seit", "frage": "Seit wann?",
		"antwort": "Seit gestern. Da hat Jonas das Update von KronDiag 4.3 installiert. KronDiag läuft übrigens.",
		"notiz": "Seit dem KronDiag-Setup: Installer hat PATH verändert. KronDiag muss weiter laufen."},
	{"id": "kron", "frage": "Muss KronDiag weiter aus der Eingabeaufforderung starten?",
		"antwort": "Ja, das rufen wir so auf: einfach „krondiag“ tippen.",
		"notiz": "KronDiag-Ordner muss im PATH bleiben."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich setze Fenster OS neu auf, dann sind die Systemdateien wieder da.",
		"antwort": "Die Dateien sind doch da – Jonas sagt, mit dem ganzen Pfad geht ping. Bitte nicht neu installieren.",
		"notiz": "Falle: Neuinstallation – die Programme sind vorhanden, nur der Suchpfad fehlt."},
]

const ZEILEN_322 := [
	{"id": "fa", "text": "Auftrag: ping, ipconfig in der Eingabeaufforderung „nicht gefunden“"},
	{"id": "befund", "text": "Befund: echo %PATH% = nur C:\\Programme\\KronDiag\\bin; C:\\Windows\\System32\\ping.exe funktioniert"},
	{"id": "neu", "text": "Fenster OS neu installiert"},
	{"id": "inst", "text": "Systemvariable PATH mit setx /M wiederhergestellt: System32, Windows, Wbem, PowerShell, KronDiag"},
	{"id": "test1", "text": "Test: neue Eingabeaufforderung – ping fs01 und krondiag laufen"},
	{"id": "kunde", "text": "Meister informiert: KronDiag-Setup überschreibt PATH, beim Hersteller melden"},
]

var sys_path := KRON
var user_path := ""
var befund_path := false
var befund_voll := false
var test_ping := false
var test_kron := false
var kron_weg := false
var nur_set := false
var _voll := false


func _init() -> void:
	last_line = "Moin! Seit dem KronDiag-Update geht am PC auf Werkbank 2 in der Eingabeaufforderung nichts mehr. Ping, ipconfig – alles „nicht gefunden“."


func auftrag_id() -> String:
	return "3.22"


func titel() -> String:
	return "Auftrag 3.22: „ping und ipconfig ‚nicht gefunden‘ nach Update“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_322


func ticket_zeilen() -> Array:
	return ZEILEN_322


func ticket_nr() -> String:
	return "#20261223-322"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Azubi Jonas hat gestern KronDiag 4.3 installiert.", "farbe": Color(0.25, 0.35, 0.3)}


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


	sys_path = KRON
	user_path = ""


## Neue Eingabeaufforderung: Umgebung aus System- und Benutzervariable.
func cmd_geoeffnet(f: FensterOSFenster) -> void:
	var p := sys_path + ((";" + user_path) if user_path != "" else "")
	f.set_meta("env_path", p)
	f.set_meta("nach_fix", _behoben())


func _fpath() -> String:
	var f := FensterCmd.fenster_aktuell
	if f != null and f.has_meta("env_path"):
		return str(f.get_meta("env_path"))
	return sys_path


func _teile(p: String) -> Array:
	var r: Array = []
	for t in p.split(";", false):
		r.append(t.strip_edges().rstrip("\\").to_lower())
	return r


func _hat(p: String, ordner: String) -> bool:
	return ordner.rstrip("\\").to_lower() in _teile(p)


func _expand(t: String) -> String:
	var re := RegEx.new()
	re.compile("(?i)%path%")
	return re.sub(t, _fpath(), true)


func _neues_fenster() -> bool:
	var f := FensterCmd.fenster_aktuell
	return f != null and f.get_meta("nach_fix", false)


func cmd_eigen(prog: String, args: Array) -> Variant:
	if _voll:
		_voll = false
		return null
	var p := prog.to_lower()
	var roh := " ".join(args.map(func(a): return str(a)))
	# Voller Pfad zu System32: läuft wie gewohnt
	if p.begins_with("c:\\windows\\system32\\"):
		var kurz := p.trim_prefix("c:\\windows\\system32\\").trim_suffix(".exe")
		if not befund_voll and kurz == "ping":
			befund_voll = true
			log_event("Voller Pfad: C:\\Windows\\System32\\ping.exe läuft")
		if kurz == "setx":
			return _setx(args)
		if kurz == "where":
			return _where(args)
		_voll = true
		var os = Game.hud.bildschirm.os
		return FensterCmd.ausfuehren(os, (kurz + " " + roh).strip_edges(), FensterCmd.fenster_aktuell)
	match p:
		"echo":
			if "%" in roh.to_lower() and "path" in roh.to_lower():
				if not befund_path and _fpath() == KRON:
					befund_path = true
					log_event("echo %%PATH%%: %s" % KRON)
				return _expand(roh)
			return null
		"path":
			if args.is_empty():
				return "PATH=" + _fpath()
			return _set_fenster(_expand(roh.trim_prefix("=")))
		"set":
			if roh.to_lower().begins_with("path="):
				return _set_fenster(_expand(roh.substr(5)))
			if roh.to_lower() in ["path", ""]:
				return "Path=" + _fpath()
			return null
		"krondiag", "krondiag.exe":
			if not _hat(_fpath(), KRON):
				return _nicht_gefunden(prog)
			Game.add_time(10, "sicht")
			if _neues_fenster() and _behoben() and not test_kron:
				test_kron = true
				log_event("Test: krondiag in neuer Eingabeaufforderung")
			return "KronDiag 4.3 – Werkstattdiagnose\nInitialisiere Protokoll ... OK\nSensoren ... 14 gefunden\nDiagnose bereit."
	if p in EXTERN:
		if not _hat(_fpath(), "C:\\Windows\\system32"):
			return _nicht_gefunden(prog)
		if p == "setx":
			return _setx(args)
		if p == "where":
			return _where(args)
		if p == "ping" and _neues_fenster() and _behoben() and not test_ping:
			test_ping = true
			log_event("Test: ping in neuer Eingabeaufforderung")
	return null


func _nicht_gefunden(prog: String) -> String:
	return "Der Befehl \"%s\" ist entweder falsch geschrieben oder\nkonnte nicht gefunden werden." % prog


func _set_fenster(neu: String) -> String:
	var f := FensterCmd.fenster_aktuell
	var w := neu.replace("\"", "").strip_edges()
	if f != null:
		f.set_meta("env_path", w)
	log_event("set PATH (nur dieses Fenster): %s" % w)
	if _hat(w, "C:\\Windows\\system32") and not _behoben():
		nur_set = true
	return ""


func _where(args: Array) -> String:
	if args.is_empty():
		return "FEHLER: Ungültige Syntax. Muster fehlt."
	var n := str(args[0]).to_lower().trim_suffix(".exe")
	if n in EXTERN and _hat(_fpath(), "C:\\Windows\\system32"):
		return "C:\\Windows\\System32\\%s.exe" % n
	if n == "krondiag" and _hat(_fpath(), KRON):
		return KRON + "\\krondiag.exe"
	return "INFORMATION: Es konnten keine Dateien mit dem angegebenen Muster gefunden werden."


func _setx(args: Array) -> String:
	var maschine := false
	var werte: Array = []
	for a in args:
		var s := str(a)
		if s.to_lower() == "/m":
			maschine = true
		else:
			werte.append(s)
	if werte.size() < 2 or str(werte[0]).to_lower() != "path":
		return "FEHLER: Ungültige Syntax.\nGeben Sie \"SETX /?\" ein, um die Syntax anzuzeigen."
	var w := _expand(" ".join(werte.slice(1)).replace("\"", "")).strip_edges()
	if maschine:
		sys_path = w
	else:
		user_path = w
	Game.add_time(15)
	log_event("setx %sPATH \"%s\"" % ["/M " if maschine else "", w])
	test_ping = false
	test_kron = false
	var neu := sys_path + ((";" + user_path) if user_path != "" else "")
	if _hat(neu, "C:\\Windows\\system32") and not _hat(neu, KRON) and not kron_weg:
		kron_weg = true
		malus.append([-10, "KronDiag-Ordner aus PATH entfernt: krondiag startet nicht mehr."])
	if _hat(neu, KRON):
		kron_weg = false
	return "\nERFOLGREICH: Angegebener Wert wurde gespeichert."


func _behoben() -> bool:
	var p := sys_path + ((";" + user_path) if user_path != "" else "")
	return _hat(p, "C:\\Windows\\system32") and _hat(p, "C:\\Windows")


func _ursache_bekannt() -> bool:
	return befund_path and befund_voll


func informieren_text() -> String:
	return "Meister informieren (KronDiag-Setup überschreibt PATH)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Das Setup hat einfach alles überschrieben? Das melde ich dem Hersteller – und Jonas installiert nichts mehr ohne mich."
	log_event("Meister informiert (PATH, Hersteller melden)")
	talk_customer()


func admin_ziel() -> String:
	if not befund_path:
		return "cmd: echo %PATH% – wo sucht Fenster OS nach Programmen?"
	if not _behoben():
		return "PATH dauerhaft reparieren: C:\\Windows\\System32\\setx.exe /M PATH \"%s;%s\"" % [SYSTEM, KRON]
	if not (test_ping and test_kron):
		return "Neue Eingabeaufforderung öffnen (exit, dann cmd): ping fs01 und krondiag testen."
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
	if not befund_path:
		return "„Nicht gefunden“ bei allen System-Programmen: echo %PATH% zeigt den Suchpfad."
	if not _behoben():
		return "setx liegt selbst in System32 – mit vollem Pfad aufrufen. set wirkt nur im offenen Fenster, setx /M dauerhaft."
	return "setx gilt erst in neuen Fenstern: Eingabeaufforderung schließen und neu öffnen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return _behoben() and not kron_weg
		"test1":
			return test_ping and test_kron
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
	var silver: bool = bronze and not kron_weg and test_ping and test_kron and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Systemvariable PATH enthält wieder System32 und Windows"],
		[bronze and not kron_weg, "KronDiag-Ordner bleibt im PATH"],
		[test_ping and test_kron, "Funktionstest in neuer Eingabeaufforderung: ping und krondiag"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Änderung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: PATH und Gegenprobe mit vollem Pfad belegt"],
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
	var s := "Fragen: was passiert (alles „nicht gefunden“), seit wann (KronDiag-Setup), muss krondiag weiter gehen (ja). Nicht neu installieren. "
	s += "cmd: echo %PATH% – nur C:\\Programme\\KronDiag\\bin. C:\\Windows\\System32\\ping.exe fs01 – geht: Dateien da, Suchpfad fehlt. "
	s += "C:\\Windows\\System32\\setx.exe /M PATH \"%s;%s\" (set wirkt nur im Fenster). Neue Eingabeaufforderung: ping fs01, krondiag. Ticket, Meister informieren." % [SYSTEM, KRON]
	return s
