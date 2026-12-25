class_name Fall538
extends FallAdmin
## Auftrag 5.38: „Handscanner im Lager verlieren ständig das WLAN“ – Die drei Access Points im Lager (AP-LAGER-1 bis 3)
## funken nach dem Zurücksetzen auf Werkseinstellungen alle im 2,4-GHz-Band auf Kanal 6 mit 40 MHz Kanalbreite. Die
## Handscanner (nur 2,4 GHz, Ländereinstellung US: Kanäle 1–11) stören sich gegenseitig: hohe Kanalauslastung,
## viele Wiederholungen, Abbrüche beim Gehen durchs Lager.
## Methode: WLAN-Controller über `werkstatt_pc_optionen()` (Übersicht mit Kanal, Breite, Leistung, Auslastung;
## Umgebungsscan), Kanäle 1/6/11 ohne Überlappung, 20 MHz, „Änderungen übernehmen“ (APs starten neu); Test im Gespräch
## (Jonas scannt im Lager). Kanäle getrennt, aber 40 MHz = Bronze (überlappt weiter); Kanal 13 = Scanner finden den AP
## nicht (Ländereinstellung); Sendeleistung Maximum = Falle (mehr Störungen). Fangfrage: neue Scanner kaufen.
## Fehlerbild: netz-wlan-kanal. Koordinaten: Konsole am Werkstatt-PC.
const FRAGEN_538 := [
	{"id": "was", "frage": "Was passiert genau?",
		"antwort": "Jonas läuft mit dem Scanner durchs Lager und alle paar Meter steht „Verbindung verloren“. Dann muss er warten, bis er wieder drin ist.",
		"notiz": "Abbrüche beim Gehen, überall im Lager."},
	{"id": "seit", "frage": "Seit wann? Wurde am WLAN etwas gemacht?",
		"antwort": "Seit dem Stromausfall letzte Woche. Danach hat Jonas die Access Points zurückgesetzt, weil einer nicht mehr wollte.",
		"notiz": "APs auf Werkseinstellungen zurückgesetzt."},
	{"id": "scanner", "frage": "Was sind das für Scanner?",
		"antwort": "Die alten Kronwerk HS-20. Die können nur das normale WLAN, kein 5 GHz. Die kamen damals aus Amerika.",
		"notiz": "Nur 2,4 GHz, US-Ländereinstellung: Kanäle 1–11."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Die Scanner sind zu alt – wir kaufen neue.",
		"antwort": "Zwölf Stück? Bis zum Stromausfall liefen die doch einwandfrei!",
		"notiz": "Falle: lief vorher, also Konfiguration."},
]

const ZEILEN_538 := [
	{"id": "fa", "text": "Auftrag: Handscanner im Lager verlieren das WLAN"},
	{"id": "befund", "text": "Befund: alle drei Lager-APs nach Werksreset auf Kanal 6 mit 40 MHz, Kanalauslastung 78 %, Scanner nur 2,4 GHz (Kanäle 1–11)"},
	{"id": "neu", "text": "Neue Handscanner bestellt"},
	{"id": "inst", "text": "AP-LAGER-1/2/3 auf Kanal 1/6/11 mit 20 MHz gestellt und übernommen"},
	{"id": "test1", "text": "Test: Rundgang durchs Lager ohne Verbindungsabbruch"},
	{"id": "kunde", "text": "Meister informiert: nach einem Werksreset die AP-Einstellungen wiederherstellen"},
]

const APS := ["AP-LAGER-1", "AP-LAGER-2", "AP-LAGER-3"]

var kanal: Array = [6, 6, 6]
var breite := 40
var leistung := "Hoch"
var kanal_neu: Array = [6, 6, 6]
var breite_neu := 40
var leistung_neu := "Hoch"
var offen := false
var befund_uebersicht := false
var befund_scan := false
var test_ok := false


func _init() -> void:
	last_line = "Die Handscanner im Lager fliegen dauernd aus dem WLAN. Jonas hat schon alles neu gestartet. Schaust du an den Access Points?"


func auftrag_id() -> String:
	return "5.38"


