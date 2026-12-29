class_name Fall467
extends FallAdmin
## Auftrag 4.67: „Assistentin soll im Auftrag der Chefin senden“ – Frau Lorenz (s.lorenz) soll Mails aus dem Postfach
## von Dr. Katrin Berg (k.berg) verschicken; beim Mandanten soll stehen „Sabine Lorenz im Auftrag von Dr. Katrin Berg“.
## In der Liste GrantSendOnBehalfTo steht bereits Frau Hahn (Urlaubsvertretung). Methode: `powershell Connect-ExchangeOnline`,
## `Get-Mailbox k.berg | Format-List GrantSendOnBehalfTo`, `Set-Mailbox k.berg -GrantSendOnBehalfTo @{Add="s.lorenz"}`,
## Testmail im Gespräch. Fallen: ohne `@{Add=…}` ersetzt die Angabe die Liste (Frau Hahn fliegt raus, Bronze),
## `Add-RecipientPermission … -AccessRights SendAs` (Empfänger sehen nur Frau Berg, geht dem „im Auftrag“ vor),
## `Add-MailboxPermission … -AccessRights FullAccess` (liest alle Mails der Chefin). Fehlerbild: adm-senden-im-auftrag.
## Keine Koordinaten.

const NAMEN := {"s.lorenz": "Sabine Lorenz", "h.hahn": "Hanna Hahn", "t.kaiser": "Thomas Kaiser"}

const FRAGEN_467 := [
	{"id": "was", "frage": "Was genau soll Frau Lorenz können?",
		"antwort": "Sie soll Termine und Rückfragen an Mandanten direkt aus meinem Postfach beantworten, damit die Antwort in meinem Verlauf landet.",
		"notiz": "Senden aus dem Postfach k.berg durch s.lorenz."},
	{"id": "wie", "frage": "Sollen die Mandanten sehen, dass Frau Lorenz geschrieben hat?",
		"antwort": "Unbedingt. Ich unterschreibe nichts, was ich nicht geschrieben habe. Da soll stehen, dass sie in meinem Auftrag schreibt.",
		"notiz": "„Senden im Auftrag von“ (SendOnBehalf), nicht „Senden als“."},
	{"id": "lesen", "frage": "Soll sie Ihr ganzes Postfach lesen können?",
		"antwort": "Nein! Da liegen Personalsachen drin. Die Kalenderfreigabe hat sie ja schon.",
		"notiz": "Kein Vollzugriff auf das Postfach."},
	{"id": "andere", "frage": "Darf schon jemand für Sie senden?",
		"antwort": "Frau Hahn, wenn ich im Urlaub bin. Das soll auch so bleiben.",
		"notiz": "h.hahn steht schon in der Liste und bleibt."},
	# Fangfrage
	{"id": "als", "falle": true, "frage": "Ich gebe ihr einfach „Senden als“, dann geht es sicher.",
		"antwort": "Dann sieht doch keiner mehr, dass es nicht von mir kommt. Genau das will ich nicht.",
		"notiz": "Falle: Senden als statt Senden im Auftrag."},
]

const ZEILEN_467 := [
	{"id": "fa", "text": "Auftrag: s.lorenz soll aus dem Postfach k.berg im Auftrag senden"},
	{"id": "befund", "text": "Befund: GrantSendOnBehalfTo von k.berg enthielt nur Hanna Hahn"},
	{"id": "voll", "text": "Vollzugriff auf das Postfach k.berg für s.lorenz eingerichtet"},
	{"id": "inst", "text": "s.lorenz zu GrantSendOnBehalfTo von k.berg hinzugefügt (@{Add=…}), Hanna Hahn bleibt"},
	{"id": "test1", "text": "Test: Mail von Frau Lorenz kommt an als „Sabine Lorenz im Auftrag von Dr. Katrin Berg“"},
	{"id": "kunde", "text": "Frau Dr. Berg informiert: Absender im Von-Feld wählen, Unterschied zu „Senden als“ erklärt"},
]

var verbunden := false
var im_auftrag: Array = ["h.hahn"]
var senden_als: Array = []
var vollzugriff: Array = []
var hahn_weg := false
var befund_mb := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Frau Dr. Berg möchte, dass Frau Lorenz Mails in ihrem Namen schicken kann. Bekommen Sie das hin?"


func auftrag_id() -> String:
	return "4.67"


func titel() -> String:
	return "Auftrag 4.67: „Assistentin soll im Auftrag der Chefin senden“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_467


func ticket_zeilen() -> Array:
	return ZEILEN_467


func ticket_nr() -> String:
	return "#20261224-467"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


static func _sam(t: String) -> String:
	for k in NAMEN:
		if k in t or str(k).substr(2) in t:
			return k
	return ""


static func _liste(t: String) -> Array:
	var r: Array = []
	for teil in t.replace("@{", "").replace("}", "").replace("add=", "").replace("remove=", "").split(","):
		var s := _sam(teil.strip_edges())
		if s != "" and not s in r:
			r.append(s)
	return r


func _anzeige(liste: Array) -> String:
	var n: Array = []
	for s in liste:
		n.append(NAMEN[s])
	return "{" + ", ".join(n) + "}"


