class_name HUD
extends CanvasLayer
## Bildschirmanzeige: Fadenkreuz, Hinweise, Uhr, Meldungen, Dialoge, Ticket, Ergebnis.

var root: Control
var prompt_label: Label
var crosshair: Label
var clock_label: Label
var objective_label: Label
var log_box: VBoxContainer
var inspect_panel: PanelContainer
var inspect_label: Label
var help_panel: PanelContainer
var dialog_panel: PanelContainer
var dialog_title: Label
var dialog_text: Label
var dialog_buttons: VBoxContainer
var ticket_panel: PanelContainer
var ticket_box: VBoxContainer
var result_panel: PanelContainer
var result_text: RichTextLabel
var _on_restart: Callable

const HELP := """NEUSTART-AKADEMIE – Fall 1: „Der PC geht nicht an“

Du bist Level-1-Support im Systemhaus. Ein Kunde wartet am Tresen.

STEUERUNG
WASD – bewegen          Maus – umsehen
E / Linksklick – benutzen, aufnehmen, einstecken
R / Rechtsklick – Stecker andrücken, Gerät drehen
Q – gehaltenen Stecker ablegen
F – Nahansicht (Inspektion) an/aus
T – Zeitraffer an/aus (Warten auf Start/Updates; Arbeitszeit läuft mit)
N – Ticket öffnen       H – Hilfe       Esc – Maus freigeben

Blau umrandet = anvisiert. Grün = passende freie Buchse für den Stecker in deiner Hand.

BEWERTUNG
Bronze: Fehler behoben
Silber: + Funktionstest mit Bild und sauberem Herunterfahren, dokumentiert
Gold:   + Sonderleistung und innerhalb der Richtzeit

Klicke ins Fenster, um zu starten."""


func _ready() -> void:
	layer = 10
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	crosshair = _label("+", 26)
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crosshair.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	prompt_label = _label("", 20)
	prompt_label.anchor_left = 0
	prompt_label.anchor_right = 1
	prompt_label.anchor_top = 0.5
	prompt_label.anchor_bottom = 0.5
	prompt_label.offset_top = 36
	prompt_label.offset_bottom = 110
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	clock_label = _label("", 18)
	clock_label.position = Vector2(20, 14)

	objective_label = _label("", 19)
	objective_label.anchor_left = 0
	objective_label.anchor_right = 1
	objective_label.offset_top = 46
	objective_label.offset_bottom = 80
	objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	objective_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))

	log_box = VBoxContainer.new()
	log_box.anchor_top = 1
	log_box.anchor_bottom = 1
	log_box.offset_left = 20
	log_box.offset_right = 720
	log_box.offset_top = -220
	log_box.offset_bottom = -20
	log_box.alignment = BoxContainer.ALIGNMENT_END
	log_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(log_box)

	inspect_panel = _panel()
	inspect_panel.anchor_left = 1
	inspect_panel.anchor_right = 1
	inspect_panel.anchor_top = 0.18
	inspect_panel.anchor_bottom = 0.18
	inspect_panel.offset_left = -500
	inspect_panel.offset_right = -20
	inspect_label = _label("", 17, inspect_panel)
	inspect_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspect_panel.visible = false

	help_panel = _center_panel(720)
	var hl := _label(HELP, 18, help_panel)
	hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	dialog_panel = _center_panel(760)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 10)
	dialog_panel.add_child(dv)
	dialog_title = _label("", 22, dv)
	dialog_title.add_theme_color_override("font_color", Color(0.6, 0.85, 1.0))
	dialog_text = _label("", 19, dv)
	dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_buttons = VBoxContainer.new()
	dv.add_child(dialog_buttons)
	dialog_panel.visible = false

	ticket_panel = _center_panel(900)
	ticket_box = VBoxContainer.new()
	ticket_box.add_theme_constant_override("separation", 6)
	ticket_panel.add_child(ticket_box)
	ticket_panel.visible = false

	result_panel = _center_panel(980)
	var rv := VBoxContainer.new()
	result_panel.add_child(rv)
	result_text = RichTextLabel.new()
	result_text.bbcode_enabled = true
	result_text.custom_minimum_size = Vector2(940, 620)
	result_text.add_theme_font_size_override("normal_font_size", 17)
	result_text.add_theme_font_size_override("bold_font_size", 17)
	rv.add_child(result_text)
	var rb := HBoxContainer.new()
	rv.add_child(rb)
	var again := _button("Nochmal spielen", rb)
	again.pressed.connect(func(): if _on_restart.is_valid(): _on_restart.call())
	var quit := _button("Beenden", rb)
	quit.pressed.connect(func(): get_tree().quit())
	result_panel.visible = false


# ---------------------------------------------------------------- Bausteine

