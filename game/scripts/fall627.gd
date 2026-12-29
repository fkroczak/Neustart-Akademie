class_name Fall627
extends FallAdmin
## Auftrag 6.27: „Maus macht Doppelklick statt Einfachklick“ – Die Maus am Werkstatt-PC (Werkbank 2) öffnet Ordner
## beim einfachen Anklicken, Dateien landen beim Ziehen im falschen Ordner. Der Mikroschalter der linken Taste prellt
## (verschlissen nach Jahren): Ein Klick erzeugt manchmal zwei Ereignisse im Abstand von 10–40 ms.
## Methode: Klicktest am Werkstatt-PC (`werkstatt_pc_optionen()`, 20 Einzelklicks zählen, Abstand der Doppelereignisse),
## Gegenprobe mit der Werkstatt-Maus am selben PC (sauber = Maus defekt, nicht PC/Treiber), Maus gegen Ersatz aus dem
## Karton tauschen, Klicktest wiederholen. Fallen: Doppelklickgeschwindigkeit in den Mauseigenschaften verstellen
## (verdeckt nichts, Abzug), Treiber neu installieren (Ablenkung). Fangfrage: neuen PC. Fehlerbild: peri-maus-prellt.
## Koordinaten: Werkbank 2, Maus im Gespräch.

const FRAGEN_627 := [
	{"id": "was", "frage": "Was passiert genau?",
		"antwort": "Ich klick einmal auf einen Ordner und er geht auf. Beim Ziehen lässt die Maus mittendrin los, dann liegt die Datei irgendwo.",
		"notiz": "Einfachklick wird zum Doppelklick, Ziehen bricht ab."},
	{"id": "seit", "frage": "Seit wann? Wie alt ist die Maus?",
		"antwort": "Seit ein paar Wochen, immer schlimmer. Die Maus ist uralt, die hab ich mitgebracht, als ich angefangen hab.",
		"notiz": "Schleichend schlimmer, Maus mehrere Jahre alt – Verschleiß."},
	{"id": "andere", "frage": "Passiert das auch mit einer anderen Maus?",
		"antwort": "Keine Ahnung, ich hab nur die.",
		"notiz": "Keine Gegenprobe bisher."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Der PC spinnt, wir brauchen einen neuen.",
		"antwort": "Wegen der Maus? Der PC ist doch erst ein Jahr alt.",
		"notiz": "Falle: PC tauschen statt Maus prüfen."},
]

const ZEILEN_627 := [
	{"id": "fa", "text": "Auftrag: Maus am Werkstatt-PC löst ungewollte Doppelklicks aus"},
	{"id": "befund", "text": "Befund: Klicktest 20 Klicks = 27 Ereignisse, Abstand 12–38 ms; Werkstatt-Maus am selben PC sauber"},
	{"id": "treiber", "text": "Maustreiber neu installiert"},
	{"id": "inst", "text": "Maus gegen Ersatzmaus getauscht, Doppelklickgeschwindigkeit unverändert"},
	{"id": "test1", "text": "Test: Klicktest 20 Klicks = 20 Ereignisse"},
	{"id": "kunde", "text": "Jonas informiert: Mikroschalter verschlissen, alte Maus entsorgt"},
]

var maus := "alt"
var gegenprobe := false
var gegen_ok := false
var dk_verstellt := false
var treiber := false
var befund_test := false
var test_ok := false


func _init() -> void:
	last_line = "Meine Maus macht Doppelklicks, wo ich nur einmal klicke. Das nervt total. Kannst du dir das ansehen?"


func auftrag_id() -> String:
	return "6.27"


func titel() -> String:
	return "Auftrag 6.27: „Maus macht Doppelklick statt Einfachklick“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_627


func ticket_zeilen() -> Array:
	return ZEILEN_627


func ticket_nr() -> String:
	return "#20261224-627"


func kunde() -> Dictionary:
	return {"name": "Jonas", "kuerzel": "JO", "rolle": "Auszubildender (intern)",
		"info": "Jonas arbeitet am Werkstatt-PC auf Werkbank 2.", "farbe": Color(0.3, 0.42, 0.36)}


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
	return [["Klicktest (Werkstatt-Werkzeug)", klicktest], ["Mauseigenschaften (main.cpl)", mauseigenschaften]]


func _ereignisse() -> int:
	if gegenprobe:
		return 20
	return 27 if maus == "alt" else 20


func klicktest() -> void:
	Game.add_time(60, "sicht")
	var n := _ereignisse()
	var welche := "Werkstatt-Maus (Gegenprobe)" if gegenprobe else ("Ersatzmaus" if maus == "neu" else "Maus von Jonas")
	var t := "Klicktest · %s\n\n20 Einzelklicks mit der linken Taste, langsam.\n\nKlicks gezählt:      20\nEreignisse erkannt:  %d\n" % [welche, n]
	if n > 20:
		t += "Doppelereignisse:    %d (Abstand 12–38 ms)\n\nEin Mensch klickt nicht zweimal in 12 ms – das ist Kontaktprellen." % (n - 20)
		if not befund_test:
			befund_test = true
			log_event("Klicktest: 20 Klicks = %d Ereignisse, Abstand 12–38 ms" % n)
	else:
		t += "Doppelereignisse:    0\n\nAlle Klicks sauber."
		if gegenprobe and not gegen_ok:
			gegen_ok = true
			log_event("Gegenprobe Werkstatt-Maus: 20 von 20")
		elif not gegenprobe and maus == "neu" and not test_ok:
			test_ok = true
			log_event("Test Ersatzmaus: 20 von 20")
	Game.hud.show_dialog("Werkstatt-PC", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Klicktest")


func mauseigenschaften() -> void:
	Game.add_time(30, "sicht")
	var t := "Eigenschaften von Maus · Tasten\n\nDoppelklickgeschwindigkeit: %s\nPrimäre und sekundäre Taste umschalten: aus\nKlickEinrasten: aus" % ("ganz langsam (verstellt)" if dk_verstellt else "mittel (Standard)")
	var opts: Array = []
	if not dk_verstellt:
		opts.append(["Doppelklickgeschwindigkeit auf „ganz langsam“", _dk.bind(true)])
	else:
		opts.append(["Doppelklickgeschwindigkeit zurück auf Standard", _dk.bind(false)])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "main.cpl")


