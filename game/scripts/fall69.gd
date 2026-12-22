class_name Fall69
extends FallAdmin
## Auftrag 6.9: „Bild ist unscharf und flimmert“ – interner Auftrag: Der alte Annahme-PC (Bauform "alt", nur VGA
## und DVI-D) steht an Werkbank 1 am 19"-Monitor (4:3, nativ 1280 × 1024). Zwei Ursachen: Fenster OS gibt
## 1024 × 768 aus (der Monitor skaliert hoch, Schrift wird weich), und das Bild läuft analog über ein langes
## VGA-Kabel (Geisterbild rechts neben Kanten). Methode: Monitormenü-Information (Nahansicht [F]) zeigt Signal und
## Empfehlung, desk.cpl zeigt die Auflösung; Lösung: DVI-D-Kabel statt VGA, Auflösung 1280 × 1024 (empfohlen).
## Falle: neuen Monitor bestellen. Fehlerbild: os-aufloesung-vga. Koordinaten: PC am Stellplatz von Werkbank 1.

const FRAGEN_69 := [
	{"id": "was", "frage": "Was genau ist unscharf?",
		"antwort": "Die Schrift ist so verwaschen, und neben den Buchstaben ist so ein grauer Schatten.",
		"notiz": "Weiche Schrift und Schatten rechts neben Kanten: Skalierung bzw. analoges Signal verdächtig."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit Jonas den PC nach dem Umbau wieder angeschlossen hat. Er hat das Kabel aus der Kiste genommen, das gepasst hat.",
		"notiz": "Seit dem Neuanschluss: Kabelart (VGA oder DVI-D) und Auflösung prüfen."},
	{"id": "monitor", "frage": "Lief der Monitor vorher an einem anderen PC sauber?",
		"antwort": "Ja, der war jahrelang gestochen scharf.",
		"notiz": "Monitor vorher in Ordnung: Panel nicht defekt."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Soll ich gleich einen neuen Monitor bestellen?",
		"antwort": "Der war doch immer scharf. Schau dir das bitte erst mal an.",
		"notiz": "Falle: Monitor tauschen ohne Prüfung. Erst Signal und Auflösung ansehen."},
]

const ZEILEN_69 := [
	{"id": "fa", "text": "Anfrage: Annahme-PC an Werkbank 1, Bild unscharf mit Schatten"},
	{"id": "befund", "text": "Befund: Ausgabe 1024 × 768 statt nativ 1280 × 1024 (Monitor skaliert), Signal analog über VGA mit Geisterbild"},
	{"id": "monitor", "text": "Monitor defekt, Austausch bestellt"},
	{"id": "treiber", "text": "Grafiktreiber neu installiert"},
	{"id": "inst", "text": "Auf DVI-D (digital) umgesteckt, Auflösung auf 1280 × 1024 (empfohlen) gestellt"},
	{"id": "test1", "text": "Test: Monitormenü zeigt DVI-D · 1280 × 1024, Schrift scharf"},
	{"id": "kunde", "text": "Werkstattleitung informiert: digital anschließen, native Auflösung verwenden"},
]

var signal_gesehen := false      ## Monitormenü-Information mit nicht nativer Auflösung gelesen
var aufloesung_gesehen := false  ## desk.cpl mit falscher Auflösung gelesen
var getestet := false            ## Monitormenü-Information nach der Behebung (DVI-D, nativ)


func _init() -> void:
	last_line = "Moin! Der alte Annahme-PC an Werkbank 1 hat so ein unscharfes Bild, da bekommt man ja Kopfschmerzen."


func auftrag_id() -> String:
	return "6.9"


func titel() -> String:
	return "Auftrag 6.9: „Bild ist unscharf und flimmert“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_69


func ticket_zeilen() -> Array:
	return ZEILEN_69


func ticket_nr() -> String:
	return "#20261222-69"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der alte Annahme-PC an Werkbank 1 zeigt ein unscharfes Bild.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.bauform = "alt"
	pc.os_benutzer = "annahme"
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	ad_geoeffnet_flag = true
	var b: Workbench = Game.benches[0]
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
	pc.port("vga").try_insert(b.cables["vga"].plug_a)
	b.monitor.port_by_type("vga").try_insert(b.cables["vga"].plug_b)
	pc.port("usb2_1").try_insert(b.cables["kbd"].plug_a)
	pc.port("usb2_2").try_insert(b.cables["mouse"].plug_a)
	pc.aufloesung = "1024 × 768"
	pc.vga_schatten = true


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir. Der PC steht an Werkbank 1, Jonas hat ihn schon angeschlossen."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Werkbank 1: alter Annahme-PC am 19\"-Monitor." % ticket_nr())


