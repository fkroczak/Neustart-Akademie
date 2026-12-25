class_name Klimageraet
extends Node3D
## Split-Klimagerät (Wandgerät, Kälteleistung 3,5 kW) im Serverraum mit Fernbedienung in der Wandhalterung.
## Hinter der Frontklappe sitzen zwei Luftfilter (Grobstaub). Ein zugesetzter Filter drosselt den Luftstrom auf etwa
## ein Drittel: Die Kälteleistung reicht nicht mehr, der Raum heizt sich auf. Mit zugesetztem Filter und Sollwert unter
## 18 °C vereist der Verdampfer (Störung E5, Gerät kühlt nicht mehr); nach 3 min aus taut er ab.
## Lokal: Rückseite an der Wand, Vorderseite (Ausblasgitter unten) zeigt nach -Z, Ursprung = Mitte der Rückwand.

const B := 0.9
const HH := 0.3
const T := 0.22
const VEREIST_SEK := 120.0
const ABTAU_SEK := 180.0

var an := true
var soll := 22.0
var filter := "sauber"         ## "sauber", "verschmutzt"
var filter_draussen := false   ## Filter entnommen (in der Hand bzw. am Sauger)
var klappe_offen := false
var vereist := false
var _vereist_t := 0.0
var _aus_t := 0.0
var _anzeige: Label3D
var _filter_led: MeshInstance3D
var _klappe: Clickable
var _filter_knoten: Clickable
var _filter_mesh: MeshInstance3D
var _schwenk: Node3D
var _key := ""


func _ready() -> void:
	var weiss := Color(0.93, 0.94, 0.95)
	Build.box(self, Vector3(B, HH, T), Vector3(0, 0, -T / 2), weiss)
	Build.box(self, Vector3(B - 0.04, 0.05, 0.01), Vector3(0, -HH / 2 + 0.04, -T - 0.003), Color(0.25, 0.26, 0.28))   # Ausblas
	_schwenk = Node3D.new()
	_schwenk.position = Vector3(0, -HH / 2 + 0.04, -T - 0.006)
	add_child(_schwenk)
	Build.box(_schwenk, Vector3(B - 0.06, 0.004, 0.04), Vector3(0, 0, -0.01), Color(0.85, 0.86, 0.87))
	_anzeige = Build.label(self, "22", Vector3(0.3, -0.02, -T - 0.002), 40, Color(0.3, 0.8, 1.0), 0.0008)
	_anzeige.rotation_degrees.y = 180
	_filter_led = Build.led(self, Vector3(0.24, -0.05, -T - 0.002), 0.004)
	var fl := Build.label(self, "FILTER", Vector3(0.24, -0.066, -T - 0.002), 16, Color(0.4, 0.4, 0.42), 0.0005)
	fl.rotation_degrees.y = 180
	var mk := Build.label(self, "Polarwind 35 (fiktiv)", Vector3(-0.3, -0.06, -T - 0.002), 20, Color(0.5, 0.5, 0.52), 0.0006)
	mk.rotation_degrees.y = 180
	# Frontklappe (oben angeschlagen)
	_klappe = Clickable.new()
	_klappe.display_name = "Frontklappe Klimagerät"
	_klappe.position = Vector3(0, HH / 2, -T - 0.004)
	add_child(_klappe)
	Build.box(_klappe, Vector3(B - 0.02, HH - 0.09, 0.008), Vector3(0, -(HH - 0.09) / 2, 0), weiss.lightened(0.02))
	Build.collider(_klappe, Vector3(B - 0.02, HH - 0.09, 0.02), Vector3(0, -(HH - 0.09) / 2, 0))
	_klappe.prompt_cb = func(_p): return "Klimagerät – [E] Frontklappe %s · [F] Nahansicht" % ("schließen" if klappe_offen else "öffnen")
	_klappe.on_interact = func(_p): klappe()
	_klappe.inspect_cb = func(): return info_text()
	# Luftfilter hinter der Klappe
	_filter_knoten = Clickable.new()
	_filter_knoten.display_name = "Luftfilter Klimagerät"
	_filter_knoten.position = Vector3(0, 0.03, -T + 0.01)
	add_child(_filter_knoten)
	_filter_mesh = Build.box(_filter_knoten, Vector3(B - 0.08, 0.14, 0.006), Vector3(0, 0, -0.004), Color(0.85, 0.86, 0.84))
	for i in 12:
		Build.box(_filter_mesh, Vector3(0.003, 0.13, 0.002), Vector3(-0.38 + i * 0.07, 0, -0.004), Color(0.6, 0.6, 0.6))
	Build.collider(_filter_knoten, Vector3(B - 0.08, 0.14, 0.02))
	_filter_knoten.collision_layer = 0
	_filter_knoten.prompt_cb = func(_p): return "Luftfilter (2 Stück) – [E] %s" % ("einsetzen" if filter_draussen else "herausziehen")
	_filter_knoten.on_interact = func(_p): filter_umschalten()
	_filter_knoten.inspect_cb = func(): return "Luftfilter: %s" % ("grau verfilzt, kaum noch luftdurchlässig – absaugen oder auswaschen." if filter == "verschmutzt" else "sauber.")
	_aktualisieren()


func leistung() -> float:
	if not an or vereist:
		return 0.0
	if filter == "verschmutzt" and not filter_draussen:
		return 0.35
	return 1.0


