class_name PcDetails
## Technisch genaue Kleinteile des Gaming-PC, je Bauteil zu einem Mesh zusammengefasst (MeshBau): bestücktes
## Mainboard mit Leiterbild, Grafikkarte, RAM-Riegel, Gehäusefront, Deckel und Rückseite. Nur Optik, keine Logik.
## Maße nach Norm bzw. üblicher Bestückung: PCIe-x16-Slot 89 mm, x1 25 mm, Stiftleisten im 2,54-mm-Raster,
## Polymer-Elkos 6 mm, LQFP-128 14 × 14 mm, SOIC-8 5 × 4 mm, Bohrungen im ATX-Raster (MainboardTausch.BOHRUNGEN).
## Koordinaten: Innenraum des GamingPC (Mainboard in der YZ-Ebene bei x = ix, Bestückung zeigt nach +X) bzw. lokal
## zum genannten Knoten.

const LACK := Color(0.075, 0.1, 0.09)          ## Lötstopplack
const BAHN := Color(0.115, 0.15, 0.13)         ## Leiterbahn unter dem Lack
const DRUCK := Color(0.62, 0.65, 0.63)         ## Bestückungsdruck
const GOLD := Color(0.83, 0.66, 0.27)
const PLASTIK := Color(0.045, 0.045, 0.05)
const CHIP := Color(0.065, 0.065, 0.07)
const ZINN := Color(0.68, 0.69, 0.71)
const KUEHLER := Color(0.2, 0.21, 0.23)

## Mitte des oberen PCIe-x16-Slots (y, z): Kontaktleiste beginnt gut 45 mm hinter dem Slotblech
const X16_Z := 0.125
const X16_Y := 0.2478
const X16_LAENGE := 0.089

static var _leiterbild: ImageTexture
static var _lochblech: ImageTexture


# ---------------------------------------------------------------- Mainboard

## Leiterbild, Aufdruck und alle fest verlöteten Kleinteile; `w` ist der Knoten, der beim Boardtausch mitwandert.
static func mainboard(w: Node3D, ix: float) -> void:
	var x0 := ix + 0.0015
	# Bestückungsseite als eigene Fläche mit Textur (u entlang −Z, v von oben nach unten)
	var flaeche := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.3, 0.3)
	flaeche.mesh = q
	var m := StandardMaterial3D.new()
	m.albedo_texture = leiterbild()
	m.roughness = 0.5
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	flaeche.material_override = m
	flaeche.rotation_degrees.y = 90
	flaeche.position = Vector3(x0 + 0.0001, 0.3, 0.07)
	w.add_child(flaeche)

	if MeshBau.vorhanden(w, "Bestueckung") == null:
		_bestueckung(w, x0)
	var vl := Build.label(w, "VALTOR", Vector3(x0 + 0.0346, 0.38, 0.2105), 30, Color(0.8, 0.8, 0.82), 0.00036)
	vl.rotation_degrees = Vector3(0, 90, 90)
	var cl := Build.label(w, "B650", Vector3(x0 + 0.0081, 0.18, 0.03), 24, Color(0.75, 0.76, 0.8), 0.0003)
	cl.rotation_degrees.y = 90


