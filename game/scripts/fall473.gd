class_name Fall473
extends FallAdmin
## Auftrag 4.73: „Freie Übersetzerin soll die Mails an den Mandantenverteiler bekommen“ – Die Kanzlei arbeitet mit der
## freien Übersetzerin Maria Sommer (sommer@uebersetzungen-sommer.de). Sie soll alles mitlesen, was an die Verteilerliste
## mandantenteam@kanzlei-berg.de geht, ohne Konto und ohne Lizenz.
## Methode: `powershell Connect-ExchangeOnline`, `Get-DistributionGroupMember mandantenteam`, Versuch
## `Add-DistributionGroupMember -Identity mandantenteam -Member sommer@…` scheitert („Couldn't find object“: externe
## Adressen sind keine Empfängerobjekte), deshalb `New-MailContact -Name "Maria Sommer" -ExternalEmailAddress sommer@…`,
## dann `Add-DistributionGroupMember … -Member "Maria Sommer"`, `Set-MailContact "Maria Sommer"
## -HiddenFromAddressListsEnabled $true` (nicht ins Adressbuch); Testmail im Gespräch. Fallen: Benutzerkonto mit Lizenz
## (`New-Mailbox`, −10), Weiterleitung des Postfachs von Frau Lorenz an die Übersetzerin (`Set-Mailbox s.lorenz
## -ForwardingSmtpAddress`, Bronze, −15). Fangfrage: Zugangsdaten eines Kollegen weitergeben. Fehlerbild: adm-mailkontakt.

const EXTERN := "sommer@uebersetzungen-sommer.de"

const FRAGEN_473 := [
	{"id": "was", "frage": "Was soll Frau Sommer genau bekommen?",
		"antwort": "Alles, was an mandantenteam@ geht – da kommen die Schriftsätze für die Übersetzung rein. Antworten schickt sie von ihrer eigenen Adresse.",
		"notiz": "Nur empfangen über den Verteiler mandantenteam@, kein Senden."},
	{"id": "konto", "frage": "Braucht sie ein Konto bei Ihnen, also Anmeldung, Dateien, Kalender?",
		"antwort": "Nein, nein. Sie arbeitet in ihrem Büro mit ihrem eigenen Mailprogramm. Eine Lizenz für sie bezahlen wir nicht.",
		"notiz": "Kein Konto, keine Lizenz."},
	{"id": "adressbuch", "frage": "Soll sie im Adressbuch der Kanzlei auftauchen?",
		"antwort": "Lieber nicht, sonst schreibt ihr jeder direkt statt über den Verteiler. Das will Dr. Berg nicht.",
		"notiz": "Nicht im Adressbuch anzeigen."},
	# Fangfrage
	{"id": "zugang", "falle": true, "frage": "Frau Sommer kann sich doch mit dem Konto von Frau Lorenz anmelden, die ist ja im Verteiler.",
		"antwort": "Dann liest sie auch alle anderen Mails von Frau Lorenz! Das geht gar nicht.",
		"notiz": "Falle: geteilte Zugangsdaten."},
]

const ZEILEN_473 := [
	{"id": "fa", "text": "Auftrag: Externe Übersetzerin soll Mails an mandantenteam@ erhalten"},
	{"id": "befund", "text": "Befund: Externe Adressen lassen sich nicht direkt aufnehmen, es fehlt ein E-Mail-Kontakt"},
	{"id": "konto", "text": "Benutzerkonto mit Lizenz für Frau Sommer angelegt"},
	{"id": "inst", "text": "E-Mail-Kontakt Maria Sommer angelegt, in mandantenteam aufgenommen, im Adressbuch ausgeblendet"},
	{"id": "test1", "text": "Test: Mail an mandantenteam@ kommt bei Frau Sommer an"},
	{"id": "kunde", "text": "Herr Brückner informiert: Kontakt bei Vertragsende wieder entfernen"},
]

var verbunden := false
var kontakt := false
var mitglied := false
var versteckt := false
var konto := false
var weiterleitung := false
var befund_liste := false
var befund_fehler := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Frau Sommer, unsere Übersetzerin, soll die Mails an den Mandantenverteiler bekommen. Geht das?"


