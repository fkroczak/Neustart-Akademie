class_name Datentraeger
extends Node3D
## Datenträger im GamingPC (Auftrag 1.8): NVMe-SSD im M.2-Steckplatz (System, C:) und eine
## 3,5"-SATA-Festplatte (Daten, D:) auf der Netzteilabdeckung, verbunden über ein SATA-Datenkabel
## mit dem Mainboard-Port SATA1. Ein defektes Kabel (Rastnase abgebrochen, Leiter geknickt) lässt
## die Platte aus Sicht von UEFI und OS verschwinden („Nicht vorhanden“), obwohl sie Strom hat und anläuft.
## Lokal: Kind des Innenlebens (interior), gleiche Achsen wie der PC; Glasseite bei +X, Front bei -Z.

var pc = null                  ## GamingPC
var kabel := "ok"              ## "ok", "defekt", "ab", "neu"
var _kabel_mesh: MeshInstance3D
var _knick: MeshInstance3D


func baue(pc_, ix: float) -> Datentraeger:
	pc = pc_
	# 3,5"-Festplatte liegend auf der Netzteilabdeckung vorn (101,6 × 26,1 × 147 mm)
	var hdd := Clickable.new()
	hdd.display_name = "Festplatte 3,5\" (2 TB, SATA)"
	hdd.position = Vector3(0.02, 0.118, -0.12)
	add_child(hdd)
	Build.box(hdd, Vector3(0.1016, 0.0261, 0.147), Vector3.ZERO, Color(0.55, 0.57, 0.6))
	Build.box(hdd, Vector3(0.09, 0.001, 0.12), Vector3(0, 0.0135, 0.005), Color(0.75, 0.76, 0.78))
	var hl := Build.label(hdd, "2 TB SATA 6Gb/s", Vector3(0, 0.0142, 0.01), 24, Color(0.15, 0.15, 0.15), 0.00035)
	hl.rotation_degrees.x = -90
	Build.collider(hdd, Vector3(0.1, 0.028, 0.145))
	hdd.prompt_cb = func(_p): return "Festplatte 3,5\" (Daten) – [F] ansehen"
	hdd.inspect_cb = func(): return "3,5\"-Festplatte 2 TB, SATA 6 Gb/s. Strom über den 15-poligen SATA-Stromstecker, Daten über das 7-polige SATA-Datenkabel zum Mainboard.\nLäuft an (leises Surren beim Start) – Strom kommt also an.%s" % (
		" Das Datenkabel daneben sieht geknickt aus." if kabel == "defekt" else "")
	# SATA-Datenkabel (rot, flach) von der Platte zum Port SATA1 am unteren Mainboardrand
	var k := Clickable.new()
	k.display_name = "SATA-Datenkabel"
	k.position = Vector3((ix + 0.02) / 2.0, 0.135, -0.07)
	add_child(k)
	_kabel_mesh = Build.box(k, Vector3(0.09, 0.0015, 0.008), Vector3.ZERO, Color(0.75, 0.1, 0.1))
	_knick = Build.box(k, Vector3(0.012, 0.006, 0.009), Vector3(0.01, 0.003, 0), Color(0.6, 0.08, 0.08))
	_knick.rotation_degrees.z = 50
	Build.box(self, Vector3(0.004, 0.012, 0.01), Vector3(ix + 0.004, 0.14, -0.07), Color(0.1, 0.1, 0.1))   # Port SATA1
	var pl := Build.label(self, "SATA1", Vector3(ix + 0.0022, 0.155, -0.07), 16, Color(0.9, 0.9, 0.9), 0.0002)
	pl.rotation_degrees.y = 90
	Build.collider(k, Vector3(0.09, 0.02, 0.03))
	k.prompt_cb = func(_p): return _prompt()
	k.on_interact = func(_p): _taste_e()
	k.on_alt = func(_p): _taste_r()
	k.inspect_cb = func(): return _ansicht()
	return self


func set_kabel(z: String) -> void:
	kabel = z
	_kabel_mesh.visible = z != "ab"
	_knick.visible = z == "defekt"


## Platte am SATA1 erkannt (Kabel in Ordnung).
func hdd_erkannt() -> bool:
	return kabel in ["ok", "neu"]


## Seite „Speicher“ im UEFI-Setup.
func bios_text() -> String:
	var s := "%s UEFI-Setup   Erweitert > Speicherkonfiguration\n\n" % pc.post_logo.split("\n")[0]
	s += "M.2_1 (PCIe 4.0 x4):   NVMe-SSD 1 TB\n"
	s += "SATA1:   %s\n" % ("HDD 2 TB (SATA 6Gb/s)" if hdd_erkannt() else "Nicht vorhanden")
	s += "SATA2:   Nicht vorhanden\n"
	s += "SATA-Modus: AHCI    SATA1/SATA2: Aktiviert\n\n"
	s += "Esc = Verlassen ohne Speichern"
	return s


## Laufwerke, die das OS anzeigt.
func laufwerke_text() -> String:
	return "Laufwerke: C: System%s" % (" · D: Daten (2 TB)" if hdd_erkannt() else "")


func _prompt() -> String:
	match kabel:
		"ab":
			return "SATA-Anschlüsse (kein Datenkabel) – [E] neues SATA-Datenkabel anstecken"
		"neu":
			return "SATA-Datenkabel (neu) – sitzt fest"
	return "SATA-Datenkabel – [R] abziehen"


func _ansicht() -> String:
	var s := "SATA-Datenkabel, 7-polig, L-förmig codiert, mit Metall-Rastnase. Verbindet Festplatte und Mainboard-Port SATA1.\n"
	match kabel:
		"defekt":
			s += "Zustand: scharf geknickt, die Rastnase am Plattenstecker ist abgebrochen – der Stecker hält nur lose."
		"ab":
			s = "Kein Datenkabel gesteckt. Festplatte und Port SATA1 sind frei."
		"neu":
			s += "Zustand: neu, beide Stecker mit Rastnase eingerastet."
		_:
			s += "Zustand: in Ordnung."
	return s


func _taste_r() -> void:
	if kabel in ["ab", "neu"] or not _im_gehaeuse("sata"):
		return
	var war := kabel
	set_kabel("ab")
	Game.add_time(20)
	Game.fall.log_event("SATA-Datenkabel abgezogen (%s)" % ("geknickt, Rastnase abgebrochen" if war == "defekt" else "in Ordnung"))
	Game.msg("SATA-Datenkabel an Platte und Mainboard abgezogen.%s" % (" Knick und abgebrochene Rastnase – das Kabel ist hinüber." if war == "defekt" else ""))


func _taste_e() -> void:
	if kabel != "ab" or not _im_gehaeuse("sata"):
		return
	if not Game.fall.werkzeug.has("SATA-Datenkabel"):
		Game.msg("Dafür brauchst du ein neues SATA-Datenkabel – Schublade „Kabel“.")
		return
	set_kabel("neu")
	Game.add_time(40)
	Game.fall.log_event("Neues SATA-Datenkabel an Festplatte und SATA1 gesteckt")
	Game.msg("Neues SATA-Datenkabel gesteckt, beide Rastnasen klicken. Kabel ohne Knick verlegt.")


func _im_gehaeuse(teil: String) -> bool:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return false
	pc.eingriff.emit(teil)
	return true
