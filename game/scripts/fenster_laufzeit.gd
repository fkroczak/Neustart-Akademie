class_name FensterLaufzeit
extends RefCounted
## Fenster OS: Bestellassistent des Teilehändlers (Win+R „bestellassistent“, 64-Bit-Programm) und das Setup des
## C++-Laufzeitpakets (3.14). Fehlt das 64-Bit-Laufzeitpaket (`OfficePC.laufzeit_x64 == false`), meldet der Start
## „VCRUNTIME140.dll nicht gefunden“ und schreibt Application Popup 26 ins Systemprotokoll. Fall-Hooks:
## programm_gestartet(name, ok), laufzeit_installiert(arch, art). Keine Koordinaten.

const TEXT := Color(0.1, 0.1, 0.12)
const PAKET := "C++-Laufzeitpaket 2015–2022 (%s)"
const DLL := "VCRUNTIME140.dll"


static func registrieren(os) -> void:
	os.app_fabriken["bestellassistent"] = func(o): return bestellassistent(o)


static func _hook(name_: String, args: Array) -> void:
	if Game.fall and Game.fall.has_method(name_):
		Game.fall.callv(name_, args)


static func x64_da(pc) -> bool:
	return pc == null or pc.get("laufzeit_x64") != false


static func bestellassistent(os) -> FensterOSFenster:
	var ok := x64_da(os.pc)
	_hook("programm_gestartet", ["Bestellassistent.exe", ok])
	if not ok:
		var t := "Die Ausführung des Codes kann nicht fortgesetzt werden, da %s nicht gefunden wurde. Durch eine Neuinstallation des Programms kann das Problem möglicherweise behoben werden." % DLL
		os.ereignis("Informationen", "Application Popup", 26, "Anwendungs-Popup: Bestellassistent.exe - Systemfehler : " + t)
		var e := FensterOSFenster.new("Bestellassistent.exe – Systemfehler", "app")
		e.custom_minimum_size = Vector2(480, 0)
		var z := HBoxContainer.new()
		z.add_theme_constant_override("separation", 12)
		var sym := FensterSymbol.neu("fehler", 30, Color(0.8, 0.15, 0.1))
		z.add_child(sym)
		z.add_child(FensterKonsolen._label(t, 13, TEXT, 400))
		e.inhalt.add_child(z)
		var b := FensterOSFenster.knopf("OK", true)
		b.pressed.connect(func(): e.schliessen())
		e.inhalt.add_child(FensterKonsolen._knopfleiste([b]))
		e.set_meta("fehler", true)
		return e
	var f := FensterOSFenster.new("Teilekontor Bestellassistent", "app")
	f.custom_minimum_size = Vector2(560, 0)
	f.set_meta("fehler", false)
	f.text("Teilekontor Bestellassistent 4.2 (64-Bit)", 18, FensterKonsolen.AKZENT)
	f.text("Werkstattkonto 70412 · angemeldet als werkstatt")
	f.text("Warenkorb: 2 × Gehäuselüfter 120 mm, 1 × Wärmeleitpaste 4 g", 13, Color(0.35, 0.35, 0.4))
	return f


## Setup des Laufzeitpakets: ist es schon installiert, bietet es „Reparieren“ an.
static func setup(os, arch: String) -> FensterOSFenster:
	var pc = os.pc
	var da: bool = x64_da(pc) if arch == "x64" else true
	var f := FensterAD._dialog(os, (PAKET % arch) + " – Setup", 460.0)
	f.id = "laufzeit_setup"
	f.text(PAKET % arch, 15, FensterKonsolen.AKZENT)
	f.text("Version 14.42.34433" + ("  –  bereits installiert" if da else ""), 12, Color(0.35, 0.35, 0.4))
	var erg := FensterKonsolen._label("", 12, TEXT, 420)
	var b := FensterOSFenster.knopf("Reparieren" if da else "Installieren", true)
	b.pressed.connect(func():
		Game.add_time(45)
		if arch == "x64" and pc != null:
			pc.set("laufzeit_x64", true)
		_hook("laufzeit_installiert", [arch, "reparieren" if da else "installieren"])
		erg.text = "Setup erfolgreich. %s ist installiert." % (PAKET % arch)
		b.disabled = true)
	var z := FensterOSFenster.knopf("Schließen")
	z.pressed.connect(func(): f.schliessen())
	f.inhalt.add_child(FensterKonsolen._knopfleiste([b, z]))
	f.inhalt.add_child(erg)
	f.set_meta("felder", {"los": b, "ergebnis": erg})
	FensterAD._zeigen(os, f)
	return f
