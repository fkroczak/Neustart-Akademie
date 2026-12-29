class_name Fall526
extends FallAdmin
## Auftrag 5.26: „Neues Zeiterfassungsterminal im Lager – welcher Switch-Port?“ – Das Terminal gehört ins
## Geräte-VLAN 40 (Zeiterfassung, DHCP aus 10.40.0.0/24). Laut Patchfeld-Liste hängt Dose „Lager L-3“ an Switch-Port 11;
## seit dem Umbau stimmt die Liste nicht mehr: Port 11 ist der Etikettendrucker (schon VLAN 40), das Terminal steckt an
## Port 14 (VLAN 20, Beschreibung „frei“) und bekommt eine Werkstatt-Adresse. Methode: MAC vom Typenschild erfragen,
## Switch-Konsole am Stehpult (`werkstatt_pc_optionen()`): `show mac address-table address 000e.c655.129a` (Gi0/14),
## `show interfaces status`, Port 14 `switchport access vlan 40`, Beschreibung setzen, `write memory`, Terminal neu
## verbinden (Test im Gespräch). Ungespeichert = Bronze. Falle: Port 11 nach der Liste umstellen (Drucker VLAN 20).
## Fehlerbild: netz-mac-tabelle. Koordinaten: Switch im Serverschrank, Konsole am Werkstatt-PC (Stehpult).

const MAC := "000e.c655.129a"
const PORT := 14
const LISTE := 11

const FRAGEN_526 := [
	{"id": "was", "frage": "Was genau soll passieren?",
		"antwort": "Das neue Zeiterfassungsterminal im Lager hängt an Dose L-3. Es soll ins Geräte-Netz wie das alte. Zurzeit zeigt es „Server nicht erreichbar“.",
		"notiz": "Terminal an Dose L-3 soll in VLAN 40, zeigt Server nicht erreichbar."},
	{"id": "mac", "frage": "Was steht auf dem Typenschild des Terminals?",
		"antwort": "Hinten: „MAC 00:0E:C6:55:12:9A“. Auf dem Display steht IP 10.20.0.143.",
		"notiz": "MAC 00:0E:C6:55:12:9A, Adresse aus VLAN 20 (10.20.0.143)."},
	{"id": "liste", "frage": "Stimmt die Patchfeld-Liste noch?",
		"antwort": "Seit dem Umbau im Sommer – ehrlich gesagt keine Ahnung. Jonas hat damals umgesteckt.",
		"notiz": "Patchfeld-Liste nach dem Umbau unsicher."},
	# Fangfrage
	{"id": "alle", "falle": true, "frage": "Ich stelle einfach alle Lager-Ports auf VLAN 40.",
		"antwort": "Im Lager hängen aber auch der Lager-PC und das Telefon. Die brauchen doch das normale Netz?",
		"notiz": "Falle: pauschale Umstellung trifft andere Geräte."},
]

const ZEILEN_526 := [
	{"id": "fa", "text": "Auftrag: Zeiterfassungsterminal an Dose Lager L-3 ins Geräte-VLAN 40"},
	{"id": "befund", "text": "Befund: MAC 000e.c655.129a laut MAC-Tabelle an Gi0/14 (VLAN 20), nicht an Gi0/11 wie in der Patchfeld-Liste"},
	{"id": "p11", "text": "Port 11 laut Patchfeld-Liste auf VLAN 40 umgestellt"},
	{"id": "inst", "text": "Gi0/14: switchport access vlan 40, write memory (Gi0/11 unverändert)"},
	{"id": "test1", "text": "Test: Terminal hat 10.40.0.x und meldet „Verbunden“"},
	{"id": "kunde", "text": "Meister informiert: Patchfeld-Liste Dose L-3 = Port 14 korrigieren"},
]

var vlan := {11: 40, 14: 20}
var gespeichert := {11: 40, 14: 20}
var beschr := false
var beschr_gespeichert := false
var befund_mac := false
var befund_status := false
var test_ok := false
var p11_falle := false


func _init() -> void:
	last_line = "Das neue Zeiterfassungsterminal im Lager will nicht. Muss wohl ins Geräte-Netz. Kannst du das am Switch machen?"


func auftrag_id() -> String:
	return "5.26"


func titel() -> String:
	return "Auftrag 5.26: „Neues Zeiterfassungsterminal im Lager – welcher Switch-Port?“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_526


func ticket_zeilen() -> Array:
	return ZEILEN_526


func ticket_nr() -> String:
	return "#20261224-526"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat ein neues Zeiterfassungsterminal fürs Lager gekauft.", "farbe": Color(0.25, 0.35, 0.3)}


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


func _ungespeichert() -> bool:
	return vlan != gespeichert or beschr != beschr_gespeichert


func _terminal_ok() -> bool:
	return vlan[PORT] == 40


func _behoben() -> bool:
	return gespeichert[PORT] == 40 and vlan[PORT] == 40 and vlan[LISTE] == 40


func switch_konsole() -> void:
	Game.add_time(45, "netz")
	var t := "NetLine 24G · Konsole 115200 Baud\n\nNetLine# show running-config interface Gi0/%d\n interface GigabitEthernet0/%d\n  description %s\n  switchport mode access\n  switchport access vlan %d\n" % [PORT, PORT, "Lager Zeiterfassung" if beschr else "frei", vlan[PORT]]
	if _ungespeichert():
		t += "\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show mac address-table address " + MAC, _mac])
	opts.append(["show interfaces status", _status])
	if vlan[PORT] != 40:
		opts.append(["Gi0/14: switchport access vlan 40", _setzen.bind(PORT, 40)])
	if vlan[LISTE] == 40:
		opts.append(["Gi0/11 (laut Liste L-3): switchport access vlan 20", _setzen.bind(LISTE, 20)])
	else:
		opts.append(["Gi0/11: switchport access vlan 40", _setzen.bind(LISTE, 40)])
	if not beschr and vlan[PORT] == 40:
		opts.append(["Gi0/14: description Lager Zeiterfassung", _beschreiben])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Switch-Konsole", t, opts, "", "Werkstatt-PC")


