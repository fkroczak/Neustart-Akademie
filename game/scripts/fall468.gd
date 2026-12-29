class_name Fall468
extends FallAdmin
## Auftrag 4.68: „Wichtige Mail gelöscht – auch aus ‚Gelöschte Elemente‘“ – Frau Hahn hat vor neun Tagen die Mail
## „Vergleichsangebot Krüger“ gelöscht und danach den Ordner „Gelöschte Elemente“ geleert. Die Mail liegt noch in den
## wiederherstellbaren Elementen des Postfachs (Aufbewahrung 14 Tage).
## Methode: `powershell Connect-ExchangeOnline`, `Get-RecoverableItems -Identity h.hahn -SubjectContains "Vergleich"
## [-FilterItemType IPM.Note]` (Datum, LastParentPath, EntryID), `Restore-RecoverableItems -Identity h.hahn
## -SubjectContains "Vergleich"` bzw. `-EntryID …`, `Get-Mailbox h.hahn | Format-List RetainDeletedItemsFor`, nach
## Rückfrage `Set-Mailbox … -RetainDeletedItemsFor 30` (höchstens 30 Tage). Test: Frau Hahn sieht nach (Gespräch).
## Restore ohne Filter = alle 412 gelöschten Elemente zurück (Bronze, Abzug). Fangfrage: „da kann man nichts machen“.
## Fehlerbild: adm-wiederherstellbare-elemente. Keine Koordinaten.

const ENTRY := "AAMkAGQ5ZTk4Yjc1LTVhNjItNDQ0ZS1hMjVmLTc3"
const ANZAHL := 412

const FRAGEN_468 := [
	{"id": "was", "frage": "Welche Mail genau – Absender, Betreff?",
		"antwort": "Vom Anwalt der Gegenseite, Betreff „Vergleichsangebot Krüger“. Mit dem PDF dran. Das brauchen wir heute für die Frist.",
		"notiz": "Betreff „Vergleichsangebot Krüger“, mit Anhang."},
	{"id": "wann", "frage": "Wann wurde sie gelöscht? Und der Papierkorb geleert?",
		"antwort": "Frau Hahn meint, letzte Woche Dienstag beim Aufräumen. Danach hat sie „Gelöschte Elemente“ geleert, das macht sie immer freitags.",
		"notiz": "Vor ca. 9 Tagen gelöscht, Gelöschte Elemente geleert – innerhalb der 14 Tage?"},
	{"id": "aufbewahrung", "frage": "Soll ich die Aufbewahrung für gelöschte Mails auf 30 Tage verlängern?",
		"antwort": "Ja, unbedingt, für alle. Wenn das nach zwei Wochen weg ist, kriegen wir das nächste Mal Ärger.",
		"notiz": "Büroleitung möchte 30 Tage Aufbewahrung für alle Postfächer."},
	# Fangfrage
	{"id": "weg", "falle": true, "frage": "Wenn der Papierkorb geleert ist, kann man leider nichts mehr machen.",
		"antwort": "Wirklich? Dann muss Dr. Berg beim Gegenanwalt anrufen und um eine neue Kopie betteln … das wird peinlich.",
		"notiz": "Falle: wiederherstellbare Elemente nicht geprüft."},
]

const ZEILEN_468 := [
	{"id": "fa", "text": "Auftrag: gelöschte Mail „Vergleichsangebot Krüger“ im Postfach h.hahn wiederherstellen"},
	{"id": "befund", "text": "Befund: Mail vor 9 Tagen gelöscht, Gelöschte Elemente geleert; noch in den wiederherstellbaren Elementen (14 Tage)"},
	{"id": "sicherung", "text": "Postfach aus der Serversicherung zurückgespielt"},
	{"id": "inst", "text": "Restore-RecoverableItems nur für diese Mail, Aufbewahrung gelöschter Elemente auf 30 Tage verlängert"},
	{"id": "test1", "text": "Test: Frau Hahn sieht die Mail mit Anhang wieder in Outlook"},
	{"id": "kunde", "text": "Herr Brückner informiert: Gelöschtes bleibt jetzt 30 Tage wiederherstellbar, danach endgültig weg"},
]

var verbunden := false
var zurueck := false
var alles_zurueck := false
var ret30 := false
var befund_items := false
var befund_ret := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Frau Hahn hat eine wichtige Mail gelöscht – und dann auch noch den Papierkorb geleert. Gibt es da noch Hoffnung?"


func auftrag_id() -> String:
	return "4.68"


func titel() -> String:
	return "Auftrag 4.68: „Wichtige Mail gelöscht – auch aus ‚Gelöschte Elemente‘“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_468


