class_name Netzteil
extends Node3D
## Netzteil des GamingPC (Auftrag 1.7: +12 V bricht unter Last ein) mit ATX-24-Pin-Stecker und
## Netzteiltester. ATX-Toleranz +12 V: ±5 % = 11,40 … 12,60 V (ATX12V Design Guide, Tabelle der
## Ausgangsspannungen). Ein Tester belastet das Netzteil kaum: Ein schwaches Netzteil zeigt die
## Unterspannung trotzdem schon im Leerlauf an (hier 11,31 V), unter Volllast bricht es ganz ein.
## Lokal: Kind des Innenlebens (interior), gleiche Achsen wie der PC; Glasseite bei +X.

const LAST_BIS_AUS := 150.0   ## s Spielzeit Volllast, bis die 12 V zusammenbrechen
const SOLL := {"12": 12.0, "5": 5.0, "3": 3.3, "5sb": 5.0}

var pc = null                 ## GamingPC
var defekt := false
var atx_am_board := true
## ATX-24-Pin aufgesetzt, aber noch nicht eingerastet (Mainboard bekommt keinen sicheren Kontakt)
var atx_halb := false
var tester_dran := false
var getauscht := false
var tester_gelesen := false   ## Messwerte am Tester bei eingeschaltetem Netzteil abgelesen
## Zu lange Gehäuseschraube ragt ins Netzteil und berührt die Primärseite: beim nächsten Einschalten Kurzschluss
var kurzschluss := false
var durchgebrannt := false
var _rauch: CPUParticles3D
var _atx_mesh: MeshInstance3D
var _tester: Node3D
var _anzeige: Label3D


## Baut Tester (zunächst unsichtbar) und die anklickbare Netzteil-Abdeckung; ix = x der Mainboardwand.
func baue(pc_, _ix: float) -> Netzteil:
	pc = pc_
	var hw: float = pc.GW
	var gd: float = pc.GD
	_tester = Node3D.new()
	_tester.position = Vector3(hw / 2 + 0.07, 0.2, -0.12)
	add_child(_tester)
	Build.box(_tester, Vector3(0.025, 0.11, 0.075), Vector3.ZERO, Color(0.85, 0.8, 0.2))
	Build.box(_tester, Vector3(0.002, 0.05, 0.065), Vector3(0.0125, 0.025, 0), Color(0.1, 0.14, 0.1))
	_anzeige = Build.label(_tester, "", Vector3(0.0145, 0.025, 0), 24, Color(0.6, 1.0, 0.6), 0.00022)
	_anzeige.rotation_degrees.y = 90
	var l := Build.label(_tester, "ATX-NETZTEILTESTER", Vector3(0.0135, -0.03, 0), 16, Color(0.1, 0.1, 0.1), 0.0002)
	l.rotation_degrees.y = 90
	# 24-polige Buchse oben im Tester (der ATX-Stecker des Netzteils steckt direkt darin)
	Build.box(_tester, Vector3(0.014, 0.003, 0.055), Vector3(0, 0.0555, 0), Color(0.92, 0.92, 0.88))
	_tester.visible = false
	var nt := Clickable.new()
	nt.display_name = "Netzteil (750 W, ATX)"
	nt.position = Vector3(hw / 2 - 0.012, 0.054, 0.05)
	add_child(nt)
	Build.collider(nt, Vector3(0.012, 0.09, gd - 0.12))
	nt.prompt_cb = func(_p): return "Netzteil (750 W, ATX) – [E] gegen Ersatz-Netzteil tauschen (vorher alle Stecker ab)"
	nt.on_interact = func(_p): tauschen()
	nt.inspect_cb = func(): return "Netzteil unter der Abdeckung, 750 W, ATX 3.0. Liefert +12 V (CPU, Grafikkarte), +5 V, +3,3 V und +5 V Standby.\nPrüfen: ATX-24-Pin vom Mainboard abziehen und den Netzteiltester anschließen – oder mit dem Multimeter an den Pins messen.\nNetzteile nie öffnen: Die Kondensatoren können auch ausgesteckt noch geladen sein.%s" % (
		"\nNeu eingebaut, alle Stecker angeschlossen." if getauscht else "")
	return self


