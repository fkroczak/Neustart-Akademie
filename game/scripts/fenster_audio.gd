class_name FensterAudio
extends RefCounted
## Audio-Fenster von Fenster OS (Auftrag 6.6), wie unter Windows 11: Systemsteuerung „Sound“ (mmsys.cpl) mit
## Wiedergabe- und Aufnahmegeräten, Standardgerät und Pegelanzeige; Einstellungen > Datenschutz und Sicherheit >
## Mikrofon (ms-settings:privacy-microphone) mit dem Schalter „Zugriff auf das Mikrofon“; Besprechungs-App mit
## Testanruf. Daten aus `PcAudio`. Fall-Hooks `audio_pegel()`, `mikro_zugriff_gesetzt()`, `testanruf()`. Keine Koordinaten.

const TEXT := Color(0.1, 0.1, 0.12)
const GRAU := Color(0.42, 0.44, 0.48)
const GRUEN := Color(0.1, 0.6, 0.25)


static func registrieren(os) -> void:
	os.app_fabriken["mmsys"] = func(o): return sound(o)
	os.app_fabriken["mikrofon"] = func(o): return datenschutz(o)
	os.app_fabriken["besprechung"] = func(o): return besprechung(o)


static func _fall(methode: String, args: Array = []) -> void:
	if Game.fall and Game.fall.has_method(methode):
		Game.fall.callv(methode, args)


static func _neu(os, f: FensterOSFenster, app: String) -> void:
	var pos := f.position
	f.schliessen()
	var n: FensterOSFenster = os.starten(app)
	if n:
		n.an_stelle(pos)


static func sound(os) -> FensterOSFenster:
	var a := PcAudio.von(os.pc)
	var f := FensterOSFenster.new("Sound", "monitor")
	f.custom_minimum_size = Vector2(560, 0)
	f.text("Wiedergabe", 15, FensterKonsolen.AKZENT)
	for e in PcAudio.WIEDERGABE:
		var id: String = e[0]
		var z := HBoxContainer.new()
		z.add_child(FensterKonsolen._label("   %s%s" % [e[1], "   – Standardgerät" if a.wiedergabe == id else ""], 13, TEXT, 400))
		if a.wiedergabe != id:
			var b := FensterOSFenster.knopf("Als Standard")
			b.pressed.connect(func():
				a.wiedergabe = id
				Game.add_time(5)
				if Game.fall:
					Game.fall.log_event("Sound: Standard-Wiedergabe = " + PcAudio.name_von(PcAudio.WIEDERGABE, id))
				_neu(os, f, "mmsys"))
			z.add_child(b)
		f.inhalt.add_child(z)
	f.text("Aufnahme", 15, FensterKonsolen.AKZENT)
	for e in PcAudio.AUFNAHME:
		var id: String = e[0]
		var z := HBoxContainer.new()
		z.add_child(FensterKonsolen._label("   %s%s" % [e[1], "   – Standardgerät" if a.aufnahme == id else ""], 13, TEXT, 400))
		if a.aufnahme != id:
			var b := FensterOSFenster.knopf("Als Standard")
			b.pressed.connect(func():
				a.aufnahme = id
				Game.add_time(5)
				if Game.fall:
					Game.fall.log_event("Sound: Standard-Aufnahme = " + PcAudio.name_von(PcAudio.AUFNAHME, id))
				_neu(os, f, "mmsys"))
			z.add_child(b)
		f.inhalt.add_child(z)
	var pegel := FensterKonsolen._label("Pegelanzeige: sprechen Sie ins Mikrofon …", 13, GRAU, 520)
	var balken := ProgressBar.new()
	balken.custom_minimum_size = Vector2(300, 14)
	balken.show_percentage = false
	var fuell := StyleBoxFlat.new()
	fuell.bg_color = GRUEN
	balken.add_theme_stylebox_override("fill", fuell)
	var b := FensterOSFenster.knopf("Ins Mikrofon sprechen (Pegel prüfen)", true)
	b.set_meta("pegel", true)
	b.pressed.connect(func():
		Game.add_time(10)
		var p := a.pegel()
		balken.value = p
		if p > 0:
			pegel.text = "%s: Pegel schlägt aus (grüner Balken, %d %%). Fenster OS hört das Mikrofon." % [PcAudio.name_von(PcAudio.AUFNAHME, a.aufnahme), p]
			pegel.add_theme_color_override("font_color", GRUEN)
		else:
			pegel.text = "%s: kein Pegel." % PcAudio.name_von(PcAudio.AUFNAHME, a.aufnahme)
		if Game.fall:
			Game.fall.log_event("Sound: Pegel am Standard-Mikrofon %d %%" % p)
		_fall("audio_pegel", [p]))
	f.inhalt.add_child(b)
	f.inhalt.add_child(balken)
	f.inhalt.add_child(pegel)
	return f


