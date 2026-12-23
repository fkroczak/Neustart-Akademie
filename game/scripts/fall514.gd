class_name Fall514
extends FallAdmin
## Auftrag 5.14: „fs01 nur mit vollem Namen erreichbar“ – interner Auftrag: Meister Schröder hat den Etiketten-PC
## (Werkstatt-PC auf Werkbank 2) mit fester IPv4 10.20.0.40 eingerichtet, weil die Lizenz des Etikettenprogramms an
## die Adresse gebunden ist. Seitdem findet der PC „fs01“ nicht, „fs01.werkstatt.local“ und 10.20.0.10 gehen.
## Ursache: Bei fester IP liefert kein DHCP das DNS-Suffix werkstatt.local, Kurznamen bleiben ohne Suffix.
## Methode: ping fs01 / fs01.werkstatt.local / IP vergleichen, ipconfig /all (Suffix leer, DHCP Nein), Suffix mit
## `powershell Set-DnsClient -InterfaceAlias Ethernet -ConnectionSpecificSuffix werkstatt.local` setzen, ping fs01.
## Fallen: auf DHCP umstellen (Lizenz), Pfade auf die IP umschreiben (Fangfrage). Fehlerbild: net-dns-suffix.
## Koordinaten: Werkstatt-PC auf Werkbank 2 (Dose WB2-1).

const FEST_IP := "10.20.0.40"
const SUFFIX := "werkstatt.local"

const FRAGEN_514 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Das Etikettenprogramm findet seine Vorlagen auf \\\\fs01\\etiketten nicht. Am PC daneben geht alles.",
		"notiz": "Nur dieser PC: \\\\fs01 nicht erreichbar, Nachbar-PC in Ordnung."},
	{"id": "ip", "frage": "Hast du an dem PC etwas am Netzwerk eingestellt?",
		"antwort": "Ja, feste IP 10.20.0.40. Die Etikettenlizenz ist an die Adresse gebunden, das muss so bleiben.",
		"notiz": "Feste IPv4 10.20.0.40 ist Pflicht (Lizenz) – nicht auf DHCP umstellen."},
	{"id": "pfad", "frage": "Wo sind die Pfade im Etikettenprogramm eingetragen?",
		"antwort": "In jeder Vorlage steht \\\\fs01\\etiketten. Das sind über zweihundert.",
		"notiz": "Pfade bleiben auf \\\\fs01 – der Kurzname muss auflösen."},
	# Fangfrage
	{"id": "ip_pfad", "falle": true, "frage": "Dann tragen wir in den Vorlagen einfach \\\\10.20.0.10 ein.",
		"antwort": "Zweihundert Vorlagen von Hand? Und beim nächsten Serverumzug alles nochmal? Nein danke.",
		"notiz": "Falle: Pfade auf IP-Adressen umstellen."},
]

const ZEILEN_514 := [
	{"id": "fa", "text": "Auftrag: Etiketten-PC erreicht \\\\fs01 nicht (Kurzname)"},
	{"id": "befund", "text": "Befund: ping fs01 – Host nicht gefunden, fs01.werkstatt.local antwortet; ipconfig /all: feste IP, DNS-Suffix leer"},
	{"id": "dhcp", "text": "Netzwerkadapter auf DHCP umgestellt"},
	{"id": "inst", "text": "Verbindungsspezifisches DNS-Suffix werkstatt.local gesetzt (Set-DnsClient), feste IP bleibt"},
	{"id": "test1", "text": "Test: ping fs01 antwortet von 10.20.0.10"},
	{"id": "kunde", "text": "Meister informiert: bei fester IP DNS-Suffix immer mit eintragen"},
]

var befund_kurz := false
var befund_fqdn := false
var befund_ipconfig := false
var test_ok := false
var dhcp_an := false


func _init() -> void:
	last_line = "Moin! Der Etiketten-PC auf Werkbank 2 findet fs01 nicht – mit vollem Namen schon. Kannst du da mal schauen?"


func auftrag_id() -> String:
	return "5.14"


func titel() -> String:
	return "Auftrag 5.14: „fs01 nur mit vollem Namen erreichbar“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_514


func ticket_zeilen() -> Array:
	return ZEILEN_514


func ticket_nr() -> String:
	return "#20261223-514"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat den Etiketten-PC selbst mit fester IP eingerichtet.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "etiketten"
	pc.ip_fest = FEST_IP
	pc.suffix_fest = ""
	return pc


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


func _suffix() -> String:
	return str(FensterCmd.ip_daten(Game.pc).get("suffix", ""))


func ping_name(ziel: String, aufgeloest: bool, art: String) -> void:
	if ziel == "fs01":
		if not aufgeloest and not befund_kurz:
			befund_kurz = true
			log_event("ping fs01: Host nicht gefunden")
		elif aufgeloest and art == "server" and _behoben() and not test_ok:
			test_ok = true
			log_event("Test: ping fs01 antwortet (Suffix %s)" % _suffix())
	elif ziel == "fs01.werkstatt.local" and aufgeloest and not befund_fqdn:
		befund_fqdn = true
		log_event("ping fs01.werkstatt.local: Antwort von 10.20.0.10")


