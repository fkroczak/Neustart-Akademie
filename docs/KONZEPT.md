# Neustart-Akademie – Spielkonzept v0.1

> 3D-Lernspiel aus der Egoperspektive: Du arbeitest im Level-1-Support eines kleinen IT-Systemhauses.
> Laufkundschaft kommt mit echten Problemen an den Tresen – du diagnostizierst, reparierst, testest und dokumentierst.

---

## 1. Vision in einem Satz

**Der Berufsalltag von Fachinformatiker:innen Systemintegration und IT-Systemelektroniker:innen als Spiel:** realistische Hardware, realistische Fehlerbilder, realistische Arbeitszeiten – belohnt wird nicht nur *dass* repariert wurde, sondern *wie sauber, wie geprüft und wie effizient*.

### Zielgruppen

| Gruppe | Nutzen |
|---|---|
| Azubis FISI / IT-Systemelektronik (1.–2. Lehrjahr) | Praxis üben, bevor man am Kundengerät steht |
| Umschüler:innen / Quereinsteiger:innen („Neustart“) | Strukturierter Einstieg ohne Material- und Schadensrisiko |
| Berufsschulen / Ausbildungsbetriebe | Einsatz im Unterricht, nachvollziehbare Bewertung |
| Technik-Interessierte | Spaß an „PC-Doktor“-Gameplay |

### Leitprinzipien

1. **Ehrlich statt beliebig:** Stecker, Ports, Beep-Codes, Stop-Codes und Arbeitsabläufe sind fachlich korrekt. Die Grafik darf stilisiert sein, die Technik nicht.
2. **Methode vor Glück:** Wer systematisch prüft (Sichtprüfung → Strom → POST → Bild → OS), ist schneller als wer wahllos Teile tauscht.
3. **Prüfen gehört zur Reparatur:** Ohne Funktionstest gibt es maximal Bronze.
4. **Fehler sind erlaubt – aber sie kosten:** ESD-Schäden, falsche Teile, Reklamationen wirken sich auf Ruf und Kasse aus, nicht auf einen „Game Over“-Bildschirm.

---

## 2. Spielwelt: Das Systemhaus

Klein und überschaubar, wächst mit dem Fortschritt mit.

```
+---------------------------------------------------------------+
|  LAGER / ERSATZTEILE   |   WERKSTATT                          |
|  (Regal, Teilekisten,  |   [Werkbank 1]  [Werkbank 2*]        |
|   Bestellterminal)     |   ESD-Matte, Monitore, Netzteil-     |
|                        |   leiste, Werkzeugwand               |
|------------------------+--------------------------------------|
|  SERVERRAUM* (Rack)    |   TRESEN / KUNDENBEREICH             |
|                        |   Ticket-PC, Kasse, Annahmeregal     |
+---------------------------------------------------------------+
                         * wird später freigeschaltet
```

| Bereich | Funktion |
|---|---|
| **Tresen** | Kundengespräch, Fehleraufnahme, Ticket anlegen, Gerät annehmen, Übergabe & Abrechnung |
| **Werkbank** | Hauptarbeitsplatz: Gerät aufstellen, verkabeln, öffnen, testen |
| **Werkzeugwand** | Alle gekauften Werkzeuge hängen sichtbar – Fortschritt wird physisch erlebbar |
| **Lager** | Ersatzteile (Lüfter, RAM, SSDs, Kabel, Netzteile), Bestellung mit Lieferzeit |
| **Ticket-PC** | Ticket-Dokumentation, Wissensdatenbank (Handbücher, Beep-Code-Tabellen, Datenblätter) |
| **Serverraum** | Späteres Kapitel: Rack-Server, USV, Switch, Patchfeld |

### Die Werkbank (Startausstattung)

- **ESD-Matte** (ab Werkzeugstufe 2 mit Erdungsanschluss – Start: normale Gummimatte)
- **Mehrfachsteckdose** mit Schalter
- **3 Monitore mit unterschiedlichen Eingängen** – bewusst gemischt, damit Port-Wahl ein Lerninhalt ist:

| Monitor | Eingänge | Lernziel |
|---|---|---|
| „Altgerät“ 19" 4:3 | VGA (D-Sub), DVI-D | Analog vs. digital, Adapter-Grenzen (DVI-D → VGA geht *nicht* passiv) |
| Office 24" | HDMI, DisplayPort | Standard-Fall, Hotplug |
| Modern 27" | USB-C (DP-Alt-Mode, PD), HDMI, DP | USB-C ist nicht gleich USB-C |

- **Kabelkiste:** Kaltgerätekabel (C13), HDMI, DP, DVI, VGA, USB-C, Netzwerkpatchkabel, ein paar *defekte* Kabel (später relevant)
- **USB-Tastatur, USB-Maus**, eine **PS/2-Tastatur** in der Schublade (für Altgeräte)

---

## 3. Kern-Spielschleife

```mermaid
flowchart LR
    A[Kunde kommt an den Tresen] --> B[Gespräch & Fehleraufnahme]
    B --> C[Ticket anlegen / Gerät annehmen]
    C --> D[Werkbank: Sichtprüfung & Diagnose]
    D --> E[Reparatur]
    E --> F[Funktionstest]
    F --> G[Dokumentation im Ticket]
    G --> H[Übergabe & Abrechnung]
    H --> I[Medaille, XP, Geld, Ruf]
    I --> J[Werkzeug kaufen / Skill freischalten]
    J --> A
```

Längerfristige Schleife: **Geld → Werkzeuge & Teile → neue Fallarten → schwierigere Kunden → mehr Geld & Ruf → neue Räume (Serverraum).**

---

## 4. Steuerung & Interaktion

### Egoperspektive

