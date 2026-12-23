class_name Fall513
extends FallAdmin
## Auftrag 5.13: „Ping geht, aber keine Webseite lädt“ – interner Auftrag: Der Werkstatt-PC auf Werkbank 2 kommt
## aus der aufgelösten Filiale Nord. Dort lief das Web über deren Proxyserver 10.40.0.8:3128, der in den
## Internetoptionen noch eingetragen ist. ping und nslookup auf www.teilekontor.de klappen, der Browser meldet
## ERR_PROXY_CONNECTION_FAILED. Methode: Schichten trennen (Name, ping, dann Browser), inetcpl.cpl >
## LAN-Einstellungen: Proxy aus, automatische Suche an, Seite neu laden. Falle: `netsh winhttp reset proxy`
## (betrifft nur Systemdienste, nicht den Browser), Fangfrage Netzwerkstack zurücksetzen. Fehlerbild: net-proxy-alt.
## Koordinaten: Werkstatt-PC auf Werkbank 2 (Dose WB2-1).

const ALT := "10.40.0.8:3128"

const FRAGEN_513 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Ich wollte beim Teilekontor Lüfter bestellen. Der Browser sagt „Keine Internetverbindung“. Jonas meint, ping geht aber.",
		"notiz": "Browser ohne Verbindung, ping geht: Netz und DNS prüfen, dann was nur den Browser betrifft (Proxy)."},
	{"id": "vorher", "frage": "Wo stand der PC vorher?",
		"antwort": "In der Filiale Nord, die haben wir letzten Monat aufgelöst. Da lief alles über deren Server.",
		"notiz": "PC aus Filiale Nord: Dort gab es einen Proxyserver – Einstellungen vom alten Standort prüfen."},
	{"id": "andere", "frage": "Gehen Webseiten an den anderen PCs?",
		"antwort": "Ja, überall sonst geht's.",
		"notiz": "Nur dieser PC: Firewall und Internetzugang in Ordnung, Fehler am Client."},
	# Fangfrage
	{"id": "reset", "falle": true, "frage": "Ich setze den kompletten Netzwerkstack zurück und starte neu, das hilft meistens.",
		"antwort": "Meistens? Ich hätte lieber gewusst, was es war, bevor du alles umwirfst.",
		"notiz": "Falle: Rundumschlag statt Diagnose. Ping geht – das Netz ist in Ordnung."},
]

const ZEILEN_513 := [
	{"id": "fa", "text": "Meldung: Werkstatt-PC Werkbank 2 – Browser ohne Verbindung, ping geht"},
	{"id": "befund", "text": "Befund: ping und nslookup www.teilekontor.de erfolgreich, Browser ERR_PROXY_CONNECTION_FAILED, Proxy 10.40.0.8:3128 (Filiale Nord) eingetragen"},
	{"id": "winhttp", "text": "WinHTTP-Proxy mit netsh zurückgesetzt – Browser geht wieder"},
	{"id": "inst", "text": "Internetoptionen: Proxyserver deaktiviert, automatische Suche der Einstellungen an"},
	{"id": "test1", "text": "Test: www.teilekontor.de lädt im Browser"},
	{"id": "kunde", "text": "Werkstattleitung informiert: weitere PCs aus Filiale Nord auf alten Proxy prüfen"},
]

var browser_fehler := false
var ping_ok := false
var ns_ok := false
var proxy_gesehen := false
var test_ok := false
var winhttp := false


func _init() -> void:
	last_line = "Moin! Am PC auf Werkbank 2 geht das Internet nicht. Also, ping schon, sagt Jonas. Kannst du mal schauen?"


func auftrag_id() -> String:
	return "5.13"


func titel() -> String:
	return "Auftrag 5.13: „Ping geht, aber keine Webseite lädt“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_513


func ticket_zeilen() -> Array:
	return ZEILEN_513


func ticket_nr() -> String:
	return "#20261223-513"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Am PC auf Werkbank 2 lädt keine Webseite.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	pc.proxy_an = true
	pc.proxy_adr = ALT
	pc.proxy_auto = false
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


func _behoben() -> bool:
	return not Game.pc.proxy_an


func browser_geoeffnet(ok: bool, fehler: String) -> void:
	if not ok and fehler == "ERR_PROXY_CONNECTION_FAILED" and not browser_fehler:
		browser_fehler = true
		log_event("Browser: ERR_PROXY_CONNECTION_FAILED")
	if ok and _behoben() and not test_ok:
		test_ok = true
		log_event("Test: www.teilekontor.de lädt im Browser")


func ping_name(ziel: String, aufgeloest: bool, art: String) -> void:
	if aufgeloest and art == "internet" and not _behoben() and not ping_ok:
		ping_ok = true
		log_event("ping %s: Name aufgelöst" % ziel)


func ping_ergebnis(art: String, erreichbar: bool) -> void:
	if art == "internet" and erreichbar and ping_ok and not _behoben():
		log_event("ping ins Internet erfolgreich – Netz und Gateway in Ordnung")


