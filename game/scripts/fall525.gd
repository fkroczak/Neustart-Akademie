class_name Fall525
extends FallAdmin
## Auftrag 5.25: „Seit dem USB-Netzwerkadapter erreicht der PC das Geräte-Netz nicht“ – Azubi Jonas testet diese
## Woche einen neuen Router und hat dafür einen USB-Netzwerkadapter („Ethernet 2“, 192.168.50.23/24, Gateway
## 192.168.50.1) an den Werkstatt-PC (Werkbank 2) gesteckt. Der Adapter hat Gigabit und eine automatische
## Schnittstellenmetrik 5, die Onboard-Karte („Ethernet“, 10.20.0.57) hat 25: Die Standardroute über den Testrouter
## gewinnt, Pakete ins Geräte-VLAN 40 (Zeiterfassung 10.40.0.31) gehen in das Testnetz. Methode: `ping`/`tracert
## 10.40.0.31` (erster Hop 192.168.50.1), `route print` (zwei Standardrouten, Metrik), `powershell Get-NetIPInterface`
## (InterfaceMetric), Abhilfe ohne den Test zu stören: `Remove-NetRoute -InterfaceAlias "Ethernet 2" -DestinationPrefix
## 0.0.0.0/0` (Testnetz braucht kein Gateway) oder `Set-NetIPInterface -InterfaceAlias "Ethernet 2" -InterfaceMetric 50`.
## Adapter abschalten oder abziehen = Bronze (Routertest steht). Falle: ständige Route ins VLAN 40 (Workaround).
## Fehlerbild: netz-metrik. Koordinaten: Werkbank 2.

const ZIEL := "10.40.0.31"

const FRAGEN_525 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Am Werkstatt-PC kommt die Zeiterfassung nicht mehr – das Terminal im Geräte-Netz. Internet geht komischerweise.",
		"notiz": "Geräte-VLAN 40 nicht erreichbar, Internet geht."},
	{"id": "seit", "frage": "Seit wann, und was wurde geändert?",
		"antwort": "Seit gestern. Jonas hat für seinen Routertest einen USB-Netzwerkadapter drangesteckt.",
		"notiz": "Seit dem USB-Netzwerkadapter (Testnetz)."},
	{"id": "test", "frage": "Braucht Jonas den Adapter noch?",
		"antwort": "Ja, der Test läuft bis Freitag. Er muss vom PC aus an die Weboberfläche des Testrouters, 192.168.50.1.",
		"notiz": "Adapter bleibt bis Freitag, Testrouter 192.168.50.1 muss erreichbar bleiben."},
	# Fangfrage
	{"id": "route", "falle": true, "frage": "Ich trage einfach eine feste Route ins Geräte-Netz ein.",
		"antwort": "Und nächste Woche, wenn der Adapter weg ist, wundert sich wieder jemand über eine komische Route? Hatten wir doch schon mal …",
		"notiz": "Falle: Workaround statt Ursache (Metrik/Gateway des Testadapters)."},
]

const ZEILEN_525 := [
	{"id": "fa", "text": "Auftrag: Werkstatt-PC erreicht Geräte-VLAN 40 (Zeiterfassung) nicht, seit USB-Netzwerkadapter für Routertest steckt"},
	{"id": "befund", "text": "Befund: zwei Standardrouten, Ethernet 2 (Testnetz, Metrik 5) vor Ethernet (Metrik 25), tracert erster Hop 192.168.50.1"},
	{"id": "route", "text": "Ständige Route 10.40.0.0/24 über 10.20.0.1 eingetragen"},
	{"id": "inst", "text": "Standardroute des Testadapters entfernt bzw. dessen Metrik erhöht – Testnetz bleibt erreichbar"},
	{"id": "test1", "text": "Test: tracert 10.40.0.31 über 10.20.0.1, Zeiterfassung erreichbar, Testrouter 192.168.50.1 erreichbar"},
	{"id": "kunde", "text": "Meister und Jonas informiert: Testadapter ohne Standardgateway betreiben"},
]

var gw2 := true          ## Ethernet 2 hat ein Standardgateway
var metrik2 := 5         ## Schnittstellenmetrik Ethernet 2 (Ethernet: 25)
var adapter2 := true     ## Adapter aktiv
var feste_route := false
var befund_tracert := false
var befund_route := false
var test_geraet := false
var test_router := false


