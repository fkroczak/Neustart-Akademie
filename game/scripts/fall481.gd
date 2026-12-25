class_name Fall481
extends FallAdmin
## Auftrag 4.81: „Mails vom wichtigsten Mandanten landen im Junk-Ordner“ – Frau Hahn hat in Outlook versehentlich
## „Absender blockieren“ auf eine Mail von buchhaltung@ostwald-bau.de geklickt; die Domäne steht in ihrer Liste
## blockierter Absender. Alle Mails von Ostwald Bau landen nur bei ihr im Junk-Ordner. Methode: `powershell
## Connect-ExchangeOnline`, `Get-MailboxJunkEmailConfiguration h.hahn` (BlockedSendersAndDomains: ostwald-bau.de),
## Vergleich mit t.kaiser, `Set-MailboxJunkEmailConfiguration h.hahn -BlockedSendersAndDomains @{Remove="ostwald-bau.de"}`,
## Testmail im Gespräch. Gold: Mails aus dem Junk-Ordner zurückholen. Notlösung: Junk-Filter abschalten
## (-Enabled $false, Bronze). Falle: Domäne mandantenweit erlauben bzw. als sicher eintragen (umgeht Spamfilter für
## gefälschte Absender, −10). Fehlerbild: adm-junk-blockiert.

const FRAGEN_481 := [
	{"id": "was", "frage": "Welche Mails fehlen genau?",
		"antwort": "Alles von Ostwald Bau, unserem größten Mandanten. Die liegen im Junk-Ordner, seit etwa zwei Wochen.",
		"notiz": "Ostwald Bau im Junk, seit 2 Wochen."},
	{"id": "andere", "frage": "Ist das bei Kollegen auch so?",
		"antwort": "Herr Kaiser bekommt die Mails von Ostwald ganz normal. Nur bei mir.",
		"notiz": "Nur Frau Hahn betroffen."},
	{"id": "klick", "frage": "Hast du in Outlook mal etwas mit „Junk“ oder „Blockieren“ angeklickt?",
		"antwort": "Kann sein. Da war mal eine komische Mail, die habe ich irgendwie weggeklickt.",
		"notiz": "Evtl. „Absender blockieren“ geklickt."},
	# Fangfrage
	{"id": "filter", "falle": true, "frage": "Ich schalte den Spamfilter für alle einfach ab.",
		"antwort": "Dann kriegen wir doch den ganzen Müll wieder? Letztes Jahr hatten wir eine falsche Rechnung im Postfach.",
		"notiz": "Falle: Filter für alle aus."},
]

const ZEILEN_481 := [
	{"id": "fa", "text": "Auftrag: Mails von Ostwald Bau landen bei Frau Hahn im Junk-Ordner"},
	{"id": "befund", "text": "Befund: ostwald-bau.de in der Liste blockierter Absender von h.hahn"},
	{"id": "filter", "text": "Spamfilter für den Mandanten abgeschaltet"},
	{"id": "inst", "text": "ostwald-bau.de aus BlockedSendersAndDomains entfernt"},
	{"id": "test1", "text": "Test: Mail von Ostwald Bau im Posteingang"},
	{"id": "kunde", "text": "Frau Hahn informiert, Junk-Mails zurückgeholt"},
]

var verbunden := false
var blockiert := true
var junk_aus := false
var mandant_erlaubt := false
var zurueck := false
var befund_hahn := false
var befund_kaiser := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Bei Frau Hahn landen alle Mails von Ostwald Bau im Junk-Ordner. Unser wichtigster Mandant!"


func auftrag_id() -> String:
	return "4.81"


func titel() -> String:
	return "Auftrag 4.81: „Mails vom wichtigsten Mandanten landen im Junk-Ordner“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_481


func ticket_zeilen() -> Array:
	return ZEILEN_481


func ticket_nr() -> String:
	return "#20261225-481"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


## Wo landet eine Mail von Ostwald Bau bei Frau Hahn?
func ordner() -> String:
	if blockiert and not junk_aus:
		return "Junk-E-Mail"
	return "Posteingang"


