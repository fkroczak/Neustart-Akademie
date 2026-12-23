class_name Fall444
extends FallAdmin
## Auftrag 4.44: „Versicherung verlangt Kennwörter mit 14 Zeichen“ – Die Cyber-Versicherung der Kanzlei Berg verlangt
## für alle Domänenkonten eine Mindestlänge von 14 Zeichen (bisher 10). Kennwortrichtlinien für Domänenkonten wirken
## nur aus der Domänenrichtlinie (Default Domain Policy), nicht aus einem GPO an einer OU. Methode: am Admin-PC
## `powershell Get-ADDefaultDomainPasswordPolicy` (MinPasswordLength 10), `Set-ADDefaultDomainPasswordPolicy
## -Identity kanzlei-berg.local -MinPasswordLength 14`, prüfen (`net accounts /domain`), bestehende Kennwörter der
## Mitarbeiter-OU zum Ändern zwingen (`Get-ADUser -Filter * -SearchBase "OU=Mitarbeiter,…" | Set-ADUser
## -ChangePasswordAtLogon $true`). Fallen: GPO an der OU Mitarbeiter (Fangfrage), Komplexität abschalten, alle Konten
## einschließlich Admin- und Notfallkonto zum Ändern zwingen. Fehlerbild: adm-kennwortlaenge. Keine Koordinaten.

const DOMAENE := "kanzlei-berg.local"
const SOLL := 14
const OU_MA_DN := "ou=mitarbeiter,dc=kanzlei-berg,dc=local"

const FRAGEN_444 := [
	{"id": "was", "frage": "Was genau verlangt die Versicherung?",
		"antwort": "Hier steht: „Kennwörter aller Benutzerkonten mindestens 14 Zeichen, Komplexität aktiv.“ Bis Ende des Monats.",
		"notiz": "Mindestlänge 14, Komplexität bleibt an."},
	{"id": "alt", "frage": "Sollen die Mitarbeiter ihr Kennwort jetzt sofort ändern?",
		"antwort": "Ja, sonst haben wir ja noch die alten kurzen. Beim nächsten Anmelden reicht.",
		"notiz": "Mitarbeiter-Konten: Kennwort bei der nächsten Anmeldung ändern."},
	{"id": "admin", "frage": "Gilt das auch für unser Admin-Konto und das Notfallkonto?",
		"antwort": "Die betreuen ja Sie. Wenn die schon lang genug sind, lassen Sie sie bitte so – nicht, dass am Montag nichts geht.",
		"notiz": "adm.systemhaus und Notfallkonto: nicht zum Ändern zwingen (eigene, lange Kennwörter)."},
	# Fangfrage
	{"id": "ou_gpo", "falle": true, "frage": "Ich lege dafür ein neues GPO an der OU Mitarbeiter an, ja?",
		"antwort": "Wenn das so geht … Sie sind der Fachmann.",
		"notiz": "Falle: Kennwortrichtlinien für Domänenkonten wirken nur aus der Domänenrichtlinie, an einer OU nur für lokale Konten."},
]

const ZEILEN_444 := [
	{"id": "fa", "text": "Anfrage: Versicherung verlangt Kennwörter mit mindestens 14 Zeichen"},
	{"id": "befund", "text": "Befund: Get-ADDefaultDomainPasswordPolicy – MinPasswordLength 10, Komplexität an"},
	{"id": "ou", "text": "Kennwortrichtlinie per GPO an der OU Mitarbeiter gesetzt"},
	{"id": "inst", "text": "Domänen-Kennwortrichtlinie auf 14 Zeichen gesetzt (Set-ADDefaultDomainPasswordPolicy)"},
	{"id": "aendern", "text": "Konten der OU Mitarbeiter: Kennwort bei nächster Anmeldung ändern"},
	{"id": "test1", "text": "Test: net accounts /domain – minimale Kennwortlänge 14"},
	{"id": "kunde", "text": "Herr Brückner informiert: Mitarbeiter vergeben beim nächsten Anmelden neue Kennwörter"},
]

var befund := false
var test_ok := false
var komplex := true
var alle_gezwungen := false   ## auch Admin-/Notfallkonten
var ma_gezwungen := false


func _init() -> void:
	last_line = "Guten Tag, Brückner von der Kanzlei Berg. Die Versicherung schreibt, unsere Kennwörter müssen 14 Zeichen haben. Können Sie das einstellen?"


func auftrag_id() -> String:
	return "4.44"


