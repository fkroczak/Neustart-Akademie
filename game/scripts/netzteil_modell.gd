class_name NetzteilModell
extends Node3D
## Modulares ATX-Netzteil (PS/2-Format 150 × 86 × 160 mm) als sichtbares Bauteil: Blechgehäuse mit gefasten Kanten,
## 120-mm-Lüfter hinter Drahtgitter, Wabengitter, C14-Buchse und Wippschalter hinten, Anschlussfeld für die
## modularen Kabel vorn, Typenschild an der Seite. Nur Optik; Zustand und Handgriffe liegen in Netzteil.
## Koordinaten: Ursprung = Gehäusemitte, Rückseite (Gehäuseöffnung des PCs) +Z, Anschlussfeld −Z, Lüfter −Y,
## Typenschild +X (Glasseite). Lochbild hinten nach ATX12V Design Guide: 138 × 64/74 mm, vierte Schraube versetzt.

const G := Vector3(0.15, 0.086, 0.16)
## Schraubenlöcher an der Rückseite (x, y) zur Gehäusemitte
const LOECHER := [Vector2(-0.069, 0.037), Vector2(0.069, 0.037), Vector2(-0.069, -0.027), Vector2(0.045, -0.037)]
## Buchsen im Anschlussfeld: Name -> Mitte (x, y); Bauform und Aufschrift in _buchse()
const BUCHSEN := {"atx": Vector2(-0.036, 0.024), "eps": Vector2(0.028, 0.024), "eps2": Vector2(0.056, 0.024),
	"gpu": Vector2(-0.05, -0.012), "sata_hdd": Vector2(-0.014, -0.012), "sata_ssd": Vector2(0.012, -0.012), "molex": Vector2(0.046, -0.012)}
const BLECH := Color(0.115, 0.118, 0.125)


## alt = gealtertes Gerät (Staub im Gitter, vergilbtes Typenschild), kabel = zusammengelegtes Kabelbündel daneben.
static func neu(alt: bool, kabel := false) -> NetzteilModell:
	var m := NetzteilModell.new()
	m._baue(alt)
	if kabel:
		m._kabelbuendel()
	MeshBau.verschmelzen(m)
	return m


func _baue(alt: bool) -> void:
	# Gehäuse: gefaste Blechhaube, Trennfuge zwischen Haube und Wanne
	var a := G.x * 500.0
	var b := G.y * 500.0
	var f := 1.6
	var um := PackedVector2Array([Vector2(-a + f, -b), Vector2(a - f, -b), Vector2(a, -b + f), Vector2(a, b - f),
		Vector2(a - f, b), Vector2(-a + f, b), Vector2(-a, b - f), Vector2(-a, -b + f)])
	var lack := StandardMaterial3D.new()
	lack.albedo_color = BLECH
	lack.roughness = 0.55
	lack.metallic = 0.35
	Steckerform.prisma(self, um, -G.z / 2, G.z / 2, lack)
	for s in [-1.0, 1.0]:
		Build.box(self, Vector3(0.0004, 0.0008, G.z - 0.004), Vector3(s * G.x / 2, -0.034, 0), Color(0.03, 0.03, 0.03))
		for z in [-0.068, 0.068]:
			var k := Build.cylinder(self, 0.0028, 0.0008, Vector3(s * (G.x / 2 + 0.0002), -0.0385, z), Color(0.3, 0.3, 0.32))
			k.rotation_degrees.z = 90
	_rueckseite()
	_luefter(alt)
	for n in BUCHSEN:
		_buchse(n)
	# Typenschild (Glasseite) und Warnhinweis
	var schild := Color(0.8, 0.77, 0.66) if alt else Color(0.88, 0.88, 0.86)
	Build.box(self, Vector3(0.0004, 0.06, 0.118), Vector3(G.x / 2 + 0.0002, 0.004, 0.0), schild)
	_schrift("KRONWERK  FOCUS 750 W", Vector3(0, 0.026, 0), 30)
	_schrift("80 PLUS Gold · ATX 3.1 · voll modular", Vector3(0, 0.0165, 0), 18)
	_schrift("Eingang 200-240 V~  6 A  50/60 Hz", Vector3(0, 0.009, 0), 17)
	_schrift("+12 V  62 A  |  +5 V  20 A  |  +3,3 V  20 A", Vector3(0, 0.0005, 0), 17)
	_schrift("-12 V  0,3 A  |  +5 Vsb  3 A  |  max. 750 W", Vector3(0, -0.0065, 0), 17)
	Build.box(self, Vector3(0.0005, 0.011, 0.112), Vector3(G.x / 2 + 0.0003, -0.0175, 0), Color(0.95, 0.75, 0.08))
	_schrift("ACHTUNG: Nicht öffnen – Lebensgefahr durch Restspannung", Vector3(0, -0.0175, 0), 14)


func _schrift(t: String, p: Vector3, gr: int) -> void:
	var l := Build.label(self, t, Vector3(G.x / 2 + 0.0009, p.y, p.z), gr, Color(0.08, 0.08, 0.09), 0.00022)
	l.rotation_degrees.y = 90


