class_name Fall528
extends FallAdmin
## Auftrag 5.28: „Neues NAS nur per IP-Adresse erreichbar“ – Jonas hat das neue Foto-NAS (fest 10.20.0.40) ins
## Werkstattnetz gehängt. `\\10.20.0.40\fotos` geht, `\\nas01\fotos` nicht: Der DNS-Resolver der Firewall
## (Unbound, Host-Überschreibungen für fs01 und drucker) kennt nas01 nicht, und das NAS hat eine feste Adresse
## (keine DHCP-Registrierung). Methode: am Werkstatt-PC (Werkbank 2) `ping nas01` (Host nicht gefunden),
## `ping 10.20.0.40` (Antwort), `nslookup nas01` (Non-existent domain von fw01); Firewall-Seite am Stehpult
## (`werkstatt_pc_optionen()`): Host-Überschreibung nas01 → 10.20.0.40 anlegen und anwenden; danach hält der
## Werkstatt-PC die negative Antwort noch im Cache (`ipconfig /displaydns`, `/flushdns`), dann `ping nas01`.
## Hosts-Datei des einen PCs = Bronze (die anderen PCs bleiben ohne Namen). Fehlerbild: netz-dns-override.
## Koordinaten: Werkbank 2, Firewall im Serverschrank.

const IP_NAS := "10.20.0.40"

const FRAGEN_528 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Jonas hat das neue Foto-NAS angeschlossen. Mit der Nummer 10.20.0.40 komme ich drauf, mit \\\\nas01 nicht. Ich will mir aber keine Zahlen merken.",
		"notiz": "NAS per IP erreichbar, per Name nas01 nicht."},
	{"id": "adresse", "frage": "Wie bekommt das NAS seine Adresse?",
		"antwort": "Jonas hat die Adresse am NAS fest eingetragen, damit sie sich nicht ändert.",
		"notiz": "NAS hat feste IP 10.20.0.40 – keine automatische DNS-Registrierung über DHCP."},
	{"id": "andere", "frage": "Soll das NAS von allen Werkstatt-PCs aus erreichbar sein?",
		"antwort": "Klar, von allen drei Werkbänken und vom Tresen.",
		"notiz": "Name muss für alle PCs auflösbar sein – zentral im DNS eintragen."},
	# Fangfrage
	{"id": "ip", "falle": true, "frage": "Merken Sie sich einfach die Nummer, dann geht es ja.",
		"antwort": "Für fs01 und den Drucker muss ich mir auch keine Nummer merken. Warum hier?",
		"notiz": "Falle: Problem nicht lösen, sondern umgehen."},
]

const ZEILEN_528 := [
	{"id": "fa", "text": "Auftrag: Neues NAS per IP erreichbar, per Name nas01 nicht"},
	{"id": "befund", "text": "Befund: ping 10.20.0.40 ok, nslookup nas01 bei fw01 Non-existent domain; keine Host-Überschreibung für nas01"},
	{"id": "hosts", "text": "nas01 in der Hosts-Datei des Werkstatt-PCs eingetragen"},
	{"id": "inst", "text": "Firewall (Unbound): Host-Überschreibung nas01.werkstatt.local → 10.20.0.40 angelegt und angewendet"},
	{"id": "test1", "text": "Test: Cache geleert (ipconfig /flushdns), ping nas01 antwortet, \\\\nas01\\fotos öffnet"},
	{"id": "kunde", "text": "Meister informiert: Geräte mit fester Adresse brauchen einen DNS-Eintrag"},
]

var override := false
var angewendet := false
var negativ_cache := false
var hosts := false
var befund_ping := false
var befund_ip := false
var befund_ns := false
var befund_fw := false
var test_ok := false


func _init() -> void:
	last_line = "Das neue NAS geht nur mit der Nummer, nicht mit dem Namen. Schau mal am Werkstatt-PC auf Werkbank 2 und an der Firewall."


func auftrag_id() -> String:
	return "5.28"


func titel() -> String:
	return "Auftrag 5.28: „Neues NAS nur per IP-Adresse erreichbar“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_528


