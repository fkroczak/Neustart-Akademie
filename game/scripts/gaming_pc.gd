class_name GamingPC
extends OfficePC
## Gaming-Midi-Tower „Aerion X5“ (fiktiv, Eigenbau) mit Grafikkarte und Glasseite (Auftrag 1.2).
## Gleiche Start-Simulation wie OfficePC; Bild kommt nur aus der Grafikkarte: Ist eine Grafikkarte
## verbaut, schaltet das UEFI die Prozessorgrafik (iGPU) ab (Primäre Anzeige: PCIe, Option
## „iGPU Multi-Monitor“ ab Werk aus) – HDMI, DisplayPort und USB-C (DP-Alt-Mode) am Mainboard bleiben dunkel.
## Lokal: Front zeigt nach -Z, Rückseite nach +Z, Boden bei y = 0, Glasseite bei +X.
## Rückseite (von hinten gesehen): I/O-Blende oben links, 120-mm-Lüfter oben rechts,
## sieben Slotblenden darunter (Grafikkarte in Slot 2–3, Ausgänge waagerecht in einer Reihe), Netzteil unten.
## Kühlung (Auftrag 1.5): CPU-Temperatur folgt Last, Staub und Wärmeleitpaste; Belastungstest im OS,
## ab TJ_MAX Notabschaltung. Kühler lässt sich ausblasen, abschrauben, Paste erneuern.
## Innen (Glasseite +X): Mainboard an der Wand -X mit EPS-12-V-Buchse oben links, ATX-24-Pin vorn rechts,
## Debug-LEDs (CPU, DRAM, VGA, BOOT). Steckt der EPS-Stecker nicht (Auftrag 1.3), laufen die Lüfter
## nur kurz an und das Netzteil schaltet sofort wieder ab – kein POST, kein Signalton.

## Netzteil schaltet nach kurzem Anlaufen wieder ab (EPS-Stecker nicht eingerastet)
signal kurz_an
## POST bricht mit Speicherfehler ab (Signalton 1× lang, 2× kurz), Gerät bleibt an
signal ram_fehler
## POST findet keine Grafikausgabe (Zusatzstrom der Grafikkarte fehlt, Auftrag 2.5)
signal vga_fehler
## Handgriff im Gehäuse (z. B. "eps"), damit der Fall Strom und ESD-Schutz prüfen kann
signal eingriff(teil: String)
## Temperatur unter Last hat die Warnschwelle (90 °C) bzw. TJ_MAX erreicht (Auftrag 1.5)
signal temperatur_alarm(grad: float)
## POST meldet „CPU Fan Error!“ (Auftrag 1.6)
signal luefter_fehler
## Netzteil bricht unter Last ein, Gerät schlagartig aus (Auftrag 1.7)
signal netzteil_abschaltung
## UEFI-Setup geöffnet (Auftrag 1.8)
signal bios_geoeffnet
## SMART-Werte im OS ausgelesen (Auftrag 2.1)
signal smart_ausgelesen

const GW := 0.21    ## Breite
const GH := 0.46    ## Höhe
const GD := 0.45    ## Tiefe
const SLOT := 0.02032   ## Raster der Slotblenden (0,8 Zoll)
const ROT_10G := Color(0.8, 0.12, 0.12)

var _rgb: Array = []    ## Leuchtstreifen, leuchten nur im Betrieb
var _rgb_mat := StandardMaterial3D.new()
var _rgb_t := 0.0
## EPS-12-V-Stecker (CPU, 4+4-Pin) eingerastet
var eps_sitzt := true
var _kurz := false
var _eps_mesh: MeshInstance3D
var _debug_leds: Dictionary = {}
var _deckel: CollisionShape3D
var _seite: Clickable
## RAM-Riegel, die nicht eingerastet sind (Steckplatz-Namen, Auftrag 1.4)
var ram_lose: Array = []
## Zustand der Riegel (Auftrag 2.2): "ok", "defekt", "neu", "ab" (Steckplatz leer)
var ram_zustand := {"A2": "ok", "B2": "ok"}
var ram_ablage: Array = []     ## ausgebaute Riegel (Zustände), liegen auf der ESD-Matte
var _ram_neu_benutzt := false
var _riegel: Dictionary = {}
var board_optik: Node3D   ## Kühlkörper, Spulen und Aufdrucke auf dem Mainboard (wandern beim Boardtausch mit)
var ram_ansicht: RamAnsicht = null   ## Feinarbeit an den DIMM-Steckplätzen
var _atx_clk: Clickable = null
var stecker_ansicht: Dictionary = {}   ## "atx"/"eps"/"gpu" -> SteckerAnsicht (Feinarbeit am Stecker)
var cpu_ansicht: CpuAnsicht = null   ## Feinarbeit am CPU-Sockel (Hebel, Rahmen, Ausrichtung)
var _ram_piep := false
var _vga_piep := false
## Zusatzstrom der Grafikkarte (12V-2x6, Auftrag 2.5)
var gpu_strom: GpuStrom
## Interner USB-3.2-Header der Frontbuchsen (Auftrag 2.9)
var front_usb: FrontUsb
## Power-Taster mit Leitung zu F_PANEL (Auftrag 2.13), sonst null
var power_taster: PowerTaster = null
## Barebone-Montage (Auftrag 2.6), sonst null
var montage: Montage = null
var mainboard: MainboardTausch = null   ## Mainboard-Tausch (Auftrag 2.12), sonst null
## CPU im Sockel / Grafikkarte im PCIe-x16-Steckplatz (nur bei der Montage je false)
var cpu_da := true
var gpu_da := true
## Grafikkarte sitzt im PCIe-Slot (2.10); sonst erkennt das Board sie nicht und nimmt die Prozessorgrafik
var gpu_slot_ok := true
var gpu_sitz: GpuSitz = null
## Grafikspeicher (VRAM) der Karte defekt: bunte Streifen schon im POST-Bild (Auftrag 2.7)
var gpu_vram_defekt := false
var _cpu_mesh: MeshInstance3D
var _gpu_knoten: Node3D
var _gpu_rueck: Array = []
## Kühlung (Auftrag 1.5)
const STAUB := Color(0.42, 0.39, 0.34)
const WLP_ALT := Color(0.5, 0.5, 0.46)
const TEMP_TAU := 25.0   ## s Spielzeit, Zeitkonstante der CPU-Temperatur
const TJ_MAX := 100.0    ## °C, Notabschaltung
const KUEHLER_AN := Vector3(-GW / 2 + 0.071, 0.35, 0.09)
const KUEHLER_AB := Vector3(GW / 2 + 0.12, 0.06, -0.05)   ## abgenommen: steht neben dem PC
var staub := false
var wlp := "ok"         ## "ok", "alt" (eingetrocknet), "entfernt", "neu"
var kuehler_montiert := true
var kuehler_folie := false   ## Schutzfolie noch auf dem Kühlerboden (neuer Kühler, Auftrag 2.6): isoliert wie Pappe
var _folie: Node3D
var paste: Waermeleitpaste = null   ## Minispiel-Stand der Paste, solange der Kühler ab ist
var wlp_qualitaet := 92.0           ## Wärmeableitung der frischen Paste in % (Minispiel), ohne Minispiel ein Punkt nach Lehrbuch
var cpu_temp := 24.0
var last := false        ## Belastungstest läuft
var last_zeit := 0.0     ## s Spielzeit im laufenden Belastungstest
var max_temp_last := 0.0
var thermisch_aus := false   ## true während der Notabschaltung (für powered_off)
var _alarm := 0
var _staub: Array = []
var _kuehler: Clickable
var _cpu: Clickable
var _cpu_form: CollisionShape3D
var _wlp_mesh: MeshInstance3D
var cpu_luefter: CpuLuefter
var netzteil: Netzteil
var psu_schalter: Clickable   ## Wippschalter am Netzteil (verschwindet mit dem ausgebauten Netzteil)
var speicher: Datentraeger
## Netzteil- und SATA-Kabel als echte Stränge (Stecker einzeln ab- und ansteckbar)
var verkabelung: NetzteilKabel
## Schrauben an Netzteil, Slotblende, Laufwerken (lösen/festziehen mit Drehmomentanzeige)
var schrauben: PcSchrauben
var sockel: CpuSockel
## UEFI-Setup geöffnet ([F2] beim POST); der POST wartet, bis es verlassen wird
var bios_offen := false
## Seite, die das UEFI-Setup zeigt: "speicher" (Speicherkonfiguration) oder "main" (Uhr, Speicherprofil)
var bios_seite := "speicher"
var cmos: CmosBatterie
var nic: Netzwerkkarte
var flashback: BiosFlashback
var _kein_post := false            ## Firmware defekt: Lüfter laufen, kein POST (Auftrag 2.4)
signal kein_post
var slotblenden: Dictionary = {}   ## Slotnummer (0 = oben) -> Blende hinten
## POST hält bei CMOS-Fehler („Press F1 to Run SETUP“)
var cmos_halt := false
## Boot-Stick (Auftrag 2.1): steckt in boot_stick (Port) oder null; Bootmenü [F12]; Clonezilla läuft
var boot_stick: Port = null
var _stick_knoten: Node3D = null
var bootmenue_offen := false
var boot_auswahl := 0
var von_stick := false
var klon: Clonezilla = null
## Werkzeugauswahl des Boot-Sticks (GRUB-Menü), MemTest86+ (Auftrag 2.2)
var stick_menue := false
var stick_auswahl := 0
var memtest: MemTest = null
## Fenster-OS-Setup vom Boot-Stick (Auftrag 2.6)
var os_setup: OsSetup = null
signal memtest_beendet(ergebnis: Dictionary)
## Bluescreen durch defekten Arbeitsspeicher (Auftrag 2.2)
var bsod := false
## Stoppcode des Bluescreens
var bsod_code := "MEMORY_MANAGEMENT"
var _bsod_t := 0.0
var _absturz_t := 0.0
var _oc_abstuerze := 0
## Wechselnde Stoppcodes bei instabilem Arbeitsspeicher (Auftrag 3.3)
## Treiberdatei, die der Bluescreen als Fehlerursache nennt
const BSOD_DATEIEN := {"VIDEO_TDR_FAILURE": Grafiktreiber.DATEI, "DRIVER_IRQL_NOT_LESS_OR_EQUAL": NetzTreiber.DATEI}
const OC_STOPPCODES := ["MEMORY_MANAGEMENT", "IRQL_NOT_LESS_OR_EQUAL", "PAGE_FAULT_IN_NONPAGED_AREA"]
signal absturz
## Grafiktreiber mit Version und Treiberspeicher (Auftrag 3.2); null = stabiler Standardtreiber
var gpu_treiber: Grafiktreiber = null
## Treiber des Onboard-Netzwerkcontrollers mit fehlerhaftem Update (Auftrag 3.4); null = stabil
var netz_treiber: NetzTreiber = null
## Wiederherstellungsumgebung (Automatische Reparatur, Starteinstellungen) oder null
var chipsatz = null   ## Chipsatz (Auftrag 3.7), sonst null
var adware = null     ## Adware (Auftrag 3.8), sonst null
var speicherplatz = null   ## Speicherplatz auf C: (Auftrag 3.9), sonst null
var winre: Wiederherstellung = null
## Abgesicherter Modus: "" normal, "minimal", "netzwerk" (mit Netzwerktreibern), "cmd"
var abgesichert := ""
## Fehlgeschlagene Starts in Folge; ab zwei startet die Automatische Reparatur
var fehlstarts := 0
var _startauswahl := false
var _uefi_beim_start := false
var _os_laufzeit := 0.0
var _whea_t := 0.0
signal abgesichert_gestartet(modus: String)
## Eintrag für das Systemprotokoll von Fenster OS (Ebene, Quelle, Ereignis-ID, Text)
signal systemereignis(ebene: String, quelle: String, id: int, text: String)
var smart_offen := false
var _klack := false
var netzteil_aus := false    ## true während der Abschaltung durch das Netzteil (für powered_off)
var _psu_last := 0.0
var _fan_piep := false


func _init() -> void:
	post_logo = "VALTOR"
	os_benutzer = "demir"


