class_name Fall359
extends FallAdmin
## Auftrag 3.59: „Jeden Vormittag um zehn ist der PC eine Stunde lang zäh“ – Am Werkstatt-PC ist der geplante Scan der
## Fenster-Sicherheit auf täglich 10:00 Uhr mit vollständiger Überprüfung gestellt (ScanScheduleDay 0, ScanParameters 2,
## ScanScheduleTime 10:00). Methode: Task-Manager-Blick im Gespräch (MsMpEng.exe), `powershell Get-MpPreference |
## Select ScanScheduleDay,ScanScheduleTime,ScanParameters`, `Get-MpComputerStatus` (FullScanAge, QuickScanAge),
## `Set-MpPreference -ScanScheduleTime 12:30` (Mittagspause) bzw. `-ScanParameters 1` täglich schnell plus wöchentlich
## voll; Test im Gespräch. Notlösung: geplante Scans aus (ScanScheduleDay 8, Bronze). Falle: Echtzeitschutz aus oder
## Ausschluss C:\ (−15). Fehlerbild: os-defender-zeitplan.
const FRAGEN_359 := [
	{"id": "was", "frage": "Was ist um zehn genau los?",
		"antwort": "Alles hakt, die Lüfter drehen hoch, Programme brauchen ewig. Gegen elf ist es wieder normal.",
		"notiz": "Täglich ca. 10–11 Uhr zäh, Lüfter laut."},
	{"id": "pause", "frage": "Wann ist hier niemand am PC?",
		"antwort": "Mittagspause von halb eins bis halb zwei. Nachts ist der PC aus.",
		"notiz": "Mittagspause 12:30–13:30, nachts aus."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit Jonas „die Sicherheit verschärft“ hat, vor drei Wochen.",
		"notiz": "Seit Änderung durch Jonas."},
	# Fangfrage
	{"id": "ram", "falle": true, "frage": "Der PC ist zu schwach, ich biete mehr Arbeitsspeicher an.",
		"antwort": "Den Rest des Tages läuft er doch prima.",
		"notiz": "Falle: Hardware reicht."},
]

const ZEILEN_359 := [
	{"id": "fa", "text": "Auftrag: PC täglich gegen 10 Uhr stark verlangsamt"},
	{"id": "befund", "text": "Befund: geplante vollständige Überprüfung täglich 10:00 (MsMpEng.exe)"},
	{"id": "ram", "text": "Arbeitsspeicher aufgerüstet"},
	{"id": "inst", "text": "Scan in die Mittagspause verlegt (12:30), Schutz unverändert aktiv"},
	{"id": "test1", "text": "Test: 10 Uhr ohne Last, Scan läuft 12:30"},
	{"id": "kunde", "text": "Meister informiert: Scan läuft in der Mittagspause"},
]

var zeit := "10:00"
var tag := 0
var parameter := 2
var echtzeit := true
var ausschluss_c := false
var befund_last := false
var befund_pref := false
var test_ok := false


func _init() -> void:
	last_line = "Jeden Tag um zehn ist mein PC eine Stunde lang kaum zu gebrauchen. Kannst du rausfinden, was da läuft?"


func auftrag_id() -> String:
	return "3.59"


func titel() -> String:
	return "Auftrag 3.59: „Jeden Vormittag um zehn ist der PC eine Stunde lang zäh“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_359


func ticket_zeilen() -> Array:
	return ZEILEN_359


func ticket_nr() -> String:
	return "#20261225-359"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder arbeitet vormittags am Werkstatt-PC.", "farbe": Color(0.25, 0.35, 0.3)}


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


## Läuft um 10 Uhr ein Scan?
func last_um_zehn() -> bool:
	return tag != 8 and zeit.begins_with("10")


