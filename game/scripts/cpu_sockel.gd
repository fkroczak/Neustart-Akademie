class_name CpuSockel
extends Node3D
## CPU-Sockel AM5 (LGA 1718) des Gaming-PC: CPU aus- und einbauen, wenn der Kühler ab ist. Die Kontakte sitzen
## als federnde Pins im Sockel (LGA), nicht an der CPU: Wer die CPU schräg ansetzt, rutschen lässt oder verdreht
## mit dem Hebel andrückt, verbiegt Pins. Folge: kein POST (Lüfter an, Debug-LED CPU) oder fehlende
## Speicherkanäle. Prüfen mit der Lupe, richten mit der Pinzette (dauert, gelingt mit Ruhe). Schaden in die
## Schadenskasse; gerichtete Pins bleiben ein Vorfall, den man dem Kunden sagt, kosten aber nichts mehr.
## Lokal: Kind des Innenlebens (interior), gleiche Achsen wie der PC; Mainboardwand bei x = ix, Pins zeigen nach +X.

const EINSETZEN := {
	"richtig": "Hebel öffnen, CPU an den Kanten fassen, Dreieck auf Dreieck senkrecht ablegen, Rahmen und Hebel schließen",
	"schraeg": "CPU schräg ansetzen und in den Sockel gleiten lassen",
	"verdreht": "CPU um 90° verdreht einlegen und mit dem Hebel andrücken",
}

var pc = null   ## GamingPC
var pins_verbogen := false
var gesehen := false            ## mit der Lupe geprüft, seit die Pins zuletzt verbogen wurden
var _schaden := -1              ## Eintrag in der Schadenskasse
var _pins: MeshInstance3D
var _knick: MeshInstance3D


func baue(pc_, pos: Vector3) -> CpuSockel:
	pc = pc_
	position = pos
	# Sockelkörper (schwarzer Kunststoff) mit Pinfeld; 1718 Federkontakte als Punktraster (Textur)
	Build.box(self, Vector3(0.0016, 0.046, 0.046), Vector3(-0.0004, 0, 0), Color(0.07, 0.07, 0.08))
	_pins = _pinfeld(false)
	_knick = _pinfeld(true)
	# Andruckrahmen (hochgeklappt) und Hebel aus Stahl
	var stahl := Color(0.34, 0.35, 0.37)
	for z in [-0.0245, 0.0245]:
		Build.box(self, Vector3(0.0022, 0.05, 0.002), Vector3(0.0006, 0, z), stahl)
	Build.box(self, Vector3(0.0022, 0.002, 0.051), Vector3(0.0006, 0.0255, 0), stahl)
	var hebel := Build.cylinder(self, 0.0009, 0.052, Vector3(0.0016, -0.002, 0.0285), stahl)
	hebel.rotation_degrees.x = 90
	hebel.rotation_degrees.z = 20
	# Goldenes Dreieck (Pin 1) an der Ecke des Sockels
	Build.box(self, Vector3(0.0004, 0.003, 0.003), Vector3(0.0005, -0.021, -0.021), Color(0.85, 0.7, 0.25))
	_aktualisieren()
	return self


## Pinfeld als Fläche zur Glasseite (+X): Raster aus vergoldeten Kontakten; verbogen = Gruppe flach umgeknickt.
func _pinfeld(verbogen: bool) -> MeshInstance3D:
	var n := 96
	var img := Image.create(n * 4, n * 4, false, Image.FORMAT_RGB8)
	img.fill(Color(0.1, 0.09, 0.07))
	for py in n:
		for px in n:
			var mitte := px > 38 and px < 58 and py > 38 and py < 58   # Mitte ohne Pins wie bei LGA
			if mitte:
				continue
			var c := Color(0.86, 0.7, 0.36)
			var dx := 0
			if verbogen and px > 20 and px < 44 and py < 12:
				c = Color(1.0, 0.9, 0.62)    # umgeknickt: liegt flach, glänzt anders
				dx = 2
			for oy in 2:
				for ox in 2 + dx:
					img.set_pixel(px * 4 + 1 + ox, py * 4 + 1 + oy, c)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.roughness = 0.35
	mat.metallic = 0.6
	var q := QuadMesh.new()
	q.size = Vector2(0.04, 0.04)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = mat
	mi.position = Vector3(0.0005 + (0.00005 if verbogen else 0.0), 0, 0)
	mi.rotation_degrees.y = 90
	add_child(mi)
	return mi


func _aktualisieren() -> void:
	visible = not pc.cpu_da
	_knick.visible = pins_verbogen
	_pins.visible = not pins_verbogen


func prompt() -> String:
	if pc.cpu_da:
		if pc.kuehler_montiert:
			return ""
		return " · [R] CPU ausbauen"
	if pins_verbogen and gesehen:
		return "CPU-Sockel AM5 (leer) – Pins verbogen · [E] unter der Lupe mit der Pinzette richten · [R] erneut prüfen"
	return "CPU-Sockel AM5 (leer) – [E] CPU einsetzen · [R] Sockel mit der Lupe prüfen"


