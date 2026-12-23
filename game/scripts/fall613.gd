class_name Fall613
extends FallAdmin
## Auftrag 6.13: „Bildschirm wird immer wieder kurz schwarz“ – Herr Yilmaz' Monitor zeigt alle halbe Minute für ein
## paar Sekunden „Kein Signal“, besonders wenn er am Schreibtisch etwas verschiebt. Er hat PC und sein DisplayPort-
## Kabel mitgebracht; der Kollege hat beides an Werkbank 2 aufgebaut. Ursache: Das Kabel ist direkt hinter dem
## Stecker geknickt (Knickschutz gebrochen), eine Ader hat Wackelkontakt (Cable-Meta "wackel", Monitor schaltet
## kurz auf „Kein Signal“). Methode: Fehlerbild mit dem Kundenkabel nachstellen, Kabel in der Nahansicht prüfen,
## Gegenprobe mit dem DP-Kabel der Werkbank (zwei Minuten stabil), Kunde bekommt ein neues Kabel.
## Fallen: Monitor tauschen, Grafiktreiber neu installieren. Fehlerbild: hw-dp-kabel-knick.
## Koordinaten: PC am Stellplatz von Werkbank 2.

const STABIL_SEK := 120.0

const FRAGEN_613 := [
	{"id": "was", "frage": "Was genau passiert?",
		"antwort": "Der Bildschirm wird schwarz, steht „Kein Signal“, nach drei, vier Sekunden ist alles wieder da. Mehrmals pro Minute.",
		"notiz": "Kurze Signalaussetzer, PC läuft weiter: Signalweg prüfen (Kabel, Stecker, Anschluss)."},
	{"id": "wann", "frage": "Passiert das bei bestimmten Gelegenheiten?",
		"antwort": "Wenn ich die Tastatur verschiebe oder an den Tisch komme, eigentlich immer. Das Kabel hängt hinten etwas eingeklemmt an der Wand.",
		"notiz": "Aussetzer bei Bewegung, Kabel eingeklemmt: mechanischer Schaden am Kabel wahrscheinlich."},
	{"id": "kabel", "frage": "Ist das Kabel neu?",
		"antwort": "Nein, das ist schon drei Umzüge alt. Ich habe es extra mitgebracht.",
		"notiz": "Altes Kundenkabel, mehrfach umgezogen: Kabel zuerst prüfen."},
	# Fangfrage
	{"id": "monitor", "falle": true, "frage": "Ich würde Ihnen gleich einen neuen Monitor bestellen – der alte ist ja schon älter.",
		"antwort": "Ein neuer Monitor? Was kostet das denn? Der hat doch ein tolles Bild, wenn er läuft.",
		"notiz": "Falle: Monitor tauschen ohne Befund. Erst den Signalweg prüfen."},
]

const ZEILEN_613 := [
	{"id": "fa", "text": "Fehleraufnahme: Monitor zeigt alle 30 s kurz „Kein Signal“, besonders bei Bewegung am Tisch"},
	{"id": "befund", "text": "Befund: Aussetzer mit dem Kundenkabel nachgestellt, DP-Kabel am Stecker geknickt (Knickschutz gebrochen)"},
	{"id": "treiber", "text": "Grafiktreiber neu installiert"},
	{"id": "inst", "text": "Defektes DP-Kabel ausgesondert, neues DisplayPort-Kabel angeschlossen"},
	{"id": "test1", "text": "Gegenprobe: zwei Minuten ohne Aussetzer mit dem neuen Kabel"},
	{"id": "kunde", "text": "Kunde informiert: Kabel nicht einklemmen, neues Kabel mitgegeben"},
]

var kundenkabel: Cable = null
var aussetzer_kunde := false   ## Aussetzer mit dem Kundenkabel beobachtet
var kabel_geprueft := false    ## Kundenkabel in der Nahansicht angesehen
var stabil := 0.0              ## Spielzeit mit dem Werkstattkabel ohne Aussetzer am Desktop
var _letzte_zeit := -1.0


func _init() -> void:
	last_line = "Tag! Mein Bildschirm geht dauernd kurz aus und wieder an. Kabel habe ich mitgebracht."


func auftrag_id() -> String:
	return "6.13"


func titel() -> String:
	return "Auftrag 6.13: „Bildschirm wird immer wieder kurz schwarz“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_613


func ticket_zeilen() -> Array:
	return ZEILEN_613


func ticket_nr() -> String:
	return "#20261223-613"


