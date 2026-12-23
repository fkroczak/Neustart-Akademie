class_name SteckerAnsicht
extends Node3D
## Feinarbeit an einem Stromstecker im Gaming-PC ("atx" = ATX-24-Pin, "eps" = EPS 4+4, "gpu" = 12V-2x6):
## Abziehen nur mit gedrückter Rastnase (nie am Kabel reißen), Aufsetzen nur richtig herum (Codierung:
## Rastnase zur Nocke an der Buchse, Rechtsklick dreht den Stecker in der Hand um 180°), danach bis zum
## Klick eindrücken. Die Zustände bleiben in Netzteil, NetzteilKabel und GpuStrom; diese Klasse ruft deren
## Handgriffe auf. Kind von GamingPC.interior; die Klickteile folgen jedes Bild dem Steckerknoten
## (`NetzteilKabel._straenge[n]["a"]`, Kontaktseite bei lokal z = 0, Körper nach +Z, Rastnase oben = +Y).

const NAMEN := {"atx": "ATX-24-Pin", "eps": "EPS-12-V (4+4)", "gpu": "12V-2x6"}
const GROESSE := {"atx": Vector3(0.052, 0.011, 0.017), "eps": Vector3(0.018, 0.010, 0.013), "gpu": Vector3(0.020, 0.008, 0.012)}

var pc
var art := "eps"
var rastnase_gedrueckt := false
var verdreht := true             ## Stecker in der Hand andersherum (nach dem Abziehen)
var _k_stecker: Clickable
var _k_rast: Clickable


func setup(p, a: String) -> SteckerAnsicht:
	pc = p
	art = a
	return self


func _ready() -> void:
	var g: Vector3 = GROESSE[art]
	_k_stecker = _teil(g, Vector3.ZERO)
	_k_stecker.prompt_cb = func(_p): return _stecker_prompt()
	_k_stecker.on_interact = func(_p): stecker_e()
	_k_stecker.on_alt = func(_p): umdrehen()
	_k_rast = _teil(Vector3(0.006, 0.004, 0.008), Vector3.ZERO)
	_k_rast.prompt_cb = func(_p): return "Rastnase – [E] %s" % ("loslassen" if rastnase_gedrueckt else "drücken (entriegeln)")
	_k_rast.on_interact = func(_p): rastnase()


## Wrapper um den vorhandenen Clickable des Steckers: [E] halten öffnet die Feinarbeit, kurzes [E] bleibt.
func anhaengen(c: Clickable) -> void:
	c.supports_hold = true
	var alt: Callable = c.prompt_cb
	c.prompt_cb = func(p): return str(alt.call(p)) + " · [E] halten: Feinarbeit"
	c.on_hold = func(_p): nahansicht()


# ---------------------------------------------------------------- Zustand

func zustand() -> String:
	if not pc.netzteil.drin:
		return "keine"
	match art:
		"atx":
			if pc.netzteil.atx_am_board:
				return "fest"
			return "halb" if pc.netzteil.atx_halb else "ab"
		"eps":
			if pc.verkabelung.eps_ab:
				return "ab"
			return "fest" if pc.eps_sitzt else "halb"
		_:
			if not pc.gpu_da:
				return "keine"
			if pc.verkabelung.gpu_ab:
				return "ab"
			return "fest" if pc.gpu_strom.sitzt else "halb"


# ---------------------------------------------------------------- Handgriffe (auch für Tests)

func nahansicht() -> Feinarbeit:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return null
	if zustand() == "keine":
		Game.msg("Kein Netzteil eingebaut." if not pc.netzteil.drin else "Keine Grafikkarte eingebaut.")
		return null
	Game.add_time(3)
	return Feinarbeit.oeffnen(self)


func rastnase() -> bool:
	if zustand() != "fest":
		return false
	rastnase_gedrueckt = not rastnase_gedrueckt
	pc.eingriff.emit(art)
	_neu()
	return true


func umdrehen() -> bool:
	if zustand() != "ab":
		return false
	verdreht = not verdreht
	Game.add_time(2)
	Game.msg("Stecker gedreht – Rastnase zeigt %s." % ("von der Nocke weg" if verdreht else "zur Nocke an der Buchse"))
	_neu()
	return true


func stecker_e() -> bool:
	var z := zustand()
	match z:
		"fest":
			if not rastnase_gedrueckt:
				Game.msg("Der Stecker sitzt fest. Erst die Rastnase drücken – nie am Kabel ziehen.")
				if Game.fall:
					Game.fall.log_event("%s: ohne Rastnase am Stecker gezogen" % NAMEN[art])
				return false
			_abziehen()
			rastnase_gedrueckt = false
			verdreht = true
		"halb":
			_einrasten()
		"ab":
			if verdreht:
				Game.msg("Passt nicht – die Pinkammern sind codiert. Stecker drehen ([R]): Rastnase zur Nocke an der Buchse.")
				return false
			_aufsetzen()
		_:
			return false
	_neu()
	return zustand() != z


