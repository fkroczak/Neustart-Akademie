class_name FensterWeb
extends RefCounted
## Intranet der Kundendomäne (Auftrag 4.24, Daten in `KundenWeb`): Seite im Weitblick Browser (Win+R
## „https://intranet.kanzlei-berg.local“) mit Zertifikatswarnung und Zertifikatsanzeige; Webserver-Manager
## für SRV-APP01 (Win+R „inetmgr“): Serverzertifikate (Domänenzertifikat erstellen, selbstsigniert erstellen)
## und Bindungen der Site „Intranet“ (https:443, Zertifikat zuweisen). Fall-Hooks: intranet_geoeffnet(status),
## zertifikat_angesehen(z), web_geaendert(art). Keine Koordinaten.

const TEXT := Color(0.1, 0.1, 0.12)
const AKZENT := Color(0.0, 0.37, 0.72)
const ROT := Color(0.75, 0.12, 0.1)


static func _web() -> KundenWeb:
	return Kundendomaene.aktiv.web if Kundendomaene.aktiv != null else null


static func _hook(name_: String, args: Array) -> void:
	if Game.fall and Game.fall.has_method(name_):
		Game.fall.callv(name_, args)


static func _zert_text(z: Dictionary) -> String:
	return "Ausgestellt für: %s\nAusgestellt von: %s\nGültig ab: %s\nGültig bis: %s%s" % [z["name"], z["aussteller"],
		KundenWeb.datum(int(z["ab"])), KundenWeb.datum(int(z["bis"])), "   (abgelaufen)" if int(z["bis"]) < 0 else ""]


## Weitblick Browser mit dem Intranet.
static func browser(os) -> FensterOSFenster:
	var w := _web()
	var f := FensterOSFenster.new("Weitblick Browser – " + KundenWeb.HOST, "netz")
	f.custom_minimum_size = Vector2(760, 380)
	var st := w.status()
	_hook("intranet_geoeffnet", [st])
	if st == "ok":
		f.text("Sicher  ·  https://%s" % KundenWeb.HOST, 12, Color(0.1, 0.5, 0.2))
		f.text("Intranet Kanzlei Berg", 20, AKZENT)
		f.text("Aktuelles · Fristenkalender · Formulare · Telefonliste")
		f.text("Willkommen! Die Fristen der KW 52 stehen im Kalender.", 13, Color(0.35, 0.35, 0.4))
	else:
		f.text("Nicht sicher  ·  https://%s" % KundenWeb.HOST, 12, ROT)
		f.text("Ihre Verbindung ist nicht privat", 20, ROT)
		f.text("Angreifer könnten versuchen, Ihre Daten von %s zu stehlen (z. B. Passwörter)." % KundenWeb.HOST)
		f.text(w.fehlercode(), 13, Color(0.35, 0.35, 0.4))
	var knoepfe: Array = []
	var anzeigen := FensterOSFenster.knopf("Zertifikat anzeigen")
	anzeigen.pressed.connect(func():
		Game.add_time(10)
		_hook("zertifikat_angesehen", [w.zert()])
		os.meldung("Zertifikat", _zert_text(w.zert()), "info"))
	knoepfe.append(anzeigen)
	if st != "ok":
		var weiter := FensterOSFenster.knopf("Erweitert – Weiter (unsicher)")
		weiter.pressed.connect(func():
			Game.add_time(5)
			_hook("web_geaendert", ["unsicher_weiter"])
			if Game.fall:
				Game.fall.log_event("Zertifikatswarnung übergangen („Weiter (unsicher)“)")
			f.schliessen())
		knoepfe.append(weiter)
	f.inhalt.add_child(FensterKonsolen._knopfleiste(knoepfe))
	return f


## Webserver-Manager (inetmgr) für SRV-APP01.
static func manager(os) -> FensterOSFenster:
	var w := _web()
	var f := FensterOSFenster.new("Webserver-Manager (\\\\%s)" % KundenAppServer.NAME, "verwaltung")
	f.custom_minimum_size = Vector2(900, 400)
	f.text("Serverzertifikate", 15, AKZENT)
	var zeilen := func() -> Array:
		var z: Array = []
		for i in w.zertifikate.size():
			var c: Dictionary = w.zertifikate[i]
			z.append([c["name"], c["aussteller"], KundenWeb.datum(int(c["bis"])) + (" (abgelaufen)" if int(c["bis"]) < 0 else ""), "https:443" if i == w.gebunden else ""])
		return z
	var t := FensterKonsolen._tabelle(["Ausgestellt für", "Ausgestellt von", "Ablaufdatum", "Gebunden an"], zeilen.call(), [230, 230, 170, 110])
	f.inhalt.add_child(t)
	var neu_fuellen := func():
		t.clear()
		var root := t.create_item()
		for z in zeilen.call():
			var it := t.create_item(root)
			for i in z.size():
				it.set_text(i, str(z[i]))
	var domaene := FensterOSFenster.knopf("Domänenzertifikat erstellen …")
	domaene.pressed.connect(func():
		Game.add_time(60)
		w.erstellen(false)
		if Game.fall:
			Game.fall.log_event("Domänenzertifikat für %s bei %s angefordert" % [KundenWeb.HOST, KundenWeb.CA])
		_hook("web_geaendert", ["domaene"])
		neu_fuellen.call())
	var selbst := FensterOSFenster.knopf("Selbstsigniertes Zertifikat erstellen …")
	selbst.pressed.connect(func():
		Game.add_time(30)
		w.erstellen(true)
		if Game.fall:
			Game.fall.log_event("Selbstsigniertes Zertifikat erstellt")
		_hook("web_geaendert", ["selbst"])
		neu_fuellen.call())
	var binden := FensterOSFenster.knopf("An https:443 binden")
	binden.pressed.connect(func():
		var it := t.get_selected()
		if it == null:
			return
		var idx := it.get_index()
		w.gebunden = idx
		Game.add_time(20)
		if Game.fall:
			Game.fall.log_event("Bindung https:443 der Site „Intranet“: %s von %s" % [w.zertifikate[idx]["name"], w.zertifikate[idx]["aussteller"]])
		_hook("web_geaendert", ["binden"])
		neu_fuellen.call())
	f.inhalt.add_child(FensterKonsolen._knopfleiste([domaene, selbst, binden]))
	f.text("Site „Intranet“ · Bindungen: http:80 (Weiterleitung), https:443 · Hostname %s" % KundenWeb.HOST, 12, Color(0.35, 0.35, 0.4))
	f.set_meta("liste", t)
	return f
