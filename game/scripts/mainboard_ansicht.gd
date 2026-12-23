class_name MainboardAnsicht
extends Node3D
## Feinarbeit am Mainboard im Gaming-PC (Auftrag 2.12), geöffnet mit [E] halten am Mainboard bzw. am leeren Tray.
## Board eingebaut: neun Boardschrauben und M2-Halteschraube mit dem Schraubendreher (zum Festziehen die Maustaste
## halten und im grünen Bereich loslassen), M.2-SSD, Gehäusekabel und Board mit der Hand. Board ausgebaut:
## Abstandshalter mit der 5-mm-Stecknuss, I/O-Blende und Austauschboard mit der Hand; das Lochbild aus dem Handbuch
## legt neun Ringe über den Tray, die Lupe prüft einzelne Stellen. Die Zustände bleiben in MainboardTausch und Schraube.
## Koordinaten: lokal zu GamingPC.interior; Mainboard-Ebene ix = −GW/2 + 0,006, Klickteile zeigen mit +Z nach +X.

const WERKZEUGE := [{"id": "hand", "name": "Hand"}, {"id": "dreher", "name": "Schraubendreher"},
	{"id": "nuss", "name": "Stecknuss 5 mm"}, {"id": "lupe", "name": "Lupe"}, {"id": "lochbild", "name": "ATX-Lochbild"}]
const NACH_VORN := Basis(Vector3.UP, PI / 2)

var mt: MainboardTausch
var pc: GamingPC
var teile: Dictionary = {}       ## Name -> Clickable ("schraube0" … "schraube8", "m2schraube", "m2", "kabel", "board", "halter0" …, "extra", "blende", "tray")
var _ix := 0.0
var _ringe: Node3D


func setup(m: MainboardTausch) -> MainboardAnsicht:
	mt = m
	pc = m.pc
	_ix = -GamingPC.GW / 2 + 0.006
	return self


func _ready() -> void:
	_teil("board", Vector3(0.29, 0.29, 0.001), Vector3(_ix, 0.3, 0.07), _board_prompt, _board_klick, true)
	_teil("tray", Vector3(0.29, 0.29, 0.001), Vector3(_ix - 0.003, 0.3, 0.07), _board_prompt, _board_klick, true)
	for i in MainboardTausch.BOHRUNGEN.size():
		var b: Vector2 = MainboardTausch.BOHRUNGEN[i]
		var s: Schraube = pc.schrauben.schrauben["mainboard"][i]
		_teil("schraube%d" % i, Vector3(0.013, 0.013, 0.01), Vector3(_ix + 0.001, b.x, b.y), _schraube_prompt.bind(s), schraube.bind(s))
		s.geaendert.connect(func(_s): _neu())
		_teil("halter%d" % i, Vector3(0.013, 0.013, 0.009), Vector3(_ix - 0.003, b.x, b.y), _halter_prompt.bind(i), halter.bind(i))
	var m2s: Schraube = pc.schrauben.schrauben["m2"][0]
	_teil("m2schraube", Vector3(0.012, 0.012, 0.012), Vector3(_ix + 0.0045, 0.264, 0.033), _schraube_prompt.bind(m2s), schraube.bind(m2s))
	m2s.geaendert.connect(func(_s): _neu())
	_teil("m2", Vector3(0.074, 0.022, 0.006), Vector3(_ix + 0.002, 0.264, 0.079), _m2_prompt, _m2_klick)
	_teil("kabel", Vector3(0.028, 0.02, 0.014), Vector3(_ix + 0.002, 0.165, -0.05), _kabel_prompt, _kabel_klick)
	_teil("extra", Vector3(0.013, 0.013, 0.009), Vector3(_ix - 0.003, MainboardTausch.EXTRA.x, MainboardTausch.EXTRA.y), _halter_prompt.bind(-1), halter.bind(-1))
	_teil("blende", Vector3(0.012, 0.16, 0.046), Vector3(-0.088, 0.35, GamingPC.GD / 2 - 0.006), _blende_prompt, _blende_klick)
	_baue_ringe()
	_folgen()


## Lochbild aus dem Handbuch: Ringe an den neun ATX-Bohrungen, sichtbar mit dem Werkzeug „ATX-Lochbild“.
func _baue_ringe() -> void:
	_ringe = Node3D.new()
	_ringe.visible = false
	add_child(_ringe)
	for b in MainboardTausch.BOHRUNGEN:
		var r := MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = 0.0065
		t.outer_radius = 0.0082
		r.mesh = t
		r.material_override = Build.glow(Color(0.25, 0.9, 0.45), false)
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		r.basis = Basis(Vector3.FORWARD, PI / 2)   # Torusachse (Y) nach X
		r.position = Vector3(_ix + 0.006, b.x, b.y)
		_ringe.add_child(r)


