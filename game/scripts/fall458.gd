class_name Fall458
extends FallAdmin
## Auftrag 4.58: „Info-Postfach taucht in Outlook nicht auf“ – Frau Hahn (Empfang, neu) soll das freigegebene Postfach
## info@ mitbetreuen. Der Kollege hat ihr per Skript Vollzugriff gegeben, aber mit `-AutoMapping $false` (aus einer
## alten Vorlage für Admins). Das Recht stimmt, Outlook bindet das Postfach nur nicht automatisch ein. Methode:
## `powershell Connect-ExchangeOnline`, `Get-MailboxPermission info` (FullAccess für h.hahn vorhanden), nachfragen,
## Recht entfernen und neu mit AutoMapping vergeben (`Remove-MailboxPermission info -User h.hahn -AccessRights
## FullAccess -Confirm:$false`, `Add-MailboxPermission info -User h.hahn -AccessRights FullAccess -AutoMapping $true`),
## Outlook neu starten lassen (Test im Gespräch). Postfach von Hand als zweites Konto hinzufügen = Bronze. Fallen: Recht
## für die Gruppe „Alle Mitarbeiter“, Kennwort von info@ weitergeben (Fangfrage). Fehlerbild: adm-automapping.

const FRAGEN_458 := [
	{"id": "was", "frage": "Was genau fehlt Frau Hahn?",
		"antwort": "Sie soll ab heute info@ mit beantworten. Bei Frau Lorenz steht das Postfach links in Outlook, bei Frau Hahn nicht.",
		"notiz": "info@ erscheint bei h.hahn nicht automatisch in Outlook."},
	{"id": "recht", "frage": "Wurde ihr das Recht schon gegeben?",
		"antwort": "Ja, Ihr Kollege hat gestern „Vollzugriff“ eingetragen, mit seinem Skript. Er meinte, das geht dann von selbst.",
		"notiz": "Vollzugriff per Skript vergeben – Parameter prüfen."},
	{"id": "neustart", "frage": "Hat Frau Hahn Outlook seitdem neu gestartet?",
		"antwort": "Mehrmals, und heute früh auch den PC. Nichts.",
		"notiz": "Neustart erfolgt – kein reines Wartethema."},
	# Fangfrage
	{"id": "kennwort", "falle": true, "frage": "Geben Sie ihr doch einfach das Kennwort von info@.",
		"antwort": "Ein freigegebenes Postfach hat doch gar kein eigenes Kennwort, dachte ich? Und weitergeben sollen wir Kennwörter sowieso nicht.",
		"notiz": "Falle: Zugriff über Rechte, nicht über geteilte Kennwörter."},
]

const ZEILEN_458 := [
	{"id": "fa", "text": "Auftrag: freigegebenes Postfach info@ erscheint bei h.hahn nicht in Outlook"},
	{"id": "befund", "text": "Befund: FullAccess für h.hahn vorhanden, aber mit AutoMapping $false vergeben"},
	{"id": "gruppe", "text": "Vollzugriff auf info@ für die Gruppe Alle Mitarbeiter vergeben"},
	{"id": "inst", "text": "Vollzugriff entfernt und mit AutoMapping $true neu vergeben"},
	{"id": "test1", "text": "Test: info@ erscheint nach Outlook-Neustart bei Frau Hahn"},
	{"id": "kunde", "text": "Herr Brückner informiert: Skript-Vorlage ohne -AutoMapping $false, Änderung wirkt nach bis zu einer Stunde"},
]

var verbunden := false
var recht := true
var automap := false
var gruppe_recht := false
var manuell := false
var befund_perm := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Frau Hahn sieht das Info-Postfach nicht in Outlook, obwohl sie es bekommen hat. Können Sie mal schauen?"


func auftrag_id() -> String:
	return "4.58"


func titel() -> String:
	return "Auftrag 4.58: „Info-Postfach taucht in Outlook nicht auf“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_458


func ticket_zeilen() -> Array:
	return ZEILEN_458


