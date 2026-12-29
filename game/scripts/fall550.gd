class_name Fall550
extends FallAdmin
## Auftrag 5.50: „Telefonate sind abgehackt, sobald die Cloud-Sicherung läuft“ – Die Telefone (VLAN 60) telefonieren
## über den SIP-Anbieter ins Internet. Seit die neue Cloud-Sicherung von fs01 tagsüber hochlädt, ist der Upload der
## 100-Mbit/s-Leitung voll; die Warteschlange liegt im Modem, Sprachpakete warten hinter Sicherungspaketen (Jitter,
## Paketverlust). Methode über werkstatt_pc_optionen (Firewall): WAN-Auslastung, Gesprächsqualität der Telefonanlage,
## Traffic Shaper: Pipe Upload 95 Mbit/s (unter der Leitung, damit die Firewall die Schlange hält), Queues VoIP
## (Gewicht 90) und Standard (Gewicht 10), Regel Quelle 10.60.0.0/24 -> VoIP, Rest -> Standard, Anwenden; Testanruf
## im Gespräch. Pipe mit 100 Mbit/s hilft nicht. Notlösung: Sicherung auf 20 Mbit/s drosseln (Bronze, wird nachts nicht
## fertig). Falle: Cloud-Sicherung abschalten (−10). Fehlerbild: net-qos-voip.
const FRAGEN_550 := [
	{"id": "was", "frage": "Wie hört sich das an?",
		"antwort": "Wie ein Roboter, Wörter fehlen. Der Kunde am anderen Ende hört mich kaum.",
		"notiz": "Abgehackt, Aussetzer – typisch Jitter/Paketverlust."},
	{"id": "wann", "frage": "Wann tritt das auf?",
		"antwort": "Tagsüber, vor allem vormittags. Nach Feierabend und morgens um sieben ist alles gut.",
		"notiz": "Nur tagsüber."},
	{"id": "neu", "frage": "Was hat sich in letzter Zeit geändert?",
		"antwort": "Jonas hat die Cloud-Sicherung für fs01 eingerichtet. Die lädt laufend die geänderten Dateien hoch.",
		"notiz": "Neue Cloud-Sicherung lädt tagsüber hoch."},
	# Fangfrage
	{"id": "telefone", "falle": true, "frage": "Dann sind die Telefone defekt, ich bestelle neue.",
		"antwort": "Alle sechs auf einmal? Und abends sind sie gut?",
		"notiz": "Falle: Telefone sind in Ordnung."},
]

const ZEILEN_550 := [
	{"id": "fa", "text": "Auftrag: Telefonate abgehackt während der Cloud-Sicherung"},
	{"id": "befund", "text": "Befund: WAN-Upload voll durch Cloud-Sicherung, Jitter und Paketverlust bei Gesprächen"},
	{"id": "telefone", "text": "Telefone getauscht"},
	{"id": "inst", "text": "Traffic Shaper: Pipe 95 Mbit/s Upload, Queue VoIP für VLAN 60 vor Standard"},
	{"id": "test1", "text": "Test: Testanruf während laufender Sicherung ohne Aussetzer"},
	{"id": "kunde", "text": "Meister informiert: Sicherung läuft weiter, Sprache hat Vorrang"},
]

var pipe := 0
var queues := false
var regel := false
var angewendet := false
var gedrosselt := false
var sicherung_aus := false
var befund_wan := false
var befund_jitter := false
var test_ok := false


func _init() -> void:
	last_line = "Am Telefon klinge ich wie ein Roboter, sagen die Kunden. Das geht so nicht. Schau dir das bitte an."


func auftrag_id() -> String:
	return "5.50"


func titel() -> String:
	return "Auftrag 5.50: „Telefonate sind abgehackt, sobald die Cloud-Sicherung läuft“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_550


func ticket_zeilen() -> Array:
	return ZEILEN_550


func ticket_nr() -> String:
	return "#20261225-550"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder telefoniert viel mit Kunden.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Firewall: Traffic Shaper", shaper], ["Firewall: Status WAN-Auslastung", wan_status], ["Telefonanlage: Gesprächsqualität", qualitaet]]


