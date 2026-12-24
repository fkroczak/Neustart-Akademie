class_name FensterDrucker
extends RefCounted
## Fenster OS: Einstellungen > Bluetooth und Geräte > Drucker und Scanner (ms-settings:printers, 6.14) mit
## Standarddrucker, Schalter „Fenster verwaltet meinen Standarddrucker“ (an = Standard nicht von Hand setzbar),
## Drucker entfernen und einer Textverarbeitung zum Probedruck (Strg+P an den Standarddrucker, „Als PDF
## speichern“). Daten: `PcDrucker`. Keine Koordinaten.

const TEXT := Color(0.1, 0.1, 0.12)
const GRAU := Color(0.42, 0.44, 0.48)


static func registrieren(os) -> void:
	os.app_fabriken["drucker_einst"] = func(o): return einstellungen(o)


static func einstellungen(os) -> FensterOSFenster:
	var d := PcDrucker.von(os.pc)
	var f := FensterOSFenster.new("Einstellungen – Drucker und Scanner", "zahnrad")
	f.id = "drucker_einst"
	f.custom_minimum_size = Vector2(600, 0)
	f.text("Bluetooth und Geräte > Drucker und Scanner", 15, FensterKonsolen.AKZENT)
	var knoepfe := {}
	for n in d.liste:
		var z := HBoxContainer.new()
		z.add_child(FensterKonsolen._label("   %s%s" % [n, "   – Standard" if d.standard == n else ""], 13, TEXT, 330))
		var s := FensterOSFenster.knopf("Als Standard")
		s.disabled = d.auto or d.standard == n
		s.pressed.connect(func():
			d.standard_setzen(n)
			_neu(os, f))
		var e := FensterOSFenster.knopf("Entfernen")
		e.pressed.connect(func():
			d.entfernen(n)
			_neu(os, f))
		z.add_child(s)
		z.add_child(e)
		f.inhalt.add_child(z)
		knoepfe[n] = {"standard": s, "entfernen": e}
	var cb := CheckBox.new()
	cb.text = "Fenster verwaltet meinen Standarddrucker"
	cb.button_pressed = d.auto
	cb.add_theme_color_override("font_color", TEXT)
	cb.add_theme_color_override("font_pressed_color", TEXT)
	cb.toggled.connect(func(an: bool):
		d.auto_setzen(an)
		_neu(os, f))
	f.inhalt.add_child(cb)
	f.text("Ist diese Einstellung an, wird der zuletzt verwendete Drucker zum Standarddrucker.", 12, GRAU)
	f.text("Textverarbeitung – „Angebot Weber.docx“", 14, FensterKonsolen.AKZENT)
	var erg := FensterKonsolen._label("", 12, TEXT, 560)
	var p := FensterOSFenster.knopf("Drucken (Strg+P, Standarddrucker)", true)
	p.pressed.connect(func(): erg.text = d.drucken())
	var pdf := FensterOSFenster.knopf("Als PDF speichern")
	pdf.pressed.connect(func():
		erg.text = d.drucken(PcDrucker.PDF)
		if d.auto:
			_neu(os, f, erg.text))
	f.inhalt.add_child(FensterKonsolen._knopfleiste([p, pdf]))
	f.inhalt.add_child(erg)
	f.set_meta("felder", {"drucker": knoepfe, "auto": cb, "drucken": p, "pdf": pdf, "ergebnis": erg})
	if Game.fall and Game.fall.has_method("drucker_einst_gelesen"):
		Game.fall.drucker_einst_gelesen(d)
	return f


static func _neu(os, f: FensterOSFenster, ergebnis := "") -> void:
	var pos := f.position
	f.schliessen()
	var n: FensterOSFenster = os.starten("drucker_einst")
	if n:
		n.an_stelle(pos)
		if ergebnis != "":
			(n.get_meta("felder")["ergebnis"] as Label).text = ergebnis
