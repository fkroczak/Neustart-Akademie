class_name WaermeleitpasteAnsicht
extends Control
## Minispiel Wärmeleitpaste als Vollbild-Overlay über dem HUD (Auftrag 1.5, Kühler am Gaming-PC abgenommen):
## alte Paste mit Isopropanol abwischen, neue Paste frei mit Spritze und Spatel auftragen (Seite „Muster testen“
## vergleicht die bekannten Auftragsformen auf einer Test-CPU, ohne die echte zu verändern),
## Kühler aufsetzen und die vier Federschrauben in halben Umdrehungen anziehen. Draufsicht auf die CPU
## mit durchsichtigem Kühlerboden: hell = Kontakt, grau = Paste ohne Kontakt, rot = eingeschlossene Luft.
## Feld: 56 × 56 mm der Simulation (Waermeleitpaste), x nach rechts, y nach unten, Mitte = Mitte des Heatspreaders.
## Basis 1600 × 900 (stretch canvas_items). Die Simulation bleibt am PC (GamingPC.paste), Schließen behält den Stand.

enum { REINIGEN, AUFTRAGEN, MONTIEREN, ERGEBNIS }
const SCHRITTE := ["Reinigen", "Auftragen", "Montieren", "Ergebnis"]
const FELD := 640.0
const STREIFEN := 100.0
const C_MATTE := Color(0.08, 0.19, 0.23)
const C_KUPFER := Color(0.85, 0.54, 0.31)
const C_TEXT_LEISE := Color(0.66, 0.73, 0.76)

var pc: GamingPC
var sim: Waermeleitpaste
var schritt := REINIGEN
var erreicht := REINIGEN
var werkzeug := "ipa"        ## "ipa", "trocken", "spritze", "spatel"
var nass := 0.0              ## Isopropanol im Tuch (0 … 1)
var menge := 0.2             ## g je Muster auf der Seite „Muster testen“
var modus_auftrag := "frei"  ## "frei" oder "test" (Muster testen)
var schicht := 0.05          ## Schichtdicke, die der Spatel liegen lässt (mm)
var vergleich: Array = []    ## Ergebnisse von Waermeleitpaste.muster_testen(), Reihenfolge wie MUSTER
var vergleich_menge := 0.0
var auswahl := ""            ## gewähltes Muster im Vergleich, wird im Feld gezeigt
var roentgen := true
var chips := false
var abdruck := false
var ergebnis: Dictionary = {}
var trocken_hinweis := false

var _feld: Control
var _panel: VBoxContainer
var _tabs: HBoxContainer
var _bild := Image.create(Waermeleitpaste.N, Waermeleitpaste.N, false, Image.FORMAT_RGBA8)
var _tex: ImageTexture
var _maus := Vector2(-99, -99)
var _drueckt := false
var _letzt := Vector2.ZERO
var _ladung := 0.0
var _live: Dictionary = {}
var _takt := 0
var _schmutz := true
var _richtung := Vector2.RIGHT
var _gruppe := -1
var _laufend: Array = []
var _minis: Dictionary = {}
const SCHICHTEN := {"dünn": 0.03, "mittel": 0.05, "dick": 0.1}


## Overlay für den PC öffnen. start = Schritt, mit dem es beginnt.
static func oeffnen(p: GamingPC, start: int) -> WaermeleitpasteAnsicht:
	var a := WaermeleitpasteAnsicht.new()
	a.pc = p
	a.sim = p.paste
	a.schritt = start
	a.erreicht = start
	a.werkzeug = "ipa" if start == REINIGEN else "spritze"
	var ebene := CanvasLayer.new()
	ebene.layer = 20   # über HUD-Leisten und Meldungen
	Game.hud.add_child(ebene)
	a.theme = Game.hud.root.theme
	ebene.add_child(a)
	Game.hud.minispiel = a
	Game.hud._update_mouse()
	return a


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.12, 0.15, 0.97)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var titel := Label.new()
	titel.text = "Wärmeleitpaste – CPU Arkon Valo 7 7800 (AM5)"
	titel.add_theme_font_size_override("font_size", 30)
	titel.position = Vector2(40, 18)
	add_child(titel)
	_tabs = HBoxContainer.new()
	_tabs.position = Vector2(40, 66)
	_tabs.add_theme_constant_override("separation", 6)
	add_child(_tabs)
	_feld = Control.new()
	_feld.position = Vector2(40, 116)
	_feld.size = Vector2(FELD, FELD + STREIFEN)
	_feld.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_feld.mouse_filter = Control.MOUSE_FILTER_STOP
	_feld.draw.connect(_zeichnen)
	_feld.gui_input.connect(_feld_eingabe)
	add_child(_feld)
	var rahmen := PanelContainer.new()
	rahmen.position = Vector2(720, 116)
	rahmen.size = Vector2(840, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.13, 0.2, 0.23)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(18)
	rahmen.add_theme_stylebox_override("panel", sb)
	add_child(rahmen)
	_panel = VBoxContainer.new()
	_panel.custom_minimum_size = Vector2(804, 0)
	_panel.add_theme_constant_override("separation", 8)
	rahmen.add_child(_panel)
	_tex = ImageTexture.create_from_image(_bild)
	_aufbauen()


