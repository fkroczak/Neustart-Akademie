class_name KundenGeraete
extends RefCounted
## Geräteverwaltung des Cloud-Mandanten (Kapitel 4, fiktive „Wolke 365 Geräteverwaltung“, aufgebaut wie
## gängige MDM-Dienste): registrierte Geräte, Gerätegruppen, Richtlinien mit Zuweisung. Konform ist ein Gerät,
## wenn es die Konformitätsrichtlinie erfüllt (Laufwerkverschlüsselung an, Fenster OS ab 11.4). Profile und
## Update-Ringe wirken nur auf Geräte in den zugewiesenen Gruppen, und erst nach einer Synchronisierung.
## Nicht konforme Geräte sperrt der bedingte Zugriff vom Postfach aus. Kundendomaene.aktiv.geraete. Keine Geometrie.

const MIN_VERSION := "11.4"
const AKTUELL := "11.4.2610"

## Geräte: {name, benutzer, os, verschluesselt, gruppen, sync, schluessel, schluessel_id (erste Gruppe der Kennung, wie sie der Wiederherstellungsbildschirm zeigt)}
var geraete: Array = []
const GRUPPEN := {
	"Notebooks": "Laufwerkverschlüsselung, Update-Ring Standard",
	"Arbeitsplatz-PCs": "Update-Ring Standard",
}
## Richtlinien: {name, typ, zuweisung, regeln, aktiv}
var richtlinien: Array = []


static func neu() -> KundenGeraete:
	var k := KundenGeraete.new()
	k.geraete = [
		_g("NB-BERG-01", "k.berg", AKTUELL, true, ["Notebooks"]),
		_g("NB-KAISER-01", "t.kaiser", AKTUELL, true, ["Notebooks"]),
		_g("PC-EMPFANG", "s.lorenz", AKTUELL, true, ["Arbeitsplatz-PCs"]),
		_g("PC-BUCHHALTUNG", "o.aydin", AKTUELL, true, ["Arbeitsplatz-PCs"]),
	]
	k.richtlinien = [
		{"name": "Konformität Fenster OS", "typ": "Konformitätsrichtlinie", "zuweisung": "Alle Geräte",
			"regeln": "Laufwerkverschlüsselung erforderlich, Fenster OS mindestens %s" % MIN_VERSION, "aktiv": true},
		{"name": "Laufwerkverschlüsselung", "typ": "Konfigurationsprofil", "zuweisung": "Notebooks",
			"regeln": "Systemlaufwerk verschlüsseln, Wiederherstellungsschlüssel im Mandanten sichern", "aktiv": true},
		{"name": "Update-Ring Standard", "typ": "Update-Ring", "zuweisung": "Notebooks, Arbeitsplatz-PCs",
			"regeln": "Qualitäts- und Funktionsupdates, Installation außerhalb der Arbeitszeit", "aktiv": true},
		{"name": "Postfach nur für konforme Geräte", "typ": "Bedingter Zugriff", "zuweisung": "Alle Benutzer",
			"regeln": "E-Mail und Dateien nur von Geräten, die als konform gelten", "aktiv": true},
	]
	return k


static func _g(name: String, benutzer: String, os: String, versch: bool, gruppen: Array) -> Dictionary:
	return {"name": name, "benutzer": benutzer, "os": os, "verschluesselt": versch, "gruppen": gruppen.duplicate(),
		"sync": "heute 07:12", "schluessel": schluessel_fuer(name) if versch else "", "schluessel_id": id_fuer(name) if versch else ""}


## Schlüssel-ID (Kennung des Wiederherstellungsschlüssels): 8 Hex-Ziffern, die auch der Wiederherstellungsbildschirm zeigt.
static func id_fuer(name: String) -> String:
	return ("%08X" % (absi(hash(name + "#id")) % 0xFFFFFFFF))


