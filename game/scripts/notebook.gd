class_name Notebook
extends OfficePC
## Business-Notebook „Kronwerk Pendel 14 G3“ (fiktiv, 14", 1,4 kg) für Kapitel 9: Unterseite mit zehn
## Kreuzschlitzschrauben (M2 × 3 über dem Akku, sonst M2 × 5) und geclipster Abdeckung, innen Akku (Li-Ion
## 3 Zellen, 11,4 V, 54 Wh) mit Stecker am Mainboard, Tastatur-Flachbandkabel in einer ZIF-Buchse mit
## Klappverriegelung, SO-DIMM, M.2-SSD, Lüfter, Scharniere mit je drei M2,5-Schrauben; vorn im Deckel das
## eDP-Panel hinter einer geclipsten Blende (vier Schrauben, Stecker auf der Panelrückseite).
## Gearbeitet wird in der Feinarbeit-Ansicht (Notebook = Ziel): Ebene „unten“ (umgedreht, [L]) und
## „display“ (Deckel offen, [R]). Strom kommt über das USB-C-Netzteil (c14 = USB-C-Ladebuchse) oder den Akku;
## UEFI-Setup mit Akku-Informationen und Servicemodus („Akku vorübergehend trennen“) über [F2] im POST.
## Lokal: Vorderkante (Handballenauflage) nach −Z, Scharniere hinten (+Z), Unterseite bei y = 0; aus Sicht des
## Benutzers (Blick nach +Z) liegt +X links. Der Deckel dreht um die Achse y = NB_H, z = SCHARNIER_Z.

const NB_W := 0.322
const NB_D := 0.218
const NB_H := 0.0185
const LID_T := 0.0055
const SCHARNIER_Z := NB_D / 2 - 0.008
const OFFEN := 110.0          ## Öffnungswinkel in Grad
const OFFEN_LOSE := 138.0     ## mit lockeren Scharnierschrauben kippt der Deckel nach hinten
const MODELL := "Kronwerk Pendel 14 G3"
const NENN_WH := 54.0
const PANEL := "KW140FHD-30"  ## Teilenummer des Panels (Aufkleber auf der Rückseite)
const GRAU := Color(0.2, 0.21, 0.23)
const GRAU_HELL := Color(0.27, 0.28, 0.3)
const STAHL := Color(0.66, 0.67, 0.7)
const PLATINE := Color(0.04, 0.17, 0.11)

## Bodenschrauben: Position (x, z) auf der Unterseite und Soll-Länge in mm
const BODEN := [
	[0.135, -0.093, "5"], [0.045, -0.093, "3"], [-0.045, -0.093, "3"], [-0.135, -0.093, "5"],
	[0.148, 0.008, "5"], [-0.148, 0.008, "5"],
	[0.14, 0.098, "5"], [0.05, 0.098, "5"], [-0.05, 0.098, "5"], [-0.14, 0.098, "5"],
]
## Akkuschrauben (M2 × 4) an den Laschen des Akkus
const AKKU_SCHR := [[0.112, -0.096], [-0.112, -0.096], [0.112, -0.04], [-0.112, -0.04]]
## Scharnierschrauben (M2,5 × 4): links (+X) und rechts (−X)
const SCHARNIER := [[0.128, 0.08], [0.148, 0.08], [0.138, 0.1], [-0.128, 0.08], [-0.148, 0.08], [-0.138, 0.1]]
## Panelschrauben (M2 × 3) im Deckel: x, z (Deckel-lokal)
const PANEL_SCHR := [[0.1585, -0.045], [-0.1585, -0.045], [0.1585, -0.185], [-0.1585, -0.185]]
const BILD_Z := -0.115        ## Bildmitte im Deckel (Deckel-lokal)
const BILD := Vector2(0.309, 0.174)

# --- Zustand (Fälle setzen ihn vor dem Einfügen oder in fehler_einbauen())
var deckel_offen := false
var deckel_winkel := 0.0
var boden := "zu"             ## "zu" (geclipst), "ab"
var boden_ist: Array = []     ## je Loch: Länge der steckenden Schraube ("3"/"5") oder ""
var boden_matte: Array = []   ## je Loch: Schraube liegt sortiert auf der Magnetmatte ("" = nicht)
var lose := {"3": 0, "5": 0}  ## unsortiert abgelegte Bodenschrauben
var akku_zustand := "gut"     ## "gut", "gealtert", "geblaeht", "beschaedigt"
var akku_ort := "drin"        ## "drin", "raus"
var akku_steckt := true
var akku_service := false     ## UEFI: Akku vorübergehend getrennt (bis das Netzteil wieder steckt)
var akku_schrauben: Array = [true, true, true, true]
var akku_wh := 51.8           ## volle Ladekapazität
var akku_zyklen := 212
var ladung := 0.8
var akku_neu := false
var kb_fpc := "voll"          ## Tastatur-Flachband: "voll", "halb", "ab", "gerissen"
var zif_zu := true
var kb_neu := false
var ram_geprueft := false
var scharnier: Array = ["fest", "fest", "fest", "fest", "fest", "fest"]   ## "fest", "locker", "fehlt"
var scharnier_gesichert: Array = [false, false, false, false, false, false]
var lose_schraube_innen := false   ## herausgefallene Scharnierschraube liegt im Gehäuse
var schrauben_25 := 0         ## Scharnierschrauben M2,5 × 4 in der Hand (herausgedreht, gefunden, aus dem Set)
var blende := "dran"          ## "dran", "ab"
var panel_schr: Array = [true, true, true, true]
var panel_lage := "drin"      ## "drin", "gekippt" (liegt auf der Tastatur), "raus"
var panel_art := "ok"         ## "ok", "bruch", "neu30", "neu40"
var edp_steckt := true
var panel_gelesen := false
var uefi := false
var unter_strom_gearbeitet := false
var netzteil: Cable = null

# --- Knoten
var display: NotebookDisplay
var _deckel: Node3D
var _boden_knoten: Node3D
var _innen: Node3D
var _touchpad: MeshInstance3D
var _akku_mesh: Node3D
var _akku_stecker: MeshInstance3D
var _kb_band: Node3D
var _zif_hebel: MeshInstance3D
var _spalt: MeshInstance3D
var _blende_knoten: Node3D
var _panel_liegend: Node3D
var _panel_label: Label3D
var _edp_liegend: MeshInstance3D
var _deckel_rahmen: MeshInstance3D
var _lade_led: MeshInstance3D
var _boden_koepfe: Array = []
var _akku_koepfe: Array = []
var _scharnier_koepfe: Array = []
var _panel_koepfe: Array = []
var _lose_schraube: MeshInstance3D
var _teile_unten: Array = []    ## [Clickable, Bedingung (Callable -> bool)]
var _teile_display: Array = []
var _ebene := ""
var _tw: Tween
var _wackeln := 0.0


func _init() -> void:
	post_logo = "KRONWERK"
	for b in BODEN:
		boden_ist.append(b[2])
		boden_matte.append("")


func _ready() -> void:
	super()
	Game.monitors.append(display)


func _exit_tree() -> void:
	Game.monitors.erase(display)


func masse() -> Vector3:
	return Vector3(NB_W, NB_H + LID_T, NB_D)


# ---------------------------------------------------------------- Aufbau

func _build() -> void:
	var body := Clickable.new()
	body.display_name = "Notebook %s" % MODELL
	add_child(body)
	Build.collider(body, Vector3(NB_W, NB_H + LID_T, NB_D), Vector3(0, (NB_H + LID_T) / 2, 0))
	body.prompt_cb = func(p): return Game.fall.pc_prompt(p)
	body.on_interact = func(p): Game.fall.pc_interact(p)
	body.on_alt = func(p): Game.fall.pc_alt(p)
	body.inspect_cb = func(): return _ansicht()
	_gehaeuse(body)
	_oberseite()
	_unterseite()
	_innenleben()
	_deckel_bauen()
	_anschluesse()
	beeper = AudioStreamPlayer3D.new()
	beeper.position = Vector3(0, 0.01, 0)
	beeper.volume_db = -14
	add_child(beeper)
	# OfficePC erwartet einen Netzteilschalter: Notebooks haben keinen (unsichtbarer Platzhalter)
	psu_rocker = MeshInstance3D.new()
	add_child(psu_rocker)
	interior = _innen
	_zustand_zeigen()


func _gehaeuse(body: Node3D) -> void:
	var h := NB_H - 0.0024
	var y := 0.0012 + h / 2
	Build.box(body, Vector3(NB_W, h, 0.0015), Vector3(0, y, -NB_D / 2 + 0.00075), GRAU)
	Build.box(body, Vector3(NB_W, h, 0.0015), Vector3(0, y, NB_D / 2 - 0.00075), GRAU)
	Build.box(body, Vector3(0.0015, h, NB_D), Vector3(NB_W / 2 - 0.00075, y, 0), GRAU)
	Build.box(body, Vector3(0.0015, h, NB_D), Vector3(-NB_W / 2 + 0.00075, y, 0), GRAU)
	# Spalt am linken Scharnier (Gehäuse klafft auf, wenn die Schrauben locker sind)
	_spalt = Build.box(body, Vector3(0.05, 0.0012, 0.0022), Vector3(NB_W / 2 - 0.03, NB_H - 0.0008, NB_D / 2 - 0.0015), Color(0.01, 0.01, 0.01))


## Handballenauflage mit Tastatur, Touchpad, Power-Taste und Status-LEDs.
func _oberseite() -> void:
	Build.box(self, Vector3(NB_W, 0.0012, NB_D), Vector3(0, NB_H - 0.0006, 0), GRAU_HELL)
	Build.box(self, Vector3(0.292, 0.0004, 0.112), Vector3(0, NB_H + 0.0001, 0.024), Color(0.05, 0.05, 0.055))
	var keys := MeshInstance3D.new()
	keys.mesh = _tasten_mesh()
	keys.material_override = Build.mat(Color(0.09, 0.09, 0.1))
	add_child(keys)
	_touchpad = Build.box(self, Vector3(0.115, 0.0005, 0.07), Vector3(0, NB_H + 0.00025, -0.07), Color(0.31, 0.32, 0.34))
	var brand := Build.label(self, "KRONWERK", Vector3(-0.12, NB_H + 0.0002, -0.098), 22, Color(0.7, 0.72, 0.75), 0.0003)
	brand.rotation_degrees = Vector3(-90, 180, 0)
	# Tastaturfeld (Probe tippen, F2 im POST)
	var kb := Clickable.new()
	kb.display_name = "Tastatur (eingebaut)"
	kb.position = Vector3(0, NB_H + 0.002, 0.024)
	add_child(kb)
	Build.collider(kb, Vector3(0.29, 0.004, 0.11))
	kb.prompt_cb = func(_p): return _tastatur_prompt()
	kb.on_interact = func(_p): tastatur_benutzen(false)
	kb.on_alt = func(_p): tastatur_benutzen(true)
	kb.inspect_cb = func(): return _tastatur_ansicht()
	var tp := Clickable.new()
	tp.display_name = "Touchpad"
	tp.position = Vector3(0, NB_H + 0.002, -0.07)
	add_child(tp)
	Build.collider(tp, Vector3(0.115, 0.004, 0.07))
	tp.prompt_cb = func(_p): return "Touchpad – [F] genau ansehen"
	tp.inspect_cb = func(): return _touchpad_ansicht()
	# Power-Taste oben rechts (aus Sicht des Benutzers rechts = −X)
	var btn := Clickable.new()
	btn.display_name = "Power-Taste"
	btn.supports_hold = true
	btn.position = Vector3(-0.133, NB_H + 0.0004, 0.088)
	add_child(btn)
	_btn_mesh = Build.box(btn, Vector3(0.014, 0.0012, 0.009), Vector3.ZERO, Color(0.08, 0.08, 0.09))
	Build.collider(btn, Vector3(0.02, 0.008, 0.014))
	btn.prompt_cb = func(_p): return "Power-Taste – [E] drücken · [E] 4 s halten = hart ausschalten"
	btn.on_interact = func(_p): press_power()
	btn.on_hold = func(_p): force_off()
	btn.inspect_text = "Power-Taste mit Betriebs-LED. Kurz drücken: einschalten bzw. herunterfahren. 4 s halten: hart aus."
	led_mat = StandardMaterial3D.new()
	led_mat.albedo_color = Color(0.1, 0.14, 0.1)
	var led := MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(0.002, 0.0004, 0.002)
	led.mesh = lm
	led.material_override = led_mat
	led.position = Vector3(0, 0.0007, 0)
	btn.add_child(led)
	# Lade-LED vorn links an der Kante
	_lade_led = Build.led(self, Vector3(0.12, NB_H * 0.5, -NB_D / 2 - 0.0002), 0.0025)
	_lade_led.rotation_degrees.y = 180


