class_name Fall345
extends FallAdmin
## Auftrag 3.45: „Laufwerk D: ist nach der Neuinstallation gesperrt“ – Jonas hat den Werkstatt-PC auf Werkbank 2 neu
## installiert (neue System-SSD, C: wieder verschlüsselt). Die Datenplatte D: mit dem Messarchiv ist mit der
## Laufwerkverschlüsselung geschützt und wurde bisher von der alten Installation automatisch entsperrt. Die neue
## Installation kennt den Schlüssel nicht: D: ist gesperrt.
## Methode: `dir D:` (gesperrt), `manage-bde -status D:` (Gesperrt), `manage-bde -protectors -get D:`
## (ID des numerischen Kennworts), im Kennwort-Safe am Stehpult (`werkstatt_pc_optionen()`) den Ausdruck mit derselben
## ID finden, `manage-bde -unlock D: -RecoveryPassword …`, `manage-bde -autounlock -enable D:`, Neustart, `dir D:`.
## Fallen: Schlüssel des alten C: probieren (falsches Kennwort), `manage-bde -off D:` (Kundendaten unverschlüsselt,
## Abzug), `format D:` (Daten weg); ohne Automatik nach jedem Neustart wieder gesperrt (Bronze).
## Fehlerbild: os-datenlaufwerk-gesperrt. Koordinaten: Werkstatt-PC auf Werkbank 2.

const ID_D := "7A3F0D12-5B8E-4C21-A6D4-E91B2C70F3A5"
const ID_ALT := "1C9B2E40-77D1-4F0A-8B3C-5E6D2A9F0B17"
const KEY_D := "418231-602844-129987-551023-207955-683221-090552-314116"
const KEY_ALT := "152086-330297-718144-062711-495308-260084-617529-803462"

const FRAGEN_345 := [
	{"id": "was", "frage": "Was ist mit D: genau?",
		"antwort": "Im Explorer hat D: ein Schloss, und beim Doppelklick will er ein Kennwort. Da liegt das ganze Messarchiv drauf.",
		"notiz": "D: gesperrt (Laufwerkverschlüsselung), Messarchiv."},
	{"id": "seit", "frage": "Seit wann? Was wurde gemacht?",
		"antwort": "Seit gestern. Jonas hat den PC neu aufgesetzt, neue SSD für C:. D: hat er gar nicht angefasst.",
		"notiz": "Neuinstallation von C: – automatische Entsperrung von D: hing an der alten Installation."},
	{"id": "schluessel", "frage": "Gibt es die Wiederherstellungsschlüssel noch?",
		"antwort": "Die Ausdrucke liegen im Kennwort-Safe, Ordner Werkstatt-PCs. Da sind aber mehrere drin.",
		"notiz": "Ausdrucke im Kennwort-Safe – über die Schlüssel-ID zuordnen."},
	# Fangfrage
	{"id": "formatieren", "falle": true, "frage": "Ohne Kennwort kommen wir nicht ran, ich formatiere D: neu.",
		"antwort": "Und das Messarchiv? Das sind sieben Jahre Messprotokolle!",
		"notiz": "Falle: Daten aufgeben statt Wiederherstellungsschlüssel suchen."},
]

const ZEILEN_345 := [
	{"id": "fa", "text": "Auftrag: Datenlaufwerk D: nach Neuinstallation gesperrt"},
	{"id": "befund", "text": "Befund: D: verschlüsselt, automatische Entsperrung hing an der alten Installation; Schlüssel-ID 7A3F0D12 im Safe zugeordnet"},
	{"id": "format", "text": "D: neu formatiert"},
	{"id": "inst", "text": "D: mit Wiederherstellungsschlüssel entsperrt, automatische Entsperrung aktiviert, Verschlüsselung bleibt"},
	{"id": "test1", "text": "Test: nach Neustart ist D: ohne Eingabe zugänglich"},
	{"id": "kunde", "text": "Meister informiert: Schlüssel-Ausdruck bleibt im Safe, bei Neuinstallation automatische Entsperrung neu einrichten"},
]

