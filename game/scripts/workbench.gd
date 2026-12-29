class_name Workbench
extends Node3D
## Werkbank-Arbeitsplatz an der Wand: Schubladenschrank links, Flügeltürschrank Mitte, Schubladenschrank rechts,
## Holzplatte mit ESD-Matte, Lochwand mit Werkzeug, Lichtleiste, Brüstungskanal (4 Schuko, 4 RJ45),
## Monitor am Schwenkarm, Kabelkiste, Tastatur und Maus.
## Lokal: Vorderkante bei z = -0,4 (Spielerseite, -Z), Wand bei z = +0,4, Breite 2 m (x = -1 … 1), Boden y = 0.

const W := 2.0
const D := 0.8
const TOP := 0.904          ## Oberkante ESD-Matte
const CAB_H := 0.86         ## Oberkante Schränke / Unterkante Platte
const PLINTH := 0.06

var no := 1
var mon_def: Array = []
var duct: Kabelkanal
var monitor: Monitor
var cables: Dictionary = {}
var drawers: Array = []
var place_zone: Clickable
var _ghost: MeshInstance3D
var _spawned := 0
## Aktives Tastatur-Maus-Set (Peripherie.SETS)
var peripherie := "standard"
var _eingabe := {}   ## "tastatur"/"maus" -> {dev, end, modell, form}
var kabeltester: Kabeltester   ## Kabeltester auf der Matte (main.gd)
var bootstick: Clickable   ## aktiver Boot-Stick in der Schublade „Peripherie“
var _peripherie_lade: Drawer
var _werkzeug_wand: Node3D   ## untere Reihe der Lochwand: gekaufte Werkzeuge (Werkzeuge)


func setup(no_: int, monitor_def: Array) -> Workbench:
	no = no_
	mon_def = monitor_def
	return self


func _ready() -> void:
	_cabinets()
	_top()
	_wall()
	_monitor()
	_desk_items()
	_place_zone()
	var r := Rect2(global_position.x - W / 2, global_position.z - D / 2, W, D)
	Game.surfaces.append([r, TOP])


func g(local: Vector3) -> Vector3:
	return global_transform * local


func rest(x: float, z: float, angle := PI, h := 0.0) -> Transform3D:
	return Transform3D(global_transform.basis * Basis(Vector3.UP, angle), g(Vector3(x, TOP + h, z)))


func pc_spot() -> Vector3:
	return g(Vector3(-0.15, TOP, 0.0))


func schuko_rest() -> Transform3D:
	return rest(-0.33, 0.3, 0.3)


# ---------------------------------------------------------------- Möbel

