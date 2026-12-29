class_name Serverraum
extends Node3D
## Serverraum hinter der linken Werkstattwand (Kapitel 7, ab 7.8): Brandschutztür T30 in der Wand x = -5 (z 2,95 … 3,85),
## freistehendes Rack 02 (42 HE) mit Kaltgang vorn und Warmgang hinten, Split-Klimagerät mit Fernbedienung,
## Umgebungsmonitor (Temperatur Zuluft/Abluft, Weboberfläche https://10.99.0.8), Werkstattsauger, Rollwagen.
## Temperaturmodell: Der Raum pendelt sich auf Klimageraet.ziel() ein (Zeitkonstante TAU); offene Höheneinheiten im
## Rack (Rack42.luecken()) lassen Abluft zurück nach vorn strömen, oben stärker als unten (zuluft_he()).
## Koordinaten sind Weltkoordinaten: Raum x -8,6 … -5,05, z 0,2 … 4,0. Rack 02 bei (-6,8; 1,9), Front nach +Z.

const X0 := -8.6
const X1 := -5.05
const Z0 := 0.2
const Z1 := 4.0
const TUER_Z0 := 2.95
const TUER_Z1 := 3.85
const TUER_H := 2.1
const TAU := 300.0
const RACK_POS := Vector3(-6.8, 0, 1.9)
const WAGEN_POS := Vector3(-7.85, 0, 3.35)
const WAGEN_H := 0.85
const ALARM := 27.0            ## Alarmgrenze Zuluft (ASHRAE empfohlen 18–27 °C)

var rack: Rack42
var klima: Klimageraet
var raum := 22.0               ## Kaltgang, Zuluft unten am Rack (°C)
var tuer_offen := false
var verkeilt := false          ## Tür mit Keil offen gehalten (Brandschutz!)
var mail_alarm := false        ## Umgebungsmonitor: E-Mail an die Werkstatt bei Grenzwertverletzung
var verlauf: Array = []        ## [Spielzeit, Zuluft oben] je Minute
var _tuer: Clickable
var _tuer_scharnier: Node3D
var _monitor_anzeige: Label3D
var _sensor_led: MeshInstance3D
var _t_verlauf := 0.0
var uhr := 0.0                  ## Sekunden seit Arbeitsbeginn (folgt Fall1.game_time)
var _anz_key := ""


func _ready() -> void:
	Game.serverraum = self
	_raum()
	_tuer_bauen()
	rack = Rack42.new()
	rack.position = RACK_POS
	rack.rotation.y = PI
	add_child(rack)
	klima = Klimageraet.new()
	klima.position = Vector3(X0 + 0.01, 2.35, 2.7)
	klima.rotation.y = -PI / 2
	add_child(klima)
	_fernbedienung()
	_umgebungsmonitor()
	_sauger()
	_wagen()
	_details()


func _exit_tree() -> void:
	if Game.serverraum == self:
		Game.serverraum = null


# ---------------------------------------------------------------- Temperatur

func _process(delta: float) -> void:
	if Game.fall and not Game.fall.finished:
		_nachziehen()
	else:
		schritt(delta * Game.speed)


## Folgt der Spielzeit des Falls: auch Handgriffe, die Zeit kosten (Filter reinigen),
## lassen den Raum weiter warm werden oder abkühlen. Große Sprünge in 10-s-Schritten.
func _nachziehen() -> void:
	var dt: float = Game.fall.game_time - uhr
	if dt < 0.0:                 # neuer Fall: Uhr beginnt von vorn
		uhr = Game.fall.game_time
		_t_verlauf = 0.0
		return
	while dt > 10.0:
		schritt(10.0)
		dt -= 10.0
	if dt > 0.0:
		schritt(dt)


func schritt(dt: float) -> void:
	klima.schritt(dt)
	var z := klima.ziel() + (0.6 if verkeilt else 0.0)
	raum += (z - raum) * (1.0 - exp(-dt / TAU))
	uhr += dt
	_t_verlauf += dt
	if _t_verlauf >= 60.0:
		_t_verlauf = 0.0
		verlauf.append([uhr, zuluft_he(38)])
		if verlauf.size() > 30:
			verlauf.pop_front()
	_anzeige()


