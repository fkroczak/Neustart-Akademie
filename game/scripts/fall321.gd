class_name Fall321
extends FallAdmin
## Auftrag 3.21: „Scan-Agent startet nicht mehr (Fehler 1068)“ – interner Auftrag: Am Werkstatt-PC auf Werkbank 2
## startet der Dienst „KronScan Agent“ nicht mehr. Er hängt vom Dienst WebClient ab, den die „Dienste-Optimierung“ von
## PC TurboPutz (3.14) deaktiviert hat. Methode: `sc query` (gestoppt), `sc start` (FEHLER 1068), `sc qc` liest
## DEPENDENCIES, `sc qc WebClient` zeigt DISABLED, `sc config WebClient start= demand`, Agent starten, `sc query`
## RUNNING. Fallen: Abhängigkeit entfernen (`depend= /`: Agent läuft, Upload scheitert), Agent neu installieren
## (Fangfrage). Fehlerbild: os-dienst-abhaengigkeit. Koordinaten: Werkstatt-PC auf Werkbank 2.

const AGENT := "KronScanAgent"

const START_TYPEN := {"boot": 0, "system": 1, "auto": 2, "demand": 3, "disabled": 4}
const START_TEXT := {0: "BOOT_START", 1: "SYSTEM_START", 2: "AUTO_START", 3: "DEMAND_START", 4: "DISABLED"}

const FRAGEN_321 := [
	{"id": "was", "frage": "Woran merkst du, dass der Scan-Agent nicht läuft?",
		"antwort": "Unten rechts steht „Scan-Agent nicht verbunden“, und Scans vom Gerät kommen am PC nicht an.",
		"notiz": "Dienst KronScan Agent läuft nicht: Dienststatus prüfen."},
	{"id": "seit", "frage": "Seit wann?",
		"antwort": "Seit Jonas mit TurboPutz die „Dienste optimiert“ hat. Das Ding haben wir längst runtergeschmissen.",
		"notiz": "TurboPutz hat Dienste umgestellt – auch nach der Deinstallation."},
	{"id": "neustart", "frage": "Hilft ein Neustart?",
		"antwort": "Nein, schon dreimal probiert.",
		"notiz": "Startet auch beim Systemstart nicht: Starttyp oder Abhängigkeit."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich installiere den Scan-Agent einfach neu.",
		"antwort": "Dafür brauchst du den Lizenzschlüssel vom Händler, und der ist im Urlaub. Geht das nicht anders?",
		"notiz": "Falle: Neuinstallation statt Ursache suchen."},
]

const ZEILEN_321 := [
	{"id": "fa", "text": "Auftrag: Dienst KronScan Agent startet nicht"},
	{"id": "befund", "text": "Befund: sc start – FEHLER 1068; sc qc – abhängig von WebClient, WebClient DISABLED"},
	{"id": "neu", "text": "KronScan Agent neu installiert"},
	{"id": "inst", "text": "sc config WebClient start= demand, Abhängigkeit unverändert, Agent gestartet"},
	{"id": "test1", "text": "Test: sc query KronScanAgent – RUNNING"},
	{"id": "kunde", "text": "Meister informiert: TurboPutz-Rest behoben, Scan testen"},
]

var dienste := {}
var befund_1068 := false
var befund_dep := false
var test_ok := false
var dep_entfernt := false
var agent_lief := false


func _init() -> void:
	last_line = "Moin! Der Scan-Agent am PC auf Werkbank 2 startet nicht mehr. Schau bitte mal, was da los ist."


func auftrag_id() -> String:
	return "3.21"


func titel() -> String:
	return "Auftrag 3.21: „Scan-Agent startet nicht mehr (Fehler 1068)“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_321


func ticket_zeilen() -> Array:
	return ZEILEN_321


