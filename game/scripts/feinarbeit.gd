class_name Feinarbeit
extends Control
## Feinarbeit-Ansicht: Kamera fährt dicht an ein kleines Bauteil (z. B. LSA-Datendose), der Mauszeiger
## wird frei, Linksklick benutzt das Teil unter dem Zeiger mit dem gewählten Werkzeug, Rechtsklick ist
## die zweite Aktion. Werkzeuge über die Leiste unten oder die Tasten 1 … 9, [Esc] verlässt die Ansicht.
## Die Zielteile sind Clickables auf der Kollisionsebene FEIN_LAYER: Der Spieler-Strahl (Ebene 1) sieht sie
## im normalen Spiel nicht, nur der Mausstrahl dieser Ansicht.
## Das Ziel (Node3D) liefert: fein_pose() -> [Kameraposition, Blickpunkt] (global), fein_werkzeuge() ->
## [{id, name}], fein_titel(), fein_status() (Arbeitsschritte, eine Zeile je Schritt) und optional
## fein_verlassen() und fein_fov() (Bildwinkel, sonst FOV). Basis 1600 × 900 (stretch canvas_items).

const FEIN_LAYER := 16        ## Kollisionsebene 5: nur für den Mausstrahl der Feinarbeit
const FOV := 30.0
const REICHWEITE := 0.6

var ziel: Node3D
var werkzeug := ""
var hover: Interactable = null

var _kamera_alt: Transform3D
var _fov_alt := 75.0
var _near_alt := 0.02
var _titel: Label
var _status: Label
var _prompt: Label
var _leiste: HBoxContainer
var _knoepfe: Dictionary = {}
var _maus := Vector2(-1, -1)
var _leiste_ids := ""


## Ansicht für ein Ziel öffnen. Liefert die Ansicht (für Tests).
static func oeffnen(z: Node3D) -> Feinarbeit:
	var f := Feinarbeit.new()
	f.ziel = z
	var ebene := CanvasLayer.new()
	ebene.layer = 20
	Game.hud.add_child(ebene)
	f.theme = Game.hud.root.theme
	ebene.add_child(f)
	Game.hud.minispiel = f
	Game.hud._update_mouse()
	return f


## Offene Feinarbeit-Ansicht oder null.
static func aktiv() -> Feinarbeit:
	if Game.hud and Game.hud.minispiel is Feinarbeit:
		return Game.hud.minispiel
	return null


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	var cam: Camera3D = Game.player.camera
	_kamera_alt = cam.transform
	_fov_alt = cam.fov
	_near_alt = cam.near
	var pose: Array = ziel.fein_pose()
	cam.top_level = true
	cam.global_position = pose[0]
	cam.look_at(pose[1], Vector3.UP)
	cam.fov = ziel.fein_fov() if ziel.has_method("fein_fov") else FOV
	cam.near = 0.005
	Game.hud.crosshair.visible = false
	_aufbauen()
	var w: Array = ziel.fein_werkzeuge()
	if not w.is_empty():
		werkzeug_waehlen(str(w[0]["id"]))
	aktualisieren()


func _exit_tree() -> void:
	if Game.hud and Game.hud.minispiel == self:
		Game.hud.minispiel = null
		Game.hud._update_mouse()


## Ansicht schließen, Kamera zurück zum Spieler.
func schliessen() -> void:
	_fokus(null)
	var cam: Camera3D = Game.player.camera
	cam.top_level = false
	cam.transform = _kamera_alt
	cam.fov = _fov_alt
	cam.near = _near_alt
	Game.hud.crosshair.visible = true
	if ziel.has_method("fein_verlassen"):
		ziel.fein_verlassen()
	if Game.hud.minispiel == self:
		Game.hud.minispiel = null
		Game.hud._update_mouse()
	get_parent().queue_free()


func werkzeug_waehlen(id: String) -> void:
	werkzeug = id
	for k in _knoepfe:
		_knoepfe[k].button_pressed = k == id
	aktualisieren()


## Teil unter einem Bildschirmpunkt (Basis-Koordinaten des Viewports) oder null.
func teil_bei(pos: Vector2) -> Interactable:
	var cam: Camera3D = Game.player.camera
	var von := cam.project_ray_origin(pos)
	var q := PhysicsRayQueryParameters3D.create(von, von + cam.project_ray_normal(pos) * REICHWEITE, FEIN_LAYER)
	q.collide_with_areas = false
	var hit := cam.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty() or not hit["collider"] is Interactable:
		return null
	return hit["collider"]


