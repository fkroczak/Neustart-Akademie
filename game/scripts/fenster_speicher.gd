class_name FensterSpeicher
extends RefCounted
## Speicher-Werkzeuge von Fenster OS, aufgebaut wie unter Windows 11: Datenträgerbereinigung (cleanmgr) mit
## Kategorien, Beschreibung und „Systemdateien bereinigen“, Fenster Update (ms-settings:windowsupdate) mit Status
## und „Erneut versuchen“, Einstellungen > Speicher (ms-settings:storagesense) mit Belegung und Speicheroptimierung.
## Daten aus `Speicherplatz` (Auftrag 3.9); an anderen PCs ein aufgeräumtes System. Keine Koordinaten.

const TEXT := Color(0.1, 0.1, 0.12)
const GRAU := Color(0.42, 0.44, 0.48)


static func registrieren(os) -> void:
	os.app_fabriken["cleanmgr"] = func(o): return bereinigung(o)
	os.app_fabriken["update"] = func(o): return update(o)
	os.app_fabriken["speicher"] = func(o): return speicher(o)


static func _sp(os) -> Speicherplatz:
	if os.pc == null:
		return null
	var s = os.pc.get("speicherplatz")
	return s if s is Speicherplatz else null


static func _fall(methode: String, args: Array = []) -> void:
	if Game.fall and Game.fall.has_method(methode):
		Game.fall.callv(methode, args)


static func _neu_oeffnen(os, f: FensterOSFenster, app: String) -> void:
	var pos := f.position
	f.schliessen()
	var n: FensterOSFenster = os.starten(app)
	if n:
		n.an_stelle(pos)


# ---------------------------------------------------------------- Datenträgerbereinigung

static func bereinigung(os) -> FensterOSFenster:
	var sp := _sp(os)
	var f := FensterOSFenster.new("Datenträgerbereinigung für System (C:)", "festplatte")
	f.custom_minimum_size = Vector2(560, 0)
	var angebot: Array = sp.angebot() if sp else [Speicherplatz.KATEGORIEN[0], Speicherplatz.KATEGORIEN[1], Speicherplatz.KATEGORIEN[4]]
	var summe := 0.0
	for k in angebot:
		summe += _gb(sp, k)
	f.inhalt.add_child(FensterKonsolen._label("Mit der Datenträgerbereinigung können Sie bis zu %s Speicherplatz auf System (C:) freigeben." % _gb_text(summe), 13, TEXT, 520))
	f.inhalt.add_child(FensterKonsolen._label("Zu löschende Dateien:", 13, TEXT))
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 2)
	var rahmen := PanelContainer.new()
	rahmen.add_theme_stylebox_override("panel", FensterOSFenster.stil(Color.WHITE, 2, Color(0.8, 0.81, 0.84)))
	if angebot.size() > 7:
		# Nach „Systemdateien bereinigen“ kommen weitere Kategorien: Liste mit Bildlauf, Fenster bleibt auf dem Bildschirm
		var rollen := ScrollContainer.new()
		rollen.custom_minimum_size.y = 200
		rollen.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rollen.add_child(liste)
		rahmen.add_child(rollen)
	else:
		rahmen.add_child(liste)
	f.inhalt.add_child(rahmen)
	var gesamt := FensterKonsolen._label("", 13, TEXT)
	var beschreibung := FensterKonsolen._label("", 12, GRAU, 520)
	beschreibung.custom_minimum_size.y = 48
	var boxen := {}
	var neu_rechnen := func():
		var s := 0.0
		for id in boxen:
			if (boxen[id] as CheckBox).button_pressed:
				s += _gb(sp, Speicherplatz.kategorie(id))
		gesamt.text = "Gesamtspeicherplatz, der freigegeben wird:   %s" % _gb_text(s)
	for k in angebot:
		var cb := CheckBox.new()
		cb.text = k[1]
		cb.button_pressed = k[4]
		cb.add_theme_font_size_override("font_size", 13)
		for farbe in ["font_color", "font_pressed_color", "font_hover_color", "font_hover_pressed_color", "font_focus_color"]:
			cb.add_theme_color_override(farbe, TEXT)
		var h := HBoxContainer.new()
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(cb)
		h.add_child(FensterKonsolen._label(_gb_text(_gb(sp, k)), 13, TEXT))
		liste.add_child(h)
		var info: String = k[5]
		cb.toggled.connect(func(_an: bool):
			beschreibung.text = "Beschreibung: " + info
			neu_rechnen.call())
		boxen[k[0]] = cb
	neu_rechnen.call()
	if not angebot.is_empty():
		beschreibung.text = "Beschreibung: " + str(angebot[0][5])
	f.inhalt.add_child(gesamt)
	f.inhalt.add_child(beschreibung)
	var system := FensterOSFenster.knopf("Systemdateien bereinigen")
	system.custom_minimum_size.x = 190
	system.disabled = sp != null and sp.systemdateien
	system.pressed.connect(func():
		if sp:
			sp.systemdateien = true
			Game.add_time(25)    # berechnet den Komponentenspeicher neu
			_fall("speicher_systemdateien")
		_neu_oeffnen(os, f, "cleanmgr"))
	var ok := FensterOSFenster.knopf("OK", true)
	ok.pressed.connect(func():
		var ids: Array = boxen.keys().filter(func(id): return (boxen[id] as CheckBox).button_pressed)
		_rueckfrage(os, f, ids))
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	var leiste := FensterKonsolen._knopfleiste([system, Control.new(), ok, ab])
	leiste.get_child(1).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.inhalt.add_child(leiste)
	f.set_meta("boxen", boxen)
	f.set_meta("system", system)
	f.set_meta("ok", ok)
	f.set_meta("summe", summe)
	Game.add_time(15)       # Berechnung beim Öffnen
	return f


