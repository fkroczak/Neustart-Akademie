class_name EsdLadung
extends Control
## Statische Aufladung des Spielers (Body-Voltage) als Leiste oben links. Nur sichtbar, wenn ein Gaming-PC auf
## der Werkbank steht und kein ESD-Armband angelegt ist. Gehen lädt auf (Reibung Schuhsohle/Boden), Stehen baut
## langsam ab, Armband und Berühren des blanken Gehäuserahmens entladen gefahrlos. Wer mit hoher Ladung ein
## Bauteil anfasst, entlädt sich über das Bauteil: Ab GRENZE nimmt es Schaden (Schadenskasse).
## Werte: Menschen laden sich beim Gehen auf Kunststoffboden auf mehrere kV auf; Bauteile der HBM-Klasse 2
## vertragen 2 … 4 kV (ANSI/ESDA/JEDEC JS-001), empfindliche Halbleiter deutlich weniger. Spürbar wird ein
## Funke erst ab etwa 3 kV – darunter merkt man den Schaden nicht.
## Liegt in Game.hud.root (Basis 1600 × 900) oben links unter Uhr und Arbeitsauftrag.

const MAX_V := 8000.0
const GRENZE := 2000.0       ## V: ab hier nimmt das berührte Bauteil Schaden
const AUFLADEN := 260.0      ## V je gegangenem Meter
const ABBAU := 0.04          ## Anteil je Sekunde im Stehen (Luftfeuchte, Ableitung über die Schuhe)
const BREITE := 240.0

static var volt := 0.0

var _text: Label


static func holen() -> EsdLadung:
	if not Game.hud:
		return null
	var root: Control = Game.hud.root
	var a: EsdLadung = root.get_node_or_null("EsdLadung")
	if a:
		return a
	a = EsdLadung.new()
	a.name = "EsdLadung"
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.position = Vector2(20, 86)
	a.size = Vector2(BREITE, 44)
	root.add_child(a)
	a._text = Label.new()
	a._text.position = Vector2(0, -2)
	a._text.add_theme_font_size_override("font_size", 14)
	a._text.add_theme_color_override("font_outline_color", Color.BLACK)
	a._text.add_theme_constant_override("outline_size", 4)
	a.add_child(a._text)
	return a


static func zuruecksetzen() -> void:
	volt = 0.0


## Gefahrlos entladen (Armband, blanker Gehäuserahmen).
static func entladen() -> void:
	volt = 0.0


## Ein Bauteil wird berührt (GamingPC.eingriff). Ohne Armband springt die Ladung über das Bauteil.
static func beruehrt(teil: String, pc) -> void:
	if EsdArmband.angelegt:
		volt = 0.0
		return
	var v := volt
	volt = 0.0
	if v < GRENZE:
		return
	var schaden: Array = _schaden(teil, pc)
	var kv := ("%.1f" % (v / 1000.0)).replace(".", ",")
	Game.msg("Knack – ein Funke springt auf %s über (%s kV)! Ohne ESD-Armband hast du das Bauteil beschädigt." % [schaden[0], kv])
	Schadenskasse.melden(schaden[0], "ESD-Entladung mit %s kV ohne Armband%s" % [kv, schaden[2]], schaden[1])


## [Anzeigename, Euro, Folge] – und die Folge am Gerät setzen.
static func _schaden(teil: String, pc) -> Array:
	match teil:
		"ram":
			for sl in ["A2", "B2"]:
				if pc.ram_zustand[sl] in ["ok", "neu"]:
					pc.ram_zustand[sl] = "defekt"
					return ["den RAM-Riegel in %s" % sl, 49, " – Riegel liefert seitdem Speicherfehler"]
			return ["das Mainboard", 189, " – Vorschädigung, fällt evtl. erst Wochen später aus"]
		"gpu", "gpu_slot", "gpu_strom":
			if pc.gpu_da:
				pc.gpu_vram_defekt = true
				return ["die Grafikkarte", 389, " – Videospeicher zeigt seitdem Bildfehler"]
	return ["das Mainboard", 189, " – Vorschädigung, fällt evtl. erst Wochen später aus"]


func _sichtbar() -> bool:
	if EsdArmband.angelegt or not (Game.pc is GamingPC) or not Game.fall:
		return false
	return bool(Game.fall.get("pc_on_bench"))


func _process(delta: float) -> void:
	if EsdArmband.angelegt:
		volt = 0.0
	elif Game.player:
		var v: Vector3 = Game.player.velocity
		var weg := Vector2(v.x, v.z).length() * delta
		if weg > 0.0:
			volt = minf(volt + weg * AUFLADEN, MAX_V)
		else:
			volt = maxf(volt - volt * ABBAU * delta * Game.speed, 0.0)
	visible = _sichtbar()
	if visible:
		_text.text = "Statische Aufladung: %s kV%s" % [("%.1f" % (volt / 1000.0)).replace(".", ","),
			" – Bauteile in Gefahr!" if volt >= GRENZE else " (kein ESD-Armband)"]
		_text.add_theme_color_override("font_color", Color(1, 0.45, 0.35) if volt >= GRENZE else Color(0.95, 0.95, 0.95))
		queue_redraw()


func _draw() -> void:
	var y := 20.0
	var h := 12.0
	draw_rect(Rect2(0, y, BREITE, h), Color(0, 0, 0, 0.55))
	var a := volt / MAX_V
	var farbe := Color(0.35, 0.75, 1.0).lerp(Color(1.0, 0.3, 0.2), clampf(volt / GRENZE, 0.0, 1.0))
	draw_rect(Rect2(1, y + 1, (BREITE - 2) * a, h - 2), farbe)
	var gx := BREITE * GRENZE / MAX_V
	draw_line(Vector2(gx, y - 3), Vector2(gx, y + h + 3), Color(1, 0.85, 0.2), 2.0)
	draw_rect(Rect2(0, y, BREITE, h), Color(1, 1, 1, 0.5), false, 1.0)
