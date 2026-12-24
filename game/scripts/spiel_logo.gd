class_name SpielLogo
extends Control
## Logo der Neustart-Akademie, komplett per _draw() gezeichnet (keine Bilddatei).
## Emblem: Chip mit Kontaktpins, darauf ein Neustart-Symbol (Ein/Aus-Ring nach IEC 60417-5009
## mit Pfeilspitze am Ringende = „neu starten“) und eine grüne Betriebs-LED. Daneben bzw. darunter
## die Wortmarke „NEUSTART“ / „AKADEMIE“ mit einer Leiterbahn als Unterstrich.
## Koordinaten: Steuerelement-Pixel, Ursprung oben links; alle Maße skalieren mit `groesse`
## (Emblemkante in Pixeln). `quer` = Emblem links, Schrift rechts (Menükopf), sonst gestapelt (Splash).
## `fortschritt` 0 … 1 baut das Logo auf (Ring wächst, Schrift blendet ein); 1 = fertig.

const C_CHIP := Color(0.07, 0.11, 0.17)
const C_CHIP_RAND := Color(0.22, 0.36, 0.52)
const C_PIN := Color(0.86, 0.66, 0.32)
const C_RING := Color(0.38, 0.76, 1.0)
const C_RING_HELL := Color(0.75, 0.92, 1.0)
const C_LED := Color(0.3, 0.95, 0.45)
const C_SCHRIFT := Color(0.95, 0.97, 1.0)
const C_UNTER := Color(0.45, 0.72, 0.98)

## Kantenlänge des Emblems in Pixeln
var groesse := 160.0:
	set(v):
		groesse = v
		_mass_setzen()
var quer := false:
	set(v):
		quer = v
		_mass_setzen()
var fortschritt := 1.0:
	set(v):
		fortschritt = clampf(v, 0.0, 1.0)
		queue_redraw()
## Zeile unter der Wortmarke (leer = keine)
var unterzeile := "":
	set(v):
		unterzeile = v
		_mass_setzen()

var _fett: FontVariation


func _init(g := 160.0, q := false) -> void:
	_fett = FontVariation.new()
	_fett.base_font = ThemeDB.fallback_font
	_fett.variation_embolden = 0.9
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	groesse = g
	quer = q


func _mass_setzen() -> void:
	custom_minimum_size = _gesamtmass()
	size = custom_minimum_size
	queue_redraw()


func _schrift_gross() -> int:
	return int(groesse * (0.42 if quer else 0.36))


func _schrift_klein() -> int:
	return int(groesse * (0.2 if quer else 0.145))


func _wortbreite() -> float:
	var a := _fett.get_string_size("NEUSTART", HORIZONTAL_ALIGNMENT_LEFT, -1, _schrift_gross()).x
	return a * 1.0 + 0.04 * groesse * 7


func _gesamtmass() -> Vector2:
	var w := _wortbreite()
	var zeile := _schrift_klein() * 1.6 if unterzeile != "" else 0.0
	if quer:
		return Vector2(groesse * 1.18 + w, maxf(groesse, groesse * 0.86 + zeile))
	return Vector2(maxf(groesse * 1.1, w), groesse * 1.12 + _schrift_gross() * 1.05 + _schrift_klein() * 1.9 + zeile)


func _draw() -> void:
	var e := groesse
	var emblem_mitte := Vector2(e * 0.5 + (0.0 if quer else (size.x - e) * 0.5), e * 0.5)
	_emblem(emblem_mitte, e)
	var a := smoothstep(0.45, 1.0, fortschritt)
	if a <= 0.0:
		return
	if quer:
		_wortmarke(Vector2(e * 1.18, e * 0.12), false, a)
	else:
		_wortmarke(Vector2(size.x * 0.5, e * 1.12), true, a)


