class_name MainboardTausch
extends Node3D
## Mainboard-Tausch im Gaming-PC (Auftrag 2.12): Das Board sitzt auf neun Abstandshaltern (ATX-Lochbild) und ist mit
## neun 6-32-Schrauben verschraubt. Ausbauen lässt es sich erst, wenn alles ab ist, was daran hängt: Grafikkarte,
## CPU-Kühler, CPU, RAM, M.2-SSD, ATX-24-Pin, EPS, SATA-Daten, Gehäusekabel (F_PANEL, USB-Header, HD_AUDIO) und alle
## Kabel hinten an der I/O-Blende. Mit dem Board verschwinden alle Bauteile darauf (eigener Knoten `_platine`, in den
## `baue()` die Board-Teile des Innenraums umhängt); sichtbar werden der Tray mit den Abstandshaltern und die I/O-Blende.
## Falle und Ursache: ein zusätzlicher Abstandshalter an einer Stelle ohne Bohrung im Board drückt auf die Lötseite –
## Kurzschluss. Das alte Board zeigt dort einen Brandfleck; bleibt er drin, stirbt beim ersten Einschalten auch das neue.
## Das Austauschboard ist das Nachfolgemodell mit anderer Anschlussleiste: Die alte I/O-Blende muss heraus, die neue
## hinein, sonst lässt sich das Board nicht ausrichten.
## Koordinaten: lokal zum Innenraum des GamingPC (interior), Mainboard-Ebene ix = −GW/2 + 0,006, Rückseite +Z.

const ERSATZ := "Austauschboard Valtor B650 Pro II"
const BLENDE := "I/O-Blende (Valtor B650 Pro II)"
const KARTON_PLATZ := Vector3(-0.62, 0.0, 0.12)    ## lokal zur Werkbank, auf der Matte
const ABLAGE_PLATZ := Vector3(-0.62, 0.072, 0.12)  ## ausgebautes Board liegt auf dem Ersatzteilkarton
const LAGER_ZEIT := 900.0                           ## s: zweites Austauschboard aus dem Lager holen
## ATX-Bohrungen (y, z) im Innenraum; Board 0,30 × 0,30 m um (0,30 | 0,07)
const BOHRUNGEN := [Vector2(0.44, 0.205), Vector2(0.44, 0.06), Vector2(0.44, -0.07),
	Vector2(0.31, 0.205), Vector2(0.31, 0.04), Vector2(0.37, -0.075),
	Vector2(0.16, 0.205), Vector2(0.16, 0.06), Vector2(0.16, -0.075)]
const BOHRUNG_RAM := 4                              ## Bohrung neben den DIMM-Steckplätzen
const EXTRA := Vector2(0.225, 0.13)                 ## Abstandshalter ohne Bohrung (unter dem PCIe-Bereich)
const BOARD_PORTS := ["usb2_1", "usb2_2", "hdmi", "dp", "usb10_1", "usb10_2", "usb3_1", "usb3_2", "usbc", "rj45",
	"line_in", "line_out", "mic"]

var pc: GamingPC
var board := "alt"             ## "alt" (defekt, eingebaut), "draussen", "neu", "neu_defekt"
var blende := "alt"            ## I/O-Blende im Gehäuse: "alt", "keine", "neu"
var abstandshalter: Array = [] ## je Bohrung: steckt ein Abstandshalter
var extra := true              ## Abstandshalter ohne Bohrung steckt noch
var extra_gesehen := false     ## Abstandshalter ohne Bohrung in der Nahansicht erkannt
var brandfleck := false        ## Brandfleck auf der Rückseite des alten Boards angesehen
var gehaeusekabel := true      ## F_PANEL, USB-3.2-Header, HD_AUDIO, Gehäuselüfter am Board
var m2_da := true              ## NVMe-SSD steckt in M2_1
var verrutscht := false        ## unverschraubtes Board ist beim Bewegen auf den Abstandshaltern verrutscht
var lager := 1                 ## weitere Austauschboards im Lager
var neu_tot := false           ## ein Austauschboard ist durch Kurzschluss gestorben
var ausgebaut := 0             ## wie oft ein Board ausgebaut wurde
var karton: Clickable
var ablage: Clickable

var ansicht: MainboardAnsicht  ## Feinarbeit an Schrauben, Abstandshaltern und Blende
var _board_click: Clickable

