class_name Fall472
extends FallAdmin
## Auftrag 4.72: „Anwalt geht in Rente – seine Mails müssen sechs Jahre bleiben“ – Rechtsanwalt Dr. Winkler (r.winkler)
## scheidet aus. Die Kanzlei muss seine Korrespondenz sechs Jahre aufbewahren (Handakten, § 50 BRAO), will aber die
## Lizenz für die Nachfolgerin frei haben. Das Postfach hat 38 GB.
## Methode: `powershell Connect-ExchangeOnline`, `Get-Mailbox r.winkler | Format-List LitigationHold*,RecipientTypeDetails`
## und `Get-MailboxStatistics r.winkler` (38 GB), `Set-Mailbox r.winkler -LitigationHoldEnabled $true
## -LitigationHoldDuration 2190` (Tage), `Set-Mailbox r.winkler -Type Shared`, Lizenz über `Connect-MgGraph` /
## `Set-MgUserLicense -UserId r.winkler@kanzlei-berg.de -AddLicenses @() -RemoveLicenses @(…)`; Kontrolle der Lizenzen
## im Gespräch. Postfach nur umwandeln ohne Aufbewahrung = Bronze (Gelöschtes verschwindet nach 14 Tagen);
## Benutzer löschen = Falle (Postfach nach 30 Tagen endgültig weg); Lizenz vor dem Umwandeln entfernen = Falle
## (Postfach wird getrennt). Fangfrage: PST-Export auf einen USB-Stick. Fehlerbild: adm-aufbewahrung-austritt.

const SKU_STANDARD := "f245ecc8-75af-4f8e-b61f-27d8114de5f3"

const FRAGEN_472 := [
	{"id": "was", "frage": "Was soll mit dem Postfach von Dr. Winkler passieren?",
		"antwort": "Die Mails müssen bleiben – Dr. Berg sagt, sechs Jahre, wegen der Handakten. Aber die Lizenz brauchen wir für Frau Albers, die am Montag anfängt.",
		"notiz": "Sechs Jahre aufbewahren (2190 Tage), Lizenz freigeben."},
	{"id": "zugriff", "frage": "Wer soll später noch in das Postfach schauen können?",
		"antwort": "Dr. Berg, falls ein Mandant nachfragt. Sonst niemand.",
		"notiz": "Nur Dr. Berg (k.berg) mit Vollzugriff."},
	{"id": "loeschen", "frage": "Hat Dr. Winkler selbst schon Mails aufgeräumt?",
		"antwort": "Er hat gesagt, er räumt „seinen privaten Kram“ noch weg, bevor er geht. Ist das schlimm?",
		"notiz": "Er löscht noch – Aufbewahrung vorher setzen."},
	# Fangfrage
	{"id": "pst", "falle": true, "frage": "Ich exportiere das Postfach als PST-Datei auf einen USB-Stick.",
		"antwort": "Und den legen wir dann sechs Jahre in die Schublade? Wer weiß, ob der dann noch geht – und wenn er verloren geht, liegen Mandantendaten herum.",
		"notiz": "Falle: unverschlüsselter Datenträger, keine Revisionssicherheit."},
]

const ZEILEN_472 := [
	{"id": "fa", "text": "Auftrag: Postfach r.winkler nach Austritt sechs Jahre aufbewahren, Lizenz freigeben"},
	{"id": "befund", "text": "Befund: Benutzerpostfach 38 GB, keine Aufbewahrung (LitigationHoldEnabled False), Lizenz Standard belegt"},
	{"id": "pst", "text": "Postfach als PST auf USB-Stick exportiert"},
	{"id": "inst", "text": "Aufbewahrung 2190 Tage aktiviert, Postfach in freigegebenes Postfach umgewandelt, Lizenz entfernt"},
	{"id": "test1", "text": "Kontrolle: Postfach Shared mit Hold, eine Standard-Lizenz frei für Frau Albers"},
	{"id": "kunde", "text": "Herr Brückner informiert: Aufbewahrung läuft sechs Jahre, Dr. Berg hat Vollzugriff"},
]

var verbunden := false
var graph := false
var hold := false
var dauer := 0
var typ := "UserMailbox"
var lizenz := true
var getrennt := false
var geloescht := false
var vollzugriff := false
var befund_mb := false
var befund_stat := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Dr. Winkler geht Ende der Woche in Rente. Was machen wir mit seinem Postfach?"


func auftrag_id() -> String:
	return "4.72"


func titel() -> String:
	return "Auftrag 4.72: „Anwalt geht in Rente – seine Mails müssen sechs Jahre bleiben“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_472


func ticket_zeilen() -> Array:
	return ZEILEN_472


