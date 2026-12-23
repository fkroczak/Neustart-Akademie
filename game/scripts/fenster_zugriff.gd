class_name FensterZugriff
extends RefCounted
## Seite „Bedingter Zugriff“ im Wolke 365 Admin Center (4.30): Richtlinien mit Status (Nur Bericht, Ein, Aus) und
## Ausnahmen, Dialog „Neue Richtlinie“ bzw. „Bearbeiten“ (Zuweisung immer alle Benutzer und alle Cloud-Apps, Gewähren:
## MFA verlangen), Bericht der Auswirkungen im Modus „Nur Bericht“ und Was-wäre-wenn je Benutzer. Ohne Zusatzlizenz
## nur ein Hinweis. Daten: KundenWolke.ca. Fall-Hooks `ca_bericht_gelesen()`, `was_waere_wenn()`. Keine Koordinaten.


static func seite(os, f: FensterOSFenster, box: VBoxContainer, w: KundenWolke, zeigen: Callable) -> void:
	box.add_child(FensterKonsolen._label("Bedingter Zugriff", 16))
	if not w.ca_lizenz:
		box.add_child(FensterKonsolen._label("Für Richtlinien für bedingten Zugriff ist die Zusatzlizenz „Wolke ID P1“ erforderlich.\nOhne sie stehen nur die Sicherheitsstandards für den gesamten Mandanten zur Verfügung (ohne Ausnahmen).", 12, FensterAD.TEXT, 700))
		return
	box.add_child(FensterKonsolen._label("Richtlinien gelten bei der Anmeldung an allen Wolke-365-Apps. „Nur Bericht“ protokolliert die Wirkung, ohne sie zu erzwingen.", 12, FensterAD.TEXT, 700))
	var z: Array = []
	for r in w.ca:
		z.append([r["name"], r["status"], "Alle Benutzer", KundenWolke._kurz(r["ausnahmen"]), "MFA verlangen"])
	var t := FensterWolke._tabelle(["Richtlinie", "Status", "Benutzer", "Ausnahmen", "Gewähren"], z, [170, 100, 110, 190, 130])
	t.custom_minimum_size = Vector2(0, 110)
	for it in t.get_root().get_children():
		if it.get_text(1) == "Ein":
			it.set_custom_color(1, Color(0.1, 0.45, 0.15))
	box.add_child(t)
	f.set_meta("liste", t)
	var gewaehlt := func() -> String:
		var it := t.get_selected()
		if it == null and w.ca.size() == 1:
			return w.ca[0]["name"]
		return it.get_text(0) if it != null else ""
	var erg := FensterKonsolen._label("", 12, FensterAD.TEXT, 700)
	var k_neu := FensterOSFenster.knopf("Neue Richtlinie")
	k_neu.pressed.connect(func(): dialog(os, "", zeigen))
	var k_b := FensterOSFenster.knopf("Bearbeiten")
	k_b.pressed.connect(func():
		var n: String = gewaehlt.call()
		if n != "":
			dialog(os, n, zeigen))
	var k_l := FensterOSFenster.knopf("Löschen")
	k_l.pressed.connect(func():
		var n: String = gewaehlt.call()
		if n != "":
			w.ca_loeschen(n)
			zeigen.call())
	var k_r := FensterOSFenster.knopf("Bericht (Nur Bericht)")
	k_r.pressed.connect(func():
		var n: String = gewaehlt.call()
		if n == "":
			return
		var zeilen: Array = []
		for e in w.ca_bericht(n):
			zeilen.append("%s: %s" % [str(e[0]).get_slice("@", 0), e[1]])
		Game.add_time(Peripherie.eingabe_zeit(40))
		erg.text = "Auswirkungen „%s“ (Anmeldungen der letzten 24 Stunden):\n%s" % [n, "\n".join(zeilen)]
		if Game.fall and Game.fall.has_method("ca_bericht_gelesen"):
			Game.fall.ca_bericht_gelesen(n, w.ca_finde(n)["status"]))
	box.add_child(FensterKonsolen._knopfleiste([k_neu, k_b, k_l, k_r]))
	# Was-wäre-wenn
	var h := HBoxContainer.new()
	h.add_child(FensterKonsolen._label("Was-wäre-wenn – Benutzer:", 12, FensterWolke.AKZENT))
	var wahl := OptionButton.new()
	for b in w.benutzer:
		if b["aktiv"]:
			wahl.add_item(b["upn"])
	h.add_child(wahl)
	var k_w := FensterOSFenster.knopf("Auswerten")
	k_w.pressed.connect(func():
		var u := wahl.get_item_text(wahl.selected)
		var e := w.ca_wirkung(u)
		Game.add_time(Peripherie.eingabe_zeit(20))
		erg.text = "Was-wäre-wenn für %s (Browser, alle Cloud-Apps):\n%s" % [u, e]
		if Game.fall and Game.fall.has_method("was_waere_wenn"):
			Game.fall.was_waere_wenn(u, e))
	h.add_child(k_w)
	box.add_child(h)
	box.add_child(erg)
	f.set_meta("zugriff", {"wahl": wahl, "auswerten": k_w, "bericht": k_r, "ergebnis": erg, "neu": k_neu, "bearbeiten": k_b})


## Neue Richtlinie (name == "") oder bearbeiten. Felder für Tests unter Meta „felder“.
static func dialog(os, name: String, fertig: Callable) -> FensterOSFenster:
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var neu := name == ""
	var r: Dictionary = {} if neu else w.ca_finde(name)
	var f := FensterAD._dialog(os, "Neue Richtlinie" if neu else "Richtlinie – %s" % name, 520.0)
	f.id = "wolke_ca"
	var v := f.inhalt
	var felder := {}
	if neu:
		felder["name"] = FensterAD._feld(v, "Name")
	v.add_child(FensterKonsolen._label("Benutzer: Alle Benutzer · Zielressourcen: Alle Cloud-Apps · Gewähren: Mehrstufige Authentifizierung erforderlich", 12, FensterAD.TEXT, 480))
	v.add_child(FensterKonsolen._label("Ausnahmen:", 12, FensterWolke.AKZENT))
	var haken := {}
	for b in w.benutzer:
		var u: String = b["upn"]
		haken[u] = FensterAD._haken(v, "%s (%s)" % [b["anzeige"], u], (not neu) and u in r["ausnahmen"])
	felder["ausnahmen"] = haken
	v.add_child(FensterKonsolen._label("Richtlinie aktivieren:", 12, FensterWolke.AKZENT))
	var st := OptionButton.new()
	for s in KundenWolke.CA_STATUS:
		st.add_item(s)
	st.select(0 if neu else KundenWolke.CA_STATUS.find(r["status"]))
	v.add_child(st)
	felder["status"] = st
	var ok := FensterOSFenster.knopf("Erstellen" if neu else "Speichern")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		var aus: Array = []
		for u in haken:
			if (haken[u] as CheckBox).button_pressed:
				aus.append(u)
		var status: String = KundenWolke.CA_STATUS[st.selected]
		if neu:
			var fehler := w.ca_anlegen((felder["name"] as LineEdit).text, aus, status)
			if fehler != "":
				os.meldung("Wolke 365 Admin Center", fehler, "fehler")
				return
		else:
			w.ca_aendern(name, aus, status)
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	felder["ok"] = ok
	f.set_meta("felder", felder)
	FensterAD._zeigen(os, f)
	return f
