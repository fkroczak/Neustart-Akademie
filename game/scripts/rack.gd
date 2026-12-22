class_name ServerRack
extends Node3D
## 19-Zoll-Serverschrank (24 HE) mit Patchpanel, Switch, Firewall, Server und USV.
## Lokal: Front zeigt nach -Z, Ursprung = Bodenmitte. 1 HE = 44,45 mm, Geräte an den Profilschienen bei z = -0,25.
## Patchpanel-Ports 1–12 sind fest auf die Netzwerkdosen der Werkbänke verlegt (WB1-1 … WB3-4).

const W := 0.6
const D := 0.6
const H := 1.2
const HE := 0.04445
const RAIL_Z := -0.25
const PANEL_W := 0.4826        ## 19 Zoll
const PORT_PITCH := 0.0174

var panel: Array = []          ## Patchpanel-Ports 1–24 (Index 0 = Port 1)
var switch_ports: Array = []   ## Switch-Ports 1–24
var fw_lan: Port
var fw_wan: Port
var server_box: Clickable          ## Gehäuse des RS-220 (bewegt sich auf den Teleskopschienen, ServerHw)
var server_body: MeshInstance3D
var server_led: MeshInstance3D
var ups_box: Clickable             ## Front der USV (Auftrag 7.7: UsvBatterie)
var ups_anzeige: Label3D
var ups_led: MeshInstance3D
var _spawned := 0


## Unterkante einer Höheneinheit (1 = unten).
static func he_y(u: int) -> float:
	return 0.1 + (u - 1) * HE


## Liefert das VLAN eines Switch-Ports: [VLAN-ID, Name]. Port 24 ist der Trunk zur Firewall.
static func vlan_of(sw_port: int) -> Array:
	if sw_port <= 16:
		return [20, "Werkstatt"]
	if sw_port <= 22:
		return [30, "Gäste"]
	if sw_port == 23:
		return [99, "Management"]
	return [0, "Trunk (Uplink Firewall)"]


func _ready() -> void:
	_frame()
	_patch_panel(24)
	_brush(23)
	_switch(22)
	_brush(21)
	_firewall(18)
	_server(14)
	_ups(2)
	_cabling()
	var r := Rect2(global_position.x - W / 2, global_position.z - D / 2, W, D)
	Game.surfaces.append([r, H])


func g(local: Vector3) -> Vector3:
	return global_transform * local


func rest(x: float, z: float, angle := 0.0) -> Transform3D:
	return Transform3D(global_transform.basis * Basis(Vector3.UP, angle), g(Vector3(x, H, z)))


# ---------------------------------------------------------------- Aufbau

func _frame() -> void:
	var c := Color(0.12, 0.12, 0.13)
	Build.solid(self, Vector3(W, 0.06, D), Vector3(0, 0.03, 0), c)
	Build.solid(self, Vector3(W, 0.02, D), Vector3(0, H - 0.01, 0), c)
	for x in [-W / 2 + 0.01, W / 2 - 0.01]:
		Build.solid(self, Vector3(0.02, H, D), Vector3(x, H / 2, 0), Color(0.16, 0.16, 0.17))
	Build.solid(self, Vector3(W, H, 0.02), Vector3(0, H / 2, D / 2 - 0.01), Color(0.14, 0.14, 0.15))
	# 19"-Profilschienen mit Lochung
	for x in [-PANEL_W / 2 - 0.008, PANEL_W / 2 + 0.008]:
		Build.box(self, Vector3(0.016, H - 0.1, 0.004), Vector3(x, H / 2, RAIL_Z + 0.002), Color(0.55, 0.56, 0.58))
	# Lüftereinheit oben, Typenschild
	for x in [-0.12, 0.12]:
		Build.cylinder(self, 0.055, 0.004, Vector3(x, H + 0.001, 0.05), Color(0.05, 0.05, 0.05))
	var l := Build.label(self, "RACK 01 · 24 HE", Vector3(0, 0.035, -D / 2 - 0.001), 32, Color(0.9, 0.9, 0.9), 0.0009)
	l.rotation_degrees.y = 180
	# Patchkabel-Kiste oben auf dem Schrank
	var box := Clickable.new()
	box.display_name = "Patchkabel-Kiste"
	box.position = Vector3(0.12, H, -0.12)
	add_child(box)
	Build.box(box, Vector3(0.22, 0.08, 0.16), Vector3(0, 0.04, 0), Color(0.25, 0.3, 0.38))
	for i in 4:
		Build.cylinder(box, 0.03, 0.012, Vector3(-0.06 + i * 0.04, 0.085, 0), [Color(0.15, 0.35, 0.8), Color(0.9, 0.8, 0.1), Color(0.2, 0.6, 0.25), Color(0.85, 0.2, 0.15)][i])
	Build.collider(box, Vector3(0.22, 0.1, 0.16), Vector3(0, 0.05, 0))
	box.prompt_cb = func(_p): return "Patchkabel-Kiste (Cat 6A, 0,5–1 m) – [E] Patchkabel entnehmen"
	box.on_interact = func(p): spawn_patch(p)
	box.inspect_text = "Kurze Patchkabel zum Rangieren im Schrank.\nFarbcode im Systemhaus: blau = Werkstatt, gelb = Gäste/Quarantäne, grün = Uplink, rot = Management."


