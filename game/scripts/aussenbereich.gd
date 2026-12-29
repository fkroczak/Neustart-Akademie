class_name Aussenbereich
extends Node3D
## Stilisierter Außenbereich vor dem Ladenlokal: Fußgängerzone mit Pflaster, Backsteinhäusern mit
## Sandstein-Erdgeschoss, Linden mit Baumscheiben, Fahrrad, Pollern und der Kirche am Kirchplatz.
## Vorbild ist eine westmünsterländische Innenstadt (Straßenansicht, Blick vom Laden die Straße hinunter).
## Koordinaten sind Weltkoordinaten: die Ladenfront liegt bei z = -5, draußen ist z < -5.
## Die Straße läuft nach −Z, Häuserzeile links (x < -8, Fassaden nach +X), Kirche rechts hinten.
## Alles ist reine Kulisse ohne Kollision; der Spieler bleibt im Laden.

const BODEN_Y := -0.06   ## Außenpflaster eine Stufe tiefer als der Ladenboden
## Render-Ebene der Außenkulisse (Bitmaske, Ebene 2). Nur sie wirft Sonnenschatten (shadow_caster_mask der
## Sonne): Die Sonne steht hinter dem Haus (+Z), der Laden liegt immer im Schatten seiner Hülle. So zeichnet
## der Renderer für die Schattenkaskaden nur die Kulisse statt jedes Bauteils in der Werkstatt.
const EBENE := 2

var _rng := RandomNumberGenerator.new()
var _fenster_glas: StandardMaterial3D


func _ready() -> void:
	_rng.seed = 51956
	_fenster_glas = StandardMaterial3D.new()
	_fenster_glas.albedo_color = Color(0.2, 0.26, 0.3)
	_fenster_glas.roughness = 0.08
	_fenster_glas.metallic = 0.4
	_boden()
	_eigenes_haus()
	_haeuserzeile_links()
	_rechte_seite()
	_kirche()
	_baeume()
	_moeblierung()
	_ebene(self)


func _ebene(n: Node) -> void:
	for c in n.get_children():
		if c is VisualInstance3D:
			(c as VisualInstance3D).layers = EBENE
		_ebene(c)


# ---------------------------------------------------------------- Boden

func _boden() -> void:
	# Pflaster der Fußgängerzone, Gehweg am Laden in Grau, dazu eine graue Rinne quer über den Platz
	Build.box_m(self, Vector3(160, 0.1, 120), Vector3(0, BODEN_Y - 0.05, -65.1), _tex("pflaster", 0.5, Color.WHITE))
	Build.box_m(self, Vector3(30, 0.012, 3.0), Vector3(0, BODEN_Y + 0.006, -6.6), _tex("pflaster_grau", 0.4, Color.WHITE))
	Build.box(self, Vector3(10.2, 0.06, 0.35), Vector3(0, BODEN_Y + 0.03, -5.25), Color(0.7, 0.66, 0.58))   # Stufe/Schwelle
	var rinne := Build.box_m(self, Vector3(0.5, 0.014, 70), Vector3(2.0, BODEN_Y + 0.007, -40), _tex("pflaster_grau", 0.25, Color.WHITE))
	rinne.rotation_degrees.y = 14


# ---------------------------------------------------------------- Häuser