## Spielzeit vorspulen (Tests): Temperatur in 10-s-Schritten weiterrechnen.
func vorspulen(sek: float) -> void:
	if Game.fall and not Game.fall.finished:
		Game.fall.add_time(sek)
		_nachziehen()
		return
	var t := 0.0
	while t < sek:
		schritt(10.0)
		t += 10.0


## Zulufttemperatur vor HE u (vorn am Rack).
func zuluft_he(u: int) -> float:
	var n := mini(rack.luecken().size(), 10) if rack else 0
	return raum + n * 0.9 * (0.3 + 0.7 * float(u) / Rack42.ANZ)


func abluft() -> float:
	return zuluft_he(20) + 13.0


func alarm() -> bool:
	return zuluft_he(38) >= ALARM


func _anzeige() -> void:
	var t := "Zuluft %.1f °C\nAbluft %.1f °C" % [zuluft_he(38), abluft()]
	if t == _anz_key:
		return
	_anz_key = t
	_monitor_anzeige.text = t
	Build.set_led(_sensor_led, true, Color(1.0, 0.25, 0.2) if alarm() else Color(0.2, 1.0, 0.3))


func web_text() -> String:
	var t := "Umgebungsmonitor Serverraum (https://10.99.0.8)\n"
	t += "Sensor 1 Zuluft oben (Rack 02, HE 38): %.1f °C   Grenzwert %.0f °C\n" % [zuluft_he(38), ALARM]
	t += "Sensor 2 Zuluft unten (Rack 02, HE 5): %.1f °C\n" % zuluft_he(5)
	t += "Sensor 3 Abluft hinten: %.1f °C · Luftfeuchte 41 %%\n" % abluft()
	t += "Status: %s\n" % ("ALARM – Zuluft über dem Grenzwert" if alarm() else "in Ordnung")
	t += "E-Mail-Benachrichtigung: %s\n\n" % ("an werkstatt@neustart-akademie.example" if mail_alarm else "deaktiviert")
	t += "Verlauf Zuluft oben (je Minute, Arbeitszeit)\n"
	if verlauf.is_empty():
		t += "(noch keine Messwerte seit Arbeitsbeginn)\n"
	else:
		var von := maxi(0, verlauf.size() - 10)
		for k in range(von, verlauf.size()):
			t += "%s  %.1f °C\n" % [Fall1.mmss(verlauf[k][0]), verlauf[k][1]]
	return t


# ---------------------------------------------------------------- Aufbau

