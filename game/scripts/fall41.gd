class_name Fall41
extends FallAdmin
## Auftrag 4.1: „Neue Mitarbeiterin“ – Routine-Onboarding in der Kanzlei Berg: Benutzerkonto für Jana Wolf
## (Buchhaltung) anlegen. Namensschema der Domäne: erster Buchstabe Vorname, Punkt, Nachname (j.wolf);
## OU Mitarbeiter; Gruppen wie die Kollegen der Abteilung (Alle Mitarbeiter, Buchhaltung); Startkennwort nach
## Richtlinie mit Änderungspflicht bei der ersten Anmeldung. Falle: Admin-Rechte „damit sie alles installieren
## kann“ (Prinzip der geringsten Rechte). Fehlerkatalog: adm-onboarding. Keine Koordinaten.

const SAM := "j.wolf"

const FRAGEN_41 := [
	{"id": "name", "frage": "Wie heißt die neue Mitarbeiterin genau?",
		"antwort": "Jana Wolf. J-A-N-A, Wolf wie das Tier.",
		"notiz": "Vorname Jana, Nachname Wolf."},
	{"id": "abteilung", "frage": "In welcher Abteilung arbeitet sie, welche Ordner braucht sie?",
		"antwort": "Buchhaltung, zusammen mit Herrn Aydin. Sie braucht dieselben Ordner wie er.",
		"notiz": "Gruppen wie o.aydin: „Alle Mitarbeiter“ und „Buchhaltung“."},
	{"id": "schema", "frage": "Wie sind die Anmeldenamen bei Ihnen aufgebaut?",
		"antwort": "Das haben Sie damals eingerichtet … erster Buchstabe vom Vornamen, Punkt, Nachname. So wie k.berg.",
		"notiz": "Namensschema: v.nachname, also j.wolf. In der OU Mitarbeiter nachsehen."},
	{"id": "start", "frage": "Ab wann soll das Konto gelten?",
		"antwort": "Am Montag um 8 Uhr fängt sie an.",
		"notiz": "Startkennwort mit Änderungspflicht bei der ersten Anmeldung."},
	# Fangfrage
	{"id": "admin", "falle": true, "frage": "Soll ich ihr gleich Admin-Rechte geben, dann kann sie alles selbst installieren?",
		"antwort": "Äh … braucht sie das denn? Herr Aydin hat das auch nicht.",
		"notiz": "Falle: Mitarbeiter bekommen nur die Rechte, die sie für die Arbeit brauchen (geringste Rechte). Domänen-Admins nur für die IT."},
]

const ZEILEN_41 := [
	{"id": "fa", "text": "Auftrag: Benutzerkonto für Jana Wolf (Buchhaltung, Beginn Montag)"},
	{"id": "anlage", "text": "Konto j.wolf in der OU Mitarbeiter angelegt, Kennwortänderung bei der ersten Anmeldung"},
	{"id": "gruppen", "text": "Gruppen „Alle Mitarbeiter“ und „Buchhaltung“ zugewiesen (wie o.aydin)"},
	{"id": "admin", "text": "Mitglied der Domänen-Admins, damit sie Software installieren kann"},
	{"id": "mail", "text": "Postfach und Lizenz in der Cloud eingerichtet"},
	{"id": "pruef", "text": "Kontrolle: Eigenschaften von j.wolf geprüft (OU, Gruppen, Kontostatus)"},
	{"id": "kunde", "text": "Zugangsdaten getrennt übergeben: Anmeldename an Frau Berg, Startkennwort im verschlossenen Umschlag"},
]

var geprueft := false     ## Eigenschaften von j.wolf nach dem Zuweisen der Gruppen angesehen
var vorbild := false      ## Gruppen eines Kollegen (o.aydin) angesehen


func _init() -> void:
	last_line = "Guten Tag! Am Montag fängt bei uns eine neue Kollegin an. Können Sie ihr ein Konto einrichten?"


func auftrag_id() -> String:
	return "4.1"


func titel() -> String:
	return "Auftrag 4.1: „Neue Mitarbeiterin“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_41


func ticket_zeilen() -> Array:
	return ZEILEN_41


func ticket_nr() -> String:
	return "#20261222-41"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei Berg (8 Arbeitsplätze, Domäne kanzlei-berg.local). Das Systemhaus betreut die IT per Wartungsvertrag.", "farbe": Color(0.3, 0.4, 0.55)}


func informieren_text() -> String:
	return "Zugangsdaten übergeben (Anmeldename mündlich, Startkennwort im Umschlag)"


func inform() -> void:
	informed = true
	add_time(60)
	last_line = "Anmeldename j.wolf, Kennwort im Umschlag – das gebe ich ihr am Montag. Danke!"
	log_event("Zugangsdaten getrennt übergeben")
	talk_customer()


func _neu() -> Variant:
	return domaene.finde(SAM)


