class_name Rack42
extends Node3D
## Freistehender 19-Zoll-Serverschrank 42 HE (600 × 1000 mm) im Serverraum: perforierte Fronttür und Rücktür,
## vier Profilschienen mit Vierkantlochung (Einbautiefe 720 mm), HE-Nummern an der vorderen Schiene, je eine
## 0-HE-PDU links (A, rot, über die USV) und rechts (B, blau, zweiter Stromkreis direkt vom Netz) mit 12 C13-Steckdosen,
## Blindplatten in freien Höheneinheiten (Luftführung: Kaltgang vorn, Warmgang hinten).
## Bestückung von unten: HE 1–3 USV 3000 VA, HE 6–7 Virtualisierungsserver SRV-HV01 (RackServer), HE 8–9
## Sicherungs-NAS, HE 39 Switch mit Ports nach hinten, HE 40 Kabelführung, HE 41 Patchpanel (Uplink Rack 01).
## Lokal: Front zeigt nach -Z (Kaltgang), Rückseite nach +Z (Warmgang), Ursprung = Bodenmitte.
## Blick von vorn (nach +Z): lokal +X ist links. PDU A sitzt hinten bei +X (von hinten gesehen rechts).

const W := 0.6
const D := 1.0
const H := 2.05
const HE := 0.04445
const ANZ := 42
const VORN_Z := -0.36          ## vordere Profilschienen (Montageebene der Frontwinkel)
const HINTEN_Z := 0.36         ## hintere Profilschienen
const PANEL_W := 0.4826        ## 19 Zoll
const SCHIENE_X := 0.2413 + 0.008
const PDU_X := 0.262
const PDU_Z := 0.43
const PDU_STECKDOSEN := 12

var geraete := {}              ## unterste HE -> {"name": String, "he": int, "node": Node3D}
var blind := {}                ## HE -> Clickable (Blindplatte, Meta "da")
var blind_vorrat := 0          ## Blindplatten im Karton auf dem Rollwagen
var tuer_vorn: Clickable
var tuer_hinten: Clickable
var tuer_vorn_offen := false
var tuer_hinten_offen := false
var pdu_a: Array = []          ## C13-Steckdosen (Port-Typ "c14": nimmt C14-Stecker)
var pdu_b: Array = []
var pdu_a_an := true
var pdu_b_an := true
var pdu_anzeige: Array = []    ## Label3D je PDU (Strom in A)
var switch_ports: Array = []   ## Switch 2, Ports nach hinten
var hv01: RackServer
var _scharnier_v: Node3D
var _scharnier_h: Node3D
var _spawned := 0


static func he_y(u: int) -> float:
	return 0.1 + (u - 1) * HE


func _ready() -> void:
	_rahmen()
	_pdus()
	_usv(1)
	hv01 = RackServer.new()
	hv01.server_name = "SRV-HV01"
	hv01.modell = "Kronwerk RS-210 (Virtualisierung)"
	einbauen(hv01, 6)
	hv01.verkabeln(pdu_a[2], pdu_b[2])
	_nas(8)
	_switch(39)
	_kabelfuehrung(40)
	_patchpanel(41)
	_blindplatten()
	_tueren()


func g(local: Vector3) -> Vector3:
	return global_transform * local


func rest(x: float, y: float, z: float, angle := 0.0) -> Transform3D:
	return Transform3D(global_transform.basis * Basis(Vector3.UP, angle), g(Vector3(x, y, z)))


# ---------------------------------------------------------------- Belegung

func belegt(u: int) -> bool:
	for start in geraete:
		var e: Dictionary = geraete[start]
		if u >= start and u < start + int(e["he"]):
			return true
	return false


func geraet_bei(u: int) -> Variant:
	for start in geraete:
		var e: Dictionary = geraete[start]
		if u >= start and u < start + int(e["he"]):
			return e
	return null


func blind_da(u: int) -> bool:
	return blind.has(u) and bool(blind[u].get_meta("da"))


## Freie Höheneinheiten ohne Blindplatte (Warmluft strömt hier nach vorn zurück).
func luecken() -> Array:
	var l: Array = []
	for u in range(1, ANZ + 1):
		if not belegt(u) and not blind_da(u):
			l.append(u)
	return l


