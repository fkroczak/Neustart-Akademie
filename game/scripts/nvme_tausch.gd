class_name NvmeTausch
extends Node3D
## Defekte NVMe-SSD im Gaming-PC (Auftrag 2.8): Die M.2-SSD in M2_1 meldet sich nicht mehr – UEFI zeigt „Nicht
## vorhanden“, der PC findet kein Startlaufwerk. Gegenprobe: SSD ausbauen und neu stecken (bleibt unerkannt), dann
## die Ersatz-SSD aus dem Ersatzteilkarton einsetzen. Die neue SSD ist leer (`Datentraeger.nvme_os` = false), bis
## das Systemabbild zurückgespielt oder neu installiert wird.
## Koordinaten: lokal zum Innenraum des GamingPC (interior), M.2-Steckplatz zwischen PCIe-x16 und CPU-Kühler.

const ERSATZ := "Ersatz-SSD Kronwerk NVMe 1 TB"
const KARTON_PLATZ := Vector3(-0.62, 0.0, 0.12)   ## lokal zur Werkbank, auf der Matte

var pc: GamingPC
var zustand := "defekt"     ## "defekt" (steckt, unerkannt), "ab" (alte SSD ausgebaut), "neu" (Ersatz-SSD steckt)
var neu_gesteckt := false   ## Gegenprobe: alte SSD aus- und wieder eingebaut
var karton: Clickable
var _ssd: Node3D
var _etikett: Label3D


func baue(p: GamingPC) -> void:
	pc = p
	var ix := -GamingPC.GW / 2 + 0.006
	var c := Clickable.new()
	c.display_name = "M.2-Steckplatz M2_1"
	c.position = Vector3(ix + 0.003, 0.264, 0.075)   # zwischen Grafikkarte und CPU-Kühler
	add_child(c)
	Build.box(c, Vector3(0.002, 0.006, 0.006), Vector3(0, 0, 0.044), Color(0.05, 0.05, 0.05))   # Buchse
	_ssd = Build.box(c, Vector3(0.0015, 0.022, 0.08), Vector3(0.001, 0, 0), Color(0.12, 0.3, 0.2))
	Build.box(_ssd, Vector3(0.0006, 0.014, 0.02), Vector3(0.001, 0, -0.012), Color(0.08, 0.08, 0.09))   # Controller
	Build.box(_ssd, Vector3(0.0006, 0.016, 0.022), Vector3(0.001, 0, 0.016), Color(0.1, 0.1, 0.11))     # Flash
	_etikett = Build.label(_ssd, "NVMe 1TB", Vector3(0.0012, 0.0, 0.033), 12, Color(0.9, 0.9, 0.9), 0.00025)
	_etikett.rotation_degrees.y = 90
	Build.collider(c, Vector3(0.012, 0.03, 0.09))
	c.prompt_cb = func(_p): return _prompt()
	c.on_interact = func(_p): benutzen()
	c.inspect_cb = func(): return _inspect()
	pc.speicher.nvme_da = false


func _prompt() -> String:
	match zustand:
		"defekt":
			return "M.2-Steckplatz M2_1 – NVMe-SSD 1 TB · [E] ausbauen (M.2-Schraube lösen)"
		"ab":
			return "M.2-Steckplatz M2_1 (leer) – [E] SSD einsetzen und verschrauben"
	return "M.2-Steckplatz M2_1 – Ersatz-SSD sitzt, verschraubt"


func _inspect() -> String:
	var t := "M.2-Steckplatz M2_1, PCIe 4.0 x4, unter dem CPU-Kühler. SSD schräg (etwa 30°) einstecken, flach drücken, mit der kleinen Schraube sichern.\n"
	match zustand:
		"defekt":
			t += "NVMe-SSD 1 TB (Systemlaufwerk C:). Äußerlich unauffällig – ob der Controller noch antwortet, zeigt nur das UEFI (Speicherkonfiguration)."
		"ab":
			t += "Leer. Die alte SSD liegt neben dem PC."
		_:
			t += "Ersatz-SSD Kronwerk NVMe 1 TB, fabrikneu und leer."
	return t


