class_name Fall56
extends FallAdmin
## Auftrag 5.6: „Keine Webseite, aber Ping auf IP geht“ – interner Auftrag: Azubi Jonas hat am Werkstatt-PC auf
## Werkbank 2 beim Testen einen DNS-Server fest eingetragen: 10.20.0.254, den alten Router, den es nicht mehr gibt.
## IP-Adresse kommt weiter per DHCP, Ping auf IP-Adressen geht, aber kein Name wird aufgelöst (weder fs01 noch
## Internet). Methode: Ping auf IP und Namen vergleichen, nslookup (Zeitüberschreitung, Server 10.20.0.254),
## ipconfig /all, IPv4-Eigenschaften: DNS automatisch beziehen; Test mit Namen intern (fs01) und extern.
## Falle: öffentlichen DNS-Server eintragen – Internet geht, interne Namen nicht. Fehlerbild: net-dns-fest.
## Koordinaten: Werkstatt-PC auf Werkbank 2 (Dose WB2-1).

const ALT := "10.20.0.254"

const FRAGEN_56 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Am PC auf Werkbank 2 lädt keine Webseite, und fs01 findet er auch nicht. Jonas sagt, ping auf eine IP-Adresse geht aber.",
		"notiz": "Namen gehen nicht (Web, fs01), Ping auf IP geht: Verbindung steht, Namensauflösung (DNS) prüfen."},
	{"id": "seit", "frage": "Seit wann, und hat jemand etwas geändert?",
		"antwort": "Seit gestern. Jonas hat da was am Netzwerkadapter ausprobiert, für seine Prüfungsvorbereitung.",
		"notiz": "Änderung am Netzwerkadapter durch Jonas: manuelle Einstellungen prüfen."},
	{"id": "andere", "frage": "Geht es an den anderen PCs?",
		"antwort": "Ja, alle anderen laufen normal.",
		"notiz": "Nur dieser PC: Netz und Firewall in Ordnung, Fehler am Client."},
	# Fangfrage
	{"id": "oeffentlich", "falle": true, "frage": "Ich trage einfach einen öffentlichen DNS-Server ein, die gehen immer – okay?",
		"antwort": "Und findet der dann auch unseren fs01 und den Drucker?",
		"notiz": "Falle: Ein öffentlicher DNS-Server kennt keine internen Namen. Im Firmennetz den internen DNS (per DHCP) nutzen."},
]

const ZEILEN_56 := [
	{"id": "fa", "text": "Meldung: Werkstatt-PC Werkbank 2 – keine Webseite, fs01 nicht gefunden; Ping auf IP geht"},
	{"id": "befund", "text": "Befund: nslookup Zeitüberschreitung, DNS-Server 10.20.0.254 (alter Router) fest eingetragen"},
	{"id": "oeff", "text": "Öffentlichen DNS-Server 203.0.113.53 eingetragen"},
	{"id": "inst", "text": "IPv4: DNS-Serveradresse wieder automatisch beziehen (DHCP liefert 10.20.0.1)"},
	{"id": "test1", "text": "Test: ping fs01 und ping auf einen Internet-Namen erfolgreich"},
	{"id": "kunde", "text": "Werkstattleitung informiert, mit Jonas besprochen: DNS nur per DHCP"},
]

var ip_ok := false          ## ping auf IP erfolgreich, während Namen nicht gingen
var name_fehlt := false     ## ping auf Namen: Host nicht gefunden
var ns_timeout := false
var befund_ipconfig := false
var test_intern := false
var test_extern := false
var oeffentlich := false


func _init() -> void:
	last_line = "Moin! Am PC auf Werkbank 2 geht keine Webseite. Jonas schwört, ping geht aber."


func auftrag_id() -> String:
	return "5.6"


func titel() -> String:
	return "Auftrag 5.6: „Keine Webseite, aber Ping auf IP geht“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_56


func ticket_zeilen() -> Array:
	return ZEILEN_56


func ticket_nr() -> String:
	return "#20261222-56"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Am PC auf Werkbank 2 lädt keine Webseite.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	pc.dns_fest = ALT
	return pc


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


func _dns() -> String:
	return str(FensterCmd.ip_daten(Game.pc).get("dns", ""))


func _kaputt() -> bool:
	return FensterCmd.dns_art(_dns()) == "keiner"


func ping_ergebnis(art: String, erreichbar: bool) -> void:
	if art == "internet" and erreichbar and _kaputt() and not ip_ok:
		ip_ok = true
		log_event("Ping auf IP-Adresse erfolgreich – Verbindung ins Internet steht")


