class_name RackMontage
extends Node3D
## Einbau eines Rackservers in Rack 02 (Auftrag 7.9): werkzeuglose Gleitschienen links und rechts, die vorn und hinten
## in die Vierkantlochung der Profilschienen einrasten (alle vier Enden auf derselben HE, sonst klemmt der Server),
## Käfigmuttern M6 für die Rändelschrauben der Frontwinkel, Server zu zweit vom Rollwagen auf die Schienen heben,
## einschieben, Frontwinkel verschrauben. Freie HE müssen vorher von Blindplatten befreit werden.
## Lokal = Rack42 (Kind des Racks): Front -Z, von vorn gesehen +X links. Ende "vl" = vorn links usw.

const HE_WAHL := [10, 11, 24]
const KAEFIG_WAHL := [10, 11, 24, 25]
const POST_X := 0.236

var rack: Rack42
var server: RackServer
var schienen := {"vl": 0, "vr": 0, "hl": 0, "hr": 0}   ## HE, in der das Schienenende eingerastet ist (0 = keins)
var kaefig := {"l": 0, "r": 0}                          ## HE der Käfigmutter je Seite
var schrauben := {"l": false, "r": false}
var zustand := "wagen"         ## "wagen" (auf dem Rollwagen), "eingeschoben", "verschraubt"
var einbau_he := 0
var helfer := false            ## Jonas hilft beim Heben
var allein := false            ## allein gehoben
var klemmt := 0                ## Versuche mit schiefen Schienen
var _schiene_mesh := {}
var _griff: Clickable
var _ohr: Dictionary = {}


func baue(r: Rack42, s: RackServer, wagen_pos: Vector3, wagen_h: float) -> void:
	rack = r
	server = s
	r.add_child(self)
	for ende in ["vl", "vr", "hl", "hr"]:
		var e: String = ende
		var c := Clickable.new()
		var links := e.ends_with("l")
		var vorn := e.begins_with("v")
		c.display_name = "Profilschiene %s %s" % ["vorn" if vorn else "hinten", "links" if links else "rechts"]
		c.position = Vector3(POST_X * (1.0 if links else -1.0), Rack42.he_y(1) + Rack42.ANZ * Rack42.HE / 2, (Rack42.VORN_Z + 0.02) if vorn else (Rack42.HINTEN_Z - 0.02))
		add_child(c)
		Build.collider(c, Vector3(0.012, Rack42.ANZ * Rack42.HE, 0.02))
		c.prompt_cb = func(_p): return _post_prompt(e)
		c.on_interact = func(_p): schiene_dialog(e)
		c.on_alt = func(_p): _post_alt(e)
		c.inspect_cb = func(): return _post_info(e)
		var m := Build.box(self, Vector3(0.02, 0.03, 0.3), Vector3.ZERO, Color(0.7, 0.71, 0.73))
		m.visible = false
		_schiene_mesh[e] = m
	# Server auf dem Rollwagen: Griff zum Anheben
	var raum := r.get_parent() as Node3D
	server.an = false
	raum.add_child(server)
	server.global_position = wagen_pos + Vector3(0, wagen_h + RackServer.H / 2 + 0.001, -0.3)
	server.rotation = Vector3.ZERO
	_griff = Clickable.new()
	_griff.display_name = "Server %s (28 kg)" % server.server_name
	server.add_child(_griff)
	Build.collider(_griff, Vector3(RackServer.B, RackServer.H, 0.5), Vector3(0, 0, 0.3))
	_griff.prompt_cb = func(_p): return "%s auf dem Rollwagen (28 kg) – [E] anheben und auf die Schienen setzen · [F] Nahansicht" % server.server_name if zustand == "wagen" else ""
	_griff.on_interact = func(_p): einheben()
	_griff.inspect_text = "Neuer Dateiserver, 2 HE, ca. 28 kg mit Laufwerken. Mitgeliefert: Gleitschienen (werkzeuglos), 4 Käfigmuttern M6 mit Rändelschrauben, 2 Kaltgerätekabel C13/C14.\nAb 25 kg zu zweit heben (Arbeitsschutz)."
	for side in ["l", "r"]:
		var sd: String = side
		var o := Clickable.new()
		o.display_name = "Rändelschraube Frontwinkel %s" % ("links" if sd == "l" else "rechts")
		o.position = Vector3((Rack42.PANEL_W / 2 - 0.011) * (1.0 if sd == "l" else -1.0), 0.02, -0.012)
		server.add_child(o)
		Build.cylinder(o, 0.005, 0.008, Vector3(0, 0, -0.002), Color(0.6, 0.6, 0.62), true)
		Build.collider(o, Vector3(0.018, 0.02, 0.02))
		o.collision_layer = 0
		o.prompt_cb = func(_p): return "Rändelschraube Frontwinkel %s – [E] %s" % ["links" if sd == "l" else "rechts", "lösen" if schrauben[sd] else "eindrehen (Käfigmutter M6)"]
		o.on_interact = func(_p): schraube(sd)
		_ohr[sd] = o


