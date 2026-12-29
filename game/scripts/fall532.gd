class_name Fall532
extends FallAdmin
## Auftrag 5.32: „Seit dem Lager-Umbau ist das ganze Netz zäh“ – Jonas hat im Lager zusätzlich einen alten
## gebrauchten Switch (NetLine 16F, Fast Ethernet) angeschlossen, der aus seinem früheren Einsatz die
## Spanning-Tree-Priorität 4096 mitbringt. Er gewinnt die Root-Wahl; der Werkstatt-Switch (Priorität 32768) blockiert
## seinen direkten 1-Gbit-Uplink Gi0/24 zum Serverraum-Switch, der Verkehr läuft über den 100-Mbit-Umweg durchs Lager.
## Methode: Kopiertest (11 MB/s statt 110), Switch-Konsole am Stehpult (`werkstatt_pc_optionen()`): `show spanning-tree`
## (Root-ID fremd, Root-Port Gi0/22, Gi0/24 BLK), `show cdp neighbors`/`show spanning-tree root`, Kern-Switch zur Root
## machen (`spanning-tree vlan 1-4094 priority 4096` bzw. `root primary`), `write memory`, Kopiertest. Lager-Switch
## abziehen = Bronze (Lager-Geräte offline). Falle: `no spanning-tree` (Schleife). Fehlerbild: netz-stp-root.
## Koordinaten: Switch im Serverschrank, Konsole am Stehpult.

const MAC_KERN := "000c.29a1.0024"
const MAC_ALT := "0019.e7c3.4410"

const FRAGEN_532 := [
	{"id": "was", "frage": "Was genau ist langsam?",
		"antwort": "Alles, was auf fs01 geht. Speichern dauert ewig, Kopieren kriecht. Das Internet geht so halbwegs.",
		"notiz": "Zugriffe auf fs01 langsam, Internet halbwegs."},
	{"id": "seit", "frage": "Seit wann? Was wurde umgebaut?",
		"antwort": "Seit Jonas im Lager noch einen zweiten Switch dazugehängt hat, einen alten aus seiner Kiste. Der hängt am Lager-Switch und mit einem zweiten Kabel an der Dose zur Werkstatt.",
		"notiz": "Alter Switch aus Jonas' Kiste, doppelt angebunden – Spanning-Tree-Topologie geändert?"},
	{"id": "woher", "frage": "Wo war der alte Switch vorher im Einsatz?",
		"antwort": "Bei seinem alten Betrieb, da war er der „Hauptswitch“, sagt er. Zurückgesetzt hat er ihn nicht.",
		"notiz": "Alte Konfiguration nicht gelöscht – evtl. niedrige Bridge-Priorität."},
	# Fangfrage
	{"id": "stp_aus", "falle": true, "frage": "Ich schalte Spanning Tree einfach ab, dann blockiert nichts mehr.",
		"antwort": "Hast du nicht neulich erzählt, dass ohne das eine Schleife das ganze Netz lahmlegt?",
		"notiz": "Falle: Spanning Tree abschalten = Schleifengefahr."},
]

const ZEILEN_532 := [
	{"id": "fa", "text": "Auftrag: Zugriffe auf fs01 seit dem Lager-Umbau sehr langsam"},
	{"id": "befund", "text": "Befund: alter Switch im Lager (Priorität 4096) ist Spanning-Tree-Root, Gi0/24 blockiert, Verkehr über 100 Mbit/s"},
	{"id": "aus", "text": "Spanning Tree auf dem Werkstatt-Switch abgeschaltet"},
	{"id": "inst", "text": "Werkstatt-Switch als Root festgelegt (Priorität 4096), write memory"},
	{"id": "test1", "text": "Test: Gi0/24 forwarding, Kopie von fs01 mit über 100 MB/s"},
	{"id": "kunde", "text": "Meister informiert: gebrauchte Switches vor dem Einbau zurücksetzen"},
]

var prio_kern := 32768
var prio_gespeichert := 32768
var stp_aus := false
var lager_ab := false
var befund_stp := false
var befund_root := false
var befund_kopie := false
var test_ok := false


func _init() -> void:
	last_line = "Seit dem Umbau im Lager ist bei uns alles zäh. Speichern auf fs01 dauert ewig. Kannst du mal am Switch schauen?"