func _front_box(u: int, units: int, depth: float, color: Color, name_: String, info: String) -> Clickable:
	var h := units * HE - 0.001
	var b := Clickable.new()
	b.display_name = name_
	b.position = Vector3(0, he_y(u) + h / 2, RAIL_Z)
	add_child(b)
	Build.box(b, Vector3(PANEL_W - 0.04, h - 0.002, depth), Vector3(0, 0, depth / 2), color.darkened(0.2))
	Build.box(b, Vector3(PANEL_W, h, 0.004), Vector3(0, 0, -0.002), color)
	Build.collider(b, Vector3(PANEL_W, h, 0.01), Vector3(0, 0, 0))
	b.inspect_text = name_ + "\n" + info
	return b


func _rj45(parent: Node3D, pos: Vector3, label: String, short: String, info: String, net: String, idx: int) -> Port:
	var p := Port.new()
	p.port_type = "rj45"
	p.label_text = label
	p.display_name = label
	p.short_label = short
	p.device = self
	p.info = info
	p.set_meta("net", net)
	p.set_meta("idx", idx)
	p.position = pos
	p.rotation_degrees.y = 180
	parent.add_child(p)
	return p


func _patch_panel(u: int) -> void:
	var b := _front_box(u, 1, 0.12, Color(0.1, 0.1, 0.11), "Patchpanel 24 Port (Cat 6A)",
		"Passives Verteilerfeld: Hinten sind die fest verlegten Leitungen aufgelegt, vorne wird mit Patchkabeln auf den Switch rangiert.\nPort 1–4 = Werkbank 1, 5–8 = Werkbank 2, 9–12 = Werkbank 3, 13–24 = Büro/Reserve.")
	for i in 24:
		var n := i + 1
		var where := "WB%d-%d" % [(i / 4) + 1, (i % 4) + 1] if n <= 12 else "Büro/Reserve"
		var x := -0.2 + i * PORT_PITCH + (0.006 if i >= 12 else 0.0)
		var p := _rj45(self, Vector3(x, he_y(u) + HE / 2 - 0.003, RAIL_Z - 0.005), "Patchpanel Port %d (%s)" % [n, where], str(n),
			"Patchpanel-Port %d, fest verlegt zu: %s." % [n, where], "panel", n)
		p.build_face(Vector2(0.0118, 0.0105), Color(0.02, 0.02, 0.02), false, Vector3(0, 0.0115, 0.0012))
		panel.append(p)
	var l := Build.label(b, "1-4 WB1 · 5-8 WB2 · 9-12 WB3 · 13-24 Büro", Vector3(0, -0.0175, -0.0045), 24, Color(0.85, 0.85, 0.85), 0.00035)
	l.rotation_degrees.y = 180


func _brush(u: int) -> void:
	var b := _front_box(u, 1, 0.05, Color(0.13, 0.13, 0.14), "Kabelführung (Bürstenblende)", "Führt Patchkabel sauber zur Seite.")
	Build.box(b, Vector3(PANEL_W - 0.06, 0.012, 0.006), Vector3(0, 0, -0.006), Color(0.03, 0.03, 0.03))