func _build() -> void:
	var col := Color(0.07, 0.07, 0.08)
	var body := Clickable.new()
	body.display_name = "Gaming-PC"
	add_child(body)
	# Kollision nur an den Wänden, damit man bei abgenommener Glasseite ins Innere greifen kann
	Build.collider(body, Vector3(0.01, GH, GD), Vector3(-GW / 2 + 0.005, GH / 2, 0))
	# Deckel: bei offener Seite abgeschaltet, sonst verdeckt er von oben die Stecker am oberen Mainboardrand
	_deckel = Build.collider(body, Vector3(GW, 0.01, GD), Vector3(0, GH - 0.005, 0))
	# Boden und Netzteilabdeckung (dazwischen der Netzteilschacht, von der Glasseite aus erreichbar)
	Build.collider(body, Vector3(GW, 0.01, GD), Vector3(0, 0.005, 0))
	Build.collider(body, Vector3(GW, 0.006, GD), Vector3(0, 0.101, 0))
	Build.collider(body, Vector3(GW, GH, 0.01), Vector3(0, GH / 2, -GD / 2 + 0.005))
	Build.collider(body, Vector3(GW, GH, 0.01), Vector3(0, GH / 2, GD / 2 - 0.005))
	# Gehäuse als Schale, damit das Innere durch die Glasseite sichtbar ist
	Build.box(body, Vector3(0.003, GH, GD), Vector3(-GW / 2 + 0.0015, GH / 2, 0), col)
	Build.box(body, Vector3(GW, 0.003, GD), Vector3(0, GH - 0.0015, 0), col)
	Build.box(body, Vector3(GW, 0.003, GD), Vector3(0, 0.0015, 0), col)
	Build.box(body, Vector3(GW, GH, 0.003), Vector3(0, GH / 2, -GD / 2 + 0.0015), col)
	# Rückwand mit Öffnung für das Netzteil; der Rand trägt die vier Schraubenlöcher
	var rw := GD / 2 - 0.0015
	Build.box(body, Vector3(GW, GH - 0.084, 0.003), Vector3(0, (GH + 0.084) / 2, rw), col)
	Build.box(body, Vector3(GW, 0.022, 0.003), Vector3(0, 0.011, rw), col)
	for sx in [-1.0, 1.0]:
		Build.box(body, Vector3(GW / 2 - 0.063, 0.062, 0.003), Vector3(sx * (GW / 2 + 0.063) / 2, 0.053, rw), col)
	body.prompt_cb = func(p): return Game.fall.pc_prompt(p)
	body.on_interact = func(p): Game.fall.pc_interact(p)
	body.on_alt = func(p): Game.fall.pc_alt(p)
	body.inspect_text = "Gaming-Midi-Tower „Aerion X5“ (fiktiv, Eigenbau)\nGlasseite, Netzteil unten, Grafikkarte im PCIe-x16-Steckplatz.\nBildausgänge gibt es zweimal: an der I/O-Blende (Mainboard) und waagerecht in den Slotblenden (Grafikkarte)."
	for f in [Vector3(-0.08, 0.0, -0.19), Vector3(0.08, 0.0, -0.19), Vector3(-0.08, 0.0, 0.19), Vector3(0.08, 0.0, 0.19)]:
		Build.box(self, Vector3(0.03, 0.012, 0.03), f, BLACK)
	_g_front()
	_g_rear()
	_g_side()
	# UEFI-Firmware und USB-BIOS-Flashback (Auftrag 2.4)
	flashback = BiosFlashback.new()
	add_child(flashback)
	flashback.baue(self)
	schrauben = PcSchrauben.new()
	add_child(schrauben)
	schrauben.baue(self)
	# Statische Aufladung springt beim Anfassen ohne Armband auf das Bauteil über
	eingriff.connect(func(t: String): EsdLadung.beruehrt(t, self))
	set_kuehlung(false, "ok")
	for m in _rgb:
		m.material_override = _rgb_mat
	beeper = AudioStreamPlayer3D.new()
	beeper.position = Vector3(0, 0.3, 0)
	beeper.volume_db = -6
	add_child(beeper)


func _g_front() -> void:
	var fz := -GD / 2
	# Mesh-Front mit senkrechten Leuchtstreifen links und rechts
	Build.box(self, Vector3(GW - 0.004, GH - 0.004, 0.006), Vector3(0, GH / 2, fz - 0.003), Color(0.12, 0.12, 0.13))
	for i in 26:
		Build.box(self, Vector3(GW - 0.04, 0.004, 0.002), Vector3(0, 0.03 + i * 0.015, fz - 0.0065), Color(0.05, 0.05, 0.055))
	for x in [-GW / 2 + 0.008, GW / 2 - 0.008]:
		_rgb.append(Build.box(self, Vector3(0.004, GH - 0.06, 0.002), Vector3(x, GH / 2, fz - 0.0068), Color(0.2, 0.2, 0.22)))
	var brand := Build.label(self, "AERION", Vector3(0, 0.035, fz - 0.0075), 40, Color(0.75, 0.77, 0.8), 0.0004)
	brand.rotation_degrees.y = 180
	# Bedienfeld oben an der Front: Power-Taste, LED, USB, Audio
	var btn := Clickable.new()
	btn.display_name = "Power-Taste"
	btn.supports_hold = true
	btn.position = Vector3(0.0, GH - 0.025, fz - 0.006)
	add_child(btn)
	_btn_mesh = Build.cylinder(btn, 0.012, 0.006, Vector3.ZERO, Color(0.55, 0.57, 0.6), true)
	Build.collider(btn, Vector3(0.032, 0.032, 0.016))
	btn.prompt_cb = func(_p): return "Power-Taste – [E] drücken · [E] 4 s halten = hart ausschalten"
	btn.on_interact = func(_p): press_power()
	btn.on_hold = func(_p): force_off()
	btn.inspect_text = "Power-Taste (Front oben)\nKurz drücken: einschalten bzw. OS fährt ordnungsgemäß herunter.\n4 s halten: hartes Ausschalten – nur im Notfall!"
	led_mat = StandardMaterial3D.new()
	led_mat.albedo_color = Color(0.1, 0.14, 0.1)
	var led := MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(0.006, 0.003, 0.003)
	led.mesh = lm
	led.material_override = led_mat
	led.position = Vector3(0.0, GH - 0.045, fz - 0.0075)
	add_child(led)
	var y := GH - 0.025
	_anschluss("front_usb1", "usb_a", "USB-A 3.2 Gen 1 (Front)", Vector3(-0.06, y, fz - 0.006), Vector2(0.014, 0.006), USB3_BLUE, false, true, "USB 3.2 Gen 1, 5 Gbit/s.", "5G")
	_anschluss("front_usb2", "usb_a", "USB-A 3.2 Gen 1 (Front)", Vector3(-0.035, y, fz - 0.006), Vector2(0.014, 0.006), USB3_BLUE, false, true, "USB 3.2 Gen 1, 5 Gbit/s.", "5G")
	_anschluss("front_audio", "klinke", "Kombi-Audio 3,5 mm (Front)", Vector3(0.04, y, fz - 0.006), Vector2(0.007, 0.007), BLACK, false, true, "Headset-Kombibuchse (CTIA, 4-polig).", "")


func _g_rear() -> void:
	var rz := GD / 2
	var z := rz + 0.002
	# Netzteil unten (Lüfter zeigt nach unten): Gehäuse und Wabengitter baut Netzteil, hier Buchse und Schalter
	c14 = _anschluss("c14", "c13", "Netzteil – Kaltgerätebuchse C14", Vector3(0.044, 0.053, rz - 0.001), Vector2(0.028, 0.022), BLACK, false, false, "Netzeingang 230 V AC. Passende Kupplung: C13 (Kaltgerätekabel).", "230V~")
	var sw := Clickable.new()
	sw.display_name = "Netzteilschalter"
	sw.position = Vector3(0.017, 0.053, rz)
	psu_schalter = sw
	add_child(sw)
	psu_rocker = Build.box(sw, Vector3(0.012, 0.02, 0.006), Vector3.ZERO, Color(0.05, 0.05, 0.05))
	psu_rocker.rotation_degrees.x = 12
	Build.label(sw, "I   O", Vector3(0, 0.017, 0.002), 24, Color(0.85, 0.85, 0.85), 0.00035)
	Build.collider(sw, Vector3(0.02, 0.028, 0.014))
	sw.prompt_cb = func(_p): return "Netzteilschalter: %s – [E] umschalten" % ("I (ein)" if psu_on else "O (aus)")
	sw.on_interact = func(_p): toggle_psu()
	sw.inspect_cb = func(): return "Netzteilschalter (Wippe)\nStellung: %s" % ("I = ein" if psu_on else "O = aus")
	# I/O-Blende des Mainboards (oben links, 44 × 159 mm)
	var io_x := -0.065
	Build.box(self, Vector3(0.046, 0.16, 0.002), Vector3(io_x, 0.35, rz + 0.001), SILVER)
	Build.label(self, "I/O · Mainboard", Vector3(io_x, 0.437, rz + 0.0025), 24, Color(0.85, 0.85, 0.85), 0.00035)
	var x1 := io_x - 0.011
	var x2 := io_x + 0.011
	var igpu := "\nGehört zur Prozessorgrafik (iGPU). Steckt eine Grafikkarte, schaltet das UEFI die iGPU ab (Primäre Anzeige: PCIe) – hier kommt dann kein Bild. Monitor an die Grafikkarte!"
	_anschluss("usb2_1", "usb_a", "USB-A 2.0", Vector3(x1, 0.418, z), Vector2(0.014, 0.006), BLACK, false, false, "USB 2.0 (480 Mbit/s), schwarz. Ideal für Maus und Tastatur.", "USB2")
	_anschluss("usb2_2", "usb_a", "USB-A 2.0", Vector3(x2, 0.418, z), Vector2(0.014, 0.006), BLACK, false, false, "USB 2.0 (480 Mbit/s), schwarz.", "USB2")
	_anschluss("hdmi", "hdmi", "HDMI (Mainboard, iGPU)", Vector3(x1, 0.396, z), Vector2(0.015, 0.0055), BLACK, true, false, "HDMI 2.1 am Mainboard." + igpu, "HDMI")
	_anschluss("dp", "dp", "DisplayPort (Mainboard, iGPU)", Vector3(x2, 0.396, z), Vector2(0.016, 0.0065), BLACK, true, false, "DisplayPort 1.4 am Mainboard." + igpu, "DP")
	_anschluss("usb10_1", "usb_a", "USB-A 3.2 Gen 2", Vector3(x1, 0.374, z), Vector2(0.014, 0.006), ROT_10G, false, false, "USB 3.2 Gen 2 (10 Gbit/s), rot. Die Farbe ist nicht genormt – Aufschrift lesen.", "10G")
	_anschluss("usb10_2", "usb_a", "USB-A 3.2 Gen 2", Vector3(x2, 0.374, z), Vector2(0.014, 0.006), ROT_10G, false, false, "USB 3.2 Gen 2 (10 Gbit/s), rot.", "10G")
	_anschluss("usb3_1", "usb_a", "USB-A 3.2 Gen 1", Vector3(x1, 0.352, z), Vector2(0.014, 0.006), USB3_BLUE, false, false, "USB 3.2 Gen 1 (5 Gbit/s), blau.", "5G")
	_anschluss("usb3_2", "usb_a", "USB-A 3.2 Gen 1", Vector3(x2, 0.352, z), Vector2(0.014, 0.006), USB3_BLUE, false, false, "USB 3.2 Gen 1 (5 Gbit/s), blau.", "5G")
	_anschluss("usbc", "usbc", "USB-C 3.2 Gen 2 (DP-Alt-Mode, iGPU)", Vector3(x1, 0.332, z), Vector2(0.009, 0.0035), BLACK, true, false, "USB-C, 10 Gbit/s, mit DisplayPort-Symbol: liefert Bild im DP-Alt-Mode – aber über die Prozessorgrafik." + igpu, "USB-C DP")
	_anschluss("rj45", "rj45", "Ethernet RJ45 (2,5 GbE)", Vector3(x2, 0.329, z), Vector2(0.016, 0.013), BLACK, false, false, "Netzwerk 2,5 Gbit/s. Link-/Activity-LEDs zeigen die Verbindung.", "LAN")
	_anschluss("line_in", "klinke", "Audio Line-In (blau)", Vector3(io_x - 0.014, 0.298, z), Vector2(0.007, 0.007), Color(0.3, 0.5, 0.9), false, false, "Line-In, 3,5 mm (blau).", "IN")
	_anschluss("line_out", "klinke", "Audio Line-Out (grün)", Vector3(io_x, 0.298, z), Vector2(0.007, 0.007), Color(0.3, 0.8, 0.3), false, false, "Line-Out / Lautsprecher, 3,5 mm (grün).", "OUT")
	_anschluss("mic", "klinke", "Mikrofon (rosa)", Vector3(io_x + 0.014, 0.298, z), Vector2(0.007, 0.007), Color(0.95, 0.5, 0.7), false, false, "Mikrofon-Eingang, 3,5 mm (rosa).", "MIC")
	# Hecklüfter 120 mm (oben rechts)
	Build.box(self, Vector3(0.12, 0.12, 0.004), Vector3(0.035, 0.35, rz + 0.002), Color(0.06, 0.06, 0.07))
	fans.append(_luefter(self, Vector3(0.035, 0.35, rz + 0.0045), 0.05, Basis.IDENTITY))
	# Sieben Slotblenden; Slot 2–3 belegt die Grafikkarte
	var sx := -0.035
	var slot_y := func(i: int) -> float: return 0.262 - i * SLOT
	for i in 7:
		if i == 1 or i == 2:
			continue
		slotblenden[i] = Build.box(self, Vector3(0.1, SLOT - 0.003, 0.002), Vector3(sx, slot_y.call(i), rz + 0.001), SILVER.darkened(0.15))
	# Slotblech der Grafikkarte (zwei Slots hoch) mit Lüftungsschlitzen in der unteren Hälfte
	var by: float = (slot_y.call(1) + slot_y.call(2)) / 2.0
	Build.box(self, Vector3(0.1, SLOT * 2 - 0.002, 0.002), Vector3(sx, by, rz + 0.001), Color(0.2, 0.2, 0.22))
	for i in 6:
		Build.box(self, Vector3(0.004, SLOT * 0.6, 0.002), Vector3(sx - 0.04 + i * 0.01, slot_y.call(2), rz + 0.0022), Color(0.05, 0.05, 0.05))
	Build.label(self, "GRAFIKKARTE", Vector3(sx + 0.03, slot_y.call(2), rz + 0.0025), 20, Color(0.85, 0.85, 0.85), 0.00032)
	# Ausgänge der Grafikkarte: in einer waagerechten Reihe, jede Buchse steht hochkant
	var gy: float = slot_y.call(1)
	var gpu := "\nAusgang der Grafikkarte (Nordlicht GX 7700, fiktiv). Bei verbauter Grafikkarte gehört der Monitor hierhin."
	var gp := [
		["gpu_dp1", "dp", "DisplayPort 1.4a (Grafikkarte)", -0.072, Vector2(0.016, 0.0065), "DP"],
		["gpu_dp2", "dp", "DisplayPort 1.4a (Grafikkarte)", -0.052, Vector2(0.016, 0.0065), "DP"],
		["gpu_dp3", "dp", "DisplayPort 1.4a (Grafikkarte)", -0.032, Vector2(0.016, 0.0065), "DP"],
		["gpu_hdmi", "hdmi", "HDMI 2.1 (Grafikkarte)", -0.011, Vector2(0.015, 0.0055), "HDMI"],
	]
	for e in gp:
		var p := _anschluss(e[0], e[1], e[2], Vector3(e[3], gy, z), e[4], BLACK, true, false, ("DisplayPort 1.4a." if e[1] == "dp" else "HDMI 2.1.") + gpu, "")
		p.rotation.z = PI / 2
		p.set_meta("gpu", true)
		var gl := Build.label(self, e[5], Vector3(e[3] + 0.0075, gy, rz + 0.0025), 20, Color(0.95, 0.95, 0.95), 0.00028)
		gl.rotation.z = PI / 2
		_gpu_rueck.append(p)
		_gpu_rueck.append(gl)


