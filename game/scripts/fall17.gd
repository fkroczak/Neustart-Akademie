class_name Fall17
extends Fall15
## Auftrag 1.7: „Geht manchmal einfach aus“ – das Netzteil hält +12 V unter Last nicht mehr
## (Leerlauf am Tester 11,31 V, ATX-Toleranz 11,40 … 12,60 V). Unter Dauerlast geht das Gerät ohne
## Signalton aus, die Temperaturen sind normal. Neu: Netzteiltester am ATX-24-Pin, Netzteiltausch.
## Belastungstest als Funktionstest wie Fall15. Fehlerkatalog: hw-netzteil-12v.
## Keine Koordinaten; das Gerät baut GamingPC.

const FRAGEN_17 := [
	{"id": "was", "frage": "Was genau passiert, wenn er ausgeht?",
		"antwort": "Er ist einfach schlagartig aus, als hätte jemand den Stecker gezogen. Kein Bluescreen, kein Piepen. Danach startet er ganz normal.",
		"notiz": "Schlagartig aus ohne Bluescreen: eher Stromversorgung als Software. Überhitzung ausschließen, dann Netzteil prüfen."},
	{"id": "wann", "frage": "Wann passiert das – bei bestimmten Programmen?",
		"antwort": "Beim Videoschnitt und beim Rendern, also wenn er richtig arbeiten muss. Beim Surfen nie.",
		"notiz": "Nur unter Last: Die Leistungsaufnahme steigt, ein schwaches Netzteil hält die Spannung nicht."},
	{"id": "laut", "frage": "Wird der PC vorher laut oder heiß?",
		"antwort": "Nein, eigentlich nicht. Die Lüfter sind ganz normal.",
		"notiz": "Kein Hinweis auf Überhitzung. Im Belastungstest die Temperatur trotzdem beobachten."},
	{"id": "alter", "frage": "Wie alt ist das Netzteil?",
		"antwort": "Das war im PC drin, den ich vor fünf Jahren gebraucht gekauft habe. Seitdem rund um die Uhr im Einsatz.",
		"notiz": "Altes Netzteil im Dauerbetrieb: Elkos altern, die Spannung wird unter Last instabil."},
	{"id": "daten", "frage": "Sind wichtige Daten auf dem Gerät – gibt es eine Sicherung?",
		"antwort": "Meine Videoprojekte. Die sichere ich auf ein NAS.",
		"notiz": "Datensicherung ansprechen ist professionell. Harte Abschaltungen können Daten beschädigen."},
	{"id": "windows", "falle": true, "frage": "Das klingt nach Windows. Soll ich das Betriebssystem neu aufsetzen?",
		"antwort": "Alles neu installieren? Da hängen Wochen an Einstellungen dran ...",
		"notiz": "Falle: Ohne Bluescreen und nur unter Last spricht nichts für das Betriebssystem. Erst die Hardware messen."},
]

const ZEILEN_17 := [
	{"id": "fa", "text": "Fehleraufnahme: Gerät geht unter Last schlagartig aus, kein Bluescreen (Kundenangabe)"},
	{"id": "last", "text": "Belastungstest vor Reparatur: Abschaltung ohne Meldung, CPU-Temperatur normal"},
	{"id": "mess1", "text": "Netzteiltester: +12 V 11,31 V (Toleranz 11,40 … 12,60 V) – außerhalb der Norm"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "os", "text": "Betriebssystem neu installiert"},
	{"id": "tausch", "text": "Netzteil gegen Ersatz-Netzteil 750 W getauscht, alle Stecker angeschlossen"},
	{"id": "ram", "text": "Arbeitsspeicher defekt – getauscht"},
	{"id": "test1", "text": "Funktionstest: Belastungstest 10 min ohne Abschaltung, ordnungsgemäß heruntergefahren, Gehäuse verschlossen"},
	{"id": "kunde", "text": "Kunde informiert: Netzteil gealtert, +12 V unter Last instabil"},
]

## Abschaltung unter Last beobachtet
var abschaltung_gesehen := false
## Netzteil vor dem Tausch mit dem Tester gemessen
var _tester_vorher := false


func _init() -> void:
	last_line = "Hallo! Mein PC geht manchmal einfach aus, mitten beim Arbeiten. Danach startet er wieder, als wäre nichts gewesen."


func auftrag_id() -> String:
	return "1.7"


func titel() -> String:
	return "Auftrag 1.7: „Geht manchmal einfach aus“"


func richtzeit() -> float:
	return 2700.0


func fragen() -> Array:
	return FRAGEN_17


func ticket_zeilen() -> Array:
	return ZEILEN_17


func ticket_nr() -> String:
	return "#20261221-07"


