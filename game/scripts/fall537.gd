class_name Fall537
extends FallAdmin
## Auftrag 5.37: „Besprechungsraum: Intern geht alles, Internet nicht“ – Jonas hat für den neuen Besprechungsraum
## VLAN 70 (BESPR, 10.70.0.0/24) mit Firewall-Schnittstelle, DHCP und Erlauben-Regel eingerichtet. Die ausgehende NAT
## der Firewall steht aber auf „Manuell“ (wegen der festen öffentlichen Adresse des Mailrelays): Für 10.70.0.0/24 gibt
## es keine Regel, Pakete gehen mit privater Quelladresse ins Internet und bleiben ohne Antwort.
## Methode: Firewall-Seiten über `werkstatt_pc_optionen()`: Live-Protokoll (Durchlass auf WAN mit Quelle 10.70.0.23),
## NAT > Ausgehend (Modus Manuell, Regeln für LAN und GAST, Mailrelay 1:1), Regel für BESPR-Netz auf WAN-Adresse
## hinzufügen und „Änderungen anwenden“; Test im Gespräch (Notebook im Besprechungsraum öffnet Webseite).
## Modus „Automatisch“ = Bronze (Mailrelay verliert seine feste Adresse), Erlauben-Regel „alles“ = Falle,
## Fangfrage DNS. Fehlerbild: netz-outbound-nat. Koordinaten: Firewall im Serverschrank, Konsole am Stehpult.

const FRAGEN_537 := [
	{"id": "was", "frage": "Was geht im Besprechungsraum, was nicht?",
		"antwort": "Drucken und das NAS gehen, Webseiten laden nicht. Das Notebook hat eine 10.70er-Adresse, sagt Jonas.",
		"notiz": "Intern ok, Internet nicht; Adresse aus VLAN 70."},
	{"id": "jonas", "frage": "Was hat Jonas an der Firewall eingerichtet?",
		"antwort": "Schnittstelle BESPR, DHCP und eine Regel, die alles ins Internet erlaubt. „Genau wie beim Gästenetz“, sagt er.",
		"notiz": "Schnittstelle, DHCP, Regel vorhanden – was fehlt im Vergleich zum Gästenetz?"},
	{"id": "mailrelay", "frage": "Gibt es Besonderheiten bei der Firewall?",
		"antwort": "Das Mailrelay hat eine eigene öffentliche Adresse, damit unsere Mails nicht im Spam landen. Das hat der Dienstleister damals extra so eingestellt.",
		"notiz": "Mailrelay mit fester öffentlicher Adresse (1:1) – ausgehende NAT manuell."},
	# Fangfrage
	{"id": "dns", "falle": true, "frage": "Das ist bestimmt DNS – ich trage 8.8.8.8 ein.",
		"antwort": "Jonas sagt, nslookup klappt aber. Nur die Seiten laden nicht.",
		"notiz": "Falle: DNS funktioniert bereits."},
]

const ZEILEN_537 := [
	{"id": "fa", "text": "Auftrag: Besprechungsraum (VLAN 70) erreicht intern alles, aber kein Internet"},
	{"id": "befund", "text": "Befund: ausgehende NAT im Modus Manuell, keine Regel für 10.70.0.0/24; Pakete verlassen WAN mit privater Quelladresse"},
	{"id": "dns", "text": "DNS-Server im Besprechungsraum auf 8.8.8.8 gestellt"},
	{"id": "inst", "text": "Ausgehende NAT-Regel BESPR-Netz auf WAN-Adresse ergänzt und angewendet, Mailrelay-Regel unverändert"},
	{"id": "test1", "text": "Test: Notebook im Besprechungsraum öffnet Webseiten"},
	{"id": "kunde", "text": "Meister informiert: bei neuen Netzen im Modus Manuell immer eine ausgehende NAT-Regel anlegen"},
]

var modus := "manuell"
var regel := false
var vorgemerkt := false
var angewendet_modus := "manuell"
var angewendet_regel := false
var alles_erlaubt := false
var befund_log := false
var befund_nat := false
var test_ok := false


func _init() -> void:
	last_line = "Im neuen Besprechungsraum geht kein Internet. Jonas sagt, er hat alles eingerichtet. Schaust du an der Firewall?"


