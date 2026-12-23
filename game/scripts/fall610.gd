class_name Fall610
extends FallAdmin
## Auftrag 6.10: „Neuer Mini-PC, Monitor bleibt schwarz“ – Frau Köhler hat einen neuen Mini-PC (Bauform "usbc",
## Bild nur über USB-C mit DisplayPort-Alt-Mode) und ihr eigenes USB-C-Kabel mitgebracht. Der Kollege hat alles an
## Werkbank 3 (27"-Monitor mit USB-C-Eingang) so aufgebaut wie bei ihr. Zwei Ursachen: Das Kabel steckt im
## USB-C-Port ohne DP-Symbol (nur Daten, „SS10“), und es ist ein reines Ladekabel mit USB-2.0-Adern – ohne
## Highspeed-Paare kein DisplayPort-Alt-Mode. Methode: Port-Beschriftung und Kabelaufdruck lesen (Nahansicht [F]),
## Full-Featured-Kabel aus der Kabelkiste an den Port mit DP-Symbol. Falle: HDMI-Adapter verkaufen.
## Fehlerbild: hw-usbc-ladekabel. Koordinaten: PC am Stellplatz von Werkbank 3.

const FRAGEN_610 := [
	{"id": "was", "frage": "Was zeigt der Monitor?",
		"antwort": "Gar nichts. Er geht kurz an, schreibt „Kein Signal“ und wird wieder dunkel.",
		"notiz": "Monitor bekommt Strom, aber kein Bildsignal."},
	{"id": "kabel", "frage": "Welches Kabel verwenden Sie?",
		"antwort": "Das USB-C-Kabel von meinem Handy-Ladegerät. Stecker ist Stecker, dachte ich.",
		"notiz": "Kundenkabel stammt vom Handy-Ladegerät: Ladekabel haben oft nur USB-2.0-Adern (kein Bild)."},
	{"id": "port", "frage": "In welchen Anschluss am PC haben Sie es gesteckt?",
		"antwort": "Hinten sind zwei kleine ovale. Ich habe den rechten genommen.",
		"notiz": "Zwei USB-C-Ports: Beschriftung prüfen (DP-Symbol = Bildausgang)."},
	# Fangfrage
	{"id": "adapter", "falle": true, "frage": "Soll ich Ihnen einen USB-C-auf-HDMI-Adapter verkaufen?",
		"antwort": "Mein Monitor hat doch USB-C. Wozu dann noch ein Adapter?",
		"notiz": "Falle: Adapter verkaufen, ohne Port und Kabel geprüft zu haben."},
]

const ZEILEN_610 := [
	{"id": "fa", "text": "Fehleraufnahme: neuer Mini-PC, Monitor per USB-C zeigt „Kein Signal“"},
	{"id": "befund", "text": "Befund: Kabel im USB-C-Port ohne DP (nur Daten); Kundenkabel ist ein USB-2.0-Ladekabel ohne Alt-Mode"},
	{"id": "adapter", "text": "USB-C-auf-HDMI-Adapter verkauft"},
	{"id": "treiber", "text": "Grafiktreiber neu installiert"},
	{"id": "inst", "text": "Full-Featured-USB-C-Kabel am USB-C-Port mit DP-Symbol angeschlossen"},
	{"id": "test1", "text": "Test: Desktop am Monitor, Anzeigeeinstellungen 2560 × 1440 (empfohlen)"},
	{"id": "kunde", "text": "Kundin informiert: Ladekabel überträgt kein Bild, nur der Port mit DP-Symbol liefert Bild"},
]

var kundenkabel: Cable = null
var kabel_geprueft := false   ## Aufdruck des Kundenkabels gelesen
var port_geprueft := false    ## Beschriftung des Daten-Ports gelesen
var getestet := false         ## desk.cpl nach der Behebung


func _init() -> void:
	last_line = "Guten Tag! Mein neuer Mini-PC zeigt am Monitor einfach kein Bild. Ihr Kollege hat alles so aufgebaut wie bei mir."


func auftrag_id() -> String:
	return "6.10"


func titel() -> String:
	return "Auftrag 6.10: „Neuer Mini-PC, Monitor bleibt schwarz“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_610


func ticket_zeilen() -> Array:
	return ZEILEN_610


func ticket_nr() -> String:
	return "#20261222-610"


