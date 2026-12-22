class_name Ruf
extends RefCounted
## Ruf der Werkstatt in Sternen (0–5, Konzept Abschnitt 11.3). Jeder abgeschlossene Kunde ändert
## die Rufpunkte: gute Arbeit hebt sie, eine Reklamation (nicht behoben) senkt sie deutlich.
## 20 Punkte sind ein Stern; eine neue Werkstatt startet mit einem Stern.
## Der Ruf bestimmt, welche Laufkunden kommen (Kundenstufen von Privatkunde bis Firmenkunde
## mit Wartungsvertrag, Tagesauftraege.KUNDEN): größere Kunden bringen mehr Arbeit und zahlen besser.
## Gespeichert in user://ruf.cfg; keine Koordinaten.

const PUNKTE_JE_STERN := 20
const MAX := 100
const START := 20
## Rufänderung je Ergebnis
const AENDERUNG := {"gold": 4, "silber": 2, "bronze": 1, "keine": -8}
## Kundenstufen: ab wie vielen ganzen Sternen sie kommen und wie viel mehr sie zahlen.
const STUFEN := [
	{"sterne": 0, "name": "Privatkunden", "faktor": 1.0},
	{"sterne": 1, "name": "Kleinbetriebe und Handwerk", "faktor": 1.0},
	{"sterne": 2, "name": "Arztpraxen und Schulen", "faktor": 1.15},
	{"sterne": 3, "name": "Kanzleien und Steuerbüros", "faktor": 1.3},
	{"sterne": 4, "name": "Firmenkunden mit Wartungsvertrag", "faktor": 1.5},
]

## Speicherort; Tests setzen einen eigenen Pfad.
static var pfad := "user://ruf.cfg"


static func _cfg() -> ConfigFile:
	var cf := ConfigFile.new()
	cf.load(pfad)
	return cf


static func punkte() -> int:
	return int(_cfg().get_value("ruf", "punkte", START))


## Ruf in Sternen, mit halben Sternen (0,0 … 5,0).
static func sterne() -> float:
	return floorf(punkte() * 2.0 / PUNKTE_JE_STERN) / 2.0


static func ganze_sterne() -> int:
	return punkte() / PUNKTE_JE_STERN


## Rufänderung für ein Ergebnis; „Schwierige Kunden“ halbiert den Verlust bei einer Reklamation.
static func aenderung(medal: String) -> int:
	var d: int = AENDERUNG.get(medal, 0)
	if d < 0 and Skills.hat("kunden"):
		d = d / 2
	return d


## Ergebnis eines Kunden verbuchen; gibt die tatsächliche Änderung zurück.
static func verbuchen(medal: String) -> int:
	var alt := punkte()
	var neu := clampi(alt + aenderung(medal), 0, MAX)
	var cf := _cfg()
	cf.set_value("ruf", "punkte", neu)
	cf.set_value("ruf", "kunden", int(cf.get_value("ruf", "kunden", 0)) + 1)
	cf.save(pfad)
	return neu - alt


## Höchste Kundenstufe, die beim aktuellen Ruf kommt (Index in STUFEN).
static func kundenstufe() -> int:
	var s := 0
	for i in STUFEN.size():
		if ganze_sterne() >= int(STUFEN[i]["sterne"]):
			s = i
	return s


static func lohn_faktor(stufe: int) -> float:
	return float(STUFEN[clampi(stufe, 0, STUFEN.size() - 1)]["faktor"])


## Sterne als Text, z. B. „3,5 von 5 Sternen“ (die Schrift hat keine Sternzeichen).
static func text() -> String:
	var s := sterne()
	var z := ("%d" % int(s)) if s == floorf(s) else ("%.1f" % s).replace(".", ",")
	return "%s von 5 Sternen" % z


static func zuruecksetzen() -> void:
	ConfigFile.new().save(pfad)
