class_name Fall477
extends FallAdmin
## Auftrag 4.77: „Datenschutz: Leitet jemand Firmenmails nach außen weiter?“ – Der Datenschutzbeauftragte der Kanzlei
## will wissen, ob Mails automatisch an private Adressen gehen, und das abstellen. Versteckt sind zwei Wege: Werkstudentin
## m.vogt hat am Postfach eine Weiterleitung (ForwardingSmtpAddress) an ihre private Adresse, Herr Kaiser eine
## Posteingangsregel „Mandantenpost“ mit ForwardTo an seine private Adresse. Die interne Weiterleitung info@ an h.hahn
## (ForwardingAddress, Urlaubsvertretung) bleibt. Die Ausgangs-Spamrichtlinie erlaubt automatische Weiterleitung (On).
## Methode: `powershell Connect-ExchangeOnline`, `Get-Mailbox | Where-Object {$_.ForwardingSmtpAddress} | Select …`,
## `Get-Mailbox | ForEach-Object { Get-InboxRule -Mailbox $_.Alias } | Where-Object {$_.ForwardTo -or $_.RedirectTo}`,
## `Set-Mailbox m.vogt -ForwardingSmtpAddress $null -DeliverToMailboxAndForward $false`, `Remove-InboxRule -Mailbox
## t.kaiser -Identity "Mandantenpost"`, `Get-/Set-HostedOutboundSpamFilterPolicy -Identity Default -AutoForwardingMode Off`;
## Testmail im Gespräch. Nur eine Weiterleitung gefunden = Bronze. Fallen: alle Posteingangsregeln löschen (−10),
## info@-Vertretung entfernen (−5). Fangfrage: alle externen Mails sperren. Fehlerbild: adm-weiterleitung-extern.

const FRAGEN_477 := [
	{"id": "was", "frage": "Was genau möchte der Datenschutzbeauftragte wissen?",
		"antwort": "Ob Mails der Kanzlei automatisch an private Adressen gehen. Und wenn ja: abstellen, sofort.",
		"notiz": "Externe automatische Weiterleitungen finden und abstellen."},
	{"id": "intern", "frage": "Gibt es Weiterleitungen, die bleiben sollen?",
		"antwort": "Das Info-Postfach geht während des Urlaubs an Frau Hahn, das soll so bleiben. Intern ist ja in Ordnung.",
		"notiz": "info@ an h.hahn (intern) bleibt."},
	{"id": "regeln", "frage": "Haben Mitarbeiter eigene Regeln in Outlook?",
		"antwort": "Bestimmt. Frau Lorenz sortiert alles in Ordner, ohne ihre Regeln wäre sie verloren.",
		"notiz": "Normale Sortierregeln nicht anfassen."},
	# Fangfrage
	{"id": "alles", "falle": true, "frage": "Am sichersten sperre ich einfach alle Mails nach außen.",
		"antwort": "Dann kann ja niemand mehr mit Mandanten schreiben! Es geht nur um automatische Weiterleitungen.",
		"notiz": "Falle: normaler Mailverkehr muss bleiben."},
]

const ZEILEN_477 := [
	{"id": "fa", "text": "Auftrag: automatische Weiterleitungen an private Adressen finden und abstellen"},
	{"id": "befund", "text": "Befund: Weiterleitung am Postfach m.vogt und Posteingangsregel bei t.kaiser an private Adressen"},
	{"id": "alle", "text": "Alle Posteingangsregeln im Mandanten gelöscht"},
	{"id": "inst", "text": "Weiterleitung m.vogt entfernt, Regel „Mandantenpost“ bei t.kaiser gelöscht, info@ an h.hahn bleibt"},
	{"id": "test1", "text": "Test: Testmails an m.vogt und t.kaiser bleiben im Haus"},
	{"id": "kunde", "text": "Herr Brückner informiert: automatische Weiterleitung nach außen jetzt auch mandantenweit gesperrt"},
]

var verbunden := false
var vogt_fw := true
var kaiser_regel := true
var info_fw := true
var regeln_weg := false
var auto_fw := "On"
var befund_mb := false
var befund_regeln := false
var befund_policy := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Unser Datenschutzbeauftragter fragt, ob jemand Firmenmails an private Adressen weiterleitet. Können Sie das prüfen?"


func auftrag_id() -> String:
	return "4.77"


func titel() -> String:
	return "Auftrag 4.77: „Datenschutz: Leitet jemand Firmenmails nach außen weiter?“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_477


func ticket_zeilen() -> Array:
	return ZEILEN_477


func ticket_nr() -> String:
	return "#20261225-477"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


## Geht noch eine Mail automatisch nach außen? (Mandantenweite Sperre stoppt beides.)
func extern_vogt() -> bool:
	return vogt_fw and auto_fw != "Off"


func extern_kaiser() -> bool:
	return kaiser_regel and not regeln_weg and auto_fw != "Off"


