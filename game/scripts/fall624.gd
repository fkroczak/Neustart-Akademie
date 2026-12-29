class_name Fall624
extends FallAdmin
## Auftrag 6.24: „Ziffernblock geht bei der Anmeldung nie“ – Meister Schröder meldet sich am Werkstatt-PC
## (Werkbank 2) mit seiner PIN über den Ziffernblock an. Seit der Neuinstallation ist NumLock am
## Anmeldebildschirm jedes Mal aus: Die Ziffern wirken als Pfeiltasten, die PIN schlägt fehl.
## Ursache: Wert `InitialKeyboardIndicators` im Profil des Anmeldebildschirms (`HKU\.DEFAULT\Control Panel\Keyboard`)
## steht auf "0". Der Wert ist REG_SZ: "2" = NumLock an, "2147483650" = an und Zustand behalten.
## Methode: `reg query "HKU\.DEFAULT\Control Panel\Keyboard" /v InitialKeyboardIndicators`, `reg add … /t REG_SZ /d 2 /f`,
## Neustart, PIN am Anmeldebildschirm. Nur HKCU setzen wirkt erst nach der Anmeldung = Bronze; REG_DWORD statt
## REG_SZ wird nicht gelesen. Fangfrage neue Tastatur. Fehlerbild: peri-numlock. Koordinaten: Werkbank 2.

const SCHLUESSEL_DEF := "hku\\.default\\control panel\\keyboard"
const SCHLUESSEL_CU := "hkcu\\control panel\\keyboard"
const AN := ["2", "2147483650"]

const FRAGEN_624 := [
	{"id": "was", "frage": "Was genau passiert bei der Anmeldung?",
		"antwort": "Ich tipp meine PIN auf dem Ziffernblock, und nichts kommt an – der Cursor springt nur hin und her. Erst nach der NumLock-Taste geht's.",
		"notiz": "PIN über Ziffernblock: Ziffern wirken als Pfeiltasten, NumLock am Anmeldebildschirm aus."},
	{"id": "wann", "frage": "Seit wann ist das so?",
		"antwort": "Seit Jonas den PC letzte Woche neu aufgesetzt hat. Vorher war die Lampe beim Anmelden immer an.",
		"notiz": "Seit Neuinstallation – Einstellung des Anmeldebildschirms nicht übernommen."},
	{"id": "danach", "frage": "Und nach der Anmeldung, wenn Sie einmal NumLock gedrückt haben?",
		"antwort": "Dann bleibt's an, bis ich den PC wieder ausmache.",
		"notiz": "Nach dem Drücken bleibt NumLock bis zum Neustart an – Tastatur funktioniert."},
	# Fangfrage
	{"id": "tastatur", "falle": true, "frage": "Ich besorge Ihnen eine neue Tastatur.",
		"antwort": "Wieso? Die Tasten gehen doch alle – nur die Lampe ist beim Anmelden aus.",
		"notiz": "Falle: Hardware tauschen, obwohl die Tastatur funktioniert."},
]

const ZEILEN_624 := [
	{"id": "fa", "text": "Auftrag: NumLock am Anmeldebildschirm des Werkstatt-PCs immer aus, PIN-Eingabe scheitert"},
	{"id": "befund", "text": "Befund: InitialKeyboardIndicators im Profil .DEFAULT = 0"},
	{"id": "tastatur", "text": "Tastatur defekt, ersetzt"},
	{"id": "inst", "text": "HKU\\.DEFAULT\\Control Panel\\Keyboard: InitialKeyboardIndicators = 2 (REG_SZ)"},
	{"id": "test1", "text": "Test: Neustart, NumLock am Anmeldebildschirm an, PIN über Ziffernblock angenommen"},
	{"id": "kunde", "text": "Meister informiert: Wert gehört ins Installationsabbild"},
]

## Werte je Schlüssel: [Daten, Typ]
var def_wert := "0"
var def_typ := "REG_SZ"
var cu_wert := "0"
var cu_typ := "REG_SZ"
## Stand beim letzten Start (erst nach Neustart wirksam)
var start_def := false
var start_cu := false
var neu_gestartet := false
var befund_reg := false
var test_ok := false
var test_halb := false


func _init() -> void:
	last_line = "Bei der Anmeldung am Werkstatt-PC geht mein Ziffernblock nie. Werkbank 2, kannst du mal schauen?"


func auftrag_id() -> String:
	return "6.24"


func titel() -> String:
	return "Auftrag 6.24: „Ziffernblock geht bei der Anmeldung nie“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_624


func ticket_zeilen() -> Array:
	return ZEILEN_624


func ticket_nr() -> String:
	return "#20261224-624"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder meldet sich mit einer PIN an und tippt sie blind auf dem Ziffernblock.", "farbe": Color(0.25, 0.35, 0.3)}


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


static func _wirksam(wert: String, typ: String) -> bool:
	return typ == "REG_SZ" and wert in AN


## Der Anmeldebildschirm liest .DEFAULT, das Benutzerprofil nach der Anmeldung HKCU – beides nur beim Start bzw. bei der Anmeldung.
func on_os_started() -> void:
	super()
	start_def = _wirksam(def_wert, def_typ)
	start_cu = _wirksam(cu_wert, cu_typ)
	neu_gestartet = true
	test_ok = false
	test_halb = false


