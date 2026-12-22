class_name NetzTreiber
extends RefCounted
## Treiber des Onboard-Netzwerkcontrollers im Gaming-PC (Auftrag 3.4): Fenster Update hat eine neue Version
## eingespielt, die kurz nach dem Start mit Bluescreen DRIVER_IRQL_NOT_LESS_OR_EQUAL (0xD1, Microsoft Bug
## Check 0xD1: Treiber greift mit zu hohem IRQL auf ungültigen Speicher zu) abstürzt, Fehlerursache vl25x64.sys.
## Im abgesicherten Modus ohne Netzwerktreiber wird er nicht geladen. „Vorheriger Treiber“ im Geräte-Manager
## stellt die alte Version wieder her. Keine Geometrie, keine Koordinaten.

const NEU := "2.1.8.1204"
const ALT := "1.9.4.311"
const DATEI := "vl25x64.sys"
const ABSTURZ_NACH := 25.0   ## s nach dem Laden des Treibers

signal geaendert

var pc
var version := NEU
var vorher := ALT
var befund_version := false
var _t := 0.0


static func neu(pc_) -> NetzTreiber:
	var n := NetzTreiber.new()
	n.pc = pc_
	pc_.os_started.connect(func(): n._t = 0.0)
	return n


func instabil() -> bool:
	return version == NEU


## Laufzeit mit geladenem Treiber; true = jetzt Bluescreen.
func laufzeit(delta: float) -> bool:
	if not instabil():
		return false
	_t += delta
	if _t >= ABSTURZ_NACH:
		_t = 0.0
		return true
	return false


func eigenschaften() -> String:
	Game.add_time(Peripherie.eingabe_zeit(15))
	var t := "Gerätestatus\n\nDas Gerät ist betriebsbereit.\n\nTreiberanbieter: Valtor\nTreiberversion: %s\n" % version
	if version == NEU:
		t += "Treiberdatum: 18.12.2026 (über Fenster Update)\nTreiberdatei: %s\n\nVorheriger Treiber: verfügbar (%s)" % [DATEI, ALT]
		if not befund_version:
			befund_version = true
			if Game.fall:
				Game.fall.log_event("Geräte-Manager: Netzwerktreiber %s aus Fenster Update festgestellt" % NEU)
	else:
		t += "Treiberdatum: 11.03.2025\nTreiberdatei: %s\n\nVorheriger Treiber: nicht verfügbar" % DATEI
	return t


## „Vorheriger Treiber“ (Treiber zurücksetzen). Liefert den Text der Meldung.
func zuruecksetzen() -> String:
	if vorher == "":
		return "Für dieses Gerät ist kein vorheriger Treiber vorhanden."
	Game.add_time(Peripherie.eingabe_zeit(20) + 30)
	var alt := version
	version = vorher
	vorher = ""
	if Game.fall:
		Game.fall.log_event("Netzwerktreiber zurückgesetzt: %s statt %s" % [version, alt])
	geaendert.emit()
	return "Der vorherige Treiber wurde wiederhergestellt.\n\n%s · %s" % [Netzwerkkarte.ONBOARD, version]
