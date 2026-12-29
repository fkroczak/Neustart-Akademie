class_name Fall539
extends FallAdmin
## Auftrag 5.39: „Webseiten laden zäh, manchmal gar nicht – nur der Name, nicht die Leitung“ – Jonas hat im Lager einen
## Testrouter (Werkseinstellung) an Switch-Port Gi0/19 gesteckt. Er sendet IPv6-Router-Advertisements mit eigenem
## DNS-Server (RDNSS fd00::1); die PCs im VLAN 20 übernehmen ihn und fragen ihn zuerst – ohne Antwort, erst nach dem
## Zeitlimit kommt fw01 (IPv4) dran.
## Methode: cmd am Werkstatt-PC (Werkbank 2): `nslookup` (Server UnKnown, fd00::1, Zeitüberschreitung), `netsh
## interface ipv6 show dnsservers`, `powershell Get-NetRoute -AddressFamily IPv6` (::/0 über fe80::2a0:57ff:fe12:3456 –
## EUI-64 verrät die MAC 00a0.5712.3456), Switch-Konsole über `werkstatt_pc_optionen()` (`show mac address-table
## address`, Gi0/19 shutdown, RA Guard auf den Access-Ports, write memory), Testrouter im Gespräch abbauen,
## `powershell Restart-NetAdapter -Name Ethernet` (veraltete IPv6-Daten weg), Webseite laden.
## IPv6 am PC abschalten (`Disable-NetAdapterBinding … ms_tcpip6`) = Bronze; Fangfrage: DNS der Firewall neu starten.
## Fehlerbild: netz-ipv6-ra. Koordinaten: Werkstatt-PC auf Werkbank 2, Switch im Serverschrank.
const FRAGEN_539 := [
	{"id": "was", "frage": "Was genau ist zäh?",
		"antwort": "Jede neue Webseite braucht erst ewig, dann geht sie plötzlich. Manchmal kommt „Server nicht gefunden“. Downloads laufen aber flott.",
		"notiz": "Erster Aufruf langsam, Durchsatz gut – Namensauflösung?"},
	{"id": "seit", "frage": "Seit wann? Wurde im Netz etwas geändert?",
		"antwort": "Seit heute Vormittag. Jonas hat im Lager was ausprobiert, glaube ich – irgendein Gerät für den Kunden Krause.",
		"notiz": "Seit heute, Jonas testet ein Gerät im Lager."},
	{"id": "alle", "frage": "Betrifft es alle PCs?",
		"antwort": "Ja, die im Büro alle. Das Kassenterminal am Tresen nicht – das hängt im Geräte-Netz.",
		"notiz": "Nur VLAN 20 betroffen."},
	# Fangfrage
	{"id": "fw", "falle": true, "frage": "Ich starte den DNS-Dienst der Firewall neu.",
		"antwort": "Dann geht doch gar nichts mehr, und gleich ist Abholung …",
		"notiz": "Falle: fw01 antwortet, wird aber nicht zuerst gefragt."},
]

const ZEILEN_539 := [
	{"id": "fa", "text": "Auftrag: Webseiten laden zäh, Namensauflösung bricht ab (VLAN 20)"},
	{"id": "befund", "text": "Befund: fremde IPv6-Router-Advertisements mit DNS fd00::1 von Testrouter (MAC 00a0.5712.3456, Gi0/19)"},
	{"id": "fw", "text": "DNS-Dienst der Firewall neu gestartet"},
	{"id": "inst", "text": "Testrouter entfernt, Gi0/19 abgeschaltet und gespeichert, Netzwerkadapter neu gestartet"},
	{"id": "test1", "text": "Test: nslookup antwortet sofort über fw01, Webseiten laden ohne Verzögerung"},
	{"id": "kunde", "text": "Meister informiert: Testgeräte nur im Testnetz, nicht an Büro-Ports"},
]

const MAC := "00a0.5712.3456"
const LL := "fe80::2a0:57ff:fe12:3456"

var router_dran := true
var port_aus := false
var raguard := false
var raguard_gespeichert := false
var port_gespeichert := false
var pc_ra_daten := true
var ipv6_aus := false
var befund_ns := false
var befund_route := false
var befund_mac := false
var test_ok := false


func _init() -> void:
	last_line = "Das Internet ist heute grottig. Jede Seite hängt erst, dann geht sie. Schau mal, was da los ist."


func auftrag_id() -> String:
	return "5.39"


func titel() -> String:
	return "Auftrag 5.39: „Webseiten laden zäh, manchmal gar nicht“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_539


func ticket_zeilen() -> Array:
	return ZEILEN_539