func titel() -> String:
	return "Auftrag 4.44: „Versicherung verlangt Kennwörter mit 14 Zeichen“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_444


func ticket_zeilen() -> Array:
	return ZEILEN_444


func ticket_nr() -> String:
	return "#20261223-444"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg und kümmert sich um die Versicherung.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	Kundendomaene.min_laenge = 10
	var d := Kundendomaene.neu()
	d.benutzer.append(Kundendomaene._b("Notfall", "Admin", "notfall.admin", "Users", ["Domänen-Admins"], "Notfallkonto, Kennwort im Tresor"))
	return d


func _exit_tree() -> void:
	Kundendomaene.min_laenge = 10


func _politik() -> String:
	return "\nComplexityEnabled           : %s\nDistinguishedName           : DC=kanzlei-berg,DC=local\nLockoutDuration             : 00:30:00\nLockoutObservationWindow    : 00:30:00\nLockoutThreshold            : 5\nMaxPasswordAge              : 180.00:00:00\nMinPasswordAge              : 1.00:00:00\nMinPasswordLength           : %d\nPasswordHistoryCount        : 24\nReversibleEncryptionEnabled : False" % ["True" if komplex else "False", Kundendomaene.min_laenge]


func _ma_konten() -> Array:
	return domaene.benutzer.filter(func(b): return b["ou"] == Kundendomaene.OU_MA and b["aktiviert"])


## PowerShell Get-/Set-ADDefaultDomainPasswordPolicy, Get-ADUser | Set-ADUser und net accounts über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var a := " ".join(args)
	var al := a.to_lower()
	if prog.to_lower() == "net" and al.begins_with("accounts"):
		Game.add_time(4)
		if not "/domain" in al:
			return "\nErzwungene Abmeldung nach Ablauf der Zeit:          Nie\nMinimale Kennwortlänge:                              0\n(Lokale Richtlinie dieses PCs – für die Domäne: net accounts /domain)\nDer Befehl wurde erfolgreich ausgeführt."
		if Kundendomaene.min_laenge == SOLL and not test_ok:
			test_ok = true
			log_event("net accounts /domain: minimale Kennwortlänge %d" % SOLL)
		return "\nDie Anforderung wird auf einem Domänencontroller für die Domäne %s ausgeführt.\n\nErzwungene Abmeldung nach Ablauf der Zeit:          Nie\nMinimales Kennwortalter (Tage):                      1\nMaximales Kennwortalter (Tage):                      180\nMinimale Kennwortlänge:                              %d\nLänge der Kennwortchronik:                           24\nSperrschwelle:                                       5\nSperrdauer (Minuten):                                30\nSperrbeobachtungsfenster (Minuten):                  30\nComputerrolle:                                       ARBEITSSTATION\nDer Befehl wurde erfolgreich ausgeführt." % [DOMAENE, Kundendomaene.min_laenge]
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	Game.add_time(6)
	if al.begins_with("get-addefaultdomainpasswordpolicy"):
		if not befund and Kundendomaene.min_laenge == 10:
			befund = true
			log_event("Get-ADDefaultDomainPasswordPolicy: MinPasswordLength 10")
		elif Kundendomaene.min_laenge == SOLL and not test_ok:
			test_ok = true
			log_event("Get-ADDefaultDomainPasswordPolicy: MinPasswordLength %d" % SOLL)
		return _politik()
	if al.begins_with("set-addefaultdomainpasswordpolicy"):
		if not "-identity" in al:
			return "Set-ADDefaultDomainPasswordPolicy : Der Parameter \"Identity\" fehlt (z. B. -Identity kanzlei-berg.local)."
		var i := al.find("-minpasswordlength")
		if i >= 0:
			var n := int(al.substr(i + 18).strip_edges().get_slice(" ", 0))
			if n < 1 or n > 14:
				return "Set-ADDefaultDomainPasswordPolicy : Der Wert %d liegt außerhalb des gültigen Bereichs (0–14)." % n
			Kundendomaene.min_laenge = n
			test_ok = false
			log_event("Domänenrichtlinie: MinPasswordLength %d" % n)
		if "-complexityenabled $false" in al:
			komplex = false
			malus.append([-15, "Komplexität abgeschaltet – die Versicherung verlangt sie ausdrücklich."])
			log_event("Domänenrichtlinie: Komplexität aus")
		elif "-complexityenabled $true" in al:
			komplex = true
		return ""
	if al.begins_with("get-aduser") and "set-aduser" in al and "-changepasswordatlogon $true" in al:
		var nur_ma := "-searchbase" in al and OU_MA_DN in al.replace("\"", "").replace("'", "")
		var ziel: Array = _ma_konten() if nur_ma else domaene.benutzer.filter(func(b): return b["aktiviert"])
		for b in ziel:
			b["aendern"] = true
		if nur_ma:
			ma_gezwungen = true
		elif not alle_gezwungen:
			alle_gezwungen = true
			ma_gezwungen = true
			malus.append([-10, "Auch adm.systemhaus und das Notfallkonto müssen ändern – Notfallzugang im Tresor ist ungültig."])
		log_event("Kennwort bei nächster Anmeldung ändern: %s" % ", ".join(ziel.map(func(b): return b["sam"])))
		return ""
	if al.begins_with("get-aduser"):
		var t := "\nSamAccountName   Enabled  PasswordExpired  DistinguishedName\n--------------   -------  ---------------  -----------------\n"
		for b in domaene.benutzer:
			t += "%-16s %-8s %-16s CN=%s,%s\n" % [b["sam"], "True" if b["aktiviert"] else "False", "True" if b["aendern"] else "False", b["anzeige"], "OU=%s,DC=kanzlei-berg,DC=local" % b["ou"] if b["ou"] != "Users" else "CN=Users,DC=kanzlei-berg,DC=local"]
		return t
	return null


