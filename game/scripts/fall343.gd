class_name Fall343
extends FallAdmin
## Auftrag 3.43: „KronDiag-Weboberfläche nur am PC selbst erreichbar“ – Nach dem Neuaufsetzen des Werkstatt-PCs
## (Werkbank 2) läuft `krondiag /web` auf Port 8080 und ist am PC unter localhost erreichbar, das Tablet und der
## Stehpult-PC bekommen eine Zeitüberschreitung. Jonas hat bei der Installation das Firewall-Fenster mit „Abbrechen“
## geschlossen: Fenster OS legt dann für das Programm eingehende Sperrregeln an (Profil Privat und Öffentlich), und
## Sperrregeln gehen jeder Zulassungsregel vor. Methode: `netstat -ano` (0.0.0.0:8080 LISTENING),
## `powershell Test-NetConnection localhost -Port 8080`, `netsh advfirewall firewall show rule name=krondiag.exe`
## (zwei Block-Regeln), `delete rule name=krondiag.exe`, `add rule name="KronDiag Web" dir=in action=allow protocol=TCP
## localport=8080 profile=private remoteip=localsubnet`, Gegenprobe vom Stehpult (`werkstatt_pc_optionen()`).
## Nur eine Zulassungsregel = wirkt nicht; Regel für alle Profile/alle Adressen = Silber; Firewall aus = Falle.
## Fehlerbild: os-firewall-block. Koordinaten: Werkbank 2, Gegenprobe am Stehpult.

const PORT := 8080

const FRAGEN_343 := [
	{"id": "was", "frage": "Was passiert am Tablet?",
		"antwort": "„Seite nicht erreichbar – Zeitüberschreitung“. Am Werkstatt-PC selbst geht die Seite aber, wenn ich localhost eintippe.",
		"notiz": "Lokal erreichbar, von anderen Geräten Zeitüberschreitung – eingehend blockiert."},
	{"id": "install", "frage": "Kam bei der Installation von KronDiag eine Meldung?",
		"antwort": "Jonas sagt, da kam so ein Fenster von der Firewall, ob KronDiag ins Netz darf. Er hat auf „Abbrechen“ gedrückt, weil er sich nicht sicher war.",
		"notiz": "Firewall-Abfrage bei der Installation abgebrochen – Fenster OS legt dann Sperrregeln an."},
	{"id": "wer", "frage": "Wer soll auf die Oberfläche zugreifen?",
		"antwort": "Nur Geräte aus der Werkstatt: das Tablet an der Hebebühne und der PC am Stehpult. Das Gästenetz auf keinen Fall.",
		"notiz": "Zugriff nur aus dem Werkstattnetz (10.20.0.0/24), nicht aus dem Gästenetz."},
	# Fangfrage
	{"id": "aus", "falle": true, "frage": "Ich schalte die Firewall am Werkstatt-PC einfach ab.",
		"antwort": "Ganz ab? Der hängt doch im selben Netz wie alle anderen – das klingt nach einer schlechten Idee.",
		"notiz": "Falle: Firewall ganz abschalten statt gezielter Regel."},
]

const ZEILEN_343 := [
	{"id": "fa", "text": "Auftrag: KronDiag-Weboberfläche (Port 8080) nur lokal erreichbar"},
	{"id": "befund", "text": "Befund: eingehende Block-Regeln „krondiag.exe“ (Privat, Öffentlich) nach abgebrochener Firewall-Abfrage"},
	{"id": "aus", "text": "Fenster-Firewall abgeschaltet"},
	{"id": "inst", "text": "Block-Regeln gelöscht, eingehende Regel „KronDiag Web“ für TCP 8080 angelegt"},
	{"id": "test1", "text": "Test: Weboberfläche vom Stehpult-PC erreichbar"},
	{"id": "kunde", "text": "Meister informiert: Firewall-Abfragen nicht abbrechen, sondern bewusst entscheiden"},
]

var block_da := true
var allow_da := false
var allow_profile := "any"
var allow_remote := "any"
var firewall_aus := false
var befund_netstat := false
var befund_lokal := false
var befund_regel := false
var test_ok := false


