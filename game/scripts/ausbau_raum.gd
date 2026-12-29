class_name AusbauRaum
extends Node3D
## Baut die gekauften Ausbau-Teile (WerkstattAusbau) in den Laden: Annahmeplatz am Tresen,
## Messplatz an der linken Werkstattwand, Azubi-Arbeitsplatz und Kleinteilemagazin an der
## rechten Werkstattwand, Deko im Kundenbereich. Weltkoordinaten (Knoten ohne Versatz).
## Jedes Teil ist ein Clickable in eigenen lokalen Koordinaten: Vorderseite −Z, Fuß bei y = 0;
## die Drehung um Y bringt −Z in den Raum. aufbauen() baut nach jedem Kauf alles neu.

const TRESEN := 1.05          ## Oberkante Tresen (main.COUNTER_TOP)
const MESSPLATZ := Vector3(-4.66, 0, 0.03)   ## neben Rack 01; z 2,95 … 3,85 ist die Tür zum Serverraum
const MESS_TOP := 0.9

var teile := {}   ## id -> Clickable (bei mehreren Teilen das erste)
var _glas: StandardMaterial3D
var _flaeche := false   ## Messtisch schon in Game.surfaces


func _ready() -> void:
	add_to_group("ausbau_raum")
	_glas = StandardMaterial3D.new()
	_glas.albedo_color = Color(0.75, 0.88, 0.95, 0.16)
	_glas.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glas.roughness = 0.05
	aufbauen()


## Alle gekauften Teile neu aufbauen (nach einem Kauf im Shop).
func aufbauen() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	teile.clear()
	var gekauft := WerkstattAusbau.alle_gekauften()
	if gekauft.any(func(id): return WerkstattAusbau.daten(str(id)).get("bereich", "") == "messgeraet"):
		_messtisch()
	var slot := 0
	for a in WerkstattAusbau.KATALOG:
		var id: String = a["id"]
		if not id in gekauft:
			continue
		match id:
			"annahmeplatz": _annahmeplatz()
			"teilemagazin": _teilemagazin()
			"azubi_platz": _azubi_platz()
			"kaffee": _kaffee()
			"sitzecke": _sitzecke()
			"pflanzen": _pflanzen()
			"leuchtschild": _leuchtschild()
			"vitrine": _vitrine()
			_:
				if a["bereich"] == "messgeraet":
					_messgeraet(id, slot)
					slot += 1


## Clickable für ein Teil: [F] zeigt Beschreibung und Wirkung.
func _teil(id: String, pos: Vector3, rot_y: float, groesse: Vector3, mitte: Vector3) -> Clickable:
	var a := WerkstattAusbau.daten(id)
	var c := Clickable.new()
	c.name = "Ausbau_" + id
	c.display_name = a["name"]
	c.position = pos
	c.rotation.y = rot_y
	add_child(c)
	Build.collider(c, groesse, mitte)
	c.inspect_text = "%s\n%s\nWirkung: %s" % [a["name"], a["info"], a["effekt"]]
	var n: String = a["name"]
	var e: String = a["effekt"]
	c.prompt_cb = func(_p): return "%s – [F] ansehen" % n
	c.on_interact = func(_p): Game.msg("%s: %s" % [n, e])
	if not teile.has(id):
		teile[id] = c
	return c


# ---------------------------------------------------------------- Arbeitsplätze

