class_name KundenWolke
extends RefCounted
## Cloud-Mandant der Kundendomäne (Kapitel 4, fiktives „Wolke 365“): Benutzer mit Lizenzen, Postfächern und
## freigegebenen Postfächern, wie im Admin Center eines Office-Cloud-Dienstes. Regeln wie in der Praxis:
## Lizenzen sind gezählt; wer ausscheidet, dessen Postfach wird erst in ein freigegebenes Postfach umgewandelt
## (braucht bis 50 GB keine Lizenz), dann wird die Lizenz frei. Lizenz ohne Umwandeln entziehen = Postfach wird
## nach 30 Tagen endgültig gelöscht. Zugriff auf freigegebene Postfächer: Vollzugriff, „Senden als“.
## Mehrstufige Anmeldung (MFA) je Benutzer: Authenticator-App auf einem Gerät; „Erneute Registrierung verlangen“
## löscht die Methode, „Sitzungen widerrufen“ meldet alle Geräte ab (4.8). Anmeldeprotokoll in `anmeldungen`.
## Postfachgröße (4.11): Kontingent 50 GB (Warnung ab 49 GB, Senden gesperrt ab 49,5 GB, ab 50 GB auch Empfangen),
## Archivpostfach (Onlinearchiv) und Standard-Aufbewahrungsrichtlinie „älter als 2 Jahre ins Archiv“.
## Gruppen (4.14): Verteilerliste, Wolke-365-Gruppe, E-Mail-aktivierte Sicherheitsgruppe, Sicherheitsgruppe; wie in der
## Praxis dürfen neue Gruppen standardmäßig nur intern angeschrieben werden (externe Absender: 550 5.7.133).
## Räume (4.16): Raumpostfächer ohne Lizenz mit Kapazität, Ort und Buchungsoptionen (automatisch annehmen, Konflikte
## zulassen); ab Werk nimmt ein Raum Anfragen automatisch an und lehnt Überschneidungen ab, wie in der Praxis.
## Posteingangsregeln je Benutzer (`regeln`) und Kennwort zurücksetzen (4.27, kompromittiertes Konto).
## Kalenderberechtigungen je Benutzer (4.28, `kalender`: upn -> Stufe aus `KALENDER_STUFEN`; Standard für alle in der
## Organisation = „Verfügbarkeit“), private Elemente nur für ausgewählte Stellvertretungen (`kalender_privat`).
## Bedingter Zugriff (4.30, `ca`): Richtlinien „alle Benutzer, alle Cloud-Apps, MFA verlangen“ mit Ausnahmen und Status
## Nur Bericht / Ein / Aus; braucht die Zusatzlizenz `ca_lizenz` (wie Entra ID P1 bei echten Diensten). `ca_wirkung()`
## bewertet eine Anmeldung je Benutzer (Was-wäre-wenn), `ca_bericht()` die Auswirkungen im Modus „Nur Bericht“.
## Kundendomaene.aktiv.wolke. Keine Geometrie.

const MANDANT := "kanzlei-berg.de"
const PRODUKT := "Wolke 365 Business Standard"
const LIZENZEN_GEKAUFT := 5
const KONTINGENT := 50.0       ## GB je Benutzerpostfach (auch beim größeren Tarif)
const WARNUNG_GB := 49.0
const SENDEN_STOP_GB := 49.5
## Automatische Antworten (4.12): Zeitraum der Abwesenheit und Textbausteine zur Auswahl.
const ABWESEND_VON := "23.12.2026 17:00"
const ABWESEND_BIS := "08.01.2027 08:00"
const TEXTE_INTERN := [
	"Ich bin bis einschließlich 07.01.2027 im Urlaub. Vertretung: Thomas Kaiser (t.kaiser@kanzlei-berg.de, Durchwahl -14).",
	"Bin weg.",
]
const TEXTE_EXTERN := [
	"Vielen Dank für Ihre Nachricht. Ich bin bis einschließlich 07.01.2027 nicht im Büro. In dringenden Fällen wenden Sie sich bitte an info@kanzlei-berg.de oder 0421 556 60-0.",
	"Bin bis 07.01. auf Teneriffa! Privat erreichbar unter 0171 2345678. Das Büro ist über die Feiertage nicht besetzt.",
]
## Kalenderberechtigungen wie im Kalender echter Office-Dienste (Index = Stufe).
const KALENDER_STUFEN := ["Keine", "Verfügbarkeit (nur frei/gebucht)", "Prüfer (alle Details lesen)",
	"Bearbeiter (lesen, anlegen, ändern)", "Stellvertretung (Bearbeiter + Besprechungsanfragen)"]