func ticket_nr() -> String:
	return "#20261225-539"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder sucht gerade Ersatzteile im Händlershop.", "farbe": Color(0.25, 0.35, 0.3)}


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


## Sendet der Testrouter noch RAs in VLAN 20?
func ra_aktiv() -> bool:
	return router_dran and not port_aus and not raguard


## Hat der Werkstatt-PC die fremden IPv6-Daten (noch)?
func pc_betroffen() -> bool:
	return pc_ra_daten and not ipv6_aus


func _namen_ok() -> bool:
	return not pc_betroffen()


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower()
	if p == "nslookup":
		Game.add_time(5 if _namen_ok() else 12, "netz")
		var name := "www.teilekontor.de" if args.is_empty() else str(args[args.size() - 1])
		if _namen_ok():
			return "Server:  fw01.werkstatt.local\nAddress:  10.20.0.1\n\nNicht autorisierende Antwort:\nName:    %s\nAddress:  203.0.113.80" % name
		if not befund_ns:
			befund_ns = true
			log_event("nslookup: Server fd00::1, Zeitüberschreitung")
		return "DNS request timed out.\n    timeout was 2 seconds.\nServer:  UnKnown\nAddress:  fd00::1\n\nDNS request timed out.\n    timeout was 2 seconds.\n*** Zeitüberschreitung bei Anforderung an UnKnown."
	if p == "netsh" and "ipv6" in al and "dnsservers" in al:
		Game.add_time(5, "netz")
		if pc_betroffen():
			return "\nKonfiguration für Schnittstelle \"Ethernet\"\n    DNS-Server, die über DHCP/RA konfiguriert wurden:  fd00::1\n    Mit folgendem Suffix registrieren:                 Nur primär"
		return "\nKonfiguration für Schnittstelle \"Ethernet\"\n    DNS-Server, die über DHCP/RA konfiguriert wurden:  Keine"
	if p != "powershell" or args.is_empty():
		return null
	var cmdlet := str(args[0]).to_lower()
	if cmdlet == "get-netroute" and "ipv6" in al:
		Game.add_time(8, "netz")
		var t := "\nifIndex DestinationPrefix   NextHop                    RouteMetric\n------- -----------------   -------                    -----------\n"
		if pc_betroffen():
			if not befund_route:
				befund_route = true
				log_event("Get-NetRoute IPv6: ::/0 über %s" % LL)
			t += "12      ::/0                %s  256\n12      fd00::/64           ::                         256\n" % LL
		t += "12      fe80::/64           ::                         256"
		return t
	if cmdlet == "get-netipaddress" and "ipv6" in al:
		Game.add_time(8, "netz")
		var t2 := "\nIPAddress                          InterfaceAlias  PrefixOrigin\n---------                          --------------  ------------\n"
		if pc_betroffen():
			t2 += "fd00::4c1d:93ff:fe2a:71b0           Ethernet        RouterAdvertisement\n"
		return t2 + "fe80::4c1d:93ff:fe2a:71b0%12        Ethernet        WellKnown"
	if cmdlet == "restart-netadapter":
		Game.add_time(20, "netz")
		if not ra_aktiv():
			pc_ra_daten = false
		test_ok = false
		log_event("Restart-NetAdapter%s" % ("" if not ra_aktiv() else " (RAs kommen weiter)"))
		return ""
	if cmdlet == "disable-netadapterbinding" and "ms_tcpip6" in al:
		Game.add_time(10, "netz")
		ipv6_aus = true
		test_ok = false
		log_event("IPv6 am Werkstatt-PC abgeschaltet (Notlösung)")
		return ""
	if cmdlet == "enable-netadapterbinding" and "ms_tcpip6" in al:
		Game.add_time(10, "netz")
		ipv6_aus = false
		if ra_aktiv():
			pc_ra_daten = true
		return ""
	return null


func switch_konsole() -> void:
	Game.add_time(15, "netz")
	var t := "NetLine 24G · Konsole\n\nNetLine# show interfaces status\nPort    Name              Status       Vlan\nGi0/5   WB2-Werkstatt-PC  connected    20\nGi0/19  Lager-Testplatz   %s  20\n" % ("disabled    " if port_aus else ("connected   " if router_dran else "notconnect  "))
	if raguard != raguard_gespeichert or port_aus != port_gespeichert:
		t += "\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show mac address-table address %s" % MAC, _mac])
	if not port_aus:
		opts.append(["interface Gi0/19: shutdown", _port_aus])
	if not raguard:
		opts.append(["interface range Gi0/1-22: ipv6 nd raguard (RA Guard)", _raguard])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Switch-Konsole")


