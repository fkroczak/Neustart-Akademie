class_name NetzteilKabel
extends Node3D
## Verkabelung im Gaming-PC: Netzteilkabel (ATX-24-Pin, EPS 4+4, 12V-2x6, SATA-Strom) und SATA-Datenkabel
## als echte Kabelstränge mit Einzeladern, Kabelkämmen und genormten Steckern. Jeder Strang wird aus dem
## aktuellen Zustand neu gebaut (steckt, halb drin, abgezogen, am Netzteiltester, Bauteil ausgebaut).
## Adernfarben nach ATX12V Design Guide / ATX 3.x: Gelb +12 V, Rot +5 V, Orange +3,3 V, Schwarz Masse,
## Lila +5 V Standby, Grün PS_ON#, Grau PWR_OK, Blau −12 V; Pin 20 des 24-Pin ist seit ATX12V 1.3 unbelegt
## (früher −5 V), deshalb hat der Strang 23 Adern. Raster: Mini-Fit Jr. 4,2 mm (24-Pin, EPS),
## Micro-Fit 3,0 mm (12V-2x6, PCI-SIG CEM 5.1). SATA-Strom: 15 Kontakte, 5 Adern (3,3 V, Masse, 5 V, Masse,
## 12 V), Kabel tritt oben aus dem Stecker aus. SATA-Daten: 7-polig, L-codiert, flaches Kabel, Metall-Rastnase.
## Kabel laufen hinter dem Mainboard-Tray (durch Gummitüllen) bzw. unter der Netzteilabdeckung zum Netzteil.
## Lokal: Kind des Innenlebens (interior), gleiche Achsen wie der PC; Glasseite bei +X, Front bei −Z.
## Stecker-Koordinaten: Kontaktfläche bei z = 0, Körper nach +Z, Spalten (Pins einer Reihe) entlang X, Reihen entlang Y.

const GELB := Color(0.93, 0.78, 0.1)
const SCHWARZ := Color(0.045, 0.045, 0.05)
const ROT := Color(0.78, 0.09, 0.07)
const ORANGE := Color(0.95, 0.48, 0.08)
const GRAU := Color(0.55, 0.55, 0.56)
const LILA := Color(0.48, 0.2, 0.62)
const GRUEN := Color(0.1, 0.55, 0.22)
const BLAU := Color(0.14, 0.3, 0.78)
const NYLON := Color(0.07, 0.07, 0.075)
const SATA_ROT := Color(0.72, 0.08, 0.08)
const TUELLE := Color(0.03, 0.03, 0.035)
const ADER_R := 0.00155

## Adernfarben ATX 24-Pin, Reihe 1 = Pins 1–12, Reihe 2 = Pins 13–24 (null = unbelegt)
const ATX_ADERN := [
	[ORANGE, ORANGE, SCHWARZ, ROT, SCHWARZ, ROT, SCHWARZ, GRAU, LILA, GELB, GELB, ORANGE],
	[ORANGE, BLAU, SCHWARZ, GRUEN, SCHWARZ, SCHWARZ, SCHWARZ, null, ROT, ROT, ROT, SCHWARZ],
]
## SATA-Strom von außen nach innen: 3,3 V, Masse, 5 V, Masse, 12 V
const SATA_ADERN := [ORANGE, SCHWARZ, ROT, SCHWARZ, GELB]

## Stecker vom Spieler (oder vor dem Netzteiltausch) abgezogen
var board_buchsen: Array = []   ## Buchsen auf dem Mainboard (gehen beim Boardtausch mit)
var eps_ab := false
var gpu_ab := false
var hdd_strom := true
var ssd_strom := false

var pc = null          ## GamingPC
var _ix := 0.0
var _mat: StandardMaterial3D
var _straenge: Dictionary = {}   ## Name -> {"kabel": MeshInstance3D, "a": Node3D, "b": Node3D, "key": String}
var _clicks: Dictionary = {}
var _vi := 0    ## Vertexzähler beim Bau eines Strangs


