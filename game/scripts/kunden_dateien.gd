class_name KundenDateien
extends RefCounted
## Dateien der Freigabe \\SRV-DC01\Ablage (Laufwerk G:) mit Schattenkopien (Vorgängerversionen), Auftrag 4.15.
## Wie unter Windows Server: Schattenkopien täglich um 07:00 und 12:00; Löschen auf Netzlaufwerken umgeht den
## Papierkorb. Wiederherstellen geht dateiweise (aus der geöffneten Version kopieren) oder für den ganzen Ordner
## (überschreibt neuere Änderungen anderer). Datei: [Name, Änderungsdatum, geändert von, Größe in KB, Inhalt].
## Kundendomaene.aktiv.dateien. Keine Geometrie.

const SERVER := "SRV-DC01"
const FREIGABE := "Ablage"

## Aktueller Stand: Ordner -> Dateien
var ordner := {}
## Schattenkopien, neueste zuerst: {zeit, ordner: {Ordner -> Dateien}}
var versionen: Array = []
var protokoll: Array = []


static func neu() -> KundenDateien:
	var k := KundenDateien.new()
	var urlaub := ["Urlaubsplan 2027.xlsx", "21.12.2026 11:02", "k.berg", 24, "Urlaubsplan 2027 – alle Mitarbeitenden eingetragen."]
	var telefon := ["Telefonliste.docx", "02.12.2026 08:15", "s.lorenz", 31, "Telefonliste der Kanzlei, Durchwahlen -10 bis -17."]
	var rech_heute := ["Rechnungsausgang Dezember.xlsx", "22.12.2026 08:55", "o.aydin", 88, "Rechnungsausgang Dezember – 41 Rechnungen, zuletzt RE-2026-1288 (heute 08:55, Ö. Aydin)."]
	var rech_gestern := ["Rechnungsausgang Dezember.xlsx", "21.12.2026 17:05", "o.aydin", 85, "Rechnungsausgang Dezember – 38 Rechnungen, zuletzt RE-2026-1285."]
	var rech_alt := ["Rechnungsausgang Dezember.xlsx", "20.12.2026 15:30", "o.aydin", 80, "Rechnungsausgang Dezember – 34 Rechnungen, zuletzt RE-2026-1281."]
	var frist_neu := ["Fristenkalender 2027.xlsx", "21.12.2026 16:40", "t.kaiser", 112, "Fristenkalender 2027 – 47 Fristen. Zuletzt eingetragen von Thomas Kaiser am 21.12.2026, 16:40: 9 neue Fristen (Az. 112/26 bis 120/26)."]
	var frist_alt := ["Fristenkalender 2027.xlsx", "18.12.2026 10:20", "s.lorenz", 104, "Fristenkalender 2027 – 38 Fristen. Stand 18.12.2026 (ohne die Fristen von Herrn Kaiser vom 21.12.)."]
	var muster := ["Vollmacht Muster.docx", "14.11.2026 09:00", "k.berg", 22, "Vollmacht (Muster)."]
	k.ordner = {
		"Verwaltung": [rech_heute, telefon, urlaub],
		"Vorlagen": [muster],
	}
	k.versionen = [
		{"zeit": "22.12.2026 07:00", "ordner": {"Verwaltung": [frist_neu, rech_gestern, telefon, urlaub], "Vorlagen": [muster]}},
		{"zeit": "21.12.2026 12:00", "ordner": {"Verwaltung": [frist_alt, rech_alt, telefon, urlaub], "Vorlagen": [muster]}},
		{"zeit": "21.12.2026 07:00", "ordner": {"Verwaltung": [frist_alt, rech_alt, telefon], "Vorlagen": [muster]}},
		{"zeit": "20.12.2026 12:00", "ordner": {"Verwaltung": [frist_alt, telefon], "Vorlagen": [muster]}},
	]
	return k


static func pfad(o: String = "") -> String:
	return "\\\\%s\\%s%s" % [SERVER, FREIGABE, ("\\" + o) if o != "" else ""]


func dateien(o: String) -> Array:
	return ordner.get(o, [])


func finde(o: String, name: String) -> Variant:
	for d in dateien(o):
		if d[0] == name:
			return d
	return null


func version(zeit: String) -> Dictionary:
	for v in versionen:
		if v["zeit"] == zeit:
			return v
	return {}


## Eine Datei aus einer Vorgängerversion zurück in den Ordner kopieren (vorhandene Datei wird ersetzt).
func kopieren(zeit: String, o: String, name: String) -> String:
	var v := version(zeit)
	if v.is_empty():
		return "Version nicht gefunden."
	var quelle = null
	for d in v["ordner"].get(o, []):
		if d[0] == name:
			quelle = d
	if quelle == null:
		return "Die Datei ist in dieser Version nicht vorhanden."
	var liste: Array = ordner[o]
	for i in liste.size():
		if liste[i][0] == name:
			liste.remove_at(i)
			break
	liste.append((quelle as Array).duplicate())
	Game.add_time(30)
	_log("Datei wiederhergestellt", "%s\\%s aus Version %s (Stand %s)" % [o, name, zeit, quelle[1]])
	if Game.fall and Game.fall.has_method("datei_wiederhergestellt"):
		Game.fall.datei_wiederhergestellt(zeit, o, name)
	return ""


## Den ganzen Ordner auf eine Vorgängerversion zurücksetzen: neuere Änderungen gehen verloren.
func ordner_zuruecksetzen(zeit: String, o: String) -> void:
	var v := version(zeit)
	if v.is_empty():
		return
	var neu: Array = []
	for d in v["ordner"].get(o, []):
		neu.append((d as Array).duplicate())
	ordner[o] = neu
	Game.add_time(60)
	_log("Ordner wiederhergestellt", "%s auf Stand %s" % [o, zeit])
	if Game.fall and Game.fall.has_method("ordner_wiederhergestellt"):
		Game.fall.ordner_wiederhergestellt(zeit, o)


func _log(art: String, detail: String) -> void:
	protokoll.append([art, detail])
	if Game.fall:
		Game.fall.log_event("%s: %s" % [art, detail])