func kunde() -> Dictionary:
	return {"name": "Herr Petrović", "kuerzel": "MP", "rolle": "Videograf · Workstation",
		"info": "Herr Petrović schneidet Videos. Sein PC geht unter Last ohne Vorwarnung aus.", "farbe": Color(0.6, 0.35, 0.25)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "petrovic"
	pc.netzteil_abschaltung.connect(_on_netzteil_abschaltung)
	return pc


## Netzteil gealtert: +12 V zu niedrig. Kühlung, Stecker, Netzkabel und Schalter in Ordnung.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	(pc as GamingPC).set_eps(true)
	(pc as GamingPC).netzteil.set_defekt(true)


func _on_netzteil_abschaltung() -> void:
	if not abschaltung_gesehen:
		abschaltung_gesehen = true
		log_event("Belastungstest: Gerät schlagartig aus, CPU %d °C" % roundi((Game.pc as GamingPC).cpu_temp))


## Abschaltung durch das Netzteil ist kein Bedienfehler: kein Abzug.
func on_pc_off(clean: bool) -> void:
	if not clean and (Game.pc as GamingPC).netzteil_aus:
		cur = null
		log_event("Abschaltung: Netzteil")
		return
	super(clean)


func _behoben() -> bool:
	return not (Game.pc as GamingPC).netzteil.defekt


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _behoben()


func _process(delta: float) -> void:
	super(delta)
	var pc = Game.pc
	if pc is GamingPC and pc.netzteil.defekt and pc.netzteil.tester_gelesen:
		_tester_vorher = true


func _objective() -> String:
	var pc = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var nt: Netzteil = pc.netzteil
	if nt.defekt:
		if not abschaltung_gesehen and not pc.side_open:
			return "Stelle das Fehlerbild nach: PC starten, am Bildschirm den Belastungstest laufen lassen, Temperatur und +12 V beobachten."
		if not pc.side_open:
			return "Abschaltung bestätigt, Temperatur normal. Netzstecker ziehen, ESD-Armband, Gehäuse öffnen, Netzteil messen."
		if not _tester_vorher:
			return "Netzteil messen: ATX-24-Pin an den Netzteiltester, Netzkabel rein, Werte ablesen."
		if not pc.verkabelung.gesteckt().is_empty():
			return "+12 V außerhalb der Toleranz: Netzteil tauschen. Erst alle Netzteilstecker abziehen: %s." % ", ".join(pc.verkabelung.gesteckt())
		if not pc.schrauben.alle_lose("netzteil"):
			return "Netzteil tauschen: die vier Schrauben hinten am Netzteil lösen."
		if nt.drin:
			return "Kaltgerätekabel hinten abziehen." if pc.c14.plug != null else ("Blende vor dem Netzteil ausklipsen." if not nt.blende_ab else "Alles ab: altes Netzteil zur Glasseite herausziehen.")
		return "Ersatz-Netzteil (Schublade „Ersatzteile“) in den leeren Schacht einschieben."
	if not pc.schrauben.alle_fest("netzteil"):
		return "Neues Netzteil hinten mit vier Schrauben festziehen."
	if not pc.verkabelung.offen().is_empty():
		return "Neues Netzteil anschließen und alles einrasten: %s." % ", ".join(pc.verkabelung.offen())
	if pc.side_open:
		return "Netzteil getauscht. Gehäuse schließen, dann Belastungstest (10 min) und dokumentieren [N]."
	if not last_ok:
		return "Funktionstest: Belastungstest 10 min ohne Abschaltung."
	return "Ordnungsgemäß herunterfahren, im Ticket dokumentieren [N] und übergeben."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var nt: Netzteil = pc.netzteil
	if nt.defekt:
		if not abschaltung_gesehen and not pc.side_open:
			if pc.state != OfficePC.S.RUNNING:
				return "Netz und Monitor (an die Grafikkarte) anschließen, starten. Am Desktop [E] am Monitor: Startmenü – Belastungstest."
			return "Setz dich an den Monitor [E] und starte den Belastungstest. Beobachte CPU-Temperatur und +12 V. [Z] spart Wartezeit."
		if pc.state != OfficePC.S.OFF:
			return "Erst ordnungsgemäß herunterfahren."
		if not pc.side_open:
			if pc.has_power():
				return "Bevor du ins Gehäuse greifst: Netzstecker ziehen. Dann das ESD-Armband auf der Werkbank anlegen."
			if not EsdArmband.angelegt:
				return "Leg das ESD-Armband an [E], es liegt auf der Werkbank. Dann das Glas-Seitenteil abnehmen."
			return "Nimm das Glas-Seitenteil ab [E]. Mit [R] am Seitenteil drehst du den PC, damit du hineinsehen kannst."
		if not werkzeug.has("Netzteiltester") and not _tester_vorher:
			return "Hol den Netzteiltester aus der Schublade „Werkzeug“ und steck ihn an den ATX-24-Pin [R]."
		if nt.tester_dran and not pc.has_power():
			return "Der Tester braucht Netzspannung: Netzkabel einstecken, Netzteilschalter auf I. Am Netzteil arbeitest du dabei nicht."
		if not _tester_vorher:
			return "ATX-24-Pin vom Mainboard abziehen und an den Tester stecken [R]."
		if pc.has_power():
			return "Gemessen. Vor dem Tausch wieder Netzstecker ziehen."
		if not pc.verkabelung.gesteckt().is_empty():
			return "Vor dem Tausch alle Netzteilstecker abziehen [R]: %s." % ", ".join(pc.verkabelung.gesteckt())
		if not pc.schrauben.alle_lose("netzteil"):
			return "PC drehen [R], damit du an die Rückseite kommst, und die vier Netzteilschrauben mit dem Schraubendreher lösen [E]. Die Magnetmatte aus „Werkzeug“ verhindert, dass Schrauben wegrollen."
		if nt.drin:
			if pc.c14.plug != null:
				return "Das Kaltgerätekabel steckt noch hinten im Netzteil. Zieh es dort ab, sonst kommt das Netzteil nicht heraus."
			if not nt.blende_ab:
				return "Dreh die Glasseite zu dir und klipse die Blende unten vor dem Netzteil aus [E]."
			return "Alles ab. Zieh das alte Netzteil mit [E] heraus, es landet auf der Werkbank."
		if not werkzeug.has(Netzteil.ERSATZ):
			return "Hol das Ersatz-Netzteil aus der Schublade „Ersatzteile“."
		return "Schieb das Ersatz-Netzteil mit [E] in den leeren Schacht. Danach hinten verschrauben und alle Stecker anschließen."
	if not pc.schrauben.alle_fest("netzteil"):
		return "Netzteilschrauben festziehen: [E] halten, die Anzeige steigt – im grünen Bereich loslassen. Zu früh = locker, zu spät = überdreht."
	if not pc.verkabelung.offen().is_empty():
		return "Jeden Stecker aufsetzen [E] und mit [E] bis zum Klick eindrücken: %s." % ", ".join(pc.verkabelung.offen())
	if pc.side_open:
		return "Glas-Seitenteil anbringen, Netz und Monitor anschließen, starten und den Belastungstest laufen lassen."
	if not last_ok:
		return "Belastungstest im Startmenü starten und 10 min laufen lassen. [Z] Zeitraffer spart Wartezeit."
	return "Belastungstest beenden, ordnungsgemäß herunterfahren, Ticket ausfüllen, Kunden informieren."


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Das Netzteil war's? Gut, dass Sie gemessen haben, statt alles neu zu installieren. Danke!"
	log_event("Kunde über Ursache informiert")
	talk_customer()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var pc: GamingPC = Game.pc
	match id:
		"fa":
			return true
		"last":
			return abschaltung_gesehen
		"mess1":
			return _tester_vorher
		"esd":
			return case_opened and esd_ok and strom_ok
		"tausch":
			return pc.netzteil.getauscht
		"test1":
			return last_ok and good >= 1 and not pc.side_open
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var pc: GamingPC = Game.pc
	var good := 0
	var nach := false
	for c in cycles:
		if c.get("nach_reparatur", false):
			nach = true
			if c["with_image"] and c["clean"]:
				good += 1
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var zu: bool = not pc.side_open
	var doc_core: bool = doc.get("fa", false) and doc.get("tausch", false)
	var doc_ok: bool = false_claims.is_empty() and doc_core
	var in_time := game_time <= richtzeit()
	var sicher: bool = case_opened and esd_ok and strom_ok
	var bronze: bool = _behoben() and nach
	var silver: bool = bronze and good >= 1 and last_ok and zu and doc_ok and doc.get("test1", false)
	var gold: bool = silver and sicher and doc.get("esd", false) and _tester_vorher and doc.get("mess1", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: Netzteil getauscht, Gerät gestartet"],
		[last_ok, "Belastungstest 10 min nach der Reparatur ohne Abschaltung"],
		[good >= 1, "OS-Start mit Bild, ordnungsgemäß heruntergefahren"],
		[zu, "Gehäuse wieder verschlossen"],
		[doc_core, "Ticket: Fehleraufnahme und Netzteiltausch dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[_tester_vorher and doc.get("mess1", false), "Sonderleistung: Netzteil vor dem Tausch mit dem Tester gemessen und dokumentiert"],
		[sicher and doc.get("esd", false), "Stromlos und mit ESD-Armband gearbeitet, im Ticket dokumentiert"],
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
	var s := "Fragen stellen: schlagartig aus, kein Bluescreen, nur unter Last, nicht heiß, altes Netzteil im Dauerbetrieb – Verdacht auf Stromversorgung. "
	s += "An der Werkbank den Belastungstest starten: Nach wenigen Minuten ist das Gerät aus, die CPU-Temperatur war normal, +12 V laut Sensor deutlich unter 12 V. "
	s += "Netzstecker ziehen, ESD-Armband, Gehäuse öffnen. ATX-24-Pin vom Mainboard an den Netzteiltester, Netzkabel rein, Netzteilschalter auf I: +12 V 11,31 V, unter der Toleranz von 11,40 V. Messwert ins Ticket. "
	s += "Netzstecker und Kaltgerätekabel ziehen, alle Netzteilstecker ab, vier Schrauben hinten lösen, Blende ausklipsen, Netzteil herausziehen. Ersatz-Netzteil einschieben, verschrauben, alle Stecker einrasten. Gehäuse schließen, Belastungstest 10 min ohne Abschaltung. "
	s += "Betriebssystem und RAM sind nicht die Ursache. Ticket wahrheitsgemäß, Kunden informieren."
	return s
