class_name TastenHinweis
extends VBoxContainer
## Kontextbezogene Tasten-Hinweise unter dem Fadenkreuz: runde Tastenkappe plus kurze
## Beschreibung je Aktion. Liest die Prompt-Texte der Objekte („Titel – [E] Aktion · [R] Aktion“,
## mehrzeilig möglich) und zerlegt sie. Aktionen mit „halten“ zeigen einen Ring um die Taste,
## der sich beim Gedrückthalten im Uhrzeigersinn füllt (`halten` = Fortschritt 0–1).
## Koordinaten: Bildschirm-Pixel; der Block hängt mittig unter dem Fadenkreuz.

const RADIUS := 15.0          ## Tastenkappe (px)
const RING_ABSTAND := 4.0     ## Lücke zwischen Kappe und Ring
const RING_BREITE := 4.0
const C_KAPPE := Color(0.95, 0.96, 0.98)
const C_TASTE := Color(0.08, 0.1, 0.14)
const C_RING := Color(1.0, 0.8, 0.25)
const C_RING_LEER := Color(0.05, 0.07, 0.1, 0.55)
const C_TITEL := Color(0.75, 0.8, 0.87)

static var _re: RegEx

## Fortschritt der laufenden Halten-Aktion (0–1); < 0 = keine Halten-Aktion aktiv.
var halten := -1.0
var _text := ""
var _ring_ziel: Control = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	alignment = BoxContainer.ALIGNMENT_BEGIN
	add_theme_constant_override("separation", 4)


## Zerlegt einen Prompt in Zeilen: [{"titel": String, "tasten": [{"taste", "text", "halten"}]}].
static func zerlegen(text: String) -> Array:
	if _re == null:
		_re = RegEx.new()
		_re.compile("\\[([A-Z][A-Za-z0-9]{0,4})\\]")
	var zeilen: Array = []
	for zeile in text.split("\n", false):
		var treffer := _re.search_all(zeile)
		var titel := zeile if treffer.is_empty() else zeile.substr(0, treffer[0].get_start())
		var tasten: Array = []
		for i in treffer.size():
			var ende := zeile.length() if i == treffer.size() - 1 else treffer[i + 1].get_start()
			var beschr := _kuerzen(zeile.substr(treffer[i].get_end(), ende - treffer[i].get_end()))
			tasten.append({"taste": treffer[i].get_string(1), "text": beschr, "halten": "halten" in beschr})
		zeilen.append({"titel": _kuerzen(titel), "tasten": tasten})
	return zeilen


## Entfernt Trennzeichen und Leerraum an den Enden.
static func _kuerzen(s: String) -> String:
	var t := s.strip_edges()
	while t != "" and t[0] in " –·-":
		t = t.substr(1).strip_edges()
	while t != "" and t[t.length() - 1] in " –·-":
		t = t.substr(0, t.length() - 1).strip_edges()
	return t


## Zeigt den Prompt an; baut die Anzeige nur neu, wenn sich der Text ändert.
func anzeigen(text: String) -> void:
	if text == _text:
		return
	_text = text
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_ring_ziel = null
	var erste_e: Control = null
	var gruppe: VBoxContainer = null
	var block: VBoxContainer = null
	for z in zerlegen(text):
		# Jede Zeile mit Titel beginnt eine neue Gruppe (dunkles Feld); Zeilen ohne Titel
		# hängen ihre Tasten an die laufende Gruppe an.
		if z["titel"] != "" or gruppe == null:
			gruppe = _gruppe()
			block = null
		if z["titel"] != "":
			var l := _label(z["titel"], 17, C_TITEL)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			gruppe.add_child(l)
		if z["tasten"].is_empty():
			continue
		if block == null:
			block = VBoxContainer.new()
			block.mouse_filter = Control.MOUSE_FILTER_IGNORE
			block.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			block.add_theme_constant_override("separation", 0)
			gruppe.add_child(block)
		for t in z["tasten"]:
			var reihe := HBoxContainer.new()
			reihe.mouse_filter = Control.MOUSE_FILTER_IGNORE
			reihe.add_theme_constant_override("separation", 8)
			block.add_child(reihe)
			var kappe := Control.new()
			kappe.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var d := 2.0 * (RADIUS + RING_ABSTAND + RING_BREITE)
			kappe.custom_minimum_size = Vector2(d, d)
			kappe.draw.connect(_zeichne.bind(kappe, t["taste"], t["halten"]))
			reihe.add_child(kappe)
			var l := _label(t["text"], 19, Color(0.95, 0.96, 0.98))
			l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			reihe.add_child(l)
			if t["halten"] and _ring_ziel == null:
				_ring_ziel = kappe
			if t["taste"] == "E" and erste_e == null:
				erste_e = kappe
	if _ring_ziel == null:
		_ring_ziel = erste_e
	_neu_zeichnen()


## Fortschritt der Halten-Aktion setzen (0–1, < 0 = aus).
func set_halten(p: float) -> void:
	if is_equal_approx(p, halten):
		return
	halten = p
	_neu_zeichnen()


func _neu_zeichnen() -> void:
	if is_instance_valid(_ring_ziel):
		_ring_ziel.queue_redraw()


func _zeichne(c: Control, taste: String, ist_halten: bool) -> void:
	var m := c.size / 2.0
	var r_ring := RADIUS + RING_ABSTAND + RING_BREITE / 2.0
	var aktiv := c == _ring_ziel and halten >= 0.0
	if ist_halten or aktiv:
		c.draw_arc(m, r_ring, 0, TAU, 48, C_RING_LEER, RING_BREITE, true)
	if aktiv:
		c.draw_arc(m, r_ring, -PI / 2, -PI / 2 + TAU * clampf(halten, 0, 1), 48, C_RING, RING_BREITE, true)
	c.draw_circle(m + Vector2(0, 1.5), RADIUS, Color(0, 0, 0, 0.45))
	c.draw_circle(m, RADIUS, C_KAPPE)
	var font := c.get_theme_default_font()
	var fs := 18 if taste.length() == 1 else 12
	var w := font.get_string_size(taste, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	var basis := m + Vector2(-w.x / 2.0, (font.get_ascent(fs) - font.get_descent(fs)) / 2.0)
	c.draw_string(font, basis, taste, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, C_TASTE)


## Halbtransparentes Feld, das sich um seinen Inhalt schmiegt.
func _gruppe() -> VBoxContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.07, 0.1, 0.62)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10
	sb.content_margin_right = 16
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", sb)
	add_child(p)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 2)
	p.add_child(v)
	return v


func _label(text: String, size: int, farbe: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", farbe)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	return l