func auftrag_id() -> String:
	return "5.32"


func titel() -> String:
	return "Auftrag 5.32: „Seit dem Lager-Umbau ist das ganze Netz zäh“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_532


func ticket_zeilen() -> Array:
	return ZEILEN_532


func ticket_nr() -> String:
	return "#20261224-532"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder speichert Auftragsdaten auf fs01.", "farbe": Color(0.25, 0.35, 0.3)}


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


## Ist der Werkstatt-Switch Root (bzw. ist der Fremd-Switch weg)?
func _kern_root() -> bool:
	return lager_ab or prio_kern < 4096 or (prio_kern == 4096 and MAC_KERN < MAC_ALT)


func _schnell() -> bool:
	return stp_aus or _kern_root()


func _behoben() -> bool:
	return _kern_root() and not lager_ab and not stp_aus and prio_gespeichert == prio_kern


func switch_konsole() -> void:
	Game.add_time(45, "netz")
	var t := "NetLine 24G · Konsole 115200 Baud\n\nNetLine# show running-config | include spanning-tree\n"
	t += " no spanning-tree vlan 1-4094\n" if stp_aus else " spanning-tree mode rapid-pvst\n spanning-tree vlan 1-4094 priority %d\n" % prio_kern
	if prio_gespeichert != prio_kern:
		t += "\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show spanning-tree vlan 20", _stp])
	opts.append(["show cdp neighbors", _cdp])
	if prio_kern != 4096:
		opts.append(["spanning-tree vlan 1-4094 priority 4096", _prio.bind(4096)])
	if prio_kern != 32768:
		opts.append(["spanning-tree vlan 1-4094 priority 32768 (Standard)", _prio.bind(32768)])
	if not stp_aus:
		opts.append(["no spanning-tree vlan 1-4094", _stp_aus])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Switch-Konsole", t, opts, "", "Werkstatt-PC")


func _stp() -> void:
	Game.add_time(20, "netz")
	var t := "NetLine# show spanning-tree vlan 20\n\nVLAN0020\n  Spanning tree enabled protocol rstp\n"
	if stp_aus:
		t = "NetLine# show spanning-tree vlan 20\nSpanning tree instance(s) for vlan 20 does not exist."
	elif _kern_root():
		t += "  Root ID    Priority    %d\n             Address     %s\n             This bridge is the root\n\n" % [prio_kern + 20, MAC_KERN]
		t += "Interface        Role Sts Cost      Prio.Nbr Type\n---------------- ---- --- --------- -------- ----\nGi0/22           Desg FWD 19        128.22   P2p\nGi0/24           Desg FWD 4         128.24   P2p"
	else:
		t += "  Root ID    Priority    4116\n             Address     %s\n             Cost        38\n             Port        22 (GigabitEthernet0/22)\n\n  Bridge ID  Priority    %d\n             Address     %s\n\n" % [MAC_ALT, prio_kern + 20, MAC_KERN]
		t += "Interface        Role Sts Cost      Prio.Nbr Type\n---------------- ---- --- --------- -------- ----\nGi0/22           Root FWD 19        128.22   P2p\nGi0/24           Altn BLK 4         128.24   P2p"
		if not befund_stp:
			befund_stp = true
			log_event("show spanning-tree: Root %s (Priorität 4096) über Gi0/22, Gi0/24 blockiert" % MAC_ALT)
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _cdp() -> void:
	Game.add_time(15, "netz")
	var t := "NetLine# show cdp neighbors\nDevice ID        Local Intrfce   Holdtme  Capability  Platform     Port ID\n"
	t += "SRV-SW01         Gig 0/24        151      S I         NetLine 48G  Gig 0/1\n"
	if not lager_ab:
		t += "LAGER-SW         Gig 0/22        162      S I         NetLine 8G   Gig 0/8\n"
		t += "HAUPTSWITCH      Gig 0/22        170      S I         NetLine 16F  Fas 0/16   (über LAGER-SW)\n"
		if not befund_root:
			befund_root = true
			log_event("show cdp neighbors: HAUPTSWITCH (NetLine 16F) im Lager")
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _prio(p: int) -> void:
	Game.add_time(25, "netz")
	prio_kern = p
	test_ok = false
	log_event("Switch: spanning-tree vlan 1-4094 priority %d" % p)
	switch_konsole()


