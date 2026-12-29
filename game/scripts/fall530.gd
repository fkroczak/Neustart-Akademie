class_name Fall530
extends FallAdmin
## Auftrag 5.30: „Gäste-WLAN verbunden, aber keine Webseite lädt“ – Seit Jonas die Firewall nach dem Update neu eingerichtet hat (VLAN 30,
## Firewall-Schnittstelle GAST, 10.30.0.0/24) verbinden sich Kundenhandys, aber keine Seite lädt. DHCP verteilt
## 10.30.0.1 als DNS-Server, der Resolver der Firewall (Unbound) lauscht aber nur auf der Schnittstelle LAN.
## Per IP geht alles. Methode: Gast-Handy im Gespräch (Netzwerkinfo, Webseite, Ping 1.1.1.1), Firewall-Seite am
## Stehpult (`werkstatt_pc_optionen()`): Live-Protokoll (UDP 53 an 10.30.0.1 erlaubt, keine Antwort), Unbound
## „Netzwerkschnittstellen“ um GAST ergänzen und anwenden, Gast-Handy neu testen. Der DNS-Filter (Sperrliste) soll für
## Gäste gelten: öffentlicher DNS per DHCP = Bronze (Filter umgangen). Falle: Unbound auf „Alle“ inkl. WAN (offener
## Resolver, Abzug). Fehlerbild: netz-dns-gast. Keine Koordinaten außer Werkbank 2 (Werkstatt-PC) und Stehpult.

const SCHNITTSTELLEN := ["LAN", "GAST", "KAMERA", "WAN"]

const FRAGEN_530 := [
	{"id": "was", "frage": "Was genau sehen die Kunden?",
		"antwort": "Das Handy sagt „Verbunden“, aber der Browser meldet „Keine Internetverbindung“. Seit Jonas die Firewall nach dem Update neu eingerichtet hat.",
		"notiz": "WLAN verbunden, Webseiten laden nicht, seit der Neueinrichtung der Firewall."},
	{"id": "filter", "frage": "Läuft für die Gäste ein Filter, der beachtet werden muss?",
		"antwort": "Ja, der Werbe- und Jugendschutzfilter der Firewall muss auch für Gäste gelten. Hier sitzen oft Schüler mit ihren Eltern.",
		"notiz": "DNS-Sperrliste der Firewall soll für Gäste gelten: kein fremder DNS-Server."},
	{"id": "seit", "frage": "Was hat Jonas an der Firewall gemacht?",
		"antwort": "Nach dem Update hat er sie zurückgesetzt und alles neu eingerichtet: Schnittstellen, Regeln, DHCP. Das Firmennetz läuft ja.",
		"notiz": "Firewall nach Update neu eingerichtet; LAN läuft, GAST nicht."},
	# Fangfrage
	{"id": "router", "falle": true, "frage": "Ich stelle einfach wieder einen eigenen Router für die Gäste hin.",
		"antwort": "Den haben wir abgeschafft, weil er nicht gefiltert hat und am Firmennetz hing.",
		"notiz": "Falle: Rückbau statt Lösung."},
]

const ZEILEN_530 := [
	{"id": "fa", "text": "Auftrag: Gäste-WLAN verbunden, aber keine Webseite lädt"},
	{"id": "befund", "text": "Befund: Gast-Handy hat DNS 10.30.0.1, Ping auf IP geht; Unbound lauscht nur auf LAN"},
	{"id": "dhcp", "text": "DHCP GAST verteilt jetzt 8.8.8.8 als DNS-Server"},
	{"id": "inst", "text": "Unbound: Netzwerkschnittstelle GAST ergänzt und angewendet (nicht WAN)"},
	{"id": "test1", "text": "Test: Gast-Handy neu verbunden, Webseite lädt, gesperrte Werbeseite bleibt gesperrt"},
	{"id": "kunde", "text": "Meister informiert: neue Schnittstellen auch im DNS-Resolver freigeben"},
]