func _quelle() -> Port:
	var src = bench.monitor.current_source(Game.pc) if bench else null
	return src[1] if src != null else null


## Bild ist da und scharf: digital und native Auflösung.
func _behoben() -> bool:
	return bench != null and bench.monitor.shows_desktop() and bench.monitor.unschaerfe.is_empty()


func _richtig() -> bool:
	var q := _quelle()
	return _behoben() and q != null and q.port_type == "dvi" and Game.pc.aufloesung_fuer(bench.monitor) == bench.monitor.nativ()


func monitor_signal(mon: Monitor, sig: String) -> void:
	if mon != bench.monitor:
		return
	if not mon.unschaerfe.is_empty() and not signal_gesehen:
		signal_gesehen = true
		log_event("Monitormenü: " + sig + ", empfohlen " + mon.nativ())
	if _richtig() and not getestet:
		getestet = true
		log_event("Funktionstest: Monitormenü zeigt " + sig)


func aufloesung_gelesen(a: String, nativ: String) -> void:
	if a != nativ and not aufloesung_gesehen:
		aufloesung_gesehen = true
		log_event("Anzeigeeinstellungen: %s statt empfohlen %s" % [a, nativ])


func aufloesung_gesetzt(_a: String, _n: String) -> void:
	pass


func _ursache_bekannt() -> bool:
	return signal_gesehen or aufloesung_gesehen or _behoben()


func informieren_text() -> String:
	return "Hinweis: digital anschließen, native Auflösung"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Also DVI statt dem blauen Stecker, und die empfohlene Auflösung. Sag ich Jonas. Danke!"
	log_event("Werkstattleitung informiert (DVI-D, native Auflösung)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was ist mit dem Bild?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 1 einschalten."
	if not _behoben():
		return "Bild prüfen: Nahansicht [F] am Monitor (Signal), Anschlusskabel, am PC Anzeigeeinstellungen (desk.cpl)."
	if not _richtig():
		return "Scharf, aber noch nicht sauber: digital (DVI-D) und empfohlene Auflösung?"
	if not getestet:
		return "Prüfen: Nahansicht [F] am Monitor – Signal DVI-D mit empfohlener Auflösung."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was ist unscharf, seit wann, war der Monitor vorher scharf?"
	if not signal_gesehen and not aufloesung_gesehen:
		return "Die Nahansicht [F] am Monitor zeigt im Monitormenü, welches Signal ankommt – und welche Auflösung empfohlen ist."
	if Game.pc.aufloesung_fuer(bench.monitor) != bench.monitor.nativ():
		return "Ein Flachbildschirm ist nur in seiner nativen Auflösung scharf. desk.cpl: „(empfohlen)“ wählen."
	var q := _quelle()
	if q != null and q.port_type == "vga":
		return "VGA ist analog: Lange Kabel erzeugen Schatten. Der Monitor und der PC haben auch DVI-D – Kabel aus der Kabelkiste."
	return "Nahansicht [F] am Monitor: Signal DVI-D mit empfohlener Auflösung? Dann Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return signal_gesehen and aufloesung_gesehen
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
	var gold: bool = silver and signal_gesehen and aufloesung_gesehen and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Bild scharf, ohne Schatten"],
		[_richtig(), "Digital über DVI-D in der empfohlenen Auflösung"],
		[getestet, "Funktionstest: Monitormenü geprüft"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[signal_gesehen and aufloesung_gesehen and doc.get("befund", false), "Sonderleistung: Signal und Auflösung belegt und dokumentiert"],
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
	var s := "Fragen: was ist unscharf (weiche Schrift, Schatten), seit wann (Neuanschluss), war der Monitor vorher scharf (ja)? Keinen Monitor auf Verdacht bestellen. "
	s += "Nahansicht [F] am Monitor: Monitormenü-Information „VGA · 1024 × 768“, empfohlen 1280 × 1024. In desk.cpl dieselbe Auflösung. "
	s += "Ein Flachbildschirm ist nur nativ scharf: 1280 × 1024 (empfohlen) wählen. VGA ist analog, ein langes Kabel macht Schatten: DVI-D-Kabel aus der Kabelkiste nehmen. "
	s += "Monitormenü zeigt „DVI-D · 1280 × 1024“: Ticket, Meister informieren."
	return s