var _platine: Node3D
var _shapes: Dictionary = {}
var _tray: Node3D
var _halter: Array = []
var _extra_mesh: Node3D
var _blende_alt: Array = []
var _blende_neu: MeshInstance3D
var _blende_click: Clickable
var _kabel_mesh: MeshInstance3D
var _m2_mesh: Node3D
var _typ: Label3D
var _neu_im_karton := true


func baue(p: GamingPC) -> void:
	pc = p
	pc.mainboard = self
	var ix := -GamingPC.GW / 2 + 0.006
	# Alles, was auf dem Board sitzt, in einen eigenen Knoten umhängen (Lage bleibt, Ursprung = Innenraum)
	_platine = Node3D.new()
	_platine.name = "Platine"
	pc.interior.add_child(_platine)
	var teile: Array = [pc._cpu, pc.sockel, pc.cmos, pc.nic, pc.front_usb, pc.board_optik,
		pc.ram_ansicht, pc.cpu_ansicht] + pc._riegel.values()
	for c in pc.interior.get_children():
		if c == self or c == _platine:
			continue
		var rein: bool = teile.has(c)
		if c is GeometryInstance3D:
			rein = c.position.x < ix + 0.012 and c.position.y > 0.14
		if rein:
			c.reparent(_platine)
			if c is Label3D and (c as Label3D).text == "VALTOR B650 PRO":
				_typ = c
	pc.board_schrauben.visible = false
	_baue_board_click(ix)
	_baue_m2(ix)
	_baue_kabel(ix)
	_baue_tray(ix)
	_baue_blende()
	for t in pc.verkabelung.board_buchsen:
		t.reparent(_platine)
	for b in BOHRUNGEN:
		# Bohrung im Board: verzinnter Massering, darunter das Loch (sichtbar bei herausgedrehter Schraube)
		for r in [[0.0046, 0.0004, Color(0.72, 0.7, 0.62)], [0.0021, 0.0006, Color(0.02, 0.02, 0.02)]]:
			var ring := Build.cylinder(_platine, r[0], r[1], Vector3(ix + 0.0016, b.x, b.y), r[2], true)
			ring.basis = Basis(Vector3.FORWARD, PI / 2)
		abstandshalter.append(true)
		pc.schrauben.neu("mainboard", "6-32 UNC", Transform3D(Basis(Vector3.UP, PI / 2), Vector3(ix + 0.0016, b.x, b.y)))
	pc.schrauben.neu("m2", "M2", Transform3D(Basis(Vector3.UP, PI / 2), Vector3(ix + 0.0045, 0.264, 0.033)))
	_aktualisieren()
	ansicht = MainboardAnsicht.new().setup(self)
	pc.interior.add_child(ansicht)
	ansicht.anhaengen(_board_click)


## Board selbst (an den freien Stellen der Platine) bzw. leerer Tray: herausheben und einsetzen.
func _baue_board_click(ix: float) -> void:
	var c := Clickable.new()
	c.display_name = "Mainboard"
	c.position = Vector3(ix, 0.3, 0.07)
	add_child(c)
	Build.collider(c, Vector3(0.002, 0.29, 0.29))
	c.prompt_cb = func(_p): return _board_prompt()
	c.on_interact = func(_p):
		if board == "draussen":
			einsetzen()
		else:
			ausbauen()
	c.inspect_cb = func(): return _board_ansicht()
	_board_click = c


func _board_prompt() -> String:
	if board == "draussen":
		return "Mainboard-Tray (leer) – [E] Austauschboard einsetzen"
	var h := hindernisse()
	return "Mainboard Valtor B650 Pro%s – [E] herausheben%s" % [" II" if board != "alt" else "", "" if h.is_empty() else " (erst %d Dinge ab)" % h.size()]


func _board_ansicht() -> String:
	if board == "draussen":
		return "Mainboard-Tray des Gehäuses mit Abstandshaltern (Messing). Ein ATX-Board hat neun Bohrungen – jeder Abstandshalter muss unter einer davon sitzen.
Abstandshalter im Tray: %d" % (abstandshalter.count(true) + (1 if extra else 0))
	var s := "Mainboard Valtor B650 Pro%s (ATX, AM5), auf Abstandshaltern mit neun 6-32-Schrauben am Tray.
" % (" II" if board != "alt" else "")
	if board == "alt":
		s += "Sichtprüfung der Bestückungsseite: keine aufgeblähten Kondensatoren, keine Schmauchspuren. Liegt der Schaden auf der Rückseite?
"
	s += "Zum Ausbau muss alles ab: %s." % (", ".join(hindernisse()) if not hindernisse().is_empty() else "ist es – Board kann heraus")
	return s


