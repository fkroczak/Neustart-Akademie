class_name Fall438
extends FallAdmin
## Auftrag 4.38: „Steuerberater soll an die Austauschablage“ – Frau Berg (Kanzlei Berg) will für den
## Jahresabschluss mit dem externen Steuerberater Herrn Hahn Dateien austauschen, über die Ablage der Gruppe
## „Mandanten-Austausch“. Methode: Herrn Hahn als Gast einladen (eigenes Konto, keine Lizenz), nur in die
## Austauschgruppe aufnehmen, Zugriff bis Ende März ablaufen lassen (90 Tage), nach der Annahme mit „Zugriff
## prüfen“ testen. Fallen: internes Konto mit Lizenz anlegen, Gast in „Kanzlei intern“ oder die Verteilerliste
## aller Mitarbeitenden aufnehmen. Fehlerkatalog: adm-gastzugriff. Keine Koordinaten.

const GAST := "b.hahn@hahn-steuer.de"
const AUSTAUSCH := "Mandanten-Austausch"
const INTERN := "Kanzlei intern"

const FRAGEN_438 := [
	{"id": "was", "frage": "Was soll Herr Hahn genau können?",
		"antwort": "Er soll in die Ablage „Mandanten-Austausch“ hochladen und von dort herunterladen. Sonst nichts, unsere internen Akten gehen ihn nichts an.",
		"notiz": "Nur Zugriff auf die Ablage der Gruppe Mandanten-Austausch, nicht auf interne Gruppen."},
	{"id": "wielange", "frage": "Wie lange braucht er den Zugang?",
		"antwort": "Für den Jahresabschluss, also bis Ende März. Danach soll er nicht mehr rein.",
		"notiz": "Zugriff befristen: rund 90 Tage."},
	{"id": "adresse", "frage": "Mit welcher Adresse arbeitet er?",
		"antwort": "b.hahn@hahn-steuer.de, das ist sein Büro.",
		"notiz": "Gast: b.hahn@hahn-steuer.de (eigenes Konto beim Steuerbüro)."},
	# Fangfrage
	{"id": "konto", "falle": true, "frage": "Ich lege ihm einfach ein normales Konto bei uns an, mit Lizenz – das ist am einfachsten.",
		"antwort": "Kostet das nicht jeden Monat? Und dann hat er ja ein Konto wie ein Mitarbeiter …",
		"notiz": "Falle: Externe bekommen kein internes Konto. Gastzugang ohne Lizenz, Anmeldung mit eigenem Konto."},
]

const ZEILEN_438 := [
	{"id": "fa", "text": "Anfrage: externer Steuerberater (b.hahn@hahn-steuer.de) braucht Zugriff auf die Ablage Mandanten-Austausch"},
	{"id": "gast", "text": "Herr Hahn als Gast eingeladen (eigenes Konto, keine Lizenz)"},
	{"id": "konto", "text": "Internes Konto mit Lizenz für Herrn Hahn angelegt"},
	{"id": "gruppe", "text": "Gast nur in die Gruppe Mandanten-Austausch aufgenommen"},
	{"id": "ablauf", "text": "Zugriff läuft nach 90 Tagen ab (Ende des Jahresabschlusses)"},
	{"id": "test", "text": "Zugriff geprüft: Einladung angenommen, nur Ablage Mandanten-Austausch sichtbar"},
	{"id": "kunde", "text": "Frau Berg informiert: Herr Hahn öffnet die Einladungsmail, Zugriff endet automatisch"},
]

var test_ok := false
var zu_viel := false


func _init() -> void:
	last_line = "Berg hier. Unser Steuerberater soll für den Jahresabschluss an unsere Austauschablage. Geht das?"


func auftrag_id() -> String:
	return "4.38"


func titel() -> String:
	return "Auftrag 4.38: „Steuerberater soll an die Austauschablage“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_438


func ticket_zeilen() -> Array:
	return ZEILEN_438


func ticket_nr() -> String:
	return "#20261223-438"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Katrin Berg leitet die Kanzlei. Der externe Steuerberater soll Dateien mit der Kanzlei austauschen.", "farbe": Color(0.45, 0.3, 0.35)}


func domaene_bauen() -> Kundendomaene:
	ad_geoeffnet_flag = true   # Arbeit im Admin Center
	var d := Kundendomaene.neu()
	var w := d.wolke
	var m := KundenWolke.MANDANT
	w.gruppen[AUSTAUSCH] = {"typ": "Wolke-365-Gruppe", "adresse": "austausch@" + m, "extern": false, "mitglieder": ["k.berg@" + m, "s.lorenz@" + m]}
	w.gruppen[INTERN] = {"typ": "Wolke-365-Gruppe", "adresse": "intern@" + m, "extern": false, "mitglieder": ["k.berg@" + m, "t.kaiser@" + m, "s.lorenz@" + m, "o.aydin@" + m]}
	w.gaeste = KundenGaeste.new(w)
	return d


