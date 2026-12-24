class_name Fall336
extends FallAdmin
## Auftrag 3.36: „Speichern geht nicht mehr – Speicherort nicht verfügbar“ – Azubi Jonas hat letzten Monat am
## Werkstatt-PC (Werkbank 2) den Ordner Dokumente „um Platz zu sparen“ auf die externe USB-Festplatte E:\Dokumente
## verschoben (Eigenschaften > Pfad). Die Platte liegt seitdem im Regal; Programme melden beim Speichern „Speicherort
## nicht verfügbar“. Methode: Registrierung lesen (`reg query "HKCU\…\Explorer\User Shell Folders" /v Personal` =
## E:\Dokumente), Platte holen lassen, Daten zurückholen (`robocopy E:\Dokumente "%USERPROFILE%\Documents" /e`),
## Pfad zurücksetzen (`reg add … /v Personal /t REG_EXPAND_SZ /d "%USERPROFILE%\Documents" /f`), abmelden (`logoff`,
## Explorer liest die Ordner bei der Anmeldung), Testspeichern. Ohne /t REG_EXPAND_SZ wird %USERPROFILE% nicht
## aufgelöst. Nur Pfad zurück ohne Daten = Bronze. Falle: ganzen Schlüssel löschen. Fehlerbild: os-shell-folders.
## Koordinaten: Werkbank 2.

const SCHLUESSEL := "hkcu\\software\\microsoft\\windows\\currentversion\\explorer\\user shell folders"
const LOKAL := "%USERPROFILE%\\Documents"
const EXTERN := "E:\\Dokumente"

const FRAGEN_336 := [
	{"id": "was", "frage": "Was genau passiert beim Speichern?",
		"antwort": "Egal ob Rechnung oder Brief: „Speicherort nicht verfügbar – E:\\Dokumente“. Früher ging das einfach in Dokumente.",
		"notiz": "Speichern in Dokumente scheitert, Pfad zeigt auf E:\\Dokumente."},
	{"id": "wann", "frage": "Hat jemand am Ordner Dokumente etwas geändert?",
		"antwort": "Jonas hat letzten Monat was verschoben, wegen Platz auf C:. Auf so eine kleine USB-Festplatte, die liegt jetzt im Regal.",
		"notiz": "Dokumente per Pfad auf die externe Platte verschoben, Platte nicht mehr angeschlossen."},
	{"id": "platte", "frage": "Können Sie die USB-Festplatte bitte holen?",
		"antwort": "Klar, hier ist sie. Da sind ja dann meine ganzen Briefe drauf, oder?",
		"notiz": "Externe Platte angeschlossen – darauf liegen die Dokumente des letzten Monats."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich lege einfach ein neues Benutzerprofil an, dann ist alles wie neu.",
		"antwort": "Und meine ganzen Einstellungen, Drucker, Lesezeichen? Das will ich nicht.",
		"notiz": "Falle: neues Profil statt den einen Pfad zu korrigieren."},
]

const ZEILEN_336 := [
	{"id": "fa", "text": "Auftrag: Speichern in Dokumente am Werkstatt-PC scheitert („Speicherort nicht verfügbar“)"},
	{"id": "befund", "text": "Befund: User Shell Folders – Personal zeigt auf E:\\Dokumente (externe Platte, nicht angeschlossen)"},
	{"id": "profil", "text": "Neues Benutzerprofil angelegt"},
	{"id": "daten", "text": "Dokumente von E:\\Dokumente zurück nach C:\\Users\\systemhaus\\Documents kopiert (robocopy /e)"},
	{"id": "inst", "text": "Pfad Personal auf %USERPROFILE%\\Documents (REG_EXPAND_SZ) zurückgesetzt, neu angemeldet"},
	{"id": "test1", "text": "Test: Rechnung in Dokumente gespeichert, alte Briefe vorhanden"},
	{"id": "kunde", "text": "Meister informiert: Platz auf C: anders schaffen, Ordner nicht auf Wechseldatenträger legen"},
]

var pfad := EXTERN
var pfad_typ := "REG_EXPAND_SZ"
var wirksam := EXTERN
var wirksam_typ := "REG_EXPAND_SZ"
var platte := false
var daten_zurueck := false
var schluessel_weg := false
var befund_reg := false
var befund_fehler := false
var test_ok := false


func _init() -> void:
	last_line = "Am Werkstatt-PC an Werkbank 2 kann ich nichts mehr speichern. Immer „Speicherort nicht verfügbar“. Schau mal bitte."


func auftrag_id() -> String:
	return "3.36"


func titel() -> String:
	return "Auftrag 3.36: „Speichern geht nicht mehr – Speicherort nicht verfügbar“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_336


