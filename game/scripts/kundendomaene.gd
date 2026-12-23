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
## Freigabeberechtigungen (Registerkarte „Freigabe“): wirken zusätzlich zu NTFS, es gilt das strengere Recht.
const FREIGABE_RECHTE := {"Authentifizierte Benutzer: Ändern": "Ändern", "Jeder: Lesen": "Lesen", "Jeder: Vollzugriff": "Vollzugriff"}
const FREIGABE_STANDARD := "Authentifizierte Benutzer: Ändern"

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
## Mindestlänge der Domänen-Kennwortrichtlinie (Default Domain Policy, Auftrag 4.44 ändert sie).
static var min_laenge := 10

var benutzer: Array = []         ## Dictionaries, siehe _b()
var gruppen: Dictionary = GRUPPEN.duplicate()   ## Name -> Beschreibung (neue Gruppen über gruppe_anlegen())
## Freigaben: [Name, Pfad, Beschreibung, NTFS [[Konto, Recht, geerbt?]], Freigabeberechtigung]
var freigaben: Array = []
var dns: KundenDNS = KundenDNS.neu()
var wolke: KundenWolke = KundenWolke.neu()
var geraete: KundenGeraete = KundenGeraete.neu()   ## Geräteverwaltung (geraete.wolke365.de)   ## Cloud-Mandant kanzlei-berg.de (admin.wolke365.de)   ## Zone kanzlei-berg.local auf SRV-DC01 (dnsmgmt.msc, nslookup)
var protokoll: Array = []        ## [Art, Anmeldename, Detail]
## Gruppenrichtlinienobjekte (veränderbar, ab 4.20): Name -> {ou, teil, einstellungen, sperre ({} oder aktiv/kennwort/sekunden)}
var gpos: Dictionary = {}
var app: KundenAppServer = null  ## Anwendungsserver SRV-APP01 (Auftrag 4.13), sonst null
var dateien: KundenDateien = null  ## Freigabe \\SRV-DC01\Ablage mit Schattenkopien (Auftrag 4.15), sonst null
var web: KundenWeb = null  ## Intranet auf SRV-APP01 mit HTTPS-Zertifikat (Auftrag 4.24), sonst null
var kontingent: KundenKontingent = null  ## Kontingente des Ressourcen-Managers auf SRV-DC01 (Auftrag 4.34), sonst null
var maildns: KundenMailDns = null  ## öffentliche Zone der Zweitdomäne berg-partner.de beim Registrar (Auftrag 4.33), sonst null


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
	for n in GPOS:
		d.gpos[n] = GPOS[n].duplicate(true)
		d.gpos[n]["sperre"] = {}
	for fr in FREIGABEN:
		var ntfs: Array = []
		for e in fr[3]:
			ntfs.append([e[0], e[1], false])
		d.freigaben.append([fr[0], fr[1], fr[2], ntfs, FREIGABE_STANDARD])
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


## Umbenennen (4.18): Vorname, Nachname, Anzeigename und Anmeldename; Gruppen und Rechte bleiben (gleiches Objekt).
func umbenennen(sam: String, vorname: String, nachname: String, sam_neu: String) -> String:
	var b = finde(sam)
	if b == null:
		return "Benutzer nicht gefunden."
	sam_neu = sam_neu.strip_edges().to_lower()
	if vorname.strip_edges() == "" or nachname.strip_edges() == "" or sam_neu == "":
		return "Vorname, Nachname und Benutzeranmeldename müssen angegeben werden."
	if sam_neu != b["sam"] and finde(sam_neu) != null:
		return "Der Anmeldename „%s“ ist in der Domäne bereits vorhanden." % sam_neu
	var alt: String = b["sam"]
	b["vorname"] = vorname.strip_edges()
	b["nachname"] = nachname.strip_edges()
	b["anzeige"] = "%s %s" % [b["vorname"], b["nachname"]]
	b["sam"] = sam_neu
	Game.add_time(Peripherie.eingabe_zeit(45))
	_log("Umbenannt", sam_neu, "vorher %s, Anzeigename „%s“" % [alt, b["anzeige"]])
	return ""


# ---------------------------------------------------------------- Gruppenrichtlinien (4.20)

## Benutzer-GPOs, die nach aktuellem Stand für eine OU gelten (Domäne und OU).
## Benutzer-GPOs, die für die OU gelten; mit Benutzer auch die Sicherheitsfilterung (4.32): Ein GPO mit `filter`
## (Gruppennamen) wirkt nur, wenn der Benutzer bei der Anmeldung (`token`, sonst `gruppen`) Mitglied war.
func gpos_fuer(ou: String, b: Variant = null) -> Array:
	var l: Array = []
	for n in gpos:
		var g: Dictionary = gpos[n]
		if g["teil"] in ["Benutzer", "Benutzer und Computer"] and (g["ou"] == "" or g["ou"] == ou):
			if b == null or _filter_ok(g, b):
				l.append(n)
	return l


