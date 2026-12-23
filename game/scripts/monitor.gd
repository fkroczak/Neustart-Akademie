class_name Monitor
extends Node3D
## Monitor mit mehreren Eingängen und Netzeingang C14 (auf der Rückseite, +Z). Bildschirm zeigt nach -Z.
## arm = true: an einem schwenkbaren Monitorarm (VESA) statt auf dem Standfuß; [R] schwenkt um 180°,
## damit die Anschlüsse auf der Rückseite erreichbar sind. Ursprung = Fußpunkt, Bildmitte bei y = 0,2 + Höhe/2.

var model_name := "Monitor"
var screen_size := Vector2(0.5, 0.28)
var inputs: Array = []   ## [[typ, bezeichnung], ...]
var info := ""
var ports: Array = []
var power_port: Port
var arm := false
var swiveled := false
var _led: MeshInstance3D
var _swiveling := false
var shown := "?"
var _screen_mat: StandardMaterial3D
var _screen_label: Label3D
var _pc = null           ## zuletzt angezeigter Kunden-PC (POST-Logo, Benutzername)
var eingang := "auto"    ## Eingangswahl im Monitormenü: "auto" oder ein Eingangstyp ("hdmi", "dp" …)
var zweitbildschirm := false   ## zweiter Bildschirm eines Arbeitsplatzes (Win+P wirkt auf ihn, 6.2)
var artefakte := false  ## Quelle liefert Bildfehler (bunte Streifen, defekter Grafikspeicher, 2.7)
var _streifen: Node3D
var unschaerfe: Array = []   ## Gründe für ein unscharfes Bild der Quelle: "skaliert" (nicht native Auflösung), "schatten" (VGA-Geisterbild), 6.9
var _unscharf: Node3D
var licht_defekt := false   ## Hintergrundbeleuchtung ausgefallen (6.12): Bild nur ganz schwach, mit Taschenlampe erkennbar
var beleuchtet := false     ## Taschenlampe hält Licht schräg auf das Panel


func setup(name_: String, size_: Vector2, inputs_: Array, info_: String) -> Monitor:
	model_name = name_
	screen_size = size_
	inputs = inputs_
	info = info_
	return self


func _ready() -> void:
	var dark := Color(0.08, 0.08, 0.09)
	var cy := 0.2 + screen_size.y / 2
	if arm:
		# VESA-100-Platte auf der Rückseite, der Arm selbst gehört zur Werkbank
		Build.box(self, Vector3(0.12, 0.12, 0.012), Vector3(0, cy, 0.024), Color(0.2, 0.2, 0.22))
		Build.box(self, Vector3(0.05, 0.05, 0.03), Vector3(0, cy, 0.045), Color(0.25, 0.25, 0.27))
	else:
		Build.box(self, Vector3(0.24, 0.015, 0.16), Vector3(0, 0.0075, 0.02), dark)
		Build.box(self, Vector3(0.05, 0.2, 0.025), Vector3(0, 0.11, 0.05), dark)
	var body := Clickable.new()
	body.display_name = model_name
	body.position = Vector3(0, cy, 0)
	add_child(body)
	var bs := Vector3(screen_size.x + 0.024, screen_size.y + 0.024, 0.035)
	Build.box(body, bs, Vector3.ZERO, dark)
	Build.collider(body, bs)
	body.prompt_cb = func(_p): return "%s – [E] Bildschirm benutzen%s" % [model_name, " · [R] schwenken (Anschlüsse hinten)" if arm else ""]
	body.on_interact = func(_p): Game.fall.on_monitor_click(self)
	if arm:
		body.on_alt = func(_p): swivel()
	else:
		body.prompt_cb = func(_p): return "%s – [E] Bildschirm benutzen · [R] Eingang wählen (Monitormenü)" % model_name
		body.on_alt = func(_p): eingang_wechseln()
	body.inspect_cb = func(): return _inspect()
	_screen_mat = StandardMaterial3D.new()
	_screen_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var scr := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = screen_size
	scr.mesh = qm
	scr.material_override = _screen_mat
	scr.position = Vector3(0, 0, -0.0181)
	scr.rotation_degrees.y = 180
	body.add_child(scr)
	_screen_label = Build.label(body, "", Vector3(0, 0, -0.019), 48, Color.WHITE, screen_size.x / 1100.0)
	_screen_label.rotation_degrees.y = 180
	_screen_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_screen_label.width = 1000.0
	var brand := Build.label(body, model_name, Vector3(0, -screen_size.y / 2 - 0.007, -0.0181), 24, Color(0.6, 0.6, 0.62), 0.0004)
	brand.rotation_degrees.y = 180
	_led = Build.led(body, Vector3(screen_size.x / 2 - 0.01, -screen_size.y / 2 - 0.007, -0.0185), 0.003)
	# Eingänge auf der Rückseite
	var n := inputs.size()
	for i in n:
		var inp: Array = inputs[i]
		var p := Port.new()
		p.port_type = inp[0]
		p.label_text = "%s: Eingang %s" % [model_name, inp[1]]
		p.display_name = p.label_text
		p.device = self
		p.video = true
		p.info = "Bildeingang. Der Monitor wählt den aktiven Eingang automatisch."
		p.position = Vector3((i - (n - 1) / 2.0) * 0.05, cy - screen_size.y / 2 + 0.035, 0.018)
		p.short_label = str(inp[1]).split(" ")[0]
		add_child(p)
		var sz := _port_size(inp[0])
		p.build_face(sz, Color(0.02, 0.02, 0.02) if inp[0] != "vga" else Color(0.15, 0.25, 0.7), false, Vector3(0, sz.y / 2 + 0.007, 0.0012))
		ports.append(p)
	# Netzeingang (Kaltgerätebuchse C14) rechts unten auf der Rückseite
	power_port = Port.new()
	power_port.port_type = "c13"
	power_port.label_text = "%s: Netzeingang (C14)" % model_name
	power_port.display_name = power_port.label_text
	power_port.short_label = "AC IN"
	power_port.device = self
	power_port.info = "Kaltgeräte-Einbaustecker C14 – das Kaltgerätekabel (C13) liefert 230 V. Ohne Strom bleibt der Bildschirm schwarz, die Betriebs-LED aus."
	power_port.position = Vector3(screen_size.x / 2 - 0.06, cy - screen_size.y / 2 + 0.04, 0.018)
	add_child(power_port)
	power_port.build_face(Vector2(0.025, 0.019), Color(0.02, 0.02, 0.02), false, Vector3(0, 0.018, 0.0012))
	_set_screen("off", "")


