class_name Fall474
extends FallAdmin
## Auftrag 4.74: „Terminplanung zeigt bei allen nur ‚Keine Informationen‘“ – Seit der Umstellung auf Wolke 365 sieht in der
## Kanzlei Berg niemand mehr, wann die Kollegen frei sind. Das Migrationswerkzeug hat bei allen Postfächern die
## Kalenderberechtigung für „Standard“ (Default) auf None gesetzt. Frau Roth (m.roth) hat ein englisches Postfach: ihr
## Kalenderordner heißt „Calendar“, bei allen anderen „Kalender“.
## Methode: `powershell Connect-ExchangeOnline`, `Get-MailboxFolderPermission -Identity s.lorenz:\Kalender` (Default None),
## `Set-MailboxFolderPermission -Identity …:\Kalender -User Default -AccessRights AvailabilityOnly` einzeln oder für alle
## per `Get-Mailbox | ForEach-Object { Set-MailboxFolderPermission -Identity "$($_.Alias):\Kalender" … }` – bei m.roth
## scheitert das am Ordnernamen, dort `m.roth:\Calendar`; Test im Gespräch (Terminplanung). Falle: Reviewer (alle lesen
## Mandantentermine, Bronze, −15); LimitedDetails zeigt Betreffs (−5, kein Gold). `Add-MailboxFolderPermission` für Default
## scheitert (Eintrag existiert). Fehlerbild: adm-kalender-standard.

const ALLE := ["k.berg", "t.kaiser", "s.lorenz", "h.hahn", "o.aydin", "m.roth"]
const STUFEN := ["none", "availabilityonly", "limiteddetails", "reviewer"]
const ANZEIGE := {"none": "{None}", "availabilityonly": "{AvailabilityOnly}", "limiteddetails": "{LimitedDetails}", "reviewer": "{Reviewer}"}

const FRAGEN_474 := [
	{"id": "was", "frage": "Was genau sehen Sie in der Terminplanung?",
		"antwort": "Bei allen nur so eine Schraffur: „Keine Informationen“. Früher sah man, wann jemand gebucht ist.",
		"notiz": "Verfügbarkeit bei allen unsichtbar."},
	{"id": "umfang", "frage": "Was sollen die Kollegen sehen dürfen – nur frei/gebucht oder auch den Betreff?",
		"antwort": "Nur frei oder gebucht! In den Betreffs stehen Mandantennamen. Das darf nicht jeder lesen.",
		"notiz": "Nur Verfügbarkeit (AvailabilityOnly), keine Details."},
	{"id": "wer", "frage": "Betrifft das alle Postfächer, auch die neuen?",
		"antwort": "Alle sechs, auch Frau Roth – die ist ja neu. Die hat übrigens noch alles auf Englisch, falls das wichtig ist.",
		"notiz": "Sechs Postfächer, m.roth englisch."},
	# Fangfrage
	{"id": "freigeben", "falle": true, "frage": "Dann soll eben jeder seinen Kalender selbst für alle freigeben.",
		"antwort": "Sechs Leute, die das alle richtig machen? Dann stehen morgen bei Dr. Berg die Mandantentermine offen.",
		"notiz": "Falle: uneinheitlich und fehleranfällig."},
]

const ZEILEN_474 := [
	{"id": "fa", "text": "Auftrag: Verfügbarkeit der Kollegen in der Terminplanung nicht sichtbar"},
	{"id": "befund", "text": "Befund: Kalenderberechtigung „Default“ nach der Migration bei allen Postfächern None"},
	{"id": "rev", "text": "Kalender aller Postfächer für alle mit Prüfer-Rechten (Reviewer) freigegeben"},
	{"id": "inst", "text": "Default auf AvailabilityOnly in allen sechs Kalendern, bei m.roth im Ordner Calendar"},
	{"id": "test1", "text": "Test: Terminplanung zeigt bei allen frei/gebucht, keine Betreffs"},
	{"id": "kunde", "text": "Herr Brückner informiert: nur Verfügbarkeit sichtbar"},
]

var verbunden := false
var rechte := {}
var befund_perm := false
var befund_roth := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Seit der Umstellung sieht keiner mehr, wann die anderen Zeit haben. Termine planen ist ein Ratespiel."
	for b in ALLE:
		rechte[b] = "none"


func auftrag_id() -> String:
	return "4.74"