## Tastenfeld als ein Mesh: F-Reihe und fünf Reihen im deutschen ISO-Layout (Breiten in Tasteneinheiten u).
func _tasten_mesh() -> ArrayMesh:
	var u := 0.0189
	var reihen := [
		[0.018, 0.0085, [0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94, 0.94]],
		[0.0, 0.0155, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2]],
		[0.0, 0.0155, [1.5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.5]],
		[0.0, 0.0155, [1.75, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.25]],
		[0.0, 0.0155, [1.25, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2.75]],
		[0.0, 0.0155, [1, 1, 1, 1, 5.5, 1, 1, 1, 1, 1]],
	]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z := 0.024 + 0.05
	for r in reihen.size():
		var tiefe: float = reihen[r][1]
		var x := 7.5 * u   # aus Sicht des Benutzers links beginnen (+X)
		for b in reihen[r][2]:
			var breite: float = b * u
			_quader(st, Vector3(x - breite / 2, NB_H + 0.0009, z - tiefe / 2), Vector3(breite - 0.0024, 0.0012, tiefe - 0.0024))
			x -= breite
		z -= tiefe + (0.003 if r == 0 else 0.0034)
	st.generate_normals()
	return st.commit()


static func _quader(st: SurfaceTool, m: Vector3, g: Vector3) -> void:
	var h := g / 2
	var e := [m + Vector3(-h.x, -h.y, -h.z), m + Vector3(h.x, -h.y, -h.z), m + Vector3(h.x, h.y, -h.z), m + Vector3(-h.x, h.y, -h.z),
		m + Vector3(-h.x, -h.y, h.z), m + Vector3(h.x, -h.y, h.z), m + Vector3(h.x, h.y, h.z), m + Vector3(-h.x, h.y, h.z)]
	for f in [[0, 3, 2, 1], [4, 5, 6, 7], [0, 4, 7, 3], [1, 2, 6, 5], [3, 7, 6, 2], [0, 1, 5, 4]]:
		st.add_vertex(e[f[0]])
		st.add_vertex(e[f[1]])
		st.add_vertex(e[f[2]])
		st.add_vertex(e[f[0]])
		st.add_vertex(e[f[2]])
		st.add_vertex(e[f[3]])


## Bodenabdeckung mit Gummifüßen, Lüftungsschlitzen, Typenschild und Schraubenlöchern.
func _unterseite() -> void:
	_boden_knoten = Node3D.new()
	add_child(_boden_knoten)
	Build.box(_boden_knoten, Vector3(NB_W - 0.001, 0.0012, NB_D - 0.001), Vector3(0, 0.0006, 0), GRAU)
	for z in [-0.088, 0.09]:
		Build.box(_boden_knoten, Vector3(0.24, 0.0018, 0.007), Vector3(0, -0.0004, z), Color(0.05, 0.05, 0.05))
	for i in 14:
		Build.box(_boden_knoten, Vector3(0.0025, 0.0004, 0.03), Vector3(-0.06 - i * 0.0055, -0.0001, 0.055), Color(0.03, 0.03, 0.035))
	var schild := Build.box(_boden_knoten, Vector3(0.07, 0.0002, 0.03), Vector3(0.06, -0.0002, -0.035), Color(0.82, 0.82, 0.8))
	schild.name = "Typenschild"
	var t := Build.label(_boden_knoten, "%s\nModell PN14-G3 · 19–20 V ⎓ 3,25 A\nS/N KW4K7Q2 · CE" % MODELL, Vector3(0.06, -0.0004, -0.035), 14, Color(0.1, 0.1, 0.1), 0.00012)
	t.text = t.text.replace("⎓", "=")
	t.rotation_degrees = Vector3(90, 0, 0)
	for i in BODEN.size():
		var b: Array = BODEN[i]
		Build.cylinder(_boden_knoten, 0.0026, 0.0003, Vector3(b[0], -0.00005, b[1]), Color(0.06, 0.06, 0.06))
		var k := _schraubenkopf(_boden_knoten, Vector3(b[0], -0.0003, b[1]), 0.0021, true)
		_boden_koepfe.append(k)
		var idx := i
		var c := _teil(_boden_knoten, Vector3(0.007, 0.004, 0.007), Vector3(b[0], -0.0005, b[1]), "Bodenschraube")
		c.prompt_cb = func(_p): return _boden_prompt(idx)
		c.on_interact = func(_p): boden_schraube(idx, _wz())
		c.on_alt = func(_p): boden_schraube(idx, _wz(), true)
		_teile_unten.append([c, func(): return boden != "ab"])
	var spalt := _teil(self, Vector3(0.22, 0.004, 0.005), Vector3(0, 0.0008, NB_D / 2 - 0.0025), "Spalt an der Scharnierseite")
	spalt.prompt_cb = func(_p): return _spalt_prompt()
	spalt.on_interact = func(_p): boden_hebeln(_wz())
	_teile_unten.append([spalt, func(): return boden != "ab"])
	var rand := _teil(self, Vector3(NB_W, 0.003, 0.008), Vector3(0, 0.0008, -NB_D / 2 + 0.004), "Gehäuserand")
	for s in [[Vector3(NB_W, 0.003, 0.008), Vector3(0, 0, NB_D - 0.008)], [Vector3(0.008, 0.003, NB_D), Vector3(NB_W / 2 - 0.004, 0, NB_D / 2 - 0.004)],
			[Vector3(0.008, 0.003, NB_D), Vector3(-NB_W / 2 + 0.004, 0, NB_D / 2 - 0.004)]]:
		Build.collider(rand, s[0], s[1])
	rand.prompt_cb = func(_p): return "Gehäuserand – [Linksklick] Bodenabdeckung aufsetzen und rundum einrasten"
	rand.on_interact = func(_p): boden_aufsetzen()
	_teile_unten.append([rand, func(): return boden == "ab"])


func _schraubenkopf(parent: Node3D, pos: Vector3, r: float, nach_unten: bool) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	Build.cylinder(n, r, 0.0007, Vector3.ZERO, STAHL.darkened(0.25))
	var s := -0.00036 if nach_unten else 0.00036
	Build.box(n, Vector3(r * 1.3, 0.0002, r * 0.28), Vector3(0, s, 0), Color(0.08, 0.08, 0.09))
	Build.box(n, Vector3(r * 0.28, 0.0002, r * 1.3), Vector3(0, s, 0), Color(0.08, 0.08, 0.09))
	return n


