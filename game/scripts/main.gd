extends Node3D
## Baut das Systemhaus per Code auf und zeigt davor das Hauptmenü (Game.auftrag leer) oder startet den gewählten Auftrag.
## Koordinaten: Raum x = -5 … 5, z = -5 … 4. Kundenbereich mit Tresen bei z = -3, Glaswand bei z = -1,
## Werkstatt dahinter: drei Werkbänke an der Rückwand (z = 3,55), Serverschrank an der Wand bei x = -5.

const COUNTER_TOP := 1.05
const BENCH_Z := 3.55
const BENCH_X := [2.25, 0.0, -2.25]   ## aus Spielersicht (Blick nach +Z) von links nach rechts
const MONITORS := [
	["Altgerät 19\" 4:3", Vector2(0.36, 0.28), [["vga", "VGA (D-Sub)"], ["dvi", "DVI-D"]],
		"Analoger VGA- und digitaler DVI-D-Eingang. Kein HDMI/DP."],
	["Office 24\"", Vector2(0.52, 0.29), [["hdmi", "HDMI"], ["dp", "DisplayPort"]],
		"Standard-Büromonitor, Full HD."],
	["Modern 27\" USB-C", Vector2(0.6, 0.34), [["usbc", "USB-C (DP-Alt-Mode)"], ["hdmi", "HDMI 2.0"], ["dp", "DisplayPort 1.4"]],
		"WQHD. USB-C mit DisplayPort-Alt-Mode und 65 W Power Delivery."],
]

var mode := ""
var _hand_h: Node3D
var _hand_m: Node3D


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--test="):
			mode = a.substr(7)
	Game.cables = {}
	Game.shop = null
	Game.monitors = []
	Game.surfaces = []
	Game.benches = []
	Game.bench = null
	Game.strip = null
	Game.speed = 1.0
	Game.hud = null
	Game.fall = null
	Game.pc = null
	Game.player = null
	Game.net = null
	EsdArmband.zuruecksetzen()
	add_child(Grafik.new())
	# Testmodi außer "menu" starten direkt einen Auftrag (Standard 1.1, sonst --auftrag=1.2),
	# "tages" einen festen Tagesauftrag
	if mode == "tages":
		Game.auftrag = "tag"
		Game.tagesauftrag = {"datum": "2026-12-21", "nr": 2, "kunde": "Frau Okafor", "art": "Steuerbüro",
			"geraet": "Büro-PC", "titel": "„Geht nicht an“", "fehler": ["hw-netzteilschalter-aus"], "richtzeit": 10, "lohn": 15}
	elif mode != "" and mode != "menu" and mode != "frei" and mode != "praktikum":
		Game.auftrag = "1.1"
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--auftrag="):
				Game.auftrag = a.substr(10)
	_environment()
	_room()
	add_child(Ladenfront.new())
	add_child(Aussenbereich.new())
	_partition()
	_counter()
	if Game.auftrag == "":
		_menu()
		return
	var hud := HUD.new()
	add_child(hud)
	Game.hud = hud
	var fall := _neuer_fall(Game.auftrag)
	add_child(fall)
	Game.fall = fall
	_customer()
	_pc(fall)
	_benches()
	_network()
	_lab_details()
	_cables()
	_player()
	_shop()
	hud.show_help(true)
	Verdichter.szene(self)
	if FreiesSpiel.aktiv():
		Game.msg("Freies Spiel: Kunde %d der Schicht · bisher %d € verdient" % [Game.frei["nr"], Game.frei["lohn"]])
	_add_runner()