## Unbound-Schnittstellen: geplant (`ifaces_neu`) und wirksam (`ifaces`) nach „Anwenden“.
var ifaces: Array = ["LAN"]
var ifaces_neu: Array = ["LAN"]
var dhcp_dns := ""
var handy_dns := "10.30.0.1"
var befund_handy := false
var befund_ip := false
var befund_log := false
var befund_unbound := false
var test_ok := false
var offen_wan := false
var wan_malus := false


func _init() -> void:
	last_line = "Unsere Kunden kommen ins Gäste-WLAN, aber keine Seite lädt. Hier, mein Testhandy hängt auch drin. Die Firewall erreichst du am Stehpult."


func auftrag_id() -> String:
	return "5.30"


func titel() -> String:
	return "Auftrag 5.30: „Gäste-WLAN verbunden, aber keine Webseite lädt“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_530


func ticket_zeilen() -> Array:
	return ZEILEN_530


func ticket_nr() -> String:
	return "#20261224-530"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder will, dass wartende Kunden das Gäste-WLAN nutzen können.", "farbe": Color(0.25, 0.35, 0.3)}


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


## Kann das Gast-Handy Namen auflösen? Mit eigenem DNS-Server immer, mit der Firewall nur, wenn Unbound auf GAST lauscht.
func _namen_gehen() -> bool:
	if handy_dns != "10.30.0.1":
		return true
	return "GAST" in ifaces


func _filter_wirkt() -> bool:
	return handy_dns == "10.30.0.1" and "GAST" in ifaces


func _behoben() -> bool:
	return _filter_wirkt() and not offen_wan and dhcp_dns == ""


func werkstatt_pc_optionen() -> Array:
	return [["Firewall (OPNsense) – Weboberfläche", firewall]]


func firewall() -> void:
	Game.add_time(30, "netz")
	var opts: Array = [
		["Dienste › Unbound DNS › Allgemein", unbound],
		["Dienste › DHCPv4 › GAST", dhcp],
		["Firewall › Protokoll › Live-Ansicht (GAST)", protokoll],
		["Schließen", func(): Game.hud.close_dialog()],
	]
	Game.hud.show_dialog("Firewall", "OPNsense · fw01.werkstatt.local\n\nSchnittstellen: LAN 10.20.0.1/24 · GAST 10.30.0.1/24 · KAMERA 10.50.0.1/24 · WAN 203.0.113.18", opts, "", "Werkstatt-PC")


func unbound() -> void:
	Game.add_time(20, "netz")
	if not befund_unbound:
		befund_unbound = true
		log_event("Unbound: Netzwerkschnittstellen nur LAN")
	var t := "OPNsense · Dienste › Unbound DNS › Allgemein\n\nAktiviert: ja · Port 53 · DNS-Sperrliste (Werbung, Jugendschutz): aktiv\nNetzwerkschnittstellen: %s\n" % ", ".join(ifaces_neu)
	t += "Ausgehende Schnittstelle: WAN\n"
	if ifaces_neu != ifaces:
		t += "\nDie Konfiguration wurde geändert. Änderungen müssen angewendet werden."
	var opts: Array = []
	for s in SCHNITTSTELLEN:
		if s == "LAN":
			continue
		var an: bool = s in ifaces_neu
		opts.append(["Schnittstelle %s %s" % [s, "abwählen" if an else "auswählen"], _iface.bind(s)])
	if ifaces_neu != ifaces:
		opts.append(["Anwenden", _anwenden])
	opts.append(["Zurück", firewall])
	Game.hud.show_dialog("Firewall", t, opts, "", "Werkstatt-PC")


func _iface(s: String) -> void:
	Game.add_time(10, "netz")
	if s in ifaces_neu:
		ifaces_neu.erase(s)
	else:
		ifaces_neu.append(s)
	unbound()


func _anwenden() -> void:
	Game.add_time(15, "netz")
	ifaces = ifaces_neu.duplicate()
	test_ok = false
	offen_wan = "WAN" in ifaces
	if offen_wan and not wan_malus:
		wan_malus = true
		malus.append([-10, "Unbound lauscht auf WAN: offener DNS-Resolver aus dem Internet erreichbar."])
	log_event("Unbound angewendet: Schnittstellen %s" % ", ".join(ifaces))
	unbound()


