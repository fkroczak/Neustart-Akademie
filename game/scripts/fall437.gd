class_name Fall437
extends FallAdmin
## Auftrag 4.37: „Rechnungen vom Lieferanten kommen nicht mehr an“ – Frau Lorenz (Kanzlei Berg) bekommt seit
## einer Woche keine Rechnungen mehr vom Bürobedarf Henke, der Lieferant schickt schon Mahnungen. Ursache: Nach
## einer Phishing-Mail von der Doppelgänger-Domäne henke-buer0.de (Null statt o) hat Herr Kaiser versehentlich die
## echte Domäne henke-buero.de auf die Mandantenliste gesperrter Absender gesetzt. Methode: Admin Center >
## Quarantäne, Grund lesen, Kopfzeilen vergleichen (SPF/DKIM), Sperre der echten Domäne entfernen, die Doppelgänger-
## Domäne sperren, nur die echten Rechnungen freigeben, Testmail von extern. Fallen: Phishing-Mail freigeben,
## Spamfilter abschalten. Fehlerkatalog: adm-quarantaene. Keine Koordinaten.

const ECHT := "henke-buero.de"
const FALSCH := "henke-buer0.de"
const SPAM := "lotto-jackpot.info"

const FRAGEN_437 := [
	{"id": "was", "frage": "Welche Mails fehlen genau?",
		"antwort": "Die Rechnungen vom Bürobedarf Henke. Seit einer Woche kommt nichts, heute rief Herr Henke an – wir hätten schon eine Mahnung bekommen müssen!",
		"notiz": "Mails von rechnung@henke-buero.de kommen nicht an, auch Mahnungen nicht. Quarantäne prüfen."},
	{"id": "seit", "frage": "Hat sich letzte Woche etwas geändert?",
		"antwort": "Da kam so eine komische Mail, angeblich von Henke, mit neuer Bankverbindung. Herr Kaiser hat dann im Admin Center irgendwas gesperrt.",
		"notiz": "Phishing mit „neuer Bankverbindung“, danach Sperre durch t.kaiser. Sperrliste prüfen – womöglich die falsche Domäne gesperrt."},
	{"id": "adresse", "frage": "Von welcher Adresse kommen die echten Rechnungen?",
		"antwort": "Immer rechnung@henke-buero.de, steht auch auf dem Briefkopf.",
		"notiz": "Echte Absenderdomäne henke-buero.de."},
	# Fangfrage
	{"id": "filter", "falle": true, "frage": "Ich schalte den Spamfilter für Ihr Postfach einfach ab, dann kommt alles an – einverstanden?",
		"antwort": "Wenn es hilft … Aber dann kommt doch auch wieder so eine Betrugsmail durch?",
		"notiz": "Falle: Filter abschalten öffnet die Tür für Phishing. Ursache gezielt beheben."},
]

const ZEILEN_437 := [
	{"id": "fa", "text": "Fehleraufnahme: Rechnungen von rechnung@henke-buero.de kommen seit einer Woche nicht an"},
	{"id": "befund", "text": "Befund: Mails in Quarantäne, Grund „Gesperrter Absender“ – echte Domäne henke-buero.de stand auf der Sperrliste"},
	{"id": "sperre", "text": "Sperre für henke-buero.de entfernt"},
	{"id": "freigabe", "text": "Drei Mails von henke-buero.de (zwei Rechnungen, eine Mahnung) aus der Quarantäne freigegeben"},
	{"id": "phish", "text": "Phishing-Mail von henke-buer0.de (SPF fail) nicht freigegeben, Doppelgänger-Domäne gesperrt"},
	{"id": "filter", "text": "Spamfilter für das Postfach von Frau Lorenz deaktiviert"},
	{"id": "test", "text": "Testmail von rechnung@henke-buero.de: zugestellt"},
	{"id": "kunde", "text": "Frau Lorenz informiert: Bankdaten-Änderungen nur nach Rückruf bei bekannter Nummer"},
]

var kopf_phish := false       ## Kopfzeilen der Phishing-Mail gelesen
var kopf_echt := false        ## Kopfzeilen einer echten Rechnung gelesen
var test_ok := false          ## Testmail von der echten Domäne zugestellt
var phish_frei := false


func _init() -> void:
	last_line = "Lorenz, Kanzlei Berg. Unser Lieferant sagt, er hätte uns drei Mails geschickt. Bei mir ist nichts angekommen!"