func _cabinets() -> void:
	var carcass := Color(0.78, 0.79, 0.8)
	var front := Color(0.3, 0.42, 0.58)
	var fz := -D / 2 + 0.01
	Build.box(self, Vector3(W - 0.04, PLINTH, D - 0.06), Vector3(0, PLINTH / 2, 0.02), Color(0.15, 0.15, 0.16))
	# Schubladenschränke links/rechts (massiv), Mitte hohl mit Türen
	for side in [-1, 1]:
		var cx: float = side * (W / 2 - 0.275)
		Build.solid(self, Vector3(0.55, CAB_H - PLINTH, D - 0.02), Vector3(cx, PLINTH + (CAB_H - PLINTH) / 2, 0.01), carcass)
	var titles_l := ["Kabel", "Peripherie", "Kleinteile", "Werkzeug"]
	var titles_r := ["Adapter", "Lüfter & Kühlung", "Ersatzteile"]
	var hl := (CAB_H - PLINTH) / 4.0
	for i in 4:
		var d := Drawer.new().setup(titles_l[i], Vector3(0.54, hl, 0.5), front)
		d.position = Vector3(-(W / 2 - 0.275), PLINTH + i * hl, fz - 0.018)
		add_child(d)
		drawers.append(d)
	var hr := (CAB_H - PLINTH) / 3.0
	for i in 3:
		var d := Drawer.new().setup(titles_r[i], Vector3(0.54, hr, 0.5), front)
		d.position = Vector3(W / 2 - 0.275, PLINTH + i * hr, fz - 0.018)
		add_child(d)
		drawers.append(d)
	_fill_drawers()
	# Mittelschrank: Seiten, Boden, Rückwand, Fachboden, zwei Flügeltüren
	var mw := W - 1.1
	var my := PLINTH + (CAB_H - PLINTH) / 2
	Build.solid(self, Vector3(mw, 0.02, D - 0.02), Vector3(0, PLINTH + 0.01, 0.01), carcass)
	Build.solid(self, Vector3(mw, CAB_H - PLINTH, 0.02), Vector3(0, my, D / 2 - 0.01), carcass)
	Build.solid(self, Vector3(mw, 0.02, D - 0.06), Vector3(0, PLINTH + 0.4, 0.03), carcass)
	Build.box(self, Vector3(0.3, 0.12, 0.25), Vector3(-0.2, PLINTH + 0.47, 0.1), Color(0.55, 0.45, 0.32))
	var b := Build.label(self, "Ersatz-Netzteil 500 W", Vector3(-0.2, PLINTH + 0.47, -0.0255), 24, Color(0.1, 0.1, 0.1), 0.0005)
	b.rotation_degrees.y = 180
	Build.box(self, Vector3(0.35, 0.25, 0.3), Vector3(0.18, PLINTH + 0.145, 0.05), Color(0.2, 0.35, 0.25))
	var a := Build.label(self, "Altgeräte / WEEE", Vector3(0.18, PLINTH + 0.18, -0.1005), 24, Color(0.95, 0.95, 0.9), 0.0006)
	a.rotation_degrees.y = 180
	for side in [-1, 1]:
		var hinge := Node3D.new()
		hinge.position = Vector3(side * mw / 2, PLINTH, fz - 0.02)
		add_child(hinge)
		var door := Clickable.new()
		door.display_name = "Schranktür"
		hinge.add_child(door)
		var dw := mw / 2 - 0.004
		var dx: float = -side * dw / 2
		Build.box(door, Vector3(dw, CAB_H - PLINTH - 0.006, 0.018), Vector3(dx, (CAB_H - PLINTH) / 2, 0), front)
		Build.box(door, Vector3(0.015, 0.14, 0.02), Vector3(dx - side * (dw / 2 - 0.04), (CAB_H - PLINTH) / 2 + 0.15, -0.015), Color(0.7, 0.72, 0.74))
		Build.collider(door, Vector3(dw, CAB_H - PLINTH, 0.03), Vector3(dx, (CAB_H - PLINTH) / 2, 0))
		var opened := [false]
		door.prompt_cb = func(_p): return "Schranktür – [E] %s" % ("schließen" if opened[0] else "öffnen")
		door.on_interact = func(_p):
			opened[0] = not opened[0]
			var tw := hinge.create_tween()
			tw.tween_property(hinge, "rotation:y", (side * -1.75) if opened[0] else 0.0, 0.3)
		door.inspect_text = "Unterschrank: Ersatz-Netzteil, Altgeräte-Kiste (Elektroschrott wird nach ElektroG getrennt entsorgt)."


