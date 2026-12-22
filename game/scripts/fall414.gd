class_name Fall414
extends FallAdmin
## Auftrag 4.14: „Neue Adresse für Mandantenanfragen“ – Routineauftrag der Kanzlei Berg: Mails an
## mandate@kanzlei-berg.de sollen bei Frau Berg und Herrn Kaiser im eigenen Posteingang landen. Methode: Wolke 365
## Admin Center > Teams und Gruppen > Gruppe hinzufügen: Verteilerliste (keine Lizenz, kein eigenes Postfach), nur
## die zwei Mitglieder, „Personen außerhalb der Organisation dürfen E-Mails senden“ (Standard aus: externe Absender
## bekommen 550 5.7.133), Testmail von extern. Fallen: Wolke-365-Gruppe (Mails nur im Gruppenpostfach),
## Sicherheitsgruppe (keine Adresse), alle Mitarbeitenden eintragen (Mandantenpost ist vertraulich).
## Fehlerkatalog: adm-verteiler. Keine Koordinaten.

const ADRESSE := "mandate@kanzlei-berg.de"
const MITGLIEDER := ["k.berg@kanzlei-berg.de", "t.kaiser@kanzlei-berg.de"]

const FRAGEN_414 := [
	{"id": "was", "frage": "Was genau brauchen Sie?",
		"antwort": "Auf dem neuen Briefkopf steht mandate@kanzlei-berg.de. Was da ankommt, soll bei mir und bei Herrn Kaiser im Posteingang landen.",
		"notiz": "Adresse mandate@kanzlei-berg.de, Zustellung an k.berg und t.kaiser (eigener Posteingang)."},
	{"id": "wer", "frage": "Wer genau soll die Mails bekommen?",
		"antwort": "Nur Herr Kaiser und ich. Frau Lorenz und Herr Aydin haben mit Mandatsanfragen nichts zu tun – das ist vertraulich.",
		"notiz": "Mitglieder: nur k.berg und t.kaiser. Mandantenpost ist vertraulich."},
	{"id": "extern", "frage": "Wer schreibt an die Adresse?",
		"antwort": "Neue Mandanten, also Leute von außen. Intern braucht die Adresse niemand.",
		"notiz": "Absender sind extern: Gruppe muss Mails von außerhalb der Organisation annehmen."},
	{"id": "lizenz", "frage": "Darf es etwas kosten?",
		"antwort": "Lieber nicht. Wir haben gerade erst die fünfte Lizenz gekauft.",
		"notiz": "Ohne Lizenz: Verteilerliste statt neuem Benutzerpostfach."},
	# Fangfrage
	{"id": "alle", "falle": true, "frage": "Sollen wir einfach alle Mitarbeitenden eintragen, dann geht nichts verloren?",
		"antwort": "Bloß nicht! Da stehen Mandantennamen und Sachverhalte drin. Das geht nur uns beide etwas an.",
		"notiz": "Falle: Mandantenpost nur an die Berufsträger, nicht an alle."},
]

const ZEILEN_414 := [
	{"id": "fa", "text": "Anfrage: Adresse mandate@kanzlei-berg.de für Frau Berg und Herrn Kaiser"},
	{"id": "liste", "text": "Verteilerliste „Mandate“ (mandate@kanzlei-berg.de) mit k.berg und t.kaiser angelegt"},
	{"id": "extern", "text": "Externe Absender für mandate@ zugelassen"},
	{"id": "lizenz", "text": "Neue Lizenz für mandate@ gekauft und Benutzerpostfach angelegt"},
	{"id": "alle", "text": "Alle Mitarbeitenden als Mitglieder eingetragen"},
	{"id": "test1", "text": "Test: Mail von extern an mandate@ kommt bei beiden im Posteingang an"},
	{"id": "kunde", "text": "Frau Berg informiert: Antworten gehen vom eigenen Postfach aus, Mitglieder ändert das Systemhaus"},
]

var test_ok := false
var test_abgewiesen := false
var seite_gesehen := false
var w: KundenWolke = null


func _init() -> void:
	ad_geoeffnet_flag = true   # gearbeitet wird im Admin Center, nicht in dsa.msc
	last_line = "Hallo! Wir haben eine neue Adresse auf dem Briefkopf. Können Sie die einrichten?"


func auftrag_id() -> String:
	return "4.14"


func titel() -> String:
	return "Auftrag 4.14: „Neue Adresse für Mandantenanfragen“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_414


func ticket_zeilen() -> Array:
	return ZEILEN_414


func ticket_nr() -> String:
	return "#20261222-414"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei Berg und möchte eine Sammeladresse für neue Mandate.", "farbe": Color(0.3, 0.4, 0.55)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	w = d.wolke
	return d


func informieren_text() -> String:
	return "Hinweis: Antworten vom eigenen Postfach, Änderungen über das Systemhaus"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Wir antworten also ganz normal aus unserem Postfach. Und wenn jemand dazukommt, melde ich mich bei Ihnen. Danke!"
	log_event("Frau Berg informiert (Antworten vom eigenen Postfach, Mitglieder über das Systemhaus)")
	talk_customer()


