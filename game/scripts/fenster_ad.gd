class_name FensterAD
extends RefCounted
## Verwaltungstools für die Kundendomäne (Kapitel 4) auf dem Admin-PC, wie die Remoteserver-Verwaltungstools
## unter Windows: „Verzeichnis – Benutzer und Computer“ (dsa.msc) mit Organisationseinheiten, Benutzerliste
## und den Dialogen „Neues Objekt – Benutzer“, „Kennwort zurücksetzen“, „Mitglied von“, Aktivieren/Deaktivieren
## und Verschieben. Ohne Netzwerk (VPN über das Systemhaus-Netz) ist die Domäne nicht erreichbar.
## Daten: Kundendomaene.aktiv. Keine Koordinaten; Fenster im SubViewport von Fenster OS.

const TEXT := Color(0.1, 0.1, 0.12)
const AKZENT := Color(0.0, 0.37, 0.72)


static func verfuegbar() -> bool:
	return Kundendomaene.aktiv != null


static func erreichbar(os) -> bool:
	return os.pc != null and FensterCmd.ip_daten(os.pc).get("art", "") == "dhcp"


static func _feld(v: Control, titel: String, geheim := false) -> LineEdit:
	v.add_child(FensterKonsolen._label(titel, 12))
	var e := LineEdit.new()
	e.secret = geheim
	e.custom_minimum_size = Vector2(300, 28)
	e.add_theme_color_override("font_color", TEXT)
	e.add_theme_color_override("caret_color", TEXT)
	var st := FensterOSFenster.stil(Color(1, 1, 1), 3)
	st.border_color = Color(0.6, 0.62, 0.66)
	st.set_border_width_all(1)
	st.content_margin_left = 6
	e.add_theme_stylebox_override("normal", st)
	e.add_theme_stylebox_override("focus", st)
	v.add_child(e)
	return e


static func _haken(v: Control, t: String, an: bool) -> CheckBox:
	var cb := CheckBox.new()
	cb.text = t
	cb.button_pressed = an
	cb.add_theme_font_size_override("font_size", 13)
	for k in ["font_color", "font_pressed_color", "font_hover_color", "font_hover_pressed_color", "font_focus_color"]:
		cb.add_theme_color_override(k, TEXT)
	v.add_child(cb)
	return cb


static func _dialog(os, titel: String, breite := 420.0) -> FensterOSFenster:
	var f := FensterOSFenster.new(titel, "verwaltung")
	f.custom_minimum_size = Vector2(breite, 0)
	os._fenster_ebene.add_child(f)
	return f


static func _zeigen(os, f: FensterOSFenster) -> void:
	f.reset_size()
	f.position = ((Vector2(FensterOS.BREITE, FensterOS.HOEHE - FensterOS.LEISTE) - f.size) / 2).round()


# ---------------------------------------------------------------- Hauptfenster