## Rechte Tresenseite: Bildschirm für den Mitarbeiter (zeigt nach +Z), Kundenmonitor (nach −Z),
## Kartenterminal und Barcode-Scanner. Lokal = Welt (keine Drehung).
func _annahmeplatz() -> void:
	var c := _teil("annahmeplatz", Vector3(1.55, TRESEN, -3.1), 0.0, Vector3(0.7, 0.5, 0.45), Vector3(0, 0.25, 0.05))
	var schwarz := Color(0.08, 0.08, 0.09)
	# Mitarbeiter-Monitor
	Build.box(c, Vector3(0.05, 0.17, 0.05), Vector3(0, 0.085, -0.04), schwarz)
	Build.box(c, Vector3(0.2, 0.012, 0.16), Vector3(0, 0.006, -0.04), schwarz)
	Build.box(c, Vector3(0.5, 0.3, 0.03), Vector3(0, 0.32, 0.0), schwarz)
	Build.box(c, Vector3(0.46, 0.26, 0.005), Vector3(0, 0.32, 0.018), Color(0.2, 0.45, 0.6), 0.6)
	var l := Build.label(c, "Ticketsystem\nAnnahme 2 · Kundenansicht an", Vector3(0, 0.32, 0.022), 30, Color(1, 1, 1), 0.0009)
	l.rotation_degrees.y = 0
	# Kundenmonitor (klein, zur Kundschaft)
	Build.box(c, Vector3(0.03, 0.12, 0.03), Vector3(0.36, 0.06, -0.15), schwarz)
	Build.box(c, Vector3(0.26, 0.17, 0.02), Vector3(0.36, 0.17, -0.16), schwarz)
	Build.box(c, Vector3(0.24, 0.15, 0.004), Vector3(0.36, 0.17, -0.172), Color(0.25, 0.5, 0.45), 0.6)
	var k := Build.label(c, "Ihr Auftrag\nFehlerbild · Kostenrahmen\nBitte bestätigen", Vector3(0.36, 0.17, -0.175), 22, Color(1, 1, 1), 0.0008)
	k.rotation_degrees.y = 180
	# Kartenterminal
	Build.box(c, Vector3(0.08, 0.03, 0.16), Vector3(-0.32, 0.015, -0.18), Color(0.15, 0.15, 0.17))
	Build.box(c, Vector3(0.06, 0.004, 0.05), Vector3(-0.32, 0.032, -0.22), Color(0.3, 0.55, 0.65), 0.5)
	for i in 3:
		for j in 3:
			Build.box(c, Vector3(0.014, 0.004, 0.01), Vector3(-0.34 + i * 0.02, 0.032, -0.17 + j * 0.018), Color(0.6, 0.6, 0.62))
	# Barcode-Scanner in der Halterung
	Build.box(c, Vector3(0.07, 0.02, 0.07), Vector3(-0.2, 0.01, 0.12), schwarz)
	Build.box(c, Vector3(0.035, 0.12, 0.035), Vector3(-0.2, 0.07, 0.12), Color(0.95, 0.75, 0.1))
	Build.box(c, Vector3(0.05, 0.03, 0.06), Vector3(-0.2, 0.14, 0.1), Color(0.95, 0.75, 0.1))
	Build.box(c, Vector3(0.03, 0.012, 0.002), Vector3(-0.2, 0.14, 0.069), Color(1, 0.2, 0.15), 1.2)


## Rechte Werkstattwand zwischen Ersatzteillager und Shop-Pult: Lochblech mit 4 × 4 Sichtlagerkästen.
func _teilemagazin() -> void:
	var c := _teil("teilemagazin", Vector3(4.95, 0.95, 2.52), PI / 2, Vector3(0.66, 0.7, 0.2), Vector3(0, 0.33, -0.08))
	Build.box(c, Vector3(0.64, 0.66, 0.02), Vector3(0, 0.31, -0.01), Color(0.55, 0.57, 0.6))
	var farben := [Color(0.15, 0.35, 0.7), Color(0.8, 0.15, 0.12), Color(0.95, 0.75, 0.1), Color(0.2, 0.55, 0.3)]
	var texte := [["6-32", "M3", "M2", "M3,5"], ["Absta.", "Binder", "Jumper", "Clips"], ["Füße", "Pads", "Kappen", "Sich."], ["Kabel", "Adapter", "Tüllen", "Diverses"]]
	for r in 4:
		for s_ in 4:
			var p := Vector3(-0.24 + s_ * 0.16, 0.06 + r * 0.155, -0.075)
			Build.box(c, Vector3(0.14, 0.12, 0.13), p, farben[r])
			Build.box(c, Vector3(0.12, 0.05, 0.004), p + Vector3(0, 0.0, -0.066), Color(0.92, 0.92, 0.9))
			var t := Build.label(c, texte[r][s_], p + Vector3(0, 0, -0.07), 22, Color(0.15, 0.15, 0.18), 0.0008)
			t.rotation_degrees.y = 180
	var titel := Build.label(c, "Kleinteile", Vector3(0, 0.67, -0.025), 40, Color(0.2, 0.2, 0.25), 0.0014)
	titel.rotation_degrees.y = 180


