class_name FensterMailDns
extends RefCounted
## Maildomänen der Kanzlei (4.33): Seite „Domänen“ im Wolke 365 Admin Center (Domänen mit Status, „DNS-Einträge
## prüfen“ gegen `KundenMailDns.SOLL`, Testmail von extern an die neue Domäne, Testmail nach extern mit SPF-Ergebnis)
## und die DNS-Verwaltung des fiktiven Registrars „Domainhafen“ im Weitblick Browser (Win+R `dns.domainhafen.de`:
## Einträge hinzufügen, bearbeiten, löschen). Daten: Kundendomaene.aktiv.maildns, sonst nur kanzlei-berg.de.
## Fall-Hooks `domaenen_geprueft()`, `maildns_testmail()`. Keine Koordinaten; Fenster im SubViewport.

const NEUE_ADRESSE := "k.berg@berg-partner.de"


static func seite(os, f: FensterOSFenster, box: VBoxContainer, w: KundenWolke, zeigen: Callable) -> void:
	box.add_child(FensterKonsolen._label("Domänen", 16))
	var z: KundenMailDns = Kundendomaene.aktiv.maildns
	var zeilen: Array = [[KundenWolke.MANDANT, "Standard", "Fehlerfrei"]]
	if z != null:
		zeilen.append([KundenMailDns.DOMAIN, "", "Fehlerfrei" if z.alles_ok() else ("Nicht überprüft" if not z.verifiziert() else "Fehlende oder falsche DNS-Einträge")])
	var t := FensterWolke._tabelle(["Domänenname", "", "Status"], zeilen, [260, 110, 330])
	t.custom_minimum_size = Vector2(0, 80)
	for it in t.get_root().get_children():
		if it.get_text(2) != "Fehlerfrei":
			it.set_custom_color(2, Color(0.7, 0.3, 0.0))
	box.add_child(t)
	if z == null:
		return
	var erg := FensterKonsolen._label("", 12, FensterAD.TEXT, 700)
	var k_p := FensterOSFenster.knopf("DNS-Einträge prüfen")
	k_p.pressed.connect(func():
		Game.add_time(20)
		var s := "Erforderliche Einträge für %s (beim DNS-Anbieter anlegen):\n" % KundenMailDns.DOMAIN
		for r in z.pruefen():
			s += "  %-6s %-13s %s\n         Status: %s\n" % [r[0], r[1], r[2], r[3]]
		if not z.verifiziert():
			s += "\nDomäne nicht mehr überprüft: TXT %s fehlt." % KundenMailDns.VERIFIZIERUNG
		erg.text = s
		if Game.fall and Game.fall.has_method("domaenen_geprueft"):
			Game.fall.domaenen_geprueft(z.alles_ok()))
	var k_in := FensterOSFenster.knopf("Testmail von extern")
	k_in.pressed.connect(func():
		erg.text = testmail_rein(w, z))
	var k_out := FensterOSFenster.knopf("Testmail nach extern")
	k_out.pressed.connect(func():
		erg.text = testmail_raus(z))
	box.add_child(FensterKonsolen._knopfleiste([k_p, k_in, k_out]))
	box.add_child(erg)
	f.set_meta("domaenen", {"pruefen": k_p, "rein": k_in, "raus": k_out, "ergebnis": erg})


