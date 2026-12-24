class_name RackServer
extends Node3D
## 2-HE-Rackserver für Rack 02 (Kapitel 7, ab 7.8): zwei Hot-Swap-Netzteile hinten (je eine Kaltgeräte-Einbaubuchse C14,
## Port-Typ "c13"), Netzwerk LAN1/LAN2 und Fernwartung MGMT (BMC), Ein-/Aus-Taste und Status-LEDs vorn.
## Strom kommt nur über die PDUs von Rack 02 (Rack42.pdu_strom). Redundant heißt: beide Netzteile gleichen Typs
## liefern; für echte Ausfallsicherheit hängen sie an verschiedenen PDUs (A = USV, B = Netz).
## Fällt das letzte versorgte Netzteil weg, geht der Server hart aus (Fall-Hook server_stromlos()).
## Lokal: Ursprung = Mitte der Frontblende an der vorderen Profilschiene, +Z in den Schrank, Rückseite bei z = T.
## Von hinten gesehen (Blick nach -Z, +X rechts) sitzt Netzteil 1 links (-X), Netzteil 2 rechts (+X).

const B := 0.44
const H := 2 * Rack42.HE - 0.002
const T := 0.7
const WATT := 800
const NETZTEIL := {"watt": 800, "teil": "PS-800P (800 W, 80 PLUS Platinum)"}

var server_name := "SRV-NEU"
var modell := "Kronwerk RS-210"
var he_unten := 0              ## unterste HE im Rack (0 = nicht eingebaut)
var an := true
var psu: Array = [{"da": true, "defekt": false, "watt": 800, "teil": NETZTEIL["teil"]}, {"da": true, "defekt": false, "watt": 800, "teil": NETZTEIL["teil"]}]
var psu_ports: Array = []      ## Einbaubuchsen C14 je Netzteil
var vorrat: Array = []         ## Netzteile im Ersatzteilkarton (Dictionaries wie psu)
var ausgebaut: Array = []      ## ausgebaute Netzteile
var lan: Array = []            ## [LAN1, LAN2, MGMT]
var ereignisse: Array = []     ## [Zeit, Text]
var hart_aus := false
var _psu_knoten: Array = []
var _psu_led: Array = []
var _status_led: MeshInstance3D
var _power_led: MeshInstance3D
var _taste: Clickable
var _war_redundant := true


func he() -> int:
	return 2


func _ready() -> void:
	_bauen()
	_war_redundant = redundant()


