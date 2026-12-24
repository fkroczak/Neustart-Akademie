class_name Fall531
extends FallAdmin
## Auftrag 5.31: „Neuer Lager-Switch: Lager-PC ohne Netz, Terminal geht“ – Jonas hat im Lager einen kleinen Switch
## (NetLine 8G) aufgestellt und den Uplink am Werkstatt-Switch (Gi0/22) als Trunk eingerichtet, aber nur
## `switchport trunk allowed vlan 30,40` gesetzt. Zeiterfassungsterminal (VLAN 40) und Lager-Access-Point (VLAN 30)
## laufen, der Lager-PC (VLAN 20) hat nur 169.254.x.x. Methode: Switch-Konsole am Stehpult (`werkstatt_pc_optionen()`):
## `show interfaces trunk` (allowed 30,40), `show running-config interface Gi0/22`, `show vlan brief`;
## `switchport trunk allowed vlan add 20`, `write memory`, Lager-PC `ipconfig /renew` (Gespräch). Ohne „add“ ersetzt
## der Befehl die Liste (Terminal und AP fallen aus) = Falle; `allowed vlan all` (Management-VLAN im Lager) oder
## ungespeichert = Bronze. Fehlerbild: netz-trunk-allowed. Koordinaten: Switch im Serverschrank, Konsole am Stehpult.

const UPLINK := 22

const FRAGEN_531 := [
	{"id": "was", "frage": "Was geht im Lager nicht?",
		"antwort": "Der Lager-PC hat kein Netz, seit Jonas den neuen Switch hingestellt hat. Das Zeiterfassungsterminal geht aber, und das WLAN im Lager auch.",
		"notiz": "Seit neuem Lager-Switch: Lager-PC ohne Netz, Terminal und WLAN gehen."},
	{"id": "ip", "frage": "Was zeigt der Lager-PC als Adresse?",
		"antwort": "Jonas sagt, irgendwas mit 169.254.",
		"notiz": "Lager-PC: APIPA 169.254.x.x – kein DHCP aus VLAN 20."},
	{"id": "jonas", "frage": "Was hat Jonas am großen Switch eingestellt?",
		"antwort": "Er hat den Port zum Lager auf „Trunk“ gestellt und die VLANs eingetragen, die er im Lager braucht. Welche, weiß ich nicht.",
		"notiz": "Uplink zum Lager als Trunk, VLAN-Liste von Jonas."},
	# Fangfrage
	{"id": "kabel", "falle": true, "frage": "Ich ziehe ein zweites Kabel nur für den Lager-PC.",
		"antwort": "Durch die halbe Halle? Dafür haben wir doch den Switch hingestellt.",
		"notiz": "Falle: Kabel ziehen statt Konfiguration prüfen."},
]

const ZEILEN_531 := [
	{"id": "fa", "text": "Auftrag: Lager-PC hinter dem neuen Lager-Switch ohne Netz (169.254.x.x)"},
	{"id": "befund", "text": "Befund: Trunk Gi0/22 zum Lager erlaubt nur VLAN 30,40, VLAN 20 fehlt"},
	{"id": "kabel", "text": "Zweites Kabel für den Lager-PC verlegt"},
	{"id": "inst", "text": "Gi0/22: switchport trunk allowed vlan add 20, write memory"},
	{"id": "test1", "text": "Test: Lager-PC 10.20.0.x, Terminal und Lager-WLAN weiter in Betrieb"},
	{"id": "kunde", "text": "Meister informiert: VLAN-Liste am Trunk nur mit „add“ erweitern"},
]

var erlaubt := [30, 40]
var gespeichert := [30, 40]
var befund_trunk := false
var befund_run := false
var ersetzt := false
var alle := false
var pc_renew := false
var test_ok := false
var _rest_ok := false
var alle_gespeichert := false


func _init() -> void:
	last_line = "Im Lager geht der PC nicht mehr ins Netz, seit Jonas den neuen Switch aufgestellt hat. Kannst du am großen Switch nachschauen?"


func auftrag_id() -> String:
	return "5.31"


func titel() -> String:
	return "Auftrag 5.31: „Neuer Lager-Switch: Lager-PC ohne Netz, Terminal geht“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_531


func ticket_zeilen() -> Array:
	return ZEILEN_531


func ticket_nr() -> String:
	return "#20261224-531"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat den Lager-Switch bestellt, Jonas hat ihn eingerichtet.", "farbe": Color(0.25, 0.35, 0.3)}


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


