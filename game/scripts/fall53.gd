class_name Fall53
extends FallAdmin
## Auftrag 5.3: „Keine IP-Adresse (169.254…)“ – interner Auftrag: Der neue Werkstatt-PC auf Werkbank 3 hat Link,
## bekommt aber nur eine APIPA-Adresse. Der DHCP-Bereich des Werkstatt-VLANs auf der Firewall (10.20.0.50–60,
## 11 Adressen) ist mit Leases von Kunden-PCs belegt (Lease-Dauer 8 Tage). Methode: ipconfig (169.254 = kein
## DHCP), Link/VLAN prüfen, ipconfig /renew (Zeitlimit), Firewall-Weboberfläche vom Werkstatt-PC am Stehpult:
## Bereich voll; Bereich erweitern (feste Adressen .1/.10/.20 außerhalb lassen), /renew, ping. Falle: feste IP
## „auf gut Glück“. Fehlerkatalog: net-dhcp-voll. Koordinaten: PC am Stellplatz von Werkbank 3.

const FRAGEN_53 := [
	{"id": "was", "frage": "Was genau passiert am neuen PC?",
		"antwort": "Kein Netz. Unten rechts steht „Kein Internetzugriff“, obwohl das Kabel steckt.",
		"notiz": "Neuer Werkstatt-PC auf WB3: Kabel steckt, aber kein Netzwerkzugriff."},
	{"id": "andere", "frage": "Geht es an den anderen Plätzen?",
		"antwort": "Ja, die alten PCs laufen. Nur der neue nicht. Letzte Woche waren auch viele Kundengeräte hier.",
		"notiz": "Bestehende Geräte gehen (haben Leases), neue Geräte nicht: Verdacht DHCP-Bereich erschöpft."},
	{"id": "fest", "frage": "Hat der PC eine feste IP-Adresse?",
		"antwort": "Nein, das macht doch alles automatisch die Firewall, oder?",
		"notiz": "PC bezieht die Adresse per DHCP von der Firewall (10.20.0.1)."},
	# Fangfrage
	{"id": "statisch", "falle": true, "frage": "Ich trage einfach eine feste IP wie 10.20.0.57 ein, dann läuft er sofort, okay?",
		"antwort": "Und wenn die schon ein anderes Gerät hat?",
		"notiz": "Falle: Feste Adressen nur außerhalb des DHCP-Bereichs und dokumentiert. Eine zufällige IP aus dem Bereich führt zu Adresskonflikten."},
]

const ZEILEN_53 := [
	{"id": "fa", "text": "Anfrage: neuer Werkstatt-PC auf Werkbank 3 ohne Netzwerkzugriff"},
	{"id": "befund", "text": "Befund: APIPA 169.254.81.23, Link und VLAN 20 ok; DHCP-Bereich 10.20.0.50–60 mit 11 von 11 Leases voll"},
	{"id": "fest", "text": "Feste IP-Adresse 10.20.0.57 am PC eingetragen"},
	{"id": "nic", "text": "Netzwerkkarte getauscht"},
	{"id": "inst", "text": "DHCP-Bereich Werkstatt auf 10.20.0.50–150 erweitert (feste Adressen außerhalb)"},
	{"id": "test1", "text": "Test: ipconfig /renew – 10.20.0.61, ping fs01 erfolgreich"},
	{"id": "kunde", "text": "Werkstattleitung informiert: Kunden-PCs gehören ins Quarantäne-VLAN, Bereich größer"},
]

var befund_ip := false     ## ipconfig mit APIPA-Adresse gesehen
var dhcp_gelesen := false  ## DHCP-Seite der Firewall bei vollem Bereich gelesen
var nachher := false       ## ping fs01 mit DHCP-Adresse
var konflikt := false


func _init() -> void:
	last_line = "Moin! Der neue PC auf Werkbank 3 will nicht ins Netz. Das Kabel steckt aber."


func auftrag_id() -> String:
	return "5.3"


func titel() -> String:
	return "Auftrag 5.3: „Keine IP-Adresse (169.254…)“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_53


func ticket_zeilen() -> Array:
	return ZEILEN_53


func ticket_nr() -> String:
	return "#20261222-53"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der neue PC auf Werkbank 3 kommt nicht ins Netz.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	ad_geoeffnet_flag = true
	var b: Workbench = Game.benches[2]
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
	if Game.net:
		Game.net.dhcp = WerkstattDHCP.voll_belegt()
		var rk: ServerRack = Game.net.rack
		var n := int(b.duct.jacks[0].get_meta("panel"))
		if rk and rk.panel[n - 1].plug == null and rk.switch_ports[n - 1].plug == null:
			rk._cable(rk.panel[n - 1], rk.switch_ports[n - 1], Color(0.15, 0.35, 0.8), 0.35)


func _exit_tree() -> void:
	super()
	if Game.net:
		Game.net.dhcp = null


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir. Der neue PC steht auf Werkbank 3."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Der PC steht auf Werkbank 3, die Firewall erreichst du vom Werkstatt-PC am Stehpult." % ticket_nr())


func _dhcp() -> WerkstattDHCP:
	return Game.net.dhcp


func _behoben() -> bool:
	return _dhcp().meine >= 0 and int(Game.net.pc_status(Game.pc).get("vlan", 0)) == 20


func ipconfig_ausgefuehrt(d: Dictionary) -> void:
	if d.get("art", "") == "apipa" and not befund_ip:
		befund_ip = true
		log_event("ipconfig: 169.254.81.23 (APIPA) – kein DHCP")


