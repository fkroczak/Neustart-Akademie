class_name Fall626
extends FallAdmin
## Auftrag 6.26: „Scanner zieht mehrere Blätter auf einmal ein“ – Beim Scannen über den automatischen Vorlageneinzug
## (ADF) des Werkstatt-Lasers fehlen Seiten oder es kommt „Doppeleinzug“. Nach gut 118 000 Einzügen ist die
## Einzugsrolle glatt und das Trennpad abgenutzt (Lebensdauer laut Hersteller 100 000 Einzüge).
## Methode: Testscan mit 20 Blatt (17 erkannt, Doppeleinzug), Weboberfläche am Werkstatt-PC
## (`werkstatt_pc_optionen()`): Verbrauchsmaterial und Wartung (Zähler ADF-Wartungskit 118 %), ADF-Deckel öffnen und
## Rolle/Pad ansehen, Gerät ausschalten, beide Teile aus dem ADF-Wartungskit im Ersatzteilkarton tauschen, einschalten,
## Testscan, Zähler zurücksetzen. Nur reinigen hilft kurz (19 von 20), nur die Rolle tauschen ebenso; Papier auffächern
## ist eine Ablenkung, Tausch im eingeschalteten Zustand kostet Abzug. Fangfrage: neues Gerät.
## Fehlerbild: peri-adf-einzug. Koordinaten: Werkbank 2, Gerät neben dem Serverschrank (im Gespräch).

const EINZUEGE := 118402
const LEBENSDAUER := 100000

const FRAGEN_626 := [
	{"id": "was", "frage": "Was passiert genau beim Scannen?",
		"antwort": "Ich leg 20 Lieferscheine ein, raus kommt ein PDF mit 17 Seiten. Manchmal piept er auch „Doppeleinzug“ und bricht ab.",
		"notiz": "Seiten fehlen, Doppeleinzug – ADF zieht mehrere Blätter."},
	{"id": "seit", "frage": "Seit wann? Wie viel wird gescannt?",
		"antwort": "Schleichend, seit ein paar Wochen. Gescannt wird viel – jeden Abend alle Lieferscheine, das Gerät ist jetzt gut vier Jahre alt.",
		"notiz": "Schleichend schlechter, hohe Scanmenge seit 4 Jahren – Verschleiß?"},
	{"id": "papier", "frage": "Welches Papier – feucht, geklammert, Durchschläge?",
		"antwort": "Normale Lieferscheine, 80 Gramm. Die Klammern machen wir vorher raus.",
		"notiz": "Papier unauffällig, Klammern entfernt."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Der Einzug ist hin, wir brauchen ein neues Gerät.",
		"antwort": "Für über tausend Euro? Drucken tut er doch einwandfrei.",
		"notiz": "Falle: ganzes Gerät ersetzen statt Verschleißteile."},
]

const ZEILEN_626 := [
	{"id": "fa", "text": "Auftrag: Vorlageneinzug des Werkstatt-Lasers zieht mehrere Blätter ein, Seiten fehlen"},
	{"id": "befund", "text": "Befund: 118 402 ADF-Einzüge (Lebensdauer 100 000), Einzugsrolle glatt, Trennpad abgenutzt"},
	{"id": "neu", "text": "Multifunktionsgerät defekt, Neugerät angeboten"},
	{"id": "inst", "text": "Gerät ausgeschaltet, Einzugsrolle und Trennpad aus dem ADF-Wartungskit getauscht, Zähler zurückgesetzt"},
	{"id": "test1", "text": "Test: 20 Blatt über den Einzug gescannt, 20 Seiten im PDF"},
	{"id": "kunde", "text": "Meister informiert: ADF-Wartungskit alle 100 000 Einzüge, Zähler in der Weboberfläche"},
]

var an := true
var rolle_neu := false
var pad_neu := false
var gereinigt := false
var unter_strom := false
var zaehler_reset := false
var befund_zaehler := false
var befund_sicht := false
var test_ok := false


func _init() -> void:
	last_line = "Der Scanner am Werkstatt-Laser verschluckt Seiten. Ich leg 20 rein und hab 17 im PDF. Kannst du dir das ansehen?"


func auftrag_id() -> String:
	return "6.26"


func titel() -> String:
	return "Auftrag 6.26: „Scanner zieht mehrere Blätter auf einmal ein“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_626


func ticket_zeilen() -> Array:
	return ZEILEN_626


