class_name Fall642
extends FallAdmin
## Auftrag 6.42: „Fußschalter fürs Diktat geht nach der Mittagspause nicht mehr“ – Am Werkstatt-PC steuert der
## USB-Fußschalter FS-3 die Diktiersoftware KronDiktat. Nach dem Energiesparmodus (Mittagspause) reagiert er nicht, bis
## man ihn neu einsteckt: Der USB-Root-Hub, an dem er hängt, darf vom Computer ausgeschaltet werden, und das selektive
## USB-Energiesparen ist aktiv; der Fußschalter meldet sich nach dem Aufwachen nicht zurück. Methode über
## werkstatt_pc_optionen: Geräte-Manager (Ansicht „Geräte nach Verbindung“: Fußschalter an USB-Root-Hub (USB 3.0)),
## Eigenschaften > Energieverwaltung „Computer kann das Gerät ausschalten“ abwählen; oder Energieoptionen > USB-Einstellungen
## > selektives Energiesparen deaktivieren; Test im Gespräch (Energiesparmodus, aufwecken, treten). Notlösung:
## nach jeder Pause neu einstecken (Bronze). Falle: USB-Root-Hub deaktivieren (Tastatur und Maus tot, −10).
## Fehlerbild: per-usb-energiesparen.
const FRAGEN_642 := [
	{"id": "was", "frage": "Was passiert genau?",
		"antwort": "Morgens geht alles. Nach der Mittagspause tritt man drauf und KronDiktat spult nicht. Stecker raus und rein – geht wieder.",
		"notiz": "Nach Pause tot, nach Neueinstecken wieder da."},
	{"id": "pause", "frage": "Was macht der PC in der Mittagspause?",
		"antwort": "Der geht nach 15 Minuten in den Energiesparmodus. Das soll auch so bleiben, wegen Strom.",
		"notiz": "Energiesparmodus nach 15 min, bleibt so."},
	{"id": "andere", "frage": "Gehen Tastatur und Maus nach der Pause?",
		"antwort": "Ja, die gehen immer. Nur der Fußschalter nicht.",
		"notiz": "Nur der Fußschalter betroffen."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Der Fußschalter ist kaputt, ich bestelle einen neuen.",
		"antwort": "Der geht doch jeden Morgen und nach dem Umstecken einwandfrei.",
		"notiz": "Falle: Gerät ist in Ordnung."},
]

const ZEILEN_642 := [
	{"id": "fa", "text": "Auftrag: USB-Fußschalter FS-3 nach Energiesparmodus ohne Funktion"},
	{"id": "befund", "text": "Befund: Root-Hub des Fußschalters darf vom Computer abgeschaltet werden, selektives USB-Energiesparen aktiv"},
	{"id": "neu", "text": "Neuen Fußschalter bestellt"},
	{"id": "inst", "text": "Energieverwaltung des USB-Root-Hubs bzw. selektives USB-Energiesparen deaktiviert"},
	{"id": "test1", "text": "Test: nach Energiesparmodus reagiert der Fußschalter ohne Umstecken"},
	{"id": "kunde", "text": "Meister informiert: Energiesparmodus bleibt, nur USB-Energiesparen aus"},
]

var hub_aus := false
var plan_aus := false
var hub_deaktiviert := false
var umgesteckt := false
var befund_verbindung := false
var befund_energie := false
var test_ok := false


func _init() -> void:
	last_line = "Mein Fußschalter fürs Diktieren geht nach der Mittagspause nie. Ich muss jedes Mal unter den Tisch kriechen und ihn umstecken."


func auftrag_id() -> String:
	return "6.42"


func titel() -> String:
	return "Auftrag 6.42: „Fußschalter fürs Diktat geht nach der Mittagspause nicht mehr“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_642


func ticket_zeilen() -> Array:
	return ZEILEN_642


func ticket_nr() -> String:
	return "#20261225-642"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder diktiert seine Gutachten.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Geräte-Manager (devmgmt.msc)", geraete], ["Energieoptionen: Erweiterte Einstellungen", energie]]


func _fussschalter_wach() -> bool:
	return (hub_aus or plan_aus) and not hub_deaktiviert


func geraete() -> void:
	Game.add_time(15, "sicht")
	var t := "Geräte-Manager"
	if hub_deaktiviert:
		t += "\n\nUSB-Root-Hub (USB 3.0): deaktiviert (Code 22)"
	var opts: Array = []
	opts.append(["Ansicht: Geräte nach Verbindung", _verbindung])
	opts.append(["USB-Root-Hub (USB 3.0) > Eigenschaften > Energieverwaltung", _hub_energie])
	if not hub_deaktiviert:
		opts.append(["USB-Root-Hub (USB 3.0) > Gerät deaktivieren", _deaktivieren])
	else:
		opts.append(["USB-Root-Hub (USB 3.0) > Gerät aktivieren", _aktivieren])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Geräte-Manager")


func _verbindung() -> void:
	Game.add_time(20, "sicht")
	befund_verbindung = true
	log_event("Geräte nach Verbindung")
	var t := "Geräte nach Verbindung\n\nPCI-Express-Root-Komplex\n  USB-xHCI-Controller\n    USB-Root-Hub (USB 3.0)\n      USB-Eingabegerät > HID-konformes Gerät (KronDiktat Fußschalter FS-3)\n      USB-Massenspeichergerät\n  USB-xHCI-Controller (Front)\n    USB-Root-Hub (USB 3.0) (2)\n      HID-Tastatur, HID-konforme Maus"
	Game.hud.show_dialog("Werkstatt-PC", t, [["Zurück", geraete]], "", "Geräte-Manager")


