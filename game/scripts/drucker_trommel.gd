class_name DruckerTrommel
extends Node3D
## Trommeleinheit und Tonerkassette des Werkstatt-Lasers (Auftrag 6.11): hinter der Frontklappe sitzt die
## Trommeleinheit (Bildtrommel, Lebensdauer ca. 30 000 Seiten) mit eingesteckter Tonerkassette (grüner Hebel).
## Eine verschlissene Trommel druckt Wiederholfehler im Abstand ihres Umfangs (bei diesem Modell 94 mm); die
## Abstände der Walzen stehen auf der Seite „Verbrauchsmaterial und Wartung“ am Bedienfeld. Nach dem Tausch wird der
## Trommelzähler zurückgesetzt. Ersatzteilkarton mit Trommel und Toner vor dem Drucker.
## Koordinaten: Kind von Drucker.geraet (Ursprung Gehäuseboden, Front −Z, Blick von vorn: +X links).

const ABSTAND_TROMMEL := 94
const LINEAL := [[94, "Bildtrommel (Trommeleinheit)"], [50, "Entwicklerwalze (Tonerkassette)"], [78, "Fixiereinheit"], [38, "Transferrolle"]]
const KLAPPE_X := -0.09
const KLAPPE_B := 0.17

var drucker: Drucker
var klappe_offen := false
var einheit_drin := true
var trommel := "alt"           ## "alt" (verschlissen, Wiederholfehler) oder "neu"
var toner := "alt"             ## "alt" (35 %) oder "neu"
var trommel_seiten := 30214    ## Seiten seit dem letzten Zählerreset
var zaehler_reset := false
var vorrat_trommel := 1
var vorrat_toner := 1

var _klappe_zu: Node3D
var _klappe_auf: Node3D
var _einheit: Clickable
var _karton: Clickable
var _alt_auf_karton: Node3D
var _klappe: Clickable


func baue(dr: Drucker) -> void:
	drucker = dr
	dr.trommel = self
	dr.geraet.add_child(self)
	var c := Color(0.82, 0.83, 0.84)
	# Frontklappe (unten angeschlagen)
	_klappe = Clickable.new()
	_klappe.display_name = "Frontklappe"
	_klappe.position = Vector3(KLAPPE_X, 0.135, -0.194)
	add_child(_klappe)
	_klappe_zu = Node3D.new()
	_klappe.add_child(_klappe_zu)
	Build.box(_klappe_zu, Vector3(KLAPPE_B, 0.1, 0.006), Vector3.ZERO, c)
	Build.box(_klappe_zu, Vector3(0.06, 0.008, 0.01), Vector3(0, 0.038, -0.005), Color(0.3, 0.3, 0.32))
	_klappe_auf = Node3D.new()
	_klappe.add_child(_klappe_auf)
	Build.box(_klappe_auf, Vector3(KLAPPE_B, 0.006, 0.1), Vector3(0, -0.05, -0.05), c)
	Build.box(_klappe_auf, Vector3(KLAPPE_B - 0.01, 0.09, 0.002), Vector3(0, 0, 0.004), Color(0.05, 0.05, 0.06))   # Öffnung
	Build.collider(_klappe, Vector3(KLAPPE_B, 0.1, 0.02))
	_klappe.prompt_cb = func(_p): return "Frontklappe – [E] %s" % ("schließen" if klappe_offen else "öffnen (Trommel und Toner)")
	_klappe.on_interact = func(_p): klappe()
	# Trommeleinheit mit Toner
	_einheit = Clickable.new()
	_einheit.display_name = "Trommeleinheit mit Tonerkassette"
	_einheit.position = Vector3(KLAPPE_X, 0.13, -0.13)
	add_child(_einheit)
	Build.box(_einheit, Vector3(0.15, 0.05, 0.12), Vector3.ZERO, Color(0.18, 0.18, 0.19))
	Build.box(_einheit, Vector3(0.13, 0.03, 0.08), Vector3(0, 0.035, 0.01), Color(0.1, 0.1, 0.11))
	Build.box(_einheit, Vector3(0.012, 0.012, 0.02), Vector3(0.05, 0.03, -0.05), Color(0.2, 0.65, 0.3))   # grüner Hebel
	Build.box(_einheit, Vector3(0.08, 0.01, 0.012), Vector3(0, 0.055, -0.055), Color(0.35, 0.35, 0.37))   # Griff
	Build.collider(_einheit, Vector3(0.15, 0.07, 0.12), Vector3(0, 0.01, 0))
	_einheit.prompt_cb = func(_p): return "Trommeleinheit mit Tonerkassette – [E] am Griff herausziehen · [F] Nahansicht"
	_einheit.on_interact = func(_p): einheit()
	_einheit.inspect_cb = func(): return _einheit_info()
	# Ersatzteilkarton vor dem Drucker
	_karton = Clickable.new()
	_karton.display_name = "Karton: Verbrauchsmaterial Werkstatt-Laser"
	_karton.position = Vector3(0.0, -Drucker.SCHRANK_H, -0.5)
	add_child(_karton)
	Build.box(_karton, Vector3(0.36, 0.14, 0.26), Vector3(0, 0.07, 0), Color(0.62, 0.48, 0.3))
	Build.collider(_karton, Vector3(0.36, 0.14, 0.26), Vector3(0, 0.07, 0))
	_alt_auf_karton = Node3D.new()
	_alt_auf_karton.position = Vector3(0, 0.17, 0)
	_karton.add_child(_alt_auf_karton)
	Build.box(_alt_auf_karton, Vector3(0.15, 0.05, 0.12), Vector3.ZERO, Color(0.18, 0.18, 0.19))
	Build.box(_alt_auf_karton, Vector3(0.012, 0.012, 0.02), Vector3(0.05, 0.03, -0.05), Color(0.2, 0.65, 0.3))
	_karton.prompt_cb = func(_p): return "Karton Verbrauchsmaterial (%s) – %s · [F] Aufkleber lesen" % [_vorrat_text(), "[E] Teil auswählen" if not einheit_drin else "erst die Einheit aus dem Drucker nehmen"]
	_karton.on_interact = func(_p): karton()
	_karton.inspect_cb = func(): return "Original-Verbrauchsmaterial für Kronwerk LaserPro M400dn:\n  Trommeleinheit DR-400 (ca. 30 000 Seiten): %d×\n  Tonerkassette TN-400 (ca. 3 000 Seiten): %d×\nToner und Trommel sind getrennte Teile: Die Tonerkassette steckt in der Trommeleinheit (grüner Hebel)." % [vorrat_trommel, vorrat_toner]
	_aktualisieren()


