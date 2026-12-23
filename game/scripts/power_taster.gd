class_name PowerTaster
extends Node3D
## Power-Taster des Gaming-PC-Gehäuses und seine Leitung zum Frontpanel-Header F_PANEL (Auftrag 2.13).
## Ist der Taster defekt (Kontakt schließt nicht mehr), reagiert die Power-Taste nicht, obwohl das Netzteil
## Standby-Strom liefert (grüne Standby-LED auf dem Mainboard). Prüfweg wie in der Werkstatt: am Header die
## zwei PWRSW-Pins bei angeschlossenem Netzteil kurz mit dem Schraubendreher überbrücken (startet der PC, sind
## Netzteil und Mainboard in Ordnung), Stecker abziehen und den Taster mit dem Multimeter auf Durchgang prüfen.
## Reparatur: Tastermodul aus dem Gehäuse-Ersatzteilkarton einsetzen (stromlos), Stecker auf PWRSW. Notlösung:
## Reset-Taster auf PWRSW umstecken (Reset geht dann nicht mehr).
## Koordinaten: lokal wie GamingPC.interior (ix = Mainboard-Ebene, −Z = Gehäusefront).

const ERSATZ := "Power-Tastermodul (Gehäuse-Ersatzteil)"
const KARTON_PLATZ := Vector3(-0.62, 0.0, 0.12)   ## lokal zur Werkbank, auf der Matte

var defekt := false
## Stecker PWRSW vom Header abgezogen (zum Messen oder Tauschen)
var ab := false
## neues Tastermodul eingesetzt
var neu := false
## Reset-Taster auf PWRSW umgesteckt (Notlösung)
var notloesung := false
## Pins überbrückt, PC ist dabei angelaufen
var ueberbrueckt := false
## Durchgang gemessen: Ergebnis gesehen (defekt bzw. in Ordnung)
var gemessen_defekt := false
var gemessen_ok := false
## gerade beim Überbrücken (GamingPC.press_power fragt blockiert())
var _bruecke := false

var pc: GamingPC
var karton: Clickable
var _led: MeshInstance3D
var _stecker: MeshInstance3D


func baue(p: GamingPC, ix: float) -> void:
	pc = p
	var pos := Vector3(ix + 0.006, 0.165, -0.05)
	Build.box(self, Vector3(0.004, 0.006, 0.014), pos + Vector3(-0.002, 0, 0), Color(0.15, 0.15, 0.17))
	var l := Build.label(self, "F_PANEL", pos + Vector3(-0.0018, -0.011, 0), 14, Color(0.9, 0.9, 0.9), 0.00022)
	l.rotation_degrees.y = 90
	# grüne Standby-LED auf dem Mainboard
	_led = Build.led(self, Vector3(ix + 0.002, 0.19, -0.05), 0.0025)
	_led.rotation_degrees.y = 90
	var c := Clickable.new()
	c.display_name = "Frontpanel-Header (F_PANEL)"
	c.supports_hold = true
	c.position = pos + Vector3(0.006, 0, 0)
	add_child(c)
	_stecker = Build.box(c, Vector3(0.008, 0.007, 0.015), Vector3.ZERO, Color(0.08, 0.08, 0.08))
	Build.box(_stecker, Vector3(0.003, 0.003, 0.05), Vector3(0.002, 0, -0.03), Color(0.12, 0.12, 0.12))
	Build.collider(c, Vector3(0.02, 0.02, 0.03))
	c.prompt_cb = _prompt
	c.on_interact = func(_p): _e()
	c.on_alt = func(_p): messen()
	c.on_hold = func(_p): reset_umstecken()
	c.inspect_cb = _inspect
	# Tastermodul hinter der Front (innen, oben)
	var t := Clickable.new()
	t.display_name = "Power-Tastermodul (Gehäusefront)"
	t.position = Vector3(0.0, GamingPC.GH - 0.03, -GamingPC.GD / 2 + 0.02)
	add_child(t)
	Build.box(t, Vector3(0.04, 0.02, 0.012), Vector3.ZERO, Color(0.2, 0.2, 0.22))
	Build.collider(t, Vector3(0.05, 0.03, 0.02))
	t.prompt_cb = func(_p): return "Power-Tastermodul – %s" % ("neu eingesetzt" if neu else "[E] gegen Ersatzteil tauschen (stromlos, Stecker am Header ab)")
	t.on_interact = func(_p): tauschen()
	t.inspect_text = "Tastermodul hinter der Frontblende: Power- und Reset-Taster mit dünner Zweidrahtleitung zum Header F_PANEL. Mikrotaster verschleißen; schließt der Kontakt nicht mehr, passiert beim Drücken nichts."
	led_aktualisieren()


