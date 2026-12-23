class_name CmosBatterie
extends Node3D
## CMOS-Batterie und UEFI-Einstellungen im GamingPC (Auftrag 1.9). Die Knopfzelle CR2032 (3 V Lithium)
## versorgt die Echtzeituhr und den CMOS-Speicher, solange das Netzteil keinen Standby-Strom liefert
## (Netzstecker gezogen, Steckdosenleiste aus). Unter etwa 2,5 V reicht sie nicht mehr: Uhrzeit und
## Einstellungen gehen verloren, beim nächsten Start meldet der POST „CMOS Checksum Bad“ und wartet
## auf [F1]. Herausnehmen der Batterie ohne Standby-Strom löscht den CMOS ebenfalls.
## Quellen: CR2032 Nennspannung 3,0 V (IEC 60086); AMI-Aptio-POST-Meldungen „CMOS Checksum Bad“,
## „CMOS Date/Time Not Set“, „Press F1 to Run SETUP“.
## Lokal: Kind des Innenlebens (interior), gleiche Achsen wie der PC; Batterie in der Halterung auf
## dem Mainboard (Wand bei x = ix) über der Grafikkarte, Glasseite bei +X.

const SPANNUNG := {"ok": 3.0, "leer": 2.1, "neu": 3.2, "ab": 0.0}
const MIN_SPANNUNG := 2.5
const WERKSDATUM := "01.01.2024"

signal gespeichert   ## F10 im UEFI-Setup

var pc = null                  ## GamingPC
var batterie := "ok"           ## "ok", "leer", "ab", "neu"
var zeit_gesetzt := true       ## Echtzeituhr gestellt
var xmp := true                ## Speicherprofil XMP I (DDR5-6000) statt Auto (DDR5-4800)
## Speicher manuell übertaktet (DDR5-6800, 1,45 V, Auftrag 3.3); hat Vorrang vor xmp
var ram_oc := false
## CPU manuell übertaktet (5,6 GHz bei 1,40 V, Auftrag 3.5)
var cpu_oc := false
## Zeilen der UEFI-Seite „Main“: Uhr, Speicherprofil, Onboard-LAN, SATA-Modus, CPU-Takt
const ZEILEN := 5
var _standard_geladen := false
var onboard_lan := true        ## Onboard-LAN-Controller aktiviert
var sata_modus := "AHCI"       ## Controller-Modus SATA/NVMe: "AHCI" (Werkseinstellung) oder "RAID" (Auftrag 3.1)
var fehler := false            ## CMOS-Prüfsumme falsch: POST hält mit „Press F1 to Run SETUP“
var auswahl := 0               ## Zeile im UEFI-Setup
var _entwurf := {}             ## ungespeicherte Änderungen im Setup
var _reset_zeit := 0.0         ## Spielzeit, zu der die Uhr auf Werksdatum zurückfiel
var _strom := true
var _mesh: MeshInstance3D
var gemessen := ""             ## letzte Messung („leer“/„neu“)
var leer_gemessen := false     ## die leere Zelle wurde gemessen (Befund)
var strom_weg_seit_speichern := false   ## Kaltstart-Test: Standby-Strom war weg seit F10


func baue(pc_, ix: float) -> CmosBatterie:
	pc = pc_
	# Halterung (CR2032: 20 mm Durchmesser, 3,2 mm hoch) auf dem Mainboard zwischen Grafikkarte und I/O-Blende
	var b := Clickable.new()
	b.display_name = "CMOS-Batterie CR2032"
	b.position = Vector3(ix + 0.004, 0.272, 0.15)
	add_child(b)
	var halter := Build.cylinder(b, 0.0115, 0.002, Vector3.ZERO, Color(0.1, 0.1, 0.11))
	halter.rotation_degrees.z = 90
	_mesh = Build.cylinder(b, 0.01, 0.0032, Vector3(0.0026, 0, 0), Color(0.78, 0.78, 0.8))
	_mesh.rotation_degrees.z = 90
	var l := Build.label(b, "CR2032 +", Vector3(0.0044, 0, 0), 20, Color(0.2, 0.2, 0.22), 0.00022)
	l.rotation_degrees.y = 90
	Build.box(b, Vector3(0.003, 0.004, 0.006), Vector3(0.002, 0.012, 0), Color(0.7, 0.7, 0.72))   # Haltefeder
	Build.collider(b, Vector3(0.012, 0.03, 0.03))
	b.prompt_cb = func(_p): return _prompt()
	b.on_interact = func(_p): _taste_e()
	b.on_alt = func(_p): _taste_r()
	b.inspect_cb = func(): return _ansicht()
	return self


func spannung() -> float:
	return SPANNUNG[batterie]


## Jeder Frame (GamingPC._process): Fällt der Standby-Strom weg und die Batterie ist schwach, ist der CMOS leer.
func strom_pruefen(hat_strom: bool) -> void:
	if _strom and not hat_strom:
		strom_weg_seit_speichern = true
		if spannung() < MIN_SPANNUNG:
			loeschen()
	_strom = hat_strom