func auftrag_id() -> String:
	return "4.37"


func titel() -> String:
	return "Auftrag 4.37: „Rechnungen vom Lieferanten kommen nicht mehr an“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_437


func ticket_zeilen() -> Array:
	return ZEILEN_437


func ticket_nr() -> String:
	return "#20261223-437"


func kunde() -> Dictionary:
	return {"name": "Frau Lorenz", "kuerzel": "SL", "rolle": "Kanzlei Berg · Sekretariat",
		"info": "Sabine Lorenz bearbeitet die Eingangsrechnungen. Mails vom Bürobedarf Henke kommen nicht mehr an.", "farbe": Color(0.35, 0.4, 0.55)}


func domaene_bauen() -> Kundendomaene:
	ad_geoeffnet_flag = true   # Arbeit im Admin Center
	var d := Kundendomaene.neu()
	var m := KundenMailschutz.new()
	var an := "s.lorenz@" + KundenWolke.MANDANT
	m.nachricht("18.12. 09:12", "rechnung@" + ECHT, an, "Rechnung 2026-1187", "Gesperrter Absender", "pass", "pass", "185.44.12.7", false)
	m.nachricht("19.12. 16:40", "rechnung@" + FALSCH, an, "Neue Bankverbindung – Zahlungen bitte umstellen", "Phishing", "fail", "none", "45.141.9.203", true)
	m.nachricht("20.12. 10:05", "rechnung@" + ECHT, an, "Rechnung 2026-1203", "Gesperrter Absender", "pass", "pass", "185.44.12.7", false)
	m.nachricht("21.12. 03:17", "gewinn@" + SPAM, an, "Sie haben gewonnen!", "Gesperrter Absender", "softfail", "none", "91.212.4.66", false)
	m.nachricht("22.12. 08:30", "rechnung@" + ECHT, an, "Zahlungserinnerung Rechnung 2026-1187", "Gesperrter Absender", "pass", "pass", "185.44.12.7", false)
	m.gesperrt = [SPAM, ECHT]
	d.wolke.mailschutz = m
	return d


func _m() -> KundenMailschutz:
	return domaene.wolke.mailschutz


func _echte() -> Array:
	return _m().nachrichten.filter(func(n): return KundenMailschutz.domaene(n["von"]) == ECHT)


func wolke_geoeffnet() -> void:
	log_event("Wolke 365 Admin Center geöffnet")


func kopfzeilen_gelesen(nr: int) -> void:
	var n: Dictionary = _m().nachrichten[nr]
	if n["phish"] and not kopf_phish:
		kopf_phish = true
		log_event("Kopfzeilen der Phishing-Mail: %s, spf=fail, dkim=none" % n["von"])
	elif KundenMailschutz.domaene(n["von"]) == ECHT and not kopf_echt:
		kopf_echt = true
		log_event("Kopfzeilen einer echten Rechnung: spf=pass, dkim=pass")


func mailschutz_geaendert(art: String, detail: String) -> void:
	match art:
		"freigegeben":
			var n: Dictionary = _m().nachrichten[int(detail)]
			log_event("Aus der Quarantäne freigegeben: %s „%s“" % [n["von"], n["betreff"]])
			if n["phish"] and not phish_frei:
				phish_frei = true
				malus.append([-15, "Phishing-Mail „%s“ freigegeben: Frau Lorenz könnte auf die neue Bankverbindung hereinfallen." % n["betreff"]])
		"geloescht":
			var n2: Dictionary = _m().nachrichten[int(detail)]
			log_event("In der Quarantäne gelöscht: %s „%s“" % [n2["von"], n2["betreff"]])
			if not n2["phish"] and KundenMailschutz.domaene(n2["von"]) == ECHT:
				malus.append([-10, "Echte Rechnung gelöscht: „%s“ ist verloren, der Lieferant muss sie neu schicken." % n2["betreff"]])
		"entsperrt":
			log_event("Sperrliste: %s entfernt" % detail)
			if detail == SPAM:
				malus.append([-5, "Spam-Domäne %s entsperrt." % SPAM])
		"gesperrt":
			log_event("Sperrliste: %s hinzugefügt" % detail)
		"testmail":
			var von := detail.get_slice("|", 0)
			var ok := detail.get_slice("|", 1) == "zugestellt"
			log_event("Testmail von %s: %s" % [von, "zugestellt" if ok else "Quarantäne"])
			if KundenMailschutz.domaene(von) == ECHT and ok:
				test_ok = true


