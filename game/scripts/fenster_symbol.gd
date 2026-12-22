class_name FensterSymbol
extends Control
## Gezeichnete Symbole für Fenster OS (Taskleiste, Startmenü, Fenstertitel).
## Eigenes, fiktives Design im flachen Stil von Windows 11 – keine echten Logos.
## Koordinaten: Steuerelement-Pixel, das Symbol füllt ein Quadrat in der Mitte.

var art := "app"
var farbe := Color(0.0, 0.37, 0.72)


static func neu(art_: String, groesse: float, farbe_: Color = Color(0.0, 0.37, 0.72)) -> FensterSymbol:
	var s := FensterSymbol.new()
	s.art = art_
	s.farbe = farbe_
	s.custom_minimum_size = Vector2(groesse, groesse)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s


func _draw() -> void:
	var n := minf(size.x, size.y)
	var o := (size - Vector2(n, n)) / 2
	var k := n / 24.0   # Entwurf auf 24 × 24
	var dunkel := Color(0.12, 0.12, 0.14)
	match art:
		"start":
			# Fiktives Logo: Fensterrahmen mit aufgehender Sonne (Fenster OS)
			draw_rect(Rect2(o + Vector2(3, 4) * k, Vector2(18, 16) * k), farbe)
			draw_rect(Rect2(o + Vector2(5, 6) * k, Vector2(14, 12) * k), Color(0.86, 0.94, 1.0))
			draw_circle(o + Vector2(12, 18) * k, 5 * k, Color(1.0, 0.72, 0.2))
			draw_rect(Rect2(o + Vector2(5, 18) * k, Vector2(14, 2) * k), farbe)
		"suche":
			draw_arc(o + Vector2(10, 10) * k, 6 * k, 0, TAU, 24, dunkel, 2 * k)
			draw_line(o + Vector2(14.5, 14.5) * k, o + Vector2(20, 20) * k, dunkel, 2.4 * k)
		"ordner":
			draw_rect(Rect2(o + Vector2(2, 6) * k, Vector2(9, 3) * k), Color(0.93, 0.7, 0.2))
			draw_rect(Rect2(o + Vector2(2, 8) * k, Vector2(20, 12) * k), Color(1.0, 0.8, 0.3))
		"zahnrad":
			draw_arc(o + Vector2(12, 12) * k, 7 * k, 0, TAU, 8, Color(0.4, 0.42, 0.46), 4 * k)
			draw_circle(o + Vector2(12, 12) * k, 2.5 * k, Color(0.4, 0.42, 0.46))
		"konsole":
			draw_rect(Rect2(o + Vector2(2, 4) * k, Vector2(20, 16) * k), Color(0.12, 0.12, 0.14))
			draw_polyline(PackedVector2Array([o + Vector2(5, 8) * k, o + Vector2(9, 11) * k, o + Vector2(5, 14) * k]), Color.WHITE, 1.6 * k)
			draw_line(o + Vector2(11, 15) * k, o + Vector2(17, 15) * k, Color.WHITE, 1.6 * k)
		"ausfuehren":
			draw_rect(Rect2(o + Vector2(2, 4) * k, Vector2(20, 16) * k), Color(0.85, 0.9, 0.96))
			draw_rect(Rect2(o + Vector2(2, 4) * k, Vector2(20, 4) * k), farbe)
			draw_line(o + Vector2(7, 14) * k, o + Vector2(16, 14) * k, farbe, 2 * k)
			draw_polyline(PackedVector2Array([o + Vector2(13, 11) * k, o + Vector2(16, 14) * k, o + Vector2(13, 17) * k]), farbe, 2 * k)
		"monitor":
			draw_rect(Rect2(o + Vector2(2, 4) * k, Vector2(20, 13) * k), Color(0.15, 0.17, 0.2))
			draw_polyline(PackedVector2Array([o + Vector2(4, 13) * k, o + Vector2(8, 13) * k, o + Vector2(10, 8) * k, o + Vector2(13, 15) * k, o + Vector2(15, 11) * k, o + Vector2(20, 11) * k]), Color(0.3, 0.95, 0.5), 1.5 * k)
			draw_rect(Rect2(o + Vector2(9, 17) * k, Vector2(6, 3) * k), Color(0.4, 0.42, 0.46))
		"verwaltung":
			draw_rect(Rect2(o + Vector2(2, 3) * k, Vector2(20, 15) * k), Color(0.55, 0.6, 0.66))
			draw_rect(Rect2(o + Vector2(4, 5) * k, Vector2(16, 11) * k), Color(0.88, 0.92, 0.96))
			draw_rect(Rect2(o + Vector2(6, 7) * k, Vector2(5, 7) * k), farbe)
			draw_rect(Rect2(o + Vector2(13, 7) * k, Vector2(5, 3) * k), Color(0.3, 0.65, 0.35))
			draw_rect(Rect2(o + Vector2(8, 18) * k, Vector2(8, 3) * k), Color(0.4, 0.42, 0.46))
		"festplatte":
			draw_rect(Rect2(o + Vector2(2, 7) * k, Vector2(20, 10) * k), Color(0.55, 0.6, 0.66))
			draw_circle(o + Vector2(18, 12) * k, 1.4 * k, Color(0.3, 0.9, 0.4))
		"netz":
			for i in 4:
				var h := (i + 1) * 4.0
				draw_rect(Rect2(o + Vector2(3 + i * 5, 20 - h) * k, Vector2(3, h) * k), dunkel)
		"netz_aus":
			draw_arc(o + Vector2(12, 12) * k, 8 * k, PI * 1.15, PI * 1.85, 16, Color(0.6, 0.6, 0.62), 2 * k)
			draw_line(o + Vector2(5, 19) * k, o + Vector2(19, 5) * k, Color(0.8, 0.15, 0.15), 2 * k)
		"lautsprecher":
			draw_colored_polygon(PackedVector2Array([o + Vector2(3, 9) * k, o + Vector2(7, 9) * k, o + Vector2(12, 4) * k, o + Vector2(12, 20) * k, o + Vector2(7, 15) * k, o + Vector2(3, 15) * k]), dunkel)
			draw_arc(o + Vector2(12, 12) * k, 5 * k, -0.8, 0.8, 8, dunkel, 1.5 * k)
			draw_arc(o + Vector2(12, 12) * k, 8.5 * k, -0.8, 0.8, 8, dunkel, 1.5 * k)
		"power":
			draw_arc(o + Vector2(12, 13) * k, 7 * k, -PI / 2 + 0.6, PI * 1.5 - 0.6, 24, dunkel, 2 * k)
			draw_line(o + Vector2(12, 3) * k, o + Vector2(12, 12) * k, dunkel, 2 * k)
		"benutzer":
			draw_circle(o + Vector2(12, 12) * k, 11 * k, Color(0.82, 0.86, 0.9))
			draw_circle(o + Vector2(12, 9) * k, 4 * k, Color(0.45, 0.5, 0.56))
			draw_arc(o + Vector2(12, 21) * k, 7 * k, PI, TAU, 16, Color(0.45, 0.5, 0.56), 4 * k)
		"fehler":
			draw_circle(o + Vector2(12, 12) * k, 10 * k, Color(0.8, 0.15, 0.15))
			draw_line(o + Vector2(8, 8) * k, o + Vector2(16, 16) * k, Color.WHITE, 2.2 * k)
			draw_line(o + Vector2(16, 8) * k, o + Vector2(8, 16) * k, Color.WHITE, 2.2 * k)
		"warnung":
			draw_colored_polygon(PackedVector2Array([o + Vector2(12, 2) * k, o + Vector2(23, 21) * k, o + Vector2(1, 21) * k]), Color(0.98, 0.75, 0.1))
			draw_rect(Rect2(o + Vector2(11, 8) * k, Vector2(2, 7) * k), dunkel)
			draw_rect(Rect2(o + Vector2(11, 17) * k, Vector2(2, 2) * k), dunkel)
		"info":
			draw_circle(o + Vector2(12, 12) * k, 10 * k, farbe)
			draw_rect(Rect2(o + Vector2(11, 10) * k, Vector2(2, 8) * k), Color.WHITE)
			draw_rect(Rect2(o + Vector2(11, 6) * k, Vector2(2, 2) * k), Color.WHITE)
		_:
			draw_rect(Rect2(o + Vector2(3, 3) * k, Vector2(18, 18) * k), farbe)
			draw_rect(Rect2(o + Vector2(3, 3) * k, Vector2(18, 4) * k), farbe.darkened(0.3))
