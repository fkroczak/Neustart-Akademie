class_name Skills
extends RefCounted
## Erfahrung und Skillbaum (Konzept Abschnitt 11.2). Jeder abgeschlossene Auftrag bringt
## Erfahrungspunkte (XP), Gold mehr als Silber mehr als Bronze; lange Aufträge zählen mehr.
## Jede neue Stufe bringt einen Skillpunkt. Skills wirken spielmechanisch: Sie verkürzen bestimmte
## Handgriffe (Arbeitsart von Game.add_time(sek, art)), zeigen Fangfragen oder ändern Lohn und Ruf.
## zeit() verrechnet Skills und gekaufte Werkzeuge (Werkzeuge.faktor()).
## Gespeichert in user://skills.cfg; keine Koordinaten.

## XP je Medaille bei einem Auftrag mit 30 min Richtzeit
const XP_MEDAILLE := {"gold": 100, "silber": 60, "bronze": 30, "keine": 5}
## Wiederholte Aufträge ohne bessere Medaille bringen nur diesen Anteil
const XP_WIEDERHOLUNG := 0.25
## XP von Stufe n nach n + 1: GRUND + ZUWACHS × (n − 1)
const XP_GRUND := 100
const XP_ZUWACHS := 50

## Die sechs Bäume aus dem Konzept, in Anzeigereihenfolge
const BAEUME := ["hardware", "diagnose", "software", "netzwerk", "service", "sicherheit"]
const BAUM_NAMEN := {"hardware": "Hardware", "diagnose": "Diagnose", "software": "Software/OS",
	"netzwerk": "Netzwerk", "service": "Service & Kommunikation", "sicherheit": "Arbeitssicherheit"}

## Skills: Baum, Reihe im Baum (0 = Einstieg), Voraussetzung, Mindeststufe, Wirkung.
## zeit: Faktoren je Arbeitsart (siehe Game.add_time); weitere Wirkungen prüft der Code über hat().
const KATALOG := [
	{"id": "montage1", "baum": "hardware", "reihe": 0, "name": "Montage I", "stufe": 2, "zeit": {"schrauben": 0.85},
		"text": "Gehäuse öffnen, Schrauben, Ein- und Ausbau: 15 % schneller."},
	{"id": "montage2", "baum": "hardware", "reihe": 1, "name": "Montage II", "stufe": 4, "vor": "montage1", "zeit": {"schrauben": 0.8},
		"text": "Noch einmal 20 % schneller beim Schrauben (zusammen 32 %)."},
	{"id": "kuehlung", "baum": "hardware", "reihe": 2, "name": "Kühlung", "stufe": 5, "vor": "montage1", "zeit": {"reinigen": 0.75},
		"text": "Kühler und Lüfter reinigen, alte Wärmeleitpaste entfernen: 25 % schneller."},
	{"id": "sicht", "baum": "diagnose", "reihe": 0, "name": "Sichtprüfung", "stufe": 2, "zeit": {"sicht": 0.4},
		"text": "Nahansicht [F] kostet 2 s statt 5 s: Wer weiß, wohin er schaut, sieht schneller."},
	{"id": "messtechnik", "baum": "diagnose", "reihe": 1, "name": "Messtechnik", "stufe": 3, "vor": "sicht", "zeit": {"messen": 0.7},
		"text": "Messungen mit Multimeter und Netzteiltester: 30 % schneller."},
	{"id": "ausschluss", "baum": "diagnose", "reihe": 2, "name": "Ausschlussverfahren", "stufe": 5, "vor": "sicht", "zeit": {"tipp": 0.5},
		"text": "Ein Tipp [T] kostet nur 15 s statt 30 s."},
	{"id": "tastenkuerzel", "baum": "software", "reihe": 0, "name": "Tastenkürzel", "stufe": 2, "zeit": {"eingabe": 0.9},
		"text": "Tippen und Klicken am PC 10 % schneller (zusätzlich zur Tastatur)."},
	{"id": "imaging", "baum": "software", "reihe": 1, "name": "Deployment/Imaging", "stufe": 4, "vor": "tastenkuerzel", "zeit": {"boot": 0.75},
		"text": "Diagnose-Werkzeuge vom Boot-Stick laden 25 % schneller."},
	{"id": "verkabelung", "baum": "netzwerk", "reihe": 0, "name": "Verkabelung", "stufe": 2, "zeit": {"netz": 0.6},
		"text": "Kabeltest mit dem Kabeltester 40 % schneller."},
	{"id": "fragetechnik", "baum": "service", "reihe": 0, "name": "Fragetechnik", "stufe": 2, "zeit": {"fragen": 0.67},
		"text": "Kundenfragen kosten 20 s statt 30 s."},
	{"id": "fragetechnik2", "baum": "service", "reihe": 1, "name": "Fragetechnik II", "stufe": 4, "vor": "fragetechnik",
		"text": "Heikle Fragen (Fangfragen) sind im Kundengespräch markiert."},
	{"id": "doku", "baum": "service", "reihe": 3, "name": "Ticket-Dokumentation", "stufe": 3, "vor": "fragetechnik", "zeit": {"ticket": 0.6},
		"text": "Ticket anlegen und dokumentieren 40 % schneller."},
	{"id": "beratung", "baum": "service", "reihe": 4, "name": "Beratung & Angebot", "stufe": 6, "vor": "doku",
		"text": "Folgeangebote werden angenommen: 10 % mehr Lohn bei Tagesaufträgen und im freien Spiel."},
	{"id": "kunden", "baum": "service", "reihe": 2, "name": "Schwierige Kunden", "stufe": 7, "vor": "fragetechnik2",
		"text": "Eine Reklamation kostet nur halb so viel Ruf."},
	{"id": "esd", "baum": "sicherheit", "reihe": 0, "name": "ESD", "stufe": 2, "zeit": {"esd": 0.3},
		"text": "ESD-Armband in 3 s statt 10 s anlegen."},
	{"id": "elektro", "baum": "sicherheit", "reihe": 1, "name": "Elektrosicherheit", "stufe": 4, "vor": "esd",
		"text": "Vor dem Öffnen eines Gehäuses unter Spannung hältst du inne: Das Seitenteil bleibt zu, bis der Netzstecker gezogen ist."},
]