## Strom liegt an, wenn das Kaltgerätekabel fest steckt und am anderen Ende eine eingeschaltete Quelle hängt.
func has_power() -> bool:
	var p = power_port.plug
	if p == null or not p.seated:
		return false
	var o = p.cable.other(p)
	if o == null or o.state != "plugged" or not o.seated:
		return false
	var src = o.port.device
	return src != null and src.has_method("is_on") and src.is_on()


## Schwenkt den Monitor am Arm um 180° (Bildschirm zur Wand, Anschlüsse nach vorn) und zurück.
func swivel() -> void:
	if _swiveling:
		return
	_swiveling = true
	swiveled = not swiveled
	Game.add_time(3)
	var tw := create_tween()
	tw.tween_property(self, "rotation:y", rotation.y + PI, 0.5)
	tw.tween_callback(func(): _swiveling = false)
	Game.msg("%s geschwenkt – %s." % [model_name, "Anschlüsse zeigen jetzt zu dir" if swiveled else "Bildschirm zeigt wieder nach vorn"])


func _port_size(t: String) -> Vector2:
	match t:
		"vga":
			return Vector2(0.031, 0.011)
		"dvi":
			return Vector2(0.037, 0.011)
		"hdmi":
			return Vector2(0.015, 0.0055)
		"dp":
			return Vector2(0.016, 0.0065)
		"usbc":
			return Vector2(0.009, 0.0035)
	return Vector2(0.015, 0.008)


func port_by_type(t: String) -> Port:
	for p in ports:
		if p.port_type == t:
			return p
	return null


## Monitormenü: Eingang der Reihe nach umschalten (Automatik, dann jeder Eingang).
func eingang_wechseln() -> void:
	var liste: Array = ["auto"]
	for i in inputs:
		liste.append(i[0])
	eingang = liste[(liste.find(eingang) + 1) % liste.size()]
	Game.add_time(5)
	Game.msg("%s: Eingang %s" % [model_name, eingang_name()])
	if Game.fall:
		Game.fall.log_event("Monitor-Eingang: " + eingang_name())
		if Game.fall.has_method("monitor_eingang"):
			Game.fall.monitor_eingang(self, eingang)


func eingang_name() -> String:
	for i in inputs:
		if i[0] == eingang:
			return str(i[1])
	return "Automatisch"


