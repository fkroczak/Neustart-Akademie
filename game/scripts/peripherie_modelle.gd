class_name PeripherieModell
extends RefCounted
## Baut detaillierte Tastaturen und Mäuse per Code (drei Stufen: "standard", "komfort", "profi").
## Koordinaten: Gerätefuß bei lokal y = 0, Mitte bei x = z = 0. Die dem Benutzer zugewandte Kante
## (Leertaste, Handballen) zeigt nach −Z, die Kabelseite (Tastatur-Rückseite, Maustasten) nach +Z.
## Wer davor sitzt (Blick nach +Z), hat lokal +X links: Esc liegt also bei +X, der Ziffernblock bei −X.
## Tastatur: deutsches ISO-Layout (DIN 2137-1, QWERTZ), 105 Tasten, Raster 19,05 mm.

const U := 0.01905   ## Tastenraster (19,05 mm)

## Aussehen je Stufe. body_h = Gehäusehöhe, cap_h = Kappenhöhe über dem Gehäuse, spalt = Abstand
## zwischen den Kappen, rand = Gehäuserand, kipp = Neigung (Grad, Rückseite höher).
const STIL := {
	"standard": {"body": Color(0.09, 0.09, 0.1), "cap": Color(0.14, 0.14, 0.15), "rock": Color(0.07, 0.07, 0.08),
		"schrift": Color(0.93, 0.93, 0.93), "body_h": 0.016, "cap_h": 0.0075, "spalt": 0.0042, "rand": 0.009, "rand_hinten": 0.014, "kipp": 5.0},
	"komfort": {"body": Color(0.27, 0.28, 0.3), "cap": Color(0.18, 0.19, 0.21), "rock": Color(0.12, 0.13, 0.14),
		"schrift": Color(0.86, 0.88, 0.9), "body_h": 0.009, "cap_h": 0.003, "spalt": 0.0052, "rand": 0.008, "rand_hinten": 0.012, "kipp": 3.0},
	"profi": {"body": Color(0.05, 0.05, 0.06), "cap": Color(0.06, 0.06, 0.07), "rock": Color(0.03, 0.03, 0.035),
		"schrift": Color(1, 1, 1), "body_h": 0.01, "cap_h": 0.0035, "spalt": 0.0035, "rand": 0.006, "rand_hinten": 0.016, "kipp": 2.0},
}

## Hauptfeld (15 u breit), je Zeile [Beschriftung, Breite in u]; "" = Lücke, "ENTER" = ISO-Enter.
## Beschriftung: "Haupt|Umschalt|AltGr".
const HAUPTFELD := [
	[["Esc", 1], ["", 1], ["F1", 1], ["F2", 1], ["F3", 1], ["F4", 1], ["", 0.5], ["F5", 1], ["F6", 1], ["F7", 1], ["F8", 1],
		["", 0.5], ["F9", 1], ["F10", 1], ["F11", 1], ["F12", 1]],
	[["^|°", 1], ["1|!", 1], ["2|\"|²", 1], ["3|§|³", 1], ["4|$", 1], ["5|%", 1], ["6|&", 1], ["7|/|{", 1], ["8|(|[", 1],
		["9|)|]", 1], ["0|=|}", 1], ["ß|?|\\", 1], ["´|`", 1], ["Rück", 2]],
	[["Tab", 1.5], ["Q||@", 1], ["W", 1], ["E||€", 1], ["R", 1], ["T", 1], ["Z", 1], ["U", 1], ["I", 1], ["O", 1], ["P", 1],
		["Ü", 1], ["+|*|~", 1], ["ENTER", 1.5]],
	[["Feststell", 1.75], ["A", 1], ["S", 1], ["D", 1], ["F", 1], ["G", 1], ["H", 1], ["J", 1], ["K", 1], ["L", 1], ["Ö", 1],
		["Ä", 1], ["#|'", 1], ["", 1.25]],
	[["Umschalt", 1.25], ["<|>|PIPE", 1], ["Y", 1], ["X", 1], ["C", 1], ["V", 1], ["B", 1], ["N", 1], ["M||µ", 1], [",|;", 1],
		[".|:", 1], ["-|_", 1], ["Umschalt", 2.75]],
	[["Strg", 1.25], ["OS", 1.25], ["Alt", 1.25], [" ", 6.25], ["Alt Gr", 1.25], ["OS", 1.25], ["Menü", 1.25], ["Strg", 1.25]],
]