func _post_alt(e: String) -> void:
	if e.begins_with("v"):
		kaefig_dialog("l" if e.ends_with("l") else "r")


func _post_prompt(e: String) -> String:
	var vorn := e.begins_with("v")
	var t := "Profilschiene %s – [E] %s" % ["vorn" if vorn else "hinten", ("Schienenende umsetzen (jetzt HE %d)" % schienen[e]) if schienen[e] > 0 else "Gleitschiene einrasten"]
	if vorn:
		var s := "l" if e.ends_with("l") else "r"
		t += " · [R] Käfigmutter %s" % (("umsetzen (jetzt HE %d)" % kaefig[s]) if kaefig[s] > 0 else "einsetzen")
	return t


func _post_info(e: String) -> String:
	var t := "Profilschiene mit Vierkantlochung 9,5 mm, je HE drei Löcher (HE-Nummern vorn links an der Schiene).\n"
	t += "Gleitschiene: %s\n" % (("eingerastet in HE %d" % schienen[e]) if schienen[e] > 0 else "noch nicht montiert")
	if e.begins_with("v"):
		var s := "l" if e.ends_with("l") else "r"
		t += "Käfigmutter: %s" % (("HE %d" % kaefig[s]) if kaefig[s] > 0 else "keine")
	return t


func schiene_dialog(e: String) -> void:
	if zustand != "wagen":
		Game.msg("Der Server sitzt schon auf den Schienen.")
		return
	if (e.begins_with("v") and not rack.tuer_vorn_offen) or (e.begins_with("h") and not rack.tuer_hinten_offen):
		Game.msg("Erst die Tür öffnen.")
		return
	var opts: Array = []
	for u in HE_WAHL:
		var uu: int = u
		opts.append(["HE %d%s" % [uu, " (Unterkante des Servers)" if uu == HE_WAHL[0] else ""], func():
			Game.hud.close_dialog()
			schiene_setzen(e, uu)])
	opts.append(["Abbrechen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Gleitschiene einrasten", "In welche Höheneinheit rastet das Schienenende %s %s ein?\n(Unterkante des Servers; ein 2-HE-Server belegt diese und die HE darüber.)" % ["vorn" if e.begins_with("v") else "hinten", "links" if e.ends_with("l") else "rechts"], opts)


func schiene_setzen(e: String, u: int) -> void:
	schienen[e] = u
	Game.add_time(25, "schrauben")
	Game.msg("Klick – Schienenende %s in HE %d eingerastet." % [e, u])
	_schienen_zeigen()
	if Game.fall and Game.fall.has_method("schiene_gesetzt"):
		Game.fall.schiene_gesetzt(e, u)


func _schienen_zeigen() -> void:
	for e in schienen:
		var m: MeshInstance3D = _schiene_mesh[e]
		m.visible = schienen[e] > 0
		var x: float = (POST_X - 0.008) * (1.0 if str(e).ends_with("l") else -1.0)
		var z: float = (Rack42.VORN_Z + 0.16) if str(e).begins_with("v") else (Rack42.HINTEN_Z - 0.16)
		m.position = Vector3(x, Rack42.he_y(maxi(1, schienen[e])) + 0.012, z)


func kaefig_dialog(s: String) -> void:
	if not rack.tuer_vorn_offen:
		Game.msg("Erst die Fronttür öffnen.")
		return
	var opts: Array = []
	for u in KAEFIG_WAHL:
		var uu: int = u
		opts.append(["HE %d" % uu, func():
			Game.hud.close_dialog()
			kaefig_setzen(s, uu)])
	opts.append(["Abbrechen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Käfigmutter M6 einsetzen", "Käfigmutter %s: In welche HE (mittleres Loch)?\nDie Frontwinkel eines 2-HE-Servers haben die Schraube in der oberen HE." % ("links" if s == "l" else "rechts"), opts)


func kaefig_setzen(s: String, u: int) -> void:
	kaefig[s] = u
	Game.add_time(30, "schrauben")
	Game.msg("Käfigmutter %s in HE %d eingeklipst (Käfigmutternzange)." % ["links" if s == "l" else "rechts", u])


func schienen_gleich() -> bool:
	var u: int = schienen["vl"]
	return u > 0 and schienen["vr"] == u and schienen["hl"] == u and schienen["hr"] == u


func einheben(alleine := false) -> bool:
	if zustand != "wagen":
		return false
	if not rack.tuer_vorn_offen:
		Game.msg("Erst die Fronttür von Rack 02 öffnen.")
		return false
	for e in schienen:
		if schienen[e] == 0:
			Game.msg("Erst alle vier Schienenenden einrasten (vorn und hinten, links und rechts).")
			return false
	var u: int = schienen["vl"]
	for k in [u, u + 1]:
		if rack.belegt(k):
			Game.msg("HE %d ist belegt." % k)
			return false
		if rack.blind_da(k):
			Game.msg("In HE %d sitzt noch eine Blindplatte – erst ausklipsen." % k)
			return false
	if not helfer and not alleine:
		var opts: Array = [
			["Jonas zum Heben holen (zu zweit)", func():
				Game.hud.close_dialog()
				helfer_holen()
				einheben()],
			["Allein heben (28 kg)", func():
				Game.hud.close_dialog()
				einheben(true)],
			["Abbrechen", func(): Game.hud.close_dialog()],
		]
		Game.hud.show_dialog("Server anheben", "Der Server wiegt etwa 28 kg und muss auf Hüfthöhe genau auf die Schienen gesetzt werden.", opts)
		return false
	if alleine and not helfer:
		allein = true
		if Game.fall and Game.fall.has_method("allein_gehoben"):
			Game.fall.allein_gehoben()
	if not schienen_gleich():
		klemmt += 1
		Game.add_time(60, "schrauben")
		Game.msg("Der Server klemmt: Die Schienen sitzen nicht überall auf derselben HE (vorn %d/%d, hinten %d/%d)." % [schienen["vl"], schienen["vr"], schienen["hl"], schienen["hr"]])
		if Game.fall and Game.fall.has_method("server_klemmt"):
			Game.fall.server_klemmt()
		return false
	einbau_he = u
	Game.add_time(90, "schrauben")
	rack.einbauen(server, u)
	zustand = "eingeschoben"
	_griff.collision_layer = 0
	for s in _ohr:
		_ohr[s].collision_layer = 1
	Game.msg("%s auf die Schienen gesetzt und bis zum Anschlag eingeschoben (HE %d–%d)." % [server.server_name, u, u + 1])
	if Game.fall and Game.fall.has_method("server_eingeschoben"):
		Game.fall.server_eingeschoben(u)
	return true


func helfer_holen() -> void:
	if helfer:
		return
	helfer = true
	Game.add_time(120, "fragen")
	Game.msg("Jonas kommt und fasst mit an.")


func schraube(s: String) -> bool:
	if zustand == "wagen":
		return false
	if schrauben[s]:
		schrauben[s] = false
		zustand = "eingeschoben"
		Game.add_time(8, "schrauben")
		return true
	if kaefig[s] != einbau_he + 1 and kaefig[s] != einbau_he:
		Game.msg("Die Rändelschraube greift nicht: keine Käfigmutter hinter dem Frontwinkel (HE %d/%d)." % [einbau_he, einbau_he + 1])
		Game.add_time(10, "schrauben")
		return false
	schrauben[s] = true
	Game.add_time(15, "schrauben")
	Game.msg("Rändelschraube %s festgezogen." % ("links" if s == "l" else "rechts"))
	if schrauben["l"] and schrauben["r"]:
		zustand = "verschraubt"
		if Game.fall and Game.fall.has_method("server_verschraubt"):
			Game.fall.server_verschraubt()
	return true
