class_name FensterZeit
extends RefCounted
## Fenster OS: Einstellungen > Zeit und Sprache > Datum und Uhrzeit (timedate.cpl, ms-settings:dateandtime, 3.15).
## Die Systemuhr läuft intern in UTC; angezeigt wird sie mit der Zeitzone des PCs (`OfficePC.zeitzone`, Kennungen
## wie bei tzutil). Die Spieluhr zeigt Ortszeit Berlin (Dezember: UTC+01:00); `versatz()` ist der Unterschied der
## gewählten Zone dazu. „Uhrzeit automatisch festlegen“ (`OfficePC.zeit_auto`) synchronisiert die Systemuhr mit dem
## Zeitserver: eine von Hand verstellte Uhr (`uhr_versatz`) springt dabei zurück. Fall-Hooks: zeit_gelesen(zone),
## zeitzone_gesetzt(zone), zeit_manuell(sek), zeit_synchronisiert(versatz_vorher). Keine Koordinaten.

const TEXT := Color(0.1, 0.1, 0.12)
const GRAU := Color(0.42, 0.44, 0.48)
const BERLIN := "W. Europe Standard Time"
## Kennung -> [Anzeigename, Abstand zu UTC in Sekunden im Dezember]
const ZONEN := {
	"UTC": ["(UTC) Koordinierte Weltzeit", 0],
	"GMT Standard Time": ["(UTC+00:00) Dublin, Edinburgh, Lissabon, London", 0],
	"W. Europe Standard Time": ["(UTC+01:00) Amsterdam, Berlin, Bern, Rom, Stockholm, Wien", 3600],
	"Central Europe Standard Time": ["(UTC+01:00) Belgrad, Bratislava, Budapest, Ljubljana, Prag", 3600],
	"GTB Standard Time": ["(UTC+02:00) Athen, Bukarest", 7200],
	"Pacific Standard Time": ["(UTC-08:00) Pazifikzeit (USA & Kanada)", -28800],
}


static func registrieren(os) -> void:
	os.app_fabriken["datumzeit"] = func(o): return einstellungen(o)


static func _hook(name_: String, args: Array) -> void:
	if Game.fall and Game.fall.has_method(name_):
		Game.fall.callv(name_, args)


static func zone(pc) -> String:
	var z = pc.get("zeitzone") if pc != null else null
	return str(z) if z != null and ZONEN.has(str(z)) else BERLIN


## Unterschied der angezeigten Ortszeit zur Spieluhr (Berlin) in Sekunden.
static func versatz(pc) -> int:
	return int(ZONEN[zone(pc)][1]) - 3600


static func uhrzeit(pc) -> String:
	var now := int(Fall1.START_CLOCK + (Game.fall.game_time if Game.fall else 0.0)) + versatz(pc)
	if pc != null and pc.get("uhr_versatz") != null:
		now += int(pc.get("uhr_versatz"))
	now = posmod(now, 86400)
	return "%02d:%02d" % [now / 3600, (now / 60) % 60]


static func synchronisieren(pc) -> void:
	var vorher := int(pc.get("uhr_versatz")) if pc.get("uhr_versatz") != null else 0
	pc.set("uhr_versatz", 0)
	Game.add_time(10, "netz")
	_hook("zeit_synchronisiert", [vorher])


static func einstellungen(os) -> FensterOSFenster:
	var pc = os.pc
	var f := FensterOSFenster.new("Einstellungen – Datum und Uhrzeit", "zahnrad")
	f.id = "datumzeit"
	f.custom_minimum_size = Vector2(560, 0)
	Game.add_time(5, "sicht")
	_hook("zeit_gelesen", [zone(pc)])
	var auto: bool = pc == null or pc.get("zeit_auto") != false
	f.text("Zeit und Sprache > Datum und Uhrzeit", 15, FensterKonsolen.AKZENT)
	f.text(uhrzeit(pc), 26, TEXT)
	var cb := CheckBox.new()
	cb.text = "Uhrzeit automatisch festlegen"
	cb.button_pressed = auto
	cb.add_theme_color_override("font_color", TEXT)
	cb.add_theme_color_override("font_pressed_color", TEXT)
	cb.add_theme_color_override("font_hover_color", TEXT)
	cb.toggled.connect(func(an: bool):
		if pc != null:
			pc.set("zeit_auto", an)
		if an and pc != null:
			synchronisieren(pc)
		_neu(os, f))
	f.inhalt.add_child(cb)
	f.text("Zeitzone", 13, TEXT)
	var ids: Array = ZONEN.keys()
	var namen: Array = []
	for k in ids:
		namen.append(ZONEN[k][0])
	var wahl := FensterAbwesenheit._auswahl(f.inhalt, namen, ids.find(zone(pc)))
	wahl.item_selected.connect(func(i: int):
		if pc != null:
			pc.set("zeitzone", ids[i])
		Game.add_time(10)
		_hook("zeitzone_gesetzt", [ids[i]])
		_neu(os, f))
	var sync := FensterOSFenster.knopf("Jetzt synchronisieren")
	sync.disabled = not auto
	sync.pressed.connect(func():
		if pc != null:
			synchronisieren(pc)
		_neu(os, f))
	var plus := FensterOSFenster.knopf("Uhrzeit manuell: +1 Stunde")
	var minus := FensterOSFenster.knopf("-1 Stunde")
	for b in [plus, minus]:
		b.disabled = auto
	plus.pressed.connect(func(): _manuell(os, f, 3600))
	minus.pressed.connect(func(): _manuell(os, f, -3600))
	f.inhalt.add_child(FensterKonsolen._knopfleiste([sync, plus, minus]))
	f.text("Zeitserver: time.fenster.example (zuletzt synchronisiert heute)" if auto else "Automatische Zeit ist aus: Die Uhr wird nicht mehr mit dem Zeitserver abgeglichen.", 12, GRAU)
	f.set_meta("felder", {"auto": cb, "zone": wahl, "ids": ids, "sync": sync, "plus": plus, "minus": minus})
	return f


static func _manuell(os, f: FensterOSFenster, sek: int) -> void:
	var pc = os.pc
	if pc != null:
		pc.set("uhr_versatz", int(pc.get("uhr_versatz")) + sek)
	Game.add_time(10)
	_hook("zeit_manuell", [sek])
	_neu(os, f)


static func _neu(os, f: FensterOSFenster) -> void:
	var pos := f.position
	f.schliessen()
	var n: FensterOSFenster = os.starten("datumzeit")
	if n:
		n.an_stelle(pos)
