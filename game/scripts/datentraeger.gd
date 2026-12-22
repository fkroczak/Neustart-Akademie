class_name Datentraeger
extends Node3D
## Datenträger im GamingPC (Auftrag 1.8): NVMe-SSD im M.2-Steckplatz (System, C:) und eine
## 3,5"-SATA-Festplatte (Daten, D:) auf der Netzteilabdeckung, verbunden über ein SATA-Datenkabel
## mit dem Mainboard-Port SATA1. Ein defektes Kabel (Rastnase abgebrochen, Leiter geknickt) lässt
## die Platte aus Sicht von UEFI und OS verschwinden („Nicht vorhanden“), obwohl sie Strom hat und anläuft.
## Auftrag 2.1 (system_hdd): Das System liegt auf einer alternden 500-GB-HDD mit wachsenden SMART-Fehlern
## (kein NVMe); eine 2,5"-SATA-SSD wird an SATA2 nachgerüstet, per Clonezilla geklont, die Altplatte ausgebaut.
## Lokal: Kind des Innenlebens (interior), gleiche Achsen wie der PC; Glasseite bei +X, Front bei -Z.

## Startkonfiguration (BCD) auf der EFI-Partition defekt (Auftrag 3.6): Startfehler 0xc000000f
var bcd_defekt := false
## Laufwerksbuchstabe der EFI-Partition in der Wiederherstellung (diskpart assign), "" = keiner
var esp_buchstabe := ""
var volumes_gelistet := false
var pc = null                  ## GamingPC
var kabel := "ok"              ## "ok", "defekt", "ab", "neu"
var system_hdd := false        ## System (C:) auf der HDD, kein NVMe (Auftrag 2.1)
var smart_defekt := false      ## HDD mit wachsenden SMART-Fehlern
var smart_gelesen := 0         ## wie oft die SMART-Werte ausgelesen wurden
var hdd_da := true             ## HDD eingebaut und angeschlossen
var nvme_da := true            ## NVMe-SSD in M2_1 (Barebone-Montage 2.6: erst nach dem Einbau)
var nvme_os := true            ## Fenster OS auf der NVMe-SSD installiert
var os_sata_modus := "AHCI"    ## Controller-Modus, in dem das System installiert wurde (Auftrag 3.1)
var ssd := false               ## 2,5"-SSD an SATA2 eingebaut
var ssd_geklont := false       ## vollständiger Klon des Systems auf der SSD
var hdd_geloescht := false     ## HDD vom (leeren) Ziel überschrieben – Kundendaten verloren
var _hdd: Clickable
var _ssd_mesh: Node3D
var _kabel_mesh: MeshInstance3D
var _knick: MeshInstance3D


