class_name Chipsatz
extends RefCounted
## Chipsatztreiber des Gaming-PC (Auftrag 3.7). Nach einer Neuinstallation von Fenster OS ohne Treiber des
## Board-Herstellers stehen Geräte des Chipsatzes unter „Andere Geräte“ (Code 28): „SM-Bus-Controller“ und
## „PCI-Gerät“. Was das ist, sagen die Hardware-IDs (Eigenschaften > Details): PCI\VEN_xxxx&DEV_yyyy – VEN ist
## der Hersteller, DEV das Gerät; nachschlagen im PCI ID Repository (offene Datenbank). Der Chipsatztreiber
## kommt von der Supportseite des Boards auf den Werkstatt-Stick; danach meldet Fenster OS „Neustart
## erforderlich“ (Code 14), erst nach dem Neustart sind die Geräte betriebsbereit. Vendor-IDs sind fiktiv
## (1F2A = Arkon). Keine Geometrie, keine Koordinaten.

const VEN := "1F2A"
const GERAETE := [
	# [Kennung, Name ohne Treiber, Name mit Treiber, DEV, SUBSYS, REV]
	["chip_smbus", "SM-Bus-Controller", "Arkon SMBus-Controller", "790B", "88771F2A", "71"],
	["chip_psp", "PCI-Gerät", "Arkon Plattform-Sicherheitsprozessor", "1649", "88771F2A", "00"],
]
const PAKET := "Arkon Chipsatztreiber 7.04 (B650)"
const PAKET_ALT := "Arkon Chipsatztreiber 4.11 (B450)"
const CODE_28 := "Die Treiber für dieses Gerät wurden nicht installiert. (Code 28)\n\nEs sind keine kompatiblen Treiber für das Gerät vorhanden.\nKlicken Sie auf „Treiber aktualisieren“, um nach einem Treiber zu suchen."
const CODE_14 := "Dieses Gerät kann erst nach einem Neustart des Computers ordnungsgemäß ausgeführt werden. (Code 14)\n\nKlicken Sie auf „Computer neu starten“, um den Computer jetzt neu zu starten."

signal geaendert

var pc
var installiert := false        ## Chipsatztreiber eingespielt
var neustart_noetig := false    ## installiert, aber Fenster OS noch nicht neu gestartet
var hwid_gelesen := false       ## Hardware-IDs eines unbekannten Geräts angesehen
var stick_paket := ""           ## Treiberpaket auf dem Werkstatt-Stick (\Treiber\Chipsatz)
var falsches_paket := false     ## das alte Paket versucht
var nachkontrolle := false      ## Geräte-Manager nach dem Neustart ohne Warnsymbole angesehen


static func neu(pc_) -> Chipsatz:
	var c := Chipsatz.new()
	c.pc = pc_
	pc_.os_started.connect(c.os_gestartet)
	return c


## Alle Chipsatzgeräte betriebsbereit (Treiber und Neustart).
func fertig() -> bool:
	return installiert and not neustart_noetig


static func hardware_id(g: Array) -> String:
	return "PCI\\VEN_%s&DEV_%s&SUBSYS_%s&REV_%s" % [VEN, g[3], g[4], g[5]]


## Einträge für den Geräte-Manager: [Kategorie, Name, Problemtext, Kennung].
func geraete() -> Array:
	if fertig() and not nachkontrolle:
		nachkontrolle = true
		if Game.fall:
			Game.fall.log_event("Geräte-Manager nach dem Neustart: keine unbekannten Geräte mehr")
	var a: Array = []
	for g in GERAETE:
		if installiert:
			a.append(["Systemgeräte", g[2], CODE_14 if neustart_noetig else "", g[0]])
		else:
			a.append(["Andere Geräte", g[1], CODE_28, g[0]])
	return a


static func ist_chip(kennung: String) -> bool:
	return kennung.begins_with("chip_")


func _geraet(kennung: String) -> Array:
	for g in GERAETE:
		if g[0] == kennung:
			return g
	return []


## Eigenschaften (Allgemein + Details > Hardware-IDs) wie unter Windows.
func eigenschaften(kennung: String) -> String:
	Game.add_time(Peripherie.eingabe_zeit(20))
	var g := _geraet(kennung)
	var name: String = g[2] if installiert else g[1]
	var status: String = (CODE_14 if neustart_noetig else "Das Gerät ist betriebsbereit.") if installiert else CODE_28
	var t := "Allgemein · Gerätestatus\n%s\n\nDetails · Eigenschaft „Hardware-IDs“\n%s\n%s" % [status, hardware_id(g),
		"PCI\\VEN_%s&DEV_%s&SUBSYS_%s" % [VEN, g[3], g[4]]]
	if installiert:
		t += "\n\nTreiberanbieter: Arkon · Treiberversion: 7.04"
	if not installiert and not hwid_gelesen:
		hwid_gelesen = true
		if Game.fall:
			Game.fall.log_event("Hardware-IDs gelesen: %s (%s)" % [hardware_id(g), name])
	return t


## „Treiber aktualisieren“ im Geräte-Manager: online gibt es keinen passenden Treiber, der Werkstatt-Stick
## mit dem richtigen Paket installiert ihn.
func treiber_aktualisieren() -> String:
	Game.add_time(Peripherie.eingabe_zeit(20))
	if installiert:
		return "Die besten Treiber für Ihr Gerät sind bereits installiert." + ("\n\nFenster OS muss neu gestartet werden, damit die Änderungen wirksam werden." if neustart_noetig else "")
	if pc.boot_stick == null or stick_paket == "":
		if Game.fall:
			Game.fall.log_event("Treibersuche: Fenster Update findet keinen Treiber für das Gerät")
		return "Fenster OS konnte keine Treiber für Ihr Gerät finden.\n\nFenster Update hat für dieses Gerät keinen passenden Treiber.\nWelches Gerät es ist, verraten die Hardware-IDs (Eigenschaften > Details).\nDen Treiber dann beim Hersteller des Mainboards holen und vom USB-Stick installieren."
	if stick_paket != PAKET:
		falsches_paket = true
		Game.add_time(30)
		if Game.fall:
			Game.fall.log_event("Treiberinstallation mit %s: kein passender Treiber" % stick_paket)
		return "Fenster OS hat auf E:\\Treiber\\Chipsatz keine Treiber für Ihr Gerät gefunden.\n\nDas Paket „%s“ kennt die Hardware-ID %s nicht: Es ist für eine ältere Plattform." % [stick_paket, "VEN_%s&DEV_%s" % [VEN, GERAETE[0][3]]]
	installiert = true
	neustart_noetig = true
	Game.add_time(120)
	if Game.fall:
		Game.fall.log_event("%s vom USB-Stick installiert – Neustart erforderlich" % PAKET)
	geaendert.emit()
	return "Der Treiber wurde erfolgreich aktualisiert.\n\nE:\\Treiber\\Chipsatz\\arkon_chipset.inf\nDas Paket hat alle Chipsatzgeräte eingerichtet (SMBus, Plattform-Sicherheitsprozessor).\n\nFenster OS muss neu gestartet werden, damit die Änderungen wirksam werden."


func os_gestartet() -> void:
	if neustart_noetig:
		neustart_noetig = false
		if Game.fall:
			Game.fall.log_event("Neustart: Chipsatzgeräte betriebsbereit")
		geaendert.emit()
