class_name FreiesSpiel
extends RefCounted
## Freies Spiel: eine Schicht mit laufender Kundschaft (Konzept v0.2, baut auf Tagesaufträgen auf).
## Nach jeder Übergabe kommt der nächste Kunde, bis man die Schicht über das Hauptmenü beendet.
## Kundschaft: jeder bestandene Pflichtauftrag (mindestens Bronze) kommt als Stammkunde wieder,
## dazu Laufkunden mit bekannten Fehlern wie bei den Tagesaufträgen (Tagesauftraege.zufallskunde()).
## Neue Aufträge kommen von selbst dazu, sobald sie in Auftraege.KATALOG spielbar sind und
## main.gd sie in _neuer_fall() kennt. Lohn nach Richtzeit in die Werkstattkasse.
## Schichtstand liegt in Game.frei (überlebt den Szenenwechsel), Gesamtstatistik in user://freies_spiel.cfg.
## Keine Koordinaten; reine Daten und Ablauf.

## Gewicht eines Laufkunden gegenüber einem einzelnen Pflichtauftrag
const GEWICHT_LAUF := 2
## Trinkgeld bei Gold (Anteil vom Lohn)
const TRINKGELD_GOLD := 0.2

## Speicherort der Gesamtstatistik; Tests setzen einen eigenen Pfad.
static var pfad := "user://freies_spiel.cfg"


static func aktiv() -> bool:
	return not Game.frei.is_empty()


## Mögliche Kunden: [{"art": "auftrag", "id": "1.4"} | {"art": "lauf"}], jeweils mit Gewicht.
static func kandidaten() -> Array:
	var r := []
	for a in Auftraege.KATALOG:
		if a["spielbar"] and Auftraege.bestanden(a["id"]):
			r.append({"art": "auftrag", "id": a["id"], "gewicht": 1})
	if not Tagesauftraege.pool().is_empty():
		r.append({"art": "lauf", "id": "lauf", "gewicht": GEWICHT_LAUF})
	return r


static func freigeschaltet() -> bool:
	return not kandidaten().is_empty()


## Neue Schicht beginnen und den ersten Kunden hereinholen. seed = 0: zufällig.
static func starten(n: Node, seed_ := 0) -> void:
	Game.frei = {"seed": seed_ if seed_ != 0 else randi(), "nr": 0, "lohn": 0, "kunden": [], "letzter": ""}
	naechster(n)


## Nächsten Kunden wählen (nicht zweimal derselbe Auftrag hintereinander) und die Szene neu laden.
static func naechster(n: Node) -> void:
	if kunde_waehlen().is_empty():
		Hauptmenue.oeffnen(n)
		return
	n.get_tree().reload_current_scene.call_deferred()


## Wählt den nächsten Kunden und setzt Game.auftrag (und Game.tagesauftrag für Laufkunden).
static func kunde_waehlen() -> Dictionary:
	var liste := kandidaten()
	if liste.size() > 1:
		liste = liste.filter(func(k): return k["id"] != Game.frei.get("letzter", ""))
	if liste.is_empty():
		return {}
	var rng := RandomNumberGenerator.new()
	Game.frei["nr"] = int(Game.frei.get("nr", 0)) + 1
	rng.seed = hash("frei-%d-%d" % [Game.frei.get("seed", 0), Game.frei["nr"]])
	var summe := 0
	for k in liste:
		summe += int(k["gewicht"])
	var w := rng.randi_range(1, summe)
	var k: Dictionary = liste[0]
	for e in liste:
		w -= int(e["gewicht"])
		if w <= 0:
			k = e
			break
	Game.frei["letzter"] = k["id"]
	if k["art"] == "lauf":
		Game.tagesauftrag = Tagesauftraege.zufallskunde(rng, "frei", Game.frei["nr"])
		Game.auftrag = "tag"
	else:
		Game.auftrag = k["id"]
	return k


