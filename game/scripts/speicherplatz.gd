class_name Speicherplatz
extends RefCounted
## Belegung von Laufwerk C: des Gaming-PC (Auftrag 3.9, `GamingPC.speicherplatz`, sonst null). Die 500-GB-SSD ist
## bis auf 1,8 GB voll: Das Funktionsupdate von Fenster OS lädt herunter und bricht mit 0x80070070 ab
## (ERROR_DISK_FULL, „Auf dem Datenträger ist nicht genügend Speicherplatz verfügbar“). Freien Platz schafft die
## Datenträgerbereinigung (cleanmgr) wie unter Windows: Kategorien mit Größe, „Systemdateien bereinigen“ zeigt
## zusätzlich die Reste alter Updates. Papierkorb und Downloads gehören dem Kunden: vorher fragen.
## Speicheroptimierung (ms-settings:storagesense) räumt danach regelmäßig selbst auf. Keine Geometrie.

const KAPAZITAET := 464.91         ## nutzbar auf C: (500-GB-SSD, minus EFI und Wiederherstellung)
const FREI_START := 1.8
const UPDATE_BEDARF := 20.0         ## freier Platz, den das Funktionsupdate zum Entpacken braucht
const UPDATE := "Fenster OS, Version 26H2 – Funktionsupdate"
const FEHLER := "0x80070070"

## [Kennung, Name, GB, nur mit „Systemdateien bereinigen“, standardmäßig angehakt, Beschreibung, Daten des Kunden]
const KATEGORIEN := [
	["dl_prog", "Heruntergeladene Programmdateien", 0.02, false, true,
		"ActiveX-Steuerelemente und Java-Applets, die beim Anzeigen bestimmter Webseiten geladen wurden.", false],
	["inet", "Temporäre Internetdateien", 3.12, false, true,
		"Zwischenspeicher des Browsers. Webseiten werden beim nächsten Aufruf neu geladen.", false],
	["papierkorb", "Papierkorb", 22.4, false, false,
		"Gelöschte Dateien des Benutzers. Erst nach dem Leeren endgültig weg – vorher fragen, ob dort noch etwas gebraucht wird.", true],
	["temp", "Temporäre Dateien", 11.4, false, false,
		"Dateien, die Programme vorübergehend ablegen. Älter als eine Woche: gefahrlos zu löschen.", false],
	["mini", "Miniaturansichten", 0.64, false, true,
		"Vorschaubilder von Bildern, Videos und Dokumenten. Werden bei Bedarf neu erstellt.", false],
	["downloads", "Downloads", 68.3, false, false,
		"Der Ordner „Downloads“ des Benutzers. Enthält oft Dateien, die es sonst nirgends gibt.", true],
	["update", "Fenster Update-Bereinigung", 21.8, true, true,
		"Ersetzte Versionen von Updates im Komponentenspeicher. Nach dem Bereinigen lassen sich ältere Updates nicht mehr deinstallieren.", false],
	["do", "Übermittlungsoptimierungsdateien", 4.2, true, true,
		"Update-Teile, die dieser PC an andere PCs weitergegeben hat.", false],
	["upgrade_log", "Protokolldateien für Upgrades", 2.9, true, true,
		"Protokolle und Reste der abgebrochenen Update-Versuche.", false],
]

signal geaendert

var pc
var geloescht: Array = []            ## Kennungen der bereinigten Kategorien
var systemdateien := false           ## „Systemdateien bereinigen“ einmal geöffnet
var update_fehler_gesehen := false   ## Fehler 0x80070070 in Fenster Update gesehen
var update_versuche := 0
var update_neustart := false         ## Update installiert, wartet auf den Neustart
var update_installiert := false
var optimierung := false             ## Speicheroptimierung eingeschaltet
var speicher_gelesen := false        ## Einstellungen > Speicher angesehen (Belegung)


static func neu(pc_) -> Speicherplatz:
	var s := Speicherplatz.new()
	s.pc = pc_
	pc_.os_started.connect(s.os_gestartet)
	return s


static func kategorie(id: String) -> Array:
	for k in KATEGORIEN:
		if k[0] == id:
			return k
	return []


func frei() -> float:
	var f := FREI_START
	for id in geloescht:
		f += float(kategorie(id)[2])
	if update_installiert:
		f -= 9.6      # neue Version belegt mehr als die ersetzte
	return f


func belegt() -> float:
	return KAPAZITAET - frei()


## Was die Datenträgerbereinigung noch anbietet (ohne bereits gelöschte Kategorien; System nur nach dem Umschalten).
func angebot() -> Array:
	var a: Array = []
	for k in KATEGORIEN:
		if k[0] in geloescht or (k[3] and not systemdateien):
			continue
		a.append(k)
	return a


func kundendaten_geloescht() -> Array:
	return geloescht.filter(func(id): return kategorie(id)[6])


func bereinigen(ids: Array) -> float:
	var summe := 0.0
	for id in ids:
		var k := kategorie(id)
		if k.is_empty() or id in geloescht or (k[3] and not systemdateien):
			continue
		geloescht.append(id)
		summe += float(k[2])
	geaendert.emit()
	return summe


## „Erneut versuchen“ in Fenster Update: mit genug Platz wird installiert (Neustart nötig), sonst Fehler.
func update_starten() -> bool:
	if update_installiert or update_neustart:
		return true
	update_versuche += 1
	if frei() < UPDATE_BEDARF:
		update_fehler_gesehen = true
		geaendert.emit()
		return false
	update_neustart = true
	geaendert.emit()
	return true


func os_gestartet() -> void:
	if update_neustart:
		update_neustart = false
		update_installiert = true
		geaendert.emit()


func status_text() -> String:
	if update_installiert:
		return "Sie sind auf dem neuesten Stand.\n%s wurde installiert." % UPDATE
	if update_neustart:
		return "Neustart erforderlich.\n%s ist bereit. Starten Sie den PC neu, um die Installation abzuschließen." % UPDATE
	return "Beim Installieren von Updates sind Probleme aufgetreten.\n%s – Fehler %s\n\nAuf dem Datenträger ist nicht genügend Speicherplatz verfügbar (benötigt: %s, frei: %s)." % [
		UPDATE, FEHLER, gb_text(UPDATE_BEDARF), gb_text(frei())]


static func gb_text(gb: float) -> String:
	return ("%.1f GB" % gb).replace(".", ",")