func ticket_zeilen() -> Array:
	return ZEILEN_336


func ticket_nr() -> String:
	return "#20261224-336"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder schreibt am Werkstatt-PC Rechnungen und Briefe.", "farbe": Color(0.25, 0.35, 0.3)}


func domaene_bauen() -> Kundendomaene:
	return null


func ask_question(id: String) -> void:
	super(id)
	if id == "platte" and not platte:
		platte = true
		log_event("Externe USB-Festplatte E: angeschlossen")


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



func on_os_started() -> void:
	super()
	_anmelden()


func os_abgemeldet() -> void:
	Game.add_time(60)
	_anmelden()


func _anmelden() -> void:
	wirksam = pfad
	wirksam_typ = pfad_typ
	test_ok = false


func _speichern_geht() -> bool:
	if schluessel_weg:
		return true
	if wirksam == EXTERN:
		return platte
	return wirksam.to_lower() == LOKAL.to_lower() and wirksam_typ == "REG_EXPAND_SZ"


func _behoben() -> bool:
	return pfad.to_lower() == LOKAL.to_lower() and pfad_typ == "REG_EXPAND_SZ" and _speichern_geht() and not schluessel_weg


func _wert_d(roh: String) -> String:
	var i := roh.to_lower().find("/d ")
	if i < 0:
		return ""
	var r := roh.substr(i + 3).strip_edges()
	if r.begins_with("\""):
		return r.get_slice("\"", 1)
	return r.get_slice(" ", 0)


var _roh := ""


func cmd_eingabe(eingabe: String) -> void:
	_roh = eingabe


