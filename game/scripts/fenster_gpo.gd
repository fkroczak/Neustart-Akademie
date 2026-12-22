class_name FensterGPO
extends RefCounted
## Gruppenrichtlinienverwaltung (gpmc.msc) der Kundendomäne (Kapitel 4, 4.9): links Gesamtstruktur mit Domäne,
## Organisationseinheiten (OU) und ihren verknüpften Gruppenrichtlinienobjekten, rechts Bereich (Verknüpfungen,
## Sicherheitsfilterung) und Einstellungen. Wie in der echten Konsole erscheinen nur OUs: Container wie „Users“
## lassen sich nicht mit Richtlinien verknüpfen. Daten: Kundendomaene.gpos (ab 4.20 veränderbar: neues GPO, Editor für die Bildschirmschoner-Richtlinien, Gruppenrichtlinienupdate je OU; ab 4.32 Sicherheitsfilterung). Keine Koordinaten; Fenster im SubViewport.

const AKZENT := Color(0.0, 0.37, 0.72)


static func oeffnen(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Gruppenrichtlinienverwaltung", "verwaltung")
	f.custom_minimum_size = Vector2(900, 460)
	if not FensterAD.erreichbar(os):
		f.inhalt.add_child(FensterKonsolen._label("Die Domäne %s konnte nicht kontaktiert werden.\n\nNetzwerkverbindung des Admin-PCs prüfen (VPN läuft über das Systemhaus-Netz)." % Kundendomaene.DOMAENE, 13, FensterAD.TEXT, 820))
		return f
	var h := HSplitContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	f.inhalt.add_child(h)
	var baum := Tree.new()
	baum.custom_minimum_size = Vector2(260, 380)
	FensterKonsolen._hell(baum)
	h.add_child(baum)
	var bauen := func():
		baum.clear()
		var wurzel := baum.create_item()
		wurzel.set_text(0, "Gesamtstruktur: %s" % Kundendomaene.DOMAENE)
		var dom := baum.create_item(wurzel)
		dom.set_text(0, Kundendomaene.DOMAENE)
		dom.set_metadata(0, "ou:")
		_links(baum, dom, "")
		for ou in Kundendomaene.OUS:
			if ou == "Users":
				continue   # Container, keine OU: keine Verknüpfung möglich
			var it := baum.create_item(dom)
			it.set_text(0, ou)
			it.set_metadata(0, "ou:" + ou)
			_links(baum, it, ou)
		var objekte := baum.create_item(dom)
		objekte.set_text(0, "Gruppenrichtlinienobjekte")
		objekte.set_metadata(0, "")
		for n in Kundendomaene.aktiv.gpos:
			var it := baum.create_item(objekte)
			it.set_text(0, n)
			it.set_metadata(0, "gpo:" + n)
		return dom
	var dom: TreeItem = bauen.call()
	var rechts := VBoxContainer.new()
	rechts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rechts.custom_minimum_size.x = 600
	h.add_child(rechts)
	var kopf := FensterKonsolen._label("", 15, AKZENT)
	rechts.add_child(kopf)
	var text := FensterKonsolen._label("", 13, FensterAD.TEXT, 590)
	rechts.add_child(text)
	var zeigen := func(meta: String):
		if meta.begins_with("gpo:"):
			var n := meta.substr(4)
			var g: Dictionary = Kundendomaene.aktiv.gpos[n]
			var ou: String = g["ou"]
			kopf.text = n
			var filt: Array = g.get("filter", [])
			text.text = "Bereich\n\nVerknüpfungen:  %s\nSicherheitsfilterung:  %s\nWMI-Filter:  keiner\n\nEinstellungen\n\n%s" % [
				Kundendomaene.DOMAENE if ou == "" else "%s › %s" % [Kundendomaene.DOMAENE, ou],
				", ".join(filt) if not filt.is_empty() else "Authentifizierte Benutzer", g["einstellungen"]]
			if Game.fall and Game.fall.has_method("gpo_gelesen"):
				Game.fall.gpo_gelesen(n)
		elif meta.begins_with("ou:"):
			var ou := meta.substr(3)
			kopf.text = ou if ou != "" else Kundendomaene.DOMAENE
			var l: Array = []
			for n in Kundendomaene.aktiv.gpos:
				if Kundendomaene.aktiv.gpos[n]["ou"] == ou:
					l.append(n)
			text.text = "Verknüpfte Gruppenrichtlinienobjekte:\n\n%s\n\nRichtlinien wirken auf Benutzer und Computer in diesem Container und darunter." % ("\n".join(l.map(func(x): return "  " + x)) if not l.is_empty() else "  (keine)")
	var gewaehlt := func() -> String:
		var it := baum.get_selected()
		return str(it.get_metadata(0)) if it != null and it.get_metadata(0) != null else ""
	var k_neu := FensterOSFenster.knopf("GPO hier erstellen und verknüpfen …")
	k_neu.pressed.connect(func():
		var m: String = gewaehlt.call()
		if not m.begins_with("ou:"):
			os.meldung("Gruppenrichtlinienverwaltung", "Bitte zuerst die Domäne oder eine Organisationseinheit auswählen.", "info")
			return
		neu_dialog(os, m.substr(3), func():
			bauen.call()
			zeigen.call(m)))
	var k_bearb := FensterOSFenster.knopf("Bearbeiten …")
	k_bearb.pressed.connect(func():
		var m: String = gewaehlt.call()
		if not m.begins_with("gpo:"):
			os.meldung("Gruppenrichtlinienverwaltung", "Bitte zuerst ein Gruppenrichtlinienobjekt auswählen.", "info")
			return
		editor(os, m.substr(4), func(): zeigen.call(m)))
	var k_upd := FensterOSFenster.knopf("Gruppenrichtlinienupdate …")
	k_upd.pressed.connect(func():
		var m: String = gewaehlt.call()
		if not m.begins_with("ou:") or m == "ou:":
			os.meldung("Gruppenrichtlinienverwaltung", "Gruppenrichtlinienupdate wird für eine Organisationseinheit gestartet: OU auswählen.", "info")
			return
		var n: int = Kundendomaene.aktiv.gp_update(m.substr(3))
		var md: FensterOSFenster = os.meldung("Gruppenrichtlinienupdate erzwingen", "Für %d Computer in „%s“ wurde ein Gruppenrichtlinienupdate (gpupdate /force) geplant.\n\nErgebnis: %d erfolgreich, 0 Fehler." % [n, m.substr(3), n], "info")
		md.id = "gp_update")
	var k_filt := FensterOSFenster.knopf("Sicherheitsfilterung …")
	k_filt.pressed.connect(func():
		var m: String = gewaehlt.call()
		if not m.begins_with("gpo:"):
			os.meldung("Gruppenrichtlinienverwaltung", "Bitte zuerst ein Gruppenrichtlinienobjekt auswählen.", "info")
			return
		filter_dialog(os, m.substr(4), func(): zeigen.call(m)))
	rechts.add_child(FensterKonsolen._knopfleiste([k_neu, k_bearb, k_upd, k_filt]))
	baum.item_selected.connect(func():
		var it := baum.get_selected()
		if it != null and str(it.get_metadata(0)) != "":
			zeigen.call(str(it.get_metadata(0))))
	f.set_meta("baum", baum)
	f.set_meta("zeigen", zeigen)
	f.set_meta("text", text)
	dom.select(0)
	zeigen.call("ou:")
	Game.add_time(15)
	return f


## Sicherheitsfilterung (4.32): eine Gruppe oder „Authentifizierte Benutzer“ (alle).
static func filter_dialog(os, gpo: String, fertig: Callable) -> FensterOSFenster:
	var d: Kundendomaene = Kundendomaene.aktiv
	var f := FensterAD._dialog(os, "Sicherheitsfilterung – %s" % gpo, 460.0)
	f.id = "gpo_filter"
	f.inhalt.add_child(FensterKonsolen._label("Die Einstellungen dieses GPO gelten nur für die folgenden Gruppen, Benutzer und Computer:", 12, FensterAD.TEXT, 420))
	var wahl := OptionButton.new()
	wahl.add_item("Authentifizierte Benutzer")
	for g in d.gruppen:
		wahl.add_item(g)
	var akt: Array = d.gpos[gpo].get("filter", [])
	for i in wahl.item_count:
		if not akt.is_empty() and wahl.get_item_text(i) == akt[0]:
			wahl.select(i)
	f.inhalt.add_child(wahl)
	var ok := FensterOSFenster.knopf("OK")
	ok.pressed.connect(func():
		var t := wahl.get_item_text(wahl.selected)
		d.gpo_filter(gpo, [] if t == "Authentifizierte Benutzer" else [t])
		f.schliessen()
		fertig.call())
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	f.inhalt.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"wahl": wahl, "ok": ok})
	FensterAD._zeigen(os, f)
	return f


