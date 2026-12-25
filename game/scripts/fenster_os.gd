class_name FensterOS
extends SubViewport
## Oberfläche von Fenster OS im Stil von Windows 11, gerendert in eine eigene Bildfläche (1280 × 720),
## die der Monitor als Bild zeigt. Zentrierte Taskleiste, Startmenü mit Suche, Ein/Aus-Menü,
## Win+X-Menü, Dialog „Ausführen“ (Win+R) und Fenster der Apps. Bedienung wie unter Windows,
## damit das Gelernte am echten Arbeitsplatz funktioniert; Name, Logo und Hersteller sind fiktiv.
## Koordinaten: Pixel, Ursprung oben links; Taskleiste unten (48 px).

signal befehl_ausgefuehrt(befehl: String)

const BREITE := 1280
const HOEHE := 720
const LEISTE := 48
const AKZENT := Color(0.0, 0.37, 0.72)
const TEXT := Color(0.1, 0.1, 0.12)
const GRAU := Color(0.42, 0.44, 0.48)

## Einträge im Win+X-Menü wie unter Windows 11 (Text, Befehl; "" = Trennlinie)
const WINX := [
	["Installierte Apps", "appwiz.cpl"], ["Energieoptionen", "powercfg.cpl"], ["Ereignisanzeige", "eventvwr.msc"],
	["System", "msinfo32"], ["Geräte-Manager", "devmgmt.msc"], ["Netzwerkverbindungen", "ncpa.cpl"],
	["Datenträgerverwaltung", "diskmgmt.msc"], ["Computerverwaltung", "compmgmt.msc"], ["Terminal", "cmd"],
	["", ""], ["Task-Manager", "taskmgr"], ["Einstellungen", "control"], ["Datei-Explorer", "explorer"], ["Suchen", "suchen"], ["Ausführen", "run"],
	["", ""], ["Herunterfahren", "shutdown /s /t 0"], ["Neu starten", "shutdown /r /t 0"], ["Desktop", "desktop"],
]

var pc = null                ## der PC, dessen Oberfläche gezeigt wird
var start_offen := false
var winx_offen := false
var power_offen := false
var letzter_befehl := ""      ## „Ausführen“ merkt sich die letzte Eingabe wie Windows
var auswahl := 0             ## markierter Eintrag (Tastaturbedienung) in Win+X oder Suchtreffern
var meldungen: Array = []    ## Protokoll der Befehle (für Tests und Nachbesprechung)
var app_fabriken := {}       ## App-Kennung -> Callable(os) -> FensterOSFenster
## Installierte Programme (Name, Herausgeber, Installiert am, Größe) – Fälle können Einträge ergänzen
var programme: Array = [
	["Kronwerk Office 2024", "Kronwerk Software", "14.03.2025", "2,41 GB"],
	["Weitblick Browser", "Weitblick Labs", "02.12.2026", "412 MB"],
	["Kronwerk Tools", "Kronwerk", "14.03.2025", "86,3 MB"],
	["PDF-Leser Plus", "Papyrus Soft", "20.06.2026", "301 MB"],
]
## Dienste (Name, Beschreibung, Status, Starttyp)
var dienste: Array = [
	["Druckwarteschlange", "Lädt Dateien in den Speicher, um sie später zu drucken.", "Wird ausgeführt", "Automatisch"],
	["DHCP-Client", "Registriert und aktualisiert IP-Adressen und DNS-Einträge.", "Wird ausgeführt", "Automatisch"],
	["DNS-Client", "Speichert DNS-Namen zwischen.", "Wird ausgeführt", "Automatisch"],
	["Fenster Update", "Sucht nach Updates und installiert sie.", "", "Manuell"],
	["Remotedesktopdienste", "Erlaubt Verbindungen mit diesem Computer per Remotedesktop.", "", "Manuell"],
	["Zeitgeber", "Synchronisiert Datum und Uhrzeit mit Zeitservern.", "Wird ausgeführt", "Manuell"],
]
## Ereignisprotokoll System (Ebene, Datum und Uhrzeit, Quelle, Ereignis-ID, Beschreibung)
var ereignisse: Array = []
var _abgesichert_ebene: ColorRect = null
## Hexadezimale Stoppcodes zu den Namen (Microsoft Bug Check Code Reference)
const STOPPCODES := {"MEMORY_MANAGEMENT": "0x0000001A", "INACCESSIBLE_BOOT_DEVICE": "0x0000007B", "VIDEO_TDR_FAILURE": "0x00000116",
	"IRQL_NOT_LESS_OR_EQUAL": "0x0000000A", "DRIVER_IRQL_NOT_LESS_OR_EQUAL": "0x000000D1", "WHEA_UNCORRECTABLE_ERROR": "0x00000124", "PAGE_FAULT_IN_NONPAGED_AREA": "0x00000050"}
var neuer_computername := ""
var energieplan := "Ausbalanciert (empfohlen)"
var schnellstart := true
var _pc_signale = null
var _unsauber := false

var ui: Control
var _fenster_ebene: Control
var _start: PanelContainer
var _suche: LineEdit
var _angeheftet: GridContainer
var _treffer_box: VBoxContainer
var _angeheftet_titel: Label
var _treffer_titel: Label
var _treffer: Array = []      ## [befehl, eintrag, Button]
var _benutzer: Label
var _power: PanelContainer
var _power_knopf: Button      ## Ein/Aus in der Taskleiste
var _power_leiste := false    ## Ein/Aus-Menü über die Taskleiste geöffnet
var _winx: PanelContainer
var _winx_knoepfe: Array = [] ## [Button, befehl]
var _uhr: Label
var _sprache: Label
## Tastaturlayouts wie unter Windows: Win+Leertaste bzw. Alt+Umschalt wechselt, Anzeige in der Taskleiste
var layouts: Array = ["DEU"]
var layout := "DEU"
## Deutsche Tastatur, aber Layout „Englisch (USA)“: was auf dem Bildschirm ankommt
const US_ZEICHEN := {"z": "y", "y": "z", "Z": "Y", "Y": "Z", "ö": ";", "Ö": ":", "ä": "'", "Ä": "\"", "ü": "[", "Ü": "{",
	"ß": "-", "?": "_", "-": "/", "_": "?", "#": "\\", "'": "|", "+": "]", "*": "}", "/": "&", "(": "*", ")": "(", "=": ")",
	"\"": "@", "§": "#", "&": "^", "<": "\\", ">": "|"}