func _vorrat_text() -> String:
	return "%d Trommel, %d Toner" % [vorrat_trommel, vorrat_toner]


func _einheit_info() -> String:
	var t := "Trommeleinheit DR-400 mit eingesteckter Tonerkassette TN-400. Grüner Hebel: Toner aus der Trommel lösen.\n"
	t += "Trommel: %s. Toner: %s.\n" % ["verschlissen, Oberfläche mit feinen Kratzern" if trommel == "alt" else "neu", "ca. 35 % (Aufkleber 10/2026)" if toner == "alt" else "neu"]
	t += "Die grüne Bildtrommel nicht berühren und nicht lange ins Licht halten."
	_melden("einheit_gesehen", trommel == "alt")
	return t


func bereit() -> bool:
	return einheit_drin and not klappe_offen


func display_zusatz(t: String) -> String:
	if not einheit_drin:
		return t.replace("Bereit", "Keine Trommel") + "\n\nDisplay: Trommel einsetzen"
	if klappe_offen:
		return t.replace("Bereit", "Klappe offen") + "\n\nDisplay: Frontklappe schließen"
	if trommel_seiten >= 30000:
		return t + "\n\nDisplay: Trommel ersetzen (Ende der Lebensdauer)"
	return t


func optionen() -> Array:
	return [
		["Berichte > Druckqualitätsseite drucken", func(): druckseite(); drucker.ausgabefach()],
		["Berichte > Verbrauchsmaterial und Wartung", wartung],
		["Einstellungen > Gerät > Trommelzähler zurücksetzen", func(): zaehler(); drucker.bedienfeld()],
	]


## Muster auf der gedruckten Seite.
func muster(t: String) -> String:
	if trommel == "alt":
		return t + " Darüber kleine graue Punkte senkrecht übereinander, mit dem Lineal gemessen alle %d mm wiederholt." % ABSTAND_TROMMEL
	return t + " Keine Punkte, gleichmäßiges Schwarz."


