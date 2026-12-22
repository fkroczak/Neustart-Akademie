class_name Fall24
extends Fall13
## Auftrag 2.4: „Nach BIOS-Update startet nichts“ – das Update aus Fenster OS wurde abgebrochen, die
## UEFI-Firmware ist unvollständig: Lüfter laufen, kein Signalton, kein Bild, Debug-LED CPU an.
## Methode: Fehlerbild und Vorgeschichte aufnehmen, Board genau bestimmen (Typenschild/Rechnung),
## am Werkstatt-PC die passende BIOS-Datei laden, mit dem BIOS-Renamer in VALTOR.ROM umbenennen,
## USB-BIOS-Flashback am weiß markierten Port (PC aus, Netzteil an). Danach Version im UEFI prüfen und
## die Einstellungen der Kundschaft (XMP) wiederherstellen.
## Fehlerkatalog: bios-update-abgebrochen. Keine Koordinaten; das Gerät baut GamingPC.

const FRAGEN_24 := [
	{"id": "was", "frage": "Was passiert, wenn Sie den PC einschalten?",
		"antwort": "Die Lüfter drehen, alles leuchtet bunt – aber der Bildschirm bleibt schwarz. Piepen tut er auch nicht.",
		"notiz": "Lüfter an, kein Bild, kein Signalton: Die Firmware startet nicht. Debug-LEDs ansehen."},
	{"id": "update", "frage": "Was haben Sie vorher gemacht?",
		"antwort": "Ein BIOS-Update mit dem Valtor-Tool unter Fenster OS. Bei 60 % hing der Balken ewig, da habe ich ausgeschaltet.",
		"notiz": "Update abgebrochen: Firmware unvollständig. Lösung ohne CPU und Bild: USB-BIOS-Flashback."},
	{"id": "board", "frage": "Welches Mainboard ist verbaut?",
		"antwort": "Laut Rechnung ein Valtor B650 Pro. Das kleinere M-Modell hatte ich mir nur angeschaut.",
		"notiz": "Board: Valtor B650 Pro (nicht B650M Pro). Die BIOS-Datei muss exakt zum Board passen."},
	{"id": "xmp", "frage": "War im BIOS etwas Besonderes eingestellt?",
		"antwort": "Der Händler hat das Speicherprofil XMP eingeschaltet, damit der RAM schneller läuft.",
		"notiz": "Nach dem Flashback stehen die Einstellungen auf Werkszustand: XMP wieder einschalten."},
	{"id": "board_tausch", "falle": true, "frage": "Soll ich gleich das Mainboard tauschen?",
		"antwort": "Ein neues Mainboard? Das ist doch erst ein Jahr alt …",
		"notiz": "Falle: Das Board ist nicht defekt, nur die Firmware. Flashback reicht."},
]

const ZEILEN_24 := [
	{"id": "fa", "text": "Fehleraufnahme: nach abgebrochenem BIOS-Update kein Start (Kundenangabe)"},
	{"id": "nach", "text": "Fehlerbild nachgestellt: Lüfter an, kein Bild, kein Signalton, Debug-LED CPU leuchtet"},
	{"id": "board", "text": "BIOS-Datei passend zum Board geladen: Valtor B650 Pro, Version 1.50"},
	{"id": "flash", "text": "Firmware per USB-BIOS-Flashback neu geschrieben (VALTOR.ROM)"},
	{"id": "cmos", "text": "CMOS-Reset hat das Problem behoben"},
	{"id": "cpu", "text": "Prozessor als Ursache getauscht"},
	{"id": "version", "text": "UEFI-Setup geprüft: BIOS-Version 1.50"},
	{"id": "xmp", "text": "Speicherprofil XMP wieder aktiviert und gespeichert"},
	{"id": "test1", "text": "Funktionstest: OS-Start, ordnungsgemäß heruntergefahren"},
	{"id": "kunde", "text": "Kunde informiert: Update nie abbrechen, Firmware wiederhergestellt"},
]

var bios_stick: Dictionary = {}    ## Inhalt des USB-Sticks: {board, version, name}
var kein_post_gesehen := false
var falsches_board := false        ## Datei für das falsche Board geladen
var version_geprueft := false      ## UEFI-Setup nach dem Flashback geöffnet


func _init() -> void:
	last_line = "Guten Tag. Ich habe ein BIOS-Update gemacht, seitdem startet mein PC nicht mehr. Bildschirm bleibt schwarz."


func auftrag_id() -> String:
	return "2.4"


func titel() -> String:
	return "Auftrag 2.4: „Nach BIOS-Update startet nichts“"