var _leiste_mitte: HBoxContainer
var _leiste_fenster: HBoxContainer  ## Schaltflächen der offenen Fenster
var _leiste_stand := ""             ## zuletzt gezeigte Fensterliste (neu aufbauen nur bei Änderung)
var _netz_symbol: FensterSymbol
var _meta := false
var _meta_genutzt := false
var _geplant: Array = []       ## [aktion, restsekunden]


func _init() -> void:
	size = Vector2i(BREITE, HOEHE)
	transparent_bg = false
	handle_input_locally = true
	gui_embed_subwindows = false
	render_target_update_mode = SubViewport.UPDATE_ALWAYS


func _ready() -> void:
	ui = Control.new()
	ui.size = Vector2(BREITE, HOEHE)
	add_child(ui)
	_hintergrund()
	_fenster_ebene = Control.new()
	_fenster_ebene.size = Vector2(BREITE, HOEHE - LEISTE)
	_fenster_ebene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_fenster_ebene)
	_taskleiste()
	_startmenue()
	_power_menue()
	_winx_menue()
	app_fabriken["run"] = func(os): return os._ausfuehren_dialog()
	app_fabriken["hwmon"] = func(os): return os._hardware_monitor()
	app_fabriken["smart"] = func(os): return FensterCmd.oeffnen_mit(os, "smartctl -H -A /dev/sda")
	FensterKonsolen.registrieren(self)
	_aktualisieren()


# ---------------------------------------------------------------- Aufbau

func _hintergrund() -> void:
	# Eigenes Hintergrundbild: weicher Farbverlauf mit hellem Schwung (fiktiv, Fenster-OS-Design)
	var g := Gradient.new()
	g.set_color(0, Color(0.55, 0.78, 0.98))
	g.set_color(1, Color(0.08, 0.22, 0.52))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.55)
	gt.fill_to = Vector2(1.1, 1.2)
	gt.width = 256
	gt.height = 144
	var bild := TextureRect.new()
	bild.texture = gt
	bild.stretch_mode = TextureRect.STRETCH_SCALE
	bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bild.size = Vector2(BREITE, HOEHE)
	bild.mouse_filter = Control.MOUSE_FILTER_STOP
	bild.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: menues_schliessen())
	ui.add_child(bild)
	# Abgesicherter Modus: schwarzer Hintergrund, Hinweis in allen vier Ecken (wie unter Windows)
	_abgesichert_ebene = ColorRect.new()
	_abgesichert_ebene.color = Color.BLACK
	_abgesichert_ebene.size = Vector2(BREITE, HOEHE)
	_abgesichert_ebene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_abgesichert_ebene.visible = false
	ui.add_child(_abgesichert_ebene)
	for ecke in [Vector2(12, 8), Vector2(BREITE - 252, 8), Vector2(12, HOEHE - LEISTE - 34), Vector2(BREITE - 252, HOEHE - LEISTE - 34)]:
		var l := Label.new()
		l.text = "Abgesicherter Modus"
		l.size = Vector2(240, 28)
		l.position = ecke
		if ecke.x > BREITE / 2.0:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l.add_theme_font_size_override("font_size", 20)
		l.add_theme_color_override("font_color", Color.WHITE)
		_abgesichert_ebene.add_child(l)
	var kopf := Label.new()
	kopf.text = "Fenster OS Pro 11.4.2610"
	kopf.position = Vector2(BREITE / 2.0 - 110, 8)
	kopf.add_theme_font_size_override("font_size", 16)
	kopf.add_theme_color_override("font_color", Color.WHITE)
	_abgesichert_ebene.add_child(kopf)


func _taskleiste() -> void:
	var leiste := Panel.new()
	leiste.position = Vector2(0, HOEHE - LEISTE)
	leiste.size = Vector2(BREITE, LEISTE)
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.93, 0.94, 0.96, 0.94)
	s.border_color = Color(0.8, 0.82, 0.85)
	s.border_width_top = 1
	leiste.add_theme_stylebox_override("panel", s)
	ui.add_child(leiste)
	var mitte := HBoxContainer.new()
	mitte.add_theme_constant_override("separation", 4)
	mitte.alignment = BoxContainer.ALIGNMENT_CENTER
	_leiste_mitte = mitte
	leiste.add_child(mitte)
	for e in [["start", "Start", func(): start_umschalten()], ["suche", "Suchen", func(): start_umschalten(true, true)],
			["ordner", "Explorer", func(): starten("explorer")], ["monitor", "Hardware-Monitor", func(): starten("hwmon")]]:
		var b := _start_knopf() if e[0] == "start" else _leisten_knopf(e[0], e[1])
		b.set_meta("art", e[0])
		b.pressed.connect(e[2])
		mitte.add_child(b)
	mitte.position = Vector2(BREITE / 2 - 150, 4)
	mitte.size = Vector2(300, 40)
	# Offene Fenster als Schaltflächen rechts neben den angehefteten Apps (wie unter Windows 11)
	_leiste_fenster = HBoxContainer.new()
	_leiste_fenster.add_theme_constant_override("separation", 4)
	_leiste_fenster.position = Vector2(BREITE / 2 + 110, 4)
	_leiste_fenster.size = Vector2(BREITE / 2 - 360, 40)
	leiste.add_child(_leiste_fenster)
	# Infobereich rechts: Netzwerk, Lautsprecher, Uhr
	var rechts := HBoxContainer.new()
	rechts.add_theme_constant_override("separation", 10)
	rechts.position = Vector2(BREITE - 236, 0)
	rechts.size = Vector2(226, LEISTE)
	leiste.add_child(rechts)
	# Ein/Aus direkt in der Taskleiste: Die Windows-Taste des echten Rechners öffnet
	# dessen eigenes Startmenü, daher geht Herunterfahren auch ganz ohne Tastatur.
	_power_knopf = _leisten_knopf("power", "Ein/Aus")
	_power_knopf.custom_minimum_size = Vector2(36, 40)
	_power_knopf.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_power_knopf.pressed.connect(func(): power_umschalten(true))
	rechts.add_child(_power_knopf)
	_netz_symbol = FensterSymbol.neu("netz", 18)
	_netz_symbol.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rechts.add_child(_netz_symbol)
	var ls := FensterSymbol.neu("lautsprecher", 18)
	ls.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rechts.add_child(ls)
	_sprache = Label.new()
	_sprache.add_theme_font_size_override("font_size", 12)
	_sprache.add_theme_color_override("font_color", TEXT)
	_sprache.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_sprache.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rechts.add_child(_sprache)
	_uhr = Label.new()
	_uhr.add_theme_font_size_override("font_size", 12)
	_uhr.add_theme_color_override("font_color", TEXT)
	_uhr.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_uhr.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_uhr.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rechts.add_child(_uhr)


