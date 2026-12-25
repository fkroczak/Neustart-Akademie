class_name Fall629
extends FallAdmin
## Auftrag 6.29: „Lautsprecher am Empfang brummen ständig“ – Am Empfangs-PC (Werkbank 2 als Empfang) brummen die aktiven
## Lautsprecher mit 50 Hz, auch ohne Ton. Ursache ist eine Masseschleife: Die Lautsprecher hängen an der Wandsteckdose
## hinter dem Tresen, der PC an der Steckdosenleiste im Bodentank (anderer Stromkreis); über den Schutzleiter und den
## Schirm des Klinkenkabels fließt ein Ausgleichsstrom.
## Methode (Gespräch): hinhören (Brummen ohne Ton, ändert sich mit dem Lautstärkeregler der Boxen), Klinke abziehen
## (Brummen weg), PC aus, Kabel steckt (brummt weiter), Stromversorgung ansehen; Lautsprecher in dieselbe Leiste wie
## den PC (oder Masseschleifenfilter aus dem Karton), Testmusik. Pegel umverteilen (PC 100 %, Boxen leise) = Bronze;
## Schutzleiter abkleben bzw. Adapter ohne Schutzleiter = Falle (−20, lebensgefährlich). Fangfrage: neue Lautsprecher.
## Fehlerbild: peri-masseschleife. Koordinaten: Werkbank 2.
const FRAGEN_629 := [
	{"id": "was", "frage": "Wie klingt das Brummen, wann ist es da?",
		"antwort": "Ein tiefes Brummen, die ganze Zeit – auch wenn gar nichts läuft. Wenn ich am Knopf der Boxen lauter drehe, wird es lauter.",
		"notiz": "Dauerbrummen ohne Signal, folgt dem Regler der Boxen."},
	{"id": "seit", "frage": "Seit wann? Wurde am Empfang etwas umgebaut?",
		"antwort": "Seit dem Umbau letzte Woche. Der PC steht jetzt unter dem neuen Tresen, die Boxen oben drauf.",
		"notiz": "Seit Umbau: PC und Boxen an verschiedenen Steckdosen?"},
	{"id": "strom", "frage": "Wo sind PC und Lautsprecher eingesteckt?",
		"antwort": "Die Boxen hinten an der Wand, der PC unten an der Leiste im Bodentank. Wie es halt gepasst hat.",
		"notiz": "Zwei verschiedene Steckdosen/Stromkreise."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Die Boxen sind kaputt, wir brauchen neue.",
		"antwort": "Die sind doch fast neu und haben im alten Empfang nie gebrummt.",
		"notiz": "Falle: Boxen sind in Ordnung."},
]

const ZEILEN_629 := [
	{"id": "fa", "text": "Auftrag: aktive Lautsprecher am Empfang brummen"},
	{"id": "befund", "text": "Befund: Masseschleife – Brummen ohne Signal, weg ohne Klinke, bleibt bei ausgeschaltetem PC; Boxen und PC an verschiedenen Stromkreisen"},
	{"id": "neu", "text": "Lautsprecher getauscht"},
	{"id": "inst", "text": "Lautsprecher an dieselbe Steckdosenleiste wie der PC angeschlossen (Schutzleiter bleibt)"},
	{"id": "test1", "text": "Test: Musik und Pausen ohne Brummen"},
	{"id": "kunde", "text": "Meister informiert: Audiogeräte und PC an dieselbe Leiste, Schutzleiter nie unterbrechen"},
]

var boxen_ort := "wand"
var filter := false
var pegel := false
var pe_weg := false
var befund_hoeren := false
var befund_klinke := false
var befund_aus := false
var befund_strom := false
var test_ok := false


func _init() -> void:
	last_line = "Die Boxen am Empfang brummen ständig. Das nervt jeden Kunden, der reinkommt. Schaust du mal?"


func auftrag_id() -> String:
	return "6.29"


func titel() -> String:
	return "Auftrag 6.29: „Lautsprecher am Empfang brummen ständig“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_629


func ticket_zeilen() -> Array:
	return ZEILEN_629


func ticket_nr() -> String:
	return "#20261225-629"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder will am Empfang wieder Kundenvideos abspielen.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return []


## Fließt ein Ausgleichsstrom über den Schirm? (zwei Stromkreise, Schutzleiter an beiden Enden, kein Filter)
func schleife() -> bool:
	return boxen_ort == "wand" and not filter and not pe_weg


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Hinhören: nichts abspielen, Regler der Boxen auf- und zudrehen", hoeren])
	opts.append(["Klinkenstecker am PC abziehen und hinhören", klinke])
	opts.append(["PC herunterfahren, Klinke bleibt gesteckt, hinhören", pc_aus])
	opts.append(["Stromversorgung von PC und Lautsprechern ansehen", strom])
	if boxen_ort == "wand":
		opts.append(["Netzteil der Lautsprecher in die Steckdosenleiste des PCs umstecken", umstecken])
	if not filter:
		opts.append(["Masseschleifenfilter aus dem Ersatzteilkarton ins Klinkenkabel setzen", filter_einsetzen])
	if not pegel:
		opts.append(["PC-Lautstärke auf 100 %, Regler der Boxen fast zu", pegel_umstellen])
	if not pe_weg:
		opts.append(["Schutzleiterkontakt am Boxenstecker abkleben", pe_abkleben])
	opts.append(["Testmusik abspielen (mit Pausen)", testmusik])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func hoeren() -> void:
	Game.add_time(30, "sicht")
	if schleife():
		befund_hoeren = true
		last_line = "Tiefes, gleichmäßiges Brummen – 50 Hz. Lauter mit dem Regler der Boxen, egal was der PC macht."
	else:
		last_line = "Stille. Selbst mit dem Regler ganz auf nur ein leises Rauschen."
	talk_customer()