const KALENDER_STANDARD := 1
const VORLAEUFIG := "Kb-4127-Start!"   ## vorläufiges Kennwort beim Zurücksetzen (Spielwert, kein echtes Geheimnis)
const WEITERLEITUNG_ZIELE := ["", "t.kaiser@kanzlei-berg.de", "sabine.lorenz@privatpost.de"]

## Gruppentypen wie im Admin Center: ob sie eine Adresse haben und wohin Mails gehen.
const GRUPPENTYPEN := ["Wolke-365-Gruppe", "Verteilerliste", "E-Mail-aktivierte Sicherheitsgruppe", "Sicherheitsgruppe"]

## Benutzer: {anzeige, upn, lizenz (bool), postfach ("Benutzer", "Freigegeben", ""), aktiv (Anmeldung erlaubt), loeschung (Postfach wird gelöscht)}
var benutzer: Array = []
## Freigegebene Postfächer: Name -> {adresse, vollzugriff: [upn], senden_als: [upn]}
var freigegeben := {}
var protokoll: Array = []
## Anmeldeprotokoll: [Zeit, upn, Gerät/App, Ergebnis]
var anmeldungen: Array = []
## Gruppen: Name -> {typ, adresse ("" bei Sicherheitsgruppe), mitglieder: [upn], extern (externe Absender erlaubt)}
var gruppen := {}
## Räume: Name -> {adresse, kapazitaet, ort, auto (Anfragen automatisch annehmen), konflikte (Überschneidungen zulassen), buchungen: [[von, bis, wer]]}
var raeume := {}
## Bedingter Zugriff: [{name, ausnahmen: [upn], status: "Nur Bericht" | "Ein" | "Aus"}]
var ca: Array = []
var ca_lizenz := false
## Quarantäne und gesperrte Absender (4.37), sonst null
var mailschutz: KundenMailschutz = null
## Gastbenutzer (4.38), sonst null
var gaeste: KundenGaeste = null
const CA_STATUS := ["Nur Bericht", "Ein", "Aus"]


static func neu() -> KundenWolke:
	var w := KundenWolke.new()
	w.benutzer = [
		_b("Katrin Berg", "k.berg", true),
		_b("Thomas Kaiser", "t.kaiser", true),
		_b("Sabine Lorenz", "s.lorenz", true),
		_b("Ömer Aydin", "o.aydin", true),
	]
	w.freigegeben = {
		"Buchhaltung": {"adresse": "buchhaltung@" + MANDANT, "vollzugriff": ["o.aydin@" + MANDANT], "senden_als": ["o.aydin@" + MANDANT]},
		"Info": {"adresse": "info@" + MANDANT, "vollzugriff": ["s.lorenz@" + MANDANT, "k.berg@" + MANDANT], "senden_als": ["s.lorenz@" + MANDANT]},
	}
	w.gruppen = {
		"Alle Mitarbeitenden": {"typ": "Verteilerliste", "adresse": "alle@" + MANDANT, "extern": false,
			"mitglieder": ["k.berg@" + MANDANT, "t.kaiser@" + MANDANT, "s.lorenz@" + MANDANT, "o.aydin@" + MANDANT]},
		"Kanzlei-Drucker": {"typ": "Sicherheitsgruppe", "adresse": "", "extern": false, "mitglieder": ["k.berg@" + MANDANT, "s.lorenz@" + MANDANT]},
	}
	return w


static func _b(anzeige: String, sam: String, lizenz: bool) -> Dictionary:
	return {"anzeige": anzeige, "upn": "%s@%s" % [sam, MANDANT], "lizenz": lizenz, "postfach": "Benutzer" if lizenz else "",
		"aktiv": true, "loeschung": false, "mfa": "App", "mfa_geraet": "Handy", "sitzungen": 2,
		"gb": 6.5, "alt_gb": 1.2, "archiv": false, "archiv_gb": 0.0,
		"auto": {"an": false, "geplant": false, "intern": 0, "extern_an": false, "extern": 0},
		"weiterleitung": "", "kopie": true, "vollzugriff": [], "regeln": [], "kennwort_neu": false,
		"kalender": {}, "kalender_privat": []}


func finde(upn: String) -> Variant:
	var u := upn.strip_edges().to_lower()
	if not "@" in u:
		u += "@" + MANDANT
	for b in benutzer:
		if b["upn"] == u:
			return b
	return null


func lizenzen_belegt() -> int:
	return benutzer.filter(func(b): return b["lizenz"]).size()


func lizenzen_frei() -> int:
	return LIZENZEN_GEKAUFT - lizenzen_belegt()


