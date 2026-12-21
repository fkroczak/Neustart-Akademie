class_name Interactable
extends StaticBody3D
## Basisklasse für alles, was der Spieler anvisieren und benutzen kann.

var display_name := ""
## true = Taste gedrückt halten löst hold_complete() aus (z. B. Power-Taste 4 s).
var supports_hold := false
## Wurde schon einmal per Nahansicht inspiziert (kostet einmalig Zeit).
var inspected := false

const FOCUS_COLOR := Color(0.2, 0.6, 1.0)
var _focus: Node3D = null


## Blaue Kantenumrandung um alle sichtbaren Meshes des Objekts.
func set_focus(on: bool) -> void:
	if on == (_focus != null):
		return
	if not on:
		_focus.queue_free()
		_focus = null
		return
	var box := AABB()
	var first := true
	for c in get_children():
		if c is MeshInstance3D and c.visible and c.mesh:
			var a: AABB = c.transform * c.get_aabb()
			box = a if first else box.merge(a)
			first = false
	if first:
		return
	box = box.grow(0.003)
	_focus = Node3D.new()
	add_child(_focus)
	var t := clampf(box.size.length() * 0.008, 0.0012, 0.006)
	var m := Build.glow(FOCUS_COLOR, false)
	var lo := box.position
	var hi := box.end
	var sz := box.size
	for axis in 3:
		for i in 2:
			for j in 2:
				var c := Vector3.ZERO
				var s := Vector3(t, t, t)
				s[axis] = sz[axis] + t
				var o1 := (axis + 1) % 3
				var o2 := (axis + 2) % 3
				c[axis] = (lo[axis] + hi[axis]) / 2
				c[o1] = lo[o1] if i == 0 else hi[o1]
				c[o2] = lo[o2] if j == 0 else hi[o2]
				var mi := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = s
				mi.mesh = bm
				mi.material_override = m
				mi.position = c
				_focus.add_child(mi)


func get_prompt(_player) -> String:
	return display_name


func interact(_player) -> void:
	pass


func interact_alt(_player) -> void:
	pass


func hold_complete(_player) -> void:
	pass


func get_inspect_text() -> String:
	return display_name
