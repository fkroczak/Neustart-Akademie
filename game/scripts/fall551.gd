class_name Fall551
extends FallAdmin
## Auftrag 5.51: „Seit den Infobildschirmen ist das WLAN quälend langsam“ – Der neue Infoscreen-Player am Empfang
## (Gi0/6, VLAN 20) sendet das Programm als Multicast 239.10.10.1 mit 38 Mbit/s an die drei Bildschirme. Ohne IGMP
## Snooping flutet der Kern-Switch den Strom an alle Ports im VLAN 20 – auch an die Access Points, die Multicast mit der
## niedrigsten Datenrate senden: das WLAN bricht ein. Methode über werkstatt_pc_optionen (Kern-Konsole): show interfaces
## counters (Multicast auf allen Ports), show ip igmp snooping (aus), `ip igmp snooping`, `ip igmp snooping querier`
## (kein Router im VLAN fragt, sonst laufen die Gruppen nach gut vier Minuten ab), show ip igmp snooping groups,
## write memory; WLAN-Test und Bildschirme nach fünf Minuten im Gespräch. Notlösung: Player abziehen (Bronze). Falle:
## storm-control multicast auf allen Ports (Bildschirme ruckeln, −10). Fehlerbild: net-igmp-snooping.
const FRAGEN_551 := [
	{"id": "was", "frage": "Wie äußert sich das?",
		"antwort": "Im WLAN lädt kaum noch etwas, die Handscanner hängen. Am Kabel ist es etwas zäh, aber geht.",
		"notiz": "WLAN stark betroffen, Kabel leicht."},
	{"id": "seit", "frage": "Seit wann?",
		"antwort": "Seit Jonas die drei Infobildschirme mit dem neuen Player am Empfang aufgebaut hat.",
		"notiz": "Seit Infoscreen-Player."},
	{"id": "player", "frage": "Wie kommt das Programm auf die Bildschirme?",
		"antwort": "Der Player schickt es übers Netz, alle drei zeigen dasselbe. Jonas meinte „Multicast“, damit es nur einmal gesendet wird.",
		"notiz": "Multicast vom Player an drei Empfänger."},
	# Fangfrage
	{"id": "ap", "falle": true, "frage": "Die Access Points sind zu schwach, wir brauchen neue.",
		"antwort": "Vor zwei Wochen waren sie noch schnell genug.",
		"notiz": "Falle: Access Points sind in Ordnung."},
]

const ZEILEN_551 := [
	{"id": "fa", "text": "Auftrag: WLAN langsam seit Inbetriebnahme der Infobildschirme"},
	{"id": "befund", "text": "Befund: Multicast 239.10.10.1 (38 Mbit/s) wird an alle Ports in VLAN 20 geflutet, IGMP Snooping aus"},
	{"id": "ap", "text": "Access Points getauscht"},
	{"id": "inst", "text": "Kern: ip igmp snooping und ip igmp snooping querier, write memory"},
	{"id": "test1", "text": "Test: WLAN schnell, Bildschirme laufen auch nach fünf Minuten"},
	{"id": "kunde", "text": "Meister informiert: Multicast nur noch an die Bildschirm-Ports"},
]

var snooping := false
var querier := false
var gespeichert := false
var storm := false
var abgezogen := false
var befund_zaehler := false
var befund_snoop := false
var befund_gruppen := false
var test_ok := false


func _init() -> void:
	last_line = "Seit die neuen Infobildschirme laufen, geht im WLAN fast nichts mehr. Die Handscanner im Lager hängen dauernd. Kannst du mal schauen?"


func auftrag_id() -> String:
	return "5.51"


func titel() -> String:
	return "Auftrag 5.51: „Seit den Infobildschirmen ist das WLAN quälend langsam“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_551


func ticket_zeilen() -> Array:
	return ZEILEN_551


func ticket_nr() -> String:
	return "#20261225-551"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat Infobildschirme aufstellen lassen.", "farbe": Color(0.25, 0.35, 0.3)}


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