static func oeffnen(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Verzeichnis – Benutzer und Computer", "verwaltung")
	f.custom_minimum_size = Vector2(900, 480)
	var d: Kundendomaene = Kundendomaene.aktiv
	if not erreichbar(os):
		f.inhalt.add_child(FensterKonsolen._label("Die Domäne %s konnte nicht kontaktiert werden.\n\nDer Domänencontroller %s (%s) antwortet nicht. Netzwerkverbindung des Admin-PCs prüfen (VPN läuft über das Systemhaus-Netz)." % [Kundendomaene.DOMAENE, Kundendomaene.DC, Kundendomaene.DC_IP], 13, TEXT, 820))
		if Game.fall:
			Game.fall.log_event("dsa.msc: Domäne nicht erreichbar (kein Netzwerk)")
		return f
	var h := HSplitContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	f.inhalt.add_child(h)
	var baum := Tree.new()
	baum.custom_minimum_size = Vector2(220, 380)
	FensterKonsolen._hell(baum)
	h.add_child(baum)
	var wurzel := baum.create_item()
	wurzel.set_text(0, Kundendomaene.DOMAENE)
	for ou in Kundendomaene.OUS:
		var it := baum.create_item(wurzel)
		it.set_text(0, ou)
		it.set_metadata(0, ou)
	var rechts := VBoxContainer.new()
	rechts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rechts.custom_minimum_size.x = 640
	h.add_child(rechts)
	var kopf := FensterKonsolen._label("", 13, AKZENT)
	rechts.add_child(kopf)
	var alt := FensterKonsolen.tabellen_breite
	FensterKonsolen.tabellen_breite = 630.0
	var liste := FensterKonsolen._tabelle(["Name", "Anmeldename", "Status", "Beschreibung"], [], [170, 130, 90, 220])
	FensterKonsolen.tabellen_breite = alt
	rechts.add_child(liste)
	var ou_wahl := {"ou": Kundendomaene.OU_MA}
	var neu_laden := func():
		liste.clear()
		var w := liste.create_item()
		kopf.text = "%s › %s" % [Kundendomaene.DOMAENE, ou_wahl["ou"]]
		for b in d.in_ou(ou_wahl["ou"]):
			var it := liste.create_item(w)
			it.set_text(0, b["anzeige"])
			it.set_text(1, b["sam"])
			it.set_text(2, Kundendomaene.status(b))
			it.set_text(3, b["beschreibung"])
			it.set_metadata(0, b["sam"])
			if Kundendomaene.status(b) != "Aktiv":
				it.set_custom_color(2, Color(0.7, 0.3, 0.0))
		if ou_wahl["ou"] == "Users":
			# Im Container „Users“ liegen wie im Original auch die Gruppen
			for g in d.gruppen:
				var it := liste.create_item(w)
				it.set_text(0, g)
				it.set_text(2, "Gruppe")
				it.set_text(3, d.gruppen[g])
				it.set_metadata(0, "gruppe:" + g)
	f.set_meta("liste", liste)
	f.set_meta("neu_laden", neu_laden)
	f.set_meta("ou", ou_wahl)
	baum.item_selected.connect(func():
		var m = baum.get_selected().get_metadata(0)
		if m != null:
			ou_wahl["ou"] = str(m)
			neu_laden.call())
	neu_laden.call()
	var gewaehlt := func() -> String:
		var it := liste.get_selected()
		var m: String = str(it.get_metadata(0)) if it != null else ""
		return "" if m.begins_with("gruppe:") else m
	var k_neu := FensterOSFenster.knopf("Neuer Benutzer")
	k_neu.pressed.connect(func(): neuer_benutzer(os, ou_wahl["ou"], neu_laden))
	var k_kw := FensterOSFenster.knopf("Kennwort zurücksetzen")
	k_kw.pressed.connect(func():
		var s: String = gewaehlt.call()
		if s != "":
			kennwort_dialog(os, s, neu_laden))
	var k_gr := FensterOSFenster.knopf("Mitglied von")
	k_gr.pressed.connect(func():
		var s: String = gewaehlt.call()
		if s != "":
			gruppen_dialog(os, s))
	var k_akt := FensterOSFenster.knopf("Aktivieren/Deaktivieren")
	k_akt.pressed.connect(func():
		var s: String = gewaehlt.call()
		if s != "":
			var b = d.finde(s)
			d.aktivieren(s, not b["aktiviert"])
			neu_laden.call())
	var k_ver := FensterOSFenster.knopf("Verschieben")
	k_ver.pressed.connect(func():
		var s: String = gewaehlt.call()
		if s != "":
			verschieben_dialog(os, s, neu_laden))
	var k_eig := FensterOSFenster.knopf("Eigenschaften")
	k_eig.pressed.connect(func():
		var s: String = gewaehlt.call()
		if s != "":
			eigenschaften(os, s))
	var k_grp := FensterOSFenster.knopf("Neue Gruppe")
	k_grp.pressed.connect(func(): neue_gruppe(os))
	var k_mit := FensterOSFenster.knopf("Mitglieder")
	k_mit.pressed.connect(func():
		var it := liste.get_selected()
		var m: String = str(it.get_metadata(0)) if it != null else ""
		if m.begins_with("gruppe:"):
			mitglieder_dialog(os, m.substr(7), neu_laden)
		else:
			os.meldung("Verzeichnis – Benutzer und Computer", "Bitte eine Gruppe auswählen (Container „Users“).", "info"))
	var k_del := FensterOSFenster.knopf("Löschen")
	k_del.pressed.connect(func():
		var s: String = gewaehlt.call()
		if s != "":
			loeschen_dialog(os, s, neu_laden))
	# Zwei Zeilen, damit das Fenster auf den Bildschirm passt (1280 px)
	rechts.add_child(FensterKonsolen._knopfleiste([k_neu, k_grp, k_kw, k_gr, k_mit]))
	rechts.add_child(FensterKonsolen._knopfleiste([k_akt, k_ver, k_eig, k_del]))
	if Game.fall and Game.fall.has_method("ad_geoeffnet"):
		Game.fall.ad_geoeffnet()
	return f


# ---------------------------------------------------------------- Dialoge

static func neuer_benutzer(os, ou: String, fertig: Callable) -> FensterOSFenster:
	var f := _dialog(os, "Neues Objekt – Benutzer")
	f.id = "ad_neu"
	var v := f.inhalt
	v.add_child(FensterKonsolen._label("Erstellen in: %s/%s" % [Kundendomaene.DOMAENE, ou], 12, AKZENT))
	var vn := _feld(v, "Vorname:")
	var nn := _feld(v, "Nachname:")
	var sam := _feld(v, "Benutzeranmeldename (@%s):" % Kundendomaene.DOMAENE)
	var kw := _feld(v, "Kennwort:", true)
	var kw2 := _feld(v, "Kennwort bestätigen:", true)
	var aendern := _haken(v, "Benutzer muss Kennwort bei der nächsten Anmeldung ändern", true)
	var ok := FensterOSFenster.knopf("Fertig stellen")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		if kw.text != kw2.text:
			os.meldung("Verzeichnisdienst", "Die Kennwörter stimmen nicht überein.", "fehler")
			return
		var fehler: String = Kundendomaene.aktiv.anlegen(vn.text, nn.text, sam.text, ou, kw.text, aendern.button_pressed)
		if fehler != "":
			os.meldung("Verzeichnisdienst", fehler, "fehler")
			return
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"vorname": vn, "nachname": nn, "sam": sam, "kw": kw, "kw2": kw2, "aendern": aendern, "ok": ok})
	_zeigen(os, f)
	vn.grab_focus()
	return f


