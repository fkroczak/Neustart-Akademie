class_name Netzwerkkarte
extends Node3D
## Netzwerk des Gaming-PC (Auftrag 2.3): Onboard-LAN-Controller an der I/O-Blende und ein freier
## PCIe-x1-Steckplatz für eine Netzwerkkarte. Ein defekter Onboard-Controller (z. B. nach Überspannung
## über das LAN-Kabel) startet nicht: Geräte-Manager Code 10, kein Link, ipconfig ohne Adapter.
## Eine PCIe-Karte braucht einen Treiber (ohne: „Andere Geräte – Ethernet-Controller“, Code 28);
## Fenster OS findet ihn nicht online – es gibt ja kein Netz –, er liegt auf dem Werkstatt-Stick.
## Lokal: Kind des GamingPC (Gerätekoordinaten, Mainboard bei x = ix, Rückseite bei z = +GD/2).

const ONBOARD := "Valtor 2.5GbE Family Controller"
const KARTE := "Netwelle NW-2500 2.5GbE PCIe-Adapter"
const KARTE_WERKZEUG := "PCIe-Netzwerkkarte 2,5 GbE"
const SLOT_NR := 4      ## Slotblende 5 von oben (0-basiert 4), PCIe x1 unter der Grafikkarte

const CODE_10 := "Das Gerät kann nicht gestartet werden. (Code 10)\n\nEin E/A-Gerätefehler ist aufgetreten."
const CODE_28 := "Die Treiber für dieses Gerät wurden nicht installiert. (Code 28)\n\nEs sind keine kompatiblen Treiber für das Gerät vorhanden.\nKlicken Sie auf „Treiber aktualisieren“, um nach einem Treiber zu suchen."

var pc = null                     ## GamingPC
var onboard_defekt := false
var pcie := false                 ## Netzwerkkarte steckt im PCIe-x1-Steckplatz
var treiber := false              ## Treiber der Karte installiert
var pcie_port: Port = null
var befund_code10 := false        ## Geräte-Manager mit Code 10 am Onboard-Controller angesehen
var _slot: Clickable
var _karte: Node3D
var _ix := 0.0

signal geaendert


func baue(pc_, ix: float) -> Netzwerkkarte:
	pc = pc_
	_ix = ix
	var y: float = 0.262 - SLOT_NR * GamingPC.SLOT
	# PCIe-x1-Steckplatz (25 mm) auf dem Mainboard, hinten unter der Grafikkarte
	Build.box(self, Vector3(0.006, 0.006, 0.025), Vector3(ix + 0.004, y, 0.19), Color(0.08, 0.08, 0.09))
	var l := Build.label(self, "PCIE_X1", Vector3(ix + 0.0022, y - 0.008, 0.19), 16, Color(0.9, 0.9, 0.9), 0.0002)
	l.rotation_degrees.y = 90
	_slot = Clickable.new()
	_slot.display_name = "PCIe-x1-Steckplatz"
	_slot.position = Vector3(ix + 0.03, y, 0.17)
	add_child(_slot)
	Build.collider(_slot, Vector3(0.06, 0.016, 0.1))
	_slot.prompt_cb = func(_p): return _prompt()
	_slot.on_interact = func(_p): einbauen()
	_slot.inspect_cb = func(): return _ansicht()
	return self


# ---------------------------------------------------------------- Zustand für Netzwerk und Fenster OS

## RJ45-Buchsen, an denen das Netzwerk hängen kann (Onboard, ggf. Karte).
func ports() -> Array:
	var p: Array = [pc.port("rj45")]
	if pcie_port != null:
		p.append(pcie_port)
	return p


## Warum an dieser Buchse kein Link zustande kommt ("" = Buchse arbeitet).
func fehler(p: Port) -> String:
	if p == pcie_port:
		return "" if treiber else "kein Link"
	if not pc.cmos.onboard_lan:
		return "Controller im UEFI deaktiviert"
	return "kein Link" if onboard_defekt else ""


## Name des Adapters, den das OS nutzt ("" = kein funktionierender Adapter).
func adapter_name() -> String:
	if pcie and treiber:
		return KARTE
	if pc.cmos.onboard_lan and not onboard_defekt:
		return ONBOARD
	return ""


## Buchse, über die das OS gerade arbeitet (für ipconfig/ping).
func aktiver_port() -> Port:
	if pcie and treiber:
		return pcie_port
	return pc.port("rj45")


## Einträge für den Geräte-Manager: [Kategorie, Name, Problemtext ("" = arbeitet), Kennung].
func geraete() -> Array:
	var g: Array = []
	if pc.cmos.onboard_lan:
		g.append(["Netzwerkadapter", ONBOARD, CODE_10 if onboard_defekt else "", "onboard"])
	if pcie:
		if treiber:
			g.append(["Netzwerkadapter", KARTE, "", "pcie"])
		else:
			g.append(["Andere Geräte", "Ethernet-Controller", CODE_28, "pcie"])
	return g


## Geräte-Manager angezeigt: Befund merken, wenn der defekte Controller zu sehen war.
func geraete_angezeigt() -> void:
	if pc.cmos.onboard_lan and onboard_defekt and not befund_code10:
		befund_code10 = true
		if Game.fall:
			Game.fall.log_event("Geräte-Manager: %s mit Warnsymbol (Code 10)" % ONBOARD)