func ticket_zeilen() -> Array:
	return ZEILEN_528


func ticket_nr() -> String:
	return "#20261224-528"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder will Fotos der Kundengeräte zentral auf dem neuen NAS ablegen.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Firewall (OPNsense) – Weboberfläche", firewall]]


func _dns_ok() -> bool:
	return override and angewendet


func _name_geht() -> bool:
	return hosts or (_dns_ok() and not negativ_cache)


func _behoben() -> bool:
	return _dns_ok() and not hosts


func _ping_antwort(ziel: String) -> String:
	var t := "\nPing wird ausgeführt für %s [%s] mit 32 Bytes Daten:\n" % [ziel, IP_NAS]
	for i in 4:
		t += "Antwort von %s: Bytes=32 Zeit<1ms TTL=64\n" % IP_NAS
	return t + "\nPing-Statistik für %s:\n    Pakete: Gesendet = 4, Empfangen = 4, Verloren = 0\n    (0%% Verlust)" % IP_NAS


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "ping" and IP_NAS in al:
		Game.add_time(5, "netz")
		if not befund_ip:
			befund_ip = true
			log_event("ping 10.20.0.40: Antwort")
		return _ping_antwort(IP_NAS)
	if p == "ping" and "nas01" in al:
		Game.add_time(5, "netz")
		if not _name_geht():
			if not _dns_ok():
				negativ_cache = true
			if not befund_ping:
				befund_ping = true
				log_event("ping nas01: Host nicht gefunden")
			return "Die Ping-Anforderung konnte Host „nas01“ nicht finden. Überprüfen Sie den Namen, und versuchen Sie es erneut."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("ping nas01: Antwort von 10.20.0.40")
		return _ping_antwort("nas01.werkstatt.local")
	if p == "nslookup" and "nas01" in al:
		Game.add_time(5, "netz")
		if not _dns_ok():
			if not befund_ns:
				befund_ns = true
				log_event("nslookup nas01: Non-existent domain (fw01)")
			return "Server:  fw01.werkstatt.local\nAddress:  10.20.0.1\n\n*** nas01.werkstatt.local wurde von fw01.werkstatt.local nicht gefunden: Non-existent domain"
		return "Server:  fw01.werkstatt.local\nAddress:  10.20.0.1\n\nName:    nas01.werkstatt.local\nAddress:  %s" % IP_NAS
	if p == "ipconfig" and "/flushdns" in al:
		if negativ_cache:
			negativ_cache = false
			log_event("ipconfig /flushdns: negativer Eintrag nas01 gelöscht")
		return null
	if p == "ipconfig" and "/displaydns" in al:
		Game.add_time(4, "netz")
		var t := "\nFenster-IP-Konfiguration\n\n    fs01.werkstatt.local\n    ----------------------------------------\n    Eintragsname . . . . . : fs01.werkstatt.local\n    Eintragstyp  . . . . . : 1\n    (Host-)A-Eintrag . . . : 10.20.0.10\n"
		if negativ_cache:
			t += "\n    nas01.werkstatt.local\n    ----------------------------------------\n    Name ist nicht vorhanden.\n"
		return t
	if p == "echo" and "hosts" in al and "nas01" in al:
		Game.add_time(10, "sicht")
		if not hosts:
			hosts = true
			test_ok = false
			log_event("Hosts-Datei: nas01 eingetragen (nur dieser PC)")
		return ""
	return null


func firewall() -> void:
	Game.add_time(40, "netz")
	var t := "OPNsense · Dienste › Unbound DNS › Überschreibungen\n\nHost      Domäne            Typ  Wert\nfs01      werkstatt.local   A    10.20.0.10\ndrucker   werkstatt.local   A    10.20.0.20\n"
	if override:
		t += "nas01     werkstatt.local   A    %s\n" % IP_NAS
	if override and not angewendet:
		t += "\nDie Konfiguration wurde geändert. Änderungen müssen angewendet werden."
	if not befund_fw and not override:
		befund_fw = true
		log_event("Firewall: keine Host-Überschreibung für nas01")
	var opts: Array = []
	if not override:
		opts.append(["Überschreibung hinzufügen: nas01.werkstatt.local → 10.20.0.40", _hinzu])
	if override and not angewendet:
		opts.append(["Anwenden", _anwenden])
	opts.append(["Dienste › DHCPv4 › „DHCP-Leases im DNS registrieren“ einschalten", _dhcp_reg])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Firewall", t, opts, "", "Werkstatt-PC")


