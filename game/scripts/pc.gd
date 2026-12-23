class_name OfficePC
extends Node3D
## Office-Mini-Tower mit realistischer Front/Rückseite und einfacher
## Start-Simulation: Strom -> POST (Piep) -> OS-Start -> Desktop -> Herunterfahren.
## Lokal: Front zeigt nach -Z, Rückseite nach +Z, Boden bei y = 0.

signal post_started
signal os_started
signal powered_off(clean: bool)

enum S { OFF, POST, BOOT, RUNNING, SHUTDOWN }

const W := 0.18
const H := 0.38
const D := 0.40
const POST_TIME := 8.0       ## Sekunden (Echtzeit) – mit [Z] Zeitraffer überspringbar
const BOOT_TIME := 25.0
const SHUTDOWN_TIME := 10.0
const BIOS := "uefi_ami"

var state: int = S.OFF
var t := 0.0
var beeped := false
var restart_pending := false
var psu_on := true
var side_open := false
var rotating := false
## Liegt auf der Seite (Seitenteil oben), um bequem ins Gehäuse zu greifen.
var liegt := false
var _gier := 0.0
var _auflage := Vector3.ZERO
## true, solange der Spieler den PC trägt (Ports werden dann nicht angezielt).
var carried := false
## Firmware-Logo beim POST und Benutzername im OS (je Kundengerät)
var post_logo := "KRONWERK"
## Anschlussausstattung der I/O-Blende (vor dem Einfügen in den Baum setzen): "standard" = DP + HDMI der iGPU,
## "alt" = älterer Büro-PC mit VGA und DVI-D (passt nur an Werkbank 1), "usbc" = moderner PC, Bild nur über
## USB-C mit DisplayPort-Alt-Mode (passt nur an Werkbank 3).
var bauform := "standard"
var os_benutzer := "albers"
var c14: Port
var ports: Dictionary = {}
var fans: Array = []
var led_mat: StandardMaterial3D
var side_mesh: MeshInstance3D
var interior: Node3D
var psu_rocker: MeshInstance3D
var beeper: AudioStreamPlayer3D
var _btn_mesh: MeshInstance3D
var _ff_tip := false

const BLACK := Color(0.04, 0.04, 0.045)
const USB3_BLUE := Color(0.1, 0.3, 0.85)
const SILVER := Color(0.62, 0.64, 0.66)
const SHORT := {
	"dp": "DP", "hdmi": "HDMI", "usb2_1": "USB2", "usb2_2": "USB2", "usb3_1": "USB 5G", "usb3_2": "USB 5G",
	"usbc": "USB-C", "rj45": "LAN", "line_in": "IN", "line_out": "OUT", "mic": "MIC", "c14": "230V~",
	"front_usb1": "5G", "front_usb2": "5G",
}


func _ready() -> void:
	_build()


# ---------------------------------------------------------------- Aufbau

func _build() -> void:
	var col := Color(0.15, 0.16, 0.18)
	var body := Clickable.new()
	body.display_name = "Office-PC"
	add_child(body)
	Build.collider(body, Vector3(W, H, D), Vector3(0, H / 2, 0))
	# Gehäuse als Schale, damit das Innere bei offenem Seitenteil sichtbar ist
	Build.box(body, Vector3(0.003, H, D), Vector3(-W / 2 + 0.0015, H / 2, 0), col)
	Build.box(body, Vector3(W, 0.003, D), Vector3(0, H - 0.0015, 0), col)
	Build.box(body, Vector3(W, 0.003, D), Vector3(0, 0.0015, 0), col)
	Build.box(body, Vector3(W, H, 0.003), Vector3(0, H / 2, -D / 2 + 0.0015), col)
	Build.box(body, Vector3(W, H, 0.003), Vector3(0, H / 2, D / 2 - 0.0015), col)
	body.prompt_cb = func(p): return Game.fall.pc_prompt(p)
	body.on_interact = func(p): Game.fall.pc_interact(p)
	body.on_alt = func(p): Game.fall.pc_alt(p)
	body.inspect_text = "Office-Mini-Tower „Kronwerk M3“ (fiktiv)\nOffice-CPU mit integrierter Grafik (iGPU), keine Grafikkarte.\nBildausgänge: nur DisplayPort und HDMI am Mainboard.\nKeine VGA- oder DVI-Buchse vorhanden."
	for f in [Vector3(-0.07, 0.006, -0.17), Vector3(0.07, 0.006, -0.17), Vector3(-0.07, 0.006, 0.17), Vector3(0.07, 0.006, 0.17)]:
		Build.box(self, Vector3(0.025, 0.012, 0.025), f - Vector3(0, 0.006, 0), BLACK)
	_build_front()
	_build_rear()
	_build_side()
	beeper = AudioStreamPlayer3D.new()
	beeper.position = Vector3(0, 0.2, 0)
	beeper.volume_db = -6
	add_child(beeper)


