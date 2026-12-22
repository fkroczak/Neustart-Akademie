class_name Schraube
extends Clickable
## Einzelne Schraube im Gaming-PC (Netzteil, Laufwerke, Slotblenden …). Lösen und Festziehen nur mit
## Schraubendreher: [E] lösen, [E] halten zum Festziehen – die Drehmomentanzeige steigt, im grünen Bereich
## loslassen. Zu früh losgelassen = „locker“: Durch Vibration im Betrieb und beim Tragen/Drehen fällt die
## Schraube nach und nach heraus. Zu weit = „überdreht“ (Gewinde/Kopf gefährdet, Folgen in späteren Pannen).
## Koordinaten: lokale +Z zeigt aus der Oberfläche heraus (wie bei Ports), Kopf liegt bei z = 0 … HOEHE.

signal geaendert(s: Schraube)

const SOLL_VON := 0.55
const SOLL_BIS := 0.8
const ANSTIEG := 0.42        ## Anteil der Skala je Sekunde Halten (Echtzeit)
const LOCKER_FAELLT := 900.0 ## s Spielzeit Vibration (Betrieb, Bewegung), bis eine lockere Schraube herausfällt

var bauteil := ""            ## z. B. "netzteil", "hdd", "ssd", "gpu"
var art := "M3"              ## Schraubentyp: "6-32 UNC" (Netzteil, Platten), "M3" (SSD, Mainboard), "M2" (M.2)
var zustand := "fest"        ## "fest", "locker", "lose" (herausgedreht), "fehlt" (herausgefallen)
var ueberdreht := false
var _kopf: Node3D
var _drehen := false
var _wert := 0.0
var _vibration := 0.0


func baue(bauteil_: String, art_: String, r := 0.0028) -> Schraube:
	bauteil = bauteil_
	art = art_
	display_name = "Schraube (%s, %s)" % [art, bauteil]
	_kopf = Node3D.new()
	add_child(_kopf)
	var stahl := Color(0.62, 0.63, 0.66)
	var k := Build.cylinder(_kopf, r, 0.0018, Vector3(0, 0, 0.0009), stahl, true)
	k.name = "Kopf"
	# Kreuzschlitz (PH2)
	Build.box(_kopf, Vector3(r * 1.3, r * 0.28, 0.0006), Vector3(0, 0, 0.0018), Color(0.15, 0.15, 0.16))
	Build.box(_kopf, Vector3(r * 0.28, r * 1.3, 0.0006), Vector3(0, 0, 0.0018), Color(0.15, 0.15, 0.16))
	Build.collider(self, Vector3(r * 4, r * 4, 0.012), Vector3(0, 0, 0.004))
	prompt_cb = func(_p): return _prompt()
	on_interact = func(_p): benutzen()
	inspect_cb = func(): return _ansicht()
	_aktualisieren()
	return self


func ist_drin() -> bool:
	return zustand in ["fest", "locker"]


func _prompt() -> String:
	match zustand:
		"fest":
			return "%s – fest · [E] lösen" % display_name
		"locker":
			return "%s – sitzt locker · [E] lösen" % display_name
		"fehlt":
			return "%s – fehlt (herausgefallen) · [E] neue einsetzen und festziehen (halten)" % display_name
	return "%s – herausgedreht · [E] einsetzen und festziehen (halten, im grünen Bereich loslassen)" % display_name


func _ansicht() -> String:
	var s := "%s-Schraube mit Kreuzschlitz (PH2). " % art
	match art:
		"6-32 UNC":
			s += "Grobes Zollgewinde: Netzteil, 3,5\"-Platten, Slotblenden."
		"M3":
			s += "Metrisches Feingewinde: 2,5\"-Laufwerke, Mainboard auf Abstandshaltern."
		"M2":
			s += "Winzige M.2-Halteschraube – fällt gern ins Gehäuse."
	s += "\nZustand: %s%s" % [{"fest": "fest angezogen", "locker": "nur handfest – wird sich lockern", "lose": "herausgedreht", "fehlt": "fehlt"}[zustand], ", überdreht" if ueberdreht else ""]
	return s


## [E]: festsitzende Schraube lösen, herausgedrehte festziehen (Halten startet die Drehmomentanzeige).
func benutzen() -> void:
	if not _darf():
		return
	if ist_drin():
		loesen()
	else:
		_drehen_start()


func _darf() -> bool:
	if Game.fall and not Game.fall.werkzeug.has("Schraubendreher"):
		Game.msg("Dafür brauchst du einen Schraubendreher (Schublade „Werkzeug“).")
		return false
	return true


func loesen() -> void:
	zustand = "lose"
	ueberdreht = false
	Game.add_time(8)
	# Ohne Magnetmatte rollt jede dritte Schraube weg (unter die Werkbank, ins Gehäuse)
	if Game.fall and not Game.fall.werkzeug.has("Magnetmatte") and randf() < 0.33:
		zustand = "fehlt"
		Game.msg("Die Schraube ist dir weggerollt – irgendwo unter die Werkbank. Eine Magnetmatte hätte das verhindert.")
		if Game.fall:
			Game.fall.log_event("Schraube beim Lösen verloren (%s), keine Magnetmatte benutzt" % bauteil)
	_aktualisieren()
	geaendert.emit(self)


func _drehen_start() -> void:
	if zustand == "fehlt" and Game.fall and not Game.fall.werkzeug.has("Schraubensortiment"):
		Game.msg("Die Schraube fehlt. Ersatz gibt es im Schraubensortiment (Schublade „Kleinteile“) – auf das richtige Gewinde achten: %s." % art)
		return
	_drehen = true
	_wert = 0.0
	DrehmomentAnzeige.holen().zeigen("Festziehen: %s – im grünen Bereich [E] loslassen" % art, SOLL_VON, SOLL_BIS)


func _process(delta: float) -> void:
	if not _drehen:
		return
	if Input.is_action_pressed("interact"):
		_wert = minf(_wert + delta * ANSTIEG, 1.0)
		DrehmomentAnzeige.holen().setzen(_wert)
		if _wert >= 1.0:
			anziehen(_wert)
	else:
		anziehen(_wert)


## Beendet den Anzug mit dem Anteil w der Skala (Tests rufen das direkt auf).
func anziehen(w: float) -> void:
	_drehen = false
	if Game.hud:
		DrehmomentAnzeige.holen().verbergen()
	Game.add_time(10)
	_vibration = 0.0
	if w < SOLL_VON:
		zustand = "locker"
		ueberdreht = false
		Game.msg("Schraube nur handfest – sie wird sich lösen.")
	else:
		zustand = "fest"
		ueberdreht = w > SOLL_BIS
		Game.msg("Zu fest angezogen – das Gewinde hat geknackt." if ueberdreht else "Schraube fest.")
	_aktualisieren()
	geaendert.emit(self)


## Vibration (Betrieb, Tragen, Drehen): lockere Schrauben fallen nach einiger Zeit heraus. true = herausgefallen.
func ruetteln(sek: float) -> bool:
	if zustand != "locker":
		return false
	_vibration += sek
	if _vibration < LOCKER_FAELLT:
		return false
	zustand = "fehlt"
	_aktualisieren()
	geaendert.emit(self)
	return true


func _aktualisieren() -> void:
	if not _kopf:
		return
	_kopf.visible = ist_drin()
	_kopf.position.z = 0.0018 if zustand == "locker" else 0.0