func _g_side() -> void:
	var side := Clickable.new()
	_seite = side
	side.display_name = "Glas-Seitenteil"
	side.position = Vector3(GW / 2 + 0.002, GH / 2, 0)
	add_child(side)
	side_mesh = Build.box(side, Vector3(0.004, GH - 0.006, GD - 0.006), Vector3.ZERO, Color.WHITE)
	var glas := StandardMaterial3D.new()
	glas.albedo_color = Color(0.25, 0.28, 0.32, 0.22)
	glas.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glas.roughness = 0.05
	glas.metallic_specular = 0.9
	side_mesh.material_override = glas
	Build.collider(side, Vector3(0.008, GH - 0.02, GD - 0.02))
	side.prompt_cb = func(_p): return "Glas-Seitenteil – [E] %s · [R] PC um 90° drehen · [L] %s" % [("wieder anbringen" if side_open else "abnehmen (Gehäuse öffnen)"), ("PC aufstellen" if liegt else "PC hinlegen")]
	side.on_interact = func(_p): toggle_side()
	side.on_alt = func(_p): drehen_90()
	side.inspect_text = "Durch das Glas sichtbar: Mainboard, CPU-Kühler, zwei RAM-Riegel und eine große Grafikkarte im oberen PCIe-x16-Steckplatz (Nordlicht GX 7700, fiktiv).\nIhre Bildausgänge liegen hinten in den Slotblenden, nicht an der I/O-Blende."
	# Innenleben: immer sichtbar (Glasseite)
	interior = Node3D.new()
	add_child(interior)
	var ix := -GW / 2 + 0.006
	Build.box(interior, Vector3(0.003, 0.3, 0.3), Vector3(ix, 0.3, 0.07), Color(0.16, 0.2, 0.19))   # Mainboard (ATX)
	_board_details(ix)
	# Innenbeleuchtung (stilisiert: Werkstattlampe), damit Stecker auch bei ausgeschaltetem PC erkennbar sind
	var licht := OmniLight3D.new()
	licht.position = Vector3(0.02, 0.36, 0.05)
	licht.omni_range = 0.35
	licht.omni_attenuation = 0.0   # sonst steigt die Helligkeit auf wenige Zentimeter Abstand stark an (CPU weiß)
	licht.light_energy = 1.5
	interior.add_child(licht)
	Build.box(interior, Vector3(0.006, 0.03, 0.03), Vector3(ix + 0.005, 0.36, 0.205), Color(0.3, 0.3, 0.32))   # I/O-Abdeckung
	_g_stecker(ix)
	_g_kuehlung(ix)
	# Vier DIMM-Steckplätze (von der CPU aus A1, A2, B1, B2), Riegel DDR5 in A2 und B2 (Dual-Channel laut Handbuch)
	var slots := {"A1": 0.013, "A2": 0.004, "B1": -0.005, "B2": -0.014}
	for sn in slots:
		Build.box(interior, Vector3(0.006, 0.142, 0.006), Vector3(ix + 0.004, 0.35, slots[sn]), Color(0.08, 0.08, 0.09))
		var sl := Build.label(interior, sn, Vector3(ix + 0.0022, 0.426, slots[sn]), 16, Color(0.9, 0.9, 0.9), 0.0002)
		sl.rotation_degrees.y = 90
	for sn in ["A2", "B2"]:
		var riegel := Clickable.new()
		riegel.display_name = "RAM-Riegel (DIMM %s)" % sn
		riegel.position = Vector3(ix + 0.021, 0.35, slots[sn])
		interior.add_child(riegel)
		# Platine (grün, Rand sichtbar über dem Slot), Heatspreader beidseitig mit Kamm oben
		Build.box(riegel, Vector3(0.031, 0.133, 0.0012), Vector3(-0.001, 0, 0), Color(0.08, 0.3, 0.15))
		for sz in [-0.0022, 0.0022]:
			Build.box(riegel, Vector3(0.026, 0.131, 0.0016), Vector3(0.002, 0, sz), Color(0.1, 0.1, 0.12))
		for i in 6:
			Build.box(riegel, Vector3(0.003, 0.004, 0.0062), Vector3(0.0135, -0.05 + i * 0.02, 0), Color(0.16, 0.16, 0.18))
		Build.box(riegel, Vector3(0.012, 0.05, 0.0002), Vector3(0.0, 0.03, 0.0031), Color(0.75, 0.75, 0.72))   # Typenschild
		_rgb.append(Build.box(riegel, Vector3(0.004, 0.128, 0.007), Vector3(0.017, 0, 0), Color(0.2, 0.2, 0.22)))
		Build.collider(riegel, Vector3(0.036, 0.135, 0.016))
		var slot_name: String = sn
		riegel.prompt_cb = func(_p): return _ram_prompt(slot_name)
		riegel.on_interact = func(_p): _ram_e(slot_name)
		riegel.on_alt = func(_p): _ram_r(slot_name)
		riegel.inspect_cb = func(): return ("DIMM-Steckplatz %s – leer. Mit einem Riegel gehört er laut Handbuch in A2." % slot_name) if ram_zustand[slot_name] == "ab" else "Arbeitsspeicher DDR5, 16 GB, Steckplatz %s%s.\nDie Kerbe sitzt bei DDR5 fast mittig – DDR4 passt nicht hinein.\nZustand: %s\nOb ein Riegel Fehler hat, sieht man ihm nicht an: MemTest86+ und Ausschlussverfahren." % [slot_name, " (neu)" if ram_zustand[slot_name] == "neu" else "", "eingerastet, beide Halteklammern zu" if not ram_lose.has(slot_name) else "NICHT eingerastet – obere Halteklammer offen, Riegel steht schief im Slot"]
		_riegel[sn] = riegel
	ram_ansicht = RamAnsicht.new().setup(self)
	interior.add_child(ram_ansicht)
	# Grafikkarte: Platine liegt waagerecht, Kühler mit drei Lüftern zeigt nach unten
	var gy := 0.262 - 1.5 * SLOT
	var gpu := Node3D.new()
	_gpu_knoten = gpu
	gpu.position = Vector3(-0.035, gy, 0.065)
	interior.add_child(gpu)
	# Lüfterabdeckung unten, Lamellenpaket in der Mitte, schwarze Platine, Backplate oben
	Build.box(gpu, Vector3(0.1, 0.014, 0.31), Vector3(0, -0.013, 0), Color(0.13, 0.13, 0.15))
	Build.box(gpu, Vector3(0.003, 0.004, 0.3), Vector3(0.0495, -0.0045, 0), Color(0.55, 0.56, 0.6))   # Zierleiste
	# Lamellenpaket mit Aussparung für den Stromanschluss an der Kante zur Glasseite (GpuStrom.ORT)
	for teil in [[-0.149, GpuStrom.ORT.z - 0.017], [GpuStrom.ORT.z + 0.017, 0.147]]:
		var lg: float = teil[1] - teil[0]
		var lz: float = (teil[0] + teil[1]) / 2
		Build.box(gpu, Vector3(0.094, 0.021, lg), Vector3(-0.002, 0.005, lz), Color(0.05, 0.05, 0.06))   # Innenraum hinter den Lamellen
		PcOptik.lamellen(gpu, Vector3(0.0, 0.005, lz), Vector3(0.096, 0.02, lg - 0.004), 2, int(lg / 0.004))
	Build.box(gpu, Vector3(0.07, 0.021, 0.036), Vector3(-0.014, 0.005, GpuStrom.ORT.z), Color(0.03, 0.03, 0.035))   # Grund der Aussparung
	for hz in [-0.06, -0.02, 0.02]:
		PcOptik.heatpipe(gpu, -0.048, 0.049, 0.0, hz, 0.0025)
	Build.box(gpu, Vector3(0.1, 0.0016, 0.305), Vector3(0, 0.0163, 0), Color(0.04, 0.05, 0.05))   # Platine
	Build.box(gpu, Vector3(0.1, 0.003, 0.31), Vector3(0, 0.021, 0), Color(0.2, 0.21, 0.23))   # Backplate
	for i in 9:
		Build.box(gpu, Vector3(0.06, 0.0005, 0.004), Vector3(-0.01, 0.0227, -0.12 + i * 0.008), Color(0.06, 0.06, 0.07))   # Lüftungsschlitze
	_rgb.append(Build.box(gpu, Vector3(0.002, 0.003, 0.25), Vector3(0.0512, -0.0175, -0.01), Color(0.2, 0.2, 0.22)))
	var gl := Build.label(gpu, "NORDLICHT GX 7700", Vector3(0.0515, -0.0115, -0.01), 22, Color(0.85, 0.87, 0.9), 0.00045)
	gl.rotation_degrees.y = 90
	for i in 3:
		fans.append(_luefter(gpu, Vector3(0, -0.0215, -0.1 + i * 0.1), 0.042, Basis(Vector3.RIGHT, PI / 2)))
		Build.cylinder(gpu, 0.045, 0.0015, Vector3(0, -0.0205, -0.1 + i * 0.1), Color(0.03, 0.03, 0.035))
	# Zusatzstrom 12V-2x6 an der Oberkante (Auftrag 2.5)
	gpu_strom = GpuStrom.new()
	gpu.add_child(gpu_strom)
	gpu_strom.baue(self)
	gpu_sitz = GpuSitz.new()
	gpu.add_child(gpu_sitz)
	gpu_sitz.baue(self)
	# Netzteil- und SATA-Kabel (ersetzen die einfachen Steckerkästen, übernehmen EPS und 12V-2x6)
	verkabelung = NetzteilKabel.new()
	interior.add_child(verkabelung)
	verkabelung.baue(self, ix)
	verkabelung.uebernehmen(_eps_mesh.get_parent(), gpu_strom.stecker_clickable())
	var stecker_clk := {"atx": _atx_clk, "eps": _eps_mesh.get_parent(), "gpu": gpu_strom.stecker_clickable()}
	for n in stecker_clk:
		var sa := SteckerAnsicht.new().setup(self, n)
		interior.add_child(sa)
		sa.anhaengen(stecker_clk[n])
		stecker_ansicht[n] = sa
	# Netzteilabdeckung oben (die abnehmbare Blende zur Glasseite baut Netzteil) und zwei Frontlüfter mit Leuchtring
	Build.box(interior, Vector3(GW - 0.008, 0.003, GD - 0.008), Vector3(0, 0.1025, 0), Color(0.09, 0.09, 0.1))
	for i in 12:
		Build.box(interior, Vector3(0.05, 0.0006, 0.004), Vector3(-0.06, 0.1042, -0.02 + i * 0.012), Color(0.03, 0.03, 0.035))
	for fy in [0.19, 0.33]:
		fans.append(_luefter(interior, Vector3(0, fy, -GD / 2 + 0.03), 0.055, Basis.IDENTITY))
		PcOptik.rahmen(interior, Vector3(0, fy, -GD / 2 + 0.035), Basis.IDENTITY, 0.12, 0.058, 0.025)
		var ring := Build.cylinder(interior, 0.06, 0.004, Vector3(0, fy, -GD / 2 + 0.027), Color(0.2, 0.2, 0.22), true)
		_rgb.append(ring)
		# Staubschicht auf dem Frontlüfter (Auftrag 1.5)
		_staub.append(Build.box(interior, Vector3(0.1, 0.1, 0.002), Vector3(0, fy, -GD / 2 + 0.036), STAUB))


## Sichtbare Bauteile des Mainboards: Spannungswandler-Kühler links und über dem Sockel mit Spulenreihe,
## Chipsatz-Kühler unter dem PCIe-Slot. Nur Optik, keine Logik.
func _board_details(ix: float) -> void:
	board_optik = Node3D.new()
	board_optik.name = "BoardOptik"
	interior.add_child(board_optik)
	var kk := Color(0.22, 0.23, 0.25)
	# Spannungswandler: Spulen (Chokes) in einer Reihe, darüber gerippte Kühlkörper
	for i in 7:
		Build.box(board_optik, Vector3(0.006, 0.008, 0.008), Vector3(ix + 0.0045, 0.318 + i * 0.012, 0.124), Color(0.28, 0.28, 0.3))
	for i in 6:
		Build.box(board_optik, Vector3(0.006, 0.008, 0.008), Vector3(ix + 0.0045, 0.392, 0.068 + i * 0.012), Color(0.28, 0.28, 0.3))
	Build.box(board_optik, Vector3(0.016, 0.1, 0.018), Vector3(ix + 0.0095, 0.355, 0.142), kk)
	PcOptik.lamellen(board_optik, Vector3(ix + 0.019, 0.355, 0.142), Vector3(0.005, 0.1, 0.018), 1, 14, kk.lightened(0.15), 0.003)
	Build.box(board_optik, Vector3(0.014, 0.016, 0.07), Vector3(ix + 0.0085, 0.405, 0.1), kk)
	PcOptik.lamellen(board_optik, Vector3(ix + 0.017, 0.405, 0.1), Vector3(0.004, 0.016, 0.07), 2, 10, kk.lightened(0.15), 0.003)
	var vl := Build.label(board_optik, "VALTOR", Vector3(ix + 0.0222, 0.355, 0.142), 22, Color(0.8, 0.8, 0.82), 0.0003)
	vl.rotation_degrees.y = 90
	vl.rotation_degrees.z = 90
	# Chipsatz-Kühler unten mittig, mit Logo
	Build.box(board_optik, Vector3(0.007, 0.04, 0.045), Vector3(ix + 0.005, 0.18, 0.03), kk)
	var cl := Build.label(board_optik, "B650", Vector3(ix + 0.0087, 0.18, 0.03), 24, Color(0.75, 0.76, 0.8), 0.0003)
	cl.rotation_degrees.y = 90