## Fall-Klasse je Auftrag (Auftraege.KATALOG-id).
static func _neuer_fall(id: String) -> Fall1:
	match id:
		"1.2":
			return Fall12.new()
		"1.3":
			return Fall13.new()
		"1.4":
			return Fall14.new()
		"1.5":
			return Fall15.new()
		"1.6":
			return Fall16.new()
		"1.7":
			return Fall17.new()
		"1.8":
			return Fall18.new()
		"1.9":
			return Fall19.new()
		"2.1":
			return Fall21.new()
		"2.2":
			return Fall22.new()
		"2.3":
			return Fall23.new()
		"2.4":
			return Fall24.new()
		"2.5":
			return Fall25.new()
		"2.7":
			return Fall27.new()
		"2.8":
			return Fall28.new()
		"2.9":
			return Fall29.new()
		"2.10":
			return Fall210.new()
		"2.11":
			return Fall211.new()
		"2.12":
			return Fall212.new()
		"2.13":
			return Fall213.new()
		"2.6":
			return Fall26.new()
		"3.1":
			return Fall31.new()
		"3.2":
			return Fall32.new()
		"3.3":
			return Fall33.new()
		"3.4":
			return Fall34.new()
		"3.5":
			return Fall35.new()
		"3.6":
			return Fall36.new()
		"3.7":
			return Fall37.new()
		"3.8":
			return Fall38.new()
		"3.9":
			return Fall39.new()
		"3.10":
			return Fall310.new()
		"3.11":
			return Fall311.new()
		"3.12":
			return Fall312.new()
		"3.13":
			return Fall313.new()
		"3.14":
			return Fall314.new()
		"3.15":
			return Fall315.new()
		"3.16":
			return Fall316.new()
		"3.17":
			return Fall317.new()
		"3.18":
			return Fall318.new()
		"3.19":
			return Fall319.new()
		"3.20":
			return Fall320.new()
		"3.21":
			return Fall321.new()
		"3.22":
			return Fall322.new()
		"3.23":
			return Fall323.new()
		"3.24":
			return Fall324.new()
		"3.25":
			return Fall325.new()
		"3.26":
			return Fall326.new()
		"3.27":
			return Fall327.new()
		"3.28":
			return Fall328.new()
		"3.29":
			return Fall329.new()
		"3.30":
			return Fall330.new()
		"3.31":
			return Fall331.new()
		"3.32":
			return Fall332.new()
		"3.33":
			return Fall333.new()
		"3.34":
			return Fall334.new()
		"3.35":
			return Fall335.new()
		"3.36":
			return Fall336.new()
		"3.37":
			return Fall337.new()
		"3.38":
			return Fall338.new()
		"3.39":
			return Fall339.new()
		"3.40":
			return Fall340.new()
		"3.41":
			return Fall341.new()
		"3.42":
			return Fall342.new()
		"3.43":
			return Fall343.new()
		"3.44":
			return Fall344.new()
		"3.45":
			return Fall345.new()
		"3.46":
			return Fall346.new()
		"3.47":
			return Fall347.new()
		"3.48":
			return Fall348.new()
		"3.49":
			return Fall349.new()
		"3.50":
			return Fall350.new()
		"3.51":
			return Fall351.new()
		"3.52":
			return Fall352.new()
		"3.53":
			return Fall353.new()
		"3.54":
			return Fall354.new()
		"3.55":
			return Fall355.new()
		"3.56":
			return Fall356.new()
		"3.57":
			return Fall357.new()
		"3.58":
			return Fall358.new()
		"3.59":
			return Fall359.new()
		"3.60":
			return Fall360.new()
		"3.61":
			return Fall361.new()
		"3.62":
			return Fall362.new()
		"3.63":
			return Fall363.new()
		"3.64":
			return Fall364.new()
		"4.1":
			return Fall41.new()
		"4.2":
			return Fall42.new()
		"4.3":
			return Fall43.new()
		"4.4":
			return Fall44.new()
		"4.5":
			return Fall45.new()
		"4.6":
			return Fall46.new()
		"4.8":
			return Fall48.new()
		"4.9":
			return Fall49.new()
		"4.10":
			return Fall410.new()
		"4.11":
			return Fall411.new()
		"4.12":
			return Fall412.new()
		"4.13":
			return Fall413.new()
		"4.14":
			return Fall414.new()
		"4.15":
			return Fall415.new()
		"4.16":
			return Fall416.new()
		"4.17":
			return Fall417.new()
		"4.18":
			return Fall418.new()
		"4.19":
			return Fall419.new()
		"4.20":
			return Fall420.new()
		"4.21":
			return Fall421.new()
		"4.22":
			return Fall422.new()
		"4.7":
			return Fall47.new()
		"5.1":
			return Fall51.new()
		"5.2":
			return Fall52.new()
		"5.3":
			return Fall53.new()
		"5.5":
			return Fall55.new()
		"5.6":
			return Fall56.new()
		"5.7":
			return Fall57.new()
		"5.8":
			return Fall58.new()
		"5.9":
			return Fall59.new()
		"5.10":
			return Fall510.new()
		"5.11":
			return Fall511.new()
		"5.12":
			return Fall512.new()
		"5.13":
			return Fall513.new()
		"5.14":
			return Fall514.new()
		"5.15":
			return Fall515.new()
		"5.16":
			return Fall516.new()
		"5.17":
			return Fall517.new()
		"5.18":
			return Fall518.new()
		"5.19":
			return Fall519.new()
		"5.20":
			return Fall520.new()
		"5.21":
			return Fall521.new()
		"5.22":
			return Fall522.new()
		"5.23":
			return Fall523.new()
		"5.24":
			return Fall524.new()
		"5.25":
			return Fall525.new()
		"5.26":
			return Fall526.new()
		"5.27":
			return Fall527.new()
		"5.28":
			return Fall528.new()
		"5.29":
			return Fall529.new()
		"5.30":
			return Fall530.new()
		"5.31":
			return Fall531.new()
		"5.32":
			return Fall532.new()
		"5.33":
			return Fall533.new()
		"5.34":
			return Fall534.new()
		"5.35":
			return Fall535.new()
		"5.36":
			return Fall536.new()
		"5.37":
			return Fall537.new()
		"5.38":
			return Fall538.new()
		"5.39":
			return Fall539.new()
		"5.40":
			return Fall540.new()
		"5.41":
			return Fall541.new()
		"5.42":
			return Fall542.new()
		"5.43":
			return Fall543.new()
		"5.44":
			return Fall544.new()
		"5.45":
			return Fall545.new()
		"5.46":
			return Fall546.new()
		"5.47":
			return Fall547.new()
		"5.48":
			return Fall548.new()
		"5.49":
			return Fall549.new()
		"5.50":
			return Fall550.new()
		"5.51":
			return Fall551.new()
		"5.52":
			return Fall552.new()
		"5.53":
			return Fall553.new()
		"5.54":
			return Fall554.new()
		"5.4":
			return Fall54.new()
		"6.1":
			return Fall61.new()
		"6.2":
			return Fall62.new()
		"6.3":
			return Fall63.new()
		"6.4":
			return Fall64.new()
		"6.5":
			return Fall65.new()
		"6.6":
			return Fall66.new()
		"6.7":
			return Fall67.new()
		"4.23":
			return Fall423.new()
		"4.24":
			return Fall424.new()
		"4.25":
			return Fall425.new()
		"4.26":
			return Fall426.new()
		"4.27":
			return Fall427.new()
		"4.28":
			return Fall428.new()
		"4.29":
			return Fall429.new()
		"4.30":
			return Fall430.new()
		"4.31":
			return Fall431.new()
		"4.32":
			return Fall432.new()
		"4.33":
			return Fall433.new()
		"4.34":
			return Fall434.new()
		"4.35":
			return Fall435.new()
		"4.36":
			return Fall436.new()
		"4.37":
			return Fall437.new()
		"4.38":
			return Fall438.new()
		"4.39":
			return Fall439.new()
		"4.40":
			return Fall440.new()
		"4.41":
			return Fall441.new()
		"4.42":
			return Fall442.new()
		"4.43":
			return Fall443.new()
		"4.44":
			return Fall444.new()
		"4.45":
			return Fall445.new()
		"4.46":
			return Fall446.new()
		"4.47":
			return Fall447.new()
		"4.48":
			return Fall448.new()
		"4.49":
			return Fall449.new()
		"4.50":
			return Fall450.new()
		"4.51":
			return Fall451.new()
		"4.52":
			return Fall452.new()
		"4.53":
			return Fall453.new()
		"4.54":
			return Fall454.new()
		"4.55":
			return Fall455.new()
		"4.56":
			return Fall456.new()
		"4.57":
			return Fall457.new()
		"4.58":
			return Fall458.new()
		"4.59":
			return Fall459.new()
		"4.60":
			return Fall460.new()
		"4.61":
			return Fall461.new()
		"4.62":
			return Fall462.new()
		"4.63":
			return Fall463.new()
		"4.64":
			return Fall464.new()
		"4.65":
			return Fall465.new()
		"4.66":
			return Fall466.new()
		"4.67":
			return Fall467.new()
		"4.68":
			return Fall468.new()
		"4.69":
			return Fall469.new()
		"4.70":
			return Fall470.new()
		"4.71":
			return Fall471.new()
		"4.72":
			return Fall472.new()
		"4.73":
			return Fall473.new()
		"4.74":
			return Fall474.new()
		"4.75":
			return Fall475.new()
		"4.76":
			return Fall476.new()
		"4.77":
			return Fall477.new()
		"4.78":
			return Fall478.new()
		"4.79":
			return Fall479.new()
		"4.80":
			return Fall480.new()
		"4.81":
			return Fall481.new()
		"4.82":
			return Fall482.new()
		"4.83":
			return Fall483.new()
		"4.84":
			return Fall484.new()
		"4.85":
			return Fall485.new()
		"4.86":
			return Fall486.new()
		"4.87":
			return Fall487.new()
		"6.9":
			return Fall69.new()
		"6.10":
			return Fall610.new()
		"6.11":
			return Fall611.new()
		"6.12":
			return Fall612.new()
		"6.13":
			return Fall613.new()
		"6.14":
			return Fall614.new()
		"6.15":
			return Fall615.new()
		"6.16":
			return Fall616.new()
		"6.17":
			return Fall617.new()
		"6.18":
			return Fall618.new()
		"6.19":
			return Fall619.new()
		"6.20":
			return Fall620.new()
		"6.21":
			return Fall621.new()
		"6.22":
			return Fall622.new()
		"6.23":
			return Fall623.new()
		"6.24":
			return Fall624.new()
		"6.25":
			return Fall625.new()
		"6.26":
			return Fall626.new()
		"6.27":
			return Fall627.new()
		"6.28":
			return Fall628.new()
		"6.29":
			return Fall629.new()
		"6.30":
			return Fall630.new()
		"6.31":
			return Fall631.new()
		"6.32":
			return Fall632.new()
		"6.33":
			return Fall633.new()
		"6.34":
			return Fall634.new()
		"6.35":
			return Fall635.new()
		"6.36":
			return Fall636.new()
		"6.37":
			return Fall637.new()
		"6.38":
			return Fall638.new()
		"6.39":
			return Fall639.new()
		"6.40":
			return Fall640.new()
		"6.41":
			return Fall641.new()
		"6.42":
			return Fall642.new()
		"6.43":
			return Fall643.new()
		"6.44":
			return Fall644.new()
		"6.45":
			return Fall645.new()
		"7.1":
			return Fall71.new()
		"7.2":
			return Fall72.new()
		"7.3":
			return Fall73.new()
		"7.4":
			return Fall74.new()
		"7.5":
			return Fall75.new()
		"7.7":
			return Fall77.new()
		"7.8":
			return Fall78.new()
		"7.9":
			return Fall79.new()
		"7.10":
			return Fall710.new()
		"7.6":
			return Fall76.new()
		"8.1":
			return Fall81.new()
		"8.2":
			return Fall82.new()
		"9.1":
			return Fall91.new()
		"9.2":
			return Fall92.new()
		"9.3":
			return Fall93.new()
		"9.4":
			return Fall94.new()
		"tag":
			return FallTages.new()
	return Fall1.new()