func _liste(l: Array) -> String:
	if alle:
		return "1-4094"
	var t: PackedStringArray = []
	for v in l:
		t.append(str(v))
	return ",".join(t) if not t.is_empty() else "none"


func _ungespeichert() -> bool:
	return erlaubt != gespeichert or alle != alle_gespeichert


func _geaendert() -> void:
	test_ok = false
	pc_renew = false
	_rest_ok = false


func _durch(v: int) -> bool:
	return alle or v in erlaubt


func _behoben() -> bool:
	return _durch(20) and _durch(30) and _durch(40) and not alle and not _ungespeichert()


func switch_konsole() -> void:
	Game.add_time(45, "netz")
	var t := "NetLine 24G · Konsole 115200 Baud\n\nNetLine# show running-config interface Gi0/%d\n interface GigabitEthernet0/%d\n  description Uplink Lager-Switch\n  switchport mode trunk\n  switchport trunk allowed vlan %s\n" % [UPLINK, UPLINK, "all" if alle else _liste(erlaubt)]
	if not befund_run:
		befund_run = true
		log_event("show running-config Gi0/22: trunk allowed vlan %s" % _liste(erlaubt))
	if _ungespeichert():
		t += "\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show interfaces trunk", _trunk])
	opts.append(["show vlan brief", _vlans])
	if not _durch(20):
		opts.append(["Gi0/22: switchport trunk allowed vlan add 20", _add20])
		opts.append(["Gi0/22: switchport trunk allowed vlan 20", _nur20])
	if not alle:
		opts.append(["Gi0/22: switchport trunk allowed vlan all", _alle])
	else:
		opts.append(["Gi0/22: switchport trunk allowed vlan 20,30,40", _liste_setzen])
	if ersetzt and not (_durch(30) and _durch(40)):
		opts.append(["Gi0/22: switchport trunk allowed vlan add 30,40", _add3040])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Switch-Konsole", t, opts, "", "Werkstatt-PC")


func _trunk() -> void:
	Game.add_time(20, "netz")
	var t := "NetLine# show interfaces trunk\n\nPort    Mode   Encapsulation  Status    Native vlan\nGi0/22  on     802.1q         trunking  1\nGi0/24  on     802.1q         trunking  1\n\n"
	t += "Port    Vlans allowed on trunk\nGi0/22  %s\nGi0/24  1-4094\n\nPort    Vlans allowed and active in management domain\nGi0/22  %s\nGi0/24  1,20,23,30,40,50" % [_liste(erlaubt), "1,20,23,30,40,50" if alle else _liste(erlaubt)]
	if not befund_trunk:
		befund_trunk = true
		log_event("show interfaces trunk: Gi0/22 allowed %s" % _liste(erlaubt))
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _vlans() -> void:
	Game.add_time(15, "netz")
	var t := "NetLine# show vlan brief\n\nVLAN Name                 Status    Ports\n---- -------------------- --------- ------------------------\n1    default              active\n20   Werkstatt            active    Gi0/1-Gi0/16\n23   Management           active    Gi0/23\n30   Gaeste-WLAN          active    Gi0/17-Gi0/21\n40   Geraete              active\n50   Kamera               active"
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _add20() -> void:
	Game.add_time(30, "netz")
	if not 20 in erlaubt:
		erlaubt.append(20)
		erlaubt.sort()
	_geaendert()
	log_event("Switch: Gi0/22 switchport trunk allowed vlan add 20")
	switch_konsole()


func _nur20() -> void:
	Game.add_time(30, "netz")
	erlaubt = [20]
	_geaendert()
	if not ersetzt:
		ersetzt = true
		malus.append([-10, "VLAN-Liste ersetzt statt ergänzt: Terminal und Lager-WLAN waren getrennt."])
	log_event("Switch: Gi0/22 switchport trunk allowed vlan 20 (Liste ersetzt, Falle)")
	switch_konsole()


func _add3040() -> void:
	Game.add_time(30, "netz")
	for v in [30, 40]:
		if not v in erlaubt:
			erlaubt.append(v)
	erlaubt.sort()
	_geaendert()
	log_event("Switch: Gi0/22 switchport trunk allowed vlan add 30,40")
	switch_konsole()