func kunde() -> Dictionary:
	return {"name": "Frau Köhler", "kuerzel": "FK", "rolle": "Privatkundin",
		"info": "Frau Köhler hat einen neuen Mini-PC gekauft. Am USB-C-Monitor bleibt das Bild schwarz.", "farbe": Color(0.45, 0.3, 0.45)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.bauform = "usbc"
	pc.os_benutzer = "koehler"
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
	pc.port("usb2_1").try_insert(b.cables["kbd"].plug_a)
	pc.port("usb2_2").try_insert(b.cables["mouse"].plug_a)
	# Kundenkabel: weißes USB-C-Ladekabel (USB 2.0), vom Daten-Port zum Monitor
	kundenkabel = Cable.new().setup("video", Color(0.92, 0.92, 0.92), 1.0, 0.0025)
	kundenkabel.set_meta("nur_usb2", true)
	kundenkabel.set_meta("aufdruck", "USB 2.0 · 60 W (Ladekabel des Handy-Netzteils, kein Bild)")
	b.add_child(kundenkabel)
	kundenkabel.add_plug("usbc", "USB-C-Stecker (Kundenkabel, Ende A)", Color(0.92, 0.92, 0.92), b.rest(-0.5, -0.2, PI, 0.004))
	kundenkabel.add_plug("usbc", "USB-C-Stecker (Kundenkabel, Ende B)", Color(0.92, 0.92, 0.92), b.rest(-0.45, -0.2, PI, 0.004))
	pc.port("usbc2").try_insert(kundenkabel.plug_a)
	b.monitor.port_by_type("usbc").try_insert(kundenkabel.plug_b)


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke! Der PC steht an Werkbank 3, mit meinem Kabel."
	log_event("Gerät angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Werkbank 3: Mini-PC mit dem Kabel der Kundin." % ticket_nr())


func _quelle() -> Port:
	var src = bench.monitor.current_source(Game.pc) if bench else null
	return src[1] if src != null else null


func _behoben() -> bool:
	return bench != null and bench.monitor.shows_desktop()


func _richtig() -> bool:
	var q := _quelle()
	return _behoben() and q != null and q == Game.pc.port("usbc") and not q.plug.cable.get_meta("nur_usb2", false)


func kabel_gelesen(c: Cable) -> void:
	if c == kundenkabel and not kabel_geprueft:
		kabel_geprueft = true
		log_event("Kundenkabel geprüft: USB 2.0, nur Laden")


func port_gelesen(p: Port) -> void:
	if p == Game.pc.port("usbc2") and not port_geprueft:
		port_geprueft = true
		log_event("Anschluss geprüft: rechter USB-C-Port nur Daten (kein DP-Symbol)")


func anzeige_gelesen(_n: int, _m: String) -> void:
	if _richtig() and not getestet:
		getestet = true
		log_event("Funktionstest: Anzeigeeinstellungen, Bildschirm erkannt")


func _ursache_bekannt() -> bool:
	return kabel_geprueft or port_geprueft or _behoben()


func informieren_text() -> String:
	return "Hinweis: richtiges Kabel und Port mit DP-Symbol"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Ein Kabel ist also nicht gleich Kabel. Und der linke Anschluss mit dem DP. Gut zu wissen!"
	log_event("Kundin informiert (Kabel mit Alt-Mode, Port mit DP-Symbol)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Frau Köhler am Tresen ansprechen."
	if Game.pc.state == OfficePC.S.OFF:
		return "Mini-PC auf Werkbank 3 einschalten."
	if not _behoben():
		return "Kein Signal: Anschlüsse am PC und Kabel prüfen (Nahansicht [F])."
	if not getestet:
		return "Prüfen: Anzeigeeinstellungen (desk.cpl) am PC."
	return "Ticket [N], Kundin informieren, Übergabe."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was zeigt der Monitor, welches Kabel, welcher Anschluss?"
	var q: Port = null
	for p in [Game.pc.port("usbc"), Game.pc.port("usbc2")]:
		if p.plug != null:
			q = p
	if q != null and q == Game.pc.port("usbc2"):
		return "Nicht jeder USB-C-Port liefert Bild. Nahansicht [F]: Nur der Anschluss mit DP-Symbol hat DisplayPort-Alt-Mode."
	if q != null and q.plug.cable.get_meta("nur_usb2", false):
		return "Ladekabel haben oft nur USB-2.0-Adern. Nahansicht [F] am Stecker zeigt den Aufdruck. Ein Full-Featured-Kabel liegt in der Kabelkiste."
	return "Anzeigeeinstellungen (desk.cpl) zeigen, ob der Monitor erkannt ist. Danach Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return kabel_geprueft and port_geprueft
		"inst":
			return _richtig()
		"test1":
			return getestet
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
	var silver: bool = _richtig() and getestet and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and kabel_geprueft and port_geprueft and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Monitor zeigt den Desktop"],
		[_richtig(), "Full-Featured-Kabel am USB-C-Port mit DP-Symbol"],
		[getestet, "Funktionstest: Anzeigeeinstellungen geprüft"],
		[doc_core, "Ticket: Fehleraufnahme und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[kabel_geprueft and port_geprueft and doc.get("befund", false), "Sonderleistung: Port und Kabel geprüft und dokumentiert"],
		[informed, "Kundin informiert"],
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
	var s := "Fragen: was zeigt der Monitor (Kein Signal), welches Kabel (vom Handy-Ladegerät), welcher Anschluss (der rechte)? Keinen Adapter auf Verdacht verkaufen. "
	s += "Nahansicht [F] am PC: Der rechte USB-C-Port ist mit „SS10“ beschriftet – nur Daten. Nur der linke mit DP-Symbol liefert Bild (DisplayPort-Alt-Mode). "
	s += "Nahansicht am Stecker: Das Kundenkabel ist ein USB-2.0-Ladekabel – ohne Highspeed-Adern kein Bild, auch nicht am richtigen Port. "
	s += "Full-Featured-USB-C-Kabel aus der Kabelkiste an den DP-Port und den Monitor. desk.cpl prüfen, Ticket, Kundin erklären, worauf sie achten muss."
	return s