func auftrag_id() -> String:
	return "4.73"


func titel() -> String:
	return "Auftrag 4.73: „Freie Übersetzerin soll die Mails an den Mandantenverteiler bekommen“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_473


func ticket_zeilen() -> Array:
	return ZEILEN_473


func ticket_nr() -> String:
	return "#20261225-473"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func _mitglieder() -> String:
	var t := "\nName                 RecipientType\n----                 -------------\nKatrin Berg          UserMailbox\nThomas Kaiser        UserMailbox\nSabine Lorenz        UserMailbox\nHanna Hahn           UserMailbox"
	if mitglied:
		t += "\nMaria Sommer         MailContact"
	return t


## Exchange-Online-Cmdlets für Verteiler und Kontakte über cmd (powershell …).
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower().replace("\"", "")
	var cmdlet := str(args[0]).to_lower()
	if not cmdlet in ["connect-exchangeonline", "disconnect-exchangeonline", "get-distributiongroupmember", "add-distributiongroupmember",
			"new-mailcontact", "get-mailcontact", "set-mailcontact", "new-mailbox", "set-mailbox", "get-distributiongroup"]:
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
	if cmdlet == "get-distributiongroup":
		return "\nName            DisplayName      GroupType   PrimarySmtpAddress\n----            -----------      ---------   ------------------\nmandantenteam   Mandantenteam    Universal   mandantenteam@kanzlei-berg.de"
	if cmdlet == "get-distributiongroupmember":
		if not "mandantenteam" in al:
			return "Get-DistributionGroupMember : Die Gruppe wurde nicht gefunden. (-Identity mandantenteam)"
		if not befund_liste:
			befund_liste = true
			log_event("Get-DistributionGroupMember mandantenteam")
		return _mitglieder()
	if cmdlet == "new-mailbox":
		konto = true
		malus.append([-10, "Postfach mit Lizenz für eine Externe angelegt – Kosten und ein Konto mit Anmeldung, das niemand braucht."])
		log_event("New-Mailbox für Frau Sommer (Falle)")
		return "\nName           Alias     Database   ProhibitSendQuota\n----           -----     --------   -----------------\nMaria Sommer   m.sommer  EURPR04DG  49.5 GB (Lizenz Standard zugewiesen)"
	if cmdlet == "set-mailbox":
		if "-forwardingsmtpaddress" in al and "lorenz" in al and "sommer" in al:
			weiterleitung = true
			test_ok = false
			malus.append([-15, "Ganzes Postfach von Frau Lorenz an eine Externe weitergeleitet – auch alle anderen Mails."])
			log_event("Weiterleitung s.lorenz an Frau Sommer (Falle)")
			return ""
		return null
	if cmdlet == "new-mailcontact":
		if not EXTERN in al:
			return "New-MailContact : -ExternalEmailAddress fehlt oder ist ungültig."
		if not "-name" in al:
			return "New-MailContact : Der Parameter -Name fehlt."
		if kontakt:
			return "New-MailContact : Der Name \"Maria Sommer\" wird bereits verwendet."
		kontakt = true
		log_event("New-MailContact Maria Sommer")
		return "\nName           RecipientType   ExternalEmailAddress\n----           -------------   --------------------\nMaria Sommer   MailContact     SMTP:%s" % EXTERN
	if cmdlet == "get-mailcontact":
		if not kontakt:
			return "Get-MailContact : Das Objekt wurde nicht gefunden."
		return "\nName           HiddenFromAddressListsEnabled   ExternalEmailAddress\n----           -----------------------------   --------------------\nMaria Sommer   %s                           SMTP:%s" % ["True " if versteckt else "False", EXTERN]
	if cmdlet == "set-mailcontact":
		if not kontakt:
			return "Set-MailContact : Das Objekt wurde nicht gefunden."
		if "-hiddenfromaddresslistsenabled $true" in al or "-hiddenfromaddresslistsenabled:$true" in al:
			versteckt = true
			log_event("Kontakt im Adressbuch ausgeblendet")
		return ""
	if cmdlet == "add-distributiongroupmember":
		if not "mandantenteam" in al:
			return "Add-DistributionGroupMember : Die Gruppe wurde nicht gefunden. (-Identity mandantenteam)"
		if not kontakt:
			if not befund_fehler:
				befund_fehler = true
				log_event("Externe Adresse direkt: Couldn't find object")
			return "Add-DistributionGroupMember : Couldn't find object\n\"%s\".\nPlease make sure that it was spelled correctly or specify a different object.\n(Externe Adressen sind keine Empfänger im Verzeichnis.)" % EXTERN
		if not ("sommer" in al):
			return "Add-DistributionGroupMember : -Member fehlt."
		if mitglied:
			return "Add-DistributionGroupMember : The recipient \"Maria Sommer\" is already a member of the group \"mandantenteam\"."
		mitglied = true
		test_ok = false
		log_event("Maria Sommer in mandantenteam aufgenommen")
		return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testmail an mandantenteam@ schicken, Frau Sommer anrufen", testmail])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testmail() -> void:
	Game.add_time(90, "netz")
	if mitglied:
		last_line = "Frau Sommer am Telefon: „Ja, „Test Mandantenteam“ ist da – an mandantenteam@kanzlei-berg.de.“"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Testmail kommt bei Frau Sommer an")
	elif weiterleitung:
		last_line = "Frau Sommer: „Ist da. Aber warum bekomme ich auch eine Mail über Frau Lorenz' Zahnarzttermin?“"
	else:
		last_line = "Frau Sommer: „Bei mir ist nichts angekommen.“"
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Kontakt bei Vertragsende entfernen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Kein Konto, keine Lizenz, nicht im Adressbuch – und wenn der Vertrag endet, sagen wir Bescheid. Perfekt."
	log_event("Büroleitung informiert (Mail-Kontakt)")
	talk_customer()