func _build_front() -> void:
	var fz := -D / 2
	Build.box(self, Vector3(W - 0.006, H - 0.006, 0.006), Vector3(0, H / 2, fz - 0.003), Color(0.22, 0.23, 0.25))
	for i in 8:
		Build.box(self, Vector3(W - 0.05, 0.004, 0.002), Vector3(0, 0.05 + i * 0.016, fz - 0.0065), Color(0.08, 0.08, 0.09))
	var brand := Build.label(self, "KRONWERK  M3", Vector3(0, 0.362, fz - 0.0072), 40, Color(0.8, 0.82, 0.85), 0.0004)
	brand.rotation_degrees.y = 180
	# Power-Taste
	var btn := Clickable.new()
	btn.display_name = "Power-Taste"
	btn.supports_hold = true
	btn.position = Vector3(0.0, 0.325, fz - 0.006)
	add_child(btn)
	_btn_mesh = Build.cylinder(btn, 0.011, 0.006, Vector3.ZERO, Color(0.55, 0.57, 0.6), true)
	Build.collider(btn, Vector3(0.03, 0.03, 0.016))
	btn.prompt_cb = func(_p): return "Power-Taste – [E] drücken · [E] 4 s halten = hart ausschalten"
	btn.on_interact = func(_p): press_power()
	btn.on_hold = func(_p): force_off()
	btn.inspect_text = "Power-Taste (Front)\nKurz drücken: einschalten bzw. OS fährt ordnungsgemäß herunter.\n4 s halten: hartes Ausschalten – nur im Notfall!"
	# Betriebs-LED
	led_mat = StandardMaterial3D.new()
	led_mat.albedo_color = Color(0.1, 0.14, 0.1)
	var led := MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(0.006, 0.006, 0.003)
	led.mesh = lm
	led.material_override = led_mat
	led.position = Vector3(0.032, 0.325, fz - 0.0075)
	add_child(led)
	# Front-Anschlüsse
	_port("front_usb1", "usb_a", "USB-A 3.2 Gen 1 (Front)", Vector3(-0.035, 0.285, fz - 0.006), Vector2(0.014, 0.006), USB3_BLUE, false, true, "USB 3.2 Gen 1, 5 Gbit/s.")
	_port("front_usb2", "usb_a", "USB-A 3.2 Gen 1 (Front)", Vector3(-0.008, 0.285, fz - 0.006), Vector2(0.014, 0.006), USB3_BLUE, false, true, "USB 3.2 Gen 1, 5 Gbit/s.")
	_port("front_audio", "klinke", "Kombi-Audio 3,5 mm (Front)", Vector3(0.03, 0.285, fz - 0.006), Vector2(0.007, 0.007), BLACK, false, true, "Headset-Kombibuchse (CTIA, 4-polig).")


