class_name Fall529
extends FallAdmin
## Auftrag 5.29: „Fernwartung auf den Kamera-Rekorder geht nicht mehr“ – Der Kamera-Rekorder im VLAN 50 wurde getauscht
## und hat jetzt die Adresse 10.50.0.10. Die Portweiterleitung der Firewall (OPNsense, WAN TCP 8443 -> 443) zeigt noch
## auf das Altgerät 10.50.0.11 und lässt jede Quelle zu. Der Hersteller-Support verbindet sich von 198.51.100.20.
## Methode: Regel ansehen (Firewall › NAT › Portweiterleitung), ARP-Tabelle (10.50.0.11 ohne Eintrag), Protokoll
## (Pakete von 198.51.100.20 ohne Antwort), Ziel auf 10.50.0.10 ändern, Quelle auf die Support-Adresse beschränken,
## „Änderungen anwenden“, Test mit dem Support im Gespräch. Falle: alle Ports an den Rekorder weiterleiten (Abzug,
## höchstens Bronze); Fangfrage: Rekorder direkt ins Internet. Fehlerbild: netz-nat-ziel. Koordinaten: Werkbank 2.

const SUPPORT := "198.51.100.20"

const FRAGEN_529 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Der Kamera-Hersteller soll die Firmware vom Rekorder aktualisieren, kommt aber nicht drauf. Früher ging das über unsere Firewall.",
		"notiz": "Fernwartung des Herstellers auf den Rekorder scheitert."},
	{"id": "seit", "frage": "Hat sich am Rekorder etwas geändert?",
		"antwort": "Der alte ist letzte Woche kaputtgegangen, der neue hat Jonas eingerichtet. Läuft auch, die Kameras zeichnen auf.",
		"notiz": "Rekorder getauscht – neue Adresse?"},
	{"id": "wer", "frage": "Von welcher Adresse kommt der Support?",
		"antwort": "Steht in der Mail: „Unser Fernwartungszugang kommt von 198.51.100.20.“",
		"notiz": "Support-Adresse 198.51.100.20 – Quelle der Weiterleitung beschränken."},
	# Fangfrage
	{"id": "direkt", "falle": true, "frage": "Wir können den Rekorder auch direkt ans Internet hängen, dann braucht es keine Weiterleitung.",
		"antwort": "Direkt ins Internet? Da hängen unsere Hofkameras dran. Das klingt nicht gut.",
		"notiz": "Falle: Gerät ohne Firewall ins Internet stellen."},
]

const ZEILEN_529 := [
	{"id": "fa", "text": "Auftrag: Fernwartung des Herstellers auf den Kamera-Rekorder scheitert"},
	{"id": "befund", "text": "Befund: Portweiterleitung WAN 8443 zeigt auf 10.50.0.11 (Altgerät, kein ARP-Eintrag), Rekorder hat 10.50.0.10"},
	{"id": "alle", "text": "Alle Ports an den Rekorder weitergeleitet"},
	{"id": "inst", "text": "Weiterleitung WAN TCP 8443 -> 10.50.0.10:443, Quelle nur 198.51.100.20, angewendet"},
	{"id": "test1", "text": "Test: Support hat sich verbunden und die Firmware aktualisiert"},
	{"id": "kunde", "text": "Meister informiert: bei Gerätetausch Weiterleitungen und Adressen anpassen"},
]

var ziel_ip := "10.50.0.11"
var quelle := "beliebig"
var alle_ports := false
var offen := false
var aktiv_ziel := "10.50.0.11"
var aktiv_quelle := "beliebig"
var aktiv_alle := false
var befund_nat := false
var befund_arp := false
var befund_log := false
var test_ok := false


func _init() -> void:
	last_line = "Der Kamera-Hersteller kommt nicht mehr auf unseren Rekorder. Schau mal an der Firewall, das Stehpult ist frei."


func auftrag_id() -> String:
	return "5.29"


