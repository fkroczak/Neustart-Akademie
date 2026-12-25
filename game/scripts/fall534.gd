class_name Fall534
extends FallAdmin
## Auftrag 5.34: „Monitoring zeigt den Switch als ausgefallen“ – Gestern wurde der Monitoring-Server neu aufgesetzt
## (mon02, 10.20.0.15 statt mon01, 10.20.0.14). Seitdem steht der Werkstatt-Switch im Monitoring auf „ausgefallen“,
## obwohl Ping grün ist: Die SNMP-Community des Switches ist per Zugriffsliste 10 auf die alte Adresse beschränkt.
## Methode: Monitoring-Seite und Switch-Konsole am Stehpult (`werkstatt_pc_optionen()`): `show logging`
## (%SNMP-3-AUTHFAIL von 10.20.0.15), `show running-config | include snmp`, `show access-lists 10`;
## `access-list 10 permit 10.20.0.15`, alten Eintrag entfernen (`ip access-list standard 10`, `no 10`), `write memory`,
## Gerät im Monitoring neu abfragen. Community ohne Zugriffsliste = Bronze (jeder im Netz darf abfragen),
## Community mit Schreibrecht (RW) = Falle, Switch neu starten = Fangfrage. Fehlerbild: netz-snmp-acl.
## Koordinaten: Switch im Serverschrank, Konsole am Stehpult.

const ALT := "10.20.0.14"
const NEU := "10.20.0.15"

const FRAGEN_534 := [
	{"id": "was", "frage": "Was zeigt das Monitoring genau?",
		"antwort": "Der große Switch ist rot: „SNMP – keine Antwort“. Ping daneben ist grün. Und ans Netz kommt ja jeder.",
		"notiz": "Switch erreichbar (Ping), aber SNMP-Abfrage scheitert."},
	{"id": "seit", "frage": "Seit wann? Hat sich am Monitoring etwas geändert?",
		"antwort": "Seit gestern Abend. Jonas hat den Monitoring-Server neu aufgesetzt, der heißt jetzt mon02. Den alten hat er ausgeschaltet.",
		"notiz": "Neuer Monitoring-Server mon02 seit gestern – neue Adresse?"},
	{"id": "andere", "frage": "Sind andere Geräte im Monitoring auch rot?",
		"antwort": "Nein, Firewall, NAS und Drucker sind grün. Nur der Switch.",
		"notiz": "Nur der Switch: Problem am Switch, nicht am Monitoring."},
	# Fangfrage
	{"id": "neustart", "falle": true, "frage": "Ich starte den Switch einmal neu.",
		"antwort": "Mitten am Tag? Dann steht die ganze Werkstatt. Und der läuft doch.",
		"notiz": "Falle: Neustart ohne Diagnose."},
]

const ZEILEN_534 := [
	{"id": "fa", "text": "Auftrag: Monitoring zeigt den Werkstatt-Switch als ausgefallen (SNMP keine Antwort)"},
	{"id": "befund", "text": "Befund: SNMP-Zugriffsliste 10 erlaubt nur den alten Monitoring-Server 10.20.0.14, %SNMP-3-AUTHFAIL von 10.20.0.15"},
	{"id": "neustart", "text": "Switch neu gestartet"},
	{"id": "inst", "text": "Zugriffsliste 10: 10.20.0.15 erlaubt, 10.20.0.14 entfernt, write memory"},
	{"id": "test1", "text": "Test: Monitoring fragt den Switch wieder ab (Status in Betrieb)"},
	{"id": "kunde", "text": "Meister informiert: bei neuer Adresse des Monitorings die SNMP-Freigaben der Geräte anpassen"},
]

var acl: Array = [ALT]
var acl_gespeichert: Array = [ALT]
var mit_acl := true
var mit_acl_gespeichert := true
var rw := false
var befund_log := false
var befund_acl := false
var test_ok := false


func _init() -> void:
	last_line = "Das Monitoring zeigt seit gestern den großen Switch als ausgefallen. Der läuft aber. Schaust du mal?"


func auftrag_id() -> String:
	return "5.34"


func titel() -> String:
	return "Auftrag 5.34: „Monitoring zeigt den Switch als ausgefallen“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_534


func ticket_zeilen() -> Array:
	return ZEILEN_534


func ticket_nr() -> String:
	return "#20261224-534"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder schaut morgens als Erstes ins Monitoring.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Monitoring (mon02)", monitoring], ["Switch-Konsole (NetLine 24G)", switch_konsole]]


