class_name Fall548
extends FallAdmin
## Auftrag 5.48: „Neuer Lager-Switch ist im Monitoring rot – Geräte gehen aber“ – Der getauschte Lager-Switch hat die
## Werkseinstellung natives VLAN 1 am Uplink, der Kern-Switch nach Hausstandard natives VLAN 99 (Management, Switch-IPs
## 10.99.0.x untagged). Die Management-Adresse des Lager-Switches landet so im falschen VLAN, Monitoring und SSH gehen
## nicht; die getaggten VLANs 20/30/40 laufen. Methode: Kern-Konsole über werkstatt_pc_optionen (show logging mit
## %CDP-4-NATIVE_VLAN_MISMATCH, show interfaces trunk Gi0/22: native 99), Lager-Switch per Konsolenkabel im Gespräch
## (show interfaces trunk Gi0/1: native 1, `switchport trunk native vlan 99`, write memory), Monitoring prüfen.
## Notlösung: Kern auf native 1 (Hausstandard verletzt, Bronze). Falle: `no cdp enable` (Meldung weg, Fehler bleibt, −5).
## Fehlerbild: net-native-vlan. Koordinaten: Werkstatt-PC WB2 (Kern-Konsole), Lager im Gespräch.
const FRAGEN_548 := [
	{"id": "was", "frage": "Was genau ist rot?",
		"antwort": "Im Monitoring ist der neue Lager-Switch seit dem Tausch „nicht erreichbar“. Die Scanner und der Lager-PC laufen aber.",
		"notiz": "Nur Management des Lager-Switches weg."},
	{"id": "tausch", "frage": "Wie wurde der neue Switch eingerichtet?",
		"antwort": "Jonas hat die VLANs 20, 30 und 40 eingetragen und die Adresse 10.99.0.12 vergeben. Sonst ist der ab Werk.",
		"notiz": "Sonst Werkseinstellungen."},
	{"id": "standard", "frage": "Gibt es einen Hausstandard für Uplinks?",
		"antwort": "Ja, im Netzplan: Trunks immer mit nativem VLAN 99, das ist unser Management. VLAN 1 nutzen wir nicht.",
		"notiz": "Hausstandard: native VLAN 99."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Der neue Switch ist bestimmt defekt, wir tauschen ihn zurück.",
		"antwort": "Aber die Geräte dahinter laufen doch alle? Defekt sieht anders aus.",
		"notiz": "Falle: Switch arbeitet."},
]

const ZEILEN_548 := [
	{"id": "fa", "text": "Auftrag: Lager-Switch im Monitoring nicht erreichbar"},
	{"id": "befund", "text": "Befund: natives VLAN ungleich (Kern 99, Lager 1), CDP meldet NATIVE_VLAN_MISMATCH"},
	{"id": "neu", "text": "Lager-Switch zurückgeschickt"},
	{"id": "inst", "text": "Lager-Switch Gi0/1: switchport trunk native vlan 99, write memory"},
	{"id": "test1", "text": "Test: Monitoring grün, SSH auf 10.99.0.12, Lager-Geräte laufen"},
	{"id": "kunde", "text": "Meister informiert: Hausstandard in die Checkliste für neue Switches"},
]

var lager_native := 1
var lager_gespeichert := false
var kern_native := 99
var cdp_aus := false
var befund_log := false
var befund_kern := false
var befund_lager := false
var test_ok := false


func _init() -> void:
	last_line = "Der neue Lager-Switch ist im Monitoring rot, obwohl im Lager alles läuft. Kannst du nachsehen?"


func auftrag_id() -> String:
	return "5.48"


func titel() -> String:
	return "Auftrag 5.48: „Neuer Lager-Switch ist im Monitoring rot“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_548


func ticket_zeilen() -> Array:
	return ZEILEN_548


func ticket_nr() -> String:
	return "#20261225-548"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat den Lager-Switch tauschen lassen.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Switch-Konsole Kern (NetLine 24G)", kern_konsole], ["Monitoring", monitoring]]