func _mac() -> void:
	Game.add_time(20, "netz")
	var t := "NetLine# show mac address-table address %s\n          Mac Address Table\n-------------------------------------------\nVlan    Mac Address       Type        Ports\n----    -----------       --------    -----\n %d     %s    DYNAMIC     Gi0/%d\nTotal Mac Addresses for this criterion: 1" % [MAC, vlan[PORT], MAC, PORT]
	if not befund_mac:
		befund_mac = true
		log_event("show mac address-table: 000e.c655.129a an Gi0/14 (VLAN %d)" % vlan[PORT])
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _status() -> void:
	Game.add_time(20, "netz")
	var t := "NetLine# show interfaces status\nPort    Name                 Status       Vlan  Duplex Speed Type\n"
	t += "Gi0/10  Lager-PC             connected    20    a-full a-1000 10/100/1000BaseTX\n"
	t += "Gi0/11  Lager L-3            connected    %-5d a-full a-100  10/100/1000BaseTX\n" % vlan[LISTE]
	t += "Gi0/12  Telefon Lager        connected    20    a-full a-100  10/100/1000BaseTX\n"
	t += "Gi0/13  Telefon Tresen       connected    20    a-full a-100  10/100/1000BaseTX\n"
	t += "Gi0/14  %-20s connected    %-5d a-full a-100  10/100/1000BaseTX\n" % ["Lager Zeiterfassung" if beschr else "frei", vlan[PORT]]
	if not befund_status:
		befund_status = true
		log_event("show interfaces status: Gi0/11 „Lager L-3“, Gi0/14 „frei“, beide verbunden")
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _setzen(port: int, v: int) -> void:
	Game.add_time(30, "netz")
	vlan[port] = v
	test_ok = false
	log_event("Switch: Gi0/%d switchport access vlan %d" % [port, v])
	if port == LISTE and v != 40 and not p11_falle:
		p11_falle = true
		malus.append([-10, "Port 11 nach der veralteten Liste umgestellt: Der Etikettendrucker war vom Geräte-Netz getrennt."])
	switch_konsole()


func _beschreiben() -> void:
	Game.add_time(20, "netz")
	beschr = true
	log_event("Switch: Gi0/14 description Lager Zeiterfassung")
	switch_konsole()


func _speichern() -> void:
	Game.add_time(15, "netz")
	gespeichert = vlan.duplicate()
	beschr_gespeichert = beschr
	log_event("Switch: write memory")
	switch_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Terminal im Lager neu verbinden lassen", terminal])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func terminal() -> void:
	Game.add_time(90, "sicht")
	if _terminal_ok():
		last_line = "Display: „IP 10.40.0.57 – Verbunden mit Zeitserver“. Und der Etikettendrucker " + ("druckt auch noch." if vlan[LISTE] == 40 else "ist plötzlich offline!")
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Terminal: 10.40.0.57, verbunden")
	else:
		last_line = "Display: „IP 10.20.0.143 – Server nicht erreichbar“."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Patchfeld-Liste korrigieren)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "L-3 ist also Port 14. Die Liste korrigiere ich sofort – und Jonas schreibt beim nächsten Umstecken mit."
	log_event("Meister informiert (Patchfeld-Liste)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_mac and asked.has("mac")


func admin_ziel() -> String:
	if not befund_mac:
		return "Stehpult, Switch-Konsole: show mac address-table address 000e.c655.129a"
	if vlan[PORT] != 40:
		return "Switch: Gi0/14 in VLAN 40"
	if _ungespeichert():
		return "Switch: write memory"
	if not test_ok:
		return "Terminal neu verbinden lassen (Gespräch)."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_mac:
		return "Listen veralten. Die MAC-Tabelle des Switches zeigt, an welchem Port ein Gerät wirklich hängt."
	return "VLAN am richtigen Port setzen, Beschreibung pflegen, write memory."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_mac
		"p11":
			return p11_falle
		"inst":
			return _behoben() and not _ungespeichert()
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
	var bronze: bool = _terminal_ok()
	var silver: bool = _behoben() and not _ungespeichert() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and beschr and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Terminal im Geräte-VLAN 40"],
		[_behoben() and not _ungespeichert(), "Nur Gi0/14 geändert, Drucker an Gi0/11 unverändert, gespeichert"],
		[test_ok, "Funktionstest: Terminal verbunden"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[beschr and _ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Port per MAC-Tabelle gefunden, Beschreibung gepflegt"],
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
	var s := "Fragen: was soll passieren, MAC vom Typenschild (00:0E:C6:55:12:9A), stimmt die Liste (unsicher). Nicht pauschal alle Ports umstellen. "
	s += "Stehpult, Switch-Konsole: show mac address-table address 000e.c655.129a – Gi0/14 (nicht Gi0/11 laut Liste); show interfaces status. "
	s += "Gi0/14 switchport access vlan 40, description Lager Zeiterfassung, write memory. Terminal neu verbinden lassen, Ticket, Meister informieren (Liste)."
	return s