func ticket_nr() -> String:
	return "#20261224-626"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder scannt abends die Lieferscheine.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Weboberfläche Werkstatt-Laser (Wartung)", weboberflaeche]]


func _prozent() -> int:
	if zaehler_reset:
		return 0
	return int(round(EINZUEGE * 100.0 / LEBENSDAUER))


func weboberflaeche() -> void:
	Game.add_time(30, "sicht")
	if not an:
		Game.hud.show_dialog("Werkstatt-PC", "http://10.20.0.20 – Die Website ist nicht erreichbar.\nERR_CONNECTION_TIMED_OUT\n\n(Das Gerät ist ausgeschaltet.)", [["Schließen", func(): Game.hud.close_dialog()]], "", "Weitblick Browser")
		return
	if not zaehler_reset and not befund_zaehler:
		befund_zaehler = true
		log_event("Weboberfläche: ADF-Wartungskit 118 %% (%d Einzüge)" % EINZUEGE)
	var t := "Werkstatt-Laser · Verbrauchsmaterial und Wartung\n\nToner TN-400            62 %%\nTrommel DR-400          41 %%\nFixiereinheit           38 %%\nADF-Wartungskit         %d %%%s\n\nSeitenzähler Druck:     214 077\nADF-Einzüge gesamt:     %d\nseit letztem Kitwechsel: %d" % [_prozent(), "   ERSETZEN" if _prozent() >= 100 else "", EINZUEGE + (20 if test_ok else 0), 0 if zaehler_reset else EINZUEGE]
	var opts: Array = []
	if rolle_neu and pad_neu and not zaehler_reset:
		opts.append(["Zähler „ADF-Wartungskit“ zurücksetzen", _zaehler_zuruecksetzen])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Weboberfläche Werkstatt-Laser")


func _zaehler_zuruecksetzen() -> void:
	Game.add_time(15, "sicht")
	zaehler_reset = true
	log_event("Zähler ADF-Wartungskit zurückgesetzt")
	weboberflaeche()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testscan: 20 Blatt über den Einzug scannen", testscan])
	opts.append(["ADF-Deckel öffnen, Einzugsrolle und Trennpad ansehen", ansehen])
	opts.append(["Papier vor dem Einlegen auffächern", auffaechern])
	if not gereinigt and not (rolle_neu and pad_neu):
		opts.append(["Rolle und Pad mit Isopropanol reinigen", reinigen])
	opts.append(["Gerät ausschalten" if an else "Gerät einschalten", schalten])
	if not rolle_neu:
		opts.append(["Einzugsrolle aus dem ADF-Wartungskit einsetzen", rolle_tauschen])
	if not pad_neu:
		opts.append(["Trennpad aus dem ADF-Wartungskit einsetzen", pad_tauschen])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func _seiten() -> int:
	if rolle_neu and pad_neu:
		return 20
	if rolle_neu or pad_neu or gereinigt:
		return 19
	return 17


func testscan() -> void:
	Game.add_time(90, "sicht")
	if not an:
		last_line = "Das Display ist dunkel – das Gerät ist aus."
		talk_customer()
		return
	var n := _seiten()
	if n == 20:
		last_line = "20 Blatt rein, PDF mit 20 Seiten, alle in der richtigen Reihenfolge. Kein Piepen."
		if not test_ok:
			test_ok = true
			log_event("Testscan: 20 von 20 Seiten")
	elif n == 19:
		last_line = "Besser, aber Seite 12 fehlt – zwei Blätter sind zusammen durchgerutscht."
		log_event("Testscan: 19 von 20 Seiten")
	else:
		last_line = "PDF mit 17 Seiten. Beim zweiten Versuch piept es: „Doppeleinzug – Vorlage entfernen“."
		log_event("Testscan: 17 von 20 Seiten, Doppeleinzug")
	talk_customer()


func ansehen() -> void:
	Game.add_time(45, "sicht")
	if rolle_neu and pad_neu:
		last_line = "Die neue Rolle ist griffig und matt, das Pad hat eine raue Oberfläche."
	else:
		befund_sicht = true
		last_line = "Die Einzugsrolle ist %s, das Trennpad %s." % ["neu und griffig" if rolle_neu else "glatt und glänzt", "neu" if pad_neu else "in der Mitte blank gerieben"]
		log_event("ADF: Rolle %s, Pad %s" % ["neu" if rolle_neu else "glatt", "neu" if pad_neu else "abgenutzt"])
	talk_customer()