func benutzen() -> void:
	if zustand == "neu":
		Game.msg("Die Ersatz-SSD sitzt.")
		return
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return
	if pc.state != OfficePC.S.OFF:
		Game.msg("Der PC läuft noch. Erst ausschalten und den Netzstecker ziehen.")
		return
	if Game.fall and not Game.fall.werkzeug.has("Schraubendreher"):
		Game.msg("Für die M.2-Schraube brauchst du einen Schraubendreher (Schublade „Werkzeug“).")
		return
	pc.eingriff.emit("nvme")
	if zustand == "defekt":
		zustand = "ab"
		_ssd.visible = false
		Game.add_time(60, "schrauben")
		Game.msg("M.2-Schraube gelöst, SSD springt schräg hoch und lässt sich herausziehen.")
		if Game.fall:
			Game.fall.log_event("NVMe-SSD aus M2_1 ausgebaut")
		return
	# Leer: Ersatz-SSD einsetzen, falls in der Hand, sonst die alte wieder
	var ersatz: bool = Game.fall != null and Game.fall.werkzeug.has(ERSATZ)
	Game.add_time(60, "schrauben")
	_ssd.visible = true
	if ersatz:
		Game.fall.werkzeug.erase(ERSATZ)
		zustand = "neu"
		_etikett.text = "NVMe 1TB NEU"
		pc.speicher.nvme_da = true
		pc.speicher.nvme_os = false
		Game.msg("Ersatz-SSD schräg eingesteckt, flach gedrückt und verschraubt.")
	else:
		zustand = "defekt"
		neu_gesteckt = true
		Game.msg("Alte SSD wieder eingesteckt und verschraubt (Gegenprobe: sitzt sie nur schlecht?).")
	if Game.fall:
		Game.fall.log_event("%s in M2_1 eingesetzt" % ("Ersatz-SSD" if ersatz else "Alte SSD wieder"))
		if Game.fall.has_method("nvme_eingesetzt"):
			Game.fall.nvme_eingesetzt(ersatz)


## Ersatzteilkarton mit der neuen SSD auf der Werkbank.
func karton_aufstellen(bench: Node3D) -> void:
	karton = Clickable.new()
	karton.display_name = "Ersatzteilkarton (NVMe-SSD)"
	bench.add_child(karton)
	karton.position = KARTON_PLATZ + Vector3(0, Workbench.TOP, 0)
	Build.box(karton, Vector3(0.16, 0.03, 0.12), Vector3(0, 0.015, 0), Color(0.62, 0.47, 0.3))
	var l := Build.label(karton, "Kronwerk NVMe\n1 TB M.2 2280", Vector3(0, 0.0305, 0), 32, Color(0.15, 0.12, 0.1), 0.0005)
	l.rotation_degrees.x = -90
	Build.collider(karton, Vector3(0.16, 0.03, 0.12), Vector3(0, 0.015, 0))
	karton.prompt_cb = func(_p): return "Ersatzteilkarton – %s" % ("[E] Ersatz-SSD entnehmen" if not _entnommen() else "leer (SSD entnommen)")
	karton.on_interact = func(_p): entnehmen()
	karton.inspect_text = "Ersatz-SSD aus dem Lager: Kronwerk NVMe 1 TB, M.2 2280, PCIe 4.0 x4 – gleiche Bauform und Größe wie die alte."


func _entnommen() -> bool:
	return zustand == "neu" or (Game.fall != null and Game.fall.werkzeug.has(ERSATZ))


func entnehmen() -> void:
	if _entnommen():
		Game.msg("Der Karton ist leer.")
		return
	Game.add_time(20)
	Game.fall.werkzeug[ERSATZ] = true
	Game.msg("Ersatz-SSD entnommen (antistatische Hülle).")
	Game.fall.log_event("Ersatz-SSD aus dem Ersatzteilkarton genommen")


func _exit_tree() -> void:
	if is_instance_valid(karton):
		karton.queue_free()
