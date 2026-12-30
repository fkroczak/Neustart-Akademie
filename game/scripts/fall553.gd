class_name Fall553
extends FallAdmin
## Auftrag 5.53: „Gäste-WLAN geht schon um fünf aus statt um sechs“ – Die Firewall-Regel für das Gäste-WLAN (GAST)
## gilt nur im Zeitplan „Geschäftszeiten“ (Mo–Fr 07:00–18:00). Beim Neuaufsetzen der Firewall wurde im Assistenten die
## Zeitzone Europe/Helsinki gewählt; NTP stimmt, die Firewall rechnet aber eine Stunde voraus: um 17:00 Ortszeit ist es
## für sie 18:00, die Regel endet. Methode: Gast-Handy um 17:05 im Gespräch, Live-Protokoll (Zeitstempel eine Stunde vor
## der Werkstattuhr, Block „außerhalb Zeitplan“), Zeitplan „Geschäftszeiten“ (stimmt), System > Allgemein (Zeitzone
## Europe/Helsinki, NTP synchron) – Zeitzone Europe/Berlin, Anwenden; Test um 17:30. Notlösung: Zeitplan auf 19:00
## verschieben (Bronze, Zeitstempel und Morgenbeginn bleiben falsch). Falle: Zeitplan von der Regel entfernen (Gast-WLAN
## rund um die Uhr, −10). Fangfrage: Access Point defekt. Fehlerbild: net-firewall-zeitzone.
## Koordinaten: Werkstatt-PC WB2 (Firewall), Gast-Handy im Gespräch.
const FRAGEN_553 := [
	{"id": "was", "frage": "Was passiert um fünf genau?",
		"antwort": "Die Kunden im Wartebereich sind noch verbunden, aber nichts lädt mehr. Punkt fünf, jeden Tag.",
		"notiz": "Gäste-WLAN verbunden, aber ab 17:00 kein Internet."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit wir die Firewall letzte Woche neu aufgesetzt haben. Vorher ging es bis sechs, wie es sein soll.",
		"notiz": "Seit dem Neuaufsetzen der Firewall."},
	{"id": "morgens", "frage": "Und morgens – ab wann geht es?",
		"antwort": "Jonas meint, morgens schon kurz vor sieben. Ist ihm aufgefallen, weil er früh da war.",
		"notiz": "Morgens schon ab ca. 06:00 – alles eine Stunde früher."},
	# Fangfrage
	{"id": "ap", "falle": true, "frage": "Dann geht der Access Point abends aus Überhitzung kaputt, ich bestelle einen neuen.",
		"antwort": "Der läuft doch rund um die Uhr, das interne WLAN geht ja auch abends.",
		"notiz": "Falle: Access Point ist in Ordnung."},
]

const ZEILEN_553 := [
	{"id": "fa", "text": "Auftrag: Gäste-WLAN ab 17:00 ohne Internet statt ab 18:00"},
	{"id": "befund", "text": "Befund: Firewall-Zeitzone Europe/Helsinki, Zeitplan endet dadurch eine Stunde zu früh"},
	{"id": "ap", "text": "Access Point getauscht"},
	{"id": "inst", "text": "Zeitzone der Firewall auf Europe/Berlin gestellt und angewendet"},
	{"id": "test1", "text": "Test: Gast-Handy um 17:30 mit Internet, Protokollzeit stimmt"},
	{"id": "kunde", "text": "Meister informiert: Zeitzone im Einrichtungsassistenten prüfen"},
]

var zone := "Europe/Helsinki"
var zone_neu := "Europe/Helsinki"
var ende_h := 18
var plan_weg := false
var befund_handy := false
var befund_log := false
var befund_plan := false
var befund_zone := false
var test_ok := false


func _init() -> void:
	last_line = "Das Gäste-WLAN geht seit letzter Woche schon um fünf aus. Laut Plan soll es bis sechs laufen. Die Kunden beschweren sich."


func auftrag_id() -> String:
	return "5.53"


func titel() -> String:
	return "Auftrag 5.53: „Gäste-WLAN geht schon um fünf aus statt um sechs“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_553


func ticket_zeilen() -> Array:
	return ZEILEN_553


