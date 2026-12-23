class_name Fall449
extends FallAdmin
## Auftrag 4.49: „Scans vom Kopierer kommen nicht mehr an“ – Der Kopierer im Sekretariat legt Scans mit dem Dienstkonto
## svc.scan auf \\SRV-DC01\Scans ab. Seit heute meldet er „Anmeldung fehlgeschlagen“: Das Kennwort von svc.scan ist nach
## 90 Tagen abgelaufen. Methode: Scan-Protokoll am Kopierer (Gespräch), am Admin-PC `powershell Get-ADUser svc.scan
## -Properties PasswordExpired,PasswordLastSet,PasswordNeverExpires`, `Set-ADAccountPassword svc.scan -Reset -NewPassword
## (ConvertTo-SecureString "…" -AsPlainText -Force)`, für das Gerätekonto `Set-ADUser svc.scan -PasswordNeverExpires
## $true` (dokumentiert), neues Kennwort am Kopierer eintragen, Testscan. Fallen: Kopierer auf das Konto von Frau
## Lorenz umstellen, svc.scan zu Domänen-Admins, nur zurücksetzen (in 90 Tagen wieder). Fehlerbild:
## adm-dienstkonto-kennwort. Keine Koordinaten.

const SAM := "svc.scan"

const FRAGEN_449 := [
	{"id": "was", "frage": "Was passiert beim Scannen?",
		"antwort": "Der Kopierer piept und zeigt „Senden fehlgeschlagen“. Gestern ging es noch.",
		"notiz": "Scan an Ordner seit heute fehlgeschlagen, gestern noch ok."},
	{"id": "konto", "frage": "Mit welchem Konto meldet sich der Kopierer am Server an?",
		"antwort": "Das hat damals Ihr Kollege eingerichtet. Irgendwas mit „scan“.",
		"notiz": "Kopierer nutzt ein Dienstkonto (svc.scan)."},
	{"id": "wann", "frage": "Wann wurde das eingerichtet?",
		"antwort": "Ende September, als der neue Kopierer kam.",
		"notiz": "Eingerichtet Ende September – rund 90 Tage her."},
	# Fangfrage
	{"id": "lorenz", "falle": true, "frage": "Ich trage am Kopierer einfach Ihr Konto ein, Frau Lorenz' Konto geht ja.",
		"antwort": "Mein Konto? Dann scannt ja jeder mit meinem Namen – und wenn ich mein Kennwort ändere, geht es wieder nicht.",
		"notiz": "Falle: persönliche Konten nicht in Geräten hinterlegen."},
]

const ZEILEN_449 := [
	{"id": "fa", "text": "Anfrage: Scan an Ordner vom Kopierer Sekretariat schlägt fehl"},
	{"id": "befund", "text": "Befund: Kennwort von svc.scan abgelaufen (PasswordExpired True, gesetzt vor 90 Tagen)"},
	{"id": "lorenz", "text": "Kopierer auf das Konto s.lorenz umgestellt"},
	{"id": "inst", "text": "svc.scan neues Kennwort, Kennwort läuft nicht ab (Gerätekonto), Kopierer aktualisiert"},
	{"id": "test1", "text": "Test: Testscan liegt in \\\\SRV-DC01\\Scans"},
	{"id": "kunde", "text": "Herr Brückner informiert: Dienstkonto dokumentiert, Kennwort im Kennwort-Safe"},
]

var abgelaufen := true
var nie_ablaufen := false
var kennwort := ""             ## neues Kennwort von svc.scan
var kopierer_kw := "alt"       ## am Kopierer hinterlegt: "alt", neues Kennwort oder "lorenz"
var admin := false
var befund_ad := false
var befund_protokoll := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner hier. Unser Kopierer scannt nicht mehr in den Ordner. Frau Lorenz hat schon dreimal neu gestartet."


func auftrag_id() -> String:
	return "4.49"


