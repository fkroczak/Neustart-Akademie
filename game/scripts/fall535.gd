class_name Fall535
extends FallAdmin
## Auftrag 5.35: „Switch-Protokoll zeigt das Jahr 1993“ – Meister Schröder will im Switch-Protokoll nachsehen, wann
## gestern ein Port abgeschaltet wurde, und mit den Aufnahmen der Hofkamera vergleichen. Die Einträge tragen aber
## Zeitstempel aus dem März 1993: Der Switch hat keine Uhrenbatterie, nach jedem Neustart beginnt seine Uhr bei
## 1.3.1993, und ein NTP-Server ist nicht eingetragen.
## Methode: Switch-Konsole am Stehpult (`werkstatt_pc_optionen()`): `show clock` (Stern = Zeit nicht verlässlich),
## `show ntp status` (unsynchronized), `ntp server 10.20.0.1` (Firewall), `clock timezone CET 1 0`,
## `clock summer-time CEST recurring last Sun Mar 2:00 last Sun Oct 3:00`, `write memory`; nach `NTP_SEK`
## Spielzeit synchronisiert. `clock set` von Hand = Bronze (nach dem nächsten Neustart wieder 1993),
## Firmware-Update = Fangfrage. Fehlerbild: netz-switch-ntp.
## Koordinaten: Switch im Serverschrank, Konsole am Stehpult.

const NTP_SEK := 300.0

const FRAGEN_535 := [
	{"id": "wofuer", "frage": "Wofür brauchst du die Uhrzeit im Protokoll?",
		"antwort": "Gestern ist Port 7 abgeschaltet worden, Port Security. Ich will sehen, wer da um die Zeit am Lagerplatz war – die Hofkamera hat ja Uhrzeit.",
		"notiz": "Protokoll soll mit Kameraaufnahmen abgeglichen werden: Zeit muss stimmen."},
	{"id": "seit", "frage": "War die Zeit früher richtig?",
		"antwort": "Keine Ahnung, angeschaut hat das nie jemand. Der Switch ist letzte Woche nach dem Stromausfall neu gestartet.",
		"notiz": "Neustart nach Stromausfall – Uhr ohne Batterie?"},
	{"id": "andere", "frage": "Haben die anderen Geräte die richtige Zeit?",
		"antwort": "Die Firewall schon, die holt sich die Zeit aus dem Internet. Die PCs auch.",
		"notiz": "Firewall hat korrekte Zeit (NTP) – kann als Zeitquelle dienen."},
	# Fangfrage
	{"id": "firmware", "falle": true, "frage": "Ich spiele erst mal eine neue Firmware auf.",
		"antwort": "Dafür muss der Switch neu starten, dann steht die Werkstatt. Wegen einer Uhrzeit?",
		"notiz": "Falle: Firmware-Update ohne Diagnose."},
]

const ZEILEN_535 := [
	{"id": "fa", "text": "Auftrag: Zeitstempel im Switch-Protokoll falsch (März 1993)"},
	{"id": "befund", "text": "Befund: Switch ohne Uhrenbatterie und ohne NTP-Server, Uhr startet nach jedem Neustart bei 1.3.1993"},
	{"id": "firmware", "text": "Firmware des Switches aktualisiert"},
	{"id": "inst", "text": "NTP-Server 10.20.0.1, Zeitzone CET mit Sommerzeit eingetragen, write memory"},
	{"id": "test1", "text": "Test: show ntp status synchronisiert, neue Protokolleinträge mit richtiger Zeit"},
	{"id": "kunde", "text": "Meister informiert: alte Einträge bleiben falsch datiert, neue stimmen"},
]

var ntp := false
var ntp_gespeichert := false
var ntp_seit := -1.0
var zone := false
var zone_gespeichert := false
var sommer := false
var sommer_gespeichert := false
var hand := false
var befund_clock := false
var befund_ntp := false
var test_ok := false


func _init() -> void:
	last_line = "Im Switch-Protokoll steht bei allem März 1993. Ich brauch aber die echte Uhrzeit von gestern. Kriegst du das hin?"


func auftrag_id() -> String:
	return "5.35"


func titel() -> String:
	return "Auftrag 5.35: „Switch-Protokoll zeigt das Jahr 1993“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_535


func ticket_zeilen() -> Array:
	return ZEILEN_535