## Chip mit Pins und Neustart-Ring, m = Mitte, e = Kantenlänge
func _emblem(m: Vector2, e: float) -> void:
	var k := e * 0.74   # Chipkörper
	var r := Rect2(m - Vector2(k, k) * 0.5, Vector2(k, k))
	var p := smoothstep(0.0, 0.25, fortschritt)
	# Pins: je Seite fünf, aus dem Körper heraus (Kupfer/Gold), leicht versetzt eingeblendet
	var pin_l := e * 0.1 * p
	var pin_b := e * 0.045
	for i in 5:
		var t := (float(i) - 2.0) * k * 0.18
		for s in [Vector2(0, -1), Vector2(0, 1), Vector2(-1, 0), Vector2(1, 0)]:
			var quer_v := Vector2(s.y, s.x)
			var basis: Vector2 = m + s * k * 0.5 + quer_v * t
			var pr := Rect2(basis, Vector2.ZERO).expand(basis + s * pin_l + quer_v * pin_b * 0.5).expand(basis - quer_v * pin_b * 0.5)
			draw_rect(pr, C_PIN)
	# Körper mit abgerundeten Ecken und Rand
	var sb := StyleBoxFlat.new()
	sb.bg_color = C_CHIP
	sb.border_color = C_CHIP_RAND
	sb.set_border_width_all(maxi(1, int(e * 0.018)))
	sb.set_corner_radius_all(int(e * 0.07))
	sb.anti_aliasing = true
	sb.draw(get_canvas_item(), r)
	# Markierung Pin 1 (Kreis in der Ecke, wie auf echten Chips)
	draw_circle(r.position + Vector2(k, k) * 0.11, e * 0.022, C_CHIP_RAND)
	# Neustart-Ring: Bogen mit Lücke oben, im Uhrzeigersinn wachsend, Pfeilspitze am Ende
	var rr := k * 0.3
	var w := e * 0.065
	var luecke := deg_to_rad(74.0)
	var start := -PI * 0.5 + luecke * 0.5
	var ende_voll := start + TAU - luecke
	var q := smoothstep(0.08, 0.6, fortschritt)
	if q > 0.0:
		var ende := lerpf(start, ende_voll, q)
		# Schein unter dem Ring
		draw_arc(m, rr, start, ende, 64, Color(C_RING, 0.18), w * 2.4, true)
		draw_arc(m, rr, start, ende, 64, C_RING, w, true)
		draw_arc(m, rr - w * 0.22, start, ende, 64, Color(C_RING_HELL, 0.55), w * 0.22, true)
		# Pfeilspitze am wachsenden Ende, tangential (Uhrzeigersinn)
		var pe := m + Vector2(cos(ende), sin(ende)) * rr
		var tang := Vector2(-sin(ende), cos(ende))
		var rad := Vector2(cos(ende), sin(ende))
		var ps := w * 1.05
		draw_colored_polygon(PackedVector2Array([pe + tang * ps * 1.2, pe + rad * ps, pe - rad * ps]), C_RING)
	# senkrechter Strich des Ein/Aus-Symbols in der Lücke
	var s2 := smoothstep(0.35, 0.7, fortschritt)
	if s2 > 0.0:
		var oben := m + Vector2(0, -rr - w * 0.9)
		var unten := m + Vector2(0, lerpf(-rr - w * 0.9, -rr * 0.05, s2))
		draw_line(oben, unten, Color(C_RING, 0.2), w * 2.4, true)
		draw_line(oben, unten, C_RING, w, true)
		draw_circle(oben, w * 0.5, C_RING)
		draw_circle(unten, w * 0.5, C_RING)
	# Betriebs-LED unten rechts, geht zuletzt an
	var led := smoothstep(0.7, 0.85, fortschritt)
	var lp := r.position + Vector2(k * 0.86, k * 0.86)
	draw_circle(lp, e * 0.034, Color(0.1, 0.2, 0.12))
	if led > 0.0:
		draw_circle(lp, e * 0.07, Color(C_LED, 0.18 * led))
		draw_circle(lp, e * 0.03, Color(C_LED, led))


## Wortmarke; mittig = o ist die obere Mitte, sonst die obere linke Ecke
func _wortmarke(o: Vector2, mittig: bool, a: float) -> void:
	var fg := _schrift_gross()
	var fk := _schrift_klein()
	var sp := groesse * 0.04
	var breite := _breite_gesperrt("NEUSTART", _fett, fg, sp)
	var x0 := o.x - breite * 0.5 if mittig else o.x
	var y := o.y + fg * 0.82
	_gesperrt("NEUSTART", Vector2(x0, y), _fett, fg, sp, Color(C_SCHRIFT, a))
	# Leiterbahn als Unterstrich mit Lötpads an den Enden
	var ly := y + fg * 0.2
	var lw := maxf(1.5, groesse * 0.014)
	var lang := breite * smoothstep(0.55, 1.0, fortschritt)
	var bahn := PackedVector2Array([Vector2(x0, ly), Vector2(x0 + lang * 0.62, ly),
		Vector2(x0 + lang * 0.62 + lw * 3, ly + lw * 3), Vector2(x0 + lang, ly + lw * 3)])
	draw_polyline(bahn, Color(C_PIN, a), lw, true)
	draw_circle(Vector2(x0, ly), lw * 1.6, Color(C_PIN, a))
	draw_circle(Vector2(x0 + lang, ly + lw * 3), lw * 1.6, Color(C_PIN, a))
	# AKADEMIE gesperrt auf die Breite von NEUSTART
	var ky := ly + lw * 3 + fk * 1.25
	var sp_k := (breite - _fett.get_string_size("AKADEMIE", HORIZONTAL_ALIGNMENT_LEFT, -1, fk).x) / 7.0
	_gesperrt("AKADEMIE", Vector2(x0, ky), ThemeDB.fallback_font, fk, sp_k, Color(C_UNTER, a))
	if unterzeile != "":
		var f := ThemeDB.fallback_font
		var uw := f.get_string_size(unterzeile, HORIZONTAL_ALIGNMENT_LEFT, -1, fk).x
		var ux := o.x - uw * 0.5 if mittig else x0
		draw_string(f, Vector2(ux, ky + fk * 1.5), unterzeile, HORIZONTAL_ALIGNMENT_LEFT, -1, int(fk * 0.9), Color(0.62, 0.68, 0.76, a))


func _breite_gesperrt(t: String, f: Font, fs: int, sp: float) -> float:
	return f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + sp * (t.length() - 1)


func _gesperrt(t: String, pos: Vector2, f: Font, fs: int, sp: float, c: Color) -> void:
	var x := pos.x
	for ch in t:
		draw_string(f, Vector2(x, pos.y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)
		x += f.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + sp
