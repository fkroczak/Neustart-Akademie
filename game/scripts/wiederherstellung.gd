class_name Wiederherstellung
extends RefCounted
## Fenster-Wiederherstellungsumgebung (wie Windows RE) des Gaming-PC: startet nach zwei fehlgeschlagenen
## Starts von selbst („Automatische Reparatur“). Menüs wie unter Windows 10/11: Option auswählen >
## Problembehandlung > Erweiterte Optionen (Starthilfe, Eingabeaufforderung, Updates deinstallieren,
## UEFI-Firmwareeinstellungen, Systemwiederherstellung, Starteinstellungen). Starteinstellungen startet neu
## und bietet die Liste 1–9 an (4 = abgesicherter Modus, 5 = mit Netzwerktreibern, 6 = mit Eingabeaufforderung).
## Quelle: Microsoft, „Windows-Starteinstellungen“ und „Wiederherstellungsoptionen in Windows“.
## Textoberfläche auf dem Monitor über GamingPC.bios_text(); keine Koordinaten.

## Seite: [Titel, Erklärung, Einträge [Text, Aktion], übergeordnete Seite]
const SEITEN := {
	"auto": ["Automatische Reparatur", "Ihr PC wurde nicht richtig gestartet.\n„Neu starten“ startet den PC neu. „Erweiterte Optionen“ bietet weitere Reparaturmöglichkeiten.",
		[["Neu starten", "neustart"], ["Erweiterte Optionen", "optionen"]], ""],
	"optionen": ["Option auswählen", "",
		[["Fortsetzen – beenden und mit Fenster OS fortfahren", "neustart"], ["Problembehandlung – PC zurücksetzen oder erweiterte Optionen", "problem"], ["PC ausschalten", "aus"]], "auto"],
	"problem": ["Problembehandlung", "",
		[["Diesen PC zurücksetzen", "reset"], ["Erweiterte Optionen", "erweitert"]], "optionen"],
	"erweitert": ["Erweiterte Optionen", "",
		[["Starthilfe", "starthilfe"], ["Eingabeaufforderung", "cmd"], ["Updates deinstallieren", "updates"],
		["UEFI-Firmwareeinstellungen", "uefi"], ["Systemwiederherstellung", "restore"], ["Starteinstellungen", "starteinstellungen"],
		["Systemimage-Wiederherstellung", "image"]], "problem"],
	"image": ["Systemimage-Wiederherstellung", "Stellt den Computer aus einem Systemabbild wieder her (z. B. auf einer externen Festplatte).\nAlle Daten auf den Ziellaufwerken werden durch den Stand des Abbilds ersetzt.",
		[["Neuestes verfügbares Systemabbild verwenden", "image_start"], ["Abbrechen", "erweitert"]], "erweitert"],
	"starteinstellungen": ["Starteinstellungen", "Neu starten, um Fenster-Optionen zu ändern, z. B. den abgesicherten Modus,\ndie Startprotokollierung oder den automatischen Neustart bei Systemfehlern.",
		[["Neu starten", "start_neustart"]], "erweitert"],
}

const STARTOPTIONEN := ["Debugging aktivieren", "Startprotokollierung aktivieren", "Video mit niedriger Auflösung aktivieren",
	"Abgesicherten Modus aktivieren", "Abgesicherten Modus mit Netzwerktreibern aktivieren",
	"Abgesicherten Modus mit Eingabeaufforderung aktivieren", "Erzwingen der Treibersignatur deaktivieren",
	"Schutz des Frühstart-Malware-Treibers deaktivieren", "Automatischen Neustart bei Systemfehler deaktivieren"]

var pc
var seite := "auto"
var auswahl := 0
var meldung := ""
var konsole: WinreKonsole = null

const BOOTFEHLER := "Wiederherstellung\nIhr PC muss repariert werden.\nDie Startkonfigurationsdaten für Ihren PC fehlen oder enthalten Fehler.\nDatei: \\EFI\\Fenster\\Boot\\BCD\nFehlercode: 0xc000000f\nSie müssen Wiederherstellungstools verwenden. Ohne Installationsmedium\n(z. B. USB-Stick) wenden Sie sich an den Hersteller.\n\nEingabetaste = Erneut versuchen\nEsc = UEFI-Firmwareeinstellungen"


static func neu(pc_, start_seite: String) -> Wiederherstellung:
	var w := Wiederherstellung.new()
	w.pc = pc_
	w.seite = start_seite
	if Game.fall:
		Game.fall.log_event({"auto": "Wiederherstellungsumgebung: Automatische Reparatur", "auswahl": "Wiederherstellungsumgebung: Starteinstellungen",
			"bootfehler": "Startfehler 0xc000000f: Startkonfigurationsdaten (BCD) fehlen oder sind fehlerhaft",
			"optionen": "Computerreparaturoptionen vom Setup-Stick"}.get(start_seite, start_seite))
	return w