func titel() -> String:
	return "Auftrag 5.29: „Fernwartung auf den Kamera-Rekorder geht nicht mehr“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_529


func ticket_zeilen() -> Array:
	return ZEILEN_529


func ticket_nr() -> String:
	return "#20261224-529"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder will die Firmware des Kamera-Rekorders aktualisieren lassen.", "farbe": Color(0.25, 0.35, 0.3)}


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


func _regel_text(z: String, q: String, alle: bool) -> String:
	return "WAN  TCP  Quelle %-14s  Zielport %-9s ->  %s:%s" % [q, "1–65535" if alle else "8443", z, "1–65535" if alle else "443"]


func firewall() -> void:
	Game.add_time(40, "netz")
	var t := "OPNsense · Firewall › NAT › Portweiterleitung\n\n%s\n" % _regel_text(ziel_ip, quelle, alle_ports)
	if offen:
		t += "\nDie Konfiguration wurde geändert. Änderungen müssen angewendet werden."
	if not befund_nat:
		befund_nat = true
		log_event("Portweiterleitung: WAN 8443 -> %s:443, Quelle %s" % [ziel_ip, quelle])
	var opts: Array = []
	opts.append(["Diagnose › ARP-Tabelle (KAMERA)", _arp])
	opts.append(["Firewall › Protokoll (WAN, Port 8443)", _protokoll])
	if ziel_ip != "10.50.0.10":
		opts.append(["Regel bearbeiten: Ziel 10.50.0.10", _ziel])
	if quelle != SUPPORT:
		opts.append(["Regel bearbeiten: Quelle nur %s" % SUPPORT, _quelle])
	if not alle_ports:
		opts.append(["Regel bearbeiten: alle Ports (1–65535) an den Rekorder", _alle])
	if offen:
		opts.append(["Änderungen anwenden", _anwenden])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Firewall", t, opts, "i", "Werkstatt-PC")


func _arp() -> void:
	Game.add_time(20, "netz")
	if not befund_arp:
		befund_arp = true
		log_event("ARP-Tabelle: 10.50.0.10 Rekorder, 10.50.0.11 ohne Eintrag")
	Game.hud.show_dialog("Firewall", "OPNsense · Diagnose › ARP-Tabelle\n\nIP            MAC                Schnittstelle  Hersteller\n10.50.0.10    3c:84:6a:12:9e:01  KAMERA         Rekorder (neu)\n10.50.0.101   3c:84:6a:40:11:7c  KAMERA         Kamera Hof 1\n10.50.0.102   3c:84:6a:40:11:9a  KAMERA         Kamera Hof 2\n\n10.50.0.11: kein Eintrag (Gerät antwortet nicht)", [["Zurück", firewall]], "i", "Werkstatt-PC")


func _protokoll() -> void:
	Game.add_time(20, "netz")
	var ok := aktiv_ziel == "10.50.0.10"
	if not befund_log:
		befund_log = true
		log_event("Protokoll: %s -> 8443 weitergeleitet an %s" % [SUPPORT, aktiv_ziel])
	var t := "OPNsense · Firewall › Protokoll (Filter: Port 8443)\n\n09:02:11  pass  WAN  %s:51022  ->  %s:443  TCP  rdr\n09:02:14  pass  WAN  %s:51022  ->  %s:443  TCP  rdr\n09:02:20  pass  WAN  %s:51022  ->  %s:443  TCP  rdr\n\n%s" % [
		SUPPORT, aktiv_ziel, SUPPORT, aktiv_ziel, SUPPORT, aktiv_ziel,
		"Verbindungen werden aufgebaut." if ok else "Keine Antwort vom Ziel (SYN ohne SYN-ACK)."]
	Game.hud.show_dialog("Firewall", t, [["Zurück", firewall]], "i", "Werkstatt-PC")


func _ziel() -> void:
	Game.add_time(30, "netz")
	ziel_ip = "10.50.0.10"
	offen = true
	firewall()


