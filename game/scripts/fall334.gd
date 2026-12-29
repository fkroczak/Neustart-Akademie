class_name Fall334
extends FallAdmin
## Auftrag 3.34: „Ordner auf D: ist plötzlich beschädigt“ – Nach dem Stromausfall gestern meldet der Werkstatt-PC
## (Werkbank 2) beim Öffnen von D:\\Kundendaten\\Auftrag_4711 „Die Datei oder das Verzeichnis ist beschädigt und nicht
## lesbar“ (0x80070570). Ursache: Das NTFS-Volume D: wurde beim Schreiben unterbrochen (Dirty-Bit gesetzt, Index des
## Ordners fehlerhaft), die SSD selbst ist gesund. Methode: `fsutil dirty query D:` (fehlerhaft), `smartctl` (Hardware
## in Ordnung), lesbare Daten zuerst sichern (`robocopy D:\\Kundendaten \\\\fs01\\sicherung\\wb2 /e`), `chkdsk D:`
## (schreibgeschützt: Fehler gefunden), `chkdsk D: /f /x` (Bereitstellung aufheben, reparieren), danach erneut fsutil und
## den Ordner öffnen. Fallen: `chkdsk /r` (stundenlang ohne Grund), formatieren, Platte tauschen (Fangfrage).
## Fehlerbild: os-ntfs-dirty. Koordinaten: Werkstatt-PC auf Werkbank 2.

const ORDNER := "d:\\kundendaten\\auftrag_4711"
const DATEIEN := ["Auftragsblatt.pdf", "Fotos_Annahme.zip", "Messwerte.csv", "Rechnung_4711.pdf"]

const FRAGEN_334 := [
	{"id": "was", "frage": "Was passiert genau?",
		"antwort": "Der Ordner von Auftrag 4711 auf D: geht nicht mehr auf: „beschädigt und nicht lesbar“. Die anderen Aufträge gehen.",
		"notiz": "Ein Ordner auf D: unlesbar (0x80070570), Rest lesbar."},
	{"id": "seit", "frage": "Seit wann, und was war vorher?",
		"antwort": "Gestern Nachmittag war der Strom weg, mitten beim Speichern. Heute früh ging der Ordner nicht mehr.",
		"notiz": "Stromausfall beim Schreiben: Dateisystem vermutlich inkonsistent."},
	{"id": "sicherung", "frage": "Gibt es eine Sicherung von D:?",
		"antwort": "D: wird nachts auf fs01 gesichert – aber die letzte Nacht lief nicht, wegen des Stromausfalls. Der Auftrag 4711 ist von gestern.",
		"notiz": "Keine aktuelle Sicherung: vor der Reparatur lesbare Daten sichern."},
	# Fangfrage
	{"id": "tausch", "falle": true, "frage": "Die SSD ist wohl hinüber, ich baue eine neue ein.",
		"antwort": "Die ist doch erst ein Jahr alt! Und alles andere auf D: geht ja. Prüf das bitte erst.",
		"notiz": "Falle: Erst Hardware (SMART) und Dateisystem prüfen."},
]

const ZEILEN_334 := [
	{"id": "fa", "text": "Auftrag: Ordner D:\\Kundendaten\\Auftrag_4711 beschädigt und nicht lesbar (nach Stromausfall)"},
	{"id": "befund", "text": "Befund: fsutil dirty – D: fehlerhaft, chkdsk D: findet Fehler, SMART ohne Befund"},
	{"id": "tausch", "text": "SSD getauscht"},
	{"id": "sich", "text": "Vor der Reparatur lesbare Daten von D: per robocopy auf fs01 gesichert"},
	{"id": "inst", "text": "chkdsk D: /f /x – Dateisystem repariert"},
	{"id": "test1", "text": "Test: fsutil dirty – nicht fehlerhaft, Ordner Auftrag_4711 mit allen Dateien lesbar"},
	{"id": "kunde", "text": "Meister informiert: Werkstatt-PC an die USV, Nachtsicherung nachholen"},
]

