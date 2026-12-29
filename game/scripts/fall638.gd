class_name Fall638
extends FallAdmin
## Auftrag 6.38: „Maus verschwindet am falschen Bildschirmrand“ – Am Werkstatt-PC steht der zweite Monitor rechts
## neben dem ersten, in der Anzeige ist er aber links angeordnet und 400 Pixel nach unten versetzt. Die Maus geht am
## linken Rand über, Fenster landen auf dem falschen Bildschirm. Methode: Anzeigeeinstellungen über werkstatt_pc_optionen
## („Identifizieren“ zeigt 1 rechts/2 links), Monitor 2 rechts neben 1 ziehen, oben bündig ausrichten, Übernehmen;
## Maus-Test im Gespräch. Falle: Kabel an den Monitoren tauschen (Hauptanzeige wechselt, Taskleiste auf dem falschen
## Monitor, Bronze). Duplizieren = Bronze. Fehlerbild: per-monitoranordnung.
const FRAGEN_638 := [
	{"id": "was", "frage": "Was genau passiert mit der Maus?",
		"antwort": "Ich will nach rechts auf den zweiten Bildschirm, aber da ist eine Wand. Raus kommt sie links am ersten – und dann rechts.",
		"notiz": "Übergang am linken Rand."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit Jonas den Schreibtisch umgebaut hat. Vorher stand der zweite Monitor links.",
		"notiz": "Monitore umgestellt."},
	{"id": "oben", "frage": "Hakt die Maus auch oben oder unten am Übergang?",
		"antwort": "Ja, ganz oben komme ich gar nicht rüber, da bleibt sie hängen.",
		"notiz": "Versatz in der Höhe."},
	# Fangfrage
	{"id": "kabel", "falle": true, "frage": "Ich tausche einfach die Kabel an den Monitoren.",
		"antwort": "Dann ist die Taskleiste doch auf dem anderen Monitor, oder?",
		"notiz": "Falle: Hauptanzeige wechselt."},
]

const ZEILEN_638 := [
	{"id": "fa", "text": "Auftrag: Maus geht am falschen Rand auf den zweiten Bildschirm"},
	{"id": "befund", "text": "Befund: Anzeige 2 links angeordnet und versetzt, steht real rechts"},
	{"id": "kabel", "text": "Monitorkabel getauscht"},
	{"id": "inst", "text": "Anordnung: Anzeige 2 rechts neben 1, oben bündig, übernommen"},
	{"id": "test1", "text": "Test: Maus und Fenster gehen rechts über, ohne Hängen"},
	{"id": "kunde", "text": "Meister informiert: nach Umbauten Anordnung prüfen"},
]

var seite := "links"
var versatz := 400
var vorgemerkt_seite := "links"
var vorgemerkt_versatz := 400
var kabel_getauscht := false
var dupliziert := false
var identifiziert := false
var test_ok := false


func _init() -> void:
	last_line = "Seit dem Umbau springt meine Maus komisch zwischen den Bildschirmen. Rechts geht sie nicht rüber. Kannst du das richten?"


func auftrag_id() -> String:
	return "6.38"


func titel() -> String:
	return "Auftrag 6.38: „Maus verschwindet am falschen Bildschirmrand“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_638


func ticket_zeilen() -> Array:
	return ZEILEN_638


func ticket_nr() -> String:
	return "#20261225-638"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder arbeitet am Werkstatt-PC mit zwei Monitoren.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Einstellungen > System > Anzeige", anzeige]]


func anzeige() -> void:
	Game.add_time(10, "sicht")
	var t := "Anzeige · Bildschirme anordnen\n\n"
	if dupliziert:
		t += "[ 1 | 2 ]  Diese Anzeigen duplizieren\n"
	else:
		t += ("[ 2 ][ 1 ]" if vorgemerkt_seite == "links" else "[ 1 ][ 2 ]") + "   Anzeige 2: %s von 1, %d px %s\n" % [vorgemerkt_seite, vorgemerkt_versatz, "nach unten versetzt" if vorgemerkt_versatz > 0 else "(oben bündig)"]
	t += "\nHauptanzeige: %s (Taskleiste)" % ("2" if kabel_getauscht else "1")
	if vorgemerkt_seite != seite or vorgemerkt_versatz != versatz:
		t += "\n\nÄnderungen noch nicht übernommen."
	var opts: Array = []
	opts.append(["Identifizieren", _identifizieren])
	if not dupliziert:
		opts.append(["Anzeige 2 rechts neben Anzeige 1 ziehen", func(): _ziehen("rechts")])
		opts.append(["Anzeige 2 links neben Anzeige 1 ziehen", func(): _ziehen("links")])
		opts.append(["Anzeige 2 oben bündig ausrichten", _buendig])
		opts.append(["Mehrere Bildschirme: Diese Anzeigen duplizieren", _duplizieren])
	else:
		opts.append(["Mehrere Bildschirme: Diese Anzeigen erweitern", _erweitern])
	opts.append(["Übernehmen", _uebernehmen])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Anzeige")