func _init() -> void:
	last_line = "Der Werkstatt-PC kommt seit gestern nicht mehr an die Zeiterfassung. Schau mal bitte."


func auftrag_id() -> String:
	return "5.25"


func titel() -> String:
	return "Auftrag 5.25: „Seit dem USB-Netzwerkadapter erreicht der PC das Geräte-Netz nicht“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_525


func ticket_zeilen() -> Array:
	return ZEILEN_525


func ticket_nr() -> String:
	return "#20261224-525"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder braucht am Werkstatt-PC die Zeiterfassung.", "farbe": Color(0.25, 0.35, 0.3)}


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




## Läuft die Standardroute über den Testadapter?
func _ueber_test() -> bool:
	return adapter2 and gw2 and metrik2 < 25


func erreichbar() -> bool:
	return feste_route or not _ueber_test()


func _behoben() -> bool:
	return adapter2 and not _ueber_test() and not feste_route


func _tests_zurueck() -> void:
	test_geraet = false
	test_router = false


func _print() -> String:
	var t := "===========================================================================\nSchnittstellenliste\n  7...00 1b 21 4a 9c 10 ......Kronwerk Gigabit-Netzwerkadapter\n"
	if adapter2:
		t += " 14...00 e0 4c 68 01 2f ......USB 3.0 Gigabit Ethernet Adapter\n"
	t += "  1...........................Software Loopback Interface 1\n===========================================================================\n\nIPv4-Routentabelle\n===========================================================================\nAktive Routen:\n     Netzwerkziel    Netzwerkmaske          Gateway    Schnittstelle Metrik\n"
	t += "          0.0.0.0          0.0.0.0        10.20.0.1       10.20.0.57     25\n"
	if adapter2 and gw2:
		t += "          0.0.0.0          0.0.0.0     192.168.50.1    192.168.50.23     %d\n" % metrik2
	if feste_route:
		t += "        10.40.0.0    255.255.255.0        10.20.0.1       10.20.0.57     26\n"
	t += "        10.20.0.0    255.255.255.0   Auf Verbindung       10.20.0.57    281\n"
	if adapter2:
		t += "     192.168.50.0    255.255.255.0   Auf Verbindung    192.168.50.23    261\n"
	t += "        127.0.0.0        255.0.0.0   Auf Verbindung        127.0.0.1    331\n===========================================================================\nStändige Routen:\n"
	t += "  Netzwerkadresse          Netzmaske  Gatewayadresse  Metrik\n        10.40.0.0    255.255.255.0        10.20.0.1       1\n" if feste_route else "  Keine\n"
	if adapter2 and gw2 and not befund_route:
		befund_route = true
		log_event("route print: zwei Standardrouten, Ethernet 2 Metrik %d vor Ethernet 25" % metrik2)
	return t


