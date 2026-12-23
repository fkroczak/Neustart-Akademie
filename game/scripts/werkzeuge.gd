class_name Werkzeuge
extends RefCounted
## Kaufbare Werkzeuge der Werkstatt (Konzept Abschnitt 11.1). Anders als Tastatur-Maus-Sets und
## Boot-Sticks (Peripherie) schließen sie sich nicht aus: Jedes gekaufte Werkzeug liegt danach an
## allen Werkbänken (Lochwand) und verkürzt eine Arbeitsart (Game.add_time(sek, art)).
## Marken sind fiktiv. Bezahlt wird aus der Werkstattkasse (Peripherie.kasse_pfad).
## Gekaufte Werkzeuge liegen in user://werkzeuge.cfg; Modelle baut modell() in lokalen
## Koordinaten der Lochwand: Werkzeug hängt nach −Z vor der Wand, Aufhängung bei y = 0.

const KATALOG := [
	{"id": "akkuschrauber", "preis": 120, "name": "Akkuschrauber Feinwerk AS 4", "zeit": {"schrauben": 0.65},
		"kurz": "Akku-Stabschrauber 4 V mit Drehmomentkupplung und Bit-Satz PH/TX.",
		"effekt": "Schrauben, Gehäuse öffnen, Ein- und Ausbau 35 % schneller.",
		"info": "Akku-Stabschrauber Feinwerk AS 4 (fiktiv), 4 V, Drehmomentkupplung mit 6 Stufen.\nFür Gehäuse- und Laufwerksschrauben Stufe 1–2: Ein zu hohes Drehmoment reißt Gewinde aus.\nMainboard-, M.2- und Kühlerschrauben zieht man zuletzt von Hand an."},
	{"id": "stirnlampe", "preis": 25, "name": "LED-Stirnlampe Lumora H2", "zeit": {"sicht": 0.6},
		"kurz": "Stirnlampe mit neutralweißem Licht, beide Hände bleiben frei.",
		"effekt": "Nahansicht [F] 40 % schneller – auch in dunklen Ecken des Gehäuses.",
		"info": "LED-Stirnlampe Lumora H2 (fiktiv), 300 lm, neutralweiß (4000 K), Akku über USB-C.\nLicht von vorn zeigt Staub, verbogene Pins und halb gesteckte Stecker, die im Schatten verschwinden."},
	{"id": "geblaese", "preis": 90, "name": "Elektro-Gebläse Windhund E-Duster", "zeit": {"reinigen": 0.5},
		"kurz": "Akku-Druckluftgebläse statt Spraydose: kein Treibgas, kein Kälteschock.",
		"effekt": "Kühler, Lüfter und Filter reinigen doppelt so schnell.",
		"info": "Elektro-Gebläse Windhund E-Duster (fiktiv), bis 50 000 U/min, Aufsätze mit Pinsel.\nAnders als Druckluftspray wird es nicht kalt und spritzt kein flüssiges Treibmittel.\nLüfter beim Ausblasen festhalten: Überdrehen schadet dem Lager und kann Spannung erzeugen."},
	{"id": "multimeter_pro", "preis": 60, "name": "Auto-Range-Multimeter Messwerk AR-17", "zeit": {"messen": 0.6},
		"kurz": "Multimeter mit automatischer Bereichswahl, Messspitzen mit Krokodilklemmen.",
		"effekt": "Messungen mit Multimeter und Netzteiltester 40 % schneller.",
		"info": "Digitalmultimeter Messwerk AR-17 (fiktiv) mit Auto-Range: Den Messbereich (z. B. DC 20 V) wählt das Gerät selbst.\nKrokodilklemmen halten die schwarze Spitze an Masse, die Hand bleibt für die rote frei.\nCAT III 600 V – für Netzspannung trotzdem nur mit Ausbildung und Freigabe."},
	{"id": "kabelqualifizierer", "preis": 140, "name": "Kabeltester Linienlicht LT-5", "zeit": {"netz": 0.5},
		"kurz": "Netzwerk-Kabeltester mit Display, Längenmessung und Paar-Anzeige.",
		"effekt": "Kabeltest doppelt so schnell.",
		"info": "Netzwerk-Kabeltester Linienlicht LT-5 (fiktiv): prüft alle acht Adern auf Durchgang, Vertauschung und Kurzschluss.\nZeigt das Ergebnis je Paar auf dem Display statt über einzelne LEDs – kein Mitzählen der Lauflichter."},
]

## Speicherort; Tests setzen einen eigenen Pfad.
static var pfad := "user://werkzeuge.cfg"


static func daten(id: String) -> Dictionary:
	for w in KATALOG:
		if w["id"] == id:
			return w
	return {}


static func gekauft(id: String) -> bool:
	var cf := ConfigFile.new()
	cf.load(pfad)
	return id in cf.get_value("werkzeuge", "gekauft", [])


static func alle_gekauften() -> Array:
	var cf := ConfigFile.new()
	cf.load(pfad)
	return cf.get_value("werkzeuge", "gekauft", [])