func lizenz_setzen(upn: String, an: bool) -> String:
	var b = finde(upn)
	if b == null or b["lizenz"] == an:
		return ""
	if an:
		if lizenzen_frei() <= 0:
			return "Für %s sind keine Lizenzen mehr verfügbar (%d von %d zugewiesen). Lizenz freigeben oder weitere kaufen." % [PRODUKT, lizenzen_belegt(), LIZENZEN_GEKAUFT]
		b["lizenz"] = true
		if b["postfach"] == "":
			b["postfach"] = "Benutzer"
		b["loeschung"] = false
		_log("Lizenz zugewiesen", b["upn"])
	else:
		b["lizenz"] = false
		if b["postfach"] == "Benutzer":
			b["loeschung"] = true   # Benutzerpostfach ohne Lizenz: nach 30 Tagen weg
		_log("Lizenz entfernt", b["upn"], "Postfach wird in 30 Tagen gelöscht" if b["loeschung"] else "")
	Game.add_time(Peripherie.eingabe_zeit(25))
	return ""


func umwandeln(upn: String) -> String:
	var b = finde(upn)
	if b == null or b["postfach"] != "Benutzer":
		return "Nur Benutzerpostfächer lassen sich umwandeln."
	b["postfach"] = "Freigegeben"
	b["aktiv"] = false
	b["loeschung"] = false
	var name: String = b["anzeige"]
	freigegeben[name] = {"adresse": b["upn"], "vollzugriff": [], "senden_als": []}
	Game.add_time(60)
	_log("In freigegebenes Postfach umgewandelt", b["upn"])
	return ""


func zugriff_setzen(postfach: String, upn: String, voll: bool, senden: bool) -> void:
	var p: Dictionary = freigegeben[postfach]
	var u := upn.to_lower()
	if not "@" in u:
		u += "@" + MANDANT
	for k in [["vollzugriff", voll], ["senden_als", senden]]:
		var l: Array = p[k[0]]
		if k[1] and not u in l:
			l.append(u)
		elif not k[1] and u in l:
			l.erase(u)
	Game.add_time(Peripherie.eingabe_zeit(20))
	_log("Postfachberechtigung", u, "%s: Vollzugriff %s, Senden als %s" % [postfach, "ja" if voll else "nein", "ja" if senden else "nein"])


## Gesendete Elemente eines freigegebenen Postfachs (4.35): Ab Werk landet eine Mail, die als (oder im Auftrag von)
## dem Postfach gesendet wurde, nur in den Gesendeten Elementen des Absenders. Mit den Schaltern liegt zusätzlich
## eine Kopie in den Gesendeten Elementen des freigegebenen Postfachs.
func gesendet_kopie(postfach: String, als: bool, auftrag: bool) -> void:
	var p: Dictionary = freigegeben[postfach]
	p["kopie_als"] = als
	p["kopie_auftrag"] = auftrag
	Game.add_time(Peripherie.eingabe_zeit(20))
	_log("Gesendete Elemente", p["adresse"], "Kopie bei „Senden als“: %s, bei „Senden im Auftrag“: %s" % ["ja" if als else "nein", "ja" if auftrag else "nein"])


## Testmail eines Mitglieds als freigegebenes Postfach (4.35). Ohne „Senden als“ weist der Server ab (550 5.7.60).
func testmail_als(postfach: String, upn: String) -> String:
	var p: Dictionary = freigegeben[postfach]
	var u := upn.to_lower()
	if not "@" in u:
		u += "@" + MANDANT
	Game.add_time(Peripherie.eingabe_zeit(40))
	var r: String
	if not u in p["senden_als"]:
		r = "Unzustellbar: 550 5.7.60 SMTP; Client does not have permissions to send as this sender.\n%s darf nicht als %s senden (Berechtigung „Senden als“ fehlt)." % [u, p["adresse"]]
	else:
		r = "Zugestellt an testpostfach@extern-test.de, Absender %s.\nKopie in „Gesendete Elemente“: %s" % [p["adresse"], u.get_slice("@", 0)]
		r += (" und %s" % p["adresse"]) if p.get("kopie_als", false) else (" (nicht im Postfach %s)" % p["adresse"])
	_log("Testmail als", p["adresse"], "von %s: %s" % [u, r.get_slice("\n", 0)])
	if Game.fall and Game.fall.has_method("testmail_als"):
		Game.fall.testmail_als(postfach, u, r)
	return r


## MFA: „App“ (registriert), „neu“ (Registrierung bei der nächsten Anmeldung), „aus“ (ausgenommen, unsicher).
func mfa_neu_registrieren(upn: String) -> void:
	var b = finde(upn)
	b["mfa"] = "neu"
	b["mfa_geraet"] = ""
	Game.add_time(Peripherie.eingabe_zeit(20))
	_log("Erneute MFA-Registrierung verlangt", b["upn"])


