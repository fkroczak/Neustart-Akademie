class_name Fall549
extends FallAdmin
## Auftrag 5.49: „Werkhalle: Neue PCs bekommen keine Adresse“ – Für die Werkhalle gibt es seit gestern VLAN 80
## (10.80.0.0/24, Gateway 10.80.0.1 als SVI auf dem Kern-Switch). Der DHCP-Server ist fs01 (10.20.0.10, Bereich 10.80.0.0
## schon angelegt), aber am SVI Vlan80 fehlt `ip helper-address`: DHCP-Broadcasts bleiben im VLAN, PCs zeigen 169.254.x.x.
## Methode: Kern-Konsole über werkstatt_pc_optionen: show running-config interface Vlan80 (kein helper),
## Vergleich Vlan20 (helper 10.20.0.10), `ip helper-address 10.20.0.10`, write memory; DHCP-Leases auf fs01 ansehen;
## `ipconfig /renew` am Hallen-PC im Gespräch. Notlösung: feste IP am PC (Bronze). Falle: DHCP-Pool auf dem Switch
## mit gleichem Bereich (doppelte Vergabe, −10). Fehlerbild: net-helper-address.
const FRAGEN_549 := [
	{"id": "was", "frage": "Was zeigen die PCs in der Werkhalle?",
		"antwort": "„Kein Internet“. Jonas sagt, die haben eine Adresse mit 169.254.",
		"notiz": "APIPA 169.254.x.x."},
	{"id": "neu", "frage": "Was wurde für die Werkhalle eingerichtet?",
		"antwort": "Neues VLAN 80, der Kern-Switch macht das Routing. Auf fs01 hat Jonas den DHCP-Bereich angelegt.",
		"notiz": "VLAN 80, Routing Kern, Bereich auf fs01."},
	{"id": "andere", "frage": "Wie bekommen die Büro-PCs ihre Adresse?",
		"antwort": "Auch von fs01, das läuft seit Jahren.",
		"notiz": "VLAN 20 bekommt DHCP von fs01."},
	# Fangfrage
	{"id": "kabel", "falle": true, "frage": "Dann sind die Kabel in der Halle wohl falsch aufgelegt.",
		"antwort": "Die Link-Lampen leuchten aber alle, und Jonas hat sie durchgemessen.",
		"notiz": "Falle: Verkabelung ist in Ordnung."},
]

const ZEILEN_549 := [
	{"id": "fa", "text": "Auftrag: PCs im VLAN 80 ohne IP-Adresse"},
	{"id": "befund", "text": "Befund: SVI Vlan80 ohne ip helper-address, DHCP-Anfragen erreichen fs01 nicht"},
	{"id": "kabel", "text": "Verkabelung Werkhalle erneuert"},
	{"id": "inst", "text": "Kern: interface Vlan80 ip helper-address 10.20.0.10, write memory"},
	{"id": "test1", "text": "Test: Hallen-PC bekommt 10.80.0.x, Lease auf fs01 sichtbar"},
	{"id": "kunde", "text": "Meister informiert: bei neuen VLANs helper-address mit einrichten"},
]

var helper := false
var gespeichert := false
var pool_switch := false
var fest := false
var befund_sv80 := false
var befund_sv20 := false
var befund_leases := false
var test_ok := false


func _init() -> void:
	last_line = "Die neuen PCs in der Werkhalle haben kein Netz. Das VLAN ist eingerichtet, der DHCP-Bereich auch. Was fehlt da?"


func auftrag_id() -> String:
	return "5.49"


func titel() -> String:
	return "Auftrag 5.49: „Werkhalle: Neue PCs bekommen keine Adresse“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_549


func ticket_zeilen() -> Array:
	return ZEILEN_549


func ticket_nr() -> String:
	return "#20261225-549"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat die Werkhalle ans Netz bringen lassen.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Switch-Konsole Kern (NetLine 24G)", kern_konsole], ["DHCP auf fs01: Bereich 10.80.0.0 – Adressleases", leases]]


func adresse() -> String:
	if fest:
		return "10.80.0.50 (fest)"
	if helper or pool_switch:
		return "10.80.0.101"
	return "169.254.37.212"


func kern_konsole() -> void:
	Game.add_time(15, "netz")
	var t := "NetLine 24G (Kern) · Konsole"
	if (helper or pool_switch) and not gespeichert:
		t += "\n\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show running-config interface Vlan80", _sv80])
	opts.append(["show running-config interface Vlan20", _sv20])
	if not helper:
		opts.append(["interface Vlan80: ip helper-address 10.20.0.10", _helper])
	if not pool_switch:
		opts.append(["ip dhcp pool WERKHALLE: network 10.80.0.0 255.255.255.0, default-router 10.80.0.1", _pool])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Switch-Konsole Kern")


func _zurueck(t: String) -> void:
	Game.hud.show_dialog("Werkstatt-PC", t, [["Zurück", kern_konsole]], "", "Switch-Konsole")


func _sv80() -> void:
	Game.add_time(10, "netz")
	befund_sv80 = true
	log_event("show run int Vlan80: helper %s" % ("ja" if helper else "nein"))
	var t := "NetLine# show running-config interface Vlan80\n\ninterface Vlan80\n description Werkhalle\n ip address 10.80.0.1 255.255.255.0\n"
	if helper:
		t += " ip helper-address 10.20.0.10\n"
	_zurueck(t + "end")


