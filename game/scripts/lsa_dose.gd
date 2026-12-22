class_name LsaDose
extends Node3D
## RJ45-Keystone-Modul Cat 6A mit LSA-Klemmen (IDC) auf der Werkbank, am Ende eines fest verlegten
## S/FTP-Verlegekabels aus dem Brüstungskanal (Auftrag 5.11). Aufgelegt wird in der Feinarbeit-Ansicht:
## Mantel abmanteln (Markierung wählen), Schirmgeflecht zurücklegen, Paarfolien kürzen, Paare aufdrillen,
## jede Ader nach Farbcode in ihre Klemme legen und mit dem LSA-Anlegewerkzeug eindrücken (schneidet den
## Überstand ab, die Isolierung bleibt dran), Schirm mit Kabelbinder auf den Schirmbügel, Staubkappe, Modul
## in die Dose einrasten. Die Gegenseite im Patchpanel ist nach T568B aufgelegt; wiremap() vergleicht.
## Fachliches: Entdrillung höchstens 13 mm (ANSI/TIA-568, Kategorie 5e und höher), Schirm 360° am Bügel,
## T568A an einem Ende und T568B am anderen = gekreuzte Paare 1/2 und 3/6 (geht dank Auto-MDIX, ist aber
## falsch dokumentiert). Lokal: Ursprung = Unterseite Modulmitte auf der Matte, RJ45-Öffnung nach −Z (zum
## Spieler), Kabel kommt von +Z, LSA-Block oben (+Y); lokal +X = links aus Spielersicht.

const MARKEN := [20, 25, 30, 35, 40, 45, 50]   ## Abmantellängen in mm (Markierungen am Kabelende)
const REICHWEITE := [30, 26, 22, 18]           ## mm Abmantellänge, die eine Klemme (vorn … hinten) braucht
const ENTDRILL_MAX := 13.0
const RESERVE := 2                             ## so oft lässt sich das Kabelende abschneiden und neu beginnen

const C_WEISS := Color(0.94, 0.94, 0.9)
const PAARE := [
	{"name": "blau", "farbe": Color(0.12, 0.3, 0.85)},
	{"name": "orange", "farbe": Color(1.0, 0.5, 0.06)},
	{"name": "grün", "farbe": Color(0.1, 0.58, 0.22)},
	{"name": "braun", "farbe": Color(0.42, 0.24, 0.1)},
]
## Ader i: Paar i / 2, gerade = weiß mit Farbring
const B_PIN := [5, 4, 1, 2, 3, 6, 7, 8]
const A_PIN := [5, 4, 3, 6, 1, 2, 7, 8]
## Klemmen: Pin -> [Reihe (+1 links, −1 rechts), Position vorn … hinten]
const KLEMMEN := {1: [1, 0], 2: [1, 1], 3: [1, 2], 6: [1, 3], 4: [-1, 0], 5: [-1, 1], 7: [-1, 2], 8: [-1, 3]}
const KREUZ := {1: 3, 2: 6, 3: 1, 6: 2}

const S := Vector3(0, 0.0105, 0.012)           ## Mantelende im Schirmbügel
const OBEN := 0.024                            ## Oberkante LSA-Block
const KABEL_R := 0.00375
const ADER_R := 0.0006

var bezeichnung := "WB3-4"
var jack: Port = null              ## Dose im Brüstungskanal, die das Modul aufnimmt
var mantel_mm := 0                 ## 0 = noch nicht abgemantelt
var geflecht_zurueck := false
var folie_ab := false
var paar_offen := [false, false, false, false]
var ader_klemme := [0, 0, 0, 0, 0, 0, 0, 0]   ## Pin, in dem die Ader liegt (0 = lose)
var ader_gedrueckt := [false, false, false, false, false, false, false, false]
var kabelbinder := false
var kappe := false
var eingesetzt := false
var hand := -1                     ## Ader in der Hand (Index) oder −1
var reserve := RESERVE
var neu_aufgelegt := 0             ## Adern, die nach dem Eindrücken wieder herausgezogen wurden

var griff: Clickable               ## Zugriff im normalen Spiel (Ebene 1)
var _adern_mi: MeshInstance3D
var _mat: StandardMaterial3D
var _marken: Array = []
var _paar_k: Array = []
var _ader_k: Array = []
var _klemme_k: Dictionary = {}
var _mantel_k: Clickable
var _kappe_k: Clickable
var _koerper_k: Clickable
var _oeffnung: MeshInstance3D
var _entriegeln: Clickable
var _kanal_kabel: MeshInstance3D
var _st: SurfaceTool
var _vi := 0


func _ready() -> void:
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.55
	griff = Clickable.new()
	griff.display_name = "Datendose %s (Keystone-Modul)" % bezeichnung
	add_child(griff)
	Build.collider(griff, Vector3(0.08, 0.045, 0.09), Vector3(0, 0.022, 0.0))
	griff.prompt_cb = func(_p): return _griff_prompt()
	griff.on_interact = func(_p): nahansicht()
	griff.inspect_cb = func(): return _inspect()
	_modul()
	_teile()
	_adern_mi = MeshInstance3D.new()
	griff.add_child(_adern_mi)
	_kanal_kabel = MeshInstance3D.new()
	add_child(_kanal_kabel)
	_neu_bauen()


