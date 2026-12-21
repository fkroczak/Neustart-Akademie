class_name Fall12
extends Fall1
## Auftrag 1.2: „Geht an, aber kein Bild“ – Gaming-PC mit Grafikkarte, der Monitor hing am
## Mainboard-Ausgang (iGPU). Bei verbauter Grafikkarte schaltet das UEFI die iGPU ab, also „Kein Signal“.
## Fehlerkatalog: hw-bild-an-igpu. Ablauf, Zeit und Ticket wie Fall1; eigene Falldaten und Bewertung.
## Keine Koordinaten; das Gerät baut GamingPC.

const AUFTRAG_ID_12 := "1.2"
const TITEL_12 := "Auftrag 1.2: „Geht an, aber kein Bild“"
const RICHTZEIT_12 := 900.0      ## 15 min Spielzeit

const FRAGEN_12 := [
	{"id": "was", "frage": "Was genau passiert, wenn Sie den PC einschalten?",
		"antwort": "Die Lüfter drehen, die Beleuchtung geht an, es piept einmal kurz – wie immer. Aber der Monitor bleibt schwarz und zeigt „Kein Signal“.",
		"notiz": "Ein kurzer Signalton heißt: POST in Ordnung. Der PC läuft, nur das Bild kommt nicht am Monitor an."},
	{"id": "seit", "frage": "Hat sich vor dem Problem etwas verändert?",
		"antwort": "Ich hatte den PC am Wochenende bei einem Freund. Dort lief alles. Zu Hause habe ich alles wieder angesteckt – seitdem kein Bild.",
		"notiz": "Neu verkabelt: Wo genau steckte das Bildkabel?"},
	{"id": "wo", "frage": "Wo haben Sie das Monitorkabel am PC eingesteckt?",
		"antwort": "Hinten oben, in die HDMI-Buchse neben den USB-Anschlüssen. Da war bei meinem alten PC auch immer der Monitor dran.",
		"notiz": "Oben an der I/O-Blende sitzen die Mainboard-Ausgänge (iGPU). Prüfen, ob eine Grafikkarte verbaut ist, und das Fehlerbild genauso nachstellen."},
	{"id": "monitor", "frage": "Funktioniert der Monitor an einem anderen Gerät?",
		"antwort": "Ja, meine Spielkonsole läuft daran ganz normal, mit demselben Kabel.",
		"notiz": "Monitor und Kabel sind sehr wahrscheinlich in Ordnung."},
	{"id": "daten", "frage": "Sind wichtige Daten auf dem Gerät – gibt es eine Sicherung?",
		"antwort": "Spielstände und meine Abschlussarbeit. Die Arbeit liegt zum Glück auch in der Cloud.",
		"notiz": "Datensicherung ansprechen ist professionell (Haftung, DSGVO)."},
	# Fangfrage: voreiliger Teiletausch ohne Befund
	{"id": "grafik", "falle": true, "frage": "Dann ist bestimmt die Grafikkarte kaputt – soll ich gleich eine neue bestellen?",
		"antwort": "Was? Die war richtig teuer! Ist die wirklich hin?",
		"notiz": "Falle: Ein kurzer Signalton heißt POST in Ordnung. Erst prüfen, dann Teile tauschen – Methode vor Glück."},
]