## Nach dem Herausgeben eines Schlüssels: neuen Schlüssel erzeugen lassen (der alte ist danach ungültig).
func schluessel_rotieren(name: String) -> void:
	var g = finde(name)
	if g == null or not g["verschluesselt"]:
		return
	var n: int = g.get("rotiert", 0) + 1
	g["rotiert"] = n
	g["schluessel"] = schluessel_fuer("%s#%d" % [name, n])
	g["schluessel_id"] = id_fuer("%s#%d" % [name, n])
	Game.add_time(30)
	_melden("Schlüssel rotiert", name, "neue Schlüssel-ID " + g["schluessel_id"])


## Wiederherstellungsschlüssel wie bei der Laufwerkverschlüsselung unter Windows: 8 Blöcke à 6 Ziffern.
static func schluessel_fuer(name: String) -> String:
	var h := absi(hash(name))
	var t: Array = []
	for i in 8:
		t.append("%06d" % ((h / (i + 3) + i * 104_729) % 1_000_000))
	return "-".join(t)


func finde(name: String) -> Variant:
	for g in geraete:
		if g["name"] == name:
			return g
	return null


func richtlinie(name: String) -> Dictionary:
	for r in richtlinien:
		if r["name"] == name:
			return r
	return {}


static func _version_ok(v: String) -> bool:
	var a := v.split(".")
	var m := MIN_VERSION.split(".")
	return int(a[0]) > int(m[0]) or (int(a[0]) == int(m[0]) and int(a[1]) >= int(m[1]))


## Gründe, warum ein Gerät nicht konform ist ([] = konform).
func gruende(g: Dictionary) -> Array:
	if not richtlinie("Konformität Fenster OS")["aktiv"]:
		return []
	var r: Array = []
	if not g["verschluesselt"]:
		r.append("Laufwerkverschlüsselung: erforderlich, Gerät: aus")
	if not _version_ok(g["os"]):
		r.append("Betriebssystemversion: mindestens %s, Gerät: %s" % [MIN_VERSION, g["os"]])
	return r


func konform(g: Dictionary) -> bool:
	return gruende(g).is_empty()


func gruppe_setzen(name: String, gruppe: String, rein: bool) -> void:
	var g = finde(name)
	if g == null:
		return
	if rein and not gruppe in g["gruppen"]:
		g["gruppen"].append(gruppe)
	elif not rein:
		g["gruppen"].erase(gruppe)
	Game.add_time(Peripherie.eingabe_zeit(20))
	_melden("Gruppe " + ("hinzugefügt" if rein else "entfernt"), name, gruppe)


## Synchronisieren: Das Gerät holt Profile und Updates seiner Gruppen ab.
## Verschlüsseln und Funktionsupdate dauern auf dem Gerät eine Weile (Spielzeit).
func synchronisieren(name: String) -> void:
	var g = finde(name)
	if g == null:
		return
	var dauer := 60
	for gr in g["gruppen"]:
		var profile: String = GRUPPEN.get(gr, "")
		if "Laufwerkverschlüsselung" in profile and not g["verschluesselt"]:
			g["verschluesselt"] = true
			g["schluessel"] = schluessel_fuer(g["name"])
			g["schluessel_id"] = id_fuer(g["name"])
			dauer += 600
		if "Update-Ring" in profile and g["os"] != AKTUELL:
			g["os"] = AKTUELL
			dauer += 900
	g["sync"] = "gerade eben"
	Game.add_time(dauer)
	_melden("Synchronisiert", name, "konform" if konform(g) else "nicht konform")


func richtlinie_aktiv(name: String, an: bool) -> void:
	var r := richtlinie(name)
	if r.is_empty() or r["aktiv"] == an:
		return
	r["aktiv"] = an
	Game.add_time(15)
	_melden("Richtlinie " + ("aktiviert" if an else "deaktiviert"), name, r["typ"])


func _melden(art: String, name: String, detail: String) -> void:
	if Game.fall:
		Game.fall.log_event("Geräteverwaltung: %s %s – %s" % [art, name, detail])
		if Game.fall.has_method("geraete_geaendert"):
			Game.fall.geraete_geaendert(art, name, detail)
