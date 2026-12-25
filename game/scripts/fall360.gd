class_name Fall360
extends FallAdmin
## Auftrag 3.60: „Dasselbe Update installiert sich jeden Tag neu“ – Am Werkstatt-PC zeigt Fenster Update jeden Morgen
## das Sicherheitsupdate 2026-12 wieder als „Ausstehend“, installiert es (Ereignis 19) und verlangt einen Neustart. Ursache:
## beschädigte Update-Datenbank in C:\Windows\SoftwareDistribution\DataStore, die den Erfolg nicht festhält. Methode:
## `powershell Get-WinEvent` (Ereignis 19 jeden Tag für dasselbe Update), `type C:\Windows\Logs\WindowsUpdate.log`
## (DataStore beschädigt), `net stop wuauserv`, `net stop bits`, `ren C:\Windows\SoftwareDistribution SoftwareDistribution.old`
## (läuft der Dienst noch: Datei in Verwendung), `net start wuauserv`, `net start bits`; nächsten Morgen abwarten
## (Gespräch). Notlösung: Update ausblenden (Bronze, Sicherheitslücke bleibt offen). Falle: Update-Dienst deaktivieren
## (−10). Fehlerbild: os-update-datenbank.
const FRAGEN_360 := [
	{"id": "was", "frage": "Was genau passiert jeden Tag?",
		"antwort": "Morgens kommt „Neustart erforderlich“ für das Sicherheitsupdate 2026-12. Nach dem Neustart ist es installiert – und am nächsten Tag wieder da.",
		"notiz": "Dasselbe Update täglich erneut, jeweils mit Neustart."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit dem Stromausfall letzte Woche. Der PC war gerade beim Updaten.",
		"notiz": "Seit Stromausfall während eines Updates."},
	{"id": "andere", "frage": "Haben die anderen PCs das auch?",
		"antwort": "Nein, nur dieser hier.",
		"notiz": "Nur dieser PC betroffen."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Am schnellsten wäre es, Fenster neu zu installieren.",
		"antwort": "Einen ganzen Tag ohne meinen PC? Bloß nicht.",
		"notiz": "Falle: Neuinstallation unverhältnismäßig."},
]

const ZEILEN_360 := [
	{"id": "fa", "text": "Auftrag: Sicherheitsupdate 2026-12 installiert sich täglich neu"},
	{"id": "befund", "text": "Befund: Ereignis 19 täglich, Update-Datenbank (DataStore) beschädigt"},
	{"id": "neu", "text": "Fenster OS neu installiert"},
	{"id": "inst", "text": "Dienste wuauserv und BITS gestoppt, SoftwareDistribution umbenannt, Dienste gestartet"},
	{"id": "test1", "text": "Test: am nächsten Morgen kein erneutes Update, Verlauf zeigt eine Installation"},
	{"id": "kunde", "text": "Meister informiert: Ordner SoftwareDistribution.old nach einer Woche löschen"},
]

var wu_laeuft := true
var bits_laeuft := true
var umbenannt := false
var dienst_aus := false
var ausgeblendet := false
var befund_ereignis := false
var befund_log := false
var test_ok := false


func _init() -> void:
	last_line = "Mein PC will jeden Morgen dasselbe Update installieren und neu starten. Das nervt! Kannst du das abstellen?"


func auftrag_id() -> String:
	return "3.60"


func titel() -> String:
	return "Auftrag 3.60: „Dasselbe Update installiert sich jeden Tag neu“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_360


func ticket_zeilen() -> Array:
	return ZEILEN_360


func ticket_nr() -> String:
	return "#20261225-360"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder ärgert sich über tägliche Neustarts.", "farbe": Color(0.25, 0.35, 0.3)}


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