## Innenleben (sichtbar bei abgenommener Bodenabdeckung, von unten gesehen).
func _innenleben() -> void:
	_innen = Node3D.new()
	add_child(_innen)
	# Mainboard hinten, Bauteile hängen nach unten (zur Bodenabdeckung)
	Build.box(_innen, Vector3(0.27, 0.0012, 0.108), Vector3(0, 0.0125, 0.045), PLATINE)
	# Lüfter mit Heatpipe und Kühlrippen am Auslass (aus Sicht des Benutzers rechts hinten)
	Build.cylinder(_innen, 0.029, 0.0065, Vector3(-0.098, 0.0075, 0.058), Color(0.1, 0.1, 0.11))
	var hub := Node3D.new()
	hub.position = Vector3(-0.098, 0.0042, 0.058)
	hub.rotation_degrees.x = 90
	_innen.add_child(hub)
	PcOptik.rotor(hub, Vector3.ZERO, Basis.IDENTITY, 0.026, 21, Color(0.15, 0.15, 0.16), 0.15)
	fans.append(hub)
	PcOptik.lamellen(_innen, Vector3(-0.098, 0.0075, 0.098), Vector3(0.06, 0.0065, 0.01), 0, 24, Color(0.72, 0.5, 0.35))
	Build.box(_innen, Vector3(0.085, 0.0018, 0.008), Vector3(-0.05, 0.0098, 0.06), Color(0.72, 0.45, 0.3))
	Build.box(_innen, Vector3(0.03, 0.0016, 0.03), Vector3(-0.012, 0.0102, 0.06), Color(0.55, 0.56, 0.58))
	# SO-DIMM (69,6 × 30 mm) mit Chips und Halteklammern
	Build.box(_innen, Vector3(0.0696, 0.0012, 0.03), Vector3(0.06, 0.0092, 0.05), Color(0.06, 0.3, 0.14))
	for i in 4:
		Build.box(_innen, Vector3(0.011, 0.0008, 0.011), Vector3(0.036 + i * 0.016, 0.0082, 0.05), Color(0.08, 0.08, 0.09))
	for sx in [0.0235, 0.0965]:
		Build.box(_innen, Vector3(0.003, 0.0035, 0.01), Vector3(sx, 0.0095, 0.05), STAHL)
	var ram := _teil(_innen, Vector3(0.07, 0.004, 0.03), Vector3(0.06, 0.0085, 0.05), "SO-DIMM")
	ram.prompt_cb = func(_p): return "Arbeitsspeicher SO-DIMM DDR5 16 GB – [Linksklick] mit der Lupe Sitz prüfen"
	ram.on_interact = func(_p): ram_pruefen(_wz())
	_teile_unten.append([ram, func(): return boden == "ab"])
	# M.2-SSD 2280
	Build.box(_innen, Vector3(0.08, 0.0012, 0.022), Vector3(-0.025, 0.0095, 0.025), Color(0.08, 0.08, 0.1))
	var ssd_l := Build.label(_innen, "Kronwerk NV2 512 GB · NVMe", Vector3(-0.025, 0.0088, 0.025), 14, Color(0.85, 0.85, 0.85), 0.00012)
	ssd_l.rotation_degrees = Vector3(90, 0, 0)
	# WLAN-Karte M.2 2230 mit Antennenkabeln zum Scharnier
	Build.box(_innen, Vector3(0.022, 0.0012, 0.03), Vector3(0.012, 0.0098, 0.088), Color(0.06, 0.25, 0.15))
	Build.box(_innen, Vector3(0.12, 0.0012, 0.0012), Vector3(0.075, 0.009, 0.098), Color(0.05, 0.05, 0.05))
	Build.box(_innen, Vector3(0.12, 0.0012, 0.0012), Vector3(0.075, 0.009, 0.101), Color(0.85, 0.85, 0.85))
	# eDP-Kabel vom Mainboard zum linken Scharnier
	Build.box(_innen, Vector3(0.15, 0.0006, 0.004), Vector3(0.04, 0.0095, 0.083), Color(0.03, 0.03, 0.03))
	# Lautsprecher vorn links und rechts
	for sx in [0.135, -0.135]:
		Build.box(_innen, Vector3(0.028, 0.006, 0.016), Vector3(sx, 0.006, -0.082), Color(0.12, 0.12, 0.13))
	# Akku vorn unter der Handballenauflage, mit Laschen und Schrauben
	_akku_mesh = Node3D.new()
	_innen.add_child(_akku_mesh)
	for s in AKKU_SCHR:
		Build.box(_akku_mesh, Vector3(0.012, 0.0006, 0.01), Vector3(s[0], 0.0024, s[1]), Color(0.2, 0.2, 0.22))
	var akku := Build.box(_akku_mesh, Vector3(0.21, 0.006, 0.07), Vector3(0, 0.0055, -0.068), Color(0.1, 0.1, 0.11))
	akku.name = "Zellen"
	# Aufgeblähte Zellen: flaches Kissen auf der Akkuseite zum Betrachter (Folie glänzt gespannt)
	var wulst := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sm.radial_segments = 24
	sm.rings = 12
	wulst.mesh = sm
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.13, 0.13, 0.15)
	wm.roughness = 0.6
	wm.metallic_specular = 0.3
	wulst.material_override = wm
	wulst.scale = Vector3(0.19, 0.007, 0.06)
	wulst.position = Vector3(0, 0.0012, -0.068)
	wulst.name = "Wulst"
	_akku_mesh.add_child(wulst)
	var al := Build.label(_akku_mesh, "Kronwerk Akku PN54 · Li-Ion · 11,4 V · 4740 mAh · 54 Wh\nNicht öffnen, nicht durchstechen, nicht über 60 °C erhitzen", Vector3(0, 0.0024, -0.068), 16, Color(0.9, 0.9, 0.9), 0.00014)
	al.rotation_degrees = Vector3(90, 0, 0)
	al.name = "Aufdruck"
	Build.box(_akku_mesh, Vector3(0.006, 0.0012, 0.022), Vector3(-0.06, 0.0045, -0.023), Color(0.6, 0.1, 0.1))
	for i in AKKU_SCHR.size():
		var s: Array = AKKU_SCHR[i]
		_akku_koepfe.append(_schraubenkopf(_innen, Vector3(s[0], 0.0019, s[1]), 0.0019, true))
		var idx := i
		var c := _teil(_innen, Vector3(0.007, 0.004, 0.007), Vector3(s[0], 0.0018, s[1]), "Akkuschraube")
		c.prompt_cb = func(_p): return _akku_schraube_prompt(idx)
		c.on_interact = func(_p): akku_schraube(idx, _wz())
		_teile_unten.append([c, func(): return boden == "ab" and akku_ort == "drin"])
	var ak := _teil(_innen, Vector3(0.18, 0.008, 0.06), Vector3(0, 0.005, -0.068), "Akku")
	ak.prompt_cb = func(_p): return _akku_prompt()
	ak.on_interact = func(_p): akku_benutzen(_wz())
	ak.inspect_cb = func(): return _akku_ansicht()
	_teile_unten.append([ak, func(): return boden == "ab"])
	# Akkustecker am Mainboard
	_akku_stecker = Build.box(_innen, Vector3(0.016, 0.004, 0.006), Vector3(-0.06, 0.0095, -0.007), Color(0.9, 0.9, 0.88))
	Build.box(_innen, Vector3(0.02, 0.0045, 0.007), Vector3(-0.06, 0.0105, -0.007), Color(0.15, 0.15, 0.15))
	var st := _teil(_innen, Vector3(0.022, 0.006, 0.01), Vector3(-0.06, 0.009, -0.007), "Akkustecker")
	st.prompt_cb = func(_p): return _akkustecker_prompt()
	st.on_interact = func(_p): akkustecker(_wz())
	_teile_unten.append([st, func(): return boden == "ab"])
	# Tastatur-Flachband durch den Schlitz in der Handballenauflage zur ZIF-Buchse
	Build.box(_innen, Vector3(0.03, 0.0015, 0.0055), Vector3(0.1, 0.0115, 0.002), Color(0.88, 0.85, 0.75))
	_zif_hebel = Build.box(_innen, Vector3(0.03, 0.0008, 0.0025), Vector3(0.1, 0.0104, -0.0005), Color(0.12, 0.12, 0.12))
	Build.box(_innen, Vector3(0.034, 0.0006, 0.004), Vector3(0.1, 0.0168, -0.028), Color(0.02, 0.02, 0.02))
	_kb_band = Node3D.new()
	_innen.add_child(_kb_band)
	Build.box(_kb_band, Vector3(0.024, 0.0003, 0.028), Vector3(0, 0, -0.014), Color(0.85, 0.55, 0.15))
	Build.box(_kb_band, Vector3(0.024, 0.0004, 0.005), Vector3(0, -0.0003, -0.0025), Color(0.15, 0.35, 0.85))
	var zif := _teil(_innen, Vector3(0.032, 0.005, 0.008), Vector3(0.1, 0.011, 0.001), "ZIF-Buchse")
	zif.prompt_cb = func(_p): return _zif_prompt()
	zif.on_interact = func(_p): zif_benutzen(_wz())
	zif.inspect_cb = func(): return _zif_ansicht()
	_teile_unten.append([zif, func(): return boden == "ab"])
	var band := _teil(_innen, Vector3(0.026, 0.004, 0.02), Vector3(0.1, 0.012, -0.016), "Tastatur-Flachbandkabel")
	band.prompt_cb = func(_p): return _band_prompt()
	band.on_interact = func(_p): band_benutzen(_wz())
	band.inspect_cb = func(): return _zif_ansicht()
	_teile_unten.append([band, func(): return boden == "ab"])
	# Scharniere mit je drei Schrauben
	for sx in [0.138, -0.138]:
		Build.box(_innen, Vector3(0.034, 0.0015, 0.034), Vector3(sx, 0.0158, 0.09), STAHL.darkened(0.15))
		Build.cylinder(_innen, 0.0035, 0.03, Vector3(sx, 0.0145, 0.104), STAHL.darkened(0.3)).rotation_degrees.z = 90
	for i in SCHARNIER.size():
		var s: Array = SCHARNIER[i]
		_scharnier_koepfe.append(_schraubenkopf(_innen, Vector3(s[0], 0.0146, s[1]), 0.0024, true))
		var idx := i
		var c := _teil(_innen, Vector3(0.008, 0.005, 0.008), Vector3(s[0], 0.0145, s[1]), "Scharnierschraube")
		c.prompt_cb = func(_p): return _scharnier_prompt(idx)
		c.on_interact = func(_p): scharnier_schraube(idx, _wz())
		c.on_alt = func(_p): scharnier_schraube(idx, _wz(), true)
		_teile_unten.append([c, func(): return boden == "ab"])
	_lose_schraube = Build.cylinder(_innen, 0.0024, 0.004, Vector3(0.105, 0.0158, 0.055), STAHL)
	_lose_schraube.rotation_degrees.z = 80
	var ls := _teil(_innen, Vector3(0.01, 0.006, 0.01), Vector3(0.105, 0.0158, 0.055), "lose Schraube")
	ls.prompt_cb = func(_p): return "Lose Schraube M2,5 × 4 im Gehäuse – [Linksklick] mit Pinzette oder Hand aufnehmen"
	ls.on_interact = func(_p): lose_schraube_aufnehmen()
	_teile_unten.append([ls, func(): return boden == "ab" and lose_schraube_innen])


## Deckel mit Außenschale, Blende, Panel (NotebookDisplay) und Teilen der Ebene „display“.
func _deckel_bauen() -> void:
	_deckel = Node3D.new()
	_deckel.position = Vector3(0, NB_H, SCHARNIER_Z)
	add_child(_deckel)
	var mz := -NB_D / 2 + 0.008
	Build.box(_deckel, Vector3(NB_W, LID_T - 0.0012, NB_D), Vector3(0, LID_T / 2 + 0.0006, mz), GRAU)
	var logo := Build.label(_deckel, "KRONWERK", Vector3(0, LID_T + 0.0001, mz + 0.02), 40, Color(0.75, 0.77, 0.8), 0.0006)
	logo.rotation_degrees = Vector3(-90, 180, 0)
	# Rückseite der Panelmulde (sichtbar, wenn das Panel heraus ist)
	_deckel_rahmen = Build.box(_deckel, Vector3(BILD.x + 0.004, 0.0004, BILD.y + 0.004), Vector3(0, 0.0004, BILD_Z), Color(0.35, 0.36, 0.38))
	# Panel als Bildschirm
	display = NotebookDisplay.new().setup("Notebook-Display 14\" FHD", BILD, [], "eingebautes Panel") as NotebookDisplay
	display.notebook = self
	display.transform = Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)), Vector3(0, NotebookDisplay.VERSATZ - 0.0012, BILD_Z))
	_deckel.add_child(display)
	Build.box(_deckel, Vector3(BILD.x + 0.002, 0.0028, BILD.y + 0.002), Vector3(0, -0.0001 + 0.0014, BILD_Z), Color(0.05, 0.05, 0.06)).name = "Panelkörper"
	# Blende (Rahmen um das Bild, geclipst) mit Webcam
	_blende_knoten = Node3D.new()
	_deckel.add_child(_blende_knoten)
	var oben := (NB_D - BILD.y) - 0.036
	var bz_rand := BILD_Z - BILD.y / 2 - oben / 2
	var unten_z := BILD_Z + BILD.y / 2 + 0.018
	for s in [[Vector3(NB_W - 0.002, 0.0009, oben), Vector3(0, -0.0004, bz_rand)],
			[Vector3(NB_W - 0.002, 0.0009, 0.036 - 0.008), Vector3(0, -0.0004, unten_z - 0.004)],
			[Vector3((NB_W - BILD.x) / 2, 0.0009, BILD.y), Vector3(NB_W / 2 - (NB_W - BILD.x) / 4, -0.0004, BILD_Z)],
			[Vector3((NB_W - BILD.x) / 2, 0.0009, BILD.y), Vector3(-NB_W / 2 + (NB_W - BILD.x) / 4, -0.0004, BILD_Z)]]:
		Build.box(_blende_knoten, s[0], s[1], Color(0.06, 0.06, 0.065))
	Build.cylinder(_blende_knoten, 0.0012, 0.0003, Vector3(0, -0.0009, bz_rand), Color(0.02, 0.02, 0.04))
	var bl := Build.label(_blende_knoten, "KRONWERK", Vector3(0, -0.0009, unten_z - 0.002), 22, Color(0.6, 0.62, 0.65), 0.0003)
	bl.rotation_degrees = Vector3(90, 180, 0)
	var bt := _teil(_deckel, Vector3(NB_W, 0.003, 0.02), Vector3(0, -0.0008, unten_z - 0.004), "Displayblende")
	for s in [[Vector3(NB_W, 0.003, 0.008), Vector3(0, 0, bz_rand - unten_z + 0.004)], [Vector3(0.008, 0.003, BILD.y), Vector3(NB_W / 2 - 0.004, 0, BILD_Z - unten_z + 0.004)],
			[Vector3(0.008, 0.003, BILD.y), Vector3(-NB_W / 2 + 0.004, 0, BILD_Z - unten_z + 0.004)]]:
		Build.collider(bt, s[0], s[1])
	bt.prompt_cb = func(_p): return _blende_prompt()
	bt.on_interact = func(_p): blende_benutzen(_wz())
	_teile_display.append([bt, func(): return blende == "dran"])
	for i in PANEL_SCHR.size():
		var s: Array = PANEL_SCHR[i]
		_panel_koepfe.append(_schraubenkopf(_deckel, Vector3(s[0], -0.0005, s[1]), 0.0018, true))
		var idx := i
		var c := _teil(_deckel, Vector3(0.006, 0.004, 0.006), Vector3(s[0], -0.0008, s[1]), "Panelschraube")
		c.prompt_cb = func(_p): return _panel_schraube_prompt(idx)
		c.on_interact = func(_p): panel_schraube(idx, _wz())
		_teile_display.append([c, func(): return blende == "ab" and panel_lage == "drin"])
	var pf := _teil(_deckel, Vector3(BILD.x, 0.004, BILD.y), Vector3(0, -0.0012, BILD_Z), "Panel")
	pf.prompt_cb = func(_p): return _panel_prompt()
	pf.on_interact = func(_p): panel_benutzen(_wz())
	pf.inspect_cb = func(): return display._inspect()
	_teile_display.append([pf, func(): return panel_lage != "gekippt"])
	# Abgekipptes Panel liegt mit der Rückseite nach oben auf der Tastatur (Basis-lokal)
	_panel_liegend = Node3D.new()
	_panel_liegend.position = Vector3(0, NB_H + 0.0035, 0.005)
	add_child(_panel_liegend)
	Build.box(_panel_liegend, Vector3(BILD.x + 0.004, 0.0028, BILD.y + 0.006), Vector3.ZERO, Color(0.62, 0.63, 0.66))
	Build.box(_panel_liegend, Vector3(0.12, 0.0004, 0.05), Vector3(0.06, 0.0016, -0.02), Color(0.9, 0.88, 0.8))
	_panel_label = Build.label(_panel_liegend, "", Vector3(0.06, 0.0019, -0.02), 18, Color(0.1, 0.1, 0.1), 0.00016)
	_panel_label.rotation_degrees = Vector3(-90, 180, 0)
	_edp_liegend = Build.box(_panel_liegend, Vector3(0.022, 0.0018, 0.008), Vector3(0, 0.0022, BILD.y / 2 - 0.008), Color(0.08, 0.08, 0.09))
	Build.box(_panel_liegend, Vector3(0.012, 0.0006, 0.05), Vector3(0, 0.0018, BILD.y / 2 + 0.02), Color(0.03, 0.03, 0.03))
	var pl := _teil(_panel_liegend, Vector3(BILD.x, 0.004, BILD.y - 0.03), Vector3(0, 0.001, -0.015), "Panel (abgekippt)")
	pl.prompt_cb = func(_p): return _panel_prompt()
	pl.on_interact = func(_p): panel_benutzen(_wz())
	pl.inspect_cb = func(): return _panel_aufkleber()
	_teile_display.append([pl, func(): return panel_lage == "gekippt"])
	var edp := _teil(_panel_liegend, Vector3(0.026, 0.005, 0.014), Vector3(0, 0.002, BILD.y / 2 - 0.008), "eDP-Stecker")
	edp.prompt_cb = func(_p): return _edp_prompt()
	edp.on_interact = func(_p): edp_benutzen(_wz())
	_teile_display.append([edp, func(): return panel_lage == "gekippt"])


