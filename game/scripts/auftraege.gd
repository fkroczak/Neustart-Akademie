class_name Auftraege
extends RefCounted
## Auftragsbuch: Katalog aller Aufträge (Reihenfolge nach Fallkatalog im Konzept, Abschnitt 9)
## und gespeicherter Fortschritt (beste Medaille je Auftrag).
## Ein Auftrag ist freigeschaltet, wenn der vorherige spielbare mindestens mit Bronze bestanden ist
## (Aufträge „in Vorbereitung“ werden übersprungen, sonst bliebe alles dahinter gesperrt).
## Keine Koordinaten; reine Daten und Speicherlogik.

## id, Kapitel, Kundensicht (keine Ursache verraten), Richtzeit in Minuten, spielbar
const KATALOG := [
	{"id": "1.1", "kapitel": 1, "titel": "„Geht nicht an“", "richtzeit": 15, "spielbar": true},
	{"id": "1.2", "kapitel": 1, "titel": "„Geht an, aber kein Bild“", "richtzeit": 15, "spielbar": true},
	{"id": "1.3", "kapitel": 1, "titel": "„Geht kurz an und sofort wieder aus“", "richtzeit": 30, "spielbar": true},
	{"id": "1.4", "kapitel": 1, "titel": "„Piept und startet nicht“", "richtzeit": 30, "spielbar": true},
	{"id": "1.5", "kapitel": 1, "titel": "„Wird zu warm, wird laut, stürzt bei Last ab“", "richtzeit": 45, "spielbar": true},
	{"id": "1.6", "kapitel": 1, "titel": "„Rattert und schleift“", "richtzeit": 30, "spielbar": true},
	{"id": "1.7", "kapitel": 1, "titel": "„Geht manchmal einfach aus“", "richtzeit": 45, "spielbar": true},
	{"id": "1.8", "kapitel": 1, "titel": "„Festplatte wird nicht erkannt“", "richtzeit": 30, "spielbar": true},
	{"id": "1.9", "kapitel": 1, "titel": "„Uhrzeit falsch, BIOS-Meldung beim Start“", "richtzeit": 20, "spielbar": true},
	{"id": "2.1", "kapitel": 2, "titel": "„PC wird immer langsamer, klickt“", "richtzeit": 90, "spielbar": true},
	{"id": "2.2", "kapitel": 2, "titel": "„Zufällige Abstürze“", "richtzeit": 75, "spielbar": true},
	{"id": "2.3", "kapitel": 2, "titel": "„Kein Internet“", "richtzeit": 45, "spielbar": true},
	{"id": "2.4", "kapitel": 2, "titel": "„Nach BIOS-Update startet nichts“", "richtzeit": 45, "spielbar": true},
	{"id": "2.5", "kapitel": 2, "titel": "„Neue Grafikkarte, kein Bild“", "richtzeit": 30, "spielbar": true},
	{"id": "2.6", "kapitel": 2, "titel": "Neuen PC zusammenbauen (Auftrag)", "richtzeit": 120, "spielbar": true},
	{"id": "2.7", "kapitel": 2, "titel": "„Bunte Streifen auf dem Bild“", "richtzeit": 45, "spielbar": true},
	{"id": "2.8", "kapitel": 2, "titel": "„Kein Startlaufwerk gefunden“", "richtzeit": 90, "spielbar": true},
	{"id": "2.9", "kapitel": 2, "titel": "„USB-Buchsen vorne gehen nicht mehr“", "richtzeit": 25, "spielbar": true},
	{"id": "2.10", "kapitel": 2, "titel": "„Nach dem Umzug kein Bild“", "richtzeit": 40, "spielbar": true},
	{"id": "2.11", "kapitel": 2, "titel": "„Geht beim Spielen aus, riecht verbrannt“", "richtzeit": 45, "spielbar": true},
	{"id": "2.12", "kapitel": 2, "titel": "„PC geht nicht mehr an“ – Mainboard tauschen", "richtzeit": 90, "spielbar": true},
	{"id": "2.13", "kapitel": 2, "titel": "„Power-Taste ohne Reaktion“", "richtzeit": 30, "spielbar": true},
	{"id": "3.1", "kapitel": 3, "titel": "„Bluescreen nach SSD-Tausch“", "richtzeit": 30, "spielbar": true},
	{"id": "3.2", "kapitel": 3, "titel": "„Bluescreen beim Spielen“", "richtzeit": 45, "spielbar": true},
	{"id": "3.3", "kapitel": 3, "titel": "„Zufällige Bluescreens“", "richtzeit": 60, "spielbar": true},
	{"id": "3.4", "kapitel": 3, "titel": "„Bluescreen nach Treiber-Update“", "richtzeit": 45, "spielbar": true},
	{"id": "3.5", "kapitel": 3, "titel": "„Bluescreen unter Last“", "richtzeit": 45, "spielbar": true},
	{"id": "3.6", "kapitel": 3, "titel": "„Startet nur noch in die Reparatur“", "richtzeit": 45, "spielbar": true},
	{"id": "3.7", "kapitel": 3, "titel": "„Gerät unbekannt“", "richtzeit": 30, "spielbar": true},
	{"id": "3.8", "kapitel": 3, "titel": "„Vermutlich ein Virus“", "richtzeit": 60, "spielbar": true},
	{"id": "3.9", "kapitel": 3, "titel": "„Laufwerk C: voll, Updates scheitern“", "richtzeit": 30, "spielbar": true},
	{"id": "3.10", "kapitel": 3, "titel": "„Updates gehen nicht mehr“", "richtzeit": 30, "spielbar": true},
	{"id": "3.11", "kapitel": 3, "titel": "„Externe Festplatte wird nicht angezeigt“", "richtzeit": 20, "spielbar": true},
	{"id": "3.12", "kapitel": 3, "titel": "„PC wacht nachts von selbst auf“", "richtzeit": 20, "spielbar": true},
	{"id": "3.13", "kapitel": 3, "titel": "„PC braucht ewig zum Hochfahren“", "richtzeit": 30, "spielbar": true},
	{"id": "3.14", "kapitel": 3, "titel": "„Bestellprogramm startet nicht – DLL fehlt“", "richtzeit": 15, "spielbar": true},
	{"id": "3.15", "kapitel": 3, "titel": "„Uhr geht genau eine Stunde nach“", "richtzeit": 15, "spielbar": true},
	{"id": "3.16", "kapitel": 3, "titel": "„Netzlaufwerk ist nach jedem Neustart weg“", "richtzeit": 15, "spielbar": true},
	{"id": "3.17", "kapitel": 3, "titel": "„Azubi soll keine Admin-Rechte mehr haben“", "richtzeit": 15, "spielbar": true},
	{"id": "3.18", "kapitel": 3, "titel": "„Diagnoseprogramm geht ohne Admin-Rechte nicht mehr“", "richtzeit": 15, "spielbar": true},
	{"id": "3.19", "kapitel": 3, "titel": "„Scans im Ordner verschwinden jeden Mittag“", "richtzeit": 15, "spielbar": true},
	{"id": "3.20", "kapitel": 3, "titel": "„Updates warten trotz Herunterfahren auf Neustart“", "richtzeit": 15, "spielbar": true},
	{"id": "3.21", "kapitel": 3, "titel": "„Scan-Agent startet nicht mehr (Fehler 1068)“", "richtzeit": 15, "spielbar": true},
	{"id": "3.22", "kapitel": 3, "titel": "„ping und ipconfig ‚nicht gefunden‘ nach Update“", "richtzeit": 15, "spielbar": true},
	{"id": "3.23", "kapitel": 3, "titel": "„KronDiag-Weboberfläche startet nicht – Port belegt“", "richtzeit": 15, "spielbar": true},
	{"id": "3.24", "kapitel": 3, "titel": "„Update scheitert mit 0x800f081f“", "richtzeit": 75, "spielbar": true},
	{"id": "3.25", "kapitel": 3, "titel": "„Firmware-Update am verschlüsselten Werkstatt-PC“", "richtzeit": 15, "spielbar": true},
	{"id": "3.26", "kapitel": 3, "titel": "„Remotedesktop auf den Diagnose-PC geht nicht“", "richtzeit": 15, "spielbar": true},
	{"id": "3.27", "kapitel": 3, "titel": "„Konto von Jonas wird jeden Morgen gesperrt“", "richtzeit": 15, "spielbar": true},
	{"id": "3.28", "kapitel": 3, "titel": "„Rechnung.pdf aus der Mail öffnet nicht“", "richtzeit": 25, "spielbar": true},
	{"id": "3.29", "kapitel": 3, "titel": "„Nächtliche Sicherung läuft seit Wochen nicht“", "richtzeit": 15, "spielbar": true},
	{"id": "3.30", "kapitel": 3, "titel": "„Kein Internet mehr, seit das VPN-Programm weg ist“", "richtzeit": 15, "spielbar": true},
	{"id": "3.31", "kapitel": 3, "titel": "„Bei jeder Anmeldung kommt eine Fehlermeldung“", "richtzeit": 15, "spielbar": true},
	{"id": "3.32", "kapitel": 3, "titel": "„Altes Kalkulationsprogramm will .NET 3.5“", "richtzeit": 15, "spielbar": true},
	{"id": "3.33", "kapitel": 3, "titel": "„Fenster-Sicherheit löscht unser Diagnosewerkzeug“", "richtzeit": 15, "spielbar": true},
	{"id": "3.34", "kapitel": 3, "titel": "„Ordner auf D: ist plötzlich beschädigt“", "richtzeit": 25, "spielbar": true},
	{"id": "3.35", "kapitel": 3, "titel": "„Fenster OS meldet: nicht aktiviert“", "richtzeit": 15, "spielbar": true},
	{"id": "3.36", "kapitel": 3, "titel": "„Speichern geht nicht mehr – Speicherort nicht verfügbar“", "richtzeit": 20, "spielbar": true},
	{"id": "3.37", "kapitel": 3, "titel": "„Nicht genügend Arbeitsspeicher – obwohl 16 GB drin sind“", "richtzeit": 20, "spielbar": true},
	{"id": "3.38", "kapitel": 3, "titel": "„Nächtliche Sicherung bricht immer nach einer Viertelstunde ab“", "richtzeit": 15, "spielbar": true},
	{"id": "3.39", "kapitel": 3, "titel": "„Alter Ordner lässt sich nicht löschen – Pfad zu lang“", "richtzeit": 15, "spielbar": true},
	{"id": "3.40", "kapitel": 3, "titel": "„Daten von der alten SSD: Zugriff verweigert“", "richtzeit": 15, "spielbar": true},
	{"id": "3.41", "kapitel": 3, "titel": "„Messadapter geht nach jedem Update nicht mehr“", "richtzeit": 15, "spielbar": true},
	{"id": "3.42", "kapitel": 3, "titel": "„Datei lässt sich nicht löschen – von einem anderen Prozess verwendet“", "richtzeit": 15, "spielbar": true},
	{"id": "3.43", "kapitel": 3, "titel": "„KronDiag-Weboberfläche nur am PC selbst erreichbar“", "richtzeit": 15, "spielbar": true},
	{"id": "3.44", "kapitel": 3, "titel": "„Datei-Explorer stürzt bei jedem Rechtsklick ab“", "richtzeit": 15, "spielbar": true},
	{"id": "3.45", "kapitel": 3, "titel": "„Laufwerk D: ist nach der Neuinstallation gesperrt“", "richtzeit": 15, "spielbar": true},
	{"id": "3.46", "kapitel": 3, "titel": "„Papierkorb ist beschädigt“", "richtzeit": 15, "spielbar": true},
	{"id": "3.47", "kapitel": 3, "titel": "„Versandetiketten zeigen Text statt Barcode“", "richtzeit": 15, "spielbar": true},
	{"id": "3.48", "kapitel": 3, "titel": "„PDF-Lieferscheine öffnen sich als Zeichensalat im Editor“", "richtzeit": 15, "spielbar": true},
	{"id": "3.49", "kapitel": 3, "titel": "„Anmeldung: ‚Ihre PIN ist nicht mehr verfügbar‘“", "richtzeit": 15, "spielbar": true},
	{"id": "3.50", "kapitel": 3, "titel": "„Preisliste vom Lieferanten: Makros wurden blockiert“", "richtzeit": 15, "spielbar": true},
	{"id": "3.51", "kapitel": 3, "titel": "„Neue Scans fehlen im Netzwerkordner – nur an diesem PC“", "richtzeit": 20, "spielbar": true},
	{"id": "3.52", "kapitel": 3, "titel": "„Die Suche findet meine Projektordner nicht mehr“", "richtzeit": 20, "spielbar": true},
	{"id": "3.53", "kapitel": 3, "titel": "„Explorer zeigt keine Vorschaubilder mehr“", "richtzeit": 15, "spielbar": true},
	{"id": "3.54", "kapitel": 3, "titel": "„Werkstatt-PC startet mittags einfach neu“", "richtzeit": 15, "spielbar": true},
	{"id": "3.55", "kapitel": 3, "titel": "„Laufwerk D: ist voll – die Ordner sind aber nur halb so groß“", "richtzeit": 15, "spielbar": true},
	{"id": "3.56", "kapitel": 3, "titel": "„Zeichenprogramm kann nicht mehr in ‚Dokumente‘ speichern“", "richtzeit": 15, "spielbar": true},
	{"id": "3.57", "kapitel": 3, "titel": "„Export-Skript vom Lieferanten läuft nicht“", "richtzeit": 15, "spielbar": true},
	{"id": "3.58", "kapitel": 3, "titel": "„Als Administrator sind die Netzlaufwerke weg“", "richtzeit": 15, "spielbar": true},
	{"id": "3.59", "kapitel": 3, "titel": "„Jeden Vormittag um zehn ist der PC eine Stunde lang zäh“", "richtzeit": 15, "spielbar": true},
	{"id": "3.60", "kapitel": 3, "titel": "„Dasselbe Update installiert sich jeden Tag neu“", "richtzeit": 15, "spielbar": true},
	{"id": "3.61", "kapitel": 3, "titel": "„Kalkulationsprogramm will plötzlich ein Admin-Kennwort“", "richtzeit": 15, "spielbar": true},
	{"id": "4.1", "kapitel": 4, "titel": "„Neue Mitarbeiterin“ (Benutzerkonto)", "richtzeit": 15, "spielbar": true},
	{"id": "4.2", "kapitel": 4, "titel": "„Passwort vergessen, Konto gesperrt“", "richtzeit": 15, "spielbar": true},
	{"id": "4.3", "kapitel": 4, "titel": "„Mitarbeiterin verlässt die Firma“", "richtzeit": 20, "spielbar": true},
	{"id": "4.4", "kapitel": 4, "titel": "„Kein Zugriff auf den Ordner“", "richtzeit": 20, "spielbar": true},
	{"id": "4.5", "kapitel": 4, "titel": "„Intranet nicht erreichbar“", "richtzeit": 30, "spielbar": true},
	{"id": "4.6", "kapitel": 4, "titel": "„Postfach für die neue Kollegin“", "richtzeit": 20, "spielbar": true},
	{"id": "4.7", "kapitel": 4, "titel": "„Neues Notebook ins Firmennetz“", "richtzeit": 45, "spielbar": true},
	{"id": "4.8", "kapitel": 4, "titel": "„Handy gestohlen, Anmeldung will den Code“", "richtzeit": 15, "spielbar": true},
	{"id": "4.9", "kapitel": 4, "titel": "„Neuer Kollege hat kein Laufwerk G:“", "richtzeit": 20, "spielbar": true},
	{"id": "4.10", "kapitel": 4, "titel": "„Ordner für das neue Projektteam“", "richtzeit": 25, "spielbar": true},
	{"id": "4.11", "kapitel": 4, "titel": "„Postfach voll, Mails kommen zurück“", "richtzeit": 20, "spielbar": true},
	{"id": "4.12", "kapitel": 4, "titel": "„Urlaubsvertretung einrichten“", "richtzeit": 20, "spielbar": true},
	{"id": "4.13", "kapitel": 4, "titel": "„Konto wird ständig gesperrt“", "richtzeit": 30, "spielbar": true},
	{"id": "4.14", "kapitel": 4, "titel": "„Neue Adresse für Mandantenanfragen“", "richtzeit": 20, "spielbar": true},
	{"id": "4.15", "kapitel": 4, "titel": "„Datei auf dem Server gelöscht“", "richtzeit": 20, "spielbar": true},
	{"id": "4.16", "kapitel": 4, "titel": "„Besprechungsraum soll im Kalender buchbar sein“", "richtzeit": 20, "spielbar": true},
	{"id": "4.17", "kapitel": 4, "titel": "„Notebook fragt nach dem Wiederherstellungsschlüssel“", "richtzeit": 15, "spielbar": true},
	{"id": "4.18", "kapitel": 4, "titel": "„Neuer Nachname nach der Hochzeit“", "richtzeit": 20, "spielbar": true},
	{"id": "4.19", "kapitel": 4, "titel": "„Kollegin wechselt in die Buchhaltung“", "richtzeit": 20, "spielbar": true},
	{"id": "4.20", "kapitel": 4, "titel": "„Bildschirme sollen sich automatisch sperren“", "richtzeit": 20, "spielbar": true},
	{"id": "4.21", "kapitel": 4, "titel": "„Neues PDF-Programm auf alle Rechner“", "richtzeit": 25, "spielbar": true},
	{"id": "4.22", "kapitel": 4, "titel": "„Wer hat bei uns Admin-Rechte?“", "richtzeit": 20, "spielbar": true},
	{"id": "4.23", "kapitel": 4, "titel": "„Netzlaufwerk weg – Uhr geht falsch“", "richtzeit": 15, "spielbar": true},
	{"id": "4.24", "kapitel": 4, "titel": "„Intranet zeigt eine Sicherheitswarnung“", "richtzeit": 15, "spielbar": true},
	{"id": "4.25", "kapitel": 4, "titel": "„Werkstudentin kann sich nicht mehr anmelden“", "richtzeit": 10, "spielbar": true},
	{"id": "4.26", "kapitel": 4, "titel": "„Neu in der Gruppe – trotzdem Zugriff verweigert“", "richtzeit": 15, "spielbar": true},
	{"id": "4.27", "kapitel": 4, "titel": "„Mails, die ich nie geschrieben habe“", "richtzeit": 15, "spielbar": true},
	{"id": "4.28", "kapitel": 4, "titel": "„Assistentin soll meinen Kalender pflegen“", "richtzeit": 15, "spielbar": true},
	{"id": "4.29", "kapitel": 4, "titel": "„Mitarbeiter fristlos raus – alle Zugänge sperren“", "richtzeit": 20, "spielbar": true},
	{"id": "4.30", "kapitel": 4, "titel": "„Die Versicherung verlangt MFA für alle“", "richtzeit": 15, "spielbar": true},
	{"id": "4.31", "kapitel": 4, "titel": "„Desktop leer, alle Dateien weg“", "richtzeit": 20, "spielbar": true},
	{"id": "4.32", "kapitel": 4, "titel": "„Neuer Farblaser – bei Herrn Kaiser fehlt er“", "richtzeit": 15, "spielbar": true},
	{"id": "4.33", "kapitel": 4, "titel": "„Mails an die neue Adresse kommen zurück“", "richtzeit": 20, "spielbar": true},
	{"id": "4.34", "kapitel": 4, "titel": "„Speichern auf dem Server geht nicht mehr“", "richtzeit": 15, "spielbar": true},
	{"id": "4.35", "kapitel": 4, "titel": "„Antworten aus dem Info-Postfach sieht keiner“", "richtzeit": 15, "spielbar": true},
	{"id": "4.36", "kapitel": 4, "titel": "„Anmeldung geht nicht – Vertrauensstellung fehlgeschlagen“", "richtzeit": 15, "spielbar": true},
	{"id": "4.37", "kapitel": 4, "titel": "„Rechnungen vom Lieferanten kommen nicht mehr an“", "richtzeit": 15, "spielbar": true},
	{"id": "4.38", "kapitel": 4, "titel": "„Steuerberater soll an die Austauschablage“", "richtzeit": 15, "spielbar": true},
	{"id": "4.39", "kapitel": 4, "titel": "„Treiber installieren, aber kein Admin-Kennwort“", "richtzeit": 15, "spielbar": true},
	{"id": "4.40", "kapitel": 4, "titel": "„Warnung: viele fehlgeschlagene Anmeldungen“", "richtzeit": 20, "spielbar": true},
	{"id": "4.41", "kapitel": 4, "titel": "„Versicherung verlangt: inaktive Konten sperren“", "richtzeit": 15, "spielbar": true},
	{"id": "4.42", "kapitel": 4, "titel": "„Mandantenliste gesperrt – Kollege ist krank“", "richtzeit": 10, "spielbar": true},
	{"id": "4.43", "kapitel": 4, "titel": "„Neuer Empfangs-PC soll in die Domäne“", "richtzeit": 15, "spielbar": true},
	{"id": "4.44", "kapitel": 4, "titel": "„Versicherung verlangt Kennwörter mit 14 Zeichen“", "richtzeit": 15, "spielbar": true},
	{"id": "4.45", "kapitel": 4, "titel": "„Aushilfe soll sich nur am Empfangs-PC anmelden dürfen“", "richtzeit": 15, "spielbar": true},
	{"id": "4.46", "kapitel": 4, "titel": "„Ordner, die man nicht öffnen darf, sollen unsichtbar sein“", "richtzeit": 15, "spielbar": true},
	{"id": "4.47", "kapitel": 4, "titel": "„Drucker im Sekretariat ist jeden Montag weg“", "richtzeit": 15, "spielbar": true},
	{"id": "4.48", "kapitel": 4, "titel": "„Projektordner Neubau – Rechte nach Konzept“", "richtzeit": 15, "spielbar": true},
	{"id": "4.49", "kapitel": 4, "titel": "„Scans vom Kopierer kommen nicht mehr an“", "richtzeit": 20, "spielbar": true},
	{"id": "4.50", "kapitel": 4, "titel": "„Webseiten gehen nicht, Intranet schon“", "richtzeit": 15, "spielbar": true},
	{"id": "4.51", "kapitel": 4, "titel": "„Versicherung: Kennwörter dürfen nicht ewig gelten“", "richtzeit": 15, "spielbar": true},
	{"id": "4.52", "kapitel": 4, "titel": "„Azubi darf sich nur zu Arbeitszeiten anmelden“", "richtzeit": 15, "spielbar": true},
	{"id": "4.53", "kapitel": 4, "titel": "„Konto aus Versehen gelöscht“", "richtzeit": 15, "spielbar": true},
	{"id": "4.54", "kapitel": 4, "titel": "„Drei Azubis fangen am 2. Januar an“", "richtzeit": 20, "spielbar": true},
	{"id": "4.55", "kapitel": 4, "titel": "„Admin-Konten sollen 16-stellige Kennwörter haben“", "richtzeit": 20, "spielbar": true},
	{"id": "4.56", "kapitel": 4, "titel": "„Kennwort gestern geändert – heute darf ich nicht schon wieder“", "richtzeit": 15, "spielbar": true},
	{"id": "4.57", "kapitel": 4, "titel": "„Neuer Kollege fehlt im Adressbuch“", "richtzeit": 15, "spielbar": true},
	{"id": "4.58", "kapitel": 4, "titel": "„Info-Postfach taucht in Outlook nicht auf“", "richtzeit": 15, "spielbar": true},
	{"id": "4.59", "kapitel": 4, "titel": "„Benutzer in Wolke 365 aus Versehen gelöscht“", "richtzeit": 15, "spielbar": true},
	{"id": "4.60", "kapitel": 4, "titel": "„Sekretariat soll Kennwörter zurücksetzen dürfen“", "richtzeit": 20, "spielbar": true},
	{"id": "4.61", "kapitel": 4, "titel": "„Neuer Kollege: Office-Programme sagen ‚nicht lizenziert‘“", "richtzeit": 15, "spielbar": true},
	{"id": "4.62", "kapitel": 4, "titel": "„Neuer Kollege hat kein Laufwerk H:“", "richtzeit": 15, "spielbar": true},
	{"id": "4.63", "kapitel": 4, "titel": "„Alte Computerkonten aufräumen – Schlüssel behalten“", "richtzeit": 15, "spielbar": true},
	{"id": "4.64", "kapitel": 4, "titel": "„Neue Kollegin fehlt in ‚Alle Mitarbeiter‘“", "richtzeit": 20, "spielbar": true},
	{"id": "4.65", "kapitel": 4, "titel": "„Unsere Mails landen beim Steuerberater im Spam“", "richtzeit": 20, "spielbar": true},
	{"id": "4.66", "kapitel": 4, "titel": "„Fernwartung landet jedes zweite Mal am falschen PC“", "richtzeit": 15, "spielbar": true},
	{"id": "4.67", "kapitel": 4, "titel": "„Assistentin soll im Auftrag der Chefin senden“", "richtzeit": 15, "spielbar": true},
	{"id": "4.68", "kapitel": 4, "titel": "„Wichtige Mail gelöscht – auch aus ‚Gelöschte Elemente‘“", "richtzeit": 15, "spielbar": true},
	{"id": "4.69", "kapitel": 4, "titel": "„Pläne vom Architekten kommen nicht an“", "richtzeit": 15, "spielbar": true},
	{"id": "4.70", "kapitel": 4, "titel": "„Neue Kollegin: Ordner auf Englisch, Termine eine Stunde falsch“", "richtzeit": 15, "spielbar": true},
	{"id": "4.71", "kapitel": 4, "titel": "„Projektgruppe Neubau: Niemand kann neue Leute aufnehmen“", "richtzeit": 15, "spielbar": true},
	{"id": "4.72", "kapitel": 4, "titel": "„Anwalt geht in Rente – seine Mails müssen sechs Jahre bleiben“", "richtzeit": 15, "spielbar": true},
	{"id": "4.73", "kapitel": 4, "titel": "„Freie Übersetzerin soll die Mails an den Mandantenverteiler bekommen“", "richtzeit": 15, "spielbar": true},
	{"id": "4.74", "kapitel": 4, "titel": "„Terminplanung zeigt bei allen nur ‚Keine Informationen‘“", "richtzeit": 15, "spielbar": true},
	{"id": "4.75", "kapitel": 4, "titel": "„Datenschutz: An den Arbeitsplätzen keine USB-Sticks mehr“", "richtzeit": 15, "spielbar": true},
	{"id": "4.76", "kapitel": 4, "titel": "„Neuer Buchhaltungs-PC sperrt sich nicht von selbst“", "richtzeit": 25, "spielbar": true},
	{"id": "4.77", "kapitel": 4, "titel": "„Datenschutz: Leitet jemand Firmenmails nach außen weiter?“", "richtzeit": 15, "spielbar": true},
	{"id": "4.78", "kapitel": 4, "titel": "„Mandanten bekommen Mails von einer komischen Adresse“", "richtzeit": 15, "spielbar": true},
	{"id": "4.79", "kapitel": 4, "titel": "„Frau Hahn soll selbst Leute in die Buchhaltungsgruppe aufnehmen“", "richtzeit": 15, "spielbar": true},
	{"id": "4.80", "kapitel": 4, "titel": "„Pflichtangaben fehlen in Mails vom Handy“", "richtzeit": 15, "spielbar": true},
	{"id": "4.81", "kapitel": 4, "titel": "„Mails vom wichtigsten Mandanten landen im Junk-Ordner“", "richtzeit": 15, "spielbar": true},
	{"id": "4.82", "kapitel": 4, "titel": "„Frau Lange ist weg – Mandanten schreiben ins Leere“", "richtzeit": 15, "spielbar": true},
	{"id": "4.83", "kapitel": 4, "titel": "„Mandantenordner lässt sich nicht nach außen teilen“", "richtzeit": 15, "spielbar": true},
	{"id": "4.84", "kapitel": 4, "titel": "„Kopierer schickt keine Scans mehr per Mail“", "richtzeit": 15, "spielbar": true},
	{"id": "5.1", "kapitel": 5, "titel": "„Internet ja, Server nein“", "richtzeit": 15, "spielbar": true},
	{"id": "5.2", "kapitel": 5, "titel": "„Netz ist plötzlich langsam“", "richtzeit": 25, "spielbar": true},
	{"id": "5.3", "kapitel": 5, "titel": "„Keine IP-Adresse (169.254…)“", "richtzeit": 25, "spielbar": true},
	{"id": "5.4", "kapitel": 5, "titel": "„Das ganze Netz steht“", "richtzeit": 30, "spielbar": true},
	{"id": "5.5", "kapitel": 5, "titel": "„Neuer PC hat kein Netz (IP-Konflikt)“", "richtzeit": 20, "spielbar": true},
	{"id": "5.6", "kapitel": 5, "titel": "„Keine Webseite, aber Ping auf IP geht“", "richtzeit": 20, "spielbar": true},
	{"id": "5.7", "kapitel": 5, "titel": "„Neuer PC, Dose tot“", "richtzeit": 25, "spielbar": true},
	{"id": "5.8", "kapitel": 5, "titel": "„Server ja, Internet nein“", "richtzeit": 25, "spielbar": true},
	{"id": "5.9", "kapitel": 5, "titel": "„PC hat plötzlich eine 192.168.178er-Adresse“", "richtzeit": 20, "spielbar": true},
	{"id": "5.10", "kapitel": 5, "titel": "„Neuer Platz im Netz quälend langsam“", "richtzeit": 25, "spielbar": true},
	{"id": "5.11", "kapitel": 5, "titel": "„Neue Dose für Werkbank 3 auflegen“", "richtzeit": 25, "spielbar": true},
	{"id": "5.12", "kapitel": 5, "titel": "„Nur dieser PC findet fs01 nicht“", "richtzeit": 20, "spielbar": true},
	{"id": "5.13", "kapitel": 5, "titel": "„Ping geht, aber keine Webseite lädt“", "richtzeit": 15, "spielbar": true},
	{"id": "5.14", "kapitel": 5, "titel": "„fs01 nur mit vollem Namen erreichbar“", "richtzeit": 15, "spielbar": true},
	{"id": "5.15", "kapitel": 5, "titel": "„Etiketten-Ordner von den anderen PCs aus nicht erreichbar“", "richtzeit": 15, "spielbar": true},
	{"id": "5.16", "kapitel": 5, "titel": "„Archiv-NAS vom neuen PC aus nicht erreichbar“", "richtzeit": 15, "spielbar": true},
	{"id": "5.17", "kapitel": 5, "titel": "„Etikettendrucker: Ping geht, Drucken nicht“", "richtzeit": 15, "spielbar": true},
	{"id": "5.18", "kapitel": 5, "titel": "„Große Dateien kommen nie auf dem Server an“", "richtzeit": 15, "spielbar": true},
	{"id": "5.19", "kapitel": 5, "titel": "„Nur dieser PC erreicht das Geräte-Netz nicht“", "richtzeit": 15, "spielbar": true},
	{"id": "5.20", "kapitel": 5, "titel": "„Gäste-WLAN kommt an unseren Server“", "richtzeit": 15, "spielbar": true},
	{"id": "5.21", "kapitel": 5, "titel": "„Werkbank 2 hat seit gestern kein Netz“", "richtzeit": 15, "spielbar": true},
	{"id": "5.22", "kapitel": 5, "titel": "„Neuer Access Point im Lager bleibt dunkel“", "richtzeit": 20, "spielbar": true},
	{"id": "5.23", "kapitel": 5, "titel": "„Netz am Werkstatt-PC bricht alle paar Minuten kurz ab“", "richtzeit": 20, "spielbar": true},
	{"id": "5.24", "kapitel": 5, "titel": "„Neuer Drucker – nur der Werkstatt-PC erreicht ihn nicht“", "richtzeit": 15, "spielbar": true},
	{"id": "5.25", "kapitel": 5, "titel": "„Seit dem USB-Netzwerkadapter erreicht der PC das Geräte-Netz nicht“", "richtzeit": 15, "spielbar": true},
	{"id": "5.26", "kapitel": 5, "titel": "„Neues Zeiterfassungsterminal im Lager – welcher Switch-Port?“", "richtzeit": 15, "spielbar": true},
	{"id": "5.27", "kapitel": 5, "titel": "„Neue Hofkameras bekommen keine Adresse“", "richtzeit": 15, "spielbar": true},
	{"id": "5.28", "kapitel": 5, "titel": "„Neues NAS nur per IP-Adresse erreichbar“", "richtzeit": 15, "spielbar": true},
	{"id": "5.29", "kapitel": 5, "titel": "„Fernwartung auf den Kamera-Rekorder geht nicht mehr“", "richtzeit": 15, "spielbar": true},
	{"id": "5.30", "kapitel": 5, "titel": "„Gäste-WLAN verbunden, aber keine Webseite lädt“", "richtzeit": 15, "spielbar": true},
	{"id": "5.31", "kapitel": 5, "titel": "„Neuer Lager-Switch: Lager-PC ohne Netz, Terminal geht“", "richtzeit": 15, "spielbar": true},
	{"id": "5.32", "kapitel": 5, "titel": "„Seit dem Lager-Umbau ist das ganze Netz zäh“", "richtzeit": 15, "spielbar": true},
	{"id": "5.33", "kapitel": 5, "titel": "„Nach dem Switch-Tausch zeigen die Telefone ‚Kein Dienst‘“", "richtzeit": 15, "spielbar": true},
	{"id": "5.34", "kapitel": 5, "titel": "„Monitoring zeigt den Switch als ausgefallen“", "richtzeit": 15, "spielbar": true},
	{"id": "5.35", "kapitel": 5, "titel": "„Switch-Protokoll zeigt das Jahr 1993“", "richtzeit": 20, "spielbar": true},
	{"id": "5.36", "kapitel": 5, "titel": "„Zweites Kabel zum Lager bringt keinen Gewinn“", "richtzeit": 15, "spielbar": true},
	{"id": "5.37", "kapitel": 5, "titel": "„Besprechungsraum: Intern geht alles, Internet nicht“", "richtzeit": 15, "spielbar": true},
	{"id": "5.38", "kapitel": 5, "titel": "„Handscanner im Lager verlieren ständig das WLAN“", "richtzeit": 25, "spielbar": true},
	{"id": "5.39", "kapitel": 5, "titel": "„Webseiten laden zäh, manchmal gar nicht“", "richtzeit": 15, "spielbar": true},
	{"id": "5.40", "kapitel": 5, "titel": "„Lager-PC verliert alle paar Minuten das Netz“", "richtzeit": 20, "spielbar": true},
	{"id": "5.41", "kapitel": 5, "titel": "„Neuer Empfangs-PC: Zeiterfassung meldet ‚Server nicht erreichbar‘“", "richtzeit": 15, "spielbar": true},
	{"id": "5.42", "kapitel": 5, "titel": "„Empfang komplett ohne Netz – seit dem kleinen Switch unter dem Tisch“", "richtzeit": 20, "spielbar": true},
	{"id": "5.43", "kapitel": 5, "titel": "„Gäste bekommen im WLAN keine Verbindung mehr“", "richtzeit": 15, "spielbar": true},
	{"id": "5.44", "kapitel": 5, "titel": "„Dose WB3-3: Link-LED leuchtet, aber kein Netz“", "richtzeit": 15, "spielbar": true},
	{"id": "5.45", "kapitel": 5, "titel": "„Lager-PC fliegt jeden Morgen aus dem Netz“", "richtzeit": 25, "spielbar": true},
	{"id": "5.46", "kapitel": 5, "titel": "„Nach dem Firewall-Tausch holen sich die Telefone keine Konfiguration“", "richtzeit": 15, "spielbar": true},
	{"id": "5.47", "kapitel": 5, "titel": "„Seit das Telefon dazwischen hängt, ist die Dose tot“", "richtzeit": 15, "spielbar": true},
	{"id": "5.48", "kapitel": 5, "titel": "„Neuer Lager-Switch ist im Monitoring rot“", "richtzeit": 15, "spielbar": true},
	{"id": "5.49", "kapitel": 5, "titel": "„Werkhalle: Neue PCs bekommen keine Adresse“", "richtzeit": 15, "spielbar": true},
	{"id": "5.50", "kapitel": 5, "titel": "„Telefonate sind abgehackt, sobald die Cloud-Sicherung läuft“", "richtzeit": 20, "spielbar": true},
	{"id": "5.51", "kapitel": 5, "titel": "„Seit den Infobildschirmen ist das WLAN quälend langsam“", "richtzeit": 20, "spielbar": true},
	{"id": "6.1", "kapitel": 6, "titel": "„Drucker druckt nicht mehr“", "richtzeit": 20, "spielbar": true},
	{"id": "6.2", "kapitel": 6, "titel": "„Zweiter Monitor bleibt schwarz“", "richtzeit": 15, "spielbar": true},
	{"id": "6.3", "kapitel": 6, "titel": "„Scannen in den Ordner geht nicht“", "richtzeit": 20, "spielbar": true},
	{"id": "6.4", "kapitel": 6, "titel": "„Tastatur schreibt z statt y“", "richtzeit": 15, "spielbar": true},
	{"id": "6.5", "kapitel": 6, "titel": "„Druckauftrag hängt, nichts kommt raus“", "richtzeit": 20, "spielbar": true},
	{"id": "6.6", "kapitel": 6, "titel": "„Im Online-Termin hört mich keiner“", "richtzeit": 15, "spielbar": true},
	{"id": "6.7", "kapitel": 6, "titel": "„Drucker druckt nur wirre Zeichen“", "richtzeit": 15, "spielbar": true},
	{"id": "6.8", "kapitel": 6, "titel": "„Dockingstation lädt das Notebook nicht“", "richtzeit": 20, "spielbar": false},
	{"id": "6.9", "kapitel": 6, "titel": "„Bild ist unscharf und flimmert“", "richtzeit": 15, "spielbar": true},
	{"id": "6.10", "kapitel": 6, "titel": "„Neuer Mini-PC, Monitor bleibt schwarz“", "richtzeit": 15, "spielbar": true},
	{"id": "6.11", "kapitel": 6, "titel": "„Ausdrucke haben Punkte im gleichen Abstand“", "richtzeit": 15, "spielbar": true},
	{"id": "6.12", "kapitel": 6, "titel": "„Bildschirm dunkel, aber der PC läuft“", "richtzeit": 15, "spielbar": true},
	{"id": "6.13", "kapitel": 6, "titel": "„Bildschirm wird immer wieder kurz schwarz“", "richtzeit": 25, "spielbar": true},
	{"id": "6.14", "kapitel": 6, "titel": "„Ausdrucke landen als PDF-Datei“", "richtzeit": 15, "spielbar": true},
	{"id": "6.15", "kapitel": 6, "titel": "„Einige Tasten gehen nicht mehr“", "richtzeit": 12, "spielbar": true},
	{"id": "6.16", "kapitel": 6, "titel": "„Drucker will Papier, das wir nicht haben“", "richtzeit": 15, "spielbar": true},
	{"id": "6.17", "kapitel": 6, "titel": "„USB-Stick ist schreibgeschützt“", "richtzeit": 15, "spielbar": true},
	{"id": "6.18", "kapitel": 6, "titel": "„SD-Kartenleser wird nicht mehr erkannt“", "richtzeit": 15, "spielbar": true},
	{"id": "6.19", "kapitel": 6, "titel": "„Drucker druckt nur noch einseitig“", "richtzeit": 15, "spielbar": true},
	{"id": "6.20", "kapitel": 6, "titel": "„Barcode-Scanner schreibt falsche Zeichen“", "richtzeit": 15, "spielbar": true},
	{"id": "6.21", "kapitel": 6, "titel": "„Funkmaus springt und hakt – aber nur manchmal“", "richtzeit": 15, "spielbar": true},
	{"id": "6.22", "kapitel": 6, "titel": "„Etikettendrucker lässt nach dem Rollenwechsel jedes zweite Etikett leer“", "richtzeit": 15, "spielbar": true},
	{"id": "6.23", "kapitel": 6, "titel": "„Sicherungsplatte trennt sich mitten in der Sicherung“", "richtzeit": 20, "spielbar": true},
	{"id": "6.24", "kapitel": 6, "titel": "„Ziffernblock geht bei der Anmeldung nie“", "richtzeit": 15, "spielbar": true},
	{"id": "6.25", "kapitel": 6, "titel": "„Scans per E-Mail kommen nicht an“", "richtzeit": 15, "spielbar": true},
	{"id": "6.26", "kapitel": 6, "titel": "„Scanner zieht mehrere Blätter auf einmal ein“", "richtzeit": 25, "spielbar": true},
	{"id": "6.27", "kapitel": 6, "titel": "„Maus macht Doppelklick statt Einfachklick“", "richtzeit": 15, "spielbar": true},
	{"id": "6.28", "kapitel": 6, "titel": "„Etikettendrucker druckt einen weißen Strich durch alle Barcodes“", "richtzeit": 20, "spielbar": true},
	{"id": "6.29", "kapitel": 6, "titel": "„Lautsprecher am Empfang brummen ständig“", "richtzeit": 15, "spielbar": true},
	{"id": "6.30", "kapitel": 6, "titel": "„Im Videotermin laufen dunkle Streifen durchs Bild“", "richtzeit": 15, "spielbar": true},
	{"id": "6.31", "kapitel": 6, "titel": "„Neuer Monitor: alles blass, Schwarz ist grau“", "richtzeit": 15, "spielbar": true},
	{"id": "6.32", "kapitel": 6, "titel": "„Rechnungen kommen auf Normalpapier statt auf dem Briefbogen“", "richtzeit": 15, "spielbar": true},
	{"id": "6.33", "kapitel": 6, "titel": "„Monitor bleibt nach der Mittagspause schwarz“", "richtzeit": 15, "spielbar": true},
	{"id": "6.34", "kapitel": 6, "titel": "„Beim Kundenvortrag sieht der Beamer meine Notizen“", "richtzeit": 15, "spielbar": true},
	{"id": "6.35", "kapitel": 6, "titel": "„Neuer Toner drin – Drucker druckt nur leere Seiten“", "richtzeit": 15, "spielbar": true},
	{"id": "6.36", "kapitel": 6, "titel": "„Videotermin: ‚Kamera wird von einer anderen App verwendet‘“", "richtzeit": 15, "spielbar": true},
	{"id": "6.37", "kapitel": 6, "titel": "„Auf jeder Rechnung steht quer ‚ENTWURF‘“", "richtzeit": 15, "spielbar": true},
	{"id": "6.38", "kapitel": 6, "titel": "„Maus verschwindet am falschen Bildschirmrand“", "richtzeit": 15, "spielbar": true},
	{"id": "6.39", "kapitel": 6, "titel": "„Gespräche kommen aus den Lautsprechern statt aus dem Headset“", "richtzeit": 15, "spielbar": true},
	{"id": "6.40", "kapitel": 6, "titel": "„USB-Stick vom Kunden taucht nur an diesem PC nicht auf“", "richtzeit": 15, "spielbar": true},
	{"id": "6.41", "kapitel": 6, "titel": "„Unterschrift auf dem Touchmonitor landet auf dem anderen Bildschirm“", "richtzeit": 15, "spielbar": true},
	{"id": "6.42", "kapitel": 6, "titel": "„Fußschalter fürs Diktat geht nach der Mittagspause nicht mehr“", "richtzeit": 15, "spielbar": true},
	{"id": "7.1", "kapitel": 7, "titel": "„Server meldet defektes Laufwerk“", "richtzeit": 60, "spielbar": true},
	{"id": "7.2", "kapitel": 7, "titel": "„Ersatzplatte wird nicht übernommen“", "richtzeit": 45, "spielbar": true},
	{"id": "7.3", "kapitel": 7, "titel": "„Server startet nach RAM-Aufrüstung nicht“", "richtzeit": 40, "spielbar": true},
	{"id": "7.4", "kapitel": 7, "titel": "„Server meldet Lüfterfehler“", "richtzeit": 30, "spielbar": true},
	{"id": "7.5", "kapitel": 7, "titel": "„Datensicherung schlägt seit Tagen fehl“", "richtzeit": 60, "spielbar": true},
	{"id": "7.6", "kapitel": 7, "titel": "„Server schreibt plötzlich langsam“", "richtzeit": 30, "spielbar": true},
	{"id": "7.7", "kapitel": 7, "titel": "„USV piept – Batterie ersetzen“", "richtzeit": 15, "spielbar": true},
	{"id": "7.8", "kapitel": 7, "titel": "„Netzteil-Redundanz verloren“", "richtzeit": 20, "spielbar": true},
	{"id": "7.9", "kapitel": 7, "titel": "„Neuen Server ins Rack einbauen“", "richtzeit": 45, "spielbar": true},
	{"id": "7.10", "kapitel": 7, "titel": "„Serverraum wird zu warm“", "richtzeit": 30, "spielbar": true},
	{"id": "8.1", "kapitel": 8, "titel": "„Alle Dateien auf dem Server heißen .skrypt“", "richtzeit": 90, "spielbar": true},
	{"id": "8.2", "kapitel": 8, "titel": "„Server fs01 ist aus – keiner kann arbeiten“", "richtzeit": 60, "spielbar": true},
]

