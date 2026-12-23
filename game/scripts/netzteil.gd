class_name Netzteil
extends Node3D
## Netzteil des GamingPC (Auftrag 1.7: +12 V bricht unter Last ein) mit ATX-24-Pin-Stecker und
## Netzteiltester. ATX-Toleranz +12 V: ±5 % = 11,40 … 12,60 V (ATX12V Design Guide, Tabelle der
## Ausgangsspannungen). Ein Tester belastet das Netzteil kaum: Ein schwaches Netzteil zeigt die
## Unterspannung trotzdem schon im Leerlauf an (hier 11,31 V), unter Volllast bricht es ganz ein.
## Tausch in Schritten wie am echten Gerät: Blende der Netzteilabdeckung abnehmen, Kaltgerätekabel und alle
## Stecker ab, vier Schrauben hinten lösen, Netzteil zur Glasseite herausziehen (liegt danach auf der Werkbank),
## Ersatz-Netzteil einschieben, verschrauben, Kabel stecken, Blende einsetzen. Das Bauteil zeichnet NetzteilModell.
## Lokal: Kind des Innenlebens (interior), gleiche Achsen wie der PC; Glasseite bei +X.

const LAST_BIS_AUS := 150.0   ## s Spielzeit Volllast, bis die 12 V zusammenbrechen
const ERSATZ := "Ersatz-Netzteil 750 W"
const MITTE := Vector3(0, 0.053, 0.142)      ## Gehäusemitte des eingebauten Netzteils im Innenraum
const ABLAGE := Vector3(-0.43, 0.075, -0.2)  ## ausgebautes Netzteil auf der Werkbank (lokal, über der Matte)
const SOLL := {"12": 12.0, "5": 5.0, "3": 3.3, "5sb": 5.0}

var pc = null                 ## GamingPC
var defekt := false
var drin := true              ## Netzteil sitzt im Schacht
var blende_ab := false        ## Blende der Netzteilabdeckung (Glasseite) abgenommen
var altteil: Clickable        ## ausgebautes Netzteil auf der Werkbank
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
var _alt_optik := false       ## Staub und vergilbtes Schild am Netzteil im Gehäuse
var _modell: NetzteilModell
var _schacht: Clickable
var _blende: Node3D
var _blende_klick: Clickable
var _atx_mesh: MeshInstance3D
var _tester: Node3D
var _anzeige: Label3D


## Baut Tester (zunächst unsichtbar) und die anklickbare Netzteil-Abdeckung; ix = x der Mainboardwand.
func baue(pc_, _ix: float) -> Netzteil:
	pc = pc_
	var hw: float = pc.GW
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
	_baue_blende()
	_schacht = Clickable.new()
	_schacht.display_name = "Netzteil (750 W, ATX)"
	_schacht.position = MITTE
	add_child(_schacht)
	Build.collider(_schacht, NetzteilModell.G)
	_schacht.prompt_cb = func(_p): return _schacht_prompt()
	_schacht.on_interact = func(_p):
		if drin:
			ausbauen()
		else:
			einsetzen()
	_schacht.inspect_cb = func(): return _ansicht()
	_modell_setzen(NetzteilModell.neu(false))
	_aktualisieren.call_deferred()
	return self


## Abnehmbare Blende vor dem Netzteilschacht: Ausschnitt mit Blick auf das Typenschild, Schriftzug.
func _baue_blende() -> void:
	_blende = Node3D.new()
	add_child(_blende)
	_blende.position = Vector3(pc.GW / 2 - 0.005, 0.0525, 0)
	var farbe := Color(0.09, 0.09, 0.1)
	var l: float = pc.GD - 0.01
	for t in [[0.018, -0.0395, l, 0.0], [0.018, 0.0395, l, 0.0], [0.061, 0.0, 0.295, -0.0725], [0.061, 0.0, 0.021, 0.2095]]:
		Build.box(_blende, Vector3(0.002, t[0], t[2]), Vector3(0, t[1], t[3]), farbe)
	var s := Build.label(_blende, "AERION", Vector3(0.0014, 0, -0.09), 40, Color(0.5, 0.5, 0.55), 0.0005)
	s.rotation_degrees.y = 90
	_blende_klick = Clickable.new()
	_blende_klick.display_name = "Blende der Netzteilabdeckung"
	_blende_klick.position = _blende.position
	add_child(_blende_klick)
	Build.collider(_blende_klick, Vector3(0.004, 0.097, l))
	_blende_klick.prompt_cb = func(_p): return "Blende der Netzteilabdeckung – [E] ausklipsen (dahinter sitzt das Netzteil)"
	_blende_klick.on_interact = func(_p): blende_abnehmen()
	_blende_klick.inspect_text = "Blende vor dem Netzteilschacht, nur geklipst. Dahinter: das Netzteil mit seinem Anschlussfeld für die modularen Kabel.\nDurch den Ausschnitt ist das Typenschild zu lesen."