static func neue_gruppe(os) -> FensterOSFenster:
	var f := _dialog(os, "Neues Objekt – Gruppe")
	f.id = "ad_gruppe_neu"
	var v := f.inhalt
	v.add_child(FensterKonsolen._label("Erstellen in: %s/%s" % [Kundendomaene.DOMAENE, Kundendomaene.OU_MA], 12, AKZENT))
	var name := _feld(v, "Gruppenname:")
	var bes := _feld(v, "Beschreibung:")
	v.add_child(FensterKonsolen._label("Gruppenbereich: Global · Gruppentyp: Sicherheit", 12))
	var ok := FensterOSFenster.knopf("OK")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		var fehler: String = Kundendomaene.aktiv.gruppe_anlegen(name.text, bes.text)
		if fehler != "":
			os.meldung("Verzeichnisdienst", fehler, "fehler")
			return
		f.schliessen())
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"name": name, "beschreibung": bes, "ok": ok})
	_zeigen(os, f)
	name.grab_focus()
	return f


static func kennwort_dialog(os, sam: String, fertig: Callable) -> FensterOSFenster:
	var d: Kundendomaene = Kundendomaene.aktiv
	var b: Dictionary = d.finde(sam)
	var f := _dialog(os, "Kennwort zurücksetzen")
	f.id = "ad_kennwort"
	var v := f.inhalt
	v.add_child(FensterKonsolen._label("Benutzer: %s (%s)" % [b["anzeige"], sam], 12, AKZENT))
	var kw := _feld(v, "Neues Kennwort:", true)
	var kw2 := _feld(v, "Kennwort bestätigen:", true)
	var aendern := _haken(v, "Benutzer muss Kennwort bei der nächsten Anmeldung ändern", true)
	v.add_child(FensterKonsolen._label("Kontosperrstatus auf diesem Domänencontroller: %s" % ("Gesperrt" if b["gesperrt"] else "Nicht gesperrt"), 12))
	var entsperren := _haken(v, "Kontosperre aufheben", false)
	entsperren.disabled = not b["gesperrt"]
	var ok := FensterOSFenster.knopf("OK")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		if kw.text != kw2.text:
			os.meldung("Verzeichnisdienst", "Die Kennwörter stimmen nicht überein.", "fehler")
			return
		var fehler := d.kennwort_zuruecksetzen(sam, kw.text, aendern.button_pressed, entsperren.button_pressed)
		if fehler != "":
			os.meldung("Verzeichnisdienst", fehler, "fehler")
			return
		f.schliessen()
		os.meldung("Verzeichnisdienst", "Das Kennwort für %s wurde geändert." % b["anzeige"], "info")
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"kw": kw, "kw2": kw2, "aendern": aendern, "entsperren": entsperren, "ok": ok})
	_zeigen(os, f)
	kw.grab_focus()
	return f


