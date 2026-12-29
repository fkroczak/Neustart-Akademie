class_name Fall486
extends FallAdmin
## Auftrag 4.86: „Neue Kollegin kommt nicht in Wolke 365 – Benutzername unbekannt“ – Frau Schulz (n.schulz) wurde im
## AD angelegt, im Feld Benutzeranmeldename blieb aber das Standardsuffix @kanzlei-berg.local stehen. Die
## Verzeichnissynchronisierung legt sie in Wolke 365 deshalb als n.schulz@kanzleiberg.wolke365.de an; mit ihrer
## Mailadresse n.schulz@kanzlei-berg.de kann sie sich nicht anmelden („Konto nicht gefunden“). Methode über cmd:
## `powershell Get-ADUser n.schulz` (UserPrincipalName) im Vergleich mit s.lorenz, `Get-ADForest | Select UPNSuffixes`,
## `Set-ADUser n.schulz -UserPrincipalName n.schulz@kanzlei-berg.de`, Synchronisierung `Start-ADSyncSyncCycle -PolicyType
## Delta` (sonst erst in 30 Minuten), Kontrolle `Connect-MgGraph` + `Get-MgUser -UserId …`; Anmeldetest im Gespräch.
## Notlösung: mit der …wolke365.de-Adresse anmelden lassen (Bronze). Falle: zweites Konto mit `New-MgUser` (−10,
## Bronze). Fehlerbild: adm-upn-suffix. Keine Koordinaten.

const FRAGEN_486 := [
	{"id": "was", "frage": "Was erscheint bei der Anmeldung?",
		"antwort": "„Wir konnten kein Konto mit diesem Benutzernamen finden.“ Ich tippe n.schulz@kanzlei-berg.de, so wie auf meiner Visitenkarte.",
		"notiz": "Konto mit Mailadresse unbekannt."},
	{"id": "seit", "frage": "Wann wurde Ihr Konto angelegt?",
		"antwort": "Gestern Nachmittag, von Herrn Kaiser. Am PC kann ich mich anmelden, nur Wolke 365 geht nicht.",
		"notiz": "Gestern von Herrn Kaiser angelegt, Domänenanmeldung geht."},
	{"id": "andere", "frage": "Geht die Anmeldung bei Kolleginnen?",
		"antwort": "Frau Lorenz meldet sich genauso an, bei ihr klappt es.",
		"notiz": "Bei s.lorenz funktioniert es."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich lege Ihnen in Wolke 365 einfach ein eigenes Konto an.",
		"antwort": "Dann habe ich zwei Kennwörter? Herr Kaiser sagte, das läuft alles über das eine Konto.",
		"notiz": "Falle: zweites Konto statt Synchronisierung."},
]

const ZEILEN_486 := [
	{"id": "fa", "text": "Auftrag: Frau Schulz kann sich mit ihrer Mailadresse nicht in Wolke 365 anmelden"},
	{"id": "befund", "text": "Befund: UPN n.schulz@kanzlei-berg.local statt @kanzlei-berg.de, daher Cloudkonto …wolke365.de"},
	{"id": "neu", "text": "Zweites Konto in Wolke 365 angelegt"},
	{"id": "inst", "text": "Set-ADUser n.schulz -UserPrincipalName n.schulz@kanzlei-berg.de, Delta-Synchronisierung"},
	{"id": "test1", "text": "Test: Anmeldung mit n.schulz@kanzlei-berg.de, Postfach vorhanden"},
	{"id": "kunde", "text": "Herr Brückner informiert: beim Anlegen das Suffix kanzlei-berg.de wählen"},
]

const SAM := "n.schulz"

var upn := "n.schulz@kanzlei-berg.local"
var cloud_upn := "n.schulz@kanzleiberg.wolke365.de"
var zweitkonto := false
var umweg := false
var verbunden := false
var befund_upn := false
var befund_vergleich := false
var befund_suffix := false
var befund_cloud := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Frau Schulz ist seit gestern bei uns, kommt aber nicht in Wolke 365. „Konto nicht gefunden“, sagt sie."


func auftrag_id() -> String:
	return "4.86"


func titel() -> String:
	return "Auftrag 4.86: „Neue Kollegin kommt nicht in Wolke 365 – Benutzername unbekannt“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_486