## Speicherort; Tests setzen einen eigenen Pfad.
static var pfad := "user://skills.cfg"


static func _cfg() -> ConfigFile:
	var cf := ConfigFile.new()
	cf.load(pfad)
	return cf


static func daten(id: String) -> Dictionary:
	for s in KATALOG:
		if s["id"] == id:
			return s
	return {}


static func xp() -> int:
	return int(_cfg().get_value("laufbahn", "xp", 0))


## XP, die man insgesamt bis zum Erreichen einer Stufe braucht (Stufe 1 = 0).
static func xp_bis(stufe_: int) -> int:
	var s := 0
	for n in range(1, stufe_):
		s += XP_GRUND + XP_ZUWACHS * (n - 1)
	return s


static func stufe() -> int:
	var s := 1
	var x := xp()
	while xp_bis(s + 1) <= x:
		s += 1
	return s


static func gelernt() -> Array:
	return _cfg().get_value("laufbahn", "skills", [])


static func hat(id: String) -> bool:
	return id in gelernt()


## Freie Skillpunkte: einer je Stufe über 1, abzüglich der gelernten Skills.
static func punkte_frei() -> int:
	return stufe() - 1 - gelernt().size()


## Grund, warum ein Skill (noch) nicht lernbar ist, sonst "".
static func sperre(id: String) -> String:
	var s := daten(id)
	if s.is_empty():
		return "Unbekannter Skill."
	if hat(id):
		return "Schon gelernt."
	if s.has("vor") and not hat(s["vor"]):
		return "Erst %s lernen." % daten(s["vor"])["name"]
	if stufe() < int(s["stufe"]):
		return "Ab Stufe %d." % s["stufe"]
	if punkte_frei() <= 0:
		return "Kein Skillpunkt frei."
	return ""


## Skill lernen. Rückgabe: "" bei Erfolg, sonst der Grund.
static func lernen(id: String) -> String:
	var g := sperre(id)
	if g != "":
		return g
	var cf := _cfg()
	var liste: Array = cf.get_value("laufbahn", "skills", [])
	liste.append(id)
	cf.set_value("laufbahn", "skills", liste)
	cf.save(pfad)
	return ""


## Zeitfaktor der gelernten Skills für eine Arbeitsart (1.0 = keine Wirkung).
static func faktor(art: String) -> float:
	var f := 1.0
	for id in gelernt():
		f *= float(daten(id).get("zeit", {}).get(art, 1.0))
	return f


## Dauer eines Handgriffs nach Skills und gekauften Werkzeugen.
static func zeit(art: String, sek: float) -> float:
	return sek * faktor(art) * Werkzeuge.faktor(art) * WerkstattAusbau.faktor(art)


## Lohnfaktor durch Skills (Beratung & Angebot).
static func lohn_faktor() -> float:
	return 1.1 if hat("beratung") else 1.0


## XP für ein Ergebnis. richtzeit_min skaliert (halb bis doppelt so viel wie bei 30 min).
static func xp_fuer(medal: String, richtzeit_min: float, wiederholung := false) -> int:
	var x := float(XP_MEDAILLE.get(medal, 0)) * clampf(richtzeit_min / 30.0, 0.5, 2.0)
	if wiederholung:
		x *= XP_WIEDERHOLUNG
	return roundi(x)


## XP gutschreiben; gibt die Zahl neu erreichter Stufen zurück.
static func gutschreiben(menge: int) -> int:
	var vorher := stufe()
	var cf := _cfg()
	cf.set_value("laufbahn", "xp", int(cf.get_value("laufbahn", "xp", 0)) + menge)
	cf.save(pfad)
	return stufe() - vorher


## Skills eines Baums nach Reihe sortiert.
static func baum(b: String) -> Array:
	var r := KATALOG.filter(func(s): return s["baum"] == b)
	r.sort_custom(func(x, y): return int(x["reihe"]) < int(y["reihe"]))
	return r


static func zuruecksetzen() -> void:
	ConfigFile.new().save(pfad)