## Stromstecker am Mainboard (EPS oben links, ATX-24-Pin vorn) und Debug-LEDs.
func _g_stecker(ix: float) -> void:
	var schwarz := Color(0.04, 0.04, 0.045)
	# EPS-12-V-Buchse (8-polig) oben hinten am Mainboard, Kabelstrang zur Netzteilabdeckung
	Build.box(interior, Vector3(0.006, 0.01, 0.02), Vector3(ix + 0.004, 0.4, 0.17), Color(0.85, 0.85, 0.82))
	var eps := Clickable.new()
	eps.display_name = "EPS-12-V-Stecker (CPU)"
	eps.position = Vector3(ix + 0.012, 0.4, 0.17)
	interior.add_child(eps)
	_eps_mesh = Build.box(eps, Vector3(0.012, 0.011, 0.021), Vector3.ZERO, schwarz)
	Build.box(eps, Vector3(0.006, 0.006, 0.016), Vector3(0.009, 0, 0), Color(0.9, 0.75, 0.2))   # Adern gelb/schwarz
	Build.collider(eps, Vector3(0.03, 0.03, 0.035))
	eps.prompt_cb = func(_p): return "EPS-12-V-Stecker (CPU) – %s" % ("sitzt fest" if eps_sitzt else "[E] bis zum Einrasten eindrücken")
	eps.on_interact = func(_p): eps_einrasten()
	eps.inspect_cb = func(): return "EPS-12-V-Stecker, 8-polig (4+4), versorgt die CPU über die Spannungswandler.\nCodiert: passt nicht in eine PCIe-6+2-Buchse und umgekehrt.\nZustand: %s" % ("eingerastet" if eps_sitzt else "NICHT eingerastet – Rastnase steht hoch, Stecker sitzt schief")
	# ATX-24-Pin vorn rechts am Mainboard (steckt fest)
	var atx := Clickable.new()
	atx.display_name = "ATX-24-Pin-Stecker"
	atx.position = Vector3(ix + 0.014, 0.3, -0.07)
	interior.add_child(atx)
	var atx_mesh := Build.box(atx, Vector3(0.016, 0.052, 0.012), Vector3.ZERO, schwarz)
	Build.collider(atx, Vector3(0.03, 0.06, 0.03))
	# Netzteil mit Tester (Auftrag 1.7) übernimmt Prompt und Handgriffe am ATX-Stecker
	netzteil = Netzteil.new()
	interior.add_child(netzteil)
	netzteil.baue(self, ix)
	netzteil.atx_stecker(atx, atx_mesh)
	_atx_clk = atx
	# NVMe-SSD und SATA-Festplatte mit Datenkabel (Auftrag 1.8)
	speicher = Datentraeger.new()
	interior.add_child(speicher)
	speicher.baue(self, ix)
	# CMOS-Batterie und UEFI-Einstellungen (Auftrag 1.9)
	cmos = CmosBatterie.new()
	interior.add_child(cmos)
	cmos.baue(self, ix)
	# Onboard-LAN und freier PCIe-x1-Steckplatz (Auftrag 2.3)
	nic = Netzwerkkarte.new()
	interior.add_child(nic)
	nic.baue(self, ix)
	# USB-3.2-Header für die Frontbuchsen (Auftrag 2.9)
	front_usb = FrontUsb.new()
	interior.add_child(front_usb)
	front_usb.baue(self, ix)
	# Debug-LEDs neben dem ATX-Stecker
	var names := ["CPU", "DRAM", "VGA", "BOOT"]
	for i in names.size():
		var led := Build.led(interior, Vector3(ix + 0.002, 0.27 - i * 0.008, -0.05), 0.003)
		led.rotation_degrees.y = 90
		_debug_leds[names[i]] = led
		var l := Build.label(interior, names[i], Vector3(ix + 0.0022, 0.27 - i * 0.008, -0.037), 20, Color(0.9, 0.9, 0.9), 0.00025)
		l.rotation_degrees.y = 90


## CPU mit Wärmeleitpaste und Turmkühler (abschraubbar, Auftrag 1.5). Kühler sitzt auf der CPU an der Mainboardwand.
func _g_kuehlung(ix: float) -> void:
	var cpu := Clickable.new()
	_cpu = cpu
	cpu.display_name = "CPU (Heatspreader)"
	cpu.position = Vector3(ix + 0.004, 0.35, 0.09)
	interior.add_child(cpu)
	# Trägerplatine (grün) mit vernickeltem Heatspreader und Aufdruck (AM5: Deckel mit Aussparungen an den Seiten)
	_cpu_mesh = Build.box(cpu, Vector3(0.0012, 0.04, 0.04), Vector3(-0.0009, 0, 0), Color(0.16, 0.36, 0.2))
	var ihs := Build.box(_cpu_mesh, Vector3(0.0022, 0.034, 0.032), Vector3(0.0017, 0, 0), Color(0.52, 0.53, 0.53))
	var ihs_mat := StandardMaterial3D.new()
	ihs_mat.albedo_color = Color(0.5, 0.51, 0.52)
	ihs_mat.metallic = 0.75
	ihs_mat.roughness = 0.38
	ihs.material_override = ihs_mat
	for sy in [-0.012, 0.012]:
		for sz in [-0.0156, 0.0156]:
			Build.box(_cpu_mesh, Vector3(0.0024, 0.006, 0.0012), Vector3(0.0017, sy, sz), Color(0.16, 0.36, 0.2))   # Aussparungen
	var cl := Build.label(_cpu_mesh, "ARKON X8 7800\n8C/16T · AM5", Vector3(0.0029, 0.0, 0.0), 18, Color(0.28, 0.28, 0.3), 0.00022)
	cl.rotation_degrees.y = 90
	Build.box(_cpu_mesh, Vector3(0.0004, 0.003, 0.003), Vector3(-0.0001, -0.0175, -0.0175), Color(0.85, 0.7, 0.25))   # Dreieck-Markierung
	_wlp_mesh = Build.box(cpu, Vector3(0.001, 0.032, 0.028), Vector3(0.0033, 0, 0), WLP_ALT)
	_cpu_form = Build.collider(cpu, Vector3(0.012, 0.05, 0.045))
	_cpu_form.disabled = true
	sockel = CpuSockel.new()
	interior.add_child(sockel)
	sockel.baue(self, cpu.position + Vector3(-0.001, 0, 0))
	cpu_ansicht = CpuAnsicht.new().setup(self)
	interior.add_child(cpu_ansicht)
	cpu.prompt_cb = func(_p): return _cpu_prompt()
	cpu.on_interact = func(_p): paste_minispiel()
	cpu.on_alt = func(_p):
		if cpu_da:
			sockel.ausbauen()
		elif not montage:
			sockel.pruefen()
	cpu.inspect_cb = func(): return ("CPU-Sockel AM5 (LGA 1718), leer. Die Pins sitzen im Sockel: nicht berühren. Goldenes Dreieck an der CPU auf das Dreieck am Rahmen.%s\n" % sockel.befund() if not cpu_da else "") + "CPU, Sockel AM5. Der Heatspreader gibt die Wärme über die Wärmeleitpaste an den Kühler ab.\nPaste: %s" % {
		"alt": "eingetrocknet, rissig, grau-krümelig – leitet kaum noch Wärme",
		"entfernt": "entfernt, Heatspreader blank (so nicht betreiben!)",
		"neu": "frisch, dünn und gleichmäßig verteilt",
		"ok": "in Ordnung"}[wlp]
	var k := Clickable.new()
	_kuehler = k
	k.display_name = "CPU-Kühler"
	k.position = KUEHLER_AN
	interior.add_child(k)
	# Turmkühler: vernickelte Bodenplatte an der CPU (−X), vier Kupfer-Heatpipes, Lamellen quer zur Luft (+Z), Deckel
	Build.box(k, Vector3(0.008, 0.042, 0.042), Vector3(-0.056, 0, 0), PcOptik.NICKEL)
	Build.box(k, Vector3(0.012, 0.05, 0.03), Vector3(-0.046, 0, 0), Color(0.15, 0.15, 0.16))   # Halteklammer
	for hy in [-0.027, -0.009, 0.009, 0.027]:
		PcOptik.heatpipe(k, -0.054, 0.061, hy, -0.01, 0.003)
	PcOptik.lamellen(k, Vector3(0.012, 0, 0), Vector3(0.094, 0.12, 0.05), 0, 40)
	Build.box(k, Vector3(0.003, 0.122, 0.052), Vector3(0.0605, 0, 0), Color(0.12, 0.12, 0.13))   # Deckel
	for hy in [-0.027, -0.009, 0.009, 0.027]:
		var kappe := Build.cylinder(k, 0.0032, 0.002, Vector3(0.0625, hy, -0.01), PcOptik.NICKEL)
		kappe.rotation_degrees.z = 90
	var kl := Build.label(k, "FROSTKAMM", Vector3(0.0622, 0, 0.013), 18, Color(0.75, 0.77, 0.8), 0.0003)
	kl.rotation_degrees.y = 90
	kl.rotation_degrees.z = 90
	# 120-mm-Lüfter vorn am Kühler (eigene Klasse, Auftrag 1.6), Luft strömt nach +Z in die Lamellen
	cpu_luefter = CpuLuefter.new()
	cpu_luefter.position = Vector3(0.0, 0, -0.038)
	k.add_child(cpu_luefter)
	cpu_luefter.baue(self, _rgb, _staub)
	_staub.append(Build.box(k, Vector3(0.115, 0.004, 0.048), Vector3(0.0, 0.061, 0), STAUB))
	# Schutzfolie auf der Bodenplatte (zeigt zur CPU, −X) mit Warnaufdruck
	_folie = Node3D.new()
	k.add_child(_folie)
	var fm := Build.box(_folie, Vector3(0.0008, 0.042, 0.042), Vector3(-0.0605, 0, 0), Color(0.55, 0.75, 0.95))
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.55, 0.75, 0.95, 0.75)
	fmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fm.material_override = fmat
	var fl := Build.label(_folie, "VOR MONTAGE\nENTFERNEN", Vector3(-0.0612, 0, 0), 20, Color(0.8, 0.1, 0.1), 0.0003)
	fl.rotation_degrees.y = -90
	_folie.visible = false
	Build.collider(k, Vector3(0.12, 0.12, 0.05))
	k.prompt_cb = func(_p): return _kuehler_prompt()
	k.on_interact = func(_p):
		if kuehler_montiert:
			ausblasen()
		elif paste != null and wlp == "neu":
			paste_minispiel()
		else:
			kuehler_montieren()
	k.on_alt = func(_p):
		if kuehler_montiert:
			kuehler_abnehmen()
		elif kuehler_folie:
			folie_abziehen()
		else:
			ausblasen()
	k.inspect_cb = func(): return "Tower-Kühler mit 120-mm-Lüfter (4-Pin-PWM an CPU_FAN).\nLamellen und Lüfter: %s%s" % [
		"dicht mit Staub und Tierhaaren zugesetzt – die Luft kommt kaum durch" if staub else "sauber",
		"\nAuf der Bodenplatte klebt noch die Schutzfolie („Vor Montage entfernen“) – sie isoliert, die CPU würde glühen." if kuehler_folie and not kuehler_montiert else ""]


func _kuehler_prompt() -> String:
	if not kuehler_montiert:
		return "CPU-Kühler (abgenommen) – [E] %s%s" % ["aufsetzen und über Kreuz verschrauben (Minispiel)" if paste != null and wlp == "neu" else "wieder montieren (Schrauben über Kreuz)",
			" · [R] Schutzfolie vom Kühlerboden abziehen" if kuehler_folie else (" · [R] mit Druckluft ausblasen" if staub else "")]
	return "CPU-Kühler – %s[R] abschrauben" % ("[E] mit Druckluft ausblasen · " if staub else "sauber · ")


func _cpu_prompt() -> String:
	if not cpu_da:
		if montage:
			return "CPU-Sockel AM5 (leer) – [E] CPU einsetzen (Dreieck an Dreieck)"
		return sockel.prompt()
	match wlp:
		"alt":
			return "CPU – [E] alte Wärmeleitpaste mit Isopropanol entfernen (Minispiel)" + sockel.prompt()
		"entfernt":
			return "CPU – [E] neue Wärmeleitpaste auftragen (Minispiel)" + sockel.prompt()
	return "CPU – frische Wärmeleitpaste · [E] Paste ansehen und Kühler montieren" + sockel.prompt() if not kuehler_montiert else "CPU – frische Wärmeleitpaste aufgetragen"


## Kühlung (Fall-Vorbereitung, ohne Zeit/Meldung): Staub in Lüftern/Lamellen, Zustand der Paste.
## CPU im Sockel ein-/ausblenden (Barebone-Montage, ohne Zeit/Meldung).
func cpu_eingesetzt(da: bool) -> void:
	cpu_da = da
	_cpu_mesh.visible = da
	if _wlp_mesh:
		_wlp_mesh.visible = da and wlp != "entfernt"   # Paste klebt auf der CPU, nicht im Sockel


## Schutzfolie auf dem Kühlerboden (neuer Kühler) setzen bzw. abziehen.
func set_folie(an: bool) -> void:
	kuehler_folie = an
	if _folie:
		_folie.visible = an


