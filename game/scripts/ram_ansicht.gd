class_name RamAnsicht
extends Node3D
## Feinarbeit an den vier DIMM-Steckplätzen des Gaming-PC: Halteklammern oben und unten einzeln öffnen
## und schließen, Riegel aufsetzen (Kerbe gegen den Steg im Slot, sonst umdrehen), an beiden Enden
## eindrücken, bis jede Klammer klickt. Nur ein Ende gedrückt = Riegel steht schief, eine Klammer offen
## (GamingPC.ram_lose, Auftrag 1.4). Öffnet man beide Klammern, hebt der Auswerfer den Riegel an, dann
## mit der Hand herausnehmen (GamingPC.ram_ablage). Belegt werden laut Handbuch nur A2 und B2.
## Kind von GamingPC.interior, gleiche Koordinaten: Mainboard-Ebene bei x = −GW/2 + 0,006 (Board-Normale +X,
## zur offenen Seite), Steckplätze entlang z, Riegel 133 mm lang entlang y um y = 0,35.

const SLOTS := {"A1": 0.013, "A2": 0.004, "B1": -0.005, "B2": -0.014}
const MITTE_Y := 0.35
const ENDE := 0.071              ## Abstand Klammer – Slotmitte
const KERBE := 0.004             ## DDR5: Kerbe leicht außermittig (Riegel 133 mm, Steg nicht in der Mitte)

var pc
var klammer_offen := {}          ## "A2:oben" -> bool
var aufgesetzt := {}             ## Slot -> {"zustand", "verdreht"} – Riegel liegt lose auf dem Slot
var gedrueckt := {}              ## Slot -> ["oben", "unten"] bereits eingedrückt (bei aufgesetzt)
var hand := ""                   ## Zustand des Riegels in der Hand ("" = leer, "neu", "ok", "defekt")
var hand_verdreht := true        ## Riegel in der Hand liegt andersherum (Kerbe passt erst nach dem Umdrehen)

var _ix := 0.0
var opener: Clickable = null    ## Zugang in der normalen Ansicht (Ebene 1)
var _klammer_k: Dictionary = {}
var _ende_k: Dictionary = {}
var _slot_k: Dictionary = {}


func setup(p) -> RamAnsicht:
	pc = p
	return self