## „Treiber aktualisieren“ im Geräte-Manager. Liefert den Text der Meldung.
func treiber_aktualisieren(kennung: String) -> String:
	Game.add_time(Peripherie.eingabe_zeit(20))
	if kennung == "onboard":
		if Game.fall:
			Game.fall.log_event("Treiber des Onboard-Controllers aktualisiert – keine Änderung")
		return "Die besten Treiber für Ihr Gerät sind bereits installiert.\n\nDer Treiber ist nicht das Problem: Das Gerät selbst startet nicht (Code 10)."
	if treiber:
		return "Die besten Treiber für Ihr Gerät sind bereits installiert."
	if pc.boot_stick == null:
		if Game.fall:
			Game.fall.log_event("Treibersuche ohne Datenträger: kein Treiber gefunden")
		return "Fenster OS konnte keine Treiber für Ihr Gerät finden.\n\nAutomatisch online suchen geht nicht – der PC hat ja kein Netz.\nTreiber auf einem USB-Stick mitbringen (Werkstatt-Stick, Ordner \\Treiber\\LAN) und erneut suchen."
	treiber = true
	Game.add_time(60)
	if Game.fall:
		Game.fall.log_event("Treiber für %s vom USB-Stick installiert" % KARTE)
	geaendert.emit()
	return "Der Treiber wurde erfolgreich aktualisiert.\n\nE:\\Treiber\\LAN\\nw2500x64.inf\n%s" % KARTE


# ---------------------------------------------------------------- Einbau

func _prompt() -> String:
	if pcie:
		return "%s im PCIe-x1-Steckplatz – verschraubt" % KARTE_WERKZEUG
	return "PCIe-x1-Steckplatz (frei) – [E] Netzwerkkarte einbauen"


func _ansicht() -> String:
	if pcie:
		return "PCIe-Netzwerkkarte 2,5 GbE (Netwelle NW-2500, fiktiv) im PCIe-x1-Steckplatz.\nDie RJ45-Buchse sitzt hinten im Slotblech. Treiber: %s" % ("installiert" if treiber else "fehlt – im Geräte-Manager unter „Andere Geräte“")
	return "Freier PCIe-x1-Steckplatz (PCIe 4.0, 25 mm) unter der Grafikkarte.\nFür eine Erweiterungskarte: Slotblende hinten abschrauben, Karte gerade einsetzen, Slotblech verschrauben."


func einbauen() -> void:
	if pcie:
		return
	if not pc._im_gehaeuse("pcie"):
		return
	if not pc._hat(KARTE_WERKZEUG, "Ersatzteile") or not pc._hat("Schraubendreher", "Werkzeug"):
		return
	pcie = true
	Game.add_time(150)
	_karte_bauen()
	if Game.fall:
		Game.fall.log_event("PCIe-Netzwerkkarte in PCIe-x1-Steckplatz eingebaut, Slotblech verschraubt")
	Game.msg("Slotblende 5 abgeschraubt, Netzwerkkarte eingesetzt und verschraubt. Die RJ45-Buchse sitzt hinten im Slotblech.")
	geaendert.emit()


func _karte_bauen() -> void:
	var y: float = 0.262 - SLOT_NR * GamingPC.SLOT
	var rz: float = GamingPC.GD / 2
	_karte = Node3D.new()
	add_child(_karte)
	Build.box(_karte, Vector3(0.055, 0.002, 0.09), Vector3(_ix + 0.03, y, 0.175), Color(0.1, 0.32, 0.18))   # Platine
	Build.box(_karte, Vector3(0.016, 0.006, 0.016), Vector3(_ix + 0.03, y - 0.004, 0.16), Color(0.15, 0.15, 0.16))   # Controller-Chip
	Build.box(_karte, Vector3(0.1, GamingPC.SLOT - 0.003, 0.002), Vector3(-0.035, y, rz + 0.001), Color(0.72, 0.72, 0.74))   # Slotblech
	var blende = pc.slotblenden.get(SLOT_NR)
	if blende:
		blende.visible = false
	var p := Port.new()
	p.port_type = "rj45"
	p.label_text = "Ethernet RJ45 (PCIe-Netzwerkkarte 2,5 GbE)"
	p.display_name = p.label_text
	p.short_label = ""
	p.device = pc
	p.info = "Netzwerk 2,5 Gbit/s über die PCIe-Karte. Link-/Activity-LEDs zeigen die Verbindung."
	p.position = Vector3(-0.055, y, rz + 0.002)
	p.set_meta("net", "nic")
	pc.add_child(p)
	p.build_face(Vector2(0.016, 0.013), Color(0.03, 0.03, 0.03))
	p.add_led(Vector3(0.0105, 0.004, 0.001), Color(0.3, 1.0, 0.3))
	pc.ports["rj45_pcie"] = p
	pcie_port = p
	Build.label(pc, "2.5G", Vector3(-0.03, y, rz + 0.0025), 20, Color(0.15, 0.15, 0.15), 0.00028)