func wolke_geaendert(art: String, upn: String, detail: String) -> void:
	if art.begins_with("Gruppe"):
		seite_gesehen = true
		test_ok = false
	elif art == "Testmail von extern" and upn == ADRESSE:
		test_ok = _behoben() and detail == "zugestellt"
		if detail.begins_with("Unzustellbar") and not test_abgewiesen:
			test_abgewiesen = true
			log_event("Testmail an mandate@ abgewiesen: %s" % detail)
		if test_ok:
			log_event("Testmail von extern: bei k.berg und t.kaiser im Posteingang")


func _gruppe() -> Dictionary:
	var n := w.gruppe_zu_adresse(ADRESSE)
	return w.gruppen[n] if n != "" else {}


func _mitglieder_ok() -> bool:
	var g := _gruppe()
	if g.is_empty():
		return false
	for u in MITGLIEDER:
		if not u in g["mitglieder"]:
			return false
	return true


func _nur_mitglieder() -> bool:
	var g := _gruppe()
	return _mitglieder_ok() and g["mitglieder"].size() == MITGLIEDER.size()


func _posteingang() -> bool:
	var g := _gruppe()
	return not g.is_empty() and g["typ"] in ["Verteilerliste", "E-Mail-aktivierte Sicherheitsgruppe"]


func _behoben() -> bool:
	var g := _gruppe()
	return _posteingang() and _mitglieder_ok() and g["extern"]


func _ursache_bekannt() -> bool:
	return seite_gesehen


func admin_ziel() -> String:
	var g := _gruppe()
	if g.is_empty():
		return "Win+R > admin.wolke365.de > Teams und Gruppen > „Gruppe hinzufügen“ mit Adresse mandate@."
	if not _posteingang():
		return "Gruppentyp prüfen: Die Mails sollen im eigenen Posteingang ankommen."
	if not _mitglieder_ok():
		return "Mitglieder: Frau Berg und Herr Kaiser."
	if not g["extern"]:
		return "Absender sind Mandanten, also extern: nimmt die Gruppe ihre Mails an?"
	if not test_ok:
		return "Testmail von extern an mandate@ senden (Teams und Gruppen, unten)."
	return "Ticket [N], Hinweis an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	var g := _gruppe()
	if g.is_empty():
		return "Eine Adresse, die an mehrere Personen verteilt, ist eine Verteilerliste. Sie braucht keine Lizenz."
	if not _posteingang():
		return "Eine Wolke-365-Gruppe sammelt Mails im Gruppenpostfach, eine Sicherheitsgruppe hat gar keine Adresse. Die Gruppe löschen und als Verteilerliste neu anlegen."
	if not g["extern"]:
		return "„Personen außerhalb der Organisation dürfen E-Mails an diese Gruppe senden“ ist ab Werk aus – sonst gibt es 550 5.7.133."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	var g := _gruppe()
	match id:
		"fa":
			return true
		"liste":
			return not g.is_empty() and g["typ"] == "Verteilerliste" and _mitglieder_ok()
		"extern":
			return not g.is_empty() and g["extern"]
		"alle":
			return not g.is_empty() and g["mitglieder"].size() >= 4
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
	var g := _gruppe()
	var doc_core: bool = doc.get("fa", false) and doc.get("liste", false) and doc.get("extern", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _nur_mitglieder() and test_ok and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and g["typ"] == "Verteilerliste" and asked.has("wer") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[_posteingang(), "Gruppe mit Adresse mandate@, Zustellung in den eigenen Posteingang"],
		[_mitglieder_ok(), "Frau Berg und Herr Kaiser sind Mitglieder"],
		[_nur_mitglieder(), "Keine weiteren Mitglieder (Mandantenpost ist vertraulich)"],
		[not g.is_empty() and g["extern"], "Externe Absender zugelassen"],
		[test_ok, "Testmail von extern nach der Einrichtung geprüft"],
		[doc_core, "Ticket: Anfrage, Gruppe und externe Absender dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[not g.is_empty() and g["typ"] == "Verteilerliste", "Sonderleistung: passender Typ Verteilerliste (keine Berechtigungen, keine Lizenz)"],
		[asked.has("wer"), "Geklärt, wer die Mails bekommen darf"],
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
	var s := "Fragen: was, wer die Mails bekommen darf (nur Frau Berg und Herr Kaiser), Absender extern, keine Kosten. "
	s += "Admin-PC: Win+R admin.wolke365.de > Teams und Gruppen > Gruppe hinzufügen: Verteilerliste „Mandate“, Alias mandate, "
	s += "Mitglieder k.berg und t.kaiser, „Personen außerhalb der Organisation dürfen E-Mails senden“ anhaken (ab Werk aus, sonst 550 5.7.133). "
	s += "Keine Wolke-365-Gruppe (Mails nur im Gruppenpostfach), keine Lizenz. Testmail von extern an mandate@: bei beiden im Posteingang. "
	s += "Ticket, Kundin: Antworten gehen vom eigenen Postfach aus."
	return s
