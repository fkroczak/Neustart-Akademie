class_name MemTest
extends RefCounted
## MemTest86+ (Open Source) vom Boot-Stick (Auftrag 2.2): prüft den eingebauten Arbeitsspeicher in
## Durchläufen (Pass) aus mehreren Testmustern. Ein defekter Riegel liefert früh im ersten Durchlauf
## Fehler; welche Adresse zu welchem Riegel gehört, zeigt MemTest86+ nicht verlässlich – deshalb
## Ausschlussverfahren: Riegel einzeln testen. Aussagekräftig ist erst ein vollständiger Durchlauf.
## [Esc] beendet und startet neu. Quelle: memtest.org (Testmuster, Pass/Errors-Anzeige).
## Keine Koordinaten; Anzeige als Text auf dem Monitor über GamingPC.bios_text().

const PASS_PRO_RIEGEL := 720.0   ## Spielsekunden je 16-GB-Riegel und Durchlauf (DDR5)
const ERSTER_FEHLER := 0.15      ## Anteil des ersten Durchlaufs, ab dem ein defekter Riegel Fehler zeigt
const TESTS := ["Address test, own address", "Moving inversions, 1s & 0s", "Moving inversions, 8 bit pattern",
	"Moving inversions, random", "Block move", "Moving inversions, 32 bit", "Random number sequence",
	"Modulo 20, random", "Bit fade test"]

var pc = null                    ## GamingPC
var bestueckung := ""            ## z. B. "A2+B2" zum Startzeitpunkt
var defekt := false              ## ein defekter Riegel steckt oder der Speicher läuft außerhalb der Spezifikation
var oc := false                  ## Speicher manuell übertaktet (Auftrag 3.3)
var fortschritt := 0.0           ## Durchläufe (1.0 = ein voller Pass)
var fehler := 0


func _init(pc_) -> void:
	pc = pc_
	bestueckung = "+".join(pc.ram_slots_belegt())
	oc = pc.cmos.ram_oc
	defekt = pc.ram_defekt_eingebaut() or oc
	if Game.fall:
		Game.fall.log_event("MemTest86+ gestartet (%s)" % bestueckung)


func riegel() -> int:
	return maxi(1, pc.ram_slots_belegt().size())


func zeit(sek: float) -> void:
	fortschritt += sek / (PASS_PRO_RIEGEL * riegel())
	if defekt and fortschritt >= ERSTER_FEHLER:
		fehler = int((fortschritt - ERSTER_FEHLER) * 240.0) + 1


func durchlaeufe() -> int:
	return int(fortschritt)


## Vorspulen (Tests): Zeit vergeht im Fall und im Test.
func vorspulen(sek: float) -> void:
	Game.add_time(sek)
	zeit(sek)


## Beenden mit [Esc]: Ergebnis an den Fall melden.
func ergebnis() -> Dictionary:
	return {"bestueckung": bestueckung, "fehler": fehler, "passes": durchlaeufe(), "defekt": defekt, "oc": oc}


func text() -> String:
	var anteil := fmod(fortschritt, 1.0)
	var test_nr := mini(TESTS.size() - 1, int(anteil * TESTS.size()))
	var s := "MemTest86+   |   DDR5 %d GB (%s)\n\n" % [16 * riegel(), bestueckung]
	s += "Speicher: %s\n" % pc.cmos.ram_text()
	s += "Pass %d   %d %%   Test %d: %s\n" % [durchlaeufe() + 1, int(anteil * 100), test_nr + 1, TESTS[test_nr]]
	s += "Abgeschlossene Durchläufe: %d   Errors: %d\n" % [durchlaeufe(), fehler]
	if fehler > 0:
		s += "\nFEHLER  Adresse 0x4_7A3C_2F40  erwartet 0xFFFFFFFF  gelesen 0xFFFBFFFF\n"
	elif durchlaeufe() >= 1:
		s += "\n** Pass complete, no errors **\n"
	s += "\n[Esc] beenden (Neustart)"
	return s