var gesperrt := true
var auto := false
var aus := false
var formatiert := false
var falsch := 0
var befund_status := false
var befund_id := false
var safe_gelesen := false
var test_ok := false
var neustart_nach_auto := false


func _init() -> void:
	last_line = "Seit Jonas den Werkstatt-PC neu aufgesetzt hat, kommt keiner mehr an D: ran. Da liegt das Messarchiv. Hilfst du?"


func auftrag_id() -> String:
	return "3.45"


func titel() -> String:
	return "Auftrag 3.45: „Laufwerk D: ist nach der Neuinstallation gesperrt“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_345


func ticket_zeilen() -> Array:
	return ZEILEN_345


func ticket_nr() -> String:
	return "#20261224-345"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder braucht das Messarchiv für eine Reklamation.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Kennwort-Safe: Ordner Werkstatt-PCs", kennwort_safe]]


func kennwort_safe() -> void:
	Game.add_time(60, "sicht")
	if not safe_gelesen:
		safe_gelesen = true
		log_event("Kennwort-Safe: zwei Ausdrucke für den Werkstatt-PC WB2")
	var t := "Ordner „Werkstatt-PCs“ · Ausdrucke Wiederherstellungsschlüssel\n\n"
	t += "WS-WB2 · Laufwerk C: (Installation 03/2024)\nSchlüssel-ID: %s\nWiederherstellungsschlüssel: %s\n\n" % [ID_ALT, KEY_ALT]
	t += "WS-WB2 · Laufwerk D: Messarchiv (verschlüsselt 05/2024)\nSchlüssel-ID: %s\nWiederherstellungsschlüssel: %s" % [ID_D, KEY_D]
	Game.hud.show_dialog("Kennwort-Safe", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Stehpult")


func _status_text(nur_d: bool) -> String:
	var t := ""
	if not nur_d:
		t += "\nVolume C: [System]\n    Größe:                     476,29 GB\n    Konvertierungsstatus:      Vollständig verschlüsselt\n    Schutzstatus:              Der Schutz ist aktiviert.\n    Sperrstatus:               Entsperrt\n    Automatische Entsperrung:  -\n    Schlüsselschutzvorrichtungen:\n        TPM\n        Numerisches Kennwort\n"
	if formatiert:
		return t + "\nVolume D: [Messarchiv]\n    Größe:                     1863,01 GB\n    Konvertierungsstatus:      Vollständig entschlüsselt\n    Schutzstatus:              Der Schutz ist deaktiviert.\n    Sperrstatus:               Entsperrt\n    (neu formatiert, leer)"
	t += "\nVolume D: [Messarchiv]\n    Größe:                     1863,01 GB\n"
	if gesperrt:
		t += "    Konvertierungsstatus:      Unbekannt\n    Schutzstatus:              Unbekannt\n    Sperrstatus:               Gesperrt\n    Automatische Entsperrung:  Deaktiviert\n    Schlüsselschutzvorrichtungen:\n        Numerisches Kennwort"
	else:
		t += "    Konvertierungsstatus:      %s\n    Schutzstatus:              %s\n    Sperrstatus:               Entsperrt\n    Automatische Entsperrung:  %s\n    Schlüsselschutzvorrichtungen:\n        Numerisches Kennwort%s" % ["Entschlüsselung wird ausgeführt" if aus else "Vollständig verschlüsselt", "Der Schutz ist deaktiviert." if aus else "Der Schutz ist aktiviert.", "Aktiviert" if auto else "Deaktiviert", "\n        Externer Schlüssel (für automatische Entsperrung)" if auto else ""]
	return t


## dir D:, format D: und manage-bde für D: über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower()
	if p == "dir" and al.begins_with("d:"):
		Game.add_time(5, "sicht")
		if formatiert:
			return "\n Volume in Laufwerk D: hat keine Bezeichnung.\n\n Verzeichnis von D:\\\n\nDatei nicht gefunden"
		if gesperrt:
			return "Das Laufwerk ist durch die Laufwerkverschlüsselung gesperrt.\nSie müssen das Laufwerk entsperren (manage-bde -unlock)."
		if neustart_nach_auto and auto and not test_ok and not aus:
			test_ok = true
			log_event("Test: nach Neustart D: ohne Eingabe zugänglich")
		return "\n Volume in Laufwerk D: ist Messarchiv\n\n Verzeichnis von D:\\\n\n12.03.2026  08:14    <DIR>          Messprotokolle 2019-2026\n02.12.2026  16:40    <DIR>          Reklamationen\n18.11.2026  11:02    <DIR>          Kalibrierscheine\n               0 Datei(en)              0 Bytes\n               3 Verzeichnis(se), 1.142.311.006.208 Bytes frei"
	if p == "format" and al.begins_with("d:"):
		Game.add_time(60)
		if not formatiert:
			formatiert = true
			gesperrt = false
			malus.append([-20, "D: formatiert: sieben Jahre Messprotokolle gelöscht."])
			log_event("format D: – Messarchiv gelöscht (Falle)")
		return "\nAchtung: Alle Daten auf dem Datenträger in Laufwerk D: gehen verloren!\nFormatieren ... 100 Prozent abgeschlossen.\nDas Formatieren ist abgeschlossen."
	if p != "manage-bde":
		return null
	Game.add_time(5, "sicht")
	if formatiert and not al.begins_with("-status"):
		return "FEHLER: Auf Volume D: ist die Laufwerkverschlüsselung nicht aktiviert."
	if al.begins_with("-status"):
		var nur_d := "d:" in al
		if gesperrt and not befund_status:
			befund_status = true
			log_event("manage-bde -status: D: gesperrt, automatische Entsperrung deaktiviert")
		return _status_text(nur_d)
	if al.begins_with("-protectors -get") or al.begins_with("-protectors -get"):
		if not "d:" in al:
			return "\nVolume C: [System]\nAlle Schlüsselschutzvorrichtungen\n\n    TPM:\n      ID: {3F0C21B8-...}\n    Numerisches Kennwort:\n      ID: {E4D90A62-1B3C-4E5F-9A07-C2B81D6F4E30}"
		if not befund_id:
			befund_id = true
			log_event("manage-bde -protectors -get D:: ID %s" % ID_D.substr(0, 8))
		return "\nVolume D: [Messarchiv]\nAlle Schlüsselschutzvorrichtungen\n\n    Numerisches Kennwort:\n      ID: {%s}%s" % [ID_D, "\n\n    Externer Schlüssel (für automatische Entsperrung):\n      ID: {B5E3A190-...}" if auto else ""]
	if al.begins_with("-unlock"):
		if not "d:" in al:
			return "FEHLER: Volume angeben. Beispiel: manage-bde -unlock D: -RecoveryPassword <Schlüssel>"
		if not gesperrt:
			return "Das Volume D: ist bereits entsperrt."
		if KEY_D in al:
			gesperrt = false
			log_event("manage-bde -unlock D: mit Wiederherstellungsschlüssel")
			return "\nDas Volume D: wurde mit dem angegebenen Kennwort erfolgreich entsperrt."
		falsch += 1
		if KEY_ALT in al:
			log_event("Schlüssel des alten C: probiert – falsch")
		return "FEHLER: Das angegebene Kennwort ist falsch. (Schlüssel-ID des Laufwerks: %s)" % ID_D.substr(0, 8)
	if al.begins_with("-autounlock"):
		if not "d:" in al:
			return "FEHLER: Volume angeben. Beispiel: manage-bde -autounlock -enable D:"
		if gesperrt:
			return "FEHLER: Das Volume D: ist gesperrt. Erst entsperren."
		if "-enable" in al:
			auto = true
			log_event("manage-bde -autounlock -enable D:")
			return "\nSchlüsselschutzvorrichtung hinzugefügt:\n    Externer Schlüssel (für automatische Entsperrung):\n      ID: {B5E3A190-...}\nDie automatische Entsperrung ist für Volume D: aktiviert."
		if "-disable" in al:
			auto = false
			return "\nDie automatische Entsperrung ist für Volume D: deaktiviert."
	if al.begins_with("-off"):
		if gesperrt:
			return "FEHLER: Das Volume D: ist gesperrt. Erst entsperren."
		if not aus and "d:" in al:
			aus = true
			malus.append([-10, "Verschlüsselung von D: abgeschaltet: Kunden-Messdaten liegen unverschlüsselt auf der Platte."])
			log_event("manage-bde -off D: (Falle)")
		return "\nDie Entschlüsselung wird ausgeführt.\nGeben Sie \"manage-bde -status\" ein, um den Status zu überprüfen."
	return "Syntax: manage-bde -status [D:] · -protectors -get D: · -unlock D: -RecoveryPassword <Schlüssel> · -autounlock -enable D:"


func on_os_started() -> void:
	super()
	if formatiert:
		return
	if aus or auto:
		gesperrt = false
		if auto:
			neustart_nach_auto = true
	else:
		if not gesperrt:
			log_event("Neustart: D: ohne automatische Entsperrung wieder gesperrt")
		gesperrt = true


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
	return "Meister informieren (Schlüssel im Safe, automatische Entsperrung)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Gut, dass die Ausdrucke da waren. Ich schreib Jonas auf die Checkliste: nach jeder Neuinstallation D: wieder automatisch entsperren lassen."
	log_event("Meister informiert (Schlüssel, automatische Entsperrung)")
	talk_customer()


func _behoben() -> bool:
	return not gesperrt and auto and not aus and not formatiert


func _ursache_bekannt() -> bool:
	return befund_status and befund_id and safe_gelesen and asked.has("seit")


func admin_ziel() -> String:
	if not befund_status:
		return "Werkstatt-PC, cmd: manage-bde -status D:"
	if not befund_id:
		return "cmd: manage-bde -protectors -get D: (Schlüssel-ID)"
	if gesperrt and not safe_gelesen:
		return "Stehpult: Kennwort-Safe, Ausdruck mit derselben ID suchen"
	if gesperrt:
		return "cmd: manage-bde -unlock D: -RecoveryPassword <Schlüssel>"
	if not auto:
		return "cmd: manage-bde -autounlock -enable D:"
	if not test_ok:
		return "Neu starten und dir D: prüfen."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if gesperrt:
		return "Der richtige Wiederherstellungsschlüssel hat dieselbe Schlüssel-ID wie das Laufwerk – manage-bde -protectors -get D: zeigt sie."
	return "Damit D: nach jedem Start offen ist, braucht die neue Installation die automatische Entsperrung. Verschlüsselung nicht abschalten."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"format":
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
	var bronze: bool = not gesperrt and not formatiert
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and falsch == 0 and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Messarchiv auf D: wieder zugänglich"],
		[_behoben(), "Automatische Entsperrung aktiv, Verschlüsselung bleibt"],
		[test_ok, "Funktionstest: nach Neustart D: ohne Eingabe offen"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false) and falsch == 0, "Sonderleistung: Schlüssel über die ID zugeordnet, kein Fehlversuch"],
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
	var s := "Fragen: was ist mit D: (Schloss), seit wann (Neuinstallation von C:), Schlüssel (Ausdrucke im Safe). Nicht formatieren. "
	s += "cmd: dir D: (gesperrt), manage-bde -status D:, manage-bde -protectors -get D: – ID 7A3F0D12. Im Kennwort-Safe den Ausdruck mit dieser ID nehmen (nicht den des alten C:). "
	s += "manage-bde -unlock D: -RecoveryPassword …, manage-bde -autounlock -enable D:, neu starten, dir D:. Verschlüsselung nicht abschalten. Ticket, Meister informieren."
	return s