func _baue_m2(ix: float) -> void:
	var c := Clickable.new()
	c.display_name = "M.2-Steckplatz M2_1"
	c.position = Vector3(ix + 0.003, 0.264, 0.075)
	_platine.add_child(c)
	Build.box(c, Vector3(0.002, 0.006, 0.006), Vector3(0, 0, 0.044), Color(0.05, 0.05, 0.05))   # Buchse
	_m2_mesh = Build.box(c, Vector3(0.0015, 0.022, 0.08), Vector3(0.001, 0, 0), Color(0.12, 0.3, 0.2))
	Build.box(_m2_mesh, Vector3(0.0006, 0.014, 0.02), Vector3(0.001, 0, -0.012), Color(0.08, 0.08, 0.09))   # Controller
	Build.box(_m2_mesh, Vector3(0.0006, 0.016, 0.022), Vector3(0.001, 0, 0.016), Color(0.1, 0.1, 0.11))     # Flash
	Build.collider(c, Vector3(0.012, 0.03, 0.07), Vector3(0, 0, 0.01))
	c.prompt_cb = func(_p): return "M.2-Steckplatz M2_1 – %s" % ("NVMe-SSD steckt · [E] ausbauen (erst die Halteschraube lösen)" if m2_da else "[E] NVMe-SSD schräg einstecken und flach drücken")
	c.on_interact = func(_p): m2_e()
	c.inspect_cb = func(): return "M.2-Steckplatz M2_1, PCIe 4.0 x4, mit NVMe-SSD 1 TB (Systemlaufwerk). Gehalten von einer winzigen M2-Schraube am Ende – nur handfest, sie reißt leicht ab.\nZustand: %s" % ("SSD steckt" if m2_da else "leer, die SSD liegt auf der ESD-Matte")


func _baue_kabel(ix: float) -> void:
	var c := Clickable.new()
	c.display_name = "Gehäusekabel (F_PANEL, USB-Header, HD_AUDIO)"
	c.position = Vector3(ix + 0.006, 0.165, -0.05)
	_platine.add_child(c)
	Build.box(c, Vector3(0.004, 0.006, 0.014), Vector3(-0.002, 0, 0), Color(0.15, 0.15, 0.17))
	_kabel_mesh = Build.box(c, Vector3(0.008, 0.007, 0.015), Vector3(0.004, 0, 0), Color(0.08, 0.08, 0.08))
	Build.box(_kabel_mesh, Vector3(0.003, 0.003, 0.05), Vector3(0.003, 0, -0.03), Color(0.1, 0.1, 0.1))
	Build.collider(c, Vector3(0.02, 0.02, 0.03))
	c.prompt_cb = func(_p): return "Gehäusekabel am Mainboard – %s" % ("stecken · [R] alle abziehen (F_PANEL, USB-Header, HD_AUDIO)" if gehaeusekabel else "[E] aufstecken (Belegung laut Handbuch)")
	c.on_interact = func(_p): gehaeusekabel_e()
	c.on_alt = func(_p): gehaeusekabel_r()
	c.inspect_cb = func(): return "Kabel vom Gehäuse: F_PANEL (Power-Taster, Reset, Power-LED, HDD-LED), USB-3.2-Header U32G1_12, HD_AUDIO.\nOhne F_PANEL reagiert die Power-Taste nicht.\nZustand: %s" % ("gesteckt" if gehaeusekabel else "abgezogen")


## Tray mit den Abstandshaltern (nur sichtbar, solange kein Board drin ist).
func _baue_tray(ix: float) -> void:
	_tray = Node3D.new()
	add_child(_tray)
	var messing := Color(0.78, 0.64, 0.3)
	var achse := Basis(Vector3.FORWARD, PI / 2)   # Zylinder liegt entlang X
	for i in BOHRUNGEN.size():
		var b: Vector2 = BOHRUNGEN[i]
		var h := Clickable.new()
		h.display_name = "Abstandshalter"
		h.position = Vector3(ix - 0.0005, b.x, b.y)
		_tray.add_child(h)
		var m := Build.cylinder(h, 0.0032, 0.006, Vector3.ZERO, messing, true)
		m.basis = achse
		Build.collider(h, Vector3(0.012, 0.014, 0.014))
		var nr := i
		h.prompt_cb = func(_p): return "Abstandshalter (ATX-Bohrung %d) – %s" % [nr + 1, "sitzt · [R] herausdrehen" if abstandshalter[nr] else "fehlt · [E] eindrehen"]
		h.on_interact = func(_p): halter_e(nr)
		h.on_alt = func(_p): halter_r(nr)
		h.inspect_cb = func(): return "Abstandshalter aus Messing, Sechskant 5 mm, unten 6-32-Gewinde ins Gehäuse, oben Innengewinde für die Boardschraube.\nSitzt genau unter einer ATX-Bohrung (%d von 9) – richtig." % (nr + 1)
		_halter.append(h)
	var e := Clickable.new()
	e.display_name = "Abstandshalter"
	e.position = Vector3(ix - 0.0005, EXTRA.x, EXTRA.y)
	_tray.add_child(e)
	var em := Build.cylinder(e, 0.0032, 0.006, Vector3.ZERO, messing, true)
	em.basis = achse
	Build.collider(e, Vector3(0.012, 0.014, 0.014))
	e.prompt_cb = func(_p): return "Abstandshalter – [R] herausdrehen (5-mm-Bit)"
	e.on_alt = func(_p): extra_r()
	e.inspect_cb = func(): return _extra_ansicht()
	_extra_mesh = e