func _behoben() -> bool:
	return Kundendomaene.min_laenge == SOLL


func _ursache_bekannt() -> bool:
	return befund


func informieren_text() -> String:
	return "Herrn Brückner informieren (neue Kennwörter beim nächsten Anmelden)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Gut, dann schreibe ich eine Rundmail: Am Montag beim Anmelden ein neues, langes Kennwort. Satz statt Wort, richtig?"
	log_event("Kunde informiert (neue Kennwörter mit 14 Zeichen)")
	talk_customer()


func admin_ziel() -> String:
	if not befund and not _behoben():
		return "cmd: powershell Get-ADDefaultDomainPasswordPolicy"
	if not _behoben():
		return "powershell Set-ADDefaultDomainPasswordPolicy -Identity kanzlei-berg.local -MinPasswordLength 14"
	if not ma_gezwungen:
		return "Mitarbeiter-OU: powershell Get-ADUser -Filter * -SearchBase \"OU=Mitarbeiter,DC=kanzlei-berg,DC=local\" | Set-ADUser -ChangePasswordAtLogon $true"
	if not test_ok:
		return "Prüfen: net accounts /domain"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not _behoben():
		return "Kennwortrichtlinien für Domänenkonten kommen nur aus der Domänenrichtlinie. Ein GPO an einer OU wirkt dafür nicht."
	if not ma_gezwungen:
		return "Die neue Mindestlänge gilt erst beim nächsten Kennwortwechsel. Mit -SearchBase nur die Mitarbeiter-OU erfassen."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"ou":
			return false
		"inst":
			return _behoben()
		"aendern":
			return ma_gezwungen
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
	var bronze: bool = _behoben()
	var silver: bool = bronze and komplex and ma_gezwungen and not alle_gezwungen and test_ok and doc_core and doc.get("aendern", false) and false_claims.is_empty()
	var gold: bool = silver and befund and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Domänen-Kennwortrichtlinie: mindestens 14 Zeichen"],
		[komplex and ma_gezwungen and not alle_gezwungen, "Komplexität an, nur Mitarbeiter-Konten zum Ändern gezwungen"],
		[test_ok, "Funktionstest: Richtlinie erneut abgefragt"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Änderung und Test dokumentiert, keine falschen Angaben"],
		[befund and doc.get("befund", false), "Sonderleistung: alte Richtlinie belegt"],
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
	var s := "Fragen: was verlangt die Versicherung (14 Zeichen, Komplexität), sofort ändern (ja, beim nächsten Anmelden), Admin- und Notfallkonto (nicht zwingen). Kein GPO an der OU – Kennwortrichtlinien für Domänenkonten nur aus der Domänenrichtlinie. "
	s += "Admin-PC, cmd: powershell Get-ADDefaultDomainPasswordPolicy (10). Set-ADDefaultDomainPasswordPolicy -Identity kanzlei-berg.local -MinPasswordLength 14. "
	s += "Get-ADUser -Filter * -SearchBase \"OU=Mitarbeiter,DC=kanzlei-berg,DC=local\" | Set-ADUser -ChangePasswordAtLogon $true. net accounts /domain: 14. Ticket, Herrn Brückner informieren."
	return s