func _wert(al: String, name: String) -> String:
	var i := al.find(name)
	if i < 0:
		return ""
	var r := al.substr(i + name.length()).strip_edges()
	if r.begins_with("\""):
		return r.get_slice("\"", 1)
	return r.get_slice(" ", 0)


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "route":
		Game.add_time(5, "netz")
		if al.begins_with("print") or al == "":
			return _print()
		if "add" in al and "10.40.0.0" in al:
			if not feste_route:
				feste_route = true
				_tests_zurueck()
				log_event("route add 10.40.0.0 über 10.20.0.1 (Workaround)")
			return " OK!"
		if "delete" in al and "10.40.0.0" in al and feste_route:
			feste_route = false
			_tests_zurueck()
			return " OK!"
		if "delete" in al and "0.0.0.0" in al:
			if adapter2 and gw2 and "192.168.50.1" in al:
				gw2 = false
				_tests_zurueck()
				log_event("route delete 0.0.0.0 … 192.168.50.1: Standardroute des Testadapters entfernt (bis zum Neustart des Adapters)")
				return " OK!"
			malus.append([-5, "route delete 0.0.0.0 ohne Gateway: auch die eigene Standardroute gelöscht."])
			return " OK!\n(Achtung: Beide Standardrouten entfernt – kein Internet mehr bis zum Neustart.)"
		return "Ungültiger Befehl."
	if p == "ping" and ("192.168.50.1" in al):
		Game.add_time(4, "netz")
		if not adapter2:
			return "\nPing wird ausgeführt für 192.168.50.1 mit 32 Bytes Daten:\nPING: Fehler bei der Übertragung. Allgemeiner Fehler.\n(4x)"
		if _behoben() and not test_router:
			test_router = true
			log_event("ping 192.168.50.1: Testrouter weiter erreichbar")
		return "\nPing wird ausgeführt für 192.168.50.1 mit 32 Bytes Daten:\nAntwort von 192.168.50.1: Bytes=32 Zeit=1ms TTL=64\nAntwort von 192.168.50.1: Bytes=32 Zeit<1ms TTL=64\nAntwort von 192.168.50.1: Bytes=32 Zeit<1ms TTL=64\nAntwort von 192.168.50.1: Bytes=32 Zeit<1ms TTL=64"
	if p == "ping" and ZIEL in al:
		Game.add_time(4, "netz")
		if not erreichbar():
			return "\nPing wird ausgeführt für 10.40.0.31 mit 32 Bytes Daten:\nZeitüberschreitung der Anforderung.\nZeitüberschreitung der Anforderung.\nZeitüberschreitung der Anforderung.\nZeitüberschreitung der Anforderung."
		return "\nPing wird ausgeführt für 10.40.0.31 mit 32 Bytes Daten:\nAntwort von 10.40.0.31: Bytes=32 Zeit=1ms TTL=63\nAntwort von 10.40.0.31: Bytes=32 Zeit=1ms TTL=63\nAntwort von 10.40.0.31: Bytes=32 Zeit<1ms TTL=63\nAntwort von 10.40.0.31: Bytes=32 Zeit<1ms TTL=63"
	if p == "tracert" and ZIEL in al:
		Game.add_time(15, "netz")
		var t := "\nRouting zu 10.40.0.31 über maximal 30 Hops\n\n"
		if not erreichbar():
			if not befund_tracert:
				befund_tracert = true
				log_event("tracert 10.40.0.31: erster Hop 192.168.50.1 (Testrouter)")
			return t + "  1    <1 ms    <1 ms    <1 ms  192.168.50.1\n  2    12 ms    11 ms    12 ms  100.64.12.1\n  3     *        *        *     Zeitüberschreitung der Anforderung.\n  4     *        *        *     Zeitüberschreitung der Anforderung.\n\nAblaufverfolgung beendet."
		if _behoben() and not test_geraet:
			test_geraet = true
			log_event("tracert 10.40.0.31: über 10.20.0.1, Zeiterfassung erreichbar")
		return t + "  1    <1 ms    <1 ms    <1 ms  10.20.0.1\n  2     1 ms    <1 ms    <1 ms  10.40.0.31\n\nAblaufverfolgung beendet."
	if p != "powershell" or args.is_empty():
		return null
	Game.add_time(6, "netz")
	if al.begins_with("get-netipinterface"):
		if adapter2 and gw2 and not befund_route:
			befund_route = true
			log_event("Get-NetIPInterface: Ethernet 2 Metrik %d, Ethernet 25" % metrik2)
		var t := "\nifIndex InterfaceAlias  AddressFamily NlMtu(Bytes) InterfaceMetric Dhcp     ConnectionState\n------- --------------  ------------- ------------ --------------- ----     ---------------\n"
		if adapter2:
			t += "14      Ethernet 2      IPv4                  1500 %15d Disabled Connected\n" % metrik2
		t += "7       Ethernet        IPv4                  1500              25 Enabled  Connected\n1       Loopback Pseudo IPv4            4294967295              75 Disabled Connected"
		return t
	if al.begins_with("get-netroute"):
		var t := "\nifIndex DestinationPrefix NextHop       RouteMetric ifMetric\n------- ----------------- -------       ----------- --------\n7       0.0.0.0/0         10.20.0.1               0       25\n"
		if adapter2 and gw2:
			t += "14      0.0.0.0/0         192.168.50.1            0 %8d\n" % metrik2
			if not befund_route:
				befund_route = true
				log_event("Get-NetRoute: zwei Standardrouten")
		return t
	if al.begins_with("set-netipinterface"):
		var alias := _wert(al, "-interfacealias")
		var m := _wert(al, "-interfacemetric")
		if alias != "ethernet 2" or m == "":
			return "Set-NetIPInterface : Keine passende MSFT_NetIPInterface-Instanz gefunden (InterfaceAlias \"%s\")." % alias if alias != "ethernet 2" and alias != "" else ""
		metrik2 = int(m)
		_tests_zurueck()
		log_event("Set-NetIPInterface Ethernet 2 -InterfaceMetric %d" % metrik2)
		return ""
	if al.begins_with("remove-netroute"):
		if _wert(al, "-interfacealias") == "ethernet 2" and "0.0.0.0/0" in al:
			if gw2:
				gw2 = false
				_tests_zurueck()
				log_event("Remove-NetRoute Ethernet 2 0.0.0.0/0: Testadapter ohne Standardgateway")
			return ""
		if "0.0.0.0/0" in al:
			malus.append([-5, "Remove-NetRoute ohne -InterfaceAlias: auch die Standardroute der Onboard-Karte entfernt."])
			return "(Beide Standardrouten entfernt.)"
		return ""
	if al.begins_with("disable-netadapter") and "ethernet 2" in al:
		adapter2 = false
		_tests_zurueck()
		log_event("Disable-NetAdapter Ethernet 2 (Routertest unterbrochen)")
		return ""
	if al.begins_with("enable-netadapter") and "ethernet 2" in al:
		adapter2 = true
		_tests_zurueck()
		return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Zeiterfassung am Werkstatt-PC öffnen lassen", zeiterfassung])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func zeiterfassung() -> void:
	Game.add_time(45, "sicht")
	if erreichbar():
		last_line = "Die Zeiterfassung ist da." + ("" if adapter2 else " Aber Jonas meckert, sein Routertest hängt.")
	else:
		last_line = "„Terminal 10.40.0.31 nicht erreichbar.“ Wie gestern."
	talk_customer()


