class_name WerkstattShop
extends Node3D
## Werkstatt-PC am Stehpult (rechte Wand der Werkstatt): öffnet den Shop für Tastatur-Maus-Sets,
## Boot-Sticks, Werkzeug (Werkzeuge) und den Werkstatt-Ausbau (WerkstattAusbau, AusbauRaum).
## Bestellte Teile sind sofort da und liegen danach an allen drei Werkbänken.
## Lokal wie ein Gerät: Vorderseite (Spielerseite) −Z, Wand +Z; main.gd dreht das Pult so, dass
## −Z in den Raum zeigt. Pultfuß bei y = 0.

const H := 1.05         ## Oberkante Stehpult
const B := 0.9          ## Breite (lokal x)
const T := 0.55         ## Tiefe (lokal z)

var terminal: Clickable
var _kat := ""   ## offene Shop-Seite ("" = Startseite)


func _ready() -> void:
	var holz := Tex.mat("wood", 0.5)
	Build.solid(self, Vector3(B, H - 0.03, T), Vector3(0, (H - 0.03) / 2, 0), Color(0.36, 0.38, 0.41))
	Build.box_m(self, Vector3(B + 0.04, 0.03, T + 0.04), Vector3(0, H - 0.015, 0), holz)
	# Monitor
	var mon := Vector3(0, H + 0.3, 0.12)
	Build.box(self, Vector3(0.05, 0.16, 0.05), Vector3(0, H + 0.08, 0.16), Color(0.1, 0.1, 0.1))
	Build.box(self, Vector3(0.2, 0.012, 0.16), Vector3(0, H + 0.006, 0.16), Color(0.1, 0.1, 0.1))
	Build.box(self, Vector3(0.54, 0.32, 0.03), mon, Color(0.08, 0.08, 0.09))
	Build.box(self, Vector3(0.5, 0.28, 0.004), mon + Vector3(0, 0, -0.016), Color(0.16, 0.36, 0.5), 0.6)
	var t := Build.label(self, "Werkstatt-Shop\nWerkzeug · Ausbau · Tastatur & Maus · Boot-Sticks", mon + Vector3(0, 0.02, -0.019), 40, Color(1, 1, 1), 0.0009)
	t.rotation_degrees.y = 180
	# Tastatur und Maus (Standardset, fest am Pult)
	var kb := Node3D.new()
	kb.position = Vector3(0.05, H, -0.12)
	add_child(kb)
	PeripherieModell.tastatur(kb, "standard")
	Verdichter.modell(kb)
	var ms := Node3D.new()
	ms.position = Vector3(-0.3, H, -0.12)
	add_child(ms)
	PeripherieModell.maus(ms, "standard")
	Verdichter.modell(ms)
	# Bedienung: Monitor anvisieren
	terminal = Clickable.new()
	terminal.display_name = "Werkstatt-PC"
	terminal.position = mon
	add_child(terminal)
	Build.collider(terminal, Vector3(0.56, 0.34, 0.06))
	terminal.prompt_cb = func(_p): return "Werkstatt-PC – [E] Shop öffnen"
	terminal.on_interact = func(_p): oeffnen()
	terminal.inspect_text = "Werkstatt-PC mit Shop für die Arbeitsplatz-Ausstattung. Bezahlt wird aus der Werkstattkasse, Bestellungen sind sofort da."
	# Ablagefläche fürs Kabel-Auflegen
	var ecken: Array = [Vector3(-B / 2, 0, -T / 2), Vector3(B / 2, 0, T / 2)]
	var a: Vector3 = global_transform * ecken[0]
	var b: Vector3 = global_transform * ecken[1]
	Game.surfaces.append([Rect2(minf(a.x, b.x), minf(a.z, b.z), absf(a.x - b.x), absf(a.z - b.z)), H])


