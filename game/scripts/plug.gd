class_name Plug
extends Interactable
## Ein Kabelende. Zustände: "rest" (liegt), "held" (in der Hand), "plugged" (steckt).
## Steckt ein Stecker, kann er fest sitzen (seated) oder nur lose/halb drin sein.

const LOOSE_GAP := 0.012   ## sichtbarer Spalt bei losem Stecker (1,2 cm)

var cable = null
var connector := ""
var label_text := ""
var state := "rest"
var port = null
var seated := false
var rest_xform := Transform3D.IDENTITY
var plen := 0.04
var holder: Node3D = null


func setup(c, conn: String, lbl: String, col: Color, size: Vector3) -> void:
	cable = c
	connector = conn
	label_text = lbl
	display_name = lbl
	plen = size.z
	Build.box(self, size, Vector3(0, 0, size.z / 2), col)
	# Knickschutz am Kabelaustritt
	Build.box(self, Vector3(size.x * 0.5, size.y * 0.6, 0.012), Vector3(0, 0, size.z + 0.006), col.darkened(0.25))
	Build.collider(self, Vector3(maxf(size.x, 0.02) + 0.01, maxf(size.y, 0.02) + 0.01, size.z + 0.012), Vector3(0, 0, size.z / 2))


func cable_point() -> Vector3:
	return global_transform * Vector3(0, 0, plen + 0.012)


func _process(_d: float) -> void:
	match state:
		"rest":
			global_transform = rest_xform
		"plugged":
			if port:
				var b: Basis = port.global_transform.basis.orthonormalized()
				global_transform = Transform3D(b, port.global_position + b.z * (0.0 if seated else LOOSE_GAP))
		"held":
			if holder:
				global_transform = holder.global_transform * Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(0.16, -0.13, -0.35))


func insert_into(p, full := true, silent := false) -> void:
	port = p
	p.plug = self
	state = "plugged"
	seated = full
	holder = null
	collision_layer = 1
	if not silent:
		Game.add_time(10)
		Game.on_plug_changed(self, true)


func pull_out(to_player) -> void:
	if port:
		port.plug = null
	var was = port
	port = null
	seated = false
	if was != null:
		Game.add_time(5)
		Game.on_plug_changed(self, false)
	if to_player:
		take(to_player)
	else:
		go_rest()


func take(player) -> void:
	state = "held"
	holder = player.camera
	player.held_plug = self
	collision_layer = 0


func go_rest() -> void:
	state = "rest"
	holder = null
	collision_layer = 1
	global_transform = rest_xform


func seat() -> void:
	if state != "plugged":
		return
	if seated:
		Game.msg("%s sitzt bereits fest." % label_text)
		Game.add_time(3)
		return
	seated = true
	Game.msg("Klick – %s sitzt jetzt fest in: %s." % [label_text, port.label_text])
	Game.add_time(5)
	Game.on_plug_changed(self, true)


func get_prompt(player) -> String:
	match state:
		"rest":
			if player.held_plug:
				return "%s – du hältst schon einen Stecker ([Q] ablegen)" % label_text
			return "[E] %s aufnehmen" % label_text
		"plugged":
			return "%s in %s – [E] herausziehen · [R] andrücken" % [label_text, port.label_text]
	return ""


func interact(player) -> void:
	match state:
		"rest":
			if player.held_plug:
				Game.msg("Du hältst bereits einen Stecker. [Q] legt ihn ab.")
				return
			take(player)
		"plugged":
			if player.held_plug:
				Game.msg("Erst den gehaltenen Stecker ablegen [Q] oder einstecken.")
				return
			pull_out(player)


func interact_alt(_player) -> void:
	seat()


func get_inspect_text() -> String:
	var t := label_text
	if state == "plugged":
		t += "\nSteckt in: " + port.label_text
		if seated:
			t += "\nSitz: bündig, fest eingesteckt."
		else:
			t += "\nSitz: NICHT vollständig eingesteckt – ca. 1 cm Spalt, der Stecker wackelt!"
	return t