## Alle Kleinteile des Mainboards als ein Mesh.
static func _bestueckung(w: Node3D, x0: float) -> void:
	var b := MeshBau.new()
	# Bauteil auf dem Board: Mitte (y, z), Maße (y, z), Höhe
	var teil := func(y: float, z: float, gy: float, gz: float, h: float, f: Color, metall := false) -> void:
		b.quader(Vector3(x0 + h / 2, y, z), Vector3(h, gy, gz), f, metall)
	_spannungswandler(b, x0)
	_slots(b, x0)
	# Polymer-Elkos: Sockelausgang, EPS-Eingang, ATX-Eingang, Slots; Audio-Elkos goldfarben
	for p in [[0.325, 0.05], [0.337, 0.05], [0.349, 0.05], [0.361, 0.05], [0.373, 0.05], [0.385, 0.05],
			[0.383, 0.163], [0.383, 0.171], [0.383, 0.179], [0.34, -0.06], [0.35, -0.06], [0.36, -0.06],
			[0.235, 0.012], [0.235, 0.004], [0.225, 0.055], [0.268, -0.02], [0.268, -0.028]]:
		_elko(b, Vector3(x0, p[0], p[1]), 0.003, 0.0075, ZINN, Color(0.2, 0.16, 0.32))
	for i in 5:
		_elko(b, Vector3(x0, 0.1585, 0.158 + i * 0.0078), 0.0031, 0.0095, Color(0.72, 0.56, 0.24), Color(0.12, 0.1, 0.06))
	# Chips: Super-I/O, Audio-Codec, LAN-Controller, UEFI-Flash, PWM-Controller, Taktgeber, USB-Hub
	_chip(b, x0, 0.222, -0.03, 0.014, 0.014, 16)
	_chip(b, x0, 0.1595, 0.142, 0.007, 0.007, 9)
	_chip(b, x0, 0.322, 0.178, 0.007, 0.007, 0)
	_chip(b, x0, 0.176, -0.018, 0.005, 0.004, 0)
	for i in 4:
		for s in [-1.0, 1.0]:
			teil.call(0.176 + s * 0.0031, -0.0199 + i * 0.00127, 0.0012, 0.0004, 0.0005, ZINN, true)
	_chip(b, x0, 0.362, 0.163, 0.006, 0.006, 0)
	_chip(b, x0, 0.285, -0.022, 0.005, 0.005, 0)
	_chip(b, x0, 0.196, -0.018, 0.006, 0.006, 0)
	# Quarze (Metallgehäuse)
	for p in [[0.2, 0.066], [0.309, 0.178], [0.222, -0.012]]:
		teil.call(p[0], p[1], 0.0032, 0.0025, 0.0009, ZINN, true)
	# Stiftleisten: Lüfter (4-polig), Audio, RGB, USB 2.0 am unteren und oberen Rand
	_stiftleiste(b, x0, 0.4325, 0.03, 1, 4, true)
	_stiftleiste(b, x0, 0.4325, 0.012, 1, 4, true)
	_stiftleiste(b, x0, 0.1545, 0.12, 2, 5, false)
	_stiftleiste(b, x0, 0.1535, 0.098, 1, 4, false)
	_stiftleiste(b, x0, 0.1535, 0.08, 1, 4, true)
	_stiftleiste(b, x0, 0.1545, 0.0, 2, 5, false)
	_stiftleiste(b, x0, 0.1545, -0.02, 2, 5, false)
	_huehnerfutter(b, x0)
	# Chipsatz-Kühler: drei gestufte Platten mit Nuten
	teil.call(0.18, 0.03, 0.04, 0.045, 0.006, KUEHLER)
	for i in 3:
		teil.call(0.167 + i * 0.013, 0.03, 0.0115, 0.043, 0.0078, KUEHLER.lightened(0.05 * i), true)
	# I/O-Abdeckung über den Anschlüssen, zur Boardmitte abgeschrägt
	b.profil(PackedVector2Array([Vector2(x0, 0.188), Vector2(x0 + 0.026, 0.194), Vector2(x0 + 0.034, 0.2), Vector2(x0 + 0.034, 0.2205), Vector2(x0, 0.2205)]),
		1, 0.29, 0.43, Color(0.085, 0.087, 0.095))
	for i in 4:
		b.quader(Vector3(x0 + 0.0343, 0.312 + i * 0.006, 0.2105), Vector3(0.0006, 0.0022, 0.016), Color(0.35, 0.36, 0.39), true)
	b.fertig(w, "Bestueckung")


## Schrauben in den neun ATX-Bohrungen (im Auftrag 2.12 ersetzt durch lösbare Schrauben).
static func boardschrauben(w: Node3D, ix: float) -> MeshInstance3D:
	var fertig := MeshBau.vorhanden(w, "Boardschrauben")
	if fertig:
		return fertig
	var b := MeshBau.new()
	for p in MainboardTausch.BOHRUNGEN:
		b.schraube(Vector3(ix + 0.0017, p.x, p.y), 0, 1.0, 0.0032)
	return b.fertig(w, "Boardschrauben")


## Spulen und gerippte Kühlkörper links und über dem Sockel.
static func _spannungswandler(b: MeshBau, x0: float) -> void:
	var spule := Color(0.24, 0.24, 0.26)
	for i in 7:
		_spule(b, Vector3(x0 + 0.003, 0.318 + i * 0.012, 0.124), spule)
	for i in 6:
		_spule(b, Vector3(x0 + 0.003, 0.392, 0.068 + i * 0.012), spule)
	# linker Kühlkörper: Sockel, Rippen, abgeschrägte Deckplatte
	b.quader(Vector3(x0 + 0.004, 0.355, 0.142), Vector3(0.008, 0.1, 0.018), KUEHLER)
	for i in 16:
		b.quader(Vector3(x0 + 0.012, 0.3075 + i * 0.00633, 0.142), Vector3(0.012, 0.0032, 0.018), KUEHLER.lightened(0.08), true)
	b.profil(PackedVector2Array([Vector2(x0 + 0.017, 0.133), Vector2(x0 + 0.0205, 0.137), Vector2(x0 + 0.0205, 0.147), Vector2(x0 + 0.017, 0.151)]),
		1, 0.325, 0.385, KUEHLER.darkened(0.25), true)
	# oberer Kühlkörper
	b.quader(Vector3(x0 + 0.0035, 0.405, 0.1), Vector3(0.007, 0.016, 0.07), KUEHLER)
	for i in 13:
		b.quader(Vector3(x0 + 0.0115, 0.405, 0.0675 + i * 0.00542), Vector3(0.011, 0.016, 0.0028), KUEHLER.lightened(0.08), true)
	# Heatpipe zwischen beiden Kühlkörpern
	b.zylinder(Vector3(x0 + 0.005, 0.4, 0.138), 2, 0.0025, 0.012, PcOptik.KUPFER, true)


