class_name Tagesauftraege
extends RefCounted
## Tagesaufgaben: drei Zufallskunden je echtem Kalendertag (Konzept v0.2). Jeder bringt einen
## oder zwei bereits bekannte Fehler mit (Fehlerkatalog.bekannte()); Lohn nach Richtzeit.
## Gleicher Tag und gleicher Fortschritt ergeben immer dieselben drei Kunden.
## Erledigte Aufträge und die Werkstattkasse liegen in user://tagesauftraege.cfg;
## ein schon erledigter Auftrag zahlt beim Wiederholen den halben Lohn.
## Keine Koordinaten; reine Daten.

const ANZAHL := 3
## Werkstattlohn je Minute Richtzeit (Spielwährung €)
const LOHN_JE_MINUTE := 1.5
const KUNDEN := [
	["Frau Petersen", "Privatkundin"], ["Herr Yilmaz", "Kleinbetrieb"], ["Frau Nowak", "Arztpraxis"],
	["Herr Brandt", "Privatkunde"], ["Frau Okafor", "Steuerbüro"], ["Herr Lindqvist", "Privatkunde"],
	["Frau Schulte", "Schule"], ["Herr Costa", "Handwerksbetrieb"], ["Frau Wagner", "Privatkundin"],
]
const GERAETE := ["Office-PC", "Büro-PC", "Mini-Tower"]

## Speicherort; Tests setzen einen eigenen Pfad.
static var pfad := "user://tagesauftraege.cfg"


static func _cfg() -> ConfigFile:
	var cf := ConfigFile.new()
	cf.load(pfad)
	return cf


## Schlüssel eines Tagesauftrags (Datum + Nummer).
static func schluessel(t: Dictionary) -> String:
	return "%s-%d" % [t["datum"], t["nr"]]


## Beste Medaille eines erledigten Tagesauftrags, sonst "".
static func medaille(t: Dictionary) -> String:
	return str(_cfg().get_value("erledigt", schluessel(t), ""))


## Lohn für den nächsten Durchgang: voll beim ersten Erledigen, danach die Hälfte.
static func lohn_fuer(t: Dictionary) -> int:
	return int(t["lohn"]) if medaille(t) in ["", "keine"] else int(t["lohn"]) / 2


static func kasse() -> int:
	return int(_cfg().get_value("kasse", "euro", 0))


## Ergebnis eintragen; zahlt den Lohn, wenn der Fehler behoben ist (mindestens Bronze).
## Gibt den ausgezahlten Betrag zurück.
static func eintragen(t: Dictionary, medal: String) -> int:
	var lohn := lohn_fuer(t) if medal != "keine" else 0
	var cf := _cfg()
	var alt := str(cf.get_value("erledigt", schluessel(t), ""))
	if alt == "" or Auftraege.RANG.get(medal, 0) > Auftraege.RANG.get(alt, 0):
		cf.set_value("erledigt", schluessel(t), medal)
	cf.set_value("kasse", "euro", int(cf.get_value("kasse", "euro", 0)) + lohn)
	cf.save(pfad)
	return lohn


static func zuruecksetzen() -> void:
	var cf := ConfigFile.new()
	cf.save(pfad)


## Heutiges Datum als JJJJ-MM-TT (Ortszeit).
static func heute() -> String:
	var d := Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [d["year"], d["month"], d["day"]]


## Die drei Kunden eines Tages. Leer, solange noch kein Fehler bekannt ist.
static func fuer_tag(datum: String) -> Array:
	# Nur Fehler, die FallTages am Office-PC einbauen kann (Gaming-PC-Fehler aus 1.2/1.3 folgen später)
	var pool := Fehlerkatalog.bekannte().filter(func(f): return FallTages.URSACHE_SATZ.has(f["id"]))
	if pool.is_empty():
		return []
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("tagesauftrag-" + datum)
	var namen := range(KUNDEN.size())
	var r := []
	for i in ANZAHL:
		var k: Array = KUNDEN[namen.pop_at(rng.randi_range(0, namen.size() - 1))]
		var fehler := []
		var anzahl := 1 if pool.size() < 2 or rng.randf() < 0.5 else 2
		var frei := pool.duplicate()
		for j in anzahl:
			fehler.append(frei.pop_at(rng.randi_range(0, frei.size() - 1)))
		var minuten := 0
		for f in fehler:
			minuten += int(f["richtzeit"])
		minuten += 5   # Annahme, Übergabe
		r.append({
			"datum": datum,
			"nr": i + 1,
			"kunde": k[0], "art": k[1],
			"geraet": _geraet(fehler, rng),
			"titel": fehler[0]["titel"],
			"fehler": fehler.map(func(f): return f["id"]),
			"richtzeit": minuten,
			"lohn": roundi(minuten * LOHN_JE_MINUTE),
		})
	return r


## Gerätetyp passend zum Fehler (Fehlerkatalog-Feld geraet), sonst ein zufälliges Office-Gerät.
static func _geraet(fehler: Array, rng: RandomNumberGenerator) -> String:
	var g: String = GERAETE[rng.randi_range(0, GERAETE.size() - 1)]
	for f in fehler:
		if f.has("geraet"):
			g = f["geraet"]
	return g