## Eigenes Ladengebäude von außen: Obergeschosse über der Glasfront und Nachbarfassaden links und rechts.
func _eigenes_haus() -> void:
	var z := -5.2
	var og_unten := 3.05
	var hoehe := 6.0
	var ziegel := _tex("backstein", 0.5, Color(1.04, 1.0, 0.98))
	Build.box_m(self, Vector3(22.0, hoehe, 0.3), Vector3(0, og_unten + hoehe / 2, z + 0.05), ziegel)
	for x in [-8.0, 8.0]:
		Build.box_m(self, Vector3(6.0, og_unten - BODEN_Y, 0.3), Vector3(x, (og_unten + BODEN_Y) / 2, z + 0.05), _tex("sandstein", 0.8, Color.WHITE))
	Build.box(self, Vector3(22.2, 0.2, 0.4), Vector3(0, og_unten + hoehe, z), Color(0.9, 0.88, 0.84))
	var dach := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(8.0, 4.0, 22.2)
	dach.mesh = pm
	dach.rotation_degrees.y = 90
	dach.position = Vector3(0, og_unten + hoehe + 2.0, z + 3.8)
	dach.material_override = Build.mat(Color(0.28, 0.27, 0.28))
	add_child(dach)
	# Schattenhülle des Ladens (unsichtbar, wirft nur Schatten): Decke, Rück- und Seitenwände wie in main.gd
	for h in [[Vector3(10.4, 0.2, 9.4), Vector3(0, 3.14, -0.5)], [Vector3(10.4, 3.2, 0.2), Vector3(0, 1.6, 4.1)],
			[Vector3(0.2, 3.2, 9.4), Vector3(5.1, 1.6, -0.5)], [Vector3(0.2, 3.2, 9.4), Vector3(-5.1, 1.6, -0.5)]]:
		var hm := Build.box(self, h[0], h[1], Color.BLACK)
		hm.name = "Schattenhuelle"
		hm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	var front := Node3D.new()
	front.position = Vector3(0, 0, z - 0.1)
	front.rotation_degrees.y = 180
	add_child(front)
	for g in 2:
		for k in 9:
			_fenster(front, Vector3(-9.6 + k * 2.4, og_unten + 1.4 + g * 3.0, 0), Vector2(1.05, 1.6))
	Build.box_m(self, Vector3(10.4, 0.3, 0.35), Vector3(0, og_unten, z - 0.1), _tex("sandstein", 0.8, Color.WHITE))
	# Ladenschild außen über der Glasfront
	Build.box(self, Vector3(5.2, 0.42, 0.06), Vector3(0.6, 2.74, z - 0.12), Color(0.18, 0.3, 0.48))
	var schild := Build.label(self, "NEUSTART-AKADEMIE · IT-Systemhaus", Vector3(0.6, 2.74, z - 0.16), 80, Color(1, 1, 1), 0.0028)
	schild.rotation_degrees.y = 180


func _haeuserzeile_links() -> void:
	# [Breite, Geschosse, Ziegeltönung, Arkade im EG, verputzt]; Fassaden zeigen nach +X
	var zeile := [
		[6.5, 3, Color(0.95, 0.94, 0.9), false, true],
		[9.0, 3, Color(1.0, 1.0, 1.0), true],
		[7.5, 3, Color(1.08, 0.98, 0.95), true],
		[6.0, 4, Color(0.9, 0.95, 1.0), false],
		[8.0, 3, Color(1.0, 0.92, 0.88), true],
		[7.0, 2, Color(1.1, 1.05, 1.0), false],
		[9.0, 3, Color(0.95, 0.9, 0.9), false],
	]
	var z := -5.5
	for i in zeile.size():
		var d: Array = zeile[i]
		var breite: float = d[0]
		var mitte := z - breite / 2
		# leichter Versatz der Bauflucht wie in einer gewachsenen Altstadt
		_haus(Vector3(-9.0 - (i % 2) * 0.3, BODEN_Y, mitte), 90.0, breite, d[1], d[2], d[3], 3.6, d.size() > 4)
		z -= breite


func _rechte_seite() -> void:
	# Zwei Häuser rechts vorne, danach öffnet sich der Kirchplatz
	_haus(Vector3(11.5, BODEN_Y, -10.0), -90.0, 8.0, 3, Color(0.92, 0.95, 1.0), false)
	_haus(Vector3(11.8, BODEN_Y, -18.0), -90.0, 8.0, 2, Color(1.05, 1.0, 0.95), true)
	# Häuser am Ende der Straße (Fassaden nach +Z)
	var x := -14.0
	for i in 3:
		var b := 7.0 + (i % 2) * 1.5
		_haus(Vector3(x + b / 2, BODEN_Y, -62.0), 0.0, b, 3 + (i % 2), Color(1.0, 0.95 + i * 0.02, 0.92), i == 1)
		x += b
	# Tor und Zaun zum Kirchgarten (wie im Vorbild hinten mittig)
	for i in 14:
		Build.box(self, Vector3(0.05, 1.2, 0.05), Vector3(1.0 + i * 0.35, BODEN_Y + 0.6, -36.0), Color(0.12, 0.12, 0.13))
	for y in [0.3, 1.1]:
		Build.box(self, Vector3(4.8, 0.05, 0.05), Vector3(3.3, BODEN_Y + y, -36.0), Color(0.12, 0.12, 0.13))