## Verknüpfte Benutzer-GPOs, die die Sicherheitsfilterung für diesen Benutzer verweigert.
func gefiltert_fuer(ou: String, b: Dictionary) -> Array:
	var l: Array = []
	for n in gpos_fuer(ou):
		if not _filter_ok(gpos[n], b):
			l.append(n)
	return l


static func _filter_ok(g: Dictionary, b: Dictionary) -> bool:
	var f: Array = g.get("filter", [])
	if f.is_empty():
		return true
	var token: Array = b.get("token", b["gruppen"])
	for gr in f:
		if gr in token:
			return true
	return false


## Sicherheitsfilterung eines GPO setzen ([] = Authentifizierte Benutzer).
func gpo_filter(name: String, gruppen_: Array) -> void:
	gpos[name]["filter"] = gruppen_.duplicate()
	Game.add_time(Peripherie.eingabe_zeit(25))
	_log("GPO Sicherheitsfilterung", name, ", ".join(gruppen_) if not gruppen_.is_empty() else "Authentifizierte Benutzer")


## Neues GPO erstellen und mit einer OU verknüpfen ("" = Domäne). Liefert "" oder den Fehlertext.
func gpo_erstellen(name: String, ou: String) -> String:
	name = name.strip_edges()
	if name == "":
		return "Bitte einen Namen für das Gruppenrichtlinienobjekt eingeben."
	if gpos.has(name):
		return "Ein Gruppenrichtlinienobjekt mit dem Namen „%s“ ist bereits vorhanden." % name
	gpos[name] = {"ou": ou, "teil": "Benutzer", "einstellungen": "Keine Einstellungen definiert.", "sperre": {}}
	Game.add_time(Peripherie.eingabe_zeit(30))
	_log("GPO erstellt", name, "verknüpft mit %s" % (DOMAENE if ou == "" else ou))
	return ""


## Benutzerkonfiguration › Administrative Vorlagen › Systemsteuerung › Anpassung (Bildschirmschoner).
func gpo_bildschirmsperre(name: String, aktiv: bool, kennwort: bool, sekunden: int) -> void:
	var g: Dictionary = gpos[name]
	g["sperre"] = {"aktiv": aktiv, "kennwort": kennwort, "sekunden": sekunden}
	var teil := "Benutzerkonfiguration › Richtlinien › Administrative Vorlagen › Systemsteuerung › Anpassung:\n  Bildschirmschoner aktivieren: %s\n  Kennwortschutz des Bildschirmschoners verwenden: %s\n  Zeitlimit für Bildschirmschoner: %d Sekunden" % [
		"Aktiviert" if aktiv else "Deaktiviert", "Aktiviert" if kennwort else "Deaktiviert", sekunden]
	if g["teil"] == "Computer":
		g["teil"] = "Benutzer und Computer"
		g["einstellungen"] = str(g["einstellungen"]) + "\n\n" + teil
	else:
		g["einstellungen"] = teil
	Game.add_time(Peripherie.eingabe_zeit(60))
	_log("GPO bearbeitet", name, "Bildschirmschoner %s, Kennwort %s, %d s" % ["an" if aktiv else "aus", "ja" if kennwort else "nein", sekunden])


## Gruppenrichtlinienupdate aus der Konsole (Remote, wie „gpupdate /force“) für alle angemeldeten Benutzer einer OU.
func gp_update(ou: String) -> int:
	var n := 0
	for b in benutzer:
		if b["ou"] == ou and b.has("gp_gpos") and b["aktiviert"]:
			b["gp_ou"] = b["ou"]
			b["gp_gpos"] = gpos_fuer(b["ou"], b)
			b["gp_zeit"] = "22.12.2026 um 09:%02d:40" % ((int(Game.fall.game_time / 60.0) % 60) if Game.fall else 0)
			n += 1
	Game.add_time(30)
	_log("Gruppenrichtlinienupdate", ou, "%d Computer aktualisiert" % n)
	return n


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
	if kw.length() < min_laenge or klassen < 3 or name_drin:
		return "Das Kennwort entspricht nicht den Anforderungen der Kennwortrichtlinie.\n\nMindestens %d Zeichen, drei von vier Zeichenarten (Groß-, Kleinbuchstaben, Ziffern, Sonderzeichen), nicht der Benutzername." % min_laenge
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


## Effektiver Zugriff eines Benutzers auf eine Freigabe: höchstes NTFS-Recht über das Konto selbst, seine Gruppen
## und „Domänen-Benutzer“, begrenzt durch die Freigabeberechtigung (das strengere gilt); deaktiviert: keiner.
func zugriff(sam: String, freigabe: String) -> String:
	var b = finde(sam)
	var fr = freigabe_daten(freigabe)
	if b == null or not b["aktiviert"] or fr == null:
		return "Kein Zugriff"
	var wer: Array = b["gruppen"] + ["Domänen-Benutzer", sam]
	var best := "Kein Zugriff"
	for e in fr[3]:
		if e[0] in wer and RANG[e[1]] > RANG[best]:
			best = e[1]
	var grenze: String = FREIGABE_RECHTE[fr[4]]
	return grenze if RANG[grenze] < RANG[best] else best