func titel() -> String:
	return "Auftrag 4.74: „Terminplanung zeigt bei allen nur ‚Keine Informationen‘“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_474


func ticket_zeilen() -> Array:
	return ZEILEN_474


func ticket_nr() -> String:
	return "#20261225-474"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func _ordner(b: String) -> String:
	return "calendar" if b == "m.roth" else "kalender"


func _stufe(al: String) -> String:
	var i := al.find("-accessrights")
	if i < 0:
		return ""
	var rest := al.substr(i + 13).strip_edges()
	var w := rest.split(" ")[0].replace("}", "").replace(")", "")
	return w if w in STUFEN else ""


## Liefert [Postfach, Ordner] aus -Identity name:\ordner oder [] .
func _identitaet(al: String) -> Array:
	var i := al.find("-identity")
	if i < 0:
		return []
	var rest := al.substr(i + 9).strip_edges().replace("'", "")
	var w := rest.split(" ")[0]
	var teile := w.split(":\\")
	if teile.size() != 2:
		return []
	return [teile[0], teile[1]]


func _setzen(b: String, ordner: String, stufe: String) -> String:
	if not b in ALLE:
		return "Set-MailboxFolderPermission : Das Postfach \"%s\" wurde nicht gefunden." % b
	if ordner != _ordner(b):
		if b == "m.roth" and not befund_roth:
			befund_roth = true
			log_event("m.roth: Ordner Kalender nicht gefunden")
		return "Set-MailboxFolderPermission : Der Ordner \"%s:\\%s\" wurde nicht gefunden." % [b, ordner.capitalize()]
	rechte[b] = stufe
	test_ok = false
	return ""


func _falle(stufe: String) -> void:
	if stufe == "reviewer" and not malus.any(func(m): return "Prüfer" in m[1]):
		malus.append([-15, "Prüfer-Rechte für alle – jeder liest die Mandantentermine."])
		log_event("Default Reviewer (Falle)")
	elif stufe == "limiteddetails" and not malus.any(func(m): return "Betreff" in m[1]):
		malus.append([-5, "LimitedDetails – Betreff und Ort sind für alle sichtbar."])
		log_event("Default LimitedDetails")


## Exchange-Online-Cmdlets für Kalenderberechtigungen über cmd (powershell …).
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower().replace("\"", "")
	var cmdlet := str(args[0]).to_lower()
	var schleife := cmdlet == "get-mailbox" and "set-mailboxfolderpermission" in al
	if schleife:
		cmdlet = "set-mailboxfolderpermission"
	if not cmdlet in ["connect-exchangeonline", "disconnect-exchangeonline", "get-mailboxfolderpermission", "set-mailboxfolderpermission", "add-mailboxfolderpermission", "get-mailbox"]:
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
		return "\nName        Alias      RecipientTypeDetails\n----        -----      --------------------\n" + "\n".join(PackedStringArray(ALLE.map(func(b): return "%-11s %-10s UserMailbox" % [b, b])))
	if cmdlet == "add-mailboxfolderpermission":
		return "Add-MailboxFolderPermission : An existing permission entry was found for user: Default. (Für Default Set-MailboxFolderPermission verwenden.)"
	if cmdlet == "get-mailboxfolderpermission":
		var id := _identitaet(al)
		if id.is_empty() or not str(id[0]) in ALLE:
			return "Get-MailboxFolderPermission : -Identity Postfach:\\Kalender angeben."
		var b: String = id[0]
		if str(id[1]) != _ordner(b):
			if b == "m.roth" and not befund_roth:
				befund_roth = true
				log_event("m.roth: Ordner Kalender nicht gefunden")
			return "Get-MailboxFolderPermission : Der Ordner \"%s:\\%s\" wurde nicht gefunden." % [b, str(id[1]).capitalize()]
		if not befund_perm and rechte[b] == "none":
			befund_perm = true
			log_event("Get-MailboxFolderPermission: Default None")
		return "\nFolderName   User        AccessRights\n----------   ----        ------------\n%s     Standard    %s\n%s     Anonym      {None}\n%s     %s   {Owner}" % [_ordner(b).capitalize(), ANZEIGE[rechte[b]], _ordner(b).capitalize(), _ordner(b).capitalize(), b]
	# set-mailboxfolderpermission
	if not "-user default" in al and not "-user standard" in al:
		return "Set-MailboxFolderPermission : -User Default angeben (gilt für alle Benutzer der Organisation)."
	var stufe := _stufe(al)
	if stufe == "":
		return "Set-MailboxFolderPermission : -AccessRights ungültig (z. B. AvailabilityOnly, LimitedDetails, Reviewer)."
	Game.add_time(8, "netz")
	if schleife:
		var ordner := "calendar" if ":\\calendar" in al else "kalender"
		var fehler := ""
		for b in ALLE:
			var r := _setzen(b, ordner, stufe)
			if r != "":
				fehler += r + "\n"
		_falle(stufe)
		log_event("Schleife: Default %s (%s)" % [stufe, ordner])
		return fehler
	var id2 := _identitaet(al)
	if id2.is_empty():
		return "Set-MailboxFolderPermission : -Identity Postfach:\\Kalender angeben."
	var r2 := _setzen(str(id2[0]), str(id2[1]), stufe)
	if r2 == "":
		_falle(stufe)
		log_event("%s: Default %s" % [id2[0], stufe])
	return r2


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Lorenz eine Besprechung mit allen planen lassen (Terminplanung)", terminplanung])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func terminplanung() -> void:
	Game.add_time(60, "sicht")
	var ohne: Array = ALLE.filter(func(b): return rechte[b] == "none")
	var details: Array = ALLE.filter(func(b): return rechte[b] in ["limiteddetails", "reviewer"])
	if not ohne.is_empty():
		last_line = "Terminplanung: bei %s nur „Keine Informationen“." % ", ".join(PackedStringArray(ohne))
	elif not details.is_empty():
		last_line = "Alle Zeiten sichtbar – aber bei %s stehen auch Betreffs wie „Mandant Kühn, Scheidung“. Das soll so nicht sein!" % ", ".join(PackedStringArray(details))
	else:
		last_line = "Frau Lorenz: „Alle sechs mit Frei/Gebucht, keine Betreffs. Donnerstag 10 Uhr passt allen.“"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Terminplanung: alle frei/gebucht")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (nur Verfügbarkeit sichtbar)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Frei oder gebucht, mehr nicht – genau so. Danke, das spart uns täglich eine Rundmail."
	log_event("Büroleitung informiert (Kalender)")
	talk_customer()