func _extra_ansicht() -> String:
	if not extra_gesehen:
		extra_gesehen = true
		if Game.fall:
			Game.fall.log_event("Abstandshalter ohne passende Bohrung im Board gefunden (Kurzschluss an der Lötseite)")
	return "Abstandshalter – aber an dieser Stelle hat ein ATX-Board KEINE Bohrung (Lochbild: 9 Bohrungen, siehe Handbuch).\nDer Messingbolzen drückt direkt auf die Lötseite des Boards: Kurzschluss gegen Masse. Typisch nach einem Umbau in ein Gehäuse für mehrere Formate (ATX/mATX).\nHerausdrehen, bevor ein Board hineinkommt."


## I/O-Blende: im Gehäuse hinten, alt (Lochbild des alten Boards) oder neu; Kopien der Box und Aufschrift aus _g_rear.
func _baue_blende() -> void:
	var rz := GamingPC.GD / 2
	for c in pc.get_children():
		if c is GeometryInstance3D and absf(c.position.x + 0.065) < 0.002 and absf(c.position.z - rz) < 0.004 and c.position.y > 0.34:
			_blende_alt.append(c)
	_blende_neu = Build.box(pc, Vector3(0.046, 0.16, 0.002), Vector3(-0.065, 0.35, rz + 0.001), Color(0.12, 0.12, 0.13))
	var c := Clickable.new()
	c.display_name = "I/O-Blende"
	c.position = Vector3(-0.065, 0.35, rz - 0.006)
	_tray.add_child(c)
	Build.collider(c, Vector3(0.046, 0.16, 0.01))
	c.prompt_cb = func(_p): return _blende_prompt()
	c.on_interact = func(_p): blende_e()
	c.on_alt = func(_p): blende_r()
	c.inspect_cb = func(): return "I/O-Blende (I/O-Shield): Blech mit Aussparungen für die Anschlüsse des Boards, hält Staub draußen und erdet die Buchsen über Federzungen.\nJedes Board hat seine eigene. Einsetzen von innen, rundum einrasten lassen – VOR dem Board.\nZustand: %s" % {"alt": "alte Blende (Valtor B650 Pro) – passt nicht zum Nachfolgemodell", "keine": "keine Blende, Öffnung frei", "neu": "neue Blende (B650 Pro II) eingerastet"}[blende]
	_blende_click = c


func _blende_prompt() -> String:
	match blende:
		"alt":
			return "I/O-Blende (alt) – [R] von innen herausdrücken"
		"keine":
			return "Öffnung der I/O-Blende – [E] neue I/O-Blende von innen einsetzen"
	return "I/O-Blende (neu) – eingerastet"


func _aktualisieren() -> void:
	var drin := board != "draussen"
	_platine_zeigen(drin)
	_tray.visible = not drin
	for i in _halter.size():
		var h: Clickable = _halter[i]
		for m in h.get_children():
			if m is MeshInstance3D:
				m.visible = abstandshalter[i]
	_extra_mesh.visible = extra
	_schalten(_tray, not drin)
	_schalten(_extra_mesh, not drin and extra)
	for n in BOARD_PORTS:
		var po: Port = pc.ports.get(n)
		if po:
			po.visible = drin
			_schalten(po, drin)
	for m in _blende_alt:
		m.visible = blende == "alt"
	_blende_neu.visible = blende == "neu"
	_m2_mesh.visible = m2_da
	_kabel_mesh.visible = gehaeusekabel
	if _typ:
		_typ.text = "VALTOR B650 PRO" + (" II" if board in ["neu", "neu_defekt"] else "")
	if ablage:
		ablage.visible = ausgebaut > 0