## CMOS-Inhalt verloren: Werkseinstellungen, Uhr auf Werksdatum.
func loeschen() -> void:
	if fehler and not zeit_gesetzt and not xmp:
		return
	zeit_gesetzt = false
	xmp = false
	ram_oc = false
	cpu_oc = false
	onboard_lan = true
	sata_modus = "AHCI"
	fehler = true
	_reset_zeit = _jetzt()
	if Game.fall and Game.fall.ticket_created:
		Game.fall.log_event("CMOS-Inhalt verloren (Batterie %s, kein Standby-Strom)" % ("fehlt" if batterie == "ab" else "zu schwach"))


func _jetzt() -> float:
	return Game.fall.game_time if Game.fall else 0.0


## Uhr, wie UEFI und OS sie anzeigen.
func uhr_text() -> String:
	var s := int(_jetzt())
	if zeit_gesetzt:
		var now := int(Fall1.START_CLOCK) + s
		var d := Time.get_date_dict_from_system()
		return "%02d.%02d.%04d %02d:%02d" % [d["day"], d["month"], d["year"], now / 3600 % 24, now / 60 % 60]
	var e := s - int(_reset_zeit)
	return "%s %02d:%02d" % [WERKSDATUM, e / 3600 % 24, e / 60 % 60]


func ram_text() -> String:
	if ram_oc:
		return "32 GB DDR5-6800 (manuell, 1,45 V)"
	return "32 GB DDR5-%s" % ("6000 (XMP I)" if xmp else "4800")


## Zusatz zur POST-Anzeige bei falscher Prüfsumme (AMI Aptio).
func post_meldung() -> String:
	return "\n\nCMOS Checksum Bad\nCMOS Date/Time Not Set\nPress F1 to Run SETUP" if fehler else ""


# ---------------------------------------------------------------- UEFI-Setup (Seite „Main“)

func setup_oeffnen() -> void:
	auswahl = 0
	_standard_geladen = false
	_entwurf = {"zeit": zeit_gesetzt, "xmp": xmp, "oc": ram_oc, "cpu": cpu_oc, "lan": onboard_lan, "sata": sata_modus}


func setup_taste(code: int) -> bool:
	match code:
		KEY_UP:
			auswahl = (auswahl + ZEILEN - 1) % ZEILEN
			Game.add_time(1)
		KEY_DOWN:
			auswahl = (auswahl + 1) % ZEILEN
			Game.add_time(1)
		KEY_ENTER, KEY_KP_ENTER:
			Game.add_time(Peripherie.eingabe_zeit(10) if auswahl == 0 else 3)
			match auswahl:
				0:
					_entwurf["zeit"] = true
				1:
					# Manuelle Werte verwerfen und Herstellerprofil laden, sonst XMP I <-> Auto
					if _entwurf.get("oc", false):
						_entwurf["oc"] = false
						_entwurf["xmp"] = true
					else:
						_entwurf["xmp"] = not _entwurf["xmp"]
				2:
					_entwurf["lan"] = not _entwurf["lan"]
				3:
					_entwurf["sata"] = "RAID" if _entwurf.get("sata", sata_modus) == "AHCI" else "AHCI"
				4:
					# Manuelle CPU-Werte verwerfen (Takt und Spannung wieder automatisch)
					_entwurf["cpu"] = false
		KEY_F9:
			# Optimierte Standardwerte (AMI Aptio: F9); die Uhr bleibt, sie gehört nicht zu den Einstellungen
			Game.add_time(5)
			_entwurf["xmp"] = false
			_entwurf["oc"] = false
			_entwurf["cpu"] = false
			_entwurf["lan"] = true
			_entwurf["sata"] = "AHCI"
			_standard_geladen = true
		KEY_F10:
			speichern()
			return true
	return false


func speichern() -> void:
	if _entwurf["zeit"] and not zeit_gesetzt:
		zeit_gesetzt = true
	xmp = _entwurf["xmp"]
	ram_oc = _entwurf.get("oc", ram_oc)
	var cpu_vorher := cpu_oc
	cpu_oc = _entwurf.get("cpu", cpu_oc)
	var lan_vorher := onboard_lan
	var sata_vorher := sata_modus
	onboard_lan = _entwurf.get("lan", onboard_lan)
	sata_modus = _entwurf.get("sata", sata_modus)
	fehler = false
	strom_weg_seit_speichern = false
	Game.add_time(5)
	if Game.fall:
		Game.fall.log_event("UEFI: gespeichert (F10) – Uhr %s, Speicherprofil %s" % [
			"gestellt" if zeit_gesetzt else "NICHT gestellt", "manuell DDR5-6800" if ram_oc else ("XMP I" if xmp else "Auto")])
		if lan_vorher != onboard_lan:
			Game.fall.log_event("UEFI: Onboard-LAN-Controller %s" % ("aktiviert" if onboard_lan else "deaktiviert"))
		if _standard_geladen:
			Game.fall.log_event("UEFI: Standardwerte geladen (F9)")
		if cpu_vorher != cpu_oc:
			Game.fall.log_event("UEFI: CPU-Übertaktung zurückgenommen (Takt und Spannung automatisch)")
		if sata_vorher != sata_modus:
			Game.fall.log_event("UEFI: SATA-Modus %s statt %s" % [sata_modus, sata_vorher])
	_standard_geladen = false
	gespeichert.emit()


