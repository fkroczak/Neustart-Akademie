class_name ServerHw
extends Node3D
## Hardware des Rackservers RS-220 (Kapitel 7, ab 7.3): Teleskopschienen (Server nach vorn herausziehen),
## Gehäusedeckel, zwei CPUs mit je vier DIMM-Steckplätzen (A1–A4 an CPU 1, B1–B4 an CPU 2), Ein-/Aus-Taste,
## POST mit Speicherprüfung (nur DDR4 RDIMM ECC; UDIMM = Systemhalt), Bestückungsregeln (je CPU A1/B1 zuerst,
## beide CPUs gleich), Ersatzteilkarton mit Modulen (ESD-Beutel) und ESD-Armband auf dem Schrank.
## Wird als Kind des Serverschranks angelegt und hängt sich an dessen Servergehäuse (ServerRack.server_box):
## lokale Koordinaten = Gehäuse (Ursprung Mitte Frontblende, +Z in den Schrank, Breite 0,44 m, 2 HE).
## Vier Hot-Swap-Lüftermodule (orange Griffe = im Betrieb tauschbar, 7.4): Deckel im Betrieb nur, wenn der Fall es
## erlaubt (server_deckel_im_betrieb()); nach THERMO_SEK offenem Deckel schaltet der Server zum Schutz ab.
## Fall-Hooks: server_zustand(z), server_dimm(slot, modul_alt, modul_neu), server_deckel(offen, erlaubt),
## server_luefter(nr_index, alt, neu), server_deckel_im_betrieb().

const AUSZUG := 0.6            ## Teleskopschienen: Weg nach vorn (m)
const POST_SEK := 90.0         ## Serverstart mit Speichertraining (stark verkürzt)
const SLOTS := ["A1", "A2", "A3", "A4", "B1", "B2", "B3", "B4"]
const THERMO_SEK := 120.0      ## offener Deckel im Betrieb: danach thermische Schutzabschaltung (Luftführung fehlt)
const DREHZAHL := 8400         ## U/min je Lüfter im Normalbetrieb (fehlt einer: die anderen drehen hoch)
const MODULE := {
	"rdimm16": {"gb": 16, "typ": "RDIMM", "aufkleber": "16GB 2Rx8 PC4-3200AA-RB2-12", "farbe": Color(0.12, 0.5, 0.25)},
	"rdimm32": {"gb": 32, "typ": "RDIMM", "aufkleber": "32GB 2Rx8 PC4-3200AA-RB2-12", "farbe": Color(0.12, 0.5, 0.25)},
	"udimm32": {"gb": 32, "typ": "UDIMM", "aufkleber": "32GB 2Rx8 PC4-3200AA-EB1-11", "farbe": Color(0.1, 0.3, 0.45)},
}
const H := 2 * ServerRack.HE - 0.003
const B := ServerRack.PANEL_W - 0.04
const T := 0.5

var zustand := "an"            ## "aus", "post", "an", "halt" (POST angehalten)
var bestueckung := {}          ## Steckplatz -> Modulschlüssel oder ""
var vorrat: Array = []         ## Module im Ersatzteilkarton (ESD-Beutel)
var luefter: Array = ["ok", "ok", "ok", "ok"]   ## Lüfter 1–4 (von vorn links): "ok", "defekt", "leer"
var luefter_vorrat := 0        ## Ersatz-Lüftermodule im Karton
var luefter_alt := 0           ## ausgebaute Module im Karton (zur RMA)
var ereignisse: Array = []     ## [Uhrzeit, Text] für die Fernwartung
var _offen_t := 0.0
var _luefter_knoten: Array = []
var ausgezogen := false
var deckel_offen := false
var _post_t := 0.0
var _rack: ServerRack
var _box: Node3D
var _koerper: MeshInstance3D
var _innen: Node3D
var _deckel: Clickable
var _deckel_form: CollisionShape3D
var _module: Dictionary = {}   ## Steckplatz -> MeshInstance3D (Modul)
var _slot_klick: Dictionary = {}
var _led_power: MeshInstance3D
var _led_status: MeshInstance3D
var karton: Clickable
var esd: EsdArmband
var _tw: Tween