func _switch(u: int) -> void:
	var b := _front_box(u, 1, 0.25, Color(0.2, 0.22, 0.25), "Switch 24 Port Gigabit, managed (Kronwerk NetLine 24G, fiktiv)",
		"Managed Switch mit VLANs (IEEE 802.1Q):\nPort 1–16: VLAN 20 Werkstatt (DHCP 10.20.0.0/24)\nPort 17–22: VLAN 30 Gäste/Quarantäne (nur Internet)\nPort 23: VLAN 99 Management (kein DHCP)\nPort 24: Trunk zur Firewall (tagged 20/30/99)\nGrüne LED = Link.")
	for i in 24:
		var n := i + 1
		var col := i / 2
		var top := i % 2 == 0
		var x := -0.17 + col * PORT_PITCH + (0.008 if col >= 6 else 0.0)
		var y := he_y(u) + HE / 2 + (0.0075 if top else -0.0075)
		var v := vlan_of(n)
		var p := _rj45(self, Vector3(x, y, RAIL_Z - 0.005), "Switch Port %d (%s)" % [n, "VLAN %d %s" % [v[0], v[1]] if v[0] > 0 else v[1]], "",
			"Switch-Port %d. %s" % [n, "Access-Port, VLAN %d (%s)." % [v[0], v[1]] if v[0] > 0 else "Trunk: überträgt alle VLANs getaggt zur Firewall – nicht für Endgeräte."], "switch", n)
		p.build_face(Vector2(0.0118, 0.0105), Color(0.02, 0.02, 0.02))
		p.add_led(Vector3(0.0045, 0.0068 if top else -0.0068, 0.0005))
		switch_ports.append(p)
	var l := Build.label(b, "NetLine 24G", Vector3(-0.2, 0.0, -0.0045), 32, Color(0.85, 0.85, 0.85), 0.00045)
	l.rotation_degrees.y = 180
	var pwr := Build.led(b, Vector3(0.2, 0.008, -0.005), 0.003)
	Build.set_led(pwr, true, Color(0.2, 1.0, 0.3))
	for i in 2:
		Build.box(b, Vector3(0.014, 0.012, 0.002), Vector3(0.165 + i * 0.018, -0.004, -0.0045), Color(0.55, 0.56, 0.58))


func _firewall(u: int) -> void:
	var b := _front_box(u, 1, 0.3, Color(0.55, 0.15, 0.12), "Firewall (OPNsense, Open Source)",
		"Trennt die VLANs und regelt den Internetzugang:\nVLAN 20 Werkstatt: Internet + Werkstatt-Server erlaubt\nVLAN 30 Gäste: nur Internet, kein Zugriff auf interne Netze\nVLAN 99 Management: nur Admin-Zugriff\nWAN: Glasfaser-Modem des Providers.")
	fw_wan = _rj45(self, Vector3(0.12, he_y(u) + HE / 2, RAIL_Z - 0.005), "Firewall WAN (Internet)", "WAN", "WAN-Anschluss zum Glasfaser-Modem.", "fw_wan", 0)
	fw_wan.build_face(Vector2(0.0118, 0.0105), Color(0.02, 0.02, 0.02), false, Vector3(0, 0.0115, 0.0012))
	fw_lan = _rj45(self, Vector3(0.15, he_y(u) + HE / 2, RAIL_Z - 0.005), "Firewall LAN (Trunk VLAN 20/30/99)", "LAN", "LAN-Trunk zum Switch Port 24.", "fw", 0)
	fw_lan.build_face(Vector2(0.0118, 0.0105), Color(0.02, 0.02, 0.02), false, Vector3(0, 0.0115, 0.0012))
	var l := Build.label(b, "FIREWALL", Vector3(-0.18, 0, -0.0045), 32, Color(0.95, 0.95, 0.95), 0.0005)
	l.rotation_degrees.y = 180
	Build.set_led(Build.led(b, Vector3(0.0, 0.0, -0.005), 0.003), true, Color(0.2, 1.0, 0.3))


