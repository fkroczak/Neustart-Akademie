class_name Feedbackbogen
extends CanvasLayer
## Abschluss-Station „Feedbackbogen": kurze Rückmeldung zum Praktikum über Skalen (1–5) und ein Freitextfeld.
## Beim Absenden werden die Antworten in user://praktikum_feedback.cfg gespeichert und die Station erledigt.
## Oberfläche über der Praktikumsmappe; kein Richtig/Falsch, nur eine vollständige Rückmeldung zählt.

const C_OK := Color(0.5, 0.82, 0.45)

## Skalenfragen: Schlüssel, linker und rechter Pol.
const FRAGEN := [
	{"key": "kenntnisse", "links": "Gar keine", "rechts": "Kenne mich aus", "titel": "Deine IT-Kenntnisse"},
	{"key": "interesse", "links": "Gar keins", "rechts": "Großes Interesse", "titel": "Interesse an Informatik"},
	{"key": "spannend", "links": "Langweilig", "rechts": "Sehr spannend", "titel": "Ich fand das Praktikum"},
	{"key": "abwechslung", "links": "Eintönig", "rechts": "Viel Abwechslung", "titel": "Abwechslung"},
	{"key": "schwierigkeit", "links": "Zu leicht", "rechts": "Zu schwer", "titel": "Schwierigkeit"},
	{"key": "gelernt", "links": "Nichts gelernt", "rechts": "Viel gelernt", "titel": "Lerneffekt"},
	{"key": "empfehlung", "links": "Nie", "rechts": "Auf jeden Fall", "titel": "Würdest du ein Praktikum bei ITM empfehlen?"},
]

## Speicherort; Tests setzen einen eigenen Pfad.
static var pfad := "user://praktikum_feedback.cfg"

var root: Control
var feedback: Label
var absenden_btn: Button
var text_feld: TextEdit
## key -> {"btns": Array[Button], "wahl": int(0 = keine)}
var zeilen: Dictionary = {}
var beim_fertig: Callable = Callable()
var beim_schliessen: Callable = Callable()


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
	panel.offset_left = -560
	panel.offset_right = 560
	panel.offset_top = -380
	panel.offset_bottom = 380
	root.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	_label("FEEDBACKBOGEN", 30, v, Color(0.65, 0.85, 1.0))
	_label("Dein Praktikum endet – gib uns bitte eine kurze Rückmeldung. 1 = links, 5 = rechts.", 15, v, HUD.C_MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 10)
	v.add_child(g)
	for f in FRAGEN:
		var links := _label("%s\n(%s)" % [f["titel"], f["links"]], 15, g)
		links.custom_minimum_size.x = 300
		links.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var skala := HBoxContainer.new()
		skala.add_theme_constant_override("separation", 6)
		g.add_child(skala)
		var btns := []
		for n in range(1, 6):
			var b := _button(str(n), skala)
			b.custom_minimum_size = Vector2(44, 36)
			b.pressed.connect(_waehlen.bind(f["key"], n))
			btns.append(b)
		_label(f["rechts"], 15, g, HUD.C_MUTED).custom_minimum_size.x = 150
		zeilen[f["key"]] = {"btns": btns, "wahl": 0}

	_label("Was möchtest du uns noch mitteilen? (freiwillig)", 15, v, Color(1.0, 0.9, 0.55))
	text_feld = TextEdit.new()
	text_feld.add_theme_font_size_override("font_size", 15)
	text_feld.custom_minimum_size = Vector2(1040, 70)
	text_feld.placeholder_text = "Dein Kommentar …"
	v.add_child(text_feld)

	feedback = _label("", 16, v, HUD.C_MUTED)
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var unten := HBoxContainer.new()
	unten.add_theme_constant_override("separation", 10)
	v.add_child(unten)
	absenden_btn = _button("Absenden", unten)
	absenden_btn.custom_minimum_size = Vector2(160, 44)
	absenden_btn.pressed.connect(_absenden)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unten.add_child(sp)
	var z := _button("Schließen", unten)
	z.custom_minimum_size = Vector2(150, 44)
	z.pressed.connect(schliessen)


func _waehlen(key: String, n: int) -> void:
	var zeile: Dictionary = zeilen[key]
	zeile["wahl"] = n
	var btns: Array = zeile["btns"]
	for i in btns.size():
		btns[i].modulate = Color(0.6, 1.0, 0.6) if i == n - 1 else Color(1, 1, 1)
	if vollstaendig():
		feedback.text = ""


func vollstaendig() -> bool:
	for k in zeilen:
		if zeilen[k]["wahl"] == 0:
			return false
	return true


func _absenden() -> void:
	if not vollstaendig():
		feedback.text = "Bitte beantworte alle Skalen (die Freitextzeile ist freiwillig)."
		feedback.add_theme_color_override("font_color", Color(0.9, 0.45, 0.4))
		return
	var cfg := ConfigFile.new()
	for k in zeilen:
		cfg.set_value("skala", k, int(zeilen[k]["wahl"]))
	cfg.set_value("text", "kommentar", text_feld.text)
	cfg.save(pfad)
	feedback.text = "Danke für dein Feedback. Station abgeschlossen."
	feedback.add_theme_color_override("font_color", C_OK)
	absenden_btn.disabled = true
	if beim_fertig.is_valid():
		beim_fertig.call()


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
