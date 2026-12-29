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
var system_hdd := false:       ## System (C:) auf der HDD, kein NVMe (Auftrag 2.1)
	set(v):
		system_hdd = v
		if _hdd_etikett:   # Etikett passt zur gemeldeten Kapazität
			_hdd_etikett.text = "KRONWERK DeskStore\n%s · 7200 U/min\nSATA 6Gb/s" % ("500 GB" if v else "2 TB")
var smart_defekt := false      ## HDD mit wachsenden SMART-Fehlern
var smart_gelesen := 0         ## wie oft die SMART-Werte ausgelesen wurden
var hdd_da := true             ## HDD eingebaut und angeschlossen
var nvme_da := true            ## NVMe-SSD in M2_1 (Barebone-Montage 2.6: erst nach dem Einbau)
var nvme_os := true            ## Fenster OS auf der NVMe-SSD installiert
var os_sata_modus := "AHCI"    ## Controller-Modus, in dem das System installiert wurde (Auftrag 3.1)
var ssd := false               ## 2,5"-SSD im Schacht verschraubt
var ssd_daten := false         ## SATA-Datenkabel steckt an SSD und SATA2
var _kabel_vorher := ""        ## intaktes SATA1-Kabel abgezogen ("ok"/"neu"), liegt bereit zum Wiederanstecken
var _sd: Clickable
var ssd_geklont := false       ## vollständiger Klon des Systems auf der SSD
var hdd_geloescht := false     ## HDD vom (leeren) Ziel überschrieben – Kundendaten verloren
var _hdd: Clickable
var _hdd_etikett: Label3D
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
	# Aluguss-Rahmen, Deckel mit Etikett und Deckelschrauben, Elektronikplatine unten, Anschlüsse an der Stirnseite (+Z)
	Build.box(hdd, Vector3(0.1016, 0.0221, 0.147), Vector3(0, -0.002, 0), Color(0.5, 0.52, 0.55))
	Build.box(hdd, Vector3(0.1, 0.004, 0.145), Vector3(0, 0.011, 0), Color(0.68, 0.7, 0.72))   # Deckel
	Build.box(hdd, Vector3(0.088, 0.0004, 0.105), Vector3(0, 0.0132, -0.008), Color(0.92, 0.92, 0.9))   # Etikett
	_hdd_etikett = Build.label(hdd, "KRONWERK DeskStore\n2 TB · 7200 U/min\nSATA 6Gb/s", Vector3(0, 0.0136, -0.025), 22, Color(0.12, 0.12, 0.14), 0.00028)
	_hdd_etikett.rotation_degrees.x = -90
	for i in 7:
		Build.box(hdd, Vector3(0.0012 if i % 2 else 0.0006, 0.0003, 0.02), Vector3(-0.025 + i * 0.002, 0.0136, 0.022), Color(0.1, 0.1, 0.1))   # Barcode
	for i in 9:
		Build.box(hdd, Vector3(0.0008 if i % 3 else 0.0014, 0.0003, 0.02), Vector3(0.008 + i * 0.0022, 0.0136, 0.022), Color(0.1, 0.1, 0.1))
	for p in [Vector2(-0.046, -0.068), Vector2(0.046, -0.068), Vector2(-0.046, 0.068), Vector2(0.046, 0.068), Vector2(-0.046, 0.0), Vector2(0.046, 0.0)]:
		Build.cylinder(hdd, 0.0022, 0.0008, Vector3(p.x, 0.0132, p.y), Color(0.3, 0.31, 0.33))   # Deckelschrauben
	Build.cylinder(hdd, 0.006, 0.0006, Vector3(0.025, 0.0132, 0.055), Color(0.55, 0.56, 0.58))   # Spindellager-Deckel
	Build.box(hdd, Vector3(0.09, 0.0016, 0.1), Vector3(0, -0.0138, 0.015), Color(0.08, 0.25, 0.14))   # Platine
	Build.box(hdd, Vector3(0.022, 0.006, 0.004), Vector3(0.022, -0.006, 0.0735), Color(0.06, 0.06, 0.06))   # SATA-Strom (15-polig)
	Build.box(hdd, Vector3(0.011, 0.006, 0.004), Vector3(-0.004, -0.006, 0.0735), Color(0.06, 0.06, 0.06))   # SATA-Daten (7-polig)
	for sx in [-0.0508, 0.0508]:
		for sz in [-0.045, 0.015, 0.06]:
			Build.cylinder(hdd, 0.0016, 0.001, Vector3(sx, -0.006, sz), Color(0.15, 0.15, 0.16)).rotation_degrees.z = 90   # Seitliche Gewinde 6-32
	MeshBau.verschmelzen(hdd)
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
	Build.box(_ssd_mesh, Vector3(0.0699, 0.007, 0.1), Vector3.ZERO, Color(0.16, 0.16, 0.18))
	Build.box(_ssd_mesh, Vector3(0.06, 0.0004, 0.075), Vector3(0, 0.0036, 0.005), Color(0.24, 0.24, 0.27))   # Etikett
	Build.box(_ssd_mesh, Vector3(0.06, 0.0005, 0.004), Vector3(0, 0.0037, -0.03), Color(0.2, 0.55, 0.85))   # Farbstreifen
	var sll := Build.label(_ssd_mesh, "KRONWERK SSD\n500 GB · SATA III", Vector3(0, 0.004, 0.008), 22, Color(0.88, 0.88, 0.9), 0.0003)
	sll.rotation_degrees.x = -90
	# Anschlüsse an der Stirnseite (7-polig Daten, 15-polig Strom)
	Build.box(_ssd_mesh, Vector3(0.012, 0.005, 0.002), Vector3(-0.02, 0.0, -0.0505), Color(0.1, 0.1, 0.1))
	Build.box(_ssd_mesh, Vector3(0.024, 0.005, 0.002), Vector3(0.01, 0.0, -0.0505), Color(0.1, 0.1, 0.1))
	_ssd_mesh.visible = false
	Build.collider(sl, Vector3(0.08, 0.02, 0.11))
	sl.prompt_cb = func(_p): return _ssd_prompt()
	sl.on_interact = func(_p): _ssd_einbauen()
	sl.on_alt = func(_p): _ssd_ausbauen()
	sl.inspect_cb = func(): return "2,5\"-Schacht auf der Netzteilabdeckung. Eine SATA-SSD braucht zwei Kabel: SATA-Strom (15-polig, vom Netzteil) und SATA-Daten (7-polig, zum Mainboard).%s" % (
		"\nEingebaut: SATA-SSD 500 GB%s. SATA-Strom %s, Datenkabel %s." % [", geklontes System" if ssd_geklont else ", leer", "steckt" if pc.verkabelung.ssd_strom else "fehlt", "an SATA2" if ssd_daten else "fehlt"] if ssd else "")
	# SATA-Datenstecker an der SSD (Kabel zu SATA2)
	var sd := Clickable.new()
	sd.display_name = "SATA-Datenkabel (SSD)"
	sd.position = Vector3(0.0, 0.109, 0.012)
	add_child(sd)
	_sd = sd
	Build.collider(sd, Vector3(0.016, 0.014, 0.02))
	_sd_aktiv()
	sd.prompt_cb = func(_p): return _ssd_daten_prompt()
	sd.on_interact = func(_p): _ssd_daten_e()
	sd.on_alt = func(_p): _ssd_daten_r()
	sd.inspect_cb = func(): return "SATA-Datenkabel, 7-polig, L-förmig codiert, mit Metall-Rastnase. Verbindet die SSD mit dem Mainboard-Port SATA2.\nZustand: %s" % ("steckt, Rastnasen eingerastet" if ssd_daten else "kein Datenkabel")
	# SATA-Datenkabel (rot, flach) von der Platte zum Port SATA1 am unteren Mainboardrand
	var k := Clickable.new()
	k.display_name = "SATA-Datenkabel"
	k.position = Vector3((ix + 0.02) / 2.0, 0.155, -0.06)
	add_child(k)
	# Kabel und Stecker zeichnet NetzteilKabel; diese Kästen bleiben als unsichtbare Platzhalter
	_kabel_mesh = Build.box(k, Vector3(0.09, 0.0015, 0.008), Vector3.ZERO, Color(0.75, 0.1, 0.1))
	_knick = Build.box(k, Vector3(0.012, 0.006, 0.009), Vector3(0.01, 0.003, 0), Color(0.6, 0.08, 0.08))
	_kabel_mesh.visible = false
	_knick.visible = false
	Build.collider(k, Vector3(0.09, 0.034, 0.03))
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