func _build_rear() -> void:
	var rz := D / 2
	# Netzteil (oben hinten, typisch für Office-Gehäuse)
	Build.box(self, Vector3(W - 0.01, 0.075, 0.003), Vector3(0, 0.33, rz + 0.0015), Color(0.1, 0.1, 0.11))
	Build.cylinder(self, 0.028, 0.002, Vector3(-0.045, 0.33, rz + 0.003), Color(0.2, 0.2, 0.21), true)
	c14 = _port("c14", "c13", "Netzteil – Kaltgerätebuchse C14", Vector3(0.05, 0.33, rz + 0.003), Vector2(0.028, 0.022), BLACK, false, false, "Netzeingang 230 V AC. Passende Kupplung: C13 (Kaltgerätekabel).")
	var sw := Clickable.new()
	sw.display_name = "Netzteilschalter"
	sw.position = Vector3(0.013, 0.33, rz + 0.004)
	add_child(sw)
	psu_rocker = Build.box(sw, Vector3(0.012, 0.02, 0.006), Vector3.ZERO, Color(0.05, 0.05, 0.05))
	psu_rocker.rotation_degrees.x = 12
	Build.label(sw, "I   O", Vector3(0, 0.017, 0.002), 24, Color(0.85, 0.85, 0.85), 0.00035)
	Build.collider(sw, Vector3(0.02, 0.028, 0.014))
	sw.prompt_cb = func(_p): return "Netzteilschalter: %s – [E] umschalten" % ("I (ein)" if psu_on else "O (aus)")
	sw.on_interact = func(_p): toggle_psu()
	sw.inspect_cb = func(): return "Netzteilschalter (Wippe)\nStellung: %s" % ("I = ein" if psu_on else "O = aus")
	# I/O-Blende
	Build.box(self, Vector3(0.08, 0.135, 0.002), Vector3(-0.045, 0.222, rz + 0.001), SILVER)
	Build.label(self, "I/O", Vector3(-0.045, 0.296, rz + 0.0025), 24, Color(0.85, 0.85, 0.85), 0.00035)
	var x1 := -0.065
	var x2 := -0.028
	var z := rz + 0.002
	match bauform:
		"alt":
			# Büro-PC um 2014: Bildausgänge der iGPU als VGA (D-Sub 15, analog) und DVI-D (digital), USB 2.0/3.0
			_port("vga", "vga", "VGA (D-Sub 15, Mainboard)", Vector3(-0.045, 0.278, z), Vector2(0.031, 0.011), Color(0.15, 0.25, 0.7), true, false, "VGA (D-Sub, 15-polig, blau): analoges Bildsignal der integrierten Grafik.\nPasst an ältere Monitore (Werkbank 1). Schrauben handfest anziehen.")
			_port("dvi", "dvi", "DVI-D (Mainboard)", Vector3(-0.045, 0.262, z), Vector2(0.037, 0.011), Color(0.92, 0.92, 0.9), true, false, "DVI-D (weiß, digital) der integrierten Grafik.\nKein HDMI und kein DisplayPort an diesem älteren PC.")
			_port("usb2_1", "usb_a", "USB-A 2.0", Vector3(x1, 0.244, z), Vector2(0.014, 0.006), BLACK, false, false, "USB 2.0 (480 Mbit/s), schwarz. Ideal für Maus und Tastatur.")
			_port("usb2_2", "usb_a", "USB-A 2.0", Vector3(x2, 0.244, z), Vector2(0.014, 0.006), BLACK, false, false, "USB 2.0 (480 Mbit/s), schwarz.")
			_port("usb3_1", "usb_a", "USB-A 3.0", Vector3(x1, 0.222, z), Vector2(0.014, 0.006), USB3_BLUE, false, false, "USB 3.0 (5 Gbit/s), blau.")
			_port("usb3_2", "usb_a", "USB-A 3.0", Vector3(x2, 0.222, z), Vector2(0.014, 0.006), USB3_BLUE, false, false, "USB 3.0 (5 Gbit/s), blau.")
			_port("rj45", "rj45", "Ethernet RJ45 (1 GbE)", Vector3(x2, 0.2, z), Vector2(0.016, 0.013), BLACK, false, false, "Netzwerk 1 Gbit/s. Link-/Activity-LEDs zeigen die Verbindung.")
		"usbc":
			# Moderner PC: Bild nur über USB-C mit DisplayPort-Alt-Mode (DP-Symbol), kein HDMI/DP
			_port("usbc", "usbc", "USB-C 40 Gbit/s mit DisplayPort", Vector3(x1, 0.275, z), Vector2(0.009, 0.0035), BLACK, true, false, "USB-C mit DisplayPort-Alt-Mode (DP-Symbol daneben): liefert Bild über ein USB-C-Kabel.\nPasst an Monitore mit USB-C-Eingang (Werkbank 3).")
			_port("usbc2", "usbc", "USB-C 10 Gbit/s (nur Daten)", Vector3(x2, 0.275, z), Vector2(0.009, 0.0035), BLACK, false, false, "USB-C 3.2 Gen 2, nur Daten und Laden – kein DP-Symbol, also kein Bild. Für Sticks, Festplatten, Headsets.")
			# Aufdrucke neben den Buchsen, lesbar von hinten (Rückseite zeigt nach +Z); aus dieser Sicht liegt lokal +X rechts
			Build.label(self, "DP", Vector3(x1 + 0.011, 0.275, z + 0.0005), 14, Color(0.85, 0.85, 0.85), 0.00025)
			Build.label(self, "SS10", Vector3(x2 + 0.013, 0.275, z + 0.0005), 11, Color(0.85, 0.85, 0.85), 0.00025)
			_port("usb2_1", "usb_a", "USB-A 2.0", Vector3(x1, 0.25, z), Vector2(0.014, 0.006), BLACK, false, false, "USB 2.0 (480 Mbit/s), schwarz. Ideal für Maus und Tastatur.")
			_port("usb2_2", "usb_a", "USB-A 2.0", Vector3(x2, 0.25, z), Vector2(0.014, 0.006), BLACK, false, false, "USB 2.0 (480 Mbit/s), schwarz.")
			_port("usb3_1", "usb_a", "USB-A 3.2 Gen 2", Vector3(x1, 0.225, z), Vector2(0.014, 0.006), USB3_BLUE, false, false, "USB 3.2 Gen 2 (10 Gbit/s).")
			_port("usb3_2", "usb_a", "USB-A 3.2 Gen 2", Vector3(x2, 0.225, z), Vector2(0.014, 0.006), USB3_BLUE, false, false, "USB 3.2 Gen 2 (10 Gbit/s).")
			_port("rj45", "rj45", "Ethernet RJ45 (2,5 GbE)", Vector3(x2, 0.2, z), Vector2(0.016, 0.013), BLACK, false, false, "Netzwerk 2,5 Gbit/s. Link-/Activity-LEDs zeigen die Verbindung.")
		_:
			_port("dp", "dp", "DisplayPort (Mainboard)", Vector3(x1, 0.275, z), Vector2(0.016, 0.0065), BLACK, true, false, "DisplayPort 1.4 der integrierten Grafik (iGPU).\nAktiv, weil keine Grafikkarte verbaut ist.")
			_port("hdmi", "hdmi", "HDMI (Mainboard)", Vector3(x2, 0.275, z), Vector2(0.015, 0.0055), BLACK, true, false, "HDMI 2.0 der integrierten Grafik (iGPU).")
			_port("usb2_1", "usb_a", "USB-A 2.0", Vector3(x1, 0.25, z), Vector2(0.014, 0.006), BLACK, false, false, "USB 2.0 (480 Mbit/s), schwarz. Ideal für Maus und Tastatur.")
			_port("usb2_2", "usb_a", "USB-A 2.0", Vector3(x2, 0.25, z), Vector2(0.014, 0.006), BLACK, false, false, "USB 2.0 (480 Mbit/s), schwarz.")
			_port("usb3_1", "usb_a", "USB-A 3.2 Gen 1", Vector3(x1, 0.225, z), Vector2(0.014, 0.006), USB3_BLUE, false, false, "USB 3.2 Gen 1 (5 Gbit/s), blau.")
			_port("usb3_2", "usb_a", "USB-A 3.2 Gen 1", Vector3(x2, 0.225, z), Vector2(0.014, 0.006), USB3_BLUE, false, false, "USB 3.2 Gen 1 (5 Gbit/s), blau.")
			_port("usbc", "usbc", "USB-C 3.2 Gen 2", Vector3(x1, 0.2, z), Vector2(0.009, 0.0035), BLACK, false, false, "USB-C, 10 Gbit/s – nur Daten.\nKein DisplayPort-Symbol daneben: Dieser Port liefert KEIN Bild!")
			_port("rj45", "rj45", "Ethernet RJ45 (1 GbE)", Vector3(x2, 0.2, z), Vector2(0.016, 0.013), BLACK, false, false, "Netzwerk 1 Gbit/s. Link-/Activity-LEDs zeigen die Verbindung.")
	_port("line_in", "klinke", "Audio Line-In (blau)", Vector3(-0.072, 0.172, z), Vector2(0.008, 0.008), Color(0.3, 0.5, 0.9), false, false, "Line-In, 3,5 mm (blau).")
	_port("line_out", "klinke", "Audio Line-Out (grün)", Vector3(-0.047, 0.172, z), Vector2(0.008, 0.008), Color(0.3, 0.8, 0.3), false, false, "Line-Out / Lautsprecher, 3,5 mm (grün).")
	_port("mic", "klinke", "Mikrofon (rosa)", Vector3(-0.022, 0.172, z), Vector2(0.008, 0.008), Color(0.95, 0.5, 0.7), false, false, "Mikrofon-Eingang, 3,5 mm (rosa).")
	# Gehäuselüfter (80 mm)
	Build.box(self, Vector3(0.075, 0.075, 0.004), Vector3(0.045, 0.215, rz + 0.002), Color(0.09, 0.09, 0.1))
	var hub := Node3D.new()
	hub.position = Vector3(0.045, 0.215, rz + 0.0045)
	add_child(hub)
	Build.cylinder(hub, 0.01, 0.002, Vector3.ZERO, Color(0.3, 0.3, 0.32), true)
	for i in 5:
		var piv := Node3D.new()
		piv.rotation.z = i * TAU / 5
		hub.add_child(piv)
		var blade := Build.box(piv, Vector3(0.014, 0.03, 0.001), Vector3(0, 0.02, 0), Color(0.22, 0.22, 0.24))
		blade.rotation.y = 0.4
	fans.append(hub)
	# Slotblenden
	for i in 4:
		Build.box(self, Vector3(0.07, 0.011, 0.002), Vector3(-0.045, 0.045 + i * 0.022, rz + 0.001), SILVER.darkened(0.1))