func folie_abziehen() -> void:
	if not kuehler_folie or kuehler_montiert:
		return
	set_folie(false)
	Game.add_time(5)
	if Game.fall:
		Game.fall.log_event("Schutzfolie vom Kühlerboden abgezogen")
	Game.msg("Schutzfolie von der Bodenplatte abgezogen – blankes Kupfer, keine Fingerabdrücke draufbringen.")


## Kühler liegt abgenommen neben dem PC (Barebone-Montage, ohne Zeit/Meldung).
func kuehler_bereitlegen() -> void:
	kuehler_montiert = false
	_kuehler.position = KUEHLER_AB
	_kuehler.rotation_degrees.z = -90.0   # auf die Seite gelegt, Bodenplatte zeigt nach oben
	_cpu_form.disabled = false


## Grafikkarte samt Ausgängen in den Slotblenden ein-/ausblenden (Barebone-Montage).
func gpu_eingebaut(da: bool) -> void:
	if da and not gpu_da and schrauben:
		schrauben.eingesetzt("gpu")    # frisch eingesetzte Karte: Slotschrauben noch nicht drin
	gpu_da = da
	_gpu_knoten.visible = da
	for n in _gpu_rueck:
		n.visible = da
		for c in n.find_children("*", "CollisionShape3D", true, false):
			c.disabled = not da


func set_kuehlung(staubig: bool, paste: String) -> void:
	staub = staubig
	wlp = paste
	for m in _staub:
		m.visible = staub
	if _wlp_mesh:
		_wlp_mesh.visible = cpu_da and wlp != "entfernt"
		_wlp_mesh.material_override = null
		var mat := StandardMaterial3D.new()
		mat.albedo_color = WLP_ALT if wlp == "alt" else Color(0.78, 0.8, 0.82)
		_wlp_mesh.material_override = mat


## Kühlung in Ordnung: sauber, frische Paste, Kühler montiert.
func kuehlung_ok() -> bool:
	return not staub and wlp in ["neu", "ok"] and kuehler_montiert


func _im_gehaeuse(teil: String) -> bool:
	if not side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return false
	eingriff.emit(teil)
	return true


func _hat(werkzeug: String, schublade: String) -> bool:
	if Game.fall and Game.fall.werkzeug.has(werkzeug):
		return true
	Game.msg("Dafür brauchst du %s – liegt in der Schublade „%s“." % [werkzeug, schublade])
	return false


func ausblasen() -> void:
	if not _im_gehaeuse("kuehler") or not staub or not _hat("Druckluftspray", "Lüfter & Kühlung"):
		return
	set_kuehlung(false, wlp)
	Game.add_time(120, "reinigen")
	Game.fall.log_event("Kühler, Lüfter und Staubfilter mit Druckluft gereinigt")
	Game.msg("Kühlerlamellen, CPU-Lüfter und Frontlüfter ausgeblasen – Lüfter dabei festgehalten, sonst drehen sie über und das Lager leidet.")


func kuehler_abnehmen() -> void:
	if not _im_gehaeuse("kuehler") or not kuehler_montiert:
		return
	if not _hat("Schraubendreher", "Werkzeug"):
		return
	kuehler_montiert = false
	_kuehler.position = KUEHLER_AB
	_kuehler.rotation_degrees.z = -90.0   # auf die Seite gelegt, Bodenplatte zeigt nach oben
	_cpu_form.disabled = false
	Game.add_time(90)
	Game.fall.log_event("CPU-Kühler abgeschraubt")
	Game.msg("Vier Schrauben über Kreuz gelöst, Lüfterkabel von CPU_FAN abgezogen. Kühler liegt neben dem PC.%s" % (
		" Die Paste ist eingetrocknet und rissig." if wlp == "alt" else ""))


func kuehler_montieren() -> void:
	if not _im_gehaeuse("kuehler") or kuehler_montiert:
		return
	if not cpu_da:
		Game.msg("Erst die CPU einsetzen.")
		return
	kuehler_montiert = true
	_kuehler.position = KUEHLER_AN
	_kuehler.rotation_degrees.z = 0.0
	_cpu_form.disabled = true
	paste = null
	Game.add_time(120)
	Game.fall.log_event("CPU-Kühler montiert (%s)%s" % ["frische Paste" if wlp == "neu" else "OHNE frische Paste", ", Schutzfolie NOCH AUF dem Kühlerboden" if kuehler_folie else ""])
	if wlp == "entfernt":
		Game.msg("Kühler montiert – aber ohne Wärmeleitpaste! Die CPU wird so in Sekunden heiß.")
	else:
		Game.msg("Kühler über Kreuz festgeschraubt, Lüfterkabel wieder an CPU_FAN.")


## Minispiel Wärmeleitpaste öffnen (Kühler muss ab sein): reinigen, auftragen, Kühler verschrauben.
func paste_minispiel() -> WaermeleitpasteAnsicht:
	if not cpu_da:
		if montage:
			montage.cpu_einsetzen()
		else:
			sockel.e()
		return null
	if not _im_gehaeuse("cpu") or kuehler_montiert:
		return null
	if paste == null:
		paste = Waermeleitpaste.new()
		if wlp == "alt":
			paste.alte_paste(11)
			paste.boden_sauber = false
		elif wlp in ["neu", "ok"]:
			paste.muster_auftragen("punkt", 0.2)
	var start := WaermeleitpasteAnsicht.REINIGEN
	if wlp == "alt" or paste.rueckstand() > 0.3:
		if not _hat("Isopropanol 99,9 %", "Kleinteile"):
			return null
	elif paste.volumen() >= 3.0:
		start = WaermeleitpasteAnsicht.MONTIEREN
	else:
		if not _hat("Wärmeleitpaste", "Kleinteile"):
			return null
		start = WaermeleitpasteAnsicht.AUFTRAGEN
	return WaermeleitpasteAnsicht.oeffnen(self, start)


## Stand des Minispiels in den Zustand der Paste übernehmen (ohne Zeit).
func paste_uebernehmen() -> void:
	if paste == null:
		return
	var z := wlp
	if paste.volumen() >= 3.0:
		z = "neu"
	elif paste.rueckstand() < 0.3:
		z = "entfernt"
	else:
		z = "alt" if wlp == "alt" else "entfernt"
	set_kuehlung(staub, z)


## Minispiel fertig: Kühler sitzt über Kreuz verschraubt, Ergebnis bestimmt die Wärmeableitung.
func paste_montiert(r: Dictionary) -> void:
	wlp_qualitaet = r.qualitaet
	set_kuehlung(staub, "neu")
	kuehler_montiert = true
	_kuehler.position = KUEHLER_AN
	_kuehler.rotation_degrees.z = 0.0
	_cpu_form.disabled = true
	Game.add_time(120)
	Game.fall.log_event("CPU-Kühler über Kreuz montiert, Wärmeableitung %d %% (%s)%s" % [roundi(r.qualitaet), Waermeleitpaste.stufe(r.qualitaet), ", Schutzfolie NOCH AUF dem Kühlerboden" if kuehler_folie else ""])
	Game.msg("Kühler montiert – Wärmeableitung %d %%. Lüfterkabel wieder an CPU_FAN." % roundi(r.qualitaet))
	paste = null


func wlp_bearbeiten() -> void:
	if not cpu_da:
		if montage:
			montage.cpu_einsetzen()
		return
	if not _im_gehaeuse("cpu") or kuehler_montiert:
		return
	match wlp:
		"alt":
			if not _hat("Isopropanol 99,9 %", "Kleinteile"):
				return
			set_kuehlung(staub, "entfernt")
			Game.add_time(120, "reinigen")
			Game.fall.log_event("Alte Wärmeleitpaste mit Isopropanol entfernt (CPU und Kühlerboden)")
			Game.msg("Alte Paste mit Isopropanol und fusselfreiem Tuch von CPU und Kühlerboden entfernt.")
		"entfernt":
			if not _hat("Wärmeleitpaste", "Kleinteile"):
				return
			set_kuehlung(staub, "neu")
			paste = null
			wlp_qualitaet = 92.0
			Game.add_time(30)
			Game.fall.log_event("Neue Wärmeleitpaste aufgetragen")
			Game.msg("Erbsengroßer Punkt Wärmeleitpaste in die Mitte – der Anpressdruck des Kühlers verteilt sie.")
		_:
			Game.msg("Die Paste ist frisch aufgetragen. Jetzt den Kühler montieren.")


## Belastungstest im OS ein-/ausschalten (CPU auf 100 % Last).
func belastung_umschalten() -> void:
	if state != S.RUNNING:
		return
	last = not last
	Game.add_time(5)
	if last:
		max_temp_last = cpu_temp
		last_zeit = 0.0
		_psu_last = 0.0
		_alarm = 0
	if Game.fall:
		Game.fall.log_event("Belastungstest %s (CPU %d °C)" % ["gestartet" if last else "beendet", roundi(cpu_temp)])


## Zieltemperatur der CPU in °C aus Last und Zustand der Kühlung (stilisiert, Größenordnung realistisch).
func _ziel_temp() -> float:
	if state == S.OFF:
		return 24.0
	var z := 38.0 + (32.0 if last else 0.0)
	if cmos.cpu_oc:
		z += 18.0 if last else 6.0   # höhere Kernspannung: deutlich mehr Abwärme
	if staub:
		z += 12.0
	if not kuehler_montiert or wlp == "entfernt":
		z += 70.0
	elif kuehler_folie:
		z += 40.0 + (25.0 if last else 0.0)   # Folie zwischen Paste und Kühlerboden: kaum Wärmeübergang
	elif wlp == "alt":
		z += 20.0
	elif wlp == "neu":
		z += maxf(0.0, 95.0 - wlp_qualitaet) * (0.6 if last else 0.2)   # schlecht verteilte Paste: Hitzenester
	if cpu_luefter and not cpu_luefter.kuehlt():
		z += 25.0
	return z


func _temperatur(delta: float) -> void:
	cpu_temp += (_ziel_temp() - cpu_temp) * (1.0 - exp(-delta / TEMP_TAU))
	if state != S.RUNNING:
		last = false
	if not last:
		return
	last_zeit += delta
	max_temp_last = maxf(max_temp_last, cpu_temp)
	if cpu_temp >= 90.0 and _alarm < 1:
		_alarm = 1
		Game.msg("CPU %d °C – Lüfter auf Maximum, die CPU drosselt den Takt (Thermal Throttling)." % roundi(cpu_temp))
		temperatur_alarm.emit(cpu_temp)
	if cpu_temp >= TJ_MAX:
		last = false
		Game.msg("CPU %d °C – Überhitzungsschutz: Das System schaltet schlagartig ab." % roundi(cpu_temp))
		thermisch_aus = true
		temperatur_alarm.emit(cpu_temp)
		_off(false)
		thermisch_aus = false


## Schwaches Netzteil: Unter Dauerlast bricht +12 V ein, das Gerät geht ohne Vorwarnung aus.
func _netzteil_pruefen(delta: float) -> void:
	netzteil.aktualisieren()
	if not netzteil.defekt or not last or state != S.RUNNING:
		return
	_psu_last += delta
	if _psu_last < Netzteil.LAST_BIS_AUS:
		return
	last = false
	Game.msg("Schlagartig aus – kein Signalton, keine Meldung. Die CPU hatte erst %d °C." % roundi(cpu_temp))
	netzteil_aus = true
	netzteil_abschaltung.emit()
	_off(false)
	netzteil_aus = false


## +12 V laut Mainboard-Sensor (ungenau, zeigt aber die Tendenz).
func _zwoelf_volt() -> float:
	if netzteil.defekt:
		return 11.25 if last else 11.62
	return 12.0 if last else 12.05


## Anzeige für den Hardware-Monitor im OS.
func temp_text() -> String:
	var u := cpu_luefter.drehzahl_cpu_fan(cpu_temp)
	return "CPU %d °C · CPU_FAN %d U/min · +12 V %.2f V · Last %s · Takt %s" % [roundi(cpu_temp), u, _zwoelf_volt(), ("100 %% (Belastungstest %s)" % Fall1.mmss(last_zeit)) if last else "2 %",
		"5,6 GHz bei 1,40 V (manuell)" if cmos.cpu_oc else "bis 5,1 GHz (Auto)"]


## Debug-LED des Mainboards setzen ("CPU", "DRAM", "VGA", "BOOT").
func debug_led(name: String, an: bool) -> void:
	if _debug_leds.has(name):
		Build.set_led(_debug_leds[name], an, Color(1.0, 0.25, 0.15))


## Fehler einbauen: EPS-Stecker nur aufgesteckt (Fall-Vorbereitung, ohne Zeit/Meldung).
func set_eps(sitzt: bool) -> void:
	eps_sitzt = sitzt
	if sitzt and verkabelung:
		verkabelung.eps_ab = false
	if _eps_mesh:
		_eps_mesh.position.x = 0.0 if sitzt else 0.004
		_eps_mesh.rotation_degrees.y = 0.0 if sitzt else 8.0


func eps_einrasten() -> void:
	if not side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return
	eingriff.emit("eps")
	if eps_sitzt:
		Game.msg("Der EPS-Stecker sitzt bereits fest.")
		return
	set_eps(true)
	Game.add_time(15)
	if Game.fall:
		Game.fall.log_event("EPS-12-V-Stecker eingerastet")
	Game.msg("Klick – EPS-12-V-Stecker eingerastet. Die CPU bekommt jetzt Strom.")


## Fehler einbauen: RAM-Riegel nicht eingerastet (Fall-Vorbereitung).
func set_ram_lose(slot: String, lose: bool) -> void:
	if lose and not ram_lose.has(slot):
		ram_lose.append(slot)
	elif not lose:
		ram_lose.erase(slot)
	var rg: Node3D = _riegel.get(slot)
	if rg:
		rg.position.x = -GW / 2 + 0.006 + 0.021 + (0.004 if lose else 0.0)
		rg.rotation_degrees.z = 3.0 if lose else 0.0


