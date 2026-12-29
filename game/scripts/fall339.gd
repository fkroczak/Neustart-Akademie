class_name Fall339
extends FallAdmin
## Auftrag 3.39: „Alter Ordner lässt sich nicht löschen – Pfad zu lang“ – Am Werkstatt-PC (Werkbank 2) liegt unter
## C:\Export\Altsystem der Export der abgelösten Auftragssoftware: 40 GB in tief verschachtelten Ordnern, die
## Sicherung meldet dort jeden Abend Fehler. Explorer und `rd /s /q` scheitern mit „Der Dateiname oder die Erweiterung
## ist zu lang.“ (MAX_PATH 260 Zeichen). Methode: Pfad belegen (`dir C:\Export\Altsystem /s`), nachfragen, ob noch
## etwas gebraucht wird, leeren Ordner anlegen (`md C:\Leer`) und `robocopy C:\Leer C:\Export\Altsystem /mir`
## (robocopy kann lange Pfade), danach `rd C:\Export\Altsystem`; alternativ `rd /s /q \\?\C:\Export\Altsystem`.
## LongPathsEnabled in der Registrierung hilft cmd nicht (Ablenkung ohne Abzug). Falle: `robocopy C:\Leer C:\Export
## /mir` löscht auch C:\Export\Rechnungen (Abzug, höchstens Bronze). Fehlerbild: os-pfad-zu-lang. Koordinaten: Werkbank 2.

const ALT := "c:\\export\\altsystem"
const TIEFER := "C:\\Export\\Altsystem\\Projekte\\2017\\Kunde_Kronwerk_Maschinenbau_GmbH\\Auftrag_2017-0412_Sondermaschine_Linie3\\Zeichnungen\\Baugruppen\\Hauptbaugruppe_Rahmen_geschweisst\\Unterbaugruppe_Querträger_links\\Revisionen\\Rev_C_freigegeben_nach_Kundenabnahme"

const FRAGEN_339 := [
	{"id": "was", "frage": "Was passiert, wenn Sie den Ordner löschen?",
		"antwort": "Der Explorer rechnet ewig und sagt dann, der Quellpfad sei zu lang. Jonas hat es in der Eingabeaufforderung probiert, auch Fehler.",
		"notiz": "Explorer: Quellpfad zu lang; rd scheitert ebenfalls."},
	{"id": "warum", "frage": "Warum soll der Ordner weg?",
		"antwort": "Das ist der Export vom alten Auftragsprogramm, 40 GB. Die Sicherung meldet da jeden Abend Fehler, und die Platte wird voll.",
		"notiz": "Altsystem-Export 40 GB, Sicherungsfehler jede Nacht."},
	{"id": "gebraucht", "frage": "Braucht noch jemand etwas daraus? Und was liegt sonst unter C:\\Export?",
		"antwort": "Aus dem Altsystem nichts mehr, das liegt alles auf dem Archiv-NAS. Aber C:\\Export\\Rechnungen brauchen wir jeden Tag – da legt die Buchhaltung ihre Exporte ab!",
		"notiz": "Altsystem gesichert, nicht mehr nötig. C:\\Export\\Rechnungen muss bleiben."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Am einfachsten setzen wir den PC neu auf, dann ist der Ordner sicher weg.",
		"antwort": "Wegen einem Ordner? Dann ist ja alles andere auch weg. Nee.",
		"notiz": "Falle: Neuinstallation wegen eines Ordners."},
]

const ZEILEN_339 := [
	{"id": "fa", "text": "Auftrag: C:\\Export\\Altsystem am Werkstatt-PC lässt sich nicht löschen"},
	{"id": "befund", "text": "Befund: Pfade über 260 Zeichen (MAX_PATH), Explorer und rd scheitern; Daten laut Meister auf dem Archiv-NAS"},
	{"id": "longpath", "text": "LongPathsEnabled in der Registrierung gesetzt, damit ließ sich der Ordner löschen"},
	{"id": "inst", "text": "Altsystem mit robocopy /mir aus leerem Ordner geleert (bzw. rd mit \\\\?\\-Pfad) und entfernt, Rechnungen unberührt"},
	{"id": "test1", "text": "Test: dir C:\\Export – nur noch Rechnungen, Altsystem weg"},
	{"id": "kunde", "text": "Meister informiert: tiefe Exporte künftig mit kürzeren Pfaden ablegen"},
]

