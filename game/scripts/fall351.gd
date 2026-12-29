class_name Fall351
extends FallAdmin
## Auftrag 3.51: „Neue Scans fehlen im Netzwerkordner – nur an diesem PC“ – Am Werkstatt-PC zeigt \\fs01\scans seit
## einer Woche nur noch alte Dateien, am Stehpult sind alle da. Jonas hat für einen VPN-Test im Explorer „Offline arbeiten“
## geklickt; seitdem arbeitet der PC mit der Offlinekopie (Offlinedateien, Synchronisierungscenter). Meister Schröder hat
## offline die Teileliste_Lager.xlsx geändert, Jonas am Server dieselbe Datei – es gibt einen Konflikt.
## Methode: `dir \\fs01\scans` (12 alte Dateien), Gegenprobe vom Stehpult (47), Synchronisierungscenter über den
## Werkstatt-PC: Status „Offline (manuell)“, „Online arbeiten“, „Synchronisieren“, Konflikt mit „Beide Versionen behalten“
## lösen, danach „Immer offline verfügbar“ für den Ordner aufheben; Testscan im Gespräch. Falle: Cache zurücksetzen
## (FormatDatabase, `reg add …\CSC\Parameters`) = Offline-Änderung weg (Bronze, −15); Konflikt mit der Serverversion
## lösen (−10); Offline-Verfügbarkeit vor dem Synchronisieren aufheben (−15). Fehlerbild: os-offlinedateien.
## Koordinaten: Werkstatt-PC auf Werkbank 2.
const FRAGEN_351 := [
	{"id": "was", "frage": "Was fehlt genau im Scan-Ordner?",
		"antwort": "Alles ab letzter Woche. Ich scanne am Kopierer, am Stehpult sehe ich die Datei, hier am Werkstatt-PC nicht.",
		"notiz": "Nur am Werkstatt-PC fehlen neue Dateien."},
	{"id": "seit", "frage": "Seit wann? Hat jemand am PC etwas getestet?",
		"antwort": "Jonas hat letzten Montag hier was mit VPN ausprobiert. Seitdem zeigt das Ordnersymbol so ein graues Kreuz.",
		"notiz": "Seit VPN-Test von Jonas, graues Kreuz am Ordner."},
	{"id": "geaendert", "frage": "Haben Sie in der Zeit Dateien in dem Ordner bearbeitet?",
		"antwort": "Ja, die Teileliste_Lager.xlsx – da hab ich am Mittwoch zwanzig neue Teile eingetragen. Die brauche ich!",
		"notiz": "Teileliste_Lager.xlsx offline geändert – darf nicht verloren gehen."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich verbinde das Netzlaufwerk einfach neu, dann ist es frisch.",
		"antwort": "Ist das nicht dasselbe wie vorher? Und was ist dann mit meiner Teileliste?",
		"notiz": "Falle: hilft gegen Offline-Modus nicht."},
]

const ZEILEN_351 := [
	{"id": "fa", "text": "Auftrag: Neue Scans in \\\\fs01\\scans am Werkstatt-PC nicht sichtbar"},
	{"id": "befund", "text": "Befund: Offlinedateien im Modus „Offline (manuell)“ seit VPN-Test, PC zeigt die Offlinekopie"},
	{"id": "neu", "text": "Netzlaufwerk neu verbunden"},
	{"id": "inst", "text": "Online geschaltet, synchronisiert, Konflikt Teileliste mit beiden Versionen gelöst, Offline-Verfügbarkeit aufgehoben"},
	{"id": "test1", "text": "Test: neuer Scan sofort im Ordner sichtbar"},
	{"id": "kunde", "text": "Meister informiert: Teileliste liegt als zwei Versionen vor, bitte zusammenführen"},
]

var online := false
var synchronisiert := false
var konflikt_offen := true
var beide := false
var verlust := false
var immer_offline := true
var cache_reset := false
var befund_dir := false
var befund_gegen := false
var befund_sync := false
var test_ok := false


func _init() -> void:
	last_line = "Meine Scans tauchen hier am Werkstatt-PC nicht mehr auf. Am Stehpult sind sie da. Was ist da kaputt?"


func auftrag_id() -> String:
	return "3.51"


