class_name Fall536
extends FallAdmin
## Auftrag 5.36: „Zweites Kabel zum Lager bringt keinen Gewinn“ – Jonas hat zwischen Kern-Switch und Lager-Switch ein
## zweites Kabel gezogen (Gi0/20 zusätzlich zu Gi0/22) und auf dem Lager-Switch einen Port-Channel mit LACP (mode
## active) eingerichtet. Am Kern-Switch sind beide Ports noch einzelne Trunks: Spanning Tree blockiert Gi0/20, die
## Sicherung vom Lager-NAS läuft weiter mit 1 Gbit/s.
## Methode: Switch-Konsole am Stehpult (`werkstatt_pc_optionen()`): `show cdp neighbors` (beide Ports zum Lager-Switch),
## `show spanning-tree vlan 20` (Gi0/20 Altn BLK), `interface range gi0/20, gi0/22` + `channel-group 1 mode active`,
## `show etherchannel summary` (Po1 SU, beide P), `write memory`; Kopiertest im Gespräch (2 Ströme gleichzeitig).
## Fallen: `channel-group 1 mode on` gegen LACP (Ports err-disabled, Lager offline), Spanning Tree am Port abschalten
## (Schleife), Fangfrage Kabeltausch. Ungespeichert = Bronze. Fehlerbild: netz-lacp.
## Koordinaten: Switch im Serverschrank, Konsole am Stehpult.

const FRAGEN_536 := [
	{"id": "was", "frage": "Was ist das Problem genau?",
		"antwort": "Jonas hat ein zweites Kabel ins Lager gelegt, damit die nächtliche Sicherung vom Lager-NAS schneller geht. Sie dauert aber immer noch fünf Stunden.",
		"notiz": "Zweites Kabel ins Lager, Sicherung nicht schneller."},
	{"id": "jonas", "frage": "Was hat Jonas am Lager-Switch eingestellt?",
		"antwort": "Er sagt: „Port-Channel 1 aus den zwei Ports, LACP auf active, wie im Handbuch.“ Am großen Switch hat er nichts gemacht, da wollte er dich fragen.",
		"notiz": "Lager-Switch: Port-Channel 1, LACP active. Kern-Switch unverändert."},
	{"id": "kabel", "frage": "Leuchten an beiden Ports die LEDs?",
		"antwort": "Am großen Switch leuchten 20 und 22 beide grün. Die 20 blinkt aber nie.",
		"notiz": "Beide Links oben, über Gi0/20 läuft kein Verkehr."},
	# Fangfrage
	{"id": "tausch", "falle": true, "frage": "Das neue Kabel ist wohl defekt, ich tausche es.",
		"antwort": "Das hat Jonas schon mit dem Kabeltester gemessen: alle acht Adern in Ordnung.",
		"notiz": "Falle: Kabel ist geprüft und in Ordnung."},
]

const ZEILEN_536 := [
	{"id": "fa", "text": "Auftrag: zweite Verbindung zum Lager-Switch bringt keine zusätzliche Bandbreite"},
	{"id": "befund", "text": "Befund: Gi0/20 und Gi0/22 einzelne Trunks zum Lager-Switch, Spanning Tree blockiert Gi0/20; Gegenseite LACP active"},
	{"id": "tausch", "text": "Patchkabel Gi0/20 getauscht"},
	{"id": "inst", "text": "Kern-Switch: Gi0/20 und Gi0/22 in Port-Channel 1 (LACP active), write memory"},
	{"id": "test1", "text": "Test: Po1 mit beiden Ports gebündelt, zwei Kopien gleichzeitig zusammen rund 1,8 Gbit/s"},
	{"id": "kunde", "text": "Meister informiert: Einzelverbindung bleibt bei 1 Gbit/s, Bündel teilt Verbindungen auf beide Leitungen"},
]

var modus := ""
var modus_gespeichert := ""
var err_disabled := false
var stp_aus := false
var befund_cdp := false
var befund_stp := false
var test_ok := false


func _init() -> void:
	last_line = "Jonas hat ein zweites Kabel ins Lager gelegt, aber die Sicherung ist kein bisschen schneller. Kannst du am großen Switch mal schauen?"


func auftrag_id() -> String:
	return "5.36"


func titel() -> String:
	return "Auftrag 5.36: „Zweites Kabel zum Lager bringt keinen Gewinn“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_536


func ticket_zeilen() -> Array:
	return ZEILEN_536


func ticket_nr() -> String:
	return "#20261224-536"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder wartet jeden Morgen auf die Sicherung aus dem Lager.", "farbe": Color(0.25, 0.35, 0.3)}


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


