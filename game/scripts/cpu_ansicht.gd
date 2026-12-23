class_name CpuAnsicht
extends Node3D
## Feinarbeit am CPU-Sockel AM5 des Gaming-PC (nur bei abgenommenem Kühler): Hebel aus dem Haken lösen
## und hochklappen, Andruckrahmen öffnen, CPU an den Kanten herausnehmen bzw. einlegen. Beim Einlegen
## zählt die Ausrichtung: goldenes Dreieck der CPU auf das Dreieck am Sockel (Rechtsklick dreht die
## lose liegende CPU um 90°). Wer verdreht Rahmen und Hebel schließt, verbiegt Pins
## (`CpuSockel.einsetzen("verdreht")`). Lupe und Pinzette am leeren Sockel nutzen `CpuSockel.pruefen()`
## und `richten()`. Die Logik bleibt in CpuSockel; diese Klasse bildet nur die Handgriffe ab.
## Kind von GamingPC.interior, gleiche Achsen; Sockelmitte = CpuSockel.position, Pins zeigen nach +X.

const STAHL := Color(0.34, 0.35, 0.37)

var pc
var hebel_offen := false
var rahmen_offen := false
var lose := false                ## CPU liegt eingelegt, Rahmen noch nicht geschlossen
var lage := 0                    ## Vierteldrehungen gegenüber der richtigen Ausrichtung (0 = Dreieck auf Dreieck)
var hand_lage := 1               ## So hält man die CPU beim Greifen (erst ausrichten)
var opener: Clickable = null

var _s := Vector3.ZERO
var _hebel: Node3D
var _rahmen: Node3D
var _cpu_lose: Node3D
var _k_hebel: Clickable
var _k_rahmen: Clickable
var _k_mitte: Clickable


func setup(p) -> CpuAnsicht:
	pc = p
	return self


func _ready() -> void:
	_s = pc.sockel.position
	# Der Sockel zeichnet Rahmen und Hebel fest (flach); hier werden sie beweglich nachgebaut.
	for c in pc.sockel.get_children():
		if c is MeshInstance3D and c.material_override is StandardMaterial3D \
				and (c.material_override as StandardMaterial3D).albedo_color.is_equal_approx(STAHL):
			c.visible = false
	_hebel = Node3D.new()
	_hebel.position = _s + Vector3(0.0018, -0.026, 0.0285)
	add_child(_hebel)
	Build.cylinder(_hebel, 0.0009, 0.05, Vector3(0, 0.025, 0), STAHL)
	Build.box(_hebel, Vector3(0.0018, 0.006, 0.0018), Vector3(0, 0.051, 0), Color(0.15, 0.15, 0.16))   # Griff
	Build.box(self, Vector3(0.002, 0.003, 0.003), _s + Vector3(0.0016, 0.026, 0.0285), STAHL)          # Haken
	_rahmen = Node3D.new()
	_rahmen.position = _s + Vector3(0.0012, 0.0255, 0)
	add_child(_rahmen)
	for z in [-0.0245, 0.0245]:
		Build.box(_rahmen, Vector3(0.0012, 0.051, 0.002), Vector3(0, -0.0255, z), STAHL)
	Build.box(_rahmen, Vector3(0.0012, 0.002, 0.051), Vector3(0, 0, 0), STAHL)
	Build.box(_rahmen, Vector3(0.0012, 0.002, 0.051), Vector3(0, -0.051, 0), STAHL)
	# Lose eingelegte CPU (eigenes Modell, bis Rahmen und Hebel zu sind)
	_cpu_lose = Node3D.new()
	_cpu_lose.position = _s + Vector3(0.0028, 0, 0)
	add_child(_cpu_lose)
	Build.box(_cpu_lose, Vector3(0.003, 0.04, 0.04), Vector3.ZERO, Color(0.2, 0.42, 0.25))            # Trägerplatine
	Build.box(_cpu_lose, Vector3(0.0015, 0.032, 0.03), Vector3(0.002, 0, 0), Color(0.5, 0.5, 0.49))  # Heatspreader (vernickelt)
	Build.box(_cpu_lose, Vector3(0.0004, 0.003, 0.003), Vector3(0.0016, -0.017, -0.017), Color(0.95, 0.78, 0.3))
	# Klickteile der Feinarbeit
	_k_hebel = _teil(Vector3(0.006, 0.05, 0.006), _s + Vector3(0.003, 0, 0.0285))
	_k_hebel.prompt_cb = func(_p): return "Sockelhebel (%s) – [E] %s" % ["offen" if hebel_offen else "im Haken", "schließen" if hebel_offen else "lösen und hochklappen"]
	_k_hebel.on_interact = func(_p): hebel()
	_k_rahmen = _teil(Vector3(0.006, 0.006, 0.05), _s + Vector3(0.003, 0.0255, 0))
	_k_rahmen.prompt_cb = func(_p): return "Andruckrahmen (%s) – [E] %s" % ["offen" if rahmen_offen else "zu", "schließen" if rahmen_offen else "öffnen"]
	_k_rahmen.on_interact = func(_p): rahmen()
	_k_mitte = _teil(Vector3(0.006, 0.04, 0.04), _s + Vector3(0.003, 0, 0))
	_k_mitte.prompt_cb = func(_p): return _mitte_prompt()
	_k_mitte.on_interact = func(_p): _mitte_e()
	_k_mitte.on_alt = func(_p): drehen()
	# Zugang in der normalen Ansicht: am Hebel neben dem Sockel (nur ohne Kühler)
	opener = Clickable.new()
	opener.display_name = "CPU-Sockel"
	opener.position = _s + Vector3(0.006, 0, 0.032)
	add_child(opener)
	Build.collider(opener, Vector3(0.012, 0.05, 0.008))
	opener.prompt_cb = func(_p): return "CPU-Sockel AM5 – [E] Feinarbeit (Hebel, Rahmen, CPU ausrichten)"
	opener.on_interact = func(_p): nahansicht()
	opener.inspect_text = "Sockel AM5 (LGA 1718): Die Pins sitzen im Sockel. Hebel lösen, Rahmen öffnen, CPU an den Kanten senkrecht einlegen – Dreieck auf Dreieck, ohne Druck. Erst dann Rahmen und Hebel schließen."
	_neu()