## Shop-Startseite: Kategorien wählen.
func oeffnen() -> void:
	_kat = ""
	var text := "Werkstattkasse: %d €\n\nBestellte Teile sind sofort da und gelten für alle Werkbänke." % Peripherie.kasse()
	var opts: Array = []
	for kat in Peripherie.KATEGORIEN:
		var aktiv := Peripherie.daten(Peripherie.aktiv(kat))
		text += "\n\n%s – in Benutzung: %s" % [Peripherie.KATEGORIEN[kat], aktiv["name"]]
		opts.append([Peripherie.KATEGORIEN[kat], func(): kategorie_zeigen(kat)])
	var n := Werkzeuge.alle_gekauften().size()
	text += "\n\nWerkzeug – %d von %d gekauft" % [n, Werkzeuge.KATALOG.size()]
	opts.insert(0, ["Werkzeug", werkzeug_zeigen])
	var na := WerkstattAusbau.alle_gekauften().size()
	text += "\n\nWerkstatt ausbauen – %d von %d Teilen (Arbeitsplätze, Messgeräte, Deko)" % [na, WerkstattAusbau.KATALOG.size()]
	opts.insert(1, ["Werkstatt ausbauen", ausbau_zeigen])
	# Fälle können eigene Aufgaben am Werkstatt-PC anbieten (z. B. BIOS-Datei laden, Auftrag 2.4)
	if Game.fall and Game.fall.has_method("werkstatt_pc_optionen"):
		opts = Game.fall.werkstatt_pc_optionen() + opts
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-Shop", text, opts, "", "Arbeitsplatz-Ausstattung")


## Shop-Seite einer Kategorie: ein Eintrag je Teil (kaufen, verwenden oder in Benutzung).
func kategorie_zeigen(kat: String) -> void:
	_kat = kat
	var aktiv := Peripherie.aktiv(kat)
	var text := "Werkstattkasse: %d €\n\n" % Peripherie.kasse()
	var opts: Array = []
	for s in Peripherie.katalog(kat):
		var id: String = s["id"]
		var stand := "in Benutzung" if id == aktiv else ("vorhanden" if s["preis"] == 0 else ("gekauft" if Peripherie.gekauft(id) else "%d €" % s["preis"]))
		var teile: String = ("%s + %s. " % [s["tastatur"], s["maus"]]) if kat == "eingabe" else ""
		text += "%s (%s)\n%s%s Wirkung: %s\n\n" % [s["name"], stand, teile, s["kurz"], s["effekt"]]
		if id == aktiv:
			opts.append(["%s – in Benutzung" % s["name"], func(): kategorie_zeigen(kat)])
		elif Peripherie.gekauft(id):
			opts.append(["%s verwenden" % s["name"], func(): waehlen(id)])
		else:
			opts.append(["%s kaufen – %d €" % [s["name"], s["preis"]], func(): waehlen(id)])
	opts.append(["Zurück", oeffnen])
	Game.hud.show_dialog("Werkstatt-Shop · %s" % Peripherie.KATEGORIEN[kat], text.strip_edges(), opts, "", "Arbeitsplatz-Ausstattung")


## Teil kaufen (falls nötig) und an alle Werkbänke legen. Rückgabe: true bei Erfolg.
func waehlen(id: String) -> bool:
	var s := Peripherie.daten(id)
	var kat := Peripherie.kategorie(id)
	if not Peripherie.gekauft(id):
		var fehler := Peripherie.kaufen(id)
		if fehler != "":
			Game.msg(fehler)
			_neu_zeigen(kat)
			return false
		Game.msg("Bestellt und geliefert: %s (−%d €)." % [s["name"], s["preis"]])
		if Game.fall:
			Game.fall.log_event("Shop: %s gekauft" % s["name"])
	else:
		Peripherie.verwenden(id)
		Game.msg("%s liegt jetzt an allen Werkbänken." % s["name"])
	for b in Game.benches:
		if kat == "boot":
			b.bootstick_setzen(id)
		else:
			b.peripherie_setzen(id)
	_neu_zeigen(kat)
	return true


func _neu_zeigen(kat: String) -> void:
	if Game.hud.dialog_panel.visible:
		kategorie_zeigen(kat)


## Shop-Seite Werkzeug: jedes Werkzeug einmal kaufen, es wirkt danach an allen Werkbänken.
func werkzeug_zeigen() -> void:
	_kat = "werkzeug"
	var text := "Werkstattkasse: %d €. Gekauftes Werkzeug hängt an der Lochwand jeder Werkbank ([F] zeigt Details).\n" % Peripherie.kasse()
	var opts: Array = []
	for w in Werkzeuge.KATALOG:
		var id: String = w["id"]
		text += "\n%s: %s" % [w["name"], w["effekt"]]
		if Werkzeuge.gekauft(id):
			opts.append(["%s – gekauft" % w["name"], werkzeug_zeigen])
		else:
			opts.append(["%s kaufen – %d €" % [w["name"], w["preis"]], func(): werkzeug_kaufen(id)])
	opts.append(["Zurück", oeffnen])
	Game.hud.show_dialog("Werkstatt-Shop · Werkzeug", text.strip_edges(), opts, "", "Werkzeug für alle Werkbänke")