func ticket_nr() -> String:
	return "#20261225-553"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder betreut den Wartebereich mit Gäste-WLAN.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Firewall > Live-Protokoll (GAST)", live_log], ["Firewall > Regeln > GAST", regel_seite], ["Firewall > Zeitpläne > Geschäftszeiten", plan_seite], ["Firewall > System > Einstellungen > Allgemein", system_seite]]


## Abweichung der Firewall-Uhr von der Ortszeit in Stunden.
func versatz() -> int:
	return 1 if zone == "Europe/Helsinki" else 0


## Hat ein Gast zur Ortszeit `h` (volle Stunde, Werktag) Internet?
func gast_online(h: float) -> bool:
	if plan_weg:
		return true
	var fw := h + versatz()
	return fw >= 7.0 and fw < float(ende_h)


func live_log() -> void:
	Game.add_time(15, "netz")
	if not befund_log:
		befund_log = true
		log_event("Live-Protokoll: Zeitstempel %d h voraus" % versatz())
	var t := "Live-Protokoll · Schnittstelle GAST (Werkstattuhr jetzt: 17:05)\n\n17:59:57  pass  10.30.0.112 -> 142.250.0.10:443  Regel „Gäste ins Internet“ (Zeitplan Geschäftszeiten)\n18:00:03  block 10.30.0.112 -> 142.250.0.10:443  Standardregel (Zeitplan Geschäftszeiten nicht aktiv)\n18:05:01  block 10.30.0.117 -> 151.101.0.81:443  Standardregel (Zeitplan Geschäftszeiten nicht aktiv)"
	if versatz() == 0:
		t = "Live-Protokoll · Schnittstelle GAST (Werkstattuhr: 17:05)\n\n17:04:58  pass  10.30.0.112 -> 142.250.0.10:443  Regel „Gäste ins Internet“ (Zeitplan Geschäftszeiten)\n17:05:02  pass  10.30.0.112 -> 142.250.0.10:443  Regel „Gäste ins Internet“ (Zeitplan Geschäftszeiten)"
	Game.hud.show_dialog("Werkstatt-PC", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Firewall")


func regel_seite() -> void:
	Game.add_time(15, "netz")
	var t := "Regeln > GAST\n\n1  pass  GAST-Netz -> !LAN-Netze  „Gäste ins Internet“  Zeitplan: %s\n2  block GAST-Netz -> any       Standard" % ("–" if plan_weg else "Geschäftszeiten")
	var opts: Array = []
	if not plan_weg:
		opts.append(["Zeitplan von Regel 1 entfernen", _plan_entfernen])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Firewall")


func _plan_entfernen() -> void:
	Game.add_time(10, "netz")
	if not plan_weg:
		plan_weg = true
		test_ok = false
		malus.append([-10, "Zeitplan entfernt: Gäste-WLAN läuft jetzt Tag und Nacht, auch am Wochenende."])
		log_event("Zeitplan von der Gast-Regel entfernt (Falle)")
	regel_seite()


func plan_seite() -> void:
	Game.add_time(15, "netz")
	if not befund_plan:
		befund_plan = true
		log_event("Zeitplan Geschäftszeiten Mo–Fr 07:00–%02d:00" % ende_h)
	var t := "Zeitpläne > Geschäftszeiten\n\nMo–Fr  07:00 – %02d:00\nSa, So  –\n\nZeitpläne gelten nach der Systemzeit der Firewall." % ende_h
	var opts: Array = []
	if ende_h == 18:
		opts.append(["Ende auf 19:00 verschieben", _ende.bind(19)])
	else:
		opts.append(["Ende auf 18:00 zurückstellen", _ende.bind(18)])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Firewall")


func _ende(h: int) -> void:
	Game.add_time(10, "netz")
	ende_h = h
	test_ok = false
	log_event("Zeitplan endet um %02d:00" % h)
	plan_seite()


func system_seite() -> void:
	Game.add_time(15, "netz")
	if not befund_zone:
		befund_zone = true
		log_event("System: Zeitzone %s" % zone)
	var t := "System > Einstellungen > Allgemein\n\nHostname: fw01\nZeitzone: %s\nNTP: 0.pool.ntp.org, 1.pool.ntp.org (synchron, Abweichung 3 ms)\nSystemzeit: %02d:05" % [zone, 17 + versatz()]
	if zone_neu != zone:
		t += "\n\nVorgemerkt: Zeitzone %s – noch nicht angewendet." % zone_neu
	var opts: Array = []
	opts.append(["Zeitzone Europe/Berlin vormerken", _zone.bind("Europe/Berlin")])
	opts.append(["Zeitzone Etc/UTC vormerken", _zone.bind("Etc/UTC")])
	if zone_neu != zone:
		opts.append(["Anwenden", _anwenden])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Firewall")


func _zone(z: String) -> void:
	Game.add_time(10, "netz")
	zone_neu = z
	system_seite()


func _anwenden() -> void:
	Game.add_time(10, "netz")
	zone = zone_neu
	test_ok = false
	log_event("Zeitzone %s angewendet" % zone)
	system_seite()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Gast-Handy im Wartebereich um 17:05 testen", handy_test.bind(17.08)])
	opts.append(["Bis 17:30 warten und erneut testen (Funktionstest)", handy_test.bind(17.5)])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func handy_test(h: float) -> void:
	Game.add_time(60 if h < 17.2 else 300, "sicht")
	if h < 17.2:
		befund_handy = true
	if gast_online(h):
		last_line = "Gast-Handy um %s: WLAN „Gaeste“ verbunden, Webseite lädt." % ("17:05" if h < 17.2 else "17:30")
		if h >= 17.5 and _behoben() and not test_ok:
			test_ok = true
			log_event("Test: Gast-Handy 17:30 online")
	else:
		last_line = "Gast-Handy um %s: WLAN verbunden, aber „Keine Internetverbindung“." % ("17:05" if h < 17.2 else "17:30")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Zeitzone der Firewall)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Helsinki – da hat Jonas im Assistenten wohl eine Zeile verrutscht. Gut, dass es nicht das WLAN war."
	log_event("Meister informiert (Zeitzone)")
	talk_customer()