func _exit_tree() -> void:
	if _gruppe >= 0:
		WorkerThreadPool.wait_for_group_task_completion(_gruppe)
		_gruppe = -1
	if Game.hud and Game.hud.minispiel == self:
		Game.hud.minispiel = null
		Game.hud._update_mouse()


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel"):
		schliessen()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if _gruppe >= 0 and WorkerThreadPool.is_group_task_completed(_gruppe):
		WorkerThreadPool.wait_for_group_task_completion(_gruppe)
		_gruppe = -1
		vergleich = _laufend
		_laufend = []
		_minis.clear()
		Game.fall.log_event("Auftragsmuster verglichen (%.2f g): %s" % [vergleich_menge, ", ".join(vergleich.map(func(r): return "%s %d %%" % [Waermeleitpaste.MUSTER[r.art], roundi(r.qualitaet)]))])
		if auswahl == "":
			auswahl = "x"
		_aufbauen()
	var neu := false
	if schritt == AUFTRAGEN and _drueckt and werkzeug == "spritze" and _im_feld(_maus):
		sim.deponieren(_maus.x, _maus.y, 40.0 * delta)
		sim.absacken(2)
		neu = true
	if schritt == MONTIEREN and sim.aufgesetzt and (sim.aktiv or _bewegt()):
		sim.schritt(6)
		neu = true
		if not sim.aktiv:
			_aufbauen()
	if neu:
		_schmutz = true
		_takt += 1
		if _takt % 8 == 0:
			_werte()
	if _schmutz:
		_schmutz = false
		_feld.queue_redraw()


func _bewegt() -> bool:
	for k in 4:
		if absf(sim.z_ziel[k] - sim.z[k]) > 1e-5:
			return true
	return false


# ---------------------------------------------------------------- Bedienung (auch für Tests)

func schritt_waehlen(k: int) -> void:
	if k == AUFTRAGEN and schritt == REINIGEN and not pc._hat("Wärmeleitpaste", "Kleinteile"):
		return
	if k < MONTIEREN and sim.aufgesetzt:
		sim.abnehmen()
	if schritt == REINIGEN and k > REINIGEN:
		Game.add_time(120)
		Game.fall.log_event("Alte Wärmeleitpaste mit Isopropanol entfernt (Rückstände %d %%, Kühlerboden %s)" % [roundi(sim.rueckstand() * 100), "gereinigt" if sim.boden_sauber else "nicht gereinigt"])
	if schritt == AUFTRAGEN and k > AUFTRAGEN:
		Game.add_time(30)
		Game.fall.log_event("Wärmeleitpaste aufgetragen (%.2f g)" % sim.gramm())
	schritt = k
	erreicht = maxi(erreicht, k)
	abdruck = false
	if k == REINIGEN and werkzeug not in ["ipa", "trocken"]:
		werkzeug = "ipa"
	if k == AUFTRAGEN and werkzeug not in ["spritze", "spatel"]:
		werkzeug = "spritze"
	if k == ERGEBNIS:
		ergebnis = sim.auswerten()
	pc.paste_uebernehmen()
	_aufbauen()


func muster(art: String) -> void:
	sim.muster_auftragen(art, menge)
	_geaendert()


## Auftragen: "frei" (eigene CPU) oder "test" (Muster testen, Test-CPU).
func auftrag_modus(m: String) -> void:
	modus_auftrag = m
	_drueckt = false
	_aufbauen()


## Alle Muster mit der eingestellten Menge auf Test-CPUs pressen (im Hintergrund, je Muster ein Thread).
func vergleich_starten() -> void:
	if _gruppe >= 0:
		return
	Waermeleitpaste._masken()
	vergleich_menge = menge
	_laufend.resize(Waermeleitpaste.MUSTER.size())
	_gruppe = WorkerThreadPool.add_group_task(_vergleich_eins, _laufend.size(), -1, false, "Wärmeleitpaste vergleichen")
	Game.add_time(60)
	_aufbauen()


func _vergleich_eins(k: int) -> void:
	_laufend[k] = Waermeleitpaste.muster_testen(Waermeleitpaste.MUSTER.keys()[k], vergleich_menge)


func vergleich_laeuft() -> bool:
	return _gruppe >= 0


func muster_zeigen(art: String) -> void:
	auswahl = art
	_aufbauen()


func _vergleich_von(art: String) -> Dictionary:
	for r in vergleich:
		if r.art == art:
			return r
	return {}


func schraube(k: int, delta: int = 1) -> void:
	if not sim.aufgesetzt:
		return
	sim.schraube(k, delta)
	_aufbauen()


## Ergebnis übernehmen: Kühler bleibt montiert, Overlay schließt.
func fertig() -> void:
	if ergebnis.is_empty():
		ergebnis = sim.auswerten()
	pc.paste_montiert(ergebnis)
	_weg()