func _raum() -> void:
	var wand := Color(0.86, 0.87, 0.86)
	var w := X1 - X0
	var d := Z1 - Z0
	var mx := (X0 + X1) / 2
	var mz := (Z0 + Z1) / 2
	var boden := Build.solid(self, Vector3(w + 0.1, 0.1, d), Vector3(mx, -0.05, mz), Color(0.55, 0.57, 0.6))
	boden.get_child(0).material_override = Tex.mat("tiles", 0.6)
	Build.solid(self, Vector3(0.1, 3.0, d + 0.1), Vector3(X0 - 0.05, 1.5, mz), wand)
	Build.solid(self, Vector3(w + 0.2, 3.0, 0.1), Vector3(mx, 1.5, Z0 - 0.05), wand)
	Build.solid(self, Vector3(w + 0.2, 3.0, 0.1), Vector3(mx, 1.5, Z1 + 0.05), wand)
	Build.box_m(self, Vector3(w + 0.2, 0.04, d + 0.2), Vector3(mx, 3.02, mz), Tex.mat("ceiling", 0.625))
	for z in [1.2, 3.0]:
		Build.box(self, Vector3(0.6, 0.012, 0.6), Vector3(-6.8, 2.995, z), Color(0.97, 0.98, 1.0), 1.6)
	var o := OmniLight3D.new()
	o.position = Vector3(-6.8, 2.7, 2.2)
	o.omni_range = 4.5
	o.light_energy = 0.9
	add_child(o)
	# Bodenmarkierung Kaltgang (blau) und Warmgang (rot)
	Build.box(self, Vector3(1.4, 0.003, 0.05), Vector3(-6.8, 0.0015, 2.55), Color(0.2, 0.45, 0.9))
	Build.box(self, Vector3(1.4, 0.003, 0.05), Vector3(-6.8, 0.0015, 1.25), Color(0.85, 0.25, 0.2))
	var kg := Build.label(self, "KALTGANG", Vector3(-6.8, 0.004, 2.75), 48, Color(0.25, 0.5, 0.95), 0.0016)
	kg.rotation_degrees.x = -90
	var wg := Build.label(self, "WARMGANG", Vector3(-6.8, 0.004, 1.0), 48, Color(0.9, 0.3, 0.25), 0.0016)
	wg.rotation_degrees.x = -90
	wg.rotation_degrees.z = 180
	# Rahmen der Türöffnung (beide Seiten)
	var rc := Color(0.5, 0.52, 0.55)
	for z in [TUER_Z0 - 0.03, TUER_Z1 + 0.03]:
		Build.box(self, Vector3(0.14, TUER_H, 0.06), Vector3(X1, TUER_H / 2, z), rc)
	Build.box(self, Vector3(0.14, 0.06, TUER_Z1 - TUER_Z0 + 0.12), Vector3(X1, TUER_H + 0.03, (TUER_Z0 + TUER_Z1) / 2), rc)


func _tuer_bauen() -> void:
	_tuer_scharnier = Node3D.new()
	_tuer_scharnier.position = Vector3(X1 + 0.06, 0, TUER_Z1)
	add_child(_tuer_scharnier)
	_tuer = Clickable.new()
	_tuer.display_name = "Tür Serverraum"
	_tuer_scharnier.add_child(_tuer)
	var bz := TUER_Z1 - TUER_Z0 - 0.01
	Build.box(_tuer, Vector3(0.05, TUER_H - 0.01, bz), Vector3(0, TUER_H / 2, -bz / 2), Color(0.62, 0.64, 0.66))
	Build.box(_tuer, Vector3(0.06, 0.03, 0.14), Vector3(0, 1.05, -bz + 0.1), Color(0.75, 0.76, 0.78))
	Build.box(_tuer, Vector3(0.07, 0.03, 0.14), Vector3(0, 1.05, -bz + 0.1), Color(0.75, 0.76, 0.78))
	Build.collider(_tuer, Vector3(0.06, TUER_H - 0.01, bz), Vector3(0, TUER_H / 2, -bz / 2))
	for s in [1, -1]:
		var x: float = s * 0.03
		Build.box(_tuer, Vector3(0.002, 0.16, 0.36), Vector3(x, 1.55, -bz / 2), Color(0.95, 0.95, 0.95))
		var l := Build.label(_tuer, "SERVERRAUM\nZutritt nur für IT-Personal\nT30-Brandschutztür – nicht aufkeilen", Vector3(x * 1.05, 1.55, -bz / 2), 28, Color(0.75, 0.1, 0.08), 0.0009)
		l.rotation_degrees.y = 90 if s > 0 else -90
	_tuer.prompt_cb = func(_p): return "Tür Serverraum – [E] %s%s" % ["schließen" if tuer_offen else "öffnen", " · [R] mit Keil offen halten" if tuer_offen and not verkeilt else (" · [R] Keil entfernen" if verkeilt else "")]
	_tuer.on_interact = func(_p): tuer()
	_tuer.on_alt = func(_p): keil()
	_tuer.inspect_text = "Brandschutztür T30 mit Obentürschließer. Sie muss selbsttätig schließen: Aufkeilen ist verboten (Brandschutz, Zutrittsschutz), und die Klimaanlage kühlt dann die Werkstatt mit."