static func datenschutz(os) -> FensterOSFenster:
	var a := PcAudio.von(os.pc)
	var f := FensterOSFenster.new("Einstellungen – Mikrofon", "zahnrad")
	f.custom_minimum_size = Vector2(560, 0)
	f.text("Datenschutz und Sicherheit > Mikrofon", 15, FensterKonsolen.AKZENT)
	f.text("Zugriff auf das Mikrofon: %s" % ("Ein" if a.mikro_zugriff else "Aus"), 14, TEXT)
	f.text("Ist der Zugriff aus, kann keine App das Mikrofon verwenden – auch die Besprechungs-App nicht. Fenster OS selbst (Pegelanzeige) hört es trotzdem.", 12, GRAU)
	if not a.mikro_zugriff:
		f.text("Hinweis: Diese Einstellung wurde beim letzten Funktionsupdate geändert.", 12, Color(0.6, 0.35, 0.0))
	var b := FensterOSFenster.knopf("Zugriff einschalten" if not a.mikro_zugriff else "Zugriff ausschalten", true)
	b.pressed.connect(func():
		a.mikro_zugriff = not a.mikro_zugriff
		Game.add_time(5)
		if Game.fall:
			Game.fall.log_event("Datenschutz: Zugriff auf das Mikrofon %s" % ("ein" if a.mikro_zugriff else "aus"))
		_fall("mikro_zugriff_gesetzt", [a.mikro_zugriff])
		_neu(os, f, "mikrofon"))
	f.inhalt.add_child(b)
	f.text("Apps mit Mikrofonzugriff: Besprechungen, Sprachrekorder", 12, GRAU)
	return f


static func besprechung(os) -> FensterOSFenster:
	var a := PcAudio.von(os.pc)
	var f := FensterOSFenster.new("Besprechungen", "netz")
	f.custom_minimum_size = Vector2(520, 0)
	f.text("Besprechungen · Geräteeinstellungen", 15, FensterKonsolen.AKZENT)
	f.text("Lautsprecher: %s" % PcAudio.name_von(PcAudio.WIEDERGABE, a.wiedergabe))
	f.text("Mikrofon: %s" % (PcAudio.name_von(PcAudio.AUFNAHME, a.aufnahme) if a.mikro_zugriff else "Keins"))
	var erg := FensterKonsolen._label("", 13, TEXT, 480)
	var b := FensterOSFenster.knopf("Testanruf starten", true)
	b.pressed.connect(func():
		Game.add_time(30)
		var r: Array = a.testanruf()
		erg.text = r[1]
		erg.add_theme_color_override("font_color", GRUEN if r[0] and a.mikro_zugriff else Color(0.7, 0.15, 0.1))
		if Game.fall:
			Game.fall.log_event("Testanruf: " + r[1].split("\n")[0])
		_fall("testanruf", [r[0] and a.mikro_zugriff and a.aufnahme == "headset" and a.wiedergabe == "headset"]))
	f.inhalt.add_child(b)
	f.inhalt.add_child(erg)
	return f