## Rechte Werkstattwand vor dem Whiteboard: Schreibtisch mit zwei Monitoren, Stuhl, Geräteablage.
func _azubi_platz() -> void:
	var c := _teil("azubi_platz", Vector3(4.6, 0, -0.2), PI / 2, Vector3(1.3, 0.78, 0.66), Vector3(0, 0.39, 0.0))
	var grau := Color(0.3, 0.31, 0.34)
	var schwarz := Color(0.08, 0.08, 0.09)
	Build.box_m(c, Vector3(1.3, 0.03, 0.66), Vector3(0, 0.735, 0), Tex.mat("wood", 0.5))
	for dx in [-0.62, 0.62]:
		Build.box(c, Vector3(0.04, 0.72, 0.6), Vector3(dx, 0.36, 0), grau)
	Build.box(c, Vector3(1.2, 0.3, 0.02), Vector3(0, 0.55, 0.3), grau)
	# Zwei Monitore an der Wandseite
	for dx in [-0.27, 0.27]:
		Build.box(c, Vector3(0.05, 0.12, 0.05), Vector3(dx, 0.81, 0.2), schwarz)
		Build.box(c, Vector3(0.52, 0.31, 0.03), Vector3(dx, 1.0, 0.2), schwarz)
		Build.box(c, Vector3(0.49, 0.28, 0.004), Vector3(dx, 1.0, 0.184), Color(0.16, 0.36, 0.5) if dx < 0 else Color(0.2, 0.42, 0.35), 0.6)
	var l := Build.label(c, "Updates · Datenübernahme\nNeugeräte einrichten", Vector3(-0.27, 1.0, 0.181), 24, Color(1, 1, 1), 0.0009)
	l.rotation_degrees.y = 180
	var l2 := Build.label(c, "Ticket-Liste\n3 Kleinaufträge offen", Vector3(0.27, 1.0, 0.181), 24, Color(1, 1, 1), 0.0009)
	l2.rotation_degrees.y = 180
	# Tastatur, Maus, Notebook in Arbeit
	Build.box(c, Vector3(0.44, 0.02, 0.14), Vector3(0, 0.76, -0.1), Color(0.12, 0.12, 0.13))
	Build.box(c, Vector3(0.06, 0.02, 0.1), Vector3(0.32, 0.76, -0.1), Color(0.12, 0.12, 0.13))
	Build.box(c, Vector3(0.34, 0.02, 0.24), Vector3(-0.5, 0.76, -0.12), Color(0.6, 0.62, 0.65))
	var zettel := Build.label(c, "WS-0412 · Datenübernahme", Vector3(-0.5, 0.772, -0.12), 18, Color(0.95, 0.9, 0.4), 0.0008)
	zettel.rotation_degrees.x = -90
	zettel.rotation_degrees.z = 180
	# Bürostuhl (vor dem Tisch, ohne Kollision im Durchgang)
	var s := Vector3(0.05, 0, -0.55)
	Build.cylinder(c, 0.24, 0.03, s + Vector3(0, 0.06, 0), schwarz)
	Build.cylinder(c, 0.025, 0.36, s + Vector3(0, 0.25, 0), Color(0.5, 0.5, 0.52))
	Build.box(c, Vector3(0.46, 0.07, 0.44), s + Vector3(0, 0.46, 0), Color(0.18, 0.28, 0.45))
	Build.box(c, Vector3(0.44, 0.5, 0.06), s + Vector3(0, 0.75, -0.22), Color(0.18, 0.28, 0.45))
	# Namensschild an der Tischkante
	Build.box(c, Vector3(0.3, 0.06, 0.004), Vector3(0.4, 0.7, -0.332), Color(0.3, 0.42, 0.58))
	var schild := Build.label(c, "AZUBI-PLATZ", Vector3(0.4, 0.7, -0.335), 32, Color(1, 1, 1), 0.0011)
	schild.rotation_degrees.y = 180


