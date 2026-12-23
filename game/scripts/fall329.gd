class_name Fall329
extends FallAdmin
## Auftrag 3.29: „Nächtliche Sicherung läuft seit Wochen nicht“ – Am Werkstatt-PC (Werkbank 2) soll die geplante Aufgabe
## „Sicherung Kundendaten“ jede Nacht um 22:00 C:\Kundendaten mit robocopy auf \\nas-sicherung\werkstatt kopieren.
## Eingerichtet wurde sie mit „Nur ausführen, wenn der Benutzer angemeldet ist“ – abends meldet sich Jonas ab, die
## Aufgabe startet nie (Letztes Ergebnis 267011 = 0x41303, noch nicht ausgeführt). Methode: `schtasks /query /tn
## "Sicherung Kundendaten" /v /fo list` (Anmeldemodus „Nur interaktiv“), `type C:\Sicherung\robocopy.log` (letzter Lauf
## vor 5 Wochen), `schtasks /change /tn "Sicherung Kundendaten" /ru werkstatt\svc.backup /rp …` (läuft unabhängig von der
## Anmeldung), Test mit `schtasks /run` und Protokoll. Fallen: als SYSTEM ausführen (kein Recht auf dem NAS, Fehler 5),
## Jonas abends angemeldet lassen (Fangfrage). Fehlerbild: os-aufgabe-nur-angemeldet. Koordinaten: Werkstatt-PC auf
## Werkbank 2.

const TN := "sicherung kundendaten"

const FRAGEN_329 := [
	{"id": "was", "frage": "Woran hast du gemerkt, dass die Sicherung nicht läuft?",
		"antwort": "Ich wollte gestern eine alte Kundendatei zurückholen. Auf dem NAS ist die neueste Sicherung vom 18. November!",
		"notiz": "Letzte Sicherung auf dem NAS vom 18.11. – seit gut 5 Wochen keine."},
	{"id": "wer", "frage": "Wer hat die Aufgabe eingerichtet?",
		"antwort": "Jonas im November, als Übung. Mit seinem Konto, glaube ich. Er war stolz, weil sie beim Testen lief.",
		"notiz": "Eingerichtet von Jonas unter seinem Konto, Test lief, während er angemeldet war."},
	{"id": "abends", "frage": "Ist der PC abends an?",
		"antwort": "Ja, der läuft durch. Jonas meldet sich nur ab, wenn er geht – so wie wir es ihm beigebracht haben.",
		"notiz": "PC läuft nachts, niemand angemeldet."},
	# Fangfrage
	{"id": "angemeldet", "falle": true, "frage": "Dann soll Jonas sich abends einfach nicht mehr abmelden.",
		"antwort": "Und der PC steht die ganze Nacht offen in der Werkstatt? Nee, abmelden bleibt Pflicht.",
		"notiz": "Falle: angemeldet lassen ist eine Sicherheitslücke."},
]

const ZEILEN_329 := [
	{"id": "fa", "text": "Auftrag: nächtliche Sicherung Kundendaten läuft nicht, letzte Sicherung 18.11."},
	{"id": "befund", "text": "Befund: Aufgabe nur interaktiv (nur bei Anmeldung), Letztes Ergebnis 267011, Protokoll vom 18.11."},
	{"id": "system", "text": "Aufgabe läuft jetzt als SYSTEM"},
	{"id": "inst", "text": "Aufgabe auf Dienstkonto werkstatt\\svc.backup umgestellt, läuft unabhängig von der Anmeldung"},
	{"id": "test1", "text": "Test: Aufgabe gestartet, Letztes Ergebnis 0, robocopy-Protokoll ohne Fehler"},
	{"id": "kunde", "text": "Meister und Jonas informiert: geplante Aufgaben für die Nacht nicht an ein Benutzerkonto binden"},
]

var konto := "werkstatt\\jonas"
var nur_interaktiv := true
var letztes := 267011
var letzte_sicherung := "18.11.2026 22:00"
var befund_task := false
var befund_log := false
var test_ok := false