func _hub_energie() -> void:
	Game.add_time(15, "sicht")
	befund_energie = true
	var t := "USB-Root-Hub (USB 3.0) · Eigenschaften · Energieverwaltung\n\n[%s] Computer kann das Gerät ausschalten, um Energie zu sparen" % ("x" if not hub_aus else " ")
	var opts: Array = []
	if not hub_aus:
		opts.append(["Haken entfernen, OK", _hub_haken])
	opts.append(["Zurück", geraete])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Geräte-Manager")


func _hub_haken() -> void:
	Game.add_time(15, "sicht")
	hub_aus = true
	test_ok = false
	log_event("Root-Hub: Energieverwaltung aus")
	_hub_energie()


func _deaktivieren() -> void:
	Game.add_time(10, "sicht")
	if not hub_deaktiviert:
		hub_deaktiviert = true
		test_ok = false
		malus.append([-10, "USB-Root-Hub deaktiviert – Fußschalter und Massenspeicher sind tot."])
		log_event("Root-Hub deaktiviert (Falle)")
	geraete()


func _aktivieren() -> void:
	Game.add_time(10, "sicht")
	hub_deaktiviert = false
	log_event("Root-Hub wieder aktiviert")
	geraete()


func energie() -> void:
	Game.add_time(15, "sicht")
	befund_energie = true
	var t := "Energieoptionen · Ausbalanciert · Erweiterte Einstellungen\n\nEnergie sparen > Standbymodus nach: 15 Minuten\nUSB-Einstellungen > Einstellung für selektives USB-Energiesparen: %s" % ("Deaktiviert" if plan_aus else "Aktiviert")
	var opts: Array = []
	if not plan_aus:
		opts.append(["Selektives USB-Energiesparen: Deaktiviert, Übernehmen", _plan])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Energieoptionen")


func _plan() -> void:
	Game.add_time(15, "sicht")
	plan_aus = true
	test_ok = false
	log_event("Selektives USB-Energiesparen deaktiviert")
	energie()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["PC in den Energiesparmodus, nach einer Minute wecken, Fußschalter treten", pause_test])
	if not umgesteckt:
		opts.append(["Nach jeder Pause Fußschalter neu einstecken (Notlösung)", _umstecken])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func pause_test() -> void:
	Game.add_time(120, "sicht")
	if hub_deaktiviert:
		last_line = "Der Fußschalter tut gar nichts mehr – auch der USB-Stick ist weg."
	elif _fussschalter_wach():
		last_line = "Aufgewacht, draufgetreten – KronDiktat spult sofort. Ohne Umstecken!"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Fußschalter nach Energiesparmodus")
	else:
		last_line = "Aufgewacht, draufgetreten – nichts. Wie jeden Mittag."
	talk_customer()


func _umstecken() -> void:
	Game.add_time(60, "sicht")
	umgesteckt = true
	log_event("Umstecken nach jeder Pause (Notlösung)")
	last_line = "Ich soll also jeden Mittag unter den Tisch? Na gut, jetzt geht er wieder."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (USB-Energiesparen aus, Energiesparmodus bleibt)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der PC schläft also weiter, nur den USB-Anschluss lässt er jetzt wach. Sehr gut."
	log_event("Meister informiert (USB-Energiesparen)")
	talk_customer()


func _behoben() -> bool:
	return _fussschalter_wach()


func _ursache_bekannt() -> bool:
	return befund_verbindung and befund_energie


func admin_ziel() -> String:
	if not befund_verbindung:
		return "Geräte-Manager: Ansicht Geräte nach Verbindung"
	if not befund_energie:
		return "Geräte-Manager: Energieverwaltung des Root-Hubs"
	if not _fussschalter_wach():
		return "Energieverwaltung abwählen oder selektives USB-Energiesparen deaktivieren"
	if not test_ok:
		return "Gespräch: Energiesparmodus testen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_verbindung:
		return "Nur nach dem Schlafen, nach Umstecken geht es: An welchem Hub hängt der Fußschalter, und darf Fenster den ausschalten?"
	return "Energieverwaltung des Root-Hubs abwählen (oder selektives USB-Energiesparen aus), dann Energiesparmodus testen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return _fussschalter_wach()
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
	var bronze: bool = _fussschalter_wach() or umgesteckt
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("pause") and asked.has("andere") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fußschalter geht wieder"],
		[_behoben(), "USB-Energiesparen für den Fußschalter aus"],
		[test_ok, "Funktionstest: nach Energiesparmodus ohne Umstecken"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Hub per Verbindungsansicht gefunden"],
		[asked.has("pause") and asked.has("andere"), "Energiesparmodus und andere Geräte erfragt"],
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
	var s := "Fragen: was (nach Pause tot, Umstecken hilft), pause (Energiesparmodus bleibt), andere (Tastatur und Maus gehen). Kein neuer Fußschalter. "
	s += "Geräte-Manager: Ansicht Geräte nach Verbindung (FS-3 am USB-Root-Hub (USB 3.0)), Eigenschaften > Energieverwaltung: "
	s += "„Computer kann das Gerät ausschalten“ abwählen (oder selektives USB-Energiesparen deaktivieren). Hub nicht deaktivieren. "
	s += "Energiesparmodus testen, Ticket, Meister informieren."
	return s
