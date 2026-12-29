class_name Netzwerk
extends Node
## Einfache Netzwerksimulation (Autoload-frei, Referenz in Game.net).
## Verfolgt Patchkabel über die fest verlegten Strecken Netzwerkdose <-> Patchpanel bis zum Switch
## und setzt Link-LEDs. Ports tragen Meta "net": "nic" (PC), "jack" (Dose), "panel", "switch", "fw".

const UPDATE := 0.2

var rack: ServerRack
var stp := true   ## Spanning Tree (RSTP) auf dem Switch; aus = Schleifen führen zum Broadcast-Sturm (5.4)
var dhcp: WerkstattDHCP = null
var drucker: Drucker = null   ## Netzwerk-Laserdrucker der Werkstatt (main.gd)   ## DHCP-Server der Firewall für VLAN 20, nur in Fällen, die ihn simulieren (5.3)
var jacks: Dictionary = {}   ## Patchpanel-Nummer -> Netzwerkdose
## Port Security (5.7): Switch-Port -> {aktiv, sticky (gelernte MAC, "" = lernt die nächste), errdisabled, verstoesse, gespeichert}.
## Wie bei verwalteten Switches: höchstens eine MAC je Port, Verstoß = Port wird abgeschaltet (err-disabled).
var port_security: Dictionary = {}
## Switch-Ports, die per Konsole administrativ abgeschaltet sind (shutdown, Notfall 8.1): Nummer -> true
var abgeschaltet: Dictionary = {}
## Geschwindigkeit/Duplex je Switch-Port (5.10): n -> "auto" (Standard), "100-voll" (fest), "1000-voll" (fest, kein Link: 1000BASE-T braucht Autonegotiation)
var port_modus: Dictionary = {}
## Fremder DHCP-Server (5.9): Ein Heimrouter mit LAN-Port im Werkstatt-VLAN verteilt 192.168.178.x. DHCP-Snooping
## lässt DHCP-Antworten nur vom vertrauenswürdigen Uplink (Port 24) durch. `fremd_lease`: der PC hält eine fremde Lease.
var dhcp_snooping := false
## Trunk statt Access (5.21): Switch-Port -> natives VLAN (0 = keins). Ein Trunk-Port erwartet getaggte Rahmen; ein
## Endgerät sendet ungetaggt und landet im nativen VLAN – ohne natives VLAN in keinem Netz (Link, aber keine IP).
var port_trunk: Dictionary = {}
var fremd_lease := false
var _t := 0.0


func register_duct(d: Kabelkanal) -> void:
	for j in d.jacks:
		jacks[int(j.get_meta("panel"))] = j


func _process(delta: float) -> void:
	_t += delta
	if _t < UPDATE or rack == null:
		return
	_t = 0.0
	var im_sturm := sturm()
	_port_security_pruefen()
	for sp in rack.switch_ports:
		# Im Broadcast-Sturm flackern alle Ports mit Link im Gleichtakt
		sp.set_led(_switch_link(sp) and (not im_sturm or randf() < 0.5))
	var pc = Game.pc
	if pc:
		for nic in nic_ports(pc):
			var st := port_status(pc, nic)
			nic.set_led(st["link"])
			var basis: String = str(nic.info).split("\nStatus: ")[0]
			nic.info = basis + "\nStatus: " + st["text"]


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
	if gesperrt(int(sp.get_meta("idx"))):
		return false
	var e := trace(sp)
	match _net(e):
		"fw":
			return true
		"nic":
			return e.device.has_power() and (not e.device.has_method("nic_fehler") or e.device.nic_fehler(e) == "") and mbit(sp) > 0
		"switch", "router":
			return true
	return false


func port_link(sp: Port) -> bool:
	return _switch_link(sp)


## Schleife: ein Switch-Port, dessen Strecke wieder an einem Switch-Port endet. [Port a, Port b] oder [].
func schleife() -> Array:
	if rack == null:
		return []
	for sp in rack.switch_ports:
		var e := trace(sp)
		if _net(e) == "switch" and e != sp:
			var a := int(sp.get_meta("idx"))
			var b := int(e.get_meta("idx"))
			return [mini(a, b), maxi(a, b)]
	return []


