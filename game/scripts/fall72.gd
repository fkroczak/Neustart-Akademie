class_name Fall72
extends Fall71
## Auftrag 7.2: „Ersatzplatte wird nicht übernommen“ – interner Auftrag (Kapitel 7 Server): Nach dem Ausfall von
## Laufwerk 3 hat der Azubi eine gebrauchte Platte aus einem ausgemusterten Server eingesteckt. Sie trägt noch dessen
## RAID-Konfiguration (Fremdkonfiguration, „Foreign“): Der Controller übernimmt sie nicht, das RAID 6 bleibt Degraded.
## Methode: Fernwartung lesen, Herkunft der Platte klären (Daten darauf noch gebraucht?), Fremdkonfiguration löschen,
## Platte als Hot-Spare zuweisen, Rebuild abwarten, „Optimal“ prüfen. Fallen: neu stecken, Fremdkonfiguration
## importieren. Fehlerbild: srv-raid-fremd. Koordinaten: Einschübe im Serverschrank (ServerRaid, Kind des Racks).

const SLOT_72 := 2   ## Einschub 3

const FRAGEN_72 := [
	{"id": "was", "frage": "Was ist genau passiert?",
		"antwort": "Gestern ist Laufwerk 3 ausgefallen. Jonas hat eine Platte aus dem Regal reingesteckt – aber die Fernwartung meckert immer noch.",
		"notiz": "Laufwerk 3 gestern ausgefallen, Azubi hat Ersatz aus dem Regal gesteckt, RAID weiter Degraded."},
	{"id": "herkunft", "frage": "Woher stammt die Ersatzplatte? Sind da Daten drauf, die wir noch brauchen?",
		"antwort": "Die ist aus dem alten RS-110, den wir letztes Jahr ausgemustert haben. Die Daten sind längst umgezogen und gesichert.",
		"notiz": "Ersatzplatte gebraucht aus dem ausgemusterten RS-110, Daten gesichert: darf gelöscht werden."},
	{"id": "laeuft", "frage": "Läuft die Dateiablage noch?",
		"antwort": "Ja, ganz normal. Nur die Mail von der Fernwartung kommt jede Stunde.",
		"notiz": "fs01 läuft, RAID 6 Degraded: eine Reserve fehlt noch."},
	# Fangfrage
	{"id": "stecken", "falle": true, "frage": "Ich ziehe die Platte und stecke sie einfach noch mal, okay?",
		"antwort": "Hat Jonas schon zweimal gemacht. Bringt nichts.",
		"notiz": "Falle: Neu stecken ändert nichts – die Fremdkonfiguration steht auf der Platte selbst."},
]

const ZEILEN_72 := [
	{"id": "fa", "text": "Meldung: RAID 6 Degraded, Ersatzlaufwerk in Einschub 3 wird nicht übernommen"},
	{"id": "befund", "text": "Befund: Laufwerk 3 (SN S2B7X41C) mit Fremdkonfiguration aus Alt-Server; Herkunft geklärt, Daten nicht benötigt"},
	{"id": "import", "text": "Fremdkonfiguration importiert, Laufwerk in den Verbund übernommen"},
	{"id": "neu", "text": "Laufwerk neu gesteckt, Rebuild läuft"},
	{"id": "inst", "text": "Fremdkonfiguration gelöscht, Laufwerk als Hot-Spare zugewiesen, Rebuild gestartet"},
	{"id": "test1", "text": "Test: Rebuild abgeschlossen, virtuelles Laufwerk „Optimal“"},
	{"id": "kunde", "text": "Werkstattleitung informiert: gebrauchte Ersatzplatten vor dem Einlagern löschen"},
]

var importiert := false
var geloescht := false
var herkunft_vor_loeschen := false


func _init() -> void:
	last_line = "Moin! Die Fernwartung meckert immer noch, obwohl Jonas gestern eine Ersatzplatte reingesteckt hat."


func auftrag_id() -> String:
	return "7.2"


func titel() -> String:
	return "Auftrag 7.2: „Ersatzplatte wird nicht übernommen“"