func ticket_nr() -> String:
	return "#20261224-458"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func _perm() -> String:
	var t := "\nIdentity  User                              AccessRights   IsInherited Deny\n--------  ----                              ------------   ----------- ----\ninfo      NT AUTHORITY\\SELF                 {ReadPermission} False      False\ninfo      s.lorenz@kanzlei-berg.de          {FullAccess}   False       False\n"
	if recht:
		t += "info      h.hahn@kanzlei-berg.de            {FullAccess}   False       False\n"
	if gruppe_recht:
		t += "info      Alle Mitarbeiter                  {FullAccess}   False       False\n"
	return t


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower()
	var cmdlet := str(args[0]).to_lower()
	if not cmdlet in ["connect-exchangeonline", "get-mailboxpermission", "add-mailboxpermission", "remove-mailboxpermission", "get-mailbox"]:
		return null
	Game.add_time(8, "netz")
	if cmdlet == "connect-exchangeonline":
		Game.add_time(20, "netz")
		verbunden = true
		log_event("Connect-ExchangeOnline (adm.systemhaus)")
		return "\nAnmeldung als adm.systemhaus@kanzlei-berg.de … (Mehrstufige Authentifizierung bestätigt)\n----------------------------------------------------------------------------------------\nThis V3 EXO PowerShell module contains new REST API backed Exchange Online cmdlets.\n----------------------------------------------------------------------------------------"
	if not verbunden:
		return "%s : Die Benennung \"%s\" wurde nicht als Name eines Cmdlet, einer Funktion, einer Skriptdatei oder eines ausführbaren\nProgramms erkannt. (Erst mit Connect-ExchangeOnline verbinden.)" % [args[0], args[0]]
	if not "info" in al:
		return null
	if cmdlet == "get-mailbox":
		return "\nName  Alias  RecipientTypeDetails  PrimarySmtpAddress\n----  -----  --------------------  ------------------\nInfo  info   SharedMailbox         info@kanzlei-berg.de"
	if cmdlet == "get-mailboxpermission":
		if recht and not befund_perm:
			befund_perm = true
			log_event("Get-MailboxPermission info: FullAccess für h.hahn vorhanden")
		return _perm()
	if cmdlet == "remove-mailboxpermission":
		if "h.hahn" in al:
			if not recht:
				return "WARNUNG: Die entsprechende Berechtigung wurde nicht gefunden."
			recht = false
			automap = false
			test_ok = false
			log_event("Remove-MailboxPermission info h.hahn FullAccess")
			return ""
		if "alle mitarbeiter" in al:
			gruppe_recht = false
			return ""
		return "WARNUNG: Die entsprechende Berechtigung wurde nicht gefunden."
	if cmdlet == "add-mailboxpermission":
		if not "fullaccess" in al:
			return "Add-MailboxPermission : Fehlender Parameter -AccessRights (z. B. FullAccess)."
		if "alle mitarbeiter" in al:
			if not gruppe_recht:
				gruppe_recht = true
				malus.append([-10, "Vollzugriff auf info@ für alle Mitarbeiter vergeben."])
				log_event("Add-MailboxPermission info Alle Mitarbeiter (Falle)")
			return _perm()
		if "h.hahn" in al:
			if recht:
				return "WARNUNG: Ein entsprechender Berechtigungseintrag ist bereits vorhanden (AutoMapping wird dabei nicht geändert). Erst Remove-MailboxPermission."
			recht = true
			automap = not "-automapping $false" in al
			test_ok = false
			log_event("Add-MailboxPermission info h.hahn FullAccess, AutoMapping %s" % ("$true" if automap else "$false"))
			return _perm()
		return "Add-MailboxPermission : Der Benutzer wurde nicht gefunden."
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Hahn Outlook neu starten lassen", outlook])
	if not manuell:
		opts.append(["info@ bei Frau Hahn von Hand als weiteres Postfach einbinden", manuell_einbinden])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func outlook() -> void:
	Game.add_time(90, "sicht")
	if recht and automap:
		last_line = "Da ist es! Links unter ihrem Postfach steht jetzt „Info“."
		if not test_ok:
			test_ok = true
			log_event("Outlook-Neustart: info@ automatisch eingebunden")
	elif recht and manuell:
		last_line = "Das Postfach ist da – aber nur, weil Sie es von Hand eingetragen haben. Bei Frau Lorenz kam das von selbst."
	elif not recht:
		last_line = "Jetzt steht da sogar „Sie haben keine Berechtigung“."
	else:
		last_line = "Wieder nichts. Nur ihr eigenes Postfach."
	talk_customer()


func manuell_einbinden() -> void:
	Game.add_time(120, "sicht")
	if recht:
		manuell = true
		log_event("info@ von Hand in Outlook eingebunden (Workaround)")
		last_line = "So, über Kontoeinstellungen > Weitere Postfächer eingetragen. Jetzt sieht sie es."
	else:
		last_line = "Outlook meldet: „Der Ordnersatz kann nicht geöffnet werden.“"
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (AutoMapping, Skript-Vorlage)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Also ein Schalter im Skript. Den nehmen wir raus, dann klappt das bei der nächsten Kollegin von selbst."
	log_event("Büroleitung informiert (AutoMapping)")
	talk_customer()


func _behoben() -> bool:
	return recht and automap and not gruppe_recht


func _ursache_bekannt() -> bool:
	return befund_perm and asked.has("recht")


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_perm:
		return "cmd: powershell Get-MailboxPermission info"
	if not _behoben():
		return "Recht neu vergeben: Remove-MailboxPermission info -User h.hahn -AccessRights FullAccess, dann Add-MailboxPermission … -AutoMapping $true"
	if not test_ok:
		return "Prüfen: Frau Hahn Outlook neu starten lassen (Gespräch)."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_perm:
		return "Recht da, Postfach fehlt in Outlook: Automatisches Einbinden ist ein eigener Schalter beim Vergeben."
	return "AutoMapping lässt sich nicht nachträglich umschalten: Recht entfernen und neu vergeben."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"gruppe":
			return gruppe_recht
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
	var bronze: bool = recht and (automap or manuell)
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Frau Hahn sieht info@ in Outlook"],
		[_behoben(), "Vollzugriff mit AutoMapping, keine Gruppenfreigabe"],
		[test_ok, "Funktionstest: Outlook-Neustart bindet info@ ein"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Berechtigung und Herkunft (Skript) belegt"],
		[informed, "Büroleitung informiert"],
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
	var s := "Fragen: was fehlt, wurde das Recht vergeben (per Skript), Outlook neu gestartet. Kein Kennwort weitergeben. "
	s += "Admin-PC, cmd: powershell Connect-ExchangeOnline; Get-MailboxPermission info – FullAccess für h.hahn vorhanden. "
	s += "Remove-MailboxPermission info -User h.hahn -AccessRights FullAccess -Confirm:$false; Add-MailboxPermission info -User h.hahn -AccessRights FullAccess -AutoMapping $true. "
	s += "Outlook neu starten lassen, Ticket, Herrn Brückner informieren (Skript-Vorlage)."
	return s