func _flutet() -> bool:
	return not abgezogen and not snooping


func kern_konsole() -> void:
	Game.add_time(15, "netz")
	var t := "NetLine 24G (Kern) · Konsole"
	if (snooping or querier or storm) and not gespeichert:
		t += "\n\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show interfaces counters (Multicast)", _zaehler])
	opts.append(["show ip igmp snooping", _snoop])
	opts.append(["show ip igmp snooping groups", _gruppen])
	if not snooping:
		opts.append(["ip igmp snooping", _snooping])
	if not querier:
		opts.append(["ip igmp snooping querier (10.20.0.2)", _querier])
	if not storm:
		opts.append(["interface range Gi0/1-24: storm-control multicast level 1.00", _storm])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Switch-Konsole Kern")


func _zurueck(t: String) -> void:
	Game.hud.show_dialog("Werkstatt-PC", t, [["Zurück", kern_konsole]], "", "Switch-Konsole")


func _zaehler() -> void:
	Game.add_time(10, "netz")
	befund_zaehler = true
	log_event("show interfaces counters")
	var t := "NetLine# show interfaces counters\n\nPort    InOctets       InMcastPkts   OutMcastPkts\n"
	var viel := "4.812.330" if _flutet() else "312"
	t += "Gi0/2   %s   %s   %s\n" % ["  1.204.881.002", "     118", viel.lpad(12)]
	t += "Gi0/6   %s   %s   %s\n" % ["  9.731.554.190", "4.818.004" if not abgezogen else "       0", "     212"]
	t += "Gi0/9   %s   %s   %s   (Bildschirm)\n" % ["      412.090", "      30", "4.812.330" if not abgezogen else "       0"]
	t += "Gi0/17  %s   %s   %s   (AP Werkstatt)\n" % ["  2.004.112.880", "     402", viel.lpad(12)]
	t += "Gi0/18  %s   %s   %s   (AP Lager)\n" % ["  1.880.410.221", "     388", viel.lpad(12)]
	_zurueck(t)


func _snoop() -> void:
	Game.add_time(10, "netz")
	befund_snoop = true
	log_event("show ip igmp snooping: %s" % ("an" if snooping else "aus"))
	var t := "NetLine# show ip igmp snooping\n\nGlobal IGMP Snooping configuration:\n  IGMP snooping              : %s\n  IGMPv3 snooping            : Disabled\n\nVlan 20:\n  IGMP snooping              : %s\n  IGMP snooping querier      : %s" % [
		"Enabled" if snooping else "Disabled", "Enabled" if snooping else "Disabled", "Enabled (10.20.0.2)" if querier else "Disabled"]
	_zurueck(t)


func _gruppen() -> void:
	Game.add_time(10, "netz")
	befund_gruppen = true
	var t := "NetLine# show ip igmp snooping groups\n\nVlan  Group         Type   Version  Port List\n"
	if snooping and not abgezogen:
		t += "20    239.10.10.1   igmp   v2       Gi0/9, Gi0/10, Gi0/11"
		if not querier:
			t += "\n\n(Kein Querier im VLAN: Mitgliedschaften laufen nach 260 s ab.)"
	else:
		t += "(keine)"
	log_event("show ip igmp snooping groups")
	_zurueck(t)


func _snooping() -> void:
	Game.add_time(10, "netz")
	snooping = true
	test_ok = false
	log_event("ip igmp snooping")
	kern_konsole()


func _querier() -> void:
	Game.add_time(10, "netz")
	querier = true
	test_ok = false
	log_event("ip igmp snooping querier")
	kern_konsole()


func _storm() -> void:
	Game.add_time(20, "netz")
	storm = true
	test_ok = false
	malus.append([-10, "Storm Control für Multicast auf allen Ports – der Bildstrom wird gekappt, die Infobildschirme ruckeln."])
	log_event("storm-control multicast auf allen Ports (Falle)")
	kern_konsole()