func richtzeit() -> float:
	return 2700.0


func fragen() -> Array:
	return FRAGEN_24


func ticket_zeilen() -> Array:
	return ZEILEN_24


func ticket_nr() -> String:
	return "#20261222-04"


func kunde() -> Dictionary:
	return {"name": "Herr Becker", "kuerzel": "TB", "rolle": "Privatkunde · Gaming-PC",
		"info": "Herr Becker, Privatkunde. Sein PC startet nach einem BIOS-Update nicht mehr.", "farbe": Color(0.35, 0.4, 0.6)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "becker"
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	var g := pc as GamingPC
	g.set_eps(true)
	g.flashback.bios_defekt = true
	g.bios_seite = "main"
	g.kein_post.connect(func():
		if not kein_post_gesehen:
			kein_post_gesehen = true
			log_event("Kein POST: Lüfter an, kein Bild, kein Signalton, Debug-LED CPU"))
	g.bios_geoeffnet.connect(func():
		if not g.flashback.bios_defekt and not version_geprueft:
			version_geprueft = true
			log_event("UEFI-Setup: BIOS-Version %s geprüft" % g.flashback.version))


# ---------------------------------------------------------------- Werkstatt-PC: BIOS-Datei laden

func werkstatt_pc_optionen() -> Array:
	return [["Herstellerseite Valtor: BIOS-Downloads", support_seite]]


func support_seite() -> void:
	var t := "Valtor Support · Mainboards · BIOS\n\n"
	t += "Valtor B650 Pro – BIOS 1.50 (12.11.2026): Speicherkompatibilität verbessert.\n"
	t += "Valtor B650M Pro – BIOS 1.50 (12.11.2026): für das Micro-ATX-Modell.\n\n"
	t += "USB-BIOS-Flashback: Datei mit dem BIOS-Renamer in VALTOR.ROM umbenennen und ins Hauptverzeichnis eines FAT32-Sticks kopieren.\n\n"
	t += "Stick: %s" % ("keiner eingesteckt (USB-Stick aus der Schublade „Peripherie“)" if not werkzeug.has("USB-Stick 16 GB") else ("leer" if bios_stick.is_empty() else "%s (Valtor %s, Version %s)" % [bios_stick["name"], bios_stick["board"], bios_stick["version"]]))
	var opts: Array = [
		["B650 Pro – BIOS 1.50 auf den Stick", func(): bios_laden("B650 Pro")],
		["B650M Pro – BIOS 1.50 auf den Stick", func(): bios_laden("B650M Pro")],
		["BIOS-Renamer ausführen", renamer],
		["Schließen", func(): Game.hud.close_dialog()],
	]
	Game.hud.show_dialog("Werkstatt-PC · Valtor Support", t, opts, "", "Herstellerseite")


func bios_laden(board: String) -> void:
	if not werkzeug.has("USB-Stick 16 GB"):
		Game.msg("Erst einen USB-Stick nehmen – Schublade „Peripherie“.")
		return
	bios_stick = {"board": board, "version": "1.50", "name": "%s-1.50.CAP" % board.replace(" ", "").to_upper()}
	falsches_board = falsches_board or board != BiosFlashback.BOARD
	add_time(90)
	log_event("BIOS-Datei geladen: Valtor %s, Version 1.50" % board)
	Game.msg("BIOS 1.50 für Valtor %s heruntergeladen und auf den Stick kopiert (%s)." % [board, bios_stick["name"]])
	if Game.hud.dialog_panel.visible:
		support_seite()


func renamer() -> void:
	if bios_stick.is_empty():
		Game.msg("Auf dem Stick liegt noch keine BIOS-Datei.")
		return
	bios_stick["name"] = BiosFlashback.DATEINAME
	add_time(20)
	log_event("BIOS-Renamer: Datei in %s umbenannt" % BiosFlashback.DATEINAME)
	Game.msg("BIOS-Renamer: Datei heißt jetzt %s." % BiosFlashback.DATEINAME)
	if Game.hud.dialog_panel.visible:
		support_seite()


# ---------------------------------------------------------------- Ablauf

func _behoben() -> bool:
	return not (Game.pc as GamingPC).flashback.bios_defekt


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _behoben()


func _objective() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var fb := pc.flashback
	if fb.bios_defekt:
		if fb.laeuft:
			return "Flashback läuft – LED blinkt. Warten (Zeitraffer [Z]), nicht ausschalten."
		if not kein_post_gesehen:
			return "Schließe den PC an und prüfe das Fehlerbild."
		if bios_stick.get("name", "") != BiosFlashback.DATEINAME:
			return "Passende BIOS-Datei am Werkstatt-PC laden und für Flashback umbenennen."
		return "BIOS-Stick in den Flashback-Port, PC aus, Netzteil an, Flashback-Taste 3 s halten."
	if not version_geprueft:
		return "Firmware geschrieben. PC starten und im UEFI-Setup ([F2]) die Version prüfen."
	if not pc.cmos.xmp:
		return "Einstellungen wiederherstellen: XMP im UEFI-Setup einschalten, [F10] speichern."
	return "Teste das Gerät, dokumentiere im Ticket [N] und übergib es dem Kunden."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var fb := pc.flashback
	if fb.bios_defekt and not fb.laeuft:
		if bios_stick.is_empty():
			return "USB-Stick aus „Peripherie“, dann am Werkstatt-PC (Stehpult) die BIOS-Datei für genau dieses Board laden – Typenschild auf dem Mainboard."
		if bios_stick["board"] != BiosFlashback.BOARD:
			return "Die Datei passt nicht: Auf dem Mainboard steht B650 PRO, nicht B650M."
		if bios_stick["name"] != BiosFlashback.DATEINAME:
			return "Flashback liest nur VALTOR.ROM – am Werkstatt-PC den BIOS-Renamer ausführen."
		if fb.stick_port != fb.port:
			return "Hinten an der I/O-Blende: der weiß umrandete USB-Port ist der Flashback-Port."
		return "PC aus (4 s Power), Netzteil an. Flashback-Taste unter der I/O-Blende 3 s halten."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Also nie wieder mittendrin ausschalten. Gut, dass das Board nicht hin ist – danke!"
	log_event("Kunde informiert")
	talk_customer()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var pc: GamingPC = Game.pc
	match id:
		"fa":
			return true
		"nach":
			return kein_post_gesehen
		"board":
			return bios_stick.get("board", "") == BiosFlashback.BOARD and _behoben()
		"flash":
			return _behoben()
		"version":
			return version_geprueft
		"xmp":
			return pc.cmos.xmp and _behoben()
		"test1":
			return good >= 1
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var pc: GamingPC = Game.pc
	var good := 0
	for cy in cycles:
		if cy.get("nach_reparatur", false) and cy["with_image"] and cy["clean"]:
			good += 1
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var zu: bool = not pc.side_open
	var doc_core: bool = doc.get("fa", false) and doc.get("flash", false)
	var doc_ok: bool = false_claims.is_empty() and doc_core
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and good >= 1 and zu and version_geprueft and doc.get("version", false) and doc_ok and doc.get("test1", false)
	var sonder: bool = kein_post_gesehen and doc.get("nach", false) and not falsches_board and doc.get("board", false)
	var xmp: bool = pc.cmos.xmp and doc.get("xmp", false)
	var sicher: bool = strom_ok and esd_ok
	var gold: bool = silver and sonder and xmp and sicher and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: Firmware per Flashback wiederhergestellt"],
		[version_geprueft and doc.get("version", false), "Nachweis: BIOS-Version im UEFI geprüft, dokumentiert"],
		[good >= 1, "OS-Start nach der Reparatur, ordnungsgemäß heruntergefahren"],
		[zu, "Gehäuse verschlossen"],
		[doc_core, "Ticket: Fehleraufnahme und Flashback dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[sonder, "Sonderleistung: Fehlerbild belegt, Datei gleich fürs richtige Board, dokumentiert"],
		[xmp, "Einstellungen wiederhergestellt: XMP aktiv, dokumentiert"],
		[sicher, "Sicher gearbeitet (kein Eingriff unter Spannung)"],
		[informed, "Kunde informiert"],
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
	var s := "Fragen stellen: Lüfter an, kein Bild, kein Piepen; Update abgebrochen; Board laut Rechnung Valtor B650 Pro; XMP war aktiv. Kein Mainboard anbieten. "
	s += "Anschließen und einschalten: kein POST, Debug-LED CPU. 4 s Power halten. Typenschild im Gehäuse lesen: VALTOR B650 PRO. "
	s += "USB-Stick aus „Peripherie“, am Werkstatt-PC: BIOS 1.50 für B650 Pro laden (nicht B650M), BIOS-Renamer (VALTOR.ROM). "
	s += "Stick in den weiß umrandeten Flashback-Port, PC aus, Netzteil an, Flashback-Taste 3 s halten, warten bis die LED aus ist. "
	s += "Stick ab, starten, [F2]: Version 1.50 prüfen, XMP einschalten, [F10]. OS starten, herunterfahren, Ticket, Kunden informieren."
	return s
