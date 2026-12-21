class_name Tastenkappe
extends Control
## Eine Taste, gezeichnet wie eine echte Tastaturtaste: helle Oberseite, dunklere Flanke unten,
## abgerundete Ecken. Breite wächst mit der Beschriftung (Esc, Enter, Maus).
## 2D-Oberfläche, Pixelmaße auf Basis 1600 × 900.

const HOEHE := 30.0
const FLANKE := 4.0
const C_OBEN := Color(0.96, 0.97, 0.98)
const C_FLANKE := Color(0.62, 0.65, 0.7)
const C_RAND := Color(0.42, 0.45, 0.5)
const C_TEXT := Color(0.1, 0.12, 0.16)

var taste := ""


static func erstellen(t: String) -> Tastenkappe:
	var k := Tastenkappe.new()
	k.taste = t
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.custom_minimum_size = Vector2(breite(t), HOEHE + FLANKE)
	return k


static func _fs(t: String, h := HOEHE) -> int:
	return roundi((17.0 if t.length() == 1 else 13.0) * h / HOEHE)


static func breite(t: String, h := HOEHE) -> float:
	var w := ThemeDB.fallback_font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(t, h)).x
	return maxf(h, w + 16.0 * h / HOEHE)


func _draw() -> void:
	zeichnen(self, size / 2.0, taste)


## Zeichnet eine Kappe mit Mittelpunkt m auf ein beliebiges CanvasItem (h = Höhe der Oberseite).
static func zeichnen(c: CanvasItem, m: Vector2, t: String, h := HOEHE) -> void:
	var w := breite(t, h)
	var fl := FLANKE * h / HOEHE
	var r := Rect2(m - Vector2(w / 2.0, (h + fl) / 2.0), Vector2(w, h + fl))
	var schatten := StyleBoxFlat.new()
	schatten.bg_color = Color(0, 0, 0, 0.4)
	schatten.set_corner_radius_all(6)
	c.draw_style_box(schatten, Rect2(r.position + Vector2(0, 2), r.size))
	var flanke := StyleBoxFlat.new()
	flanke.bg_color = C_FLANKE
	flanke.set_corner_radius_all(6)
	flanke.border_color = C_RAND
	flanke.set_border_width_all(1)
	c.draw_style_box(flanke, r)
	var oben := StyleBoxFlat.new()
	oben.bg_color = C_OBEN
	oben.set_corner_radius_all(5)
	c.draw_style_box(oben, Rect2(r.position + Vector2(2, 1), Vector2(w - 4, h - 2)))
	var font := ThemeDB.fallback_font
	var fs := _fs(t, h)
	var tw := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var mitte_y := r.position.y + h / 2.0
	c.draw_string(font, Vector2(m.x - tw / 2.0, mitte_y + (font.get_ascent(fs) - font.get_descent(fs)) / 2.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, C_TEXT)
