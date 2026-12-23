class_name KundenKontingent
extends RefCounted
## Kontingente des Ressourcen-Managers für Dateiserver auf SRV-DC01 (Auftrag 4.34): ein hartes Kontingent auf
## \\SRV-DC01\Ablage\Mandanten (50 GB, Warnung bei 85 %), Belegung je Unterordner, Speicherbericht „Größte Ordner“
## und „Doppelte Dateien“ (der Scanner hat jeden Scan im Eingangsordner mehrfach abgelegt: „… - Kopie (n).pdf“).
## Ein hartes Kontingent lehnt Schreibvorgänge über dem Grenzwert ab wie ein voller Datenträger (0x80070070), auch
## wenn das Volume noch Platz hat; ein weiches nur warnt. Änderungen melden sich über `kontingent_geaendert()`.
## Kundendomaene.aktiv.kontingent, sonst null. Keine Koordinaten.

const PFAD := "D:\\Freigaben\\Ablage\\Mandanten"
const UNC := "\\\\SRV-DC01\\Ablage\\Mandanten"
const VOLUME_FREI_GB := 640.0
const SCAN := "_Scan-Eingang"
const TYPEN := ["Hart", "Weich"]

var limit_gb := 50.0
var typ := "Hart"
var warnung := 85
var aktiv := true                ## false = Kontingent gelöscht
## Unterordner -> belegte GB
var ordner := {"Akten 2024": 9.8, "Akten 2025": 12.6, "Akten 2026": 8.2, SCAN: 19.4}
var doppelte_gb := 17.6          ## Kopien im Scan-Eingang (Originale bleiben 1,8 GB)
var originale_weg := false       ## alle Scans gelöscht, auch die noch nicht einsortierten
var ereignisse: Array = []       ## [Zeit, ID, Text] im Anwendungsprotokoll (SRMSVC)


static func neu() -> KundenKontingent:
	var k := KundenKontingent.new()
	k.ereignisse = [
		["22.12.2026 08:41", 12325, "Der Benutzer KANZLEI\\s.lorenz hat den Grenzwert von 100 %% des Kontingents für %s auf SRV-DC01 überschritten. Grenzwert: 50,0 GB, belegt: 50,0 GB." % PFAD],
		["19.12.2026 16:02", 12325, "Der Benutzer KANZLEI\\scanner hat den Grenzwert von 85 %% des Kontingents für %s auf SRV-DC01 überschritten. Grenzwert: 50,0 GB, belegt: 42,6 GB." % PFAD],
	]
	return k


func belegt() -> float:
	var s := 0.0
	for o in ordner:
		s += float(ordner[o])
	return snappedf(s, 0.1)


func prozent() -> int:
	return int(round(belegt() / limit_gb * 100.0)) if aktiv else 0


func status() -> String:
	if not aktiv:
		return "Kein Kontingent"
	if belegt() >= limit_gb:
		return "Grenzwert erreicht (100 %)"
	if prozent() >= warnung:
		return "Warnstufe (%d %%)" % warnung
	return "OK"


## Datei mit gb speichern: leer = gespeichert, sonst Fehlertext wie im Explorer.
func speichern(gb: float) -> String:
	if aktiv and typ == "Hart" and belegt() + gb > limit_gb:
		return "Auf dem Datenträger ist nicht genügend Speicherplatz vorhanden. (0x80070070)\nZiel: %s" % UNC
	return ""


func aendern(neu_limit: float, neu_typ: String, neu_warnung: int) -> void:
	limit_gb = maxf(1.0, neu_limit)
	typ = neu_typ
	warnung = clampi(neu_warnung, 50, 100)
	Game.add_time(40)
	_melden("geändert", "%s GB, %s, Warnung %d %%" % [str(limit_gb), typ, warnung])


func loeschen() -> void:
	aktiv = false
	Game.add_time(15)
	_melden("gelöscht", "")


## Kopien im Scan-Eingang löschen (del … *Kopie*): nur Duplikate.
func kopien_loeschen() -> float:
	var weg := doppelte_gb
	ordner[SCAN] = snappedf(float(ordner[SCAN]) - doppelte_gb, 0.1)
	doppelte_gb = 0.0
	Game.add_time(30)
	_melden("Kopien gelöscht", "%.1f GB" % weg)
	return weg


## Alle Dateien im Scan-Eingang löschen (del … *): auch die noch nicht einsortierten Originale.
func alle_scans_loeschen() -> float:
	var weg := float(ordner[SCAN])
	originale_weg = float(ordner[SCAN]) - doppelte_gb > 0.0
	ordner[SCAN] = 0.0
	doppelte_gb = 0.0
	Game.add_time(30)
	_melden("alle Scans gelöscht", "%.1f GB" % weg)
	return weg


func bericht() -> String:
	var t := "Speicherbericht für %s (erstellt %s)\n\nGrößte Ordner:\n" % [UNC, "22.12.2026"]
	var namen: Array = ordner.keys()
	namen.sort_custom(func(a, b): return float(ordner[a]) > float(ordner[b]))
	for o in namen:
		t += "  %-16s %6.1f GB\n" % [o, float(ordner[o])]
	t += "\nDoppelte Dateien:\n"
	if doppelte_gb > 0.0:
		t += "  %s\\%s: 1.412 Dateien „Scan_2026-…  - Kopie (2).pdf“ bis „- Kopie (9).pdf“, %.1f GB\n  (gleicher Inhalt wie das jeweilige Original)\n" % [UNC, SCAN, doppelte_gb]
	else:
		t += "  keine gefunden\n"
	if Game.fall and Game.fall.has_method("bericht_gelesen"):
		Game.fall.bericht_gelesen()
	return t


func _melden(art: String, detail: String) -> void:
	if Game.fall:
		Game.fall.log_event("Kontingent %s %s" % [art, detail])
		if Game.fall.has_method("kontingent_geaendert"):
			Game.fall.kontingent_geaendert(art)