## Dose im Kanal verbinden: bis zum Einsetzen bleibt dort nur die leere Öffnung.
func an_dose(j: Port) -> void:
	jack = j
	jack.set_meta("dose", self)
	jack.visible = false
	jack.collision_layer = 0
	_oeffnung = Build.box(j.get_parent(), Vector3(0.016, 0.02, 0.003), j.position + Vector3(0, -0.006, 0), Color(0.05, 0.05, 0.05))
	# Entriegelung unter der Buchse: Modul wieder ausrasten (z. B. zum Neuauflegen)
	_entriegeln = Clickable.new()
	_entriegeln.display_name = "Datendose %s" % bezeichnung
	_entriegeln.position = j.position + Vector3(0, -0.026, -0.004)
	j.get_parent().add_child(_entriegeln)
	Build.box(_entriegeln, Vector3(0.012, 0.004, 0.003), Vector3.ZERO, Color(0.82, 0.82, 0.8))
	Build.collider(_entriegeln, Vector3(0.03, 0.012, 0.012))
	_entriegeln.prompt_cb = func(_p): return "Datendose %s (selbst aufgelegt) – [R] Modul ausrasten und herausnehmen" % bezeichnung
	_entriegeln.on_alt = func(_p): ausbauen()
	_entriegeln.inspect_cb = func(): return _inspect()
	_neu_bauen()


# ---------------------------------------------------------------- Zustand und Messung

func ader_name(i: int) -> String:
	var p: String = PAARE[i / 2]["name"]
	return ("weiß-" + p) if i % 2 == 0 else p


## Ader, die in Pin p liegt, oder −1.
func ader_in(p: int) -> int:
	return ader_klemme.find(p)


func entdrillung() -> float:
	return 0.0 if mantel_mm == 0 else 6.0 + maxf(0.0, mantel_mm - 35.0)


func alle_gedrueckt() -> bool:
	for i in 8:
		if ader_klemme[i] == 0 or not ader_gedrueckt[i]:
			return false
	return true


func schirm_ok() -> bool:
	return geflecht_zurueck and kabelbinder


## Belegung gegen die Gegenseite (Patchpanel, T568B): {offen, vertauscht, gekreuzt, norm}.
## norm: "B" (1:1), "A" (gekreuzte Paare 1/2 und 3/6) oder "" (vertauscht / unvollständig).
func wiremap() -> Dictionary:
	var abbild := {}
	var offen: Array = []
	for i in 8:
		if ader_klemme[i] != 0 and ader_gedrueckt[i]:
			abbild[ader_klemme[i]] = B_PIN[i]
	for p in range(1, 9):
		if not abbild.has(p) and not p in offen:
			offen.append(p)
		if not abbild.values().has(p) and not p in offen:
			offen.append(p)
	offen.sort()
	var vertauscht: Array = []
	var kreuz := true
	for p in abbild:
		if abbild[p] != p:
			vertauscht.append(p)
		if abbild[p] != KREUZ.get(p, p):
			kreuz = false
	vertauscht.sort()
	var norm := ""
	if offen.is_empty() and vertauscht.is_empty():
		norm = "B"
	elif offen.is_empty() and kreuz:
		norm = "A"
	return {"offen": offen, "vertauscht": vertauscht, "gekreuzt": norm == "A", "norm": norm}


## Ausgehandelte Geschwindigkeit über diese Dose: 1000, 100 (nur Paar 4/5 oder 7/8 gestört) oder 0.
## Gekreuzte Paare (T568A gegen T568B) gleicht Auto-MDIX aus.
func mbit() -> int:
	if not eingesetzt:
		return 0
	var w := wiremap()
	if w["norm"] != "":
		return 1000
	var fehler: Array = w["offen"].duplicate()
	fehler.append_array(w["vertauscht"])
	for p in fehler:
		if p in [1, 2, 3, 6]:
			return 0
	return 100


func messprotokoll() -> String:
	var w := wiremap()
	var t := "Dose %s: " % bezeichnung
	if w["norm"] == "B":
		t += "Belegung 1:1 (T568B wie Patchpanel)"
	elif w["norm"] == "A":
		t += "Paare 1/2 und 3/6 gekreuzt (Dose T568A, Patchpanel T568B)"
	else:
		var teile: Array = []
		if not w["offen"].is_empty():
			teile.append("offen: " + ", ".join(w["offen"].map(func(p): return str(p))))
		if not w["vertauscht"].is_empty():
			teile.append("vertauscht: " + ", ".join(w["vertauscht"].map(func(p): return str(p))))
		t += "; ".join(teile)
	t += " · Entdrillung %d mm%s · Schirm %s" % [roundi(entdrillung()), "" if entdrillung() <= ENTDRILL_MAX else " (zu lang)", "aufgelegt" if schirm_ok() else "nicht aufgelegt"]
	return t


# ---------------------------------------------------------------- Handgriffe (auch für Tests)

func nahansicht() -> Feinarbeit:
	if eingesetzt:
		Game.msg("Das Modul sitzt in der Dose %s. Zum Prüfen ein Patchkabel einstecken." % bezeichnung)
		return null
	Game.add_time(3)
	return Feinarbeit.oeffnen(self)