func _leisten_knopf(art: String, tipp: String) -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(40, 40)
	b.tooltip_text = tipp
	b.add_theme_stylebox_override("hover", FensterOSFenster.stil(Color(1, 1, 1, 0.7), 4))
	var sym := FensterSymbol.neu(art, 24, AKZENT)
	sym.position = Vector2(8, 8)
	sym.size = Vector2(24, 24)
	b.add_child(sym)
	return b


## Start-Schaltfläche mit Logo und Beschriftung „Start“. Linksklick: Startmenü,
## Rechtsklick: Schnellmenü (wie Win+X bzw. Rechtsklick auf Start unter Windows).
func _start_knopf() -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(84, 40)
	b.tooltip_text = "Start (Rechtsklick: Schnellmenü)"
	b.add_theme_stylebox_override("normal", FensterOSFenster.stil(Color(1, 1, 1, 0.55), 6, Color(0.8, 0.83, 0.88)))
	b.add_theme_stylebox_override("hover", FensterOSFenster.stil(Color(1, 1, 1, 0.9), 6, AKZENT))
	b.add_theme_stylebox_override("pressed", FensterOSFenster.stil(Color(0.88, 0.92, 0.98), 6, AKZENT))
	var sym := FensterSymbol.neu("start", 24, AKZENT)
	sym.position = Vector2(8, 8)
	sym.size = Vector2(24, 24)
	sym.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(sym)
	var l := Label.new()
	l.text = "Start"
	l.position = Vector2(38, 0)
	l.size = Vector2(42, 40)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", TEXT)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)
	b.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT:
			winx_umschalten())
	return b


func _startmenue() -> void:
	_start = PanelContainer.new()
	_start.add_theme_stylebox_override("panel", FensterOSFenster.stil(Color(0.95, 0.96, 0.97, 0.98), 8, Color(0.78, 0.8, 0.84)))
	_start.size = Vector2(600, 560)
	_start.position = Vector2(BREITE / 2 - 300, HOEHE - LEISTE - 572)
	ui.add_child(_start)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	_start.add_child(v)
	var rand := MarginContainer.new()
	for seite in ["left", "right", "top"]:
		rand.add_theme_constant_override("margin_" + seite, 28)
	v.add_child(rand)
	var innen := VBoxContainer.new()
	innen.add_theme_constant_override("separation", 14)
	rand.add_child(innen)
	_suche = LineEdit.new()
	_suche.placeholder_text = "Zum Suchen hier eingeben"
	_suche.custom_minimum_size.y = 34
	_suche.add_theme_stylebox_override("normal", FensterOSFenster.stil(Color.WHITE, 17, Color(0.8, 0.82, 0.85)))
	_suche.add_theme_stylebox_override("focus", FensterOSFenster.stil(Color.WHITE, 17, AKZENT))
	_suche.add_theme_color_override("font_color", TEXT)
	_suche.add_theme_color_override("font_placeholder_color", GRAU)
	_suche.add_theme_color_override("caret_color", TEXT)
	_suche.add_theme_font_size_override("font_size", 14)
	_suche.text_changed.connect(func(_t): _suche_aktualisieren())
	_suche.text_submitted.connect(func(_t): _treffer_oeffnen(auswahl))
	innen.add_child(_suche)
	_angeheftet_titel = _ueberschrift("Angeheftet", innen)
	_angeheftet = GridContainer.new()
	_angeheftet.columns = 6
	_angeheftet.add_theme_constant_override("h_separation", 6)
	_angeheftet.add_theme_constant_override("v_separation", 10)
	# Feste Höhe mit Bildlauf: Das Startmenü bleibt so über der Taskleiste und die
	# Ein/Aus-Schaltfläche unten sichtbar, auch wenn viele Apps angeheftet sind.
	innen.add_child(_bildlauf(_angeheftet))
	_treffer_titel = _ueberschrift("Beste Übereinstimmung", innen)
	_treffer_box = VBoxContainer.new()
	_treffer_box.add_theme_constant_override("separation", 2)
	innen.add_child(_bildlauf(_treffer_box))
	var luecke := Control.new()
	luecke.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(luecke)
	# Fußleiste: Benutzer links, Ein/Aus rechts
	var fuss := PanelContainer.new()
	fuss.add_theme_stylebox_override("panel", FensterOSFenster.stil(Color(0.9, 0.91, 0.93, 0.98), 8))
	fuss.custom_minimum_size.y = 60
	v.add_child(fuss)
	var fh := HBoxContainer.new()
	fh.add_theme_constant_override("separation", 10)
	fuss.add_child(fh)
	var l := Control.new()
	l.custom_minimum_size.x = 40
	fh.add_child(l)
	var av := FensterSymbol.neu("benutzer", 30)
	av.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fh.add_child(av)
	_benutzer = Label.new()
	_benutzer.add_theme_font_size_override("font_size", 13)
	_benutzer.add_theme_color_override("font_color", TEXT)
	_benutzer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_benutzer.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_benutzer.size_flags_vertical = Control.SIZE_FILL
	fh.add_child(_benutzer)
	var ein := _leisten_knopf("power", "Ein/Aus")
	ein.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ein.pressed.connect(func(): power_umschalten(false))
	fh.add_child(ein)
	var r := Control.new()
	r.custom_minimum_size.x = 30
	fh.add_child(r)


func _bildlauf(inhalt: Control) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(544, 320)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.add_child(inhalt)
	return sc


func _ueberschrift(t: String, ziel: Control) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", TEXT)
	ziel.add_child(l)
	return l


func _app_kachel(befehl: String, e: Array) -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(88, 76)
	b.add_theme_stylebox_override("hover", FensterOSFenster.stil(Color(1, 1, 1, 0.8), 4))
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	b.add_child(v)
	var sym := FensterSymbol.neu(e[2], 30, AKZENT)
	sym.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(sym)
	var l := Label.new()
	l.text = e[1]
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", TEXT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.clip_text = true
	l.custom_minimum_size.x = 84
	v.add_child(l)
	b.pressed.connect(func(): ausfuehren(befehl))
	return b


func _power_menue() -> void:
	_power = PanelContainer.new()
	_power.add_theme_stylebox_override("panel", FensterOSFenster.stil(Color(0.97, 0.97, 0.98), 8, Color(0.78, 0.8, 0.84)))
	_power.position = Vector2(BREITE / 2 + 140, HOEHE - LEISTE - 180)
	ui.add_child(_power)
	var v := VBoxContainer.new()
	_power.add_child(v)
	for e in [["Abmelden", "shutdown /l"], ["Herunterfahren", "shutdown /s /t 0"], ["Neu starten", "shutdown /r /t 0"]]:
		var b := _menue_eintrag(e[0])
		b.pressed.connect(func(): ausfuehren(e[1]))
		v.add_child(b)