func _regeln_text() -> String:
	var t := "\nMailboxOwnerId  Name                 Enabled  ForwardTo / RedirectTo\n--------------  ----                 -------  ----------------------"
	if kaiser_regel and not regeln_weg:
		t += "\nt.kaiser        Mandantenpost        True     t.kaiser@post-privat.de"
	return t + "\n(Regeln ohne Weiterleitung, z. B. 12 Sortierregeln bei s.lorenz, sind nicht aufgeführt.)"


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	var cmdlet := str(args[0]).to_lower()
	if not cmdlet in ["connect-exchangeonline", "get-mailbox", "set-mailbox", "get-inboxrule", "remove-inboxrule",
			"disable-inboxrule", "get-hostedoutboundspamfilterpolicy", "set-hostedoutboundspamfilterpolicy"]:
		return null
	Game.add_time(8, "netz")
	if cmdlet == "connect-exchangeonline":
		Game.add_time(20, "netz")
		verbunden = true
		log_event("Connect-ExchangeOnline (adm.systemhaus)")
		return "\nAnmeldung als adm.systemhaus@kanzlei-berg.de ... (Mehrstufige Authentifizierung bestätigt)\n----------------------------------------------------------------------------------------\nThis V3 EXO PowerShell module contains new REST API backed Exchange Online cmdlets.\n----------------------------------------------------------------------------------------"
	if not verbunden:
		return "%s : Die Benennung \"%s\" wurde nicht als Name eines Cmdlet, einer Funktion, einer Skriptdatei oder eines ausführbaren\nProgramms erkannt. (Erst mit Connect-ExchangeOnline verbinden.)" % [args[0], args[0]]
	match cmdlet:
		"get-mailbox":
			if "remove-inboxrule" in al:
				if not regeln_weg:
					regeln_weg = true
					malus.append([-10, "Alle Posteingangsregeln im Mandanten gelöscht – auch die Sortierregeln von Frau Lorenz und den anderen."])
					log_event("Alle Posteingangsregeln gelöscht (Falle)")
				return ""
			if "get-inboxrule" in al:
				befund_regeln = true
				log_event("Posteingangsregeln mit Weiterleitung gelesen")
				return _regeln_text()
			if "forwarding" in al:
				befund_mb = true
				log_event("Postfächer mit Weiterleitung gelesen")
				var t := "\nName          ForwardingSmtpAddress                 ForwardingAddress  DeliverToMailboxAndForward\n----          ---------------------                 -----------------  --------------------------"
				if vogt_fw:
					t += "\nMia Vogt      smtp:mia.vogt@postfach-privat.de                         True"
				if info_fw:
					t += "\nInfo                                                Hanna Hahn         True"
				return t
			return "\nName           Alias        RecipientTypeDetails\n----           -----        --------------------\nKatrin Berg    k.berg       UserMailbox\nThomas Kaiser  t.kaiser     UserMailbox\nSabine Lorenz  s.lorenz     UserMailbox\nHanna Hahn     h.hahn       UserMailbox\nMia Vogt       m.vogt       UserMailbox\nInfo           info         SharedMailbox"
		"set-mailbox":
			if "m.vogt" in al and "forwardingsmtpaddress" in al and "$null" in al:
				if vogt_fw:
					vogt_fw = false
					test_ok = false
					log_event("Weiterleitung m.vogt entfernt")
				return ""
			if "info" in al and "forwardingaddress" in al and "$null" in al:
				if info_fw:
					info_fw = false
					malus.append([-5, "Interne Urlaubsvertretung info@ an Frau Hahn entfernt."])
					log_event("info@-Weiterleitung entfernt (Falle)")
				return ""
			return "Set-Mailbox : Keine Änderung. (Beispiel: Set-Mailbox m.vogt -ForwardingSmtpAddress $null -DeliverToMailboxAndForward $false)"
		"get-inboxrule":
			if not "t.kaiser" in al and not "-mailbox" in al:
				return "Get-InboxRule : -Mailbox angeben."
			if "t.kaiser" in al:
				befund_regeln = true
				log_event("Regeln t.kaiser gelesen")
				if kaiser_regel and not regeln_weg:
					return "\nName            Enabled  Priority  ForwardTo\n----            -------  --------  ---------\nNewsletter      True     1\nMandantenpost   True     2         \"t.kaiser@post-privat.de\" [SMTP:t.kaiser@post-privat.de]"
				return "\nName            Enabled  Priority  ForwardTo\n----            -------  --------  ---------\nNewsletter      True     1"
			return "\nName            Enabled  Priority  ForwardTo\n----            -------  --------  ---------\nSortierung      True     1"
		"remove-inboxrule", "disable-inboxrule":
			if "t.kaiser" in al and "mandantenpost" in al:
				if kaiser_regel:
					kaiser_regel = false
					test_ok = false
					log_event("%s Mandantenpost (t.kaiser)" % args[0])
				return ""
			return "%s : Die Regel wurde nicht gefunden. (-Mailbox t.kaiser -Identity \"Mandantenpost\")" % args[0]
		"get-hostedoutboundspamfilterpolicy":
			befund_policy = true
			log_event("Ausgangs-Spamrichtlinie gelesen: %s" % auto_fw)
			return "\nName     AutoForwardingMode  RecipientLimitPerDay\n----     ------------------  --------------------\nDefault  %s                  0" % auto_fw
		"set-hostedoutboundspamfilterpolicy":
			if "autoforwardingmode" in al and "off" in al:
				auto_fw = "Off"
				test_ok = false
				log_event("AutoForwardingMode Off")
				return ""
			return "Set-HostedOutboundSpamFilterPolicy : -Identity Default -AutoForwardingMode Off angeben."
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testmails an Frau Vogt, Herrn Kaiser und info@ schicken, Nachrichtenverfolgung ansehen", testmail])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testmail() -> void:
	Game.add_time(90, "netz")
	var t: Array = []
	t.append("m.vogt: " + ("zugestellt, Kopie an mia.vogt@postfach-privat.de" if extern_vogt() else "zugestellt"))
	t.append("t.kaiser: " + ("zugestellt, weitergeleitet an t.kaiser@post-privat.de" if extern_kaiser() else "zugestellt"))
	t.append("info@: " + ("zugestellt, Kopie an Hanna Hahn" if info_fw else "zugestellt (Frau Hahn sieht sie nicht)"))
	last_line = "Nachrichtenverfolgung: " + " · ".join(t)
	if _behoben() and not test_ok:
		test_ok = true
		log_event("Testmails: nichts geht nach außen, info@ an Frau Hahn")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (zwei Weiterleitungen, jetzt gesperrt)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Zwei Fälle also, Frau Vogt und Herr Kaiser. Ich spreche mit beiden – und schreibe dem Datenschutzbeauftragten, dass es jetzt technisch gesperrt ist."
	log_event("Büroleitung informiert (Weiterleitungen)")
	talk_customer()