| Aktion | Maus/Tastatur | Gamepad |
|---|---|---|
| Bewegen | WASD | Linker Stick |
| Umsehen | Maus | Rechter Stick |
| Interagieren / greifen | Linksklick | RT |
| Objekt drehen (in der Hand) | Rechtsklick halten + Maus | LT + Rechter Stick |
| Inspektionsmodus (Nahansicht) | F | Y |
| Werkzeug-Rad | Tab (halten) | LB |
| Taschenlampe | T | D-Pad oben |
| Ticket / Notizen | N | Select |

### Drei Interaktionsebenen

1. **Raum-Ebene:** Laufen, Gerät vom Tresen zur Werkbank tragen, Werkzeug von der Wand nehmen.
2. **Werkbank-Ebene:** Kamera rastet vor der Werkbank ein (optional, abschaltbar). Gerät drehen (Front/Rückseite/Seite), Kabel ziehen und stecken.
3. **Inspektions-Ebene:** Nahansicht auf ein Bauteil – Beschriftungen lesbar, Stecker-Sitz erkennbar, Staub sichtbar, Kondensatoren prüfbar.

### Kabel-Mechanik (Herzstück)

Kabel sind **physikalisch simulierte Seile** (Verlet-/Rope-Simulation, einfach gehalten): Sie hängen durch, verheddern sich, haben eine begrenzte Länge. Das macht das Verkabeln haptisch und ermöglicht einen eigenen Bonus-Bereich „Kabelmanagement“.

**Stecker-Zustände** – jeder Steckkontakt kennt mehr als „drin/nicht drin“:

| Zustand | Erkennbar durch | Wirkung |
|---|---|---|
| `getrennt` | offensichtlich | kein Kontakt |
| `lose / halb gesteckt` | Inspektionsmodus: Spalt sichtbar, Stecker wackelt | kein oder **intermittierender** Kontakt |
| `korrekt gesteckt` | bündig, ggf. Rastnase eingerastet (Klick-Sound) | Kontakt |
| `falsch / mit Gewalt` | rote Markierung, Knack-Sound | Bauteil beschädigt (Kosten, Ruf) |

Codierte Stecker (24-Pin-ATX, EPS-8-Pin vs. PCIe-8-Pin, SATA, 12V-2x6) lassen sich **nur in der richtigen Ausrichtung** einsetzen. Wer drückt, obwohl es klemmt, riskiert Schaden – genau wie in echt.

---

## 5. Hardware-Realismus: Ports & Anschlüsse

Alle Ports sind **benutzbar** (mit passendem Kabel/Gerät) und werden in der Wissensdatenbank erklärt.

### Rückseite / I/O-Shield (aktuelles ATX-Mainboard)

| Port | Varianten im Spiel | Hinweise / Lerninhalt |
|---|---|---|
| USB-A | 2.0 (schwarz), 3.2 Gen1 (blau, 5 Gbit/s), 3.2 Gen2 (türkis/rot, 10 Gbit/s) | Farbcodierung ist üblich, aber nicht genormt → Beschriftung lesen |
| USB-C | 3.2 Gen2 / Gen2x2, USB4 / Thunderbolt | Nicht jeder USB-C-Port liefert Bild |
| RJ45 | 1 GbE, 2.5 GbE | Link-/Activity-LED als Diagnosehilfe |
| WLAN-Antennen | 2× RP-SMA bzw. Schnellanschluss | Ohne Antenne schlechter Empfang |
| Mainboard-Grafik (iGPU) | HDMI, DisplayPort | **Klassiker:** Bei verbauter Grafikkarte bleibt dieser Ausgang meist dunkel; bei CPUs ohne iGPU (z. B. Intel „F“, viele Ryzen ohne „G“) sowieso |
| Audio | 3,5 mm (2× oder 5–6×), S/PDIF optisch (TOSLINK) | Grün = Line-Out, Rosa = Mic, Blau = Line-In |
| PS/2-Combo | optional (Altgeräte, Office-Boards) | Nicht hotplugfähig |
| Tasten | BIOS-Flashback, Clear-CMOS | Kommt in BIOS-Fällen zum Einsatz |

### Grafikkarte

HDMI 2.1, DisplayPort 1.4/2.1, bei Altkarten DVI-D / DVI-I und VGA.

### Netzteil

Kaltgerätebuchse **C14** (für Kabel mit **C13**-Kupplung), Netzschalter **I/O**, bei älteren Geräten Spannungswahlschalter 115/230 V (Fallstrick!).

### Intern (nach Öffnen)

| Anschluss | Bemerkung |
|---|---|
| ATX 24-Pin | Rastnase, häufig nicht ganz eingerastet |
| EPS 12 V 4+4-Pin (CPU) | **Nicht** mit PCIe 6+2 verwechseln – unterschiedlich codiert |
| PCIe 6+2-Pin, 12V-2x6 (12VHPWR) | Grafikkarte; 12V-2x6 muss vollständig sitzen |
| SATA-Strom / SATA-Daten | L-förmig codiert |
| Molex 4-Pin | Altgeräte, Lüfter-Adapter |
| M.2 (M-Key NVMe/SATA, E-Key WLAN) | Schraube/Clip, Kühlkörper |
| PCIe x16 / x4 / x1 | Steckplatz-Verriegelung |
| DIMM DDR4 / DDR5 | Unterschiedliche Kerbe, Dual-Channel-Belegung laut Handbuch (A2/B2) |
| Lüfter-Header 4-Pin PWM | CPU_FAN, CPU_OPT, CHA_FAN, AIO_PUMP – ohne CPU_FAN oft Bootstopp/Warnung |
| RGB 12 V 4-Pin / ARGB 5 V 3-Pin | **Verwechseln zerstört LEDs** (5 V-Strip an 12 V) |
| Front-Panel-Header | PWR_SW, RESET, PWR_LED ±, HDD_LED ± |
| USB 2.0 (9-Pin), USB 3.x (19/20-Pin), USB-C-Front (Key-A) | Frontanschlüsse |
| HD-Audio-Header | Frontaudio |
| CMOS-Batterie CR2032, CLR_CMOS-Jumper | BIOS-Fälle |
| Debug-LEDs (CPU/DRAM/VGA/BOOT) bzw. POST-Code-Anzeige | Moderne Diagnose statt Beeps |