func baue(pc_, ix: float) -> NetzteilKabel:
	pc = pc_
	_ix = ix
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.55
	_mat.metallic_specular = 0.35
	# Gummitüllen im Tray (vorn neben dem Mainboard, oben über der EPS-Buchse) und Durchbrüche der Netzteilabdeckung
	Build.box(self, Vector3(0.002, 0.07, 0.022), Vector3(ix - 0.0045, 0.3, -0.118), TUELLE)
	Build.box(self, Vector3(0.002, 0.004, 0.022), Vector3(ix - 0.003, 0.336, -0.118), Color(0.12, 0.12, 0.13))
	Build.box(self, Vector3(0.002, 0.004, 0.022), Vector3(ix - 0.003, 0.264, -0.118), Color(0.12, 0.12, 0.13))
	Build.box(self, Vector3(0.022, 0.004, 0.03), Vector3(ix + 0.004, 0.454, 0.166), TUELLE)
	Build.box(self, Vector3(0.03, 0.002, 0.024), Vector3(-0.05, 0.1045, -0.11), TUELLE)
	Build.box(self, Vector3(0.026, 0.002, 0.032), Vector3(0.085, 0.1045, -0.003), TUELLE)
	# Buchsen am Mainboard: ATX-24-Pin-Wanne und gestapelter SATA-Port (SATA1 oben, SATA2 unten)
	board_buchsen.append(Build.box(self, Vector3(0.006, 0.054, 0.0115), Vector3(ix + 0.003, 0.3, -0.07), Color(0.1, 0.1, 0.11)))
	board_buchsen.append(Build.box(self, Vector3(0.008, 0.027, 0.0125), Vector3(ix + 0.004, 0.1885, -0.07), Color(0.09, 0.09, 0.1)))
	var sl := Build.label(self, "SATA1/2", Vector3(ix + 0.0022, 0.1705, -0.068), 14, Color(0.9, 0.9, 0.9), 0.00018)
	sl.rotation_degrees.y = 90
	board_buchsen.append(sl)
	# Strom- und Datenbuchsen an der Rückseite der 3,5"-Platte
	Build.box(self, Vector3(0.024, 0.006, 0.002), Vector3(0.045, 0.118, -0.0468), Color(0.1, 0.1, 0.1))
	Build.box(self, Vector3(0.012, 0.005, 0.002), Vector3(0.012, 0.118, -0.0468), Color(0.1, 0.1, 0.1))
	_strang("atx", _stecker_minifit(12, 2, 0.0042, 0.016, true, false))
	_strang("eps", _stecker_minifit(4, 2, 0.0042, 0.012, true, true))
	_strang("gpu", _stecker_12v2x6(), _stecker_12v2x6())
	_strang("sata_hdd", _stecker_sata_strom(), _stecker_minifit(3, 2, 0.0042, 0.012, true, false))
	_strang("sata_ssd", _stecker_sata_strom(), _stecker_minifit(3, 2, 0.0042, 0.012, true, false))
	# Netzteilseite der Stränge, die hinter dem Tray laufen (sichtbar bei abgenommener Netzteilblende)
	_strang("nt_atx", _stecker_minifit(12, 2, 0.0042, 0.016, true, false))
	_strang("nt_eps", _stecker_minifit(4, 2, 0.0042, 0.012, true, true))
	Build.box(self, Vector3(0.002, 0.034, 0.06), Vector3(ix - 0.0045, 0.06, -0.075), TUELLE)
	_strang("daten_hdd", _stecker_sata_daten(), _stecker_sata_daten())
	_strang("daten_ssd", _stecker_sata_daten(), _stecker_sata_daten())
	_clickable_sata("sata_hdd", Vector3(0.045, 0.121, -0.04))
	_clickable_sata("sata_ssd", Vector3(0.03, 0.111, 0.014))
	return self


## Übernimmt Prompt und Handgriffe am EPS- und am 12V-2x6-Stecker (Abziehen, Anstecken, Eindrücken).
func uebernehmen(eps: Clickable, gpu: Clickable) -> void:
	eps.prompt_cb = func(_p): return _eps_prompt()
	eps.on_interact = func(_p): _eps_e()
	eps.on_alt = func(_p): _eps_r()
	eps.inspect_cb = func(): return "EPS-12-V-Stecker, 8-polig (4+4), versorgt die CPU über die Spannungswandler. Vier gelbe Adern +12 V, vier schwarze Masse.\nCodiert: passt nicht in eine PCIe-6+2-Buchse und umgekehrt.\nZustand: %s" % (
		"abgezogen" if eps_ab else ("eingerastet" if pc.eps_sitzt else "NICHT eingerastet – Rastnase steht hoch, Stecker sitzt schief"))
	for c in [eps, gpu]:
		for m in c.get_children():
			if m is MeshInstance3D:
				m.visible = false
	gpu.prompt_cb = func(_p): return _gpu_prompt()
	gpu.on_interact = func(_p): _gpu_e()
	gpu.on_alt = func(_p): _gpu_r()
	var alt: Callable = gpu.inspect_cb
	gpu.inspect_cb = func(): return pc.gpu_strom.inspect_ab() if gpu_ab else alt.call()


## Verschmorter 12V-2x6-Stecker (2.11): Gehäuse braun statt schwarz.
func gpu_stecker_farbe(verschmort: bool) -> void:
	var st: Dictionary = _straenge.get("gpu", {})
	if st.is_empty():
		return
	var m: StandardMaterial3D = null
	if verschmort:
		m = StandardMaterial3D.new()
		m.albedo_color = GpuStrom.BRAUN
		m.roughness = 0.9
	for c in (st["a"] as Node3D).find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if not mi.has_meta("mat_vorher"):
			mi.set_meta("mat_vorher", mi.material_override)
		mi.material_override = m if verschmort else mi.get_meta("mat_vorher")


## Stecker, die noch fehlen (Netzteil startet das System nicht vollständig): Anzeigenamen.
func offen() -> Array:
	var l: Array = []
	if not pc.netzteil.atx_am_board:
		l.append("ATX-24-Pin")
	if eps_ab or not pc.eps_sitzt:
		l.append("EPS-12-V (CPU)")
	if pc.gpu_da and (gpu_ab or not pc.gpu_strom.sitzt):
		l.append("12V-2x6 (Grafikkarte)")
	if pc.speicher.hdd_da and not hdd_strom:
		l.append("SATA-Strom Festplatte")
	if pc.speicher.ssd and not ssd_strom:
		l.append("SATA-Strom SSD")
	return l


