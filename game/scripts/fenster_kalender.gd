class_name FensterKalender
extends RefCounted
## Admin Center „Wolke 365“ > Aktive Benutzer > Kalender (4.28): Kalenderberechtigungen eines Postfachs wie in
## echten Office-Diensten – Standard für die Organisation „Verfügbarkeit“, je Person Prüfer, Bearbeiter oder
## Stellvertretung (erhält Besprechungsanfragen); private Elemente nur bei Stellvertretung freischaltbar.
## Daten in `KundenWolke` (Felder kalender, kalender_privat). Keine Koordinaten; Fenster im SubViewport.

const AKZENT := Color(0.0, 0.37, 0.72)
const BREITE := 520.0


static func oeffnen(os, upn: String) -> FensterOSFenster:
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var b: Dictionary = w.finde(upn)
	var f := FensterAD._dialog(os, "Kalenderberechtigungen – %s" % b["anzeige"], 560.0)
	f.id = "wolke_kalender"
	var v := f.inhalt
	v.add_child(FensterKonsolen._label("Freigaben dieses Kalenders", 14, AKZENT))
	var liste := FensterKonsolen._label("", 12, FensterAD.TEXT, BREITE)
	v.add_child(liste)
	var laden := func():
		var z: Array = ["Alle in der Organisation (Standard): %s" % KundenWolke.KALENDER_STUFEN[KundenWolke.KALENDER_STANDARD]]
		for u in b["kalender"]:
			z.append("%s: %s%s" % [u, KundenWolke.KALENDER_STUFEN[b["kalender"][u]], " · private Elemente sichtbar" if u in b["kalender_privat"] else ""])
		liste.text = "\n".join(z)
	laden.call()
	v.add_child(FensterKonsolen._label("Person", 12))
	var wer := OptionButton.new()
	wer.custom_minimum_size = Vector2(320, 0)
	for x in w.benutzer:
		if x["aktiv"] and x["upn"] != b["upn"] and x["postfach"] == "Benutzer":
			wer.add_item(x["upn"])
	v.add_child(wer)
	v.add_child(FensterKonsolen._label("Berechtigung", 12))
	var stufe := OptionButton.new()
	stufe.custom_minimum_size = Vector2(420, 0)
	for t in KundenWolke.KALENDER_STUFEN:
		stufe.add_item(t)
	v.add_child(stufe)
	var privat := FensterAD._haken(v, "Stellvertretung darf private Elemente sehen", false)
	var auswahl := func():
		var u := wer.get_item_text(wer.selected) if wer.item_count > 0 else ""
		stufe.select(w.kalender_stufe(upn, u))
		privat.button_pressed = u in b["kalender_privat"]
	auswahl.call()
	wer.item_selected.connect(func(_i): auswahl.call())
	v.add_child(FensterKonsolen._label("Prüfer sehen alle Termindetails, Bearbeiter dürfen Termine anlegen und ändern. Eine Stellvertretung bekommt zusätzlich die Besprechungsanfragen und kann sie annehmen. Als privat markierte Termine bleiben verborgen, außer der Haken ist gesetzt.", 12, FensterAD.TEXT, BREITE))
	var k := FensterOSFenster.knopf("Speichern")
	k.pressed.connect(func():
		if wer.item_count > 0:
			w.kalender_setzen(upn, wer.get_item_text(wer.selected), stufe.selected, privat.button_pressed)
			laden.call())
	var zu := FensterOSFenster.knopf("Schließen")
	zu.pressed.connect(f.schliessen)
	v.add_child(FensterKonsolen._knopfleiste([k, zu]))
	f.set_meta("felder", {"wer": wer, "stufe": stufe, "privat": privat, "speichern": k, "liste": liste})
	Game.add_time(10)
	if Game.fall and Game.fall.has_method("kalender_angesehen"):
		Game.fall.kalender_angesehen(b["upn"])
	FensterAD._zeigen(os, f)
	return f