# ---------------------------------------------------------------- Messgeräte

## Messtisch an der linken Werkstattwand hinten (Vorderseite zeigt in den Raum, +X).
func _messtisch() -> void:
	var t := Node3D.new()
	t.name = "Messtisch"
	t.position = MESSPLATZ
	t.rotation.y = -PI / 2
	add_child(t)
	var grau := Color(0.3, 0.42, 0.58)
	var sb := Build.solid(t, Vector3(1.1, 0.04, 0.6), Vector3(0, MESS_TOP - 0.02, 0), Color(0.2, 0.22, 0.25))
	sb.get_child(0).material_override = Build.mat(Color(0.18, 0.32, 0.3))   # ESD-Matte
	for dx in [-0.52, 0.52]:
		Build.box(t, Vector3(0.05, MESS_TOP - 0.04, 0.56), Vector3(dx, (MESS_TOP - 0.04) / 2, 0), grau)
	Build.box(t, Vector3(1.1, 0.03, 0.25), Vector3(0, 0.15, 0), grau)
	Build.box(t, Vector3(0.36, 0.07, 0.004), Vector3(0, MESS_TOP - 0.08, -0.302), Color(0.95, 0.8, 0.1))
	var l := Build.label(t, "MESSPLATZ", Vector3(0, MESS_TOP - 0.08, -0.305), 40, Color(0.1, 0.1, 0.1), 0.0012)
	l.rotation_degrees.y = 180
	if _flaeche:
		return
	_flaeche = true
	var mi := global_transform * MESSPLATZ
	Game.surfaces.append([Rect2(mi.x - 0.3, mi.z - 0.55, 0.6, 1.1), MESS_TOP])