func _dk(an: bool) -> void:
	Game.add_time(15, "sicht")
	if an and not dk_verstellt:
		malus.append([-5, "Doppelklickgeschwindigkeit verstellt – ändert am Prellen nichts, Jonas muss jetzt langsamer doppelklicken."])
		log_event("Doppelklickgeschwindigkeit ganz langsam (Falle)")
	elif not an:
		log_event("Doppelklickgeschwindigkeit zurück auf Standard")
	dk_verstellt = an
	mauseigenschaften()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not gegenprobe:
		opts.append(["Werkstatt-Maus zur Gegenprobe anstecken", gegen])
	else:
		opts.append(["Werkstatt-Maus wieder abziehen", gegen])
	if not treiber:
		opts.append(["Maustreiber neu installieren", treiber_neu])
	if maus == "alt":
		opts.append(["Maus von Jonas gegen Ersatzmaus aus dem Karton tauschen", tauschen])
	opts.append(["Jonas einen Ordner anklicken und eine Datei ziehen lassen", ausprobieren])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func gegen() -> void:
	Game.add_time(30, "sicht")
	gegenprobe = not gegenprobe
	last_line = "Werkstatt-Maus steckt, die alte liegt daneben." if gegenprobe else "Werkstatt-Maus wieder in der Schublade."
	log_event("Werkstatt-Maus %s" % ("angesteckt" if gegenprobe else "abgezogen"))
	talk_customer()


func treiber_neu() -> void:
	Game.add_time(240, "sicht")
	treiber = true
	last_line = "Treiber neu installiert, Neustart. Und … klick – Ordner geht auf. Gleich wie vorher."
	log_event("Maustreiber neu installiert (ohne Wirkung)")
	talk_customer()


func tauschen() -> void:
	Game.add_time(60, "sicht")
	maus = "neu"
	test_ok = false
	last_line = "Ersatzmaus angesteckt, Treiber lädt automatisch. Die alte kommt in die Elektroschrott-Kiste."
	log_event("Maus getauscht")
	talk_customer()


func ausprobieren() -> void:
	Game.add_time(45, "sicht")
	if gegenprobe or maus == "neu":
		last_line = "Einfachklick markiert nur, Ziehen klappt bis zum Ziel.%s" % (" Nur ist der Doppelklick jetzt so lahm …" if dk_verstellt else "")
	else:
		last_line = "Klick – Ordner geht auf. Beim Ziehen fällt die Datei auf halbem Weg in „Rechnungen“. Siehst du?"
	talk_customer()


func informieren_text() -> String:
	return "Jonas informieren (Mikroschalter verschlissen, Maus getauscht)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also war's wirklich die Maus und nicht ich. Gut zu wissen, dass man das messen kann."
	log_event("Jonas informiert (Prellen, Tausch)")
	talk_customer()


func _behoben() -> bool:
	return maus == "neu" and not gegenprobe and not dk_verstellt


func _ursache_bekannt() -> bool:
	return befund_test and gegen_ok and asked.has("seit")


func admin_ziel() -> String:
	if not befund_test:
		return "Stehpult, Werkstatt-PC: Klicktest"
	if not gegen_ok and maus == "alt":
		return "Gegenprobe: Werkstatt-Maus anstecken, Klicktest"
	if maus == "alt":
		return "Maus von Jonas gegen Ersatzmaus tauschen"
	if gegenprobe:
		return "Werkstatt-Maus wieder abziehen"
	if dk_verstellt:
		return "Mauseigenschaften: Doppelklickgeschwindigkeit zurück auf Standard"
	if not test_ok:
		return "Klicktest mit der Ersatzmaus"
	return "Dokumentieren [N], Jonas Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_test:
		return "Erst messen: Wie viele Ereignisse kommen bei 20 einzelnen Klicks an?"
	return "Mit einer zweiten Maus am selben PC trennst du Maus von PC und Treiber."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"treiber":
			return treiber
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
	var bronze: bool = maus == "neu"
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Maus getauscht"],
		[_behoben(), "Ersatzmaus angeschlossen, Werkstatt-Maus zurück, Mauseinstellungen unverändert"],
		[test_ok, "Funktionstest: Klicktest 20 von 20"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Prellen gemessen und mit Gegenprobe belegt"],
		[informed, "Jonas informiert"],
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
	var s := "Fragen: was passiert, seit wann (schleichend, alte Maus), andere Maus probiert (nein). Keinen neuen PC. "
	s += "Klicktest: 20 Klicks = 27 Ereignisse im Abstand von 12–38 ms (Prellen). Gegenprobe mit der Werkstatt-Maus: 20 von 20. "
	s += "Maus tauschen, Werkstatt-Maus abziehen, Klicktest 20 von 20. Doppelklickgeschwindigkeit und Treiber nicht anfassen. Ticket, Jonas informieren."
	return s