func baue(rack: ServerRack) -> void:
	_rack = rack
	_box = rack.server_box
	_koerper = rack.server_body
	_box.add_child(self)
	if _rack.server_led:
		_rack.server_led.visible = false
	for s in SLOTS:
		bestueckung[s] = ""
	_innenleben()
	_front()
	_karton_und_esd()
	_aktualisieren()


func bauteil_name() -> String:
	return "Server Kronwerk RS-220"


# ---------------------------------------------------------------- Aufbau

func _innenleben() -> void:
	_innen = Node3D.new()
	add_child(_innen)
	var grau := Color(0.32, 0.33, 0.35)
	Build.box(_innen, Vector3(B, 0.003, T), Vector3(0, -H / 2 + 0.0015, T / 2), grau)
	for x in [-B / 2 + 0.0015, B / 2 - 0.0015]:
		Build.box(_innen, Vector3(0.003, H, T), Vector3(x, 0, T / 2), grau)
	Build.box(_innen, Vector3(B, H, 0.003), Vector3(0, 0, T), grau)
	# Mainboard
	Build.box(_innen, Vector3(B - 0.02, 0.002, 0.3), Vector3(0, -H / 2 + 0.004, 0.27), Color(0.08, 0.2, 0.12))
	# Laufwerkskäfig vorn, Lüfterwand
	Build.box(_innen, Vector3(B - 0.01, H - 0.006, 0.075), Vector3(0, 0, 0.04), Color(0.18, 0.18, 0.2))
	for i in 4:
		var x := 0.15 - i * 0.1   # von vorn gesehen links Lüfter 1 (lokal +X = links)
		var c := Clickable.new()
		c.display_name = "Lüftermodul %d" % (i + 1)
		c.position = Vector3(x, -0.01, 0.11)
		_innen.add_child(c)
		var teile: Array = []
		teile.append(Build.box(c, Vector3(0.08, 0.06, 0.04), Vector3.ZERO, Color(0.1, 0.1, 0.11)))
		var rotor := Build.cylinder(c, 0.026, 0.006, Vector3(0, 0, -0.021), Color(0.05, 0.05, 0.05), true)
		teile.append(rotor)
		teile.append(Build.box(c, Vector3(0.03, 0.006, 0.012), Vector3(0, 0.033, 0), Color(0.9, 0.45, 0.15)))
		var nr := Build.label(c, str(i + 1), Vector3(-0.025, 0.0305, 0), 22, Color(0.95, 0.95, 0.95), 0.0004)
		nr.rotation_degrees.x = -90
		nr.rotation_degrees.z = 180
		teile.append(nr)
		var led := Build.led(c, Vector3(0.028, 0.031, -0.012), 0.003)
		teile.append(led)
		Build.collider(c, Vector3(0.08, 0.065, 0.04))
		var idx := i
		c.prompt_cb = func(_p): return _luefter_prompt(idx)
		c.on_interact = func(_p): luefter_benutzen(idx)
		c.inspect_cb = func(): return "Lüftermodul %d (Hot-Swap, oranger Griff = im laufenden Betrieb tauschbar): %s, %d U/min.\nLED gelb = Lüfterfehler. Mit offenem Deckel fehlt die Luftführung – zügig arbeiten (Schutzabschaltung nach etwa 2 min)." % [idx + 1, {"ok": "in Ordnung", "defekt": "DEFEKT", "leer": "nicht gesteckt"}[luefter[idx]], drehzahl(idx)]
		_luefter_knoten.append({"c": c, "rotor": rotor, "teile": teile, "led": led})
	# zwei CPUs mit Passivkühlern
	for x in [0.1, -0.1]:
		Build.box(_innen, Vector3(0.085, 0.05, 0.09), Vector3(x, -H / 2 + 0.03, 0.22), Color(0.6, 0.62, 0.65))
		for k in 9:
			Build.box(_innen, Vector3(0.085, 0.002, 0.09), Vector3(x, -H / 2 + 0.057 - k * 0.0035, 0.22), Color(0.7, 0.72, 0.75))
		var l := Build.label(_innen, "CPU %d" % (1 if x > 0 else 2), Vector3(x, -H / 2 + 0.0565, 0.22), 28, Color(0.2, 0.2, 0.22), 0.0005)
		l.rotation_degrees.x = -90
		l.rotation_degrees.z = 180
	# Netzteile hinten (redundant, 2 × 800 W)
	for x in [0.13, 0.04]:
		Build.box(_innen, Vector3(0.075, 0.04, 0.12), Vector3(x, -H / 2 + 0.022, 0.43), Color(0.2, 0.2, 0.22))
	# DIMM-Steckplätze: je CPU links und rechts zwei, Module längs zur Luftströmung (Z)
	for i in SLOTS.size():
		var s: String = SLOTS[i]
		var cpu_x := 0.1 if i < 4 else -0.1
		var j := i % 4
		var x: float = cpu_x + [0.055, 0.067, -0.055, -0.067][j] * (1.0 if i < 4 else -1.0)
		var c := Clickable.new()
		c.display_name = "DIMM-Steckplatz %s" % s
		c.position = Vector3(x, -H / 2 + 0.004, 0.22)
		_innen.add_child(c)
		Build.box(c, Vector3(0.006, 0.007, 0.135), Vector3(0, 0.0035, 0), Color(0.05, 0.05, 0.06) if j % 2 == 0 else Color(0.85, 0.85, 0.85))
		for z in [-0.07, 0.07]:
			Build.box(c, Vector3(0.007, 0.01, 0.004), Vector3(0, 0.005, z), Color(0.9, 0.9, 0.9))
		var m := Build.box(c, Vector3(0.004, 0.031, 0.133), Vector3(0, 0.0225, 0), Color(0.1, 0.4, 0.2))
		Build.box(m, Vector3(0.0045, 0.012, 0.05), Vector3(0, 0.004, 0.02), Color(0.92, 0.92, 0.9))
		Build.box(m, Vector3(0.0045, 0.002, 0.133), Vector3(0, 0.0165, 0), Color(0.75, 0.6, 0.2))
		_module[s] = m
		var lab := Build.label(c, s, Vector3(0.006, 0.009, 0.075), 18, Color(0.95, 0.95, 0.95), 0.00035)
		lab.rotation_degrees.x = -90
		lab.rotation_degrees.z = 180
		Build.collider(c, Vector3(0.008, 0.04, 0.14), Vector3(0, 0.02, 0))
		c.prompt_cb = func(_p): return _slot_prompt(s)
		c.on_interact = func(_p): slot_benutzen(s)
		c.inspect_cb = func(): return _slot_info(s)
		_slot_klick[s] = c
	# Deckel (nur ausgezogen erreichbar)
	_deckel = Clickable.new()
	_deckel.display_name = "Gehäusedeckel RS-220"
	_deckel.position = Vector3(0, H / 2, T / 2)
	add_child(_deckel)
	_deckel_form = Build.collider(_deckel, Vector3(B, 0.006, T))
	_deckel.prompt_cb = func(_p): return "Gehäusedeckel – [E] %s" % ("aufsetzen" if deckel_offen else "abnehmen (Verriegelung oben)")
	_deckel.on_interact = func(_p): deckel_umschalten()
	_deckel.inspect_text = "Deckel des 2-HE-Servers mit Verriegelungshebel. Ein Gehäuseschalter (Intrusion) meldet das Öffnen an die Fernwartung.\nNur bei ausgeschaltetem Server öffnen: Netzteile liefern auch aus noch Standby-Strom, deshalb ESD-Armband."