## Netzteilstecker, die noch an Bauteilen stecken (vor dem Netzteiltausch alle abziehen).
func gesteckt() -> Array:
	var l: Array = []
	if pc.netzteil.atx_am_board or pc.netzteil.tester_dran:
		l.append("ATX-24-Pin")
	if not eps_ab:
		l.append("EPS-12-V")
	if pc.gpu_da and not gpu_ab:
		l.append("12V-2x6 an der Grafikkarte")
	if pc.speicher.hdd_da and hdd_strom:
		l.append("SATA-Strom an der Festplatte")
	if pc.speicher.ssd and ssd_strom:
		l.append("SATA-Strom an der SSD")
	return l


## Nach dem Netzteiltausch: Die Kabel des neuen Netzteils sind verlegt, aber noch nirgends eingesteckt.
func neues_netzteil() -> void:
	eps_ab = true
	gpu_ab = true
	hdd_strom = false
	ssd_strom = false
	pc.set_eps(false)
	pc.gpu_strom.set_sitzt(false)


func _process(_d: float) -> void:
	if not pc or not is_visible_in_tree():
		return
	for n in _straenge:
		var lage: Dictionary = _lage(n)
		var key := str(lage)
		var s: Dictionary = _straenge[n]
		if key == s["key"]:
			continue
		s["key"] = key
		_aufbauen(s, lage)
	for n in _clicks:
		var aktiv: bool = pc.netzteil.drin and (pc.speicher.hdd_da if n == "sata_hdd" else pc.speicher.ssd)
		var c: Clickable = _clicks[n]
		if c.visible != aktiv:
			c.visible = aktiv
			for k in c.get_children():
				if k is CollisionShape3D:
					k.disabled = not aktiv


# ---------------------------------------------------------------- Lage der Stränge

func _xf(x: Vector3, y: Vector3, z: Vector3, o: Vector3) -> Transform3D:
	return Transform3D(Basis(x, y, z), o)


## Stecker im Anschlussfeld des Netzteils (Kontaktfläche an der Buchse, Körper zur Gehäusefront).
func _nt(n: String) -> Transform3D:
	var p: Vector2 = NetzteilModell.BUCHSEN[n]
	return _xf(Vector3.LEFT, Vector3.UP, Vector3.FORWARD, Netzteil.MITTE + Vector3(p.x, p.y, -NetzteilModell.G.z / 2 - 0.0027))


