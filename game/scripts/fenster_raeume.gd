class_name FensterRaeume
extends RefCounted
## Seite „Räume und Ausstattung“ im Wolke 365 Admin Center (4.16): Raumliste, Raum hinzufügen (Name, Alias, Kapazität,
## Ort), Buchungsoptionen (Anfragen automatisch annehmen, Konflikte zulassen) und Testbuchung im Kalender mit zwei
## überlappenden Anfragen. Raumpostfächer brauchen keine Lizenz. Daten: KundenWolke.raeume. Keine Koordinaten.


static func seite(os, f: FensterOSFenster, seite_box: VBoxContainer, w: KundenWolke, zeigen: Callable) -> void:
	seite_box.add_child(FensterKonsolen._label("Räume und Ausstattung", 16))
	seite_box.add_child(FensterKonsolen._label("Raumpostfächer machen Besprechungsräume im Kalender buchbar. Sie brauchen keine Lizenz.", 12, FensterAD.TEXT, 700))
	var z: Array = []
	for n in w.raeume:
		var r: Dictionary = w.raeume[n]
		z.append([n, r["adresse"], str(r["kapazitaet"]), r["ort"] if r["ort"] != "" else "–", "automatisch" if r["auto"] else "manuell"])
	var t := FensterWolke._tabelle(["Name", "E-Mail-Adresse", "Kapazität", "Ort", "Buchung"], z, [160, 210, 70, 120, 100])
	t.custom_minimum_size = Vector2(0, 160)
	seite_box.add_child(t)
	f.set_meta("liste", t)
	var gewaehlt := func() -> String:
		var it := t.get_selected()
		if it == null and w.raeume.size() == 1:
			return w.raeume.keys()[0]
		return it.get_text(0) if it != null else ""
	var k_neu := FensterOSFenster.knopf("Raum hinzufügen")
	k_neu.pressed.connect(func(): dialog(os, "", zeigen))
	var k_b := FensterOSFenster.knopf("Buchungsoptionen")
	k_b.pressed.connect(func():
		var n: String = gewaehlt.call()
		if n != "":
			dialog(os, n, zeigen))
	var k_t := FensterOSFenster.knopf("Testbuchung (zwei Anfragen)")
	var erg := FensterKonsolen._label("", 12, FensterAD.TEXT, 700)
	k_t.pressed.connect(func():
		var n: String = gewaehlt.call()
		if n == "":
			return
		var e: Array = w.testbuchung(n)
		erg.text = "Kalender „%s“:\n%s" % [n, "\n".join(e)]
		var schlecht: bool = "vorläufig" in erg.text or "DOPPELT" in erg.text
		erg.add_theme_color_override("font_color", Color(0.75, 0.15, 0.1) if schlecht else Color(0.1, 0.45, 0.15)))
	seite_box.add_child(FensterKonsolen._knopfleiste([k_neu, k_b, k_t]))
	seite_box.add_child(erg)
	f.set_meta("raum", {"test": k_t, "ergebnis": erg, "optionen": k_b})


## Raum anlegen (name == "") oder Buchungsoptionen bearbeiten. Felder für Tests unter Meta „felder“.
static func dialog(os, name: String, fertig: Callable) -> FensterOSFenster:
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var neu := name == ""
	var r: Dictionary = {} if neu else w.raeume[name]
	var f := FensterAD._dialog(os, "Raum hinzufügen" if neu else "Buchungsoptionen – %s" % name, 520.0)
	f.id = "wolke_raum"
	var v := f.inhalt
	var felder := {}
	if neu:
		felder["name"] = FensterAD._feld(v, "Name")
		felder["alias"] = FensterAD._feld(v, "E-Mail-Adresse (Alias) @%s" % KundenWolke.MANDANT)
	else:
		v.add_child(FensterKonsolen._label("Raumpostfach · %s" % r["adresse"], 12, FensterWolke.AKZENT, 480))
	var kap := FensterAD._feld(v, "Kapazität (Personen)")
	kap.text = "" if neu else str(r["kapazitaet"])
	var ort := FensterAD._feld(v, "Ort")
	ort.text = "" if neu else r["ort"]
	var auto: CheckBox = null
	var konf: CheckBox = null
	if not neu:
		auto = FensterAD._haken(v, "Besprechungsanfragen automatisch annehmen", r["auto"])
		konf = FensterAD._haken(v, "Überschneidende Besprechungen zulassen (Konflikte)", r["konflikte"])
		v.add_child(FensterKonsolen._label("Ab Werk: automatisch annehmen, Konflikte ablehnen. Ohne automatische Annahme bleiben Anfragen „vorläufig“.", 11, FensterAD.TEXT, 480))
	var ok := FensterOSFenster.knopf("Raum erstellen" if neu else "Speichern")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		if neu:
			var fehler := w.raum_anlegen((felder["name"] as LineEdit).text, (felder["alias"] as LineEdit).text, kap.text.to_int(), ort.text)
			if fehler != "":
				os.meldung("Wolke 365 Admin Center", fehler, "fehler")
				return
		else:
			w.raum_aendern(name, kap.text.to_int(), ort.text, auto.button_pressed, konf.button_pressed)
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	felder.merge({"kapazitaet": kap, "ort": ort, "auto": auto, "konflikte": konf, "ok": ok})
	f.set_meta("felder", felder)
	FensterAD._zeigen(os, f)
	return f
