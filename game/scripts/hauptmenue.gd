class_name Hauptmenue
extends CanvasLayer
## Hauptmenü mit Auftragsbuch: listet alle Aufträge aus Auftraege.KATALOG mit Status
## (beste Medaille, freigeschaltet, gesperrt, in Vorbereitung) und startet den gewählten Auftrag.
## Reine 2D-Oberfläche; main.gd zeigt dahinter die Werkstatt als Kulisse.

const C_GOLD := Color(0.95, 0.75, 0.2)
const C_MEDAL := {"gold": Color(0.95, 0.75, 0.2), "silber": Color(0.78, 0.8, 0.84), "bronze": Color(0.75, 0.48, 0.25)}

var root: Control
var liste: VBoxContainer
## id -> Button "Starten" (für Tests)
var start_buttons: Dictionary = {}
var _reset_btn: Button
var _reset_armed := false


## Zurück ins Hauptmenü (vom Ergebnisfenster).
static func oeffnen(n: Node) -> void:
	Game.auftrag = ""
	n.get_tree().reload_current_scene.call_deferred()


## Auftrag starten: Szene neu laden, main.gd baut dann den Fall auf.
static func starten(n: Node, id: String) -> void:
	Game.auftrag = id
	n.get_tree().reload_current_scene.call_deferred()


func _ready() -> void:
	layer = 20
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = HUD._theme()
	add_child(root)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.05, 0.08, 0.55)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)

	var panel := PanelContainer.new()
	var sb := HUD._sb(HUD.C_BG, Color(0.3, 0.5, 0.75, 0.9), 10, 24)
	sb.border_width_top = 4
	sb.border_color = HUD.C_ACCENT
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 12
	panel.add_theme_stylebox_override("panel", sb)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -520
	panel.offset_right = 520
	panel.offset_top = -410
	panel.offset_bottom = 410
	root.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)

	_label("NEUSTART-AKADEMIE", 40, v, Color(0.65, 0.85, 1.0))
	_label("Level-1-Support im IT-Systemhaus  ·  Auftragsbuch", 19, v, HUD.C_MUTED)
	_label("Ein Auftrag wird freigeschaltet, sobald der vorherige bestanden ist (mindestens Bronze).", 16, v, HUD.C_MUTED)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	liste = VBoxContainer.new()
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	liste.add_theme_constant_override("separation", 6)
	scroll.add_child(liste)
	_fill()

	var unten := HBoxContainer.new()
	unten.add_theme_constant_override("separation", 10)
	v.add_child(unten)
	_reset_btn = _button("Fortschritt zurücksetzen", unten)
	_reset_btn.pressed.connect(_reset)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unten.add_child(sp)
	_button("Beenden", unten).pressed.connect(func(): get_tree().quit())


func _fill() -> void:
	for c in liste.get_children():
		c.queue_free()
	start_buttons.clear()
	var kap := 0
	for a in Auftraege.KATALOG:
		if a["kapitel"] != kap:
			kap = a["kapitel"]
			var k := _label(Auftraege.KAPITEL.get(kap, "Kapitel %d" % kap), 21, liste, Color(1.0, 0.9, 0.55))
			k.custom_minimum_size.y = 34
			k.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		liste.add_child(_row(a))


func _row(a: Dictionary) -> PanelContainer:
	var id: String = a["id"]
	var frei := Auftraege.freigeschaltet(id)
	var medal := Auftraege.medaille(id)
	var spielbar: bool = a["spielbar"]
	var p := PanelContainer.new()
	var bg := Color(0.11, 0.15, 0.21) if frei else Color(0.08, 0.1, 0.13)
	p.add_theme_stylebox_override("panel", HUD._sb(bg, Color(0.22, 0.3, 0.4) if frei else Color(0, 0, 0, 0), 6, 10))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	p.add_child(h)
	var nr := _label(id, 22, h, HUD.C_ACCENT if frei else Color(0.4, 0.45, 0.52))
	nr.custom_minimum_size.x = 52
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.add_theme_constant_override("separation", 0)
	h.add_child(tv)
	_label("Auftrag %s: %s" % [id, a["titel"]], 19, tv, HUD.C_TEXT if frei else Color(0.5, 0.55, 0.62))
	var status := ""
	if not frei:
		status = "Gesperrt – erst Auftrag %s bestehen" % Auftraege.KATALOG[Auftraege.index_von(id) - 1]["id"]
	elif not spielbar:
		status = "Freigeschaltet – in Vorbereitung"
	elif medal == "keine":
		status = "Nicht bestanden – nochmal versuchen"
	elif medal == "":
		status = "Neu"
	else:
		status = "Bestanden"
	_label("Richtzeit %d min  ·  %s" % [a["richtzeit"], status], 15, tv, HUD.C_MUTED)
	# Medaillenplakette
	var badge := PanelContainer.new()
	badge.custom_minimum_size = Vector2(96, 34)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(badge)
	if C_MEDAL.has(medal):
		badge.add_theme_stylebox_override("panel", HUD._sb(C_MEDAL[medal], Color(1, 1, 1, 0.6), 17, 4))
		var bl := _label(medal.to_upper(), 15, badge, Color(0.08, 0.08, 0.1))
		bl.add_theme_constant_override("outline_size", 0)
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		badge.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var b := _button("Nochmal" if medal != "" else "Starten", h)
	b.custom_minimum_size = Vector2(120, 40)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.disabled = not (frei and spielbar)
	if not frei:
		b.text = "Gesperrt"
	elif not spielbar:
		b.text = "Bald"
	b.pressed.connect(starten.bind(self, id))
	start_buttons[id] = b
	return p


func _reset() -> void:
	if not _reset_armed:
		_reset_armed = true
		_reset_btn.text = "Wirklich zurücksetzen? Nochmal klicken"
		return
	_reset_armed = false
	_reset_btn.text = "Fortschritt zurücksetzen"
	Auftraege.zuruecksetzen()
	_fill()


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
	b.add_theme_font_size_override("font_size", 17)
	parent.add_child(b)
	return b
