class_name Fall547
extends FallAdmin
## Auftrag 5.47: „Seit das Telefon dazwischen hängt, ist die Dose tot“ – Im Büro (Dose B-2, Switch-Port Gi0/14) hängt der
## PC jetzt hinter dem neuen Tischtelefon (Durchschleifport). Der Port hat Port Security mit maximal einer MAC-Adresse
## und violation shutdown: Telefon (Sprach-VLAN 60) und PC (VLAN 20) sind zwei Adressen, der Port geht err-disabled.
## Methode: Switch-Konsole über den Werkstatt-PC: `show interfaces status` (err-disabled), `show logging`
## (%PORT_SECURITY-2-PSECURE_VIOLATION), `show port-security interface Gi0/14` (Maximum 1), `switchport port-security
## maximum 2`, `shutdown`/`no shutdown`, write memory; Test im Gespräch (Telefon und PC). Notlösung: PC an zweite Dose
## (Bronze). Falle: `no switchport port-security` (Schutz weg, Bronze, −10). Fangfrage: Telefon defekt.
## Fehlerbild: net-portsec-telefon. Koordinaten: Werkstatt-PC WB2 (Konsole), Büro im Gespräch.
const FRAGEN_547 := [
	{"id": "was", "frage": "Was geht im Büro nicht mehr?",
		"antwort": "Weder das neue Telefon noch der PC dahinter. Beide komplett tot, die Lampe an der Dose ist aus.",
		"notiz": "Telefon und PC ohne Netz, Link aus."},
	{"id": "vorher", "frage": "Wie war es vor dem Telefon?",
		"antwort": "Der PC hing direkt an der Dose, das ging immer. Jetzt steckt das Telefon in der Dose und der PC hinten im Telefon.",
		"notiz": "Vorher nur der PC am Port."},
	{"id": "andere", "frage": "Sollen die anderen Plätze auch so ein Telefon bekommen?",
		"antwort": "Ja, nächste Woche kommen noch vier. Alle mit PC dahinter.",
		"notiz": "Weitere Telefone folgen."},
	# Fangfrage
	{"id": "defekt", "falle": true, "frage": "Das Telefon ist wohl defekt, ich schicke es zurück.",
		"antwort": "Am Tresen ging es doch vorhin beim Test.",
		"notiz": "Falle: Telefon ist in Ordnung."},
]

const ZEILEN_547 := [
	{"id": "fa", "text": "Auftrag: Telefon und PC an Dose B-2 ohne Netz"},
	{"id": "befund", "text": "Befund: Gi0/14 err-disabled durch Port Security (Maximum 1, Telefon + PC = 2 Adressen)"},
	{"id": "defekt", "text": "Telefon getauscht"},
	{"id": "inst", "text": "Gi0/14: port-security maximum 2, Port reaktiviert, write memory"},
	{"id": "test1", "text": "Test: Telefon angemeldet, PC hinter dem Telefon hat Netz"},
	{"id": "kunde", "text": "Meister informiert: für die weiteren Telefonplätze ebenso Maximum 2"},
]

var maximum := 1
var err := true
var portsec := true
var gespeichert := false
var zweite_dose := false
var befund_status := false
var befund_log := false
var befund_ps := false
var test_ok := false


func _init() -> void:
	last_line = "Im Büro geht gar nichts mehr, seit das neue Telefon zwischen Dose und PC hängt. Weder Telefon noch PC. Schaust du mal?"


func auftrag_id() -> String:
	return "5.47"


func titel() -> String:
	return "Auftrag 5.47: „Seit das Telefon dazwischen hängt, ist die Dose tot“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_547


func ticket_zeilen() -> Array:
	return ZEILEN_547


func ticket_nr() -> String:
	return "#20261225-547"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder richtet im Büro die neuen Tischtelefone ein.", "farbe": Color(0.25, 0.35, 0.3)}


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


## Wie viele Adressen sieht Gi0/14 mit Telefon und PC dahinter?
func adressen() -> int:
	return 1 if zweite_dose else 2


func _verstoss() -> bool:
	return portsec and adressen() > maximum


func switch_konsole() -> void:
	Game.add_time(15, "netz")
	var t := "NetLine 24G · Konsole\n\nNetLine# show interfaces status\nPort    Name          Status        Vlan\nGi0/13  Buero-B1      connected     20\nGi0/14  Buero-B2      %s  20\nGi0/15  Buero-B3      notconnect    20" % ("err-disabled" if err else "connected   ")
	if err and not befund_status:
		befund_status = true
		log_event("show interfaces status: Gi0/14 err-disabled")
	if not gespeichert and (maximum != 1 or not portsec):
		t += "\n\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show logging", _logging])
	opts.append(["show port-security interface Gi0/14", _ps])
	if portsec and maximum < 2:
		opts.append(["interface Gi0/14: switchport port-security maximum 2", _max2])
	if portsec:
		opts.append(["interface Gi0/14: no switchport port-security", _ps_aus])
	opts.append(["interface Gi0/14: shutdown, no shutdown", _reaktivieren])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Switch-Konsole")


func _zurueck(t: String) -> void:
	Game.hud.show_dialog("Werkstatt-PC", t, [["Zurück", switch_konsole]], "", "Switch-Konsole")


func _logging() -> void:
	Game.add_time(10, "netz")
	if not befund_log:
		befund_log = true
		log_event("show logging: PSECURE_VIOLATION")
	_zurueck("NetLine# show logging\n\n%s 08:12:40: %%LINK-3-UPDOWN: Interface Gi0/14, changed state to up\n%s 08:12:44: %%PORT_SECURITY-2-PSECURE_VIOLATION: Security violation occurred, caused by MAC address\n  0011.a7c3.5e10 on port GigabitEthernet0/14.\n%s 08:12:44: %%PM-4-ERR_DISABLE: psecure-violation error detected on Gi0/14, putting Gi0/14 in err-disable state" % [_tag_en(), _tag_en(), _tag_en()])


