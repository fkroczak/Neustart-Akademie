class_name Steckerform
extends RefCounted
## Normnahe Formen von Steckern und Buchsen (Stirnumriss, Kontakte, Verriegelung).
## Umrisse in Millimetern, Stirnansicht von außen auf die Buchse: +X rechts, +Y oben.
## Buchse: Gehäuseoberfläche bei lokal z ≈ 0, +Z zeigt aus dem Gerät (wie Port).
## Stecker: Kontaktspitze bei z = 0, Körper nach +Z (wie Plug). Stecker und Buchse
## teilen sich die Achsen, darum gilt für beide derselbe Umriss.
## Maße nach Norm/Datenblättern gerundet: HDMI Typ A 13,9 × 4,45 mm (beide unteren Ecken
## abgeschrägt), DisplayPort 16,1 × 4,76 mm (nur eine Ecke abgeschrägt), USB-A 12 × 4,5 mm,
## USB-C 8,25 × 2,4 mm, RJ45 11,7 mm breit, IEC 60320 C13/C14 ca. 24 × 16 mm,
## D-Sub DE-15 (VGA, 3 × 5 Kontakte) und DVI-D (24 + 1) mit Schraubbolzen.

const MM := 0.001
const METALL := Color(0.78, 0.79, 0.8)
const METALL_DUNKEL := Color(0.62, 0.63, 0.65)
const OEFFNUNG := Color(0.015, 0.015, 0.017)
const GOLD := Color(0.86, 0.68, 0.26)
const KUNSTSTOFF := Color(0.12, 0.12, 0.13)

static var _klar_mats := {}


# ---------------------------------------------------------------- Umrisse

## Stirnumriss des Steckers (Außenkontur des Metallkragens bzw. Steckgesichts) in mm.
static func umriss(typ: String) -> PackedVector2Array:
	match typ:
		"hdmi":
			# Typ A: oben gerade, unten beidseitig abgeschrägt
			return _rund(_p([-6.95, 2.225, 6.95, 2.225, 6.95, 0.55, 5.25, -2.225, -5.25, -2.225, -6.95, 0.55]), 0.3)
		"dp":
			# DisplayPort: nur die Ecke unten links abgeschrägt (Verpolschutz)
			return _rund(_p([-8.05, 2.38, 8.05, 2.38, 8.05, -2.38, -6.35, -2.38, -8.05, -0.68]), 0.3)
		"usb_a":
			return _rund(_rechteck(12.0, 4.5), 0.3)
		"usbc":
			# Stadionform, beidseitig steckbar
			return _rund(_rechteck(8.25, 2.4), 1.15)
		"vga":
			# D-Sub-Kragen (Stecker, außen), oben breiter als unten
			return _rund(_p([-8.15, 3.95, 8.15, 3.95, 6.75, -3.95, -6.75, -3.95]), 1.0)
		"dvi":
			return _rund(_p([-12.6, 4.2, 12.6, 4.2, 12.6, 1.2, 10.6, -4.2, -10.6, -4.2, -12.6, 1.2]), 0.8)
		"rj45":
			# 8P8C-Körper ohne Rastnase
			return _verschoben(_rechteck(11.7, 6.6), Vector2(0, -0.75))
		"c13":
			# IEC 60320: Ecken auf der Seite des Schutzleiters abgeschrägt
			return _rund(_p([-12.0, -8.0, 12.0, -8.0, 12.0, 4.0, 8.0, 8.0, -8.0, 8.0, -12.0, 4.0]), 0.8)
		"c14":
			# C14-Stecker (Gerätestecker am Kabel) passt in die C13-Steckdose einer Rack-PDU: gleicher Umriss
			return umriss("c13")
	return PackedVector2Array()


## Lage der drei Kontakte bei C13/C14 (mm): L, N unten, Schutzleiter oben mittig.
const C13_KONTAKTE := [Vector2(-7.0, -3.0), Vector2(7.0, -3.0), Vector2(0.0, 4.0)]


# ---------------------------------------------------------------- Buchsen

