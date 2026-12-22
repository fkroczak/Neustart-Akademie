class_name OsSetup
extends RefCounted
## Installation von Fenster OS vom Boot-Stick (Auftrag 2.6) im Ablauf wie das Setup von Windows 11:
## Sprache und Tastatur, Zieldatenträger wählen (nicht zugewiesener Speicher, Setup legt EFI-,
## MSR- und Systempartition an, GPT), Dateien kopieren, Neustart vom Laufwerk. Ohne erkannten
## Datenträger zeigt das Setup keine Laufwerke (M.2-SSD fehlt oder sitzt nicht).
## Keine Koordinaten; Anzeige als Text auf dem Monitor über GamingPC.bios_text().

const DAUER := 720.0   ## Spielsekunden für „Dateien kopieren, Features installieren“

var pc = null          ## GamingPC
var seite := 0         ## 0 Sprache, 1 Laufwerk, 2 Installation, 3 fertig
var fortschritt := 0.0
var _fertig_t := 0.0
var auswahl := 0       ## Startseite: 0 Jetzt installieren, 1 Computerreparaturoptionen


func _init(pc_) -> void:
	pc = pc_
	if Game.fall:
		Game.fall.log_event("Fenster-OS-Setup vom Boot-Stick gestartet")


func taste(code: int) -> void:
	if seite == 0 and code in [KEY_UP, KEY_DOWN]:
		auswahl = 1 - auswahl
		Game.add_time(1)
		return
	if code != KEY_ENTER and code != KEY_KP_ENTER:
		return
	match seite:
		0:
			if auswahl == 1:
				pc.setup_reparatur()
				return
			seite = 1
			Game.add_time(Peripherie.eingabe_zeit(20))
		1:
			if not pc.speicher.nvme_da:
				Game.msg("Das Setup findet keinen Datenträger. Sitzt die M.2-SSD?")
				return
			seite = 2
			Game.add_time(Peripherie.eingabe_zeit(15))
			if Game.fall:
				Game.fall.log_event("Setup: Laufwerk 0 (NVMe, nicht zugewiesen) gewählt, Partitionen automatisch (GPT)")


func zeit(sek: float) -> void:
	if seite == 2:
		fortschritt = minf(1.0, fortschritt + sek / DAUER)
		if fortschritt >= 1.0:
			seite = 3
			pc.speicher.nvme_os = true
			if Game.fall:
				Game.fall.log_event("Fenster OS installiert, Neustart vom Laufwerk")
			Game.msg("Installation abgeschlossen. Das Gerät startet neu – jetzt vom NVMe-Laufwerk.")
	elif seite == 3:
		_fertig_t += sek
		if _fertig_t > 8.0:
			pc.stick_beenden(true)


## Tests: Installation bis zum Ende vorspulen.
func vorspulen() -> void:
	if seite == 2:
		Game.add_time((1.0 - fortschritt) * DAUER)
		zeit(DAUER)


func text() -> String:
	match seite:
		0:
			return "Fenster OS Setup\n\nSprache:   Deutsch (Deutschland)\nUhrzeit und Währung:   Deutsch (Deutschland)\nTastatur:   Deutsch\n\n%s Jetzt installieren\n%s Computerreparaturoptionen" % [">" if auswahl == 0 else " ", ">" if auswahl == 1 else " "]
		1:
			var s := "Fenster OS Setup – Wo möchten Sie Fenster OS installieren?\n\n"
			if pc.speicher.nvme_da:
				s += " > Laufwerk 0   Nicht zugewiesener Speicher   931,5 GB   (NVMe)\n\n"
				s += "Setup legt EFI-, MSR- und Systempartition an (GPT).\n[Enter] Weiter"
			else:
				s += "   Es wurden keine Laufwerke gefunden.\n\nTreiber laden ... oder Laufwerk prüfen."
			return s
		2:
			return "Fenster OS wird installiert\n\nDateien kopieren und vorbereiten ... %d %%\n\nDas Gerät wird mehrmals neu gestartet." % roundi(fortschritt * 100.0)
	return "Fenster OS wurde installiert.\n\nNeustart in wenigen Sekunden ..."
