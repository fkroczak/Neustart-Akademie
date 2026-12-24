class_name Fall519
extends FallAdmin
## Auftrag 5.19: „Nur dieser PC erreicht das Geräte-Netz nicht“ – Am Werkstatt-PC (Werkbank 2) steht noch eine ständige
## Route 10.40.0.0/24 über 10.20.0.254, einen längst abgebauten Testrouter. Alle anderen PCs gehen über das
## Standardgateway 10.20.0.1 (Firewall) ins Geräte-VLAN 40; dieser PC schickt die Pakete ins Leere.
## Methode: `ping 10.40.0.31` (Zielhost nicht erreichbar von der eigenen Adresse), `tracert`, `route print`
## (Aktive und Ständige Routen), `route delete 10.40.0.0`, ping/tracert erneut, Internet weiter erreichbar.
## `route change` ohne -p = Bronze (Ständige Route kehrt nach dem Neustart zurück). Falle: `route -f` löscht auch die
## Standardroute (Internet weg bis zum Neustart, Abzug). Fehlerbild: netz-statische-route. Koordinaten: Werkbank 2.

const ZIEL := "10.40.0.31"
const NETZ := "10.40.0.0"
const ALT_GW := "10.20.0.254"

const FRAGEN_519 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Von hier erreiche ich den Etikettendrucker im Geräte-Netz nicht, nicht mal per ping. Vom Annahme-PC geht es.",
		"notiz": "Nur dieser PC erreicht VLAN 40 nicht, andere schon."},
	{"id": "internet", "frage": "Geht der Rest – Internet, fs01?",
		"antwort": "Ja, Internet und Server laufen ganz normal.",
		"notiz": "Standardgateway und lokales Netz in Ordnung."},
	{"id": "frueher", "frage": "Wurde an dem PC mal was am Netzwerk gebastelt?",
		"antwort": "Letztes Jahr hat ein Praktikant hier einen Testrouter fürs Geräte-Netz ausprobiert. Der Router ist aber längst weg.",
		"notiz": "Früher Testrouter für das Geräte-Netz – Reste möglich."},
	# Fangfrage
	{"id": "fest", "falle": true, "frage": "Ich gebe dem PC einfach eine feste Adresse im Geräte-VLAN.",
		"antwort": "Dann ist er doch nicht mehr in unserem Werkstatt-Netz? Und fs01 und die Lizenzen?",
		"notiz": "Falle: PC gehört ins VLAN 20, das Problem liegt im Routing."},
]

const ZEILEN_519 := [
	{"id": "fa", "text": "Auftrag: Werkstatt-PC erreicht das Geräte-VLAN 40 nicht, andere PCs schon"},
	{"id": "befund", "text": "Befund: Ständige Route 10.40.0.0/24 über 10.20.0.254 (abgebauter Testrouter), ping: Zielhost nicht erreichbar"},
	{"id": "fw", "text": "Firewall-Regel für VLAN 40 angepasst"},
	{"id": "change", "text": "Route mit route change auf 10.20.0.1 umgestellt (nicht ständig)"},
	{"id": "inst", "text": "Ständige Route mit route delete 10.40.0.0 entfernt"},
	{"id": "test1", "text": "Test: ping und tracert 10.40.0.31 über 10.20.0.1, Internet erreichbar"},
	{"id": "kunde", "text": "Meister informiert: Testaufbauten samt Routen wieder zurückbauen"},
]

## Aktive Route nach 10.40.0.0/24: Gateway oder "" (keine eigene Route, Standardgateway).
var aktiv_gw := ALT_GW
var staendig := true
var standard_weg := false
var befund_ping := false
var befund_route := false
var ping_ok := false
var tracert_ok := false
var inet_ok := false


func _init() -> void:
	last_line = "Der Werkstatt-PC kommt nicht an den Etikettendrucker im Geräte-Netz. Alle anderen schon. Schau mal bitte."


func auftrag_id() -> String:
	return "5.19"


func titel() -> String:
	return "Auftrag 5.19: „Nur dieser PC erreicht das Geräte-Netz nicht“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_519


func ticket_zeilen() -> Array:
	return ZEILEN_519


func ticket_nr() -> String:
	return "#20261223-519"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder braucht Etiketten vom Drucker im Geräte-Netz.", "farbe": Color(0.25, 0.35, 0.3)}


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




func on_os_started() -> void:
	super()
	standard_weg = false
	aktiv_gw = ALT_GW if staendig else ""
	_tests_zurueck()


func _eigen_ip() -> String:
	return str(FensterCmd.ip_daten(Game.pc).get("ip", "10.20.0.57"))


