class_name Monitor
extends Node3D
## Monitor mit mehreren Eingängen (auf der Rückseite, +Z). Bildschirm zeigt nach -Z.
## Eigene Stromversorgung wird im Prototyp vorausgesetzt.

var model_name := "Monitor"
var screen_size := Vector2(0.5, 0.28)
var inputs: Array = []   ## [[typ, bezeichnung], ...]
var info := ""
var ports: Array = []
var shown := "?"
var _screen_mat: StandardMaterial3D
var _screen_label: Label3D


func setup(name_: String, size_: Vector2, inputs_: Array, info_: String) -> Monitor:
	model_name = name_
	screen_size = size_
	inputs = inputs_
	info = info_
	return self


func _ready() -> void:
	var dark := Color(0.08, 0.08, 0.09)
	Build.box(self, Vector3(0.24, 0.015, 0.16), Vector3(0, 0.0075, 0.02), dark)
	Build.box(self, Vector3(0.05, 0.2, 0.025), Vector3(0, 0.11, 0.05), dark)
	var cy := 0.2 + screen_size.y / 2
	var body := Clickable.new()
	body.display_name = model_name
	body.position = Vector3(0, cy, 0)
	add_child(body)
	var bs := Vector3(screen_size.x + 0.024, screen_size.y + 0.024, 0.035)
	Build.box(body, bs, Vector3.ZERO, dark)
	Build.collider(body, bs)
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
	scr.position = Vector3(0, 0, -0.0181)
	scr.rotation_degrees.y = 180
	body.add_child(scr)
	_screen_label = Build.label(body, "", Vector3(0, 0, -0.019), 48, Color.WHITE, screen_size.x / 1100.0)
	_screen_label.rotation_degrees.y = 180
	var brand := Build.label(body, model_name, Vector3(0, -screen_size.y / 2 - 0.007, -0.0181), 24, Color(0.6, 0.6, 0.62), 0.0004)
	brand.rotation_degrees.y = 180
	# Eingänge auf der Rückseite
	var n := inputs.size()
	for i in n:
		var inp: Array = inputs[i]
		var p := Port.new()
		p.port_type = inp[0]
		p.label_text = "%s: Eingang %s" % [model_name, inp[1]]
		p.display_name = p.label_text
		p.device = self
		p.video = true
		p.info = "Bildeingang. Der Monitor wählt den aktiven Eingang automatisch."
		p.position = Vector3((i - (n - 1) / 2.0) * 0.05, cy - screen_size.y / 2 + 0.035, 0.018)
		add_child(p)
		var sz := _port_size(inp[0])
		Build.box(p, Vector3(sz.x, sz.y, 0.004), Vector3(0, 0, -0.001), Color(0.02, 0.02, 0.02) if inp[0] != "vga" else Color(0.15, 0.25, 0.7))
		Build.collider(p, Vector3(sz.x + 0.008, sz.y + 0.008, 0.012))
		Build.label(p, str(inp[1]).split(" ")[0], Vector3(0, sz.y / 2 + 0.008, 0.001), 24, Color(0.8, 0.8, 0.8), 0.0004)
		ports.append(p)
	_set_screen("nocable", "")


func _port_size(t: String) -> Vector2:
	match t:
		"vga":
			return Vector2(0.031, 0.011)
		"dvi":
			return Vector2(0.037, 0.011)
		"hdmi":
			return Vector2(0.015, 0.0055)
		"dp":
			return Vector2(0.016, 0.0065)
		"usbc":
			return Vector2(0.009, 0.0035)
	return Vector2(0.015, 0.008)


func port_by_type(t: String) -> Port:
	for p in ports:
		if p.port_type == t:
			return p
	return null


## Liefert [Monitor-Port, Gegenstelle-Port] des ersten vollständig gesteckten Kabels.
func current_source() -> Variant:
	for p in ports:
		if p.plug != null and p.plug.seated:
			var o = p.plug.cable.other(p.plug)
			if o != null and o.state == "plugged" and o.seated:
				return [p, o.port]
	return null


func has_cable() -> bool:
	for p in ports:
		if p.plug != null:
			return true
	return false


func refresh(pc) -> void:
	var src = current_source()
	var st := "nocable"
	var inp := ""
	if has_cable():
		st = "nosignal"
	if src != null:
		inp = str(src[0].label_text).split("Eingang ")[1]
		if src[1].video and src[1].device == pc:
			var s: String = pc.screen_state()
			if s != "":
				st = s
	_set_screen(st, inp)


func shows_desktop() -> bool:
	return shown.begins_with("desktop")


func _set_screen(st: String, inp: String) -> void:
	var key := st + "|" + inp
	if key == shown:
		return
	shown = key
	var bg := Color(0.02, 0.02, 0.025)
	var txt := ""
	match st:
		"nocable":
			txt = "Kein Kabel angeschlossen"
		"nosignal":
			txt = "Kein Signal\nEingang: %s" % (inp if inp != "" else "Auto-Suche")
		"post":
			bg = Color(0, 0, 0)
			txt = "KRONWERK\n\n\nF2 = BIOS-Setup     F12 = Boot-Menü"
		"boot":
			bg = Color(0, 0, 0)
			txt = "Wird gestartet ..."
		"desktop":
			bg = Color(0.05, 0.35, 0.45)
			txt = "Fenster OS (fiktiv)\nAngemeldet: albers\n\n[ Start ]   Desktop bereit"
		"shutdown":
			bg = Color(0.05, 0.2, 0.45)
			txt = "Wird heruntergefahren ..."
	_screen_mat.albedo_color = bg
	_screen_label.text = txt
	_screen_label.modulate = Color(0.75, 0.75, 0.78) if st in ["nocable", "nosignal"] else Color.WHITE


func status_text() -> String:
	return _screen_label.text.replace("\n", " ")


func _inspect() -> String:
	var t := model_name + "\n" + info + "\nEingänge (Rückseite): "
	var names := []
	for i in inputs:
		names.append(i[1])
	t += ", ".join(names)
	t += "\nAnzeige: " + status_text()
	return t
