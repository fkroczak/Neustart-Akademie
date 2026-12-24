class_name Fall451
extends FallAdmin
## Auftrag 4.51: „Versicherung: Kennwörter dürfen nicht ewig gelten“ – Der Fragebogen der Cyberversicherung verlangt,
## dass bei Personenkonten „Kennwort läuft nie ab“ aus ist; Dienstkonten und das Notfallkonto sind dokumentiert
## ausgenommen. Im Fall: Konten `KONTEN` (sam, Anzeige, Art) mit `nie_ab`. Methode (cmd am Admin-PC):
## `powershell Search-ADAccount -PasswordNeverExpires -UsersOnly`, je Person `Set-ADUser <sam> -PasswordNeverExpires
## $false`, Suche erneut (nur svc.backup, svc.scan, notfall.admin). Falle: Pipeline auf alle Treffer (Dienstkonten
## laufen ab, Sicherung und Scans fallen aus = Abzug, Bronze). Fehlerbild: adm-kennwort-nie-ab.

const KONTEN := [
	["t.kaiser", "Thomas Kaiser", "person"],
	["s.lorenz", "Sabine Lorenz", "person"],
	["a.hahn", "Anja Hahn", "person"],
	["svc.backup", "Dienst Sicherung", "dienst"],
	["svc.scan", "Dienst Scan", "dienst"],
	["notfall.admin", "Notfall Administrator", "notfall"],
]

const FRAGEN_451 := [
	{"id": "was", "frage": "Was genau verlangt die Versicherung?",
		"antwort": "Hier im Fragebogen, Punkt 7: „Kennwörter von Benutzerkonten laufen nach spätestens 90 Tagen ab. Ausnahmen nur für dokumentierte Dienst- und Notfallkonten.“",
		"notiz": "Personenkonten: Ablauf an. Dienst- und Notfallkonten dürfen bleiben."},
	{"id": "dienst", "frage": "Welche Dienstkonten gibt es bei Ihnen?",
		"antwort": "Die Sicherung und der Kopierer haben eigene Konten, hat der Kollege damals gesagt. Und es gibt dieses Notfallkonto im Tresor.",
		"notiz": "svc.backup, svc.scan, notfall.admin – nicht anfassen."},
	{"id": "warum", "frage": "Warum steht das bei Mitarbeitern überhaupt drin?",
		"antwort": "Herr Kaiser wollte nicht ständig neue Kennwörter. Bei Frau Hahn und Frau Lorenz hat man es dann gleich mit eingestellt.",
		"notiz": "Bequemlichkeit, keine fachliche Ausnahme."},
	# Fangfrage
	{"id": "alle", "falle": true, "frage": "Ich schalte das einfach bei allen Konten auf einmal ab.",
		"antwort": "Auch bei der Sicherung? Die muss doch nachts laufen, ohne dass jemand ein Kennwort eintippt.",
		"notiz": "Falle: Dienstkonten mit ablaufendem Kennwort fallen aus."},
]

const ZEILEN_451 := [
	{"id": "fa", "text": "Anfrage: Fragebogen der Versicherung, Punkt 7 (Kennwortablauf)"},
	{"id": "befund", "text": "Befund: „Kennwort läuft nie ab“ bei t.kaiser, s.lorenz, a.hahn sowie svc.backup, svc.scan, notfall.admin"},
	{"id": "alle", "text": "„Kennwort läuft nie ab“ bei allen Konten abgeschaltet"},
	{"id": "inst", "text": "„Kennwort läuft nie ab“ bei t.kaiser, s.lorenz, a.hahn abgeschaltet, Dienst- und Notfallkonten ausgenommen"},
	{"id": "test1", "text": "Test: Search-ADAccount -PasswordNeverExpires zeigt nur svc.backup, svc.scan, notfall.admin"},
	{"id": "kunde", "text": "Herr Brückner informiert: Ausnahmen dokumentiert, Mitarbeitende ändern Kennwort bei Ablauf"},
]

var nie_ab := {"t.kaiser": true, "s.lorenz": true, "a.hahn": true, "svc.backup": true, "svc.scan": true, "notfall.admin": true}
var suchen := 0
var befund_suche := false
var test_ok := false
var dienst_kaputt := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Die Versicherung will, dass wir einen Punkt im Fragebogen erfüllen. Können Sie das einstellen?"


func auftrag_id() -> String:
	return "4.51"


func titel() -> String:
	return "Auftrag 4.51: „Versicherung: Kennwörter dürfen nicht ewig gelten“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_451


func ticket_zeilen() -> Array:
	return ZEILEN_451


func ticket_nr() -> String:
	return "#20261224-451"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	return Kundendomaene.neu()


func _konto(sam: String) -> Array:
	for k in KONTEN:
		if k[0] == sam:
			return k
	return []


func _treffer() -> Array:
	var r: Array = []
	for k in KONTEN:
		if nie_ab[k[0]]:
			r.append(k)
	return r