func _front() -> void:
	_led_power = Build.led(self, Vector3(0.2, 0.025, -0.007), 0.004)
	_led_status = Build.led(self, Vector3(0.185, 0.025, -0.007), 0.004)
	var l := Build.label(self, "PWR  STATUS", Vector3(0.19, 0.012, -0.0065), 14, Color(0.8, 0.8, 0.8), 0.0004)
	l.rotation_degrees.y = 180
	for x in [B / 2 + 0.012, -B / 2 - 0.012]:
		Build.box(self, Vector3(0.008, 0.06, 0.012), Vector3(x, 0, -0.01), Color(0.6, 0.6, 0.62))
	var front: Clickable = _box as Clickable
	front.prompt_cb = func(_p): return "Server RS-220 (%s) – [E] %s · [R] Ein-/Aus-Taste drücken" % [_zustand_text(), "einschieben" if ausgezogen else "auf Schienen herausziehen"]
	front.on_interact = func(_p): schienen_umschalten()
	front.on_alt = func(_p): taste()
	front.inspect_cb = func(): return "2-HE-Rackserver RS-220 (Dateiablage fs01), Zustand: %s.\nTeleskopschienen: Der Server lässt sich nach vorn herausziehen, um den Deckel abzunehmen (RAM, Lüfter). Kabel hinten laufen im Kabelarm mit.\nLED STATUS: blau = in Ordnung, gelb blinkend = Fehler (Details in der Fernwartung)." % _zustand_text()


