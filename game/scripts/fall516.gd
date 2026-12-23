class_name Fall516
extends FallAdmin
## Auftrag 5.16: „Archiv-NAS vom neuen PC aus nicht erreichbar“ – Der Werkstatt-PC auf Werkbank 2 ist neu; der alte PC
## kam an das Archiv-NAS (\\nas-archiv\archiv), der neue nicht. Ursache: Das NAS spricht ab Werk nur SMB1, Fenster OS
## hat den SMB1-Client entfernt. Methode: `net use A: \\nas-archiv\archiv` (Meldung „veraltetes SMB1-Protokoll“),
## `powershell Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol` (Disabled), Weboberfläche des NAS am
## Stehpult (`werkstatt_pc_optionen()`): Protokolle auf SMB2/SMB3 umstellen, verbinden, `Get-SmbConnection` (Dialect
## 3.0.2). Fallen: SMB1-Client aktivieren (`Enable-WindowsOptionalFeature`, Abzug), am NAS SMB1 zusätzlich anlassen
## (kein Gold-Kriterium). Fehlerbild: netz-smb1. Koordinaten: Werkstatt-PC auf Werkbank 2.

const FRAGEN_516 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Am neuen PC komme ich nicht ans Archiv-NAS. Da liegen die alten Reparaturberichte. Am alten PC ging das immer.",
		"notiz": "Neuer Werkstatt-PC erreicht \\\\nas-archiv\\archiv nicht, alter PC schon."},
	{"id": "alter", "frage": "Wie alt ist das NAS?",
		"antwort": "Bestimmt zehn Jahre. Seit der Einrichtung hat da keiner was dran gemacht.",
		"notiz": "NAS rund zehn Jahre alt, Werkseinstellungen."},
	{"id": "ping", "frage": "Antwortet das NAS denn im Netz?",
		"antwort": "Die Weboberfläche geht vom Stehpult aus, das habe ich probiert.",
		"notiz": "NAS erreichbar, Weboberfläche über den PC am Stehpult."},
	# Fangfrage
	{"id": "smb1", "falle": true, "frage": "Dann schalte ich am neuen PC einfach das alte Protokoll wieder ein.",
		"antwort": "Ist das nicht genau das Ding, über das damals die Erpressungstrojaner reinkamen? Das klingt nicht gut.",
		"notiz": "Falle: SMB1-Client aktivieren öffnet eine bekannte Angriffsfläche."},
]

const ZEILEN_516 := [
	{"id": "fa", "text": "Auftrag: Archiv-NAS vom neuen Werkstatt-PC aus nicht erreichbar"},
	{"id": "befund", "text": "Befund: NAS nur mit SMB1, SMB1-Client am PC deaktiviert (Get-WindowsOptionalFeature)"},
	{"id": "smb1", "text": "SMB1-Client am Werkstatt-PC aktiviert"},
	{"id": "inst", "text": "NAS auf SMB2/SMB3 umgestellt, SMB1 am NAS aus"},
	{"id": "test1", "text": "Test: net use A: verbunden, Get-SmbConnection Dialect 3.0.2"},
	{"id": "kunde", "text": "Meister informiert: NAS spricht jetzt SMB3, SMB1 bleibt aus"},
]

var nas_smb := "SMB1"          ## "SMB1", "SMB1-3" oder "SMB2-3"
var smb1_client := false
var verbunden := false
var befund_meldung := false
var befund_feature := false
var test_ok := false


func _init() -> void:
	last_line = "Moin! Der neue PC ist super – nur ans Archiv-NAS komme ich nicht mehr ran. Am alten ging das."


func auftrag_id() -> String:
	return "5.16"


func titel() -> String:
	return "Auftrag 5.16: „Archiv-NAS vom neuen PC aus nicht erreichbar“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_516


func ticket_zeilen() -> Array:
	return ZEILEN_516


func ticket_nr() -> String:
	return "#20261223-516"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder braucht die alten Reparaturberichte.", "farbe": Color(0.25, 0.35, 0.3)}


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



func _dialekt() -> String:
	if nas_smb != "SMB1":
		return "3.0.2"
	return "1.5" if smb1_client else ""


func _verbinden() -> String:
	Game.add_time(10, "netz")
	if _dialekt() == "":
		verbunden = false
		if not befund_meldung:
			befund_meldung = true
			log_event("net use A: – SMB1 erforderlich")
		return "Sie können keine Verbindung mit der Dateifreigabe herstellen, da sie nicht sicher ist.\nDiese Freigabe erfordert das veraltete SMB1-Protokoll, das unsicher ist und Ihr\nSystem Angriffen aussetzen könnte.\nIhr System erfordert SMB2 oder höher."
	verbunden = true
	log_event("net use A: verbunden (Dialekt %s)" % _dialekt())
	return "Der Befehl wurde erfolgreich ausgeführt."


