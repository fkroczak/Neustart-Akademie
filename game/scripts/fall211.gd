class_name Fall211
extends Fall13
## Auftrag 2.11: „Geht beim Spielen aus, riecht verbrannt“ – Herr Weber hat seine Grafikkarte vor Monaten selbst
## eingebaut; der 12V-2x6-Stecker des Netzteilkabels saß nie ganz (rund 1 mm Spalt). Unter Volllast wurden die
## Kontakte heiß, der Stecker ist verschmort; jetzt schaltet der PC nach rund einer Minute Last ab (Schutzabschaltung
## des Netzteils). Methode: Fehlerbild unter Last nachstellen, stromlos und mit ESD öffnen, Stecker ansehen
## (verfärbt, angeschmolzen), abziehen, Buchse der Karte prüfen, verschmortes Kabel ersetzen (Originalkabel aus dem
## Netzteil-Zubehör des Kunden), bis zum Klick stecken, 10 min Belastungstest. Falle: altes Kabel wieder stecken.
## Fehlerkatalog: hw-12v-verschmort. Keine Koordinaten; Zustand in GpuStrom, Stecker in NetzteilKabel.

const LASTTEST_DAUER := 600.0
const BIS_AUS := 60.0            ## s Spielzeit Volllast mit verschmortem Stecker bis zur Abschaltung

const FRAGEN_211 := [
	{"id": "was", "frage": "Was genau passiert?",
		"antwort": "Beim Spielen geht der PC nach ein, zwei Minuten einfach aus. Im Büro geht alles. Und seit gestern riecht es komisch, wie verbranntes Plastik.",
		"notiz": "Abschaltung unter Last, Brandgeruch: sofort stromlos prüfen. Fehlerbild mit dem Belastungstest nachstellen."},
	{"id": "einbau", "frage": "Wurde am PC zuletzt etwas eingebaut?",
		"antwort": "Die Grafikkarte habe ich im Sommer selbst eingebaut. Der Stromstecker ging schwer rein, ich wollte nichts kaputt machen.",
		"notiz": "Selbst eingebaut, Stecker ging schwer: vermutlich nie ganz eingerastet."},
	{"id": "zubehoer", "frage": "Haben Sie noch das Zubehör vom Netzteil, also die Kabel?",
		"antwort": "Ja, der Karton liegt im Auto. Moment … hier, da ist noch ein zweites 12V-2x6-Kabel drin.",
		"notiz": "Originales 12V-2x6-Kabel aus dem Netzteil-Zubehör vom Kunden erhalten (passend zum modularen Netzteil)."},
	# Fangfrage
	{"id": "stecken", "falle": true, "frage": "Ich drücke den Stecker einfach richtig rein, dann passt das wieder, oder?",
		"antwort": "Wenn er schon verschmort riecht? Ist das nicht gefährlich?",
		"notiz": "Falle: Verschmorte Kontakte haben einen hohen Übergangswiderstand und werden wieder heiß. Kabel ersetzen."},
]

const ZEILEN_211 := [
	{"id": "fa", "text": "Fehleraufnahme: PC schaltet unter Last nach 1–2 min ab, Brandgeruch"},
	{"id": "befund", "text": "Befund: 12V-2x6-Stecker des Netzteilkabels verschmort (saß nicht ganz), Buchse der Karte unbeschädigt"},
	{"id": "netzteil", "text": "Netzteil defekt, Austausch empfohlen"},
	{"id": "inst", "text": "Instandsetzung: verschmortes 12V-2x6-Kabel ersetzt (Original-Zubehör), bis zum Einrasten gesteckt"},
	{"id": "alt", "text": "12V-2x6-Stecker nachgedrückt"},
	{"id": "test1", "text": "Funktionstest: Start, Bild über Grafikkarte, OS-Start i. O."},
	{"id": "last", "text": "Belastungstest: 10 min Volllast ohne Abschaltung"},
	{"id": "kunde", "text": "Kunde informiert: Stecker immer bis zum Klick, Kabel nicht direkt am Stecker knicken"},
]