func dhcp() -> void:
	Game.add_time(20, "netz")
	var t := "OPNsense · Dienste › DHCPv4 › GAST\n\nAktiviert: ja · Bereich 10.30.0.50 – 10.30.0.250 · Lease 2 h\nGateway: (Schnittstellenadresse)\nDNS-Server: %s\n" % (dhcp_dns if dhcp_dns != "" else "(leer = Schnittstellenadresse 10.30.0.1)")
	var opts: Array = []
	if dhcp_dns == "":
		opts.append(["DNS-Server auf 8.8.8.8 setzen", _dhcp_dns.bind("8.8.8.8")])
	else:
		opts.append(["DNS-Server leeren (Firewall)", _dhcp_dns.bind("")])
	opts.append(["Zurück", firewall])
	Game.hud.show_dialog("Firewall", t, opts, "", "Werkstatt-PC")


func _dhcp_dns(v: String) -> void:
	Game.add_time(15, "netz")
	dhcp_dns = v
	test_ok = false
	log_event("DHCP GAST: DNS-Server %s" % (v if v != "" else "Firewall"))
	dhcp()


func protokoll() -> void:
	Game.add_time(30, "netz")
	if not befund_log:
		befund_log = true
		log_event("Live-Protokoll: UDP 53 an 10.30.0.1 erlaubt, ICMP an 1.1.1.1 erlaubt")
	var t := "OPNsense · Firewall › Protokoll › Live-Ansicht (Schnittstelle GAST)\n\n"
	t += "Zeit      Aktion   Quelle            Ziel               Proto\n"
	t += "09:41:02  erlaubt  10.30.0.57:51344  10.30.0.1:53       UDP\n"
	t += "09:41:02  erlaubt  10.30.0.57:51345  10.30.0.1:53       UDP\n"
	t += "09:41:07  erlaubt  10.30.0.57        1.1.1.1            ICMP\n"
	t += "09:41:09  gesperrt 10.30.0.57:49210  10.20.0.10:445     TCP\n"
	t += "\n(Regel „Gäste: DNS und Internet“ greift; 445 zum LAN bleibt gesperrt)"
	Game.hud.show_dialog("Firewall", t, [["Zurück", firewall]], "", "Werkstatt-PC")


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Gast-Handy: WLAN-Details ansehen", handy_info])
	opts.append(["Gast-Handy: Netzwerk-App, Ping 1.1.1.1", handy_ping])
	opts.append(["Gast-Handy: WLAN trennen und neu verbinden", handy_neu])
	opts.append(["Gast-Handy: www.teilekontor.de öffnen", handy_web])
	opts.append(["Gast-Handy: gesperrte Werbeseite öffnen", handy_filter])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func handy_info() -> void:
	Game.add_time(30, "sicht")
	if not befund_handy:
		befund_handy = true
		log_event("Gast-Handy: IP 10.30.0.57, Gateway und DNS %s" % handy_dns)
	last_line = "WLAN „Werkstatt-Gast“: Verbunden, kein Internet\nIP 10.30.0.57 · Maske 255.255.255.0 · Router 10.30.0.1 · DNS %s" % handy_dns
	talk_customer()


func handy_ping() -> void:
	Game.add_time(30, "netz")
	if not befund_ip:
		befund_ip = true
		log_event("Gast-Handy: Ping 1.1.1.1 – Antwort")
	last_line = "Netzwerk-App: Ping 1.1.1.1 – 4 von 4 Antworten, 14 ms. Ping www.teilekontor.de – „Name konnte nicht aufgelöst werden“." if not _namen_gehen() else "Netzwerk-App: Ping 1.1.1.1 – 4 von 4 Antworten. Ping www.teilekontor.de – 4 von 4 Antworten."
	talk_customer()


