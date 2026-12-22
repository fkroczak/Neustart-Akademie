class_name PcAudio
extends RefCounted
## Audio eines Arbeitsplatz-PCs (Auftrag 6.6): Wiedergabe- und Aufnahmegeräte wie in der Systemsteuerung „Sound“
## (mmsys.cpl), Datenschutz-Schalter „Zugriff auf das Mikrofon“ (ms-settings:privacy-microphone) und ein Testanruf
## der Besprechungs-App. Das Mikrofon liefert Pegel an Windows auch dann, wenn Apps der Zugriff verwehrt ist –
## genau das unterscheidet Hardware- von Einstellungsfehlern. Ohne `OfficePC.audio` ist alles in Ordnung. Keine Koordinaten.

const WIEDERGABE := [["headset", "Headset (USB-Audio)"], ["monitor", "Lautsprecher (Monitor, HDMI)"]]
const AUFNAHME := [["headset", "Headset-Mikrofon (USB-Audio)"], ["webcam", "Mikrofon (Webcam, nicht angeschlossen)"]]

## Datenschutz: Apps dürfen auf das Mikrofon zugreifen
var mikro_zugriff := true
## Standardgerät für Aufnahme
var aufnahme := "headset"
## Standardgerät für Wiedergabe
var wiedergabe := "headset"


static func von(pc) -> PcAudio:
	if pc != null and "audio" in pc and pc.audio is PcAudio:
		return pc.audio
	return PcAudio.new()


static func name_von(liste: Array, id: String) -> String:
	for e in liste:
		if e[0] == id:
			return e[1]
	return id


## Pegel am Standard-Aufnahmegerät, wenn man ins Mikrofon spricht (0 … 100).
func pegel() -> int:
	return 62 if aufnahme == "headset" else 0


## Ergebnis eines Testanrufs: [ok, Text]
func testanruf() -> Array:
	if not mikro_zugriff:
		return [false, "Testanruf beendet. Ihre Aufnahme war stumm: Die App konnte kein Mikrofon verwenden.\nGeräteeinstellungen der App: Mikrofon „Keins“."]
	if aufnahme != "headset":
		return [false, "Testanruf beendet. Ihre Aufnahme war stumm: %s." % name_von(AUFNAHME, aufnahme)]
	if wiedergabe != "headset":
		return [true, "Testanruf beendet. Ihre Stimme kam aus den Monitorlautsprechern statt aus dem Headset."]
	return [true, "Testanruf beendet. Sie haben Ihre Aufnahme im Headset gehört: Mikrofon und Lautsprecher funktionieren."]