func tuer() -> void:
	tuer_offen = not tuer_offen
	if not tuer_offen:
		verkeilt = false
	var tw := create_tween()
	tw.tween_property(_tuer_scharnier, "rotation:y", -deg_to_rad(95.0) if tuer_offen else 0.0, 0.6)
	Game.add_time(3)


func keil() -> void:
	if not tuer_offen and not verkeilt:
		return
	verkeilt = not verkeilt
	Game.msg("Türkeil %s." % ("untergeschoben – die Tür bleibt offen" if verkeilt else "entfernt"))
	if Game.fall and Game.fall.has_method("tuer_verkeilt"):
		Game.fall.tuer_verkeilt(verkeilt)


func tuer_setzen(offen: bool) -> void:
	tuer_offen = offen
	_tuer_scharnier.rotation.y = -deg_to_rad(95.0) if offen else 0.0


func _fernbedienung() -> void:
	var f := Clickable.new()
	f.display_name = "Fernbedienung Klimagerät"
	f.position = Vector3(X0 + 0.02, 1.4, 3.55)
	f.rotation.y = -PI / 2
	add_child(f)
	Build.box(f, Vector3(0.07, 0.17, 0.02), Vector3(0, 0, -0.01), Color(0.92, 0.92, 0.93))
	Build.box(f, Vector3(0.05, 0.035, 0.002), Vector3(0, 0.05, -0.021), Color(0.35, 0.55, 0.6), 0.5)
	for i in 6:
		Build.box(f, Vector3(0.014, 0.01, 0.003), Vector3(-0.015 + (i % 2) * 0.03, 0.0 - (i / 2) * 0.025, -0.021), Color(0.6, 0.62, 0.65))
	Build.collider(f, Vector3(0.08, 0.18, 0.03), Vector3(0, 0, -0.01))
	f.prompt_cb = func(_p): return "Fernbedienung Klimagerät – [E] bedienen"
	f.on_interact = func(_p): klima.fernbedienung()
	f.inspect_text = "Fernbedienung in der Wandhalterung: Ein/Aus, Sollwert, Betriebsart."


func _umgebungsmonitor() -> void:
	var m := Clickable.new()
	m.display_name = "Umgebungsmonitor"
	m.position = Vector3(X1 - 0.06, 1.5, 1.2)
	m.rotation.y = PI / 2
	add_child(m)
	Build.box(m, Vector3(0.2, 0.12, 0.04), Vector3(0, 0, 0.02), Color(0.18, 0.19, 0.2))
	Build.box(m, Vector3(0.15, 0.06, 0.002), Vector3(0, 0.012, -0.001), Color(0.05, 0.08, 0.06))
	_monitor_anzeige = Build.label(m, "", Vector3(0, 0.012, -0.003), 22, Color(0.4, 1.0, 0.5), 0.0006)
	_monitor_anzeige.rotation_degrees.y = 180
	_sensor_led = Build.led(m, Vector3(0.08, -0.04, -0.002), 0.004)
	var l := Build.label(m, "Umgebungsmonitor · 10.99.0.8", Vector3(0, -0.04, -0.002), 16, Color(0.8, 0.8, 0.8), 0.0005)
	l.rotation_degrees.y = 180
	Build.collider(m, Vector3(0.2, 0.12, 0.04), Vector3(0, 0, 0.02))
	m.prompt_cb = func(_p): return "Umgebungsmonitor – [F] Nahansicht (Weboberfläche am Werkstatt-PC)"
	m.inspect_cb = func(): return "Umgebungsmonitor mit drei Fühlern (Zuluft oben/unten vorn am Rack, Abluft hinten).\n%s\nGrenzwert Zuluft %.0f °C. Details und E-Mail-Benachrichtigung über die Weboberfläche am Werkstatt-PC." % [_monitor_anzeige.text, ALARM]
	# Fühler an der Fronttür (oben, unten) und hinten (nur Optik)
	for p in [Vector3(-0.24, 1.8, -0.505), Vector3(-0.24, 0.3, -0.505), Vector3(0.0, 1.6, 0.505)]:
		Build.box(rack, Vector3(0.02, 0.02, 0.012), p, Color(0.9, 0.9, 0.9))


