class_name Buchstabiertafel
extends CanvasLayer
## Interaktive Praktikumsstation „Buchstabieralphabet": zeigt die deutsche Buchstabiertafel, buchstabiert den
## eingegebenen Namen und stellt ein kurzes Quiz (fünf Buchstaben), das die Station abschließt.
## Oberfläche über der Praktikumsmappe. Tafel und Logik als static, damit sie headless prüfbar sind.

const C_OK := Color(0.5, 0.82, 0.45)
const C_NEIN := Color(0.9, 0.45, 0.4)

## Deutsche Buchstabiertafel (Telefon): Buchstabe -> Wort.
const TAFEL := {
	"A": "Anton", "Ä": "Ärger", "B": "Berta", "C": "Cäsar", "D": "Dora", "E": "Emil",
	"F": "Friedrich", "G": "Gustav", "H": "Heinrich", "I": "Ida", "J": "Julius", "K": "Kaufmann",
	"L": "Ludwig", "M": "Martha", "N": "Nordpol", "O": "Otto", "Ö": "Ökonom", "P": "Paula",
	"Q": "Quelle", "R": "Richard", "S": "Samuel", "T": "Theodor", "U": "Ulrich", "Ü": "Übermut",
	"V": "Viktor", "W": "Wilhelm", "X": "Xanthippe", "Y": "Ypsilon", "Z": "Zacharias", "ß": "Eszett",
}
## Buchstaben fürs Quiz (ohne Umlaute/ß, damit sie leicht einzutippen sind).
const QUIZ_BUCHSTABEN := ["A", "B", "C", "D", "E", "F", "G", "H", "I", "K", "L", "M", "N", "O", "P", "R", "S", "T", "U", "W"]

var root: Control
var name_feld: LineEdit
var name_ausgabe: Label
var quiz_label: Label
var quiz_feld: LineEdit
var quiz_status: Label
var pruefen_btn: Button
## Noch offene Quiz-Buchstaben
var quiz_rest: Array = []
var beim_fertig: Callable = Callable()
var beim_schliessen: Callable = Callable()


## Buchstabiert ein Wort: Array aus [Zeichen, Wort]. Unbekannte Zeichen stehen für sich.
static func buchstabieren(wort: String) -> Array:
	var out := []
	for c in wort.strip_edges():
		if c == " ":
			continue
		var gross := c.to_upper()
		out.append([gross, TAFEL.get(gross, gross)])
	return out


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
	panel.offset_left = -520
	panel.offset_right = 520
	panel.offset_top = -360
	panel.offset_bottom = 360
	root.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	_label("BUCHSTABIERALPHABET", 30, v, Color(0.65, 0.85, 1.0))
	_label("Am Telefon buchstabiert man mit festen Wörtern (deutsche Buchstabiertafel), damit nichts verwechselt wird.", 15, v, HUD.C_MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# Tafel-Übersicht
	var tafel_box := _label(_tafel_text(), 14, v, Color(0.72, 0.8, 0.9))
	tafel_box.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# Namen buchstabieren
	var nh := HBoxContainer.new()
	nh.add_theme_constant_override("separation", 10)
	v.add_child(nh)
	_label("Dein Name:", 17, nh).custom_minimum_size.x = 120
	name_feld = LineEdit.new()
	name_feld.add_theme_font_size_override("font_size", 17)
	name_feld.custom_minimum_size = Vector2(300, 34)
	name_feld.placeholder_text = "z. B. Filip"
	nh.add_child(name_feld)
	var nb := _button("Buchstabieren", nh)
	nb.custom_minimum_size = Vector2(160, 36)
	nb.pressed.connect(_name_buchstabieren)
	name_ausgabe = _label("", 16, v, C_OK)
	name_ausgabe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# Quiz
	_label("Kurzes Quiz: Schreibe das Buchstabierwort zum angezeigten Buchstaben.", 15, v, Color(1.0, 0.9, 0.55)).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var qh := HBoxContainer.new()
	qh.add_theme_constant_override("separation", 10)
	v.add_child(qh)
	quiz_label = _label("", 22, qh, Color(0.65, 0.85, 1.0))
	quiz_label.custom_minimum_size.x = 260
	quiz_feld = LineEdit.new()
	quiz_feld.add_theme_font_size_override("font_size", 17)
	quiz_feld.custom_minimum_size = Vector2(240, 34)
	qh.add_child(quiz_feld)
	pruefen_btn = _button("Prüfen", qh)
	pruefen_btn.custom_minimum_size = Vector2(130, 36)
	pruefen_btn.pressed.connect(_quiz_pruefen)
	quiz_status = _label("", 16, v, HUD.C_MUTED)

	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(fill)
	var unten := HBoxContainer.new()
	v.add_child(unten)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unten.add_child(sp)
	var z := _button("Schließen", unten)
	z.custom_minimum_size = Vector2(150, 44)
	z.pressed.connect(schliessen)

	_quiz_start()


func _tafel_text() -> String:
	var teile := []
	for b in TAFEL:
		teile.append("%s = %s" % [b, TAFEL[b]])
	return "  ·  ".join(teile)


func _name_buchstabieren() -> void:
	var paare := buchstabieren(name_feld.text)
	if paare.is_empty():
		name_ausgabe.text = ""
		return
	var worte := paare.map(func(p): return p[1])
	name_ausgabe.text = " – ".join(worte)


func _quiz_start() -> void:
	var pool := QUIZ_BUCHSTABEN.duplicate()
	pool.shuffle()
	quiz_rest = pool.slice(0, 5)
	_quiz_zeige()


func _quiz_zeige() -> void:
	quiz_feld.text = ""
	if quiz_rest.is_empty():
		quiz_label.text = "Quiz geschafft."
		pruefen_btn.disabled = true
		return
	quiz_label.text = "Buchstabe:  %s" % quiz_rest[0]


## Aktueller Quiz-Buchstabe (für Tests), "" wenn fertig.
func aktueller_buchstabe() -> String:
	return "" if quiz_rest.is_empty() else str(quiz_rest[0])


func _quiz_pruefen() -> void:
	if quiz_rest.is_empty():
		return
	var b: String = quiz_rest[0]
	var richtig := quiz_feld.text.strip_edges().to_lower() == str(TAFEL[b]).to_lower()
	if richtig:
		quiz_status.text = "Richtig: %s = %s" % [b, TAFEL[b]]
		quiz_status.add_theme_color_override("font_color", C_OK)
		quiz_rest.pop_front()
		if quiz_rest.is_empty():
			quiz_label.text = "Quiz geschafft."
			pruefen_btn.disabled = true
			quiz_status.text = "Alle Buchstaben richtig. Station abgeschlossen."
			if beim_fertig.is_valid():
				beim_fertig.call()
		else:
			_quiz_zeige()
	else:
		quiz_status.text = "Noch nicht richtig – schau in die Tafel oben."
		quiz_status.add_theme_color_override("font_color", C_NEIN)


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
