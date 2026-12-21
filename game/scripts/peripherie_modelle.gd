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
static func maus(parent: Node3D, stufe: String) -> Vector3:
	match stufe:
		"komfort":
			return _maus_komfort(parent)
		"profi":
			return _maus_profi(parent)
	return _maus_standard(parent)


## Symmetrische Büromaus: zwei Tasten, Scrollrad, flache Kuppel.
static func _maus_standard(p: Node3D) -> Vector3:
	var g := Vector3(0.062, 0.037, 0.113)
	var col := Color(0.11, 0.11, 0.12)
	Build.box(p, Vector3(g.x * 0.55, 0.004, g.z * 0.7), Vector3(0, 0.002, 0), Color(0.06, 0.06, 0.07))
	_kuppel(p, Vector3(g.x, g.y - 0.003, g.z), Vector3(0, 0.003, 0), col)
	_unterschale(p, g, Vector3.ZERO, Color(0.06, 0.06, 0.07))
	# Seitliche Griffmulden (gummiert)
	for x in [-1, 1]:
		_kuppel(p, Vector3(0.006, 0.018, g.z * 0.5), Vector3(x * (g.x / 2 - 0.0035), 0.004, -0.008), Color(0.08, 0.08, 0.085))
	_tastenfuge(p, g, Vector3(0, 0.003, 0), 0.0)
	_rad(p, Vector3(0, _hoehe(g, 0.0, 0.026) + 0.0005, 0.026), 0.0085, 0.006, Color(0.2, 0.2, 0.22))
	_schrift(p, "KRONWERK", Vector3(0, _hoehe(g, 0, -0.03) + 0.0012, -0.03), 18, Color(0.55, 0.55, 0.57))
	return g


## Ergonomische Komfortmaus: hohe, nach rechts abfallende Form, Daumenablage, Daumenrad,
## Vor/Zurück-Tasten, Metall-Scrollrad.
static func _maus_komfort(p: Node3D) -> Vector3:
	var g := Vector3(0.084, 0.051, 0.128)
	var col := Color(0.22, 0.23, 0.25)
	var dunkel := Color(0.13, 0.135, 0.15)
	Build.box(p, Vector3(0.045, 0.004, g.z * 0.7), Vector3(-0.004, 0.002, 0), Color(0.06, 0.06, 0.07))
	var koerper := Node3D.new()
	koerper.rotation.z = 0.2   # Daumenseite (+X) höher, fällt zur Kleinfingerseite ab
	koerper.position = Vector3(-0.004, 0.002, 0)
	p.add_child(koerper)
	var kg := Vector3(0.07, 0.047, g.z)
	_kuppel(koerper, kg, Vector3.ZERO, col)
	_unterschale(koerper, kg, Vector3.ZERO, dunkel)
	_tastenfuge(koerper, kg, Vector3.ZERO, 0.0)
	# Daumenablage: flache, weit ausladende Mulde auf der linken Seite
	_kuppel(p, Vector3(0.024, 0.014, 0.075), Vector3(0.03, 0.002, -0.014), dunkel)
	# Daumenrad (horizontales Scrollen) und Vor/Zurück-Tasten über der Ablage
	var dr := Build.cylinder(p, 0.0065, 0.003, Vector3(0.03, 0.027, 0.012), Color(0.3, 0.31, 0.34))
	dr.rotation.z = -0.3
	for i in 2:
		Build.box(p, Vector3(0.004, 0.004, 0.012), Vector3(0.029, 0.027, -0.006 - i * 0.014), dunkel)
	# Metall-Scrollrad und Umschalttaste dahinter
	var hz := _hoehe(kg, 0.0, 0.03)
	_rad(koerper, Vector3(0, hz + 0.001, 0.03), 0.011, 0.0085, Color(0.68, 0.7, 0.74))
	Build.box(koerper, Vector3(0.006, 0.002, 0.006), Vector3(0, _hoehe(kg, 0, 0.012) + 0.0005, 0.012), dunkel)
	_schrift(koerper, "FEINWERK", Vector3(0, _hoehe(kg, 0, -0.035) + 0.0012, -0.035), 16, Color(0.7, 0.72, 0.75))
	return g