func _platine_zeigen(an: bool) -> void:
	if _platine.visible == an and not _shapes.is_empty() == not an:
		return
	_platine.visible = an
	for s in _platine.find_children("*", "CollisionShape3D", true, false):
		if an:
			s.disabled = _shapes.get(s, false)
		else:
			_shapes[s] = s.disabled
			s.disabled = true
	if an:
		_shapes.clear()


func _schalten(n: Node, an: bool) -> void:
	for s in n.find_children("*", "CollisionShape3D", true, false):
		s.disabled = not an


func _offen(teil: String) -> bool:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return false
	if pc.state != OfficePC.S.OFF:
		Game.msg("Der PC läuft noch. Erst herunterfahren und den Netzstecker ziehen.")
		return false
	pc.eingriff.emit(teil)
	return true


func _werkzeug(w: String, wo: String) -> bool:
	if Game.fall and not Game.fall.werkzeug.has(w):
		Game.msg("Dafür brauchst du %s – %s." % [w, wo])
		return false
	return true


# ------------------------------------------------------------------ M.2 und Gehäusekabel

func m2_e() -> void:
	if not _offen("m2"):
		return
	if m2_da and not pc.speicher.nvme_da:
		pc.speicher.nvme_da = true
		pc.schrauben.eingesetzt("m2")
		Game.add_time(20)
		Game.msg("SSD wieder ganz in M2_1 gesteckt und flach gedrückt. Jetzt die M2-Schraube eindrehen.")
		_log("Hochgesprungene M.2-SSD wieder eingesteckt")
	elif m2_da:
		if not pc.schrauben.alle_lose("m2"):
			Game.msg("Die SSD hält noch die M2-Halteschraube am Ende – erst lösen.")
			return
		m2_da = false
		pc.speicher.nvme_da = false
		Game.add_time(30)
		Game.msg("SSD springt schräg hoch, herausgezogen und auf die ESD-Matte gelegt.")
		_log("NVMe-SSD aus M2_1 ausgebaut")
	else:
		m2_da = true
		pc.speicher.nvme_da = true
		pc.schrauben.eingesetzt("m2")
		Game.add_time(30)
		Game.msg("SSD schräg in M2_1 gesteckt und flach gedrückt. Jetzt mit der M2-Schraube sichern – nur handfest!")
		_log("NVMe-SSD in M2_1 eingesetzt")
	_aktualisieren()


func gehaeusekabel_r() -> void:
	if not gehaeusekabel or not _offen("fpanel"):
		return
	gehaeusekabel = false
	pc.front_usb.set_sitzt(false)
	Game.add_time(45)
	Game.msg("F_PANEL-Stecker, USB-3.2-Header und HD_AUDIO abgezogen – Belegung vorher fotografiert bzw. ins Handbuch geschaut.")
	_log("Gehäusekabel abgezogen (F_PANEL, USB-Header, HD_AUDIO)")
	_aktualisieren()


func gehaeusekabel_e() -> void:
	if gehaeusekabel or not _offen("fpanel"):
		return
	gehaeusekabel = true
	pc.front_usb.set_sitzt(true)
	Game.add_time(60)
	Game.msg("F_PANEL laut Handbuch (Power-SW, Reset, LEDs mit Polung), USB-3.2-Header gerade aufgesteckt, HD_AUDIO angeschlossen.")
	_log("Gehäusekabel wieder aufgesteckt (F_PANEL, USB-Header, HD_AUDIO)")
	_aktualisieren()


## Power-Taste bei ausgeschaltetem PC: true = Board hat den Druck übernommen (keine Reaktion oder Kurzschluss).
func power_taste() -> bool:
	if board == "draussen":
		Game.msg("Power-Taste gedrückt – nichts. Es steckt kein Mainboard im Gehäuse.")
		return true
	if not gehaeusekabel:
		Game.msg("Power-Taste gedrückt – keine Reaktion. Das Gehäusekabel steckt nicht am Frontpanel-Header (F_PANEL).")
		return true
	if not pc.has_power() or not pc.netzteil.versorgt_board():
		return false
	if board == "neu" and (extra or verrutscht):
		board = "neu_defekt"
		neu_tot = true
		Schadenskasse.melden("Mainboard", "Neues Board beim ersten Einschalten durch Kurzschluss zerstört (%s)" % ("Abstandshalter ohne Bohrung" if extra else "unverschraubtes Board verrutscht, Lötseite auf einem Abstandshalter"), 189)
		_log("Neues Mainboard beim Einschalten durch Kurzschluss zerstört")
		_aktualisieren()
	if board in ["alt", "neu_defekt"]:
		Game.msg("Die Lüfter zucken kurz an, ein Klacken im Netzteil – sofort wieder aus. Das Netzteil schaltet wegen eines Kurzschlusses ab.")
		_log("Startversuch: Lüfter zucken kurz, Netzteil schaltet ab (Kurzschlussschutz)")
		if Game.fall and Game.fall.has_method("kurzschluss_gesehen"):
			Game.fall.kurzschluss_gesehen()
		return true
	return false


