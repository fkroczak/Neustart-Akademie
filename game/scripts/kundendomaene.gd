class_name Kundendomaene
extends RefCounted
## Active Directory eines Kunden (Kapitel 4, fiktive Kanzlei Berg): Domäne kanzlei-berg.local mit dem
## Domänencontroller SRV-DC01. Benutzer, Gruppen, Organisationseinheiten (OU), Kontosperre und Kennwortrichtlinie
## wie bei Windows Server: mindestens 10 Zeichen, Komplexität (3 von 4 Zeichenklassen), nicht der Anmeldename.
## Der Admin-PC im Systemhaus verwaltet sie per VPN mit den Verwaltungstools (RSAT, fenster_ad.gd).
## Kundendomaene.aktiv ist die Domäne des laufenden Falls (sonst null). Keine Geometrie.

const DOMAENE := "kanzlei-berg.local"
const NETBIOS := "KANZLEI-BERG"
const DC := "SRV-DC01"
const DC_IP := "192.168.50.10"
const OU_MA := "Mitarbeiter"
const OU_AUS := "Ausgeschieden"
const OUS := ["Mitarbeiter", "Ausgeschieden", "Computer", "Users"]
const GRUPPEN := {
	"Alle Mitarbeiter": "Sicherheitsgruppe – Global · Grundzugriff (Laufwerk G:, Drucker)",
	"Buchhaltung": "Sicherheitsgruppe – Global · Freigabe \\\\SRV-DC01\\Buchhaltung",
	"Sekretariat": "Sicherheitsgruppe – Global · Freigabe \\\\SRV-DC01\\Sekretariat",
	"Anwälte": "Sicherheitsgruppe – Global · Freigabe \\\\SRV-DC01\\Akten",
	"Domänen-Admins": "Sicherheitsgruppe – Global · Vollzugriff auf die Domäne (nur IT-Dienstleister)",
}

## Freigaben auf SRV-DC01: Freigabeberechtigung „Authentifizierte Benutzer: Ändern“, gesteuert wird über NTFS
## (Best Practice): [Name, Pfad, Beschreibung, NTFS-Einträge [Konto/Gruppe, Recht]]
const FREIGABEN := [
	["Ablage", "D:\\Daten\\Ablage", "Gemeinsame Ablage (Laufwerk G:)", [["Alle Mitarbeiter", "Ändern"], ["Domänen-Admins", "Vollzugriff"], ["SYSTEM", "Vollzugriff"]]],
	["Akten", "D:\\Daten\\Akten", "Mandantenakten", [["Anwälte", "Ändern"], ["Sekretariat", "Lesen"], ["Domänen-Admins", "Vollzugriff"], ["SYSTEM", "Vollzugriff"]]],
	["Buchhaltung", "D:\\Daten\\Buchhaltung", "Finanzbuchhaltung, Lohn", [["Buchhaltung", "Ändern"], ["Domänen-Admins", "Vollzugriff"], ["SYSTEM", "Vollzugriff"]]],
	["Sekretariat", "D:\\Daten\\Sekretariat", "Vorlagen, Termine", [["Sekretariat", "Ändern"], ["Anwälte", "Lesen"], ["Domänen-Admins", "Vollzugriff"], ["SYSTEM", "Vollzugriff"]]],
]
const RANG := {"Kein Zugriff": 0, "Lesen": 1, "Ändern": 2, "Vollzugriff": 3}

## Gruppenrichtlinienobjekte (gpmc.msc, gpresult): Name -> {ou (Verknüpfung, "" = Domäne), teil, einstellungen}
const GPOS := {
	"Default Domain Policy": {"ou": "", "teil": "Computer",
		"einstellungen": "Computerkonfiguration › Richtlinien › Kontorichtlinien:\n  Kennwort mindestens 10 Zeichen, Komplexität\n  Kontosperrung nach 5 Fehlversuchen"},
	"Kanzlei – Laufwerke": {"ou": OU_MA, "teil": "Benutzer",
		"einstellungen": "Benutzerkonfiguration › Einstellungen › Laufwerkzuordnungen:\n  G: = \\\\SRV-DC01\\Ablage (Aktualisieren)\n  S: = \\\\SRV-DC01\\Sekretariat (nur Gruppe Sekretariat)"},
	"Kanzlei – Drucker": {"ou": OU_MA, "teil": "Benutzer",
		"einstellungen": "Benutzerkonfiguration › Einstellungen › Drucker:\n  \\\\SRV-DC01\\Kanzlei-Laser (Standarddrucker)"},
}