func titel() -> String:
	return "Auftrag 5.38: „Handscanner im Lager verlieren ständig das WLAN“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_538


func ticket_zeilen() -> Array:
	return ZEILEN_538


func ticket_nr() -> String:
	return "#20261225-538"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder braucht das Lager für die Inventur.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["WLAN-Controller: Access Points", controller], ["WLAN-Controller: Umgebung scannen", umgebung]]


## Gegenseitige Störung: gleiche oder überlappende Kanäle (Abstand < 5 bei 20 MHz, bei 40 MHz immer).
func _stoerung() -> int:
	if breite == 40:
		return 2 if kanal[0] != kanal[1] or kanal[1] != kanal[2] else 3
	var n := 0
	for i in 3:
		for j in range(i + 1, 3):
			if abs(int(kanal[i]) - int(kanal[j])) < 5:
				n += 1
	return n


func _auslastung(i: int) -> int:
	var basis: int = [22, 25, 20][i]
	if breite == 40:
		basis += 30 if _stoerung() == 3 else 18
	elif _stoerung() > 0:
		basis += 20
	if leistung == "Maximum":
		basis += 12
	return mini(basis + (25 if _stoerung() == 3 else 0), 95)


## Erreicht der Scanner (US: Kanäle 1–11) jeden AP?
func scanner_sieht_alle() -> bool:
	for k in kanal:
		if int(k) > 11:
			return false
	return true


func _stabil() -> bool:
	return scanner_sieht_alle() and _stoerung() == 0 and leistung != "Maximum"


func controller() -> void:
	Game.add_time(30, "netz")
	if kanal == [6, 6, 6] and breite == 40 and not befund_uebersicht:
		befund_uebersicht = true
		log_event("WLAN-Controller: alle APs Kanal 6, 40 MHz, hohe Auslastung")
	var t := "WLAN-Controller · Access Points (2,4 GHz)\n\nAP           Kanal  Breite  Leistung  Clients  Auslastung  Wiederh.\n"
	for i in 3:
		var a := _auslastung(i)
		t += "%-12s %5d  %3d MHz  %-8s  %5d  %8d %%  %6d %%\n" % [APS[i], kanal[i], breite, leistung, [5, 4, 3][i], a, maxi(a - 44, 2)]
	if offen:
		t += "\nVorgemerkt: Kanäle %d/%d/%d, %d MHz, Leistung %s – noch nicht übernommen." % [kanal_neu[0], kanal_neu[1], kanal_neu[2], breite_neu, leistung_neu]
	var opts: Array = []
	for i in 3:
		for k in [1, 6, 11, 13]:
			if int(kanal_neu[i]) != k and (k != 13 or i == 2):
				opts.append(["%s: Kanal %d" % [APS[i], k], _kanal.bind(i, k)])
	opts.append(["Alle: Kanalbreite %d MHz" % (20 if breite_neu == 40 else 40), _breite])
	if leistung_neu != "Maximum":
		opts.append(["Alle: Sendeleistung Maximum", _leistung.bind("Maximum")])
	else:
		opts.append(["Alle: Sendeleistung Hoch", _leistung.bind("Hoch")])
	if offen:
		opts.append(["Änderungen übernehmen (APs starten neu)", _uebernehmen])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "WLAN-Controller")


func umgebung() -> void:
	Game.add_time(45, "netz")
	if not befund_scan:
		befund_scan = true
		log_event("Umgebungsscan: eigene APs auf denselben Kanälen")
	var t := "WLAN-Controller · Umgebungsscan (gemessen von AP-LAGER-2)\n\nSSID              Kanal  Signal\n"
	for i in [0, 2]:
		t += "Lager (%s) %4d  %d dBm\n" % [APS[i], kanal[i], [-58, -61][i / 2]]
	t += "Baeckerei-Gast        1  -79 dBm\nKfz-Mueller-Buero     11  -83 dBm\n\nHinweis: Im 2,4-GHz-Band überlappen sich nur 1, 6 und 11 nicht (bei 20 MHz)."
	Game.hud.show_dialog("Werkstatt-PC", t, [["Access Points", controller], ["Schließen", func(): Game.hud.close_dialog()]], "", "WLAN-Controller")