# ------------------------------------------------------------------ Board aus- und einbauen

## Was noch am Board hängt (leer = Board kann heraus).
func hindernisse() -> Array:
	var l: Array = []
	if pc.gpu_da:
		l.append("Grafikkarte")
	if pc.kuehler_montiert:
		l.append("CPU-Kühler")
	if pc.cpu_da:
		l.append("CPU")
	if not pc.ram_slots_belegt().is_empty():
		l.append("RAM-Riegel")
	if m2_da:
		l.append("M.2-SSD")
	if pc.netzteil.atx_am_board or pc.netzteil.atx_halb:
		l.append("ATX-24-Pin")
	if not pc.verkabelung.eps_ab:
		l.append("EPS-Stecker")
	if pc.speicher.kabel != "ab":
		l.append("SATA-Datenkabel")
	if gehaeusekabel:
		l.append("Gehäusekabel (F_PANEL, USB-Header)")
	for n in BOARD_PORTS:
		var po: Port = pc.ports.get(n)
		if po and po.plug != null:
			l.append("Kabel hinten an der I/O-Blende")
			break
	if not pc.schrauben.alle_lose("mainboard"):
		l.append("Boardschrauben")
	return l


## Board herausheben ([E] am Mainboard, Tests direkt).
func ausbauen() -> bool:
	if board == "draussen" or not _offen("mainboard"):
		return false
	var h := hindernisse()
	if not h.is_empty():
		Game.msg("Das Board kommt noch nicht heraus – erst ab bzw. lösen: %s." % ", ".join(h))
		return false
	var war := board
	board = "draussen"
	if pc.wlp in ["ok", "neu"]:
		pc.set_kuehlung(pc.staub, "alt")   # Paste ist beim Trennen aufgerissen: vor dem Kühler neu auftragen
	ausgebaut += 1
	verrutscht = false
	Game.add_time(60)
	Game.msg("Board an den Kanten gefasst, leicht von der I/O-Blende weg gekippt und herausgehoben. Es liegt mit der Lötseite nach oben auf der ESD-Matte.")
	_log("Mainboard ausgebaut (%s)" % ("defektes Board" if war == "alt" else "Austauschboard"))
	_aktualisieren()
	return true


func einsetzen() -> bool:
	if board != "draussen" or not _offen("mainboard"):
		return false
	if not _werkzeug(ERSATZ, "liegt im Ersatzteilkarton auf der Werkbank"):
		return false
	if blende == "alt":
		Game.msg("Das Board lässt sich nicht ausrichten: Die Buchsen des Nachfolgemodells treffen die Aussparungen der alten I/O-Blende nicht. Erst die alte Blende heraus, die neue hinein.")
		_log("Board passt nicht: alte I/O-Blende noch eingesetzt")
		return false
	for i in abstandshalter.size():
		if not abstandshalter[i]:
			Game.msg("Unter ATX-Bohrung %d fehlt der Abstandshalter – das Board würde sich dort durchbiegen und die Schraube greift ins Leere." % (i + 1))
			return false
	Game.fall.werkzeug.erase(ERSATZ)
	board = "neu"
	pc.schrauben.eingesetzt("mainboard")
	pc.cmos.xmp = false   # neues Board: UEFI ab Werk, Speicherprofil aus
	Game.add_time(90)
	Game.msg("Board schräg an die I/O-Blende geführt, Buchsen eingefädelt, auf die Abstandshalter gelegt. Jetzt die neun Boardschrauben – über Kreuz, nicht zu fest.%s" % (
		"" if blende == "neu" else " (Ohne I/O-Blende bleibt hinten alles offen.)"))
	_log("Austauschboard eingesetzt%s" % ("" if blende == "neu" else ", OHNE I/O-Blende"))
	_aktualisieren()
	return true


