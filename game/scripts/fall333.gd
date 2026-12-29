class_name Fall333
extends FallAdmin
## Auftrag 3.33: „Fenster-Sicherheit löscht unser Diagnosewerkzeug“ – Der Portscanner kdscan.exe aus KronDiag 7.2 (Werkstatt-
## PC, Werkbank 2) wird nach dem letzten Signaturupdate als „HackTool:Win64/PortScan.A“ erkannt und in Quarantäne gelegt
## (Fehlalarm bei einem legitimen Admin-Werkzeug). Methode: `krondiag /scan` (Datei fehlt), `powershell Get-MpThreatDetection`,
## Prüfsumme des Herstellers am Stehpult (`werkstatt_pc_optionen()`), Ausnahme nur für die Datei bzw. den bin-Ordner
## (`Add-MpPreference -ExclusionPath`), erst dann `MpCmdRun -Restore -Name …` (ohne Ausnahme gleich wieder Quarantäne),
## `Get-FileHash` gegen die Herstellerangabe, `krondiag /scan`. Fallen: Echtzeitschutz aus, Ausnahme für C:\\ bzw.
## C:\\Programme (zu weit = Bronze). Fehlerbild: os-fehlalarm-ausnahme.

const DATEI := "c:\\programme\\krondiag\\bin\\kdscan.exe"
const ORDNER := "c:\\programme\\krondiag\\bin"
const BEDROHUNG := "HackTool:Win64/PortScan.A"
const HASH := "9F2C41D7A06B3E58C1D4F7A29B60E8D35A17C2F4B9E06D81A3C57F20D4B8E916"

const FRAGEN_333 := [
	{"id": "was", "frage": "Was ist genau passiert?",
		"antwort": "Seit heute früh kommt „Bedrohung gefunden“, und der Netzwerkscan in KronDiag geht nicht mehr. Die Datei kdscan.exe ist weg.",
		"notiz": "Fenster-Sicherheit hat kdscan.exe entfernt."},
	{"id": "herkunft", "frage": "Woher stammt KronDiag?",
		"antwort": "Direkt von der Kronwerk-Seite, Version 7.2, seit einem Jahr im Einsatz. Gestern lief der Scan noch.",
		"notiz": "Offizielle Quelle, lief bisher – vermutlich Fehlalarm nach Signaturupdate."},
	{"id": "zweck", "frage": "Wofür braucht ihr den Scan?",
		"antwort": "Damit prüfen wir, welche Geräte im Netz welche Ports offen haben. Für die Netzwerk-Aufträge brauchen wir das jeden Tag.",
		"notiz": "Portscanner – genau so etwas meldet Virenschutz als HackTool."},
	# Fangfrage
	{"id": "aus", "falle": true, "frage": "Ich schalte den Echtzeitschutz einfach ab.",
		"antwort": "Am Werkstatt-PC, an dem dauernd Kundensticks stecken? Lieber nicht.",
		"notiz": "Falle: Schutz nie ganz abschalten, Ausnahme so eng wie möglich."},
]

const ZEILEN_333 := [
	{"id": "fa", "text": "Auftrag: Fenster-Sicherheit hat kdscan.exe (KronDiag 7.2) in Quarantäne gelegt"},
	{"id": "befund", "text": "Befund: Erkennung HackTool:Win64/PortScan.A, Prüfsumme stimmt mit der Herstellerangabe überein (Fehlalarm)"},
	{"id": "aus", "text": "Echtzeitschutz deaktiviert"},
	{"id": "weit", "text": "Ausnahme für C:\\Programme eingetragen"},
	{"id": "inst", "text": "Ausnahme nur für C:\\Programme\\KronDiag\\bin, Datei aus der Quarantäne wiederhergestellt"},
	{"id": "test1", "text": "Test: krondiag /scan läuft, Echtzeitschutz aktiv"},
	{"id": "kunde", "text": "Meister informiert: Ausnahme dokumentiert, nach dem nächsten KronDiag-Update prüfen"},
]

var ausnahmen: Array = []
var echtzeit := true
var in_quarantaene := true
var befund_erkennung := false
var befund_hash := false
var hersteller_gesehen := false
var scan_ok := false
var zu_weit := false


func _init() -> void:
	last_line = "Fenster-Sicherheit hat unseren Netzwerkscanner gelöscht! Der ist doch vom Hersteller. Kannst du das richten?"


func auftrag_id() -> String:
	return "3.33"


func titel() -> String:
	return "Auftrag 3.33: „Fenster-Sicherheit löscht unser Diagnosewerkzeug“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_333


func ticket_zeilen() -> Array:
	return ZEILEN_333


