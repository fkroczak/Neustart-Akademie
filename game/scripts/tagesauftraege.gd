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


## Betrag in die Werkstattkasse legen (freies Spiel).
static func einzahlen(euro: int) -> void:
	var cf := _cfg()
	cf.set_value("kasse", "euro", int(cf.get_value("kasse", "euro", 0)) + euro)
	cf.save(pfad)


static func zuruecksetzen() -> void:
	var cf := ConfigFile.new()
	cf.save(pfad)


## Heutiges Datum als JJJJ-MM-TT (Ortszeit).
static func heute() -> String:
	var d := Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [d["year"], d["month"], d["day"]]


## Fehler, die Laufkunden mitbringen können: bekannt und am Office-PC einbaubar (FallTages).
static func pool() -> Array:
	# Gaming-PC-Fehler aus 1.2 ff. folgen später
	return Fehlerkatalog.bekannte().filter(func(f): return FallTages.URSACHE_SATZ.has(f["id"]))


## Die drei Kunden eines Tages. Leer, solange noch kein Fehler bekannt ist.
static func fuer_tag(datum: String) -> Array:
	if pool().is_empty():
		return []
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("tagesauftrag-" + datum)
	var namen := range(KUNDEN.size())
	var r := []
	for i in ANZAHL:
		r.append(zufallskunde(rng, datum, i + 1, namen))
	return r


## Ein Zufallskunde mit ein oder zwei bekannten Fehlern (auch fürs freie Spiel).
## namen: noch freie Indizes in KUNDEN (wird verbraucht); leer = beliebiger Kunde.
static func zufallskunde(rng: RandomNumberGenerator, datum: String, nr: int, namen: Array = []) -> Dictionary:
	var p := pool()
	if namen.is_empty():
		namen.append_array(range(KUNDEN.size()))
	var k: Array = KUNDEN[namen.pop_at(rng.randi_range(0, namen.size() - 1))]
	var fehler := []
	var anzahl := 1 if p.size() < 2 or rng.randf() < 0.5 else 2
	var frei := p.duplicate()
	for j in anzahl:
		fehler.append(frei.pop_at(rng.randi_range(0, frei.size() - 1)))
	var minuten := 0
	for f in fehler:
		minuten += int(f["richtzeit"])
	minuten += 5   # Annahme, Übergabe
	return {
		"datum": datum,
		"nr": nr,
		"kunde": k[0], "art": k[1],
		"geraet": _geraet(fehler, rng),
		"titel": fehler[0]["titel"],
		"fehler": fehler.map(func(f): return f["id"]),
		"richtzeit": minuten,
		"lohn": roundi(minuten * LOHN_JE_MINUTE),
	}


## Gerätetyp passend zum Fehler (Fehlerkatalog-Feld geraet), sonst ein zufälliges Office-Gerät.
static func _geraet(fehler: Array, rng: RandomNumberGenerator) -> String:
	var g: String = GERAETE[rng.randi_range(0, GERAETE.size() - 1)]
	for f in fehler:
		if f.has("geraet"):
			g = f["geraet"]
	return g
