class_name HeimRouter
extends Clickable
## Privater WLAN-Router (Auftrag 5.9), den jemand mit einem LAN-Port an eine Werkstattdose gesteckt hat. Sein
## DHCP-Server verteilt 192.168.178.x im Werkstatt-VLAN und ist schneller als die Firewall. Port-Meta "net" = "router".
## Koordinaten: Gerätefuß bei y = 0, Front −Z (Leuchtdioden), Anschlüsse hinten (+Z, Port zeigt aus dem Gerät).

const B := 0.19
const H := 0.035
const T := 0.13

var lan: Port
var _leds: Array = []


func _init() -> void:
	display_name = "Heimrouter (privat)"


func _ready() -> void:
	Build.box(self, Vector3(B, H, T), Vector3(0, H / 2, 0), Color(0.93, 0.93, 0.9))
	Build.box(self, Vector3(B - 0.02, 0.002, T - 0.02), Vector3(0, H + 0.001, 0), Color(0.85, 0.2, 0.15))
	var l := Build.label(self, "HEIMROUTER 7590", Vector3(0, H + 0.0025, 0.0), 28, Color(0.95, 0.95, 0.95), 0.0004)
	l.rotation_degrees.x = -90
	for i in 4:
		var led := Build.led(self, Vector3(-0.06 + i * 0.03, H * 0.6, -T / 2 - 0.001), 0.003)
		led.rotation_degrees.y = 180
		_leds.append(led)
	lan = Port.new()
	lan.port_type = "rj45"
	lan.label_text = "LAN 1"
	lan.display_name = "LAN 1 (Heimrouter)"
	lan.device = self
	lan.info = "LAN-Port des Heimrouters. Am LAN-Port verteilt der Router per DHCP eigene Adressen (192.168.178.x) – im Firmennetz hat er nichts zu suchen."
	lan.set_meta("net", "router")
	lan.position = Vector3(0.05, H / 2, T / 2 + 0.001)
	add_child(lan)
	lan.build_face(Vector2(0.0117, 0.0085), Color(0.1, 0.1, 0.1))
	Build.collider(self, Vector3(B, H, T), Vector3(0, H / 2, 0))
	prompt_cb = func(_p): return "Heimrouter (privat) – [F] Nahansicht"
	inspect_cb = func(): return "Privater WLAN-Router, Aufkleber „Jonas – nicht wegwerfen“. Ein Patchkabel führt von LAN 1 zur Wanddose.\nEin Router mit eingeschaltetem DHCP-Server verteilt im ganzen VLAN seine Adressen (192.168.178.x, Gateway 192.168.178.1). PCs, die zuerst seine Antwort bekommen, landen im falschen Netz.\nZustand: %s" % ("LAN 1 verbunden, Link-LED leuchtet" if verbunden() else "LAN 1 frei")
	for i in _leds.size():
		Build.set_led(_leds[i], true, Color(0.2, 1.0, 0.3))


func verbunden() -> bool:
	return lan.plug != null and lan.plug.seated


func has_power() -> bool:
	return true