func ticket_zeilen() -> Array:
	return ZEILEN_468


func ticket_nr() -> String:
	return "#20261224-468"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func _passt(al: String) -> bool:
	if "-entryid" in al:
		return ENTRY.to_lower() in al
	if "-subjectcontains" in al:
		return "vergleich" in al or "krüger" in al or "krueger" in al
	return false


func _hat_filter(al: String) -> bool:
	return "-entryid" in al or "-subjectcontains" in al or "-filterstarttime" in al


func _item_text() -> String:
	return "\nSubject              : Vergleichsangebot Krüger\nSourceFolder         : Wiederherstellbare Elemente\\Deletions\nLastParentPath       : Gelöschte Elemente\nItemClass            : IPM.Note\nLastModifiedTime     : 15.12.2026 16:41:08\nHasAttachment        : True\nEntryID              : %s" % ENTRY


## Exchange-Online-Cmdlets über cmd (powershell …). Die Verbindung gilt für den Rest des Falls.
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower()
	var cmdlet := str(args[0]).to_lower()
	if cmdlet == "get-mailbox" and "| set-mailbox" in al:
		cmdlet = "set-mailbox"
	if not cmdlet in ["connect-exchangeonline", "get-recoverableitems", "restore-recoverableitems", "get-mailbox", "set-mailbox", "disconnect-exchangeonline"]:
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
	var hahn := "h.hahn" in al or "hahn" in al
	if cmdlet == "get-recoverableitems":
		if not hahn:
			return "Get-RecoverableItems : Das Postfach wurde nicht gefunden. (-Identity angeben, z. B. h.hahn)"
		if zurueck and _passt(al):
			return "\n(keine Elemente – die Mail wurde bereits wiederhergestellt)"
		if _hat_filter(al):
			if not _passt(al):
				return "\n(keine passenden Elemente)"
			if not befund_items:
				befund_items = true
				log_event("Get-RecoverableItems h.hahn: Vergleichsangebot Krüger vom 15.12., gelöscht aus Gelöschte Elemente")
			return _item_text()
		if alles_zurueck:
			return "\n(keine Elemente)"
		return "\nSubject                          LastParentPath       LastModifiedTime\n-------                          --------------       ----------------\nNewsletter Fachverlag 49/2026    Gelöschte Elemente   18.12.2026 07:02\nWG: Parkplatzregelung            Gelöschte Elemente   17.12.2026 11:15\nVergleichsangebot Krüger         Gelöschte Elemente   15.12.2026 16:41\nIhre Bestellung #44102           Junk-E-Mail          14.12.2026 22:09\nAutomatische Antwort: Urlaub     Gelöschte Elemente   14.12.2026 09:30\n… (%d Elemente insgesamt – mit -SubjectContains oder -FilterStartTime eingrenzen)" % ANZAHL
	if cmdlet == "restore-recoverableitems":
		if not hahn:
			return "Restore-RecoverableItems : Das Postfach wurde nicht gefunden. (-Identity angeben, z. B. h.hahn)"
		if _hat_filter(al):
			if not _passt(al) or zurueck:
				return "\nRestoredItems : 0"
			zurueck = true
			test_ok = false
			log_event("Restore-RecoverableItems h.hahn: nur Vergleichsangebot Krüger")
			return "\nSubject        : Vergleichsangebot Krüger\nRestoredTo     : Gelöschte Elemente\nRestoredItems  : 1"
		if alles_zurueck:
			return "\nRestoredItems : 0"
		alles_zurueck = true
		zurueck = true
		test_ok = false
		malus.append([-5, "Alle %d gelöschten Elemente zurückgeholt – auch Spam und Newsletter, Frau Hahn muss neu aufräumen." % ANZAHL])
		log_event("Restore-RecoverableItems h.hahn ohne Filter: %d Elemente zurück" % ANZAHL)
		return "\nRestoredItems : %d\n(Wiederhergestellt nach Gelöschte Elemente, Posteingang und Junk-E-Mail)" % ANZAHL
	if cmdlet == "get-mailbox":
		var tage := 30 if ret30 else 14
		if "retaindeleteditemsfor" in al:
			if not befund_ret:
				befund_ret = true
				log_event("Get-Mailbox: RetainDeletedItemsFor %d Tage" % tage)
			return "\nName                  : %s\nRetainDeletedItemsFor : %d.00:00:00" % ["Hanna Hahn" if hahn else "(alle Postfächer)", tage]
		return "\nName           Alias     Database          ProhibitSendQuota\n----           -----     --------          -----------------\nKatrin Berg    k.berg    DEUP281DG046-db   49.5 GB\nHanna Hahn     h.hahn    DEUP281DG046-db   49.5 GB\nThomas Kaiser  t.kaiser  DEUP281DG046-db   49.5 GB\nSabine Lorenz  s.lorenz  DEUP281DG046-db   49.5 GB"
	if cmdlet == "set-mailbox":
		if not "-retaindeleteditemsfor" in al:
			return ""
		var idx := args.map(func(a): return str(a).to_lower()).find("-retaindeleteditemsfor")
		var wert := str(args[idx + 1]) if idx >= 0 and idx + 1 < args.size() else ""
		var tage := int(wert.split(".")[0])
		if tage > 30:
			return "Set-Mailbox : Der Wert für RetainDeletedItemsFor muss zwischen 00:00:00 und 30.00:00:00 liegen."
		if tage == 30:
			ret30 = true
			log_event("Set-Mailbox -RetainDeletedItemsFor 30")
		return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Hahn in Outlook nach „Vergleichsangebot“ suchen lassen", outlook])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func outlook() -> void:
	Game.add_time(60, "sicht")
	if alles_zurueck:
		last_line = "Frau Hahn: „Die Mail ist wieder da – aber auch Hunderte alte Newsletter und Spam. Das hatte ich alles weggeräumt!“"
	elif zurueck:
		last_line = "Frau Hahn: „Da ist sie, unter Gelöschte Elemente, mit dem PDF. Ich zieh sie gleich in den Ordner Krüger.“"
		if not test_ok:
			test_ok = true
			log_event("Frau Hahn: Mail mit Anhang wieder da")
	else:
		last_line = "Frau Hahn: „Nichts. Auch nicht unter Gelöschte Elemente, der ist ja leer.“"
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (wiederherstellbare Elemente, Aufbewahrung)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	if ret30:
		last_line = "Gut zu wissen: 30 Tage kann man Gelöschtes noch zurückholen, danach ist es endgültig weg. Das sag ich im Team."
	else:
		last_line = "Also nur zwei Wochen, danach ist es endgültig weg? Das ist knapp."
	log_event("Büroleitung informiert (Aufbewahrung gelöschter Elemente)")
	talk_customer()


