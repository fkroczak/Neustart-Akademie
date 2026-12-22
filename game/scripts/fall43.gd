class_name Fall43
extends FallAdmin
## Auftrag 4.3: „Mitarbeiterin verlässt die Firma“ – Offboarding in der Kanzlei Berg: Frau Lorenz (Sekretariat)
## hatte heute ihren letzten Tag. Methode wie im Systemhaus üblich: Konto sofort deaktivieren (nicht löschen:
## Daten, Postfach und Nachvollziehbarkeit bleiben), Kennwort ändern, Gruppenmitgliedschaften entfernen, in die
## OU Ausgeschieden verschieben, Datenübergabe mit der Kanzleileitung klären. Falle: Konto sofort löschen.
## Fehlerkatalog: adm-offboarding. Keine Koordinaten.

const SAM := "s.lorenz"

const FRAGEN_43 := [
	{"id": "wann", "frage": "Ab wann darf Frau Lorenz nicht mehr zugreifen?",
		"antwort": "Ab sofort. Sie war heute zum letzten Mal da und hat sich schon verabschiedet.",
		"notiz": "Konto sofort deaktivieren und Kennwort ändern."},
	{"id": "daten", "frage": "Was soll mit ihren Daten und E-Mails passieren?",
		"antwort": "Frau Wolf übernimmt ihre Aufgaben. Die Akten und Mails müssen also noch da sein.",
		"notiz": "Nicht löschen: Daten und Postfach bleiben, Übergabe an Frau Wolf klären."},
	{"id": "geraete", "frage": "Hatte sie Firmengeräte oder Schlüssel?",
		"antwort": "Ein Diensthandy und den Schlüssel – beides hat sie heute abgegeben.",
		"notiz": "Geräte zurück: Handy beim nächsten Termin zurücksetzen."},
	# Fangfrage
	{"id": "loeschen", "falle": true, "frage": "Soll ich das Konto gleich löschen? Dann ist es sauber weg.",
		"antwort": "Löschen? Und was ist dann mit ihren Mails und Dateien? Die brauchen wir doch noch!",
		"notiz": "Falle: Ein gelöschtes Konto bekommt eine neue SID, Berechtigungen und Zuordnungen sind weg. Erst deaktivieren, löschen frühestens nach der Aufbewahrungsfrist."},
]

const ZEILEN_43 := [
	{"id": "fa", "text": "Auftrag: Offboarding Frau Lorenz (s.lorenz), letzter Arbeitstag heute"},
	{"id": "deakt", "text": "Konto s.lorenz deaktiviert und Kennwort geändert"},
	{"id": "gruppen", "text": "Gruppenmitgliedschaften entfernt, Konto in die OU Ausgeschieden verschoben"},
	{"id": "loesch", "text": "Konto s.lorenz gelöscht"},
	{"id": "daten", "text": "Daten und Postfach gelöscht"},
	{"id": "pruef", "text": "Kontrolle: Eigenschaften von s.lorenz geprüft (deaktiviert, keine Gruppen)"},
	{"id": "kunde", "text": "Mit Frau Berg geklärt: Übergabe von Daten und Postfach an Frau Wolf, Diensthandy zurücksetzen"},
]

var geprueft := false
var kennwort_neu := false


func _init() -> void:
	last_line = "Hallo! Frau Lorenz hat uns heute verlassen. Können Sie ihren Zugang zumachen?"


func auftrag_id() -> String:
	return "4.3"


func titel() -> String:
	return "Auftrag 4.3: „Mitarbeiterin verlässt die Firma“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_43


func ticket_zeilen() -> Array:
	return ZEILEN_43


func ticket_nr() -> String:
	return "#20261222-43"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei Berg. Frau Lorenz aus dem Sekretariat hat heute ihren letzten Tag.", "farbe": Color(0.3, 0.4, 0.55)}


func informieren_text() -> String:
	return "Übergabe besprechen (Daten, Postfach, Diensthandy)"


