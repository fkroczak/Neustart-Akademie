class_name FensterRegedit
extends RefCounted
## Registrierungs-Editor von Fenster OS (`regedit`, 4.31), auf den Schlüssel ProfileList beschränkt: Unterschlüssel je
## Profil-SID links, Werte (ProfileImagePath, State, RefCount) rechts; Schlüssel umbenennen, löschen (mit Rückfrage),
## Wert ändern, Schlüssel exportieren. Daten aus `Game.fall.profilliste()`, sonst eine unauffällige Liste für den
## angemeldeten Benutzer. Felder für Tests unter Meta „felder“. Keine Koordinaten; Fenster im SubViewport.

const SID_STANDARD := "S-1-5-21-2087340615-1630982245-3817105472-1104"


static func daten(os) -> ProfilListe:
	if Game.fall and Game.fall.has_method("profilliste"):
		var p = Game.fall.profilliste()
		if p != null:
			return p
	var name := "benutzer"
	if os.pc != null and os.pc.get("os_benutzer") != null:
		name = str(os.pc.os_benutzer)
	return ProfilListe.neu(name, SID_STANDARD)


static func oeffnen(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Registrierungs-Editor", "verwaltung")
	f.custom_minimum_size = Vector2(1120, 440)
	var p := daten(os)
	f.inhalt.add_child(FensterKonsolen._label("Computer\\" + ProfilListe.PFAD, 12, FensterWolke.AKZENT, 1080))
	var h := HBoxContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_theme_constant_override("separation", 10)
	f.inhalt.add_child(h)
	var links := FensterKonsolen._tabelle(["Schlüssel"], [], [420])
	links.custom_minimum_size = Vector2(420, 300)
	links.size_flags_horizontal = Control.SIZE_FILL
	h.add_child(links)
	var rechts := FensterKonsolen._tabelle(["Name", "Typ", "Daten"], [], [140, 130, 260])
	rechts.custom_minimum_size = Vector2(560, 300)
	h.add_child(rechts)
	var zustand := {"gewaehlt": ""}
	var werte_zeigen := func():
		rechts.clear()
		var r := rechts.create_item()
		var s = p.finde(zustand["gewaehlt"])
		if s == null:
			return
		var w: Dictionary = s["werte"]
		for n in ["ProfileImagePath", "State", "RefCount"]:
			var it := rechts.create_item(r)
			it.set_text(0, n)
			it.set_text(1, "REG_DWORD" if w[n] is int else "REG_EXPAND_SZ")
			it.set_text(2, ProfilListe.wert_text(w[n]))
			it.set_metadata(0, n)
	var liste_zeigen := func():
		links.clear()
		var r := links.create_item()
		for s in p.schluessel:
			var it := links.create_item(r)
			it.set_text(0, s["name"])
			it.set_metadata(0, s["name"])
			if s["name"] == zustand["gewaehlt"]:
				it.select(0)
		werte_zeigen.call()
	links.item_selected.connect(func():
		var it := links.get_selected()
		zustand["gewaehlt"] = str(it.get_metadata(0)) if it != null else ""
		werte_zeigen.call())
	var waehlen := func(name: String):
		zustand["gewaehlt"] = name
		liste_zeigen.call()
	var k_u := FensterOSFenster.knopf("Umbenennen")
	k_u.pressed.connect(func():
		var alt: String = zustand["gewaehlt"]
		if alt == "":
			return
		var d := FensterAD._dialog(os, "Schlüssel umbenennen", 460.0)
		d.id = "regedit_umbenennen"
		var e := FensterAD._feld(d.inhalt, "Neuer Name")
		e.text = alt
		var ok := FensterOSFenster.knopf("OK")
		ok.pressed.connect(func():
			var fehler := p.umbenennen(alt, e.text)
			if fehler != "":
				os.meldung("Fehler beim Umbenennen", fehler, "fehler")
				return
			d.schliessen()
			waehlen.call(e.text.strip_edges()))
		d.inhalt.add_child(FensterKonsolen._knopfleiste([ok]))
		d.set_meta("felder", {"name": e, "ok": ok})
		FensterAD._zeigen(os, d))
	var k_l := FensterOSFenster.knopf("Löschen")
	k_l.pressed.connect(func():
		var name: String = zustand["gewaehlt"]
		if name == "":
			return
		var d := FensterAD._dialog(os, "Löschen des Schlüssels bestätigen", 460.0)
		d.id = "regedit_loeschen"
		d.inhalt.add_child(FensterKonsolen._label("Soll dieser Schlüssel mit allen Unterschlüsseln endgültig gelöscht werden?\n%s" % name, 12, FensterAD.TEXT, 420))
		var ja := FensterOSFenster.knopf("Ja")
		ja.pressed.connect(func():
			p.loeschen(name)
			d.schliessen()
			waehlen.call(""))
		var nein := FensterOSFenster.knopf("Nein")
		nein.pressed.connect(d.schliessen)
		d.inhalt.add_child(FensterKonsolen._knopfleiste([ja, nein]))
		d.set_meta("felder", {"ja": ja})
		FensterAD._zeigen(os, d))
	var k_w := FensterOSFenster.knopf("Wert ändern")
	k_w.pressed.connect(func():
		var name: String = zustand["gewaehlt"]
		var it := rechts.get_selected()
		var s = p.finde(name)
		if s == null or it == null:
			return
		var wert: String = it.get_metadata(0)
		var d := FensterAD._dialog(os, "Wert bearbeiten – %s" % wert, 460.0)
		d.id = "regedit_wert"
		var alt = s["werte"][wert]
		var e := FensterAD._feld(d.inhalt, "Wert (dezimal)" if alt is int else "Wert")
		e.text = str(alt)
		var ok := FensterOSFenster.knopf("OK")
		ok.pressed.connect(func():
			var neu: Variant = int(e.text) if alt is int else e.text.strip_edges()
			p.wert_setzen(name, wert, neu)
			d.schliessen()
			werte_zeigen.call())
		d.inhalt.add_child(FensterKonsolen._knopfleiste([ok]))
		d.set_meta("felder", {"wert": e, "ok": ok})
		FensterAD._zeigen(os, d))
	var k_e := FensterOSFenster.knopf("Exportieren")
	k_e.pressed.connect(func():
		p.exportieren()
		os.meldung("Registrierung exportieren", "ProfileList wurde gespeichert unter C:\\Users\\Public\\ProfileList.reg.\nMit einem Doppelklick auf die Datei lässt sich der Stand wiederherstellen.", "info"))
	f.inhalt.add_child(FensterKonsolen._knopfleiste([k_u, k_l, k_w, k_e]))
	f.set_meta("felder", {"schluessel": links, "werte": rechts, "waehlen": waehlen, "umbenennen": k_u, "loeschen": k_l, "aendern": k_w, "exportieren": k_e})
	liste_zeigen.call()
	Game.add_time(5)
	return f
