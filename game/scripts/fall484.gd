class_name Fall484
extends FallAdmin
## Auftrag 4.84: „Kopierer schickt keine Scans mehr per Mail“ – Der Kopierer im Sekretariat versendet Scans über
## smtp.wolke365.de:587 mit dem Konto scanner@kanzlei-berg.de. Seit der Anbieter für den Mandanten die SMTP-Anmeldung
## (SMTP AUTH) abgeschaltet hat, lehnt der Server ab: 535 5.7.139 „SmtpClientAuthentication is disabled for the Tenant“.
## Methode: Sendeprotokoll des Kopierers (Gespräch), `powershell Connect-ExchangeOnline`, `Get-TransportConfig | Select
## SmtpClientAuthenticationDisabled` (True), `Get-CASMailbox scanner | Select SmtpClientAuthenticationDisabled` (leer =
## Mandantenwert), `Set-CASMailbox -Identity scanner -SmtpClientAuthenticationDisabled $false`; Testscan im Gespräch.
## Notlösung/Falle: SMTP AUTH für den ganzen Mandanten einschalten (`Set-TransportConfig … $false`, −10, Bronze).
## Weitere Falle: Konto von Frau Lorenz im Kopierer eintragen (−10). Fehlerbild: adm-smtp-auth.

const FRAGEN_484 := [
	{"id": "was", "frage": "Was zeigt der Kopierer nach dem Scannen?",
		"antwort": "„Senden fehlgeschlagen“. Im Sendeprotokoll steht irgendwas mit 535.",
		"notiz": "Sendefehler 535 im Protokoll."},
	{"id": "seit", "frage": "Seit wann geht es nicht mehr?",
		"antwort": "Seit Montag. Am Wochenende kam eine Mail vom Wolke-Anbieter, „Sicherheit wird verbessert“ oder so.",
		"notiz": "Seit Montag, Anbieter-Mail zur Sicherheit."},
	{"id": "konto", "frage": "Mit welchem Konto meldet sich der Kopierer an?",
		"antwort": "Mit scanner@kanzlei-berg.de. Das Kennwort ist nicht abgelaufen, das hat Herr Kaiser geprüft.",
		"notiz": "Konto scanner, Kennwort gültig."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Der Kopierer ist wohl zu alt, Sie brauchen ein neues Gerät.",
		"antwort": "Der ist zwei Jahre alt! Und bis Freitag lief er.",
		"notiz": "Falle: Gerät ist in Ordnung."},
]

const ZEILEN_484 := [
	{"id": "fa", "text": "Auftrag: Scan-to-Mail des Kopierers fehlgeschlagen"},
	{"id": "befund", "text": "Befund: 535 5.7.139, SMTP AUTH im Mandanten abgeschaltet, Postfach scanner ohne eigene Einstellung"},
	{"id": "neu", "text": "Neuen Kopierer empfohlen"},
	{"id": "inst", "text": "Set-CASMailbox scanner -SmtpClientAuthenticationDisabled $false (nur dieses Postfach)"},
	{"id": "test1", "text": "Test: Testscan per Mail kommt an"},
	{"id": "kunde", "text": "Herr Brückner informiert: SMTP-Anmeldung nur für das Scannerkonto"},
]

var verbunden := false
var mandant_aus := true
var postfach := ""
var lorenz := false
var befund_log := false
var befund_org := false
var befund_cas := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Unser Kopierer schickt seit Montag keine Scans mehr per Mail. Frau Lorenz tippt jetzt alles ab."


func auftrag_id() -> String:
	return "4.84"


func titel() -> String:
	return "Auftrag 4.84: „Kopierer schickt keine Scans mehr per Mail“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_484


func ticket_zeilen() -> Array:
	return ZEILEN_484