func schliessen() -> void:
	if schritt == ERGEBNIS and not ergebnis.is_empty():
		fertig()
		return
	if sim.aufgesetzt:
		sim.abnehmen()
	pc.paste_uebernehmen()
	_weg()


func _weg() -> void:
	if Game.hud and Game.hud.minispiel == self:
		Game.hud.minispiel = null
		Game.hud._update_mouse()
	get_parent().queue_free()


func _geaendert() -> void:
	_schmutz = true
	_werte()


func _knopf(text: String, cb: Callable, an: bool = true, aktiv: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.disabled = not an
	b.custom_minimum_size = Vector2(0, 44)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if aktiv:
		b.add_theme_color_override("font_color", Color(0.1, 0.07, 0.03))
		var sb := StyleBoxFlat.new()
		sb.bg_color = C_KUPFER
		sb.set_corner_radius_all(6)
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_stylebox_override("hover", sb)
	b.pressed.connect(cb)
	return b


func _text(t: String, groesse: int = 18, farbe: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	return l


func _reihe(knoepfe: Array) -> HBoxContainer:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 6)
	for b in knoepfe:
		r.add_child(b)
	return r


func _aufbauen() -> void:
	for c in _tabs.get_children():
		c.queue_free()
	for k in SCHRITTE.size():
		var b := _knopf("%d  %s" % [k + 1, SCHRITTE[k]], schritt_waehlen.bind(k), k <= erreicht and k != ERGEBNIS or k == schritt, k == schritt)
		b.custom_minimum_size = Vector2(170, 40)
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_tabs.add_child(b)
	for c in _panel.get_children():
		c.queue_free()
	_live.clear()
	match schritt:
		REINIGEN:
			_panel.add_child(_text("CPU reinigen", 28))
			_panel.add_child(_text("Die alte Paste ist angetrocknet. Fusselfreies Tuch mit Isopropanol, von außen nach innen wischen – auch die Aussparungen an den Kondensatoren. Ziehe mit gedrückter Maustaste über den Deckel.", 17, C_TEXT_LEISE))
			_panel.add_child(_reihe([_knopf("Tuch trocken", _werkzeug.bind("trocken"), true, werkzeug == "trocken"), _knopf("Tuch mit Isopropanol", _werkzeug.bind("ipa"), true, werkzeug == "ipa")]))
			_panel.add_child(_reihe([_knopf("Isopropanol auf das Tuch", _isopropanol), _knopf("Kühlerboden abwischen" if not sim.boden_sauber else "Kühlerboden ist sauber", _boden, not sim.boden_sauber)]))
			_live["nass"] = _wert("Tuch feucht")
			_live["rest"] = _wert("Rückstände auf dem Deckel")
			if trocken_hinweis:
				_panel.add_child(_text("Trocken schmierst du angetrocknete Paste nur herum. Isopropanol löst sie.", 16, C_KUPFER))
			_panel.add_child(_knopf("Weiter: Paste auftragen", schritt_waehlen.bind(AUFTRAGEN), true, true))
		AUFTRAGEN:
			_panel.add_child(_text("Paste auftragen", 28))
			var mt := _reihe([_knopf("Frei auftragen", auftrag_modus.bind("frei"), true, modus_auftrag == "frei"), _knopf("Muster testen (Info)", auftrag_modus.bind("test"), true, modus_auftrag == "test")])
			_panel.add_child(mt)
			if modus_auftrag == "frei":
				_panel.add_child(_text("Ohne Vorgaben: Trag die Paste so auf, wie du es für richtig hältst. Spritze gedrückt halten gibt Paste ab. Mit dem Spatel ziehst du die Paste vor dir her und lässt eine Schicht der gewählten Dicke liegen. Für diesen Deckel (40 × 40 mm) reichen etwa 0,15 bis 0,25 g.", 17, C_TEXT_LEISE))
				_panel.add_child(_reihe([_knopf("Spritze", _werkzeug.bind("spritze"), true, werkzeug == "spritze"), _knopf("Spatel", _werkzeug.bind("spatel"), true, werkzeug == "spatel")]))
				if werkzeug == "spatel":
					var sl_text := _text("Schicht:", 17)
					sl_text.autowrap_mode = TextServer.AUTOWRAP_OFF
					var sr: Array = [sl_text]
					for k in SCHICHTEN:
						sr.append(_knopf("%s (%.2f mm)" % [k, SCHICHTEN[k]], _schicht.bind(SCHICHTEN[k]), true, is_equal_approx(schicht, SCHICHTEN[k])))
					_panel.add_child(_reihe(sr))
				_live["menge"] = _wert("Aufgetragen")
				_panel.add_child(_reihe([_knopf("Chips ausblenden" if chips else "Chips unter dem Deckel zeigen", _chips), _knopf("Paste abwischen", _abwischen)]))
				var w := _knopf("Weiter: Kühler montieren", schritt_waehlen.bind(MONTIEREN), true, true)
				_live["weiter"] = w
				_panel.add_child(w)
			else:
				_panel.add_child(_text("Die bekannten Muster auf einer Test-CPU: Jedes wird mit derselben Menge aufgetragen und der Kühler gleichmäßig angezogen. Deine CPU bleibt dabei unverändert. Klick auf ein Muster zeigt im Feld, wie es sich unter dem Kühler verteilt hat.", 17, C_TEXT_LEISE))
				var mr := HBoxContainer.new()
				var ml := _text("Menge je Muster: %.2f g" % menge, 17)
				ml.custom_minimum_size = Vector2(250, 0)
				var sl := HSlider.new()
				sl.min_value = 0.05
				sl.max_value = 0.5
				sl.step = 0.01
				sl.value = menge
				sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sl.value_changed.connect(func(v: float):
					menge = v
					ml.text = "Menge je Muster: %.2f g" % v)
				mr.add_child(ml)
				mr.add_child(sl)
				_panel.add_child(mr)
				if vergleich_laeuft():
					_panel.add_child(_knopf("Test läuft …", vergleich_starten, false))
				else:
					_panel.add_child(_knopf("Vergleich starten" if vergleich.is_empty() else "Vergleich neu starten (%.2f g)" % menge, vergleich_starten, true, vergleich.is_empty()))
				if not vergleich.is_empty():
					var gitter := GridContainer.new()
					gitter.columns = 4
					gitter.add_theme_constant_override("h_separation", 8)
					gitter.add_theme_constant_override("v_separation", 8)
					for r in vergleich:
						gitter.add_child(_karte(r))
					_panel.add_child(gitter)
				var info_art := auswahl if auswahl != "" else "punkt"
				var r2 := _vergleich_von(info_art)
				_panel.add_child(_text("%s%s" % [Waermeleitpaste.MUSTER[info_art], "" if r2.is_empty() else " – Wärmeableitung %d %% · Luft %d mm² · in den Aussparungen %d mm³" % [roundi(r2.qualitaet), roundi(r2.luft), roundi(r2.aussparung)]], 18, C_KUPFER))
				_panel.add_child(_text(Waermeleitpaste.MUSTER_INFO[info_art], 16))
				_panel.add_child(_knopf("Zurück zu meiner CPU: frei auftragen", auftrag_modus.bind("frei"), true, true))
		MONTIEREN:
			_panel.add_child(_text("Kühler montieren", 28))
			if not sim.aufgesetzt:
				_panel.add_child(_text("Gerade von oben aufsetzen, nicht verschieben oder drehen.", 17, C_TEXT_LEISE))
				_panel.add_child(_knopf("Kühler aufsetzen", _aufsetzen, true, true))
			else:
				_panel.add_child(_text("Jeder Klick ist eine halbe Umdrehung (auch direkt auf die Schraube klicken, Rechtsklick löst). Über Kreuz anziehen: 1, 3, 2, 4, bis alle fest sind.", 17, C_TEXT_LEISE))
				for zeile in [[0, 1], [3, 2]]:
					var r: Array = []
					for k in zeile:
						r.append(_knopf("Schraube %d · %d/%d" % [k + 1, sim.n[k], Waermeleitpaste.STUFEN], schraube.bind(k, 1), sim.n[k] < Waermeleitpaste.STUFEN))
					_panel.add_child(_reihe(r))
				_panel.add_child(_reihe([_knopf("Kühlerboden durchsichtig" if not roentgen else "Kühler von oben", _roentgen), _knopf("Chips ausblenden" if chips else "Chips zeigen", _chips)]))
				_live["kontakt"] = _wert("Kontakt auf dem Deckel")
				_live["chips"] = _wert("Chips bedeckt")
				_live["luft"] = _wert("Eingeschlossene Luft")
				if sim.max_schief >= 4:
					_panel.add_child(_text("Der Kühler steht schief: eine Seite ist viel fester als die andere.", 16, C_KUPFER))
				var f := _knopf("Fertig: Ergebnis prüfen", schritt_waehlen.bind(ERGEBNIS), sim.alle_fest() and not sim.aktiv, true)
				_live["fertig"] = f
				_panel.add_child(f)
		ERGEBNIS:
			var r := ergebnis
			_panel.add_child(_text("Ergebnis: %s" % Waermeleitpaste.stufe(r.qualitaet), 28))
			_panel.add_child(_text("Wärmeableitung %d %%" % roundi(r.qualitaet), 40, C_KUPFER))
			var t: float = 70.0 + maxf(0.0, 95.0 - r.qualitaet) * 0.6
			_panel.add_child(_text("Erwartet unter Last: %s" % ("über 100 °C, Notabschaltung" if t >= 100.0 else "etwa %d °C" % roundi(t)), 18))
			var zeilen: Array = []
			for k in Waermeleitpaste.DIES.size():
				zeilen.append("%s bedeckt: %d %%" % [Waermeleitpaste.DIES[k].name, roundi(r.chips[k] * 100)])
			zeilen.append("Deckel bedeckt: %d %% · eingeschlossene Luft: %d mm²" % [roundi(r.deckel * 100), roundi(r.luft)])
			zeilen.append("Menge: %.2f g · in den Aussparungen: %d mm³ · alte Paste übrig: %d %%" % [r.gramm, roundi(r.aussparung), roundi(r.rueckstand * 100)])
			_panel.add_child(_text("\n".join(zeilen), 17, C_TEXT_LEISE))
			_panel.add_child(_text("Nachbesprechung", 20))
			_panel.add_child(_text("\n".join(Waermeleitpaste.notizen(r).map(func(s): return "· " + s)), 16))
			_panel.add_child(_reihe([_knopf("Kühler wieder aufsetzen" if abdruck else "Kühler abnehmen, Abdruck ansehen", _abdruck), _knopf("Neu auftragen", _neu)]))
			_panel.add_child(_knopf("Fertig: Kühler bleibt montiert", fertig, true, true))
	_panel.add_child(_text("[Esc] schließen – der Stand bleibt erhalten.", 14, C_TEXT_LEISE))
	_werte()
	_schmutz = true


func _wert(titel: String) -> Label:
	_panel.add_child(_text(titel, 15, C_TEXT_LEISE))
	var l := _text("", 26)
	_panel.add_child(l)
	return l


func _werte() -> void:
	if _live.has("nass"):
		_live.nass.text = "%d %%" % roundi(nass * 100)
		_live.rest.text = "%.1f %%" % (sim.rueckstand() * 100)
	if _live.has("menge"):
		_live.menge.text = "%.2f g · %d mm³" % [sim.gramm(), roundi(sim.volumen())]
		_live.weiter.disabled = sim.volumen() < 3.0
	if _live.has("kontakt"):
		var r := sim.auswerten()
		_live.kontakt.text = "%d %%" % roundi(r.deckel * 100)
		_live.chips.text = " / ".join(r.chips.map(func(v): return "%d" % roundi(v * 100))) + " %"
		_live.luft.text = "%d mm²" % roundi(r.luft)
		_live.fertig.disabled = not (sim.alle_fest() and not sim.aktiv)


## Karte im Vergleich: Abdruck im Kleinformat, Name, Wärmeableitung.
func _karte(r: Dictionary) -> Control:
	var b := Button.new()
	b.toggle_mode = true
	b.button_pressed = r.art == auswahl
	b.custom_minimum_size = Vector2(196, 150)
	b.pressed.connect(muster_zeigen.bind(r.art))
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := TextureRect.new()
	t.texture = _mini(r)
	t.custom_minimum_size = Vector2(0, 92)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(t)
	var farbe := Color(0.55, 0.85, 0.55) if r.qualitaet >= 94.0 else (C_KUPFER if r.qualitaet >= 72.0 else Color(0.95, 0.4, 0.3))
	var l := _text("%s  %d %%" % [Waermeleitpaste.MUSTER[r.art], roundi(r.qualitaet)], 17, farbe)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(l)
	b.add_child(v)
	return b


func _mini(r: Dictionary) -> ImageTexture:
	if not _minis.has(r.art):
		var bild := Image.create(Waermeleitpaste.N, Waermeleitpaste.N, false, Image.FORMAT_RGBA8)
		bild.fill(Color(0.76, 0.79, 0.81))
		_bild_fuellen(bild, "montiert", r.sim)
		var hs := Waermeleitpaste.N / 2 - 20
		_minis[r.art] = ImageTexture.create_from_image(bild.get_region(Rect2i(hs, hs, 40, 40)))
	return _minis[r.art]


func _schicht(d: float) -> void:
	schicht = d
	_aufbauen()


func _werkzeug(w: String) -> void:
	werkzeug = w
	_aufbauen()


func _isopropanol() -> void:
	nass = 1.0
	werkzeug = "ipa"
	_aufbauen()


func _boden() -> void:
	sim.boden_sauber = true
	Game.add_time(30)
	_aufbauen()


func _chips() -> void:
	chips = not chips
	_aufbauen()


func _roentgen() -> void:
	roentgen = not roentgen
	_aufbauen()


func _abwischen() -> void:
	sim.h.fill(0.0)
	_geaendert()


func _aufsetzen() -> void:
	sim.aufsetzen()
	_aufbauen()


func _abdruck() -> void:
	abdruck = not abdruck
	_aufbauen()


## Paste unter dem Kühler war nichts: wieder abnehmen, Paste wird zu frischem Belag, der abgewischt werden muss.
func _neu() -> void:
	sim.abnehmen()
	for i in sim.h.size():
		if Waermeleitpaste.IHS[i] or Waermeleitpaste.NOTCH[i]:
			var v := minf(0.9, sim.h[i] * 8.0 + sim.d[i])
			sim.d[i] = v
			sim.d0[i] = v
	sim.h.fill(0.0)
	ergebnis = {}
	erreicht = REINIGEN
	nass = 0.0
	schritt_waehlen(REINIGEN)


# ---------------------------------------------------------------- Maus im Feld

func _px() -> float:
	return FELD / (2.0 * Waermeleitpaste.HALF)


func _zu_mm(p: Vector2) -> Vector2:
	return p / _px() - Vector2.ONE * Waermeleitpaste.HALF


func _P(v: float) -> float:
	return (v + Waermeleitpaste.HALF) * _px()


func _im_feld(m: Vector2) -> bool:
	return absf(m.x) < Waermeleitpaste.HALF and absf(m.y) < Waermeleitpaste.HALF


func _feld_eingabe(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		var m := _zu_mm(e.position)
		if e.pressed and schritt == MONTIEREN and sim.aufgesetzt:
			for k in 4:
				if m.distance_to(Waermeleitpaste.SCHRAUBEN[k]) < 3.5:
					schraube(k, -1 if e.button_index == MOUSE_BUTTON_RIGHT else 1)
			return
		if e.button_index == MOUSE_BUTTON_LEFT:
			if not e.pressed and _drueckt and schritt == AUFTRAGEN and werkzeug == "spatel":
				sim.spatel_absetzen(m, _ladung)
				_ladung = 0.0
				_werte()
			_drueckt = e.pressed and schritt <= AUFTRAGEN and not (schritt == AUFTRAGEN and modus_auftrag == "test")
			_letzt = m
			_maus = m
			_ladung = 0.0
	elif e is InputEventMouseMotion:
		var m := _zu_mm(e.position)
		_maus = m
		if _drueckt:
			var dist := m.distance_to(_letzt)
			if schritt == REINIGEN:
				var ist_nass := werkzeug == "ipa" and nass > 0.0
				if sim.wischen(m.x, m.y, dist, ist_nass) and not trocken_hinweis:
					trocken_hinweis = true
					_aufbauen()
				if ist_nass:
					nass = maxf(0.0, nass - dist * 0.0016)
				_werte()
			elif schritt == AUFTRAGEN and werkzeug == "spatel":
				if dist > 0.05:
					_richtung = (m - _letzt) / dist
				_ladung = sim.spachteln(_letzt, m, _ladung, schicht, Waermeleitpaste.SPATEL_BREITE)
				_werte()
			_letzt = m
		_schmutz = true


# ---------------------------------------------------------------- Zeichnen

func _rechteck(x: float, y: float, w: float, h: float, farbe: Color, gefuellt: bool = true, breite: float = 2.0) -> void:
	_feld.draw_rect(Rect2(_P(x), _P(y), w * _px(), h * _px()), farbe, gefuellt, -1.0 if gefuellt else breite)


func _zeichnen() -> void:
	var px := _px()
	var f := ThemeDB.fallback_font
	_feld.draw_rect(Rect2(0, 0, FELD, FELD + STREIFEN), C_MATTE)
	# Sockel, Trägerplatine, Kondensatoren
	_rechteck(-27, -27, 54, 54, Color(0.17, 0.2, 0.22))
	_rechteck(-23.5, -23.5, 47, 47, Color(0.12, 0.15, 0.16))
	_rechteck(-22, -22, 44, 44, Color(0.12, 0.37, 0.23))
	for k in range(-21, 22, 2):
		_rechteck(k, -21.6, 0.5, 0.8, Color(0.84, 0.69, 0.35, 0.5))
		_rechteck(k, 20.8, 0.5, 0.8, Color(0.84, 0.69, 0.35, 0.5))
	for nt in Waermeleitpaste.NOTCHES:
		for r in 2:
			for k in 4:
				var x: float = nt.x - 3.2 + k * 1.8
				var y: float = nt.y * (16.8 + r * 1.6)
				_rechteck(x, y - 0.45, 1.2, 0.9, Color(0.7, 0.54, 0.35))
	_feld.draw_colored_polygon(PackedVector2Array([Vector2(_P(-21.6), _P(21.6)), Vector2(_P(-19), _P(21.6)), Vector2(_P(-21.6), _P(19))]), Color(0.84, 0.69, 0.35))
	# Heatspreader mit Aussparungen
	_rechteck(-20, -20, 40, 40, Color(0.76, 0.79, 0.81))
	for k in range(0, 40, 2):
		_rechteck(-20, -20 + k, 40, 0.15, Color(0, 0, 0, 0.05))
	for nt in Waermeleitpaste.NOTCHES:
		_rechteck(nt.x - 4, -20 if nt.y < 0 else 16, 8, 4, Color(0.12, 0.37, 0.23))
		for r in 2:
			for k in 4:
				_rechteck(nt.x - 3.2 + k * 1.8, nt.y * (16.8 + r * 1.6) - 0.45, 1.2, 0.9, Color(0.7, 0.54, 0.35))
	_feld.draw_string(f, Vector2(_P(-20), _P(-2.5)), "ARKON", HORIZONTAL_ALIGNMENT_CENTER, 40 * px, int(2.6 * px), Color(0.2, 0.23, 0.26, 0.55))
	_feld.draw_string(f, Vector2(_P(-20), _P(1)), "VALO 7 7800", HORIZONTAL_ALIGNMENT_CENTER, 40 * px, int(1.7 * px), Color(0.2, 0.23, 0.26, 0.55))
	# Paste und alte Paste
	var modus := "auftragen" if schritt <= AUFTRAGEN else ("abdruck" if abdruck else "montiert")
	var verdeckt := schritt >= MONTIEREN and sim.aufgesetzt and not roentgen and not abdruck
	if modus != "auftragen" and not verdeckt:
		_feld.draw_rect(Rect2(0, 0, FELD, FELD), Color(0.03, 0.07, 0.09, 0.4))
	var test := schritt == AUFTRAGEN and modus_auftrag == "test"
	if test:
		var r := _vergleich_von(auswahl)
		_feld.draw_rect(Rect2(0, 0, FELD, FELD), Color(0.03, 0.07, 0.09, 0.4))
		if not r.is_empty():
			_bild_fuellen(_bild, "montiert", r.sim)
			_tex.update(_bild)
			_feld.draw_texture_rect(_tex, Rect2(0, 0, FELD, FELD), false)
		_feld.draw_string(f, Vector2(14, 34), "TEST-CPU – %s" % (Waermeleitpaste.MUSTER[auswahl] + ", Kühler angezogen" if not r.is_empty() else "noch kein Vergleich"), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 1, 1, 0.85))
	elif not verdeckt:
		_bild_rechnen(modus)
		_feld.draw_texture_rect(_tex, Rect2(0, 0, FELD, FELD), false)
	if chips:
		for dd in Waermeleitpaste.DIES:
			_rechteck(dd.x - dd.w / 2, dd.y - dd.h / 2, dd.w, dd.h, Color(0.2, 0.5, 0.95), false, 2.0)
			_feld.draw_string(f, Vector2(_P(dd.x - dd.w / 2), _P(dd.y) + 6), dd.name, HORIZONTAL_ALIGNMENT_CENTER, dd.w * px, 15, Color(0.15, 0.35, 0.8))
	if schritt >= MONTIEREN and sim.aufgesetzt and not abdruck:
		_kuehler(verdeckt)
	if schritt <= AUFTRAGEN and _im_feld(_maus) and not test:
		if schritt == AUFTRAGEN and werkzeug == "spatel":
			var q := Vector2(-_richtung.y, _richtung.x) * Waermeleitpaste.SPATEL_BREITE / 2.0
			_feld.draw_line(Vector2(_P(_maus.x - q.x), _P(_maus.y - q.y)), Vector2(_P(_maus.x + q.x), _P(_maus.y + q.y)), Color(1, 1, 1, 0.85), 3.0)
		else:
			var r := 3.5 if schritt == REINIGEN else 1.0
			_feld.draw_arc(Vector2(_P(_maus.x), _P(_maus.y)), r * px, 0, TAU, 32, Color(1, 1, 1, 0.75), 1.5)
	_querschnitt()


func _bild_rechnen(modus: String) -> void:
	_bild_fuellen(_bild, modus, sim)
	_tex.update(_bild)


## Pastenbild in bild zeichnen (eine Zelle = ein Pixel); fremde Simulation q für den Mustervergleich.
func _bild_fuellen(bild: Image, modus: String, q: Waermeleitpaste) -> void:
	var N := Waermeleitpaste.N
	var h := q.h
	for i in N * N:
		var x := i % N
		var y := i / N
		var sh := 0.0
		if x > 0 and x < N - 1 and y > 0 and y < N - 1:
			sh = h[i - 1] - h[i + 1] + h[i - N] - h[i + N]
		var c := Color(0, 0, 0, 0)
		if modus == "auftragen":
			var dd := q.d[i]
			if dd > 0.01:
				var n := 1.15 - 0.35 * dd
				c = Color(0.41 * n, 0.38 * n, 0.33 * n, minf(1.0, dd * 1.1))
			if h[i] > 0.002:
				var al := minf(1.0, h[i] / 0.05)
				var v := (168.0 + clampf(sh * 60.0, -60.0, 70.0)) / 255.0
				c = Color(lerpf(c.r, v, al), lerpf(c.g, v + 0.015, al), lerpf(c.b, v + 0.035, al), maxf(c.a, al))
		else:
			var con := q.kontakt(i) and h[i] > 0.005
			if con and Waermeleitpaste.IHS[i]:
				c = Color(0.88, 0.9, 0.91, 0.95)
			elif h[i] > 0.004:
				var v := (120.0 + clampf(sh * 60.0, -40.0, 50.0)) / 255.0
				c = Color(v, v + 0.025, v + 0.055, minf(0.9, h[i] / 0.03))
			if modus == "montiert" and q.enc[i] and q.aufgesetzt:
				c = Color(0.91, 0.24, 0.17, 0.7)
			if modus != "abdruck" and q.d[i] > 0.02 and Waermeleitpaste.IHS[i]:
				var m := minf(1.0, q.d[i])
				c = Color(lerpf(c.r, 0.39, m), lerpf(c.g, 0.36, m), lerpf(c.b, 0.31, m), maxf(c.a, m))
		if bild == _bild:
			bild.set_pixel(x, y, c)
		else:
			bild.set_pixel(x, y, bild.get_pixel(x, y).blend(c))


func _kuehler(verdeckt: bool) -> void:
	var px := _px()
	var pl := Waermeleitpaste.PLATE
	if verdeckt:
		_rechteck(-pl, -pl, 2 * pl, 2 * pl, Color(0.8, 0.48, 0.24))
		for k in 9:
			_rechteck(-pl + 2.6, -pl + 3.5 + k * 4.6, 2 * pl - 5.2, 2.2, Color(0.78, 0.8, 0.82))
	else:
		_rechteck(-pl, -pl, 2 * pl, 2 * pl, Color(0.85, 0.54, 0.31, 0.1))
	_rechteck(-pl, -pl, 2 * pl, 2 * pl, C_KUPFER, false, 3.0)
	for k in 4:
		var s: Vector2 = Waermeleitpaste.SCHRAUBEN[k]
		var ecke := s.sign() * pl
		_feld.draw_line(Vector2(_P(s.x), _P(s.y)), Vector2(_P(ecke.x), _P(ecke.y)), Color(0.47, 0.51, 0.54, 0.9), 1.4 * px)
		var m := Vector2(_P(s.x), _P(s.y))
		var anteil: float = sim.n[k] / float(Waermeleitpaste.STUFEN)
		_feld.draw_circle(m, 2.3 * px, Color(0.56, 0.6, 0.62))
		_feld.draw_arc(m, 2.9 * px, -PI / 2, -PI / 2 + anteil * TAU, 32, Color(0.5, 0.83, 0.66) if anteil >= 1.0 else Color(0.94, 0.69, 0.49), 0.45 * px)
		var a: float = sim.n[k] * PI / 2 + 0.5
		for t in [a, a + PI / 2]:
			var d := Vector2(cos(t), sin(t)) * 1.5 * px
			_feld.draw_line(m - d, m + d, Color(0.16, 0.18, 0.2), 0.5 * px)
		_feld.draw_string(ThemeDB.fallback_font, m + Vector2(-20 - s.sign().x * 4.2 * px, 0.7 * px), str(k + 1), HORIZONTAL_ALIGNMENT_CENTER, 40, int(2.0 * px), Color.WHITE)


## Querschnitt durch die Mitte (y = 0), Höhe überhöht (Wurzelskala).
func _querschnitt() -> void:
	var N := Waermeleitpaste.N
	var o := FELD + 10.0
	var hh := STREIFEN - 10.0
	var y0 := o + hh * 0.62
	var K := (hh * 0.62 - 8.0) / 2.0
	var X := func(v: float) -> float: return _P(v)
	var Y := func(v: float) -> float: return y0 - sqrt(maxf(0.0, v)) * K
	_feld.draw_rect(Rect2(0, o, FELD, hh), Color(0.05, 0.12, 0.15))
	_feld.draw_rect(Rect2(_P(-22), o + hh * 0.86, 44 * _px(), hh * 0.08), Color(0.12, 0.37, 0.23))
	_feld.draw_rect(Rect2(_P(-20), y0, 40 * _px(), hh * 0.24), Color(0.72, 0.75, 0.77))
	var row := N / 2
	var pts := PackedVector2Array([Vector2(0, y0)])
	for x in N:
		var i := row * N + x
		var yy: float = Y.call(sim.h[i]) if Waermeleitpaste.IHS[i] else minf(o + hh * 0.86, Y.call(sim.h[i]) + hh * 0.24)
		if not Waermeleitpaste.IHS[i] and sim.h[i] < 0.002:
			yy = y0 if absf(Waermeleitpaste.mm(x)) <= 20.0 else o + hh * 0.86
		pts.append(Vector2(X.call(Waermeleitpaste.mm(x) - 0.5), yy))
		pts.append(Vector2(X.call(Waermeleitpaste.mm(x) + 0.5), yy))
	pts.append(Vector2(FELD, y0))
	for k in range(1, pts.size()):
		var a := pts[k - 1]
		var b := pts[k]
		if a.y < y0 - 0.5 or b.y < y0 - 0.5:
			_feld.draw_colored_polygon(PackedVector2Array([a, b, Vector2(b.x, y0), Vector2(a.x, y0)]), Color(0.8, 0.82, 0.84))
	if sim.aufgesetzt and schritt >= MONTIEREN and not abdruck:
		var unten := PackedVector2Array()
		for x in N:
			var i := row * N + x
			if Waermeleitpaste.PLT[i]:
				var gg: float = sim.g[i] if Waermeleitpaste.IHS[i] else sim.g[i] - 4.0
				unten.append(Vector2(X.call(Waermeleitpaste.mm(x)), Y.call(gg)))
		var poly := unten.duplicate()
		poly.append(Vector2(unten[unten.size() - 1].x, o))
		poly.append(Vector2(unten[0].x, o))
		_feld.draw_colored_polygon(poly, Color(0.85, 0.54, 0.31, 0.85))
	_feld.draw_string(ThemeDB.fallback_font, Vector2(8, o + hh - 6), "Querschnitt durch die Mitte · Höhe überhöht", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, C_TEXT_LEISE)