## Dialog „Neues GPO“: Name eingeben, wird mit der gewählten OU verknüpft.
static func neu_dialog(os, ou: String, fertig: Callable) -> FensterOSFenster:
	var f := FensterAD._dialog(os, "Neues Gruppenrichtlinienobjekt")
	f.id = "gpo_neu"
	var v := f.inhalt
	v.add_child(FensterKonsolen._label("Verknüpfen mit: %s" % (Kundendomaene.DOMAENE if ou == "" else "%s › %s" % [Kundendomaene.DOMAENE, ou]), 12, AKZENT))
	var name := FensterAD._feld(v, "Name:")
	var ok := FensterOSFenster.knopf("OK")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		var fehler: String = Kundendomaene.aktiv.gpo_erstellen(name.text, ou)
		if fehler != "":
			os.meldung("Gruppenrichtlinienverwaltung", fehler, "fehler")
			return
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"name": name, "ok": ok})
	FensterAD._zeigen(os, f)
	name.grab_focus()
	return f


## Gruppenrichtlinienverwaltungs-Editor (vereinfacht): Benutzerkonfiguration › Richtlinien › Administrative Vorlagen ›
## Systemsteuerung › Anpassung – die drei Bildschirmschoner-Richtlinien.
static func editor(os, gpo: String, fertig: Callable) -> FensterOSFenster:
	var g: Dictionary = Kundendomaene.aktiv.gpos[gpo]
	var sp: Dictionary = g["sperre"]
	var f := FensterAD._dialog(os, "Gruppenrichtlinienverwaltungs-Editor – %s" % gpo, 560.0)
	f.id = "gpo_editor"
	var v := f.inhalt
	v.add_child(FensterKonsolen._label("Benutzerkonfiguration › Richtlinien › Administrative Vorlagen › Systemsteuerung › Anpassung", 12, AKZENT, 520))
	var an := FensterAD._haken(v, "Bildschirmschoner aktivieren", sp.get("aktiv", false))
	var kw := FensterAD._haken(v, "Kennwortschutz des Bildschirmschoners verwenden", sp.get("kennwort", false))
	var zeit := FensterAD._feld(v, "Zeitlimit für Bildschirmschoner (Sekunden, 0 = nicht konfiguriert):")
	zeit.text = str(sp.get("sekunden", 0))
	v.add_child(FensterKonsolen._label("Die Einstellungen gelten nach der nächsten Anmeldung oder einem Gruppenrichtlinienupdate.", 11, FensterAD.TEXT, 520))
	var ok := FensterOSFenster.knopf("OK")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		if not zeit.text.strip_edges().is_valid_int() or int(zeit.text) < 0 or int(zeit.text) > 599940:
			os.meldung("Gruppenrichtlinienverwaltungs-Editor", "Zeitlimit: Bitte eine Zahl zwischen 0 und 599940 Sekunden eingeben.", "fehler")
			return
		Kundendomaene.aktiv.gpo_bildschirmsperre(gpo, an.button_pressed, kw.button_pressed, int(zeit.text))
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"aktiv": an, "kennwort": kw, "zeit": zeit, "ok": ok})
	FensterAD._zeigen(os, f)
	return f


