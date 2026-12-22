class_name KundenWolke
extends RefCounted
## Cloud-Mandant der Kundendomäne (Kapitel 4, fiktives „Wolke 365“): Benutzer mit Lizenzen, Postfächern und
## freigegebenen Postfächern, wie im Admin Center eines Office-Cloud-Dienstes. Regeln wie in der Praxis:
## Lizenzen sind gezählt; wer ausscheidet, dessen Postfach wird erst in ein freigegebenes Postfach umgewandelt
## (braucht bis 50 GB keine Lizenz), dann wird die Lizenz frei. Lizenz ohne Umwandeln entziehen = Postfach wird
## nach 30 Tagen endgültig gelöscht. Zugriff auf freigegebene Postfächer: Vollzugriff, „Senden als“.
## Mehrstufige Anmeldung (MFA) je Benutzer: Authenticator-App auf einem Gerät; „Erneute Registrierung verlangen“
## löscht die Methode, „Sitzungen widerrufen“ meldet alle Geräte ab (4.8). Anmeldeprotokoll in `anmeldungen`.
## Kundendomaene.aktiv.wolke. Keine Geometrie.

const MANDANT := "kanzlei-berg.de"
const PRODUKT := "Wolke 365 Business Standard"
const LIZENZEN_GEKAUFT := 5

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
		"aktiv": true, "loeschung": false, "mfa": "App", "mfa_geraet": "Handy", "sitzungen": 2}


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