## Liefert [Monitor-Port, Gegenstelle-Port] des gesteckten Kabels. Wie echte Monitore mit
## Eingangs-Automatik wird ein Eingang mit Bildsignal vom PC bevorzugt; ein fest gewählter Eingang gilt allein.
func current_source(pc = null) -> Variant:
	var erste = null
	for p in ports:
		if eingang != "auto" and p.port_type != eingang:
			continue
		if p.plug != null and p.plug.seated:
			var o = p.plug.cable.other(p.plug)
			if o != null and o.state == "plugged" and o.seated:
				if pc != null and pc.liefert_bild(o.port) and pc.screen_state() != "":
					return [p, o.port]
				if erste == null:
					erste = [p, o.port]
	return erste


func has_cable() -> bool:
	for p in ports:
		if p.plug != null:
			return true
	return false


func refresh(pc) -> void:
	if not has_power():
		_set_screen("off", "")
		return
	if pc != null:
		_pc = pc
	var src = current_source(pc)
	var st := "nocable"
	var inp := ""
	var art := false
	if has_cable():
		st = "nosignal"
		if eingang != "auto":
			inp = eingang_name()
	if src != null:
		inp = str(src[0].label_text).split("Eingang ")[1]
		inp = inp.replace("|", "/")
		if pc != null and pc.liefert_bild(src[1]):
			art = pc.has_method("bild_artefakte") and pc.bild_artefakte(src[1])
			var s: String = pc.screen_state()
			if s != "":
				st = s
			# Mehrere Bildschirme (Win+P): ausgeschaltet oder erweiterter Desktop
			if st == "desktop" and pc.has_method("bild_modus"):
				match pc.bild_modus(self):
					"aus":
						st = "nosignal"
					"erweitert":
						st = "erweitert"
	# Kabel mit Wackelkontakt (6.13, Cable-Meta "wackel"): alle 30 s Spielzeit gut 3 s kein Signal
	if src != null and st != "nosignal" and _aussetzer(src[0]):
		st = "nosignal"
	if st == "desktop" and Game.net:
		inp += "|" + Game.net.status_short(pc)
	artefakte = art and st in ["post", "bios", "boot", "desktop"]
	unschaerfe = pc.bild_unschaerfe(src[1], self) if st == "desktop" and pc != null and pc.has_method("bild_unschaerfe") else []
	_set_screen(st, inp)


func _aussetzer(p: Port) -> bool:
	if p.plug == null or p.plug.cable == null or not p.plug.cable.has_meta("wackel") or Game.fall == null:
		return false
	var aus := fmod(Game.fall.game_time, 30.0) < 3.2
	if aus and Game.fall.has_method("bild_aussetzer"):
		Game.fall.bild_aussetzer(p.plug.cable)
	return aus


## Native Auflösung des Panels: nur sie wird ohne Skalierung (scharf) dargestellt.
func nativ() -> String:
	if "4:3" in model_name:
		return "1280 × 1024"
	if "27" in model_name:
		return "2560 × 1440"
	return "1920 × 1080"


## Signal, das gerade anliegt (Monitormenü „Information“), z. B. „VGA · 1024 × 768 · 60 Hz“.
func signal_text() -> String:
	if not shows_desktop() or _pc == null:
		return ""
	var src = current_source(_pc)
	if src == null:
		return ""
	var a: String = _pc.aufloesung_fuer(self) if _pc.has_method("aufloesung_fuer") else nativ()
	return "%s · %s · 60 Hz" % [str(src[0].label_text).split("Eingang ")[-1], a]


## Bildschirmmitte (Welt) und Richtung zum Betrachter (aus dem Bildschirm heraus), für den Bildschirmmodus.
func bildschirm_pose() -> Array:
	return [_screen_label.global_position, _screen_label.global_basis.z.normalized()]


## Ecken der Bildfläche (Welt): oben links, oben rechts, unten links – aus Sicht des Betrachters.
func bildschirm_ecken() -> Array:
	var body: Node3D = _screen_label.get_parent()
	var hx := screen_size.x / 2
	var hy := screen_size.y / 2
	return [body.to_global(Vector3(hx, hy, -0.0181)), body.to_global(Vector3(-hx, hy, -0.0181)), body.to_global(Vector3(hx, -hy, -0.0181))]


func shows_desktop() -> bool:
	return shown.begins_with("desktop")


## Zeigt den Startbildschirm (POST) oder das UEFI-Setup – dann kann man sich mit Tastatur davorsetzen.
func zeigt_firmware() -> bool:
	return shown.begins_with("post") or shown.begins_with("bios")


