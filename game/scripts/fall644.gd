class_name Fall644
extends FallAdmin
## Auftrag 6.44: „Headset vorne am PC bleibt stumm“ – Am Werkstatt-PC steckt das Headset in der Kopfhörerbuchse
## der Frontblende, der Ton kommt aber weiter aus den Lautsprechern hinten. In der Arkon Audiokonsole ist nach dem
## Treiber-Update „Buchsenerkennung der Frontblende deaktivieren“ angehakt: die Karte meldet das Einstecken vorne nicht,
## Fenster OS kennt nur „Lautsprecher (Arkon HD Audio)“. Methode: Testton mit Headset vorne (Lautsprecher spielen),
## Gegenprobe hinten (Headset geht, Kabel und Headset in Ordnung), Sound-Einstellungen (kein Kopfhörer-Gerät),
## Audiokonsole über werkstatt_pc_optionen() (Front-Anschlüsse grau, Haken entfernen); Test vorne im Gespräch.
## Notlösung: Lautsprecher hinten abziehen und Headset hinten stecken (Bronze). Falle: Audiotreiber deinstallieren
## (Basistreiber, Frontbuchse weiter tot, −5). Fangfrage: Frontblende defekt, Gehäuse tauschen.
## Fehlerbild: hw-front-audio-erkennung. Koordinaten: Werkstatt-PC WB2, Headset im Gespräch.
const FRAGEN_644 := [
	{"id": "was", "frage": "Was passiert, wenn Sie das Headset vorne einstecken?",
		"antwort": "Gar nichts. Der Ton läuft weiter über die Boxen, im Headset ist es still.",
		"notiz": "Headset vorne stumm, Ton bleibt auf den Lautsprechern."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit Montag. Da hat der PC über Nacht Updates gemacht, auch irgendwas mit Audio.",
		"notiz": "Seit einem Audiotreiber-Update."},
	{"id": "anderes", "frage": "Geht das Headset an einem anderen Gerät?",
		"antwort": "Am Handy geht es, mit dem Adapter. Am Notebook von Jonas auch.",
		"notiz": "Headset an anderen Geräten in Ordnung."},
	# Fangfrage
	{"id": "gehaeuse", "falle": true, "frage": "Die Frontbuchse ist hinüber, wir tauschen das Gehäuse.",
		"antwort": "Für eine Buchse ein ganzes Gehäuse? Die hat doch bis Freitag funktioniert.",
		"notiz": "Falle: Frontbuchse ist in Ordnung."},
]

const ZEILEN_644 := [
	{"id": "fa", "text": "Auftrag: Headset an der Frontbuchse stumm, Ton bleibt auf den Lautsprechern"},
	{"id": "befund", "text": "Befund: Gegenprobe hinten geht, Audiokonsole: Buchsenerkennung der Frontblende deaktiviert"},
	{"id": "gehaeuse", "text": "Gehäuse mit Frontblende getauscht"},
	{"id": "inst", "text": "Audiokonsole: Buchsenerkennung der Frontblende wieder aktiviert"},
	{"id": "test1", "text": "Test: Headset vorne, Testton im Headset, Lautsprecher still"},
	{"id": "kunde", "text": "Meister informiert: Einstellung nach Treiber-Updates prüfen"},
]

var erkennung_aus := true
var treiber_weg := false
var hinten := false
var befund_vorne := false
var befund_hinten := false
var befund_sound := false
var befund_konsole := false
var test_ok := false


func _init() -> void:
	last_line = "Mein Headset vorne am Werkstatt-PC geht nicht mehr. Der Ton kommt immer aus den Boxen. Ich kann so keine Kundengespräche führen."


func auftrag_id() -> String:
	return "6.44"


func titel() -> String:
	return "Auftrag 6.44: „Headset vorne am PC bleibt stumm“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_644


func ticket_zeilen() -> Array:
	return ZEILEN_644


func ticket_nr() -> String:
	return "#20261225-644"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder telefoniert über das Headset am Werkstatt-PC.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Einstellungen > Sound (Ausgabegeräte)", sound_seite], ["Arkon Audiokonsole", konsole], ["Geräte-Manager > Audio > Arkon HD Audio", geraet_seite]]


## Erkennt die Karte das Headset in der Frontbuchse?
func front_geht() -> bool:
	return not erkennung_aus and not treiber_weg


