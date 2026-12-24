class_name Fall335
extends FallAdmin
## Auftrag 3.35: „Fenster OS meldet: nicht aktiviert“ – Der Werkstatt-PC (Werkbank 2) ist eine Volumenlizenz und
## aktiviert sich alle 180 Tage über den Schlüsselverwaltungsdienst (KMS, TCP 1688). Beim Aufsetzen wurde der KMS-Host
## von Hand auf kms01 eingetragen; der Server ist im Herbst abgebaut, sein Nachfolger kms02 steht im DNS (SRV-Eintrag
## _vlmcs._tcp). Methode: `slmgr /dlv` (Benachrichtigung, Fehler 0xC004F074, registrierter KMS kms01), `ping kms01`
## (weg), `nslookup -type=srv _vlmcs._tcp` (kms02), `slmgr /ckms` (zurück zur automatischen Suche über DNS; alternativ
## `slmgr /skms kms02.werkstatt.local:1688`), `slmgr /ato`, `slmgr /dlv` (lizenziert). Fallen: `slmgr /rearm`
## (verbraucht Rückstellungen, aktiviert nicht), Aktivierungs-Tool aus dem Internet (Fangfrage).
## Fehlerbild: os-kms-aktivierung. Koordinaten: Werkstatt-PC auf Werkbank 2.

const FRAGEN_335 := [
	{"id": "was", "frage": "Was zeigt der PC genau an?",
		"antwort": "Unten rechts steht seit gestern „Fenster aktivieren“, und in den Einstellungen kann man das Hintergrundbild nicht mehr ändern.",
		"notiz": "Aktivierung abgelaufen (Benachrichtigungsmodus)."},
	{"id": "lizenz", "frage": "Wie ist der PC lizenziert?",
		"antwort": "Wie alle Werkstatt-PCs über unseren Volumenvertrag. Die holen sich das selbst vom Server, hat Jonas mal erklärt.",
		"notiz": "Volumenlizenz, KMS-Aktivierung alle 180 Tage."},
	{"id": "server", "frage": "Hat sich an den Servern etwas geändert?",
		"antwort": "Im Herbst haben wir den alten Lizenzserver kms01 abgebaut, der neue heißt kms02. Bei den anderen PCs hat's geklappt.",
		"notiz": "kms01 weg, kms02 neu – dieser PC hängt vermutlich am alten Namen."},
	# Fangfrage
	{"id": "tool", "falle": true, "frage": "Es gibt Aktivierungs-Tools im Netz, die machen das in einer Minute.",
		"antwort": "So ein Crack-Tool? Auf einem Firmen-PC? Auf keinen Fall – wir haben doch Lizenzen!",
		"notiz": "Falle: illegale Aktivierer sind Lizenzverstoß und oft Schadsoftware."},
]

const ZEILEN_335 := [
	{"id": "fa", "text": "Auftrag: Werkstatt-PC WB2 meldet „Fenster aktivieren“ (Volumenlizenz)"},
	{"id": "befund", "text": "Befund: slmgr /dlv – 0xC004F074, KMS-Host fest auf kms01 (abgebaut), DNS-SRV _vlmcs._tcp nennt kms02"},
	{"id": "rearm", "text": "slmgr /rearm ausgeführt – Aktivierung um 30 Tage verlängert"},
	{"id": "inst", "text": "Festen KMS-Eintrag entfernt bzw. auf kms02 gesetzt, slmgr /ato erfolgreich"},
	{"id": "test1", "text": "Test: slmgr /dlv – Lizenzstatus Lizenziert, Gültigkeit 180 Tage"},
	{"id": "kunde", "text": "Meister informiert: Image ohne festen KMS-Host, DNS-Suche verwenden"},
]

var kms := "kms01.werkstatt.local:1688"   ## "" = automatische Suche über DNS
var aktiviert := false
var rearm := false
var befund_dlv := false
var befund_ping := false
var befund_srv := false
var test_ok := false


func _init() -> void:
	last_line = "Am Werkstatt-PC an Werkbank 2 steht auf einmal „Fenster aktivieren“. Wir haben doch Lizenzen! Schau mal bitte."


func auftrag_id() -> String:
	return "3.35"


func titel() -> String:
	return "Auftrag 3.35: „Fenster OS meldet: nicht aktiviert“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_335