var abschaltung := false    ## Abschaltung unter Last vor der Reparatur gesehen
var last_ok := false
var _last_t := 0.0


func _init() -> void:
	last_line = "Hallo! Mein PC geht beim Spielen einfach aus. Und es riecht so komisch verbrannt …"


func auftrag_id() -> String:
	return "2.11"


func titel() -> String:
	return "Auftrag 2.11: „Geht beim Spielen aus, riecht verbrannt“"


func richtzeit() -> float:
	return 2700.0


func fragen() -> Array:
	return FRAGEN_211


func ticket_zeilen() -> Array:
	return ZEILEN_211


func ticket_nr() -> String:
	return "#20261222-211"


func kunde() -> Dictionary:
	return {"name": "Herr Weber", "kuerzel": "HW", "rolle": "Privatkunde · Gaming-PC",
		"info": "Herr Weber, Privatkunde. PC geht unter Last aus, Brandgeruch.", "farbe": Color(0.45, 0.32, 0.28)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "weber"
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	var g: GamingPC = pc
	g.set_eps(true)
	g.gpu_strom.set_verschmort(true)


func ask_question(id: String) -> void:
	super(id)
	if id == "zubehoer" and not werkzeug.has(GpuStrom.NEUES_KABEL):
		werkzeug[GpuStrom.NEUES_KABEL] = true
		log_event("Kunde gibt das 12V-2x6-Kabel aus dem Netzteil-Zubehör mit")


func _gs() -> GpuStrom:
	return (Game.pc as GamingPC).gpu_strom


func _kabel_ab() -> bool:
	return (Game.pc as GamingPC).verkabelung.gpu_ab


func _process(delta: float) -> void:
	super(delta)
	if finished or not Game.pc is GamingPC:
		return
	var pc: GamingPC = Game.pc
	var gs := _gs()
	if pc.state != OfficePC.S.RUNNING or not pc.last:
		_last_t = 0.0
		return
	if gs.verschmort:
		_last_t += delta * Game.speed
		if _last_t >= BIS_AUS:
			_last_t = 0.0
			pc.last = false
			if not abschaltung and not gs.alt_wieder:
				abschaltung = true
				log_event("Unter Last nach %s abgeschaltet (Fehlerbild bestätigt)" % mmss(BIS_AUS))
			Game.msg("Schlagartig aus – und es riecht verbrannt. Sofort Netzstecker ziehen und nachsehen.")
			pc._off(false)
	elif not last_ok and pc.last_zeit >= LASTTEST_DAUER:
		last_ok = true
		log_event("Belastungstest bestanden: %s Volllast ohne Abschaltung" % mmss(pc.last_zeit))
		Game.msg("Belastungstest: 10 min Volllast ohne Abschaltung.")


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _gs().kabel_neu


func _behoben() -> bool:
	return _gs().kabel_neu and _gs().sitzt and not _gs().verschmort and not _kabel_ab()


func _good() -> int:
	var good := 0
	for c in cycles:
		if c.get("nach_reparatur", false) and c["with_image"] and c["clean"]:
			good += 1
	return good


func _objective() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var gs := _gs()
	if gs.verschmort and not abschaltung and not gs.befund:
		return "Fehlerbild nachstellen: starten, Belastungstest im Startmenü – oder gleich stromlos nachsehen."
	if gs.verschmort or (_kabel_ab() and not gs.kabel_neu) or not gs.sitzt:
		if not Game.pc.side_open:
			return "Netzstecker ziehen, ESD-Armband, Glas-Seitenteil ab: 12V-2x6-Stecker der Grafikkarte ansehen."
		if gs.verschmort and _kabel_ab() and not werkzeug.has(GpuStrom.NEUES_KABEL):
			return "Ersatz für das verschmorte Kabel nötig – den Kunden nach dem Netzteil-Zubehör fragen."
		return "Verschmortes Kabel abziehen [R], Buchse prüfen [F], gegen das neue tauschen [R], aufsetzen und bis zum Klick eindrücken [E]."
	if not last_ok:
		return "Gehäuse zu, starten, 10 min Belastungstest ([Z] Zeitraffer)."
	return "Herunterfahren, dokumentieren [N], dem Kunden übergeben."


func _tipp_text() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var gs := _gs()
	if gs.verschmort and not gs.befund:
		return "Brandgeruch und Abschaltung unter Last: Hochstromstecker prüfen (12V-2x6 der Grafikkarte). Immer stromlos und mit ESD-Armband."
	if gs.verschmort and _kabel_ab() and not werkzeug.has(GpuStrom.NEUES_KABEL):
		return "Verschmorte Kabel nie wieder stecken. Modulare Netzteile haben Originalkabel im Zubehör – Kunde fragen."
	return super()


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Der Stecker saß nie richtig? Gut, dass nichts Schlimmeres passiert ist. Ab jetzt drücke ich bis zum Klick."
	log_event("Kunde informiert (Stecker bis zum Klick, nicht knicken)")
	talk_customer()


func _doc_truth(id: String, good: int, _r: bool) -> bool:
	var gs := _gs()
	match id:
		"fa":
			return true
		"befund":
			return gs.befund and gs.buchse_geprueft
		"netzteil":
			return false
		"inst":
			return _behoben()
		"alt":
			return gs.alt_wieder
		"test1":
			return good >= 1
		"last":
			return last_ok
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var gs := _gs()
	var good := _good()
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var aus: bool = Game.pc.state == OfficePC.S.OFF
	var bronze: bool = _behoben() and good >= 1
	var silver: bool = bronze and last_ok and aus and strom_ok and doc_core and doc.get("test1", false) and doc.get("last", false) and false_claims.is_empty()
	var gold: bool = silver and gs.befund and gs.buchse_geprueft and doc.get("befund", false) and esd_ok and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Verschmortes Kabel ersetzt, PC startet mit Bild"],
		[last_ok, "10 min Belastungstest ohne Abschaltung"],
		[strom_ok, "Stromlos gearbeitet"],
		[aus, "PC ordentlich heruntergefahren"],
		[doc_core and false_claims.is_empty(), "Ticket: Fehleraufnahme und Instandsetzung, keine falschen Angaben"],
		[gs.befund and gs.buchse_geprueft and doc.get("befund", false), "Sonderleistung: Stecker und Buchse der Karte geprüft und dokumentiert"],
		[esd_ok, "Mit ESD-Armband gearbeitet"],
		[informed, "Kunde informiert"],
		[in_time, "Innerhalb der Richtzeit (%s / %s)" % [mmss(game_time), mmss(richtzeit())]],
	]
	var points: int = {"gold": 100, "silber": 75, "bronze": 50, "keine": 0}[medal]
	for q in fragen():
		if asked.has(q["id"]) and not q.get("falle", false):
			points += 2
	for m in malus:
		points += m[0]
	if gs.alt_wieder:
		points -= 15
	var aw := int(ceil(game_time / (AW_MINUTEN * 60.0)))
	return {"medal": medal, "criteria": crit, "false_claims": false_claims, "points": points,
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": good, "time": game_time}


func _idealer_weg() -> String:
	var s := "Fragen: was passiert (aus unter Last, Brandgeruch), was wurde eingebaut (Karte selbst, Stecker ging schwer), Netzteil-Zubehör (zweites 12V-2x6-Kabel). "
	s += "Optional Fehlerbild kurz nachstellen (Belastungstest, aus nach etwa 1 min). Netzstecker ziehen, ESD-Armband, Seitenteil ab. "
	s += "12V-2x6-Stecker ansehen: verschmort, 1 mm Spalt. Abziehen, Buchse der Karte prüfen (blank, nicht verformt). Neues Originalkabel bis zum Klick stecken – das alte nie wieder. "
	s += "Gehäuse zu, Start, 10 min Belastungstest, herunterfahren, Ticket. Kunde: Stecker bis zum Klick, Kabel nicht direkt am Stecker knicken."
	return s