func _anschluesse() -> void:
	var y := NB_H * 0.52
	var l := NB_W / 2 + 0.0001
	c14 = _nb_port("usbc", "usbc", "USB-C 40 Gbit/s mit Power Delivery (Laden, DisplayPort)", Vector3(l, y, 0.07), 90, Vector2(0.009, 0.0035), true,
		"USB-C (Thunderbolt-kompatibel, fiktiv: „Blitzport“): lädt mit bis zu 100 W, liefert Bild per DisplayPort-Alt-Mode.\nHier steckt das 65-W-USB-C-Netzteil.")
	_nb_port("hdmi", "hdmi", "HDMI 2.0", Vector3(l, y, 0.045), 90, Vector2(0.015, 0.0055), true, "HDMI 2.0 für einen externen Monitor (Gegenprobe der Grafik).")
	_nb_port("usb3_1", "usb_a", "USB-A 3.2 Gen 1 (links)", Vector3(l, y, 0.018), 90, Vector2(0.012, 0.0045), false, "USB-A, 5 Gbit/s. Für eine externe Tastatur oder Maus.")
	_nb_port("usb3_2", "usb_a", "USB-A 3.2 Gen 1 (rechts)", Vector3(-l, y, 0.06), -90, Vector2(0.012, 0.0045), false, "USB-A, 5 Gbit/s.")
	_nb_port("rj45", "rj45", "Ethernet RJ45 (1 GbE)", Vector3(-l, NB_H * 0.48, 0.025), -90, Vector2(0.016, 0.012), false, "Netzwerk 1 Gbit/s mit klappbarer Unterlippe.")
	_nb_port("klinke", "klinke", "Kombi-Audio 3,5 mm", Vector3(-l, y, -0.02), -90, Vector2(0.006, 0.006), false, "Headset-Kombibuchse (CTIA).")


func _nb_port(id: String, type: String, lbl: String, pos: Vector3, rot: float, size: Vector2, video: bool, info: String) -> Port:
	var p := Port.new()
	p.port_type = type
	p.label_text = lbl
	p.display_name = lbl
	p.device = self
	p.video = video
	p.info = info
	p.position = pos
	p.rotation_degrees.y = rot
	add_child(p)
	p.build_face(size, BLACK, type == "klinke")
	ports[id] = p
	return p


## Kleines Teil für die Feinarbeit (Ebene FEIN_LAYER) mit Hervorhebung "hl"; aktiv nur in seiner Ebene.
func _teil(parent: Node3D, groesse: Vector3, pos: Vector3, name_: String) -> Clickable:
	var c := Clickable.new()
	c.display_name = name_
	c.collision_layer = 0
	c.collision_mask = 0
	c.position = pos
	parent.add_child(c)
	Build.collider(c, groesse)
	var hl := Build.box(c, groesse * 1.06, Vector3.ZERO, Color(0.25, 0.65, 1.0))
	hl.material_override = Build.glow(Color(0.25, 0.65, 1.0, 0.3), false)
	hl.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hl.visible = false
	hl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.set_meta("hl", hl)
	return c


## Netzteil des Kunden: USB-C-Kabel mit Steckernetzteil 65 W (Schuko-Gehäuse). Rest = Ablage des Netzsteckers.
func netzteil_bauen(parent: Node, rest: Transform3D) -> Cable:
	netzteil = Cable.new().setup("power", Color(0.06, 0.06, 0.06), 1.8, 0.0022)
	parent.add_child(netzteil)
	var c := netzteil.add_plug("usbc", "USB-C-Stecker (Notebook-Netzteil 65 W)", Color(0.1, 0.1, 0.1), rest * Transform3D(Basis.IDENTITY, Vector3(0.12, 0, -0.05)))
	var s := netzteil.add_plug("schuko", "Steckernetzteil 65 W USB-C (Kundenteil)", Color(0.92, 0.92, 0.9), rest)
	Build.box(s, Vector3(0.05, 0.03, 0.05), Vector3(0, 0, 0.055), Color(0.92, 0.92, 0.9))
	var l := Build.label(s, "65 W · USB PD 20 V ⎓ 3,25 A".replace("⎓", "="), Vector3(0, 0.0152, 0.055), 18, Color(0.2, 0.2, 0.2), 0.0003)
	l.rotation_degrees.x = -90
	netzteil.set_meta("aufdruck", "Steckernetzteil 65 W, USB Power Delivery (5/9/15/20 V), fest angeschlossenes USB-C-Kabel")
	c.set_meta("netzteil", true)
	return netzteil


# ---------------------------------------------------------------- Strom

## Netzteil steckt fest und hängt an einer eingeschalteten Steckdose.
func adapter_strom() -> bool:
	var p = c14.plug
	if p == null or not p.seated or p.cable != netzteil:
		return false
	var o = p.cable.other(p)
	if o == null or o.state != "plugged" or not o.seated:
		return false
	var src = o.port.device
	return src != null and src.has_method("is_on") and src.is_on()


func akku_liefert() -> bool:
	return akku_ort == "drin" and akku_steckt and not akku_service and akku_zustand != "beschaedigt" and ladung > 0.01


func has_power() -> bool:
	return adapter_strom() or akku_liefert()


## Liegt irgendwo im Gerät Spannung an? (vor Arbeiten am Mainboard: alles stromlos)
func unter_strom() -> bool:
	return state != S.OFF or adapter_strom() or (akku_ort == "drin" and akku_steckt and not akku_service)


func panel_signal() -> bool:
	return panel_lage != "raus" and edp_steckt and panel_art != "neu40"


func tastatur_intern() -> bool:
	return kb_fpc == "voll" and zif_zu


func has_keyboard() -> bool:
	return tastatur_intern() or _usb_geraet("tastatur")


func has_mouse() -> bool:
	return true


func screen_state() -> String:
	if uefi and state == S.POST:
		return "bios"
	return super()


func _process(real_delta: float) -> void:
	if uefi and state == S.POST:
		t = minf(t, 2.0)
	if akku_service and adapter_strom():
		akku_service = false
		Game.msg("Netzteil angeschlossen – der Akku ist wieder zugeschaltet (Servicemodus beendet).")
	super(real_delta)
	if state == S.OFF:
		uefi = false
	var d := real_delta * Game.speed
	if adapter_strom() and akku_ort == "drin" and akku_steckt and akku_zustand in ["gut", "gealtert"]:
		ladung = minf(1.0, ladung + d / 5400.0)
	elif state != S.OFF and not adapter_strom() and akku_liefert():
		ladung = maxf(0.0, ladung - d / (8.0 * 3600.0 * akku_wh / NENN_WH))
	_led_setzen()
	if _wackeln > 0.0 and _deckel:
		_wackeln -= real_delta
		_deckel.rotation.z = sin(_wackeln * 40.0) * 0.012 * _wackeln


func _led_setzen() -> void:
	if _lade_led == null:
		return
	var defekt := akku_zustand in ["geblaeht", "beschaedigt"] and akku_ort == "drin" and akku_steckt
	if adapter_strom() and defekt:
		Build.set_led(_lade_led, fmod(Time.get_ticks_msec() / 1000.0, 1.0) < 0.5, Color(1.0, 0.55, 0.1))
	elif adapter_strom() and akku_ort == "drin" and akku_steckt:
		Build.set_led(_lade_led, true, Color(0.95, 0.95, 1.0))
	else:
		Build.set_led(_lade_led, false)


# ---------------------------------------------------------------- Lage: Deckel, umdrehen