func text() -> String:
	if seite == "bootfehler":
		return BOOTFEHLER
	if seite == "cmd":
		return konsole.text()
	if seite == "auswahl":
		var s := "Starteinstellungen\nDrücken Sie eine Zahl, um eine Option auszuwählen:\n"
		for i in STARTOPTIONEN.size():
			s += "%d) %s\n" % [i + 1, STARTOPTIONEN[i]]
		return s + "Eingabetaste: zum Betriebssystem zurückkehren"
	var d: Array = SEITEN[seite]
	var s := "%s\n" % d[0]
	if d[1] != "":
		s += d[1] + "\n"
	s += "\n"
	var eintraege: Array = d[2]
	for i in eintraege.size():
		s += "%s %s\n" % [">" if i == auswahl else " ", eintraege[i][0]]
	if meldung != "":
		s += "\n" + meldung
	return s


func hinweis() -> String:
	if seite == "bootfehler":
		return "\n[Enter] erneut versuchen\n[Esc] UEFI-Firmwareeinstellungen"
	if seite == "cmd":
		return "\n[Enter] Befehl ausführen\n[Rück] löschen"
	if seite == "auswahl":
		return "\n[4] abgesicherter Modus\n[5] mit Netzwerktreibern\n[Enter] normal starten"
	var t := "\n[Hoch] vorige Zeile\n[Ab] nächste Zeile\n[Enter] auswählen"
	if SEITEN[seite][3] != "":
		t += "\n[Esc] zurück"
	return t


func zeichen(c: String) -> void:
	if seite == "cmd" and konsole != null:
		konsole.zeichen(c)


func taste(code: int) -> void:
	if seite == "bootfehler":
		if code in [KEY_ENTER, KEY_KP_ENTER]:
			pc.winre_neustart()
		elif code == KEY_ESCAPE:
			pc.winre_uefi()
		return
	if seite == "cmd":
		if konsole.taste(code):
			_gehe("optionen")
		return
	if seite == "auswahl":
		var n := -1
		if code >= KEY_1 and code <= KEY_9:
			n = code - KEY_1 + 1
		elif code >= KEY_KP_1 and code <= KEY_KP_9:
			n = code - KEY_KP_1 + 1
		if code in [KEY_ENTER, KEY_KP_ENTER]:
			pc.winre_starten("")
		elif n in [4, 5, 6]:
			pc.winre_starten({4: "minimal", 5: "netzwerk", 6: "cmd"}[n])
		elif n > 0:
			Game.add_time(5)
			pc.winre_starten("")
		return
	var eintraege: Array = SEITEN[seite][2]
	match code:
		KEY_UP:
			auswahl = (auswahl + eintraege.size() - 1) % eintraege.size()
			Game.add_time(1)
		KEY_DOWN:
			auswahl = (auswahl + 1) % eintraege.size()
			Game.add_time(1)
		KEY_ESCAPE:
			if SEITEN[seite][3] != "":
				_gehe(SEITEN[seite][3])
		KEY_ENTER, KEY_KP_ENTER:
			_aktion(str(eintraege[auswahl][1]))


func _gehe(s: String) -> void:
	seite = s
	auswahl = 0
	meldung = ""
	Game.add_time(Peripherie.eingabe_zeit(3))


func _aktion(a: String) -> void:
	if SEITEN.has(a):
		_gehe(a)
		return
	meldung = ""
	if Game.fall and Game.fall.has_method("winre_aktion"):
		Game.fall.winre_aktion(a)
	match a:
		"neustart":
			pc.winre_neustart()
		"aus":
			pc.winre_aus()
		"start_neustart":
			pc.winre_startauswahl()
		"uefi":
			pc.winre_uefi()
		"reset":
			meldung = "„Diesen PC zurücksetzen“ entfernt installierte Apps und Einstellungen.\nOhne Befund und ohne Datensicherung nicht ausführen – abgebrochen."
			if Game.fall:
				Game.fall.log_event("Wiederherstellung: „PC zurücksetzen“ angewählt, abgebrochen")
		"starthilfe":
			Game.add_time(240)
			meldung = "Die Starthilfe konnte den PC nicht reparieren.\nProtokoll: C:\\Windows\\System32\\Logfiles\\Srt\\SrtTrail.txt"
			if Game.fall:
				Game.fall.log_event("Wiederherstellung: Starthilfe ohne Erfolg")
		"updates":
			Game.add_time(180)
			meldung = "Das neueste Qualitätsupdate wurde deinstalliert.\nTreiber, die Fenster Update installiert hat, bleiben davon unberührt."
			if Game.fall:
				Game.fall.log_event("Wiederherstellung: neuestes Qualitätsupdate deinstalliert")
		"image_start":
			if Game.fall and Game.fall.has_method("systemimage"):
				meldung = Game.fall.systemimage(pc)
			else:
				Game.add_time(30)
				meldung = "Fenster kann auf diesem Computer kein Systemabbild finden.\nSchließen Sie die Sicherungsfestplatte an und wiederholen Sie den Vorgang."
		"restore":
			Game.add_time(20)
			meldung = "Auf dem Systemlaufwerk dieses Computers sind keine Wiederherstellungspunkte vorhanden."
		"cmd":
			Game.add_time(15)
			if konsole == null:
				konsole = WinreKonsole.new(pc)
			seite = "cmd"
			if Game.fall:
				Game.fall.log_event("Wiederherstellung: Eingabeaufforderung geöffnet")
