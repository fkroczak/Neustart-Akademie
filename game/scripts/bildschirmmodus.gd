class_name Bildschirmmodus
extends Control
## Bildschirmmodus: Der Spieler sitzt am Kunden-PC. Die Kamera blickt frontal auf den Monitor,
## alle Tasten gehen an Fenster OS statt an das Spiel (keine Überschneidung mit K, I, T, N …).
## Klicken geht nur mit angeschlossener Maus, Tasten (Windows-Taste, Pfeile, Enter, Esc) nur mit
## angeschlossener Tastatur. [Esc] 1 s halten verlässt den Modus, ein kurzer Druck geht an das OS.
## Koordinaten: Bildschirm-Pixel (Overlay); Kamera 0,55 m vor der Bildschirmmitte.

const HALTEN_ZEIT := 1.0     ## s, Esc gedrückt halten zum Verlassen
const ABSTAND := 0.55        ## m, Kamera vor dem Bildschirm

var aktiv := false
var monitor = null           ## Monitor, an dem man sitzt
var os: FensterOS            ## Oberfläche des Kunden-PCs (wird als Bild auf dem Monitor gezeigt)
## Startmenü offen? (Kurzform für Tests und Fälle)
var menue_offen: bool:
	get:
		return os != null and os.start_offen

var _esc_t := -1.0           ## < 0 = Esc nicht gedrückt
var _kamera_alt: Transform3D
var _hinweis: TastenHinweis
var _status: Label


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _ready() -> void:
	os = FensterOS.new()
	add_child(os)

	_status = Label.new()
	_status.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_status.offset_top = 96
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.add_theme_font_size_override("font_size", 18)
	_status.add_theme_color_override("font_outline_color", Color.BLACK)
	_status.add_theme_constant_override("outline_size", 6)
	_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_status)

	_hinweis = TastenHinweis.new()
	# Unten rechts, damit die Tastenliste nicht über den Meldungen unten links liegt
	_hinweis.anchor_left = 1
	_hinweis.anchor_right = 1
	_hinweis.anchor_top = 1
	_hinweis.anchor_bottom = 1
	_hinweis.offset_left = -380
	_hinweis.offset_right = -20
	_hinweis.offset_top = -340
	_hinweis.offset_bottom = -10
	add_child(_hinweis)
	_hinweis.alignment = BoxContainer.ALIGNMENT_END


## An den Monitor setzen: Kamera vor den Bildschirm, Tasten gehen ab jetzt an das OS.
func betreten(m) -> void:
	if aktiv:
		return
	aktiv = true
	monitor = m
	visible = true
	_esc_t = -1.0
	os.verbinden(Game.pc)
	os.menues_schliessen()
	var cam: Camera3D = Game.player.camera
	_kamera_alt = cam.transform
	var pose: Array = m.bildschirm_pose()
	cam.top_level = true
	cam.global_position = pose[0] + pose[1] * ABSTAND
	cam.look_at(pose[0], Vector3.UP)
	Game.hud.crosshair.visible = false
	Game.add_time(5)
	Game.fall.log_event("Am Bildschirm Platz genommen")
	_aktualisieren()


## Aufstehen: Kamera zurück, Spieltasten wieder aktiv.
func verlassen() -> void:
	if not aktiv:
		return
	aktiv = false
	visible = false
	os.menues_schliessen()
	_esc_t = -1.0
	var cam: Camera3D = Game.player.camera
	cam.top_level = false
	cam.transform = _kamera_alt
	Game.hud.crosshair.visible = true
	Game.hud._update_mouse()


func hat_maus() -> bool:
	return Game.pc != null and Game.pc.has_mouse()


func hat_tastatur() -> bool:
	return Game.pc != null and Game.pc.has_keyboard()


func _input(e: InputEvent) -> void:
	if not aktiv:
		return
	if e is InputEventKey:
		if e.physical_keycode == KEY_ESCAPE or e.keycode == KEY_ESCAPE:
			if not e.echo:
				taste(KEY_ESCAPE, e.pressed)
		elif hat_tastatur():
			var code: int = e.physical_keycode if e.physical_keycode != 0 else e.keycode
			if e.pressed and Game.pc.has_method("texteingabe") and Game.pc.texteingabe():
				# Eingabeaufforderung der Wiederherstellung: Text an die Firmware-Konsole
				if e.unicode >= 32:
					Game.pc.bios_zeichen(char(e.unicode))
				elif code in [KEY_ENTER, KEY_KP_ENTER, KEY_BACKSPACE]:
					Game.pc.bios_taste(code)
			elif not (e.pressed and not e.echo and _firmware_taste(code)):
				os.taste_event(e)
			_aktualisieren()
		get_viewport().set_input_as_handled()
	elif e is InputEventMouse:
		# Ohne Maus kein Mauszeiger – Klicks erreichen das OS nicht.
		if hat_maus() and monitor != null:
			var p = _os_punkt(e.position)
			if p != null:
				var k: InputEventMouse = e.duplicate()
				k.position = p
				k.global_position = p
				os.push_input(k, true)
		get_viewport().set_input_as_handled()


