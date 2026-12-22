class_name Port
extends Interactable
## Eine Buchse an einem Gerät. Lokale +Z-Achse zeigt aus dem Gerät heraus.
## Hervorhebung: 0 = aus, 1 = passt zum gehaltenen Stecker (grün), 2 = anvisiert (gelb).

const HL_TARGET := Color(0.2, 0.6, 1.0)
const HL_MATCH := Color(0.25, 1.0, 0.4, 0.75)

var port_type := ""      ## Steckertyp, der hineinpasst (z. B. "hdmi", "c13")
var label_text := ""
var short_label := ""    ## kurze Aufschrift neben der Buchse (z. B. "HDMI")
var device: Node = null
var video := false       ## liefert/empfängt Bildsignal
var info := ""
var plug = null          ## eingesteckter Plug oder null
var face_size := Vector2(0.015, 0.008)
var _hl: Node3D
var _hl_mode := -1
## Optionale Link-/Status-LED neben der Buchse.
var led: MeshInstance3D = null
var _led_on := false


func add_led(pos: Vector3, color := Color(0.2, 1.0, 0.3)) -> void:
	led = Build.led(self, pos, 0.0025)
	led.set_meta("color", color)


func set_led(on: bool) -> void:
	if led and on != _led_on:
		_led_on = on
		Build.set_led(led, on, led.get_meta("color"))


func _ready() -> void:
	add_to_group("ports")


## Baut die sichtbare Buchse: Metallkragen, dunkle Öffnung, Aufschrift, Hervorhebungsrahmen.
func build_face(size: Vector2, inner: Color, round := false, label_pos := Vector3.INF) -> void:
	face_size = size
	if Steckerform.buchse(self, port_type, inner):
		pass
	elif round:
		Build.cylinder(self, maxf(size.x, size.y) / 2 + 0.0015, 0.003, Vector3(0, 0, -0.0005), Color(0.7, 0.71, 0.72), true)
		Build.cylinder(self, maxf(size.x, size.y) / 2, 0.004, Vector3(0, 0, -0.0004), inner, true)
		if port_type == "klinke":
			# 3,5-mm-Öffnung im farbigen Ring
			Build.cylinder(self, 0.00175, 0.0044, Vector3(0, 0, -0.0003), Color(0.01, 0.01, 0.01), true)
	else:
		Build.box(self, Vector3(size.x + 0.002, size.y + 0.002, 0.003), Vector3(0, 0, -0.0005), Color(0.7, 0.71, 0.72))
		Build.box(self, Vector3(size.x, size.y, 0.004), Vector3(0, 0, -0.0004), inner)
	Build.collider(self, Vector3(size.x + 0.01, size.y + 0.01, 0.014))
	if short_label != "":
		var lp := label_pos if label_pos != Vector3.INF else Vector3(0, -size.y / 2 - 0.0058, 0.0012)
		Build.label(self, short_label, lp, 24, Color(0.95, 0.95, 0.95), 0.00028)
	_hl = Build.frame(self, size + Vector2(0.004, 0.004), 0.004, 0.0018)
	set_highlight(0)


func set_highlight(mode: int) -> void:
	if mode == _hl_mode or _hl == null:
		return
	_hl_mode = mode
	_hl.visible = mode > 0
	if mode > 0:
		Build.set_frame_material(_hl, Build.glow(HL_TARGET if mode == 2 else HL_MATCH))


func accepts(p) -> bool:
	return p.connector == port_type


func try_insert(p, full := true) -> bool:
	if plug != null:
		Game.msg("%s ist bereits belegt." % label_text)
		return false
	if not accepts(p):
		Game.msg("Passt nicht: %s lässt sich nicht in %s stecken." % [p.label_text, label_text])
		Game.add_time(5)
		return false
	p.insert_into(self, full)
	return true


func get_prompt(player) -> String:
	if plug:
		return plug.get_prompt(player)
	if player.held_plug:
		var ok: bool = accepts(player.held_plug)
		return "[E] %s einstecken in: %s%s" % [player.held_plug.label_text, label_text, "" if ok else "  (passt nicht!)"]
	# Geräte können freie Buchsen für Gegenstände ohne Kabel nutzen (z. B. Boot-Stick)
	if device and device.has_method("port_frei_prompt"):
		var t: String = device.port_frei_prompt(self)
		if t != "":
			return t
	return label_text + " (frei)"


func interact(player) -> void:
	if plug:
		plug.interact(player)
		return
	if player.held_plug == null:
		if device and device.has_method("port_frei_aktion") and device.port_frei_aktion(self):
			return
		Game.msg("%s – frei. Nimm zuerst einen passenden Stecker in die Hand." % label_text)
		return
	var p = player.held_plug
	if try_insert(p, true):
		player.held_plug = null


func interact_alt(player) -> void:
	if plug:
		plug.interact_alt(player)


func get_inspect_text() -> String:
	var t := label_text
	if info != "":
		t += "\n" + info
	if plug:
		t += "\n\nEingesteckt: " + plug.get_inspect_text()
	else:
		t += "\n\nZustand: frei"
	if Game.fall and Game.fall.has_method("port_gelesen"):
		Game.fall.port_gelesen(self)
	return t