## Broadcast-Sturm: Schleife ohne Spanning Tree. Dann geht im Werkstatt-VLAN nichts mehr.
func sturm() -> bool:
	return not stp and not schleife().is_empty()


## Alle Kabel auf der Strecke ab einer Buchse (über Dose und Patchpanel).
func strecke(start: Port) -> Array:
	var kabel: Array = []
	var p := start
	for i in 6:
		if p == null or p.plug == null or not p.plug.seated:
			break
		kabel.append(p.plug.cable)
		var far := _far(p)
		if far == null or not _net(far) in ["jack", "panel"]:
			break
		p = _through(far)
	return kabel


## Ausgehandelte Geschwindigkeit in Mbit/s: 1000, 100 (Paar 4/5 oder 7/8 unterbrochen) oder 0 (kein Link).
## Selbst aufgelegte Dosen (LsaDose, Meta "dose" an der Dose) begrenzen ebenfalls.
func mbit(start: Port) -> int:
	var m := 1000
	for c in strecke(start):
		for a in c.adern_offen:
			if a in [1, 2, 3, 6]:
				return 0
			m = 100
		for pl in [c.plug_a, c.plug_b]:
			if pl.port != null and pl.port.has_meta("dose"):
				m = mini(m, pl.port.get_meta("dose").mbit())
	return m


## Switch-Port (1–16, VLAN 20), an dem ein fremder DHCP-Server (Heimrouter) hängt, sonst -1.
func fremd_dhcp_port() -> int:
	if rack == null:
		return -1
	for sp in rack.switch_ports:
		var n := int(sp.get_meta("idx"))
		if n <= 16 and not gesperrt(n) and _net(trace(sp)) == "router":
			return n
	return -1


## Antwortet der fremde DHCP-Server Clients im Werkstatt-VLAN (er ist schneller als die Firewall)?
func fremd_dhcp_aktiv() -> bool:
	return not dhcp_snooping and fremd_dhcp_port() >= 0


func uplink_ok() -> bool:
	return _net(trace(rack.switch_ports[23])) == "fw"


## RJ45-Buchsen des PCs (Gaming-PC: Onboard und ggf. PCIe-Karte).
static func nic_ports(pc) -> Array:
	return pc.nic_ports() if pc.has_method("nic_ports") else [pc.port("rj45")]


## Adresse im Werkstatt-VLAN: fest 10.20.0.57, mit simuliertem DHCP-Server (5.3) die Lease oder APIPA.
func _ip20() -> String:
	if dhcp == null:
		return "10.20.0.57"
	return dhcp.ip_text(dhcp.meine) if dhcp.meine >= 0 else "169.254.81.23 (keine DHCP-Antwort)"


## Status des Anschlusses, über den das OS arbeitet: {link, vlan, text}.
func pc_status(pc) -> Dictionary:
	return port_status(pc, pc.nic_aktiv() if pc.has_method("nic_aktiv") else pc.port("rj45"))


