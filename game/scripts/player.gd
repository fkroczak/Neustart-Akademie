class_name Player
extends CharacterBody3D
## Egoperspektive: Bewegen, Umsehen, Anvisieren, Benutzen, Stecker halten.

const SPEED := 3.0
const REACH := 2.3
const HOLD_TIME := 4.0
const FOV_NORMAL := 72.0
const FOV_INSPECT := 32.0
## Augenhöhe stehend und in der Hocke (m)
const AUGE := 1.65
const AUGE_HOCKE := 1.05
## Zielhilfe: Ports/Stecker in diesem Abstand (m) zum Blickstrahl werden „eingefangen“.
const ASSIST_RADIUS := 0.035
const ASSIST_RADIUS_HELD := 0.05
## Physik-Layer für Ablageflächen, durch die man laufen kann (z. B. Hocker): nur für [Q]
const ABLAGE_LAYER := 2

var camera: Camera3D
var ray: RayCast3D
var held_plug = null
var target = null
var inspecting := false
## [C] Hinhocken: tiefer schauen, z. B. von vorn ins liegende Gehäuse oder unter die Werkbank
var hockt := false
var mouse_sens := 0.0025
var _pitch := 0.0
var _hold_target = null
var _hold_t := 0.0
var _hold_fired := false
var _focused = null


func _ready() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.28
	cap.height = 1.75
	cs.shape = cap
	cs.position.y = 0.875
	add_child(cs)
	camera = Camera3D.new()
	camera.position.y = AUGE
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
		rotate_y(-e.relative.x * mouse_sens * Einstellungen.maus)
		_pitch = clampf(_pitch - e.relative.y * mouse_sens * Einstellungen.maus, -1.45, 1.45)
		camera.rotation.x = _pitch
	elif e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		Game.hud.show_help(false)
		get_viewport().set_input_as_handled()
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode != KEY_ESCAPE \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		# Tasten wirken sofort, auch wenn die Maus gerade freigegeben ist (sonst ging der erste Druck verloren)
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	var dir := Vector3.ZERO
	if not Game.hud.is_modal():
		var inp := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		dir = (transform.basis * Vector3(inp.x, 0, inp.y)).normalized()
	var spd := SPEED * (0.4 if inspecting else 1.0) * (0.5 if hockt else 1.0)
	velocity.x = dir.x * spd
	velocity.z = dir.z * spd
	move_and_slide()


func _process(delta: float) -> void:
	if Feinarbeit.aktiv() == null:   # Feinarbeit setzt ihr eigenes Sichtfeld
		camera.fov = lerpf(camera.fov, FOV_INSPECT if inspecting else FOV_NORMAL, minf(1.0, delta * 10.0))
	# Im Bildschirmmodus ist die Kamera top_level und steht vor dem Monitor: Augenhöhe dann nicht nachführen
	if not camera.top_level:
		camera.position.y = lerpf(camera.position.y, AUGE_HOCKE if hockt else AUGE, minf(1.0, delta * 10.0))
	var hud = Game.hud
	if hud.is_modal():
		hud.set_prompt("")
		hud.set_hold(-1.0)
		hud.show_inspect("")
		target = null
		_update_highlights()
		return
	target = pick_target()
	_update_highlights()
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED

	# Interaktion (mit Halten-Unterstützung für die Power-Taste)
	if captured and Input.is_action_just_pressed("interact") and target:
		if target.supports_hold:
			_hold_target = target
			_hold_t = 0.0
			_hold_fired = false
		else:
			target.interact(self)
		Game.click()
		hud.flash_crosshair()
	if _hold_target:
		if Input.is_action_pressed("interact") and target == _hold_target:
			_hold_t += delta
			if _hold_t >= HOLD_TIME and not _hold_fired:
				_hold_fired = true
				_hold_target.hold_complete(self)
				Game.click()
				Game.hud.flash_crosshair()
		else:
			if not _hold_fired:
				_hold_target.interact(self)
				Game.click()
				Game.hud.flash_crosshair()
			_hold_target = null
	if captured and Input.is_action_just_pressed("alt") and target:
		target.interact_alt(self)
		Game.click()
		hud.flash_crosshair()
	if Input.is_action_just_pressed("fast"):
		Game.toggle_fast()
		Game.msg("Zeitraffer x%d – Spielzeit läuft schneller (z. B. beim Warten auf den Start)." % int(Game.FAST) if Game.speed > 1.0 else "Zeitraffer aus – Echtzeit.")
	if Input.is_action_just_pressed("tipp") and Game.fall:
		var tp: String = Game.fall.tipp()
		if tp != "":
			Game.msg("Tipp: " + tp)
	if Input.is_action_just_pressed("drop") and held_plug:
		held_plug.ablegen_an(_ablagepunkt(), rotation.y)
		Game.msg("%s abgelegt." % held_plug.label_text)
		held_plug = null
	if Input.is_action_just_pressed("legen") and target and Game.fall and Game.pc \
			and (target == Game.pc or Game.pc.is_ancestor_of(target)):
		Game.fall.pc_legen()
	if Input.is_action_just_pressed("hocken"):
		hockt = not hockt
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
		if not "[F]" in prompt:
			prompt += "\n[F] Nahansicht" + (" beenden" if inspecting else "")
	if held_plug:
		prompt += ("\n" if prompt != "" else "") + "In der Hand: %s · [Q] hier ablegen" % held_plug.label_text
	hud.set_prompt(prompt)
	var holding := _hold_target != null and not _hold_fired and _hold_t > 0.15
	hud.set_hold(_hold_t / HOLD_TIME if holding else -1.0)
	if inspecting:
		if target:
			if not target.inspected:
				target.inspected = true
				Game.add_time(5, "sicht")
			hud.show_inspect(target.get_inspect_text())
		else:
			hud.show_inspect("Nahansicht – ziele auf ein Objekt.")
	else:
		hud.show_inspect("")