func mfa_ausnehmen(upn: String) -> void:
	var b = finde(upn)
	b["mfa"] = "aus"
	Game.add_time(Peripherie.eingabe_zeit(20))
	_log("Von der mehrstufigen Anmeldung ausgenommen", b["upn"])


## GB mit deutschem Dezimalkomma.
static func gb_text(x: float) -> String:
	return ("%.1f" % x).replace(".", ",")


## Kontingentstatus wie im Admin Center.
static func postfach_status(b: Dictionary) -> String:
	var gb: float = b["gb"]
	if gb >= KONTINGENT:
		return "Senden und Empfangen gesperrt"
	if gb >= SENDEN_STOP_GB:
		return "Senden gesperrt"
	if gb >= WARNUNG_GB:
		return "Warnung"
	return "In Ordnung"


func archiv_aktivieren(upn: String) -> void:
	var b = finde(upn)
	if b == null or b["archiv"]:
		return
	b["archiv"] = true
	Game.add_time(Peripherie.eingabe_zeit(20))
	_log("Archivpostfach aktiviert", b["upn"])


## Aufbewahrungsrichtlinie sofort verarbeiten: mit Archiv wandern alte Elemente dorthin, ohne Archiv passiert nichts.
func richtlinie_anwenden(upn: String) -> String:
	var b = finde(upn)
	if b == null:
		return ""
	Game.add_time(120)
	if not b["archiv"]:
		_log("Aufbewahrungsrichtlinie verarbeitet", b["upn"], "kein Archivpostfach – nichts verschoben")
		return "Kein Archivpostfach vorhanden: Die Richtlinie „älter als 2 Jahre ins Archiv“ kann nichts verschieben."
	var alt: float = b["alt_gb"]
	b["gb"] = snappedf(b["gb"] - alt, 0.1)
	b["archiv_gb"] = snappedf(b["archiv_gb"] + alt, 0.1)
	b["alt_gb"] = 0.0
	_log("Aufbewahrungsrichtlinie verarbeitet", b["upn"], "%s GB ins Archiv verschoben" % gb_text(alt))
	return ""


func alte_loeschen(upn: String) -> void:
	var b = finde(upn)
	if b == null:
		return
	b["gb"] = snappedf(b["gb"] - b["alt_gb"], 0.1)
	b["alt_gb"] = 0.0
	Game.add_time(60)
	_log("Elemente älter als 2 Jahre gelöscht", b["upn"])


## Testmail von außen: zugestellt oder Unzustellbarkeitsbericht; dazu, was Abwesenheit und Weiterleitung tun.
func testmail(upn: String) -> String:
	var b = finde(upn)
	Game.add_time(60)
	var ok: bool = b["gb"] < KONTINGENT
	var t := "Zugestellt an %s (%s GB von %d GB)." % [b["upn"], gb_text(b["gb"]), int(KONTINGENT)] if ok else "Unzustellbar: 554 5.2.2 Postfach voll (%s)." % b["upn"]
	if ok:
		t += _testmail_zusatz(b)
	_log("Testmail", b["upn"], "zugestellt" if ok else "554 5.2.2 Postfach voll")
	return t


func _testmail_zusatz(b: Dictionary) -> String:
	var t := ""
	var a: Dictionary = b["auto"]
	if a["an"] and a["geplant"]:
		t += "\nAutomatische Antwort: geplant ab %s – heute noch nicht gesendet." % ABWESEND_VON
	elif a["an"]:
		t += "\nAutomatische Antwort (extern) gesendet: „%s“" % (TEXTE_EXTERN[a["extern"]] if a["extern_an"] else "– keine, nur intern aktiviert –")
	var ziel: String = b["weiterleitung"]
	if ziel != "":
		if ziel.ends_with("@" + MANDANT):
			t += "\nWeitergeleitet an %s%s." % [ziel, " (Kopie bleibt im Postfach)" if b["kopie"] else " (ohne Kopie: Mail nicht mehr im Postfach)"]
		else:
			t += "\nWeiterleitung an %s blockiert: 550 5.7.520 Zugriff verweigert, automatische Weiterleitung an externe Empfänger ist deaktiviert (Richtlinie für ausgehenden Spam)." % ziel
	return t