func deckel(auf: bool) -> void:
	if liegt or rotating or carried:
		return
	if not auf and panel_lage == "gekippt":
		Game.msg("Das Panel liegt noch auf der Tastatur – erst aufstellen oder herausnehmen.")
		return
	deckel_offen = auf
	Game.add_time(2)
	var ziel := (OFFEN_LOSE if scharnier_lose() else OFFEN) if auf else 0.0
	if _tw:
		_tw.kill()
	_tw = create_tween()
	_tw.tween_method(_deckel_setzen, deckel_winkel, ziel, 0.45)
	if auf and scharnier_lose():
		_wackeln = 1.0
		Game.msg("Der Deckel wackelt seitlich und kippt nach hinten weg, links knackt es am Scharnier.")
		if Game.fall:
			Game.fall.log_event("Deckel geöffnet: wackelt, kippt nach hinten (Scharnier links)")
	elif auf and Game.fall and Game.fall.has_method("deckel_geoeffnet"):
		Game.fall.deckel_geoeffnet()


func _deckel_setzen(w: float) -> void:
	deckel_winkel = w
	_deckel.rotation.x = deg_to_rad(w)
	_deckel.rotation.z = 0.0


## Sofort, ohne Animation (Fall-Vorbereitung, Tests).
func deckel_sofort(auf: bool) -> void:
	deckel_offen = auf
	_deckel_setzen((OFFEN_LOSE if scharnier_lose() else OFFEN) if auf else 0.0)


## [L]: umdrehen (Unterseite nach oben) bzw. zurück. Nur mit geschlossenem Deckel.
func hinlegen() -> void:
	if rotating or carried:
		return
	if deckel_offen or deckel_winkel > 1.0:
		Game.msg("Erst den Deckel zuklappen [R], dann umdrehen.")
		return
	if not liegt and state != S.OFF:
		Game.msg("Das Notebook läuft noch. Erst herunterfahren, dann umdrehen.")
		return
	super()


func _lage_xform(gier: float, k: float) -> Transform3D:
	var hh := masse().y / 2
	var b := Basis(Vector3.UP, gier) * Basis(Vector3.BACK, PI * k)
	var mitte := _auflage + Vector3.UP * hh
	return Transform3D(b, mitte - b * Vector3(0, hh, 0))


func scharnier_lose() -> bool:
	for i in 3:
		if scharnier[i] != "fest":
			return true
	return false


# ---------------------------------------------------------------- Werkzeug und Feinarbeit

func _wz() -> String:
	var f := Feinarbeit.aktiv()
	return f.werkzeug if f else "hand"


func _hat(name_: String) -> bool:
	return Game.fall != null and Game.fall.werkzeug.has(name_)


func fein_werkzeuge() -> Array:
	var w: Array = [{"id": "hand", "name": "Hand"}]
	if _hat("Schraubendreher"):
		w.append({"id": "ph0", "name": "PH0/PH1"})
	if _hat("Kunststoff-Hebelwerkzeug (Spudger)"):
		w.append({"id": "spudger", "name": "Spudger"})
	if _hat("Pinzette"):
		w.append({"id": "pinzette", "name": "Pinzette"})
	if _hat("Lupe"):
		w.append({"id": "lupe", "name": "Lupe"})
	if lose["3"] > 0:
		w.append({"id": "s3", "name": "M2×3 (%d)" % lose["3"]})
	if lose["5"] > 0:
		w.append({"id": "s5", "name": "M2×5 (%d)" % lose["5"]})
	if schrauben_25 > 0:
		w.append({"id": "s25", "name": "M2,5×4 (%d)" % schrauben_25})
	for t in [["Ersatzakku 54 Wh", "akku_neu", "Ersatzakku"], ["Panel KW140FHD-30", "panel30", "Panel 30-pol."],
			["Panel KW140FHD-40H", "panel40", "Panel 40-pol."], ["Ersatztastatur Pendel 14 (DE)", "kb_neu", "Ersatztastatur"],
			["Schraube M2,5 × 8", "s25_8", "M2,5×8"], ["Schraubensicherung mittelfest", "sicherung", "Schr.-sicherung"]]:
		if _hat(t[0]):
			w.append({"id": t[1], "name": t[2]})
	return w


func fein_ebene() -> String:
	if liegt:
		return "unten"
	if deckel_offen:
		return "display"
	return ""


## Feinarbeit öffnen (Ebene nach Lage). Liefert die Ansicht oder null.
func feinarbeit() -> Feinarbeit:
	_ebene = fein_ebene()
	if _ebene == "":
		Game.msg("Zum Arbeiten das Notebook umdrehen [L] (Unterseite) oder den Deckel öffnen [R] (Display).")
		return null
	_teile_aktualisieren()
	Game.add_time(5, "sicht")
	return Feinarbeit.oeffnen(self)


func fein_fov() -> float:
	return 55.0 if _ebene == "unten" else 50.0


func fein_pose() -> Array:
	var zum_spieler: Vector3 = (global_basis * Vector3(0, 0, -1)).normalized()
	if _ebene == "unten":
		var oben: Vector3 = to_global(Vector3(0, 0, 0))
		return [oben + Vector3.UP * 0.3 + zum_spieler * 0.13, oben + zum_spieler * 0.012]
	var ziel: Vector3 = to_global(Vector3(0, NB_H + 0.05, 0.02))
	return [ziel + zum_spieler * 0.36 + Vector3.UP * 0.16, ziel]


func fein_titel() -> String:
	return "%s – %s" % [MODELL, "Unterseite" if _ebene == "unten" else "Display"]


func fein_status() -> String:
	var s: Array = []
	if Game.fall:
		s.append(Game.fall._objective())
	s.append("Strom: %s" % ("liegt an – erst Netzteil ab und Akku trennen!" if unter_strom() else "stromlos"))
	if _ebene == "unten":
		var drin := 0
		for x in boden_ist:
			if x != "":
				drin += 1
		s.append("Bodenschrauben: %d von 10 drin%s" % [drin, "  ·  lose: %d× M2×3, %d× M2×5 (unsortiert)" % [lose["3"], lose["5"]] if lose["3"] + lose["5"] > 0 else ""])
		s.append("Bodenabdeckung: %s" % ("abgenommen" if boden == "ab" else "geclipst"))
		if boden == "ab":
			s.append("Akkustecker: %s  ·  Akku: %s" % ["steckt" if akku_steckt else "getrennt", "ausgebaut" if akku_ort == "raus" else ("neu" if akku_neu else _akku_wort())])
			s.append("Tastatur-Flachband: %s, Verriegelung %s" % [{"voll": "steckt", "halb": "steckt schief", "ab": "heraus", "gerissen": "eingerissen"}[kb_fpc], "zu" if zif_zu else "offen"])
	else:
		s.append("Blende: %s  ·  Panel: %s  ·  eDP-Stecker: %s" % ["dran" if blende == "dran" else "ab", {"drin": "eingebaut", "gekippt": "liegt auf der Tastatur", "raus": "ausgebaut"}[panel_lage], "steckt" if edp_steckt else "ab"])
	return "\n".join(s)


func fein_verlassen() -> void:
	_ebene = ""
	_teile_aktualisieren()


func _teile_aktualisieren() -> void:
	for l in [[_teile_unten, "unten"], [_teile_display, "display"]]:
		for e in l[0]:
			var c: Clickable = e[0]
			var an: bool = _ebene == l[1] and (e[1] as Callable).call()
			c.collision_layer = Feinarbeit.FEIN_LAYER if an else 0


func _nach_aenderung() -> void:
	_zustand_zeigen()
	_teile_aktualisieren()
	var f := Feinarbeit.aktiv()
	if f and f.ziel == self:
		f.aktualisieren()


## Sichtbarkeit aller Teile nach dem Zustand.
func _zustand_zeigen() -> void:
	if _boden_knoten == null:
		return
	_boden_knoten.visible = boden != "ab"
	_innen.visible = boden == "ab"
	for i in _boden_koepfe.size():
		_boden_koepfe[i].visible = boden_ist[i] != ""
	var gebl := akku_zustand == "geblaeht" and akku_ort == "drin"
	_boden_knoten.rotation_degrees.x = -0.7 if gebl else 0.0
	_boden_knoten.position.y = -0.0012 if gebl else 0.0
	_touchpad.position.y = NB_H + 0.00025 + (0.0016 if gebl else 0.0)
	_touchpad.rotation_degrees.x = 1.2 if gebl else 0.0
	_akku_mesh.visible = akku_ort == "drin"
	var zellen: MeshInstance3D = _akku_mesh.get_node("Zellen")
	zellen.scale = Vector3(1.0, 1.55 if gebl else 1.0, 1.0)
	zellen.position.y = 0.0045 if gebl else 0.0055
	(_akku_mesh.get_node("Aufdruck") as Label3D).position.y = -0.0026 if gebl else 0.0024
	(_akku_mesh.get_node("Wulst") as Node3D).visible = gebl
	for i in _akku_koepfe.size():
		_akku_koepfe[i].visible = akku_ort == "drin" and akku_schrauben[i]
	_akku_stecker.visible = akku_steckt and akku_ort == "drin"
	_zif_hebel.position.z = -0.0005 if zif_zu else 0.0015
	_zif_hebel.rotation_degrees.x = 0.0 if zif_zu else -70.0
	_kb_band.visible = kb_fpc != "ab"
	_kb_band.position = Vector3(0.1, 0.0106, 0.0) if kb_fpc == "voll" else Vector3(0.102, 0.0106, -0.0035)
	_kb_band.rotation_degrees.y = 6.0 if kb_fpc == "halb" else 0.0
	for i in _scharnier_koepfe.size():
		_scharnier_koepfe[i].visible = scharnier[i] != "fehlt"
		_scharnier_koepfe[i].position.y = 0.0146 - (0.0012 if scharnier[i] == "locker" else 0.0)
	_lose_schraube.visible = lose_schraube_innen
	_spalt.visible = scharnier_lose()
	_blende_knoten.visible = blende == "dran"
	for i in _panel_koepfe.size():
		_panel_koepfe[i].visible = panel_schr[i] and panel_lage == "drin"
	display.visible = panel_lage == "drin"
	display.set_bruch(panel_art == "bruch")
	(_deckel.get_node("Panelkörper") as Node3D).visible = panel_lage == "drin"
	_deckel_rahmen.visible = panel_lage != "drin"
	_panel_liegend.visible = panel_lage == "gekippt"
	_edp_liegend.visible = edp_steckt
	_panel_label.text = _aufkleber_text()
	for c in display.get_children():
		if c is Clickable:
			c.collision_layer = 1 if panel_lage == "drin" else 0


func _akku_wort() -> String:
	return {"gut": "in Ordnung", "gealtert": "gealtert", "geblaeht": "GEBLÄHT", "beschaedigt": "BESCHÄDIGT"}[akku_zustand]


func _strom_pruefen(was: String) -> void:
	if unter_strom():
		_strom_fehler(was)


func _strom_fehler(was: String) -> void:
	Game.msg("Vorsicht: Am Mainboard liegt noch Spannung an (%s). Erst Netzteil ab, Akku trennen – sonst droht ein Kurzschluss." % ("Gerät läuft" if state != S.OFF else ("Netzteil steckt" if adapter_strom() else "Akku steckt")))
	if not unter_strom_gearbeitet and Game.fall:
		unter_strom_gearbeitet = true
		Game.fall.malus.append([-10, "Unter Spannung am Mainboard gearbeitet (%s) – Netzteil ab und Akku trennen gehört an den Anfang." % was])
		Game.fall.log_event("Unter Spannung gearbeitet: %s" % was)


func _log(t: String) -> void:
	if Game.fall:
		Game.fall.log_event(t)


# ---------------------------------------------------------------- Bodenabdeckung

