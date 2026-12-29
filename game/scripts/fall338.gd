class_name Fall338
extends FallAdmin
## Auftrag 3.38: „Nächtliche Sicherung bricht immer nach einer Viertelstunde ab“ – Am Werkstatt-PC (Werkbank 2) läuft
## um 22:00 die geplante Aufgabe „Sicherung Werkstatt“ (robocopy auf \\fs01\sicherung, etwa 2 Stunden). Nach
## einem „Energiespartipp“ geht der PC im Netzbetrieb nach 15 Minuten Leerlauf in den Energiesparmodus; robocopy
## bricht mit Fehler 64 ab. Methode: Protokoll lesen (`type C:\Sicherung\robocopy.log`), Systemprotokoll
## (`powershell Get-WinEvent`: Kernel-Power 42 um 22:15, Power-Troubleshooter 1 am Morgen), Energieeinstellung
## (`powercfg /query SCHEME_CURRENT SUB_SLEEP STANDBYIDLE`: 0x384 = 900 s), `powercfg /change standby-timeout-ac 0`
## (Monitor darf weiter ausgehen), Gegenprobe `schtasks /run /tn "Sicherung Werkstatt"` und Protokoll. Plan
## Höchstleistung (`powercfg /setactive SCHEME_MIN`) = Bronze (Monitor und Platten nie aus). Fehlerbild:
## os-energiesparmodus. Koordinaten: Werkbank 2.

const AUFGABE := "sicherung werkstatt"

const FRAGEN_338 := [
	{"id": "was", "frage": "Woran sehen Sie, dass die Sicherung nicht läuft?",
		"antwort": "Das NAS schickt jeden Morgen eine Mail: „Sicherung Werkstatt unvollständig“. Seit gut einer Woche.",
		"notiz": "Sicherung seit etwa einer Woche jeden Morgen unvollständig."},
	{"id": "aenderung", "frage": "Wurde am PC in letzter Zeit etwas umgestellt?",
		"antwort": "Jonas hat Energiespartipps aus der Hauszeitung umgesetzt. Der Bildschirm geht jetzt schneller aus, und der PC schläft wohl auch schneller ein.",
		"notiz": "Energiespartipps umgesetzt: Bildschirm und Energiesparmodus kürzer."},
	{"id": "morgens", "frage": "Wie finden Sie den PC morgens vor?",
		"antwort": "Der ist aus – also nicht richtig aus, die Lampe blinkt so langsam. Maus bewegen, dann ist er wieder da.",
		"notiz": "Morgens Betriebs-LED blinkt (Standby), Mausbewegung weckt."},
	# Fangfrage
	{"id": "tag", "falle": true, "frage": "Dann lassen wir die Sicherung einfach tagsüber laufen.",
		"antwort": "Tagsüber? Dann kriecht doch das Netz, wenn wir drucken und Rechnungen schreiben.",
		"notiz": "Falle: Sicherung in die Arbeitszeit legen statt die Ursache zu beheben."},
]

const ZEILEN_338 := [
	{"id": "fa", "text": "Auftrag: Nächtliche Sicherung am Werkstatt-PC bricht nach etwa 15 Minuten ab"},
	{"id": "befund", "text": "Befund: robocopy Fehler 64 um 22:15, Kernel-Power 42 (Energiesparmodus), Standby im Netzbetrieb nach 900 s"},
	{"id": "zeit", "text": "Sicherung auf 12:00 Uhr verlegt"},
	{"id": "inst", "text": "Energiesparmodus im Netzbetrieb auf „Nie“ (standby-timeout-ac 0), Bildschirm bleibt bei 10 Minuten"},
	{"id": "test1", "text": "Test: Aufgabe von Hand gestartet, robocopy ohne Fehler beendet"},
	{"id": "kunde", "text": "Meister informiert: Bildschirm darf ausgehen, der PC mit nächtlichen Aufgaben nicht schlafen"},
]

var standby_ac := 900
var plan := "Ausbalanciert"
var befund_log := false
var befund_event := false
var befund_pwr := false
var test_lauf := false
var test_ok := false


func _init() -> void:
	last_line = "Die Sicherung vom Werkstatt-PC ist jeden Morgen unvollständig. Kannst du mal nachsehen, Werkbank 2?"


func auftrag_id() -> String:
	return "3.38"


func titel() -> String:
	return "Auftrag 3.38: „Nächtliche Sicherung bricht immer nach einer Viertelstunde ab“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_338


func ticket_zeilen() -> Array:
	return ZEILEN_338