## Bildschirmpunkt (Fenster) -> Pixel auf der Fenster-OS-Oberfläche, oder null außerhalb des Monitors.
func _os_punkt(pos: Vector2) -> Variant:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return null
	var ecken: Array = monitor.bildschirm_ecken()
	# Ereignisse kommen in Oberflächen-Koordinaten (Skalierung canvas_items), die Kamera rechnet in Fensterpixeln
	var tl := cam.unproject_position(ecken[0])
	var tr := cam.unproject_position(ecken[1])
	var bl := cam.unproject_position(ecken[2])
	var p: Vector2 = get_viewport().get_final_transform() * pos
	var ex := tr - tl
	var ey := bl - tl
	var d := p - tl
	var det := ex.x * ey.y - ex.y * ey.x
	if absf(det) < 0.001:
		return null
	var u := (d.x * ey.y - d.y * ey.x) / det
	var v := (ex.x * d.y - ex.y * d.x) / det
	if u < 0.0 or u > 1.0 or v < 0.0 or v > 1.0:
		return null
	return Vector2(u * FensterOS.BREITE, v * FensterOS.HOEHE)


## Eine Taste per Code verarbeiten (auch für Tests). Esc halten verlässt den Modus;
## alles andere erreicht das OS nur, wenn am PC eine Tastatur steckt.
func taste(code: int, gedrueckt: bool) -> void:
	if code == KEY_ESCAPE:
		if gedrueckt:
			_esc_t = 0.0
		else:
			if _esc_t >= 0.0 and _esc_t < HALTEN_ZEIT and hat_tastatur():
				if Game.pc.has_method("tasten_fangen") and Game.pc.tasten_fangen():
					Game.pc.bios_taste(KEY_ESCAPE)
				else:
					os._taste(KEY_ESCAPE, true)
			_esc_t = -1.0
		_aktualisieren()
		return
	if not hat_tastatur():
		return
	if gedrueckt and _firmware_taste(code):
		_aktualisieren()
		return
	if code == KEY_META and gedrueckt and not os._meta:
		Game.add_time(Peripherie.eingabe_zeit(1))
	os._taste(code, gedrueckt)
	_aktualisieren()


## Tastenkürzel wie Win+R: Windows-Taste halten, Taste drücken, loslassen.
func kuerzel(code: int) -> void:
	taste(KEY_META, true)
	taste(code, true)
	taste(code, false)
	taste(KEY_META, false)


## Text über die Tastatur am PC eintippen (nur mit Tastatur).
## UEFI-Setup, Bootmenü, Werkzeuge vom Stick und Wiederherstellung bekommen ihre Tasten vor Fenster OS.
## Gilt für die echte Tastatur (_input) und für taste(). true = Taste verbraucht.
func _firmware_taste(code: int) -> bool:
	if Game.pc == null or not Game.pc.has_method("bios_taste"):
		return false
	if Game.pc.has_method("texteingabe") and Game.pc.texteingabe() and code == KEY_BACKSPACE:
		Game.pc.bios_taste(code)
		return true
	if Game.pc.has_method("tasten_fangen") and Game.pc.tasten_fangen() \
			and (code in [KEY_UP, KEY_DOWN, KEY_ENTER, KEY_KP_ENTER, KEY_F9, KEY_F10] or (code >= KEY_1 and code <= KEY_9) or (code >= KEY_KP_1 and code <= KEY_KP_9)):
		Game.pc.bios_taste(code)
		return true
	if code in [KEY_F1, KEY_F2, KEY_F12]:
		Game.pc.bios_taste(code)   # wirkt nur während POST bzw. CMOS-Halt
	return false


func tippen(t: String) -> void:
	if hat_tastatur() and Game.pc.has_method("texteingabe") and Game.pc.texteingabe():
		for i in t.length():
			Game.pc.bios_zeichen(t[i])
		_aktualisieren()
	elif hat_tastatur():
		os.tippen(t)
		_aktualisieren()


func _process(delta: float) -> void:
	if not aktiv:
		return
	if _esc_t >= 0.0:
		_esc_t += delta
		if _esc_t >= HALTEN_ZEIT:
			verlassen()
			return
	_aktualisieren()


## Startmenü öffnen/schließen (Kurzform für Tests).
func _menue_umschalten(auf: bool) -> void:
	if monitor != null and monitor.shows_desktop():
		os.start_umschalten(auf)
	else:
		os.menues_schliessen()


func _aktualisieren() -> void:
	var desktop: bool = monitor != null and monitor.shows_desktop()
	if not desktop and (os.start_offen or os.winx_offen):
		os.menues_schliessen()
	var maus := hat_maus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if maus else Input.MOUSE_MODE_HIDDEN
	_status.text = "Maus: %s   ·   Tastatur: %s" % [
		"angeschlossen" if maus else "fehlt – kein Mauszeiger",
		"angeschlossen" if hat_tastatur() else "fehlt – keine Tastenanschläge"]
	if desktop and Game.pc.has_method("temp_text"):
		_status.text += "\nHardware-Monitor: " + Game.pc.temp_text()
	var t := "Am Bildschirm – [Esc] 1 s halten: aufstehen"
	if hat_tastatur() and desktop:
		t += "\n[Win] Startmenü und Suche\n[Win] + R Ausführen · + E Explorer\n[Win] + X Schnellmenü"
	if desktop and maus:
		t += "\n[Klick] Start-Knopf: Startmenü (rechts: Schnellmenü)\n[Klick] Ein/Aus unten rechts: Herunterfahren"
	elif hat_tastatur() and monitor != null and monitor.zeigt_firmware():
		t += Game.pc.firmware_hinweis() if Game.pc.has_method("firmware_hinweis") else "\n[F2] UEFI-Setup öffnen"
	_hinweis.anzeigen(t)
	_hinweis.set_halten(_esc_t / HALTEN_ZEIT if _esc_t > 0.1 else -1.0)