## Lage eines Strangs: Stecker A (und ggf. B), Wegpunkte nach Stecker A (bis hinter Tray/Abdeckung bzw. bis Stecker B).
func _lage(n: String) -> Dictionary:
	var ix := _ix
	if not pc.netzteil.drin and not n.begins_with("daten"):
		return {}   # Kabel sind mit dem Netzteil heraus
	match n:
		"nt_atx":
			return {"a": _nt("atx"), "weg": [Vector3(-0.05, 0.075, -0.01), Vector3(-0.085, 0.07, -0.06), Vector3(-0.118, 0.068, -0.075)]}
		"nt_eps":
			return {"a": _nt("eps"), "weg": [Vector3(0.015, 0.075, -0.015), Vector3(-0.04, 0.056, -0.055), Vector3(-0.09, 0.05, -0.07), Vector3(-0.118, 0.05, -0.072)]}
		"atx":
			var nt: Netzteil = pc.netzteil
			var tail := [Vector3(-0.07, 0.3, -0.106), Vector3(-0.092, 0.3, -0.117), Vector3(-0.118, 0.3, -0.12)]
			if nt.tester_dran:
				return {"a": _xf(Vector3.BACK, Vector3.RIGHT, Vector3.UP, Vector3(0.175, 0.255, -0.12)),
					"weg": [Vector3(0.16, 0.33, -0.12), Vector3(0.07, 0.345, -0.124), Vector3(-0.03, 0.335, -0.124), Vector3(-0.075, 0.31, -0.118), Vector3(-0.098, 0.3, -0.119), Vector3(-0.118, 0.3, -0.12)]}
			if nt.atx_am_board:
				return {"a": _xf(Vector3.UP, Vector3.BACK, Vector3.RIGHT, Vector3(ix + 0.006, 0.3, -0.07)),
					"weg": [Vector3(-0.06, 0.3, -0.082)] + tail, "kamm": 0.35}
			if nt.atx_halb:
				var bh := Basis(Vector3.UP, Vector3.BACK, Vector3.RIGHT).rotated(Vector3.UP, deg_to_rad(-6))
				return {"a": Transform3D(bh, Vector3(ix + 0.0095, 0.3, -0.07)), "weg": [Vector3(-0.057, 0.3, -0.082)] + tail}
			var b := Basis(Vector3.UP, Vector3.BACK, Vector3.RIGHT).rotated(Vector3.UP, deg_to_rad(55)).rotated(Vector3.BACK, deg_to_rad(-20))
			return {"a": Transform3D(b, Vector3(-0.035, 0.27, -0.062)), "weg": [Vector3(-0.03, 0.285, -0.1), Vector3(-0.06, 0.3, -0.112)] + tail.slice(1)}
		"eps":
			var tail := [Vector3(-0.078, 0.446, 0.168), Vector3(-0.1, 0.452, 0.166), Vector3(-0.12, 0.455, 0.165)]
			var x := Vector3.BACK
			var o := Vector3(ix + 0.006, 0.4, 0.17)
			if eps_ab:
				var b := Basis(x, Vector3.DOWN, Vector3.RIGHT).rotated(Vector3.BACK, deg_to_rad(25))
				return {"a": Transform3D(b, Vector3(-0.058, 0.392, 0.17)), "weg": [Vector3(-0.044, 0.432, 0.17)] + tail}
			if not pc.eps_sitzt:
				var b := Basis(x, Vector3.DOWN, Vector3.RIGHT).rotated(Vector3.UP, deg_to_rad(8))
				return {"a": Transform3D(b, o + Vector3(0.004, 0, 0)), "weg": [Vector3(-0.062, 0.426, 0.17)] + tail}
			return {"a": _xf(x, Vector3.DOWN, Vector3.RIGHT, o), "weg": [Vector3(-0.064, 0.425, 0.17)] + tail, "kamm": 0.55}
		"gpu":
			var unten := [Vector3(-0.05, 0.11, -0.112), Vector3(-0.05, 0.075, -0.108), Vector3(-0.052, 0.047, -0.07), Vector3(-0.05, 0.041, -0.01)]
			if not pc.gpu_da or not pc._gpu_knoten:
				var b := Basis(Vector3.RIGHT, Vector3.UP, Vector3.FORWARD).rotated(Vector3.UP, deg_to_rad(-20))
				return {"a": Transform3D(b, Vector3(-0.07, 0.1095, -0.05)), "b": _nt("gpu"), "weg": [Vector3(-0.058, 0.114, -0.09)] + unten}
			var g: Transform3D = pc._gpu_knoten.transform
			var lok := _xf(Vector3.FORWARD, Vector3.UP, Vector3.RIGHT, GpuStrom.ORT)
			if gpu_ab:
				# abgezogen: hängt vor der Kartenkante, Steckfläche zeigt nach oben zur Buchse
				var frei := Transform3D(lok.basis.rotated(Vector3.BACK, deg_to_rad(-50)), lok.origin + Vector3(0.026, -0.022, -0.012))
				var af := g * frei
				return {"a": af, "b": _nt("gpu"), "weg": [af * Vector3(0, 0, 0.034), Vector3(0.045, 0.15, -0.06), Vector3(-0.03, 0.137, -0.105)] + unten}
			elif not pc.gpu_strom.sitzt:
				lok = Transform3D(lok.basis.rotated(Vector3.UP, deg_to_rad(4)), lok.origin + Vector3(0.002, 0, 0))
			var a := g * lok
			# 35 mm gerade heraus, dann Bogen nach unten vor der Karte und durch die Tülle der Netzteilabdeckung
			return {"a": a, "b": _nt("gpu"), "weg": [a * Vector3(0, 0, 0.026), a.origin + Vector3(0.044, -0.008, -0.005), a.origin + Vector3(0.052, -0.026, -0.016), Vector3(0.045, 0.165, -0.075), Vector3(-0.025, 0.142, -0.106)] + unten, "kamm": 0.17}
		"sata_hdd":
			var tail := [Vector3(0.078, 0.122, -0.012), Vector3(0.085, 0.106, -0.01), Vector3(0.082, 0.078, -0.018), Vector3(0.062, 0.054, -0.042), Vector3(0.025, 0.043, -0.05), Vector3(-0.006, 0.041, -0.02)]
			var o := Vector3(0.045, 0.118, -0.0466)
			if not pc.speicher.hdd_da or not hdd_strom:
				var b := Basis.IDENTITY.rotated(Vector3.UP, deg_to_rad(-18))
				return {"a": Transform3D(b, Vector3(0.05, 0.10675, -0.022)), "b": _nt("sata_hdd"), "weg": [Vector3(0.06, 0.13, -0.016)] + tail}
			return {"a": _xf(Vector3.RIGHT, Vector3.UP, Vector3.BACK, o), "b": _nt("sata_hdd"), "weg": [Vector3(0.05, 0.142, -0.03)] + tail}
		"sata_ssd":
			var tail := [Vector3(0.074, 0.118, 0.004), Vector3(0.085, 0.106, 0.004), Vector3(0.084, 0.078, -0.002), Vector3(0.068, 0.054, -0.024), Vector3(0.038, 0.043, -0.032), Vector3(0.016, 0.041, -0.005)]
			if not pc.speicher.ssd or not ssd_strom:
				var b := Basis(Vector3.LEFT, Vector3.UP, Vector3.FORWARD).rotated(Vector3.UP, deg_to_rad(25))
				return {"a": Transform3D(b, Vector3(0.062, 0.10675, 0.04)), "b": _nt("sata_ssd"), "weg": [Vector3(0.068, 0.128, 0.022)] + tail}
			return {"a": _xf(Vector3.LEFT, Vector3.UP, Vector3.FORWARD, Vector3(0.03, 0.108, 0.02)), "b": _nt("sata_ssd"), "weg": [Vector3(0.045, 0.13, 0.008)] + tail}
		"daten_hdd":
			var sp: Datentraeger = pc.speicher
			if not sp.hdd_da or sp.kabel == "ab":
				return {}
			var a := _xf(Vector3.RIGHT, Vector3.UP, Vector3.BACK, Vector3(0.012, 0.118, -0.0466))
			var weg := [Vector3(0.0, 0.123, -0.016), Vector3(-0.026, 0.138, -0.036), Vector3(-0.05, 0.18, -0.062)]
			if sp.kabel == "defekt":
				a = Transform3D(a.basis.rotated(Vector3.RIGHT, deg_to_rad(-9)), a.origin + Vector3(0, 0.001, 0.0025))
				weg = [Vector3(0.0, 0.123, -0.016), Vector3(-0.022, 0.127, -0.027), Vector3(-0.03, 0.142, -0.033), Vector3(-0.036, 0.137, -0.041), Vector3(-0.05, 0.18, -0.062)]
			return {"a": a, "b": _xf(Vector3.BACK, Vector3.DOWN, Vector3.RIGHT, Vector3(ix + 0.008, 0.195, -0.07)), "weg": weg, "flach": true, "knick": sp.kabel == "defekt"}
		"daten_ssd":
			var sp: Datentraeger = pc.speicher
			if not sp.ssd or not sp.ssd_daten:
				return {}
			return {"a": _xf(Vector3.LEFT, Vector3.UP, Vector3.FORWARD, Vector3(0.0, 0.108, 0.02)),
				"b": _xf(Vector3.BACK, Vector3.DOWN, Vector3.RIGHT, Vector3(ix + 0.008, 0.182, -0.07)),
				"weg": [Vector3(-0.012, 0.112, -0.016), Vector3(-0.036, 0.13, -0.036), Vector3(-0.054, 0.167, -0.062)], "flach": true}
	return {}


