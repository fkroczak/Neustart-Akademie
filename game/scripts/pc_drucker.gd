class_name PcDrucker
extends RefCounted
## Drucker eines PCs in Fenster OS (6.14): installierte Drucker, Standarddrucker und die Einstellung „Fenster
## verwaltet meinen Standarddrucker“ (ist sie an, wird der zuletzt benutzte Drucker zum Standard – wie unter
## Windows). `drucken(ziel)` druckt an den angegebenen bzw. den Standarddrucker: PDF-Drucker fragt nach einem
## Speicherort, der Werkstatt-Laser legt die Seite ins Ausgabefach (`Game.net.drucker`). Hängt an
## `OfficePC.drucker_cfg` (sonst Standardwerte). Fall-Hooks `pc_gedruckt(ziel, ok)`, `drucker_einstellung()`.
## Keine Koordinaten.

const LASER := "Werkstatt-Laser"
const PDF := "Fenster PDF-Drucker"
const FAX := "Fax"

var liste: Array = [LASER, PDF, FAX]
var standard := LASER
var auto := false   ## „Fenster verwaltet meinen Standarddrucker“


static func von(pc) -> PcDrucker:
	if pc != null and "drucker_cfg" in pc:
		if not pc.drucker_cfg is PcDrucker:
			pc.drucker_cfg = PcDrucker.new()
		return pc.drucker_cfg
	return PcDrucker.new()


## Druckt ein Dokument; ziel "" = Standarddrucker. Rückgabe: Meldung wie am Bildschirm.
func drucken(ziel := "", dokument := "Angebot Weber.docx") -> String:
	var z := ziel if ziel != "" else standard
	Game.add_time(Peripherie.eingabe_zeit(15))
	var t := ""
	var ok := false
	match z:
		PDF:
			t = "„Druckausgabe speichern unter“: %s.pdf – das Dokument wurde als PDF-Datei gespeichert, nicht auf Papier gedruckt." % dokument.get_basename()
		FAX:
			t = "Fax: Kein Faxmodem gefunden. Der Auftrag wurde abgebrochen."
		LASER:
			var dr: Drucker = Game.net.drucker if Game.net else null
			ok = dr != null and dr.erreichbar(dr.anschluss)
			if ok:
				dr.seiten += 1
				dr.ausgabe.push_front("„%s“, 1 Seite, sauber gedruckt." % dokument)
				t = "%s wurde an %s gesendet." % [dokument, LASER]
			else:
				t = "Fehler beim Drucken: %s antwortet nicht." % LASER
	if auto and z in liste:
		standard = z   # zuletzt benutzter Drucker wird Standard
	if Game.fall:
		Game.fall.log_event("Gedruckt an %s: %s" % [z, "ok" if ok or z == PDF else "Fehler"])
		if Game.fall.has_method("pc_gedruckt"):
			Game.fall.pc_gedruckt(z, ok)
	return t


func standard_setzen(name_: String) -> void:
	if not name_ in liste or auto or standard == name_:
		return
	standard = name_
	Game.add_time(5)
	_melden("Standarddrucker: " + name_)


func auto_setzen(an: bool) -> void:
	if auto == an:
		return
	auto = an
	Game.add_time(5)
	_melden("Fenster verwaltet meinen Standarddrucker: %s" % ("Ein" if an else "Aus"))


func entfernen(name_: String) -> void:
	if not name_ in liste:
		return
	liste.erase(name_)
	if standard == name_:
		standard = liste[0] if not liste.is_empty() else ""
	Game.add_time(10)
	_melden("Drucker entfernt: " + name_)


func _melden(t: String) -> void:
	if Game.fall:
		Game.fall.log_event(t)
		if Game.fall.has_method("drucker_einstellung"):
			Game.fall.drucker_einstellung(t)
