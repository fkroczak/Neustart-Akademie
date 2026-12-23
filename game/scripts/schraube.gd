class_name Schraube
extends Clickable
## Einzelne Schraube im Gaming-PC (Netzteil, Laufwerke, Slotblenden …). Lösen und Festziehen nur mit
## Schraubendreher: [E] lösen, [E] halten zum Festziehen – die Drehmomentanzeige steigt, im grünen Bereich
## loslassen. Zu früh losgelassen = „locker“: Durch Vibration im Betrieb und beim Tragen/Drehen fällt die
## Schraube nach und nach heraus. Zu weit = „überdreht“ (Gewinde angeknackst). Bis zum Anschlag (ab BRUCH):
## kleine M3/M2-Schrauben reißen ab (Stumpf steckt, nur mit Schraubenausdreher heraus), beim groben 6-32 rutscht
## der Bit aus dem Kreuzschlitz (Cam-out) und schrammt über das, was daneben liegt (Schadenskasse).
## Ersatz aus dem Schraubensortiment: Gewinde und Länge wählen – falsches Gewinde greift nicht, zu lange
## Schrauben stoßen innen an (Netzteil: Kurzschluss beim nächsten Einschalten).
## Koordinaten: lokale +Z zeigt aus der Oberfläche heraus (wie bei Ports), Kopf liegt bei z = 0 … HOEHE.

signal geaendert(s: Schraube)

const SOLL_VON := 0.55
const SOLL_BIS := 0.8
const ANSTIEG := 0.42        ## Anteil der Skala je Sekunde Halten (Echtzeit)
const LOCKER_FAELLT := 900.0 ## s Spielzeit Vibration (Betrieb, Bewegung), bis eine lockere Schraube herausfällt
const BRUCH := 0.93          ## ab hier: M3/M2 reißt ab, 6-32 rutscht ab
## Schraubensortiment: Auswahl beim Ersatz (Gewinde, Länge)
const SORTIMENT := ["6-32 UNC × 6 mm", "6-32 UNC × 12 mm", "M3 × 4 mm", "M3 × 10 mm"]
const PASSEND := {"6-32 UNC": "6-32 UNC × 6 mm", "M3": "M3 × 4 mm", "M2": "M3 × 4 mm"}

var bauteil := ""            ## z. B. "netzteil", "hdd", "ssd", "gpu"
var art := "M3"              ## Schraubentyp: "6-32 UNC" (Netzteil, Platten), "M3" (SSD, Mainboard), "M2" (M.2)
var zustand := "fest"        ## "fest", "locker", "lose" (herausgedreht), "fehlt" (herausgefallen), "abgebrochen"
var ueberdreht := false
var zu_lang := false         ## Ersatz aus dem Sortiment war zu lang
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
	return zustand in ["fest", "locker", "abgebrochen"]


func _prompt() -> String:
	match zustand:
		"fest":
			return "%s – fest · [E] lösen" % display_name
		"locker":
			return "%s – sitzt locker · [E] lösen" % display_name
		"fehlt":
			return "%s – fehlt · [E] Ersatz aus dem Sortiment wählen und festziehen (halten)" % display_name
		"abgebrochen":
			return "%s – Kopf abgerissen, Stumpf steckt · [E] mit Schraubenausdreher herausdrehen" % display_name
	return "%s – herausgedreht · [E] einsetzen und festziehen (halten, im grünen Bereich loslassen)" % display_name


func _ansicht() -> String:
	var s := "%s-Schraube mit Kreuzschlitz (PH2). " % art
	match art:
		"6-32 UNC":
			s += "Grobes Zollgewinde: Netzteil, 3,5\"-Platten, Slotblenden, Mainboard auf Abstandshaltern."
		"M3":
			s += "Metrisches Feingewinde: 2,5\"-Laufwerke."
		"M2":
			s += "Winzige M.2-Halteschraube – fällt gern ins Gehäuse."
	s += "\nZustand: %s%s%s" % [{"fest": "fest angezogen", "locker": "nur handfest – wird sich lockern", "lose": "herausgedreht", "fehlt": "fehlt",
		"abgebrochen": "Kopf abgerissen – Stumpf mit Schraubenausdreher (Linksausdreher) herausdrehen"}[zustand],
		", überdreht" if ueberdreht else "", ", zu lang (Ersatz aus dem Sortiment)" if zu_lang and ist_drin() else ""]
	return s


## [E]: festsitzende Schraube lösen, herausgedrehte festziehen (Halten startet die Drehmomentanzeige).
func benutzen() -> void:
	if not _darf():
		return
	if zustand == "abgebrochen":
		ausdrehen()
	elif ist_drin():
		loesen()
	elif zustand == "fehlt":
		_sortiment()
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
	zu_lang = false
	Game.add_time(8, "schrauben")
	# Ohne Magnetmatte rollt jede dritte Schraube weg (unter die Werkbank, ins Gehäuse)
	if Game.fall and not Game.fall.werkzeug.has("Magnetmatte") and randf() < 0.33:
		zustand = "fehlt"
		Game.msg("Die Schraube ist dir weggerollt – irgendwo unter die Werkbank. Eine Magnetmatte hätte das verhindert.")
		if Game.fall:
			Game.fall.log_event("Schraube beim Lösen verloren (%s), keine Magnetmatte benutzt" % bauteil)
	_aktualisieren()
	geaendert.emit(self)