## Eigenschaften einer Gruppe, Registerkarte „Mitglieder“: Konten der Gruppe mit Status, Mitglied entfernen.
static func mitglieder_dialog(os, gruppe: String, fertig: Callable) -> FensterOSFenster:
	var d: Kundendomaene = Kundendomaene.aktiv
	var f := _dialog(os, "Eigenschaften von %s – Mitglieder" % gruppe, 520.0)
	f.id = "ad_mitglieder"
	var v := f.inhalt
	v.add_child(FensterKonsolen._label(d.gruppen.get(gruppe, ""), 12))
	v.add_child(FensterKonsolen._label("Mitglieder:", 12, AKZENT))
	var alt := FensterKonsolen.tabellen_breite
	FensterKonsolen.tabellen_breite = 480.0
	var t := FensterKonsolen._tabelle(["Name", "Anmeldename", "Status", "Beschreibung"], [], [130, 120, 80, 150])
	FensterKonsolen.tabellen_breite = alt
	t.custom_minimum_size = Vector2(0, 150)
	v.add_child(t)
	var laden := func():
		t.clear()
		var w := t.create_item()
		for sam in d.mitglieder(gruppe):
			var b: Dictionary = d.finde(sam)
			var it := t.create_item(w)
			it.set_text(0, b["anzeige"])
			it.set_text(1, sam)
			it.set_text(2, Kundendomaene.status(b))
			it.set_text(3, b["beschreibung"])
		if Game.fall and Game.fall.has_method("mitglieder_gelesen"):
			Game.fall.mitglieder_gelesen(gruppe, d.mitglieder(gruppe))
	laden.call()
	Game.add_time(10)
	var weg := FensterOSFenster.knopf("Entfernen")
	weg.pressed.connect(func():
		var it := t.get_selected()
		if it != null:
			d.gruppe_entfernen(it.get_text(1), gruppe)
			laden.call()
			fertig.call())
	var ok := FensterOSFenster.knopf("OK")
	ok.pressed.connect(f.schliessen)
	v.add_child(FensterKonsolen._knopfleiste([weg, ok]))
	f.set_meta("felder", {"weg": weg, "liste": t, "ok": ok})
	_zeigen(os, f)
	return f


static func gruppen_dialog(os, sam: String) -> FensterOSFenster:
	var d: Kundendomaene = Kundendomaene.aktiv
	var b: Dictionary = d.finde(sam)
	var f := _dialog(os, "Eigenschaften von %s – Mitglied von" % b["anzeige"], 480.0)
	f.id = "ad_gruppen"
	var v := f.inhalt
	v.add_child(FensterKonsolen._label("Mitglied von:", 12, AKZENT))
	var alt := FensterKonsolen.tabellen_breite
	FensterKonsolen.tabellen_breite = 440.0
	var t := FensterKonsolen._tabelle(["Name", "Beschreibung"], [], [150, 290])
	FensterKonsolen.tabellen_breite = alt
	t.custom_minimum_size = Vector2(0, 140)
	v.add_child(t)
	var laden := func():
		t.clear()
		var w := t.create_item()
		var dom := t.create_item(w)
		dom.set_text(0, "Domänen-Benutzer")
		dom.set_text(1, "Alle Domänenbenutzer (primäre Gruppe)")
		for g in b["gruppen"]:
			var it := t.create_item(w)
			it.set_text(0, g)
			it.set_text(1, d.gruppen.get(g, ""))
	laden.call()
	var wahl := OptionButton.new()
	for g in d.gruppen:
		wahl.add_item(g)
	v.add_child(wahl)
	var hinzu := FensterOSFenster.knopf("Hinzufügen")
	hinzu.pressed.connect(func():
		d.gruppe_hinzu(sam, wahl.get_item_text(wahl.selected))
		laden.call())
	var weg := FensterOSFenster.knopf("Entfernen")
	weg.pressed.connect(func():
		var it := t.get_selected()
		if it != null and it.get_text(0) != "Domänen-Benutzer":
			d.gruppe_entfernen(sam, it.get_text(0))
			laden.call())
	var ok := FensterOSFenster.knopf("OK")
	ok.pressed.connect(f.schliessen)
	v.add_child(FensterKonsolen._knopfleiste([hinzu, weg, ok]))
	f.set_meta("felder", {"wahl": wahl, "hinzu": hinzu, "weg": weg, "liste": t})
	_zeigen(os, f)
	return f


