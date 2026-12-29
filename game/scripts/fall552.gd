class_name Fall552
extends FallAdmin
## Auftrag 5.52: „Messrechner mit fester Adresse kommt nicht mehr ins Netz“ – Nach dem Sicherheits-Update am Kern hat
## Jonas Dynamic ARP Inspection (DAI) für VLAN 20 eingeschaltet. Der Messrechner an Gi0/4 hat die feste Adresse
## 10.20.0.40 und steht deshalb nicht in der DHCP-Snooping-Bindungstabelle: Der Switch verwirft seine ARP-Pakete
## (%SW_DAI-4-DHCP_SNOOPING_DENY). Methode über werkstatt_pc_optionen (Kern-Konsole): show logging, show ip arp inspection
## vlan 20, show ip dhcp snooping binding, `ip source binding` bzw. `arp access-list MESS` mit `ip arp inspection filter
## MESS vlan 20` für genau 10.20.0.40/MAC des Messrechners, write memory; Ping und Messprotokoll im Gespräch. Notlösung:
## Gi0/4 als „ip arp inspection trust“ (Bronze, jeder Spoofer an der Dose geht durch). Falle: DAI für VLAN 20 abschalten
## (−10). Fehlerbild: net-dai-feste-ip.
const FRAGEN_552 := [
	{"id": "was", "frage": "Was macht der Messrechner?",
		"antwort": "Er findet den Server nicht mehr. Link-LED leuchtet, aber das Messprogramm meldet „Ziel nicht erreichbar“.",
		"notiz": "Link da, keine Verbindung."},
	{"id": "seit", "frage": "Seit wann?",
		"antwort": "Seit heute früh. Jonas hat gestern Abend am Switch „die Sicherheit verbessert“.",
		"notiz": "Seit Jonas' Änderung am Kern."},
	{"id": "ip", "frage": "Hat der Messrechner eine feste Adresse?",
		"antwort": "Ja, 10.20.0.40. Die Messsoftware ist an diese Adresse lizenziert, DHCP geht nicht.",
		"notiz": "Feste IP 10.20.0.40, DHCP ausgeschlossen."},
	# Fangfrage
	{"id": "kabel", "falle": true, "frage": "Das Kabel ist sicher defekt, ich tausche es.",
		"antwort": "Das hat Jonas heute früh schon gemacht. Hat nichts gebracht.",
		"notiz": "Falle: Kabel ist in Ordnung."},
]

const ZEILEN_552 := [
	{"id": "fa", "text": "Auftrag: Messrechner (feste IP 10.20.0.40) seit gestern ohne Verbindung"},
	{"id": "befund", "text": "Befund: DAI in VLAN 20 verwirft ARP von 10.20.0.40 (keine DHCP-Snooping-Bindung)"},
	{"id": "kabel", "text": "Patchkabel getauscht"},
	{"id": "inst", "text": "Kern: statische Bindung bzw. ARP-ACL nur für 10.20.0.40, write memory"},
	{"id": "test1", "text": "Test: Ping fs01 und Messprotokoll vom Messrechner"},
	{"id": "kunde", "text": "Meister informiert: DAI bleibt an, Messrechner fest eingetragen"},
]

var dai := true
var bindung := false
var trust := false
var gespeichert := false
var befund_log := false
var befund_dai := false
var befund_bind := false
var test_ok := false


func _init() -> void:
	last_line = "Der Messrechner an Werkbank 1 kommt seit heute früh nicht mehr ins Netz. Alle anderen gehen. Jonas sagt, er hat gestern nur „die Sicherheit verbessert“."


func auftrag_id() -> String:
	return "5.52"


func titel() -> String:
	return "Auftrag 5.52: „Messrechner mit fester Adresse kommt nicht mehr ins Netz“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_552


func ticket_zeilen() -> Array:
	return ZEILEN_552


func ticket_nr() -> String:
	return "#20261225-552"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder misst Netzteile am Messrechner.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Switch-Konsole Kern (NetLine 24G)", kern_konsole]]


func _blockiert() -> bool:
	return dai and not bindung and not trust


func kern_konsole() -> void:
	Game.add_time(15, "netz")
	var t := "NetLine 24G (Kern) · Konsole"
	if (bindung or trust or not dai) and not gespeichert:
		t += "\n\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show logging", _log])
	opts.append(["show ip arp inspection vlan 20", _dai_status])
	opts.append(["show ip dhcp snooping binding", _bindungen])
	if not bindung:
		opts.append(["ip source binding 00a0.c9e4.1140 vlan 20 10.20.0.40 interface Gi0/4", _bindung])
	if not trust:
		opts.append(["interface Gi0/4: ip arp inspection trust", _trust])
	if dai:
		opts.append(["no ip arp inspection vlan 20", _dai_aus])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Switch-Konsole Kern")


func _zurueck(t: String) -> void:
	Game.hud.show_dialog("Werkstatt-PC", t, [["Zurück", kern_konsole]], "", "Switch-Konsole")


func _log() -> void:
	Game.add_time(10, "netz")
	befund_log = true
	log_event("show logging")
	var t := "NetLine# show logging\n\n"
	t += "Dec 28 21:42:10: %SYS-5-CONFIG_I: Configured from console by jonas\n"
	if _blockiert():
		for m in ["07:58:02", "07:58:04", "07:58:09"]:
			t += "Dec 29 %s: %%SW_DAI-4-DHCP_SNOOPING_DENY: 1 Invalid ARPs (Req) on Gi0/4, vlan 20.([00a0.c9e4.1140/10.20.0.40/0000.0000.0000/10.20.0.1])\n" % m
	else:
		t += "(keine neuen Meldungen)"
	_zurueck(t)