func richtzeit() -> float:
	return 2700.0


func fragen() -> Array:
	return FRAGEN_72


func ticket_zeilen() -> Array:
	return ZEILEN_72


func ticket_nr() -> String:
	return "#20261222-72"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Die Ersatzplatte im Server wird nicht übernommen.", "farbe": Color(0.25, 0.35, 0.3)}


## Wie 7.1, aber Einschub 3 trägt eine gebrauchte Platte mit Fremdkonfiguration.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	super(pc, c13)
	if raid:
		raid.zustand[SLOT] = "ok"
		raid.zustand[SLOT_72] = "fremd"
		raid.seriennr[SLOT_72] = ServerRaid.SN_FREMD
		raid.ersatz_fremd = true
		raid._leds_setzen()


func _getauscht() -> bool:
	return raid != null and raid.zustand[SLOT_72] in ["rebuild", "ok"]


func raid_gezogen(i: int, war: String) -> void:
	if war in ["ok", "rebuild"]:
		malus.append([-15, "Gesundes Laufwerk %d gezogen: RAID %s, die Redundanz war weg." % [i + 1, raid.status()]])


func bmc() -> void:
	add_time(30)
	var st := raid.status()
	log_gelesen = true
	if st == "Optimal" and _getauscht():
		optimal_geprueft = true
	var t := "Fernwartung RS-220 · Speicher · Controller RAID-8i\n\nVirtuelles Laufwerk 0: RAID 6, 8 × 2,4 TB, Status: %s\n" % st
	if "alt_vd" in raid.zustand:
		t += "Virtuelles Laufwerk 1: „VD_ALT“ (importiert), RAID 5, Status: Offline – 1 von 4 Laufwerken\n"
	t += "\n"
	for i in ServerRaid.SLOTS:
		var z: String = raid.zustand[i]
		var name_: String = {"ok": "Online", "defekt": "AUSGEFALLEN", "leer": "fehlt", "rebuild": "Rebuild %d %%" % int(raid.fortschritt * 100),
			"fremd": "Fremd (Foreign) – Konfiguration „VD_ALT“ eines anderen Controllers", "alt_vd": "Online in VD_ALT (Offline)",
			"bereit": "Bereit (unkonfiguriert)"}[z]
		t += "Laufwerk %d · SN %s · %s\n" % [i + 1, raid.seriennr[i] if z != "leer" else "–", name_]
	t += "\nEreignisprotokoll:\n21.12. 16:02  Laufwerk 3 (SN S4K1AA03): Failed – aus dem Verbund genommen\n21.12. 17:41  Laufwerk 3 eingesetzt (SN S2B7X41C): Fremdkonfiguration erkannt\n21.12. 17:41  Kein Rebuild: kein verfügbares Laufwerk (Hot-Spare fehlt)"
	var opts: Array = []
	for i in ServerRaid.SLOTS:
		var slot := i
		match raid.zustand[i]:
			"fremd":
				opts.append(["Laufwerk %d: Fremdkonfiguration importieren" % (i + 1), func(): importieren(slot)])
				opts.append(["Laufwerk %d: Fremdkonfiguration löschen" % (i + 1), func(): loeschen(slot)])
			"alt_vd":
				opts.append(["Virtuelles Laufwerk 1 „VD_ALT“ löschen", func(): alt_loeschen(slot)])
			"bereit":
				opts.append(["Laufwerk %d als globalen Hot-Spare zuweisen" % (i + 1), func(): hotspare(slot)])
	opts.append(["Aktualisieren", bmc])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC · Fernwartung RS-220", t, opts, "", "BMC")


func importieren(i: int) -> void:
	raid.fremd_importieren(i)
	importiert = true
	add_time(60)
	malus.append([-10, "Fremdkonfiguration importiert: Das alte RAID 5 „VD_ALT“ ist nur offline dazugekommen, der Server hat nichts davon."])
	log_event("BMC: Fremdkonfiguration von Laufwerk %d importiert (VD_ALT offline)" % (i + 1))
	bmc()