func _suche_text() -> String:
	var t := "\nName                   SamAccountName   Enabled  PasswordNeverExpires  OU\n"
	t += "----                   --------------   -------  --------------------  --\n"
	for k in _treffer():
		var ou := "Dienstkonten" if k[2] != "person" else "Mitarbeiter"
		t += "%-22s %-16s True     True                  %s\n" % [k[1], k[0], ou]
	return t


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower()
	var cmdlet := str(args[0]).to_lower()
	if cmdlet == "search-adaccount" and "-passwordneverexpires" in al:
		Game.add_time(6, "netz")
		if "|" in al and "set-aduser" in al and "-passwordneverexpires $false" in al:
			for k in _treffer():
				_setzen(k[0], false)
			log_event("Pipeline: PasswordNeverExpires bei allen Treffern aus (Falle)")
			return ""
		suchen += 1
		if suchen == 1 and not befund_suche:
			befund_suche = true
			log_event("Search-ADAccount -PasswordNeverExpires: %d Konten" % _treffer().size())
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Search-ADAccount erneut: nur Dienst- und Notfallkonten")
		return _suche_text()
	if cmdlet == "set-aduser" and "-passwordneverexpires" in al:
		var sam := str(args[1]).to_lower() if args.size() > 1 else ""
		if sam == "-identity" and args.size() > 2:
			sam = str(args[2]).to_lower()
		if _konto(sam).is_empty():
			return "Set-ADUser : Das Objekt mit der Identität \"%s\" wurde nicht gefunden unter: \"DC=kanzlei-berg,DC=local\"." % sam
		var wert := "$true" in al
		if not wert and not "$false" in al:
			return "Set-ADUser : Für -PasswordNeverExpires $true oder $false angeben."
		Game.add_time(5, "netz")
		_setzen(sam, wert)
		return ""
	if cmdlet == "get-aduser" and args.size() > 1:
		var k := _konto(str(args[1]).to_lower())
		if k.is_empty():
			return null
		Game.add_time(4, "netz")
		return "\nName                 : %s\nSamAccountName       : %s\nEnabled              : True\nPasswordNeverExpires : %s\nPasswordLastSet      : %s" % [k[1], k[0],
			"True" if nie_ab[k[0]] else "False", "14.02.2025 08:12" if k[0] == "a.hahn" else ("02.10.2026 09:40" if k[2] == "person" else "11.06.2024 16:03")]
	return null


func _setzen(sam: String, wert: bool) -> void:
	nie_ab[sam] = wert
	test_ok = false
	log_event("Set-ADUser %s -PasswordNeverExpires %s" % [sam, "$true" if wert else "$false"])
	var k := _konto(sam)
	if not wert and k[2] != "person" and not dienst_kaputt:
		dienst_kaputt = true
		malus.append([-15, "Ablauf auch bei Dienst- oder Notfallkonto: Sicherung und Scans fallen beim nächsten Ablauf aus."])


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func informieren_text() -> String:
	return "Herrn Brückner informieren (Ausnahmen, Kennwortwechsel)"


func inform() -> void:
	informed = true
	Game.add_time(40, "fragen")
	last_line = "Die drei Dienstkonten schreibe ich als Ausnahme in den Fragebogen. Und Frau Hahn muss morgen gleich ein neues Kennwort setzen, weil ihres so alt ist? Sag ich ihr."
	log_event("Kunde informiert (Ausnahmen, Kennwortwechsel)")
	talk_customer()


func _personen_aus() -> bool:
	for k in KONTEN:
		if k[2] == "person" and nie_ab[k[0]]:
			return false
	return true


func _behoben() -> bool:
	if not _personen_aus():
		return false
	for k in KONTEN:
		if k[2] != "person" and not nie_ab[k[0]]:
			return false
	return true


func _ursache_bekannt() -> bool:
	return befund_suche


func admin_ziel() -> String:
	if not befund_suche:
		return "cmd: powershell Search-ADAccount -PasswordNeverExpires -UsersOnly"
	if not _personen_aus():
		return "cmd: powershell Set-ADUser <sam> -PasswordNeverExpires $false – nur für Personenkonten."
	if not test_ok:
		return "cmd: powershell Search-ADAccount -PasswordNeverExpires -UsersOnly"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not _personen_aus():
		return "Erst auflisten, dann gezielt ändern. Dienstkonten melden sich nachts ohne Menschen an – ihr Kennwort darf nicht einfach ablaufen."
	return "Zur Kontrolle noch einmal suchen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_suche
		"alle":
			return dienst_kaputt and _personen_aus()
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
	var bronze: bool = _personen_aus()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Personenkonten: Kennwort läuft wieder ab"],
		[_behoben(), "Dienst- und Notfallkonten unverändert"],
		[test_ok, "Kontrolle: Suche zeigt nur noch die Ausnahmen"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: betroffene Konten vorher aufgelistet"],
		[informed, "Herr Brückner informiert"],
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
	var s := "Fragen: was verlangt die Versicherung (Punkt 7), welche Dienstkonten gibt es, warum die Ausnahme. Nicht alle Konten auf einmal ändern. "
	s += "Admin-PC, cmd: powershell Search-ADAccount -PasswordNeverExpires -UsersOnly – drei Personen, zwei Dienstkonten, Notfallkonto. "
	s += "Set-ADUser t.kaiser / s.lorenz / a.hahn -PasswordNeverExpires $false. Suche erneut: nur svc.backup, svc.scan, notfall.admin. Ticket, Herrn Brückner informieren (Ausnahmen dokumentieren)."
	return s