func _ready() -> void:
	_ix = -GamingPC.GW / 2 + 0.006
	for sn in SLOTS:
		var z: float = SLOTS[sn]
		# Steg im Slot (Kodierung DDR5) und Klammern an beiden Enden
		Build.box(self, Vector3(0.0012, 0.0016, 0.0024), Vector3(_ix + 0.0075, MITTE_Y + KERBE, z), Color(0.02, 0.02, 0.02))
		for ende in ["oben", "unten"]:
			var key: String = "%s:%s" % [sn, ende]
			klammer_offen[key] = false
			var k := _teil(Vector3(0.012, 0.008, 0.007), Vector3(_ix + 0.008, MITTE_Y + (ENDE if ende == "oben" else -ENDE), z))
			Build.box(k, Vector3(0.011, 0.004, 0.0055), Vector3(0.0, 0, 0), Color(0.82, 0.82, 0.8))
			Build.box(k, Vector3(0.003, 0.007, 0.0055), Vector3(0.0045, (0.002 if ende == "oben" else -0.002), 0), Color(0.82, 0.82, 0.8))
			var s: String = sn
			var e: String = ende
			k.prompt_cb = func(_p): return "Halteklammer %s %s (%s) – [E] %s" % [s, e, "offen" if klammer_offen[s + ":" + e] else "zu", "schließen" if klammer_offen[s + ":" + e] else "öffnen"]
			k.on_interact = func(_p): klammer(s, e)
			_klammer_k[key] = k
		# Riegelende zum Eindrücken (liegt über der Klammer auf der Riegeloberkante)
		for ende in ["oben", "unten"]:
			var key: String = "%s:%s" % [sn, ende]
			var ek := _teil(Vector3(0.008, 0.02, 0.008), Vector3(_ix + 0.037, MITTE_Y + (0.055 if ende == "oben" else -0.055), z))
			var s: String = sn
			var e: String = ende
			ek.prompt_cb = func(_p): return _ende_prompt(s, e)
			ek.on_interact = func(_p): druecken(s, e)
			ek.on_alt = func(_p): umdrehen(s)
			_ende_k[key] = ek
		# Slot selbst (Riegel ansetzen bzw. herausnehmen)
		var sk := _teil(Vector3(0.01, 0.09, 0.007), Vector3(_ix + 0.03, MITTE_Y, z))
		var s2: String = sn
		sk.prompt_cb = func(_p): return _slot_prompt(s2)
		sk.on_interact = func(_p): _slot_e(s2)
		sk.on_alt = func(_p): umdrehen(s2)
		_slot_k[sn] = sk
	# Details auf den Riegeln: Speicherchips, Kontaktleiste, Kerbe (gehen mit dem Riegel aus und an)
	for sn in pc._riegel:
		var rg: Node3D = pc._riegel[sn]
		for i in 8:
			var cy := -0.056 + i * 0.016 + (0.003 if i >= 4 else 0.0)
			Build.box(rg, Vector3(0.011, 0.011, 0.0012), Vector3(0.002, cy, -0.0034), Color(0.05, 0.05, 0.06))
		Build.box(rg, Vector3(0.004, 0.06, 0.0062), Vector3(-0.0148, 0.033 + KERBE / 2, 0), Color(0.85, 0.68, 0.25))
		Build.box(rg, Vector3(0.004, 0.064, 0.0062), Vector3(-0.0148, -0.036 + KERBE / 2, 0), Color(0.85, 0.68, 0.25))
	# Zugang aus der normalen Ansicht: Leiste über den Steckplätzen
	var auf := Clickable.new()
	auf.display_name = "DIMM-Steckplätze"
	auf.position = Vector3(_ix + 0.012, MITTE_Y + 0.083, 0.0)
	add_child(auf)
	Build.collider(auf, Vector3(0.024, 0.014, 0.04))
	auf.prompt_cb = func(_p): return "DIMM-Steckplätze A1–B2 – [E] Feinarbeit (Halteklammern, Kerbe, eindrücken)"
	auf.on_interact = func(_p): nahansicht()
	auf.inspect_text = "Vier DIMM-Steckplätze DDR5. Mit zwei Riegeln laut Handbuch A2 und B2 (Dual-Channel).\nJeder Slot hat oben und unten eine Halteklammer; ein Steg im Slot passt nur zur Kerbe des Riegels."
	opener = auf
	_neu()


# ---------------------------------------------------------------- Handgriffe (auch für Tests)

func nahansicht() -> Feinarbeit:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return null
	Game.add_time(3)
	_sync()
	return Feinarbeit.oeffnen(self)


func belegt(slot: String) -> bool:
	return pc.ram_zustand.has(slot) and pc.ram_zustand[slot] != "ab"


func klammer(slot: String, ende: String) -> void:
	_sync()
	var key := "%s:%s" % [slot, ende]
	var war_offen: bool = klammer_offen[key]
	klammer_offen[key] = not war_offen
	Game.add_time(2)
	pc.eingriff.emit("ram")
	if war_offen:
		if belegt(slot) and pc.ram_lose.has(slot) and not klammer_offen["%s:oben" % slot] and not klammer_offen["%s:unten" % slot]:
			pc.ram_einrasten(slot)
		_neu()
		return
	# geöffnet: sitzt ein Riegel, drückt der Auswerfer dieses Ende hoch
	if belegt(slot):
		if klammer_offen["%s:oben" % slot] and klammer_offen["%s:unten" % slot]:
			aufgesetzt[slot] = {"zustand": pc.ram_zustand[slot], "verdreht": false}
			gedrueckt[slot] = []
			pc.ram_lose.erase(slot)
			pc._ram_setzen(slot, "ab")
			_log("Halteklammern %s geöffnet, Riegel ausgeworfen" % slot)
			Game.msg("Beide Klammern offen – der Riegel in %s ist ausgeworfen und liegt lose im Slot." % slot)
		elif not pc.ram_lose.has(slot):
			pc.set_ram_lose(slot, true)
			Game.msg("Klammer %s %s offen – das Ende hebt sich, der Riegel hat keinen Kontakt mehr." % [slot, ende])
	_neu()


