class_name GpuSitz
extends Node3D
## Sitz der Grafikkarte im PCIe-x16-Steckplatz des Gaming-PC (Auftrag 2.10): Nach einem Transport kann die schwere Karte
## aus dem Slot rutschen, wenn die Halteklammer (PCIe-Retention-Clip) nicht eingerastet war. Die Kontakte haben dann
## keinen Kontakt, das Board erkennt keine Karte und schaltet auf die Prozessorgrafik um: Der Monitor an der Karte
## bleibt schwarz, die Mainboard-Ausgänge liefern Bild, der Geräte-Manager zeigt nur die integrierte Grafik.
## Koordinaten: lokal zur Grafikkarte (GamingPC._gpu_knoten, Mitte des Kühlers), −X = zum Mainboard, −Z = zur Gehäusefront.

var sitzt := true
var befund := false   ## Sichtprüfung bei schiefer Karte gemacht
var pc: GamingPC
var _klammer: MeshInstance3D
var _gold: MeshInstance3D   ## sichtbarer Streifen der Kontaktleiste, wenn die Karte nicht sitzt
var _pos0: Vector3


func baue(p: GamingPC) -> void:
	pc = p
	var c := Clickable.new()
	c.display_name = "PCIe-x16-Steckplatz mit Halteklammer"
	c.position = Vector3(-0.0285, 0.032, -0.133)
	add_child(c)
	_klammer = Build.box(c, Vector3(0.007, 0.012, 0.008), Vector3(-0.028, 0.002, 0), Color(0.45, 0.46, 0.48))
	Build.collider(c, Vector3(0.064, 0.018, 0.022))   # ragt über die Karte, damit der ATX-Stecker daneben ihn nicht verdeckt
	c.prompt_cb = func(_p): return "Grafikkarte im PCIe-Slot – %s" % ("sitzt fest, Klammer eingerastet" if sitzt else "[E] gerade in den Slot drücken, bis die Klammer einrastet")
	c.on_interact = func(_p): eindruecken()
	c.inspect_cb = _inspect
	_gold = Build.box(self, Vector3(0.0025, 0.0016, 0.085), Vector3(-0.0505, 0.0163, PcDetails.X16_Z - 0.065), Color(0.85, 0.68, 0.2))
	_pos0 = pc._gpu_knoten.position
	set_sitzt(true)


func _inspect() -> String:
	if not sitzt:
		befund = true
	var s := "PCIe-x16-Steckplatz: Die Karte steckt mit ihrer Kontaktleiste im Slot, hinten hält sie die Slotblende (Schraube), am vorderen Slotende die Halteklammer. Die liegt unter der Karte; der Entriegelungsschieber am Boardrand zeigt ihre Stellung und bewegt sie.\n"
	s += "Rutscht die Karte heraus, erkennt das Mainboard sie nicht und nimmt die Prozessorgrafik.\n"
	if sitzt:
		s += "Zustand: Kontaktleiste ganz im Slot, Halteklammer eingerastet."
	else:
		s += "Zustand: Karte vorne rund 3 mm angehoben, ein Streifen Gold der Kontaktleiste ist sichtbar, Halteklammer offen."
	return s


func set_sitzt(s: bool) -> void:
	sitzt = s
	pc.gpu_slot_ok = s
	var k: Node3D = pc._gpu_knoten
	if k:
		# vorne (−Z) ein Stück aus dem Slot: Karte kippt vom Mainboard weg
		k.position = _pos0 + (Vector3.ZERO if s else Vector3(0.004, 0, 0))
		k.rotation_degrees.y = 0.0 if s else -3.0
	if _gold:
		_gold.visible = not s
	if _klammer:
		_klammer.rotation_degrees.z = 0.0 if s else 35.0


func eindruecken() -> void:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return
	pc.eingriff.emit("gpu_slot")
	if sitzt:
		Game.msg("Die Grafikkarte sitzt fest im Slot.")
		return
	if pc.state != OfficePC.S.OFF:
		Game.msg("Nicht im laufenden Betrieb: erst ausschalten und vom Netz trennen.")
		return
	set_sitzt(true)
	Game.add_time(45)
	if Game.fall:
		Game.fall.log_event("Grafikkarte gerade in den PCIe-Slot gedrückt, Halteklammer eingerastet, Slotblende verschraubt")
	Game.msg("Klick – die Karte sitzt bündig im Slot, die Halteklammer ist eingerastet. Slotblende verschraubt.")