func _bauen() -> void:
	var c := Color(0.2, 0.21, 0.23)
	Build.box(self, Vector3(B, H, T - 0.01), Vector3(0, 0, T / 2), c.darkened(0.3))
	# Frontblende mit Rackwinkeln (19 Zoll)
	Build.box(self, Vector3(B, H, 0.012), Vector3(0, 0, -0.006), c)
	for sx in [-1, 1]:
		Build.box(self, Vector3(0.022, H, 0.003), Vector3(sx * (Rack42.PANEL_W / 2 - 0.011), 0, -0.0015), c.lightened(0.1))
	for i in 8:
		var x := -0.17 + i * 0.034
		Build.box(self, Vector3(0.03, 0.068, 0.003), Vector3(x, -0.003, -0.0135), Color(0.12, 0.12, 0.13))
		Build.set_led(Build.led(self, Vector3(x + 0.01, 0.028, -0.0155), 0.0022), true, Color(0.2, 1.0, 0.3))
	var l := Build.label(self, server_name, Vector3(0.12, 0.036, -0.0125), 28, Color(0.9, 0.9, 0.9), 0.0004)
	l.rotation_degrees.y = 180
	_power_led = Build.led(self, Vector3(-0.2, 0.025, -0.013), 0.004)
	_status_led = Build.led(self, Vector3(-0.2, 0.0, -0.013), 0.0035)
	_taste = Clickable.new()
	_taste.display_name = "Ein-/Aus-Taste " + server_name
	_taste.position = Vector3(-0.2, -0.025, -0.013)
	add_child(_taste)
	Build.cylinder(_taste, 0.006, 0.004, Vector3.ZERO, Color(0.55, 0.56, 0.58), true)
	Build.collider(_taste, Vector3(0.016, 0.016, 0.01))
	_taste.supports_hold = true
	_taste.prompt_cb = func(_p): return "Ein-/Aus-Taste %s – [E] %s · [E] 4 s halten: hart ausschalten" % [server_name, "drücken (geordnet herunterfahren)" if an else "einschalten"]
	_taste.on_interact = func(_p): taste()
	_taste.on_hold = func(_p): hart_ausschalten()
	_taste.inspect_cb = func(): return "%s (%s)\nOben: Betriebs-LED (grün), darunter Status-LED: gelb = Störung, z. B. Netzteil-Redundanz verloren oder Temperaturwarnung." % [server_name, modell]
	# Rückseite: zwei Hot-Swap-Netzteile, Netzwerk
	for i in 2:
		var px := -0.175 if i == 0 else 0.175
		var n := Clickable.new()
		n.display_name = "Netzteil %d %s" % [i + 1, server_name]
		n.position = Vector3(px, -0.02, T)
		add_child(n)
		var korpus := Build.box(n, Vector3(0.072, 0.04, 0.2), Vector3(0, 0, -0.1), Color(0.16, 0.16, 0.17))
		korpus.name = "Korpus"
		Build.box(korpus, Vector3(0.072, 0.04, 0.003), Vector3(0, 0, 0.1), Color(0.25, 0.25, 0.27))
		Build.box(korpus, Vector3(0.008, 0.026, 0.02), Vector3(-0.028, 0, 0.11), Color(0.85, 0.45, 0.1))   # orange Griff = Hot-Swap
		Build.box(korpus, Vector3(0.012, 0.006, 0.004), Vector3(-0.012, 0.012, 0.102), Color(0.85, 0.45, 0.1))   # Entriegelung
		for k in 4:
			Build.box(korpus, Vector3(0.026, 0.002, 0.001), Vector3(0.0, -0.012 + k * 0.006, 0.1016), Color(0.05, 0.05, 0.05))
		var lp := Build.label(korpus, "PSU%d" % (i + 1), Vector3(0.0, 0.016, 0.1018), 18, Color(0.95, 0.95, 0.95), 0.0003)
		lp.rotation_degrees.y = 0
		var led := Build.led(korpus, Vector3(-0.012, -0.012, 0.102), 0.0025)
		_psu_led.append(led)
		Build.collider(n, Vector3(0.036, 0.04, 0.012), Vector3(-0.018, 0, 0.004))
		var ii := i
		n.prompt_cb = func(_p): return _psu_prompt(ii)
		n.on_interact = func(_p): psu_aktion(ii)
		n.inspect_cb = func(): return _psu_info(ii)
		_psu_knoten.append(n)
		var p := Port.new()
		p.port_type = "c13"
		p.label_text = "Netzteil %d %s – Einbaubuchse C14" % [i + 1, server_name]
		p.display_name = p.label_text
		p.short_label = ""
		p.device = self
		p.info = "Netzeingang 230 V des Hot-Swap-Netzteils %d. Passend: Kaltgerätestecker C13 (Kabel C13/C14 zur Rack-PDU)." % (i + 1)
		p.position = Vector3(0.018, 0, 0.003)
		n.add_child(p)
		p.build_face(Vector2(0.028, 0.022), Color(0.02, 0.02, 0.02))
		psu_ports.append(p)
	var namen := ["LAN1", "LAN2", "MGMT"]
	for i in 3:
		var p := Port.new()
		p.port_type = "rj45"
		p.label_text = "%s %s%s" % [server_name, namen[i], " (Fernwartung/BMC)" if i == 2 else ""]
		p.display_name = p.label_text
		p.short_label = namen[i]
		p.device = self
		p.info = "Netzwerkbuchse %s. %s" % [namen[i], "Dedizierter Fernwartungsport (BMC): gehört ins Management-VLAN 99." if i == 2 else "Datenanschluss des Servers (VLAN 20 Werkstatt)."]
		p.set_meta("net", "srv")
		p.position = Vector3(-0.04 + i * 0.022 + (0.012 if i == 2 else 0.0), 0.02, T + 0.001)
		add_child(p)
		p.build_face(Vector2(0.0118, 0.0105), Color(0.02, 0.02, 0.02))
		p.add_led(Vector3(0.0045, 0.0068, 0.0005))
		lan.append(p)
	var rl := Build.label(self, server_name, Vector3(0.06, -0.03, T + 0.002), 24, Color(0.9, 0.9, 0.9), 0.0004)
	rl.rotation_degrees.y = 0
	_leds()