## Darf der neue Monitoring-Server abfragen (laufende Konfiguration)?
func abfrage_ok() -> bool:
	return not mit_acl or NEU in acl


func _ungespeichert() -> bool:
	return acl != acl_gespeichert or mit_acl != mit_acl_gespeichert


func _behoben() -> bool:
	return mit_acl and NEU in acl and not ALT in acl and not rw and not _ungespeichert()


func _geaendert() -> void:
	test_ok = false


func monitoring() -> void:
	Game.add_time(30, "sicht")
	var sw := "in Betrieb" if abfrage_ok() else "AUSGEFALLEN – SNMP: keine Antwort (Zeitüberschreitung)"
	var t := "Monitoring mon02 (10.20.0.15) · Geräte\n\nGerät             Adresse       Ping   SNMP   Status\nNetLine 24G       10.20.0.2     ok     %s   %s\nOPNsense-Firewall 10.20.0.1     ok     ok     in Betrieb\nNAS fs01          10.20.0.10    ok     ok     in Betrieb\nWerkstatt-Laser   10.20.0.20    ok     ok     in Betrieb\n\nSNMP v2c, Community aus der Gerätevorlage, Abfrage alle 5 Minuten." % ["ok  " if abfrage_ok() else "--  ", sw]
	Game.hud.show_dialog("Monitoring", t, [["NetLine 24G neu abfragen", neu_abfragen], ["Schließen", func(): Game.hud.close_dialog()]], "", "Werkstatt-PC")


func neu_abfragen() -> void:
	Game.add_time(20, "netz")
	var t: String
	if abfrage_ok():
		t = "NetLine 24G (10.20.0.2): SNMP-Abfrage erfolgreich.\nsysName NetLine-Werkstatt · Laufzeit 41 Tage · 24 Schnittstellen · Status in Betrieb"
		if mit_acl and not rw and not test_ok:
			test_ok = true
			log_event("Monitoring: Switch per SNMP abgefragt, in Betrieb")
		elif not mit_acl:
			log_event("Monitoring: Abfrage geht – Community ohne Zugriffsliste")
	else:
		t = "NetLine 24G (10.20.0.2): SNMP-Abfrage – Zeitüberschreitung nach 3 Versuchen.\nPing: Antwort in 1 ms."
		log_event("Monitoring: SNMP Zeitüberschreitung")
	Game.hud.show_dialog("Monitoring", t, [["Zurück", monitoring]], "", "Werkstatt-PC")


func _acl_text() -> String:
	if not mit_acl:
		return "Standard IP access list 10\n    (nicht an die Community gebunden)"
	var t := "Standard IP access list 10"
	var n := 10
	for a in acl:
		var treffer := 0
		if a == ALT:
			treffer = 1843
		t += "\n    %d permit %s (%d matches)" % [n, a, treffer]
		n += 10
	t += "\n    (implizit) deny any (%d matches)" % (0 if NEU in acl else 217)
	return t


func switch_konsole() -> void:
	Game.add_time(45, "netz")
	var t := "NetLine 24G · Konsole 115200 Baud\n\nNetLine# show running-config | include snmp\nsnmp-server community kron-ro RO%s%s\nsnmp-server location Serverschrank Werkstatt\nsnmp-server contact werkstatt@systemhaus.example" % [" 10" if mit_acl else "", "\nsnmp-server community kron-rw RW" + (" 10" if mit_acl else "") if rw else ""]
	if _ungespeichert():
		t += "\n\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show logging", _logging])
	opts.append(["show access-lists 10", _acl_zeigen])
	if mit_acl and not NEU in acl:
		opts.append(["access-list 10 permit 10.20.0.15", _neu_erlauben])
	if mit_acl and ALT in acl:
		opts.append(["ip access-list standard 10 · no %d (permit 10.20.0.14)" % (10 + 10 * acl.find(ALT)), _alt_entfernen])
	if mit_acl:
		opts.append(["snmp-server community kron-ro RO (ohne Zugriffsliste)", _ohne_acl])
	else:
		opts.append(["snmp-server community kron-ro RO 10", _mit_acl])
	if not rw:
		opts.append(["snmp-server community kron-rw RW", _rw])
	else:
		opts.append(["no snmp-server community kron-rw", _rw_weg])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Switch-Konsole", t, opts, "", "Werkstatt-PC")