### Gehäuse-Bandbreite

Vom Office-Mini-Tower (Business-Marke, fiktiv) über Gaming-Midi-Tower mit Glasseite bis zum SFF-Gerät mit proprietärem Netzteil. Später: All-in-One, Notebook, 1HE/2HE-Rackserver, Tower-Server.

> **Marken:** Hersteller und Software tragen **fiktive Namen** (Rechts­sicherheit, keine Werbung). Offene Standards (USB, PCIe, DDR5), Open-Source-Tools (MemTest86+, Clonezilla, smartmontools) und genormte Codes (Windows-Stop-Codes) werden realistisch benannt.

---

## 6. BIOS / POST / Beep-Codes

Jedes Mainboard im Spiel hat einen **BIOS-Typ**, der festlegt, wie es Fehler meldet. Die Tabellen orientieren sich an den Handbüchern der realen BIOS-Familien und stehen im Spiel in der Wissensdatenbank.

**Wichtig für den Realismus:** Viele moderne Gehäuse/Boards haben **keinen Speaker** mehr. Ohne den gekauften **Piezo-Speaker** (Werkzeug) hört man nichts – man muss Debug-LEDs lesen oder eine POST-Code-Karte nutzen. Das ist gleichzeitig eine schöne Progressions-Mechanik.

### Beispiel-Tabellen (Auszug)

**UEFI/AMI-basiert (moderne Consumer-Boards, typisches Schema):**

| Muster | Bedeutung |
|---|---|
| 1× kurz | POST ok / Grafik erkannt |
| 1× lang + 2× kurz (wiederholt) | Kein/defekter Arbeitsspeicher |
| 1× lang + 3× kurz | Keine Grafikausgabe gefunden |
| 1× lang + 4× kurz | Hardwarefehler (Komponente) |

**Klassisches AMI-BIOS (Altgeräte):**

| Beeps | Bedeutung |
|---|---|
| 1 | DRAM-Refresh-Fehler |
| 2 | Paritätsfehler |
| 3 | Fehler in den ersten 64 KB RAM |
| 5 | Prozessorfehler |
| 6 | Gate-A20 / Tastaturcontroller |
| 8 | Grafikspeicher-Fehler |
| 9 | BIOS-ROM-Prüfsummenfehler |

**Award/Phoenix-artig (Altgeräte):**

| Muster | Bedeutung |
|---|---|
| 1× kurz | POST ok |
| Dauerton lang wiederholt | Speicherproblem |
| 1× lang + 2× kurz | Grafikfehler |
| 1× lang + 3× kurz | Grafik/Tastatur-Fehler |
| Hoch-tief im Wechsel | CPU-Problem / Überhitzung |

**Business-OEM (Dell-artiges Zahlenschema, fiktive Marke):**

| Beeps | Bedeutung |
|---|---|
| 1 | BIOS-ROM-Prüfsumme |
| 2 | Kein RAM erkannt |
| 3 | Chipsatz-/Uhrenfehler |
| 4 | RAM-Fehler |
| 5 | CMOS-Batterie |
| 6 | Grafikfehler |
| 7 | CPU-Fehler |

Das Spiel simuliert den **POST-Ablauf** als Zustandsmaschine: Strom → CPU init → RAM training → Grafik → Speichergeräte → Bootloader. Bricht eine Stufe ab, erzeugt das Board das passende Signal (Beep, Debug-LED, POST-Code, Lüfter auf Vollgas, Neustart-Schleife). Nach Hardwareänderungen am RAM gibt es – wie bei DDR5 real – ein **längeres Memory-Training** beim ersten Start (schwarzer Bildschirm für 30–90 s), das Ungeduldige zu Fehldiagnosen verleitet.

---

## 7. Bewertungssystem: Bronze, Silber, Gold

### Allgemeine Regel

| Medaille | Bedingung |
|---|---|
| 🥉 **Bronze** | Fehler behoben, Kunde bekommt ein funktionierendes Gerät |
| 🥈 **Silber** | Bronze **+ fachgerechter Funktionstest** (nachvollziehbar, im Ticket dokumentiert) |
| 🥇 **Gold** | Silber **+ Sonderleistung + innerhalb der Richtzeit** (oder schneller) |
| ❌ **Reklamation** | Gerät kommt mit demselben Fehler zurück (z. B. ungetestet, Ursache nicht behoben) |

**Sonderleistungen** (fallabhängig, Beispiele): Wiederholungstest/Kaltstart, Staub entfernt, Kabelmanagement, Kunde auf Ursache hingewiesen („Kabel nicht nur in die Steckdose, auch ins Netzteil ganz einstecken“), Datensicherung angeboten, BIOS-Update vorgeschlagen, SMART-Werte geprüft, Folgeangebot korrekt (z. B. SSD-Upgrade).

### Abzüge (Malus)

| Verstoß | Folge |
|---|---|
| Gehäuse geöffnet ohne ESD-Schutz | Risiko: latenter Bauteilschaden (zeigt sich evtl. erst später!) + Punktabzug |
| Gerät unter Spannung geöffnet / Bauteile gesteckt | Schaden + großer Abzug |
| Unnötiger Teiletausch („Teilekanone“) | Materialkosten nicht abrechenbar, Ruf sinkt |
| Unnötige Arbeitsschritte | Kosten nur Zeit (verringert Gold-Chance) |
| Datenzugriff ohne Einverständnis | DSGVO-Verstoß → großer Ruf-Abzug |
| Falsche Dokumentation | Silber/Gold nicht erreichbar |

### Zeitmodell