func inform() -> void:
	informed = true
	add_time(60)
	last_line = "Gut, dann bekommt Frau Wolf Zugriff auf die Ablage und das Postfach. Das Handy bringe ich Ihnen vorbei."
	log_event("Übergabe mit Frau Berg geklärt (Daten, Postfach, Diensthandy)")
	talk_customer()


func _b() -> Variant:
	return domaene.finde(SAM)


func ad_geaendert(art: String, sam: String, _detail: String) -> void:
	if sam != SAM:
		return
	if art == "Kennwort zurückgesetzt":
		kennwort_neu = true
	if art in ["Gruppe entfernt", "Verschoben", "Konto deaktiviert"]:
		geprueft = false
	if art == "Gelöscht":
		malus.append([-20, "Konto gelöscht statt deaktiviert: Daten, Postfach und Berechtigungen der Nachfolgerin sind gefährdet."])


func ad_eigenschaften(sam: String) -> void:
	if sam == SAM:
		geprueft = true


func admin_ziel() -> String:
	var b = _b()
	if b == null:
		return "Konto gelöscht – das lässt sich hier nicht mehr rückgängig machen."
	if b["aktiviert"]:
		return "s.lorenz deaktivieren (und Kennwort ändern)."
	if not b["gruppen"].is_empty() or b["ou"] != Kundendomaene.OU_AUS:
		return "Gruppen entfernen („Mitglied von“), dann in die OU Ausgeschieden verschieben."
	return "Kontrolle (Eigenschaften), Ticket [N], Übergabe mit Frau Berg klären."


func admin_tipp() -> String:
	var b = _b()
	if b != null and b["aktiviert"]:
		return "OU Mitarbeiter > s.lorenz > „Aktivieren/Deaktivieren“. Nicht löschen. Danach „Kennwort zurücksetzen“ (ohne Änderungspflicht)."
	return "„Mitglied von“: Gruppen einzeln entfernen. „Verschieben“: OU Ausgeschieden – so wie Peter Hahn."


func _sauber() -> bool:
	var b = _b()
	return b != null and not b["aktiviert"] and b["gruppen"].is_empty() and b["ou"] == Kundendomaene.OU_AUS


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	var b = _b()
	match id:
		"fa":
			return true
		"deakt":
			return b != null and not b["aktiviert"] and kennwort_neu
		"gruppen":
			return _sauber()
		"loesch":
			return b == null
		"pruef":
			return geprueft and _sauber()
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var b = _b()
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("deakt", false) and doc.get("gruppen", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = b != null and not b["aktiviert"]
	var silver: bool = bronze and _sauber() and kennwort_neu and doc_core and false_claims.is_empty()
	var gold: bool = silver and geprueft and doc.get("pruef", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Zugang gesperrt: Konto deaktiviert (nicht gelöscht)"],
		[kennwort_neu, "Kennwort geändert"],
		[_sauber(), "Gruppen entfernt, OU Ausgeschieden"],
		[doc_core, "Ticket: Auftrag, Deaktivierung und Aufräumen dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[geprueft and doc.get("pruef", false), "Sonderleistung: Ergebnis kontrolliert und dokumentiert"],
		[informed, "Übergabe mit der Kanzleileitung geklärt"],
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
	var s := "Fragen stellen: ab wann, was mit Daten und Mails passiert, Firmengeräte. Nicht löschen. "
	s += "dsa.msc, OU Mitarbeiter, s.lorenz: deaktivieren, Kennwort zurücksetzen (ohne Änderungspflicht), „Mitglied von“: alle Gruppen entfernen, in die OU Ausgeschieden verschieben (wie Peter Hahn). "
	s += "Eigenschaften kontrollieren. Ticket, mit Frau Berg die Übergabe an Frau Wolf klären (Ablage, Postfach), Diensthandy zurücksetzen. Löschen frühestens nach der Aufbewahrungsfrist."
	return s
