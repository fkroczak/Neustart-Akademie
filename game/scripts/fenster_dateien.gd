class_name FensterDateien
extends RefCounted
## Datei-Explorer für die Freigabe \\SRV-DC01\Ablage (Win+R „\\srv-dc01\ablage“, Auftrag 4.15): Ordner und Dateien,
## Datei öffnen (Vorschau), „Eigenschaften > Vorgängerversionen“ mit den Schattenkopien: Version öffnen und einzelne
## Dateien zurückkopieren oder den ganzen Ordner wiederherstellen. Aufbau wie im Windows-Explorer.
## Daten: Kundendomaene.aktiv.dateien. Keine Koordinaten; Fenster im SubViewport.

const AKZENT := Color(0.0, 0.37, 0.72)


static func registrieren(os) -> void:
	os.app_fabriken["ablage"] = func(o): return oeffnen(o)


static func _k() -> KundenDateien:
	return Kundendomaene.aktiv.dateien if Kundendomaene.aktiv else null


static func oeffnen(os, start := "") -> FensterOSFenster:
	var f := FensterOSFenster.new("Ablage (\\\\SRV-DC01) – Datei-Explorer", "ordner")
	f.custom_minimum_size = Vector2(820, 440)
	var k := _k()
	if k == null or not FensterAD.erreichbar(os):
		f.inhalt.add_child(FensterKonsolen._label("Auf \\\\SRV-DC01\\Ablage kann nicht zugegriffen werden.\nFehlercode: 0x80070035 – Der Netzwerkpfad wurde nicht gefunden.", 14, FensterAD.TEXT, 760))
		return f
	var pfad := FensterKonsolen._label("", 13, AKZENT)
	f.inhalt.add_child(pfad)
	var box := VBoxContainer.new()
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	f.inhalt.add_child(box)
	var zustand := {"ordner": start}
	var zeigen := func():
		var neu_zeigen: Callable = zustand["zeigen"]
		for c in box.get_children():
			box.remove_child(c)
			c.queue_free()
		var o: String = zustand["ordner"]
		pfad.text = KundenDateien.pfad(o)
		var zeilen: Array = []
		if o == "":
			for n in k.ordner:
				zeilen.append([n, "22.12.2026 08:55" if n == "Verwaltung" else "14.11.2026 09:00", "Dateiordner", ""])
		else:
			for d in k.dateien(o):
				zeilen.append([d[0], d[1], "Tabelle" if str(d[0]).ends_with(".xlsx") else "Dokument", "%d KB" % d[3]])
		var t := FensterKonsolen._tabelle(["Name", "Änderungsdatum", "Typ", "Größe"], zeilen, [300, 170, 140, 90])
		t.custom_minimum_size = Vector2(0, 260)
		box.add_child(t)
		f.set_meta("liste", t)
		var k_auf := FensterOSFenster.knopf("Öffnen")
		k_auf.pressed.connect(func():
			var it := t.get_selected()
			if it == null:
				return
			if o == "":
				zustand["ordner"] = it.get_text(0)
				neu_zeigen.call()
			else:
				datei_zeigen(os, o, k.finde(o, it.get_text(0))))
		var k_hoch := FensterOSFenster.knopf("Nach oben")
		k_hoch.pressed.connect(func():
			zustand["ordner"] = ""
			neu_zeigen.call())
		var k_v := FensterOSFenster.knopf("Eigenschaften > Vorgängerversionen")
		k_v.pressed.connect(func():
			var ziel := o
			if o == "":
				var it := t.get_selected()
				if it == null:
					return
				ziel = it.get_text(0)
			vorgaenger(os, ziel, neu_zeigen))
		box.add_child(FensterKonsolen._knopfleiste([k_auf, k_hoch, k_v]))
		box.add_child(FensterKonsolen._label("%d Elemente" % zeilen.size(), 12, FensterAD.TEXT))
	zustand["zeigen"] = zeigen
	f.set_meta("zustand", zustand)
	f.set_meta("zeigen", zeigen)
	zeigen.call()
	Game.add_time(10)
	return f


## Datei „öffnen“: Vorschau des Inhalts. Fall-Hook datei_geoeffnet(Ordner, Name, Änderungsdatum).
static func datei_zeigen(os, o: String, d) -> void:
	if d == null:
		return
	Game.add_time(20)
	os.meldung(str(d[0]), "%s\n\nZuletzt geändert: %s von %s" % [d[4], d[1], d[2]], "info")
	if Game.fall and Game.fall.has_method("datei_geoeffnet"):
		Game.fall.datei_geoeffnet(o, str(d[0]), str(d[1]))