func _ps() -> void:
	Game.add_time(10, "netz")
	if portsec and not befund_ps:
		befund_ps = true
		log_event("show port-security: Maximum %d" % maximum)
	var t := "NetLine# show port-security interface Gi0/14\n\n"
	if not portsec:
		t += "Port Security              : Disabled"
	else:
		t += "Port Security              : Enabled\nPort Status                : %s\nViolation Mode             : Shutdown\nMaximum MAC Addresses      : %d\nTotal MAC Addresses        : %d\nSticky MAC Addresses       : 0\nLast Source Address:Vlan   : 0011.a7c3.5e10:20\nSecurity Violation Count   : 1" % ["Secure-shutdown" if err else "Secure-up", maximum, mini(adressen(), maximum) if err else adressen()]
	_zurueck(t)


func _max2() -> void:
	Game.add_time(10, "netz")
	maximum = 2
	test_ok = false
	log_event("Gi0/14 port-security maximum 2")
	switch_konsole()


func _ps_aus() -> void:
	Game.add_time(10, "netz")
	portsec = false
	test_ok = false
	malus.append([-10, "Port Security an Gi0/14 entfernt – an der Bürodose kann jetzt jedes fremde Gerät ins Netz."])
	log_event("no switchport port-security (Falle)")
	switch_konsole()


func _reaktivieren() -> void:
	Game.add_time(15, "netz")
	err = _verstoss()
	test_ok = false
	log_event("Gi0/14 shutdown/no shutdown: %s" % ("wieder err-disabled" if err else "up"))
	switch_konsole()


func _speichern() -> void:
	Game.add_time(10, "netz")
	gespeichert = maximum != 1 or not portsec
	log_event("Switch: write memory")
	switch_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Büro: Telefon und PC dahinter prüfen (Anmeldung, ping fs01)", buero_test])
	if not zweite_dose:
		opts.append(["PC mit eigenem Kabel an Dose B-3 stecken, Telefon bleibt an B-2", _zweite])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func buero_test() -> void:
	Game.add_time(60, "netz")
	if err:
		last_line = "Telefon: „Kein Netzwerk“. PC: Netzwerkkabel getrennt. Die Link-LED an der Dose bleibt dunkel."
	elif zweite_dose:
		last_line = "Telefon an B-2 angemeldet, PC an B-3 hat Netz. Aber für die vier neuen Plätze gibt es keine zweiten Dosen."
	else:
		last_line = "Telefon: Nebenstelle 31 angemeldet. PC hinter dem Telefon: 10.20.0.134, ping fs01 in 1 ms."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Test: Telefon und PC an B-2")
	talk_customer()


func _zweite() -> void:
	Game.add_time(60, "sicht")
	zweite_dose = true
	log_event("PC an Dose B-3 umgesteckt")
	last_line = "Der PC hängt jetzt mit eigenem Kabel an B-3. Gi0/14 muss trotzdem wieder eingeschaltet werden."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Port Security für Telefon + PC)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Zwei Adressen pro Dose also. Dann stellen wir die vier anderen Ports vor dem Aufbau gleich um."
	log_event("Meister informiert (Port Security)")
	talk_customer()


func _behoben() -> bool:
	return not err and portsec and maximum >= 2 and not zweite_dose


func _ursache_bekannt() -> bool:
	return befund_status and befund_log and befund_ps


func admin_ziel() -> String:
	if not befund_status:
		return "Switch-Konsole: show interfaces status"
	if not befund_log:
		return "Switch-Konsole: show logging"
	if not befund_ps:
		return "Switch-Konsole: show port-security interface Gi0/14"
	if maximum < 2:
		return "Switch-Konsole: switchport port-security maximum 2"
	if err:
		return "Switch-Konsole: Gi0/14 shutdown, no shutdown"
	if not gespeichert:
		return "Switch-Konsole: write memory"
	if not test_ok:
		return "Gespräch: Telefon und PC testen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_log:
		return "Vorher ein Gerät an der Dose, jetzt zwei. Was zählt der Switch an diesem Port mit? (Protokoll lesen)"
	return "Port Security mit Maximum 1 verträgt kein Telefon mit PC. Maximum 2, Port reaktivieren, speichern – Schutz bleibt."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"defekt":
			return false
		"inst":
			return _behoben() and gespeichert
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
	var bronze: bool = not err
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and gespeichert and asked.has("andere") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Büro hat wieder Netz"],
		[_behoben(), "Maximum 2, Port Security bleibt, PC hinter dem Telefon"],
		[test_ok, "Funktionstest: Telefon und PC"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: err-disabled, Verstoß und Grenzwert belegt"],
		[gespeichert and asked.has("andere"), "Gespeichert, weitere Telefonplätze bedacht"],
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


func _tag_en() -> String:
	var d := Time.get_date_dict_from_system()
	return "%s %2d" % [["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"][int(d["month"]) - 1], d["day"]]


func _idealer_weg() -> String:
	var s := "Fragen: was (Telefon und PC tot), vorher (nur PC), weitere Plätze (vier folgen). Telefon ist nicht defekt. "
	s += "Switch-Konsole: show interfaces status (Gi0/14 err-disabled), show logging (PSECURE_VIOLATION), show port-security interface Gi0/14 (Maximum 1), "
	s += "switchport port-security maximum 2, shutdown / no shutdown, write memory. Port Security nicht entfernen. Test im Büro, Ticket, Meister informieren."
	return s