func auftrag_id() -> String:
	return "5.37"


func titel() -> String:
	return "Auftrag 5.37: „Besprechungsraum: Intern geht alles, Internet nicht“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_537


func ticket_zeilen() -> Array:
	return ZEILEN_537


func ticket_nr() -> String:
	return "#20261224-537"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat morgen den ersten Kundentermin im neuen Raum.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Firewall: Live-Protokoll", live], ["Firewall: NAT > Ausgehend", nat]]


func internet_ok() -> bool:
	return angewendet_modus == "automatisch" or angewendet_regel


func mailrelay_ok() -> bool:
	return angewendet_modus != "automatisch"


func _behoben() -> bool:
	return angewendet_regel and angewendet_modus == "manuell" and not alles_erlaubt


func live() -> void:
	Game.add_time(30, "netz")
	var t := "Firewall · Live-Protokoll (Filter: 10.70.0.23)\n\nZeit      Aktion  Schnittst.  Quelle               Ziel                 Proto\n"
	if internet_ok():
		var q := "203.0.113.10:51544"
		t += "09:%02d:11  Durchl. BESPR       10.70.0.23:51544     93.184.216.34:443    TCP\n09:%02d:11  Durchl. WAN         %s   93.184.216.34:443    TCP\n(Antworten kommen zurück)" % [int(game_time / 60) % 60, int(game_time / 60) % 60, q]
	else:
		t += "09:%02d:11  Durchl. BESPR       10.70.0.23:51544     93.184.216.34:443    TCP\n09:%02d:11  Durchl. WAN         10.70.0.23:51544     93.184.216.34:443    TCP\n09:%02d:14  Durchl. WAN         10.70.0.23:51544     93.184.216.34:443    TCP\n(keine Antworten)" % [int(game_time / 60) % 60, int(game_time / 60) % 60, int(game_time / 60) % 60]
		if not befund_log:
			befund_log = true
			log_event("Live-Protokoll: auf WAN mit Quelle 10.70.0.23 (nicht übersetzt)")
	Game.hud.show_dialog("Werkstatt-PC", t, [["NAT > Ausgehend", nat], ["Schließen", func(): Game.hud.close_dialog()]], "", "Firewall")


func nat() -> void:
	Game.add_time(30, "netz")
	if modus == "manuell" and not regel and not befund_nat:
		befund_nat = true
		log_event("NAT ausgehend: Manuell, keine Regel für 10.70.0.0/24")
	var t := "Firewall · NAT · Ausgehend\n\nModus: %s\n\n" % ("Automatische Erstellung ausgehender NAT-Regeln" if modus == "automatisch" else "Manuelle Erstellung ausgehender NAT-Regeln")
	if modus == "automatisch":
		t += "Automatische Regeln: LAN, GAST, KAMERA, BESPR -> WAN-Adresse\n(manuelle Regeln werden ignoriert – auch das Mailrelay)"
	else:
		t += "Schnittst.  Quelle            Port  Übersetzung\nWAN         10.20.0.25/32     25    203.0.113.12 (Mailrelay)\nWAN         10.20.0.0/24      *     WAN-Adresse\nWAN         10.30.0.0/24      *     WAN-Adresse\nWAN         10.50.0.0/24      *     WAN-Adresse"
		if regel:
			t += "\nWAN         10.70.0.0/24      *     WAN-Adresse"
	if vorgemerkt:
		t += "\n\nDie Konfiguration wurde geändert. Änderungen anwenden, damit sie wirksam werden."
	if alles_erlaubt:
		t += "\n\nRegeln BESPR: Erlauben any -> any (alle Protokolle)"
	var opts: Array = []
	if modus == "manuell" and not regel:
		opts.append(["Regel hinzufügen: WAN, Quelle BESPR-Netz (10.70.0.0/24), Übersetzung WAN-Adresse", _regel])
	if modus == "manuell":
		opts.append(["Modus: Automatische Erstellung", _modus.bind("automatisch")])
	else:
		opts.append(["Modus: Manuelle Erstellung", _modus.bind("manuell")])
	if not alles_erlaubt:
		opts.append(["Regel BESPR: alles erlauben (any -> any)", _alles])
	if vorgemerkt:
		opts.append(["Änderungen anwenden", _anwenden])
	opts.append(["Live-Protokoll", live])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Firewall")