func baue(pc_, ix: float) -> Datentraeger:
	pc = pc_
	# 3,5"-Festplatte liegend auf der Netzteilabdeckung vorn (101,6 × 26,1 × 147 mm)
	var hdd := Clickable.new()
	_hdd = hdd
	hdd.display_name = "Festplatte 3,5\" (SATA)"
	hdd.position = Vector3(0.02, 0.118, -0.12)
	add_child(hdd)
	Build.box(hdd, Vector3(0.1016, 0.0261, 0.147), Vector3.ZERO, Color(0.55, 0.57, 0.6))
	Build.box(hdd, Vector3(0.09, 0.001, 0.12), Vector3(0, 0.0135, 0.005), Color(0.75, 0.76, 0.78))
	var hl := Build.label(hdd, "SATA 6Gb/s", Vector3(0, 0.0142, 0.01), 24, Color(0.15, 0.15, 0.15), 0.00035)
	hl.rotation_degrees.x = -90
	Build.collider(hdd, Vector3(0.1, 0.028, 0.145))
	hdd.prompt_cb = func(_p): return _hdd_prompt()
	hdd.on_alt = func(_p): _hdd_ausbauen()
	hdd.inspect_cb = func(): return _hdd_ansicht()
	# Schacht für eine 2,5"-SSD (100 × 70 × 7 mm) auf der Netzteilabdeckung hinter der HDD
	var sl := Clickable.new()
	sl.display_name = "2,5\"-Laufwerksschacht"
	sl.position = Vector3(0.02, 0.108, 0.07)
	add_child(sl)
	Build.box(sl, Vector3(0.075, 0.002, 0.105), Vector3(0, -0.003, 0), Color(0.2, 0.2, 0.22))
	_ssd_mesh = Node3D.new()
	sl.add_child(_ssd_mesh)
	Build.box(_ssd_mesh, Vector3(0.07, 0.007, 0.1), Vector3.ZERO, Color(0.2, 0.2, 0.22))
	var sll := Build.label(_ssd_mesh, "SSD 500 GB", Vector3(0, 0.0038, 0), 24, Color(0.85, 0.85, 0.88), 0.00035)
	sll.rotation_degrees.x = -90
	Build.box(_ssd_mesh, Vector3(0.008, 0.0015, 0.06), Vector3(-0.03, 0.006, -0.06), Color(0.75, 0.1, 0.1))   # SATA-Datenkabel
	_ssd_mesh.visible = false
	Build.collider(sl, Vector3(0.08, 0.02, 0.11))
	sl.prompt_cb = func(_p): return "2,5\"-SSD an SATA2 (500 GB) – [F] ansehen" if ssd else "2,5\"-Laufwerksschacht (frei) – [E] SSD einbauen und an SATA2 anschließen"
	sl.on_interact = func(_p): _ssd_einbauen()
	sl.inspect_cb = func(): return "2,5\"-Schacht auf der Netzteilabdeckung. Eine SATA-SSD braucht zwei Kabel: SATA-Strom (15-polig, vom Netzteil) und SATA-Daten (7-polig, zum Mainboard).%s" % (
		"\nEingebaut: SATA-SSD 500 GB an SATA2%s." % (", geklontes System" if ssd_geklont else ", leer") if ssd else "")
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


func _hdd_prompt() -> String:
	if not hdd_da:
		return "Festplattenschacht 3,5\" (leer – Altplatte ausgebaut)"
	if system_hdd:
		return "Festplatte 3,5\" (System, 500 GB) – [F] ansehen · [R] ausbauen"
	return "Festplatte 3,5\" (Daten) – [F] ansehen"


func _hdd_ansicht() -> String:
	if system_hdd:
		return "3,5\"-Festplatte 500 GB, 7200 U/min, SATA 6 Gb/s, Baujahr vor sechs Jahren. Systemlaufwerk C:.\nBeim Zugriff ist ab und zu ein leises Klacken zu hören – der Lesekopf sucht und setzt neu an.\nNicht von außen beurteilen: SMART-Werte auslesen (smartctl)."
	return "3,5\"-Festplatte 2 TB, SATA 6 Gb/s. Strom über den 15-poligen SATA-Stromstecker, Daten über das 7-polige SATA-Datenkabel zum Mainboard.\nLäuft an (leises Surren beim Start) – Strom kommt also an.%s" % (
		" Das Datenkabel daneben sieht geknickt aus." if kabel == "defekt" else "")


func _ssd_einbauen() -> void:
	if ssd or not _im_gehaeuse("ssd"):
		return
	if not Game.fall.werkzeug.has("2,5\"-SATA-SSD 500 GB"):
		Game.msg("Dafür brauchst du eine 2,5\"-SATA-SSD – Schublade „Ersatzteile“.")
		return
	if not Game.fall.werkzeug.has("SATA-Datenkabel"):
		Game.msg("Für SATA2 brauchst du noch ein SATA-Datenkabel – Schublade „Kabel“.")
		return
	ssd = true
	_ssd_mesh.visible = true
	Game.add_time(180)
	Game.fall.log_event("SSD 500 GB eingebaut: SATA-Strom vom Netzteil, Datenkabel an SATA2")
	Game.msg("SSD in den 2,5\"-Schacht geschraubt, SATA-Strom und Datenkabel (SATA2) angeschlossen.")