func erreichbar() -> bool:
	return not standard_weg and (aktiv_gw == "" or aktiv_gw == "10.20.0.1")


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "route":
		return _route(al)
	if p == "ping":
		if standard_weg and not ("127.0.0.1" in al or "localhost" in al):
			Game.add_time(3, "netz")
			return "PING: Fehler bei der Übertragung. Allgemeiner Fehler."
		if ZIEL in al:
			return _ping()
		if ("8.8.8.8" in al or "teilekontor" in al) and erreichbar() and not inet_ok and _behoben():
			inet_ok = true
			log_event("ping ins Internet: Antwort")
		return null
	if p == "tracert" and ZIEL in al:
		return _tracert()
	return null


func _ping() -> String:
	Game.add_time(5, "netz")
	var ich := _eigen_ip()
	var t := "\nPing wird ausgeführt für %s mit 32 Bytes Daten:\n" % ZIEL
	if erreichbar():
		for i in 4:
			t += "Antwort von %s: Bytes=32 Zeit=1ms TTL=63\n" % ZIEL
		if _behoben() and not ping_ok:
			ping_ok = true
			log_event("ping 10.40.0.31: Antwort")
		return t + "\nPing-Statistik für %s:\n    Pakete: Gesendet = 4, Empfangen = 4, Verloren = 0 (0%% Verlust)" % ZIEL
	for i in 4:
		t += "Antwort von %s: Zielhost nicht erreichbar.\n" % ich
	if not befund_ping:
		befund_ping = true
		log_event("ping 10.40.0.31: Zielhost nicht erreichbar (von der eigenen Adresse)")
	return t + "\nPing-Statistik für %s:\n    Pakete: Gesendet = 4, Empfangen = 4, Verloren = 0 (0%% Verlust)" % ZIEL


func _tracert() -> String:
	Game.add_time(15, "netz")
	var t := "\nRouteverfolgung zu %s über maximal 30 Hops\n\n" % ZIEL
	if erreichbar():
		t += "  1    <1 ms    <1 ms    <1 ms  10.20.0.1\n  2     1 ms     1 ms     1 ms  %s\n" % ZIEL
		if _behoben() and not tracert_ok:
			tracert_ok = true
			log_event("tracert 10.40.0.31 über 10.20.0.1")
	else:
		t += "  1  %s  meldet: Zielhost nicht erreichbar.\n" % _eigen_ip()
		if not befund_ping:
			befund_ping = true
			log_event("tracert 10.40.0.31: Zielhost nicht erreichbar")
	return t + "\nAblaufverfolgung beendet."


func _route(al: String) -> String:
	var teile := al.split(" ", false)
	if teile.is_empty():
		return "Bearbeitet die Netzwerk-Routingtabellen.\n\nROUTE [-f] [-p] [-4|-6] Befehl [Ziel] [MASK Netzmaske] [Gateway] [METRIC Metrik]\n\nBefehl: PRINT, ADD, DELETE, CHANGE"
	if "-f" in teile:
		Game.add_time(5, "netz")
		standard_weg = true
		aktiv_gw = ""
		if "-p" in teile:
			staendig = false
		malus.append([-10, "route -f: Auch die Standardroute gelöscht, der PC war ohne Internet und Server."])
		log_event("route -f: alle Gateway-Routen gelöscht (Falle)")
		_tests_zurueck()
		return " OK!"
	var befehl: String = teile[0]
	if "-p" in teile:
		befehl = teile[teile.find("-p") + 1] if teile.find("-p") + 1 < teile.size() else ""
	match befehl:
		"print":
			return _print()
		"delete":
			if not NETZ in al:
				return "Fehler beim Löschen der Route: Element nicht gefunden."
			if aktiv_gw == "" and not staendig:
				return "Fehler beim Löschen der Route: Element nicht gefunden."
			Game.add_time(5, "netz")
			aktiv_gw = ""
			staendig = false
			log_event("route delete 10.40.0.0 (aktiv und ständig)")
			_tests_zurueck()
			return " OK!"
		"change":
			if not NETZ in al or aktiv_gw == "":
				return "Fehler beim Ändern der Route: Element nicht gefunden."
			Game.add_time(5, "netz")
			aktiv_gw = "10.20.0.1" if "10.20.0.1 " in al + " " else aktiv_gw
			log_event("route change 10.40.0.0 -> %s (nur aktiv)" % aktiv_gw)
			_tests_zurueck()
			return " OK!"
		"add":
			if not NETZ in al:
				return " OK!"
			if aktiv_gw != "":
				return "Fehler beim Hinzufügen der Route: Das Objekt ist bereits vorhanden."
			Game.add_time(5, "netz")
			aktiv_gw = "10.20.0.1" if "10.20.0.1 " in al + " " else ALT_GW
			if "-p" in teile:
				staendig = aktiv_gw == ALT_GW
			log_event("route add 10.40.0.0 -> %s" % aktiv_gw)
			_tests_zurueck()
			return " OK!"
	return "Ungültiger Befehl."


