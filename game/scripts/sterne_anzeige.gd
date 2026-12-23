class_name SterneAnzeige
extends Control
## Fünf gezeichnete Sterne für den Ruf (Ruf.sterne(), halbe Sterne möglich). Die Standardschrift
## hat kein Sternzeichen, deshalb als Polygone. Größe über custom_minimum_size (Höhe = Sterngröße).

var wert := 0.0:
	set(v):
		wert = v
		queue_redraw()
const VOLL := Color(1.0, 0.8, 0.25)
const LEER := Color(0.3, 0.34, 0.4)


func _init(w := 0.0, hoehe := 26.0) -> void:
	wert = w
	custom_minimum_size = Vector2(hoehe * 5.6, hoehe)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var h := size.y
	for i in 5:
		var mitte := Vector2(h * 0.5 + i * h * 1.12, h * 0.52)
		var pts := _stern(mitte, h * 0.5)
		draw_colored_polygon(pts, LEER)
		var anteil := clampf(wert - i, 0.0, 1.0)
		if anteil >= 1.0:
			draw_colored_polygon(pts, VOLL)
		elif anteil > 0.0:
			# halber Stern: linke Hälfte des Umrisses
			var links := PackedVector2Array()
			var grenze := mitte.x - h * 0.5 + h * anteil
			for p in Geometry2D.clip_polygons(pts, PackedVector2Array([Vector2(grenze, 0), Vector2(mitte.x + h, 0), Vector2(mitte.x + h, h), Vector2(grenze, h)])):
				links = p
				break
			if links.size() >= 3:
				draw_colored_polygon(links, VOLL)


static func _stern(m: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in 10:
		var a := -PI / 2 + k * PI / 5
		var rr := r if k % 2 == 0 else r * 0.45
		pts.append(m + Vector2(cos(a), sin(a)) * rr)
	return pts
