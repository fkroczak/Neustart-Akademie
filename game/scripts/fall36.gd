class_name Fall36
extends Fall13
## Auftrag 3.6: „Startet nur noch in die Reparatur“ – beim Update fiel der Strom aus, die Startkonfiguration
## (BCD) auf der EFI-Partition ist beschädigt. Nach dem POST meldet der Boot Manager „Ihr PC muss repariert
## werden“, Fehlercode 0xc000000f. Die Wiederherstellung auf der Platte ist ohne BCD nicht erreichbar:
## Setup-Stick ([F12]) > Fenster OS Setup > Computerreparaturoptionen > Problembehandlung > Erweiterte Optionen >
## Eingabeaufforderung. Starthilfe hilft hier nicht, bootrec /rebuildbcd findet auf UEFI keine Installation.
## Lösung: diskpart (list vol, sel vol 2, assign letter=S), bcdboot C:\Windows /s S: /f UEFI.
## Keine Neuinstallation – die Daten sind unversehrt. Fehlerkatalog: os-bcd-defekt. Keine Koordinaten.

const FRAGEN_36 := [
	{"id": "was", "frage": "Was sehen Sie, wenn Sie den PC einschalten?",
		"antwort": "Nach dem Logo kommt ein blauer Bildschirm: „Ihr PC muss repariert werden“. Neustarten hilft nicht.",
		"notiz": "Fenster startet gar nicht erst – der Fehler liegt vor dem Laden des Systems (Bootloader, Startkonfiguration)."},
	{"id": "seit", "frage": "Was ist vorher passiert?",
		"antwort": "Gestern Abend hat er ein Update gemacht, und mittendrin ist bei uns im Haus der Strom ausgefallen.",
		"notiz": "Stromausfall beim Update: Startdateien oder Startkonfiguration können beschädigt sein."},
	{"id": "code", "frage": "Steht ein Fehlercode auf dem Bildschirm?",
		"antwort": "0xc000000f. Und irgendwas mit BCD.",
		"notiz": "0xc000000f mit Datei BCD: Startkonfigurationsdaten fehlen oder sind beschädigt. Mit bcdboot neu erstellen."},
	{"id": "daten", "frage": "Sind wichtige Daten auf dem PC?",
		"antwort": "Meine Bachelorarbeit! Ich habe zwar einen Stick, aber der Stand ist zwei Wochen alt.",
		"notiz": "Daten auf C: sind wahrscheinlich unversehrt. Nichts neu installieren oder formatieren."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich installiere Fenster OS einfach neu, das geht am schnellsten – okay?",
		"antwort": "Neu installieren? Und meine Bachelorarbeit?!",
		"notiz": "Falle: Eine Neuinstallation ist unnötig und gefährdet Daten. Nur die Startdateien sind kaputt."},
]

const ZEILEN_36 := [
	{"id": "fa", "text": "Fehleraufnahme: „Ihr PC muss repariert werden“, Fehlercode 0xc000000f, Datei \\EFI\\Fenster\\Boot\\BCD (nach Stromausfall beim Update)"},
	{"id": "neu", "text": "Fenster OS neu installiert"},
	{"id": "ssd", "text": "SSD defekt – getauscht"},
	{"id": "befund", "text": "Computerreparaturoptionen vom Setup-Stick: Volumes mit diskpart geprüft (C: System, EFI-Partition FAT32 100 MB)"},
	{"id": "rebuild", "text": "bootrec /rebuildbcd hat den Fehler behoben"},
	{"id": "inst", "text": "Instandsetzung: EFI-Partition als S: eingebunden, Startdateien mit bcdboot C:\\Windows /s S: /f UEFI neu erstellt"},
	{"id": "test1", "text": "Funktionstest: zwei Kaltstarts ohne Stick bis zum Desktop, Daten auf C: vorhanden, heruntergefahren"},
	{"id": "kunde", "text": "Kundin informiert: Updates nicht unterbrechen, Datensicherung auf aktuellen Stand bringen"},
]

var fehlercode_gesehen := false
var stick_reparatur := false
var rebuild_versucht := false


func _init() -> void:
	last_line = "Hallo! Mein PC sagt nur noch „Ihr PC muss repariert werden“. Ich brauche ihn dringend für die Uni!"


func auftrag_id() -> String:
	return "3.6"


func titel() -> String:
	return "Auftrag 3.6: „Startet nur noch in die Reparatur“"


func richtzeit() -> float:
	return 2700.0


func fragen() -> Array:
	return FRAGEN_36


func ticket_zeilen() -> Array:
	return ZEILEN_36


func ticket_nr() -> String:
	return "#20261222-24"