static func _links(baum: Tree, eltern: TreeItem, ou: String) -> void:
	for n in Kundendomaene.aktiv.gpos:
		if Kundendomaene.aktiv.gpos[n]["ou"] == ou:
			var it := baum.create_item(eltern)
			it.set_text(0, "› " + n)
			it.set_metadata(0, "gpo:" + n)


## gpresult wie unter Windows: /s Computer /user Domäne\Name /r. Ohne den richtigen Computer gibt es keine RSoP-Daten.
static func gpresult(args: Array) -> String:
	var d: Kundendomaene = Kundendomaene.aktiv
	var low: Array = args.map(func(a): return str(a).to_lower())
	if not "/r" in low:
		return "GPRESULT [/S System [/U Benutzername [/P [Kennwort]]]] [/USER Zielbenutzer] /R\n\n  /S     Remotecomputer\n  /USER  Benutzer, dessen RSoP-Daten angezeigt werden\n  /R     Zusammenfassung der RSoP-Daten"
	var system := ""
	var sam := ""
	for i in low.size():
		if low[i] == "/s" and i + 1 < low.size():
			system = low[i + 1]
		if low[i] == "/user" and i + 1 < low.size():
			sam = str(low[i + 1]).get_slice("\\", 1) if "\\" in low[i + 1] else low[i + 1]
	if d == null:
		return "INFO: Der Benutzer hat keine RSoP-Daten."
	var b = d.finde(sam) if sam != "" else null
	if b == null:
		return "FEHLER: Der Benutzer \"%s\" wurde nicht gefunden." % sam if sam != "" else "INFO: Der Benutzer \"admin-pc\\techniker\" hat keine RSoP-Daten.\n(Der Admin-PC ist kein Mitglied der Domäne: /S Computer /USER Name angeben.)"
	if system == "" or system.to_upper() != str(b.get("pc", "")).to_upper():
		if Game.fall and Game.fall.has_method("gpresult"):
			Game.fall.gpresult(sam, false)
		return "INFO: Der Benutzer \"%s\\%s\" hat keine RSoP-Daten%s." % [Kundendomaene.NETBIOS.to_lower(), sam, "" if system == "" else " auf %s" % system.to_upper()]
	var ou: String = b.get("gp_ou", b["ou"])
	var dn := "CN=%s,%s,DC=kanzlei-berg,DC=local" % [b["anzeige"], "CN=Users" if ou == "Users" else "OU=" + ou]
	var ang: Array = b["gp_gpos"] if b.has("gp_gpos") else d.gpos_fuer(ou, b)
	var t := "\nFenster OS-Richtlinienergebnis (RSoP)\n\nBENUTZEREINSTELLUNGEN\n---------------------\n    %s\n" % dn
	t += "    Letzte Anwendung der Gruppenrichtlinie: %s\n    Gruppenrichtlinie wurde angewendet von: %s.%s\n    Computer: %s\n\n" % [b.get("gp_zeit", "22.12.2026 um 08:12:40"), Kundendomaene.DC, Kundendomaene.DOMAENE, str(b.get("pc", "")).to_upper()]
	t += "    Angewendete Gruppenrichtlinienobjekte\n    -------------------------------------\n"
	t += ("\n".join(ang.map(func(x): return "        " + x)) if not ang.is_empty() else "        Nicht zutreffend") + "\n\n"
	t += "    Die folgenden Gruppenrichtlinien wurden nicht angewendet, da sie herausgefiltert wurden\n    ---------------------------------------------------------------------------------------\n        Default Domain Policy\n            Filterung:  Nicht angewendet (Leer)\n"
	for n in d.gpos_fuer(ou):
		if not n in ang and d.gpos[n].has("filter") and not d.gpos[n]["filter"].is_empty():
			t += "        %s\n            Filterung:  Verweigert (Sicherheit)\n" % n
	t += "\n"
	t += "    Der Benutzer ist Mitglied der folgenden Sicherheitsgruppen\n    ----------------------------------------------------------\n        Domänen-Benutzer\n"
	for g in b.get("token", b["gruppen"]):  # Stand der Anmeldung (Token)
		t += "        %s\n" % g
	if Game.fall and Game.fall.has_method("gpresult"):
		Game.fall.gpresult(sam, true)
	return t