## net use, Get-/Enable-/Disable-WindowsOptionalFeature und Get-SmbConnection über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "net" and al.begins_with("use"):
		var rest := al.substr(3).strip_edges()
		if rest == "":
			Game.add_time(4)
			if not verbunden:
				return "Neue Verbindungen werden gespeichert.\n\nEs sind keine Einträge in der Liste."
			return "Neue Verbindungen werden gespeichert.\n\nStatus       Lokal     Remote                    Netzwerk\n-------------------------------------------------------------------------------\nOK           A:        \\\\nas-archiv\\archiv        Fenster-Netzwerk\nDer Befehl wurde erfolgreich ausgeführt."
		if "nas-archiv" in rest:
			if "/delete" in rest:
				verbunden = false
				return "A: wurde gelöscht."
			return _verbinden()
		return null
	if p != "powershell":
		return null
	if al.begins_with("get-windowsoptionalfeature") and "smb1protocol" in al:
		Game.add_time(8)
		if not smb1_client and not befund_feature:
			befund_feature = true
			log_event("SMB1Protocol: Disabled")
		return "\nFeatureName      : SMB1Protocol\nDisplayName      : Unterstützung für SMB 1.0/CIFS-Dateifreigabe\nDescription      : Unterstützung für das SMB 1.0/CIFS-Dateifreigabeprotokoll und das Computerbrowserprotokoll.\nRestartRequired  : Possible\nState            : %s" % ("Enabled" if smb1_client else "Disabled")
	if al.begins_with("enable-windowsoptionalfeature") and "smb1protocol" in al:
		Game.add_time(60)
		if not smb1_client:
			smb1_client = true
			malus.append([-15, "SMB1-Client aktiviert: veraltetes Protokoll mit bekannten Lücken (WannaCry)."])
			log_event("Enable-WindowsOptionalFeature SMB1Protocol (Falle)")
		return "\nPath          :\nOnline        : True\nRestartNeeded : False"
	if al.begins_with("disable-windowsoptionalfeature") and "smb1protocol" in al:
		Game.add_time(30)
		if smb1_client:
			smb1_client = false
			if nas_smb == "SMB1":
				verbunden = false
			log_event("Disable-WindowsOptionalFeature SMB1Protocol")
		return "\nPath          :\nOnline        : True\nRestartNeeded : False"
	if al.begins_with("get-smbconnection"):
		Game.add_time(4)
		if not verbunden:
			return ""
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Get-SmbConnection: Dialekt %s" % _dialekt())
		return "\nServerName  ShareName  UserName             Credential           Dialect  NumOpens\n----------  ---------  --------             ----------           -------  --------\nnas-archiv  archiv     WERKSTATT\\systemhaus WERKSTATT\\systemhaus %-8s 1" % _dialekt()
	return null


func werkstatt_pc_optionen() -> Array:
	return [["Weboberfläche Archiv-NAS (http://nas-archiv)", nas_seite]]


func nas_seite() -> void:
	Game.add_time(20, "netz")
	var namen := {"SMB1": "nur SMB1 (Werkseinstellung)", "SMB1-3": "SMB1, SMB2 und SMB3", "SMB2-3": "SMB2 und SMB3 (SMB1 aus)"}
	var t := "Archiv-NAS · Systemsteuerung > Dateidienste > SMB\n\nFirmware 4.2.7 · Modell AN-2014\nFreigabe: archiv (1,2 TB belegt)\n\nSMB-Protokolle: %s" % namen[nas_smb]
	var opts: Array = []
	for k in ["SMB2-3", "SMB1-3", "SMB1"]:
		if k != nas_smb:
			opts.append(["Protokolle: " + namen[k] + " – Übernehmen", func(): _nas_setzen(k)])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Archiv-NAS · Weboberfläche", t, opts, "", "Werkstatt-PC")


func _nas_setzen(k: String) -> void:
	Game.add_time(30, "netz")
	nas_smb = k
	verbunden = false
	test_ok = false
	log_event("NAS: SMB-Protokolle %s" % k)
	nas_seite()


func _behoben() -> bool:
	return nas_smb == "SMB2-3" and not smb1_client


func _ursache_bekannt() -> bool:
	return befund_meldung and befund_feature


func informieren_text() -> String:
	return "Meister informieren (NAS spricht jetzt SMB3)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also lag es am alten NAS, nicht am neuen PC. Gut, dass da jetzt nichts Unsicheres mehr läuft."
	log_event("Meister informiert (SMB2/SMB3)")
	talk_customer()


func admin_ziel() -> String:
	if not befund_meldung:
		return "cmd: net use A: \\\\nas-archiv\\archiv – was meldet Fenster?"
	if not befund_feature:
		return "powershell Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol"
	if not _behoben():
		return "Stehpult: Weboberfläche des Archiv-NAS – SMB-Protokolle umstellen."
	if not verbunden:
		return "cmd: net use A: \\\\nas-archiv\\archiv"
	if not test_ok:
		return "Prüfen: powershell Get-SmbConnection"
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
	if not _behoben():
		return "Nicht den PC unsicherer machen, sondern das NAS moderner: Die meisten älteren NAS können SMB2/SMB3, nur ab Werk steht SMB1."
	return "Verbinden und mit Get-SmbConnection den Dialekt prüfen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"smb1":
			return smb1_client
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
	var bronze: bool = _dialekt() != ""
	var silver: bool = nas_smb != "SMB1" and not smb1_client and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _behoben() and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Archiv-NAS wieder erreichbar"],
		[nas_smb != "SMB1" and not smb1_client, "Verbindung über SMB2/SMB3, SMB1-Client bleibt aus"],
		[test_ok, "Funktionstest: verbunden, Dialekt 3.0.2"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_behoben() and _ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Ursache belegt, SMB1 auch am NAS aus"],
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
	var s := "Fragen: was geht nicht, wie alt ist das NAS, ist es erreichbar. SMB1 am PC nicht einschalten. "
	s += "cmd: net use A: \\\\nas-archiv\\archiv – „erfordert das veraltete SMB1-Protokoll“. powershell Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol – Disabled. "
	s += "Stehpult: Weboberfläche des NAS, SMB-Protokolle „SMB2 und SMB3 (SMB1 aus)“. net use A: … verbunden, Get-SmbConnection – Dialect 3.0.2. Ticket, Meister informieren."
	return s
