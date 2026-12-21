class_name Ladenfront
extends Node3D
## Schaufensterfront des Ladenlokals an der Vorderwand (z = -5) und die Einrichtung des Kundenbereichs
## (Warenregal, Ausstellungstisch, Wartebank, Pflanzen, Strahler). Koordinaten sind Weltkoordinaten
## (Knoten ohne Versatz): Glasfront von x = -5 … 5, Außenseite zeigt nach −Z, Ladentür bei x = -3,5.

const Z := -5.0
const BRUESTUNG := 0.35     ## Sandsteinsockel unter den Scheiben
const OBERKANTE := 2.45     ## Oberkante der Scheiben, darüber Blende mit Schriftzug
const TUER_X := -3.5
const TUER_B := 1.1

var _glas: StandardMaterial3D
var _rahmen := Color(0.18, 0.19, 0.21)   ## anthrazitfarbene Aluprofile


func _ready() -> void:
	_glas = StandardMaterial3D.new()
	_glas.albedo_color = Color(0.75, 0.85, 0.9, 0.12)
	_glas.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glas.roughness = 0.05
	_glas.metallic_specular = 0.9
	_front()
	_tuer()
	_blende()
	_warenregal()
	_ausstellung()
	_wartebereich()
	_strahler()


func _front() -> void:
	var stein := Tex.mat("sandstein", 0.9)
	# Wandstücke an den Ecken, Sockel und Blende (mit Kollision)
	Build.solid(self, Vector3(10, BRUESTUNG, 0.3), Vector3(0, BRUESTUNG / 2, Z - 0.05), Color.WHITE).get_child(0).material_override = stein
	Build.solid(self, Vector3(10, 3.05 - OBERKANTE, 0.3), Vector3(0, (OBERKANTE + 3.05) / 2, Z - 0.05), Color(0.88, 0.88, 0.86))
	for x in [-4.9, 4.9]:
		Build.solid(self, Vector3(0.2, 3.0, 0.3), Vector3(x, 1.5, Z - 0.05), Color(0.88, 0.88, 0.86))
	# Fensterbank innen
	Build.box(self, Vector3(9.6, 0.03, 0.32), Vector3(0, BRUESTUNG + 0.015, Z + 0.15), Color(0.9, 0.9, 0.88))
	# Scheiben zwischen Pfosten, Tür ausgespart
	var pfosten := [-4.8, -4.05, -2.95, -1.6, 0.0, 1.6, 3.2, 4.8]
	var h := OBERKANTE - BRUESTUNG
	for i in pfosten.size():
		var x: float = pfosten[i]
		Build.box(self, Vector3(0.07, h, 0.12), Vector3(x, BRUESTUNG + h / 2, Z), _rahmen)
		if i == pfosten.size() - 1:
			break
		var x2: float = pfosten[i + 1]
		if x2 <= TUER_X + 0.6 and x >= TUER_X - 0.6:
			continue   # Türöffnung
		var sb := Build.solid(self, Vector3(x2 - x, h, 0.02), Vector3((x + x2) / 2, BRUESTUNG + h / 2, Z), Color.WHITE)
		sb.get_child(0).material_override = _glas
	for y in [BRUESTUNG + 0.03, OBERKANTE - 0.03]:
		Build.box(self, Vector3(9.6, 0.06, 0.12), Vector3(0, y, Z), _rahmen)
	# Schriftzug als Folie auf der Scheibe (von außen lesbar)
	var f := Build.label(self, "NEUSTART-AKADEMIE", Vector3(1.6, 1.95, Z - 0.012), 110, Color(1, 1, 1, 0.8), 0.0022)
	f.rotation_degrees.y = 180
	f.double_sided = true
	var f2 := Build.label(self, "IT-Systemhaus · Reparatur · Netzwerk", Vector3(1.6, 1.72, Z - 0.012), 48, Color(1, 1, 1, 0.7), 0.0022)
	f2.rotation_degrees.y = 180
	# Folienband in Hausfarbe als Sichtschutz-Streifen
	Build.box(self, Vector3(6.4, 0.05, 0.004), Vector3(0.8, 1.55, Z - 0.012), Color(0.3, 0.42, 0.58))


