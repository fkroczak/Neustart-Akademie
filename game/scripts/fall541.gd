class_name Fall541
extends FallAdmin
## Auftrag 5.41: „Neuer Empfangs-PC: Zeiterfassung meldet nach jedem Start ‚Server nicht erreichbar‘“ – Der neue
## Mini-PC am Empfang (Switch-Port Gi0/7) startet mit seiner SSD in zwölf Sekunden. Die Zeiterfassung im Autostart findet
## den Server nicht; eine Minute später geht alles. Der Port ist kein Edge-Port (kein PortFast): Spanning Tree lässt ihn
## nach dem Link erst 30 Sekunden lauschen und lernen (15 s + 15 s), solange bekommt der PC keine DHCP-Antwort.
## Methode: ipconfig direkt nach dem Start (169.254…, im Gespräch), Switch-Konsole über den Werkstatt-PC: `show logging`
## (Link up 08:00:01, forwarding 08:00:31), `show spanning-tree interface Gi0/7 detail` (Edge: nein, Zustände LIS/LRN),
## `spanning-tree portfast` am Port, `spanning-tree bpduguard enable`, write memory; Neustart-Test im Gespräch.
## Notlösung: Autostart verzögern (Bronze). Falle: `no spanning-tree vlan 20` (Schleifenschutz weg, Bronze, −15).
## Fangfrage: Netzwerkkarte tauschen. Fehlerbild: net-portfast.
## Koordinaten: Werkstatt-PC auf Werkbank 2 (Konsole), Empfangs-PC im Gespräch.
const FRAGEN_541 := [
	{"id": "was", "frage": "Was passiert genau nach dem Einschalten?",
		"antwort": "Desktop ist sofort da, dann kommt von der Zeiterfassung „Server nicht erreichbar“. Wenn ich sie eine Minute später starte, geht es.",
		"notiz": "Fehler nur direkt nach dem Start, eine Minute später gut."},
	{"id": "alt", "frage": "War das beim alten PC am Empfang auch so?",
		"antwort": "Nein, der alte brauchte aber auch zwei Minuten zum Hochfahren. Der neue ist in zwölf Sekunden da.",
		"notiz": "Alter PC langsam, neuer bootet in 12 s."},
	{"id": "port", "frage": "Hängt der neue PC an derselben Dose wie der alte?",
		"antwort": "Ja, Dose E-1, laut Liste Switch-Port 7.",
		"notiz": "Dose E-1 = Gi0/7."},
	# Fangfrage
	{"id": "nic", "falle": true, "frage": "Die Netzwerkkarte braucht zu lange. Ich baue eine andere ein.",
		"antwort": "In einen Mini-PC? Da ist doch gar kein Platz. Und nach einer Minute geht sie ja.",
		"notiz": "Falle: Karte ist in Ordnung."},
]

const ZEILEN_541 := [
	{"id": "fa", "text": "Auftrag: Zeiterfassung am neuen Empfangs-PC findet nach dem Start den Server nicht"},
	{"id": "befund", "text": "Befund: Gi0/7 ohne PortFast, Spanning Tree hält den Port nach dem Link 30 s in Listening/Learning, PC hat bis dahin 169.254.x.x"},
	{"id": "nic", "text": "Netzwerkkarte des Empfangs-PCs getauscht"},
	{"id": "inst", "text": "Gi0/7: spanning-tree portfast und bpduguard, write memory"},
	{"id": "test1", "text": "Test: Neustart des Empfangs-PCs, Zeiterfassung verbindet sofort"},
	{"id": "kunde", "text": "Meister informiert: Endgeräte-Ports als Edge-Port, Spanning Tree bleibt an"},
]

var portfast := false
var bpduguard := false
var gespeichert := false
var stp_aus := false
var verzoegert := false
var befund_ip := false
var befund_log := false
var befund_stp := false
var test_ok := false


func _init() -> void:
	last_line = "Der neue Empfangs-PC ist schnell, aber die Zeiterfassung meckert jeden Morgen „Server nicht erreichbar“. Später geht es. Kannst du dir das ansehen?"