# ---------------------------------------------------------------- Strom

## PDU-Steckdose, in der das Kabel von Netzteil i steckt (oder null).
func pdu_port(i: int) -> Variant:
	var p: Port = psu_ports[i]
	if not psu[i]["da"] or p.plug == null or not p.plug.seated or p.plug.cable == null:
		return null
	var o = p.plug.cable.other(p.plug)
	if o == null or o.port == null or not o.seated:
		return null
	if o.port.device is Rack42:
		return o.port
	return null


func psu_eingang(i: int) -> bool:
	var pp = pdu_port(i)
	return pp != null and (pp.device as Rack42).pdu_strom(pp)


func psu_ok(i: int) -> bool:
	return psu[i]["da"] and not psu[i]["defekt"] and int(psu[i]["watt"]) == WATT and psu_eingang(i)


func psu_status(i: int) -> String:
	var q: Dictionary = psu[i]
	if not q["da"]:
		return "nicht vorhanden"
	if int(q["watt"]) != WATT:
		return "Fehler: Typ passt nicht (%d W statt %d W)" % [int(q["watt"]), WATT]
	if q["defekt"]:
		return "Fehler (Ausgang/Lüfter)" if psu_eingang(i) else "Fehler, kein Eingang"
	if not psu_eingang(i):
		return "Kein Eingangsstrom"
	return "OK"


func redundant() -> bool:
	return psu_ok(0) and psu_ok(1)


## Netzteile hängen an verschiedenen PDUs (A und B).
func getrennt_versorgt() -> bool:
	var a = pdu_port(0)
	var b = pdu_port(1)
	return a != null and b != null and (a.device as Rack42).pdu_von(a) != (b.device as Rack42).pdu_von(b)


## Stromaufnahme an einer PSU-Buchse für die PDU-Anzeige (A).
func strom_an(p: Port) -> float:
	if not an:
		return 0.15 if p in psu_ports and psu_ok(psu_ports.find(p)) else 0.0
	var i := psu_ports.find(p)
	if i < 0 or not psu_ok(i):
		return 0.0
	return 2.6 / (2.0 if redundant() else 1.0)


func verkabeln(a: Port, b: Port) -> void:
	for i in 2:
		var ziel: Port = a if i == 0 else b
		var rk: Rack42 = ziel.device
		var kab: Cable = Cable.new().setup("power", Color(0.05, 0.05, 0.05), 1.1, 0.0035)
		rk.add_child(kab)
		kab.add_plug("c14", "C14-Stecker (Netzteil %d %s)" % [i + 1, server_name], Color(0.08, 0.08, 0.08), rk.rest(-0.1 + i * 0.2, 0.0, 0.7))
		kab.add_plug("c13", "C13-Stecker (Netzteil %d %s)" % [i + 1, server_name], Color(0.08, 0.08, 0.08), rk.rest(-0.1 + i * 0.2, 0.0, 0.62))
		kab.plug_a.insert_into(ziel, true, true)
		kab.plug_b.insert_into(psu_ports[i], true, true)


func _process(_d: float) -> void:
	if an and not psu_ok(0) and not psu_ok(1):
		an = false
		hart_aus = true
		_ereignis("Stromausfall: kein Netzteil versorgt – System hart aus")
		Game.msg("%s ist aus – kein Netzteil hat mehr Strom!" % server_name)
		if Game.fall and Game.fall.has_method("server_stromlos"):
			Game.fall.server_stromlos(self)
	var r := redundant()
	if r != _war_redundant:
		_war_redundant = r
		_ereignis("Netzteil-Redundanz %s" % ("wiederhergestellt" if r else "verloren"))
	_leds()


