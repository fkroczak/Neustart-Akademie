class_name Fall354
extends FallAdmin
## Auftrag 3.54: „Werkstatt-PC startet mittags einfach neu“ – Die Nutzungszeit von Fenster Update steht manuell auf
## 8:00–12:00 (ein Azubi hat sie beim Einrichten so gelassen). Updates starten außerhalb davon automatisch neu, also um
## 13:05 mitten in der Diagnose. Methode: Ereignis 1074 (MoUsoCoreWorker.exe, „Betriebssystem: Service Pack (geplant)“)
## über `powershell Get-WinEvent -FilterHashtable @{LogName='System';Id=1074}`, Nutzungszeit über `reg query
## HKLM\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings` (ActiveHoursStart/End) bzw. Fenster Update > Erweiterte Optionen;
## Nutzungszeit 7:00–19:00 (höchstens 18 Stunden), Test im Gespräch (Neustartplanung). Updates aussetzen = Bronze,
## Dienst wuauserv deaktivieren = Falle (−10). Fangfrage: Netzteil defekt. Fehlerbild: os-nutzungszeit.
## Koordinaten: Werkstatt-PC WB2.
const FRAGEN_354 := [
	{"id": "was", "frage": "Was passiert genau?",
		"antwort": "Gestern und heute um kurz nach eins: Bildschirm „Neustart wird ausgeführt“, und meine offene Diagnose war weg.",
		"notiz": "Neustart mit Meldung, kein harter Ausfall."},
	{"id": "zeiten", "frage": "Von wann bis wann wird an dem PC gearbeitet?",
		"antwort": "Ab sieben ist hier jemand, Feierabend ist halb sieben. Manchmal länger.",
		"notiz": "Arbeitszeit 7:00 bis etwa 18:30."},
	{"id": "neu", "frage": "Wurde am PC kürzlich etwas eingerichtet?",
		"antwort": "Jonas hat ihn letzte Woche neu aufgesetzt. Seitdem passiert das.",
		"notiz": "Neu eingerichtet, Einstellungen von Jonas."},
	# Fangfrage
	{"id": "netzteil", "falle": true, "frage": "Das klingt nach einem defekten Netzteil, ich tausche es.",
		"antwort": "Ein Netzteil, das vorher „Neustart wird ausgeführt“ anzeigt? Das wäre mir neu.",
		"notiz": "Falle: geordneter Neustart, kein Stromausfall."},
]

const ZEILEN_354 := [
	{"id": "fa", "text": "Auftrag: Werkstatt-PC startet mittags ungefragt neu"},
	{"id": "befund", "text": "Befund: Ereignis 1074 von Fenster Update, Nutzungszeit 8:00–12:00"},
	{"id": "netzteil", "text": "Netzteil getauscht"},
	{"id": "inst", "text": "Nutzungszeit 7:00–19:00 eingestellt, Updates bleiben aktiv"},
	{"id": "test1", "text": "Test: Neustart erst nach 19:00 geplant"},
	{"id": "kunde", "text": "Meister informiert: Updates starten nur noch nach Feierabend neu"},
]

var start_h := 8
var ende_h := 12
var automatisch := false
var pausiert := false
var dienst_aus := false
var befund_ereignis := false
var befund_nutzung := false
var test_ok := false


func _init() -> void:
	last_line = "Der Werkstatt-PC startet jetzt schon zum zweiten Mal mittags einfach neu. Meine Diagnose war weg. Schau dir das bitte an."


func auftrag_id() -> String:
	return "3.54"


func titel() -> String:
	return "Auftrag 3.54: „Werkstatt-PC startet mittags einfach neu“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_354


func ticket_zeilen() -> Array:
	return ZEILEN_354


func ticket_nr() -> String:
	return "#20261225-354"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder arbeitet am Werkstatt-PC auf Werkbank 2.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Einstellungen > Fenster Update > Erweiterte Optionen", update_optionen]]


## Liegt die Arbeitszeit 7:00–18:30 vollständig in der Nutzungszeit?
func arbeitszeit_geschuetzt() -> bool:
	return start_h <= 7 and ende_h >= 19


## Startet Fenster Update während der Arbeitszeit neu?
func neustart_in_arbeitszeit() -> bool:
	if pausiert or dienst_aus:
		return false
	return not arbeitszeit_geschuetzt()


func _zeit_text() -> String:
	return "%d:00 bis %d:00" % [start_h, ende_h]


