class_name Adware
extends RefCounted
## Unerwünschte Software auf dem Gaming-PC (Auftrag 3.8): Mit einem „kostenlosen PDF-Konverter“ kamen als
## Beipack eine Such-Toolbar und ein Treiber-Updater (PUA, potenziell unerwünschte Anwendungen). Folgen:
## Werbefenster auf dem Desktop, Einträge im Autostart. Deinstallieren über „Programme und Features“ entfernt
## die Programme, der Aktualisierungsdienst der Toolbar bleibt aber im Autostart zurück, bis man ihn
## deaktiviert oder die Fenster-Sicherheit ihn bei der Überprüfung entfernt. Keine Geometrie, keine Koordinaten.

const TOOLBAR := "Suchturbo Toolbar"
const BOOSTER := "Treiber-Booster Pro"
const KONVERTER := "PDF-Konverter Free"
const PUA := [
	[TOOLBAR, "Suchturbo Media", "28.11.2026", "38,2 MB"],
	[BOOSTER, "Boostware", "28.11.2026", "112 MB"],
	[KONVERTER, "FreeSoft Bundle", "28.11.2026", "54,6 MB"],
]
const REST := "SuchturboUpdate"
const WERBUNG := [
	"Ihr PC ist 87 % langsamer als andere! Jetzt mit Treiber-Booster Pro beschleunigen.",
	"Sie haben gewonnen! Klicken Sie hier, um Ihren Preis abzuholen.",
	"Achtung: 14 veraltete Treiber gefunden. Jetzt Vollversion kaufen.",
	"Suchturbo empfiehlt: Die besten Angebote des Tages!",
]
const ABSTAND := 45.0          ## s Spielzeit zwischen zwei Werbefenstern
const MAX_OFFEN := 3

var pc
var os                          ## FensterOS, sobald der Desktop einmal lief
var rest_aktiv := true          ## Aktualisierungsdienst der Toolbar startet mit
var rest_entfernt := false      ## von der Fenster-Sicherheit entfernt
var autostart: Array = [        ## [Name, Herausgeber, Status, Startauswirkung]
	[REST, "Suchturbo Media", "Aktiviert", "Hoch"],
	[BOOSTER, "Boostware", "Aktiviert", "Hoch"],
	["Kronwerk Tools", "Kronwerk", "Aktiviert", "Niedrig"],
]
var werbung_gesehen := 0
var scans: Array = []           ## Ergebnisse: [Anzahl Funde, Zeit]
var _t := 0.0
var _nr := 0


static func neu(pc_) -> Adware:
	var a := Adware.new()
	a.pc = pc_
	pc_.os_started.connect(a.os_gestartet)
	return a


## Programme in die Liste von Fenster OS eintragen (einmal pro Fall, die Liste gehört zum Fenster OS).
func eintragen(os_) -> void:
	if os == os_:
		return
	os = os_
	for p in PUA:
		if not os.programme.any(func(q): return q[0] == p[0]):
			os.programme.append(p.duplicate())


func installiert(name_: String) -> bool:
	return os != null and os.programme.any(func(q): return q[0] == name_)


func programme_weg() -> bool:
	if os == null:
		return false
	for p in PUA:
		if installiert(p[0]):
			return false
	return true


## Noch etwas aktiv, das Werbung zeigt: die Toolbar selbst oder ihr Aktualisierungsdienst im Autostart.
func aktiv() -> bool:
	if os == null:
		return true
	return installiert(TOOLBAR) or (rest_aktiv and not rest_entfernt)


func sauber() -> bool:
	return programme_weg() and not aktiv()


## Programm wurde über „Programme und Features“ deinstalliert.
func deinstalliert(name_: String) -> void:
	if name_ == BOOSTER:
		autostart = autostart.filter(func(a): return a[0] != BOOSTER)


## Autostart-Eintrag deaktivieren (Task-Manager > Autostart-Apps).
func autostart_deaktivieren(name_: String) -> void:
	for a in autostart:
		if a[0] == name_:
			a[2] = "Deaktiviert"
	if name_ == REST:
		rest_aktiv = false
	if Game.fall:
		Game.fall.log_event("Autostart deaktiviert: %s" % name_)


## Funde der Schnellüberprüfung: [Name, Kategorie].
func funde() -> Array:
	var f: Array = []
	if installiert(TOOLBAR):
		f.append(["PUA: Suchturbo Toolbar", "Potenziell unerwünschte App"])
	if installiert(BOOSTER):
		f.append(["PUA: Treiber-Booster Pro", "Potenziell unerwünschte App"])
	if installiert(KONVERTER):
		f.append(["PUA: Bundler FreeSoft", "Potenziell unerwünschte App"])
	if not rest_entfernt and (rest_aktiv or installiert(TOOLBAR)):
		f.append(["PUA: SuchturboUpdate.exe (Autostart)", "Potenziell unerwünschte App"])
	return f


func scan_ergebnis() -> Array:
	var f := funde()
	scans.append([f.size(), Game.fall.game_time if Game.fall else 0.0])
	if Game.fall:
		Game.fall.log_event("Fenster-Sicherheit: Schnellüberprüfung – %s" % ("keine Bedrohungen" if f.is_empty() else "%d Funde" % f.size()))
	return f


## „Aktionen starten“: entfernt Reste ohne Deinstallationsprogramm (den Aktualisierungsdienst).
## Installierte Programme bleiben – die deinstalliert man selbst über „Programme und Features“.
func aktionen_starten() -> String:
	var t := ""
	if not rest_entfernt and (rest_aktiv or installiert(TOOLBAR)):
		rest_entfernt = true
		autostart = autostart.filter(func(a): return a[0] != REST)
		t = "SuchturboUpdate.exe wurde entfernt (in Quarantäne verschoben)."
		if Game.fall:
			Game.fall.log_event("Fenster-Sicherheit: SuchturboUpdate.exe in Quarantäne")
	var rest := programme_weg()
	if not rest:
		t += ("\n\n" if t != "" else "") + "Installierte Apps bitte über „Programme und Features“ (appwiz.cpl) deinstallieren."
	return t if t != "" else "Keine Aktionen erforderlich."


## Werbefenster, solange etwas aktiv ist und Fenster OS läuft.
func zeit(delta: float, os_) -> void:
	eintragen(os_)
	if not aktiv() or pc.state != OfficePC.S.RUNNING or pc.bsod or pc.winre != null or pc.von_stick:
		_t = 0.0
		return
	_t += delta
	if _t < ABSTAND:
		return
	_t = 0.0
	if os.offene_fenster().count("werbung") >= MAX_OFFEN:
		return
	var w: FensterOSFenster = os.meldung("Suchturbo", WERBUNG[_nr % WERBUNG.size()], "warnung")
	w.id = "werbung"
	_nr += 1
	werbung_gesehen += 1
	if werbung_gesehen == 1 and Game.fall:
		Game.fall.log_event("Werbefenster „Suchturbo“ auf dem Desktop")


func os_gestartet() -> void:
	_t = ABSTAND - 10.0   # kurz nach der Anmeldung meldet sich die Werbung
