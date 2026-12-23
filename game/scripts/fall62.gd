class_name Fall62
extends FallAdmin
## Auftrag 6.2: „Zweiter Monitor bleibt schwarz“ – interner Auftrag: Auf Werkbank 2 steht ein zweiter Monitor
## (Standfuß, rechts neben dem PC), per HDMI am Werkstatt-PC. Er zeigt „Kein Signal“. Zwei Ursachen: Im Monitormenü
## ist der Eingang fest auf DisplayPort gestellt, und Fenster OS projiziert „Nur PC-Bildschirm“.
## Methode: Kabel und Strom prüfen, Monitormenü [R] (Eingang HDMI/Automatisch), Anzeigeeinstellungen (desk.cpl:
## 2 Bildschirme erkannt, „Nur auf 1 anzeigen“), Win+P „Erweitern“. Falle: Grafiktreiber neu installieren.
## Fehlerbild: os-zweiter-monitor. Koordinaten: Werkstatt-PC am Stellplatz von Werkbank 2, Monitor lokal x = −0,62.

const FRAGEN_62 := [
	{"id": "was", "frage": "Was zeigt der zweite Monitor?",
		"antwort": "„Kein Signal“. Der erste läuft ganz normal.",
		"notiz": "Monitor 2: „Kein Signal“, Monitor 1 in Ordnung. Strom ist da, Bildsignal fehlt."},
	{"id": "neu", "frage": "Ist der Monitor neu oder war er schon mal woanders?",
		"antwort": "Der stand vorher am Empfang, da hing er an einem Notebook mit DisplayPort.",
		"notiz": "Monitor kommt von einem DP-Arbeitsplatz: Eingangswahl im Monitormenü prüfen."},
	{"id": "kabel", "frage": "Wie ist er angeschlossen?",
		"antwort": "Mit dem HDMI-Kabel aus der Kabelkiste, direkt am PC.",
		"notiz": "Monitor 2 per HDMI am Mainboard-Ausgang des Werkstatt-PCs."},
	# Fangfrage
	{"id": "treiber", "falle": true, "frage": "Ich installiere einfach den Grafiktreiber neu, okay?",
		"antwort": "Der erste Bildschirm geht doch – braucht man da einen neuen Treiber?",
		"notiz": "Falle: Treiber neu installieren ändert hier nichts. Erst Eingang und Anzeigeeinstellungen prüfen."},
]

const ZEILEN_62 := [
	{"id": "fa", "text": "Anfrage: zweiter Monitor an Werkbank 2 zeigt „Kein Signal“"},
	{"id": "befund", "text": "Befund: Monitoreingang fest auf DisplayPort (Kabel an HDMI); Anzeige: 2 Bildschirme erkannt, „Nur auf 1 anzeigen“"},
	{"id": "treiber", "text": "Grafiktreiber neu installiert"},
	{"id": "kabel", "text": "HDMI-Kabel getauscht"},
	{"id": "inst", "text": "Monitoreingang auf HDMI/Automatisch, Anzeige auf „Erweitern“ gestellt"},
	{"id": "test1", "text": "Test: Desktop über beide Bildschirme erweitert"},
	{"id": "kunde", "text": "Werkstattleitung informiert: Win+P schaltet die Bildschirme um, Monitormenü-Eingang beachten"},
]

var zweiter: Monitor = null
var eingang_gesehen := false   ## Monitormenü bzw. „Kein Signal – DisplayPort“ bemerkt
var anzeige_gesehen := false   ## Anzeigeeinstellungen: 2 erkannt, Nur auf 1
var getestet := false          ## Anzeigeeinstellungen nach der Behebung mit „Erweitern“
var _kabel: Cable = null


func _init() -> void:
	last_line = "Moin! Ich habe an Werkbank 2 einen zweiten Monitor hingestellt. Der bleibt aber schwarz."


func auftrag_id() -> String:
	return "6.2"


func titel() -> String:
	return "Auftrag 6.2: „Zweiter Monitor bleibt schwarz“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_62


func ticket_zeilen() -> Array:
	return ZEILEN_62


