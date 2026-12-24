class_name Fall521
extends FallAdmin
## Auftrag 5.21: „Werkbank 2 hat seit gestern kein Netz“ – Ein Kollege hat Switch-Port 5 (Dose WB2-1 über Patchpanel 5)
## für einen Test-Access-Point als Trunk eingerichtet und die Konfiguration gespeichert. Der Werkstatt-PC sendet ungetaggt,
## der Trunk hat kein natives VLAN: Link-LED an, aber keine DHCP-Antwort (APIPA 169.254.x). Methode: `ipconfig` (APIPA),
## Switch-Konsole am Stehpult (`werkstatt_pc_optionen()`): show interfaces status (Port 5 trunk), show running-config
## interface, `switchport mode access` + `switchport access vlan 20`, `write memory`; `ipconfig /renew`, `ping fs01`.
## Bronze: natives VLAN 20 am Trunk (geht, bleibt aber ein Trunk) oder nicht gespeichert. Falle: Switch neu starten (lädt
## die gespeicherte Trunk-Konfiguration, ganzes Netz kurz weg). Fehlerbild: netz-trunk-port. Koordinaten: Werkbank 2.

const PORT := 5

const FRAGEN_521 := [
	{"id": "was", "frage": "Was geht genau nicht?",
		"antwort": "Der PC an Werkbank 2 kommt weder auf den Server noch ins Internet. Das Lämpchen an der Netzwerkbuchse leuchtet aber.",
		"notiz": "Kein Netz, Link-LED an."},
	{"id": "seit", "frage": "Seit wann, und wurde etwas geändert?",
		"antwort": "Seit gestern Nachmittag. Der Kollege hat da einen Access-Point für die Lagerhalle getestet, an genau der Dose.",
		"notiz": "Test-Access-Point an Dose WB2-1 – Switch-Port eventuell umkonfiguriert."},
	{"id": "andere", "frage": "Gehen die anderen Plätze?",
		"antwort": "Ja, Werkbank 3 und der Tresen laufen ganz normal.",
		"notiz": "Nur dieser Port betroffen – kein DHCP-Ausfall."},
	# Fangfrage
	{"id": "neustart", "falle": true, "frage": "Ich starte einfach mal den Switch neu.",
		"antwort": "Dann steht hier doch alles, mitten am Tag! Und ob das was bringt?",
		"notiz": "Falle: Neustart lädt nur die gespeicherte Konfiguration."},
]

const ZEILEN_521 := [
	{"id": "fa", "text": "Auftrag: Werkstatt-PC Werkbank 2 ohne Netz, Link-LED an"},
	{"id": "befund", "text": "Befund: APIPA 169.254.x, Switch-Port 5 als Trunk ohne natives VLAN (Rest vom AP-Test)"},
	{"id": "nativ", "text": "Natives VLAN 20 am Trunk-Port 5 gesetzt"},
	{"id": "inst", "text": "Switch-Port 5: switchport mode access, access vlan 20, write memory"},
	{"id": "test1", "text": "Test: ipconfig /renew 10.20.0.57, ping fs01 erfolgreich"},
	{"id": "kunde", "text": "Meister informiert: Testkonfiguration nach dem AP-Test zurücksetzen"},
]

var modus := "trunk"        ## "trunk" oder "access"
var nativ := 0
var gespeichert := {"modus": "trunk", "nativ": 0}
var reload_falle := false
var befund_ip := false
var befund_cfg := false
var renew_ok := false
var ping_ok := false


func _init() -> void:
	last_line = "Der PC an Werkbank 2 hat seit gestern kein Netz. Das Lämpchen an der Buchse leuchtet aber. Kannst du mal schauen?"


func auftrag_id() -> String:
	return "5.21"


func titel() -> String:
	return "Auftrag 5.21: „Werkbank 2 hat seit gestern kein Netz“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_521


func ticket_zeilen() -> Array:
	return ZEILEN_521


func ticket_nr() -> String:
	return "#20261224-521"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder braucht Werkbank 2 für die Datenrettungen.", "farbe": Color(0.25, 0.35, 0.3)}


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
	Game.net.port_trunk = {PORT: 0}



func _exit_tree() -> void:
	super()
	if Game.net:
		Game.net.port_trunk = {}


func _anwenden() -> void:
	if modus == "access":
		Game.net.port_trunk = {}
	else:
		Game.net.port_trunk = {PORT: nativ}


func _hat_netz() -> bool:
	return modus == "access" or nativ == 20


func ipconfig_ausgefuehrt(d: Dictionary) -> void:
	if str(d.get("art", "")) == "apipa" and not befund_ip:
		befund_ip = true
		log_event("ipconfig: APIPA 169.254.81.23 – keine DHCP-Antwort")
	elif _behoben() and str(d.get("ip", "")).begins_with("10.20.0.") and not renew_ok:
		renew_ok = true
		log_event("ipconfig: %s aus VLAN 20" % d["ip"])


func ping_ergebnis(art: String, erreichbar: bool) -> void:
	if art == "server" and erreichbar and _behoben() and not ping_ok:
		ping_ok = true
		log_event("ping fs01: Antwort von 10.20.0.10")


func werkstatt_pc_optionen() -> Array:
	return [["Switch-Konsole (NetLine 24G)", switch_konsole]]


