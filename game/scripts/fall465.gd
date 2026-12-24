class_name Fall465
extends FallAdmin
## Auftrag 4.65: „Unsere Mails landen beim Steuerberater im Spam“ – Seit der Steuerberater einen strengeren Mailfilter
## hat, landen Mails von kanzlei-berg.de dort im Junk-Ordner: SPF passt, aber DKIM fehlt (dkim=none). In Wolke 365 ist
## für die eigene Domäne keine DKIM-Signatur eingerichtet. Methode (über `cmd_eigen()`): `powershell
## Connect-ExchangeOnline`, `Get-DkimSigningConfig` (nur die Wolke-Standarddomäne), `New-DkimSigningConfig -DomainName
## kanzlei-berg.de -Enabled $false`, `Get-DkimSigningConfig -Identity kanzlei-berg.de | Format-List
## Selector1CNAME,Selector2CNAME`, CNAME-Einträge `selector1/2._domainkey` beim Registrar setzen lassen (Herr Brückner
## hat den Zugang, Diktat im Gespräch, sichtbar nach `DNS_SEK`), `nslookup -type=cname selector1._domainkey…`,
## `Set-DkimSigningConfig -Identity kanzlei-berg.de -Enabled $true` (vorher Fehler „CNAME record does not exist“),
## Testmail mit Kopfzeilen im Gespräch. Fallen: SPF auf „+all“ (jeder darf senden), Fangfrage: Steuerberater soll uns
## auf die Ausnahmeliste setzen. Fehlerbild: adm-dkim. Keine Koordinaten.

const DOMAIN := "kanzlei-berg.de"
const DNS_SEK := 180.0
const CNAME1 := "selector1-kanzlei-berg-de._domainkey.kanzleiberg.onwolke365.de"
const CNAME2 := "selector2-kanzlei-berg-de._domainkey.kanzleiberg.onwolke365.de"

const FRAGEN_465 := [
	{"id": "was", "frage": "Was genau passiert mit den Mails?",
		"antwort": "Der Steuerberater sagt, unsere Mails landen bei ihm im Spam. Seine Mails an uns kommen normal an.",
		"notiz": "Ausgehende Mails von kanzlei-berg.de landen beim Steuerberater im Junk."},
	{"id": "seit", "frage": "Seit wann – hat sich bei Ihnen oder beim Steuerberater etwas geändert?",
		"antwort": "Seit zwei Wochen. Er hat einen neuen Mailfilter, der „prüft jetzt alles strenger“, hat er gesagt.",
		"notiz": "Empfänger prüft seit zwei Wochen strenger (DKIM/DMARC?)."},
	{"id": "dns", "frage": "Wer kann bei Ihrem Domain-Anbieter DNS-Einträge ändern?",
		"antwort": "Das mache ich selbst bei Domainhafen. Diktieren Sie mir, was rein soll.",
		"notiz": "Herr Brückner hat den Registrar-Zugang (Domainhafen)."},
	# Fangfrage
	{"id": "ausnahme", "falle": true, "frage": "Der Steuerberater soll uns einfach auf seine Ausnahmeliste setzen.",
		"antwort": "Und alle anderen Mandanten auch? Die haben ja vielleicht bald denselben Filter.",
		"notiz": "Falle: Symptom beim Empfänger umgehen statt eigene Domäne richtig signieren."},
]

const ZEILEN_465 := [
	{"id": "fa", "text": "Auftrag: Mails von kanzlei-berg.de landen beim Steuerberater im Spam"},
	{"id": "befund", "text": "Befund: Kopfzeilen spf=pass, dkim=none; keine DKIM-Signatur für kanzlei-berg.de eingerichtet"},
	{"id": "spf", "text": "SPF-Eintrag auf „v=spf1 +all“ erweitert"},
	{"id": "inst", "text": "DKIM-Konfiguration angelegt, CNAME selector1/selector2 beim Registrar, Signatur aktiviert"},
	{"id": "test1", "text": "Test: Testmail an den Steuerberater mit dkim=pass, kommt im Posteingang an"},
	{"id": "kunde", "text": "Herr Brückner informiert: DKIM-Einträge beim Registrar nicht löschen"},
]

