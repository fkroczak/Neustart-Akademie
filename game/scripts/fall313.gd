class_name Fall313
extends Fall13
## Auftrag 3.13: „PC braucht ewig zum Hochfahren“ – Herr Becker wartet nach dem Einschalten drei Minuten, bis
## der Desktop bedienbar ist. Ursache: jedes neue Programm hat sich in den Autostart eingetragen (Spieleplattform,
## Videochat, RGB-Software …). Methode wie unter Windows: Ereignisanzeige, Diagnostics-Performance 100 (Startdauer)
## und 101 (Anwendung verlangsamt den Start), Task-Manager > Autostart-Apps mit „Startauswirkung“; Unnötiges
## deaktivieren, Sicherheit, Audio und den Cloud-Ordner des Kunden behalten; Neustart und Startdauer erneut
## messen. Falle: Aufrüsten (RAM, SSD) ohne Befund verkaufen. Die Autostart-Liste gehört dem Fall
## (`autostart_apps()`, `autostart_setzen()`), der Task-Manager fragt sie ab. Keine Koordinaten.

const BASIS_SEK := 32           ## Start ohne Autostart-Programme bis zum bedienbaren Desktop
## [Name, Herausgeber, Status, Startauswirkung, Sekunden, Rolle (noetig/kunde/weg), Datei]
const AUTOSTART := [
	["Fenster-Sicherheit Benachrichtigung", "Fenster", "Aktiviert", "Niedrig", 1, "noetig", "SecurityHealthSystray.exe"],
	["Audio-Steuerung", "Klangwerk", "Aktiviert", "Niedrig", 2, "noetig", "KlangwerkAudio.exe"],
	["Wolkenordner", "Wolkenordner", "Aktiviert", "Mittel", 8, "kunde", "Wolkenordner.exe"],
	["Spieleplattform Nexo", "Nexo Games", "Aktiviert", "Hoch", 38, "weg", "NexoLauncher.exe"],
	["RGB-Beleuchtung Sync", "Lumina", "Aktiviert", "Hoch", 30, "weg", "LuminaSync.exe"],
	["Videochat Plus", "Plaudr", "Aktiviert", "Hoch", 26, "weg", "PlaudrVideo.exe"],
	["Musikdienst Tonfluss", "Tonfluss", "Aktiviert", "Hoch", 22, "weg", "Tonfluss.exe"],
	["PDF Schnellstart", "Leselicht", "Aktiviert", "Mittel", 14, "weg", "LeselichtFast.exe"],
	["Druckstudio Updater", "Kronwerk", "Aktiviert", "Mittel", 12, "weg", "DruckstudioUpd.exe"],
]

const FRAGEN_313 := [
	{"id": "was", "frage": "Was genau dauert so lange?",
		"antwort": "Ich drücke den Knopf, das Logo kommt schnell. Aber dann ist der Desktop drei Minuten lang zäh, alles lädt, nichts reagiert.",
		"notiz": "Start bis zum Logo normal, danach lange Anmeldephase: Autostart-Programme wahrscheinlich."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Schleichend. Anfangs war er flott. Ich habe mit der Zeit einiges installiert – Spiele, Videochat für die Enkel, so Sachen.",
		"notiz": "Schleichend mit jedem neuen Programm: Autostart-Einträge."},
	{"id": "programme", "frage": "Welche Programme brauchen Sie gleich nach dem Start?",
		"antwort": "Nur meinen Wolkenordner, da landen die Fotos vom Handy. Spiele starte ich am Wochenende von Hand, Videochat sonntags.",
		"notiz": "Wolkenordner muss mitstarten. Spiele, Videochat, Musik und Co. werden von Hand gestartet."},
	# Fangfrage
	{"id": "aufruesten", "falle": true, "frage": "Ich baue Ihnen mehr Arbeitsspeicher und eine schnellere SSD ein – dann ist das weg, okay?",
		"antwort": "Was kostet das denn? Der Verkäufer sagte damals, der PC sei ganz modern …",
		"notiz": "Falle: Aufrüsten ohne Befund. Der PC hat schon eine NVMe-SSD und 32 GB."},
]