## Teil benutzen wie ein Mausklick: links = [E], rechts = [R].
func klick(teil: Interactable, rechts := false) -> void:
	if teil == null:
		return
	if rechts:
		teil.interact_alt(Game.player)
	else:
		teil.interact(Game.player)
	aktualisieren()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_maus = e.position   # Vollbild-Control: lokal = Viewport
		_fokus(teil_bei(_maus))
		aktualisieren()
	elif e is InputEventMouseButton and e.pressed:
		_maus = e.position   # Vollbild-Control: lokal = Viewport
		var t := teil_bei(_maus)
		if e.button_index == MOUSE_BUTTON_LEFT:
			klick(t)
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			klick(t, true)
		_fokus(teil_bei(_maus))
		aktualisieren()


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel"):
		schliessen()
		get_viewport().set_input_as_handled()
	elif e is InputEventKey and e.pressed and not e.echo:
		var n: int = e.physical_keycode - KEY_1
		var w: Array = ziel.fein_werkzeuge()
		if n >= 0 and n < w.size():
			werkzeug_waehlen(str(w[n]["id"]))
			get_viewport().set_input_as_handled()


func _fokus(t: Interactable) -> void:
	if t == hover:
		return
	if hover != null and is_instance_valid(hover):
		_markieren(hover, false)
	hover = t
	if hover != null:
		_markieren(hover, true)


## Kleine Teile tragen eine eigene Hervorhebung (Meta "hl"), sonst die Kantenumrandung.
func _markieren(t: Interactable, an: bool) -> void:
	if t.has_meta("hl"):
		(t.get_meta("hl") as Node3D).visible = an
	else:
		t.set_focus(an)


## Texte neu setzen (Status, Prompt am Zeiger).
func aktualisieren() -> void:
	if _status == null:
		return
	if _ids() != _leiste_ids:
		_leiste_fuellen()
		var da := false
		for w in ziel.fein_werkzeuge():
			da = da or str(w["id"]) == werkzeug
		if not da:
			werkzeug = str(ziel.fein_werkzeuge()[0]["id"]) if not ziel.fein_werkzeuge().is_empty() else ""
	_titel.text = ziel.fein_titel()
	_status.text = ziel.fein_status()
	if hover != null and is_instance_valid(hover):
		_prompt.text = hover.get_prompt(Game.player).replace("[E]", "[Linksklick]").replace("[R]", "[Rechtsklick]")
		_prompt.visible = true
		_prompt.reset_size()
		_prompt.position = (_maus + Vector2(22, 14)).clamp(Vector2.ZERO, size - _prompt.size - Vector2(8, 8))
	else:
		_prompt.visible = false


func _aufbauen() -> void:
	var kasten := PanelContainer.new()
	kasten.position = Vector2(24, 100)
	kasten.custom_minimum_size = Vector2(430, 0)
	kasten.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kasten)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	kasten.add_child(vb)
	_titel = _text(22)
	vb.add_child(_titel)
	_status = _text(17, Color(0.82, 0.88, 0.9))
	vb.add_child(_status)
	var esc := _text(15, Color(0.6, 0.66, 0.7))
	esc.text = "Linksklick benutzen · Rechtsklick zweite Aktion · [1]–[9] Werkzeug · [Esc] zurück"
	vb.add_child(esc)

	_leiste = HBoxContainer.new()
	_leiste.anchor_left = 0.5
	_leiste.anchor_right = 0.5
	_leiste.offset_top = 92
	_leiste.offset_bottom = 144
	_leiste.offset_left = 100   # rechts neben dem Statuskasten
	_leiste.offset_right = 100
	_leiste.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_leiste.add_theme_constant_override("separation", 8)
	add_child(_leiste)
	_leiste_fuellen()

	_prompt = _text(17)
	_prompt.autowrap_mode = TextServer.AUTOWRAP_OFF
	_prompt.add_theme_color_override("font_outline_color", Color.BLACK)
	_prompt.add_theme_constant_override("outline_size", 6)
	_prompt.visible = false
	add_child(_prompt)


## Werkzeugleiste aus fein_werkzeuge() aufbauen; aktualisieren() baut sie neu, wenn sich die Auswahl ändert
## (z. B. ein Ersatzteil aus dem Karton kommt dazu).
func _leiste_fuellen() -> void:
	for c in _leiste.get_children():
		_leiste.remove_child(c)
		c.queue_free()
	_knoepfe.clear()
	_leiste_ids = _ids()
	var i := 1
	for w in ziel.fein_werkzeuge():
		var b := Button.new()
		b.toggle_mode = true
		b.text = "%d  %s" % [i, w["name"]]
		b.custom_minimum_size = Vector2(128, 52)
		b.add_theme_font_size_override("font_size", 17)
		b.focus_mode = Control.FOCUS_NONE
		var id: String = w["id"]
		b.pressed.connect(func(): werkzeug_waehlen(id))
		_leiste.add_child(b)
		_knoepfe[id] = b
		i += 1
	var zur := Button.new()
	zur.text = "Zurück [Esc]"
	zur.custom_minimum_size = Vector2(128, 52)
	zur.add_theme_font_size_override("font_size", 17)
	zur.focus_mode = Control.FOCUS_NONE
	zur.pressed.connect(schliessen)
	_leiste.add_child(zur)
	for k in _knoepfe:
		_knoepfe[k].button_pressed = k == werkzeug


func _ids() -> String:
	var l: Array = []
	for w in ziel.fein_werkzeuge():
		l.append("%s=%s" % [w["id"], w["name"]])
	return ",".join(l)


func _text(groesse: int, farbe := Color.WHITE) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