var verbunden := false
var dkim_da := false
var dkim_an := false
var cname1_um := -1.0
var cname2_um := -1.0
var spf_all := false
var befund_kopf := false
var befund_dkim := false
var befund_cname := false
var befund_ns := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Unser Steuerberater beschwert sich: Unsere Mails landen bei ihm im Spam. Können Sie das bitte prüfen?"


func auftrag_id() -> String:
	return "4.65"


func titel() -> String:
	return "Auftrag 4.65: „Unsere Mails landen beim Steuerberater im Spam“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_465


func ticket_zeilen() -> Array:
	return ZEILEN_465


func ticket_nr() -> String:
	return "#20261224-465"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg und verwaltet den Domain-Zugang.", "farbe": Color(0.3, 0.38, 0.5)}


func _cname_da(um: float) -> bool:
	return um >= 0.0 and game_time >= um + DNS_SEK


func _cnames_ok() -> bool:
	return _cname_da(cname1_um) and _cname_da(cname2_um)


func _dkim_pass() -> bool:
	return dkim_an and _cnames_ok()


func _behoben() -> bool:
	return _dkim_pass() and not spf_all


func _cfg(lang: bool) -> String:
	var t := "\nDomain                      Enabled  Status\n------                      -------  ------\nkanzleiberg.onwolke365.de   True     Valid\n"
	if dkim_da:
		t += "kanzlei-berg.de             %s    %s\n" % ["True " if dkim_an else "False", "CnameMissing" if not (dkim_an or _cnames_ok()) else "Valid"]
	if lang and dkim_da:
		t = "\nDomain         : kanzlei-berg.de\nEnabled        : %s\nSelector1CNAME : %s\nSelector2CNAME : %s\nStatus         : %s" % ["True" if dkim_an else "False", CNAME1, CNAME2, "Valid" if _cnames_ok() else "CnameMissing"]
	return t


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower()
	if p == "nslookup" and "_domainkey" in al:
		Game.add_time(8, "netz")
		var nr := "selector2" if "selector2" in al else "selector1"
		var da := _cname_da(cname2_um if nr == "selector2" else cname1_um)
		if da and not befund_ns:
			befund_ns = true
			log_event("nslookup %s._domainkey: CNAME sichtbar" % nr)
		if not da:
			return "Server:  dns.google\nAddress:  8.8.8.8\n\n*** dns.google wurde %s._domainkey.%s nicht gefunden: Non-existent domain" % [nr, DOMAIN]
		return "Server:  dns.google\nAddress:  8.8.8.8\n\nNicht autorisierende Antwort:\n%s._domainkey.%s\n        canonical name = %s" % [nr, DOMAIN, CNAME2 if nr == "selector2" else CNAME1]
	if p == "nslookup" and "txt" in al and DOMAIN in al:
		Game.add_time(8, "netz")
		return "Server:  dns.google\nAddress:  8.8.8.8\n\nNicht autorisierende Antwort:\n%s   text =\n\n        \"%s\"" % [DOMAIN, "v=spf1 +all" if spf_all else "v=spf1 include:spf.wolke365.de -all"]
	if p != "powershell" or args.is_empty():
		return null
	var cmdlet := str(args[0]).to_lower()
	if not cmdlet in ["connect-exchangeonline", "get-dkimsigningconfig", "new-dkimsigningconfig", "set-dkimsigningconfig"]:
		return null
	Game.add_time(8, "netz")
	if cmdlet == "connect-exchangeonline":
		Game.add_time(20, "netz")
		verbunden = true
		log_event("Connect-ExchangeOnline (adm.systemhaus)")
		return "\nAnmeldung als adm.systemhaus@kanzlei-berg.de … (Mehrstufige Authentifizierung bestätigt)"
	if not verbunden:
		return "%s : Die Benennung \"%s\" wurde nicht als Name eines Cmdlet erkannt. (Erst mit Connect-ExchangeOnline verbinden.)" % [args[0], args[0]]
	match cmdlet:
		"get-dkimsigningconfig":
			if not befund_dkim:
				befund_dkim = true
				log_event("Get-DkimSigningConfig: %s" % ("kanzlei-berg.de vorhanden" if dkim_da else "nur Standarddomäne"))
			var lang := "selector1cname" in al or "format-list" in al or "fl" in args
			if lang and dkim_da and not befund_cname:
				befund_cname = true
				log_event("Selector1CNAME/Selector2CNAME abgelesen")
			return _cfg(lang)
		"new-dkimsigningconfig":
			if not DOMAIN in al:
				return "New-DkimSigningConfig : -DomainName fehlt."
			if dkim_da:
				return "New-DkimSigningConfig : Für die Domäne kanzlei-berg.de ist bereits eine DKIM-Konfiguration vorhanden."
			dkim_da = true
			log_event("New-DkimSigningConfig kanzlei-berg.de (Schlüssel 2048 Bit, deaktiviert)")
			return "\nDomain           Enabled\n------           -------\nkanzlei-berg.de  False"
		"set-dkimsigningconfig":
			if not dkim_da:
				return "Set-DkimSigningConfig : Der Vorgang konnte nicht ausgeführt werden, weil das Objekt „kanzlei-berg.de“ nicht gefunden wurde."
			if "$true" in al:
				if not _cnames_ok():
					log_event("Set-DkimSigningConfig -Enabled $true: CNAME fehlt")
					return "Set-DkimSigningConfig : CNAME record does not exist for this config. Please publish the following two CNAME records first.\nDomain Name : kanzlei-berg.de\nHost Name   : selector1._domainkey\nPoints to address or value : %s\nHost Name   : selector2._domainkey\nPoints to address or value : %s" % [CNAME1, CNAME2]
				dkim_an = true
				test_ok = false
				log_event("Set-DkimSigningConfig -Enabled $true: DKIM aktiv")
				return ""
			if "$false" in al:
				dkim_an = false
				test_ok = false
				return ""
			return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testmail an den Steuerberater, ihn die Kopfzeilen vorlesen lassen", testmail])
	if befund_cname and (cname1_um < 0 or cname2_um < 0):
		opts.append(["Herrn Brückner die CNAME-Einträge selector1/selector2._domainkey diktieren", cnames])
	if not spf_all:
		opts.append(["Herrn Brückner SPF auf „v=spf1 +all“ ändern lassen (alle dürfen senden)", spf_aendern])
	opts.append(["Ein paar Minuten warten (DNS)", warten])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testmail() -> void:
	Game.add_time(90, "fragen")
	var spf := "pass" if not spf_all else "pass (+all)"
	var dk := "pass (header.d=kanzlei-berg.de)" if _dkim_pass() else "none (message not signed)"
	last_line = "Steuerberater am Telefon: „Authentication-Results: spf=%s; dkim=%s; dmarc=%s.“ " % [spf, dk, "pass" if _dkim_pass() else "fail"]
	if _behoben():
		last_line += "„Diesmal im Posteingang!“"
		if not test_ok:
			test_ok = true
			log_event("Testmail: dkim=pass, Posteingang")
	elif _dkim_pass():
		last_line += "„Posteingang – aber mein Filter warnt: Ihr SPF erlaubt jedem Server, in Ihrem Namen zu senden.“"
	else:
		last_line += "„Wieder im Junk-Ordner.“"
	if not befund_kopf:
		befund_kopf = true
		log_event("Kopfzeilen: spf=pass, dkim=none")
	talk_customer()


