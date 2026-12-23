class_name FensterProxy
extends RefCounted
## Fenster OS: Weitblick Browser mit der Seite des Teilehändlers (Win+R „www.teilekontor.de“) und Internetoptionen
## (inetcpl.cpl > Verbindungen > LAN-Einstellungen: Automatische Suche, Proxyserver mit Adresse und Port), 5.13.
## Der Browser geht über den Proxy des PCs (`OfficePC.proxy_an`, `proxy_adr`); ein Proxy, den es nicht gibt, ergibt
## ERR_PROXY_CONNECTION_FAILED, obwohl ping und nslookup funktionieren. Fall-Hooks: browser_geoeffnet(ok, fehler),
## proxy_gelesen(an, adr), proxy_geaendert(an, adr, auto). Keine Koordinaten.

const TEXT := Color(0.1, 0.1, 0.12)
const ROT := Color(0.75, 0.12, 0.1)
const HOST := "www.teilekontor.de"
const PROXY_ERREICHBAR := []   ## Proxyserver, die im Werkstattnetz antworten (keiner)


static func registrieren(os) -> void:
	os.app_fabriken["weitblick"] = func(o): return browser(o)
	os.app_fabriken["inetcpl"] = func(o): return internetoptionen(o)


static func _hook(name_: String, args: Array) -> void:
	if Game.fall and Game.fall.has_method(name_):
		Game.fall.callv(name_, args)


## Fehlertext des Browsers, "" = Seite lädt.
static func fehler(pc) -> String:
	if pc == null:
		return "ERR_INTERNET_DISCONNECTED"
	if pc.get("proxy_an") == true and not str(pc.get("proxy_adr")) in PROXY_ERREICHBAR:
		return "ERR_PROXY_CONNECTION_FAILED"
	var d := FensterCmd.ip_daten(pc)
	if d.get("art", "") != "dhcp" and not d.has("ip"):
		return "ERR_INTERNET_DISCONNECTED"
	var r := FensterCmd._ziel(HOST, d)
	if r.is_empty():
		return "ERR_NAME_NOT_RESOLVED"
	if not FensterCmd.gateway_ok(d) or not Game.net.uplink_ok() or Game.net.sturm():
		return "ERR_CONNECTION_TIMED_OUT"
	return ""