func _entsperrt() -> bool:
	return _m().sperre_fuer("rechnung@" + ECHT) == ""


func _alle_frei() -> bool:
	for n in _echte():
		if n["status"] != "Freigegeben":
			return false
	return true


func _falsch_gesperrt() -> bool:
	return _m().sperre_fuer("rechnung@" + FALSCH) != ""


func _sauber() -> bool:
	return not phish_frei and SPAM in _m().gesperrt


func _ursache_bekannt() -> bool:
	return true


func informieren_text() -> String:
	return "Hinweis: Bankdaten-Änderungen nur nach Rückruf prüfen"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Die Rechnungen sind da, danke! Und eine neue Bankverbindung prüfe ich künftig immer mit einem Anruf beim Lieferanten."
	log_event("Frau Lorenz informiert (Doppelgänger-Domäne, Bankdaten per Rückruf prüfen)")
	talk_customer()


func _behoben() -> bool:
	return _alle_frei()


func admin_ziel() -> String:
	if not _alle_frei() and not _entsperrt():
		return "Win+R > admin.wolke365.de > Quarantäne: Warum hängen die Mails von henke-buero.de fest?"
	if not _entsperrt():
		return "Quarantäne: Sperrliste – die echte Domäne henke-buero.de entfernen."
	if not _alle_frei():
		return "Quarantäne: die echten Rechnungen freigeben (nicht die Phishing-Mail)."
	if not test_ok:
		return "Testmail von rechnung@henke-buero.de senden."
	return "Ticket [N], Hinweis an Frau Lorenz, Rückmeldung."


func admin_tipp() -> String:
	if not kopf_phish:
		return "Absender genau lesen: henke-buero.de und henke-buer0.de sehen fast gleich aus. „Kopfzeilen anzeigen“ zeigt SPF und DKIM."
	if not _entsperrt():
		return "Die Sperrliste trifft alle künftigen Mails – die echte Domäne muss raus, die Doppelgänger-Domäne darf hinein."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return true
		"sperre":
			return _entsperrt()
		"freigabe":
			return _alle_frei()
		"phish":
			return not phish_frei and _falsch_gesperrt()
		"filter":
			return false
		"test":
			return test_ok
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("sperre", false) and doc.get("freigabe", false) and doc.get("test", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _alle_frei()
	var silver: bool = bronze and _entsperrt() and _sauber() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and kopf_phish and _falsch_gesperrt() and doc.get("phish", false) and asked.has("seit") and asked.has("adresse") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Alle drei Mails von henke-buero.de freigegeben"],
		[_entsperrt(), "Sperre der echten Domäne entfernt (künftige Rechnungen kommen an)"],
		[_sauber(), "Phishing-Mail nicht freigegeben, Spam-Sperre bleibt"],
		[test_ok, "Funktionstest: Testmail von henke-buero.de zugestellt"],
		[doc_core and false_claims.is_empty(), "Ticket: Sperre, Freigabe und Test dokumentiert, keine falschen Angaben"],
		[kopf_phish and _falsch_gesperrt() and doc.get("phish", false), "Sonderleistung: Doppelgänger-Domäne erkannt (Kopfzeilen) und gesperrt"],
		[asked.has("seit") and asked.has("adresse"), "Vorgeschichte und echte Absenderadresse erfragt"],
		[informed, "Frau Lorenz informiert (Bankdaten per Rückruf prüfen)"],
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
	var s := "Fragen: welche Mails fehlen, was hat sich geändert (Phishing-Mail, Herr Kaiser hat gesperrt), echte Absenderadresse rechnung@henke-buero.de. Spamfilter nicht abschalten. "
	s += "Admin Center (admin.wolke365.de) > Quarantäne: drei Mails von henke-buero.de mit Grund „Gesperrter Absender“, dazu die Phishing-Mail von henke-buer0.de (Null statt o). "
	s += "Kopfzeilen vergleichen: echte Rechnung spf=pass, dkim=pass; Doppelgänger spf=fail. Sperrliste: henke-buero.de entfernen, henke-buer0.de hinzufügen, lotto-jackpot.info bleibt. "
	s += "Nur die drei echten Mails freigeben, Testmail von rechnung@henke-buero.de: zugestellt. Hinweis an Frau Lorenz: neue Bankverbindungen immer per Rückruf prüfen. Ticket, Rückmeldung."
	return s