func _init() -> void:
	last_line = "Wir haben ein Problem: Die nächtliche Sicherung läuft seit Wochen nicht. Bitte schnell, bevor was passiert!"


func auftrag_id() -> String:
	return "3.29"


func titel() -> String:
	return "Auftrag 3.29: „Nächtliche Sicherung läuft seit Wochen nicht“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_329


func ticket_zeilen() -> Array:
	return ZEILEN_329


func ticket_nr() -> String:
	return "#20261223-329"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat gestern gemerkt, dass die Sicherung fehlt.", "farbe": Color(0.25, 0.35, 0.3)}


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



func _system() -> bool:
	return konto == "system"


func _task_v() -> String:
	var modus := "Nur interaktiv" if nur_interaktiv else "Interaktiv/Hintergrund"
	var s := "\nHostname:                     WERKSTATT-PC2\nAufgabenname:                 \\Sicherung Kundendaten\nNächste Laufzeit:             23.12.2026 22:00:00\nStatus:                       Bereit\n"
	s += "Anmeldemodus:                 %s\nLetzte Laufzeit:              %s\nLetztes Ergebnis:             %d\nAutor:                        WERKSTATT\\jonas\n" % [modus, "Nie" if letztes == 267011 else "23.12.2026 09:20:14", letztes]
	s += "Auszuführende Aufgabe:        robocopy C:\\Kundendaten \\\\nas-sicherung\\werkstatt /MIR /R:2 /W:5 /LOG:C:\\Sicherung\\robocopy.log\n"
	s += "Ausführen als Benutzer:       %s\nZeitplantyp:                  Täglich\nStartzeit:                    22:00:00" % ("SYSTEM" if _system() else "WERKSTATT\\" + konto.get_slice("\\", 1))
	return s


func _log() -> String:
	if letztes == 16:
		return "-------------------------------------------------------------------------------\n   ROBOCOPY     ::     Robustes Dateikopieren\n-------------------------------------------------------------------------------\n  Gestartet: Mittwoch, 23. Dezember 2026 09:20:14\n     Quelle : C:\\Kundendaten\\\n       Ziel : \\\\nas-sicherung\\werkstatt\\\n\n2026/12/23 09:20:14 FEHLER 5 (0x00000005) Zugriff auf Zielverzeichnis \\\\nas-sicherung\\werkstatt\\\nZugriff verweigert"
	var t := "-------------------------------------------------------------------------------\n   ROBOCOPY     ::     Robustes Dateikopieren\n-------------------------------------------------------------------------------\n  Gestartet: %s\n     Quelle : C:\\Kundendaten\\\n       Ziel : \\\\nas-sicherung\\werkstatt\\\n\n" % letzte_sicherung
	t += "               Insgesamt   Kopiert   Übersprungen   Fehler\n    Dateien:        4.812       %s        %s          0" % (["211", "4.601"] if letzte_sicherung.begins_with("23.12") else ["38", "4.774"])
	return t


