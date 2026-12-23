class_name FensterWolke
extends RefCounted
## Admin Center des fiktiven Cloud-Dienstes „Wolke 365“ im Weitblick Browser (Win+R „admin.wolke365.de“):
## Aktive Benutzer (Lizenzen verwalten, Postfach in freigegebenes Postfach umwandeln), Lizenzübersicht und
## Freigegebene Postfächer (Mitglieder mit Vollzugriff und „Senden als“), Teams und Gruppen (`FensterGruppen`), Räume (`FensterRaeume`), Bedingter Zugriff (`FensterZugriff`), Domänen (`FensterMailDns`), Quarantäne (`FensterQuarantaene`), Gäste (`FensterGaeste`). Aufbau wie die Admin Center echter
## Office-Cloud-Dienste. Daten: Kundendomaene.aktiv.wolke. Keine Koordinaten; Fenster im SubViewport.

const AKZENT := Color(0.0, 0.37, 0.72)
const SEITEN := ["Aktive Benutzer", "Lizenzen", "Freigegebene Postfächer", "Teams und Gruppen", "Gäste", "Räume und Ausstattung", "Bedingter Zugriff", "Domänen", "Quarantäne", "Anmeldeprotokoll"]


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
			"Teams und Gruppen":
				FensterGruppen.seite(os, f, seite, w, neu_zeigen)
			"Gäste":
				FensterGaeste.seite(os, f, seite, w, neu_zeigen)
			"Räume und Ausstattung":
				FensterRaeume.seite(os, f, seite, w, neu_zeigen)
			"Bedingter Zugriff":
				FensterZugriff.seite(os, f, seite, w, neu_zeigen)
			"Domänen":
				FensterMailDns.seite(os, f, seite, w, neu_zeigen)
			"Quarantäne":
				FensterQuarantaene.seite(os, f, seite, w, neu_zeigen)
			"Anmeldeprotokoll":
				_anmeldungen(f, seite, w)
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
		if not b["aktiv"] and b["postfach"] != "Freigegeben":
			post += " · Anmeldung blockiert"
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
	var k_m := FensterOSFenster.knopf("Authentifizierungsmethoden")
	k_m.pressed.connect(func():
		var u: String = gewaehlt.call()
		if u != "":
			mfa_dialog(os, u, zeigen))
	var k_p := FensterOSFenster.knopf("Postfach")
	k_p.pressed.connect(func():
		var u: String = gewaehlt.call()
		if u != "":
			postfach_dialog(os, u))
	var k_e := FensterOSFenster.knopf("E-Mail-Einstellungen")
	k_e.pressed.connect(func():
		var u: String = gewaehlt.call()
		if u != "":
			FensterAbwesenheit.oeffnen(os, u))
	var k_n := FensterOSFenster.knopf("Benutzername ändern")
	k_n.pressed.connect(func():
		var u: String = gewaehlt.call()
		if u != "":
			name_dialog(os, u, zeigen))
	seite.add_child(FensterKonsolen._knopfleiste([k_l, k_u, k_m, k_p, k_e]))
	var k_k := FensterOSFenster.knopf("Kennwort zurücksetzen")
	k_k.pressed.connect(func():
		var u: String = gewaehlt.call()
		if u != "":
			kennwort_dialog(os, u))
	var k_c := FensterOSFenster.knopf("Kalender")
	k_c.pressed.connect(func():
		var u: String = gewaehlt.call()
		if u != "":
			FensterKalender.oeffnen(os, u))
	var k_b := FensterOSFenster.knopf("Anmeldung blockieren")
	k_b.pressed.connect(func():
		var u: String = gewaehlt.call()
		if u != "":
			var b0 = w.finde(u)
			w.anmeldung_blockieren(u, b0["aktiv"])
			zeigen.call())
	seite.add_child(FensterKonsolen._knopfleiste([k_n, k_k, k_c, k_b]))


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
	var k_g := FensterOSFenster.knopf("Gesendete Elemente")
	k_g.pressed.connect(func():
		var it := t.get_selected()
		if it != null:
			gesendet_dialog(os, it.get_text(0), zeigen))
	seite.add_child(FensterKonsolen._knopfleiste([k, k_g]))