## Ein Stadthaus. pos = Mitte der Fassade am Boden, rot_y = Drehung (0 = Fassade nach +Z).
## Lokal: Fassade bei z = 0, Baukörper nach −Z, Breite entlang X.
func _haus(pos: Vector3, rot_y: float, breite: float, geschosse: int, toenung: Color, arkade: bool,
		eg_hoehe := 3.6, verputzt := false) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	n.rotation_degrees.y = rot_y
	add_child(n)
	var tiefe := 10.0
	var og := 3.0
	var hoehe := eg_hoehe + og * (geschosse - 1)
	var ziegel := _tex("backstein", 0.5, toenung) if not verputzt else Build.mat(toenung)
	var sand := _tex("sandstein", 0.8, Color(0.85, 0.82, 0.78))
	# Baukörper: EG Sandstein (bei Arkaden 1,5 m zurückgesetzt), darüber Ziegel
	var rueck := 1.5 if arkade else 0.0
	Build.box_m(n, Vector3(breite, eg_hoehe, tiefe - rueck), Vector3(0, eg_hoehe / 2, -tiefe / 2 - rueck / 2), sand if not verputzt else ziegel)
	if arkade:
		Build.box(n, Vector3(breite, 0.05, rueck), Vector3(0, eg_hoehe - 0.15, -rueck / 2), Color(0.62, 0.6, 0.56))
	Build.box_m(n, Vector3(breite, hoehe - eg_hoehe, tiefe), Vector3(0, eg_hoehe + (hoehe - eg_hoehe) / 2, -tiefe / 2), ziegel)
	# Gesims über dem EG und Traufgesims
	Build.box_m(n, Vector3(breite + 0.1, 0.25, 0.25), Vector3(0, eg_hoehe, 0.05), sand)
	Build.box(n, Vector3(breite + 0.3, 0.2, 0.45), Vector3(0, hoehe, 0.1), Color(0.9, 0.88, 0.84))
	# Satteldach, First parallel zur Fassade
	var dach := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(tiefe + 0.8, 3.6 + _rng.randf() * 1.2, breite + 0.2)
	dach.mesh = pm
	dach.rotation_degrees.y = 90
	dach.position = Vector3(0, hoehe + pm.size.y / 2, -tiefe / 2)
	dach.material_override = Build.mat(Color(0.28, 0.27, 0.28) if _rng.randf() < 0.6 else Color(0.45, 0.25, 0.2))
	n.add_child(dach)
	# Gaube
	if breite > 6.5:
		Build.box(n, Vector3(1.6, 1.4, 1.5), Vector3(0, hoehe + 1.0, -1.4), Color(0.28, 0.27, 0.28))
		Build.box(n, Vector3(1.0, 0.8, 0.02), Vector3(0, hoehe + 1.0, -0.64), Color(0.95, 0.95, 0.95))
		Build.box_m(n, Vector3(0.86, 0.66, 0.02), Vector3(0, hoehe + 1.0, -0.62), _fenster_glas)
	# Fenster in den Obergeschossen
	var anzahl := maxi(2, int(breite / 1.9))
	var abstand := breite / anzahl
	for g in range(1, geschosse):
		var y := eg_hoehe + og * (g - 1) + 1.55
		for k in anzahl:
			_fenster(n, Vector3(-breite / 2 + abstand * (k + 0.5), y, 0), Vector2(1.05, 1.6))
	# Erdgeschoss: Arkade mit Sandsteinpfeilern oder Schaufenster
	if arkade:
		var pfeiler := maxi(3, int(breite / 2.6) + 1)
		for k in pfeiler:
			var x := -breite / 2 + 0.3 + k * (breite - 0.6) / (pfeiler - 1)
			Build.box_m(n, Vector3(0.6, eg_hoehe - 0.1, 0.6), Vector3(x, (eg_hoehe - 0.1) / 2, -0.3), sand)
		# zurückgesetzte, dunkle Ladenzone mit großen Scheiben
		for k in pfeiler - 1:
			var x := -breite / 2 + 0.3 + (k + 0.5) * (breite - 0.6) / (pfeiler - 1)
			_fenster(n, Vector3(x, 1.5, -rueck), Vector2((breite - 0.6) / (pfeiler - 1) - 1.0, 2.2))
		Build.box(n, Vector3(breite - 0.2, 0.02, 1.4), Vector3(0, 0.012, -0.75), Color(0.55, 0.53, 0.5))
	else:
		for k in anzahl:
			var x := -breite / 2 + abstand * (k + 0.5)
			if k == anzahl - 1 and not verputzt:
				# Hauseingang
				Build.box(n, Vector3(1.1, 2.3, 0.08), Vector3(x, 1.15, 0.0), Color(0.3, 0.2, 0.14))
				Build.box(n, Vector3(1.3, 0.12, 0.4), Vector3(x, 0.06, 0.15), Color(0.7, 0.66, 0.58))
			else:
				_fenster(n, Vector3(x, 1.6, 0), Vector2(1.3, 2.0), 0.35)
	return n