static var aktiv: Kundendomaene = null

var benutzer: Array = []         ## Dictionaries, siehe _b()
var dns: KundenDNS = KundenDNS.neu()
var wolke: KundenWolke = KundenWolke.neu()
var geraete: KundenGeraete = KundenGeraete.neu()   ## Geräteverwaltung (geraete.wolke365.de)   ## Cloud-Mandant kanzlei-berg.de (admin.wolke365.de)   ## Zone kanzlei-berg.local auf SRV-DC01 (dnsmgmt.msc, nslookup)
var protokoll: Array = []        ## [Art, Anmeldename, Detail]


static func neu() -> Kundendomaene:
	var d := Kundendomaene.new()
	d.benutzer = [
		_b("Katrin", "Berg", "k.berg", OU_MA, ["Alle Mitarbeiter", "Anwälte"], "Kanzleileitung"),
		_b("Thomas", "Kaiser", "t.kaiser", OU_MA, ["Alle Mitarbeiter", "Anwälte"], "Rechtsanwalt"),
		_b("Sabine", "Lorenz", "s.lorenz", OU_MA, ["Alle Mitarbeiter", "Sekretariat"], "Sekretariat"),
		_b("Ömer", "Aydin", "o.aydin", OU_MA, ["Alle Mitarbeiter", "Buchhaltung"], "Buchhaltung"),
		_b("Peter", "Hahn", "p.hahn", OU_AUS, [], "ausgeschieden 06/2026"),
		_b("Systemhaus", "Admin", "adm.systemhaus", "Users", ["Domänen-Admins"], "IT-Dienstleister (Neustart-Akademie)"),
	]
	d.benutzer[4]["aktiviert"] = false
	return d


static func _b(vorname: String, nachname: String, sam: String, ou: String, gruppen: Array, beschreibung: String) -> Dictionary:
	return {"vorname": vorname, "nachname": nachname, "anzeige": "%s %s" % [vorname, nachname], "sam": sam, "ou": ou,
		"gruppen": gruppen.duplicate(), "beschreibung": beschreibung, "aktiviert": true, "gesperrt": false,
		"aendern": false, "kennwort": "(gesetzt)", "fehlversuche": 0}


func finde(sam: String) -> Variant:
	for b in benutzer:
		if b["sam"] == sam.to_lower():
			return b
	return null


func in_ou(ou: String) -> Array:
	return benutzer.filter(func(b): return b["ou"] == ou)


func _log(art: String, sam: String, detail := "") -> void:
	protokoll.append([art, sam, detail])
	if Game.fall:
		Game.fall.log_event("AD: %s %s%s" % [art, sam, (" – " + detail) if detail != "" else ""])
		if Game.fall.has_method("ad_geaendert"):
			Game.fall.ad_geaendert(art, sam, detail)


## Prüft ein Kennwort gegen die Standard-Kennwortrichtlinie. Liefert "" oder den Fehlertext.
static func kennwort_fehler(kw: String, sam: String, vorname := "", nachname := "") -> String:
	var klassen := 0
	for r in ["[a-zäöüß]", "[A-ZÄÖÜ]", "[0-9]", "[^a-zA-Z0-9äöüßÄÖÜ]"]:
		var re := RegEx.new()
		re.compile(r)
		if re.search(kw) != null:
			klassen += 1
	var klein := kw.to_lower()
	var name_drin: bool = (sam != "" and sam.to_lower() in klein) or (nachname.length() >= 3 and nachname.to_lower() in klein)
	if kw.length() < 10 or klassen < 3 or name_drin:
		return "Das Kennwort entspricht nicht den Anforderungen der Kennwortrichtlinie.\n\nMindestens 10 Zeichen, drei von vier Zeichenarten (Groß-, Kleinbuchstaben, Ziffern, Sonderzeichen), nicht der Benutzername."
	return ""


