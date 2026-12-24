class_name Hauptmenue
extends CanvasLayer
## Hauptmenü: Startseite (Spiel starten, Tagesaufträge, Einstellungen, Beenden) und Unterseiten.
## Auftragsbuch: listet alle Aufträge aus Auftraege.KATALOG mit Status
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
const SEITEN := ["start", "auftraege", "tages", "einstellungen"]
## Sichtbare Seite und Knöpfe (auch für Tests)
var seite := "start"
var menue_buttons: Dictionary = {}
var tages_liste: VBoxContainer
var tages_buttons: Array = []
var kasse_label: Label
var laufbahn_label: Label
## Skillbaum über dem Menü (für Tests zugänglich)
var skillbaum: Skillbaum
var maus_regler: HSlider
var laut_regler: HSlider
var vollbild_box: CheckBox
var leiste_box: CheckBox
var grafik_wahl: OptionButton
var _seiten: Dictionary = {}
var _untertitel: Label
## Logo im Kopf des Menüs
var logo: SpielLogo
## Offene Praktikumsmappe (Oberfläche über dem Menü), für Tests zugänglich.
var praktikum_screen: PraktikumMappe


## Zurück ins Hauptmenü (vom Ergebnisfenster).
static func oeffnen(n: Node) -> void:
	Game.auftrag = ""
	Game.frei = {}   # beendet eine Schicht im freien Spiel
	n.get_tree().reload_current_scene.call_deferred()


## Tagesauftrag starten: Laufkunde mit den Fehlern aus t (siehe FallTages).
static func tages_starten(n: Node, t: Dictionary) -> void:
	Game.tagesauftrag = t
	Game.auftrag = "tag"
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
	panel.offset_top = -400
	panel.offset_bottom = 400
	root.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)

	logo = SpielLogo.new(78.0, true)
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(logo)
	_untertitel = _label("", 19, v, HUD.C_MUTED)
	_untertitel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for n in SEITEN:
		var sv := VBoxContainer.new()
		sv.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sv.add_theme_constant_override("separation", 10)
		v.add_child(sv)
		_seiten[n] = sv
	_seite_start(_seiten["start"])
	_seite_auftraege(_seiten["auftraege"])
	_seite_tages(_seiten["tages"])
	_seite_einstellungen(_seiten["einstellungen"])
	zeige("start")


## Wechselt die sichtbare Seite: start, auftraege, tages, einstellungen.
func zeige(n: String) -> void:
	seite = n
	for k in _seiten:
		_seiten[k].visible = k == n
	_untertitel.text = {
		"start": "Level-1-Support im IT-Systemhaus",
		"auftraege": "Auftragsbuch",
		"tages": "Tagesaufträge vom %s" % _datum_text(Tagesauftraege.heute()),
		"einstellungen": "Einstellungen",
	}[n]
	if n == "tages":
		_fill_tages()


func _seite_start(sv: VBoxContainer) -> void:
	# Laufbahn: Stufe, Ruf und Kasse
	var lauf := HBoxContainer.new()
	lauf.alignment = BoxContainer.ALIGNMENT_CENTER
	lauf.add_theme_constant_override("separation", 14)
	lauf.custom_minimum_size.y = 44
	sv.add_child(lauf)
	laufbahn_label = _label("Stufe %d  ·  %d XP  ·  Ruf" % [Skills.stufe(), Skills.xp()], 19, lauf, HUD.C_TEXT)
	laufbahn_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var st := SterneAnzeige.new(Ruf.sterne(), 22)
	st.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lauf.add_child(st)
	var k := _label("·  Werkstattkasse %d €" % Tagesauftraege.kasse(), 19, lauf, HUD.C_TEXT)
	k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for e in [["spielen", "Spiel starten", "Aufträge der Reihe nach spielen"],
			["frei", "Freies Spiel", "Laufende Kundschaft aus allen bestandenen Aufträgen"],
			["tages", "Tagesaufträge", "Drei Laufkunden, jeden Tag neu"],
			["praktikum", "Praktikum", "Begleitende Aufgaben zur Praktikumsmappe"],
			["skillbaum", "Skillbaum und Ruf", "Skillpunkte ausgeben, Ruf und Kundschaft ansehen (im Spiel: [K])"],
			["einstellungen", "Einstellungen", "Maus, Lautstärke, Vollbild, Grafik"],
			["beenden", "Beenden", ""]]:
		var b := _button(e[1], sv)
		b.custom_minimum_size = Vector2(420, 56)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.add_theme_font_size_override("font_size", 22)
		b.tooltip_text = e[2]
		menue_buttons[e[0]] = b
	menue_buttons["spielen"].pressed.connect(zeige.bind("auftraege"))
	menue_buttons["frei"].pressed.connect(func(): FreiesSpiel.starten(self))
	if not FreiesSpiel.freigeschaltet():
		menue_buttons["frei"].disabled = true
		menue_buttons["frei"].text = "Freies Spiel (ab Bronze in 1.1)"
	menue_buttons["tages"].pressed.connect(zeige.bind("tages"))
	menue_buttons["praktikum"].pressed.connect(praktikum_oeffnen)
	menue_buttons["skillbaum"].pressed.connect(skillbaum_oeffnen)
	_skillbaum_text()
	menue_buttons["einstellungen"].pressed.connect(zeige.bind("einstellungen"))
	menue_buttons["beenden"].pressed.connect(func(): get_tree().quit())
	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sv.add_child(fill)
	var h := _label("[H] im Spiel zeigt die Steuerung.  Fortschritt wird automatisch gespeichert.", 15, sv, HUD.C_MUTED)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _seite_auftraege(sv: VBoxContainer) -> void:
	_label("Ein Auftrag wird freigeschaltet, sobald der vorherige bestanden ist (mindestens Bronze).", 16, sv, HUD.C_MUTED)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sv.add_child(scroll)
	liste = VBoxContainer.new()
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	liste.add_theme_constant_override("separation", 6)
	scroll.add_child(liste)
	_fill()
	var unten := _unten(sv)
	_reset_btn = _button("Fortschritt zurücksetzen", unten)
	_reset_btn.pressed.connect(_reset)
	unten.move_child(_reset_btn, 0)