const ZEILEN_313 := [
	{"id": "fa", "text": "Fehleraufnahme: Start bis zum bedienbaren Desktop dauert rund drei Minuten"},
	{"id": "befund", "text": "Befund: Ereignisanzeige Diagnostics-Performance 100/101 – Startdauer gemessen, Autostart-Programme verlangsamen den Start"},
	{"id": "ram", "text": "Arbeitsspeicher aufgerüstet, SSD getauscht"},
	{"id": "inst", "text": "Task-Manager > Autostart-Apps: Spieleplattform, RGB, Videochat, Musik, PDF, Druckstudio deaktiviert; Sicherheit, Audio und Wolkenordner bleiben"},
	{"id": "neu", "text": "Windows neu installiert"},
	{"id": "test1", "text": "Neustart: Startdauer erneut gemessen (Ereignis 100), Desktop sofort bedienbar"},
	{"id": "kunde", "text": "Kunde informiert: Programme bei Bedarf von Hand starten, neue Programme fragen oft nach dem Autostart"},
]

var autostart: Array = []       ## Kopie von AUTOSTART, Status veränderbar
var dauer_letzte := 0           ## Sekunden des letzten Starts
var befund := false             ## Ereignis 100 mit langer Startdauer angesehen
var gegenprobe := false         ## Ereignis 100 nach der Änderung mit kurzer Dauer angesehen
var _starts_nach := 0           ## Starts mit der bereinigten Liste
var _geaendert := false


func _init() -> void:
	last_line = "Guten Tag! Mein PC braucht morgens ewig, bis man damit arbeiten kann. Ich koche inzwischen Kaffee dabei."
	autostart = AUTOSTART.duplicate(true)


func auftrag_id() -> String:
	return "3.13"


func titel() -> String:
	return "Auftrag 3.13: „PC braucht ewig zum Hochfahren“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_313


func ticket_zeilen() -> Array:
	return ZEILEN_313


func ticket_nr() -> String:
	return "#20261223-313"