func _set_screen(st: String, inp: String) -> void:
	var key := st + "|" + inp + ("|A" if artefakte else "") + ("|L%d" % int(beleuchtet) if licht_defekt else "") + ("|U" + ",".join(unschaerfe) if not unschaerfe.is_empty() else "")
	# Veränderliche Inhalte (UEFI-Auswahl, Uhr am Desktop) erneuern die Anzeige
	if _pc and st == "bios" and _pc.has_method("bios_text"):
		key += "|" + _pc.bios_text()
	elif _pc and st == "desktop" and _pc.has_method("laufwerke_text"):
		key += "|" + _pc.laufwerke_text()
	if key == shown:
		return
	shown = key
	var bg := Color(0.02, 0.02, 0.025)
	var txt := ""
	if _led:
		Build.set_led(_led, st != "off", Color(0.3, 0.7, 1.0) if st in ["post", "boot", "desktop", "shutdown", "erweitert"] else Color(1.0, 0.6, 0.1))
	match st:
		"off":
			bg = Color(0.01, 0.01, 0.012)
		"nocable":
			txt = "Kein Kabel angeschlossen"
		"nosignal":
			txt = "Kein Signal\nEingang: %s" % (inp if inp != "" else "Auto-Suche")
		"erweitert":
			bg = Color(0.16, 0.36, 0.62)
			txt = "Fenster OS\nBildschirm 2 · erweiterter Desktop\n(Fenster mit der Maus hierher ziehen)"
		"post":
			bg = Color(0, 0, 0)
			txt = "%s\n\n\nF2 = BIOS-Setup     F12 = Boot-Menü" % (_pc.post_logo if _pc else "BIOS")
		"bios":
			bg = Color(0.05, 0.08, 0.3)
			txt = _pc.bios_text() if _pc and _pc.has_method("bios_text") else ""
		"boot":
			bg = Color(0, 0, 0)
			txt = "Wird gestartet ..."
		"desktop":
			bg = Color(0.05, 0.35, 0.45)
			var net := inp.split("|")[1] if "|" in inp else ""
			txt = "Fenster OS (fiktiv)\nAngemeldet: %s\n\n[ Start ]   Desktop bereit" % (_pc.os_benutzer if _pc else "")
			if net != "":
				txt += "\nNetzwerk: " + net
			if _pc and _pc.get("smart_offen"):
				txt = _pc.laufwerke_text()   # Bericht der Eingabeaufforderung im Vollbild
			elif _pc and _pc.has_method("laufwerke_text"):
				txt += "\n" + _pc.laufwerke_text()
		"shutdown":
			bg = Color(0.05, 0.2, 0.45)
			txt = "Wird heruntergefahren ..."
	_screen_mat.albedo_color = bg
	_screen_label.text = txt
	# Lange Firmware-Seiten (UEFI-Setup mit vielen Zeilen) etwas kleiner setzen, damit sie auf den Schirm passen
	var zeilen := txt.count("\n") + 1
	_screen_label.font_size = 48 if st != "bios" or zeilen <= 8 else maxi(30, 48 * 8 / zeilen)
	# Desktop: die Oberfläche von Fenster OS als Bild, der Text bleibt nur für status_text()
	var os = Game.hud.bildschirm.os if Game.hud and Game.hud.bildschirm else null
	var bild: bool = st == "desktop" and os != null
	_screen_mat.albedo_texture = os.get_texture() if bild else null
	if bild:
		_screen_mat.albedo_color = Color.WHITE
	_screen_label.visible = not bild
	_streifen_zeigen(artefakte)
	_unscharf_zeigen(bild)
	_screen_label.modulate = Color(0.75, 0.75, 0.78) if st in ["nocable", "nosignal"] else Color.WHITE
	# Konsolen (Eingabeaufforderung der Wiederherstellung) linksbündig wie ein echtes Textterminal
	var links: bool = st == "bios" and _pc != null and _pc.has_method("bios_linksbuendig") and _pc.bios_linksbuendig()
	_screen_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if links else HORIZONTAL_ALIGNMENT_CENTER
	# Ohne Hintergrundbeleuchtung bleibt das LCD-Bild (auch das Monitormenü) fast unsichtbar; Taschenlampe = schwach erkennbar
	if licht_defekt and st != "off":
		var d := 0.22 if beleuchtet else 0.035
		_screen_mat.albedo_color = Color(_screen_mat.albedo_color.r * d, _screen_mat.albedo_color.g * d, _screen_mat.albedo_color.b * d)
		_screen_label.modulate = Color(d, d, d)
	# Label3D richtet links am Ursprung aus: Ursprung an den linken Rand des Textfelds (aus Sicht des Betrachters lokal +X)
	_screen_label.position.x = _screen_label.width * _screen_label.pixel_size * 0.5 if links else 0.0


