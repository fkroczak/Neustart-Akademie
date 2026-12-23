class_name Fall320
extends FallAdmin
## Auftrag 3.20: „Updates warten trotz Herunterfahren auf Neustart“ – interner Auftrag: Der Werkstatt-PC auf
## Werkbank 2 wird jeden Abend heruntergefahren, trotzdem meldet Fenster Update seit Wochen „Neustart ausstehend“.
## Ursache ist der Schnellstart: Herunterfahren meldet nur ab und legt den Kernel im Ruhezustand ab, die
## Systemstartzeit bleibt beim 21.11. Methode: `systeminfo` (Systemstartzeit), `powercfg /a` (Schnellstart
## verfügbar), `powercfg /h off` schaltet Ruhezustand und Schnellstart ab, danach herunterfahren, einschalten,
## Systemstartzeit = heute. Ein Neustart allein installiert das Update, ändert aber nichts (Bronze).
## Fallen: Updates abschalten (Fangfrage). Fehlerbild: os-schnellstart. Koordinaten: Werkstatt-PC auf Werkbank 2.

const ALT_START := "21.11.2026, 07:42:10"

const FRAGEN_320 := [
	{"id": "abends", "frage": "Wie wird der PC abends ausgeschaltet?",
		"antwort": "Ganz normal: Start, Herunterfahren. Jeden Abend, das kontrolliere ich selbst.",
		"notiz": "Täglich „Herunterfahren“, nie „Neu starten“."},
	{"id": "meldung", "frage": "Was genau meldet Fenster Update?",
		"antwort": "„Neustart ausstehend“ – seit Wochen. Ich dachte, Herunterfahren ist doch dasselbe.",
		"notiz": "Update wartet auf Neustart, obwohl täglich heruntergefahren wird: Schnellstart verdächtig."},
	{"id": "strom", "frage": "Hängt der PC an einer schaltbaren Steckdosenleiste?",
		"antwort": "Nein, der hängt direkt an der Wand.",
		"notiz": "Kein Stromtrennen – spielt hier keine Rolle."},
	# Fangfrage
	{"id": "aus", "falle": true, "frage": "Soll ich Updates einfach abschalten? Dann nervt die Meldung nicht mehr.",
		"antwort": "Bist du verrückt? Sicherheitsupdates brauchen wir.",
		"notiz": "Falle: Updates abschalten ist keine Lösung."},
]

const ZEILEN_320 := [
	{"id": "fa", "text": "Auftrag: Update „Neustart ausstehend“ trotz täglichem Herunterfahren"},
	{"id": "befund", "text": "Befund: systeminfo – Systemstartzeit 21.11.2026; powercfg /a – Schnellstart aktiv"},
	{"id": "aus", "text": "Fenster Update deaktiviert"},
	{"id": "inst", "text": "powercfg /h off – Ruhezustand und Schnellstart ausgeschaltet"},
	{"id": "test1", "text": "Test: heruntergefahren, eingeschaltet – Systemstartzeit von heute, Update installiert"},
	{"id": "kunde", "text": "Meister informiert: Herunterfahren ist jetzt ein echter Kaltstart"},
]

var schnellstart := true
var startzeit := ALT_START
var update_offen := true
var befund_start := false
var befund_a := false
var test_ok := false
var _restart := false
var _kalt := false


func _init() -> void:
	last_line = "Moin! Der PC auf Werkbank 2 wird jeden Abend runtergefahren, trotzdem will Fenster Update seit Wochen einen Neustart. Wieso?"


func auftrag_id() -> String:
	return "3.20"


func titel() -> String:
	return "Auftrag 3.20: „Updates warten trotz Herunterfahren auf Neustart“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_320


func ticket_zeilen() -> Array:
	return ZEILEN_320


func ticket_nr() -> String:
	return "#20261223-320"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder fährt den Werkstatt-PC auf Werkbank 2 jeden Abend selbst herunter.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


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


	schnellstart = true
	startzeit = ALT_START
	update_offen = true


func _os_restart() -> void:
	_restart = true
	super()


func on_pc_off(clean: bool) -> void:
	if not clean:
		_kalt = true
	super(clean)


func on_os_started() -> void:
	super()
	var voll := _restart or _kalt or not schnellstart
	if voll:
		var d := Time.get_date_dict_from_system()
		var now := int(Fall1.START_CLOCK + game_time)
		startzeit = "%02d.%02d.%d, %02d:%02d:%02d" % [d["day"], d["month"], d["year"], now / 3600 % 24, (now / 60) % 60, now % 60]
		if update_offen:
			update_offen = false
			log_event("Vollständiger Start: ausstehendes Update installiert")
		if not schnellstart and not _restart and not test_ok:
			test_ok = true
			log_event("Test: nach Herunterfahren vollständiger Start (Systemstartzeit %s)" % startzeit)
	else:
		log_event("Start aus dem Schnellstart: Systemstartzeit bleibt %s" % startzeit)
	_restart = false
	_kalt = false