static func verschieben_dialog(os, sam: String, fertig: Callable) -> FensterOSFenster:
	var d: Kundendomaene = Kundendomaene.aktiv
	var f := _dialog(os, "Verschieben")
	f.id = "ad_verschieben"
	var v := f.inhalt
	v.add_child(FensterKonsolen._label("Objekt in folgenden Container verschieben:", 12))
	var wahl := OptionButton.new()
	for ou in Kundendomaene.OUS:
		wahl.add_item(ou)
	v.add_child(wahl)
	var ok := FensterOSFenster.knopf("OK")
	ok.pressed.connect(func():
		d.verschieben(sam, wahl.get_item_text(wahl.selected))
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([ok]))
	f.set_meta("felder", {"wahl": wahl, "ok": ok})
	_zeigen(os, f)
	return f


## Rückfrage wie in der Konsole: „Möchten Sie Benutzer … wirklich löschen?“
static func loeschen_dialog(os, sam: String, fertig: Callable) -> FensterOSFenster:
	var b: Dictionary = Kundendomaene.aktiv.finde(sam)
	var f: FensterOSFenster = os.meldung("Verzeichnisdienst", "Möchten Sie das Benutzerobjekt „%s“ wirklich löschen?\n\nEin gelöschtes Konto lässt sich nicht einfach neu anlegen: Es bekommt eine neue Sicherheitskennung (SID), Berechtigungen und Zuordnungen fehlen dann." % b["anzeige"], "warnung")
	var leiste: HBoxContainer = f.inhalt.get_child(f.inhalt.get_child_count() - 1)
	var ja: Button = leiste.get_child(0)
	ja.text = "Ja"
	ja.pressed.connect(func():
		Kundendomaene.aktiv.loeschen(sam)
		fertig.call())
	var nein := FensterOSFenster.knopf("Nein")
	nein.pressed.connect(f.schliessen)
	leiste.add_child(nein)
	f.id = "ad_loeschen"
	f.reset_size()
	return f