func _menue_eintrag(t: String) -> Button:
	var b := Button.new()
	b.text = t
	b.flat = true
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(240, 30)
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", TEXT)
	b.add_theme_color_override("font_hover_color", TEXT)
	b.add_theme_color_override("font_disabled_color", Color(0.65, 0.66, 0.68))
	for k in ["normal", "disabled", "pressed", "focus"]:
		b.add_theme_stylebox_override(k, _eintrag_stil(Color(0, 0, 0, 0)))
	b.add_theme_stylebox_override("hover", _eintrag_stil(Color(0.88, 0.9, 0.93)))
	return b


static func _eintrag_stil(farbe: Color) -> StyleBoxFlat:
	var s := FensterOSFenster.stil(farbe, 4)
	s.content_margin_left = 14
	s.content_margin_right = 14
	return s


func _winx_menue() -> void:
	_winx = PanelContainer.new()
	_winx.add_theme_stylebox_override("panel", FensterOSFenster.stil(Color(0.97, 0.97, 0.98), 8, Color(0.78, 0.8, 0.84)))
	ui.add_child(_winx)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	_winx.add_child(v)
	for e in WINX:
		if e[0] == "":
			var h := HSeparator.new()
			v.add_child(h)
			continue
		var b := _menue_eintrag(e[0])
		b.pressed.connect(func(): ausfuehren(e[1]))
		v.add_child(b)
		_winx_knoepfe.append([b, e[1]])


# ---------------------------------------------------------------- Bedienung

## Am Bildschirm Platz nehmen: zum Desktop dieses PCs wechseln.
func verbinden(pc_) -> void:
	pc = pc_
	_aktualisieren()


func start_umschalten(auf: Variant = null, _suchen: bool = false) -> void:
	var neu: bool = (not start_offen) if auf == null else bool(auf)
	menues_schliessen()
	start_offen = neu
	if start_offen:
		_suche.text = ""
		auswahl = 0
	_suche_aktualisieren()
	if start_offen:
		_suche.grab_focus()


## Ein/Aus-Menü (Abmelden, Herunterfahren, Neu starten) umschalten.
## aus_leiste = über den Knopf in der Taskleiste, sonst über den Knopf im Startmenü.
func power_umschalten(aus_leiste: bool) -> void:
	var neu := not (power_offen and _power_leiste == aus_leiste)
	if aus_leiste:
		menues_schliessen()
	power_offen = neu
	_power_leiste = aus_leiste and neu
	_aktualisieren()


func winx_umschalten() -> void:
	var neu := not winx_offen
	menues_schliessen()
	winx_offen = neu
	auswahl = _erster_winx()
	_aktualisieren()


func menues_schliessen() -> void:
	start_offen = false
	winx_offen = false
	power_offen = false
	_power_leiste = false
	_aktualisieren()


func ist_gebaut(app: String) -> bool:
	if app in ["dsa", "srvfs", "dnsmgmt", "wolke", "geraete", "gpmc"]:
		return FensterAD.verfuegbar()
	if app in ["srvevt", "srvdienste"]:
		return FensterAD.verfuegbar() and Kundendomaene.aktiv.app != null
	if app in ["intranet", "inetmgr"]:
		return FensterAD.verfuegbar() and Kundendomaene.aktiv.web != null
	if app == "srvfsrm":
		return FensterAD.verfuegbar() and Kundendomaene.aktiv.kontingent != null
	if app == "registrar":
		return FensterAD.verfuegbar() and Kundendomaene.aktiv.maildns != null
	if app == "ablage":
		return FensterAD.verfuegbar() and Kundendomaene.aktiv.dateien != null
	if app == "hwmon":
		return pc != null and pc.has_method("belastung_umschalten")
	if app == "smart":
		return pc != null and pc.has_method("smart_verfuegbar") and pc.smart_verfuegbar()
	return app_fabriken.has(app)


## App öffnen (oder nach vorn holen, wenn schon offen).
func starten(app: String) -> FensterOSFenster:
	menues_schliessen()
	for f in _fenster_ebene.get_children():
		if f is FensterOSFenster and f.id == app and not f.is_queued_for_deletion():
			_fenster_ebene.move_child(f, -1)
			f.visible = true   # nach „Desktop anzeigen“ wieder einblenden
			return f
	if not ist_gebaut(app):
		return null
	var f: FensterOSFenster = app_fabriken[app].call(self)
	f.id = app
	_fenster_ebene.add_child(f)
	f.reset_size()
	if f.position == Vector2.ZERO:
		f.position = ((Vector2(BREITE, HOEHE - LEISTE) - f.size) / 2).round().max(Vector2.ZERO)
	if f.has_meta("fokus"):
		var feld: LineEdit = f.get_meta("fokus")
		feld.grab_focus()
		feld.select_all()
	Game.add_time(3)
	return f


