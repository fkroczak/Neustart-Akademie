class_name UsvBatterie
extends Node3D
## Batteriefach der Online-USV im Serverschrank (Auftrag 7.7): Frontblende links, dahinter das Batteriepack
## (4 × 12 V / 9 Ah in Reihe = 48 V, etwa 12 kg). Online-USV: Das Pack ist im laufenden Betrieb tauschbar, die Last
## bleibt am Netz (ohne Pack keine Überbrückung bei Netzausfall). Nach dem Tausch löscht erst ein bestandener
## Selbsttest die Meldung „Batterie ersetzen“. Weboberfläche der Netzwerkkarte (https://10.99.0.6) über den
## Werkstatt-PC. Ein-/Aus-Taste (E 4 s halten) schaltet die USV und damit den ganzen Schrank ab (Falle).
## Koordinaten: Kind von ServerRack.ups_box (Mitte der Front, Front nach -Z, Blick von vorn: +X links).

const FACH_X := 0.155
const FACH_B := 0.14
const PACK_T := 0.3

var rack: ServerRack
var blende_ab := false
var pack := "alt"              ## "alt" (verbraucht), "leer", "neu"
var vorrat := 1                ## neue Packs im Karton vor dem Schrank
var alt_ausgebaut := false
var selbsttest := "fehlgeschlagen"   ## Ergebnis des letzten Selbsttests: "fehlgeschlagen", "bestanden", "" (keiner seit Tausch)
var alarm_stumm := false
var install_datum := "11/2021"
var aus := false               ## USV ausgeschaltet: Schrank stromlos
var protokoll: Array = [
	["15.12.2026 05:00", "Selbsttest bestanden, Batteriekapazität 61 %"],
	["22.12.2026 05:00", "Selbsttest FEHLGESCHLAGEN – Batterie ersetzen"],
	["22.12.2026 05:00", "Alarm: Batterie ersetzen (akustischer Alarm alle 30 s)"],
]

var _blende: Clickable
var _pack: Clickable
var _altpack: Node3D
var _schacht: MeshInstance3D
var _karton: Clickable
var _box_alt: Array = []       ## Callables der USV-Front, für _exit_tree


