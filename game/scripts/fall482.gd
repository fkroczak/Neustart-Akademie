class_name Fall482
extends FallAdmin
## Auftrag 4.82: „Frau Lange ist weg – Mandanten schreiben ins Leere“ – Die Sachbearbeiterin m.lange hat die Kanzlei
## verlassen (Konto gesperrt, Postfach noch da). Mandanten sollen eine Abwesenheitsnachricht mit dem neuen Ansprechpartner
## bekommen, die Mails sollen zu Herrn Kaiser. Methode: `powershell Connect-ExchangeOnline`, `Get-Mailbox m.lange |
## Select ForwardingAddress,ForwardingSmtpAddress`, `Get-MailboxAutoReplyConfiguration m.lange`,
## `Set-MailboxAutoReplyConfiguration m.lange -AutoReplyState Enabled -ExternalAudience All -ExternalMessage "…"
## -InternalMessage "…"`, `Set-Mailbox m.lange -ForwardingAddress t.kaiser -DeliverToMailboxAndForward $true`; Testmail
## von extern im Gespräch. Ohne ExternalAudience All bekommen nur bekannte Kontakte eine Antwort (Bronze). Falle:
## Weiterleitung an die private Adresse von Frau Lange (−15). Fehlerbild: adm-offboarding-postfach.

const FRAGEN_482 := [
	{"id": "was", "frage": "Was soll mit den Mails von Frau Lange passieren?",
		"antwort": "Herr Kaiser übernimmt ihre Mandanten. Er soll alles bekommen, und die Absender sollen erfahren, dass sie weg ist.",
		"notiz": "Weiterleitung an t.kaiser, Abwesenheitsnachricht."},
	{"id": "wer", "frage": "Wer schreibt ihr – nur bekannte Kontakte?",
		"antwort": "Nein, auch neue Mandanten und Gerichte, die sie nie vorher angeschrieben haben.",
		"notiz": "Auch unbekannte externe Absender."},
	{"id": "behalten", "frage": "Sollen die Mails zusätzlich in ihrem Postfach bleiben?",
		"antwort": "Ja, falls wir später etwas nachweisen müssen.",
		"notiz": "Kopie im Postfach behalten."},
	# Fangfrage
	{"id": "privat", "falle": true, "frage": "Soll ich die Mails an Frau Langes private Adresse weiterleiten?",
		"antwort": "Um Gottes willen, nein! Das sind Mandantendaten.",
		"notiz": "Falle: Mandantendaten nach außen."},
]

const ZEILEN_482 := [
	{"id": "fa", "text": "Auftrag: Postfach m.lange nach dem Austritt umleiten"},
	{"id": "befund", "text": "Befund: keine Weiterleitung, keine automatische Antwort"},
	{"id": "privat", "text": "Weiterleitung an die private Adresse von Frau Lange"},
	{"id": "inst", "text": "Automatische Antwort für alle externen Absender, Weiterleitung an t.kaiser mit Kopie"},
	{"id": "test1", "text": "Test: Mail von unbekanntem Absender bekommt Antwort, Herr Kaiser erhält die Mail"},
	{"id": "kunde", "text": "Herr Brückner informiert: Postfach bleibt erhalten, Text bei Bedarf anpassen"},
]

var verbunden := false
var antwort_an := false
var publikum := "Known"
var weiter := ""
var behalten := false
var privat := false
var befund_fw := false
var befund_ar := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Frau Lange ist seit Freitag weg. Ihre Mandanten schreiben weiter an sie – und keiner merkt es."


func auftrag_id() -> String:
	return "4.82"


func titel() -> String:
	return "Auftrag 4.82: „Frau Lange ist weg – Mandanten schreiben ins Leere“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_482


func ticket_zeilen() -> Array:
	return ZEILEN_482


