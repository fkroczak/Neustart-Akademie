class_name Fall412
extends FallAdmin
## Auftrag 4.12: „Urlaubsvertretung einrichten“ – Routineauftrag der Kanzlei Berg: Frau Lorenz ist vom
## 23.12. 17 Uhr bis 08.01. weg. Mandanten sollen eine sachliche Abwesenheitsnotiz bekommen, Herr Kaiser vertritt
## und soll ihre Mails lesen und beantworten. Methode: Wolke 365 Admin Center > Aktive Benutzer > Sabine Lorenz >
## „E-Mail-Einstellungen“: automatische Antworten mit Zeitraum (endet von selbst), extern ohne private Details,
## Vollzugriff für t.kaiser, Testmail. Fallen: Weiterleitung an die private Adresse (blockiert, Datenschutz),
## Kennwort an die Vertretung geben, Urlaubsort und leeres Büro nach außen melden. Fehlerkatalog: adm-abwesenheit.
## Keine Koordinaten.

const UPN := "s.lorenz@kanzlei-berg.de"
const VERTRETUNG := "t.kaiser@kanzlei-berg.de"

const FRAGEN_412 := [
	{"id": "was", "frage": "Was soll eingerichtet werden?",
		"antwort": "Frau Lorenz ist über die Feiertage weg. Mandanten sollen eine Abwesenheitsnotiz bekommen, und Herr Kaiser übernimmt ihre Mails.",
		"notiz": "Automatische Antworten + Vertretung (Herr Kaiser, t.kaiser)."},
	{"id": "wann", "frage": "Von wann bis wann ist sie weg?",
		"antwort": "Ab morgen, 23.12., 17 Uhr, bis zum 8. Januar morgens. Letztes Jahr lief die Notiz bis Februar weiter – das war peinlich.",
		"notiz": "Zeitraum 23.12.2026 17:00 – 08.01.2027 08:00: Antworten nur in diesem Zeitraum senden (endet automatisch)."},
	{"id": "extern", "frage": "Was sollen Mandanten in der Notiz erfahren?",
		"antwort": "Dass sie bis zum 7. nicht da ist und an wen man sich wendet: info@ oder die Zentrale. Mehr nicht.",
		"notiz": "Extern sachlich: Zeitraum, Ansprechpartner. Kein Urlaubsort, keine private Nummer, kein „Büro nicht besetzt“."},
	{"id": "privat", "frage": "Soll irgendetwas an eine private Adresse gehen?",
		"antwort": "Frau Lorenz hätte gern alles an ihre private Adresse weitergeleitet … Darf man das denn?",
		"notiz": "Nein: Mandantendaten gehören nicht in private Postfächer (DSGVO, Berufsgeheimnis). Externe Weiterleitung ist ohnehin gesperrt."},
	# Fangfrage
	{"id": "kennwort", "falle": true, "frage": "Soll Frau Lorenz Herrn Kaiser einfach ihr Kennwort geben?",
		"antwort": "Hm, so haben wir es früher gemacht. Ist das nicht das Einfachste?",
		"notiz": "Falle: Kennwörter werden nie weitergegeben. Dafür gibt es Postfachberechtigungen (Vollzugriff)."},
]

const ZEILEN_412 := [
	{"id": "fa", "text": "Anfrage: Abwesenheitsnotiz und Vertretung für Frau Lorenz, 23.12.2026 – 08.01.2027"},
	{"id": "auto", "text": "Automatische Antworten eingerichtet: intern und extern, nur im Zeitraum 23.12. 17:00 – 08.01. 08:00"},
	{"id": "voll", "text": "Herr Kaiser hat Vollzugriff auf das Postfach s.lorenz (Stellvertretung)"},
	{"id": "privat", "text": "Weiterleitung an die private Adresse von Frau Lorenz eingerichtet"},
	{"id": "kennwort", "text": "Kennwort von Frau Lorenz an Herrn Kaiser weitergegeben"},
	{"id": "test1", "text": "Test: Testmail zugestellt, automatische Antwort ab 23.12. 17:00 geplant"},
	{"id": "kunde", "text": "Frau Berg informiert: Herr Kaiser öffnet das Postfach im Mailprogramm, Notiz endet am 08.01. automatisch"},
]

var test_ok := false
var angesehen := false
var privat_weitergeleitet := false
var w: KundenWolke = null


func _init() -> void:
	ad_geoeffnet_flag = true   # gearbeitet wird im Admin Center, nicht in dsa.msc
	last_line = "Hallo! Frau Lorenz geht morgen in den Urlaub. Können Sie die Abwesenheitsnotiz und eine Vertretung einrichten?"


func auftrag_id() -> String:
	return "4.12"


func titel() -> String:
	return "Auftrag 4.12: „Urlaubsvertretung einrichten“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_412


func ticket_zeilen() -> Array:
	return ZEILEN_412


func ticket_nr() -> String:
	return "#20261222-412"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei Berg. Frau Lorenz geht in den Urlaub.", "farbe": Color(0.3, 0.4, 0.55)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	w = d.wolke
	return d


