class_name Plug
extends Interactable
## Ein Kabelende. Zustände: "rest" (liegt), "held" (in der Hand), "plugged" (steckt).
## Steckt ein Stecker, kann er fest sitzen (seated) oder nur lose/halb drin sein.
## Lokal: Kontaktspitze bei z = 0, Stecker erstreckt sich nach +Z (Kabelaustritt).

const LOOSE_GAP := 0.012   ## sichtbarer Spalt bei losem Stecker (1,2 cm)
const SILVER := Color(0.78, 0.79, 0.8)
const DARK := Color(0.07, 0.07, 0.075)

var cable = null
var connector := ""
var label_text := ""
var type_label := ""
var state := "rest"
var port = null
var seated := false
var rest_xform := Transform3D.IDENTITY
## Optional: Ablage relativ zu einem Knoten (Schublade, PC), damit der Stecker mitwandert.
var rest_node: Node3D = null
var _rest_local := Transform3D.IDENTITY
var plen := 0.04
var half_h := 0.005
## Wie tief der Stecker in der Buchse verschwindet (Metallkragen bzw. Steckerkörper).
var insert_depth := 0.0
var holder: Node3D = null
var _hl: MeshInstance3D


func _ready() -> void:
	add_to_group("plugs")


## Baut ein am Original orientiertes Steckermodell je Steckertyp.
func setup(c, conn: String, lbl: String, col: Color) -> void:
	cable = c
	connector = conn
	label_text = lbl
	display_name = lbl
	var spec := _spec(conn, col)
	type_label = spec["label"]
	var shell: Vector3 = spec["shell"]
	var body: Vector3 = spec["body"]
	var bcol: Color = spec["color"]
	if conn == "schuko":
		# runder Stecker mit zwei Stiften und Schutzkontakt-Mulden
		Build.cylinder(self, 0.018, 0.03, Vector3(0, 0, 0.015), bcol, true)
		for x in [-0.0095, 0.0095]:
			Build.cylinder(self, 0.0024, 0.019, Vector3(x, 0, -0.0095), SILVER, true)
		Build.box(self, Vector3(0.004, 0.036, 0.004), Vector3(0, 0, 0.002), SILVER)
		Build.box(self, Vector3(0.016, 0.03, 0.02), Vector3(0, 0, 0.038), bcol.lightened(0.05))
		plen = 0.048
		half_h = 0.018
	else:
		# Metallkragen (steckt in der Buchse) + Gehäuse
		if shell != Vector3.ZERO:
			var scol := SILVER
			if conn == "rj45":
				scol = Color(0.82, 0.86, 0.88)
			Build.box(self, shell, Vector3(0, 0, shell.z / 2), scol)
		Build.box(self, body, Vector3(0, 0, shell.z + body.z / 2), bcol)
		plen = shell.z + body.z
		half_h = body.y / 2
		insert_depth = shell.z if conn != "c13" else 0.012
		match conn:
			"dp":
				# Entriegelungstaste oben
				Build.box(self, Vector3(0.006, 0.0015, 0.008), Vector3(0, body.y / 2 + 0.0007, shell.z + 0.008), Color(0.35, 0.35, 0.38))
			"vga", "dvi":
				# Rändelschrauben links/rechts
				for x in [-body.x / 2 + 0.003, body.x / 2 - 0.003]:
					Build.cylinder(self, 0.0022, body.z + 0.012, Vector3(x, 0, shell.z + body.z / 2 - 0.006), SILVER, true)
			"rj45":
				# Rastnase oben (beim Ziehen drücken)
				Build.box(self, Vector3(0.006, 0.0015, 0.01), Vector3(0, shell.y / 2 + 0.0008, 0.006), Color(0.78, 0.82, 0.85))
			"usb_a":
				Build.box(self, Vector3(shell.x * 0.75, 0.0012, shell.z * 0.9), Vector3(0, 0.0007, shell.z / 2), Color(0.1, 0.1, 0.1))
			"c13":
				# drei Kontaktöffnungen auf der Stirnseite
				for p in [Vector3(-0.007, -0.003, -0.0002), Vector3(0.007, -0.003, -0.0002), Vector3(0, 0.004, -0.0002)]:
					Build.box(self, Vector3(0.003, 0.006, 0.001), p, Color(0.01, 0.01, 0.01))
	# Knickschutz am Kabelaustritt
	Build.box(self, Vector3(0.007, 0.006, 0.014), Vector3(0, 0, plen + 0.007), DARK)
	plen += 0.014
	# Aufschrift oben auf dem Stecker
	if type_label != "":
		var l := Build.label(self, type_label, Vector3(0, half_h + 0.0006, plen * 0.55), 32, Color(1, 1, 1), 0.00032)
		l.rotation_degrees.x = -90
		l.no_depth_test = false
	var w := maxf(body.x, 0.036 if conn == "schuko" else 0.0) + 0.006
	var h := half_h * 2 + 0.006
	Build.collider(self, Vector3(maxf(w, 0.026), maxf(h, 0.02), plen + 0.01), Vector3(0, 0, plen / 2))
	# Hervorhebung (halbtransparente Hülle)
	_hl = MeshInstance3D.new()
	var hb := BoxMesh.new()
	hb.size = Vector3(w + 0.004, h, plen + 0.004)
	_hl.mesh = hb
	_hl.position = Vector3(0, 0, plen / 2)
	_hl.material_override = Build.glow(Color(0.2, 0.6, 1.0, 0.35))
	_hl.visible = false
	add_child(_hl)


