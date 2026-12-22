class_name GpuStrom
extends Node3D
## Zusatzstrom der Grafikkarte im Gaming-PC (Auftrag 2.5): 12V-2x6-Stecker (16-polig: 12 Leistungs-
## kontakte, 4 Sense-Kontakte) an der Oberkante der Karte. Die Sense-Kontakte sind beim 12V-2x6 um
## etwa 1,5 mm kürzer als die Leistungskontakte (PCI-SIG CEM 5.1, ATX 3.1): Steckt der Stecker nicht
## ganz, meldet die Karte „kein Kabel“ und startet nicht. Das Board findet dann keine Grafikausgabe
## (Debug-LED VGA, AMI-Signalton 1× lang, 3× kurz). Die Karte zeigt das mit einer roten LED am Stecker.
## Koordinaten: lokal zur Grafikkarte (Mitte des Kühlers), +Y = Oberkante, −Z = zur Gehäusefront.

## Stecker vollständig eingerastet
var sitzt := true
## Sichtprüfung des Steckers bei sitzendem Fehler gemacht (Befund für die Bewertung)
var befund := false

var pc: GamingPC
var _stecker: MeshInstance3D
var _led: MeshInstance3D

const ROT := Color(1.0, 0.15, 0.1)


func baue(p: GamingPC) -> void:
	pc = p
	var schwarz := Color(0.05, 0.05, 0.05)
	var pos := Vector3(0.02, 0.0, -0.12)
	# Buchse auf der Platine (Mitte der Karte), 16-polig
	Build.box(self, Vector3(0.021, 0.006, 0.0085), pos + Vector3(0, 0.023, 0), schwarz)
	var c := Clickable.new()
	c.display_name = "12V-2x6-Stecker (Grafikkarte)"
	c.position = pos + Vector3(0, 0.03, 0)
	add_child(c)
	_stecker = Build.box(c, Vector3(0.0205, 0.011, 0.0083), Vector3.ZERO, Color(0.08, 0.08, 0.09))
	# Kabelstrang mit 12 Adern nach oben
	for i in 4:
		Build.box(_stecker, Vector3(0.004, 0.03, 0.006), Vector3(-0.0075 + i * 0.005, 0.02, 0), schwarz)
	Build.collider(c, Vector3(0.03, 0.03, 0.02))
	c.prompt_cb = func(_p): return "12V-2x6-Stecker (Grafikkarte) – %s" % ("sitzt fest" if sitzt else "[E] bis zum Einrasten eindrücken")
	c.on_interact = func(_p): einrasten()
	c.inspect_cb = _inspect
	_led = Build.led(self, pos + Vector3(0.0105, 0.023, 0.012), 0.0035)
	set_sitzt(true)


## Clickable am Stecker (die Verkabelung übernimmt Abziehen und Aufsetzen).
func stecker_clickable() -> Clickable:
	return _stecker.get_parent()


func _inspect() -> String:
	if not sitzt:
		befund = true
	var s := "12V-2x6-Stecker, 16-polig (12 Leistungs- und 4 Sense-Kontakte), Zusatzstrom der Grafikkarte, bis 600 W.\n"
	s += "Die Sense-Kontakte sind kürzer: Nur ein ganz eingerasteter Stecker meldet der Karte, dass ein Kabel steckt.\n"
	s += "Ein halb steckender Stecker kann unter Last heiß werden – immer bis zum Klick eindrücken, kein Spalt.\n"
	if sitzt:
		s += "Zustand: eingerastet, kein Spalt zwischen Stecker und Buchse"
	else:
		s += "Zustand: NICHT eingerastet – rund 2 mm Spalt, die Rastnase steht hoch%s" % (", rote LED an der Karte leuchtet" if pc.state != OfficePC.S.OFF else "")
	return s


func set_sitzt(s: bool) -> void:
	sitzt = s
	if s and pc and pc.verkabelung:
		pc.verkabelung.gpu_ab = false
	if _stecker:
		_stecker.position = Vector3(0, 0.0 if s else 0.002, 0)
		_stecker.rotation_degrees.x = 0.0 if s else 4.0
	led_aktualisieren()


func led_aktualisieren() -> void:
	if _led:
		Build.set_led(_led, not sitzt and pc != null and pc.state != OfficePC.S.OFF, ROT)


func einrasten() -> void:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return
	pc.eingriff.emit("gpu_strom")
	if sitzt:
		Game.msg("Der 12V-2x6-Stecker sitzt bereits fest.")
		return
	set_sitzt(true)
	Game.add_time(15)
	if Game.fall:
		Game.fall.log_event("12V-2x6-Stecker der Grafikkarte eingerastet")
	Game.msg("Klick – 12V-2x6-Stecker sitzt bündig, kein Spalt mehr.")