func _behoben() -> bool:
	return ALLE.all(func(b): return rechte[b] == "availabilityonly")


func _sichtbar() -> bool:
	return ALLE.all(func(b): return rechte[b] != "none")


func _ursache_bekannt() -> bool:
	return befund_perm and befund_roth


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_perm:
		return "powershell Get-MailboxFolderPermission -Identity s.lorenz:\\Kalender"
	if not _behoben():
		return "powershell Set-MailboxFolderPermission -Identity …:\\Kalender -User Default -AccessRights AvailabilityOnly (alle sechs)"
	if not test_ok:
		return "Gespräch: Terminplanung testen"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_roth:
		return "Get-Mailbox | ForEach-Object { … \"$($_.Alias):\\Kalender\" … } erledigt alle auf einmal. Achtung: Ein englisches Postfach hat den Ordner „Calendar“."
	return "Bei m.roth heißt der Ordner Calendar: -Identity m.roth:\\Calendar."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"rev":
			return ALLE.all(func(b): return rechte[b] == "reviewer")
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
	var bronze: bool = _sichtbar()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("umfang") and not malus.any(func(m): return "Betreff" in m[1]) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Verfügbarkeit bei allen sichtbar"],
		[_behoben(), "Default AvailabilityOnly in allen sechs Kalendern"],
		[test_ok, "Funktionstest: Terminplanung"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Default None und Ordnername Calendar bei m.roth belegt"],
		[asked.has("umfang"), "Umfang der Freigabe mit der Kanzlei geklärt"],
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
	var s := "Fragen: was sieht man (Keine Informationen), Umfang (nur frei/gebucht), wer (alle sechs, m.roth englisch). Nicht jeden selbst freigeben lassen. "
	s += "cmd: powershell Connect-ExchangeOnline; Get-MailboxFolderPermission -Identity s.lorenz:\\Kalender (Default None). "
	s += "Get-Mailbox | ForEach-Object { Set-MailboxFolderPermission -Identity \"$($_.Alias):\\Kalender\" -User Default -AccessRights AvailabilityOnly } – m.roth scheitert, "
	s += "dann -Identity m.roth:\\Calendar. Kein Reviewer. Terminplanung testen, Ticket, Herrn Brückner informieren."
	return s
