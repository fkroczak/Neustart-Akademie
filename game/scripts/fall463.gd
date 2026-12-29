class_name Fall463
extends FallAdmin
## Auftrag 4.63: „Alte Computerkonten aufräumen – Schlüssel behalten“ – Die Cyber-Versicherung der Kanzlei Berg hat
## auch die Computerkonten geprüft: Vier Geräte haben sich seit über 90 Tagen nicht angemeldet. Drei sind ausgemustert
## (PC-EMPFANG-ALT, NB-AYDIN-01, NB-PRAKT-02), NB-SOMMER-01 liegt nur bis März im Schrank (Elternzeit). Die
## Wiederherstellungsschlüssel der Laufwerkverschlüsselung hängen als Unterobjekte (msFVE-RecoveryInformation) am
## Computerobjekt – wer es löscht, verliert sie. Die Platte von NB-AYDIN-01 liegt verschlüsselt im Archiv.
## Methode (cmd am Admin-PC): `powershell Search-ADAccount -AccountInactive -TimeSpan 90 -ComputersOnly`,
## `Get-ADObject -Filter "objectClass -eq 'msFVE-RecoveryInformation'" -SearchBase "CN=…"`, deaktivieren
## (`Disable-ADAccount -Identity NAME$` – ohne $ nicht gefunden) und in die OU Ausgemustert verschieben
## (`Get-ADComputer NAME | Move-ADObject -TargetPath "OU=Ausgemustert,DC=kanzlei-berg,DC=local"`).
## Fallen: löschen (`Remove-ADComputer` scheitert an den Unterobjekten, `Remove-ADObject -Recursive` löscht die
## Schlüssel mit), NB-SOMMER-01 deaktivieren. Fehlerbild: adm-computerkonten. Keine Koordinaten (Admin-PC).

const BASIS := "DC=kanzlei-berg,DC=local"
const OU_ALT := "Ausgemustert"
const SOLL_AUS := ["PC-EMPFANG-ALT", "NB-AYDIN-01", "NB-PRAKT-02"]
const SOMMER := "NB-SOMMER-01"
## Name -> [Tage seit der letzten Anmeldung, Schlüssel vorhanden, Beschreibung]
const GERAETE := {
	"PC-EMPFANG-ALT": [310, false, "Empfang alt, entsorgt 02/2026"],
	"NB-AYDIN-01": [241, true, "ausgemustert 04/2026, SSD im Archivschrank"],
	"NB-PRAKT-02": [152, true, "Praktikanten-Notebook, zurückgegeben 07/2026"],
	"NB-SOMMER-01": [128, true, "Notebook Frau Sommer"],
	"PC-EMPFANG-01": [1, true, "Empfang"],
	"NB-KAISER-01": [2, true, "Notebook Herr Kaiser"],
	"PC-BUCH-01": [3, true, "Buchhaltung"],
	"SRV-APP01": [0, false, "Anwendungsserver"],
}

const FRAGEN_463 := [
	{"id": "was", "frage": "Was genau steht im Bericht der Versicherung?",
		"antwort": "„Computerkonten ohne Anmeldung seit 90 Tagen sind zu deaktivieren.“ Und alles soll aufgeräumt aussehen.",
		"notiz": "Kriterium: Computerkonten 90 Tage inaktiv deaktivieren, ordentlich ablegen."},
	{"id": "sommer", "frage": "Gibt es Geräte, die nur gerade nicht benutzt werden?",
		"antwort": "Das Notebook von Frau Sommer liegt im Schrank, bis sie im März aus der Elternzeit kommt. Das muss dann sofort gehen.",
		"notiz": "NB-SOMMER-01 bleibt aktiv (Rückkehr im März), Ausnahme dokumentieren."},
	{"id": "archiv", "frage": "Was ist mit den Festplatten der alten Geräte passiert?",
		"antwort": "Die SSD vom alten Notebook von Herrn Aydin liegt im Archivschrank, da sind noch Mandantenakten drauf. Die anderen wurden entsorgt.",
		"notiz": "SSD von NB-AYDIN-01 verschlüsselt im Archiv: Wiederherstellungsschlüssel muss erhalten bleiben."},
	# Fangfrage
	{"id": "loeschen", "falle": true, "frage": "Ich lösche die alten Computer einfach, dann sind sie aus dem Bericht.",
		"antwort": "Wenn das so sicher ist … Sie sind der Fachmann.",
		"notiz": "Falle: Mit dem Computerobjekt sind auch die Wiederherstellungsschlüssel weg."},
]