func _prompt(_p) -> String:
	if ab:
		return "Frontpanel-Header (F_PANEL) – Power-Stecker abgezogen · [E] Stecker auf PWRSW · [R] Taster durchmessen (Multimeter)"
	if notloesung:
		return "Frontpanel-Header (F_PANEL) – Reset-Taster steckt auf PWRSW (Notlösung)"
	return "Frontpanel-Header (F_PANEL) – [E] PWRSW-Pins mit Schraubendreher überbrücken · [R] Stecker abziehen und messen · [E] halten: Reset auf PWRSW umstecken"


func _inspect() -> String:
	var s := "F_PANEL (9-polig): PWRSW (Power-Taster), RESET, PLED +/−, HDD-LED +/−. Taster haben keine Polung.\n"
	s += "Prüfweg „Taste tot“: Liefert das Netzteil Standby-Strom (grüne LED auf dem Board), die zwei PWRSW-Pins kurz mit dem Schraubendreher überbrücken. Startet der PC, sind Netzteil und Mainboard in Ordnung – dann liegt es am Taster oder seinem Kabel.\n"
	s += "Standby-LED: %s\n" % ("leuchtet grün" if pc.has_power() else "aus (kein Netzstrom)")
	s += "Zustand: %s" % ("Power-Stecker abgezogen" if ab else ("Reset-Kabel auf PWRSW (Notlösung)" if notloesung else "Sammelstecker sitzt"))
	return s


func led_aktualisieren() -> void:
	if _led:
		var m := _led.material_override as StandardMaterial3D
		if m == null:
			m = StandardMaterial3D.new()
			_led.material_override = m
		var an := pc != null and pc.has_power()
		m.albedo_color = Color(0.2, 0.95, 0.3) if an else Color(0.1, 0.15, 0.1)
		m.emission_enabled = an
		m.emission = Color(0.2, 0.95, 0.3)


func _process(_d: float) -> void:
	led_aktualisieren()


## Die Power-Taste am Gehäuse wirkt nicht (GamingPC.press_power).
func blockiert() -> bool:
	if _bruecke:
		return false
	if ab:
		return true
	return defekt and not notloesung


func _e() -> void:
	if ab:
		aufstecken()
	else:
		ueberbruecken()


func ueberbruecken() -> void:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return
	if not pc._hat("Schraubendreher", "Werkzeug"):
		return
	if pc.state != OfficePC.S.OFF:
		Game.msg("Der PC läuft bereits.")
		return
	if not pc.has_power():
		Game.msg("Ohne Netzstrom passiert nichts: Zum Überbrücken muss das Netzteil Standby-Strom liefern.")
		return
	Game.add_time(10, "messen")
	_bruecke = true
	pc.press_power()
	_bruecke = false
	if pc.state != OfficePC.S.OFF:
		if not ueberbrueckt and Game.fall:
			Game.fall.log_event("PWRSW-Pins am F_PANEL überbrückt: PC läuft an (Netzteil und Mainboard in Ordnung)")
		ueberbrueckt = true
		Game.msg("Kurz mit der Schraubendreherspitze über die zwei PWRSW-Pins: Die Lüfter laufen an, der PC startet. Netzteil und Mainboard sind in Ordnung.")


func messen() -> void:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return
	if not ab:
		if notloesung:
			Game.msg("Hier steckt die Notlösung (Reset auf PWRSW).")
			return
		if pc.state != OfficePC.S.OFF:
			Game.msg("Erst herunterfahren.")
			return
		ab = true
		Game.add_time(10, "schrauben")
		pc.eingriff.emit("f_panel")
		Game.msg("Power-Stecker (PWRSW, zwei Adern) vom Header abgezogen. Jetzt mit dem Multimeter durchmessen [R].")
		return
	if not pc._hat("Multimeter", "Werkzeug"):
		return
	Game.add_time(30, "messen")
	if defekt and not neu:
		if not gemessen_defekt and Game.fall:
			Game.fall.log_event("Durchgangsprüfung Power-Taster: gedrückt kein Durchgang (OL) – Taster defekt")
		gemessen_defekt = true
		Game.msg("Multimeter auf Durchgang, Spitzen an die zwei Adern, Taste vorn drücken: kein Piepen, Anzeige „OL“. Der Taster schließt nicht – defekt.")
	else:
		if not gemessen_ok and Game.fall:
			Game.fall.log_event("Durchgangsprüfung Power-Taster: gedrückt Durchgang (0,3 Ω)")
		gemessen_ok = true
		Game.msg("Multimeter auf Durchgang, Taste vorn drücken: piept, 0,3 Ω. Losgelassen „OL“. Der Taster ist in Ordnung.")