## Hauptmenü vor der leeren Werkstatt als Kulisse.
func _menu() -> void:
	_benches()
	_network()
	_lab_details()
	var cam := Camera3D.new()
	cam.position = Vector3(1.2, 1.7, -2.2)
	add_child(cam)
	cam.look_at(Vector3(-0.6, 1.0, 3.0))
	cam.current = true
	add_child(Hauptmenue.new())
	Verdichter.szene(self)
	# Startbildschirm nur beim ersten Menü nach dem Programmstart, nicht in Tests
	if mode == "" and not Splashscreen.gezeigt:
		add_child(Splashscreen.new())
	_add_runner()


func _add_runner() -> void:
	if mode != "":
		var r = load("res://tests/test_runner.gd").new()
		r.mode = mode
		add_child(r)


func _process(_d: float) -> void:
	# Wanduhr zeigt die Spielzeit
	if Game.fall and _hand_h:
		var t: float = Fall1.START_CLOCK + Game.fall.game_time
		_hand_m.rotation.z = -fmod(t / 3600.0, 1.0) * TAU
		_hand_h.rotation.z = -fmod(t / 43200.0, 1.0) * TAU


# ---------------------------------------------------------------- Raum

func _environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	# Leicht bewölkter Himmel hinter der Glasfront
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.42, 0.58, 0.78)
	sky_mat.sky_horizon_color = Color(0.8, 0.84, 0.88)
	sky_mat.ground_horizon_color = Color(0.7, 0.7, 0.7)
	sky_mat.ground_bottom_color = Color(0.35, 0.33, 0.3)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.fog_enabled = true
	env.fog_light_color = Color(0.78, 0.82, 0.86)
	env.fog_density = 0.004
	env.fog_sky_affect = 0.0
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.8, 0.8, 0.84)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 28, 0)
	sun.light_energy = 0.75
	sun.light_color = Color(1.0, 0.97, 0.9)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	# Die Sonne steht hinter dem Haus: nur die Außenkulisse (mit Schattenhülle des Ladens) wirft Schatten
	sun.shadow_caster_mask = Aussenbereich.EBENE
	add_child(sun)
	# Innen fällt die Sonne nur durch die Glasfront; die Deckenpanels tragen das Raumlicht
	for p in [Vector3(0, 2.75, -3.0), Vector3(-2.5, 2.75, 1.0), Vector3(2.5, 2.75, 1.0), Vector3(0, 2.75, 2.4)]:
		var o := OmniLight3D.new()
		o.position = p
		o.omni_range = 6.5
		o.light_energy = 0.9
		add_child(o)