static func _spule(b: MeshBau, p: Vector3, f: Color) -> void:
	b.quader(p, Vector3(0.006, 0.0088, 0.0088), f)
	b.quader(p + Vector3(0.0031, 0, 0), Vector3(0.0003, 0.0062, 0.0062), f.lightened(0.12))
	for s in [-1.0, 1.0]:
		b.quader(p + Vector3(-0.0022, s * 0.0046, 0), Vector3(0.0012, 0.0006, 0.004), ZINN, true)


## PCIe-Steckplätze: oben x16 mit Stahlmantel und Halteklammer, darunter ein x16-langer mit vier Lanes.
static func _slots(b: MeshBau, x0: float) -> void:
	for s in [[X16_Y, true], [X16_Y - 2.0 * GamingPC.SLOT, false]]:
		var y: float = s[0]
		var h := 0.0112
		for r in [-1.0, 1.0]:   # Seitenwände, dazwischen der offene Schlitz
			b.quader(Vector3(x0 + h / 2, y + r * 0.0025, X16_Z), Vector3(h, 0.002, X16_LAENGE), PLASTIK)
			if s[1]:
				b.quader(Vector3(x0 + h / 2 + 0.0002, y + r * 0.0038, X16_Z), Vector3(h, 0.0006, X16_LAENGE + 0.001), ZINN, true)
			for i in 3:
				var zl: float = X16_Z - 0.03 + i * 0.03
				if s[1]:
					b.quader(Vector3(x0 + 0.0006, y + r * 0.0052, zl), Vector3(0.0012, 0.0024, 0.004), ZINN, true)
			b.quader(Vector3(x0 + h * 0.6, y + r * 0.0014, X16_Z), Vector3(h * 0.5, 0.0003, X16_LAENGE - 0.006), GOLD, true)
		b.quader(Vector3(x0 + 0.001, y, X16_Z), Vector3(0.002, 0.003, X16_LAENGE), PLASTIK)
		b.quader(Vector3(x0 + h / 2, y, X16_Z + 0.0325), Vector3(h, 0.003, 0.0018), PLASTIK)   # Kodiersteg
		for e in [-1.0, 1.0]:
			b.quader(Vector3(x0 + h / 2, y, X16_Z + e * X16_LAENGE / 2), Vector3(h, 0.007, 0.0015), PLASTIK)
		# Halteklammer am vorderen Slotende
		b.quader(Vector3(x0 + 0.007, y, X16_Z - X16_LAENGE / 2 - 0.004), Vector3(0.014, 0.006, 0.005), Color(0.16, 0.16, 0.17))
		# Koppelkondensatoren der Lanes neben dem Slot
		for i in 24:
			b.quader(Vector3(x0 + 0.0003, y - 0.0085, X16_Z - 0.034 + i * 0.0026), Vector3(0.0006, 0.0011, 0.0006), Color(0.5, 0.42, 0.33))


static func _elko(b: MeshBau, p: Vector3, r: float, h: float, becher: Color, marke: Color) -> void:
	b.quader(p + Vector3(0.0005, 0, 0), Vector3(0.001, r * 2.15, r * 2.15), PLASTIK)
	b.zylinder(p + Vector3(h / 2 + 0.0005, 0, 0), 0, r, h, becher, true, 14)
	# Polaritätsmarke auf der Kappe
	b.quader(p + Vector3(h + 0.00055, r * 0.5, 0), Vector3(0.0002, r * 0.7, r * 1.35), marke)


## Chip mit Pin-1-Punkt; `pins` je Seite als Beinchen (0 = beinloses Gehäuse).
static func _chip(b: MeshBau, x0: float, y: float, z: float, gy: float, gz: float, pins: int) -> void:
	b.quader(Vector3(x0 + 0.0007, y, z), Vector3(0.0012, gy, gz), CHIP)
	b.zylinder(Vector3(x0 + 0.00132, y + gy * 0.36, z + gz * 0.36), 0, 0.0005, 0.0001, Color(0.25, 0.25, 0.26), false, 8)
	for i in pins:
		var t := (i + 0.5) / pins - 0.5
		for s in [-1.0, 1.0]:
			b.quader(Vector3(x0 + 0.0003, y + s * (gy / 2 + 0.0005), z + t * gz * 0.94), Vector3(0.0003, 0.001, gz / pins * 0.45), ZINN, true)
			b.quader(Vector3(x0 + 0.0003, y + t * gy * 0.94, z + s * (gz / 2 + 0.0005)), Vector3(0.0003, gy / pins * 0.45, 0.001), ZINN, true)