## Abgerutschter Schraubendreher an einer Boardschraube: neben den DIMMs trifft er einen Riegel, sonst das Board.
func abgerutscht(s: Schraube) -> void:
	var i: int = pc.schrauben.schrauben.get("mainboard", []).find(s)
	if i == BOHRUNG_RAM:
		for sl in ["A2", "B2"]:
			if pc.ram_zustand[sl] in ["ok", "neu"]:
				pc.ram_zustand[sl] = "defekt"
				Schadenskasse.melden("RAM-Riegel %s" % sl, "Schraubendreher abgerutscht: Bauteile am Rand des Riegels abgeschert", 49)
				return
	Schadenskasse.melden("Mainboard", "Schraubendreher abgerutscht: SMD-Bauteile neben der Bohrung abgeschert, Leiterbahn angekratzt", 189)


## Unverschraubtes Board wurde beim Bewegen verrutscht.
func verrutschen() -> String:
	if board != "neu" or verrutscht:
		return ""
	verrutscht = true
	return "Das unverschraubte Mainboard ist im Gehäuse verrutscht – die Lötseite liegt jetzt schief auf einem Abstandshalter."


# ------------------------------------------------------------------ Abstandshalter und I/O-Blende

func halter_r(i: int) -> void:
	if not abstandshalter[i] or not _offen("tray") or not _werkzeug("Schraubendreher", "Schublade „Werkzeug“ (Bit-Satz mit 5-mm-Sechskant)"):
		return
	abstandshalter[i] = false
	Game.add_time(20)
	Game.msg("Abstandshalter an ATX-Bohrung %d herausgedreht – der gehört hierher. Wieder eindrehen [E]." % (i + 1))
	_log("Richtigen Abstandshalter (Bohrung %d) herausgedreht" % (i + 1))
	_aktualisieren()


func halter_e(i: int) -> void:
	if abstandshalter[i] or not _offen("tray"):
		return
	abstandshalter[i] = true
	Game.add_time(20)
	Game.msg("Abstandshalter an ATX-Bohrung %d eingedreht." % (i + 1))
	_aktualisieren()


func extra_r() -> void:
	if not extra or not _offen("tray") or not _werkzeug("Schraubendreher", "Schublade „Werkzeug“ (Bit-Satz mit 5-mm-Sechskant)"):
		return
	extra = false
	extra_gesehen = true
	Game.add_time(20)
	Game.msg("Überzähligen Abstandshalter herausgedreht – an dieser Stelle hat das Board keine Bohrung.")
	_log("Abstandshalter ohne Bohrung entfernt")
	_aktualisieren()


func blende_r() -> void:
	if blende != "alt" or not _offen("io"):
		return
	blende = "keine"
	Game.add_time(30)
	Game.msg("Alte I/O-Blende von innen herausgedrückt (Vorsicht, scharfe Kanten).")
	_log("Alte I/O-Blende entfernt")
	_aktualisieren()


func blende_e() -> void:
	if blende != "keine" or not _offen("io"):
		return
	if not _werkzeug(BLENDE, "liegt dem Austauschboard bei (Ersatzteilkarton)"):
		return
	Game.fall.werkzeug.erase(BLENDE)
	blende = "neu"
	Game.add_time(40)
	Game.msg("Neue I/O-Blende von innen eingesetzt und rundum eingedrückt, bis alle Ecken einrasten. Federzungen zeigen nach innen.")
	_log("Neue I/O-Blende eingesetzt")
	_aktualisieren()


# ------------------------------------------------------------------ Karton und Ablage auf der Werkbank

