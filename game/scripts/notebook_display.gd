class_name NotebookDisplay
extends Monitor
## Eingebautes 14"-Panel eines Notebooks (Kapitel 8) als Monitor ohne Fuß, Eingänge und Netzteil: Es hängt
## fest am eDP-Kabel des Mainboards und zeigt, was das Notebook gerade ausgibt (POST, UEFI, Fenster OS).
## Steht in Game.monitors, damit Fall1 Startzyklen „mit Bild“ zählt und man sich per [E] davorsetzen kann.
## Gebrochenes Panel: schwarzer Fleck, Sprünge und senkrechte Farblinien über dem Bild (set_bruch()).
## Koordinaten wie Monitor: Bild zeigt nach −Z, Bildmitte im Ursprung (kein Fuß, kein Abstand nach oben).

const VERSATZ := 0.0181     ## Abstand Bildebene – Ursprung des Körpers (wie Monitor)
const ABSTAND_NAH := 0.36   ## Kamera im Bildschirmmodus näher als am großen Monitor

var notebook = null          ## Notebook (OfficePC), dem das Panel gehört
var bruch := false
var _bruch_knoten: Node3D


func _ready() -> void:
	var body := Clickable.new()
	body.display_name = model_name
	add_child(body)
	Build.collider(body, Vector3(screen_size.x, screen_size.y, 0.004), Vector3(0, 0, -VERSATZ + 0.002))
	body.prompt_cb = func(_p): return "%s – [E] Bildschirm benutzen" % model_name
	body.on_interact = func(_p): Game.fall.on_monitor_click(self)
	body.inspect_cb = func(): return _inspect()
	_screen_mat = StandardMaterial3D.new()
	_screen_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var scr := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = screen_size
	scr.mesh = qm
	scr.material_override = _screen_mat
	scr.position = Vector3(0, 0, -VERSATZ)
	scr.rotation_degrees.y = 180
	body.add_child(scr)
	_screen_label = Build.label(body, "", Vector3(0, 0, -VERSATZ - 0.0006), 48, Color.WHITE, screen_size.x / 1100.0)
	_screen_label.rotation_degrees.y = 180
	_screen_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_screen_label.width = 1000.0
	_set_screen("off", "")


## Strom hat das Panel, solange das Notebook läuft und das eDP-Kabel steckt.
func has_power() -> bool:
	return notebook != null and notebook.state != OfficePC.S.OFF and notebook.panel_signal()


func has_cable() -> bool:
	return true


func refresh(pc) -> void:
	if not has_power():
		_set_screen("off", "")
		_bruch_zeigen(false)
		return
	_pc = notebook
	var st: String = notebook.screen_state()
	if st == "":
		st = "nosignal"
	artefakte = false
	unschaerfe = []
	_set_screen(st, "eDP")
	_bruch_zeigen(bruch)


func set_bruch(an: bool) -> void:
	bruch = an
	shown = "?"


func nativ() -> String:
	return "1920 × 1080"


func signal_text() -> String:
	return ""


## Kamera im Bildschirmmodus: dieselbe Blickachse wie beim großen Monitor, aber näher am kleinen Panel.
func bildschirm_pose() -> Array:
	var n: Vector3 = _screen_label.global_basis.z.normalized()
	var c: Vector3 = _screen_label.global_position
	return [c - n * (Bildschirmmodus.ABSTAND - ABSTAND_NAH), n]


func _inspect() -> String:
	var t := "%s\nIPS-Panel 1920 × 1080, entspiegelt, Anschluss eDP (embedded DisplayPort) über ein Flachkabel durch das Scharnier." % model_name
	if bruch:
		t += "\nSprung von links unten, schwarzer Fleck mit ausgelaufenen Flüssigkristallen, senkrechte Farblinien: Das Panel ist mechanisch gebrochen. Das lässt sich nicht reparieren, nur tauschen."
	t += "\nAnzeige: " + (status_text() if has_power() and status_text() != "" else "dunkel")
	if Game.fall and Game.fall.has_method("panel_angesehen"):
		Game.fall.panel_angesehen(bruch)
	return t


## Gebrochenes LCD: dunkler Fleck links unten, Sprünge, senkrechte Linien in Grundfarben.
func _bruch_zeigen(an: bool) -> void:
	if not an:
		if _bruch_knoten:
			_bruch_knoten.visible = false
		return
	if _bruch_knoten == null:
		_bruch_knoten = Node3D.new()
		_screen_label.get_parent().add_child(_bruch_knoten)
		var hx := screen_size.x / 2
		var hy := screen_size.y / 2
		# Lokal +X liegt aus Sicht des Betrachters links (Bild zeigt nach −Z)
		var fleck := _quad(Vector2(screen_size.x * 0.42, screen_size.y * 0.55), Vector3(hx * 0.55, -hy * 0.42, -VERSATZ - 0.0008), Color(0.02, 0.02, 0.03))
		fleck.rotation_degrees.z = 8
		_quad(Vector2(screen_size.x * 0.2, screen_size.y * 0.3), Vector3(hx * 0.2, -hy * 0.1, -VERSATZ - 0.0009), Color(0.06, 0.03, 0.08, 0.85))
		var rng := RandomNumberGenerator.new()
		rng.seed = 803
		var start := Vector2(hx * 0.92, -hy * 0.9)
		for i in 9:
			var w := deg_to_rad(rng.randf_range(10, 80))
			var l := rng.randf_range(0.05, 0.16)
			var mitte := start + Vector2(-cos(w), sin(w)) * l / 2
			var r := _quad(Vector2(l, 0.0009), Vector3(mitte.x, mitte.y, -VERSATZ - 0.001), Color(0.85, 0.88, 0.9, 0.8))
			r.rotation.z = -w
		var farben := [Color(1, 0.1, 0.1), Color(0.1, 1, 0.2), Color(0.2, 0.3, 1), Color(1, 1, 1)]
		for i in 7:
			var x := -hx + 0.03 + rng.randf() * (screen_size.x - 0.06)
			_quad(Vector2(0.0012, screen_size.y), Vector3(x, 0, -VERSATZ - 0.0011), farben[i % farben.size()])
	_bruch_knoten.visible = true


func _quad(groesse: Vector2, pos: Vector3, farbe: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = groesse
	mi.mesh = q
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = farbe
	if farbe.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = m
	mi.position = pos
	mi.rotation_degrees.y = 180
	_bruch_knoten.add_child(mi)
	return mi
