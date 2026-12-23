class_name Fall442
extends FallAdmin
## Auftrag 4.42: „Mandantenliste gesperrt – Kollege ist krank“ – Frau Lorenz (Sekretariat) kann die Mandantenliste auf
## \\SRV-DC01\Ablage nicht speichern: „Die Datei ist gesperrt durch o.aydin“. Herr Aydin ist seit Mittag krank zu Hause,
## sein PC im Büro ist gesperrt, Excel offen. Methode: am Admin-PC `openfiles /query /s SRV-DC01` (ID 1342, o.aydin),
## bei Herrn Aydin nachfragen lassen, ob noch Ungespeichertes offen ist, dann nur diese Datei trennen
## (`openfiles /disconnect /s SRV-DC01 /id 1342`), erneut abfragen. Fallen: alle Dateien trennen (`/id *`, Arbeit der
## Kollegen geht verloren), Server neu starten (Fangfrage), Kennwort von o.aydin zurücksetzen. Fehlerbild:
## adm-datei-gesperrt. Keine Koordinaten (Admin-PC von FallAdmin).

const ID_LISTE := 1342
## [ID, Benutzer, Pfad]
const OFFEN := [[1342, "o.aydin", "D:\\Ablage\\Verwaltung\\Mandantenliste.xlsx"], [1347, "o.aydin", "D:\\Ablage\\Buchhaltung\\Kasse_2026.xlsx"],
	[1351, "t.kaiser", "D:\\Ablage\\Fristen\\Fristenbuch.docx"], [1360, "s.lorenz", "D:\\Ablage\\Verwaltung\\"],
	[1366, "k.berg", "D:\\Ablage\\Mandate\\Berg_Vertragsentwurf.docx"]]

const FRAGEN_442 := [
	{"id": "was", "frage": "Was genau meldet Excel?",
		"antwort": "„Mandantenliste.xlsx ist gesperrt. Sie wird von ‚o.aydin‘ bearbeitet.“ Ich kann nur schreibgeschützt öffnen.",
		"notiz": "Sperre durch o.aydin: geöffnete Datei auf dem Server."},
	{"id": "aydin", "frage": "Hat Herr Aydin noch ungespeicherte Änderungen in der Datei?",
		"antwort": "Ich hab ihn angerufen: Er hat vor dem Gehen gespeichert, nur Excel offen gelassen. Wir dürfen die Datei schließen.",
		"notiz": "o.aydin bestätigt: nichts Ungespeichertes, Datei darf getrennt werden."},
	{"id": "eilig", "frage": "Wie eilig ist es?",
		"antwort": "Sehr – ich muss heute noch drei neue Mandanten eintragen.",
		"notiz": "Dringend, heute noch."},
	# Fangfrage
	{"id": "neustart", "falle": true, "frage": "Am schnellsten starte ich den Server neu, dann sind alle Sperren weg.",
		"antwort": "Jetzt, mitten am Tag? Dann fliegen doch alle raus! Bloß nicht.",
		"notiz": "Falle: Serverneustart trennt alle Benutzer."},
]

const ZEILEN_442 := [
	{"id": "fa", "text": "Anfrage: Mandantenliste.xlsx gesperrt durch o.aydin (krank, PC gesperrt)"},
	{"id": "befund", "text": "Befund openfiles /query /s SRV-DC01: ID 1342, o.aydin, D:\\Ablage\\Verwaltung\\Mandantenliste.xlsx"},
	{"id": "alle", "text": "Alle geöffneten Dateien auf SRV-DC01 getrennt"},
	{"id": "inst", "text": "Nach Rücksprache mit Herrn Aydin nur ID 1342 getrennt (openfiles /disconnect /id 1342)"},
	{"id": "test1", "text": "Test: openfiles /query – Mandantenliste nicht mehr geöffnet, Frau Lorenz kann speichern"},
	{"id": "kunde", "text": "Frau Lorenz informiert: Dateien vor dem Gehen schließen"},
]