func _karton_und_esd() -> void:
	karton = Clickable.new()
	karton.display_name = "Ersatzteilkarton (Server)"
	karton.position = Vector3(-0.15, ServerRack.H, -0.15)
	_rack.add_child(karton)
	Build.box(karton, Vector3(0.16, 0.05, 0.12), Vector3(0, 0.025, 0), Color(0.62, 0.48, 0.3))
	Build.box(karton, Vector3(0.12, 0.003, 0.05), Vector3(0, 0.051, 0), Color(0.55, 0.55, 0.6))
	Build.collider(karton, Vector3(0.16, 0.06, 0.12), Vector3(0, 0.03, 0))
	karton.prompt_cb = func(_p): return "Ersatzteilkarton – %s · [F] Aufkleber lesen" % _vorrat_text()
	karton.inspect_cb = func(): return _karton_info()
	esd = EsdArmband.new()
	esd.position = Vector3(0.16, ServerRack.H, -0.2)
	_rack.add_child(esd)


func _exit_tree() -> void:
	if is_instance_valid(karton):
		karton.queue_free()
	if is_instance_valid(esd):
		if EsdArmband._traeger == esd:
			EsdArmband.zuruecksetzen()
		esd.queue_free()
	if is_instance_valid(_koerper):
		_koerper.visible = true
	if is_instance_valid(_rack) and _rack.server_led:
		_rack.server_led.visible = true
	if _box is Clickable:
		var front: Clickable = _box
		front.prompt_cb = Callable()
		front.on_interact = Callable()
		front.on_alt = Callable()
		front.inspect_cb = Callable()
		_box.position.z = ServerRack.RAIL_Z


# ---------------------------------------------------------------- Texte

func _zustand_text() -> String:
	return {"aus": "aus", "post": "startet", "an": "läuft", "halt": "Start angehalten"}[zustand]


func _slot_prompt(s: String) -> String:
	var m: String = bestueckung[s]
	if m == "":
		return "DIMM-Steckplatz %s (leer) – [E] Modul einsetzen · [F] Nahansicht" % s
	return "DIMM-Steckplatz %s (%d GB) – [E] Modul entnehmen · [F] Aufkleber lesen" % [s, MODULE[m]["gb"]]


func _slot_info(s: String) -> String:
	var m: String = bestueckung[s]
	var t := "Steckplatz %s an CPU %d. Bestückung je CPU: zuerst die weißen Plätze A1/A2 bzw. B1/B2, dann A3/A4 bzw. B3/B4 – beide CPUs gleich.\n" % [s, 1 if s.begins_with("A") else 2]
	if m == "":
		return t + "Leer."
	return t + "Modul-Aufkleber: %s\n%s" % [MODULE[m]["aufkleber"], _code_erklaerung()]


func _code_erklaerung() -> String:
	return "Aufkleber lesen (JEDEC): 2Rx8 = zwei Ranks, x8-Chips; PC4-3200AA = DDR4-3200. Buchstabe danach: R = Registered (RDIMM), E = ECC ungepuffert (UDIMM), U = ungepuffert ohne ECC. Der RS-220 unterstützt nur RDIMM."


func _vorrat_text() -> String:
	var lf := ("%d× Lüftermodul" % luefter_vorrat) if luefter_vorrat > 0 else ""
	if vorrat.is_empty():
		return lf if lf != "" else "leer"
	var n := {}
	for m in vorrat:
		n[m] = n.get(m, 0) + 1
	var teile: Array = []
	for m in n:
		teile.append("%d× %d GB" % [n[m], MODULE[m]["gb"]])
	if lf != "":
		teile.append(lf)
	return ", ".join(teile)


