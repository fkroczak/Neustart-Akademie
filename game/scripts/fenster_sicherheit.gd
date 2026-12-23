class_name FensterSicherheit
extends RefCounted
## Fenster-Sicherheit (Viren- und Bedrohungsschutz) und die Autostart-Apps im Task-Manager, aufgebaut wie
## unter Windows 11: Schnellüberprüfung mit Funden (PUA = potenziell unerwünschte App) und „Aktionen starten“.
## Daten kommen vom Gaming-PC (GamingPC.adware, Auftrag 3.8); ohne Befall meldet sie „Keine aktuellen
## Bedrohungen“. Keine Koordinaten; Fenster im SubViewport von Fenster OS.

const TEXT := Color(0.1, 0.1, 0.12)
const AKZENT := Color(0.0, 0.37, 0.72)


static func _adware(os) -> Variant:
	return os.pc.get("adware") if os.pc != null else null


static func oeffnen(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Fenster-Sicherheit", "info")
	f.custom_minimum_size = Vector2(640, 380)
	var v := VBoxContainer.new()
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	f.inhalt.add_child(v)
	v.add_child(FensterKonsolen._label("Viren- & Bedrohungsschutz", 18, AKZENT))
	var status := FensterKonsolen._label("Aktuelle Bedrohungen: noch keine Überprüfung in dieser Sitzung.\nLetzte Überprüfung: vor 41 Tagen.")
	v.add_child(status)
	var t := FensterKonsolen._tabelle(["Fund", "Kategorie"], [], [380, 220])
	t.custom_minimum_size = Vector2(0, 140)
	var scan := FensterOSFenster.knopf("Schnellüberprüfung")
	var aktion := FensterOSFenster.knopf("Aktionen starten")
	aktion.disabled = true
	scan.pressed.connect(func():
		Game.add_time(300)   # Schnellüberprüfung: wenige Minuten
		var a = _adware(os)
		var funde: Array = a.scan_ergebnis() if a != null else []
		t.clear()
		var w := t.create_item()
		for z in funde:
			var it := t.create_item(w)
			it.set_text(0, z[0])
			it.set_text(1, z[1])
		status.text = "Keine aktuellen Bedrohungen.\nSchnellüberprüfung abgeschlossen, 0 Bedrohungen gefunden." if funde.is_empty() \
			else "Bedrohungen gefunden: %d\nPotenziell unerwünschte Apps können Werbung zeigen und Einstellungen ändern." % funde.size()
		aktion.disabled = funde.is_empty())
	aktion.pressed.connect(func():
		var a = _adware(os)
		if a == null:
			return
		Game.add_time(30)
		os.meldung("Fenster-Sicherheit", a.aktionen_starten(), "info")
		aktion.disabled = true)
	v.add_child(FensterKonsolen._knopfleiste([scan, aktion]))
	v.add_child(t)
	return f


## Abschnitt „Autostart-Apps“ für den Task-Manager.
static func autostart_bereich(os, v: VBoxContainer) -> void:
	var a = _adware(os)
	var fall_liste: bool = Game.fall != null and Game.fall.has_method("autostart_apps")
	var zeilen: Array = [["Kronwerk Tools", "Kronwerk", "Aktiviert", "Niedrig"]]
	if fall_liste:
		zeilen = Game.fall.autostart_apps()
	elif a != null:
		zeilen = a.autostart
	v.add_child(FensterKonsolen._label("Autostart-Apps", 14, AKZENT))
	var t := FensterKonsolen._tabelle(["Name", "Herausgeber", "Status", "Startauswirkung"], zeilen, [260, 200, 120, 140])
	t.custom_minimum_size = Vector2(0, 110 if zeilen.size() <= 4 else 230)
	var setzen := func(an: bool):
		var it := t.get_selected()
		if it == null:
			return
		Game.add_time(5)
		it.set_text(2, "Aktiviert" if an else "Deaktiviert")
		if fall_liste:
			Game.fall.autostart_setzen(it.get_text(0), an)
		elif a != null and not an:
			a.autostart_deaktivieren(it.get_text(0))
	var aus := FensterOSFenster.knopf("Deaktivieren")
	aus.pressed.connect(setzen.bind(false))
	var knoepfe: Array = [aus]
	if fall_liste:
		var an := FensterOSFenster.knopf("Aktivieren")
		an.pressed.connect(setzen.bind(true))
		knoepfe.append(an)
	v.add_child(t)
	v.add_child(FensterKonsolen._knopfleiste(knoepfe))