func abmanteln(mm: int) -> bool:
	if mantel_mm != 0:
		Game.msg("Der Mantel ist schon ab (%d mm)." % mantel_mm)
		return false
	mantel_mm = mm
	Game.add_time(20)
	_log("Mantel %d mm abgemantelt" % mm)
	if mm < REICHWEITE[0]:
		Game.msg("Abgemantelt: %d mm. Knapp – die vorderen Klemmen erreicht man damit vielleicht nicht." % mm)
	elif entdrillung() > ENTDRILL_MAX:
		Game.msg("Abgemantelt: %d mm. Reichlich – die Paare bleiben auf langer Strecke unverdrillt." % mm)
	else:
		Game.msg("Abgemantelt: %d mm. Schirmgeflecht und Paarfolien liegen frei." % mm)
	_neu_bauen()
	return true


## Kabelende abschneiden und von vorn beginnen (kostet Kabelreserve).
func kuerzen() -> bool:
	if mantel_mm == 0:
		Game.msg("Das Kabelende ist noch unbearbeitet.")
		return false
	if reserve <= 0:
		Game.msg("Keine Kabelreserve mehr im Kanal – weiter kürzen geht nicht.")
		return false
	reserve -= 1
	mantel_mm = 0
	geflecht_zurueck = false
	folie_ab = false
	paar_offen = [false, false, false, false]
	ader_klemme = [0, 0, 0, 0, 0, 0, 0, 0]
	ader_gedrueckt = [false, false, false, false, false, false, false, false]
	kabelbinder = false
	kappe = false
	hand = -1
	Game.add_time(30)
	_log("Kabelende abgeschnitten, neu begonnen (Reserve %d)" % reserve)
	Game.msg("Kabelende abgeschnitten. Noch %d× Reserve im Kanal." % reserve)
	_neu_bauen()
	return true


func geflecht() -> bool:
	if mantel_mm == 0 or geflecht_zurueck:
		return false
	geflecht_zurueck = true
	Game.add_time(15)
	Game.msg("Schirmgeflecht über den Mantel zurückgestülpt.")
	_neu_bauen()
	return true


func folien() -> bool:
	if mantel_mm == 0:
		return false
	if not geflecht_zurueck:
		Game.msg("Erst das Schirmgeflecht zurücklegen, sonst schneidest du es mit ab.")
		return false
	if folie_ab:
		return false
	folie_ab = true
	Game.add_time(20)
	Game.msg("Paarfolien gekürzt, die vier Paare liegen frei.")
	_neu_bauen()
	return true


func aufdrillen(paar: int) -> bool:
	if not folie_ab or paar_offen[paar]:
		return false
	paar_offen[paar] = true
	Game.add_time(5)
	_neu_bauen()
	return true


func nehmen(ader: int) -> bool:
	if not paar_offen[ader / 2] or ader_klemme[ader] != 0:
		return false
	hand = ader
	Game.add_time(1)
	_neu_bauen()
	return true


## Ader aus der Hand in Pin p legen (noch ohne Kontakt).
func einlegen(p: int) -> bool:
	if hand < 0:
		Game.msg("Nimm zuerst eine Ader in die Hand (Hand, Linksklick auf das Aderende).")
		return false
	if ader_in(p) >= 0:
		Game.msg("In der Klemme liegt schon die Ader %s." % ader_name(ader_in(p)))
		return false
	var pos: int = KLEMMEN[p][1]
	if mantel_mm < REICHWEITE[pos]:
		Game.msg("Die Ader reicht nicht bis zu dieser Klemme – zu kurz abgemantelt. Kabelende kürzen und neu abmanteln.")
		return false
	ader_klemme[hand] = p
	ader_gedrueckt[hand] = false
	hand = -1
	Game.add_time(4)
	_neu_bauen()
	return true


func druecken(p: int) -> bool:
	var a := ader_in(p)
	if a < 0:
		Game.msg("Leere Klemme – das Werkzeug schneidet nur Luft.")
		return false
	if ader_gedrueckt[a]:
		Game.msg("Ader %s ist schon aufgelegt." % ader_name(a))
		return false
	ader_gedrueckt[a] = true
	Game.add_time(4)
	_neu_bauen()
	return true


## Ader wieder aus der Klemme ziehen (nach dem Eindrücken nur einmal sinnvoll, die Klemme ist dann vorgespannt).
func herausnehmen(p: int) -> bool:
	var a := ader_in(p)
	if a < 0 or kappe:
		return false
	if ader_gedrueckt[a]:
		neu_aufgelegt += 1
		_log("Ader %s aus Klemme %d gezogen" % [ader_name(a), p])
	ader_klemme[a] = 0
	ader_gedrueckt[a] = false
	Game.add_time(6)
	_neu_bauen()
	return true


func binder() -> bool:
	if mantel_mm == 0 or kabelbinder:
		return false
	kabelbinder = true
	Game.add_time(10)
	Game.msg("Kabelbinder sitzt am Schirmbügel%s." % (" – Geflecht hat 360° Kontakt" if geflecht_zurueck else ", aber ohne Schirmgeflecht darunter"))
	_neu_bauen()
	return true