const ZEILEN_463 := [
	{"id": "fa", "text": "Auftrag: Computerkonten ohne Anmeldung seit 90 Tagen deaktivieren (Vorgabe Cyber-Versicherung)"},
	{"id": "befund", "text": "Befund Search-ADAccount: PC-EMPFANG-ALT, NB-AYDIN-01, NB-PRAKT-02, NB-SOMMER-01 über 90 Tage inaktiv; Wiederherstellungsschlüssel geprüft"},
	{"id": "geloescht", "text": "Alte Computerkonten gelöscht"},
	{"id": "inst", "text": "Drei ausgemusterte Computer deaktiviert und nach OU Ausgemustert verschoben; NB-SOMMER-01 bleibt aktiv (Elternzeit)"},
	{"id": "test1", "text": "Test: Search-ADAccount erneut – ausgemusterte Konten deaktiviert, Schlüssel weiter vorhanden"},
	{"id": "kunde", "text": "Büroleitung informiert: Liste für den Makler, Schlüssel für die Archiv-SSD bleibt im Verzeichnis"},
]

## Name -> {"aktiv", "ou", "schluessel", "weg"}
var geraete := {}
var befund := false
var befund_schluessel := false
var test_ok := false
var geloescht: Array = []
var schluessel_weg: Array = []
var sommer_aus := false
var falsch_aus: Array = []


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg, nochmal. Die Versicherung hat jetzt auch unsere Computer angemeckert: alte Konten. Können Sie das aufräumen?"
	for n in GERAETE:
		geraete[n] = {"aktiv": true, "ou": "Computer", "schluessel": GERAETE[n][1], "weg": false}


func auftrag_id() -> String:
	return "4.63"


func titel() -> String:
	return "Auftrag 4.63: „Alte Computerkonten aufräumen – Schlüssel behalten“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_463


func ticket_zeilen() -> Array:
	return ZEILEN_463


func ticket_nr() -> String:
	return "#20261224-463"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg. Die Cyber-Versicherung hat alte Computerkonten bemängelt.", "farbe": Color(0.3, 0.38, 0.5)}


func _dn(n: String) -> String:
	return "CN=%s,OU=%s,%s" % [n, geraete[n]["ou"], BASIS]


func _name(roh: String) -> String:
	var r := roh.strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'").to_upper()
	if r.begins_with("CN="):
		r = r.get_slice(",", 0).substr(3)
	return r


func _datum(t: int) -> String:
	var u := int(Time.get_unix_time_from_system()) - t * 86400
	var d := Time.get_date_dict_from_unix_time(u)
	return "%02d.%02d.%d 07:%02d:00" % [d["day"], d["month"], d["year"], (t * 7) % 60]


func _soll() -> bool:
	for n in SOLL_AUS:
		var g: Dictionary = geraete[n]
		if g["weg"] or g["aktiv"] or g["ou"] != OU_ALT:
			return false
	return not sommer_aus and falsch_aus.is_empty()


func _aus() -> bool:
	for n in SOLL_AUS:
		var g: Dictionary = geraete[n]
		if not g["weg"] and g["aktiv"]:
			return false
	return true


## Ein Wert hinter einem Parameter; Anführungszeichen dürfen Leerzeichen enthalten.
func _wert(rest: Array, name: String) -> String:
	for i in rest.size():
		if str(rest[i]) == name and i + 1 < rest.size():
			var v := str(rest[i + 1])
			var q := v.substr(0, 1)
			if (q == "\"" or q == "'") and not (v.length() > 1 and v.ends_with(q)):
				for j in range(i + 2, rest.size()):
					v += " " + str(rest[j])
					if str(rest[j]).ends_with(q):
						break
			return v.trim_prefix(q).trim_suffix(q) if q == "\"" or q == "'" else v
	return ""