func abwesenheit_setzen(upn: String, an: bool, geplant: bool, intern: int, extern_an: bool, extern: int) -> void:
	var b = finde(upn)
	b["auto"] = {"an": an, "geplant": geplant, "intern": intern, "extern_an": extern_an, "extern": extern}
	Game.add_time(Peripherie.eingabe_zeit(40))
	_log("Automatische Antworten", b["upn"], ("aus" if not an else ("geplant %s – %s" % [ABWESEND_VON, ABWESEND_BIS] if geplant else "sofort, ohne Ende")) +
		((", extern: Text %d" % (extern + 1)) if an and extern_an else (", nur intern" if an else "")))


func weiterleitung_setzen(upn: String, ziel: String, kopie: bool) -> void:
	var b = finde(upn)
	b["weiterleitung"] = ziel
	b["kopie"] = kopie
	Game.add_time(Peripherie.eingabe_zeit(20))
	_log("E-Mail-Weiterleitung", b["upn"], ("an %s%s" % [ziel, ", Kopie behalten" if kopie else ", ohne Kopie"]) if ziel != "" else "aus")


## Postfachberechtigung auf ein Benutzerpostfach (Stellvertretung).
func vollzugriff_setzen(upn: String, wer: String, an: bool) -> void:
	var b = finde(upn)
	var u := wer.to_lower()
	if not "@" in u:
		u += "@" + MANDANT
	var l: Array = b["vollzugriff"]
	if an and not u in l:
		l.append(u)
	elif not an and u in l:
		l.erase(u)
	Game.add_time(Peripherie.eingabe_zeit(20))
	_log("Postfachberechtigung", b["upn"], "Vollzugriff für %s: %s" % [u, "ja" if an else "nein"])


func sitzungen_widerrufen(upn: String) -> void:
	var b = finde(upn)
	b["sitzungen"] = 0
	Game.add_time(Peripherie.eingabe_zeit(15))
	_log("Alle Sitzungen widerrufen", b["upn"], "alle Geräte müssen sich neu anmelden")


## Anmeldung blockieren (4.29, Austritt): Neue Anmeldungen werden abgewiesen; laufende Sitzungen bleiben bis zum Widerrufen.
func anmeldung_blockieren(upn: String, gesperrt: bool) -> void:
	var b = finde(upn)
	b["aktiv"] = not gesperrt
	Game.add_time(Peripherie.eingabe_zeit(15))
	_log("Anmeldung blockiert" if gesperrt else "Anmeldung zugelassen", b["upn"])


## Kennwort zurücksetzen (4.27): vorläufiges Kennwort, Änderung bei der nächsten Anmeldung erzwungen. Bestehende
## Sitzungen bleiben gültig, bis sie widerrufen werden – wie bei echten Cloud-Diensten (Aktualisierungstoken).
func kennwort_zuruecksetzen(upn: String) -> String:
	var b = finde(upn)
	b["kennwort_neu"] = true
	Game.add_time(Peripherie.eingabe_zeit(30))
	_log("Kennwort zurückgesetzt", b["upn"], "vorläufiges Kennwort, Änderung bei der nächsten Anmeldung")
	return VORLAEUFIG


func kalender_stufe(upn: String, wer: String) -> int:
	var b = finde(upn)
	var u := _upn_voll(wer)
	return int(b["kalender"].get(u, KALENDER_STANDARD))


func kalender_setzen(upn: String, wer: String, stufe: int, privat: bool) -> void:
	var b = finde(upn)
	var u := _upn_voll(wer)
	if stufe == KALENDER_STANDARD:
		b["kalender"].erase(u)
	else:
		b["kalender"][u] = stufe
	var p: Array = b["kalender_privat"]
	if privat and stufe == 4 and not u in p:
		p.append(u)
	elif (not privat or stufe != 4) and u in p:
		p.erase(u)
	Game.add_time(Peripherie.eingabe_zeit(25))
	_log("Kalenderberechtigung", b["upn"], "%s: %s%s" % [u, KALENDER_STUFEN[stufe], ", private Elemente sichtbar" if u in p else ""])


func _upn_voll(wer: String) -> String:
	var u := wer.strip_edges().to_lower()
	if not "@" in u:
		u += "@" + MANDANT
	return u


## Posteingangsregel löschen (4.27). Regeln: {name, wenn, dann}.
func regel_loeschen(upn: String, idx: int) -> void:
	var b = finde(upn)
	var l: Array = b["regeln"]
	if idx < 0 or idx >= l.size():
		return
	var r: Dictionary = l[idx]
	l.remove_at(idx)
	Game.add_time(Peripherie.eingabe_zeit(15))
	_log("Posteingangsregel gelöscht", b["upn"], "„%s“" % r["name"])


func _log(art: String, upn: String, detail := "") -> void:
	protokoll.append([art, upn, detail])
	if Game.fall:
		Game.fall.log_event("Wolke 365: %s %s%s" % [art, upn, (" – " + detail) if detail != "" else ""])
		if Game.fall.has_method("wolke_geaendert"):
			Game.fall.wolke_geaendert(art, upn, detail)