func blende_abnehmen() -> void:
	if blende_ab or not _im_gehaeuse("blende"):
		return
	blende_ab = true
	Game.add_time(15)
	_blende.reparent(pc._seite, false)   # lehnt mit der Glasscheibe an der Wand
	_blende.position = Vector3(0.008, -pc.GH / 2 + 0.055, 0)
	Game.msg("Blende ausgeklipst und zum Seitenteil gestellt. Jetzt ist das Netzteil von der Seite erreichbar.")
	_aktualisieren()


## Blende wieder einklipsen (geschieht beim Anbringen des Seitenteils mit).
func blende_zu() -> void:
	if not blende_ab:
		return
	blende_ab = false
	_blende.reparent(self, false)
	_blende.position = Vector3(pc.GW / 2 - 0.005, 0.0525, 0)
	Game.add_time(15)
	_aktualisieren()


func _modell_setzen(m: NetzteilModell) -> void:
	if _modell and is_instance_valid(_modell) and _modell.get_parent() == self:
		_modell.queue_free()
	_modell = m
	add_child(m)
	m.position = MITTE


## Klickflächen je nach Zustand; ohne Netzteil verschwinden auch C14-Buchse und Wippschalter.
func _aktualisieren() -> void:
	_schalten(_blende_klick, not blende_ab)
	_schalten(_schacht, blende_ab)
	for n in [pc.c14, pc.psu_schalter]:
		n.visible = drin
		_schalten(n, drin)


func _schalten(n: Node, an: bool) -> void:
	for c in n.find_children("*", "CollisionShape3D", true, false):
		c.disabled = not an


## Was vor dem Herausziehen noch ab oder gelöst werden muss (Anzeigenamen, leer = frei).
func hindernisse() -> Array:
	var l: Array = []
	if pc.c14.plug != null:
		l.append("Kaltgerätekabel hinten")
	l.append_array(pc.verkabelung.gesteckt())
	var fest := 0
	for sc in pc.schrauben.schrauben["netzteil"]:
		if sc.ist_drin():
			fest += 1
	if fest > 0:
		l.append("%d %s an der Rückwand" % [fest, "Schraube" if fest == 1 else "Schrauben"])
	return l


func _schacht_prompt() -> String:
	if drin:
		var h := hindernisse()
		return "Netzteil (750 W, ATX) – [E] herausziehen%s" % ("" if h.is_empty() else " (noch ab: %s)" % ", ".join(h))
	return "Netzteilschacht (leer) – [E] %s" % ("Ersatz-Netzteil einschieben" if _hat_ersatz() else "ausgebautes Netzteil wieder einschieben")


func _ansicht() -> String:
	if not drin:
		return "Leerer Netzteilschacht: hinten die Öffnung mit vier Schraubenlöchern (eine Bohrung ist versetzt, so passt das Netzteil nur in den vorgesehenen Lagen), unten das Gitter mit Staubfilter für den Lüfter."
	var h := hindernisse()
	return "Modulares ATX-Netzteil, 750 W, 80 PLUS Gold, 150 × 86 × 160 mm. Liefert +12 V (CPU, Grafikkarte), +5 V, +3,3 V und +5 V Standby.\nPrüfen: ATX-24-Pin vom Mainboard abziehen und den Netzteiltester anschließen.\nNetzteile nie öffnen: Die Kondensatoren können auch ausgesteckt noch geladen sein.\n%s" % (
		"Alles ab – es lässt sich herausziehen." if h.is_empty() else "Vor dem Ausbau noch ab: %s." % ", ".join(h))


func _hat_ersatz() -> bool:
	return Game.fall != null and Game.fall.werkzeug.has(ERSATZ)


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
	_alt_optik = d
	_modell_setzen(NetzteilModell.neu(d))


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
	if not drin:
		return "ATX-24-Pin-Buchse am Mainboard – leer, kein Netzteil eingebaut"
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