func sound_seite() -> void:
	Game.add_time(15, "sicht")
	if not befund_sound:
		befund_sound = true
		log_event("Sound: nur Lautsprecher (Arkon HD Audio)")
	var t := "Einstellungen > System > Sound > Ausgabe\n\n"
	if front_geht():
		t += "(o) Kopfhörer (Arkon HD Audio) – Standard\n( ) Lautsprecher (Arkon HD Audio)"
	elif treiber_weg:
		t += "(o) Lautsprecher (Fenster-HD-Audiogerät)"
	else:
		t += "(o) Lautsprecher (Arkon HD Audio) – Standard\n\nWeitere Geräte: keine"
	Game.hud.show_dialog("Werkstatt-PC", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Sound")


func konsole() -> void:
	Game.add_time(20, "sicht")
	if treiber_weg:
		Game.hud.show_dialog("Werkstatt-PC", "Arkon Audiokonsole\n\nKein unterstütztes Audiogerät gefunden. Bitte den Arkon-Audiotreiber installieren.", [["Schließen", func(): Game.hud.close_dialog()]], "", "Audiokonsole")
		return
	if not befund_konsole:
		befund_konsole = true
		log_event("Audiokonsole: Buchsenerkennung Front %s" % ("aus" if erkennung_aus else "an"))
	var t := "Arkon Audiokonsole · Anschlüsse\n\nHinten: Line-Ausgang (grün) belegt – Lautsprecher\nVorne: Kopfhörer %s, Mikrofon %s\n\nErweiterte Geräteeinstellungen:\n[%s] Buchsenerkennung der Frontblende deaktivieren\n[ ] Alle Eingangsbuchsen als getrennte Geräte" % [("belegt" if front_geht() else "grau (nicht erkannt)"), ("frei" if front_geht() else "grau"), ("x" if erkennung_aus else " ")]
	var opts: Array = []
	if erkennung_aus:
		opts.append(["Haken „Buchsenerkennung deaktivieren“ entfernen", _erkennung.bind(false)])
	else:
		opts.append(["Haken „Buchsenerkennung deaktivieren“ setzen", _erkennung.bind(true)])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Audiokonsole")


func _erkennung(aus: bool) -> void:
	Game.add_time(10, "sicht")
	erkennung_aus = aus
	test_ok = false
	log_event("Buchsenerkennung Front %s" % ("deaktiviert" if aus else "aktiviert"))
	konsole()


func geraet_seite() -> void:
	Game.add_time(15, "sicht")
	var t := "Geräte-Manager > Audio, Video und Gamecontroller\n\n%s\nGerätestatus: Das Gerät ist betriebsbereit." % ("Fenster-HD-Audiogerät" if treiber_weg else "Arkon HD Audio (Treiber 6.0.9512, Montag)")
	var opts: Array = []
	if not treiber_weg:
		opts.append(["Gerät deinstallieren (Treiber entfernen)", _treiber_weg])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Geräte-Manager")


func _treiber_weg() -> void:
	Game.add_time(90, "sicht")
	if not treiber_weg:
		treiber_weg = true
		test_ok = false
		malus.append([-5, "Audiotreiber deinstalliert: Basistreiber ohne Audiokonsole, die Frontbuchse bleibt tot."])
		log_event("Audiotreiber deinstalliert (Falle)")
	geraet_seite()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Headset vorne einstecken, Testton abspielen", test_vorne])
	opts.append(["Gegenprobe: Headset hinten in den grünen Ausgang", test_hinten])
	if not hinten:
		opts.append(["Lautsprecher abziehen, Headset dauerhaft hinten stecken", _hinten])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func test_vorne() -> void:
	Game.add_time(45, "sicht")
	befund_vorne = true
	if front_geht():
		last_line = "Klick beim Einstecken, der Testton kommt im Headset, die Boxen sind still. So soll es sein."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Test: Headset vorne geht")
	else:
		last_line = "Headset vorne eingesteckt: Der Testton kommt aus den Boxen, im Headset ist nichts."
	talk_customer()


func test_hinten() -> void:
	Game.add_time(60, "sicht")
	befund_hinten = true
	log_event("Gegenprobe hinten: Headset geht")
	last_line = "Hinten im grünen Ausgang: Testton im Headset, klar und sauber. Headset und Kabel sind also in Ordnung."
	talk_customer()


func _hinten() -> void:
	Game.add_time(60, "sicht")
	hinten = true
	log_event("Lautsprecher ab, Headset hinten (Notlösung)")
	last_line = "Geht, aber jetzt muss ich unter den Tisch kriechen, wenn ich mal Musik über die Boxen will."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Buchsenerkennung der Frontblende)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also hat das Treiber-Update den Haken gesetzt. Nach dem nächsten Update schaue ich da selbst nach."
	log_event("Meister informiert (Frontbuchse)")
	talk_customer()


func _behoben() -> bool:
	return front_geht()


func _ursache_bekannt() -> bool:
	return befund_vorne and befund_konsole


func admin_ziel() -> String:
	if not befund_vorne:
		return "Gespräch: Headset vorne, Testton"
	if not befund_hinten:
		return "Gespräch: Gegenprobe hinten"
	if not befund_konsole:
		return "Werkstatt-PC: Arkon Audiokonsole"
	if erkennung_aus:
		return "Audiokonsole: Haken „Buchsenerkennung deaktivieren“ entfernen"
	if not test_ok:
		return "Gespräch: Headset vorne testen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_konsole:
		return "Hinten geht das Headset, vorne nicht. Merkt die Soundkarte überhaupt, dass vorne etwas steckt?"
	return "In der Arkon Audiokonsole ist die Buchsenerkennung der Frontblende abgeschaltet. Haken entfernen, vorne testen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt() and befund_hinten
		"gehaeuse":
			return false
		"inst":
			return not erkennung_aus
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
	var bronze: bool = front_geht() or hinten
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and befund_hinten and befund_sound and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Headset gibt Ton aus"],
		[_behoben(), "Frontbuchse wieder erkannt, Lautsprecher bleiben"],
		[test_ok, "Funktionstest: Headset vorne"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Gegenprobe hinten und Audiokonsole belegt"],
		[befund_hinten and befund_sound, "Gegenprobe hinten und Ausgabegeräte geprüft"],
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
	var s := "Fragen: was (Ton bleibt auf den Boxen), seit wann (Treiber-Update), anderes Gerät (Headset geht). Frontblende ist nicht defekt. "
	s += "Test vorne (Boxen spielen), Gegenprobe hinten (Headset geht), Sound-Einstellungen (nur Lautsprecher), "
	s += "Arkon Audiokonsole: Haken „Buchsenerkennung der Frontblende deaktivieren“ entfernen. Test vorne, Ticket, Meister informieren."
	return s