## Fenster mit weißem Rahmen, Kämpfer und Sandstein-Fensterbank; p = Mitte auf der Fassade.
func _fenster(n: Node3D, p: Vector3, groesse: Vector2, bruestung := 0.0) -> void:
	var weiss := Color(0.95, 0.95, 0.94)
	Build.box(n, Vector3(groesse.x, groesse.y, 0.06), p + Vector3(0, 0, 0.01), weiss)
	Build.box_m(n, Vector3(groesse.x - 0.12, groesse.y - 0.12, 0.06), p + Vector3(0, 0, 0.025), _fenster_glas)
	Build.box(n, Vector3(0.05, groesse.y - 0.1, 0.07), p + Vector3(0, 0, 0.03), weiss)
	Build.box(n, Vector3(groesse.x - 0.1, 0.05, 0.07), p + Vector3(0, groesse.y * 0.2, 0.03), weiss)
	Build.box(n, Vector3(groesse.x + 0.16, 0.07, 0.18), p + Vector3(0, -groesse.y / 2 - 0.04, 0.08), Color(0.82, 0.77, 0.66))
	if bruestung > 0.0:
		Build.box(n, Vector3(groesse.x, bruestung, 0.04), p + Vector3(0, -groesse.y / 2 - 0.08 - bruestung / 2, 0.02), Color(0.7, 0.64, 0.52))


# ---------------------------------------------------------------- Kirche