var _led_key := ""


func _leds() -> void:
	var key := "%s%s%s%s%s" % [an, psu_ok(0), psu_ok(1), psu_eingang(0), psu_eingang(1)] + str(psu[0]["da"]) + str(psu[1]["da"]) + str(temperatur_warnung())
	if key == _led_key:
		return
	_led_key = key
	for i in 2:
		var led: MeshInstance3D = _psu_led[i]
		if not psu[i]["da"]:
			Build.set_led(led, false)
			continue
		if psu_ok(i):
			Build.set_led(led, true, Color(0.2, 1.0, 0.3))
		elif psu_eingang(i) or psu[i]["defekt"] or (an and int(psu[i]["watt"]) != WATT):
			Build.set_led(led, true, Color(1.0, 0.6, 0.1))
		elif an:
			Build.set_led(led, true, Color(1.0, 0.6, 0.1))
		else:
			Build.set_led(led, false)
	if _power_led:
		Build.set_led(_power_led, an, Color(0.2, 1.0, 0.3))
		var warn := an and (not redundant() or temperatur_warnung())
		Build.set_led(_status_led, warn, Color(1.0, 0.6, 0.1))


func zuluft() -> float:
	if Game.get("serverraum") != null and Game.serverraum != null and he_unten > 0:
		return Game.serverraum.zuluft_he(he_unten + 1)
	return 22.0


func temperatur_warnung() -> bool:
	return zuluft() >= 32.0


func _ereignis(t: String) -> void:
	var s := 9 * 3600 + int(Game.fall.game_time) if Game.fall else 9 * 3600
	ereignisse.append(["%02d:%02d" % [s / 3600, (s / 60) % 60], t])


# ---------------------------------------------------------------- Bedienung

func taste() -> void:
	if an:
		an = false
		Game.add_time(60)
		_ereignis("Betriebssystem geordnet heruntergefahren")
		Game.msg("%s fährt herunter …" % server_name)
	else:
		einschalten()
	if Game.fall and Game.fall.has_method("server_taste"):
		Game.fall.server_taste(self, an)


func einschalten() -> bool:
	if an:
		return true
	if not psu_ok(0) and not psu_ok(1):
		Game.msg("Keine Reaktion: Kein Netzteil hat Strom.")
		return false
	an = true
	hart_aus = false
	Game.add_time(90)
	_ereignis("System eingeschaltet, POST bestanden%s" % ("" if redundant() else " – Warnung: Netzteil-Redundanz fehlt"))
	Game.msg("%s startet (POST, Betriebssystem) …" % server_name)
	return true


func hart_ausschalten() -> void:
	if not an:
		return
	an = false
	hart_aus = true
	_ereignis("System über die Ein-/Aus-Taste hart ausgeschaltet")
	if Game.fall and Game.fall.has_method("server_taste"):
		Game.fall.server_taste(self, false)


func _psu_prompt(i: int) -> String:
	if psu[i]["da"]:
		if psu_ports[i].plug:
			return "Netzteil %d (%s) – Kaltgerätekabel steckt · [F] Nahansicht" % [i + 1, psu_status(i)]
		return "Netzteil %d – [E] Entriegelung drücken und herausziehen · [F] Nahansicht" % (i + 1)
	return "Leerer Netzteilschacht %d – [E] Netzteil einsetzen%s" % [i + 1, "" if not vorrat.is_empty() else " (kein Ersatz da)"]


func _psu_info(i: int) -> String:
	var q: Dictionary = psu[i]
	if not q["da"]:
		return "Leerer Netzteilschacht %d. Ersatz muss demselben Typ entsprechen (%s)." % [i + 1, NETZTEIL["teil"]]
	var t := "Hot-Swap-Netzteil %d: %s\nLED: %s\n" % [i + 1, q["teil"], "grün (in Ordnung)" if psu_ok(i) else ("gelb/orange (Störung oder kein Eingang)" if psu_eingang(i) or an else "aus")]
	t += "Orange Griffe = im laufenden Betrieb tauschbar, solange das andere Netzteil versorgt.\nVor dem Ziehen: Kaltgerätekabel abziehen, dann Entriegelung drücken."
	return t


