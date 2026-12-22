class_name Praktikum
extends RefCounted
## Praktikums-Modus: begleitende Stationen zur ITM-Praktikumsmappe (Fachinformatiker Systemintegration).
## Jede Station der Mappe hat hier einen Datensatz und einen festen Ort: "spiel" (das Spiel wertet selbst
## aus) oder "pc" (am echten PC, Betreuer hakt ab; das Spiel zeigt Aufgabe und Checkliste). Stationen mit
## "uebung" verweisen auf einen vorhandenen Auftrag, an dem man das Gelernte vorab üben kann.
## Fortschritt (erledigte Stationen) in user://praktikum.cfg. Reine Daten und Speicherlogik, keine Koordinaten.

## nr: Reihenfolge wie in der Mappe. ort: "spiel" | "pc". pflicht: zählt für die Bescheinigung.
## uebung: Auftrags-id zum Üben ("" = keine). kurz: eine Zeile fürs Abhaken. lern: Auffrischungstext (Reinschauen).
const STATIONEN := [
	{"nr": 1, "gruppe": "Hardware", "titel": "Arbeitsplatz aufbauen", "ort": "pc", "pflicht": true, "uebung": "2.6",
		"kurz": "PC, Monitor und Peripherie aufbauen, verkabeln, Windows installieren.",
		"lern": "Ziel ist ein funktionierender PC mit Internetzugang. Erst alles verkabeln (Strom, Monitorkabel, Netzwerk, Maus/Tastatur), die Verkabelung prüfen lassen, dann vom Installationsmedium booten, Windows installieren und Standardprogramme einrichten."},
	{"nr": 2, "gruppe": "Hardware", "titel": "PC-Hardware öffnen und Komponenten benennen", "ort": "pc", "pflicht": true, "uebung": "1.3",
		"kurz": "Einen ATX-PC ESD-konform öffnen und die wichtigsten Bauteile erklären.",
		"lern": "ESD = elektrostatische Entladung: über ESD-Armband und Erdung schützen. Die Hauptkomponenten sind Mainboard, CPU, Kühler, RAM, Netzteil, Laufwerke, Grafikkarte und die Anschlüsse am Mainboard."},
	{"nr": 3, "gruppe": "Hardware", "titel": "PC-Komponenten abstimmen", "ort": "spiel", "pflicht": true, "uebung": "",
		"kurz": "Für ein Budget (Office oder Gaming) passende, kompatible Teile zusammenstellen.",
		"lern": "Kompatibilität zählt: CPU-Sockel passt zum Mainboard, RAM-Typ und -Takt werden vom Board unterstützt, das Netzteil liefert genug Leistung, das Gehäuse fasst Board-Format und Grafikkarte. Herstellertabellen prüfen."},
	{"nr": 4, "gruppe": "Hardware", "titel": "Wie funktioniert eine Festplatte?", "ort": "spiel", "pflicht": true, "uebung": "", "app": "lernkarten", "set": "ssd",
		"kurz": "Unterschiede SSD und HDD, NCQ, NAS-Platten, weitere Speichermedien.",
		"lern": "HDD speichert magnetisch auf rotierenden Scheiben, SSD elektrisch in Flash-Zellen ohne bewegliche Teile (schneller, robuster, leiser). NCQ ordnet Zugriffe effizient. NAS-Platten sind auf Dauerbetrieb und Vibration im Verbund ausgelegt."},
	{"nr": 5, "gruppe": "Hardware", "titel": "Festplatte zerlegen", "ort": "pc", "pflicht": false, "uebung": "",
		"kurz": "Freiwillig: eine Alt-HDD öffnen und die Bauteile ansehen.",
		"lern": "In der HDD sitzen Scheiben, Schreib-/Leseköpfe, Spindelmotor und Aktuator. Einmal geöffnet (unrein) ist sie unbrauchbar, weil Staub die hauchdünnen Köpfe zerstört."},
	{"nr": 6, "gruppe": "Hardware", "titel": "RAID verstehen", "ort": "spiel", "pflicht": true, "uebung": "7.1", "app": "lernkarten", "set": "raid",
		"kurz": "RAID 0, 1, 10, 5, 6, 50 und JBOD mit Vor- und Nachteilen zuordnen.",
		"lern": "RAID verteilt Daten über mehrere Platten: 0 = schnell, keine Sicherheit; 1 = Spiegel; 5/6 = Parität (1 bzw. 2 Platten dürfen ausfallen); 10/50 = Kombinationen; JBOD = nur aneinandergereiht, keine Redundanz."},
	{"nr": 7, "gruppe": "Kommandozeile & Skripte", "titel": "Buchstabieralphabet", "ort": "spiel", "pflicht": true, "uebung": "", "app": "buchstabieren",
		"kurz": "Den eigenen Namen mit dem Buchstabieralphabet ausschreiben.",
		"lern": "Am Telefon buchstabiert man mit festen Wörtern, damit nichts verwechselt wird (deutsche Buchstabiertafel: Anton, Berta, Cäsar …). So bleiben Namen und Codes eindeutig."},
	{"nr": 8, "gruppe": "Kommandozeile & Skripte", "titel": "Passwortrichtlinien prüfen", "ort": "spiel", "pflicht": true, "uebung": "", "app": "passwort",
		"kurz": "Anmeldedaten gegen eine Richtlinie prüfen (gültig/ungültig).",
		"lern": "Typische Regeln: mindestens 8 Zeichen, Groß- und Kleinbuchstaben, eine Zahl und ein Sonderzeichen, keine doppelten Benutzernamen. Ein Passwort ist nur gültig, wenn es alle Regeln erfüllt."},
	{"nr": 9, "gruppe": "Kommandozeile & Skripte", "titel": "Kommandozeile", "ort": "pc", "pflicht": true, "uebung": "",
		"kurz": "Mit cmd navigieren, Ordner anlegen, ping umleiten, löschen.",
		"lern": "Wichtige Befehle: cd (Ordner wechseln), dir (Inhalt), mkdir/rmdir (Ordner), copy/move/rename, del (löschen), ping (Erreichbarkeit), ipconfig (IP-Daten). Mit > leitet man die Ausgabe in eine Datei um."},
	{"nr": 10, "gruppe": "Kommandozeile & Skripte", "titel": "Batchdatei", "ort": "pc", "pflicht": true, "uebung": "",
		"kurz": "Eine .bat schreiben, die mehrere Befehle automatisch ausführt.",
		"lern": "Eine Batchdatei ist eine Textdatei mit cmd-Befehlen. @echo off unterdrückt die Befehlsausgabe, echo gibt Text aus, pause wartet auf einen Tastendruck. So automatisiert man wiederkehrende Abläufe."},
	{"nr": 11, "gruppe": "Kommandozeile & Skripte", "titel": "Kennwort zurücksetzen (Utilman-Methode)", "ort": "pc", "pflicht": true, "uebung": "",
		"kurz": "Mit dem Installationsmedium ein lokales Kennwort zurücksetzen.",
		"lern": "Über die Wiederherstellung des Installationsmediums tauscht man die Bedienungshilfen gegen die Eingabeaufforderung, um ein lokales Kennwort zu ändern. Mit BitLocker-Verschlüsselung geht das nicht, weil das Laufwerk ohne Schlüssel nicht lesbar ist – genau dafür gibt es die Verschlüsselung."},
	{"nr": 12, "gruppe": "Netzwerk", "titel": "TCP und UDP", "ort": "spiel", "pflicht": true, "uebung": "", "app": "lernkarten", "set": "tcpudp",
		"kurz": "Funktionsweise und Einsatzzwecke von TCP und UDP.",
		"lern": "TCP baut eine Verbindung auf, bestätigt und sortiert Pakete (sicher, für Dateien, Web, Mail). UDP schickt ohne Bestätigung los (schnell, für Streaming, Spiele, DNS), kann aber Pakete verlieren."},
	{"nr": 13, "gruppe": "Netzwerk", "titel": "IP-Adressen und Subnetting", "ort": "spiel", "pflicht": true, "uebung": "", "app": "subnetz",
		"kurz": "Netzadresse, erste/letzte IP, Broadcast und Hostzahl berechnen.",
		"lern": "Die IP wird mit der Subnetzmaske per UND verknüpft: das ergibt die Netzadresse. Die letzte Adresse im Bereich ist der Broadcast, dazwischen liegen die Hosts (2 hoch Host-Bits, minus Netz und Broadcast)."},
	{"nr": 14, "gruppe": "Netzwerk", "titel": "Server-/Client-Netzwerk aufbauen", "ort": "pc", "pflicht": true, "uebung": "5.1",
		"kurz": "Grundlagen-Labs in Cisco Packet Tracer (Router 2901, Switch 2960).",
		"lern": "Ein kleines Netz besteht aus Router, Switch und Clients. VLANs trennen Bereiche logisch, ein DHCP-Server vergibt Adressen automatisch. Im Spiel kannst du VLAN, Switch und DHCP an der Werkstatt-Netzkonsole vorab üben."},
	{"nr": 15, "gruppe": "Server & Administration", "titel": "Server installieren (AD, Fileserver, GPO)", "ort": "pc", "pflicht": true, "uebung": "4.1",
		"kurz": "Auf den ESXi-Servern: AD, Fileserver mit Freigaben, Terminalserver, GPOs.",
		"lern": "Ein Domänencontroller verwaltet Benutzer, Gruppen und Gruppenrichtlinien. Der Fileserver stellt Freigaben bereit, deren Zugriff über Gruppen und NTFS-Rechte gesteuert wird; GPOs binden z. B. Netzlaufwerke automatisch ein. Im Spiel (Kundendomäne) kannst du Benutzer, Gruppen, Freigaben und GPO vorab üben."},
	{"nr": 16, "gruppe": "Sicherheit", "titel": "Webserver und Website", "ort": "pc", "pflicht": false, "uebung": "",
		"kurz": "Freiwillig: XAMPP installieren und eine einfache HTML-Seite bauen.",
		"lern": "XAMPP bringt einen lokalen Webserver (Apache) mit. Eine Website besteht aus HTML (Struktur) und CSS (Aussehen). Eine einfache Profilseite mit Tabelle, Bild und Hintergrundfarbe reicht zum Einstieg."},
	{"nr": 17, "gruppe": "Sicherheit", "titel": "Verschlüsselung (Caesar)", "ort": "spiel", "pflicht": true, "uebung": "", "app": "caesar",
		"kurz": "Einen Satz mit der Caesar-Verschlüsselung ver- und entschlüsseln.",
		"lern": "Caesar verschiebt jeden Buchstaben um eine feste Zahl im Alphabet (zyklisch), andere Zeichen bleiben. Sie ist leicht zu knacken, zeigt aber das Grundprinzip. Echte Verschlüsselung nutzt starke, schlüsselbasierte Verfahren."},
	{"nr": 18, "gruppe": "Abschluss", "titel": "Feedbackbogen", "ort": "spiel", "pflicht": true, "uebung": "", "app": "feedback",
		"kurz": "Rückmeldung zum Praktikum geben.",
		"lern": "Zum Abschluss gibst du Rückmeldung zu Kenntnissen, Interesse und zum Verlauf des Praktikums. Das hilft, das Praktikum für die nächsten Praktikanten zu verbessern."},
]

