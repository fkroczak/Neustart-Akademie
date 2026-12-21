class_name Einstellungen
extends RefCounted
## Spieleinstellungen (Mausempfindlichkeit, Lautstärke, Vollbild, Tastenleiste, Detailstufe), gespeichert in
## user://einstellungen.cfg. Werte sind statisch, damit sie Szenenwechsel überstehen.
## Keine Koordinaten; reine Daten und Anwenden auf Engine-Server.

## Speicherort; Tests setzen einen eigenen Pfad.
static var pfad := "user://einstellungen.cfg"
## Faktor auf die Grund-Mausempfindlichkeit des Spielers (0,3–3,0)
static var maus := 1.0
## Gesamtlautstärke in Prozent (0–100)
static var lautstaerke := 80
static var vollbild := false
## Tastenleiste unten rechts (Tipp, Ticket, Zeitraffer) im Spiel einblenden
static var tastenleiste := true
## Grafik-Detailstufe (Grafik.Stufe: 0 Niedrig, 1 Mittel, 2 Hoch)
static var detailstufe := 1
static var _geladen := false


static func laden() -> void:
	_geladen = true
	var cf := ConfigFile.new()
	if cf.load(pfad) != OK:
		return
	maus = clampf(float(cf.get_value("steuerung", "maus", 1.0)), 0.3, 3.0)
	lautstaerke = clampi(int(cf.get_value("ton", "lautstaerke", 80)), 0, 100)
	vollbild = bool(cf.get_value("anzeige", "vollbild", false))
	tastenleiste = bool(cf.get_value("anzeige", "tastenleiste", true))
	detailstufe = clampi(int(cf.get_value("anzeige", "detailstufe", 1)), 0, 2)


static func speichern() -> void:
	var cf := ConfigFile.new()
	cf.set_value("steuerung", "maus", maus)
	cf.set_value("ton", "lautstaerke", lautstaerke)
	cf.set_value("anzeige", "vollbild", vollbild)
	cf.set_value("anzeige", "tastenleiste", tastenleiste)
	cf.set_value("anzeige", "detailstufe", detailstufe)
	cf.save(pfad)


## Lädt beim ersten Aufruf und wendet alles an (Lautstärke, Fenstermodus).
static func anwenden() -> void:
	if not _geladen:
		laden()
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(bus, lautstaerke == 0)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(lautstaerke, 1) / 100.0))
	if Grafik.aktiv:
		Grafik.aktiv.anwenden()
	if DisplayServer.get_name() == "headless":
		return
	var soll := DisplayServer.WINDOW_MODE_FULLSCREEN if vollbild else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != soll:
		DisplayServer.window_set_mode(soll)


static func zuruecksetzen() -> void:
	maus = 1.0
	lautstaerke = 80
	vollbild = false
	tastenleiste = true
	detailstufe = 1
	speichern()
	anwenden()