# ---------------------------------------------------------------- Gruppen (4.14)

## Ist eine Adresse schon vergeben (Benutzer, freigegebenes Postfach oder Gruppe)?
func adresse_belegt(adresse: String) -> bool:
	var a := adresse.to_lower()
	for b in benutzer:
		if b["upn"] == a:
			return true
	for n in freigegeben:
		if freigegeben[n]["adresse"] == a:
			return true
	for n in gruppen:
		if gruppen[n]["adresse"] == a:
			return true
	for n in raeume:
		if raeume[n]["adresse"] == a:
			return true
	return alias_zu(a) != ""


## Legt eine Gruppe an; Rückgabe = Fehlermeldung oder "". Alias ohne @Domäne.
func gruppe_anlegen(name: String, typ: String, alias: String, mitglieder: Array, extern: bool) -> String:
	name = name.strip_edges()
	alias = alias.strip_edges().to_lower().get_slice("@", 0)
	if name == "":
		return "Bitte einen Namen für die Gruppe eingeben."
	if gruppen.has(name):
		return "Eine Gruppe mit dem Namen „%s“ gibt es bereits." % name
	var adresse := ""
	if typ != "Sicherheitsgruppe":
		if alias == "" or not alias.is_valid_filename() or " " in alias:
			return "Bitte eine gültige E-Mail-Adresse (Alias) eingeben."
		adresse = "%s@%s" % [alias, MANDANT]
		if adresse_belegt(adresse):
			return "Die Adresse %s ist bereits vergeben." % adresse
	gruppen[name] = {"typ": typ, "adresse": adresse, "mitglieder": mitglieder.duplicate(), "extern": extern and typ != "Sicherheitsgruppe"}
	Game.add_time(Peripherie.eingabe_zeit(60))
	_log("Gruppe erstellt", adresse if adresse != "" else name, "%s „%s“, Mitglieder: %s, extern: %s" % [typ, name, _kurz(mitglieder), "ja" if extern else "nein"])
	return ""


func gruppe_aendern(name: String, mitglieder: Array, extern: bool) -> void:
	var g: Dictionary = gruppen[name]
	g["mitglieder"] = mitglieder.duplicate()
	g["extern"] = extern and g["typ"] != "Sicherheitsgruppe"
	Game.add_time(Peripherie.eingabe_zeit(30))
	_log("Gruppe geändert", g["adresse"] if g["adresse"] != "" else name, "Mitglieder: %s, extern: %s" % [_kurz(mitglieder), "ja" if g["extern"] else "nein"])


func gruppe_loeschen(name: String) -> void:
	var g: Dictionary = gruppen[name]
	gruppen.erase(name)
	Game.add_time(20)
	_log("Gruppe gelöscht", g["adresse"] if g["adresse"] != "" else name, name)


func gruppe_zu_adresse(adresse: String) -> String:
	var a := adresse.strip_edges().to_lower()
	for n in gruppen:
		if gruppen[n]["adresse"] == a:
			return n
	return ""


static func _kurz(upns: Array) -> String:
	return ", ".join(upns.map(func(u): return str(u).get_slice("@", 0))) if not upns.is_empty() else "keine"


## Testmail eines Mandanten von außen an eine Adresse des Mandanten (4.14). Ergebnis wie im Nachrichtenablauf.
func testmail_extern(adresse: String) -> String:
	var a := adresse.strip_edges().to_lower()
	if a == "":
		return "Bitte eine Empfängeradresse eingeben."
	if not "@" in a:
		a += "@" + MANDANT
	Game.add_time(60)
	var t := ""
	var n := gruppe_zu_adresse(a)
	if n != "":
		var g: Dictionary = gruppen[n]
		if not g["extern"]:
			t = "Unzustellbar: 550 5.7.133 Absender ist für die Gruppe nicht authentifiziert – die Gruppe nimmt nur Mails aus der eigenen Organisation an."
		elif g["mitglieder"].is_empty():
			t = "Angenommen, aber die Gruppe hat keine Mitglieder: Die Mail erreicht niemanden."
		elif g["typ"] == "Wolke-365-Gruppe":
			t = "Zugestellt im Gruppenpostfach „%s“. Im Posteingang der Mitglieder (%s) erscheint sie nicht – nur in der Gruppenunterhaltung." % [n, _kurz(g["mitglieder"])]
		else:
			t = "Zugestellt an %d Mitglied(er), jeweils im eigenen Posteingang: %s." % [g["mitglieder"].size(), _kurz(g["mitglieder"])]
	elif alias_zu(a) != "":
		t = "Zugestellt an %s (zusätzliche Adresse %s)." % [alias_zu(a), a]
	elif adresse_belegt(a):
		t = "Zugestellt an %s." % a
	else:
		t = "Unzustellbar: 550 5.1.10 Empfänger nicht gefunden (%s)." % a
	_log("Testmail von extern", a, t.get_slice(":", 0) if t.begins_with("Unzustellbar") else "zugestellt")
	return t