var offen: Array = []
var befund := false
var test_ok := false
var alle_weg := false
var ohne_frage := false


func _init() -> void:
	last_line = "Hallo, Lorenz von der Kanzlei Berg. Die Mandantenliste ist gesperrt, Herr Aydin hat sie offen – und der ist krank zu Hause."


func auftrag_id() -> String:
	return "4.42"


func titel() -> String:
	return "Auftrag 4.42: „Mandantenliste gesperrt – Kollege ist krank“"


func richtzeit() -> float:
	return 600.0


func fragen() -> Array:
	return FRAGEN_442


func ticket_zeilen() -> Array:
	return ZEILEN_442


func ticket_nr() -> String:
	return "#20261223-442"


func kunde() -> Dictionary:
	return {"name": "Frau Lorenz", "kuerzel": "SL", "rolle": "Kanzlei Berg · Sekretariat",
		"info": "Sabine Lorenz arbeitet im Sekretariat der Kanzlei Berg und pflegt die Mandantenliste.", "farbe": Color(0.42, 0.33, 0.45)}


func domaene_bauen() -> Kundendomaene:
	offen = []
	for o in OFFEN:
		offen.append(o.duplicate())
	return Kundendomaene.neu()


func _liste_offen() -> bool:
	for o in offen:
		if o[0] == ID_LISTE:
			return true
	return false


func _server(args: Array) -> String:
	for i in args.size():
		if str(args[i]).to_lower() == "/s" and i + 1 < args.size():
			return str(args[i + 1]).to_lower()
	return ""


func _wert(args: Array, name: String) -> String:
	for i in args.size():
		if str(args[i]).to_lower() == name and i + 1 < args.size():
			return str(args[i + 1])
	return ""


## openfiles /query und /disconnect (Auszug) über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "openfiles":
		return null
	Game.add_time(6, "netz")
	if args.is_empty():
		return "FEHLER: Ungültige Syntax. Geben Sie \"OPENFILES /?\" ein, um die Syntax anzuzeigen.\n  OPENFILES /Query [/S System] [/FO Format] [/V]\n  OPENFILES /Disconnect [/S System] {[/ID ID] | [/A Benutzer] [/O Modus]} [/OP Datei]"
	var srv := _server(args)
	var op := str(args[0]).to_lower()
	if srv == "":
		return "INFORMATION: Auf diesem System sind keine geöffneten Dateien vorhanden.\n(Remote geöffnete Dateien zeigt der Dateiserver: /S SRV-DC01)"
	if not srv.trim_prefix("\\\\") in ["srv-dc01", "srv-dc01.kanzlei-berg.local", "192.168.50.10"]:
		return "FEHLER: Der RPC-Server ist nicht verfügbar."
	if op == "/query":
		if _liste_offen() and not befund:
			befund = true
			log_event("openfiles /query: ID 1342 o.aydin Mandantenliste.xlsx")
		elif not _liste_offen() and not alle_weg and not test_ok:
			test_ok = true
			log_event("Test: openfiles /query – Mandantenliste nicht mehr geöffnet")
		if offen.is_empty():
			return "INFORMATION: Es sind keine geöffneten Dateien gefunden worden."
		var s := "\nDateien, die remote über lokale Freigabepunkte geöffnet wurden:\n---------------------------------------------\n\nID       Zugriff durch        Typ        Offene Datei (Pfad\\ausführbare Datei)\n======== ==================== ========== =====================================\n"
		for o in offen:
			s += "%-8d %-20s %-10s %s\n" % [o[0], o[1], "Windows", o[2]]
		return s
	if op == "/disconnect":
		var id := _wert(args, "/id")
		var wer := _wert(args, "/a").to_lower()
		var weg: Array = []
		for o in offen:
			if id == "*" or (id != "" and str(o[0]) == id) or (wer != "" and o[1] == wer):
				weg.append(o)
		if weg.is_empty():
			return "INFORMATION: Es wurden keine geöffneten Dateien mit den angegebenen Kriterien gefunden."
		var s := ""
		for o in weg:
			offen.erase(o)
			s += "ERFOLGREICH: Die Verbindung mit der geöffneten Datei \"%s\" wurde getrennt.\n" % o[2]
		Game.add_time(5)
		test_ok = false
		log_event("openfiles /disconnect: %s" % ", ".join(weg.map(func(o): return "%d %s" % [o[0], o[1]])))
		var fremde := weg.filter(func(o): return o[1] != "o.aydin")
		if not fremde.is_empty() and not alle_weg:
			alle_weg = true
			malus.append([-15, "Geöffnete Dateien von Kollegen getrennt (%s): ungespeicherte Arbeit geht verloren." % ", ".join(fremde.map(func(o): return o[1]))])
		if not asked.has("aydin") and not ohne_frage:
			ohne_frage = true
			malus.append([-5, "Datei von o.aydin getrennt, ohne zu klären, ob noch Ungespeichertes offen ist."])
		return s
	return "FEHLER: Ungültiges Argument/ungültige Option - \"%s\"." % args[0]