## Messgerät auf dem Messtisch, slot = Platz von links (aus Sicht des Spielers vor dem Tisch).
func _messgeraet(id: String, slot: int) -> void:
	# Tisch-lokal: x von +0.4 (links aus Spielersicht) nach −0.4; um −90° gedreht zeigt lokal +X nach +Z
	var lx := 0.4 - slot * 0.2
	var welt := MESSPLATZ + Vector3(0, MESS_TOP, lx)
	var c := _teil(id, welt, -PI / 2, Vector3(0.16, 0.2, 0.2), Vector3(0, 0.1, 0))
	var schwarz := Color(0.1, 0.1, 0.11)
	match id:
		"lastpruefer":
			Build.box(c, Vector3(0.16, 0.1, 0.2), Vector3(0, 0.05, 0), Color(0.75, 0.76, 0.78))
			Build.box(c, Vector3(0.12, 0.04, 0.004), Vector3(0, 0.065, -0.102), Color(0.2, 0.3, 0.2), 0.6)
			var d := Build.label(c, "12.08 V", Vector3(0, 0.065, -0.105), 28, Color(0.6, 1.0, 0.5), 0.0007)
			d.rotation_degrees.y = 180
			for i in 4:
				Build.box(c, Vector3(0.02, 0.012, 0.004), Vector3(-0.05 + i * 0.033, 0.025, -0.102), schwarz)
		"waermebild":
			Build.box(c, Vector3(0.07, 0.11, 0.05), Vector3(0, 0.1, 0), Color(0.95, 0.5, 0.1))
			Build.box(c, Vector3(0.035, 0.1, 0.04), Vector3(0, 0.035, 0.0), schwarz)
			Build.box(c, Vector3(0.055, 0.045, 0.004), Vector3(0, 0.115, 0.026), Color(0.7, 0.3, 0.6), 0.8)
			Build.cylinder(c, 0.014, 0.01, Vector3(0, 0.12, -0.03), schwarz, true)
		"postkarte":
			Build.box(c, Vector3(0.12, 0.004, 0.08), Vector3(0, 0.03, 0), Color(0.1, 0.4, 0.2))
			Build.box(c, Vector3(0.12, 0.03, 0.002), Vector3(0, 0.015, 0.0), Color(0.9, 0.9, 0.85))
			Build.box(c, Vector3(0.03, 0.012, 0.02), Vector3(0.02, 0.038, -0.01), schwarz)
			var p := Build.label(c, "A2", Vector3(0.02, 0.045, -0.01), 30, Color(1.0, 0.25, 0.2), 0.0006)
			p.rotation_degrees.x = -90
			p.rotation_degrees.z = 180
		"qualifizierer":
			Build.box(c, Vector3(0.09, 0.16, 0.04), Vector3(0, 0.08, 0), Color(0.2, 0.5, 0.75))
			Build.box(c, Vector3(0.07, 0.06, 0.004), Vector3(0, 0.11, -0.022), Color(0.3, 0.4, 0.5), 0.7)
			var q := Build.label(c, "10G OK\n23,4 m", Vector3(0, 0.11, -0.025), 22, Color(1, 1, 1), 0.0006)
			q.rotation_degrees.y = 180
			Build.box(c, Vector3(0.02, 0.016, 0.012), Vector3(0, 0.168, 0), schwarz)
		"esd_station":
			Build.box(c, Vector3(0.12, 0.14, 0.06), Vector3(0, 0.07, 0.04), Color(0.2, 0.3, 0.5))
			for i in 3:
				Build.box(c, Vector3(0.018, 0.018, 0.004), Vector3(-0.03 + i * 0.03, 0.11, 0.008), [Color(0.2, 1, 0.3), Color(1, 0.85, 0.2), Color(1, 0.2, 0.15)][i], 0.6 if i == 0 else 0.1)
			Build.cylinder(c, 0.035, 0.05, Vector3(0, 0.035, -0.05), schwarz)


# ---------------------------------------------------------------- Deko

## Sideboard mit Kaffeevollautomat neben der Wartebank (Vorderseite zeigt nach −X in den Raum).
func _kaffee() -> void:
	var c := _teil("kaffee", Vector3(4.7, 0, -3.98), PI / 2, Vector3(0.55, 1.25, 0.42), Vector3(0, 0.62, 0))
	Build.box_m(c, Vector3(0.55, 0.03, 0.42), Vector3(0, 0.865, 0), Tex.mat("wood", 0.5))
	Build.box(c, Vector3(0.53, 0.85, 0.4), Vector3(0, 0.425, 0), Color(0.93, 0.93, 0.92))
	# Automat
	var m := Vector3(0.05, 0.88, 0.02)
	Build.box(c, Vector3(0.28, 0.38, 0.36), m + Vector3(0, 0.19, 0), Color(0.12, 0.12, 0.13))
	Build.box(c, Vector3(0.2, 0.06, 0.004), m + Vector3(0, 0.32, -0.181), Color(0.3, 0.55, 0.7), 0.6)
	Build.box(c, Vector3(0.12, 0.03, 0.08), m + Vector3(0, 0.2, -0.2), Color(0.6, 0.6, 0.62))
	Build.box(c, Vector3(0.18, 0.01, 0.1), m + Vector3(0, 0.03, -0.2), Color(0.5, 0.5, 0.52))
	Build.cylinder(c, 0.03, 0.07, m + Vector3(0, 0.07, -0.21), Color(0.95, 0.95, 0.93))
	# Becher und Zuckerdose
	for i in 3:
		Build.cylinder(c, 0.03, 0.08, Vector3(-0.17, 0.92 + i * 0.075, -0.05), Color(0.95, 0.95, 0.93))
	Build.cylinder(c, 0.04, 0.08, Vector3(-0.17, 0.92, 0.1), Color(0.3, 0.42, 0.58))
	var s := Build.label(c, "Kaffee für Wartende – bitte bedienen Sie sich", Vector3(0, 0.6, -0.202), 22, Color(0.3, 0.42, 0.58), 0.0011)
	s.rotation_degrees.y = 180