func _server(u: int) -> void:
	var b := _front_box(u, 2, 0.5, Color(0.22, 0.23, 0.25), "Server Kronwerk RS-220 (fiktiv)",
		"2-HE-Rackserver: Dateiablage der Werkstatt (Images, Treiber, Tools).\n8 Einschübe für 2,5\"-Laufwerke (Hot-Swap), RAID 6. Später: RAM-Bestückung, RAID, BMC-Fernwartung.")
	for i in 8:
		var x := -0.16 + i * 0.03
		Build.box(b, Vector3(0.026, 0.07, 0.003), Vector3(x, 0.0, -0.005), Color(0.12, 0.12, 0.13))
		Build.set_led(Build.led(b, Vector3(x + 0.008, 0.03, -0.007), 0.0025), true, Color(0.2, 1.0, 0.3))
	server_led = Build.led(b, Vector3(0.2, 0.025, -0.006), 0.004)
	Build.set_led(server_led, true, Color(0.3, 0.7, 1.0))
	server_box = b
	server_body = b.get_child(0) as MeshInstance3D
	var l := Build.label(b, "RS-220", Vector3(0.12, -0.03, -0.0045), 32, Color(0.85, 0.85, 0.85), 0.00045)
	l.rotation_degrees.y = 180


func _ups(u: int) -> void:
	var b := _front_box(u, 2, 0.45, Color(0.12, 0.12, 0.13), "USV 1500 VA (Online-USV)",
		"Unterbrechungsfreie Stromversorgung für Schrank und Server.\nBei Netzausfall ca. 12 min Überbrückung, danach fährt der Server geordnet herunter.")
	Build.box(b, Vector3(0.11, 0.045, 0.002), Vector3(-0.1, 0.005, -0.005), Color(0.35, 0.6, 0.75), 0.8)
	var l := Build.label(b, "NETZ OK\nLast 18 %", Vector3(-0.1, 0.005, -0.0065), 24, Color(0.05, 0.1, 0.15), 0.0004)
	l.rotation_degrees.y = 180
	ups_box = b
	ups_anzeige = l
	ups_led = Build.led(b, Vector3(0.05, 0.015, -0.006), 0.004)
	Build.set_led(ups_led, true, Color(0.2, 1.0, 0.3))


func _cable(a: Port, b: Port, col: Color, length := 0.6) -> Cable:
	var c: Cable = Cable.new().setup("patch", col, length, 0.0025)
	add_child(c)
	c.add_plug("rj45", "RJ45-Stecker (Patchkabel)", col, rest(0, 0))
	c.add_plug("rj45", "RJ45-Stecker (Patchkabel)", col, rest(0, 0))
	c.plug_a.insert_into(a, true, true)
	c.plug_b.insert_into(b, true, true)
	return c


func _cabling() -> void:
	# vorhandene Rangierung: Firewall <-> Switch 24 (grün), Patchpanel 1 (WB1-1) <-> Switch 1 (blau)
	_cable(fw_lan, switch_ports[23], Color(0.2, 0.6, 0.25), 0.7)
	_cable(panel[0], switch_ports[0], Color(0.15, 0.35, 0.8), 0.35)
	# WAN-Leitung nach oben aus dem Schrank (zum Glasfaser-Modem)
	var up := Node3D.new()
	up.position = Vector3(0.22, H - 0.03, -0.1)
	up.rotation_degrees.x = 90
	add_child(up)
	var wan: Cable = Cable.new().setup("wan", Color(0.9, 0.9, 0.9), 0.8, 0.0025)
	add_child(wan)
	wan.add_plug("rj45", "RJ45-Stecker (WAN zum Modem)", Color(0.9, 0.9, 0.9), rest(0, 0))
	wan.plug_a.insert_into(fw_wan, true, true)
	wan.fixed_b = up


## Kurzes Patchkabel aus der Kiste: ein Ende in die Hand, eins oben auf den Schrank.
func spawn_patch(player) -> Cable:
	if player and player.held_plug:
		Game.msg("Du hältst bereits einen Stecker. [Q] legt ihn ab.")
		return null
	var x := -0.22 + (_spawned % 4) * 0.05
	_spawned += 1
	var col := Color(0.15, 0.35, 0.8)
	var c: Cable = Cable.new().setup("patch", col, 1.0, 0.0025)
	add_child(c)
	c.add_plug("rj45", "RJ45-Stecker (Patchkabel Schrank) Ende A", col, rest(x, -0.2, PI))
	c.add_plug("rj45", "RJ45-Stecker (Patchkabel Schrank) Ende B", col, rest(x, -0.08, PI))
	Game.add_time(10)
	if player:
		c.plug_a.take(player)
	Game.msg("Patchkabel aus der Kiste genommen.")
	return c