## Stiftleiste im 2,54-mm-Raster; `luefter` = 4-poliger Lüfteranschluss mit Führungszunge.
static func _stiftleiste(b: MeshBau, x0: float, y: float, z: float, reihen: int, spalten: int, luefter: bool) -> void:
	var p := 0.00254
	b.quader(Vector3(x0 + 0.00125, y, z), Vector3(0.0025, reihen * p, spalten * p), PLASTIK)
	if luefter:
		b.quader(Vector3(x0 + 0.004, y + 0.0022, z + p * 0.5), Vector3(0.008, 0.001, 0.0065), PLASTIK)
	for r in reihen:
		for s in spalten:
			if reihen == 2 and r == 1 and s == spalten - 1:
				continue   # fehlender Stift als Kodierung
			b.quader(Vector3(x0 + 0.005, y + (r - (reihen - 1) / 2.0) * p, z + (s - (spalten - 1) / 2.0) * p), Vector3(0.007, 0.00064, 0.00064), GOLD, true)


## Widerstände und Keramikkondensatoren in Gruppen, wie sie um Sockel, Chipsatz und Slots sitzen.
static func _huehnerfutter(b: MeshBau, x0: float) -> void:
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 650
	# Felder: Mitte (y, z), Raster (Zeilen, Spalten)
	for f in [[0.302, 0.09, 2, 14], [0.349, 0.036, 9, 2], [0.43, 0.1, 2, 9], [0.206, 0.03, 2, 10], [0.226, 0.03, 3, 5],
			[0.297, 0.168, 4, 5], [0.338, 0.178, 3, 4], [0.32, -0.035, 7, 2], [0.4, -0.035, 5, 2], [0.235, -0.052, 3, 3],
			[0.176, 0.138, 3, 5], [0.172, -0.002, 4, 2], [0.42, 0.185, 1, 3], [0.205, -0.045, 2, 4]]:
		for i in int(f[2]):
			for j in int(f[3]):
				if zufall.randf() < 0.18:
					continue
				var y: float = f[0] + (i - (f[2] - 1) / 2.0) * 0.0036
				var z: float = f[1] + (j - (f[3] - 1) / 2.0) * 0.0036
				var quer := zufall.randf() < 0.3
				var g := Vector3(0.0006, 0.0008, 0.0016) if quer else Vector3(0.0006, 0.0016, 0.0008)
				b.quader(Vector3(x0 + 0.0004, y, z), g, ZINN, true)
				g.x = 0.0007
				g[2 if quer else 1] = 0.0009
				b.quader(Vector3(x0 + 0.0004, y, z), g, Color(0.05, 0.05, 0.055) if zufall.randf() < 0.5 else Color(0.5, 0.4, 0.3))


# ---------------------------------------------------------------- Leiterbild