func _behoben() -> bool:
	return kontakt and mitglied and not weiterleitung


func _ursache_bekannt() -> bool:
	return befund_liste and befund_fehler


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_liste:
		return "powershell Get-DistributionGroupMember mandantenteam"
	if not kontakt:
		return "powershell New-MailContact -Name \"Maria Sommer\" -ExternalEmailAddress %s" % EXTERN
	if not mitglied:
		return "powershell Add-DistributionGroupMember -Identity mandantenteam -Member \"Maria Sommer\""
	if not test_ok:
		return "Gespräch: Testmail an mandantenteam@"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not kontakt:
		return "Ein Verteiler nimmt nur Empfänger aus dem eigenen Verzeichnis auf. Für eine externe Adresse braucht es einen E-Mail-Kontakt – ohne Konto und ohne Lizenz."
	return "Kontakt in den Verteiler aufnehmen und mit Set-MailContact -HiddenFromAddressListsEnabled aus dem Adressbuch nehmen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"konto":
			return konto
		"inst":
			return _behoben() and versteckt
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
	var bronze: bool = _behoben() or weiterleitung
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and versteckt and asked.has("adressbuch") and not konto and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Frau Sommer bekommt die Verteiler-Mails"],
		[_behoben(), "E-Mail-Kontakt im Verteiler, keine Weiterleitung"],
		[test_ok, "Funktionstest: Testmail an den Verteiler"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Verteiler und fehlendes Empfängerobjekt belegt"],
		[versteckt and asked.has("adressbuch") and not konto, "Ohne Konto, nicht im Adressbuch"],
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
	var s := "Fragen: was (nur Empfang über mandantenteam@), Konto (nein, keine Lizenz), Adressbuch (nicht anzeigen). Keine geteilten Zugangsdaten. "
	s += "cmd: powershell Connect-ExchangeOnline; Get-DistributionGroupMember mandantenteam; externe Adresse direkt scheitert. "
	s += "New-MailContact -Name \"Maria Sommer\" -ExternalEmailAddress %s; Add-DistributionGroupMember -Identity mandantenteam -Member \"Maria Sommer\"; " % EXTERN
	s += "Set-MailContact \"Maria Sommer\" -HiddenFromAddressListsEnabled $true. Testmail, Ticket, Herrn Brückner informieren."
	return s