## Baut die Buchse in Normform an den Port. false = Typ unbekannt (alte Rechteckbuchse).
static func buchse(port: Node3D, typ: String, innen: Color) -> bool:
	match typ:
		"hdmi":
			_kragen_und_oeffnung(port, typ, OEFFNUNG)
			# Kontaktzunge mit 19 Kontakten (10 oben, 9 unten)
			prisma(port, _verschoben(_rund(_rechteck(10.0, 1.3), 0.2), Vector2(0, 0.35)), -0.001, 0.0013, KUNSTSTOFF)
			_kontaktreihe(port, 10, 0.95, Vector2(0, 1.05), 0.0013)
			_kontaktreihe(port, 9, 0.95, Vector2(0, -0.35), 0.0013)
		"dp":
			_kragen_und_oeffnung(port, typ, OEFFNUNG)
			prisma(port, _verschoben(_rund(_rechteck(11.4, 1.2), 0.2), Vector2(0, 0.3)), -0.001, 0.0013, KUNSTSTOFF)
			_kontaktreihe(port, 10, 1.0, Vector2(0, 0.95), 0.0013)
			_kontaktreihe(port, 10, 1.0, Vector2(0, -0.35), 0.0013)
		"usb_a":
			_kragen_und_oeffnung(port, typ, OEFFNUNG)
			# Kunststoffzunge in der oberen Hälfte, Farbe = USB-Generation (schwarz 2.0, blau 5G, rot 10G)
			var zunge := innen if innen.v > 0.2 else Color(0.1, 0.1, 0.11)
			prisma(port, _verschoben(_rechteck(10.6, 1.85), Vector2(0, 0.85)), -0.001, 0.0013, zunge)
			for x in [-3.5, -1.0, 1.0, 3.5]:
				Build.box(port, Vector3(1.2 * MM, 0.25 * MM, 0.3 * MM), Vector3(x * MM, -0.15 * MM, 0.0013), GOLD)
		"usbc":
			_kragen_und_oeffnung(port, typ, OEFFNUNG)
			prisma(port, _rund(_rechteck(6.7, 0.7), 0.3), -0.001, 0.0013, Color(0.22, 0.22, 0.24))
		"rj45":
			var o := _rj45_oeffnung()
			prisma(port, _offset(o, 0.7), -0.002, 0.001, Color(0.7, 0.71, 0.72))
			prisma(port, o, -0.002, 0.0012, OEFFNUNG)
			# acht Federkontakte gegenüber der Rastnasen-Aussparung
			for i in 8:
				Build.box(port, Vector3(0.35 * MM, 1.2 * MM, 0.3 * MM), Vector3((i - 3.5) * 1.02 * MM, -3.2 * MM, 0.0013), GOLD)
		"c13":
			# Kaltgeräte-Einbaustecker C14: Kunststoffflansch, Mulde, drei Flachstifte
			var u := umriss("c13")
			prisma(port, _offset(u, 3.0), -0.002, 0.0012, Color(0.07, 0.07, 0.075))
			prisma(port, _offset(u, 0.15), -0.002, 0.0014, Color(0.01, 0.01, 0.012))
			for k in C13_KONTAKTE:
				Build.box(port, Vector3(0.002, 0.004, 0.002), Vector3(k.x * MM, k.y * MM, 0.0024), METALL)
		"c14":
			# C13-Steckdose einer Rack-PDU (nimmt C14-Stecker): Kunststoffkragen, drei Schlitze
			var u14 := umriss("c13")
			prisma(port, _offset(u14, 2.0), -0.002, 0.0012, Color(0.05, 0.05, 0.055))
			prisma(port, u14, -0.002, 0.0014, KUNSTSTOFF)
			for k in C13_KONTAKTE:
				_loch(port, k, Vector2(1.6, 4.4), 0.0014)
			_dsub_buchse(port, typ, innen if innen.v > 0.2 else Color(0.1, 0.1, 0.11), Vector2(31.0, 12.5), 12.5, 0.006)
			for r in 3:
				var y: float = 2.0 - r * 2.0
				var dx: float = 0.57 if r != 1 else -0.57
				for k in 5:
					_loch(port, Vector2((k - 2) * 2.29 + dx, y), Vector2(0.9, 0.9), 0.006)
		"dvi":
			_dsub_buchse(port, typ, Color(0.92, 0.92, 0.9), Vector2(37.0, 13.0), 16.0, 0.0065)
			# DVI-D: 3 × 8 Kontakte links, flacher Massekontakt C5 rechts
			for r in 3:
				for k in 8:
					_loch(port, Vector2(-2.6 + (k - 3.5) * 1.905, 1.905 - r * 1.905), Vector2(0.9, 0.9), 0.0065)
			_loch(port, Vector2(8.3, 0.0), Vector2(4.2, 0.6), 0.0065)
		_:
			return false
	return true