## Baut ein Gerät mit `he()` Höheneinheiten ab HE u ein (Frontwinkel an der vorderen Schiene).
func einbauen(node: Node3D, u: int) -> void:
	var anz: int = node.he() if node.has_method("he") else 1
	if node.get_parent():
		node.get_parent().remove_child(node)
	add_child(node)
	node.position = Vector3(0, he_y(u) + anz * HE / 2, VORN_Z)
	node.rotation = Vector3.ZERO
	if "he_unten" in node:
		node.set("he_unten", u)
	geraete[u] = {"name": str(node.get("server_name")) if node.get("server_name") != null else node.name, "he": anz, "node": node}
	for k in range(u, u + anz):
		if blind.has(k):
			blind[k].collision_layer = 0
			blind[k].visible = false


func ausbauen(u: int) -> void:
	if not geraete.has(u):
		return
	var e: Dictionary = geraete[u]
	geraete.erase(u)
	if "he_unten" in e["node"]:
		e["node"].set("he_unten", 0)
	for k in range(u, u + int(e["he"])):
		if blind.has(k):
			blind[k].visible = true
			blind[k].collision_layer = 1
			_blind_zeigen(k, false)


func pdu_strom(p: Port) -> bool:
	if p in pdu_a:
		return pdu_a_an
	if p in pdu_b:
		return pdu_b_an
	return false


## "A" oder "B" für eine PDU-Steckdose, sonst "".
func pdu_von(p) -> String:
	if p in pdu_a:
		return "A"
	if p in pdu_b:
		return "B"
	return ""


func _process(_d: float) -> void:
	for i in 2:
		if i < pdu_anzeige.size():
			var amp := 0.0
			for p in (pdu_a if i == 0 else pdu_b):
				if p.plug and p.plug.cable:
					var o = p.plug.cable.other(p.plug)
					if o and o.port and o.port.device is RackServer:
						amp += o.port.device.strom_an(o.port)
			var t := "%s %.1f A" % ["A" if i == 0 else "B", amp]
			if pdu_anzeige[i].text != t:
				pdu_anzeige[i].text = t


# ---------------------------------------------------------------- Aufbau

func _rahmen() -> void:
	var c := Color(0.1, 0.1, 0.11)
	Build.solid(self, Vector3(W, 0.08, D), Vector3(0, 0.04, 0), c)
	Build.box(self, Vector3(W, 0.03, D), Vector3(0, H - 0.015, 0), c)
	# Seitenwände (geschlossen, Luft nur von vorn nach hinten)
	for x in [-W / 2 + 0.008, W / 2 - 0.008]:
		Build.solid(self, Vector3(0.016, H, D), Vector3(x, H / 2, 0), Color(0.13, 0.13, 0.14))
	# Profilschienen vorn und hinten mit Vierkantlochung (9,5 mm, je HE drei Löcher)
	for z in [VORN_Z, HINTEN_Z]:
		for sx in [-1, 1]:
			var x: float = sx * SCHIENE_X
			Build.box(self, Vector3(0.016, ANZ * HE + 0.02, 0.003), Vector3(x, he_y(1) + ANZ * HE / 2, z), Color(0.62, 0.63, 0.65))
			Build.box(self, Vector3(0.003, ANZ * HE + 0.02, 0.03), Vector3(x + sx * 0.008, he_y(1) + ANZ * HE / 2, z + 0.015), Color(0.55, 0.56, 0.58))
	var loch := Color(0.03, 0.03, 0.035)
	for u in range(1, ANZ + 1):
		for sx in [-1, 1]:
			for k in 3:
				var y := he_y(u) + 0.00635 + k * 0.01588
				Build.box(self, Vector3(0.0095, 0.0095, 0.001), Vector3(sx * SCHIENE_X, y, VORN_Z - 0.0021), loch)
		# HE-Nummer links an der vorderen Schiene (von vorn gesehen = +X)
		var l := Build.label(self, str(u), Vector3(SCHIENE_X + 0.014, he_y(u) + HE / 2, VORN_Z - 0.002), 20, Color(0.92, 0.92, 0.92), 0.0004)
		l.rotation_degrees.y = 180
	# Dachlüfter und Typenschild
	for x in [-0.15, 0.15]:
		Build.cylinder(self, 0.06, 0.004, Vector3(x, H + 0.002, 0.25), Color(0.05, 0.05, 0.05))
	var sl := Build.label(self, "RACK 02 · 42 HE · 600 × 1000", Vector3(0, 0.05, -D / 2 - 0.002), 28, Color(0.9, 0.9, 0.9), 0.0008)
	sl.rotation_degrees.y = 180
	# Patchkabel-Kiste oben auf dem Schrank
	var box := Clickable.new()
	box.display_name = "Patchkabel-Kiste (Rack 02)"
	box.position = Vector3(-0.12, H, -0.25)
	add_child(box)
	Build.box(box, Vector3(0.22, 0.08, 0.16), Vector3(0, 0.04, 0), Color(0.25, 0.3, 0.38))
	for i in 4:
		Build.cylinder(box, 0.03, 0.012, Vector3(-0.06 + i * 0.04, 0.085, 0), [Color(0.15, 0.35, 0.8), Color(0.15, 0.35, 0.8), Color(0.2, 0.6, 0.25), Color(0.85, 0.2, 0.15)][i])
	Build.collider(box, Vector3(0.22, 0.1, 0.16), Vector3(0, 0.05, 0))
	box.prompt_cb = func(_p): return "Patchkabel-Kiste (Cat 6A, 2 m) – [E] blaues Kabel (Daten) · [R] rotes Kabel (Management)"
	box.on_interact = func(p): spawn_patch(p)
	box.on_alt = func(p): spawn_patch(p, true)
	box.inspect_text = "Patchkabel für Rack 02. Farbcode: blau = Daten (VLAN 20), rot = Management (VLAN 99, Fernwartung)."
	Game.surfaces.append([Rect2(global_position.x - W / 2, global_position.z - D / 2, W, D), H])