func ticket_zeilen() -> Array:
	return ZEILEN_335


func ticket_nr() -> String:
	return "#20261224-335"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder verwaltet die Volumenlizenzen der Werkstatt.", "farbe": Color(0.25, 0.35, 0.3)}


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



func _ziel() -> String:
	return kms.get_slice(":", 0) if kms != "" else "kms02.werkstatt.local"


func _dlv() -> String:
	var t := "\nSoftwarelizenzierungsdienst-Version: 11.4.26100.2894\n\nName: Fenster OS, Professional edition\nBeschreibung: Fenster OS, VOLUME_KMSCLIENT channel\nTeilweiser Produktschlüssel: 2YT43\n"
	if aktiviert:
		t += "Lizenzstatus: Lizenziert\nVolumenaktivierungsablauf: 259200 Minute(n) (180 Tag(e))\n"
	else:
		t += "Lizenzstatus: Benachrichtigung\nBenachrichtigungsgrund: 0xC004F074.\n"
	t += "\nInformationen zum Schlüsselverwaltungsdienst-Client\n    Client-Computer-ID (CMID): 7c1f3e2a-…\n"
	if kms != "":
		t += "    Registrierter KMS-Computername: %s\n" % kms
	else:
		t += "    Über DNS ermittelter KMS-Computername: kms02.werkstatt.local:1688\n"
	t += "    Aktivierungsintervall: 120 Minuten\n    Erneuerungsintervall: 10080 Minuten"
	return t


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args)
	if p in ["slmgr", "slmgr.vbs", "cscript"]:
		var a := al.replace("slmgr.vbs ", "").replace("//nologo ", "")
		Game.add_time(10, "sicht")
		if a.begins_with("/dlv") or a.begins_with("/dli") or a.begins_with("/xpr"):
			if a.begins_with("/xpr"):
				return "Fenster OS, Professional edition:\n    " + ("Die Volumenaktivierung läuft am 22.06.2027 ab." if aktiviert else "Benachrichtigungsmodus (0xC004F074).")
			if not aktiviert and not befund_dlv:
				befund_dlv = true
				log_event("slmgr /dlv: Benachrichtigung 0xC004F074, KMS %s" % kms)
			if aktiviert and _behoben() and not test_ok:
				test_ok = true
				log_event("slmgr /dlv: Lizenziert, 180 Tage")
			return _dlv()
		if a.begins_with("/ckms"):
			kms = ""
			log_event("slmgr /ckms: fester KMS-Host entfernt (automatische Suche über DNS)")
			return "Der Name des Schlüsselverwaltungsdienst-Computers wurde erfolgreich gelöscht."
		if a.begins_with("/skms"):
			if args.size() < 2 or a.get_slice(" ", 1) == "":
				return "Fehler: Bitte KMS-Host angeben, z. B. slmgr /skms kms02.werkstatt.local:1688"
			var h := a.get_slice(" ", 1)
			if not ":" in h:
				h += ":1688"
			kms = h
			log_event("slmgr /skms %s" % h)
			return "Der Name des Schlüsselverwaltungsdienst-Computers wurde erfolgreich auf \"%s\" festgelegt." % h
		if a.begins_with("/ato"):
			Game.add_time(20, "netz")
			if _ziel().begins_with("kms02"):
				if not aktiviert:
					aktiviert = true
					log_event("slmgr /ato: über kms02 aktiviert")
				return "Fenster OS, Professional edition (…2YT43) wird aktiviert ...\nDas Produkt wurde erfolgreich aktiviert."
			return "Fenster OS, Professional edition (…2YT43) wird aktiviert ...\nFehler: 0xC004F074 Der Softwarelizenzierungsdienst hat gemeldet, dass der Computer nicht aktiviert werden konnte. Es konnte kein Schlüsselverwaltungsdienst (KMS) kontaktiert werden."
		if a.begins_with("/rearm"):
			if not rearm:
				rearm = true
				malus.append([-5, "slmgr /rearm: Rückstellung verbraucht, das Problem bleibt."])
				log_event("slmgr /rearm ausgeführt (Rückstellung verbraucht)")
			return "Der Befehl wurde erfolgreich ausgeführt.\nStarten Sie das System neu, damit die Änderungen wirksam werden."
		return "Fenster-Software-Lizenzverwaltungstool\nSyntax: slmgr /dlv | /xpr | /ato | /skms Name[:Port] | /ckms | /rearm"
	if p == "ping" and args.size() >= 1 and str(args[0]).begins_with("kms0"):
		Game.add_time(5, "netz")
		if str(args[0]).begins_with("kms01"):
			if not befund_ping:
				befund_ping = true
				log_event("ping kms01: Host nicht gefunden")
			return "Ping-Anforderung konnte Host \"kms01\" nicht finden. Überprüfen Sie den Namen, und versuchen Sie es erneut."
		return "\nPing wird ausgeführt für kms02.werkstatt.local [10.20.0.12] mit 32 Bytes Daten:\nAntwort von 10.20.0.12: Bytes=32 Zeit<1ms TTL=128\nAntwort von 10.20.0.12: Bytes=32 Zeit<1ms TTL=128\nAntwort von 10.20.0.12: Bytes=32 Zeit<1ms TTL=128\nAntwort von 10.20.0.12: Bytes=32 Zeit<1ms TTL=128"
	if p == "nslookup" and "_vlmcs._tcp" in al:
		Game.add_time(5, "netz")
		if not "srv" in al:
			return "Server:  fw.werkstatt.local\nAddress:  10.20.0.1\n\n*** _vlmcs._tcp.werkstatt.local wurde von fw.werkstatt.local nicht gefunden: Non-existent domain (nur SRV-Eintrag: -type=srv)"
		if not befund_srv:
			befund_srv = true
			log_event("nslookup -type=srv _vlmcs._tcp: kms02.werkstatt.local Port 1688")
		return "Server:  fw.werkstatt.local\nAddress:  10.20.0.1\n\n_vlmcs._tcp.werkstatt.local     SRV service location:\n          priority       = 0\n          weight         = 0\n          port           = 1688\n          svr hostname   = kms02.werkstatt.local\nkms02.werkstatt.local   internet address = 10.20.0.12"
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func informieren_text() -> String:
	return "Meister informieren (fester KMS-Host im Image)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ah – Jonas hat beim Aufsetzen den Server fest eingetragen. Dann nehmen wir das aus dem Image raus, die Suche über DNS reicht."
	log_event("Meister informiert (fester KMS-Host, DNS-Suche)")
	talk_customer()


