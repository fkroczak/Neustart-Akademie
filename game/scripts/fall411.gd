class_name Fall411
extends FallAdmin
## Auftrag 4.11: „Postfach voll, Mails kommen zurück“ – Frau Lorenz (Sekretariat) hebt seit Jahren alle Mails auf.
## Ihr Cloud-Postfach steht bei 49,7 von 50 GB: Senden ist gesperrt, Absender bekommen bald Rückläufer.
## Methode: Wolke 365 Admin Center > Aktive Benutzer > Postfach: Nutzung und Kontingent lesen, Archivpostfach
## aktivieren, Standard-Aufbewahrungsrichtlinie (älter als 2 Jahre ins Archiv) anwenden, Testmail. Nichts löschen:
## Kanzleiakten unterliegen Aufbewahrungspflichten. Falle: größere Lizenz kaufen (Kontingent bleibt 50 GB).
## Fehlerkatalog: adm-postfach-voll. Keine Koordinaten.

const UPN := "s.lorenz@kanzlei-berg.de"

const FRAGEN_411 := [
	{"id": "was", "frage": "Was genau passiert bei Frau Lorenz?",
		"antwort": "Sie kann seit heute früh keine Mails mehr senden, und ein Mandant hat angerufen: Seine Mail kam als „Postfach voll“ zurück.",
		"notiz": "Senden gesperrt, Rückläufer „Postfach voll“ bei Absendern: Postfachkontingent erreicht."},
	{"id": "alt", "frage": "Wie geht Frau Lorenz mit alten Mails um?",
		"antwort": "Sie hebt alles auf – seit 2015. Ordner über Ordner. Ich übrigens auch.",
		"notiz": "Viele alte Elemente: Kandidaten fürs Archivpostfach."},
	{"id": "pflicht", "frage": "Dürfen alte Mails gelöscht werden?",
		"antwort": "Auf keinen Fall! Mandantenkorrespondenz müssen wir jahrelang aufbewahren.",
		"notiz": "Aufbewahrungspflicht: nichts löschen, alte Elemente ins Archiv auslagern."},
	# Fangfrage
	{"id": "lizenz", "falle": true, "frage": "Ich buche ihr einfach den größeren Tarif, dann hat sie mehr Platz – okay?",
		"antwort": "Was kostet das denn? Und hat der wirklich ein größeres Postfach?",
		"notiz": "Falle: Auch der größere Tarif hat 50 GB Postfach. Das Archivpostfach ist schon in der Lizenz enthalten."},
]

const ZEILEN_411 := [
	{"id": "fa", "text": "Anfrage: Frau Lorenz kann nicht senden, Absender erhalten „Postfach voll“"},
	{"id": "befund", "text": "Befund: Postfach s.lorenz 49,7 von 50 GB, Status „Senden gesperrt“, kein Archivpostfach"},
	{"id": "loeschen", "text": "Alte E-Mails (älter als 2 Jahre) gelöscht"},
	{"id": "inst", "text": "Archivpostfach aktiviert, Aufbewahrungsrichtlinie angewendet: Elemente älter als 2 Jahre ins Archiv"},
	{"id": "test1", "text": "Test: Postfach unter dem Kontingent, Testmail zugestellt"},
	{"id": "kunde", "text": "Frau Berg informiert: Archiv erscheint im Mailprogramm als „Onlinearchiv“, durchsuchbar"},
]

var befund := false
var test_ok := false
var geloescht := false
var w: KundenWolke = null


func _init() -> void:
	ad_geoeffnet_flag = true   # gearbeitet wird im Admin Center, nicht in dsa.msc
	last_line = "Hallo! Frau Lorenz kann keine Mails mehr senden, und bei Mandanten kommen Mails zurück."


func auftrag_id() -> String:
	return "4.11"


func titel() -> String:
	return "Auftrag 4.11: „Postfach voll, Mails kommen zurück“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_411


func ticket_zeilen() -> Array:
	return ZEILEN_411