func _tuer() -> void:
	# Glastür (Ganzglas mit Alu-Rahmen und Stangengriff), geschlossen
	var h := 2.3
	var tuer := Build.solid(self, Vector3(TUER_B, h, 0.04), Vector3(TUER_X, h / 2, Z), Color.WHITE)
	tuer.get_child(0).material_override = _glas
	for spec in [[Vector3(TUER_B, 0.08, 0.05), Vector3(0, -h / 2 + 0.04, 0)], [Vector3(TUER_B, 0.05, 0.05), Vector3(0, h / 2 - 0.025, 0)],
			[Vector3(0.05, h, 0.05), Vector3(-TUER_B / 2, 0, 0)], [Vector3(0.05, h, 0.05), Vector3(TUER_B / 2, 0, 0)]]:
		Build.box(tuer, spec[0], spec[1], _rahmen)
	for side in [-1, 1]:
		Build.cylinder(tuer, 0.015, 1.0, Vector3(0.42, 0, side * 0.06), Color(0.75, 0.76, 0.78))
	# Öffnungszeiten-Aufkleber, von außen lesbar
	var oz := Build.label(tuer, "Öffnungszeiten\nMo–Fr  9:00–18:00\nSa  10:00–14:00", Vector3(-0.15, 0.25, -0.025), 32, Color(1, 1, 1), 0.0012)
	oz.rotation_degrees.y = 180
	var zu := Build.label(tuer, "DRÜCKEN", Vector3(0.25, 0.0, 0.025), 28, Color(1, 1, 1, 0.8), 0.0012)
	zu.rotation_degrees.y = 0
	# Schmutzfangmatte innen
	Build.box(self, Vector3(1.3, 0.012, 0.9), Vector3(TUER_X, 0.006, Z + 0.6), Color(0.15, 0.15, 0.16))
	Build.box(self, Vector3(1.2, 0.013, 0.8), Vector3(TUER_X, 0.007, Z + 0.6), Color(0.22, 0.22, 0.24))


func _blende() -> void:
	# Leuchtschild innen über der Glasfront (wie zuvor an der Wand)
	Build.label(self, "NEUSTART-AKADEMIE  ·  IT-Systemhaus", Vector3(0.4, 2.78, Z + 0.11), 96, Color(0.1, 0.25, 0.45), 0.0022)
	Build.label(self, "Reparatur · Aufrüstung · Netzwerk · Vor-Ort-Service", Vector3(0.4, 2.6, Z + 0.11), 48, Color(0.3, 0.35, 0.4), 0.0018)
	# Jalousiekasten
	Build.box(self, Vector3(9.6, 0.1, 0.12), Vector3(0, OBERKANTE + 0.05, Z + 0.12), Color(0.8, 0.8, 0.78))


## Warenwand an der linken Wand (aus Spielersicht am Tresen rechts): Zubehör mit Preisschildern.
func _warenregal() -> void:
	var x := -4.93
	Build.box(self, Vector3(0.03, 2.0, 2.6), Vector3(x, 1.2, -2.75), Color(0.93, 0.93, 0.92))
	Build.box(self, Vector3(0.012, 0.3, 2.6), Vector3(x + 0.02, 2.3, -2.75), Color(0.3, 0.42, 0.58))
	var titel := Build.label(self, "ZUBEHÖR", Vector3(x + 0.03, 2.3, -2.75), 72, Color(1, 1, 1), 0.0022)
	titel.rotation_degrees.y = 90
	var waren := [
		["HDMI-Kabel 2 m", Color(0.15, 0.15, 0.17), "9,90 €"], ["USB-C-Ladekabel", Color(0.9, 0.9, 0.92), "12,90 €"],
		["Maus kabellos", Color(0.2, 0.22, 0.26), "19,90 €"], ["Tastatur DE", Color(0.12, 0.12, 0.14), "29,90 €"],
		["SSD 1 TB", Color(0.25, 0.4, 0.65), "69,00 €"], ["Netzwerkkabel 5 m", Color(0.35, 0.55, 0.85), "6,50 €"],
		["WLAN-Stick", Color(0.85, 0.85, 0.88), "14,90 €"], ["USB-Stick 64 GB", Color(0.75, 0.2, 0.2), "8,90 €"],
		["Headset", Color(0.18, 0.18, 0.2), "39,00 €"],
	]
	for row in 3:
		var y := 0.55 + row * 0.55
		Build.solid(self, Vector3(0.32, 0.025, 2.5), Vector3(x + 0.17, y, -2.75), Color(0.85, 0.85, 0.84))
		Build.box(self, Vector3(0.005, 0.04, 2.5), Vector3(x + 0.33, y - 0.005, -2.75), Color(0.3, 0.42, 0.58))
		for col in 3:
			var w = waren[row * 3 + col]
			var z := -3.6 + col * 0.85
			for k in 3:
				Build.box(self, Vector3(0.2, 0.26, 0.16), Vector3(x + 0.14, y + 0.145, z - 0.2 + k * 0.2), w[1])
				Build.box(self, Vector3(0.002, 0.08, 0.12), Vector3(x + 0.241, y + 0.18, z - 0.2 + k * 0.2), Color(0.95, 0.95, 0.95))
			var pl := Build.label(self, "%s\n%s" % [w[0], w[2]], Vector3(x + 0.34, y - 0.005, z), 20, Color(1, 1, 1), 0.0009)
			pl.rotation_degrees.y = 90


