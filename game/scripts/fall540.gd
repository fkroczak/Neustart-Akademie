class_name Fall540
extends FallAdmin
## Auftrag 5.40: „Lager-PC verliert alle paar Minuten das Netz – seit er in der hinteren Ecke steht“ – Der Lager-PC 2
## hängt seit dem Umzug an Dose L-7 (Kern-Switch Gi0/12). Die Strecke vom Werkstatt-Verteiler bis in die hintere Lagerecke
## ist 124 m lang, also über den 100 m, die Ethernet über Kupfer erlaubt. Bei 1 Gbit/s häufen sich CRC-Fehler, der Link
## geht ständig auf und ab.
## Methode: Switch-Konsole über den Werkstatt-PC: `show logging` (LINK-3-UPDOWN Gi0/12), `show interfaces Gi0/12`
## (CRC-Fehler), Kabeltest `test cable-diagnostics tdr interface Gi0/12` (alle Paare Normal, Länge 124 m). Lösung im
## Gespräch: Lager-PC an Dose L-4 (Lager-Switch, 22 m) umstecken; Gi0/12 abschalten und beschriften, write memory;
## Dauerping im Gespräch. Notlösung `speed 100` = Bronze; Patchkabel tauschen hilft nicht. Fangfrage: Netzwerkkarte
## tauschen. Fehlerbild: net-strecke-zu-lang.
## Koordinaten: Werkstatt-PC auf Werkbank 2 (Konsole), Lager-PC im Gespräch.
const FRAGEN_540 := [
	{"id": "was", "frage": "Was merken die Kollegen im Lager genau?",
		"antwort": "Die Warenwirtschaft hängt alle paar Minuten, dann kommt „Verbindung zum Server verloren“. Nach ein paar Sekunden geht es wieder.",
		"notiz": "Kurze Abbrüche alle paar Minuten."},
	{"id": "seit", "frage": "Seit wann? Hat sich etwas geändert?",
		"antwort": "Seit Montag. Da haben wir den PC von vorne in die hintere Ecke gestellt, an die neue Dose L-7. Die hat der Elektriker im Sommer gelegt.",
		"notiz": "Seit Umzug an L-7 (neue Strecke)."},
	{"id": "dosen", "frage": "Gibt es in der Nähe noch andere Dosen?",
		"antwort": "Am Regal daneben sind L-3 und L-4, die hängen am kleinen Lager-Switch. L-4 ist frei.",
		"notiz": "L-4 frei, am Lager-Switch."},
	# Fangfrage
	{"id": "nic", "falle": true, "frage": "Die Netzwerkkarte im Lager-PC ist wohl hinüber. Ich baue eine neue ein.",
		"antwort": "Vorne lief der PC doch monatelang ohne Probleme. Komisch, dass die Karte genau beim Umzug kaputtgeht.",
		"notiz": "Falle: Karte lief vorher einwandfrei."},
]

const ZEILEN_540 := [
	{"id": "fa", "text": "Auftrag: Lager-PC 2 an Dose L-7 verliert alle paar Minuten die Verbindung"},
	{"id": "befund", "text": "Befund: Gi0/12 Link-Wechsel und CRC-Fehler, Kabeltest: Strecke L-7 124 m (über 100 m)"},
	{"id": "nic", "text": "Netzwerkkarte des Lager-PCs getauscht"},
	{"id": "inst", "text": "Lager-PC an Dose L-4 (Lager-Switch) umgesteckt, Gi0/12 abgeschaltet und beschriftet, gespeichert"},
	{"id": "test1", "text": "Test: Dauerping vom Lager-PC auf fs01 ohne Aussetzer"},
	{"id": "kunde", "text": "Meister informiert: L-7 nicht nutzen, Strecke zu lang (Elektriker / Glasfaser)"},
]

var umgesteckt := false
var speed100 := false
var port_aus := false
var beschrieben := false
var gespeichert := false
var patch_neu := false
var befund_log := false
var befund_crc := false
var befund_tdr := false
var tdr_gelaufen := false
var test_ok := false


func _init() -> void:
	last_line = "Der Lager-PC 2 fliegt ständig aus dem Netz, seit wir ihn nach hinten gestellt haben. Die Jungs fluchen schon. Schau mal, was da los ist."


func auftrag_id() -> String:
	return "5.40"


func titel() -> String:
	return "Auftrag 5.40: „Lager-PC verliert alle paar Minuten das Netz – seit er in der hinteren Ecke steht“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_540


func ticket_zeilen() -> Array:
	return ZEILEN_540


func ticket_nr() -> String:
	return "#20261225-540"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder kümmert sich auch um das Ersatzteillager hinter der Werkstatt.", "farbe": Color(0.25, 0.35, 0.3)}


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


## Läuft der Lager-PC (noch) über die zu lange Strecke?
func strecke_lang() -> bool:
	return not umgesteckt


func stabil() -> bool:
	return umgesteckt or speed100


