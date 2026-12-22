class_name Grafiktreiber
extends RefCounted
## Grafiktreiber der Grafikkarte im Gaming-PC (Auftrag 3.2): installierte Version, Treiberspeicher (Driver Store)
## und Stabilität unter Volllast. Mit einer instabilen Beta-Version hängt die Karte unter 3D-Last: Fenster OS setzt
## den Treiber zuerst zurück (Timeout Detection and Recovery, Ereignis „Display“ 4101). Gelingt das nicht mehr,
## folgt der Bluescreen VIDEO_TDR_FAILURE (0x116, Microsoft Bug Check 0x116), Fehlerursache = Treiberdatei.
## Sauber neu installieren: Gerät im Geräte-Manager deinstallieren mit „Versuchen, den Treiber zu entfernen“,
## danach den freigegebenen WHQL-Treiber vom Werkstatt-Stick. Ohne Entfernen holt sich Plug and Play die Beta
## beim nächsten Start wieder aus dem Treiberspeicher. Keine Geometrie, keine Koordinaten.

const KARTE := "Nordlicht GX 7700"
const BASIS := "Fenster-Basisanzeigeadapter"
const BETA := "32.1.0 Beta"
const WHQL := "31.0.24 WHQL"
const DATEI := "nlkmd.sys"
const TDR_NACH := 60.0      ## s Volllast bis zum ersten Treiber-Reset
const BSOD_NACH := 150.0    ## s Volllast bis zum Bluescreen

signal geaendert

var pc
var version := WHQL                 ## "" = kein Herstellertreiber (Basisanzeigeadapter)
var im_speicher: Array = [WHQL]     ## Treiberpakete im Treiberspeicher
var befund_version := false         ## Eigenschaften mit der Beta angesehen
var _last_t := 0.0
var _tdr := false


static func neu(pc_, ver: String) -> Grafiktreiber:
	var g := Grafiktreiber.new()
	g.pc = pc_
	g.version = ver
	g.im_speicher = [ver]
	pc_.os_started.connect(g.os_gestartet)
	return g


func instabil() -> bool:
	return version == BETA


## Herstellertreiber in freigegebener Version und keine Beta mehr im Treiberspeicher.
func sauber() -> bool:
	return version == WHQL and BETA not in im_speicher


## Eintrag für den Geräte-Manager: [Kategorie, Name, Problemtext, Kennung].
func geraet() -> Array:
	return ["Bildschirmadapter", KARTE if version != "" else BASIS, "", "gpu"]


func eigenschaften() -> String:
	Game.add_time(Peripherie.eingabe_zeit(15))
	if version == "":
		return "Gerätestatus\n\nDas Gerät ist betriebsbereit.\n\nTreiber: Fenster-Basisanzeigetreiber (keine 3D-Beschleunigung, feste Auflösung).\nEin Herstellertreiber ist nicht installiert."
	var t := "Gerätestatus\n\nDas Gerät ist betriebsbereit.\n\nTreiberanbieter: Nordlicht\nTreiberversion: %s\n" % version
	if version == BETA:
		t += "Treiberdatum: 02.12.2026\nDigitale Signatur: Nordlicht (Vorabversion, nicht WHQL-zertifiziert)\n\nTreiber zurücksetzen: nicht verfügbar (die Beta wurde als Neuinstallation eingespielt)."
		if not befund_version:
			befund_version = true
			if Game.fall:
				Game.fall.log_event("Geräte-Manager: Grafiktreiber %s (Beta) festgestellt" % BETA)
	else:
		t += "Treiberdatum: 14.10.2026\nDigitale Signatur: Fenster Hardware Compatibility Publisher (WHQL)"
	return t


## „Treiber aktualisieren“ im Geräte-Manager. Liefert den Text der Meldung.
func treiber_aktualisieren() -> String:
	Game.add_time(Peripherie.eingabe_zeit(20))
	if version == BETA:
		if Game.fall:
			Game.fall.log_event("Grafiktreiber aktualisieren über der Beta – keine Änderung")
		var t := "Die besten Treiber für Ihr Gerät sind bereits installiert."
		if pc.boot_stick != null:
			t += "\n\nAuf dem Stick liegt %s – eine ältere Version als die installierte Beta. Fenster OS stuft nicht automatisch herunter." % WHQL
		return t
	if version != "":
		return "Die besten Treiber für Ihr Gerät sind bereits installiert."
	if pc.boot_stick != null:
		return _installieren(WHQL, "Der Treiber wurde erfolgreich installiert.\n\nE:\\Treiber\\GPU\\nl7700w.inf\n%s · %s" % [KARTE, WHQL])
	if BETA in im_speicher:
		return _installieren(BETA, "Der Treiber wurde aus dem Treiberspeicher installiert.\n\n%s · %s" % [KARTE, BETA])
	if Game.fall:
		Game.fall.log_event("Treibersuche ohne Datenträger: kein Grafiktreiber gefunden")
	return "Fenster OS konnte keine Treiber für Ihr Gerät finden.\n\nTreiber auf einem USB-Stick mitbringen (Werkstatt-Stick, Ordner \\Treiber\\GPU) und erneut suchen."


## „Gerät deinstallieren“; entfernen = Treiberpaket auch aus dem Treiberspeicher löschen.
func deinstallieren(entfernen: bool) -> String:
	if version == "":
		return "Es ist kein Herstellertreiber installiert."
	Game.add_time(Peripherie.eingabe_zeit(25) + 15)
	var alt := version
	version = ""
	if entfernen:
		im_speicher.erase(alt)
	_last_t = 0.0
	_tdr = false
	if Game.fall:
		Game.fall.log_event("Grafikkarte deinstalliert (%s)%s" % [alt, ", Treiber entfernt" if entfernen else ", Treiber bleibt im Treiberspeicher"])
	geaendert.emit()
	return "Das Gerät wurde deinstalliert. Das Bild flackert kurz: Fenster OS nutzt jetzt den %s." % BASIS


## Nach dem Start: Plug and Play installiert für die Karte das neueste Paket aus dem Treiberspeicher.
func os_gestartet() -> void:
	_last_t = 0.0
	_tdr = false
	if version == "" and not im_speicher.is_empty():
		var neu_ver: String = BETA if BETA in im_speicher else str(im_speicher[0])
		version = neu_ver
		if Game.fall:
			Game.fall.log_event("Plug and Play hat den Grafiktreiber %s aus dem Treiberspeicher wieder installiert" % neu_ver)
		geaendert.emit()


## Volllast mit der Beta. Liefert "", "tdr" (Treiber-Reset) oder "bsod".
func last(delta: float) -> String:
	if not instabil():
		return ""
	_last_t += delta
	if _last_t >= BSOD_NACH:
		_last_t = 0.0
		_tdr = false
		return "bsod"
	if _last_t >= TDR_NACH and not _tdr:
		_tdr = true
		return "tdr"
	return ""


func _installieren(ver: String, text: String) -> String:
	version = ver
	if ver not in im_speicher:
		im_speicher.append(ver)
	Game.add_time(90)
	if Game.fall:
		Game.fall.log_event("Grafiktreiber %s installiert" % ver)
	geaendert.emit()
	return text