func update_optionen() -> void:
	Game.add_time(15, "sicht")
	if not befund_nutzung:
		befund_nutzung = true
		log_event("Nutzungszeit gelesen: %s" % _zeit_text())
	var t := "Fenster Update > Erweiterte Optionen\n\nNutzungszeit anpassen: %s\nAktuelle Nutzungszeit: %s\n(Außerhalb der Nutzungszeit wird für Updates automatisch neu gestartet.)\n\nUpdates: %s" % ["Automatisch" if automatisch else "Manuell", _zeit_text(), "für 5 Wochen ausgesetzt" if pausiert else "aktiv"]
	var opts: Array = []
	opts.append(["Nutzungszeit manuell: 7:00 bis 19:00", _setzen.bind(7, 19)])
	opts.append(["Nutzungszeit manuell: 8:00 bis 17:00", _setzen.bind(8, 17)])
	opts.append(["Nutzungszeit manuell: 0:00 bis 24:00", _setzen.bind(0, 24)])
	if not automatisch:
		opts.append(["Nutzungszeit: Automatisch nach Aktivität", _auto])
	if not pausiert:
		opts.append(["Updates für 5 Wochen aussetzen", _aussetzen])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Fenster Update")


func _setzen(s: int, e: int) -> void:
	Game.add_time(10, "sicht")
	if e - s > 18:
		Game.hud.show_dialog("Werkstatt-PC", "Die Nutzungszeit darf höchstens 18 Stunden umfassen.", [["Zurück", update_optionen]], "", "Fenster Update")
		return
	start_h = s
	ende_h = e
	automatisch = false
	test_ok = false
	log_event("Nutzungszeit %s" % _zeit_text())
	update_optionen()


func _auto() -> void:
	Game.add_time(10, "sicht")
	automatisch = true
	start_h = 8
	ende_h = 12
	test_ok = false
	log_event("Nutzungszeit automatisch (gelernt: 8–12)")
	update_optionen()


func _aussetzen() -> void:
	Game.add_time(10, "sicht")
	pausiert = true
	test_ok = false
	log_event("Updates 5 Wochen ausgesetzt")
	update_optionen()


func _key(al: String) -> bool:
	return "windowsupdate\\ux\\settings" in al


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	if p == "powershell" and not args.is_empty() and str(args[0]).to_lower() == "get-winevent":
		Game.add_time(10, "sicht")
		if not "1074" in al:
			return "\nTimeCreated          Id ProviderName          Message\n-----------          -- ------------          -------\nheute 13:07:41     6005 EventLog              Der Ereignisprotokolldienst wurde gestartet.\n(Filter: -FilterHashtable @{LogName='System';Id=1074} zeigt geplante Neustarts.)"
		befund_ereignis = true
		log_event("Ereignis 1074 gelesen")
		return "\nTimeCreated          Id ProviderName  Message\n-----------          -- ------------  -------\nheute 13:05:12     1074 User32        Der Prozess C:\\Windows\\System32\\MoUsoCoreWorker.exe (WERKSTATT-PC) hat den\n                                       Neustart von WERKSTATT-PC im Auftrag von NT-AUTORITÄT\\SYSTEM initiiert.\n                                       Grund: Betriebssystem: Service Pack (geplant)\ngestern 13:04:58   1074 User32        Der Prozess C:\\Windows\\System32\\MoUsoCoreWorker.exe (WERKSTATT-PC) hat den\n                                       Neustart ... Grund: Betriebssystem: Service Pack (geplant)"
	if p == "reg" and not args.is_empty() and _key(al):
		var op := str(args[0]).to_lower()
		Game.add_time(6, "sicht")
		if op == "query":
			befund_nutzung = true
			log_event("reg query UX\\Settings")
			return "\nHKEY_LOCAL_MACHINE\\SOFTWARE\\Microsoft\\WindowsUpdate\\UX\\Settings\n    ActiveHoursStart    REG_DWORD    0x%x\n    ActiveHoursEnd    REG_DWORD    0x%x\n    SmartActiveHoursState    REG_DWORD    0x%d" % [start_h, ende_h, 1 if automatisch else 0]
		if op == "add":
			var wert := -1
			var i := args.find("/d")
			if i >= 0 and i + 1 < args.size():
				var d := str(args[i + 1]).to_lower()
				wert = d.hex_to_int() if d.begins_with("0x") else d.to_int()
			if wert < 0 or wert > 23:
				return "FEHLER: Ungültiger Wert für /d (0 bis 23)."
			var s := start_h
			var e := ende_h
			if "activehoursstart" in al:
				s = wert
			elif "activehoursend" in al:
				e = wert
			else:
				return null
			if posmod(e - s, 24) > 18:
				start_h = s
				ende_h = e
				test_ok = false
				return "Der Vorgang wurde erfolgreich beendet.\n(Hinweis: Nutzungszeit über 18 Stunden – Fenster Update ignoriert sie, bis sie wieder passt.)"
			start_h = s
			ende_h = e
			automatisch = false
			test_ok = false
			log_event("reg add Nutzungszeit %s" % _zeit_text())
			return "Der Vorgang wurde erfolgreich beendet."
		return null
	if p == "sc" and "wuauserv" in al and "config" in al and "disabled" in al:
		Game.add_time(5, "sicht")
		if not dienst_aus:
			dienst_aus = true
			test_ok = false
			malus.append([-10, "Dienst Fenster Update deaktiviert – der PC bekommt keine Sicherheitsupdates mehr."])
			log_event("sc config wuauserv disabled (Falle)")
		return "[SC] ChangeServiceConfig ERFOLG"
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Neustartplanung prüfen: Update bereitstellen, Uhr auf 13:00 vorstellen (Testmodus)", neustart_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func neustart_test() -> void:
	Game.add_time(60, "sicht")
	if dienst_aus:
		last_line = "Fenster Update: „Dienst nicht verfügbar“. Kein Neustart – aber auch keine Updates mehr."
	elif pausiert:
		last_line = "Fenster Update: „Updates ausgesetzt bis in fünf Wochen.“ Kein Neustart – bis dahin."
	elif neustart_in_arbeitszeit():
		last_line = "13:00 – „Ihr Gerät wird außerhalb der Nutzungszeit neu gestartet: in 5 Minuten.“ Genau das ist gestern passiert."
	else:
		last_line = "13:00 – Fenster Update: „Neustart geplant: heute %d:00 (außerhalb der Nutzungszeit).“ Arbeiten geht weiter." % ende_h
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Test: Neustart erst nach Feierabend")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Nutzungszeit 7–19 Uhr)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also Updates ja, aber erst nach Feierabend. Und wenn ich länger bleibe, sage ich vorher „Später neu starten“."
	log_event("Meister informiert (Nutzungszeit)")
	talk_customer()