# ---------------------------------------------------------------- Räume (4.16)

## Legt ein Raumpostfach an (keine Lizenz nötig); Rückgabe = Fehlermeldung oder "".
func raum_anlegen(name: String, alias: String, kapazitaet: int, ort: String) -> String:
	name = name.strip_edges()
	alias = alias.strip_edges().to_lower().get_slice("@", 0)
	if name == "":
		return "Bitte einen Namen für den Raum eingeben."
	if raeume.has(name):
		return "Einen Raum „%s“ gibt es bereits." % name
	if alias == "" or not alias.is_valid_filename() or " " in alias:
		return "Bitte eine gültige E-Mail-Adresse (Alias) eingeben."
	var adresse := "%s@%s" % [alias, MANDANT]
	if adresse_belegt(adresse):
		return "Die Adresse %s ist bereits vergeben." % adresse
	raeume[name] = {"adresse": adresse, "kapazitaet": maxi(kapazitaet, 0), "ort": ort.strip_edges(), "auto": true, "konflikte": false, "buchungen": []}
	Game.add_time(Peripherie.eingabe_zeit(60))
	_log("Raum erstellt", adresse, "„%s“, Kapazität %d, Ort „%s“" % [name, kapazitaet, ort.strip_edges()])
	return ""


func raum_aendern(name: String, kapazitaet: int, ort: String, auto: bool, konflikte: bool) -> void:
	var r: Dictionary = raeume[name]
	r["kapazitaet"] = maxi(kapazitaet, 0)
	r["ort"] = ort.strip_edges()
	r["auto"] = auto
	r["konflikte"] = konflikte
	Game.add_time(Peripherie.eingabe_zeit(30))
	_log("Raum geändert", r["adresse"], "Kapazität %d, Ort „%s“, automatisch annehmen: %s, Konflikte zulassen: %s" % [r["kapazitaet"], r["ort"], "ja" if auto else "nein", "ja" if konflikte else "nein"])


## Testbuchung im Kalender: zwei Anfragen, die zweite überschneidet sich mit der ersten. Ergebnis je Anfrage.
func testbuchung(name: String) -> Array:
	var r: Dictionary = raeume[name]
	Game.add_time(60)
	r["buchungen"].clear()
	var ergebnisse: Array = []
	for anfrage in [["Do 10:00", "11:00", "t.kaiser"], ["Do 10:30", "11:30", "k.berg"]]:
		var text := ""
		if not r["auto"]:
			text = "vorläufig – die Anfrage wartet, bis jemand das Raumpostfach öffnet"
		elif not r["buchungen"].is_empty() and not r["konflikte"]:
			text = "abgelehnt – der Raum ist zu dieser Zeit schon gebucht"
		else:
			r["buchungen"].append(anfrage)
			text = "angenommen" + (" – DOPPELT GEBUCHT" if r["buchungen"].size() > 1 else "")
		ergebnisse.append("%s–%s (%s): %s" % [anfrage[0], anfrage[1], anfrage[2], text])
	_log("Testbuchung", r["adresse"], " / ".join(ergebnisse.map(func(e): return str(e).get_slice(": ", 1).get_slice(" –", 0))))
	return ergebnisse


# ---------------------------------------------------------------- Benutzername ändern (4.18)

## Benutzer, zu dem eine zusätzliche Adresse (Alias) gehört, sonst "".
func alias_zu(adresse: String) -> String:
	var a := adresse.strip_edges().to_lower()
	for b in benutzer:
		if a in b.get("aliase", []):
			return b["upn"]
	return ""


