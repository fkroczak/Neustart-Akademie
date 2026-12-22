class_name GpuTausch
extends Node3D
## Tausch der Grafikkarte im Gaming-PC (Auftrag 2.7, defekter Grafikspeicher): Karte ausbauen (12V-2x6-Stecker
## abziehen, zwei Slotschrauben lösen, Rastnase am PCIe-x16-Steckplatz drücken) und die Austauschkarte aus dem
## Ersatzteilkarton einsetzen; danach muss der 12V-2x6-Stecker wieder bis zum Klick aufgesteckt werden (GpuStrom).
## Ohne Karte liefern die Mainboard-Ausgänge Bild (Gegenprobe über die Prozessorgrafik).
## Koordinaten: lokal zum Innenraum des GamingPC (interior), Ursprung = Innenraum-Ursprung.

const ERSATZ := "Austauschkarte Nordlicht GX 7700"
const KARTON_PLATZ := Vector3(-0.62, 0.0, 0.12)   ## lokal zur Werkbank, auf der Matte

var pc: GamingPC
var ausgebaut := false   ## defekte Karte ausgebaut
var neu := false         ## Austauschkarte steckt
var karton: Clickable


func baue(p: GamingPC) -> void:
	pc = p
	var c := Clickable.new()
	c.display_name = "Grafikkarte (PCIe-x16)"
	c.position = pc._gpu_knoten.position + Vector3(0, -0.005, 0.04)
	add_child(c)
	Build.collider(c, Vector3(0.1, 0.03, 0.2))
	c.prompt_cb = func(_p): return _prompt()
	c.on_interact = func(_p): benutzen()
	c.inspect_cb = func(): return _inspect()


func _prompt() -> String:
	if pc.gpu_da:
		return "Grafikkarte Nordlicht GX 7700%s – [E] ausbauen (12V-2x6 ab, Slotschrauben, PCIe-Rastnase)" % (" (Austauschkarte)" if neu else "")
	return "PCIe-x16-Steckplatz (leer) – [E] Austauschkarte einsetzen"


func _inspect() -> String:
	if not pc.gpu_da:
		return "PCIe-x16-Steckplatz, oberster Slot (direkt an der CPU angebunden).\nOhne Grafikkarte schaltet das UEFI auf die Prozessorgrafik: Bild kommt dann aus den Ausgängen an der I/O-Blende (Mainboard)."
	var t := "Grafikkarte Nordlicht GX 7700 (fiktiv), PCIe 4.0 x16, 12 GB GDDR6.\nGehalten von zwei Slotschrauben am Gehäuse und der Rastnase am Ende des Steckplatzes.\n"
	t += "Ausbau: stromlos und mit ESD-Armband, 12V-2x6 abziehen (Rastnase drücken), Schrauben lösen, Rastnase am Slot drücken, Karte gerade herausziehen."
	if pc.gpu_vram_defekt:
		t += "\nÄußerlich unauffällig: Defekter Grafikspeicher (VRAM) sieht man der Karte nicht an – nur am Bild."
	return t


func benutzen() -> void:
	if pc.gpu_da:
		ausbauen()
	else:
		einsetzen()


func ausbauen() -> void:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return
	if pc.state != OfficePC.S.OFF:
		Game.msg("Der PC läuft noch. Erst herunterfahren und den Netzstecker ziehen.")
		return
	if not pc.schrauben.alle_lose("gpu"):
		Game.msg("Die Karte ist noch an der Slotblende verschraubt: erst die zwei Slotschrauben hinten lösen.")
		return
	for n in ["gpu_dp1", "gpu_dp2", "gpu_dp3", "gpu_hdmi"]:
		if pc.ports.has(n) and pc.ports[n].plug != null:
			Game.msg("Erst das Monitorkabel von der Grafikkarte abziehen (hinten in den Slotblenden).")
			return
	pc.eingriff.emit("gpu")
	Game.add_time(120, "schrauben")
	pc.gpu_strom.set_sitzt(false)
	pc.gpu_eingebaut(false)
	ausgebaut = true
	Game.msg("Grafikkarte ausgebaut: 12V-2x6 ab, Rastnase am Slot gedrückt, Karte gerade herausgezogen. Ohne Karte liefert jetzt das Mainboard Bild.")
	if Game.fall:
		Game.fall.log_event("Grafikkarte ausgebaut%s" % (" (defekte Karte, Garantie)" if pc.gpu_vram_defekt else ""))
		if Game.fall.has_method("gpu_ausgebaut"):
			Game.fall.gpu_ausgebaut()


