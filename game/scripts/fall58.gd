class_name Fall58
extends FallAdmin
## Auftrag 5.8: „Server ja, Internet nein“ – interner Auftrag: Jonas hat den neuen Werkstatt-PC auf Werkbank 2 mit
## fester Adresse 10.20.0.58 eingerichtet (braucht der Lizenzserver) und als Standardgateway die .254 des alten
## Routers eingetragen. fs01 und Drucker gehen (gleiches Netz), ins Internet nicht: ping meldet „Zielhost nicht
## erreichbar“ von der eigenen Adresse, tracert endet am eigenen PC. Methode: ipconfig /all, ping intern/extern,
## tracert, Firewall-Schnittstellen (LAN 10.20.0.1), Gateway im IPv4-Dialog korrigieren, feste Adresse behalten.
## Falle: auf DHCP umstellen (Lizenzfreigabe hängt an der festen Adresse). Fehlerkatalog: net-gateway.
## Koordinaten: Werkstatt-PC am Stellplatz von Werkbank 2 an Dose WB2-1.

const ADRESSE := "10.20.0.58"
const FALSCH := "10.20.0.254"
const RICHTIG := "10.20.0.1"

const FRAGEN_58 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Der neue PC auf Werkbank 2 kommt auf den Server und druckt, aber Internet geht nicht. Keine Updates, kein Herstellerportal.",
		"notiz": "Intern ok (fs01, Drucker), Internet nicht: Problem auf dem Weg nach draußen, nicht am Kabel."},
	{"id": "konfig", "frage": "Wie wurde der PC eingerichtet?",
		"antwort": "Jonas hat die Adresse von Hand eingetragen, 10.20.0.58. Die braucht der Lizenzserver vom Diagnoseprogramm, der lässt nur diese Adresse durch.",
		"notiz": "Feste Adresse 10.20.0.58 von Hand: muss bleiben (Lizenzfreigabe)."},
	{"id": "router", "frage": "Was ist hier der Router ins Internet?",
		"antwort": "Früher hing ein Router mit der .254 an der Wand. Seit letztem Jahr macht das die Firewall im Schrank.",
		"notiz": "Alter Router .254 ist weg, Gateway ist die Firewall im Serverschrank."},
	# Fangfrage
	{"id": "dhcp", "falle": true, "frage": "Ich stelle einfach auf automatisch um, dann stimmt alles, okay?",
		"antwort": "Dann bekommt er doch eine andere Adresse, und der Lizenzserver sperrt das Diagnoseprogramm. Bitte nicht.",
		"notiz": "Falle: Die feste Adresse bleibt. Nur der falsche Eintrag wird korrigiert."},
]

const ZEILEN_58 := [
	{"id": "fa", "text": "Anfrage: Werkstatt-PC Werkbank 2 – Server und Drucker ja, Internet nein"},
	{"id": "befund", "text": "Befund: Standardgateway 10.20.0.254 (alter Router) eingetragen; ping/tracert ins Internet: Zielhost nicht erreichbar"},
	{"id": "dns", "text": "DNS-Server falsch eingetragen, korrigiert"},
	{"id": "inst", "text": "Standardgateway auf 10.20.0.1 (Firewall) korrigiert, feste Adresse 10.20.0.58 beibehalten"},
	{"id": "dhcp", "text": "Netzwerkadapter auf automatische Adresse (DHCP) umgestellt"},
	{"id": "test1", "text": "Test: ping und tracert ins Internet erfolgreich, fs01 weiter erreichbar"},
	{"id": "kunde", "text": "Werkstattleitung informiert: Gateway ist die Firewall 10.20.0.1, Netzdoku aktualisiert"},
]

var nachgestellt := false     ## Internet vorher: Zielhost nicht erreichbar gesehen
var tracert_vorher := false   ## tracert endet am eigenen PC
var fw_gelesen := false       ## Firewall-Schnittstellen angesehen
var nachher := false          ## Internet nach der Behebung erreichbar (ping oder tracert)
var server_nachher := false   ## fs01 nach der Behebung
var auf_dhcp := false         ## Falle: auf automatisch umgestellt


func _init() -> void:
	last_line = "Moin! Der neue PC auf Werkbank 2 kommt auf den Server, aber nicht ins Internet."


func auftrag_id() -> String:
	return "5.8"


func titel() -> String:
	return "Auftrag 5.8: „Server ja, Internet nein“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_58


func ticket_zeilen() -> Array:
	return ZEILEN_58


func ticket_nr() -> String:
	return "#20261222-58"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der neue PC auf Werkbank 2 kommt nicht ins Internet.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	pc.ip_fest = ADRESSE
	pc.gw_fest = FALSCH
	return pc


## Werkstatt-PC auf Werkbank 2 an Dose WB2-1 (Switch-Port 5, VLAN 20).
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


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir! Der PC auf Werkbank 2 ist an."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. PC auf Werkbank 2, Firewall-Oberfläche am Werkstatt-PC (Stehpult)." % ticket_nr())


func _pc() -> OfficePC:
	return Game.pc as OfficePC


func _behoben() -> bool:
	var d := FensterCmd.ip_daten(_pc())
	return d.get("art", "") == "dhcp" and FensterCmd.gateway_ok(d)


func _fest_ok() -> bool:
	return _pc().ip_fest == ADRESSE


func ping_ergebnis(art: String, erreichbar: bool) -> void:
	if art == "internet":
		if not erreichbar and not _behoben() and not nachgestellt:
			nachgestellt = true
			log_event("ping ins Internet: Zielhost nicht erreichbar")
		if erreichbar and _behoben() and not nachher:
			nachher = true
			log_event("ping ins Internet: Antwort")
	if art == "server" and erreichbar and _behoben() and not server_nachher:
		server_nachher = true
		log_event("ping fs01: Antwort")


