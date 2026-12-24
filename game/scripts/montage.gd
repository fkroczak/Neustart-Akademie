class_name Montage
extends Node3D
## Komplettmontage eines Gaming-PC aus einem Barebone (Auftrag 2.6): Gehäuse mit vormontiertem
## Netzteil und Mainboard (Valtor B650 Pro, Sockel AM5); CPU, Kühler, RAM, NVMe-SSD und Grafikkarte
## kommen aus dem Kundenkarton. Reihenfolge wie in der Werkstatt: CPU (Dreieck an Dreieck, Hebel zu),
## Wärmeleitpaste, Kühler, Lüfterkabel an CPU_FAN, RAM laut Handbuch in A2/B2, M.2-SSD, Grafikkarte,
## dann EPS, 12V-2x6 und Frontpanel (F_PANEL). Ohne F_PANEL reagiert die Power-Taste nicht.
## Die einzelnen Stecker und Bauteile bleiben Sache von GamingPC; Montage hält nur, was ein
## Barebone zusätzlich braucht, und die Montagepunkte (Clickables).
## Koordinaten: lokal zum Innenraum des GamingPC (interior), ix = Mainboard-Ebene.

const CPU := "CPU (Sockel AM5)"
const RAM_KIT := "DDR5-RAM-Kit 2× 16 GB"
const NVME := "NVMe-SSD 1 TB (M.2 2280)"
const GPU := "Grafikkarte Nordlicht GX 7700"
## Inhalt des Kundenkartons in Montagereihenfolge: [Teil, Beschreibung]
const KARTON := [
	[CPU, "Prozessor, 8 Kerne, Sockel AM5 (LGA 1718), mit integrierter Grafik. Goldenes Dreieck an einer Ecke = Pin 1."],
	[RAM_KIT, "Zwei Riegel DDR5-6000, 16 GB, mit Speicherprofil (XMP/EXPO). Ohne Profil laufen sie mit 4800."],
	[NVME, "M.2-2280-SSD, PCIe 4.0 x4, 1 TB. Wird schräg eingesteckt und mit einer Schraube gehalten."],
	[GPU, "Grafikkarte, PCIe 4.0 x16, Zusatzstrom 12V-2x6, Empfehlung Netzteil 750 W."],
]

var pc: GamingPC
var cpu := false
var nvme := false
var gpu := false
var frontpanel := false
var kabel_gebunden := false
var ram_gesteckt: Array = []
var genommen: Array = []

var _sockel: MeshInstance3D
var _m2_mesh: Node3D
var _slot_click: Clickable
var _fp_mesh: MeshInstance3D
var _binder: Array = []


