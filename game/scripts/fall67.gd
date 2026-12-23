class_name Fall67
extends FallAdmin
## Auftrag 6.7: „Drucker druckt nur wirre Zeichen“ – interner Auftrag: Nach dem Neuaufsetzen des Werkstatt-PCs hat
## Jonas den Werkstatt-Laser mit „Drucker hinzufügen“ eingerichtet; Fenster OS wählte den Treiber „Kronwerk Universal
## PS“. Das Gerät spricht nur PCL 6 und PCL 5e: Jede Seite kommt als PostScript-Code im Klartext heraus. Methode:
## Ausgabefach ansehen, Konfigurationsseite (Druckersprachen), Druckverwaltung: Treiber auf „LaserPro 400 PCL6“,
## Testseite und Ausgabefach prüfen. Fallen: Werkseinstellungen, Treiber für das Vorgängermodell (kein Duplex).
## Fehlerkatalog: peri-druckertreiber. Koordinaten: PC am Stellplatz von Werkbank 2.

const RICHTIG := "Kronwerk LaserPro 400 PCL6"
const FALSCH := "Kronwerk Universal PS"

const FRAGEN_67 := [
	{"id": "was", "frage": "Was genau kommt aus dem Drucker?",
		"antwort": "Stapelweise Seiten mit so Code drauf, „%!PS-Adobe“ und so. Für eine Seite Rechnung kamen vierzehn Blätter.",
		"notiz": "PostScript-Code als Text: Treiber spricht PostScript, das Gerät versteht es nicht."},
	{"id": "seit", "frage": "Seit wann? Was wurde geändert?",
		"antwort": "Seit heute früh. Jonas hat gestern den Werkstatt-PC neu aufgesetzt und den Drucker wieder hinzugefügt.",
		"notiz": "Neuinstallation: Druckertreiber prüfen (Druckverwaltung, Treibername)."},
	{"id": "andere", "frage": "Druckt es von anderen PCs normal?",
		"antwort": "Vom Ticket-PC vorne schon, ganz normal.",
		"notiz": "Gerät in Ordnung, Problem liegt am Werkstatt-PC (Treiber)."},
	# Fangfrage
	{"id": "reset", "falle": true, "frage": "Ich setze den Drucker auf Werkseinstellungen zurück, ja?",
		"antwort": "Und dann wieder IP, Scan-Ziel und alles neu? Vorne druckt er doch normal …",
		"notiz": "Falle: Das Gerät ist in Ordnung, der Fehler sitzt im Treiber am PC."},
]

const ZEILEN_67 := [
	{"id": "fa", "text": "Anfrage: Werkstatt-Laser druckt vom Werkstatt-PC nur wirre Zeichen"},
	{"id": "befund", "text": "Befund: Treiber „Kronwerk Universal PS“ am PC, Gerät spricht nur PCL 6/PCL 5e (Konfigurationsseite)"},
	{"id": "reset", "text": "Drucker auf Werkseinstellungen zurückgesetzt"},
	{"id": "inst", "text": "Treiber auf „Kronwerk LaserPro 400 PCL6“ geändert"},
	{"id": "test1", "text": "Test: Testseite sauber, Duplexeinheit und Fach 2 erkannt"},
	{"id": "kunde", "text": "Meister und Jonas informiert: Treiber passend zu Modell und Druckersprache wählen"},
]

var ausgabe_vorher := false   ## Zeichensalat im Ausgabefach gesehen
var konfig := false           ## Konfigurationsseite gelesen (Druckersprachen)
var test_ok := false          ## saubere Testseite mit dem richtigen Treiber im Ausgabefach gesehen


func _init() -> void:
	last_line = "Moin! Der Werkstatt-Laser druckt vom Werkstatt-PC nur noch Zeichensalat. Der Papierstapel ist schon leer."


func auftrag_id() -> String:
	return "6.7"


func titel() -> String:
	return "Auftrag 6.7: „Drucker druckt nur wirre Zeichen“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_67


func ticket_zeilen() -> Array:
	return ZEILEN_67


func ticket_nr() -> String:
	return "#20261222-67"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der Werkstatt-Laser druckt vom Werkstatt-PC nur Zeichensalat.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


func _drucker() -> Drucker:
	return Game.net.drucker if Game.net else null


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	ad_geoeffnet_flag = true
	var b: Workbench = Game.benches[1]
	pc_on_bench = true
	bench = b
	Game.bench = b
	Game.strip = b.duct
	pc.global_position = b.pc_spot()
	pc.rotation.y = b.global_rotation.y
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	b.duct.sockets[0].try_insert(c13.cable.other(c13))
	b.duct.sockets[1].try_insert(b.cables["mpower"].plug_a)
	pc.port("dp").try_insert(b.cables["dp"].plug_a)
	b.monitor.port_by_type("dp").try_insert(b.cables["dp"].plug_b)
	pc.port("usb2_1").try_insert(b.cables["kbd"].plug_a)
	pc.port("usb2_2").try_insert(b.cables["mouse"].plug_a)
	var patch: Cable = b.spawn_patch(null)
	pc.port("rj45").try_insert(patch.plug_a)
	b.duct.jacks[0].try_insert(patch.plug_b)
	_werkstatt_rangieren()
	var dr := _drucker()
	if dr:
		dr.treiber = FALSCH
		dr.ausgabe = ["14 Seiten Zeichensalat: „%!PS-Adobe-3.0 … %%Creator: Kronwerk Universal … /showpage“ – der PostScript-Code ist als Text gedruckt."]


