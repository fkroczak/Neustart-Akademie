class_name Fall527
extends FallAdmin
## Auftrag 5.27: „Neue Hofkameras bekommen keine Adresse“ – Jonas hat zwei Überwachungskameras an Switch-Port 19/20
## angeschlossen (PoE, neues Kamera-VLAN 50, Firewall-Schnittstelle KAMERA 10.50.0.1/24 ist angelegt). Der
## Netzwerk-Videorekorder (NVR) hat fest 10.50.0.10. Die Kameras blinken orange und finden sich im Rekorder nicht:
## Auf KAMERA läuft kein DHCP-Dienst. Methode: Firewall-Seite am Stehpult (`werkstatt_pc_optionen()`): Schnittstellen,
## DHCPv4 KAMERA (aus), Bereich 10.50.0.100–10.50.0.199 aktivieren, Leases ansehen; Rekorder sucht Kameras (Gespräch).
## Bereich mit der Rekorder-Adresse (.2–.254) = Adresskonflikt, Bronze. Falle: Kamera-Ports ins Werkstatt-VLAN 20
## (Kameras im Büronetz). Fehlerbild: netz-dhcp-vlan. Koordinaten: Firewall im Serverschrank, Seite am Werkstatt-PC.

const KAMERAS := [["Hof Einfahrt", "00:1c:27:4a:90:11", 19], ["Hof Lager", "00:1c:27:4a:90:5e", 20]]
const NVR := "10.50.0.10"

const FRAGEN_527 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Jonas hat die zwei neuen Kameras im Hof angeschlossen. Die blinken orange, und der Rekorder findet keine einzige.",
		"notiz": "Zwei Kameras blinken orange, Rekorder findet sie nicht."},
	{"id": "netz", "frage": "In welches Netz sollen die Kameras?",
		"antwort": "Jonas meinte, eigenes Kamera-Netz, VLAN 50. Die Ports hat er schon umgestellt, und an der Firewall gibt's dafür eine Schnittstelle.",
		"notiz": "Kamera-VLAN 50, Switch-Ports gesetzt, Firewall-Schnittstelle KAMERA vorhanden."},
	{"id": "nvr", "frage": "Welche Adresse hat der Rekorder?",
		"antwort": "Am Rekorder steht 10.50.0.10, fest eingestellt.",
		"notiz": "NVR fest 10.50.0.10 – nicht in den DHCP-Bereich."},
	# Fangfrage
	{"id": "buero", "falle": true, "frage": "Ich hänge die Kameras einfach ins normale Werkstattnetz.",
		"antwort": "Kameras zwischen unseren PCs? Jonas sagte, die sollen genau deshalb ein eigenes Netz haben.",
		"notiz": "Falle: Kameras ins Büronetz."},
]

const ZEILEN_527 := [
	{"id": "fa", "text": "Auftrag: Zwei Hofkameras im VLAN 50 bekommen keine Adresse, Rekorder findet sie nicht"},
	{"id": "befund", "text": "Befund: Schnittstelle KAMERA 10.50.0.1/24 aktiv, DHCPv4 für KAMERA deaktiviert, keine Leases"},
	{"id": "buero", "text": "Kamera-Ports 19/20 ins VLAN 20 umgestellt"},
	{"id": "inst", "text": "DHCPv4 KAMERA aktiviert: Bereich 10.50.0.100–10.50.0.199 (Rekorder .10 außerhalb)"},
	{"id": "test1", "text": "Test: Leases für beide Kameras, Rekorder zeigt beide Kameras mit Bild"},
	{"id": "kunde", "text": "Meister informiert: neues VLAN braucht Schnittstelle, DHCP und Regeln"},
]

var dhcp_an := false
var bereich := ""
var ports_vlan := 50
var befund_if := false
var befund_dhcp := false
var befund_leases := false
var test_ok := false
var buero_falle := false


func _init() -> void:
	last_line = "Die neuen Kameras im Hof gehen nicht. Jonas ist mit seinem Latein am Ende. Schaust du mal an der Firewall?"


func auftrag_id() -> String:
	return "5.27"