# ---------------------------------------------------------------- Handgriffe (auch für Tests)

func nahansicht() -> Feinarbeit:
	if pc.kuehler_montiert:
		Game.msg("Erst den CPU-Kühler abnehmen.")
		return null
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return null
	Game.add_time(3)
	return Feinarbeit.oeffnen(self)


func hebel() -> bool:
	if hebel_offen and rahmen_offen:
		Game.msg("Erst den Andruckrahmen schließen, dann den Hebel.")
		return false
	if not pc._im_gehaeuse("cpu"):
		return false
	hebel_offen = not hebel_offen
	Game.add_time(3)
	if not hebel_offen:
		_schliessen()
	_neu()
	return true


func rahmen() -> bool:
	if not hebel_offen:
		Game.msg("Der Rahmen hängt am Hebel: erst den Hebel aus dem Haken lösen.")
		return false
	rahmen_offen = not rahmen_offen
	Game.add_time(2)
	if not rahmen_offen and lose and lage != 0:
		Game.msg("Der Rahmen liegt schräg auf – die CPU sitzt nicht in der Führung.")
	_neu()
	return true


## CPU herausnehmen (Rahmen offen, Kühler ab) – Logik in CpuSockel.ausbauen().
func herausnehmen() -> bool:
	if lose:
		lose = false
		_zurueck_in_hand()
		Game.add_time(5)
		_neu()
		return true
	if not pc.cpu_da or not rahmen_offen:
		return false
	pc.sockel.ausbauen()
	_neu()
	return not pc.cpu_da


## CPU einlegen (Rahmen offen, Sockel leer); liegt danach lose in der Lage hand_lage.
func einlegen() -> bool:
	if pc.cpu_da or lose:
		return false
	if not rahmen_offen:
		Game.msg("Erst Hebel lösen und den Andruckrahmen öffnen.")
		return false
	var teil := Montage.CPU if pc.montage else "CPU (ausgebaut)"
	if not (Game.fall and Game.fall.werkzeug.has(teil)):
		Game.msg("Keine CPU zur Hand.")
		return false
	if not pc._im_gehaeuse("cpu"):
		return false
	lose = true
	lage = hand_lage
	Game.add_time(5)
	if lage != 0:
		Game.msg("Die CPU fällt nicht in die Führung, sie liegt auf den Kerben auf. Dreieck prüfen ([R] drehen).")
	else:
		Game.msg("Dreieck auf Dreieck – die CPU fällt ohne Druck in die Führung.")
	_neu()
	return true


## Lose CPU anheben und um 90° drehen.
func drehen() -> bool:
	if not lose:
		return false
	lage = (lage + 1) % 4
	Game.add_time(3)
	Game.msg("CPU angehoben und gedreht – %s." % ("Dreieck auf Dreieck, sie fällt in die Führung" if lage == 0 else "Kerben passen nicht, sie liegt hoch"))
	_neu()
	return true


func _zurueck_in_hand() -> void:
	hand_lage = lage


