class_name Fall441
extends FallAdmin
## Auftrag 4.41: „Versicherung verlangt: inaktive Konten sperren“ – Die Cyber-Versicherung der Kanzlei Berg verlangt
## vor der Verlängerung, dass Benutzerkonten ohne Anmeldung seit 90 Tagen deaktiviert sind. Inaktiv sind der
## Ex-Praktikant p.neumann, die ausgeschiedene h.winter (nie offboardet), m.sommer (Elternzeit bis März) und das
## Notfallkonto notfall.admin (Tresor, nie benutzt). Methode: im Admin-PC per cmd `powershell Search-ADAccount
## -AccountInactive -TimeSpan 90 -UsersOnly` auflisten, nachfragen, die drei Personenkonten deaktivieren
## (`Disable-ADAccount` oder dsa.msc), Notfallkonto bewusst aktiv lassen, Liste erneut abfragen. Fallen: Konten löschen
## (Fangfrage, Abzug), Notfallkonto deaktivieren, aktive Kolleginnen mitsperren. Fehlerbild: adm-inaktive-konten.
## Keine Koordinaten (Admin-PC von FallAdmin).

const NOTFALL := "notfall.admin"
const SOLL_AUS := ["p.neumann", "h.winter", "m.sommer"]
## Tage seit der letzten Anmeldung; -1 = nie angemeldet. Andere Konten: wenige Tage.
const LETZTE := {"p.neumann": 141, "h.winter": 212, "m.sommer": 128, NOTFALL: -1, "t.kaiser": 1, "adm.systemhaus": 0}

const FRAGEN_441 := [
	{"id": "was", "frage": "Was genau verlangt die Versicherung?",
		"antwort": "Alle Konten, die seit 90 Tagen nicht benutzt wurden, sollen gesperrt sein. Bis Freitag will der Makler eine Bestätigung.",
		"notiz": "Kriterium: 90 Tage ohne Anmeldung, Konten deaktivieren. Bestätigung bis Freitag."},
	{"id": "notfall", "frage": "Gibt es Konten, die absichtlich nie benutzt werden?",
		"antwort": "Ja, das Notfallkonto. Das Kennwort liegt versiegelt im Tresor – das muss im Ernstfall gehen!",
		"notiz": "notfall.admin bleibt aktiv (Ausnahme dokumentieren)."},
	{"id": "sommer", "frage": "Frau Sommer ist in Elternzeit – deaktivieren oder lassen?",
		"antwort": "Deaktivieren ist in Ordnung, aber bitte nicht löschen. Sie kommt im März zurück, dann schalten wir sie wieder frei.",
		"notiz": "m.sommer deaktivieren, nicht löschen (Rückkehr im März)."},
	# Fangfrage
	{"id": "loeschen", "falle": true, "frage": "Ich lösche die alten Konten gleich ganz, dann ist Ruhe.",
		"antwort": "Löschen? Und die Postfächer und Rechte von Frau Sommer? Bloß nicht.",
		"notiz": "Falle: Löschen ist endgültig (neue SID, Rechte weg). Deaktivieren reicht."},
]

const ZEILEN_441 := [
	{"id": "fa", "text": "Auftrag: Konten ohne Anmeldung seit 90 Tagen deaktivieren (Vorgabe Cyber-Versicherung)"},
	{"id": "befund", "text": "Befund Search-ADAccount: p.neumann, h.winter, m.sommer, notfall.admin seit über 90 Tagen inaktiv"},
	{"id": "geloescht", "text": "Inaktive Konten gelöscht"},
	{"id": "inst", "text": "p.neumann, h.winter, m.sommer deaktiviert; notfall.admin bewusst aktiv (Ausnahme Notfallkonto)"},
	{"id": "test1", "text": "Test: Search-ADAccount erneut – nur noch deaktivierte Konten und das Notfallkonto"},
	{"id": "kunde", "text": "Büroleitung informiert: Liste für den Makler, Ausnahme Notfallkonto begründet"},
]

var befund := false
var test_ok := false
var geloescht := false
var notfall_aus := false
var falsch_aus: Array = []


func _init() -> void:
	last_line = "Hallo, Brückner von der Kanzlei Berg. Unsere Cyber-Versicherung will, dass alte Konten gesperrt sind. Können Sie das machen?"


func auftrag_id() -> String:
	return "4.41"


func titel() -> String:
	return "Auftrag 4.41: „Versicherung verlangt: inaktive Konten sperren“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_441


func ticket_zeilen() -> Array:
	return ZEILEN_441