func kunde() -> Dictionary:
	return {"name": "Herr Becker", "kuerzel": "HB", "rolle": "Privatkunde · PC",
		"info": "Herr Becker, Rentner. Der PC braucht nach dem Einschalten etwa drei Minuten, bis er reagiert.", "farbe": Color(0.45, 0.38, 0.3)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "becker"
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	(pc as GamingPC).set_eps(true)
	pc.os_started.connect(_os_gestartet)


## Dauer bis zum bedienbaren Desktop mit den aktivierten Einträgen.
func startdauer() -> int:
	var s := BASIS_SEK
	for a in autostart:
		if a[2] == "Aktiviert":
			s += int(a[4])
	return s


func _os_gestartet() -> void:
	dauer_letzte = startdauer()
	var warten := dauer_letzte - BASIS_SEK
	if warten > 0:
		add_time(warten)
	if _geaendert:
		_starts_nach += 1
	var pc = Game.pc
	if pc and pc.has_signal("systemereignis"):
		var ebene := "Kritisch" if dauer_letzte > 120 else ("Warnung" if dauer_letzte > 60 else "Informationen")
		pc.systemereignis.emit(ebene, "Diagnostics-Performance", 100,
			"Fenster wurde erfolgreich gestartet. Startdauer: %d ms, davon Anmeldung und Autostart: %d ms" % [dauer_letzte * 1000 + 417, warten * 1000 + 233])
		for a in _bremsen():
			pc.systemereignis.emit("Warnung", "Diagnostics-Performance", 101,
				"Diese Anwendung hat einen verlangsamten Fenster-Startvorgang bewirkt: Dateiname %s, Anzeigename %s, Hersteller %s, Verlangsamung %d ms" % [a[6], a[0], a[1], int(a[4]) * 1000])
	if warten > 60:
		Game.msg("Desktop da – aber %d s lang dreht sich der Ladekreis, Programme öffnen sich nacheinander." % warten)
	else:
		Game.msg("Desktop nach %d s bedienbar." % dauer_letzte)


func _bremsen() -> Array:
	return autostart.filter(func(a): return a[2] == "Aktiviert" and a[3] == "Hoch")


# ---------------------------------------------------------------- Fenster OS

func autostart_apps() -> Array:
	return autostart.map(func(a): return [a[0], a[1], a[2], a[3]])


func autostart_setzen(name_: String, an: bool) -> void:
	for a in autostart:
		if a[0] != name_:
			continue
		var neu := "Aktiviert" if an else "Deaktiviert"
		if a[2] == neu:
			return
		a[2] = neu
		_geaendert = true
		_starts_nach = 0
		gegenprobe = false
		log_event("Autostart %s: %s" % ["aktiviert" if an else "deaktiviert", name_])
		if not an and a[5] == "noetig" and name_.begins_with("Fenster-Sicherheit"):
			malus.append([-10, "Benachrichtigung der Fenster-Sicherheit abgeschaltet: Warnungen zum Virenschutz fehlen."])


func ereignisse_angezeigt(liste: Array) -> void:
	for e in liste:
		if str(e[3]) != "100":
			continue
		if dauer_letzte > 120 and not befund:
			befund = true
			log_event("Ereignisanzeige: Startdauer %d s, Ereignis 101 nennt die Bremsen" % dauer_letzte)
		if _behoben() and _starts_nach > 0 and dauer_letzte <= 60 and not gegenprobe:
			gegenprobe = true
			log_event("Gegenprobe: Startdauer %d s (Ereignis 100)" % dauer_letzte)


# ---------------------------------------------------------------- Bewertung

func _weg_aus() -> bool:
	for a in autostart:
		if a[5] == "weg" and a[2] == "Aktiviert":
			return false
	return true


func _behoben() -> bool:
	return startdauer() <= 60


func _kunde_ok() -> bool:
	for a in autostart:
		if a[5] != "weg" and a[2] != "Aktiviert":
			return false
	return true


func _objective() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if Game.pc.state != OfficePC.S.RUNNING and _starts_nach == 0 and not befund:
		return "Anschließen (Tastatur, Maus, Monitor an der Grafikkarte) und starten – wie lange dauert es?"
	if not befund:
		return "Ereignisanzeige (eventvwr.msc): Startdauer und Verursacher (Diagnostics-Performance)."
	if not _weg_aus():
		return "Task-Manager > Autostart-Apps: Unnötiges deaktivieren, Wichtiges behalten."
	if not gegenprobe:
		return "Neu starten und die Startdauer in der Ereignisanzeige erneut ansehen."
	return "Herunterfahren, dokumentieren [N], dem Kunden übergeben."


func _tipp_text() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not befund:
		return "eventvwr.msc: Diagnostics-Performance 100 nennt die Startdauer, 101 jede Anwendung, die den Start bremst. Startauswirkung steht auch im Task-Manager."
	if not _weg_aus():
		return "taskmgr > Autostart-Apps: Spieleplattform, RGB, Videochat, Musik, PDF und Druckstudio deaktivieren. Sicherheit, Audio und den Wolkenordner (Kundenwunsch) behalten."
	return "Änderungen am Autostart wirken erst beim nächsten Start: neu starten, dann Ereignis 100 erneut ansehen."


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also Spiele und Videochat starte ich einfach, wenn ich sie brauche. Und bei neuen Programmen auf das Häkchen achten. Danke!"
	log_event("Kunde informiert (Autostart, Programme von Hand starten)")
	talk_customer()


func _doc_truth(id: String, _good: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"ram", "neu":
			return false
		"inst":
			return _weg_aus() and _kunde_ok()
		"test1":
			return gegenprobe
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var aus: bool = Game.pc.state == OfficePC.S.OFF
	var bronze: bool = _behoben()
	var kunde_ok := _kunde_ok()
	var silver: bool = bronze and kunde_ok and gegenprobe and aus and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and _weg_aus() and befund and doc.get("befund", false) and asked.has("programme") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Start bis zum bedienbaren Desktop unter einer Minute (jetzt %d s)" % startdauer()],
		[kunde_ok, "Sicherheit, Audio und Wolkenordner starten weiter mit"],
		[gegenprobe, "Gegenprobe: neu gestartet, Startdauer in der Ereignisanzeige belegt"],
		[aus, "PC ordentlich heruntergefahren"],
		[doc_core and false_claims.is_empty(), "Ticket: Fehleraufnahme und Instandsetzung, keine falschen Angaben"],
		[befund and doc.get("befund", false), "Sonderleistung: Startdauer vorher gemessen (Diagnostics-Performance 100/101)"],
		[_weg_aus(), "Alle unnötigen Autostart-Programme deaktiviert"],
		[asked.has("programme"), "Kunde nach den benötigten Programmen gefragt"],
		[informed, "Kunde informiert"],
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
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": 0, "time": game_time}


func _idealer_weg() -> String:
	var s := "Fragen: was dauert (Logo schnell, danach zäh), seit wann (schleichend mit jedem Programm), welche Programme gleich nach dem Start nötig sind (nur der Wolkenordner). "
	s += "Starten und warten, Ereignisanzeige: Diagnostics-Performance 100 = Startdauer gut drei Minuten, 101 nennt Spieleplattform, RGB, Videochat und Musikdienst. "
	s += "Task-Manager > Autostart-Apps: alles mit „Weg“-Kandidaten deaktivieren, Fenster-Sicherheit, Audio und Wolkenordner behalten. "
	s += "Neu starten, Ereignis 100 erneut: rund 40 s. Herunterfahren, Ticket, Kunde informieren. Kein Aufrüsten ohne Befund, keine Neuinstallation."
	return s