func _fill_drawers() -> void:
	var by := {}
	for d in drawers:
		by[d.title] = d
	var w: Drawer = by["Werkzeug"]
	for i in 6:
		w.add_item("Schraubendreher", Vector3(0.018, 0.018, 0.2), Vector3(-0.2 + i * 0.035, 0, 0.12), Color(0.85, 0.2, 0.15),
			"Schraubendreher-Set: PH0, PH1, PH2, TX10, TX15, TX25.\nKreuzschlitz PH2 passt auf die meisten Gehäuse- und Netzteilschrauben.", _nehmen("Schraubendreher"))
	w.add_item("Kunststoff-Hebelwerkzeug (Spudger)", Vector3(0.012, 0.006, 0.15), Vector3(0.05, 0, 0.12), Color(0.15, 0.15, 0.15),
		"Zum Lösen von Clips und Steckern ohne Kurzschlussgefahr.", _nehmen("Kunststoff-Hebelwerkzeug (Spudger)"))
	w.add_item("Netzteiltester", Vector3(0.06, 0.025, 0.1), Vector3(0.0, 0, 0.32), Color(0.85, 0.8, 0.2),
		"ATX-Netzteiltester: misst +12 V, +5 V, +3,3 V, +5 V Standby und Power Good. Wird statt des Mainboards an den ATX-24-Pin gesteckt.", _nehmen("Netzteiltester"))
	w.add_item("Multimeter", Vector3(0.08, 0.035, 0.15), Vector3(0.16, 0, 0.32), Color(0.95, 0.75, 0.1),
		"Digitalmultimeter: Gleichspannung (DC), Wechselspannung, Widerstand, Durchgang. Knopfzelle messen: DC 20 V, rot an Plus, schwarz an Minus.", _nehmen("Multimeter"))
	w.add_item("Pinzette", Vector3(0.01, 0.006, 0.13), Vector3(0.1, 0, 0.12), Color(0.7, 0.7, 0.72), "Für Jumper, kleine Schrauben und verbogene Sockel-Pins (nur unter der Lupe).", _nehmen("Pinzette"))
	w.add_item("Lupe", Vector3(0.06, 0.02, 0.06), Vector3(0.1, 0, 0.21), Color(0.2, 0.22, 0.25),
		"Lupe mit LED-Ring (5-fach): Sockel-Pins, Lötstellen und Kondensatoren prüfen. Licht schräg einfallen lassen, dann fallen verbogene Pins als Glanzfleck auf.", _nehmen("Lupe"))
	w.add_item("ESD-Armband (gesperrt)", Vector3(0.08, 0.01, 0.08), Vector3(0.18, 0, 0.12), Color(0.15, 0.3, 0.6),
		"Erdungsarmband mit 1-MΩ-Schutzwiderstand. Pflicht beim Arbeiten im offenen Gehäuse – kommt später über den Shop.")
	w.add_item("Magnetmatte", Vector3(0.12, 0.004, 0.09), Vector3(-0.16, 0, 0.32), Color(0.12, 0.14, 0.18),
		"Magnetische Schraubenmatte mit beschriftbaren Feldern: Gelöste Schrauben landen sortiert nach Bauteil und rollen nicht weg.", _nehmen("Magnetmatte"))
	w.add_item("Schraubenausdreher", Vector3(0.03, 0.02, 0.1), Vector3(-0.07, 0, 0.32), Color(0.35, 0.36, 0.4),
		"Linksausdreher-Satz (M2 … M8) mit Körner: Abgerissene Schrauben ankörnen, Ausdreher einsetzen und gegen den Uhrzeigersinn herausdrehen.", _nehmen("Schraubenausdreher"))
	var k: Drawer = by["Kleinteile"]
	k.add_item("Wärmeleitpaste", Vector3(0.015, 0.015, 0.09), Vector3(-0.18, 0, 0.1), Color(0.75, 0.75, 0.78),
		"Wärmeleitpaste (Spritze, 1 g). Dünn auftragen – alte Paste vorher mit Isopropanol entfernen.", _nehmen("Wärmeleitpaste"))
	k.add_item("Isopropanol 99,9 %", Vector3(0.05, 0.12, 0.05), Vector3(-0.1, 0, 0.12), Color(0.85, 0.9, 0.95),
		"Zum Reinigen von CPU und Kühler. Fusselfreie Tücher verwenden.", _nehmen("Isopropanol 99,9 %"))
	k.add_item("Schraubensortiment", Vector3(0.16, 0.03, 0.1), Vector3(0.05, 0, 0.1), Color(0.25, 0.45, 0.65),
		"M3 (Laufwerke, M.2), 6-32 UNC (Netzteil, Gehäuse), Abstandshalter. Nicht mischen – 6-32 passt nicht in M3!", _nehmen("Schraubensortiment"))
	k.add_item("Kabelbinder", Vector3(0.08, 0.02, 0.12), Vector3(0.19, 0, 0.12), Color(0.9, 0.9, 0.88), "Kabelbinder und Klett-Kabelbinder für sauberes Kabelmanagement.", _nehmen("Kabelbinder"))
	var pe: Drawer = by["Peripherie"]
	pe.add_item("Ersatz-USB-Tastatur", Vector3(0.44, 0.022, 0.14), Vector3(0, 0, 0.1), Color(0.12, 0.12, 0.13), "Werkstatt-Tastatur (QWERTZ).")
	_peripherie_lade = pe
	bootstick_setzen(Peripherie.aktiv("boot"))
	pe.add_item("USB-Stick 16 GB (FAT32)", Vector3(0.017, 0.007, 0.045), Vector3(-0.05, 0, 0.3), Color(0.2, 0.4, 0.85),
		"Leerer USB-Stick, FAT32 formatiert. Für BIOS-Dateien (Flashback) oder Treiber.", _nehmen("USB-Stick 16 GB"))
	pe.add_item("USB-Maus", Vector3(0.06, 0.035, 0.105), Vector3(0.1, 0, 0.3), Color(0.12, 0.12, 0.13), "Werkstatt-Maus.")
	var kab: Drawer = by["Kabel"]
	kab.add_item("Patchkabel Cat 6A, 2 m (blau)", Vector3(0.12, 0.03, 0.12), Vector3(-0.12, 0, 0.12), Color(0.15, 0.35, 0.8),
		"Netzwerk-Patchkabel RJ45, Cat 6A (bis 10 Gbit/s). Verbindet PC und Netzwerkdose.", func(p): spawn_patch(p))
	kab.add_item("Kaltgerätekabel 1,8 m", Vector3(0.12, 0.04, 0.12), Vector3(0.1, 0, 0.12), Color(0.06, 0.06, 0.06),
		"Netzkabel Schuko auf C13 (Kaltgerätestecker), 10 A.", func(p): spawn_power(p))
	kab.add_item("SATA-Datenkabel 50 cm", Vector3(0.1, 0.01, 0.08), Vector3(0.0, 0, 0.32), Color(0.75, 0.1, 0.1),
		"SATA-Datenkabel, 7-polig, mit Metall-Rastnasen, ein Ende gewinkelt. Nicht knicken.", _nehmen("SATA-Datenkabel"))
	var e: Drawer = by["Ersatzteile"]
	e.add_item("DDR4-RAM 8 GB", Vector3(0.133, 0.003, 0.031), Vector3(-0.15, 0, 0.1), Color(0.1, 0.35, 0.15),
		"DDR4-3200 UDIMM, 288 Pins. Kerbe sitzt anders als bei DDR5 – nicht vertauschbar.")
	e.add_item("DDR5-RAM 16 GB", Vector3(0.133, 0.003, 0.031), Vector3(-0.15, 0, 0.16), Color(0.1, 0.25, 0.4),
		"DDR5-5600 UDIMM, 288 Pins, eigener Spannungsregler (PMIC) auf dem Modul.")
	e.add_item("M.2-SSD 1 TB (NVMe)", Vector3(0.022, 0.003, 0.08), Vector3(0.05, 0, 0.12), Color(0.1, 0.1, 0.12),
		"M.2 2280, PCIe 4.0 x4 (NVMe). Wird mit einer M3-Schraube befestigt.")
	e.add_item("Ersatz-Netzteil 750 W", Vector3(0.15, 0.086, 0.14), Vector3(0.1, 0, 0.32), Color(0.12, 0.12, 0.13),
		"ATX-Netzteil 750 W, 80 PLUS Gold, mit ATX-24-Pin, EPS 4+4, PCIe-Kabeln.", _nehmen("Ersatz-Netzteil 750 W"))
	e.add_item("PCIe-Netzwerkkarte 2,5 GbE", Vector3(0.07, 0.02, 0.12), Vector3(-0.02, 0, 0.32), Color(0.1, 0.32, 0.18),
		"PCIe-x1-Netzwerkkarte, 2,5 Gbit/s, RJ45 (Netwelle NW-2500, fiktiv). Treiber liegt auf dem Werkstatt-Stick unter \\Treiber\\LAN.", _nehmen("PCIe-Netzwerkkarte 2,5 GbE"))
	e.add_item("2,5\"-SATA-SSD 500 GB", Vector3(0.07, 0.007, 0.1), Vector3(0.17, 0, 0.12), Color(0.2, 0.2, 0.22), "SATA III (6 Gbit/s), 2,5 Zoll, 7 mm Bauhöhe.", _nehmen("2,5\"-SATA-SSD 500 GB"))
	var l: Drawer = by["Lüfter & Kühlung"]
	l.add_item("Gehäuselüfter 120 mm", Vector3(0.12, 0.025, 0.12), Vector3(-0.1, 0, 0.12), Color(0.1, 0.1, 0.1),
		"120-mm-Lüfter, 4-Pin-PWM. Pfeile am Rahmen zeigen Luft- und Drehrichtung.", _nehmen("Gehäuselüfter 120 mm"))
	l.add_item("CMOS-Batterie CR2032", Vector3(0.02, 0.0032, 0.02), Vector3(0.1, 0, 0.1), Color(0.75, 0.75, 0.78),
		"3-V-Lithium-Knopfzelle. Leer = BIOS vergisst Uhrzeit und Einstellungen.", _nehmen("CMOS-Batterie CR2032"))
	l.add_item("Druckluftspray", Vector3(0.06, 0.06, 0.2), Vector3(0.2, 0, 0.12), Color(0.2, 0.5, 0.75),
		"Druckluftspray (nicht brennbar) zum Ausblasen von Kühlern, Lüftern und Staubfiltern.\nLüfter dabei festhalten, Dose aufrecht halten.", _nehmen("Druckluftspray"))
	var ad: Drawer = by["Adapter"]
	ad.add_item("Adapter DP auf HDMI", Vector3(0.025, 0.012, 0.06), Vector3(-0.1, 0, 0.1), Color(0.1, 0.1, 0.1),
		"Passiver Adapter (DP++ / Dual-Mode). Für ältere Monitore – kommt in einem späteren Fall.")
	ad.add_item("POST-Testkarte (gesperrt)", Vector3(0.1, 0.015, 0.06), Vector3(0.1, 0, 0.1), Color(0.1, 0.3, 0.15),
		"Zeigt POST-Codes als Hex-Anzeige – hilfreich, wenn kein Speaker verbaut ist. Gibt es später im Shop.")


