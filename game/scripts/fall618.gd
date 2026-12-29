class_name Fall618
extends FallAdmin
## Auftrag 6.18: „SD-Kartenleser wird nicht mehr erkannt“ – Meister Schröder will die Fotos der Werkstattkamera
## über den USB-Kartenleser am Werkstatt-PC (Werkbank 2) übernehmen; der Kartenleser leuchtet, aber es erscheint
## kein Laufwerk. Jonas hat nach einem Artikel über USB-Angriffe per Skript den Treiber für USB-Massenspeicher
## abgeschaltet (Registrierung `HKLM\SYSTEM\CurrentControlSet\Services\USBSTOR`, Start = 4). Methode:
## `powershell Get-PnpDevice -FriendlyName *Massenspeicher*` (Status Error), `reg query … /v Start` (0x4),
## `reg add … /v Start /t REG_DWORD /d 3 /f`, Kartenleser neu einstecken, `dir F:\DCIM`. Start 0 (Boot) wirkt auch,
## ist aber falsch = Bronze. Falle: Schlüssel USBSTOR löschen; Fangfrage Treiber aus dem Internet.
## Fehlerbild: peri-usbstor. Koordinaten: Werkbank 2.

const FRAGEN_618 := [
	{"id": "was", "frage": "Was genau passiert, wenn Sie die Karte einstecken?",
		"antwort": "Der Kartenleser leuchtet, aber im Explorer kommt kein Laufwerk. Früher war das immer F:.",
		"notiz": "Kartenleser leuchtet, kein Laufwerk F:."},
	{"id": "andere", "frage": "Geht ein USB-Stick?",
		"antwort": "Hab ich probiert – auch nicht. Maus und Tastatur gehen aber.",
		"notiz": "Auch USB-Sticks gehen nicht, Eingabegeräte schon – betrifft nur Massenspeicher."},
	{"id": "wer", "frage": "Hat jemand etwas an USB eingestellt?",
		"antwort": "Jonas hat was von „USB-Angriffen“ gelesen und ein Skript laufen lassen. Seitdem, glaube ich.",
		"notiz": "Jonas: Skript gegen USB-Angriffe – Massenspeicher-Treiber abgeschaltet?"},
	# Fangfrage
	{"id": "treiber", "falle": true, "frage": "Ich lade schnell einen Kartenleser-Treiber aus dem Internet.",
		"antwort": "Von irgendeiner Download-Seite? Das hat doch früher ohne Treiber funktioniert.",
		"notiz": "Falle: fremde Treiber statt der Ursache."},
]

const ZEILEN_618 := [
	{"id": "fa", "text": "Auftrag: USB-Kartenleser am Werkstatt-PC zeigt kein Laufwerk"},
	{"id": "befund", "text": "Befund: USB-Massenspeichergerät mit Fehler, Dienst USBSTOR Start = 4 (deaktiviert)"},
	{"id": "treiber", "text": "Kartenleser-Treiber des Herstellers installiert"},
	{"id": "inst", "text": "USBSTOR Start = 3 (bei Bedarf) gesetzt, Kartenleser neu eingesteckt"},
	{"id": "test1", "text": "Test: Laufwerk F: erscheint, Fotos aus DCIM kopiert"},
	{"id": "kunde", "text": "Meister informiert: USB-Sperre nur per Richtlinie mit Ausnahmen, nicht per Skript"},
]

var start := 4
var erkannt := false
var schluessel_weg := false
var befund_pnp := false
var befund_reg := false
var test_ok := false


func _init() -> void:
	last_line = "Der Kartenleser am Werkstatt-PC zeigt meine Fotos nicht mehr an. Werkbank 2, guck mal bitte."


func auftrag_id() -> String:
	return "6.18"


func titel() -> String:
	return "Auftrag 6.18: „SD-Kartenleser wird nicht mehr erkannt“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_618


func ticket_zeilen() -> Array:
	return ZEILEN_618


func ticket_nr() -> String:
	return "#20261224-618"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder fotografiert Schäden an Kundengeräten für das Annahmeprotokoll.", "farbe": Color(0.25, 0.35, 0.3)}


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