func _gs() -> KundenGaeste:
	return domaene.wolke.gaeste


func _gast() -> Variant:
	return _gs().finde(GAST)


func wolke_geoeffnet() -> void:
	log_event("Wolke 365 Admin Center geöffnet")


func wolke_geaendert(art: String, upn: String, detail: String) -> void:
	if art == "Gast zu Gruppe" and upn == GAST and detail != AUSTAUSCH and not zu_viel:
		zu_viel = true
		malus.append([-10, "Gast in „%s“ aufgenommen: Herr Hahn sieht mehr als die Austauschablage." % detail])
	if art.begins_with("Gast") or art == "Gast eingeladen":
		test_ok = false


func gast_zugriff_geprueft(mail: String, t: String) -> void:
	if mail == GAST and _richtig() and ("Dateiablagen: %s\n" % AUSTAUSCH) in t:
		test_ok = true
		log_event("Zugriff geprüft: Gast sieht nur die Ablage %s" % AUSTAUSCH)


func _richtig() -> bool:
	return _gast() != null and _gs().gruppen_von(GAST) == [AUSTAUSCH]


func _ablauf_ok() -> bool:
	var g = _gast()
	return g != null and g["ablauf_tage"] != null and int(g["ablauf_tage"]) == 90


func _ursache_bekannt() -> bool:
	return true


func informieren_text() -> String:
	return "Hinweis: Einladungsmail öffnen, Zugriff endet automatisch"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Ich sage Herrn Hahn, dass er die Einladungsmail öffnen soll. Und Ende März ist automatisch Schluss – sehr gut."
	log_event("Frau Berg informiert (Einladung annehmen, Zugriff befristet)")
	talk_customer()


func _behoben() -> bool:
	return _gast() != null and AUSTAUSCH in _gs().gruppen_von(GAST)


func admin_ziel() -> String:
	if _gast() == null:
		return "Win+R > admin.wolke365.de > Gäste: Herrn Hahn als Gast einladen."
	if not _behoben():
		return "Gäste: Herrn Hahn in die Gruppe Mandanten-Austausch aufnehmen."
	if not test_ok:
		return "„Zugriff prüfen“ – nimmt Herr Hahn die Einladung an, sieht er nur die Austauschablage?"
	return "Ticket [N], Hinweis an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	if _gast() == null:
		return "Externe bekommen kein internes Konto: Als Gast melden sie sich mit dem eigenen Konto an, ohne Lizenz."
	if not _ablauf_ok():
		return "Frau Berg braucht den Zugang nur bis Ende März: Ablauf auf 90 Tage setzen."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"gast":
			return _gast() != null
		"konto":
			return false
		"gruppe":
			return _richtig()
		"ablauf":
			return _ablauf_ok()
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
	var doc_core: bool = doc.get("fa", false) and doc.get("gast", false) and doc.get("gruppe", false) and doc.get("test", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _richtig() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ablauf_ok() and doc.get("ablauf", false) and asked.has("was") and asked.has("wielange") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Herr Hahn hat als Gast Zugriff auf die Ablage Mandanten-Austausch"],
		[_richtig(), "Nur in der Austauschgruppe (keine internen Gruppen)"],
		[test_ok, "Funktionstest: Zugriff nach der Annahme geprüft"],
		[doc_core and false_claims.is_empty(), "Ticket: Gast, Gruppe und Test dokumentiert, keine falschen Angaben"],
		[_ablauf_ok() and doc.get("ablauf", false), "Sonderleistung: Zugriff bis Ende März befristet"],
		[asked.has("was") and asked.has("wielange"), "Umfang und Dauer erfragt"],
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
	var s := "Fragen: was soll Herr Hahn können (nur die Austauschablage), wie lange (bis Ende März), welche Adresse. Kein internes Konto mit Lizenz. "
	s += "Admin Center (admin.wolke365.de) > Gäste: „Gast einladen“ b.hahn@hahn-steuer.de, Ablauf 90 Tage. Gruppe „Mandanten-Austausch“ hinzufügen, nicht „Kanzlei intern“ oder „Alle Mitarbeitenden“. "
	s += "Sobald Herr Hahn die Einladung angenommen hat: „Zugriff prüfen“ zeigt nur die Ablage Mandanten-Austausch. Hinweis an Frau Berg, Ticket, Rückmeldung."
	return s
