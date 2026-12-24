class_name Fall533
extends FallAdmin
## Auftrag 5.33: „Nach dem Switch-Tausch zeigen die Telefone ‚Kein Dienst‘“ – Jonas hat den Werkstatt-Switch
## nach einem Defekt durch das Ersatzgerät ersetzt und die Ports aus seiner Liste eingerichtet. Die IP-Telefone an
## Tresen und Büro (Gi0/13–Gi0/16, PC jeweils hinter dem Telefon) bekommen jetzt eine Adresse aus VLAN 20, die
## Telefonanlage nimmt Anmeldungen aber nur aus dem Sprach-VLAN 60 an. Ursache: `switchport voice vlan 60` fehlt –
## ohne Sprach-VLAN meldet der Switch per LLDP-MED kein VLAN, das Telefon bleibt ungetaggt im Daten-VLAN.
## Methode: Switch-Konsole am Stehpult (`werkstatt_pc_optionen()`): `show interfaces Gi0/13 switchport`
## (Voice VLAN: none), `show lldp neighbors`, `interface range Gi0/13 - 16` + `switchport voice vlan 60`,
## `write memory`, Telefone neu starten, Testanruf (Gespräch). Falle: `switchport access vlan 60` (PCs hinter den
## Telefonen landen im Sprach-VLAN); nur ein Port oder ungespeichert = Bronze. Fehlerbild: netz-voice-vlan.
## Koordinaten: Switch im Serverschrank, Konsole am Stehpult.

const PORTS := [13, 14, 15, 16]
const PLATZ := {13: "Tresen", 14: "Büro 1", 15: "Büro 2", 16: "Werkstatt-Telefon"}

const FRAGEN_533 := [
	{"id": "was", "frage": "Was zeigen die Telefone an?",
		"antwort": "Alle vier im Display: „Kein Dienst“. Seit Jonas gestern den neuen Switch eingebaut hat. Freizeichen gibt's keins.",
		"notiz": "Alle vier IP-Telefone „Kein Dienst“ seit Switch-Tausch."},
	{"id": "pc", "frage": "Gehen die PCs, die hinter den Telefonen hängen?",
		"antwort": "Ja, die laufen ganz normal. Nur telefonieren geht nicht.",
		"notiz": "PC hinter dem Telefon (Daten-VLAN) funktioniert – Kabel und Port in Ordnung."},
	{"id": "ip", "frage": "Welche Adresse zeigt ein Telefon im Menü?",
		"antwort": "Am Tresen steht unter Netzwerk: 10.20.0.143. Sagt mir nichts.",
		"notiz": "Telefon hat 10.20.0.x – Daten-VLAN statt Sprach-VLAN 60."},
	# Fangfrage
	{"id": "anlage", "falle": true, "frage": "Ich starte die Telefonanlage neu.",
		"antwort": "Mitten am Tag? Dann fliegen auch die Handys der Kollegen raus, die gerade darüber telefonieren.",
		"notiz": "Falle: Telefonanlage neu starten, obwohl nur die Werkstatt-Telefone betroffen sind."},
]

const ZEILEN_533 := [
	{"id": "fa", "text": "Auftrag: Vier IP-Telefone nach Switch-Tausch „Kein Dienst“"},
	{"id": "befund", "text": "Befund: Gi0/13–Gi0/16 ohne Sprach-VLAN (Voice VLAN: none), Telefone im Daten-VLAN 20"},
	{"id": "anlage", "text": "Telefonanlage neu gestartet"},
	{"id": "inst", "text": "Gi0/13–Gi0/16: switchport voice vlan 60, write memory"},
	{"id": "test1", "text": "Test: Telefone 10.60.0.x, registriert, Testanruf, PCs dahinter weiter im Netz"},
	{"id": "kunde", "text": "Meister informiert: Sprach-VLAN in die Port-Liste für Ersatzgeräte aufnehmen"},
]

## Port -> Sprach-VLAN (0 = keins), Zugangs-VLAN
var voice := {13: 0, 14: 0, 15: 0, 16: 0}
var access := {13: 20, 14: 20, 15: 20, 16: 20}
var gespeichert_voice := {13: 0, 14: 0, 15: 0, 16: 0}
var gespeichert_access := {13: 20, 14: 20, 15: 20, 16: 20}
var befund_sw := false
var befund_lldp := false
var access_falle := false
var neu_gestartet := false
var test_ok := false