func _room() -> void:
	var wall := Color(0.88, 0.88, 0.86)
	var floor_ := Build.solid(self, Vector3(10, 0.1, 9), Vector3(0, -0.05, -0.5), Color(0.6, 0.62, 0.64))
	floor_.get_child(0).material_override = Tex.mat("tiles", 0.6)
	# Teppich im Kundenbereich (später relevant für ESD-Aufladung)
	Build.box(self, Vector3(9.9, 0.01, 3.9), Vector3(0, 0.005, -3.0), Color(0.33, 0.24, 0.22))
	# Vorderwand ist die Schaufensterfront (Ladenfront)
	Build.solid(self, Vector3(10, 3, 0.1), Vector3(0, 1.5, 4.0), wall)
	# linke Wand mit Türöffnung zum Serverraum (z 2,95 … 3,85, Serverraum)
	Build.solid(self, Vector3(0.1, 3, 7.95), Vector3(-5.0, 1.5, -1.025), wall)
	Build.solid(self, Vector3(0.1, 3, 0.15), Vector3(-5.0, 1.5, 3.925), wall)
	Build.solid(self, Vector3(0.1, 3 - Serverraum.TUER_H, 0.9), Vector3(-5.0, (3 + Serverraum.TUER_H) / 2, 3.4), wall)
	add_child(Serverraum.new())
	Build.solid(self, Vector3(0.1, 3, 9), Vector3(5.0, 1.5, -0.5), wall)
	# Sockelleisten
	for s in [[Vector3(10, 0.08, 0.02), Vector3(0, 0.04, 3.94)], [Vector3(0.02, 0.08, 7.95), Vector3(-4.94, 0.04, -1.025)], [Vector3(0.02, 0.08, 9), Vector3(4.94, 0.04, -0.5)]]:
		Build.box(self, s[0], s[1], Color(0.3, 0.3, 0.32))
	# Rasterdecke mit LED-Panels
	Build.box_m(self, Vector3(10, 0.04, 9), Vector3(0, 3.02, -0.5), Tex.mat("ceiling", 0.625))
	for x in [-2.5, 0.0, 2.5]:
		for z in [-3.0, -0.6, 1.4, 2.9]:
			Build.box(self, Vector3(0.6, 0.012, 0.6), Vector3(x, 2.995, z), Color(0.97, 0.98, 1.0), 1.6)