func auffaechern() -> void:
	Game.add_time(20, "sicht")
	last_line = "Aufgefächert, glatt gestoßen. Am Einzug ändert das nichts – die Blätter kleben nicht zusammen."
	log_event("Papier aufgefächert (ohne Wirkung)")
	talk_customer()


func reinigen() -> void:
	Game.add_time(120, "reinigen")
	gereinigt = true
	last_line = "Rolle und Pad mit Isopropanol abgewischt. Die Rolle bleibt glatt – das Gummi ist abgefahren, nicht schmutzig."
	log_event("Rolle und Pad gereinigt")
	talk_customer()


func schalten() -> void:
	Game.add_time(20 if an else 60, "sicht")
	an = not an
	last_line = "Ausgeschaltet, Display dunkel." if not an else "Eingeschaltet, nach einer Minute „Bereit“."
	log_event("Werkstatt-Laser %s" % ("aus" if not an else "an"))
	talk_customer()


func _tausch(was: String) -> void:
	if an and not unter_strom:
		unter_strom = true
		malus.append([-5, "Teile im eingeschalteten Gerät getauscht."])
		log_event("Tausch bei eingeschaltetem Gerät")


func rolle_tauschen() -> void:
	Game.add_time(180, "schrauben")
	_tausch("rolle")
	rolle_neu = true
	test_ok = false
	last_line = "Alte Rolle ausgeklipst, neue eingesetzt, bis sie einrastet."
	log_event("Einzugsrolle getauscht")
	talk_customer()


func pad_tauschen() -> void:
	Game.add_time(120, "schrauben")
	_tausch("pad")
	pad_neu = true
	test_ok = false
	last_line = "Trennpad an den zwei Laschen herausgezogen, neues eingesetzt."
	log_event("Trennpad getauscht")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Wartungskit alle 100 000 Einzüge)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also ein Verschleißteil wie beim Auto. Ich setz das Wartungskit auf die Bestellliste, wenn der Zähler wieder rot wird."
	log_event("Meister informiert (ADF-Wartungskit)")
	talk_customer()


func _behoben() -> bool:
	return rolle_neu and pad_neu


func _ursache_bekannt() -> bool:
	return befund_zaehler and befund_sicht and asked.has("seit")


func admin_ziel() -> String:
	if not befund_zaehler:
		return "Stehpult: Weboberfläche, Verbrauchsmaterial und Wartung"
	if not befund_sicht:
		return "Gespräch: ADF-Deckel öffnen, Rolle und Pad ansehen"
	if not _behoben() and an:
		return "Gerät ausschalten, dann Rolle und Pad tauschen"
	if not _behoben():
		return "Einzugsrolle und Trennpad aus dem Wartungskit einsetzen"
	if not an:
		return "Gerät einschalten"
	if not test_ok:
		return "Testscan mit 20 Blatt"
	if not zaehler_reset:
		return "Weboberfläche: Zähler ADF-Wartungskit zurücksetzen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_zaehler:
		return "Der Einzug ist ein Verschleißteil. Die Weboberfläche zählt, wie viele Blätter schon durchgelaufen sind."
	return "Rolle und Trennpad gehören zusammen getauscht – Gerät vorher ausschalten. Danach den Zähler zurücksetzen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_zaehler and befund_sicht
		"neu":
			return false
		"inst":
			return _behoben() and not unter_strom and zaehler_reset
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
	var bronze: bool = _behoben()
	var silver: bool = _behoben() and an and not unter_strom and test_ok and zaehler_reset and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Einzugsrolle und Trennpad getauscht"],
		[_behoben() and not unter_strom and zaehler_reset, "Im ausgeschalteten Gerät getauscht, Zähler zurückgesetzt"],
		[test_ok, "Funktionstest: 20 von 20 Seiten"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Zähler und Verschleiß belegt"],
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
	var s := "Fragen: was passiert (17 von 20, Doppeleinzug), seit wann (schleichend, viel Scanvolumen), Papier (unauffällig). Kein Neugerät. "
	s += "Testscan, Weboberfläche: ADF-Wartungskit 118 %. ADF-Deckel öffnen: Rolle glatt, Pad blank. Gerät ausschalten, "
	s += "Rolle und Pad aus dem Wartungskit tauschen (nur reinigen oder nur ein Teil hilft nicht ganz), einschalten, Testscan 20 von 20, Zähler zurücksetzen. Ticket, Meister informieren."
	return s