## Klickteil; große Flächen (rahmen) bekommen statt einer Füllung nur einen Rahmen als Hervorhebung.
func _teil(n: String, groesse: Vector3, pos: Vector3, prompt: Callable, klick: Callable, rahmen := false) -> void:
	var c := Clickable.new()
	c.display_name = n
	c.collision_layer = Feinarbeit.FEIN_LAYER
	c.collision_mask = 0
	c.transform = Transform3D(NACH_VORN, pos)
	add_child(c)
	var mitte := Vector3(0, 0, groesse.z / 2)
	Build.collider(c, groesse, mitte)
	var hl := Node3D.new()
	c.add_child(hl)
	var kaesten: Array = [[groesse * 1.1, mitte]]
	if rahmen:
		kaesten = []
		for v in [-1.0, 1.0]:
			kaesten.append([Vector3(groesse.x, 0.003, 0.003), Vector3(0, v * groesse.y / 2, 0.002)])
			kaesten.append([Vector3(0.003, groesse.y, 0.003), Vector3(v * groesse.x / 2, 0, 0.002)])
	var mat := Build.glow(Color(0.25, 0.65, 1.0, 0.35), false)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for k in kaesten:
		var m := Build.box(hl, k[0], k[1], Color(0.25, 0.65, 1.0))
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hl.visible = false
	c.set_meta("hl", hl)
	c.prompt_cb = func(_p): return prompt.call()
	c.on_interact = func(_p):
		klick.call()
		_neu()
	teile[n] = c


## Wrapper um den Clickable des Boards: [E] halten öffnet die Feinarbeit, kurzes [E] bleibt.
func anhaengen(c: Clickable) -> void:
	c.supports_hold = true
	var alt: Callable = c.prompt_cb
	c.prompt_cb = func(p): return str(alt.call(p)) + " · [E] halten: Feinarbeit"
	c.on_hold = func(_p): nahansicht()


func nahansicht() -> Feinarbeit:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return null
	var davor: Array = []
	if pc.gpu_da:
		davor.append("Grafikkarte")
	if pc.kuehler_montiert:
		davor.append("CPU-Kühler")
	if not davor.is_empty():
		Game.msg("Davor sitzt noch: %s. Erst ausbauen, sonst kommst du nicht an die Boardschrauben." % " und ".join(davor))
		return null
	Game.add_time(3)
	_folgen()
	return Feinarbeit.oeffnen(self)


# ---------------------------------------------------------------- Ziel der Feinarbeit

func fein_pose() -> Array:
	# leicht von der Gehäusefront (−Z) her, damit hinten auch die I/O-Blende zu sehen ist
	return [to_global(Vector3(_ix + 0.45, 0.345, -0.07)), to_global(Vector3(_ix, 0.318, 0.07))]


func fein_fov() -> float:
	return 52.0


func fein_werkzeuge() -> Array:
	return WERKZEUGE


func fein_titel() -> String:
	return "Mainboard-Tray (leer)" if _leer() else "Mainboard – ausbauen und verschrauben"


func fein_status() -> String:
	if _leer():
		return "Abstandshalter im Tray: %d (ATX-Board: 9 Bohrungen)\nI/O-Blende: %s\nAustauschboard: %s" % [
			mt.abstandshalter.count(true) + (1 if mt.extra else 0),
			{"alt": "alte Blende eingesetzt", "keine": "Öffnung frei", "neu": "neue Blende eingerastet"}[mt.blende],
			"liegt bereit" if Game.fall and Game.fall.werkzeug.has(MainboardTausch.ERSATZ) else "noch im Ersatzteilkarton"]
	var n := {"fest": 0, "locker": 0, "lose": 0, "fehlt": 0, "abgebrochen": 0}
	for s in pc.schrauben.schrauben["mainboard"]:
		n[s.zustand] += 1
	var z := "Boardschrauben: %d von 9 fest" % n["fest"]
	for k in [["locker", "locker"], ["lose", "herausgedreht"], ["fehlt", "fehlen"], ["abgebrochen", "abgerissen"]]:
		if n[k[0]] > 0:
			z += ", %d %s" % [n[k[0]], k[1]]
	z += "\nM.2-SSD: %s\nGehäusekabel: %s" % ["steckt" if mt.m2_da else "ausgebaut", "stecken" if mt.gehaeusekabel else "abgezogen"]
	if mt.board == "neu":
		return z + "\nBoardschrauben über Kreuz anziehen, dann alles wieder einbauen."
	var h := mt.hindernisse()
	return z + "\n" + ("Board ist frei und kann heraus." if h.is_empty() else "Zum Herausheben noch ab: %s" % ", ".join(h))


# ---------------------------------------------------------------- Handgriffe

func _leer() -> bool:
	return mt.board == "draussen"


func _wz() -> String:
	var f := Feinarbeit.aktiv()
	return f.werkzeug if f else "hand"


## Passt das gewählte Werkzeug? Sonst Hinweis.
func _mit(id: String) -> bool:
	if _wz() == id:
		return true
	for w in WERKZEUGE:
		if w["id"] == id:
			Game.msg("Dafür brauchst du: %s (Leiste oben)." % w["name"])
	return false