func _kanal(i: int, k: int) -> void:
	Game.add_time(10, "netz")
	kanal_neu[i] = k
	offen = true
	controller()


func _breite() -> void:
	Game.add_time(10, "netz")
	breite_neu = 20 if breite_neu == 40 else 40
	offen = true
	controller()


func _leistung(l: String) -> void:
	Game.add_time(10, "netz")
	leistung_neu = l
	offen = true
	if l == "Maximum":
		malus.append([-5, "Sendeleistung auf Maximum – mehr Störungen statt weniger."])
		log_event("Sendeleistung Maximum (Falle)")
	controller()


func _uebernehmen() -> void:
	Game.add_time(90, "netz")
	kanal = kanal_neu.duplicate()
	breite = breite_neu
	leistung = leistung_neu
	offen = false
	test_ok = false
	log_event("WLAN: Kanäle %d/%d/%d, %d MHz, %s übernommen" % [kanal[0], kanal[1], kanal[2], breite, leistung])
	controller()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Jonas mit dem Scanner einmal durchs ganze Lager gehen lassen", rundgang])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func rundgang() -> void:
	Game.add_time(120, "netz")
	if not scanner_sieht_alle():
		last_line = "Jonas: „Hinten rechts findet der Scanner gar kein WLAN mehr. Vorne geht es.“"
	elif _stabil():
		last_line = "Jonas: „Einmal komplett durch, 40 Artikel gescannt, kein einziger Abbruch.“"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Rundgang: keine Abbrüche")
	elif _stoerung() >= 3:
		last_line = "Jonas: „Sieben Abbrüche auf einer Runde. Wie vorher.“"
	else:
		last_line = "Jonas: „Besser – nur noch zweimal kurz weg, beim Wechsel zwischen den Regalen.“"
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (AP-Einstellungen nach Werksreset)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also nicht einfach zurücksetzen und gut. Ich lass mir die Einstellungen ausdrucken und häng sie in den Serverschrank."
	log_event("Meister informiert (Werksreset)")
	talk_customer()


func _behoben() -> bool:
	return _stabil() and breite == 20


func _ursache_bekannt() -> bool:
	return befund_uebersicht and befund_scan and asked.has("seit")


func admin_ziel() -> String:
	if not befund_uebersicht:
		return "Stehpult: WLAN-Controller, Access Points"
	if not _behoben():
		return "Controller: Kanäle 1/6/11, 20 MHz, übernehmen"
	if not test_ok:
		return "Gespräch: Jonas durchs Lager gehen lassen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_uebersicht:
		return "Drei Access Points, die sich gegenseitig hören: Auf welchen Kanälen funken sie?"
	return "Im 2,4-GHz-Band überlappen sich nur 1, 6 und 11 nicht – und nur bei 20 MHz. Die Scanner kennen keine Kanäle über 11."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return _behoben() and kanal.has(1) and kanal.has(6) and kanal.has(11)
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
	var bronze: bool = scanner_sieht_alle() and kanal[0] != kanal[1] and kanal[1] != kanal[2] and kanal[0] != kanal[2]
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("scanner") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "APs funken auf getrennten Kanälen"],
		[_behoben(), "Kanäle ohne Überlappung, 20 MHz, Scanner erreichen alle APs"],
		[test_ok, "Funktionstest: Rundgang ohne Abbruch"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Kanalbelegung und Umgebung belegt, Werksreset erfragt"],
		[asked.has("scanner"), "Scanner-Fähigkeiten geklärt (2,4 GHz, Kanäle 1–11)"],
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
	var s := "Fragen: was passiert (Abbrüche beim Gehen), seit wann (Werksreset der APs), welche Scanner (nur 2,4 GHz, US). Keine neuen Scanner. "
	s += "WLAN-Controller: alle drei APs Kanal 6, 40 MHz, Auslastung um 78 %; Umgebungsscan. Kanäle 1/6/11, 20 MHz, Sendeleistung nicht erhöhen, übernehmen. "
	s += "Rundgang mit Jonas. Ticket, Meister informieren."
	return s