func _abziehen() -> void:
	match art:
		"atx":
			pc.netzteil._atx_r()
		"eps":
			pc.verkabelung._eps_r()
		_:
			pc.verkabelung._gpu_r()


func _aufsetzen() -> void:
	match art:
		"atx":
			pc.netzteil._atx_e()
		"eps":
			pc.verkabelung._eps_e()
		_:
			pc.verkabelung._gpu_e()


func _einrasten() -> void:
	match art:
		"atx":
			pc.netzteil._atx_e()
		"eps":
			pc.eps_einrasten()
		_:
			pc.gpu_strom.einrasten()


func _stecker_prompt() -> String:
	var n: String = NAMEN[art]
	match zustand():
		"fest":
			return "%s – eingerastet · [E] %s" % [n, "abziehen" if rastnase_gedrueckt else "abziehen (erst Rastnase)"]
		"halb":
			return "%s – aufgesetzt, Spalt · [E] bis zum Klick eindrücken" % n
		"ab":
			return "%s – abgezogen · [E] aufsetzen · [R] umdrehen" % n
	return n


# ---------------------------------------------------------------- Feinarbeit

## Buchse am Board bzw. an der Grafikkarte (lokale Koordinaten von interior).
func _buchse() -> Transform3D:
	var ix: float = -GamingPC.GW / 2 + 0.006
	match art:
		"atx":
			return Transform3D(Basis.IDENTITY, Vector3(ix + 0.006, 0.3, -0.07))
		"eps":
			return Transform3D(Basis.IDENTITY, Vector3(ix + 0.006, 0.4, 0.17))
	if pc._gpu_knoten:
		var g: Transform3D = pc._gpu_knoten.transform
		return Transform3D(Basis.IDENTITY, g * GpuStrom.ORT)
	return Transform3D.IDENTITY


func fein_pose() -> Array:
	var b := _buchse().origin
	var weg := {"atx": Vector3(0.15, 0.05, 0.11), "eps": Vector3(0.15, -0.06, -0.08), "gpu": Vector3(0.12, 0.09, -0.07)}
	var cam: Vector3 = b + weg[art]
	return [get_parent().to_global(cam), get_parent().to_global(b)]


func fein_werkzeuge() -> Array:
	return [{"id": "hand", "name": "Hand"}]


func fein_fov() -> float:
	return 40.0


func fein_titel() -> String:
	return "Stromstecker %s" % NAMEN[art]


func fein_status() -> String:
	var t := {"fest": "eingerastet", "halb": "aufgesetzt, aber nicht eingerastet (Spalt)", "ab": "abgezogen"}
	var z: Array = ["Zustand: %s" % t.get(zustand(), "-")]
	if zustand() == "fest":
		z.append("Rastnase: %s" % ("gedrückt" if rastnase_gedrueckt else "verriegelt"))
	if zustand() == "ab":
		z.append("In der Hand: %s" % ("verdreht" if verdreht else "richtig herum"))
	z.append("Ablauf: Rastnase drücken, gerade abziehen. Aufsetzen nur richtig herum, dann gerade eindrücken, bis es klickt.")
	if art == "gpu":
		z.append("12V-2x6: bündig, kein Spalt – sonst Übergangswiderstand, Hitze, Schmorstellen.")
	return "\n".join(z)


func fein_verlassen() -> void:
	rastnase_gedrueckt = false


func _teil(groesse: Vector3, pos: Vector3) -> Clickable:
	var c := Clickable.new()
	c.collision_layer = Feinarbeit.FEIN_LAYER
	c.collision_mask = 0
	c.position = pos
	c.top_level = true
	add_child(c)
	Build.collider(c, groesse, Vector3(0, 0, groesse.z / 2))
	var hl := Build.box(c, groesse * 1.1, Vector3(0, 0, groesse.z / 2), Color(0.25, 0.65, 1.0))
	hl.material_override = Build.glow(Color(0.25, 0.65, 1.0, 0.35), false)
	hl.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hl.visible = false
	hl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.set_meta("hl", hl)
	return c


func _neu() -> void:
	_folgen()
	var f := Feinarbeit.aktiv()
	if f and f.ziel == self:
		f.aktualisieren()


## Klickteile auf den Steckerknoten setzen (der wird bei jedem Zustandswechsel neu gelegt).
func _folgen() -> void:
	var st: Dictionary = pc.verkabelung._straenge.get(art, {})
	if st.is_empty() or not is_instance_valid(st["a"]):
		return
	var a: Node3D = st["a"]
	_k_stecker.global_transform = a.global_transform
	var rn := a.get_node_or_null("Rastnase")
	if rn and rn.get_child_count() > 0:
		_k_rast.global_transform = Transform3D(a.global_basis, (rn.get_child(0) as Node3D).global_position)
	var an: bool = zustand() == "fest"
	_k_rast.collision_layer = Feinarbeit.FEIN_LAYER if an and rn else 0


func _process(_d: float) -> void:
	var f := Feinarbeit.aktiv()
	if f and f.ziel == self:
		_folgen()
