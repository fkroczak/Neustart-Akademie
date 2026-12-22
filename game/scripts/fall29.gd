class_name Fall29
extends Fall13
## Auftrag 2.9: „USB-Buchsen vorne gehen nicht mehr“ – nach dem Aussaugen des Gehäuses ist der Stecker
## des internen USB-3.2-Headers (U32G1_12) halb abgerutscht. Die Frontbuchsen haben weder Strom noch Daten,
## die Buchsen hinten am Mainboard funktionieren. Methode: Fehlerbild mit dem Stick der Kundin vorn
## bestätigen, Gegenprobe hinten (Stick in Ordnung, Treiber in Ordnung), dann stromlos mit ESD-Armband
## öffnen und den Header-Stecker gerade aufstecken; danach beide Frontbuchsen testen.
## Fallen: neues Mainboard, Treiber neu installieren. Fehlerkatalog: hw-front-usb.
## Koordinaten: Stick-Modell als Kind des USB-Ports (+Z aus dem Gerät heraus).

const STICK := "USB-Stick (Kundin)"

const FRAGEN_29 := [
	{"id": "was", "frage": "Was genau passiert, wenn Sie vorn etwas einstecken?",
		"antwort": "Gar nichts. Kein Ton, der Stick blinkt nicht mal. An beiden Buchsen vorn.",
		"notiz": "Stick bleibt dunkel: Die Buchse hat keinen Strom. Das spricht gegen Treiber und für die Verbindung zum Mainboard."},
	{"id": "hinten", "frage": "Und hinten am PC?",
		"antwort": "Hinten geht alles: Maus, Tastatur, und der Stick auch. Nur ist das immer so umständlich.",
		"notiz": "Hinten funktioniert: Stick und USB-Treiber sind in Ordnung. Gegenprobe selbst machen."},
	{"id": "seit", "frage": "Seit wann ist das so? Wurde am PC etwas gemacht?",
		"antwort": "Mein Sohn hat letzte Woche das Glas abgenommen und den Staub mit dem Staubsauger rausgeholt. Seitdem.",
		"notiz": "Arbeit im Gehäuse kurz vor dem Fehler: Steckverbindungen innen prüfen (Frontpanel, USB-Header, Audio)."},
	{"id": "stick", "frage": "Darf ich Ihren Stick zum Testen benutzen?",
		"antwort": "Klar, da sind nur Bewerbungsunterlagen drauf. Hier, bitte.",
		"notiz": "Stick der Kundin als Testgerät: vorn und hinten vergleichen."},
	# Fangfrage
	{"id": "board", "falle": true, "frage": "Dann ist wohl das Mainboard kaputt – sollen wir ein neues bestellen?",
		"antwort": "Ein neues Mainboard? Nur für die USB-Buchsen vorne? Das klingt teuer ...",
		"notiz": "Falle: Hinten geht alles, also arbeitet der USB-Controller. Erst die Verbindung zur Front prüfen."},
]

const ZEILEN_29 := [
	{"id": "fa", "text": "Fehleraufnahme: beide USB-A-Buchsen vorn ohne Funktion, Stick bleibt dunkel (Kundenangabe: nach Reinigung des Gehäuses)"},
	{"id": "gegen", "text": "Gegenprobe: Stick der Kundin an USB-Buchse hinten am Mainboard erkannt"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "treiber", "text": "USB-Treiber neu installiert"},
	{"id": "sicht", "text": "Sichtprüfung innen: Stecker am USB-3.2-Header (U32G1_12) abgerutscht, hing schräg"},
	{"id": "board", "text": "Mainboard defekt – Austausch empfohlen"},
	{"id": "inst", "text": "Instandsetzung: Header-Stecker gerade und bündig aufgesteckt, Codierung beachtet"},
	{"id": "test1", "text": "Funktionstest: Stick an beiden Frontbuchsen erkannt, Gehäuse verschlossen, OS-Start i. O."},
	{"id": "kunde", "text": "Kundin informiert: beim Reinigen nicht an Kabeln ziehen, kein Staubsauger im Gehäuse (Druckluft)"},
]

var stick_port: Port = null
var _stick_knoten: Clickable = null
## Fehlerbild vorn bei laufendem PC gesehen
var vorne_tot := false
## Gegenprobe: Stick hinten bei laufendem PC erkannt
var hinten_ok := false
## Frontbuchsen, an denen der Stick nach der Reparatur erkannt wurde
var front_ok := {}
var _gemeldet: Port = null


func _init() -> void:
	last_line = "Hallo! Die USB-Buchsen vorne an meinem PC gehen nicht mehr. Hinten schon."


func auftrag_id() -> String:
	return "2.9"


func titel() -> String:
	return "Auftrag 2.9: „USB-Buchsen vorne gehen nicht mehr“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_29


func ticket_zeilen() -> Array:
	return ZEILEN_29