func _exit_tree() -> void:
	super()
	var dr := _drucker()
	if dr:
		dr.treiber = Drucker.TREIBER[0]
		dr.ausgabe = []


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir! Der Werkstatt-PC steht auf Werkbank 2, der Drucker neben dem Serverschrank."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. PC auf Werkbank 2, Drucker neben dem Serverschrank." % ticket_nr())


func ausgabe_angesehen(letzte: String) -> void:
	var dr := _drucker()
	if "Zeichensalat" in letzte and not ausgabe_vorher:
		ausgabe_vorher = true
		log_event("Ausgabefach: PostScript-Code als Text gedruckt")
	elif dr and dr.treiber == RICHTIG and "sauber" in letzte and not test_ok:
		test_ok = true
		log_event("Ausgabefach: Testseite sauber, Duplex und Fach 2 erkannt")


func drucker_konfig(_dhcp: bool) -> void:
	if not konfig:
		konfig = true
		log_event("Konfigurationsseite: Druckersprachen PCL 6, PCL 5e – kein PostScript")


func drucker_treiber(t: String) -> void:
	if t != RICHTIG:
		test_ok = false


func _behoben() -> bool:
	var dr := _drucker()
	return dr != null and dr.treiber != FALSCH


func _sauber() -> bool:
	var dr := _drucker()
	return dr != null and dr.treiber == RICHTIG


func _ursache_bekannt() -> bool:
	return konfig or _behoben()


func informieren_text() -> String:
	return "Hinweis: Treiber passend zu Modell und Druckersprache"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Also nicht irgendeinen Treiber nehmen, sondern den fürs Modell. Sag ich Jonas. Danke!"
	log_event("Meister informiert (Druckertreiber)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was kommt aus dem Drucker?"
	if not _behoben():
		return "Ausgabefach und Konfigurationsseite am Drucker, Treiber in der Druckverwaltung (printmanagement.msc)."
	if not _sauber():
		return "Testseite: Fehlen Duplex oder Fach 2? Treiber passend zum Modell M400dn wählen."
	if not test_ok:
		return "Testseite drucken und im Ausgabefach prüfen."
	return "Ticket [N], Meister informieren, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was kommt heraus, seit wann, druckt es von anderen PCs?"
	if not ausgabe_vorher and not _behoben():
		return "Am Drucker [E]: Ausgabefach ansehen. Was steht auf den Seiten?"
	if not konfig and not _behoben():
		return "Konfigurationsseite drucken: Welche Druckersprachen kann das Gerät?"
	if not _behoben():
		return "Werkstatt-PC: Win+R printmanagement.msc, Spalte Treibername – „Treiber ändern“."
	if not _sauber():
		return "Der PCL5-Treiber ist fürs Vorgängermodell: kein Duplex, kein Fach 2. Den PCL6-Treiber für den LaserPro 400 nehmen."
	if not test_ok:
		return "Testseite drucken, dann am Drucker ins Ausgabefach sehen."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return konfig and ausgabe_vorher
		"inst":
			return _sauber()
		"test1":
			return test_ok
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
	var bronze: bool = _behoben()
	var silver: bool = _sauber() and test_ok and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var methode: bool = ausgabe_vorher and konfig and doc.get("befund", false)
	var gold: bool = silver and methode and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Kein PostScript-Treiber mehr: Seiten lesbar"],
		[_sauber(), "Treiber passend zum Modell (LaserPro 400 PCL6: Duplex, Fach 2)"],
		[test_ok, "Funktionstest: Testseite im Ausgabefach geprüft"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[methode, "Sonderleistung: Ausgabe und Druckersprachen geprüft, Ursache belegt"],
		[informed, "Meister informiert"],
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
	var s := "Fragen: was kommt heraus (PostScript-Code), seit wann (PC neu aufgesetzt), druckt es von anderen PCs (ja). Nicht auf Werkseinstellungen zurücksetzen. "
	s += "Am Drucker: Ausgabefach (Zeichensalat), Konfigurationsseite: Druckersprachen PCL 6 und PCL 5e, kein PostScript. "
	s += "Werkstatt-PC: printmanagement.msc, Treibername „Kronwerk Universal PS“. Treiber ändern auf „Kronwerk LaserPro 400 PCL6“ – der PCL5-Treiber ist fürs Vorgängermodell (kein Duplex, kein Fach 2). "
	s += "Testseite drucken, im Ausgabefach prüfen. Ticket, Meister informieren."
	return s