## Zeitfaktor der gekauften Werkzeuge für eine Arbeitsart (1.0 = keine Wirkung).
static func faktor(art: String) -> float:
	var f := 1.0
	for id in alle_gekauften():
		f *= float(daten(id).get("zeit", {}).get(art, 1.0))
	return f


## Werkzeug aus der Werkstattkasse kaufen. Rückgabe: "" bei Erfolg, sonst der Grund.
static func kaufen(id: String) -> String:
	var w := daten(id)
	if w.is_empty():
		return "Unbekanntes Werkzeug."
	if gekauft(id):
		return "Schon gekauft."
	var preis: int = w["preis"]
	var k := ConfigFile.new()
	k.load(Peripherie.kasse_pfad)
	var euro := int(k.get_value("kasse", "euro", 0))
	if euro < preis:
		return "Zu wenig in der Werkstattkasse: %d € von %d €. Tagesaufträge und freies Spiel bringen Geld." % [euro, preis]
	k.set_value("kasse", "euro", euro - preis)
	k.save(Peripherie.kasse_pfad)
	var cf := ConfigFile.new()
	cf.load(pfad)
	var liste: Array = cf.get_value("werkzeuge", "gekauft", [])
	liste.append(id)
	cf.set_value("werkzeuge", "gekauft", liste)
	cf.save(pfad)
	return ""


static func zuruecksetzen() -> void:
	ConfigFile.new().save(pfad)


## Hängt das Modell eines Werkzeugs an parent (Lochwand-Koordinaten, siehe Klassenkommentar).
static func modell(parent: Node3D, id: String) -> Node3D:
	var n := Node3D.new()
	n.name = "Werkzeug_" + id
	parent.add_child(n)
	var schwarz := Color(0.1, 0.1, 0.11)
	match id:
		"akkuschrauber":
			# Stabschrauber: Griff senkrecht, Bit nach unten, grüner Kunststoff mit Gummi
			Build.cylinder(n, 0.017, 0.16, Vector3(0, -0.1, -0.03), Color(0.2, 0.55, 0.3))
			Build.cylinder(n, 0.018, 0.05, Vector3(0, -0.04, -0.03), schwarz)
			Build.cylinder(n, 0.012, 0.025, Vector3(0, -0.19, -0.03), schwarz)
			Build.cylinder(n, 0.003, 0.03, Vector3(0, -0.215, -0.03), Color(0.75, 0.75, 0.78))
			Build.box(n, Vector3(0.008, 0.014, 0.004), Vector3(0, -0.08, -0.048), Color(0.9, 0.8, 0.2))
		"stirnlampe":
			# Kopfband als flacher Ring, Lampengehäuse vorne
			for i in 12:
				var a := TAU * i / 12.0
				Build.box(n, Vector3(0.018, 0.025, 0.004), Vector3(cos(a) * 0.055, -0.07 + sin(a) * 0.055, -0.02), Color(0.15, 0.2, 0.45))
			Build.box(n, Vector3(0.05, 0.03, 0.025), Vector3(0, -0.125, -0.035), schwarz)
			Build.cylinder(n, 0.011, 0.004, Vector3(0, -0.125, -0.049), Color(0.95, 0.95, 0.85), true)
		"geblaese":
			Build.box(n, Vector3(0.05, 0.14, 0.05), Vector3(0, -0.11, -0.035), Color(0.2, 0.25, 0.3))
			Build.cylinder(n, 0.02, 0.05, Vector3(0, -0.03, -0.035), schwarz)
			Build.cylinder(n, 0.006, 0.09, Vector3(0, -0.225, -0.035), schwarz)
			Build.box(n, Vector3(0.012, 0.02, 0.004), Vector3(0, -0.1, -0.062), Color(0.9, 0.4, 0.1))
		"multimeter_pro":
			Build.box(n, Vector3(0.08, 0.15, 0.03), Vector3(0, -0.1, -0.025), Color(0.9, 0.35, 0.1))
			Build.box(n, Vector3(0.06, 0.035, 0.004), Vector3(0, -0.06, -0.042), Color(0.55, 0.65, 0.55))
			Build.cylinder(n, 0.014, 0.008, Vector3(0, -0.12, -0.044), schwarz, true)
			Build.box(n, Vector3(0.004, 0.2, 0.004), Vector3(0.05, -0.13, -0.02), Color(0.8, 0.1, 0.1))
			Build.box(n, Vector3(0.004, 0.2, 0.004), Vector3(0.058, -0.13, -0.02), schwarz)
		"kabelqualifizierer":
			Build.box(n, Vector3(0.075, 0.14, 0.032), Vector3(0, -0.1, -0.026), Color(0.95, 0.75, 0.1))
			Build.box(n, Vector3(0.055, 0.045, 0.004), Vector3(0, -0.065, -0.044), Color(0.2, 0.35, 0.5), 0.6)
			Build.box(n, Vector3(0.016, 0.014, 0.012), Vector3(0, -0.175, -0.026), schwarz)
	# Haken der Lochwand
	Build.cylinder(n, 0.003, 0.05, Vector3(0, 0, -0.02), Color(0.75, 0.75, 0.77), true)
	return n