func _boden_prompt(i: int) -> String:
	var soll: String = BODEN[i][2]
	if boden_ist[i] != "":
		return "Bodenschraube M2 × %s – [Linksklick] mit PH0 herausdrehen" % boden_ist[i]
	if boden_matte[i] != "":
		return "Schraubenloch (M2 × %s liegt auf der Magnetmatte) – [Linksklick] mit PH0 eindrehen" % boden_matte[i]
	return "Schraubenloch (Soll M2 × %s, Aufdruck im Gehäuse) – Schraube in der Leiste wählen, [Linksklick] eindrehen" % soll


## Bodenschraube lösen oder eindrehen. Werkzeug ph0 = Schraubendreher, s3/s5 = lose Schraube dieser Länge.
func boden_schraube(i: int, wz: String, _alt := false) -> void:
	if boden == "ab":
		return
	if boden_ist[i] != "":
		if wz != "ph0":
			Game.msg("Dafür den Kreuzschlitz-Schraubendreher PH0 wählen.")
			return
		var l: String = boden_ist[i]
		boden_ist[i] = ""
		Game.add_time(8, "schrauben")
		if _hat("Magnetmatte"):
			boden_matte[i] = l
		else:
			lose[l] += 1
			if lose["3"] + lose["5"] == 1:
				Game.msg("Schraube abgelegt – ohne Magnetmatte liegen die Schrauben durcheinander. Kurze (M2 × 3) und lange (M2 × 5) nicht vertauschen!")
		_nach_aenderung()
		return
	var laenge := ""
	if boden_matte[i] != "" and wz in ["ph0", "hand", "s3", "s5"]:
		laenge = boden_matte[i]
		boden_matte[i] = ""
	elif wz in ["s3", "s5"]:
		laenge = wz.substr(1)
		if lose[laenge] <= 0:
			return
		lose[laenge] -= 1
	else:
		Game.msg("Welche Schraube? Lose Schrauben (M2 × 3 / M2 × 5) in der Leiste wählen.")
		return
	boden_ist[i] = laenge
	Game.add_time(10, "schrauben")
	var soll: String = BODEN[i][2]
	if laenge == "5" and soll == "3":
		Game.msg("Die Schraube zieht immer schwerer – sie ist 2 mm zu lang und drückt von innen gegen den Akku!")
		_log("Zu lange Bodenschraube (M2 × 5) über dem Akku eingedreht")
		if akku_ort == "drin" and akku_zustand != "beschaedigt":
			akku_zustand = "beschaedigt"
			Schadenskasse.melden("Akku %s" % ("(neu)" if akku_neu else "des Kunden"), "von einer zu langen Bodenschraube eingedrückt – Brandgefahr", 89)
	elif laenge == "3" and soll == "5":
		Game.msg("Die kurze Schraube greift nur zwei Gewindegänge – sie wird sich lockern.")
		_log("Zu kurze Bodenschraube (M2 × 3) eingesetzt")
	_nach_aenderung()


func boden_schrauben_drin() -> int:
	var n := 0
	for x in boden_ist:
		if x != "":
			n += 1
	return n


## Alle Bodenschrauben richtig (Länge passt zum Loch).
func boden_richtig() -> bool:
	for i in BODEN.size():
		if boden_ist[i] != BODEN[i][2]:
			return false
	return true


func _spalt_prompt() -> String:
	var n := boden_schrauben_drin()
	if n > 0:
		return "Bodenabdeckung – noch %d Schraube%s drin" % [n, "" if n == 1 else "n"]
	return "Spalt an der Scharnierseite – [Linksklick] mit dem Spudger aufhebeln und die Clips rundum lösen"


func boden_hebeln(wz: String) -> void:
	var n := boden_schrauben_drin()
	if n > 0:
		Game.msg("Die Abdeckung sitzt noch – %d Schraube%s drin." % [n, "" if n == 1 else "n"])
		return
	if wz == "ph0":
		Game.msg("Nicht mit dem Schraubendreher hebeln: Das hinterlässt Macken im Kunststoff und kann Clips abbrechen. Kunststoff-Hebelwerkzeug (Spudger) nehmen.")
		if Game.fall:
			Game.fall.malus.append([-5, "Bodenabdeckung mit dem Schraubendreher aufgehebelt (Macken am Gehäuse)."])
	elif wz != "spudger":
		Game.msg("Mit den Fingernägeln bekommst du die Clips nicht auf. Kunststoff-Hebelwerkzeug (Spudger) aus der Werkzeugschublade nehmen.")
		return
	boden = "ab"
	Game.add_time(45, "schrauben")
	Game.msg("Abdeckung rundum ausgeclipst und abgenommen.")
	_log("Bodenabdeckung abgenommen")
	if lose_schraube_innen:
		Game.msg("Im Gehäuse klappert eine lose Schraube (M2,5 × 4) – sie gehört ins linke Scharnier.")
	if Game.fall and Game.fall.has_method("boden_geoeffnet"):
		Game.fall.boden_geoeffnet()
	_nach_aenderung()


func boden_aufsetzen() -> void:
	if boden != "ab":
		return
	if panel_lage == "gekippt":
		return
	boden = "zu"
	Game.add_time(30, "schrauben")
	Game.msg("Bodenabdeckung aufgesetzt, alle Clips rasten hörbar ein. Jetzt die zehn Schrauben eindrehen.")
	_log("Bodenabdeckung aufgesetzt")
	_nach_aenderung()


# ---------------------------------------------------------------- Akku

func _akkustecker_prompt() -> String:
	if akku_ort == "raus":
		return "Akkustecker – kein Akku eingesetzt"
	return "Akkustecker – %s" % ("[Linksklick] gerade nach oben abziehen (Spudger oder Fingernägel, nicht an den Adern)" if akku_steckt else "[Linksklick] aufstecken und andrücken")


func akkustecker(wz: String) -> void:
	if akku_ort == "raus":
		return
	if wz not in ["hand", "spudger", "pinzette"]:
		Game.msg("Mit Metallwerkzeug nicht an den Akkustecker – Kurzschlussgefahr. Hand oder Spudger.")
		return
	if state != S.OFF or adapter_strom():
		_strom_fehler("Akkustecker bei %s" % ("laufendem Gerät" if state != S.OFF else "angeschlossenem Netzteil"))
	akku_steckt = not akku_steckt
	Game.add_time(10, "schrauben")
	if akku_steckt:
		Game.msg("Akkustecker sitzt.")
		_log("Akkustecker eingesteckt")
	else:
		if state != S.OFF:
			Game.msg("Das Notebook war noch an – jetzt ist es schlagartig aus.")
		Game.msg("Akku vom Mainboard getrennt. Jetzt ist das Board (ohne Netzteil) stromlos.")
		_log("Akkustecker getrennt")
	_nach_aenderung()


func _akku_schraube_prompt(i: int) -> String:
	return "Akkuschraube M2 × 4 – [Linksklick] %s" % ("herausdrehen" if akku_schrauben[i] else "eindrehen")


func akku_schraube(i: int, wz: String) -> void:
	if wz != "ph0":
		Game.msg("Dafür den Schraubendreher PH0 wählen.")
		return
	akku_schrauben[i] = not akku_schrauben[i]
	Game.add_time(8, "schrauben")
	_nach_aenderung()


func akku_schrauben_drin() -> int:
	var n := 0
	for x in akku_schrauben:
		if x:
			n += 1
	return n


func _akku_prompt() -> String:
	if akku_ort == "raus":
		return "Akkufach – leer · Ersatzakku in der Leiste wählen, [Linksklick] einsetzen" if _hat("Ersatzakku 54 Wh") else "Akkufach – leer"
	if akku_steckt:
		return "Akku – erst den Akkustecker abziehen"
	if akku_schrauben_drin() > 0:
		return "Akku – noch %d Schraube%s" % [akku_schrauben_drin(), "" if akku_schrauben_drin() == 1 else "n"]
	return "Akku – [Linksklick] mit der Hand gerade herausheben (nicht hebeln, nicht knicken)"


func akku_benutzen(wz: String) -> void:
	if akku_ort == "raus":
		if wz == "akku_neu":
			akku_einsetzen()
		return
	if wz in ["ph0", "pinzette"]:
		if akku_zustand == "geblaeht":
			Game.msg("Halt! Nie mit Metall unter einen geblähten Akku hebeln – eine durchstochene Zelle brennt sofort.")
			if Game.fall:
				Game.fall.malus.append([-10, "Mit Metallwerkzeug am geblähten Akku gehebelt (Brandgefahr)."])
				_log("Mit Metall am geblähten Akku gehebelt")
		else:
			Game.msg("Den Akku mit der Hand herausnehmen, nicht mit Werkzeug hebeln.")
		return
	if akku_steckt or akku_schrauben_drin() > 0:
		Game.msg(_akku_prompt().split(" – ")[1])
		return
	akku_ort = "raus"
	Game.add_time(20, "schrauben")
	var art := "Altakku (gebläht)" if akku_zustand == "geblaeht" else "Altakku"
	if Game.fall:
		Game.fall.werkzeug[art] = true
	Game.msg("Akku herausgehoben%s. Er liegt jetzt neben dem Notebook – Pole abkleben und in den Lithium-Sammelbehälter." % (" – vorsichtig, er ist dick aufgebläht" if akku_zustand == "geblaeht" else ""))
	_log("Akku ausgebaut (%s)" % _akku_wort())
	_nach_aenderung()


func akku_einsetzen() -> void:
	if akku_ort != "raus" or not _hat("Ersatzakku 54 Wh"):
		return
	Game.fall.werkzeug.erase("Ersatzakku 54 Wh")
	akku_ort = "drin"
	akku_neu = true
	akku_zustand = "gut"
	akku_wh = NENN_WH
	akku_zyklen = 3
	ladung = 0.35
	akku_steckt = false
	akku_schrauben = [false, false, false, false]
	Game.add_time(20, "schrauben")
	Game.msg("Ersatzakku eingelegt. Jetzt vier Schrauben eindrehen und den Akkustecker aufstecken.")
	_log("Ersatzakku eingesetzt")
	if Game.fall and Game.fall.has_method("akku_getauscht"):
		Game.fall.akku_getauscht()
	_nach_aenderung()


func _akku_ansicht() -> String:
	if akku_ort == "raus":
		return "Akkufach leer."
	var t := "Akku %s, Li-Ion, 3 Zellen in Reihe (3S), 11,4 V, 54 Wh. " % ("neu" if akku_neu else "des Kunden")
	match akku_zustand:
		"geblaeht":
			t += "Die Zellen sind aufgebläht: Die Folie wölbt sich gut 4 mm hoch, der Akku drückt gegen Touchpad und Bodenabdeckung. Gas aus zersetztem Elektrolyt – nicht mehr laden, nicht drücken, nicht durchstechen. Sofort tauschen."
		"beschaedigt":
			t += "Eine Delle in der Zellfolie – mechanisch beschädigt. Brandgefahr, sofort tauschen."
		_:
			t += "Folie glatt, keine Wölbung."
	return t


# ---------------------------------------------------------------- Tastatur-Flachband (ZIF)

func _zif_prompt() -> String:
	return "ZIF-Buchse der Tastatur – Verriegelung %s · [Linksklick] %s (Spudger oder Fingernagel)" % ["zu" if zif_zu else "offen", "aufklappen" if zif_zu else "zuklappen"]