func _partition() -> void:
	# Glaswand zwischen Kundenbereich und Werkstatt, Durchgang in der Mitte (x = -1 … 1)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.7, 0.85, 0.95, 0.18)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.1
	var frame := Color(0.55, 0.57, 0.6)
	for side in [-1, 1]:
		var cx: float = side * 3.0
		var sb := Build.solid(self, Vector3(4.0, 2.4, 0.03), Vector3(cx, 1.2, -1.0), frame)
		sb.get_child(0).material_override = glass
		Build.box(self, Vector3(4.0, 0.05, 0.06), Vector3(cx, 0.025, -1.0), frame)
		Build.box(self, Vector3(4.0, 0.05, 0.06), Vector3(cx, 2.4, -1.0), frame)
		Build.box(self, Vector3(0.06, 2.4, 0.06), Vector3(side * 1.0, 1.2, -1.0), frame)
		Build.box(self, Vector3(4.0, 0.12, 0.005), Vector3(cx, 1.3, -1.02), Color(0.3, 0.42, 0.58))
	Build.box(self, Vector3(10, 0.6, 0.06), Vector3(0, 2.7, -1.0), Color(0.85, 0.85, 0.83))
	Build.box(self, Vector3(2.0, 0.06, 0.06), Vector3(0, 2.4, -1.0), frame)
	var s := Build.label(self, "WERKSTATT · IT-Labor", Vector3(0, 2.7, -1.035), 72, Color(0.1, 0.25, 0.45), 0.0022)
	s.rotation_degrees.y = 180
	var s2 := Build.label(self, "Zutritt nur für Personal", Vector3(0, 2.55, -1.035), 40, Color(0.3, 0.3, 0.32), 0.0018)
	s2.rotation_degrees.y = 180
	var s3 := Build.label(self, "ESD-Schutzzone (EPA) – nur geerdet arbeiten", Vector3(0, 2.7, -0.965), 56, Color(0.15, 0.15, 0.15), 0.0018)
	s3.rotation_degrees.y = 0