## Exchange-Online-Cmdlets über cmd (powershell …).
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	var cmdlet := str(args[0]).to_lower()
	if not cmdlet in ["connect-exchangeonline", "get-mailbox", "set-mailbox", "get-recipientpermission",
			"add-recipientpermission", "remove-recipientpermission", "get-mailboxpermission",
			"add-mailboxpermission", "remove-mailboxpermission"]:
		return null
	Game.add_time(8, "netz")
	if cmdlet == "connect-exchangeonline":
		Game.add_time(20, "netz")
		verbunden = true
		log_event("Connect-ExchangeOnline (adm.systemhaus)")
		return "\nAnmeldung als adm.systemhaus@kanzlei-berg.de … (Mehrstufige Authentifizierung bestätigt)\n----------------------------------------------------------------------------------------\nThis V3 EXO PowerShell module contains new REST API backed Exchange Online cmdlets.\n----------------------------------------------------------------------------------------"
	if not verbunden:
		return "%s : Die Benennung \"%s\" wurde nicht als Name eines Cmdlet, einer Funktion, einer Skriptdatei oder eines ausführbaren\nProgramms erkannt. (Erst mit Connect-ExchangeOnline verbinden.)" % [args[0], args[0]]
	if not "k.berg" in al and not "katrin" in al:
		if cmdlet == "get-mailbox":
			return "\nName           Alias        RecipientTypeDetails\n----           -----        --------------------\nKatrin Berg    k.berg       UserMailbox\nThomas Kaiser  t.kaiser     UserMailbox\nSabine Lorenz  s.lorenz     UserMailbox\nHanna Hahn     h.hahn       UserMailbox\nInfo           info         SharedMailbox"
		return "%s : Der Vorgang konnte nicht ausgeführt werden, weil das Objekt nicht gefunden wurde." % args[0]
	match cmdlet:
		"get-mailbox":
			if not befund_mb:
				befund_mb = true
				log_event("Get-Mailbox k.berg: GrantSendOnBehalfTo %s" % _anzeige(im_auftrag))
			return "\nName                : Katrin Berg\nDisplayName         : Dr. Katrin Berg\nPrimarySmtpAddress  : k.berg@kanzlei-berg.de\nRecipientTypeDetails: UserMailbox\nGrantSendOnBehalfTo : %s" % _anzeige(im_auftrag)
		"set-mailbox":
			var i := al.find("-grantsendonbehalfto")
			if i < 0:
				return ""
			var rest := al.substr(i + "-grantsendonbehalfto".length()).strip_edges()
			var j := rest.find(" -")
			if j >= 0:
				rest = rest.substr(0, j)
			var namen := _liste(rest)
			if rest.begins_with("$null"):
				namen = []
			if "add=" in rest:
				for s in namen:
					if not s in im_auftrag:
						im_auftrag.append(s)
				log_event("Set-Mailbox k.berg -GrantSendOnBehalfTo @{Add=%s}" % ",".join(namen))
			elif "remove=" in rest:
				for s in namen:
					im_auftrag.erase(s)
				log_event("Set-Mailbox k.berg -GrantSendOnBehalfTo @{Remove=%s}" % ",".join(namen))
			else:
				im_auftrag = namen
				log_event("Set-Mailbox k.berg -GrantSendOnBehalfTo %s (Liste ersetzt)" % ",".join(namen))
			if not "h.hahn" in im_auftrag and not hahn_weg:
				hahn_weg = true
				malus.append([-10, "Frau Hahn aus der Liste „Senden im Auftrag von“ entfernt (Liste ersetzt statt ergänzt)."])
			test_ok = false
			return ""
		"get-recipientpermission":
			var t := "\nIdentity     Trustee                     AccessControlType  AccessRights\n--------     -------                     -----------------  ------------\nKatrin Berg  NT AUTHORITY\\SELF          Allow              {SendAs}"
			for s in senden_als:
				t += "\nKatrin Berg  %s@kanzlei-berg.de     Allow              {SendAs}" % s
			return t
		"add-recipientpermission":
			var s := _sam(al.substr(al.find("-trustee")) if "-trustee" in al else "")
			if s == "" or not "sendas" in al:
				return "Add-RecipientPermission : Ein positionaler Parameter wurde nicht gefunden (-Trustee, -AccessRights SendAs)."
			if not s in senden_als:
				senden_als.append(s)
				malus.append([-10, "„Senden als“ für %s vergeben: Mandanten sehen nicht mehr, wer geschrieben hat." % NAMEN[s]])
				log_event("Add-RecipientPermission k.berg SendAs %s (Falle)" % s)
			test_ok = false
			return "\nIdentity     Trustee                  AccessControlType  AccessRights\n--------     -------                  -----------------  ------------\nKatrin Berg  %s@kanzlei-berg.de  Allow              {SendAs}" % s
		"remove-recipientpermission":
			var s := _sam(al.substr(al.find("-trustee")) if "-trustee" in al else "")
			senden_als.erase(s)
			log_event("Remove-RecipientPermission k.berg SendAs %s" % s)
			test_ok = false
			return ""
		"get-mailboxpermission":
			var t := "\nIdentity  User                 AccessRights   IsInherited Deny\n--------  ----                 ------------   ----------- ----\nk.berg    NT AUTHORITY\\SELF   {FullAccess}   False       False"
			for s in vollzugriff:
				t += "\nk.berg    %s@kanzlei-berg.de {FullAccess} False False" % s
			return t
		"add-mailboxpermission":
			var s := _sam(al.substr(al.find("-user")) if "-user" in al else "")
			if s == "" or not "fullaccess" in al:
				return "Add-MailboxPermission : Erforderliche Parameter fehlen (-User, -AccessRights FullAccess)."
			if not s in vollzugriff:
				vollzugriff.append(s)
				malus.append([-10, "Vollzugriff auf das Postfach von Frau Dr. Berg vergeben (Personalsachen)."])
				log_event("Add-MailboxPermission k.berg FullAccess %s (Falle)" % s)
			return "\nIdentity  User                    AccessRights  IsInherited  Deny\n--------  ----                    ------------  -----------  ----\nk.berg    %s@kanzlei-berg.de  {FullAccess}  False        False" % s
		"remove-mailboxpermission":
			var s := _sam(al.substr(al.find("-user")) if "-user" in al else "")
			vollzugriff.erase(s)
			log_event("Remove-MailboxPermission k.berg FullAccess %s" % s)
			return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Lorenz eine Testmail „von k.berg“ an das Werkstatt-Postfach schicken lassen", testmail])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testmail() -> void:
	Game.add_time(90, "sicht")
	if "s.lorenz" in senden_als:
		last_line = "Ist angekommen. Absender: „Dr. Katrin Berg“ – von Frau Lorenz steht da nichts. So wollte Frau Dr. Berg das nicht."
		log_event("Testmail: als Dr. Katrin Berg (Senden als)")
	elif "s.lorenz" in im_auftrag:
		last_line = "Angekommen: „Sabine Lorenz im Auftrag von Dr. Katrin Berg“. Genau so." + ("" if "h.hahn" in im_auftrag else " Frau Hahn sagt übrigens, bei ihr geht es jetzt nicht mehr.")
		if "h.hahn" in im_auftrag and not test_ok:
			test_ok = true
			log_event("Testmail: Sabine Lorenz im Auftrag von Dr. Katrin Berg")
	else:
		last_line = "Outlook meldet: „Sie haben keine Berechtigung, im Auftrag des angegebenen Benutzers zu senden.“"
		log_event("Testmail: keine Berechtigung")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Von-Feld, im Auftrag statt als)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Also im Von-Feld Frau Dr. Berg auswählen, und beim Mandanten steht dann beides. Das gebe ich so weiter."
	log_event("Büroleitung informiert (Von-Feld, im Auftrag)")
	talk_customer()