func _stp_aus() -> void:
	Game.add_time(20, "netz")
	if not stp_aus:
		stp_aus = true
		test_ok = false
		malus.append([-15, "Spanning Tree abgeschaltet: Die doppelte Anbindung im Lager ist jetzt eine Schleife ohne Schutz."])
		log_event("Switch: no spanning-tree vlan 1-4094 (Falle)")
	switch_konsole()


func _speichern() -> void:
	Game.add_time(15, "netz")
	prio_gespeichert = prio_kern
	log_event("Switch: write memory")
	switch_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Kopiertest: 2-GB-Ordner von fs01 auf den Werkstatt-PC", kopiertest])
	if not lager_ab:
		opts.append(["Jonas den alten Switch im Lager abziehen lassen", lager_abziehen])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func kopiertest() -> void:
	if stp_aus:
		Game.add_time(60, "netz")
		last_line = "Erst schnell – dann flackern alle Switch-LEDs wie verrückt, und die Kopie bricht ab. „Netzwerkpfad nicht gefunden.“"
	elif _schnell():
		Game.add_time(30, "netz")
		last_line = "2,0 GB in 18 Sekunden – 112 MB/s."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Kopiertest: 112 MB/s")
	else:
		Game.add_time(180, "netz")
		last_line = "2,0 GB in drei Minuten – 11 MB/s. Wie eine alte 100-Mbit-Leitung."
		if not befund_kopie:
			befund_kopie = true
			log_event("Kopiertest: 11 MB/s")
	talk_customer()


func lager_abziehen() -> void:
	Game.add_time(90, "sicht")
	lager_ab = true
	test_ok = false
	last_line = "Jonas: „Abgezogen. Moment … jetzt sind die zwei Packplätze hinten offline, die hingen an dem alten Ding.“"
	log_event("Alter Switch im Lager abgezogen (Packplätze offline)")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (gebrauchte Switches zurücksetzen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der alte Switch hat sich also zum Chef gemacht und alles über seine lahme Leitung geschickt. Jonas setzt ihn heute noch auf Werkseinstellung."
	log_event("Meister informiert (Root-Bridge, gebrauchte Switches)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_stp and befund_kopie


func admin_ziel() -> String:
	if not befund_kopie:
		return "Kopiertest von fs01 (Gespräch)."
	if not befund_stp:
		return "Stehpult, Switch-Konsole: show spanning-tree vlan 20"
	if not _kern_root():
		return "Switch: spanning-tree vlan 1-4094 priority 4096"
	if prio_gespeichert != prio_kern:
		return "Switch: write memory"
	if not test_ok:
		return "Kopiertest wiederholen (Gespräch)."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_stp:
		return "11 MB/s klingt nach einer 100-Mbit-Strecke. Welchen Weg wählt Spanning Tree gerade – und wer ist Root?"
	return "Die Root-Bridge ist der Switch mit der kleinsten Priorität. Der Kern-Switch sollte das sein."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_stp
		"aus":
			return stp_aus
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
	var bronze: bool = _schnell() and not stp_aus
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and befund_root and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Zugriffe auf fs01 wieder schnell"],
		[_behoben(), "Werkstatt-Switch ist Root, gespeichert, Lager bleibt angebunden"],
		[test_ok, "Funktionstest: Kopie mit über 100 MB/s"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and befund_root and doc.get("befund", false), "Sonderleistung: Root und Fremd-Switch per Konsole belegt"],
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
	var s := "Fragen: was ist langsam (fs01), seit wann (alter Switch im Lager, doppelt angebunden), woher stammt er (nicht zurückgesetzt). Spanning Tree nicht abschalten. "
	s += "Kopiertest: 11 MB/s. Switch-Konsole: show spanning-tree vlan 20 – Root 0019.e7c3.4410 (Priorität 4096) über Gi0/22, Gi0/24 BLK; show cdp neighbors – HAUPTSWITCH im Lager. "
	s += "spanning-tree vlan 1-4094 priority 4096 (Kern-Switch wird Root), write memory, Kopiertest 112 MB/s. Ticket, Meister informieren (gebrauchte Switches zurücksetzen)."
	return s