func _counter() -> void:
	Build.solid(self, Vector3(4, COUNTER_TOP - 0.03, 0.6), Vector3(0, (COUNTER_TOP - 0.03) / 2, -3.0), Color(0.3, 0.42, 0.58))
	Build.box_m(self, Vector3(4.1, 0.03, 0.7), Vector3(0, COUNTER_TOP - 0.015, -3.0), Tex.mat("wood", 0.5))
	Build.label(self, "Annahme · Abholung", Vector3(0, 0.7, -2.69), 64, Color(1, 1, 1), 0.002)
	Game.surfaces.append([Rect2(-2.05, -3.35, 4.1, 0.7), COUNTER_TOP])
	# Ticket-PC und Etikettendrucker am Tresen (Optik)
	Build.box(self, Vector3(0.5, 0.3, 0.03), Vector3(-1.4, COUNTER_TOP + 0.32, -3.1), Color(0.08, 0.08, 0.09))
	Build.box(self, Vector3(0.46, 0.26, 0.005), Vector3(-1.4, COUNTER_TOP + 0.32, -3.082), Color(0.2, 0.45, 0.6), 0.6)
	var tl := Build.label(self, "Ticketsystem\nAnnahme #20261221-01", Vector3(-1.4, COUNTER_TOP + 0.32, -3.078), 32, Color(1, 1, 1), 0.0009)
	tl.rotation_degrees.y = 0
	Build.box(self, Vector3(0.05, 0.17, 0.05), Vector3(-1.4, COUNTER_TOP + 0.085, -3.14), Color(0.1, 0.1, 0.1))
	Build.box(self, Vector3(0.2, 0.012, 0.16), Vector3(-1.4, COUNTER_TOP + 0.006, -3.14), Color(0.1, 0.1, 0.1))
	Build.box(self, Vector3(0.44, 0.02, 0.14), Vector3(-1.4, COUNTER_TOP + 0.01, -2.85), Color(0.12, 0.12, 0.13))
	Build.box(self, Vector3(0.12, 0.1, 0.2), Vector3(-0.8, COUNTER_TOP + 0.05, -3.1), Color(0.9, 0.9, 0.88))
	var lp := Build.label(self, "Etikettendrucker", Vector3(-0.8, COUNTER_TOP + 0.06, -2.999), 24, Color(0.2, 0.2, 0.2), 0.0007)
	lp.rotation_degrees.y = 0
	# Regal „Abholung“ hinter dem Tresen
	for i in 3:
		Build.solid(self, Vector3(1.4, 0.03, 0.4), Vector3(3.6, 0.5 + i * 0.55, -1.3), Color(0.55, 0.57, 0.6))
	for i in 4:
		Build.box(self, Vector3(0.18, 0.38, 0.36), Vector3(3.15 + i * 0.3, 0.705, -1.3), Color(0.12, 0.12, 0.14))
		Build.box(self, Vector3(0.08, 0.05, 0.002), Vector3(3.15 + i * 0.3, 0.8, -1.52), Color(0.95, 0.9, 0.4))
	var ab := Build.label(self, "Fertig zur Abholung", Vector3(3.6, 1.85, -1.52), 48, Color(0.2, 0.2, 0.2), 0.0018)
	ab.rotation_degrees.y = 180


func _customer() -> void:
	var k: Dictionary = Game.fall.kunde()
	var c := Clickable.new()
	c.display_name = k["name"]
	c.position = Vector3(0.0, 0, -3.75)
	add_child(c)
	var mi := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.22
	cap.height = 1.2
	mi.mesh = cap
	mi.position.y = 0.95
	mi.material_override = Build.mat(k["farbe"])
	c.add_child(mi)
	var head := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.12
	sm.height = 0.24
	head.mesh = sm
	head.position.y = 1.66
	head.material_override = Build.mat(Color(0.9, 0.75, 0.62))
	c.add_child(head)
	Build.box(c, Vector3(0.12, 0.4, 0.14), Vector3(-0.09, 0.2, 0), Color(0.2, 0.2, 0.25))
	Build.box(c, Vector3(0.12, 0.4, 0.14), Vector3(0.09, 0.2, 0), Color(0.2, 0.2, 0.25))
	Build.collider(c, Vector3(0.6, 1.8, 0.4), Vector3(0, 0.9, 0))
	var name_l := Build.label(c, k.get("schild", k["name"] + " (Kunde)"), Vector3(0, 1.95, 0), 48, Color(1, 1, 1), 0.002)
	name_l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_l.outline_size = 8
	c.prompt_cb = func(_p): return "%s – [E] ansprechen" % k.get("schild", k["name"] + " (Kunde)")
	c.on_interact = func(_p): Game.fall.talk_customer()
	c.inspect_text = k["info"]


func _pc(fall: Fall1) -> void:
	var pc: OfficePC = fall.neuer_pc()
	pc.position = Vector3(0.55, COUNTER_TOP, -3.0)
	pc.rotation.y = PI
	add_child(pc)
	Game.pc = pc
	var ablage := TresenAblage.new()
	ablage.position = pc.position
	ablage.rotation.y = PI
	add_child(ablage)
	fall.tresen = ablage
	pc.post_started.connect(fall.on_post_start)
	pc.os_started.connect(fall.on_os_started)
	pc.powered_off.connect(fall.on_pc_off)
	var nic: Port = pc.port("rj45")
	nic.set_meta("net", "nic")
	nic.add_led(Vector3(-0.0055, 0.0085, 0.001), Color(0.3, 1.0, 0.3))


func _benches() -> void:
	for i in 3:
		var b := Workbench.new().setup(i + 1, MONITORS[i])
		b.position = Vector3(BENCH_X[i], 0, BENCH_Z)
		add_child(b)
		Game.benches.append(b)
		var esd := EsdArmband.new()
		esd.position = Vector3(0.8, Workbench.TOP, -0.15)
		b.add_child(esd)
		var kt := Kabeltester.new()
		kt.position = Vector3(0.78, Workbench.TOP, 0.18)
		b.add_child(kt)
		b.kabeltester = kt


