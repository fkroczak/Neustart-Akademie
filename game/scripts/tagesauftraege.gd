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
## Name, Art, Kundenstufe (Ruf.STUFEN): Kunden einer Stufe kommen erst ab deren Sternen.
const KUNDEN := [
	["Frau Petersen", "Privatkundin", 0], ["Herr Yilmaz", "Kleinbetrieb", 1], ["Frau Nowak", "Arztpraxis", 2],
	["Herr Brandt", "Privatkunde", 0], ["Frau Okafor", "Steuerbüro", 3], ["Herr Lindqvist", "Privatkunde", 0],
	["Frau Schulte", "Schule", 2], ["Herr Costa", "Handwerksbetrieb", 1], ["Frau Wagner", "Privatkundin", 0],
	["Herr Demir", "Anwaltskanzlei", 3], ["Frau Albers", "Firmenkunde (Wartungsvertrag)", 4],
	["Herr Krüger", "Firmenkunde (Wartungsvertrag)", 4],
]
const GERAETE := ["Office-PC", "Büro-PC", "Mini-Tower"]
const ANSCHLUSS_GERAET := {"alt": "älterer Büro-PC (VGA/DVI)", "usbc": "neuer PC (nur USB-C)"}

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
## Mit dem Skill Beratung & Angebot kommen 10 % für Folgeangebote dazu, mit dem Werkstatt-Ausbau
## Trinkgeld (Deko) und der Betrag des Azubi-Platzes.
static func lohn_fuer(t: Dictionary) -> int:
	var l := int(t["lohn"]) if medaille(t) in ["", "keine"] else int(t["lohn"]) / 2
	return WerkstattAusbau.lohn(roundi(l * Skills.lohn_faktor()))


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
	var namen := kunden_index()
	var r := []
	for i in ANZAHL:
		r.append(zufallskunde(rng, datum, i + 1, namen))
	return r


## Indizes in KUNDEN, die beim aktuellen Ruf kommen (Kundenstufe bis Ruf.kundenstufe()).
static func kunden_index() -> Array:
	var r := []
	for i in KUNDEN.size():
		if int(KUNDEN[i][2]) <= Ruf.kundenstufe():
			r.append(i)
	return r


## Ein Zufallskunde mit ein oder zwei bekannten Fehlern (auch fürs freie Spiel).
## namen: noch freie Indizes in KUNDEN (wird verbraucht); leer = beliebiger Kunde, der beim Ruf kommt.
## Kanzleien und Firmenkunden (Stufe ab 3) bringen zwei Fehler mit und zahlen mehr (Ruf.lohn_faktor()).
static func zufallskunde(rng: RandomNumberGenerator, datum: String, nr: int, namen: Array = []) -> Dictionary:
	var p := pool()
	if namen.is_empty():
		namen.append_array(kunden_index())
	var k: Array = KUNDEN[namen.pop_at(rng.randi_range(0, namen.size() - 1))]
	var stufe: int = k[2]
	var fehler := []
	var anzahl := 1 if p.size() < 2 or (stufe < 3 and rng.randf() < 0.5) else 2
	var frei := p.duplicate()
	for j in anzahl:
		fehler.append(frei.pop_at(rng.randi_range(0, frei.size() - 1)))
	var minuten := 0
	for f in fehler:
		minuten += int(f["richtzeit"])
	minuten += 5   # Annahme, Übergabe
	var geraet := _geraet(fehler, rng)
	var anschluss := _anschluss(datum, nr, geraet)
	if anschluss != "standard":
		geraet = ANSCHLUSS_GERAET[anschluss]
	return {
		"datum": datum,
		"nr": nr,
		"anschluss": anschluss,
		"kunde": k[0], "art": k[1], "stufe": stufe,
		"geraet": geraet,
		"titel": fehler[0]["titel"],
		"fehler": fehler.map(func(f): return f["id"]),
		"richtzeit": minuten,
		"lohn": roundi(minuten * LOHN_JE_MINUTE * Ruf.lohn_faktor(stufe)),
	}


## Gelegentlich ein älterer PC nur mit VGA/DVI oder ein moderner nur mit USB-C (Bild), damit jede Werkbank
## gebraucht wird. Eigener Zufall je Kunde, damit die übrige Auswahl gleich bleibt; Gaming-PCs bleiben, wie sie sind.
static func _anschluss(datum: String, nr: int, geraet: String) -> String:
	if not geraet in GERAETE:
		return "standard"
	var r := RandomNumberGenerator.new()
	r.seed = hash("anschluss-%s-%d" % [datum, nr])
	var x := r.randf()
	return "alt" if x < 0.2 else ("usbc" if x < 0.4 else "standard")


## Gerätetyp passend zum Fehler (Fehlerkatalog-Feld geraet), sonst ein zufälliges Office-Gerät.
static func _geraet(fehler: Array, rng: RandomNumberGenerator) -> String:
	var g: String = GERAETE[rng.randi_range(0, GERAETE.size() - 1)]
	for f in fehler:
		if f.has("geraet"):
			g = f["geraet"]
	return g