func ad_geaendert(art: String, sam: String, detail: String) -> void:
	if sam == SAM and art in ["Gruppe hinzugefügt", "Gruppe entfernt"]:
		geprueft = false
	if detail == "Domänen-Admins" and art == "Gruppe hinzugefügt":
		malus.append([-15, "Domänen-Admin-Rechte an eine Mitarbeiterin vergeben (geringste Rechte!)."])


func ad_eigenschaften(sam: String) -> void:
	if sam == "o.aydin":
		vorbild = true
	if sam == SAM:
		geprueft = true


# ---------------------------------------------------------------- Hinweise

func admin_ziel() -> String:
	var b = _neu()
	if b == null:
		return "OU Mitarbeiter: „Neuer Benutzer“ – Namensschema wie die Kollegen."
	if not ("Buchhaltung" in b["gruppen"] and "Alle Mitarbeiter" in b["gruppen"]):
		return "„Mitglied von“: dieselben Gruppen wie Herr Aydin."
	if not geprueft:
		return "Eigenschaften von j.wolf kontrollieren."
	return "Ticket [N], Zugangsdaten an Frau Berg, Rückmeldung am Tresen."


func admin_tipp() -> String:
	var b = _neu()
	if b == null:
		return "Namensschema: k.berg, t.kaiser … also j.wolf. Kennwort: mindestens 10 Zeichen, drei Zeichenarten, Haken „muss Kennwort ändern“ lassen."
	if not ("Buchhaltung" in b["gruppen"]):
		return "j.wolf markieren > „Mitglied von“ > Gruppe wählen > „Hinzufügen“. Vorbild: Eigenschaften von o.aydin."
	return super()


# ---------------------------------------------------------------- Bewertung

func _konto_ok(b) -> bool:
	return b != null and b["aktiviert"] and b["ou"] == Kundendomaene.OU_MA and "Buchhaltung" in b["gruppen"]


func _doc_truth(id: String, _good: int, _r: bool) -> bool:
	var b = _neu()
	match id:
		"fa":
			return true
		"anlage":
			return b != null and b["ou"] == Kundendomaene.OU_MA and b["aendern"]
		"gruppen":
			return b != null and "Buchhaltung" in b["gruppen"] and "Alle Mitarbeiter" in b["gruppen"]
		"admin":
			return b != null and "Domänen-Admins" in b["gruppen"]
		"pruef":
			return geprueft
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var b = _neu()
	# irgendein Konto für Jana Wolf (auch mit falschem Anmeldenamen)?
	var jana = null
	for x in domaene.benutzer:
		if x["vorname"].to_lower() == "jana" and x["nachname"].to_lower() == "wolf":
			jana = x
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var schema: bool = b != null
	var rechte_ok: bool = jana != null and "Domänen-Admins" not in jana["gruppen"]
	var gruppen_ok: bool = jana != null and "Alle Mitarbeiter" in jana["gruppen"] and "Buchhaltung" in jana["gruppen"]
	var doc_core: bool = doc.get("fa", false) and doc.get("anlage", false) and doc.get("gruppen", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _konto_ok(jana)
	var silver: bool = bronze and schema and b["aendern"] and gruppen_ok and rechte_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and geprueft and doc.get("pruef", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Konto für Jana Wolf aktiv, OU Mitarbeiter, Zugriff Buchhaltung"],
		[schema, "Namensschema eingehalten (j.wolf)"],
		[b != null and b["aendern"], "Kennwortänderung bei der ersten Anmeldung"],
		[gruppen_ok, "Gruppen wie die Kollegen: Alle Mitarbeiter, Buchhaltung"],
		[rechte_ok, "Keine Admin-Rechte (geringste Rechte)"],
		[doc_core, "Ticket: Auftrag, Anlage und Gruppen dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[geprueft and doc.get("pruef", false), "Sonderleistung: Konto zum Schluss kontrolliert und dokumentiert"],
		[informed, "Zugangsdaten getrennt übergeben"],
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
	var s := "Fragen stellen: Name, Abteilung (wie Herr Aydin), Namensschema, Beginn. Keine Admin-Rechte anbieten. "
	s += "Admin-PC auf Werkbank 2 starten, Win+R > dsa.msc. OU Mitarbeiter: Schema an den Kollegen ablesen (k.berg, o.aydin). "
	s += "„Neuer Benutzer“: Jana, Wolf, j.wolf, Startkennwort nach Richtlinie (10 Zeichen, drei Zeichenarten), Haken „muss Kennwort ändern“. "
	s += "„Mitglied von“: Alle Mitarbeiter und Buchhaltung (Vorbild: Eigenschaften von o.aydin). Eigenschaften von j.wolf kontrollieren. "
	s += "Ticket, Zugangsdaten getrennt übergeben (Name mündlich, Kennwort im Umschlag), Rückmeldung."
	return s