## Zwei Sessel und ein runder Beistelltisch im Kundenbereich links vom Tresen.
func _sitzecke() -> void:
	var c := _teil("sitzecke", Vector3(-3.1, 0, -2.05), 0.0, Vector3(1.5, 0.8, 0.7), Vector3(0, 0.4, 0))
	var stoff := Color(0.55, 0.22, 0.2)
	for side in [-1, 1]:
		var p := Vector3(side * 0.55, 0, 0)
		Build.box(c, Vector3(0.6, 0.4, 0.62), p + Vector3(0, 0.2, 0), stoff)
		Build.box(c, Vector3(0.12, 0.38, 0.62), p + Vector3(side * 0.24, 0.55, 0), stoff * 0.85)
		for dz in [-0.26, 0.26]:
			Build.box(c, Vector3(0.48, 0.18, 0.1), p + Vector3(0, 0.49, dz), stoff * 0.92)
		Build.box(c, Vector3(0.36, 0.1, 0.42), p + Vector3(-side * 0.02, 0.45, 0), stoff * 1.1)
	Build.cylinder(c, 0.26, 0.025, Vector3(0, 0.5, 0), Color(0.95, 0.95, 0.94))
	Build.cylinder(c, 0.03, 0.5, Vector3(0, 0.25, 0), Color(0.3, 0.3, 0.32))
	Build.cylinder(c, 0.18, 0.02, Vector3(0, 0.01, 0), Color(0.3, 0.3, 0.32))
	for i in 3:
		Build.box(c, Vector3(0.15, 0.004, 0.21), Vector3(-0.08 + i * 0.07, 0.515 + i * 0.004, 0.02 * i), [Color(0.3, 0.42, 0.58), Color(0.9, 0.9, 0.88), Color(0.2, 0.55, 0.3)][i])
	var p := Build.label(c, "Wartungsvertrag\nfür Ihr Büro", Vector3(0.06, 0.53, 0.04), 18, Color(1, 1, 1), 0.0007)
	p.rotation_degrees.x = -90


## Zwei große Kübelpflanzen am Durchgang (Kundenseite der Glaswand).
func _pflanzen() -> void:
	for i in 2:
		var c := _teil("pflanzen", Vector3([-1.4, 1.4][i], 0, -1.35), 0.0, Vector3(0.45, 1.5, 0.45), Vector3(0, 0.75, 0))
		Build.cylinder(c, 0.2, 0.5, Vector3(0, 0.25, 0), Color(0.25, 0.26, 0.28))
		Build.cylinder(c, 0.19, 0.02, Vector3(0, 0.49, 0), Color(0.25, 0.18, 0.12))
		var rng := RandomNumberGenerator.new()
		rng.seed = 17 + i
		for k in 12:
			var mi := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = rng.randf_range(0.1, 0.17)
			sm.height = sm.radius * 2.6
			sm.radial_segments = 8
			sm.rings = 4
			mi.mesh = sm
			mi.material_override = Build.mat(Color(0.18, 0.42, 0.2) * rng.randf_range(0.8, 1.25))
			mi.position = Vector3(rng.randf_range(-0.18, 0.18), 0.75 + k * 0.065, rng.randf_range(-0.18, 0.18))
			c.add_child(mi)


