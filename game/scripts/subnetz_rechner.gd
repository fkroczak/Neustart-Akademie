class_name SubnetzRechner
extends CanvasLayer
## Interaktiver Subnetz-Rechner (Praktikumsstation „IP-Adressen und Subnetting"): zeigt nacheinander die
## Aufgaben aus Subnetz.AUFGABEN, der Spieler trägt Netzadresse, erste/letzte IP, Broadcast und Hostzahl ein
## und lässt prüfen. Nach allen Aufgaben wird die Station abgeschlossen (beim_fertig). Oberfläche über dem
## Hauptmenü/der Praktikumsmappe. Keine 3D-Koordinaten.

const C_OK := Color(0.5, 0.82, 0.45)
const C_NEIN := Color(0.9, 0.45, 0.4)

var root: Control
var titel_label: Label
var aufgabe_label: Label
var feedback: Label
var pruefen_btn: Button
var weiter_btn: Button
## Feldname -> {"edit": LineEdit, "status": Label}
var felder: Dictionary = {}
var index := 0
## Rückruf, wenn alle Aufgaben gelöst sind (die Station als erledigt markieren).
var beim_fertig: Callable = Callable()
## Rückruf beim Schließen (Oberfläche darunter wieder freigeben).
var beim_schliessen: Callable = Callable()

const FELDER := [
	["netz", "Netzadresse"],
	["erste", "Erste IP"],
	["letzte", "Letzte IP"],
	["broadcast", "Broadcast"],
	["hosts", "Anzahl Hosts"],
]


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
	panel.offset_left = -480
	panel.offset_right = 480
	panel.offset_top = -340
	panel.offset_bottom = 340
	root.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	titel_label = _label("SUBNETZ-RECHNER", 30, v, Color(0.65, 0.85, 1.0))
	_label("Trage Netzadresse, ersten und letzten Host, Broadcast und die Zahl der nutzbaren Hosts ein.", 15, v, HUD.C_MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label("Grundidee: IP UND Subnetzmaske ergibt die Netzadresse. Letzte Adresse = Broadcast. Nutzbare Hosts = 2 hoch Hostbits minus 2.", 14, v, Color(0.6, 0.72, 0.6)).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aufgabe_label = _label("", 20, v, Color(1.0, 0.9, 0.55))

	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 16)
	g.add_theme_constant_override("v_separation", 10)
	v.add_child(g)
	for f in FELDER:
		var l := _label(f[1], 17, g)
		l.custom_minimum_size.x = 160
		var e := LineEdit.new()
		e.add_theme_font_size_override("font_size", 17)
		e.custom_minimum_size = Vector2(260, 34)
		e.placeholder_text = "Zahl" if f[0] == "hosts" else "z. B. 192.168.0.0"
		g.add_child(e)
		var st := _label("", 16, g, HUD.C_MUTED)
		st.custom_minimum_size.x = 120
		felder[f[0]] = {"edit": e, "status": st}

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
	weiter_btn = _button("Weiter", unten)
	weiter_btn.custom_minimum_size = Vector2(150, 44)
	weiter_btn.disabled = true
	weiter_btn.pressed.connect(_weiter)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unten.add_child(sp)
	var z := _button("Schließen", unten)
	z.custom_minimum_size = Vector2(150, 44)
	z.pressed.connect(schliessen)

	_zeige_aufgabe()


func _zeige_aufgabe() -> void:
	var a: Dictionary = Subnetz.AUFGABEN[index]
	var l := Subnetz.loesung(a["ip"], a["praefix"])
	aufgabe_label.text = "Aufgabe %d von %d:  %s  /  Maske %s  (Präfix /%d)" % [
		index + 1, Subnetz.AUFGABEN.size(), a["ip"], l["maske"], a["praefix"]]
	for k in felder:
		felder[k]["edit"].text = ""
		felder[k]["edit"].editable = true
		felder[k]["status"].text = ""
	feedback.text = ""
	weiter_btn.disabled = true
	weiter_btn.text = "Fertig" if index == Subnetz.AUFGABEN.size() - 1 else "Weiter"


func _pruefen() -> void:
	var a: Dictionary = Subnetz.AUFGABEN[index]
	var eingaben := {}
	for k in felder:
		eingaben[k] = felder[k]["edit"].text
	var r := Subnetz.pruefen(a["ip"], a["praefix"], eingaben)
	for k in felder:
		var ok: bool = r[k]
		felder[k]["status"].text = "richtig" if ok else "falsch"
		felder[k]["status"].add_theme_color_override("font_color", C_OK if ok else C_NEIN)
	if r["alles"]:
		feedback.text = "Alles richtig."
		feedback.add_theme_color_override("font_color", C_OK)
		weiter_btn.disabled = false
		for k in felder:
			felder[k]["edit"].editable = false
	else:
		feedback.text = "Noch nicht alles richtig – die rot markierten Felder stimmen nicht."
		feedback.add_theme_color_override("font_color", C_NEIN)


func _weiter() -> void:
	if index >= Subnetz.AUFGABEN.size() - 1:
		if beim_fertig.is_valid():
			beim_fertig.call()
		feedback.text = "Station abgeschlossen. Gut gerechnet!"
		feedback.add_theme_color_override("font_color", C_OK)
		weiter_btn.disabled = true
		pruefen_btn.disabled = true
		return
	index += 1
	_zeige_aufgabe()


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