static func _kragen_und_oeffnung(port: Node3D, typ: String, innen: Color) -> void:
	var u := umriss(typ)
	prisma(port, _offset(u, 0.6), -0.002, 0.001, Color(0.7, 0.71, 0.72))
	prisma(port, _offset(u, 0.1), -0.002, 0.0012, innen)


## D-Sub-artige Buchse: Blechflansch, vorstehender Buchsenkragen, Isolierkörper, Schraubbolzen.
static func _dsub_buchse(port: Node3D, typ: String, isolier: Color, flansch: Vector2, schraube_x: float, tiefe: float) -> void:
	var u := umriss(typ)
	prisma(port, _rund(_rechteck(flansch.x, flansch.y), 1.0), -0.0015, 0.0005, METALL_DUNKEL)
	prisma(port, _offset(u, -0.45), 0.0, tiefe, METALL)
	prisma(port, _offset(u, -0.9), 0.0, tiefe + 0.0001, isolier)
	for sx in [-schraube_x, schraube_x]:
		prisma(port, _verschoben(_vieleck(6, 2.6), Vector2(sx, 0)), 0.0, 0.0045, METALL)
		Build.cylinder(port, 0.0011, 0.0004, Vector3(sx * MM, 0, 0.0046), OEFFNUNG, true)


static func _loch(port: Node3D, mitte: Vector2, groesse: Vector2, z: float) -> void:
	Build.box(port, Vector3(groesse.x * MM, groesse.y * MM, 0.0004), Vector3(mitte.x * MM, mitte.y * MM, z + 0.0001), OEFFNUNG)


static func _kontaktreihe(parent: Node3D, n: int, teilung: float, mitte: Vector2, z: float) -> void:
	for i in n:
		var x: float = mitte.x + (i - (n - 1) / 2.0) * teilung
		Build.box(parent, Vector3(0.4 * MM, 0.12 * MM, 0.3 * MM), Vector3(x * MM, mitte.y * MM, z), GOLD)


static func _rj45_oeffnung() -> PackedVector2Array:
	# Körper 11,7 × 6,6 mm plus Aussparung für die Rastnase oben (6 mm breit)
	return _offset(_p([-5.85, -4.05, 5.85, -4.05, 5.85, 2.55, 3.0, 2.55, 3.0, 4.05, -3.0, 4.05, -3.0, 2.55, -5.85, 2.55]), 0.1)


# ---------------------------------------------------------------- Stecker