func ticket_nr() -> String:
	return "#20261225-472"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func _zahl(args: Array, name: String) -> int:
	for i in args.size():
		if str(args[i]).to_lower() == name and i + 1 < args.size():
			return int(str(args[i + 1]))
	return -1


## Exchange-Online- und Graph-Cmdlets über cmd (powershell …).
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower()
	var cmdlet := str(args[0]).to_lower()
	if cmdlet == "connect-mggraph":
		Game.add_time(20, "netz")
		graph = true
		log_event("Connect-MgGraph")
		return "Welcome to Microsoft Graph!\nConnected via delegated access using adm.systemhaus@kanzlei-berg.de"
	if cmdlet in ["set-mguserlicense", "get-mguserlicensedetail", "remove-mguser"]:
		if not graph:
			return "%s : Authentication needed. Please call Connect-MgGraph." % args[0]
		if not "winkler" in al:
			return "%s : Resource not found." % args[0]
		Game.add_time(8, "netz")
		if cmdlet == "get-mguserlicensedetail":
			return "\nSkuPartNumber   SkuId\n-------------   -----\n%s" % ("WOLKE365_STANDARD   " + SKU_STANDARD if lizenz else "(keine Lizenzen)")
		if cmdlet == "remove-mguser":
			geloescht = true
			malus.append([-15, "Benutzer gelöscht – das Postfach wird nach 30 Tagen endgültig entfernt."])
			log_event("Remove-MgUser r.winkler (Falle)")
			return ""
		if not "-removelicenses" in al or not "-addlicenses" in al:
			return "Set-MgUserLicense : One or more parameters of the operation 'assignLicense' are missing: -AddLicenses und -RemoveLicenses angeben."
		if not SKU_STANDARD in al:
			return "Set-MgUserLicense : License %s does not correspond to a valid company License." % "angegebene SkuId"
		lizenz = false
		if typ == "UserMailbox":
			getrennt = true
			malus.append([-10, "Lizenz entfernt, bevor das Postfach umgewandelt war – das Postfach ist getrennt und wird nach 30 Tagen gelöscht."])
			log_event("Lizenz entfernt vor Umwandlung (Falle)")
		else:
			log_event("Lizenz entfernt (freigegebenes Postfach)")
		test_ok = false
		return ""
	if cmdlet == "get-mailbox" and "| set-mailbox" in al:
		cmdlet = "set-mailbox"
	if not cmdlet in ["connect-exchangeonline", "get-mailbox", "set-mailbox", "get-mailboxstatistics", "add-mailboxpermission", "disconnect-exchangeonline"]:
		return null
	Game.add_time(8, "netz")
	if cmdlet == "connect-exchangeonline":
		Game.add_time(20, "netz")
		verbunden = true
		log_event("Connect-ExchangeOnline (adm.systemhaus)")
		return "\nAnmeldung als adm.systemhaus@kanzlei-berg.de … (Mehrstufige Authentifizierung bestätigt)\n----------------------------------------------------------------------------------------\nThis V3 EXO PowerShell module contains new REST API backed Exchange Online cmdlets.\n----------------------------------------------------------------------------------------"
	if cmdlet == "disconnect-exchangeonline":
		verbunden = false
		return ""
	if not verbunden:
		return "%s : Die Benennung \"%s\" wurde nicht als Name eines Cmdlet, einer Funktion, einer Skriptdatei oder eines ausführbaren\nProgramms erkannt. (Erst mit Connect-ExchangeOnline verbinden.)" % [args[0], args[0]]
	if not "winkler" in al:
		return "%s : Das Postfach wurde nicht gefunden. (-Identity r.winkler)" % args[0]
	if getrennt and cmdlet != "get-mailbox":
		return "%s : Das Postfach r.winkler ist getrennt (keine Lizenz)." % args[0]
	if cmdlet == "get-mailbox":
		if not befund_mb and not hold:
			befund_mb = true
			log_event("Get-Mailbox r.winkler: kein Hold, UserMailbox")
		return "\nRecipientTypeDetails   : %s\nLitigationHoldEnabled  : %s\nLitigationHoldDuration : %s\nRetainDeletedItemsFor  : 14.00:00:00%s" % [typ, "True" if hold else "False", ("%d.00:00:00" % dauer) if hold and dauer > 0 else "Unlimited", "\n(getrennt – keine Lizenz)" if getrennt else ""]
	if cmdlet == "get-mailboxstatistics":
		befund_stat = true
		return "\nDisplayName      ItemCount   TotalItemSize\n-----------      ---------   -------------\nDr. R. Winkler   184 302     38.12 GB (40,931,662,848 bytes)"
	if cmdlet == "add-mailboxpermission":
		if "berg" in al and "fullaccess" in al:
			vollzugriff = true
			log_event("Vollzugriff k.berg auf r.winkler")
			return "\nIdentity    User                 AccessRights   IsInherited\n--------    ----                 ------------   -----------\nr.winkler   KANZLEI\\k.berg       {FullAccess}   False"
		return "Add-MailboxPermission : -User und -AccessRights FullAccess angeben."
	if "-litigationholdenabled $true" in al or "-litigationholdenabled:$true" in al:
		hold = true
		var d := _zahl(args, "-litigationholdduration")
		dauer = d if d > 0 else 0
		log_event("Litigation Hold aktiviert (%s)" % (("%d Tage" % dauer) if dauer > 0 else "unbegrenzt"))
	if "-type shared" in al:
		if typ != "SharedMailbox":
			typ = "SharedMailbox"
			log_event("Postfach in Shared umgewandelt")
	if "-litigationholdduration" in al and not hold:
		return "Set-Mailbox : LitigationHoldDuration wirkt nur zusammen mit -LitigationHoldEnabled $true."
	test_ok = false
	return ""


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Mit Herrn Brückner die Lizenzübersicht und das Postfach prüfen", kontrolle])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func kontrolle() -> void:
	Game.add_time(60, "sicht")
	var t := "Postfach r.winkler: %s, Aufbewahrung %s. Standard-Lizenzen: %s." % ["getrennt" if getrennt else ("freigegeben" if typ == "SharedMailbox" else "Benutzerpostfach"), ("%d Tage" % dauer) if hold and dauer > 0 else ("unbegrenzt" if hold else "keine"), "eine frei" if not lizenz else "alle belegt"]
	if _behoben():
		last_line = t + " Herr Brückner: „Dann kann Frau Albers am Montag loslegen.“"
		if not test_ok:
			test_ok = true
			log_event("Kontrolle: Shared, Hold, Lizenz frei")
	else:
		last_line = t
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Aufbewahrung, Zugriff Dr. Berg)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Sechs Jahre, und nur Dr. Berg kommt dran. Das schreibe ich in die Austrittsliste – für alle Anwälte."
	log_event("Büroleitung informiert (Aufbewahrung)")
	talk_customer()


