class_name Fall543
extends FallAdmin
## Auftrag 5.43: „Gäste bekommen im WLAN keine Verbindung mehr“ – Der DHCP-Bereich GAST (VLAN 30, 10.30.0.100–199)
## der Firewall ist voll: Die Lease-Dauer steht seit der Einrichtung auf 8 Tagen, nach dem Weihnachtsverkauf hängen
## 100 Leases von Kundenhandys, 94 davon längst offline. Neue Geräte bekommen keine Adresse (169.254…).
## Methode: Gast-Handy im Gespräch (WLAN-Details: 169.254…), Firewall über den Werkstatt-PC: Live-Protokoll
## (DHCPDISCOVER … no free leases), DHCPv4 GAST (Bereich, Lease-Dauer), Leases (100 von 100, offline markiert);
## Lease-Dauer auf 2 Stunden, Offline-Leases löschen, Anwenden; Test mit dem Gast-Handy. Falle: Gäste-SSID ins
## Werkstatt-VLAN 20 legen (Bronze, −20); 1 Tag Lease hilft heute, morgen wieder voll (kein Silber). Fangfrage:
## Access Point neu starten. Fehlerbild: net-dhcp-gast-voll. Koordinaten: Werkstatt-PC auf Werkbank 2.
const FRAGEN_543 := [
	{"id": "was", "frage": "Was sehen die Gäste genau?",
		"antwort": "Das Handy verbindet sich mit „Gast“, aber dann steht da „Keine Internetverbindung“. Einer hat mir gezeigt, er hätte eine komische Adresse mit 169.",
		"notiz": "Gast-WLAN verbunden, Adresse 169.254…: kein DHCP."},
	{"id": "seit", "frage": "Seit wann? War viel Betrieb?",
		"antwort": "Seit Montag. Davor die Woche war Weihnachtsverkauf, da waren Hunderte Leute im Laden, alle im Gäste-WLAN.",
		"notiz": "Viele Gastgeräte letzte Woche."},
	{"id": "alle", "frage": "Geht es bei niemandem oder nur bei neuen Gästen?",
		"antwort": "Frau Kaya vom Café nebenan ist seit Wochen drin, bei ihr geht es. Nur Neue kommen nicht mehr rein.",
		"notiz": "Bekannte Geräte gehen, neue nicht: Bereich voll."},
	# Fangfrage
	{"id": "ap", "falle": true, "frage": "Ich starte den Access Point neu, dann geht es wieder.",
		"antwort": "Das hat Jonas heute früh schon gemacht. Hat nichts gebracht.",
		"notiz": "Falle: AP vergibt keine Adressen."},
]

const ZEILEN_543 := [
	{"id": "fa", "text": "Auftrag: Neue Gäste bekommen im WLAN „Gast“ keine Verbindung"},
	{"id": "befund", "text": "Befund: DHCP-Bereich GAST voll (100 von 100), Lease 8 Tage, 94 Leases offline"},
	{"id": "ap", "text": "Access Point neu gestartet, Fehler behoben"},
	{"id": "inst", "text": "DHCP GAST: Lease-Dauer 2 Stunden, Offline-Leases gelöscht, angewendet"},
	{"id": "test1", "text": "Test: Gast-Handy erhält 10.30.0.x, Webseite lädt"},
	{"id": "kunde", "text": "Meister informiert: kurze Lease-Dauer im Gästenetz"},
]

var lease_h := 192
var lease_neu := 192
var offline := 94
var aktiv := 6
var gast_vlan20 := false
var vorgemerkt := false
var befund_handy := false
var befund_log := false
var befund_leases := false
var test_ok := false


func _init() -> void:
	last_line = "Seit Montag kommt im Gäste-WLAN kein neuer Kunde mehr ins Internet. Die Leute meckern am Tresen. Schau bitte nach."


func auftrag_id() -> String:
	return "5.43"


func titel() -> String:
	return "Auftrag 5.43: „Gäste bekommen im WLAN keine Verbindung mehr“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_543


func ticket_zeilen() -> Array:
	return ZEILEN_543