## Baut das Steckermodell. Rückgabe: laenge, hoehe, breite (Gehäuse) und einsteck
## (wie weit der Stecker in der Buchse verschwindet). Leeres Dictionary = Typ unbekannt.
static func stecker(plug: Node3D, typ: String, farbe: Color) -> Dictionary:
	var u := umriss(typ)
	match typ:
		"hdmi":
			prisma(plug, u, 0.0, 0.0115, METALL)
			prisma(plug, _offset(u, -0.45), -0.0002, 0.001, OEFFNUNG)
			_kontaktreihe(plug, 10, 0.95, Vector2(0, 0.6), -0.0003)
			prisma(plug, _rund(_rechteck(21.0, 9.0), 2.0), 0.0115, 0.0365, farbe)
			return {"laenge": 0.0365, "hoehe": 0.009, "breite": 0.021, "einsteck": 0.011}
		"dp":
			prisma(plug, u, 0.0, 0.0095, METALL)
			prisma(plug, _offset(u, -0.45), -0.0002, 0.001, OEFFNUNG)
			_kontaktreihe(plug, 10, 1.0, Vector2(0, 0.5), -0.0003)
			# zwei Rasthaken oben auf dem Kragen
			for x in [-4.6, 4.6]:
				Build.box(plug, Vector3(1.2 * MM, 0.5 * MM, 2.5 * MM), Vector3(x * MM, 2.6 * MM, 0.0035), METALL_DUNKEL)
			prisma(plug, _rund(_rechteck(19.0, 9.0), 1.5), 0.0095, 0.0375, farbe)
			# Entriegelungstaste
			Build.box(plug, Vector3(0.007, 0.0012, 0.009), Vector3(0, 0.0051, 0.0185), Color(0.35, 0.35, 0.38))
			return {"laenge": 0.0375, "hoehe": 0.009, "breite": 0.019, "einsteck": 0.009}
		"usb_a":
			prisma(plug, u, 0.0, 0.012, METALL)
			prisma(plug, _offset(u, -0.35), -0.0001, 0.0005, OEFFNUNG)
			# Isolierkörper in der unteren Hälfte mit vier Kontakten
			Build.box(plug, Vector3(10.6 * MM, 1.9 * MM, 0.011), Vector3(0, -1.05 * MM, 0.0052), Color(0.9, 0.9, 0.88))
			for x in [-3.5, -1.0, 1.0, 3.5]:
				Build.box(plug, Vector3(1.2 * MM, 0.3 * MM, 0.003), Vector3(x * MM, -0.05 * MM, 0.0012), GOLD)
			# Rastfenster oben und unten im Blech
			for y in [2.27, -2.27]:
				for x in [-2.5, 2.5]:
					Build.box(plug, Vector3(2.5 * MM, 0.1 * MM, 2.5 * MM), Vector3(x * MM, y * MM, 0.004), OEFFNUNG)
			prisma(plug, _rund(_rechteck(16.0, 8.5), 1.5), 0.012, 0.034, farbe)
			return {"laenge": 0.034, "hoehe": 0.0085, "breite": 0.016, "einsteck": 0.0115}
		"usbc":
			prisma(plug, u, 0.0, 0.0066, METALL)
			prisma(plug, _offset(u, -0.3), -0.0002, 0.001, OEFFNUNG)
			prisma(plug, _rund(_rechteck(12.0, 6.5), 2.8), 0.0066, 0.0266, farbe)
			return {"laenge": 0.0266, "hoehe": 0.0065, "breite": 0.012, "einsteck": 0.0065}
		"vga":
			_dsub_stecker(plug, typ, farbe, Vector2(31.0, 12.5), 12.5, 0.006, _p([-16.5, 6.5, 16.5, 6.5, 13.5, -6.5, -13.5, -6.5]))
			var zeilen: Array = [[5, 0.57], [5, -0.57], [5, 0.57]]
			for r in 3:
				for k in 5:
					var pos := Vector3(((k - 2) * 2.29 + zeilen[r][1]) * MM, (2.0 - r * 2.0) * MM, -0.0003)
					Build.cylinder(plug, 0.4 * MM, 0.001, pos, METALL, true)
			return {"laenge": 0.0268, "hoehe": 0.013, "breite": 0.033, "einsteck": 0.0}
		"dvi":
			_dsub_stecker(plug, typ, farbe, Vector2(37.0, 13.0), 16.0, 0.0065, _p([-20.0, 7.0, 20.0, 7.0, 17.0, -7.0, -17.0, -7.0]))
			for r in 3:
				for k in 8:
					var pos := Vector3((-2.6 + (k - 3.5) * 1.905) * MM, (1.905 - r * 1.905) * MM, -0.0003)
					Build.box(plug, Vector3(0.6 * MM, 0.6 * MM, 0.001), pos, METALL)
			Build.box(plug, Vector3(4.0 * MM, 0.4 * MM, 0.001), Vector3(8.3 * MM, 0, -0.0003), METALL)
			return {"laenge": 0.0273, "hoehe": 0.014, "breite": 0.04, "einsteck": 0.0}
		"rj45":
			# klarer Kunststoffkörper, acht Goldkontakte, Adern nach T568B, Rastnase oben
			prisma(plug, u, 0.0, 0.022, _klar(Color(0.86, 0.9, 0.94, 0.42)))
			for i in 8:
				Build.box(plug, Vector3(0.3 * MM, 1.0 * MM, 0.003), Vector3((i - 3.5) * 1.02 * MM, -3.55 * MM, 0.0018), GOLD)
			var adern := [Color(0.95, 0.8, 0.6), Color(0.95, 0.5, 0.1), Color(0.7, 0.9, 0.7), Color(0.15, 0.3, 0.85),
				Color(0.7, 0.8, 0.95), Color(0.15, 0.6, 0.2), Color(0.85, 0.75, 0.65), Color(0.45, 0.28, 0.12)]
			for i in 8:
				Build.box(plug, Vector3(0.75 * MM, 0.75 * MM, 0.011), Vector3((i - 3.5) * 1.02 * MM, -1.6 * MM, 0.0105), adern[i])
			Build.box(plug, Vector3(6.0 * MM, 5.0 * MM, 0.006), Vector3(0, -0.9 * MM, 0.019), farbe)
			var nase := Build.box(plug, Vector3(6.0 * MM, 0.8 * MM, 0.013), Vector3(0, 3.5 * MM, 0.0095), Color(0.86, 0.9, 0.94))
			nase.rotation_degrees.x = -7.0
			prisma(plug, _rund(_rechteck(12.5, 9.5), 2.5), 0.022, 0.04, farbe)
			return {"laenge": 0.04, "hoehe": 0.0095, "breite": 0.0125, "einsteck": 0.014}
		"c13":
			prisma(plug, u, 0.0, 0.014, farbe)
			for k in C13_KONTAKTE:
				Build.box(plug, Vector3(0.0026, 0.0046, 0.0006), Vector3(k.x * MM, k.y * MM, -0.0002), Color(0.005, 0.005, 0.005))
			prisma(plug, _rund(_rechteck(27.0, 20.0), 3.0), 0.014, 0.036, farbe)
			# Griffrillen links und rechts
			for z in [0.021, 0.026, 0.031]:
				for x in [-13.6, 13.6]:
					Build.box(plug, Vector3(0.0008, 0.015, 0.0015), Vector3(x * MM, 0, z), farbe.lightened(0.12))
			return {"laenge": 0.036, "hoehe": 0.02, "breite": 0.027, "einsteck": 0.012}
		"c14":
			# Kragen (hohl) mit drei Flachstiften, Griffkörper wie beim C13-Stecker
			prisma(plug, _offset(u, 1.0), 0.0, 0.014, farbe)
			prisma(plug, _offset(u, -0.8), -0.0002, 0.0, Color(0.01, 0.01, 0.012))
			for k in C13_KONTAKTE:
				Build.box(plug, Vector3(0.0016, 0.004, 0.006), Vector3(k.x * MM, k.y * MM, 0.002), METALL)
			prisma(plug, _rund(_rechteck(29.0, 21.0), 3.0), 0.014, 0.036, farbe)
			return {"laenge": 0.036, "hoehe": 0.021, "breite": 0.029, "einsteck": 0.012}
		"schuko":
			# Typ F: runder Körper Ø 36 mm, Stifte Ø 4,8 mm × 19 mm im Abstand 19 mm, Schutzkontaktbleche oben/unten
			Build.cylinder(plug, 0.018, 0.03, Vector3(0, 0, 0.015), farbe, true)
			for x in [-0.0095, 0.0095]:
				Build.cylinder(plug, 0.0024, 0.019, Vector3(x, 0, -0.0095), METALL, true)
			for y in [-0.0181, 0.0181]:
				Build.box(plug, Vector3(0.005, 0.0008, 0.016), Vector3(0, y, 0.008), METALL)
			Build.box(plug, Vector3(0.016, 0.03, 0.02), Vector3(0, 0, 0.038), farbe.lightened(0.05))
			return {"laenge": 0.048, "hoehe": 0.036, "breite": 0.036, "einsteck": 0.0}
	return {}


