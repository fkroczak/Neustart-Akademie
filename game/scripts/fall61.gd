class_name Fall61
extends FallAdmin
## Auftrag 6.1: „Drucker druckt nicht mehr“ – interner Auftrag: Seit einem Firmware-Update am Wochenende hängen
## alle Druckaufträge an den Werkstatt-PCs. Das Update hat die Netzwerkeinstellungen des Werkstatt-Lasers auf
## Werkseinstellung (DHCP) gesetzt: Der Drucker hat jetzt 10.20.0.63, die PCs drucken auf 10.20.0.20.
## Methode: Druckverwaltung (Fehler, Aufträge hängen), ping 10.20.0.20, Konfigurationsseite am Drucker, feste
## Adresse 10.20.0.20 wieder eintragen, Testseite. Notlösung: Anschluss der PCs auf die DHCP-Adresse (bricht beim
## nächsten Lease-Wechsel). Falle: Treiber neu installieren. Fehlerbild: dev-drucker-dhcp.
## Koordinaten: Werkstatt-PC am Stellplatz von Werkbank 2, Drucker am Serverschrank (Drucker in main.gd).

const FRAGEN_61 := [
	{"id": "was", "frage": "Was genau passiert beim Drucken?",
		"antwort": "Nichts kommt raus. Am PC hängen die Aufträge, am Drucker steht aber „Bereit“.",
		"notiz": "Drucker meldet „Bereit“, Aufträge hängen am PC: Verbindung PC – Drucker prüfen."},
	{"id": "seit", "frage": "Seit wann, hat sich etwas geändert?",
		"antwort": "Seit Montag. Am Wochenende hat der Drucker ein Firmware-Update gemacht, stand am Display.",
		"notiz": "Firmware-Update am Wochenende: Einstellungen können zurückgesetzt sein."},
	{"id": "andere", "frage": "Betrifft es alle PCs?",
		"antwort": "Ja, alle. Und nur den Laser, als PDF drucken geht.",
		"notiz": "Alle PCs betroffen, nur der Netzwerkdrucker: Fehler am Drucker oder seiner Adresse, nicht an einem PC."},
	# Fangfrage
	{"id": "treiber", "falle": true, "frage": "Ich installiere auf allen PCs den Druckertreiber neu, okay?",
		"antwort": "Auf allen? Am Treiber hat doch keiner etwas gemacht …",
		"notiz": "Falle: Der Treiber ist unverändert. Erst prüfen, ob der Drucker unter seiner Adresse antwortet."},
]

const ZEILEN_61 := [
	{"id": "fa", "text": "Anfrage: Werkstatt-Laser druckt nicht, Aufträge hängen an allen PCs"},
	{"id": "befund", "text": "Befund: ping 10.20.0.20 ohne Antwort; Konfigurationsseite: nach Firmware-Update DHCP, Adresse 10.20.0.63"},
	{"id": "treiber", "text": "Druckertreiber auf allen PCs neu installiert"},
	{"id": "port63", "text": "Druckeranschluss am PC auf 10.20.0.63 geändert"},
	{"id": "inst", "text": "Drucker wieder fest auf 10.20.0.20 eingestellt (manuell, außerhalb des DHCP-Bereichs)"},
	{"id": "test1", "text": "Test: Testseite gedruckt, Warteschlange leer"},
	{"id": "kunde", "text": "Werkstattleitung informiert: nach Firmware-Updates die Netzwerkeinstellungen prüfen"},
]

var konfig_gelesen := false  ## Konfigurationsseite mit DHCP-Adresse gelesen
var ping_gesehen := false    ## ping auf die alte Adresse ohne Antwort
var test_ok := false         ## Testseite nach der Behebung
var konflikt := false


func _init() -> void:
	last_line = "Moin! Unser Laser druckt nicht mehr. Am Drucker steht „Bereit“, aber es kommt nichts raus."


func auftrag_id() -> String:
	return "6.1"


func titel() -> String:
	return "Auftrag 6.1: „Drucker druckt nicht mehr“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_61


func ticket_zeilen() -> Array:
	return ZEILEN_61


func ticket_nr() -> String:
	return "#20261222-61"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der Werkstatt-Laser druckt nicht mehr.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


func _drucker() -> Drucker:
	return Game.net.drucker if Game.net else null


## Werkstatt-PC auf Werkbank 2 an Dose WB2-1; Drucker nach dem Update auf DHCP (10.20.0.63), 3 Aufträge hängen.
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
	var dr := _drucker()
	if dr:
		dr.dhcp = true
		dr.ip = "10.20.0.63"
		dr.warteschlange = 3
		dr._anzeige_setzen()