func _seite_tages(sv: VBoxContainer) -> void:
	_label("Laufkundschaft mit Fehlern, die du schon kennst. Bezahlt wird nach Richtzeit; erledigte Aufträge gibt es für den halben Lohn nochmal.", 16, sv, HUD.C_MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tages_liste = VBoxContainer.new()
	tages_liste.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tages_liste.add_theme_constant_override("separation", 8)
	sv.add_child(tages_liste)
	_unten(sv)


func _fill_tages() -> void:
	for c in tages_liste.get_children():
		c.queue_free()
	tages_buttons.clear()
	var tage := Tagesauftraege.fuer_tag(Tagesauftraege.heute())
	if tage.is_empty():
		var l := _label("Noch keine Tagesaufträge: Bestehe zuerst Auftrag 1.1 (mindestens Bronze). Danach kommen Kunden mit genau diesen Fehlern.", 18, tages_liste, HUD.C_TEXT)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		return
	for t in tage:
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", HUD._sb(Color(0.11, 0.15, 0.21), Color(0.22, 0.3, 0.4), 6, 12))
		tages_liste.add_child(p)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		p.add_child(h)
		_label("%d" % t["nr"], 26, h, HUD.C_ACCENT).custom_minimum_size.x = 30
		var tv := VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(tv)
		_label("%s (%s) · %s" % [t["kunde"], t["art"], t["geraet"]], 19, tv)
		var anz: int = t["fehler"].size()
		_label("%s  ·  %s  ·  Richtzeit %d min" % [t["titel"], "1 Fehler" if anz == 1 else "%d Fehler" % anz, t["richtzeit"]], 15, tv, HUD.C_MUTED)
		var med := Tagesauftraege.medaille(t)
		var badge := PanelContainer.new()
		badge.custom_minimum_size = Vector2(96, 34)
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(badge)
		if C_MEDAL.has(med):
			badge.add_theme_stylebox_override("panel", HUD._sb(C_MEDAL[med], Color(1, 1, 1, 0.6), 17, 4))
			var bl := _label(med.to_upper(), 15, badge, Color(0.08, 0.08, 0.1))
			bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		else:
			badge.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		var lohn := Tagesauftraege.lohn_fuer(t)
		var ll := _label("%d €" % lohn, 20, h, C_GOLD)
		ll.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ll.custom_minimum_size.x = 60
		ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var b := _button("Annehmen" if lohn == t["lohn"] else "Nochmal", h)
		b.custom_minimum_size = Vector2(120, 40)
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.tooltip_text = "Erledigt – nochmal für den halben Lohn" if lohn != t["lohn"] else "Kunden annehmen"
		b.pressed.connect(tages_starten.bind(self, t))
		tages_buttons.append(b)
	kasse_label = _label("Werkstattkasse: %d €  ·  Morgen kommen neue Kunden." % Tagesauftraege.kasse(), 17, tages_liste, HUD.C_MUTED)


func _seite_einstellungen(sv: VBoxContainer) -> void:
	Einstellungen.anwenden()
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 18)
	g.add_theme_constant_override("v_separation", 18)
	sv.add_child(g)
	maus_regler = _regler(g, "Mausempfindlichkeit", 0.3, 3.0, 0.1, Einstellungen.maus, func(x): return "%.1f×" % x)
	maus_regler.value_changed.connect(func(x): Einstellungen.maus = x; Einstellungen.speichern())
	laut_regler = _regler(g, "Lautstärke", 0, 100, 5, Einstellungen.lautstaerke, func(x): return "%d %%" % int(x))
	laut_regler.value_changed.connect(func(x): Einstellungen.lautstaerke = int(x); Einstellungen.speichern(); Einstellungen.anwenden())
	_label("Anzeige", 18, g)
	vollbild_box = CheckBox.new()
	vollbild_box.text = "Vollbild"
	vollbild_box.add_theme_font_size_override("font_size", 18)
	vollbild_box.button_pressed = Einstellungen.vollbild
	vollbild_box.toggled.connect(func(on): Einstellungen.vollbild = on; Einstellungen.speichern(); Einstellungen.anwenden())
	g.add_child(vollbild_box)
	g.add_child(Control.new())
	g.add_child(Control.new())
	leiste_box = CheckBox.new()
	leiste_box.text = "Tastenleiste unten rechts (Tipp, Ticket, Zeitraffer)"
	leiste_box.add_theme_font_size_override("font_size", 18)
	leiste_box.button_pressed = Einstellungen.tastenleiste
	leiste_box.toggled.connect(func(on): Einstellungen.tastenleiste = on; Einstellungen.speichern())
	g.add_child(leiste_box)
	g.add_child(Control.new())
	var gl := _label("Grafik-Detailstufe", 18, g)
	gl.custom_minimum_size.x = 240
	grafik_wahl = OptionButton.new()
	grafik_wahl.add_theme_font_size_override("font_size", 18)
	for n in Grafik.NAMEN:
		grafik_wahl.add_item(n)
	grafik_wahl.select(Einstellungen.detailstufe)
	g.add_child(grafik_wahl)
	var gb := _label(Grafik.BESCHREIBUNG[Einstellungen.detailstufe], 15, g, HUD.C_MUTED)
	gb.custom_minimum_size.x = 420
	gb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	grafik_wahl.item_selected.connect(func(i):
		Einstellungen.detailstufe = i
		gb.text = Grafik.BESCHREIBUNG[i]
		Einstellungen.speichern()
		Einstellungen.anwenden())
	var hinweis := _label("Tastenhinweise sind immer eingeschaltet. Die Oberfläche passt sich der Fenstergröße an.", 15, sv, HUD.C_MUTED)
	hinweis.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sv.add_child(fill)
	var unten := _unten(sv)
	var std := _button("Standardwerte", unten)
	unten.move_child(std, 0)
	std.pressed.connect(func():
		Einstellungen.zuruecksetzen()
		maus_regler.value = Einstellungen.maus
		laut_regler.value = Einstellungen.lautstaerke
		vollbild_box.button_pressed = Einstellungen.vollbild
		leiste_box.button_pressed = Einstellungen.tastenleiste
		grafik_wahl.select(Einstellungen.detailstufe)
		grafik_wahl.item_selected.emit(Einstellungen.detailstufe))