## Befehl wie in „Ausführen“, Suche oder Eingabeaufforderung: öffnet die passende App.
## Liefert "" bei Erfolg, sonst die Fehlermeldung (die Eingabeaufforderung zeigt sie als Text).
func ausfuehren(eingabe: String, als_dialog: bool = true) -> String:
	var z: Array = FensterBefehle.zerlegen(eingabe)
	var prog: String = z[0]
	if prog == "":
		return ""
	meldungen.append(eingabe.strip_edges())
	befehl_ausgefuehrt.emit(eingabe.strip_edges())
	if Game.fall:
		Game.fall.log_event("Fenster OS: " + eingabe.strip_edges())
	match prog:
		"run":
			starten("run")
			return ""
		"desktop":
			# Win+D wie unter Windows: blendet alle Fenster aus, ein zweites Mal wieder ein
			menues_schliessen()
			var zeigen := offene_fenster().is_empty()
			for f in _fenster_ebene.get_children():
				f.visible = zeigen
			return ""
		"suchen":
			start_umschalten(true, true)
			return ""
		"shutdown":
			return _shutdown(z[1], als_dialog)
	if prog in ["g:", "g:\\"] and ist_gebaut("ablage"):
		return _unc("\\\\srv-dc01\\ablage", als_dialog)   # Laufwerk G: = \\SRV-DC01\Ablage (Gruppenrichtlinie)
	if prog.begins_with("\\\\"):
		return _unc(prog, als_dialog)
	var e = FensterBefehle.finden(prog)
	if e == null:
		var t := "„%s“ wurde nicht gefunden. Vergewissern Sie sich, dass Sie den Namen richtig eingegeben haben, und wiederholen Sie den Vorgang." % eingabe.strip_edges()
		if als_dialog:
			meldung(eingabe.strip_edges(), t, "fehler")
		return t
	if not ist_gebaut(e[0]):
		var t2 := "%s gibt es in dieser Version von Fenster OS noch nicht (folgt mit Kapitel %d)." % [e[1], e[3]]
		if als_dialog:
			meldung("Fenster OS", t2, "info")
		return t2
	# Konsole für einen anderen Computer (wie fsmgmt.msc /computer=SRV-DC01)
	var ziel := ""
	for a in z[1]:
		if str(a).to_lower().begins_with("/computer="):
			ziel = str(a).substr(10).to_lower().trim_prefix("\\\\")
	if ziel != "" and e[0] in ["eventvwr", "services"]:
		var host := ziel.get_slice(".", 0)
		if e[0] == "eventvwr" and host == Kundendomaene.DC.to_lower() and ist_gebaut("srvevt"):
			starten("srvevt")
			return ""
		if e[0] == "services" and host == KundenAppServer.NAME.to_lower() and ist_gebaut("srvdienste"):
			starten("srvdienste")
			return ""
		var t4 := "Die Verbindung mit \\\\%s ist fehlgeschlagen. Der Computer ist nicht erreichbar oder der Name ist falsch." % ziel
		if als_dialog:
			meldung(e[1], t4, "fehler")
		return t4
	if ziel != "" and e[0] == "fsmgmt":
		if FensterAD.verfuegbar() and ziel.get_slice(".", 0) == Kundendomaene.DC.to_lower():
			starten("srvfs")
			return ""
		var t3 := "Der Computer \\\\%s kann nicht gefunden werden. Netzwerkpfad und Namen prüfen." % ziel
		if als_dialog:
			meldung(e[1], t3, "fehler")
		return t3
	starten(e[0])
	return ""


## Netzwerkpfad wie \\srv-dc01\ablage\verwaltung: öffnet den Datei-Explorer der Freigabe (4.15).
func _unc(pfad: String, als_dialog: bool) -> String:
	var teile := pfad.trim_prefix("\\\\").split("\\", false)
	var host := teile[0].get_slice(".", 0) if teile.size() > 0 else ""
	var freigabe := teile[1] if teile.size() > 1 else ""
	if ist_gebaut("ablage") and host == KundenDateien.SERVER.to_lower() and freigabe == KundenDateien.FREIGABE.to_lower():
		var f := starten("ablage")
		if f != null and teile.size() > 2 and f.has_meta("zustand"):
			for o in Kundendomaene.aktiv.dateien.ordner:
				if str(o).to_lower() == teile[2]:
					f.get_meta("zustand")["ordner"] = o
					f.get_meta("zeigen").call()
		return ""
	var t := "Auf %s kann nicht zugegriffen werden.\nFehlercode: 0x80070035\nDer Netzwerkpfad wurde nicht gefunden." % pfad
	if als_dialog:
		meldung("Netzwerkfehler", t, "fehler")
	return t


func _shutdown(args: Array, als_dialog: bool) -> String:
	var r: Array = FensterBefehle.shutdown_auswerten(args)
	if r[0] == "fehler":
		if als_dialog:
			meldung("shutdown", r[1], "fehler")
		return r[1]
	if r[0] == "abbrechen":
		if _geplant.is_empty():
			return "Das System kann nicht heruntergefahren werden, da es nicht heruntergefahren wird."
		_geplant = []
		meldung("Fenster OS", "Die Abmeldung wurde abgebrochen.", "info")
		return ""
	menues_schliessen()
	if r[0] == "abmelden":
		abmelden()
		return ""
	if r[1] <= 0:
		_energie(r[0])
	else:
		_geplant = [r[0], float(r[1])]
		meldung("Fenster OS", "Der Computer wird in %d Sekunden %s. Abbrechen mit: shutdown /a" % [r[1], "heruntergefahren" if r[0] == "aus" else "neu gestartet"], "info")
	return ""


## Abmelden (shutdown /l, Energiemenü): alle Fenster schließen; die Anmeldung danach ist neu (Fall-Hook os_abgemeldet()).
func abmelden() -> void:
	menues_schliessen()
	for f in _fenster_ebene.get_children():
		f.queue_free()
	if Game.fall:
		Game.fall.log_event("OS: Abgemeldet")
		if Game.fall.has_method("os_abgemeldet"):
			Game.fall.os_abgemeldet()
		else:
			Game.add_time(60)
	meldung("Fenster OS", "Abgemeldet. %s hat sich neu angemeldet." % (str(pc.os_benutzer) if pc else "Benutzer"), "info")


func _energie(aktion: String) -> void:
	for f in _fenster_ebene.get_children():
		f.queue_free()
	if Game.fall == null:
		return
	if aktion == "aus":
		Game.fall._os_shutdown()
	else:
		Game.fall._os_restart()


## Meldungsfenster wie die Dialoge von Windows (Symbol, Text, OK).
func meldung(titel: String, t: String, symbol: String = "info") -> FensterOSFenster:
	var f := FensterOSFenster.new(titel, "app")
	f.custom_minimum_size = Vector2(440, 0)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	f.inhalt.add_child(h)
	var s := FensterSymbol.neu(symbol, 32, AKZENT)
	s.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(s)
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 360
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", TEXT)
	if t.count("\n") > 26 or t.length() > 1600:
		# Lange Ausgaben (z. B. Netzwerkverbindungsdetails) mit Bildlauf, damit OK auf dem Bildschirm bleibt
		var rollen := ScrollContainer.new()
		rollen.custom_minimum_size = Vector2(380, 440)
		rollen.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		rollen.add_child(l)
		h.add_child(rollen)
	else:
		h.add_child(l)
	var knoepfe := HBoxContainer.new()
	knoepfe.alignment = BoxContainer.ALIGNMENT_END
	f.inhalt.add_child(knoepfe)
	var ok := FensterOSFenster.knopf("OK", true)
	ok.pressed.connect(f.schliessen)
	knoepfe.add_child(ok)
	f.id = "meldung"
	_fenster_ebene.add_child(f)
	f.reset_size()
	f.position = ((Vector2(BREITE, HOEHE - LEISTE) - f.size) / 2).round().max(Vector2.ZERO)
	return f