func _init() -> void:
	last_line = "Seit Jonas Werkbank 2 neu aufgesetzt hat, kommt das Tablet nicht mehr an die KronDiag-Seite. Am PC selbst geht sie."


func auftrag_id() -> String:
	return "3.43"


func titel() -> String:
	return "Auftrag 3.43: „KronDiag-Weboberfläche nur am PC selbst erreichbar“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_343


func ticket_zeilen() -> Array:
	return ZEILEN_343


func ticket_nr() -> String:
	return "#20261224-343"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder nutzt die KronDiag-Oberfläche auf dem Tablet an der Hebebühne.", "farbe": Color(0.25, 0.35, 0.3)}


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


## Erreichbar von einem anderen Werkstattgerät (Profil Privat, 10.20.0.0/24)?
func erreichbar() -> bool:
	if firewall_aus:
		return true
	if block_da:
		return false
	return allow_da


func _eng() -> bool:
	return allow_profile in ["private", "domain,private", "private,domain"] and allow_remote in ["localsubnet", "10.20.0.0/24"]


func _behoben() -> bool:
	return erreichbar() and not firewall_aus and not block_da and allow_da


func _geaendert() -> void:
	test_ok = false


func werkstatt_pc_optionen() -> Array:
	return [["Gegenprobe: Weitblick Browser http://werkbank2:8080", gegenprobe]]


func gegenprobe() -> void:
	Game.add_time(30, "netz")
	var t := "Weitblick Browser · http://werkbank2:8080\n\n"
	if erreichbar():
		t += "KronDiag Werkstatt-Übersicht\n\nAuftrag 20261224-17   Diagnose läuft   62 %%\nAuftrag 20261224-19   wartet\n\nDie Seite lädt."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Gegenprobe vom Stehpult: KronDiag-Seite lädt")
	else:
		t += "Diese Seite ist nicht erreichbar\nwerkbank2 hat zu lange gebraucht, um zu antworten.\nERR_CONNECTION_TIMED_OUT"
		log_event("Gegenprobe vom Stehpult: Zeitüberschreitung")
	Game.hud.show_dialog("Stehpult-PC", t.replace("%%", "%"), [["Schließen", func(): Game.hud.close_dialog()]], "", "Werkstatt-PC")


func _regeln_text() -> String:
	var t := ""
	if block_da:
		for prof in ["Privat", "Öffentlich"]:
			t += "\nRegelname:                            krondiag.exe\n----------------------------------------------------------------------\nAktiviert:                            Ja\nRichtung:                             Eingehend\nProfile:                              %s\nLokale IP:                            Beliebig\nRemote-IP:                            Beliebig\nProtokoll:                            TCP\nProgramm:                             C:\\Programme\\KronDiag\\bin\\krondiag.exe\nAktion:                               Blockieren\n" % prof
	if allow_da:
		t += "\nRegelname:                            KronDiag Web\n----------------------------------------------------------------------\nAktiviert:                            Ja\nRichtung:                             Eingehend\nProfile:                              %s\nRemote-IP:                            %s\nProtokoll:                            TCP\nLokaler Port:                         %d\nAktion:                               Zulassen\n" % [_profil_text(), _remote_text(), PORT]
	if t == "":
		return "Keine Regeln entsprechen den angegebenen Kriterien."
	return t + "\nOK."


func _profil_text() -> String:
	match allow_profile:
		"any":
			return "Domäne,Privat,Öffentlich"
		"private":
			return "Privat"
		"public":
			return "Öffentlich"
	return allow_profile.replace("domain", "Domäne").replace("private", "Privat").replace("public", "Öffentlich")


func _remote_text() -> String:
	if allow_remote == "any":
		return "Beliebig"
	if allow_remote == "localsubnet":
		return "LocalSubnet"
	return allow_remote