func mgmt_ok() -> bool:
	return lager_native == kern_native


func monitoring() -> void:
	Game.add_time(10, "netz")
	var t := "Monitoring · Netzwerkgeräte\n\nfw01        10.99.0.1    OK\nsw-kern     10.99.0.11   OK\nsw-lager    10.99.0.12   %s\nap-lager-1  10.99.0.21   OK" % ("OK" if mgmt_ok() else "NICHT ERREICHBAR (seit Mo 07:12)")
	Game.hud.show_dialog("Werkstatt-PC", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Monitoring")


func kern_konsole() -> void:
	Game.add_time(15, "netz")
	var t := "NetLine 24G (Kern) · Konsole"
	if kern_native != 99:
		t += "\n\nGi0/22 natives VLAN %d (Hausstandard 99)." % kern_native
	var opts: Array = []
	opts.append(["show logging", _kern_log])
	opts.append(["show interfaces trunk", _kern_trunk])
	if kern_native == 99:
		opts.append(["interface Gi0/22: switchport trunk native vlan 1", func(): _kern_native(1)])
	else:
		opts.append(["interface Gi0/22: switchport trunk native vlan 99", func(): _kern_native(99)])
	if not cdp_aus:
		opts.append(["interface Gi0/22: no cdp enable", _cdp_aus])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Switch-Konsole Kern")


func _zurueck(t: String, ziel: Callable) -> void:
	Game.hud.show_dialog("Werkstatt-PC", t, [["Zurück", ziel]], "", "Switch-Konsole")


func _kern_log() -> void:
	Game.add_time(10, "netz")
	var t := "NetLine# show logging\n\n%s 07:12:03: %%LINK-3-UPDOWN: Interface Gi0/22, changed state to up\n" % _tag_en()
	if not mgmt_ok() and not cdp_aus:
		t += "%s 07:12:51: %%CDP-4-NATIVE_VLAN_MISMATCH: Native VLAN mismatch discovered on GigabitEthernet0/22 (99),\n  with sw-lager GigabitEthernet0/1 (1).\n" % _tag_en()
		if not befund_log:
			befund_log = true
			log_event("show logging: NATIVE_VLAN_MISMATCH")
	_zurueck(t, kern_konsole)


func _kern_trunk() -> void:
	Game.add_time(10, "netz")
	befund_kern = true
	log_event("Kern show interfaces trunk: native %d" % kern_native)
	_zurueck("NetLine# show interfaces trunk\n\nPort    Mode   Encapsulation  Status    Native vlan\nGi0/22  on     802.1q         trunking  %d\n\nPort    Vlans allowed on trunk\nGi0/22  20,30,40,99" % kern_native, kern_konsole)


func _kern_native(v: int) -> void:
	Game.add_time(10, "netz")
	kern_native = v
	test_ok = false
	log_event("Kern Gi0/22 native vlan %d" % v)
	kern_konsole()


func _cdp_aus() -> void:
	Game.add_time(10, "netz")
	cdp_aus = true
	malus.append([-5, "CDP am Uplink abgeschaltet – die Warnung ist weg, der Fehler nicht."])
	log_event("no cdp enable (Falle)")
	kern_konsole()


func lager_konsole() -> void:
	Game.add_time(15, "netz")
	var t := "Lager-Switch (Konsolenkabel, 9600 Baud)\n\nsw-lager#"
	if lager_native != 1 and not lager_gespeichert:
		t += "\n\nHinweis: laufende Konfiguration nicht gespeichert."
	var opts: Array = []
	opts.append(["show interfaces trunk", _lager_trunk])
	if lager_native != 99:
		opts.append(["interface Gi0/1: switchport trunk native vlan 99", _lager_99])
	opts.append(["write memory", _lager_speichern])
	opts.append(["Zurück ins Gespräch", talk_customer])
	Game.hud.show_dialog("Lager", t, opts, "", "Konsole")


func _lager_trunk() -> void:
	Game.add_time(10, "netz")
	befund_lager = true
	log_event("Lager show interfaces trunk: native %d" % lager_native)
	_zurueck("sw-lager# show interfaces trunk\n\nPort    Mode   Encapsulation  Status    Native vlan\nGi0/1   on     802.1q         trunking  %d\n\nPort    Vlans allowed on trunk\nGi0/1   1-4094" % lager_native, lager_konsole)


func _lager_99() -> void:
	Game.add_time(10, "netz")
	lager_native = 99
	test_ok = false
	log_event("Lager Gi0/1 native vlan 99")
	lager_konsole()


func _lager_speichern() -> void:
	Game.add_time(10, "netz")
	lager_gespeichert = true
	log_event("Lager write memory")
	lager_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Ins Lager: Konsolenkabel an den Lager-Switch", lager_konsole])
	opts.append(["Lager prüfen: Scanner, Lager-PC, SSH auf 10.99.0.12", lager_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func lager_test() -> void:
	Game.add_time(90, "netz")
	if not mgmt_ok():
		last_line = "Scanner und Lager-PC laufen. SSH auf 10.99.0.12: Zeitüberschreitung."
	elif kern_native != 99:
		last_line = "SSH geht jetzt. Aber am Kern steht natives VLAN 1 – das ist gegen unseren Netzplan."
	else:
		last_line = "Scanner und Lager-PC laufen, SSH auf 10.99.0.12 klappt, Monitoring zeigt grün."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Lager-Test: alles erreichbar")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (natives VLAN 99 bei neuen Switches)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Natives VLAN – das kommt auf die Checkliste für neue Switches. Danke."
	log_event("Meister informiert (natives VLAN)")
	talk_customer()


func _behoben() -> bool:
	return lager_native == 99 and kern_native == 99 and not cdp_aus


func _ursache_bekannt() -> bool:
	return befund_log and befund_kern and befund_lager


func admin_ziel() -> String:
	if not befund_log:
		return "Kern-Konsole: show logging"
	if not befund_kern:
		return "Kern-Konsole: show interfaces trunk"
	if not befund_lager:
		return "Gespräch: Konsolenkabel am Lager-Switch, show interfaces trunk"
	if lager_native != 99:
		return "Lager-Switch: switchport trunk native vlan 99"
	if not lager_gespeichert:
		return "Lager-Switch: write memory"
	if not test_ok:
		return "Gespräch: Lager prüfen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_log:
		return "Getaggte VLANs laufen, nur das Management nicht. Was passiert mit ungetaggten Rahmen am Uplink? Protokoll am Kern lesen."
	return "Beide Seiten brauchen dasselbe native VLAN. Der Hausstandard ist 99 – also den neuen Switch anpassen und speichern."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return lager_native == 99 and lager_gespeichert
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
	var bronze: bool = mgmt_ok()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and lager_gespeichert and asked.has("standard") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Lager-Switch wieder erreichbar"],
		[_behoben(), "Natives VLAN 99 auf beiden Seiten"],
		[test_ok, "Funktionstest: Monitoring und SSH"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Meldung und beide Trunks belegt"],
		[lager_gespeichert and asked.has("standard"), "Hausstandard erfragt, gespeichert"],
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
	var s := "Fragen: was (nur Management rot), Tausch (Werkseinstellung), Standard (native 99). Switch ist nicht defekt. "
	s += "Kern-Konsole: show logging (NATIVE_VLAN_MISMATCH 99/1), show interfaces trunk (Gi0/22 native 99). "
	s += "Konsolenkabel am Lager-Switch: show interfaces trunk (Gi0/1 native 1), switchport trunk native vlan 99, write memory. "
	s += "Kern nicht auf 1 umstellen, CDP nicht abschalten. Monitoring und SSH prüfen, Ticket, Meister informieren."
	return s
