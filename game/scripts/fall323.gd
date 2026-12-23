class_name Fall323
extends FallAdmin
## Auftrag 3.23: „KronDiag-Weboberfläche startet nicht – Port belegt“ – interner Auftrag: Am Werkstatt-PC auf
## Werkbank 2 startet die Weboberfläche von KronDiag (`krondiag /web`, Port 8080, das Tablet an der Hebebühne zeigt
## darauf) mit „Port 8080 wird bereits verwendet (10048)“. Ein Rest von PC TurboPutz, der „TurboPutz Update-Agent“,
## lauscht dort und startet über die Autostart-Apps bei jeder Anmeldung. Methode: `netstat -ano` (8080 LISTENING,
## PID), `tasklist /fi "PID eq …"` (Prozessname), `taskkill /pid … /f`, Autostart im Task-Manager deaktivieren,
## neu starten und prüfen. Fallen: Systemprozesse beenden (PID 4, svchost), KronDiag auf einen anderen Port legen
## (Fangfrage, Bronze). Fehlerbild: os-port-belegt. Koordinaten: Werkstatt-PC auf Werkbank 2.

const PID_PUTZ := 5124
const PORT := 8080
## [Name, PID, Sitzung, Speicher]; TurboPutz nur, solange er läuft
const PROZESSE := [["System", 4, "Services", "144 K"], ["svchost.exe", 1012, "Services", "24.880 K"], ["lsass.exe", 732, "Services", "18.412 K"],
	["spoolsv.exe", 2388, "Services", "14.020 K"], ["explorer.exe", 4620, "Console", "96.330 K"], ["turboputzupd.exe", PID_PUTZ, "Console", "18.240 K"]]

const FRAGEN_323 := [
	{"id": "was", "frage": "Was passiert beim Start der Weboberfläche?",
		"antwort": "Fenster geht kurz auf: „Port 8080 wird bereits verwendet“. Das Tablet an der Hebebühne zeigt nur „Seite nicht erreichbar“.",
		"notiz": "Port 8080 belegt: Wer lauscht dort? netstat."},
	{"id": "port", "frage": "Muss es Port 8080 bleiben?",
		"antwort": "Ja, das Tablet, die Lesezeichen und der Aushang mit QR-Code zeigen alle auf 8080.",
		"notiz": "Port 8080 bleibt – den Fremdprozess finden, nicht KronDiag verlegen."},
	{"id": "seit", "frage": "Hat sich am PC etwas geändert?",
		"antwort": "Nicht dass ich wüsste. Seit Jonas TurboPutz runtergeworfen hat, ist Ruhe – dachte ich.",
		"notiz": "TurboPutz deinstalliert – Reste prüfen (Autostart)."},
	# Fangfrage
	{"id": "anderer", "falle": true, "frage": "Ich stelle KronDiag einfach auf Port 8081 um.",
		"antwort": "Und dann klebe ich neue QR-Codes und stelle jedes Lesezeichen um? Finde lieber raus, wer da drauf sitzt.",
		"notiz": "Falle: Port verlegen statt Ursache suchen."},
]

const ZEILEN_323 := [
	{"id": "fa", "text": "Auftrag: KronDiag-Weboberfläche startet nicht (Port 8080 belegt)"},
	{"id": "befund", "text": "Befund: netstat -ano – 0.0.0.0:8080 LISTENING PID 5124; tasklist: turboputzupd.exe (TurboPutz-Rest)"},
	{"id": "port", "text": "KronDiag auf Port 8081 umgestellt"},
	{"id": "inst", "text": "turboputzupd.exe beendet (taskkill), Autostart „TurboPutz Update-Agent“ deaktiviert"},
	{"id": "test1", "text": "Test nach Neustart: Port 8080 von krondiag.exe belegt, Weboberfläche erreichbar"},
	{"id": "kunde", "text": "Meister informiert: TurboPutz-Rest entfernt, Tablet geht wieder"},
]

var putz_laeuft := true
var autostart_an := true
var web_laeuft := false
var web_port := PORT
var befund_netstat := false
var befund_tasklist := false
var test_ok := false
var system_tot := false
var lief_8080 := false
var _nach_neustart := false   ## Start mit deaktiviertem Autostart


func _init() -> void:
	last_line = "Moin! Die KronDiag-Weboberfläche am PC auf Werkbank 2 startet nicht mehr, angeblich ist der Port belegt. Das Tablet an der Hebebühne zeigt nichts."


func auftrag_id() -> String:
	return "3.23"