func titel() -> String:
	return "Auftrag 5.27: „Neue Hofkameras bekommen keine Adresse“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_527


func ticket_zeilen() -> Array:
	return ZEILEN_527


func ticket_nr() -> String:
	return "#20261224-527"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat zwei Überwachungskameras für den Hof gekauft.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Firewall (OPNsense) – Weboberfläche", firewall]]


func _konflikt() -> bool:
	return bereich == "voll"


func _kameras_ip() -> bool:
	return (dhcp_an and ports_vlan == 50) or ports_vlan == 20


func _behoben() -> bool:
	return dhcp_an and bereich == "richtig" and ports_vlan == 50


func firewall() -> void:
	Game.add_time(40, "netz")
	var t := "OPNsense · Dienste › DHCPv4\n\nSchnittstelle LAN (VLAN 20): aktiv, 10.20.0.100–10.20.0.199\nSchnittstelle GERAETE (VLAN 40): aktiv, 10.40.0.50–10.40.0.150\nSchnittstelle KAMERA (VLAN 50): %s" % (("aktiv, " + _bereich_text()) if dhcp_an else "deaktiviert")
	var opts: Array = []
	opts.append(["Schnittstellen › Übersicht", _schnittstellen])
	opts.append(["DHCPv4 › Leases", _leases])
	if not dhcp_an or bereich != "richtig":
		opts.append(["KAMERA: DHCP aktivieren, Bereich 10.50.0.100–10.50.0.199", _aktivieren.bind("richtig")])
	if not dhcp_an or bereich != "voll":
		opts.append(["KAMERA: DHCP aktivieren, Bereich 10.50.0.2–10.50.0.254", _aktivieren.bind("voll")])
	if ports_vlan == 50:
		opts.append(["Switch: Ports 19/20 in VLAN 20 (Werkstattnetz)", _buero])
	else:
		opts.append(["Switch: Ports 19/20 zurück in VLAN 50", _zurueck])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Firewall", t, opts, "", "Werkstatt-PC")
	if not befund_dhcp and not dhcp_an:
		befund_dhcp = true
		log_event("Firewall: DHCPv4 für KAMERA deaktiviert")


func _bereich_text() -> String:
	return "10.50.0.100–10.50.0.199" if bereich == "richtig" else "10.50.0.2–10.50.0.254"


func _schnittstellen() -> void:
	Game.add_time(20, "netz")
	var t := "Schnittstellen › Übersicht\n\nName      Gerät        VLAN  IPv4            Status\nWAN       igb0         –     198.51.100.20/29  aktiv\nLAN       igb1_vlan20  20    10.20.0.1/24      aktiv\nGERAETE   igb1_vlan40  40    10.40.0.1/24      aktiv\nGAST      igb1_vlan60  60    10.60.0.1/24      aktiv\nKAMERA    igb1_vlan50  50    10.50.0.1/24      aktiv"
	if not befund_if:
		befund_if = true
		log_event("Firewall: Schnittstelle KAMERA 10.50.0.1/24 aktiv")
	Game.hud.show_dialog("Firewall", t, [["Zurück", firewall]], "", "Werkstatt-PC")


func _leases() -> void:
	Game.add_time(20, "netz")
	var t := "DHCPv4 › Leases (KAMERA)\n\nIP-Adresse    MAC-Adresse        Hostname       Status\n"
	if dhcp_an and ports_vlan == 50:
		var ips := ["10.50.0.100", "10.50.0.101"] if bereich == "richtig" else ["10.50.0.2", "10.50.0.10"]
		for i in KAMERAS.size():
			t += "%-13s %s  cam-%-9s online\n" % [ips[i], KAMERAS[i][1], KAMERAS[i][0].get_slice(" ", 1).to_lower()]
		if bereich == "voll":
			t += "\nWarnung: 10.50.0.10 wird bereits von 00:1c:27:00:0a:01 verwendet (ARP-Konflikt)."
		if not befund_leases:
			befund_leases = true
			log_event("Firewall: Leases für beide Kameras")
	else:
		t += "(keine Leases)"
	Game.hud.show_dialog("Firewall", t, [["Zurück", firewall]], "", "Werkstatt-PC")


