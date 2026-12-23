class_name Fall66
extends FallAdmin
## Auftrag 6.6: „Im Online-Termin hört mich keiner“ – interner Auftrag: Meister Schröder hört die anderen im Headset,
## aber niemand hört ihn. Das Funktionsupdate von gestern Abend hat den Datenschutz-Schalter „Zugriff auf das Mikrofon“
## ausgeschaltet. Methode: Testanruf in der Besprechungs-App (stumm), Gegenprobe in „Sound“ (mmsys.cpl): Pegel des
## Headset-Mikrofons schlägt aus, also ist die Hardware in Ordnung; dann Einstellungen > Datenschutz > Mikrofon
## (ms-settings:privacy-microphone) einschalten und erneut testen. Fallen: neues Headset, Webcam-Mikrofon als Standard.
## Fehlerbild: os-mikrofon-datenschutz. Koordinaten: PC am Stellplatz von Werkbank 2.

const FRAGEN_66 := [
	{"id": "was", "frage": "Was genau passiert im Online-Termin?",
		"antwort": "Ich höre alle im Headset, aber mich hört keiner. Das Mikrofonsymbol ist nicht durchgestrichen.",
		"notiz": "Wiedergabe geht, Aufnahme kommt in der App nicht an. Mikrofon, Standardgerät oder Zugriff prüfen."},
	{"id": "seit", "frage": "Seit wann? Hat sich am PC etwas geändert?",
		"antwort": "Seit heute Morgen. Gestern Abend hat er ewig Updates installiert.",
		"notiz": "Funktionsupdate am Vorabend: Einstellungen können sich geändert haben (Datenschutz)."},
	{"id": "headset", "frage": "Haben Sie schon ein anderes Headset probiert?",
		"antwort": "Ja, das von Jonas. Gleiches Spiel, mich hört keiner.",
		"notiz": "Zwei Headsets mit demselben Fehler: eher Einstellung als Hardware."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich bestelle Ihnen einfach ein neues Headset, ja?",
		"antwort": "Aber Jonas' Headset ging doch auch nicht …",
		"notiz": "Falle: Zwei Headsets zeigen denselben Fehler, die Hardware ist es nicht."},
]

const ZEILEN_66 := [
	{"id": "fa", "text": "Anfrage: Im Online-Termin wird Meister Schröder nicht gehört, Wiedergabe funktioniert"},
	{"id": "pegel", "text": "Gegenprobe: Pegel des Headset-Mikrofons in „Sound“ (mmsys.cpl) schlägt aus – Hardware i. O."},
	{"id": "befund", "text": "Befund: Datenschutz „Zugriff auf das Mikrofon“ nach Funktionsupdate aus"},
	{"id": "tausch", "text": "Headset getauscht"},
	{"id": "webcam", "text": "Webcam-Mikrofon als Standard-Aufnahmegerät eingestellt"},
	{"id": "inst", "text": "Zugriff auf das Mikrofon eingeschaltet"},
	{"id": "test1", "text": "Test: Testanruf in der Besprechungs-App, eigene Aufnahme im Headset gehört"},
	{"id": "kunde", "text": "Meister informiert: nach Funktionsupdates Datenschutz-Einstellungen prüfen"},
]

var pegel_vorher := false   ## Pegel in mmsys.cpl geprüft, solange der Zugriff noch aus war
var stumm_gesehen := false  ## Testanruf stumm erlebt (Fehlerbild nachgestellt)
var befund := false         ## Datenschutzseite mit Zugriff „Aus“ geöffnet
var test_ok := false        ## Testanruf nach der Reparatur erfolgreich


func _init() -> void:
	last_line = "Moin! In meinem Online-Termin hört mich keiner. Ich höre aber alle."


func auftrag_id() -> String:
	return "6.6"


func titel() -> String:
	return "Auftrag 6.6: „Im Online-Termin hört mich keiner“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_66


func ticket_zeilen() -> Array:
	return ZEILEN_66


func ticket_nr() -> String:
	return "#20261222-66"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Im Online-Termin hört ihn niemand.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	pc.audio = PcAudio.new()
	pc.audio.mikro_zugriff = false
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