func auftrag_id() -> String:
	return "5.41"


func titel() -> String:
	return "Auftrag 5.41: „Neuer Empfangs-PC: Zeiterfassung meldet nach jedem Start ‚Server nicht erreichbar‘“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_541


func ticket_zeilen() -> Array:
	return ZEILEN_541


func ticket_nr() -> String:
	return "#20261225-541"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder betreut auch den Empfang vorne im Laden.", "farbe": Color(0.25, 0.35, 0.3)}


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


## Sekunden nach dem Link, bis Gi0/7 Daten weiterleitet.
func verzoegerung() -> int:
	return 0 if portfast or stp_aus else 30


func _ungespeichert() -> bool:
	return (portfast or bpduguard or stp_aus) and not gespeichert


func switch_konsole() -> void:
	Game.add_time(15, "netz")
	var t := "NetLine 24G · Konsole\n\nNetLine# show interfaces status\nPort    Name              Status       Vlan\nGi0/5   WB2-Werkstatt-PC  connected    20\nGi0/7   Empfang-E1        connected    20\n"
	if _ungespeichert():
		t += "\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show logging", _logging])
	opts.append(["show spanning-tree interface Gi0/7 detail", _stp])
	if not portfast:
		opts.append(["interface Gi0/7: spanning-tree portfast", _portfast])
	if portfast and not bpduguard:
		opts.append(["interface Gi0/7: spanning-tree bpduguard enable", _bpdu])
	if not stp_aus:
		opts.append(["no spanning-tree vlan 20", _stp_aus])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Switch-Konsole")


func _zurueck(t: String) -> void:
	Game.hud.show_dialog("Werkstatt-PC", t, [["Zurück", switch_konsole]], "", "Switch-Konsole")


func _logging() -> void:
	Game.add_time(10, "netz")
	var v := verzoegerung()
	var t := "NetLine# show logging\n\nDec 25 08:00:01: %%LINK-3-UPDOWN: Interface Gi0/7, changed state to up\nDec 25 08:00:%02d: %%SPANTREE-6-PORT_STATE: Port Gi0/7 instance 20 moving from %s to forwarding\nDec 25 08:00:14: Empfang-E1 DHCPDISCOVER (keine Weiterleitung, Port nicht forwarding)" % [1 + v, "learning" if v > 0 else "blocking"]
	if v == 0:
		t = "NetLine# show logging\n\nDec 25 08:00:01: %LINK-3-UPDOWN: Interface Gi0/7, changed state to up\nDec 25 08:00:01: %SPANTREE-6-PORT_STATE: Port Gi0/7 instance 20 moving from blocking to forwarding"
	elif not befund_log:
		befund_log = true
		log_event("show logging: Gi0/7 erst nach 30 s forwarding")
	_zurueck(t)


func _stp() -> void:
	Game.add_time(10, "netz")
	var t := "NetLine# show spanning-tree interface Gi0/7 detail\n\n"
	if stp_aus:
		t += "Spanning tree für VLAN 20 ist abgeschaltet."
	else:
		t += " Port 7 (GigabitEthernet0/7) of VLAN0020 is designated forwarding\n   Port path cost 4, Port priority 128\n   Timers: forward delay 15 s (listening 15 s, learning 15 s)\n   The port is in the %s mode\n   Link type is point-to-point by default\n   Bpdu guard is %s" % ["portfast edge" if portfast else "non-edge (portfast disabled)", "enabled" if bpduguard else "disabled"]
		if not portfast and not befund_stp:
			befund_stp = true
			log_event("show spanning-tree: Gi0/7 kein Edge-Port")
	_zurueck(t)


func _portfast() -> void:
	Game.add_time(10, "netz")
	portfast = true
	test_ok = false
	log_event("Gi0/7 spanning-tree portfast")
	switch_konsole()


func _bpdu() -> void:
	Game.add_time(10, "netz")
	bpduguard = true
	log_event("Gi0/7 bpduguard")
	switch_konsole()