## Navigationsblock ab 15,25 u und Ziffernblock ab 18,5 u: [Beschriftung, Spalte, Zeile, Breite, Höhe]
const NEBENFELD := [
	["Druck", 15.25, 0, 1, 1], ["Rollen", 16.25, 0, 1, 1], ["Pause", 17.25, 0, 1, 1],
	["Einfg", 15.25, 1, 1, 1], ["Pos1", 16.25, 1, 1, 1], ["Bild\nauf", 17.25, 1, 1, 1],
	["Entf", 15.25, 2, 1, 1], ["Ende", 16.25, 2, 1, 1], ["Bild\nab", 17.25, 2, 1, 1],
	["PFEIL_O", 16.25, 4, 1, 1], ["PFEIL_L", 15.25, 5, 1, 1], ["PFEIL_U", 16.25, 5, 1, 1], ["PFEIL_R", 17.25, 5, 1, 1],
	["Num", 18.5, 1, 1, 1], ["/", 19.5, 1, 1, 1], ["*", 20.5, 1, 1, 1], ["-", 21.5, 1, 1, 1],
	["7\nPos1", 18.5, 2, 1, 1], ["8", 19.5, 2, 1, 1], ["9\nBild", 20.5, 2, 1, 1], ["+", 21.5, 2, 1, 2],
	["4", 18.5, 3, 1, 1], ["5", 19.5, 3, 1, 1], ["6", 20.5, 3, 1, 1],
	["1\nEnde", 18.5, 4, 1, 1], ["2", 19.5, 4, 1, 1], ["3", 20.5, 4, 1, 1], ["Enter", 21.5, 4, 1, 2],
	["0\nEinfg", 18.5, 5, 2, 1], [",\nEntf", 20.5, 5, 1, 1],
]

## Office-Profil (zylindrisch, je Reihe geneigt): Neigung in Grad (negativ = Oberfläche zum
## Benutzer) und zusätzliche Höhe je Reihe 0 (F-Tasten) bis 5 (Leertaste).
const REIHE_NEIGUNG := [-6.0, -9.0, -4.0, 0.0, 3.0, 5.0]
const REIHE_HOEHE := [0.0012, 0.0016, 0.0008, 0.0, 0.0002, 0.0006]

static var _meshes := {}

const BREITE_U := 22.5
const TIEFE_U := 6.5   ## sechs Reihen, Funktionsreihe mit halbem Abstand abgesetzt


# ---------------------------------------------------------------- Tastatur

## Baut die Tastatur der Stufe unter parent. Rückgabe: Außenmaße (für Collider und Kabelpunkt).
static func tastatur(parent: Node3D, stufe: String) -> Vector3:
	var s: Dictionary = STIL[stufe]
	var rand: float = s["rand"]
	var rand_h: float = s["rand_hinten"]
	var bh: float = s["body_h"]
	var w := BREITE_U * U + 2 * rand
	var d := TIEFE_U * U + rand + rand_h
	# Kippachse an der Vorderkante: die Rückseite steht auf den Füßen höher
	var kipp := Node3D.new()
	kipp.position.z = -d / 2
	kipp.rotation.x = -deg_to_rad(s["kipp"])
	parent.add_child(kipp)
	var k := Node3D.new()
	k.position.z = d / 2
	kipp.add_child(k)
	_rund(k, Vector2(w, d), Vector2(w - 0.003, d - 0.003), bh, 0.007, Vector3.ZERO, s["body"])
	# Tastenfeld etwas tiefer und dunkler als der Rahmen
	Build.box(k, Vector3(BREITE_U * U + 0.002, 0.0006, TIEFE_U * U + 0.002), Vector3(0, bh + 0.0001, (rand - rand_h) / 2), s["rock"])
	var links := w / 2 - rand
	var hinten := d / 2 - rand_h
	var pos := func(spalte: float, zeile: int, bu: float, hu: float) -> Vector3:
		var zr := zeile + (0.5 if zeile > 0 else 0.0)
		return Vector3(links - (spalte + bu / 2) * U, 0, hinten - (zr + hu / 2) * U)
	var n := 0
	for zeile in HAUPTFELD.size():
		var spalte := 0.0
		for t in HAUPTFELD[zeile]:
			var text: String = t[0]
			var bu: float = t[1]
			if text == "ENTER":
				_iso_enter(k, s, pos.call(spalte, zeile, bu, 1), stufe, zeile)
				n += 1
			elif text != "":
				_taste(k, s, pos.call(spalte, zeile, bu, 1), bu, 1, text, stufe, spalte / BREITE_U, zeile)
				n += 1
			spalte += bu
	for t in NEBENFELD:
		_taste(k, s, pos.call(t[1], t[2], t[3], t[4]), t[3], t[4], t[0], stufe, float(t[1]) / BREITE_U, t[2])
		n += 1
	# Kontrollleuchten über dem Ziffernblock
	var led_z: float = hinten - 0.5 * U
	for i in 3:
		var lx: float = links - (19.0 + i * 1.2) * U
		Build.box(k, Vector3(0.003, 0.001, 0.003), Vector3(lx, bh + 0.0005, led_z + 0.003), Color(0.2, 0.9, 0.35) if i == 0 else Color(0.15, 0.2, 0.15), 1.5 if i == 0 else 0.0)
		_schrift(k, ["Num", "Fest", "Roll"][i], Vector3(lx, bh + 0.0006, led_z - 0.003), 14, Color(0.6, 0.6, 0.62))
	_marke(k, s, stufe, w, d, links, hinten)
	k.set_meta("tasten", n)
	parent.set_meta("tasten", n)
	return Vector3(w, bh + s["cap_h"] + d * sin(deg_to_rad(s["kipp"])), d)