func titel() -> String:
	return "Auftrag 4.49: „Scans vom Kopierer kommen nicht mehr an“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_449


func ticket_zeilen() -> Array:
	return ZEILEN_449


func ticket_nr() -> String:
	return "#20261223-449"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	return Kundendomaene.neu()


func _kw_aus(a: String) -> String:
	var i := a.find("convertto-securestring")
	if i < 0:
		return ""
	var r := a.substr(i + 22).strip_edges()
	return r.get_slice("\"", 1) if "\"" in r else r.get_slice("'", 1)


func _hat_ziffer(kw: String) -> bool:
	for c in "0123456789":
		if c in kw:
			return true
	return false


func scan_geht() -> bool:
	if kopierer_kw == "lorenz":
		return true
	return not abgelaufen and kopierer_kw == kennwort and kennwort != ""


## Get-/Set-ADUser, Set-ADAccountPassword, Add-ADGroupMember über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell":
		return null
	var a := " ".join(args)
	var al := a.to_lower()
	if not SAM in al:
		return null
	Game.add_time(6)
	if al.begins_with("get-aduser"):
		if abgelaufen and "passwordexpired" in al and not befund_ad:
			befund_ad = true
			log_event("Get-ADUser svc.scan: PasswordExpired True")
		return "\nDistinguishedName    : CN=svc.scan,CN=Users,DC=kanzlei-berg,DC=local\nEnabled              : True\nName                 : svc.scan\nPasswordExpired      : %s\nPasswordLastSet      : %s\nPasswordNeverExpires : %s\nSamAccountName       : svc.scan" % [
			"True" if abgelaufen else "False", "24.09.2026 10:14:51" if kennwort == "" else "23.12.2026 09:12:03", "True" if nie_ablaufen else "False"]
	if al.begins_with("set-adaccountpassword") and "-reset" in al:
		var kw := _kw_aus(a)
		if kw.length() < Kundendomaene.min_laenge or not _hat_ziffer(kw):
			return "Set-ADAccountPassword : Das Kennwort entspricht nicht den Anforderungen an Länge, Komplexität oder Verlauf der Domäne (mindestens %d Zeichen, mit Ziffern)." % Kundendomaene.min_laenge
		kennwort = kw
		abgelaufen = false
		test_ok = false
		log_event("Set-ADAccountPassword svc.scan -Reset")
		return ""
	if al.begins_with("set-aduser") and "-passwordneverexpires" in al:
		nie_ablaufen = "$true" in al
		log_event("Set-ADUser svc.scan -PasswordNeverExpires %s" % nie_ablaufen)
		return ""
	if al.begins_with("add-adgroupmember") and ("domänen-admins" in al or "domain admins" in al):
		if not admin:
			admin = true
			malus.append([-15, "Scan-Dienstkonto in Domänen-Admins: Wer das Kopierer-Kennwort kennt, beherrscht die Domäne."])
			log_event("svc.scan zu Domänen-Admins (Falle)")
		return ""
	if al.begins_with("unlock-adaccount"):
		return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Scan-Protokoll am Kopierer ansehen", protokoll])
	if kennwort != "" and kopierer_kw != kennwort:
		opts.append(["Neues Kennwort von svc.scan am Kopierer eintragen", kopierer_eintragen])
	if kopierer_kw != "lorenz":
		opts.append(["Kopierer auf das Konto von Frau Lorenz umstellen", kopierer_lorenz])
	opts.append(["Frau Lorenz einen Testscan machen lassen", testscan])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func protokoll() -> void:
	Game.add_time(60, "sicht")
	if scan_geht():
		last_line = "Protokoll: 09:14 Scan an Ordner \\\\SRV-DC01\\Scans – OK."
	else:
		last_line = "Protokoll: 08:02 Scan an Ordner \\\\SRV-DC01\\Scans – Fehler: Anmeldung am Server fehlgeschlagen (Benutzer svc.scan, Kennwort abgelaufen oder falsch)."
		if not befund_protokoll:
			befund_protokoll = true
			log_event("Scan-Protokoll: Anmeldung svc.scan fehlgeschlagen")
	talk_customer()