func ticket_nr() -> String:
	return "#20261222-62"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der zweite Monitor an Werkbank 2 bleibt schwarz.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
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
	# Zweiter Monitor auf dem Standfuß rechts neben dem PC (hinter der Kabelkiste)
	zweiter = Monitor.new().setup("Office 24\" (2)", Vector2(0.52, 0.29), [["hdmi", "HDMI"], ["dp", "DisplayPort"]],
		"Standard-Büromonitor, Full HD. Menütaste unten rechts: Eingang Automatisch, HDMI oder DisplayPort.")
	zweiter.zweitbildschirm = true
	b.add_child(zweiter)
	zweiter.position = Vector3(-0.62, Workbench.TOP, 0.12)
	Game.monitors.append(zweiter)
	_kabel = Cable.new().setup("mpower", Color(0.05, 0.05, 0.05), 1.2, 0.0035)
	b.add_child(_kabel)
	_kabel.add_plug("schuko", "Schuko-Stecker (Monitor 2)", Color(0.08, 0.08, 0.08), b.rest(-0.62, 0.3))
	var mc := _kabel.add_plug("c13", "Kaltgerätestecker C13 (Monitor 2)", Color(0.08, 0.08, 0.08), b.rest(-0.62, 0.25))
	mc.insert_into(zweiter.power_port, true, true)
	b.duct.sockets[2].try_insert(_kabel.plug_a)
	pc.port("hdmi").try_insert(b.cables["hdmi"].plug_a)
	zweiter.port_by_type("hdmi").try_insert(b.cables["hdmi"].plug_b)
	zweiter.eingang = "dp"
	pc.projektion = "pc"


func _exit_tree() -> void:
	super()
	if is_instance_valid(zweiter):
		Game.monitors.erase(zweiter)


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir. Der PC auf Werkbank 2 ist an, der zweite Monitor steht rechts daneben."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Werkbank 2: zweiter Monitor rechts neben dem PC." % ticket_nr())


func _behoben() -> bool:
	return is_instance_valid(zweiter) and (zweiter.shown.begins_with("erweitert") or zweiter.shown.begins_with("desktop"))


func _erweitert() -> bool:
	return is_instance_valid(zweiter) and zweiter.shown.begins_with("erweitert") and Game.pc.projektion == "erweitern"


func monitor_eingang(mon: Monitor, _e: String) -> void:
	if mon == zweiter and not eingang_gesehen:
		eingang_gesehen = true


func anzeige_gelesen(n: int, modus: String) -> void:
	if n >= 2 and modus == "pc" and not anzeige_gesehen:
		anzeige_gesehen = true
		log_event("Anzeigeeinstellungen: 2 Bildschirme erkannt, „Nur auf 1 anzeigen“")
	if n >= 2 and modus == "erweitern" and _erweitert():
		getestet = true


func projektion_gesetzt(_m: String) -> void:
	pass


func _ursache_bekannt() -> bool:
	return eingang_gesehen or anzeige_gesehen or _behoben()


func informieren_text() -> String:
	return "Hinweis: Win+P und Monitormenü-Eingang"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Win+P, das merke ich mir. Und der Monitor hatte noch DisplayPort eingestellt? Danke!"
	log_event("Werkstattleitung informiert (Win+P, Monitoreingang)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was ist mit dem zweiten Monitor?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 2 einschalten."
	if not _behoben():
		return "Zweiten Monitor prüfen: Kabel, Strom, Monitormenü [R], am PC Anzeigeeinstellungen (desk.cpl) bzw. Win+P."
	if not getestet:
		return "Prüfen: Anzeigeeinstellungen (desk.cpl) – beide Bildschirme, „Erweitern“."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was zeigt er, woher kommt er, wie ist er angeschlossen?"
	if not _behoben() and zweiter.eingang == "dp":
		return "Der Monitor schreibt „Kein Signal – Eingang DisplayPort“, das Kabel steckt aber in HDMI. [R] am Monitor wählt den Eingang."
	if not _behoben():
		return "Der Monitor ist richtig eingestellt. Fenster OS kann den zweiten Bildschirm abschalten: Win+P oder desk.cpl."
	return "Anzeigeeinstellungen (desk.cpl) zeigen, ob beide Bildschirme erweitert sind. Danach Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return eingang_gesehen and anzeige_gesehen
		"inst":
			return _erweitert()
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
	var silver: bool = _erweitert() and getestet and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and eingang_gesehen and anzeige_gesehen and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Zweiter Monitor zeigt ein Bild"],
		[_erweitert(), "Desktop über beide Bildschirme erweitert"],
		[getestet, "Funktionstest: Anzeigeeinstellungen geprüft"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[eingang_gesehen and anzeige_gesehen and doc.get("befund", false), "Sonderleistung: beide Ursachen belegt und dokumentiert"],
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
	var s := "Fragen: was zeigt er (Kein Signal), woher kommt er (vorher an DisplayPort), wie angeschlossen (HDMI)? Keinen Treiber auf Verdacht installieren. "
	s += "Kabel und Strom stimmen, der Monitor meldet „Kein Signal – Eingang DisplayPort“: Im Monitormenü [R] HDMI oder Automatisch wählen. "
	s += "Immer noch schwarz: Anzeigeeinstellungen (desk.cpl) zeigen 2 erkannte Bildschirme, aber „Nur auf 1 anzeigen“. Mit Win+P „Erweitern“ wählen. "
	s += "In desk.cpl prüfen, Ticket, Meister zeigen, wie Win+P umschaltet."
	return s