static func _taste(k: Node3D, s: Dictionary, pos: Vector3, bu: float, hu: float, text: String, stufe: String, anteil: float, zeile: int) -> void:
	var spalt: float = s["spalt"]
	var ch: float = s["cap_h"]
	var gw := bu * U - spalt
	var gd := hu * U - spalt
	var kn := _kappen_knoten(k, s, pos, stufe, zeile)
	if stufe == "standard":
		ch += REIHE_HOEHE[zeile]
		# Office-Kappe: breiter Fuß, nach oben verjüngt, gerundete Ecken
		_rund(kn, Vector2(gw, gd), Vector2(gw - 0.0034, gd - 0.0036), ch, 0.0016, Vector3.ZERO, s["cap"])
	else:
		# Flache Kappe mit leichter Verjüngung
		_rund(kn, Vector2(gw, gd), Vector2(gw - 0.0008, gd - 0.0008), ch, 0.0018, Vector3.ZERO, s["cap"])
	var p := Vector3.ZERO
	var top := ch
	if stufe == "komfort" and bu <= 2.0:
		# runde Mulde in der Kappe (Fingerführung)
		var r := minf(gw, gd) * 0.38
		Build.cylinder(kn, r, 0.0003, p + Vector3(0, top + 0.00005, 0), s["rock"])
	k = kn
	var farbe: Color = s["schrift"]
	if stufe == "profi":
		farbe = Color.from_hsv(fmod(0.5 + anteil * 0.45, 1.0), 0.75, 1.0)   # RGB-Beleuchtung, Verlauf über die Breite
	if text.begins_with("PFEIL_"):
		_pfeil(k, p + Vector3(0, top + 0.0004, 0), text.substr(6), farbe)
		return
	if text in ["F", "J", "5"]:
		# Tastmarke für das Zehnfingersystem (Grundstellung F und J, im Ziffernblock die 5)
		Build.box(kn, Vector3(0.004, 0.0005, 0.0008), Vector3(0, top + 0.0002, -0.0045), s["schrift"].darkened(0.5))
	var teile := text.split("|")
	var oben := Vector3(0, top + 0.0006, 0)
	if teile.size() == 1:
		var gr := 34 if text.length() <= 2 else (24 if text.length() <= 5 else 20)
		if text.contains("\n"):
			gr = 18
		if text != " ":
			_schrift(k, text, oben, gr, farbe)
		return
	# Doppelt belegte Taste: Umschalt-Zeichen oben, Grundzeichen unten, AltGr-Zeichen unten rechts
	if teile.size() > 1 and teile[1] != "":
		_schrift(k, teile[1], oben + Vector3(0.0025, 0, 0.0035), 26, farbe)
		_schrift(k, teile[0], oben + Vector3(0.0025, 0, -0.0035), 26, farbe)
	else:
		_schrift(k, teile[0], oben + Vector3(0.001, 0, 0.001), 34, farbe)
	if teile.size() > 2 and teile[2] != "":
		_schrift(k, "|" if teile[2] == "PIPE" else teile[2], oben + Vector3(-0.0035, 0, -0.0035), 20, farbe.darkened(0.25))


## ISO-Enter: zweizeilige L-förmige Taste (oben 1,5 u, unten 1,25 u breit, rechtsbündig).
static func _iso_enter(k: Node3D, s: Dictionary, p_oben: Vector3, stufe: String, zeile: int) -> void:
	var spalt: float = s["spalt"]
	var ch: float = s["cap_h"] + (REIHE_HOEHE[zeile] if stufe == "standard" else 0.0)
	var farbe: Color = s["schrift"] if stufe != "profi" else Color.from_hsv(0.95, 0.75, 1.0)
	var col: Color = s["cap"]
	var kn := _kappen_knoten(k, s, p_oben, stufe, zeile)
	var verj := 0.0034 if stufe == "standard" else 0.0008
	_rund(kn, Vector2(1.5 * U - spalt, U - spalt), Vector2(1.5 * U - spalt - verj, U - spalt - verj), ch, 0.0016, Vector3.ZERO, col)
	# unterer Teil: 1,25 u breit, rechtsbündig (lokal −X), reicht bis in die obere Reihe
	var g := Vector2(1.25 * U - spalt, 2 * U - spalt)
	_rund(kn, g, g - Vector2(verj, verj), ch, 0.0016, Vector3(-0.125 * U, 0, -0.5 * U), col)
	_schrift(kn, "Enter", Vector3(0, ch + 0.0006, 0), 24, farbe)