- Jeder Arbeitsschritt hat eine **realistische Dauer** (Gehäuse öffnen ≈ 2 min, Wärmeleitpaste tauschen ≈ 15–25 min, Klon einer 500-GB-HDD ≈ 60–120 min …).
- Die **Spielzeit läuft beschleunigt** (Standard: 1 Echtsekunde = 10 Spielsekunden, einstellbar). Handgriffe des Spielers laufen in Echtzeit-Animation, Wartezeiten (Klonen, RAM-Test, Updates) werden **übersprungen oder parallel genutzt** – z. B. kann man während eines MemTest-Durchlaufs den nächsten Kunden bedienen. Parallelisieren lernen = realer Systemhaus-Alltag.
- **Richtzeit** pro Fall (wie Arbeitswerte in der Kfz-Werkstatt). Abrechnung im **15-Minuten-Takt** – wer 16 Minuten braucht, rechnet 30 ab, wirkt aber teurer auf den Kunden.

---

## 8. Fall 1 (Tutorial): „Der PC geht nicht an“

### Ausgangslage

Herr Albers (fiktiv) stellt einen Office-Mini-Tower auf den Tresen: *„Der geht einfach nicht mehr an. Gestern lief er noch. Ich hab nur umgeräumt.“*

**Tatsächlicher Fehler:** Das Kaltgerätekabel steckt nur halb in der C14-Buchse des Netzteils (zu Hause beim Umräumen gelockert). An der Werkbank wird der Kunde das Kabel mitgebracht haben – es ist **ebenfalls leicht locker eingesteckt**, wenn man das Gerät aus der Tasche holt. Hinweis über Gespräch: Die Frage *„Haben Sie das Netzkabel mitgebracht?“* bzw. *„Was genau haben Sie umgeräumt?“* bringt Tipps.

> Variante für Wiederholungsdurchläufe (zufällig): Netzteilschalter auf **O**, Steckdosenleiste aus, oder Kabel defekt (dann aus der Kabelkiste tauschen).

### Ablauf (idealer Weg)

```mermaid
flowchart TD
    A[Kundengespräch: offene Fragen stellen] --> B[Ticket anlegen, Gerät annehmen]
    B --> C[Gerät auf Werkbank stellen]
    C --> D[Sichtprüfung Rückseite]
    D --> E{Kaltgerätekabel sitzt?}
    E -- nein --> F[Kabel vollständig einstecken]
    F --> G[Netzteilschalter auf I prüfen]
    G --> H[Monitor wählen + richtigen Port & Kabel]
    H --> I[Tastatur/Maus anschließen]
    I --> J[Einschalten → POST → OS startet]
    J --> K[OS sauber herunterfahren]
    K --> L[Alles abstecken, neu anschließen]
    L --> M[Zweiter Kaltstart mit Monitor]
    M --> N[Herunterfahren, Dokumentation]
    N --> O[Übergabe + Hinweis an Kunden]
```

### Medaillen für Fall 1

| Medaille | Was der Spieler getan hat |
|---|---|
| 🥉 Bronze | Kabel richtig gesteckt, PC eingeschaltet – Lüfter laufen, LED leuchtet. **Kein Monitor**: man verlässt sich darauf, dass er „angeht“. |
| 🥈 Silber | Zusätzlich Monitor über **richtigen Ausgang** angeschlossen (bei diesem Gerät: Mainboard-DP oder -HDMI, da keine Grafikkarte), OS-Start beobachtet und **sauber heruntergefahren**. |
| 🥇 Gold | Silber **zweimal**: komplett abgesteckt, neu angeschlossen, erneut mit Monitor gestartet und heruntergefahren (Kaltstart-Wiederholung). **Plus** Ticket dokumentiert, Kunde auf Ursache hingewiesen, Richtzeit **≤ 15 min** eingehalten. |

**Bewusst eingebaute Fallstricke:**
- Gehäuse öffnen ist unnötig (kostet Zeit; ohne ESD sogar Abzug).
- VGA-Monitor am Gerät ohne VGA-Ausgang → Spieler muss erkennen, dass ein passiver DP→VGA-Adapter nicht existiert (aktiver Adapter wäre im Lager – Zeitverlust).
- Ausschalten per 4-Sekunden-Druck auf den Power-Button statt Herunterfahren → kein Silber („nicht sauber beendet“).

### Beispiel-Ticketdokumentation (vom Spiel erwartetes Muster)

```
- Fehleraufnahme: Gerät lässt sich nicht einschalten
-- Kundenangabe: nach Umräumen keine Funktion
- Sichtprüfung
-- Kaltgerätekabel nicht vollständig in Netzteilbuchse eingesteckt
- Instandsetzung
-- Kaltgerätekabel korrekt gesteckt
- Funktionstest
-- 2x Kaltstart mit Bildausgabe, OS-Start ok, ordnungsgemäß heruntergefahren
- Kunde über Ursache informiert
```

---

## 9. Fallkatalog & Schwierigkeitskurve

Die Fälle sind in **Kapitel** gegliedert. Innerhalb eines Kapitels steigt die Komplexität; Kapitel werden über Ruf + Skills freigeschaltet. Fälle sind **datengetrieben** (siehe Abschnitt 13), d. h. Varianten und neue Fälle lassen sich ohne Programmierung ergänzen.

### Kapitel 1 – Hardware-Grundlagen