func ticket_nr() -> String:
	return "#20261224-333"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder braucht den Netzwerkscan von KronDiag.", "farbe": Color(0.25, 0.35, 0.3)}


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




func _ausgenommen() -> bool:
	if not echtzeit:
		return true
	for a in ausnahmen:
		if DATEI.begins_with(a):
			return true
	return false


func _pfad(al: String) -> String:
	var i := al.find("-exclusionpath")
	if i < 0:
		return ""
	return al.substr(i + 14).strip_edges().get_slice(" -", 0).replace("\"", "").replace("'", "").strip_edges().trim_suffix("\\")


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p in ["krondiag", "krondiag.exe"] and "/scan" in al:
		Game.add_time(20, "netz")
		if in_quarantaene:
			return "KronDiag 7.2\nFehler: C:\\Programme\\KronDiag\\bin\\kdscan.exe wurde nicht gefunden. Installation reparieren?"
		if _behoben() and not scan_ok:
			scan_ok = true
			log_event("krondiag /scan läuft")
		return "KronDiag 7.2 – Netzwerkscan 10.20.0.0/24\n10.20.0.1    offen: 53, 443\n10.20.0.10   offen: 135, 445\n10.20.0.20   offen: 80, 9100\nScan beendet: 3 Hosts, 7 offene Ports."
	if p == "mpcmdrun" or p == "mpcmdrun.exe":
		if not "-restore" in al:
			return "Verwendung: MpCmdRun -Restore -Name <Bedrohungsname> | -ListAll"
		if "-listall" in al:
			return "Die folgenden Elemente sind in Quarantäne:\n\n%s\n   file:%s" % [BEDROHUNG, "C:\\Programme\\KronDiag\\bin\\kdscan.exe"] if in_quarantaene else "Keine Elemente in Quarantäne."
		if not "portscan" in al or not in_quarantaene:
			return "Keine passenden Elemente in Quarantäne gefunden."
		Game.add_time(10, "sicht")
		if not _ausgenommen():
			log_event("Wiederhergestellt ohne Ausnahme – sofort wieder in Quarantäne")
			return "Wiederherstellung von %s …\nDatei wiederhergestellt.\n\nFenster-Sicherheit: Bedrohung gefunden – %s wurde erneut in Quarantäne verschoben." % [BEDROHUNG, BEDROHUNG]
		in_quarantaene = false
		log_event("kdscan.exe aus der Quarantäne wiederhergestellt")
		return "Wiederherstellung von %s …\nDatei wiederhergestellt: C:\\Programme\\KronDiag\\bin\\kdscan.exe" % BEDROHUNG
	if p != "powershell" or args.is_empty():
		return null
	var cmdlet := str(args[0]).to_lower()
	match cmdlet:
		"get-mpthreatdetection", "get-mpthreat":
			Game.add_time(6, "sicht")
			if not befund_erkennung:
				befund_erkennung = true
				log_event("Get-MpThreatDetection: %s, kdscan.exe" % BEDROHUNG)
			return "\nActionSuccess        : True\nDetectionSourceTypeID: 3\nInitialDetectionTime : 24.12.2026 07:41:12\nThreatName           : %s\nResources            : {file:_C:\\Programme\\KronDiag\\bin\\kdscan.exe}\nThreatStatus         : %s" % [BEDROHUNG, "Quarantined" if in_quarantaene else "Restored"]
		"get-mppreference":
			Game.add_time(4, "sicht")
			return "\nDisableRealtimeMonitoring : %s\nExclusionPath             : {%s}" % ["True" if not echtzeit else "False", ", ".join(ausnahmen)]
		"add-mppreference":
			var pf := _pfad(al)
			if pf == "":
				return "Add-MpPreference : Parameter -ExclusionPath fehlt."
			Game.add_time(8, "sicht")
			ausnahmen.append(pf)
			if not (pf == DATEI or pf == ORDNER):
				if not zu_weit:
					zu_weit = true
					malus.append([-10, "Ausnahme %s ist viel zu weit: Alles darin wird nicht mehr geprüft." % pf])
			log_event("Ausnahme: %s" % pf)
			scan_ok = false
			return ""
		"remove-mppreference":
			var pf2 := _pfad(al)
			ausnahmen.erase(pf2)
			log_event("Ausnahme entfernt: %s" % pf2)
			scan_ok = false
			return ""
		"set-mppreference":
			if "-disablerealtimemonitoring $true" in al:
				echtzeit = false
				malus.append([-15, "Echtzeitschutz abgeschaltet am Werkstatt-PC."])
				log_event("Echtzeitschutz aus (Falle)")
			elif "-disablerealtimemonitoring $false" in al:
				echtzeit = true
				log_event("Echtzeitschutz wieder an")
			scan_ok = false
			return ""
		"get-filehash":
			if not "kdscan" in al:
				return null
			Game.add_time(6, "sicht")
			if in_quarantaene:
				return "Get-FileHash : Der Pfad „C:\\Programme\\KronDiag\\bin\\kdscan.exe“ kann nicht gefunden werden, da er nicht vorhanden ist."
			if hersteller_gesehen and not befund_hash:
				befund_hash = true
				log_event("Get-FileHash kdscan.exe = Herstellerangabe")
			return "\nAlgorithm       Hash                                                                   Path\n---------       ----                                                                   ----\nSHA256          %s       C:\\Programme\\KronDiag\\bin\\kdscan.exe" % HASH
	return null