const KAPITEL := {1: "Kapitel 1 – Hardware-Grundlagen", 2: "Kapitel 2 – Diagnose & Komponententausch", 3: "Kapitel 3 – Betriebssystem & Software",
	4: "Kapitel 4 – Benutzer & Domäne (Administration)",
	5: "Kapitel 5 – Netzwerk-Fehlersuche", 6: "Kapitel 6 – Peripherie & Arbeitsplatz",
	7: "Kapitel 7 – Server", 8: "Kapitel 8 – Notfalltage"}
const RANG := {"keine": 0, "bronze": 1, "silber": 2, "gold": 3}

## Speicherort; Tests setzen einen eigenen Pfad, damit der echte Spielstand unberührt bleibt.
static var pfad := "user://fortschritt.cfg"


static func index_von(id: String) -> int:
	for i in KATALOG.size():
		if KATALOG[i]["id"] == id:
			return i
	return -1


## Beste erreichte Medaille ("gold", "silber", "bronze", "keine") oder "" für nie abgeschlossen.
static func medaille(id: String) -> String:
	var cfg := ConfigFile.new()
	if cfg.load(pfad) != OK:
		return ""
	return str(cfg.get_value("medaillen", id, ""))


static func bestanden(id: String) -> bool:
	return RANG.get(medaille(id), 0) >= RANG["bronze"]


static func freigeschaltet(id: String) -> bool:
	var i := index_von(id)
	if i <= 0:
		return i == 0
	var v := vorgaenger(id)
	return v == "" or bestanden(v)


## Vorheriger spielbarer Auftrag ("" = keiner).
static func vorgaenger(id: String) -> String:
	var i := index_von(id) - 1
	while i >= 0 and not KATALOG[i]["spielbar"]:
		i -= 1
	return KATALOG[i]["id"] if i >= 0 else ""


## Ergebnis eintragen; eine bessere frühere Medaille bleibt erhalten.
static func eintragen(id: String, medal: String) -> void:
	var cfg := ConfigFile.new()
	cfg.load(pfad)
	var alt: String = str(cfg.get_value("medaillen", id, ""))
	if alt != "" and RANG.get(alt, 0) >= RANG.get(medal, 0):
		return
	cfg.set_value("medaillen", id, medal)
	cfg.save(pfad)


static func zuruecksetzen() -> void:
	if FileAccess.file_exists(pfad):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(pfad))
