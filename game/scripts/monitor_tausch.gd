class_name MonitorTausch
extends Node3D
## Monitortausch an einer Werkbank (6.12): Taschenlampe auf der Arbeitsfläche (schräg ans Panel halten: Ist das
## Bild bei ausgefallener Hintergrundbeleuchtung schwach erkennbar?) und Karton mit Ersatzmonitor vor der Werkbank.
## Getauscht wird nur, wenn am Monitor kein Kabel mehr steckt (Kaltgerätekabel und Bildkabel ab); danach gehen die
## Kabel wieder an das Ersatzgerät. Kind der Werkbank, Koordinaten lokal zur Werkbank (+X aus Spielersicht links,
## Arbeitsfläche bei y = Workbench.TOP, Vorderkante bei z ≈ −0,35).

var monitor: Monitor
var getauscht := false
var lampe_an := false
var _karton_text: Label3D


func baue(bank: Workbench) -> MonitorTausch:
	monitor = bank.monitor
	position = Vector3.ZERO
	bank.add_child(self)
	_lampe()
	_karton()
	return self


func _lampe() -> void:
	var c := Clickable.new()
	c.display_name = "Taschenlampe"
	c.position = Vector3(0.05, Workbench.TOP + 0.015, -0.2)
	add_child(c)
	Build.cylinder(c, 0.013, 0.14, Vector3.ZERO, Color(0.12, 0.12, 0.13), true)
	Build.cylinder(c, 0.018, 0.03, Vector3(0, 0, -0.075), Color(0.3, 0.3, 0.32), true)
	Build.collider(c, Vector3(0.04, 0.04, 0.17))
	c.prompt_cb = func(_p): return "Taschenlampe – [E] %s" % ("wieder weglegen" if lampe_an else "schräg an den Bildschirm halten")
	c.on_interact = func(_p): lampe()
	c.inspect_text = "LED-Taschenlampe. Trick bei dunklem Bildschirm: Licht schräg auf das Panel halten. Ist das Bild schwach erkennbar, arbeitet das LCD – nur die Hintergrundbeleuchtung (LED-Streifen bzw. ihr Treiber auf dem Netzteil-Board) ist ausgefallen."


func lampe() -> void:
	lampe_an = not lampe_an
	monitor.beleuchtet = lampe_an
	monitor.refresh(Game.pc)
	Game.add_time(10)
	if lampe_an:
		var bild := monitor.licht_defekt and monitor.has_power() and monitor.shown.split("|")[0] in ["post", "boot", "desktop", "bios"]
		Game.msg("Im Licht der Taschenlampe: %s" % ("schwach der Desktop von Fenster OS zu erkennen – das Panel zeigt ein Bild." if bild else "nichts zu erkennen."))
		if Game.fall and Game.fall.has_method("taschenlampe"):
			Game.fall.taschenlampe(bild)


func _karton() -> void:
	var c := Clickable.new()
	c.display_name = "Karton Ersatzmonitor"
	c.position = Vector3(-0.55, 0.2, -0.75)
	add_child(c)
	Build.box(c, Vector3(0.68, 0.4, 0.16), Vector3.ZERO, Color(0.62, 0.48, 0.3))
	Build.collider(c, Vector3(0.68, 0.4, 0.16))
	_karton_text = Build.label(c, "Ersatzmonitor 24\" · gleiches Modell", Vector3(0, 0.05, -0.082), 32, Color(0.15, 0.1, 0.05), 0.0008)
	_karton_text.rotation_degrees.y = 180
	c.prompt_cb = func(_p): return "Karton – %s" % ("defekter Monitor (Garantie/RMA)" if getauscht else "[E] Monitor gegen Ersatzgerät tauschen")
	c.on_interact = func(_p): tauschen()
	c.inspect_text = "Ersatzmonitor gleichen Modells (Lagerbestand). Tausch nur ohne Kabel: Kaltgerätekabel und Bildkabel vorher abziehen, danach am Ersatzgerät wieder anschließen."


func kabel_dran() -> int:
	var n := 0
	if monitor.power_port.plug != null:
		n += 1
	for p in monitor.ports:
		if p.plug != null:
			n += 1
	return n


func tauschen() -> bool:
	if getauscht:
		return false
	if kabel_dran() > 0:
		Game.msg("Am Monitor stecken noch %d Kabel. Erst Kaltgerätekabel und Bildkabel abziehen ([R] schwenkt den Monitor)." % kabel_dran())
		return false
	getauscht = true
	monitor.licht_defekt = false
	monitor.beleuchtet = false
	lampe_an = false
	Game.add_time(300)
	_karton_text.text = "DEFEKT – Hintergrundbeleuchtung\nRMA, Seriennummer notiert"
	Game.msg("Monitor vom Arm genommen, Ersatzgerät an die VESA-Platte geschraubt. Jetzt die Kabel wieder anschließen.")
	if Game.fall:
		Game.fall.log_event("Monitor gegen Ersatzgerät getauscht")
		if Game.fall.has_method("monitor_getauscht"):
			Game.fall.monitor_getauscht()
	monitor.refresh(Game.pc)
	return true