func _ram_prompt(slot: String) -> String:
	if ram_lose.has(slot):
		return "RAM-Riegel (DIMM %s) – [E] eindrücken, bis beide Halteklammern einrasten" % slot
	if ram_zustand[slot] == "ab":
		var t := "DIMM %s (leer) –" % slot
		if Game.fall and Game.fall.werkzeug.has("DDR5-RAM 16 GB") and not _ram_neu_benutzt:
			t += " [E] neuen DDR5-Riegel einsetzen"
		if not ram_ablage.is_empty():
			t += " [R] ausgebauten Riegel wieder einsetzen"
		return t if "[" in t else "DIMM %s (leer)" % slot
	return "RAM-Riegel (DIMM %s%s) – sitzt fest · [R] ausbauen" % [slot, ", neu" if ram_zustand[slot] == "neu" else ""]


func _ram_e(slot: String) -> void:
	if montage and montage.ram_e(slot):
		return
	if ram_lose.has(slot) or ram_zustand[slot] != "ab":
		ram_einrasten(slot)
		return
	if not side_open:
		return
	if not (Game.fall and Game.fall.werkzeug.has("DDR5-RAM 16 GB")) or _ram_neu_benutzt:
		Game.msg("Kein neuer Riegel zur Hand – Schublade „Ersatzteile“ (DDR5-RAM 16 GB).")
		return
	eingriff.emit("ram")
	_ram_neu_benutzt = true
	_ram_setzen(slot, "neu")
	if Game.fall:
		Game.fall.log_event("Neuer DDR5-Riegel 16 GB in %s eingesetzt" % slot)
	Game.msg("Neuer Riegel in %s – Kerbe ausgerichtet, gerade eingedrückt, beide Halteklammern klicken." % slot)


func _ram_r(slot: String) -> void:
	if not side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return
	if ram_lose.has(slot):
		return
	eingriff.emit("ram")
	if ram_zustand[slot] == "ab":
		if ram_ablage.is_empty():
			return
		_ram_setzen(slot, ram_ablage.pop_back())
		if Game.fall:
			Game.fall.log_event("Ausgebauten Riegel wieder in %s eingesetzt" % slot)
		Game.msg("Ausgebauten Riegel in %s eingesetzt, Halteklammern zu." % slot)
		return
	ram_ablage.append("defekt" if ram_zustand[slot] == "defekt" else "ok")
	_ram_setzen(slot, "ab")
	if Game.fall:
		Game.fall.log_event("RAM-Riegel aus %s ausgebaut" % slot)
	Game.msg("Halteklammern geöffnet, Riegel aus %s gezogen und auf die ESD-Matte gelegt." % slot)


func _ram_setzen(slot: String, z: String) -> void:
	ram_zustand[slot] = z
	Game.add_time(20)
	var rg: Node3D = _riegel.get(slot)
	if rg:
		for c in rg.get_children():
			if c is GeometryInstance3D:
				c.visible = z != "ab"


func ram_slots_belegt() -> Array:
	return ["A2", "B2"].filter(func(sl): return ram_zustand[sl] != "ab")


func ram_defekt_eingebaut() -> bool:
	return ram_zustand.values().has("defekt")


func ram_einrasten(slot: String) -> void:
	if not side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return
	eingriff.emit("ram")
	if not ram_lose.has(slot):
		Game.msg("Der Riegel in %s sitzt fest, beide Halteklammern sind zu." % slot)
		return
	set_ram_lose(slot, false)
	Game.add_time(15)
	if Game.fall:
		Game.fall.log_event("RAM-Riegel %s eingerastet" % slot)
	Game.msg("Klick, klick – der Riegel in %s ist eingerastet, beide Halteklammern sind zu." % slot)


## Lüfter (Rotor dreht um die lokale Z-Achse des Rückgabeknotens).
func _luefter(parent: Node3D, pos: Vector3, r: float, b: Basis) -> Node3D:
	return PcOptik.rotor(parent, pos, b, r, 7, Color(0.16, 0.16, 0.18), 0.22 if parent != _gpu_knoten else 0.07)


func _anschluss(id: String, type: String, lbl: String, pos: Vector3, size: Vector2, color: Color, video: bool, front: bool, info_: String, kurz: String) -> Port:
	var p := Port.new()
	p.port_type = type
	p.label_text = lbl
	p.display_name = lbl
	p.device = self
	p.video = video
	p.info = info_
	p.position = pos
	if front:
		p.rotation_degrees.y = 180
	p.short_label = kurz
	add_child(p)
	p.build_face(size, color, type == "klinke")
	ports[id] = p
	return p


## Nur die Ausgänge der Grafikkarte liefern Bild; die iGPU ist bei verbauter Karte abgeschaltet.
func nic_ports() -> Array:
	return nic.ports()


func nic_fehler(p: Port) -> String:
	return nic.fehler(p)


func nic_name() -> String:
	if abgesichert in ["minimal", "cmd"]:
		return ""   # abgesicherter Modus ohne Netzwerktreiber
	return nic.adapter_name()


func nic_aktiv() -> Port:
	return nic.aktiver_port()


func liefert_bild(p: Port) -> bool:
	# Mit Grafikkarte schaltet das UEFI die iGPU ab; ohne Karte liefern die Mainboard-Ausgänge
	return p.video and p.device == self and p.get_meta("gpu", false) == (gpu_da and gpu_slot_ok)


## Bildfehler (Artefakte) am Ausgang: defekter Grafikspeicher betrifft nur die Ausgänge der Karte (2.7).
func bild_artefakte(p: Port) -> bool:
	return gpu_vram_defekt and gpu_da and gpu_slot_ok and p.get_meta("gpu", false)


func _start_post() -> void:
	abgesichert = ""
	speicher.esp_buchstabe = ""   # diskpart-Zuordnung gilt nur bis zum Neustart
	_whea_t = 0.0
	_os_laufzeit = 0.0
	if not cpu_da or sockel.pins_verbogen:
		# Ohne CPU (oder ohne Kontakt über verbogene Sockel-Pins) läuft keine Firmware: Lüfter an, Debug-LED CPU
		state = S.POST
		t = 0.0
		beeped = true
		_kein_post = true
		debug_led("CPU", true)
		Game.msg("Lüfter laufen, kein Signalton, kein Bild. Die Debug-LED CPU leuchtet – %s" % ("steckt eine CPU im Sockel?" if not cpu_da else "die CPU hat keinen sauberen Kontakt. Sockel prüfen!"))
		return
	if flashback.bios_defekt:
		# Abgebrochenes BIOS-Update: Netzteil und Lüfter laufen, die Firmware startet nicht
		state = S.POST
		t = 0.0
		beeped = true
		_kein_post = true
		debug_led("CPU", true)
		Game.msg("Lüfter und Beleuchtung laufen – aber kein Signalton, kein Bild. Die Debug-LED CPU leuchtet dauerhaft.")
		kein_post.emit()
		return
	if eps_sitzt and (not ram_lose.is_empty() or ram_slots_belegt().is_empty()):
		# Speicher nicht erkannt: POST bleibt hängen, der Mainboard-Lautsprecher meldet den Fehler
		state = S.POST
		t = 0.0
		beeped = true
		_ram_piep = true
		debug_led("DRAM", true)
		_ram_signal()
		ram_fehler.emit()
		return
	if eps_sitzt and gpu_da and not gpu_strom.sitzt:
		# Karte ohne Zusatzstrom antwortet nicht: keine Grafikausgabe, POST bleibt hängen
		state = S.POST
		t = 0.0
		beeped = true
		_vga_piep = true
		debug_led("VGA", true)
		_vga_signal()
		vga_fehler.emit()
		return
	if eps_sitzt:
		post_logo = "VALTOR" + ("\n\nCPU Fan Error!" if cpu_luefter.fan_error() else "") + cmos.post_meldung()
		super()
		# CMOS-Prüfsumme falsch: POST wartet auf [F1]
		cmos_halt = cmos.fehler
		if cmos_halt:
			Game.msg("Startbildschirm: „CMOS Checksum Bad – CMOS Date/Time Not Set – Press F1 to Run SETUP“. Der Start hält an.")
		# Lüfterfehler: eigener Signalton statt 1× kurz (siehe _process)
		_fan_piep = cpu_luefter.fan_error()
		beeped = beeped or _fan_piep
		if cpu_luefter.zustand == "defekt":
			Game.msg("Aus dem Gehäuse kommt ein lautes Rattern und Schleifen.")
		return
	# Ohne CPU-Strom bricht das Netzteil den Start ab, bevor der POST beginnt
	state = S.POST
	t = 0.0
	beeped = true
	_kurz = true
	debug_led("CPU", true)


func screen_state() -> String:
	if (bios_offen or bootmenue_offen) and state == S.POST:
		return "bios"
	if state == S.RUNNING and (von_stick or bsod or winre != null):
		return "bios"   # Werkzeug vom Stick bzw. Bluescreen: Textoberfläche
	if state == S.BOOT and not von_stick and speicher.boot_quelle() == "":
		return "bios"   # kein Startlaufwerk
	return "" if _kurz or _ram_piep or _vga_piep or _kein_post else super()


## Taste im Bildschirmmodus während des POST: [F2] (bei CMOS-Fehler auch [F1]) öffnet das UEFI-Setup,
## [Esc] verlässt es ohne Speichern; auf der Seite „Main“ wählen Pfeile/Enter, [F10] speichert.
func bios_taste(code: int) -> void:
	if state == S.RUNNING and winre != null:
		winre.taste(code)
		return
	if state == S.RUNNING and von_stick:
		if klon:
			klon.taste(code)
		elif os_setup:
			os_setup.taste(code)
		elif memtest:
			if code == KEY_ESCAPE:
				var erg := memtest.ergebnis()
				if Game.fall:
					Game.fall.log_event("MemTest86+ beendet (%s): %d Durchläufe, %d Fehler" % [erg["bestueckung"], erg["passes"], erg["fehler"]])
				memtest_beendet.emit(erg)
				stick_beenden(true)
		else:
			match code:
				KEY_UP:
					stick_auswahl = (stick_auswahl + 2) % 3
				KEY_DOWN:
					stick_auswahl = (stick_auswahl + 1) % 3
				KEY_ENTER, KEY_KP_ENTER:
					Game.add_time(Peripherie.boot_zeit(40))
					if stick_auswahl == 0:
						memtest = MemTest.new(self)
					elif stick_auswahl == 2:
						os_setup = OsSetup.new(self)
					else:
						klon = Clonezilla.new(self)
						klon.starten()
		return
	if bootmenue_offen:
		_bootmenue_taste(code)
		return
	if code == KEY_F12 and state == S.POST and not bios_offen and not cmos_halt and not _kurz and not _ram_piep and not _vga_piep and not _kein_post:
		bootmenue_offen = true
		boot_auswahl = 0
		Game.add_time(3)
		if Game.fall:
			Game.fall.log_event("Bootmenü geöffnet (F12)")
		return
	if (code == KEY_F2 or (code == KEY_F1 and cmos_halt)) and state == S.POST and not bios_offen and not _kurz and not _ram_piep and not _vga_piep and not _kein_post:
		bios_offen = true
		if bios_seite == "main":
			cmos.setup_oeffnen()
		Game.add_time(5)
		if Game.fall:
			Game.fall.log_event("UEFI-Setup geöffnet (%s)" % ("F1" if code == KEY_F1 else "F2"))
		bios_geoeffnet.emit()
	elif code == KEY_ESCAPE and bios_offen:
		_bios_verlassen()
		Game.add_time(5)
		if Game.fall:
			Game.fall.log_event("UEFI-Setup ohne Speichern verlassen")
	elif bios_offen and bios_seite == "main":
		if cmos.setup_taste(code):
			_bios_verlassen()
			Game.msg("Einstellungen gespeichert, Neustart des POST.")


func _bootmenue_taste(code: int) -> void:
	var o := _boot_optionen()
	match code:
		KEY_UP:
			if not o.is_empty():
				boot_auswahl = (boot_auswahl + o.size() - 1) % o.size()
		KEY_DOWN:
			if not o.is_empty():
				boot_auswahl = (boot_auswahl + 1) % o.size()
		KEY_ESCAPE:
			bootmenue_offen = false
			t = POST_TIME - 1.0
		KEY_ENTER, KEY_KP_ENTER:
			if o.is_empty():
				return
			bootmenue_offen = false
			von_stick = o[boot_auswahl][1] == "stick"
			t = POST_TIME - 1.0
			Game.add_time(2)
			if Game.fall:
				Game.fall.log_event("Start von: %s" % o[boot_auswahl][0])


func _bios_verlassen() -> void:
	bios_offen = false
	cmos_halt = false
	t = POST_TIME - 1.0


func bios_text() -> String:
	if state == S.RUNNING and bsod:
		return ":(\nIhr Gerät ist auf ein Problem gestoßen und muss neu gestartet werden.\nWir sammeln nur einige Fehlerinformationen, dann starten wir neu.\n\nStoppcode: %s" % bsod_code \
			+ ("\nFehlerursache: %s" % BSOD_DATEIEN[bsod_code] if BSOD_DATEIEN.has(bsod_code) else "")
	if state == S.RUNNING and winre != null:
		return winre.text()
	if state == S.RUNNING and von_stick:
		if klon:
			return klon.text()
		if memtest:
			return memtest.text()
		if os_setup:
			return os_setup.text()
		var s := "Boot-Stick – Werkzeug wählen:\n\n"
		var w := ["MemTest86+  (Arbeitsspeicher testen)", "Clonezilla live  (Datenträger klonen)", "Fenster OS Setup  (Betriebssystem installieren)"]
		for i in w.size():
			s += "%s %s\n" % [" >" if i == stick_auswahl else "  ", w[i]]
		return s
	if bootmenue_offen:
		return _bootmenue_text()
	if state == S.BOOT and speicher.boot_quelle() == "":
		return "Reboot and Select proper Boot device\nor Insert Boot Media in selected Boot device and press a key\n\n(Kein Startlaufwerk gefunden)"
	return cmos.bios_text() if bios_seite == "main" else speicher.bios_text()