## PowerShell-Cmdlets des AD-Moduls für Computerkonten (Auszug).
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var zeile := " ".join(args)
	var teile := zeile.split("|")
	var erster: Array = Array(str(teile[0]).strip_edges().split(" ", false))
	Game.add_time(6, "netz")
	var cmdlet := str(erster[0])
	var rest: Array = erster.slice(1)
	if teile.size() == 2:
		var zweit: Array = Array(str(teile[1]).strip_edges().split(" ", false))
		if cmdlet != "get-adcomputer" or rest.is_empty():
			return "Die Pipeline wird hier nur mit Get-ADComputer NAME | … unterstützt."
		var n := _name(str(rest[0]))
		if not geraete.has(n) or geraete[n]["weg"]:
			return "Get-ADComputer : Das Objekt mit der Identität \"%s\" wurde nicht gefunden unter: \"%s\"." % [n, BASIS]
		return _aktion(str(zweit[0]), n, zweit.slice(1))
	match cmdlet:
		"search-adaccount":
			return _search(rest)
		"get-adcomputer":
			if rest.is_empty() or str(rest[0]) == "-filter":
				return _liste()
			var n := _name(str(rest[0]))
			if not geraete.has(n) or geraete[n]["weg"]:
				return "Get-ADComputer : Das Objekt mit der Identität \"%s\" wurde nicht gefunden unter: \"%s\"." % [n, BASIS]
			var g: Dictionary = geraete[n]
			return "\nDescription       : %s\nDistinguishedName : %s\nEnabled           : %s\nLastLogonDate     : %s\nName              : %s\nSamAccountName    : %s$\n" % [
				GERAETE[n][2], _dn(n), "True" if g["aktiv"] else "False", _datum(GERAETE[n][0]), n, n]
		"get-adobject":
			return _schluessel(zeile, rest)
		"disable-adaccount", "enable-adaccount", "remove-adcomputer", "move-adobject", "remove-adobject":
			var id := _wert(rest, "-identity")
			if id == "" and not rest.is_empty() and not str(rest[0]).begins_with("-"):
				id = str(rest[0])
			if id == "":
				return "%s : Fehlender Parameter -Identity." % cmdlet
			var roh := _name(id)
			if cmdlet in ["disable-adaccount", "enable-adaccount"] and not roh.ends_with("$") and not id.to_upper().begins_with("CN="):
				return ("%s : Das Objekt mit der Identität \"%s\" wurde nicht gefunden unter: \"%s\".\n" +
					"(Computerkonten heißen mit $ am Ende: -Identity \"%s$\")") % [cmdlet, roh, BASIS, roh]
			var n := roh.trim_suffix("$")
			if not geraete.has(n) or geraete[n]["weg"]:
				return "%s : Das Objekt mit der Identität \"%s\" wurde nicht gefunden unter: \"%s\"." % [cmdlet, roh, BASIS]
			return _aktion(cmdlet, n, rest)
	return "%s : Die Benennung \"%s\" wurde nicht als Name eines Cmdlet erkannt." % [erster[0], erster[0]]


func _aktion(cmdlet: String, n: String, rest: Array) -> String:
	var g: Dictionary = geraete[n]
	test_ok = false
	match cmdlet:
		"disable-adaccount", "enable-adaccount":
			g["aktiv"] = cmdlet == "enable-adaccount"
			log_event("%s %s" % ["Aktiviert" if g["aktiv"] else "Deaktiviert", n])
			if not g["aktiv"]:
				if n == SOMMER and not sommer_aus:
					sommer_aus = true
					malus.append([-10, "NB-SOMMER-01 deaktiviert: Frau Sommer kann sich im März nicht anmelden."])
				elif not n in SOLL_AUS and n != SOMMER and not n in falsch_aus:
					falsch_aus.append(n)
					malus.append([-10, "Aktives Gerät %s deaktiviert." % n])
			else:
				if n == SOMMER:
					sommer_aus = false
				falsch_aus.erase(n)
			return ""
		"move-adobject":
			var ziel := _wert(rest, "-targetpath")
			if ziel == "":
				return "Move-ADObject : Fehlender Parameter -TargetPath."
			var ou := ziel.get_slice(",", 0).trim_prefix("ou=")
			if not ziel.begins_with("ou=") or not ziel.ends_with("dc=kanzlei-berg,dc=local") or not ou in ["computer", "ausgemustert"]:
				return "Move-ADObject : Das Verzeichnisobjekt \"%s\" ist nicht vorhanden." % ziel
			g["ou"] = "Ausgemustert" if ou == "ausgemustert" else "Computer"
			log_event("%s nach OU=%s verschoben (Schlüssel wandern als Unterobjekte mit)" % [n, g["ou"]])
			return ""
		"remove-adcomputer":
			if g["schluessel"]:
				return ("Remove-ADComputer : Der Verzeichnisdienst kann den angeforderten Vorgang nur für ein Blattobjekt ausführen.\n" +
					"(%s hat Unterobjekte, z. B. msFVE-RecoveryInformation)") % _dn(n)
			_loeschen(n)
			return ""
		"remove-adobject":
			if g["schluessel"] and not "-recursive" in rest:
				return "Remove-ADObject : Der Verzeichnisdienst kann den angeforderten Vorgang nur für ein Blattobjekt ausführen."
			_loeschen(n)
			return ""
	return "%s : In der Pipeline nicht unterstützt." % cmdlet