func kopierer_eintragen() -> void:
	Game.add_time(120, "fragen")
	kopierer_kw = kennwort
	test_ok = false
	last_line = "Frau Lorenz hat im Kopierermenü unter Adressbuch > Scans das neue Kennwort eingetippt."
	log_event("Kopierer: neues Kennwort für svc.scan")
	talk_customer()


func kopierer_lorenz() -> void:
	Game.add_time(120, "fragen")
	kopierer_kw = "lorenz"
	malus.append([-10, "Persönliches Konto im Kopierer hinterlegt."])
	last_line = "Na gut … dann steht jetzt mein Konto im Kopierer."
	log_event("Kopierer auf s.lorenz umgestellt (Falle)")
	talk_customer()


func testscan() -> void:
	Game.add_time(90, "fragen")
	if scan_geht():
		last_line = "Frau Lorenz: Der Testscan liegt im Ordner!"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Testscan in \\\\SRV-DC01\\Scans")
	else:
		last_line = "Frau Lorenz: „Senden fehlgeschlagen.“ Wie vorhin."
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Dienstkonto, Kennwort im Safe)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Gut, dass das jetzt dokumentiert ist. Dann passiert uns das im März nicht wieder."
	log_event("Kunde informiert (Dienstkonto svc.scan)")
	talk_customer()


func _behoben() -> bool:
	return not abgelaufen and nie_ablaufen and kopierer_kw == kennwort and not admin


func _ursache_bekannt() -> bool:
	return befund_ad and befund_protokoll


func admin_ziel() -> String:
	if not befund_protokoll:
		return "Am Tresen: Scan-Protokoll am Kopierer ansehen."
	if not befund_ad:
		return "cmd: powershell Get-ADUser svc.scan -Properties PasswordExpired,PasswordLastSet,PasswordNeverExpires"
	if abgelaufen:
		return "powershell Set-ADAccountPassword svc.scan -Reset -NewPassword (ConvertTo-SecureString \"…\" -AsPlainText -Force)"
	if not nie_ablaufen:
		return "Gerätekonto: powershell Set-ADUser svc.scan -PasswordNeverExpires $true"
	if kopierer_kw != kennwort:
		return "Am Tresen: neues Kennwort am Kopierer eintragen lassen."
	if not test_ok:
		return "Am Tresen: Testscan."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if abgelaufen:
		return "Geräte können kein abgelaufenes Kennwort ändern. Das Dienstkonto braucht ein neues Kennwort – und eins, das nicht wieder abläuft."
	return "Das Kennwort muss auch im Gerät stehen. Danach testen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_ad
		"lorenz":
			return kopierer_kw == "lorenz"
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
	var bronze: bool = scan_geht()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Scannen geht wieder"],
		[_behoben(), "svc.scan mit neuem Kennwort, läuft nicht ab, im Kopierer eingetragen, keine Admin-Rechte"],
		[test_ok, "Funktionstest: Testscan im Ordner"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Protokoll und abgelaufenes Kennwort belegt"],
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
	var s := "Fragen: was passiert, welches Konto (svc.scan), wann eingerichtet (vor 90 Tagen). Kein persönliches Konto im Kopierer. "
	s += "Scan-Protokoll: Anmeldung fehlgeschlagen. Admin-PC, cmd: powershell Get-ADUser svc.scan -Properties PasswordExpired,PasswordLastSet,PasswordNeverExpires – abgelaufen. "
	s += "Set-ADAccountPassword svc.scan -Reset -NewPassword (ConvertTo-SecureString \"…\" -AsPlainText -Force), Set-ADUser svc.scan -PasswordNeverExpires $true. Kennwort am Kopierer eintragen, Testscan. Ticket, Herrn Brückner informieren."
	return s