## Tastatureingaben gehen gerade an Firmware oder Clonezilla (Bildschirmmodus leitet Pfeile/Enter/F10 weiter).
func tasten_fangen() -> bool:
	return (bios_offen or bootmenue_offen) and state == S.POST or (state == S.RUNNING and (von_stick or winre != null))


## Tastenzeilen für den Bildschirmmodus, solange die Firmware angezeigt wird.
func firmware_hinweis() -> String:
	if state == S.RUNNING and bsod:
		return ""
	if state == S.RUNNING and winre != null:
		return winre.hinweis()
	if state == S.RUNNING and von_stick and memtest:
		return "\n[Esc] MemTest86+ beenden (Neustart)"
	if state == S.RUNNING and von_stick:
		return "\n[Hoch] vorige Zeile\n[Ab] nächste Zeile\n[Enter] auswählen"
	if bootmenue_offen:
		return "\n[Hoch] vorige Zeile\n[Ab] nächste Zeile\n[Enter] starten\n[Esc] abbrechen"
	if bios_offen:
		var t := ""
		if bios_seite == "main":
			t += "\n[Hoch] vorige Zeile\n[Ab] nächste Zeile\n[Enter] ändern\n[F9] Standardwerte laden\n[F10] speichern und beenden"
		return t + "\n[Esc] UEFI-Setup verlassen"
	if cmos_halt:
		return "\n[F1] UEFI-Setup öffnen"
	return "\n[F2] UEFI-Setup öffnen\n[F12] Bootmenü"


func _boot_optionen() -> Array:
	var o: Array = []
	var q := speicher.boot_quelle()
	if q != "":
		o.append(["Fenster Boot Manager (%s)" % {"nvme": "NVMe-SSD", "hdd": "SATA1: HDD 500 GB", "ssd": "SATA2: SSD 500 GB"}[q], "platte"])
	if boot_stick and (front_usb.front_aktiv() or not front_usb.ist_front(boot_stick)):
		o.append(["UEFI: USB-Stick (%s)" % boot_stick.label_text, "stick"])
	return o


func _bootmenue_text() -> String:
	var s := "%s Bootmenü\n\nStartgerät wählen:\n" % post_logo.split("\n")[0]
	var o := _boot_optionen()
	if o.is_empty():
		s += "   (kein startfähiges Gerät)\n"
	for i in o.size():
		s += "%s %s\n" % [" >" if i == boot_auswahl else "  ", o[i][0]]
	return s


## Freie USB-A-Buchse: Boot-Stick aus der Schublade einstecken.
func port_frei_prompt(p: Port) -> String:
	var fb := flashback.port_prompt(p)
	if fb != "":
		return fb
	if Game.fall and Game.fall.has_method("usb_prompt"):
		var fu: String = Game.fall.usb_prompt(p)
		if fu != "":
			return fu
	if p == boot_stick:
		return "Boot-Stick in %s – [E] abziehen" % p.label_text
	if p.port_type == "usb_a" and boot_stick == null and Game.fall and Game.fall.werkzeug.has("Boot-Stick"):
		return "%s (frei) – [E] Boot-Stick einstecken" % p.label_text
	return ""


func port_frei_aktion(p: Port) -> bool:
	if flashback.port_aktion(p):
		return true
	if Game.fall and Game.fall.has_method("usb_aktion") and Game.fall.usb_aktion(p):
		return true
	if p == boot_stick:
		stick_abziehen()
		return true
	if port_frei_prompt(p) == "":
		return false
	boot_stick = p
	_stick_knoten = Clickable.new()
	_stick_knoten.display_name = "Boot-Stick"
	p.add_child(_stick_knoten)
	Build.box(_stick_knoten, Vector3(0.017, 0.007, 0.05), Vector3(0, 0, 0.022), Color(0.9, 0.5, 0.1))
	Build.box(_stick_knoten, Vector3(0.012, 0.0045, 0.008), Vector3(0, 0, -0.002), Color(0.75, 0.76, 0.78))
	Build.collider(_stick_knoten, Vector3(0.022, 0.012, 0.05), Vector3(0, 0, 0.022))
	(_stick_knoten as Clickable).prompt_cb = func(_pl): return "Boot-Stick in %s – [E] abziehen" % p.label_text
	(_stick_knoten as Clickable).on_interact = func(_pl): stick_abziehen()
	Game.add_time(3)
	if Game.fall:
		Game.fall.log_event("Boot-Stick eingesteckt: %s" % p.label_text)
	Game.msg("Boot-Stick eingesteckt. Beim Start [F12] = Bootmenü.")
	return true


func stick_abziehen() -> void:
	if boot_stick == null:
		return
	if von_stick and state != S.OFF:
		Game.msg("Clonezilla läuft vom Stick – erst beenden (poweroff).")
		return
	_stick_knoten.queue_free()
	_stick_knoten = null
	boot_stick = null
	Game.add_time(3)
	Game.msg("Boot-Stick abgezogen.")


## Clonezilla am Ende: poweroff bzw. reboot.
func clonezilla_beenden(neustart: bool) -> void:
	stick_beenden(neustart)


## Werkzeug vom Stick beenden: poweroff bzw. reboot.
func stick_beenden(neustart: bool) -> void:
	von_stick = false
	klon = null
	memtest = null
	os_setup = null
	stick_menue = false
	_off(true)
	Game.msg("Werkzeug beendet – %s." % ("Neustart" if neustart else "PC aus"))
	if neustart and has_power():
		_start_post()


## Start-Menü-Eintrag „Laufwerksdiagnose (smartctl)“ (nur mit System-HDD).
func smart_verfuegbar() -> bool:
	return speicher.system_hdd and speicher.boot_quelle() == "hdd"


func smart_anzeigen() -> void:
	smart_offen = true
	speicher.smart_gelesen += 1
	Game.add_time(Peripherie.eingabe_zeit(20))
	var w: Dictionary = speicher.smart_werte()
	if Game.fall:
		Game.fall.log_event("SMART gelesen: ID 5 = %d, ID 197 = %d, ID 198 = %d (overall PASSED)" % [w["5"], w["197"], w["198"]])
	smart_ausgelesen.emit()


## Zusatzzeilen am Desktop: Laufwerke, Arbeitsspeicher, Uhr.
func laufwerke_text() -> String:
	if smart_offen:
		return speicher.smart_text()
	return speicher.laufwerke_text() + "\nRAM: %s\nUhr: %s" % [cmos.ram_text(), cmos.uhr_text()]


func _vga_signal() -> void:
	var c := BeepCodes.get_code(BIOS, "no_vga")
	Game.msg("BIOS-Signalton: %s – Debug-LED VGA leuchtet." % c["text"])
	beep(c["muster"])


func _vga_aus(meldung: String) -> void:
	_vga_piep = false
	state = S.OFF
	t = 0.0
	debug_led("VGA", false)
	if meldung != "":
		Game.msg(meldung)


func _ram_signal() -> void:
	var c := BeepCodes.get_code(BIOS, "no_ram")
	Game.msg("BIOS-Signalton: %s – Debug-LED DRAM leuchtet." % c["text"])
	beep(c["muster"])


## Ohne laufendes Betriebssystem geht beim Ausschalten nichts verloren: kein „hartes“ Ausschalten.
func _ram_aus(meldung: String) -> void:
	_ram_piep = false
	state = S.OFF
	t = 0.0
	debug_led("DRAM", false)
	if meldung != "":
		Game.msg(meldung)


func _kein_post_aus(meldung: String) -> void:
	_kein_post = false
	state = S.OFF
	t = 0.0
	debug_led("CPU", false)
	if meldung != "":
		Game.msg(meldung)


## Netzkabel steckt, Schalter auf I (unabhängig vom Zustand des Netzteils).
func super_strom() -> bool:
	return super.has_power()


## Durchgebranntes Netzteil liefert auch keinen Standby-Strom mehr.
func has_power() -> bool:
	return super() and netzteil.drin and not netzteil.durchgebrannt


func press_power() -> void:
	if state == S.OFF and has_power() and netzteil.kurzschluss:
		_press_anim()
		Game.add_time(2)
		netzteil.abrauchen()
		return
	if state == S.OFF and not netzteil.drin:
		_press_anim()
		Game.add_time(2)
		Game.msg("Power-Taste gedrückt – keine Reaktion. Im Gehäuse steckt kein Netzteil.")
		return
	if state == S.OFF and netzteil.durchgebrannt and super_strom():
		_press_anim()
		Game.add_time(2)
		Game.msg("Power-Taste gedrückt – keine Reaktion. Es riecht verbrannt: Das Netzteil ist hin.")
		return
	if power_taster and power_taster.blockiert() and state == S.OFF:
		_press_anim()
		Game.add_time(2)
		Game.msg("Power-Taste gedrückt – keine Reaktion: kein Lüfter, keine LED, kein Ton.%s" % (" Auf dem Mainboard leuchtet die grüne Standby-LED." if side_open and has_power() else ""))
		if Game.fall and Game.fall.has_method("power_ohne_reaktion"):
			Game.fall.power_ohne_reaktion()
		return
	if state == S.OFF and mainboard and mainboard.power_taste():
		_press_anim()
		Game.add_time(2)
		return
	if montage and not montage.frontpanel and state == S.OFF:
		_press_anim()
		Game.add_time(2)
		Game.msg("Power-Taste gedrückt – keine Reaktion. Das Gehäusekabel steckt nicht am Frontpanel-Header (F_PANEL).")
		return
	if state == S.OFF and has_power() and not netzteil.versorgt_board():
		_press_anim()
		Game.add_time(2)
		Game.msg("Power-Taste gedrückt – keine Reaktion. Der ATX-24-Pin steckt nicht am Mainboard.")
		return
	if _kein_post:
		_press_anim()
		Game.add_time(2)
		Game.msg("Kurzer Druck – keine Reaktion. Ohne laufende Firmware schaltet nur 4 s Halten das Gerät aus.")
		return
	if _vga_piep:
		_press_anim()
		Game.add_time(2)
		Game.msg("Kurzer Druck – keine Reaktion, der POST hängt. Ohne Betriebssystem schaltet nur 4 s Halten das Gerät aus.")
		return
	if _ram_piep:
		_press_anim()
		Game.add_time(2)
		Game.msg("Kurzer Druck – es piept weiter. Ohne Betriebssystem schaltet nur 4 s Halten das Gerät aus.")
		return
	super()


func force_off() -> void:
	if _kein_post:
		_press_anim(true)
		_kein_post_aus("Power-Taste 4 s gehalten – Gerät aus.")
		return
	if _vga_piep:
		_press_anim(true)
		_vga_aus("Power-Taste 4 s gehalten – Gerät aus. Es lief noch kein Betriebssystem, also geht nichts verloren.")
		return
	if _ram_piep:
		_press_anim(true)
		_ram_aus("Power-Taste 4 s gehalten – Gerät aus. Es lief noch kein Betriebssystem, also geht nichts verloren.")
		return
	if state == S.RUNNING and winre != null and winre.seite == "bootfehler":
		# Startfehler des Boot Managers (3.6): Fenster OS lief nie, Ausschalten kostet nichts
		_press_anim(true)
		Game.msg("Power-Taste 4 s gehalten – Gerät aus. Fenster OS war nicht gestartet, also geht nichts verloren.")
		_off(true)
		return
	super()


func _process(real_delta: float) -> void:
	_boot_pruefen(real_delta * Game.speed)
	if adware != null and Game.hud and Game.hud.bildschirm:
		adware.zeit(real_delta * Game.speed, Game.hud.bildschirm.os)
	gpu_strom.led_aktualisieren()
	if _kurz and state == S.POST:
		if t > 0.8:
			_kurz = false
			state = S.OFF
			t = 0.0
			debug_led("CPU", false)
			Game.msg("Lüfter laufen kurz an – nach knapp einer Sekunde ist das Gerät wieder aus. Kein Signalton, kein Bild.")
			kurz_an.emit()
	elif _kein_post:
		if not has_power():
			_kein_post_aus("Strom getrennt – Lüfter stehen.")
		else:
			t = 0.0   # ohne Firmware kommt der POST nie weiter
	elif _ram_piep:
		if not has_power():
			_ram_aus("Strom getrennt – das Piepen hört auf.")
		elif t > 3.0:
			# Der Speicherfehler wird wiederholt gemeldet; t bleibt unter POST_TIME, der POST kommt nie weiter
			t = 0.0
			beep(BeepCodes.get_code(BIOS, "no_ram")["muster"])
	elif _vga_piep:
		if not has_power():
			_vga_aus("Strom getrennt – das Piepen hört auf.")
		else:
			t = 0.0   # der POST bleibt beim Grafiktest stehen
	elif _kurz and state == S.OFF:
		_kurz = false
		debug_led("CPU", false)
	elif bios_offen:
		if state != S.POST:
			bios_offen = false
		else:
			t = minf(t, 2.0)   # im UEFI-Setup läuft der POST nicht weiter
	elif cmos_halt:
		if state != S.POST:
			cmos_halt = false
		else:
			t = minf(t, 2.0)   # „Press F1 to Run SETUP“: wartet auf Eingabe
	elif _fan_piep and state == S.POST and t > 1.0:
		# CPU_FAN unter dem Low Limit: Signalton 1× lang, 4× kurz statt 1× kurz, Start läuft weiter
		_fan_piep = false
		var c := BeepCodes.get_code(BIOS, "hw_fail")
		Game.msg("BIOS-Signalton: %s. Bildschirm: „CPU Fan Error!“" % c["text"])
		beep(c["muster"])
		luefter_fehler.emit()
	super(real_delta)
	cmos.strom_pruefen(has_power())
	_temperatur(real_delta * Game.speed)
	_netzteil_pruefen(real_delta * Game.speed)
	var on := state != S.OFF
	# Lüfter drehen mit der Temperatur hoch (zusätzlich zur Grunddrehzahl aus OfficePC)
	cpu_luefter.drehen(real_delta, on, cpu_temp)
	if on:
		var mehr := clampf((cpu_temp - 45.0) / 30.0, 0.0, 1.0) * 50.0
		for f in fans:
			f.rotate_object_local(Vector3.BACK, real_delta * mehr)
	_rgb_t += real_delta
	var c := Color.from_hsv(fmod(_rgb_t * 0.08, 1.0), 0.85, 1.0)
	_rgb_mat.albedo_color = c if on else Color(0.2, 0.2, 0.22)
	_rgb_mat.emission_enabled = on
	_rgb_mat.emission = c
	_rgb_mat.emission_energy_multiplier = 2.0