func _hdd_ausbauen() -> void:
	if not system_hdd or not hdd_da or not _im_gehaeuse("hdd"):
		return
	hdd_da = false
	for c in _hdd.get_children():
		if c is MeshInstance3D or c is Label3D:
			c.visible = false
	_kabel_mesh.visible = false
	Game.add_time(120)
	Game.fall.werkzeug["Altplatte"] = true
	Game.fall.log_event("Alte HDD abgeklemmt und ausgebaut (bleibt Eigentum des Kunden)")
	Game.msg("Kabel abgezogen, vier Schrauben gelöst, alte HDD ausgebaut. Sie gehört dem Kunden – mit zurückgeben.")


## Barebone ohne Datenplatte (Auftrag 2.6): HDD und SATA-Kabel nicht eingebaut.
func hdd_ausblenden() -> void:
	hdd_da = false
	for n in [_hdd, _kabel_mesh.get_parent()]:
		n.visible = false
		for c in n.get_children():
			if c is CollisionShape3D:
				c.disabled = true


## Startlaufwerk nach Bootreihenfolge: "nvme", "hdd", "ssd" oder "" (kein Startlaufwerk).
func boot_quelle() -> String:
	if not system_hdd:
		return "nvme" if nvme_da and nvme_os else ""
	if hdd_da and not hdd_geloescht:
		return "hdd"
	if ssd and ssd_geklont:
		return "ssd"
	return ""


## Rohwerte der kritischen SMART-Attribute; sie wachsen mit der Betriebszeit.
func smart_werte() -> Dictionary:
	var h: float = (Game.fall.game_time if Game.fall else 0.0) / 600.0
	return {"5": 184 + int(h) * 6, "187": 31 + int(h), "197": 23 + int(h) * 2, "198": 23 + int(h) * 2}


## Bericht wie `smartctl -H -A /dev/sda` (gekürzt auf die kritischen Attribute).
func smart_text() -> String:
	var w := smart_werte()
	var s := "> smartctl -H -A /dev/sda   (HDD 500 GB)\n"
	s += "SMART overall-health: PASSED\n\n"
	s += "5 Reallocated_Sector_Ct: %d\n187 Reported_Uncorrect: %d\n" % [w["5"], w["187"]]
	s += "197 Current_Pending_Sector: %d\n198 Offline_Uncorrectable: %d" % [w["197"], w["198"]]
	return s


func set_kabel(z: String) -> void:
	kabel = z
	_kabel_mesh.visible = z != "ab"
	_knick.visible = z == "defekt"


## Platte am SATA1 erkannt (Kabel in Ordnung).
func hdd_erkannt() -> bool:
	return kabel in ["ok", "neu"] and hdd_da


## Seite „Speicher“ im UEFI-Setup.
func bios_text() -> String:
	var s := "%s UEFI-Setup   Erweitert > Speicherkonfiguration\n\n" % pc.post_logo.split("\n")[0]
	s += "M.2_1 (PCIe 4.0 x4):   %s\n" % ("Nicht vorhanden" if system_hdd or not nvme_da else "NVMe-SSD 1 TB")
	s += "SATA1:   %s\n" % (("HDD %s (SATA 6Gb/s)" % ("500 GB" if system_hdd else "2 TB")) if hdd_erkannt() else "Nicht vorhanden")
	s += "SATA2:   %s\n" % ("SSD 500 GB (SATA 6Gb/s)" if ssd else "Nicht vorhanden")
	s += "SATA-Modus: %s    SATA1/SATA2: Aktiviert\n\n" % pc.cmos.sata_modus
	s += "Esc = Verlassen ohne Speichern"
	return s


## Laufwerke, die das OS anzeigt.
func laufwerke_text() -> String:
	if system_hdd:
		var q := boot_quelle()
		var t := "Laufwerke: C: System (%s)" % ("SSD 500 GB" if q == "ssd" else "HDD 500 GB")
		if ssd and q == "hdd":
			t += " · SSD 500 GB%s" % (" (Klon)" if ssd_geklont else " (nicht initialisiert)")
		return t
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