static func eigenschaften(os, sam: String) -> FensterOSFenster:
	var b: Dictionary = Kundendomaene.aktiv.finde(sam)
	Game.add_time(10)
	var t := "Anzeigename: %s\nAnmeldename: %s@%s (NetBIOS-Form: %s\\%s)\nOrganisationseinheit: %s\nBeschreibung: %s\n\nKonto: %s\nKennwortänderung bei nächster Anmeldung: %s\nMitglied von: %s" % [
		b["anzeige"], b["sam"], Kundendomaene.DOMAENE, Kundendomaene.NETBIOS, b["sam"], b["ou"], b["beschreibung"],
		Kundendomaene.status(b), "ja" if b["aendern"] else "nein", ", ".join(["Domänen-Benutzer"] + b["gruppen"])]
	if b["gesperrt"]:
		t += "\n\nDas Konto ist nach %d Fehlversuchen gesperrt (Kontosperrungsrichtlinie: 5 Versuche)." % b["fehlversuche"]
	if b.has("ablauf_tage"):
		t += "\nKonto läuft ab: %s" % ("Nie" if b["ablauf_tage"] == null else "Ende des " + KundenWeb.datum(int(b["ablauf_tage"])) + (" (abgelaufen)" if int(b["ablauf_tage"]) < 0 else ""))
	if Game.fall and Game.fall.has_method("ad_eigenschaften"):
		Game.fall.ad_eigenschaften(sam)
	var m: FensterOSFenster = os.meldung("Eigenschaften von %s" % b["anzeige"], t, "info")
	var leiste0: HBoxContainer = m.inhalt.get_child(m.inhalt.get_child_count() - 1)
	var ku := FensterOSFenster.knopf("Umbenennen")
	ku.custom_minimum_size.x = 120
	ku.pressed.connect(func():
		m.schliessen()
		umbenennen_dialog(os, sam))
	leiste0.add_child(ku)
	leiste0.move_child(ku, 0)
	m.set_meta("umbenennen", ku)
	if b.has("ablauf_tage"):
		var ka := FensterOSFenster.knopf("Kontoablauf …")
		ka.custom_minimum_size.x = 120
		ka.pressed.connect(func():
			m.schliessen()
			ablauf_dialog(os, sam))
		leiste0.add_child(ka)
		leiste0.move_child(ka, 1)
		m.set_meta("ablauf", ka)
	if b["gesperrt"]:
		# wie im Original: Registerkarte „Konto“, „Konto entsperren“
		var leiste: HBoxContainer = m.inhalt.get_child(m.inhalt.get_child_count() - 1)
		var k := FensterOSFenster.knopf("Konto entsperren")
		k.custom_minimum_size.x = 150
		k.pressed.connect(func():
			Kundendomaene.aktiv.entsperren(sam)
			m.schliessen())
		leiste.add_child(k)
		leiste.move_child(k, 0)
		m.set_meta("entsperren", k)
	return m


## Registerkarte „Konto“, „Konto läuft ab“: Nie oder Ende eines Tages (4.25). Vorschläge: Vertragsende laut
## Personalabteilung des Falls (`ablauf_vorschlaege()`), sonst ein halbes und ein ganzes Jahr.
static func ablauf_dialog(os, sam: String) -> FensterOSFenster:
	var f := _dialog(os, "Konto läuft ab – %s" % sam, 380)
	f.id = "ad_ablauf"
	f.text("Konto läuft ab:", 13)
	var tage: Array = Game.fall.ablauf_vorschlaege() if Game.fall and Game.fall.has_method("ablauf_vorschlaege") else [182, 365]
	var knoepfe: Array = []
	var nie := FensterOSFenster.knopf("Nie")
	nie.pressed.connect(func():
		Kundendomaene.aktiv.ablauf_setzen(sam, null)
		f.schliessen())
	knoepfe.append(nie)
	for t in tage:
		var tg: int = t
		var b := FensterOSFenster.knopf("Ende des " + KundenWeb.datum(tg))
		b.pressed.connect(func():
			Kundendomaene.aktiv.ablauf_setzen(sam, tg)
			f.schliessen())
		knoepfe.append(b)
	for k in knoepfe:
		f.inhalt.add_child(k)
	_zeigen(os, f)
	return f


## Umbenennen wie im Original (Kontextmenü „Umbenennen“): Vorname, Nachname, Anzeigename, Anmeldename (4.18).
static func umbenennen_dialog(os, sam: String) -> FensterOSFenster:
	var b: Dictionary = Kundendomaene.aktiv.finde(sam)
	var f := _dialog(os, "Benutzer umbenennen")
	f.id = "ad_umbenennen"
	var v := f.inhalt
	var vn := _feld(v, "Vorname:")
	vn.text = b["vorname"]
	var nn := _feld(v, "Nachname:")
	nn.text = b["nachname"]
	var sm := _feld(v, "Benutzeranmeldename (@%s):" % Kundendomaene.DOMAENE)
	sm.text = b["sam"]
	v.add_child(FensterKonsolen._label("Gruppen, Rechte und Kennwort bleiben erhalten: Es ist dasselbe Konto.", 11, TEXT, 380))
	var ok := FensterOSFenster.knopf("OK")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		var fehler: String = Kundendomaene.aktiv.umbenennen(sam, vn.text, nn.text, sm.text)
		if fehler != "":
			os.meldung("Verzeichnisdienst", fehler, "fehler")
			return
		f.schliessen()
		var ad = os.oberstes()
		if ad != null and ad.has_meta("neu_laden"):
			ad.get_meta("neu_laden").call())
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"vorname": vn, "nachname": nn, "sam": sm, "ok": ok})
	_zeigen(os, f)
	return f


