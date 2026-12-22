class_name Fall15
extends Fall13
## Auftrag 1.5: „Wird zu warm, wird laut, stürzt bei Last ab“ – Kühler und Frontlüfter sind verstaubt,
## die Wärmeleitpaste ist nach Jahren eingetrocknet. Im Leerlauf läuft der PC (heiß, laut), unter Last
## erreicht die CPU TJ_MAX und das System schaltet ab. Neu: Belastungstest mit Hardware-Monitor im OS,
## Druckluft, Kühler abschrauben, Paste mit Isopropanol entfernen und neu auftragen.
## Fehlerkatalog: hw-waermeleitpaste. Sicheres Arbeiten (stromlos, ESD) wie Fall13.
## Keine Koordinaten; das Gerät baut GamingPC.

const LASTTEST_DAUER := 600.0   ## s Spielzeit Belastungstest für den Funktionstest
const LASTTEST_MAX := 80.0      ## °C, Höchstwert im Funktionstest

const FRAGEN_15 := [
	{"id": "was", "frage": "Was genau passiert?",
		"antwort": "Beim Spielen wird er nach zehn, fünfzehn Minuten richtig laut – und dann ist er plötzlich aus. Beim Surfen geht es meistens.",
		"notiz": "Abschaltung nur unter Last, vorher laute Lüfter: typisch für Überhitzung. Temperatur unter Last messen."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Schleichend, seit dem Sommer. Anfangs war er nur lauter, inzwischen stürzt er fast jeden Abend ab.",
		"notiz": "Schleichende Verschlechterung spricht für Verschmutzung und gealterte Wärmeleitpaste, nicht für einen plötzlichen Defekt."},
	{"id": "wo", "frage": "Wo steht der PC bei Ihnen?",
		"antwort": "Unter dem Schreibtisch auf dem Teppich. Und meine Katze liegt gern daneben.",
		"notiz": "Teppich und Tierhaare: Die Frontlüfter saugen Staub an. Kühler und Filter prüfen."},
	{"id": "gereinigt", "frage": "Wurde das Gerät schon einmal gereinigt oder geöffnet?",
		"antwort": "Nein, noch nie. Den habe ich vor vier Jahren fertig gekauft.",
		"notiz": "Vier Jahre ohne Wartung: Staub im Kühler, Paste vermutlich eingetrocknet."},
	{"id": "daten", "frage": "Sind wichtige Daten auf dem Gerät – gibt es eine Sicherung?",
		"antwort": "Meine Abschlussarbeit! Die liegt aber zusätzlich auf einem USB-Stick.",
		"notiz": "Datensicherung ansprechen ist professionell (Haftung, DSGVO)."},
	# Fangfrage: Teile verkaufen ohne Befund
	{"id": "neukauf", "falle": true, "frage": "Da hilft nur ein größerer Kühler. Soll ich Ihnen einen bestellen?",
		"antwort": "Der Kühler war doch vier Jahre lang groß genug ... Muss das wirklich sein?",
		"notiz": "Falle: Erst messen und reinigen. Ein verstaubter Kühler mit alter Paste ist kein zu kleiner Kühler."},
]

const ZEILEN_15 := [
	{"id": "fa", "text": "Fehleraufnahme: laut, Abschaltung unter Last (Kundenangabe: seit Monaten zunehmend)"},
	{"id": "mess1", "text": "Belastungstest vor Reparatur: CPU über 90 °C, Thermal Throttling bzw. Notabschaltung"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "sicht", "text": "Sichtprüfung innen: Kühler und Frontlüfter stark verstaubt, Wärmeleitpaste eingetrocknet"},
	{"id": "neuer_kuehler", "text": "CPU-Kühler gegen größeres Modell getauscht"},
	{"id": "rein", "text": "Kühler und Lüfter mit Druckluft gereinigt (Lüfter festgehalten)"},
	{"id": "wlp", "text": "Alte Wärmeleitpaste mit Isopropanol entfernt, neue aufgetragen, Kühler montiert"},
	{"id": "psu", "text": "Netzteil defekt – getauscht"},
	{"id": "luefterkurve", "text": "Lüfterkurve im BIOS auf 100 % gestellt"},
	{"id": "test1", "text": "Funktionstest: Belastungstest 10 min, CPU unter 80 °C, ordnungsgemäß heruntergefahren, Gehäuse verschlossen"},
	{"id": "kunde", "text": "Kundin informiert: nicht auf Teppich stellen, Gerät regelmäßig reinigen lassen"},
]

## Überhitzung unter Last vor der Reparatur beobachtet (Fehlerbild nachgestellt)
var vorher_gemessen := false
## Belastungstest nach der Reparatur bestanden (Dauer und Höchsttemperatur)
var last_ok := false
var notabschaltung := false