func ticket_nr() -> String:
	return "#20261225-543"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder betreut auch das Gäste-WLAN im Laden.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Firewall: Live-Protokoll", protokoll], ["Firewall: Dienste > DHCPv4 > GAST", dhcp_gast], ["Firewall: DHCPv4 > Leases (GAST)", leases]]


func belegt() -> int:
	return offline + aktiv


func frei() -> int:
	return 100 - belegt()


## Bekommt ein neues Gastgerät eine Adresse?
func neuer_gast_ok() -> bool:
	return gast_vlan20 or frei() > 0


func protokoll() -> void:
	Game.add_time(15, "netz")
	var t := "Firewall · Live-Protokoll (dhcpd)\n\n"
	if frei() > 0:
		t += "09:14:02 DHCPDISCOVER from 3c:9a:11:04:7e:52 via vlan30\n09:14:02 DHCPOFFER on 10.30.0.%d to 3c:9a:11:04:7e:52 via vlan30" % (100 + belegt())
	else:
		t += "09:14:02 DHCPDISCOVER from 3c:9a:11:04:7e:52 via vlan30: network 10.30.0.0/24: no free leases\n09:14:31 DHCPDISCOVER from 8e:21:fa:90:13:0c via vlan30: network 10.30.0.0/24: no free leases"
		if not befund_log:
			befund_log = true
			log_event("Live-Protokoll: no free leases (vlan30)")
	Game.hud.show_dialog("Werkstatt-PC", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Firewall")


func dhcp_gast() -> void:
	Game.add_time(15, "netz")
	var t := "Dienste > DHCPv4 > GAST (VLAN 30)\n\nAktiviert: ja\nBereich: 10.30.0.100 bis 10.30.0.199 (100 Adressen)\nDNS: 10.30.0.1 · Gateway: 10.30.0.1\nLease-Dauer: %s" % _dauer(lease_neu)
	if vorgemerkt:
		t += "\n\nÄnderungen noch nicht angewendet."
	var opts: Array = []
	for h in [1, 2, 24]:
		if lease_neu != h:
			opts.append(["Lease-Dauer: %s" % _dauer(h), _lease.bind(h)])
	if vorgemerkt:
		opts.append(["Änderungen anwenden", _anwenden])
	if not gast_vlan20:
		opts.append(["WLAN-Controller: SSID „Gast“ ins VLAN 20 (Werkstatt) legen", _vlan20])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Firewall")


func _dauer(h: int) -> String:
	if h >= 24:
		return "%d Tag%s (%d s)" % [h / 24, "" if h == 24 else "e", h * 3600]
	return "%d Stunde%s (%d s)" % [h, "" if h == 1 else "n", h * 3600]


func _lease(h: int) -> void:
	Game.add_time(10, "netz")
	lease_neu = h
	vorgemerkt = true
	log_event("Lease-Dauer GAST vorgemerkt: %d h" % h)
	dhcp_gast()


func _anwenden() -> void:
	Game.add_time(15, "netz")
	lease_h = lease_neu
	vorgemerkt = false
	test_ok = false
	log_event("DHCP GAST angewendet (Lease %d h)" % lease_h)
	dhcp_gast()


func _vlan20() -> void:
	Game.add_time(20, "netz")
	gast_vlan20 = true
	test_ok = false
	malus.append([-20, "Gäste im Werkstatt-VLAN – fremde Handys sehen fs01, Drucker und Werkstatt-PCs."])
	log_event("SSID Gast ins VLAN 20 (Falle)")
	dhcp_gast()


func leases() -> void:
	Game.add_time(15, "netz")
	if not befund_leases:
		befund_leases = true
		log_event("Leases GAST: %d von 100, %d offline" % [belegt(), offline])
	var t := "DHCPv4 > Leases · GAST\n\nBelegt: %d von 100 · davon offline: %d\n\nIP            MAC                Status   Ablauf\n" % [belegt(), offline]
	t += "10.30.0.100   a4:5e:60:12:9c:01  online   in 6 T 21 h\n10.30.0.101   d0:81:7a:33:40:fe  online   in 5 T 02 h\n"
	if offline > 0:
		t += "10.30.0.102   f2:1c:8b:77:0a:13  offline  in 4 T 11 h\n10.30.0.103   5a:e4:02:9b:61:c7  offline  in 4 T 10 h\n..."
	var opts: Array = []
	if offline > 0:
		opts.append(["Offline-Leases löschen (%d)" % offline, _offline_weg])
	opts.append(["Alle Leases löschen", _alle_weg])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Firewall")


func _offline_weg() -> void:
	Game.add_time(10, "netz")
	offline = 0
	test_ok = false
	log_event("Offline-Leases gelöscht")
	leases()


func _alle_weg() -> void:
	Game.add_time(10, "netz")
	if aktiv > 0:
		malus.append([-5, "Auch aktive Leases gelöscht – laufende Gäste (Café nebenan) verlieren kurz die Verbindung."])
		log_event("Alle Leases gelöscht (auch aktive)")
	offline = 0
	aktiv = 0
	test_ok = false
	leases()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Mit dem Gast-Handy ins WLAN „Gast“ (WLAN-Details, Webseite)", handy_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func handy_test() -> void:
	Game.add_time(60, "netz")
	if gast_vlan20:
		last_line = "Gast-Handy: 10.20.0.143, Internet geht – und in der Netzwerkumgebung tauchen fs01 und der Werkstatt-Laser auf."
	elif frei() > 0:
		last_line = "Gast-Handy: 10.30.0.%d, Gateway 10.30.0.1. Die Händlerseite lädt." % (100 + belegt())
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Gast-Handy erhält Adresse, Internet")
	else:
		last_line = "Gast-Handy: „Verbunden, kein Internet“. WLAN-Details: IP 169.254.31.7, kein Gateway."
		if not befund_handy:
			befund_handy = true
			log_event("Gast-Handy: 169.254 (kein DHCP)")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (kurze Leases im Gästenetz)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Zwei Stunden reichen für jeden Kunden. Und beim nächsten Weihnachtsverkauf läuft nichts mehr voll. Gut."
	log_event("Meister informiert (Lease-Dauer)")
	talk_customer()


func _behoben() -> bool:
	return frei() > 0 and lease_h <= 2 and not gast_vlan20


func _ursache_bekannt() -> bool:
	return befund_handy and befund_log and befund_leases


func admin_ziel() -> String:
	if not befund_handy:
		return "Gespräch: Gast-Handy ins WLAN, WLAN-Details ansehen"
	if not befund_log:
		return "Werkstatt-PC: Firewall Live-Protokoll"
	if not befund_leases:
		return "Firewall: DHCPv4 > Leases (GAST)"
	if lease_h > 2:
		return "Firewall: DHCPv4 GAST, Lease-Dauer kürzen und anwenden"
	if offline > 0:
		return "Firewall: Offline-Leases löschen"
	if not test_ok:
		return "Gespräch: Gast-Handy erneut testen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_leases:
		return "169.254 heißt: kein DHCP-Angebot. Was sagt das Protokoll der Firewall – und wie viele Adressen hat der Bereich?"
	return "Gäste bleiben Stunden, nicht Tage: kurze Lease-Dauer, und die alten Offline-Leases freigeben."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"ap":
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
	var bronze: bool = neuer_gast_ok()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and aktiv == 6 and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Neue Gäste bekommen eine Adresse"],
		[_behoben(), "Lease höchstens 2 Stunden, Bereich frei, Gäste bleiben in VLAN 30"],
		[test_ok, "Funktionstest: Gast-Handy mit Adresse und Internet"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: 169.254, „no free leases“ und belegte Leases belegt"],
		[aktiv == 6, "Aktive Gäste nicht getrennt"],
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
	var s := "Fragen: was sehen Gäste (169.254), seit wann (Weihnachtsverkauf), geht es bei Bekannten (ja). AP-Neustart hilft nicht. "
	s += "Gast-Handy testen, Firewall: Live-Protokoll (no free leases), Leases GAST (100 von 100, 94 offline). "
	s += "Lease-Dauer 2 Stunden, anwenden, Offline-Leases löschen (nicht alle). Gäste nicht ins VLAN 20. Test mit dem Gast-Handy, Ticket, Meister informieren."
	return s