func karton_aufstellen(bench: Node3D) -> void:
	karton = Clickable.new()
	karton.display_name = "Ersatzteilkarton (Mainboard)"
	bench.add_child(karton)
	karton.position = KARTON_PLATZ + Vector3(0, Workbench.TOP, 0)
	Build.box(karton, Vector3(0.34, 0.07, 0.28), Vector3(0, 0.035, 0), Color(0.62, 0.47, 0.3))
	Build.box(karton, Vector3(0.342, 0.004, 0.06), Vector3(0, 0.071, 0), Color(0.75, 0.68, 0.5))
	var l := Build.label(karton, "VALTOR B650 PRO II\nATX · AM5", Vector3(0, 0.04, -0.141), 32, Color(0.15, 0.12, 0.1), 0.0007)
	l.rotation_degrees.y = 180
	Build.collider(karton, Vector3(0.34, 0.07, 0.28), Vector3(0, 0.035, 0))
	karton.prompt_cb = func(_p): return "Ersatzteilkarton – %s" % _karton_prompt()
	karton.on_interact = func(_p): entnehmen()
	karton.inspect_text = "Austauschboard Valtor B650 Pro II (ATX, Sockel AM5): Nachfolger des nicht mehr lieferbaren B650 Pro, gleiches Lochbild.\nIm Karton: Board in der ESD-Hülle, eigene I/O-Blende, Handbuch, M.2-Schraube."
	ablage = Clickable.new()
	ablage.display_name = "Ausgebautes Mainboard"
	bench.add_child(ablage)
	ablage.position = ABLAGE_PLATZ + Vector3(0, Workbench.TOP, 0)
	Build.box(ablage, Vector3(0.305, 0.003, 0.244), Vector3(0, 0.0015, 0), Color(0.12, 0.16, 0.15))
	# Lötseite: Reihen von Lötpunkten unter Sockel, DIMMs und PCIe
	for i in 6:
		Build.box(ablage, Vector3(0.09, 0.0006, 0.0015), Vector3(-0.05, 0.0033, -0.08 + i * 0.008), Color(0.55, 0.56, 0.5))
	for i in 4:
		Build.box(ablage, Vector3(0.0015, 0.0006, 0.13), Vector3(0.06 + i * 0.006, 0.0033, 0.0), Color(0.55, 0.56, 0.5))
	var fleck := Build.cylinder(ablage, 0.009, 0.0012, Vector3(0.02, 0.0034, -0.02), Color(0.05, 0.04, 0.03), true)
	Build.cylinder(ablage, 0.017, 0.0009, Vector3(0.02, 0.0031, -0.02), Color(0.32, 0.24, 0.14), true)   # Verfärbung
	Build.box(ablage, Vector3(0.003, 0.0008, 0.012), Vector3(0.026, 0.0035, -0.026), Color(0.25, 0.22, 0.18))
	var al := Build.label(ablage, "Lötseite", Vector3(0, 0.0034, -0.105), 26, Color(0.8, 0.82, 0.8), 0.0005)
	al.rotation_degrees = Vector3(-90, 180, 0)
	Build.collider(ablage, Vector3(0.305, 0.01, 0.244), Vector3(0, 0.005, 0))
	ablage.prompt_cb = func(_p): return "Ausgebautes Mainboard (Lötseite oben, auf dem Karton) – [F] genau ansehen"
	ablage.inspect_cb = func(): return _ablage_ansicht()
	_aktualisieren()


func _karton_prompt() -> String:
	if _neu_im_karton:
		return "[E] Austauschboard und I/O-Blende entnehmen"
	if neu_tot and lager > 0:
		return "leer · [E] zweites Austauschboard aus dem Lager holen (15 min)"
	return "leer"


func entnehmen() -> void:
	if not Game.fall:
		return
	if _neu_im_karton:
		_neu_im_karton = false
		Game.fall.werkzeug[ERSATZ] = true
		Game.fall.werkzeug[BLENDE] = true
		Game.add_time(30)
		Game.msg("Austauschboard (in der ESD-Hülle) und neue I/O-Blende entnommen.")
		_log("Austauschboard und I/O-Blende aus dem Ersatzteilkarton genommen")
	elif neu_tot and lager > 0 and not Game.fall.werkzeug.has(ERSATZ):
		lager -= 1
		Game.fall.werkzeug[ERSATZ] = true
		Game.add_time(LAGER_ZEIT)
		Game.msg("Zweites Austauschboard aus dem Lager geholt. Die alte Blende passt dazu – sie ist ja schon drin.")
		_log("Zweites Austauschboard aus dem Lager geholt")
	else:
		Game.msg("Der Karton ist leer.")


func _ablage_ansicht() -> String:
	if not brandfleck:
		brandfleck = true
		_log("Brandfleck auf der Lötseite des alten Boards gefunden")
		if Game.fall and Game.fall.has_method("brandfleck_gesehen"):
			Game.fall.brandfleck_gesehen()
	return "Altes Mainboard, Lötseite oben. Unter dem PCIe-Bereich ein kleiner, schwarz verkohlter Fleck mit aufgeplatzter Lötstelle – ein Kontakt hatte Masse.\nGenau gegenüber im Gehäuse: %s" % (
		"der überzählige Abstandshalter ohne Bohrung (inzwischen entfernt)." if not extra else "ein Abstandshalter. Hat das Board dort überhaupt eine Bohrung?")


func _log(t: String) -> void:
	if Game.fall:
		Game.fall.log_event(t)


func _exit_tree() -> void:
	for n in [karton, ablage, _blende_neu]:
		if is_instance_valid(n):
			n.queue_free()