func _aktivieren(art: String) -> void:
	Game.add_time(45, "netz")
	dhcp_an = true
	bereich = art
	test_ok = false
	log_event("Firewall: DHCPv4 KAMERA aktiviert, Bereich %s" % _bereich_text())
	firewall()


func _buero() -> void:
	Game.add_time(40, "netz")
	ports_vlan = 20
	test_ok = false
	if not buero_falle:
		buero_falle = true
		malus.append([-10, "Kameras ins Werkstattnetz gehängt: Kameras und Rekorder getrennt, Kameras zwischen den PCs."])
	log_event("Switch: Ports 19/20 in VLAN 20 (Falle)")
	firewall()


func _zurueck() -> void:
	Game.add_time(40, "netz")
	ports_vlan = 50
	test_ok = false
	log_event("Switch: Ports 19/20 zurück in VLAN 50")
	firewall()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Am Rekorder „Kameras suchen“ lassen", rekorder])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func rekorder() -> void:
	Game.add_time(90, "sicht")
	if ports_vlan == 20:
		last_line = "Die Kameras leuchten grün, aber der Rekorder findet sie nicht – die stecken ja jetzt in einem anderen Netz."
	elif not dhcp_an:
		last_line = "Rekorder: „Keine Geräte gefunden.“ Die Kameras blinken weiter orange."
	elif _konflikt():
		last_line = "Eine Kamera ist da, aber der Rekorder meldet „IP-Adresskonflikt 10.50.0.10“ und verliert dauernd die Verbindung."
	else:
		last_line = "Rekorder: „2 Geräte gefunden – Hof Einfahrt 10.50.0.100, Hof Lager 10.50.0.101“. Beide zeigen Bild."
		if not test_ok:
			test_ok = true
			log_event("Rekorder: beide Kameras gefunden, Bild")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (neues VLAN braucht Schnittstelle und DHCP)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ein VLAN am Switch allein reicht also nicht. Ich sag Jonas, er soll beim nächsten Mal an DHCP denken."
	log_event("Meister informiert (VLAN, Schnittstelle, DHCP)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_if and befund_dhcp


func admin_ziel() -> String:
	if not befund_dhcp:
		return "Stehpult, Firewall-Seite: DHCPv4 prüfen"
	if not _behoben():
		return "DHCP für KAMERA aktivieren (Bereich ohne die Rekorder-Adresse)"
	if not test_ok:
		return "Rekorder Kameras suchen lassen (Gespräch)."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_dhcp:
		return "Orange blinkende Kameras warten meist auf eine Adresse. Wer verteilt im VLAN 50 Adressen?"
	return "Feste Adressen gehören nicht in den DHCP-Bereich."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"buero":
			return ports_vlan == 20
		"inst":
			return _behoben()
		"test1":
			return test_ok and befund_leases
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
	var bronze: bool = dhcp_an and ports_vlan == 50
	var silver: bool = _behoben() and test_ok and befund_leases and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("nvr") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Kameras bekommen im VLAN 50 eine Adresse"],
		[_behoben(), "DHCP KAMERA mit Bereich ohne die feste Rekorder-Adresse"],
		[test_ok and befund_leases, "Funktionstest: Leases geprüft, Rekorder zeigt beide Kameras"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Schnittstelle und fehlenden DHCP-Dienst belegt"],
		[asked.has("nvr"), "Feste Adresse des Rekorders erfragt"],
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
	var s := "Fragen: was geht nicht, welches Netz (VLAN 50), feste Adresse des Rekorders (10.50.0.10). Kameras nicht ins Büronetz. "
	s += "Stehpult, Firewall: Schnittstelle KAMERA 10.50.0.1/24 aktiv, DHCPv4 KAMERA deaktiviert. Bereich 10.50.0.100–10.50.0.199 aktivieren, Leases prüfen. "
	s += "Rekorder Kameras suchen lassen. Ticket, Meister informieren."
	return s
