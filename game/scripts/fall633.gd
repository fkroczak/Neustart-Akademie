class_name Fall633
extends FallAdmin
## Auftrag 6.33: „Monitor bleibt nach der Mittagspause schwarz“ – Am Werkstatt-PC schaltet Fenster OS den Bildschirm nach
## zehn Minuten aus. Der Monitor (DisplayPort) geht dann in den DP-Tiefschlaf und meldet sich am Anschluss ab; beim Aufwecken
## erkennt die Grafikkarte ihn nicht wieder („Kein Signal“), erst Kabel ziehen oder Monitor aus/an hilft.
## Methode: Test im Gespräch (Win+L, Bildschirm aus abwarten – zum Testen die Zeit kurz auf 1 Minute stellen), Grafikzentrale
## über den Werkstatt-PC (Anzeige 1 nach dem Aufwecken: nicht verbunden), Monitormenü im Gespräch: „DP-Tiefschlaf: Ein“ auf
## Aus; danach Test und die Zeit wieder auf 10 Minuten. Falle: Bildschirm nie ausschalten (Bronze, −5); Fangfrage: neuer
## Monitor. Fehlerbild: per-dp-tiefschlaf. Koordinaten: Werkstatt-PC auf Werkbank 2.
const FRAGEN_633 := [
	{"id": "was", "frage": "Was passiert genau nach der Pause?",
		"antwort": "Ich wackle an der Maus, der PC läuft, aber der Monitor sagt „Kein Signal“ und geht wieder aus. Erst wenn ich das Kabel ziehe und wieder stecke, kommt das Bild.",
		"notiz": "Nach Bildschirm-aus: Kein Signal, Kabel ziehen hilft."},
	{"id": "fenster", "frage": "Sind danach Ihre Fenster noch da, wo sie waren?",
		"antwort": "Nein, alles ist klein zusammengeschoben, als hätte der PC kurz einen anderen Bildschirm gehabt.",
		"notiz": "Fenster verschoben: Monitor war abgemeldet."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit wir den Monitor gegen den neuen mit DisplayPort getauscht haben. Der alte hing an HDMI.",
		"notiz": "Seit neuem DP-Monitor."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Der Monitor hat einen Fehler, ich bestelle einen anderen.",
		"antwort": "Der ist doch nagelneu und das Bild ist super – nur das Aufwachen klappt nicht.",
		"notiz": "Falle: Monitor ist in Ordnung."},
]

const ZEILEN_633 := [
	{"id": "fa", "text": "Auftrag: Monitor bleibt nach Bildschirm-Ruhezustand schwarz („Kein Signal“)"},
	{"id": "befund", "text": "Befund: DP-Tiefschlaf des Monitors meldet ihn ab, Grafikkarte erkennt ihn beim Aufwecken nicht"},
	{"id": "neu", "text": "Monitor als defekt getauscht"},
	{"id": "inst", "text": "Monitormenü: DP-Tiefschlaf aus, Bildschirm-aus-Zeit wieder 10 Minuten"},
	{"id": "test1", "text": "Test: Bildschirm aus und wieder an, Bild sofort da, Fenster an ihrem Platz"},
	{"id": "kunde", "text": "Meister informiert: Einstellung im Monitor, nicht am PC"},
]

var tiefschlaf := true
var aus_min := 10
var nie_aus := false
var befund_schwarz := false
var befund_grafik := false
var befund_osd := false
var test_ok := false


func _init() -> void:
	last_line = "Nach jeder Pause bleibt mein Monitor schwarz – ich muss jedes Mal das Kabel ziehen. Kannst du das abstellen?"


func auftrag_id() -> String:
	return "6.33"


func titel() -> String:
	return "Auftrag 6.33: „Monitor bleibt nach der Mittagspause schwarz“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_633


func ticket_zeilen() -> Array:
	return ZEILEN_633


func ticket_nr() -> String:
	return "#20261225-633"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder macht mittags Pause und sperrt dabei den Werkstatt-PC.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Arkon Grafikzentrale > Anzeige", grafikzentrale], ["Einstellungen > System > Energie: Bildschirm ausschalten nach", energie]]


func _haengt() -> bool:
	return tiefschlaf and not nie_aus