func _build_side() -> void:
	var side := Clickable.new()
	side.display_name = "Seitenteil"
	side.position = Vector3(W / 2 + 0.002, H / 2, 0)
	add_child(side)
	side_mesh = Build.box(side, Vector3(0.003, H - 0.004, D - 0.004), Vector3.ZERO, Color(0.17, 0.18, 0.2))
	Build.collider(side, Vector3(0.008, H - 0.02, D - 0.02))
	side.prompt_cb = func(_p): return "Seitenteil – [E] %s" % ("wieder anbringen" if side_open else "abnehmen (Gehäuse öffnen)")
	side.on_interact = func(_p): toggle_side()
	# Innenleben (nur sichtbar bei offenem Gehäuse)
	interior = Node3D.new()
	interior.visible = false
	add_child(interior)
	Build.box(interior, Vector3(0.003, 0.24, 0.25), Vector3(-0.08, 0.2, 0.06), Color(0.1, 0.35, 0.15))
	Build.cylinder(interior, 0.035, 0.03, Vector3(-0.06, 0.24, 0.05), SILVER).rotation_degrees.z = 90
	for i in 2:
		Build.box(interior, Vector3(0.008, 0.032, 0.13), Vector3(-0.07, 0.24, -0.03 + i * 0.012), Color(0.1, 0.2, 0.5))
	Build.box(interior, Vector3(W - 0.02, 0.08, 0.14), Vector3(0, 0.33, 0.12), Color(0.12, 0.12, 0.13))
	Build.box(interior, Vector3(0.1, 0.02, 0.07), Vector3(0.0, 0.03, -0.1), Color(0.3, 0.3, 0.32))