func ticket_nr() -> String:
	return "#20261223-441"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg. Die Cyber-Versicherung verlangt eine Kontenbereinigung.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	d.benutzer.append(Kundendomaene._b("Paul", "Neumann", "p.neumann", Kundendomaene.OU_MA, ["Alle Mitarbeiter"], "Praktikant (bis 31.07.)"))
	d.benutzer.append(Kundendomaene._b("Hanna", "Winter", "h.winter", Kundendomaene.OU_MA, ["Alle Mitarbeiter", "Sekretariat"], "Sekretariat"))
	d.benutzer.append(Kundendomaene._b("Mia", "Sommer", "m.sommer", Kundendomaene.OU_MA, ["Alle Mitarbeiter", "Buchhaltung"], "Buchhaltung"))
	d.benutzer.append(Kundendomaene._b("Notfall", "Admin", NOTFALL, "Users", ["Domänen-Admins"], "Notfallkonto, Kennwort im Tresor"))
	return d


func _tage(sam: String) -> int:
	if LETZTE.has(sam):
		return LETZTE[sam]
	return 1 + (sam.hash() % 9 + 9) % 9


func _datum(t: int) -> String:
	if t < 0:
		return ""
	var u := int(Time.get_unix_time_from_system()) - t * 86400
	var d := Time.get_date_dict_from_unix_time(u)
	return "%02d.%02d.%d 08:%02d:00" % [d["day"], d["month"], d["year"], (t * 7) % 60]


func _inaktiv(tage: int) -> Array:
	var r: Array = []
	for b in domaene.benutzer:
		var t := _tage(b["sam"])
		if t < 0 or t >= tage:
			r.append(b)
	return r


func _soll() -> bool:
	for s in SOLL_AUS:
		var b = domaene.finde(s)
		if b == null or b["aktiviert"]:
			return false
	return not notfall_aus and falsch_aus.is_empty() and not geloescht


## PowerShell-Cmdlets des AD-Moduls (Auszug) und dsquery user -inactive über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	if p == "dsquery" and args.size() >= 3 and str(args[0]).to_lower() == "user" and str(args[1]).to_lower() == "-inactive":
		Game.add_time(6, "netz")
		var s := ""
		for b in _inaktiv(int(str(args[2])) * 7):
			s += "\"CN=%s,%s,DC=kanzlei-berg,DC=local\"\n" % [b["anzeige"], "CN=Users" if b["ou"] == "Users" else "OU=" + b["ou"]]
		return s
	if p != "powershell" or args.is_empty():
		return null
	var cmdlet := str(args[0]).to_lower()
	var rest: Array = args.slice(1)
	Game.add_time(6, "netz")
	match cmdlet:
		"search-adaccount":
			return _search(rest)
		"disable-adaccount", "enable-adaccount":
			var sam := _wert(rest, "-identity")
			if sam == "" and not rest.is_empty():
				sam = str(rest[0])
			if domaene.finde(sam) == null:
				return "%s : Das Objekt mit der Identität \"%s\" wurde nicht gefunden unter: \"DC=kanzlei-berg,DC=local\"." % [args[0], sam]
			domaene.aktivieren(sam, cmdlet == "enable-adaccount")
			return ""
		"get-aduser":
			var sam := str(rest[0]) if not rest.is_empty() else ""
			var b = domaene.finde(sam)
			if b == null:
				return "Get-ADUser : Das Objekt mit der Identität \"%s\" wurde nicht gefunden." % sam
			var t := _tage(b["sam"])
			return "\nDistinguishedName : CN=%s,%s,DC=kanzlei-berg,DC=local\nEnabled           : %s\nLastLogonDate     : %s\nName              : %s\nSamAccountName    : %s\n" % [b["anzeige"],
				"CN=Users" if b["ou"] == "Users" else "OU=" + b["ou"], "True" if b["aktiviert"] else "False", _datum(t), b["anzeige"], b["sam"]]
		"remove-aduser":
			var sam := _wert(rest, "-identity")
			if sam == "" and not rest.is_empty():
				sam = str(rest[0])
			if domaene.finde(sam) == null:
				return "Remove-ADUser : Das Objekt wurde nicht gefunden."
			domaene.loeschen(sam)
			return ""
	return "%s : Die Benennung \"%s\" wurde nicht als Name eines Cmdlet erkannt." % [args[0], args[0]]


func _wert(rest: Array, name: String) -> String:
	for i in rest.size():
		if str(rest[i]).to_lower() == name and i + 1 < rest.size():
			return str(rest[i + 1])
	return ""