func _junk_text(sam: String) -> String:
	var hahn := sam == "h.hahn"
	var blk := "{ostwald-bau.de}" if hahn and blockiert else "{}"
	return "\nIdentity                          : %s\nEnabled                           : %s\nTrustedSendersAndDomains          : {}\nBlockedSendersAndDomains          : %s\nContactsTrusted                   : False\nTrustedListsOnly                  : False" % [sam, "False" if hahn and junk_aus else "True", blk]


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	var cmdlet := str(args[0]).to_lower()
	if not cmdlet in ["connect-exchangeonline", "get-mailboxjunkemailconfiguration", "set-mailboxjunkemailconfiguration", "get-messagetrace", "set-hostedcontentfilterpolicy", "get-hostedcontentfilterpolicy"]:
		return null
	Game.add_time(8, "netz")
	if cmdlet == "connect-exchangeonline":
		Game.add_time(20, "netz")
		verbunden = true
		log_event("Connect-ExchangeOnline (adm.systemhaus)")
		return "\nAnmeldung als adm.systemhaus@kanzlei-berg.de ... (Mehrstufige Authentifizierung bestätigt)"
	if not verbunden:
		return "%s : Die Benennung \"%s\" wurde nicht als Name eines Cmdlet erkannt. (Erst mit Connect-ExchangeOnline verbinden.)" % [args[0], args[0]]
	match cmdlet:
		"get-mailboxjunkemailconfiguration":
			var sam := "h.hahn" if "hahn" in al else ("t.kaiser" if "kaiser" in al else "")
			if sam == "":
				return "Get-MailboxJunkEmailConfiguration : Postfach angeben (-Identity)."
			if sam == "h.hahn":
				befund_hahn = true
			else:
				befund_kaiser = true
			log_event("Get-MailboxJunkEmailConfiguration %s" % sam)
			return _junk_text(sam)
		"set-mailboxjunkemailconfiguration":
			if not "hahn" in al:
				return "(Keine Änderung – betroffen ist nur das Postfach h.hahn.)"
			if "-blockedsendersanddomains" in al and "remove" in al and "ostwald-bau.de" in al:
				blockiert = false
				test_ok = false
				log_event("ostwald-bau.de aus blockierten Absendern entfernt")
				return ""
			if "-blockedsendersanddomains" in al and not "@{" in al:
				return "WARNUNG: Ohne @{Add=…} bzw. @{Remove=…} wird die ganze Liste ersetzt. Nichts geändert."
			if "-enabled $false" in al:
				junk_aus = true
				test_ok = false
				log_event("Junk-Filter von h.hahn abgeschaltet (Notlösung)")
				return ""
			if "-enabled $true" in al:
				junk_aus = false
				return ""
			return ""
		"get-messagetrace":
			return "\nReceived            SenderAddress                    RecipientAddress            Status\n--------            -------------                    ----------------            ------\n25.12. 08:41        buchhaltung@ostwald-bau.de       h.hahn@kanzlei-berg.de      Delivered\n25.12. 08:41        buchhaltung@ostwald-bau.de       t.kaiser@kanzlei-berg.de    Delivered\n\n(Zugestellt – der Junk-Ordner liegt im Postfach.)"
		"get-hostedcontentfilterpolicy":
			return "\nName    : Default\nAllowedSenderDomains : {%s}" % ("ostwald-bau.de" if mandant_erlaubt else "")
		"set-hostedcontentfilterpolicy":
			if "allowedsenderdomains" in al and "ostwald-bau.de" in al and not mandant_erlaubt:
				mandant_erlaubt = true
				malus.append([-10, "ostwald-bau.de mandantenweit erlaubt – gefälschte Mails mit dieser Absenderdomäne umgehen jetzt den Spamfilter."])
				log_event("AllowedSenderDomains ostwald-bau.de (Falle)")
			return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testmail von buchhaltung@ostwald-bau.de an Frau Hahn", testmail])
	if not zurueck:
		opts.append(["Mit Frau Hahn: Ostwald-Mails im Junk-Ordner markieren, „Keine Junk-E-Mail“", _zurueckholen])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testmail() -> void:
	Game.add_time(90, "netz")
	if ordner() == "Junk-E-Mail":
		last_line = "Testmail ist da – wieder im Junk-Ordner."
	elif junk_aus:
		last_line = "Die Testmail ist im Posteingang. Aber da ist auch die Werbung für Potenzmittel von heute Morgen …"
	else:
		last_line = "Die Testmail von Ostwald Bau ist im Posteingang. Werbung landet weiter im Junk-Ordner."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Testmail im Posteingang")
	talk_customer()


func _zurueckholen() -> void:
	Game.add_time(120, "fragen")
	if blockiert:
		last_line = "Wir haben sie verschoben. Aber die nächste Mail von Ostwald liegt bestimmt wieder im Junk."
	else:
		zurueck = true
		log_event("14 Mails aus dem Junk-Ordner zurückgeholt")
		last_line = "14 Mails von Ostwald Bau sind zurück im Posteingang. Zwei davon waren dringend – danke!"
	talk_customer()


func informieren_text() -> String:
	return "Frau Hahn und Herrn Brückner informieren (Absender blockiert)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "„Absender blockieren“ also. Ich sage allen: Bei komischen Mails lieber „Als Phishing melden“ oder uns fragen."
	log_event("Kanzlei informiert (Junk-Liste)")
	talk_customer()


func _behoben() -> bool:
	return not blockiert and not junk_aus and not mandant_erlaubt


func _ursache_bekannt() -> bool:
	return befund_hahn


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_hahn:
		return "powershell Get-MailboxJunkEmailConfiguration h.hahn"
	if blockiert:
		return "Set-MailboxJunkEmailConfiguration h.hahn -BlockedSendersAndDomains @{Remove=\"ostwald-bau.de\"}"
	if not test_ok:
		return "Gespräch: Testmail"
	if not zurueck:
		return "Gespräch: Junk-Mails zurückholen"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if blockiert:
		return "Nur ein Postfach betroffen: Die Junk-Einstellungen gehören dem Postfach. Blockierte Absender ansehen."
	return "Nur den Eintrag entfernen, nicht den ganzen Filter. Danach die alten Mails aus dem Junk-Ordner holen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"filter":
			return false
		"inst":
			return not blockiert
		"test1":
			return test_ok
		"kunde":
			return informed and zurueck
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false) and doc.get("test1", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = ordner() == "Posteingang"
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and befund_kaiser and zurueck and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Ostwald-Mails im Posteingang"],
		[_behoben(), "Nur der Eintrag entfernt, Filter bleibt"],
		[test_ok, "Funktionstest: Testmail"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Einstellungen beider Postfächer verglichen"],
		[befund_kaiser and zurueck, "Mit Herrn Kaiser verglichen, alte Mails zurückgeholt"],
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
	var s := "Fragen: was (Ostwald Bau im Junk), andere (nur Frau Hahn), Klick (Absender blockiert). Spamfilter nicht abschalten. "
	s += "cmd: powershell Connect-ExchangeOnline, Get-MailboxJunkEmailConfiguration h.hahn (BlockedSendersAndDomains ostwald-bau.de) und t.kaiser (leer), "
	s += "Set-MailboxJunkEmailConfiguration h.hahn -BlockedSendersAndDomains @{Remove=\"ostwald-bau.de\"}. "
	s += "Testmail, Junk-Mails zurückholen, Ticket, Kanzlei informieren."
	return s