func _hinzu() -> void:
	Game.add_time(40, "netz")
	override = true
	test_ok = false
	log_event("Firewall: Host-Überschreibung nas01 → 10.20.0.40")
	firewall()


func _anwenden() -> void:
	Game.add_time(15, "netz")
	angewendet = true
	log_event("Firewall: Unbound-Konfiguration angewendet")
	firewall()


func _dhcp_reg() -> void:
	Game.add_time(30, "netz")
	log_event("Firewall: DHCP-Registrierung eingeschaltet (hilft bei fester Adresse nicht)")
	Game.hud.show_dialog("Firewall", "DHCP-Leases werden jetzt im DNS registriert.\n\nHinweis: Das gilt nur für Geräte, die ihre Adresse per DHCP beziehen.", [["Zurück", firewall]], "", "Werkstatt-PC")


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Meister \\\\nas01\\fotos am Tresen-PC öffnen lassen", tresen_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func tresen_test() -> void:
	Game.add_time(60, "sicht")
	if _dns_ok():
		last_line = "Am Tresen geht \\\\nas01\\fotos auf. Prima, dann richte ich mir das als Laufwerk ein."
	else:
		last_line = "Am Tresen: „Auf \\\\nas01 kann nicht zugegriffen werden.“" + (" Am Werkstatt-PC geht's, sagst du? Komisch." if hosts else "")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (feste Adressen brauchen einen DNS-Eintrag)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also wer eine feste Adresse vergibt, muss auch an den Namen in der Firewall denken. Schreib ich Jonas auf die Checkliste."
	log_event("Meister informiert (DNS-Eintrag für feste Adressen)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_ping and befund_ip and befund_ns


func admin_ziel() -> String:
	if not befund_ping or not befund_ip:
		return "Werkstatt-PC, cmd: ping nas01 und ping 10.20.0.40"
	if not befund_ns:
		return "nslookup nas01"
	if not override:
		return "Stehpult, Firewall: Host-Überschreibung für nas01 anlegen"
	if not angewendet:
		return "Firewall: Änderungen anwenden"
	if not test_ok:
		return "Werkstatt-PC: ping nas01 (Cache?)"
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
	if not befund_ns:
		return "IP geht, Name nicht – dann fehlt die Namensauflösung. Wen fragt der PC nach nas01?"
	if not _dns_ok():
		return "fs01 und drucker stehen als Überschreibung im DNS der Firewall. nas01 fehlt."
	return "Fenster merkt sich auch „gibt es nicht“-Antworten eine Weile. ipconfig /flushdns leert den Cache."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"hosts":
			return hosts
		"inst":
			return _dns_ok()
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
	var bronze: bool = _name_geht() or _dns_ok()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("adresse") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "nas01 per Name erreichbar"],
		[_behoben(), "Zentral im DNS der Firewall eingetragen und angewendet (keine Hosts-Datei)"],
		[test_ok, "Funktionstest: Cache geleert, ping nas01 antwortet"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: IP gegen Name geprüft, nslookup belegt"],
		[asked.has("adresse"), "Feste Adresse des NAS erfragt"],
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
	var s := "Fragen: was geht nicht, wie bekommt das NAS seine Adresse (fest), von welchen PCs (allen). "
	s += "Werkstatt-PC, cmd: ping nas01 – nicht gefunden; ping 10.20.0.40 – Antwort; nslookup nas01 – Non-existent domain. "
	s += "Stehpult, Firewall: Unbound-Überschreibung nas01.werkstatt.local → 10.20.0.40, anwenden. Werkstatt-PC: ipconfig /flushdns, ping nas01. "
	s += "Ticket, Meister informieren."
	return s