var dirty := true
var repariert := false
var formatiert := false
var gesichert := false
var gesichert_vorher := false
var lang_r := false
var befund_dirty := false
var befund_scan := false
var befund_smart := false
var test_dirty := false
var test_dir := false


func _init() -> void:
	last_line = "Auf dem Werkstatt-PC an Werkbank 2 geht ein Kundenordner auf D: nicht mehr auf. „Beschädigt“ steht da. Schau mal bitte."


func auftrag_id() -> String:
	return "3.34"


func titel() -> String:
	return "Auftrag 3.34: „Ordner auf D: ist plötzlich beschädigt“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_334


func ticket_zeilen() -> Array:
	return ZEILEN_334


func ticket_nr() -> String:
	return "#20261224-334"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder legt die Auftragsdaten auf D: des Werkstatt-PCs ab.", "farbe": Color(0.25, 0.35, 0.3)}


func domaene_bauen() -> Kundendomaene:
	return null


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



func _hat(args: Array, x: String) -> bool:
	return x in args


## fsutil, chkdsk, dir, robocopy, smartctl und format für Laufwerk D: über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args)
	match p:
		"fsutil":
			if args.size() < 3 or args[0] != "dirty" or args[1] != "query":
				return null
			Game.add_time(3, "sicht")
			var lw := str(args[2]).to_upper()
			if lw != "D:":
				return "Volume - %s ist NICHT fehlerhaft." % lw.to_lower()
			if dirty:
				if not befund_dirty:
					befund_dirty = true
					log_event("fsutil dirty query D:: fehlerhaft")
				return "Volume - d: ist fehlerhaft."
			if repariert and not test_dirty:
				test_dirty = true
				log_event("fsutil dirty query D:: nicht fehlerhaft")
			return "Volume - d: ist NICHT fehlerhaft."
		"smartctl":
			Game.add_time(10, "messen")
			if not befund_smart:
				befund_smart = true
				log_event("smartctl: SMART PASSED, keine neu zugewiesenen Sektoren")
			return "\nsmartctl 7.4 – Kronwerk NVMe 1TB (Datenträger 1, Volume D:)\nSMART overall-health self-assessment test result: PASSED\n\nCritical Warning:                   0x00\nAvailable Spare:                    100%\nPercentage Used:                    3%\nMedia and Data Integrity Errors:    0\nUnsafe Shutdowns:                   18\nError Information Log Entries:      0"
		"dir":
			if not al.begins_with("d:"):
				return null
			Game.add_time(3, "sicht")
			if al.begins_with(ORDNER):
				if dirty or formatiert:
					return "Die Datei oder das Verzeichnis ist beschädigt und nicht lesbar." if not formatiert else "Datei nicht gefunden"
				var t := "\n Verzeichnis von D:\\Kundendaten\\Auftrag_4711\n\n"
				for d in DATEIEN:
					t += "23.12.2026  15:42            %9s %s\n" % ["1.204.388", d]
				t += "               %d Datei(en)" % DATEIEN.size()
				if repariert and not test_dir:
					test_dir = true
					log_event("dir Auftrag_4711: vier Dateien lesbar")
				return t
			if formatiert:
				return "\n Datenträger in Laufwerk D: ist DATEN\n\n Verzeichnis von D:\\\n\nDatei nicht gefunden"
			return "\n Datenträger in Laufwerk D: ist DATEN\n\n Verzeichnis von D:\\Kundendaten\n\n20.12.2026  10:12    <DIR>          Auftrag_4702\n22.12.2026  09:30    <DIR>          Auftrag_4708\n23.12.2026  15:42    <DIR>          Auftrag_4711\n               0 Datei(en)\n               3 Verzeichnis(se)"
		"robocopy":
			if not al.begins_with("d:"):
				return null
			if not "\\\\fs01" in al:
				return "FEHLER 3 (0x00000003) Zielverzeichnis\nDas System kann den angegebenen Pfad nicht finden. (Ziel z. B. \\\\fs01\\sicherung\\wb2)"
			if formatiert:
				return "\n               Insgesamt   Kopiert\nVerzeich.:          1         0\n   Dateien:          0         0"
			Game.add_time(240, "sicht")
			if not gesichert:
				gesichert = true
				gesichert_vorher = not repariert
				log_event("robocopy D:\\Kundendaten -> \\\\fs01\\sicherung\\wb2" + (" (vor der Reparatur)" if not repariert else ""))
			var t := "\n-------------------------------------------------------------------------------\n   ROBOCOPY     ::     Robustes Dateikopieren\n-------------------------------------------------------------------------------\n"
			if dirty:
				t += "\n2026/12/24 09:12:07 FEHLER 1392 (0x00000570) Verzeichnis wird gescannt D:\\Kundendaten\\Auftrag_4711\\\nDie Datei oder das Verzeichnis ist beschädigt und nicht lesbar.\n"
				return t + "\n               Insgesamt   Kopiert  Übersprungen  Fehler\nVerzeich.:          4         3             0       1\n   Dateien:         27        23             0       4"
			return t + "\n               Insgesamt   Kopiert  Übersprungen  Fehler\nVerzeich.:          4         4             0       0\n   Dateien:         27        27             0       0"
		"format":
			if not "d:" in al:
				return null
			Game.add_time(60, "sicht")
			if not formatiert:
				formatiert = true
				dirty = false
				malus.append([-15, "Laufwerk D: formatiert: alle Auftragsdaten des Werkstatt-PCs gelöscht."])
				log_event("format D:: Volume formatiert, Daten gelöscht")
			return "Formatieren wurde abgeschlossen."
		"chkdsk":
			if args.is_empty() or str(args[0]).to_upper() != "D:":
				if _hat(args, "/f") or _hat(args, "/r"):
					return "CHKDSK kann nicht ausgeführt werden, da das Volume von einem anderen Prozess verwendet wird.\nSoll dieses Volume beim nächsten Neustart überprüft werden? Nein."
				return null
			var t := "Der Typ des Dateisystems ist NTFS.\nDie Volumebezeichnung lautet DATEN.\n\n"
			var r := _hat(args, "/r")
			if not _hat(args, "/f") and not r:
				Game.add_time(120, "sicht")
				if dirty:
					if not befund_scan:
						befund_scan = true
						log_event("chkdsk D: (schreibgeschützt): Fehler gefunden")
					return t + "WARNUNG: Der Parameter /F wurde nicht angegeben.\nCHKDSK wird im schreibgeschützten Modus ausgeführt.\n\nPhase 1: Die Basisdateisystemstruktur wird untersucht ...\nPhase 2: Die Dateinamenverknüpfung wird untersucht ...\nFehler in Index $I30 für Datei 1847 gefunden.\nPhase 3: Sicherheitsbeschreibungen werden untersucht ...\n\nFenster hat Probleme im Dateisystem gefunden.\nFühren Sie CHKDSK mit der Option /F (Fix) aus, um diese zu beheben."
				return t + "Fenster hat das Dateisystem überprüft und keine Probleme festgestellt.\nEs sind keine weiteren Aktionen erforderlich."
			if not _hat(args, "/x"):
				return t + "CHKDSK kann nicht ausgeführt werden, da das Volume von einem anderen Prozess verwendet wird.\nBereitstellung des Volumes aufheben erzwingen? (J/N) – im Spiel: mit /X die Aufhebung erzwingen (offene Dateien auf D: werden geschlossen)."
			if r:
				Game.add_time(10800, "sicht")
				if not lang_r:
					lang_r = true
					log_event("chkdsk D: /r: drei Stunden Oberflächentest, keine fehlerhaften Sektoren")
			else:
				Game.add_time(300, "sicht")
			t += "Die Bereitstellung des Volumes wird aufgehoben ... Alle geöffneten Handles für dieses Volume sind jetzt ungültig.\n\nPhase 1: Die Basisdateisystemstruktur wird untersucht ...\nPhase 2: Die Dateinamenverknüpfung wird untersucht ...\nFehler in Index $I30 für Datei 1847 werden korrigiert.\nPhase 3: Sicherheitsbeschreibungen werden untersucht ...\n"
			if r:
				t += "Phase 4: Nach fehlerhaften Clustern in Benutzerdateidaten wird gesucht ...\nPhase 5: Nach fehlerhaften, freien Clustern wird gesucht ...\n0 KB in fehlerhaften Sektoren.\n"
			if dirty:
				dirty = false
				repariert = true
				log_event("chkdsk D: /f /x: Index von Auftrag_4711 repariert")
				return t + "\nFenster hat Korrekturen am Dateisystem vorgenommen.\nEs sind keine weiteren Aktionen erforderlich."
			return t + "\nFenster hat das Dateisystem überprüft und keine Probleme festgestellt."
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func informieren_text() -> String:
	return "Meister informieren (Stromausfall, USV, Nachtsicherung)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also lag es am Stromausfall, nicht an der SSD. Gut – der PC kommt an die USV, und die Sicherung lasse ich heute Nacht nachlaufen."
	log_event("Meister informiert (USV, Nachtsicherung)")
	talk_customer()