| # | Fall (Kundensicht) | Tatsächliche Ursache | Neues Werkzeug/Skill | Richtzeit |
|---|---|---|---|---|
| 1.1 | „Geht nicht an“ | Kaltgerätekabel lose | – (Tutorial) | 15 min |
| 1.2 | „Geht an, aber kein Bild“ | Monitor an iGPU statt Grafikkarte angeschlossen | Port-Wissen | 15 min |
| 1.3 | „Geht kurz an und sofort wieder aus“ | EPS-8-Pin-CPU-Stecker nach Umbau lose | ESD-Armband, Gehäuse öffnen | 30 min |
| 1.4 | „Piept und startet nicht“ | RAM-Riegel nicht eingerastet / falscher Slot | Piezo-Speaker, Beep-Codes | 30 min |
| 1.5 | „Wird zu warm, wird laut, stürzt bei Last ab“ | Staub + eingetrocknete Wärmeleitpaste | Druckluft, Isopropanol, WLP | 45 min |
| 1.6 | „Rattert/schleift“ | Lüfterlager defekt | Lüftertausch, Header-Wahl | 30 min |
| 1.7 | „Geht manchmal einfach aus“ | Netzteil defekt (instabile 12 V) | Netzteiltester, Multimeter | 45 min |
| 1.8 | „Festplatte wird nicht erkannt“ | SATA-Datenkabel defekt / Port im BIOS deaktiviert | BIOS-Grundlagen | 30 min |
| 1.9 | „Uhrzeit falsch, BIOS-Meldung beim Start“ | CMOS-Batterie leer | CR2032, BIOS-Einstellungen wiederherstellen | 20 min |

### Kapitel 2 – Diagnose & Komponententausch

| # | Fall | Ursache | Neu | Richtzeit |
|---|---|---|---|---|
| 2.1 | „PC wird immer langsamer, klickt“ | HDD mit wachsenden SMART-Fehlern | SMART-Auswertung, **Klonen HDD→SSD** (Clonezilla bzw. fiktives Kauf-Tool) | 90 min (davon Wartezeit) |
| 2.2 | „Zufällige Abstürze“ | Defektes RAM-Modul | MemTest86+, Ausschlussverfahren | 60 min + Testlauf |
| 2.3 | „Kein Internet“ | Onboard-NIC defekt | PCIe-NIC einbauen, Treiber, Ping/ipconfig, Kabeltester | 45 min |
| 2.4 | „Nach BIOS-Update startet nichts“ | Fehlgeschlagenes Update | BIOS-Flashback per USB | 45 min |
| 2.5 | „Neue Grafikkarte, kein Bild“ | Zusatzstrom nicht angeschlossen / CSM/UEFI-Thema | 12V-2x6, BIOS-Optionen | 30 min |
| 2.6 | „Neuer PC zusammenbauen“ (Auftrag) | – | Komplettmontage, Kabelmanagement | 120 min |

### Kapitel 3 – Betriebssystem & Software

Der Monitor zeigt ein **stilisiertes Betriebssystem** („Fenster“-ähnlich, fiktiv) mit echten Werkzeugen-Analoga: Geräte-Manager, Ereignisanzeige, Eingabeaufforderung, abgesicherter Modus, Wiederherstellungsumgebung.

| # | Fall | Ursache / Stop-Code | Lerninhalt |
|---|---|---|---|
| 3.1 | Bluescreen nach SSD-Tausch | `INACCESSIBLE_BOOT_DEVICE` (0x7B) – Controller-Modus AHCI/RAID geändert | BIOS-Speichermodus, Treiber |
| 3.2 | Bluescreen beim Spielen | `VIDEO_TDR_FAILURE` (0x116) – Grafiktreiber | Treiber sauber neu installieren |
| 3.3 | Zufällige Bluescreens | `MEMORY_MANAGEMENT` (0x1A) – führt zurück zum RAM | Software-Symptom, Hardware-Ursache |
| 3.4 | Bluescreen nach Treiber-Update | `DRIVER_IRQL_NOT_LESS_OR_EQUAL` (0xD1) | Treiber-Rollback, abgesicherter Modus |
| 3.5 | Bluescreen unter Last | `WHEA_UNCORRECTABLE_ERROR` (0x124) – Übertaktung/Temperatur | BIOS-Defaults, Kühlung |
| 3.6 | Startreparatur-Schleife | Defekter Bootloader | Wiederherstellungsumgebung, bootrec/bcdboot |
| 3.7 | „Gerät unbekannt“ | Fehlender Chipsatztreiber | Hardware-IDs lesen |
| 3.8 | „Vermutlich Virus“ | Adware / unerwünschte Software | Datensicherung, Bereinigung, Kundenaufklärung |

### Kapitel 4 – Benutzer & Domäne (Administration)

Wunsch von Filip (Dez. 2026): Routineaufgaben eines Systemadministrators mit steigendem Schwierigkeitsgrad. Die Kundin bestellt am Tresen, gearbeitet wird am **Admin-PC** auf Werkbank 2 (VPN über das Systemhaus-Netz) mit den Verwaltungstools wie unter Windows (RSAT): `dsa.msc`, `fsmgmt.msc /computer=SRV-DC01`. Kundendomäne: fiktive Kanzlei Berg, `kanzlei-berg.local`, Domänencontroller SRV-DC01. Bewertung wie bei Reparaturen: Bronze = erledigt, Silber = sauber und dokumentiert (geringste Rechte, Namensschema, keine falschen Angaben), Gold = plus Kontrolle, Kundenhinweis und Richtzeit.

| # | Auftrag | Inhalt | Lerninhalt |
|---|---|---|---|
| 4.1 | „Neue Mitarbeiterin“ | Benutzer anlegen (OU, Namensschema, Startkennwort, Gruppen wie Kollegen) | Kennwortrichtlinie, geringste Rechte, Zugangsdaten getrennt übergeben |
| 4.2 | „Passwort vergessen, Konto gesperrt“ | Kennwort zurücksetzen, Kontosperre aufheben | Identität prüfen (Social Engineering), Änderungspflicht |
| 4.3 | „Mitarbeiterin verlässt die Firma“ | Offboarding: deaktivieren, Gruppen entfernen, OU Ausgeschieden | Nicht löschen (SID, Daten, Postfach), Übergabe klären |
| 4.4 | „Kein Zugriff auf den Ordner“ | Freigabe- und NTFS-Rechte lesen, Gruppe statt Einzelrecht | Effektiver Zugriff, neues Anmeldeticket, Befristung |
| 4.5 | „Intranet nicht erreichbar“ | DNS-Eintrag (A-Record) falsch | DNS-Manager, nslookup, ipconfig /flushdns |
| 4.6 | „Postfach für die neue Kollegin“ | Cloud-Verwaltung (fiktives „Wolke 365“): Lizenz, Postfach, Gruppen | Lizenzen, Aliasse, freigegebene Postfächer |
| 4.7 | „Neues Notebook ins Firmennetz“ | Geräteverwaltung (Intune-artig): Registrierung, Richtlinien | Compliance, BitLocker-artige Verschlüsselung |

