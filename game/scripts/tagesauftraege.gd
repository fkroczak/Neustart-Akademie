class_name Tagesauftraege
extends RefCounted
## Tagesaufgaben: drei Zufallskunden je echtem Kalendertag (Konzept v0.2). Jeder bringt einen
## oder zwei bereits bekannte Fehler mit (Fehlerkatalog.bekannte()); Lohn nach Richtzeit.
## Gleicher Tag und gleicher Fortschritt ergeben immer dieselben drei Kunden.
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


## Heutiges Datum als JJJJ-MM-TT (Ortszeit).
static func heute() -> String:
	var d := Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [d["year"], d["month"], d["day"]]


## Die drei Kunden eines Tages. Leer, solange noch kein Fehler bekannt ist.
static func fuer_tag(datum: String) -> Array:
	var pool := Fehlerkatalog.bekannte()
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
