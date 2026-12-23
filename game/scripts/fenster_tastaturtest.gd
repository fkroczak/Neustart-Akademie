class_name FensterTastaturtest
extends RefCounted
## Fenster OS: Werkstatt-Werkzeug „Tastaturtest“ (Win+R tastaturtest, 6.15). Vorgabesatz mit allen Buchstaben
## (Pangramm), Eingabefeld und „Auswerten“: listet Buchstaben, die beim Tippen nicht angekommen sind. Fall-Hook
## tastaturtest(fehlend, text). Keine Koordinaten.

const SATZ := "Franz jagt im komplett verwahrlosten Taxi quer durch Bayern"


static func registrieren(os) -> void:
	os.app_fabriken["tastaturtest"] = func(o): return fenster(o)


## Buchstaben des Vorgabesatzes, die im getippten Text fehlen (klein, alphabetisch, ohne Doppelte).
static func fehlend(text: String) -> String:
	var t := text.to_lower()
	var f := ""
	for c in SATZ.to_lower():
		if c != " " and not c in t and not c in f:
			f += c
	var l := Array(f.split("", false))
	l.sort()
	return "".join(l)


static func fenster(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Tastaturtest (Werkstatt)", "app")
	f.custom_minimum_size = Vector2(620, 0)
	f.text("Tastaturtest", 18, FensterKonsolen.AKZENT)
	f.text("Den Satz unten abtippen und „Auswerten“ drücken. Fehlende Buchstaben deuten auf Tasten ohne Kontakt.", 13, Color(0.35, 0.35, 0.4))
	f.text("Vorgabe:  " + SATZ, 14)
	var feld := LineEdit.new()
	feld.custom_minimum_size = Vector2(580, 30)
	feld.placeholder_text = "Hier tippen …"
	f.inhalt.add_child(feld)
	var erg := FensterKonsolen._label("", 14, Color(0.2, 0.2, 0.25), 580)
	var b := FensterOSFenster.knopf("Auswerten", true)
	b.pressed.connect(func():
		var fe := fehlend(feld.text)
		if feld.text.strip_edges() == "":
			erg.text = "Noch nichts getippt."
			return
		if fe == "":
			erg.text = "Alle Buchstaben angekommen. Tastatur in Ordnung."
			erg.add_theme_color_override("font_color", Color(0.1, 0.5, 0.2))
		else:
			erg.text = "Nicht angekommen: %s" % ", ".join(Array(fe.to_upper().split("", false)))
			erg.add_theme_color_override("font_color", Color(0.75, 0.15, 0.1))
		Game.add_time(Peripherie.eingabe_zeit(20), "messen")
		if Game.fall and Game.fall.has_method("tastaturtest"):
			Game.fall.tastaturtest(fe, feld.text))
	f.inhalt.add_child(FensterKonsolen._knopfleiste([b]))
	f.inhalt.add_child(erg)
	f.set_meta("felder", {"feld": feld, "auswerten": b, "ergebnis": erg})
	feld.grab_focus.call_deferred()
	return f