## Leiterbahnen, Durchkontaktierungen, Bohrungen und Bestückungsdruck als Textur (0,3 × 0,3 m, einmal erzeugt).
static func leiterbild() -> ImageTexture:
	if _leiterbild:
		return _leiterbild
	var img := Image.create(1024, 1024, false, Image.FORMAT_RGB8)
	img.fill(LACK)
	# Kupferflächen der Spannungsversorgung (rund um Sockel und Wandler) und Audio-Trennlinie
	for r in [[0.43, 0.185, 0.115, 0.075], [0.395, 0.16, 0.105, 0.02], [0.33, -0.03, 0.09, 0.03]]:
		_fuellen(img, r[0], r[1], r[2], r[3], LACK.lightened(0.035))
	# Speicherbus Sockel – DIMM, Lanes Sockel – Slot – Chipsatz, SATA/USB/Audio vom Chipsatz aus
	for i in 34:
		_bahn(img, [Vector2(0.374 - i * 0.0015, 0.062), Vector2(0.374 - i * 0.0015, 0.045), Vector2(0.41 - i * 0.0036, 0.03), Vector2(0.41 - i * 0.0036, -0.016)])
	for i in 32:
		_bahn(img, [Vector2(0.322, 0.075 + i * 0.0011), Vector2(0.305, 0.075 + i * 0.0011), Vector2(0.285, 0.083 + i * 0.0026), Vector2(0.253, 0.083 + i * 0.0026)])
	for i in 12:
		_bahn(img, [Vector2(0.325, 0.066 + i * 0.0008), Vector2(0.29, 0.03 + i * 0.0014), Vector2(0.2, 0.03 + i * 0.0014)])
	for i in 10:
		_bahn(img, [Vector2(0.185 + i * 0.0014, 0.007), Vector2(0.185 + i * 0.0014, -0.025), Vector2(0.18 + i * 0.0014, -0.062)])
	for i in 8:
		_bahn(img, [Vector2(0.2 + i * 0.001, 0.01), Vector2(0.21 + i * 0.0012, -0.004), Vector2(0.21 + i * 0.0012, -0.068)])
	for i in 9:
		_bahn(img, [Vector2(0.166 + i * 0.0014, 0.053), Vector2(0.166 + i * 0.0014, 0.12), Vector2(0.172 + i * 0.0018, 0.155), Vector2(0.172 + i * 0.0018, 0.2)])
	for i in 8:
		_bahn(img, [Vector2(0.196 + i * 0.0012, 0.053), Vector2(0.205 + i * 0.0012, 0.07), Vector2(0.205 + i * 0.0012, 0.18), Vector2(0.3 + i * 0.0014, 0.2)])
	for i in 7:
		_bahn(img, [Vector2(0.155 + i * 0.001, -0.03 + i * 0.012), Vector2(0.168, -0.02 + i * 0.009)])
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 1718
	for i in 1500:
		var p := _pixel(zufall.randf_range(0.152, 0.448), zufall.randf_range(-0.078, 0.218))
		img.fill_rect(Rect2i(p, Vector2i(2, 2)), BAHN.lightened(0.12))
	# Bestückungsdruck: Umrisse um Sockel, DIMM, Slots, M.2, Chipsatz, Batterie; Audio-Bereich abgesetzt
	for r in [[0.35, 0.09, 0.064, 0.064], [0.35, 0.0, 0.156, 0.044], [X16_Y, X16_Z, 0.013, 0.1], [0.264, 0.075, 0.025, 0.088],
			[0.18, 0.03, 0.045, 0.05], [0.272, 0.15, 0.028, 0.028], [0.222, -0.03, 0.019, 0.019], [X16_Y - 2.0 * GamingPC.SLOT, X16_Z, 0.012, 0.1]]:
		_rahmen(img, r[0], r[1], r[2], r[3])
	_bahn(img, [Vector2(0.151, 0.136), Vector2(0.166, 0.136), Vector2(0.171, 0.15), Vector2(0.171, 0.219)], GOLD.darkened(0.35), 3)
	# Pin-1-Dreiecke, Bauteilnummern (nur als feine Striche lesbar)
	for i in 170:
		var y := zufall.randf_range(0.155, 0.445)
		var z := zufall.randf_range(-0.075, 0.215)
		for k in zufall.randi_range(2, 4):
			img.fill_rect(Rect2i(_pixel(y, z) + Vector2i(k * 4, 0), Vector2i(2, 4)), DRUCK.darkened(0.35))
	# Bohrungen mit verzinntem Ring
	for b in MainboardTausch.BOHRUNGEN:
		var m := _pixel(b.x, b.y)
		for dy in range(-17, 18):
			for dx in range(-17, 18):
				var d := sqrt(dx * dx + dy * dy)
				var p := m + Vector2i(dx, dy)
				if d <= 16.5 and Rect2i(0, 0, 1024, 1024).has_point(p):
					img.set_pixelv(p, Color(0.02, 0.02, 0.02) if d < 7 else (Color(0.6, 0.6, 0.56) if d < 15 else LACK))
	img.generate_mipmaps()
	_leiterbild = ImageTexture.create_from_image(img)
	return _leiterbild


## Bildpunkt zu (y, z) auf dem Board: hinten (z = 0,22) liegt links, oben (y = 0,45) oben.
static func _pixel(y: float, z: float) -> Vector2i:
	return Vector2i(int((0.22 - z) / 0.3 * 1024.0), int((0.45 - y) / 0.3 * 1024.0))


static func _fuellen(img: Image, y: float, z: float, gy: float, gz: float, f: Color) -> void:
	img.fill_rect(Rect2i(_pixel(y, z), Vector2i(int(gz / 0.3 * 1024.0), int(gy / 0.3 * 1024.0))), f)


static func _rahmen(img: Image, y: float, z: float, gy: float, gz: float) -> void:
	var a := _pixel(y + gy / 2, z + gz / 2)
	var g := Vector2i(int(gz / 0.3 * 1024.0), int(gy / 0.3 * 1024.0))
	for r in [Rect2i(a, Vector2i(g.x, 2)), Rect2i(a + Vector2i(0, g.y), Vector2i(g.x + 2, 2)), Rect2i(a, Vector2i(2, g.y)), Rect2i(a + Vector2i(g.x, 0), Vector2i(2, g.y))]:
		img.fill_rect(r, DRUCK.darkened(0.2))