func _query() -> String:
	if schluessel_weg:
		return "FEHLER: Der angegebene Registrierungsschlüssel bzw. Wert wurde nicht gefunden."
	if pfad == EXTERN and not befund_reg:
		befund_reg = true
		log_event("reg query User Shell Folders: Personal = E:\\Dokumente")
	return "\nHKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\User Shell Folders\n    Desktop     REG_EXPAND_SZ    %%USERPROFILE%%\\Desktop\n    Personal    %s    %s\n    My Pictures REG_EXPAND_SZ    %%USERPROFILE%%\\Pictures\n    {374DE290-123F-4565-9164-39C4925E467B}    REG_EXPAND_SZ    %%USERPROFILE%%\\Downloads" % [pfad_typ, pfad]


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "logoff":
		var os: FensterOS = Game.hud.bildschirm.os if Game.hud and Game.hud.bildschirm else null
		if os:
			os.abmelden()
		else:
			os_abgemeldet()
		return ""
	if p == "reg" and "user shell folders" in al:
		Game.add_time(8, "sicht")
		if al.begins_with("query"):
			return _query()
		if al.begins_with("delete"):
			if not "/v" in al:
				if not schluessel_weg:
					schluessel_weg = true
					malus.append([-10, "Ganzen Schlüssel User Shell Folders gelöscht: alle Ordnerpfade auf Standard, Daten auf E: vergessen."])
					log_event("reg delete User Shell Folders (ganzer Schlüssel, Falle)")
				return "Der Vorgang wurde erfolgreich beendet."
			return "Der Vorgang wurde erfolgreich beendet."
		if al.begins_with("add") and "/v personal" in al:
			var d := _wert_d(_roh if _roh != "" else al)
			if d == "":
				return "FEHLER: Ungültige Syntax. /d Daten fehlt."
			pfad = d
			pfad_typ = "REG_EXPAND_SZ" if "reg_expand_sz" in al else "REG_SZ"
			test_ok = false
			log_event("reg add Personal = %s (%s)" % [pfad, pfad_typ])
			return "Der Vorgang wurde erfolgreich beendet."
		return "FEHLER: Ungültige Syntax."
	if p == "dir" and "e:" in al:
		Game.add_time(4, "sicht")
		if not platte:
			return "Das System kann den angegebenen Pfad nicht finden."
		return " Volume in Laufwerk E: hat keine Bezeichnung.\n\n Verzeichnis von E:\\Dokumente\n\n02.12.2026  09:14    <DIR>          Rechnungen\n09.12.2026  16:02    <DIR>          Briefe\n18.12.2026  11:40            48.211 Angebot_Hofmann.docx\n               1 Datei(en),         48.211 Bytes\n               2 Verzeichnis(se)"
	if p == "robocopy" and "e:\\dokumente" in al:
		Game.add_time(90, "sicht")
		if not platte:
			return "FEHLER 3 (0x00000003) Quellverzeichnis E:\\Dokumente\\ wird abgerufen\nDas System kann den angegebenen Pfad nicht finden."
		if not ("documents" in al or "%userprofile%" in al):
			return "Zielverzeichnis fehlt oder falsch (z. B. \"%USERPROFILE%\\Documents\")."
		if not "/e" in al:
			return "Dateien: 1 kopiert (nur Angebot_Hofmann.docx). Unterordner Rechnungen und Briefe fehlen (/e)."
		if not daten_zurueck:
			daten_zurueck = true
			log_event("robocopy E:\\Dokumente nach Documents /e: 214 Dateien zurückkopiert")
		return "-------------------------------------------------------------------------------\n   ROBOCOPY     ::     Robustes Dateikopieren für Fenster\n-------------------------------------------------------------------------------\n  Quelle : E:\\Dokumente\\\n    Ziel : C:\\Users\\systemhaus\\Documents\\\n\n               Insgesamt   Kopiert Übersprungen\n Verzeich.:         14        14         0\n   Dateien:        214       214         0\n     Bytes:    86.4 m    86.4 m         0"
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not asked.has("platte"):
		opts.append(["Externe USB-Festplatte holen lassen", ask_question.bind("platte")])
	opts.append(["Meister eine Rechnung in Dokumente speichern lassen", speichern])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func speichern() -> void:
	Game.add_time(60, "sicht")
	if not _speichern_geht():
		var ort: String = wirksam if wirksam_typ == "REG_EXPAND_SZ" or not "%" in wirksam else wirksam + " (wird nicht aufgelöst)"
		last_line = "Wieder: „Speicherort nicht verfügbar – %s“." % ort
		if not befund_fehler:
			befund_fehler = true
			log_event("Speichern: Speicherort nicht verfügbar (%s)" % wirksam)
	elif wirksam == EXTERN:
		last_line = "Jetzt geht's – aber nur, weil die kleine Platte dran ist. Die nehme ich doch abends mit …"
	elif not daten_zurueck:
		last_line = "Speichern geht. Aber wo sind meine Briefe vom letzten Monat? Der Ordner ist ja fast leer!"
	else:
		last_line = "Gespeichert – und die Briefe und Rechnungen sind auch alle wieder da."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Testspeichern in Dokumente, alte Dokumente vorhanden")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Dokumente gehören nicht auf eine Wechselplatte)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Verstehe – Platz auf C: schaffen wir lieber mit der Datenträgerbereinigung. Ich sag's Jonas."
	log_event("Meister informiert (Ordner nicht auf Wechseldatenträger)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_reg and asked.has("wann")


func admin_ziel() -> String:
	if not befund_reg:
		return "cmd: reg query \"HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\User Shell Folders\" /v Personal"
	if not daten_zurueck:
		return "Daten zurückholen: Platte holen lassen, robocopy E:\\Dokumente \"%USERPROFILE%\\Documents\" /e"
	if not _behoben():
		return "reg add … /v Personal /t REG_EXPAND_SZ /d \"%USERPROFILE%\\Documents\" /f, danach logoff"
	if not test_ok:
		return "Meister speichern lassen (Gespräch)."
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
		return "Wohin zeigt der Ordner Dokumente? Die Pfade stehen in HKCU\\…\\Explorer\\User Shell Folders."
	if not daten_zurueck:
		return "Erst die Daten von der Platte zurückholen, dann den Pfad ändern."
	return "%USERPROFILE% wird nur als REG_EXPAND_SZ aufgelöst. Explorer liest die Pfade bei der Anmeldung."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_reg
		"profil":
			return false
		"daten":
			return daten_zurueck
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
	var bronze: bool = _speichern_geht() and wirksam != EXTERN and not schluessel_weg
	var silver: bool = _behoben() and daten_zurueck and test_ok and doc_core and doc.get("daten", false) and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Speichern in Dokumente geht wieder (ohne Wechselplatte)"],
		[_behoben(), "Pfad Personal korrekt (%USERPROFILE%\\Documents, REG_EXPAND_SZ)"],
		[daten_zurueck, "Dokumente von der externen Platte zurückgeholt"],
		[test_ok, "Funktionstest: Rechnung gespeichert, alte Dokumente da"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Registrierungspfad und Herkunft belegt"],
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
	var s := "Fragen: was passiert beim Speichern, wer hat am Ordner etwas geändert (Jonas, USB-Platte), Platte holen lassen. Kein neues Profil. "
	s += "cmd: reg query \"HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\User Shell Folders\" /v Personal – E:\\Dokumente. "
	s += "robocopy E:\\Dokumente \"%USERPROFILE%\\Documents\" /e; reg add … /v Personal /t REG_EXPAND_SZ /d \"%USERPROFILE%\\Documents\" /f; logoff. "
	s += "Testspeichern, Ticket, Meister informieren."
	return s