func baue(p: GamingPC) -> void:
	pc = p
	var ix := -GamingPC.GW / 2 + 0.006
	var schwarz := Color(0.05, 0.05, 0.05)
	# Leerer CPU-Sockel: Andruckrahmen mit Pin-1-Dreieck (nur sichtbar ohne CPU)
	_sockel = Build.box(self, Vector3(0.002, 0.05, 0.05), Vector3(ix + 0.003, 0.35, 0.09), Color(0.55, 0.56, 0.58))
	Build.box(_sockel, Vector3(0.001, 0.006, 0.006), Vector3(0.0012, -0.02, -0.02), Color(0.95, 0.8, 0.2))
	# M.2-Steckplatz unter der CPU mit SSD (22 × 80 mm)
	var m2 := Clickable.new()
	m2.display_name = "M.2-Steckplatz M2_1"
	m2.position = Vector3(ix + 0.003, 0.29, 0.075)
	add_child(m2)
	Build.box(m2, Vector3(0.002, 0.006, 0.006), Vector3(0, 0, 0.044), schwarz)   # Buchse
	_m2_mesh = Build.box(m2, Vector3(0.0015, 0.022, 0.08), Vector3(0.001, 0, 0), Color(0.12, 0.3, 0.2))
	Build.label(_m2_mesh, "NVMe 1TB", Vector3(0.0009, 0, 0), 14, Color(0.9, 0.9, 0.9), 0.00025).rotation_degrees.y = 90
	Build.collider(m2, Vector3(0.012, 0.03, 0.09))
	m2.prompt_cb = func(_p): return "M.2-Steckplatz M2_1 – %s" % ("NVMe-SSD sitzt, verschraubt" if nvme else "[E] NVMe-SSD einsetzen und verschrauben")
	m2.on_interact = func(_p): nvme_einsetzen()
	m2.inspect_cb = func(): return "M.2-Steckplatz M2_1, PCIe 4.0 x4, für SSDs 2242 bis 2280. SSD schräg (etwa 30°) einstecken, flach drücken, mit der kleinen Schraube sichern.\nZustand: %s" % ("NVMe-SSD 1 TB eingebaut" if nvme else "leer")
	# PCIe-x16-Steckplatz (Montagepunkt, solange keine Grafikkarte steckt)
	_slot_click = Clickable.new()
	_slot_click.display_name = "PCIe-x16-Steckplatz"
	_slot_click.position = Vector3(-0.035, 0.262 - 1.5 * GamingPC.SLOT, 0.065)
	add_child(_slot_click)
	Build.box(_slot_click, Vector3(0.001, 0.002, 0.08), Vector3(ix + 0.038, 0.0163, PcDetails.X16_Z - 0.065), schwarz)
	Build.collider(_slot_click, Vector3(0.1, 0.04, 0.31))
	_slot_click.prompt_cb = func(_p): return "PCIe-x16-Steckplatz (leer) – [E] Grafikkarte einsetzen und verschrauben"
	_slot_click.on_interact = func(_p): gpu_einsetzen()
	_slot_click.inspect_text = "Oberer PCIe-x16-Steckplatz (PCIe 4.0), direkt an der CPU angebunden. Vorher zwei Slotblenden hinten entfernen, Karte gerade eindrücken, bis die Verriegelung klickt, dann an der Slotblende verschrauben."
	# Frontpanel-Header F_PANEL unten am Mainboard
	var fp := Clickable.new()
	fp.display_name = "Frontpanel-Header (F_PANEL)"
	fp.position = Vector3(ix + 0.006, 0.165, -0.05)
	add_child(fp)
	Build.box(fp, Vector3(0.004, 0.006, 0.014), Vector3(-0.002, 0, 0), Color(0.15, 0.15, 0.17))
	_fp_mesh = Build.box(fp, Vector3(0.008, 0.007, 0.015), Vector3(0.004, 0, 0), Color(0.08, 0.08, 0.08))
	Build.collider(fp, Vector3(0.02, 0.02, 0.03))
	fp.prompt_cb = func(_p): return "Frontpanel-Header (F_PANEL) – %s" % ("Stecker sitzt" if frontpanel else "[E] Frontpanel-Stecker aufstecken (Power-SW, Reset, LEDs)")
	fp.on_interact = func(_p): frontpanel_stecken()
	fp.inspect_cb = func(): return "F_PANEL: Power-Taster (PWRSW), Reset, Power-LED (+/−) und HDD-LED (+/−) vom Gehäuse. Taster sind ohne Polung, LEDs nicht: Plus an Plus.\nOhne Stecker reagiert die Power-Taste am Gehäuse nicht.\nZustand: %s" % ("gesteckt (Sammelstecker, Belegung laut Handbuch)" if frontpanel else "offen – Kabel vom Gehäuse liegt lose")
	# Kabelstrang hinter dem Mainboard-Tray: Kabelmanagement
	var kb := Clickable.new()
	kb.display_name = "Kabelstrang"
	kb.position = Vector3(ix + 0.022, 0.27, -0.11)
	add_child(kb)
	Build.collider(kb, Vector3(0.03, 0.2, 0.03))
	for i in 3:
		var b := Build.box(kb, Vector3(0.016, 0.003, 0.016), Vector3(0, -0.08 + i * 0.08, 0), Color(0.92, 0.92, 0.9))
		b.visible = false
		_binder.append(b)
	kb.prompt_cb = func(_p): return "Kabelstrang – %s" % ("ordentlich gebündelt" if kabel_gebunden else "[E] mit Kabelbindern bündeln")
	kb.on_interact = func(_p): kabel_binden()
	kb.inspect_cb = func(): return "Netzteilkabel (ATX-24-Pin, EPS, 12V-2x6) und Frontpanel-Kabel.\nGebündelt und hinter dem Tray geführt: bessere Luftführung, nichts gerät in Lüfter.\nZustand: %s" % ("gebündelt" if kabel_gebunden else "lose")


## Barebone-Zustand herstellen (Fall-Vorbereitung, ohne Zeit/Meldung).
func barebone() -> void:
	cpu = false
	nvme = false
	gpu = false
	frontpanel = false
	kabel_gebunden = false
	pc.cpu_eingesetzt(false)
	pc.set_kuehlung(false, "entfernt")
	pc.kuehler_bereitlegen()
	pc.set_folie(true)   # neuer Kühler: Schutzfolie klebt noch auf der Bodenplatte
	pc.cpu_luefter.set_zustand("neu_lose")
	for s in ["A2", "B2"]:
		pc._ram_setzen(s, "ab")
	pc.gpu_eingebaut(false)
	pc.gpu_strom.set_sitzt(false)
	pc.set_eps(false)
	pc.verkabelung.eps_ab = true    # Barebone: EPS-Kabel liegt noch lose im Gehäuse
	pc.speicher.nvme_da = false
	pc.speicher.nvme_os = false
	pc.speicher.hdd_ausblenden()
	pc.cmos.xmp = false
	_aktualisieren()


func _aktualisieren() -> void:
	_sockel.visible = not cpu
	_m2_mesh.visible = nvme
	_slot_click.visible = not gpu
	for c in _slot_click.get_children():
		if c is CollisionShape3D:
			c.disabled = gpu
	_fp_mesh.visible = frontpanel
	for b in _binder:
		b.visible = kabel_gebunden