func ticket_nr() -> String:
	return "#20261224-535"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder will einem abgeschalteten Port auf den Grund gehen.", "farbe": Color(0.25, 0.35, 0.3)}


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


## Synchron mit der Firewall (laufende Konfiguration)?
func synchron() -> bool:
	return ntp and ntp_seit >= 0.0 and game_time - ntp_seit >= NTP_SEK


func _ungespeichert() -> bool:
	return ntp != ntp_gespeichert or zone != zone_gespeichert or sommer != sommer_gespeichert


func _behoben() -> bool:
	return ntp and zone and not _ungespeichert()


func _datum_en() -> String:
	var d := Time.get_date_dict_from_system()
	var tage := ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
	var monate := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
	return "%s %s %d %d" % [tage[int(d["weekday"])], monate[int(d["month"]) - 1], int(d["day"]), int(d["year"])]


func _uhr_text() -> String:
	var now := int(START_CLOCK + game_time)
	if synchron():
		if not zone:
			now -= 3600
		return "%02d:%02d:%02d.112 %s %s" % [now / 3600, (now / 60) % 60, now % 60, "CET" if zone else "UTC", _datum_en()]
	if hand:
		return "%02d:%02d:%02d.004 UTC %s" % [now / 3600, (now / 60) % 60, now % 60, _datum_en()]
	now -= 3600 + 1140
	return "*%02d:%02d:%02d.331 UTC Sun Mar 7 1993" % [now / 3600, (now / 60) % 60, now % 60]


func switch_konsole() -> void:
	Game.add_time(15, "netz")
	var t := "NetLine 24G · Konsole 115200 Baud\n\nNetLine# show running-config | include clock|ntp"
	var zeilen: Array = []
	if zone:
		zeilen.append("clock timezone CET 1 0")
	if sommer:
		zeilen.append("clock summer-time CEST recurring last Sun Mar 2:00 last Sun Oct 3:00")
	if ntp:
		zeilen.append("ntp server 10.20.0.1")
	t += "\n" + ("\n".join(zeilen) if not zeilen.is_empty() else "(keine Einträge)")
	if _ungespeichert():
		t += "\n\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show clock", _clock])
	opts.append(["show ntp status", _ntp_status])
	opts.append(["show logging", _logging])
	if not ntp:
		opts.append(["ntp server 10.20.0.1", _ntp_setzen])
	if not zone:
		opts.append(["clock timezone CET 1 0", _zone_setzen])
	if not sommer:
		opts.append(["clock summer-time CEST recurring last Sun Mar 2:00 last Sun Oct 3:00", _sommer_setzen])
	if not hand and not synchron():
		opts.append(["clock set (Uhrzeit und Datum von Hand)", _hand_setzen])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Switch-Konsole", t, opts, "", "Werkstatt-PC")


func _clock() -> void:
	Game.add_time(10, "netz")
	var t := "NetLine# show clock\n" + _uhr_text()
	if not synchron() and not hand:
		t += "\n\n(Der Stern bedeutet: Uhrzeit nicht verlässlich, nicht synchronisiert.)"
		if not befund_clock:
			befund_clock = true
			log_event("show clock: Sun Mar 7 1993, nicht synchronisiert")
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _ntp_status() -> void:
	Game.add_time(10, "netz")
	var t := "NetLine# show ntp status\n"
	if synchron():
		t += "Clock is synchronized, stratum 3, reference is 10.20.0.1\nnominal freq is 250.0000 Hz, actual freq is 250.0002 Hz\nreference time is EBA1C2F4.1A2B3C4D (%s)\nclock offset is 0.4180 msec, root delay is 1.22 msec" % _uhr_text()
		if _behoben() and not test_ok:
			test_ok = true
			log_event("show ntp status: synchronisiert mit 10.20.0.1")
	elif ntp:
		t += "Clock is unsynchronized, stratum 16, no reference clock\n(NTP-Server 10.20.0.1 eingetragen, Abgleich läuft – das dauert ein paar Minuten)"
	else:
		t += "%NTP is not enabled."
		if not befund_ntp:
			befund_ntp = true
			log_event("show ntp status: NTP nicht aktiviert")
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _logging() -> void:
	Game.add_time(20, "netz")
	var t := "NetLine# show logging | include PSECURE|LINK\n"
	t += "*Mar  6 16:02:11: %PORT_SECURITY-2-PSECURE_VIOLATION: Security violation occurred, caused by MAC address 3c52.a1f0.7d21 on port Gi0/7\n"
	t += "*Mar  6 16:02:11: %PM-4-ERR_DISABLE: psecure-violation error detected on Gi0/7, putting Gi0/7 in err-disable state"
	if synchron():
		t += "\n%s: %%SYS-6-CLOCKUPDATE: System clock has been updated via NTP" % _uhr_text().substr(0, 8)
	elif hand:
		t += "\n09:20:00: %SYS-6-CLOCKUPDATE: System clock has been updated from console"
	t += "\n\n(Die alten Einträge behalten ihren Zeitstempel. Vom Stromausfall bis gestern sind gut 5 Tage vergangen.)"
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _ntp_setzen() -> void:
	Game.add_time(30, "netz")
	ntp = true
	ntp_seit = game_time
	test_ok = false
	log_event("Switch: ntp server 10.20.0.1")
	switch_konsole()