func ticket_nr() -> String:
	return "#20261225-482"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	var cmdlet := str(args[0]).to_lower()
	if not cmdlet in ["connect-exchangeonline", "get-mailbox", "set-mailbox", "get-mailboxautoreplyconfiguration", "set-mailboxautoreplyconfiguration"]:
		return null
	Game.add_time(8, "netz")
	if cmdlet == "connect-exchangeonline":
		Game.add_time(20, "netz")
		verbunden = true
		log_event("Connect-ExchangeOnline (adm.systemhaus)")
		return "\nAnmeldung als adm.systemhaus@kanzlei-berg.de ... (Mehrstufige Authentifizierung bestätigt)"
	if not verbunden:
		return "%s : Die Benennung \"%s\" wurde nicht als Name eines Cmdlet erkannt. (Erst mit Connect-ExchangeOnline verbinden.)" % [args[0], args[0]]
	if not "lange" in al:
		return "(Betroffen ist das Postfach m.lange.)"
	match cmdlet:
		"get-mailbox":
			befund_fw = true
			log_event("Get-Mailbox m.lange (Weiterleitung)")
			return "\nName    ForwardingAddress    ForwardingSmtpAddress            DeliverToMailboxAndForward\n----    -----------------    ---------------------            --------------------------\nm.lange %s %s %s" % [(weiter if weiter != "" else "").rpad(20), ("smtp:m.lange82@freemail.example" if privat else "").rpad(32), "True" if behalten else "False"]
		"get-mailboxautoreplyconfiguration":
			befund_ar = true
			log_event("Get-MailboxAutoReplyConfiguration m.lange")
			return "\nAutoReplyState   : %s\nExternalAudience : %s\nInternalMessage  : %s\nExternalMessage  : %s" % ["Enabled" if antwort_an else "Disabled", publikum, "Frau Lange ist nicht mehr bei uns ..." if antwort_an else "", "Frau Lange ist nicht mehr bei uns ..." if antwort_an else ""]
		"set-mailboxautoreplyconfiguration":
			if "-autoreplystate enabled" in al:
				if not "-externalmessage" in al:
					return "Set-MailboxAutoReplyConfiguration : ExternalMessage fehlt – externe Absender bekämen eine leere Antwort."
				antwort_an = true
			elif "-autoreplystate disabled" in al:
				antwort_an = false
			if "-externalaudience all" in al:
				publikum = "All"
			elif "-externalaudience known" in al:
				publikum = "Known"
			elif "-externalaudience none" in al:
				publikum = "None"
			test_ok = false
			log_event("AutoReply %s, Publikum %s" % ["an" if antwort_an else "aus", publikum])
			return ""
		"set-mailbox":
			if "-forwardingsmtpaddress" in al and not "$null" in al:
				if not privat:
					privat = true
					malus.append([-15, "Weiterleitung an eine private Adresse – Mandantendaten verlassen die Kanzlei."])
					log_event("ForwardingSmtpAddress privat (Falle)")
			elif "-forwardingsmtpaddress $null" in al:
				privat = false
			if "-forwardingaddress" in al:
				weiter = "t.kaiser" if "kaiser" in al else ("" if "$null" in al else "anderes")
			if "-delivertomailboxandforward $true" in al:
				behalten = true
			elif "-delivertomailboxandforward $false" in al:
				behalten = false
			test_ok = false
			log_event("Set-Mailbox m.lange: an %s, behalten %s" % [weiter, behalten])
			return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testmail von einem neuen Mandanten (unbekannte Adresse) an m.lange", testmail])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testmail() -> void:
	Game.add_time(120, "netz")
	var antw := antwort_an and publikum == "All"
	var t := "Absender: %s. " % ("automatische Antwort mit Herrn Kaiser als Ansprechpartner" if antw else "keine Antwort")
	if weiter == "t.kaiser":
		t += "Herr Kaiser: Mail angekommen. "
	else:
		t += "Herr Kaiser: nichts. "
	t += "Postfach m.lange: %s." % ("Kopie liegt drin" if (behalten or weiter == "") else "leer")
	if privat:
		t += " Und eine Kopie ging an freemail.example!"
	last_line = t
	if _behoben() and not test_ok:
		test_ok = true
		log_event("Testmail: Antwort, Weiterleitung, Kopie")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Antwort und Weiterleitung aktiv)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Sehr gut. In drei Monaten schauen wir, ob wir das Postfach umwandeln."
	log_event("Büroleitung informiert (Offboarding Postfach)")
	talk_customer()


func _behoben() -> bool:
	return antwort_an and publikum == "All" and weiter == "t.kaiser" and behalten and not privat


func _ursache_bekannt() -> bool:
	return befund_fw and befund_ar


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_fw:
		return "powershell Get-Mailbox m.lange | Select ForwardingAddress,ForwardingSmtpAddress"
	if not befund_ar:
		return "powershell Get-MailboxAutoReplyConfiguration m.lange"
	if not (antwort_an and publikum == "All"):
		return "Set-MailboxAutoReplyConfiguration m.lange -AutoReplyState Enabled -ExternalAudience All -ExternalMessage …"
	if weiter != "t.kaiser" or not behalten:
		return "Set-Mailbox m.lange -ForwardingAddress t.kaiser -DeliverToMailboxAndForward $true"
	if not test_ok:
		return "Gespräch: Testmail"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not antwort_an:
		return "Eine automatische Antwort für externe Absender braucht -ExternalAudience All – sonst antworten Fenster nur Kontakten."
	return "Weiterleitung intern über -ForwardingAddress, mit Kopie: -DeliverToMailboxAndForward $true. Nichts nach außen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"privat":
			return privat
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
	var bronze: bool = weiter == "t.kaiser" or antwort_an
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("wer") and asked.has("behalten") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Mails gehen nicht mehr ins Leere"],
		[_behoben(), "Antwort an alle, Weiterleitung intern mit Kopie"],
		[test_ok, "Funktionstest: Testmail von unbekannt"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Weiterleitung und Antwort vorher geprüft"],
		[asked.has("wer") and asked.has("behalten"), "Absenderkreis und Aufbewahrung geklärt"],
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
	var s := "Fragen: was (an Herrn Kaiser, Absender informieren), wer (auch Unbekannte), behalten (ja). Nicht privat weiterleiten. "
	s += "cmd: powershell Connect-ExchangeOnline, Get-Mailbox m.lange | Select Forwarding…, Get-MailboxAutoReplyConfiguration m.lange, "
	s += "Set-MailboxAutoReplyConfiguration m.lange -AutoReplyState Enabled -ExternalAudience All -InternalMessage … -ExternalMessage …, "
	s += "Set-Mailbox m.lange -ForwardingAddress t.kaiser -DeliverToMailboxAndForward $true. Testmail, Ticket, Herrn Brückner informieren."
	return s