## Präzise Profimaus: ergonomisch, hell mit dunklen Griffflanken, sechs programmierbare Tasten,
## beleuchtetes Scrollrad.
static func _maus_profi(p: Node3D) -> Vector3:
	var g := Vector3(0.078, 0.046, 0.12)
	var hell := Color(0.82, 0.83, 0.85)
	var flanke := Color(0.32, 0.33, 0.36)
	Build.box(p, Vector3(0.045, 0.004, g.z * 0.7), Vector3(0, 0.002, 0), Color(0.18, 0.18, 0.2))
	_kuppel(p, Vector3(g.x, 0.026, g.z * 0.96), Vector3(0, 0.002, 0), flanke)   # Griffflanken
	var koerper := Node3D.new()
	koerper.rotation.z = 0.24
	koerper.position = Vector3(-0.002, 0.004, 0)
	p.add_child(koerper)
	var kg := Vector3(0.062, 0.042, g.z * 0.98)
	_kuppel(koerper, kg, Vector3.ZERO, hell)
	_unterschale(koerper, kg, Vector3.ZERO, flanke)
	_tastenfuge(koerper, kg, Vector3.ZERO, 0.0)
	var hz := _hoehe(kg, 0.0, 0.028)
	_rad(koerper, Vector3(0, hz + 0.0008, 0.028), 0.009, 0.007, Color(0.15, 0.15, 0.17))
	var ring := Build.cylinder(koerper, 0.0092, 0.0015, Vector3(0, hz + 0.0008, 0.028), Color(0.1, 0.6, 1.0))
	ring.rotation.z = PI / 2
	ring.material_override = Build.mat(Color(0.1, 0.6, 1.0), 2.0)
	# DPI-Taste hinter dem Rad
	Build.box(koerper, Vector3(0.005, 0.002, 0.008), Vector3(0, _hoehe(kg, 0, 0.01) + 0.0006, 0.01), Color(0.2, 0.2, 0.22))
	# zwei Daumentasten auf der linken Flanke
	for i in 2:
		Build.box(p, Vector3(0.004, 0.005, 0.015), Vector3(0.033, 0.022, 0.004 - i * 0.018), Color(0.2, 0.2, 0.22))
	_schrift(koerper, "KOBALT", Vector3(0, _hoehe(kg, 0, -0.032) + 0.0012, -0.032), 16, Color(0.2, 0.55, 0.9))
	return g


## Dunkle Unterschale mit Kabeltülle: flache Kuppel knapp größer als das Gehäuse, sodass eine
## umlaufende Trennfuge zwischen Ober- und Unterschale sichtbar wird.
static func _unterschale(p: Node3D, g: Vector3, basis: Vector3, col: Color) -> void:
	_kuppel(p, Vector3(g.x + 0.0012, minf(0.011, g.y * 0.3), g.z + 0.0012), basis, col)
	Build.cylinder(p, 0.0022, 0.008, basis + Vector3(0, minf(0.011, g.y * 0.3) * 0.6, g.z / 2 + 0.002), Color(0.08, 0.08, 0.09), true)


## Halbes Ellipsoid (Gehäusekuppel) mit Grundfläche bei y = pos.y.
static func _kuppel(p: Node3D, g: Vector3, pos: Vector3, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sm.is_hemisphere = true
	sm.radial_segments = 36
	sm.rings = 16
	mi.mesh = sm
	mi.scale = g
	mi.position = pos
	mi.material_override = Build.mat(col)
	p.add_child(mi)
	return mi


## Höhe der Kuppel g an Stelle (x, z).
static func _hoehe(g: Vector3, x: float, z: float) -> float:
	var q := 1.0 - pow(2 * x / g.x, 2) - pow(2 * z / g.z, 2)
	return g.y * sqrt(maxf(q, 0.0))


## Fuge zwischen linker und rechter Maustaste (vorderes Drittel bis zur Kante), folgt der Wölbung.
static func _tastenfuge(p: Node3D, g: Vector3, basis: Vector3, x: float) -> void:
	for i in 6:
		var z := g.z * (0.06 + i * 0.075)
		Build.box(p, Vector3(0.0009, 0.0012, g.z * 0.08), basis + Vector3(x, _hoehe(g, x, z) - 0.0002, z), Color(0.03, 0.03, 0.035))


## Scrollrad: Achse entlang X.
static func _rad(p: Node3D, pos: Vector3, r: float, breite: float, col: Color) -> void:
	var c := Build.cylinder(p, r, breite, pos - Vector3(0, r * 0.55, 0), col)
	c.rotation.z = PI / 2