var alt_da := true
var alt_leer := false
var rechnungen_da := true
var leer_da := false
var longpaths := false
var befund_tief := false
var rd_versucht := false
var test_ok := false
var export_geloescht := false


func _init() -> void:
	last_line = "Am Werkstatt-PC gibt's einen alten Ordner, der sich nicht löschen lässt. Werkbank 2, schau mal."


func auftrag_id() -> String:
	return "3.39"


func titel() -> String:
	return "Auftrag 3.39: „Alter Ordner lässt sich nicht löschen – Pfad zu lang“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_339


func ticket_zeilen() -> Array:
	return ZEILEN_339


func ticket_nr() -> String:
	return "#20261224-339"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder will Platz auf dem Werkstatt-PC schaffen.", "farbe": Color(0.25, 0.35, 0.3)}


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


func _pfade(args: Array) -> Array:
	var r: Array = []
	for a in args:
		var s := str(a).replace("\"", "").to_lower()
		if not s.begins_with("/"):
			r.append(s.trim_suffix("\\"))
	return r


func _dir_export() -> String:
	var s := "\n Verzeichnis von C:\\Export\n\n24.12.2026  08:10    <DIR>          .\n"
	if alt_da:
		s += "11.03.2024  17:22    <DIR>          Altsystem\n"
	if rechnungen_da:
		s += "24.12.2026  08:10    <DIR>          Rechnungen\n"
	return s + "               0 Datei(en),              0 Bytes"