## D-Sub-artiger Stecker: Stiftkragen, Blechflansch, Haube und Rändelschrauben.
static func _dsub_stecker(plug: Node3D, typ: String, farbe: Color, flansch: Vector2, schraube_x: float, kragen: float, haube: PackedVector2Array) -> void:
	var u := umriss(typ)
	prisma(plug, u, 0.0, kragen, METALL)
	prisma(plug, _offset(u, -0.45), -0.0002, 0.002, OEFFNUNG)
	prisma(plug, _rund(_rechteck(flansch.x, flansch.y), 1.0), kragen, kragen + 0.0008, METALL_DUNKEL)
	var hinten := kragen + 0.0208
	prisma(plug, _rund(haube, 2.0), kragen + 0.0008, hinten, farbe)
	for sx in [-schraube_x, schraube_x]:
		Build.cylinder(plug, 1.4 * MM, kragen, Vector3(sx * MM, 0, kragen / 2), METALL, true)
		Build.cylinder(plug, 3.2 * MM, 0.008, Vector3(sx * MM, 0, hinten + 0.004), farbe.lightened(0.15), true)


# ---------------------------------------------------------------- Geometrie

## Extrudiert einen Umriss (mm) entlang Z von z0 bis z1 (Meter).
static func prisma(parent: Node3D, umriss_mm: PackedVector2Array, z0: float, z1: float, farbe: Variant) -> MeshInstance3D:
	var pts := PackedVector2Array()
	for p in umriss_mm:
		pts.append(p * MM)
	if Geometry2D.is_polygon_clockwise(pts):
		pts.reverse()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := pts.size()
	for i in n:
		var a := pts[i]
		var b := pts[(i + 1) % n]
		var d := b - a
		var nor := Vector3(d.y, -d.x, 0.0).normalized()
		var a0 := Vector3(a.x, a.y, z0)
		var b0 := Vector3(b.x, b.y, z0)
		var a1 := Vector3(a.x, a.y, z1)
		var b1 := Vector3(b.x, b.y, z1)
		_tri(st, a0, b0, b1, nor)
		_tri(st, a0, b1, a1, nor)
	var idx := Geometry2D.triangulate_polygon(pts)
	for t in range(0, idx.size(), 3):
		var p1 := pts[idx[t]]
		var p2 := pts[idx[t + 1]]
		var p3 := pts[idx[t + 2]]
		_tri(st, Vector3(p1.x, p1.y, z1), Vector3(p2.x, p2.y, z1), Vector3(p3.x, p3.y, z1), Vector3.BACK)
		_tri(st, Vector3(p1.x, p1.y, z0), Vector3(p2.x, p2.y, z0), Vector3(p3.x, p3.y, z0), Vector3.FORWARD)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = farbe if farbe is Material else Build.mat(farbe)
	parent.add_child(mi)
	return mi


