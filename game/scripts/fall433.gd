class_name Fall433
extends FallAdmin
## Auftrag 4.33: „Mails an die neue Adresse kommen zurück“ – Nach der Fusion zu „Berg & Partner“ wurde die Domäne
## berg-partner.de in Wolke 365 hinzugefügt und überprüft (TXT MS=…), die Adressen k.berg@berg-partner.de usw. sind
## angelegt. Beim Registrar Domainhafen zeigt der MX aber noch auf den alten Mailanbieter (Vertrag gekündigt = 550
## 5.1.1), der SPF-Eintrag erlaubt nur den alten Anbieter (Mails nach außen landen im Spam), autodiscover fehlt.
## Methode: Admin Center „Domänen“ > „DNS-Einträge prüfen“ bzw. nslookup -type=mx; beim Registrar MX und SPF ändern
## (nicht einen zweiten SPF anlegen), CNAME autodiscover anlegen, A-Einträge der Webseite und den TXT zur Überprüfung
## stehen lassen; TTL (300 s) abwarten, Testmails in beide Richtungen. Fehlerkatalog: adm-mx-spf. Keine Koordinaten.

const FRAGEN_433 := [
	{"id": "was", "frage": "Was genau passiert mit den Mails?",
		"antwort": "Mandanten schreiben an k.berg@berg-partner.de und bekommen eine Fehlermeldung zurück. Und wer von uns mit der neuen Adresse schreibt, landet beim Empfänger im Spam.",
		"notiz": "Eingehend an @berg-partner.de: Unzustellbar. Ausgehend mit @berg-partner.de: Spam beim Empfänger."},
	{"id": "anbieter", "frage": "Wo ist die Domäne berg-partner.de registriert?",
		"antwort": "Bei Domainhafen, das hatte Herr Hansen schon für seine alte Kanzlei. Den Zugang haben Sie im Kennwort-Safe, Sie dürfen da alles Nötige ändern.",
		"notiz": "Registrar Domainhafen (dns.domainhafen.de), Freigabe zur Änderung der DNS-Einträge durch Frau Berg."},
	{"id": "website", "frage": "Läuft unter berg-partner.de auch eine Webseite?",
		"antwort": "Ja, www.berg-partner.de betreut eine Agentur. Die muss unbedingt online bleiben.",
		"notiz": "A-Einträge @ und www (Webseite der Agentur) nicht verändern."},
	{"id": "alt", "frage": "Wer hat vorher die Mails für berg-partner.de bekommen?",
		"antwort": "Ein kleiner Mailanbieter von Herrn Hansen. Den haben wir zum Monatsende gekündigt, das Postfach ist schon abgeschaltet.",
		"notiz": "Alter Mailanbieter (altmail-hosting.de) gekündigt, Postfächer dort abgeschaltet."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Soll ich die Domäne in Wolke 365 einfach entfernen und neu hinzufügen?",
		"antwort": "Wenn Sie meinen … Dann sind aber doch die neuen Adressen von allen erst mal weg, oder?",
		"notiz": "Falle: Entfernen der Domäne löscht alle Adressen @berg-partner.de; das Problem liegt beim DNS-Anbieter."},
]

const ZEILEN_433 := [
	{"id": "fa", "text": "Anfrage: Mails an @berg-partner.de unzustellbar, ausgehende im Spam"},
	{"id": "befund", "text": "Befund: MX zeigt auf mx01.altmail-hosting.de, SPF ohne Wolke 365, autodiscover fehlt"},
	{"id": "mx", "text": "Domainhafen: MX auf berg-partner-de.mail.wolke365.de (Priorität 0) geändert"},
	{"id": "spf", "text": "Domainhafen: SPF auf v=spf1 include:spf.wolke365.de -all geändert"},
	{"id": "cname", "text": "Domainhafen: CNAME autodiscover -> autodiscover.wolke365.de angelegt"},
	{"id": "neu", "text": "Domäne in Wolke 365 entfernt und neu hinzugefügt"},
	{"id": "test", "text": "Test: Mail von extern an k.berg@berg-partner.de zugestellt, Mail nach extern SPF pass"},
	{"id": "kunde", "text": "Frau Berg informiert: Umstellung wirkt nach der TTL, Webseite unverändert"},
]

var befund := false
var test_rein := false
var test_raus := false
var registrar_offen := false
var verifizierung_weg := false
var website_weg := false


func _init() -> void:
	last_line = "Berg hier. Seit der Fusion heißen wir Berg & Partner – aber Mails an die neuen Adressen kommen zurück!"


func auftrag_id() -> String:
	return "4.33"


func titel() -> String:
	return "Auftrag 4.33: „Mails an die neue Adresse kommen zurück“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_433


func ticket_zeilen() -> Array:
	return ZEILEN_433


func ticket_nr() -> String:
	return "#20261222-433"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Berg & Partner · Kanzleileitung",
		"info": "Katrin Berg leitet die Kanzlei, die nach der Fusion mit der Kanzlei Hansen „Berg & Partner“ heißt.", "farbe": Color(0.45, 0.3, 0.35)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	d.maildns = KundenMailDns.neu()
	for b in d.wolke.benutzer:
		if b["postfach"] == "Benutzerpostfach" or b.get("lizenz", false):
			var lokal: String = str(b["upn"]).get_slice("@", 0)
			var a: Array = b.get("aliase", [])
			a.append("%s@%s" % [lokal, KundenMailDns.DOMAIN])
			b["aliase"] = a
	return d


func _z() -> KundenMailDns:
	return domaene.maildns


func registrar_geoeffnet() -> void:
	registrar_offen = true