## Gotische Hallenkirche aus hellem Sandstein: Westturm mit Spitzhelm, Langhaus mit Maßwerkfenstern.
func _kirche() -> void:
	var k := Node3D.new()
	k.position = Vector3(17.0, BODEN_Y, -40.0)
	add_child(k)
	var stein := _tex("sandstein", 1.2, Color(0.88, 0.86, 0.82))
	# Langhaus (Achse entlang −Z), Westseite zeigt zum Platz (+Z)
	var lb := 13.0
	var lh := 13.0
	var ll := 30.0
	Build.box_m(k, Vector3(lb, lh, ll), Vector3(0, lh / 2, -ll / 2 - 4), stein)
	var dach := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(lb + 0.6, 9.0, ll + 0.4)
	dach.mesh = pm
	dach.position = Vector3(0, lh + 4.5, -ll / 2 - 4)
	dach.material_override = Build.mat(Color(0.3, 0.33, 0.36))
	k.add_child(dach)
	# Strebepfeiler und Spitzbogenfenster an der Platzseite (−X)
	for i in 6:
		var z := -6.5 - i * 4.8
		Build.box_m(k, Vector3(1.2, lh - 2, 0.9), Vector3(-lb / 2 - 0.5, (lh - 2) / 2, z - 2.4), stein)
		_spitzbogen(k, Vector3(-lb / 2 - 0.02, 6.0, z), 1.8, 7.5, -90.0)
	# Westturm
	var tb := 7.0
	var th := 34.0
	Build.box_m(k, Vector3(tb, th, tb), Vector3(0, th / 2, 0), stein)
	for y in [th * 0.35, th * 0.7, th]:
		Build.box_m(k, Vector3(tb + 0.4, 0.4, tb + 0.4), Vector3(0, y, 0), stein)
	for ecke in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1)]:
		Build.box_m(k, Vector3(0.9, th * 0.9, 0.9), Vector3(ecke.x * (tb / 2 + 0.2), th * 0.45, ecke.y * (tb / 2 + 0.2)), stein)
	# Turmhelm (achteckige Spitze) mit Kreuz
	var helm := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.05
	cm.bottom_radius = tb * 0.62
	cm.height = 22.0
	cm.radial_segments = 8
	helm.mesh = cm
	helm.position = Vector3(0, th + 11.0, 0)
	helm.material_override = Build.mat(Color(0.3, 0.36, 0.38))
	k.add_child(helm)
	Build.box(k, Vector3(0.15, 2.0, 0.15), Vector3(0, th + 23.0, 0), Color(0.75, 0.62, 0.3))
	Build.box(k, Vector3(1.0, 0.15, 0.15), Vector3(0, th + 23.4, 0), Color(0.75, 0.62, 0.3))
	# Portal, großes Westfenster, Schallarkaden und Uhren
	_spitzbogen(k, Vector3(0, 1.8, tb / 2 + 0.02), 2.4, 3.6, 0.0, Color(0.35, 0.22, 0.15))
	_spitzbogen(k, Vector3(0, 10.0, tb / 2 + 0.02), 2.6, 7.0, 0.0)
	for seite in [[Vector3(0, 0, tb / 2 + 0.02), 0.0], [Vector3(-tb / 2 - 0.02, 0, 0), -90.0]]:
		var p: Vector3 = seite[0]
		for dx in [-1.1, 1.1]:
			var off := Vector3(dx, 0, 0).rotated(Vector3.UP, deg_to_rad(seite[1]))
			_spitzbogen(k, p + off + Vector3(0, 26.5, 0), 0.9, 4.0, seite[1])
		_uhr(k, p + Vector3(0, 30.5, 0), seite[1])
	# Chor-Abschluss hinten
	Build.box_m(k, Vector3(lb - 3, lh - 1, 4), Vector3(0, (lh - 1) / 2, -ll - 5.5), stein)


## Spitzbogenfenster: Rechteck plus aufgesetzte Spitze (um 45° gedrehtes Quadrat), mit Mittelpfosten.
func _spitzbogen(n: Node3D, p: Vector3, b: float, h: float, rot_y: float, farbe := Color(0.16, 0.2, 0.24)) -> void:
	var f := Node3D.new()
	f.position = p
	f.rotation_degrees.y = rot_y
	n.add_child(f)
	var rand := Color(0.78, 0.74, 0.64)
	Build.box(f, Vector3(b + 0.3, h + 0.15, 0.05), Vector3(0, h / 2 - 0.1, 0), rand)
	Build.box(f, Vector3(b, h, 0.08), Vector3(0, h / 2, 0.01), farbe)
	var spitze := Build.box(f, Vector3(b * 0.7071, b * 0.7071, 0.08), Vector3(0, h, 0.01), farbe)
	spitze.rotation_degrees.z = 45
	var spitze_r := Build.box(f, Vector3(b * 0.7071 + 0.2, b * 0.7071 + 0.2, 0.05), Vector3(0, h, 0), rand)
	spitze_r.rotation_degrees.z = 45
	if b > 1.2:
		Build.box(f, Vector3(0.1, h + b * 0.3, 0.1), Vector3(0, h / 2 + b * 0.15, 0.04), rand)
		Build.box(f, Vector3(b, 0.1, 0.1), Vector3(0, h * 0.6, 0.04), rand)


func _uhr(n: Node3D, p: Vector3, rot_y: float) -> void:
	var u := Node3D.new()
	u.position = p
	u.rotation_degrees.y = rot_y
	n.add_child(u)
	Build.cylinder(u, 1.1, 0.1, Vector3.ZERO, Color(0.2, 0.25, 0.3), true)
	Build.cylinder(u, 0.95, 0.12, Vector3.ZERO, Color(0.85, 0.8, 0.6), true)
	var z := Build.box(u, Vector3(0.08, 0.7, 0.04), Vector3(0.12, 0.3, 0.08), Color(0.1, 0.1, 0.1))
	z.rotation_degrees.z = -20
	Build.box(u, Vector3(0.1, 0.5, 0.04), Vector3(-0.2, -0.1, 0.08), Color(0.1, 0.1, 0.1)).rotation_degrees.z = -120