func _print() -> String:
	Game.add_time(5, "netz")
	var ich := _eigen_ip()
	var t := "===========================================================================\nSchnittstellenliste\n"
	t += "  4...3c 52 82 1a 7e 01 ......%s\n  1...........................Software Loopback Interface 1\n" % FensterCmd.adapter_name(Game.pc)
	t += "===========================================================================\n\nIPv4-Routentabelle\n"
	t += "===========================================================================\nAktive Routen:\n"
	t += "     Netzwerkziel    Netzwerkmaske          Gateway    Schnittstelle Metrik\n"
	if not standard_weg:
		t += "          0.0.0.0          0.0.0.0        10.20.0.1  %15s     25\n" % ich
	t += "        10.20.0.0    255.255.255.0   Auf Verbindung  %15s    281\n" % ich
	if aktiv_gw != "":
		t += "        10.40.0.0    255.255.255.0  %15s  %15s     26\n" % [aktiv_gw, ich]
	t += "        127.0.0.0        255.0.0.0   Auf Verbindung        127.0.0.1    331\n"
	t += "===========================================================================\nStändige Routen:\n"
	if staendig:
		t += "  Netzwerkadresse          Netzmaske  Gatewayadresse  Metrik\n        10.40.0.0    255.255.255.0     10.20.0.254       1\n"
		if not befund_route:
			befund_route = true
			log_event("route print: Ständige Route 10.40.0.0 über 10.20.0.254")
	else:
		t += "  Keine\n"
	return t + "==========================================================================="


func _tests_zurueck() -> void:
	ping_ok = false
	tracert_ok = false
	inet_ok = false


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func informieren_text() -> String:
	return "Meister informieren (alte ständige Route)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der Testrouter ist weg, aber die Route stand noch drin. Merk ich mir: Wer was aufbaut, baut es auch komplett zurück."
	log_event("Meister informiert (ständige Route)")
	talk_customer()


func _behoben() -> bool:
	return not staendig and aktiv_gw == "" and not standard_weg


func _ursache_bekannt() -> bool:
	return befund_ping and befund_route


func admin_ziel() -> String:
	if not befund_ping:
		return "cmd: ping 10.40.0.31 bzw. tracert 10.40.0.31"
	if not befund_route:
		return "cmd: route print"
	if standard_weg:
		return "Standardroute fehlt: neu starten (shutdown /r /t 0)."
	if not _behoben():
		return "cmd: route delete 10.40.0.0"
	if not (ping_ok and tracert_ok):
		return "cmd: ping 10.40.0.31 und tracert 10.40.0.31"
	if not inet_ok:
		return "cmd: ping 8.8.8.8"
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
	if not _behoben():
		return "„Zielhost nicht erreichbar“ von der eigenen Adresse heißt: Der PC weiß nicht, wohin. route print zeigt, welchen Weg er für 10.40.0.0 nimmt."
	return "Nach dem Löschen ping und tracert auf 10.40.0.31 und einmal ins Internet."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"fw":
			return false
		"change":
			return aktiv_gw == "10.20.0.1" and staendig
		"inst":
			return not staendig
		"test1":
			return ping_ok and tracert_ok and inet_ok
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
	var bronze: bool = erreichbar() and not standard_weg
	var silver: bool = _behoben() and ping_ok and tracert_ok and inet_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[erreichbar(), "Geräte-VLAN vom Werkstatt-PC erreichbar"],
		[_behoben(), "Ständige Route entfernt, Standardgateway übernimmt"],
		[ping_ok and tracert_ok and inet_ok, "Funktionstest: ping und tracert ins VLAN 40, Internet"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: alte ständige Route mit ping und route print belegt"],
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
	var s := "Fragen: was geht nicht (nur VLAN 40, nur dieser PC), Rest geht, früher Testrouter. Keine feste Adresse im VLAN 40. "
	s += "cmd: ping 10.40.0.31 – „Zielhost nicht erreichbar“ von der eigenen Adresse, tracert bleibt beim PC. route print – Ständige Route 10.40.0.0 über 10.20.0.254. "
	s += "route delete 10.40.0.0 (löscht aktive und ständige Route), nicht route -f. ping und tracert über 10.20.0.1, ping 8.8.8.8. Ticket, Meister informieren."
	return s
