class_name FensterDNS
extends RefCounted
## DNS-Manager (dnsmgmt.msc) für die Kundendomäne auf dem Admin-PC, wie unter Windows Server: Server SRV-DC01,
## Forward-Lookupzone kanzlei-berg.local mit allen Einträgen (Name, Typ, Daten), „Neuer Host (A)“,
## „Neuer Alias (CNAME)“, „Eigenschaften“ (Adresse bzw. Zielhost ändern) und „Löschen“ mit Rückfrage.
## Daten: Kundendomaene.aktiv.dns. Keine Koordinaten; Fenster im SubViewport von Fenster OS.

const AKZENT := Color(0.0, 0.37, 0.72)


static func oeffnen(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("DNS-Manager", "verwaltung")
	f.custom_minimum_size = Vector2(900, 460)
	if not FensterAD.erreichbar(os):
		f.inhalt.add_child(FensterKonsolen._label("Der DNS-Server %s (%s) konnte nicht kontaktiert werden.\n\nNetzwerkverbindung des Admin-PCs prüfen (VPN läuft über das Systemhaus-Netz)." % [Kundendomaene.DC, Kundendomaene.DC_IP], 13, FensterAD.TEXT, 820))
		return f
	var dns: KundenDNS = Kundendomaene.aktiv.dns
	var h := HSplitContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	f.inhalt.add_child(h)
	var baum := Tree.new()
	baum.custom_minimum_size = Vector2(230, 360)
	FensterKonsolen._hell(baum)
	h.add_child(baum)
	var w := baum.create_item()
	w.set_text(0, "DNS")
	var srv := baum.create_item(w)
	srv.set_text(0, Kundendomaene.DC)
	var fw := baum.create_item(srv)
	fw.set_text(0, "Forward-Lookupzonen")
	var zone := baum.create_item(fw)
	zone.set_text(0, KundenDNS.ZONE)
	var rv := baum.create_item(srv)
	rv.set_text(0, "Reverse-Lookupzonen")
	zone.select(0)
	var rechts := VBoxContainer.new()
	rechts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rechts.custom_minimum_size.x = 620
	h.add_child(rechts)
	rechts.add_child(FensterKonsolen._label("%s › Forward-Lookupzonen › %s" % [Kundendomaene.DC, KundenDNS.ZONE], 13, AKZENT))
	var alt := FensterKonsolen.tabellen_breite
	FensterKonsolen.tabellen_breite = 610.0
	var liste := FensterKonsolen._tabelle(["Name", "Typ", "Daten", "Zeitstempel"], [], [230, 90, 220, 70])
	FensterKonsolen.tabellen_breite = alt
	rechts.add_child(liste)
	var laden := func():
		liste.clear()
		var r := liste.create_item()
		for e in dns.eintraege:
			var it := liste.create_item(r)
			it.set_text(0, e["name"])
			it.set_text(1, {"A": "Host (A)", "CNAME": "Alias (CNAME)", "NS": "Namenserver (NS)", "SOA": "Autoritätsursprung (SOA)"}[e["typ"]])
			it.set_text(2, e["daten"])
			it.set_text(3, "statisch" if e["statisch"] else "dynamisch")
			it.set_metadata(0, e["name"])
	laden.call()
	f.set_meta("liste", liste)
	var gewaehlt := func() -> String:
		var it := liste.get_selected()
		return str(it.get_metadata(0)) if it != null else ""
	var k_a := FensterOSFenster.knopf("Neuer Host (A)")
	k_a.pressed.connect(func(): eintrag_dialog(os, "", "A", laden))
	var k_c := FensterOSFenster.knopf("Neuer Alias (CNAME)")
	k_c.pressed.connect(func(): eintrag_dialog(os, "", "CNAME", laden))
	var k_e := FensterOSFenster.knopf("Eigenschaften")
	k_e.pressed.connect(func():
		var s: String = gewaehlt.call()
		var e = dns.finde(s)
		if e != null and e["typ"] in ["A", "CNAME"]:
			eintrag_dialog(os, s, e["typ"], laden))
	var k_d := FensterOSFenster.knopf("Löschen")
	k_d.pressed.connect(func():
		var s: String = gewaehlt.call()
		var e = dns.finde(s)
		if e != null and e["typ"] in ["A", "CNAME"]:
			loeschen_dialog(os, s, laden))
	rechts.add_child(FensterKonsolen._knopfleiste([k_a, k_c, k_e, k_d]))
	if Game.fall and Game.fall.has_method("dns_geoeffnet"):
		Game.fall.dns_geoeffnet()
	return f


## Neuer Eintrag (kurz = "") oder Eigenschaften eines vorhandenen.
static func eintrag_dialog(os, kurz: String, typ: String, fertig: Callable) -> FensterOSFenster:
	var dns: KundenDNS = Kundendomaene.aktiv.dns
	var titel := ("Neuer Host" if typ == "A" else "Neuer Alias (CNAME)") if kurz == "" else "Eigenschaften von %s" % kurz
	var f := FensterAD._dialog(os, titel)
	f.id = "dns_eintrag"
	var v := f.inhalt
	var name := FensterAD._feld(v, "Name (bei Leer wird übergeordneter Domänenname verwendet):" if kurz == "" else "Hostname:")
	name.text = kurz
	name.editable = kurz == ""
	v.add_child(FensterKonsolen._label("Vollqualifizierter Domänenname (FQDN): <Name>.%s" % KundenDNS.ZONE, 12, AKZENT))
	var daten := FensterAD._feld(v, "IP-Adresse:" if typ == "A" else "Vollqualifizierter Domänenname (FQDN) für den Zielhost:")
	if kurz != "":
		daten.text = str(dns.finde(kurz)["daten"])
	var ok := FensterOSFenster.knopf("OK" if kurz != "" else ("Host hinzufügen" if typ == "A" else "OK"))
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		var fehler := dns.setzen(name.text, typ, daten.text)
		if fehler != "":
			os.meldung("DNS", fehler, "fehler")
			return
		f.schliessen()
		fertig.call())
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"name": name, "daten": daten, "ok": ok})
	FensterAD._zeigen(os, f)
	(daten if kurz != "" else name).grab_focus()
	return f


static func loeschen_dialog(os, kurz: String, fertig: Callable) -> FensterOSFenster:
	var f: FensterOSFenster = os.meldung("DNS", "Möchten Sie den Eintrag „%s“ vom Server löschen?" % kurz, "warnung")
	var leiste: HBoxContainer = f.inhalt.get_child(f.inhalt.get_child_count() - 1)
	var ja: Button = leiste.get_child(0)
	ja.text = "Ja"
	ja.pressed.connect(func():
		Kundendomaene.aktiv.dns.loeschen(kurz)
		fertig.call())
	var nein := FensterOSFenster.knopf("Nein")
	nein.pressed.connect(f.schliessen)
	leiste.add_child(nein)
	f.id = "dns_loeschen"
	f.reset_size()
	return f