### Kapitel 5 (vorher 5) – Netzwerk & Kleinunternehmen (Vor-Ort-Einsätze)

Reihenfolge Dez. 2026: Netzwerk-Fehlersuche vor Peripherie (Filips Wunsch nach Netzwerk-Troubleshooting; Serverschrank, Switch und VLANs gibt es schon). Fälle nutzen Patchfeld, Switch-Ports, VLAN, DHCP und den Kabeltester.

Router/Firewall-Grundkonfiguration, Switch, Patchfeld, Netzwerkdose auflegen (LSA), DHCP-/DNS-Fehler, NAS-Einrichtung, Backup-Konzept.

### Kapitel 6 (vorher 4) – Peripherie & Arbeitsplatz

Drucker (Papierstau, Treiber, Netzwerkdrucker per IP einrichten, Toner/Trommel), Scanner (Scan-to-Folder/SMB), Dockingstations, Mehrmonitor-Setups, USB-C-Ladeprobleme, Notebook-Akku, WLAN-Einrichtung.

### Kapitel 7 (vorher 6) – Server

| Thema | Inhalt |
|---|---|
| Rack-Montage | Schienen, HE, Kabelarm, Gewicht (Zwei-Personen-Regel) |
| RAM-Bestückung | ECC-RDIMMs, Bestückungsregeln pro Kanal/CPU, Ränge, gemischte Module vermeiden – Fehlbestückung = Board verweigert Start oder läuft mit reduzierter Leistung |
| Redundante Netzteile | Hot-Swap, Verteilung auf zwei Stromkreise / USV |
| Storage | Hot-Swap-Einschübe, RAID 1/5/6/10, Rebuild, Hot-Spare |
| Fernwartung | BMC (fiktiv, iDRAC/iLO-artig): Sensoren, Ereignisprotokoll, Remote-Konsole |
| Firmware | BIOS/BMC/Controller-Firmware in richtiger Reihenfolge |

### Kapitel 8 – Notfalltage

Ein Ausfall legt die Werkstatt lahm: Die Uhr zählt Stillstand und Ausfallkosten (6 Kollegen × 55 €/h), Gold verlangt den Wiederanlauf innerhalb der Wiederanlaufzeit (RTO) aus dem Notfallhandbuch. Ablauf wie im IT-Notfallmanagement: erkennen, eindämmen, wiederherstellen, prüfen, melden.

| Nr. | Notfall | Lernziel |
|---|---|---|
| 8.1 | „Alle Dateien auf dem Server heißen .skrypt“ (Ransomware) | Quelle über geöffnete Dateien finden, vom Netz trennen statt ausschalten, Beweise sichern, erst nach der Eindämmung aus dem letzten sauberen Punkt wiederherstellen (nur verschlüsselte Dateien), PC offline neu aufsetzen, Meldepflicht (Art. 33 DSGVO, 72 h), kein Lösegeld |
| 8.2 | „Server fs01 ist aus – keiner kann arbeiten“ (Serverausfall) | Fernwartung lesen, einmal Kaltstart, Sofortwiederherstellung als VM auf dem Sicherungs-NAS mit Original-Netzwerk, Test vom Arbeitsplatz, Garantiefall, Rückmigration planen |

---

## 10. Arbeitssicherheit & ESD

ESD ist **kein Pop-up, sondern Systemmechanik**:

- Jede Spielfigur hat einen unsichtbaren **Ladungswert**, der beim Laufen über den Teppich im Kundenbereich steigt.
- Berührt man ein Bauteil ohne Erdung, gibt es eine **Wahrscheinlichkeit für einen latenten Schaden** – das Bauteil funktioniert erst, fällt aber später aus (Reklamation!). So wird erlebbar, warum ESD unsichtbar gefährlich ist.
- Schutzmaßnahmen: ESD-Armband an Erdungspunkt, ESD-Matte, Bauteile in ESD-Beuteln lagern, Gehäuse anfassen (Notlösung, geringerer Schutz).
- Weitere Sicherheitsregeln: Netzstecker ziehen vor dem Öffnen, Netzteil **nie** öffnen (Kondensatoren – Level-1 tauscht, repariert nicht), DGUV-V3-Prüfung als späterer Skill, Akkus (Li-Ion) beschädigt/aufgebläht → Sonderbehandlung.

---

## 11. Progression: Werkzeuge, Skills, Ruf

### 11.1 Werkzeuge (kaufbar mit Einnahmen)

