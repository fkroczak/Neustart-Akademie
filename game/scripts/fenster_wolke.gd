class_name FensterWolke
extends RefCounted
## Admin Center des fiktiven Cloud-Dienstes „Wolke 365“ im Weitblick Browser (Win+R „admin.wolke365.de“):
## Aktive Benutzer (Lizenzen verwalten, Postfach in freigegebenes Postfach umwandeln), Lizenzübersicht und
## Freigegebene Postfächer (Mitglieder mit Vollzugriff und „Senden als“). Aufbau wie die Admin Center echter
## Office-Cloud-Dienste. Daten: Kundendomaene.aktiv.wolke. Keine Koordinaten; Fenster im SubViewport.

const AKZENT := Color(0.0, 0.37, 0.72)
const SEITEN := ["Aktive Benutzer", "Lizenzen", "Freigegebene Postfächer"]


static func oeffnen(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Weitblick Browser – admin.wolke365.de", "netz")
	f.custom_minimum_size = Vector2(980, 500)
	if not FensterAD.erreichbar(os):
		f.inhalt.add_child(FensterKonsolen._label("Hmm … diese Seite ist nicht erreichbar.\n\nÜberprüfen Sie die Netzwerkverbindung.", 14, FensterAD.TEXT, 900))
		return f
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	f.inhalt.add_child(FensterKonsolen._label("Wolke 365 Admin Center · %s · angemeldet als admin@%s" % [KundenWolke.MANDANT, KundenWolke.MANDANT], 13, AKZENT))
	var h := HBoxContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_theme_constant_override("separation", 12)
	f.inhalt.add_child(h)
	var nav := VBoxContainer.new()
	nav.custom_minimum_size = Vector2(200, 0)
	h.add_child(nav)
	var seite := VBoxContainer.new()
	seite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(seite)
	var zustand := {"seite": SEITEN[0]}
	# Lambdas fangen lokale Variablen als Kopie ein: Selbstbezug über das Dictionary
	var zeigen := func():
		var neu_zeigen: Callable = zustand["zeigen"]
		for c in seite.get_children():
			seite.remove_child(c)
			c.queue_free()
		match zustand["seite"]:
			"Aktive Benutzer":
				_benutzer(os, f, seite, w, neu_zeigen)
			"Lizenzen":
				_lizenzen(f, seite, w)
			"Freigegebene Postfächer":
				_postfaecher(os, f, seite, w, neu_zeigen)
	zustand["zeigen"] = zeigen
	for s in SEITEN:
		var k := FensterOSFenster.knopf(s)
		k.custom_minimum_size = Vector2(190, 32)
		k.pressed.connect(func():
			zustand["seite"] = s
			zeigen.call())
		nav.add_child(k)
	f.set_meta("seite", zustand)
	f.set_meta("zeigen", zeigen)
	zeigen.call()
	Game.add_time(20)
	if Game.fall and Game.fall.has_method("wolke_geoeffnet"):
		Game.fall.wolke_geoeffnet()
	return f


static func _tabelle(spalten: Array, zeilen: Array, breiten: Array) -> Tree:
	var alt := FensterKonsolen.tabellen_breite
	FensterKonsolen.tabellen_breite = 710.0
	var t := FensterKonsolen._tabelle(spalten, zeilen, breiten)
	FensterKonsolen.tabellen_breite = alt
	t.custom_minimum_size = Vector2(0, 300)
	return t


static func _benutzer(os, f: FensterOSFenster, seite: VBoxContainer, w: KundenWolke, zeigen: Callable) -> void:
	seite.add_child(FensterKonsolen._label("Aktive Benutzer", 16))
	var zeilen: Array = []
	for b in w.benutzer:
		var post := "kein Postfach" if b["postfach"] == "" else ("Freigegebenes Postfach" if b["postfach"] == "Freigegeben" else "Benutzerpostfach")
		if b["loeschung"]:
			post += " (wird gelöscht)"
		zeilen.append([b["anzeige"], b["upn"], KundenWolke.PRODUKT if b["lizenz"] else "Nicht lizenziert", post])
	var t := _tabelle(["Anzeigename", "Benutzername", "Lizenzen", "Postfach"], zeilen, [140, 205, 195, 170])
	for it in t.get_root().get_children():
		it.set_metadata(0, it.get_text(1))
		if it.get_text(2) == "Nicht lizenziert" or "gelöscht" in it.get_text(3):
			it.set_custom_color(2 if it.get_text(2) == "Nicht lizenziert" else 3, Color(0.7, 0.3, 0.0))
	seite.add_child(t)
	f.set_meta("liste", t)
	var gewaehlt := func() -> String:
		var it := t.get_selected()
		return str(it.get_metadata(0)) if it != null else ""
	var k_l := FensterOSFenster.knopf("Lizenzen verwalten")
	k_l.pressed.connect(func():
		var u: String = gewaehlt.call()
		if u != "":
			lizenz_dialog(os, u, zeigen))
	var k_u := FensterOSFenster.knopf("In freigegebenes Postfach umwandeln")
	k_u.pressed.connect(func():
		var u: String = gewaehlt.call()
		if u != "":
			umwandeln_dialog(os, u, zeigen))
	seite.add_child(FensterKonsolen._knopfleiste([k_l, k_u]))


static func _lizenzen(f: FensterOSFenster, seite: VBoxContainer, w: KundenWolke) -> void:
	seite.add_child(FensterKonsolen._label("Lizenzen", 16))
	var t := _tabelle(["Produkt", "Gekauft", "Zugewiesen", "Verfügbar"], [[KundenWolke.PRODUKT, str(KundenWolke.LIZENZEN_GEKAUFT), str(w.lizenzen_belegt()), str(w.lizenzen_frei())]], [320, 125, 125, 130])
	t.custom_minimum_size = Vector2(0, 70)
	seite.add_child(t)
	seite.add_child(FensterKonsolen._label("Zugewiesen an:", 13, AKZENT))
	var z: Array = []
	for b in w.benutzer:
		if b["lizenz"]:
			z.append([b["anzeige"], b["upn"]])
	var t2 := _tabelle(["Anzeigename", "Benutzername"], z, [300, 400])
	t2.custom_minimum_size = Vector2(0, 200)
	seite.add_child(t2)
	f.set_meta("liste", t2)
	if Game.fall and Game.fall.has_method("lizenzen_angesehen"):
		Game.fall.lizenzen_angesehen()


static func _postfaecher(os, f: FensterOSFenster, seite: VBoxContainer, w: KundenWolke, zeigen: Callable) -> void:
	seite.add_child(FensterKonsolen._label("Freigegebene Postfächer", 16))
	var z: Array = []
	for n in w.freigegeben:
		var p: Dictionary = w.freigegeben[n]
		z.append([n, p["adresse"], ", ".join(p["vollzugriff"].map(func(u): return u.get_slice("@", 0)))])
	var t := _tabelle(["Name", "E-Mail-Adresse", "Mitglieder (Vollzugriff)"], z, [170, 250, 280])
	seite.add_child(t)
	f.set_meta("liste", t)
	var k := FensterOSFenster.knopf("Mitglieder verwalten")
	k.pressed.connect(func():
		var it := t.get_selected()
		if it != null:
			mitglieder_dialog(os, it.get_text(0), zeigen))
	seite.add_child(FensterKonsolen._knopfleiste([k]))


# ---------------------------------------------------------------- Dialoge

static func lizenz_dialog(os, upn: String, fertig: Callable) -> FensterOSFenster:
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var b: Dictionary = w.finde(upn)
	var f := FensterAD._dialog(os, "Lizenzen und Apps – %s" % b["anzeige"], 480.0)
	f.id = "wolke_lizenz"
	var v := f.inhalt
	v.add_child(FensterKonsolen._label("Lizenzen (%d von %d verfügbar)" % [w.lizenzen_frei(), KundenWolke.LIZENZEN_GEKAUFT], 12, AKZENT))
	var cb := FensterAD._haken(v, KundenWolke.PRODUKT, b["lizenz"])
	if b["postfach"] == "Benutzer":
		v.add_child(FensterKonsolen._label("Hinweis: Wird die Lizenz entfernt, wird das Postfach nach 30 Tagen endgültig gelöscht. Postfächer ausgeschiedener Mitarbeiter vorher in ein freigegebenes Postfach umwandeln.", 12, FensterAD.TEXT, 440))
	var ok := FensterOSFenster.knopf("Änderungen speichern")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		var fehler := w.lizenz_setzen(upn, cb.button_pressed)
		if fehler != "":
			os.meldung("Wolke 365 Admin Center", fehler, "fehler")
			return
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"lizenz": cb, "ok": ok})
	FensterAD._zeigen(os, f)
	return f


