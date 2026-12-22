class_name Fall59
extends FallAdmin
## Auftrag 5.9: „PC hat plötzlich eine 192.168.178er-Adresse“ – interner Auftrag: Seit Mittag erreicht der Werkstatt-PC
## weder Server noch Internet. Jonas hat seinen privaten Heimrouter auf Werkbank 3 mit einem LAN-Port an die Dose
## WB3-1 (Switch-Port 9) gesteckt; dessen DHCP-Server ist schneller als die Firewall. Methode: ipconfig /all
## (DHCP-Server 192.168.178.1), Switch-Konsole (MAC-Tabelle, DHCP-Antworten an Port 9), Router abziehen,
## ipconfig /release und /renew, ping auf den Server; Vorbeugung: DHCP-Snooping (nur Port 24 vertrauenswürdig).
## Fallen: Switch neu starten, feste IP eintragen. Fehlerkatalog: netz-fremder-dhcp. Koordinaten: Router auf Werkbank 3.

const FRAGEN_59 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Seit Mittag kein Server und kein Internet. Bei Jonas am Laptop über WLAN geht komischerweise alles.",
		"notiz": "Kabel-PCs betroffen, nicht alle Geräte. Adresse am PC prüfen (ipconfig /all)."},
	{"id": "seit", "frage": "Was hat sich seit Mittag geändert?",
		"antwort": "Nichts, soweit ich weiß. Jonas hat in der Pause an Werkbank 3 irgendwas für seine Eltern eingerichtet.",
		"notiz": "Änderung an Werkbank 3 in der Mittagspause: Was hängt dort am Netz?"},
	{"id": "neustart", "frage": "Haben Sie den PC schon neu gestartet?",
		"antwort": "Zweimal. Danach war es genauso.",
		"notiz": "Neustart hilft nicht: Der PC bekommt die falsche Adresse immer wieder."},
	# Fangfrage
	{"id": "fest", "falle": true, "frage": "Ich trage einfach eine feste IP ein, dann ist Ruhe, okay?",
		"antwort": "Und die anderen PCs? Und der Drucker? Machst du das überall?",
		"notiz": "Falle: Eine feste IP umgeht nur das Symptom; der fremde DHCP-Server bleibt im Netz."},
]

const ZEILEN_59 := [
	{"id": "fa", "text": "Anfrage: Werkstatt-PC ohne Server und Internet seit Mittag"},
	{"id": "befund", "text": "Befund: IP 192.168.178.23 von fremdem DHCP-Server 192.168.178.1 (Heimrouter an Dose WB3-1, Switch-Port 9)"},
	{"id": "fest", "text": "Feste IP-Adresse am Werkstatt-PC eingetragen"},
	{"id": "inst", "text": "Heimrouter vom Netz getrennt, Lease am PC erneuert (ipconfig /release, /renew)"},
	{"id": "test1", "text": "Test: IP 10.20.0.57 von der Firewall, ping fs01 erfolgreich"},
	{"id": "snoop", "text": "Switch: DHCP-Snooping aktiviert, nur Uplink-Port 24 vertrauenswürdig"},
	{"id": "kunde", "text": "Meister und Jonas informiert: keine privaten Router ins Firmennetz"},
]

var router: HeimRouter = null
var router_kabel: Cable = null
var ip_gesehen := false     ## ipconfig mit fremder Lease gesehen
var konsole_gelesen := false
var nachher := false        ## ping auf den Server nach der Behebung erfolgreich
var snooping := false


func _init() -> void:
	last_line = "Moin! Der Werkstatt-PC kommt seit Mittag weder auf den Server noch ins Internet."


func auftrag_id() -> String:
	return "5.9"


func titel() -> String:
	return "Auftrag 5.9: „PC hat plötzlich eine 192.168.178er-Adresse“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_59


func ticket_zeilen() -> Array:
	return ZEILEN_59


func ticket_nr() -> String:
	return "#20261222-59"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der Werkstatt-PC hat seit Mittag kein Netz.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


