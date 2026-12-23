class_name KundenTastatur
extends Node3D
## Kundentastatur mit Flüssigkeitsschaden (6.15) an einer Werkbank: Tastatur mit fest angeschlossenem USB-A-Kabel
## (Kabel-Meta geraet = "tastatur", tote_tasten = Buchstaben ohne Kontakt), Stecker liegt auf der Arbeitsfläche, und
## Karton mit einer Ersatztastatur gleichen Modells vor der Werkbank. Steckt die Kundentastatur am PC, tippt der
## Spieler auf ihr (OfficePC.taste_tot()). Getauscht wird nur abgezogen. Kind der Werkbank, Koordinaten lokal zur
## Werkbank (+X aus Spielersicht links, Arbeitsfläche bei y = Workbench.TOP, Vorderkante bei z ≈ −0,35).

const TOT := "ert"
const MODELL := "Kronwerk Office K300"

var kabel: Cable
var tastatur: Clickable
var getauscht := false
var angesehen := false
var _karton_text: Label3D
var _flecken: Array = []


func baue(bank: Workbench) -> KundenTastatur:
	bank.add_child(self)
	_tastatur(bank)
	_karton()
	return self


func _tastatur(bank: Workbench) -> void:
	tastatur = Clickable.new()
	tastatur.display_name = "Tastatur der Kundin (%s)" % MODELL
	tastatur.position = Vector3(-0.28, Workbench.TOP, -0.275)
	tastatur.rotation.y = 0.06
	add_child(tastatur)
	var m := Node3D.new()
	tastatur.add_child(m)
	var g: Vector3 = PeripherieModell.tastatur(m, "standard")
	Build.collider(tastatur, g + Vector3(0, 0.01, 0), Vector3(0, g.y / 2, 0))
	# eingetrocknete Kaffeeflecken auf E, R, T (Buchstabenreihe, Spalte 3,5 … 5,5 nach Tab; Modell um 5° gekippt)
	var u := PeripherieModell.U
	var links := g.x / 2 - 0.009
	var z := (g.z / 2 - 0.014) - 3.0 * u
	for i in 3:
		var x := links - (4.0 + i) * u
		var y := 0.016 + 0.0075 + 0.0012 + (g.z / 2 + z) * tan(deg_to_rad(5.0))
		var gr: float = [0.011, 0.014, 0.009][i]
		var f := Build.box(tastatur, Vector3(gr, 0.0006, gr * 0.8), Vector3(x + 0.002 * (i - 1), y, z + 0.003), Color(0.33, 0.2, 0.09))
		f.rotation.x = -deg_to_rad(5.0)
		_flecken.append(f)
	var end := Node3D.new()
	end.position = Vector3(0, g.y * 0.55, g.z / 2 + 0.006)
	tastatur.add_child(end)
	kabel = Cable.new().setup("usb", Color(0.1, 0.1, 0.1), 1.6, 0.0025)
	add_child(kabel)
	kabel.add_plug("usb_a", "USB-A-Stecker (Tastatur der Kundin)", Color(0.15, 0.15, 0.16), bank.rest(-0.3, -0.1, PI))
	kabel.fixed_b = end
	kabel.set_meta("geraet", "tastatur")
	kabel.set_meta("tote_tasten", TOT)
	tastatur.prompt_cb = func(_p): return "%s – [F] genau ansehen" % tastatur.display_name
	tastatur.inspect_cb = func(): return inspect()


func inspect() -> String:
	if not angesehen:
		angesehen = true
		Game.add_time(30, "sicht")
		if Game.fall:
			Game.fall.log_event("Tastatur angesehen: eingetrocknete Rückstände unter E, R, T")
			if Game.fall.has_method("tastatur_angesehen"):
				Game.fall.tastatur_angesehen()
	if getauscht:
		return "%s (Ersatzgerät, neu). Deutsches ISO-Layout, USB-A. Alle Tasten gehen leicht und federn gleichmäßig zurück." % MODELL
	return "%s, deutsches ISO-Layout, USB-A. Über E, R und T braune, eingetrocknete Ränder, die Tasten gehen schwer und kleben. Typischer Flüssigkeitsschaden (Kaffee mit Zucker): Die Folienmatrix unter den Tasten ist verklebt oder korrodiert – Kontakte fallen aus. Reinigen lohnt bei einer Bürotastatur nicht." % MODELL


func _karton() -> void:
	var c := Clickable.new()
	c.display_name = "Karton Ersatztastatur"
	c.position = Vector3(-0.4, 0.04, -0.62)
	add_child(c)
	Build.box(c, Vector3(0.5, 0.06, 0.2), Vector3.ZERO, Color(0.62, 0.48, 0.3))
	Build.collider(c, Vector3(0.5, 0.06, 0.2))
	_karton_text = Build.label(c, "Ersatztastatur · %s" % MODELL, Vector3(0, 0.031, 0), 32, Color(0.15, 0.1, 0.05), 0.0008)
	_karton_text.rotation_degrees.x = -90
	_karton_text.rotation_degrees.z = 180
	c.prompt_cb = func(_p): return "Karton – %s" % ("alte Tastatur (Flüssigkeitsschaden)" if getauscht else "[E] Tastatur gegen Ersatzgerät tauschen")
	c.on_interact = func(_p): tauschen()
	c.inspect_text = "Ersatztastatur gleichen Modells aus dem Lager (29 €). Tausch nur mit abgezogenem Kabel."


func steckt() -> bool:
	return kabel.plug_a != null and kabel.plug_a.port != null


func tauschen() -> bool:
	if getauscht:
		return false
	if steckt():
		Game.msg("Die Tastatur steckt noch am PC. Erst den USB-Stecker abziehen.")
		return false
	getauscht = true
	kabel.set_meta("tote_tasten", "")
	for f in _flecken:
		f.visible = false
	tastatur.display_name = "Tastatur der Kundin (neu, %s)" % MODELL
	_karton_text.text = "Alte Tastatur · Flüssigkeitsschaden"
	Game.add_time(60, "schrauben")
	Game.msg("Neue Tastatur ausgepackt und an die Stelle der alten gelegt. Zum Testen wieder am PC anstecken.")
	if Game.fall:
		Game.fall.log_event("Tastatur gegen Ersatzgerät gleichen Modells getauscht")
		if Game.fall.has_method("tastatur_getauscht"):
			Game.fall.tastatur_getauscht()
	return true