## Netzteil samt Kabeln zur Glasseite herausziehen; es liegt danach auf der Werkbank.
func ausbauen() -> bool:
	if not drin or not _im_gehaeuse("netzteil"):
		return false
	if not blende_ab:
		Game.msg("Erst die Blende der Netzteilabdeckung ausklipsen.")
		return false
	var h := hindernisse()
	if not h.is_empty():
		Game.msg("Das Netzteil kommt noch nicht heraus. Erst ab bzw. lösen: %s." % ", ".join(h))
		return false
	drin = false
	atx_halb = false
	if _rauch:
		_rauch.emitting = false
	_ablegen()
	Game.add_time(240)
	if Game.fall:
		Game.fall.log_event("Netzteil samt Kabeln ausgebaut")
	Game.msg("Netzteil mit einer Hand gestützt, zur Glasseite herausgezogen und samt Kabeln auf die Werkbank gelegt.")
	_aktualisieren()
	return true


## Ersatz-Netzteil einschieben (ohne Ersatz: das ausgebaute wieder). Schrauben und Stecker folgen einzeln.
func einsetzen() -> bool:
	if drin or not _im_gehaeuse("netzteil"):
		return false
	var neu := _hat_ersatz()
	drin = true
	if neu:
		defekt = false
		durchgebrannt = false
		getauscht = true
		_modell_setzen(NetzteilModell.neu(false))
	else:
		var alt := _alt_optik
		altteil.queue_free()
		altteil = null
		_modell_setzen(NetzteilModell.neu(alt))
	kurzschluss = false
	_modell.position = MITTE + Vector3(0.3, 0, 0)
	create_tween().tween_property(_modell, "position", MITTE, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if neu:
		_alt_optik = false
	pc.verkabelung.neues_netzteil()
	pc.schrauben.eingesetzt("netzteil")
	Game.add_time(420)
	if Game.fall:
		Game.fall.log_event("%s eingeschoben, eigene Kabel verlegt" % ("Ersatz-Netzteil" if neu else "Altes Netzteil wieder"))
	Game.msg("%s eingeschoben, Lüfter nach unten zum Staubfilter, Kabel verlegt. Jetzt hinten verschrauben und alle Stecker anschließen.%s" % [
		"Ersatz-Netzteil" if neu else "Altes Netzteil wieder", " Die alten Kabel nicht weiterverwenden: Die Belegung am Netzteil ist nicht genormt." if neu else ""])
	_aktualisieren()
	return true


## Ausgebautes Netzteil auf der Werkbank: Lüfter zum Spieler, Typenschild oben.
func _ablegen() -> void:
	var start: Transform3D = _modell.global_transform
	var seite: Vector3 = pc.global_transform.basis.x.normalized()
	_modell.queue_free()
	if altteil and is_instance_valid(altteil):
		altteil.queue_free()   # früher ausgebautes Netzteil geht in den Elektroschrott
	altteil = Clickable.new()
	altteil.display_name = "Ausgebautes Netzteil"
	var bank: Node3D = Game.bench if Game.bench else get_tree().current_scene
	bank.add_child(altteil)
	altteil.transform = Transform3D(Basis(Vector3.UP, Vector3.BACK, Vector3.RIGHT), ABLAGE + Vector3(0, Workbench.TOP, 0))
	Build.collider(altteil, NetzteilModell.G)
	var m := NetzteilModell.neu(_alt_optik, true)
	altteil.add_child(m)
	altteil.prompt_cb = func(_p): return "Ausgebautes Netzteil – [F] genau ansehen"
	altteil.inspect_cb = func(): return "Ausgebautes Netzteil samt seinen modularen Kabeln.%s\nEntsorgung: Elektroschrott nach ElektroG, nicht in den Restmüll. Nie öffnen." % (
		" Es riecht verbrannt, am Wabengitter sind Rußspuren." if durchgebrannt else (" Staub im Lüftergitter, +12 V bricht unter Last ein." if defekt else ""))
	m.global_transform = start
	var tw := m.create_tween()
	tw.tween_property(m, "global_position", start.origin + seite * 0.28, 0.6).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(m, "transform", Transform3D.IDENTITY, 0.6).set_trans(Tween.TRANS_CUBIC)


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
	if not drin and teil == "atx":
		Game.msg("Im Gehäuse steckt kein Netzteil. Erst eines einbauen.")
		return false
	pc.eingriff.emit(teil)
	return true


func _exit_tree() -> void:
	if is_instance_valid(altteil):
		altteil.queue_free()