## Werkstatt-PC auf Werkbank 2 an Dose WB2-1; Heimrouter auf Werkbank 3 an Dose WB3-1 (Switch-Port 9).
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
	var b3: Workbench = Game.benches[2]
	router = HeimRouter.new()
	b3.add_child(router)
	router.global_transform = b3.rest(0.25, 0.05, 0.0)
	router_kabel = b3.spawn_patch(null)
	router.lan.try_insert(router_kabel.plug_a)
	b3.duct.jacks[0].try_insert(router_kabel.plug_b)
	if Game.net:
		Game.net.fremd_lease = true
		Game.net.dhcp_snooping = false


func _exit_tree() -> void:
	super()
	if Game.net:
		Game.net.fremd_lease = false
		Game.net.dhcp_snooping = false


func on_os_started() -> void:
	super()
	if Game.net:
		Game.net.fremd_lease = Game.net.fremd_dhcp_aktiv()


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir! Der Werkstatt-PC steht auf Werkbank 2."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. PC auf Werkbank 2, Switch-Konsole am Werkstatt-PC (Stehpult)." % ticket_nr())


func _router_weg() -> bool:
	return Game.net != null and Game.net.fremd_dhcp_port() < 0


func _behoben() -> bool:
	return Game.net != null and not Game.net.fremd_lease and str(Game.pc.ip_fest) == ""


func ipconfig_ausgefuehrt(d: Dictionary) -> void:
	if d.get("fremd", false) and not ip_gesehen:
		ip_gesehen = true
		log_event("ipconfig: 192.168.178.23, Gateway und DHCP-Server 192.168.178.1 (fremdes Netz)")


func dhcp_erneuert(fremd: bool) -> void:
	log_event("ipconfig /renew: %s" % ("wieder 192.168.178.23 vom Heimrouter" if fremd else "10.20.0.57 von der Firewall"))


func ping_ergebnis(art: String, erreichbar: bool) -> void:
	if art == "server" and erreichbar and _behoben():
		if not nachher:
			log_event("ping fs01: Antwort von 10.20.0.10")
		nachher = true


func werkstatt_pc_optionen() -> Array:
	return [["Switch-Konsole (Konsolenkabel, seriell)", switch_konsole]]


func switch_konsole() -> void:
	add_time(60)
	var net: Netzwerk = Game.net
	var fp := net.fremd_dhcp_port()
	var t := "NetLine 24G · Konsole 115200 Baud\n\nNetLine# show mac address-table vlan 20\n"
	t += "Port 5:  02-4B-57-1A-3C-5E   (Werkstatt-PC)\nPort 24: 02-1C-0A-4E-0D-A0   (Firewall, Uplink)\n"
	if fp >= 0:
		t += "Port %d:  3C-A6-2F-71-08-D4   (Hersteller: Heimrouter)\n" % fp
	t += "\nNetLine# show ip dhcp snooping statistics\n"
	if net.dhcp_snooping:
		t += "DHCP-Snooping: aktiv · vertrauenswürdig: Port 24\n"
		if fp >= 0:
			t += "Verworfene DHCP-Server-Antworten auf Port %d: 23\n" % fp
	else:
		t += "DHCP-Snooping: deaktiviert\n"
		t += "DHCP-Server-Antworten (Offer/Ack) gesehen auf: Port 24 (10.20.0.1)%s\n" % ((", Port %d (192.168.178.1)" % fp) if fp >= 0 else "")
	if fp >= 0 and not konsole_gelesen:
		konsole_gelesen = true
		log_event("Switch-Konsole: zweiter DHCP-Server 192.168.178.1 an Port %d (Heimrouter)" % fp)
	var opts: Array = []
	if not net.dhcp_snooping:
		opts.append(["DHCP-Snooping für VLAN 20 aktivieren (Port 24 vertrauenswürdig)", snooping_an])
	opts.append(["Switch neu starten", switch_neustart])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC · Switch-Konsole", t, opts, "", "seriell")


func snooping_an() -> void:
	Game.net.dhcp_snooping = true
	snooping = true
	add_time(Peripherie.eingabe_zeit(40))
	log_event("Switch: DHCP-Snooping aktiviert (vertrauenswürdig: Port 24)")
	switch_konsole()