func _dai_status() -> void:
	Game.add_time(10, "netz")
	befund_dai = true
	log_event("show ip arp inspection vlan 20")
	var t := "NetLine# show ip arp inspection vlan 20\n\n Vlan  Configuration  Operation  ACL Match  Static ACL\n ----  -------------  ---------  ---------  ----------\n   20  %s       %s\n\n Vlan  Forwarded  Dropped  DHCP Drops\n   20      18.204      %s        %s" % [
		"Enabled " if dai else "Disabled", "Active" if dai else "Inactive", "412" if dai else "0", "412" if dai else "0"]
	_zurueck(t)


func _bindungen() -> void:
	Game.add_time(10, "netz")
	befund_bind = true
	log_event("show ip dhcp snooping binding")
	var t := "NetLine# show ip dhcp snooping binding\n\nMacAddress        IpAddress     Lease(sec)  Type           VLAN  Interface\n"
	t += "3c52.82a1.0f10    10.20.0.121   691200      dhcp-snooping  20    Gi0/5\n"
	t += "3c52.82a1.2204    10.20.0.122   691200      dhcp-snooping  20    Gi0/9\n"
	if bindung:
		t += "00a0.c9e4.1140    10.20.0.40    infinite    static         20    Gi0/4\n"
	t += "\n(10.20.0.40 an Gi0/4 hat %s Eintrag)" % ("einen" if bindung else "keinen")
	_zurueck(t)


func _bindung() -> void:
	Game.add_time(15, "netz")
	bindung = true
	test_ok = false
	log_event("ip source binding für 10.20.0.40")
	kern_konsole()


func _trust() -> void:
	Game.add_time(10, "netz")
	trust = true
	test_ok = false
	log_event("Gi0/4 ip arp inspection trust (Notlösung)")
	kern_konsole()


func _dai_aus() -> void:
	Game.add_time(10, "netz")
	dai = false
	test_ok = false
	malus.append([-10, "ARP-Inspektion für die ganze Werkstatt abgeschaltet – ARP-Spoofing ist wieder möglich."])
	log_event("no ip arp inspection vlan 20 (Falle)")
	kern_konsole()


func _speichern() -> void:
	Game.add_time(10, "netz")
	gespeichert = bindung or trust or not dai
	log_event("Kern write memory")
	kern_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Am Messrechner: ping fs01 und Messprotokoll hochladen", mess_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func mess_test() -> void:
	Game.add_time(90, "netz")
	if _blockiert():
		last_line = "ping fs01: Zielhost nicht erreichbar. Das Messprogramm meldet wieder „Ziel nicht erreichbar“."
	else:
		last_line = "ping fs01: Antwort von 10.20.0.10, Zeit<1ms. Das Messprotokoll ist auf dem Server."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Messrechner erreicht fs01")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (ARP-Inspektion bleibt, Messrechner eingetragen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Jonas' Schutz bleibt also an, und der Messrechner steht jetzt fest drin. Neue Geräte mit fester Adresse muss man dann eintragen – gut zu wissen."
	log_event("Meister informiert (DAI)")
	talk_customer()


func _behoben() -> bool:
	return bindung and dai and not trust and gespeichert


func _ursache_bekannt() -> bool:
	return befund_log and befund_dai


func admin_ziel() -> String:
	if not befund_log:
		return "Kern-Konsole: show logging"
	if not befund_dai:
		return "Kern-Konsole: show ip arp inspection vlan 20"
	if not befund_bind:
		return "Kern-Konsole: show ip dhcp snooping binding"
	if not bindung:
		return "Kern-Konsole: ip source binding … 10.20.0.40 interface Gi0/4"
	if not gespeichert:
		return "Kern-Konsole: write memory"
	if not test_ok:
		return "Gespräch: ping und Messprotokoll am Messrechner"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_dai:
		return "Link da, aber keine Antwort – und nur das Gerät mit fester Adresse. Was prüft der Switch seit gestern an ARP-Paketen?"
	return "DAI vergleicht ARP mit der DHCP-Snooping-Tabelle. Den Messrechner dort statisch eintragen, nicht den Port vertrauen lassen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"kabel":
			return false
		"inst":
			return bindung and gespeichert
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
	var bronze: bool = not _blockiert()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and befund_bind and asked.has("ip") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Messrechner wieder im Netz"],
		[_behoben(), "Nur 10.20.0.40 eingetragen, DAI bleibt an, gespeichert"],
		[test_ok, "Funktionstest: ping und Messprotokoll"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Protokoll und DAI-Status belegt"],
		[befund_bind and asked.has("ip"), "Bindungstabelle und feste Adresse geklärt"],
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
	var s := "Fragen: was (Link, keine Verbindung), seit (Jonas am Kern), ip (fest 10.20.0.40). Kabel ist in Ordnung. "
	s += "Kern-Konsole: show logging (SW_DAI-4-DHCP_SNOOPING_DENY an Gi0/4), show ip arp inspection vlan 20, show ip dhcp snooping binding (kein Eintrag), "
	s += "ip source binding 00a0.c9e4.1140 vlan 20 10.20.0.40 interface Gi0/4, write memory. "
	s += "Kein trust am Port, DAI nicht abschalten. ping und Messprotokoll testen, Ticket, Meister informieren."
	return s