const UPDATE_360 := "Sicherheitsupdate 2026-12 für Fenster OS 11.4"


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	if p == "net" and args.size() >= 2 and str(args[0]).to_lower() in ["stop", "start"]:
		var dienst := str(args[1]).to_lower()
		if not dienst in ["wuauserv", "bits"]:
			return null
		Game.add_time(8, "sicht")
		var name := "Fenster Update" if dienst == "wuauserv" else "Intelligenter Hintergrundübertragungsdienst"
		if str(args[0]).to_lower() == "stop":
			if dienst == "wuauserv":
				if not wu_laeuft:
					return "Der Dienst „%s“ wurde nicht gestartet.\n\nSie erhalten weitere Hilfe, wenn Sie NET HELPMSG 3521 eingeben." % name
				wu_laeuft = false
			else:
				if not bits_laeuft:
					return "Der Dienst „%s“ wurde nicht gestartet.\n\nSie erhalten weitere Hilfe, wenn Sie NET HELPMSG 3521 eingeben." % name
				bits_laeuft = false
			log_event("net stop %s" % dienst)
			return "%s wird beendet.\n%s wurde erfolgreich beendet." % [name, name]
		if dienst == "wuauserv" and dienst_aus:
			return "Systemfehler 1058 aufgetreten.\n\nDer angegebene Dienst kann nicht gestartet werden. Er ist deaktiviert, oder es ist ihm kein aktiviertes Gerät zugeordnet."
		if dienst == "wuauserv":
			if wu_laeuft:
				return "Der angeforderte Dienst wurde bereits gestartet."
			wu_laeuft = true
		else:
			if bits_laeuft:
				return "Der angeforderte Dienst wurde bereits gestartet."
			bits_laeuft = true
		test_ok = false
		log_event("net start %s" % dienst)
		return "%s wird gestartet.\n%s wurde erfolgreich gestartet." % [name, name]
	if p == "sc" and "wuauserv" in al and "config" in al and "disabled" in al:
		Game.add_time(5, "sicht")
		if not dienst_aus:
			dienst_aus = true
			malus.append([-10, "Update-Dienst deaktiviert – der PC bekommt keine Sicherheitsupdates mehr."])
			log_event("sc config wuauserv start= disabled (Falle)")
		return "[SC] ChangeServiceConfig ERFOLG"
	if p == "sc" and "wuauserv" in al and "config" in al and ("demand" in al or "auto" in al):
		Game.add_time(5, "sicht")
		dienst_aus = false
		return "[SC] ChangeServiceConfig ERFOLG"
	if p in ["ren", "rename", "move"] and "softwaredistribution" in al:
		Game.add_time(10, "sicht")
		if umbenannt and not "softwaredistribution.old" in al.split(" ")[0]:
			return "Das System kann die angegebene Datei nicht finden."
		if wu_laeuft or bits_laeuft:
			log_event("ren SoftwareDistribution: in Verwendung")
			return "Der Prozess kann nicht auf die Datei zugreifen, da sie von einem anderen Prozess verwendet wird."
		if not ".old" in al and not ".bak" in al:
			return "Die Syntax für den Dateinamen, Verzeichnisnamen oder die Datenträgerbezeichnung ist falsch."
		umbenannt = true
		test_ok = false
		log_event("SoftwareDistribution umbenannt")
		return ""
	if p == "type" and "windowsupdate.log" in al:
		Game.add_time(15, "sicht")
		befund_log = true
		log_event("WindowsUpdate.log gelesen")
		var t := "C:\\Windows\\Logs\\WindowsUpdate.log (Auszug)\n\n"
		if umbenannt:
			return t + "08:02:11 Agent    * Neue Datenbank angelegt: C:\\Windows\\SoftwareDistribution\\DataStore\\DataStore.edb\n08:02:40 Agent    * Update %s: bereits installiert (erkannt)" % UPDATE_360
		return t + "07:58:03 DataStore Fehler beim Öffnen der Datenbank: JET_errDatabaseCorrupted (-1206)\n07:58:03 DataStore Installationsstatus kann nicht gespeichert werden\n07:58:04 Agent    * Update %s: nicht installiert (Status unbekannt)\n07:58:04 Agent    * 1 Update zum Installieren gefunden" % UPDATE_360
	if p != "powershell" or args.is_empty():
		return null
	var cmdlet := str(args[0]).to_lower()
	if cmdlet == "get-winevent" or cmdlet == "get-eventlog":
		Game.add_time(10, "sicht")
		befund_ereignis = true
		log_event("Get-WinEvent: Ereignis 19 täglich")
		var t := "\nTimeCreated          Id LevelDisplayName Message\n-----------          -- ---------------- -------\n"
		if test_ok:
			t += "26.12.2026 08:02:41  44 Informationen    Fenster Update hat den Download eines Updates gestartet. (keine neuen Updates)\n"
		for tag in ["24.12.2026", "23.12.2026", "22.12.2026", "21.12.2026"]:
			t += "%s 07:59:12  19 Informationen    Installation erfolgreich: %s\n" % [tag, UPDATE_360]
		return t
	if cmdlet == "get-hotfix":
		Game.add_time(8, "sicht")
		return "\nSource       Description      HotFixID   InstalledOn\n------       -----------      --------   -----------\nWERKSTATT-PC Security Update  FU-2026-12 14.12.2026"
	if cmdlet == "get-service" and ("wuauserv" in al or "bits" in al):
		Game.add_time(5, "sicht")
		return "\nStatus   Name      DisplayName\n------   ----      -----------\n%s wuauserv  Fenster Update\n%s BITS      Intelligenter Hintergrundübertragungsdienst" % [("Running" if wu_laeuft else "Stopped").rpad(8), ("Running" if bits_laeuft else "Stopped").rpad(8)]
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Nächsten Morgen abwarten und Fenster Update ansehen", morgen_test])
	if not ausgeblendet:
		opts.append(["Update mit „Updates anzeigen/ausblenden“ ausblenden", _ausblenden])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func morgen_test() -> void:
	Game.add_time(120, "sicht")
	if not wu_laeuft or dienst_aus:
		last_line = "Fenster Update: „Der Dienst läuft nicht.“ Keine Updates – auch keine neuen Sicherheitsupdates."
	elif umbenannt and bits_laeuft:
		last_line = "Fenster Update: „Sie sind auf dem neuesten Stand.“ Kein Neustart. Der Verlauf zeigt das Update einmal als installiert."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Nächster Morgen: kein erneutes Update")
	elif umbenannt:
		last_line = "Fenster Update: „Updates werden heruntergeladen … 0 %“ – und es bewegt sich nichts."
	elif ausgeblendet:
		last_line = "Kein Neustart heute. Unter „Ausgeblendete Updates“ steht aber das Sicherheitsupdate – ob es wirklich drauf ist, weiß keiner."
	else:
		last_line = "Fenster Update: „%s – Neustart erforderlich“. Schon wieder!" % UPDATE_360
	talk_customer()


