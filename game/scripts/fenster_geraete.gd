class_name FensterGeraete
extends RefCounted
## Geräteverwaltung des fiktiven Cloud-Dienstes „Wolke 365“ im Weitblick Browser (Win+R „geraete.wolke365.de“),
## aufgebaut wie gängige MDM-Portale: Geräte (Konformität, Details mit Gründen, Synchronisieren,
## Wiederherstellungsschlüssel), Gruppen (Mitglieder) und Richtlinien (Zuweisung, aktivieren/deaktivieren).
## Daten: Kundendomaene.aktiv.geraete. Keine Koordinaten; Fenster im SubViewport von Fenster OS.

const AKZENT := Color(0.0, 0.37, 0.72)
const SEITEN := ["Geräte", "Gruppen", "Richtlinien", "Apps"]


static func oeffnen(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Weitblick Browser – geraete.wolke365.de", "netz")
	f.custom_minimum_size = Vector2(980, 500)
	if not FensterAD.erreichbar(os):
		f.inhalt.add_child(FensterKonsolen._label("Hmm … diese Seite ist nicht erreichbar.\n\nÜberprüfen Sie die Netzwerkverbindung.", 14, FensterAD.TEXT, 900))
		return f
	var k: KundenGeraete = Kundendomaene.aktiv.geraete
	f.inhalt.add_child(FensterKonsolen._label("Wolke 365 Geräteverwaltung · %s · angemeldet als admin@%s" % [KundenWolke.MANDANT, KundenWolke.MANDANT], 13, AKZENT))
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
		var z: Callable = zustand["zeigen"]
		for c in seite.get_children():
			seite.remove_child(c)
			c.queue_free()
		match zustand["seite"]:
			"Geräte":
				_geraete(os, f, seite, k, z)
			"Gruppen":
				_gruppen(os, f, seite, k, z)
			"Richtlinien":
				_richtlinien(os, f, seite, k, z)
			"Apps":
				_apps(os, f, seite, k, z)
	zustand["zeigen"] = zeigen
	for s in SEITEN:
		var b := FensterOSFenster.knopf(s)
		b.custom_minimum_size = Vector2(190, 32)
		b.pressed.connect(func():
			zustand["seite"] = s
			zeigen.call())
		nav.add_child(b)
	f.set_meta("seite", zustand)
	f.set_meta("zeigen", zeigen)
	zeigen.call()
	Game.add_time(20)
	return f


static func _tabelle(spalten: Array, zeilen: Array, breiten: Array, hoehe := 300.0) -> Tree:
	var alt := FensterKonsolen.tabellen_breite
	FensterKonsolen.tabellen_breite = 710.0
	var t := FensterKonsolen._tabelle(spalten, zeilen, breiten)
	FensterKonsolen.tabellen_breite = alt
	t.custom_minimum_size = Vector2(0, hoehe)
	return t


static func _gewaehlt(t: Tree) -> String:
	var it := t.get_selected()
	return it.get_text(0) if it != null else ""


static func _geraete(os, f: FensterOSFenster, seite: VBoxContainer, k: KundenGeraete, zeigen: Callable) -> void:
	seite.add_child(FensterKonsolen._label("Alle Geräte", 16))
	var zeilen: Array = []
	for g in k.geraete:
		var konf: String = g["zustand"] if g.get("zustand", "") != "" else ("Konform" if k.konform(g) else "Nicht konform")
		zeilen.append([g["name"], g["benutzer"], "%s %s%s" % [g.get("plattform", "Fenster OS"), g["os"], " (privat)" if g.get("besitz", "Firma") == "Privat" else ""], konf, g["sync"]])
	var t := _tabelle(["Gerätename", "Benutzer", "Betriebssystem", "Konformität", "Letzte Synchronisierung"], zeilen, [140, 100, 160, 160, 150])
	for it in t.get_root().get_children():
		if it.get_text(3) == "Nicht konform":
			it.set_custom_color(3, Color(0.75, 0.15, 0.1))
	seite.add_child(t)
	f.set_meta("liste", t)
	var k_d := FensterOSFenster.knopf("Details")
	k_d.pressed.connect(func():
		var n := _gewaehlt(t)
		if n != "":
			details(os, n))
	var k_s := FensterOSFenster.knopf("Synchronisieren")
	k_s.pressed.connect(func():
		var n := _gewaehlt(t)
		if n != "":
			k.synchronisieren(n)
			os.meldung("Synchronisieren", "%s hat die Richtlinien abgerufen.\n\nKonformität: %s" % [n, "Konform" if k.konform(k.finde(n)) else "Nicht konform"], "info")
			zeigen.call())
	var k_w := FensterOSFenster.knopf("Wiederherstellungsschlüssel")
	k_w.pressed.connect(func():
		var n := _gewaehlt(t)
		if n != "":
			var g: Dictionary = k.finde(n)
			Game.add_time(10)
			if Game.fall and Game.fall.has_method("schluessel_angesehen"):
				Game.fall.schluessel_angesehen(n, g["schluessel"] != "")
			os.meldung("Wiederherstellungsschlüssel – %s" % n, ("Wiederherstellungsschlüssel für das Systemlaufwerk C:\nSchlüssel-ID: %s\n\n%s\n%s\n\nNur nach Identitätsprüfung herausgeben." % [g.get("schluessel_id", ""), g["schluessel"].substr(0, 27), g["schluessel"].substr(28)]) if g["schluessel"] != "" else "Für dieses Gerät ist kein Wiederherstellungsschlüssel gespeichert.", "info"))
	var k_r := FensterOSFenster.knopf("Schlüssel rotieren")
	k_r.pressed.connect(func():
		var n := _gewaehlt(t)
		if n != "":
			var g: Dictionary = k.finde(n)
			if g["schluessel"] == "":
				os.meldung("Schlüssel rotieren", "%s ist nicht verschlüsselt." % n, "warnung")
				return
			k.schluessel_rotieren(n)
			os.meldung("Schlüssel rotieren", "%s erzeugt beim nächsten Kontakt einen neuen Wiederherstellungsschlüssel.\nNeue Schlüssel-ID: %s\nDer herausgegebene Schlüssel ist damit ungültig." % [n, g["schluessel_id"]], "info"))
	var k_l := FensterOSFenster.knopf("Lokales Admin-Kennwort")
	k_l.pressed.connect(func():
		var n := _gewaehlt(t)
		if n != "":
			var kw := k.laps_abrufen(n, "admin@" + KundenWolke.MANDANT)
			if Game.fall and Game.fall.has_method("laps_angesehen"):
				Game.fall.laps_angesehen(n)
			os.meldung("Lokales Administratorkennwort – %s" % n, ("Konto: .\\Admin-Lokal\nKennwort:  %s\nZuletzt geändert: %s\n\nDer Abruf wird protokolliert. Nach der Verwendung rotieren." % [kw, "heute" if int(k.finde(n).get("laps_n", 0)) > 0 else "vor 12 Tagen"]) if kw != "" else "Für dieses Gerät ist kein lokales Administratorkennwort gesichert.", "info"))
	var k_lr := FensterOSFenster.knopf("Admin-Kennwort rotieren")
	k_lr.pressed.connect(func():
		var n := _gewaehlt(t)
		if n != "" and k.laps(n) != "":
			k.laps_rotieren(n)
			os.meldung("Admin-Kennwort rotieren", "%s setzt beim nächsten Kontakt ein neues lokales Administratorkennwort.\nDas abgerufene Kennwort ist danach ungültig." % n, "info"))
	var k_e := FensterOSFenster.knopf("Firmendaten entfernen")
	k_e.pressed.connect(func():
		var n := _gewaehlt(t)
		if n != "":
			k.entfernen(n, false)
			os.meldung("Firmendaten entfernen", "%s: Firmen-Apps, Firmenkonto und Firmendaten werden beim nächsten Kontakt entfernt. Private Daten bleiben erhalten." % n, "info")
			zeigen.call())
	var k_z := FensterOSFenster.knopf("Zurücksetzen")
	k_z.pressed.connect(func():
		var n := _gewaehlt(t)
		if n != "":
			k.entfernen(n, true)
			os.meldung("Zurücksetzen", "%s wird auf Werkseinstellungen zurückgesetzt. ALLE Daten auf dem Gerät werden gelöscht – auch private." % n, "warnung")
			zeigen.call())
	seite.add_child(FensterKonsolen._knopfleiste([k_d, k_s, k_w, k_r]))
	seite.add_child(FensterKonsolen._knopfleiste([k_l, k_lr, k_e, k_z]))


static func details(os, name: String) -> FensterOSFenster:
	var k: KundenGeraete = Kundendomaene.aktiv.geraete
	var g: Dictionary = k.finde(name)
	var gr := k.gruende(g)
	var t := "Gerätename: %s\nPrimärer Benutzer: %s@%s\nBesitz: %s\nBetriebssystem: %s %s\nLaufwerkverschlüsselung: %s\nGruppen: %s\nLetzte Synchronisierung: %s\n\nKonformität: %s" % [
		name, g["benutzer"], KundenWolke.MANDANT, "Privat (eigenes Gerät, nur Firmen-Apps verwaltet)" if g.get("besitz", "Firma") == "Privat" else "Firma", g.get("plattform", "Fenster OS"), g["os"], "an" if g["verschluesselt"] else "aus",
		", ".join(g["gruppen"]) if not g["gruppen"].is_empty() else "(keine)", g["sync"], "Konform" if gr.is_empty() else "Nicht konform"]
	for r in gr:
		t += "\n  – " + r
	Game.add_time(15)
	if Game.fall and Game.fall.has_method("geraet_details"):
		Game.fall.geraet_details(name, gr)
	return os.meldung("Gerät %s" % name, t, "info" if gr.is_empty() else "warnung")


static func _gruppen(os, f: FensterOSFenster, seite: VBoxContainer, k: KundenGeraete, zeigen: Callable) -> void:
	seite.add_child(FensterKonsolen._label("Gerätegruppen", 16))
	var z: Array = []
	for gr in KundenGeraete.GRUPPEN:
		var m: Array = k.geraete.filter(func(g): return gr in g["gruppen"]).map(func(g): return g["name"])
		z.append([gr, ", ".join(m), KundenGeraete.GRUPPEN[gr]])
	var t := _tabelle(["Gruppe", "Mitglieder", "Zugewiesen"], z, [150, 300, 260])
	seite.add_child(t)
	f.set_meta("liste", t)
	var b := FensterOSFenster.knopf("Mitglieder verwalten")
	b.pressed.connect(func():
		var n := _gewaehlt(t)
		if n != "":
			mitglieder_dialog(os, n, zeigen))
	seite.add_child(FensterKonsolen._knopfleiste([b]))


static func mitglieder_dialog(os, gruppe: String, fertig: Callable) -> FensterOSFenster:
	var k: KundenGeraete = Kundendomaene.aktiv.geraete
	var f := FensterAD._dialog(os, "Mitglieder – %s" % gruppe, 460.0)
	f.id = "geraete_mitglieder"
	var v := f.inhalt
	var info := FensterKonsolen._label("", 12, FensterAD.TEXT, 420)
	var laden := func():
		var m: Array = k.geraete.filter(func(g): return gruppe in g["gruppen"]).map(func(g): return g["name"])
		info.text = "Mitglieder: %s" % (", ".join(m) if not m.is_empty() else "–")
	laden.call()
	v.add_child(info)
	var wahl := OptionButton.new()
	for g in k.geraete:
		wahl.add_item(g["name"])
	v.add_child(wahl)
	var hinzu := FensterOSFenster.knopf("Hinzufügen")
	hinzu.pressed.connect(func():
		k.gruppe_setzen(wahl.get_item_text(wahl.selected), gruppe, true)
		laden.call())
	var weg := FensterOSFenster.knopf("Entfernen")
	weg.pressed.connect(func():
		k.gruppe_setzen(wahl.get_item_text(wahl.selected), gruppe, false)
		laden.call())
	var ok := FensterOSFenster.knopf("Schließen")
	ok.pressed.connect(func():
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([hinzu, weg, ok]))
	f.set_meta("felder", {"wahl": wahl, "hinzu": hinzu, "weg": weg})
	FensterAD._zeigen(os, f)
	return f


static func _richtlinien(os, f: FensterOSFenster, seite: VBoxContainer, k: KundenGeraete, zeigen: Callable) -> void:
	seite.add_child(FensterKonsolen._label("Richtlinien", 16))
	var z: Array = []
	for r in k.richtlinien:
		z.append([r["name"], r["typ"], r["zuweisung"], "Aktiv" if r["aktiv"] else "Deaktiviert"])
	var t := _tabelle(["Name", "Typ", "Zugewiesen an", "Status"], z, [220, 180, 200, 110], 200.0)
	seite.add_child(t)
	f.set_meta("liste", t)
	var regeln := FensterKonsolen._label("Richtlinie wählen, um die Regeln zu sehen.", 12, FensterAD.TEXT, 700)
	t.item_selected.connect(func():
		var r := k.richtlinie(_gewaehlt(t))
		regeln.text = "%s (%s): %s" % [r["name"], r["typ"], r["regeln"]])
	seite.add_child(regeln)
	var b := FensterOSFenster.knopf("Aktivieren/Deaktivieren")
	b.pressed.connect(func():
		var n := _gewaehlt(t)
		if n != "":
			k.richtlinie_aktiv(n, not k.richtlinie(n)["aktiv"])
			zeigen.call())
	seite.add_child(FensterKonsolen._knopfleiste([b]))


static func _apps(os, f: FensterOSFenster, seite: VBoxContainer, k: KundenGeraete, zeigen: Callable) -> void:
	seite.add_child(FensterKonsolen._label("Apps", 16))
	var z: Array = []
	for a in k.apps:
		var zw: Array = []
		for gr in a["zuweisungen"]:
			zw.append("%s: %s" % [gr, a["zuweisungen"][gr]])
		z.append([a["name"], a["herausgeber"], a["version"], ", ".join(zw) if not zw.is_empty() else "nicht zugewiesen"])
	var t := _tabelle(["Name", "Herausgeber", "Version", "Zuweisungen"], z, [170, 140, 80, 320], 200.0)
	seite.add_child(t)
	f.set_meta("liste", t)
	var k_z := FensterOSFenster.knopf("Zuweisungen bearbeiten")
	k_z.pressed.connect(func():
		var n := _gewaehlt(t)
		if n != "":
			zuweisung_dialog(os, n, zeigen))
	var k_s := FensterOSFenster.knopf("Installationsstatus")
	k_s.pressed.connect(func():
		var n := _gewaehlt(t)
		if n == "":
			return
		var txt := ""
		for g in k.geraete:
			txt += "%s (%s): %s\n" % [g["name"], g["benutzer"], k.app_status(n, g)]
		Game.add_time(15)
		if Game.fall and Game.fall.has_method("app_status_gelesen"):
			Game.fall.app_status_gelesen(n)
		var m: FensterOSFenster = os.meldung("Installationsstatus – %s" % n, txt.strip_edges(), "info")
		m.id = "app_status")
	seite.add_child(FensterKonsolen._knopfleiste([k_z, k_s]))
	seite.add_child(FensterKonsolen._label("Erforderlich = wird automatisch installiert · Verfügbar = Benutzer installiert selbst im Unternehmensportal · Deinstallieren = wird entfernt. Wirkt nach der Synchronisierung.", 11, FensterAD.TEXT, 700))


static func zuweisung_dialog(os, app_name: String, fertig: Callable) -> FensterOSFenster:
	var k: KundenGeraete = Kundendomaene.aktiv.geraete
	var a: Dictionary = k.app(app_name)
	var f := FensterAD._dialog(os, "Zuweisungen – %s" % app_name, 460.0)
	f.id = "app_zuweisung"
	var v := f.inhalt
	var wahl: Dictionary = {}
	for gr in KundenGeraete.GRUPPEN:
		v.add_child(FensterKonsolen._label("Gruppe %s:" % gr, 12, AKZENT))
		var ob := OptionButton.new()
		for x in KundenGeraete.ABSICHTEN:
			ob.add_item(x)
		ob.select(KundenGeraete.ABSICHTEN.find(a["zuweisungen"].get(gr, "Keine")))
		v.add_child(ob)
		wahl[gr] = ob
	var ok := FensterOSFenster.knopf("Speichern")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		for gr in wahl:
			var neu: String = KundenGeraete.ABSICHTEN[wahl[gr].selected]
			if neu != a["zuweisungen"].get(gr, "Keine"):
				k.app_zuweisen(app_name, gr, neu)
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"wahl": wahl, "ok": ok})
	FensterAD._zeigen(os, f)
	return f