## Werkzeug aus der Schublade nehmen: Der laufende Fall merkt es sich (z. B. Druckluft für Auftrag 1.5).
func _nehmen(name_: String) -> Callable:
	return func(_p): Game.fall.werkzeug_nehmen(name_)


func _top() -> void:
	Build.solid(self, Vector3(W, 0.04, D), Vector3(0, CAB_H + 0.02, 0), Color(0.72, 0.55, 0.36))
	Build.box_m(self, Vector3(W, 0.04, D), Vector3(0, CAB_H + 0.02, 0), Tex.mat("wood", 0.5))
	Build.box(self, Vector3(W - 0.1, 0.004, D - 0.1), Vector3(0, TOP - 0.002, 0.0), Color(0.32, 0.36, 0.4))
	# Erdungsdruckknopf der ESD-Matte mit grün-gelber Leitung zum Kanal
	Build.cylinder(self, 0.008, 0.006, Vector3(-0.9, TOP + 0.003, 0.3), Color(0.75, 0.75, 0.76))
	Build.box(self, Vector3(0.004, 0.004, 0.08), Vector3(-0.9, TOP + 0.004, 0.36), Color(0.35, 0.7, 0.2))
	var lbl := Build.label(self, "WERKBANK %d" % no, Vector3(-0.7, CAB_H + 0.02, -D / 2 - 0.001), 48, Color(0.15, 0.1, 0.05), 0.0009)
	lbl.rotation_degrees.y = 180
	var esd := Build.label(self, "ESD-Arbeitsplatz", Vector3(0.75, TOP + 0.001, -D / 2 + 0.07), 32, Color(0.95, 0.85, 0.2), 0.0007)
	esd.rotation_degrees.x = -90
	esd.rotation_degrees.z = 180