func loeschen(i: int) -> void:
	herkunft_vor_loeschen = asked.has("herkunft")
	raid.fremd_loeschen(i)
	geloescht = true
	add_time(20)
	log_event("BMC: Fremdkonfiguration von Laufwerk %d gelöscht%s" % [i + 1, "" if herkunft_vor_loeschen else " (Herkunft nicht geklärt)"])
	bmc()


func alt_loeschen(i: int) -> void:
	herkunft_vor_loeschen = asked.has("herkunft")
	raid.alt_vd_loeschen(i)
	geloescht = true
	add_time(30)
	log_event("BMC: VD_ALT gelöscht, Laufwerk %d bereit" % (i + 1))
	bmc()


func hotspare(i: int) -> void:
	raid.hotspare(i)
	add_time(20)
	Game.msg("Laufwerk %d ist Hot-Spare: Der Controller startet sofort den Rebuild." % (i + 1))
	bmc()


func informieren_text() -> String:
	return "Hinweis: gebrauchte Ersatzplatten vor dem Einlagern löschen"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Gute Idee. Ab jetzt wird jede Platte vor dem Einlagern gelöscht und beschriftet. Danke!"
	log_event("Werkstattleitung informiert (gebrauchte Platten vorher löschen)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was ist mit dem Server?"
	if not log_gelesen:
		return "Fernwartung am Werkstatt-PC (Stehpult): Wie sieht der Controller die Ersatzplatte?"
	if not _getauscht():
		return "Ersatzplatte in der Fernwartung freigeben und dem RAID zuweisen."
	if not _optimal():
		return "Rebuild abwarten ([Z] Zeitraffer), Status in der Fernwartung."
	if not optimal_geprueft:
		return "In der Fernwartung prüfen: virtuelles Laufwerk „Optimal“."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was ist passiert, woher stammt die Ersatzplatte, läuft die Ablage?"
	if not log_gelesen:
		return "Die Fernwartung zeigt, wie der Controller Laufwerk 3 sieht."
	if not _getauscht():
		return "„Fremd“ heißt: Auf der Platte steht die RAID-Konfiguration eines anderen Servers. Erst klären, ob die Daten weg dürfen, dann löschen und als Hot-Spare zuweisen."
	if not _optimal():
		return "Der Rebuild dauert. [Z] spult vor."
	return "Fernwartung: „Optimal“ prüfen, dann Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return log_gelesen and asked.has("herkunft")
		"import":
			return false
		"inst":
			return geloescht and _getauscht()
		"test1":
			return optimal_geprueft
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
	var sauber: bool = raid != null and raid.gezogen_gesund == 0 and not importiert
	var bronze: bool = _getauscht()
	var silver: bool = bronze and _optimal() and optimal_geprueft and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and herkunft_vor_loeschen and sauber and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Ersatzplatte übernommen (Rebuild läuft)"],
		[_optimal() and optimal_geprueft, "Funktionstest: Rebuild abgeschlossen, „Optimal“ geprüft"],
		[doc_core, "Ticket: Meldung und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[herkunft_vor_loeschen and doc.get("befund", false), "Sonderleistung: Herkunft der Platte vor dem Löschen geklärt"],
		[sauber, "Nichts importiert, kein gesundes Laufwerk gezogen"],
		[informed, "Werkstattleitung informiert"],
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
	var s := "Fragen: was ist passiert, woher stammt die Ersatzplatte (Alt-Server, Daten gesichert), läuft die Ablage? Nicht neu stecken – die Konfiguration steht auf der Platte. "
	s += "Fernwartung: Laufwerk 3, SN S2B7X41C, „Fremd“. Nicht importieren (holt nur das alte RAID 5 offline dazu), sondern Fremdkonfiguration löschen: Laufwerk „Bereit“. "
	s += "Als globalen Hot-Spare zuweisen: Rebuild startet sofort. Danach „Optimal“ prüfen. "
	s += "Ticket mit Seriennummer und Herkunft, Meister: gebrauchte Platten vor dem Einlagern löschen und beschriften."
	return s