func tracert_ausgefuehrt(art: String, ok: bool) -> void:
	if art != "internet":
		return
	if not ok and not _behoben() and not tracert_vorher:
		tracert_vorher = true
		nachgestellt = true
		log_event("tracert ins Internet: endet am eigenen PC (Zielhost nicht erreichbar)")
	if ok and _behoben() and not nachher:
		nachher = true
		log_event("tracert ins Internet: Ziel erreicht")


func gateway_geaendert(_gw: String) -> void:
	nachher = false
	server_nachher = false


func ip_geaendert(neu: String) -> void:
	nachher = false
	server_nachher = false
	if neu == "" and not auf_dhcp:
		auf_dhcp = true
		malus.append([-10, "Auf DHCP umgestellt: Der PC verliert seine feste Adresse, der Lizenzserver sperrt das Diagnoseprogramm."])


## Seiten am Werkstatt-PC (Stehpult): Weboberfläche der Firewall (OPNsense) mit den Schnittstellen.
func werkstatt_pc_optionen() -> Array:
	return [["Firewall (OPNsense) – Schnittstellen", firewall_seite]]


func firewall_seite() -> void:
	add_time(45)
	if not fw_gelesen:
		fw_gelesen = true
		log_event("Firewall: Schnittstellen angesehen (LAN 10.20.0.1)")
	var t := "OPNsense · Schnittstellen > Übersicht\n\n"
	t += "LAN (VLAN 20, Werkstatt)     10.20.0.1 / 24     aktiv\n"
	t += "GAESTE (VLAN 30)             10.30.0.1 / 24     aktiv\n"
	t += "MGMT (VLAN 99)               10.99.0.1 / 24     aktiv\n"
	t += "WAN                          198.51.100.2 / 30  aktiv, Gateway 198.51.100.1\n\n"
	t += "Feste Zuordnungen (Doku):\n10.20.0.10  fs01 (Server)\n10.20.0.20  Werkstatt-Laser\n10.20.0.58  Werkbank 2 – Diagnose-Lizenz freigegeben\n\n"
	t += "ARP-Tabelle LAN: 10.20.0.10, 10.20.0.20, 10.20.0.58 – keine Adresse 10.20.0.254 im Netz."
	Game.hud.show_dialog("Werkstatt-PC · Firewall", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Weboberfläche")


func _ursache_bekannt() -> bool:
	return nachgestellt or fw_gelesen


func informieren_text() -> String:
	return "Hinweis: Gateway ist die Firewall 10.20.0.1"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Die .254 gibt es gar nicht mehr? Dann schreibe ich das gleich in unsere Netzdoku. Danke!"
	log_event("Werkstattleitung informiert (Gateway 10.20.0.1, Netzdoku)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was geht nicht?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	if not _behoben() and not nachgestellt:
		return "Eingrenzen: ipconfig /all, ping fs01, ping ins Internet, tracert."
	if not _behoben():
		return "Den Weg nach draußen korrigieren: Netzwerkverbindungen (ncpa.cpl) > Eigenschaften (IPv4)."
	if not nachher:
		return "Testen: ping oder tracert ins Internet."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was geht, was nicht, wie wurde der PC eingerichtet, was ist der Router?"
	if not _behoben() and not nachgestellt:
		return "Intern geht, extern nicht: Schau dir in ipconfig /all das Standardgateway an und verfolge mit tracert den Weg ins Internet."
	if not _behoben():
		return "„Zielhost nicht erreichbar“ vom eigenen PC: Das Gateway %s antwortet nicht. Welche Adresse die Firewall im LAN hat, zeigt ihre Oberfläche am Werkstatt-PC." % FALSCH
	return "Mit „ping“ oder „tracert“ ins Internet testen und fs01 gegenprüfen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return nachgestellt
		"inst":
			return _behoben() and _fest_ok()
		"dhcp":
			return auf_dhcp and not _fest_ok()
		"test1":
			return nachher and server_nachher
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and (doc.get("inst", false) or doc.get("dhcp", false))
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _fest_ok() and nachher and server_nachher and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and nachgestellt and doc.get("befund", false) and (fw_gelesen or asked.has("router")) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Internet am PC auf Werkbank 2 erreichbar"],
		[_fest_ok(), "Feste Adresse 10.20.0.58 beibehalten (Lizenzfreigabe)"],
		[nachher and server_nachher, "Funktionstest: Internet und fs01 erreichbar"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[nachgestellt and doc.get("befund", false), "Sonderleistung: Fehlerbild mit ping/tracert belegt"],
		[fw_gelesen or asked.has("router"), "Richtiges Gateway geprüft (Firewall bzw. Nachfrage)"],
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
	var s := "Fragen: was geht (Server, Drucker) und was nicht (Internet), wie eingerichtet (feste Adresse 10.20.0.58 für die Lizenz), was ist der Router (Firewall, der alte .254 ist weg). "
	s += "ipconfig /all: Standardgateway 10.20.0.254. „ping fs01“: Antwort. Ping ins Internet: „Antwort von 10.20.0.58: Zielhost nicht erreichbar“, tracert endet am eigenen PC. "
	s += "Firewall-Oberfläche am Werkstatt-PC: LAN-Adresse 10.20.0.1, keine .254 im Netz. ncpa.cpl > Eigenschaften (IPv4): Gateway 10.20.0.1, feste Adresse bleibt. Nicht auf DHCP umstellen. "
	s += "ping/tracert ins Internet und fs01: Antwort. Ticket, Meister: Netzdoku aktualisieren."
	return s