func _port(id: String, type: String, lbl: String, pos: Vector3, size: Vector2, color: Color, video: bool, front: bool, info: String) -> Port:
	var p := Port.new()
	p.port_type = type
	p.label_text = lbl
	p.display_name = lbl
	p.device = self
	p.video = video
	p.info = info
	p.position = pos
	if front:
		p.rotation_degrees.y = 180
	p.short_label = SHORT.get(id, "")
	add_child(p)
	p.build_face(size, color, type == "klinke")
	ports[id] = p
	return p


func port(id: String) -> Port:
	return ports.get(id)


## Mehrere Bildschirme (Win+P): "pc" Nur PC-Bildschirm, "duplizieren", "erweitern", "zweiter" Nur zweiter Bildschirm.
var projektion := "erweitern"
var audio: PcAudio = null   ## Sound und Mikrofonzugriff (6.6), null = alles in Ordnung
var ip_fest := ""   ## feste IPv4-Adresse am Netzwerkadapter (leer = automatisch per DHCP), 5.5
var dns_fest := ""  ## fest eingetragener DNS-Server (leer = automatisch per DHCP), 5.6
var gw_fest := "10.20.0.1"   ## Standardgateway bei fester IPv4-Adresse (5.8); richtig ist die Firewall 10.20.0.1
var suffix_fest: Variant = null   ## DNS-Suffix der Verbindung bei fester IPv4 (5.14); null = wie bisher, "" = keins (Kurznamen wie fs01 lösen nicht auf)
var aufloesung := ""   ## eingestellte Bildschirmauflösung in Fenster OS, leer = empfohlen (native des Monitors), 6.9
var vga_schatten := false   ## analoges VGA-Signal über ein schlechtes Kabel: Geisterbild (6.9)
var uhr_versatz := 0   ## Abweichung der Systemuhr in Sekunden (ohne Zeitsynchronisierung, 4.23); Taskleiste und time /t
var hosts_datei := ""   ## Inhalt der Hosts-Datei, leer = Standard ohne Einträge (5.12); Einträge gehen vor DNS
var drucker_cfg: PcDrucker = null   ## installierte Drucker und Standarddrucker (6.14), null = Standardwerte
var proxy_an := false   ## Internetoptionen: „Proxyserver für LAN verwenden“ (5.13)
var proxy_adr := ""     ## Proxyadresse mit Port, z. B. 10.40.0.8:3128 (bleibt beim Abschalten stehen)
var proxy_auto := true  ## „Automatische Suche der Einstellungen“
var laufzeit_x64 := true  ## C++-Laufzeitpaket (x64) installiert (3.14); fehlt es, startet der Bestellassistent nicht
var zeitzone := "W. Europe Standard Time"   ## Zeitzone wie tzutil (3.15), Anzeige über FensterZeit.versatz()
var zeit_auto := true   ## „Uhrzeit automatisch festlegen“ (Zeitserver)