func befund() -> String:
	if pins_verbogen and gesehen:
		return "\nUnter der Lupe: Eine Gruppe Pins am oberen Rand ist umgeknickt und liegt flach – sie reflektiert das Licht anders als die Nachbarn."
	return ""


## [R] an der CPU: ausbauen (Kühler muss ab sein).
func ausbauen() -> void:
	if not pc.cpu_da or pc.kuehler_montiert:
		return
	if not pc._im_gehaeuse("cpu"):
		return
	pc.cpu_eingesetzt(false)
	Game.fall.werkzeug["CPU (ausgebaut)"] = true
	Game.add_time(60, "schrauben")
	Game.fall.log_event("CPU ausgebaut (Hebel geöffnet, an den Kanten gefasst)")
	Game.msg("Hebel gelöst, Andruckrahmen hochgeklappt, CPU an den Kanten senkrecht herausgehoben und mit der Paste nach oben abgelegt. Schutzkappe auf den Sockel, wenn er länger offen bleibt.")
	_aktualisieren()


## [E] am leeren Sockel: richten oder einsetzen (Auswahl, wie man die CPU einlegt).
func e() -> void:
	if pins_verbogen and gesehen:
		richten()
		return
	if not Game.fall.werkzeug.has("CPU (ausgebaut)"):
		Game.msg("Keine CPU zur Hand. Die ausgebaute CPU liegt nicht bei dir.")
		return
	var opts: Array = []
	for k in EINSETZEN:
		opts.append([EINSETZEN[k], func():
			Game.hud.close_dialog()
			einsetzen(k)])
	opts.append(["Abbrechen", Game.hud.close_dialog])
	Game.hud.show_dialog("CPU einsetzen", "Wie setzt du die CPU in den Sockel AM5?", opts)


## CPU einsetzen auf die Art art (Schlüssel von EINSETZEN). Tests rufen das direkt auf.
func einsetzen(art: String) -> void:
	if pc.cpu_da or not pc._im_gehaeuse("cpu"):
		return
	Game.fall.werkzeug.erase("CPU (ausgebaut)")
	Game.add_time(60, "schrauben")
	if art != "richtig" and not pins_verbogen:
		pins_verbogen = true
		gesehen = false
		_schaden = Schadenskasse.melden("Mainboard", "Pins im CPU-Sockel verbogen (%s)" % ("CPU schräg eingesetzt" if art == "schraeg" else "CPU verdreht angedrückt"), 189)
	pc.cpu_eingesetzt(true)
	Game.fall.log_event("CPU eingesetzt: %s" % EINSETZEN[art])
	match art:
		"richtig":
			Game.msg("Dreieck auf Dreieck, CPU fällt ohne Druck in die Führung. Rahmen zu, Hebel eingerastet.")
		"schraeg":
			Game.msg("Die CPU rutscht mit einer Kante über die Pins und fällt in den Sockel. Hebel zu – sitzt, aber hat es eben leise geknirscht?")
		_:
			Game.msg("Die Kerben passen nicht, die CPU liegt etwas hoch. Mit dem Hebel gedrückt – Knacken. Bei LGA nie Kraft aufwenden!")
	_aktualisieren()


## [R] am leeren Sockel: mit der Lupe prüfen.
func pruefen() -> void:
	if pc.cpu_da:
		return
	if not Game.fall.werkzeug.has("Lupe"):
		Game.msg("Mit bloßem Auge sieht man an den 1718 Pins nichts. Nimm die Lupe (Schublade „Werkzeug“) und eine Lampe.")
		return
	Game.add_time(90)
	gesehen = true
	Game.fall.log_event("CPU-Sockel mit der Lupe geprüft: %s" % ("Pins verbogen" if pins_verbogen else "in Ordnung"))
	Game.msg("Lupe und Licht schräg auf den Sockel: %s" % ("Am oberen Rand liegt eine Gruppe Pins flach umgeknickt. Mit der Pinzette einzeln vorsichtig aufrichten." if pins_verbogen else "Alle Pins stehen gleichmäßig im Raster, keine Lücke, kein Glanzfleck."))


## [E] bei erkannten verbogenen Pins: mit Pinzette unter der Lupe richten.
func richten() -> void:
	if not Game.fall.werkzeug.has("Pinzette") or not Game.fall.werkzeug.has("Lupe"):
		Game.msg("Zum Richten brauchst du Lupe und Pinzette (Schublade „Werkzeug“).")
		return
	if not pc._im_gehaeuse("cpu"):
		return
	pins_verbogen = false
	Game.add_time(600)
	if _schaden >= 0:
		Schadenskasse.aendern(_schaden, "Pins im CPU-Sockel verbogen, unter der Lupe wieder gerichtet", 0)
	Game.fall.log_event("Verbogene Sockel-Pins mit Pinzette unter der Lupe gerichtet")
	Game.msg("Pin für Pin mit der Pinzette in die Reihe zurückgebogen und unter der Lupe kontrolliert: Alle stehen wieder im Raster.")
	_aktualisieren()


func _process(_delta: float) -> void:
	if pc:
		visible = not pc.cpu_da
		_knick.visible = pins_verbogen
		_pins.visible = not pins_verbogen