static func _wert(al: String, key: String) -> String:
	var i := al.find(key + "=")
	if i < 0:
		return ""
	return al.substr(i + key.length() + 1).strip_edges().get_slice(" ", 0)


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower().replace("\"", "")
	var p := prog.to_lower()
	if p == "netstat":
		Game.add_time(8, "netz")
		if not befund_netstat:
			befund_netstat = true
			log_event("netstat -ano: 0.0.0.0:8080 LISTENING (krondiag.exe)")
		return "\nAktive Verbindungen\n\n  Proto  Lokale Adresse         Remoteadresse          Status           PID\n  TCP    0.0.0.0:135            0.0.0.0:0              ABHÖREN          912\n  TCP    0.0.0.0:445            0.0.0.0:0              ABHÖREN          4\n  TCP    0.0.0.0:8080           0.0.0.0:0              ABHÖREN          4120\n  TCP    10.20.0.52:49812       10.20.0.10:445         HERGESTELLT      4"
	if p == "powershell" and al.begins_with("test-netconnection"):
		Game.add_time(10, "netz")
		var lokal := "localhost" in al or "127.0.0.1" in al or "werkbank2" in al
		if lokal and not befund_lokal:
			befund_lokal = true
			log_event("Test-NetConnection localhost -Port 8080: True")
		return "\nComputerName     : %s\nRemoteAddress    : %s\nRemotePort       : %d\nInterfaceAlias   : %s\nSourceAddress    : %s\nTcpTestSucceeded : True" % ["localhost" if lokal else "werkbank2", "::1" if lokal else "10.20.0.52", PORT, "Loopback Pseudo-Interface 1" if lokal else "Ethernet", "::1" if lokal else "10.20.0.52"]
	if p == "powershell" and al.begins_with("get-netfirewallrule"):
		Game.add_time(10, "sicht")
		if block_da and not befund_regel:
			befund_regel = true
			log_event("Get-NetFirewallRule: krondiag.exe Block (Private, Public)")
		var t := "\nDisplayName   Direction Action Profile         Enabled\n-----------   --------- ------ -------         -------"
		if block_da:
			t += "\nkrondiag.exe  Inbound   Block  Private         True\nkrondiag.exe  Inbound   Block  Public          True"
		if allow_da:
			t += "\nKronDiag Web  Inbound   Allow  %-15s True" % ("Any" if allow_profile == "any" else allow_profile.capitalize())
		return t
	if p == "netsh" and al.begins_with("advfirewall"):
		Game.add_time(10, "netz")
		if "set allprofiles state off" in al or "set currentprofile state off" in al or "set privateprofile state off" in al:
			if not firewall_aus:
				firewall_aus = true
				malus.append([-15, "Firewall am Werkstatt-PC abgeschaltet: Alle Dienste offen für das ganze Netz."])
				log_event("netsh advfirewall set … state off (Falle)")
			_geaendert()
			return "OK."
		if "state on" in al:
			firewall_aus = false
			_geaendert()
			log_event("netsh advfirewall … state on")
			return "OK."
		if not "firewall" in al:
			return "Der folgende Befehl wurde nicht gefunden: %s" % al
		if " show rule" in al:
			if "krondiag" in al or "name=all" in al:
				if block_da and not befund_regel:
					befund_regel = true
					log_event("show rule krondiag.exe: zwei Block-Regeln (Privat, Öffentlich)")
				return _regeln_text()
			return "Keine Regeln entsprechen den angegebenen Kriterien."
		if " delete rule" in al:
			var n := _wert(al, "name")
			if n == "krondiag.exe" and block_da:
				block_da = false
				_geaendert()
				log_event("netsh delete rule name=krondiag.exe (2 Regeln gelöscht)")
				return "\n2 Regel(n) gelöscht.\nOK."
			if n.begins_with("krondiag") and allow_da and "web" in al:
				allow_da = false
				_geaendert()
				return "\n1 Regel(n) gelöscht.\nOK."
			return "Keine Regeln entsprechen den angegebenen Kriterien."
		if " set rule" in al and "krondiag.exe" in al and "action=allow" in al:
			if block_da:
				block_da = false
				allow_da = true
				allow_profile = "private,public"
				allow_remote = "any"
				_geaendert()
				log_event("netsh set rule krondiag.exe new action=allow (Privat und Öffentlich, alle Adressen)")
				return "\n2 Regel(n) aktualisiert.\nOK."
		if " add rule" in al:
			if not "dir=in" in al or not "action=allow" in al:
				return "Der angegebene Wert ist ungültig. dir= und action= sind erforderlich."
			var port := _wert(al, "localport")
			var prog_w := _wert(al, "program")
			if port != str(PORT) and not "krondiag.exe" in prog_w:
				return "OK.\n(Die Regel betrifft nicht Port %d.)" % PORT
			allow_da = true
			var prof := _wert(al, "profile")
			allow_profile = prof if prof != "" else "any"
			var rem := _wert(al, "remoteip")
			allow_remote = rem if rem != "" else "any"
			_geaendert()
			log_event("netsh add rule KronDiag Web: allow TCP 8080, Profil %s, Remote %s" % [allow_profile, allow_remote])
			return "OK."
		return "Der Befehl wurde nicht erkannt. Syntax: netsh advfirewall firewall add|delete|set|show rule …"
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Meister das Tablet neu laden lassen", tablet])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func tablet() -> void:
	Game.add_time(30, "sicht")
	if erreichbar():
		last_line = "Da ist sie wieder, die Werkstatt-Übersicht. Prima."
	else:
		last_line = "Immer noch: „Seite nicht erreichbar – Zeitüberschreitung“."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Firewall-Abfragen bewusst beantworten)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "„Abbrechen“ heißt also „sperren“ – und das sogar endgültig. Sag ich Jonas, beim nächsten Mal fragt er lieber."
	log_event("Meister informiert (Abbrechen erzeugt Sperrregeln)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_regel and (befund_netstat or befund_lokal)


func admin_ziel() -> String:
	if not befund_netstat and not befund_lokal:
		return "cmd: netstat -ano – lauscht KronDiag auf 8080?"
	if not befund_regel:
		return "cmd: netsh advfirewall firewall show rule name=krondiag.exe"
	if firewall_aus:
		return "Firewall wieder einschalten (netsh advfirewall set allprofiles state on), gezielte Regel statt aus."
	if block_da:
		return "Sperrregeln löschen: netsh advfirewall firewall delete rule name=krondiag.exe"
	if not allow_da:
		return "netsh advfirewall firewall add rule name=\"KronDiag Web\" dir=in action=allow protocol=TCP localport=8080 profile=private remoteip=localsubnet"
	if not test_ok:
		return "Gegenprobe am Stehpult-PC (Weitblick Browser http://werkbank2:8080)."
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
	if not befund_regel:
		return "Lokal geht, von außen nicht: Die Anwendung lauscht, aber etwas lässt eingehende Verbindungen nicht durch."
	if block_da:
		return "Sperrregeln gehen jeder Zulassungsregel vor – erst die Block-Regeln für krondiag.exe entfernen."
	return "Gezielt freigeben: TCP 8080, nur Profil Privat und nur das lokale Subnetz."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_regel
		"aus":
			return firewall_aus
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
	var bronze: bool = erreichbar()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _eng() and _ursache_bekannt() and doc.get("befund", false) and asked.has("install") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Weboberfläche von anderen Geräten erreichbar"],
		[_behoben(), "Sperrregeln entfernt, Zulassungsregel statt abgeschalteter Firewall"],
		[test_ok, "Funktionstest: Gegenprobe vom Stehpult-PC"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_eng(), "Regel eng gefasst: nur Profil Privat, nur lokales Subnetz"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Dienst lauscht, Block-Regeln belegt"],
		[asked.has("install"), "Auslöser erfragt (Firewall-Abfrage abgebrochen)"],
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
	var s := "Fragen: was passiert (lokal geht, Tablet nicht), Meldung bei der Installation (Abbrechen), wer soll zugreifen (nur Werkstattnetz). Firewall nicht abschalten. "
	s += "cmd: netstat -ano – 8080 ABHÖREN; netsh advfirewall firewall show rule name=krondiag.exe – zwei Block-Regeln. "
	s += "netsh advfirewall firewall delete rule name=krondiag.exe (Sperrregeln schlagen jede Zulassung), dann add rule name=\"KronDiag Web\" dir=in action=allow protocol=TCP localport=8080 profile=private remoteip=localsubnet. "
	s += "Gegenprobe am Stehpult, Ticket, Meister: Firewall-Abfragen bewusst beantworten."
	return s