func kunde() -> Dictionary:
	return {"name": "Herr Yilmaz", "kuerzel": "HY", "rolle": "Privatkunde · PC und Monitor",
		"info": "Herr Yilmaz, Privatkunde. Der Monitor zeigt immer wieder kurz „Kein Signal“.", "farbe": Color(0.4, 0.35, 0.5)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "yilmaz"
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
	pc.port("usb2_1").try_insert(b.cables["kbd"].plug_a)
	pc.port("usb2_2").try_insert(b.cables["mouse"].plug_a)
	kundenkabel = Cable.new().setup("video", Color(0.08, 0.08, 0.08), 1.8, 0.003)
	kundenkabel.set_meta("wackel", true)
	kundenkabel.set_meta("aufdruck", "DisplayPort 1.2 · 1,8 m (Kundenkabel)")
	kundenkabel.set_meta("zustand", "direkt hinter dem Stecker geknickt, Knickschutz gebrochen, Mantel weiß angelaufen")
	b.add_child(kundenkabel)
	kundenkabel.add_plug("dp", "DisplayPort-Stecker (Kundenkabel, Ende A)", Color(0.08, 0.08, 0.08), b.rest(-0.5, -0.2, PI, 0.004))
	kundenkabel.add_plug("dp", "DisplayPort-Stecker (Kundenkabel, Ende B)", Color(0.08, 0.08, 0.08), b.rest(-0.45, -0.2, PI, 0.004))
	pc.port("dp").try_insert(kundenkabel.plug_a)
	b.monitor.port_by_type("dp").try_insert(kundenkabel.plug_b)


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke! Der PC steht an Werkbank 2, mit meinem Kabel."
	log_event("Gerät angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Werkbank 2: PC mit dem Kabel des Kunden." % ticket_nr())


func _quelle_kabel() -> Cable:
	var src = bench.monitor.current_source(Game.pc) if bench else null
	if src == null or (src[0] as Port).plug == null:
		return null
	return (src[0] as Port).plug.cable


func _kunde_dran() -> bool:
	return kundenkabel != null and (kundenkabel.plug_a.state == "plugged" or kundenkabel.plug_b.state == "plugged")


func bild_aussetzer(c: Cable) -> void:
	if c == kundenkabel and not aussetzer_kunde:
		aussetzer_kunde = true
		log_event("Fehlerbild nachgestellt: Monitor kurz „Kein Signal“ mit dem Kundenkabel")


func kabel_gelesen(c: Cable) -> void:
	if c == kundenkabel and not kabel_geprueft:
		kabel_geprueft = true
		Game.add_time(15, "sicht")
		log_event("Kundenkabel geprüft: am Stecker geknickt, Knickschutz gebrochen")


func _process(delta: float) -> void:
	super(delta)
	if _letzte_zeit < 0.0:
		_letzte_zeit = game_time
	var dt := game_time - _letzte_zeit
	_letzte_zeit = game_time
	if not ticket_created or Game.pc == null or bench == null:
		return
	var c := _quelle_kabel()
	if c != null and c != kundenkabel and bench.monitor.shows_desktop():
		var vorher := stabil
		stabil += dt
		if vorher < STABIL_SEK and stabil >= STABIL_SEK:
			log_event("Gegenprobe: %d min ohne Aussetzer mit dem Werkstattkabel" % int(STABIL_SEK / 60))
	elif c == kundenkabel:
		stabil = 0.0


func _gegenprobe() -> bool:
	return stabil >= STABIL_SEK


func _behoben() -> bool:
	var c := _quelle_kabel()
	return c != null and c != kundenkabel


func _ursache_bekannt() -> bool:
	return kabel_geprueft or (aussetzer_kunde and _gegenprobe())


func informieren_text() -> String:
	return "Herrn Yilmaz informieren (Kabel defekt, neues Kabel)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Das alte Kabel also, eingeklemmt hinter dem Tisch. Ich lege das neue locker, versprochen. Danke!"
	log_event("Kunde informiert (Kabel geknickt, neues Kabel, nicht einklemmen)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 2 einschalten und das Bild beobachten."
	if not aussetzer_kunde and _kunde_dran():
		return "Mit dem Kundenkabel beobachten: Kommt der Aussetzer? (Zeitraffer [Z])"
	if not _behoben():
		return "Kundenkabel prüfen [F] und gegen das DP-Kabel der Werkbank tauschen."
	if not _gegenprobe():
		return "Gegenprobe: zwei Minuten beobachten, ob das Bild stabil bleibt."
	return "Herunterfahren, dokumentieren [N], dem Kunden übergeben."


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not aussetzer_kunde:
		return "Erst das Fehlerbild mit dem Kabel des Kunden nachstellen – der PC läuft weiter, nur das Signal fällt aus."
	if not _behoben():
		return "Den Stecker des Kundenkabels aus der Nähe ansehen [F]. Dann das DisplayPort-Kabel aus der Kabelkiste der Werkbank nehmen."
	return "Zwei Minuten ohne Aussetzer belegen die Ursache. Treiber und Monitor sind unschuldig."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return aussetzer_kunde and kabel_geprueft
		"treiber":
			return false
		"inst":
			return _behoben() and not _kunde_dran()
		"test1":
			return _gegenprobe()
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
	var aus: bool = Game.pc.state == OfficePC.S.OFF
	var bronze: bool = _behoben()
	var silver: bool = bronze and not _kunde_dran() and _gegenprobe() and aus and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and aussetzer_kunde and kabel_geprueft and doc.get("befund", false) and asked.has("wann") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Monitor hängt an einem intakten Kabel"],
		[not _kunde_dran(), "Defektes Kundenkabel ausgesondert"],
		[_gegenprobe(), "Gegenprobe: zwei Minuten ohne Aussetzer"],
		[aus, "PC ordentlich heruntergefahren"],
		[doc_core and false_claims.is_empty(), "Ticket: Fehleraufnahme und Instandsetzung, keine falschen Angaben"],
		[aussetzer_kunde and kabel_geprueft and doc.get("befund", false), "Sonderleistung: Fehlerbild nachgestellt und Kabelschaden belegt"],
		[asked.has("wann"), "Nach den Umständen gefragt (Bewegung, eingeklemmtes Kabel)"],
		[informed, "Kunde informiert"],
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
	var s := "Fragen: was passiert (kurz „Kein Signal“, PC läuft weiter), wann (bei Bewegung, Kabel eingeklemmt), wie alt das Kabel ist. Keinen Monitor verkaufen. "
	s += "PC mit dem Kundenkabel starten und beobachten (Zeitraffer): alle halbe Minute „Kein Signal“. Stecker des Kundenkabels in der Nahansicht: geknickt, Knickschutz gebrochen. "
	s += "Kundenkabel abziehen, DP-Kabel aus der Kabelkiste anschließen, zwei Minuten beobachten: stabil. Herunterfahren, Ticket, Kunde bekommt ein neues Kabel und den Hinweis, es nicht einzuklemmen."
	return s