func informieren_text() -> String:
	return "Meister und Jonas informieren (Testadapter ohne Standardgateway)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ah, der kleine Adapter war schneller und hat sich vorgedrängelt. Jonas lässt beim nächsten Test das Gateway weg."
	log_event("Meister und Jonas informiert (Metrik, Gateway des Testadapters)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_tracert and befund_route


func admin_ziel() -> String:
	if not befund_tracert:
		return "cmd: tracert 10.40.0.31 – welcher erste Hop?"
	if not befund_route:
		return "cmd: route print bzw. powershell Get-NetIPInterface – zwei Standardrouten?"
	if not _behoben():
		return "Testadapter ohne Standardroute: powershell Remove-NetRoute -InterfaceAlias \"Ethernet 2\" -DestinationPrefix 0.0.0.0/0"
	if not test_geraet:
		return "Prüfen: tracert 10.40.0.31"
	if not test_router:
		return "Prüfen: ping 192.168.50.1 (Testrouter muss erreichbar bleiben)"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not _ursache_bekannt():
		return "Zwei Netzwerkkarten, zwei Gateways: Die Route mit der kleineren Metrik gewinnt."
	return "Ein Testnetz braucht kein Standardgateway. Route entfernen oder die Metrik des Adapters erhöhen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"route":
			return feste_route
		"inst":
			return _behoben()
		"test1":
			return test_geraet and test_router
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
	var bronze: bool = erreichbar()
	var silver: bool = _behoben() and test_geraet and test_router and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Zeiterfassung im Geräte-VLAN erreichbar"],
		[_behoben(), "Ursache behoben: Testadapter ohne Vorrang (Gateway weg oder Metrik höher), Adapter bleibt aktiv"],
		[test_geraet and test_router, "Funktionstest: tracert 10.40.0.31 und ping 192.168.50.1"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: erster Hop und Metrik belegt"],
		[informed, "Meister und Jonas informiert"],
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
	var s := "Fragen: was geht nicht (Geräte-VLAN), seit wann (USB-Netzwerkadapter), braucht Jonas ihn noch (bis Freitag). Keine feste Route als Workaround. "
	s += "cmd: tracert 10.40.0.31 – erster Hop 192.168.50.1; route print bzw. powershell Get-NetIPInterface – Ethernet 2 Metrik 5 vor Ethernet 25. "
	s += "powershell Remove-NetRoute -InterfaceAlias \"Ethernet 2\" -DestinationPrefix 0.0.0.0/0 (oder Set-NetIPInterface -InterfaceAlias \"Ethernet 2\" -InterfaceMetric 50). "
	s += "tracert 10.40.0.31 über 10.20.0.1, ping 192.168.50.1. Ticket, Meister und Jonas informieren."
	return s
