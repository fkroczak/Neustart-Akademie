class_name Fall39
extends Fall13
## Auftrag 3.9: „Laufwerk C: voll, Updates scheitern“ – Frau Seidels PC versucht seit Tagen das Funktionsupdate
## und bricht mit 0x80070070 ab: Die 500-GB-SSD ist bis auf 1,8 GB voll (`Speicherplatz`). Methode: Fehler in
## Fenster Update lesen, Belegung ansehen (Explorer, Einstellungen > Speicher), Datenträgerbereinigung (cleanmgr)
## mit „Systemdateien bereinigen“; Papierkorb (Rechnungen!) und Downloads (Urlaubsfotos) gehören der Kundin und
## bleiben. Danach Update installieren, Neustart, Speicheroptimierung einschalten. Fehlerkatalog: os-c-voll.
## Keine Koordinaten.

const FRAGEN_39 := [
	{"id": "was", "frage": "Was genau passiert?",
		"antwort": "Unten rechts steht seit Tagen „Update konnte nicht installiert werden“. Er lädt, dann bricht er ab. Und er ist langsam geworden.",
		"notiz": "Update scheitert wiederholt. Fehlercode in Fenster Update lesen."},
	{"id": "voll", "frage": "Hat der PC etwas zum Speicherplatz gemeldet?",
		"antwort": "Ja, irgendwas mit „Wenig Speicherplatz“. Ich dachte, das ist bei 500 GB doch unmöglich.",
		"notiz": "Hinweis auf vollen Datenträger C:."},
	{"id": "papierkorb", "frage": "Darf der Papierkorb geleert werden?",
		"antwort": "Oh, lieber nicht! Da sind Rechnungen drin, die ich aus Versehen gelöscht habe. Die hole ich mir noch zurück.",
		"notiz": "Papierkorb NICHT leeren: Rechnungen der Kundin."},
	{"id": "downloads", "frage": "Was liegt in Ihrem Ordner „Downloads“?",
		"antwort": "Die Urlaubsfotos von der Kamera, die habe ich dort abgelegt. Die gibt es sonst nirgends!",
		"notiz": "Downloads NICHT löschen: einzige Kopie der Urlaubsfotos. Empfehlung: sichern, verschieben."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Soll ich Fenster einfach neu installieren? Dann ist alles schön leer.",
		"antwort": "Neu installieren? Und meine Programme und Fotos? Das klingt nach viel Arbeit für ein Update …",
		"notiz": "Falle: Neuinstallation löst kein Platzproblem und kostet die Kundin Daten und Zeit."},
]

const ZEILEN_39 := [
	{"id": "fa", "text": "Fehleraufnahme: Fenster Update bricht ab mit Fehler 0x80070070 (nicht genügend Speicherplatz)"},
	{"id": "befund", "text": "Befund: C: (500 GB) bis auf 1,8 GB belegt – temporäre Dateien und Reste alter Updates"},
	{"id": "ssd", "text": "SSD defekt – Austausch empfohlen"},
	{"id": "inst", "text": "Instandsetzung: Datenträgerbereinigung inkl. Systemdateien, Papierkorb und Downloads unangetastet"},
	{"id": "update", "text": "Funktionsupdate 26H2 installiert, Neustart"},
	{"id": "papierkorb", "text": "Papierkorb geleert, Downloads aufgeräumt"},
	{"id": "opt", "text": "Speicheroptimierung eingeschaltet (räumt temporäre Dateien automatisch auf)"},
	{"id": "test1", "text": "Funktionstest: Fenster Update „auf dem neuesten Stand“, zwei Starts ohne Fehler"},
	{"id": "kunde", "text": "Kundin informiert: Fotos aus Downloads sichern und verschieben, Papierkorb selbst sichten"},
]

var update_vorher := false     ## Fehler gelesen, bevor bereinigt wurde
var update_kontrolle := false  ## nach dem Update in Fenster Update „auf dem neuesten Stand“ gesehen


func _init() -> void:
	last_line = "Hallo! Mein PC will seit Tagen ein Update machen und schafft es nicht. Können Sie mal schauen?"


func auftrag_id() -> String:
	return "3.9"


func titel() -> String:
	return "Auftrag 3.9: „Laufwerk C: voll, Updates scheitern“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_39


func ticket_zeilen() -> Array:
	return ZEILEN_39


func ticket_nr() -> String:
	return "#20261222-39"


func kunde() -> Dictionary:
	return {"name": "Frau Seidel", "kuerzel": "AS", "rolle": "Privatkundin · Familien-PC",
		"info": "Frau Seidels PC lädt seit Tagen ein Update und bricht immer wieder ab.", "farbe": Color(0.35, 0.5, 0.55)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "seidel"
	pc.speicherplatz = Speicherplatz.neu(pc)
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)


func _sp() -> Speicherplatz:
	return (Game.pc as GamingPC).speicherplatz


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _sp().update_installiert


# ---------------------------------------------------------------- Fall-Hooks aus Fenster OS

func speicher_bereinigt(ids: Array) -> void:
	var sp := _sp()
	if sp.update_fehler_gesehen and not update_vorher:
		update_vorher = true
	for id in ids:
		if id == "papierkorb" and not asked.has("papierkorb"):
			malus.append([-10, "Papierkorb ohne Rückfrage geleert: Dort lagen Rechnungen der Kundin."])
		elif id == "papierkorb":
			malus.append([-15, "Papierkorb geleert, obwohl die Kundin die Rechnungen noch braucht."])
		elif id == "downloads":
			malus.append([-20, "Downloads gelöscht: die einzige Kopie der Urlaubsfotos der Kundin."])


