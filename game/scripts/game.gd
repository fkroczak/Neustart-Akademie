extends Node
## Globaler Zugriffspunkt (Autoload "Game"): Referenzen auf Spielobjekte,
## Eingabebelegung und kleine Hilfsfunktionen.

## Gewählter Auftrag (Auftraege.KATALOG-id); leer = Hauptmenü zeigen
var auftrag := ""
## Gewählter Tagesauftrag (Tagesauftraege.fuer_tag()); gilt, wenn auftrag == "tag"
var tagesauftrag: Dictionary = {}
## Laufende Schicht im freien Spiel (FreiesSpiel); leer = kein freies Spiel
var frei: Dictionary = {}
var hud = null
var player = null
var pc = null
var fall = null
var strip = null          ## Stromquelle der aktuellen Werkbank (Kabelkanal)
var monitors: Array = []
var cables: Dictionary = {}
## Flächen, auf denen Kabel aufliegen: [Rect2 (x/z), Höhe]
var surfaces: Array = []
## Werkbänke (Workbench) und die, auf der der Kunden-PC steht
var benches: Array = []
var bench = null
## Netzwerksimulation (Netzwerk)
var net = null
var serverraum = null    ## Serverraum mit Rack 02 (Serverraum)
var shop = null          ## Werkstatt-PC mit Shop (WerkstattShop)
## Zeitraffer: Spielzeit und Gerätevorgänge laufen speed-fach (Bewegung bleibt normal).
const FAST := 10.0
var speed := 1.0
var _click: AudioStreamPlayer


func _ready() -> void:
	_key("move_forward", [KEY_W, KEY_UP])
	_key("move_back", [KEY_S, KEY_DOWN])
	_key("move_left", [KEY_A, KEY_LEFT])
	_key("move_right", [KEY_D, KEY_RIGHT])
	_key("interact", [KEY_E], MOUSE_BUTTON_LEFT)
	_key("alt", [KEY_R], MOUSE_BUTTON_RIGHT)
	_key("drop", [KEY_Q])
	_key("inspect", [KEY_F])
	_key("ticket", [KEY_N])
	_key("help", [KEY_H, KEY_F1])
	_key("tipp", [KEY_T])
	_key("legen", [KEY_L])
	_key("hocken", [KEY_C])
	_key("skillbaum", [KEY_K])
	# Zeitraffer auf der Taste mit der Aufschrift Z (logisch, damit QWERTZ und QWERTY passen)
	_key("fast", [KEY_Z], 0, true)
	Einstellungen.anwenden()
	_click = AudioStreamPlayer.new()
	_click.stream = BeepCodes.tone(0.025, 2400.0)
	_click.volume_db = -14
	add_child(_click)


func click() -> void:
	_click.play()


func toggle_fast() -> void:
	speed = FAST if speed == 1.0 else 1.0


func _key(action: String, keys: Array, mouse := 0, logisch := false) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		if logisch:
			ev.keycode = k
		else:
			ev.physical_keycode = k
		InputMap.action_add_event(action, ev)
	if mouse != 0:
		var mb := InputEventMouseButton.new()
		mb.button_index = mouse
		InputMap.action_add_event(action, mb)


func msg(t: String) -> void:
	print("[Info] ", t)
	if hud:
		hud.msg(t)


## Spielzeit für einen Handgriff. art = Arbeitsart („schrauben“, „messen“, „reinigen“, „sicht“,
## „fragen“, „ticket“, „tipp“, „netz“, „esd“): Gelernte Skills und gekaufte Werkzeuge verkürzen sie
## (Skills.zeit()). Ohne art zählt die Zeit unverändert.
func add_time(sec: float, art := "") -> void:
	if art != "":
		sec = Skills.zeit(art, sec)
	if fall:
		fall.add_time(sec)


func on_plug_changed(plug, inserted: bool) -> void:
	if fall:
		fall.on_plug_changed(plug, inserted)


## Höhe der Auflagefläche unter einem Punkt (Boden = 0).
func surface_height(p: Vector3) -> float:
	var h := 0.0
	for s in surfaces:
		var r: Rect2 = s[0]
		if r.has_point(Vector2(p.x, p.z)) and p.y > s[1] - 0.15:
			h = maxf(h, s[1])
	return h