func ticket_nr() -> String:
	return "#20261223-321"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. PC TurboPutz hat am Werkstatt-PC auch Dienste „optimiert“.", "farbe": Color(0.25, 0.35, 0.3)}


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


	dienste = {
		AGENT: {"anzeige": "KronScan Agent", "start": 2, "laeuft": false, "dep": ["WebClient", "LanmanWorkstation"],
			"pfad": "\"C:\\Programme\\KronScan\\agent.exe\" -service", "konto": "LocalSystem", "typ": "10  WIN32_OWN_PROCESS"},
		"WebClient": {"anzeige": "WebClient", "start": 4, "laeuft": false, "dep": ["MRxDAV"],
			"pfad": "C:\\Windows\\system32\\svchost.exe -k LocalService -p", "konto": "NT AUTHORITY\\LocalService", "typ": "30  WIN32"},
		"MRxDAV": {"anzeige": "WebDav Client Redirector Driver", "start": 3, "laeuft": true, "dep": [],
			"pfad": "System32\\drivers\\mrxdav.sys", "konto": "", "typ": "2  FILE_SYSTEM_DRIVER"},
		"LanmanWorkstation": {"anzeige": "Arbeitsstationsdienst", "start": 2, "laeuft": true, "dep": ["Bowser", "MRxSmb20", "NSI"],
			"pfad": "C:\\Windows\\System32\\svchost.exe -k NetworkService -p", "konto": "NT AUTHORITY\\NetworkService", "typ": "30  WIN32"},
	}


func _dienst(n: String) -> String:
	var l := n.replace("\"", "").to_lower()
	for d in dienste:
		if d.to_lower() == l or str(dienste[d]["anzeige"]).to_lower() == l:
			return d
	return ""


## Startet einen Dienst samt Abhängigkeiten; Ergebnis "" oder Fehlercode.
func _starten(n: String) -> String:
	var d: Dictionary = dienste[n]
	if d["laeuft"]:
		return "1056"
	if d["start"] == 4:
		return "1058"
	for a in d["dep"]:
		if dienste.has(a):
			var e := _starten(a)
			if e != "" and e != "1056":
				return "1068"
	d["laeuft"] = true
	if n == AGENT:
		agent_lief = true
	log_event("Dienst %s gestartet" % n)
	return ""


func on_os_started() -> void:
	super()
	for n in dienste:
		if dienste[n]["start"] == 2 and not dienste[n]["laeuft"]:
			_starten(n)


func on_pc_off(clean: bool) -> void:
	for n in dienste:
		dienste[n]["laeuft"] = n in ["MRxDAV", "LanmanWorkstation"]
	super(clean)


func _query(n: String) -> String:
	var d: Dictionary = dienste[n]
	return "\nSERVICE_NAME: %s\n        TYPE               : %s\n        STATE              : %s\n        WIN32_EXIT_CODE    : %s\n        SERVICE_EXIT_CODE  : 0  (0x0)\n        CHECKPOINT         : 0x0\n        WAIT_HINT          : 0x0" % [n, d["typ"],
		"4  RUNNING\n                                (STOPPABLE, NOT_PAUSABLE, ACCEPTS_SHUTDOWN)" if d["laeuft"] else "1  STOPPED",
		"0  (0x0)" if d["laeuft"] else ("1077  (0x435)" if d["start"] == 4 else "1068  (0x42c)")]


func _qc(n: String) -> String:
	var d: Dictionary = dienste[n]
	var deps := ""
	for i in d["dep"].size():
		deps += ("        DEPENDENCIES       : %s\n" if i == 0 else "                           : %s\n") % d["dep"][i]
	if deps == "":
		deps = "        DEPENDENCIES       :\n"
	return "[SC] QueryServiceConfig ERFOLG\n\nSERVICE_NAME: %s\n        TYPE               : %s\n        START_TYPE         : %d   %s\n        ERROR_CONTROL      : 1   NORMAL\n        BINARY_PATH_NAME   : %s\n        LOAD_ORDER_GROUP   :\n        TAG                : 0\n        DISPLAY_NAME       : %s\n%s        SERVICE_START_NAME : %s" % [n, d["typ"], d["start"], START_TEXT[d["start"]], d["pfad"], d["anzeige"], deps, d["konto"]]


