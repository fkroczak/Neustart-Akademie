class_name Peripherie
extends RefCounted
## Arbeitsplatz-Ausstattung der Werkstatt: Tastatur-Maus-Sets (Kategorie „eingabe“) und Boot-Sticks
## (Kategorie „boot“). Katalog, Kauf über die Werkstattkasse und das aktive Teil je Kategorie.
## Bessere Eingabegeräte verkürzen Tipp- und Klickzeiten (eingabe_zeit()), schnellere Boot-Sticks
## die Ladezeit der Diagnose-Werkzeuge (boot_zeit()).
## Gekaufte Teile und die aktiven Teile liegen in user://werkstatt.cfg; die Werkstattkasse teilt sich
## die Datei mit den Tagesaufträgen (user://tagesauftraege.cfg, Abschnitt „kasse“, Schlüssel „euro“).
## Keine Koordinaten; Modelle baut PeripherieModell.

## Stufen in Shop-Reihenfolge. Marken sind fiktiv. faktor = Anteil der Standard-Eingabezeit.
const SETS := [
	{"id": "standard", "preis": 0, "faktor": 1.0, "name": "Büroset Kronwerk Office 300",
		"tastatur": "Kronwerk Office K300", "maus": "Kronwerk Office M300",
		"kurz": "Kabelgebundenes Standard-Büroset, deutsches ISO-Layout. Liegt in jeder Werkstatt.",
		"effekt": "Tippen und Klicken in normaler Zeit.",
		"tastatur_info": "USB-Tastatur Kronwerk Office K300 (fiktiv), kabelgebunden.\nDeutsches ISO-Layout (QWERTZ, DIN 2137-1), 105 Tasten: großes Enter über zwei Reihen und eine eigene Taste < > | links neben der linken Umschalttaste – die fehlt beim US-Layout (ANSI, 104 Tasten).\nRubberdome-Tasten, Ziffernblock, ausklappbare Füße.\nOhne Tastatur nimmt der PC keine Tastenanschläge an.",
		"maus_info": "Optische USB-Maus Kronwerk Office M300 (fiktiv), kabelgebunden, symmetrisch für Links- und Rechtshänder.\nZwei Tasten, Scrollrad mit Klick, 1000 dpi.\nOhne Maus gibt es keinen Mauszeiger – Klicken auf dem Bildschirm geht nicht."},
	{"id": "komfort", "preis": 180, "faktor": 0.85, "name": "Komfortset Feinwerk Meister",
		"tastatur": "Feinwerk Meister K", "maus": "Feinwerk Meister M4",
		"kurz": "Flache Tastatur mit Mulden-Kappen, ergonomische Maus mit Daumenrad. Für lange Werkstatttage.",
		"effekt": "Tippen und Klicken 15 % schneller.",
		"tastatur_info": "Flachtastatur Feinwerk Meister K (fiktiv), USB-Kabel.\nDeutsches ISO-Layout, 105 Tasten mit Scherenmechanik und runden Mulden in den Kappen – der Finger findet die Tastenmitte von selbst.\nFlacher Keil: Handgelenke bleiben fast gerade.",
		"maus_info": "Ergonomische Maus Feinwerk Meister M4 (fiktiv), USB-Kabel.\nForm für Rechtshänder: die Hand liegt leicht gekippt, die Daumenablage stützt.\nMetall-Scrollrad mit Freilauf, Daumenrad für waagerechtes Scrollen, Vor/Zurück-Tasten, 8000 dpi."},
	{"id": "profi", "preis": 260, "faktor": 0.75, "name": "Profiset Kobalt",
		"tastatur": "Kobalt Schattenpirsch V2", "maus": "Kobalt ProGriff V2",
		"kurz": "Flache optische Tastatur mit RGB-Beleuchtung und Medienrad, präzise Ergonomie-Maus mit sechs Tasten.",
		"effekt": "Tippen und Klicken 25 % schneller.",
		"tastatur_info": "Flache optische Tastatur Kobalt Schattenpirsch V2 (fiktiv), USB-Kabel.\nDeutsches ISO-Layout, 105 Tasten. Optische Schalter lösen per Lichtschranke aus – kein Kontaktprellen.\nRGB-Beleuchtung je Taste, Aluminium-Deckplatte, Medienrad für die Lautstärke.",
		"maus_info": "Ergonomische Präzisionsmaus Kobalt ProGriff V2 (fiktiv), USB-Kabel.\nSechs programmierbare Tasten, beleuchtetes Scrollrad, DPI-Taste (bis 30 000 dpi).\nGriffflanken aus gummiertem Kunststoff, Form für Rechtshänder."},
]