func ipconfig_ausgefuehrt(d: Dictionary) -> void:
	if d.get("statisch", false) and str(d.get("suffix", "")) == "" and not befund_ipconfig:
		befund_ipconfig = true
		log_event("ipconfig: feste IP %s, DNS-Suffix leer" % d.get("ip", ""))


func ip_geaendert(neu: String) -> void:
	test_ok = false
	if neu == "" and not dhcp_an:
		dhcp_an = true
		malus.append([-15, "Auf DHCP umgestellt: Die Etikettenlizenz ist an 10.20.0.40 gebunden."])


## PowerShell: Get-DnsClient und Set-DnsClient (Verbindungssuffix) über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var c := str(args[0]).to_lower()
	Game.add_time(5, "netz")
	if c == "get-dnsclient":
		return "\nInterfaceAlias               Interface ConnectionSpecificSuffix  RegisterThisConn UseSuffixWhen\n                             Index                               ectionsAddress   Registering\n--------------               --------- ------------------------  ---------------- -------------\nEthernet                            12 %-25s True             False\nLoopback Pseudo-Interface 1          1                           True             False" % _suffix()
	if c == "set-dnsclient":
		var alias := ""
		var suffix = null
		for i in range(1, args.size() - 1):
			var a := str(args[i]).to_lower()
			if a == "-interfacealias":
				alias = str(args[i + 1]).replace("\"", "")
			elif a == "-connectionspecificsuffix":
				suffix = str(args[i + 1]).replace("\"", "")
		if alias.to_lower() != "ethernet":
			return "Set-DnsClient : Für den Parameter \"InterfaceAlias\" wurde kein Objekt mit dem Wert \"%s\" gefunden." % alias
		if suffix == null:
			return "Set-DnsClient : Es wurde kein Parameter angegeben, der geändert werden soll (z. B. -ConnectionSpecificSuffix)."
		Game.pc.suffix_fest = suffix
		test_ok = false
		Game.add_time(10)
		log_event("Set-DnsClient: Suffix „%s“" % suffix)
		return ""
	return null


func _behoben() -> bool:
	return Game.pc.ip_fest == FEST_IP and _suffix() == SUFFIX


func _ursache_bekannt() -> bool:
	return befund_kurz and befund_fqdn and befund_ipconfig


func informieren_text() -> String:
	return "Meister informieren (bei fester IP DNS-Suffix eintragen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Das Suffix hat sonst der DHCP mitgeliefert? Gut zu wissen – nächstes Mal trag ich es gleich ein."
	log_event("Meister informiert (DNS-Suffix bei fester IP)")
	talk_customer()


func admin_ziel() -> String:
	if not befund_kurz:
		return "cmd: ping fs01, ping fs01.werkstatt.local, ping 10.20.0.10 vergleichen."
	if not befund_ipconfig:
		return "ipconfig /all: DHCP, DNS-Suffix?"
	if not _behoben():
		return "Suffix setzen: powershell Set-DnsClient -InterfaceAlias Ethernet -ConnectionSpecificSuffix werkstatt.local"
	if not test_ok:
		return "Prüfen: ping fs01"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_kurz:
		return "Geht der volle Name, aber nicht der kurze? Dann fehlt das angehängte DNS-Suffix."
	if not _behoben():
		return "Per DHCP kommt das Suffix werkstatt.local mit, bei fester IP nicht. Set-DnsClient setzt es – die IP bleibt."
	return "ping fs01 – jetzt mit Antwort?"


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"dhcp":
			return dhcp_an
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
	var bronze: bool = _behoben() or (dhcp_an and Game.pc.ip_fest == "")
	var silver: bool = _behoben() and not dhcp_an and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "fs01 per Kurzname erreichbar"],
		[_behoben() and not dhcp_an, "Feste IP 10.20.0.40 bleibt, Suffix werkstatt.local gesetzt"],
		[test_ok, "Funktionstest: ping fs01"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Änderung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Kurzname/FQDN verglichen, ipconfig /all belegt"],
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
	var s := "Fragen: was geht nicht (\\\\fs01), was eingestellt (feste IP wegen Lizenz), wo stehen die Pfade (\\\\fs01 in allen Vorlagen). Pfade nicht auf IP umschreiben. "
	s += "cmd: ping fs01 – nicht gefunden; ping fs01.werkstatt.local und ping 10.20.0.10 – Antwort. ipconfig /all: DHCP Nein, DNS-Suffix leer. "
	s += "powershell Set-DnsClient -InterfaceAlias Ethernet -ConnectionSpecificSuffix werkstatt.local (feste IP bleibt), ping fs01 – Antwort. Ticket, Meister informieren."
	return s