func _behoben() -> bool:
	return repariert and not formatiert


func _ursache_bekannt() -> bool:
	return befund_dirty and befund_scan and befund_smart


func admin_ziel() -> String:
	if not befund_dirty:
		return "cmd: fsutil dirty query D:"
	if not befund_smart:
		return "Hardware prüfen: smartctl"
	if not gesichert and not repariert:
		return "Erst sichern: robocopy D:\\Kundendaten \\\\fs01\\sicherung\\wb2 /e"
	if not befund_scan and not repariert:
		return "cmd: chkdsk D: (schreibgeschützt prüfen)"
	if not repariert:
		return "cmd: chkdsk D: /f /x"
	if not test_dirty:
		return "Prüfen: fsutil dirty query D:"
	if not test_dir:
		return "Prüfen: dir D:\\Kundendaten\\Auftrag_4711"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not repariert:
		return "Stromausfall beim Schreiben: Das Dateisystem ist inkonsistent, nicht zwingend die Hardware. Vor jeder Reparatur sichern, was noch lesbar ist."
	return "Dirty-Bit erneut abfragen und den Ordner öffnen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"tausch":
			return false
		"sich":
			return gesichert_vorher
		"inst":
			return repariert
		"test1":
			return test_dirty and test_dir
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
	var silver: bool = _behoben() and test_dirty and test_dir and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and gesichert_vorher and doc.get("befund", false) and doc.get("sich", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Ordner Auftrag_4711 wieder lesbar, keine Daten verloren"],
		[gesichert_vorher, "Lesbare Daten vor der Reparatur gesichert"],
		[test_dirty and test_dir, "Funktionstest: Dirty-Bit gelöscht, Ordner mit allen Dateien lesbar"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Dirty-Bit, chkdsk-Befund und SMART belegt"],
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
	var s := "Fragen: was passiert, seit wann (Stromausfall beim Speichern), gibt es eine Sicherung (letzte Nacht nicht). SSD nicht tauschen. "
	s += "cmd: fsutil dirty query D: – fehlerhaft; smartctl – PASSED; robocopy D:\\Kundendaten \\\\fs01\\sicherung\\wb2 /e (Auftrag_4711 nicht lesbar, Rest gesichert); "
	s += "chkdsk D: – Fehler im Index; chkdsk D: /f /x (kein /r: kein Hardwarefehler). fsutil – nicht fehlerhaft, dir Auftrag_4711 – vier Dateien. Ticket, Meister informieren (USV)."
	return s
