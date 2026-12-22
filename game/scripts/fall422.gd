class_name Fall422
extends FallAdmin
## Auftrag 4.22: „Wer hat bei uns eigentlich Admin-Rechte?“ – Die Cyberversicherung der Kanzlei Berg fragt im
## Jahresfragebogen, wer Domänen-Admin ist. In der Gruppe stehen außer dem Systemhaus-Konto noch Herr Kaiser
## (einmal für eine Druckerinstallation aufgenommen), das Praktikantenkonto p.neumann (Praktikum längst vorbei,
## Konto noch aktiv) und das Dienstkonto svc.backup der Datensicherung. Methode: Mitglieder lesen (dsa.msc,
## Container „Users“ > Domänen-Admins > Mitglieder), jedes Konto mit der Kundin klären, Unnötiges entfernen,
## altes Konto deaktivieren (nicht löschen), Gegenprobe. Fallen: Gruppe leeren (Systemhaus sperrt sich aus),
## svc.backup ohne Ersatz entfernen (Datensicherung scheitert). Fehlerkatalog: adm-admin-review. Keine Koordinaten.

const GRUPPE := "Domänen-Admins"
const SOLL := ["adm.systemhaus", "svc.backup"]

const FRAGEN_422 := [
	{"id": "was", "frage": "Worum geht es genau?",
		"antwort": "Unsere Cyberversicherung will wissen, wer bei uns Administratorrechte hat. Ich dachte: nur Sie. Können Sie das prüfen und aufräumen?",
		"notiz": "Berechtigungsprüfung: Mitglieder der Gruppe Domänen-Admins ermitteln und bereinigen, Liste für den Versicherungsfragebogen."},
	{"id": "kaiser", "frage": "Braucht Herr Kaiser Administratorrechte?",
		"antwort": "Herr Kaiser? Der hat mal einen Drucker selbst eingerichtet, da hat ihn Ihr Kollege wohl kurz hineingenommen. Braucht er nicht.",
		"notiz": "t.kaiser: nur für eine Druckerinstallation aufgenommen, entfernen."},
	{"id": "neumann", "frage": "Ist Herr Neumann noch bei Ihnen beschäftigt?",
		"antwort": "Paul Neumann? Das war unser Praktikant, bis März 2025. Hat der etwa noch ein Konto?",
		"notiz": "p.neumann: Praktikum beendet 03/2025. Konto deaktivieren (nicht löschen), aus Domänen-Admins entfernen."},
	{"id": "backup", "frage": "Wofür ist das Konto svc.backup?",
		"antwort": "Das hat Ihr Kollege für die nächtliche Datensicherung angelegt. Die muss unbedingt weiterlaufen!",
		"notiz": "svc.backup: Dienstkonto der Datensicherung. Nicht ohne Ersatz entfernen; Empfehlung: eigene Rechte statt Domänen-Admin (eigenes Projekt)."},
	# Fangfrage
	{"id": "leeren", "falle": true, "frage": "Am sichersten leere ich die Admin-Gruppe komplett, oder?",
		"antwort": "Kann dann überhaupt noch jemand den Server verwalten? Und läuft die Sicherung dann noch?",
		"notiz": "Falle: ohne Admin-Konto ist die Domäne nicht mehr verwaltbar, die Datensicherung scheitert."},
]

const ZEILEN_422 := [
	{"id": "fa", "text": "Anfrage: Fragebogen der Cyberversicherung – wer hat Administratorrechte? (Frau Berg)"},
	{"id": "befund", "text": "Bestand Domänen-Admins: adm.systemhaus, svc.backup, t.kaiser, p.neumann (Praktikant, Konto aktiv)"},
	{"id": "kaiser", "text": "t.kaiser aus Domänen-Admins entfernt"},
	{"id": "neumann", "text": "p.neumann deaktiviert und aus Domänen-Admins entfernt"},
	{"id": "leer", "text": "Gruppe Domänen-Admins geleert"},
	{"id": "backup", "text": "svc.backup bleibt vorerst (Datensicherung); Empfehlung: eigenes Dienstkonto mit minimalen Rechten"},
	{"id": "test1", "text": "Gegenprobe: Domänen-Admins = adm.systemhaus, svc.backup"},
	{"id": "kunde", "text": "Frau Berg informiert: Liste für den Fragebogen, Admin-Rechte nur über das Systemhaus"},
]

var befund := false          ## Mitglieder vor der ersten Änderung gelesen
var gegenprobe := false      ## Mitglieder nach der letzten Änderung gelesen und = SOLL
var ausgesperrt := false
var backup_weg := false
var geloescht := false


func _init() -> void:
	last_line = "Hallo! Unsere Versicherung will wissen, wer bei uns Admin-Rechte hat. Können Sie das prüfen?"


func auftrag_id() -> String:
	return "4.22"


func titel() -> String:
	return "Auftrag 4.22: „Wer hat bei uns Admin-Rechte?“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_422


func ticket_zeilen() -> Array:
	return ZEILEN_422


func ticket_nr() -> String:
	return "#20261222-422"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei und entscheidet über Rechte.", "farbe": Color(0.35, 0.3, 0.5)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	d.finde("t.kaiser")["gruppen"].append(GRUPPE)
	d.benutzer.append(Kundendomaene._b("Paul", "Neumann", "p.neumann", "Users", ["Alle Mitarbeiter", GRUPPE], "Praktikant"))
	d.benutzer.append(Kundendomaene._b("Datensicherung", "Dienst", "svc.backup", "Users", [GRUPPE], "Dienstkonto Datensicherung (nächtlich)"))
	return d


