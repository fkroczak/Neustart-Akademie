class_name HUD
extends CanvasLayer
## Bildschirmanzeige: Fadenkreuz, Hinweise, Uhr, Meldungen, Dialoge, Ticket, Ergebnis.

var root: Control
var minispiel: Control = null   ## Vollbild-Minispiel (z. B. WaermeleitpasteAnsicht), solange offen
var hinweis: TastenHinweis
var bildschirm: Bildschirmmodus
## Feste Tastenleiste unten rechts (Tipp, Ticket, Zeitraffer); abschaltbar in den Einstellungen
var tastenleiste: VBoxContainer
var _zeitraffer_label: Label
var crosshair: Label
var clock_label: Label
var objective_label: Label
var log_box: VBoxContainer
var inspect_panel: PanelContainer
var inspect_label: Label
var help_panel: PanelContainer
var dialog_panel: PanelContainer
var dialog_title: Label
var dialog_role: Label
var dialog_text: Label
var dialog_buttons: VBoxContainer
var dialog_portrait: PanelContainer
var dialog_initials: Label
var result_badge: PanelContainer
var result_badge_label: Label
var ticket_panel: PanelContainer
var ticket_box: VBoxContainer
var result_panel: PanelContainer
var result_text: RichTextLabel
var _on_restart: Callable
## Erster Knopf im Ergebnis: „Nochmal spielen“ bzw. im freien Spiel „Nächster Kunde“
var again: Button
## Skillbaum [K] (Skillbaum), wird beim ersten Öffnen gebaut
var skillbaum: Skillbaum

const HELP_TITEL := "Steuerung"
## Kompakte Tastenübersicht: [Tasten, Beschreibung]; links Bewegen/Werkstatt, rechts Hilfen
const HELP_LINKS := [
	[["W", "A", "S", "D"], "bewegen"],
	[["E", "Maus links"], "benutzen, aufnehmen, einstecken"],
	[["R", "Maus rechts"], "andrücken, drehen, schwenken"],
	[["Q"], "Stecker hier ablegen"],
	[["F"], "Nahansicht"],
	[["L"], "PC hinlegen / aufstellen"],
	[["C"], "hinhocken / aufstehen"],
]
const HELP_RECHTS := [
	[["T"], "Tipp zur aktuellen Lage"],
	[["K"], "Skillbaum, Stufe und Ruf"],
	[["N"], "Ticket"],
	[["Z"], "Zeitraffer an/aus"],
	[["H"], "diese Übersicht"],
	[["Esc"], "Maus freigeben · am PC 1 s halten: aufstehen"],
]


const C_BG := Color(0.06, 0.08, 0.11, 0.94)
const C_ACCENT := Color(0.3, 0.6, 0.95)
const C_TEXT := Color(0.92, 0.94, 0.97)
const C_MUTED := Color(0.62, 0.68, 0.76)