## Rückseite: Wabengitter, C14-Einbaubuchse mit drei Stiften, Wippschalter, vier Gewindelöcher.
func _rueckseite() -> void:
	var z := G.z / 2
	PcOptik.waben(self, Vector3(-0.026, 0.0, z + 0.0003), Vector2(0.07, 0.058), 0.0032)
	Build.box(self, Vector3(0.032, 0.026, 0.001), Vector3(0.044, 0, z + 0.0004), Color(0.05, 0.05, 0.05))
	Build.box(self, Vector3(0.026, 0.019, 0.001), Vector3(0.044, 0, z + 0.0006), Color(0.015, 0.015, 0.015))
	for i in 3:
		Build.box(self, Vector3(0.002, 0.004, 0.0015), Vector3(0.037 + i * 0.007, 0.004 if i == 1 else -0.002, z + 0.0008), Color(0.75, 0.75, 0.72))
	Build.box(self, Vector3(0.013, 0.021, 0.0025), Vector3(0.017, 0, z + 0.0008), Color(0.04, 0.04, 0.04))
	for p in LOECHER:
		Build.cylinder(self, 0.0019, 0.0006, Vector3(p.x, p.y, z + 0.0002), Color(0.01, 0.01, 0.01), true)


## 120-mm-Lüfter unten: versenkte Öffnung, Rotor, Drahtgitter aus vier Ringen und Streben.
func _luefter(alt: bool) -> void:
	var y := -G.y / 2
	var runter := Basis(Vector3.RIGHT, PI / 2)   # lokale Z-Achse zeigt nach unten
	Build.cylinder(self, 0.063, 0.0006, Vector3(0, y - 0.0002, 0), Color(0.012, 0.012, 0.014))
	PcOptik.rotor(self, Vector3(0, y - 0.0006, 0), runter, 0.055, 9, Color(0.2, 0.2, 0.22), 0.05)
	var draht := StandardMaterial3D.new()
	draht.albedo_color = Color(0.1, 0.1, 0.11)
	draht.metallic = 0.6
	draht.roughness = 0.35
	for r in [0.014, 0.027, 0.04, 0.052, 0.064]:
		var t := TorusMesh.new()
		t.inner_radius = r - 0.0008
		t.outer_radius = r + 0.0008
		t.rings = 48
		t.ring_segments = 6
		var mi := MeshInstance3D.new()
		mi.mesh = t
		mi.material_override = draht
		mi.position = Vector3(0, y - 0.0045, 0)
		add_child(mi)
	for i in 2:
		var s := Build.box_m(self, Vector3(0.136, 0.0014, 0.0016), Vector3(0, y - 0.0052, 0), draht)
		s.rotation_degrees.y = 45 + i * 90
	if alt:
		for i in 14:
			var w := i * 2.4
			var st := Build.box(self, Vector3(0.007, 0.0012, 0.003), Vector3(cos(w), 0, sin(w)) * (0.018 + 0.003 * i) + Vector3(0, y - 0.0052, 0), Color(0.42, 0.4, 0.37))
			st.rotation.y = -w * 1.3


## Buchse im Anschlussfeld: Rahmen, dunkle Pinkammern im Raster, Aufschrift darüber.
func _buchse(n: String) -> void:
	var raster := {"atx": [12, 2, 0.0042, "M/B 24-PIN"], "eps": [4, 2, 0.0042, "CPU"], "eps2": [4, 2, 0.0042, "CPU"],
		"gpu": [6, 2, 0.003, "12V-2x6"], "sata_hdd": [3, 2, 0.0042, "SATA"], "sata_ssd": [3, 2, 0.0042, "SATA"], "molex": [3, 2, 0.0042, "PERIF"]}
	var r: Array = raster[n]
	var p: Vector2 = BUCHSEN[n]
	var z := -G.z / 2
	var w: float = r[0] * r[2] + 0.003
	var h: float = r[1] * r[2] + 0.003
	Build.box(self, Vector3(w, h, 0.003), Vector3(p.x, p.y, z - 0.0012), Color(0.05, 0.05, 0.055))
	for c in int(r[0]):
		for q in int(r[1]):
			var m := Vector3(p.x + (c - (r[0] - 1) / 2.0) * r[2], p.y + (q - (r[1] - 1) / 2.0) * r[2], z - 0.0028)
			Build.box(self, Vector3(r[2] * 0.68, r[2] * 0.68, 0.0004), m, Color(0.008, 0.008, 0.008))
			Build.box(self, Vector3(r[2] * 0.22, r[2] * 0.22, 0.0006), m, Color(0.7, 0.6, 0.35))
	var l := Build.label(self, r[3], Vector3(p.x, p.y + h / 2 + 0.0035, z - 0.0006), 14, Color(0.85, 0.85, 0.85), 0.0002)
	l.rotation_degrees.y = 180


## Zusammengelegte Kabel des Netzteils mit Klettband (neben dem Anschlussfeld).
func _kabelbuendel() -> void:
	for i in 5:
		var t := TorusMesh.new()
		t.inner_radius = 0.028 + 0.002 * (i % 3)
		t.outer_radius = t.inner_radius + 0.0075
		var mi := MeshInstance3D.new()
		mi.mesh = t
		mi.material_override = Build.mat([NetzteilKabel.SCHWARZ, NetzteilKabel.GELB, NetzteilKabel.SCHWARZ, NetzteilKabel.ROT, NetzteilKabel.SCHWARZ][i])
		mi.position = Vector3(0.002 * i, G.y / 2 - 0.004 - i * 0.0055, -G.z / 2 - 0.055)
		mi.scale = Vector3(1.5, 1, 1)
		add_child(mi)
	Build.box(self, Vector3(0.014, 0.032, 0.018), Vector3(0.0, G.y / 2 - 0.015, -G.z / 2 - 0.087), Color(0.1, 0.1, 0.11))