func kappe_auf() -> bool:
	if kappe:
		return false
	if not alle_gedrueckt():
		Game.msg("Erst alle acht Adern auflegen und eindrücken.")
		return false
	kappe = true
	Game.add_time(5)
	_neu_bauen()
	return true


func kappe_ab() -> bool:
	if not kappe or eingesetzt:
		return false
	kappe = false
	Game.add_time(3)
	_neu_bauen()
	return true


## Modul in die Dose im Brüstungskanal einrasten.
func einsetzen() -> bool:
	if eingesetzt:
		return false
	if not kappe:
		Game.msg("Erst die Staubkappe auf die Klemmen setzen.")
		return false
	eingesetzt = true
	hand = -1
	Game.add_time(30)
	_log("Modul in Dose %s eingesetzt – %s" % [bezeichnung, messprotokoll()])
	Game.msg("Modul in die Dose %s eingerastet." % bezeichnung)
	if jack:
		jack.visible = true
		jack.collision_layer = 1
	if _oeffnung:
		_oeffnung.visible = false
	var f := Feinarbeit.aktiv()
	if f and f.ziel == self:
		f.schliessen()
	_neu_bauen()
	return true


## Modul wieder aus der Dose nehmen (nur ohne Patchkabel).
func ausbauen() -> bool:
	if not eingesetzt:
		return false
	if jack and jack.plug != null:
		Game.msg("Erst das Patchkabel aus der Dose %s ziehen." % bezeichnung)
		return false
	eingesetzt = false
	kappe = false
	Game.add_time(20)
	_log("Modul aus Dose %s ausgerastet" % bezeichnung)
	Game.msg("Modul ausgerastet, es liegt wieder auf der Matte. Staubkappe ab.")
	if jack:
		jack.visible = false
		jack.collision_layer = 0
	if _oeffnung:
		_oeffnung.visible = true
	_neu_bauen()
	return true


func _log(t: String) -> void:
	if Game.fall:
		Game.fall.log_event(t)


# ---------------------------------------------------------------- Feinarbeit

func fein_pose() -> Array:
	return [to_global(Vector3(0.0, 0.13, -0.065)), to_global(Vector3(0, 0.016, 0.006))]


func fein_werkzeuge() -> Array:
	return [{"id": "hand", "name": "Hand"}, {"id": "abmantler", "name": "Abmantler"},
		{"id": "seitenschneider", "name": "Seitenschneider"}, {"id": "lsa", "name": "LSA-Werkzeug"},
		{"id": "binder", "name": "Kabelbinder"}]


func fein_titel() -> String:
	return "Datendose %s auflegen (Cat 6A, Patchpanel nach T568B)" % bezeichnung


func fein_status() -> String:
	var z: Array = []
	z.append(_haken(mantel_mm > 0) + "Mantel abmanteln (Markierung am Kabelende)" + (" – %d mm" % mantel_mm if mantel_mm > 0 else ""))
	z.append(_haken(geflecht_zurueck) + "Schirmgeflecht zurücklegen (Hand am Mantelende)")
	z.append(_haken(folie_ab) + "Paarfolien kürzen (Seitenschneider)")
	var n := 0
	for i in 8:
		if ader_klemme[i] != 0 and ader_gedrueckt[i]:
			n += 1
	z.append(_haken(n == 8) + "Adern nach Farbcode einlegen und eindrücken: %d / 8" % n)
	z.append(_haken(kabelbinder) + "Schirm mit Kabelbinder auf den Bügel")
	z.append(_haken(kappe) + "Staubkappe aufsetzen, Modul einsetzen")
	if hand >= 0:
		z.append("In der Hand: Ader %s" % ader_name(hand))
	if mantel_mm > 0:
		z.append("Entdrillung etwa %d mm (höchstens 13) · Reserve %d×" % [roundi(entdrillung()), reserve])
	return "\n".join(z)


func fein_verlassen() -> void:
	hand = -1
	_neu_bauen()


func _haken(ok: bool) -> String:
	return "[x] " if ok else "[ ] "


func _wz() -> String:
	var f := Feinarbeit.aktiv()
	return f.werkzeug if f else "hand"


func _griff_prompt() -> String:
	if eingesetzt:
		return "Datendose %s – Modul eingesetzt" % bezeichnung
	return "Datendose %s (Keystone-Modul, offen) – [E] Adern auflegen (Nahansicht)" % bezeichnung


func _inspect() -> String:
	var t := "Keystone-Modul Cat 6A, geschirmt, mit LSA-Klemmen (Schneid-Klemm-Kontakte). Das S/FTP-Verlegekabel kommt fest verlegt aus dem Kanal, die Gegenseite liegt im Patchpanel nach T568B auf.\n"
	t += "Farbcode T568B: 1 weiß-orange, 2 orange, 3 weiß-grün, 4 blau, 5 weiß-blau, 6 grün, 7 weiß-braun, 8 braun. Die Klemmen tragen zwei Farbreihen: A (oben) und B (unten).\n"
	t += "LSA heißt: Ader nicht abisolieren, das Werkzeug drückt sie zwischen die Messer, die durch die Isolierung schneiden. Paare höchstens 13 mm aufdrillen."
	if mantel_mm > 0:
		t += "\n\nStand: " + messprotokoll()
	return t


# ---------------------------------------------------------------- Aufbau