## Leiterbahn durch die Punkte (y, z).
static func _bahn(img: Image, punkte: Array, f := BAHN, breite := 2) -> void:
	for i in punkte.size() - 1:
		var a := Vector2(_pixel(punkte[i].x, punkte[i].y))
		var e := Vector2(_pixel(punkte[i + 1].x, punkte[i + 1].y))
		var n := int(maxf(absf(e.x - a.x), absf(e.y - a.y)))
		for k in n + 1:
			img.fill_rect(Rect2i(Vector2i(a.lerp(e, float(k) / maxi(n, 1))), Vector2i(breite, breite)), f)


# ---------------------------------------------------------------- RAM

## DDR5-Riegel (lokal zum Riegel: Kontakte bei −X, Länge entlang Y, Bestückung nach ±Z).
static func ram(riegel: Node3D) -> void:
	if MeshBau.vorhanden(riegel, "Riegel"):
		return
	var b := MeshBau.new()
	var alu := Color(0.13, 0.135, 0.15)
	b.quader(Vector3(-0.001, 0, 0), Vector3(0.031, 0.133, 0.0012), Color(0.04, 0.09, 0.07))
	for s in [-1.0, 1.0]:
		# Kontaktleiste mit Kerbe fast in der Mitte
		for t in [[-0.0645, RamAnsicht.KERBE - 0.0015], [RamAnsicht.KERBE + 0.0015, 0.0645]]:
			b.quader(Vector3(-0.0151, (t[0] + t[1]) / 2, s * 0.00065), Vector3(0.0026, t[1] - t[0], 0.0002), GOLD, true)
		# Heatspreader: Blech mit abgeschrägten Schultern, geprägten Rippen und zwei Klammerfenstern
		b.quader(Vector3(0.001, 0, s * 0.0022), Vector3(0.024, 0.131, 0.0014), alu, true)
		b.quader(Vector3(0.0145, 0, s * 0.0022), Vector3(0.0035, 0.108, 0.0014), alu.lightened(0.05), true)
		for i in 7:
			b.quader(Vector3(0.0095, -0.045 + i * 0.015, s * 0.0031), Vector3(0.006, 0.0095, 0.0005), alu.lightened(0.09), true)
		for y in [-0.052, 0.052]:
			b.quader(Vector3(-0.0075, y, s * 0.003), Vector3(0.003, 0.014, 0.0003), PLASTIK)
		b.quader(Vector3(-0.002, -0.018, s * 0.0031), Vector3(0.0006, 0.05, 0.0004), Color(0.55, 0.56, 0.6), true)
	b.quader(Vector3(-0.001, 0.03, 0.0031), Vector3(0.012, 0.042, 0.0003), Color(0.8, 0.8, 0.78))   # Typenschild
	for i in 9:   # Strichcode auf dem Typenschild
		b.quader(Vector3(0.0028, 0.013 + i * 0.0036, 0.0033), Vector3(0.003, 0.0004 + 0.0004 * (i * 7 % 4), 0.0002), Color(0.06, 0.06, 0.06))
	b.fertig(riegel, "Riegel")


# ---------------------------------------------------------------- Grafikkarte