static func _rueckfrage(os, f: FensterOSFenster, ids: Array) -> void:
	var m: FensterOSFenster = os.meldung("Datenträgerbereinigung", "Möchten Sie diese Dateien wirklich endgültig löschen?", "warnung")
	var leiste: HBoxContainer = m.inhalt.get_child(m.inhalt.get_child_count() - 1)
	var ok: Button = leiste.get_child(0)
	ok.text = "Dateien löschen"
	ok.custom_minimum_size.x = 130
	ok.pressed.connect(func():
		var sp := _sp(os)
		var gb := 0.0
		if sp:
			gb = sp.bereinigen(ids)
		Game.add_time(30 + int(gb * 3.0))
		f.schliessen()
		if Game.fall:
			Game.fall.log_event("Datenträgerbereinigung: %s gelöscht (%s)" % [_gb_text(gb), ", ".join(ids.map(func(id): return Speicherplatz.kategorie(id)[1]))])
		_fall("speicher_bereinigt", [ids]))
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(m.schliessen)
	leiste.add_child(ab)
	m.set_meta("loeschen", ok)
	m.id = "cleanmgr_frage"


static func _gb(sp: Speicherplatz, k: Array) -> float:
	return float(k[2]) if sp else float(k[2]) * 0.05


static func _gb_text(gb: float) -> String:
	if gb < 1.0:
		return ("%d MB" % int(round(gb * 1024.0)))
	return ("%.2f GB" % gb).replace(".", ",")


# ---------------------------------------------------------------- Fenster Update

static func update(os) -> FensterOSFenster:
	if Game.fall and Game.fall.has_method("update_seite"):
		return Game.fall.update_seite(os)
	var sp := _sp(os)
	var f := FensterOSFenster.new("Einstellungen · Fenster Update", "zahnrad")
	f.custom_minimum_size = Vector2(640, 300)
	f.inhalt.add_child(FensterKonsolen._label("Fenster Update", 20, TEXT))
	var fehler := sp != null and not sp.update_installiert and not sp.update_neustart
	var t := sp.status_text() if sp else "Sie sind auf dem neuesten Stand.\nZuletzt geprüft: heute"
	var status := FensterKonsolen._label(t, 14, Color(0.7, 0.15, 0.1) if fehler else TEXT, 600)
	f.inhalt.add_child(status)
	var knopf := FensterOSFenster.knopf("Erneut versuchen" if fehler else ("Jetzt neu starten" if sp and sp.update_neustart else "Nach Updates suchen"), true)
	knopf.custom_minimum_size.x = 170
	knopf.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	knopf.pressed.connect(func():
		if sp == null:
			Game.add_time(20)
			return
		if sp.update_neustart:
			if Game.fall:
				Game.fall._os_restart()
			return
		if sp.update_installiert:
			Game.add_time(20)
			return
		var ok := sp.update_starten()
		Game.add_time(540 if ok else 150)    # herunterladen und vorbereiten bzw. bis zum Abbruch
		if Game.fall:
			Game.fall.log_event("Fenster Update: %s" % ("Funktionsupdate vorbereitet, Neustart erforderlich" if ok else "erneut Fehler %s (zu wenig Speicherplatz)" % Speicherplatz.FEHLER))
		_fall("update_versucht", [ok])
		_neu_oeffnen(os, f, "update"))
	f.inhalt.add_child(knopf)
	f.inhalt.add_child(FensterKonsolen._label("Updateverlauf", 15, TEXT))
	var verlauf := "%s – Fehler bei der Installation am 19.12.2026 – %s\n%s – Fehler bei der Installation am 16.12.2026 – %s" % [
		Speicherplatz.UPDATE, Speicherplatz.FEHLER, Speicherplatz.UPDATE, Speicherplatz.FEHLER] if sp else "Kumulatives Update – Erfolgreich installiert"
	if sp and sp.update_installiert:
		verlauf = "%s – Erfolgreich installiert\n" % Speicherplatz.UPDATE + verlauf
	f.inhalt.add_child(FensterKonsolen._label(verlauf, 12, GRAU, 600))
	f.set_meta("status", status)
	f.set_meta("knopf", knopf)
	if fehler and not sp.update_fehler_gesehen:
		sp.update_fehler_gesehen = true
		if Game.fall:
			Game.fall.log_event("Fenster Update: Fehler %s – nicht genügend Speicherplatz" % Speicherplatz.FEHLER)
	if sp:
		_fall("update_angezeigt", [sp.update_installiert])
	return f