func _karton_info() -> String:
	var t := "Ersatzteilkarton im ESD-Beutel. Inhalt:\n"
	if luefter_vorrat + luefter_alt > 0:
		t += "  %d× Lüftermodul (Hot-Swap) neu, %d× ausgebaut (RMA)\n" % [luefter_vorrat, luefter_alt]
	if vorrat.is_empty():
		if luefter_vorrat + luefter_alt == 0:
			t += "(leer)\n"
		return t
	for m in vorrat:
		t += "  %s\n" % MODULE[m]["aufkleber"]
	return t + _code_erklaerung()


# ---------------------------------------------------------------- Bedienung

func schienen_umschalten() -> void:
	if deckel_offen:
		Game.msg("Erst den Deckel aufsetzen, dann den Server einschieben.")
		return
	ausgezogen = not ausgezogen
	Game.add_time(20)
	if _tw:
		_tw.kill()
	_tw = create_tween()
	_tw.tween_property(_box, "position:z", ServerRack.RAIL_Z - (AUSZUG if ausgezogen else 0.0), 0.6)
	Game.msg("Server auf den Teleskopschienen %s." % ("herausgezogen, Schienen eingerastet" if ausgezogen else "eingeschoben und verriegelt"))
	if Game.fall:
		Game.fall.log_event("Server %s" % ("auf Schienen herausgezogen" if ausgezogen else "eingeschoben"))
	_aktualisieren()


func deckel_umschalten() -> void:
	if not ausgezogen:
		return
	if not deckel_offen and zustand != "aus" and _im_betrieb_erlaubt():
		deckel_offen = true
		_offen_t = 0.0
		Game.add_time(15)
		ereignis("Gehäuse geöffnet (Intrusion) im laufenden Betrieb")
		Game.msg("Deckel im laufenden Betrieb abgenommen – Gehäuseschalter meldet das. Zügig arbeiten, ohne Deckel fehlt die Luftführung.")
		if Game.fall:
			Game.fall.log_event("Gehäusedeckel im laufenden Betrieb abgenommen")
			if Game.fall.has_method("server_deckel"):
				Game.fall.server_deckel(true, true)
		_aktualisieren()
		return
	if not deckel_offen and zustand != "aus":
		Game.msg("Der Server läuft. Erst herunterfahren – Gehäuseschalter und Standby-Strom.")
		if Game.fall and Game.fall.has_method("server_deckel"):
			Game.fall.server_deckel(true, false)
		return
	deckel_offen = not deckel_offen
	Game.add_time(15)
	if Game.fall:
		Game.fall.log_event("Gehäusedeckel %s" % ("abgenommen" if deckel_offen else "aufgesetzt"))
		if Game.fall.has_method("server_deckel"):
			Game.fall.server_deckel(deckel_offen, true)
	_aktualisieren()


func _im_betrieb_erlaubt() -> bool:
	return Game.fall != null and Game.fall.has_method("server_deckel_im_betrieb") and Game.fall.server_deckel_im_betrieb()


func ereignis(t: String) -> void:
	ereignisse.append([Game.fall.mmss(Game.fall.game_time) if Game.fall else "", t])


func drehzahl(i: int) -> int:
	if zustand not in ["post", "an"] or luefter[i] != "ok":
		return 0
	var gut := luefter.count("ok")
	return DREHZAHL if gut == 4 else int(DREHZAHL * 1.35)


func _luefter_prompt(i: int) -> String:
	var t := "Lüftermodul %d (%s)" % [i + 1, {"ok": "läuft" if zustand == "an" else "ok", "defekt": "LED gelb", "leer": "leer"}[luefter[i]]]
	if luefter[i] == "leer":
		return t + " – [E] Ersatzmodul einsetzen · [F] Nahansicht"
	return t + " – [E] am orangen Griff herausziehen · [F] Nahansicht"