func _sv20() -> void:
	Game.add_time(10, "netz")
	befund_sv20 = true
	log_event("show run int Vlan20: helper 10.20.0.10")
	_zurueck("NetLine# show running-config interface Vlan20\n\ninterface Vlan20\n description Buero\n ip address 10.20.0.1 255.255.255.0\n ip helper-address 10.20.0.10\nend")


func _helper() -> void:
	Game.add_time(10, "netz")
	helper = true
	test_ok = false
	log_event("Vlan80 ip helper-address 10.20.0.10")
	kern_konsole()


func _pool() -> void:
	Game.add_time(15, "netz")
	pool_switch = true
	test_ok = false
	malus.append([-10, "Zweiter DHCP-Server mit demselben Bereich – Switch und fs01 vergeben dieselben Adressen doppelt."])
	log_event("DHCP-Pool auf dem Kern-Switch (Falle)")
	kern_konsole()


func _speichern() -> void:
	Game.add_time(10, "netz")
	gespeichert = helper or pool_switch
	log_event("Kern write memory")
	kern_konsole()


func leases() -> void:
	Game.add_time(15, "netz")
	befund_leases = true
	var t := "DHCP · fs01 · Bereich [10.80.0.0] Werkhalle\n\nAdressbereich 10.80.0.100 – 10.80.0.199, Router 10.80.0.1, DNS 10.20.0.10\n\nAdressleases:\n"
	if helper and test_ok:
		t += "10.80.0.101   HALLE-PC1   läuft ab in 8 Tagen"
	elif helper:
		t += "(keine – PCs haben noch keine neue Anfrage geschickt)"
	else:
		t += "(keine)"
	Game.hud.show_dialog("Werkstatt-PC", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "DHCP")


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Werkhalle: am HALLE-PC1 ipconfig /renew und ping fs01", hallen_test])
	if not fest:
		opts.append(["Werkhalle: HALLE-PC1 feste Adresse 10.80.0.50 geben", _fest])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func hallen_test() -> void:
	Game.add_time(90, "netz")
	var a := adresse()
	if a.begins_with("169"):
		last_line = "ipconfig /renew: Zeitüberschreitung bei der Verbindung mit dem DHCP-Server. Adresse 169.254.37.212."
	elif fest:
		last_line = "HALLE-PC1 hat die feste 10.80.0.50 und pingt fs01. Die anderen sieben Hallen-PCs aber nicht."
	elif pool_switch:
		last_line = "HALLE-PC1 hat 10.80.0.101 – laut fs01 ist die aber auch an HALLE-PC3 vergeben. Adresskonflikt!"
	else:
		last_line = "HALLE-PC1: 10.80.0.101 von DHCP-Server 10.20.0.10, ping fs01 in 1 ms. Die anderen Hallen-PCs ziehen nach."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Hallen-PC: Adresse von fs01")
	talk_customer()


func _fest() -> void:
	Game.add_time(120, "netz")
	fest = true
	log_event("HALLE-PC1 feste Adresse (Notlösung)")
	last_line = "HALLE-PC1 hat jetzt 10.80.0.50 fest eingestellt."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (helper-address bei neuen VLANs)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der Switch muss die Anfrage also weiterreichen. Kommt in unsere VLAN-Checkliste."
	log_event("Meister informiert (DHCP-Relay)")
	talk_customer()


func _behoben() -> bool:
	return helper and not pool_switch and not fest and gespeichert


func _ursache_bekannt() -> bool:
	return befund_sv80 and befund_sv20


func admin_ziel() -> String:
	if not befund_sv80:
		return "Kern-Konsole: show running-config interface Vlan80"
	if not befund_sv20:
		return "Kern-Konsole: Vergleich mit Vlan20"
	if not helper:
		return "Kern-Konsole: interface Vlan80 ip helper-address 10.20.0.10"
	if not gespeichert:
		return "Kern-Konsole: write memory"
	if not test_ok:
		return "Gespräch: ipconfig /renew am Hallen-PC"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_sv80:
		return "DHCP-Anfragen sind Broadcasts und bleiben im VLAN. Wie kommen sie aus VLAN 20 zu fs01? Vergleiche die SVIs."
	return "Am SVI Vlan80 fehlt ip helper-address 10.20.0.10. Eintragen, speichern, am PC erneuern."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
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
	var bronze: bool = not adresse().begins_with("169")
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and befund_leases and asked.has("neu") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Hallen-PC hat eine Adresse"],
		[_behoben(), "DHCP-Relay auf fs01, gespeichert"],
		[test_ok, "Funktionstest: Adresse und ping"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: SVIs verglichen"],
		[befund_leases and asked.has("neu"), "Einrichtung erfragt, Leases auf fs01 geprüft"],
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
	var s := "Fragen: was (169.254), neu (VLAN 80, Bereich auf fs01), andere (VLAN 20 klappt). Kabel sind in Ordnung. "
	s += "Kern-Konsole: show running-config interface Vlan80 (kein helper), Vlan20 (helper 10.20.0.10), "
	s += "interface Vlan80 ip helper-address 10.20.0.10, write memory. Kein zweiter DHCP-Pool auf dem Switch, keine festen Adressen. "
	s += "ipconfig /renew in der Halle, Leases auf fs01, Ticket, Meister informieren."
	return s