func _behoben() -> bool:
	return zurueck and not alles_zurueck


func _ursache_bekannt() -> bool:
	return befund_items and asked.has("wann")


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_items:
		return "powershell Get-RecoverableItems -Identity h.hahn -SubjectContains \"Vergleich\""
	if not zurueck:
		return "powershell Restore-RecoverableItems -Identity h.hahn -SubjectContains \"Vergleich\""
	if not test_ok:
		return "Prüfen: Frau Hahn in Outlook suchen lassen (Gespräch)."
	if asked.has("aufbewahrung") and not ret30:
		return "powershell Get-Mailbox | Set-Mailbox -RetainDeletedItemsFor 30"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_items:
		return "Auch nach dem Leeren von „Gelöschte Elemente“ hält das Postfach Mails noch eine Weile in den wiederherstellbaren Elementen."
	return "Nur die eine Mail zurückholen (-SubjectContains oder -EntryID), nicht alles. Die Frist steht in RetainDeletedItemsFor."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"sicherung":
			return false
		"inst":
			return _behoben() and ret30
		"test1":
			return test_ok
		"kunde":
			return informed and ret30
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("test1", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = zurueck
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("aufbewahrung") and ret30 and doc.get("inst", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Mail „Vergleichsangebot Krüger“ wieder im Postfach"],
		[_behoben(), "Nur diese Mail wiederhergestellt, nicht alle gelöschten Elemente"],
		[test_ok, "Funktionstest: Frau Hahn sieht die Mail mit Anhang"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Löschdatum und Fundort belegt"],
		[asked.has("aufbewahrung") and ret30, "Nach Rückfrage Aufbewahrung auf 30 Tage verlängert"],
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
	var s := "Fragen: welche Mail (Betreff), wann gelöscht (vor 9 Tagen, innerhalb von 14), Aufbewahrung verlängern (ja, für alle). Nicht aufgeben. "
	s += "Admin-PC, cmd: powershell Connect-ExchangeOnline; Get-RecoverableItems -Identity h.hahn -SubjectContains \"Vergleich\"; "
	s += "Restore-RecoverableItems -Identity h.hahn -SubjectContains \"Vergleich\" (nur diese Mail, nicht alle %d). Frau Hahn sehen lassen. " % ANZAHL
	s += "Get-Mailbox | Set-Mailbox -RetainDeletedItemsFor 30. Ticket, Herrn Brückner informieren."
	return s