## Ausstellungstisch mit zwei aufgeklappten Notebooks und Preisaufsteller.
func _ausstellung() -> void:
	var p := Vector3(3.4, 0, -4.1)
	Build.solid(self, Vector3(1.4, 0.04, 0.75), p + Vector3(0, 0.88, 0), Color(0.95, 0.95, 0.94))
	Build.box(self, Vector3(1.3, 0.86, 0.6), p + Vector3(0, 0.43, 0), Color(0.3, 0.42, 0.58))
	for i in 2:
		var nb := Node3D.new()
		nb.position = p + Vector3(-0.35 + i * 0.7, 0.9, 0)
		nb.rotation_degrees.y = 180 + (12 if i == 0 else -12)
		add_child(nb)
		Build.box(nb, Vector3(0.34, 0.018, 0.23), Vector3(0, 0.009, 0), Color(0.6, 0.62, 0.65))
		Build.box(nb, Vector3(0.28, 0.003, 0.1), Vector3(0, 0.019, 0.05), Color(0.2, 0.2, 0.22))
		var deckel := Node3D.new()
		deckel.position = Vector3(0, 0.018, -0.115)
		deckel.rotation_degrees.x = 15
		nb.add_child(deckel)
		Build.box(deckel, Vector3(0.34, 0.23, 0.008), Vector3(0, 0.115, 0), Color(0.6, 0.62, 0.65))
		Build.box(deckel, Vector3(0.31, 0.19, 0.002), Vector3(0, 0.12, 0.005), Color(0.25, 0.5, 0.75) if i == 0 else Color(0.35, 0.6, 0.45), 0.8)
		var pa := Build.label(nb, ["Kronwerk Book 14\n599,00 €", "Kronwerk Book 15 Pro\n849,00 €"][i], Vector3(0, 0.05, 0.16), 24, Color(0.1, 0.1, 0.12), 0.0009)
		pa.rotation_degrees.x = -60
		pa.rotation_degrees.y = 0
	var s := Build.label(self, "Neu- und Gebrauchtgeräte · mit Einrichtung", p + Vector3(0, 0.55, 0.305), 32, Color(1, 1, 1), 0.0012)
	s.rotation_degrees.y = 0


## Wartebank mit Pflanzen und Preisliste an der rechten Wand.
func _wartebereich() -> void:
	# Pflanzen in den Ecken an der Glasfront
	for p in [Vector3(-4.55, 0, -4.55), Vector3(4.55, 0, -4.55), Vector3(-4.55, 0, -1.45)]:
		_pflanze(p)
	# Preisliste an der rechten Wand
	Build.box(self, Vector3(0.02, 0.9, 0.65), Vector3(4.94, 1.55, -2.4), Color(0.97, 0.97, 0.96))
	Build.box(self, Vector3(0.021, 0.12, 0.65), Vector3(4.94, 1.94, -2.4), Color(0.3, 0.42, 0.58))
	var pl := Build.label(self, "SERVICEPREISE", Vector3(4.928, 1.94, -2.4), 40, Color(1, 1, 1), 0.0014)
	pl.rotation_degrees.y = -90
	var pt := Build.label(self, "Fehlerdiagnose        29,00 €\nArbeitszeit je 15 min   19,00 €\nDatensicherung        ab 39,00 €\nWindows-Neuinstallation  79,00 €\nNetzwerk vor Ort  nach Aufwand", Vector3(4.928, 1.55, -2.4), 22, Color(0.15, 0.15, 0.18), 0.0011)
	pt.rotation_degrees.y = -90
	# Wartebank
	var b := Vector3(4.6, 0, -3.0)
	Build.solid(self, Vector3(0.45, 0.05, 1.2), b + Vector3(0, 0.45, 0), Color(0.62, 0.45, 0.3)).get_child(0).material_override = Tex.mat("wood", 0.5)
	for dz in [-0.5, 0.5]:
		Build.box(self, Vector3(0.4, 0.43, 0.04), b + Vector3(0, 0.215, dz), Color(0.18, 0.19, 0.21))


func _pflanze(p: Vector3) -> void:
	Build.cylinder(self, 0.18, 0.45, p + Vector3(0, 0.225, 0), Color(0.85, 0.84, 0.8))
	Build.cylinder(self, 0.17, 0.02, p + Vector3(0, 0.44, 0), Color(0.25, 0.18, 0.12))
	var rng := RandomNumberGenerator.new()
	rng.seed = int(p.x * 10 + p.z)
	for i in 9:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = rng.randf_range(0.12, 0.2)
		sm.height = sm.radius * 2.4
		sm.radial_segments = 8
		sm.rings = 4
		mi.mesh = sm
		mi.material_override = Build.mat(Color(0.2, 0.45, 0.22) * rng.randf_range(0.8, 1.2))
		mi.position = p + Vector3(rng.randf_range(-0.14, 0.14), 0.7 + i * 0.07, rng.randf_range(-0.14, 0.14))
		add_child(mi)


## Deckenstrahler über dem Kundenbereich (Optik, Licht kommt aus den Deckenpanels).
func _strahler() -> void:
	for x in [-3.6, -1.2, 1.2, 3.6]:
		Build.box(self, Vector3(0.04, 0.02, 2.4), Vector3(x, 2.99, -3.6), Color(0.15, 0.15, 0.17))
		for dz in [-0.8, 0.0, 0.8]:
			var s := Build.cylinder(self, 0.04, 0.12, Vector3(x, 2.92, -3.6 + dz), Color(0.15, 0.15, 0.17))
			s.rotation_degrees.x = -20
			Build.cylinder(self, 0.03, 0.005, Vector3(x, 2.86, -3.6 + dz - 0.02), Color(1, 0.95, 0.85)).material_override = Build.mat(Color(1, 0.95, 0.85), 2.0)
