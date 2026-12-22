class_name ServerRaid
extends Node3D
## Speicher des Rackservers RS-220 (Kapitel 7): acht 2,5"-Hot-Swap-Einschübe im RAID 6 mit Status-LEDs und
## Identifizieren-LED (blau). Wird als Kind des Serverschranks angelegt; lokale Koordinaten = Rack-Koordinaten
## (Front −Z, Einschübe bei HE 14–15). Rebuild läuft in Spielzeit (Zeitraffer). Fall-Hooks: raid_gezogen(),
## raid_eingesetzt(), raid_fertig(). Gebrauchte Ersatzplatten (7.2) tragen eine Fremdkonfiguration („fremd“): Der
## Controller übernimmt sie erst nach „Fremdkonfiguration löschen“ und Zuweisung als Hot-Spare.

const SLOTS := 8
const REBUILD_SEK := 1800.0    ## Rebuild einer 2,4-TB-SAS-Platte (stark verkürzt; real mehrere Stunden)
const SERIEN := ["S4K1A9J2", "S4K1A9J7", "S4K1AA03", "S4K1A9ZX", "S4K1A7Q4", "S4K1AA11", "S4K1A9K0", "S4K1A9M5"]

var zustand: Array = []        ## je Slot: "ok", "defekt", "leer", "rebuild", "fremd", "alt_vd", "bereit"
var seriennr: Array = []
var fortschritt := 0.0         ## Rebuild 0..1
var identifiziert := -1        ## Slot mit blinkender blauer LED
var gezogen_gesund := 0
var ersatz_fremd := false      ## eingesetzte Ersatzplatte trägt eine Fremdkonfiguration (gebraucht)
const SN_FREMD := "S2B7X41C"
var _leds: Array = []
var _blau: Array = []
var _t := 0.0


func _ready() -> void:
	for i in SLOTS:
		zustand.append("ok")
		seriennr.append(SERIEN[i])
		var x := 0.05 - i * 0.03  # von vorn gesehen links Einschub 1 (lokal +X = links)
		var y := ServerRack.he_y(14) + ServerRack.HE
		var c := Clickable.new()
		c.display_name = "Laufwerkseinschub %d" % (i + 1)
		c.position = Vector3(x, y, ServerRack.RAIL_Z - 0.009)
		add_child(c)
		Build.box(c, Vector3(0.026, 0.07, 0.006), Vector3.ZERO, Color(0.14, 0.14, 0.15))
		Build.box(c, Vector3(0.018, 0.006, 0.004), Vector3(0, -0.028, -0.004), Color(0.55, 0.56, 0.58))
		var l := Build.label(c, str(i + 1), Vector3(-0.006, 0.0, -0.0035), 20, Color(0.8, 0.8, 0.8), 0.0004)
		l.rotation_degrees.y = 180
		_leds.append(Build.led(c, Vector3(0.008, 0.03, -0.004), 0.0025))
		_blau.append(Build.led(c, Vector3(0.008, 0.022, -0.004), 0.0022))
		Build.collider(c, Vector3(0.026, 0.07, 0.01))
		var slot := i
		c.prompt_cb = func(_p): return _prompt(slot)
		c.on_interact = func(_p): _benutzen(slot)
		c.inspect_cb = func(): return "Hot-Swap-Einschub %d: 2,4 TB SAS 10k, Seriennummer %s.\nLED oben: grün = in Ordnung, gelb blinkend = Rebuild, rot = ausgefallen. LED darunter (blau) = Identifizieren aus der Fernwartung.\nIm RAID 6 dürfen zwei Laufwerke ausfallen, ohne dass Daten verloren gehen – ein gesundes Laufwerk zu ziehen nimmt die letzte Reserve." % [slot + 1, seriennr[slot]]
	_leds_setzen()


func _prompt(i: int) -> String:
	var titel := "Laufwerkseinschub %d (%s)" % [i + 1, _led_name(i)]
	if zustand[i] == "leer":
		return titel + " – [E] Ersatzlaufwerk 2,4 TB SAS einsetzen"
	return titel + " – [E] Laufwerk ziehen (Hot-Swap)"


func _led_name(i: int) -> String:
	match zustand[i]:
		"defekt":
			return "LED rot"
		"leer":
			return "leer"
		"rebuild":
			return "LED gelb blinkend"
		"fremd", "alt_vd", "bereit":
			return "LED aus"
	return "LED grün"


func _benutzen(i: int) -> void:
	if zustand[i] == "leer":
		einsetzen(i)
	else:
		ziehen(i)


func ziehen(i: int) -> void:
	var war: String = zustand[i]
	zustand[i] = "leer"
	Game.add_time(20)
	if war in ["ok", "rebuild"]:
		gezogen_gesund += 1
	if war in ["fremd", "alt_vd", "bereit"]:
		ersatz_fremd = war != "bereit"
	if identifiziert == i:
		identifiziert = -1
	var wie := "war in Ordnung!" if war in ["ok", "rebuild"] else ("war ausgefallen" if war == "defekt" else "nicht im Verbund")
	Game.msg("Laufwerk %d gezogen (%s). RAID: %s" % [i + 1, wie, status()])
	if Game.fall:
		Game.fall.log_event("Laufwerk %d gezogen (%s)" % [i + 1, war])
		if Game.fall.has_method("raid_gezogen"):
			Game.fall.raid_gezogen(i, war)
	_leds_setzen()