## Riegel aus der Hand auf den Slot setzen (Klammern müssen offen sein).
func ansetzen(slot: String) -> bool:
	_sync()
	if hand == "":
		Game.msg("Kein Riegel in der Hand – Werkzeug „Neuer Riegel“ oder „Ausgebauter Riegel“ wählen.")
		return false
	if not slot in ["A2", "B2"]:
		Game.msg("Laut Handbuch zuerst A2 und B2 (Dual-Channel) – %s bleibt frei." % slot)
		return false
	if belegt(slot) or aufgesetzt.has(slot):
		Game.msg("In %s steckt schon ein Riegel." % slot)
		return false
	if not (klammer_offen["%s:oben" % slot] and klammer_offen["%s:unten" % slot]):
		Game.msg("Erst beide Halteklammern von %s öffnen." % slot)
		return false
	aufgesetzt[slot] = {"zustand": hand, "verdreht": hand_verdreht}
	gedrueckt[slot] = []
	pc.eingriff.emit("ram")
	Game.add_time(5)
	if hand_verdreht:
		Game.msg("Der Riegel setzt nicht auf – die Kerbe trifft den Steg im Slot nicht. Umdrehen ([R]).")
	hand = ""
	_neu()
	return true


func umdrehen(slot: String) -> bool:
	if not aufgesetzt.has(slot):
		return false
	aufgesetzt[slot]["verdreht"] = not aufgesetzt[slot]["verdreht"]
	gedrueckt[slot] = []
	Game.add_time(3)
	Game.msg("Riegel umgedreht – Kerbe %s." % ("passt jetzt zum Steg" if not aufgesetzt[slot]["verdreht"] else "wieder auf der falschen Seite"))
	_neu()
	return true


## Ein Ende des aufgesetzten Riegels eindrücken.
func druecken(slot: String, ende: String) -> bool:
	_sync()
	if pc.ram_lose.has(slot) and belegt(slot):
		# ein Ende sitzt schon, das andere steht hoch
		var offen_ende := "oben" if klammer_offen["%s:oben" % slot] else "unten"
		if ende != offen_ende:
			Game.msg("Dieses Ende sitzt schon. Das andere Ende steht noch hoch.")
			return false
		klammer_offen["%s:%s" % [slot, ende]] = false
		pc.eingriff.emit("ram")
		pc.ram_einrasten(slot)
		_neu()
		return true
	if not aufgesetzt.has(slot):
		return false
	if aufgesetzt[slot]["verdreht"]:
		Game.msg("Nicht mit Gewalt: Die Kerbe passt nicht zum Steg. Riegel umdrehen ([R]).")
		_log("RAM %s: verdrehten Riegel gedrückt" % slot)
		return false
	if ende in gedrueckt[slot]:
		return false
	gedrueckt[slot].append(ende)
	klammer_offen["%s:%s" % [slot, ende]] = false
	pc.eingriff.emit("ram")
	Game.add_time(4)
	var z: String = aufgesetzt[slot]["zustand"]
	if gedrueckt[slot].size() == 1:
		aufgesetzt.erase(slot)
		pc._ram_setzen(slot, z)
		pc.set_ram_lose(slot, true)
		Game.msg("Klick – Klammer %s %s zu. Das andere Ende steht noch hoch." % [slot, ende])
	_neu()
	return true