func _pdus() -> void:
	for i in 2:
		var a := i == 0
		var x := PDU_X if a else -PDU_X
		var col := Color(0.7, 0.12, 0.1) if a else Color(0.12, 0.28, 0.7)
		var body := Node3D.new()
		body.position = Vector3(x, 0, PDU_Z)
		add_child(body)
		Build.box(body, Vector3(0.056, 1.6, 0.045), Vector3(0, 1.0, -0.0225), col.darkened(0.5))
		Build.box(body, Vector3(0.05, 1.58, 0.002), Vector3(0, 1.0, 0.0005), col)
		var l := Build.label(body, "PDU %s · %s" % ["A" if a else "B", "USV" if a else "Netz"], Vector3(0, 1.74, 0.002), 22, Color(1, 1, 1), 0.0006)
		l.rotation_degrees.z = 90
		var anz := Build.label(body, "%s 0.0 A" % ("A" if a else "B"), Vector3(0, 0.27, 0.003), 24, Color(0.4, 1.0, 0.5), 0.0006)
		Build.box(body, Vector3(0.04, 0.02, 0.001), Vector3(0, 0.27, 0.0018), Color(0.02, 0.05, 0.03))
		pdu_anzeige.append(anz)
		var liste := pdu_a if a else pdu_b
		for k in PDU_STECKDOSEN:
			var p := Port.new()
			p.port_type = "c14"
			p.label_text = "PDU %s Steckdose %d (C13)" % ["A" if a else "B", k + 1]
			p.display_name = p.label_text
			p.short_label = str(k + 1)
			p.device = self
			p.info = "C13-Steckdose der Rack-PDU %s (%s). Nimmt C14-Stecker (Kaltgeräte-Verlängerung C13/C14). Redundante Server: Netzteil 1 an PDU A, Netzteil 2 an PDU B." % ["A" if a else "B", "über die USV" if a else "zweiter Stromkreis, direkt vom Netz"]
			p.position = Vector3(0, 0.4 + k * 0.115, 0.003)
			body.add_child(p)
			p.build_face(Vector2(0.024, 0.016), Color(0.02, 0.02, 0.02), false, Vector3(0, -0.017, 0.0015))
			liste.append(p)
		# Zuleitung nach unten in den Boden
		Build.cylinder(body, 0.006, 0.2, Vector3(0, 0.1, -0.02), Color(0.05, 0.05, 0.05))


func _front_box(u: int, units: int, depth: float, color: Color, name_: String, info: String, hinten := false) -> Clickable:
	var h := units * HE - 0.001
	var b := Clickable.new()
	b.display_name = name_
	b.position = Vector3(0, he_y(u) + h / 2, HINTEN_Z if hinten else VORN_Z)
	if hinten:
		b.rotation.y = PI
	add_child(b)
	Build.box(b, Vector3(PANEL_W - 0.04, h - 0.002, depth), Vector3(0, 0, depth / 2), color.darkened(0.25))
	Build.box(b, Vector3(PANEL_W, h, 0.004), Vector3(0, 0, -0.002), color)
	Build.collider(b, Vector3(PANEL_W - 0.06, h, 0.01), Vector3(0, 0, 0))
	b.inspect_text = name_ + "\n" + info
	geraete[u] = {"name": name_, "he": units, "node": b}
	return b