## Abgerissene Schraube: Stumpf mit dem Linksausdreher herausdrehen (danach fehlt sie, Ersatz aus dem Sortiment).
func ausdrehen() -> void:
	if Game.fall and not Game.fall.werkzeug.has("Schraubenausdreher"):
		Game.msg("Der Kopf ist abgerissen, der Stumpf steckt im Gewinde. Dafür brauchst du den Schraubenausdreher (Schublade „Werkzeug“).")
		return
	zustand = "fehlt"
	Game.add_time(300, "schrauben")
	Game.msg("Stumpf angekörnt, Linksausdreher eingesetzt und vorsichtig herausgedreht. Jetzt eine neue Schraube aus dem Sortiment.")
	if Game.fall:
		Game.fall.log_event("Abgerissene Schraube mit Schraubenausdreher entfernt (%s)" % bauteil)
	_aktualisieren()
	geaendert.emit(self)


func _sortiment() -> void:
	if Game.fall and not Game.fall.werkzeug.has("Schraubensortiment"):
		Game.msg("Die Schraube fehlt. Ersatz gibt es im Schraubensortiment (Schublade „Kleinteile“) – auf Gewinde und Länge achten.")
		return
	if not Game.hud:
		return
	var opts: Array = []
	for e in SORTIMENT:
		opts.append([e, func():
			Game.hud.close_dialog()
			ersatz_waehlen(e)])
	opts.append(["Abbrechen", Game.hud.close_dialog])
	Game.hud.show_dialog("Schraubensortiment", "Welche Schraube für %s? Die alte war %s." % [PcSchrauben.NAMEN.get(bauteil, bauteil), art], opts)


## Ersatzschraube gewählt (Tests rufen das direkt auf). true = greift und ist angesetzt, der Anzug folgt.
func ersatz_waehlen(e: String) -> bool:
	Game.add_time(15, "schrauben")
	if not e.begins_with(art if art != "M2" else "M3"):
		Game.msg("%s greift nicht – falsches Gewinde für %s. Nie mit Gewalt: Das zerstört das Gewinde im Gehäuse." % [e, art])
		if Game.fall:
			Game.fall.log_event("Falsche Ersatzschraube probiert: %s statt %s" % [e, art])
		return false
	zu_lang = e != PASSEND[art]
	zustand = "lose"
	_aktualisieren()
	if Game.fall:
		Game.fall.log_event("Ersatzschraube aus dem Sortiment: %s (%s)" % [e, bauteil])
	Game.msg("Ersatzschraube (%s) angesetzt. Jetzt mit dem Schraubendreher festziehen." % e)
	return true


func _drehen_start() -> void:
	_drehen = true
	_wert = 0.0
	_aktualisieren()
	DrehmomentAnzeige.holen().zeigen("Festziehen: %s – im grünen Bereich %s loslassen" % [art, "Maustaste" if Feinarbeit.aktiv() else "[E]"], SOLL_VON, SOLL_BIS)


func _process(delta: float) -> void:
	if not _drehen:
		return
	# In der Feinarbeit-Ansicht wird mit gehaltener Maustaste angezogen
	if Input.is_action_pressed("interact") or (Feinarbeit.aktiv() and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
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
	Game.add_time(10, "schrauben")
	_vibration = 0.0
	if w < SOLL_VON:
		zustand = "locker"
		ueberdreht = false
		Game.msg("Schraube nur handfest – sie wird sich lösen.")
	elif w >= BRUCH and art != "6-32 UNC":
		zustand = "abgebrochen"
		ueberdreht = true
		Game.msg("Knack – der Kopf der %s-Schraube ist abgerissen! Der Stumpf steckt im Gewinde." % art)
		if Game.fall:
			Game.fall.log_event("Schraube abgerissen (%s) – viel zu fest angezogen" % bauteil)
	else:
		zustand = "fest"
		ueberdreht = w > SOLL_BIS
		if w >= BRUCH:
			Game.msg("Der Bit rutscht aus dem Kreuzschlitz und schrammt ab!")
			_panne("abgerutscht")
		else:
			Game.msg("Zu fest angezogen – das Gewinde hat geknackt." if ueberdreht else "Schraube fest.")
	if zu_lang and ist_drin():
		_panne("zu_lang")
	_aktualisieren()
	geaendert.emit(self)


func _panne(was: String) -> void:
	var p := get_parent()
	if p and p.has_method("panne"):
		p.panne(self, was)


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
	_kopf.visible = ist_drin() or _drehen
	_kopf.position.z = 0.0018 if zustand == "locker" else (-0.0012 if zustand == "abgebrochen" else 0.0)