func ticket_nr() -> String:
	return "#20261222-09"


func kunde() -> Dictionary:
	return {"name": "Frau Hartmann", "kuerzel": "AH", "rolle": "Privatkundin · Gaming-PC",
		"info": "Frau Hartmann, Privatkundin. Seit der Sohn das Gehäuse ausgesaugt hat, gehen die USB-Buchsen vorn nicht.", "farbe": Color(0.55, 0.35, 0.45)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "hartmann"
	return pc


## Header-Stecker abgerutscht; alles andere in Ordnung.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	(pc as GamingPC).set_eps(true)
	(pc as GamingPC).front_usb.set_sitzt(false)


func accept_device() -> void:
	super()
	werkzeug[STICK] = true
	log_event("Kundin gibt ihren USB-Stick zum Testen mit")


func _fu() -> FrontUsb:
	return (Game.pc as GamingPC).front_usb


# ---------------------------------------------------------------- Stick der Kundin an USB-A

func usb_prompt(p: Port) -> String:
	if p == stick_port:
		return "USB-Stick der Kundin in %s – [E] abziehen" % p.label_text
	if p.port_type == "usb_a" and stick_port == null and werkzeug.has(STICK) and (Game.pc as GamingPC).boot_stick != p:
		return "%s (frei) – [E] USB-Stick der Kundin einstecken" % p.label_text
	return ""


func usb_aktion(p: Port) -> bool:
	if p == stick_port:
		stick_abziehen()
		return true
	if usb_prompt(p) == "":
		return false
	stick_port = p
	_gemeldet = null
	_stick_knoten = Clickable.new()
	_stick_knoten.display_name = "USB-Stick der Kundin"
	p.add_child(_stick_knoten)
	Build.box(_stick_knoten, Vector3(0.016, 0.007, 0.04), Vector3(0, 0, 0.018), Color(0.25, 0.3, 0.75))
	Build.box(_stick_knoten, Vector3(0.012, 0.0045, 0.008), Vector3(0, 0, -0.002), Color(0.75, 0.76, 0.78))
	Build.collider(_stick_knoten, Vector3(0.022, 0.012, 0.045), Vector3(0, 0, 0.018))
	_stick_knoten.prompt_cb = func(_pl): return "USB-Stick der Kundin in %s – [E] abziehen" % p.label_text
	_stick_knoten.on_interact = func(_pl): stick_abziehen()
	_stick_knoten.inspect_text = "USB-Stick der Kundin (32 GB, USB 3.2 Gen 1) mit Kontroll-LED: Sie leuchtet, sobald der Stick Strom hat."
	Game.add_time(3)
	log_event("Stick der Kundin eingesteckt: %s" % p.label_text)
	if Game.pc.state != OfficePC.S.RUNNING:
		Game.msg("Stick steckt in %s. Erkannt wird er, sobald Fenster OS läuft." % p.label_text)
	return true


func stick_abziehen() -> void:
	if _stick_knoten:
		_stick_knoten.queue_free()
	_stick_knoten = null
	stick_port = null
	_gemeldet = null
	Game.add_time(3)


func _process(delta: float) -> void:
	super(delta)
	var pc = Game.pc
	if finished or not pc is GamingPC or stick_port == null:
		return
	if pc.state != OfficePC.S.RUNNING:
		_gemeldet = null   # nach dem nächsten Start neu erkennen
		return
	if _gemeldet == stick_port:
		return
	_gemeldet = stick_port
	var fu := _fu()
	var vorn := fu.ist_front(stick_port)
	if vorn and not fu.front_aktiv():
		if not vorne_tot:
			log_event("Fehlerbild bestätigt: Stick an %s bleibt dunkel, Fenster OS meldet nichts" % stick_port.label_text)
		vorne_tot = true
		Game.msg("Nichts passiert: Die LED am Stick bleibt dunkel, kein Ton, kein neues Laufwerk.")
		return
	Game.msg("Ding-dong – Fenster OS meldet „USB-STICK (E:)“, die LED am Stick blinkt.")
	if vorn:
		if not front_ok.has(stick_port.get_instance_id()):
			log_event("Stick an %s erkannt (Laufwerk E:)" % stick_port.label_text)
		front_ok[stick_port.get_instance_id()] = true
	else:
		if not hinten_ok:
			log_event("Gegenprobe: Stick an %s hinten erkannt (Laufwerk E:)" % stick_port.label_text)
		hinten_ok = true


func _behoben() -> bool:
	return Game.pc is GamingPC and _fu().sitzt and front_ok.size() >= 1


func _objective() -> String:
	var pc = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not _fu().sitzt:
		if not vorne_tot and not pc.side_open:
			return "Bestätige das Fehlerbild: PC starten, den Stick der Kundin vorn einstecken."
		if not hinten_ok and not pc.side_open:
			return "Gegenprobe: Stick an eine USB-Buchse hinten am Mainboard."
		if not pc.side_open:
			return "Die Front hat keinen Strom. Herunterfahren, Netzstecker ziehen, ESD-Armband, Gehäuse öffnen."
		return "Prüfe die Verbindung der Frontbuchsen zum Mainboard."
	if pc.side_open:
		return "Gehäuse wieder schließen, starten und beide Frontbuchsen testen."
	if front_ok.size() < 2:
		return "Teste den Stick an beiden Frontbuchsen bei laufendem PC."
	return "Herunterfahren, dokumentieren [N] und der Kundin übergeben."


func _tipp_text() -> String:
	var pc = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not _fu().sitzt:
		if not werkzeug.has(STICK):
			return "Frag die Kundin nach einem Testgerät, zum Beispiel ihrem Stick."
		if not vorne_tot and not pc.side_open:
			return "PC anschließen und starten. Den Stick vorn in eine blaue Buchse stecken: Leuchtet seine LED?"
		if not hinten_ok and not pc.side_open:
			return "Gegenprobe: Stick hinten an eine USB-Buchse der I/O-Blende. Wird er dort erkannt, sind Stick und Treiber in Ordnung."
		if not pc.side_open:
			if pc.state != OfficePC.S.OFF:
				return "Ordentlich herunterfahren (Startmenü oder Power-Taste kurz), dann Netzstecker ziehen."
			if pc.has_power():
				return "Netzstecker ziehen, ESD-Armband anlegen [E], dann das Glas-Seitenteil abnehmen."
			return "ESD-Armband anlegen, Glas-Seitenteil abnehmen. Mit [R] am Seitenteil drehst du den PC."
		return "Die Frontbuchsen hängen an einem Kabel zum Mainboard: blauer 19-poliger Stecker vorn unten (U32G1_12). Nahansicht [F]."
	if pc.side_open:
		return "Glas-Seitenteil wieder anbringen, Netzkabel und Monitor an, starten."
	if front_ok.size() < 2:
		return "Bei laufendem Fenster OS den Stick nacheinander in beide Frontbuchsen stecken."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Der Stecker war beim Saugen abgerutscht? Dann sage ich meinem Sohn: nächstes Mal Druckluft und nicht an den Kabeln ziehen. Danke!"
	log_event("Kundin über Ursache informiert")
	talk_customer()


func _doc_truth(id: String, good: int, recabled_good: bool) -> bool:
	match id:
		"gegen":
			return hinten_ok
		"sicht":
			return _fu().befund
		"inst":
			return _fu().sitzt
		"test1":
			return front_ok.size() >= 2 and good >= 1 and not Game.pc.side_open
		"treiber", "board":
			return false
	return super(id, good, recabled_good)


func evaluate() -> Dictionary:
	var r: Dictionary = super()
	var bronze := _behoben()
	var beide := front_ok.size() >= 2
	var methode: bool = vorne_tot and hinten_ok and _fu().befund and doc.get("gegen", false)
	var medal: String = r["medal"]
	if not bronze:
		medal = "keine"
	elif medal != "bronze" and not beide:
		medal = "bronze"
	if medal == "gold" and not methode:
		medal = "silber"
	r["criteria"][0] = [bronze, _text_behoben()]
	r["criteria"].append([beide, "Beide Frontbuchsen nach der Reparatur getestet"])
	r["criteria"].append([methode, "Sonderleistung: Fehlerbild vorn bestätigt, Gegenprobe hinten, Stecker vor der Reparatur geprüft"])
	var punkte := {"gold": 100, "silber": 75, "bronze": 50, "keine": 0}
	r["points"] += punkte[medal] - punkte[r["medal"]]
	r["medal"] = medal
	return r


func _text_behoben() -> String:
	return "Fehler behoben: Header-Stecker sitzt, Stick an der Front erkannt"


func _idealer_weg() -> String:
	var s := "Fragen stellen: vorn bleibt der Stick dunkel (kein Strom), hinten geht alles, kurz vorher wurde das Gehäuse ausgesaugt. Stick der Kundin als Testgerät nehmen. "
	s += "An der Werkbank anschließen, starten, Stick vorn: nichts. Gegenprobe hinten: erkannt. Stick, Treiber und USB-Controller sind also in Ordnung. "
	s += "Herunterfahren, Netzstecker ziehen, ESD-Armband anlegen, Glas-Seitenteil abnehmen. Nahansicht [F] auf den blauen 19-poligen Stecker vorn unten am Mainboard (U32G1_12): abgerutscht, hängt schräg. Gerade und ohne Kraft aufstecken, Codierung beachten. "
	s += "Gehäuse schließen, starten, Stick an beiden Frontbuchsen testen, ordentlich herunterfahren. Kein neues Mainboard, keine Treiber. Ticket, Kundin informieren, übergeben."
	return s
