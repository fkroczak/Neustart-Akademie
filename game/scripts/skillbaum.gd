class_name Skillbaum
extends PanelContainer
## Skillbaum [K]: Stufe, Erfahrung, Ruf und die sechs Bäume aus Skills.KATALOG.
## Jeder Baum ist eine Spalte; ein Skill steht in der Zeile seiner Reihe und ist um seine Tiefe
## (Anzahl der Voraussetzungen) eingerückt, Linien verbinden ihn mit der Voraussetzung.
## Klick wählt einen Skill, „Lernen“ gibt einen Skillpunkt aus. Im Spiel über der HUD, im
## Hauptmenü über dem Menü. Bildschirmkoordinaten auf der HUD-Basis 1600 × 900.

signal geschlossen

const BREITE := 1460.0
const SPALTE := 226.0
const KNOTEN_H := 112.0
const ABSTAND := 122.0
const EINRUECKEN := 20.0
const C_GELERNT := Color(0.2, 0.55, 0.32)
const C_LERNBAR := Color(0.2, 0.42, 0.7)
const C_GESPERRT := Color(0.17, 0.2, 0.25)

var knoepfe: Dictionary = {}   ## Skill-id -> Button (für Tests)
var gewaehlt := ""
var lernen_knopf: Button
var _kopf: Label
var _xp_balken: ProgressBar
var _xp_text: Label
var _sterne: SterneAnzeige
var _ruf_text: Label
var _detail: Label
var _spalten: Array = []


func _ready() -> void:
	var sb := HUD._sb(HUD.C_BG, Color(0.3, 0.5, 0.75, 0.9), 10, 20)
	sb.border_width_top = 4
	sb.border_color = HUD.C_ACCENT
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 12
	add_theme_stylebox_override("panel", sb)
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -BREITE / 2
	offset_right = BREITE / 2
	offset_top = -410
	offset_bottom = 410
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	add_child(v)
	# Kopf: Stufe und XP links, Ruf rechts
	var kopf := HBoxContainer.new()
	kopf.add_theme_constant_override("separation", 18)
	v.add_child(kopf)
	var links := VBoxContainer.new()
	links.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(links)
	_kopf = _label("", 24, links, Color(0.65, 0.85, 1.0))
	var xpz := HBoxContainer.new()
	xpz.add_theme_constant_override("separation", 12)
	links.add_child(xpz)
	_xp_balken = ProgressBar.new()
	_xp_balken.custom_minimum_size = Vector2(300, 18)
	_xp_balken.show_percentage = false
	_xp_balken.add_theme_stylebox_override("background", HUD._sb(Color(0.14, 0.17, 0.22), Color(0, 0, 0, 0), 4, 0))
	_xp_balken.add_theme_stylebox_override("fill", HUD._sb(Color(0.35, 0.65, 1.0), Color(0, 0, 0, 0), 4, 0))
	_xp_balken.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	xpz.add_child(_xp_balken)
	_xp_text = _label("", 16, xpz, HUD.C_MUTED)
	var rechts := VBoxContainer.new()
	kopf.add_child(rechts)
	var rz := HBoxContainer.new()
	rz.add_theme_constant_override("separation", 10)
	rechts.add_child(rz)
	_label("Ruf", 20, rz, HUD.C_TEXT)
	_sterne = SterneAnzeige.new(0.0, 26)
	_sterne.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rz.add_child(_sterne)
	_ruf_text = _label("", 15, rechts, HUD.C_MUTED)
	_ruf_text.custom_minimum_size.x = 620
	_ruf_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Bäume
	var baeume := HBoxContainer.new()
	baeume.add_theme_constant_override("separation", 10)
	v.add_child(baeume)
	for b in Skills.BAEUME:
		var sp := _Spalte.new()
		sp.custom_minimum_size = Vector2(SPALTE, 36 + 5 * ABSTAND)
		baeume.add_child(sp)
		_spalten.append(sp)
		var t := _label(Skills.BAUM_NAMEN[b], 18, sp, Color(1.0, 0.9, 0.55))
		t.position = Vector2(4, 0)
		for s in Skills.baum(b):
			var k := Button.new()
			k.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			k.alignment = HORIZONTAL_ALIGNMENT_LEFT
			k.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			k.add_theme_font_size_override("font_size", 13)
			k.clip_text = true
			var tiefe := _tiefe(s["id"])
			k.position = Vector2(tiefe * EINRUECKEN, 36 + int(s["reihe"]) * ABSTAND)
			k.size = Vector2(SPALTE - tiefe * EINRUECKEN, KNOTEN_H)
			k.pressed.connect(waehlen.bind(s["id"]))
			sp.add_child(k)
			knoepfe[s["id"]] = k
			if s.has("vor"):
				sp.linien.append([s["vor"], s["id"]])
		sp.knoepfe = knoepfe
	# Fuß: gewählter Skill mit Lernen-Knopf, Schließen
	var fuss := HBoxContainer.new()
	fuss.add_theme_constant_override("separation", 14)
	v.add_child(fuss)
	_detail = _label("", 16, fuss, HUD.C_TEXT)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail.custom_minimum_size.y = 52
	lernen_knopf = _button("Lernen (1 Skillpunkt)", fuss)
	lernen_knopf.pressed.connect(func(): lernen(gewaehlt))
	var zu := _button("Schließen [K]", fuss)
	zu.pressed.connect(schliessen)
	aktualisieren()