func _zone_setzen() -> void:
	Game.add_time(20, "netz")
	zone = true
	test_ok = false
	log_event("Switch: clock timezone CET 1 0")
	switch_konsole()


func _sommer_setzen() -> void:
	Game.add_time(30, "netz")
	sommer = true
	log_event("Switch: clock summer-time CEST recurring")
	switch_konsole()


func _hand_setzen() -> void:
	Game.add_time(20, "netz")
	hand = true
	log_event("Switch: clock set von Hand (geht beim nächsten Neustart verloren)")
	switch_konsole()


func _speichern() -> void:
	Game.add_time(15, "netz")
	ntp_gespeichert = ntp
	zone_gespeichert = zone
	sommer_gespeichert = sommer
	log_event("Switch: write memory")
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
	return "Meister informieren (alte Einträge falsch datiert, neue stimmen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Die alten Einträge muss ich also umrechnen – Stromausfall plus fünf Tage. Aber ab jetzt passt es auch nach dem nächsten Stromausfall. Gut."
	log_event("Meister informiert (alte Zeitstempel, NTP)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_clock and befund_ntp and asked.has("seit")


func admin_ziel() -> String:
	if not befund_clock:
		return "Stehpult, Switch-Konsole: show clock"
	if not befund_ntp:
		return "Switch: show ntp status"
	if not ntp:
		return "Switch: ntp server 10.20.0.1 (Firewall als Zeitquelle)"
	if not zone:
		return "Switch: clock timezone CET 1 0"
	if _ungespeichert():
		return "Switch: write memory"
	if not test_ok:
		return "Switch: show ntp status (Abgleich dauert ein paar Minuten, [Z] Zeitraffer)"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_ntp:
		return "Der Switch hat keine Uhrenbatterie. Ohne Zeitquelle fängt er nach jedem Neustart von vorn an – hat er eine?"
	return "Die Firewall hat die richtige Zeit: als NTP-Server eintragen, Zeitzone und Sommerzeit setzen, speichern. Von Hand stellen hält nur bis zum nächsten Neustart."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_clock and befund_ntp
		"firmware":
			return false
		"inst":
			return _behoben() and sommer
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
	var bronze: bool = hand or synchron()
	var silver: bool = _behoben() and sommer and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("wofuer") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Switch zeigt die aktuelle Uhrzeit"],
		[_behoben() and sommer, "NTP-Server, Zeitzone und Sommerzeit eingetragen und gespeichert"],
		[test_ok, "Funktionstest: show ntp status synchronisiert"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Uhr und fehlendes NTP belegt, Neustart als Auslöser erfragt"],
		[asked.has("wofuer") and informed, "Zweck erfragt, Meister zu den alten Einträgen informiert"],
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
	var s := "Fragen: wofür die Zeit (Abgleich mit der Hofkamera), seit wann (Neustart nach Stromausfall), andere Geräte (Firewall hat NTP). Keine Firmware. "
	s += "Switch-Konsole: show clock – Stern und 1993; show ntp status – NTP aus. ntp server 10.20.0.1, clock timezone CET 1 0, clock summer-time CEST recurring, write memory. "
	s += "Nach ein paar Minuten show ntp status: synchronisiert. clock set von Hand hält nur bis zum nächsten Neustart. Ticket, Meister informieren: alte Einträge bleiben 1993."
	return s
