class_name PasswortPruefer
extends CanvasLayer
## Interaktive Praktikumsstation „Passwortrichtlinien": Für jede Zeile aus der Mappe entscheidet der
## Spieler, ob die Anmeldedaten gültig sind, und lässt prüfen. Regeln: Benutzername eindeutig,
## mindestens 8 Zeichen, Groß- und Kleinbuchstaben, mindestens eine Zahl und ein Sonderzeichen.
## Oberfläche über der Praktikumsmappe. Logik als static, damit sie headless prüfbar ist.

const C_OK := Color(0.5, 0.82, 0.45)
const C_NEIN := Color(0.9, 0.45, 0.4)

## Schon vergebene Benutzernamen (aus der Mappe).
const VORHANDEN := ["Dennis01", "Peter4421"]
## Zu beurteilende Anmeldedaten (aus der Mappe).
const EINTRAEGE := [
	{"user": "Stefan46", "pw": "Lock&678"},
	{"user": "Thomas88", "pw": "Protect!567"},
	{"user": "Dowg123", "pw": "Wind_74"},
	{"user": "Dennis01", "pw": "HiddenPwd12!"},
	{"user": "Marcel487", "pw": "passwort"},
]

var root: Control
var feedback: Label
var pruefen_btn: Button
## Zeilenindex -> {"gueltig": Button, "ungueltig": Button, "status": Label, "wahl": int(-1/0/1)}
var zeilen: Array = []
var beim_fertig: Callable = Callable()
var beim_schliessen: Callable = Callable()


## Prüft Anmeldedaten gegen die Richtlinien. Liefert {gueltig: bool, gruende: Array}.
static func pruefen_regeln(user: String, pw: String, vorhanden: Array) -> Dictionary:
	var gruende := []
	if user.strip_edges() in vorhanden:
		gruende.append("Benutzername schon vergeben")
	if pw.length() < 8:
		gruende.append("mindestens 8 Zeichen nötig")
	var hat_zahl := false
	var hat_sonder := false
	var hat_gross := false
	var hat_klein := false
	for c in pw:
		if c >= "0" and c <= "9":
			hat_zahl = true
		elif (c >= "a" and c <= "z"):
			hat_klein = true
		elif (c >= "A" and c <= "Z"):
			hat_gross = true
		else:
			hat_sonder = true
	if not hat_zahl:
		gruende.append("keine Zahl")
	if not hat_sonder:
		gruende.append("kein Sonderzeichen")
	if not (hat_gross and hat_klein):
		gruende.append("Groß- und Kleinbuchstaben nötig")
	return {"gueltig": gruende.is_empty(), "gruende": gruende}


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
	panel.offset_top = -340
	panel.offset_bottom = 340
	root.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	panel.add_child(v)
	_label("PASSWORTRICHTLINIEN", 30, v, Color(0.65, 0.85, 1.0))
	_label("Mindestens 8 Zeichen, Groß- und Kleinbuchstaben, eine Zahl und ein Sonderzeichen; Benutzername eindeutig. Entscheide je Zeile: gültig oder ungültig?", 15, v, HUD.C_MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label("Bereits vergeben: Dennis01, Peter4421", 14, v, Color(0.6, 0.72, 0.6))

	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	_label("Benutzer", 15, g, Color(1.0, 0.9, 0.55)).custom_minimum_size.x = 150
	_label("Passwort", 15, g, Color(1.0, 0.9, 0.55)).custom_minimum_size.x = 170
	_label("", 15, g).custom_minimum_size.x = 110
	_label("", 15, g).custom_minimum_size.x = 110
	_label("Ergebnis", 15, g, Color(1.0, 0.9, 0.55)).custom_minimum_size.x = 220
	for i in EINTRAEGE.size():
		var e: Dictionary = EINTRAEGE[i]
		_label(e["user"], 16, g)
		_label(e["pw"], 16, g)
		var bg := _button("Gültig", g)
		bg.custom_minimum_size = Vector2(110, 34)
		var bu := _button("Ungültig", g)
		bu.custom_minimum_size = Vector2(110, 34)
		var st := _label("", 15, g, HUD.C_MUTED)
		st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var zeile := {"gueltig": bg, "ungueltig": bu, "status": st, "wahl": -1}
		zeilen.append(zeile)
		bg.pressed.connect(_waehlen.bind(i, 1))
		bu.pressed.connect(_waehlen.bind(i, 0))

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


func _waehlen(i: int, wahl: int) -> void:
	var zeile: Dictionary = zeilen[i]
	zeile["wahl"] = wahl
	zeile["gueltig"].modulate = Color(0.6, 1.0, 0.6) if wahl == 1 else Color(1, 1, 1)
	zeile["ungueltig"].modulate = Color(1.0, 0.7, 0.6) if wahl == 0 else Color(1, 1, 1)
	zeile["status"].text = ""


func _pruefen() -> void:
	var alle_richtig := true
	for i in EINTRAEGE.size():
		var e: Dictionary = EINTRAEGE[i]
		var zeile: Dictionary = zeilen[i]
		var w := pruefen_regeln(e["user"], e["pw"], VORHANDEN)
		if zeile["wahl"] == -1:
			alle_richtig = false
			zeile["status"].text = "noch nicht entschieden"
			zeile["status"].add_theme_color_override("font_color", HUD.C_MUTED)
			continue
		var korrekt: bool = (zeile["wahl"] == 1) == w["gueltig"]
		if korrekt:
			var grund := "gültig" if w["gueltig"] else ("ungültig: " + ", ".join(w["gruende"]))
			zeile["status"].text = "richtig (%s)" % grund
			zeile["status"].add_theme_color_override("font_color", C_OK)
		else:
			alle_richtig = false
			zeile["status"].text = "falsch"
			zeile["status"].add_theme_color_override("font_color", C_NEIN)
	if alle_richtig:
		feedback.text = "Alles richtig beurteilt. Station abgeschlossen."
		feedback.add_theme_color_override("font_color", C_OK)
		pruefen_btn.disabled = true
		if beim_fertig.is_valid():
			beim_fertig.call()
	else:
		feedback.text = "Noch nicht alles richtig – sieh dir die falsch markierten Zeilen nochmal an."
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