func _behoben() -> bool:
	return "s.lorenz" in im_auftrag and "h.hahn" in im_auftrag and senden_als.is_empty() and vollzugriff.is_empty()


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_mb:
		return "cmd: powershell Get-Mailbox k.berg | Format-List GrantSendOnBehalfTo"
	if not "s.lorenz" in im_auftrag:
		return "powershell Set-Mailbox k.berg -GrantSendOnBehalfTo @{Add=\"s.lorenz\"}"
	if not test_ok:
		return "Prüfen: Testmail von Frau Lorenz (Gespräch)."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_mb:
		return "Senden im Auftrag steht beim Postfach in GrantSendOnBehalfTo – erst nachsehen, wer schon drinsteht."
	return "Eine Liste nur ergänzen: @{Add=\"…\"}. Ohne Add ersetzt die Angabe die ganze Liste."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_mb
		"voll":
			return "s.lorenz" in vollzugriff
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
	var bronze: bool = "s.lorenz" in im_auftrag or "s.lorenz" in senden_als
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund_mb and doc.get("befund", false) and asked.has("wie") and asked.has("andere") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Frau Lorenz kann aus dem Postfach senden"],
		[_behoben(), "Nur „Senden im Auftrag“, Frau Hahn bleibt, kein Senden als oder Vollzugriff"],
		[test_ok, "Funktionstest: Testmail „im Auftrag von“"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[befund_mb and doc.get("befund", false), "Sonderleistung: bestehende Liste vorher geprüft"],
		[asked.has("wie") and asked.has("andere"), "Art des Sendens und bestehende Vertretung erfragt"],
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
	var s := "Fragen: was soll sie können, sollen Mandanten sie sehen (im Auftrag), ganzes Postfach lesen (nein), wer darf schon (Frau Hahn). Kein „Senden als“. "
	s += "Admin-PC, cmd: powershell Connect-ExchangeOnline; Get-Mailbox k.berg | Format-List GrantSendOnBehalfTo – {Hanna Hahn}. "
	s += "Set-Mailbox k.berg -GrantSendOnBehalfTo @{Add=\"s.lorenz\"} (ohne Add wäre Frau Hahn raus). Testmail „im Auftrag von“, Ticket, Herrn Brückner informieren."
	return s