## schtasks und type auf das Protokoll über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "")
	if p == "type" and "robocopy.log" in al:
		Game.add_time(5)
		if letzte_sicherung.begins_with("18.11") and not befund_log:
			befund_log = true
			log_event("robocopy.log: letzter Lauf 18.11.")
		return _log()
	if p != "schtasks" or not TN in al:
		return null
	Game.add_time(6)
	if al.begins_with("/query"):
		if "/v" in al:
			if nur_interaktiv and not befund_task:
				befund_task = true
				log_event("schtasks /v: Nur interaktiv, Ergebnis 267011")
			return _task_v()
		return "\nOrdner: \\\nAufgabenname                             Nächste Laufzeit       Status\n======================================== ====================== ===============\nSicherung Kundendaten                    23.12.2026 22:00:00    Bereit"
	if al.begins_with("/change"):
		var ru := ""
		if "/ru" in al:
			ru = al.get_slice("/ru", 1).strip_edges().get_slice(" ", 0)
		if ru in ["system", "nt authority\\system"]:
			konto = "system"
			nur_interaktiv = false
			test_ok = false
			log_event("schtasks /change /ru SYSTEM (Falle)")
			return "ERFOLGREICH: Die Parameter der geplanten Aufgabe \"Sicherung Kundendaten\" wurden geändert."
		if ru != "":
			if not "/rp" in al:
				return "FEHLER: Für das Konto \"%s\" muss mit /rp ein Kennwort angegeben werden." % ru
			if not ru in ["werkstatt\\svc.backup", "svc.backup", "werkstatt\\jonas", "jonas"]:
				return "FEHLER: Zuordnungen von Kontennamen und Sicherheitskennungen wurden nicht durchgeführt."
			konto = ru if "\\" in ru else "werkstatt\\" + ru
			nur_interaktiv = false
			test_ok = false
			log_event("schtasks /change /ru %s /rp" % konto)
			return "ERFOLGREICH: Die Parameter der geplanten Aufgabe \"Sicherung Kundendaten\" wurden geändert."
		return null
	if al.begins_with("/run"):
		Game.add_time(120)
		if _system():
			letztes = 16
			log_event("schtasks /run: robocopy Fehler 5 (SYSTEM ohne Recht auf dem NAS)")
		else:
			letztes = 0
			letzte_sicherung = "23.12.2026 09:20"
			log_event("schtasks /run: Sicherung gelaufen")
			if _behoben() and not test_ok:
				test_ok = true
				log_event("Test: Ergebnis 0 nach Umstellung")
		return "ERFOLGREICH: Es wurde versucht, die geplante Aufgabe \"Sicherung Kundendaten\" auszuführen."
	return null


func _behoben() -> bool:
	return not nur_interaktiv and konto == "werkstatt\\svc.backup"


func _ursache_bekannt() -> bool:
	return befund_task and befund_log


func informieren_text() -> String:
	return "Meister und Jonas informieren (Aufgabe unabhängig von der Anmeldung)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Darum lief es beim Testen – da war Jonas ja angemeldet. Gut, dass es jetzt ein eigenes Konto ist."
	log_event("Meister und Jonas informiert")
	talk_customer()


func admin_ziel() -> String:
	if not befund_task:
		return "cmd: schtasks /query /tn \"Sicherung Kundendaten\" /v /fo list"
	if not befund_log:
		return "cmd: type C:\\Sicherung\\robocopy.log"
	if not _behoben():
		return "schtasks /change /tn \"Sicherung Kundendaten\" /ru werkstatt\\svc.backup /rp …"
	if not test_ok:
		return "Test: schtasks /run /tn \"Sicherung Kundendaten\", dann /v und Protokoll prüfen."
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
	if not _behoben():
		return "„Nur interaktiv“ heißt: läuft nur, solange der Benutzer angemeldet ist. Für die Nacht braucht die Aufgabe ein Konto mit gespeichertem Kennwort – SYSTEM darf aber nicht aufs NAS."
	return "Aufgabe einmal von Hand starten und das Ergebnis prüfen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"system":
			return _system()
		"inst":
			return _behoben()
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
	var bronze: bool = letztes == 0 or not nur_interaktiv and not _system()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Aktuelle Sicherung vorhanden oder Aufgabe läuft auch ohne Anmeldung"],
		[_behoben(), "Aufgabe unter dem Dienstkonto svc.backup, unabhängig von der Anmeldung"],
		[test_ok, "Funktionstest: Aufgabe gestartet, Ergebnis 0"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Anmeldemodus und Protokoll belegt"],
		[informed, "Meister und Jonas informiert"],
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
	var s := "Fragen: seit wann (18.11.), wer hat eingerichtet (Jonas, eigenes Konto), PC abends an, niemand angemeldet. Nicht angemeldet lassen. "
	s += "cmd: schtasks /query /tn \"Sicherung Kundendaten\" /v /fo list – Nur interaktiv, Ergebnis 267011. type C:\\Sicherung\\robocopy.log – 18.11. "
	s += "schtasks /change /tn \"Sicherung Kundendaten\" /ru werkstatt\\svc.backup /rp … (nicht SYSTEM: kein Recht auf dem NAS). schtasks /run, Ergebnis 0, Protokoll. Ticket, Meister und Jonas informieren."
	return s