func _exit_tree() -> void:
	super()
	var dr := _drucker()
	if dr:
		dr.dhcp = false
		dr.ip = Drucker.FEST
		dr.anschluss = Drucker.FEST
		dr.warteschlange = 0
		dr._anzeige_setzen()


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir. Der Werkstatt-PC auf Werkbank 2 ist an, der Drucker steht neben dem Serverschrank."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. PC auf Werkbank 2, Drucker neben dem Serverschrank." % ticket_nr())


func _behoben() -> bool:
	var dr := _drucker()
	return dr != null and dr.erreichbar(dr.anschluss)


func _sauber() -> bool:
	var dr := _drucker()
	return _behoben() and not dr.dhcp and dr.ip == Drucker.FEST


func drucker_konfig(ist_dhcp: bool) -> void:
	if ist_dhcp and not konfig_gelesen:
		konfig_gelesen = true
		log_event("Konfigurationsseite: DHCP, 10.20.0.63")


func ping_ergebnis(art: String, erreichbar: bool) -> void:
	if art == "drucker" and not erreichbar and not ping_gesehen:
		ping_gesehen = true
		log_event("ping Drucker: keine Antwort")


func drucker_ip_geaendert(adresse: String, ist_dhcp: bool) -> void:
	if not ist_dhcp and adresse != Drucker.FEST and not konflikt:
		konflikt = true
		malus.append([-5, "Drucker auf %s gesetzt: Die Adresse liegt im DHCP-Bereich und kann doppelt vergeben werden." % adresse])


func drucker_testseite(ok: bool) -> void:
	if ok and _behoben():
		test_ok = true


func _ursache_bekannt() -> bool:
	return konfig_gelesen or _sauber()


func informieren_text() -> String:
	return "Hinweis: nach Firmware-Updates Netzwerkeinstellungen prüfen"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Das Update hat die Adresse zurückgesetzt? Gut zu wissen, danke!"
	log_event("Werkstattleitung informiert (Firmware-Update, feste Adresse)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was ist mit dem Drucker?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	if not konfig_gelesen and not _behoben():
		return "Eingrenzen: Druckverwaltung (printmanagement.msc), ping 10.20.0.20, Bedienfeld am Drucker."
	if not _sauber():
		return "Drucker wieder auf seine feste Adresse 10.20.0.20 stellen."
	if not test_ok:
		return "Testseite drucken (Druckverwaltung)."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was genau, seit wann und was hat sich geändert, alle PCs?"
	if not konfig_gelesen and not _behoben():
		return "„Bereit“ am Gerät, Fehler am PC: Antwortet der Drucker unter seiner Adresse? „ping 10.20.0.20“, dann am Drucker die Konfigurationsseite drucken."
	if not _sauber():
		return "Der Drucker hat nach dem Update eine DHCP-Adresse. Im Bedienfeld unter TCP/IPv4 wieder manuell 10.20.0.20 eintragen."
	return "In der Druckverwaltung eine Testseite drucken und das Ergebnis ins Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	var dr := _drucker()
	match id:
		"fa":
			return true
		"befund":
			return konfig_gelesen and ping_gesehen
		"port63":
			return dr != null and dr.anschluss == "10.20.0.63"
		"inst":
			return _sauber()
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
	var doc_core: bool = doc.get("fa", false) and (doc.get("inst", false) or doc.get("port63", false))
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = _sauber() and test_ok and doc_core and doc.get("inst", false) and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and konfig_gelesen and ping_gesehen and doc.get("befund", false) and informed and in_time and not konflikt
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Drucken funktioniert wieder"],
		[_sauber(), "Drucker wieder auf seiner festen Adresse 10.20.0.20"],
		[test_ok, "Funktionstest: Testseite gedruckt"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[konfig_gelesen and ping_gesehen and doc.get("befund", false), "Sonderleistung: ping und Konfigurationsseite belegt und dokumentiert"],
		[not konflikt, "Keine Adresse aus dem DHCP-Bereich fest vergeben"],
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
	var s := "Fragen: was genau (am Gerät „Bereit“, am PC hängen Aufträge), seit wann (Firmware-Update am Wochenende), alle PCs? Treiber nicht auf Verdacht neu installieren. "
	s += "Druckverwaltung (printmanagement.msc): Werkstatt-Laser „Fehler“, Anschluss IP_10.20.0.20. „ping 10.20.0.20“: Zeitüberschreitung. "
	s += "Am Drucker: Bedienfeld > Konfigurationsseite: nach dem Update DHCP, Adresse 10.20.0.63. Unter TCP/IPv4 wieder manuell 10.20.0.20 (außerhalb des DHCP-Bereichs) eintragen. "
	s += "Den Anschluss der PCs auf 10.20.0.63 umzustellen hilft nur bis zum nächsten Lease-Wechsel. Testseite drucken, Ticket, Meister informieren."
	return s