func _alle() -> void:
	Game.add_time(30, "netz")
	alle = true
	_geaendert()
	log_event("Switch: Gi0/22 switchport trunk allowed vlan all (Management-VLAN im Lager)")
	switch_konsole()


func _liste_setzen() -> void:
	Game.add_time(30, "netz")
	alle = false
	erlaubt = [20, 30, 40]
	_geaendert()
	log_event("Switch: Gi0/22 switchport trunk allowed vlan 20,30,40")
	switch_konsole()


func _speichern() -> void:
	Game.add_time(15, "netz")
	gespeichert = erlaubt.duplicate()
	alle_gespeichert = alle
	log_event("Switch: write memory")
	switch_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Jonas am Lager-PC „ipconfig /renew“ eingeben lassen", lager_pc])
	opts.append(["Terminal und Lager-WLAN prüfen lassen", lager_rest])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func lager_pc() -> void:
	Game.add_time(60, "netz")
	if _durch(20):
		pc_renew = true
		last_line = "Jonas am Telefon: „IPv4-Adresse 10.20.0.161, Gateway 10.20.0.1 – und das Warenwirtschaftsprogramm startet!“"
		log_event("Lager-PC: ipconfig /renew = 10.20.0.161")
	else:
		last_line = "Jonas: „Ein Fehler ist aufgetreten: Zeitüberschreitung … immer noch 169.254.12.7.“"
	_test_pruefen()
	talk_customer()


func lager_rest() -> void:
	Game.add_time(60, "sicht")
	var ok := _durch(30) and _durch(40)
	if ok:
		last_line = "Jonas: „Terminal zeigt ‚Verbunden‘, WLAN im Lager geht auch.“"
		if alle:
			last_line += " (Und das Lager sieht jetzt auch das Management-Netz der Switches …)"
	else:
		last_line = "Jonas: „Moment – das Terminal zeigt ‚Server nicht erreichbar‘, und das WLAN ist auch weg!“"
	if ok and pc_renew:
		_test_pruefen(true)
	talk_customer()



func _test_pruefen(rest: bool = false) -> void:
	if rest:
		_rest_ok = true
	if _behoben() and pc_renew and _rest_ok and not test_ok:
		test_ok = true
		log_event("Test: Lager-PC, Terminal und WLAN in Betrieb")


func informieren_text() -> String:
	return "Meister informieren (VLAN-Liste am Trunk nur ergänzen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "„add“ – das merke ich mir. Ohne ersetzt der Switch die ganze Liste? Gut, dass Jonas nicht noch das Terminal rausgeworfen hat."
	log_event("Meister informiert (allowed vlan add)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_trunk and asked.has("ip")


func admin_ziel() -> String:
	if not befund_trunk:
		return "Stehpult, Switch-Konsole: show interfaces trunk"
	if not _durch(20):
		return "Switch: Gi0/22 switchport trunk allowed vlan add 20"
	if _ungespeichert():
		return "Switch: write memory"
	if not test_ok:
		return "Lager-PC erneuern lassen, Terminal und WLAN prüfen (Gespräch)."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_trunk:
		return "Ein Trunk transportiert nur die VLANs, die er erlauben soll. Welche sind es an Gi0/22?"
	return "„switchport trunk allowed vlan 20“ ersetzt die Liste – zum Ergänzen braucht es „add“."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_trunk
		"kabel":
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
	var bronze: bool = _durch(20) and _durch(30) and _durch(40)
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and not ersetzt and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "VLAN 20, 30 und 40 laufen über den Trunk zum Lager"],
		[_behoben(), "Nur VLAN 20 ergänzt (kein „all“), gespeichert"],
		[test_ok, "Funktionstest: Lager-PC, Terminal und WLAN"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Trunk-Liste belegt, APIPA-Adresse erfragt"],
		[not ersetzt, "Terminal und WLAN nie getrennt"],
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
	var s := "Fragen: was geht nicht (nur der Lager-PC), welche Adresse (169.254), was hat Jonas eingestellt (Trunk). Kein zweites Kabel. "
	s += "Stehpult, Switch-Konsole: show interfaces trunk – Gi0/22 erlaubt nur 30,40. switchport trunk allowed vlan add 20 (ohne add wird die Liste ersetzt, „all“ bringt das Management-VLAN ins Lager), write memory. "
	s += "Lager-PC ipconfig /renew, Terminal und WLAN prüfen lassen, Ticket, Meister informieren."
	return s