func baue(r: ServerRack) -> void:
	rack = r
	var box := r.ups_box
	box.add_child(self)
	var h := 2 * ServerRack.HE - 0.004
	# leerer Schacht (sichtbar ohne Pack)
	_schacht = Build.box(self, Vector3(FACH_B - 0.006, h - 0.006, 0.002), Vector3(FACH_X, 0, -0.0045), Color(0.015, 0.015, 0.018))
	# Batteriepack hinter der Blende
	_pack = Clickable.new()
	_pack.display_name = "Batteriepack der USV"
	_pack.position = Vector3(FACH_X, 0, 0.003)
	add_child(_pack)
	Build.box(_pack, Vector3(FACH_B - 0.01, h - 0.012, PACK_T), Vector3(0, 0, PACK_T / 2), Color(0.16, 0.16, 0.17))
	Build.box(_pack, Vector3(0.07, 0.012, 0.012), Vector3(0, 0.0, -0.006), Color(0.3, 0.3, 0.32))   # Griff
	var pl := Build.label(_pack, "48 V", Vector3(-0.045, 0.02, -0.001), 20, Color(0.9, 0.85, 0.3), 0.0004)
	pl.rotation_degrees.y = 180
	Build.box(_pack, Vector3(0.02, 0.012, 0.01), Vector3(0.05, -0.02, -0.004), Color(0.75, 0.15, 0.12))   # Batteriestecker
	Build.collider(_pack, Vector3(FACH_B - 0.01, h - 0.012, 0.02), Vector3(0, 0, 0))
	_pack.prompt_cb = func(_p): return _pack_prompt()
	_pack.on_interact = func(_p): pack_benutzen()
	_pack.inspect_cb = func(): return _pack_info()
	# Frontblende (deckt das Fach ab)
	_blende = Clickable.new()
	_blende.display_name = "Frontblende Batteriefach"
	_blende.position = Vector3(FACH_X, 0, -0.008)
	add_child(_blende)
	Build.box(_blende, Vector3(FACH_B, h, 0.006), Vector3.ZERO, Color(0.1, 0.1, 0.11))
	for i in 5:
		Build.box(_blende, Vector3(FACH_B - 0.03, 0.003, 0.002), Vector3(0, -0.03 + i * 0.015, -0.004), Color(0.06, 0.06, 0.07))
	Build.collider(_blende, Vector3(FACH_B, h, 0.012))
	_blende.prompt_cb = func(_p): return "Frontblende Batteriefach – [E] %s · [F] Nahansicht" % ("aufsetzen" if blende_ab else "abnehmen (Rastnasen)")
	_blende.on_interact = func(_p): blende()
	_blende.inspect_text = "Frontblende der USV. Dahinter liegt das Batteriepack (Hot-Swap: Tausch im laufenden Betrieb, die Last bleibt am Netz)."
	# ausgebautes Pack auf dem Boden vor dem Schrank
	_altpack = Node3D.new()
	_altpack.position = Vector3(-0.15, -ServerRack.he_y(2) - h / 2 + 0.04, -0.45)
	add_child(_altpack)
	Build.box(_altpack, Vector3(FACH_B - 0.01, 0.08, PACK_T), Vector3.ZERO, Color(0.16, 0.16, 0.17))
	var al := Build.label(_altpack, "ALT", Vector3(0, 0.041, 0), 28, Color(0.95, 0.4, 0.3), 0.0005)
	al.rotation_degrees.x = -90
	# Ersatzteilkarton mit neuem Pack vor dem Schrank
	_karton = Clickable.new()
	_karton.display_name = "Karton: Ersatz-Batteriepack"
	_karton.position = Vector3(0.2, -ServerRack.he_y(2) - h / 2, -0.5)
	add_child(_karton)
	Build.box(_karton, Vector3(0.2, 0.12, 0.36), Vector3(0, 0.06, 0), Color(0.62, 0.48, 0.3))
	Build.collider(_karton, Vector3(0.2, 0.12, 0.36), Vector3(0, 0.06, 0))
	_karton.prompt_cb = func(_p): return "Karton: Ersatz-Batteriepack (%s) · [F] Aufkleber lesen" % ("1 Pack, neu" if vorrat > 0 else "leer")
	_karton.inspect_cb = func(): return "Ersatz-Batteriepack für USV 1500 VA (Online, 2 HE)\n4 × 12 V / 9 Ah, Blei-Vlies (AGM), in Reihe 48 V · Herstelldatum 10/2026 · ca. 12 kg\nHinweis: Altbatterien nicht in den Hausmüll – Rücknahme über den Händler bzw. die Sammelstelle (Batteriegesetz)."
	# Ein-/Aus-Taste der USV (Front)
	_box_alt = [box.prompt_cb, box.on_hold]
	box.prompt_cb = func(_p): return "USV 1500 VA – [E] Ein-/Aus-Taste 4 s halten (%s) · [F] Display lesen" % ("einschalten" if aus else "AUSSCHALTEN: Schrank stromlos")
	box.on_hold = func(_p): taste()
	box.supports_hold = true
	box.inspect_cb = func(): return display_info()
	_aktualisieren()


func _exit_tree() -> void:
	if rack and is_instance_valid(rack.ups_box) and _box_alt.size() == 2:
		rack.ups_box.prompt_cb = _box_alt[0]
		rack.ups_box.on_hold = _box_alt[1]
		rack.ups_box.supports_hold = false
		rack.ups_box.inspect_cb = Callable()
		rack.ups_anzeige.text = "NETZ OK\nLast 18 %"
		Build.set_led(rack.ups_led, true, Color(0.2, 1.0, 0.3))


func alarm() -> bool:
	return not aus and (pack != "neu" or selbsttest != "bestanden")


func laufzeit_min() -> int:
	return {"alt": 1, "leer": 0, "neu": 11}[pack]