## dir, rd/rmdir, del, md/mkdir, robocopy und reg (LongPathsEnabled) auf C:\Export über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower()
	var pf := _pfade(args)
	if p == "dir" and "c:\\export" in al:
		Game.add_time(5, "sicht")
		if pf.size() > 0 and pf[0] == "c:\\export":
			if not alt_da and rechnungen_da and not test_ok:
				test_ok = true
				log_event("dir C:\\Export: Altsystem weg, Rechnungen vorhanden")
			return _dir_export()
		if pf.size() > 0 and pf[0] == ALT:
			if not alt_da:
				return "Die Datei wurde nicht gefunden."
			if alt_leer:
				return "\n Verzeichnis von C:\\Export\\Altsystem\n\n24.12.2026  09:02    <DIR>          .\n               0 Datei(en),              0 Bytes"
			if not "/s" in al:
				return "\n Verzeichnis von C:\\Export\\Altsystem\n\n11.03.2024  17:22    <DIR>          Projekte\n11.03.2024  17:22    <DIR>          Stammdaten\n               0 Datei(en),              0 Bytes\n            40.212.668.416 Bytes frei"
			Game.add_time(20, "sicht")
			if not befund_tief:
				befund_tief = true
				log_event("dir /s: Pfad mit %d Zeichen, „Dateiname zu lang“" % (TIEFER.length() + 30))
			return "\n Verzeichnis von C:\\Export\\Altsystem\\Projekte\\2017\\Kunde_Kronwerk_Maschinenbau_GmbH\n ...\n Verzeichnis von " + TIEFER.substr(0, 90) + "\n" + TIEFER.substr(90, 100) + "\n" + TIEFER.substr(190) + "\n\n11.03.2024  17:22         2.481.152 Querträger_links_Rev_C_Schweißplan_\nfreigegeben.dxf\n\nDer Dateiname oder die Erweiterung ist zu lang.\n\n(Pfadlänge %d Zeichen, Grenze MAX_PATH = 260)" % (TIEFER.length() + 40)
	if p in ["rd", "rmdir", "del", "erase"] and "c:\\export" in al:
		Game.add_time(10, "netz")
		var ziel: String = pf[0] if pf.size() > 0 else ""
		var lang := ziel.begins_with("\\\\?\\")
		ziel = ziel.trim_prefix("\\\\?\\")
		if ziel == "c:\\export":
			return "Der Zugriff wurde verweigert. (Ordner C:\\Export wird von der Buchhaltung benutzt)" if rechnungen_da else ""
		if ziel != ALT:
			return "Das System kann die angegebene Datei nicht finden."
		if not alt_da:
			return "Das System kann die angegebene Datei nicht finden."
		if alt_leer:
			alt_da = false
			log_event("rd C:\\Export\\Altsystem: leeren Ordner entfernt")
			return ""
		if p in ["del", "erase"]:
			rd_versucht = true
			return "C:\\Export\\Altsystem\\Projekte\\2017\\...\\Rev_C_freigegeben_nach_Kundenabnahme\\*\nDer Dateiname oder die Erweiterung ist zu lang."
		if not "/s" in al:
			return "Das Verzeichnis ist nicht leer."
		if lang:
			Game.add_time(120, "netz")
			alt_da = false
			alt_leer = true
			log_event("rd /s /q \\\\?\\C:\\Export\\Altsystem: gelöscht (Präfix für lange Pfade)")
			return ""
		rd_versucht = true
		log_event("rd /s: „Der Dateiname oder die Erweiterung ist zu lang.“" + (" (trotz LongPathsEnabled)" if longpaths else ""))
		return "C:\\Export\\Altsystem\\Projekte\\2017\\Kunde_Kronwerk_Maschinenbau_GmbH\\...\\Revisionen\\Rev_C_freigegeben_nach_Kundenabnahme\\Querträger_links_Rev_C_Schweißplan_freigegeben.dxf\n- Der Dateiname oder die Erweiterung ist zu lang."
	if p in ["md", "mkdir"] and "c:\\leer" in al:
		Game.add_time(3)
		if leer_da:
			return "Ein Unterverzeichnis oder eine Datei mit dem Namen \"C:\\Leer\" existiert bereits."
		leer_da = true
		log_event("md C:\\Leer")
		return ""
	if p == "robocopy" and "c:\\export" in al:
		if pf.size() < 2:
			return "FEHLER: Ungültiger Parameter. robocopy Quelle Ziel [/mir]"
		var quelle: String = pf[0]
		var ziel: String = pf[1]
		var spiegeln: bool = "/mir" in al or "/purge" in al
		if quelle != "c:\\leer":
			Game.add_time(30, "netz")
			return "-------------------------------------------------------------------------------\n   ROBOCOPY     ::     Robustes Dateikopieren\n-------------------------------------------------------------------------------\n  Quelle : %s\\\n    Ziel : %s\\\n\nKopiert wird nichts Sinnvolles: Quelle soll ein leerer Ordner sein, Ziel der zu leerende Ordner." % [quelle, ziel]
		if not leer_da:
			return "%s FEHLER 2 (0x00000002) Zugriff auf Quellverzeichnis c:\\Leer\\\nDas System kann die angegebene Datei nicht finden." % "2026/12/24 09:01:12"
		if not spiegeln:
			return "  Quelle : C:\\Leer\\\n    Ziel : %s\\\n\n               Insgesamt   Kopiert   Übersprungen\n  Verzeich.:        1         0          1\n   Dateien:         0         0          0\n\nOhne /mir oder /purge löscht robocopy im Ziel nichts." % ziel
		Game.add_time(180, "netz")
		if ziel == "c:\\export":
			alt_leer = true
			if rechnungen_da:
				rechnungen_da = false
				export_geloescht = true
				malus.append([-15, "robocopy /mir auf C:\\Export: auch die Rechnungsexporte der Buchhaltung gelöscht."])
				log_event("robocopy C:\\Leer C:\\Export /mir: Rechnungen gelöscht")
			alt_da = false
			return "  Quelle : C:\\Leer\\\n    Ziel : C:\\Export\\\n\n               Insgesamt   Kopiert   Übersprungen    Extras\n  Verzeich.:        1         0          1         4.818\n   Dateien:         0         0          0        61.207\n\n*EXTRA-Verzeichnis gelöscht: C:\\Export\\Rechnungen\\\n*EXTRA-Verzeichnis gelöscht: C:\\Export\\Altsystem\\"
		if ziel != ALT:
			return "FEHLER 2 (0x00000002) Zugriff auf Zielverzeichnis %s\\\nDas System kann die angegebene Datei nicht finden." % ziel
		if not alt_da:
			return "FEHLER 2 (0x00000002) Zugriff auf Zielverzeichnis c:\\Export\\Altsystem\\\nDas System kann die angegebene Datei nicht finden."
		alt_leer = true
		log_event("robocopy C:\\Leer C:\\Export\\Altsystem /mir: Ordner geleert")
		return "  Quelle : C:\\Leer\\\n    Ziel : C:\\Export\\Altsystem\\\n\n               Insgesamt   Kopiert   Übersprungen    Extras\n  Verzeich.:        1         0          1         4.811\n   Dateien:         0         0          0        61.144\n     Bytes:         0         0          0       37,45 g\n\n*EXTRA-Verzeichnis gelöscht: C:\\Export\\Altsystem\\Projekte\\\n*EXTRA-Verzeichnis gelöscht: C:\\Export\\Altsystem\\Stammdaten\\"
	if p == "reg" and "longpathsenabled" in al:
		Game.add_time(5)
		if al.begins_with("add"):
			longpaths = true
			log_event("reg add LongPathsEnabled = 1")
			return "Der Vorgang wurde erfolgreich beendet."
		return "\nHKEY_LOCAL_MACHINE\\SYSTEM\\CurrentControlSet\\Control\\FileSystem\n    LongPathsEnabled    REG_DWORD    %s" % ("0x1" if longpaths else "0x0")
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
	return "Meister informieren (Pfadlänge, Exporte flacher ablegen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "260 Zeichen, und das Altprogramm hat jede Revision noch eine Ebene tiefer gelegt. Beim neuen stellen wir den Export flacher ein."
	log_event("Meister informiert (MAX_PATH, flachere Exporte)")
	talk_customer()


