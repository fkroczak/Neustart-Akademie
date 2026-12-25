class_name Fall470
extends FallAdmin
## Auftrag 4.70: „Neue Kollegin: Ordner auf Englisch, Termine eine Stunde falsch“ – Das Anlage-Skript hat das Postfach
## von Frau Roth (m.roth) ohne Regionaleinstellungen angelegt; beim ersten Öffnen im Web hat sie den Dialog
## weggeklickt. Ergebnis: Sprache en-US, Zeitzone UTC, Ordner „Inbox“, „Sent Items“; Termine erscheinen eine Stunde
## früher.
## Methode: `powershell Connect-ExchangeOnline`, `Get-MailboxRegionalConfiguration m.roth` (Vergleich mit s.lorenz),
## `Set-MailboxRegionalConfiguration m.roth -Language de-DE -TimeZone "W. Europe Standard Time" -DateFormat "dd.MM.yyyy"
## -TimeFormat "HH:mm" -LocalizeDefaultFolderName` (ohne passende Formate: Fehler, ohne -LocalizeDefaultFolderName
## bleiben die Ordner englisch), Test im Gespräch (Ordnernamen, Testtermin 10:00).
## Fangfrage: Postfach löschen und neu anlegen. Fehlerbild: adm-postfach-region. Keine Koordinaten.

const FRAGEN_470 := [
	{"id": "was", "frage": "Was genau stimmt nicht?",
		"antwort": "Frau Roth hat „Inbox“ und „Sent Items“ statt Posteingang. Und die Termine, die ich ihr schicke, stehen bei ihr eine Stunde zu früh.",
		"notiz": "Englische Ordner, Termine eine Stunde verschoben."},
	{"id": "wie", "frage": "Wie wurde ihr Postfach angelegt?",
		"antwort": "Über das Skript von Ihrem Kollegen, wie immer. Beim ersten Öffnen im Browser kam eine Abfrage – die hat sie wohl weggeklickt.",
		"notiz": "Skript ohne Regionaleinstellungen, Erstabfrage übersprungen."},
	{"id": "andere", "frage": "Betrifft das auch andere Kolleginnen?",
		"antwort": "Nein, bei Frau Lorenz und den anderen ist alles deutsch.",
		"notiz": "Nur m.roth – Vergleich mit s.lorenz."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich lösche das Postfach und lege es neu an.",
		"antwort": "Sie hat aber schon zwei Wochen Mails mit Mandanten drin!",
		"notiz": "Falle: Daten im Postfach."},
]

const ZEILEN_470 := [
	{"id": "fa", "text": "Auftrag: Postfach m.roth mit englischen Ordnern, Termine eine Stunde falsch"},
	{"id": "befund", "text": "Befund: Regionaleinstellungen en-US / UTC (Skript ohne Region, Erstabfrage übersprungen), s.lorenz de-DE / W. Europe"},
	{"id": "neu", "text": "Postfach m.roth gelöscht und neu angelegt"},
	{"id": "inst", "text": "Set-MailboxRegionalConfiguration m.roth: de-DE, W. Europe Standard Time, dd.MM.yyyy, HH:mm, Ordner lokalisiert"},
	{"id": "test1", "text": "Test: Ordner heißen Posteingang/Gesendete Elemente, Testtermin 10:00 erscheint um 10:00"},
	{"id": "kunde", "text": "Herr Brückner informiert: Skript setzt künftig die Regionaleinstellungen mit"},
]

var verbunden := false
var sprache := "en-US"
var zone := "UTC"
var datum := "M/d/yyyy"
var zeit := "h:mm tt"
var ordner_de := false
var befund_region := false
var befund_vergleich := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Bei unserer neuen Kollegin Frau Roth ist im Postfach alles auf Englisch, und die Termine stimmen nicht. Schauen Sie mal?"


func auftrag_id() -> String:
	return "4.70"


func titel() -> String:
	return "Auftrag 4.70: „Neue Kollegin: Ordner auf Englisch, Termine eine Stunde falsch“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_470


func ticket_zeilen() -> Array:
	return ZEILEN_470


func ticket_nr() -> String:
	return "#20261224-470"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func _region_text(sam: String, sp: String, zo: String, da: String, ze: String) -> String:
	return "\nIdentity             : %s\nLanguage             : %s\nDateFormat           : %s\nTimeFormat           : %s\nTimeZone             : %s" % [sam, sp, da, ze, zo]


## Wert hinter einem Parameter (Anführungszeichen entfernt, mehrteilige Zeitzone zusammengesetzt).
static func _wert(args: Array, name: String) -> String:
	var toks: Array = args.map(func(a): return str(a))
	for i in toks.size():
		if str(toks[i]).to_lower() == name and i + 1 < toks.size():
			var w := str(toks[i + 1])
			if w.begins_with("\""):
				var j := i + 1
				while not w.ends_with("\"") or w == "\"":
					j += 1
					if j >= toks.size():
						break
					w += " " + str(toks[j])
			return w.replace("\"", "").replace("'", "")
	return ""