## Status einer Netzwerkbuchse des PCs: {link, vlan, text}.
func port_status(pc, nic: Port) -> Dictionary:
	if nic.plug == null:
		return {"link": false, "vlan": 0, "text": "kein Kabel"}
	if not nic.plug.seated:
		return {"link": false, "vlan": 0, "text": "Stecker nicht eingerastet"}
	if not pc.has_power():
		return {"link": false, "vlan": 0, "text": "Gerät ohne Strom"}
	if pc.has_method("nic_fehler") and pc.nic_fehler(nic) != "":
		return {"link": false, "vlan": 0, "text": pc.nic_fehler(nic)}
	var e := trace(nic)
	if _net(e) != "switch":
		var far := _far(nic)
		if far != null and _net(far) == "jack":
			return {"link": false, "vlan": 0, "text": "Dose %s nicht rangiert – kein Link (Patchpanel-Port %d im Schrank auf den Switch patchen)" % [far.short_label, int(far.get_meta("panel"))]}
		return {"link": false, "vlan": 0, "text": "kein Link"}
	var n := int(e.get_meta("idx"))
	if gesperrt(n):
		return {"link": false, "vlan": 0, "text": "kein Link (Switch-Port %d abgeschaltet)" % n}
	var v := ServerRack.vlan_of(n)
	if port_trunk.has(n):
		v = [int(port_trunk[n])]
		if int(v[0]) == 0:
			return {"link": true, "vlan": 0, "text": "Link · Switch-Port %d ist Trunk (nur getaggte VLANs) · keine IP" % n}
	var net_ok := uplink_ok()
	var m := mbit(nic)
	if m == 0:
		return {"link": false, "vlan": 0, "mbit": 0, "text": "kein Link (Kabel defekt)"}
	var pm: String = port_modus.get(n, "auto")
	if pm == "1000-voll":
		return {"link": false, "vlan": 0, "mbit": 0, "text": "kein Link (Switch-Port %d fest auf 1000 Mbit/s – 1000BASE-T braucht Autonegotiation)" % n}
	var duplex := "Voll"
	if pm == "100-voll":
		# Gegenstelle fest, PC auf Autonegotiation: Geschwindigkeit wird erkannt, Duplex fällt auf Halb zurück
		m = mini(m, 100)
		duplex = "Halb"
	match int(v[0]):
		20:
			if sturm():
				return {"link": true, "vlan": 20, "mbit": m, "text": "verbunden · VLAN 20 Werkstatt · Netz überlastet (Broadcast-Sturm), keine Antworten"}
			return {"link": true, "vlan": 20, "mbit": m, "duplex": duplex, "text": "verbunden%s · VLAN 20 Werkstatt · %s · %s" % [(" (100 Mbit/s%s)" % (", Halbduplex" if duplex == "Halb" else "")) if m == 100 else "", _ip20(), "Internet OK" if net_ok else "kein Internet (Uplink fehlt)"]}
		30:
			return {"link": true, "vlan": 30, "text": "verbunden · VLAN 30 Gäste · 10.30.0.112 · %s, kein Zugriff auf Werkstatt-Server" % ("Internet OK" if net_ok else "kein Internet")}
		99:
			return {"link": true, "vlan": 99, "text": "Link · VLAN 99 Management · keine IP (kein DHCP) – falsches Netz für Kundengeräte"}
	return {"link": true, "vlan": 0, "text": "Link am Trunk-Port 24 · keine IP – Endgeräte nie auf den Uplink stecken"}


func status_short(pc) -> String:
	return str(pc_status(pc)["text"])


# ---------------------------------------------------------------- Port Security (5.7)

## Ist der Switch-Port wegen eines Port-Security-Verstoßes abgeschaltet?
func gesperrt(n: int) -> bool:
	if abgeschaltet.has(n):
		return true
	return port_security.has(n) and port_security[n]["aktiv"] and port_security[n]["errdisabled"]


## MAC des Geräts, das gerade am Ende der Strecke eines Switch-Ports hängt ("" = keins oder ohne Strom).
func mac_an(n: int) -> String:
	if rack == null:
		return ""
	var e := trace(rack.switch_ports[n - 1])
	if _net(e) != "nic" or not e.device.has_power():
		return ""
	if e.device.has_method("nic_fehler") and e.device.nic_fehler(e) != "":
		return ""
	return FensterCmd._mac(e.device)


## Lernt die erste MAC (sticky) und schaltet den Port bei einer fremden MAC ab.
func _port_security_pruefen() -> void:
	for n in port_security:
		var ps: Dictionary = port_security[n]
		if not ps["aktiv"] or ps["errdisabled"]:
			continue
		var mac := mac_an(n)
		if mac == "":
			continue
		if ps["sticky"] == "":
			ps["sticky"] = mac
			if Game.fall and Game.fall.has_method("port_security_gelernt"):
				Game.fall.port_security_gelernt(n, mac)
		elif ps["sticky"] != mac:
			ps["errdisabled"] = true
			ps["verstoesse"] += 1
			ps["letzte"] = mac
			if Game.fall and Game.fall.has_method("port_security_verstoss"):
				Game.fall.port_security_verstoss(n, mac)
