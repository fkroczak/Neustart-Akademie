class_name BiosFlashback
extends Node3D
## UEFI-Firmware des Gaming-PC und USB-BIOS-Flashback (Auftrag 2.4). Ein abgebrochenes Update hinterlässt
## eine defekte Firmware: Lüfter laufen, aber kein POST, kein Signalton, kein Bild, Debug-LED CPU an.
## Flashback schreibt die Firmware ohne CPU, RAM und Bild neu: Datei passend zum Board, umbenannt in
## VALTOR.ROM, auf einem FAT32-Stick im markierten Flashback-Port; PC aus, Netzteil an (Standby-Strom),
## Flashback-Taste 3 s halten. LED blinkt während des Schreibens, geht danach aus; dauerhaft an = Datei ungültig.
## Danach sind die UEFI-Einstellungen auf Werkszustand (XMP aus).
## Lokal: Kind des GamingPC (Gerätekoordinaten, Rückseite bei z = +GD/2).

const BOARD := "B650 Pro"
const DATEINAME := "VALTOR.ROM"
const FLASH_DAUER := 360.0      ## s Spielzeit, real 5–8 min
const BLINK := 0.4

var pc = null                   ## GamingPC
var bios_defekt := false
var version := "1.42"
var laeuft := false
var rest := 0.0
var fehlversuche := 0           ## Flashback mit ungültiger Datei oder ohne Stick
var stick_port: Port = null     ## Port, in dem der BIOS-Stick steckt
var _stick: Clickable = null
var _led: MeshInstance3D
var _led_t := 0.0
var _led_dauer := 0.0           ## > 0: LED leuchtet dauerhaft (Fehler) noch so lange
var _led_an := false
var port: Port                  ## markierter Flashback-Port

signal geflasht


func baue(pc_) -> BiosFlashback:
	pc = pc_
	var rz: float = GamingPC.GD / 2
	var io_x := -0.065
	port = pc.port("usb2_2")
	port.label_text = "USB-A 2.0 (BIOS-Flashback)"
	port.display_name = port.label_text
	port.info = "USB 2.0, weiß umrandet: BIOS-Flashback-Port. Nur hier liest das Mainboard beim Flashback die Datei VALTOR.ROM vom Stick (FAT32)."
	# weißer Rahmen um den Flashback-Port
	var pp: Vector3 = port.position
	for d in [Vector3(0, 0.0055, 0), Vector3(0, -0.0055, 0)]:
		Build.box(pc, Vector3(0.019, 0.0012, 0.001), pp + d + Vector3(0, 0, 0.0005), Color(0.95, 0.95, 0.95))
	for d in [Vector3(0.0095, 0, 0), Vector3(-0.0095, 0, 0)]:
		Build.box(pc, Vector3(0.0012, 0.011, 0.001), pp + d + Vector3(0, 0, 0.0005), Color(0.95, 0.95, 0.95))
	# Flashback-Taste mit LED unten an der I/O-Blende
	var t := Clickable.new()
	t.display_name = "BIOS-Flashback-Taste"
	t.position = Vector3(io_x + 0.011, 0.281, rz + 0.003)
	pc.add_child(t)
	Build.cylinder(t, 0.0035, 0.003, Vector3.ZERO, Color(0.12, 0.12, 0.13), true)
	Build.collider(t, Vector3(0.012, 0.012, 0.01))
	var l := Build.label(pc, "BIOS FLBK", Vector3(io_x + 0.011, 0.274, rz + 0.0025), 18, Color(0.9, 0.9, 0.9), 0.00026)
	l.rotation_degrees.y = 0
	_led = Build.led(pc, Vector3(io_x - 0.004, 0.281, rz + 0.003), 0.003)
	t.prompt_cb = func(_p): return "BIOS-Flashback-Taste – [E] 3 s halten: Flashback starten" if not laeuft else "BIOS-Flashback läuft – LED blinkt, nicht ausschalten!"
	t.on_hold = func(_p): starten()
	t.on_interact = func(_p): Game.msg("Kurz gedrückt passiert nichts – für Flashback die Taste etwa 3 s halten.")
	t.inspect_text = "USB-BIOS-Flashback: schreibt die UEFI-Firmware vom USB-Stick neu, ganz ohne CPU, RAM und Bild.\nVoraussetzung: PC aus, Netzteil an (Standby-Strom), Datei VALTOR.ROM im Hauptverzeichnis eines FAT32-Sticks im weiß umrandeten Port.\nLED blinkt = schreibt, LED aus = fertig, LED dauerhaft an = Datei ungültig."
	# Typenschild auf dem Mainboard (durch das Glas lesbar)
	var ix := -GamingPC.GW / 2 + 0.006
	var tl := Build.label(pc.interior, "VALTOR B650 PRO", Vector3(ix + 0.0022, 0.4225, 0.13), 26, Color(0.85, 0.87, 0.9), 0.00035)
	tl.rotation_degrees.y = 90
	return self


func _process(delta: float) -> void:
	var dt := delta * Game.speed
	if laeuft:
		if not pc.has_power():
			laeuft = false
			_led_setzen(false)
			fehlversuche += 1
			Game.msg("Strom weg während des Flashens – Vorgang abgebrochen, die Firmware ist weiter defekt.")
			if Game.fall:
				Game.fall.log_event("BIOS-Flashback abgebrochen: Stromunterbrechung")
			return
		rest -= dt
		_led_t += delta
		if _led_t >= BLINK:
			_led_t = 0.0
			_led_setzen(not _led_an)
		if rest <= 0.0:
			_fertig()
	elif _led_dauer > 0.0:
		_led_dauer -= dt
		if _led_dauer <= 0.0:
			_led_setzen(false)