const ZEILEN_12 := [
	{"id": "fa", "text": "Fehleraufnahme: Gerät startet (1 kurzer Signalton), Monitor zeigt „Kein Signal“ (Kundenangabe: nach Neuverkabelung)"},
	{"id": "nachgestellt", "text": "Fehlerbild nachgestellt: Monitor am Mainboard-Ausgang – „Kein Signal“, obwohl der PC läuft"},
	{"id": "monitor", "text": "Monitor der Kundin defekt – Austausch empfohlen"},
	{"id": "ursache", "text": "Ursache: Bildkabel am Mainboard-Ausgang (iGPU) statt an der Grafikkarte; bei verbauter Grafikkarte ist die iGPU abgeschaltet"},
	{"id": "kabel", "text": "HDMI-Kabel defekt – ersetzt"},
	{"id": "bios", "text": "BIOS: Primäre Anzeige auf iGPU umgestellt"},
	{"id": "inst", "text": "Instandsetzung: Monitor an einen Ausgang der Grafikkarte (DisplayPort/HDMI) angeschlossen"},
	{"id": "test1", "text": "Funktionstest: Kaltstart mit Bild über die Grafikkarte, OS-Start i. O., ordnungsgemäß heruntergefahren"},
	{"id": "gpu", "text": "Grafikkarte defekt – Austausch empfohlen"},
	{"id": "kunde", "text": "Kundin informiert: Monitor gehört an die Grafikkarte, nicht an die Mainboard-Buchsen"},
]

## Monitor zeigte ein Bild über die Grafikkarte (Fehler behoben)
var bild_ok := false
## Fehlerbild nachgestellt: PC lief, Monitor am Mainboard-Ausgang meldete „Kein Signal“
var nachgestellt := false


func _init() -> void:
	last_line = "Hallo! Mein Gaming-PC läuft – Lüfter, Beleuchtung, alles. Aber der Monitor bleibt schwarz. Können Sie sich das ansehen?"


func auftrag_id() -> String:
	return AUFTRAG_ID_12


func titel() -> String:
	return TITEL_12


func richtzeit() -> float:
	return RICHTZEIT_12


func fragen() -> Array:
	return FRAGEN_12


func ticket_zeilen() -> Array:
	return ZEILEN_12


func ticket_nr() -> String:
	return "#20261221-02"


func kunde() -> Dictionary:
	return {"name": "Frau Demir", "kuerzel": "FD", "rolle": "Privatkundin · Gaming-PC", "schild": "Frau Demir (Kundin)",
		"info": "Frau Demir, Privatkundin. Hat ihren Gaming-PC mitgebracht, das Netzkabel steckt noch.", "farbe": Color(0.55, 0.25, 0.35)}


func neuer_pc() -> OfficePC:
	return GamingPC.new()


## Am Gerät selbst ist alles in Ordnung: Kabel steckt fest, Schalter auf I. Der Fehler liegt in der
## Verkabelung beim Kunden – in der Werkstatt muss der Spieler den richtigen Ausgang selbst wählen.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)


func _ursache_bekannt() -> bool:
	return bild_ok


func _process(delta: float) -> void:
	super(delta)
	if finished or Game.pc == null:
		return
	var pc: OfficePC = Game.pc
	if pc.state == OfficePC.S.OFF:
		return
	for m in Game.monitors:
		if m.shows_desktop():
			if not bild_ok:
				bild_ok = true
				log_event("Bild über die Grafikkarte: %s" % m.model_name)
		elif not nachgestellt and m.has_power():
			var src = m.current_source(pc)
			if src != null and src[1].device == pc and src[1].video and not pc.liefert_bild(src[1]):
				nachgestellt = true
				log_event("Fehlerbild nachgestellt: %s ohne Signal" % src[1].label_text)


func _objective() -> String:
	if not ticket_created or not pc_on_bench or (carrying and bild_ok):
		return super()
	if carrying:
		return "Trage den PC zu einer Werkbank und stelle ihn ab [E]. Welche Bildausgänge hat das Gerät?"
	if not bild_ok:
		return "Der PC startet – finde heraus, warum kein Bild ankommt."
	return "Teste das Gerät gründlich, dokumentiere im Ticket [N] und übergib es der Kundin."