func _label(text: String, size: int, parent: Node = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(parent if parent else root).add_child(l)
	return l


func _button(text: String, parent: Node) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 18)
	parent.add_child(b)
	return b


func _panel() -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.07, 0.1, 0.9)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(18)
	sb.border_color = Color(0.3, 0.5, 0.7, 0.8)
	sb.set_border_width_all(1)
	p.add_theme_stylebox_override("panel", sb)
	root.add_child(p)
	return p


func _center_panel(w: float) -> PanelContainer:
	var p := _panel()
	p.anchor_left = 0.5
	p.anchor_right = 0.5
	p.anchor_top = 0.5
	p.anchor_bottom = 0.5
	p.offset_left = -w / 2
	p.offset_right = w / 2
	p.offset_top = 0
	p.offset_bottom = 0
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	return p


# ---------------------------------------------------------------- API

func is_modal() -> bool:
	return dialog_panel.visible or ticket_panel.visible or result_panel.visible


func _update_mouse() -> void:
	if is_modal():
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif not help_panel.visible:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel"):
		if dialog_panel.visible:
			close_dialog()
		elif ticket_panel.visible:
			ticket_panel.visible = false
			_update_mouse()
		elif not result_panel.visible:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func set_crosshair_active(on: bool) -> void:
	crosshair.text = "( + )" if on else "+"
	crosshair.add_theme_color_override("font_color", Color(0.35, 0.7, 1.0) if on else Color.WHITE)


## Kurzes Aufblitzen als Rückmeldung, dass eine Aktion ausgelöst wurde.
func flash_crosshair() -> void:
	crosshair.modulate = Color(1.6, 1.6, 0.6)
	var tw := crosshair.create_tween()
	tw.tween_property(crosshair, "modulate", Color.WHITE, 0.25)


func set_prompt(t: String) -> void:
	prompt_label.text = t


func set_clock(t: String, over: bool) -> void:
	clock_label.text = t
	clock_label.add_theme_color_override("font_color", Color(1, 0.45, 0.4) if over else Color.WHITE)


func set_objective(t: String) -> void:
	objective_label.text = t


func show_inspect(t: String) -> void:
	inspect_panel.visible = t != ""
	if t != "":
		inspect_label.text = "NAHANSICHT\n" + t


func show_help(v: bool) -> void:
	help_panel.visible = v


var _last_msg := ""


func msg(t: String) -> void:
	if t == _last_msg and log_box.get_child_count() > 0:
		return
	_last_msg = t
	var l := _label(t, 16, log_box)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 700
	while log_box.get_child_count() > 4:
		var c = log_box.get_child(0)
		log_box.remove_child(c)
		c.queue_free()
	var tw := l.create_tween()
	tw.tween_interval(8.0)
	tw.tween_property(l, "modulate:a", 0.0, 1.5)
	tw.tween_callback(l.queue_free)
	tw.tween_callback(func(): if log_box.get_child_count() <= 1: _last_msg = "")


func show_dialog(title: String, text: String, options: Array) -> void:
	dialog_title.text = title
	dialog_text.text = text
	for c in dialog_buttons.get_children():
		dialog_buttons.remove_child(c)
		c.queue_free()
	for o in options:
		var b := _button(o[0], dialog_buttons)
		b.pressed.connect(o[1])
	dialog_panel.visible = true
	_update_mouse()


func close_dialog() -> void:
	dialog_panel.visible = false
	_update_mouse()


func show_ticket(title: String, lines: Array, doc: Dictionary, on_save: Callable) -> void:
	for c in ticket_box.get_children():
		ticket_box.remove_child(c)
		c.queue_free()
	var t := _label(title, 22, ticket_box)
	t.add_theme_color_override("font_color", Color(0.6, 0.85, 1.0))
	_label("Dokumentiere nur, was du wirklich festgestellt und getan hast. Falsche Angaben kosten die Silber-/Gold-Medaille.", 16, ticket_box).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for l in lines:
		var cb := CheckBox.new()
		cb.text = l["text"]
		cb.button_pressed = doc.get(l["id"], false)
		cb.set_meta("id", l["id"])
		cb.add_theme_font_size_override("font_size", 17)
		ticket_box.add_child(cb)
	var save := _button("Speichern und schließen", ticket_box)
	save.pressed.connect(func(): _save_ticket(on_save))
	ticket_panel.visible = true
	_update_mouse()


func _save_ticket(on_save: Callable) -> void:
	var d := {}
	for c in ticket_box.get_children():
		if c is CheckBox:
			d[c.get_meta("id")] = c.button_pressed
	ticket_panel.visible = false
	on_save.call(d)
	_update_mouse()


func show_result(bbcode: String, on_restart: Callable) -> void:
	_on_restart = on_restart
	dialog_panel.visible = false
	ticket_panel.visible = false
	result_text.text = bbcode
	result_panel.visible = true
	_update_mouse()