func _klemme_pos(p: int) -> Vector3:
	var k: Array = KLEMMEN[p]
	return Vector3(0.0055 * k[0], OBEN, -0.009 + k[1] * 0.0048)


func _modul() -> void:
	var metall := Color(0.7, 0.72, 0.74)
	# Druckguss-Gehäuse 15 × 16 × 32 mm, RJ45-Öffnung vorn
	Build.box(griff, Vector3(0.015, 0.016, 0.032), Vector3(0, 0.008, 0), metall)
	Build.box(griff, Vector3(0.0118, 0.0085, 0.002), Vector3(0, 0.008, -0.0155), Color(0.04, 0.04, 0.04))
	Build.box(griff, Vector3(0.006, 0.003, 0.002), Vector3(0, 0.0135, -0.0155), Color(0.04, 0.04, 0.04))
	# Rastnase oben vorn
	Build.box(griff, Vector3(0.008, 0.0015, 0.004), Vector3(0, 0.0165, -0.013), metall.darkened(0.15))
	# LSA-Block (weißer Kunststoff) mit zwei Klemmreihen
	Build.box(griff, Vector3(0.0165, 0.008, 0.02), Vector3(0, 0.02, -0.002), Color(0.93, 0.93, 0.9))
	Build.box(griff, Vector3(0.003, 0.0012, 0.019), Vector3(0, OBEN + 0.0006, -0.002), Color(0.75, 0.75, 0.72))
	# Schirmbügel hinter dem Block
	Build.box(griff, Vector3(0.012, 0.003, 0.009), Vector3(0, 0.0052, 0.019), metall.darkened(0.1))
	for sx in [-1, 1]:
		Build.box(griff, Vector3(0.0012, 0.009, 0.009), Vector3(sx * 0.0052, 0.0095, 0.019), metall.darkened(0.1))
	for reihe in [1, -1]:
		for ab in [["A", 0.0066], ["B", 0.004]]:
			var l := Build.label(griff, ab[0], Vector3(reihe * ab[1], OBEN + 0.0002, -0.0118), 16, Color(0.25, 0.25, 0.25), 0.00008)
			l.rotation_degrees = Vector3(-90, 180, 0)
	_koerper_k = _teil(Vector3(0.016, 0.014, 0.03), Vector3(0, 0.008, 0))
	_koerper_k.prompt_cb = func(_p): return "Keystone-Modul – [E] in die Dose %s einsetzen" % bezeichnung if _wz() == "hand" else "Keystone-Modul"
	_koerper_k.on_interact = func(_p):
		if _wz() == "hand":
			einsetzen()


func _teile() -> void:
	# Klemmen mit Farbmarken A (oben) und B (unten) an der Außenseite
	for p in KLEMMEN:
		var pos := _klemme_pos(p)
		var reihe: int = KLEMMEN[p][0]
		var k := _teil(Vector3(0.007, 0.004, 0.0038), pos + Vector3(reihe * 0.0005, 0.0005, 0))
		for dz in [-0.00045, 0.00045]:
			Build.box(k, Vector3(0.005, 0.0012, 0.00035), Vector3(reihe * 0.0005, -0.0005, dz), Color(0.85, 0.66, 0.25))
		Build.box(k, Vector3(0.0052, 0.0006, 0.0005), Vector3(reihe * 0.0005, -0.0004, 0), Color(0.08, 0.08, 0.08))
		# Farbcode auf der Oberseite hinter dem Schlitz: A außen, B innen
		_marke(griff, Vector3(reihe * 0.0066, OBEN + 0.0001, pos.z + 0.0019), A_PIN.find(p))
		_marke(griff, Vector3(reihe * 0.0040, OBEN + 0.0001, pos.z + 0.0019), B_PIN.find(p))
		var pin: int = p
		k.prompt_cb = func(_pl): return _klemme_prompt(pin)
		k.on_interact = func(_pl): _klemme_klick(pin)
		k.on_alt = func(_pl): herausnehmen(pin)
		_klemme_k[p] = k
	# Markierungen am unbearbeiteten Kabelende (neben dem Modul)
	for mm in MARKEN:
		var m := _teil(Vector3(0.009, 0.0035, 0.0028), Vector3(-0.024, 0.0075, -0.03 + mm / 1000.0))
		Build.box(m, Vector3(0.0078, 0.0004, 0.0005), Vector3(0, 0, 0), Color(0.08, 0.08, 0.08))
		var lab := Build.label(m, str(mm), Vector3(-0.0068, 0.0002, 0), 16, Color(0.92, 0.92, 0.9), 0.00012)
		lab.rotation_degrees = Vector3(-90, 180, 0)
		var w: int = mm
		m.prompt_cb = func(_p): return ("Markierung %d mm – [E] hier abmanteln" % w) if _wz() == "abmantler" else ("Markierung %d mm vom Kabelende (Abmantler wählen)" % w)
		m.on_interact = func(_p):
			if _wz() == "abmantler":
				abmanteln(w)
		_marken.append(m)
	# Mantelende im Schirmbügel
	_mantel_k = _teil(Vector3(0.012, 0.012, 0.012), Vector3(0, 0.0105, 0.018))
	_mantel_k.prompt_cb = func(_p): return _mantel_prompt()
	_mantel_k.on_interact = func(_p): _mantel_klick()
	_mantel_k.on_alt = func(_p):
		if _wz() == "seitenschneider":
			kuerzen()
	# Paare und Adern (Kollider wandern mit dem Aufbau)
	for i in 4:
		var pk := _teil(Vector3(0.0045, 0.0045, 0.0045), Vector3.ZERO)
		var ix: int = i
		pk.prompt_cb = func(_p): return "Paar %s – [E] aufdrillen" % PAARE[ix]["name"] if _wz() == "hand" else "Paar %s (Hand wählen)" % PAARE[ix]["name"]
		pk.on_interact = func(_p):
			if _wz() == "hand":
				aufdrillen(ix)
		_paar_k.append(pk)
	for i in 8:
		var ak := _teil(Vector3(0.0032, 0.0032, 0.0032), Vector3.ZERO)
		var ix: int = i
		ak.prompt_cb = func(_p): return "Ader %s – [E] in die Hand nehmen" % ader_name(ix) if _wz() == "hand" else "Ader %s" % ader_name(ix)
		ak.on_interact = func(_p):
			if _wz() == "hand":
				nehmen(ix)
		_ader_k.append(ak)
	# Staubkappe
	_kappe_k = _teil(Vector3(0.019, 0.006, 0.022), Vector3(0.026, 0.003, 0.0))
	Build.box(_kappe_k, Vector3(0.019, 0.006, 0.022), Vector3.ZERO, Color(0.85, 0.85, 0.82))
	Build.box(_kappe_k, Vector3(0.014, 0.0008, 0.017), Vector3(0, 0.0032, 0), Color(0.75, 0.75, 0.72))
	_kappe_k.prompt_cb = func(_p): return "Staubkappe – [E] aufsetzen · [R] abnehmen"
	_kappe_k.on_interact = func(_p): kappe_auf()
	_kappe_k.on_alt = func(_p): kappe_ab()