## Dreieck mit fester Normale; Godot erwartet Vorderseiten im Uhrzeigersinn.
static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3) -> void:
	st.set_normal(n)
	if (b - a).cross(c - a).dot(n) > 0.0:
		st.add_vertex(a)
		st.add_vertex(c)
		st.add_vertex(b)
	else:
		st.add_vertex(a)
		st.add_vertex(b)
		st.add_vertex(c)


static func _klar(c: Color) -> StandardMaterial3D:
	var key := c.to_html()
	if _klar_mats.has(key):
		return _klar_mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.25
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_klar_mats[key] = m
	return m


static func _p(werte: Array) -> PackedVector2Array:
	var r := PackedVector2Array()
	for i in range(0, werte.size(), 2):
		r.append(Vector2(werte[i], werte[i + 1]))
	return r


static func _rechteck(b: float, h: float) -> PackedVector2Array:
	return _p([-b / 2, -h / 2, b / 2, -h / 2, b / 2, h / 2, -b / 2, h / 2])


static func _vieleck(n: int, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		pts.append(Vector2(cos(a), sin(a)) * r)
	return pts


static func _verschoben(pts: PackedVector2Array, d: Vector2) -> PackedVector2Array:
	var r := PackedVector2Array()
	for p in pts:
		r.append(p + d)
	return r


## Vergrößert (d > 0) oder verkleinert den Umriss um d mm.
static func _offset(pts: PackedVector2Array, d: float) -> PackedVector2Array:
	var r: Array = Geometry2D.offset_polygon(pts, d, Geometry2D.JOIN_MITER)
	return r[0] if not r.is_empty() else pts


## Rundet alle Ecken mit Radius r (mm).
static func _rund(pts: PackedVector2Array, r: float) -> PackedVector2Array:
	var innen: Array = Geometry2D.offset_polygon(pts, -r, Geometry2D.JOIN_MITER)
	if innen.is_empty():
		return pts
	var aussen: Array = Geometry2D.offset_polygon(innen[0], r, Geometry2D.JOIN_ROUND)
	return aussen[0] if not aussen.is_empty() else pts