func _behoben() -> bool:
	return aktiviert and (kms == "" or kms.begins_with("kms02"))


func _ursache_bekannt() -> bool:
	return befund_dlv and befund_srv


func admin_ziel() -> String:
	if not befund_dlv:
		return "cmd: slmgr /dlv"
	if not befund_srv:
		return "cmd: nslookup -type=srv _vlmcs._tcp – welchen KMS nennt das DNS?"
	if not aktiviert and _ziel().begins_with("kms01"):
		return "KMS-Eintrag korrigieren: slmgr /ckms (DNS-Suche) oder slmgr /skms kms02.werkstatt.local:1688"
	if not aktiviert:
		return "cmd: slmgr /ato"
	if not test_ok:
		return "Prüfen: slmgr /dlv"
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
	if not aktiviert:
		return "0xC004F074 heißt: kein KMS erreichbar. Steht ein fester Name drin, sucht der PC nicht mehr im DNS (SRV-Eintrag _vlmcs._tcp)."
	return "Lizenzstatus mit slmgr /dlv kontrollieren."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"rearm":
			return rearm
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
	var bronze: bool = aktiviert
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fenster OS ist aktiviert"],
		[_behoben(), "KMS-Host korrigiert (kms02 oder DNS-Suche)"],
		[test_ok, "Funktionstest: slmgr /dlv – Lizenziert"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Fehlercode und DNS-SRV-Eintrag belegt"],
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
	var s := "Fragen: was zeigt er, wie lizenziert (Volumenvertrag, KMS), hat sich am Server etwas geändert (kms01 weg, kms02 neu). Kein Aktivierungs-Tool. "
	s += "cmd: slmgr /dlv – Benachrichtigung 0xC004F074, registrierter KMS kms01; ping kms01 – nicht gefunden; nslookup -type=srv _vlmcs._tcp – kms02:1688. "
	s += "slmgr /ckms (oder /skms kms02.werkstatt.local:1688), slmgr /ato, slmgr /dlv – Lizenziert. Kein /rearm. Ticket, Meister informieren (Image ohne festen KMS)."
	return s