func _init() -> void:
	last_line = "Seit dem Switch-Tausch geht kein Telefon mehr. Alle zeigen „Kein Dienst“. Schau bitte am Switch nach."


func auftrag_id() -> String:
	return "5.33"


func titel() -> String:
	return "Auftrag 5.33: „Nach dem Switch-Tausch zeigen die Telefone ‚Kein Dienst‘“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_533


func ticket_zeilen() -> Array:
	return ZEILEN_533


func ticket_nr() -> String:
	return "#20261224-533"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat Jonas den Switch-Tausch machen lassen.", "farbe": Color(0.25, 0.35, 0.3)}


func domaene_bauen() -> Kundendomaene:
	return null


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	ad_geoeffnet_flag = true
	var b: Workbench = Game.benches[1]
	pc_on_bench = true
	bench = b
	Game.bench = b
	Game.strip = b.duct
	pc.global_position = b.pc_spot()
	pc.rotation.y = b.global_rotation.y
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	b.duct.sockets[0].try_insert(c13.cable.other(c13))
	b.duct.sockets[1].try_insert(b.cables["mpower"].plug_a)
	pc.port("dp").try_insert(b.cables["dp"].plug_a)
	b.monitor.port_by_type("dp").try_insert(b.cables["dp"].plug_b)
	pc.port("usb2_1").try_insert(b.cables["kbd"].plug_a)
	pc.port("usb2_2").try_insert(b.cables["mouse"].plug_a)
	var patch: Cable = b.spawn_patch(null)
	pc.port("rj45").try_insert(patch.plug_a)
	b.duct.jacks[0].try_insert(patch.plug_b)
	_werkstatt_rangieren()


func werkstatt_pc_optionen() -> Array:
	return [["Switch-Konsole (NetLine 24G)", switch_konsole]]


## Telefon an einem Port: Sprach-VLAN gesetzt = getaggt in VLAN 60, sonst ungetaggt im Zugangs-VLAN.
func _telefon_vlan(p: int) -> int:
	return voice[p] if voice[p] != 0 else access[p]


func _telefon_ok(p: int) -> bool:
	return _telefon_vlan(p) == 60


func _pc_ok(p: int) -> bool:
	return access[p] == 20


func _ungespeichert() -> bool:
	return voice != gespeichert_voice or access != gespeichert_access


func _alle_voice() -> bool:
	for p in PORTS:
		if voice[p] != 60 or access[p] != 20:
			return false
	return true


func _behoben() -> bool:
	return _alle_voice() and not _ungespeichert()


func _geaendert() -> void:
	test_ok = false
	neu_gestartet = false


func switch_konsole() -> void:
	Game.add_time(45, "netz")
	var t := "NetLine 24G · Konsole 115200 Baud\n\nNetLine# show interfaces status | include Gi0/1[3-6]\nPort    Name                Status     Vlan  Voice\n"
	for p in PORTS:
		t += "Gi0/%d  %-18s  connected  %-4d  %s\n" % [p, PLATZ[p], access[p], str(voice[p]) if voice[p] != 0 else "none"]
	if _ungespeichert():
		t += "\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show interfaces Gi0/13 switchport", _sw])
	opts.append(["show lldp neighbors", _lldp])
	opts.append(["show vlan brief", _vlans])
	if not _alle_voice():
		opts.append(["interface range Gi0/13 - 16: switchport voice vlan 60", _voice_alle])
		if voice[13] != 60:
			opts.append(["interface Gi0/13: switchport voice vlan 60", _voice_eins])
		if access[13] != 60:
			opts.append(["interface range Gi0/13 - 16: switchport access vlan 60", _access60])
	if access[13] == 60:
		opts.append(["interface range Gi0/13 - 16: switchport access vlan 20", _access20])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Switch-Konsole", t, opts, "", "Werkstatt-PC")


