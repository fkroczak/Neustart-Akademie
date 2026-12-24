class_name Splashscreen
extends CanvasLayer
## Startbildschirm vor dem Hauptmenü: dunkler Hintergrund mit feinem Leiterbahnraster,
## das Logo (SpielLogo) baut sich auf, darunter ein „Hochfahren“-Balken wie beim POST,
## dann blendet alles aus und gibt das Hauptmenü frei. Taste oder Klick überspringt.
## Erscheint nur einmal je Programmstart (`gezeigt`), nicht bei Szenenwechseln und nicht in Tests.
## Koordinaten: Oberfläche auf der Basis 1600 × 900 (canvas_items), alles mittig verankert.

signal fertig

const C_GRUND := Color(0.035, 0.05, 0.075)
## Dauer bis zum Ausblenden in Sekunden (Aufbau 1,4 s, Balken bis 2,8 s)
const DAUER := 2.8
const AUSBLENDEN := 0.5
const ZEILEN := ["POST ok", "Werkbänke bereit", "Switch und Firewall online", "Kundschaft wartet"]

static var gezeigt := false

var logo: SpielLogo
var balken: ProgressBar
var status: Label
var _root: Control
var _zeit := 0.0
var _schliesst := false


func _ready() -> void:
	layer = 50
	gezeigt = true
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	var grund := _Grund.new()
	grund.set_anchors_preset(Control.PRESET_FULL_RECT)
	grund.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(grund)

	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	mitte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(mitte)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 18)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mitte.add_child(v)
	logo = SpielLogo.new(220.0, false)
	logo.fortschritt = 0.0
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(logo)
	var tag := _label("Level-1-Support im IT-Systemhaus", 20, HUD.C_MUTED)
	v.add_child(tag)
	var abstand := Control.new()
	abstand.custom_minimum_size.y = 26
	v.add_child(abstand)

	balken = ProgressBar.new()
	balken.custom_minimum_size = Vector2(360, 6)
	balken.show_percentage = false
	balken.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	balken.add_theme_stylebox_override("background", HUD._sb(Color(0.1, 0.14, 0.2), Color(0, 0, 0, 0), 3, 0))
	balken.add_theme_stylebox_override("fill", HUD._sb(HUD.C_ACCENT, Color(0, 0, 0, 0), 3, 0))
	v.add_child(balken)
	status = _label(ZEILEN[0], 15, Color(0.45, 0.55, 0.66))
	v.add_child(status)

	var hinweis := _label("Weiter mit beliebiger Taste", 14, Color(0.4, 0.46, 0.54))
	hinweis.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hinweis.offset_top = -48
	hinweis.offset_bottom = -24
	hinweis.offset_left = -300
	hinweis.offset_right = 300
	_root.add_child(hinweis)
	var fussnote := _label("Fiktive Firmen und Marken · Technik nach echten Normen", 13, Color(0.32, 0.38, 0.46))
	fussnote.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fussnote.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	fussnote.offset_left = -520
	fussnote.offset_right = -24
	fussnote.offset_top = -40
	fussnote.offset_bottom = -20
	_root.add_child(fussnote)


func _process(delta: float) -> void:
	if _schliesst:
		return
	_zeit += delta
	logo.fortschritt = _zeit / 1.4
	balken.value = clampf((_zeit - 0.5) / (DAUER - 0.6), 0.0, 1.0) * 100.0
	status.text = ZEILEN[clampi(int(balken.value / 100.0 * ZEILEN.size()), 0, ZEILEN.size() - 1)]
	if _zeit >= DAUER:
		schliessen()


func _input(e: InputEvent) -> void:
	if (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton) and e.is_pressed():
		get_viewport().set_input_as_handled()
		# erster Druck baut sofort fertig auf, zweiter (oder Ablauf) schließt
		if logo.fortschritt < 1.0:
			_zeit = maxf(_zeit, 1.4)
		else:
			schliessen()


## Blendet aus und entfernt den Startbildschirm.
func schliessen() -> void:
	if _schliesst:
		return
	_schliesst = true
	logo.fortschritt = 1.0
	balken.value = 100.0
	var tw := create_tween()
	tw.tween_property(_root, "modulate:a", 0.0, AUSBLENDEN)
	tw.tween_callback(func():
		fertig.emit()
		queue_free())


func _label(t: String, fs: int, c: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Hintergrund: Grundfarbe, weicher Lichtfleck in der Mitte, Raster aus Leiterbahnen mit Lötpunkten.
class _Grund extends Control:
	func _draw() -> void:
		var s := size
		draw_rect(Rect2(Vector2.ZERO, s), C_GRUND)
		var m := s * 0.5
		for i in 12:
			var r := s.y * (0.75 - i * 0.055)
			draw_circle(m + Vector2(0, -s.y * 0.06), r, Color(0.12, 0.26, 0.42, 0.022))
		# Leiterbahnen: feste Pseudozufallsfolge, damit das Bild bei jedem Start gleich aussieht
		var rng := RandomNumberGenerator.new()
		rng.seed = 5009
		var raster := 40.0
		for i in 34:
			var x := floorf(rng.randf() * s.x / raster) * raster
			var y := floorf(rng.randf() * s.y / raster) * raster
			# Bahnen nur am Rand, die Mitte bleibt für das Logo frei
			if absf(x - m.x) < s.x * 0.24 and absf(y - m.y) < s.y * 0.34:
				continue
			var p := Vector2(x, y)
			var pts := PackedVector2Array([p])
			for k in 3:
				var d := Vector2(raster * rng.randi_range(1, 4), 0) if k % 2 == 0 else Vector2(raster, raster * (1 if rng.randf() < 0.5 else -1))
				if rng.randf() < 0.5:
					d.x = -d.x
				p += d
				pts.append(p)
			var c := Color(0.2, 0.36, 0.54, 0.16)
			draw_polyline(pts, c, 2.0, true)
			draw_circle(pts[0], 3.5, Color(0.86, 0.66, 0.32, 0.14))
			draw_circle(pts[pts.size() - 1], 3.5, Color(0.2, 0.36, 0.54, 0.22))