func klinke() -> void:
	Game.add_time(20, "sicht")
	if schleife():
		befund_klinke = true
		log_event("Klinke ab: Brummen weg")
	last_line = "Ohne Klinkenkabel: kein Brummen. Die Boxen selbst sind ruhig. Kabel wieder eingesteckt."
	talk_customer()


func pc_aus() -> void:
	Game.add_time(60, "sicht")
	if schleife():
		befund_aus = true
		log_event("PC aus, Kabel gesteckt: Brummen bleibt")
		last_line = "PC ist aus – und es brummt weiter. Kommt also nicht aus der Soundkarte, sondern über das Kabel und die Erdung."
	else:
		last_line = "PC aus: Ruhe."
	talk_customer()


func strom() -> void:
	Game.add_time(40, "sicht")
	befund_strom = true
	if boxen_ort == "wand":
		last_line = "Das Netzteil der Boxen steckt hinten in der Wandsteckdose, der PC unten in der Leiste im Bodentank – zwei verschiedene Stromkreise, beide geerdet."
	else:
		last_line = "PC und Boxen hängen jetzt an derselben Steckdosenleiste."
	log_event("Stromversorgung angesehen (%s)" % boxen_ort)
	talk_customer()


func umstecken() -> void:
	Game.add_time(60, "schrauben")
	boxen_ort = "leiste"
	test_ok = false
	last_line = "Netzteil der Boxen steckt jetzt in der Leiste unter dem Tresen, neben dem PC."
	log_event("Lautsprecher an die Leiste des PCs")
	talk_customer()


func filter_einsetzen() -> void:
	Game.add_time(45, "schrauben")
	filter = true
	test_ok = false
	last_line = "Masseschleifenfilter sitzt zwischen PC und Boxen."
	log_event("Masseschleifenfilter eingesetzt")
	talk_customer()


func pegel_umstellen() -> void:
	Game.add_time(20, "sicht")
	pegel = true
	last_line = "PC auf 100 %, Boxen fast zu. Das Brummen ist leiser – aber in den Pausen hört man es noch."
	log_event("Pegel umverteilt (Notlösung)")
	talk_customer()


func pe_abkleben() -> void:
	Game.add_time(30, "schrauben")
	pe_weg = true
	test_ok = false
	malus.append([-20, "Schutzleiter abgeklebt – bei einem Fehler im Netzteil steht das Gehäuse unter Spannung. Lebensgefährlich."])
	last_line = "Ruhig ist es jetzt. Meister Schröder schaut skeptisch: „Ist das so erlaubt?“"
	log_event("Schutzleiter abgeklebt (Falle)")
	talk_customer()


func testmusik() -> void:
	Game.add_time(60, "sicht")
	if schleife():
		last_line = "Musik läuft, in den Pausen %s." % ("leises Brummen" if pegel else "deutliches Brummen")
	else:
		last_line = "Musik klar, Pausen still. So soll es sein."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Testmusik: kein Brummen")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (gleiche Leiste, Schutzleiter bleibt)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also alles, was per Kabel zusammenhängt, an eine Leiste. Und an der Erdung wird nie gebastelt – klar."
	log_event("Meister informiert (Masseschleife)")
	talk_customer()


func _behoben() -> bool:
	return not schleife() and not pe_weg


func _ursache_bekannt() -> bool:
	return befund_klinke and befund_aus and befund_strom


func admin_ziel() -> String:
	if not befund_klinke or not befund_aus:
		return "Gespräch: Klinke abziehen, PC ausschalten – woher kommt das Brummen?"
	if not befund_strom:
		return "Gespräch: Stromversorgung ansehen"
	if not _behoben():
		return "Gespräch: Lautsprecher an die Leiste des PCs"
	if not test_ok:
		return "Gespräch: Testmusik abspielen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_aus:
		return "Brummt es auch bei ausgeschaltetem PC? Dann kommt es nicht aus der Soundkarte."
	return "Zwei geerdete Geräte an verschiedenen Steckdosen, verbunden über ein Kabel: eine Masseschleife. Nie den Schutzleiter unterbrechen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return boxen_ort == "leiste" and not pe_weg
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
	var bronze: bool = _behoben() or pegel
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Brummen beseitigt oder deutlich gemindert"],
		[_behoben(), "Masseschleife aufgelöst, Schutzleiter unberührt"],
		[test_ok, "Funktionstest: Musik und Pausen ohne Brummen"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Schleife mit Klinken- und Ausschalttest eingegrenzt, Stromkreise belegt"],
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
	var s := "Fragen: wie klingt es (Dauerbrummen, folgt dem Boxenregler), seit wann (Umbau), wo eingesteckt (Wand und Bodentank). Keine neuen Boxen. "
	s += "Hinhören, Klinke abziehen (weg), PC aus mit Kabel (bleibt) – Masseschleife. Stromversorgung ansehen. "
	s += "Boxen an die Leiste des PCs (oder Masseschleifenfilter), nie den Schutzleiter abkleben. Testmusik, Ticket, Meister informieren."
	return s