func _behoben() -> bool:
	return not alt_da and rechnungen_da


func _ursache_bekannt() -> bool:
	return befund_tief and asked.has("gebraucht")


func admin_ziel() -> String:
	if not befund_tief:
		return "cmd: dir C:\\Export\\Altsystem /s – wo scheitert es?"
	if alt_da and not alt_leer:
		return "Ordner leeren: md C:\\Leer, robocopy C:\\Leer C:\\Export\\Altsystem /mir"
	if alt_da:
		return "rd C:\\Export\\Altsystem"
	if not test_ok:
		return "Test: dir C:\\Export"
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
	if not befund_tief:
		return "Klassische Programme kennen nur Pfade bis 260 Zeichen. Schau dir mit dir /s an, wie tief der Ordner geht."
	if alt_da:
		return "robocopy kommt mit langen Pfaden klar: Ein leerer Ordner mit /mir auf das Ziel gespiegelt löscht alles darin. Ziel genau angeben!"
	return "Gegenprobe: dir C:\\Export."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_tief and asked.has("gebraucht")
		"longpath":
			return false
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
	var bronze: bool = not alt_da
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Ordner Altsystem entfernt"],
		[rechnungen_da, "C:\\Export\\Rechnungen unberührt"],
		[test_ok, "Gegenprobe: dir C:\\Export"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Pfadlänge belegt und vorher nachgefragt, was bleiben muss"],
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
	var s := "Fragen: was passiert, warum weg, was muss bleiben (C:\\Export\\Rechnungen). Nicht neu aufsetzen. "
	s += "cmd: dir C:\\Export\\Altsystem /s – Pfad über 260 Zeichen. md C:\\Leer, robocopy C:\\Leer C:\\Export\\Altsystem /mir (nicht C:\\Export!), rd C:\\Export\\Altsystem, rd C:\\Leer "
	s += "(oder rd /s /q \\\\?\\C:\\Export\\Altsystem). LongPathsEnabled hilft cmd nicht. Gegenprobe dir C:\\Export, Ticket, Meister informieren."
	return s