func aufstecken() -> void:
	if not ab:
		return
	ab = false
	Game.add_time(10, "schrauben")
	pc.eingriff.emit("f_panel")
	if Game.fall:
		Game.fall.log_event("Power-Stecker wieder auf PWRSW gesteckt")
	Game.msg("Power-Stecker auf die PWRSW-Pins gesteckt (ohne Polung).")


func reset_umstecken() -> void:
	if not pc.side_open or notloesung or neu:
		return
	if pc.state != OfficePC.S.OFF:
		Game.msg("Erst herunterfahren.")
		return
	notloesung = true
	ab = false
	Game.add_time(30, "schrauben")
	pc.eingriff.emit("f_panel")
	if Game.fall:
		Game.fall.log_event("Notlösung: Reset-Taster auf PWRSW umgesteckt (Reset ohne Funktion)")
	Game.msg("Reset-Kabel auf die PWRSW-Pins gesteckt: Die Reset-Taste schaltet jetzt ein. Eine Reset-Funktion gibt es nicht mehr.")


func tauschen() -> void:
	if neu:
		Game.msg("Das neue Tastermodul ist bereits eingesetzt.")
		return
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return
	if pc.has_power():
		Game.msg("Erst den Netzstecker ziehen.")
		return
	if not ab and not notloesung:
		Game.msg("Erst den Power-Stecker am Header abziehen [R], sonst reißt das Kabel beim Herausziehen des Moduls.")
		return
	if not pc._hat("Schraubendreher", "Werkzeug") or not pc._hat(ERSATZ, "Ersatzteilkarton auf der Werkbank"):
		return
	pc.eingriff.emit("f_panel")
	neu = true
	defekt = false
	notloesung = false
	ab = true
	Game.add_time(240, "schrauben")
	if Game.fall:
		Game.fall.log_event("Power-Tastermodul gegen Ersatzteil getauscht, Kabel durch die Front geführt")
		if Game.fall.has_method("taster_getauscht"):
			Game.fall.taster_getauscht()
	Game.msg("Frontblende ab, altes Tastermodul ausgeclipst, neues eingesetzt, Kabel nach innen geführt. Jetzt den Stecker auf PWRSW [E].")


func karton_aufstellen(bench: Node3D) -> void:
	karton = Clickable.new()
	karton.display_name = "Ersatzteilkarton (Gehäusehersteller)"
	bench.add_child(karton)
	karton.position = KARTON_PLATZ + Vector3(0, Workbench.TOP, 0)
	Build.box(karton, Vector3(0.2, 0.05, 0.12), Vector3(0, 0.025, 0), Color(0.62, 0.47, 0.3))
	var l := Build.label(karton, "Ersatzteil\nPower-Tastermodul", Vector3(0, 0.03, -0.061), 28, Color(0.15, 0.12, 0.1), 0.0006)
	l.rotation_degrees.y = 180
	Build.collider(karton, Vector3(0.2, 0.05, 0.12), Vector3(0, 0.025, 0))
	karton.prompt_cb = func(_p): return "Ersatzteilkarton – %s" % ("leer" if _entnommen() else "[E] Power-Tastermodul entnehmen")
	karton.on_interact = func(_p): entnehmen()
	karton.inspect_text = "Ersatzteil vom Gehäusehersteller: Tastermodul (Power und Reset) mit Kabel zum Frontpanel-Header. Passt nur in dieses Gehäusemodell."


func _entnommen() -> bool:
	return neu or (Game.fall != null and Game.fall.werkzeug.has(ERSATZ))


func entnehmen() -> void:
	if _entnommen():
		Game.msg("Der Karton ist leer.")
		return
	Game.add_time(20)
	Game.fall.werkzeug[ERSATZ] = true
	Game.msg("Power-Tastermodul entnommen.")
	Game.fall.log_event("Power-Tastermodul aus dem Ersatzteilkarton genommen")


func _exit_tree() -> void:
	if is_instance_valid(karton):
		karton.queue_free()