func _a() -> PcAudio:
	return PcAudio.von(Game.pc)


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke! Der PC steht auf Werkbank 2, das Headset hängt dran."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Der PC steht auf Werkbank 2." % ticket_nr())


# ---------------------------------------------------------------- Hooks aus FensterAudio

func audio_pegel(p: int) -> void:
	if p > 0 and not _a().mikro_zugriff:
		pegel_vorher = true


func mikro_zugriff_gesetzt(an: bool) -> void:
	if not an:
		test_ok = false


func testanruf(ok: bool) -> void:
	if ok:
		test_ok = true
	elif not _a().mikro_zugriff:
		stumm_gesehen = true


func _behoben() -> bool:
	return _a().mikro_zugriff and _a().aufnahme == "headset"


func _ursache_bekannt() -> bool:
	return befund or _behoben()


func informieren_text() -> String:
	return "Hinweis: nach Funktionsupdates Datenschutz prüfen"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Ein Update schaltet einfach mein Mikrofon ab? Gut zu wissen. Danke!"
	log_event("Meister informiert (Mikrofonzugriff)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was genau passiert im Termin?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	if not _behoben():
		return "Fehlerbild nachstellen (Besprechungen: Testanruf), Mikrofon in „Sound“ (mmsys.cpl) prüfen, Datenschutz."
	if not test_ok:
		return "Testen: Testanruf in der Besprechungs-App."
	return "Ticket [N], Meister informieren, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was genau, seit wann, anderes Headset probiert?"
	if not stumm_gesehen and not _behoben():
		return "Win+R „besprechungen“: Testanruf starten. Bleibt die Aufnahme stumm?"
	if not pegel_vorher and not _behoben():
		return "Gegenprobe: Win+R „mmsys.cpl“, ins Mikrofon sprechen. Schlägt der Pegel aus, ist das Headset in Ordnung."
	if not _behoben():
		return "Fenster OS hört das Mikrofon, die App nicht: Win+R „ms-settings:privacy-microphone“."
	if not test_ok:
		return "Testanruf wiederholen: Jetzt sollte die eigene Aufnahme im Headset zu hören sein."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"pegel":
			return pegel_vorher
		"befund":
			return befund
		"webcam":
			return _a().aufnahme == "webcam"
		"inst":
			return _a().mikro_zugriff
		"test1":
			return test_ok
		"kunde":
			return informed
	return false


func _process(delta: float) -> void:
	super(delta)
	if befund or finished:
		return
	var o = Game.hud.bildschirm.os if Game.hud and Game.hud.bildschirm else null
	var f = o.oberstes() if o else null
	if f != null and f.id == "mikrofon" and not _a().mikro_zugriff:
		befund = true
		log_event("Datenschutz > Mikrofon: Zugriff „Aus“ (seit dem Funktionsupdate)")


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and test_ok and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var methode: bool = stumm_gesehen and pegel_vorher and befund and doc.get("pegel", false) and doc.get("befund", false)
	var gold: bool = silver and methode and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Mikrofonzugriff wieder an, Headset-Mikrofon ist Standard"],
		[test_ok, "Funktionstest: Testanruf erfolgreich"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[methode, "Sonderleistung: Fehlerbild nachgestellt, Gegenprobe Pegel, Ursache belegt"],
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
	var s := "Fragen: Wiedergabe geht, Aufnahme nicht; seit dem Update gestern Abend; ein zweites Headset zeigt dasselbe. Kein neues Headset bestellen. "
	s += "Am PC nachstellen: Besprechungen, Testanruf: Aufnahme stumm, Mikrofon „Keins“. Gegenprobe in „Sound“ (mmsys.cpl): Der Pegel des Headset-Mikrofons schlägt aus, Fenster OS hört es also. "
	s += "Dann bleibt der Zugriff der Apps: Einstellungen > Datenschutz und Sicherheit > Mikrofon (ms-settings:privacy-microphone) steht auf „Aus“. Einschalten, Testanruf wiederholen. "
	s += "Das Webcam-Mikrofon ist nicht angeschlossen und gehört nicht als Standard eingestellt. Ticket, Meister informieren."
	return s