func _ssd_prompt() -> String:
	if not ssd:
		return "2,5\"-Laufwerksschacht (frei) – [E] SSD einsetzen und verschrauben"
	if pc.verkabelung.ssd_strom or ssd_daten:
		return "2,5\"-SSD (500 GB) – [F] ansehen (zum Ausbau erst Strom und Daten abziehen)"
	return "2,5\"-SSD (500 GB, nicht angeschlossen) – [R] ausbauen"


func _ssd_einbauen() -> void:
	if ssd or not _im_gehaeuse("ssd"):
		return
	if not Game.fall.werkzeug.has("2,5\"-SATA-SSD 500 GB"):
		Game.msg("Dafür brauchst du eine 2,5\"-SATA-SSD – Schublade „Ersatzteile“.")
		return
	ssd = true
	ssd_daten = false
	pc.verkabelung.ssd_strom = false
	pc.schrauben.eingesetzt("ssd")
	_ssd_mesh.visible = true
	_sd_aktiv()
	Game.add_time(120, "schrauben")
	Game.fall.log_event("SSD 500 GB in den 2,5\"-Schacht eingesetzt")
	Game.msg("SSD in die 2,5\"-Halterung gesetzt. Zwei M3-Schrauben festziehen, dann SATA-Strom (vom Netzteil) und SATA-Datenkabel (SATA2) anschließen.")