## Werkzeug kaufen und an die Lochwand aller Werkbänke hängen. Rückgabe: true bei Erfolg.
func werkzeug_kaufen(id: String) -> bool:
	var w := Werkzeuge.daten(id)
	var fehler := Werkzeuge.kaufen(id)
	if fehler != "":
		Game.msg(fehler)
	else:
		Game.msg("Bestellt und geliefert: %s (−%d €). %s" % [w["name"], w["preis"], w["effekt"]])
		if Game.fall:
			Game.fall.log_event("Shop: %s gekauft" % w["name"])
		for b in Game.benches:
			b.werkzeuge_zeigen()
	if Game.hud.dialog_panel.visible:
		werkzeug_zeigen()
	return fehler == ""


## Shop-Seite Werkstatt ausbauen: Bereiche Arbeitsplätze, Messgeräte, Deko.
func ausbau_zeigen() -> void:
	_kat = "ausbau"
	var text := "Werkstattkasse: %d €. Ausbau-Teile werden sofort aufgebaut und bleiben für immer im Laden.\n" % Peripherie.kasse()
	var opts: Array = []
	for b in WerkstattAusbau.BEREICHE:
		var liste := WerkstattAusbau.im_bereich(b)
		var n := liste.filter(func(a): return WerkstattAusbau.gekauft(a["id"])).size()
		text += "\n%s – %d von %d gekauft" % [WerkstattAusbau.BEREICHE[b], n, liste.size()]
		opts.append([WerkstattAusbau.BEREICHE[b], func(): ausbau_bereich(b)])
	var p := roundi((WerkstattAusbau.lohn_faktor() - 1.0) * 100)
	text += "\n\nLaufkunden zahlen durch die Deko %d %% mehr (höchstens %d %%)" % [p, roundi(WerkstattAusbau.LOHN_MAX * 100)]
	if WerkstattAusbau.azubi_betrag() > 0:
		text += ", der Azubi bringt %d € je Kunde" % WerkstattAusbau.azubi_betrag()
	text += "."
	opts.append(["Zurück", oeffnen])
	Game.hud.show_dialog("Werkstatt-Shop · Werkstatt ausbauen", text, opts, "", "Ausbau aus der Werkstattkasse")


## Shop-Seite eines Ausbau-Bereichs: ein Eintrag je Teil.
func ausbau_bereich(b: String) -> void:
	_kat = "ausbau:" + b
	var text := "Werkstattkasse: %d €\n" % Peripherie.kasse()
	var opts: Array = []
	for a in WerkstattAusbau.im_bereich(b):
		var id: String = a["id"]
		text += "\n%s: %s Wirkung: %s" % [a["name"], a["kurz"], a["effekt"]]
		if WerkstattAusbau.gekauft(id):
			opts.append(["%s – steht im Laden" % a["name"], func(): ausbau_bereich(b)])
		else:
			opts.append(["%s kaufen – %d €" % [a["name"], a["preis"]], func(): ausbau_kaufen(id)])
	opts.append(["Zurück", ausbau_zeigen])
	Game.hud.show_dialog("Werkstatt ausbauen · %s" % WerkstattAusbau.BEREICHE[b], text.strip_edges(), opts, "", "Ausbau aus der Werkstattkasse")


## Ausbau-Teil kaufen und im Laden aufbauen. Rückgabe: true bei Erfolg.
func ausbau_kaufen(id: String) -> bool:
	var a := WerkstattAusbau.daten(id)
	var fehler := WerkstattAusbau.kaufen(id)
	if fehler != "":
		Game.msg(fehler)
	else:
		Game.msg("Geliefert und aufgebaut: %s (−%d €). %s" % [a["name"], a["preis"], a["effekt"]])
		if Game.fall:
			Game.fall.log_event("Werkstatt ausgebaut: %s" % a["name"])
		for r in get_tree().get_nodes_in_group("ausbau_raum"):
			r.aufbauen()
	if Game.hud.dialog_panel.visible and not a.is_empty():
		ausbau_bereich(a["bereich"])
	return fehler == ""