## Tiefe im Baum: Zahl der Voraussetzungen bis zum Einstieg.
static func _tiefe(id: String) -> int:
	var t := 0
	var s := Skills.daten(id)
	while s.has("vor"):
		t += 1
		s = Skills.daten(s["vor"])
	return t


func aktualisieren() -> void:
	var st := Skills.stufe()
	var frei := Skills.punkte_frei()
	_kopf.text = "Skillbaum  ·  Stufe %d  ·  %s" % [st, ("%d Skillpunkt%s frei" % [frei, "" if frei == 1 else "e"]) if frei > 0 else "kein Skillpunkt frei"]
	var von := Skills.xp_bis(st)
	var bis := Skills.xp_bis(st + 1)
	_xp_balken.max_value = bis - von
	_xp_balken.value = Skills.xp() - von
	_xp_text.text = "%d / %d XP bis Stufe %d" % [Skills.xp() - von, bis - von, st + 1]
	_sterne.wert = Ruf.sterne()
	var stufe: Dictionary = Ruf.STUFEN[Ruf.kundenstufe()]
	var naechste := "" if Ruf.kundenstufe() >= Ruf.STUFEN.size() - 1 else ". Ab %d Sternen: %s" % [Ruf.STUFEN[Ruf.kundenstufe() + 1]["sterne"], Ruf.STUFEN[Ruf.kundenstufe() + 1]["name"]]
	_ruf_text.text = "%s (%d Punkte). Es kommen bis zu: %s%s" % [Ruf.text(), Ruf.punkte(), stufe["name"], naechste]
	for id in knoepfe:
		var s := Skills.daten(id)
		var k: Button = knoepfe[id]
		var sperre := Skills.sperre(id)
		var stand := "gelernt" if Skills.hat(id) else ("lernbar" if sperre == "" else ("ab Stufe %d" % s["stufe"] if Skills.stufe() < int(s["stufe"]) else "gesperrt"))
		k.text = "%s  (%s)\n%s" % [s["name"], stand, s["text"]]
		var farbe := C_GELERNT if Skills.hat(id) else (C_LERNBAR if sperre == "" else C_GESPERRT)
		var rand := Color(1, 1, 1, 0.9) if id == gewaehlt else Color(0.45, 0.6, 0.8, 0.5)
		for zustand in ["normal", "hover", "pressed", "focus"]:
			var box := HUD._sb(farbe.lightened(0.12) if zustand == "hover" else farbe, rand, 8, 8)
			box.set_border_width_all(2 if id == gewaehlt else 1)
			k.add_theme_stylebox_override(zustand, box)
		k.add_theme_color_override("font_color", HUD.C_TEXT if sperre == "" or Skills.hat(id) else HUD.C_MUTED)
		k.add_theme_color_override("font_hover_color", HUD.C_TEXT)
	for sp in _spalten:
		sp.queue_redraw()
	if gewaehlt == "":
		_detail.text = "Skillpunkte gibt es mit jeder neuen Stufe. Wähle einen Skill, um ihn zu lernen."
		lernen_knopf.disabled = true
	else:
		var s := Skills.daten(gewaehlt)
		var sperre := Skills.sperre(gewaehlt)
		_detail.text = "%s (%s, ab Stufe %d): %s%s" % [s["name"], Skills.BAUM_NAMEN[s["baum"]], s["stufe"], s["text"],
			"" if sperre == "" else "  –  " + sperre]
		lernen_knopf.disabled = sperre != ""


func waehlen(id: String) -> void:
	gewaehlt = id
	aktualisieren()


## Skill lernen; Rückgabe "" bei Erfolg, sonst der Grund.
func lernen(id: String) -> String:
	var g := Skills.lernen(id)
	if g == "":
		Game.msg("Skill gelernt: %s – %s" % [Skills.daten(id)["name"], Skills.daten(id)["text"]])
		if Game.fall:
			Game.fall.log_event("Skill gelernt: %s" % Skills.daten(id)["name"])
	else:
		Game.msg(g)
	aktualisieren()
	return g


func oeffnen() -> void:
	gewaehlt = ""
	aktualisieren()
	visible = true


func schliessen() -> void:
	visible = false
	geschlossen.emit()


func _label(text: String, groesse: int, parent: Node, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _button(text: String, parent: Node) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 17)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(b)
	return b


## Spalte eines Baums: zeichnet die Verbindungslinien hinter den Knöpfen.
class _Spalte:
	extends Control
	var linien: Array = []
	var knoepfe: Dictionary = {}

	func _draw() -> void:
		for l in linien:
			var a: Button = knoepfe.get(l[0])
			var b: Button = knoepfe.get(l[1])
			if a == null or b == null:
				continue
			var farbe := Color(0.35, 0.75, 0.45) if Skills.hat(l[1]) else Color(0.4, 0.5, 0.62)
			var x := a.position.x + 8
			var y0 := a.position.y + a.size.y
			var y1 := b.position.y + 18
			draw_line(Vector2(x, y0), Vector2(x, y1), farbe, 3)
			draw_line(Vector2(x, y1), Vector2(b.position.x, y1), farbe, 3)