func _cfg_text() -> String:
	var t := "interface GigabitEthernet0/%d\n" % PORT
	if modus == "access":
		t += " description WB2-1\n switchport mode access\n switchport access vlan 20\n"
	else:
		t += " description AP-Test Lager\n switchport mode trunk\n switchport trunk allowed vlan 30,99\n"
		if nativ > 0:
			t += " switchport trunk native vlan %d\n" % nativ
	t += " spanning-tree portfast\n!"
	return t


func switch_konsole() -> void:
	Game.add_time(60, "netz")
	var net: Netzwerk = Game.net
	var t := "NetLine 24G · Konsole 115200 Baud\n\nNetLine# show interfaces status\n"
	for n in [3, 4, PORT, 9]:
		var sp: Port = net.rack.switch_ports[n - 1]
		if n == PORT:
			t += "Gi0/%d  WB2-1   connected  %s\n" % [n, "trunk     1000 a-full" if modus == "trunk" else "20        1000 a-full"]
		elif net.port_link(sp):
			t += "Gi0/%d  %-7s connected  20        1000 a-full\n" % [n, "WB1-%d" % n if n < 5 else "WB3-1"]
	t += "\nNetLine# show running-config interface gi0/%d\n%s\n" % [PORT, _cfg_text()]
	if modus != gespeichert["modus"] or nativ != int(gespeichert["nativ"]):
		t += "\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	if not befund_cfg and modus == "trunk":
		befund_cfg = true
		log_event("Switch-Konsole: Port 5 als Trunk (allowed 30,99), kein natives VLAN")
	var opts: Array = []
	if modus == "trunk":
		opts.append(["Port 5: switchport mode access · switchport access vlan 20", func(): _setzen("access")])
		if nativ != 20:
			opts.append(["Port 5: switchport trunk native vlan 20", func(): _setzen("nativ")])
	opts.append(["write memory", func(): _setzen("write")])
	opts.append(["reload (Switch neu starten)", func(): _setzen("reload")])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Switch-Konsole", t, opts, "", "Werkstatt-PC")


func _setzen(art: String) -> void:
	Game.add_time(30, "netz")
	match art:
		"access":
			modus = "access"
			nativ = 0
			log_event("Switch: Port 5 switchport mode access, access vlan 20")
		"nativ":
			nativ = 20
			log_event("Switch: Port 5 trunk native vlan 20 (Notlösung)")
		"write":
			gespeichert = {"modus": modus, "nativ": nativ}
			log_event("Switch: write memory")
		"reload":
			Game.add_time(180, "netz")
			modus = str(gespeichert["modus"])
			nativ = int(gespeichert["nativ"])
			if not reload_falle:
				reload_falle = true
				malus.append([-10, "Switch mitten am Tag neu gestartet: ganzes Werkstattnetz drei Minuten weg."])
			log_event("Switch: reload (gespeicherte Konfiguration geladen)")
	_anwenden()
	switch_konsole()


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
	return "Meister informieren (Testkonfiguration am Switch)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der Kollege soll nach seinen Tests den Port wieder zurückstellen – und es hier dokumentieren."
	log_event("Meister informiert (Trunk-Rest vom AP-Test)")
	talk_customer()


func _behoben() -> bool:
	return modus == "access" and gespeichert["modus"] == "access"


func _ursache_bekannt() -> bool:
	return befund_ip and befund_cfg


func admin_ziel() -> String:
	if not befund_ip:
		return "cmd: ipconfig"
	if not befund_cfg:
		return "Stehpult: Switch-Konsole, Port 5 ansehen."
	if not _behoben():
		return "Switch-Konsole: Port 5 als Access-Port in VLAN 20, write memory."
	if not renew_ok:
		return "cmd: ipconfig /renew"
	if not ping_ok:
		return "cmd: ping fs01"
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
		return "Link ja, IP nein: Ein Trunk erwartet getaggte Rahmen. Ein PC sendet ungetaggt – er gehört an einen Access-Port."
	return "Neue Adresse holen und den Server anpingen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"nativ":
			return nativ == 20
		"inst":
			return _behoben()
		"test1":
			return renew_ok and ping_ok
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
	var bronze: bool = _hat_netz()
	var silver: bool = _behoben() and renew_ok and ping_ok and not reload_falle and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Werkstatt-PC auf Werkbank 2 hat wieder Netz"],
		[_behoben(), "Port 5 als Access-Port in VLAN 20, Konfiguration gespeichert"],
		[renew_ok and ping_ok, "Funktionstest: ipconfig /renew mit 10.20.0.x, ping fs01"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: APIPA und Trunk-Konfiguration belegt"],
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
	var s := "Fragen: was geht nicht, seit wann und was wurde geändert (AP-Test), gehen andere Plätze. Switch nicht neu starten. "
	s += "Werkstatt-PC, cmd: ipconfig – APIPA 169.254.81.23. Stehpult, Switch-Konsole: Port 5 connected als trunk, running-config: mode trunk, allowed vlan 30,99. "
	s += "switchport mode access, switchport access vlan 20, write memory. ipconfig /renew – 10.20.0.57, ping fs01. Ticket, Meister informieren."
	return s