func _identifizieren() -> void:
	Game.add_time(10, "sicht")
	if not identifiziert:
		identifiziert = true
		log_event("Identifizieren: 1 steht links, 2 rechts auf dem Tisch")
	Game.hud.show_dialog("Werkstatt-PC", "Große Ziffern erscheinen: auf dem linken Monitor „1“, auf dem rechten Monitor „2“.\nIn der Anordnung liegt 2 aber links von 1.", [["Zurück", anzeige]], "", "Anzeige")


func _ziehen(s: String) -> void:
	Game.add_time(10, "sicht")
	vorgemerkt_seite = s
	anzeige()


func _buendig() -> void:
	Game.add_time(10, "sicht")
	vorgemerkt_versatz = 0
	anzeige()


func _duplizieren() -> void:
	Game.add_time(15, "sicht")
	dupliziert = true
	test_ok = false
	log_event("Anzeigen dupliziert")
	anzeige()


func _erweitern() -> void:
	Game.add_time(15, "sicht")
	dupliziert = false
	test_ok = false
	anzeige()


func _uebernehmen() -> void:
	Game.add_time(10, "sicht")
	seite = vorgemerkt_seite
	versatz = vorgemerkt_versatz
	test_ok = false
	log_event("Anordnung übernommen: 2 %s, Versatz %d" % [seite, versatz])
	anzeige()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Maus-Test: Maus und ein Fenster nach rechts auf den zweiten Bildschirm ziehen (oben und unten)", maus_test])
	if not kabel_getauscht:
		opts.append(["Monitorkabel an den beiden Monitoren tauschen", _kabel])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func maus_test() -> void:
	Game.add_time(45, "sicht")
	if dupliziert:
		last_line = "Beide zeigen dasselbe. Rüberziehen geht gar nicht mehr – ich brauche aber zwei Arbeitsflächen."
	elif kabel_getauscht:
		last_line = "Die Maus geht jetzt rechts rüber, aber die Taskleiste und alle Fenster sind auf dem rechten Monitor."
	elif seite == "links":
		last_line = "Rechts ist weiter eine Wand, links kommt die Maus raus und landet rechts. Wie vorher."
	elif versatz > 0:
		last_line = "Rechts geht es rüber – aber im oberen Drittel bleibt die Maus am Rand hängen."
	else:
		last_line = "Maus und Fenster gehen rechts sauber rüber, oben wie unten. Taskleiste bleibt links."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Maus-Test ohne Hängen")
	talk_customer()


func _kabel() -> void:
	Game.add_time(90, "schrauben")
	kabel_getauscht = true
	test_ok = false
	log_event("Monitorkabel getauscht (Falle)")
	last_line = "Die Kabel sind getauscht. Jetzt ist der rechte Monitor die Hauptanzeige."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Anordnung nach Umbauten prüfen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ach, das stellt man in Fenster ein – nicht am Monitor. Gut zu wissen für den nächsten Umbau."
	log_event("Meister informiert (Anordnung)")
	talk_customer()


func _behoben() -> bool:
	return seite == "rechts" and versatz == 0 and not dupliziert and not kabel_getauscht


func _ursache_bekannt() -> bool:
	return identifiziert


func admin_ziel() -> String:
	if not identifiziert:
		return "Werkstatt-PC: Anzeige > Identifizieren"
	if seite != "rechts":
		return "Anzeige 2 rechts neben 1 ziehen, Übernehmen"
	if versatz > 0:
		return "Anzeige 2 oben bündig ausrichten, Übernehmen"
	if not test_ok:
		return "Gespräch: Maus-Test"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not identifiziert:
		return "Welcher Monitor ist für Fenster „1“ und welcher „2“? Identifizieren zeigt es auf den Bildschirmen."
	return "Die Anordnung in den Anzeigeeinstellungen muss dem Tisch entsprechen: 2 rechts, oben bündig. Kabel bleiben, wie sie sind."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"kabel":
			return kabel_getauscht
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
	var bronze: bool = seite == "rechts" or kabel_getauscht or dupliziert
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("oben") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Maus geht rechts über"],
		[_behoben(), "Anordnung wie auf dem Tisch, Hauptanzeige bleibt"],
		[test_ok, "Funktionstest: Maus und Fenster"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Monitore identifiziert"],
		[asked.has("oben"), "Versatz in der Höhe erfragt"],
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
	var s := "Fragen: was (Übergang links), seit wann (Umbau), oben (hängt). Kabel nicht tauschen. "
	s += "Anzeige: Identifizieren (1 links, 2 rechts), Anzeige 2 rechts neben 1 ziehen, oben bündig ausrichten, Übernehmen. "
	s += "Maus-Test oben und unten, Ticket, Meister informieren."
	return s