# ---------------------------------------------------------------- Freigegebene Ordner auf SRV-DC01

## fsmgmt.msc /computer=SRV-DC01: Freigaben des Servers mit Berechtigungen und „Effektiver Zugriff“.
static func freigaben(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Freigegebene Ordner (\\\\%s)" % Kundendomaene.DC, "ordner")
	f.custom_minimum_size = Vector2(760, 380)
	if not erreichbar(os):
		f.inhalt.add_child(FensterKonsolen._label("Der Computer \\\\%s kann nicht erreicht werden. Netzwerkverbindung (VPN) prüfen." % Kundendomaene.DC, 13, TEXT, 700))
		return f
	var t := FensterKonsolen._tabelle(["Freigabename", "Ordnerpfad", "Beschreibung"], [], [160, 220, 300])
	var laden := func():
		t.clear()
		var w := t.create_item()
		for fr in Kundendomaene.aktiv.freigaben:
			var it := t.create_item(w)
			it.set_text(0, fr[0])
			it.set_text(1, fr[1])
			it.set_text(2, fr[2])
	laden.call()
	var k := FensterOSFenster.knopf("Berechtigungen")
	k.pressed.connect(func():
		var it := t.get_selected()
		if it != null:
			berechtigungen(os, it.get_text(0)))
	var k_neu := FensterOSFenster.knopf("Neue Freigabe")
	k_neu.pressed.connect(func(): neue_freigabe(os, laden))
	f.inhalt.add_child(t)
	f.inhalt.add_child(FensterKonsolen._knopfleiste([k, k_neu]))
	f.set_meta("liste", t)
	return f


## Assistent „Freigabe erstellen“ (verkürzt): Ordner unter D:\Daten, Name, Beschreibung, Freigabeberechtigung.
static func neue_freigabe(os, fertig: Callable) -> FensterOSFenster:
	var f := _dialog(os, "Assistent zum Erstellen von Freigaben", 480.0)
	f.id = "ad_freigabe_neu"
	var v := f.inhalt
	v.add_child(FensterKonsolen._label("Ordner wird angelegt unter D:\\Daten auf \\\\%s." % Kundendomaene.DC, 12, AKZENT))
	var name := _feld(v, "Freigabename:")
	var bes := _feld(v, "Beschreibung:")
	v.add_child(FensterKonsolen._label("Freigabeberechtigungen:", 12))
	var recht := OptionButton.new()
	for r in ["Jeder: Lesen", "Authentifizierte Benutzer: Ändern", "Jeder: Vollzugriff"]:
		recht.add_item(r)
	v.add_child(recht)
	v.add_child(FensterKonsolen._label("Standard ist „Jeder: Lesen“. Die NTFS-Rechte regeln Sie danach unter „Berechtigungen“.", 11, Color(0.35, 0.35, 0.4), 440))
	var ok := FensterOSFenster.knopf("Fertig stellen")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		var fehler: String = Kundendomaene.aktiv.freigabe_anlegen(name.text, bes.text, recht.get_item_text(recht.selected))
		if fehler != "":
			os.meldung("Freigegebene Ordner", fehler, "fehler")
			return
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"name": name, "beschreibung": bes, "recht": recht, "ok": ok})
	_zeigen(os, f)
	name.grab_focus()
	return f


