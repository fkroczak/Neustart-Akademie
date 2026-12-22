class_name FensterServer
extends RefCounted
## Konsolen für Server der Kundendomäne vom Admin-PC aus, wie unter Windows mit /computer=: Ereignisanzeige von
## SRV-DC01 mit dem Sicherheitsprotokoll (eventvwr.msc /computer=SRV-DC01: 4740 Konto gesperrt, 4771 Kerberos)
## und Dienste von SRV-APP01 (services.msc /computer=SRV-APP01: „Anmelden als“, Starten, letzter Fehler).
## Daten aus `KundenAppServer` (Auftrag 4.13). Keine Koordinaten.

const TEXT := Color(0.1, 0.1, 0.12)
const AKZENT := Color(0.0, 0.37, 0.72)


static func registrieren(os) -> void:
	os.app_fabriken["srvevt"] = func(o): return ereignisse_dc(o)
	os.app_fabriken["srvdienste"] = func(o): return dienste_app(o)


static func _app() -> KundenAppServer:
	return Kundendomaene.aktiv.app if Kundendomaene.aktiv != null else null


## eventvwr.msc /computer=SRV-DC01: Sicherheitsprotokoll des Domänencontrollers.
static func ereignisse_dc(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Ereignisanzeige (\\\\%s)" % Kundendomaene.DC, "verwaltung")
	f.custom_minimum_size = Vector2(980, 420)
	var app := _app()
	var liste: Array = app.dc_ereignisse if app else []
	f.inhalt.add_child(FensterKonsolen._label("Fenster-Protokolle › Sicherheit – %d Ereignisse" % liste.size(), 13, AKZENT))
	var zeilen: Array = []
	for i in range(liste.size() - 1, -1, -1):
		zeilen.append(liste[i])
	var t := FensterKonsolen._tabelle(["Schlüsselwörter", "Datum und Uhrzeit", "Quelle", "Ereignis-ID", "Beschreibung"], zeilen, [150, 140, 190, 80, 380])
	f.inhalt.add_child(t)
	var detail := FensterKonsolen._label("Ereignis wählen, um die Details zu sehen.", 12, TEXT, 940)
	detail.custom_minimum_size.y = 40
	f.inhalt.add_child(detail)
	t.item_selected.connect(func():
		var it := t.get_selected()
		detail.text = "Ereignis %s · %s\n%s" % [it.get_text(3), it.get_text(1), it.get_text(4)]
		if it.get_text(3) == "4740" and Game.fall and Game.fall.has_method("sperrquelle_gelesen"):
			Game.fall.sperrquelle_gelesen(it.get_text(4)))
	f.set_meta("liste", t)
	f.set_meta("detail", detail)
	Game.add_time(20)
	if Game.fall and Game.fall.has_method("dc_ereignisse_angezeigt"):
		Game.fall.dc_ereignisse_angezeigt()
	return f


## services.msc /computer=SRV-APP01: Dienste des Anwendungsservers mit „Anmelden als“.
static func dienste_app(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Dienste (\\\\%s)" % KundenAppServer.NAME, "zahnrad")
	f.custom_minimum_size = Vector2(980, 400)
	var app := _app()
	var t := FensterKonsolen._tabelle(["Name", "Beschreibung", "Status", "Starttyp", "Anmelden als"], app.dienst_zeilen(), [170, 330, 120, 130, 190])
	var fehler := FensterKonsolen._label("", 12, Color(0.7, 0.15, 0.1), 940)
	var neu_laden := func():
		var zeilen: Array = app.dienst_zeilen()
		var i := 0
		for it in t.get_root().get_children():
			for c in 5:
				it.set_text(c, str(zeilen[i][c]))
			i += 1
		fehler.text = ("Letzter Fehler von „%s“: %s" % [KundenAppServer.DIENST, app.letzter_fehler]) if app.letzter_fehler != "" else ""
	var k_s := FensterOSFenster.knopf("Starten")
	k_s.pressed.connect(func():
		app.starten()
		neu_laden.call())
	var k_a := FensterOSFenster.knopf("Eigenschaften: Anmelden")
	k_a.custom_minimum_size.x = 200
	k_a.pressed.connect(func(): anmelden_dialog(os, neu_laden))
	f.inhalt.add_child(FensterKonsolen._knopfleiste([k_s, k_a]))
	f.inhalt.add_child(t)
	f.inhalt.add_child(fehler)
	neu_laden.call()
	f.set_meta("liste", t)
	f.set_meta("fehler", fehler)
	f.set_meta("starten", k_s)
	f.set_meta("anmelden", k_a)
	Game.add_time(15)
	if Game.fall and Game.fall.has_method("dienste_angezeigt"):
		Game.fall.dienste_angezeigt()
	return f


## Eigenschaften > Anmelden: Konto und Kennwort, unter dem der Dienst läuft.
static func anmelden_dialog(os, fertig: Callable) -> FensterOSFenster:
	var app := _app()
	var f := FensterAD._dialog(os, "Eigenschaften von %s (%s) – Anmelden" % [KundenAppServer.DIENST, KundenAppServer.NAME], 520.0)
	f.id = "srv_anmelden"
	var v := f.inhalt
	v.add_child(FensterKonsolen._label("Anmelden als:", 12))
	var konten := OptionButton.new()
	konten.add_item(KundenAppServer.SYSTEM)
	for b in Kundendomaene.aktiv.benutzer:
		if b["aktiviert"]:
			konten.add_item("%s\\%s" % [Kundendomaene.NETBIOS, b["sam"]])
	for i in konten.item_count:
		if konten.get_item_text(i).ends_with("\\" + app.konto):
			konten.select(i)
	v.add_child(konten)
	var kw := FensterAD._feld(v, "Kennwort:", true)
	var kw2 := FensterAD._feld(v, "Kennwort bestätigen:", true)
	var info := FensterKonsolen._label("", 12, Color(0.7, 0.15, 0.1), 480)
	var sam := func() -> String:
		var t := konten.get_item_text(konten.selected)
		return KundenAppServer.SYSTEM if t == KundenAppServer.SYSTEM else t.get_slice("\\", 1)
	var ok := FensterOSFenster.knopf("Übernehmen", true)
	ok.pressed.connect(func():
		var s: String = sam.call()
		if s != KundenAppServer.SYSTEM and kw.text != kw2.text:
			info.text = "Die Kennwörter stimmen nicht überein."
			return
		app.anmelden_setzen(s, kw.text)
		f.schliessen()
		fertig.call())
	var selbst := FensterOSFenster.knopf("Herrn Kaiser sein Kennwort eintippen lassen")
	selbst.custom_minimum_size.x = 280
	selbst.pressed.connect(func():
		app.anmelden_setzen(sam.call(), "*selbst*")
		if Game.fall and Game.fall.has_method("kennwort_selbst"):
			Game.fall.kennwort_selbst(sam.call())
		f.schliessen()
		fertig.call())
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	v.add_child(info)
	v.add_child(FensterKonsolen._knopfleiste([ok, selbst, ab]))
	f.set_meta("felder", {"konten": konten, "kw": kw, "kw2": kw2, "ok": ok, "selbst": selbst, "info": info})
	FensterAD._zeigen(os, f)
	return f