static func _anmeldungen(f: FensterOSFenster, seite: VBoxContainer, w: KundenWolke) -> void:
	seite.add_child(FensterKonsolen._label("Anmeldeprotokoll (letzte 7 Tage)", 16))
	var z: Array = []
	for a in w.anmeldungen:
		z.append([a[0], str(a[1]).get_slice("@", 0), a[2], a[3]])
	if z.is_empty():
		z.append(["–", "–", "keine Einträge", ""])
	var t := _tabelle(["Datum", "Benutzer", "Gerät / App", "Ergebnis"], z, [120, 100, 250, 240])
	for it in t.get_root().get_children():
		if it.get_text(3).begins_with("Fehl"):
			it.set_custom_color(3, Color(0.75, 0.15, 0.1))
	seite.add_child(t)
	f.set_meta("liste", t)
	if Game.fall and Game.fall.has_method("anmeldungen_angesehen"):
		Game.fall.anmeldungen_angesehen()


# ---------------------------------------------------------------- Dialoge

static func mfa_dialog(os, upn: String, fertig: Callable) -> FensterOSFenster:
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var b: Dictionary = w.finde(upn)
	var f := FensterAD._dialog(os, "Authentifizierungsmethoden – %s" % b["anzeige"], 500.0)
	f.id = "wolke_mfa"
	var v := f.inhalt
	var info := FensterKonsolen._label("", 12, FensterAD.TEXT, 460)
	var laden := func():
		var m := "Authenticator-App (%s)" % b["mfa_geraet"]
		if b["mfa"] == "neu":
			m = "keine – Registrierung bei der nächsten Anmeldung erforderlich"
		elif b["mfa"] == "aus":
			m = "ausgenommen – Anmeldung nur mit Kennwort (unsicher)"
		info.text = "Mehrstufige Anmeldung: %s
Aktive Sitzungen: %d Gerät(e)" % [m, b["sitzungen"]]
	laden.call()
	v.add_child(info)
	v.add_child(FensterKonsolen._label("„Erneute Registrierung verlangen“ löscht die registrierten Methoden: Bei der nächsten Anmeldung richtet der Benutzer die App neu ein. „Sitzungen widerrufen“ meldet alle Geräte ab (z. B. nach Verlust oder Diebstahl).", 12, FensterAD.TEXT, 460))
	var k_neu := FensterOSFenster.knopf("Erneute MFA-Registrierung verlangen")
	k_neu.pressed.connect(func():
		w.mfa_neu_registrieren(upn)
		laden.call())
	var k_sitz := FensterOSFenster.knopf("Alle Sitzungen widerrufen")
	k_sitz.pressed.connect(func():
		w.sitzungen_widerrufen(upn)
		laden.call())
	var k_aus := FensterOSFenster.knopf("Von MFA ausnehmen")
	k_aus.pressed.connect(func():
		w.mfa_ausnehmen(upn)
		laden.call())
	var ok := FensterOSFenster.knopf("Schließen")
	ok.pressed.connect(func():
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([k_neu, k_sitz]))
	v.add_child(FensterKonsolen._knopfleiste([k_aus, ok]))
	f.set_meta("felder", {"neu": k_neu, "sitzungen": k_sitz, "aus": k_aus, "info": info})
	FensterAD._zeigen(os, f)
	if Game.fall and Game.fall.has_method("mfa_angesehen"):
		Game.fall.mfa_angesehen(b["upn"])
	return f


## Kennwort zurücksetzen (4.27): vorläufiges Kennwort, Änderung bei der nächsten Anmeldung. Sitzungen bleiben aktiv.
static func kennwort_dialog(os, upn: String) -> FensterOSFenster:
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var b: Dictionary = w.finde(upn)
	var f := FensterAD._dialog(os, "Kennwort zurücksetzen – %s" % b["anzeige"], 480.0)
	f.id = "wolke_kennwort"
	var info := FensterKonsolen._label("Ein vorläufiges Kennwort wird erzeugt. Der Benutzer muss es bei der nächsten Anmeldung ändern.\nHinweis: Bereits angemeldete Geräte bleiben angemeldet, bis die Sitzungen widerrufen werden.", 12, FensterAD.TEXT, 440)
	f.inhalt.add_child(info)
	var k := FensterOSFenster.knopf("Kennwort zurücksetzen")
	k.pressed.connect(func():
		var kw := w.kennwort_zuruecksetzen(upn)
		info.text = "Kennwort zurückgesetzt.\nVorläufiges Kennwort: %s\nÄnderung bei der nächsten Anmeldung erforderlich." % kw
		k.disabled = true)
	var zu := FensterOSFenster.knopf("Schließen")
	zu.pressed.connect(f.schliessen)
	f.inhalt.add_child(FensterKonsolen._knopfleiste([k, zu]))
	f.set_meta("felder", {"zuruecksetzen": k, "info": info})
	FensterAD._zeigen(os, f)
	return f