func _mac() -> void:
	Game.add_time(10, "netz")
	var t := "NetLine# show mac address-table address %s\n\nVlan  Mac Address      Type     Ports\n" % MAC
	if router_dran:
		t += "20    %s   DYNAMIC  Gi0/19" % MAC
		if not befund_mac:
			befund_mac = true
			log_event("MAC %s an Gi0/19" % MAC)
	else:
		t += "(kein Eintrag)"
	Game.hud.show_dialog("Werkstatt-PC", t, [["Zurück", switch_konsole]], "", "Switch-Konsole")


func _port_aus() -> void:
	Game.add_time(10, "netz")
	port_aus = true
	log_event("Gi0/19 shutdown")
	switch_konsole()


func _raguard() -> void:
	Game.add_time(20, "netz")
	raguard = true
	log_event("RA Guard auf Gi0/1-22")
	switch_konsole()


func _speichern() -> void:
	Game.add_time(10, "netz")
	raguard_gespeichert = raguard
	port_gespeichert = port_aus
	log_event("Switch: write memory")
	switch_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Am Werkstatt-PC www.teilekontor.de öffnen lassen", webtest])
	if router_dran:
		opts.append(["Jonas den Testrouter im Lager abbauen lassen", router_ab])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func webtest() -> void:
	Game.add_time(40, "netz")
	if _namen_ok():
		last_line = "Seite ist sofort da. Na also."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Webtest: sofort")
	else:
		last_line = "Ladekreis … vier Sekunden … dann die Seite. Beim nächsten Link wieder."
	talk_customer()


func router_ab() -> void:
	Game.add_time(90, "netz")
	router_dran = false
	last_line = "Jonas: „Oh – der Router war noch mit dem Büro verbunden? Ich dachte, der hängt nur am Testplatz.“ Abgebaut."
	log_event("Testrouter abgebaut")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Testgeräte nur im Testnetz)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Testgeräte nur noch am Testplatz-Switch. Und RA Guard bleibt an, klar."
	log_event("Meister informiert (Testgeräte)")
	talk_customer()


func _behoben() -> bool:
	return not ra_aktiv() and not pc_ra_daten and not ipv6_aus


func _ursache_bekannt() -> bool:
	return befund_ns and befund_route and befund_mac


func admin_ziel() -> String:
	if not befund_ns:
		return "Werkstatt-PC, cmd: nslookup www.teilekontor.de"
	if not befund_route:
		return "cmd: powershell Get-NetRoute -AddressFamily IPv6"
	if not befund_mac:
		return "Switch-Konsole: show mac address-table address (MAC aus der Link-Local-Adresse)"
	if ra_aktiv():
		return "Testrouter abbauen bzw. Gi0/19 abschalten, RA Guard"
	if pc_ra_daten:
		return "cmd: powershell Restart-NetAdapter -Name Ethernet"
	if not test_ok:
		return "Gespräch: Webseite öffnen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_ns:
		return "Downloads schnell, nur der erste Aufruf hängt: Welchen DNS-Server fragt der PC zuerst?"
	return "Die Link-Local-Adresse fe80::2a0:57ff:fe12:3456 enthält die MAC (EUI-64: ff:fe in der Mitte, 7. Bit umgedreht)."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"fw":
			return false
		"inst":
			return _behoben() and (port_aus or not router_dran)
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
	var bronze: bool = _namen_ok()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and raguard_gespeichert and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Webseiten am Werkstatt-PC laden wieder flott"],
		[_behoben(), "Fremde RAs gestoppt, PC ohne veraltete IPv6-Daten, IPv6 bleibt an"],
		[test_ok, "Funktionstest: Webseite sofort geladen"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: fremder DNS, Route und Switch-Port belegt"],
		[raguard_gespeichert, "RA Guard auf den Access-Ports gespeichert"],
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
	var s := "Fragen: was ist zäh (erster Aufruf, Downloads schnell), seit wann (Jonas testet im Lager), alle PCs (VLAN 20). Firewall nicht neu starten. "
	s += "cmd: nslookup (Server fd00::1, Zeitüberschreitung), powershell Get-NetRoute -AddressFamily IPv6 (::/0 über fe80::2a0:57ff:fe12:3456 = MAC 00a0.5712.3456). "
	s += "Switch: show mac address-table address 00a0.5712.3456 (Gi0/19), Testrouter abbauen bzw. Port abschalten, RA Guard auf Gi0/1-22, write memory. "
	s += "Restart-NetAdapter -Name Ethernet, Webseite testen. IPv6 nicht abschalten. Ticket, Meister informieren."
	return s