func _ssd_ausbauen() -> void:
	if not ssd or not _im_gehaeuse("ssd"):
		return
	if pc.verkabelung.ssd_strom or ssd_daten:
		Game.msg("Erst SATA-Strom und SATA-Datenkabel an der SSD abziehen.")
		return
	if not pc.schrauben.alle_lose("ssd"):
		Game.msg("Die SSD ist noch verschraubt: erst die zwei M3-Schrauben der Halterung lösen.")
		return
	ssd = false
	_ssd_mesh.visible = false
	_sd_aktiv()
	Game.add_time(90, "schrauben")
	Game.fall.log_event("SSD aus dem 2,5\"-Schacht ausgebaut")
	Game.msg("SSD aus der Halterung genommen.")


func _ssd_daten_prompt() -> String:
	if not ssd:
		return ""
	if ssd_daten:
		return "SATA-Datenkabel (SSD/SATA2) – steckt · [R] abziehen"
	return "SATA-Datenanschluss der SSD (frei) – [E] Datenkabel an SSD und SATA2 stecken"


func _ssd_daten_e() -> void:
	if not ssd or ssd_daten or not _im_gehaeuse("sata"):
		return
	if not Game.fall.werkzeug.has("SATA-Datenkabel"):
		Game.msg("Dafür brauchst du ein SATA-Datenkabel – Schublade „Kabel“.")
		return
	ssd_daten = true
	Game.add_time(30)
	Game.fall.log_event("SATA-Datenkabel an SSD und SATA2 gesteckt")
	Game.msg("Datenkabel an SSD und SATA2 gesteckt – beide Metall-Rastnasen klicken.")


func _ssd_daten_r() -> void:
	if not ssd_daten or not _im_gehaeuse("sata"):
		return
	ssd_daten = false
	Game.add_time(15)
	Game.fall.log_event("SATA-Datenkabel von SSD und SATA2 abgezogen")
	Game.msg("Rastnasen gedrückt, Datenkabel an SSD und SATA2 abgezogen.")


func _sd_aktiv() -> void:
	_sd.visible = ssd
	for c in _sd.get_children():
		if c is CollisionShape3D:
			c.disabled = not ssd


## SSD von SATA2 erkannt: verschraubt, Strom und Daten stecken.
func ssd_erkannt() -> bool:
	return ssd and ssd_daten and (pc.verkabelung == null or pc.verkabelung.ssd_strom)


## Für Fälle, die mit fertig eingebauter SSD beginnen (z. B. 3.1).
func ssd_fertig() -> void:
	ssd = true
	ssd_daten = true
	_ssd_mesh.visible = true
	_sd_aktiv()
	if pc.verkabelung:
		pc.verkabelung.ssd_strom = true


