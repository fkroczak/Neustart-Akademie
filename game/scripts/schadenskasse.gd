class_name Schadenskasse
extends RefCounted
## Selbst verursachte Schäden im laufenden Auftrag (ESD-Entladung, abgerutschter Schraubendreher, abgebrochene
## Schraube, überdrehtes Gewinde, verbogene CPU-Pins …). Bei der Übergabe bezahlt die Werkstatt sie aus der
## Werkstattkasse; wer den Schaden dem Kunden offen sagt, verliert weniger Punkte als wer ihn verschweigt.
## Keine Geometrie; Einträge gelten für den aktuellen Fall (Game.fall).

static var _eintraege: Array = []
static var _fall_id := 0


## Schaden melden: teil = Anzeigename, ursache = kurzer Satz, euro = Kosten für Ersatz/Reparatur.
## Rückgabe: Nummer des Eintrags (für aendern()).
static func melden(teil: String, ursache: String, euro: int) -> int:
	_pruefen()
	_eintraege.append({"teil": teil, "ursache": ursache, "euro": euro})
	if Game.fall:
		Game.fall.log_event("Schaden verursacht: %s (%s), %d €" % [teil, ursache, euro])
	return _eintraege.size() - 1


## Eintrag nachträglich ändern (z. B. Schaden selbst behoben: bleibt ein Vorfall, kostet aber weniger).
static func aendern(i: int, ursache: String, euro: int) -> void:
	_pruefen()
	if i >= 0 and i < _eintraege.size():
		_eintraege[i]["ursache"] = ursache
		_eintraege[i]["euro"] = euro


static func eintraege() -> Array:
	_pruefen()
	return _eintraege


static func summe() -> int:
	var s := 0
	for e in eintraege():
		s += int(e["euro"])
	return s


static func zuruecksetzen() -> void:
	_eintraege = []
	_fall_id = Game.fall.get_instance_id() if Game.fall else 0


## Bei der Übergabe: Kosten aus der Werkstattkasse, Abzug je nach Ehrlichkeit. Rückgabe: Anzahl Schäden.
static func abrechnen(fall, ehrlich: bool) -> int:
	var l := eintraege()
	if l.is_empty():
		return 0
	for e in l:
		fall.malus.append([-5 if ehrlich else -15, "%s: %s – %s (%d € aus der Werkstattkasse)%s" % [
			"Schaden gemeldet" if ehrlich else "Schaden verschwiegen", e["teil"], e["ursache"], e["euro"],
			"" if ehrlich else ". Der Kunde hat es später selbst bemerkt"]])
	Tagesauftraege.einzahlen(-summe())
	return l.size()


static func _pruefen() -> void:
	var id: int = Game.fall.get_instance_id() if Game.fall else 0
	if id != _fall_id:
		_eintraege = []
		_fall_id = id
