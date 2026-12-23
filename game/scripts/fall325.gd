class_name Fall325
extends FallAdmin
## Auftrag 3.25: „Firmware-Update am verschlüsselten Werkstatt-PC“ – interner Auftrag: Kronwerk meldet eine
## Sicherheitslücke in der UEFI-Firmware 1.12, der Werkstatt-PC auf Werkbank 2 soll Firmware 1.30 bekommen. Das
## Systemlaufwerk ist mit der Laufwerkverschlüsselung (TPM) geschützt: Ändert sich die Firmware, misst das TPM andere
## Werte und der PC verlangt beim nächsten Start den 48-stelligen Wiederherstellungsschlüssel. Methode:
## `manage-bde -status C:` (Schutz aktiviert), Version lesen (`kronflash`), Schutz für einen Neustart aussetzen
## (`manage-bde -protectors -disable C: -RebootCount 1`, ohne Angabe ebenfalls ein Neustart), `kronflash /update`,
## nach dem Neustart `manage-bde -status C:` (Schutz wieder aktiviert) und Version prüfen. Fallen: Verschlüsselung
## ganz abschalten (`manage-bde -off C:`), dauerhaft aussetzen (`-RebootCount 0` ohne `-enable`), ohne Aussetzen
## flashen (Wiederherstellungsschlüssel nötig). Quelle: Microsoft Learn „manage-bde protectors“. Fehlerbild:
## os-firmware-verschluesselung. Koordinaten: Werkstatt-PC auf Werkbank 2.

const ALT := "1.12"
const NEU := "1.30"
const SCHLUESSEL_ID := "6E2A1F09-4C7D-4B1A-9E3F-2D5C8A7B1E04"

const FRAGEN_325 := [
	{"id": "was", "frage": "Was genau soll gemacht werden?",
		"antwort": "Kronwerk hat eine Warnung geschickt: Firmware 1.12 hat eine Sicherheitslücke, 1.30 behebt sie. Das Update liegt schon auf dem PC.",
		"notiz": "UEFI-Firmware 1.12 auf 1.30, Updater kronflash liegt auf dem PC."},
	{"id": "verschl", "frage": "Ist die Festplatte im Werkstatt-PC verschlüsselt?",
		"antwort": "Ja, seit dem Datenschutz-Audit sind alle PCs verschlüsselt. Den Wiederherstellungsschlüssel hab ich im Kennwort-Safe.",
		"notiz": "Laufwerkverschlüsselung mit TPM aktiv – vor dem Firmware-Update Schutz aussetzen."},
	{"id": "wann", "frage": "Darf der PC dafür kurz neu starten?",
		"antwort": "Ja, jetzt in der Mittagspause passt das.",
		"notiz": "Neustart jetzt möglich."},
	# Fangfrage
	{"id": "aus", "falle": true, "frage": "Ich schalte die Verschlüsselung für das Update einfach ganz ab.",
		"antwort": "Ganz ab? Das Audit hat doch extra verlangt, dass alles verschlüsselt ist. Und das Entschlüsseln dauert ewig, oder?",
		"notiz": "Falle: Entschlüsseln ist unnötig – Aussetzen für einen Neustart reicht."},
]

const ZEILEN_325 := [
	{"id": "fa", "text": "Auftrag: UEFI-Firmware Werkstatt-PC WB2 von 1.12 auf 1.30 (Sicherheitslücke)"},
	{"id": "befund", "text": "Befund: manage-bde -status C: – vollständig verschlüsselt, Schutz aktiviert (TPM); Firmware 1.12"},
	{"id": "off", "text": "Laufwerkverschlüsselung für das Update abgeschaltet (manage-bde -off)"},
	{"id": "inst", "text": "Schutz für einen Neustart ausgesetzt (manage-bde -protectors -disable C: -RebootCount 1), Firmware 1.30 installiert"},
	{"id": "test1", "text": "Test nach dem Neustart: Firmware 1.30, manage-bde -status – Schutz wieder aktiviert"},
	{"id": "kunde", "text": "Meister informiert: vor Firmware-Updates immer den Schutz aussetzen"},
]

var firmware := ALT
var schutz := true            ## Schlüsselschutzvorrichtungen aktiv
var rc := 0                   ## verbleibende Neustarts bei ausgesetztem Schutz (-1 = unbegrenzt)
var entschluesselt := false
var update_offen := false
var wiederherstellung := false   ## Wiederherstellungsschlüssel musste eingegeben werden
var befund_status := false
var befund_version := false
var test_ok := false


func _init() -> void:
	last_line = "Moin! Kronwerk hat ein Firmware-Update für den Werkstatt-PC rausgegeben, Sicherheitslücke. Spielst du das bitte ein?"


func auftrag_id() -> String:
	return "3.25"