func _marke(k: Node3D, pos: Vector3, ader: int) -> void:
	var f: Color = PAARE[ader / 2]["farbe"]
	Build.box(k, Vector3(0.0019, 0.0003, 0.0013), pos, C_WEISS if ader % 2 == 0 else f)
	if ader % 2 == 0:
		Build.box(k, Vector3(0.0006, 0.00035, 0.0013), pos, f)


## Kleines Teil für die Feinarbeit (Ebene FEIN_LAYER) mit Hervorhebung "hl".
func _teil(groesse: Vector3, pos: Vector3) -> Clickable:
	var c := Clickable.new()
	c.collision_layer = Feinarbeit.FEIN_LAYER
	c.collision_mask = 0
	c.position = pos
	griff.add_child(c)
	Build.collider(c, groesse)
	var hl := Build.box(c, groesse * 1.08, Vector3.ZERO, Color(0.25, 0.65, 1.0))
	hl.material_override = Build.glow(Color(0.25, 0.65, 1.0, 0.35), false)
	hl.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hl.visible = false
	hl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.set_meta("hl", hl)
	return c


func _an(c: Clickable, an: bool) -> void:
	c.collision_layer = Feinarbeit.FEIN_LAYER if an else 0
	if not an:
		(c.get_meta("hl") as MeshInstance3D).visible = false


func _klemme_prompt(p: int) -> String:
	var a := ader_in(p)
	var farben := "A %s · B %s" % [ader_name(A_PIN.find(p)), ader_name(B_PIN.find(p))]
	var t := "Klemme (%s)" % farben
	match _wz():
		"hand":
			if a >= 0:
				return t + " – Ader %s%s · [R] herausziehen" % [ader_name(a), " aufgelegt" if ader_gedrueckt[a] else " eingelegt"]
			if hand >= 0:
				return t + " – [E] Ader %s einlegen" % ader_name(hand)
			return t + " – frei"
		"lsa":
			if a >= 0 and not ader_gedrueckt[a]:
				return t + " – [E] Ader %s eindrücken und abschneiden" % ader_name(a)
			return t + (" – Ader %s aufgelegt" % ader_name(a) if a >= 0 else " – frei")
	return t


func _klemme_klick(p: int) -> void:
	match _wz():
		"hand":
			einlegen(p)
		"lsa":
			druecken(p)


func _mantel_prompt() -> String:
	if mantel_mm == 0:
		return "Kabelende (Mantel noch drauf) – Abmantler an einer Markierung ansetzen"
	match _wz():
		"hand":
			return "Mantelende – [E] Schirmgeflecht zurücklegen" if not geflecht_zurueck else "Mantelende – Geflecht zurückgelegt"
		"seitenschneider":
			return "Mantelende – [E] Paarfolien kürzen · [R] Kabelende abschneiden (neu beginnen)"
		"binder":
			return "Schirmbügel – [E] Kabelbinder über das Geflecht"
	return "Mantelende (%d mm abgemantelt)" % mantel_mm


func _mantel_klick() -> void:
	match _wz():
		"hand":
			geflecht()
		"seitenschneider":
			folien()
		"binder":
			binder()


# ---------------------------------------------------------------- Geometrie (wird bei jedem Zustandswechsel neu gebaut)