## Träger einer Tastenkappe auf dem Tastenfeld, je Reihe geneigt (Office-Profil).
static func _kappen_knoten(k: Node3D, s: Dictionary, pos: Vector3, stufe: String, zeile: int) -> Node3D:
	var kn := Node3D.new()
	kn.position = pos + Vector3(0, s["body_h"], 0)
	if stufe == "standard":
		kn.rotation.x = deg_to_rad(REIHE_NEIGUNG[zeile])
	k.add_child(kn)
	return kn


## Abgerundeter, nach oben verjüngter Quader (Kappe, Gehäuse): Grundfläche unten (Breite x, Tiefe z)
## bei y = 0, Deckfläche oben, Eckenradius r. Meshes werden je Maß zwischengespeichert.
static func _rund(parent: Node3D, unten: Vector2, oben: Vector2, h: float, r: float, pos: Vector3, col: Color) -> MeshInstance3D:
	var key := "%.4f_%.4f_%.4f_%.4f_%.4f_%.4f" % [unten.x, unten.y, oben.x, oben.y, h, r]
	if not _meshes.has(key):
		_meshes[key] = _rund_mesh(unten, oben, h, r)
	var mi := MeshInstance3D.new()
	mi.mesh = _meshes[key]
	mi.position = pos
	mi.material_override = Build.mat(col)
	parent.add_child(mi)
	return mi