func titel() -> String:
	return "Auftrag 3.51: „Neue Scans fehlen im Netzwerkordner – nur an diesem PC“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_351


func ticket_zeilen() -> Array:
	return ZEILEN_351


func ticket_nr() -> String:
	return "#20261225-351"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder scannt Lieferscheine am Kopierer nach \\\\fs01\\scans.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Systemsteuerung > Synchronisierungscenter", sync_center],
		["Gegenprobe vom Stehpult-PC: \\\\fs01\\scans öffnen", gegenprobe]]


func _anzahl() -> int:
	return 48 if test_ok else 47


func gegenprobe() -> void:
	Game.add_time(60, "sicht")
	if not befund_gegen:
		befund_gegen = true
		log_event("Gegenprobe Stehpult: 47 Dateien")
	Game.hud.show_dialog("Stehpult-PC", "\\\\fs01\\scans – %d Elemente\n\nLieferschein_2026-12-24_0815.pdf   heute 08:15\nLieferschein_2026-12-23_1532.pdf   gestern 15:32\n...\nTeileliste_Lager.xlsx   23.12.2026 11:04 (geändert von jonas)" % _anzahl(), [["Schließen", func(): Game.hud.close_dialog()]], "", "Datei-Explorer")


func sync_center() -> void:
	Game.add_time(20, "sicht")
	var t := "Synchronisierungscenter · Offlinedateien\n\n\\\\fs01\\scans – %s\nImmer offline verfügbar: %s\nKonflikte: %s\nLetzte Synchronisierung: %s" % ["Online" if online else "Offline (manuell, „Offline arbeiten“)", "ja" if immer_offline else "nein", "1 (Teileliste_Lager.xlsx)" if konflikt_offen and synchronisiert else ("keine" if synchronisiert or not konflikt_offen else "noch nicht geprüft"), "heute" if synchronisiert else "16.12.2026 17:42"]
	if not befund_sync:
		befund_sync = true
		log_event("Synchronisierungscenter: Offline (manuell)")
	var opts: Array = []
	if not online:
		opts.append(["„Online arbeiten“", _online])
	else:
		opts.append(["„Synchronisieren“", _sync])
	if synchronisiert and konflikt_offen:
		opts.append(["Konflikt Teileliste_Lager.xlsx: „Beide Versionen behalten“", _beide])
		opts.append(["Konflikt Teileliste_Lager.xlsx: „Version auf fs01 behalten“", _server])
	if immer_offline:
		opts.append(["\\\\fs01\\scans: „Immer offline verfügbar“ aufheben", _offline_aus])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Synchronisierungscenter")


func _online() -> void:
	Game.add_time(15, "sicht")
	online = true
	test_ok = false
	log_event("Online arbeiten")
	sync_center()


func _sync() -> void:
	Game.add_time(40, "sicht")
	synchronisiert = true
	log_event("Synchronisiert%s" % (" (1 Konflikt)" if konflikt_offen else ""))
	sync_center()


func _beide() -> void:
	Game.add_time(20, "sicht")
	konflikt_offen = false
	beide = true
	log_event("Konflikt: beide Versionen behalten")
	sync_center()


func _server() -> void:
	Game.add_time(15, "sicht")
	konflikt_offen = false
	_verloren("Konflikt mit der Serverversion gelöst – die zwanzig Teile des Meisters sind weg.", -10)
	sync_center()


func _offline_aus() -> void:
	Game.add_time(15, "sicht")
	immer_offline = false
	if konflikt_offen:
		_verloren("Offline-Verfügbarkeit vor dem Abgleich aufgehoben – die Offline-Änderung ist verworfen.", -15)
		konflikt_offen = false
	log_event("Immer offline verfügbar aufgehoben")
	sync_center()


func _verloren(text: String, punkte: int) -> void:
	if not verlust:
		verlust = true
		malus.append([punkte, text])
		log_event("Offline-Änderung verloren (Falle)")


