class_name Fall546
extends FallAdmin
## Auftrag 5.46: „Nach dem Firewall-Tausch holen sich die Telefone keine Konfiguration“ – Beim Umzug auf die neue
## Firewall wurde der DHCP-Bereich TELEFON (VLAN 60, 10.60.0.100–199) neu angelegt, aber ohne Option 66 (TFTP-Server
## der Telefonanlage 10.60.0.5). Die Telefone bekommen eine Adresse, finden ihre Konfiguration nicht und zeigen
## „Kein Dienst“. Methode: Telefon-Display im Gespräch, Firewall über den Werkstatt-PC: Live-Protokoll (DHCPREQUEST
## fordert Option 66/150 an), DHCPv4 TELEFON (Option 66 fehlt), alte Konfigurationssicherung (Option 66 = 10.60.0.5),
## Option 66 eintragen und „Anwenden“; Telefone neu starten, Testanruf. Notlösung: TFTP-Server am Telefon von Hand
## (nur ein Telefon, Bronze). Falle: alle Telefone auf feste Adressen (−5). Fangfrage: Telefone defekt.
## Fehlerbild: net-dhcp-option66. Koordinaten: Werkstatt-PC WB2 (Firewall), Telefone im Gespräch.
const FRAGEN_546 := [
	{"id": "was", "frage": "Was zeigen die Telefone an?",
		"antwort": "Oben steht „Kein Dienst“, und beim Start kurz „Konfiguration laden …“. Alle sechs Apparate, nicht nur einer.",
		"notiz": "Alle Telefone: Kein Dienst, Konfiguration fehlt."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit heute früh. Gestern Abend hat Jonas mit dir die neue Firewall eingebaut.",
		"notiz": "Seit dem Firewall-Tausch."},
	{"id": "anlage", "frage": "Wo steht die Telefonanlage?",
		"antwort": "Im Rack, die hat die Adresse 10.60.0.5. Die Telefone holen sich da ihre Einstellungen.",
		"notiz": "Telefonanlage/TFTP 10.60.0.5."},
	# Fangfrage
	{"id": "defekt", "falle": true, "frage": "Sechs Telefone auf einmal kaputt? Ich bestelle neue.",
		"antwort": "Die gingen gestern Abend noch alle. Das glaube ich nicht.",
		"notiz": "Falle: Telefone sind in Ordnung."},
]

const ZEILEN_546 := [
	{"id": "fa", "text": "Auftrag: Telefone zeigen nach dem Firewall-Tausch „Kein Dienst“"},
	{"id": "befund", "text": "Befund: DHCP TELEFON ohne Option 66, Telefone fordern sie an, alte Konfiguration: 10.60.0.5"},
	{"id": "defekt", "text": "Telefone getauscht"},
	{"id": "inst", "text": "DHCP TELEFON: Option 66 = 10.60.0.5 eingetragen und angewendet"},
	{"id": "test1", "text": "Test: Telefone neu gestartet, Konfiguration geladen, Testanruf"},
	{"id": "kunde", "text": "Meister informiert: DHCP-Optionen beim Umzug mitnehmen"},
]

var opt66 := ""
var opt66_neu := ""
var hand := false
var fest := false
var neu_gestartet := false
var befund_tel := false
var befund_log := false
var befund_dhcp := false
var befund_alt := false
var test_ok := false


func _init() -> void:
	last_line = "Alle Telefone zeigen „Kein Dienst“. Seit der neuen Firewall. Wir sind telefonisch nicht erreichbar – bitte schnell!"


func auftrag_id() -> String:
	return "5.46"


func titel() -> String:
	return "Auftrag 5.46: „Nach dem Firewall-Tausch holen sich die Telefone keine Konfiguration“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_546


func ticket_zeilen() -> Array:
	return ZEILEN_546


func ticket_nr() -> String:
	return "#20261225-546"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat gestern mit Jonas die neue Firewall eingebaut.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Firewall > Live-Protokoll (TELEFON)", live_log], ["Firewall > Dienste > DHCPv4 > TELEFON", dhcp_seite], ["Firewall > System > Konfiguration > Sicherung (alte Firewall)", alte_sicherung]]


