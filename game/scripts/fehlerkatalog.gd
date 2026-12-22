class_name Fehlerkatalog
extends RefCounted
## Fehlerkatalog: jeder Fehler als Datensatz mit eigener Ursache (Konzept v0.2: Ziel 200 eigenständige
## Fehler in sechs Bereichen, Stufe 1–3). Aufträge und Zufallskunden (Tagesaufgaben) ziehen hieraus.
## Keine Koordinaten; reine Daten.
##
## Felder: id, bereich, stufe (1–3), titel (Kundensicht, verrät die Ursache nicht), ursache, symptom,
## signal (was Gerät/BIOS meldet), pruefweg (systematischer Weg zur Ursache), loesung,
## richtzeit (min), auftrag (Pflichtauftrag, in dem der Fehler eingeführt wird, sonst ""),
## status: "spielbar" (am Gerät eingebaut), "mechanik" (Spielmechanik vorhanden, noch kein Fall), "geplant".
## Optional: geraet (Gerätetyp für Zufallskunden, z. B. "Gaming-PC"; sonst ein Office-Gerät).
## Beep-Muster nach dem Schema der UEFI-Boards (AMI-basiert), Quelle: ASUS-FAQ 1029959
## „How to use buzzer to troubleshoot monitor display issues“.

const BEREICHE := ["hardware", "bios", "os", "software", "netzwerk", "server"]
const STATUS := ["spielbar", "mechanik", "geplant"]
const FELDER := ["id", "bereich", "stufe", "titel", "ursache", "symptom", "signal", "pruefweg", "loesung", "richtzeit", "auftrag", "status"]