## LED-Schriftzug im Schaufenster, von innen und außen lesbar (Ein/Aus-Symbol aus Ring und Strich).
func _leuchtschild() -> void:
	var c := _teil("leuchtschild", Vector3(-1.4, 2.05, -4.82), PI, Vector3(1.0, 0.3, 0.05), Vector3.ZERO)
	Build.box(c, Vector3(1.0, 0.28, 0.01), Vector3(0, 0, 0), Color(0.1, 0.1, 0.12))
	# Je Seite Schriftzug und Ein/Aus-Symbol links davon; Label3D zeigt lokal nach +Z, bei der
	# Rückseite (um 180° gedreht) läuft die Schrift nach −X
	for seite in [1, -1]:
		var t := Build.label(c, "NEUSTART", Vector3(seite * 0.08, 0, seite * 0.008), 120, Color(0.35, 0.95, 1.0), 0.0018)
		t.rotation_degrees.y = 0 if seite > 0 else 180
		t.double_sided = false
		t.outline_size = 10
		t.outline_modulate = Color(0.1, 0.5, 0.9, 0.6)
		var ring := Node3D.new()
		ring.position = Vector3(-seite * 0.38, 0, seite * 0.008)
		c.add_child(ring)
		for i in 10:
			var a := TAU * (i + 1.5) / 12.0
			Build.box(ring, Vector3(0.02, 0.02, 0.004), Vector3(sin(a) * 0.075, cos(a) * 0.075, 0), Color(0.35, 0.95, 1.0), 2.0)
		Build.box(ring, Vector3(0.02, 0.09, 0.004), Vector3(0, 0.05, 0), Color(0.35, 0.95, 1.0), 2.0)
	# Aufhängung an der Blende
	for dx in [-0.45, 0.45]:
		Build.box(c, Vector3(0.004, 0.36, 0.004), Vector3(dx, 0.32, 0), Color(0.6, 0.6, 0.62))


## Glasvitrine mit Rechnern von früher an der Schaufensterfront (Vorderseite zeigt nach +Z in den Laden).
func _vitrine() -> void:
	var c := _teil("vitrine", Vector3(-1.9, 0, -4.5), PI, Vector3(0.8, 1.5, 0.55), Vector3(0, 0.75, 0))
	Build.box(c, Vector3(0.8, 0.8, 0.55), Vector3(0, 0.4, 0), Color(0.3, 0.42, 0.58))
	var glas := Build.box(c, Vector3(0.78, 0.62, 0.53), Vector3(0, 1.12, 0), Color.WHITE)
	glas.material_override = _glas
	Build.box(c, Vector3(0.8, 0.03, 0.55), Vector3(0, 1.445, 0), Color(0.55, 0.57, 0.6))
	var beige := Color(0.86, 0.82, 0.7)
	# Tower mit Diskettenlaufwerk
	Build.box(c, Vector3(0.18, 0.42, 0.4), Vector3(0.24, 1.01, 0.02), beige)
	Build.box(c, Vector3(0.14, 0.025, 0.004), Vector3(0.24, 1.15, -0.181), Color(0.35, 0.35, 0.33))
	Build.box(c, Vector3(0.14, 0.04, 0.004), Vector3(0.24, 1.08, -0.181), Color(0.75, 0.72, 0.62))
	Build.box(c, Vector3(0.01, 0.01, 0.004), Vector3(0.3, 0.9, -0.181), Color(0.2, 0.9, 0.3), 0.8)
	# Röhrenmonitor
	Build.box(c, Vector3(0.36, 0.3, 0.3), Vector3(-0.12, 0.96, 0.05), beige)
	Build.box(c, Vector3(0.28, 0.2, 0.004), Vector3(-0.12, 0.98, -0.101), Color(0.12, 0.2, 0.16), 0.3)
	var dos := Build.label(c, "C:\\>_", Vector3(-0.18, 1.02, -0.104), 26, Color(0.5, 1.0, 0.55), 0.0008)
	dos.rotation_degrees.y = 180
	# Disketten
	for i in 3:
		Build.box(c, Vector3(0.09, 0.003, 0.094), Vector3(-0.1 + i * 0.02, 0.812 + i * 0.004, -0.17 + i * 0.01), [Color(0.1, 0.1, 0.12), Color(0.15, 0.35, 0.7), Color(0.8, 0.15, 0.12)][i])
	var s := Build.label(c, "So hat alles angefangen · 1,44 MB", Vector3(0, 0.62, -0.28), 26, Color(1, 1, 1), 0.0011)
	s.rotation_degrees.y = 180