func _regel() -> void:
	Game.add_time(60, "netz")
	regel = true
	vorgemerkt = true
	log_event("NAT ausgehend: Regel BESPR-Netz auf WAN-Adresse vorgemerkt")
	nat()


func _modus(m: String) -> void:
	Game.add_time(20, "netz")
	modus = m
	vorgemerkt = true
	log_event("NAT ausgehend: Modus %s vorgemerkt" % m)
	nat()


func _alles() -> void:
	Game.add_time(30, "netz")
	alles_erlaubt = true
	malus.append([-10, "Regel „alles erlauben“ für den Besprechungsraum – auch zu Server und Kameras."])
	log_event("Regel BESPR any -> any (Falle)")
	nat()


func _anwenden() -> void:
	Game.add_time(15, "netz")
	vorgemerkt = false
	angewendet_modus = modus
	angewendet_regel = regel and modus == "manuell"
	test_ok = false
	log_event("Firewall: Änderungen angewendet (%s%s)" % [modus, ", BESPR-Regel" if angewendet_regel else ""])
	nat()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Jonas im Besprechungsraum eine Webseite öffnen lassen", webtest])
	if angewendet_modus == "automatisch":
		opts.append(["Testmail über das Mailrelay an ein externes Postfach senden", mailtest])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func webtest() -> void:
	Game.add_time(60, "netz")
	if internet_ok():
		last_line = "Jonas: „Die Startseite lädt, das Videomeeting geht auch.“"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Webtest Besprechungsraum: geht")
	else:
		last_line = "Jonas: „Zeitüberschreitung. Der Browser dreht sich und gibt dann auf.“"
		log_event("Webtest Besprechungsraum: Zeitüberschreitung")
	talk_customer()


func mailtest() -> void:
	Game.add_time(60, "netz")
	last_line = "Die Testmail kommt beim externen Postfach im Spam an: „SPF fail – 203.0.113.10 ist nicht berechtigt“."
	log_event("Mailtest: Mailrelay sendet über die falsche Adresse (SPF fail)")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (ausgehende NAT bei neuen Netzen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also braucht jedes neue Netz auch eine NAT-Regel, weil wir wegen dem Mailrelay auf Handbetrieb sind. Kommt auf Jonas' Checkliste."
	log_event("Meister informiert (NAT bei neuen Netzen)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_log and befund_nat and asked.has("jonas")


func admin_ziel() -> String:
	if not befund_log:
		return "Stehpult: Firewall, Live-Protokoll"
	if not befund_nat:
		return "Firewall: NAT > Ausgehend"
	if not regel or modus != "manuell":
		return "NAT: Regel für das BESPR-Netz hinzufügen (Modus Manuell lassen)"
	if vorgemerkt:
		return "Firewall: Änderungen anwenden"
	if not test_ok:
		return "Gespräch: Jonas eine Webseite öffnen lassen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_log:
		return "Kommt das Paket raus, aber keine Antwort zurück? Achte auf die Quelladresse auf der WAN-Seite."
	return "Im manuellen Modus übersetzt die Firewall nur Netze mit eigener Regel. Automatik würde die Sonderregel des Mailrelays verwerfen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"dns":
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
	var bronze: bool = internet_ok()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Besprechungsraum kommt ins Internet"],
		[_behoben(), "Eigene NAT-Regel angewendet, Modus Manuell und Mailrelay bleiben, keine Regel „alles“"],
		[test_ok, "Funktionstest: Webseite im Besprechungsraum"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: unübersetzte Quelladresse und fehlende Regel belegt"],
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
	var s := "Fragen: was geht (intern ja, Internet nein), was hat Jonas eingerichtet (wie beim Gästenetz), Besonderheiten (Mailrelay mit fester Adresse). Kein DNS-Umbau. "
	s += "Firewall: Live-Protokoll – auf WAN mit Quelle 10.70.0.23, keine Antwort. NAT > Ausgehend: Manuell, keine Regel für 10.70.0.0/24. "
	s += "Regel BESPR-Netz auf WAN-Adresse hinzufügen, anwenden (nicht auf Automatik stellen, sonst verliert das Mailrelay seine Adresse). Webtest, Ticket, Meister informieren."
	return s