func _wall() -> void:
	# Brüstungskanal
	duct = Kabelkanal.new().setup(no)
	duct.position = Vector3(0, TOP + 0.07, D / 2)
	add_child(duct)
	# Lochwand mit Werkzeughaken
	var pb_y := 1.62
	Build.box(self, Vector3(W - 0.04, 0.02, 0.012), Vector3(0, pb_y - 0.42, D / 2 - 0.008), Color(0.2, 0.2, 0.22))
	Build.box_m(self, Vector3(W - 0.04, 0.8, 0.01), Vector3(0, pb_y, D / 2 - 0.006), Tex.mat("pegboard", 0.04))
	var tools := [
		[-0.75, Color(0.85, 0.2, 0.15), "Schraubendreher"], [-0.68, Color(0.85, 0.2, 0.15), ""], [-0.61, Color(0.2, 0.4, 0.85), ""],
		[-0.54, Color(0.2, 0.4, 0.85), ""], [-0.47, Color(0.95, 0.75, 0.1), ""],
	]
	for t in tools:
		Build.cylinder(self, 0.011, 0.1, Vector3(t[0], pb_y + 0.2, D / 2 - 0.03), t[1])
		Build.cylinder(self, 0.003, 0.12, Vector3(t[0], pb_y + 0.09, D / 2 - 0.03), Color(0.75, 0.75, 0.77))
	# Zangen, Abisolierer, Multimeter, Kabelrollen
	Build.box(self, Vector3(0.05, 0.16, 0.012), Vector3(-0.3, pb_y + 0.12, D / 2 - 0.025), Color(0.85, 0.3, 0.1))
	Build.box(self, Vector3(0.05, 0.16, 0.012), Vector3(-0.22, pb_y + 0.12, D / 2 - 0.025), Color(0.2, 0.2, 0.22))
	Build.box(self, Vector3(0.09, 0.16, 0.04), Vector3(0.0, pb_y + 0.15, D / 2 - 0.035), Color(0.95, 0.75, 0.1))
	Build.box(self, Vector3(0.06, 0.04, 0.005), Vector3(0.0, pb_y + 0.19, D / 2 - 0.057), Color(0.55, 0.65, 0.55))
	for i in 3:
		Build.cylinder(self, 0.06, 0.03, Vector3(0.35 + i * 0.16, pb_y + 0.18, D / 2 - 0.03), [Color(0.15, 0.35, 0.8), Color(0.9, 0.8, 0.1), Color(0.15, 0.15, 0.15)][i], true)
	var crimp := Build.box(self, Vector3(0.05, 0.18, 0.015), Vector3(0.82, pb_y + 0.1, D / 2 - 0.025), Color(0.2, 0.2, 0.25))
	crimp.rotation_degrees.z = 12
	_werkzeug_wand = Node3D.new()
	_werkzeug_wand.position = Vector3(0, pb_y - 0.04, D / 2 - 0.012)
	add_child(_werkzeug_wand)
	werkzeuge_zeigen()
	var plate := Build.label(self, "%d" % no, Vector3(0.88, pb_y + 0.3, D / 2 - 0.013), 160, Color(0.3, 0.42, 0.58), 0.0012)
	plate.rotation_degrees.y = 180
	# Fachboden mit Lichtleiste darunter
	Build.box(self, Vector3(W, 0.025, 0.3), Vector3(0, 2.08, D / 2 - 0.15), Color(0.78, 0.79, 0.8))
	Build.box(self, Vector3(W - 0.2, 0.025, 0.05), Vector3(0, 2.055, D / 2 - 0.2), Color(0.95, 0.97, 1.0), 2.5)
	for i in 3:
		Build.box(self, Vector3(0.25, 0.18, 0.22), Vector3(-0.7 + i * 0.6, 2.183, D / 2 - 0.14), Color(0.65, 0.55, 0.4))
	var o := OmniLight3D.new()
	o.position = Vector3(0, 1.95, D / 2 - 0.35)
	o.omni_range = 2.2
	o.light_energy = 0.9
	o.light_color = Color(0.95, 0.97, 1.0)
	add_child(o)