## Riegel aus dem Slot nehmen (nach dem Auswerfen) bzw. Werkzeug „Hand“ auf dem Slot.
func herausnehmen(slot: String) -> bool:
	if not aufgesetzt.has(slot) or hand != "":
		return false
	hand = aufgesetzt[slot]["zustand"]
	hand_verdreht = false
	aufgesetzt.erase(slot)
	gedrueckt.erase(slot)
	pc.ram_ablage.append(hand)
	hand = ""
	Game.add_time(4)
	_log("RAM-Riegel aus %s ausgebaut" % slot)
	Game.msg("Riegel aus %s genommen und auf die ESD-Matte gelegt." % slot)
	_neu()
	return true


## Riegel in die Hand nehmen: "neu" (Ersatzteil) oder "ablage" (zuletzt ausgebaut).
func nehmen(quelle: String) -> bool:
	if hand != "":
		return false
	if quelle == "neu":
		if not (Game.fall and Game.fall.werkzeug.has("DDR5-RAM 16 GB")) or pc._ram_neu_benutzt:
			Game.msg("Kein neuer Riegel zur Hand – Schublade „Ersatzteile“ (DDR5-RAM 16 GB).")
			return false
		pc._ram_neu_benutzt = true
		hand = "neu"
	else:
		if pc.ram_ablage.is_empty():
			Game.msg("Auf der Matte liegt kein ausgebauter Riegel.")
			return false
		hand = pc.ram_ablage.pop_back()
	hand_verdreht = true
	pc.eingriff.emit("ram")
	return true


func _log(t: String) -> void:
	if Game.fall:
		Game.fall.log_event(t)


# ---------------------------------------------------------------- Feinarbeit

func fein_pose() -> Array:
	# schräg von vorn (Gehäusefront −Z) über den Frontlüftern: Riegel von der Seite, Klammern oben und unten
	return [to_global(Vector3(_ix + 0.2, MITTE_Y + 0.07, -0.2)), to_global(Vector3(_ix + 0.02, MITTE_Y, -0.002))]


func fein_fov() -> float:
	return 42.0


func fein_werkzeuge() -> Array:
	return [{"id": "hand", "name": "Hand"}, {"id": "neu", "name": "Neuer Riegel"}, {"id": "ablage", "name": "Ausgebauter Riegel"}]


func fein_titel() -> String:
	return "Arbeitsspeicher DDR5 – Steckplätze A1, A2, B1, B2"


func fein_status() -> String:
	var z: Array = []
	for sn in ["A2", "B2"]:
		var t := "%s: " % sn
		if aufgesetzt.has(sn):
			t += "Riegel liegt lose auf%s" % (" (Kerbe verdreht)" if aufgesetzt[sn]["verdreht"] else "")
		elif not belegt(sn):
			t += "leer"
		elif pc.ram_lose.has(sn):
			t += "Riegel steht schief, eine Klammer offen"
		else:
			t += "eingerastet (%s)" % pc.ram_zustand[sn]
		z.append(t)
	z.append("Auf der Matte: %d ausgebaute Riegel" % pc.ram_ablage.size())
	if hand != "":
		z.append("In der Hand: Riegel (%s)" % hand)
	z.append("Ablauf: beide Klammern öffnen, Riegel mit der Kerbe zum Steg aufsetzen, oben und unten eindrücken, bis es klickt.")
	return "\n".join(z)


func fein_verlassen() -> void:
	if hand != "":
		pc.ram_ablage.append(hand)
		hand = ""
	_neu()


func _wz() -> String:
	var f := Feinarbeit.aktiv()
	return f.werkzeug if f else "hand"