## Neuer Benutzer (Dialog „Neues Objekt – Benutzer“). Liefert "" oder den Fehlertext.
func anlegen(vorname: String, nachname: String, sam: String, ou: String, kw: String, aendern: bool) -> String:
	sam = sam.strip_edges().to_lower()
	if vorname.strip_edges() == "" or nachname.strip_edges() == "" or sam == "":
		return "Vorname, Nachname und Benutzeranmeldename müssen angegeben werden."
	if finde(sam) != null:
		return "Der Anmeldename „%s“ ist in der Domäne bereits vorhanden." % sam
	var f := kennwort_fehler(kw, sam, vorname, nachname)
	if f != "":
		return f
	var b := _b(vorname.strip_edges(), nachname.strip_edges(), sam, ou, ["Domänen-Benutzer"], "")
	b["gruppen"] = []
	b["aendern"] = aendern
	b["kennwort"] = kw
	benutzer.append(b)
	Game.add_time(Peripherie.eingabe_zeit(90))
	_log("Benutzer angelegt", sam, "OU %s%s" % [ou, ", Kennwortänderung bei nächster Anmeldung" if aendern else ""])
	return ""


func kennwort_zuruecksetzen(sam: String, kw: String, aendern: bool, entsperren: bool) -> String:
	var b = finde(sam)
	if b == null:
		return "Benutzer nicht gefunden."
	var f := kennwort_fehler(kw, sam, b["vorname"], b["nachname"])
	if f != "":
		return f
	b["kennwort"] = kw
	b["aendern"] = aendern
	if entsperren and b["gesperrt"]:
		b["gesperrt"] = false
		b["fehlversuche"] = 0
		_log("Konto entsperrt", sam)
	Game.add_time(Peripherie.eingabe_zeit(40))
	_log("Kennwort zurückgesetzt", sam, "Änderung bei nächster Anmeldung" if aendern else "ohne Änderungspflicht")
	return ""


func entsperren(sam: String) -> void:
	var b = finde(sam)
	if b != null and b["gesperrt"]:
		b["gesperrt"] = false
		b["fehlversuche"] = 0
		Game.add_time(10)
		_log("Konto entsperrt", sam)


func gruppe_hinzu(sam: String, gruppe: String) -> void:
	var b = finde(sam)
	if b != null and gruppe not in b["gruppen"]:
		b["gruppen"].append(gruppe)
		Game.add_time(15)
		_log("Gruppe hinzugefügt", sam, gruppe)


func gruppe_entfernen(sam: String, gruppe: String) -> void:
	var b = finde(sam)
	if b != null and gruppe in b["gruppen"]:
		b["gruppen"].erase(gruppe)
		Game.add_time(10)
		_log("Gruppe entfernt", sam, gruppe)


func aktivieren(sam: String, an: bool) -> void:
	var b = finde(sam)
	if b != null and b["aktiviert"] != an:
		b["aktiviert"] = an
		Game.add_time(10)
		_log("Konto aktiviert" if an else "Konto deaktiviert", sam)


func verschieben(sam: String, ou: String) -> void:
	var b = finde(sam)
	if b != null and b["ou"] != ou:
		b["ou"] = ou
		Game.add_time(10)
		_log("Verschoben", sam, "OU " + ou)


func loeschen(sam: String) -> void:
	var b = finde(sam)
	if b != null:
		benutzer.erase(b)
		Game.add_time(10)
		_log("Gelöscht", sam)


## Effektiver Zugriff eines Benutzers auf eine Freigabe (höchstes Recht über seine Gruppen; deaktivierte Konten: keiner).
func zugriff(sam: String, freigabe: String) -> String:
	var b = finde(sam)
	if b == null or not b["aktiviert"]:
		return "Kein Zugriff"
	var gruppen: Array = b["gruppen"]
	var best := "Kein Zugriff"
	for fr in FREIGABEN:
		if fr[0] != freigabe:
			continue
		for e in fr[3]:
			if e[0] in gruppen and RANG[e[1]] > RANG[best]:
				best = e[1]
	return best


## Status für Listen und Eigenschaften.
static func status(b: Dictionary) -> String:
	if not b["aktiviert"]:
		return "Deaktiviert"
	if b["gesperrt"]:
		return "Gesperrt"
	return "Aktiv"