## Benutzername und primäre Adresse ändern. alias_behalten: alte Adresse bleibt als zusätzliche Adresse.
## Postfachrechte und Gruppen hängen am Objekt und wandern mit.
func benutzername_aendern(upn: String, anzeige: String, alias_neu: String, alias_behalten: bool) -> String:
	var b = finde(upn)
	if b == null:
		return "Benutzer nicht gefunden."
	alias_neu = alias_neu.strip_edges().to_lower().get_slice("@", 0)
	if anzeige.strip_edges() == "" or alias_neu == "" or " " in alias_neu or not alias_neu.is_valid_filename():
		return "Bitte Anzeigename und einen gültigen Benutzernamen eingeben."
	var neu := "%s@%s" % [alias_neu, MANDANT]
	var alt: String = b["upn"]
	if neu != alt and adresse_belegt(neu) and alias_zu(neu) != alt:
		return "Die Adresse %s ist bereits vergeben." % neu
	var aliase: Array = b.get("aliase", []).duplicate()
	aliase.erase(neu)
	if alias_behalten and neu != alt and not alt in aliase:
		aliase.append(alt)
	if not alias_behalten:
		aliase.erase(alt)
	b["aliase"] = aliase
	b["upn"] = neu
	b["anzeige"] = anzeige.strip_edges()
	for n in freigegeben:
		for k in ["vollzugriff", "senden_als"]:
			var l: Array = freigegeben[n][k]
			var i := l.find(alt)
			if i >= 0:
				l[i] = neu
	for n in gruppen:
		var m: Array = gruppen[n]["mitglieder"]
		var i := m.find(alt)
		if i >= 0:
			m[i] = neu
	Game.add_time(Peripherie.eingabe_zeit(45))
	_log("Benutzername geändert", neu, "vorher %s, alte Adresse %s" % [alt, "bleibt als Alias" if alias_behalten else "entfernt"])
	return ""


# ---------------------------------------------------------------- Bedingter Zugriff (4.30)

func ca_finde(name: String) -> Variant:
	for r in ca:
		if r["name"] == name:
			return r
	return null


func ca_anlegen(name: String, ausnahmen: Array, status: String) -> String:
	if name.strip_edges() == "":
		return "Bitte einen Namen für die Richtlinie eingeben."
	if ca_finde(name) != null:
		return "Eine Richtlinie mit diesem Namen gibt es schon."
	var aus: Array = []
	for u in ausnahmen:
		aus.append(_upn_voll(u))
	ca.append({"name": name.strip_edges(), "ausnahmen": aus, "status": status})
	Game.add_time(Peripherie.eingabe_zeit(90))
	_log("Richtlinie für bedingten Zugriff angelegt", name, "Status %s, Ausnahmen: %s" % [status, _kurz(aus) if not aus.is_empty() else "keine"])
	return ""


func ca_aendern(name: String, ausnahmen: Array, status: String) -> void:
	var r = ca_finde(name)
	if r == null:
		return
	var aus: Array = []
	for u in ausnahmen:
		aus.append(_upn_voll(u))
	r["ausnahmen"] = aus
	r["status"] = status
	Game.add_time(Peripherie.eingabe_zeit(30))
	_log("Richtlinie für bedingten Zugriff geändert", name, "Status %s, Ausnahmen: %s" % [status, _kurz(aus) if not aus.is_empty() else "keine"])


func ca_loeschen(name: String) -> void:
	var r = ca_finde(name)
	if r != null:
		ca.erase(r)
		_log("Richtlinie für bedingten Zugriff gelöscht", name)


## Was passiert bei der nächsten Anmeldung von upn? Ergebnis wie im Was-wäre-wenn-Werkzeug.
func ca_wirkung(upn: String) -> String:
	var u := _upn_voll(upn)
	var b = finde(u)
	var ergebnis := "Keine Richtlinie greift: Anmeldung nur mit Kennwort."
	var bericht := ""
	for r in ca:
		if r["status"] == "Aus":
			continue
		if u in r["ausnahmen"]:
			if ergebnis.begins_with("Keine"):
				ergebnis = "„%s“ greift nicht (Ausnahme): Anmeldung nur mit Kennwort." % r["name"]
			continue
		var mfa := "MFA verlangt"
		if b != null and b["mfa"] != "App":
			mfa += " – noch keine Methode registriert: Einrichtung der App bei der nächsten Anmeldung"
		if r["status"] == "Ein":
			return "„%s“: %s." % [r["name"], mfa]
		bericht = "Nur Bericht – „%s“ würde gelten: %s (derzeit nicht erzwungen)." % [r["name"], mfa]
	return bericht if bericht != "" else ergebnis


## Auswirkungen einer Richtlinie im Modus „Nur Bericht“ je Benutzer: [upn, Ergebnis].
func ca_bericht(name: String) -> Array:
	var r = ca_finde(name)
	var z: Array = []
	if r == null:
		return z
	for b in benutzer:
		if not b["aktiv"]:
			continue
		var e := "Ausnahme – nicht betroffen" if b["upn"] in r["ausnahmen"] else ("Erfolgreich (MFA erfüllt)" if b["mfa"] == "App" else "Fehlgeschlagen: keine MFA-Methode registriert")
		z.append([b["upn"], e])
	return z