func _stp_aus() -> void:
	Game.add_time(10, "netz")
	stp_aus = true
	test_ok = false
	malus.append([-15, "Spanning Tree für VLAN 20 abgeschaltet – eine gesteckte Schleife legt jetzt das ganze Netz lahm."])
	log_event("no spanning-tree vlan 20 (Falle)")
	switch_konsole()


func _speichern() -> void:
	Game.add_time(10, "netz")
	gespeichert = portfast or bpduguard or stp_aus
	log_event("Switch: write memory")
	switch_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Empfangs-PC neu starten, sofort ipconfig und Zeiterfassung beobachten", neustart_test])
	if not verzoegert:
		opts.append(["Zeiterfassung im Autostart um 60 Sekunden verzögern", verzoegern])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func neustart_test() -> void:
	Game.add_time(75, "netz")
	if verzoegerung() > 0:
		if not befund_ip:
			befund_ip = true
			log_event("Nach dem Start: 169.254.x.x")
		last_line = "12 s nach dem Einschalten: ipconfig zeigt 169.254.40.17. %s" % ("Die Zeiterfassung startet erst nach einer Minute – dann geht sie." if verzoegert else "Zeiterfassung: „Server nicht erreichbar“. Nach 30 Sekunden kommt 10.20.0.57.")
	else:
		last_line = "12 s nach dem Einschalten: ipconfig zeigt 10.20.0.57, die Zeiterfassung meldet „Verbunden“. Meister: „So muss das!“"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Neustart: sofort Adresse und Verbindung")
	talk_customer()


func verzoegern() -> void:
	Game.add_time(60, "sicht")
	verzoegert = true
	last_line = "Zeiterfassung startet jetzt erst eine Minute nach der Anmeldung."
	log_event("Autostart verzögert (Notlösung)")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Edge-Port, Spanning Tree bleibt an)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ports für Endgeräte als Edge-Port – und wenn da einer einen Switch ansteckt, macht BPDU Guard den Port zu. Verstanden."
	log_event("Meister informiert (PortFast)")
	talk_customer()


func _behoben() -> bool:
	return portfast and not stp_aus


func _ursache_bekannt() -> bool:
	return befund_ip and befund_stp


func admin_ziel() -> String:
	if not befund_ip:
		return "Gespräch: Empfangs-PC neu starten, ipconfig sofort ansehen"
	if not befund_stp:
		return "Switch-Konsole: show spanning-tree interface Gi0/7 detail"
	if not portfast:
		return "Switch-Konsole: Gi0/7 spanning-tree portfast"
	if not bpduguard or not gespeichert:
		return "Switch-Konsole: bpduguard enable, write memory"
	if not test_ok:
		return "Gespräch: Neustart-Test"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_stp:
		return "Der alte PC war langsam, der neue zu schnell: Was macht der Switch in den ersten 30 Sekunden nach dem Link?"
	return "Ports für Endgeräte gehören als Edge-Port (PortFast) konfiguriert, mit BPDU Guard – Spanning Tree bleibt an."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"nic":
			return false
		"inst":
			return _behoben() and bpduguard and gespeichert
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
	var bronze: bool = portfast or stp_aus or verzoegert
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and bpduguard and gespeichert and not verzoegert and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Zeiterfassung verbindet nach dem Start"],
		[_behoben(), "Gi0/7 als Edge-Port, Spanning Tree bleibt an"],
		[test_ok, "Funktionstest: Neustart, sofort verbunden"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: APIPA nach dem Start und Port-Zustand belegt"],
		[bpduguard and gespeichert and not verzoegert, "BPDU Guard, gespeichert, keine Autostart-Krücke"],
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
	var s := "Fragen: was passiert (Fehler nur direkt nach dem Start), alter PC (2 min Boot), Dose (E-1 = Gi0/7). Keine neue Netzwerkkarte. "
	s += "Neustart mit sofortigem ipconfig (169.254…). Switch: show logging (forwarding erst nach 30 s), show spanning-tree interface Gi0/7 detail (non-edge). "
	s += "spanning-tree portfast und bpduguard enable an Gi0/7, write memory. Spanning Tree nicht abschalten, Autostart nicht verzögern. Neustart-Test, Ticket, Meister informieren."
	return s