func ticket_nr() -> String:
	return "#20261225-484"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func smtp_ok() -> bool:
	if lorenz:
		return true
	if postfach == "False":
		return true
	if postfach == "True":
		return false
	return not mandant_aus


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	var cmdlet := str(args[0]).to_lower()
	if not cmdlet in ["connect-exchangeonline", "get-transportconfig", "set-transportconfig", "get-casmailbox", "set-casmailbox"]:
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
		"get-transportconfig":
			befund_org = true
			log_event("Get-TransportConfig: SMTP AUTH %s" % ("aus" if mandant_aus else "an"))
			return "\nSmtpClientAuthenticationDisabled : %s" % ("True" if mandant_aus else "False")
		"set-transportconfig":
			if "-smtpclientauthenticationdisabled $false" in al:
				if mandant_aus:
					mandant_aus = false
					test_ok = false
					malus.append([-10, "SMTP-Anmeldung für alle Postfächer eingeschaltet – jedes Konto ist wieder per Kennwort-Raten angreifbar."])
					log_event("Set-TransportConfig SMTP AUTH an (Falle)")
			elif "-smtpclientauthenticationdisabled $true" in al:
				mandant_aus = true
				test_ok = false
			return ""
		"get-casmailbox":
			if not "scanner" in al:
				return "(Betroffen ist das Postfach scanner.)"
			befund_cas = true
			log_event("Get-CASMailbox scanner: %s" % (postfach if postfach != "" else "leer"))
			return "\nName    SmtpClientAuthenticationDisabled\n----    --------------------------------\nscanner %s\n\n(leer = es gilt die Einstellung des Mandanten)" % postfach
		"set-casmailbox":
			if not "scanner" in al:
				return "Set-CASMailbox : Nur das Postfach scanner ändern."
			if "-smtpclientauthenticationdisabled $false" in al:
				postfach = "False"
			elif "-smtpclientauthenticationdisabled $true" in al:
				postfach = "True"
			elif "-smtpclientauthenticationdisabled $null" in al:
				postfach = ""
			else:
				return "Set-CASMailbox : -SmtpClientAuthenticationDisabled $false angeben."
			test_ok = false
			log_event("Set-CASMailbox scanner: %s" % postfach)
			return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Sendeprotokoll am Kopierer ansehen", protokoll])
	opts.append(["Testscan an brueckner@kanzlei-berg.de", testscan])
	if not lorenz:
		opts.append(["Im Kopierer das Konto von Frau Lorenz eintragen", _lorenz])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func protokoll() -> void:
	Game.add_time(45, "sicht")
	befund_log = true
	log_event("Sendeprotokoll gelesen")
	last_line = "Sendeprotokoll: smtp.wolke365.de:587, STARTTLS, Anmeldung scanner@kanzlei-berg.de – „535 5.7.139 Authentication unsuccessful, SmtpClientAuthentication is disabled for the Tenant.“"
	talk_customer()


func testscan() -> void:
	Game.add_time(90, "netz")
	if smtp_ok():
		last_line = "Der Testscan ist in meinem Postfach – Absender scanner@kanzlei-berg.de."
		if lorenz:
			last_line = "Der Scan kam an – aber als Absender steht Frau Lorenz. Und ihr Kennwort steht jetzt im Kopierer?"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Testscan per Mail angekommen")
	else:
		last_line = "„Senden fehlgeschlagen.“ Wieder 535."
	talk_customer()


func _lorenz() -> void:
	Game.add_time(60, "sicht")
	lorenz = true
	test_ok = false
	malus.append([-10, "Persönliches Konto mit Kennwort im Kopierer gespeichert."])
	log_event("Konto von Frau Lorenz im Kopierer (Falle)")
	last_line = "Frau Lorenz hat ihr Kennwort am Kopierer eingetippt."
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (SMTP-Anmeldung nur für scanner)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also bleibt die Tür für alle anderen zu, nur der Kopierer darf. So soll es sein."
	log_event("Büroleitung informiert (SMTP AUTH)")
	talk_customer()


func _behoben() -> bool:
	return postfach == "False" and mandant_aus and not lorenz


func _ursache_bekannt() -> bool:
	return befund_org and befund_cas


func admin_ziel() -> String:
	if not befund_log:
		return "Gespräch: Sendeprotokoll des Kopierers"
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_org:
		return "powershell Get-TransportConfig | Select SmtpClientAuthenticationDisabled"
	if not befund_cas:
		return "powershell Get-CASMailbox scanner | Select SmtpClientAuthenticationDisabled"
	if postfach != "False":
		return "Set-CASMailbox -Identity scanner -SmtpClientAuthenticationDisabled $false"
	if not test_ok:
		return "Gespräch: Testscan"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_cas:
		return "535 5.7.139: Die SMTP-Anmeldung ist im Mandanten aus. Gibt es eine Einstellung je Postfach?"
	return "Nur das Postfach scanner freischalten: Set-CASMailbox … -SmtpClientAuthenticationDisabled $false. Der Mandant bleibt zu."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt() and befund_log
		"neu":
			return false
		"inst":
			return postfach == "False"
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
	var bronze: bool = smtp_ok()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("seit") and asked.has("konto") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Scans kommen wieder an"],
		[_behoben(), "SMTP-Anmeldung nur für das Scannerkonto"],
		[test_ok, "Funktionstest: Testscan per Mail"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Protokoll, Mandant und Postfach geprüft"],
		[asked.has("seit") and asked.has("konto"), "Zeitpunkt und Konto erfragt"],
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
	var s := "Fragen: was (535), seit (Anbieter-Mail), konto (scanner, Kennwort gültig). Kein neuer Kopierer. "
	s += "Sendeprotokoll: 535 5.7.139. cmd: powershell Connect-ExchangeOnline, Get-TransportConfig (SmtpClientAuthenticationDisabled True), "
	s += "Get-CASMailbox scanner (leer), Set-CASMailbox -Identity scanner -SmtpClientAuthenticationDisabled $false. "
	s += "Nicht für den ganzen Mandanten, kein persönliches Konto im Kopierer. Testscan, Ticket, Herrn Brückner informieren."
	return s