# ---------------------------------------------------------------- Bäume und Möblierung

func _baeume() -> void:
	# Linden mit Baumscheiben; die vordere steht wie im Vorbild direkt vor dem Fenster
	for p in [Vector3(-3.2, 0, -10.5), Vector3(5.5, 0, -24.0), Vector3(8.5, 0, -31.0), Vector3(-5.0, 0, -30.0), Vector3(3.0, 0, -45.0)]:
		_baum(p + Vector3(0, BODEN_Y, 0))


func _baum(p: Vector3) -> void:
	var b := Node3D.new()
	b.position = p
	add_child(b)
	# Baumscheibe (Gusseisen-Gitter) mit Erde
	Build.cylinder(b, 1.0, 0.03, Vector3(0, 0.015, 0), Color(0.15, 0.15, 0.16))
	Build.cylinder(b, 0.95, 0.035, Vector3(0, 0.015, 0), Color(0.22, 0.2, 0.16))
	for i in 8:
		var s := Build.box(b, Vector3(1.9, 0.04, 0.04), Vector3(0, 0.025, 0), Color(0.12, 0.12, 0.13))
		s.rotation_degrees.y = i * 22.5
	Build.cylinder(b, 0.3, 0.06, Vector3(0, 0.03, 0), Color(0.25, 0.35, 0.18))
	# Stamm, leicht konisch, mit drei Hauptästen
	var stamm := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.1
	cm.bottom_radius = 0.17
	cm.height = 4.2
	cm.radial_segments = 10
	stamm.mesh = cm
	stamm.position.y = 2.1
	stamm.material_override = Build.mat(Color(0.33, 0.29, 0.24))
	b.add_child(stamm)
	for i in 3:
		var ast := Build.cylinder(b, 0.06, 2.2, Vector3.ZERO, Color(0.33, 0.29, 0.24))
		var w := deg_to_rad(i * 120.0 + _rng.randf() * 40)
		ast.rotation = Vector3(0, w, deg_to_rad(30))
		ast.position = Vector3(0, 4.6, 0) + Vector3(-sin(deg_to_rad(30)) * 1.1, 0, 0).rotated(Vector3.UP, w)
	# Krone aus Blattbüscheln in mehreren Grüntönen
	for i in 16:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = _rng.randf_range(1.0, 1.6)
		sm.height = sm.radius * 1.7
		sm.radial_segments = 10
		sm.rings = 5
		mi.mesh = sm
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(0.2, 2.0)
		mi.position = Vector3(cos(a) * r, _rng.randf_range(4.8, 8.0), sin(a) * r)
		mi.material_override = Build.mat(Color(0.3, 0.48, 0.2).lerp(Color(0.48, 0.6, 0.25), _rng.randf()) * _rng.randf_range(0.8, 1.05))
		b.add_child(mi)