func _in_pause() -> bool:
	return zeit >= "12:30" and zeit <= "13:15"


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	var cmdlet := str(args[0]).to_lower()
	match cmdlet:
		"get-mppreference":
			Game.add_time(8, "sicht")
			befund_pref = true
			log_event("Get-MpPreference: Tag %d, %s, Parameter %d" % [tag, zeit, parameter])
			return "\nScanScheduleDay                : %d\nScanScheduleTime               : %s:00\nScanParameters                 : %d\nDisableRealtimeMonitoring      : %s\nExclusionPath                  : %s\n\n(Tag 0 = täglich, 8 = nie; Parameter 1 = Schnellüberprüfung, 2 = vollständige Überprüfung)" % [tag, zeit, parameter, "False" if echtzeit else "True", "{C:\\}" if ausschluss_c else "{}"]
		"get-mpcomputerstatus":
			Game.add_time(8, "sicht")
			return "\nAMRunningMode        : Normal\nRealTimeProtectionEnabled : %s\nQuickScanAge         : %d\nFullScanAge          : 0\nFullScanEndTime      : heute 10:58:41" % ["True" if echtzeit else "False", 0 if parameter == 1 else 21]
		"set-mppreference", "add-mppreference":
			Game.add_time(10, "sicht")
			var geaendert := false
			var m := RegEx.create_from_string("-scanscheduletime\\s+(\\d{1,2}):(\\d{2})").search(al)
			if m:
				zeit = "%02d:%s" % [int(m.get_string(1)), m.get_string(2)]
				geaendert = true
			var d := RegEx.create_from_string("-scanscheduleday\\s+(\\d)").search(al)
			if d:
				tag = int(d.get_string(1))
				geaendert = true
			var p := RegEx.create_from_string("-scanparameters\\s+(\\d)").search(al)
			if p:
				parameter = int(p.get_string(1))
				geaendert = true
			if "-disablerealtimemonitoring $true" in al and echtzeit:
				echtzeit = false
				malus.append([-15, "Echtzeitschutz abgeschaltet – der PC ist ungeschützt."])
				log_event("Echtzeitschutz aus (Falle)")
				geaendert = true
			if "-exclusionpath" in al and ("c:\\ " in al + " " or al.ends_with("c:\\") or "c:\\\"" in al):
				if not ausschluss_c:
					ausschluss_c = true
					malus.append([-15, "Ausschluss für C:\\ – die Fenster-Sicherheit prüft praktisch nichts mehr."])
					log_event("Ausschluss C:\\ (Falle)")
				geaendert = true
			if geaendert:
				test_ok = false
				log_event("Zeitplan: Tag %d, %s, Parameter %d" % [tag, zeit, parameter])
			return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Um 10 Uhr mit Herrn Schröder in den Task-Manager schauen", taskmanager])
	opts.append(["Nächsten Tag beobachten (10 Uhr und Mittagspause)", tag_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func taskmanager() -> void:
	Game.add_time(60, "sicht")
	if last_um_zehn():
		befund_last = true
		log_event("Task-Manager: MsMpEng.exe 85 % CPU, Datenträger 100 %")
		last_line = "Task-Manager: „Antimalware Service Executable“ (MsMpEng.exe) 85 % CPU, Datenträger 100 %."
	else:
		last_line = "Task-Manager um 10 Uhr: alles ruhig, CPU 6 %."
	talk_customer()


func tag_test() -> void:
	Game.add_time(120, "sicht")
	if tag == 8:
		last_line = "Um 10 ist Ruhe. Aber in der Fenster-Sicherheit steht: „Keine geplante Überprüfung.“"
	elif last_um_zehn():
		last_line = "Wieder um zehn: alles zäh, MsMpEng.exe ganz oben."
	elif not echtzeit or ausschluss_c:
		last_line = "Ruhig, ja. Aber die Fenster-Sicherheit zeigt ein rotes Kreuz."
	elif not _in_pause():
		last_line = "Um zehn ist Ruhe – dafür hakt es jetzt um %s, mitten in der Arbeit." % zeit
	else:
		last_line = "Um 10 alles flüssig. Der Scan lief in der Mittagspause, um 13:12 war er fertig."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Tag beobachtet: Scan in der Mittagspause")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Scan in der Mittagspause)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Gut. Dann bleibt der PC über Mittag an – sage ich Jonas auch."
	log_event("Meister informiert (Scan-Zeitplan)")
	talk_customer()


func _behoben() -> bool:
	return tag != 8 and _in_pause() and echtzeit and not ausschluss_c


func _ursache_bekannt() -> bool:
	return befund_last and befund_pref


func admin_ziel() -> String:
	if not befund_last:
		return "Gespräch: um 10 Uhr in den Task-Manager schauen"
	if not befund_pref:
		return "cmd: powershell Get-MpPreference"
	if not _behoben():
		return "powershell Set-MpPreference -ScanScheduleTime 12:30"
	if not test_ok:
		return "Gespräch: nächsten Tag beobachten"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_pref:
		return "Wer frisst um zehn die Leistung? Erst im Task-Manager schauen, dann den Zeitplan der Fenster-Sicherheit lesen."
	return "Der Scan soll bleiben, nur nicht um zehn. In die Mittagspause legen – Schutz und Zeitplan bleiben an."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"ram":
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
	var bronze: bool = not last_um_zehn()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("pause") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Um 10 Uhr keine Last mehr"],
		[_behoben(), "Scan in der Mittagspause, Schutz aktiv"],
		[test_ok, "Funktionstest: Tag beobachtet"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Last und Zeitplan belegt"],
		[asked.has("pause"), "Arbeitszeiten erfragt"],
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
	var s := "Fragen: was (10–11 Uhr zäh), Pause (12:30–13:30), seit (Jonas). Kein RAM nachkaufen. "
	s += "Task-Manager um 10 (MsMpEng.exe), cmd: powershell Get-MpPreference (täglich 10:00, vollständig), "
	s += "Set-MpPreference -ScanScheduleTime 12:30. Echtzeitschutz und Zeitplan nicht abschalten, kein Ausschluss für C:\\. "
	s += "Tag beobachten, Ticket, Meister informieren."
	return s