## Wohin [Q] den gehaltenen Stecker legt: senkrecht unter der Stelle, auf die das Fadenkreuz
## zeigt (sonst ein Stück vor dir), auf die oberste echte Fläche (Tisch, Hocker, Boden).
## Gemessen wird mit Strahlen gegen die Kollisionen (Layer 1 + ABLAGE_LAYER), nicht nur über
## Game.surfaces, damit der Stecker nie durch einen Tisch oder Hocker fällt.
func _ablagepunkt() -> Vector3:
	var space := get_world_3d().direct_space_state
	var maske := 1 | ABLAGE_LAYER
	var von := camera.global_position
	var vorn := -camera.global_transform.basis.z.normalized()
	var q := PhysicsRayQueryParameters3D.create(von, von + vorn * REACH, maske, [get_rid()])
	var hit := space.intersect_ray(q)
	var p: Vector3
	if not hit.is_empty():
		# 2 cm vor dem Treffer zurück, damit senkrechte Flächen (Monitor, Wand) nicht treffen
		p = hit["position"] - vorn * 0.02
	else:
		p = von + Vector3(vorn.x, 0, vorn.z).normalized() * 0.45
	q = PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.05, 0), Vector3(p.x, -0.5, p.z), maske, [get_rid()])
	hit = space.intersect_ray(q)
	var y := 0.0
	if not hit.is_empty():
		y = hit["position"].y
	# Auflageflächen (z. B. ESD-Matte) liegen ein paar Millimeter über ihrem Kollider
	var flaeche := Game.surface_height(Vector3(p.x, y + 0.02, p.z))
	if flaeche > y and flaeche - y < 0.02:
		y = flaeche
	return Vector3(p.x, y, p.z)


# ---------------------------------------------------------------- Zielhilfe

## Ermittelt das anvisierte Objekt. Direkt getroffene Ports/Stecker gewinnen;
## sonst wird der nächstgelegene Port bzw. liegende Stecker nahe am Blickstrahl gewählt.
func pick_target():
	ray.force_raycast_update()
	var c = ray.get_collider()
	if c is Port or c is Plug:
		return c
	var hit_dist := INF
	if c:
		hit_dist = camera.global_position.distance_to(ray.get_collision_point())
	var a = _assist(c, hit_dist)
	if a:
		return a
	return c if c is Interactable else null


func _assist(hit, hit_dist: float):
	var origin := camera.global_position
	var fwd := -camera.global_transform.basis.z.normalized()
	var radius := ASSIST_RADIUS_HELD if held_plug else ASSIST_RADIUS
	var best = null
	var best_score := INF
	var cands: Array = get_tree().get_nodes_in_group("ports")
	for pl in get_tree().get_nodes_in_group("plugs"):
		if pl.state == "rest":
			cands.append(pl)
	for o in cands:
		var pos: Vector3 = o.center() if o is Plug else o.global_position
		var to := pos - origin
		var along := to.dot(fwd)
		if along < 0.05 or along > REACH:
			continue
		var perp := (to - fwd * along).length()
		if perp > radius:
			continue
		if o is Port:
			if o.device and o.device.get("carried"):
				continue
			# Buchsen auf der abgewandten Geräteseite nicht wählen
			if o.global_transform.basis.z.dot(-to.normalized()) < 0.05:
				continue
			if hit and along > hit_dist + 0.04 and not o.device.is_ancestor_of(hit):
				continue
		elif hit and along > hit_dist + 0.06:
			continue
		var score := perp
		if held_plug and o is Port and o.plug == null and o.accepts(held_plug):
			score *= 0.5
		if score < best_score:
			best_score = score
			best = o
	return best


func _update_highlights() -> void:
	# Blaue Umrandung für alles Anvisierte (Ports/Stecker haben eigene Markierung)
	var f = target if (target != null and not (target is Port) and not (target is Plug)) else null
	if f != _focused:
		if is_instance_valid(_focused):
			_focused.set_focus(false)
		_focused = f
		if f:
			f.set_focus(true)
	Game.hud.set_crosshair_active(target != null)
	var hl_plug = null
	if target is Plug:
		hl_plug = target
	elif target is Port and target.plug:
		hl_plug = target.plug
	for p in get_tree().get_nodes_in_group("ports"):
		var mode := 0
		if p == target and p.plug == null:
			mode = 2
		elif held_plug and p.plug == null and p.accepts(held_plug):
			mode = 1
		p.set_highlight(mode)
	for pl in get_tree().get_nodes_in_group("plugs"):
		pl.set_highlight(pl == hl_plug)