func _speichern() -> void:
	Game.add_time(10, "netz")
	gespeichert = snooping or querier or storm
	log_event("Kern write memory")
	kern_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["WLAN-Geschwindigkeit am Handscanner messen, fünf Minuten auf die Bildschirme schauen", wlan_test])
	if not abgezogen:
		opts.append(["Infoscreen-Player am Empfang abziehen", _abziehen])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func wlan_test() -> void:
	Game.add_time(300, "netz")
	var t := ""
	if _flutet() and not storm:
		t = "Handscanner: 1,8 Mbit/s, Buchungen hängen. Die Bildschirme laufen."
	elif abgezogen:
		t = "Handscanner: 86 Mbit/s. Die Infobildschirme sind aber schwarz."
	elif storm:
		t = "Handscanner: 79 Mbit/s. Die Infobildschirme ruckeln und frieren immer wieder ein."
	elif not querier:
		t = "Handscanner: 88 Mbit/s. Nach gut vier Minuten werden die Infobildschirme aber schwarz."
	else:
		t = "Handscanner: 88 Mbit/s, Buchungen sofort. Die Infobildschirme laufen auch nach fünf Minuten flüssig."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("WLAN schnell, Bildschirme laufen")
	last_line = t
	talk_customer()


func _abziehen() -> void:
	Game.add_time(60, "netz")
	abgezogen = true
	test_ok = false
	log_event("Infoscreen-Player abgezogen (Notlösung)")
	last_line = "Der Player am Empfang ist abgezogen."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Multicast nur noch an die Bildschirme)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der Switch hat den Bildstrom also überall hingeschickt, auch an die WLAN-Sender. Und jetzt nur noch an die Bildschirme. Prima."
	log_event("Meister informiert (IGMP Snooping)")
	talk_customer()


func _behoben() -> bool:
	return snooping and querier and gespeichert and not storm and not abgezogen


func _ursache_bekannt() -> bool:
	return befund_zaehler and befund_snoop


func admin_ziel() -> String:
	if not befund_zaehler:
		return "Kern-Konsole: show interfaces counters"
	if not befund_snoop:
		return "Kern-Konsole: show ip igmp snooping"
	if not snooping:
		return "Kern-Konsole: ip igmp snooping"
	if not querier:
		return "Kern-Konsole: ip igmp snooping querier"
	if not gespeichert:
		return "Kern-Konsole: write memory"
	if not test_ok:
		return "Gespräch: WLAN-Test und fünf Minuten Bildschirme"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_snoop:
		return "Multicast geht an alle, die ihn wollen – woher weiß der Switch, wer ihn will? Zähler ansehen, IGMP Snooping prüfen."
	return "IGMP Snooping einschalten – und weil kein Router im VLAN fragt, auch den Querier. Speichern, fünf Minuten beobachten."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"ap":
			return false
		"inst":
			return snooping and querier and gespeichert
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
	var bronze: bool = not _flutet()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and befund_gruppen and asked.has("player") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "WLAN wieder schnell"],
		[_behoben(), "Multicast nur an die Bildschirme, Querier, gespeichert"],
		[test_ok, "Funktionstest: WLAN und Bildschirme nach fünf Minuten"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Zähler und Snooping-Status belegt"],
		[befund_gruppen and asked.has("player"), "Multicast-Gruppe und Player geklärt"],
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
	var s := "Fragen: was (WLAN, Handscanner), seit (Infoscreen-Player), player (Multicast). Access Points sind in Ordnung. "
	s += "Kern-Konsole: show interfaces counters (Multicast auf allen Ports, auch APs), show ip igmp snooping (Disabled), "
	s += "ip igmp snooping, ip igmp snooping querier, show ip igmp snooping groups (Gi0/9-11), write memory. "
	s += "Kein storm-control für Multicast, Player nicht abziehen. WLAN und Bildschirme nach fünf Minuten testen, Ticket, Meister informieren."
	return s