## systeminfo und powercfg /a, /h über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	if p == "systeminfo":
		Game.add_time(8, "sicht")
		if startzeit == ALT_START and not befund_start:
			befund_start = true
			log_event("systeminfo: Systemstartzeit %s" % ALT_START)
		return "Hostname:                     WERKSTATT-PC2\nBetriebssystemname:           Fenster OS 11 Pro\nBetriebssystemversion:        10.0.26100 Build 26100\nSystemstartzeit:              %s\nSystemhersteller:             Kronwerk\nHotfix(es):                   %s\nNetzwerkkarte(n):             1 Netzwerkadapter installiert." % [startzeit,
			"4 Hotfix(es) installiert. (1 ausstehend, Neustart erforderlich)" if update_offen else "5 Hotfix(es) installiert."]
	if p != "powercfg" or args.is_empty():
		return null
	var o := str(args[0]).to_lower()
	Game.add_time(4, "netz")
	if o in ["/a", "/availablesleepstates"]:
		if schnellstart and not befund_a:
			befund_a = true
			log_event("powercfg /a: Ruhezustand und Schnellstart verfügbar")
		if schnellstart:
			return "Die folgenden Standbymodi sind auf diesem System verfügbar:\n    Standby (S3)\n    Ruhezustand\n    Hybrider Standbymodus\n    Schnellstart\n\nDie folgenden Standbymodi sind auf diesem System nicht verfügbar:\n    Standby (S0 Niedriger Energiestatus, Leerlauf)\n        Die Systemfirmware unterstützt diesen Standbyzustand nicht."
		return "Die folgenden Standbymodi sind auf diesem System verfügbar:\n    Standby (S3)\n\nDie folgenden Standbymodi sind auf diesem System nicht verfügbar:\n    Ruhezustand\n        Der Ruhezustand wurde nicht aktiviert.\n    Hybrider Standbymodus\n        Der Ruhezustand ist nicht verfügbar.\n    Schnellstart\n        Der Ruhezustand ist nicht verfügbar."
	if o in ["/h", "/hibernate"] and args.size() > 1:
		var w := str(args[1]).to_lower()
		if w in ["off", "aus"]:
			schnellstart = false
			log_event("powercfg /h off: Ruhezustand und Schnellstart aus")
		elif w in ["on", "ein"]:
			schnellstart = true
			test_ok = false
			log_event("powercfg /h on")
		else:
			return "Ungültige Parameter. Geben Sie \"/?\" ein, um Hilfe zu erhalten."
		Game.add_time(5)
		return ""
	return "Ungültige Parameter. Geben Sie \"/?\" ein, um Hilfe zu erhalten."


func _behoben() -> bool:
	return not schnellstart


func _ursache_bekannt() -> bool:
	return befund_start and befund_a


func informieren_text() -> String:
	return "Meister informieren (Schnellstart aus, Herunterfahren = Kaltstart)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ach, deshalb! Herunterfahren war also gar nicht richtig aus. Gut zu wissen."
	log_event("Meister informiert (Schnellstart ausgeschaltet)")
	talk_customer()


func admin_ziel() -> String:
	if not befund_start:
		return "cmd: systeminfo – seit wann läuft das System wirklich?"
	if not befund_a and schnellstart:
		return "cmd: powercfg /a – welche Energiesparzustände sind aktiv?"
	if schnellstart:
		return "Schnellstart abschalten: powercfg /h off"
	if not test_ok:
		return "Prüfen: herunterfahren, einschalten, systeminfo."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_start:
		return "systeminfo zeigt die Systemstartzeit. Passt sie zu „jeden Abend heruntergefahren“?"
	if schnellstart:
		return "Mit Schnellstart ist Herunterfahren kein Kaltstart. powercfg /a zeigt ihn, powercfg /h off schaltet ihn ab."
	return "Jetzt wirklich herunterfahren, wieder einschalten und systeminfo prüfen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_start and befund_a
		"aus":
			return false
		"inst":
			return not schnellstart
		"test1":
			return test_ok and not update_offen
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
	var bronze: bool = not update_offen
	var silver: bool = bronze and not schnellstart and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Ausstehendes Update installiert"],
		[not schnellstart, "Ursache behoben: Schnellstart ausgeschaltet"],
		[test_ok, "Funktionstest: Herunterfahren und Einschalten ergibt neue Systemstartzeit"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Änderung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Systemstartzeit und Schnellstart belegt"],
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
	var s := "Fragen: wie ausgeschaltet (Herunterfahren), welche Meldung (Neustart ausstehend). Updates nicht abschalten. "
	s += "cmd: systeminfo – Systemstartzeit 21.11.2026 trotz täglichem Herunterfahren. powercfg /a – Schnellstart verfügbar. "
	s += "powercfg /h off, herunterfahren, einschalten, systeminfo: Startzeit heute, Update installiert. Ein Neustart allein hilft nur einmal. Ticket, Meister informieren."
	return s