func _ready() -> void:
	layer = 10
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _theme()
	add_child(root)

	crosshair = _label("+", 26)
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crosshair.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	hinweis = TastenHinweis.new()
	# rechts unter dem Fadenkreuz
	hinweis.anchor_left = 0.5
	hinweis.anchor_right = 0.5
	hinweis.anchor_top = 0.5
	hinweis.anchor_bottom = 0.5
	hinweis.offset_left = 26
	hinweis.offset_right = 620
	hinweis.offset_top = 16
	hinweis.offset_bottom = 300
	root.add_child(hinweis)
	bildschirm = Bildschirmmodus.new()
	root.add_child(bildschirm)
	_tastenleiste()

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

	# Hilfe: kompakte Tastenübersicht mit Tastenkappen, zwei Spalten
	help_panel = _center_panel(980)
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 14)
	help_panel.add_child(hv)
	_label(HELP_TITEL, 22, hv).add_theme_color_override("font_color", Color(0.65, 0.85, 1.0))
	var hc := HBoxContainer.new()
	hc.add_theme_constant_override("separation", 40)
	hv.add_child(hc)
	for spalte in [HELP_LINKS, HELP_RECHTS]:
		var sv := VBoxContainer.new()
		sv.add_theme_constant_override("separation", 10)
		sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hc.add_child(sv)
		for z in spalte:
			var reihe := HBoxContainer.new()
			reihe.add_theme_constant_override("separation", 6)
			sv.add_child(reihe)
			for t in z[0]:
				reihe.add_child(Tastenkappe.erstellen(t))
			var bl := _label(z[1], 17, reihe)
			bl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bl.custom_minimum_size.x = 8
	var ziel := _label("Bronze: behoben · Silber: + Funktionstest dokumentiert · Gold: + Sonderleistung in der Richtzeit", 15, hv)
	ziel.add_theme_color_override("font_color", C_MUTED)
	_label("Klicke ins Fenster, um zu starten.", 17, hv).add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))

	# Dialog: unten mittig, Porträt links, Sprechblase, nummerierte Antworten
	dialog_panel = _panel()
	dialog_panel.anchor_left = 0.5
	dialog_panel.anchor_right = 0.5
	dialog_panel.anchor_top = 1
	dialog_panel.anchor_bottom = 1
	dialog_panel.offset_left = -480
	dialog_panel.offset_right = 480
	dialog_panel.offset_top = -40
	dialog_panel.offset_bottom = -40
	dialog_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	dialog_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var dh := HBoxContainer.new()
	dh.add_theme_constant_override("separation", 18)
	dialog_panel.add_child(dh)
	dialog_portrait = PanelContainer.new()
	dialog_portrait.custom_minimum_size = Vector2(96, 96)
	dialog_portrait.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	dh.add_child(dialog_portrait)
	dialog_initials = _label("", 34, dialog_portrait)
	dialog_initials.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialog_initials.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 8)
	dv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dh.add_child(dv)
	var head := HBoxContainer.new()
	dv.add_child(head)
	dialog_title = _label("", 22, head)
	dialog_title.add_theme_color_override("font_color", Color(0.65, 0.85, 1.0))
	dialog_role = _label("", 15, head)
	dialog_role.add_theme_color_override("font_color", C_MUTED)
	dialog_role.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dialog_role.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var bubble := PanelContainer.new()
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(0.93, 0.95, 0.98)
	bs.set_corner_radius_all(10)
	bs.corner_radius_top_left = 2
	bs.set_content_margin_all(14)
	bubble.add_theme_stylebox_override("panel", bs)
	dv.add_child(bubble)
	dialog_text = Label.new()
	dialog_text.add_theme_font_size_override("font_size", 19)
	dialog_text.add_theme_color_override("font_color", Color(0.1, 0.12, 0.16))
	dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble.add_child(dialog_text)
	dialog_buttons = VBoxContainer.new()
	dialog_buttons.add_theme_constant_override("separation", 4)
	dv.add_child(dialog_buttons)
	var hint := _label("Antwort wählen: Klick oder Zifferntaste · Esc schließt", 13, dv)
	hint.add_theme_color_override("font_color", C_MUTED)
	dialog_panel.visible = false

	ticket_panel = _center_panel(900)
	ticket_box = VBoxContainer.new()
	ticket_box.add_theme_constant_override("separation", 6)
	ticket_panel.add_child(ticket_box)
	ticket_panel.visible = false

	result_panel = _center_panel(980)
	var rv := VBoxContainer.new()
	result_panel.add_child(rv)
	var rh := HBoxContainer.new()
	rh.alignment = BoxContainer.ALIGNMENT_CENTER
	rv.add_child(rh)
	result_badge = PanelContainer.new()
	result_badge.custom_minimum_size = Vector2(200, 54)
	rh.add_child(result_badge)
	result_badge_label = _label("", 26, result_badge)
	result_badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_badge_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	result_text = RichTextLabel.new()
	result_text.bbcode_enabled = true
	result_text.custom_minimum_size = Vector2(940, 580)
	result_text.add_theme_font_size_override("normal_font_size", 17)
	result_text.add_theme_font_size_override("bold_font_size", 17)
	rv.add_child(result_text)
	var rb := HBoxContainer.new()
	rv.add_child(rb)
	again = _button("Nochmal spielen", rb)
	again.pressed.connect(func(): if _on_restart.is_valid(): _on_restart.call())
	var menu := _button("Zum Hauptmenü", rb)
	menu.pressed.connect(Hauptmenue.oeffnen.bind(self))
	var quit := _button("Beenden", rb)
	quit.pressed.connect(func(): get_tree().quit())
	result_panel.visible = false


# ---------------------------------------------------------------- Bausteine

