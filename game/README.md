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

**Zielhilfe:** Ports und Stecker in der Nähe des Fadenkreuzes werden automatisch angewählt. Alles Anvisierte ist **blau** umrandet, das Fadenkreuz wird blau und blitzt beim Drücken kurz auf (mit Klick-Ton). Hältst du einen Stecker, leuchten alle freien, **passenden** Buchsen **grün**.
| T | Zeitraffer x10 an/aus (zum Warten auf Start/Updates; die Arbeitszeit läuft mit) |
| N | Ticket dokumentieren |
| H | Hilfe · Esc: Maus freigeben |

## Was enthalten ist

- Systemhaus mit Tresen, Kunde (Dialog mit Fragetechnik), Werkbank, Kabelkiste
- Office-PC mit realistischer Rückseite: C14 + Netzteilschalter, DP/HDMI (iGPU), USB 2.0/3.2, USB-C (nur Daten), RJ45, Audio; Front mit Power-Taste, LED, USB
- 3 Monitore mit unterschiedlichen Eingängen (VGA/DVI · HDMI/DP · USB-C/HDMI/DP)
- Kabel als ruhig durchhängende Kurven, die auf Tisch und Tresen aufliegen
- Stecker nach Originalform (Metallkragen, Rändelschrauben, DP-Entriegelung, Schuko-Stifte) mit Aufschrift; Buchsen mit Kragen und Beschriftung
- Stecker mit Zuständen *lose / fest*, falsche Stecker passen nicht
- Start-Simulation: Strom → POST mit BIOS-Signalton (1× kurz) → OS-Start → Desktop → Herunterfahren / hart aus
- Spielzeit in Echtzeit mit Richtzeit (15 min), realistische Start-/Herunterfahrzeiten, Zeitraffer per [T]
- Fall-Fehler: Kaltgerätekabel steckt nur halb **und** der Netzteilschalter steht auf O, Ticket-Dokumentation, Bewertung Bronze/Silber/Gold mit Nachbesprechung

## Automatische Tests

Spielen Fall 1 ohne Eingaben durch und prüfen die Medaillen:

```bash
for m in gold silber bronze keine; do godot --headless --path game -- --test=$m; done
```

Screenshots (braucht Grafik, z. B. `xvfb-run`): `SHOT_DIR=/pfad godot --path game -- --test=shot`

## Aufbau

| Datei | Inhalt |
|---|---|
| `scripts/main.gd` | baut die Szene per Code auf |
| `scripts/fall1.gd` | Fall-Logik: Kunde, Ticket, Zeit, Bewertung |
| `scripts/pc.gd` | PC-Modell, Anschlüsse, Start-Simulation |
| `scripts/monitor.gd`, `power_strip.gd` | Monitore, Steckdosenleiste |
| `scripts/cable.gd`, `plug.gd`, `port.gd` | Kabelphysik, Stecker, Buchsen |
| `scripts/beep_codes.gd` | BIOS-Signaltontabellen je BIOS-Familie |
| `scripts/player.gd`, `hud.gd` | Egoperspektive, Oberfläche |
