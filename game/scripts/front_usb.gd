class_name FrontUsb
extends Node3D
## Interner USB-3.2-Gen-1-Header (19-polig, Board-Aufdruck U32G1_12) des Gaming-PC (Auftrag 2.9): versorgt
## die beiden blauen USB-A-Buchsen der Gehäusefront. Der Stecker ist codiert (eine Ecke abgeschrägt, ein Pin
## fehlt); die dünnen Pins verbiegen leicht, deshalb gerade und ohne Kraft aufstecken. Ist er abgerutscht,
## haben die Frontbuchsen weder Strom noch Daten: ein eingesteckter Stick bleibt dunkel, Fenster OS meldet nichts.
## Koordinaten: lokal wie GamingPC.interior (ix = Mainboard-Ebene, −Z = Gehäusefront), Header an der Vorderkante.

## Stecker sitzt ganz auf dem Header
var sitzt := true
## Stecker in der Nahansicht bei abgerutschtem Stecker gesehen
var befund := false

var pc: GamingPC
var _stecker: MeshInstance3D


func baue(p: GamingPC, ix: float) -> void:
	pc = p
	var pos := Vector3(ix + 0.004, 0.215, -0.074)
	# Header-Wanne (2 × 10 Pins, ein Pin fehlt) mit Aufdruck
	Build.box(self, Vector3(0.006, 0.026, 0.009), pos, Color(0.12, 0.25, 0.55))
	var l := Build.label(self, "U32G1_12", pos + Vector3(-0.0018, -0.02, 0), 14, Color(0.9, 0.9, 0.9), 0.00022)
	l.rotation_degrees.y = 90
	var c := Clickable.new()
	c.display_name = "USB-3.2-Header (U32G1_12)"
	c.position = pos + Vector3(0.006, 0, 0)
	add_child(c)
	_stecker = Build.box(c, Vector3(0.008, 0.024, 0.008), Vector3.ZERO, Color(0.08, 0.08, 0.09))
	# dickes Rundkabel zur Gehäusefront
	Build.box(_stecker, Vector3(0.006, 0.006, 0.142), Vector3(0.002, 0, -0.074), Color(0.1, 0.2, 0.42))
	Build.collider(c, Vector3(0.02, 0.035, 0.025))
	c.prompt_cb = func(_p): return "USB-3.2-Header (U32G1_12) – %s" % ("Stecker sitzt" if sitzt else "[E] Stecker gerade aufstecken (Codierung beachten)")
	c.on_interact = func(_p): aufstecken()
	c.inspect_cb = _inspect
	set_sitzt(true)


func _inspect() -> String:
	if not sitzt:
		befund = true
	var s := "Interner USB-3.2-Gen-1-Header, 19-polig (2 × 10, ein Pin fehlt als Codierung). Versorgt die zwei blauen USB-A-Buchsen vorn am Gehäuse.\n"
	s += "Die Pins sind dünn und verbiegen leicht: Stecker gerade und ohne Kraft aufstecken, die abgeschrägte Ecke zeigt zur Codierung.\n"
	if sitzt:
		s += "Zustand: Stecker sitzt bündig auf allen Pins"
	else:
		s += "Zustand: Stecker ABGERUTSCHT – hängt schräg, eine Seite etwa 4 mm über den Pins. Das Frontkabel steht unter Zug."
	return s


func set_sitzt(s: bool) -> void:
	sitzt = s
	if _stecker:
		_stecker.position = Vector3(0.004 if not s else 0.0, 0.0, 0.0)
		_stecker.rotation_degrees.z = 0.0 if s else 12.0


func aufstecken() -> void:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return
	pc.eingriff.emit("front_usb")
	if sitzt:
		Game.msg("Der Stecker sitzt bereits bündig.")
		return
	set_sitzt(true)
	Game.add_time(20)
	if Game.fall:
		Game.fall.log_event("Stecker des USB-3.2-Headers (U32G1_12) gerade aufgesteckt")
	Game.msg("Stecker gerade auf den Header gesetzt, Codierung passt, sitzt bündig.")


## Die Frontbuchsen haben Strom und Daten.
func front_aktiv() -> bool:
	return sitzt


func ist_front(p: Port) -> bool:
	return p == pc.ports.get("front_usb1") or p == pc.ports.get("front_usb2")
