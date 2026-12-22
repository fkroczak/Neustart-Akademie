class_name Fall416
extends FallAdmin
## Auftrag 4.16: „Besprechungsraum soll im Kalender buchbar sein“ – Routineauftrag der Kanzlei Berg: Das neue
## Mandantenzimmer im Erdgeschoss (8 Plätze) soll man in Einladungen wie einen Teilnehmer buchen können;
## Doppelbuchungen sollen automatisch abgelehnt werden. Methode: Wolke 365 Admin Center > Räume und Ausstattung >
## Raum hinzufügen (Raumpostfach, keine Lizenz), Kapazität und Ort, Buchungsoptionen prüfen, Testbuchung mit zwei
## überlappenden Anfragen. Fallen: neue Lizenz kaufen, „Konflikte zulassen“, automatische Annahme aus.
## Fehlerkatalog: adm-raumpostfach. Keine Koordinaten.

const ADRESSE := "mandantenzimmer@kanzlei-berg.de"
const KAPAZITAET := 8

const FRAGEN_416 := [
	{"id": "was", "frage": "Was genau brauchen Sie?",
		"antwort": "Unser neues Mandantenzimmer soll man in Kalender-Einladungen auswählen können, so wie einen Teilnehmer. Bisher hängt ein Zettel an der Tür.",
		"notiz": "Raum im Kalender buchbar: Raumpostfach im Admin Center (Räume und Ausstattung)."},
	{"id": "details", "frage": "Wie viele Plätze hat der Raum, und wo ist er?",
		"antwort": "Acht Plätze, im Erdgeschoss neben dem Empfang. Adresse am besten mandantenzimmer@.",
		"notiz": "Kapazität 8, Ort „Erdgeschoss“, Alias mandantenzimmer."},
	{"id": "doppelt", "frage": "Was soll passieren, wenn zwei gleichzeitig buchen?",
		"antwort": "Wer zuerst bucht, hat den Raum. Der Zweite soll sofort eine Absage bekommen. Letzte Woche saßen zwei Mandanten gleichzeitig im Flur.",
		"notiz": "Überschneidungen automatisch ablehnen, Anfragen automatisch annehmen (keiner verwaltet den Raum)."},
	# Fangfrage
	{"id": "lizenz", "falle": true, "frage": "Für den Raum brauchen wir eine weitere Lizenz, die bestelle ich mit, ja?",
		"antwort": "Noch eine Lizenz? Für ein Zimmer? Das klingt komisch.",
		"notiz": "Falle: Raumpostfächer brauchen keine Lizenz."},
]

const ZEILEN_416 := [
	{"id": "fa", "text": "Anfrage: Mandantenzimmer (EG, 8 Plätze) im Kalender buchbar machen"},
	{"id": "raum", "text": "Raumpostfach „Mandantenzimmer“ (mandantenzimmer@kanzlei-berg.de) angelegt, Kapazität 8, Ort Erdgeschoss"},
	{"id": "lizenz", "text": "Zusätzliche Lizenz für den Raum gekauft"},
	{"id": "optionen", "text": "Buchungsoptionen: Anfragen automatisch annehmen, Überschneidungen ablehnen"},
	{"id": "test1", "text": "Testbuchung: erste Anfrage angenommen, überlappende zweite automatisch abgelehnt"},
	{"id": "kunde", "text": "Frau Berg informiert: Raum in der Einladung über „Raum hinzufügen“ wählen"},
]

var w: KundenWolke = null
var test_ok := false
var test_gemacht := false


func _init() -> void:
	ad_geoeffnet_flag = true   # gearbeitet wird im Admin Center
	last_line = "Hallo! Wir haben ein neues Mandantenzimmer. Kann man das im Kalender buchbar machen?"


func auftrag_id() -> String:
	return "4.16"


func titel() -> String:
	return "Auftrag 4.16: „Besprechungsraum soll im Kalender buchbar sein“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_416


func ticket_zeilen() -> Array:
	return ZEILEN_416