func _query(def: bool) -> String:
	var wert: String = def_wert if def else cu_wert
	var typ: String = def_typ if def else cu_typ
	if def and def_wert == "0" and not befund_reg:
		befund_reg = true
		log_event("reg query .DEFAULT: InitialKeyboardIndicators = 0")
	var pfad := "HKEY_USERS\\.DEFAULT\\Control Panel\\Keyboard" if def else "HKEY_CURRENT_USER\\Control Panel\\Keyboard"
	var anzeige := wert
	if typ == "REG_DWORD":
		anzeige = "0x%x" % int(wert)
	return "\n%s\n    InitialKeyboardIndicators    %s    %s" % [pfad, typ, anzeige]


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower().replace("\"", "")
	var p := prog.to_lower()
	if p != "reg":
		return null
	var def := SCHLUESSEL_DEF in al or "hkey_users\\.default\\control panel\\keyboard" in al
	var cu := SCHLUESSEL_CU in al or "hkey_current_user\\control panel\\keyboard" in al
	if not def and not cu:
		return null
	Game.add_time(8, "sicht")
	if al.begins_with("query"):
		return _query(def)
	if al.begins_with("add") and "/v initialkeyboardindicators" in al:
		var i := al.find("/d ")
		if i < 0:
			return "FEHLER: Ungültige Syntax. /d Daten fehlt."
		var w := al.substr(i + 3).strip_edges().get_slice(" ", 0)
		var typ := "REG_SZ"
		var t := al.find("/t ")
		if t >= 0:
			typ = al.substr(t + 3).strip_edges().get_slice(" ", 0).to_upper()
		if typ == "REG_DWORD" and w.begins_with("0x"):
			w = str(w.hex_to_int())
		if def:
			def_wert = w
			def_typ = typ
		else:
			cu_wert = w
			cu_typ = typ
		test_ok = false
		log_event("reg add %s InitialKeyboardIndicators = %s (%s)" % [".DEFAULT" if def else "HKCU", w, typ])
		return "Der Vorgang wurde erfolgreich beendet."
	if al.begins_with("delete"):
		return "Der Vorgang wurde erfolgreich beendet." if def else "FEHLER: Der angegebene Wert wurde nicht gefunden."
	return "FEHLER: Ungültige Syntax."


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Meister am Anmeldebildschirm die PIN eintippen lassen", pin_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func pin_test() -> void:
	Game.add_time(40, "sicht")
	if not neu_gestartet:
		last_line = "Ich bin doch schon angemeldet. Starte neu, dann tipp ich die PIN – so wie jeden Morgen."
	elif start_def:
		test_ok = _behoben()
		last_line = "Die NumLock-Lampe ist schon beim Anmeldebildschirm an – PIN getippt, drin. So war's früher."
		log_event("PIN-Test nach Neustart: NumLock an, Anmeldung erfolgreich")
	elif start_cu:
		test_halb = true
		last_line = "Beim Anmelden wieder aus, PIN geht nicht. Nach der Anmeldung ist sie dann an – das bringt mir nichts."
		log_event("PIN-Test: NumLock am Anmeldebildschirm aus, erst nach der Anmeldung an")
	else:
		last_line = "Wieder aus. Ziffern springen nur hin und her, erst mit der NumLock-Taste geht's."
		log_event("PIN-Test: NumLock am Anmeldebildschirm aus")
	neu_gestartet = false
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Wert ins Installationsabbild übernehmen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Gut, dann sag ich Jonas, dass der Wert in sein Abbild kommt – sonst haben wir das bei jedem neuen PC."
	log_event("Meister informiert (Wert ins Abbild)")
	talk_customer()


func _behoben() -> bool:
	return _wirksam(def_wert, def_typ)


func admin_ziel() -> String:
	if not befund_reg:
		return "cmd: reg query \"HKU\\.DEFAULT\\Control Panel\\Keyboard\" /v InitialKeyboardIndicators"
	if not _behoben():
		return "reg add \"HKU\\.DEFAULT\\Control Panel\\Keyboard\" /v InitialKeyboardIndicators /t REG_SZ /d 2 /f"
	if not test_ok:
		return "Neu starten (shutdown /r /t 0), dann PIN-Test im Gespräch."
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
		return "Der Anmeldebildschirm läuft vor jedem Benutzer: Er nimmt die Tastatureinstellung aus dem Profil .DEFAULT unter HKEY_USERS."
	return "InitialKeyboardIndicators ist eine Zeichenfolge (REG_SZ): \"2\" = NumLock an. Wirkt erst beim nächsten Start."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_reg
		"tastatur":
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
	var bronze: bool = _behoben() or _wirksam(cu_wert, cu_typ)
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund_reg and doc.get("befund", false) and asked.has("wann") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "NumLock wird beim Start eingeschaltet"],
		[_behoben(), "Wert im Profil des Anmeldebildschirms (.DEFAULT) als REG_SZ gesetzt"],
		[test_ok, "Funktionstest: nach Neustart PIN über den Ziffernblock angenommen"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[befund_reg and doc.get("befund", false), "Sonderleistung: alter Wert per reg query belegt"],
		[asked.has("wann"), "Auslöser erfragt (Neuinstallation)"],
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
	var s := "Fragen: was passiert, seit wann (Neuinstallation), danach (bleibt an). Keine neue Tastatur. "
	s += "cmd: reg query \"HKU\\.DEFAULT\\Control Panel\\Keyboard\" /v InitialKeyboardIndicators – 0. "
	s += "reg add … /v InitialKeyboardIndicators /t REG_SZ /d 2 /f (nicht HKCU: das gilt erst nach der Anmeldung; nicht REG_DWORD). "
	s += "shutdown /r /t 0, PIN-Test am Anmeldebildschirm. Ticket, Meister: Wert ins Installationsabbild."
	return s