func _usv(u: int) -> void:
	var b := _front_box(u, 3, 0.6, Color(0.12, 0.12, 0.13), "USV 3000 VA (Online, Rack)",
		"Versorgt PDU A. PDU B hängt am zweiten Stromkreis direkt am Netz: Fällt die USV oder ein Stromkreis aus, laufen Server mit zwei Netzteilen weiter.")
	Build.box(b, Vector3(0.11, 0.05, 0.002), Vector3(0.1, 0.01, -0.005), Color(0.35, 0.6, 0.75), 0.8)
	var l := Build.label(b, "NETZ OK\nLast 31 %", Vector3(0.1, 0.01, -0.0065), 24, Color(0.05, 0.1, 0.15), 0.0004)
	l.rotation_degrees.y = 180
	Build.set_led(Build.led(b, Vector3(-0.05, 0.02, -0.006), 0.004), true, Color(0.2, 1.0, 0.3))


func _nas(u: int) -> void:
	var b := _front_box(u, 2, 0.55, Color(0.2, 0.21, 0.23), "Sicherungs-NAS SICH02 (fiktiv, 2 HE)", "Zweites Sicherungsziel (Kopie der Nachtsicherung von SRV-HV01).")
	for i in 6:
		var x := -0.15 + i * 0.05
		Build.box(b, Vector3(0.044, 0.07, 0.003), Vector3(x, 0, -0.005), Color(0.1, 0.1, 0.11))
		Build.set_led(Build.led(b, Vector3(x + 0.015, 0.03, -0.007), 0.0025), true, Color(0.2, 1.0, 0.3))


func _switch(u: int) -> void:
	var b := _front_box(u, 1, 0.3, Color(0.2, 0.22, 0.25), "Switch 2 (Kronwerk NetLine 24G, Ports nach hinten)",
		"Top-of-Rack-Switch, mit den Ports zur Rückseite eingebaut (dort sitzen auch die Netzwerkbuchsen der Server).\nPort 1–16: VLAN 20 Werkstatt · Port 17–22: VLAN 30 · Port 23: VLAN 99 Management (Fernwartung) · Port 24: Uplink zu Rack 01.", true)
	for i in 24:
		var n := i + 1
		var col := i / 2
		var top := i % 2 == 0
		var x := -0.17 + col * 0.0174 + (0.008 if col >= 6 else 0.0)
		var v := ServerRack.vlan_of(n)
		var p := Port.new()
		p.port_type = "rj45"
		p.label_text = "Switch 2 Port %d (%s)" % [n, "VLAN %d %s" % [v[0], v[1]] if v[0] > 0 else "Uplink Rack 01"]
		p.display_name = p.label_text
		p.device = self
		p.info = "Switch-2-Port %d. %s" % [n, "Access-Port VLAN %d (%s)." % [v[0], v[1]] if v[0] > 0 else "Uplink (Trunk) zu Rack 01 – nicht für Server."]
		p.set_meta("net", "sw2")
		p.set_meta("idx", n)
		p.position = Vector3(x, (0.0075 if top else -0.0075), -0.005)
		p.rotation_degrees.y = 180
		b.add_child(p)
		p.build_face(Vector2(0.0118, 0.0105), Color(0.02, 0.02, 0.02))
		p.add_led(Vector3(0.0045, 0.0068 if top else -0.0068, 0.0005))
		switch_ports.append(p)
	var l := Build.label(b, "NetLine 24G", Vector3(-0.2, 0.0, -0.0045), 32, Color(0.85, 0.85, 0.85), 0.00045)
	l.rotation_degrees.y = 180
	Build.set_led(Build.led(b, Vector3(0.2, 0.008, -0.005), 0.003), true, Color(0.2, 1.0, 0.3))


func _kabelfuehrung(u: int) -> void:
	var b := _front_box(u, 1, 0.06, Color(0.13, 0.13, 0.14), "Kabelführung (Bürstenblende)", "Führt Patchkabel zur Seite.", true)
	Build.box(b, Vector3(PANEL_W - 0.06, 0.012, 0.006), Vector3(0, 0, -0.006), Color(0.03, 0.03, 0.03))


func _patchpanel(u: int) -> void:
	var b := _front_box(u, 1, 0.12, Color(0.1, 0.1, 0.11), "Patchpanel 24 Port (Uplink zu Rack 01)", "Verbindet Rack 02 über ein festes Kabelbündel mit dem Serverschrank in der Werkstatt.", true)
	for i in 24:
		Build.box(b, Vector3(0.0118, 0.0105, 0.002), Vector3(-0.2 + i * 0.0174, 0.002, -0.005), Color(0.02, 0.02, 0.02))