## sc query/qc/config/start/stop und net start für die Dienste des Falls.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	if p == "net" and args.size() >= 2 and str(args[0]).to_lower() in ["start", "stop"]:
		var n := _dienst(" ".join(args.slice(1)))
		if n == "":
			return null
		Game.add_time(5, "netz")
		if str(args[0]).to_lower() == "stop":
			dienste[n]["laeuft"] = false
			return "%s wurde erfolgreich beendet." % dienste[n]["anzeige"]
		var e := _starten(n)
		_nach_start(n, e)
		if e == "":
			return "%s wird gestartet.\n%s wurde erfolgreich gestartet." % [dienste[n]["anzeige"], dienste[n]["anzeige"]]
		if e == "1056":
			return "Der angeforderte Dienst wurde bereits gestartet."
		if e == "1058":
			return "Systemfehler 1058 aufgetreten.\n\nDer angegebene Dienst kann nicht gestartet werden. Er ist deaktiviert oder nicht mit aktivierten Geräten verbunden."
		return "Systemfehler 1068 aufgetreten.\n\nDer Abhängigkeitsdienst oder die Abhängigkeitsgruppe konnte nicht gestartet werden."
	if p != "sc":
		return null
	Game.add_time(4, "netz")
	if args.size() < 2:
		return "BESCHREIBUNG:\n        SC ist ein Befehlszeilenprogramm für die Kommunikation mit dem Dienststeuerungs-Manager.\nSYNTAX:\n        sc <Server> [Befehl] [Dienstname] <Option1> <Option2>...\n  query, qc, start, stop, config"
	var cmd := str(args[0]).to_lower()
	var n := _dienst(str(args[1]))
	if n == "":
		return "[SC] OpenService FEHLER 1060:\n\nDer angegebene Dienst ist kein installierter Dienst."
	match cmd:
		"query":
			if n == AGENT and dienste[n]["laeuft"] and _behoben() and not test_ok:
				test_ok = true
				log_event("Test: sc query KronScanAgent – RUNNING")
			return _query(n)
		"qc":
			if n == AGENT:
				befund_dep = true
			if n == "WebClient" and dienste[n]["start"] == 4 and befund_dep:
				log_event("sc qc WebClient: START_TYPE 4 DISABLED")
			return _qc(n)
		"start":
			var e := _starten(n)
			_nach_start(n, e)
			if e == "":
				return _query(n).replace("4  RUNNING\n                                (STOPPABLE, NOT_PAUSABLE, ACCEPTS_SHUTDOWN)", "2  START_PENDING\n                                (NOT_STOPPABLE, NOT_PAUSABLE, IGNORES_SHUTDOWN)")
			if e == "1056":
				return "[SC] StartService FEHLER 1056:\n\nEine Instanz des Dienstes wird bereits ausgeführt."
			if e == "1058":
				return "[SC] StartService FEHLER 1058:\n\nDer angegebene Dienst kann nicht gestartet werden. Er ist deaktiviert oder nicht mit aktivierten Geräten verbunden."
			return "[SC] StartService FEHLER 1068:\n\nDer Abhängigkeitsdienst oder die Abhängigkeitsgruppe konnte nicht gestartet werden."
		"stop":
			dienste[n]["laeuft"] = false
			test_ok = false
			return _query(n).replace("1  STOPPED", "3  STOP_PENDING")
		"config":
			return _config(n, args.slice(2))
	return "[SC] Unbekannter Befehl: %s" % cmd


func _nach_start(n: String, e: String) -> void:
	if n == AGENT and e == "1068" and not befund_1068:
		befund_1068 = true
		log_event("sc start KronScanAgent: FEHLER 1068 (Abhängigkeit)")