func _monitor() -> void:
	var d := mon_def
	monitor = Monitor.new().setup(d[0], d[1], d[2], d[3])
	monitor.arm = true
	monitor.position = Vector3(0.35, TOP + 0.04, 0.12)
	monitor.rotation.y = 0.0
	add_child(monitor)
	Game.monitors.append(monitor)
	# Schwenkarm: Tischklemme, Säule, Gelenkarm
	var mx := 0.35
	var cy: float = TOP + 0.04 + 0.2 + d[1].y / 2
	Build.box(self, Vector3(0.07, 0.03, 0.1), Vector3(mx, TOP + 0.015, 0.33), Color(0.2, 0.2, 0.22))
	Build.cylinder(self, 0.018, cy - TOP + 0.05, Vector3(mx, TOP + (cy - TOP + 0.05) / 2, 0.33), Color(0.25, 0.25, 0.27))
	Build.box(self, Vector3(0.04, 0.035, 0.15), Vector3(mx, cy, 0.25), Color(0.2, 0.2, 0.22))
	# Netzkabel Monitor: steckt im Monitor, Schuko liegt vor dem Kanal (muss eingesteckt werden)
	var pw: Cable = Cable.new().setup("mpower", Color(0.05, 0.05, 0.05), 1.6, 0.0035)
	add_child(pw)
	pw.add_plug("schuko", "Schuko-Stecker (Monitor WB%d)" % no, Color(0.08, 0.08, 0.08), rest(-0.5, 0.28, 0.2))
	var c13 := pw.add_plug("c13", "Kaltgerätestecker C13 (Monitor WB%d)" % no, Color(0.08, 0.08, 0.08), rest(0.6, 0.2))
	c13.insert_into(monitor.power_port, true, true)
	cables["mpower"] = pw


func _desk_items() -> void:
	# Kabelkiste
	var kx := -0.72
	Build.box(self, Vector3(0.44, 0.004, 0.3), Vector3(kx, TOP + 0.002, -0.19), Color(0.2, 0.22, 0.25))
	for z in [-0.34, -0.04]:
		Build.box(self, Vector3(0.44, 0.03, 0.006), Vector3(kx, TOP + 0.015, z), Color(0.2, 0.22, 0.25))
	var kl := Build.label(self, "Kabelkiste", Vector3(kx, TOP + 0.031, -0.34), 32, Color(0.9, 0.9, 0.9), 0.0007)
	kl.rotation_degrees.x = -90
	kl.rotation_degrees.z = 180
	var vids := [
		["hdmi", "HDMI-Stecker", Color(0.1, 0.1, 0.1)],
		["dp", "DisplayPort-Stecker", Color(0.12, 0.12, 0.2)],
		["vga", "VGA-Stecker (D-Sub 15)", Color(0.15, 0.25, 0.7)],
		["dvi", "DVI-D-Stecker", Color(0.85, 0.85, 0.85)],
		["usbc", "USB-C-Stecker", Color(0.4, 0.4, 0.42)],
	]
	for i in vids.size():
		var v: Array = vids[i]
		var x := kx - 0.17 + i * 0.085
		var c: Cable = Cable.new().setup("video", Color(0.1, 0.1, 0.1), 1.8, 0.003)
		add_child(c)
		c.add_plug(v[0], "%s (Ende A)" % v[1], v[2], rest(x, -0.27, PI, 0.004))
		c.add_plug(v[0], "%s (Ende B)" % v[1], v[2], rest(x, -0.12, PI, 0.004))
		cables[v[0]] = c
		if v[0] == "usbc":
			c.set_meta("aufdruck", "USB-C Full-Featured · 40 Gbit/s · 240 W (Bild, Daten, Laden)")
	# Tastatur und Maus (USB-A, Kabel fest am Gerät)
	# Aus Spielersicht (Blick nach +Z) liegt +X links: Tastatur vor dem Monitor, Maus rechts daneben.
	cables["kbd"] = _usb_device("tastatur", Vector3(0.42, TOP, -0.25), -0.02)
	cables["kbd"].set_meta("geraet", "tastatur")
	cables["mouse"] = _usb_device("maus", Vector3(0.1, TOP, -0.25), 0.03)
	cables["mouse"].set_meta("geraet", "maus")
	peripherie_setzen(Peripherie.aktiv())
	# Hocker
	var st := Vector3(0.1, 0, -0.75)
	Build.cylinder(self, 0.18, 0.05, st + Vector3(0, 0.68, 0), Color(0.15, 0.15, 0.17))
	# Sitzfläche als Ablage für [Q] (eigener Layer, der Spieler läuft weiter hindurch)
	var sitz := StaticBody3D.new()
	sitz.collision_layer = Player.ABLAGE_LAYER
	sitz.collision_mask = 0
	sitz.position = st + Vector3(0, 0.68, 0)
	add_child(sitz)
	Build.collider(sitz, Vector3(0.3, 0.05, 0.3))
	Build.cylinder(self, 0.025, 0.62, st + Vector3(0, 0.35, 0), Color(0.6, 0.6, 0.62))
	Build.cylinder(self, 0.24, 0.03, st + Vector3(0, 0.03, 0), Color(0.15, 0.15, 0.17))