## Verkleidung, Platine, Kontaktleiste und Backplate der Grafikkarte (lokal zur Karte: Kühler unten, Slotblech +Z).
static func grafikkarte(gpu: Node3D) -> void:
	if MeshBau.vorhanden(gpu, "Karte"):
		return
	var b := MeshBau.new()
	var haube := Color(0.11, 0.112, 0.125)
	# Lüfterhaube: unten gefast, zur Glasseite mit umlaufender Zierkante
	b.profil(PackedVector2Array([Vector2(-0.05, -0.006), Vector2(-0.05, -0.017), Vector2(-0.047, -0.02), Vector2(0.046, -0.02), Vector2(0.05, -0.0155), Vector2(0.05, -0.006)]),
		2, -0.155, 0.152, haube)
	b.quader(Vector3(0.0495, -0.0045, 0), Vector3(0.003, 0.0028, 0.3), Color(0.55, 0.56, 0.6), true)
	for z in [-0.05, 0.05]:   # Stege zwischen den Lüftern
		b.quader(Vector3(0, -0.0206, z), Vector3(0.088, 0.0012, 0.006), haube.lightened(0.07))
	for x in [-0.043, 0.043]:
		for z in [-0.147, -0.05, 0.05, 0.146]:
			b.schraube(Vector3(x, -0.02, z), 1, -1.0, 0.0018)
	# Innenraum hinter den Lamellen, Grund der Aussparung für den Stromanschluss
	for t in [[-0.149, GpuStrom.ORT.z - 0.017], [GpuStrom.ORT.z + 0.017, 0.147]]:
		b.quader(Vector3(-0.002, 0.005, (t[0] + t[1]) / 2), Vector3(0.094, 0.021, t[1] - t[0]), Color(0.05, 0.05, 0.06))
	b.quader(Vector3(-0.014, 0.005, GpuStrom.ORT.z), Vector3(0.07, 0.021, 0.036), Color(0.03, 0.03, 0.035))
	# Platine, Kontaktleiste mit Kodierkerbe (Lage wie der x16-Slot), Haken für die Halteklammer
	b.quader(Vector3(0, 0.0163, 0), Vector3(0.1, 0.0016, 0.305), Color(0.03, 0.045, 0.04))
	var s := X16_Z - 0.065   # Slotmitte lokal zur Karte
	for t in [[-0.042, 0.0315], [0.0335, 0.0425]]:
		b.quader(Vector3(-0.0535, 0.0163, s + (t[0] + t[1]) / 2), Vector3(0.007, 0.0016, t[1] - t[0]), Color(0.03, 0.045, 0.04))
		b.quader(Vector3(-0.0542, 0.0163, s + (t[0] + t[1]) / 2), Vector3(0.005, 0.0019, t[1] - t[0] - 0.001), GOLD, true)
	b.quader(Vector3(-0.053, 0.0163, s - 0.049), Vector3(0.006, 0.0016, 0.004), Color(0.03, 0.045, 0.04))
	# Bestückung am Platinenrand über der Zierkante: Spulen und Speicherwandler
	for i in 6:
		b.quader(Vector3(0.0465, 0.0145, 0.02 + i * 0.0105), Vector3(0.004, 0.0022, 0.0075), Color(0.2, 0.2, 0.22))
	# Backplate mit gefasten Kanten, Durchzug vorn, Haltekreuz hinter der GPU und Schrauben
	var platte := Color(0.17, 0.175, 0.19)
	b.profil(PackedVector2Array([Vector2(-0.05, 0.0195), Vector2(0.05, 0.0195), Vector2(0.05, 0.0215), Vector2(0.0485, 0.0225), Vector2(-0.0485, 0.0225), Vector2(-0.05, 0.0215)]),
		2, -0.155, 0.152, platte, true)
	for i in 11:
		b.quader(Vector3(-0.002, 0.0226, -0.146 + i * 0.0062), Vector3(0.074, 0.0004, 0.0036), Color(0.02, 0.02, 0.022))
	b.quader(Vector3(0, 0.0226, 0.03), Vector3(0.05, 0.0003, 0.05), Color(0.03, 0.035, 0.035))
	for w in [PI / 4, -PI / 4]:
		b.quader(Vector3(0, 0.0234, 0.03), Vector3(0.06, 0.0014, 0.0085), Color(0.58, 0.59, 0.62), true, Basis(Vector3.UP, w))
	for x in [-0.0195, 0.0195]:
		for z in [-0.0195, 0.0195]:
			b.zylinder(Vector3(x, 0.0246, 0.03 + z), 1, 0.0036, 0.0012, PcOptik.NICKEL, true)
			b.schraube(Vector3(x, 0.025, 0.03 + z), 1, 1.0, 0.0026)
	for x in [-0.044, 0.044]:
		for z in [-0.075, 0.075, 0.143]:
			b.schraube(Vector3(x, 0.0224, z), 1, 1.0, 0.0022)
	b.quader(Vector3(0.012, 0.0227, 0.1), Vector3(0.0018, 0.0004, 0.07), Color(0.62, 0.63, 0.67), true, Basis(Vector3.UP, 0.5))
	b.fertig(gpu, "Karte")


# ---------------------------------------------------------------- Gehäuse

## Front mit Lochblech, Deckel mit Staubfilter, Rückseite mit Lüftergitter, Rändelschrauben und Falzkanten.
static func gehaeuse(pc: Node3D, gw: float, gh: float, gd: float) -> void:
	var fz := -gd / 2
	if MeshBau.vorhanden(pc, "Gehaeusedetails") == null:
		_gehaeuseteile(pc, gw, gh, gd)
	lochblech(pc, Vector3(0, 0.2325, fz - 0.0063), Vector2(gw - 0.034, 0.356), Vector3(0, 180, 0))
	lochblech(pc, Vector3(0, gh + 0.0003, 0.01), Vector2(gw - 0.034, 0.326), Vector3(-90, 0, 0))