func ticket_nr() -> String:
	return "#20261222-416"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei Berg. Das neue Mandantenzimmer soll im Kalender buchbar sein.", "farbe": Color(0.3, 0.4, 0.55)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	w = d.wolke
	return d


func informieren_text() -> String:
	return "Hinweis: Raum in der Einladung über „Raum hinzufügen“"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "In der Einladung auf „Raum hinzufügen“ – und wer zu spät kommt, bekommt eine Absage. Prima, der Zettel kommt ab!"
	log_event("Frau Berg informiert (Raum in Einladungen wählen)")
	talk_customer()


func wolke_geaendert(art: String, upn: String, detail: String) -> void:
	if art.begins_with("Raum"):
		test_ok = false
	elif art == "Testbuchung" and upn == ADRESSE:
		test_gemacht = true
		test_ok = _behoben() and detail == "angenommen / abgelehnt"


func _raum() -> Dictionary:
	for n in w.raeume:
		if w.raeume[n]["adresse"] == ADRESSE:
			return w.raeume[n]
	return {}


func _angaben_ok() -> bool:
	var r := _raum()
	return not r.is_empty() and r["kapazitaet"] == KAPAZITAET and "erdgeschoss" in str(r["ort"]).to_lower().replace("eg", "erdgeschoss")


func _behoben() -> bool:
	var r := _raum()
	return not r.is_empty() and r["auto"] and not r["konflikte"]


func _ursache_bekannt() -> bool:
	return not _raum().is_empty()


func admin_ziel() -> String:
	var r := _raum()
	if r.is_empty():
		return "Win+R > admin.wolke365.de > Räume und Ausstattung > „Raum hinzufügen“ (mandantenzimmer@)."
	if not _angaben_ok():
		return "Kapazität und Ort eintragen (Buchungsoptionen): Danach filtern Kollegen in der Raumsuche."
	if not _behoben():
		return "Buchungsoptionen: Wer zuerst bucht, hat den Raum."
	if not test_ok:
		return "Testbuchung mit zwei überlappenden Anfragen."
	return "Ticket [N], Hinweis an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	var r := _raum()
	if r.is_empty():
		return "Ein buchbarer Raum ist ein Raumpostfach. Es braucht keine Lizenz und keinen Benutzer."
	if not _behoben():
		return "Ohne automatische Annahme bleiben Anfragen „vorläufig“; mit „Konflikte zulassen“ gibt es Doppelbuchungen."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"raum":
			return _angaben_ok()
		"optionen":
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
	var doc_core: bool = doc.get("fa", false) and doc.get("raum", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _angaben_ok() and test_ok and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and asked.has("doppelt") and doc.get("optionen", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Raumpostfach mandantenzimmer@ nimmt automatisch an und lehnt Überschneidungen ab"],
		[_angaben_ok(), "Kapazität 8 und Ort Erdgeschoss eingetragen"],
		[test_ok, "Testbuchung: zweite, überlappende Anfrage abgelehnt"],
		[doc_core, "Ticket: Anfrage und Raum dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[asked.has("doppelt") and doc.get("optionen", false), "Sonderleistung: Buchungsregeln geklärt und dokumentiert"],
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
	var s := "Fragen: was (Raum in Einladungen wählbar), Plätze und Ort (8, Erdgeschoss), was bei Überschneidung passiert (zweite Anfrage absagen). Keine Lizenz kaufen. "
	s += "Admin-PC: Win+R admin.wolke365.de > Räume und Ausstattung > Raum hinzufügen: „Mandantenzimmer“, Alias mandantenzimmer, Kapazität 8, Ort Erdgeschoss. "
	s += "Buchungsoptionen prüfen: automatisch annehmen (sonst bleibt alles „vorläufig“), Konflikte nicht zulassen. "
	s += "Testbuchung mit zwei überlappenden Anfragen: erste angenommen, zweite abgelehnt. Ticket, Kundin: in der Einladung „Raum hinzufügen“."
	return s