static func umwandeln_dialog(os, upn: String, fertig: Callable) -> FensterOSFenster:
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var b: Dictionary = w.finde(upn)
	var f: FensterOSFenster = os.meldung("In freigegebenes Postfach umwandeln", "Postfach von %s in ein freigegebenes Postfach umwandeln?\n\nE-Mails, Kalender und Kontakte bleiben erhalten. Danach kann die Lizenz entfernt werden: Freigegebene Postfächer bis 50 GB brauchen keine. Zugriff bekommen die Mitglieder des Postfachs, die Anmeldung mit dem Konto selbst bleibt gesperrt." % b["anzeige"], "warnung")
	var leiste: HBoxContainer = f.inhalt.get_child(f.inhalt.get_child_count() - 1)
	var ja: Button = leiste.get_child(0)
	ja.text = "Umwandeln"
	ja.pressed.connect(func():
		var fehler := w.umwandeln(upn)
		if fehler != "":
			os.meldung("Wolke 365 Admin Center", fehler, "fehler")
		fertig.call())
	var nein := FensterOSFenster.knopf("Abbrechen")
	nein.pressed.connect(f.schliessen)
	leiste.add_child(nein)
	f.id = "wolke_umwandeln"
	f.reset_size()
	return f


static func mitglieder_dialog(os, postfach: String, fertig: Callable) -> FensterOSFenster:
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var p: Dictionary = w.freigegeben[postfach]
	var f := FensterAD._dialog(os, "Mitglieder – %s (%s)" % [postfach, p["adresse"]], 480.0)
	f.id = "wolke_mitglieder"
	var v := f.inhalt
	var info := FensterKonsolen._label("", 12, FensterAD.TEXT, 440)
	var laden := func():
		info.text = "Vollzugriff (lesen und verwalten): %s\nSenden als: %s" % [
			", ".join(p["vollzugriff"]) if not p["vollzugriff"].is_empty() else "–",
			", ".join(p["senden_als"]) if not p["senden_als"].is_empty() else "–"]
	laden.call()
	v.add_child(info)
	v.add_child(FensterKonsolen._label("Benutzer:", 12, AKZENT))
	var wahl := OptionButton.new()
	for b in w.benutzer:
		if b["aktiv"]:
			wahl.add_item(b["upn"])
	v.add_child(wahl)
	var voll := FensterAD._haken(v, "Vollzugriff", true)
	var senden := FensterAD._haken(v, "Senden als", false)
	var sp := FensterOSFenster.knopf("Speichern")
	sp.pressed.connect(func():
		w.zugriff_setzen(postfach, wahl.get_item_text(wahl.selected), voll.button_pressed, senden.button_pressed)
		laden.call())
	var ok := FensterOSFenster.knopf("Schließen")
	ok.pressed.connect(func():
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([sp, ok]))
	f.set_meta("felder", {"wahl": wahl, "voll": voll, "senden": senden, "speichern": sp, "info": info})
	FensterAD._zeigen(os, f)
	return f