func zif_benutzen(wz: String) -> void:
	if wz == "lupe":
		Game.msg(_zif_ansicht())
		return
	if wz not in ["hand", "spudger"]:
		Game.msg("Die Klappverriegelung ist winzig – mit Spudger oder Fingernagel anheben, nicht mit Metall.")
		return
	_strom_pruefen("ZIF-Verriegelung der Tastatur")
	zif_zu = not zif_zu
	Game.add_time(6, "schrauben")
	if zif_zu:
		if kb_fpc == "halb":
			Game.msg("Verriegelung zu – aber das Flachband steckt noch schief und nur halb. So bekommt es keinen Kontakt.")
		elif kb_fpc == "voll":
			Game.msg("Verriegelung zugeklappt, das Flachband sitzt fest.")
	else:
		Game.msg("Verriegelung aufgeklappt. Jetzt lässt sich das Flachband ohne Kraft bewegen.")
	_log("ZIF-Verriegelung %s" % ("geschlossen" if zif_zu else "geöffnet"))
	_nach_aenderung()


func _band_prompt() -> String:
	match kb_fpc:
		"gerissen":
			return "Tastatur-Flachbandkabel – eingerissen"
		"ab":
			return "Tastatur-Flachbandkabel – [Linksklick] gerade bis zur blauen Kante einschieben (Pinzette)" if not zif_zu else "Tastatur-Flachbandkabel – erst die Verriegelung aufklappen"
		"halb":
			return "Tastatur-Flachbandkabel – steckt schief · [Linksklick] %s" % ("gerade einschieben (Pinzette)" if not zif_zu else "herausziehen")
	return "Tastatur-Flachbandkabel – [Linksklick] herausziehen" + ("" if not zif_zu else " (Verriegelung ist zu!)")


func band_benutzen(wz: String) -> void:
	if wz == "lupe":
		Game.msg(_zif_ansicht())
		return
	if wz == "kb_neu" and kb_fpc == "gerissen":
		_strom_pruefen("Tastaturtausch")
		Game.fall.werkzeug.erase("Ersatztastatur Pendel 14 (DE)")
		kb_fpc = "ab"
		kb_neu = true
		Game.add_time(600, "schrauben")
		Game.msg("Tastatur getauscht (Handballenauflage abgenommen, Tastatur ausgeclipst, neue eingesetzt). Das neue Flachband jetzt in die ZIF-Buchse.")
		_log("Tastatur gegen Ersatzteil getauscht")
		_nach_aenderung()
		return
	if kb_fpc == "gerissen" or wz not in ["hand", "pinzette"]:
		return
	_strom_pruefen("Tastatur-Flachband")
	Game.add_time(10, "schrauben")
	if zif_zu and kb_fpc in ["voll", "halb"]:
		kb_fpc = "gerissen"
		Game.msg("Ratsch – bei geschlossener Verriegelung gezogen: Die Kontaktbahnen am Flachband sind eingerissen. Die Tastatur ist hin.")
		Schadenskasse.melden("Tastatur des Kunden", "Flachband bei geschlossener ZIF-Verriegelung herausgerissen", 79)
		_log("Tastatur-Flachband eingerissen")
	elif zif_zu:
		Game.msg("Bei geschlossener Verriegelung passt das Flachband nicht hinein.")
	elif kb_fpc == "voll":
		kb_fpc = "ab"
		Game.msg("Flachband aus der offenen Buchse gezogen.")
	else:
		kb_fpc = "voll"
		Game.msg("Flachband gerade eingeschoben, die blaue Versteifung schließt bündig mit der Buchse ab. Verriegelung zuklappen.")
		_log("Tastatur-Flachband gerade und vollständig eingesteckt")
	_nach_aenderung()


func _zif_ansicht() -> String:
	if Game.fall and Game.fall.has_method("zif_angesehen"):
		Game.fall.zif_angesehen(kb_fpc)
	match kb_fpc:
		"halb":
			return "Lupe: Das Tastatur-Flachband steckt schräg und nur etwa zur Hälfte in der ZIF-Buchse – rechts sind die Kontaktbahnen noch sichtbar. Die Verriegelung wurde darüber zugeklappt. So hat die Tastatur keinen Kontakt."
		"gerissen":
			return "Lupe: Die Kontaktbahnen des Flachbands sind eingerissen."
		"ab":
			return "Lupe: Flachband heraus. ZIF-Buchse (Zero Insertion Force): Verriegelung auf, Band gerade bis zur Markierung einschieben, Verriegelung zu."
	return "Lupe: Flachband steckt gerade und vollständig, Verriegelung %s." % ("zu" if zif_zu else "offen")


func ram_pruefen(wz: String) -> void:
	if wz not in ["lupe", "hand"]:
		return
	ram_geprueft = true
	Game.add_time(15, "sicht")
	Game.msg("SO-DIMM DDR5-5600, 16 GB: liegt flach, beide Halteklammern sind eingerastet, Kerbe passt. Sitzt richtig.")
	_log("Arbeitsspeicher auf festen Sitz geprüft")


# ---------------------------------------------------------------- Scharniere

func _scharnier_prompt(i: int) -> String:
	var seite := "links" if i < 3 else "rechts"
	match scharnier[i]:
		"fehlt":
			return "Scharnierschraube %s – fehlt · Schraube M2,5 × 4 in der Leiste wählen, [Linksklick] eindrehen" % seite
		"locker":
			return "Scharnierschraube %s – sitzt locker · [Linksklick] mit PH1 festziehen · [Rechtsklick] herausdrehen" % seite
	return "Scharnierschraube %s – fest%s · [Rechtsklick] herausdrehen" % [seite, " (gesichert)" if scharnier_gesichert[i] else ""]


func scharnier_schraube(i: int, wz: String, alt := false) -> void:
	if wz == "sicherung":
		if scharnier[i] != "fehlt":
			Game.msg("Schraubensicherung gehört aufs Gewinde – die Schraube erst herausdrehen [Rechtsklick].")
		elif not scharnier_gesichert[i]:
			scharnier_gesichert[i] = true
			Game.add_time(10, "schrauben")
			Game.msg("Ein Tropfen Schraubensicherung (mittelfest) aufs Gewinde. Jetzt eindrehen.")
		return
	if alt and wz == "ph0" and scharnier[i] != "fehlt":
		scharnier[i] = "fehlt"
		scharnier_gesichert[i] = false
		Game.add_time(8, "schrauben")
		schrauben_25 += 1
		Game.msg("Scharnierschraube herausgedreht und abgelegt.")
		_nach_aenderung()
		return
	match scharnier[i]:
		"locker":
			if wz != "ph0":
				Game.msg("Dafür den Schraubendreher (PH1) wählen.")
				return
			scharnier[i] = "fest"
			Game.add_time(10, "schrauben")
			Game.msg("Scharnierschraube festgezogen.")
		"fehlt":
			if wz == "s25" and schrauben_25 > 0:
				schrauben_25 -= 1
				scharnier[i] = "fest"
				Game.add_time(15, "schrauben")
				Game.msg("Schraube M2,5 × 4 eingesetzt und festgezogen.")
			elif wz == "s25_8":
				Game.fall.werkzeug.erase("Schraube M2,5 × 8")
				scharnier[i] = "fest"
				Game.add_time(15, "schrauben")
				Game.msg("Die Schraube ist 4 mm zu lang – sie drückt von unten eine Beule in die Handballenauflage!")
				Schadenskasse.melden("Handballenauflage (Topcase)", "zu lange Schraube (M2,5 × 8) ins Scharnier gedreht", 69)
				_log("Zu lange Scharnierschraube (M2,5 × 8) eingedreht")
			else:
				Game.msg("Hier fehlt die Schraube. M2,5 × 4 in der Leiste wählen (lose im Gehäuse gefunden oder aus dem Schraubenset).")
				return
		_:
			Game.msg("Die Schraube sitzt fest.")
			return
	_log("Scharnierschraube %s %d: %s" % ["links" if i < 3 else "rechts", i % 3 + 1, scharnier[i]])
	_nach_aenderung()


func lose_schraube_aufnehmen() -> void:
	if not lose_schraube_innen:
		return
	lose_schraube_innen = false
	schrauben_25 += 1
	Game.add_time(5, "schrauben")
	Game.msg("Lose Schraube aufgenommen: M2,5 × 4 – passt ins linke Scharnier.")
	_log("Lose Scharnierschraube im Gehäuse gefunden")
	_nach_aenderung()


# ---------------------------------------------------------------- Display

func _blende_prompt() -> String:
	return "Displayblende – [Linksklick] mit dem Spudger von unten aufhebeln und rundum ausclipsen"


func blende_benutzen(wz: String) -> void:
	if blende != "dran":
		return
	if wz == "ph0":
		Game.msg("Nicht mit dem Schraubendreher – die dünne Blende bricht und das Panel bekommt Kratzer. Spudger nehmen.")
		return
	if wz != "spudger":
		Game.msg("Die Blende ist rundum geclipst und leicht verklebt. Mit dem Spudger von unten (Scharnierseite) ansetzen.")
		return
	blende = "ab"
	Game.add_time(60, "schrauben")
	Game.msg("Blende abgenommen. Darunter: vier Panelschrauben (M2 × 3) an den Seiten.")
	_log("Displayblende abgenommen")
	_nach_aenderung()


func _panel_schraube_prompt(i: int) -> String:
	return "Panelschraube M2 × 3 – [Linksklick] %s" % ("herausdrehen" if panel_schr[i] else "eindrehen")


func panel_schraube(i: int, wz: String) -> void:
	if wz != "ph0":
		Game.msg("Dafür den Schraubendreher PH0 wählen.")
		return
	panel_schr[i] = not panel_schr[i]
	Game.add_time(8, "schrauben")
	_nach_aenderung()


func panel_schrauben_drin() -> int:
	var n := 0
	for x in panel_schr:
		if x:
			n += 1
	return n


func _panel_prompt() -> String:
	match panel_lage:
		"raus":
			return "Panelmulde – leer · Ersatzpanel in der Leiste wählen, [Linksklick] auflegen"
		"gekippt":
			return "Panel (liegt mit der Rückseite nach oben) – [Linksklick] %s · [F] Aufkleber lesen" % ("herausnehmen" if not edp_steckt else "wieder aufstellen")
	if blende == "dran":
		return "Panel – erst die Blende abnehmen"
	if panel_schrauben_drin() > 0:
		return "Panel – [Linksklick] Blende wieder aufsetzen · noch %d Schraube%s drin" % [panel_schrauben_drin(), "" if panel_schrauben_drin() == 1 else "n"]
	return "Panel – [Linksklick] oben fassen und nach vorn auf die Tastatur kippen (Tuch drunter)"