func nslookup_ausgefuehrt(_name: String, t: String) -> void:
	if "Name:" in t and not "timed out" in t and not ns_ok:
		ns_ok = true
		log_event("nslookup: Name wird aufgelöst (DNS in Ordnung)")


func proxy_gelesen(an: bool, adr: String) -> void:
	if an and not proxy_gesehen:
		proxy_gesehen = true
		log_event("Internetoptionen > LAN-Einstellungen: Proxyserver %s eingetragen" % adr)


func proxy_geaendert(an: bool, adr: String, auto: bool) -> void:
	test_ok = false
	log_event("LAN-Einstellungen: Proxy %s%s, automatische Suche %s" % ["an " if an else "aus", adr if an else "", "an" if auto else "aus"])


func cmd_eigen(prog: String, args: Array) -> Variant:
	var a := " ".join(args).to_lower()
	if prog in ["netsh", "netsh.exe"] and a.begins_with("winhttp"):
		Game.add_time(10, "netz")
		if "reset" in a:
			if not winhttp:
				winhttp = true
				log_event("netsh winhttp reset proxy (WinHTTP war schon direkt, Browser unverändert)")
			return "\nAktuelle WinHTTP-Proxyeinstellungen:\n\n    Direkter Zugriff (kein Proxyserver).\n"
		if "show" in a:
			return "\nAktuelle WinHTTP-Proxyeinstellungen:\n\n    Direkter Zugriff (kein Proxyserver).\n"
		if "import" in a:
			return "\nAktuelle WinHTTP-Proxyeinstellungen:\n\n    Proxyserver:  %s\n    Umgehungsliste:  (keine)\n" % Game.pc.proxy_adr if Game.pc.proxy_an else "\nAktuelle WinHTTP-Proxyeinstellungen:\n\n    Direkter Zugriff (kein Proxyserver).\n"
	return null


func _ursache_bekannt() -> bool:
	return proxy_gesehen


func informieren_text() -> String:
	return "Meister Schröder informieren (alter Proxy der Filiale Nord)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der alte Proxy aus Nord! Da stehen noch zwei PCs im Lager, die schau ich mir mit dir an. Danke!"
	log_event("Werkstattleitung informiert (alter Proxy der Filiale Nord, weitere PCs prüfen)")
	talk_customer()


func admin_ziel() -> String:
	if not browser_fehler:
		return "Am PC: Browser öffnen (Win+R www.teilekontor.de) und die Fehlermeldung lesen."
	if not (ping_ok or ns_ok):
		return "Schichten trennen: ping und nslookup auf www.teilekontor.de in cmd."
	if not proxy_gesehen and not _behoben():
		return "Was nur den Browser betrifft: Win+R inetcpl.cpl > LAN-Einstellungen."
	if not _behoben():
		return "Proxyserver deaktivieren, automatische Suche an, OK."
	if not test_ok:
		return "Test: Browser neu laden."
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
	if not (ping_ok or ns_ok):
		return "Von unten nach oben: Löst der Name auf (nslookup)? Antwortet das Ziel (ping)? Erst dann den Browser anschauen."
	if not _behoben():
		return "Name und ping gehen, nur der Browser nicht: Der Browser geht über einen Proxy, wenn einer eingetragen ist. Win+R inetcpl.cpl > Verbindungen > LAN-Einstellungen."
	return "Browser neu laden – lädt die Seite, ist der Fehler behoben."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return proxy_gesehen and browser_fehler and (ping_ok or ns_ok)
		"winhttp":
			return false
		"inst":
			return _behoben() and Game.pc.proxy_auto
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
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and test_ok and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and _doc_truth("befund", 0, false) and doc.get("befund", false) and asked.has("vorher") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Proxyserver der Filiale Nord entfernt"],
		[test_ok, "Test: Webseite lädt im Browser"],
		[doc_core and false_claims.is_empty(), "Ticket: Meldung und Lösung dokumentiert, keine falschen Angaben"],
		[_doc_truth("befund", 0, false) and doc.get("befund", false), "Sonderleistung: Schichten getrennt (ping/nslookup ok, Browser Proxyfehler) und belegt"],
		[asked.has("vorher"), "Vorgeschichte des PCs erfragt"],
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
	var s := "Fragen: was geht nicht (Browser, ping geht), wo stand der PC vorher (Filiale Nord mit Proxy), andere PCs (gehen). Kein Rundumschlag. "
	s += "Am PC: Browser zeigt ERR_PROXY_CONNECTION_FAILED. cmd: nslookup und ping www.teilekontor.de klappen – Netz und DNS sind in Ordnung. "
	s += "Win+R inetcpl.cpl > LAN-Einstellungen: Proxy 10.40.0.8:3128 ist eingetragen. Haken raus, automatische Suche an, OK. "
	s += "netsh winhttp betrifft nur Systemdienste, nicht den Browser. Test: Seite neu laden. Ticket, Rückmeldung: weitere PCs aus Nord prüfen."
	return s