func ticket_nr() -> String:
	return "#20261222-411"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei Berg. Das Postfach von Frau Lorenz ist voll.", "farbe": Color(0.3, 0.4, 0.55)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	w = d.wolke
	var b: Dictionary = w.finde(UPN)
	b["gb"] = 49.7
	b["alt_gb"] = 31.6
	var kb: Dictionary = w.finde("k.berg")
	kb["gb"] = 38.2
	kb["alt_gb"] = 22.0
	return d


func informieren_text() -> String:
	return "Hinweis: Archiv als „Onlinearchiv“ im Mailprogramm"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Onlinearchiv, durchsuchbar – und nichts ist weg. Sage ich ihr. Danke!"
	log_event("Frau Berg informiert (Onlinearchiv)")
	talk_customer()


func postfach_angesehen(upn: String, gb: float) -> void:
	if upn == UPN and gb >= KundenWolke.SENDEN_STOP_GB and not befund:
		befund = true
		log_event("Postfach s.lorenz: %s von 50 GB, Senden gesperrt" % KundenWolke.gb_text(gb))


func testmail(upn: String, ok: bool) -> void:
	if upn == UPN:
		test_ok = ok and _behoben()


func wolke_geaendert(art: String, upn: String, _detail: String) -> void:
	if art == "Elemente älter als 2 Jahre gelöscht" and not geloescht:
		geloescht = true
		malus.append([-25, "Mandantenkorrespondenz gelöscht (%s) – Aufbewahrungspflicht verletzt." % upn])
	if art in ["Aufbewahrungsrichtlinie verarbeitet", "Archivpostfach aktiviert"]:
		test_ok = false


func _b() -> Dictionary:
	return w.finde(UPN)


func _behoben() -> bool:
	return _b()["gb"] < KundenWolke.WARNUNG_GB


func _ursache_bekannt() -> bool:
	return befund


func admin_ziel() -> String:
	if not befund:
		return "Win+R > admin.wolke365.de > Aktive Benutzer > Sabine Lorenz > „Postfach“."
	if not _behoben():
		return "Platz schaffen, ohne etwas zu löschen: Archivpostfach und Aufbewahrungsrichtlinie."
	if not test_ok:
		return "Testmail an Frau Lorenz senden."
	return "Ticket [N], Hinweis an Frau Berg (Onlinearchiv), Rückmeldung."


func admin_tipp() -> String:
	if not befund:
		return "Im Admin Center unter „Aktive Benutzer“ Frau Lorenz markieren, dann „Postfach“: Nutzung, Kontingent, Archiv."
	if not _b()["archiv"]:
		return "Die Richtlinie „älter als 2 Jahre ins Archiv“ ist da – aber ohne Archivpostfach kann sie nichts verschieben. Erst aktivieren, dann anwenden."
	if not _behoben():
		return "Archiv ist aktiv: „Richtlinie jetzt anwenden“ (sonst läuft die Verarbeitung erst in den nächsten Tagen)."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"loeschen":
			return geloescht
		"inst":
			return _b()["archiv"] and _b()["archiv_gb"] > 0.0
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
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben() and not geloescht
	var silver: bool = bronze and _doc_truth("inst", 0, false) and test_ok and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and befund and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[_behoben(), "Postfach wieder unter der Warnschwelle"],
		[not geloescht, "Nichts gelöscht (Aufbewahrungspflicht)"],
		[_doc_truth("inst", 0, false), "Alte Elemente ins Archivpostfach ausgelagert"],
		[test_ok, "Testmail nach der Änderung zugestellt"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[befund and doc.get("befund", false), "Sonderleistung: Postfachnutzung vorher gelesen und dokumentiert"],
		[informed, "Kundin informiert (Onlinearchiv)"],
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
	var s := "Fragen: was passiert, wie mit alten Mails umgegangen wird, ob gelöscht werden darf (nein). Kein größerer Tarif. "
	s += "Admin-PC: Win+R admin.wolke365.de > Aktive Benutzer > Sabine Lorenz > Postfach: 49,7 von 50 GB, Senden gesperrt, kein Archiv. "
	s += "Archivpostfach aktivieren, „Richtlinie jetzt anwenden“: 31,6 GB ins Archiv, Postfach 18,1 GB. Testmail: zugestellt. "
	s += "Ticket, Kundin: Archiv erscheint als „Onlinearchiv“ im Mailprogramm."
	return s