func freigabe_daten(name: String) -> Variant:
	for fr in freigaben:
		if fr[0].to_lower() == name.to_lower():
			return fr
	return null


## Neue globale Sicherheitsgruppe. Liefert "" oder den Fehlertext.
func gruppe_anlegen(name: String, beschreibung: String) -> String:
	name = name.strip_edges()
	if name == "":
		return "Geben Sie einen Gruppennamen ein."
	for g in gruppen:
		if g.to_lower() == name.to_lower():
			return "Die Gruppe „%s“ ist bereits vorhanden." % g
	if finde(name) != null:
		return "Der Name „%s“ wird bereits von einem Benutzer verwendet." % name
	gruppen[name] = "Sicherheitsgruppe – Global" + ((" · " + beschreibung.strip_edges()) if beschreibung.strip_edges() != "" else "")
	Game.add_time(30)
	_log("Gruppe erstellt", name, beschreibung)
	return ""


func mitglieder(gruppe: String) -> Array:
	var m: Array = []
	for b in benutzer:
		if gruppe in b["gruppen"]:
			m.append(b["sam"])
	return m


## Neuer freigegebener Ordner unter D:\Daten: erbt NTFS vom übergeordneten Ordner (Admins, SYSTEM, Domänen-Benutzer: Lesen).
func freigabe_anlegen(name: String, beschreibung: String, recht: String) -> String:
	name = name.strip_edges()
	if name == "" or name.contains("\\") or name.contains("/"):
		return "Geben Sie einen gültigen Freigabenamen ein."
	if freigabe_daten(name) != null:
		return "Die Freigabe „%s“ ist bereits vorhanden." % name
	var ntfs: Array = [["Domänen-Admins", "Vollzugriff", true], ["SYSTEM", "Vollzugriff", true], ["Domänen-Benutzer", "Lesen", true]]
	freigaben.append([name, "D:\\Daten\\" + name, beschreibung.strip_edges(), ntfs, recht])
	Game.add_time(60)
	_log("Freigabe erstellt", name, recht)
	return ""


func freigabe_recht_setzen(name: String, recht: String) -> void:
	var fr = freigabe_daten(name)
	if fr != null and fr[4] != recht:
		fr[4] = recht
		Game.add_time(15)
		_log("Freigabeberechtigung", name, recht)


## NTFS-Eintrag setzen (vorhandener expliziter Eintrag wird ersetzt).
func ntfs_setzen(name: String, konto: String, recht: String) -> void:
	var fr = freigabe_daten(name)
	if fr == null:
		return
	for e in fr[3]:
		if e[0] == konto and not e[2]:
			e[1] = recht
			Game.add_time(20)
			_log("NTFS", name, "%s: %s" % [konto, recht])
			return
	fr[3].append([konto, recht, false])
	Game.add_time(20)
	_log("NTFS", name, "%s: %s" % [konto, recht])


## Entfernt einen Eintrag. Geerbte Einträge lassen sich erst nach „Vererbung deaktivieren“ entfernen.
func ntfs_entfernen(name: String, konto: String) -> String:
	var fr = freigabe_daten(name)
	if fr == null:
		return ""
	for e in fr[3]:
		if e[0] == konto:
			if e[2]:
				return "Der Eintrag „%s“ ist vom übergeordneten Ordner geerbt. Deaktivieren Sie zuerst die Vererbung (geerbte Berechtigungen in explizite umwandeln)." % konto
			fr[3].erase(e)
			Game.add_time(15)
			_log("NTFS entfernt", name, konto)
			return ""
	return ""


func vererbung_deaktivieren(name: String) -> void:
	var fr = freigabe_daten(name)
	if fr == null:
		return
	for e in fr[3]:
		e[2] = false
	Game.add_time(15)
	_log("Vererbung deaktiviert", name)


## Status für Listen und Eigenschaften.
static func status(b: Dictionary) -> String:
	if not b["aktiviert"]:
		return "Deaktiviert"
	if b["gesperrt"]:
		return "Gesperrt"
	if b.get("ablauf_tage") != null and int(b["ablauf_tage"]) < 0:
		return "Abgelaufen"
	return "Aktiv"


## Kontoablauf (Registerkarte „Konto“, „Konto läuft ab“, 4.25): Tage ab heute, null = nie.
func ablauf_setzen(sam: String, tage: Variant) -> void:
	var b = finde(sam)
	if b == null:
		return
	b["ablauf_tage"] = tage
	Game.add_time(15)
	_log("Kontoablauf geändert", sam, "nie" if tage == null else "Ende des " + KundenWeb.datum(int(tage)))