## Postfacheigenschaften: Nutzung, Kontingent, Archivpostfach, Aufbewahrungsrichtlinie, Testmail (4.11).
static func postfach_dialog(os, upn: String) -> FensterOSFenster:
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var b: Dictionary = w.finde(upn)
	var f := FensterAD._dialog(os, "Postfach – %s" % b["anzeige"], 560.0)
	f.id = "wolke_postfach"
	var v := f.inhalt
	var info := FensterKonsolen._label("", 12, FensterAD.TEXT, 520)
	var balken := ProgressBar.new()
	balken.custom_minimum_size = Vector2(520, 14)
	balken.show_percentage = false
	balken.max_value = KundenWolke.KONTINGENT
	var erg := FensterKonsolen._label("", 12, AKZENT, 520)
	var laden := func():
		var anteil: float = b["gb"] / KundenWolke.KONTINGENT * 100.0
		balken.value = b["gb"]
		info.text = "Postfachnutzung: %s GB von %d GB (%d %%) · Status: %s\nKontingent: Warnung ab 49 GB, Senden gesperrt ab 49,5 GB, Senden und Empfangen gesperrt ab %d GB\nArchivpostfach (Onlinearchiv): %s\nAufbewahrungsrichtlinie: Standard – Elemente älter als 2 Jahre ins Archiv verschieben" % [
			KundenWolke.gb_text(b["gb"]), int(KundenWolke.KONTINGENT), int(anteil), KundenWolke.postfach_status(b), int(KundenWolke.KONTINGENT),
			("aktiv, %s GB" % KundenWolke.gb_text(b["archiv_gb"])) if b["archiv"] else "nicht aktiviert"]
	laden.call()
	v.add_child(info)
	v.add_child(balken)
	var k_a := FensterOSFenster.knopf("Archivpostfach aktivieren")
	k_a.pressed.connect(func():
		w.archiv_aktivieren(upn)
		laden.call())
	var k_r := FensterOSFenster.knopf("Richtlinie jetzt anwenden")
	k_r.pressed.connect(func():
		var t := w.richtlinie_anwenden(upn)
		erg.text = t if t != "" else "Verarbeitung abgeschlossen."
		laden.call())
	var k_d := FensterOSFenster.knopf("Elemente älter als 2 Jahre löschen")
	k_d.pressed.connect(func():
		w.alte_loeschen(upn)
		erg.text = "Elemente gelöscht."
		laden.call())
	var k_t := FensterOSFenster.knopf("Testmail senden")
	k_t.pressed.connect(func():
		erg.text = w.testmail(upn)
		if Game.fall and Game.fall.has_method("testmail"):
			Game.fall.testmail(b["upn"], b["gb"] < KundenWolke.KONTINGENT))
	var ok := FensterOSFenster.knopf("Schließen")
	ok.pressed.connect(f.schliessen)
	v.add_child(FensterKonsolen._knopfleiste([k_a, k_r, k_d]))
	v.add_child(FensterKonsolen._knopfleiste([k_t, ok]))
	v.add_child(erg)
	f.set_meta("felder", {"archiv": k_a, "richtlinie": k_r, "loeschen": k_d, "testmail": k_t, "ergebnis": erg, "info": info})
	Game.add_time(15)
	if Game.fall and Game.fall.has_method("postfach_angesehen"):
		Game.fall.postfach_angesehen(b["upn"], b["gb"])
	FensterAD._zeigen(os, f)
	return f