func ticket_zeilen() -> Array:
	return ZEILEN_486


func ticket_nr() -> String:
	return "#20261229-486"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func _adresse_aus(al: String) -> String:
	var i := al.find("-userprincipalname")
	if i < 0:
		return ""
	return al.substr(i + 18).strip_edges().get_slice(" ", 0)


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	var cmdlet := str(args[0]).to_lower()
	if cmdlet == "invoke-command" and "start-adsyncsynccycle" in al:
		cmdlet = "start-adsyncsynccycle"
	if not cmdlet in ["get-aduser", "set-aduser", "get-adforest", "start-adsyncsynccycle", "connect-mggraph", "get-mguser", "new-mguser"]:
		return null
	Game.add_time(6, "netz")
	match cmdlet:
		"get-adforest":
			befund_suffix = true
			log_event("Get-ADForest: UPNSuffixes kanzlei-berg.de")
			return "\nName        : kanzlei-berg.local\nRootDomain  : kanzlei-berg.local\nUPNSuffixes : {kanzlei-berg.de}"
		"get-aduser":
			var sam := ""
			for s in [SAM, "s.lorenz", "t.kaiser"]:
				if s in al:
					sam = s
			if sam == "":
				return null
			var u := upn if sam == SAM else sam + "@kanzlei-berg.de"
			if sam == SAM:
				befund_upn = true
				log_event("Get-ADUser n.schulz: UPN %s" % upn)
			else:
				befund_vergleich = true
				log_event("Get-ADUser %s zum Vergleich" % sam)
			return "\nDistinguishedName : CN=%s,OU=Mitarbeiter,DC=kanzlei-berg,DC=local\nEnabled           : True\nSamAccountName    : %s\nUserPrincipalName : %s" % [sam, sam, u]
		"set-aduser":
			if not SAM in al:
				return null
			var neu := _adresse_aus(al)
			if neu == "":
				return null
			if not neu.ends_with("@kanzlei-berg.de") and not neu.ends_with("@kanzlei-berg.local"):
				return "Set-ADUser : Das UPN-Suffix ist in der Gesamtstruktur nicht eingetragen."
			upn = neu
			test_ok = false
			log_event("Set-ADUser n.schulz -UserPrincipalName %s" % neu)
			return ""
		"start-adsyncsynccycle":
			Game.add_time(30, "netz")
			cloud_upn = upn if upn.ends_with("@kanzlei-berg.de") else "n.schulz@kanzleiberg.wolke365.de"
			test_ok = false
			log_event("Delta-Synchronisierung: Cloud-UPN %s" % cloud_upn)
			return "\nResult\n------\nSuccess"
		"connect-mggraph":
			Game.add_time(15, "netz")
			verbunden = true
			log_event("Connect-MgGraph")
			return "Welcome To Microsoft Graph!"
		"get-mguser":
			if not verbunden:
				return "Get-MgUser : Authentication needed. Please call Connect-MgGraph."
			befund_cloud = true
			if "n.schulz@kanzlei-berg.de" in al:
				if cloud_upn == "n.schulz@kanzlei-berg.de":
					return "\nDisplayName  Id                                   UserPrincipalName\n-----------  --                                   -----------------\nNina Schulz  5b1e0c42-7d0a-4d6b-9e51-30f2c4a1d7b3 n.schulz@kanzlei-berg.de"
				return "Get-MgUser : Resource 'n.schulz@kanzlei-berg.de' does not exist or one of its queried reference-property objects are not present."
			if "schulz" in al:
				return "\nDisplayName  Id                                   UserPrincipalName\n-----------  --                                   -----------------\nNina Schulz  5b1e0c42-7d0a-4d6b-9e51-30f2c4a1d7b3 %s" % cloud_upn
			return null
		"new-mguser":
			if not verbunden:
				return "New-MgUser : Authentication needed. Please call Connect-MgGraph."
			if not zweitkonto:
				zweitkonto = true
				test_ok = false
				malus.append([-10, "Zweites Cloudkonto neben dem synchronisierten angelegt – zwei Kennwörter, kein gemeinsames Postfach."])
				log_event("New-MgUser zweites Konto (Falle)")
			return "\nDisplayName  UserPrincipalName\n-----------  -----------------\nNina Schulz  n.schulz2@kanzlei-berg.de"
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Schulz meldet sich mit n.schulz@kanzlei-berg.de an", anmelde_test])
	if not umweg and cloud_upn != "n.schulz@kanzlei-berg.de":
		opts.append(["Ihr die Adresse n.schulz@kanzleiberg.wolke365.de zum Anmelden geben", _umweg])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func anmelde_test() -> void:
	Game.add_time(60, "sicht")
	if cloud_upn == "n.schulz@kanzlei-berg.de":
		last_line = "Angemeldet! Mein Postfach ist da, und ich habe nur das eine Kennwort."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Anmeldung mit n.schulz@kanzlei-berg.de")
	elif upn.ends_with("@kanzlei-berg.de"):
		last_line = "Immer noch „Konto nicht gefunden“. Muss das erst irgendwo ankommen?"
	else:
		last_line = "„Wir konnten kein Konto mit diesem Benutzernamen finden.“"
	talk_customer()