## Mail eines externen Absenders an die neue Adresse: wohin sein Server zustellt, entscheidet der MX (mit TTL).
static func testmail_rein(w: KundenWolke, z: KundenMailDns) -> String:
	Game.add_time(60)
	var ziel := z.mx_effektiv()
	var t := ""
	var ok := false
	if ziel == KundenMailDns.MX_WOLKE:
		var an := w.alias_zu(NEUE_ADRESSE)
		ok = an != ""
		t = "Zugestellt an %s (zusätzliche Adresse %s) über %s." % [an, NEUE_ADRESSE, ziel] if ok else "Unzustellbar: 550 5.1.10 Empfänger nicht gefunden (%s)." % NEUE_ADRESSE
	elif ziel == KundenMailDns.MX_ALT:
		t = "Unzustellbar: 550 5.1.1 <%s> mailbox unavailable – Antwort von %s (Vertrag beim alten Anbieter gekündigt)." % [NEUE_ADRESSE, ziel]
	elif ziel == "":
		t = "Unzustellbar: Für %s gibt es keinen MX-Eintrag (DNS-Fehler beim Absender)." % KundenMailDns.DOMAIN
	else:
		t = "Unzustellbar: Verbindung zu %s fehlgeschlagen (Host nicht gefunden)." % ziel
	if z.mx_rest() > 0:
		t += "\nHinweis: Der Absender nutzt noch die zwischengespeicherte DNS-Antwort (TTL, noch etwa %d s)." % z.mx_rest()
	if Game.fall:
		Game.fall.log_event("Testmail von extern an %s: %s" % [NEUE_ADRESSE, "zugestellt" if ok else "unzustellbar"])
		if Game.fall.has_method("maildns_testmail"):
			Game.fall.maildns_testmail("rein", ok)
	return t


## Mail von info@berg-partner.de an ein externes Testpostfach: SPF-Ergebnis beim Empfänger.
static func testmail_raus(z: KundenMailDns) -> String:
	Game.add_time(60)
	var spf := z.spf_ergebnis()
	var t := "Gesendet an testpostfach@pruefdienst-mail.de.\nBeim Empfänger: Received-SPF: %s (%s)\n" % [spf, KundenMailDns.DOMAIN]
	match spf:
		"pass":
			t += "Zugestellt im Posteingang."
		"fail":
			t += "Absender nicht erlaubt (Wolke 365 steht nicht im SPF-Eintrag): im Spam-Ordner gelandet."
		"permerror":
			t += "Mehr als ein SPF-Eintrag für die Domäne – Prüfung ungültig: im Spam-Ordner gelandet."
		_:
			t += "Kein SPF-Eintrag: als verdächtig markiert."
	if Game.fall:
		Game.fall.log_event("Testmail nach extern: SPF %s" % spf)
		if Game.fall.has_method("maildns_testmail"):
			Game.fall.maildns_testmail("raus", spf == "pass")
	return t