func bios_text() -> String:
	var z: bool = _entwurf.get("zeit", zeit_gesetzt)
	var x: bool = _entwurf.get("xmp", xmp)
	var s := "%s UEFI-Setup   Main\n\n" % pc.post_logo.split("\n")[0]
	var uhr := uhr_text() if z == zeit_gesetzt else "wird gestellt"
	s += "%s Systemdatum/-zeit:  %s\n" % ["  >" if auswahl == 0 else "   ", uhr]
	var profil := "Manuell (DDR5-6800, 1,45 V)" if _entwurf.get("oc", ram_oc) else ("XMP I (DDR5-6000)" if x else "Auto (DDR5-4800)")
	s += "%s Speicherprofil:  %s\n" % ["  >" if auswahl == 1 else "   ", profil]
	s += "%s Onboard-LAN-Controller:  %s\n" % ["  >" if auswahl == 2 else "   ", "Aktiviert" if _entwurf.get("lan", onboard_lan) else "Deaktiviert"]
	s += "%s SATA-Modus:  %s\n" % ["  >" if auswahl == 3 else "   ", _entwurf.get("sata", sata_modus)]
	s += "%s CPU-Takt:  %s\n" % ["  >" if auswahl == 4 else "   ", "Manuell (5,6 GHz, 1,40 V)" if _entwurf.get("cpu", cpu_oc) else "Auto"]
	if pc.get("flashback") != null:
		s += "    BIOS-Version:  %s\n" % pc.flashback.version
	s += "    CMOS-Batterie:  %s\n\n" % ("OK" if spannung() >= MIN_SPANNUNG else "Schwach")
	s += "Enter ändern · F9 Standard · F10 Speichern · Esc Verwerfen"
	return s


# ---------------------------------------------------------------- Handgriffe

func _prompt() -> String:
	var mm := "[E] Spannung messen (Multimeter)"
	match batterie:
		"ab":
			return "CMOS-Batteriehalterung (leer) – [E] neue CR2032 einsetzen"
		"neu":
			return "CMOS-Batterie CR2032 (neu) – %s" % mm
	return "CMOS-Batterie CR2032 – %s · [R] herausnehmen" % mm


func _ansicht() -> String:
	var s := "CMOS-Batterie: Lithium-Knopfzelle CR2032, 3 V. Hält Uhr und UEFI-Einstellungen, wenn das Netzteil keinen Standby-Strom liefert.\n"
	s += "Zum Herausnehmen die Haltefeder leicht zur Seite drücken; die neue Zelle mit dem Pluspol (Schrift) nach oben einsetzen."
	if gemessen != "":
		s += "\nGemessen: %s V." % ("%.1f" % spannung()).replace(".", ",")
	return s


func _taste_e() -> void:
	if not _im_gehaeuse("cmos"):
		return
	if batterie == "ab":
		if not Game.fall.werkzeug.has("CMOS-Batterie CR2032"):
			Game.msg("Dafür brauchst du eine neue CR2032 – Schublade „Lüfter & Kühlung“.")
			return
		batterie = "neu"
		_mesh.visible = true
		Game.add_time(20)
		Game.fall.log_event("Neue CMOS-Batterie CR2032 eingesetzt")
		Game.msg("Neue CR2032 eingesetzt, Pluspol oben – die Haltefeder rastet ein.")
		return
	if not Game.fall.werkzeug.has("Multimeter"):
		Game.msg("Zum Messen brauchst du das Multimeter – Schublade „Werkzeug“.")
		return
	gemessen = batterie
	leer_gemessen = leer_gemessen or batterie == "leer"
	Game.add_time(30, "messen")
	var v := ("%.1f" % spannung()).replace(".", ",")
	Game.fall.log_event("CMOS-Batterie gemessen: %s V" % v)
	if spannung() < MIN_SPANNUNG:
		Game.msg("Multimeter (DC 20 V): %s V – Nennspannung 3 V. Die Zelle ist leer." % v)
	else:
		Game.msg("Multimeter (DC 20 V): %s V – in Ordnung." % v)


func _taste_r() -> void:
	if batterie in ["ab", "neu"] or not _im_gehaeuse("cmos"):
		return
	var war := batterie
	batterie = "ab"
	_mesh.visible = false
	Game.add_time(15)
	Game.fall.log_event("CMOS-Batterie herausgenommen (%s)" % ("leer" if war == "leer" else "in Ordnung"))
	Game.msg("Haltefeder zur Seite gedrückt, Knopfzelle herausgenommen.")
	if not pc.has_power():
		loeschen()


func _im_gehaeuse(teil: String) -> bool:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return false
	pc.eingriff.emit(teil)
	return true