func _umweg() -> void:
	Game.add_time(30, "fragen")
	umweg = true
	log_event("Anmeldung mit …wolke365.de-Adresse (Notlösung)")
	last_line = "Mit dieser langen Adresse komme ich rein. Die soll ich mir merken? Und die Kunden schreiben mir an die andere?"
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Anmeldename korrigiert)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Beim Anlegen steht hinter dem Benutzernamen ein Auswahlfeld – da muss kanzlei-berg.de stehen. Sage ich Herrn Kaiser."
	log_event("Büroleitung informiert (UPN)")
	talk_customer()


func _behoben() -> bool:
	return cloud_upn == "n.schulz@kanzlei-berg.de" and not zweitkonto


func _ursache_bekannt() -> bool:
	return befund_upn and befund_vergleich


func admin_ziel() -> String:
	if not befund_upn:
		return "powershell Get-ADUser n.schulz"
	if not befund_vergleich:
		return "powershell Get-ADUser s.lorenz (Vergleich)"
	if not upn.ends_with("@kanzlei-berg.de"):
		return "powershell Set-ADUser n.schulz -UserPrincipalName n.schulz@kanzlei-berg.de"
	if cloud_upn != upn:
		return "powershell Start-ADSyncSyncCycle -PolicyType Delta"
	if not test_ok:
		return "Gespräch: Anmeldung mit n.schulz@kanzlei-berg.de"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_upn:
		return "Wolke 365 kennt die Konten aus der Synchronisierung. Unter welchem Anmeldenamen (UPN) steht Frau Schulz im AD?"
	return "UPN auf @kanzlei-berg.de setzen und die Synchronisierung anstoßen (Start-ADSyncSyncCycle -PolicyType Delta)."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return zweitkonto
		"inst":
			return upn == "n.schulz@kanzlei-berg.de" and cloud_upn == upn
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
	var bronze: bool = _behoben() or umweg or zweitkonto
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var sonder: bool = _ursache_bekannt() and befund_suffix and doc.get("befund", false)
	var gold: bool = silver and sonder and asked.has("seit") and asked.has("andere") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Frau Schulz kommt in Wolke 365"],
		[_behoben(), "Anmeldename im AD korrigiert und synchronisiert, kein Zweitkonto"],
		[test_ok, "Funktionstest: Anmeldung mit der Mailadresse"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[sonder, "Sonderleistung: Vergleichskonto und UPN-Suffixe geprüft"],
		[asked.has("seit") and asked.has("andere"), "Anlage und Vergleich erfragt"],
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
	var s := "Fragen: was (Konto nicht gefunden), seit (gestern angelegt), andere (Frau Lorenz geht). Kein Zweitkonto. "
	s += "cmd: powershell Get-ADUser n.schulz (UPN …@kanzlei-berg.local), Get-ADUser s.lorenz (…@kanzlei-berg.de), Get-ADForest | Select UPNSuffixes, "
	s += "Set-ADUser n.schulz -UserPrincipalName n.schulz@kanzlei-berg.de, Start-ADSyncSyncCycle -PolicyType Delta, "
	s += "Connect-MgGraph und Get-MgUser -UserId n.schulz@kanzlei-berg.de. Anmeldung testen, Ticket, Herrn Brückner informieren."
	return s
