class_name Fall13
extends Fall1
## Auftrag 1.3: „Geht kurz an und sofort wieder aus“ – nach einem Kühlertausch steckt der
## EPS-12-V-Stecker (CPU, 4+4-Pin) nur lose auf. Ohne CPU-Strom laufen die Lüfter kurz an, dann schaltet
## das Gerät ab. Neu: Gehäuse öffnen, stromlos arbeiten, ESD-Armband (EsdArmband an jeder Werkbank).
## Fehlerkatalog: hw-eps-lose. Quelle Symptom/Ursache: Herstellerhinweise zu „PC geht kurz an und wieder
## aus“ (häufigste Ursache bei Umbau: CPU-Stromstecker lose), z. B. darkflash.com, Corsair-Ratgeber.
## Keine Koordinaten; das Gerät baut GamingPC.

const FRAGEN_13 := [
	{"id": "was", "frage": "Was genau passiert, wenn Sie den Einschaltknopf drücken?",
		"antwort": "Die Lüfter drehen kurz an, die Beleuchtung blitzt auf – und nach einer Sekunde ist alles wieder aus. Kein Piep, kein Bild.",
		"notiz": "Kurz an, sofort aus, kein Signalton: Der POST beginnt gar nicht. Stromversorgung von Mainboard und CPU prüfen."},
	{"id": "seit", "frage": "Hat sich vor dem Problem etwas verändert?",
		"antwort": "Ich habe am Wochenende einen größeren CPU-Kühler eingebaut. Dafür musste ich oben am Mainboard ein Kabel abziehen.",
		"notiz": "Umbau oben am Mainboard: Dort sitzt der EPS-12-V-Stecker der CPU. Gehäuse stromlos und mit ESD-Armband öffnen."},
	{"id": "stecker", "frage": "Haben Sie danach alle Stecker wieder eingesteckt?",
		"antwort": "Ich glaube schon. Einer ging schwer rein, den habe ich dann nur draufgesteckt, weil der Kühler im Weg war.",
		"notiz": "Stecker müssen einrasten. Den Sitz aller Stecker am Mainboard prüfen."},
	{"id": "daten", "frage": "Sind wichtige Daten auf dem Gerät – gibt es eine Sicherung?",
		"antwort": "Fotos und Spielstände. Eine externe Festplatte habe ich, aber die letzte Sicherung ist ein paar Monate her.",
		"notiz": "Datensicherung ansprechen ist professionell (Haftung, DSGVO)."},
	# Fangfrage: Bauteile tauschen ohne Befund
	{"id": "netzteil", "falle": true, "frage": "Klingt nach Netzteil. Soll ich Ihnen gleich ein stärkeres einbauen?",
		"antwort": "Das Netzteil lief doch vor dem Umbau einwandfrei ... Muss das sein?",
		"notiz": "Falle: Erst diagnostizieren. Der Fehler kam mit dem Umbau – dort zuerst nachsehen."},
]

const ZEILEN_13 := [
	{"id": "fa", "text": "Fehleraufnahme: Gerät geht kurz an und sofort wieder aus, kein Signalton (Kundenangabe: nach Kühlertausch)"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "psu", "text": "Netzteil defekt – getauscht"},
	{"id": "sicht", "text": "Sichtprüfung innen: EPS-12-V-Stecker (CPU, 4+4-Pin) nicht eingerastet"},
	{"id": "kuehler", "text": "CPU-Kühler falsch montiert – neu montiert"},
	{"id": "inst", "text": "Instandsetzung: EPS-12-V-Stecker bis zum Einrasten gesteckt"},
	{"id": "atx", "text": "ATX-24-Pin-Stecker neu gesteckt"},
	{"id": "test1", "text": "Funktionstest: Kaltstart mit Bild, OS-Start i. O., ordnungsgemäß heruntergefahren, Gehäuse verschlossen"},
	{"id": "mb", "text": "Mainboard defekt – Austausch empfohlen"},
	{"id": "kunde", "text": "Kunde informiert: Stromstecker am Mainboard müssen hörbar einrasten"},
]

## Kurzstart (Lüfter an, sofort aus) beobachtet
var kurz_gesehen := false
## Alle Griffe ins Gehäuse stromlos und mit ESD-Armband
var esd_ok := true
var strom_ok := true


func _init() -> void:
	last_line = "Guten Tag! Mein PC geht ganz kurz an und sofort wieder aus. Ich habe nur einen neuen Kühler eingebaut ... Können Sie helfen?"


func auftrag_id() -> String:
	return "1.3"


func titel() -> String:
	return "Auftrag 1.3: „Geht kurz an und sofort wieder aus“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_13


func ticket_zeilen() -> Array:
	return ZEILEN_13


func ticket_nr() -> String:
	return "#20261221-03"