| Stufe | Werkzeug | Ermöglicht |
|---|---|---|
| Start | **Schraubendreher-Set** (PH1, PH2, Schlitz, Feinmechanik) | Gehäuse öffnen, einfache Einbauten |
| 1 | ESD-Armband + geerdete Matte | Sicheres Arbeiten im Gehäuse |
| 1 | Taschenlampe / Kopflampe | Inspektion dunkler Bereiche |
| 1 | Kabelbinder, Seitenschneider, Klettband | Kabelmanagement-Bonus |
| 2 | Piezo-Speaker | Beep-Codes hören |
| 2 | Druckluft / Elektro-Gebläse, Pinsel | Reinigung |
| 2 | Wärmeleitpaste, Isopropanol (≥ 99 %), fusselfreie Tücher | WLP-Tausch |
| 2 | Diagnose-USB-Stick (MemTest86+, smartmontools, Boot-Umgebung) | RAM-/Disk-Tests |
| 3 | Netzteiltester, Multimeter | Stromversorgung messen |
| 3 | SATA/NVMe-USB-Adapter / Docking | Datenrettung, Klonen |
| 3 | Klon-Software (Open Source kostenlos, Kauftool schneller & komfortabler) | Festplattentausch mit Klon |
| 3 | POST-Code-Karte (PCIe) | Diagnose bei Boards ohne Debug-LEDs |
| 4 | Netzwerk-Kabeltester, LSA-Auflegewerkzeug, Crimpzange | Netzwerkfälle |
| 4 | IR-Thermometer / Wärmebildkamera | Thermische Fehlersuche |
| 5 | Teststand mit Referenzkomponenten (RAM, GPU, PSU) | Schnelles Ausschlussverfahren |
| 5 | Rack-Werkzeug, Server-Ersatzteile | Server-Kapitel |

**Verbrauchsmaterial** (WLP, Isopropanol, Kabelbinder) muss nachgekauft werden – kleine wirtschaftliche Komponente.

### 11.2 Skillbäume

```
HARDWARE              DIAGNOSE               SOFTWARE/OS
├ Steckverbindungen   ├ Sichtprüfung         ├ BIOS/UEFI
├ Montage             ├ Beep-/POST-Codes     ├ Treiber
├ Kühlung             ├ Messtechnik          ├ Stop-Codes lesen
├ Stromversorgung     ├ Ausschlussverfahren  ├ Wiederherstellung
└ Speicher & Klonen   └ Log-Analyse          └ Deployment/Imaging

NETZWERK              SERVICE & KOMMUNIKATION   ARBEITSSICHERHEIT
├ Verkabelung         ├ Fragetechnik            ├ ESD
├ IP-Grundlagen       ├ Ticket-Dokumentation    ├ Elektrosicherheit
├ Dienste (DHCP/DNS)  ├ Beratung & Angebot      ├ DGUV V3
└ WLAN                ├ Datenschutz (DSGVO)     └ Akkus & Gefahrstoffe
                      └ Schwierige Kunden
```

Skills wirken **spielmechanisch**, nicht nur als Statistik, z. B.:
- *Sichtprüfung II:* lose Stecker werden im Inspektionsmodus leicht hervorgehoben.
- *Fragetechnik II:* zusätzliche Dialogoptionen, Kunden geben relevantere Infos.
- *Montage II:* Schrauben-Animationen schneller → weniger Zeit pro Schritt.
- *Beratung:* Folgeangebote (SSD-Upgrade, Backup) werden angenommen → Umsatz.

Skillpunkte gibt es über **XP pro Fall** (Gold > Silber > Bronze) – die Medaille ist damit direkt an den Fortschritt gekoppelt.

### 11.3 Ruf & Wirtschaft

- **Ruf (0–5 Sterne)** bestimmt, welche Kunden kommen (Privatkunde → Arztpraxis → Kanzlei → Firmenkunde mit Wartungsvertrag).
- **Einnahmen** = abgerechnete Arbeitszeit + Material + Folgeaufträge.
- **Kosten** = Ersatzteile, Verbrauchsmaterial, beschädigte Teile, Reklamationen (kostenlose Nacharbeit).

### 11.4 Werkstatt ausbauen

Mit dem verdienten Geld wird die Werkstatt ausgebaut (Werkstatt-PC > „Werkstatt ausbauen“). Jedes Teil wird einmal gekauft und steht danach sichtbar im Laden.

| Bereich | Teile | Wirkung |
|---|---|---|
| Arbeitsplätze | zweiter Annahmeplatz am Tresen, Kleinteilemagazin, Azubi-Arbeitsplatz | Gespräch und Ticket schneller, Schrauben schneller, Azubi bringt je Laufkunde einen festen Betrag |
| Messgeräte | Netzteil-Lastprüfer, Wärmebildkamera, POST-Diagnosekarte, Netzwerk-Qualifizierer, ESD-Prüfstation | verkürzen Messen, Nahansicht, Tipps, Netzwerk- und ESD-Handgriffe |
| Deko | Kaffeevollautomat, Sitzecke, Pflanzen, Leuchtschild, Vitrine mit Rechnern von früher | Laufkunden zahlen mehr (Trinkgeld), zusammen höchstens 15 % |

Pflichtaufträge zahlen unverändert; der Ausbau wirkt auf Zeit und auf Lohn im freien Spiel und bei Tagesaufträgen.

---

## 12. Lernmodi & didaktische Einbettung

| Modus | Beschreibung |
|---|---|
| **Lernmodus** | Hinweise, Wissensdatenbank mit Erklärungen, keine Zeitbegrenzung für Gold |
| **Karrieremodus** | Normales Spiel mit Wirtschaft und Ruf |
| **Prüfungsmodus** | Keine Hinweise, feste Fälle, Export eines Bewertungsprotokolls (für Ausbilder:innen) |

- **Wissensdatenbank** im Ticket-PC: Ports, Stecker, Beep-Code-Tabellen, Stop-Codes, Arbeitsanweisungen – wird freigeschaltet, sobald man dem Thema begegnet („Sammelalbum“).
- **Nachbesprechung** nach jedem Fall: Zeitstrahl der eigenen Schritte vs. idealer Weg, mit Begründung.
- Inhaltlicher Bezug zu den Lernfeldern der IT-Berufe, z. B. *LF2 Arbeitsplätze nach Kundenwunsch ausstatten*, *LF3 Clients in Netzwerke einbinden*, *LF6 Serviceanfragen bearbeiten*, *LF9 Netzwerke und Dienste bereitstellen* (Zuordnung je Fall im Datensatz).

---

## 13. Technische Umsetzung (Vorschlag)

### Engine

**Empfehlung: Godot 4** (MIT-Lizenz, passt zum Open-Source-Projekt, gute 3D-Leistung für stilisierte Grafik, Export für Windows/Linux/macOS und Web).

