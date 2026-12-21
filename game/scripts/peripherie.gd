class_name Peripherie
extends RefCounted
## Tastatur-Maus-Sets der Werkstatt: Katalog, Kauf über die Werkstattkasse und das aktive Set.
## Gekaufte Sets und das aktive Set liegen in user://werkstatt.cfg; die Werkstattkasse teilt sich
## die Datei mit den Tagesaufträgen (user://tagesauftraege.cfg, Abschnitt „kasse“, Schlüssel „euro“).
## Keine Koordinaten; Modelle baut PeripherieModell.

## Stufen in Shop-Reihenfolge. Marken sind fiktiv.
const SETS := [
	{"id": "standard", "preis": 0, "name": "Büroset Kronwerk Office 300",
		"tastatur": "Kronwerk Office K300", "maus": "Kronwerk Office M300",
		"kurz": "Kabelgebundenes Standard-Büroset, deutsches ISO-Layout. Liegt in jeder Werkstatt.",
		"tastatur_info": "USB-Tastatur Kronwerk Office K300 (fiktiv), kabelgebunden.\nDeutsches ISO-Layout (QWERTZ, DIN 2137-1), 105 Tasten: großes Enter über zwei Reihen und eine eigene Taste < > | links neben der linken Umschalttaste – die fehlt beim US-Layout (ANSI, 104 Tasten).\nRubberdome-Tasten, Ziffernblock, ausklappbare Füße.\nOhne Tastatur nimmt der PC keine Tastenanschläge an.",
		"maus_info": "Optische USB-Maus Kronwerk Office M300 (fiktiv), kabelgebunden, symmetrisch für Links- und Rechtshänder.\nZwei Tasten, Scrollrad mit Klick, 1000 dpi.\nOhne Maus gibt es keinen Mauszeiger – Klicken auf dem Bildschirm geht nicht."},
	{"id": "komfort", "preis": 180, "name": "Komfortset Feinwerk Meister",
		"tastatur": "Feinwerk Meister K", "maus": "Feinwerk Meister M4",
		"kurz": "Flache Tastatur mit Mulden-Kappen, ergonomische Maus mit Daumenrad. Für lange Werkstatttage.",
		"tastatur_info": "Flachtastatur Feinwerk Meister K (fiktiv), USB-Kabel.\nDeutsches ISO-Layout, 105 Tasten mit Scherenmechanik und runden Mulden in den Kappen – der Finger findet die Tastenmitte von selbst.\nFlacher Keil: Handgelenke bleiben fast gerade.",
		"maus_info": "Ergonomische Maus Feinwerk Meister M4 (fiktiv), USB-Kabel.\nForm für Rechtshänder: die Hand liegt leicht gekippt, die Daumenablage stützt.\nMetall-Scrollrad mit Freilauf, Daumenrad für waagerechtes Scrollen, Vor/Zurück-Tasten, 8000 dpi."},
	{"id": "profi", "preis": 260, "name": "Profiset Kobalt",
		"tastatur": "Kobalt Schattenpirsch V2", "maus": "Kobalt ProGriff V2",
		"kurz": "Flache optische Tastatur mit RGB-Beleuchtung und Medienrad, präzise Ergonomie-Maus mit sechs Tasten.",
		"tastatur_info": "Flache optische Tastatur Kobalt Schattenpirsch V2 (fiktiv), USB-Kabel.\nDeutsches ISO-Layout, 105 Tasten. Optische Schalter lösen per Lichtschranke aus – kein Kontaktprellen.\nRGB-Beleuchtung je Taste, Aluminium-Deckplatte, Medienrad für die Lautstärke.",
		"maus_info": "Ergonomische Präzisionsmaus Kobalt ProGriff V2 (fiktiv), USB-Kabel.\nSechs programmierbare Tasten, beleuchtetes Scrollrad, DPI-Taste (bis 30 000 dpi).\nGriffflanken aus gummiertem Kunststoff, Form für Rechtshänder."},
]

static var pfad := "user://werkstatt.cfg"
static var kasse_pfad := "user://tagesauftraege.cfg"


static func daten(id: String) -> Dictionary:
	for s in SETS:
		if s["id"] == id:
			return s
	return SETS[0]


static func _cfg(p: String) -> ConfigFile:
	var cf := ConfigFile.new()
	cf.load(p)
	return cf


## Aktives Set ("standard", "komfort", "profi").
static func aktiv() -> String:
	var id := str(_cfg(pfad).get_value("peripherie", "aktiv", "standard"))
	return id if gekauft(id) else "standard"


static func gekauft(id: String) -> bool:
	if id == "standard":
		return true
	var liste: Array = _cfg(pfad).get_value("peripherie", "gekauft", [])
	return id in liste


## Stand der Werkstattkasse in €.
static func kasse() -> int:
	return int(_cfg(kasse_pfad).get_value("kasse", "euro", 0))


## Set kaufen und gleich verwenden. Rückgabe: "" bei Erfolg, sonst der Grund.
static func kaufen(id: String) -> String:
	if gekauft(id):
		return "Schon gekauft."
	var preis: int = daten(id)["preis"]
	var k := _cfg(kasse_pfad)
	var euro := int(k.get_value("kasse", "euro", 0))
	if euro < preis:
		return "Zu wenig in der Werkstattkasse: %d € von %d €. Tagesaufträge bringen Geld." % [euro, preis]
	k.set_value("kasse", "euro", euro - preis)
	k.save(kasse_pfad)
	var cf := _cfg(pfad)
	var liste: Array = cf.get_value("peripherie", "gekauft", [])
	liste.append(id)
	cf.set_value("peripherie", "gekauft", liste)
	cf.set_value("peripherie", "aktiv", id)
	cf.save(pfad)
	return ""


## Bereits gekauftes Set an alle Werkbänke legen.
static func verwenden(id: String) -> bool:
	if not gekauft(id):
		return false
	var cf := _cfg(pfad)
	cf.set_value("peripherie", "aktiv", id)
	cf.save(pfad)
	return true


static func zuruecksetzen() -> void:
	if FileAccess.file_exists(pfad):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(pfad))