## dir auf den Scan-Ordner und Zurücksetzen des Offline-Caches über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "")
	if p == "dir" and "fs01" in al and "scans" in al:
		Game.add_time(5, "sicht")
		if not online and not cache_reset:
			if not befund_dir:
				befund_dir = true
				log_event("dir \\\\fs01\\scans: 12 alte Dateien")
			return " Verzeichnis von \\\\fs01\\scans\n\n16.12.2026  16:58           184.211 Lieferschein_2026-12-16_1658.pdf\n...\n16.12.2026  17:40            48.902 Teileliste_Lager.xlsx\n              12 Datei(en),      2.211.430 Bytes"
		return " Verzeichnis von \\\\fs01\\scans\n\nheute       08:15           201.774 Lieferschein_2026-12-24_0815.pdf\n...\n              %d Datei(en),      9.873.102 Bytes" % _anzahl()
	if p == "reg" and "add" in al and "csc" in al and "formatdatabase" in al:
		Game.add_time(10, "sicht")
		cache_reset = true
		online = true
		synchronisiert = true
		konflikt_offen = false
		immer_offline = false
		test_ok = false
		_verloren("Offline-Cache zurückgesetzt – die geänderte Teileliste war nur im Cache und ist gelöscht.", -15)
		return "Der Vorgang wurde erfolgreich beendet.\n(Wirksam nach dem nächsten Neustart: Offline-Cache wird geleert.)"
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Meister ein Testblatt scannen lassen, Ordner am Werkstatt-PC öffnen", testscan])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testscan() -> void:
	Game.add_time(90, "sicht")
	if online:
		last_line = "Testblatt gescannt – Lieferschein_2026-12-25_test.pdf ist sofort da. Und meine Teileliste?"
		if beide:
			last_line += " Ah, zwei Versionen: meine und die von Jonas."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Testscan sichtbar")
	else:
		last_line = "Gescannt … hier ist nichts. Immer noch der Stand von letzter Woche."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Teileliste in zwei Versionen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Zwei Versionen der Teileliste – ich setze mich mit Jonas hin und führe sie zusammen. Und VPN-Tests bitte nicht mehr hier."
	log_event("Meister informiert (Konflikt)")
	talk_customer()


func _behoben() -> bool:
	return online and synchronisiert and not konflikt_offen and not verlust


func _ursache_bekannt() -> bool:
	return befund_dir and befund_gegen and befund_sync


func admin_ziel() -> String:
	if not befund_dir:
		return "Werkstatt-PC, cmd: dir \\\\fs01\\scans"
	if not befund_gegen:
		return "Gegenprobe vom Stehpult-PC"
	if not online:
		return "Synchronisierungscenter: Online arbeiten"
	if not synchronisiert:
		return "Synchronisierungscenter: Synchronisieren"
	if konflikt_offen:
		return "Konflikt lösen: beide Versionen behalten"
	if immer_offline:
		return "„Immer offline verfügbar“ aufheben"
	if not test_ok:
		return "Gespräch: Testscan"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_sync:
		return "Graues Kreuz am Ordner, alter Stand nur an diesem PC: Arbeitet Fenster mit einer Offlinekopie? Schau ins Synchronisierungscenter."
	return "Erst online schalten und abgleichen, Konflikte ohne Datenverlust lösen – erst danach die Offline-Kopie aufheben."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return _behoben() and beide and not immer_offline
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
	var bronze: bool = online
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and beide and not immer_offline and asked.has("geaendert") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Neue Scans am Werkstatt-PC sichtbar"],
		[_behoben(), "Online, abgeglichen, keine Änderung verloren"],
		[test_ok, "Funktionstest: Testscan sofort sichtbar"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Offlinekopie, Gegenprobe und Modus belegt"],
		[beide and not immer_offline and asked.has("geaendert"), "Konflikt ohne Verlust gelöst, Offline-Kopie aufgehoben"],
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
	var s := "Fragen: was fehlt (alles ab letzter Woche), seit wann (VPN-Test, graues Kreuz), offline bearbeitet (Teileliste). Nicht einfach neu verbinden. "
	s += "cmd: dir \\\\fs01\\scans (12 alte Dateien), Gegenprobe Stehpult (47). Synchronisierungscenter: Offline (manuell), Online arbeiten, Synchronisieren, "
	s += "Konflikt Teileliste: beide Versionen behalten, dann „Immer offline verfügbar“ aufheben. Cache nicht zurücksetzen. Testscan, Ticket, Meister informieren."
	return s
