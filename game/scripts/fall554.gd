class_name Fall554
extends FallAdmin
## Auftrag 5.54: „Gäste-WLAN seit dem Aufräumen am Switch tot“ – Jonas hat am Kern-Switch „unbenutzte“ VLANs
## gelöscht und dabei `no vlan 30` eingegeben. Die Access-Ports Gi0/17–21 der Gäste-APs stehen weiter in VLAN 30, sind
## ohne VLAN aber „inactive“: Die APs strahlen, Gäste bekommen keine Adresse. Gespeichert ist der Zustand auch schon.
## Methode: Gast-Handy im Gespräch, Switch-Konsole über werkstatt_pc_optionen(): `show interfaces status` (Gi0/17–21
## inactive), `show vlan brief` (VLAN 30 fehlt), `show archive log config all` (jonas: no vlan 30), `vlan 30` + `name
## Gaeste-WLAN`, `write memory`; Test im Gespräch. Ungespeichert oder ohne Namen = Bronze. Falle: Ports in VLAN 20
## (Gäste im Firmennetz, −10). Fangfrage: Access Points defekt. Fehlerbild: net-vlan-geloescht.
## Koordinaten: Werkstatt-PC WB2 (Switch-Konsole), Gast-Handy im Gespräch.
const FRAGEN_554 := [
	{"id": "was", "frage": "Was sehen die Gäste?",
		"antwort": "Das WLAN „Gaeste“ ist da, das Handy verbindet sich, dann kommt „Keine IP-Adresse erhalten“.",
		"notiz": "SSID da, keine IP-Adresse."},
	{"id": "seit", "frage": "Was wurde zuletzt am Netz gemacht?",
		"antwort": "Jonas hat gestern am Switch aufgeräumt, „alte VLANs raus, die keiner braucht“.",
		"notiz": "Jonas hat gestern VLANs gelöscht."},
	{"id": "intern", "frage": "Geht das interne WLAN?",
		"antwort": "Ja, unsere Tablets im Firmen-WLAN laufen ganz normal.",
		"notiz": "Nur das Gäste-WLAN betroffen."},
	# Fangfrage
	{"id": "ap", "falle": true, "frage": "Dann sind die Access Points hinüber, ich bestelle neue.",
		"antwort": "Alle fünf gleichzeitig? Die senden doch, das Firmen-WLAN kommt über dieselben Geräte.",
		"notiz": "Falle: APs sind in Ordnung."},
]

const ZEILEN_554 := [
	{"id": "fa", "text": "Auftrag: Gäste bekommen im WLAN keine Adresse"},
	{"id": "befund", "text": "Befund: VLAN 30 gelöscht (no vlan 30), Gi0/17–21 inactive"},
	{"id": "ap", "text": "Access Points getauscht"},
	{"id": "inst", "text": "vlan 30, name Gaeste-WLAN, write memory"},
	{"id": "test1", "text": "Test: Gast-Handy bekommt 10.30.0.x, Webseite lädt"},
	{"id": "kunde", "text": "Meister informiert: VLANs nur nach Prüfung der Ports löschen"},
]

var vlan30 := false
var name_ok := false
var gespeichert := false
var ports20 := false
var befund_handy := false
var befund_status := false
var befund_vlan := false
var befund_archiv := false
var test_ok := false


func _init() -> void:
	last_line = "Im Wartebereich geht das Gäste-WLAN nicht mehr. Verbinden klappt, aber dann passiert nichts. Seit heute früh."


func auftrag_id() -> String:
	return "5.54"


func titel() -> String:
	return "Auftrag 5.54: „Gäste-WLAN seit dem Aufräumen am Switch tot“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_554


func ticket_zeilen() -> Array:
	return ZEILEN_554


func ticket_nr() -> String:
	return "#20261225-554"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder betreut den Wartebereich mit Gäste-WLAN.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Switch-Konsole (Kern, NetLine 24G)", switch_konsole]]


func gast_online() -> bool:
	return vlan30 or ports20


func switch_konsole() -> void:
	Game.add_time(30, "netz")
	var t := "NetLine 24G · Konsole 115200 Baud\n\nNetLine#"
	if vlan30 and not gespeichert:
		t += "\n\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show interfaces status", _status])
	opts.append(["show vlan brief", _vlans])
	opts.append(["show archive log config all", _archiv])
	if not vlan30:
		opts.append(["conf t / vlan 30", _vlan30])
	elif not name_ok:
		opts.append(["vlan 30 / name Gaeste-WLAN", _name])
	if not ports20:
		opts.append(["interface range Gi0/17-21 / switchport access vlan 20", _ports20])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Switch-Konsole", t, opts, "", "Werkstatt-PC")