func titel() -> String:
	return "Auftrag 3.25: „Firmware-Update am verschlüsselten Werkstatt-PC“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_325


func ticket_zeilen() -> Array:
	return ZEILEN_325


func ticket_nr() -> String:
	return "#20261223-325"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder kümmert sich um die Werkstatt-PCs und den Kennwort-Safe.", "farbe": Color(0.25, 0.35, 0.3)}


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



func _status_text() -> String:
	var konv := "Entschlüsselung wird durchgeführt" if entschluesselt else "Vollständig verschlüsselt"
	var proz := "87,4 %" if entschluesselt else "100,0 %"
	var st := "Der Schutz ist aktiviert."
	if entschluesselt:
		st = "Der Schutz ist deaktiviert."
	elif not schutz:
		st = "Der Schutz ist deaktiviert. (%s)" % ("unbegrenzt ausgesetzt" if rc < 0 else "%d Neustart(s) verbleibend" % rc)
	return "\nFenster-Laufwerkverschlüsselung: Konfigurationstool\n\nVolume \"C:\" [System]\n[Betriebssystemvolume]\n\n    Größe:                        475,83 GB\n    Konvertierungsstatus:         %s\n    Verschlüsselt (Prozent):      %s\n    Verschlüsselungsmethode:      XTS-AES 128\n    Schutzstatus:                 %s\n    Sperrungsstatus:              Entsperrt\n    Schlüsselschutzvorrichtungen:\n        TPM\n        Numerisches Kennwort" % [konv, proz, st]


func _rc_aus(al: String) -> int:
	for key in ["-rebootcount", "-rc"]:
		var i := al.find(key + " ")
		if i >= 0:
			var w := al.substr(i + key.length()).strip_edges().get_slice(" ", 0)
			if w.is_valid_int():
				return int(w)
			return -99
	return 1


## manage-bde und das Firmware-Werkzeug kronflash über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower()
	if p == "manage-bde":
		Game.add_time(5, "sicht")
		if al.begins_with("-status"):
			if not befund_status and schutz and firmware == ALT:
				befund_status = true
				log_event("manage-bde -status: Schutz aktiviert")
			elif firmware == NEU and schutz and not entschluesselt and not test_ok:
				test_ok = true
				log_event("Test: manage-bde -status nach dem Update – Schutz aktiviert")
			return _status_text()
		if al.begins_with("-protectors -disable"):
			if not "c:" in al:
				return "FEHLER: Es wurde kein Volume angegeben. Beispiel: manage-bde -protectors -disable C: -RebootCount 1"
			var n := _rc_aus(al)
			if n < 0 or n > 15:
				return "FEHLER: Der Wert für -RebootCount muss zwischen 0 und 15 liegen."
			schutz = false
			rc = -1 if n == 0 else n
			log_event("Schutz ausgesetzt (%s)" % ("unbegrenzt" if rc < 0 else "%d Neustart(s)" % rc))
			return "\nDie Schlüsselschutzvorrichtungen für Volume \"C:\" sind deaktiviert." + ("" if rc < 0 else "\nDer Schutz wird nach %d Neustart(s) automatisch fortgesetzt." % rc)
		if al.begins_with("-protectors -enable"):
			if entschluesselt:
				return "FEHLER: Das Volume wird entschlüsselt. Es sind keine Schlüsselschutzvorrichtungen aktiv."
			schutz = true
			rc = 0
			log_event("Schutz fortgesetzt (manage-bde -protectors -enable)")
			return "\nDie Schlüsselschutzvorrichtungen für Volume \"C:\" sind aktiviert."
		if al.begins_with("-off"):
			if not entschluesselt:
				entschluesselt = true
				schutz = false
				malus.append([-15, "Verschlüsselung abgeschaltet: Das Laufwerk wird entschlüsselt, die Audit-Auflage ist verletzt."])
				log_event("manage-bde -off C: – Entschlüsselung gestartet")
			return "\nDie Entschlüsselung wird ausgeführt.\nGeben Sie \"manage-bde -status\" ein, um den Status zu überprüfen."
		return "Syntax: manage-bde -status C:   ·   manage-bde -protectors -disable C: [-RebootCount 0-15]   ·   manage-bde -protectors -enable C:"
	if p == "kronflash":
		Game.add_time(10)
		if al.strip_edges() == "" or al.begins_with("/info"):
			if firmware == ALT and not befund_version:
				befund_version = true
				log_event("kronflash: Firmware %s, verfügbar %s" % [ALT, NEU])
			return "\nKronwerk Firmware-Update 3.2\n\nMainboard: Kronwerk B650-W\nInstallierte Firmware: %s\nVerfügbares Update:    %s (Sicherheitsupdate)\n\nkronflash /update   Update installieren (Neustart)" % [firmware, NEU if firmware == ALT else "keins"]
		if al.begins_with("/update"):
			if firmware == NEU:
				return "Die Firmware ist bereits auf dem neuesten Stand (%s)." % NEU
			update_offen = true
			log_event("kronflash /update: Firmware %s vorbereitet, Neustart" % NEU)
			if Game.hud and Game.hud.bildschirm:
				Game.hud.bildschirm.os.call_deferred("ausfuehren", "shutdown /r /t 0")
			return "\nFirmware %s wird vorbereitet ...\nDer PC startet jetzt neu und aktualisiert die Firmware. Nicht ausschalten!" % NEU
		return "Syntax: kronflash [/info | /update]"
	return null