func luefter_benutzen(i: int) -> void:
	if not deckel_offen:
		return
	var alt: String = luefter[i]
	if alt != "leer":
		luefter[i] = "leer"
		if alt == "defekt":
			luefter_alt += 1
		else:
			luefter_vorrat += 1
		Game.add_time(10)
		Game.msg("Lüftermodul %d herausgezogen." % (i + 1))
		if zustand == "an":
			ereignis("Lüfter %d: entfernt" % (i + 1))
	elif luefter_vorrat > 0:
		luefter_vorrat -= 1
		luefter[i] = "ok"
		Game.add_time(10)
		Game.msg("Lüftermodul %d eingesetzt – rastet ein, dreht sofort an." % (i + 1) if zustand == "an" else "Lüftermodul %d eingesetzt." % (i + 1))
		if zustand == "an":
			ereignis("Lüfter %d: eingesetzt, %d U/min, Redundanz %s" % [i + 1, drehzahl(i), "wiederhergestellt" if luefter.count("ok") == 4 else "eingeschränkt"])
	else:
		Game.msg("Kein Ersatz-Lüftermodul im Karton.")
		return
	if Game.fall and Game.fall.has_method("server_luefter"):
		Game.fall.server_luefter(i, alt, luefter[i])
	_aktualisieren()


func slot_benutzen(s: String) -> void:
	if not deckel_offen:
		return
	if zustand != "aus":
		Game.msg("Arbeitsspeicher nur bei ausgeschaltetem Server tauschen.")
		return
	if bestueckung[s] != "":
		entnehmen(s)
	elif vorrat.is_empty():
		Game.msg("Der Ersatzteilkarton ist leer.")
	else:
		var arten: Array = []
		for m in vorrat:
			if m not in arten:
				arten.append(m)
		if arten.size() == 1:
			einsetzen(s, arten[0])
			return
		var opts: Array = []
		for m in arten:
			opts.append([MODULE[m]["aufkleber"], func():
				Game.hud.close_dialog()
				einsetzen(s, m)])
		opts.append(["Abbrechen", Game.hud.close_dialog])
		Game.hud.show_dialog("Steckplatz %s" % s, "Welches Modul aus dem Karton einsetzen? Aufkleber:", opts, "", "Arbeitsspeicher")


func entnehmen(s: String) -> void:
	var m: String = bestueckung[s]
	if m == "" or not deckel_offen:
		return
	bestueckung[s] = ""
	vorrat.append(m)
	Game.add_time(20)
	Game.msg("Rasthebel auf: Modul %s aus %s entnommen, in den ESD-Beutel." % [MODULE[m]["aufkleber"], s])
	if Game.fall and Game.fall.has_method("server_dimm"):
		Game.fall.server_dimm(s, m, "")
	_aktualisieren()


func einsetzen(s: String, m: String) -> void:
	if bestueckung[s] != "" or m not in vorrat or not deckel_offen:
		return
	vorrat.erase(m)
	bestueckung[s] = m
	Game.add_time(25)
	Game.msg("Modul in %s eingesetzt, Rasthebel beidseitig eingerastet." % s)
	if Game.fall and Game.fall.has_method("server_dimm"):
		Game.fall.server_dimm(s, "", m)
	_aktualisieren()


## Ein-/Aus-Taste vorn: aus -> Start; läuft -> ordnungsgemäß herunterfahren (ACPI); angehalten -> sofort aus.
func taste() -> void:
	match zustand:
		"aus":
			einschalten()
		"an":
			herunterfahren()
		_:
			ausschalten()


func einschalten() -> void:
	if zustand != "aus":
		return
	if deckel_offen:
		Game.msg("Bei offenem Deckel verweigert der Server den Start (Gehäuseschalter).")
		return
	_post_t = 0.0
	_setze("post")


func herunterfahren() -> void:
	if zustand == "an":
		Game.add_time(60)
		if Game.fall:
			Game.fall.log_event("Server ordnungsgemäß heruntergefahren")
	_setze("aus")


func ausschalten() -> void:
	if zustand != "aus" and Game.fall:
		Game.fall.log_event("Server hart ausgeschaltet (%s)" % _zustand_text())
	_setze("aus")


func _setze(z: String) -> void:
	zustand = z
	if Game.fall and Game.fall.has_method("server_zustand"):
		Game.fall.server_zustand(z)
	_aktualisieren()