## Raumtemperatur, auf die sich der Serverraum mit dieser Kühlung einpendelt (°C).
func ziel() -> float:
	var l := leistung()
	if l <= 0.0:
		return 36.0
	return soll + (1.0 - l) * 14.0


func schritt(dt: float) -> void:
	if an and filter == "verschmutzt" and not filter_draussen and soll < 18.0 and not vereist:
		_vereist_t += dt
		if _vereist_t >= VEREIST_SEK:
			vereist = true
			if Game.fall and Game.fall.has_method("klima_geaendert"):
				Game.fall.klima_geaendert("vereist", true)
	if not an:
		_aus_t += dt
		if vereist and _aus_t >= ABTAU_SEK:
			vereist = false
			_vereist_t = 0.0
	else:
		_aus_t = 0.0
	_schwenk.rotation.x = (sin(Time.get_ticks_msec() / 1200.0) * 0.25 - 0.35) if an and not vereist else 0.0
	_aktualisieren()


func _aktualisieren() -> void:
	var t := "AUS" if not an else ("E5" if vereist else "%d" % int(soll))
	var key := t + filter + str(klappe_offen) + str(filter_draussen)
	if key == _key:
		return
	_key = key
	_anzeige.text = t
	_anzeige.modulate = Color(1.0, 0.45, 0.3) if vereist else Color(0.3, 0.8, 1.0)
	Build.set_led(_filter_led, filter == "verschmutzt" and an, Color(1.0, 0.6, 0.1))
	_klappe.rotation.x = deg_to_rad(-70.0) if klappe_offen else 0.0
	_filter_knoten.collision_layer = 1 if klappe_offen else 0
	_filter_mesh.visible = not filter_draussen
	_filter_mesh.material_override = Build.mat(Color(0.45, 0.43, 0.4) if filter == "verschmutzt" else Color(0.9, 0.91, 0.9))


func info_text() -> String:
	var t := "Split-Klimagerät Polarwind 35 (fiktiv), Kälteleistung 3,5 kW.\n"
	t += "Anzeige: %s\n" % ("aus" if not an else ("Störung E5 (Vereisungsschutz)" if vereist else "Sollwert %d °C" % int(soll)))
	t += "Filter-LED: %s\n" % ("leuchtet orange – Filter reinigen" if filter == "verschmutzt" and an else "aus")
	t += "Vor dem Öffnen der Frontklappe ausschalten (Fernbedienung). Filter alle 3 Monate absaugen oder auswaschen."
	return t


func klappe() -> void:
	if filter_draussen and klappe_offen:
		Game.msg("Erst die Filter wieder einsetzen.")
		return
	klappe_offen = not klappe_offen
	Game.add_time(8)
	_aktualisieren()
	if Game.fall and Game.fall.has_method("klima_geaendert"):
		Game.fall.klima_geaendert("klappe", klappe_offen)


func filter_umschalten() -> void:
	if not klappe_offen:
		return
	if filter_draussen:
		filter_draussen = false
		Game.add_time(20, "reinigen")
		Game.msg("Filter eingesetzt.")
	else:
		filter_draussen = true
		Game.add_time(15, "reinigen")
		Game.msg("Filter herausgezogen%s" % (" – grau und verfilzt." if filter == "verschmutzt" else "."))
	_aktualisieren()
	if Game.fall and Game.fall.has_method("klima_geaendert"):
		Game.fall.klima_geaendert("filter_draussen", filter_draussen)


## Entnommene Filter absaugen (Werkstattsauger).
func filter_reinigen() -> bool:
	if not filter_draussen:
		Game.msg("Die Filter stecken noch im Klimagerät.")
		return false
	if filter == "sauber":
		Game.msg("Die Filter sind schon sauber.")
		return false
	filter = "sauber"
	Game.add_time(180, "reinigen")
	Game.msg("Filter abgesaugt: wieder hell und luftdurchlässig.")
	_aktualisieren()
	if Game.fall and Game.fall.has_method("klima_geaendert"):
		Game.fall.klima_geaendert("gereinigt", true)
	return true


func fernbedienung() -> void:
	var t := "Klimagerät: %s\nSollwert: %d °C · Betriebsart Kühlen · Lüfter Auto\nFilter-LED: %s" % [
		"aus" if not an else ("STÖRUNG E5 – Vereisungsschutz, kühlt nicht" if vereist else "ein"), int(soll),
		"orange (Filter reinigen)" if filter == "verschmutzt" else "aus"]
	var opts: Array = [
		["Ein/Aus", func():
			an = not an
			Game.add_time(3)
			_aktualisieren()
			if Game.fall and Game.fall.has_method("klima_geaendert"):
				Game.fall.klima_geaendert("an", an)
			fernbedienung()],
		["Sollwert −1 °C", func():
			sollwert(soll - 1.0)
			fernbedienung()],
		["Sollwert +1 °C", func():
			sollwert(soll + 1.0)
			fernbedienung()],
		["Schließen", func(): Game.hud.close_dialog()],
	]
	Game.hud.show_dialog("Fernbedienung Klimagerät", t, opts)


func sollwert(w: float) -> void:
	soll = clampf(w, 16.0, 30.0)
	Game.add_time(2)
	_aktualisieren()
	if Game.fall and Game.fall.has_method("klima_geaendert"):
		Game.fall.klima_geaendert("soll", true)