func on_os_started() -> void:
	super()
	var neu_geflasht := false
	if update_offen:
		update_offen = false
		firmware = NEU
		neu_geflasht = true
		Game.add_time(120)
		log_event("Firmware %s installiert" % NEU)
		if schutz and not entschluesselt:
			wiederherstellung = true
			malus.append([-10, "Ohne Aussetzen geflasht: Der PC verlangte beim Start den Wiederherstellungsschlüssel."])
			log_event("Start: Wiederherstellungsschlüssel verlangt (TPM-Messung geändert)")
			if Game.hud:
				Game.hud.show_dialog("Wiederherstellung der Laufwerkverschlüsselung",
					"Geben Sie den Wiederherstellungsschlüssel für dieses Laufwerk ein.\n\nSchlüssel-ID: %s\n\n(Die Firmware hat sich geändert, das TPM gibt den Schlüssel nicht frei.)" % SCHLUESSEL_ID.substr(0, 8),
					[["48-stelligen Schlüssel aus dem Kennwort-Safe abtippen", func(): schluessel_eingeben()]], "", "Startbildschirm")
	if not schutz and not entschluesselt and rc > 0 and not (neu_geflasht and wiederherstellung):
		rc -= 1
		if rc == 0:
			schutz = true
			log_event("Neustart: Schutz automatisch fortgesetzt")


func schluessel_eingeben() -> void:
	Game.add_time(180)
	log_event("Wiederherstellungsschlüssel eingegeben")
	if Game.hud:
		Game.hud.close_dialog()


func _behoben() -> bool:
	return firmware == NEU


func _ursache_bekannt() -> bool:
	return befund_status and befund_version


func informieren_text() -> String:
	return "Meister informieren (vor Firmware-Updates Schutz aussetzen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Aussetzen für einen Neustart, gut. Das schreib ich mir für die anderen PCs auf."
	log_event("Meister informiert (Schutz vor Firmware-Updates aussetzen)")
	talk_customer()


func admin_ziel() -> String:
	if not befund_status and firmware == ALT:
		return "cmd: manage-bde -status C: – ist das Laufwerk verschlüsselt?"
	if firmware == ALT and schutz:
		return "Schutz für einen Neustart aussetzen: manage-bde -protectors -disable C: -RebootCount 1"
	if firmware == ALT:
		return "Firmware installieren: kronflash /update"
	if not schutz and not entschluesselt:
		return "Schutz ist noch ausgesetzt: manage-bde -protectors -enable C:"
	if not test_ok:
		return "Prüfen: kronflash und manage-bde -status C:"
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
	if firmware == ALT:
		return "Das TPM gibt den Schlüssel nur frei, wenn die Firmware gleich bleibt. Vor dem Update den Schutz für einen Neustart aussetzen – nicht entschlüsseln."
	return "Nach dem Neustart: Ist der Schutz wieder aktiviert? Version 1.30?"


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"off":
			return entschluesselt
		"inst":
			return firmware == NEU and not wiederherstellung and not entschluesselt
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
	var bronze: bool = _behoben()
	var sauber: bool = bronze and schutz and not entschluesselt and not wiederherstellung
	var silver: bool = sauber and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Firmware 1.30 installiert"],
		[sauber, "Schutz nur ausgesetzt, ohne Wiederherstellungsschlüssel, danach wieder aktiv"],
		[test_ok, "Funktionstest: Schutzstatus nach dem Neustart geprüft"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Update und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Verschlüsselung und Version vorher belegt"],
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
	var s := "Fragen: was soll gemacht werden (Firmware 1.30), ist das Laufwerk verschlüsselt (ja, TPM), darf er neu starten (ja). Nicht entschlüsseln. "
	s += "cmd: manage-bde -status C: (Schutz aktiviert), kronflash (1.12). manage-bde -protectors -disable C: -RebootCount 1, kronflash /update – Neustart ohne Schlüsselabfrage. "
	s += "Danach kronflash (1.30) und manage-bde -status C: (Schutz wieder aktiviert). Ticket, Meister informieren."
	return s
