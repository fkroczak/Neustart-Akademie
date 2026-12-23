class_name KundenGaeste
extends RefCounted
## Gastbenutzer des Wolke-365-Mandanten (4.38, B2B-Zusammenarbeit): Externe werden per E-Mail eingeladen, melden
## sich mit ihrem eigenen Konto an, brauchen keine Lizenz und bekommen Zugriff über Gruppen (Dateiablage einer
## Wolke-365-Gruppe). Einladung gilt als angenommen, sobald der Gast den Link geklickt hat (`ANNAHME_SEK` Spielzeit
## nach dem Einladen). Zugriff kann ablaufen (Tage ab heute, null = nie). Hängt an `KundenWolke.gaeste` (sonst null).
## Fall-Hook über `KundenWolke._log()` (`wolke_geaendert`) und `gast_zugriff_geprueft(mail, text)`. Keine Koordinaten.

const ANNAHME_SEK := 120.0
const ABLAEUFE := [null, 30, 90, 365]

var wolke: KundenWolke
var liste: Array = []   ## {mail, name, eingeladen_um (Spielzeit), ablauf_tage}


func _init(w: KundenWolke) -> void:
	wolke = w


static func ablauf_text(t) -> String:
	return "nie" if t == null else "%d Tage" % int(t)


func finde(mail: String) -> Variant:
	for g in liste:
		if g["mail"] == mail.to_lower():
			return g
	return null


func status(g: Dictionary) -> String:
	var jetzt: float = Game.fall.game_time if Game.fall else 0.0
	return "Angenommen" if jetzt - float(g["eingeladen_um"]) >= ANNAHME_SEK else "Einladung ausstehend"


func einladen(mail: String, name: String, ablauf) -> String:
	var m := mail.strip_edges().to_lower()
	if not "@" in m or not "." in m.get_slice("@", 1):
		return "Bitte eine gültige E-Mail-Adresse eingeben."
	if m.get_slice("@", 1) == KundenWolke.MANDANT:
		return "Interne Adressen sind keine Gäste."
	if finde(m) != null:
		return "%s ist bereits als Gast eingeladen." % m
	liste.append({"mail": m, "name": name.strip_edges() if name.strip_edges() != "" else m, "eingeladen_um": Game.fall.game_time if Game.fall else 0.0, "ablauf_tage": ablauf})
	Game.add_time(Peripherie.eingabe_zeit(40), "ticket")
	wolke._log("Gast eingeladen", m, "Zugriff läuft ab: " + ablauf_text(ablauf))
	return ""


func entfernen(mail: String) -> void:
	var g = finde(mail)
	if g == null:
		return
	liste.erase(g)
	for n in wolke.gruppen:
		(wolke.gruppen[n]["mitglieder"] as Array).erase(g["mail"])
	Game.add_time(Peripherie.eingabe_zeit(15))
	wolke._log("Gast entfernt", g["mail"])


func ablauf_setzen(mail: String, ablauf) -> void:
	var g = finde(mail)
	if g == null or g["ablauf_tage"] == ablauf:
		return
	g["ablauf_tage"] = ablauf
	Game.add_time(Peripherie.eingabe_zeit(15))
	wolke._log("Gast: Ablauf geändert", g["mail"], ablauf_text(ablauf))


func gruppe_setzen(mail: String, gruppe: String, an: bool) -> void:
	var g = finde(mail)
	if g == null or not wolke.gruppen.has(gruppe):
		return
	var m: Array = wolke.gruppen[gruppe]["mitglieder"]
	if an == (g["mail"] in m):
		return
	if an:
		m.append(g["mail"])
	else:
		m.erase(g["mail"])
	Game.add_time(Peripherie.eingabe_zeit(15))
	wolke._log("Gast %s Gruppe" % ("zu" if an else "aus"), g["mail"], gruppe)


func gruppen_von(mail: String) -> Array:
	var r: Array = []
	for n in wolke.gruppen:
		if mail.to_lower() in wolke.gruppen[n]["mitglieder"]:
			r.append(n)
	return r


## Was sieht der Gast nach der Anmeldung? (Zugriff prüfen)
func zugriff(mail: String) -> String:
	var g = finde(mail)
	Game.add_time(Peripherie.eingabe_zeit(30))
	var t := ""
	if g == null:
		t = "%s ist kein Gast in diesem Mandanten." % mail
	elif status(g) != "Angenommen":
		t = "%s: Einladung noch nicht angenommen – der Gast muss den Link in der Einladungsmail öffnen." % g["mail"]
	else:
		var ablage: Array = []
		var mails: Array = []
		for n in gruppen_von(g["mail"]):
			if wolke.gruppen[n]["typ"] == "Wolke-365-Gruppe":
				ablage.append(n)
			else:
				mails.append(n)
		t = "%s (Gast, Anmeldung mit eigenem Konto, keine Lizenz)\nDateiablagen: %s\nNur E-Mail/Berechtigung: %s\nZugriff läuft ab: %s" % [
			g["mail"], ", ".join(ablage) if not ablage.is_empty() else "keine", ", ".join(mails) if not mails.is_empty() else "–", ablauf_text(g["ablauf_tage"])]
	if Game.fall and Game.fall.has_method("gast_zugriff_geprueft"):
		Game.fall.gast_zugriff_geprueft(mail.to_lower(), t)
	return t