func kapazitaet() -> int:
	return {"alt": 22, "leer": 0, "neu": 92}[pack]


func _ereignis(t: String) -> void:
	var s := int(Fall1.START_CLOCK + (Game.fall.game_time if Game.fall else 0.0))
	protokoll.append(["22.12.2026 %02d:%02d" % [s / 3600 % 24, s / 60 % 60], t])


func blende() -> void:
	blende_ab = not blende_ab
	Game.add_time(20)
	Game.msg("Frontblende %s." % ("abgenommen – dahinter das Batteriepack" if blende_ab else "aufgesetzt, Rastnasen eingerastet"))
	_melden("blende", blende_ab)
	_aktualisieren()


func _pack_prompt() -> String:
	if pack == "leer":
		return "Batteriefach (leer) – %s · [F] Nahansicht" % ("[E] neues Pack einschieben und Stecker verbinden" if vorrat > 0 else "kein Ersatzpack")
	return "Batteriepack (%s) – [E] Stecker trennen, Pack herausziehen (ca. 12 kg) · [F] Nahansicht" % ("verbraucht" if pack == "alt" else "neu")


func _pack_info() -> String:
	if pack == "leer":
		return "Batteriefach leer. Die USV läuft im Online-Betrieb weiter am Netz – fällt jetzt der Strom aus, gibt es keine Überbrückung."
	var t := "Batteriepack 4 × 12 V / 9 Ah (AGM) in Reihe = 48 V. "
	if pack == "alt":
		t += "Aufkleber: Herstelldatum 08/2021, eingebaut %s. Gehäuse leicht gewölbt.\nBleiakkus halten bei 20–25 °C etwa 3–5 Jahre; danach sinkt die Kapazität schnell." % install_datum
	else:
		t += "Aufkleber: Herstelldatum 10/2026, neu."
	return t


func pack_benutzen() -> void:
	if not blende_ab:
		return
	if pack != "leer":
		if pack == "alt":
			alt_ausgebaut = true
		else:
			vorrat += 1
		pack = "leer"
		selbsttest = ""
		Game.add_time(60)
		Game.msg("Batteriestecker getrennt, Pack herausgezogen. Die USV läuft am Netz weiter (Online-Betrieb).")
		_ereignis("Batterie getrennt – keine Überbrückung bei Netzausfall")
		_melden("pack_aus", true)
	elif vorrat > 0:
		vorrat -= 1
		pack = "neu"
		selbsttest = ""
		Game.add_time(60)
		Game.msg("Neues Pack eingeschoben, Batteriestecker verbunden.")
		_ereignis("Batterie angeschlossen, wird geladen")
		_melden("pack_ein", true)
	_aktualisieren()


## Ein-/Aus-Taste 4 s gehalten.
func taste() -> void:
	aus = not aus
	if aus:
		Game.msg("USV ausgeschaltet – Server, Switch und Firewall sind schlagartig ohne Strom!")
		_ereignis("USV über die Taste ausgeschaltet – Ausgang AUS")
	else:
		Game.add_time(240)
		Game.msg("USV eingeschaltet – Switch, Firewall und Server starten neu (etwa 4 Minuten).")
		_ereignis("USV eingeschaltet – Ausgang EIN")
	_melden("aus", aus)
	_aktualisieren()


func test_starten() -> String:
	if aus:
		return "USV ist ausgeschaltet."
	Game.add_time(15)
	if pack == "leer":
		selbsttest = "fehlgeschlagen"
		_ereignis("Selbsttest nicht möglich – keine Batterie angeschlossen")
	elif pack == "alt":
		selbsttest = "fehlgeschlagen"
		_ereignis("Selbsttest FEHLGESCHLAGEN – Batterie ersetzen")
	else:
		selbsttest = "bestanden"
		alarm_stumm = false
		_ereignis("Selbsttest bestanden, Batteriekapazität %d %%, Laufzeit %d min" % [kapazitaet(), laufzeit_min()])
	_melden("selbsttest", selbsttest == "bestanden")
	_aktualisieren()
	return selbsttest