## Was ein Monitor bei laufendem Desktop zeigt: "haupt" (Desktop), "erweitert" (zweiter Teil des Desktops), "aus".
func bild_modus(mon) -> String:
	if not mon.zweitbildschirm:
		return "aus" if projektion == "zweiter" else "haupt"
	match projektion:
		"pc":
			return "aus"
		"erweitern":
			return "erweitert"
	return "haupt"


## Erkannte Bildschirme an diesem PC (Kabel steckt, Monitor hat Strom; die Eingangswahl des Monitors spielt keine Rolle).
## Auflösung, die Fenster OS an diesen Monitor schickt.
func aufloesung_fuer(mon) -> String:
	return aufloesung if aufloesung != "" else mon.nativ()


## Warum das Bild auf diesem Monitor unscharf ist (leer = scharf): "skaliert", "schatten".
func bild_unschaerfe(p: Port, mon) -> Array:
	var r: Array = []
	if aufloesung_fuer(mon) != mon.nativ():
		r.append("skaliert")
	if vga_schatten and p != null and p.port_type == "vga":
		r.append("schatten")
	return r


func erkannte_bildschirme() -> Array:
	var liste: Array = []
	for m in Game.monitors:
		if not is_instance_valid(m) or not m.has_power():
			continue
		for p in m.ports:
			if p.plug != null and p.plug.seated:
				var o = p.plug.cable.other(p.plug)
				if o != null and o.state == "plugged" and o.seated and o.port.device == self and liefert_bild(o.port):
					liste.append(m)
					break
	return liste


# ---------------------------------------------------------------- Simulation

func has_power() -> bool:
	var p = c14.plug
	if p == null or not p.seated or not psu_on:
		return false
	var o = p.cable.other(p)
	if o == null or o.state != "plugged" or not o.seated:
		return false
	var src = o.port.device
	return src != null and src.has_method("is_on") and src.is_on()


## Liefert dieser Ausgang gerade ein Bild? Beim Office-PC jeder Bildausgang (iGPU).
func liefert_bild(p: Port) -> bool:
	# USB-C-Kabel mit nur USB-2.0-Adern (reine Ladekabel) führen keine Highspeed-Paare: kein DisplayPort-Alt-Mode (6.10)
	if p.plug != null and p.plug.cable != null and p.plug.cable.get_meta("nur_usb2", false):
		return false
	return p.video and p.device == self


func has_input_device() -> bool:
	return has_keyboard() or has_mouse()


## Tastatur steckt fest in einem USB-A-Port.
func has_keyboard() -> bool:
	return _usb_geraet("tastatur")