func _blindplatten() -> void:
	for u in range(1, ANZ + 1):
		var c := Clickable.new()
		c.display_name = "HE %d" % u
		c.position = Vector3(0, he_y(u) + HE / 2, VORN_Z - 0.004)
		add_child(c)
		var m := Build.box(c, Vector3(PANEL_W, HE - 0.0008, 0.002), Vector3.ZERO, Color(0.08, 0.08, 0.085))
		m.name = "Platte"
		Build.box(m, Vector3(0.36, 0.004, 0.0005), Vector3(0, 0.008, -0.0012), Color(0.05, 0.05, 0.055))
		Build.box(m, Vector3(0.36, 0.004, 0.0005), Vector3(0, -0.008, -0.0012), Color(0.05, 0.05, 0.055))
		Build.collider(c, Vector3(0.4, HE - 0.004, 0.01))
		c.set_meta("da", true)
		var uu := u
		c.prompt_cb = func(_p): return _blind_prompt(uu)
		c.on_interact = func(_p): blind_umschalten(uu)
		c.inspect_cb = func(): return "Höheneinheit %d.\n%s" % [uu, "Blindplatte (1 HE, werkzeuglos eingeklipst). Verschließt freie Höheneinheiten, damit die warme Abluft hinten nicht durch den Schrank zurück nach vorn in die Ansaugseite der Server strömt." if blind_da(uu) else "Offen: keine Blindplatte. Hier strömt warme Luft aus dem Warmgang zurück nach vorn."]
		blind[u] = c
		if belegt(u):
			c.collision_layer = 0
			c.visible = false


func _blind_prompt(u: int) -> String:
	if blind_da(u):
		return "Blindplatte HE %d – [E] ausklipsen · [F] Nahansicht" % u
	return "Offene HE %d (keine Blindplatte) – [E] Blindplatte einsetzen%s" % [u, "" if blind_vorrat > 0 else " (Karton leer)"]


func _blind_zeigen(u: int, da: bool) -> void:
	blind[u].set_meta("da", da)
	(blind[u].get_node("Platte") as Node3D).visible = da


## Blindplatte an HE u ausklipsen bzw. aus dem Vorrat einsetzen.
func blind_umschalten(u: int) -> bool:
	if belegt(u):
		return false
	if blind_da(u):
		_blind_zeigen(u, false)
		blind_vorrat += 1
		Game.add_time(10, "schrauben")
		Game.msg("Blindplatte HE %d ausgeklipst und in den Karton gelegt." % u)
	else:
		if blind_vorrat <= 0:
			Game.msg("Keine Blindplatte mehr im Karton.")
			return false
		blind_vorrat -= 1
		_blind_zeigen(u, true)
		Game.add_time(15, "schrauben")
		Game.msg("Blindplatte in HE %d eingeklipst." % u)
	if Game.fall and Game.fall.has_method("blindplatte_geaendert"):
		Game.fall.blindplatte_geaendert(u, blind_da(u))
	return true


func blind_entfernen_still(u: int) -> void:
	if blind.has(u):
		_blind_zeigen(u, false)


func _tueren() -> void:
	# Fronttür (perforiert, 80 % offen), Scharnier links von vorn gesehen (+X)
	_scharnier_v = Node3D.new()
	_scharnier_v.position = Vector3(W / 2 - 0.01, 0, -D / 2 - 0.01)
	add_child(_scharnier_v)
	tuer_vorn = Clickable.new()
	tuer_vorn.display_name = "Fronttür Rack 02"
	tuer_vorn.position = Vector3(-(W - 0.02), 0, 0)
	_scharnier_v.add_child(tuer_vorn)
	_tuer_bauen(tuer_vorn, true)
	tuer_vorn.prompt_cb = func(_p): return "Fronttür Rack 02 – [E] %s" % ("schließen" if tuer_vorn_offen else "öffnen")
	tuer_vorn.on_interact = func(_p): tuer(true)
	tuer_vorn.inspect_text = "Perforierte Fronttür: Die Server saugen hier kalte Luft aus dem Kaltgang an. Abschließbar (Zutritt nur für die IT)."
	_scharnier_h = Node3D.new()
	_scharnier_h.position = Vector3(-W / 2 + 0.01, 0, D / 2 + 0.01)
	add_child(_scharnier_h)
	tuer_hinten = Clickable.new()
	tuer_hinten.display_name = "Rücktür Rack 02"
	tuer_hinten.position = Vector3(W - 0.02, 0, 0)
	_scharnier_h.add_child(tuer_hinten)
	_tuer_bauen(tuer_hinten, false)
	tuer_hinten.prompt_cb = func(_p): return "Rücktür Rack 02 – [E] %s" % ("schließen" if tuer_hinten_offen else "öffnen")
	tuer_hinten.on_interact = func(_p): tuer(false)
	tuer_hinten.inspect_text = "Perforierte Rücktür zum Warmgang. Dahinter: Netzteile, PDUs, Netzwerkkabel."