func grafikzentrale() -> void:
	Game.add_time(15, "sicht")
	var t := "Arkon Grafikzentrale · Anzeigen\n\nAnzeige 1: DisplayPort, 2560 × 1440, 60 Hz – verbunden\n\nEreignisse:\n"
	if befund_schwarz:
		t += "12:41 Anzeige 1: Hot-Plug-Signal verloren (Monitor abgemeldet)\n12:52 Aufwecken: keine Anzeige an DisplayPort gefunden\n12:53 Anzeige 1 nach erneutem Stecken erkannt"
		if not befund_grafik:
			befund_grafik = true
			log_event("Grafikzentrale: Hot-Plug verloren beim Bildschirm-aus")
	else:
		t += "(keine)"
	Game.hud.show_dialog("Werkstatt-PC", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Arkon Grafikzentrale")


func energie() -> void:
	Game.add_time(15, "sicht")
	var t := "Energie · Bildschirm ausschalten nach (Netzbetrieb): %s" % ("Nie" if nie_aus else "%d Minute%s" % [aus_min, "" if aus_min == 1 else "n"])
	var opts: Array = []
	if aus_min != 1 or nie_aus:
		opts.append(["1 Minute (zum Testen)", _aus.bind(1)])
	if aus_min != 10 or nie_aus:
		opts.append(["10 Minuten", _aus.bind(10)])
	if not nie_aus:
		opts.append(["Nie", _nie])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Einstellungen")


func _aus(m: int) -> void:
	Game.add_time(5, "sicht")
	aus_min = m
	nie_aus = false
	log_event("Bildschirm aus nach %d min" % m)
	energie()


func _nie() -> void:
	Game.add_time(5, "sicht")
	nie_aus = true
	test_ok = false
	malus.append([-5, "Bildschirm nie ausschalten – der Fehler bleibt, der Monitor läuft rund um die Uhr."])
	log_event("Bildschirm nie aus (Falle)")
	energie()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Win+L, warten bis der Bildschirm ausgeht, dann Maus bewegen", ruhe_test])
	opts.append(["Monitormenü öffnen: System > DP-Tiefschlaf (jetzt %s)" % ("Ein" if tiefschlaf else "Aus"), osd])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func ruhe_test() -> void:
	if nie_aus:
		Game.add_time(120, "sicht")
		last_line = "Zwei Minuten gewartet – der Bildschirm geht gar nicht mehr aus."
		talk_customer()
		return
	Game.add_time(aus_min * 60 + 45, "sicht")
	if tiefschlaf:
		last_line = "Bildschirm aus, Monitor-LED wird orange. Maus bewegt: „Kein Signal“ – der Monitor geht wieder schlafen. Erst Kabel ziehen hilft."
		if not befund_schwarz:
			befund_schwarz = true
			log_event("Test: nach Bildschirm-aus kein Signal")
	else:
		last_line = "Bildschirm aus, Maus bewegt – Bild ist nach zwei Sekunden da, alle Fenster an ihrem Platz."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Test: Bild nach dem Aufwecken da")
	talk_customer()


func osd() -> void:
	Game.add_time(20, "sicht")
	if not befund_osd:
		befund_osd = true
		log_event("Monitormenü: DP-Tiefschlaf %s" % ("Ein" if tiefschlaf else "Aus"))
	var t := "Monitormenü · System\n\nDP-Tiefschlaf: %s\n(Ein: Monitor meldet sich im Standby am DisplayPort ab, spart 0,2 W)\nEingang automatisch: Ein" % ("Ein" if tiefschlaf else "Aus")
	var opts: Array = []
	opts.append(["DP-Tiefschlaf: %s" % ("Aus" if tiefschlaf else "Ein"), _tiefschlaf_umschalten])
	opts.append(["Zurück", talk_customer])
	Game.hud.show_dialog("Monitor", t, opts, "", "Monitormenü")


func _tiefschlaf_umschalten() -> void:
	Game.add_time(10, "sicht")
	tiefschlaf = not tiefschlaf
	test_ok = false
	log_event("DP-Tiefschlaf %s" % ("ein" if tiefschlaf else "aus"))
	osd()


func informieren_text() -> String:
	return "Meister informieren (Einstellung im Monitor)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der Monitor hat sich also selbst abgemeldet. Gut zu wissen – den zweiten neuen stelle ich gleich mit um."
	log_event("Meister informiert (DP-Tiefschlaf)")
	talk_customer()


func _behoben() -> bool:
	return not tiefschlaf and not nie_aus


func _ursache_bekannt() -> bool:
	return befund_schwarz and befund_grafik and befund_osd


func admin_ziel() -> String:
	if not befund_schwarz:
		return "Gespräch: Ruhezustand testen (Zeit zum Testen auf 1 Minute)"
	if not befund_grafik:
		return "Werkstatt-PC: Arkon Grafikzentrale > Anzeige (Ereignisse)"
	if tiefschlaf:
		return "Gespräch: Monitormenü, DP-Tiefschlaf aus"
	if not test_ok:
		return "Gespräch: erneut testen"
	if aus_min != 10:
		return "Energie: Bildschirm ausschalten wieder nach 10 Minuten"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_grafik:
		return "Kabel ziehen hilft, Fenster sind verschoben: Der Monitor war für den PC weg. Was macht er im Standby?"
	return "Der Monitor soll sich im Standby nicht am DisplayPort abmelden. Bildschirm-aus am PC bleibt."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return _behoben() and aus_min == 10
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
	var bronze: bool = not _haengt()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and aus_min == 10 and asked.has("fenster") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Bild nach der Pause wieder da"],
		[_behoben(), "DP-Tiefschlaf aus, Bildschirm-aus am PC bleibt"],
		[test_ok, "Funktionstest: Bildschirm aus und wieder an"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Abmeldung in der Grafikzentrale und Monitormenü belegt"],
		[aus_min == 10, "Bildschirm-aus-Zeit nach dem Test zurückgestellt"],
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
	var s := "Fragen: was passiert (Kein Signal, Kabel ziehen hilft), Fenster verschoben (ja), seit wann (neuer DP-Monitor). Kein neuer Monitor. "
	s += "Bildschirm-aus zum Testen auf 1 Minute, Win+L und warten (Kein Signal), Grafikzentrale: Hot-Plug verloren. Monitormenü: DP-Tiefschlaf aus. "
	s += "Erneut testen, Zeit zurück auf 10 Minuten. Nicht „Nie“ einstellen. Ticket, Meister informieren."
	return s