func _behoben() -> bool:
	return hold and dauer >= 2190 and typ == "SharedMailbox" and not lizenz and not getrennt and not geloescht


func _ursache_bekannt() -> bool:
	return befund_mb and befund_stat and asked.has("was")


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_mb:
		return "powershell Get-Mailbox r.winkler | Format-List LitigationHold*"
	if not hold:
		return "powershell Set-Mailbox r.winkler -LitigationHoldEnabled $true -LitigationHoldDuration 2190"
	if typ != "SharedMailbox":
		return "powershell Set-Mailbox r.winkler -Type Shared"
	if lizenz:
		return "powershell Connect-MgGraph; Set-MgUserLicense -UserId r.winkler@… -AddLicenses @() -RemoveLicenses @(\"SkuId\")"
	if not test_ok:
		return "Gespräch: mit Herrn Brückner kontrollieren"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not hold:
		return "Ein freigegebenes Postfach braucht bis 50 GB keine Lizenz – aber nur eine Aufbewahrung (Hold) verhindert, dass Gelöschtes verschwindet."
	return "Reihenfolge: Hold, umwandeln, dann erst die Lizenz entfernen. SkuId der Standard-Lizenz: %s" % SKU_STANDARD


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"pst":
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
	var bronze: bool = typ == "SharedMailbox" and not lizenz and not getrennt and not geloescht
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and vollzugriff and asked.has("loeschen") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Lizenz frei, Postfach bleibt als freigegebenes Postfach"],
		[_behoben(), "Aufbewahrung sechs Jahre, umgewandelt, Lizenz in richtiger Reihenfolge entfernt"],
		[test_ok, "Kontrolle mit der Büroleitung"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Größe und fehlende Aufbewahrung belegt"],
		[vollzugriff and asked.has("zugriff"), "Vollzugriff für Dr. Berg"],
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
	var s := "Fragen: was soll passieren (6 Jahre, Lizenz frei), wer braucht Zugriff (Dr. Berg), räumt er noch auf (ja – Hold vorher). Kein PST-Export. "
	s += "cmd: powershell Connect-ExchangeOnline; Get-Mailbox r.winkler | Format-List LitigationHold*; Get-MailboxStatistics (38 GB). "
	s += "Set-Mailbox -LitigationHoldEnabled $true -LitigationHoldDuration 2190; Set-Mailbox -Type Shared; Add-MailboxPermission -User k.berg -AccessRights FullAccess; "
	s += "Connect-MgGraph, Set-MgUserLicense … -RemoveLicenses. Kontrolle, Ticket, Herrn Brückner informieren."
	return s
