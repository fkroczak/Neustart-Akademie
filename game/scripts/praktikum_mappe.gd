class_name PraktikumMappe
extends CanvasLayer
## Praktikumsmappe als Oberfläche über dem Hauptmenü: listet die Stationen (siehe Praktikum.STATIONEN)
## gruppiert, zeigt für jede Station Ort (Im Spiel / Am echten PC) und Status, und bietet je Station
## „Reinschauen" (Auffrischungstext), „Üben" (vorhandener Auftrag, falls freigeschaltet) und „Erledigt/Offen".
## Fortschritt läuft über Praktikum (user://praktikum.cfg). Am Ende die Praktikumsbescheinigung.
## Reine 2D-Oberfläche; schließt sich mit „Zurück" und gibt das Hauptmenü wieder frei.

const C_SPIEL := Color(0.45, 0.72, 0.95)
const C_PC := Color(0.95, 0.72, 0.35)
const C_OK := Color(0.5, 0.82, 0.45)

var root: Control
var liste: VBoxContainer
var fortschritt_label: Label
var detail_titel: Label
var detail_text: Label
var bescheinigung_btn: Button
## nr -> {"erledigt": Button, "lern": Button, "ueben": Button|null, "status": Label}
var zeilen: Dictionary = {}
## Rückruf beim Schließen (vom Hauptmenü gesetzt), damit das Menü wieder sichtbar wird.
var beim_schliessen: Callable = Callable()


func _ready() -> void:
	layer = 21
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = HUD._theme()
	add_child(root)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.05, 0.08, 0.75)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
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
	panel.offset_left = -640
	panel.offset_right = 640
	panel.offset_top = -420
	panel.offset_bottom = 420
	root.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	_label("PRAKTIKUMSMAPPE", 34, v, Color(0.65, 0.85, 1.0))
	_label("Fachinformatiker Systemintegration – begleitende Aufgaben zum Praktikum", 16, v, HUD.C_MUTED)
	fortschritt_label = _label("", 17, v, Color(1.0, 0.9, 0.55))

	var mitte := HBoxContainer.new()
	mitte.add_theme_constant_override("separation", 16)
	mitte.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(mitte)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.x = 700
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mitte.add_child(scroll)
	liste = VBoxContainer.new()
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	liste.add_theme_constant_override("separation", 6)
	scroll.add_child(liste)

	# Detailspalte (Reinschauen / Bescheinigung)
	var dpanel := PanelContainer.new()
	dpanel.add_theme_stylebox_override("panel", HUD._sb(Color(0.09, 0.12, 0.17), Color(0.22, 0.3, 0.4), 8, 16))
	dpanel.custom_minimum_size.x = 400
	dpanel.size_flags_horizontal = Control.SIZE_SHRINK_END
	mitte.add_child(dpanel)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 10)
	dpanel.add_child(dv)
	detail_titel = _label("Reinschauen", 20, dv, Color(0.65, 0.85, 1.0))
	detail_text = _label("Wähle links „Reinschauen“, um das Gelernte zu einer Station aufzufrischen.", 16, dv, HUD.C_TEXT)
	detail_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	var unten := HBoxContainer.new()
	unten.add_theme_constant_override("separation", 10)
	v.add_child(unten)
	bescheinigung_btn = _button("Praktikumsbescheinigung", unten)
	bescheinigung_btn.custom_minimum_size = Vector2(260, 44)
	bescheinigung_btn.pressed.connect(_bescheinigung_zeigen)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unten.add_child(sp)
	var z := _button("Zurück", unten)
	z.custom_minimum_size = Vector2(160, 44)
	z.pressed.connect(schliessen)

	_fill()


func _fill() -> void:
	for c in liste.get_children():
		c.queue_free()
	zeilen.clear()
	for g in Praktikum.GRUPPEN:
		var hat := false
		for s in Praktikum.STATIONEN:
			if s["gruppe"] == g:
				hat = true
				break
		if not hat:
			continue
		var kl := _label(g, 19, liste, Color(1.0, 0.9, 0.55))
		kl.custom_minimum_size.y = 30
		kl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		for s in Praktikum.STATIONEN:
			if s["gruppe"] == g:
				liste.add_child(_row(s))
	_fortschritt()