func _network() -> void:
	var rack := ServerRack.new()
	rack.position = Vector3(-4.63, 0, 0.9)
	rack.rotation.y = -PI / 2
	add_child(rack)
	var net := Netzwerk.new()
	add_child(net)
	net.rack = rack
	for b in Game.benches:
		net.register_duct(b.duct)
	Game.net = net
	# Netzwerk-Laserdrucker neben dem Serverschrank (Vorderseite zeigt in den Raum)
	var dr := Drucker.new()
	dr.position = Vector3(-4.68, 0, 2.3)
	dr.rotation.y = -PI / 2
	add_child(dr)
	net.drucker = dr
	var sl := Build.label(self, "Serverschrank · Rack 01", Vector3(-4.94, 1.55, 0.9), 48, Color(0.2, 0.2, 0.25), 0.0018)
	sl.rotation_degrees.y = 90


func _lab_details() -> void:
	add_child(WerkstattPoster.new())
	add_child(AusbauRaum.new())   # gekaufter Werkstatt-Ausbau (WerkstattAusbau)
	# ESD-Zone: gelb-schwarze Bodenmarkierung vor den Werkbänken
	var x0 := -3.4
	var x1 := 3.4
	var z0 := 2.35
	for i in int((x1 - x0) / 0.2):
		Build.box(self, Vector3(0.1, 0.003, 0.06), Vector3(x0 + 0.05 + i * 0.2, 0.0015, z0), Color(0.95, 0.8, 0.1))
		Build.box(self, Vector3(0.1, 0.003, 0.06), Vector3(x0 + 0.15 + i * 0.2, 0.0015, z0), Color(0.08, 0.08, 0.08))
	for x in [x0, x1]:
		Build.box(self, Vector3(0.06, 0.003, 3.95 - z0), Vector3(x, 0.0015, (z0 + 3.95) / 2), Color(0.95, 0.8, 0.1))
	var epa := Build.label(self, "EPA · ESD-Schutzzone", Vector3(0, 0.004, z0 + 0.15), 64, Color(0.95, 0.8, 0.1), 0.002)
	epa.rotation_degrees.x = -90
	epa.rotation_degrees.z = 180
	# ESD-Prüfstation (Optik) neben dem Durchgang
	Build.box(self, Vector3(0.12, 0.2, 0.05), Vector3(1.25, 1.3, -0.95), Color(0.2, 0.3, 0.5))
	var et := Build.label(self, "ESD-Tester\nArmband/Schuhe", Vector3(1.25, 1.3, -0.924), 24, Color(1, 1, 1), 0.0008)
	et.rotation_degrees.y = 180
	# Whiteboard an der rechten Wand
	Build.box(self, Vector3(0.02, 1.0, 1.6), Vector3(4.94, 1.6, -0.2), Color(0.97, 0.97, 0.97))
	Build.box(self, Vector3(0.03, 0.03, 1.64), Vector3(4.93, 1.09, -0.2), Color(0.6, 0.6, 0.62))
	var heute := "%s (%s)" % [Game.fall.titel(), Game.fall.kunde()["name"]] if Game.fall else "Aufträge laut Auftragsbuch"
	var wb := Build.label(self, "HEUTE  21.12.\n- " + heute + "\n- 11:00 Abholung Drucker Fr. Sommer\n\nANNAHME-CHECKLISTE\n1. Fehlerbild erfragen  2. Daten/Sicherung?\n3. Zubehör notieren  4. Ticket anlegen\n\nNETZ:  VLAN 20 Werkstatt · 30 Gäste · 99 Mgmt\nFS01 10.20.0.10 · Drucker 10.20.0.20", Vector3(4.925, 1.62, -0.2), 40, Color(0.1, 0.2, 0.5), 0.0016)
	wb.rotation_degrees.y = -90
	# Wanduhr (zeigt Spielzeit)
	var clock := Node3D.new()
	clock.position = Vector3(4.93, 2.45, -0.2)
	clock.rotation_degrees.y = 90
	add_child(clock)
	Build.cylinder(clock, 0.16, 0.03, Vector3.ZERO, Color(0.95, 0.95, 0.95), true)
	Build.cylinder(clock, 0.17, 0.025, Vector3(0, 0, 0.004), Color(0.15, 0.15, 0.17), true)
	for i in 12:
		var tick := Node3D.new()
		tick.rotation.z = i * TAU / 12
		tick.position.z = -0.016
		clock.add_child(tick)
		Build.box(tick, Vector3(0.006, 0.02, 0.002), Vector3(0, 0.135, 0), Color(0.1, 0.1, 0.1))
	_hand_h = Node3D.new()
	_hand_h.position.z = -0.018
	clock.add_child(_hand_h)
	Build.box(_hand_h, Vector3(0.01, 0.08, 0.002), Vector3(0, 0.04, 0), Color(0.1, 0.1, 0.1))
	_hand_m = Node3D.new()
	_hand_m.position.z = -0.02
	clock.add_child(_hand_m)
	Build.box(_hand_m, Vector3(0.006, 0.12, 0.002), Vector3(0, 0.06, 0), Color(0.1, 0.1, 0.1))
	# Lagerregal mit beschrifteten Kisten
	for i in 4:
		Build.solid(self, Vector3(0.5, 0.03, 1.6), Vector3(4.7, 0.4 + i * 0.5, 1.4), Color(0.55, 0.57, 0.6))
	for p in [Vector3(4.47, 1.0, 0.62), Vector3(4.47, 1.0, 2.18)]:
		Build.box(self, Vector3(0.04, 2.0, 0.04), p, Color(0.3, 0.42, 0.58))
	var boxes := ["HDD/SSD", "RAM", "Netzteile", "Lüfter", "Kabel", "Mainboards", "Tastaturen", "Mäuse", "Adapter"]
	for i in boxes.size():
		var y := 0.53 + (i / 3) * 0.5
		var z := 0.9 + (i % 3) * 0.5
		Build.box(self, Vector3(0.38, 0.22, 0.42), Vector3(4.7, y, z), Color(0.3, 0.45, 0.65) if i % 2 == 0 else Color(0.75, 0.6, 0.4))
		var bl := Build.label(self, boxes[i], Vector3(4.505, y, z), 32, Color(1, 1, 1), 0.0011)
		bl.rotation_degrees.y = -90
		bl.outline_size = 6
	var lager := Build.label(self, "Ersatzteillager", Vector3(4.94, 2.3, 1.4), 56, Color(0.2, 0.2, 0.2), 0.0022)
	lager.rotation_degrees.y = -90
	# Feuerlöscher (CO2, für Elektronik) und Elektroschrott-Tonne
	Build.cylinder(self, 0.07, 0.5, Vector3(-4.85, 0.35, -0.8), Color(0.8, 0.1, 0.08))
	Build.cylinder(self, 0.03, 0.08, Vector3(-4.85, 0.64, -0.8), Color(0.1, 0.1, 0.1))
	var fl := Build.label(self, "CO2", Vector3(-4.78, 0.4, -0.8), 32, Color(1, 1, 1), 0.0008)
	fl.rotation_degrees.y = 90
	Build.cylinder(self, 0.25, 0.8, Vector3(3.75, 0.4, 2.8), Color(0.1, 0.35, 0.2))
	var wl := Build.label(self, "Elektroschrott\n(WEEE)", Vector3(3.75, 0.6, 2.54), 32, Color(1, 1, 1), 0.0012)
	wl.rotation_degrees.y = 180
	# Werkstatt-Tisch für Abholgeräte in der Mitte (Optik): Rollwagen
	var cart := Vector3(-2.7, 0, 1.0)   # frei vor dem Serverschrank: Server fährt auf Schienen heraus
	for h in [0.25, 0.85]:
		Build.solid(self, Vector3(0.6, 0.03, 0.45), cart + Vector3(0, h, 0), Color(0.5, 0.52, 0.55))
	for dx in [-0.28, 0.28]:
		for dz in [-0.2, 0.2]:
			Build.box(self, Vector3(0.025, 0.85, 0.025), cart + Vector3(dx, 0.45, dz), Color(0.3, 0.3, 0.32))
	Build.box(self, Vector3(0.45, 0.2, 0.35), cart + Vector3(0, 0.98, 0), Color(0.12, 0.12, 0.14))
	var cl := Build.label(self, "Eingang heute: Laptop (Fr. Sommer)", cart + Vector3(0, 1.1, -0.23), 24, Color(0.95, 0.9, 0.4), 0.0011)
	cl.rotation_degrees.y = 180