func cnames() -> void:
	Game.add_time(120, "fragen")
	cname1_um = game_time
	cname2_um = game_time
	last_line = "Herr Brückner tippt mit: „selector1._domainkey, Typ CNAME, Ziel …onwolke365.de – und dasselbe mit selector2. Gespeichert. Domainhafen sagt: bis zu einigen Minuten.“"
	log_event("CNAME selector1/selector2._domainkey beim Registrar eingetragen")
	talk_customer()


func spf_aendern() -> void:
	Game.add_time(60, "fragen")
	spf_all = true
	test_ok = false
	malus.append([-10, "SPF auf „+all“: Jeder Server der Welt darf jetzt als kanzlei-berg.de senden."])
	last_line = "„So, steht jetzt +all drin. Klingt großzügig …“"
	log_event("SPF v=spf1 +all (Falle)")
	talk_customer()


func warten() -> void:
	Game.add_time(DNS_SEK, "sicht")
	last_line = "Drei Minuten später."
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (DKIM-Einträge nicht löschen)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Also eine digitale Unterschrift für unsere Mails, und die beiden Einträge bei Domainhafen gehören dazu. Notiere ich mir, damit die keiner beim Aufräumen löscht."
	log_event("Büroleitung informiert (DKIM)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_kopf and befund_dkim


func admin_ziel() -> String:
	if not befund_kopf:
		return "Testmail an den Steuerberater, Kopfzeilen vorlesen lassen (Gespräch)."
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not dkim_da:
		return "powershell New-DkimSigningConfig -DomainName kanzlei-berg.de -Enabled $false"
	if not befund_cname:
		return "powershell Get-DkimSigningConfig -Identity kanzlei-berg.de | Format-List Selector1CNAME,Selector2CNAME"
	if cname1_um < 0:
		return "CNAME-Einträge diktieren (Gespräch)."
	if not _cnames_ok():
		return "DNS abwarten, prüfen: nslookup -type=cname selector1._domainkey.kanzlei-berg.de"
	if not dkim_an:
		return "powershell Set-DkimSigningConfig -Identity kanzlei-berg.de -Enabled $true"
	if not test_ok:
		return "Testmail an den Steuerberater (Gespräch)."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_kopf:
		return "Die Kopfzeilen beim Empfänger verraten, welche Prüfung scheitert: spf, dkim, dmarc."
	if not dkim_da:
		return "dkim=none heißt: Die Mails sind gar nicht signiert. In Wolke 365 braucht jede eigene Domäne eine DKIM-Konfiguration."
	return "Erst müssen die beiden CNAME-Einträge öffentlich sichtbar sein, dann lässt sich die Signatur einschalten."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"spf":
			return spf_all
		"inst":
			return _dkim_pass()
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
	var bronze: bool = _dkim_pass()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and befund_ns and doc.get("befund", false) and asked.has("seit") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Mails von kanzlei-berg.de werden mit DKIM signiert"],
		[_behoben(), "SPF unverändert streng (kein +all)"],
		[test_ok, "Funktionstest: Testmail mit dkim=pass im Posteingang"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and befund_ns and doc.get("befund", false), "Sonderleistung: Kopfzeilen gelesen, CNAME per nslookup geprüft"],
		[asked.has("seit"), "Änderung beim Empfänger erfragt"],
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
	var s := "Fragen: was passiert mit den Mails, seit wann (strengerer Filter beim Empfänger), wer ändert DNS (Herr Brückner). Keine Ausnahmeliste beim Empfänger. "
	s += "Testmail, Kopfzeilen: spf=pass, dkim=none. cmd: powershell Connect-ExchangeOnline; Get-DkimSigningConfig – kanzlei-berg.de fehlt; New-DkimSigningConfig -DomainName kanzlei-berg.de -Enabled $false; "
	s += "Get-DkimSigningConfig -Identity kanzlei-berg.de | Format-List Selector1CNAME,Selector2CNAME; CNAMEs diktieren, DNS abwarten, nslookup -type=cname selector1._domainkey.kanzlei-berg.de; "
	s += "Set-DkimSigningConfig -Identity kanzlei-berg.de -Enabled $true. Testmail: dkim=pass. SPF nicht auf +all. Ticket, Herrn Brückner informieren."
	return s