func gebuendelt() -> bool:
	return modus == "active" and not err_disabled


func lager_erreichbar() -> bool:
	return not err_disabled


func _ungespeichert() -> bool:
	return modus != modus_gespeichert


func _behoben() -> bool:
	return gebuendelt() and not stp_aus and not _ungespeichert()


func switch_konsole() -> void:
	Game.add_time(15, "netz")
	var t := "NetLine 24G · Konsole 115200 Baud\n\nNetLine# show running-config interface Gi0/20\ninterface GigabitEthernet0/20\n description Lager-Switch 2\n switchport mode trunk"
	if modus != "":
		t += "\n channel-group 1 mode %s" % modus
	if stp_aus:
		t += "\n spanning-tree bpdufilter enable"
	if _ungespeichert():
		t += "\n\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show cdp neighbors", _cdp])
	opts.append(["show spanning-tree vlan 20", _stp])
	opts.append(["show etherchannel summary", _summary])
	if modus == "":
		opts.append(["interface range gi0/20, gi0/22 · channel-group 1 mode active", _modus.bind("active")])
		opts.append(["interface range gi0/20, gi0/22 · channel-group 1 mode on", _modus.bind("on")])
	else:
		opts.append(["interface range gi0/20, gi0/22 · no channel-group 1 · shutdown · no shutdown", _modus.bind("")])
	if not stp_aus:
		opts.append(["interface gi0/20 · spanning-tree bpdufilter enable", _stp_aus])
	else:
		opts.append(["interface gi0/20 · no spanning-tree bpdufilter", _stp_an])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Switch-Konsole", t, opts, "", "Werkstatt-PC")


func _cdp() -> void:
	Game.add_time(10, "netz")
	if not befund_cdp:
		befund_cdp = true
		log_event("show cdp neighbors: Gi0/20 und Gi0/22 zum Lager-Switch")
	var t := "NetLine# show cdp neighbors\nDevice ID        Local Intrfce     Holdtme    Capability  Platform   Port ID\nLager-SW         Gig 0/20          152        S I         NL-8G      Gig 0/7\nLager-SW         Gig 0/22          152        S I         NL-8G      Gig 0/8\nAP-Werkstatt     Gig 0/21          131        T I         AX-2       Gig 0"
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _stp() -> void:
	Game.add_time(10, "netz")
	var t := "NetLine# show spanning-tree vlan 20\n\nVLAN0020\n  Root ID    Priority    4116 (this switch is the root)\n\nInterface           Role Sts Cost      Prio.Nbr Type\n------------------- ---- --- --------- -------- ----\n"
	if stp_aus:
		t += "Gi0/20              Desg FWD 4         128.20   P2p (BPDU-Filter)\nGi0/22              Desg FWD 4         128.22   P2p\n\n%SW_MATRIX-4-MACFLAP_NOTIF: Host 3c52.a1f0.0001 in vlan 20 is flapping between port Gi0/20 and port Gi0/22"
	elif gebuendelt():
		t += "Po1                 Desg FWD 3         128.65   P2p"
	elif err_disabled:
		t += "Gi0/1               Desg FWD 4         128.1    P2p\n(Gi0/20, Gi0/22: err-disabled)"
	else:
		t += "Gi0/20              Altn BLK 4         128.20   P2p\nGi0/22              Desg FWD 4         128.22   P2p"
		if not befund_stp:
			befund_stp = true
			log_event("show spanning-tree: Gi0/20 Altn BLK")
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _summary() -> void:
	Game.add_time(10, "netz")
	var t := "NetLine# show etherchannel summary\nFlags:  D - down  P - bundled in port-channel  s - suspended\n        S - Layer2  U - in use  w - waiting to be aggregated\n\nGroup  Port-channel  Protocol    Ports\n------+-------------+-----------+---------------------\n"
	if modus == "":
		t += "(keine Port-Channel konfiguriert)"
	elif modus == "on":
		t += "1      Po1(SD)          -        Gi0/20(D)    Gi0/22(D)\n\n%PM-4-ERR_DISABLE: channel-misconfig (STP) error detected on Po1, putting Gi0/20 in err-disable state\n%PM-4-ERR_DISABLE: channel-misconfig (STP) error detected on Po1, putting Gi0/22 in err-disable state"
	else:
		t += "1      Po1(SU)         LACP      Gi0/20(P)    Gi0/22(P)"
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _modus(m: String) -> void:
	Game.add_time(40, "netz")
	modus = m
	test_ok = false
	if m == "on":
		err_disabled = true
		malus.append([-10, "Statisches Bündel gegen LACP: beide Ports err-disabled, das Lager war offline."])
		log_event("channel-group 1 mode on – Ports err-disabled, Lager offline (Falle)")
	elif m == "active":
		err_disabled = false
		log_event("channel-group 1 mode active – Po1 mit LACP")
	else:
		err_disabled = false
		log_event("no channel-group 1, Ports neu gestartet")
	switch_konsole()