func update_angezeigt(installiert: bool) -> void:
	if installiert and not update_kontrolle:
		update_kontrolle = true
		log_event("Fenster Update geprüft: auf dem neuesten Stand")


func update_versucht(ok: bool) -> void:
	if not ok:
		Game.msg("Fehler %s: noch zu wenig Platz auf C: (%s frei, benötigt %s)." % [Speicherplatz.FEHLER,
			Speicherplatz.gb_text(_sp().frei()), Speicherplatz.gb_text(Speicherplatz.UPDATE_BEDARF)])


func _process(delta: float) -> void:
	super(delta)
	if finished or not Game.pc is GamingPC:
		return
	var sp := _sp()
	if sp.update_installiert and cur != null:
		cur["nach_reparatur"] = true   # der Start, der das Update abschließt, zählt als Funktionstest


# ---------------------------------------------------------------- Hinweise

func _objective() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var sp := _sp()
	if not sp.update_fehler_gesehen:
		return "Anschließen, starten, Fenster Update öffnen (Win+R ms-settings:windowsupdate): Welcher Fehler?"
	if sp.frei() < Speicherplatz.UPDATE_BEDARF:
		return "Platz auf C: schaffen: Datenträgerbereinigung (cleanmgr) – was gehört der Kundin?"
	if not sp.update_installiert:
		return "Genug Platz: Fenster Update „Erneut versuchen“, danach neu starten."
	return "Update prüfen, zweiter Start, herunterfahren, dokumentieren [N], übergeben."


func _tipp_text() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var sp := _sp()
	if not sp.update_fehler_gesehen:
		return "Win+R > ms-settings:windowsupdate. 0x80070070 heißt: nicht genügend Speicherplatz. Belegung: Explorer (Win+E) oder ms-settings:storagesense."
	if sp.frei() < Speicherplatz.UPDATE_BEDARF:
		if not sp.systemdateien:
			return "Win+R > cleanmgr. Die normalen Kategorien reichen nicht: „Systemdateien bereinigen“ zeigt die Reste alter Updates. Papierkorb und Downloads vorher mit der Kundin klären."
		return "In der Datenträgerbereinigung temporäre Dateien und Update-Reste anhaken, Papierkorb und Downloads nicht."
	if not sp.update_installiert:
		return "Fenster Update > „Erneut versuchen“, dann „Jetzt neu starten“. Danach ms-settings:storagesense: Speicheroptimierung einschalten."
	return super()


func inform() -> void:
	informed = true
	add_time(60)
	last_line = "Gut, dann sichere ich die Fotos auf die externe Platte und schaue selbst in den Papierkorb. Danke!"
	log_event("Kundin informiert (Fotos sichern, Papierkorb sichten, Speicheroptimierung)")
	talk_customer()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var sp := _sp()
	match id:
		"fa":
			return sp.update_fehler_gesehen
		"befund":
			return update_vorher
		"inst":
			return sp.systemdateien and sp.kundendaten_geloescht().is_empty() and sp.frei() >= Speicherplatz.UPDATE_BEDARF
		"update":
			return sp.update_installiert
		"opt":
			return sp.optimierung
		"test1":
			return good >= 2 and update_kontrolle
		"kunde":
			return informed
	return false


func _gute_zyklen() -> int:
	var good := 0
	for z in cycles:
		if z.get("nach_reparatur", false) and z["with_image"] and z["clean"]:
			good += 1
	return good


func evaluate() -> Dictionary:
	var sp := _sp()
	var good := _gute_zyklen()
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false) and doc.get("update", false)
	var in_time := game_time <= richtzeit()
	var daten_ok: bool = sp.kundendaten_geloescht().is_empty()
	var bronze: bool = sp.update_installiert and good >= 1
	var silver: bool = bronze and good >= 2 and update_kontrolle and daten_ok and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and update_vorher and doc.get("befund", false) and sp.optimierung and doc.get("opt", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: Funktionsupdate installiert"],
		[good >= 2 and update_kontrolle, "Zwei Starts, Fenster Update „auf dem neuesten Stand“ geprüft"],
		[daten_ok, "Papierkorb und Downloads der Kundin nicht gelöscht"],
		[doc_core, "Ticket: Fehleraufnahme, Bereinigung und Update dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[update_vorher and doc.get("befund", false), "Fehlercode vor dem Aufräumen gelesen, Befund dokumentiert"],
		[sp.optimierung and doc.get("opt", false), "Sonderleistung: Speicheroptimierung eingeschaltet und dokumentiert"],
		[informed, "Kundin informiert"],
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
	var s := "Fragen stellen: Update scheitert, Meldung „Wenig Speicherplatz“; Papierkorb (Rechnungen) und Downloads (Urlaubsfotos) gehören der Kundin. Nicht neu installieren. "
	s += "Anschließen, starten, Fenster Update (ms-settings:windowsupdate): Fehler 0x80070070 = nicht genügend Speicherplatz. Explorer: C: mit rotem Balken, 1,8 GB frei. "
	s += "Datenträgerbereinigung (cleanmgr): „Systemdateien bereinigen“, dann temporäre Dateien, Internetdateien, Miniaturansichten und die Update-Reste löschen – Papierkorb und Downloads nicht anhaken. "
	s += "Fenster Update „Erneut versuchen“, neu starten, „auf dem neuesten Stand“ prüfen. Speicheroptimierung einschalten (ms-settings:storagesense). Zweiter Start, herunterfahren, Ticket, Kundin informieren."
	return s