const Q_PAAR := [Vector3(-0.0038, 0.0315, 0.0005), Vector3(0.0038, 0.0315, -0.0015), Vector3(0.0038, 0.0315, 0.0045), Vector3(-0.0038, 0.0315, 0.0055)]
const AUS_PAAR := [Vector3(-1, 0.2, -0.5), Vector3(1, 0.2, -0.7), Vector3(1, 0.2, 0.3), Vector3(-1, 0.2, 0.6)]


func _neu_bauen() -> void:
	if _adern_mi == null:
		return
	var sichtbar := not eingesetzt
	if _entriegeln:
		_entriegeln.visible = eingesetzt
		_entriegeln.collision_layer = 1 if eingesetzt else 0
	griff.visible = sichtbar
	griff.collision_layer = 1 if sichtbar else 0
	_kabel_kanal(sichtbar)
	for m in _marken:
		m.visible = mantel_mm == 0
		_an(m, mantel_mm == 0 and sichtbar)
	_an(_mantel_k, sichtbar)
	_an(_koerper_k, sichtbar and kappe)
	_an(_kappe_k, sichtbar)
	_kappe_k.position = Vector3(0, OBEN + 0.003, -0.002) if kappe else Vector3(0.026, 0.003, 0.0)
	for p in _klemme_k:
		_an(_klemme_k[p], sichtbar and mantel_mm > 0 and not kappe)

	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_vi = 0
	# Mantel: vom Kanal (+Z) über die Matte bis zum Schirmbügel bzw. unbearbeitet neben das Modul
	var orange := Color(0.95, 0.55, 0.12)
	if mantel_mm == 0:
		_rohr(_kurve([Vector3(-0.0, 0.004, 0.12), Vector3(-0.018, 0.004, 0.06), Vector3(-0.024, 0.004, 0.02), Vector3(-0.024, 0.004, -0.03)]), KABEL_R, [orange])
	else:
		_rohr(_kurve([Vector3(0.0, 0.004, 0.12), Vector3(0, 0.005, 0.06), Vector3(0, 0.0095, 0.03), S]), KABEL_R, [orange])
		var silber := Color(0.78, 0.78, 0.8)
		if geflecht_zurueck:
			_rohr(_kurve([S + Vector3(0, 0, 0.0005), S + Vector3(0, 0, 0.011)]), KABEL_R + 0.0004, [silber, silber.darkened(0.25)], 0.0012)
		else:
			_rohr(_kurve([S, S + Vector3(0, 0.0005, -0.006)]), KABEL_R - 0.0006, [silber, silber.darkened(0.25)], 0.0012)
		if kabelbinder:
			_rohr(_kurve([S + Vector3(0, 0, 0.0055), S + Vector3(0, 0, 0.0085)]), KABEL_R + 0.0009, [Color(0.06, 0.06, 0.06)])
		for i in 4:
			_paar(i)
	_adern_mi.mesh = _st.commit()
	_adern_mi.material_override = _mat
	if _adern_mi.mesh:
		_adern_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _kabel_kanal(sichtbar: bool) -> void:
	# Kabel aus dem Kanal (Dose) herunter bis zur Matte vor dem Modul
	if jack == null:
		_kanal_kabel.visible = false
		return
	_kanal_kabel.visible = sichtbar
	if _kanal_kabel.mesh != null:
		return
	var st := _st
	var vi := _vi
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_vi = 0
	var j := to_local(jack.global_position)
	# hinter dem Kabeltester vorbei (Werkbank lokal z ≈ 0,3)
	_rohr(_kurve([j + Vector3(0, -0.04, -0.01), j + Vector3(0.03, -0.08, -0.02), Vector3(j.x + 0.05, 0.004, j.z - 0.04), Vector3(j.x * 0.45, 0.004, j.z - 0.04), Vector3(0, 0.004, 0.22), Vector3(0, 0.004, 0.12)]), KABEL_R, [Color(0.95, 0.55, 0.12)])
	_kanal_kabel.mesh = _st.commit()
	_kanal_kabel.material_override = _mat
	_st = st
	_vi = vi