func _logging() -> void:
	Game.add_time(20, "netz")
	var t := "NetLine# show logging | include SNMP\n"
	if abfrage_ok():
		t += "Dec 24 09:12:41: %SYS-5-CONFIG_I: Configured from console by admin\n(seitdem keine SNMP-Meldungen)"
	else:
		t += "Dec 24 09:05:02: %SNMP-3-AUTHFAIL: Authentication failure for SNMP request from host 10.20.0.15\nDec 24 09:10:02: %SNMP-3-AUTHFAIL: Authentication failure for SNMP request from host 10.20.0.15\nDec 24 09:15:02: %SNMP-3-AUTHFAIL: Authentication failure for SNMP request from host 10.20.0.15"
		if not befund_log:
			befund_log = true
			log_event("show logging: SNMP-3-AUTHFAIL von 10.20.0.15")
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _acl_zeigen() -> void:
	Game.add_time(15, "netz")
	if not befund_acl and mit_acl and not NEU in acl:
		befund_acl = true
		log_event("show access-lists 10: nur 10.20.0.14 erlaubt")
	Game.hud.show_dialog("Switch-Konsole", "NetLine# show access-lists 10\n" + _acl_text(), [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _neu_erlauben() -> void:
	Game.add_time(30, "netz")
	acl.append(NEU)
	_geaendert()
	log_event("Switch: access-list 10 permit 10.20.0.15")
	switch_konsole()


func _alt_entfernen() -> void:
	Game.add_time(30, "netz")
	acl.erase(ALT)
	_geaendert()
	log_event("Switch: Zugriffsliste 10 ohne 10.20.0.14")
	switch_konsole()


func _ohne_acl() -> void:
	Game.add_time(30, "netz")
	mit_acl = false
	_geaendert()
	log_event("Switch: Community kron-ro ohne Zugriffsliste (jeder im Netz darf abfragen)")
	switch_konsole()


func _mit_acl() -> void:
	Game.add_time(30, "netz")
	mit_acl = true
	_geaendert()
	log_event("Switch: Community kron-ro wieder an Zugriffsliste 10 gebunden")
	switch_konsole()


func _rw() -> void:
	Game.add_time(30, "netz")
	rw = true
	_geaendert()
	malus.append([-10, "SNMP-Community mit Schreibrecht angelegt: wer sie kennt, kann die Switch-Konfiguration ändern."])
	log_event("Switch: Community kron-rw RW (Falle)")
	switch_konsole()


func _rw_weg() -> void:
	Game.add_time(20, "netz")
	rw = false
	_geaendert()
	log_event("Switch: no snmp-server community kron-rw")
	switch_konsole()


func _speichern() -> void:
	Game.add_time(15, "netz")
	acl_gespeichert = acl.duplicate()
	mit_acl_gespeichert = mit_acl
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
	return "Meister informieren (SNMP-Freigaben bei neuer Monitoring-Adresse)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also hängt an jedem Gerät eine Liste, wer fragen darf. Dann soll Jonas beim nächsten Umzug gleich alle Geräte durchgehen."
	log_event("Meister informiert (SNMP-Zugriffslisten)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_log and befund_acl and asked.has("seit")


func admin_ziel() -> String:
	if not befund_log:
		return "Stehpult, Switch-Konsole: show logging"
	if not befund_acl:
		return "Switch: show access-lists 10"
	if not abfrage_ok():
		return "Switch: access-list 10 permit 10.20.0.15"
	if _ungespeichert():
		return "Switch: write memory"
	if not test_ok:
		return "Monitoring: Switch neu abfragen."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_log:
		return "Ping geht, SNMP nicht: Der Switch beantwortet die Abfrage nicht – sein Protokoll sagt, warum."
	return "Die Community ist an Zugriffsliste 10 gebunden. Den neuen Server ergänzen, den alten entfernen, speichern."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_log and befund_acl
		"neustart":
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
	var bronze: bool = abfrage_ok()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Monitoring kann den Switch wieder abfragen"],
		[_behoben(), "Nur mon02 erlaubt, mon01 entfernt, Zugriffsliste bleibt, kein Schreibrecht, gespeichert"],
		[test_ok, "Funktionstest: Abfrage im Monitoring"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: AUTHFAIL im Protokoll und Zugriffsliste belegt"],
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
	var s := "Fragen: was zeigt das Monitoring (Ping grün, SNMP rot), seit wann (neuer Server mon02), andere Geräte (grün). Nicht neu starten. "
	s += "Switch-Konsole: show logging – %SNMP-3-AUTHFAIL von 10.20.0.15; show access-lists 10 – nur 10.20.0.14. "
	s += "access-list 10 permit 10.20.0.15, alten Eintrag entfernen, write memory (Community nicht offen lassen, kein RW). Monitoring neu abfragen, Ticket, Meister informieren."
	return s