## Lohn für einen Kunden: Richtzeit × Werkstattlohn, Gold mit Trinkgeld, ohne Medaille nichts.
static func lohn(richtzeit_min: float, medal: String) -> int:
	if medal == "keine":
		return 0
	var l := richtzeit_min * Tagesauftraege.LOHN_JE_MINUTE
	if medal == "gold":
		l *= 1.0 + TRINKGELD_GOLD
	return roundi(l)


## Ergebnis eines Kunden abrechnen (statt Auftragsbuch bzw. Tagesaufträgen); gibt den Lohn zurück.
## Eine bessere Medaille in einem Pflichtauftrag zählt auch im Auftragsbuch.
static func abrechnen(fall: Fall1, r: Dictionary) -> int:
	var medal: String = r["medal"]
	var l := lohn(fall.richtzeit() / 60.0, medal)
	# Größere Laufkunden zahlen mehr (Ruf), Folgeangebote bringen mehr (Skill Beratung)
	if fall is FallTages:
		l = roundi(l * Ruf.lohn_faktor(int(fall.auftrag.get("stufe", 0))))
	l = roundi(l * Skills.lohn_faktor())
	# Werkstatt-Ausbau: Deko bringt Trinkgeld, der Azubi-Platz Kleinaufträge nebenher
	l = WerkstattAusbau.lohn(l)
	if not fall is FallTages:
		Auftraege.eintragen(fall.auftrag_id(), medal)
	Tagesauftraege.einzahlen(l)
	Game.frei["lohn"] = int(Game.frei.get("lohn", 0)) + l
	Game.frei["kunden"].append({"titel": fall.titel(), "kunde": str(fall.kunde()["name"]), "medal": medal, "lohn": l})
	var cf := ConfigFile.new()
	cf.load(pfad)
	cf.set_value("statistik", "kunden", int(cf.get_value("statistik", "kunden", 0)) + 1)
	cf.set_value("statistik", "umsatz", int(cf.get_value("statistik", "umsatz", 0)) + l)
	if medal == "keine":
		cf.set_value("statistik", "reklamationen", int(cf.get_value("statistik", "reklamationen", 0)) + 1)
	cf.set_value("statistik", "beste_schicht", maxi(int(cf.get_value("statistik", "beste_schicht", 0)), Game.frei["lohn"]))
	cf.save(pfad)
	r["lohn"] = l
	return l


## Gesamtstatistik aller Schichten: kunden, umsatz, reklamationen, beste_schicht.
static func statistik() -> Dictionary:
	var cf := ConfigFile.new()
	cf.load(pfad)
	var s := {}
	for k in ["kunden", "umsatz", "reklamationen", "beste_schicht"]:
		s[k] = int(cf.get_value("statistik", k, 0))
	return s


static func zuruecksetzen() -> void:
	ConfigFile.new().save(pfad)


## Abschnitt „Schicht“ für die Nachbesprechung.
static func bbcode() -> String:
	var cols := {"gold": "#ffd34d", "silber": "#d8dde3", "bronze": "#d08a4e", "keine": "#ff6b6b"}
	var kunden: Array = Game.frei.get("kunden", [])
	var s := "[b]Freies Spiel – Schicht[/b]  (%d %s, %d € verdient, Werkstattkasse %d €)\n" % [
		kunden.size(), "Kunde" if kunden.size() == 1 else "Kunden", Game.frei.get("lohn", 0), Tagesauftraege.kasse()]
	var start := maxi(0, kunden.size() - 8)
	for i in range(start, kunden.size()):
		var k: Dictionary = kunden[i]
		var m: String = k["medal"]
		s += "%d. %s – %s  [color=%s]%s[/color]  %d €\n" % [i + 1, k["kunde"], k["titel"], cols.get(m, "#ffffff"),
			m.to_upper() if m != "keine" else "Reklamation", k["lohn"]]
	s += "[color=#9fb3c8]„Nächster Kunde“ holt die nächste Kundschaft herein, „Zum Hauptmenü“ beendet die Schicht.[/color]\n"
	return s