func _stp_aus() -> void:
	Game.add_time(20, "netz")
	stp_aus = true
	test_ok = false
	malus.append([-10, "BPDU-Filter auf einer redundanten Leitung: Schleife, MAC-Flapping im ganzen Netz."])
	log_event("spanning-tree bpdufilter enable auf Gi0/20 (Falle)")
	switch_konsole()


func _stp_an() -> void:
	Game.add_time(20, "netz")
	stp_aus = false
	log_event("no spanning-tree bpdufilter auf Gi0/20")
	switch_konsole()


func _speichern() -> void:
	Game.add_time(15, "netz")
	modus_gespeichert = modus
	log_event("Switch: write memory")
	switch_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Kopiertest: zwei Lager-Rechner kopieren gleichzeitig auf fs01", kopiertest])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func kopiertest() -> void:
	Game.add_time(120, "netz")
	if not lager_erreichbar():
		last_line = "Jonas aus dem Lager: „Wir haben gar kein Netz mehr! Die Scanner sind auch weg.“"
		log_event("Kopiertest: Lager offline")
	elif stp_aus:
		last_line = "Jonas: „Alles hängt, die Kopien brechen ab, und die Switch-LEDs flackern wie verrückt.“"
		log_event("Kopiertest: Schleife, Abbruch")
	elif gebuendelt():
		last_line = "Jonas: „Rechner 1: 112 MB/s, Rechner 2: 109 MB/s – gleichzeitig. Vorher hatten sie zusammen 112.“"
		if not stp_aus and not test_ok:
			test_ok = true
			log_event("Kopiertest: 2 × 110 MB/s über Po1")
	else:
		last_line = "Jonas: „Rechner 1: 57 MB/s, Rechner 2: 55 MB/s. Zusammen wie immer.“"
		log_event("Kopiertest: zusammen 112 MB/s")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Bündel teilt Verbindungen auf, Einzelkopie bleibt bei 1 Gbit/s)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also wird eine einzelne Kopie nicht schneller, aber zwei gleichzeitig schon. Dann lass ich die Sicherung in zwei Aufträge teilen."
	log_event("Meister informiert (Lastverteilung je Verbindung)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_cdp and befund_stp and asked.has("jonas")


func admin_ziel() -> String:
	if not befund_cdp:
		return "Stehpult, Switch-Konsole: show cdp neighbors"
	if not befund_stp and not gebuendelt():
		return "Switch: show spanning-tree vlan 20"
	if not gebuendelt():
		return "Switch: Gi0/20 und Gi0/22 in Port-Channel 1 bündeln (wie die Gegenseite)"
	if _ungespeichert():
		return "Switch: write memory"
	if not test_ok:
		return "Gespräch: Kopiertest mit zwei Rechnern"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_stp:
		return "Zwei Leitungen zwischen denselben Switches sind für Spanning Tree eine Schleife – eine wird blockiert."
	return "Erst ein Bündel mit demselben Protokoll wie auf dem Lager-Switch macht aus zwei Leitungen eine. Statisch gegen LACP geht schief."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"tausch":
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
	var bronze: bool = gebuendelt() and not stp_aus
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Beide Leitungen im Port-Channel gebündelt"],
		[_behoben(), "LACP wie auf der Gegenseite, Spanning Tree aktiv, gespeichert"],
		[test_ok, "Funktionstest: zwei Kopien gleichzeitig mit voller Rate"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Nachbarn und blockierten Port belegt, Gegenseite erfragt"],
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
	var s := "Fragen: was ist das Problem (Sicherung nicht schneller), was hat Jonas eingestellt (Port-Channel 1, LACP active), LEDs (20 ohne Verkehr). Kabel nicht tauschen. "
	s += "Switch-Konsole: show cdp neighbors – Gi0/20 und Gi0/22 zum Lager-Switch; show spanning-tree vlan 20 – Gi0/20 Altn BLK. "
	s += "interface range gi0/20, gi0/22 · channel-group 1 mode active (nicht mode on), show etherchannel summary – Po1(SU), write memory. Kopiertest mit zwei Rechnern. Ticket, Meister informieren."
	return s
