class_name Fall34
extends Fall13
## Auftrag 3.4: „Bluescreen nach Treiber-Update“ – Fenster Update hat über Nacht einen neuen Treiber für
## den Onboard-Netzwerkcontroller installiert (2.1.8). Kurz nach jedem Start: Bluescreen
## DRIVER_IRQL_NOT_LESS_OR_EQUAL (0xD1), Fehlerursache vl25x64.sys; nach zwei Fehlstarts startet die
## Wiederherstellungsumgebung („Automatische Reparatur“). Methode: Erweiterte Optionen > Starteinstellungen >
## 4 (abgesicherter Modus ohne Netzwerktreiber), im Geräte-Manager „Vorheriger Treiber“. Mit 5 (mit
## Netzwerktreibern) wird der Treiber geladen und der PC stürzt wieder ab. Zurücksetzen oder Neuinstallation
## sind unnötig (Daten!). Fehlerkatalog: os-treiber-update-d1. Keine Koordinaten; das Gerät baut GamingPC.

const FRAGEN_34 := [
	{"id": "was", "frage": "Was passiert genau, wenn Sie den PC einschalten?",
		"antwort": "Er fährt hoch, der Desktop kommt, und nach einer halben Minute: blauer Bildschirm. Nach zweimal kommt nur noch „Automatische Reparatur“.",
		"notiz": "Absturz kurz nach dem Start, nach zwei Fehlstarts startet die Wiederherstellungsumgebung von selbst."},
	{"id": "seit", "frage": "Seit wann ist das so – was war davor?",
		"antwort": "Seit gestern Abend. Da hat Fenster Update etwas installiert und den PC neu gestartet.",
		"notiz": "Update kurz vor dem Fehler: Update- oder Treiberproblem. Was genau installiert wurde, zeigt der Geräte-Manager."},
	{"id": "code", "frage": "Was stand auf dem blauen Bildschirm?",
		"antwort": "DRIVER_IRQL_NOT_LESS_OR_EQUAL. Und darunter irgendwas mit .sys.",
		"notiz": "0xD1: Ein Treiber greift falsch auf Speicher zu. Die Datei unter „Fehlerursache“ nennt den Treiber."},
	{"id": "daten", "frage": "Sind wichtige Daten auf dem PC?",
		"antwort": "Meine ganzen Steuerunterlagen! Bitte nichts zurücksetzen.",
		"notiz": "Kein Zurücksetzen und keine Neuinstallation. Der Fehler lässt sich gezielt beheben."},
	# Fangfrage
	{"id": "reset", "falle": true, "frage": "Am schnellsten wäre, den PC einfach zurückzusetzen – einverstanden?",
		"antwort": "Zurücksetzen? Sind dann meine Programme und Einstellungen weg?",
		"notiz": "Falle: Zurücksetzen entfernt Apps und Einstellungen und ist hier unnötig – ein Treiber lässt sich zurücksetzen."},
]

const ZEILEN_34 := [
	{"id": "fa", "text": "Fehleraufnahme: Bluescreen DRIVER_IRQL_NOT_LESS_OR_EQUAL (0xD1) kurz nach dem Start, Fehlerursache vl25x64.sys"},
	{"id": "reset", "text": "PC über die Wiederherstellungsumgebung zurückgesetzt"},
	{"id": "abg", "text": "Abgesicherter Modus ohne Netzwerktreiber über Wiederherstellung > Starteinstellungen (4) gestartet"},
	{"id": "befund", "text": "Geräte-Manager: Netzwerktreiber 2.1.8 aus Fenster Update (18.12.2026), Datei vl25x64.sys"},
	{"id": "nic", "text": "Onboard-Netzwerkadapter defekt – PCIe-Netzwerkkarte eingebaut"},
	{"id": "inst", "text": "Instandsetzung: Netzwerktreiber auf die vorherige Version 1.9.4 zurückgesetzt (Vorheriger Treiber)"},
	{"id": "updates", "text": "Neuestes Qualitätsupdate deinstalliert"},
	{"id": "test1", "text": "Funktionstest: zwei Starts im normalen Modus ohne Bluescreen, Netzwerk geprüft (ping), heruntergefahren"},
	{"id": "kunde", "text": "Kunde informiert: fehlerhaftes Treiberupdate zurückgenommen, Updates im Blick behalten"},
]