func _sw() -> void:
	Game.add_time(20, "netz")
	var t := "NetLine# show interfaces Gi0/13 switchport\n\nName: Gi0/13\nSwitchport: Enabled\nAdministrative Mode: static access\nOperational Mode: static access\n"
	t += "Access Mode VLAN: %d\nTrunking Native Mode VLAN: 1\nVoice VLAN: %s\n" % [access[13], str(voice[13]) if voice[13] != 0 else "none"]
	if voice[13] == 0 and not befund_sw:
		befund_sw = true
		log_event("show interfaces Gi0/13 switchport: Voice VLAN none")
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _lldp() -> void:
	Game.add_time(20, "netz")
	var t := "NetLine# show lldp neighbors\n\nCapability codes: (R) Router, (B) Bridge, (T) Telephone, (W) WLAN AP, (S) Station\n\nDevice ID            Local Intf   Hold-time  Capability  Port ID\n"
	for p in PORTS:
		t += "TK-T42-%d          Gi0/%d       120        B,T         WAN\n" % [p, p]
	t += "\nNetLine# show lldp neighbors Gi0/13 detail (Auszug)\n  LLDP-MED Network Policy: Voice  %s" % ("VLAN 60, tagged, DSCP 46" if voice[13] == 60 else "nicht gesendet (kein Voice VLAN)")
	if not befund_lldp:
		befund_lldp = true
		log_event("show lldp neighbors: vier Telefone, Network Policy %s" % ("VLAN 60" if voice[13] == 60 else "fehlt"))
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _vlans() -> void:
	Game.add_time(15, "netz")
	var t := "NetLine# show vlan brief\n\nVLAN Name                 Status    Ports\n---- -------------------- --------- ------------------------\n1    default              active\n20   Werkstatt            active    Gi0/1-Gi0/16\n23   Management           active    Gi0/23\n30   Gaeste-WLAN          active    Gi0/17-Gi0/21\n40   Geraete              active\n60   Telefonie            active"
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _voice_alle() -> void:
	Game.add_time(40, "netz")
	for p in PORTS:
		voice[p] = 60
	_geaendert()
	log_event("Switch: interface range Gi0/13 - 16, switchport voice vlan 60")
	switch_konsole()


func _voice_eins() -> void:
	Game.add_time(25, "netz")
	voice[13] = 60
	_geaendert()
	log_event("Switch: Gi0/13 switchport voice vlan 60 (nur ein Port)")
	switch_konsole()


func _access60() -> void:
	Game.add_time(30, "netz")
	for p in PORTS:
		access[p] = 60
	_geaendert()
	if not access_falle:
		access_falle = true
		malus.append([-10, "Zugangs-VLAN auf 60 gestellt: Die PCs hinter den Telefonen waren vom Netz getrennt."])
	log_event("Switch: Gi0/13-16 switchport access vlan 60 (Falle)")
	switch_konsole()


func _access20() -> void:
	Game.add_time(30, "netz")
	for p in PORTS:
		access[p] = 20
	_geaendert()
	log_event("Switch: Gi0/13-16 switchport access vlan 20")
	switch_konsole()


func _speichern() -> void:
	Game.add_time(15, "netz")
	gespeichert_voice = voice.duplicate()
	gespeichert_access = access.duplicate()
	log_event("Switch: write memory")
	switch_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Telefone neu starten lassen (Netzteil am Switch-Port: Kabel kurz ziehen)", telefone_neu])
	opts.append(["Testanruf vom Tresen in die Werkstatt, PCs prüfen", testanruf])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func telefone_neu() -> void:
	Game.add_time(60, "netz")
	neu_gestartet = true
	test_ok = false
	var ok: Array = []
	for p in PORTS:
		if _telefon_ok(p):
			ok.append(PLATZ[p])
	if ok.size() == PORTS.size():
		last_line = "Alle vier sind wieder hochgefahren – im Display „Registriert“, Adresse 10.60.0.21 am Tresen."
	elif ok.is_empty():
		last_line = "Wieder hochgefahren, wieder „Kein Dienst“. Adresse am Tresen 10.20.0.143."
	else:
		last_line = "%s zeigt „Registriert“, die anderen weiter „Kein Dienst“." % ", ".join(ok)
	log_event("Telefone neu gestartet: %d von 4 registriert" % ok.size())
	talk_customer()