## Bekommen die Telefone beim nächsten Start ihre Konfiguration?
func tftp_ok() -> bool:
	return opt66 == "10.60.0.5"


func live_log() -> void:
	Game.add_time(15, "netz")
	if not befund_log:
		befund_log = true
		log_event("Live-Protokoll: Telefone fordern Option 66/150")
	var t := "Live-Protokoll · Schnittstelle TELEFON\n\n07:58:12  DHCPDISCOVER von 00:0e:71:22:4b:01 (KT-200) – Parameter-Anfrage: 1,3,6,15,42,66,150\n07:58:12  DHCPOFFER 10.60.0.101 an 00:0e:71:22:4b:01 – Optionen: 1,3,6,51\n07:58:15  TFTP: keine Anfrage von 10.60.0.101 (TFTP-Server unbekannt)\n07:58:30  DHCPDISCOVER von 00:0e:71:22:4b:02 (KT-200) – Parameter-Anfrage: 1,3,6,15,42,66,150"
	Game.hud.show_dialog("Werkstatt-PC", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Firewall")


func dhcp_seite() -> void:
	Game.add_time(15, "netz")
	if not befund_dhcp:
		befund_dhcp = true
		log_event("DHCPv4 TELEFON: Option 66 %s" % (opt66 if opt66 != "" else "leer"))
	var t := "Dienste > DHCPv4 > TELEFON\n\nBereich: 10.60.0.100 – 10.60.0.199\nGateway: 10.60.0.1    DNS: 10.60.0.1\nTFTP-Server (Option 66): %s" % (opt66 if opt66 != "" else "(leer)")
	if opt66_neu != opt66:
		t += "\n\nVorgemerkt: Option 66 = %s – noch nicht angewendet." % opt66_neu
	var opts: Array = []
	opts.append(["Option 66: 10.60.0.5 vormerken", _setzen.bind("10.60.0.5")])
	opts.append(["Option 66: 10.20.0.5 vormerken", _setzen.bind("10.20.0.5")])
	if opt66_neu != opt66:
		opts.append(["Anwenden", _anwenden])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Firewall")


func _setzen(w: String) -> void:
	Game.add_time(10, "netz")
	opt66_neu = w
	dhcp_seite()


func _anwenden() -> void:
	Game.add_time(10, "netz")
	opt66 = opt66_neu
	neu_gestartet = false
	test_ok = false
	log_event("Option 66 = %s angewendet" % opt66)
	dhcp_seite()


func alte_sicherung() -> void:
	Game.add_time(20, "netz")
	if not befund_alt:
		befund_alt = true
		log_event("Alte Sicherung: Option 66 = 10.60.0.5")
	var t := "Sicherung der alten Firewall (config-fw-alt.xml), Abschnitt dhcpd/telefon\n\n<range><from>10.60.0.100</from><to>10.60.0.199</to></range>\n<gateway>10.60.0.1</gateway>\n<tftp>10.60.0.5</tftp>\n<numberoptions><item><number>66</number><value>10.60.0.5</value></item></numberoptions>"
	Game.hud.show_dialog("Werkstatt-PC", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Firewall")


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Telefon am Tresen: Display und Netzwerkinfo ansehen", telefon_ansehen])
	opts.append(["Alle Telefone neu starten (Strom kurz ziehen), Testanruf", neustart_test])
	if not hand:
		opts.append(["Am Telefon am Tresen den TFTP-Server von Hand eintragen", _hand])
	if not fest:
		opts.append(["Alle Telefone auf feste Adressen mit TFTP-Server umstellen", _fest])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func telefon_ansehen() -> void:
	Game.add_time(30, "sicht")
	if not befund_tel:
		befund_tel = true
		log_event("Telefon: Adresse da, TFTP-Server leer")
	last_line = "KT-200: „Kein Dienst“. Netzwerk: IP 10.60.0.104, Gateway 10.60.0.1, TFTP-Server: %s." % ("10.60.0.5" if tftp_ok() and neu_gestartet else ("10.60.0.5 (von Hand)" if hand else "– (nicht zugewiesen)"))
	talk_customer()


func neustart_test() -> void:
	Game.add_time(120, "sicht")
	neu_gestartet = true
	if tftp_ok():
		last_line = "Alle sechs Telefone: „Konfiguration geladen“, Nebenstellen 21–26 angemeldet. Testanruf zum Tresen klingelt."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Test: alle Telefone angemeldet")
	elif opt66 != "":
		last_line = "Die Telefone fragen jetzt %s – da antwortet niemand. „Kein Dienst“." % opt66
	elif hand:
		last_line = "Das Telefon am Tresen ist angemeldet. Die anderen fünf zeigen weiter „Kein Dienst“."
	else:
		last_line = "Nach dem Neustart wieder: „Konfiguration laden …“ und dann „Kein Dienst“."
	talk_customer()


func _hand() -> void:
	Game.add_time(60, "sicht")
	hand = true
	log_event("TFTP-Server am Tresentelefon von Hand")
	last_line = "Tresentelefon: Admin-Menü, TFTP-Server 10.60.0.5 eingetragen. Die anderen fünf Apparate stehen im Lager und in der Werkstatt."
	talk_customer()


func _fest() -> void:
	Game.add_time(300, "sicht")
	if not fest:
		fest = true
		malus.append([-5, "Sechs Telefone von Hand auf feste Adressen – bei der nächsten Änderung muss wieder jeder Apparat angefasst werden."])
		log_event("Telefone auf feste Adressen (Falle)")
	last_line = "Nach einer Viertelstunde Tipperei an sechs Telefonen sind alle mit fester Adresse und TFTP-Server eingerichtet."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (DHCP-Option 66 nachgetragen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Die Option stand also nur in der alten Firewall. Ich nehme das in die Umzugs-Checkliste auf."
	log_event("Meister informiert (Option 66)")
	talk_customer()


func _behoben() -> bool:
	return tftp_ok() and not fest


func _ursache_bekannt() -> bool:
	return befund_tel and befund_dhcp and befund_log


func admin_ziel() -> String:
	if not befund_tel:
		return "Gespräch: Telefon am Tresen ansehen"
	if not befund_log:
		return "Firewall: Live-Protokoll TELEFON"
	if not befund_dhcp:
		return "Firewall: DHCPv4 TELEFON"
	if not tftp_ok():
		return "Option 66 = 10.60.0.5 (alte Sicherung), Anwenden"
	if not test_ok:
		return "Gespräch: Telefone neu starten, Testanruf"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_dhcp:
		return "Adresse da, Konfiguration nicht. Woher wissen Telefone, wo ihr Konfigurationsserver steht? (DHCP-Optionen)"
	return "Option 66 (TFTP-Server) fehlt im neuen DHCP-Bereich. Wert aus der alten Sicherung übernehmen, anwenden, Telefone neu starten."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"defekt":
			return false
		"inst":
			return tftp_ok()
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
	var bronze: bool = tftp_ok() or hand or fest
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and befund_alt and asked.has("anlage") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Mindestens ein Telefon hat wieder Dienst"],
		[_behoben(), "Option 66 per DHCP, alle Telefone automatisch"],
		[test_ok, "Funktionstest: Neustart und Testanruf"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Telefon, Live-Protokoll und DHCP-Bereich belegt"],
		[befund_alt and asked.has("anlage"), "Wert aus der alten Sicherung belegt, Anlage erfragt"],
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
	var s := "Fragen: was (alle Telefone kein Dienst), seit wann (Firewall-Tausch), wo steht die Anlage (10.60.0.5). Telefone sind nicht defekt. "
	s += "Telefon ansehen (IP da, TFTP-Server leer), Firewall: Live-Protokoll (Anfrage Option 66/150), DHCPv4 TELEFON (Option 66 leer), "
	s += "alte Sicherung (10.60.0.5), Option 66 = 10.60.0.5, Anwenden. Telefone neu starten, Testanruf, Ticket, Meister informieren."
	return s
