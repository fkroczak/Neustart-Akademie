class_name Fall457
extends FallAdmin
## Auftrag 4.57: „Neuer Kollege fehlt im Adressbuch“ – Herr Berger (j.berger) wurde gestern per Skript angelegt; das
## Skript hat die Postfacheinstellungen von der ausgeschiedenen Frau Winter kopiert, deren Postfach beim Austritt aus
## der globalen Adressliste ausgeblendet wurde (HiddenFromAddressListsEnabled True). Mails an die getippte Adresse
## kommen an, im Adressbuch fehlt er. Methode: `powershell Connect-ExchangeOnline` (die Sitzung bleibt im Fall
## bestehen), `Get-Mailbox j.berger | Format-List …HiddenFromAddressListsEnabled`, `Get-Mailbox -ResultSize Unlimited |
## Where-Object HiddenFromAddressListsEnabled` (j.berger und h.winter), `Set-Mailbox j.berger
## -HiddenFromAddressListsEnabled $false`, Test in Outlook im Web (sofort) – Outlook im Cache-Modus erst mit dem nächsten
## Offline-Adressbuch. Fallen: h.winter mit einblenden, Kontakt mit derselben Adresse anlegen (Fangfrage).
## Fehlerbild: adm-adressliste. Keine Koordinaten.

const FRAGEN_457 := [
	{"id": "was", "frage": "Was genau fehlt?",
		"antwort": "Herr Berger ist seit gestern da. Wenn wir im Adressbuch „Berger“ suchen: nichts. Tippen wir die Adresse aus, kommt die Mail aber an.",
		"notiz": "Postfach funktioniert, fehlt nur in der Adressliste."},
	{"id": "wie", "frage": "Wie wurde sein Konto angelegt?",
		"antwort": "Ihr Kollege hat das mit seinem Skript gemacht – „wie Frau Winter, nur neuer Name“, hat er gesagt. Die ist ja im Sommer gegangen.",
		"notiz": "Vorlage: Postfach von h.winter (ausgeschieden) – Einstellungen kopiert."},
	{"id": "outlook", "frage": "Suchen Sie in Outlook am PC oder im Browser?",
		"antwort": "Am PC, im normalen Outlook. Im Browser hab ich ehrlich gesagt nie geschaut.",
		"notiz": "Outlook im Cache-Modus: Offline-Adressbuch hinkt hinterher."},
	# Fangfrage
	{"id": "kontakt", "falle": true, "frage": "Ich lege ihn einfach als Kontakt im Adressbuch an.",
		"antwort": "Dann haben wir ihn doch doppelt? Und wenn sich seine Adresse ändert, stimmt der Kontakt nicht mehr …",
		"notiz": "Falle: doppelter Kontakt statt Ursache im Postfach beheben."},
]

const ZEILEN_457 := [
	{"id": "fa", "text": "Auftrag: neues Postfach j.berger fehlt in der globalen Adressliste"},
	{"id": "befund", "text": "Befund: HiddenFromAddressListsEnabled True bei j.berger (von der Vorlage h.winter übernommen)"},
	{"id": "kontakt", "text": "Kontakt Jan Berger im Adressbuch angelegt"},
	{"id": "inst", "text": "j.berger in der Adressliste eingeblendet (Set-Mailbox -HiddenFromAddressListsEnabled $false), h.winter bleibt ausgeblendet"},
	{"id": "test1", "text": "Test: Frau Lorenz findet Herrn Berger in Outlook im Web"},
	{"id": "kunde", "text": "Herr Brückner informiert: Outlook am PC zeigt ihn nach dem nächsten Offline-Adressbuch (bis 24 h), Skript-Vorlage korrigieren"},
]

var verbunden := false
var berger_hidden := true
var winter_hidden := true
var befund_mb := false
var befund_liste := false
var test_ok := false
var outlook_gesehen := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Unser neuer Kollege Herr Berger taucht im Adressbuch nicht auf. Können Sie da mal schauen?"


func auftrag_id() -> String:
	return "4.57"


func titel() -> String:
	return "Auftrag 4.57: „Neuer Kollege fehlt im Adressbuch“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_457


func ticket_zeilen() -> Array:
	return ZEILEN_457


func ticket_nr() -> String:
	return "#20261224-457"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func _mb(sam: String, name: String, hidden: bool) -> String:
	return "\nName                          : %s\nAlias                         : %s\nPrimarySmtpAddress            : %s@kanzlei-berg.de\nRecipientTypeDetails          : UserMailbox\nHiddenFromAddressListsEnabled : %s" % [name, sam, sam, "True" if hidden else "False"]