func _row(s: Dictionary) -> PanelContainer:
	var nr: int = s["nr"]
	var fertig := Praktikum.erledigt(nr)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", HUD._sb(Color(0.11, 0.15, 0.21), Color(0.22, 0.3, 0.4), 6, 10))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	p.add_child(h)

	var titel := VBoxContainer.new()
	titel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titel.add_theme_constant_override("separation", 0)
	titel.custom_minimum_size.x = 260
	h.add_child(titel)
	_label(s["titel"], 18, titel, C_OK if fertig else HUD.C_TEXT).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(s["kurz"], 14, titel, HUD.C_MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# Ort-Plakette
	var ist_spiel: bool = s["ort"] == "spiel"
	var badge := PanelContainer.new()
	badge.custom_minimum_size = Vector2(120, 30)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var bcol := C_SPIEL if ist_spiel else C_PC
	badge.add_theme_stylebox_override("panel", HUD._sb(Color(bcol.r, bcol.g, bcol.b, 0.2), bcol, 6, 2))
	var bl := _label("Im Spiel" if ist_spiel else "Am echten PC", 13, badge, bcol)
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_child(badge)

	var status := _label("Erledigt" if fertig else ("freiwillig" if not s["pflicht"] else "offen"),
		14, h, C_OK if fertig else HUD.C_MUTED)
	status.custom_minimum_size.x = 80
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	var lern_btn := _button("Reinschauen", h)
	lern_btn.custom_minimum_size = Vector2(120, 36)
	lern_btn.pressed.connect(reinschauen.bind(nr))

	# Stationen mit eigener Übungs-App (z. B. Subnetz-Rechner) direkt öffnen
	var app: String = s.get("app", "")
	if app != "":
		var app_btn := _button("Öffnen", h)
		app_btn.custom_minimum_size = Vector2(90, 36)
		app_btn.tooltip_text = "Aufgabe im Spiel lösen"
		app_btn.pressed.connect(app_oeffnen.bind(nr, app))

	var ueben_btn: Button = null
	var uid: String = s["uebung"]
	if uid != "":
		ueben_btn = _button("Üben", h)
		ueben_btn.custom_minimum_size = Vector2(80, 36)
		ueben_btn.tooltip_text = "Vorab am Auftrag %s üben" % uid
		var spielbar := Auftraege.freigeschaltet(uid) and _auftrag_spielbar(uid)
		ueben_btn.disabled = not spielbar
		if not spielbar:
			ueben_btn.tooltip_text = "Auftrag %s erst im Spiel freischalten" % uid
		else:
			ueben_btn.pressed.connect(Hauptmenue.starten.bind(self, uid))

	var erledigt_btn := _button("Wiederholen" if fertig else "Erledigt", h)
	erledigt_btn.custom_minimum_size = Vector2(120, 36)
	erledigt_btn.pressed.connect(umschalten.bind(nr))

	zeilen[nr] = {"erledigt": erledigt_btn, "lern": lern_btn, "ueben": ueben_btn, "status": status}
	return p


func _auftrag_spielbar(id: String) -> bool:
	var i := Auftraege.index_von(id)
	return i >= 0 and Auftraege.KATALOG[i]["spielbar"]


## Offene Übungs-App (für Tests zugänglich).
var app_screen: CanvasLayer


## Übungs-App einer Station öffnen; schließt sie erfolgreich ab, wird die Station erledigt.
func app_oeffnen(nr: int, app: String) -> void:
	if is_instance_valid(app_screen):
		return
	var screen: CanvasLayer = null
	match app:
		"subnetz":
			var sr := SubnetzRechner.new()
			sr.beim_fertig = func(): Praktikum.abschliessen(nr); _fill()
			screen = sr
		"passwort":
			var pp := PasswortPruefer.new()
			pp.beim_fertig = func(): Praktikum.abschliessen(nr); _fill()
			screen = pp
		"buchstabieren":
			var bt := Buchstabiertafel.new()
			bt.beim_fertig = func(): Praktikum.abschliessen(nr); _fill()
			screen = bt
		"caesar":
			var cs := Caesar.new()
			cs.beim_fertig = func(): Praktikum.abschliessen(nr); _fill()
			screen = cs
		"lernkarten":
			var lk := Lernkarten.new()
			lk.setze_set(Praktikum.station(nr).get("set", ""), Praktikum.station(nr)["titel"])
			lk.beim_fertig = func(): Praktikum.abschliessen(nr); _fill()
			screen = lk
		"feedback":
			var fb := Feedbackbogen.new()
			fb.beim_fertig = func(): Praktikum.abschliessen(nr); _fill()
			screen = fb
	if screen == null:
		return
	screen.set("beim_schliessen", func(): app_screen = null)
	add_child(screen)
	app_screen = screen


## Erledigt umschalten: offen -> erledigt bzw. erledigt -> offen (Wiederholen).
func umschalten(nr: int) -> void:
	if Praktikum.erledigt(nr):
		Praktikum.wiederholen(nr)
	else:
		Praktikum.abschliessen(nr)
	_fill()


## Auffrischungstext einer Station in der Detailspalte zeigen.
func reinschauen(nr: int) -> void:
	var s := Praktikum.station(nr)
	if s.is_empty():
		return
	detail_titel.text = s["titel"]
	detail_text.text = s["lern"]


func _fortschritt() -> void:
	var erl := Praktikum.anzahl_erledigt()
	var ges := Praktikum.STATIONEN.size()
	var offen := Praktikum.pflicht_offen()
	fortschritt_label.text = "%d von %d Stationen erledigt" % [erl, ges]
	if offen == 0:
		fortschritt_label.text += "  ·  Alle Pflichtstationen geschafft"
	bescheinigung_btn.disabled = offen != 0
	bescheinigung_btn.tooltip_text = "" if offen == 0 else "Noch %d Pflichtstation(en) offen" % offen


func _bescheinigung_zeigen() -> void:
	detail_titel.text = "Praktikumsbescheinigung"
	detail_text.text = "Hiermit wird bestätigt, dass alle Pflichtstationen der Praktikumsmappe bearbeitet wurden.\n\n" \
		+ "Du hast einen Querschnitt durch den Beruf des Fachinformatikers Systemintegration kennengelernt: " \
		+ "Hardware, Kommandozeile, Netzwerk, Server-Administration und IT-Sicherheit.\n\n" \
		+ "Die Praktikumsbescheinigung erhältst du von deinem Praktikumsbetreuer."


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
	b.add_theme_font_size_override("font_size", 15)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(b)
	return b
