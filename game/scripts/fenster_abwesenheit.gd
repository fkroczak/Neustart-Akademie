class_name FensterAbwesenheit
extends RefCounted
## E-Mail-Einstellungen eines Benutzers im Wolke 365 Admin Center (Auftrag 4.12), aufgebaut wie die Postfach-
## Einstellungen im Original: Automatische Antworten (intern/extern, Zeitraum), E-Mail-Weiterleitung (mit
## „Kopie behalten“) und Postfachberechtigungen (Vollzugriff für eine Stellvertretung), dazu eine Testmail.
## Daten in `KundenWolke` (Felder auto, weiterleitung, kopie, vollzugriff). Keine Koordinaten.

const AKZENT := Color(0.0, 0.37, 0.72)
const BREITE := 470.0


static func _auswahl(v: Control, eintraege: Array, wahl: int) -> OptionButton:
	var o := OptionButton.new()
	for e in eintraege:
		o.add_item(str(e))
	o.select(wahl)
	o.clip_text = true
	o.custom_minimum_size = Vector2(BREITE, 0)
	o.add_theme_font_size_override("font_size", 12)
	v.add_child(o)
	return o


## Textvorlagen: Auswahl „Vorlage 1/2“ und darunter der volle Text, damit man ihn lesen kann.
static func _vorlage(v: Control, texte: Array, wahl: int) -> OptionButton:
	var namen: Array = []
	for i in texte.size():
		namen.append("Textvorlage %d" % (i + 1))
	var o := _auswahl(v, namen, wahl)
	var vorschau := FensterKonsolen._label("", 12, Color(0.25, 0.27, 0.3), BREITE)
	var rahmen := PanelContainer.new()
	rahmen.add_theme_stylebox_override("panel", FensterOSFenster.stil(Color.WHITE, 3, Color(0.82, 0.83, 0.86)))
	rahmen.custom_minimum_size = Vector2(BREITE, 64)
	rahmen.add_child(vorschau)
	v.add_child(rahmen)
	var zeigen := func(i: int): vorschau.text = str(texte[i])
	zeigen.call(wahl)
	o.item_selected.connect(zeigen)
	o.set_meta("vorschau", vorschau)
	return o