func kunde() -> Dictionary:
	return {"name": "Herr Wolff", "kuerzel": "HW", "rolle": "Privatkunde · Gaming-PC",
		"info": "Herr Wolff, Privatkunde. Hat seinen Gaming-PC mit neuem CPU-Kühler mitgebracht.", "farbe": Color(0.3, 0.45, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := GamingPC.new()
	pc.os_benutzer = "wolff"
	pc.kurz_an.connect(_on_kurz_an)
	pc.eingriff.connect(_on_eingriff)
	return pc


## EPS-Stecker nur aufgesteckt, nicht eingerastet. Netzkabel und Schalter in Ordnung.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	(pc as GamingPC).set_eps(false)


func _on_kurz_an() -> void:
	kurz_gesehen = true
	log_event("Kurzstart: Lüfter an, nach 1 s aus, kein Signalton")


func _sicherheit_pruefen(was: String) -> void:
	if Game.pc.has_power():
		if strom_ok:
			malus.append([-10, "%s, während das Gerät am Netz hing – vorher Netzstecker ziehen!" % was])
		strom_ok = false
		Game.msg("GEFAHR: Das Gerät hängt noch am Netz! Erst Netzstecker ziehen.")
	if not EsdArmband.angelegt:
		if esd_ok:
			malus.append([-5, "%s ohne ESD-Armband – Risiko für Bauteile." % was])
		esd_ok = false
		Game.msg("Achtung: ohne ESD-Armband im Gehäuse! Das Armband liegt auf jeder Werkbank.")


func on_case_opened() -> void:
	log_event("Gehäuse geöffnet")
	case_opened = true
	_sicherheit_pruefen("Gehäuse geöffnet")


func _on_eingriff(_teil: String) -> void:
	_sicherheit_pruefen("Am Mainboard gearbeitet")


func _objective() -> String:
	var pc = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not ever_powered:
		if kurz_gesehen and not pc.side_open:
			return "Fehlerbild bestätigt. Netzstecker ziehen, ESD-Armband anlegen, Glas-Seitenteil abnehmen."
		if pc.side_open:
			return "Prüfe den Sitz der Stromstecker am Mainboard."
		return "Schließe den PC an und prüfe das Fehlerbild."
	if pc.side_open:
		return "Der PC startet. Gehäuse wieder schließen, testen und dokumentieren [N]."
	return "Teste das Gerät gründlich, dokumentiere im Ticket [N] und übergib es dem Kunden."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not ever_powered:
		if not kurz_gesehen:
			if Game.cables["power"].plug_a.state != "plugged":
				return "Steck das Kundenkabel in eine Steckdose im Kabelkanal und prüf das Fehlerbild mit der Power-Taste."
			return "Drück die Power-Taste und beobachte genau: Was machen Lüfter, LEDs und Signalton?"
		if not pc.side_open:
			if pc.has_power():
				return "Bevor du ins Gehäuse greifst: Netzstecker ziehen. Dann ESD-Armband (liegt auf der Werkbank) anlegen."
			if not EsdArmband.angelegt:
				return "Leg das ESD-Armband an [E], es liegt auf der Werkbank. Dann das Glas-Seitenteil abnehmen."
			return "Nimm das Glas-Seitenteil ab [E]. Mit [R] am Seitenteil drehst du den PC, damit du hineinsehen kannst."
		return "Der Kunde hat oben am Mainboard einen Stecker abgezogen. Prüf die Stromstecker in der Nahansicht [F]: Ist einer nicht eingerastet?"
	if pc.side_open:
		return "Der Fehler ist behoben. Glas-Seitenteil wieder anbringen, dann Netz, Monitor (an die Grafikkarte) und testen."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Der Stecker oben am Mainboard war das also! Ich dachte, draufstecken reicht. Nächstes Mal drücke ich, bis es klickt. Danke!"
	log_event("Kunde über Ursache informiert")
	talk_customer()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	match id:
		"fa":
			return true
		"esd":
			return case_opened and esd_ok and strom_ok
		"sicht", "inst":
			return ever_powered
		"test1":
			return good >= 1 and not Game.pc.side_open
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var good := 0
	for c in cycles:
		if c["with_image"] and c["clean"]:
			good += 1
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var zu: bool = not Game.pc.side_open
	var doc_core: bool = doc.get("fa", false) and doc.get("sicht", false) and doc.get("inst", false)
	var doc_ok: bool = false_claims.is_empty() and doc_core
	var in_time := game_time <= richtzeit()
	var sicher: bool = case_opened and esd_ok and strom_ok
	var bronze := ever_powered
	var silver: bool = bronze and good >= 1 and zu and doc_ok and doc.get("test1", false)
	var gold: bool = silver and sicher and doc.get("esd", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, _text_behoben()],
		[good >= 1, "Kaltstart mit Bild, OS-Start beobachtet, ordnungsgemäß heruntergefahren"],
		[zu, "Gehäuse wieder verschlossen"],
		[doc_core, "Ticket: Fehleraufnahme, Befund und Instandsetzung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[sicher, "Sonderleistung: stromlos und mit ESD-Armband im Gehäuse gearbeitet"],
		[doc.get("esd", false), "Ticket: Arbeitsschutz dokumentiert"],
		[informed, "%s über die Ursache informiert" % ("Kundin" if str(kunde()["name"]).begins_with("Frau") else "Kunde")],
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


## Text des Bronze-Kriteriums (abgeleitete Fälle mit anderem Bauteil überschreiben ihn)
func _text_behoben() -> String:
	return "Fehler behoben: EPS-12-V-Stecker eingerastet, Gerät startet (POST, 1× kurz)"


func _idealer_weg() -> String:
	var s := "Fragen stellen: kurz an, sofort aus, kein Signalton – der POST beginnt nicht. Der Kunde hat oben am Mainboard einen Stecker abgezogen. "
	s += "An der Werkbank anschließen und das Fehlerbild einmal bestätigen. Dann Netzstecker ziehen, ESD-Armband anlegen, Glas-Seitenteil abnehmen. "
	s += "Nahansicht [F] auf die Stecker: Der EPS-12-V-Stecker (CPU, 4+4-Pin) oben links sitzt schief, die Rastnase ist nicht eingerastet. Eindrücken, bis es klickt. Der ATX-24-Pin sitzt fest. "
	s += "Gehäuse schließen, Netzkabel und Monitor an die Grafikkarte, Kaltstart: 1× kurz, Bild, OS-Start, ordnungsgemäß herunterfahren. "
	s += "Netzteil, Kühler und Mainboard sind in Ordnung. Ticket wahrheitsgemäß ausfüllen, Kunden informieren, übergeben."
	return s