static func vorgaenger(os, o: String, fertig: Callable) -> FensterOSFenster:
	var k := _k()
	var f := FensterAD._dialog(os, "Eigenschaften von %s – Vorgängerversionen" % o, 560.0)
	f.id = "vorgaenger"
	var v := f.inhalt
	v.add_child(FensterKonsolen._label("Vorgängerversionen stammen aus Schattenkopien, die auf dem Server automatisch erstellt werden (täglich 07:00 und 12:00).", 12, FensterAD.TEXT, 520))
	var z: Array = []
	for ver in k.versionen:
		z.append([o, ver["zeit"]])
	var t := FensterKonsolen._tabelle(["Name", "Änderungsdatum"], z, [260, 240])
	t.custom_minimum_size = Vector2(0, 150)
	v.add_child(t)
	var zeit_von := func() -> String:
		var it := t.get_selected()
		return it.get_text(1) if it != null else ""
	var k_o := FensterOSFenster.knopf("Öffnen")
	k_o.pressed.connect(func():
		var zt: String = zeit_von.call()
		if zt != "":
			version_oeffnen(os, o, zt, fertig))
	var k_w := FensterOSFenster.knopf("Wiederherstellen …")
	k_w.pressed.connect(func():
		var zt: String = zeit_von.call()
		if zt != "":
			_zuruecksetzen_fragen(os, o, zt, f, fertig))
	var k_s := FensterOSFenster.knopf("Schließen")
	k_s.pressed.connect(f.schliessen)
	v.add_child(FensterKonsolen._knopfleiste([k_o, k_w, k_s]))
	f.set_meta("liste", t)
	f.set_meta("felder", {"oeffnen": k_o, "wiederherstellen": k_w})
	FensterAD._zeigen(os, f)
	Game.add_time(15)
	if Game.fall and Game.fall.has_method("vorgaenger_angesehen"):
		Game.fall.vorgaenger_angesehen(o)
	return f


static func _zuruecksetzen_fragen(os, o: String, zeit: String, dlg: FensterOSFenster, fertig: Callable) -> void:
	var m: FensterOSFenster = os.meldung("Vorgängerversion wiederherstellen", "Den Ordner „%s“ auf den Stand vom %s zurücksetzen?\n\nDie aktuelle Version des Ordners wird ersetzt. Änderungen, die danach gemacht wurden, gehen verloren – auch die von Kollegen." % [o, zeit], "warnung")
	m.id = "vorgaenger_frage"
	var leiste: HBoxContainer = m.inhalt.get_child(m.inhalt.get_child_count() - 1)
	var ja: Button = leiste.get_child(0)
	ja.text = "Wiederherstellen"
	ja.pressed.connect(func():
		_k().ordner_zuruecksetzen(zeit, o)
		dlg.schliessen()
		fertig.call())
	var nein := FensterOSFenster.knopf("Abbrechen")
	nein.pressed.connect(m.schliessen)
	leiste.add_child(nein)
	m.reset_size()


## Ordneransicht einer Schattenkopie (nur lesen): Dateien öffnen oder in den aktuellen Ordner kopieren.
static func version_oeffnen(os, o: String, zeit: String, fertig: Callable) -> FensterOSFenster:
	var k := _k()
	var v := k.version(zeit)
	var f := FensterAD._dialog(os, "%s (%s)" % [o, zeit], 640.0)
	f.id = "version"
	f.inhalt.add_child(FensterKonsolen._label("%s · Vorgängerversion vom %s (schreibgeschützt)" % [KundenDateien.pfad(o), zeit], 12, AKZENT, 600))
	var z: Array = []
	for d in v["ordner"].get(o, []):
		z.append([d[0], d[1], "%d KB" % d[3]])
	var t := FensterKonsolen._tabelle(["Name", "Änderungsdatum", "Größe"], z, [300, 180, 90])
	t.custom_minimum_size = Vector2(0, 160)
	f.inhalt.add_child(t)
	var erg := FensterKonsolen._label("", 12, Color(0.1, 0.45, 0.15), 600)
	var k_o := FensterOSFenster.knopf("Öffnen")
	k_o.pressed.connect(func():
		var it := t.get_selected()
		if it == null:
			return
		for d in v["ordner"].get(o, []):
			if d[0] == it.get_text(0):
				Game.add_time(20)
				os.meldung("%s (%s)" % [d[0], zeit], "%s\n\nZuletzt geändert: %s von %s" % [d[4], d[1], d[2]], "info"))
	var k_c := FensterOSFenster.knopf("Kopieren nach „%s“" % o)
	k_c.pressed.connect(func():
		var it := t.get_selected()
		if it == null:
			return
		var fehler := k.kopieren(zeit, o, it.get_text(0))
		erg.text = fehler if fehler != "" else "„%s“ nach %s kopiert." % [it.get_text(0), KundenDateien.pfad(o)]
		fertig.call())
	var k_s := FensterOSFenster.knopf("Schließen")
	k_s.pressed.connect(f.schliessen)
	f.inhalt.add_child(FensterKonsolen._knopfleiste([k_o, k_c, k_s]))
	f.inhalt.add_child(erg)
	f.set_meta("liste", t)
	f.set_meta("felder", {"oeffnen": k_o, "kopieren": k_c, "ergebnis": erg})
	FensterAD._zeigen(os, f)
	Game.add_time(10)
	if Game.fall and Game.fall.has_method("version_geoeffnet"):
		Game.fall.version_geoeffnet(o, zeit)
	return f