func _config(n: String, rest: Array) -> String:
	var opts := {}
	var i := 0
	while i < rest.size():
		var a := str(rest[i]).to_lower()
		if a.ends_with("=") and i + 1 < rest.size():
			opts[a.trim_suffix("=")] = str(rest[i + 1])
			i += 2
		elif "=" in a and not a.ends_with("="):
			opts[a.get_slice("=", 0)] = str(rest[i]).get_slice("=", 1)
			i += 1
		else:
			return "[SC] ChangeServiceConfig FEHLER 87:\n\nDie Parameter sind falsch.\n(Hinweis: nach start= ein Leerzeichen, z. B. start= demand)"
	if opts.is_empty():
		return "[SC] ChangeServiceConfig FEHLER 87:\n\nDie Parameter sind falsch."
	if opts.has("start"):
		var w := str(opts["start"]).to_lower()
		if not START_TYPEN.has(w):
			return "[SC] ChangeServiceConfig FEHLER 87:\n\nDie Parameter sind falsch."
		dienste[n]["start"] = START_TYPEN[w]
		log_event("sc config %s start= %s" % [n, w])
	if opts.has("depend"):
		var w := str(opts["depend"])
		dienste[n]["dep"] = [] if w == "/" else Array(w.split("/", false))
		log_event("sc config %s depend= %s" % [n, w])
		if n == AGENT and not "WebClient" in dienste[n]["dep"] and not dep_entfernt:
			dep_entfernt = true
			malus.append([-10, "Abhängigkeit des Scan-Agents entfernt: Er startet, kann ohne WebClient aber nicht hochladen."])
	Game.add_time(8)
	test_ok = false
	return "[SC] ChangeServiceConfig ERFOLG"


func _behoben() -> bool:
	return (dienste[AGENT]["laeuft"] or agent_lief) and dienste["WebClient"]["start"] != 4 and not dep_entfernt


func _ursache_bekannt() -> bool:
	return befund_1068 and befund_dep


func informieren_text() -> String:
	return "Meister informieren (WebClient wieder aktiviert, Scan testen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "„Scan-Agent verbunden“ – endlich. Ich schick gleich einen Testscan."
	log_event("Meister informiert (WebClient auf Manuell, Agent läuft)")
	talk_customer()


func admin_ziel() -> String:
	if not befund_1068:
		return "cmd: sc query KronScanAgent, sc start KronScanAgent – welcher Fehler?"
	if not befund_dep:
		return "Abhängigkeiten lesen: sc qc KronScanAgent"
	if dienste["WebClient"]["start"] == 4:
		return "WebClient wieder erlauben: sc config WebClient start= demand"
	if not dienste[AGENT]["laeuft"]:
		return "Agent starten: sc start KronScanAgent"
	if not test_ok:
		return "Prüfen: sc query KronScanAgent"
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
	if not befund_1068:
		return "sc start KronScanAgent zeigt den Fehlercode."
	if not befund_dep:
		return "1068 = ein Dienst, von dem er abhängt, startet nicht. sc qc zeigt DEPENDENCIES."
	if dienste["WebClient"]["start"] == 4:
		return "Ein deaktivierter Dienst startet auch als Abhängigkeit nicht. Starttyp ändern – Abhängigkeit nicht löschen."
	return "Agent starten und mit sc query prüfen."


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
	var bronze: bool = _behoben()
	var silver: bool = bronze and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "KronScan Agent läuft, WebClient erlaubt, Abhängigkeit unverändert"],
		[test_ok, "Funktionstest: sc query zeigt RUNNING"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Änderung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Fehler 1068 und Abhängigkeit belegt"],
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
	var s := "Fragen: woran gemerkt, seit wann (TurboPutz), hilft Neustart (nein). Nicht neu installieren. "
	s += "cmd: sc start KronScanAgent – FEHLER 1068. sc qc KronScanAgent – DEPENDENCIES WebClient, LanmanWorkstation. sc qc WebClient – DISABLED. "
	s += "sc config WebClient start= demand (Leerzeichen nach start=), sc start KronScanAgent, sc query: RUNNING. Abhängigkeit nicht entfernen. Ticket, Meister informieren."
	return s
