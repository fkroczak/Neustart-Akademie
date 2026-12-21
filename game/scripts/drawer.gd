class_name Drawer
extends Node3D
## Schublade eines Werkbankschranks. Lokal: Front bei z = 0, zeigt nach -Z; der Kasten reicht nach +Z.
## Ursprung = Mitte Unterkante der Front. [E] auf der Front öffnet/schließt (zieht nach -Z heraus).
## Inhalt wird mit add_item() als Kind des Kastens angelegt und fährt mit.

const OPEN_DIST := 0.38

var title := ""
var size := Vector3(0.5, 0.18, 0.55)
var is_open := false
var box: Node3D            ## bewegter Teil (Front + Kasten + Inhalt)
var color := Color(0.36, 0.38, 0.41)
var _closed_z := 0.0


func setup(title_: String, size_: Vector3, color_ := Color(0.36, 0.38, 0.41)) -> Drawer:
	title = title_
	size = size_
	color = color_
	return self


func _ready() -> void:
	box = Node3D.new()
	add_child(box)
	_closed_z = 0.0
	var grey := color
	var front := Clickable.new()
	front.display_name = "Schublade: " + title
	box.add_child(front)
	Build.box(front, Vector3(size.x - 0.006, size.y - 0.006, 0.018), Vector3(0, size.y / 2, 0.009), grey)
	# Griffleiste und Beschriftungsschild
	Build.box(front, Vector3(size.x * 0.6, 0.014, 0.02), Vector3(0, size.y - 0.03, -0.01), Color(0.7, 0.72, 0.74))
	Build.box(front, Vector3(0.12, 0.035, 0.002), Vector3(0, size.y / 2 - 0.02, -0.001), Color(0.95, 0.95, 0.9))
	var l := Build.label(front, title, Vector3(0, size.y / 2 - 0.02, -0.0025), 24, Color(0.1, 0.1, 0.1), 0.0004)
	l.rotation_degrees.y = 180
	Build.collider(front, Vector3(size.x - 0.006, size.y - 0.006, 0.03), Vector3(0, size.y / 2, 0.005))
	front.prompt_cb = func(_p): return "Schublade „%s“ – [E] %s" % [title, "schließen" if is_open else "öffnen"]
	front.on_interact = func(_p): toggle()
	front.inspect_cb = func(): return "Schublade „%s“%s" % [title, "" if is_open else " (geschlossen) – [E] öffnen, um den Inhalt zu sehen."]
	# Kasten (Boden + Seiten + Rückwand), oben offen
	var d := size.z
	var c := Color(0.3, 0.31, 0.33)
	Build.box(box, Vector3(size.x - 0.03, 0.006, d), Vector3(0, 0.02, 0.018 + d / 2), c)
	for x in [-(size.x - 0.03) / 2, (size.x - 0.03) / 2]:
		Build.box(box, Vector3(0.008, size.y - 0.04, d), Vector3(x, size.y / 2, 0.018 + d / 2), c)
	Build.box(box, Vector3(size.x - 0.03, size.y - 0.04, 0.008), Vector3(0, size.y / 2, 0.018 + d), c)
	# Schaumstoffeinlage
	Build.box(box, Vector3(size.x - 0.05, 0.008, d - 0.02), Vector3(0, 0.027, 0.018 + d / 2), Color(0.12, 0.13, 0.15))


func toggle() -> void:
	is_open = not is_open
	Game.add_time(2)
	var tw := create_tween()
	tw.tween_property(box, "position:z", _closed_z - (OPEN_DIST if is_open else 0.0), 0.25)


## Legt ein Teil in die Schublade. pos = lokal im Kasten (x quer, z in die Tiefe ab Front, y ab Einlage).
## on_take: optionales Callable(player) für [E] (z. B. Patchkabel entnehmen).
func add_item(name_: String, sz: Vector3, pos: Vector3, color: Color, info: String, on_take := Callable()) -> Clickable:
	var it := Clickable.new()
	it.display_name = name_
	it.position = Vector3(pos.x, 0.031 + pos.y, 0.018 + pos.z)
	box.add_child(it)
	Build.box(it, sz, Vector3(0, sz.y / 2, 0), color)
	Build.collider(it, sz + Vector3(0.01, 0.01, 0.01), Vector3(0, sz.y / 2, 0))
	it.inspect_text = name_ + "\n" + info
	if on_take.is_valid():
		it.prompt_cb = func(_p): return "%s – [E] entnehmen" % name_
		it.on_interact = on_take
	else:
		it.prompt_cb = func(_p): return "%s – [F] ansehen" % name_
		it.on_interact = func(_p): Game.msg("%s: wird in einem späteren Fall gebraucht." % name_)
	return it