## Paar i: verdrillt aus dem Mantel bis zum Aufteilpunkt, danach zwei Einzeladern (lose oder in der Klemme).
func _paar(i: int) -> void:
	var q: Vector3 = Q_PAAR[i]
	var aus: Vector3 = (AUS_PAAR[i] as Vector3).normalized()
	var hoch := S + Vector3(0, 0.012, -0.0015)
	var mitte: PackedVector3Array
	if not paar_offen[i]:
		mitte = _kurve([S, hoch, q, q + aus * 0.007])
	else:
		mitte = _kurve([S, hoch, q])
	var rahmen := _rahmen(mitte)
	var weg := 0.0
	var helix: Array = [PackedVector3Array(), PackedVector3Array()]
	for k in mitte.size():
		if k > 0:
			weg += mitte[k].distance_to(mitte[k - 1])
		var phi := TAU * weg / 0.012
		for w in 2:
			var ph := phi + PI * w
			helix[w].append(mitte[k] + (rahmen[k][0] * cos(ph) + rahmen[k][1] * sin(ph)) * ADER_R)
	if not folie_ab:
		_rohr(mitte, ADER_R * 2.2, [Color(0.82, 0.82, 0.86), Color(0.7, 0.7, 0.74)], 0.003)
	var ende := mitte[mitte.size() - 1]
	_an(_paar_k[i], folie_ab and not paar_offen[i] and not kappe and not eingesetzt)
	_paar_k[i].position = ende
	for w in 2:
		var ader := i * 2 + w
		var pts: PackedVector3Array = helix[w]
		var farben := _farben(ader)
		var k_ader: Clickable = _ader_k[ader]
		if not paar_offen[i]:
			_an(k_ader, false)
			_rohr(pts, ADER_R, farben)
			continue
		var p: int = ader_klemme[ader]
		var ziel: PackedVector3Array
		var seite := aus.cross(Vector3.UP).normalized() * (0.0032 if w == 0 else -0.0032)
		if p == 0:
			var lose := q + aus * 0.007 + seite + Vector3(0, 0.004 if ader == hand else 0.0015, 0)
			ziel = _kurve([q, q + aus * 0.003 + seite * 0.5, lose])
			_an(k_ader, not kappe and not eingesetzt)
			k_ader.position = lose
			if ader == hand:
				(k_ader.get_meta("hl") as MeshInstance3D).visible = true
		else:
			_an(k_ader, false)
			var kp := _klemme_pos(p)
			var reihe: int = KLEMMEN[p][0]
			var innen := Vector3(reihe * 0.0018, OBEN + 0.0007, kp.z)
			var aussen := Vector3(reihe * 0.0086, OBEN + 0.0007, kp.z)
			var punkte := [q, q.lerp(innen, 0.5) + Vector3(0, 0.003, 0), innen, aussen]
			if not ader_gedrueckt[ader]:
				# Überstand hängt außen herunter, die Ader liegt oben auf den Messern
				punkte[2] = innen + Vector3(0, 0.0012, 0)
				punkte[3] = aussen + Vector3(0, 0.0012, 0)
				punkte.append(aussen + Vector3(reihe * 0.0018, -0.0035, 0))
			else:
				punkte[2] = innen + Vector3(0, -0.0005, 0)
				punkte[3] = aussen + Vector3(0, -0.0005, 0)
			ziel = _kurve(punkte)
		var alles := PackedVector3Array(pts)
		for k in range(1, ziel.size()):
			alles.append(ziel[k])
		_rohr(alles, ADER_R, farben)


## Farbfolge entlang der Ader: Vollfarbe oder weiß mit Farbringen (alle 4 mm ein Ring).
func _farben(ader: int) -> Array:
	var f: Color = PAARE[ader / 2]["farbe"]
	if ader % 2 == 1:
		return [f]
	return [C_WEISS, C_WEISS, f]


func _kurve(pts: Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in pts.size() - 1:
		var p0: Vector3 = pts[maxi(i - 1, 0)]
		var p1: Vector3 = pts[i]
		var p2: Vector3 = pts[i + 1]
		var p3: Vector3 = pts[mini(i + 2, pts.size() - 1)]
		var m := maxi(2, ceili(p1.distance_to(p2) / 0.0008))
		for k in m:
			out.append(p1.cubic_interpolate(p2, p0, p3, float(k) / m))
	out.append(pts[pts.size() - 1])
	return out


## Parallel Transport: [n, b] je Stützpunkt.
func _rahmen(k: PackedVector3Array) -> Array:
	var r: Array = []
	var t0: Vector3 = (k[mini(1, k.size() - 1)] - k[0]).normalized()
	var n := t0.cross(Vector3.UP)
	if n.length() < 0.01:
		n = t0.cross(Vector3.RIGHT)
	n = n.normalized()
	var t_alt := t0
	for i in k.size():
		var t: Vector3 = (k[mini(i + 1, k.size() - 1)] - k[maxi(i - 1, 0)]).normalized()
		if t.length() < 0.5:
			t = t_alt
		var ax := t_alt.cross(t)
		if ax.length() > 1e-6:
			n = n.rotated(ax.normalized(), t_alt.signed_angle_to(t, ax.normalized()))
		n = (n - t * n.dot(t)).normalized()
		r.append([n, t.cross(n)])
		t_alt = t
	return r


## Rohr entlang der Punkte; farben wechseln alle band Meter (Ringel, Geflecht-Struktur).
func _rohr(k: PackedVector3Array, r: float, farben: Array, band := 0.0013) -> void:
	if k.size() < 2:
		return
	var seg := 6 if r < 0.001 else 12
	var rahmen := _rahmen(k)
	var basis := _vi
	var weg := 0.0
	for i in k.size():
		if i > 0:
			weg += k[i].distance_to(k[i - 1])
		var c: Color = farben[int(weg / band) % farben.size()]
		var n: Vector3 = rahmen[i][0]
		var b: Vector3 = rahmen[i][1]
		for j in seg:
			var w := TAU * j / seg
			var d := n * cos(w) + b * sin(w)
			_st.set_color(c)
			_st.set_normal(d)
			_st.add_vertex(k[i] + d * r)
	for i in k.size() - 1:
		for j in seg:
			var a0 := basis + i * seg + j
			var a1 := basis + i * seg + (j + 1) % seg
			_st.add_index(a0)
			_st.add_index(a0 + seg)
			_st.add_index(a1)
			_st.add_index(a1)
			_st.add_index(a0 + seg)
			_st.add_index(a1 + seg)
	_vi = basis + k.size() * seg