func domaenen_geprueft(_ok: bool) -> void:
	if not _mx_ok():
		befund = true


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog != "nslookup":
		return null
	var typ := "A"
	var name := ""
	var server := ""
	for a in args:
		var s := str(a).to_lower()
		if s.begins_with("-type=") or s.begins_with("-q=") or s.begins_with("-querytype="):
			typ = s.get_slice("=", 1)
		elif name == "":
			name = s
		else:
			server = s
	if not (name == KundenMailDns.DOMAIN or name.ends_with("." + KundenMailDns.DOMAIN)):
		return null
	if typ.to_upper() == "MX" and not _mx_ok():
		befund = true
	return _z().nslookup(typ, name, server.begins_with("ns1.domainhafen") or server.begins_with("ns2.domainhafen"))


func maildns_geaendert(art: String, e: Dictionary) -> void:
	if not _z().verifiziert() and not verifizierung_weg:
		verifizierung_weg = true
		malus.append([-10, "TXT-Eintrag zur Domänenüberprüfung gelöscht: Wolke 365 meldet die Domäne als nicht überprüft."])
	if not _z().website_ok() and not website_weg:
		website_weg = true
		malus.append([-15, "A-Eintrag der Webseite verändert: www.berg-partner.de ist nicht mehr erreichbar."])
	if art == "Gelöscht" and e["typ"] == "TXT" and str(e["wert"]).begins_with("v=spf1"):
		log_event("Alter SPF-Eintrag gelöscht")


func maildns_testmail(richtung: String, ok: bool) -> void:
	if richtung == "rein" and ok and _mx_ok():
		test_rein = true
	if richtung == "raus" and ok:
		test_raus = true


func _mx_ok() -> bool:
	return _z().mx_aktuell() == KundenMailDns.MX_WOLKE


func _behoben() -> bool:
	return _mx_ok() and _z().mx_effektiv() == KundenMailDns.MX_WOLKE


func informieren_text() -> String:
	return "Erklären: DNS beim Registrar umgestellt, wirkt nach der TTL"


func inform() -> void:
	informed = true
	add_time(60)
	last_line = "Verstehe – der Briefkasten stand also noch beim alten Anbieter. Gut, dass die Webseite nichts abbekommen hat."
	log_event("Frau Berg informiert (MX/SPF beim Registrar, TTL)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund or _mx_ok()


func admin_ziel() -> String:
	if not befund and not _mx_ok():
		return "Admin Center (admin.wolke365.de) > Domänen > „DNS-Einträge prüfen“ oder nslookup -type=mx berg-partner.de"
	if not registrar_offen:
		return "Win+R: dns.domainhafen.de – DNS-Einträge der Domäne beim Registrar"
	if not _z().alles_ok():
		return "Beim Registrar: MX, SPF (ändern, nicht doppelt) und autodiscover wie im Admin Center gefordert."
	if not test_rein or not test_raus:
		return "TTL abwarten ([Z] Zeitraffer), dann Testmail von extern und nach extern (Admin Center > Domänen)."
	return "Ticket [N], Frau Berg informieren, Rückmeldung."


func admin_tipp() -> String:
	if _mx_ok() and _z().mx_rest() > 0:
		return "Andere Mailserver kennen noch die alte Antwort: Der alte MX hatte eine TTL von 300 s."
	if _z().spf_eintraege().size() > 1:
		return "Pro Domäne darf es nur einen SPF-Eintrag (v=spf1 …) geben – zwei ergeben „permerror“."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"mx":
			return _mx_ok() and _z().eintraege.filter(func(e): return e["typ"] == "MX").size() == 1
		"spf":
			return _z().spf_ergebnis() == "pass"
		"cname":
			return _z().pruefen()[2][3] == "OK"
		"neu":
			return false
		"test":
			return test_rein and test_raus
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var z := _z()
	var doc_core: bool = doc.get("fa", false) and doc.get("mx", false) and doc.get("test", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var sauber: bool = z.alles_ok() and z.verifiziert() and z.website_ok()
	var silver: bool = bronze and sauber and test_rein and test_raus and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund and doc.get("befund", false) and asked.has("anbieter") and asked.has("website") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Mails an @berg-partner.de erreichen Wolke 365 (MX umgestellt, TTL abgelaufen)"],
		[sauber, "Alle geforderten Einträge OK, Überprüfung und Webseite unverändert"],
		[test_rein and test_raus, "Funktionstest: Testmail von extern und nach extern (SPF pass)"],
		[doc_core, "Ticket: Anfrage, MX-Änderung und Test dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[befund and asked.has("anbieter") and asked.has("website"), "Sonderleistung: Ursache vorher belegt, Registrar und Webseite geklärt"],
		[informed, "Frau Berg informiert"],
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
	var s := "Fragen stellen: Registrar (Domainhafen, Freigabe), Webseite unter derselben Domäne, alter Anbieter gekündigt. "
	s += "Admin Center > Domänen > „DNS-Einträge prüfen“ bzw. nslookup -type=mx berg-partner.de: MX zeigt auf mx01.altmail-hosting.de. "
	s += "Bei dns.domainhafen.de: MX auf berg-partner-de.mail.wolke365.de (Priorität 0) ändern, den vorhandenen SPF-Eintrag auf „v=spf1 include:spf.wolke365.de -all“ ändern (kein zweiter SPF), CNAME autodiscover anlegen. "
	s += "A-Einträge und TXT MS=… stehen lassen. TTL von 300 s abwarten, dann Testmail von extern und nach extern. Ticket, Frau Berg informieren."
	return s