func _sauger() -> void:
	var s := Clickable.new()
	s.display_name = "Werkstattsauger"
	s.position = Vector3(X1 - 0.35, 0, Z0 + 0.45)
	add_child(s)
	Build.cylinder(s, 0.18, 0.45, Vector3(0, 0.27, 0), Color(0.85, 0.65, 0.1))
	Build.cylinder(s, 0.17, 0.06, Vector3(0, 0.52, 0), Color(0.15, 0.15, 0.16))
	Build.box(s, Vector3(0.03, 0.5, 0.03), Vector3(0.12, 0.8, 0), Color(0.15, 0.15, 0.16))
	Build.box(s, Vector3(0.16, 0.03, 0.05), Vector3(0.12, 1.05, 0), Color(0.2, 0.2, 0.22))
	Build.collider(s, Vector3(0.36, 0.6, 0.36), Vector3(0, 0.3, 0))
	s.prompt_cb = func(_p): return "Werkstattsauger – [E] %s" % ("Klimafilter absaugen" if klima.filter_draussen else "(nichts zu saugen)")
	s.on_interact = func(_p): klima.filter_reinigen()
	s.inspect_text = "Werkstattsauger mit Bürstendüse – zum Reinigen von Lüftern und Klimafiltern."


func _wagen() -> void:
	var c := WAGEN_POS
	for h in [0.25, WAGEN_H]:
		Build.solid(self, Vector3(0.6, 0.03, 0.8), c + Vector3(0, h - 0.015, 0), Color(0.5, 0.52, 0.55))
	for dx in [-0.28, 0.28]:
		for dz in [-0.38, 0.38]:
			Build.box(self, Vector3(0.025, WAGEN_H, 0.025), c + Vector3(dx, WAGEN_H / 2, dz), Color(0.3, 0.3, 0.32))
	Game.surfaces.append([Rect2(c.x - 0.3, c.z - 0.4, 0.6, 0.8), WAGEN_H])


func _details() -> void:
	# CO2-Löscher neben der Tür, Rauchmelder, Belegungsplan an der Wand
	Build.cylinder(self, 0.07, 0.5, Vector3(X1 - 0.12, 0.35, Z1 - 0.15), Color(0.8, 0.1, 0.08))
	Build.cylinder(self, 0.06, 0.03, Vector3(-6.8, 2.985, 2.2), Color(0.95, 0.95, 0.95))
	var plan := Clickable.new()
	plan.display_name = "Belegungsplan Rack 02"
	plan.position = Vector3(X0 + 0.01, 1.5, 1.2)
	plan.rotation.y = -PI / 2
	add_child(plan)
	Build.box(plan, Vector3(0.3, 0.42, 0.004), Vector3(0, 0, -0.002), Color(0.97, 0.97, 0.95))
	var pl := Build.label(plan, "BELEGUNG RACK 02\n41 Patchpanel (Uplink Rack 01)\n40 Kabelführung\n39 Switch 2 (Ports hinten)\n12–38 frei\n10–11 reserviert: SRV-FS02\n8–9 NAS SICH02\n6–7 SRV-HV01\n4–5 frei\n1–3 USV 3000 VA\n\nPDU A = USV · PDU B = Netz\nSchwere Geräte unten!", Vector3(0, 0, -0.005), 26, Color(0.1, 0.1, 0.15), 0.0007)
	pl.rotation_degrees.y = 180
	Build.collider(plan, Vector3(0.3, 0.42, 0.01))
	plan.prompt_cb = func(_p): return "Belegungsplan Rack 02 – [F] lesen"
	plan.inspect_cb = func(): return pl.text + ("\n" + Game.fall.belegungsplan_extra() if Game.fall and Game.fall.has_method("belegungsplan_extra") else "")