func _tipp_text() -> String:
	var pc: OfficePC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if Game.cables["power"].plug_a.state != "plugged":
		return "Der PC braucht Strom: Steck das Kundenkabel in eine Steckdose im Kabelkanal der Werkbank."
	if not nachgestellt and not bild_ok:
		return "Stell das Fehlerbild nach, wie die Kundin es beschreibt: Monitor ans Netz, Kabel in die HDMI-Buchse oben an der I/O-Blende, PC starten."
	if not bild_ok:
		return "Kein Signal am Mainboard-Ausgang. Schau durch die Glasseite [F]: Steckt eine Grafikkarte? Ihre Ausgänge liegen hinten waagerecht in den Slotblenden."
	if pc.state != OfficePC.S.OFF:
		return "Fahr den PC ordnungsgemäß herunter: kurz auf die Power-Taste drücken, nicht 4 s halten."
	if not doc.get("test1", false):
		return "Dokumentiere im Ticket [N] nur, was du wirklich festgestellt und getan hast. Monitor, Kabel und Grafikkarte sind in Ordnung."
	if not informed:
		return "Erkläre Frau Demir, an welchen Anschluss der Monitor gehört, bevor du übergibst."
	return "Alles erledigt? Bring den PC zum Tresen und übergib ihn."


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Ach so! Die oberen Buchsen gehören zum Mainboard, und weil die Grafikkarte drinsteckt, bleiben die dunkel. Ab jetzt kommt der Monitor unten an die Grafikkarte. Danke!"
	log_event("Kundin über Ursache informiert")
	talk_customer()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	match id:
		"fa":
			return true
		"nachgestellt":
			return nachgestellt
		"ursache", "inst":
			return bild_ok
		"test1":
			return good >= 1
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
	var doc_core: bool = doc.get("fa", false) and doc.get("ursache", false) and doc.get("inst", false)
	var doc_ok: bool = false_claims.is_empty() and doc_core
	var in_time := game_time <= richtzeit()
	var bronze := bild_ok
	var silver: bool = bronze and good >= 1 and doc_ok and doc.get("test1", false)
	var gold: bool = silver and nachgestellt and doc.get("nachgestellt", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: Bild über einen Ausgang der Grafikkarte"],
		[good >= 1, "Kaltstart mit Bild, OS-Start beobachtet, ordnungsgemäß heruntergefahren"],
		[doc_core, "Ticket: Fehleraufnahme, Ursache und Instandsetzung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[nachgestellt, "Sonderleistung: Fehlerbild nachgestellt (Mainboard-Ausgang, „Kein Signal“) vor dem Umstecken"],
		[doc.get("nachgestellt", false), "Ticket: nachgestelltes Fehlerbild dokumentiert"],
		[informed, "Kundin über die Ursache informiert"],
		[in_time, "Innerhalb der Richtzeit (%s / %s)" % [mmss(game_time), mmss(richtzeit())]],
	]
	var points: int = {"gold": 100, "silber": 75, "bronze": 50, "keine": 0}[medal]
	points += asked.size() * 2
	for m in malus:
		points += m[0]
	var aw := int(ceil(game_time / (AW_MINUTEN * 60.0)))
	return {"medal": medal, "criteria": crit, "false_claims": false_claims, "points": points,
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": good, "time": game_time}


func _idealer_weg() -> String:
	var s := "Offene Fragen stellen: Ein kurzer Signalton heißt POST in Ordnung, der PC läuft also. Die Kundin hat den Monitor „hinten oben“ angesteckt – das ist die I/O-Blende des Mainboards. "
	s += "Durch die Glasseite (Nahansicht [F]) ist eine Grafikkarte zu sehen; ihre Ausgänge liegen waagerecht in den Slotblenden. Bei verbauter Grafikkarte schaltet das UEFI die Prozessorgrafik ab – HDMI, DisplayPort und USB-C am Mainboard bleiben dunkel. "
	s += "Fehlerbild nachstellen: Monitor an den Mainboard-HDMI, starten, „Kein Signal“ bestätigen, ordnungsgemäß herunterfahren. "
	s += "Dann den Monitor an DisplayPort oder HDMI der Grafikkarte, Kaltstart, OS-Start abwarten, herunterfahren. "
	s += "Monitor, Kabel und Grafikkarte sind nicht defekt, im BIOS ist nichts zu ändern, das Gehäuse bleibt zu. Ticket wahrheitsgemäß ausfüllen, Kundin auf den richtigen Anschluss hinweisen, übergeben."
	return s