func switch_konsole() -> void:
	Game.add_time(15, "netz")
	var st := "disabled    " if port_aus else ("connected   " if not umgesteckt else "notconnect  ")
	var t := "NetLine 24G · Konsole\n\nNetLine# show interfaces status\nPort    Name              Status       Vlan  Speed\nGi0/5   WB2-Werkstatt-PC  connected    20    a-1000\nGi0/12  %s  %s 20    %s\nGi0/22  Lager-Switch      connected    trunk a-1000\n" % [("frei-L7-124m      " if beschrieben else "Lager-L7          "), st, "100   " if speed100 else "a-1000"]
	if gespeichert != (port_aus or speed100 or beschrieben) and (port_aus or speed100 or beschrieben):
		t += "\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show logging", _logging])
	opts.append(["show interfaces Gi0/12", _interfaces])
	opts.append(["test cable-diagnostics tdr interface Gi0/12", _tdr])
	if tdr_gelaufen:
		opts.append(["show cable-diagnostics tdr interface Gi0/12", _tdr_zeigen])
	if not speed100 and not port_aus:
		opts.append(["interface Gi0/12: speed 100", _speed])
	if not port_aus:
		opts.append(["interface Gi0/12: shutdown", _port_aus])
	if not beschrieben:
		opts.append(["interface Gi0/12: description frei-L7-124m", _beschreiben])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Switch-Konsole")


func _zurueck(t: String) -> void:
	Game.hud.show_dialog("Werkstatt-PC", t, [["Zurück", switch_konsole]], "", "Switch-Konsole")


func _logging() -> void:
	Game.add_time(10, "netz")
	var t := "NetLine# show logging\n\n"
	if strecke_lang() and not speed100 and not port_aus:
		t += "Dec 25 09:12:44: %LINK-3-UPDOWN: Interface Gi0/12, changed state to down\nDec 25 09:12:47: %LINK-3-UPDOWN: Interface Gi0/12, changed state to up\nDec 25 09:16:02: %LINK-3-UPDOWN: Interface Gi0/12, changed state to down\nDec 25 09:16:05: %LINK-3-UPDOWN: Interface Gi0/12, changed state to up\nDec 25 09:21:31: %LINK-3-UPDOWN: Interface Gi0/12, changed state to down\nDec 25 09:21:34: %LINK-3-UPDOWN: Interface Gi0/12, changed state to up"
		if not befund_log:
			befund_log = true
			log_event("show logging: Gi0/12 Link down/up")
	else:
		t += "Dec 25 09:24:10: %LINK-3-UPDOWN: Interface Gi0/12, changed state to %s\n(seitdem keine Link-Wechsel)" % ("administratively down" if port_aus else "up")
	_zurueck(t)


func _interfaces() -> void:
	Game.add_time(10, "netz")
	var t := "NetLine# show interfaces Gi0/12\n\nGigabitEthernet0/12 is %s\n" % ("administratively down" if port_aus else ("down" if umgesteckt else "up"))
	if not port_aus and not umgesteckt:
		t += "  %s, media type is 10/100/1000BaseTX\n  5 minute input rate 412000 bits/sec\n" % ("Full-duplex, 100Mb/s" if speed100 else "Full-duplex, 1000Mb/s")
	t += "  18432 input errors, 18210 CRC, 0 frame, 0 overrun\n  0 output errors, 0 collisions, 214 interface resets"
	if not befund_crc:
		befund_crc = true
		log_event("show interfaces Gi0/12: CRC-Fehler")
	_zurueck(t)


func _tdr() -> void:
	Game.add_time(20, "netz")
	tdr_gelaufen = true
	_zurueck("NetLine# test cable-diagnostics tdr interface Gi0/12\nTDR test started on interface Gi0/12\nA TDR test can take a few seconds to run on an interface\nUse 'show cable-diagnostics tdr' to read the TDR results.")


func _tdr_zeigen() -> void:
	Game.add_time(10, "netz")
	var t := "NetLine# show cable-diagnostics tdr interface Gi0/12\n\nInterface Speed Local pair Pair length        Remote pair Pair status\n--------- ----- ---------- ------------------ ----------- -----------\n"
	if umgesteckt:
		t += "Gi0/12    auto  Pair A     124  +/- 3  meters N/A         Open\n                Pair B     124  +/- 3  meters N/A         Open\n                Pair C     123  +/- 3  meters N/A         Open\n                Pair D     124  +/- 3  meters N/A         Open"
	else:
		t += "Gi0/12    1000M Pair A     124  +/- 3  meters Pair A      Normal\n                Pair B     124  +/- 3  meters Pair B      Normal\n                Pair C     123  +/- 3  meters Pair C      Normal\n                Pair D     124  +/- 3  meters Pair D      Normal"
	if not befund_tdr:
		befund_tdr = true
		log_event("TDR: Strecke 124 m")
	_zurueck(t)


func _speed() -> void:
	Game.add_time(10, "netz")
	speed100 = true
	test_ok = false
	log_event("Gi0/12 speed 100 (Notlösung)")
	switch_konsole()