## Oberstes offenes Fenster (für Esc und Enter) oder null.
func oberstes() -> Variant:
	var kinder := _fenster_ebene.get_children()
	for i in range(kinder.size() - 1, -1, -1):
		var f = kinder[i]
		if f is FensterOSFenster and f.visible and not f.is_queued_for_deletion():
			return f
	return null


func offene_fenster() -> Array:
	return _fenster_ebene.get_children().filter(func(f): return f is FensterOSFenster and f.visible and not f.is_queued_for_deletion()).map(func(f): return f.id)


# ---------------------------------------------------------------- Ausführen (Win+R)

var _run_feld: LineEdit

func _ausfuehren_dialog() -> FensterOSFenster:
	var f := FensterOSFenster.new("Ausführen", "ausfuehren")
	f.custom_minimum_size = Vector2(420, 0)
	f.position = Vector2(12, HOEHE - LEISTE - 210)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	f.inhalt.add_child(h)
	h.add_child(FensterSymbol.neu("ausfuehren", 32, AKZENT))
	var l := Label.new()
	l.text = "Geben Sie den Namen eines Programms, Ordners oder Dokuments ein. Fenster OS öffnet es dann."
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 330
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", TEXT)
	h.add_child(l)
	var zeile := HBoxContainer.new()
	zeile.add_theme_constant_override("separation", 8)
	f.inhalt.add_child(zeile)
	var oe := Label.new()
	oe.text = "Öffnen:"
	oe.add_theme_font_size_override("font_size", 13)
	oe.add_theme_color_override("font_color", TEXT)
	zeile.add_child(oe)
	_run_feld = LineEdit.new()
	_run_feld.text = letzter_befehl
	_run_feld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_run_feld.add_theme_stylebox_override("normal", FensterOSFenster.stil(Color.WHITE, 4, Color(0.7, 0.72, 0.75)))
	_run_feld.add_theme_stylebox_override("focus", FensterOSFenster.stil(Color.WHITE, 4, AKZENT))
	_run_feld.add_theme_color_override("font_color", TEXT)
	_run_feld.add_theme_color_override("caret_color", TEXT)
	_run_feld.add_theme_color_override("selection_color", Color(0.6, 0.78, 1.0))
	_run_feld.text_submitted.connect(func(_t): _run_ok(f))
	zeile.add_child(_run_feld)
	var knoepfe := HBoxContainer.new()
	knoepfe.alignment = BoxContainer.ALIGNMENT_END
	knoepfe.add_theme_constant_override("separation", 8)
	f.inhalt.add_child(knoepfe)
	var ok := FensterOSFenster.knopf("OK", true)
	ok.pressed.connect(func(): _run_ok(f))
	knoepfe.add_child(ok)
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	knoepfe.add_child(ab)
	var du := FensterOSFenster.knopf("Durchsuchen …")
	du.disabled = true
	knoepfe.add_child(du)
	f.set_meta("fokus", _run_feld)
	return f


func _run_ok(f: FensterOSFenster) -> void:
	var t := _run_feld.text.strip_edges()
	if t == "":
		return
	letzter_befehl = t
	f.schliessen()
	ausfuehren(t)


# ---------------------------------------------------------------- Hardware-Monitor (fiktives Tool)

func _hardware_monitor() -> FensterOSFenster:
	var f := FensterOSFenster.new("Hardware-Monitor (Kronwerk Tools)", "monitor")
	f.custom_minimum_size = Vector2(460, 0)
	var werte := f.text("", 14)
	werte.set_meta("werte", true)
	var knopf := FensterOSFenster.knopf("Belastungstest starten", true)
	knopf.custom_minimum_size.x = 220
	knopf.pressed.connect(func(): if pc: pc.belastung_umschalten())
	f.inhalt.add_child(knopf)
	f.set_meta("knopf", knopf)
	f.text("Der Belastungstest setzt CPU und Grafikkarte unter Volllast. Temperatur und Lüfterdrehzahl dabei beobachten.", 12, GRAU)
	var aktual := func():
		if pc and pc.has_method("temp_text"):
			werte.text = str(pc.temp_text()).replace(" · ", "\n")
			knopf.text = "Belastungstest %s" % ("beenden" if pc.get("last") else "starten")
	f.set_meta("aktualisieren", aktual)
	aktual.call()
	return f


# ---------------------------------------------------------------- Tastatur

## Taste der Tastatur am PC verarbeiten (Windows-Taste, Kürzel, Text in Eingabefelder).
func taste_event(e: InputEventKey) -> void:
	var code: int = e.physical_keycode if e.physical_keycode != 0 else e.keycode
	if code == KEY_META:
		if e.pressed:
			_meta = true
			_meta_genutzt = false
		else:
			if _meta and not _meta_genutzt:
				start_umschalten()
			_meta = false
		return
	if not e.pressed:
		return
	# Alt+Umschalt wechselt das Eingabelayout (Windows-Standard)
	if (code == KEY_SHIFT and e.alt_pressed) or (code == KEY_ALT and e.shift_pressed):
		layout_wechseln()
		return
	if _meta:
		_meta_genutzt = true
		match code:
			KEY_R:
				starten("run")
			KEY_E:
				starten("explorer")
			KEY_X:
				winx_umschalten()
			KEY_P:
				starten("projizieren")
			KEY_SPACE:
				layout_wechseln()
			KEY_D:
				ausfuehren("desktop")
			KEY_S:
				start_umschalten(true, true)
		return
	if code == KEY_ESCAPE:
		if start_offen or winx_offen or power_offen:
			menues_schliessen()
		else:
			var f = oberstes()
			if f:
				f.schliessen()
		return
	if winx_offen:
		var n := _winx_knoepfe.size()
		match code:
			KEY_UP:
				auswahl = (auswahl + n - 1) % n
			KEY_DOWN:
				auswahl = (auswahl + 1) % n
			KEY_ENTER, KEY_KP_ENTER:
				var befehl: String = _winx_knoepfe[auswahl][1]
				ausfuehren(befehl)
		_aktualisieren()
		return
	if start_offen and _treffer.size() > 0 and code in [KEY_UP, KEY_DOWN]:
		auswahl = (auswahl + (1 if code == KEY_DOWN else _treffer.size() - 1)) % _treffer.size()
		_suche_aktualisieren()
		return
	var feld = gui_get_focus_owner()
	if feld is LineEdit and feld.is_visible_in_tree():
		_in_feld(feld, e, code)