func _query() -> String:
	if schluessel_weg:
		return "FEHLER: Der angegebene Registrierungsschlüssel bzw. Wert wurde nicht gefunden."
	if start == 4 and not befund_reg:
		befund_reg = true
		log_event("reg query USBSTOR: Start = 0x4 (deaktiviert)")
	return "\nHKEY_LOCAL_MACHINE\\SYSTEM\\CurrentControlSet\\Services\\USBSTOR\n    Start    REG_DWORD    0x%x" % start


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "reg" and "services\\usbstor" in al:
		Game.add_time(8, "sicht")
		if al.begins_with("query"):
			return _query()
		if al.begins_with("delete"):
			if not schluessel_weg:
				schluessel_weg = true
				erkannt = false
				test_ok = false
				malus.append([-10, "Dienstschlüssel USBSTOR gelöscht: Der Massenspeicher-Treiber startet gar nicht mehr."])
				log_event("reg delete USBSTOR (Falle)")
			return "Der Vorgang wurde erfolgreich beendet."
		if al.begins_with("add") and "/v start" in al:
			if schluessel_weg:
				return "FEHLER: Zugriff verweigert."
			var i := al.find("/d ")
			if i < 0:
				return "FEHLER: Ungültige Syntax. /d Daten fehlt."
			var w := al.substr(i + 3).strip_edges().get_slice(" ", 0)
			start = w.hex_to_int() if w.begins_with("0x") else int(w)
			test_ok = false
			log_event("reg add USBSTOR Start = %d" % start)
			return "Der Vorgang wurde erfolgreich beendet."
		return "FEHLER: Ungültige Syntax."
	if p == "powershell" and al.begins_with("get-pnpdevice"):
		Game.add_time(8, "sicht")
		if not erkannt and not befund_pnp:
			befund_pnp = true
			log_event("Get-PnpDevice: USB-Massenspeichergerät Status Error")
		return "\nStatus     Class           FriendlyName                       InstanceId\n------     -----           ------------                       ----------\n%s USB             USB-Massenspeichergerät            USB\\VID_0BDA&PID_0158\\20121\nOK         Keyboard        HID-Tastatur                       HID\\VID_046D&PID_C31C\\7&1\nOK         Mouse           HID-konforme Maus                  HID\\VID_046D&PID_C077\\7&2" % ("OK        " if erkannt else "Error     ")
	if p == "dir" and "f:" in al:
		Game.add_time(5, "sicht")
		if not erkannt:
			return "Das System kann den angegebenen Pfad nicht finden."
		return " Datenträger in Laufwerk F: ist CAM_SD\n\n Verzeichnis von F:\\DCIM\\100KRONW\n\n23.12.2026  10:12         4.812.334 IMG_0412.JPG\n23.12.2026  10:13         4.701.928 IMG_0413.JPG\n23.12.2026  14:40         5.022.117 IMG_0414.JPG\n               3 Datei(en),     14.536.379 Bytes"
	if (p == "robocopy" or p == "copy") and "f:" in al:
		Game.add_time(30, "sicht")
		if not erkannt:
			return "Das System kann den angegebenen Pfad nicht finden."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Fotos von F:\\DCIM kopiert")
		return "        3 Datei(en) kopiert."
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Kartenleser abziehen und neu einstecken lassen", neu_einstecken])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func neu_einstecken() -> void:
	Game.add_time(30, "sicht")
	erkannt = not schluessel_weg and start != 4
	test_ok = false
	if erkannt:
		last_line = "Pling – „CAM_SD (F:)“ ist da, mit den Fotos von gestern."
		log_event("Kartenleser neu eingesteckt: Laufwerk F: erkannt")
	else:
		last_line = "Leuchtet wieder, aber kein Laufwerk. Wie vorher."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (USB-Sperre gehört in eine Richtlinie)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der Gedanke war also gar nicht dumm – nur gehört so eine Sperre in eine Richtlinie mit Ausnahmen. Ich red mit Jonas."
	log_event("Meister informiert (USB-Sperre per Richtlinie)")
	talk_customer()


func _behoben() -> bool:
	return start == 3 and erkannt and not schluessel_weg


func _ursache_bekannt() -> bool:
	return befund_reg and befund_pnp


func admin_ziel() -> String:
	if not befund_pnp:
		return "cmd: powershell Get-PnpDevice -FriendlyName *Massenspeicher*"
	if not befund_reg:
		return "cmd: reg query HKLM\\SYSTEM\\CurrentControlSet\\Services\\USBSTOR /v Start"
	if start != 3:
		return "reg add HKLM\\SYSTEM\\CurrentControlSet\\Services\\USBSTOR /v Start /t REG_DWORD /d 3 /f"
	if not erkannt:
		return "Kartenleser neu einstecken lassen (Gespräch)."
	if not test_ok:
		return "Fotos kopieren: robocopy F:\\DCIM …"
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
	if not befund_reg:
		return "Maus und Tastatur gehen, nur Speicher nicht: Der Treiber für USB-Massenspeicher ist ein eigener Dienst (USBSTOR)."
	return "Start 3 = bei Bedarf starten, 4 = deaktiviert. Danach das Gerät neu einstecken."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"treiber":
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
	var bronze: bool = erkannt and not schluessel_weg
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("wer") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Kartenleser wird als Laufwerk erkannt"],
		[_behoben(), "USBSTOR wieder auf Start 3 (bei Bedarf), Gerät neu eingesteckt"],
		[test_ok, "Funktionstest: Fotos von F: kopiert"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Gerätestatus und Dienst-Starttyp belegt"],
		[asked.has("wer"), "Ursache erfragt (Skript gegen USB-Angriffe)"],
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
	var s := "Fragen: was passiert, geht ein USB-Stick (nein, Maus ja), hat jemand etwas eingestellt (Jonas, Skript). Keinen Treiber aus dem Internet. "
	s += "cmd: powershell Get-PnpDevice -FriendlyName *Massenspeicher* – Error; reg query HKLM\\SYSTEM\\CurrentControlSet\\Services\\USBSTOR /v Start – 0x4. "
	s += "reg add … /v Start /t REG_DWORD /d 3 /f, Kartenleser neu einstecken, dir F:\\DCIM, Fotos kopieren. Ticket, Meister informieren."
	return s
