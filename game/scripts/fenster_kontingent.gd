class_name FensterKontingent
extends RefCounted
## Konsole „Ressourcen-Manager für Dateiserver (SRV-DC01)“ am Admin-PC (Win+R `fsrm.msc /computer=SRV-DC01`,
## Auftrag 4.34): Kontingente mit Belegung und Status, „Kontingent bearbeiten“ (Grenzwert, hart/weich, Warnstufe),
## „Kontingent löschen“, Speicherbericht (größte Ordner, doppelte Dateien) und Ereignisse SRMSVC. Daten:
## Kundendomaene.aktiv.kontingent. Keine Koordinaten; Fenster im SubViewport.


static func oeffnen(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Ressourcen-Manager für Dateiserver (SRV-DC01)", "verwaltung")
	f.id = "srvfsrm"
	f.custom_minimum_size = Vector2(960, 470)
	var k: KundenKontingent = Kundendomaene.aktiv.kontingent
	var box := VBoxContainer.new()
	f.inhalt.add_child(box)
	var zustand := {}
	var zeigen := func():
		var neu: Callable = zustand["zeigen"]
		for c in box.get_children():
			box.remove_child(c)
			c.queue_free()
		_seite(os, f, box, k, neu)
	zustand["zeigen"] = zeigen
	zeigen.call()
	f.set_meta("zeigen", zeigen)
	Game.add_time(20)
	if Game.fall:
		Game.fall.log_event("fsrm.msc auf SRV-DC01 geöffnet")
		if Game.fall.has_method("fsrm_geoeffnet"):
			Game.fall.fsrm_geoeffnet()
	return f


static func _seite(os, f: FensterOSFenster, box: VBoxContainer, k: KundenKontingent, zeigen: Callable) -> void:
	box.add_child(FensterKonsolen._label("Kontingentverwaltung › Kontingente", 14, FensterWolke.AKZENT))
	var zeilen: Array = []
	if k.aktiv:
		zeilen.append([KundenKontingent.PFAD, "%s GB (%s)" % [("%.1f" % k.limit_gb).replace(".", ","), k.typ], "%d %%" % k.prozent(), ("%.1f GB" % k.belegt()).replace(".", ","), k.status()])
	var alt := FensterKonsolen.tabellen_breite
	FensterKonsolen.tabellen_breite = 920.0
	var t := FensterKonsolen._tabelle(["Kontingentpfad", "Grenzwert", "Belegt %", "Belegt", "Status"], zeilen, [330, 150, 90, 100, 230])
	FensterKonsolen.tabellen_breite = alt
	t.custom_minimum_size = Vector2(0, 70)
	for it in t.get_root().get_children():
		if it.get_text(4) != "OK":
			it.set_custom_color(4, Color(0.75, 0.2, 0.1))
	box.add_child(t)
	var erg := FensterKonsolen._label("", 12, FensterAD.TEXT, 920)
	var k_b := FensterOSFenster.knopf("Kontingent bearbeiten …")
	k_b.pressed.connect(func():
		if k.aktiv:
			dialog(os, k, zeigen))
	var k_l := FensterOSFenster.knopf("Kontingent löschen")
	k_l.pressed.connect(func():
		if k.aktiv:
			k.loeschen()
			zeigen.call())
	var k_r := FensterOSFenster.knopf("Speicherbericht jetzt erstellen")
	k_r.pressed.connect(func():
		Game.add_time(45)
		erg.text = k.bericht())
	var k_e := FensterOSFenster.knopf("Ereignisse (SRMSVC)")
	k_e.pressed.connect(func():
		var s := "Anwendungsprotokoll SRV-DC01, Quelle SRMSVC:\n"
		for e in k.ereignisse:
			s += "  %s  ID %d  %s\n" % [e[0], e[1], e[2]]
		erg.text = s
		if Game.fall and Game.fall.has_method("fsrm_ereignisse"):
			Game.fall.fsrm_ereignisse())
	box.add_child(FensterKonsolen._knopfleiste([k_b, k_l, k_r, k_e]))
	box.add_child(FensterKonsolen._label("Volume D: auf SRV-DC01: %.0f GB frei. Ein hartes Kontingent lehnt Schreibvorgänge über dem Grenzwert ab, ein weiches meldet nur." % KundenKontingent.VOLUME_FREI_GB, 12, FensterAD.TEXT, 920))
	box.add_child(erg)
	f.set_meta("felder", {"bearbeiten": k_b, "loeschen": k_l, "bericht": k_r, "ereignisse": k_e, "ergebnis": erg})


static func dialog(os, k: KundenKontingent, fertig: Callable) -> FensterOSFenster:
	var f := FensterAD._dialog(os, "Kontingenteigenschaften von %s" % KundenKontingent.PFAD, 520.0)
	f.id = "fsrm_kontingent"
	var v := f.inhalt
	var limit := FensterAD._feld(v, "Grenzwert (GB):")
	limit.text = str(k.limit_gb)
	v.add_child(FensterKonsolen._label("Typ:", 12))
	var typ := OptionButton.new()
	for x in KundenKontingent.TYPEN:
		typ.add_item(x + ("es Kontingent: Überschreiten des Grenzwerts nicht zulassen" if x == "Hart" else "es Kontingent: Überschreiten zulassen (nur Überwachung)"))
	typ.select(KundenKontingent.TYPEN.find(k.typ))
	v.add_child(typ)
	var warn := FensterAD._feld(v, "Benachrichtigung an Administrator ab (%):")
	warn.text = str(k.warnung)
	var ok := FensterOSFenster.knopf("OK")
	ok.pressed.connect(func():
		k.aendern(float(limit.text.replace(",", ".")), KundenKontingent.TYPEN[typ.selected], int(warn.text))
		f.schliessen()
		fertig.call())
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"limit": limit, "typ": typ, "warnung": warn, "ok": ok})
	FensterAD._zeigen(os, f)
	return f