func _quelle() -> void:
	Game.add_time(30, "netz")
	quelle = SUPPORT
	offen = true
	firewall()


func _alle() -> void:
	Game.add_time(30, "netz")
	alle_ports = true
	offen = true
	malus.append([-10, "Alle Ports an den Rekorder: Die Weboberfläche und jeder Dienst des Rekorders stehen offen im Internet."])
	log_event("Weiterleitung auf alle Ports erweitert (Falle)")
	firewall()


func _anwenden() -> void:
	Game.add_time(15, "netz")
	offen = false
	aktiv_ziel = ziel_ip
	aktiv_quelle = quelle
	aktiv_alle = alle_ports
	test_ok = false
	log_event("Änderungen angewendet: %s" % _regel_text(aktiv_ziel, aktiv_quelle, aktiv_alle))
	firewall()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Den Support anrufen: Verbindung testen", support_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func support_test() -> void:
	Game.add_time(60, "fragen")
	if aktiv_ziel != "10.50.0.10":
		last_line = "Support: „Zeitüberschreitung, wir erreichen nichts.“"
	elif aktiv_quelle != "beliebig" and aktiv_quelle != SUPPORT:
		last_line = "Support: „Verbindung abgelehnt.“"
	else:
		last_line = "Support: „Wir sind drauf, Firmware läuft.“ Fünf Minuten später: „Fertig, Rekorder startet neu.“"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Support verbunden, Firmware aktualisiert")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Weiterleitung beim Gerätetausch anpassen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Klar, die Firewall weiß ja nicht, dass ein neues Gerät dasteht. Kommt auf die Liste für den nächsten Tausch."
	log_event("Meister informiert (Weiterleitungen beim Gerätetausch)")
	talk_customer()


func _behoben() -> bool:
	return aktiv_ziel == "10.50.0.10" and not aktiv_alle


func _ursache_bekannt() -> bool:
	return befund_nat and befund_arp and asked.has("seit")


func admin_ziel() -> String:
	if not befund_nat:
		return "Werkstatt-PC am Stehpult: Firewall › NAT › Portweiterleitung"
	if not befund_arp:
		return "Firewall: ARP-Tabelle – welche Adresse hat der Rekorder?"
	if aktiv_ziel != "10.50.0.10":
		return "Regel: Ziel 10.50.0.10, Änderungen anwenden"
	if aktiv_quelle != SUPPORT:
		return "Regel: Quelle auf die Support-Adresse beschränken"
	if not test_ok:
		return "Support anrufen (Gespräch)."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_arp:
		return "Eine Weiterleitung zeigt fest auf eine Adresse. Hat das neue Gerät dieselbe? Die ARP-Tabelle der Firewall verrät es."
	return "Nur so viel öffnen wie nötig: ein Port, eine Quelle."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_nat and befund_arp
		"alle":
			return aktiv_alle
		"inst":
			return _behoben() and aktiv_quelle == SUPPORT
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
	var bronze: bool = aktiv_ziel == "10.50.0.10"
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and aktiv_quelle == SUPPORT and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Weiterleitung zeigt auf den neuen Rekorder"],
		[_behoben(), "Nur Port 8443 weitergeleitet"],
		[test_ok, "Funktionstest: Support verbunden"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[aktiv_quelle == SUPPORT and _ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Ursache mit ARP-Tabelle belegt, Quelle auf den Support beschränkt"],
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
	var s := "Fragen: was geht nicht, was hat sich geändert (Rekorder getauscht), Support-Adresse. Rekorder nicht direkt ins Internet. "
	s += "Stehpult, Firewall: NAT › Portweiterleitung (Ziel 10.50.0.11), ARP-Tabelle (Rekorder 10.50.0.10, .11 ohne Eintrag), Protokoll (SYN ohne Antwort). "
	s += "Ziel 10.50.0.10, Quelle 198.51.100.20, nur Port 8443, Änderungen anwenden. Support-Test, Ticket, Meister informieren."
	return s