func _init() -> void:
	last_line = "Hallo! Mein PC wird beim Spielen so laut wie ein Föhn und geht dann einfach aus. Können Sie sich das ansehen?"


func auftrag_id() -> String:
	return "1.5"


func titel() -> String:
	return "Auftrag 1.5: „Wird zu warm, wird laut, stürzt bei Last ab“"


func richtzeit() -> float:
	return 2700.0


func fragen() -> Array:
	return FRAGEN_15


func ticket_zeilen() -> Array:
	return ZEILEN_15


func ticket_nr() -> String:
	return "#20261221-05"


func kunde() -> Dictionary:
	return {"name": "Frau Lange", "kuerzel": "JL", "rolle": "Studentin · Gaming-PC",
		"info": "Frau Lange, Studentin. Ihr Gaming-PC ist vier Jahre alt und schaltet beim Spielen ab.", "farbe": Color(0.25, 0.5, 0.45)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "lange"
	pc.temperatur_alarm.connect(_on_temperatur_alarm)
	return pc


## Verstaubter Kühler, eingetrocknete Paste. Stecker, Netzkabel und Schalter in Ordnung.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	(pc as GamingPC).set_eps(true)
	(pc as GamingPC).set_kuehlung(true, "alt")


func _on_temperatur_alarm(grad: float) -> void:
	var pc: GamingPC = Game.pc
	if pc.kuehlung_ok():
		return
	if not vorher_gemessen:
		vorher_gemessen = true
		log_event("Belastungstest: CPU %d °C – Überhitzung bestätigt" % roundi(grad))
	if grad >= GamingPC.TJ_MAX:
		notabschaltung = true


func _process(delta: float) -> void:
	super(delta)
	var pc = Game.pc
	if finished or not pc is GamingPC or last_ok:
		return
	if pc.last and pc.kuehlung_ok() and pc.last_zeit >= LASTTEST_DAUER and pc.max_temp_last < LASTTEST_MAX:
		last_ok = true
		log_event("Belastungstest bestanden: %s unter Last, max. %d °C" % [mmss(pc.last_zeit), roundi(pc.max_temp_last)])
		Game.msg("Belastungstest: 10 min unter Volllast, höchstens %d °C. Die Kühlung arbeitet wieder." % roundi(pc.max_temp_last))


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = (Game.pc as GamingPC).kuehlung_ok()


## Notabschaltung durch den Überhitzungsschutz ist kein Bedienfehler: kein Abzug.
func on_pc_off(clean: bool) -> void:
	if not clean and (Game.pc as GamingPC).thermisch_aus:
		if cur != null:
			cur = null
		log_event("Notabschaltung: CPU zu heiß")
		return
	super(clean)


func _objective() -> String:
	var pc = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not pc.kuehlung_ok():
		if not vorher_gemessen and not pc.side_open:
			return "Stelle das Fehlerbild nach: PC starten, am Bildschirm den Belastungstest laufen lassen, Temperatur beobachten."
		if not pc.side_open:
			return "Überhitzung bestätigt. Herunterfahren, Netzstecker ziehen, ESD-Armband anlegen, Gehäuse öffnen."
		return "Kühler reinigen, alte Wärmeleitpaste ersetzen, Kühler montieren."
	if pc.side_open:
		return "Kühlung instand gesetzt. Gehäuse schließen, dann Belastungstest (10 min) und dokumentieren [N]."
	if not last_ok:
		return "Funktionstest: Belastungstest 10 min, die CPU muss unter %d °C bleiben." % roundi(LASTTEST_MAX)
	return "Ordnungsgemäß herunterfahren, im Ticket dokumentieren [N] und übergeben."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not pc.kuehlung_ok():
		if not vorher_gemessen and not pc.side_open:
			if pc.state != OfficePC.S.RUNNING:
				return "Schließ Netz und Monitor (an die Grafikkarte) an und starte den PC. Am Desktop [E] am Monitor: Startmenü – Belastungstest."
			return "Setz dich an den Monitor [E] und starte im Startmenü den Belastungstest. Der Hardware-Monitor zeigt die CPU-Temperatur."
		if pc.state != OfficePC.S.OFF:
			return "Erst ordnungsgemäß herunterfahren, dann Netzstecker ziehen."
		if not pc.side_open:
			if pc.has_power():
				return "Bevor du ins Gehäuse greifst: Netzstecker ziehen. Dann das ESD-Armband auf der Werkbank anlegen."
			if not EsdArmband.angelegt:
				return "Leg das ESD-Armband an [E], es liegt auf der Werkbank. Dann das Glas-Seitenteil abnehmen."
			return "Nimm das Glas-Seitenteil ab [E]. Mit [R] am Seitenteil drehst du den PC, damit du hineinsehen kannst."
		if pc.staub:
			return "Kühler und Frontlüfter sind voller Staub. Druckluftspray liegt in der Schublade „Lüfter & Kühlung“."
		if pc.kuehler_montiert:
			return "Sauber – aber die Paste ist alt. Schraubendreher aus der Schublade „Werkzeug“, dann Kühler abschrauben [R]."
		if pc.wlp == "alt":
			return "Alte Paste entfernen: Isopropanol aus der Schublade „Kleinteile“, dann [E] an der CPU. Kühlerboden nicht vergessen."
		if pc.wlp == "entfernt":
			return "Neue Wärmeleitpaste aus der Schublade „Kleinteile“ holen, [E] an der CPU: etwa 0,2 g als Punkt oder X, keine geschlossene Form."
		return "Paste ist drauf. Kühler aufsetzen [E] und über Kreuz in halben Umdrehungen anziehen."
	if pc.side_open:
		return "Glas-Seitenteil anbringen, Netz und Monitor anschließen, starten und den Belastungstest laufen lassen."
	if not last_ok:
		return "Belastungstest im Startmenü starten und laufen lassen. [Z] Zeitraffer spart Wartezeit (die Arbeitszeit läuft mit)."
	return "Belastungstest beenden, ordnungsgemäß herunterfahren, Ticket ausfüllen, Kundin informieren."


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Staub und alte Paste, und das macht so viel aus? Dann stelle ich ihn auf ein kleines Brett und lasse ihn einmal im Jahr reinigen. Danke!"
	log_event("Kundin über Ursache informiert")
	talk_customer()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var pc: GamingPC = Game.pc
	match id:
		"fa":
			return true
		"mess1":
			return vorher_gemessen
		"esd":
			return case_opened and esd_ok and strom_ok
		"sicht":
			return case_opened
		"rein":
			return not pc.staub
		"wlp":
			return pc.wlp == "neu" and pc.kuehler_montiert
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
	var doc_core: bool = doc.get("fa", false) and doc.get("rein", false) and doc.get("wlp", false)
	var doc_ok: bool = false_claims.is_empty() and doc_core
	var in_time := game_time <= richtzeit()
	var sicher: bool = case_opened and esd_ok and strom_ok
	var bronze: bool = pc.kuehlung_ok() and nach
	var silver: bool = bronze and good >= 1 and last_ok and zu and doc_ok and doc.get("test1", false)
	var paste_gut: bool = pc.wlp_qualitaet >= 86.0
	var gold: bool = silver and sicher and doc.get("esd", false) and vorher_gemessen and doc.get("mess1", false) and informed and in_time and paste_gut
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: Kühler gereinigt, neue Wärmeleitpaste, Kühler montiert, Gerät gestartet"],
		[last_ok, "Belastungstest 10 min nach der Reparatur, CPU unter %d °C" % roundi(LASTTEST_MAX)],
		[good >= 1, "OS-Start mit Bild, ordnungsgemäß heruntergefahren"],
		[zu, "Gehäuse wieder verschlossen"],
		[doc_core, "Ticket: Fehleraufnahme, Reinigung und Wärmeleitpaste dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[vorher_gemessen and doc.get("mess1", false), "Sonderleistung: Fehlerbild vorher mit Belastungstest gemessen und dokumentiert"],
		[sicher and doc.get("esd", false), "Stromlos und mit ESD-Armband gearbeitet, im Ticket dokumentiert"],
		[informed, "Kundin über die Ursache informiert"],
		[paste_gut, "Wärmeleitpaste sauber verteilt (Wärmeableitung %d %%, mindestens 86 %%)" % roundi(pc.wlp_qualitaet)],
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
	var s := "Fragen stellen: laut, dann Abschaltung nur unter Last, schleichend über Monate, Teppich und Katze, nie gereinigt – alles spricht für Überhitzung. "
	s += "An der Werkbank anschließen (Monitor an die Grafikkarte), am Bildschirm den Belastungstest starten und den Hardware-Monitor beobachten: über 90 °C, Throttling, dann Notabschaltung. Messwert ins Ticket. "
	s += "Netzstecker ziehen, ESD-Armband anlegen, Glas-Seitenteil abnehmen. Kühler und Frontlüfter mit Druckluft ausblasen (Lüfter festhalten). "
	s += "Kühler abschrauben, alte Paste von CPU und Kühlerboden mit Isopropanol entfernen, etwa 0,2 g neue Paste als Punkt oder X auftragen (kein Ring, der schließt Luft ein), Kühler über Kreuz in halben Umdrehungen verschrauben. "
	s += "Gehäuse schließen, starten, Belastungstest 10 min: jetzt um 70 °C. Herunterfahren. Kein neuer Kühler, kein Netzteil nötig, Lüfterkurve bleibt. Ticket wahrheitsgemäß, Kundin zu Standort und Wartung beraten."
	return s