| Option | Pro | Contra |
|---|---|---|
| **Godot 4** | Open Source, leichtgewichtig, Web-Export, keine Lizenzkosten | Kleineres Asset-Ökosystem |
| Unity | Großes Ökosystem, viele Tutorials | Lizenzmodell, für Open Source weniger passend |
| Three.js / Web | Läuft im Browser ohne Installation (Schulen!) | Mehr Eigenbau (Physik, Editor) |

### Architektur (grob)

```
Spielwelt (Godot-Szenen)
  └ Geräte = Bauteil-Baum (Gehäuse → Mainboard → Slots → Komponenten)
       └ jedes Bauteil: Ports (Typ, Ausrichtung, Zustand), Eigenschaften, Fehler
Verbindungsgraph  ← Kabel/Stecker verbinden Ports
Simulation
  ├ Strom:   Steckdose → Kabel → PSU → Rails → Verbraucher
  ├ POST:    Zustandsmaschine (CPU → RAM → GPU → Storage → Boot)
  ├ Signal:  Videoausgang → Kabel → Monitoreingang (Kompatibilitätsmatrix)
  ├ Thermik: einfache Wärmebilanz (Last, Kühler, WLP-Qualität, Staub)
  └ OS-Sim:  Zustandsautomat mit Stop-Codes, Treibern, Logs
Fall-System    ← lädt Fall-Definition (YAML/JSON), injiziert Fehler, prüft Ziele
Bewertung      ← protokolliert alle Aktionen mit Spielzeit → Medaille
```

### Datengetriebene Fälle (Beispiel Fall 1.1)

```yaml
id: hw-1-1-netzkabel-lose
titel: "Der PC geht nicht an"
kapitel: 1
lernfelder: [LF2, LF6]
richtzeit_min: 15
kunde:
  name: "Herr Albers"
  einstieg: "Der geht einfach nicht mehr an. Gestern lief er noch."
  hinweise:
    - frage: was_geaendert
      antwort: "Ich hab nur den Schreibtisch umgeräumt."
geraet: office_minitower_a   # Vorlage aus der Gerätebibliothek
fehler:
  - typ: stecker_zustand
    port: psu.c14
    zustand: lose
varianten:            # zufällig gewählt bei Wiederholung
  - { typ: schalter, ziel: psu.netzschalter, wert: aus }
  - { typ: kabel_defekt, ziel: mitgebrachtes_netzkabel }
ziele:
  bronze:
    - geraet_eingeschaltet
  silber:
    - post_ok_mit_bildausgabe
    - os_ordnungsgemaess_heruntergefahren
    - ticket_funktionstest_dokumentiert
  gold:
    - anzahl_kaltstarts_mit_bild: { min: 2, mit_neuverkabelung: true }
    - kunde_ueber_ursache_informiert
    - zeit_innerhalb_richtzeit
malus:
  - { aktion: gehaeuse_geoeffnet, punkte: -5, grund: "unnötig" }
  - { aktion: hart_ausgeschaltet, sperrt: silber }
```

Neue Fälle entstehen durch neue YAML-Dateien + ggf. neue Gerätevorlagen – ideal für Beiträge aus der Community und von Lehrkräften.

### Grafikstil

Stilisiert-realistisch („clean low-poly mit echten Proportionen“): Stecker und Ports in **korrekter Form und Größe**, lesbare Beschriftungen auf Platinen, aber vereinfachte Texturen. Kabel mit farbigen, aber realistischen Hüllen. Gute Performance auch auf Schul-PCs.

---

## 14. Roadmap

| Phase | Inhalt | Ergebnis |
|---|---|---|
| **0 – Prototyp** | Graybox-Werkstatt, Egoperspektive, ein PC, Kabel-Physik, Stecker-Zustände, Strom an/aus | „Fühlt sich das Stecken gut an?“ |
| **1 – Vertical Slice** | Fall 1.1 komplett: Kunde, Ticket, 3 Monitore, POST/Bild, OS-Start-Attrappe, Medaillen, Nachbesprechung | Spielbare Demo |
| **2 – Kapitel 1** | Fälle 1.2–1.9, ESD-System, Gehäuse öffnen, Werkzeug-Shop, erste Skills | Erstes vollständiges Kapitel |
| **3 – Kapitel 2** | Klonen, RAM-/Disk-Tests, Wartezeiten & Parallelarbeit, Lager & Bestellung | Wirtschaftsschleife |
| **4 – Kapitel 3** | OS-Simulation, Stop-Codes, Treiber, Wiederherstellung | Hardware→Software-Übergang |
| **5 – Kapitel 4/5** | Peripherie, Netzwerk, Vor-Ort-Einsätze | Erweiterte Welt |
| **6 – Kapitel 6** | Serverraum, Rack, ECC-Bestückung, RAID, BMC | Endgame |
| laufend | Prüfungsmodus, Fall-Editor, Lokalisierung | Einsatz in Schulen |

---

## 15. Offene Fragen (zur Klärung)

1. **Plattform:** Desktop-Installation oder (zusätzlich) im Browser spielbar für Schulen?
2. **Engine:** Einverstanden mit Godot 4 – oder gibt es Erfahrung/Präferenz für Unity?
3. **Zielgruppe zuerst:** Eher Azubis/Umschüler (mehr Lernmodus) oder eher Gamer (mehr Wirtschaft)?
4. **OS-Darstellung:** Fiktives „Fenster-OS“ mit realen Stop-Codes – oder eng an Windows angelehnt (rechtlich prüfen)?
5. **Kundendialoge:** Vorgegebene Antwortoptionen oder freie Texteingabe (z. B. später mit KI-Kunden)?
6. **Multiplayer/Ausbilder-Modus:** Soll eine Lehrkraft Fälle zuweisen und Ergebnisse sehen können?