## Übertaktete CPU unter Volllast (Auftrag 3.5): Rechenfehler im Kern, Machine Check, Bluescreen 0x124.
func _whea(delta: float) -> void:
	_whea_t += delta
	if _whea_t < 90.0:
		return
	_whea_t = 0.0
	systemereignis.emit("Fehler", "WHEA-Logger", 18, "Ein schwerwiegender Hardwarefehler ist aufgetreten. Komponente: Prozessorkern. Fehlerquelle: Machine Check Exception. Prozessor-APIC-ID: 6.")
	bsod = true
	bsod_code = "WHEA_UNCORRECTABLE_ERROR"
	_bsod_t = 0.0
	last = false
	Game.msg("Bluescreen unter Last! Stoppcode: WHEA_UNCORRECTABLE_ERROR. Das Gerät startet gleich neu.")
	if Game.fall:
		Game.fall.log_event("Bluescreen unter Last: Stoppcode WHEA_UNCORRECTABLE_ERROR (0x00000124)")
	absturz.emit()


## Fehlerhaftes Netzwerktreiber-Update (Auftrag 3.4): Bluescreen 0xD1 kurz nach dem Laden des Treibers.
func _netz_absturz() -> void:
	bsod = true
	bsod_code = "DRIVER_IRQL_NOT_LESS_OR_EQUAL"
	_bsod_t = 0.0
	last = false
	smart_offen = false
	fehlstarts += 1
	Game.msg("Bluescreen! Stoppcode: DRIVER_IRQL_NOT_LESS_OR_EQUAL, Fehlerursache %s. Das Gerät startet gleich neu." % NetzTreiber.DATEI)
	if Game.fall:
		Game.fall.log_event("Bluescreen: Stoppcode DRIVER_IRQL_NOT_LESS_OR_EQUAL (0x000000D1), %s" % NetzTreiber.DATEI)
	absturz.emit()


# ---------------------------------------------------------------- Wiederherstellungsumgebung

## Starteinstellungen: modus "" = normal weiterstarten, sonst abgesicherter Modus.
func winre_starten(modus: String) -> void:
	winre = null
	abgesichert = modus
	state = S.BOOT
	t = 0.0
	Game.add_time(5)
	if modus != "":
		Game.msg("Fenster OS startet im abgesicherten Modus%s." % {"minimal": "", "netzwerk": " mit Netzwerktreibern", "cmd": " mit Eingabeaufforderung"}[modus])
		if Game.fall:
			Game.fall.log_event("Abgesicherter Modus gestartet (%s)" % {"minimal": "ohne Netzwerktreiber", "netzwerk": "mit Netzwerktreibern", "cmd": "mit Eingabeaufforderung"}[modus])
		abgesichert_gestartet.emit(modus)


func winre_neustart() -> void:
	_winre_verlassen()
	Game.add_time(10)
	_start_post()


func winre_aus() -> void:
	_winre_verlassen()
	_off(true)


func winre_startauswahl() -> void:
	_winre_verlassen()
	_startauswahl = true
	Game.add_time(10)
	_start_post()


func winre_uefi() -> void:
	_winre_verlassen()
	_uefi_beim_start = true
	Game.add_time(10)
	_start_post()


## Wiederherstellung schließen; kam sie vom Setup-Stick, ist auch der Stick-Start vorbei.
func _winre_verlassen() -> void:
	winre = null
	von_stick = false
	os_setup = null
	stick_menue = false


## Monitor zeigt die Textseite linksbündig (Eingabeaufforderung der Wiederherstellung).
func bios_linksbuendig() -> bool:
	return state == S.RUNNING and winre != null and winre.seite == "cmd" and not bsod


## „Computerreparaturoptionen“ im Fenster-OS-Setup vom Stick (Auftrag 3.6).
func setup_reparatur() -> void:
	os_setup = null
	Game.add_time(20)
	winre = Wiederherstellung.neu(self, "optionen")


## Eingabeaufforderung der Wiederherstellung: Zeichen gehen an die Firmware-Konsole.
func texteingabe() -> bool:
	return state == S.RUNNING and winre != null and winre.seite == "cmd"


func bios_zeichen(c: String) -> void:
	if texteingabe():
		winre.zeichen(c)


## Volllast mit instabilem Grafiktreiber (Auftrag 3.2): erst Treiber-Reset (TDR), dann Bluescreen 0x116.
func _grafik_last(delta: float) -> void:
	match gpu_treiber.last(delta):
		"tdr":
			Game.msg("Das Bild wird kurz schwarz und kommt nach zwei Sekunden wieder. Der Belastungstest läuft weiter.")
			systemereignis.emit("Warnung", "Display", 4101, "Der Anzeigetreiber nlkmd reagiert nicht mehr und wurde erfolgreich wiederhergestellt.")
			if Game.fall:
				Game.fall.log_event("Bild kurz schwarz: Grafiktreiber zurückgesetzt (TDR)")
		"bsod":
			bsod = true
			bsod_code = "VIDEO_TDR_FAILURE"
			_bsod_t = 0.0
			last = false
			Game.msg("Bluescreen! Stoppcode: VIDEO_TDR_FAILURE, Fehlerursache %s. Das Gerät startet gleich neu." % Grafiktreiber.DATEI)
			if Game.fall:
				Game.fall.log_event("Bluescreen unter Last: Stoppcode VIDEO_TDR_FAILURE (0x00000116), %s" % Grafiktreiber.DATEI)
			absturz.emit()


## Startphase (Auftrag 2.1): Clonezilla vom Stick, Start von der alternden HDD (langsam, klackt), kein Startlaufwerk.
func _boot_pruefen(delta: float) -> void:
	if state == S.OFF:
		_aus_zuruecksetzen()
		return
	if state != S.RUNNING:
		smart_offen = false
	_boot_pruefen_an(delta)


## Ausgeschaltet: Stick-Werkzeuge, Bluescreen und Wiederherstellung sind vorbei. Läuft auch direkt
## in _off(), damit ein sofortiges Wiedereinschalten keinen alten Zustand übernimmt.
func _aus_zuruecksetzen() -> void:
	von_stick = false
	klon = null
	memtest = null
	os_setup = null
	stick_menue = false
	bsod = false
	_absturz_t = 0.0
	bootmenue_offen = false
	smart_offen = false
	_klack = false
	winre = null
	abgesichert = ""
	_startauswahl = false
	_uefi_beim_start = false


func _off(clean: bool) -> void:
	super(clean)
	_aus_zuruecksetzen()


func _boot_pruefen_an(delta: float) -> void:
	if _uefi_beim_start and state == S.POST and t > 1.5 and not bios_offen:
		_uefi_beim_start = false
		bios_taste(KEY_F2)
	if state == S.RUNNING and not bsod and winre == null and not von_stick:
		_os_laufzeit += delta
		if _os_laufzeit > 90.0:
			fehlstarts = 0
	if (bios_offen or bootmenue_offen) and state == S.POST:
		t = minf(t, 2.0)
	if state == S.BOOT and von_stick:
		state = S.RUNNING
		t = 0.0
		stick_menue = true
		stick_auswahl = 0
	elif state == S.RUNNING and von_stick:
		if klon:
			klon.zeit(delta)
		elif memtest:
			memtest.zeit(delta)
		elif os_setup:
			os_setup.zeit(delta)
	elif state == S.RUNNING and winre != null:
		pass
	elif state == S.RUNNING and bsod:
		_bsod_t += delta
		if _bsod_t > 12.0:
			# Automatischer Neustart nach dem Bluescreen (kein ordnungsgemäßes Herunterfahren)
			bsod = false
			_absturz_t = 0.0
			_start_post()
	elif state == S.RUNNING and netz_treiber != null and abgesichert in ["", "netzwerk"] and netz_treiber.laufzeit(delta):
		_netz_absturz()
	elif state == S.RUNNING and last and cmos.cpu_oc:
		_whea(delta)
	elif state == S.RUNNING and last and gpu_treiber != null and gpu_treiber.instabil():
		_grafik_last(delta)
	elif state == S.RUNNING and (ram_defekt_eingebaut() or cmos.ram_oc):
		_absturz_t += delta * (4.0 if last else 1.0)
		if _absturz_t > 150.0:
			bsod = true
			bsod_code = "MEMORY_MANAGEMENT"
			if cmos.ram_oc and not ram_defekt_eingebaut():
				bsod_code = OC_STOPPCODES[_oc_abstuerze % OC_STOPPCODES.size()]
				_oc_abstuerze += 1
			_bsod_t = 0.0
			last = false
			smart_offen = false
			Game.msg("Bluescreen! Stoppcode: %s. Das Gerät startet gleich neu." % bsod_code)
			if Game.fall:
				Game.fall.log_event("Bluescreen: Stoppcode %s (%s)" % [bsod_code, FensterOS.STOPPCODES.get(bsod_code, "")])
			absturz.emit()
	elif state == S.BOOT and speicher.bcd_defekt and not von_stick and t > BOOT_TIME * 0.2 and speicher.boot_quelle() != "":
		# Fenster Boot Manager findet keine gültige Startkonfiguration
		state = S.RUNNING
		t = 0.0
		winre = Wiederherstellung.neu(self, "bootfehler")
	elif state == S.BOOT and (_startauswahl or fehlstarts >= 2) and t > BOOT_TIME * 0.3 and speicher.boot_quelle() != "":
		state = S.RUNNING
		t = 0.0
		winre = Wiederherstellung.neu(self, "auswahl" if _startauswahl else "auto")
		if not _startauswahl:
			Game.msg("„Automatische Reparatur wird vorbereitet“ – nach zwei Fehlstarts startet die Wiederherstellungsumgebung.")
			fehlstarts = 0
		_startauswahl = false
	elif state == S.BOOT:
		var q := speicher.boot_quelle()
		if q != "" and cmos.sata_modus != speicher.os_sata_modus and t > BOOT_TIME * 0.4:
			# Controller-Modus passt nicht zum installierten Speichertreiber: Startlaufwerk nicht erreichbar
			state = S.RUNNING
			t = 0.0
			bsod = true
			bsod_code = "INACCESSIBLE_BOOT_DEVICE"
			_bsod_t = 0.0
			Game.msg("Bluescreen beim Start! Stoppcode: INACCESSIBLE_BOOT_DEVICE. Das Gerät startet gleich neu.")
			if Game.fall:
				Game.fall.log_event("Bluescreen beim Start: Stoppcode INACCESSIBLE_BOOT_DEVICE (0x0000007B)")
			absturz.emit()
		elif q == "":
			t = 0.0   # „Reboot and Select proper Boot device“
		elif q == "hdd" and speicher.smart_defekt:
			t -= delta * 0.6   # Start dauert mehr als doppelt so lange
			if not _klack:
				_klack = true
				Game.msg("Der Start zieht sich. Aus dem Gehäuse: leises Klacken in unregelmäßigen Abständen.")


## Um 90° drehen, damit die Glasseite zum Spieler zeigt (bzw. weiter zur Rückseite).
func drehen_90() -> void:
	drehen(PI / 2)


func masse() -> Vector3:
	return Vector3(GW, GH, GD)


## Glasseite abnehmen: Innenleben bleibt sichtbar (es ist ohnehin durch das Glas zu sehen).
func toggle_side() -> void:
	side_open = not side_open
	# Abgenommene Glasscheibe lehnt hinter dem PC an der Wand und gibt den Blick ins Gehäuse frei
	_seite_platzieren()
	_deckel.disabled = side_open
	Game.add_time(40)
	EsdLadung.entladen()   # Rändelschrauben und blanker Gehäuserahmen: Ladung fließt gefahrlos ab
	if side_open:
		Game.fall.on_case_opened()
	else:
		netzteil.blende_zu()
		Game.msg("Glas-Seitenteil wieder eingesetzt, Rändelschrauben angezogen.")


## Abgenommene Glasscheibe lehnt hinter dem PC an der Wand und gibt den Blick ins Gehäuse frei.
## Ausgerichtet an der Werkbank, egal wie der PC gedreht ist: stehend links dahinter, liegend direkt dahinter.
func _seite_platzieren() -> void:
	if not side_open:
		_seite.position = Vector3(GW / 2 + 0.002, GH / 2, 0)
		_seite.rotation = Vector3.ZERO
		return
	var b := Basis(Vector3.UP, Game.bench.global_rotation.y if Game.bench else rotation.y)
	var fuss := _auflage if liegt else global_position
	var versatz := Vector3(0, GH / 2, maxf(GH, GD) / 2 + 0.05) if liegt else Vector3(GW / 2 + 0.17, GH / 2, 0.21)
	_seite.global_transform = Transform3D(b * Basis(Vector3.UP, PI / 2), fuss + b * versatz)


func _lage_gewechselt() -> void:
	_seite_platzieren()