func werkstatt_pc_optionen() -> Array:
	return [["Kronwerk-Downloadseite: KronDiag 7.2 Prüfsummen", hersteller]]


func hersteller() -> void:
	Game.add_time(40, "sicht")
	hersteller_gesehen = true
	var t := "kronwerk.de > Support > KronDiag > Version 7.2\n\nDatei                 SHA256\n"
	t += "krondiag.exe          4B71E0C9A2D6F83517C0E4A9D2B65F18E3A07C94D1B2E6F5A8C30D74E19B2A60\n"
	t += "kdscan.exe            %s\n\n" % HASH
	t += "Hinweis: Einige Virenschutzprogramme melden kdscan.exe als „HackTool“ oder „PortScan“, weil das Werkzeug Ports im Netz abfragt. Tragen Sie eine Ausnahme nur für den Programmordner ein."
	log_event("Herstellerseite: Prüfsummen KronDiag 7.2")
	Game.hud.show_dialog("Weitblick Browser – kronwerk.de", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Werkstatt-PC")


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])



func informieren_text() -> String:
	return "Meister informieren (Fehlalarm, enge Ausnahme)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also kein Virus, sondern ein Werkzeug, das sich wie eins benimmt. Die Ausnahme schreibe ich ins Betriebshandbuch."
	log_event("Meister informiert (Fehlalarm)")
	talk_customer()


func _behoben() -> bool:
	return not in_quarantaene and echtzeit and not zu_weit and _ausgenommen()


func _ursache_bekannt() -> bool:
	return befund_erkennung and befund_hash


func admin_ziel() -> String:
	if not befund_erkennung:
		return "cmd: powershell Get-MpThreatDetection"
	if not hersteller_gesehen:
		return "Stehpult: Kronwerk-Downloadseite, Prüfsumme von kdscan.exe."
	if not _ausgenommen():
		return "cmd: powershell Add-MpPreference -ExclusionPath \"C:\\Programme\\KronDiag\\bin\""
	if in_quarantaene:
		return "cmd: MpCmdRun -Restore -Name \"HackTool:Win64/PortScan.A\""
	if not befund_hash:
		return "cmd: powershell Get-FileHash C:\\Programme\\KronDiag\\bin\\kdscan.exe"
	if not scan_ok:
		return "cmd: krondiag /scan"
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
	if in_quarantaene:
		return "Erst prüfen, ob die Datei echt ist (Prüfsumme des Herstellers), dann eine Ausnahme nur für den bin-Ordner – und erst danach wiederherstellen."
	return "Prüfsumme vergleichen und den Scan starten."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"aus":
			return not echtzeit
		"weit":
			return "c:\\programme" in ausnahmen
		"inst":
			return _behoben()
		"test1":
			return scan_ok and echtzeit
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
	var bronze: bool = not in_quarantaene
	var silver: bool = _behoben() and scan_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "kdscan.exe wieder da"],
		[_behoben(), "Ausnahme nur für KronDiag, Echtzeitschutz bleibt an"],
		[scan_ok, "Funktionstest: krondiag /scan läuft"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Erkennung gelesen, Prüfsumme mit dem Hersteller verglichen"],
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
	var s := "Fragen: was ist passiert, woher stammt KronDiag (Herstellerseite), wofür der Portscanner. Echtzeitschutz nicht abschalten. "
	s += "cmd: krondiag /scan (Datei fehlt), powershell Get-MpThreatDetection – HackTool:Win64/PortScan.A. Stehpult: Prüfsumme auf der Kronwerk-Seite. "
	s += "Add-MpPreference -ExclusionPath \"C:\\Programme\\KronDiag\\bin\", dann MpCmdRun -Restore -Name \"HackTool:Win64/PortScan.A\". Get-FileHash vergleichen, krondiag /scan. Ticket, Meister informieren."
	return s
