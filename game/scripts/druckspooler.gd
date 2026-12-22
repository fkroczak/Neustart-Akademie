class_name Druckspooler
extends RefCounted
## Druckwarteschlange (Spooler) des Werkstatt-PCs für den Werkstatt-Laser (Auftrag 6.5). Wie unter Windows: Jeder
## Auftrag liegt als Spool-Datei in C:\Windows\System32\spool\PRINTERS; ein beschädigter Auftrag an erster Stelle
## blockiert alle folgenden und lässt sich nicht abbrechen („Fehler – Wird gelöscht“). Neustart von PC oder Dienst
## lädt die Dateien wieder. Lösung: Dienst beenden, Spool-Dateien löschen (nur bei beendetem Dienst), Dienst starten.
## Liegt an Drucker.spooler, sonst null. Keine Geometrie.

const ORDNER := "C:\\Windows\\System32\\spool\\PRINTERS"

var dienst_an := true
## Aufträge: {name, besitzer, seiten, status, defekt}
var auftraege: Array = []
var protokoll: Array = []


static func neu_mit_haenger() -> Druckspooler:
	var s := Druckspooler.new()
	s.auftraege = [
		{"name": "Rechnung RE-2026-1288.pdf", "besitzer": "werkstatt", "seiten": 2, "status": "Fehler – Wird gedruckt", "defekt": true},
		{"name": "Lieferschein LS-4471.pdf", "besitzer": "werkstatt", "seiten": 1, "status": "", "defekt": false},
		{"name": "Lieferschein LS-4472.pdf", "besitzer": "werkstatt", "seiten": 1, "status": "", "defekt": false},
	]
	return s


func blockiert() -> bool:
	return dienst_an and not auftraege.is_empty() and auftraege[0]["defekt"]


func status() -> String:
	if not dienst_an:
		return "Fehler – Druckwarteschlange-Dienst wird nicht ausgeführt"
	if blockiert():
		return "Fehler – Auftrag hängt"
	return ""


## Auftrag abbrechen: Beschädigte Aufträge bleiben als „Wird gelöscht“ stehen.
func abbrechen(i: int) -> void:
	if not dienst_an or i < 0 or i >= auftraege.size():
		return
	Game.add_time(5)
	var a: Dictionary = auftraege[i]
	if a["defekt"]:
		a["status"] = "Fehler – Wird gelöscht"
		_log("Auftrag abbrechen: %s bleibt hängen (Wird gelöscht)" % a["name"])
	else:
		auftraege.remove_at(i)
		_log("Auftrag abgebrochen: %s" % a["name"])


func dienst_setzen(an: bool) -> void:
	if an == dienst_an:
		return
	dienst_an = an
	Game.add_time(10)
	if an:
		# Beim Start liest der Dienst die Spool-Dateien wieder ein: der defekte Auftrag hängt erneut
		for a in auftraege:
			a["status"] = "Fehler – Wird gedruckt" if a["defekt"] else ""
	_log("Dienst Druckwarteschlange %s" % ("gestartet" if an else "beendet"))
	if Game.fall and Game.fall.has_method("spooler_dienst"):
		Game.fall.spooler_dienst(an)


## Spool-Dateien löschen; "" = gelöscht, sonst Fehlertext (Dienst hält die Dateien geöffnet).
func dateien_loeschen() -> String:
	Game.add_time(15)
	if auftraege.is_empty():
		return "%s\\*\nDie Datei wurde nicht gefunden." % ORDNER
	if dienst_an:
		_log("Spool-Dateien löschen: verweigert, Dienst läuft")
		return "%s\\00012.SHD\nDer Prozess kann nicht auf die Datei zugreifen, da sie von einem anderen Prozess verwendet wird." % ORDNER
	var n := auftraege.size()
	auftraege.clear()
	_log("Spool-Ordner geleert (%d Aufträge gelöscht)" % n)
	if Game.fall and Game.fall.has_method("spool_geleert"):
		Game.fall.spool_geleert(n)
	return ""


## PC-Neustart: Der Dienst startet neu und liest die Spool-Dateien wieder ein.
func pc_neustart() -> void:
	dienst_an = true
	for a in auftraege:
		a["status"] = "Fehler – Wird gedruckt" if a["defekt"] else ""


func _log(t: String) -> void:
	protokoll.append(t)
	if Game.fall:
		Game.fall.log_event(t)
