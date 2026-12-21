# Neustart-Akademie – Godot-Prototyp (Fall 1)

Spielbarer Graybox-Prototyp für **Fall 1: „Der PC geht nicht an“** (siehe [Konzept](../docs/KONZEPT.md)).

## Starten

1. [Godot 4.4](https://godotengine.org/download) (Standard-Version, kein .NET nötig) installieren.
2. In Godot **Importieren** → Ordner `game/` → `project.godot` wählen.
3. **F5** drücken.

Oder per Kommandozeile:

```bash
godot --path game
```

## Steuerung

| Taste | Aktion |
|---|---|
| WASD / Maus | bewegen / umsehen |
| E / Linksklick | benutzen, Stecker aufnehmen, einstecken, herausziehen |
| E 4 s halten (Power-Taste) | hart ausschalten |
| R / Rechtsklick | Stecker andrücken, PC drehen |
| Q | gehaltenen Stecker ablegen |
| F | Nahansicht (Inspektion) – zeigt z. B., ob ein Stecker richtig sitzt |

| T | Zeitraffer x10 an/aus (zum Warten auf Start/Updates; die Arbeitszeit läuft mit) |
| N | Ticket dokumentieren |
| H | Hilfe · Esc: Maus freigeben |
| 1–9 | Antwort im Dialog wählen |

**Zielhilfe:** Ports und Stecker in der Nähe des Fadenkreuzes werden automatisch angewählt. Alles Anvisierte ist **blau** umrandet, das Fadenkreuz wird blau und blitzt beim Drücken kurz auf (mit Klick-Ton). Hältst du einen Stecker, leuchten alle freien, **passenden** Buchsen **grün**.

## Was enthalten ist

- Systemhaus mit Tresen, Kunde (Dialog mit Porträt, Sprechblase und nummerierten Antworten), Glaswand zur Werkstatt
- IT-Labor: Rasterdecke mit LED-Panels, Fliesenboden, ESD-Schutzzone mit Bodenmarkierung, Whiteboard, Wanduhr (zeigt die Spielzeit), Ersatzteillager, Abholregal, Elektroschrott, CO2-Löscher
- 3 Werkbänke an der Wand: Schubladenschränke links/rechts (öffnen mit E), Flügeltürschrank in der Mitte, Holzplatte mit ESD-Matte, Lochwand mit Werkzeug, Lichtleiste, Kabelkiste, Tastatur/Maus, Hocker
- Maus und Tastatur werden einzeln erkannt: Ohne Maus kein Klicken (Startmenü nur per Windows-Taste und Pfeilen, dauert länger), ohne Tastatur keine Tastenanschläge. Die Maus liegt rechts neben der Tastatur.
- Bildschirmmodus: [E] am Monitor setzt dich an den PC, alle Tasten gehen dann an Fenster OS ([Win] Startmenü, Pfeile, Enter). [Esc] 1 s halten: aufstehen.
- Brüstungskanal je Werkbank: 4 Schuko, 4 RJ45-Dosen (WB1-1 … WB3-4), beleuchteter Hauptschalter
- Schubladen: Werkzeug, Kleinteile (Wärmeleitpaste, Schrauben, Isopropanol), Peripherie, Kabel (Patch- und Kaltgerätekabel entnehmen), Ersatzteile (RAM, SSD, Lüfter, CMOS-Batterie), Adapter
- Monitor je Werkbank am Schwenkarm ([R] schwenkt, damit die Anschlüsse hinten erreichbar sind), mit eigenem Netzkabel, das erst eingesteckt werden muss
- PC tragen ([E]) und an einer Werkbank abstellen – welcher Monitor passt zu den Anschlüssen?
- Serverschrank (24 HE): Patchpanel (Port 1–12 fest auf die Werkbank-Dosen verlegt), Managed Switch mit Link-LEDs und VLANs (20 Werkstatt, 30 Gäste, 99 Management, 24 Trunk), Firewall (OPNsense), Server, USV, Patchkabel-Kiste. Nur Dose WB1-1 ist ab Werk rangiert – für Netzwerk an anderen Plätzen muss gepatcht werden; der Desktop zeigt den Netzwerkstatus
- Office-PC mit realistischer Rückseite: C14 + Netzteilschalter, DP/HDMI (iGPU), USB 2.0/3.2, USB-C (nur Daten), RJ45, Audio; Front mit Power-Taste, LED, USB
- 3 Monitore mit unterschiedlichen Eingängen (Werkbank 1: VGA/DVI · 2: HDMI/DP · 3: USB-C/HDMI/DP)
- Kabel als ruhig durchhängende Kurven, die auf Tisch und Tresen aufliegen
- Stecker nach Originalform (Metallkragen, Rändelschrauben, DP-Entriegelung, Schuko-Stifte) mit Aufschrift; Buchsen mit Kragen und Beschriftung
- Stecker mit Zuständen *lose / fest*, falsche Stecker passen nicht
- Hauptmenü mit Auftragsbuch: Aufträge nach Fallkatalog, nächster Auftrag erst nach bestandenem Vorgänger (mind. Bronze), beste Medaille wird gespeichert
- Start-Simulation: Strom → POST mit BIOS-Signalton (1× kurz) → OS-Start → Desktop → Herunterfahren / hart aus
- Spielzeit in Echtzeit mit Richtzeit (15 min), realistische Start-/Herunterfahrzeiten, Zeitraffer per [T]
- Fall-Fehler: Kaltgerätekabel steckt nur halb **und** der Netzteilschalter steht auf O, Ticket-Dokumentation, Bewertung Bronze/Silber/Gold mit Nachbesprechung

## Automatische Tests

Spielen Fall 1 ohne Eingaben durch und prüfen die Medaillen; `menu` prüft Hauptmenü, Freischaltung und Spielstand:

```bash
for m in gold silber bronze keine menu; do godot --headless --path game -- --test=$m; done
```

Screenshots (braucht Grafik, z. B. `xvfb-run`): `SHOT_DIR=/pfad godot --path game -- --test=shot`

## Aufbau

| Datei | Inhalt |
|---|---|
| `scripts/main.gd` | baut die Szene per Code auf |
| `scripts/fall1.gd` | Fall-Logik: Kunde, Ticket, Zeit, Bewertung |
| `scripts/pc.gd` | PC-Modell, Anschlüsse, Start-Simulation |
| `scripts/monitor.gd` | Monitore mit Netzeingang, Schwenkarm |
| `scripts/workbench.gd`, `drawer.gd`, `kabelkanal.gd` | Werkbank-Arbeitsplatz, Schubladen, Brüstungskanal |
| `scripts/rack.gd`, `network.gd` | Serverschrank, Netzwerk-/VLAN-Simulation |
| `scripts/tex.gd` | prozedurale Texturen (Lochwand, Fliesen, Decke, Holz) |
| `scripts/cable.gd`, `plug.gd`, `port.gd` | Kabelphysik, Stecker, Buchsen |
| `scripts/beep_codes.gd` | BIOS-Signaltontabellen je BIOS-Familie |
| `scripts/player.gd`, `hud.gd` | Egoperspektive, Oberfläche |