## Maus steckt fest in einem USB-A-Port.
func has_mouse() -> bool:
	return _usb_geraet("maus")


## Kommt dieses Zeichen nicht an? Nur wenn als einzige Tastatur eine mit toten Tasten steckt (Kabel-Meta
## tote_tasten, 6.15); steckt daneben eine gesunde Tastatur, tippt der Spieler auf der.
func taste_tot(zeichen: String) -> bool:
	var tot := ""
	var defekt := false
	for p in ports.values():
		if p.port_type == "usb_a" and p.plug != null and p.plug.seated and p.plug.cable.kind == "usb" \
				and p.plug.cable.get_meta("geraet", "") == "tastatur":
			var t := str(p.plug.cable.get_meta("tote_tasten", ""))
			if t == "":
				return false
			tot = t
			defekt = true
	return defekt and zeichen.to_lower() in tot


func _usb_geraet(geraet: String) -> bool:
	for p in ports.values():
		if p.port_type == "usb_a" and p.plug != null and p.plug.seated and p.plug.cable.kind == "usb" \
				and p.plug.cable.get_meta("geraet", "") == geraet:
			return true
	return false


func _process(real_delta: float) -> void:
	var delta: float = real_delta * Game.speed
	if state != S.OFF and not has_power():
		Game.msg("Stromversorgung unterbrochen – das Gerät ist schlagartig aus!")
		_off(false)
	match state:
		S.POST:
			t += delta
			if t > 1.0 and not beeped:
				beeped = true
				var c := BeepCodes.get_code(BIOS, "post_ok")
				Game.msg("BIOS-Signalton: %s" % c["text"])
				beep(c["muster"])
			if t > POST_TIME:
				state = S.BOOT
				t = 0.0
		S.BOOT:
			t += delta
			if t > BOOT_TIME:
				state = S.RUNNING
				t = 0.0
				os_started.emit()
		S.SHUTDOWN:
			t += delta
			if t > SHUTDOWN_TIME:
				var r := restart_pending
				_off(true)
				if r and has_power():
					_start_post()
	var on := state != S.OFF
	for f in fans:
		if on:
			f.rotate_object_local(Vector3.BACK, real_delta * 35.0)
	led_mat.albedo_color = Color(0.2, 1.0, 0.3) if on else Color(0.1, 0.14, 0.1)
	led_mat.emission_enabled = on
	led_mat.emission = Color(0.2, 1.0, 0.3)
	led_mat.emission_energy_multiplier = 2.0


func _press_anim(hold := false) -> void:
	var tw := create_tween()
	tw.tween_property(_btn_mesh, "position:z", 0.003, 0.06)
	tw.tween_interval(0.25 if hold else 0.05)
	tw.tween_property(_btn_mesh, "position:z", 0.0, 0.1)


func press_power() -> void:
	_press_anim()
	Game.add_time(2)
	match state:
		S.OFF:
			if has_power():
				Game.msg("Power-Taste gedrückt – Lüfter laufen an, Betriebs-LED leuchtet grün.")
				_start_post()
			else:
				Game.msg("Power-Taste gedrückt – keine Reaktion. Keine LED, kein Lüftergeräusch.")
		S.POST, S.BOOT:
			Game.msg("Das System startet gerade – kurzer Druck wird ignoriert.")
		S.RUNNING:
			Game.msg("Kurzer Druck: Das Betriebssystem fährt ordnungsgemäß herunter.")
			_begin_shutdown(false)


func force_off() -> void:
	_press_anim(true)
	if state == S.OFF:
		Game.msg("Das Gerät ist bereits aus.")
		return
	Game.msg("Power-Taste 4 s gehalten – Gerät HART ausgeschaltet! Ungespeicherte Daten wären verloren.")
	_off(false)


func request_shutdown() -> void:
	if state == S.RUNNING:
		_begin_shutdown(false)


func request_restart() -> void:
	if state == S.RUNNING:
		_begin_shutdown(true)


## Für die Übergabe im laufenden Betrieb: Stecker wird gezogen.
func cut_power() -> void:
	if state != S.OFF:
		_off(false)


func _start_post() -> void:
	if not _ff_tip:
		_ff_tip = true
		Game.msg("Tipp: Beim Warten auf Start/Updates [Z] drücken = Zeitraffer x10 (die Arbeitszeit läuft dabei mit).")
	state = S.POST
	t = 0.0
	beeped = false
	post_started.emit()


