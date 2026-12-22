class_name Caesar
extends CanvasLayer
## Interaktive Praktikumsstation „Verschlüsselung": Caesar-Verschiebung. Der Spieler verschlüsselt einen
## Satz (Verschiebung 3) und entschlüsselt den Satz aus der Mappe (Verschiebung 10). Nur A–Z/a–z werden
## zyklisch verschoben, andere Zeichen bleiben. Oberfläche über der Praktikumsmappe; Logik als static.

const C_OK := Color(0.5, 0.82, 0.45)
const C_NEIN := Color(0.9, 0.45, 0.4)

const KLARTEXT_A := "Das Pferd frisst keinen Gurkensalat."
const SHIFT_A := 3
const GEHEIM_B := "Zbswk ne rkcd nso Mkockb-Fobcmrvüccovexq fobcdkxnox!"
const SHIFT_B := 10

var root: Control
var feld_a: LineEdit
var feld_b: LineEdit
var status_a: Label
var status_b: Label
var feedback: Label
var pruefen_btn: Button
var beim_fertig: Callable = Callable()
var beim_schliessen: Callable = Callable()


## Verschiebt A–Z/a–z zyklisch um shift; andere Zeichen bleiben.
static func verschieben(text: String, shift: int) -> String:
	var out := ""
	for c in text:
		var code := c.unicode_at(0)
		if code >= 65 and code <= 90:
			out += char(65 + posmod(code - 65 + shift, 26))
		elif code >= 97 and code <= 122:
			out += char(97 + posmod(code - 97 + shift, 26))
		else:
			out += c
	return out


static func entschluesseln(text: String, shift: int) -> String:
	return verschieben(text, -shift)


static func _gleich(a: String, b: String) -> bool:
	return a.strip_edges().to_lower() == b.strip_edges().to_lower()


func _ready() -> void:
	layer = 22
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = HUD._theme()
	add_child(root)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.05, 0.08, 0.8)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(shade)

	var panel := PanelContainer.new()
	var sb := HUD._sb(HUD.C_BG, Color(0.3, 0.5, 0.75, 0.9), 10, 24)
	sb.border_width_top = 4
	sb.border_color = HUD.C_ACCENT
	panel.add_theme_stylebox_override("panel", sb)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -540
	panel.offset_right = 540
	panel.offset_top = -300
	panel.offset_bottom = 300
	root.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	_label("CAESAR-VERSCHLÜSSELUNG", 30, v, Color(0.65, 0.85, 1.0))
	_label("Jeder Buchstabe wird um eine feste Zahl im Alphabet verschoben (zyklisch). Andere Zeichen bleiben.", 15, v, HUD.C_MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# Aufgabe A: verschlüsseln
	_label("1) Verschlüssele mit Verschiebung %d:" % SHIFT_A, 17, v, Color(1.0, 0.9, 0.55))
	_label(KLARTEXT_A, 16, v, Color(0.72, 0.8, 0.9))
	feld_a = LineEdit.new()
	feld_a.add_theme_font_size_override("font_size", 17)
	feld_a.custom_minimum_size = Vector2(1000, 34)
	v.add_child(feld_a)
	status_a = _label("", 15, v, HUD.C_MUTED)

	# Aufgabe B: entschlüsseln
	_label("2) Entschlüssele (Verschiebung %d):" % SHIFT_B, 17, v, Color(1.0, 0.9, 0.55))
	_label(GEHEIM_B, 16, v, Color(0.72, 0.8, 0.9))
	feld_b = LineEdit.new()
	feld_b.add_theme_font_size_override("font_size", 17)
	feld_b.custom_minimum_size = Vector2(1000, 34)
	v.add_child(feld_b)
	status_b = _label("", 15, v, HUD.C_MUTED)

	feedback = _label("", 16, v, HUD.C_MUTED)
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(fill)
	var unten := HBoxContainer.new()
	unten.add_theme_constant_override("separation", 10)
	v.add_child(unten)
	pruefen_btn = _button("Prüfen", unten)
	pruefen_btn.custom_minimum_size = Vector2(150, 44)
	pruefen_btn.pressed.connect(_pruefen)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unten.add_child(sp)
	var z := _button("Schließen", unten)
	z.custom_minimum_size = Vector2(150, 44)
	z.pressed.connect(schliessen)


func _pruefen() -> void:
	var soll_a := verschieben(KLARTEXT_A, SHIFT_A)
	var soll_b := entschluesseln(GEHEIM_B, SHIFT_B)
	var a_ok := _gleich(feld_a.text, soll_a)
	var b_ok := _gleich(feld_b.text, soll_b)
	status_a.text = "richtig" if a_ok else "noch nicht richtig"
	status_a.add_theme_color_override("font_color", C_OK if a_ok else C_NEIN)
	status_b.text = "richtig" if b_ok else "noch nicht richtig"
	status_b.add_theme_color_override("font_color", C_OK if b_ok else C_NEIN)
	if a_ok and b_ok:
		feedback.text = "Beide Sätze stimmen. Station abgeschlossen."
		feedback.add_theme_color_override("font_color", C_OK)
		pruefen_btn.disabled = true
		feld_a.editable = false
		feld_b.editable = false
		if beim_fertig.is_valid():
			beim_fertig.call()
	else:
		feedback.text = "Tipp: Buchstabe für Buchstabe verschieben; Satzzeichen und Umlaute bleiben."
		feedback.add_theme_color_override("font_color", C_NEIN)


func schliessen() -> void:
	if beim_schliessen.is_valid():
		beim_schliessen.call()
	queue_free()


func _label(text: String, size: int, parent: Node, col := HUD.C_TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _button(text: String, parent: Node) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 16)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(b)
	return b