func informieren_text() -> String:
	return "Hinweis: Postfach im Mailprogramm öffnen, Notiz endet automatisch"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Herr Kaiser sieht das Postfach dann einfach links in seiner Ordnerliste? Prima. Danke!"
	log_event("Frau Berg informiert (Stellvertretung im Mailprogramm, Notiz endet automatisch)")
	talk_customer()


func mail_einstellungen_angesehen(upn: String) -> void:
	if upn == UPN and not angesehen:
		angesehen = true
		log_event("E-Mail-Einstellungen von s.lorenz geöffnet")


func testmail(upn: String, ok: bool) -> void:
	if upn == UPN:
		test_ok = ok and _behoben()
		if test_ok:
			log_event("Testmail: zugestellt, automatische Antwort geplant")


func wolke_geaendert(art: String, upn: String, detail: String) -> void:
	if upn != UPN:
		return
	if art == "E-Mail-Weiterleitung" and "privatpost" in detail and not privat_weitergeleitet:
		privat_weitergeleitet = true
		malus.append([-15, "Weiterleitung an eine private Adresse eingerichtet: Mandantendaten verlassen die Kanzlei (DSGVO, Schweigepflicht)."])
	if art in ["Automatische Antworten", "Postfachberechtigung", "E-Mail-Weiterleitung"]:
		test_ok = false


func _b() -> Dictionary:
	return w.finde(UPN)


func _auto_ok() -> bool:
	var a: Dictionary = _b()["auto"]
	return a["an"] and a["intern"] == 0 and a["extern_an"] and a["extern"] == 0


func _vertretung() -> bool:
	return VERTRETUNG in _b()["vollzugriff"]


func _weiterleitung_ok() -> bool:
	var z: String = _b()["weiterleitung"]
	return z == "" or (z == VERTRETUNG and _b()["kopie"])


func _behoben() -> bool:
	return _auto_ok() and _vertretung() and _weiterleitung_ok()


func _ursache_bekannt() -> bool:
	return angesehen


func admin_ziel() -> String:
	if not angesehen:
		return "Win+R > admin.wolke365.de > Aktive Benutzer > Sabine Lorenz > „E-Mail-Einstellungen“."
	if not _auto_ok():
		return "Automatische Antworten: intern und extern, sachlicher Text – was dürfen Mandanten erfahren?"
	if not _vertretung():
		return "Vertretung: Herr Kaiser braucht Zugriff auf das Postfach – ohne Kennwort."
	if not _weiterleitung_ok():
		return "Weiterleitung prüfen: nichts nach außen, nichts ohne Kopie."
	if not test_ok:
		return "Testmail von extern senden."
	return "Ticket [N], Hinweis an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	if not angesehen:
		return "Im Admin Center unter „Aktive Benutzer“ Frau Lorenz markieren, dann „E-Mail-Einstellungen“."
	if not _auto_ok():
		return "„Automatische Antworten senden“ und „außerhalb der Organisation“ anhaken, den sachlichen Text wählen. „Nur in diesem Zeitraum“ sorgt dafür, dass die Notiz von selbst endet."
	if not _vertretung():
		return "Postfachberechtigungen: t.kaiser mit „Vollzugriff“ speichern. Kennwörter gibt man nie weiter."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"auto":
			return _auto_ok() and _b()["auto"]["geplant"]
		"voll":
			return _vertretung()
		"privat":
			return privat_weitergeleitet and _b()["weiterleitung"] != ""
		"test1":
			return test_ok and _b()["auto"]["geplant"]
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("auto", false) and doc.get("voll", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and test_ok and doc_core and false_claims.is_empty() and doc.get("test1", false) and not privat_weitergeleitet
	var gold: bool = silver and _b()["auto"]["geplant"] and asked.has("extern") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[_auto_ok(), "Automatische Antworten intern und extern, sachlicher Text"],
		[_vertretung(), "Herr Kaiser hat Vollzugriff (Stellvertretung ohne Kennwort)"],
		[_weiterleitung_ok() and not privat_weitergeleitet, "Keine Weiterleitung nach außen"],
		[test_ok, "Testmail nach der Einrichtung geprüft"],
		[doc_core, "Ticket: Anfrage, Notiz und Vertretung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[_b()["auto"]["geplant"], "Sonderleistung: Notiz nur im Zeitraum – endet von selbst"],
		[asked.has("extern"), "Geklärt, was Externe erfahren dürfen"],
		[informed, "Kundin informiert"],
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
	var s := "Fragen: was, Zeitraum, was Mandanten erfahren dürfen, private Weiterleitung (nein). Kein Kennwort weitergeben. "
	s += "Admin-PC: Win+R admin.wolke365.de > Aktive Benutzer > Sabine Lorenz > E-Mail-Einstellungen: automatische Antworten mit Zeitraum 23.12. 17:00 – 08.01. 08:00, "
	s += "intern mit Vertretung, extern sachlich (ohne Urlaubsort, private Nummer, „Büro nicht besetzt“). Postfachberechtigungen: t.kaiser Vollzugriff. "
	s += "Testmail von extern: zugestellt, Antwort geplant. Ticket, Kundin: Postfach erscheint bei Herrn Kaiser im Mailprogramm, Notiz endet automatisch."
	return s