## Exchange-Online-Cmdlets über cmd (powershell …). Die Verbindung gilt für den Rest des Falls.
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower()
	var cmdlet := str(args[0]).to_lower()
	if not cmdlet in ["connect-exchangeonline", "get-mailboxregionalconfiguration", "set-mailboxregionalconfiguration", "disconnect-exchangeonline"]:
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
	if cmdlet == "get-mailboxregionalconfiguration":
		if "roth" in al:
			if sprache == "en-US" and not befund_region:
				befund_region = true
				log_event("Get-MailboxRegionalConfiguration m.roth: en-US, UTC")
			return _region_text("m.roth", sprache, zone, datum, zeit)
		if "lorenz" in al:
			if not befund_vergleich:
				befund_vergleich = true
				log_event("Vergleich s.lorenz: de-DE, W. Europe Standard Time")
			return _region_text("s.lorenz", "de-DE", "W. Europe Standard Time", "dd.MM.yyyy", "HH:mm")
		return "Get-MailboxRegionalConfiguration : Das Postfach wurde nicht gefunden. (-Identity angeben, z. B. m.roth)"
	if not "roth" in al:
		return "Set-MailboxRegionalConfiguration : Das Postfach wurde nicht gefunden."
	var sp := _wert(args, "-language")
	var zo := _wert(args, "-timezone")
	var da := _wert(args, "-dateformat")
	var ze := _wert(args, "-timeformat")
	var neu_sp := sprache if sp == "" else sp
	if neu_sp.to_lower() == "de-de":
		neu_sp = "de-DE"
	var neu_da := datum if da == "" else da
	var neu_ze := zeit if ze == "" else ze
	if zo != "" and zo.to_lower() != "w. europe standard time" and zo.to_lower() != "utc":
		return "Set-MailboxRegionalConfiguration : Die Zeitzone \"%s\" ist ungültig. Beispiel: \"W. Europe Standard Time\"" % zo
	if neu_sp == "de-DE" and neu_da.to_lower() != "dd.mm.yyyy":
		return "Set-MailboxRegionalConfiguration : Das DateFormat \"%s\" ist für die Spracheinstellung \"de-DE\" ungültig.\nGültige Formate sind z. B. dd.MM.yyyy, dd.MM.yy, yyyy-MM-dd." % neu_da
	if neu_sp == "de-DE" and neu_ze.to_lower() != "hh:mm":
		return "Set-MailboxRegionalConfiguration : Das TimeFormat \"%s\" ist für die Spracheinstellung \"de-DE\" ungültig.\nGültige Formate sind z. B. HH:mm, H:mm." % neu_ze
	sprache = neu_sp
	datum = "dd.MM.yyyy" if neu_da.to_lower() == "dd.mm.yyyy" else neu_da
	zeit = "HH:mm" if neu_ze.to_lower() == "hh:mm" else neu_ze
	if zo != "":
		zone = "W. Europe Standard Time" if zo.to_lower() != "utc" else "UTC"
	if "-localizedefaultfoldername" in al and sprache == "de-DE":
		ordner_de = true
	test_ok = false
	log_event("Set-MailboxRegionalConfiguration m.roth: %s, %s%s" % [sprache, zone, ", Ordner lokalisiert" if ordner_de else ""])
	return ""


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Roth Outlook im Web neu laden und einen Testtermin für 10:00 ansehen lassen", nachsehen])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func nachsehen() -> void:
	Game.add_time(60, "sicht")
	var ordner := "Posteingang, Gesendete Elemente, Entwürfe" if ordner_de else "Inbox, Sent Items, Drafts"
	var uhr := "10:00" if zone == "W. Europe Standard Time" else ("9:00 AM" if zeit == "h:mm tt" else "09:00")
	last_line = "Frau Roth: „Ordner: %s. Der Termin von Herrn Brückner steht bei mir um %s.“" % [ordner, uhr]
	if ordner_de and uhr == "10:00" and sprache == "de-DE":
		last_line += " Jetzt passt alles."
		if not test_ok:
			test_ok = true
			log_event("Test: deutsche Ordner, Termin 10:00")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Skript um Regionaleinstellungen ergänzen)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Gut, dann soll Ihr Kollege das Skript ergänzen, damit das beim nächsten Neuen gleich stimmt."
	log_event("Büroleitung informiert (Skript, Regionaleinstellungen)")
	talk_customer()


func _behoben() -> bool:
	return sprache == "de-DE" and zone == "W. Europe Standard Time" and ordner_de


func _ursache_bekannt() -> bool:
	return befund_region and befund_vergleich and asked.has("wie")


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_region:
		return "powershell Get-MailboxRegionalConfiguration m.roth"
	if not _behoben():
		return "powershell Set-MailboxRegionalConfiguration m.roth -Language de-DE -TimeZone \"W. Europe Standard Time\" … -LocalizeDefaultFolderName"
	if not test_ok:
		return "Gespräch: Frau Roth Ordner und Testtermin ansehen lassen"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_region:
		return "Sprache, Zeitzone und Ordnernamen gehören zu den Regionaleinstellungen des Postfachs."
	return "Mit der Sprache müssen Datums- und Zeitformat passen; die Ordner benennt nur -LocalizeDefaultFolderName um."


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
	var bronze: bool = zone == "W. Europe Standard Time"
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Termine erscheinen zur richtigen Uhrzeit"],
		[_behoben(), "Sprache, Zeitzone, Formate und Ordnernamen deutsch"],
		[test_ok, "Funktionstest: Frau Roth sieht deutsche Ordner und den Termin um 10:00"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Einstellungen mit einem korrekten Postfach verglichen, Ursache erfragt"],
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
	var s := "Fragen: was stimmt nicht (englische Ordner, Termine eine Stunde früher), wie angelegt (Skript, Erstabfrage weggeklickt), andere betroffen (nein). Postfach nicht neu anlegen. "
	s += "Admin-PC, cmd: powershell Connect-ExchangeOnline; Get-MailboxRegionalConfiguration m.roth (en-US, UTC) und s.lorenz zum Vergleich. "
	s += "Set-MailboxRegionalConfiguration m.roth -Language de-DE -TimeZone \"W. Europe Standard Time\" -DateFormat \"dd.MM.yyyy\" -TimeFormat \"HH:mm\" -LocalizeDefaultFolderName. Frau Roth nachsehen lassen. Ticket, Herrn Brückner informieren."
	return s