func psu_aktion(i: int) -> void:
	if psu[i]["da"]:
		herausziehen(i)
	else:
		einsetzen(i)


func herausziehen(i: int) -> bool:
	if not psu[i]["da"]:
		return false
	if psu_ports[i].plug:
		Game.msg("Erst das Kaltgerätekabel von Netzteil %d abziehen." % (i + 1))
		return false
	var q: Dictionary = psu[i].duplicate()
	ausgebaut.append(q)
	psu[i] = {"da": false, "defekt": false, "watt": 0, "teil": ""}
	(_psu_knoten[i].get_node("Korpus") as Node3D).visible = false
	psu_ports[i].visible = false
	psu_ports[i].collision_layer = 0
	Game.add_time(15, "schrauben")
	_ereignis("Netzteil %d entfernt" % (i + 1))
	Game.msg("Netzteil %d herausgezogen." % (i + 1))
	if Game.fall and Game.fall.has_method("server_psu"):
		Game.fall.server_psu(self, i, false, q)
	return true


func einsetzen(i: int, wahl := -1) -> bool:
	if psu[i]["da"]:
		return false
	if vorrat.is_empty():
		Game.msg("Kein Ersatznetzteil da (Karton vor dem Schrank).")
		return false
	if wahl < 0 and vorrat.size() > 1 and Game.hud:
		var opts: Array = []
		for k in vorrat.size():
			var kk := k
			opts.append([str(vorrat[k]["teil"]), func():
				Game.hud.close_dialog()
				einsetzen(i, kk)])
		opts.append(["Abbrechen", func(): Game.hud.close_dialog()])
		Game.hud.show_dialog("Netzteil einsetzen", "Welches Netzteil in Schacht %d?" % (i + 1), opts)
		return false
	var q: Dictionary = vorrat.pop_at(maxi(wahl, 0))
	q["da"] = true
	psu[i] = q
	(_psu_knoten[i].get_node("Korpus") as Node3D).visible = true
	psu_ports[i].visible = true
	psu_ports[i].collision_layer = 1
	Game.add_time(20, "schrauben")
	_ereignis("Netzteil %d eingesetzt: %s" % [i + 1, q["teil"]])
	Game.msg("Netzteil %d eingeschoben – Klick, eingerastet." % (i + 1))
	if Game.fall and Game.fall.has_method("server_psu"):
		Game.fall.server_psu(self, i, true, q)
	return true


# ---------------------------------------------------------------- Fernwartung

func bmc_text() -> String:
	var t := "Fernwartung (BMC) · %s · %s\n" % [server_name, modell]
	t += "Systemzustand: %s\n" % ("Ein" if an else ("Aus (Stromausfall)" if hart_aus else "Aus"))
	t += "Zulufttemperatur: %.0f °C%s\n\n" % [zuluft(), "  WARNUNG (ab 32 °C)" if temperatur_warnung() else ""]
	t += "Stromversorgung\n"
	for i in 2:
		var st := psu_status(i)
		t += "Netzteil %d: %s%s\n" % [i + 1, st, ("  · %s" % psu[i]["teil"]) if psu[i]["da"] else ""]
	t += "Redundanz: %s\n" % ("Vollständig redundant" if redundant() else "Redundanz verloren")
	t += "Leistungsaufnahme: %s\n\n" % ("%d W" % (590 if an else 18))
	t += "Netzwerk\n"
	for p in lan:
		t += "%s: %s\n" % [p.short_label, "Link 1 Gbit/s" if p.plug and p.plug.seated else "kein Link"]
	t += "\nEreignisprotokoll\n"
	var von := maxi(0, ereignisse.size() - 8)
	for k in range(ereignisse.size() - 1, von - 1, -1):
		t += "%s  %s\n" % [ereignisse[k][0], ereignisse[k][1]]
	return t