## Unscharfes Bild (6.9): Nicht-native Auflösung wird hochskaliert (weiche, leicht verwischte Schrift),
## ein schlechtes analoges VGA-Kabel zeigt rechts neben Kanten einen Schatten (Geisterbild). Halbtransparente
## Kopien des Desktops, leicht versetzt vor dem Bild.
func _unscharf_zeigen(bild: bool) -> void:
	if _unscharf:
		_unscharf.queue_free()
		_unscharf = null
	if not bild or unschaerfe.is_empty():
		return
	_unscharf = Node3D.new()
	_screen_label.get_parent().add_child(_unscharf)
	var kopien: Array = []
	if "skaliert" in unschaerfe:
		kopien += [[Vector2(0.0012, 0.0008), 0.34], [Vector2(-0.0012, -0.0008), 0.34]]
	if "schatten" in unschaerfe:
		kopien.append([Vector2(-0.003, 0.0), 0.28])   # aus Sicht des Betrachters rechts (lokal −X)
	for k in kopien:
		var mi := MeshInstance3D.new()
		var q := QuadMesh.new()
		var d: Vector2 = k[0]
		q.size = screen_size - Vector2(absf(d.x), absf(d.y)) * 2.0   # Kopie bleibt innerhalb der Bildfläche
		mi.mesh = q
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_texture = _screen_mat.albedo_texture
		m.albedo_color = Color(1, 1, 1, k[1])
		mi.material_override = m
		mi.position = Vector3(k[0].x, k[0].y, -0.0183)
		mi.rotation_degrees.y = 180
		_unscharf.add_child(mi)


## Bildfehler wie bei defektem Grafikspeicher: waagerechte Farbstreifen und Klötzchen über dem Bild (2.7).
func _streifen_zeigen(an: bool) -> void:
	if not an:
		if _streifen:
			_streifen.visible = false
		return
	if _streifen == null:
		_streifen = Node3D.new()
		_screen_label.get_parent().add_child(_streifen)
		var rng := RandomNumberGenerator.new()
		rng.seed = 2707
		var farben := [Color(1.0, 0.1, 0.9), Color(0.1, 1.0, 0.35), Color(0.2, 0.9, 1.0), Color(1.0, 0.95, 0.2)]
		for i in 22:
			var lang := i < 9
			var w: float = screen_size.x * (rng.randf_range(0.5, 1.0) if lang else rng.randf_range(0.02, 0.05))
			var h: float = screen_size.y * (rng.randf_range(0.004, 0.012) if lang else rng.randf_range(0.02, 0.05))
			var x: float = rng.randf_range(-(screen_size.x - w) / 2, (screen_size.x - w) / 2)
			var y: float = rng.randf_range(-screen_size.y / 2 + h, screen_size.y / 2 - h)
			var mi := MeshInstance3D.new()
			var q := QuadMesh.new()
			q.size = Vector2(w, h)
			mi.mesh = q
			var m := StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = farben[rng.randi() % farben.size()]
			mi.material_override = m
			mi.position = Vector3(x, y, -0.0184)
			mi.rotation_degrees.y = 180
			_streifen.add_child(mi)
	_streifen.visible = true


func _led_blau() -> bool:
	return shown.split("|")[0] in ["post", "boot", "desktop", "shutdown", "erweitert"]


func status_text() -> String:
	return _screen_label.text.replace("\n", " ")


func _inspect() -> String:
	var t := model_name + "\n" + info + "\nEingänge (Rückseite): "
	var names := []
	for i in inputs:
		names.append(i[1])
	t += ", ".join(names)
	t += "\nStrom: " + ("liegt an" if has_power() else "KEIN STROM – Kaltgerätekabel und Steckdose prüfen")
	if licht_defekt and has_power() and not shown.begins_with("off"):
		t += "\nAnzeige: fast schwarz – Betriebs-LED leuchtet %s" % ("blau (Signal erkannt)" if _led_blau() else "orange (kein Signal)")
		if Game.fall and Game.fall.has_method("monitor_dunkel_gesehen"):
			Game.fall.monitor_dunkel_gesehen(self)
	else:
		t += "\nAnzeige: " + (status_text() if status_text() != "" else "dunkel")
	var sig := signal_text()
	if sig != "":
		t += "\nMonitormenü – Information: " + sig + " (empfohlen: %s)" % nativ()
		if Game.fall and Game.fall.has_method("monitor_signal"):
			Game.fall.monitor_signal(self, sig)
	return t