func stummschalten() -> void:
	alarm_stumm = true
	Game.add_time(5)
	_ereignis("Akustischer Alarm stummgeschaltet (Meldung bleibt)")
	_melden("stumm", true)


func datum_setzen() -> void:
	install_datum = "12/2026"
	Game.add_time(15)
	_ereignis("Batterie-Installationsdatum auf 22.12.2026 gesetzt")
	_melden("datum", true)


func display_info() -> String:
	if aus:
		return "USV 1500 VA (Online-USV) – Display aus. Ausgang AUS: Der Schrank hat keinen Strom."
	var t := "USV 1500 VA (Online-USV)\nDisplay: %s\n" % rack.ups_anzeige.text.replace("\n", " · ")
	t += "Eingang 230 V, Ausgang 230 V, Last 18 %%. Batterie: %d %%, Laufzeit ca. %d min.\n" % [kapazitaet(), laufzeit_min()]
	t += "Online-USV (Doppelwandler): Der Ausgang wird immer aus dem Wechselrichter gespeist, fällt das Netz aus, übernimmt die Batterie ohne Umschaltzeit."
	if alarm():
		t += "\nWarnsymbol Batterie leuchtet%s." % ("" if alarm_stumm else ", Signalton alle 30 s")
	_melden("display", true)
	return t


func _aktualisieren() -> void:
	_blende.visible = not blende_ab
	_blende.collision_layer = 1
	_pack.visible = pack != "leer" or blende_ab
	for c in _pack.get_children():
		if c is MeshInstance3D:
			c.visible = pack != "leer"
	_pack.collision_layer = 1 if blende_ab else 0
	_altpack.visible = alt_ausgebaut
	_schacht.visible = blende_ab and pack == "leer"
	if aus:
		rack.ups_anzeige.text = ""
		Build.set_led(rack.ups_led, false)
	elif pack == "leer":
		rack.ups_anzeige.text = "KEINE\nBATTERIE"
		Build.set_led(rack.ups_led, true, Color(1.0, 0.2, 0.15))
	elif alarm():
		rack.ups_anzeige.text = "BATTERIE\nERSETZEN"
		Build.set_led(rack.ups_led, true, Color(1.0, 0.65, 0.1))
	else:
		rack.ups_anzeige.text = "NETZ OK\nLast 18 %"
		Build.set_led(rack.ups_led, true, Color(0.2, 1.0, 0.3))


func _melden(was: String, wert: bool) -> void:
	if Game.fall and Game.fall.has_method("usv_geaendert"):
		Game.fall.usv_geaendert(was, wert)


## Weboberfläche der USV-Netzwerkkarte (Text für den Dialog am Werkstatt-PC).
func web_text() -> String:
	if aus:
		return "USV-Netzwerkkarte https://10.99.0.6 – keine Verbindung (Zeitüberschreitung)."
	var t := "USV 1500 VA · Netzwerkkarte https://10.99.0.6\n\n"
	t += "Status: Online (Netzbetrieb)%s\n" % (" – ALARM: Batterie ersetzen" if alarm() and pack != "leer" else (" – ALARM: Batterie getrennt" if pack == "leer" else ""))
	t += "Last: 18 % (260 W) · Eingang 231 V · Ausgang 230 V\n"
	t += "Batterie: %s · Kapazität %d %% · Laufzeit ca. %d min\n" % [{"alt": "ERSETZEN", "leer": "nicht angeschlossen", "neu": "in Ordnung" if selbsttest == "bestanden" else "neu, Selbsttest ausstehend"}[pack], kapazitaet(), laufzeit_min()]
	t += "Batterie installiert: %s · Letzter Selbsttest: %s\n" % [install_datum, selbsttest if selbsttest != "" else "–"]
	t += "Akustischer Alarm: %s\n\nEreignisprotokoll:\n" % ("stumm" if alarm_stumm else ("an" if alarm() else "–"))
	for e in protokoll.slice(maxi(0, protokoll.size() - 8)):
		t += "%s  %s\n" % [e[0], e[1]]
	return t