func testanruf() -> void:
	if not neu_gestartet:
		Game.add_time(10, "fragen")
		last_line = "Die Telefone haben sich seit der Änderung noch nicht neu angemeldet – erst neu starten?"
		talk_customer()
		return
	Game.add_time(60, "sicht")
	var pcs := true
	for p in PORTS:
		pcs = pcs and _pc_ok(p)
	if not pcs:
		last_line = "Klingelt! … Aber Moment: Der Tresen-PC kommt nicht mehr an die Auftragsliste auf fs01. Der hängt doch hinter dem Telefon."
	elif _telefon_ok(13) and _telefon_ok(16):
		var alle_ok := true
		for p in PORTS:
			alle_ok = alle_ok and _telefon_ok(p)
		if alle_ok:
			last_line = "Klingelt in der Werkstatt, Sprache klar. Und die PCs laufen weiter – fs01 geht."
			if _behoben() and not test_ok:
				test_ok = true
				log_event("Testanruf Tresen -> Werkstatt erfolgreich, PCs im Netz")
		else:
			last_line = "Tresen zur Werkstatt geht – aber Büro 1 und 2 zeigen noch „Kein Dienst“."
	else:
		last_line = "Kein Freizeichen. „Kein Dienst“."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Sprach-VLAN in die Port-Liste von Jonas)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Die Liste war also unvollständig. Ich lass Jonas die komplette Konfiguration sichern, dann ist der nächste Tausch eine Sache von Minuten."
	log_event("Meister informiert (voice vlan in Port-Liste)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_sw and asked.has("pc")


func admin_ziel() -> String:
	if not befund_sw:
		return "Stehpult, Switch-Konsole: show interfaces Gi0/13 switchport"
	if access[13] == 60:
		return "Switch: Zugangs-VLAN zurück auf 20, die PCs hängen hinter den Telefonen."
	if not _alle_voice():
		return "Switch: interface range Gi0/13 - 16, switchport voice vlan 60"
	if _ungespeichert():
		return "Switch: write memory"
	if not test_ok:
		return "Telefone neu starten lassen, Testanruf (Gespräch)."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_sw:
		return "Telefon und PC teilen sich einen Port. Das Telefon braucht sein eigenes VLAN – meldet der Switch es ihm?"
	return "Mit „switchport voice vlan“ bekommt das Telefon per LLDP-MED VLAN 60 mitgeteilt, der PC bleibt im Zugangs-VLAN 20."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_sw
		"anlage":
			return false
		"inst":
			return _behoben()
		"test1":
			return test_ok
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false) and doc.get("test1", false)
	var in_time := game_time <= richtzeit()
	var irgendwo := false
	for p in PORTS:
		irgendwo = irgendwo or (voice[p] == 60 and access[p] == 20)
	var bronze: bool = irgendwo
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and not access_falle and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Sprach-VLAN an den Telefon-Ports gesetzt"],
		[_behoben(), "Alle vier Ports mit voice vlan 60, Zugangs-VLAN 20, gespeichert"],
		[test_ok, "Funktionstest: Telefone registriert, Testanruf, PCs dahinter im Netz"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Voice VLAN none belegt, PC hinter dem Telefon erfragt"],
		[not access_falle, "PCs hinter den Telefonen nie getrennt"],
		[informed, "Meister informiert"],
		[in_time, "Innerhalb der Richtzeit (%s / %s)" % [mmss(game_time), mmss(richtzeit())]],
	]
	var points: int = {"gold": 100, "silber": 75, "bronze": 50, "keine": 0}[medal]
	for q in fragen():
		if asked.has(q["id"]) and not q.get("falle", false):
			points += 2
	for m in malus:
		points += m[0]
	var aw := int(ceil(game_time / (AW_MINUTEN * 60.0)))
	return {"medal": medal, "criteria": crit, "false_claims": false_claims, "points": points,
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": 0, "time": game_time}


func _idealer_weg() -> String:
	var s := "Fragen: was zeigen die Telefone (Kein Dienst), gehen die PCs dahinter (ja), welche Adresse (10.20.0.x). Anlage nicht neu starten. "
	s += "Stehpult, Switch-Konsole: show interfaces Gi0/13 switchport – Voice VLAN none; show lldp neighbors – keine Network Policy. "
	s += "interface range Gi0/13 - 16, switchport voice vlan 60 (nicht access vlan 60: der PC dahinter bleibt in VLAN 20), write memory. "
	s += "Telefone neu starten, Testanruf, PCs prüfen, Ticket, Meister: Sprach-VLAN in die Port-Liste."
	return s