func einsetzen(i: int) -> void:
	Game.add_time(30)
	if ersatz_fremd:
		zustand[i] = "fremd"
		seriennr[i] = SN_FREMD
		Game.msg("Laufwerk in Einschub %d eingesetzt. Die LED bleibt aus – kein Rebuild." % (i + 1))
		if Game.fall:
			Game.fall.log_event("Laufwerk in Einschub %d neu gesteckt: bleibt Fremdkonfiguration" % (i + 1))
		_leds_setzen()
		return
	zustand[i] = "rebuild"
	seriennr[i] = "S4K1B0%02d" % (40 + i)
	fortschritt = 0.0
	Game.msg("Ersatzlaufwerk in Einschub %d eingesetzt – der Controller startet den Rebuild." % (i + 1))
	if Game.fall:
		Game.fall.log_event("Ersatzlaufwerk in Einschub %d, Rebuild gestartet" % (i + 1))
		if Game.fall.has_method("raid_eingesetzt"):
			Game.fall.raid_eingesetzt(i)
	_leds_setzen()


## Fremdkonfiguration löschen: die Platte wird „Bereit (unkonfiguriert)“, ihre alten Daten sind weg.
func fremd_loeschen(i: int) -> void:
	if zustand[i] == "fremd":
		zustand[i] = "bereit"
		ersatz_fremd = false


## Fremdkonfiguration importieren: legt das alte virtuelle Laufwerk der Platte an (offline, nutzlos).
func fremd_importieren(i: int) -> void:
	if zustand[i] == "fremd":
		zustand[i] = "alt_vd"


## Altes, importiertes virtuelles Laufwerk löschen: die Platte wird frei.
func alt_vd_loeschen(i: int) -> void:
	if zustand[i] == "alt_vd":
		zustand[i] = "bereit"
		ersatz_fremd = false


## Bereite Platte als globalen Hot-Spare zuweisen: der Controller baut das Degraded-RAID sofort darauf neu auf.
func hotspare(i: int) -> void:
	if zustand[i] == "bereit":
		zustand[i] = "rebuild"
		fortschritt = 0.0
		if Game.fall:
			Game.fall.log_event("Laufwerk %d als Hot-Spare zugewiesen, Rebuild gestartet" % (i + 1))
		_leds_setzen()


## RAID-6-Zustand: Optimal, Rebuild, Degraded (1 fehlt), Kritisch (2 fehlen), Offline (mehr).
func status() -> String:
	var fehlt := 0
	var rebuild := false
	for z in zustand:
		if z in ["defekt", "leer", "fremd", "alt_vd", "bereit"]:
			fehlt += 1
		elif z == "rebuild":
			rebuild = true
	if fehlt >= 3:
		return "Offline"
	if fehlt == 2:
		return "Kritisch"
	if fehlt == 1:
		return "Degraded"
	return "Rebuild %d %%" % int(fortschritt * 100) if rebuild else "Optimal"


func _process(delta: float) -> void:
	_t += delta
	if "rebuild" in zustand and not status().begins_with("Offline"):
		fortschritt = minf(1.0, fortschritt + delta * Game.speed / REBUILD_SEK)
		if fortschritt >= 1.0:
			_fertig()
	if _t >= 0.25:
		_t = 0.0
		_leds_setzen()


## Tests: Rebuild ohne Warten abschließen.
func vorspulen() -> void:
	if "rebuild" in zustand:
		if Game.fall:
			Game.fall.add_time(REBUILD_SEK * (1.0 - fortschritt))
		fortschritt = 1.0
		_fertig()


func _fertig() -> void:
	for i in SLOTS:
		if zustand[i] == "rebuild":
			zustand[i] = "ok"
	if Game.fall:
		Game.fall.log_event("Rebuild abgeschlossen, RAID %s" % status())
		if Game.fall.has_method("raid_fertig"):
			Game.fall.raid_fertig()
	_leds_setzen()


func _leds_setzen() -> void:
	var blink := int(Time.get_ticks_msec() / 400) % 2 == 0
	for i in SLOTS:
		match zustand[i]:
			"ok":
				Build.set_led(_leds[i], true, Color(0.2, 1.0, 0.3))
			"defekt":
				Build.set_led(_leds[i], true, Color(1.0, 0.15, 0.1))
			"rebuild":
				Build.set_led(_leds[i], blink, Color(1.0, 0.75, 0.1))
			_:
				Build.set_led(_leds[i], false)
		Build.set_led(_blau[i], identifiziert == i and blink, Color(0.3, 0.55, 1.0))