func _ausblenden() -> void:
	Game.add_time(60, "sicht")
	ausgeblendet = true
	log_event("Update ausgeblendet (Notlösung)")
	last_line = "Das Sicherheitsupdate ist ausgeblendet."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Update-Datenbank neu angelegt)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Die Datenbank war beim Stromausfall kaputtgegangen? Gut, den alten Ordner löschen wir nächste Woche."
	log_event("Meister informiert (SoftwareDistribution)")
	talk_customer()


func _behoben() -> bool:
	return umbenannt and wu_laeuft and bits_laeuft and not dienst_aus and not ausgeblendet


func _ursache_bekannt() -> bool:
	return befund_ereignis and befund_log


func admin_ziel() -> String:
	if not befund_ereignis:
		return "cmd: powershell Get-WinEvent (Fenster Update, Ereignis 19)"
	if not befund_log:
		return "cmd: type C:\\Windows\\Logs\\WindowsUpdate.log"
	if not umbenannt and (wu_laeuft or bits_laeuft):
		return "cmd: net stop wuauserv, net stop bits"
	if not umbenannt:
		return "cmd: ren C:\\Windows\\SoftwareDistribution SoftwareDistribution.old"
	if not (wu_laeuft and bits_laeuft):
		return "cmd: net start wuauserv, net start bits"
	if not test_ok:
		return "Gespräch: nächsten Morgen abwarten"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_log:
		return "Das Update wird installiert, aber Fenster vergisst es wieder. Wo merkt sich Fenster Update, was installiert ist? Ins Protokoll schauen."
	return "Die Update-Datenbank ist beschädigt. Dienste wuauserv und bits stoppen, SoftwareDistribution umbenennen, Dienste starten."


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
	var bronze: bool = _behoben() or ausgeblendet
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("seit") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Keine täglichen Neustarts mehr"],
		[_behoben(), "Update-Datenbank neu angelegt, Dienste laufen"],
		[test_ok, "Funktionstest: nächster Morgen ohne Update"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Ereignisse und Protokoll belegt"],
		[asked.has("seit"), "Auslöser (Stromausfall) erfragt"],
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
	var s := "Fragen: was (täglich dasselbe Update), seit (Stromausfall beim Update), andere (nur dieser PC). Keine Neuinstallation. "
	s += "cmd: powershell Get-WinEvent (Ereignis 19 täglich), type C:\\Windows\\Logs\\WindowsUpdate.log (DataStore beschädigt), "
	s += "net stop wuauserv, net stop bits, ren C:\\Windows\\SoftwareDistribution SoftwareDistribution.old, net start wuauserv, net start bits. "
	s += "Nicht ausblenden, Dienst nicht deaktivieren. Nächsten Morgen prüfen, Ticket, Meister informieren."
	return s