func switch_neustart() -> void:
	add_time(120)
	malus.append([-5, "Switch neu gestartet: Der fremde DHCP-Server bleibt im Netz."])
	log_event("Switch neu gestartet")
	Game.msg("Switch startet neu … der Heimrouter verteilt danach weiter seine Adressen.")
	Game.hud.close_dialog()


func _ursache_bekannt() -> bool:
	return konsole_gelesen or _router_weg()


func informieren_text() -> String:
	return "Hinweis: keine privaten Router ins Firmennetz"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Jonas' Router! Ich rede mit ihm. Und mit dem Snooping kann so etwas nicht noch mal passieren? Prima."
	log_event("Meister informiert (fremder DHCP-Server, keine privaten Router)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was geht nicht?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	if not ip_gesehen and not _behoben():
		return "Adresse am PC prüfen: cmd > ipconfig /all."
	if not _router_weg() and not Game.net.dhcp_snooping:
		return "Wer verteilt 192.168.178.x? Switch-Konsole am Werkstatt-PC (Stehpult), dann die Quelle finden."
	if not _behoben():
		return "Lease am PC erneuern: ipconfig /release, ipconfig /renew."
	if not nachher:
		return "Testen: ping fs01."
	return "Ticket [N], Meister informieren, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was genau, seit wann, was wurde geändert?"
	if not ip_gesehen and not _behoben():
		return "ipconfig /all: Welche Adresse, welches Gateway, welcher DHCP-Server? Im Werkstatt-VLAN ist 10.20.0.x richtig."
	if not konsole_gelesen and not _router_weg():
		return "Zwei DHCP-Server im selben Netz: Die Switch-Konsole (MAC-Tabelle, DHCP-Statistik) zeigt den Port des fremden."
	if not _router_weg():
		return "Port 9 ist die Dose WB3-1 auf Werkbank 3. Dort steht ein Heimrouter: Patchkabel abziehen."
	if not _behoben():
		return "Der PC hält die alte Lease. In cmd: ipconfig /release, dann ipconfig /renew."
	if not snooping:
		return "Damit das nicht wieder passiert: In der Switch-Konsole DHCP-Snooping aktivieren."
	return "ping fs01, dann Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return ip_gesehen and konsole_gelesen
		"fest":
			return str(Game.pc.ip_fest) != ""
		"inst":
			return _router_weg() and _behoben()
		"test1":
			return nachher
		"snoop":
			return Game.net.dhcp_snooping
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
	var silver: bool = bronze and _router_weg() and nachher and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var methode: bool = ip_gesehen and konsole_gelesen and doc.get("befund", false)
	var gold: bool = silver and methode and snooping and doc.get("snoop", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "PC hat wieder eine Adresse von der Firewall (10.20.0.x)"],
		[_router_weg(), "Heimrouter vom Firmennetz getrennt"],
		[nachher, "Funktionstest: ping fs01 erfolgreich"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[methode, "Sonderleistung: fremden DHCP-Server mit ipconfig und Switch-Konsole belegt"],
		[snooping and doc.get("snoop", false), "Sonderleistung: DHCP-Snooping als Vorbeugung"],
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
	var s := "Fragen: was (kein Server, kein Internet), seit wann (Mittag, Jonas an Werkbank 3). Keine feste IP als Pflaster. "
	s += "ipconfig /all: 192.168.178.23, Gateway und DHCP-Server 192.168.178.1 – ein fremder DHCP-Server. Switch-Konsole: MAC eines Heimrouters an Port 9, DHCP-Antworten auf Port 9. "
	s += "Port 9 = Dose WB3-1: Patchkabel am Heimrouter abziehen. Am PC ipconfig /release und /renew: 10.20.0.57 von der Firewall, ping fs01. "
	s += "Vorbeugung: DHCP-Snooping, nur der Uplink (Port 24) darf DHCP-Antworten senden. Ticket, Meister und Jonas informieren."
	return s