# ---------------------------------------------------------------- Aufbau

func _strang(n: String, a: Node3D, b: Node3D = null) -> void:
	var mi := MeshInstance3D.new()
	mi.material_override = _mat
	add_child(mi)
	add_child(a)
	if b:
		add_child(b)
	MeshBau.verschmelzen(a)
	if b:
		MeshBau.verschmelzen(b)
	_straenge[n] = {"kabel": mi, "a": a, "b": b, "key": "", "name": n}


func _aufbauen(s: Dictionary, lage: Dictionary) -> void:
	var mi: MeshInstance3D = s["kabel"]
	var a: Node3D = s["a"]
	var b: Node3D = s["b"]
	if lage.is_empty():
		mi.visible = false
		a.visible = false
		if b:
			b.visible = false
		return
	mi.visible = true
	a.visible = true
	a.transform = lage["a"]
	var ta: Transform3D = lage["a"]
	var start: Vector3 = ta * a.get_meta("austritt")
	var dir: Vector3 = ta.basis * a.get_meta("richtung")
	var pts: Array = [start, start + dir.normalized() * 0.01]
	pts.append_array(lage["weg"])
	if b:
		b.visible = true
		b.transform = lage["b"]
		var tb: Transform3D = lage["b"]
		var e: Vector3 = tb * b.get_meta("austritt")
		pts.append(e + (tb.basis * b.get_meta("richtung")).normalized() * 0.01)
		pts.append(e)
		var latch: Node3D = a.get_node_or_null("Rastnase")
		if latch:
			latch.visible = not lage.get("knick", false)
	var adern: Array = a.get_meta("adern")
	var kurve := _kurve(pts)
	var n0: Vector3 = ta.basis.x.normalized()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_vi = 0
	var rahmen := _rahmen(kurve, n0)
	for ader in adern:
		_rohr(st, kurve, rahmen, ader)
	mi.mesh = st.commit()
	# Kabelkamm hält die Adern im Raster
	var kamm: Node3D = s.get("kamm_node")
	if lage.has("kamm"):
		if not kamm:
			kamm = Node3D.new()
			add_child(kamm)
			var groesse: Vector2 = a.get_meta("kamm")
			Build.box(kamm, Vector3(groesse.x + 0.002, groesse.y + 0.0025, 0.004), Vector3.ZERO, NYLON)
			s["kamm_node"] = kamm
		var i := clampi(int(lage["kamm"] * kurve.size()), 1, kurve.size() - 2)
		kamm.visible = true
		kamm.transform = Transform3D(Basis(rahmen[i][0], rahmen[i][1], rahmen[i][2]), kurve[i])
	elif kamm:
		kamm.visible = false


