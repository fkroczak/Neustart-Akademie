class_name Annahmeprotokoll
extends RefCounted
## Annahmeprotokoll mit Fotos der Vorschäden. Laufkunden (Tagesaufträge, Freies Spiel) bringen ihr Gerät
## gelegentlich mit Kratzern, Dellen oder fehlenden Teilen. Wer sie bei der Annahme mit dem Kunden ansieht und
## fotografiert, ist bei der Übergabe abgesichert. Sonst sieht der Kunde den Schaden erst bei der Abholung und
## unterstellt ihn der Werkstatt: Kulanz aus der Werkstattkasse und Punktabzug.
## Sichtbar am Gerät als Markierung auf dem Gehäusedeckel (lokal am PC, y = Oberkante).

const VORSCHAEDEN := [
	{"teil": "Gehäusedeckel", "text": "Kratzer, etwa 6 cm lang, quer über den Deckel", "euro": 25},
	{"teil": "Frontblende", "text": "Delle und Lackabplatzer an der Ecke", "euro": 35},
	{"teil": "Gehäusefuß", "text": "ein Gummifuß fehlt, Gehäuse kippelt", "euro": 8},
]
const QUOTE := 0.35

static var zufall := true             ## Tests schalten den Zufall ab
static var erzwingen: Dictionary = {} ## Tests: diesen Vorschaden setzen
static var _fall_id := -1
static var _vorschaden: Dictionary = {}
static var fotografiert := false


## Vorschaden des aktuellen Geräts ({} = keiner). Wird je Fall einmal ausgewürfelt (nur Laufkunden).
static func vorschaden() -> Dictionary:
	var id: int = Game.fall.get_instance_id() if Game.fall else 0
	if id != _fall_id:
		_fall_id = id
		fotografiert = false
		_vorschaden = {}
		if not erzwingen.is_empty():
			_vorschaden = erzwingen
		elif zufall and (FreiesSpiel.aktiv() or not Game.tagesauftrag.is_empty()) and randf() < QUOTE:
			_vorschaden = VORSCHAEDEN[randi() % VORSCHAEDEN.size()]
		_zeigen()
	return _vorschaden


static func _zeigen() -> void:
	if _vorschaden.is_empty() or not Game.pc:
		return
	var pc: Node3D = Game.pc
	var h: float = pc.GH if pc is GamingPC else OfficePC.H
	var m := Build.box(pc, Vector3(0.004, 0.0006, 0.06), Vector3(0.03, h + 0.0003, -0.05), Color(0.78, 0.78, 0.8))
	m.rotation_degrees.y = 25
	m.name = "Vorschaden"


## Bei der Annahme: Gerät mit dem Kunden ansehen und fotografieren. Rückgabe: Notiz für das Gespräch.
static func fotografieren(fall) -> String:
	vorschaden()
	fotografiert = true
	fall.add_time(60)
	if _vorschaden.is_empty():
		fall.log_event("Annahmeprotokoll: Gerät rundum fotografiert, keine Vorschäden")
		return "Gerät rundum fotografiert: keine sichtbaren Vorschäden. Der Kunde zeichnet das Protokoll ab."
	fall.log_event("Annahmeprotokoll: Vorschaden fotografiert – %s: %s" % [_vorschaden["teil"], _vorschaden["text"]])
	return "Vorschaden fotografiert und vom Kunden abgezeichnet: %s – %s." % [_vorschaden["teil"], _vorschaden["text"]]


## Bei der Übergabe: Vorschaden ohne Foto = Reklamation. Rückgabe: true, wenn reklamiert wurde.
static func abrechnen(fall) -> bool:
	vorschaden()
	if _vorschaden.is_empty() or fotografiert:
		return false
	fall.malus.append([-10, "Vorschaden nicht protokolliert: Der Kunde reklamiert „%s – %s“ als Werkstattschaden, Kulanz %d € aus der Werkstattkasse" % [
		_vorschaden["teil"], _vorschaden["text"], _vorschaden["euro"]]])
	Tagesauftraege.einzahlen(-int(_vorschaden["euro"]))
	fall.log_event("Kunde reklamiert Vorschaden (%s) – nicht im Annahmeprotokoll" % _vorschaden["teil"])
	return true