func _mitglieder() -> Array:
	return domaene.mitglieder(GRUPPE)


func _ist_soll() -> bool:
	var m := _mitglieder()
	m.sort()
	var s := SOLL.duplicate()
	s.sort()
	return m == s


func mitglieder_gelesen(gruppe: String, m: Array) -> void:
	if gruppe != GRUPPE:
		return
	if not befund and "p.neumann" in m and "t.kaiser" in m:
		befund = true
		log_event("Domänen-Admins gelesen: %s" % ", ".join(m))
	if _ist_soll() and _neumann_ok():
		gegenprobe = true


func ad_geaendert(art: String, sam: String, detail: String) -> void:
	gegenprobe = false
	if art == "Gruppe entfernt" and detail == GRUPPE:
		if sam == "adm.systemhaus" and not ausgesperrt:
			ausgesperrt = true
			malus.append([-20, "adm.systemhaus aus Domänen-Admins entfernt: Das Systemhaus kann die Domäne nicht mehr verwalten."])
		elif sam == "svc.backup" and not backup_weg:
			backup_weg = true
			malus.append([-15, "svc.backup ohne Ersatz entfernt: Die nächtliche Datensicherung scheitert."])
	if art == "Gelöscht" and sam == "p.neumann":
		geloescht = true
	if art == "Gelöscht" and sam in SOLL:
		malus.append([-20, "Konto %s gelöscht." % sam])


func _neumann_ok() -> bool:
	var b = domaene.finde("p.neumann")
	return b != null and not b["aktiviert"] and not GRUPPE in b["gruppen"]


func _kaiser_ok() -> bool:
	return not "t.kaiser" in _mitglieder() and domaene.finde("t.kaiser") != null


func _behoben() -> bool:
	return _kaiser_ok() and not "p.neumann" in _mitglieder()


func _ursache_bekannt() -> bool:
	return befund or _behoben()


func informieren_text() -> String:
	return "Liste für den Fragebogen übergeben"


func inform() -> void:
	informed = true
	add_time(60)
	last_line = "Also nur noch Ihr Systemhaus-Konto und die Datensicherung. Das trage ich so ein. Danke!"
	log_event("Frau Berg informiert (Liste Domänen-Admins)")
	talk_customer()


func admin_ziel() -> String:
	if not befund:
		return "dsa.msc: Container „Users“ > Domänen-Admins > „Mitglieder“: Wer ist drin?"
	if not _behoben():
		return "Mit Frau Berg klären, wer Admin-Rechte braucht; Unnötige aus Domänen-Admins entfernen."
	if not _neumann_ok():
		return "Altes Praktikantenkonto p.neumann deaktivieren (nicht löschen)."
	if not gegenprobe:
		return "Gegenprobe: Mitglieder von Domänen-Admins erneut ansehen."
	return "Ticket [N], Liste an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	if not befund:
		return "Gruppen liegen wie im Original im Container „Users“. Gruppe markieren, „Mitglieder“."
	if not _behoben():
		return "Jedes Konto klären: Wer braucht wirklich Admin-Rechte? Dienstkonten nicht ohne Ersatz entfernen."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"kaiser":
			return _kaiser_ok()
		"neumann":
			return _neumann_ok()
		"leer":
			return _mitglieder().is_empty()
		"backup":
			return "svc.backup" in _mitglieder()
		"test1":
			return gegenprobe
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("kaiser", false) and doc.get("neumann", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben() and not ausgesperrt
	var silver: bool = bronze and _neumann_ok() and _ist_soll() and not geloescht and gegenprobe and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and befund and doc.get("befund", false) and doc.get("backup", false) and asked.has("kaiser") and asked.has("neumann") and asked.has("backup") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[_behoben(), "t.kaiser und p.neumann haben keine Admin-Rechte mehr"],
		[_neumann_ok() and not geloescht, "Praktikantenkonto deaktiviert (nicht gelöscht)"],
		[_ist_soll(), "Systemhaus-Konto und Datensicherung bleiben verwaltbar"],
		[gegenprobe, "Gegenprobe: Mitglieder nach der Änderung gelesen"],
		[doc_core, "Ticket: Anfrage und Änderungen dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[befund and doc.get("befund", false) and doc.get("backup", false), "Sonderleistung: Bestand vorher dokumentiert, Empfehlung zu svc.backup"],
		[informed, "Kundin informiert (Liste für den Fragebogen)"],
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
	var s := "Fragen: Worum geht es (Versicherung), braucht Herr Kaiser Admin-Rechte (nein), ist Herr Neumann noch da (Praktikum bis 03/2025), wofür ist svc.backup (Datensicherung). "
	s += "dsa.msc > Users > Domänen-Admins > „Mitglieder“: Bestand dokumentieren. t.kaiser und p.neumann entfernen, p.neumann deaktivieren (nicht löschen). "
	s += "adm.systemhaus und svc.backup bleiben; für svc.backup ein eigenes Projekt empfehlen (Dienstkonto mit minimalen Rechten). "
	s += "Gegenprobe der Mitglieder, Ticket, Liste an Frau Berg. Prinzip: Admin-Rechte nur, wer sie für seine Aufgabe braucht, und regelmäßig prüfen."
	return s