func _begin_shutdown(restart: bool) -> void:
	state = S.SHUTDOWN
	t = 0.0
	restart_pending = restart


func _off(clean: bool) -> void:
	state = S.OFF
	t = 0.0
	restart_pending = false
	powered_off.emit(clean)


func screen_state() -> String:
	match state:
		S.POST:
			return "post"
		S.BOOT:
			return "boot"
		S.RUNNING:
			return "desktop"
		S.SHUTDOWN:
			return "shutdown"
	return ""


func beep(pattern: Array) -> void:
	for d in pattern:
		beeper.stream = BeepCodes.tone(d)
		beeper.play()
		await get_tree().create_timer(d + 0.18).timeout


## Schalterstellung ohne Zeit/Meldung setzen (Fall-Vorbereitung).
func set_psu(on: bool) -> void:
	psu_on = on
	psu_rocker.rotation_degrees.x = 12 if psu_on else -12


func toggle_psu() -> void:
	set_psu(not psu_on)
	Game.add_time(2)
	if Game.fall:
		Game.fall.log_event("Netzteilschalter auf " + ("I" if psu_on else "O"))
	Game.msg("Netzteilschalter auf %s." % ("I (ein)" if psu_on else "O (aus)"))


func toggle_side() -> void:
	if not side_open and has_power() and Skills.hat("elektro"):
		# Skill Elektrosicherheit: erst stromlos machen, dann öffnen
		Game.msg("Halt: Der PC hängt noch am Netz. Erst den Netzstecker ziehen, dann das Seitenteil öffnen.")
		return
	side_open = not side_open
	side_mesh.visible = not side_open
	interior.visible = side_open
	Game.add_time(60 if side_open else 45, "schrauben")
	if side_open:
		Game.fall.on_case_opened()
	else:
		Game.msg("Seitenteil wieder angebracht und verschraubt.")


func rotate_180() -> void:
	drehen(PI)


## Außenmaße (Breite, Höhe, Tiefe) für Drehen und Hinlegen.
func masse() -> Vector3:
	return Vector3(W, H, D)


## Um die Hochachse drehen (Standard 90°), stehend oder liegend.
func drehen(winkel: float = PI / 2) -> void:
	if rotating or carried:
		return
	_lage_merken()
	rotating = true
	Game.add_time(3)
	var von := _gier
	_gier += winkel
	var k := 1.0 if liegt else 0.0
	var tw := create_tween()
	tw.tween_method(func(a: float): _setze_lage(a, k), von, _gier, 0.4)
	tw.finished.connect(func(): rotating = false)


## Auf die Seite legen (Seitenteil nach oben) bzw. wieder aufstellen.
func hinlegen() -> void:
	if rotating or carried:
		return
	_lage_merken()
	rotating = true
	liegt = not liegt
	Game.add_time(5)
	var von := 0.0 if liegt else 1.0
	var tw := create_tween()
	tw.tween_method(func(k: float): _setze_lage(_gier, k), von, 1.0 - von, 0.5)
	tw.finished.connect(func(): rotating = false)


## Sofort aufrecht stellen (z. B. beim Aufnehmen).
func aufrichten() -> void:
	if not liegt:
		return
	liegt = false
	_setze_lage(_gier, 0.0)


func _setze_lage(gier: float, k: float) -> void:
	global_transform = _lage_xform(gier, k)
	_lage_gewechselt()


## Für Unterklassen: nach jeder Lageänderung (z. B. abgenommenes Seitenteil mitführen).
func _lage_gewechselt() -> void:
	pass


func _lage_merken() -> void:
	if not liegt:
		_auflage = global_position
		_gier = rotation.y


## Lage auf der Ablage: gier = Drehung um die Hochachse, k = 0 stehend … 1 liegend
## (gekippt um die Tiefenachse; das Seitenteil auf +X zeigt dann nach oben).
func _lage_xform(gier: float, k: float) -> Transform3D:
	var m := masse()
	var b := Basis(Vector3.UP, gier) * Basis(Vector3.BACK, PI / 2 * k)
	var mitte := _auflage + Vector3.UP * lerpf(m.y / 2, m.x / 2, k)
	return Transform3D(b, mitte - b * Vector3(0, m.y / 2, 0))