static func _sb(bg: Color, border := Color(0, 0, 0, 0), radius := 6, margin := 10.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	if border.a > 0:
		sb.border_color = border
		sb.set_border_width_all(1)
	return sb


## Kästchen für Checkboxen (prozedural, 20 px): leer mit Rahmen bzw. blau gefüllt mit Haken.
static func _check_icon(on: bool) -> ImageTexture:
	var img := Image.create(20, 20, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.fill_rect(Rect2i(1, 1, 18, 18), Color(0.75, 0.82, 0.9))
	img.fill_rect(Rect2i(3, 3, 14, 14), C_ACCENT if on else Color(0.08, 0.1, 0.14))
	if on:
		for i in 4:
			img.fill_rect(Rect2i(5 + i, 9 + i, 2, 2), Color.WHITE)
		for i in 6:
			img.fill_rect(Rect2i(8 + i, 11 - i, 2, 2), Color.WHITE)
	return ImageTexture.create_from_image(img)


## Einheitliches Aussehen für Buttons und Checkboxen.
static func _theme() -> Theme:
	var t := Theme.new()
	var n := _sb(Color(0.13, 0.17, 0.23), Color(0.22, 0.3, 0.4))
	n.content_margin_left = 14
	var h := _sb(Color(0.17, 0.32, 0.52), C_ACCENT)
	h.content_margin_left = 14
	var pr := _sb(Color(0.25, 0.45, 0.7), C_ACCENT)
	pr.content_margin_left = 14
	for k in ["normal", "focus"]:
		t.set_stylebox(k, "Button", n)
	t.set_stylebox("hover", "Button", h)
	t.set_stylebox("pressed", "Button", pr)
	t.set_color("font_color", "Button", C_TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	var cb := _sb(Color(0.1, 0.13, 0.18), Color(0, 0, 0, 0), 4, 6)
	var cbh := _sb(Color(0.14, 0.2, 0.28), Color(0, 0, 0, 0), 4, 6)
	for k in ["normal", "pressed", "focus"]:
		t.set_stylebox(k, "CheckBox", cb)
	t.set_stylebox("hover", "CheckBox", cbh)
	t.set_stylebox("hover_pressed", "CheckBox", cbh)
	t.set_icon("unchecked", "CheckBox", _check_icon(false))
	t.set_icon("checked", "CheckBox", _check_icon(true))
	t.set_color("font_color", "CheckBox", C_TEXT)
	t.set_color("font_pressed_color", "CheckBox", Color(0.75, 0.95, 0.8))
	return t

func _label(text: String, size: int, parent: Node = null) -> Label:
	var l := Label.new()
	l.text = text.replace("\r", "")   # Windows-Checkout mit CRLF: sonst doppelte Zeilen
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
	var sb := _sb(C_BG, Color(0.3, 0.5, 0.75, 0.9), 10, 20)
	sb.border_width_top = 4
	sb.border_color = C_ACCENT
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 12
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
	return dialog_panel.visible or ticket_panel.visible or result_panel.visible or (bildschirm != null and bildschirm.aktiv) or minispiel != null \
		or (skillbaum != null and skillbaum.visible)


func _update_mouse() -> void:
	if bildschirm != null and bildschirm.aktiv and not (dialog_panel.visible or ticket_panel.visible or result_panel.visible \
			or (skillbaum != null and skillbaum.visible)):
		return   # Mauszeiger regelt der Bildschirmmodus (nur mit angeschlossener Maus sichtbar)
	if is_modal():
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif not help_panel.visible:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("skillbaum") and not e.is_echo():
		if skillbaum != null and skillbaum.visible:
			skillbaum_umschalten()
			get_viewport().set_input_as_handled()
			return
		if not is_modal():
			skillbaum_umschalten()
			get_viewport().set_input_as_handled()
			return
	if e.is_action_pressed("ui_cancel") and skillbaum != null and skillbaum.visible:
		skillbaum_umschalten()
		get_viewport().set_input_as_handled()
		return
	if dialog_panel.visible and e is InputEventKey and e.pressed and not e.echo:
		var k: int = e.physical_keycode - KEY_1
		var bs := dialog_buttons.get_children()
		if k >= 0 and k < bs.size():
			bs[k].pressed.emit()
			get_viewport().set_input_as_handled()
			return
	if e.is_action_pressed("ui_cancel"):
		if dialog_panel.visible:
			close_dialog()
		elif ticket_panel.visible:
			ticket_panel.visible = false
			_update_mouse()
		elif not result_panel.visible:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Skillbaum [K] öffnen bzw. schließen.
func skillbaum_umschalten() -> void:
	if skillbaum == null:
		skillbaum = Skillbaum.new()
		skillbaum.visible = false
		root.add_child(skillbaum)
		skillbaum.geschlossen.connect(_update_mouse)
	if skillbaum.visible:
		skillbaum.schliessen()
	else:
		skillbaum.oeffnen()
	_update_mouse()


func set_crosshair_active(on: bool) -> void:
	crosshair.text = "( + )" if on else "+"
	crosshair.add_theme_color_override("font_color", Color(0.35, 0.7, 1.0) if on else Color.WHITE)


## Kurzes Aufblitzen als Rückmeldung, dass eine Aktion ausgelöst wurde.
func flash_crosshair() -> void:
	crosshair.modulate = Color(1.6, 1.6, 0.6)
	var tw := crosshair.create_tween()
	tw.tween_property(crosshair, "modulate", Color.WHITE, 0.25)


func _tastenleiste() -> void:
	tastenleiste = VBoxContainer.new()
	tastenleiste.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tastenleiste.anchor_left = 1
	tastenleiste.anchor_right = 1
	tastenleiste.anchor_top = 1
	tastenleiste.anchor_bottom = 1
	tastenleiste.offset_left = -230
	tastenleiste.offset_right = -20
	tastenleiste.offset_top = -130
	tastenleiste.offset_bottom = -18
	tastenleiste.alignment = BoxContainer.ALIGNMENT_END
	tastenleiste.add_theme_constant_override("separation", 6)
	root.add_child(tastenleiste)
	for e in [["T", "Tipp"], ["N", "Ticket"], ["Z", "Zeitraffer"]]:
		var reihe := HBoxContainer.new()
		reihe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		reihe.add_theme_constant_override("separation", 8)
		tastenleiste.add_child(reihe)
		var k := Tastenkappe.erstellen(e[0])
		reihe.add_child(k)
		var l := _label(e[1], 16, reihe)
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if e[0] == "Z":
			_zeitraffer_label = l


func _tastenleiste_aktualisieren() -> void:
	if tastenleiste == null:
		return
	tastenleiste.visible = Einstellungen.tastenleiste and not (bildschirm != null and bildschirm.aktiv) and not result_panel.visible
	_zeitraffer_label.text = "Zeitraffer beenden" if Game.speed > 1.0 else "Zeitraffer"


func set_prompt(t: String) -> void:
	_tastenleiste_aktualisieren()
	hinweis.anzeigen(t)


## Fortschrittsring der Halten-Aktion (0–1, < 0 = aus).
func set_hold(p: float) -> void:
	hinweis.set_halten(p)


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


## options: [[Text, Callable], ...]. portrait: Kürzel im Porträt (leer = Systemdialog), role: Zusatzzeile rechts.
func show_dialog(title: String, text: String, options: Array, portrait := "", role := "") -> void:
	dialog_title.text = title
	dialog_role.text = role
	dialog_text.text = text
	var ps := _sb(Color(0.25, 0.4, 0.62) if portrait != "" else Color(0.15, 0.2, 0.28), Color(0.6, 0.8, 1.0, 0.8), 48, 0)
	dialog_portrait.add_theme_stylebox_override("panel", ps)
	dialog_initials.text = portrait if portrait != "" else "i"
	for c in dialog_buttons.get_children():
		dialog_buttons.remove_child(c)
		c.queue_free()
	for i in options.size():
		var o: Array = options[i]
		var b := _button("%d   %s" % [i + 1, o[0]], dialog_buttons)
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
	var hdr := PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", _sb(Color(0.16, 0.3, 0.5), Color(0, 0, 0, 0), 6, 10))
	ticket_box.add_child(hdr)
	var hv := VBoxContainer.new()
	hdr.add_child(hv)
	var parts := title.split(" · ")
	var t := _label("SERVICETICKET  " + parts[0], 22, hv)
	t.add_theme_color_override("font_color", Color.WHITE)
	if parts.size() > 1:
		var sub := _label("Kunde: %s     Gerät: %s     Status: in Bearbeitung     Techniker: Level 1" % [parts[1], parts[2] if parts.size() > 2 else "-"], 15, hv)
		sub.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
	var sec := _label("TÄTIGKEITEN UND BEFUND – nur ankreuzen, was wirklich festgestellt bzw. getan wurde", 14, ticket_box)
	sec.add_theme_color_override("font_color", C_MUTED)
	var warn := _label("Falsche Angaben kosten die Silber- und Gold-Medaille.", 14, ticket_box)
	warn.add_theme_color_override("font_color", Color(1.0, 0.75, 0.45))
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


func show_result(bbcode: String, on_restart: Callable, medal := "", restart_text := "Nochmal spielen") -> void:
	_on_restart = on_restart
	again.text = restart_text
	var cols := {"gold": Color(0.95, 0.75, 0.2), "silber": Color(0.78, 0.8, 0.84), "bronze": Color(0.75, 0.48, 0.25), "keine": Color(0.75, 0.25, 0.25)}
	result_badge.visible = medal != ""
	if medal != "":
		result_badge.add_theme_stylebox_override("panel", _sb(cols.get(medal, Color.GRAY), Color(1, 1, 1, 0.7), 27, 8))
		result_badge_label.text = medal.to_upper() if medal != "keine" else "OHNE MEDAILLE"
		result_badge_label.add_theme_color_override("font_color", Color(0.08, 0.08, 0.1))
		result_badge_label.add_theme_constant_override("outline_size", 0)
	dialog_panel.visible = false
	ticket_panel.visible = false
	result_text.text = bbcode
	result_panel.visible = true
	_update_mouse()