func ticket_nr() -> String:
	return "#20261224-338"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder bekommt jeden Morgen die Sicherungsmeldung des NAS.", "farbe": Color(0.25, 0.35, 0.3)}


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




func _schlaeft_ein() -> bool:
	return plan != "Höchstleistung" and standby_ac > 0 and standby_ac < 3 * 3600


func _behoben() -> bool:
	return plan == "Ausbalanciert" and standby_ac == 0


func _log() -> String:
	if test_lauf:
		if _behoben() and not test_ok:
			test_ok = true
			log_event("robocopy.log: Lauf ohne Fehler beendet")
		return "-------------------------------------------------------------------------------\n   ROBOCOPY     ::     Robustes Dateikopieren für Fenster\n-------------------------------------------------------------------------------\n  Gestartet: 24.12.2026 (Test, von Hand)\n     Quelle : C:\\Werkstatt\\\n       Ziel : \\\\fs01\\sicherung\\werkstatt\\\n\n               Insgesamt   Kopiert Übersprungen   FEHLER\n   Dateien:      48.212     1.204       47.008        0\n     Bytes:     212.4 g    3.81 g      208.6 g        0\n   Beendet: nach 01:58:41"
	if not befund_log:
		befund_log = true
		log_event("robocopy.log: Abbruch 22:15, Fehler 64")
	return "-------------------------------------------------------------------------------\n   ROBOCOPY     ::     Robustes Dateikopieren für Fenster\n-------------------------------------------------------------------------------\n  Gestartet: 23.12.2026 22:00:02\n     Quelle : C:\\Werkstatt\\\n       Ziel : \\\\fs01\\sicherung\\werkstatt\\\n\n    Neue Datei     412.3 m   C:\\Werkstatt\\Images\\WB2-2026-11.img\n23.12.2026 22:15:09 FEHLER 64 (0x00000040) Datei wird kopiert\n  C:\\Werkstatt\\Images\\WB2-2026-11.img\nDer angegebene Netzwerkname ist nicht mehr verfügbar.\n24.12.2026 06:58:31 FEHLER 53 (0x00000035) Zielverzeichnis wird abgerufen\nDer Netzwerkpfad wurde nicht gefunden. Wiederholung wird abgebrochen."


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "type" and "robocopy.log" in al:
		Game.add_time(10, "sicht")
		return _log()
	if p == "powershell" and al.begins_with("get-winevent"):
		Game.add_time(8, "sicht")
		if not befund_event:
			befund_event = true
			log_event("Systemprotokoll: Kernel-Power 42 um 22:15, Power-Troubleshooter 1 um 06:58")
		return "\n   ProviderName: Microsoft-Windows-Kernel-Power / Power-Troubleshooter\n\nTimeCreated            Id LevelDisplayName Message\n-----------            -- ---------------- -------\n24.12.2026 06:58:30     1 Information      Das System wurde aus einem Energiesparmodus reaktiviert.\n                                           Reaktivierungsquelle: USB-Eingabegerät (Maus)\n23.12.2026 22:15:04    42 Information      Das System wechselt in den Energiesparmodus.\n                                           Grund: Systemleerlauf\n23.12.2026 22:00:01   102 Information      Aufgabe „\\\\Sicherung Werkstatt“ gestartet"
	if p == "powercfg":
		Game.add_time(6, "sicht")
		if al.begins_with("/getactivescheme"):
			return "GUID des Energieschemas: %s  (%s)" % ["381b4222-f694-41f0-9685-ff5bb260df2e" if plan == "Ausbalanciert" else "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c", plan]
		if al.begins_with("/q") and ("standbyidle" in al or "sub_sleep" in al):
			if plan == "Ausbalanciert" and standby_ac == 900 and not befund_pwr:
				befund_pwr = true
				log_event("powercfg: Standby im Netzbetrieb nach 0x384 (900 s)")
			var ac := standby_ac if plan == "Ausbalanciert" else 0
			return "GUID des Energieschemas: 381b4222-f694-41f0-9685-ff5bb260df2e  (%s)\n  GUID der Untergruppe: 238c9fa8-0aad-41ed-83f4-97be242c8f20  (Energie sparen)\n    GUID der Energieeinstellung: 29f6c1db-86da-48c5-9fdb-f2b67b1f44da  (Energie sparen nach)\n      Index der aktuellen Wechselstromeinstellung: 0x%08x\n      Index der aktuellen Gleichstromeinstellung: 0x00000384" % [plan, ac]
		if al.begins_with("/requests"):
			return "DISPLAY:\nKeine.\n\nSYSTEM:\nKeine.\n\nAWAYMODE:\nKeine.\n\nEXECUTION:\nKeine."
		if al.begins_with("/change") and "standby-timeout-ac" in al:
			var w := al.substr(al.find("standby-timeout-ac") + 18).strip_edges().get_slice(" ", 0)
			standby_ac = int(w) * 60
			test_lauf = false
			test_ok = false
			log_event("powercfg /change standby-timeout-ac %s" % w)
			return ""
		if al.begins_with("/change"):
			return ""
		if al.begins_with("/setactive"):
			if "scheme_min" in al or "8c5e7fda" in al:
				plan = "Höchstleistung"
			elif "scheme_balanced" in al or "381b4222" in al:
				plan = "Ausbalanciert"
			test_lauf = false
			test_ok = false
			log_event("powercfg /setactive: %s" % plan)
			return ""
		return null
	if p == "schtasks" and AUFGABE in al:
		Game.add_time(10, "sicht")
		if al.begins_with("/run"):
			test_lauf = not _schlaeft_ein()
			test_ok = false
			if not test_lauf:
				log_event("Testlauf: PC geht nach 15 Minuten wieder in den Energiesparmodus")
				return "ERFOLGREICH: Es wurde versucht, die geplante Aufgabe „Sicherung Werkstatt“ auszuführen.\n(Testlauf: Nach 15 Minuten Leerlauf geht der PC in den Energiesparmodus – robocopy bricht erneut ab.)"
			Game.add_time(60, "sicht")
			log_event("Testlauf der Sicherung (von Hand)")
			return "ERFOLGREICH: Es wurde versucht, die geplante Aufgabe „Sicherung Werkstatt“ auszuführen."
		if al.begins_with("/query"):
			return "Ordner: \\\nAufgabenname:            \\Sicherung Werkstatt\nNächste Laufzeit:        24.12.2026 22:00:00\nStatus:                  Bereit\nLetztes Ergebnis:        %s" % ("0" if test_lauf else "64")
		if al.begins_with("/change") and "/st" in al:
			malus.append([-5, "Sicherung in die Arbeitszeit verlegt: Netz und Dateien während der Arbeit belegt."])
			return "ERFOLGREICH: Die Parameter der geplanten Aufgabe „Sicherung Werkstatt“ wurden geändert."
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func informieren_text() -> String:
	return "Meister informieren (Bildschirm aus ja, Energiesparmodus nein)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also Strom sparen am Bildschirm ist gut, aber der PC selbst darf nachts nicht einschlafen, wenn er was zu tun hat. Verstanden."
	log_event("Meister informiert (Energiesparmodus und nächtliche Aufgaben)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_log and befund_event and befund_pwr


func admin_ziel() -> String:
	if not befund_log:
		return "cmd: type C:\\Sicherung\\robocopy.log"
	if not befund_event:
		return "Systemprotokoll: powershell Get-WinEvent -LogName System -MaxEvents 20"
	if not befund_pwr:
		return "powercfg /query SCHEME_CURRENT SUB_SLEEP STANDBYIDLE"
	if not _behoben():
		return "powercfg /change standby-timeout-ac 0"
	if not test_ok:
		return "Gegenprobe: schtasks /run /tn \"Sicherung Werkstatt\", dann Protokoll lesen"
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
	if not befund_event:
		return "Wann genau bricht die Kopie ab, und was macht der PC in dieser Minute? Das Systemprotokoll weiß es."
	return "Der Wert „Energie sparen nach“ im Netzbetrieb heißt bei powercfg standby-timeout-ac (Minuten, 0 = nie)."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"zeit":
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
	var bronze: bool = not _schlaeft_ein()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "PC schläft während der Sicherung nicht mehr ein"],
		[_behoben(), "Plan Ausbalanciert, Energiesparmodus im Netzbetrieb „Nie“ (Bildschirm geht weiter aus)"],
		[test_ok, "Funktionstest: Sicherung von Hand gestartet, ohne Fehler beendet"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Protokoll, Ereignis 42 und Energieeinstellung belegt"],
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
	var s := "Fragen: woran sieht man es (Mail vom NAS), was wurde umgestellt (Energiespartipps), wie ist der PC morgens (Standby). Sicherung nicht in die Arbeitszeit legen. "
	s += "cmd: type C:\\Sicherung\\robocopy.log – Fehler 64 um 22:15; powershell Get-WinEvent – Kernel-Power 42 um 22:15; powercfg /query SCHEME_CURRENT SUB_SLEEP STANDBYIDLE – 900 s. "
	s += "powercfg /change standby-timeout-ac 0, schtasks /run /tn \"Sicherung Werkstatt\", Protokoll ohne Fehler. Ticket, Meister informieren."
	return s