func druckseite() -> bool:
	Game.add_time(40)
	if not bereit():
		Game.msg("Werkstatt-Laser: %s." % ("Keine Trommel" if not einheit_drin else "Frontklappe offen"))
		return false
	drucker.seiten += 1
	trommel_seiten += 1
	var t := "Druckqualitätsseite: Graustufen, Volltonflächen und Raster."
	drucker.ausgabe.push_front(muster(t))
	_melden("seite", trommel == "alt")
	return true


func wartung() -> void:
	Game.add_time(15)
	var t := "Verbrauchsmaterial und Wartung\n\n"
	t += "Toner TN-400: %s\n" % ("ca. 35 %" if toner == "alt" else "100 %")
	t += "Trommel DR-400: %s (%d Seiten seit dem letzten Zählerreset)\n\n" % ["Ende der Lebensdauer (0 %)" if trommel_seiten >= 30000 else "%d %%" % maxi(0, 100 - trommel_seiten * 100 / 30000), trommel_seiten]
	t += "Wiederholfehler – Abstand gleicher Fehler auf der Seite:\n"
	for z in LINEAL:
		t += "  %d mm  %s\n" % [z[0], z[1]]
	t += "\nNach dem Tausch der Trommel den Trommelzähler zurücksetzen."
	_melden("wartung", trommel == "alt")
	Game.hud.show_dialog("Werkstatt-Laser · Verbrauchsmaterial", t, [["Zurück zum Bedienfeld", drucker.bedienfeld], ["Schließen", func(): Game.hud.close_dialog()]], "", "Berichte")


func zaehler() -> void:
	Game.add_time(15)
	trommel_seiten = 0
	zaehler_reset = true
	_melden("zaehler", trommel == "neu")
	Game.msg("Trommelzähler zurückgesetzt.")


func klappe() -> void:
	klappe_offen = not klappe_offen
	Game.add_time(5)
	_aktualisieren()


func einheit() -> void:
	if not klappe_offen:
		return
	if einheit_drin:
		einheit_drin = false
		Game.add_time(20)
		Game.msg("Trommeleinheit mit Toner herausgezogen und auf den Karton gelegt.")
		_melden("raus", true)
	_aktualisieren()


func karton() -> void:
	if einheit_drin:
		Game.msg("Erst die Trommeleinheit aus dem Drucker nehmen (Frontklappe).")
		return
	var opts: Array = []
	if vorrat_trommel > 0:
		opts.append(["Toner in die neue Trommeleinheit umsetzen (grüner Hebel) und einsetzen", func(): einsetzen(true, false)])
	if vorrat_toner > 0:
		opts.append(["Neue Tonerkassette in die bisherige Trommel stecken und einsetzen", func(): einsetzen(false, true)])
	opts.append(["Bisherige Einheit unverändert wieder einsetzen", func(): einsetzen(false, false)])
	opts.append(["Abbrechen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Karton Verbrauchsmaterial", "Trommeleinheit mit Toner liegt auf dem Karton.\nVorrat: Trommeleinheit DR-400 %d×, Tonerkassette TN-400 %d×." % [vorrat_trommel, vorrat_toner], opts, "", "Teile")


func einsetzen(neue_trommel: bool, neuer_toner: bool) -> void:
	Game.hud.close_dialog()
	if neue_trommel:
		vorrat_trommel -= 1
		trommel = "neu"
		Game.add_time(40)
		_melden("trommel", true)
	if neuer_toner:
		vorrat_toner -= 1
		toner = "neu"
		Game.add_time(30)
		_melden("toner", true)
	einheit_drin = true
	Game.add_time(15)
	Game.msg("Trommeleinheit eingeschoben.%s" % (" Toner in die neue Trommel umgesetzt." if neue_trommel else ""))
	_aktualisieren()


func _aktualisieren() -> void:
	_klappe_zu.visible = not klappe_offen
	_klappe_auf.visible = klappe_offen
	_einheit.visible = einheit_drin and klappe_offen
	_einheit.collision_layer = 1 if einheit_drin and klappe_offen else 0
	_alt_auf_karton.visible = not einheit_drin


func _melden(was: String, wert: bool) -> void:
	if Game.fall and Game.fall.has_method("trommel_geaendert"):
		Game.fall.trommel_geaendert(was, wert)