func panel_benutzen(wz: String) -> void:
	match panel_lage:
		"raus":
			if wz in ["panel30", "panel40"]:
				var name_ := "Panel KW140FHD-30" if wz == "panel30" else "Panel KW140FHD-40H"
				Game.fall.werkzeug.erase(name_)
				panel_art = "neu30" if wz == "panel30" else "neu40"
				panel_lage = "gekippt"
				edp_steckt = false
				panel_gelesen = false
				Game.add_time(20, "schrauben")
				Game.msg("Ersatzpanel mit der Rückseite nach oben auf die Tastatur gelegt. Jetzt den eDP-Stecker aufstecken.")
				_log("Ersatzpanel aufgelegt (%s)" % name_)
		"gekippt":
			if wz == "lupe":
				Game.msg(_panel_aufkleber())
				return
			if edp_steckt:
				panel_lage = "drin"
				Game.add_time(15, "schrauben")
				Game.msg("Panel aufgestellt und in die Mulde gelegt. Vier Schrauben eindrehen, dann die Blende.")
				_log("Panel aufgestellt")
			elif panel_art == "neu40":
				panel_lage = "raus"
				Game.add_time(10, "schrauben")
				Game.fall.werkzeug["Panel KW140FHD-40H"] = true
				Game.msg("Falsches Panel wieder heruntergenommen und zurückgelegt.")
				_log("Falsches Panel (40-polig) zurückgelegt")
			elif panel_art in ["bruch", "ok"]:
				panel_lage = "raus"
				Game.add_time(10, "schrauben")
				if Game.fall:
					Game.fall.werkzeug["Altes Panel (gebrochen)"] = true
				Game.msg("Altes Panel herausgenommen und beiseitegelegt.")
				_log("Altes Panel ausgebaut")
			else:
				Game.msg("Erst den eDP-Stecker aufstecken – sonst bleibt das Display dunkel.")
		_:
			if blende == "dran":
				Game.msg("Erst die Blende abnehmen.")
			elif panel_schrauben_drin() > 0:
				if wz == "hand":
					blende = "dran"
					Game.add_time(30, "schrauben")
					Game.msg("Blende angesetzt und rundum eingeclipst.")
					_log("Displayblende aufgesetzt")
			elif wz == "hand":
				panel_lage = "gekippt"
				Game.add_time(10, "schrauben")
				Game.msg("Panel nach vorn gekippt, es liegt jetzt auf der Tastatur. Auf der Rückseite: eDP-Stecker mit Klebeband und der Aufkleber mit der Teilenummer.")
				_log("Panel nach vorn gekippt")
	_nach_aenderung()


func _edp_prompt() -> String:
	return "eDP-Stecker – %s" % ("[Linksklick] Klebeband lösen, am Bügel gerade abziehen" if edp_steckt else "[Linksklick] gerade aufstecken, Klebeband andrücken")


func edp_benutzen(wz: String) -> void:
	if wz not in ["hand", "spudger", "pinzette"]:
		return
	_strom_pruefen("eDP-Stecker des Panels")
	Game.add_time(15, "schrauben")
	if edp_steckt:
		edp_steckt = false
		Game.msg("eDP-Stecker abgezogen.")
		_log("eDP-Stecker abgezogen")
	elif panel_art == "neu40":
		Game.msg("Der Stecker passt nicht: Das Panel hat eine 40-polige eDP-Buchse, das Notebook ein 30-poliges Kabel. Falsches Ersatzteil – Teilenummer vergleichen!")
		_log("Ersatzpanel passt nicht (40-polig statt 30-polig)")
		if Game.fall and Game.fall.has_method("falsches_panel"):
			Game.fall.falsches_panel()
		return
	else:
		edp_steckt = true
		Game.msg("eDP-Stecker aufgesteckt, Klebeband angedrückt.")
		_log("eDP-Stecker aufgesteckt")
	_nach_aenderung()


func _aufkleber_text() -> String:
	match panel_art:
		"neu40":
			return "KW140FHD-40H\n14,0\" FHD IPS 144 Hz\neDP 40 pin"
		"neu30":
			return "KW140FHD-30\n14,0\" FHD IPS 60 Hz\neDP 30 pin · NEU"
	return "%s\n14,0\" FHD IPS 60 Hz\neDP 30 pin" % PANEL


func _panel_aufkleber() -> String:
	panel_gelesen = true
	if Game.fall and Game.fall.has_method("panel_aufkleber"):
		Game.fall.panel_aufkleber(panel_art)
	return "Aufkleber auf der Panelrückseite: %s" % _aufkleber_text().replace("\n", " · ")


# ---------------------------------------------------------------- Tastatur benutzen, UEFI

func _tastatur_prompt() -> String:
	if state == S.POST and not uefi:
		return "Tastatur – [E] F2 drücken (UEFI-Setup)"
	if uefi:
		return "UEFI-Setup – [E] Enter: Akku vorübergehend trennen (Servicemodus) · [R] Esc: Setup verlassen"
	if state == S.RUNNING:
		return "Tastatur – [E] Testtext tippen (eingebaute Tastatur)%s" % (" · [R] auf der USB-Tastatur tippen" if _usb_geraet("tastatur") else "")
	return "Tastatur (eingebaut) – [F] ansehen"


func tastatur_benutzen(alt: bool) -> void:
	if state == S.POST:
		if not uefi:
			if not alt and has_keyboard():
				uefi = true
				Game.add_time(3)
				Game.msg("F2 – das UEFI-Setup öffnet sich.")
				_log("UEFI-Setup geöffnet")
				if Game.fall and Game.fall.has_method("uefi_geoeffnet"):
					Game.fall.uefi_geoeffnet()
			elif not has_keyboard():
				Game.msg("F2 gedrückt – keine Reaktion. Das Notebook startet einfach weiter.")
			return
		if alt:
			uefi = false
			t = POST_TIME * 0.6
			Game.msg("Esc – Setup verlassen, das Notebook startet weiter.")
		else:
			akku_service_setzen()
		return
	if state != S.RUNNING:
		return
	Game.add_time(15, "sicht")
	if alt:
		if _usb_geraet("tastatur"):
			Game.msg("Auf der USB-Tastatur getippt: Jeder Buchstabe erscheint sofort im Editor.")
			_log("Gegenprobe: externe USB-Tastatur funktioniert")
			if Game.fall and Game.fall.has_method("tastatur_getestet"):
				Game.fall.tastatur_getestet(true, true)
		return
	var ok := tastatur_intern()
	Game.msg("Testtext auf der eingebauten Tastatur: %s" % ("alle Tasten kommen an, auch Umlaute und Funktionstasten." if ok else "nichts. Keine Taste reagiert, die Feststelltaste-LED bleibt dunkel."))
	_log("Eingebaute Tastatur getestet: %s" % ("in Ordnung" if ok else "keine Taste reagiert"))
	if Game.fall and Game.fall.has_method("tastatur_getestet"):
		Game.fall.tastatur_getestet(false, ok)


## UEFI „Akku vorübergehend trennen“: schaltet aus, der Akku bleibt getrennt, bis das Netzteil wieder steckt.
func akku_service_setzen() -> void:
	if adapter_strom():
		Game.msg("Servicemodus: „Bitte zuerst das Netzteil trennen.“")
		return
	if akku_ort != "drin" or not akku_steckt:
		Game.msg("Servicemodus: kein Akku angeschlossen.")
		return
	akku_service = true
	uefi = false
	Game.add_time(5)
	Game.msg("Akku vorübergehend getrennt – das Notebook schaltet sich ab und bleibt stromlos, bis das Netzteil wieder angeschlossen wird.")
	_log("UEFI: Akku vorübergehend getrennt (Servicemodus)")
	_off(true)
	_nach_aenderung()


func bios_text() -> String:
	var wh := akku_wh
	var s := "Kronwerk UEFI Setup · %s · BIOS 1.18.0\n" % MODELL
	s += "Main · Akku-Informationen\n\n"
	if akku_ort != "drin" or not akku_steckt:
		s += "Akku: nicht erkannt\n"
	else:
		var zust := "Gut"
		if akku_zustand == "gealtert" or wh / NENN_WH < 0.8:
			zust = "Ausreichend"
		if akku_zustand in ["geblaeht", "beschaedigt"] or wh / NENN_WH < 0.4:
			zust = "ERSETZEN"
		s += "Akku: primär (intern), Li-Ion 3 Zellen, %s\n" % ("neu" if akku_neu else "PN54")
		s += "Nennkapazität: 54,0 Wh · Volle Ladekapazität: %s Wh (%d %%)\n" % [str(snappedf(wh, 0.1)).replace(".", ","), roundi(wh / NENN_WH * 100.0)]
		s += "Ladezyklen: %d · Ladezustand: %d %%\n" % [akku_zyklen, roundi(ladung * 100.0)]
		s += "Akkuzustand: %s%s\n" % [zust, " – Laden gesperrt" if akku_zustand in ["geblaeht", "beschaedigt"] else ""]
	s += "Netzteil: %s\n" % ("65 W USB-C erkannt" if adapter_strom() else "nicht angeschlossen")
	s += "Tastatur intern: %s\n\n" % ("erkannt" if tastatur_intern() else "nicht erkannt")
	s += "Enter = Akku vorübergehend trennen (Servicemodus)   Esc = Verlassen"
	if Game.fall and Game.fall.has_method("akku_info_gelesen"):
		Game.fall.akku_info_gelesen(zust_text())
	return s


func zust_text() -> String:
	if akku_ort != "drin" or not akku_steckt:
		return "kein Akku"
	if akku_zustand in ["geblaeht", "beschaedigt"] or akku_wh / NENN_WH < 0.4:
		return "ERSETZEN"
	return "Gut" if akku_wh / NENN_WH >= 0.8 else "Ausreichend"


# ---------------------------------------------------------------- Nahansicht

func _ansicht() -> String:
	var t := "Notebook %s (fiktiv): 14\" FHD, Arkon-Mobilprozessor, 16 GB DDR5 (SO-DIMM), M.2-SSD 512 GB.\nAnschlüsse links: USB-C mit Laden und DisplayPort, HDMI, USB-A · rechts: USB-A, RJ45, Audio.\n" % MODELL
	if akku_zustand == "geblaeht" and akku_ort == "drin":
		t += "Auffällig: Das Notebook kippelt auf dem Tisch, die Bodenabdeckung wölbt sich vorn nach außen, das Touchpad steht vorn etwa 1,5 mm über der Handballenauflage. Typisch für einen aufgeblähten Akku.\n"
		if Game.fall and Game.fall.has_method("blaehung_gesehen"):
			Game.fall.blaehung_gesehen()
	if scharnier_lose():
		t += "Auffällig: Am linken Scharnier klafft hinten ein Spalt zwischen Handballenauflage und Boden, der Deckel wackelt seitlich.\n"
		if Game.fall and Game.fall.has_method("spalt_gesehen"):
			Game.fall.spalt_gesehen()
	t += "Lade-LED vorn: %s" % _led_text()
	return t


func _led_text() -> String:
	if not adapter_strom():
		return "aus (kein Netzteil)"
	if akku_zustand in ["geblaeht", "beschaedigt"] and akku_ort == "drin" and akku_steckt:
		return "blinkt orange – Akkufehler, Laden gesperrt"
	if akku_ort != "drin" or not akku_steckt:
		return "aus (kein Akku)"
	return "leuchtet weiß (%s)" % ("voll" if ladung >= 0.99 else "lädt")


func _touchpad_ansicht() -> String:
	if akku_zustand == "geblaeht" and akku_ort == "drin":
		if Game.fall and Game.fall.has_method("blaehung_gesehen"):
			Game.fall.blaehung_gesehen()
		return "Touchpad: Vorn steht es etwa 1,5 mm über der Handballenauflage und lässt sich kaum noch klicken. Von unten drückt etwas dagegen – der Akku liegt genau darunter."
	return "Touchpad (Glas, Klickfläche): liegt bündig, klickt sauber."


func _tastatur_ansicht() -> String:
	return "Tastatur %s, deutsches ISO-Layout, Hintergrundbeleuchtung. Angeschlossen über ein Flachbandkabel (FPC) in einer ZIF-Buchse auf dem Mainboard – erreichbar unter der Bodenabdeckung." % ("(neu)" if kb_neu else "")