func titel() -> String:
	return "Auftrag 3.23: „KronDiag-Weboberfläche startet nicht – Port belegt“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_323


func ticket_zeilen() -> Array:
	return ZEILEN_323


func ticket_nr() -> String:
	return "#20261223-323"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder nutzt die KronDiag-Weboberfläche am Tablet an der Hebebühne.", "farbe": Color(0.25, 0.35, 0.3)}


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


	putz_laeuft = true
	autostart_an = true


func on_os_started() -> void:
	super()
	putz_laeuft = autostart_an
	web_laeuft = false
	_nach_neustart = not autostart_an


func autostart_apps() -> Array:
	return [["Kronwerk Tools", "Kronwerk", "Aktiviert", "Niedrig"],
		["TurboPutz Update-Agent", "TurboPutz Software", "Aktiviert" if autostart_an else "Deaktiviert", "Mittel"]]


func autostart_setzen(name_: String, an: bool) -> void:
	if name_ == "TurboPutz Update-Agent" and autostart_an != an:
		autostart_an = an
		test_ok = false
		log_event("Autostart „TurboPutz Update-Agent“ %s" % ("aktiviert" if an else "deaktiviert"))


func _prozesse() -> Array:
	var r: Array = []
	for p in PROZESSE:
		if p[1] == PID_PUTZ and not putz_laeuft:
			continue
		r.append(p)
	if web_laeuft:
		r.append(["krondiag.exe", 6036, "Console", "42.118 K"])
	return r


func _netstat() -> String:
	var s := "\nAktive Verbindungen\n\n  Proto  Lokale Adresse         Remoteadresse          Status           PID\n"
	s += "  TCP    0.0.0.0:135            0.0.0.0:0              ABHÖREN          1012\n"
	s += "  TCP    0.0.0.0:445            0.0.0.0:0              ABHÖREN          4\n"
	if putz_laeuft:
		s += "  TCP    0.0.0.0:%d           0.0.0.0:0              ABHÖREN          %d\n" % [PORT, PID_PUTZ]
	elif web_laeuft and web_port == PORT:
		s += "  TCP    0.0.0.0:%d           0.0.0.0:0              ABHÖREN          6036\n" % PORT
	if web_laeuft and web_port != PORT:
		s += "  TCP    0.0.0.0:%d           0.0.0.0:0              ABHÖREN          6036\n" % web_port
	s += "  TCP    10.20.0.57:49712       10.20.0.10:445         HERGESTELLT      4\n"
	return s


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var roh := " ".join(args.map(func(a): return str(a))).replace("\"", "")
	match p:
		"netstat":
			Game.add_time(5, "netz")
			if putz_laeuft and not befund_netstat:
				befund_netstat = true
				log_event("netstat -ano: 8080 ABHÖREN, PID %d" % PID_PUTZ)
			if not putz_laeuft and web_laeuft and web_port == PORT and _behoben() and not test_ok and _nach_neustart:
				test_ok = true
				log_event("Test: netstat – 8080 von krondiag.exe (PID 6036)")
			return _netstat()
		"tasklist":
			Game.add_time(4, "sicht")
			var filt := -1
			var re := RegEx.new()
			re.compile("(?i)pid\\s+eq\\s+(\\d+)")
			var m := re.search(roh)
			if m != null:
				filt = int(m.get_string(1))
			var s := "\nAbbildname                     PID Sitzungsname       Sitz.-Nr. Speichernutzung\n========================= ======== ================ =========== ===============\n"
			var n := 0
			for pr in _prozesse():
				if filt >= 0 and pr[1] != filt:
					continue
				s += "%-25s %8d %-16s %11d %15s\n" % [pr[0], pr[1], pr[2], 0 if pr[2] == "Services" else 1, pr[3]]
				n += 1
			if filt == PID_PUTZ and n > 0 and not befund_tasklist:
				befund_tasklist = true
				log_event("tasklist: PID %d = turboputzupd.exe" % PID_PUTZ)
			if n == 0:
				return "INFORMATION: Es werden keine Aufgaben mit den angegebenen Kriterien ausgeführt."
			return s
		"taskkill":
			Game.add_time(5)
			var re := RegEx.new()
			re.compile("(?i)/pid\\s+(\\d+)")
			var m := re.search(roh)
			var ziel := -1
			if m != null:
				ziel = int(m.get_string(1))
			elif "turboputzupd" in roh.to_lower():
				ziel = PID_PUTZ
			if ziel == -1:
				return "FEHLER: Ungültige Syntax. /PID oder /IM fehlt."
			for pr in _prozesse():
				if pr[1] != ziel:
					continue
				if ziel == PID_PUTZ:
					putz_laeuft = false
					test_ok = false
					log_event("taskkill: turboputzupd.exe beendet")
					return "ERFOLGREICH: Der Prozess mit PID %d wurde beendet." % ziel
				if ziel == 4:
					return "FEHLER: Der Prozess mit PID 4 konnte nicht beendet werden.\nUrsache: Zugriff verweigert."
				if not system_tot:
					system_tot = true
					malus.append([-10, "Systemprozess %s (PID %d) beendet – das System wird instabil." % [pr[0], ziel]])
				return "ERFOLGREICH: Der Prozess mit PID %d wurde beendet." % ziel
			return "FEHLER: Der Prozess \"%d\" wurde nicht gefunden." % ziel
		"krondiag", "krondiag.exe":
			Game.add_time(8, "sicht")
			var port := PORT
			var re := RegEx.new()
			re.compile("(?i)/port\\s+(\\d+)")
			var m := re.search(roh)
			if m != null:
				port = int(m.get_string(1))
			if not "/web" in roh.to_lower():
				return "KronDiag 4.3 – Werkstattdiagnose\nDiagnose bereit. (Weboberfläche: krondiag /web)"
			if port == PORT and putz_laeuft:
				return "KronDiag 4.3 – Weboberfläche\nFEHLER: Port %d wird bereits verwendet. (WSAEADDRINUSE 10048)\nDie Weboberfläche wurde nicht gestartet." % PORT
			web_laeuft = true
			web_port = port
			if port != PORT:
				log_event("KronDiag-Weboberfläche auf Port %d (statt 8080)" % port)
			else:
				lief_8080 = true
				log_event("KronDiag-Weboberfläche auf Port 8080 gestartet")
			return "KronDiag 4.3 – Weboberfläche\nLausche auf http://0.0.0.0:%d/ … bereit." % port
	return null