func _behoben() -> bool:
	return not vogt_fw and not kaiser_regel and info_fw and not regeln_weg


func _ursache_bekannt() -> bool:
	return befund_mb and befund_regeln


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_mb:
		return "powershell Get-Mailbox | Where-Object {$_.ForwardingSmtpAddress} | Select Name,ForwardingSmtpAddress"
	if not befund_regeln:
		return "powershell Get-Mailbox | ForEach-Object { Get-InboxRule -Mailbox $_.Alias } | Where-Object {$_.ForwardTo}"
	if vogt_fw:
		return "powershell Set-Mailbox m.vogt -ForwardingSmtpAddress $null -DeliverToMailboxAndForward $false"
	if kaiser_regel:
		return "powershell Remove-InboxRule -Mailbox t.kaiser -Identity \"Mandantenpost\""
	if not test_ok:
		return "Gespräch: Testmails"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_regeln:
		return "Es gibt zwei Wege nach außen: die Weiterleitung am Postfach und Posteingangsregeln der Benutzer. Beide prüfen."
	return "Nur die externen Weiterleitungen entfernen, info@ an Frau Hahn bleibt. Die Ausgangs-Spamrichtlinie kann das mandantenweit sperren."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"alle":
			return regeln_weg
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
	var bronze: bool = not vogt_fw or not kaiser_regel
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and auto_fw == "Off" and asked.has("intern") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Mindestens eine Weiterleitung nach außen entfernt"],
		[_behoben(), "Beide Weiterleitungen entfernt, interne Vertretung und Regeln bleiben"],
		[test_ok, "Funktionstest: Testmails"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Postfächer und Posteingangsregeln geprüft"],
		[auto_fw == "Off" and asked.has("intern"), "Automatische Weiterleitung mandantenweit gesperrt, Ausnahme geklärt"],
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
	var s := "Fragen: was genau (automatische Weiterleitung), interne Ausnahmen (info@ an Frau Hahn), eigene Regeln (bleiben). Nicht alle Mails sperren. "
	s += "cmd: powershell Connect-ExchangeOnline, Get-Mailbox | Where-Object {$_.ForwardingSmtpAddress} (m.vogt), "
	s += "Get-Mailbox | ForEach-Object { Get-InboxRule -Mailbox $_.Alias } | Where-Object {$_.ForwardTo -or $_.RedirectTo} (t.kaiser, Mandantenpost), "
	s += "Set-Mailbox m.vogt -ForwardingSmtpAddress $null -DeliverToMailboxAndForward $false, Remove-InboxRule -Mailbox t.kaiser -Identity \"Mandantenpost\", "
	s += "Set-HostedOutboundSpamFilterPolicy -Identity Default -AutoForwardingMode Off. Keine Regeln pauschal löschen, info@ lassen. Testmails, Ticket, Herrn Brückner informieren."
	return s
