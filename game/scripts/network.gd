class_name Netzwerk
extends Node
## Einfache Netzwerksimulation (Autoload-frei, Referenz in Game.net).
## Verfolgt Patchkabel über die fest verlegten Strecken Netzwerkdose <-> Patchpanel bis zum Switch
## und setzt Link-LEDs. Ports tragen Meta "net": "nic" (PC), "jack" (Dose), "panel", "switch", "fw".

const UPDATE := 0.2

var rack: ServerRack
var jacks: Dictionary = {}   ## Patchpanel-Nummer -> Netzwerkdose
var _t := 0.0


func register_duct(d: Kabelkanal) -> void:
	for j in d.jacks:
		jacks[int(j.get_meta("panel"))] = j


func _process(delta: float) -> void:
	_t += delta
	if _t < UPDATE or rack == null:
		return
	_t = 0.0
	for sp in rack.switch_ports:
		sp.set_led(_switch_link(sp))
	var pc = Game.pc
	if pc:
		var nic: Port = pc.port("rj45")
		var st := pc_status(pc)
		nic.set_led(st["link"])
		nic.info = "Netzwerk 1 Gbit/s. Link-/Activity-LEDs zeigen die Verbindung.\nStatus: " + st["text"]


static func _net(p) -> String:
	return str(p.get_meta("net", "")) if p != null else ""


## Gegenstelle eines fest gesteckten Kabels oder null.
func _far(p: Port) -> Port:
	if p == null or p.plug == null or not p.plug.seated:
		return null
	var o = p.plug.cable.other(p.plug)
	if o == null or o.state != "plugged" or not o.seated:
		return null
	return o.port


## Fest verlegte Strecke: Dose <-> Patchpanel-Port.
func _through(p: Port) -> Port:
	match _net(p):
		"jack":
			return rack.panel[int(p.get_meta("panel")) - 1]
		"panel":
			return jacks.get(int(p.get_meta("idx")), null)
	return null


## Folgt Kabeln und fest verlegten Strecken bis zu einem aktiven Endpunkt (PC, Switch, Firewall).
func trace(start: Port) -> Port:
	var p := _far(start)
	for i in 6:
		if p == null:
			return null
		if _net(p) in ["jack", "panel"]:
			p = _far(_through(p))
		else:
			return p
	return null


func _switch_link(sp: Port) -> bool:
	var e := trace(sp)
	match _net(e):
		"fw":
			return true
		"nic":
			return e.device.has_power()
	return false


func uplink_ok() -> bool:
	return _net(trace(rack.switch_ports[23])) == "fw"


## Status des PC-Netzwerkanschlusses: {link, vlan, text}.
func pc_status(pc) -> Dictionary:
	var nic: Port = pc.port("rj45")
	if nic.plug == null:
		return {"link": false, "vlan": 0, "text": "kein Kabel"}
	if not nic.plug.seated:
		return {"link": false, "vlan": 0, "text": "Stecker nicht eingerastet"}
	if not pc.has_power():
		return {"link": false, "vlan": 0, "text": "Gerät ohne Strom"}
	var e := trace(nic)
	if _net(e) != "switch":
		var far := _far(nic)
		if far != null and _net(far) == "jack":
			return {"link": false, "vlan": 0, "text": "Dose %s nicht rangiert – kein Link (Patchpanel-Port %d im Schrank auf den Switch patchen)" % [far.short_label, int(far.get_meta("panel"))]}
		return {"link": false, "vlan": 0, "text": "kein Link"}
	var n := int(e.get_meta("idx"))
	var v := ServerRack.vlan_of(n)
	var net_ok := uplink_ok()
	match int(v[0]):
		20:
			return {"link": true, "vlan": 20, "text": "verbunden · VLAN 20 Werkstatt · 10.20.0.57 · %s" % ("Internet OK" if net_ok else "kein Internet (Uplink fehlt)")}
		30:
			return {"link": true, "vlan": 30, "text": "verbunden · VLAN 30 Gäste · 10.30.0.112 · %s, kein Zugriff auf Werkstatt-Server" % ("Internet OK" if net_ok else "kein Internet")}
		99:
			return {"link": true, "vlan": 99, "text": "Link · VLAN 99 Management · keine IP (kein DHCP) – falsches Netz für Kundengeräte"}
	return {"link": true, "vlan": 0, "text": "Link am Trunk-Port 24 · keine IP – Endgeräte nie auf den Uplink stecken"}


func status_short(pc) -> String:
	return str(pc_status(pc)["text"])