static func _rund_mesh(unten: Vector2, oben: Vector2, h: float, r: float) -> ArrayMesh:
	var seg := 4
	var ring := func(g: Vector2, rr: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		var rad := minf(rr, minf(g.x, g.y) / 2 - 0.0001)
		var mitten := [Vector2(g.x / 2 - rad, g.y / 2 - rad), Vector2(-g.x / 2 + rad, g.y / 2 - rad),
			Vector2(-g.x / 2 + rad, -g.y / 2 + rad), Vector2(g.x / 2 - rad, -g.y / 2 + rad)]
		for e in 4:
			for i in seg + 1:
				var a := (e + float(i) / seg) * PI / 2
				pts.append(mitten[e] + Vector2(cos(a), sin(a)) * rad)
		return pts
	var ru: PackedVector2Array = ring.call(unten, r)
	var ro: PackedVector2Array = ring.call(oben, r * 0.8)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := ru.size()
	var schraeg := ((unten.x - oben.x) / 2) / maxf(h, 0.0001)
	for i in n:
		var j := (i + 1) % n
		var a0 := Vector3(ru[i].x, 0, ru[i].y)
		var a1 := Vector3(ru[j].x, 0, ru[j].y)
		var b0 := Vector3(ro[i].x, h, ro[i].y)
		var b1 := Vector3(ro[j].x, h, ro[j].y)
		var n0 := Vector3(ru[i].x - ro[i].x, 0, ru[i].y - ro[i].y)
		var n1 := Vector3(ru[j].x - ro[j].x, 0, ru[j].y - ro[j].y)
		n0 = (n0.normalized() if n0.length() > 0.00001 else Vector3(ru[i].x, 0, ru[i].y).normalized()) + Vector3(0, schraeg, 0)
		n1 = (n1.normalized() if n1.length() > 0.00001 else Vector3(ru[j].x, 0, ru[j].y).normalized()) + Vector3(0, schraeg, 0)
		for v in [[a0, n0], [a1, n1], [b1, n1], [a0, n0], [b1, n1], [b0, n0]]:
			st.set_normal(v[1].normalized())
			st.add_vertex(v[0])
	# Deckfläche als Fächer
	for i in n:
		var j := (i + 1) % n
		for v in [Vector3(0, h, 0), Vector3(ro[i].x, h, ro[i].y), Vector3(ro[j].x, h, ro[j].y)]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	return st.commit()


## Pfeil aus zwei schmalen Balken (die Standardschrift hat keine Pfeilzeichen).
## richtung: O, U, L, R aus Sicht des Benutzers (L = lokal +X).
static func _pfeil(k: Node3D, p: Vector3, richtung: String, farbe: Color) -> void:
	var winkel: float = {"O": 0.0, "L": PI / 2, "U": PI, "R": -PI / 2}[richtung]
	var n := Node3D.new()
	n.position = p
	n.rotation.y = winkel
	k.add_child(n)
	# Spitze bei z = +2,5 mm, Schenkel laufen schräg nach hinten außen
	for seite in [-1, 1]:
		var b := Build.box(n, Vector3(0.0006, 0.0002, 0.004), Vector3(seite * 0.0014, 0, 0.0011), farbe, 0.8)
		b.rotation.y = -seite * 0.75
	Build.box(n, Vector3(0.0006, 0.0002, 0.005), Vector3(0, 0, 0), farbe, 0.8)


## Markenschild und stufentypische Details.
static func _marke(k: Node3D, s: Dictionary, stufe: String, w: float, d: float, links: float, hinten: float) -> void:
	var bh: float = s["body_h"]
	# Knickschutz des Kabels an der Rückseite (Mitte)
	var tuelle := Build.cylinder(k, 0.003, 0.01, Vector3(0, bh * 0.5, d / 2 + 0.004), Color(0.08, 0.08, 0.09), true)
	tuelle.name = "Kabeltuelle"
	match stufe:
		"standard":
			_schrift(k, "KRONWERK", Vector3(links - 16.25 * U, bh + 0.0005, hinten + 0.007), 22, Color(0.7, 0.7, 0.72))
			# ausklappbare Füße an der Rückseite (Unterseite)
			for x in [w / 2 - 0.04, -w / 2 + 0.04]:
				Build.box(k, Vector3(0.03, 0.006, 0.012), Vector3(x, -0.003, d / 2 - 0.01), Color(0.06, 0.06, 0.07))
		"komfort":
			_schrift(k, "FEINWERK", Vector3(links - 16.25 * U, bh + 0.0004, hinten + 0.0065), 20, Color(0.75, 0.77, 0.8))
		"profi":
			_schrift(k, "KOBALT", Vector3(links - 16.25 * U, bh + 0.0004, hinten + 0.008), 22, Color(0.3, 0.7, 1.0))
			# Medienrad aus Aluminium oben rechts
			var rad := Build.cylinder(k, 0.0075, 0.012, Vector3(links - 21.6 * U, bh + 0.004, hinten + 0.006), Color(0.3, 0.31, 0.34))
			rad.rotation.z = PI / 2
			# Unterbodenbeleuchtung entlang der Kanten
			for z in [-d / 2 + 0.002, d / 2 - 0.002]:
				Build.box(k, Vector3(w - 0.01, 0.0015, 0.002), Vector3(0, 0.0008, z), Color(0.1, 0.6, 1.0), 2.0)
			for x in [-w / 2 + 0.002, w / 2 - 0.002]:
				Build.box(k, Vector3(0.002, 0.0015, d - 0.01), Vector3(x, 0.0008, 0), Color(0.6, 0.2, 1.0), 2.0)


## Beschriftung flach auf der Oberseite, lesbar für den Benutzer (Oberkante zeigt nach +Z).
static func _schrift(k: Node3D, text: String, p: Vector3, groesse: int, farbe: Color) -> Label3D:
	var l := Build.label(k, text, p, groesse, farbe, 0.00012)
	l.rotation_degrees = Vector3(-90, 180, 0)
	l.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	l.line_spacing = -4
	return l


# ---------------------------------------------------------------- Maus

## Baut die Maus der Stufe unter parent. Rückgabe: Außenmaße. Rechtshänder-Maus: Daumen links (+X).
## Gehäuse als ein durchgehendes Mesh (Höhenfeld über dem Umriss), Maße in mm nach realen Vorbildern.
static func maus(parent: Node3D, stufe: String) -> Vector3:
	match stufe:
		"komfort":
			return _maus_komfort(parent)
		"profi":
			return _maus_profi(parent)
	return _maus_standard(parent)


## Symmetrische Büromaus, 113 × 62 × 37 mm: zwei Tasten, Scrollrad mit Gummiprofil.
static func _maus_standard(p: Node3D) -> Vector3:
	var umriss := [[0, 56], [16, 53], [26, 42], [30, 20], [31, 0], [30, -25], [26, -45], [15, -55], [0, -57],
		[-15, -55], [-26, -45], [-30, -25], [-31, 0], [-30, 20], [-26, 42], [-16, 53]]
	var hoehe := func(x: float, z: float) -> float:
		var az := 78.0 if z > -12.0 else 50.0
		return 37.0 * sqrt(maxf(1.0 - pow(x / 38.0, 2) - pow((z + 12.0) / az, 2), 0.0))
	var dunkel := Color(0.11, 0.11, 0.12)
	var farbe := func(_x: float, _z: float, y: float) -> Color:
		return Color(0.07, 0.07, 0.08).lerp(dunkel, smoothstep(3.5, 6.0, y))
	var form := _Form.new(umriss, hoehe)
	_formmaus(p, form, farbe)
	_fuge(p, form, 0.0, 10.0, 0.0, 55.0)          # zwischen linker und rechter Taste
	_fuge(p, form, -26.0, 10.0, 26.0, 10.0)       # Hinterkante der Tasten
	_mausrad(p, form, 0.0, 30.0, 8.5, 6.0, Color(0.2, 0.2, 0.22), true)
	_logo(p, form, "KRONWERK", 0.0, -32.0, Color(0.5, 0.5, 0.52))
	_tuelle(p, form, 0.0)
	return Vector3(0.062, 0.037, 0.113)


## Ergonomische Komfortmaus nach Art großer Büro-Ergonomiemäuse, 125 × 84 × 51 mm:
## hoher Rücken rechts, flache Daumenablage links mit Gestentaste, Daumenrad und Vor/Zurück-Tasten,
## Metall-Scrollrad mit Umschalttaste dahinter.
static func _maus_komfort(p: Node3D) -> Vector3:
	var umriss := [[0, 62], [12, 60], [21, 53], [26, 40], [28, 26], [36, 14], [44, 0], [47, -14], [46, -30],
		[40, -44], [28, -54], [14, -60], [0, -62], [-16, -59], [-28, -48], [-36, -28], [-39, -6], [-38, 18],
		[-32, 40], [-22, 55], [-10, 61]]
	var hoehe := func(x: float, z: float) -> float:
		var az := 90.0 if z > -16.0 else 54.0
		var ax := 34.0 if x > -8.0 else 40.0
		# Profil mit endlicher Flankensteilheit (kein senkrechter Abriss zur Daumenablage hin)
		var q := pow((x + 8.0) / ax, 2) + pow((z + 16.0) / az, 2)
		var dom := 51.0 * pow(maxf(1.0 - q, 0.0), 0.62)
		# Daumenablage: flache, nach außen leicht ansteigende Mulde links unten
		var ablage := (12.0 + 3.0 * smoothstep(36.0, 46.0, x)) * smoothstep(16.0, 24.0, x) * smoothstep(-50.0, -38.0, z) * (1.0 - smoothstep(8.0, 22.0, z))
		return 0.5 * (dom + ablage + sqrt(pow(dom - ablage, 2) + 64.0))   # weiches Maximum
	var grafit := Color(0.24, 0.25, 0.27)
	var gummi := Color(0.15, 0.155, 0.17)
	var form := _Form.new(umriss, hoehe)
	var farbe := func(x: float, _z: float, y: float) -> Color:
		var c := grafit.lerp(gummi, smoothstep(16.0, 24.0, x) * (1.0 - smoothstep(18.0, 26.0, y)))
		return Color(0.08, 0.08, 0.09).lerp(c, smoothstep(3.5, 6.0, y))
	_formmaus(p, form, farbe)
	_fuge(p, form, -6.0, 12.0, -6.0, 61.0)
	_fuge(p, form, -34.0, 12.0, 22.0, 12.0)
	# Gestentaste in der Daumenablage
	_fuge(p, form, 28.0, 6.0, 42.0, 2.0)
	_mausrad(p, form, -6.0, 36.0, 11.0, 8.0, Color(0.5, 0.52, 0.56), false)
	# Umschalttaste (Raster/Freilauf) hinter dem Rad
	var hz := form.hoehe_bei(-6.0, 20.0)
	_PeripherieTeil.knopf(p, Vector3(-0.006, hz * 0.001, 0.02), Vector3(0.006, 0.0016, 0.008), Color(0.18, 0.185, 0.2), 0.0)
	# Daumenrad: steht senkrecht in der Flanke, Lauffläche zeigt zum Daumen
	var dr := Build.cylinder(p, 0.0085, 0.0045, Vector3(0.021, 0.029, 0.018), Color(0.3, 0.31, 0.34))
	dr.rotation = Vector3(0, 0, PI / 2 - 0.35)
	# Vor/Zurück-Tasten unter dem Daumenrad, schräg in der Flanke
	for i in 2:
		var z := -0.002 - i * 0.014
		var y := form.hoehe_bei(24.0, z * 1000.0) * 0.001
		_PeripherieTeil.knopf(p, Vector3(0.0245, y - 0.003, z), Vector3(0.004, 0.0035, 0.012), gummi.lightened(0.1), 0.7)
	_logo(p, form, "FEINWERK", -8.0, -34.0, Color(0.7, 0.72, 0.75))
	_tuelle(p, form, -6.0)
	return Vector3(0.084, 0.051, 0.125)


## Präzise Ergonomiemaus, 120 × 78 × 46 mm: helle Oberschale, dunkle Griffflanken,
## zwei Daumentasten, DPI-Taste, beleuchtetes Scrollrad.
static func _maus_profi(p: Node3D) -> Vector3:
	var umriss := [[0, 60], [14, 57], [24, 47], [30, 30], [35, 10], [38, -10], [37, -30], [30, -47], [16, -58],
		[0, -60], [-16, -57], [-28, -45], [-36, -25], [-39, 0], [-36, 25], [-27, 45], [-15, 56]]
	var hoehe := func(x: float, z: float) -> float:
		var az := 88.0 if z > -12.0 else 54.0
		var ax := 36.0 if x > -6.0 else 40.0
		return 46.0 * sqrt(maxf(1.0 - pow((x + 6.0) / ax, 2) - pow((z + 12.0) / az, 2), 0.0))
	var hell := Color(0.84, 0.85, 0.87)
	var flanke := Color(0.3, 0.31, 0.34)
	var form := _Form.new(umriss, hoehe)
	var farbe := func(_x: float, _z: float, y: float) -> Color:
		return Color(0.16, 0.16, 0.18).lerp(flanke.lerp(hell, smoothstep(14.0, 21.0, y)), smoothstep(3.5, 6.0, y))
	_formmaus(p, form, farbe)
	_fuge(p, form, -6.0, 10.0, -6.0, 59.0)
	_fuge(p, form, -30.0, 10.0, 24.0, 10.0)
	_mausrad(p, form, -6.0, 32.0, 9.5, 7.0, Color(0.15, 0.15, 0.17), true)
	# Leuchtring im Rad
	var ring := Build.cylinder(p, 0.0097, 0.0015, Vector3(-0.006, form.hoehe_bei(-6.0, 32.0) * 0.001 - 0.0045, 0.032), Color(0.1, 0.6, 1.0))
	ring.rotation.z = PI / 2
	ring.material_override = Build.mat(Color(0.1, 0.6, 1.0), 2.0)
	_PeripherieTeil.knopf(p, Vector3(-0.006, form.hoehe_bei(-6.0, 16.0) * 0.001, 0.016), Vector3(0.005, 0.0016, 0.008), Color(0.2, 0.2, 0.22), 0.0)
	for i in 2:
		var z := 0.004 - i * 0.017
		var y := form.hoehe_bei(31.0, z * 1000.0) * 0.001
		_PeripherieTeil.knopf(p, Vector3(0.031, y + 0.0005, z), Vector3(0.004, 0.004, 0.014), Color(0.2, 0.2, 0.22), 0.6)
	_logo(p, form, "KOBALT", -8.0, -30.0, Color(0.2, 0.55, 0.9))
	_tuelle(p, form, -6.0)
	return Vector3(0.078, 0.046, 0.12)


## Mausgehäuse als ein Mesh: Mittelpunkt, Ringe zum Umriss (Höhe mit gerundetem Rand) und eine
## senkrechte Sockelwand. farbe(x, z, y in mm) färbt die Ecken (Gummiflächen, Flanken).
static func _formmaus(p: Node3D, form: _Form, farbe: Callable) -> MeshInstance3D:
	var winkel := 96
	var ringe := 22
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var punkt := func(x: float, z: float, y: float) -> void:
		st.set_color(farbe.call(x, z, y))
		st.add_vertex(Vector3(x, y, z) * 0.001)
	punkt.call(0.0, 0.0, form.hoehe_bei(0.0, 0.0))
	for k in range(1, ringe + 2):
		for i in winkel:
			var rp: Vector2 = form.rand[i * form.rand.size() / winkel]
			if k <= ringe:
				var r := sin(float(k) / ringe * PI / 2)
				punkt.call(rp.x * r, rp.y * r, form.hoehe_bei(rp.x * r, rp.y * r))
			else:
				punkt.call(rp.x, rp.y, 0.0)
	for i in winkel:
		var j := (i + 1) % winkel
		st.add_index(0)
		st.add_index(1 + j)
		st.add_index(1 + i)
	for k in ringe:
		var a := 1 + k * winkel
		var b := a + winkel
		for i in winkel:
			var j := (i + 1) % winkel
			for n in [a + i, a + j, b + j, a + i, b + j, b + i]:
				st.add_index(n)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _vertexfarbe()
	p.add_child(mi)
	return mi


static var _vf_mat: StandardMaterial3D

static func _vertexfarbe() -> StandardMaterial3D:
	if _vf_mat == null:
		_vf_mat = StandardMaterial3D.new()
		_vf_mat.vertex_color_use_as_albedo = true
		_vf_mat.roughness = 0.55
	return _vf_mat


## Fuge (dunkle Linie) auf der Oberfläche von (x0, z0) nach (x1, z1), Angaben in mm.
static func _fuge(p: Node3D, form: _Form, x0: float, z0: float, x1: float, z1: float) -> void:
	var n := 10
	for i in n:
		var t0 := float(i) / n
		var t1 := float(i + 1) / n
		var a := Vector3(lerpf(x0, x1, t0), 0, lerpf(z0, z1, t0))
		var b := Vector3(lerpf(x0, x1, t1), 0, lerpf(z0, z1, t1))
		a.y = form.hoehe_bei(a.x, a.z) + 0.15
		b.y = form.hoehe_bei(b.x, b.z) + 0.15
		var mitte := (a + b) * 0.0005
		var laenge := a.distance_to(b) * 0.001
		var seg := Build.box(p, Vector3(0.0007, 0.0005, laenge), mitte, Color(0.03, 0.03, 0.035))
		seg.transform = Transform3D(Basis.looking_at((b - a).normalized(), Vector3.UP), mitte)


## Scrollrad in einer Mulde (Achse entlang X), Angaben in mm. gummi = Profilrillen.
static func _mausrad(p: Node3D, form: _Form, x: float, z: float, r: float, breite: float, col: Color, gummi: bool) -> void:
	var y := form.hoehe_bei(x, z)
	Build.box(p, Vector3(breite + 2.5, 0.6, r * 2.2) * 0.001, Vector3(x, y - 0.1, z) * 0.001, Color(0.03, 0.03, 0.035))
	var mitte := Vector3(x, y - r * 0.5, z) * 0.001
	var rad := Build.cylinder(p, r * 0.001, breite * 0.001, mitte, col)
	rad.rotation.z = PI / 2
	if gummi:
		for i in 12:
			var w := TAU * i / 12
			var rille := Build.box(p, Vector3(breite * 0.001 + 0.0002, 0.0006, 0.0012), mitte + Vector3(0, cos(w), sin(w)) * r * 0.001, col.darkened(0.4))
			rille.rotation.x = -w


static func _logo(p: Node3D, form: _Form, text: String, x: float, z: float, col: Color) -> void:
	_schrift(p, text, Vector3(x, form.hoehe_bei(x, z) + 0.3, z) * 0.001, 16, col)


## Knickschutz des Kabels vorn (zwischen den Tasten), Achse entlang Z.
static func _tuelle(p: Node3D, form: _Form, x: float) -> void:
	var vorn: Vector2 = form.rand[0]
	Build.cylinder(p, 0.0022, 0.008, Vector3(x * 0.001, 0.007, vorn.y * 0.001 + 0.002), Color(0.08, 0.08, 0.09), true)


## Umriss und Höhenfeld einer Maus (mm). rand = Randpunkte je Winkelschritt, ab vorn Mitte (+Z)
## gegen den Uhrzeigersinn von oben gesehen (zuerst Richtung +X).
class _Form:
	var rand: Array = []
	var hoehe: Callable
	const SCHRITTE := 192

	func _init(umriss: Array, hoehe_: Callable) -> void:
		hoehe = hoehe_
		for i in SCHRITTE:
			var w := TAU * i / SCHRITTE
			rand.append(_strahl(umriss, Vector2(sin(w), cos(w))))

	## Schnittpunkt des Strahls aus der Mitte mit dem Umrisspolygon.
	static func _strahl(umriss: Array, d: Vector2) -> Vector2:
		var best := 1e9
		for i in umriss.size():
			var a := Vector2(umriss[i][0], umriss[i][1])
			var b := Vector2(umriss[(i + 1) % umriss.size()][0], umriss[(i + 1) % umriss.size()][1])
			var e := b - a
			var nenner := d.cross(e)
			if absf(nenner) < 1e-9:
				continue
			var t := a.cross(e) / nenner
			var u := a.cross(d) / nenner
			if t > 0.0 and u >= 0.0 and u <= 1.0:
				best = minf(best, t)
		return d * best

	## Randradius in Richtung (x, z).
	func radius(x: float, z: float) -> float:
		var f := fposmod(atan2(x, z), TAU) / TAU * SCHRITTE
		var i := int(floor(f)) % SCHRITTE
		var a: Vector2 = rand[i]
		var b: Vector2 = rand[(i + 1) % SCHRITTE]
		return lerpf(a.length(), b.length(), f - floor(f))

	## Oberflächenhöhe in mm: Höhenfeld, zum Rand hin gerundet bis auf 4,5 mm Sockelhöhe.
	func hoehe_bei(x: float, z: float) -> float:
		var rr := radius(x, z)
		var r := clampf(Vector2(x, z).length() / maxf(rr, 0.001), 0.0, 1.0)
		var h: float = hoehe.call(x, z)
		return 4.5 + maxf(h - 4.5, 0.0) * sqrt(maxf(1.0 - pow(r, 6), 0.0))


## Kleine Bauteile auf Mausgehäusen.
class _PeripherieTeil:
	## Abgerundete Taste; neigung kippt sie um Z (Flankentasten).
	static func knopf(p: Node3D, pos: Vector3, groesse: Vector3, col: Color, neigung: float) -> void:
		var n := Node3D.new()
		n.position = pos
		n.rotation.z = neigung
		p.add_child(n)
		PeripherieModell._rund(n, Vector2(groesse.x, groesse.z), Vector2(groesse.x * 0.8, groesse.z * 0.9), groesse.y, minf(groesse.x, groesse.z) * 0.3, Vector3.ZERO, col)