## Schraube lösen bzw. festziehen. Ersatz aus dem Sortiment wird außerhalb der Nahansicht gewählt.
func schraube(s: Schraube) -> void:
	if _wz() == "lupe":
		Game.msg(s.get_inspect_text())
	elif _mit("dreher"):
		if s.zustand == "fehlt":
			var f := Feinarbeit.aktiv()
			if f:
				f.schliessen()
		s.benutzen()


func _schraube_prompt(s: Schraube) -> String:
	match s.zustand:
		"fest":
			return "%s-Schraube, fest – [E] lösen" % s.art
		"locker":
			return "%s-Schraube, nur handfest – [E] lösen und neu anziehen" % s.art
		"fehlt":
			return "%s-Schraube fehlt – [E] Ersatz aus dem Sortiment" % s.art
		"abgebrochen":
			return "Kopf abgerissen – [E] Stumpf ausdrehen"
	return "%s-Schraube – [E] halten und festziehen, im grünen Bereich loslassen" % s.art


## Abstandshalter i (−1 = der ohne Bohrung) ein- oder ausdrehen.
func halter(i: int) -> void:
	if _wz() == "lupe":
		if i < 0:
			mt._extra_ansicht()
			Game.msg("Hier hat ein ATX-Board KEINE Bohrung. Der Messingbolzen drückt direkt auf die Lötseite: Kurzschluss gegen Masse.")
		else:
			Game.msg("Abstandshalter aus Messing, genau unter ATX-Bohrung %d. Der sitzt richtig." % (i + 1) if mt.abstandshalter[i] else "Leeres Gewinde an ATX-Bohrung %d – hier gehört ein Abstandshalter hin." % (i + 1))
	elif _mit("nuss"):
		if i < 0:
			mt.extra_r()
		elif mt.abstandshalter[i]:
			mt.halter_r(i)
		else:
			mt.halter_e(i)


## Der Prompt verrät nicht, welcher Abstandshalter falsch sitzt.
func _halter_prompt(i: int) -> String:
	return "Abstandshalter – [E] herausdrehen" if i < 0 or mt.abstandshalter[i] else "Leeres Gewinde – [E] Abstandshalter eindrehen"


func _board_klick() -> void:
	if _wz() == "lupe":
		Game.msg("Tray mit Abstandshaltern: Jeder muss unter einer Bohrung des Boards sitzen – mit dem ATX-Lochbild vergleichen." if _leer()
			else "Bestückungsseite ohne Schmauchspuren, keine aufgeblähten Kondensatoren." if mt.board == "alt" else "Austauschboard, liegt auf den Abstandshaltern.")
	elif _mit("hand"):
		if _leer():
			mt.einsetzen()
		else:
			mt.ausbauen()


func _board_prompt() -> String:
	if _leer():
		return "Mainboard-Tray – [E] Austauschboard einsetzen"
	return "Mainboard – [E] an den Kanten fassen und herausheben"


func _m2_klick() -> void:
	if _mit("hand"):
		mt.m2_e()


func _m2_prompt() -> String:
	return "NVMe-SSD in M2_1 – [E] herausziehen" if mt.m2_da else "M.2-Steckplatz M2_1 – [E] SSD schräg einstecken und flach drücken"


func _kabel_klick() -> void:
	if _mit("hand"):
		if mt.gehaeusekabel:
			mt.gehaeusekabel_r()
		else:
			mt.gehaeusekabel_e()


func _kabel_prompt() -> String:
	return "Gehäusekabel (F_PANEL, USB, HD_AUDIO) – [E] %s" % ("abziehen" if mt.gehaeusekabel else "aufstecken")


func _blende_klick() -> void:
	if _mit("hand"):
		if mt.blende == "alt":
			mt.blende_r()
		else:
			mt.blende_e()


func _blende_prompt() -> String:
	match mt.blende:
		"alt":
			return "I/O-Blende (altes Board) – [E] nach innen herausdrücken"
		"keine":
			return "Öffnung der I/O-Blende – [E] neue Blende einsetzen"
	return "I/O-Blende (neu) – eingerastet"


# ---------------------------------------------------------------- Anzeige

func _neu() -> void:
	_folgen()
	var f := Feinarbeit.aktiv()
	if f and f.ziel == self:
		f.aktualisieren()


## Klickteile je nach Zustand ein- und ausschalten.
func _folgen() -> void:
	var leer := _leer()
	for n in teile:
		var an := true
		if n in ["tray", "blende"] or n.begins_with("halter"):
			an = leer
		elif n == "extra":
			an = leer and mt.extra
		elif n == "m2schraube":
			an = not leer and mt.m2_da
		else:
			an = not leer
		var c: Clickable = teile[n]
		c.collision_layer = Feinarbeit.FEIN_LAYER if an else 0
		if not an:
			(c.get_meta("hl") as Node3D).visible = false


func _process(_d: float) -> void:
	var f := Feinarbeit.aktiv()
	_ringe.visible = f != null and f.ziel == self and f.werkzeug == "lochbild"