func _behoben() -> bool:
	return zone == "Europe/Berlin" and ende_h == 18 and not plan_weg


func _ursache_bekannt() -> bool:
	return befund_log and befund_plan and befund_zone


func admin_ziel() -> String:
	if not befund_handy:
		return "Gespräch: Gast-Handy um 17:05 testen"
	if not befund_log:
		return "Firewall: Live-Protokoll GAST"
	if not befund_plan:
		return "Firewall: Zeitplan Geschäftszeiten"
	if zone != "Europe/Berlin":
		return "Firewall: System > Allgemein, Zeitzone Europe/Berlin, Anwenden"
	if not test_ok:
		return "Gespräch: um 17:30 erneut testen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_zone:
		return "Genau eine Stunde zu früh, morgens wie abends. Nach welcher Uhr rechnet die Firewall ihre Zeitpläne?"
	return "Zeitzone der Firewall auf Europe/Berlin stellen und anwenden. Den Zeitplan nicht verschieben."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"ap":
			return false
		"inst":
			return zone == "Europe/Berlin"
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
	var bronze: bool = gast_online(17.5)
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and befund_handy and asked.has("morgens") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Gäste-WLAN läuft bis 18:00"],
		[_behoben(), "Zeitzone korrigiert, Zeitplan unverändert"],
		[test_ok, "Funktionstest: Gast-Handy um 17:30"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Protokollzeit, Zeitplan und Zeitzone belegt"],
		[befund_handy and asked.has("morgens"), "Fehlerbild nachgestellt, Verschiebung am Morgen erfragt"],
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
	var s := "Fragen: was (ab 17:00 kein Internet), seit wann (Firewall neu aufgesetzt), morgens (schon vor sieben = eine Stunde verschoben). AP ist nicht defekt. "
	s += "Gast-Handy um 17:05, Firewall: Live-Protokoll (Zeit eine Stunde voraus, Block außerhalb Zeitplan), Zeitplan Geschäftszeiten (bis 18:00, stimmt), "
	s += "System > Allgemein: Zeitzone Europe/Helsinki -> Europe/Berlin, Anwenden. Test um 17:30, Ticket, Meister informieren."
	return s