func _led_setzen(an: bool) -> void:
	_led_an = an
	Build.set_led(_led, an, Color(0.95, 0.75, 0.2))


## Inhalt des BIOS-Sticks: {board, version, name} oder {} (liegt beim Fall, der den Stick vorbereitet).
func _datei() -> Dictionary:
	var d = Game.fall.get("bios_stick") if Game.fall else null
	return d if d is Dictionary else {}


func datei_gueltig() -> bool:
	var d := _datei()
	return d.get("board", "") == BOARD and d.get("name", "") == DATEINAME


func starten() -> void:
	if laeuft:
		return
	if pc.state != OfficePC.S.OFF:
		Game.msg("Flashback nur bei ausgeschaltetem PC – vorher ausschalten (4 s Power halten).")
		return
	if not pc.has_power():
		Game.msg("Keine Reaktion: Flashback braucht Standby-Strom. Netzkabel stecken, Netzteilschalter auf I.")
		return
	Game.add_time(4)
	if stick_port != port:
		fehlversuche += 1
		_led_setzen(true)
		_led_dauer = 5.0
		Game.msg("LED leuchtet kurz und geht aus – im Flashback-Port steckt kein BIOS-Stick." if stick_port == null else "LED leuchtet kurz und geht aus – der Stick steckt nicht im weiß umrandeten Flashback-Port.")
		if Game.fall:
			Game.fall.log_event("BIOS-Flashback: kein Stick im Flashback-Port")
		return
	if not datei_gueltig():
		fehlversuche += 1
		_led_setzen(true)
		_led_dauer = 5.0
		var d := _datei()
		var grund := "keine Datei auf dem Stick"
		if not d.is_empty():
			grund = "Datei gehört zu einem anderen Board (%s)" % d["board"] if d.get("board", "") != BOARD else "Datei nicht in %s umbenannt" % DATEINAME
		Game.msg("Flashback-LED leuchtet dauerhaft – ungültig: %s." % grund)
		if Game.fall:
			Game.fall.log_event("BIOS-Flashback fehlgeschlagen: %s" % grund)
		return
	laeuft = true
	rest = FLASH_DAUER
	_led_t = 0.0
	Game.msg("Flashback-LED blinkt – die Firmware wird geschrieben (einige Minuten). Nicht ausschalten, Stick nicht ziehen!")
	if Game.fall:
		Game.fall.log_event("BIOS-Flashback gestartet (%s, Version %s)" % [DATEINAME, _datei()["version"]])


func _fertig() -> void:
	laeuft = false
	_led_setzen(false)
	bios_defekt = false
	version = str(_datei().get("version", version))
	# Neue Firmware startet mit Werkseinstellungen
	pc.cmos.xmp = false
	pc.cmos.onboard_lan = true
	Game.msg("Flashback-LED aus – Firmware %s geschrieben. UEFI-Einstellungen stehen auf Werkszustand." % version)
	if Game.fall:
		Game.fall.log_event("BIOS-Flashback abgeschlossen: Firmware %s" % version)
	geflasht.emit()


## Test und Zeitraffer: Flashback sofort abschließen.
func vorspulen() -> void:
	if laeuft:
		rest = 0.0
		_fertig()


# ---------------------------------------------------------------- BIOS-Stick in einer USB-Buchse

func port_prompt(p: Port) -> String:
	if p == stick_port:
		return "BIOS-Stick in %s – [E] abziehen" % p.label_text
	if p.port_type == "usb_a" and stick_port == null and p.device == pc and Game.fall and Game.fall.werkzeug.has("USB-Stick 16 GB") and not _datei().is_empty():
		return "%s (frei) – [E] BIOS-Stick einstecken" % p.label_text
	return ""


func port_aktion(p: Port) -> bool:
	if p == stick_port:
		abziehen()
		return true
	if port_prompt(p) == "":
		return false
	stick_port = p
	_stick = Clickable.new()
	_stick.display_name = "BIOS-Stick"
	p.add_child(_stick)
	Build.box(_stick, Vector3(0.017, 0.007, 0.045), Vector3(0, 0, 0.02), Color(0.2, 0.4, 0.85))
	Build.box(_stick, Vector3(0.012, 0.0045, 0.008), Vector3(0, 0, -0.002), Color(0.75, 0.76, 0.78))
	Build.collider(_stick, Vector3(0.022, 0.012, 0.045), Vector3(0, 0, 0.02))
	_stick.prompt_cb = func(_pl): return "BIOS-Stick in %s – [E] abziehen" % p.label_text
	_stick.on_interact = func(_pl): abziehen()
	Game.add_time(3)
	if Game.fall:
		Game.fall.log_event("BIOS-Stick eingesteckt: %s" % p.label_text)
	Game.msg("BIOS-Stick eingesteckt (%s)." % p.label_text)
	return true


func abziehen() -> void:
	if stick_port == null:
		return
	if laeuft:
		Game.msg("Flashback läuft – Stick jetzt nicht ziehen!")
		return
	_stick.queue_free()
	_stick = null
	stick_port = null
	Game.add_time(3)
	Game.msg("BIOS-Stick abgezogen.")