## Tastatur oder Maus (art "tastatur"/"maus") mit fest angeschlossenem USB-Kabel; das Modell
## baut peripherie_setzen().
func _usb_device(art: String, pos: Vector3, plug_x: float) -> Cable:
	var dev := Clickable.new()
	dev.position = pos
	add_child(dev)
	var end := Node3D.new()
	dev.add_child(end)
	var c: Cable = Cable.new().setup("usb", Color(0.1, 0.1, 0.1), 1.6, 0.0025)
	add_child(c)
	c.add_plug("usb_a", "USB-A-Stecker (%s)" % ("Tastatur" if art == "tastatur" else "Maus"), Color(0.15, 0.15, 0.16), rest(plug_x, -0.08, PI))
	c.fixed_b = end
	_eingabe[art] = {"dev": dev, "end": end, "modell": null, "form": null}
	return c


## Legt das Tastatur-Maus-Set der Stufe (Peripherie.SETS) auf die Werkbank; Kabel bleiben gesteckt.
func peripherie_setzen(id: String) -> void:
	peripherie = id
	var d := Peripherie.daten(id)
	for art in _eingabe:
		var e: Dictionary = _eingabe[art]
		var dev: Clickable = e["dev"]
		if e["modell"]:
			e["modell"].free()
			e["form"].free()
		var m := Node3D.new()
		dev.add_child(m)
		var g: Vector3 = PeripherieModell.tastatur(m, id) if art == "tastatur" else PeripherieModell.maus(m, id)
		Verdichter.modell(m)
		e["modell"] = m
		e["form"] = Build.collider(dev, g + Vector3(0, 0.01, 0), Vector3(0, g.y / 2, 0))
		_huelle(dev, g)
		e["end"].position = Vector3(0, 0.007 if art == "maus" else g.y * 0.55, g.z / 2 + 0.006)
		dev.display_name = d[art]
		dev.inspect_text = d[art + "_info"]


## Legt den Boot-Stick (Peripherie.BOOTSTICKS) in die Schublade „Peripherie“.
func bootstick_setzen(id: String) -> void:
	var d := Peripherie.daten(id)
	if bootstick:
		bootstick.free()
	bootstick = _peripherie_lade.add_item(d["name"], d["groesse"], Vector3(-0.15, 0, 0.3), d["farbe"], d["info"], _nehmen("Boot-Stick"))
	bootstick.set_meta("boot", id)
	var g: Vector3 = d["groesse"]
	var metall := Color(0.75, 0.76, 0.78)
	match id:
		"isolaufwerk":
			# Display und drei Bedientasten oben, USB-C-Buchse an der Stirnseite
			Build.box(bootstick, Vector3(0.03, 0.0008, 0.018), Vector3(0, g.y + 0.0004, 0.018), Color(0.25, 0.55, 0.85), 0.8)
			var t := Build.label(bootstick, "ISO 3/12\nMemTest86+", Vector3(0, g.y + 0.0009, 0.018), 18, Color(1, 1, 1), 0.00009)
			t.rotation_degrees = Vector3(-90, 180, 0)
			for i in 3:
				Build.box(bootstick, Vector3(0.007, 0.0012, 0.007), Vector3(0.012 - i * 0.012, g.y + 0.0006, -0.01), Color(0.35, 0.36, 0.38))
			Build.box(bootstick, Vector3(0.009, 0.003, 0.001), Vector3(0, g.y / 2, g.z / 2 + 0.0004), Color(0.05, 0.05, 0.05))
			var m := Build.label(bootstick, "IMAGODRIVE MINI PRO", Vector3(0, g.y + 0.0004, -0.03), 22, Color(0.7, 0.72, 0.75), 0.0001)
			m.rotation_degrees = Vector3(-90, 180, 0)
			Build.box(bootstick, Vector3(0.002, 0.003, 0.006), Vector3(-g.x / 2 - 0.0008, g.y / 2, -0.02), Color(0.85, 0.2, 0.15))   # Schreibschutz-Schalter
		_:
			# USB-A-Stecker aus Metall an der Stirnseite
			Build.box(bootstick, Vector3(0.012, 0.0045, 0.012), Vector3(0, g.y / 2, g.z / 2 + 0.006), metall)
			if id == "multiboot":
				var l := Build.label(bootstick, "FLINKDISK 128", Vector3(0, g.y + 0.0004, -0.002), 20, Color(1, 1, 1), 0.0001)
				l.rotation_degrees = Vector3(-90, 180, 0)


