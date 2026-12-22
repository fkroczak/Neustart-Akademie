class_name WerkstattSicherung
extends RefCounted
## Datensicherung des Werkstatt-Servers fs01 auf das Sicherungs-NAS im Serverschrank (Auftrag 7.5), bedient über die
## Weboberfläche am Werkstatt-PC. Wie bei gängiger Sicherungssoftware: ein täglicher Job (22:00), Wiederherstellungs-
## punkte im Repository, Aufbewahrung in Tagen; ist das Ziel voll, schlägt der Job fehl. Wird die Aufbewahrung
## verkürzt, entfernt die Bereinigung die ältesten Punkte. Wiederherstellungstest: Datei in einen Testordner.
## Keine Geometrie.

const KAPAZITAET := 8.0     ## TB auf dem NAS
const PUNKT_TB := 0.13      ## Größe eines Wiederherstellungspunkts (inkrementell + periodische Vollsicherung, gemittelt)
const AUFBEWAHRUNG := [7, 30, 90, 0]   ## Tage, 0 = unbegrenzt

var punkte := 61            ## vorhandene Wiederherstellungspunkte (täglich)
var aufbewahrung := 0       ## nach dem Update der Sicherungssoftware: unbegrenzt
var benachrichtigung := false
var verlauf: Array = [       ## [Datum, Ergebnis]
	["22.12.2026 22:00", ""],
	["21.12.2026 22:00", "Fehler: Zielspeicher voll (0 B frei)"],
	["20.12.2026 22:00", "Fehler: Zielspeicher voll (0 B frei)"],
	["19.12.2026 22:00", "Fehler: Zielspeicher voll (0 B frei)"],
	["18.12.2026 22:00", "Erfolgreich, mit Warnung: Zielspeicher zu 99 % belegt"],
	["17.12.2026 22:00", "Erfolgreich"],
]
var manuell_ok := false      ## Job nach der Behebung von Hand erfolgreich gestartet
var test_ok := false         ## Wiederherstellungstest erfolgreich
var alle_geloescht := false


static func neu() -> WerkstattSicherung:
	var s := WerkstattSicherung.new()
	s.verlauf.remove_at(0)   # heute läuft der Job erst um 22:00
	return s


func belegt() -> float:
	return minf(KAPAZITAET, punkte * PUNKT_TB + 0.0)


func frei() -> float:
	return maxf(0.0, KAPAZITAET - punkte * PUNKT_TB)


static func tage_text(t: int) -> String:
	return "unbegrenzt" if t == 0 else "%d Tage" % t


## Aufbewahrung setzen; die Bereinigung entfernt sofort die überzähligen ältesten Punkte.
func aufbewahrung_setzen(t: int) -> int:
	aufbewahrung = t
	var weg := 0
	if t > 0 and punkte > t:
		weg = punkte - t
		punkte = t
	Game.add_time(Peripherie.eingabe_zeit(20) + (120 if weg > 0 else 0))
	_log("Aufbewahrung %s%s" % [tage_text(t), (", %d alte Punkte bereinigt" % weg) if weg > 0 else ""])
	if Game.fall and Game.fall.has_method("sicherung_geaendert"):
		Game.fall.sicherung_geaendert("aufbewahrung")
	return weg


func alle_loeschen() -> void:
	punkte = 0
	alle_geloescht = true
	Game.add_time(60)
	_log("ALLE Wiederherstellungspunkte gelöscht")
	if Game.fall and Game.fall.has_method("sicherung_geaendert"):
		Game.fall.sicherung_geaendert("alle")


## Job von Hand starten: braucht Platz für einen Punkt.
func job_starten() -> String:
	Game.add_time(1800)   # inkrementelle Sicherung von fs01, rund eine halbe Stunde
	var ok := frei() >= PUNKT_TB
	if ok:
		punkte += 1
		if aufbewahrung > 0 and punkte > aufbewahrung:
			punkte = aufbewahrung
	var e := "Erfolgreich" if ok else "Fehler: Zielspeicher voll (0 B frei)"
	verlauf.push_front(["22.12.2026 (manuell)", e])
	manuell_ok = ok
	_log("Job manuell gestartet: %s" % e)
	if Game.fall and Game.fall.has_method("sicherung_geaendert"):
		Game.fall.sicherung_geaendert("job")
	return e


## Testdatei aus dem neuesten Punkt in einen Testordner wiederherstellen.
func wiederherstellung_testen() -> String:
	Game.add_time(180)
	if punkte == 0:
		test_ok = false
		_log("Wiederherstellungstest: kein Wiederherstellungspunkt vorhanden")
		return "Fehler: Keine Wiederherstellungspunkte vorhanden."
	test_ok = manuell_ok
	var stand := "22.12.2026 (manuell)" if manuell_ok else "18.12.2026 22:00"
	_log("Wiederherstellungstest: Prüfdatei aus Punkt %s wiederhergestellt" % stand)
	return "Erfolgreich: \\\\fs01\\daten\\IT\\Prüfdatei.txt aus dem Punkt vom %s nach D:\\Restore-Test wiederhergestellt, Inhalt geprüft." % stand


func benachrichtigung_setzen(an: bool) -> void:
	benachrichtigung = an
	Game.add_time(Peripherie.eingabe_zeit(20))
	_log("E-Mail-Benachrichtigung bei Fehler/Warnung an it@werkstatt.local: %s" % ("ein" if an else "aus"))


func letzter_status() -> String:
	return str(verlauf[0][1])


func _log(t: String) -> void:
	if Game.fall:
		Game.fall.log_event("Sicherung: " + t)