func _process(delta: float) -> void:
	if zustand == "post":
		_post_t += delta * Game.speed
		if _post_t >= POST_SEK:
			_setze("halt" if not post_fehler().is_empty() else "an")
	if zustand == "halt" or zustand == "an" and (warnungen().size() > 0 or luefter.count("ok") < 4):
		Build.set_led(_led_status, fmod(Time.get_ticks_msec() / 400.0, 2.0) < 1.0, Color(1.0, 0.7, 0.1))
	if _innen.visible and zustand != "aus":
		for i in 4:
			if luefter[i] == "ok":
				_luefter_knoten[i]["rotor"].rotate_z(delta * 30.0)
	if zustand == "an" and deckel_offen:
		_offen_t += delta * Game.speed
		if _offen_t >= THERMO_SEK:
			ereignis("Thermische Schutzabschaltung: Gehäuse offen, Luftführung fehlt (CPU 1 96 °C)")
			Game.msg("Der Server schaltet sich ab: thermischer Schutz – der Deckel war zu lange offen.")
			if Game.fall and Game.fall.has_method("server_thermik"):
				Game.fall.server_thermik()
			_setze("aus")


func vorspulen() -> void:
	if zustand == "post":
		_post_t = POST_SEK


# ---------------------------------------------------------------- Prüfungen

## Fehler, die den POST anhalten (nicht unterstützter Modultyp).
func post_fehler() -> Array:
	var f: Array = []
	for s in SLOTS:
		var m: String = bestueckung[s]
		if m != "" and MODULE[m]["typ"] != "RDIMM":
			f.append(s)
	return f


## Hinweise der Speicherbestückung (Server startet trotzdem).
func warnungen() -> Array:
	var w: Array = []
	for cpu in ["A", "B"]:
		var belegt: Array = []
		for k in 4:
			belegt.append(bestueckung["%s%d" % [cpu, k + 1]] != "")
		for k in 3:
			if not belegt[k] and belegt[k + 1]:
				w.append("Bestückung CPU %d: %s%d vor %s%d belegen" % [1 if cpu == "A" else 2, cpu, k + 1, cpu, k + 2])
				break
	if gb_cpu("A") != gb_cpu("B"):
		w.append("Speicher ungleich verteilt: CPU 1 %d GB, CPU 2 %d GB" % [gb_cpu("A"), gb_cpu("B")])
	return w


func gb_cpu(cpu: String) -> int:
	var n := 0
	for s in SLOTS:
		if s.begins_with(cpu) and bestueckung[s] != "":
			n += MODULE[bestueckung[s]]["gb"]
	return n


func gb() -> int:
	return gb_cpu("A") + gb_cpu("B")


func _aktualisieren() -> void:
	_koerper.visible = not deckel_offen
	_innen.visible = deckel_offen
	for s in SLOTS:
		var m: String = bestueckung[s]
		_module[s].visible = m != ""
		if m != "":
			var mat := StandardMaterial3D.new()
			mat.albedo_color = MODULE[m]["farbe"]
			_module[s].material_override = mat
		var c: Clickable = _slot_klick[s]
		c.collision_layer = 1 if deckel_offen else 0
	for i in 4:
		var k: Dictionary = _luefter_knoten[i]
		for t in k["teile"]:
			t.visible = luefter[i] != "leer"
		Build.set_led(k["led"], luefter[i] == "defekt", Color(1.0, 0.65, 0.1))
		k["c"].collision_layer = 1 if deckel_offen else 0
	_deckel.collision_layer = 1 if ausgezogen else 0
	# offen: Griffleiste nur über dem Laufwerkskäfig, damit die DIMM-Steckplätze erreichbar bleiben
	(_deckel_form.shape as BoxShape3D).size = Vector3(B, 0.02, 0.08) if deckel_offen else Vector3(B, 0.006, T)
	_deckel.position = Vector3(0, H / 2, 0.04 if deckel_offen else T / 2)
	Build.set_led(_led_power, zustand in ["post", "an", "halt"], Color(0.3, 0.7, 1.0))
	Build.set_led(_led_status, zustand == "an" and warnungen().is_empty() and luefter.count("ok") == 4, Color(0.3, 0.7, 1.0))