func handy_neu() -> void:
	Game.add_time(20, "sicht")
	handy_dns = dhcp_dns if dhcp_dns != "" else "10.30.0.1"
	last_line = "Handy neu verbunden. Neue Adresse vom DHCP: 10.30.0.57, DNS %s." % handy_dns
	log_event("Gast-Handy neu verbunden (DNS %s)" % handy_dns)
	talk_customer()


func handy_web() -> void:
	Game.add_time(30, "sicht")
	if not _namen_gehen():
		last_line = "Browser: „Keine Internetverbindung – DNS_PROBE_FINISHED_BAD_CONFIG“."
	else:
		last_line = "Browser: Die Seite von Teilekontor lädt."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Test: Gast-Handy lädt Webseite über den Resolver der Firewall")
	talk_customer()


func handy_filter() -> void:
	Game.add_time(20, "sicht")
	if not _namen_gehen():
		last_line = "Browser: „Keine Internetverbindung“ – da geht ja gar nichts."
	elif _filter_wirkt():
		last_line = "Browser: „Diese Seite wurde von der Werkstatt-Firewall gesperrt.“ So soll das sein."
	else:
		last_line = "Browser: Die Werbeseite lädt mit Pop-ups. Der Filter greift nicht!"
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (DNS-Resolver muss jede Schnittstelle bedienen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	if _filter_wirkt():
		last_line = "Also bei jeder neuen Schnittstelle auch den DNS-Dienst anhaken. Gut, dass der Filter weiter greift."
	else:
		last_line = "Geht jetzt, aber am Filter vorbei? Das wollte ich eigentlich nicht."
	log_event("Meister informiert (Resolver-Schnittstellen)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_handy and befund_ip and befund_unbound


func admin_ziel() -> String:
	if not befund_handy or not befund_ip:
		return "Gespräch: Gast-Handy ansehen (WLAN-Details, Ping 1.1.1.1)"
	if not befund_unbound:
		return "Stehpult, Firewall: Dienste › Unbound DNS › Allgemein"
	if not "GAST" in ifaces:
		return "Unbound: Schnittstelle GAST auswählen und anwenden"
	if not test_ok:
		return "Gast-Handy: Webseite öffnen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_ip:
		return "Geht Ping auf eine IP, aber kein Name, ist es die Namensauflösung. Welchen DNS-Server hat das Handy?"
	if not befund_unbound:
		return "Das Handy fragt die Firewall (10.30.0.1). Bedient der DNS-Dienst dort überhaupt die Schnittstelle GAST?"
	if not "GAST" in ifaces:
		return "In Unbound GAST dazunehmen – aber nicht WAN, sonst beantwortet die Firewall DNS-Anfragen aus dem Internet."
	return "Neu testen: Webseite und gesperrte Werbeseite."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"dhcp":
			return dhcp_dns == "8.8.8.8"
		"inst":
			return "GAST" in ifaces and not offen_wan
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
	var bronze: bool = _namen_gehen()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and befund_log and asked.has("filter") and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Gäste können Namen auflösen"],
		[_behoben(), "Über den Resolver der Firewall (Filter greift), nicht auf WAN"],
		[test_ok, "Funktionstest mit dem Gast-Handy"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and befund_log and doc.get("befund", false), "Sonderleistung: Handy, Protokoll und Resolver geprüft"],
		[asked.has("filter"), "Nach dem Filter für Gäste gefragt"],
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
	var s := "Fragen: was sehen die Kunden, gilt der Filter für Gäste (ja), was wurde umgebaut. Keinen eigenen Router. "
	s += "Gast-Handy: DNS 10.30.0.1, Ping 1.1.1.1 geht, Namen nicht. Firewall: Live-Protokoll (UDP 53 erlaubt), Unbound lauscht nur auf LAN. "
	s += "Schnittstelle GAST auswählen (nicht WAN), anwenden. Handy: Webseite lädt, Werbeseite bleibt gesperrt. Kein 8.8.8.8 per DHCP (umgeht den Filter). Ticket, Meister informieren."
	return s