## Hebel geschlossen: liegt eine CPU lose, wird sie jetzt angedrückt.
func _schliessen() -> void:
	if not lose:
		return
	lose = false
	if pc.montage:
		if lage != 0:
			# Barebone-Montage: kein Schaden, aber nicht verriegelt
			lose = true
			hebel_offen = true
			Game.msg("Der Hebel geht nicht ohne Kraft in den Haken – die CPU liegt verdreht. Nie mit Gewalt!")
			return
		pc.montage.cpu_einsetzen()
	else:
		pc.sockel.einsetzen("richtig" if lage == 0 else "verdreht")
	hand_lage = 1


func _mitte_e() -> void:
	var w := _wz()
	if w == "lupe":
		if not pc.cpu_da and not lose:
			pc.sockel.pruefen()
		_neu()
		return
	if w == "pinzette":
		if not pc.cpu_da and not lose:
			if pc.sockel.pins_verbogen and pc.sockel.gesehen:
				pc.sockel.richten()
			else:
				Game.msg("Erst mit der Lupe prüfen, wo Pins verbogen sind.")
		_neu()
		return
	if pc.cpu_da or lose:
		herausnehmen()
	else:
		einlegen()


func _mitte_prompt() -> String:
	var w := _wz()
	if lose:
		return "CPU lose im Sockel (%s) – [E] wieder herausnehmen · [R] anheben und drehen" % ("Dreieck auf Dreieck" if lage == 0 else "verdreht")
	if pc.cpu_da:
		return "CPU – %s" % ("[E] an den Kanten herausnehmen" if rahmen_offen else "Rahmen zu")
	if w == "lupe":
		return "Sockel leer – [E] Pins mit der Lupe prüfen"
	if w == "pinzette":
		return "Sockel leer – [E] verbogene Pins richten"
	return "Sockel leer – [E] CPU einlegen" if rahmen_offen else "Sockel leer – erst Hebel und Rahmen öffnen"


# ---------------------------------------------------------------- Feinarbeit

func fein_pose() -> Array:
	return [to_global(_s + Vector3(0.17, 0.07, -0.09)), to_global(_s + Vector3(0.002, 0, 0.004))]


func fein_fov() -> float:
	return 36.0


func fein_werkzeuge() -> Array:
	return [{"id": "hand", "name": "Hand"}, {"id": "lupe", "name": "Lupe"}, {"id": "pinzette", "name": "Pinzette"}]


func fein_titel() -> String:
	return "CPU-Sockel AM5 (LGA 1718)"


func fein_status() -> String:
	var z: Array = []
	z.append("Hebel: %s · Rahmen: %s" % ["offen" if hebel_offen else "im Haken", "offen" if rahmen_offen else "zu"])
	if lose:
		z.append("CPU liegt lose: %s" % ("Dreieck auf Dreieck" if lage == 0 else "verdreht (%d°)" % (lage * 90)))
	elif pc.cpu_da:
		z.append("CPU eingesetzt")
	else:
		z.append("Sockel leer%s" % (" – Pins verbogen!" if pc.sockel.pins_verbogen and pc.sockel.gesehen else ""))
	z.append("Ablauf: Hebel lösen, Rahmen öffnen, CPU an den Kanten senkrecht einlegen (Dreieck auf Dreieck), Rahmen zu, Hebel in den Haken. Nie drücken.")
	return "\n".join(z)


func fein_verlassen() -> void:
	_neu()


func _wz() -> String:
	var f := Feinarbeit.aktiv()
	return f.werkzeug if f else "hand"


func _teil(groesse: Vector3, pos: Vector3) -> Clickable:
	var c := Clickable.new()
	c.collision_layer = Feinarbeit.FEIN_LAYER
	c.collision_mask = 0
	c.position = pos
	add_child(c)
	Build.collider(c, groesse)
	var hl := Build.box(c, groesse * 1.08, Vector3.ZERO, Color(0.25, 0.65, 1.0))
	hl.material_override = Build.glow(Color(0.25, 0.65, 1.0, 0.35), false)
	hl.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hl.visible = false
	hl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.set_meta("hl", hl)
	return c


func _neu() -> void:
	# Kühler drauf = alles zu und verriegelt
	if pc.kuehler_montiert:
		hebel_offen = false
		rahmen_offen = false
	_hebel.rotation_degrees.z = -80.0 if hebel_offen else 0.0
	_rahmen.rotation_degrees.z = 100.0 if rahmen_offen else 0.0
	_cpu_lose.visible = lose
	_cpu_lose.rotation_degrees.x = lage * 90.0
	_cpu_lose.position.x = _s.x + (0.0045 if lage != 0 else 0.0028)
	var f := Feinarbeit.aktiv()
	if f and f.ziel == self:
		f.aktualisieren()


func _process(_delta: float) -> void:
	if pc and opener:
		opener.collision_layer = 0 if pc.kuehler_montiert else 1
		if pc.kuehler_montiert and (hebel_offen or rahmen_offen):
			_neu()