## Werkstatt-PC mit Shop am Stehpult rechts hinten (Vorderseite zeigt in den Raum, −X).
func _shop() -> void:
	var shop := WerkstattShop.new()
	shop.position = Vector3(4.68, 0, 3.3)
	shop.rotation.y = PI / 2
	add_child(shop)
	Game.shop = shop


func _cables() -> void:
	var pc: OfficePC = Game.pc
	# Kundenkabel: Schuko -> C13; die Fehler baut der Fall ein
	var pw: Cable = Cable.new().setup("power", Color(0.05, 0.05, 0.05), 1.8, 0.0045)
	add_child(pw)
	pw.add_plug("schuko", "Schuko-Stecker (Kundenkabel)", Color(0.08, 0.08, 0.08),
		Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.3, COUNTER_TOP, -3.2)))
	var c13 := pw.add_plug("c13", "Kaltgerätestecker C13 (Kundenkabel)", Color(0.08, 0.08, 0.08),
		Transform3D(Basis.IDENTITY, Vector3(0.55, COUNTER_TOP, -3.3)))
	Game.fall.fehler_einbauen(pc, c13)
	Game.cables["power"] = pw


func _player() -> void:
	var p := Player.new()
	p.position = Vector3(0, 0, -1.9)
	add_child(p)
	Game.player = p