func einsetzen() -> void:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return
	if pc.state != OfficePC.S.OFF:
		Game.msg("Der PC läuft noch. Erst herunterfahren und den Netzstecker ziehen.")
		return
	var hat_ersatz: bool = Game.fall != null and Game.fall.werkzeug.has(ERSATZ)
	var hat_alt: bool = ausgebaut and not neu and not hat_ersatz
	if not hat_ersatz and not hat_alt:
		Game.msg("Keine Karte zur Hand: Die Austauschkarte liegt im Ersatzteilkarton auf der Werkbank.")
		return
	pc.eingriff.emit("gpu")
	Game.add_time(120, "schrauben")
	if hat_ersatz:
		Game.fall.werkzeug.erase(ERSATZ)
		pc.gpu_vram_defekt = false
		neu = true
	pc.gpu_eingebaut(true)
	pc.gpu_strom.set_sitzt(false)
	Game.msg("%s eingesetzt, Rastnase am Slot hat geklickt. Jetzt die zwei Slotschrauben festziehen und den 12V-2x6-Stecker aufstecken – bis es klickt." % ("Austauschkarte" if hat_ersatz else "Alte Karte wieder"))
	if Game.fall:
		Game.fall.log_event("%s eingesetzt" % ("Austauschkarte" if hat_ersatz else "Defekte Karte wieder"))
		if Game.fall.has_method("gpu_eingesetzt"):
			Game.fall.gpu_eingesetzt(hat_ersatz)


## Ersatzteilkarton mit der Austauschkarte (Vorabtausch über die Garantie) auf der Werkbank.
func karton_aufstellen(bench: Node3D) -> void:
	karton = Clickable.new()
	karton.display_name = "Ersatzteilkarton (Austauschkarte)"
	bench.add_child(karton)
	karton.position = KARTON_PLATZ + Vector3(0, Workbench.TOP, 0)
	Build.box(karton, Vector3(0.34, 0.09, 0.16), Vector3(0, 0.045, 0), Color(0.62, 0.47, 0.3))
	Build.box(karton, Vector3(0.342, 0.004, 0.04), Vector3(0, 0.091, 0), Color(0.75, 0.68, 0.5))
	var l := Build.label(karton, "RMA-Vorabtausch\nNordlicht GX 7700", Vector3(0, 0.05, -0.081), 32, Color(0.15, 0.12, 0.1), 0.0007)
	l.rotation_degrees.y = 180
	Build.collider(karton, Vector3(0.34, 0.09, 0.16), Vector3(0, 0.045, 0))
	karton.prompt_cb = func(_p): return "Ersatzteilkarton – %s" % ("[E] Austauschkarte entnehmen" if not _entnommen() else "leer (Karte entnommen)")
	karton.on_interact = func(_p): entnehmen()
	karton.inspect_text = "Austauschkarte vom Hersteller (Vorabtausch über die Garantie): gleiches Modell, Nordlicht GX 7700, 12 GB.\nDie defekte Karte geht im selben Karton zurück."


func _entnommen() -> bool:
	return neu or (Game.fall != null and Game.fall.werkzeug.has(ERSATZ))


func entnehmen() -> void:
	if _entnommen():
		Game.msg("Der Karton ist leer.")
		return
	Game.add_time(30)
	Game.fall.werkzeug[ERSATZ] = true
	Game.msg("Austauschkarte entnommen (antistatische Hülle). Einsetzen am leeren PCIe-x16-Steckplatz.")
	Game.fall.log_event("Austauschkarte aus dem Ersatzteilkarton genommen")


func _exit_tree() -> void:
	if is_instance_valid(karton):
		karton.queue_free()