func _regler(g: GridContainer, titel: String, von: float, bis: float, schritt: float, wert: float, fmt: Callable) -> HSlider:
	var l := _label(titel, 18, g)
	l.custom_minimum_size.x = 240
	var r := HSlider.new()
	r.min_value = von
	r.max_value = bis
	r.step = schritt
	r.value = wert
	r.custom_minimum_size = Vector2(460, 28)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	g.add_child(r)
	var w := _label(fmt.call(wert), 18, g, Color(1.0, 0.9, 0.55))
	w.custom_minimum_size.x = 80
	r.value_changed.connect(func(x): w.text = fmt.call(x))
	return r


## Fußzeile einer Unterseite: rechts „Zurück“; Zusatzknöpfe mit move_child(b, 0) nach links.
func _unten(sv: VBoxContainer) -> HBoxContainer:
	var unten := HBoxContainer.new()
	unten.add_theme_constant_override("separation", 10)
	sv.add_child(unten)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unten.add_child(sp)
	var z := _button("Zurück", unten)
	z.custom_minimum_size.x = 140
	z.pressed.connect(zeige.bind("start"))
	return unten


static func _datum_text(iso: String) -> String:
	var t := iso.split("-")
	return "%s.%s.%s" % [t[2], t[1], t[0]]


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


## Praktikumsmappe über dem Hauptmenü öffnen (nur einmal).
func praktikum_oeffnen() -> void:
	if is_instance_valid(praktikum_screen):
		return
	var pm := PraktikumMappe.new()
	pm.beim_schliessen = func(): praktikum_screen = null
	add_child(pm)
	praktikum_screen = pm


func skillbaum_oeffnen() -> void:
	if skillbaum == null:
		skillbaum = Skillbaum.new()
		root.add_child(skillbaum)
		skillbaum.geschlossen.connect(func():
			_seiten["start"].get_parent().get_parent().visible = true
			_skillbaum_text())
	_seiten["start"].get_parent().get_parent().visible = false
	skillbaum.oeffnen()


func _skillbaum_text() -> void:
	var f := Skills.punkte_frei()
	menue_buttons["skillbaum"].text = "Skillbaum und Ruf" + ("  (%d Skillpunkt%s frei)" % [f, "" if f == 1 else "e"] if f > 0 else "")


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