func _upload() -> float:
	if sicherung_aus:
		return 6.0
	if gedrosselt:
		return 26.0
	return 99.0


func _gut() -> bool:
	if sicherung_aus or gedrosselt:
		return true
	return angewendet and pipe == 95 and queues and regel


func wan_status() -> void:
	Game.add_time(15, "netz")
	befund_wan = true
	log_event("WAN-Auslastung: Upload %d Mbit/s" % int(_upload()))
	var t := "Firewall · Status · Schnittstelle WAN (Glasfaser 300/100 Mbit/s)\n\nDownload: 41 Mbit/s\nUpload: %d Mbit/s von 100\n\nTop-Verbindungen (Upload):\n" % int(_upload())
	if sicherung_aus:
		t += "10.60.0.21 -> sip.telefonanbieter.example  0,1 Mbit/s\n10.20.0.33 -> diverse                        4 Mbit/s"
	else:
		t += "10.20.0.10 (fs01) -> backup.wolkensicherung.example  %d Mbit/s\n10.60.0.21 -> sip.telefonanbieter.example  0,1 Mbit/s\n10.20.0.33 -> diverse  4 Mbit/s" % int(_upload() - 6)
	Game.hud.show_dialog("Werkstatt-PC", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Firewall")


func qualitaet() -> void:
	Game.add_time(15, "netz")
	befund_jitter = true
	log_event("Gesprächsqualität angesehen")
	var t := "Telefonanlage · Gesprächsqualität (letzte Gespräche)\n\nZeit   Nebenstelle  Jitter   Paketverlust  MOS\n"
	t += "07:12  21          3 ms     0,0 %         4,3\n"
	t += "09:48  21          68 ms    4,8 %         2,6\n"
	t += "10:31  24          81 ms    6,1 %         2,3\n"
	if test_ok:
		t += "(Testanruf) 21     4 ms     0,0 %         4,3\n"
	t += "\nMOS unter 3,5 = deutlich gestört."
	Game.hud.show_dialog("Werkstatt-PC", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Telefonanlage")


func shaper() -> void:
	Game.add_time(15, "netz")
	var t := "Firewall · Traffic Shaper\n\nPipes: %s\nQueues: %s\nRegeln: %s" % [
		("WAN-Upload %d Mbit/s" % pipe) if pipe > 0 else "(keine)",
		"VoIP (Gewicht 90), Standard (Gewicht 10)" if queues else "(keine)",
		"Quelle 10.60.0.0/24 -> VoIP, alle anderen -> Standard" if regel else "(keine)"]
	if (pipe > 0 or queues or regel) and not angewendet:
		t += "\n\nÄnderungen sind noch nicht angewendet."
	var opts: Array = []
	if pipe != 95:
		opts.append(["Pipe WAN-Upload 95 Mbit/s anlegen", func(): _pipe(95)])
	if pipe != 100:
		opts.append(["Pipe WAN-Upload 100 Mbit/s anlegen", func(): _pipe(100)])
	if not queues:
		opts.append(["Queues anlegen: VoIP (Gewicht 90), Standard (Gewicht 10)", _queues])
	if not regel:
		opts.append(["Regel: Quelle 10.60.0.0/24 (Telefone) -> VoIP, alle anderen -> Standard", _regel])
	if not gedrosselt:
		opts.append(["Regel: fs01 -> Cloud-Sicherung auf 20 Mbit/s begrenzen", _drosseln])
	opts.append(["Änderungen anwenden", _anwenden])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Firewall")


func _pipe(mbit: int) -> void:
	Game.add_time(30, "netz")
	pipe = mbit
	angewendet = false
	test_ok = false
	log_event("Pipe WAN-Upload %d Mbit/s" % mbit)
	shaper()


func _queues() -> void:
	Game.add_time(30, "netz")
	queues = true
	angewendet = false
	test_ok = false
	log_event("Queues VoIP/Standard")
	shaper()


func _regel() -> void:
	Game.add_time(30, "netz")
	regel = true
	angewendet = false
	test_ok = false
	log_event("Regel VLAN 60 -> VoIP")
	shaper()


func _drosseln() -> void:
	Game.add_time(30, "netz")
	gedrosselt = true
	angewendet = false
	test_ok = false
	log_event("Sicherung auf 20 Mbit/s gedrosselt (Notlösung)")
	shaper()


func _anwenden() -> void:
	Game.add_time(10, "netz")
	angewendet = true
	log_event("Traffic Shaper angewendet")
	shaper()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testanruf mit Meister Schröder während der Sicherung", testanruf])
	if not sicherung_aus:
		opts.append(["Cloud-Sicherung tagsüber abschalten", _sicherung_aus])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testanruf() -> void:
	Game.add_time(120, "netz")
	if not _gut() or (gedrosselt and not angewendet):
		last_line = "„Hallo? … Sie … ab … ackt.“ Noch genauso schlimm."
	elif sicherung_aus:
		last_line = "Klar und deutlich. Aber die Sicherung von fs01 steht jetzt den ganzen Tag."
	elif gedrosselt:
		last_line = "Klar und deutlich. Die Sicherung zeigt aber: „Restzeit 31 Stunden“ – das schafft sie nachts nie."
	else:
		last_line = "Klar und deutlich, kein Aussetzer – und die Sicherung lädt mit gut 90 Mbit/s weiter."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Testanruf klar bei laufender Sicherung")
	talk_customer()


func _sicherung_aus() -> void:
	Game.add_time(30, "netz")
	sicherung_aus = true
	test_ok = false
	malus.append([-10, "Cloud-Sicherung abgeschaltet – fs01 ist tagsüber nicht mehr gesichert."])
	log_event("Cloud-Sicherung abgeschaltet (Falle)")
	last_line = "Die Sicherung ist aus."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Sprache hat Vorrang vor der Sicherung)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also teilt die Firewall jetzt die Leitung auf, und das Telefon darf immer zuerst. Gut zu wissen."
	log_event("Meister informiert (Traffic Shaper)")
	talk_customer()


func _behoben() -> bool:
	return angewendet and pipe == 95 and queues and regel and not gedrosselt and not sicherung_aus


func _ursache_bekannt() -> bool:
	return befund_wan and befund_jitter


func admin_ziel() -> String:
	if not befund_jitter:
		return "Werkstatt-PC: Telefonanlage – Gesprächsqualität"
	if not befund_wan:
		return "Werkstatt-PC: Firewall – WAN-Auslastung"
	if pipe != 95:
		return "Traffic Shaper: Pipe Upload knapp unter der Leitung"
	if not queues or not regel:
		return "Traffic Shaper: Queues und Regel für VLAN 60"
	if not angewendet:
		return "Traffic Shaper: Änderungen anwenden"
	if not test_ok:
		return "Gespräch: Testanruf"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_wan:
		return "Abgehackt nur tagsüber – was läuft da noch über die Leitung? Gesprächsqualität und WAN-Auslastung ansehen."
	return "Die Firewall muss die Schlange halten: Pipe knapp unter 100 Mbit/s, VoIP-Queue für die Telefone vor dem Rest, anwenden."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"telefone":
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
	var bronze: bool = _gut() and angewendet
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("wann") and asked.has("neu") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Gespräche wieder klar"],
		[_behoben(), "Sprache vor Sicherung, Sicherung läuft weiter"],
		[test_ok, "Funktionstest: Testanruf bei laufender Sicherung"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Auslastung und Gesprächsqualität belegt"],
		[asked.has("wann") and asked.has("neu"), "Zeitpunkt und Änderung erfragt"],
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
	var s := "Fragen: was (Roboterstimme), wann (tagsüber), neu (Cloud-Sicherung). Telefone sind nicht defekt. "
	s += "Telefonanlage: Jitter 68–81 ms, Verlust über 4 %. Firewall: WAN-Upload 99 von 100 Mbit/s durch fs01. "
	s += "Traffic Shaper: Pipe 95 Mbit/s (nicht 100 – sonst staut es im Modem), Queues VoIP 90/Standard 10, Regel 10.60.0.0/24 -> VoIP, anwenden. "
	s += "Sicherung weder abschalten noch drosseln. Testanruf, Ticket, Meister informieren."
	return s
