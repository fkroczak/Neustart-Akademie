class_name Player
extends CharacterBody3D
## Egoperspektive: Bewegen, Umsehen, Anvisieren, Benutzen, Stecker halten.

const SPEED := 3.0
const REACH := 2.3
const HOLD_TIME := 4.0
const FOV_NORMAL := 72.0
const FOV_INSPECT := 32.0

var camera: Camera3D
var ray: RayCast3D
var held_plug = null
var target = null
var inspecting := false
var mouse_sens := 0.0025
var _pitch := 0.0
var _hold_target = null
var _hold_t := 0.0
var _hold_fired := false


func _ready() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.28
	cap.height = 1.75
	cs.shape = cap
	cs.position.y = 0.875
	add_child(cs)
	camera = Camera3D.new()
	camera.position.y = 1.65
	camera.fov = FOV_NORMAL
	camera.near = 0.02
	add_child(camera)
	camera.current = true
	ray = RayCast3D.new()
	ray.target_position = Vector3(0, 0, -REACH)
	camera.add_child(ray)
	ray.add_exception(self)


func _unhandled_input(e: InputEvent) -> void:
	if Game.hud.is_modal():
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-e.relative.x * mouse_sens)
		_pitch = clampf(_pitch - e.relative.y * mouse_sens, -1.45, 1.45)
		camera.rotation.x = _pitch
	elif e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		Game.hud.show_help(false)
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	var dir := Vector3.ZERO
	if not Game.hud.is_modal():
		var inp := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		dir = (transform.basis * Vector3(inp.x, 0, inp.y)).normalized()
	var spd := SPEED * (0.4 if inspecting else 1.0)
	velocity.x = dir.x * spd
	velocity.z = dir.z * spd
	move_and_slide()


func _process(delta: float) -> void:
	camera.fov = lerpf(camera.fov, FOV_INSPECT if inspecting else FOV_NORMAL, minf(1.0, delta * 10.0))
	var hud = Game.hud
	if hud.is_modal():
		hud.set_prompt("")
		return
	ray.force_raycast_update()
	var c = ray.get_collider()
	target = c if c is Interactable else null
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED

	# Interaktion (mit Halten-Unterstützung für die Power-Taste)
	if captured and Input.is_action_just_pressed("interact") and target:
		if target.supports_hold:
			_hold_target = target
			_hold_t = 0.0
			_hold_fired = false
		else:
			target.interact(self)
	if _hold_target:
		if Input.is_action_pressed("interact") and target == _hold_target:
			_hold_t += delta
			if _hold_t >= HOLD_TIME and not _hold_fired:
				_hold_fired = true
				_hold_target.hold_complete(self)
		else:
			if not _hold_fired:
				_hold_target.interact(self)
			_hold_target = null
	if captured and Input.is_action_just_pressed("alt") and target:
		target.interact_alt(self)
	if Input.is_action_just_pressed("drop") and held_plug:
		held_plug.go_rest()
		Game.msg("%s abgelegt." % held_plug.label_text)
		held_plug = null
	if Input.is_action_just_pressed("inspect"):
		inspecting = not inspecting
	if Input.is_action_just_pressed("ticket"):
		Game.fall.open_ticket()
	if Input.is_action_just_pressed("help"):
		hud.show_help(not hud.help_panel.visible)

	# Anzeige
	var prompt := ""
	if target:
		prompt = target.get_prompt(self)
	if _hold_target and not _hold_fired and _hold_t > 0.3:
		prompt = "Halten ... %.1f s / 4 s" % _hold_t
	if held_plug:
		prompt += ("\n" if prompt != "" else "") + "In der Hand: %s  ([Q] ablegen)" % held_plug.label_text
	hud.set_prompt(prompt)
	if inspecting:
		if target:
			if not target.inspected:
				target.inspected = true
				Game.add_time(5)
			hud.show_inspect(target.get_inspect_text())
		else:
			hud.show_inspect("Nahansicht – ziele auf ein Objekt.")
	else:
		hud.show_inspect("")