func _behoben() -> bool:
	return not autostart_an and lief_8080


func _ursache_bekannt() -> bool:
	return befund_netstat and befund_tasklist


func informieren_text() -> String:
	return "Meister informieren (TurboPutz-Rest entfernt)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Schon wieder TurboPutz! Das Tablet zeigt wieder alles. Danke."
	log_event("Meister informiert (Port 8080 frei)")
	talk_customer()


func admin_ziel() -> String:
	if not befund_netstat:
		return "cmd: netstat -ano – wer lauscht auf Port 8080?"
	if not befund_tasklist:
		return "Prozess zur PID: tasklist /fi \"PID eq %d\"" % PID_PUTZ
	if putz_laeuft:
		return "Prozess beenden: taskkill /pid %d /f" % PID_PUTZ
	if autostart_an:
		return "Task-Manager > Autostart-Apps: „TurboPutz Update-Agent“ deaktivieren."
	if not lief_8080:
		return "Weboberfläche starten: krondiag /web"
	if not test_ok:
		return "Neu starten, krondiag /web, netstat -ano prüfen."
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
	if not befund_netstat:
		return "netstat -ano zeigt lauschende Ports mit der Prozess-ID (PID)."
	if not befund_tasklist:
		return "tasklist /fi \"PID eq …\" verrät, welches Programm hinter der PID steckt."
	if autostart_an:
		return "taskkill hilft bis zum nächsten Start – der Agent kommt über die Autostart-Apps zurück."
	return "Nach einem Neustart prüfen, ob 8080 jetzt KronDiag gehört."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"port":
			return web_port != PORT
		"inst":
			return not autostart_an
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
	var bronze: bool = lief_8080 or (web_laeuft and web_port != PORT)
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "KronDiag-Weboberfläche läuft"],
		[_behoben(), "Port 8080 frei: Agent beendet, Autostart deaktiviert"],
		[test_ok, "Funktionstest nach Neustart: 8080 gehört krondiag.exe"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Änderung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: PID und Prozess mit netstat/tasklist belegt"],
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
	var s := "Fragen: was passiert (Port belegt), muss es 8080 bleiben (ja), was hat sich geändert (TurboPutz). Nicht auf einen anderen Port ausweichen. "
	s += "cmd: netstat -ano – 0.0.0.0:8080 ABHÖREN, PID 5124. tasklist /fi \"PID eq 5124\" – turboputzupd.exe. taskkill /pid 5124 /f; Task-Manager > Autostart-Apps: TurboPutz Update-Agent deaktivieren. "
	s += "Neu starten, krondiag /web, netstat: 8080 gehört krondiag.exe. Keine Systemprozesse beenden. Ticket, Meister informieren."
	return s