func ping_name(ziel: String, aufgeloest: bool, art: String) -> void:
	if not aufgeloest:
		if _kaputt() and not name_fehlt:
			name_fehlt = true
			log_event("ping %s: Host nicht gefunden (Namensauflösung)" % ziel)
		return
	if FensterCmd.dns_art(_dns()) != "intern":
		return
	if art == "server":
		test_intern = true
	elif art == "internet":
		test_extern = true


func nslookup_ausgefuehrt(_name: String, t: String) -> void:
	if "timed out" in t and not ns_timeout:
		ns_timeout = true
		log_event("nslookup: Zeitüberschreitung, Server %s antwortet nicht" % _dns())


func ipconfig_ausgefuehrt(d: Dictionary) -> void:
	if d.get("dns", "") == ALT and not befund_ipconfig:
		befund_ipconfig = true


func dns_server_geaendert(neu: String) -> void:
	test_intern = false
	test_extern = false
	if neu == FensterCmd.DNS_OEFFENTLICH and not oeffentlich:
		oeffentlich = true
		malus.append([-10, "Öffentlichen DNS-Server eingetragen: interne Namen (fs01, Drucker) gehen nicht."])


func _behoben() -> bool:
	return FensterCmd.dns_art(_dns()) != "keiner"


func _sauber() -> bool:
	return Game.pc.dns_fest == "" and FensterCmd.dns_art(_dns()) == "intern"


func _ursache_bekannt() -> bool:
	return ns_timeout or befund_ipconfig


func informieren_text() -> String:
	return "Meister Schröder informieren (Ursache, mit Jonas besprechen)"


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "DNS also. Ich sag Jonas, er soll Testeinstellungen wieder zurückdrehen. Danke dir!"
	log_event("Werkstattleitung informiert (DNS fest eingetragen)")
	talk_customer()


func admin_ziel() -> String:
	if not (ns_timeout or befund_ipconfig):
		return "Am PC: ping auf IP und auf Namen vergleichen, nslookup, ipconfig /all."
	if not _sauber():
		return "ncpa.cpl > Eigenschaften (IPv4): DNS-Serveradresse automatisch beziehen."
	if not (test_intern and test_extern):
		return "Testen: ping fs01 und ping auf einen Internet-Namen."
	return "Dokumentieren [N], Meister Schröder Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not (ns_timeout or befund_ipconfig):
		return "Ping auf eine IP geht, auf einen Namen nicht? Dann steht die Leitung – es hakt an der Namensauflösung. nslookup und ipconfig /all zeigen den DNS-Server."
	if not _sauber():
		return "10.20.0.254 gibt es nicht mehr. In den IPv4-Eigenschaften (ncpa.cpl) „DNS-Serveradresse automatisch beziehen“ wählen – der DHCP liefert die Firewall 10.20.0.1."
	return "Teste intern (ping fs01) und extern (ping auf einen Internet-Namen)."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return ns_timeout or befund_ipconfig
		"oeff":
			return Game.pc.dns_fest == FensterCmd.DNS_OEFFENTLICH
		"inst":
			return _sauber()
		"test1":
			return test_intern and test_extern
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and (doc.get("inst", false) or doc.get("oeff", false))
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _sauber() and test_intern and test_extern and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and ip_ok and name_fehlt and (ns_timeout or befund_ipconfig) and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Namen werden wieder aufgelöst"],
		[_sauber(), "DNS automatisch (interner DNS per DHCP)"],
		[test_intern and test_extern, "Test: Name intern (fs01) und extern"],
		[doc_core, "Ticket: Meldung und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[ip_ok and name_fehlt, "Sonderleistung: Ping auf IP und auf Namen verglichen"],
		[(ns_timeout or befund_ipconfig) and doc.get("befund", false), "Befund mit nslookup/ipconfig belegt"],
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
	var s := "Fragen: was geht nicht, wer hat was geändert (Jonas am Adapter), andere PCs ok. Keinen öffentlichen DNS eintragen. "
	s += "Am PC: ping 203.0.113.10 geht, ping fs01 „Host nicht gefunden“ – Leitung steht, Namen nicht. nslookup: Zeitüberschreitung, Server 10.20.0.254; ipconfig /all: DNS-Server 10.20.0.254. "
	s += "ncpa.cpl > Eigenschaften (IPv4): DNS-Serveradresse automatisch beziehen. ping fs01 und ping auf einen Internet-Namen: Antwort. "
	s += "Ticket, Rückmeldung: Testeinstellungen zurückdrehen, DNS im Firmennetz per DHCP."
	return s