## Catmull-Rom durch alle Punkte, etwa alle 6 mm ein Stützpunkt.
func _kurve(pts: Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in pts.size() - 1:
		var p0: Vector3 = pts[maxi(i - 1, 0)]
		var p1: Vector3 = pts[i]
		var p2: Vector3 = pts[i + 1]
		var p3: Vector3 = pts[mini(i + 2, pts.size() - 1)]
		var m := maxi(2, ceili(p1.distance_to(p2) / 0.006))
		for k in m:
			out.append(p1.cubic_interpolate(p2, p0, p3, float(k) / m))
	out.append(pts[pts.size() - 1])
	return out


## Mitlaufendes Koordinatensystem (Parallel Transport): [n, b, t] je Stützpunkt, ohne Verdrillen in Kurven.
func _rahmen(k: PackedVector3Array, n0: Vector3) -> Array:
	var r: Array = []
	var t_alt := Vector3.ZERO
	var n := n0
	for i in k.size():
		var t: Vector3 = (k[mini(i + 1, k.size() - 1)] - k[maxi(i - 1, 0)]).normalized()
		if i > 0 and t_alt.dot(t) < 0.99999:
			var ax := t_alt.cross(t)
			if ax.length() > 1e-6:
				n = n.rotated(ax.normalized(), t_alt.signed_angle_to(t, ax.normalized()))
		n = (n - t * n.dot(t)).normalized()
		r.append([n, t.cross(n), t])
		t_alt = t
	return r


## Eine Ader als Rohr (rx/ry = Halbachsen des Querschnitts, flache Kabel elliptisch).
func _rohr(st: SurfaceTool, k: PackedVector3Array, r: Array, ader: Dictionary) -> void:
	var rx: float = ader["rx"]
	var ry: float = ader["ry"]
	var seg := 6 if rx < 0.002 else 10
	var o: Vector2 = ader["o"]
	var basis := _vi
	st.set_color(ader["farbe"])
	for i in k.size():
		var n: Vector3 = r[i][0]
		var b: Vector3 = r[i][1]
		var c: Vector3 = k[i] + n * o.x + b * o.y
		for j in seg:
			var w := TAU * j / seg
			st.set_normal((n * (cos(w) * ry) + b * (sin(w) * rx)).normalized())
			st.add_vertex(c + n * (cos(w) * rx) + b * (sin(w) * ry))
	for i in k.size() - 1:
		for j in seg:
			var a0 := basis + i * seg + j
			var a1 := basis + i * seg + (j + 1) % seg
			st.add_index(a0)
			st.add_index(a0 + seg)
			st.add_index(a1)
			st.add_index(a1)
			st.add_index(a0 + seg)
			st.add_index(a1 + seg)
	_vi = basis + k.size() * seg


# ---------------------------------------------------------------- Steckermodelle

## Mini-Fit-Jr.-Stecker (24-Pin, EPS): Körper mit Rastnase auf der +Y-Seite; geteilt = 4+4 (zwei Hälften).
func _stecker_minifit(cols: int, rows: int, pitch: float, tiefe: float, rastnase: bool, geteilt: bool) -> Node3D:
	var s := Node3D.new()
	var w := cols * pitch + 0.0016
	var h := rows * pitch + 0.0016
	if geteilt:
		for i in 2:
			var hw := w / 2 - 0.0004
			Build.box(s, Vector3(hw, h, tiefe), Vector3((i - 0.5) * (hw + 0.0008), 0, tiefe / 2), NYLON)
	else:
		Build.box(s, Vector3(w, h, tiefe), Vector3(0, 0, tiefe / 2), NYLON)
	# Pinkammern auf der Rückseite (quadratisch und mit abgeschrägten Ecken = Codierung, stilisiert dunkel)
	for c in cols:
		for r in rows:
			Build.box(s, Vector3(pitch * 0.62, pitch * 0.62, 0.0006), Vector3((c - (cols - 1) / 2.0) * pitch, (r - (rows - 1) / 2.0) * pitch, tiefe + 0.0002), Color(0.02, 0.02, 0.02))
	if rastnase:
		var rn := Node3D.new()
		rn.name = "Rastnase"
		s.add_child(rn)
		var lx := (w / 4 + 0.0002) if geteilt else 0.0
		Build.box(rn, Vector3(0.0045, 0.0016, tiefe * 0.75), Vector3(lx, h / 2 + 0.0009, tiefe * 0.45), NYLON)
		Build.box(rn, Vector3(0.0045, 0.0022, 0.002), Vector3(lx, h / 2 + 0.0014, 0.0018), NYLON)
	var adern: Array = []
	for r in rows:
		for c in cols:
			var farbe: Variant = SCHWARZ
			if cols == 12:
				farbe = ATX_ADERN[r][c]
			elif cols == 4:
				farbe = SCHWARZ if r == 1 else GELB    # EPS: Pins 1–4 Masse, 5–8 +12 V
			if farbe == null:
				continue
			adern.append({"o": Vector2((c - (cols - 1) / 2.0) * pitch, (r - (rows - 1) / 2.0) * pitch), "rx": ADER_R, "ry": ADER_R, "farbe": farbe})
	s.set_meta("adern", adern)
	s.set_meta("austritt", Vector3(0, 0, tiefe))
	s.set_meta("richtung", Vector3.BACK)
	s.set_meta("kamm", Vector2(w, h))
	return s


## 12V-2x6 (16-polig): 2 × 6 Leistungskontakte im 3-mm-Raster, darüber 4 kurze Sense-Kontakte, Rastnase oben.
func _stecker_12v2x6() -> Node3D:
	var s := Node3D.new()
	var tiefe := 0.011
	Build.box(s, Vector3(0.0195, 0.0068, tiefe), Vector3(0, 0, tiefe / 2), NYLON)
	Build.box(s, Vector3(0.0112, 0.0022, tiefe * 0.8), Vector3(0, 0.0045, tiefe * 0.4), NYLON)   # Sense-Leiste
	var rn := Node3D.new()
	rn.name = "Rastnase"
	s.add_child(rn)
	Build.box(rn, Vector3(0.004, 0.0014, tiefe * 0.7), Vector3(0, 0.0063, tiefe * 0.45), NYLON)
	var lb := Build.label(s, "12V-2x6", Vector3(0, 0, tiefe + 0.0004), 12, Color(0.75, 0.75, 0.75), 0.00012)
	lb.rotation_degrees.y = 180
	var adern: Array = []
	for r in 2:
		for c in 6:
			adern.append({"o": Vector2((c - 2.5) * 0.003, (r - 0.5) * 0.003), "rx": 0.0013, "ry": 0.0013, "farbe": GELB if r == 1 else SCHWARZ})
	for c in 2:
		adern.append({"o": Vector2((c - 0.5) * 0.004, 0.0048), "rx": 0.0006, "ry": 0.0006, "farbe": SCHWARZ})
	s.set_meta("adern", adern)
	s.set_meta("austritt", Vector3(0, 0, tiefe))
	s.set_meta("richtung", Vector3.BACK)
	s.set_meta("kamm", Vector2(0.018, 0.006))
	return s


## SATA-Stromstecker (15-polig, 22 mm breit, L-Codierung): Flachkabel tritt oben aus.
func _stecker_sata_strom() -> Node3D:
	var s := Node3D.new()
	var tiefe := 0.012
	Build.box(s, Vector3(0.0225, 0.0055, tiefe), Vector3(0, 0, tiefe / 2), NYLON)
	Build.box(s, Vector3(0.0035, 0.0028, tiefe * 0.95), Vector3(-0.0122, -0.0013, tiefe / 2), NYLON)   # L-Schenkel
	Build.box(s, Vector3(0.019, 0.0015, 0.004), Vector3(0.0005, 0.0034, tiefe - 0.003), NYLON)      # Klemmdeckel
	var adern: Array = []
	for i in 5:
		adern.append({"o": Vector2((i - 2) * 0.0036, 0.0), "rx": 0.0017, "ry": 0.0009, "farbe": SATA_ADERN[i]})
	s.set_meta("adern", adern)
	s.set_meta("austritt", Vector3(0, 0.0034, tiefe - 0.003))
	s.set_meta("richtung", Vector3.UP)
	return s


## SATA-Datenstecker (7-polig, L-codiert) mit Metall-Rastnase; flaches rotes Kabel.
func _stecker_sata_daten() -> Node3D:
	var s := Node3D.new()
	var tiefe := 0.014
	Build.box(s, Vector3(0.0105, 0.0042, tiefe), Vector3(0, 0, tiefe / 2), SATA_ROT.darkened(0.3))
	Build.box(s, Vector3(0.0028, 0.0024, tiefe * 0.9), Vector3(-0.0062, -0.0009, tiefe / 2), SATA_ROT.darkened(0.3))
	var rn := Node3D.new()
	rn.name = "Rastnase"
	s.add_child(rn)
	Build.box(rn, Vector3(0.0045, 0.0005, tiefe * 0.8), Vector3(0, 0.0024, tiefe * 0.45), Color(0.72, 0.73, 0.75))
	s.set_meta("adern", [{"o": Vector2.ZERO, "rx": 0.0042, "ry": 0.0009, "farbe": SATA_ROT}])
	s.set_meta("austritt", Vector3(0, 0, tiefe))
	s.set_meta("richtung", Vector3.BACK)
	return s


# ---------------------------------------------------------------- Handgriffe

func _clickable_sata(n: String, pos: Vector3) -> void:
	var c := Clickable.new()
	c.display_name = "SATA-Stromstecker (%s)" % ("Festplatte" if n == "sata_hdd" else "SSD")
	c.position = pos
	add_child(c)
	Build.collider(c, Vector3(0.028, 0.016, 0.022))
	c.prompt_cb = func(_p): return _sata_prompt(n)
	c.on_interact = func(_p): _sata_e(n)
	c.on_alt = func(_p): _sata_r(n)
	c.inspect_cb = func(): return "SATA-Stromstecker, 15-polig, L-förmig codiert (passt nur in eine Richtung). Fünf Adern: Orange 3,3 V, Schwarz Masse, Rot 5 V, Schwarz Masse, Gelb 12 V.\nKeine Rastnase: Er hält nur durch Reibung – beim Abziehen gerade ziehen, nicht hebeln, sonst bricht die L-Nase der Buchse.\nZustand: %s" % (
		"steckt" if _sata_steckt(n) else "abgezogen")
	_clicks[n] = c


func _sata_steckt(n: String) -> bool:
	return hdd_strom if n == "sata_hdd" else ssd_strom


func _sata_prompt(n: String) -> String:
	var wo := "Festplatte" if n == "sata_hdd" else "SSD"
	if _sata_steckt(n):
		return "SATA-Strom (%s) – steckt · [R] abziehen" % wo
	return "SATA-Strom (%s) – abgezogen · [E] anstecken" % wo


func _sata_r(n: String) -> void:
	if not _sata_steckt(n) or not _im_gehaeuse("sata_strom"):
		return
	if n == "sata_hdd":
		hdd_strom = false
	else:
		ssd_strom = false
	Game.add_time(10)
	_log("SATA-Strom an %s abgezogen" % ("der Festplatte" if n == "sata_hdd" else "der SSD"))
	Game.msg("SATA-Stromstecker gerade abgezogen.")


func _sata_e(n: String) -> void:
	if _sata_steckt(n) or not _im_gehaeuse("sata_strom"):
		return
	if n == "sata_hdd":
		hdd_strom = true
	else:
		ssd_strom = true
	Game.add_time(10)
	_log("SATA-Strom an %s angesteckt" % ("der Festplatte" if n == "sata_hdd" else "der SSD"))
	Game.msg("SATA-Stromstecker aufgesteckt – L-Nase nach unten, sitzt bündig.")


func _eps_prompt() -> String:
	if not pc.netzteil.drin:
		return "EPS-12-V-Buchse (CPU) – leer, kein Netzteil eingebaut"
	if eps_ab:
		return "EPS-12-V-Stecker (CPU) – abgezogen · [E] aufsetzen (4+4 zusammen)"
	if not pc.eps_sitzt:
		return "EPS-12-V-Stecker (CPU) – [E] bis zum Einrasten eindrücken"
	return "EPS-12-V-Stecker (CPU) – sitzt fest · [R] abziehen"


func _eps_e() -> void:
	if not eps_ab:
		pc.eps_einrasten()
		return
	if not _im_gehaeuse("eps"):
		return
	eps_ab = false
	pc.set_eps(false)
	Game.add_time(10)
	_log("EPS-12-V-Stecker aufgesetzt")
	Game.msg("EPS 4+4 zusammengesetzt und aufgesetzt – noch nicht eingerastet. [E] bis zum Klick eindrücken.")


func _eps_r() -> void:
	if eps_ab or not pc.eps_sitzt or not _im_gehaeuse("eps"):
		return
	eps_ab = true
	pc.set_eps(false)
	Game.add_time(15)
	_log("EPS-12-V-Stecker abgezogen")
	Game.msg("Rastnase gedrückt, EPS-Stecker abgezogen.")


func _gpu_prompt() -> String:
	if not pc.netzteil.drin:
		return "12V-2x6-Buchse der Grafikkarte – leer, kein Netzteil eingebaut"
	if not pc.gpu_da:
		return "12V-2x6-Kabel – keine Grafikkarte eingebaut"
	if gpu_ab:
		return "12V-2x6-Stecker (Grafikkarte) – abgezogen · [E] gerade aufsetzen%s" % (" · [R] gegen neues Kabel tauschen" if pc.gpu_strom.tausch_moeglich() else "")
	if pc.gpu_strom.verschmort:
		return "12V-2x6-Stecker (Grafikkarte) – verfärbt · [R] abziehen · [F] Nahansicht"
	if not pc.gpu_strom.sitzt:
		return "12V-2x6-Stecker (Grafikkarte) – [E] bis zum Einrasten eindrücken"
	return "12V-2x6-Stecker (Grafikkarte) – sitzt fest · [R] abziehen"


func _gpu_e() -> void:
	if not pc.gpu_da:
		return
	if not gpu_ab:
		pc.gpu_strom.einrasten()
		return
	if not _im_gehaeuse("gpu_strom"):
		return
	gpu_ab = false
	pc.gpu_strom.set_sitzt(false)
	Game.add_time(10)
	if pc.gpu_strom.verschmort:
		pc.gpu_strom.alt_wieder = true
		_log("Verschmortes 12V-2x6-Kabel wieder aufgesetzt")
	_log("12V-2x6-Stecker an der Grafikkarte aufgesetzt")
	Game.msg("12V-2x6 gerade aufgesetzt – noch Spalt, nicht eingerastet. [E] bis zum Klick eindrücken.")


func _gpu_r() -> void:
	if pc.gpu_da and gpu_ab and pc.gpu_strom.tausch_moeglich():
		if _im_gehaeuse("gpu_strom"):
			pc.gpu_strom.kabel_tauschen()
		return
	if not pc.gpu_da or gpu_ab or not pc.gpu_strom.sitzt or not _im_gehaeuse("gpu_strom"):
		return
	gpu_ab = true
	pc.gpu_strom.set_sitzt(false)
	Game.add_time(15)
	_log("12V-2x6-Stecker von der Grafikkarte abgezogen")
	Game.msg("Rastnase gedrückt, 12V-2x6 gerade zur Glasseite abgezogen.")


func _log(t: String) -> void:
	if Game.fall:
		Game.fall.log_event(t)


func _im_gehaeuse(teil: String) -> bool:
	if not pc.netzteil.drin:
		Game.msg("Im Gehäuse steckt kein Netzteil – seine Kabel sind mit heraus. Erst ein Netzteil einbauen.")
		return false
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return false
	pc.eingriff.emit(teil)
	return true