func _moeblierung() -> void:
	var y := BODEN_Y
	# Poller
	for p in [Vector3(4.5, y, -23.0), Vector3(6.0, y, -21.5), Vector3(-1.5, y, -16.0)]:
		Build.cylinder(self, 0.08, 0.9, p + Vector3(0, 0.45, 0), Color(0.15, 0.15, 0.16))
		Build.cylinder(self, 0.085, 0.08, p + Vector3(0, 0.8, 0), Color(0.75, 0.75, 0.72))
	# Fahrrad am Haus links (wie im Vorbild)
	_fahrrad(Vector3(-7.9, y, -9.0), 80.0)
	_fahrrad(Vector3(-7.9, y, -13.5), 95.0)
	# Zeitungsstapel auf Palette vor dem Eckhaus
	Build.box(self, Vector3(0.8, 0.12, 1.2), Vector3(-8.2, y + 0.06, -6.9), Color(0.6, 0.48, 0.32))
	Build.box(self, Vector3(0.7, 0.5, 1.1), Vector3(-8.2, y + 0.37, -6.9), Color(0.85, 0.85, 0.82))
	Build.box(self, Vector3(0.3, 0.25, 0.02), Vector3(-7.84, y + 0.45, -6.9), Color(0.95, 0.75, 0.1)).rotation_degrees.y = 90
	# Straßenlaternen
	for p in [Vector3(2.5, y, -14.0), Vector3(-6.5, y, -38.0), Vector3(9.0, y, -12.0)]:
		Build.cylinder(self, 0.06, 4.0, p + Vector3(0, 2.0, 0), Color(0.18, 0.2, 0.22))
		Build.box(self, Vector3(0.36, 0.5, 0.36), p + Vector3(0, 4.2, 0), Color(0.18, 0.2, 0.22))
		Build.box(self, Vector3(0.28, 0.36, 0.28), p + Vector3(0, 4.2, 0), Color(0.95, 0.9, 0.75), 0.4)
	# Sitzbank am Kirchplatz
	for p in [Vector3(7.5, y, -27.0)]:
		Build.box_m(self, Vector3(1.8, 0.06, 0.45), p + Vector3(0, 0.45, 0), Tex.mat("wood", 0.5))
		Build.box_m(self, Vector3(1.8, 0.4, 0.05), p + Vector3(0, 0.7, -0.22), Tex.mat("wood", 0.5))
		for dx in [-0.75, 0.75]:
			Build.box(self, Vector3(0.06, 0.45, 0.45), p + Vector3(dx, 0.22, 0), Color(0.15, 0.15, 0.16))
	# Straßenschild „Kirchplatz“
	var s := Vector3(10.0, y, -30.0)
	Build.cylinder(self, 0.04, 2.6, s + Vector3(0, 1.3, 0), Color(0.6, 0.6, 0.62))
	Build.box(self, Vector3(1.3, 0.28, 0.03), s + Vector3(0, 2.45, 0), Color(0.95, 0.95, 0.95))
	var sl := Build.label(self, "Kirchplatz", s + Vector3(0, 2.45, 0.02), 64, Color(0.1, 0.1, 0.12), 0.003)
	sl.rotation_degrees.y = 0


func _fahrrad(p: Vector3, rot_y: float) -> void:
	var f := Node3D.new()
	f.position = p
	f.rotation_degrees.y = rot_y
	add_child(f)
	var schwarz := Color(0.1, 0.1, 0.11)
	for x in [-0.52, 0.52]:
		var rad := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.3
		tm.outer_radius = 0.35
		tm.rings = 16
		tm.ring_segments = 6
		rad.mesh = tm
		rad.rotation_degrees.x = 90
		rad.position = Vector3(x, 0.35, 0)
		rad.material_override = Build.mat(schwarz)
		f.add_child(rad)
	var rahmen := Color(0.15, 0.17, 0.2)
	for spec in [[Vector3(0.6, 0.04, 0.04), Vector3(0.0, 0.62, 0), 0.0], [Vector3(0.7, 0.04, 0.04), Vector3(-0.05, 0.48, 0), 40.0],
			[Vector3(0.5, 0.04, 0.04), Vector3(-0.3, 0.5, 0), -70.0], [Vector3(0.5, 0.04, 0.04), Vector3(0.45, 0.55, 0), 70.0]]:
		Build.box(f, spec[0], spec[1], rahmen).rotation_degrees.z = spec[2]
	Build.box(f, Vector3(0.24, 0.05, 0.1), Vector3(-0.32, 0.82, 0), schwarz)
	Build.box(f, Vector3(0.04, 0.04, 0.5), Vector3(0.38, 0.85, 0), schwarz)
	Build.box(f, Vector3(0.3, 0.2, 0.25), Vector3(0.55, 0.72, 0), Color(0.12, 0.12, 0.12))   # Lenkerkorb


## Gekachelte Textur mit eigener Tönung (Kopie, damit der Cache von Tex unverändert bleibt).
func _tex(kind: String, kachel: float, toenung: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = Tex.mat(kind, kachel)
	if toenung == Color.WHITE:
		return m
	var k := m.duplicate() as StandardMaterial3D
	k.albedo_color = toenung
	return k
