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
var tester_dran := false
var getauscht := false
var tester_gelesen := false   ## Messwerte am Tester bei eingeschaltetem Netzteil abgelesen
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
	# Kabel vom Tester zum ATX-Stecker (stilisiert)
	Build.box(_tester, Vector3(0.12, 0.006, 0.006), Vector3(-0.07, 0.05, 0.03), Color(0.05, 0.05, 0.05))
	_tester.visible = false
	var nt := Clickable.new()
	nt.display_name = "Netzteil (750 W, ATX)"
	nt.position = Vector3(hw / 2 - 0.012, 0.054, 0.05)
	add_child(nt)
	Build.collider(nt, Vector3(0.012, 0.09, gd - 0.12))
	nt.prompt_cb = func(_p): return "Netzteil (750 W, ATX) – [E] gegen Ersatz-Netzteil tauschen"
	nt.on_interact = func(_p): tauschen()
	nt.inspect_cb = func(): return "Netzteil unter der Abdeckung, 750 W, ATX 3.0. Liefert +12 V (CPU, Grafikkarte), +5 V, +3,3 V und +5 V Standby.\nPrüfen: ATX-24-Pin vom Mainboard abziehen und den Netzteiltester anschließen – oder mit dem Multimeter an den Pins messen.\nNetzteile nie öffnen: Die Kondensatoren können auch ausgesteckt noch geladen sein.%s" % (
		"\nNeu eingebaut, alle Stecker angeschlossen." if getauscht else "")
	return self


## Baut den ATX-Stecker-Clickable (wird vom GamingPC an der Mainboardposition eingehängt).
func atx_stecker(atx: Clickable, mesh: MeshInstance3D) -> void:
	_atx_mesh = mesh
	atx.prompt_cb = func(_p): return _atx_prompt()
	atx.on_interact = func(_p): _atx_e()
	atx.on_alt = func(_p): _atx_r()
	atx.inspect_cb = func(): return "ATX-24-Pin-Stecker: Hauptstromversorgung des Mainboards (3,3 V, 5 V, 12 V, 5 V Standby, PS_ON, Power Good).\n%s" % (
		"Steckt am Mainboard, Rastnase eingerastet." if atx_am_board else ("Steckt am Netzteiltester." if tester_dran else "Abgezogen."))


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
		return "ATX-24-Pin-Stecker (am Tester) – [E] wieder ans Mainboard stecken"
	return "ATX-24-Pin-Stecker (abgezogen) – [E] ans Mainboard stecken"


func _atx_r() -> void:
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
	atx_am_board = true
	tester_dran = false
	_atx_mesh.position.x = 0.0
	Game.add_time(20)
	Game.fall.log_event("ATX-24-Pin wieder am Mainboard eingerastet")
	Game.msg("Klick – ATX-24-Pin sitzt wieder am Mainboard.")


func tauschen() -> void:
	if not _im_gehaeuse("netzteil"):
		return
	if getauscht:
		Game.msg("Das Ersatz-Netzteil ist bereits eingebaut.")
		return
	for w in [["Schraubendreher", "Werkzeug"], ["Ersatz-Netzteil 750 W", "Ersatzteile"]]:
		if not Game.fall.werkzeug.has(w[0]):
			Game.msg("Dafür brauchst du: %s – Schublade „%s“." % [w[0], w[1]])
			return
	if not atx_am_board:
		atx_am_board = true
		tester_dran = false
		_atx_mesh.position.x = 0.0
	defekt = false
	getauscht = true
	Game.add_time(900)
	Game.fall.log_event("Netzteil getauscht: alle Stecker ab, 4 Schrauben, Ersatz-Netzteil eingebaut, ATX, EPS, PCIe angeschlossen")
	Game.msg("Altes Netzteil ausgebaut, Ersatz-Netzteil (750 W) eingeschraubt, ATX-24-Pin, EPS und PCIe-Stromkabel angeschlossen.")


func _im_gehaeuse(teil: String) -> bool:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return false
	pc.eingriff.emit(teil)
	return true