## Teil aus dem Kundenkarton nehmen (merkt sich Fall1.werkzeug).
func nehmen(teil: String) -> void:
	if genommen.has(teil):
		Game.msg("%s ist schon aus dem Karton genommen." % teil)
		return
	genommen.append(teil)
	if Game.fall:
		Game.fall.werkzeug[teil] = true
	Game.add_time(10)
	Game.msg("%s aus dem Karton genommen." % teil)


func _hat(teil: String) -> bool:
	if Game.fall and Game.fall.werkzeug.has(teil):
		return true
	Game.msg("Dafür brauchst du: %s – liegt im Kundenkarton auf der Werkbank." % teil)
	return false


func _offen(teil: String) -> bool:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return false
	pc.eingriff.emit(teil)
	return true


## [E] am Sockel: CPU einsetzen (Dreieck an Dreieck, ohne Druck, Hebel schließen).
func cpu_einsetzen() -> void:
	if cpu or not _offen("cpu") or not _hat(CPU):
		return
	cpu = true
	pc.cpu_eingesetzt(true)
	Game.add_time(90, "schrauben")
	if Game.fall:
		Game.fall.log_event("CPU eingesetzt (Pin-1-Dreieck ausgerichtet, Hebel geschlossen)")
	Game.msg("Hebel geöffnet, CPU an den Kanten gefasst, Dreieck auf Dreieck gelegt – ohne Druck. Andruckrahmen zu, Hebel eingerastet, Schutzkappe ab.")
	_aktualisieren()


## [E] am RAM-Steckplatz: Riegel aus dem Kit einsetzen. true = Montage hat die Aktion übernommen.
func ram_e(slot: String) -> bool:
	if pc.ram_zustand[slot] != "ab":
		return false
	if not _offen("ram") or not _hat(RAM_KIT):
		return true
	if ram_gesteckt.size() >= 2:
		Game.msg("Das Kit hat nur zwei Riegel.")
		return true
	ram_gesteckt.append(slot)
	pc._ram_setzen(slot, "neu")
	if Game.fall:
		Game.fall.log_event("DDR5-Riegel in %s eingesetzt" % slot)
	Game.msg("Riegel in %s – Kerbe ausgerichtet, gerade eingedrückt, beide Halteklammern klicken." % slot)
	return true


func nvme_einsetzen() -> void:
	if nvme or not _offen("m2") or not _hat(NVME):
		return
	nvme = true
	pc.speicher.nvme_da = true
	Game.add_time(60, "schrauben")
	if Game.fall:
		Game.fall.log_event("NVMe-SSD in M2_1 eingesetzt und verschraubt")
	Game.msg("SSD schräg in M2_1 gesteckt, flach gedrückt und mit der M.2-Schraube gesichert.")
	_aktualisieren()


func gpu_einsetzen() -> void:
	if gpu or not _offen("gpu") or not _hat(GPU):
		return
	if not Game.fall.werkzeug.has("Schraubendreher"):
		Game.msg("Für die Slotblenden brauchst du den Schraubendreher – Schublade „Werkzeug“.")
		return
	gpu = true
	pc.gpu_eingebaut(true)
	Game.add_time(150, "schrauben")
	if Game.fall:
		Game.fall.log_event("Grafikkarte in PCIe-x16 eingesetzt, an der Slotblende verschraubt")
	Game.msg("Zwei Slotblenden entfernt, Karte gerade in den oberen PCIe-x16-Steckplatz gedrückt – Klick. Verschraubt. Der 12V-2x6 ist noch offen.")
	_aktualisieren()


func frontpanel_stecken() -> void:
	if frontpanel or not _offen("fpanel"):
		return
	frontpanel = true
	Game.add_time(45, "schrauben")
	if Game.fall:
		Game.fall.log_event("Frontpanel-Stecker an F_PANEL gesteckt")
	Game.msg("Frontpanel-Sammelstecker an F_PANEL – Power-SW, Reset, Power-LED und HDD-LED laut Handbuch.")
	_aktualisieren()


func kabel_binden() -> void:
	if kabel_gebunden or not _offen("kabel"):
		return
	if not (Game.fall and Game.fall.werkzeug.has("Kabelbinder")):
		Game.msg("Dafür brauchst du Kabelbinder – Schublade „Werkzeug“.")
		return
	kabel_gebunden = true
	Game.add_time(240)
	if Game.fall:
		Game.fall.log_event("Kabelmanagement: Netzteil- und Frontpanelkabel gebündelt und hinter dem Tray geführt")
	Game.msg("Kabel hinter dem Mainboard-Tray geführt und mit Kabelbindern gebündelt. Nichts hängt in den Lüftern.")
	_aktualisieren()


## Alles montiert und angeschlossen (Hardware fertig).
func komplett() -> bool:
	return cpu and pc.kuehler_montiert and pc.wlp == "neu" and pc.cpu_luefter.am_cpu_fan() \
		and ram_gesteckt.size() == 2 and nvme and gpu and pc.gpu_strom.sitzt and pc.eps_sitzt and frontpanel