static func browser(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Weitblick Browser – " + HOST, "netz")
	f.id = "weitblick"
	f.custom_minimum_size = Vector2(740, 340)
	Game.add_time(5, "netz")
	var fe := fehler(os.pc)
	_hook("browser_geoeffnet", [fe == "", fe])
	f.text("https://%s" % HOST, 12, Color(0.35, 0.35, 0.4))
	if fe == "":
		f.text("Teilekontor – Ersatzteile für Werkstätten", 20, FensterKonsolen.AKZENT)
		f.text("Netzteile · Lüfter · Kabel · Speicher · Werkzeug")
		f.text("Ihr Werkstattkonto: 3 offene Bestellungen, Lieferung morgen bis 10 Uhr.", 13, Color(0.35, 0.35, 0.4))
	elif fe == "ERR_PROXY_CONNECTION_FAILED":
		f.text("Keine Internetverbindung", 20, ROT)
		f.text("Mit dem Proxyserver stimmt etwas nicht oder die Adresse ist falsch.")
		f.text("Versuchen Sie Folgendes: den Systemadministrator kontaktieren, die Proxyadresse überprüfen.", 13, Color(0.35, 0.35, 0.4))
		f.text(fe, 13, Color(0.35, 0.35, 0.4))
	else:
		f.text("Diese Seite ist nicht erreichbar", 20, ROT)
		f.text(fe, 13, Color(0.35, 0.35, 0.4))
	var neu := FensterOSFenster.knopf("Neu laden")
	neu.pressed.connect(func():
		var pos := f.position
		f.schliessen()
		var n: FensterOSFenster = os.starten("weitblick")
		if n:
			n.position = pos)
	f.inhalt.add_child(FensterKonsolen._knopfleiste([neu]))
	f.set_meta("felder", {"neu": neu, "fehler": fe})
	return f


## Internetoptionen > Verbindungen > LAN-Einstellungen.
static func internetoptionen(os) -> FensterOSFenster:
	var pc = os.pc
	var f := FensterOSFenster.new("Internetoptionen – Einstellungen für lokales Netzwerk (LAN)", "netz")
	f.id = "inetcpl"
	f.custom_minimum_size = Vector2(560, 0)
	Game.add_time(10, "netz")
	var p_an: bool = pc != null and pc.get("proxy_an") == true
	var p_adr: String = str(pc.get("proxy_adr")) if pc != null and pc.get("proxy_adr") != null else ""
	var p_auto: bool = pc == null or pc.get("proxy_auto") != false
	_hook("proxy_gelesen", [p_an, p_adr])
	f.text("Verbindungen > LAN-Einstellungen", 15, FensterKonsolen.AKZENT)
	f.text("Automatische Konfiguration", 13, TEXT)
	var auto := _cb("Automatische Suche der Einstellungen", p_auto)
	f.inhalt.add_child(auto)
	f.text("Proxyserver", 13, TEXT)
	var an := _cb("Proxyserver für LAN verwenden (diese Einstellungen gelten nicht für VPN- oder Einwählverbindungen)", p_an)
	f.inhalt.add_child(an)
	var teile := p_adr.split(":")
	var z := HBoxContainer.new()
	z.add_child(FensterKonsolen._label("   Adresse:", 13, TEXT, 90))
	var adr := _edit(teile[0] if teile.size() > 0 else "")
	adr.custom_minimum_size.x = 200
	z.add_child(adr)
	z.add_child(FensterKonsolen._label("   Port:", 13, TEXT, 60))
	var port := _edit(teile[1] if teile.size() > 1 else "")
	port.custom_minimum_size.x = 80
	z.add_child(port)
	f.inhalt.add_child(z)
	var ok := FensterOSFenster.knopf("OK", true)
	ok.pressed.connect(func():
		var a := adr.text.strip_edges()
		var p := port.text.strip_edges()
		var neu_adr: String = (a + (":" + p if p != "" else "")) if a != "" else ""
		var neu_an: bool = an.button_pressed and a != ""
		if pc != null:
			pc.set("proxy_adr", neu_adr)
			pc.set("proxy_an", neu_an)
			pc.set("proxy_auto", auto.button_pressed)
		Game.add_time(10, "netz")
		_hook("proxy_geaendert", [neu_an, neu_adr, auto.button_pressed])
		f.schliessen())
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(func(): f.schliessen())
	f.inhalt.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"auto": auto, "proxy": an, "adresse": adr, "port": port, "ok": ok})
	return f


static func _cb(t: String, an: bool) -> CheckBox:
	var cb := CheckBox.new()
	cb.text = t
	cb.button_pressed = an
	cb.add_theme_color_override("font_color", TEXT)
	cb.add_theme_color_override("font_pressed_color", TEXT)
	cb.add_theme_color_override("font_hover_color", TEXT)
	cb.add_theme_font_size_override("font_size", 13)
	return cb


static func _edit(t: String) -> LineEdit:
	var e := LineEdit.new()
	e.text = t
	e.custom_minimum_size = Vector2(120, 28)
	e.add_theme_color_override("font_color", TEXT)
	e.add_theme_color_override("caret_color", TEXT)
	var st := FensterOSFenster.stil(Color(1, 1, 1), 3)
	st.border_color = Color(0.6, 0.62, 0.66)
	st.set_border_width_all(1)
	st.content_margin_left = 6
	e.add_theme_stylebox_override("normal", st)
	e.add_theme_stylebox_override("focus", st)
	return e