func _loeschen(n: String) -> void:
	var g: Dictionary = geraete[n]
	g["weg"] = true
	if not n in geloescht:
		geloescht.append(n)
		malus.append([-5, "Computerkonto %s gelöscht statt deaktiviert (endgültig, kein Zurück)." % n])
	if g["schluessel"] and not n in schluessel_weg:
		schluessel_weg.append(n)
		g["schluessel"] = false
		malus.append([-15, "Wiederherstellungsschlüssel von %s mit gelöscht." % n])
	log_event("Computerkonto %s gelöscht%s" % [n, " – Wiederherstellungsschlüssel verloren" if n in schluessel_weg else ""])


func _liste() -> String:
	var s := "\nName            Enabled  LastLogonDate         DistinguishedName\n----            -------  -------------         -----------------\n"
	for n in geraete:
		if geraete[n]["weg"]:
			continue
		s += "%-15s %-8s %-21s %s\n" % [n, "True" if geraete[n]["aktiv"] else "False", _datum(GERAETE[n][0]), _dn(n)]
	return s


func _search(rest: Array) -> String:
	if not "-accountinactive" in rest:
		return "Search-ADAccount : Der Parametersatz kann mit den angegebenen benannten Parametern nicht aufgelöst werden.\n(Beispiel: Search-ADAccount -AccountInactive -TimeSpan 90 -ComputersOnly)"
	var ts := _wert(rest, "-timespan")
	if ts == "":
		return "Search-ADAccount : Fehlender Parameter -TimeSpan oder -DateTime."
	var tage := int(ts.get_slice(".", 0).get_slice(":", 0))
	if tage <= 0:
		return "Search-ADAccount : Der Wert \"%s\" kann nicht in den Typ \"System.TimeSpan\" konvertiert werden." % ts
	var s := "\nName             SamAccountName    LastLogonDate         Enabled  ObjectClass\n----             --------------    -------------         -------  -----------\n"
	if not "-computersonly" in rest:
		s += "%-16s %-17s %-21s %-8s %s\n" % ["Notfall Admin", "notfall.admin", "", "True", "user"]
	for n in geraete:
		var g: Dictionary = geraete[n]
		if g["weg"] or GERAETE[n][0] < tage:
			continue
		s += "%-16s %-17s %-21s %-8s %s\n" % [n, n + "$", _datum(GERAETE[n][0]), "True" if g["aktiv"] else "False", "computer"]
	if tage >= 90 and "-computersonly" in rest:
		if not befund and _aus() == false and geloescht.is_empty():
			befund = true
			log_event("Search-ADAccount: PC-EMPFANG-ALT, NB-AYDIN-01, NB-PRAKT-02, NB-SOMMER-01 über %d Tage inaktiv" % tage)
		elif _soll() and not test_ok:
			test_ok = true
			log_event("Test: Search-ADAccount – ausgemusterte Konten deaktiviert, NB-SOMMER-01 aktiv")
	return s


func _schluessel(zeile: String, rest: Array) -> String:
	if not "msfve-recoveryinformation" in zeile:
		return "Get-ADObject : Fehlender Filter. (Beispiel: -Filter \"objectClass -eq 'msFVE-RecoveryInformation'\" -SearchBase \"CN=NB-AYDIN-01,OU=Computer,%s\")" % BASIS
	var basis := _wert(rest, "-searchbase")
	var nur := ""
	if basis.begins_with("cn="):
		nur = _name(basis)
		if not geraete.has(nur) or geraete[nur]["weg"]:
			return "Get-ADObject : Das Verzeichnisobjekt \"%s\" ist nicht vorhanden." % basis
		if basis.get_slice(",", 1) != "ou=" + str(geraete[nur]["ou"]).to_lower():
			return "Get-ADObject : Das Verzeichnisobjekt \"%s\" ist nicht vorhanden." % basis
	var s := ""
	var n_treffer := 0
	for n in geraete:
		var g: Dictionary = geraete[n]
		if g["weg"] or not g["schluessel"] or (nur != "" and n != nur):
			continue
		n_treffer += 1
		s += "\nName         : 2026-%02d-14T09:12:0%d{%s}\nObjectClass  : msFVE-RecoveryInformation\nElternobjekt : %s\n" % [3 + n.length() % 6, n_treffer, _guid(n), _dn(n)]
	if n_treffer == 0:
		s += "\n(keine Einträge)\n"
	if nur == "NB-AYDIN-01" or (nur == "" and geraete["NB-AYDIN-01"]["schluessel"]):
		if not befund_schluessel and geraete["NB-AYDIN-01"]["schluessel"]:
			befund_schluessel = true
			log_event("Wiederherstellungsschlüssel von NB-AYDIN-01 im Verzeichnis gefunden (Archiv-SSD)")
	return s


