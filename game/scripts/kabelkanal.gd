class_name Kabelkanal
extends Node3D
## Brüstungskanal an der Wand über einer Werkbank: 4 Schuko-Steckdosen, 4 Netzwerkdosen (RJ45)
## und ein beleuchteter Hauptschalter. Lokal: Vorderseite zeigt nach -Z (in den Raum), Mitte bei x = 0,
## Unterkante bei y = 0. Die Netzwerkdosen sind fest auf das Patchpanel im Serverschrank verlegt.

const WIDTH := 1.96
const HEIGHT := 0.13
const DEPTH := 0.065

var bench_no := 1
var on := true
var sockets: Array = []   ## Schuko-Ports
var jacks: Array = []     ## RJ45-Ports, Meta "panel" = Patchpanel-Port (1-basiert)
var _lamp: MeshInstance3D


func setup(no: int) -> Kabelkanal:
	bench_no = no
	return self


func is_on() -> bool:
	return on


func _ready() -> void:
	var white := Color(0.93, 0.93, 0.91)
	var z0 := -DEPTH
	Build.box(self, Vector3(WIDTH, HEIGHT, DEPTH), Vector3(0, HEIGHT / 2, -DEPTH / 2), white)
	# Deckel-Fugen und Endkappen
	Build.box(self, Vector3(WIDTH, 0.003, 0.002), Vector3(0, HEIGHT - 0.012, z0 - 0.001), Color(0.8, 0.8, 0.78))
	Build.box(self, Vector3(WIDTH, 0.003, 0.002), Vector3(0, 0.012, z0 - 0.001), Color(0.8, 0.8, 0.78))
	for x in [-WIDTH / 2, WIDTH / 2]:
		Build.box(self, Vector3(0.012, HEIGHT + 0.004, DEPTH + 0.004), Vector3(x, HEIGHT / 2, -DEPTH / 2), Color(0.85, 0.85, 0.83))
	var cy := HEIGHT / 2
	# Hauptschalter (rot beleuchtet) ganz links
	var sw := Clickable.new()
	sw.display_name = "Hauptschalter Werkbank %d" % bench_no
	sw.position = Vector3(-0.86, cy, z0 - 0.002)
	add_child(sw)
	Build.box(sw, Vector3(0.07, 0.07, 0.004), Vector3.ZERO, Color(0.97, 0.97, 0.95))
	_lamp = Build.led(sw, Vector3(0, 0, -0.008), 0.03)
	_lamp.scale = Vector3(1, 1.4, 6)
	Build.collider(sw, Vector3(0.07, 0.07, 0.03))
	var sl := Build.label(sw, "0 / I", Vector3(0, -0.03, -0.003), 24, Color(0.25, 0.25, 0.25), 0.0005)
	sl.rotation_degrees.y = 180
	sw.prompt_cb = func(_p): return "Hauptschalter Werkbank %d (%s) – [E] umschalten" % [bench_no, "ein" if on else "aus"]
	sw.on_interact = func(_p): _toggle()
	sw.inspect_cb = func(): return "Beleuchteter Wippschalter. Schaltet alle Steckdosen dieses Arbeitsplatzes (2-polig).\nLeuchtet rot = Spannung liegt an. Aktuell: %s" % ("ein" if on else "aus")
	# 4 Schuko-Steckdosen
	for i in 4:
		var x := -0.72 + i * 0.085
		Build.box(self, Vector3(0.08, 0.08, 0.004), Vector3(x, cy, z0 - 0.002), Color(0.97, 0.97, 0.95))
		var p := Port.new()
		p.port_type = "schuko"
		p.label_text = "Werkbank %d – Steckdose %d (Schuko)" % [bench_no, i + 1]
		p.display_name = p.label_text
		p.device = self
		p.info = "230 V Schutzkontakt-Steckdose (Typ F) im Brüstungskanal, über den Hauptschalter geschaltet."
		p.position = Vector3(x, cy, z0 - 0.004)
		p.rotation_degrees.y = 180
		add_child(p)
		p.build_face(Vector2(0.038, 0.038), Color(0.88, 0.88, 0.86), true)
		for sx in [-0.0095, 0.0095]:
			Build.box(p, Vector3(0.004, 0.004, 0.003), Vector3(sx, 0, 0.0016), Color(0.1, 0.1, 0.1))
		Build.box(p, Vector3(0.003, 0.008, 0.002), Vector3(0, 0.017, 0.0016), Color(0.75, 0.75, 0.76))
		Build.box(p, Vector3(0.003, 0.008, 0.002), Vector3(0, -0.017, 0.0016), Color(0.75, 0.75, 0.76))
		sockets.append(p)
	# 4 Netzwerkdosen (Keystone) rechts
	for i in 4:
		var x := 0.62 + i * 0.07
		Build.box(self, Vector3(0.06, 0.08, 0.004), Vector3(x, cy, z0 - 0.002), Color(0.97, 0.97, 0.95))
		var j := Port.new()
		j.port_type = "rj45"
		var panel := (bench_no - 1) * 4 + i + 1
		j.label_text = "Netzwerkdose WB%d-%d (Patchpanel Port %d)" % [bench_no, i + 1, panel]
		j.display_name = j.label_text
		j.short_label = "WB%d-%d" % [bench_no, i + 1]
		j.device = self
		j.set_meta("net", "jack")
		j.set_meta("panel", panel)
		j.info = "RJ45-Datendose (Cat 6A), fest verlegt zum Patchpanel im Serverschrank, Port %d.\nOb die Dose „lebt“, entscheidet die Rangierung im Schrank: Patchpanel-Port %d muss per Patchkabel auf einen Switch-Port gesteckt sein." % [panel, panel]
		j.position = Vector3(x, cy + 0.008, z0 - 0.004)
		j.rotation_degrees.y = 180
		add_child(j)
		j.build_face(Vector2(0.0125, 0.0105), Color(0.03, 0.03, 0.03), false, Vector3(0, -0.019, 0.0012))
		jacks.append(j)
	var tag := Build.label(self, "WB%d · 230 V · LAN" % bench_no, Vector3(0.2, cy, z0 - 0.003), 32, Color(0.45, 0.45, 0.45), 0.0007)
	tag.rotation_degrees.y = 180
	_update()


func _toggle() -> void:
	on = not on
	Game.add_time(2)
	Game.msg("Werkbank %d: Steckdosen %s." % [bench_no, "eingeschaltet" if on else "ausgeschaltet"])
	_update()


func _update() -> void:
	Build.set_led(_lamp, on, Color(1.0, 0.18, 0.12))