## Texteingabe direkt ins Eingabefeld (unabhängig davon, wie das Fenster den Fokus bekommt).
func _in_feld(feld: LineEdit, e: InputEventKey, code: int) -> void:
	match code:
		KEY_ENTER, KEY_KP_ENTER:
			feld.text_submitted.emit(feld.text)
		KEY_TAB:
			# Formulare: Tab springt ins nächste Feld wie unter Windows
			var naechstes := feld.find_next_valid_focus()
			if naechstes:
				naechstes.grab_focus()
		KEY_BACKSPACE:
			if feld.has_selection():
				_auswahl_loeschen(feld)
			elif feld.caret_column > 0:
				feld.delete_text(feld.caret_column - 1, feld.caret_column)
			feld.text_changed.emit(feld.text)
		KEY_LEFT:
			feld.caret_column = maxi(0, feld.caret_column - 1)
		KEY_RIGHT:
			feld.caret_column = mini(feld.text.length(), feld.caret_column + 1)
		_:
			if e.unicode >= 32:
				if feld.has_selection():
					_auswahl_loeschen(feld)
				var zeichen := char(e.unicode)
				# Taste ohne Kontakt (Flüssigkeitsschaden an der Tastatur, 6.15): kommt nicht an
				if pc != null and pc.has_method("taste_tot") and pc.taste_tot(zeichen):
					return
				if layout == "ENG":
					zeichen = US_ZEICHEN.get(zeichen, zeichen)
				feld.insert_text_at_caret(zeichen)
				feld.text_changed.emit(feld.text)


func _auswahl_loeschen(feld: LineEdit) -> void:
	var von := feld.get_selection_from_column()
	var bis := feld.get_selection_to_column()
	feld.deselect()
	feld.delete_text(von, bis)
	feld.caret_column = von


## Nächstes Eingabelayout (nur wenn mehrere installiert sind).
func layout_wechseln() -> void:
	if layouts.size() < 2:
		return
	layout = layouts[(layouts.find(layout) + 1) % layouts.size()]
	if Game.fall:
		Game.fall.log_event("Eingabelayout: " + layout)
		if Game.fall.has_method("layout_gewechselt"):
			Game.fall.layout_gewechselt(layout)
	_aktualisieren()


## Für Tests und den Bildschirmmodus: Text Zeichen für Zeichen tippen.
func tippen(t: String) -> void:
	for i in t.length():
		var e := InputEventKey.new()
		e.pressed = true
		e.unicode = t.unicode_at(i)
		taste_event(e)


## Taste per Code (Tests): drücken und loslassen.
func druecken(code: int, halten_meta: bool = false) -> void:
	if halten_meta:
		_taste(KEY_META, true)
	_taste(code, true)
	_taste(code, false)
	if halten_meta:
		_taste(KEY_META, false)