func _status() -> void:
	Game.add_time(15, "netz")
	if not befund_status:
		befund_status = true
		log_event("show interfaces status: Gi0/17-21 %s" % ("connected" if gast_online() else "inactive"))
	var st := "connected" if gast_online() else "inactive "
	var v := "20" if ports20 else "30"
	var t := "NetLine# show interfaces status\n\nPort    Name         Status       Vlan  Duplex Speed Type\nGi0/16  WB3-4        connected    20    a-full a-1000 10/100/1000BaseTX\n"
	for i in range(17, 22):
		t += "Gi0/%d  AP-Gast-%d    %s    %s    a-full a-1000 10/100/1000BaseTX\n" % [i, i - 16, st, v]
	t += "Gi0/22  Uplink Lager connected    trunk a-full a-1000 10/100/1000BaseTX"
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _vlans() -> void:
	Game.add_time(15, "netz")
	if not befund_vlan:
		befund_vlan = true
		log_event("show vlan brief: VLAN 30 %s" % ("da" if vlan30 else "fehlt"))
	var t := "NetLine# show vlan brief\n\nVLAN Name                 Status    Ports\n---- -------------------- --------- ------------------------\n1    default              active\n20   Werkstatt            active    Gi0/1-Gi0/16%s\n23   Management           active    Gi0/23\n" % (", Gi0/17-Gi0/21" if ports20 else "")
	if vlan30:
		t += "30   %s active    %s\n" % ["Gaeste-WLAN         " if name_ok else "VLAN0030            ", "" if ports20 else "Gi0/17-Gi0/21"]
	t += "40   Geraete              active"
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _archiv() -> void:
	Game.add_time(20, "netz")
	if not befund_archiv:
		befund_archiv = true
		log_event("Archiv: jonas no vlan 30")
	var t := "NetLine# show archive log config all\n\n idx   sess   user@line      Logged command\n  41     12   jonas@vty0     |vlan 99\n  42     12   jonas@vty0     |no vlan 99\n  43     12   jonas@vty0     |no vlan 31\n  44     12   jonas@vty0     |no vlan 30\n  45     12   jonas@vty0     |end\n  46     12   jonas@vty0     |write memory"
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _vlan30() -> void:
	Game.add_time(15, "netz")
	vlan30 = true
	gespeichert = false
	test_ok = false
	log_event("vlan 30 angelegt")
	switch_konsole()


func _name() -> void:
	Game.add_time(10, "netz")
	name_ok = true
	gespeichert = false
	log_event("name Gaeste-WLAN")
	switch_konsole()


func _ports20() -> void:
	Game.add_time(20, "netz")
	if not ports20:
		ports20 = true
		gespeichert = false
		test_ok = false
		malus.append([-10, "Gäste-APs ins VLAN 20 gesteckt: Gäste landen im Firmennetz neben fs01."])
		log_event("Gi0/17-21 in VLAN 20 (Falle)")
	switch_konsole()


func _speichern() -> void:
	Game.add_time(10, "netz")
	gespeichert = true
	log_event("write memory")
	switch_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Gast-Handy im Wartebereich: mit „Gaeste“ verbinden, Webseite öffnen", handy_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func handy_test() -> void:
	Game.add_time(60, "sicht")
	befund_handy = true
	if ports20:
		last_line = "Gast-Handy: verbunden, Adresse 10.20.0.143 – und im Netzwerk taucht „fs01“ auf. Das sollte ein Gast nicht sehen."
	elif vlan30:
		last_line = "Gast-Handy: verbunden, Adresse 10.30.0.118, Webseite lädt."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Test: Gast-Handy 10.30.0.118")
	else:
		last_line = "Gast-Handy: verbunden, aber „Keine IP-Adresse erhalten“."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (VLAN 30 wiederhergestellt)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "„Unbenutzt“ war es also nicht. Ich sage Jonas, er soll vorher mit show vlan nachsehen, welche Ports drin sind."
	log_event("Meister informiert (VLAN gelöscht)")
	talk_customer()


func _behoben() -> bool:
	return vlan30 and gespeichert and not ports20


func _ursache_bekannt() -> bool:
	return befund_status and befund_vlan


func admin_ziel() -> String:
	if not befund_handy:
		return "Gespräch: Gast-Handy testen"
	if not befund_status:
		return "Switch-Konsole: show interfaces status"
	if not befund_vlan:
		return "Switch-Konsole: show vlan brief"
	if not vlan30:
		return "Switch-Konsole: vlan 30"
	if not name_ok:
		return "Switch-Konsole: name Gaeste-WLAN"
	if not gespeichert:
		return "Switch-Konsole: write memory"
	if not test_ok:
		return "Gespräch: Gast-Handy testen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_vlan:
		return "Die APs senden, aber die Ports sind „inactive“. Gibt es das VLAN, in dem sie stehen, überhaupt noch?"
	return "VLAN 30 neu anlegen, Namen setzen, write memory. Die Ports nicht ins Firmen-VLAN stecken."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"ap":
			return false
		"inst":
			return vlan30 and name_ok and gespeichert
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
	var bronze: bool = gast_online()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and name_ok and befund_archiv and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Gäste bekommen eine Adresse"],
		[_behoben(), "VLAN 30 neu angelegt und gespeichert, Gäste getrennt"],
		[test_ok, "Funktionstest: Gast-Handy"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Portstatus und VLAN-Liste belegt"],
		[name_ok and befund_archiv, "Ursache im Änderungsarchiv belegt, Name wiederhergestellt"],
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
	var s := "Fragen: was (keine IP-Adresse), seit (Jonas hat VLANs gelöscht), intern (geht). APs sind nicht defekt. "
	s += "Gast-Handy, Switch-Konsole: show interfaces status (Gi0/17–21 inactive), show vlan brief (30 fehlt), "
	s += "show archive log config all (no vlan 30), vlan 30, name Gaeste-WLAN, write memory. Gast-Handy, Ticket, Meister informieren."
	return s