func ad_geaendert(art: String, sam: String, _detail: String) -> void:
	if sam == "o.aydin" and art in ["Kennwort zurückgesetzt", "Konto deaktiviert"]:
		malus.append([-10, "%s bei o.aydin – hilft gegen die Dateisperre nicht." % art])


func informieren_text() -> String:
	return "Frau Lorenz informieren (Dateien vor dem Gehen schließen)"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Es geht wieder, ich kann speichern! Ich sag allen, dass sie Excel schließen, bevor sie gehen."
	log_event("Frau Lorenz informiert (Datei frei, Dateien schließen)")
	talk_customer()


func _behoben() -> bool:
	return not _liste_offen()


func _ursache_bekannt() -> bool:
	return befund


func admin_ziel() -> String:
	if not befund:
		return "cmd: openfiles /query /s SRV-DC01 – wer hat die Mandantenliste offen?"
	if _liste_offen():
		return "Nach Rücksprache nur diese Datei trennen: openfiles /disconnect /s SRV-DC01 /id 1342"
	if not test_ok:
		return "Prüfen: openfiles /query /s SRV-DC01"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund:
		return "Geöffnete Dateien einer Freigabe zeigt der Server: openfiles /query /s SRV-DC01."
	if _liste_offen():
		return "Erst klären, ob Herr Aydin Ungespeichertes hat. Dann gezielt per /id trennen – nicht alle."
	return "Noch einmal abfragen: Ist die Mandantenliste weg?"


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"alle":
			return alle_weg
		"inst":
			return _behoben() and not alle_weg and asked.has("aydin")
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
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false) and doc.get("test1", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and not alle_weg and asked.has("aydin") and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Mandantenliste nicht mehr gesperrt"],
		[bronze and not alle_weg and asked.has("aydin"), "Nach Rücksprache nur die Dateien von o.aydin getrennt"],
		[test_ok, "Funktionstest: openfiles /query erneut"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Änderung und Test dokumentiert, keine falschen Angaben"],
		[befund and doc.get("befund", false), "Sonderleistung: geöffnete Datei mit ID belegt"],
		[informed, "Frau Lorenz informiert"],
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
	var s := "Fragen: was meldet Excel (gesperrt durch o.aydin), hat Herr Aydin Ungespeichertes (nein, gespeichert), wie eilig. Server nicht neu starten. "
	s += "Admin-PC, cmd: openfiles /query /s SRV-DC01 – ID 1342 o.aydin Mandantenliste.xlsx. openfiles /disconnect /s SRV-DC01 /id 1342 (nicht /id *). "
	s += "Erneut abfragen, Frau Lorenz speichert. Ticket, Hinweis: Dateien vor dem Gehen schließen."
	return s