func _behoben() -> bool:
	return arbeitszeit_geschuetzt() and ende_h - start_h <= 18 and not pausiert and not dienst_aus


func _ursache_bekannt() -> bool:
	return befund_ereignis and befund_nutzung


func admin_ziel() -> String:
	if not befund_ereignis:
		return "cmd: powershell Get-WinEvent -FilterHashtable @{LogName='System';Id=1074} -MaxEvents 5"
	if not befund_nutzung:
		return "Fenster Update > Erweiterte Optionen oder reg query HKLM\\SOFTWARE\\Microsoft\\WindowsUpdate\\UX\\Settings"
	if not _behoben():
		return "Nutzungszeit auf 7:00–19:00 (Updates aktiv lassen)"
	if not test_ok:
		return "Gespräch: Neustartplanung prüfen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_ereignis:
		return "„Neustart wird ausgeführt“ ist ein geordneter Neustart. Wer hat ihn ausgelöst? Das Systemprotokoll weiß es (Ereignis 1074)."
	return "Fenster Update startet außerhalb der Nutzungszeit neu. Die Nutzungszeit muss die ganze Arbeitszeit abdecken (höchstens 18 Stunden)."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"netzteil":
			return false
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
	var bronze: bool = not neustart_in_arbeitszeit()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("zeiten") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Kein Neustart mehr in der Arbeitszeit"],
		[_behoben(), "Nutzungszeit deckt 7:00–18:30, Updates aktiv"],
		[test_ok, "Funktionstest: Neustartplanung"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Ereignis 1074 und Nutzungszeit belegt"],
		[asked.has("zeiten"), "Arbeitszeit erfragt"],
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
	var s := "Fragen: was passiert (Neustart mit Meldung), Arbeitszeit (7 bis 18:30), neu eingerichtet (Jonas). Kein Netzteil. "
	s += "cmd: powershell Get-WinEvent -FilterHashtable @{LogName='System';Id=1074} (MoUsoCoreWorker.exe, Service Pack geplant), "
	s += "Nutzungszeit 8–12 in Fenster Update bzw. reg query HKLM\\SOFTWARE\\Microsoft\\WindowsUpdate\\UX\\Settings. "
	s += "Nutzungszeit 7:00–19:00 (höchstens 18 Stunden). Nicht aussetzen, Dienst nicht deaktivieren. Neustartplanung testen, Ticket, Meister informieren."
	return s