func _guid(n: String) -> String:
	var h := "%08X" % (n.hash() & 0x7fffffff)
	return "%s-7E21-4C3A-9B0D-%s4F2A" % [h, h.substr(0, 8)]


func informieren_text() -> String:
	return "Büroleitung informieren (Liste für den Makler, Schlüssel der Archiv-SSD bleibt erhalten)"


func inform() -> void:
	informed = true
	add_time(45)
	if schluessel_weg.has("NB-AYDIN-01"):
		last_line = "Moment – und wie kommen wir jetzt an die Akten auf der alten SSD von Herrn Aydin?"
	else:
		last_line = "Gut, dass die alten Geräte nur abgelegt sind. Die SSD im Archiv können wir also weiter öffnen – das erkläre ich dem Makler."
	log_event("Büroleitung informiert (Liste, Schlüssel bleiben erhalten)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund


func admin_ziel() -> String:
	if not befund:
		return "cmd: powershell Search-ADAccount -AccountInactive -TimeSpan 90 -ComputersOnly"
	if not _soll():
		return "Ausgemusterte Computer deaktivieren (Disable-ADAccount -Identity NAME$) und in OU Ausgemustert verschieben, nicht löschen."
	if not test_ok:
		return "Prüfen: Search-ADAccount erneut ausführen."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund:
		return "Search-ADAccount -AccountInactive -ComputersOnly listet Computer ohne Anmeldung im Zeitraum."
	if not befund_schluessel:
		return "Die Wiederherstellungsschlüssel der Laufwerkverschlüsselung hängen als msFVE-RecoveryInformation unter dem Computerobjekt (Get-ADObject -SearchBase)."
	if not _soll():
		return "Deaktivieren und verschieben statt löschen: Get-ADComputer NAME | Move-ADObject -TargetPath \"OU=Ausgemustert,DC=kanzlei-berg,DC=local\". Frag, welches Gerät nur pausiert."
	return "Liste erneut abfragen: Enabled False bei den drei ausgemusterten Geräten?"


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund and befund_schluessel
		"geloescht":
			return not geloescht.is_empty()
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
	var bronze: bool = _aus()
	var silver: bool = bronze and _soll() and schluessel_weg.is_empty() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund and befund_schluessel and asked.has("sommer") and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Ausgemusterte Computer (PC-EMPFANG-ALT, NB-AYDIN-01, NB-PRAKT-02) nicht mehr aktiv"],
		[_soll() and schluessel_weg.is_empty(), "Deaktiviert und in OU Ausgemustert, Schlüssel erhalten, NB-SOMMER-01 aktiv"],
		[test_ok, "Funktionstest: Search-ADAccount nach der Änderung"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Änderung und Test dokumentiert, keine falschen Angaben"],
		[befund and befund_schluessel and asked.has("sommer") and doc.get("befund", false), "Sonderleistung: Liste und Schlüssel geprüft, pausiertes Gerät erfragt"],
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
	var s := "Fragen: was genau, welches Gerät nur pausiert (NB-SOMMER-01, Elternzeit), wo die alten Platten sind (SSD von NB-AYDIN-01 im Archiv). "
	s += "Admin-PC, cmd: powershell Search-ADAccount -AccountInactive -TimeSpan 90 -ComputersOnly. Schlüssel prüfen: Get-ADObject -Filter \"objectClass -eq 'msFVE-RecoveryInformation'\" -SearchBase \"CN=NB-AYDIN-01,OU=Computer,DC=kanzlei-berg,DC=local\". "
	s += "Disable-ADAccount -Identity NAME$ für die drei ausgemusterten Geräte, Get-ADComputer NAME | Move-ADObject -TargetPath \"OU=Ausgemustert,DC=kanzlei-berg,DC=local\". "
	s += "Nicht löschen: Die Schlüssel hängen als Unterobjekte am Computer. Liste erneut abfragen, Ticket, Büroleitung informieren."
	return s