func _slot_prompt(slot: String) -> String:
	var w := _wz()
	if aufgesetzt.has(slot):
		return "Riegel lose in %s – [E] herausnehmen · [R] umdrehen" % slot
	if w in ["neu", "ablage"] and not belegt(slot):
		return "DIMM %s – [E] Riegel aufsetzen" % slot
	return "DIMM %s – %s" % [slot, "belegt" if belegt(slot) else "leer"]


func _slot_e(slot: String) -> void:
	var w := _wz()
	if pc.montage and not belegt(slot) and not aufgesetzt.has(slot):
		pc._ram_e(slot)
		_neu()
		return
	if aufgesetzt.has(slot) and w == "hand":
		herausnehmen(slot)
	elif w in ["neu", "ablage"] and hand == "":
		if nehmen(w):
			ansetzen(slot)
	elif hand != "":
		ansetzen(slot)


func _ende_prompt(slot: String, ende: String) -> String:
	if aufgesetzt.has(slot):
		return "Riegel %s, Ende %s – [E] eindrücken · [R] umdrehen" % [slot, ende]
	if pc.ram_lose.has(slot):
		return "Riegel %s, Ende %s – [E] eindrücken" % [slot, ende]
	return "Riegel %s – sitzt" % slot


## Kleines Teil für die Feinarbeit (Ebene FEIN_LAYER) mit Hervorhebung "hl".
func _teil(groesse: Vector3, pos: Vector3) -> Clickable:
	var c := Clickable.new()
	c.collision_layer = Feinarbeit.FEIN_LAYER
	c.collision_mask = 0
	c.position = pos
	add_child(c)
	Build.collider(c, groesse)
	var hl := Build.box(c, groesse * 1.08, Vector3.ZERO, Color(0.25, 0.65, 1.0))
	hl.material_override = Build.glow(Color(0.25, 0.65, 1.0, 0.35), false)
	hl.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hl.visible = false
	hl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.set_meta("hl", hl)
	return c


## Zustand von außen (Fehler eingebaut, schnelle Handgriffe): loser Riegel = obere Klammer offen,
## fester oder fehlender Riegel = beide zu.
func _sync() -> void:
	for sn in SLOTS:
		if aufgesetzt.has(sn):
			continue
		var o := "%s:oben" % sn
		var u := "%s:unten" % sn
		if belegt(sn) and pc.ram_lose.has(sn):
			if not klammer_offen[o] and not klammer_offen[u]:
				klammer_offen[o] = true
		elif belegt(sn):
			klammer_offen[o] = false
			klammer_offen[u] = false


## Klammern kippen, Riegel an die richtige Stelle (lose = 6 mm höher, verdreht = um 180° gewendet).
func _neu() -> void:
	_sync()
	for key in _klammer_k:
		var k: Clickable = _klammer_k[key]
		var oben: bool = key.ends_with("oben")
		k.rotation_degrees.z = ((-35.0 if oben else 35.0) if klammer_offen[key] else 0.0)
	for sn in SLOTS:
		var sichtbar: bool = belegt(sn) or aufgesetzt.has(sn)
		for e in ["oben", "unten"]:
			(_ende_k["%s:%s" % [sn, e]] as Clickable).collision_layer = Feinarbeit.FEIN_LAYER if sichtbar else 0
	for sn in ["A2", "B2"]:
		var rg: Node3D = pc._riegel.get(sn)
		if rg == null:
			continue
		if aufgesetzt.has(sn):
			for c in rg.get_children():
				if c is MeshInstance3D:
					c.visible = true
			rg.position.x = _ix + 0.021 + 0.006
			rg.rotation_degrees = Vector3(180 if aufgesetzt[sn]["verdreht"] else 0, 0, 0)
		else:
			rg.rotation_degrees = Vector3.ZERO
			pc.set_ram_lose(sn, pc.ram_lose.has(sn) and belegt(sn))
			for c in rg.get_children():
				if c is MeshInstance3D:
					c.visible = belegt(sn)
	var f := Feinarbeit.aktiv()
	if f and f.ziel == self:
		f.aktualisieren()