static func berechtigungen(os, freigabe: String) -> FensterOSFenster:
	var d: Kundendomaene = Kundendomaene.aktiv
	var fr: Array = d.freigabe_daten(freigabe)
	Game.add_time(15)
	var dlg := _dialog(os, "Berechtigungen für %s" % freigabe, 560.0)
	dlg.id = "ad_berechtigungen"
	var v := dlg.inhalt
	var fz := HBoxContainer.new()
	fz.add_child(FensterKonsolen._label("Freigabeberechtigungen:", 12))
	var frecht := OptionButton.new()
	for r in Kundendomaene.FREIGABE_RECHTE:
		frecht.add_item(r)
		if r == fr[4]:
			frecht.select(frecht.item_count - 1)
	frecht.item_selected.connect(func(i: int): d.freigabe_recht_setzen(freigabe, frecht.get_item_text(i)))
	fz.add_child(frecht)
	v.add_child(fz)
	v.add_child(FensterKonsolen._label("Sicherheit (NTFS) – %s:" % fr[1], 12, AKZENT))
	var alt := FensterKonsolen.tabellen_breite
	FensterKonsolen.tabellen_breite = 520.0
	var t := FensterKonsolen._tabelle(["Gruppe oder Benutzer", "Berechtigung", "Geerbt von"], [], [240, 120, 160])
	FensterKonsolen.tabellen_breite = alt
	t.custom_minimum_size = Vector2(0, 130)
	var ntfs_laden := func():
		t.clear()
		var w := t.create_item()
		for e in fr[3]:
			var it := t.create_item(w)
			it.set_text(0, e[0])
			it.set_text(1, e[1])
			it.set_text(2, "D:\\Daten" if e[2] else "–")
	ntfs_laden.call()
	v.add_child(t)
	var nz := HBoxContainer.new()
	var konto := OptionButton.new()
	for g in ["Domänen-Benutzer"] + d.gruppen.keys():
		konto.add_item(g)
	for b in d.benutzer:
		konto.add_item(b["sam"])
	var recht := OptionButton.new()
	for r in ["Lesen", "Ändern", "Vollzugriff"]:
		recht.add_item(r)
	recht.select(1)
	var k_hinzu := FensterOSFenster.knopf("Hinzufügen")
	k_hinzu.pressed.connect(func():
		d.ntfs_setzen(freigabe, konto.get_item_text(konto.selected), recht.get_item_text(recht.selected))
		ntfs_laden.call())
	var k_weg := FensterOSFenster.knopf("Entfernen")
	k_weg.pressed.connect(func():
		var it := t.get_selected()
		if it == null:
			return
		var fehler := d.ntfs_entfernen(freigabe, it.get_text(0))
		if fehler != "":
			os.meldung("Sicherheit", fehler, "warnung")
		ntfs_laden.call())
	var k_erb := FensterOSFenster.knopf("Vererbung deaktivieren")
	k_erb.pressed.connect(func():
		d.vererbung_deaktivieren(freigabe)
		ntfs_laden.call())
	nz.add_child(konto)
	nz.add_child(recht)
	v.add_child(nz)
	v.add_child(FensterKonsolen._knopfleiste([k_hinzu, k_weg, k_erb]))
	v.add_child(FensterKonsolen._label("Effektiver Zugriff – Benutzer wählen:", 12, AKZENT))
	var wahl := OptionButton.new()
	for b in d.benutzer:
		wahl.add_item(b["sam"])
	v.add_child(wahl)
	var erg := FensterKonsolen._label("", 12)
	var k := FensterOSFenster.knopf("Effektiven Zugriff anzeigen")
	k.pressed.connect(func():
		var sam := wahl.get_item_text(wahl.selected)
		var z := d.zugriff(sam, freigabe)
		erg.text = "%s auf %s: %s" % [sam, freigabe, z]
		Game.add_time(10)
		if Game.fall and Game.fall.has_method("zugriff_geprueft"):
			Game.fall.zugriff_geprueft(sam, freigabe, z))
	var ok := FensterOSFenster.knopf("OK")
	ok.pressed.connect(dlg.schliessen)
	v.add_child(FensterKonsolen._knopfleiste([k, ok]))
	v.add_child(erg)
	dlg.set_meta("felder", {"wahl": wahl, "pruefen": k, "ergebnis": erg, "freigabe_recht": frecht, "konto": konto,
		"recht": recht, "hinzu": k_hinzu, "weg": k_weg, "vererbung": k_erb, "ntfs": t})
	if Game.fall and Game.fall.has_method("berechtigungen_gelesen"):
		Game.fall.berechtigungen_gelesen(freigabe)
	_zeigen(os, dlg)
	return dlg