# ---------------------------------------------------------------- Einstellungen > Speicher

static func speicher(os) -> FensterOSFenster:
	var sp := _sp(os)
	var f := FensterOSFenster.new("Einstellungen · System > Speicher", "zahnrad")
	f.custom_minimum_size = Vector2(640, 0)
	var kap: float = Speicherplatz.KAPAZITAET if sp else float(FensterKonsolen.hardware(os.pc)["gb"]) - 0.85
	var frei: float = sp.frei() if sp else kap * 0.74
	f.inhalt.add_child(FensterKonsolen._label("Lokaler Datenträger (C:)", 16, TEXT))
	var balken := ProgressBar.new()
	balken.show_percentage = false
	balken.custom_minimum_size = Vector2(600, 14)
	balken.value = 100.0 * (1.0 - frei / kap)
	var rot := frei / kap < 0.1
	balken.add_theme_stylebox_override("background", FensterOSFenster.stil(Color(0.88, 0.89, 0.91), 2))
	balken.add_theme_stylebox_override("fill", FensterOSFenster.stil(Color(0.82, 0.18, 0.15) if rot else Color(0.15, 0.55, 0.9), 2))
	f.inhalt.add_child(balken)
	f.inhalt.add_child(FensterKonsolen._label("%s belegt · %s frei" % [_gb_text(kap - frei), _gb_text(frei)], 12, GRAU))
	var zeilen: Array
	if sp:
		var temp := 0.0
		for id in ["dl_prog", "inet", "temp", "mini", "update", "do", "upgrade_log", "papierkorb"]:
			if not id in sp.geloescht:
				temp += float(Speicherplatz.kategorie(id)[2])
		zeilen = [["Apps und Features", "214,60 GB"], ["Temporäre Dateien (inkl. Papierkorb, Update-Reste)", _gb_text(temp)],
			["Downloads", _gb_text(0.0 if "downloads" in sp.geloescht else 68.3)], ["Bilder und Videos", "54,20 GB"], ["System und reserviert", "38,90 GB"]]
		if not sp.speicher_gelesen:
			sp.speicher_gelesen = true
			if Game.fall:
				Game.fall.log_event("Speicher angesehen: C: %s frei von %s" % [_gb_text(frei), _gb_text(kap)])
	else:
		zeilen = [["Apps und Features", _gb_text(kap * 0.16)], ["Temporäre Dateien", "1,20 GB"], ["System und reserviert", "24,30 GB"]]
	f.inhalt.add_child(FensterKonsolen._tabelle(["Kategorie", "Belegt"], zeilen, [420, 150]))
	var opt := CheckButton.new()
	f.inhalt.add_child(FensterKonsolen._label("Speicheroptimierung räumt temporäre Dateien und Papierkorb-Inhalte älter als 30 Tage automatisch auf.", 12, GRAU, 600))
	opt.button_pressed = sp != null and sp.optimierung
	opt.text = "Speicheroptimierung: " + ("Ein" if opt.button_pressed else "Aus")
	opt.add_theme_font_size_override("font_size", 13)
	for farbe in ["font_color", "font_pressed_color", "font_hover_color", "font_hover_pressed_color", "font_focus_color"]:
		opt.add_theme_color_override(farbe, TEXT)
	opt.toggled.connect(func(an: bool):
		opt.text = "Speicheroptimierung: " + ("Ein" if an else "Aus")
		if sp == null:
			return
		sp.optimierung = an
		Game.add_time(5)
		if Game.fall:
			Game.fall.log_event("Speicheroptimierung %s" % ("eingeschaltet" if an else "ausgeschaltet"))
		_fall("speicheroptimierung", [an]))
	f.inhalt.add_child(opt)
	f.set_meta("optimierung", opt)
	return f
