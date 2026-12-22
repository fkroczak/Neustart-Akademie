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
const WEITERLEITUNG_ZIELE := ["", "t.kaiser@kanzlei-berg.de", "sabine.lorenz@privatpost.de"]

## Benutzer: {anzeige, upn, lizenz (bool), postfach ("Benutzer", "Freigegeben", ""), aktiv (Anmeldung erlaubt), loeschung (Postfach wird gelöscht)}
var benutzer: Array = []
## Freigegebene Postfächer: Name -> {adresse, vollzugriff: [upn], senden_als: [upn]}
var freigegeben := {}
var protokoll: Array = []
## Anmeldeprotokoll: [Zeit, upn, Gerät/App, Ergebnis]
var anmeldungen: Array = []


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
	return w


static func _b(anzeige: String, sam: String, lizenz: bool) -> Dictionary:
	return {"anzeige": anzeige, "upn": "%s@%s" % [sam, MANDANT], "lizenz": lizenz, "postfach": "Benutzer" if lizenz else "",
		"aktiv": true, "loeschung": false, "mfa": "App", "mfa_geraet": "Handy", "sitzungen": 2,
		"gb": 6.5, "alt_gb": 1.2, "archiv": false, "archiv_gb": 0.0,
		"auto": {"an": false, "geplant": false, "intern": 0, "extern_an": false, "extern": 0},
		"weiterleitung": "", "kopie": true, "vollzugriff": []}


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


func _log(art: String, upn: String, detail := "") -> void:
	protokoll.append([art, upn, detail])
	if Game.fall:
		Game.fall.log_event("Wolke 365: %s %s%s" % [art, upn, (" – " + detail) if detail != "" else ""])
		if Game.fall.has_method("wolke_geaendert"):
			Game.fall.wolke_geaendert(art, upn, detail)
