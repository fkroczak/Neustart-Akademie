class_name DrehmomentAnzeige
extends Control
## Anzeige beim Festziehen einer Schraube (unter dem Fadenkreuz): Balken mit grünem Sollbereich, Zeiger
## steigt, solange [E] gehalten wird. Werte als Anteil 0 … 1 der Skala (1 = Gewinde/Kopf am Ende).
## Liegt in Game.hud.root (Basis 1600 × 900), wird nur während eines Anzugs gezeigt.

const BREITE := 260.0
const HOEHE := 16.0

var wert := 0.0
var soll_von := 0.5
var soll_bis := 0.75
var titel := ""
var _titel_label: Label


static func holen() -> DrehmomentAnzeige:
	var root: Control = Game.hud.root
	var a: DrehmomentAnzeige = root.get_node_or_null("Drehmoment")
	if a:
		return a
	a = DrehmomentAnzeige.new()
	a.name = "Drehmoment"
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.set_anchors_preset(Control.PRESET_CENTER)
	a.position = Vector2(-BREITE / 2, -150)   # über dem Fadenkreuz, die Tastenhinweise stehen darunter
	a.size = Vector2(BREITE, 60)
	a.visible = false
	root.add_child(a)
	a._titel_label = Label.new()
	a._titel_label.position = Vector2(0, -2)
	a._titel_label.add_theme_font_size_override("font_size", 15)
	a._titel_label.add_theme_color_override("font_outline_color", Color.BLACK)
	a._titel_label.add_theme_constant_override("outline_size", 4)
	a.add_child(a._titel_label)
	return a


func zeigen(t: String, von: float, bis: float) -> void:
	titel = t
	soll_von = von
	soll_bis = bis
	wert = 0.0
	_titel_label.text = t
	visible = true
	queue_redraw()


func setzen(w: float) -> void:
	wert = w
	queue_redraw()


func verbergen() -> void:
	visible = false


func _draw() -> void:
	var y := 24.0
	draw_rect(Rect2(0, y, BREITE, HOEHE), Color(0.08, 0.08, 0.09, 0.85))
	draw_rect(Rect2(soll_von * BREITE, y, (soll_bis - soll_von) * BREITE, HOEHE), Color(0.2, 0.7, 0.3, 0.9))
	draw_rect(Rect2(soll_bis * BREITE, y, (1.0 - soll_bis) * BREITE, HOEHE), Color(0.75, 0.2, 0.15, 0.75))
	var x := clampf(wert, 0.0, 1.0) * BREITE
	draw_rect(Rect2(x - 2, y - 4, 4, HOEHE + 8), Color(1, 1, 1))
	draw_rect(Rect2(0, y, BREITE, HOEHE), Color(0.9, 0.9, 0.9), false, 1.0)
