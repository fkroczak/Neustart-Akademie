class_name FensterGaeste
extends RefCounted
## Seite „Gäste“ im Wolke 365 Admin Center (4.38): Gastbenutzer mit Status und Ablauf, Gast einladen (Name,
## E-Mail, Ablauf), Ablauf ändern, Gruppenmitgliedschaft, Zugriff prüfen, entfernen. Daten: `KundenWolke.gaeste`
## (`KundenGaeste`). Keine Koordinaten.

const BREITE := 720


static func seite(os, f: FensterOSFenster, box: VBoxContainer, w: KundenWolke, zeigen: Callable) -> void:
	box.add_child(FensterKonsolen._label("Gäste", 16))
	var gs: KundenGaeste = w.gaeste
	if gs == null:
		box.add_child(FensterKonsolen._label("Keine Gastbenutzer.", 12))
		return
	box.add_child(FensterKonsolen._label("Gäste melden sich mit ihrem eigenen Konto an und brauchen keine Lizenz. Zugriff erhalten sie über Gruppen.", 12, FensterAD.TEXT, BREITE))
	var z: Array = []
	for g in gs.liste:
		z.append([g["name"], g["mail"], gs.status(g), KundenGaeste.ablauf_text(g["ablauf_tage"]), ", ".join(gs.gruppen_von(g["mail"]))])
	var t := FensterWolke._tabelle(["Name", "E-Mail", "Status", "Ablauf", "Gruppen"], z, [140, 190, 150, 70, 170])
	t.custom_minimum_size = Vector2(0, 100)
	box.add_child(t)
	var erg := FensterKonsolen._label("", 12, FensterWolke.AKZENT, BREITE)
	var mail := func() -> String:
		var it := t.get_selected()
		if it == null and gs.liste.size() == 1:
			return gs.liste[0]["mail"]
		return it.get_text(1) if it != null else ""
	var k_neu := FensterOSFenster.knopf("Gast einladen")
	k_neu.pressed.connect(func(): dialog(os, w, zeigen))
	var k_z := FensterOSFenster.knopf("Zugriff prüfen")
	k_z.pressed.connect(func():
		var m: String = mail.call()
		if m != "":
			erg.text = gs.zugriff(m))
	var k_x := FensterOSFenster.knopf("Entfernen")
	k_x.pressed.connect(func():
		var m: String = mail.call()
		if m != "":
			gs.entfernen(m)
			zeigen.call())
	box.add_child(FensterKonsolen._knopfleiste([k_neu, k_z, k_x]))
	# Gruppen und Ablauf
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.add_child(FensterKonsolen._label("Gruppe:", 12))
	var gw := OptionButton.new()
	for n in w.gruppen:
		gw.add_item(n)
	h.add_child(gw)
	var k_gz := FensterOSFenster.knopf("Hinzufügen")
	var k_ga := FensterOSFenster.knopf("Entfernen")
	k_gz.pressed.connect(func():
		var m: String = mail.call()
		if m != "" and gw.item_count > 0:
			gs.gruppe_setzen(m, gw.get_item_text(gw.selected), true)
			zeigen.call())
	k_ga.pressed.connect(func():
		var m: String = mail.call()
		if m != "" and gw.item_count > 0:
			gs.gruppe_setzen(m, gw.get_item_text(gw.selected), false)
			zeigen.call())
	h.add_child(k_gz)
	h.add_child(k_ga)
	h.add_child(FensterKonsolen._label("   Ablauf:", 12))
	var aw := _ablauf_wahl()
	if gs.liste.size() == 1:
		aw.select(maxi(0, KundenGaeste.ABLAEUFE.find(gs.liste[0]["ablauf_tage"])))
	h.add_child(aw)
	var k_a := FensterOSFenster.knopf("Ablauf setzen")
	k_a.pressed.connect(func():
		var m: String = mail.call()
		if m != "":
			gs.ablauf_setzen(m, KundenGaeste.ABLAEUFE[aw.selected])
			zeigen.call())
	h.add_child(k_a)
	box.add_child(h)
	box.add_child(erg)
	f.set_meta("liste", t)
	f.set_meta("felder", {"tabelle": t, "einladen": k_neu, "pruefen": k_z, "entfernen": k_x, "gruppe": gw,
		"gruppe_zu": k_gz, "gruppe_ab": k_ga, "ablauf": aw, "ablauf_setzen": k_a, "ergebnis": erg})


static func _ablauf_wahl() -> OptionButton:
	var aw := OptionButton.new()
	for a in KundenGaeste.ABLAEUFE:
		aw.add_item(KundenGaeste.ablauf_text(a))
	return aw


## Dialog „Gast einladen“.
static func dialog(os, w: KundenWolke, fertig: Callable) -> FensterOSFenster:
	var f := FensterAD._dialog(os, "Gast einladen", 520.0)
	f.id = "wolke_gast"
	var v := f.inhalt
	var name := FensterAD._feld(v, "Name:")
	var mail := FensterAD._feld(v, "E-Mail-Adresse:")
	v.add_child(FensterKonsolen._label("Zugriff läuft ab nach:", 12))
	var aw := _ablauf_wahl()
	v.add_child(aw)
	v.add_child(FensterKonsolen._label("Der Gast bekommt eine Einladungsmail und meldet sich mit seinem eigenen Konto an.", 12, FensterAD.TEXT, 480))
	var fehler := FensterKonsolen._label("", 12, Color(0.7, 0.1, 0.1), 480)
	var ok := FensterOSFenster.knopf("Einladen")
	ok.pressed.connect(func():
		var e := w.gaeste.einladen(mail.text, name.text, KundenGaeste.ABLAEUFE[aw.selected])
		if e != "":
			fehler.text = e
			return
		f.schliessen()
		fertig.call())
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	v.add_child(fehler)
	f.set_meta("felder", {"name": name, "mail": mail, "ablauf": aw, "ok": ok, "fehler": fehler})
	FensterAD._zeigen(os, f)
	return f
