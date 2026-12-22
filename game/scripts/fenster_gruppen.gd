class_name FensterGruppen
extends RefCounted
## Seite „Teams und Gruppen“ im Wolke 365 Admin Center (4.14): Gruppenliste, Gruppe hinzufügen (Typ, Name, Alias,
## Mitglieder, „Personen außerhalb der Organisation dürfen E-Mails an diese Gruppe senden“), Gruppe bearbeiten,
## Testmail von extern an eine beliebige Adresse. Aufbau wie im Admin Center echter Office-Cloud-Dienste.
## Daten: KundenWolke.gruppen. Keine Koordinaten; Fenster im SubViewport.

const TYP_INFO := {
	"Wolke-365-Gruppe": "Gemeinsames Gruppenpostfach, Kalender und Dateiablage. Mails landen im Gruppenpostfach, nicht im Posteingang der Mitglieder.",
	"Verteilerliste": "Eine Adresse, die Mails an alle Mitglieder verteilt. Jedes Mitglied bekommt die Mail in den eigenen Posteingang. Keine Lizenz nötig.",
	"E-Mail-aktivierte Sicherheitsgruppe": "Verteilt Mails wie eine Verteilerliste und vergibt zusätzlich Berechtigungen (z. B. auf Ordner).",
	"Sicherheitsgruppe": "Nur für Berechtigungen. Keine E-Mail-Adresse.",
}


static func seite(os, f: FensterOSFenster, seite_box: VBoxContainer, w: KundenWolke, zeigen: Callable) -> void:
	seite_box.add_child(FensterKonsolen._label("Teams und Gruppen", 16))
	var z: Array = []
	for n in w.gruppen:
		var g: Dictionary = w.gruppen[n]
		z.append([n, g["typ"], g["adresse"] if g["adresse"] != "" else "–", KundenWolke._kurz(g["mitglieder"]), "ja" if g["extern"] else "nein"])
	var t := FensterWolke._tabelle(["Name", "Typ", "E-Mail-Adresse", "Mitglieder", "Extern"], z, [140, 150, 180, 170, 60])
	t.custom_minimum_size = Vector2(0, 220)
	seite_box.add_child(t)
	f.set_meta("liste", t)
	var k_neu := FensterOSFenster.knopf("Gruppe hinzufügen")
	k_neu.pressed.connect(func(): dialog(os, "", zeigen))
	var k_b := FensterOSFenster.knopf("Gruppe bearbeiten")
	k_b.pressed.connect(func():
		var it := t.get_selected()
		if it != null:
			dialog(os, it.get_text(0), zeigen))
	var k_l := FensterOSFenster.knopf("Gruppe löschen")
	k_l.pressed.connect(func():
		var it := t.get_selected()
		if it != null:
			w.gruppe_loeschen(it.get_text(0))
			zeigen.call())
	seite_box.add_child(FensterKonsolen._knopfleiste([k_neu, k_b, k_l]))
	seite_box.add_child(FensterKonsolen._label("Nachrichtenablauf testen: Mail eines externen Absenders (mandant@beispielpost.de)", 13, FensterWolke.AKZENT))
	var zeile := HBoxContainer.new()
	var an := FensterAD._feld(zeile, "An:")
	an.custom_minimum_size = Vector2(320, 28)
	var k_t := FensterOSFenster.knopf("Testmail senden")
	zeile.add_child(k_t)
	seite_box.add_child(zeile)
	var erg := FensterKonsolen._label("", 12, FensterAD.TEXT, 700)
	seite_box.add_child(erg)
	k_t.pressed.connect(func():
		erg.text = w.testmail_extern(an.text)
		erg.add_theme_color_override("font_color", Color(0.75, 0.15, 0.1) if erg.text.begins_with("Unzustellbar") or "niemanden" in erg.text or "erscheint sie nicht" in erg.text else Color(0.1, 0.45, 0.15)))
	f.set_meta("testmail", {"an": an, "senden": k_t, "ergebnis": erg})


## Gruppe anlegen (name == "") oder bearbeiten. Felder für Tests unter Meta „felder“.
static func dialog(os, name: String, fertig: Callable) -> FensterOSFenster:
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var neu := name == ""
	var g: Dictionary = {} if neu else w.gruppen[name]
	var f := FensterAD._dialog(os, "Gruppe hinzufügen" if neu else "Gruppe bearbeiten – %s" % name, 560.0)
	f.id = "wolke_gruppe"
	var v := f.inhalt
	var felder := {}
	var typ := OptionButton.new()
	for t in KundenWolke.GRUPPENTYPEN:
		typ.add_item(t)
	var info := FensterKonsolen._label("", 12, FensterAD.TEXT, 520)
	var alias: LineEdit = null
	if neu:
		v.add_child(FensterKonsolen._label("Gruppentyp", 12))
		v.add_child(typ)
		v.add_child(info)
		var n_e := FensterAD._feld(v, "Name")
		alias = FensterAD._feld(v, "E-Mail-Adresse (Alias) @%s" % KundenWolke.MANDANT)
		felder["name"] = n_e
		felder["alias"] = alias
	else:
		v.add_child(FensterKonsolen._label("%s · %s" % [g["typ"], g["adresse"] if g["adresse"] != "" else "keine E-Mail-Adresse"], 12, FensterWolke.AKZENT, 520))
	var typ_zeigen := func(i: int):
		var tn: String = KundenWolke.GRUPPENTYPEN[i]
		info.text = TYP_INFO[tn]
		if alias:
			alias.editable = tn != "Sicherheitsgruppe"
	typ.item_selected.connect(typ_zeigen)
	typ.select(0)
	typ_zeigen.call(0)
	v.add_child(FensterKonsolen._label("Mitglieder", 12, FensterWolke.AKZENT))
	var haken := {}
	for b in w.benutzer:
		if b["aktiv"] and b["postfach"] == "Benutzer":
			haken[b["upn"]] = FensterAD._haken(v, "%s (%s)" % [b["anzeige"], b["upn"]], (not neu) and b["upn"] in g["mitglieder"])
	var extern := FensterAD._haken(v, "Personen außerhalb der Organisation dürfen E-Mails an diese Gruppe senden", (not neu) and g["extern"])
	v.add_child(FensterKonsolen._label("Standard: aus. Ohne diese Einstellung weist die Gruppe Mails von Mandanten und anderen Externen ab.", 11, FensterAD.TEXT, 520))
	var ok := FensterOSFenster.knopf("Gruppe erstellen" if neu else "Speichern")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		var m: Array = []
		for u in haken:
			if (haken[u] as CheckBox).button_pressed:
				m.append(u)
		if neu:
			var fehler := w.gruppe_anlegen((felder["name"] as LineEdit).text, KundenWolke.GRUPPENTYPEN[typ.selected], alias.text, m, extern.button_pressed)
			if fehler != "":
				os.meldung("Wolke 365 Admin Center", fehler, "fehler")
				return
		else:
			w.gruppe_aendern(name, m, extern.button_pressed)
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	felder.merge({"typ": typ, "mitglieder": haken, "extern": extern, "ok": ok})
	f.set_meta("felder", felder)
	FensterAD._zeigen(os, f)
	return f