## DNS-Verwaltung beim Registrar (Weitblick Browser).
static func registrar(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Weitblick Browser – dns.domainhafen.de", "netz")
	f.custom_minimum_size = Vector2(980, 480)
	if not FensterAD.erreichbar(os):
		f.inhalt.add_child(FensterKonsolen._label("Hmm … diese Seite ist nicht erreichbar.\n\nÜberprüfen Sie die Netzwerkverbindung.", 14, FensterAD.TEXT, 900))
		return f
	var z: KundenMailDns = Kundendomaene.aktiv.maildns
	f.inhalt.add_child(FensterKonsolen._label("Domainhafen · Kundenbereich Kanzlei Berg · DNS-Verwaltung für %s" % KundenMailDns.DOMAIN, 13, FensterWolke.AKZENT))
	f.inhalt.add_child(FensterKonsolen._label("Änderungen sind sofort auf den Nameservern ns1/ns2.domainhafen.de aktiv. Andere Server übernehmen sie erst nach Ablauf der TTL.", 12, FensterAD.TEXT, 940))
	var box := VBoxContainer.new()
	f.inhalt.add_child(box)
	var zustand := {}
	var zeigen := func():
		var neu_zeigen: Callable = zustand["zeigen"]
		for c in box.get_children():
			box.remove_child(c)
			c.queue_free()
		_liste(os, f, box, z, neu_zeigen)
	zustand["zeigen"] = zeigen
	zeigen.call()
	f.set_meta("zeigen", zeigen)
	Game.add_time(20)
	if Game.fall:
		Game.fall.log_event("Domainhafen DNS-Verwaltung geöffnet")
		if Game.fall.has_method("registrar_geoeffnet"):
			Game.fall.registrar_geoeffnet()
	return f


static func _liste(os, f: FensterOSFenster, box: VBoxContainer, z: KundenMailDns, zeigen: Callable) -> void:
	var zeilen: Array = []
	for e in z.eintraege:
		zeilen.append([e["typ"], e["name"], str(e["prio"]) if e["typ"] == "MX" else "", e["wert"], str(e["ttl"])])
	var alt := FensterKonsolen.tabellen_breite
	FensterKonsolen.tabellen_breite = 940.0
	var t := FensterKonsolen._tabelle(["Typ", "Name", "Priorität", "Wert", "TTL"], zeilen, [80, 130, 80, 560, 70])
	FensterKonsolen.tabellen_breite = alt
	t.custom_minimum_size = Vector2(0, 230)
	var i := 0
	for it in t.get_root().get_children():
		it.set_metadata(0, i)
		i += 1
	box.add_child(t)
	f.set_meta("liste", t)
	var gewaehlt := func() -> int:
		var it := t.get_selected()
		return int(it.get_metadata(0)) if it != null else -1
	var k_neu := FensterOSFenster.knopf("Eintrag hinzufügen")
	k_neu.pressed.connect(func(): dialog(os, z, -1, zeigen))
	var k_b := FensterOSFenster.knopf("Bearbeiten")
	k_b.pressed.connect(func():
		var n: int = gewaehlt.call()
		if n >= 0:
			dialog(os, z, n, zeigen))
	var k_l := FensterOSFenster.knopf("Löschen")
	k_l.pressed.connect(func():
		var n: int = gewaehlt.call()
		if n >= 0:
			z.loeschen(n)
			zeigen.call())
	box.add_child(FensterKonsolen._knopfleiste([k_neu, k_b, k_l]))
	f.set_meta("felder", {"liste": t, "neu": k_neu, "bearbeiten": k_b, "loeschen": k_l})


## Dialog „Eintrag hinzufügen“ (i < 0) bzw. „Eintrag bearbeiten“.
static func dialog(os, z: KundenMailDns, i: int, fertig: Callable) -> FensterOSFenster:
	var f := FensterAD._dialog(os, "Eintrag bearbeiten" if i >= 0 else "Eintrag hinzufügen", 560.0)
	f.id = "maildns_eintrag"
	var v := f.inhalt
	var typ := OptionButton.new()
	for t in KundenMailDns.TYPEN:
		typ.add_item(t)
	var name := LineEdit.new()
	if i >= 0:
		var e: Dictionary = z.eintraege[i]
		typ.select(KundenMailDns.TYPEN.find(e["typ"]))
		typ.disabled = true
		v.add_child(FensterKonsolen._label("%s · %s" % [e["typ"], e["name"]], 13, FensterWolke.AKZENT))
	else:
		v.add_child(FensterKonsolen._label("Typ:", 12))
		v.add_child(typ)
		name = FensterAD._feld(v, "Name (@ = %s):" % KundenMailDns.DOMAIN)
		name.text = "@"
	var wert := FensterAD._feld(v, "Wert:")
	wert.custom_minimum_size = Vector2(520, 28)
	var prio := FensterAD._feld(v, "Priorität (nur MX):")
	if i >= 0:
		wert.text = z.eintraege[i]["wert"]
		prio.text = str(z.eintraege[i]["prio"])
	else:
		prio.text = "0"
	var hinweis := FensterKonsolen._label("", 12, Color(0.7, 0.2, 0.1), 520)
	v.add_child(hinweis)
	var ok := FensterOSFenster.knopf("Speichern")
	ok.pressed.connect(func():
		if i >= 0:
			z.aendern(i, wert.text, int(prio.text))
		else:
			var fehler := z.hinzufuegen(typ.get_item_text(typ.selected), name.text, wert.text, int(prio.text))
			if fehler != "":
				hinweis.text = fehler
				return
		f.schliessen()
		fertig.call())
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"typ": typ, "name": name, "wert": wert, "prio": prio, "ok": ok, "hinweis": hinweis})
	FensterAD._zeigen(os, f)
	return f