func _tuer_bauen(t: Clickable, vorn: bool) -> void:
	var s := -1.0 if vorn else 1.0
	var bx := (W - 0.02) * (1.0 if vorn else -1.0)
	var c := Color(0.12, 0.12, 0.13)
	var mitte := Vector3(bx / 2, H / 2 + 0.03, 0)
	# Rahmen und Lochblech (als dunkles Raster stilisiert)
	Build.box(t, Vector3(W - 0.02, 0.04, 0.02), mitte + Vector3(0, H / 2 - 0.05, 0), c)
	Build.box(t, Vector3(W - 0.02, 0.04, 0.02), mitte + Vector3(0, -H / 2 + 0.05, 0), c)
	Build.box(t, Vector3(0.04, H - 0.1, 0.02), mitte + Vector3((W - 0.06) / 2, 0, 0), c)
	Build.box(t, Vector3(0.04, H - 0.1, 0.02), mitte + Vector3(-(W - 0.06) / 2, 0, 0), c)
	var blech := StandardMaterial3D.new()
	blech.albedo_color = Color(0.08, 0.08, 0.09, 0.55)
	blech.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	Build.box_m(t, Vector3(W - 0.1, H - 0.14, 0.003), mitte, blech)
	for i in 30:
		Build.box(t, Vector3(W - 0.1, 0.006, 0.004), mitte + Vector3(0, -H / 2 + 0.1 + i * 0.062, 0), c)
	# Griff
	Build.box(t, Vector3(0.02, 0.16, 0.03), mitte + Vector3(-bx / 2 + 0.04 * signf(bx), 0.05, s * 0.02), Color(0.5, 0.5, 0.52))
	Build.collider(t, Vector3(W - 0.02, H - 0.06, 0.03), mitte)


func tuer(vorn: bool) -> void:
	var offen := not (tuer_vorn_offen if vorn else tuer_hinten_offen)
	if vorn:
		tuer_vorn_offen = offen
	else:
		tuer_hinten_offen = offen
	var n := _scharnier_v if vorn else _scharnier_h
	var ziel := deg_to_rad(-105.0) if offen else 0.0
	var tw := create_tween()
	tw.tween_property(n, "rotation:y", ziel, 0.5)
	Game.add_time(4)
	if Game.fall and Game.fall.has_method("rack_tuer"):
		Game.fall.rack_tuer(vorn, offen)


## Tür sofort öffnen/schließen (Tests, Fallaufbau).
func tuer_setzen(vorn: bool, offen: bool) -> void:
	if vorn:
		tuer_vorn_offen = offen
		_scharnier_v.rotation.y = deg_to_rad(-105.0) if offen else 0.0
	else:
		tuer_hinten_offen = offen
		_scharnier_h.rotation.y = deg_to_rad(-105.0) if offen else 0.0


## Patchkabel aus der Kiste: ein Ende in die Hand, eins oben auf den Schrank.
func spawn_patch(player, rot := false) -> Cable:
	if player and player.held_plug:
		Game.msg("Du hältst bereits einen Stecker. [Q] legt ihn ab.")
		return null
	var x := -0.22 + (_spawned % 4) * 0.05
	_spawned += 1
	var col := Color(0.85, 0.2, 0.15) if rot else Color(0.15, 0.35, 0.8)
	var c: Cable = Cable.new().setup("patch", col, 2.0, 0.0025)
	add_child(c)
	c.add_plug("rj45", "RJ45-Stecker (Patchkabel Rack 02) Ende A", col, rest(x, H, -0.1, PI))
	c.add_plug("rj45", "RJ45-Stecker (Patchkabel Rack 02) Ende B", col, rest(x, H, 0.05, PI))
	Game.add_time(10)
	if player:
		c.plug_a.take(player)
	Game.msg("Patchkabel aus der Kiste genommen.")
	return c