## Boot-Sticks für Diagnose-Werkzeuge. faktor = Anteil der Ladezeit des Standard-Sticks.
## Größen in Metern (Liegemaß in der Schublade).
const BOOTSTICKS := [
	{"id": "rettungsstick", "preis": 0, "faktor": 1.0, "name": "USB-Stick „Rettungsstick“ 16 GB",
		"groesse": Vector3(0.02, 0.008, 0.055), "farbe": Color(0.9, 0.5, 0.1),
		"kurz": "Einfacher USB-2.0-Stick mit zwei fest aufgespielten Werkzeugen.",
		"effekt": "Werkzeuge laden in normaler Zeit.",
		"info": "Bootfähiger USB-2.0-Stick (liest etwa 30 MB/s) mit MemTest86+ (Speichertest) und Clonezilla (Datenträger klonen).\nFür jedes weitere Werkzeug müsste der Stick neu beschrieben werden."},
	{"id": "multiboot", "preis": 40, "faktor": 0.5, "name": "Multiboot-Stick Flinkdisk Turbo 128 GB",
		"groesse": Vector3(0.021, 0.008, 0.045), "farbe": Color(0.75, 0.1, 0.12),
		"kurz": "Schneller USB-3.2-Stick mit Ventoy: beliebig viele ISO-Abbilder, Auswahl im Bootmenü.",
		"effekt": "Werkzeuge laden doppelt so schnell, mehr Werkzeuge an Bord.",
		"info": "USB-Stick Flinkdisk Turbo 128 GB (fiktiv), USB 3.2 Gen 1 (5 Gbit/s), liest bis etwa 400 MB/s.\nMit Ventoy (Open Source): ISO-Dateien einfach auf den Stick kopieren, beim Start erscheint ein Auswahlmenü.\nAn Bord: MemTest86+, Clonezilla, GParted Live, SystemRescue, Fenster-OS-Installation.\nTipp: An einen blauen USB-3-Port stecken, sonst bremst USB 2.0 auf etwa 30 MB/s."},
	{"id": "isolaufwerk", "preis": 150, "faktor": 0.35, "name": "ISO-Laufwerk ImagoDrive Mini Pro",
		"groesse": Vector3(0.048, 0.011, 0.082), "farbe": Color(0.16, 0.17, 0.19),
		"kurz": "SSD-Laufwerk, das ISO-Abbilder als virtuelles DVD-Laufwerk bereitstellt. Schreibschutz und Verschlüsselung.",
		"effekt": "Werkzeuge laden fast dreimal so schnell, bootet auch dort, wo ein Stick scheitert.",
		"info": "ISO-Laufwerk ImagoDrive Mini Pro (fiktiv): SSD im Kleingehäuse mit Display und Tasten, USB-C.\nStellt ein gewähltes ISO-Abbild als virtuelles DVD-Laufwerk bereit – bootet so auch alte PCs und Installationsmedien, die vom USB-Stick nicht starten.\nSchreibschutz-Schalter: ein verseuchter Kunden-PC kann nichts auf das Laufwerk schreiben.\nHardware-Verschlüsselung (AES-256) mit PIN für Images mit Kundendaten."},
]

const KATEGORIEN := {"eingabe": "Tastatur & Maus", "boot": "Boot-Stick"}
const _AKTIV_SCHLUESSEL := {"eingabe": "aktiv", "boot": "aktiv_boot"}

static var pfad := "user://werkstatt.cfg"
static var kasse_pfad := "user://tagesauftraege.cfg"


## Katalog einer Kategorie.
static func katalog(kat: String) -> Array:
	return BOOTSTICKS if kat == "boot" else SETS


static func kategorie(id: String) -> String:
	for s in BOOTSTICKS:
		if s["id"] == id:
			return "boot"
	return "eingabe"


static func daten(id: String) -> Dictionary:
	for s in SETS + BOOTSTICKS:
		if s["id"] == id:
			return s
	return SETS[0]


static func _cfg(p: String) -> ConfigFile:
	var cf := ConfigFile.new()
	cf.load(p)
	return cf


## Aktives Teil der Kategorie („standard“ bzw. „rettungsstick“ ohne Kauf).
static func aktiv(kat := "eingabe") -> String:
	var grund: String = katalog(kat)[0]["id"]
	var id := str(_cfg(pfad).get_value("peripherie", _AKTIV_SCHLUESSEL[kat], grund))
	return id if gekauft(id) else grund


## Dauer eines Handgriffs am PC (Tippen, Klicken) mit dem aktiven Tastatur-Maus-Set.
static func eingabe_zeit(sek: float) -> float:
	return sek * float(daten(aktiv("eingabe"))["faktor"]) * Skills.faktor("eingabe")


## Ladezeit eines Diagnose-Werkzeugs vom aktiven Boot-Stick.
static func boot_zeit(sek: float) -> float:
	return sek * float(daten(aktiv("boot"))["faktor"]) * Skills.faktor("boot")


static func gekauft(id: String) -> bool:
	if daten(id)["preis"] == 0:
		return true
	var liste: Array = _cfg(pfad).get_value("peripherie", "gekauft", [])
	return id in liste


## Stand der Werkstattkasse in €.
static func kasse() -> int:
	return int(_cfg(kasse_pfad).get_value("kasse", "euro", 0))


## Teil kaufen und gleich verwenden. Rückgabe: "" bei Erfolg, sonst der Grund.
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
	cf.set_value("peripherie", _AKTIV_SCHLUESSEL[kategorie(id)], id)
	cf.save(pfad)
	return ""


## Bereits gekauftes Teil wieder in Benutzung nehmen.
static func verwenden(id: String) -> bool:
	if not gekauft(id):
		return false
	var cf := _cfg(pfad)
	cf.set_value("peripherie", _AKTIV_SCHLUESSEL[kategorie(id)], id)
	cf.save(pfad)
	return true


static func zuruecksetzen() -> void:
	if FileAccess.file_exists(pfad):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(pfad))
