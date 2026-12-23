class_name Kabeltester
extends Node3D
## Netzwerk-Kabeltester (Master + Remote-Einheit) auf der Werkbank: beide Enden eines Patchkabels
## einstecken, [E] am Master prüft Adern 1–8 der Reihe nach (Durchgang, Vertauschung, Kurzschluss).
## Lokal (als Kind einer Werkbank): Ursprung auf der Matte, y = 0 = Mattenoberkante; Buchsen zeigen
## zum Spieler (lokal −Z, Werkbank-Vorderkante).

var master: Port
var remote: Port
var getestet := 0              ## Anzahl Prüfungen eines vollständigen Kabels
var _anzeige: Label3D
var _leds: Array = []


func _ready() -> void:
	# Master: 70 × 30 × 120 mm, Display oben
	var m := Clickable.new()
	m.display_name = "Kabeltester (Master)"
	add_child(m)
	Build.box(m, Vector3(0.07, 0.03, 0.12), Vector3(0, 0.015, 0), Color(0.95, 0.55, 0.1))
	Build.box(m, Vector3(0.05, 0.002, 0.03), Vector3(0, 0.031, 0.01), Color(0.1, 0.14, 0.12))
	for i in 8:
		_leds.append(Build.led(m, Vector3(-0.0245 + i * 0.007, 0.031, 0.04), 0.0022))
		_leds[i].rotation_degrees.x = -90
	_anzeige = Build.label(m, "LAN-TEST", Vector3(0, 0.0325, 0.01), 22, Color(0.5, 0.9, 0.6), 0.0004)
	_anzeige.rotation_degrees.x = -90
	_anzeige.rotation_degrees.y = 180
	Build.collider(m, Vector3(0.07, 0.03, 0.12), Vector3(0, 0.015, 0))
	m.prompt_cb = func(_p): return "Kabeltester – [E] Kabel prüfen"
	m.on_interact = func(_p): pruefen()
	m.inspect_text = "Netzwerk-Kabeltester: Master und Remote-Einheit. Beide Enden des Kabels einstecken, dann prüft der Tester Ader 1 bis 8 nacheinander.\nLeuchten alle acht LEDs an beiden Geräten in derselben Reihenfolge, ist das Kabel durchgängig und richtig belegt (T568B)."
	master = _buchse(m, "Kabeltester Master – RJ45", "M", Vector3(0, 0.015, -0.0605))
	# Remote-Einheit daneben
	var r := Node3D.new()
	r.position = Vector3(-0.09, 0, 0)
	add_child(r)
	Build.box(r, Vector3(0.045, 0.025, 0.07), Vector3(0, 0.0125, 0), Color(0.95, 0.55, 0.1))
	var rl := Build.label(r, "REMOTE", Vector3(0, 0.026, 0.01), 20, Color(0.1, 0.1, 0.1), 0.0004)
	rl.rotation_degrees.x = -90
	rl.rotation_degrees.y = 180
	remote = _buchse(r, "Kabeltester Remote – RJ45", "R", Vector3(0, 0.0125, -0.0355))


func _buchse(parent: Node3D, lbl: String, kurz: String, pos: Vector3) -> Port:
	var p := Port.new()
	p.port_type = "rj45"
	p.label_text = lbl
	p.display_name = lbl
	p.short_label = kurz
	p.device = self
	p.info = "Prüfbuchse des Kabeltesters. Ein Ende des Patchkabels hier, das andere in die zweite Einheit."
	p.position = pos
	p.rotation_degrees.y = 180
	parent.add_child(p)
	p.build_face(Vector2(0.016, 0.013), Color(0.03, 0.03, 0.03))
	return p


## Ergebnis der Prüfung als Text; "" = kein vollständiges Kabel eingesteckt.
func ergebnis() -> String:
	if master.plug == null or remote.plug == null:
		return ""
	if master.plug.cable != remote.plug.cable:
		return "anders"
	return "ok"


func pruefen() -> void:
	match ergebnis():
		"":
			Game.msg("Kabeltester: Ein Ende in den Master (M), das andere in die Remote-Einheit (R) stecken.")
			return
		"anders":
			Game.msg("Kabeltester: Master und Remote stecken an zwei verschiedenen Kabeln – kein Durchgang.")
			return
	Game.add_time(20, "netz")
	getestet += 1
	var offen: Array = master.plug.cable.adern_offen
	if not offen.is_empty():
		for i in 8:
			Build.set_led(_leds[i], not (i + 1) in offen, Color(0.2, 1.0, 0.3))
		var adern := ", ".join(offen.map(func(a): return str(a)))
		_anzeige.text = "OPEN %s" % adern
		Game.msg("Kabeltester: Ader %s ohne Durchgang (LED bleibt dunkel) – das Patchkabel ist defekt." % adern)
		if Game.fall:
			Game.fall.log_event("Kabeltester: Patchkabel defekt – Ader %s unterbrochen" % adern)
			if Game.fall.has_method("kabel_defekt"):
				Game.fall.kabel_defekt(offen)
		return
	for l in _leds:
		Build.set_led(l, true, Color(0.2, 1.0, 0.3))
	_anzeige.text = "1–8 OK"
	Game.msg("Kabeltester: Adern 1–8 durchgängig, richtige Reihenfolge, kein Kurzschluss – das Patchkabel ist in Ordnung.")
	if Game.fall:
		Game.fall.log_event("Kabeltester: Patchkabel geprüft – Adern 1–8 durchgängig, in Ordnung")
		if Game.fall.has_method("kabel_geprueft"):
			Game.fall.kabel_geprueft()