## Reihenfolge der Gruppen in der Mappe.
const GRUPPEN := ["Hardware", "Kommandozeile & Skripte", "Netzwerk", "Server & Administration", "Sicherheit", "Abschluss"]

## Speicherort; Tests setzen einen eigenen Pfad, damit der echte Spielstand unberührt bleibt.
static var pfad := "user://praktikum.cfg"


static func station(nr: int) -> Dictionary:
	for s in STATIONEN:
		if s["nr"] == nr:
			return s
	return {}


static func erledigt(nr: int) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(pfad) != OK:
		return false
	return bool(cfg.get_value("erledigt", str(nr), false))


## Station als erledigt markieren (Fortschritt bleibt gespeichert).
static func abschliessen(nr: int) -> void:
	var cfg := ConfigFile.new()
	cfg.load(pfad)
	cfg.set_value("erledigt", str(nr), true)
	cfg.save(pfad)


## Eine einzelne Station wieder offen setzen (Wiederholen).
static func wiederholen(nr: int) -> void:
	var cfg := ConfigFile.new()
	if cfg.load(pfad) != OK:
		return
	cfg.set_value("erledigt", str(nr), false)
	cfg.save(pfad)


static func anzahl_erledigt() -> int:
	var n := 0
	for s in STATIONEN:
		if erledigt(s["nr"]):
			n += 1
	return n


static func pflicht_offen() -> int:
	var n := 0
	for s in STATIONEN:
		if s["pflicht"] and not erledigt(s["nr"]):
			n += 1
	return n


## Die Praktikumsbescheinigung ist bereit, wenn alle Pflichtstationen erledigt sind.
static func bescheinigung_bereit() -> bool:
	return pflicht_offen() == 0


static func zuruecksetzen() -> void:
	if FileAccess.file_exists(pfad):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(pfad))