func _hdd_ausbauen() -> void:
	if not system_hdd or not hdd_da or not _im_gehaeuse("hdd"):
		return
	if pc.verkabelung.hdd_strom or kabel != "ab":
		Game.msg("Erst SATA-Strom und SATA-Datenkabel an der Festplatte abziehen.")
		return
	if not pc.schrauben.alle_lose("hdd"):
		Game.msg("Die Festplatte ist noch im Laufwerkskäfig verschraubt: erst die Schrauben an der Seite lösen.")
		return
	hdd_da = false
	for c in _hdd.get_children():
		if c is MeshInstance3D or c is Label3D:
			c.visible = false
	_kabel_mesh.visible = false
	Game.add_time(120, "schrauben")
	Game.fall.werkzeug["Altplatte"] = true
	Game.fall.log_event("Alte HDD abgeklemmt und ausgebaut (bleibt Eigentum des Kunden)")
	Game.msg("Alte HDD aus dem Laufwerkskäfig gezogen. Sie gehört dem Kunden – mit zurückgeben.")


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
	if hdd_erkannt() and not hdd_geloescht:
		return "hdd"
	if ssd_erkannt() and ssd_geklont:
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


## Platte am SATA1 erkannt (Kabel in Ordnung).
func hdd_erkannt() -> bool:
	return kabel in ["ok", "neu"] and hdd_da and (pc.verkabelung == null or pc.verkabelung.hdd_strom)


## Seite „Speicher“ im UEFI-Setup.
func bios_text() -> String:
	var s := "%s UEFI-Setup   Erweitert > Speicherkonfiguration\n\n" % pc.post_logo.split("\n")[0]
	s += "M.2_1 (PCIe 4.0 x4):   %s\n" % ("Nicht vorhanden" if system_hdd or not nvme_da else "NVMe-SSD 1 TB")
	s += "SATA1:   %s\n" % (("HDD %s (SATA 6Gb/s)" % ("500 GB" if system_hdd else "2 TB")) if hdd_erkannt() else "Nicht vorhanden")
	s += "SATA2:   %s\n" % ("SSD 500 GB (SATA 6Gb/s)" if ssd_erkannt() else "Nicht vorhanden")
	s += "SATA-Modus: %s    SATA1/SATA2: Aktiviert\n\n" % pc.cmos.sata_modus
	s += "Esc = Verlassen ohne Speichern"
	return s


## Laufwerke, die das OS anzeigt.
func laufwerke_text() -> String:
	if system_hdd:
		var q := boot_quelle()
		var t := "Laufwerke: C: System (%s)" % ("SSD 500 GB" if q == "ssd" else "HDD 500 GB")
		if ssd_erkannt() and q == "hdd":
			t += " · SSD 500 GB%s" % (" (Klon)" if ssd_geklont else " (nicht initialisiert)")
		return t
	return "Laufwerke: C: System%s" % (" · D: Daten (2 TB)" if hdd_erkannt() else "")


func _prompt() -> String:
	if not hdd_da:
		return ""
	match kabel:
		"ab":
			if _kabel_vorher != "":
				return "SATA-Anschlüsse (Datenkabel abgezogen) – [E] Datenkabel wieder anstecken"
			return "SATA-Anschlüsse (kein Datenkabel) – [E] neues SATA-Datenkabel anstecken"
		"neu":
			return "SATA-Datenkabel (neu) – sitzt fest · [R] abziehen"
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
	if kabel == "ab" or not hdd_da or not _im_gehaeuse("sata"):
		return
	var war := kabel
	_kabel_vorher = "" if war == "defekt" else war
	set_kabel("ab")
	Game.add_time(20)
	Game.fall.log_event("SATA-Datenkabel abgezogen (%s)" % ("geknickt, Rastnase abgebrochen" if war == "defekt" else "in Ordnung"))
	Game.msg("SATA-Datenkabel an Platte und Mainboard abgezogen.%s" % (" Knick und abgebrochene Rastnase – das Kabel ist hinüber." if war == "defekt" else ""))


func _taste_e() -> void:
	if kabel != "ab" or not hdd_da or not _im_gehaeuse("sata"):
		return
	if _kabel_vorher != "":
		set_kabel(_kabel_vorher)
		_kabel_vorher = ""
		Game.add_time(20)
		Game.fall.log_event("SATA-Datenkabel wieder an Festplatte und SATA1 gesteckt")
		Game.msg("Datenkabel wieder an Platte und SATA1 gesteckt – Rastnasen klicken.")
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