static func _spec(conn: String, col: Color) -> Dictionary:
	match conn:
		"hdmi":
			return {"shell": Vector3(0.014, 0.0045, 0.011), "body": Vector3(0.021, 0.009, 0.025), "color": col, "label": "HDMI"}
		"dp":
			return {"shell": Vector3(0.016, 0.005, 0.01), "body": Vector3(0.019, 0.009, 0.028), "color": col, "label": "DP"}
		"vga":
			return {"shell": Vector3(0.016, 0.0075, 0.007), "body": Vector3(0.033, 0.012, 0.02), "color": col, "label": "VGA"}
		"dvi":
			return {"shell": Vector3(0.025, 0.0085, 0.008), "body": Vector3(0.04, 0.013, 0.02), "color": col, "label": "DVI-D"}
		"usbc":
			return {"shell": Vector3(0.0084, 0.0026, 0.0065), "body": Vector3(0.012, 0.0065, 0.02), "color": col, "label": "C"}
		"usb_a":
			return {"shell": Vector3(0.012, 0.0045, 0.012), "body": Vector3(0.016, 0.0085, 0.022), "color": col, "label": "USB"}
		"c13":
			return {"shell": Vector3.ZERO, "body": Vector3(0.027, 0.02, 0.035), "color": col, "label": "C13"}
		"schuko":
			return {"shell": Vector3.ZERO, "body": Vector3(0.036, 0.036, 0.03), "color": col, "label": ""}
		"rj45":
			# 8P8C-Stecker: transparenter Körper (steckt in der Buchse) + Knickschutztülle
			return {"shell": Vector3(0.0117, 0.0075, 0.014), "body": Vector3(0.0125, 0.0095, 0.018), "color": col, "label": "LAN"}
	return {"shell": Vector3(0.01, 0.005, 0.01), "body": Vector3(0.015, 0.008, 0.02), "color": col, "label": conn}


## Ablageposition; hebt den Stecker so an, dass er auf der Fläche liegt.
func set_rest(x: Transform3D, node: Node3D = null) -> void:
	rest_xform = Transform3D(x.basis, x.origin + Vector3(0, half_h, 0))
	rest_node = node
	if node:
		_rest_local = node.global_transform.affine_inverse() * rest_xform


## Ablage in Koordinaten eines Knotens (z. B. lokal in einer Schublade).
func set_rest_local(node: Node3D, local: Transform3D) -> void:
	rest_node = node
	_rest_local = Transform3D(local.basis, local.origin + Vector3(0, half_h, 0))


func rest_global() -> Transform3D:
	if rest_node and is_instance_valid(rest_node):
		return rest_node.global_transform * _rest_local
	return rest_xform


func set_highlight(on: bool) -> void:
	if _hl and _hl.visible != on:
		_hl.visible = on


func cable_point() -> Vector3:
	return global_transform * Vector3(0, 0, plen)


func cable_dir() -> Vector3:
	if state == "held":
		return Vector3.DOWN   # Kabel hängt aus der Hand nach unten, nicht durchs Bild
	return global_transform.basis.z.normalized()


func center() -> Vector3:
	return global_transform * Vector3(0, 0, plen / 2)


func _process(_d: float) -> void:
	match state:
		"rest":
			global_transform = rest_global()
		"plugged":
			if port:
				var b: Basis = port.global_transform.basis.orthonormalized()
				var off := -insert_depth + (0.0 if seated else LOOSE_GAP)
				global_transform = Transform3D(b, port.global_position + b.z * off)
		"held":
			if holder:
				global_transform = holder.global_transform * Transform3D(Basis(Vector3.RIGHT, -0.6), Vector3(0.13, -0.11, -0.3))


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
	set_highlight(false)


func go_rest() -> void:
	state = "rest"
	holder = null
	collision_layer = 1
	global_transform = rest_global()


## Legt den Stecker an einem Punkt ab: senkrecht darunter auf Tisch, Tresen oder Boden,
## Kabelaustritt in Blickrichtung (yaw). Die alte Ablage (z. B. Tresen) gilt nicht mehr.
func ablegen_an(p: Vector3, yaw: float) -> void:
	var x := Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, Game.surface_height(p + Vector3(0, 0.1, 0)), p.z))
	set_rest(x)
	go_rest()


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
			return "%s in %s\n[E] herausziehen · [R] andrücken" % [label_text, port.label_text]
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