func _port_aus() -> void:
	Game.add_time(10, "netz")
	port_aus = true
	test_ok = false
	log_event("Gi0/12 shutdown")
	switch_konsole()


func _beschreiben() -> void:
	Game.add_time(10, "netz")
	beschrieben = true
	log_event("Gi0/12 beschriftet")
	switch_konsole()


func _speichern() -> void:
	Game.add_time(10, "netz")
	gespeichert = port_aus or speed100 or beschrieben
	log_event("Switch: write memory")
	switch_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Im Lager: Dauerping vom Lager-PC auf fs01 drei Minuten beobachten", dauerping])
	if not umgesteckt:
		if not patch_neu:
			opts.append(["Im Lager: Patchkabel an L-7 gegen ein neues tauschen", patch_tauschen])
		opts.append(["Im Lager: Lager-PC an Dose L-4 (Lager-Switch) umstecken", umstecken])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func dauerping() -> void:
	Game.add_time(180, "netz")
	if port_aus and not umgesteckt:
		last_line = "ping fs01 -t: Zielnetz nicht erreichbar – der PC hat gar keinen Link mehr."
	elif stabil():
		last_line = "ping fs01 -t: 180 gesendet, 180 empfangen, 0 %% Verlust, Zeit < 1 ms. Die Warenwirtschaft läuft durch."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Dauerping ohne Aussetzer")
	else:
		last_line = "ping fs01 -t: 180 gesendet, 172 empfangen, 4 %% Verlust – drei Aussetzer mit „Allgemeiner Fehler“."
	last_line = last_line.replace("%%", "%")
	talk_customer()


func patch_tauschen() -> void:
	Game.add_time(120, "schrauben")
	patch_neu = true
	last_line = "Neues Patchkabel an L-7 gesteckt. Zwei Minuten später: „Verbindung zum Server verloren“ – wie vorher."
	log_event("Patchkabel L-7 getauscht (ohne Wirkung)")
	talk_customer()


func umstecken() -> void:
	Game.add_time(90, "schrauben")
	umgesteckt = true
	test_ok = false
	last_line = "Lager-PC hängt jetzt an L-4 (Lager-Switch, 22 m). Link sofort da, 1 Gbit/s."
	log_event("Lager-PC an L-4 umgesteckt")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (L-7 zu lang, nicht nutzen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "124 Meter – da hat der Elektriker nicht nachgemessen. Ich klebe „nicht benutzen“ an L-7 und frag nach Glasfaser."
	log_event("Meister informiert (Strecke zu lang)")
	talk_customer()


func _behoben() -> bool:
	return umgesteckt


func _ursache_bekannt() -> bool:
	return befund_tdr and (befund_crc or befund_log)


func admin_ziel() -> String:
	if not befund_log and not befund_crc:
		return "Werkstatt-PC, Switch-Konsole: show logging / show interfaces Gi0/12"
	if not befund_tdr:
		return "Switch-Konsole: test cable-diagnostics tdr interface Gi0/12, dann show cable-diagnostics tdr"
	if not umgesteckt:
		return "Gespräch: Lager-PC an eine kürzere Strecke (L-4, Lager-Switch) umstecken"
	if not port_aus or not gespeichert:
		return "Switch-Konsole: Gi0/12 shutdown, description, write memory"
	if not test_ok:
		return "Gespräch: Dauerping im Lager"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_tdr:
		return "Vorne lief alles, an der neuen Dose nicht. Der Switch kann die Länge einer Strecke messen (Kabeltest)."
	return "Kupfer-Ethernet erlaubt 100 m. Über eine kürzere Strecke anschließen und den Port der langen Strecke stilllegen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"nic":
			return false
		"inst":
			return _behoben() and port_aus and gespeichert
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
	var bronze: bool = stabil()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and port_aus and beschrieben and gespeichert and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Lager-PC bleibt im Netz"],
		[_behoben(), "Über die kurze Strecke angeschlossen (1 Gbit/s)"],
		[test_ok, "Funktionstest: Dauerping ohne Aussetzer"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Link-Wechsel, CRC-Fehler und 124 m per Kabeltest belegt"],
		[port_aus and beschrieben and gespeichert, "Gi0/12 abgeschaltet, beschriftet und gespeichert"],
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
	var s := "Fragen: was (kurze Abbrüche), seit wann (Umzug an L-7), andere Dosen (L-4 frei am Lager-Switch). Keine neue Netzwerkkarte. "
	s += "Switch-Konsole: show logging (LINK-3-UPDOWN Gi0/12), show interfaces Gi0/12 (CRC), test cable-diagnostics tdr interface Gi0/12 und show cable-diagnostics tdr (124 m). "
	s += "Lager-PC an L-4 umstecken, Gi0/12 shutdown und description, write memory. speed 100 nur als Notlösung. Dauerping, Ticket, Meister informieren."
	return s