func ping_ergebnis(art: String, erreichbar: bool) -> void:
	if art == "server" and erreichbar and _behoben():
		if not nachher:
			log_event("ping fs01: Antwort")
		nachher = true


func dhcp_konflikt(_n: int) -> void:
	if not konflikt:
		konflikt = true
		malus.append([-5, "DHCP-Bereich über feste Adressen gelegt (Gateway/Server) – Konfliktgefahr."])


## Seiten am Werkstatt-PC (Stehpult): Weboberfläche der Firewall.
func werkstatt_pc_optionen() -> Array:
	return [["Firewall-Weboberfläche (https://10.20.0.1): DHCP Werkstatt", firewall_dhcp]]


func firewall_dhcp() -> void:
	var d := _dhcp()
	add_time(40)
	if d.frei() <= 0 and not dhcp_gelesen:
		dhcp_gelesen = true
		log_event("Firewall: DHCP Werkstatt 10.20.0.%d–%d, %d von %d vergeben" % [d.start, d.ende, d.belegt(), d.groesse()])
	var t := "Firewall · Dienste · DHCPv4 · Werkstatt (VLAN 20)\n\n"
	t += "Bereich: %s – %s   (%d von %d vergeben, %d frei)\nLease-Dauer: 8 Tage   Gateway 10.20.0.1   DNS 10.20.0.1\n" % [d.ip_text(d.start), d.ip_text(d.ende), d.belegt(), d.groesse(), d.frei()]
	t += "Feste Adressen: 10.20.0.1 Firewall · 10.20.0.10 FS01 · 10.20.0.20 Drucker\n\nLeases:\n"
	var keys: Array = d.leases.keys()
	keys.sort()
	for n in keys:
		t += "  %s  %s  (noch %s)\n" % [d.ip_text(n), d.leases[n][0], d.leases[n][2]]
	var opts: Array = [
		["Bereich ändern: 10.20.0.50 – 10.20.0.150", func(): bereich(50, 150)],
		["Bereich ändern: 10.20.0.2 – 10.20.0.254", func(): bereich(2, 254)],
		["Schließen", func(): Game.hud.close_dialog()],
	]
	Game.hud.show_dialog("Werkstatt-PC · Firewall", t, opts, "", "Weboberfläche")


func bereich(s: int, e: int) -> void:
	var fehler := _dhcp().bereich_setzen(s, e)
	if fehler != "":
		Game.msg("Firewall: " + fehler)
	firewall_dhcp()


func _ursache_bekannt() -> bool:
	return dhcp_gelesen or _behoben()


func informieren_text() -> String:
	return "Hinweis: Kunden-PCs ins Quarantäne-VLAN, DHCP-Bereich erweitert"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Klar, Kundengeräte kommen ab jetzt an die Ports 17 bis 22. Danke!"
	log_event("Werkstattleitung informiert (DHCP-Bereich, Kunden-PCs ins VLAN 30)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was ist mit dem neuen PC?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 3 einschalten, am Bildschirm Platz nehmen."
	if not befund_ip and not _behoben():
		return "IP-Konfiguration prüfen: cmd > ipconfig."
	if not dhcp_gelesen and not _behoben():
		return "DHCP-Server prüfen: Werkstatt-PC am Stehpult > Firewall-Weboberfläche."
	if not _behoben():
		return "Bereich erweitern, dann am PC „ipconfig /renew“."
	if not nachher:
		return "Testen: ping fs01."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was genau, gehen andere Plätze, feste oder automatische Adresse?"
	if not befund_ip and not _behoben():
		return "169.254.x.x heißt: Der PC hat keinen DHCP-Server erreicht und sich selbst eine Adresse gegeben (APIPA)."
	if not dhcp_gelesen and not _behoben():
		return "Link und Port sind in Ordnung? Dann den DHCP-Server ansehen: Werkstatt-PC am Stehpult, Firewall-Weboberfläche."
	if not _behoben():
		return "Alle Adressen vergeben. Bereich erweitern, feste Adressen (.1, .10, .20) draußen lassen. Danach „ipconfig /renew“."
	return "Mit „ping fs01“ testen und das Ergebnis ins Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_ip and dhcp_gelesen
		"inst":
			return _dhcp().ende >= 150 and _dhcp().start == 50
		"test1":
			return nachher
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and nachher and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and befund_ip and dhcp_gelesen and doc.get("befund", false) and informed and in_time and not konflikt
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Neuer PC hat eine Adresse per DHCP"],
		[nachher, "Funktionstest: ping fs01 erfolgreich"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[befund_ip and dhcp_gelesen and doc.get("befund", false), "Sonderleistung: APIPA und vollen Bereich belegt und dokumentiert"],
		[not konflikt, "Feste Adressen außerhalb des DHCP-Bereichs gelassen"],
		[informed, "Werkstattleitung informiert"],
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
	var s := "Fragen: was genau, gehen andere Plätze, feste oder automatische Adresse? Keine feste IP auf Verdacht. "
	s += "PC auf Werkbank 3: „ipconfig“ zeigt 169.254.81.23 (APIPA), Link und Switch-Port sind grün; „ipconfig /renew“ endet mit Zeitlimit. "
	s += "Werkstatt-PC am Stehpult > Firewall > DHCP Werkstatt: 11 von 11 Adressen vergeben, meist alte Kunden-PCs (8 Tage Lease). Bereich auf 10.20.0.50–150 erweitern, feste Adressen außerhalb lassen. "
	s += "„ipconfig /renew“: 10.20.0.61, „ping fs01“: Antwort. Ticket, Meister: Kundengeräte gehören ins Quarantäne-VLAN (Ports 17–22)."
	return s