## Unsichtbarer Quader in Modellgröße: die Fokus-Umrandung (Interactable) misst nur direkte Meshes.
func _huelle(dev: Node3D, g: Vector3) -> void:
	var h: MeshInstance3D = dev.get_node_or_null("Huelle")
	if h == null:
		h = MeshInstance3D.new()
		h.name = "Huelle"
		h.mesh = BoxMesh.new()
		var mat := StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(0, 0, 0, 0)
		h.material_override = mat
		h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dev.add_child(h)
	h.mesh.size = g
	h.position.y = g.y / 2


# ---------------------------------------------------------------- PC abstellen

func _place_zone() -> void:
	place_zone = Clickable.new()
	place_zone.display_name = "Werkbank %d" % no
	place_zone.position = Vector3(-0.15, TOP, 0.0)
	add_child(place_zone)
	_ghost = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(OfficePC.W, OfficePC.H, OfficePC.D)
	_ghost.mesh = bm
	_ghost.position.y = OfficePC.H / 2
	_ghost.material_override = Build.glow(Color(0.2, 0.6, 1.0, 0.25), false)
	place_zone.add_child(_ghost)
	Build.collider(place_zone, Vector3(W - 0.1, 0.06, D - 0.1), Vector3(0.15, 0.03, 0))
	place_zone.prompt_cb = func(_p): return "Werkbank %d – [E] PC hier abstellen" % no
	place_zone.on_interact = func(_p): Game.fall.place_pc(self)
	set_place_mode(false)


func set_place_mode(on: bool) -> void:
	place_zone.collision_layer = 1 if on else 0
	_ghost.visible = on


## Entnimmt ein neues Patchkabel aus der Schublade (ein Ende in die Hand, eins auf die Werkbank).
func spawn_patch(player) -> Cable:
	return _spawn("patch", "rj45", "RJ45-Stecker (Patchkabel)", Color(0.15, 0.35, 0.8), Color(0.15, 0.35, 0.8), "rj45", player, 2.0)


func spawn_power(player) -> Cable:
	return _spawn("power", "schuko", "Schuko-Stecker (Werkstattkabel)", Color(0.08, 0.08, 0.08), Color(0.05, 0.05, 0.05), "c13", player, 1.8)


func _spawn(kind: String, conn_a: String, lbl_a: String, col: Color, cable_col: Color, conn_b: String, player, length: float) -> Cable:
	if player and player.held_plug:
		Game.msg("Du hältst bereits einen Stecker. [Q] legt ihn ab.")
		return null
	var x := 0.7 + (_spawned % 4) * 0.06
	_spawned += 1
	var c: Cable = Cable.new().setup(kind, cable_col, length, 0.003 if kind == "patch" else 0.0045)
	add_child(c)
	var lbl_b := lbl_a if conn_b == conn_a else "Kaltgerätestecker C13 (Werkstattkabel)"
	c.add_plug(conn_a, lbl_a + " Ende A" if conn_b == conn_a else lbl_a, col, rest(x, -0.05, PI))
	c.add_plug(conn_b, lbl_b + " Ende B" if conn_b == conn_a else lbl_b, col, rest(x, -0.12, PI))
	Game.add_time(10)
	if player:
		c.plug_a.take(player)
	Game.msg("%s entnommen." % ("Patchkabel" if kind == "patch" else "Kaltgerätekabel"))
	return c


## Hängt die gekauften Werkzeuge (Werkzeuge.KATALOG) in die untere Reihe der Lochwand.
func werkzeuge_zeigen() -> void:
	for c in _werkzeug_wand.get_children():
		c.queue_free()
	for i in Werkzeuge.KATALOG.size():
		var w: Dictionary = Werkzeuge.KATALOG[i]
		if not Werkzeuge.gekauft(w["id"]):
			continue
		var c := Clickable.new()
		c.display_name = w["name"]
		c.position = Vector3(-0.72 + i * 0.3, 0, 0)
		_werkzeug_wand.add_child(c)
		Werkzeuge.modell(c, w["id"])
		Build.collider(c, Vector3(0.1, 0.24, 0.06), Vector3(0, -0.11, -0.03))
		c.inspect_text = "%s\n%s\nWirkung: %s" % [w["name"], w["info"], w["effekt"]]
		var name_: String = w["name"]
		c.prompt_cb = func(_p): return "%s – [F] ansehen" % name_
		c.on_interact = func(_p): Game.msg("%s hängt griffbereit an der Lochwand und wirkt von selbst." % name_)