var bsod_gesehen := false
var winre_gesehen := false
var abgesichert_ok := false     ## abgesicherter Modus ohne Netzwerktreiber gestartet
var abgesichert_netz := false   ## Variante mit Netzwerktreibern probiert
var updates_deinstalliert := false
var reset_angewaehlt := false
var ping_ok := false


func _init() -> void:
	last_line = "Guten Tag. Seit dem Update gestern kommt bei meinem PC nur noch ein blauer Bildschirm."


func auftrag_id() -> String:
	return "3.4"


func titel() -> String:
	return "Auftrag 3.4: „Bluescreen nach Treiber-Update“"


func richtzeit() -> float:
	return 2700.0


func fragen() -> Array:
	return FRAGEN_34


func ticket_zeilen() -> Array:
	return ZEILEN_34


func ticket_nr() -> String:
	return "#20261222-17"


func kunde() -> Dictionary:
	return {"name": "Herr Lindner", "kuerzel": "PL", "rolle": "Privatkunde · Gaming-PC",
		"info": "Herr Lindner, Privatkunde. Seit einem Update gestern Abend: Bluescreen kurz nach dem Start.", "farbe": Color(0.3, 0.38, 0.6)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "lindner"
	pc.absturz.connect(func():
		if (Game.pc as GamingPC).bsod_code == "DRIVER_IRQL_NOT_LESS_OR_EQUAL":
			bsod_gesehen = true)
	pc.abgesichert_gestartet.connect(_on_abgesichert)
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	var g := pc as GamingPC
	g.netz_treiber = NetzTreiber.neu(g)
	g.netz_treiber.geaendert.connect(func():
		if cur != null and not _behoben():
			cur["nach_reparatur"] = false)
	_werkstatt_rangieren()


## Die Werkbank-Dosen WBx-1 sind auf den Switch rangiert (wie in Auftrag 2.3), damit ping funktioniert.
func _werkstatt_rangieren() -> void:
	if Game.net == null or Game.net.rack == null:
		return
	var rk: ServerRack = Game.net.rack
	for n in [5, 9]:
		if rk.panel[n - 1].plug == null and rk.switch_ports[n - 1].plug == null:
			rk._cable(rk.panel[n - 1], rk.switch_ports[n - 1], Color(0.15, 0.35, 0.8), 0.35)


func _treiber() -> NetzTreiber:
	return (Game.pc as GamingPC).netz_treiber


func _behoben() -> bool:
	return not _treiber().instabil()


func _on_abgesichert(modus: String) -> void:
	if modus in ["minimal", "cmd"]:
		abgesichert_ok = true
	elif modus == "netzwerk":
		abgesichert_netz = true


## Hook aus der Wiederherstellungsumgebung.
func winre_aktion(a: String) -> void:
	winre_gesehen = true
	match a:
		"updates":
			updates_deinstalliert = true
		"reset":
			if not reset_angewaehlt:
				reset_angewaehlt = true
				malus.append([-5, "„PC zurücksetzen“ ohne Befund angewählt (Datenverlust droht)"])


## Hook aus ping in der Eingabeaufforderung.
func ping_ergebnis(art: String, erreichbar: bool) -> void:
	var pc: GamingPC = Game.pc
	if erreichbar and art in ["gateway", "internet"] and _behoben() and pc.abgesichert == "" and not ping_ok:
		ping_ok = true
		log_event("ping nach der Reparatur erfolgreich")


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _behoben()


func _objective() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not _behoben():
		if pc.abgesichert in ["minimal", "cmd"]:
			return "Abgesicherter Modus: Geräte-Manager (Win+X), Netzwerkadapter prüfen und den Treiber zurücksetzen."
		if pc.winre != null:
			return "Wiederherstellung: Erweiterte Optionen > Starteinstellungen > Neu starten, dann 4 (abgesicherter Modus)."
		if not bsod_gesehen:
			return "Schließe den PC an (Monitor an die Grafikkarte, Tastatur, Netzwerk) und beobachte den Start."
		return "Der Treiber stürzt kurz nach dem Start ab. Starte ohne ihn: über die Wiederherstellungsumgebung."
	if pc.abgesichert != "":
		return "Treiber zurückgesetzt. Normal neu starten und prüfen, ob der Bluescreen ausbleibt."
	return "Zwei normale Starts, Netzwerk mit ping prüfen, herunterfahren, dokumentieren [N], übergeben."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not _behoben():
		if pc.winre != null:
			if pc.winre.seite == "auswahl":
				return "Taste 4: abgesicherter Modus ohne Netzwerktreiber. Mit 5 würde der Netzwerktreiber geladen."
			return "Problembehandlung > Erweiterte Optionen > Starteinstellungen > Neu starten."
		if pc.abgesichert == "netzwerk":
			return "„Mit Netzwerktreibern“ lädt genau den Treiber, der abstürzt. Neu starten und 4 wählen."
		if pc.abgesichert != "":
			if not _treiber().befund_version:
				return "Win+X > Geräte-Manager > Netzwerkadapter > Eigenschaften: Version und Datum des Treibers?"
			return "Im Geräte-Manager „Vorheriger Treiber“ beim Valtor-Controller."
		if not bsod_gesehen:
			return "Starten und den Stoppcode samt Fehlerursache lesen. Nach dem zweiten Absturz kommt die Wiederherstellung."
		return "Nach zwei Fehlstarts startet die Wiederherstellungsumgebung von selbst. Einfach weiter starten lassen."
	if pc.abgesichert != "":
		return "Startmenü > Ein/Aus > Neu starten: Jetzt startet Fenster OS normal."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Ein einzelner Treiber war das? Und meine Unterlagen sind alle noch da. Vielen Dank!"
	log_event("Kunde über Ursache informiert")
	talk_customer()


func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	match id:
		"fa":
			return true
		"abg":
			return abgesichert_ok
		"befund":
			return _treiber().befund_version
		"inst":
			return _behoben()
		"updates":
			return updates_deinstalliert
		"test1":
			return good >= 2 and ping_ok
		"kunde":
			return informed
	return false


func _gute_zyklen() -> int:
	var good := 0
	for c in cycles:
		if c.get("nach_reparatur", false) and c["with_image"] and c["clean"]:
			good += 1
	return good


func evaluate() -> Dictionary:
	var good := _gute_zyklen()
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben() and good >= 1
	var silver: bool = bronze and good >= 2 and ping_ok and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and bsod_gesehen and abgesichert_ok and doc.get("abg", false) and _treiber().befund_version and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: vorheriger Netzwerktreiber, Start ohne Bluescreen"],
		[good >= 2 and ping_ok, "Zwei normale Starts und Netzwerk mit ping geprüft"],
		[doc_core, "Ticket: Fehleraufnahme und Instandsetzung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[bsod_gesehen, "Sonderleistung: Fehlerbild bestätigt (Stoppcode und Fehlerursache gelesen)"],
		[abgesichert_ok and doc.get("abg", false), "Sonderleistung: abgesicherter Modus ohne Netzwerktreiber, dokumentiert"],
		[_treiber().befund_version and doc.get("befund", false), "Sonderleistung: Treiberversion und Herkunft belegt und dokumentiert"],
		[informed, "Kunde über die Ursache informiert"],
		[in_time, "Innerhalb der Richtzeit (%s / %s)" % [mmss(game_time), mmss(richtzeit())]],
	]
	var points: int = {"gold": 100, "silber": 75, "bronze": 50, "keine": 0}[medal]
	for q in fragen():
		if asked.has(q["id"]) and not q.get("falle", false):
			points += 2
	for m in malus:
		points += m[0]
	var aw := int(ceil(game_time / (AW_MINUTEN * 60.0)))
	return {"medal": medal, "criteria": crit, "false_claims": false_claims, "points": points,
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": good, "time": game_time}


func _idealer_weg() -> String:
	var s := "Fragen stellen: Bluescreen kurz nach dem Start seit einem Fenster Update, Stoppcode DRIVER_IRQL_NOT_LESS_OR_EQUAL, wichtige Daten – nichts zurücksetzen. "
	s += "Anschließen, starten, Bluescreen lesen: Fehlerursache vl25x64.sys (Netzwerktreiber). Nach dem zweiten Absturz startet die Automatische Reparatur. "
	s += "Erweiterte Optionen > Problembehandlung > Erweiterte Optionen > Starteinstellungen > Neu starten > 4: abgesicherter Modus ohne Netzwerktreiber (5 lädt den kaputten Treiber). "
	s += "Win+X > Geräte-Manager > Netzwerkadapter > Valtor-Controller > Eigenschaften: Treiber 2.1.8 aus Fenster Update. „Vorheriger Treiber“: 1.9.4. "
	s += "Normal neu starten, zweimal ohne Bluescreen, ping auf Gateway und Internet, herunterfahren. Ticket wahrheitsgemäß, Kunden informieren."
	return s