func kunde() -> Dictionary:
	return {"name": "Frau Krause", "kuerzel": "JK", "rolle": "Privatkundin · Gaming-PC",
		"info": "Frau Krause, Studentin. Seit einem Stromausfall während eines Updates startet der PC nicht mehr.", "farbe": Color(0.25, 0.5, 0.55)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "krause"
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	(pc as GamingPC).speicher.bcd_defekt = true


func _behoben() -> bool:
	return not (Game.pc as GamingPC).speicher.bcd_defekt


## Hook aus der Eingabeaufforderung der Wiederherstellung.
func winre_befehl(b: String) -> void:
	if b.begins_with("bootrec /rebuildbcd"):
		rebuild_versucht = true


func _process(delta: float) -> void:
	super(delta)
	var pc = Game.pc
	if finished or not pc is GamingPC or pc.winre == null:
		return
	if pc.winre.seite == "bootfehler" and not fehlercode_gesehen:
		fehlercode_gesehen = true
	if pc.von_stick and not stick_reparatur:
		stick_reparatur = true


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _behoben()


func _objective() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not _behoben():
		if not fehlercode_gesehen:
			return "Schließe den PC an (Monitor an die Grafikkarte, Tastatur) und starte ihn. Welcher Fehlercode?"
		if pc.winre != null and pc.winre.seite == "cmd":
			return "Eingabeaufforderung: EFI-Partition mit diskpart einbinden, dann bcdboot."
		if pc.winre != null and pc.von_stick:
			return "Problembehandlung > Erweiterte Optionen > Eingabeaufforderung."
		return "Die Wiederherstellung auf der Platte startet nicht: Setup-Stick einstecken, [F12], Fenster OS Setup > Computerreparaturoptionen."
	if pc.boot_stick != null:
		return "Startdateien neu erstellt. Stick abziehen und normal starten."
	return "Zwei Kaltstarts bis zum Desktop, herunterfahren, dokumentieren [N], übergeben."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not _behoben():
		if pc.winre != null and pc.winre.seite == "cmd":
			var sp: Datentraeger = pc.speicher
			if sp.esp_buchstabe == "":
				return "diskpart > list vol > sel vol 2 (FAT32, 100 MB, System) > assign letter=S > exit."
			return "bcdboot C:\\Windows /s S: /f UEFI"
		if pc.winre != null and pc.winre.seite == "bootfehler":
			return "Ohne Startkonfiguration erreicht der PC seine Wiederherstellung nicht. Boot-Stick (Peripherie) einstecken und neu starten."
		if pc.boot_stick == null:
			return "Boot-Stick aus „Peripherie“ in eine freie USB-Buchse, starten, [F12] > USB-Stick > Fenster OS Setup."
		return "Im Setup [Ab] auf „Computerreparaturoptionen“, dann Problembehandlung > Erweiterte Optionen > Eingabeaufforderung."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Die Bachelorarbeit ist noch da! Ich mache heute noch eine neue Sicherung. Danke!"
	log_event("Kundin über Ursache informiert")
	talk_customer()


func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var pc: GamingPC = Game.pc
	match id:
		"fa":
			return true
		"befund":
			return pc.speicher.volumes_gelistet and stick_reparatur
		"inst":
			return _behoben()
		"test1":
			return good >= 2 and pc.boot_stick == null
		"kunde":
			return informed
	return false


func _gute_zyklen() -> int:
	var good := 0
	for c in cycles:
		if c.get("nach_reparatur", false) and c["with_image"] and c["clean"]:
			good += 1
	return good


func evaluate() -> Dictionary:
	var pc: GamingPC = Game.pc
	var good := _gute_zyklen()
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben() and good >= 1
	var silver: bool = bronze and good >= 2 and pc.boot_stick == null and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and fehlercode_gesehen and pc.speicher.volumes_gelistet and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: Startdateien neu erstellt, Fenster OS startet"],
		[good >= 2 and pc.boot_stick == null, "Zwei Kaltstarts ohne Stick bis zum Desktop"],
		[doc_core, "Ticket: Fehleraufnahme und Instandsetzung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[fehlercode_gesehen, "Sonderleistung: Fehlercode selbst gelesen"],
		[pc.speicher.volumes_gelistet and doc.get("befund", false), "Sonderleistung: Volumes mit diskpart geprüft und dokumentiert"],
		[informed, "Kundin informiert (Datensicherung)"],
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
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": good, "time": game_time}


func _idealer_weg() -> String:
	var s := "Fragen stellen: „Ihr PC muss repariert werden“ seit einem Stromausfall beim Update, Fehlercode 0xc000000f (BCD), wichtige Daten – nichts neu installieren. "
	s += "Anschließen und starten: Fehlercode lesen. Die Wiederherstellung auf der Platte ist ohne Startkonfiguration nicht erreichbar. "
	s += "Boot-Stick einstecken, [F12] > USB-Stick > Fenster OS Setup > Computerreparaturoptionen > Problembehandlung > Erweiterte Optionen > Eingabeaufforderung. "
	s += "diskpart: list vol, sel vol 2 (FAT32, 100 MB), assign letter=S, exit. Dann bcdboot C:\\Windows /s S: /f UEFI („Startdateien wurden erfolgreich erstellt“). "
	s += "bootrec /rebuildbcd findet auf UEFI-Systemen oft keine Installation, bootrec /fixboot meldet „Zugriff verweigert“. "
	s += "exit, PC ausschalten, Stick ab, zwei Kaltstarts bis zum Desktop. Ticket, Kundin informieren und zur Datensicherung raten."
	return s