func _search(rest: Array) -> String:
	var hat_inaktiv := false
	for a in rest:
		if str(a).to_lower() == "-accountinactive":
			hat_inaktiv = true
	if not hat_inaktiv:
		return "Search-ADAccount : Der Parametersatz kann mit den angegebenen benannten Parametern nicht aufgelöst werden.\n(Beispiel: Search-ADAccount -AccountInactive -TimeSpan 90 -UsersOnly)"
	var ts := _wert(rest, "-timespan")
	if ts == "":
		return "Search-ADAccount : Fehlender Parameter -TimeSpan oder -DateTime."
	var tage := int(ts.get_slice(".", 0).get_slice(":", 0))
	if tage <= 0:
		return "Search-ADAccount : Der Wert \"%s\" kann nicht in den Typ \"System.TimeSpan\" konvertiert werden." % ts
	var liste := _inaktiv(tage)
	var s := "\nName                SamAccountName  LastLogonDate         Enabled\n----                --------------  -------------         -------\n"
	for b in liste:
		s += "%-19s %-15s %-21s %s\n" % [b["anzeige"], b["sam"], _datum(_tage(b["sam"])), "True" if b["aktiviert"] else "False"]
	if tage >= 90:
		if not befund and domaene.finde("p.neumann")["aktiviert"]:
			befund = true
			log_event("Search-ADAccount: p.neumann, h.winter, m.sommer, notfall.admin über %d Tage inaktiv" % tage)
		elif _soll() and not test_ok:
			test_ok = true
			log_event("Test: Search-ADAccount – nur deaktivierte Konten und das Notfallkonto")
	return s


func ad_geaendert(art: String, sam: String, _detail: String) -> void:
	test_ok = false
	if art == "Gelöscht" and not geloescht:
		geloescht = true
		malus.append([-15, "Konto %s gelöscht statt deaktiviert." % sam])
	if art == "Konto deaktiviert":
		if sam == NOTFALL and not notfall_aus:
			notfall_aus = true
			malus.append([-15, "Notfallkonto deaktiviert: Im Ernstfall kommt niemand mehr in die Domäne."])
		elif not sam in SOLL_AUS and sam != NOTFALL and not sam in falsch_aus:
			falsch_aus.append(sam)
			malus.append([-10, "Aktives Konto %s deaktiviert." % sam])
	if art == "Konto aktiviert":
		if sam == NOTFALL:
			notfall_aus = false
		falsch_aus.erase(sam)


func informieren_text() -> String:
	return "Büroleitung informieren (Liste für den Makler, Ausnahme Notfallkonto)"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Prima, die Liste schicke ich dem Makler. Und das Notfallkonto erkläre ich ihm – das ist ja Absicht."
	log_event("Büroleitung informiert (Liste, Ausnahme Notfallkonto)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund


func admin_ziel() -> String:
	if not befund:
		return "cmd: powershell Search-ADAccount -AccountInactive -TimeSpan 90 -UsersOnly"
	if not _soll():
		return "Personenkonten deaktivieren (Disable-ADAccount oder dsa.msc), Notfallkonto aktiv lassen."
	if not test_ok:
		return "Prüfen: Search-ADAccount erneut ausführen."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund:
		return "Search-ADAccount -AccountInactive listet Konten ohne Anmeldung im Zeitraum."
	if not _soll():
		return "Deaktivieren, nicht löschen. Ein Notfallkonto wird absichtlich nie benutzt – frag nach."
	return "Liste erneut abfragen: Enabled False bei allen Personenkonten?"


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"geloescht":
			return geloescht
		"inst":
			return _soll()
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
	var bronze: bool = not domaene.finde("p.neumann")["aktiviert"] and not domaene.finde("h.winter")["aktiviert"] and not geloescht
	var silver: bool = bronze and _soll() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund and asked.has("notfall") and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Ausgeschiedene (p.neumann, h.winter) deaktiviert, nichts gelöscht"],
		[_soll(), "Auch m.sommer deaktiviert, Notfallkonto aktiv, sonst niemand gesperrt"],
		[test_ok, "Funktionstest: Search-ADAccount nach der Änderung"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Änderung und Test dokumentiert, keine falschen Angaben"],
		[befund and asked.has("notfall") and doc.get("befund", false), "Sonderleistung: Liste belegt, Notfallkonto erfragt"],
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
	var s := "Fragen: was genau (90 Tage), gibt es absichtlich unbenutzte Konten (Notfallkonto), Elternzeit (deaktivieren, nicht löschen). "
	s += "Admin-PC, cmd: powershell Search-ADAccount -AccountInactive -TimeSpan 90 -UsersOnly – p.neumann, h.winter, m.sommer, notfall.admin. "
	s += "Disable-ADAccount -Identity für die drei Personenkonten (oder dsa.msc), notfall.admin bleibt aktiv. Liste erneut abfragen, Ticket, Büroleitung informieren."
	return s