## Baut den ATX-Stecker-Clickable (wird vom GamingPC an der Mainboardposition eingehängt).
func atx_stecker(atx: Clickable, mesh: MeshInstance3D) -> void:
	_atx_mesh = mesh
	mesh.visible = false    # Stecker und Adern zeichnet NetzteilKabel
	atx.prompt_cb = func(_p): return _atx_prompt()
	atx.on_interact = func(_p): _atx_e()
	atx.on_alt = func(_p): _atx_r()
	atx.inspect_cb = func(): return "ATX-24-Pin-Stecker: Hauptstromversorgung des Mainboards (3,3 V, 5 V, 12 V, 5 V Standby, PS_ON, Power Good).\n%s" % (
		"Steckt am Mainboard, Rastnase eingerastet." if atx_am_board else ("Aufgesetzt, aber NICHT eingerastet – Rastnase steht ab, Stecker sitzt schief." if atx_halb else ("Steckt am Netzteiltester." if tester_dran else "Abgezogen.")))


## Netzteil startet das Mainboard nur mit eingestecktem ATX-24-Pin.
func versorgt_board() -> bool:
	return atx_am_board


func set_defekt(d: bool) -> void:
	defekt = d


## Spannungen, die der Tester gerade anzeigt (Leerlauf am Tester).
func messwerte() -> Dictionary:
	if defekt:
		return {"12": 11.31, "5": 5.04, "3": 3.31, "5sb": 5.02}
	return {"12": 12.08, "5": 5.03, "3": 3.32, "5sb": 5.01}


func zwoelf_ok() -> bool:
	var u: float = messwerte()["12"]
	return u >= 11.40 and u <= 12.60


## Anzeige am Tester aktualisieren (vom GamingPC je Frame aufgerufen).
func aktualisieren() -> void:
	_tester.visible = tester_dran
	if not tester_dran:
		return
	if not pc.has_power():
		_anzeige.text = "---"
		return
	var m := messwerte()
	_anzeige.text = "+12V %.2f %s\n+5V %.2f\n+3,3V %.2f\n+5VSB %.2f\nPG 280ms" % [m["12"], "LL" if not zwoelf_ok() else "OK", m["5"], m["3"], m["5sb"]]
	if not tester_gelesen:
		tester_gelesen = true
		Game.msg("Netzteiltester: +12 V %s V %s, +5 V %s V, +3,3 V %s V, +5 V SB %s V, Power Good 280 ms." % [
			_v(m["12"]), "UNTER der Toleranz (11,40 … 12,60 V)" if not zwoelf_ok() else "in Ordnung", _v(m["5"]), _v(m["3"]), _v(m["5sb"])])
		if Game.fall:
			Game.fall.log_event("Netzteiltester: +12 V %s V (%s)" % [_v(m["12"]), "zu niedrig" if not zwoelf_ok() else "i. O."])


## Spannung mit Dezimalkomma (deutsche Schreibweise in Meldungen).
static func _v(u: float) -> String:
	return ("%.2f" % u).replace(".", ",")


func _atx_prompt() -> String:
	if atx_am_board:
		var r := " · [R] abziehen und an den Netzteiltester stecken" if Game.fall and Game.fall.werkzeug.has("Netzteiltester") else " · [R] abziehen"
		return "ATX-24-Pin-Stecker – steckt%s" % r
	if tester_dran:
		return "ATX-24-Pin-Stecker (am Tester) – [E] vom Tester abziehen und am Mainboard aufsetzen · [R] vom Tester abziehen"
	if atx_halb:
		return "ATX-24-Pin-Stecker (aufgesetzt) – [E] bis zum Einrasten eindrücken · [R] wieder abziehen"
	return "ATX-24-Pin-Stecker (abgezogen) – [E] am Mainboard aufsetzen"


func _atx_r() -> void:
	if (tester_dran or atx_halb) and _im_gehaeuse("atx"):
		tester_dran = false
		atx_halb = false
		Game.add_time(10)
		Game.msg("ATX-24-Pin abgezogen, er hängt lose aus der Kabeltülle.")
		return
	if not atx_am_board or not _im_gehaeuse("atx"):
		return
	atx_am_board = false
	tester_dran = Game.fall.werkzeug.has("Netzteiltester")
	tester_gelesen = false
	_atx_mesh.position.x = 0.02
	Game.add_time(30)
	Game.fall.log_event("ATX-24-Pin vom Mainboard abgezogen%s" % (", Netzteiltester angeschlossen" if tester_dran else ""))
	Game.msg("Rastnase gedrückt, ATX-24-Pin abgezogen.%s" % (" Netzteiltester angesteckt – jetzt Netzkabel rein und Netzteilschalter auf I." if tester_dran else ""))


