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
var menue_offen := false
var auswahl := 0             ## markierter Eintrag im Startmenü (Tastaturbedienung)

var _esc_t := -1.0           ## < 0 = Esc nicht gedrückt
var _kamera_alt: Transform3D
var _hinweis: TastenHinweis
var _status: Label
var _menue: PanelContainer
var _start_btn: Button
var _eintraege: Array = []   ## [Button, Callable]
var _titel: Label


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _ready() -> void:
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

	_start_btn = Button.new()
	_start_btn.text = "Start"
	_start_btn.anchor_top = 1
	_start_btn.anchor_bottom = 1
	_start_btn.offset_left = 24
	_start_btn.offset_right = 124
	_start_btn.offset_top = -150
	_start_btn.offset_bottom = -110
	_start_btn.focus_mode = Control.FOCUS_NONE
	_start_btn.pressed.connect(func(): _menue_umschalten(true))
	add_child(_start_btn)

	_menue = PanelContainer.new()
	_menue.anchor_top = 1
	_menue.anchor_bottom = 1
	_menue.offset_left = 24
	_menue.offset_right = 344
	_menue.offset_top = -370
	_menue.offset_bottom = -160
	var box := VBoxContainer.new()
	_menue.add_child(box)
	_titel = Label.new()
	box.add_child(_titel)
	for e in [["Herunterfahren", _herunterfahren], ["Neu starten", _neu_starten], ["Belastungstest", _belastung], ["Laufwerksdiagnose (smartctl)", _smart], ["Abbrechen", func(): _menue_umschalten(false)]]:
		var b := Button.new()
		b.text = e[0]
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(e[1])
		box.add_child(b)
		_eintraege.append([b, e[1]])
	_menue.visible = false
	add_child(_menue)


## An den Monitor setzen: Kamera vor den Bildschirm, Tasten gehen ab jetzt an das OS.
func betreten(m) -> void:
	if aktiv:
		return
	aktiv = true
	monitor = m
	visible = true
	menue_offen = false
	_esc_t = -1.0
	_titel.text = "Fenster OS – Start · angemeldet: %s" % (Game.pc.os_benutzer if Game.pc else "")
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
	menue_offen = false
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
		if not e.echo:
			taste(e.physical_keycode, e.pressed)
		get_viewport().set_input_as_handled()
	elif e is InputEventMouseButton and not hat_maus():
		# Ohne Maus kein Mauszeiger – Klicks erreichen das OS nicht.
		get_viewport().set_input_as_handled()


## Eine Taste der echten Tastatur verarbeiten (auch für Tests). Esc halten verlässt den Modus;
## alles andere erreicht das OS nur, wenn am PC eine Tastatur steckt.
func taste(code: int, gedrueckt: bool) -> void:
	if code == KEY_ESCAPE:
		if gedrueckt:
			_esc_t = 0.0
		else:
			if _esc_t >= 0.0 and _esc_t < HALTEN_ZEIT and hat_tastatur():
				_menue_umschalten(false)
				if Game.pc.has_method("tasten_fangen") and Game.pc.tasten_fangen():
					Game.pc.bios_taste(KEY_ESCAPE)
				if Game.pc.get("smart_offen"):
					Game.pc.smart_offen = false
			_esc_t = -1.0
		return
	if not gedrueckt or not hat_tastatur():
		return
	if Game.pc.has_method("tasten_fangen") and Game.pc.tasten_fangen() and code in [KEY_UP, KEY_DOWN, KEY_ENTER, KEY_KP_ENTER, KEY_F10]:
		Game.pc.bios_taste(code)
		_aktualisieren()
		return
	match code:
		KEY_F1, KEY_F2, KEY_F12:
			if Game.pc.has_method("bios_taste"):
				Game.pc.bios_taste(code)
		KEY_META:
			_menue_umschalten(not menue_offen)
			if menue_offen:
				Game.add_time(Peripherie.eingabe_zeit(3))   # ohne Maus dauert die Navigation länger
		KEY_UP:
			if menue_offen:
				auswahl = (auswahl + _sichtbar().size() - 1) % _sichtbar().size()
		KEY_DOWN:
			if menue_offen:
				auswahl = (auswahl + 1) % _sichtbar().size()
		KEY_ENTER, KEY_KP_ENTER:
			if menue_offen:
				_sichtbar()[auswahl][1].call()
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


func _menue_umschalten(auf: bool) -> void:
	menue_offen = auf and monitor != null and monitor.shows_desktop()
	auswahl = 0


## Startmenü-Einträge, die das Gerät anbietet (Belastungstest nur mit Hardware-Monitor, z. B. GamingPC).
func _sichtbar() -> Array:
	var hw: bool = Game.pc != null and Game.pc.has_method("belastung_umschalten")
	var smart: bool = Game.pc != null and Game.pc.has_method("smart_verfuegbar") and Game.pc.smart_verfuegbar()
	return _eintraege.filter(func(e):
		var n: String = e[0].text.trim_prefix("> ")
		if n.begins_with("Belastungstest"):
			return hw
		if n.begins_with("Laufwerksdiagnose"):
			return smart
		return true)


func _belastung() -> void:
	_menue_umschalten(false)
	Game.pc.belastung_umschalten()


func _smart() -> void:
	_menue_umschalten(false)
	Game.pc.smart_anzeigen()


func _herunterfahren() -> void:
	_menue_umschalten(false)
	Game.fall._os_shutdown()


func _neu_starten() -> void:
	_menue_umschalten(false)
	Game.fall._os_restart()


func _aktualisieren() -> void:
	var desktop: bool = monitor != null and monitor.shows_desktop()
	if not desktop:
		menue_offen = false
	var maus := hat_maus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if maus else Input.MOUSE_MODE_HIDDEN
	var filter := Control.MOUSE_FILTER_STOP if maus else Control.MOUSE_FILTER_IGNORE
	_start_btn.mouse_filter = filter
	_start_btn.visible = desktop
	_menue.visible = menue_offen
	var sicht := _sichtbar()
	for e in _eintraege:
		var b: Button = e[0]
		var i := sicht.find(e)
		b.visible = i >= 0
		b.mouse_filter = filter
		var name_ := b.text.trim_prefix("> ")
		if name_.begins_with("Belastungstest"):
			name_ = "Belastungstest %s" % ("beenden" if Game.pc.get("last") else "starten")
		b.text = ("> " if i == auswahl and hat_tastatur() else "") + name_
	_status.text = "Maus: %s   ·   Tastatur: %s" % [
		"angeschlossen" if maus else "fehlt – kein Mauszeiger",
		"angeschlossen" if hat_tastatur() else "fehlt – keine Tastenanschläge"]
	if desktop and Game.pc.has_method("temp_text"):
		_status.text += "\nHardware-Monitor: " + Game.pc.temp_text()
	var t := "Am Bildschirm – [Esc] 1 s halten: aufstehen"
	if hat_tastatur() and desktop and Game.pc.get("smart_offen"):
		t += "\n[Esc] Bericht schließen"
	elif hat_tastatur() and desktop:
		t += "\n[Win] Startmenü · [Enter] auswählen"
	elif hat_tastatur() and monitor != null and monitor.zeigt_firmware():
		t += Game.pc.firmware_hinweis() if Game.pc.has_method("firmware_hinweis") else "\n[F2] UEFI-Setup öffnen"
	_hinweis.anzeigen(t)
	_hinweis.set_halten(_esc_t / HALTEN_ZEIT if _esc_t > 0.1 else -1.0)