## Exchange-Online-Cmdlets über cmd (powershell …). Die Verbindung gilt für den Rest des Falls.
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower()
	var cmdlet := str(args[0]).to_lower()
	if not cmdlet in ["connect-exchangeonline", "get-mailbox", "set-mailbox", "disconnect-exchangeonline"]:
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
	if cmdlet == "get-mailbox":
		if "hiddenfromaddresslistsenabled" in al and ("where" in al or "?" in al or "-filter" in al):
			var t := "\nName           Alias     HiddenFromAddressListsEnabled\n----           -----     -----------------------------\n"
			if berger_hidden:
				t += "Jan Berger     j.berger  True\n"
			if winter_hidden:
				t += "Hanna Winter   h.winter  True\n"
			if not befund_liste:
				befund_liste = true
				log_event("Get-Mailbox | Where HiddenFromAddressListsEnabled: j.berger, h.winter ausgeblendet")
			return t
		if "j.berger" in al or "berger" in al:
			if berger_hidden and not befund_mb:
				befund_mb = true
				log_event("Get-Mailbox j.berger: HiddenFromAddressListsEnabled True")
			return _mb("j.berger", "Jan Berger", berger_hidden)
		if "h.winter" in al or "winter" in al:
			return _mb("h.winter", "Hanna Winter", winter_hidden)
		return "\nName           Alias        Database          ProhibitSendQuota\n----           -----        --------          -----------------\nKatrin Berg    k.berg       DEUP281DG046-db   49.5 GB\nThomas Kaiser  t.kaiser     DEUP281DG046-db   49.5 GB\nSabine Lorenz  s.lorenz     DEUP281DG046-db   49.5 GB\nJan Berger     j.berger     DEUP281DG046-db   49.5 GB\nHanna Winter   h.winter     DEUP281DG046-db   49.5 GB"
	if cmdlet == "set-mailbox":
		if not "-hiddenfromaddresslistsenabled" in al:
			return ""
		var wert := "$false" in al
		if "j.berger" in al:
			berger_hidden = not wert
			test_ok = false
			log_event("Set-Mailbox j.berger -HiddenFromAddressListsEnabled %s" % ("$false" if wert else "$true"))
		elif "h.winter" in al:
			if wert and winter_hidden:
				malus.append([-10, "Postfach der ausgeschiedenen Frau Winter wieder in die Adressliste geholt."])
				log_event("Set-Mailbox h.winter eingeblendet (Falle)")
			winter_hidden = not wert
		else:
			return "Set-Mailbox : Der Vorgang konnte nicht ausgeführt werden, weil das Objekt nicht gefunden wurde."
		return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Lorenz in Outlook am PC nach „Berger“ suchen lassen", outlook_pc])
	opts.append(["Frau Lorenz in Outlook im Web nach „Berger“ suchen lassen", outlook_web])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func outlook_pc() -> void:
	Game.add_time(45, "sicht")
	outlook_gesehen = true
	last_line = "Im Outlook am PC immer noch nichts. Steht unten „Offline-Adressbuch: gestern 03:12“ – hilft das?"
	talk_customer()


func outlook_web() -> void:
	Game.add_time(60, "sicht")
	if not berger_hidden:
		last_line = "Im Browser ist er da: „Jan Berger – j.berger@kanzlei-berg.de“. Und Frau Winter taucht " + ("zum Glück nicht auf." if winter_hidden else "plötzlich auch wieder auf – die ist doch weg?")
		if winter_hidden and not test_ok:
			test_ok = true
			log_event("Outlook im Web: Jan Berger in der Adressliste")
	else:
		last_line = "Auch im Browser: „Keine Ergebnisse für Berger“."
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Offline-Adressbuch, Skript-Vorlage)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Also morgen früh zeigt Outlook am PC ihn auch, bis dahin geht der Browser. Und die Vorlage im Skript lassen wir korrigieren."
	log_event("Büroleitung informiert (Offline-Adressbuch bis 24 h, Vorlage)")
	talk_customer()


func _behoben() -> bool:
	return not berger_hidden and winter_hidden


func _ursache_bekannt() -> bool:
	return befund_mb and asked.has("wie")


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_mb:
		return "cmd: powershell Get-Mailbox j.berger | Format-List Name,HiddenFromAddressListsEnabled"
	if berger_hidden:
		return "powershell Set-Mailbox j.berger -HiddenFromAddressListsEnabled $false"
	if not test_ok:
		return "Prüfen: Frau Lorenz in Outlook im Web suchen lassen (Gespräch)."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_mb:
		return "Mails kommen an, nur die Adressliste fehlt: Ein Postfach kann aus der Adressliste ausgeblendet sein."
	return "Vorlagen übernehmen auch Einstellungen von Ausgeschiedenen. Im Web sieht man die Änderung sofort, Outlook am PC erst mit dem Offline-Adressbuch."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"kontakt":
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
	var bronze: bool = not berger_hidden
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Herr Berger steht in der Adressliste"],
		[_behoben(), "Nur j.berger eingeblendet, h.winter bleibt ausgeblendet"],
		[test_ok, "Funktionstest: Suche in Outlook im Web"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Einstellung und Herkunft (Vorlage) belegt"],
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
	var s := "Fragen: was fehlt (nur Adressliste), wie angelegt (Vorlage h.winter), wo gesucht (Outlook am PC, Cache-Modus). Keinen Kontakt anlegen. "
	s += "Admin-PC, cmd: powershell Connect-ExchangeOnline; Get-Mailbox j.berger | Format-List Name,HiddenFromAddressListsEnabled – True. "
	s += "Set-Mailbox j.berger -HiddenFromAddressListsEnabled $false (h.winter bleibt ausgeblendet). Test in Outlook im Web. "
	s += "Ticket, Herrn Brückner informieren: Outlook am PC nach dem nächsten Offline-Adressbuch, Skript-Vorlage korrigieren."
	return s