const FEHLER := [
	# ---------------------------------------------------------------- Hardware
	{"id": "hw-kaltgeraet-lose", "bereich": "hardware", "stufe": 1,
		"titel": "„Geht nicht an“",
		"ursache": "Kaltgerätekabel (C13) steckt nur halb in der C14-Buchse des Netzteils.",
		"symptom": "Kein Lebenszeichen: keine LED, kein Lüfter.",
		"signal": "keins",
		"pruefweg": "Sichtprüfung Rückseite, Steckersitz in der Nahansicht prüfen.",
		"loesung": "Kabel vollständig einstecken.",
		"richtzeit": 10, "auftrag": "1.1", "status": "spielbar"},
	{"id": "hw-netzteilschalter-aus", "bereich": "hardware", "stufe": 1,
		"titel": "„Geht nicht an“",
		"ursache": "Netzteilschalter steht auf O (aus).",
		"symptom": "Kein Lebenszeichen, obwohl das Kabel steckt.",
		"signal": "keins",
		"pruefweg": "Sichtprüfung Rückseite: Schalterstellung am Netzteil.",
		"loesung": "Netzteilschalter auf I stellen.",
		"richtzeit": 5, "auftrag": "1.1", "status": "spielbar"},
	{"id": "hw-bild-an-igpu", "bereich": "hardware", "stufe": 1,
		"titel": "„Geht an, aber kein Bild“",
		"ursache": "Monitor am Mainboard-Ausgang angeschlossen, obwohl eine Grafikkarte steckt.",
		"symptom": "Lüfter laufen, Monitor meldet „Kein Signal“.",
		"signal": "1× kurz (POST in Ordnung)",
		"pruefweg": "Ein Signalton heißt: POST ok. Rückseite prüfen, welche Ausgänge belegt sind.",
		"loesung": "Bildkabel an die Grafikkarte stecken.",
		"richtzeit": 15, "auftrag": "1.2", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "hw-eps-lose", "bereich": "hardware", "stufe": 1,
		"titel": "„Geht kurz an und sofort wieder aus“",
		"ursache": "EPS-12-V-Stecker (CPU, 4+4-Pin) nach Umbau nicht eingerastet.",
		"symptom": "Lüfter laufen kurz an, nach etwa einer Sekunde ist das Gerät wieder aus. Kein Bild.",
		"signal": "kein Signalton, Debug-LED CPU leuchtet kurz",
		"pruefweg": "Gehäuse stromlos öffnen (ESD-Armband), Sitz der Stromstecker am Mainboard prüfen.",
		"loesung": "EPS-Stecker bis zum Einrasten einstecken.",
		"richtzeit": 30, "auftrag": "1.3", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "hw-ram-nicht-eingerastet", "bereich": "hardware", "stufe": 1,
		"titel": "„Piept und startet nicht“",
		"ursache": "Arbeitsspeicher-Riegel nicht eingerastet.",
		"symptom": "Kein Bild, wiederholte Signaltöne.",
		"signal": "1× lang, 2× kurz (Arbeitsspeicher), Debug-LED DRAM",
		"pruefweg": "Beep-Code nachschlagen, stromlos und mit ESD-Armband öffnen, RAM-Sitz und Halteklammern prüfen.",
		"loesung": "Riegel in den Slot laut Handbuch (A2/B2) drücken, bis beide Klammern einrasten.",
		"richtzeit": 30, "auftrag": "1.4", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "hw-waermeleitpaste", "bereich": "hardware", "stufe": 1,
		"titel": "„Wird heiß und stürzt beim Spielen ab“",
		"ursache": "Kühler verstaubt, Wärmeleitpaste eingetrocknet.",
		"symptom": "Lauter Lüfter, Abschaltung unter Last.",
		"signal": "Belastungstest: CPU über 90 °C, Throttling, dann Notabschaltung",
		"pruefweg": "Belastungstest mit Hardware-Monitor, Kühler sichtprüfen.",
		"loesung": "Reinigen, alte Paste mit Isopropanol entfernen, neue Paste auftragen.",
		"richtzeit": 45, "auftrag": "1.5", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "hw-cpu-luefter", "bereich": "hardware", "stufe": 1,
		"titel": "„Rattert und schleift“",
		"ursache": "Lager des CPU-Lüfters defekt.",
		"symptom": "Schleifgeräusch, beim Start Lüfterwarnung.",
		"signal": "1× lang, 4× kurz (CPU-Lüfter/Überhitzung)",
		"pruefweg": "Geräusch orten, Drehzahl am CPU_FAN im Hardware-Monitor ablesen.",
		"loesung": "Lüfter tauschen, an CPU_FAN (4-Pin PWM) anschließen.",
		"richtzeit": 30, "auftrag": "1.6", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "hw-netzteil-12v", "bereich": "hardware", "stufe": 1,
		"titel": "„Geht manchmal einfach aus“",
		"ursache": "Netzteil liefert instabile 12 V.",
		"symptom": "Sporadisches Abschalten ohne Bluescreen.",
		"signal": "keins",
		"pruefweg": "Netzteiltester: +12 V außerhalb der ATX-Toleranz von ±5 %.",
		"loesung": "Netzteil tauschen (Netzteile nie öffnen).",
		"richtzeit": 45, "auftrag": "1.7", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "hw-sata-kabel", "bereich": "hardware", "stufe": 1,
		"titel": "„Festplatte wird nicht erkannt“",
		"ursache": "SATA-Datenkabel defekt.",
		"symptom": "Laufwerk fehlt im BIOS und im OS.",
		"signal": "keins",
		"pruefweg": "Laufwerksliste im BIOS, Kabel tauschen und erneut prüfen.",
		"loesung": "SATA-Datenkabel ersetzen.",
		"richtzeit": 30, "auftrag": "1.8", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "hw-gpu-zusatzstrom", "bereich": "hardware", "stufe": 1,
		"titel": "„Neue Grafikkarte, kein Bild“",
		"ursache": "12V-2x6-Zusatzstromstecker der Grafikkarte nicht ganz eingesteckt.",
		"symptom": "Kein Bild, Signaltöne.",
		"signal": "1× lang, 3× kurz (keine Grafikausgabe), Debug-LED VGA",
		"pruefweg": "Beep-Code nachschlagen, Stromanschlüsse der Karte prüfen.",
		"loesung": "PCIe 6+2-Pin bzw. 12V-2x6 vollständig anschließen.",
		"richtzeit": 30, "auftrag": "2.5", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "hw-hdd-smart", "bereich": "hardware", "stufe": 2,
		"titel": "„PC wird immer langsamer, klickt“",
		"ursache": "System-HDD fällt aus: wachsende Zahl umgelagerter und schwebender Sektoren.",
		"symptom": "Start und Programme sehr langsam, leises Klacken, SMART-Status trotzdem PASSED.",
		"signal": "SMART ID 5, 197, 198 mit hohen Rohwerten",
		"pruefweg": "SMART-Rohwerte auslesen (smartctl), nicht nur den Gesamtstatus.",
		"loesung": "SSD einbauen, mit Clonezilla (device-device, -rescue) klonen, Altplatte dem Kunden geben.",
		"richtzeit": 90, "auftrag": "2.1", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "hw-ram-defekt", "bereich": "hardware", "stufe": 2,
		"titel": "„Zufällige Abstürze“",
		"ursache": "Ein RAM-Riegel hat defekte Speicherzellen.",
		"symptom": "Unregelmäßige Bluescreens, unter Last häufiger.",
		"signal": "Stoppcode MEMORY_MANAGEMENT, Fehler in MemTest86+",
		"pruefweg": "MemTest86+, dann Riegel einzeln testen (Ausschlussverfahren).",
		"loesung": "Defekten Riegel ersetzen, voller MemTest-Durchlauf ohne Fehler.",
		"richtzeit": 75, "auftrag": "2.2", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "hw-nic-onboard", "bereich": "hardware", "stufe": 2,
		"titel": "„Kein Internet“",
		"ursache": "Onboard-LAN-Controller durch Überspannung (Gewitter) defekt.",
		"symptom": "Kein Netzwerk am PC, Link-LED aus; andere Geräte gehen.",
		"signal": "Geräte-Manager Code 10, ipconfig ohne Adapter",
		"pruefweg": "Link-LED, Kabeltester, Gegenstelle, dann Geräte-Manager.",
		"loesung": "PCIe-Netzwerkkarte einbauen, Treiber vom Stick, Onboard-LAN im UEFI deaktivieren, ping-Test.",
		"richtzeit": 45, "auftrag": "2.3", "status": "spielbar", "geraet": "Gaming-PC"},
	# ---------------------------------------------------------------- BIOS/UEFI
	{"id": "bios-update-abgebrochen", "bereich": "bios", "stufe": 2,
		"titel": "„Nach BIOS-Update startet nichts“",
		"ursache": "BIOS-Update abgebrochen, Firmware unvollständig geschrieben.",
		"symptom": "Lüfter laufen, kein Bild, kein Signalton.",
		"signal": "Debug-LED CPU leuchtet dauerhaft, kein POST",
		"pruefweg": "Vorgeschichte erfragen, Board-Modell vom Typenschild, Debug-LEDs.",
		"loesung": "Passende BIOS-Datei, umbenennen, USB-BIOS-Flashback; danach Version prüfen, Einstellungen (XMP) wiederherstellen.",
		"richtzeit": 45, "auftrag": "2.4", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "bios-cmos-batterie", "bereich": "bios", "stufe": 1,
		"titel": "„Uhrzeit falsch, Meldung beim Start“",
		"ursache": "CMOS-Batterie (CR2032) leer, Einstellungen gehen verloren.",
		"symptom": "Datum und Uhrzeit nach jedem Kaltstart zurückgesetzt.",
		"signal": "Meldung zur CMOS-Prüfsumme beim POST",
		"pruefweg": "Batteriespannung messen (Nennspannung 3 V).",
		"loesung": "CR2032 tauschen, Uhrzeit und BIOS-Einstellungen neu setzen.",
		"richtzeit": 20, "auftrag": "1.9", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "bios-sata-deaktiviert", "bereich": "bios", "stufe": 1,
		"titel": "„Zweite Festplatte ist weg“",
		"ursache": "SATA-Port im BIOS deaktiviert.",
		"symptom": "Laufwerk fehlt, Kabel und Strom sind in Ordnung.",
		"signal": "keins",
		"pruefweg": "BIOS-Setup (Entf/F2): Speicherkonfiguration prüfen.",
		"loesung": "Port aktivieren, speichern, neu starten.",
		"richtzeit": 15, "auftrag": "", "status": "geplant"},
	{"id": "bios-bootreihenfolge", "bereich": "bios", "stufe": 1,
		"titel": "„Startet nicht mehr Fenster OS“",
		"ursache": "Bootreihenfolge verstellt, ein USB-Stick ohne System steht vorn.",
		"symptom": "Meldung statt OS-Start.",
		"signal": "„Reboot and Select proper Boot device“",
		"pruefweg": "Angeschlossene Datenträger prüfen, Bootreihenfolge im BIOS ansehen.",
		"loesung": "Systemlaufwerk an erste Stelle setzen, Stick abziehen.",
		"richtzeit": 15, "auftrag": "", "status": "geplant"},
	# ---------------------------------------------------------------- Betriebssystem
	{"id": "os-ahci-raid", "bereich": "os", "stufe": 2,
		"titel": "„Bluescreen nach SSD-Tausch“",
		"ursache": "SATA-Modus im UEFI von AHCI auf RAID umgestellt; das System wurde im AHCI-Modus installiert.",
		"symptom": "Bluescreen beim Start, Neustartschleife.",
		"signal": "Stoppcode INACCESSIBLE_BOOT_DEVICE (0x7B)",
		"pruefweg": "Stoppcode lesen, Vorgeschichte erfragen, UEFI-Speichereinstellungen prüfen.",
		"loesung": "SATA-Modus zurück auf AHCI, speichern; keine Neuinstallation.",
		"richtzeit": 30, "auftrag": "3.1", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "os-gpu-treiber-beta", "bereich": "os", "stufe": 2,
		"titel": "„Bluescreen beim Spielen“",
		"ursache": "Beta-Grafiktreiber als Neuinstallation eingespielt; er hängt unter 3D-Last.",
		"symptom": "Unter Last Bild kurz schwarz, dann Bluescreen; im Leerlauf stabil.",
		"signal": "Stoppcode VIDEO_TDR_FAILURE (0x116), Ereignis Display 4101",
		"pruefweg": "Fehlerbild unter Last nachstellen, Ereignisanzeige, Treiberversion im Geräte-Manager.",
		"loesung": "Gerät deinstallieren und Treiber entfernen, freigegebenen WHQL-Treiber installieren.",
		"richtzeit": 45, "auftrag": "3.2", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "os-ram-uebertaktet", "bereich": "os", "stufe": 2,
		"titel": "„Zufällige Bluescreens“",
		"ursache": "Arbeitsspeicher im UEFI manuell übertaktet (DDR5-6800, 1,45 V) statt Herstellerprofil XMP I.",
		"symptom": "Bluescreens in unregelmäßigen Abständen, jedes Mal ein anderer Stoppcode.",
		"signal": "MEMORY_MANAGEMENT, IRQL_NOT_LESS_OR_EQUAL, PAGE_FAULT_IN_NONPAGED_AREA; MemTest86+ mit Fehlern",
		"pruefweg": "Stoppcodes vergleichen, MemTest86+, UEFI-Speicherprofil prüfen.",
		"loesung": "Speicherprofil auf XMP I (Herstellerangabe) zurückstellen, MemTest86+ ohne Fehler.",
		"richtzeit": 60, "auftrag": "3.3", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "os-treiber-update-d1", "bereich": "os", "stufe": 2,
		"titel": "„Bluescreen nach Treiber-Update“",
		"ursache": "Fehlerhafter Netzwerktreiber aus Fenster Update.",
		"symptom": "Bluescreen kurz nach jedem Start, nach zwei Fehlstarts Automatische Reparatur.",
		"signal": "Stoppcode DRIVER_IRQL_NOT_LESS_OR_EQUAL (0xD1), Fehlerursache vl25x64.sys",
		"pruefweg": "Stoppcode und Treiberdatei lesen, abgesicherter Modus ohne Netzwerktreiber, Geräte-Manager.",
		"loesung": "Vorheriger Treiber (Treiber zurücksetzen), danach normal starten.",
		"richtzeit": 45, "auftrag": "3.4", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "os-cpu-uebertaktet-whea", "bereich": "os", "stufe": 2,
		"titel": "„Bluescreen unter Last“",
		"ursache": "CPU im UEFI manuell übertaktet (5,6 GHz, 1,40 V); unter Volllast rechnet ein Kern falsch.",
		"symptom": "Bluescreen nach ein, zwei Minuten Volllast, hohe Temperatur; im Leerlauf stabil.",
		"signal": "Stoppcode WHEA_UNCORRECTABLE_ERROR (0x124), Ereignis WHEA-Logger 18 (Prozessorkern)",
		"pruefweg": "Fehlerbild unter Last nachstellen, Ereignisanzeige, UEFI-Einstellungen.",
		"loesung": "Übertaktung zurücknehmen (Standardwerte F9 oder CPU-Takt Auto), benötigte Einstellungen wie XMP wieder setzen.",
		"richtzeit": 45, "auftrag": "3.5", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "os-bcd-defekt", "bereich": "os", "stufe": 3,
		"titel": "„Startet nur noch in die Reparatur“",
		"ursache": "Startkonfigurationsdaten (BCD) auf der EFI-Partition nach Stromausfall beim Update beschädigt.",
		"symptom": "Nach dem POST: „Ihr PC muss repariert werden“, kein Start von Fenster OS.",
		"signal": "Fehlercode 0xc000000f, Datei \\EFI\\Fenster\\Boot\\BCD",
		"pruefweg": "Fehlercode lesen, vom Setup-Stick in die Computerreparaturoptionen, Datenträger mit diskpart prüfen.",
		"loesung": "EFI-Partition mit diskpart einbinden, bcdboot C:\\Windows /s S: /f UEFI.",
		"richtzeit": 45, "auftrag": "3.6", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "os-chipsatztreiber-fehlt", "bereich": "os", "stufe": 2,
		"titel": "„Gerät unbekannt“",
		"ursache": "Nach einer Neuinstallation fehlt der Chipsatztreiber des Mainboards.",
		"symptom": "Geräte-Manager: „SM-Bus-Controller“ und „PCI-Gerät“ unter „Andere Geräte“, Hinweis „Gerätetreiber wurde nicht installiert“.",
		"signal": "Code 28, Hardware-ID PCI\\VEN_1F2A&DEV_790B",
		"pruefweg": "Eigenschaften > Details > Hardware-IDs lesen, VEN/DEV im PCI ID Repository nachschlagen.",
		"loesung": "Chipsatztreiber passend zum Board von der Herstellerseite installieren, Neustart, Geräte-Manager prüfen.",
		"richtzeit": 30, "auftrag": "3.7", "status": "spielbar", "geraet": "Gaming-PC"},
	{"id": "sw-adware-bundle", "bereich": "software", "stufe": 2,
		"titel": "„Vermutlich ein Virus“",
		"ursache": "Mit einem kostenlosen PDF-Konverter wurden eine Such-Toolbar und ein Treiber-Updater (Adware) mitinstalliert.",
		"symptom": "Werbefenster auf dem Desktop, geänderte Suchseite.",
		"signal": "Programme „Suchturbo Toolbar“, „Treiber-Booster Pro“, Autostart „SuchturboUpdate“",
		"pruefweg": "Fragen (was installiert?), Programme und Features, Autostart im Task-Manager, Schnellüberprüfung der Fenster-Sicherheit.",
		"loesung": "Daten sichern, unerwünschte Programme deinstallieren, Autostart-Rest entfernen, erneut prüfen, Kundin aufklären.",
		"richtzeit": 60, "auftrag": "3.8", "status": "spielbar", "geraet": "Gaming-PC"},
	# ---------------------------------------------------------------- Server / Domäne (Administration)
	{"id": "adm-onboarding", "bereich": "server", "stufe": 1,
		"titel": "„Neue Mitarbeiterin“",
		"ursache": "Routineauftrag: Für eine neue Mitarbeiterin gibt es noch kein Benutzerkonto in der Domäne.",
		"symptom": "Kundin bestellt ein Konto für Jana Wolf (Buchhaltung).",
		"signal": "Kein Benutzer j.wolf in der OU Mitarbeiter",
		"pruefweg": "Namensschema und Gruppen an den Kollegen ablesen (dsa.msc).",
		"loesung": "Benutzer j.wolf in der OU Mitarbeiter mit Startkennwort und Änderungspflicht, Gruppen Alle Mitarbeiter und Buchhaltung, Zugangsdaten getrennt übergeben.",
		"richtzeit": 15, "auftrag": "4.1", "status": "spielbar", "geraet": "Admin-PC (Domäne)"},
	{"id": "adm-kennwort-gesperrt", "bereich": "server", "stufe": 1,
		"titel": "„Passwort vergessen, Konto gesperrt“",
		"ursache": "Kennwort nach dem Urlaub vergessen, Konto nach 5 Fehlversuchen gesperrt (Kontosperrungsrichtlinie).",
		"symptom": "Anmeldung: „Das Konto wurde gesperrt“.",
		"signal": "dsa.msc: t.kaiser Status „Gesperrt“",
		"pruefweg": "Identität prüfen, Kontostatus in den Eigenschaften lesen.",
		"loesung": "Kennwort zurücksetzen mit „Kontosperre aufheben“ und Änderungspflicht, Startkennwort persönlich übergeben.",
		"richtzeit": 15, "auftrag": "4.2", "status": "spielbar", "geraet": "Admin-PC (Domäne)"},
	{"id": "adm-offboarding", "bereich": "server", "stufe": 1,
		"titel": "„Mitarbeiterin verlässt die Firma“",
		"ursache": "Routineauftrag: Eine Mitarbeiterin ist ausgeschieden, ihr Konto ist noch aktiv.",
		"symptom": "Kundin bittet, den Zugang von Frau Lorenz zu schließen.",
		"signal": "dsa.msc: s.lorenz aktiv, Gruppen Alle Mitarbeiter und Sekretariat",
		"pruefweg": "Klären: ab wann, was mit Daten und Postfach passiert, Firmengeräte.",
		"loesung": "Deaktivieren (nicht löschen), Kennwort ändern, Gruppen entfernen, OU Ausgeschieden, Übergabe klären.",
		"richtzeit": 20, "auftrag": "4.3", "status": "spielbar", "geraet": "Admin-PC (Domäne)"},
	{"id": "adm-freigabe-gruppe", "bereich": "server", "stufe": 2,
		"titel": "„Kein Zugriff auf den Ordner“",
		"ursache": "Die Mitarbeiterin ist nicht in der Gruppe, die auf der Freigabe NTFS-Rechte hat.",
		"symptom": "„Zugriff verweigert“ auf \\\\SRV-DC01\\Buchhaltung, andere Freigaben gehen.",
		"signal": "NTFS „Ändern“ nur für die Gruppe Buchhaltung; Effektiver Zugriff s.lorenz: kein Zugriff",
		"pruefweg": "fsmgmt.msc /computer=SRV-DC01 > Berechtigungen, Effektiver Zugriff.",
		"loesung": "Benutzer in die passende Gruppe aufnehmen (befristet), neu anmelden lassen, Zugriff prüfen.",
		"richtzeit": 20, "auftrag": "4.4", "status": "spielbar", "geraet": "Admin-PC (Domäne)"},
	{"id": "adm-dns-alt", "bereich": "server", "stufe": 2,
		"titel": "„Intranet nicht erreichbar“",
		"ursache": "Nach dem Serverumzug zeigt der statische DNS-Eintrag intranet noch auf die alte IP-Adresse.",
		"symptom": "Intranet lädt bei allen nicht, Laufwerke und Drucker gehen.",
		"signal": "nslookup intranet: 192.168.50.20 (aus), srv-app01: 192.168.50.21 (antwortet)",
		"pruefweg": "nslookup und ping mit Namen und IP, DNS-Manager (dnsmgmt.msc).",
		"loesung": "Eintrag intranet als Alias auf srv-app01 (oder A auf 192.168.50.21), DNS-Cache leeren, ping testen.",
		"richtzeit": 30, "auftrag": "4.5", "status": "spielbar", "geraet": "Admin-PC (Domäne)"},
	{"id": "adm-cloud-lizenz", "bereich": "server", "stufe": 2,
		"titel": "„Postfach für die neue Kollegin“",
		"ursache": "Alle Cloud-Lizenzen belegt, eine noch beim ausgeschiedenen Mitarbeiter.",
		"symptom": "Neue Mitarbeiterin hat kein Postfach, Lizenzzuweisung schlägt fehl.",
		"signal": "Lizenzen 5 von 5 zugewiesen, p.hahn noch lizenziert",
		"pruefweg": "Admin Center > Lizenzen, Aktive Benutzer.",
		"loesung": "Postfach p.hahn in freigegebenes Postfach umwandeln, Lizenz frei machen und zuweisen, Vollzugriff und Senden als auf buchhaltung@.",
		"richtzeit": 20, "auftrag": "4.6", "status": "spielbar", "geraet": "Admin-PC (Domäne)"},
	{"id": "adm-mdm-gruppe", "bereich": "server", "stufe": 3,
		"titel": "„Neues Notebook ins Firmennetz“",
		"ursache": "Selbst registriertes Notebook ist in keiner Gerätegruppe: Verschlüsselungsprofil und Update-Ring greifen nicht.",
		"symptom": "E-Mail gesperrt: „Ihr Gerät erfüllt nicht die Anforderungen Ihrer Organisation“.",
		"signal": "Gerät nicht konform: Verschlüsselung aus, Fenster OS 11.3; keine Gruppe",
		"pruefweg": "Geräteverwaltung: Details, Richtlinien und Zuweisungen.",
		"loesung": "Gerät in die Gruppe Notebooks, synchronisieren, Wiederherstellungsschlüssel prüfen.",
		"richtzeit": 45, "auftrag": "4.7", "status": "spielbar", "geraet": "Admin-PC (Domäne)"},
	# ---------------------------------------------------------------- Netzwerk
	{"id": "net-dose-nicht-gepatcht", "bereich": "netzwerk", "stufe": 1,
		"titel": "„Kein Internet“",
		"ursache": "Netzwerkdose am Patchpanel nicht auf den Switch rangiert.",
		"symptom": "Kein Link, Netzwerk-LED am PC aus.",
		"signal": "Link-LED aus",
		"pruefweg": "Dose am Patchpanel suchen, Switch-Port und Link-LED prüfen.",
		"loesung": "Patchkabel vom Patchpanel-Port zum Switch stecken.",
		"richtzeit": 15, "auftrag": "", "status": "mechanik"},
	{"id": "net-falsches-vlan", "bereich": "netzwerk", "stufe": 1,
		"titel": "„Internet geht, aber der Server nicht“",
		"ursache": "Dose auf einen Switch-Port im Gäste-VLAN gepatcht.",
		"symptom": "Internet geht, Werkstatt-Server nicht erreichbar.",
		"signal": "IP-Adresse aus dem Gäste-Netz",
		"pruefweg": "IP-Adresse ablesen, VLAN des Switch-Ports prüfen.",
		"loesung": "Auf einen Port im Werkstatt-VLAN umpatchen.",
		"richtzeit": 15, "auftrag": "5.1", "status": "spielbar", "geraet": "Werkstatt-PC (Werkbank 3)"},
]