func _atx_e() -> void:
	if atx_am_board or not _im_gehaeuse("atx"):
		return
	if not atx_halb:
		atx_halb = true
		tester_dran = false
		Game.add_time(10)
		Game.msg("ATX-24-Pin am Mainboard aufgesetzt – Codierung passt, aber noch nicht eingerastet. [E] fest eindrücken.")
		return
	atx_halb = false
	atx_am_board = true
	tester_dran = false
	_atx_mesh.position.x = 0.0
	Game.add_time(20)
	Game.fall.log_event("ATX-24-Pin wieder am Mainboard eingerastet")
	Game.msg("Klick – ATX-24-Pin sitzt wieder am Mainboard.")


func tauschen() -> void:
	if not _im_gehaeuse("netzteil"):
		return
	if getauscht and not durchgebrannt:
		Game.msg("Das Ersatz-Netzteil ist bereits eingebaut.")
		return
	for w in [["Schraubendreher", "Werkzeug"], ["Ersatz-Netzteil 750 W", "Ersatzteile"]]:
		if not Game.fall.werkzeug.has(w[0]):
			Game.msg("Dafür brauchst du: %s – Schublade „%s“." % [w[0], w[1]])
			return
	if not pc.schrauben.alle_lose("netzteil"):
		Game.msg("Das Netzteil ist noch an der Rückwand verschraubt: erst die vier Schrauben lösen.")
		return
	var noch: Array = pc.verkabelung.gesteckt()
	if not noch.is_empty():
		Game.msg("Erst alle Netzteilstecker abziehen. Steckt noch: %s." % ", ".join(noch))
		return
	defekt = false
	durchgebrannt = false
	kurzschluss = false
	if _rauch:
		_rauch.emitting = false
	getauscht = true
	atx_halb = false
	pc.verkabelung.neues_netzteil()
	pc.schrauben.eingesetzt("netzteil")
	Game.add_time(720)
	Game.fall.log_event("Netzteil getauscht: altes Netzteil samt Kabeln heraus, Ersatz-Netzteil eingesetzt, eigene Kabel verlegt")
	Game.msg("Altes Netzteil samt Kabeln ausgebaut, Ersatz-Netzteil eingesetzt und seine Kabel verlegt – jetzt hinten festschrauben. Modulare Kabel nie mischen: Die Belegung am Netzteil ist nicht genormt. Jetzt alle Stecker anschließen.")


## Kurzschluss im Netzteil: Knall, Rauch, Sicherung im Netzteil durch – Netzteil tauschen.
func abrauchen() -> void:
	kurzschluss = false
	durchgebrannt = true
	if not _rauch:
		_rauch = CPUParticles3D.new()
		_rauch.position = Vector3(pc.GW / 2 - 0.03, 0.1, 0.12)
		_rauch.amount = 40
		_rauch.lifetime = 3.5
		_rauch.one_shot = false
		_rauch.direction = Vector3.UP
		_rauch.spread = 25.0
		_rauch.gravity = Vector3(0, 0.05, 0)
		_rauch.initial_velocity_min = 0.03
		_rauch.initial_velocity_max = 0.08
		var m := QuadMesh.new()
		m.size = Vector2(0.09, 0.09)
		var gr := Gradient.new()
		gr.set_color(0, Color(1, 1, 1, 0.55))
		gr.set_color(1, Color(1, 1, 1, 0.0))
		var tex := GradientTexture2D.new()
		tex.gradient = gr
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = tex
		mat.albedo_color = Color(0.72, 0.72, 0.74)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		m.material = mat
		_rauch.angle_min = 0.0
		_rauch.angle_max = 360.0
		_rauch.scale_amount_min = 0.5
		_rauch.scale_amount_max = 1.2
		var kurve := Curve.new()
		kurve.add_point(Vector2(0, 0.4))
		kurve.add_point(Vector2(1, 2.2))
		_rauch.scale_amount_curve = kurve
		_rauch.mesh = m
		add_child(_rauch)
	_rauch.emitting = true
	get_tree().create_timer(12.0).timeout.connect(func(): if _rauch: _rauch.emitting = false)
	Game.msg("PENG – ein Knall, beißender Geruch, Rauch steigt aus dem Netzteil! Sofort Netzstecker ziehen. Die zu lange Schraube hat im Netzteil einen Kurzschluss verursacht.")
	Schadenskasse.melden("Netzteil", "zu lange Ersatzschraube hat im Netzteil einen Kurzschluss verursacht – Netzteil durchgebrannt", 109)
	if Game.fall:
		Game.fall.log_event("Netzteil abgeraucht (Kurzschluss durch zu lange Schraube)")


func _im_gehaeuse(teil: String) -> bool:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return false
	pc.eingriff.emit(teil)
	return true