func _taste(code: int, gedrueckt: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = gedrueckt
	taste_event(e)


# ---------------------------------------------------------------- Anzeige

func _suche_aktualisieren() -> void:
	for c in _angeheftet.get_children():
		c.queue_free()
	for c in _treffer_box.get_children():
		c.queue_free()
	_treffer.clear()
	var t := _suche.text if _suche else ""
	_angeheftet.get_parent().visible = t == ""
	_treffer_box.get_parent().visible = t != ""
	_angeheftet_titel.visible = t == ""
	_treffer_titel.visible = t != ""
	if t == "":
		for b in FensterBefehle.KATALOG:
			var e: Array = FensterBefehle.KATALOG[b]
			if ist_gebaut(e[0]) and b != "control":
				_angeheftet.add_child(_app_kachel(b, e))
	else:
		var liste: Array = FensterBefehle.suchen(t, ist_gebaut)
		if liste.is_empty():
			liste = [[t, ["", "„%s“ ausführen" % t, "ausfuehren", 0]]]
		auswahl = clampi(auswahl, 0, liste.size() - 1)
		for i in liste.size():
			var tr: Array = liste[i]
			var befehl_zeigen: bool = tr[1][0] != "" and tr[1][0] != "run" and not str(tr[0]).begins_with("shutdown")
			var b := _menue_eintrag("%s%s" % [tr[1][1], ("   ·   %s" % tr[0]) if befehl_zeigen else ""])
			b.custom_minimum_size.x = 520
			if i == auswahl:
				b.add_theme_stylebox_override("normal", _eintrag_stil(Color(0.85, 0.9, 0.97)))
			var nr := i
			b.pressed.connect(func(): _treffer_oeffnen(nr))
			_treffer_box.add_child(b)
			_treffer.append([tr[0], tr[1], b])
	_aktualisieren()


func _treffer_oeffnen(i: int) -> void:
	if i < 0 or i >= _treffer.size():
		return
	var befehl: String = _treffer[i][0]
	menues_schliessen()
	ausfuehren(befehl)


func angeheftet_namen() -> Array:
	var namen: Array = []
	for b in FensterBefehle.KATALOG:
		var e: Array = FensterBefehle.KATALOG[b]
		if ist_gebaut(e[0]) and b != "control":
			namen.append(e[1])
	return namen


func treffer_namen() -> Array:
	return _treffer.map(func(t): return t[1][1])


func _erster_winx() -> int:
	return 0


func _aktualisieren() -> void:
	if _start == null or _leiste_mitte == null:
		return
	_start.visible = start_offen
	_power.visible = power_offen and (start_offen or _power_leiste)
	if _power.visible:
		_power.reset_size()
		if _power_leiste and _power_knopf != null:
			_power.position = Vector2(minf(_power_knopf.global_position.x - 100, BREITE - _power.size.x - 8), HOEHE - LEISTE - _power.size.y - 6)
		else:
			_power.position = Vector2(BREITE / 2 + 140, HOEHE - LEISTE - 180)
	_winx.visible = winx_offen
	if _winx_knoepfe.size() > 0:
		_winx.reset_size()
		# Wie unter Windows 11 mit zentrierter Taskleiste: über der Start-Schaltfläche
		var start_x := 8.0
		if _leiste_mitte.get_child_count() > 0:
			start_x = (_leiste_mitte.get_child(0) as Control).global_position.x
		_winx.position = Vector2(start_x, HOEHE - LEISTE - _winx.size.y - 6)
	for i in _winx_knoepfe.size():
		var b: Button = _winx_knoepfe[i][0]
		var z: Array = FensterBefehle.zerlegen(_winx_knoepfe[i][1])
		var e = FensterBefehle.finden(z[0])
		b.disabled = e != null and not ist_gebaut(e[0])
		b.add_theme_stylebox_override("normal", _eintrag_stil(Color(0.85, 0.9, 0.97) if i == auswahl and winx_offen else Color(0, 0, 0, 0)))
	_benutzer.text = str(pc.os_benutzer) if pc else ""
	for b in _leiste_mitte.get_children():
		if b.get_meta("art", "") == "monitor":
			b.visible = ist_gebaut("hwmon")


## Taskleiste: je offenes Fenster eine Schaltfläche mit Symbol; Strich darunter, breiter beim aktiven Fenster.
## Klick holt das Fenster nach vorn bzw. blendet das aktive aus (wie Minimieren), ausgeblendete kommen zurück.
func _leiste_fenster_aktualisieren() -> void:
	if _leiste_fenster == null:
		return
	var liste: Array = []
	for f in _fenster_ebene.get_children():
		if f is FensterOSFenster and not f.is_queued_for_deletion():
			liste.append(f)
	var oben = oberstes()
	var stand := ""
	for f in liste:
		stand += "%d:%s:%s:%s;" % [f.get_instance_id(), f.visible, f == oben, f.titel_label.text]
	if stand == _leiste_stand:
		return
	_leiste_stand = stand
	for k in _leiste_fenster.get_children():
		_leiste_fenster.remove_child(k)
		k.queue_free()
	for f in liste.slice(maxi(0, liste.size() - 6)):
		var b := _leisten_knopf(f.symbol_art, f.titel_label.text)
		b.set_meta("fenster", f)
		var aktiv: bool = f == oben
		var strich := ColorRect.new()
		strich.color = AKZENT if aktiv else GRAU
		strich.size = Vector2(16 if aktiv else 6, 3)
		strich.position = Vector2(20 - strich.size.x / 2, 36)
		strich.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(strich)
		if aktiv:
			b.add_theme_stylebox_override("normal", FensterOSFenster.stil(Color(1, 1, 1, 0.6), 4))
		b.pressed.connect(func(): fenster_umschalten(f))
		_leiste_fenster.add_child(b)


## Schaltfläche eines Fensters in der Taskleiste.
func fenster_umschalten(f: FensterOSFenster) -> void:
	if not is_instance_valid(f) or f.is_queued_for_deletion():
		return
	menues_schliessen()
	if f.visible and f == oberstes():
		f.visible = false
		return
	f.visible = true
	_fenster_ebene.move_child(f, -1)


## Uhr im Infobereich: Mit CMOS-Batterie (Gaming-PC) zeigt sie die Systemuhr des PCs,
## nach einem CMOS-Reset also das Werksdatum – wie unter Windows ohne Zeitsynchronisierung.
func uhr_text() -> String:
	var cmos = pc.get("cmos") if pc else null
	if cmos != null and cmos.has_method("uhr_text"):
		var teile: PackedStringArray = str(cmos.uhr_text()).split(" ")
		if teile.size() == 2:
			return "%s\n%s" % [teile[1], teile[0]]
	var now := int(Fall1.START_CLOCK + (Game.fall.game_time if Game.fall else 0.0)) + int(pc.get("uhr_versatz") if pc and pc.get("uhr_versatz") != null else 0) + FensterZeit.versatz(pc)
	now = posmod(now, 86400)
	var d := Time.get_date_dict_from_system()
	return "%02d:%02d\n%02d.%02d.%d" % [now / 3600 % 24, (now / 60) % 60, d["day"], d["month"], d["year"]]


## Zeitstempel für das Ereignisprotokoll (Spieluhr, heutiges Datum).
func zeitstempel() -> String:
	var d := Time.get_date_dict_from_system()
	var now := int(Fall1.START_CLOCK + (Game.fall.game_time if Game.fall else 0.0))
	return "%02d.%02d.%d %02d:%02d:%02d" % [d["day"], d["month"], d["year"], now / 3600, (now / 60) % 60, now % 60]


func ereignis(ebene: String, quelle: String, id: int, text: String) -> void:
	ereignisse.append([ebene, zeitstempel(), quelle, str(id), text])


## Ereignisse des PCs mitschreiben wie das Systemprotokoll von Windows.
func _signale_verbinden(p) -> void:
	_pc_signale = p
	ereignisse.clear()
	if p == null:
		return
	ereignis("Informationen", "Kernel-General", 12, "Das Betriebssystem wurde gestartet.")
	p.os_started.connect(func():
		if _unsauber:
			ereignis("Kritisch", "Kernel-Power", 41, "Das System wurde neu gestartet, ohne dass es zuvor ordnungsgemäß heruntergefahren wurde. Ursache kann sein, dass das System nicht mehr reagiert hat, abgestürzt ist oder die Stromversorgung unerwartet unterbrochen wurde.")
			_unsauber = false
		ereignis("Informationen", "Kernel-General", 12, "Das Betriebssystem wurde gestartet."))
	if p.has_signal("systemereignis"):
		p.systemereignis.connect(ereignis)
	if p.has_signal("absturz"):
		p.absturz.connect(func():
			var code: String = str(p.get("bsod_code"))
			ereignis("Fehler", "BugCheck", 1001, "Der Computer wurde nach einem schwerwiegenden Fehler neu gestartet. Der Fehlercode war: %s (%s). Ein Abbild wurde gespeichert in: C:\\Windows\\MEMORY.DMP." % [STOPPCODES.get(code, "0x00000000"), code])
			_unsauber = true)
	p.powered_off.connect(func(sauber: bool):
		if sauber:
			ereignis("Informationen", "User32", 1074, "Der Prozess explorer.exe hat das Herunterfahren dieses Computers für den Benutzer %s eingeleitet." % str(p.os_benutzer))
		else:
			_unsauber = true)


func _process(delta: float) -> void:
	if Game.pc != _pc_signale:
		_signale_verbinden(Game.pc)
		pc = Game.pc
	if _uhr == null:
		return
	_uhr.text = uhr_text()
	_sprache.text = layout
	_sprache.visible = layouts.size() > 1
	var modus = pc.get("abgesichert") if pc != null else null
	_abgesichert_ebene.visible = modus != null and str(modus) != ""
	if pc and Game.net:
		_netz_symbol.art = "netz" if "VLAN" in str(Game.net.status_short(pc)) and FensterCmd.adapter_name(pc) != "" else "netz_aus"
		_netz_symbol.queue_redraw()
	for f in _fenster_ebene.get_children():
		if f.has_meta("aktualisieren"):
			f.get_meta("aktualisieren").call()
	_leiste_fenster_aktualisieren()
	if not _geplant.is_empty():
		_geplant[1] -= delta * Game.speed
		if _geplant[1] <= 0.0:
			var a: String = _geplant[0]
			_geplant = []
			_energie(a)
