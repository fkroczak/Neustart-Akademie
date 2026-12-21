class_name FensterOSFenster
extends PanelContainer
## Ein Fenster in Fenster OS im Stil von Windows 11: abgerundeter Rahmen, Titelleiste mit Symbol,
## Titel und Schließen-Schaltfläche. Der Inhalt kommt in `inhalt`.
## Koordinaten: Pixel der Fenster-OS-Oberfläche (1280 × 720), Ursprung oben links.

signal geschlossen

var id := ""
var inhalt: VBoxContainer
var titel_label: Label


static func stil(farbe: Color, radius: int = 8, rand: Color = Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = farbe
	s.set_corner_radius_all(radius)
	if rand.a > 0:
		s.border_color = rand
		s.set_border_width_all(1)
	return s


func _init(titel: String = "", symbol: String = "app", id_: String = "") -> void:
	id = id_
	add_theme_stylebox_override("panel", stil(Color(0.98, 0.98, 0.99), 8, Color(0.75, 0.77, 0.8)))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	add_child(v)
	var leiste := HBoxContainer.new()
	leiste.custom_minimum_size.y = 32
	leiste.add_theme_constant_override("separation", 8)
	v.add_child(leiste)
	var abstand := Control.new()
	abstand.custom_minimum_size.x = 4
	leiste.add_child(abstand)
	leiste.add_child(FensterSymbol.neu(symbol, 16))
	titel_label = Label.new()
	titel_label.text = titel
	titel_label.add_theme_font_size_override("font_size", 13)
	titel_label.add_theme_color_override("font_color", Color(0.1, 0.1, 0.12))
	titel_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titel_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	leiste.add_child(titel_label)
	var zu := Button.new()
	zu.text = "×"
	zu.flat = true
	zu.focus_mode = Control.FOCUS_NONE
	zu.custom_minimum_size = Vector2(46, 32)
	zu.add_theme_font_size_override("font_size", 18)
	zu.add_theme_color_override("font_color", Color(0.15, 0.15, 0.17))
	zu.add_theme_color_override("font_hover_color", Color.WHITE)
	zu.add_theme_stylebox_override("hover", stil(Color(0.77, 0.17, 0.11), 4))
	zu.tooltip_text = "Schließen"
	zu.pressed.connect(schliessen)
	leiste.add_child(zu)
	var rand := MarginContainer.new()
	for seite in ["left", "right", "bottom"]:
		rand.add_theme_constant_override("margin_" + seite, 14)
	rand.add_theme_constant_override("margin_top", 6)
	rand.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(rand)
	inhalt = VBoxContainer.new()
	inhalt.add_theme_constant_override("separation", 8)
	rand.add_child(inhalt)


func schliessen() -> void:
	geschlossen.emit()
	queue_free()


## Textzeile im Fensterinhalt (dunkle Schrift auf hellem Grund).
func text(t: String, groesse: int = 13, farbe: Color = Color(0.1, 0.1, 0.12)) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Feste Breite, damit der umbrechende Text beim Bemessen des Fensters nicht unendlich hoch wird
	l.custom_minimum_size.x = maxf(custom_minimum_size.x - 28.0, 240.0)
	inhalt.add_child(l)
	return l


## Schaltfläche im Stil von Windows 11 (hell, Akzent = blau gefüllt).
static func knopf(t: String, akzent: bool = false) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(96, 30)
	b.add_theme_font_size_override("font_size", 13)
	var grund := Color(0.0, 0.37, 0.72) if akzent else Color(0.99, 0.99, 0.99)
	b.add_theme_stylebox_override("normal", stil(grund, 4, Color(0.8, 0.8, 0.82)))
	b.add_theme_stylebox_override("hover", stil(grund.lightened(0.08) if akzent else Color(0.95, 0.95, 0.96), 4, Color(0.8, 0.8, 0.82)))
	b.add_theme_stylebox_override("pressed", stil(grund.darkened(0.1), 4, Color(0.8, 0.8, 0.82)))
	b.add_theme_stylebox_override("disabled", stil(Color(0.95, 0.95, 0.96), 4, Color(0.88, 0.88, 0.9)))
	var schrift := Color.WHITE if akzent else Color(0.1, 0.1, 0.12)
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(k, schrift)
	b.add_theme_color_override("font_disabled_color", Color(0.6, 0.6, 0.62))
	return b