static func oeffnen(os, upn: String) -> FensterOSFenster:
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var b: Dictionary = w.finde(upn)
	var f := FensterAD._dialog(os, "E-Mail-Einstellungen – %s" % b["anzeige"], 1000.0)
	f.id = "wolke_mail"
	var spalten := HBoxContainer.new()
	spalten.add_theme_constant_override("separation", 24)
	f.inhalt.add_child(spalten)
	var v := VBoxContainer.new()
	var rechts := VBoxContainer.new()
	spalten.add_child(v)
	spalten.add_child(rechts)
	var a: Dictionary = b["auto"]
	# Automatische Antworten
	v.add_child(FensterKonsolen._label("Automatische Antworten", 14, AKZENT))
	var an := FensterAD._haken(v, "Automatische Antworten senden", a["an"])
	var geplant := FensterAD._haken(v, "Nur in diesem Zeitraum senden:", a["geplant"])
	v.add_child(FensterKonsolen._label("        %s  bis  %s" % [KundenWolke.ABWESEND_VON, KundenWolke.ABWESEND_BIS], 12))
	v.add_child(FensterKonsolen._label("Nachricht an Absender innerhalb der Organisation:", 12))
	var intern := _vorlage(v, KundenWolke.TEXTE_INTERN, a["intern"])
	var extern_an := FensterAD._haken(v, "Automatische Antworten an Absender außerhalb der Organisation senden", a["extern_an"])
	var extern := _vorlage(v, KundenWolke.TEXTE_EXTERN, a["extern"])
	var k_a := FensterOSFenster.knopf("Automatische Antworten speichern")
	k_a.custom_minimum_size.x = 250
	k_a.pressed.connect(func():
		w.abwesenheit_setzen(upn, an.button_pressed, geplant.button_pressed, intern.selected, extern_an.button_pressed, extern.selected))
	v.add_child(FensterKonsolen._knopfleiste([k_a]))
	# Posteingangsregeln (4.27)
	v.add_child(FensterKonsolen._label("Posteingangsregeln", 14, AKZENT))
	var regeln := FensterKonsolen._label("", 12, FensterAD.TEXT, BREITE)
	v.add_child(regeln)
	var regel_wahl := OptionButton.new()
	var regeln_laden := func():
		var l: Array = b["regeln"]
		regel_wahl.clear()
		if l.is_empty():
			regeln.text = "Keine Regeln."
			return
		var t: Array = []
		for r in l:
			t.append("„%s“\n    Wenn: %s\n    Dann: %s" % [r["name"], r["wenn"], r["dann"]])
			regel_wahl.add_item("Regel „%s“" % r["name"])
		regeln.text = "\n".join(t)
	regeln_laden.call()
	v.add_child(regel_wahl)
	var k_r := FensterOSFenster.knopf("Regel löschen")
	k_r.custom_minimum_size.x = 160
	k_r.pressed.connect(func():
		if regel_wahl.item_count > 0:
			w.regel_loeschen(upn, regel_wahl.selected)
			regeln_laden.call())
	v.add_child(FensterKonsolen._knopfleiste([k_r]))
	# Weiterleitung
	rechts.add_child(FensterKonsolen._label("E-Mail-Weiterleitung", 14, AKZENT))
	var ziele: Array = KundenWolke.WEITERLEITUNG_ZIELE.map(func(z): return "(keine Weiterleitung)" if z == "" else z)
	var ziel := _auswahl(rechts, ziele, maxi(0, KundenWolke.WEITERLEITUNG_ZIELE.find(b["weiterleitung"])))
	var kopie := FensterAD._haken(rechts, "Kopie der weitergeleiteten E-Mails im Postfach behalten", b["kopie"])
	var k_w := FensterOSFenster.knopf("Weiterleitung speichern")
	k_w.custom_minimum_size.x = 190
	k_w.pressed.connect(func():
		w.weiterleitung_setzen(upn, KundenWolke.WEITERLEITUNG_ZIELE[ziel.selected], kopie.button_pressed))
	rechts.add_child(FensterKonsolen._knopfleiste([k_w]))
	# Postfachberechtigungen
	rechts.add_child(FensterKonsolen._label("Postfachberechtigungen", 14, AKZENT))
	var info := FensterKonsolen._label("", 12, FensterAD.TEXT, BREITE)
	var laden := func():
		var l: Array = b["vollzugriff"]
		info.text = "Vollzugriff (lesen und bearbeiten): %s" % (", ".join(l) if not l.is_empty() else "–")
	laden.call()
	rechts.add_child(info)
	var personen: Array = []
	for x in w.benutzer:
		if x["aktiv"] and x["upn"] != b["upn"] and x["postfach"] == "Benutzer":
			personen.append(x["upn"])
	var wer := _auswahl(rechts, personen, 0)
	wer.custom_minimum_size.x = 300
	var voll := FensterAD._haken(rechts, "Vollzugriff", true)
	var k_v := FensterOSFenster.knopf("Berechtigung speichern")
	k_v.custom_minimum_size.x = 190
	k_v.pressed.connect(func():
		w.vollzugriff_setzen(upn, wer.get_item_text(wer.selected), voll.button_pressed)
		laden.call())
	rechts.add_child(FensterKonsolen._knopfleiste([k_v]))
	# Test
	var erg := FensterKonsolen._label("", 12, AKZENT, BREITE)
	var k_t := FensterOSFenster.knopf("Testmail von extern senden")
	k_t.custom_minimum_size.x = 210
	k_t.pressed.connect(func():
		erg.text = w.testmail(upn)
		if Game.fall and Game.fall.has_method("testmail"):
			Game.fall.testmail(b["upn"], b["gb"] < KundenWolke.KONTINGENT))
	var zu := FensterOSFenster.knopf("Schließen")
	zu.pressed.connect(f.schliessen)
	rechts.add_child(FensterKonsolen._label("Test", 14, AKZENT))
	rechts.add_child(FensterKonsolen._knopfleiste([k_t, zu]))
	rechts.add_child(erg)
	f.set_meta("felder", {"an": an, "geplant": geplant, "intern": intern, "extern_an": extern_an, "extern": extern, "auto_speichern": k_a,
		"ziel": ziel, "kopie": kopie, "weiter_speichern": k_w, "wer": wer, "voll": voll, "recht_speichern": k_v,
		"testmail": k_t, "ergebnis": erg, "info": info, "regeln": regeln, "regel_wahl": regel_wahl, "regel_loeschen": k_r})
	Game.add_time(10)
	if Game.fall and Game.fall.has_method("mail_einstellungen_angesehen"):
		Game.fall.mail_einstellungen_angesehen(b["upn"])
	FensterAD._zeigen(os, f)
	return f