static func _gehaeuseteile(pc: Node3D, gw: float, gh: float, gd: float) -> void:
	var b := MeshBau.new()
	var fz := -gd / 2
	var rz := gd / 2
	var rahmen := Color(0.12, 0.12, 0.13)
	b.quader(Vector3(0, gh / 2, fz - 0.003), Vector3(gw - 0.004, gh - 0.004, 0.006), rahmen)
	# Fase um das Lochblech der Front, Staubfilter-Lasche oben auf dem Deckel
	_leisten(b, Vector3(0, 0.2325, fz - 0.0066), Vector2(gw - 0.034, 0.356), 0.0025, 2, rahmen.lightened(0.07))
	_leisten(b, Vector3(0, gh + 0.0006, 0.01), Vector2(gw - 0.03, 0.33), 0.004, 1, rahmen.lightened(0.04))
	b.quader(Vector3(0, gh + 0.0012, 0.183), Vector3(0.03, 0.0016, 0.01), rahmen.lightened(0.12))
	# Rückseite: Ringgitter vor dem Hecklüfter mit vier Streben und Schrauben
	var lm := Vector3(0.035, 0.35, rz + 0.0125)
	var draht := Color(0.42, 0.43, 0.46)
	for r in [0.012, 0.022, 0.032, 0.042, 0.052]:
		for i in 28:
			var w: float = TAU * (i + 0.5) / 28.0
			b.quader(lm + Vector3(cos(w), sin(w), 0) * r, Vector3(TAU * r / 27.0, 0.0011, 0.0011), draht, true, Basis(Vector3.BACK, w + PI / 2))
	for i in 4:
		var w := PI / 4 + i * PI / 2
		var d := Vector3(cos(w), sin(w), 0)
		b.quader(lm + d * 0.043 - Vector3(0, 0, 0.0012), Vector3(0.062, 0.0013, 0.0013), draht, true, Basis(Vector3.BACK, w))
		b.quader(lm + d * 0.0735 - Vector3(0, 0, 0.0055), Vector3(0.0016, 0.004, 0.0095), draht, true, Basis(Vector3.BACK, w))
		b.schraube(Vector3(0.035 + d.x * 0.0742, 0.35 + d.y * 0.0742, rz + 0.0005), 2, 1.0, 0.0028)
	# Rändelschrauben der Seitenteile
	for x in [-gw / 2 + 0.006, gw / 2 - 0.006]:
		for y in [0.13, gh - 0.075]:
			b.zylinder(Vector3(x, y, rz + 0.004), 2, 0.0045, 0.007, Color(0.16, 0.16, 0.17), true, 14)
			for i in 14:
				var w := TAU * i / 14.0
				b.quader(Vector3(x + cos(w) * 0.0045, y + sin(w) * 0.0045, rz + 0.004), Vector3(0.0006, 0.0009, 0.0066), Color(0.26, 0.26, 0.28), true, Basis(Vector3.BACK, w))
	# Falz am Heck und Prägung der Slotblenden-Aufnahme
	_leisten(b, Vector3(0, gh / 2, rz + 0.0008), Vector2(gw - 0.004, gh - 0.004), 0.003, 2, Color(0.1, 0.1, 0.11))
	b.fertig(pc, "Gehaeusedetails")


## Rahmen aus vier Leisten um `m` (Fläche senkrecht zu `achse`: 1 = liegend, 2 = stehend).
static func _leisten(b: MeshBau, m: Vector3, g: Vector2, breite: float, achse: int, f: Color) -> void:
	var v := 1 if achse == 2 else 2
	for s in [-1.0, 1.0]:
		var p := m
		var k := Vector3.ONE * 0.0014
		p[v] += s * g.y / 2
		k.x = g.x + breite
		k[v] = breite
		b.quader(p, k, f)
		p = m
		k = Vector3.ONE * 0.0014
		p.x += s * g.x / 2
		k.x = breite
		k[v] = g.y
		b.quader(p, k, f)


## Fläche mit Wabenlochung (eine Kacheltextur statt tausender Löcher), Blick entlang der lokalen +Z-Achse.
static func lochblech(parent: Node3D, pos: Vector3, g: Vector2, grad: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = g
	mi.mesh = q
	var m := StandardMaterial3D.new()
	m.albedo_texture = _lochtextur()
	m.roughness = 0.6
	m.uv1_scale = Vector3(g.x / 0.007, g.y / 0.01212, 1)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mi.material_override = m
	mi.rotation_degrees = grad
	mi.position = pos
	parent.add_child(mi)
	return mi


## Kachel 7 × 12,12 mm mit zwei versetzten Reihen Sechsecklöchern (Schlüsselweite 5,6 mm, Teilung 7 mm).
static func _lochtextur() -> ImageTexture:
	if _lochblech:
		return _lochblech
	var img := Image.create(64, 128, false, Image.FORMAT_RGB8)
	for y in 128:
		for x in 64:
			var p := Vector2((x + 0.5) / 64.0 * 7.0, (y + 0.5) / 128.0 * 12.124)
			var d := 99.0
			for m in [Vector2(0, 0), Vector2(7, 0), Vector2(0, 12.124), Vector2(7, 12.124), Vector2(3.5, 6.062)]:
				var q: Vector2 = (p - m).abs()
				d = minf(d, maxf(q.x, q.x * 0.5 + q.y * 0.866))
			img.set_pixel(x, y, Color(0.014, 0.014, 0.016) if d < 2.6 else (Color(0.05, 0.05, 0.055) if d < 2.85 else Color(0.15, 0.152, 0.165)))
	img.generate_mipmaps()
	_lochblech = ImageTexture.create_from_image(img)
	return _lochblech