## Benutzername (primäre Adresse) und Anzeigename ändern (4.18).
static func name_dialog(os, upn: String, fertig: Callable) -> FensterOSFenster:
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var b: Dictionary = w.finde(upn)
	var f := FensterAD._dialog(os, "Benutzername und E-Mail – %s" % b["anzeige"], 500.0)
	f.id = "wolke_name"
	var v := f.inhalt
	var an := FensterAD._feld(v, "Anzeigename")
	an.text = b["anzeige"]
	var un := FensterAD._feld(v, "Benutzername (primäre E-Mail-Adresse) @%s" % KundenWolke.MANDANT)
	un.text = upn.get_slice("@", 0)
	var al := FensterAD._haken(v, "Alte Adresse %s als zusätzliche E-Mail-Adresse behalten" % upn, true)
	v.add_child(FensterKonsolen._label("Zusätzliche Adressen: %s" % (", ".join(b.get("aliase", [])) if not b.get("aliase", []).is_empty() else "keine"), 11, FensterAD.TEXT, 460))
	var ok := FensterOSFenster.knopf("Änderungen speichern")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		var fehler := w.benutzername_aendern(upn, an.text, un.text, al.button_pressed)
		if fehler != "":
			os.meldung("Wolke 365 Admin Center", fehler, "fehler")
			return
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"anzeige": an, "name": un, "alias": al, "ok": ok})
	FensterAD._zeigen(os, f)
	return f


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
		# auch gesperrte Konten, solange sie noch Rechte haben (zum Entziehen beim Austritt)
		if b["aktiv"] or b["upn"] in p["vollzugriff"] or b["upn"] in p["senden_als"]:
			wahl.add_item(b["upn"])
	v.add_child(wahl)
	var voll := FensterAD._haken(v, "Vollzugriff", true)
	var senden := FensterAD._haken(v, "Senden als", false)
	var sp := FensterOSFenster.knopf("Speichern")
	sp.pressed.connect(func():
		w.zugriff_setzen(postfach, wahl.get_item_text(wahl.selected), voll.button_pressed, senden.button_pressed)
		laden.call())
	var test := FensterOSFenster.knopf("Testmail als Postfach")
	var ergebnis := FensterKonsolen._label("", 12, FensterAD.TEXT, 440)
	test.pressed.connect(func():
		ergebnis.text = w.testmail_als(postfach, wahl.get_item_text(wahl.selected)))
	var ok := FensterOSFenster.knopf("Schließen")
	ok.pressed.connect(func():
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([sp, test, ok]))
	v.add_child(ergebnis)
	f.set_meta("felder", {"wahl": wahl, "voll": voll, "senden": senden, "speichern": sp, "info": info, "test": test, "ergebnis": ergebnis})
	FensterAD._zeigen(os, f)
	return f


## Einstellungen „Gesendete Elemente“ eines freigegebenen Postfachs (4.35), wie im Admin Center echter Cloud-Dienste.
static func gesendet_dialog(os, postfach: String, fertig: Callable) -> FensterOSFenster:
	var w: KundenWolke = Kundendomaene.aktiv.wolke
	var p: Dictionary = w.freigegeben[postfach]
	var f := FensterAD._dialog(os, "Gesendete Elemente – %s (%s)" % [postfach, p["adresse"]], 480.0)
	f.id = "wolke_gesendet"
	var v := f.inhalt
	v.add_child(FensterKonsolen._label("Ab Werk landen Mails, die Mitglieder als dieses Postfach senden, nur in ihren eigenen „Gesendeten Elementen“. Mit diesen Einstellungen liegt zusätzlich eine Kopie im freigegebenen Postfach, damit alle Mitglieder die Antworten sehen.", 12, FensterAD.TEXT, 440))
	var als := FensterAD._haken(v, "Als dieses Postfach gesendete Elemente kopieren", p.get("kopie_als", false))
	var auftrag := FensterAD._haken(v, "Im Auftrag dieses Postfachs gesendete Elemente kopieren", p.get("kopie_auftrag", false))
	var sp := FensterOSFenster.knopf("Speichern")
	sp.pressed.connect(func():
		w.gesendet_kopie(postfach, als.button_pressed, auftrag.button_pressed)
		f.schliessen()
		fertig.call())
	var nein := FensterOSFenster.knopf("Abbrechen")
	nein.pressed.connect(f.schliessen)
	v.add_child(FensterKonsolen._knopfleiste([sp, nein]))
	f.set_meta("felder", {"als": als, "auftrag": auftrag, "speichern": sp})
	if Game.fall and Game.fall.has_method("gesendet_angesehen"):
		Game.fall.gesendet_angesehen(postfach)
	FensterAD._zeigen(os, f)
	return f