static func alle() -> Array:
	return FEHLER


static func nach_id(id: String) -> Dictionary:
	for f in FEHLER:
		if f["id"] == id:
			return f
	return {}


static func nach_bereich(bereich: String) -> Array:
	return FEHLER.filter(func(f): return f["bereich"] == bereich)


## Fehler, die Zufallskunden mitbringen dürfen: spielbar und schon aus einem bestandenen
## Pflichtauftrag bekannt (Konzept: nur bekannte Fehlerbilder, auch mehrere zugleich).
static func bekannte() -> Array:
	return FEHLER.filter(func(f): return f["status"] == "spielbar" and f["auftrag"] != "" and Auftraege.bestanden(f["auftrag"]))


## Leere Liste = Katalog in Ordnung; sonst je Problem ein Text.
static func pruefen() -> Array:
	var probleme: Array = []
	var ids := {}
	for f in FEHLER:
		for k in FELDER:
			if not f.has(k):
				probleme.append("%s: Feld %s fehlt" % [f.get("id", "?"), k])
		var id: String = f.get("id", "")
		if ids.has(id):
			probleme.append("%s: doppelte id" % id)
		ids[id] = true
		if not f.get("bereich", "") in BEREICHE:
			probleme.append("%s: unbekannter Bereich" % id)
		if not f.get("status", "") in STATUS:
			probleme.append("%s: unbekannter Status" % id)
		var stufe: int = f.get("stufe", 0)
		if stufe < 1 or stufe > 3:
			probleme.append("%s: Stufe außerhalb 1–3" % id)
		var auftrag: String = f.get("auftrag", "")
		if auftrag != "" and Auftraege.index_von(auftrag) < 0:
			probleme.append("%s: Auftrag %s nicht im Katalog" % [id, auftrag])
	return probleme
