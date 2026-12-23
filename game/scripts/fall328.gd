class_name Fall328
extends FallAdmin
## Auftrag 3.28: „Rechnung.pdf aus der Mail öffnet nicht“ – Azubi Jonas hat aus einer Mail eine „Rechnung“ geladen;
## im Explorer heißt sie Rechnung_Dezember.pdf, Doppelklick „tut nichts“, er will es noch mal probieren. Tatsächlich
## ist es Rechnung_Dezember.pdf.exe, Fenster OS blendet bekannte Dateiendungen aus. Methode am Werkstatt-PC
## (Werkbank 2): `dir C:\Users\jonas\Downloads` (.pdf.exe, 2,3 MB), `reg query … Explorer\Advanced /v HideFileExt`
## (0x1), Dateiendungen einblenden (`reg add … /d 0 /f`), Prüfung mit dem Werkstatt-Scanner `fsscan <Datei>`
## (Fund, Quarantäne) bzw. `del`, danach `fsscan /voll` ohne Fund. Fallen: Datei öffnen (`start`, Abzug), Mail zur
## Warnung an alle weiterleiten (Fangfrage). Fehlerbild: os-versteckte-dateiendung. Koordinaten: Werkstatt-PC auf
## Werkbank 2.

const DATEI := "rechnung_dezember.pdf.exe"

const FRAGEN_328 := [
	{"id": "was", "frage": "Was ist mit der Datei passiert?",
		"antwort": "Jonas hat eine Rechnung aus einer Mail geladen. Doppelklick, nichts passiert. Er wollte es gleich noch mal versuchen, da hab ich ihn gestoppt.",
		"notiz": "Anhang „Rechnung“ heruntergeladen, Doppelklick ohne sichtbare Reaktion – nicht noch mal öffnen."},
	{"id": "mail", "frage": "Von wem kam die Mail?",
		"antwort": "Angeblich vom Teilekontor. Aber die Adresse war irgendwas mit teilekontor-rechnung.info.",
		"notiz": "Absender gefälscht: teilekontor-rechnung.info statt teilekontor.de."},
	{"id": "wann", "frage": "Hat er die Datei wirklich geöffnet?",
		"antwort": "Er sagt, er hat sie im Download-Ordner gesehen, doppelgeklickt hat er nicht – da kam ich dazwischen.",
		"notiz": "Laut Jonas nicht ausgeführt – trotzdem prüfen."},
	# Fangfrage
	{"id": "weiter", "falle": true, "frage": "Ich leite die Mail mit Anhang an alle weiter, damit jeder gewarnt ist.",
		"antwort": "Dann hat ja jeder den Anhang im Postfach! Lieber eine Warnung ohne Anhang, oder?",
		"notiz": "Falle: verdächtige Anhänge nie weiterleiten."},
]

const ZEILEN_328 := [
	{"id": "fa", "text": "Auftrag: verdächtiger Anhang „Rechnung_Dezember.pdf“ im Download-Ordner von Jonas"},
	{"id": "befund", "text": "Befund: Datei heißt Rechnung_Dezember.pdf.exe, Dateiendungen im Explorer ausgeblendet"},
	{"id": "geoeffnet", "text": "Datei zur Prüfung geöffnet"},
	{"id": "inst", "text": "Datei vom Scanner in Quarantäne bzw. gelöscht, Dateiendungen eingeblendet"},
	{"id": "test1", "text": "Test: vollständige Überprüfung ohne Fund, Download-Ordner sauber"},
	{"id": "kunde", "text": "Meister und Jonas informiert: Dateiendung prüfen, Anhänge nicht weiterleiten"},
]

var datei_da := true
var geoeffnet := false
var ext_sichtbar := false
var befund_dir := false
var befund_reg := false
var gescannt := false          ## Datei mit fsscan geprüft
var voll_ok := false


func _init() -> void:
	last_line = "Kannst du mal an Jonas' PC schauen? Der hat eine „Rechnung“ aus einer Mail geladen, die sich nicht öffnen lässt. Mir ist das nicht geheuer."


func auftrag_id() -> String:
	return "3.28"


func titel() -> String:
	return "Auftrag 3.28: „Rechnung.pdf aus der Mail öffnet nicht“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_328


func ticket_zeilen() -> Array:
	return ZEILEN_328


func ticket_nr() -> String:
	return "#20261223-328"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat Jonas gerade noch gestoppt.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "jonas"
	return pc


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



func _dir() -> String:
	var t := "\n Verzeichnis von C:\\Users\\jonas\\Downloads\n\n23.12.2026  08:12    <DIR>          .\n23.12.2026  08:12    <DIR>          ..\n"
	t += "18.12.2026  14:20           412.880 Lieferschein_4711.pdf\n"
	if datei_da:
		t += "23.12.2026  07:58         2.391.552 Rechnung_Dezember.pdf.exe\n"
	t += "               %d Datei(en),     %s Bytes" % [2 if datei_da else 1, "2.804.432" if datei_da else "412.880"]
	return t


## dir, reg, fsscan, del und start über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "")
	match p:
		"dir":
			if not "downloads" in al:
				return null
			Game.add_time(4)
			if datei_da and not befund_dir:
				befund_dir = true
				log_event("dir Downloads: Rechnung_Dezember.pdf.exe")
			return _dir()
		"reg":
			if not "hidefileext" in al:
				return null
			Game.add_time(5)
			if al.begins_with("query"):
				if not ext_sichtbar and not befund_reg:
					befund_reg = true
					log_event("HideFileExt = 1")
				return "\nHKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced\n    HideFileExt    REG_DWORD    0x%d" % (0 if ext_sichtbar else 1)
			if al.begins_with("add") and "/d 0" in al:
				ext_sichtbar = true
				log_event("HideFileExt auf 0 – Dateiendungen sichtbar")
				return "Der Vorgang wurde erfolgreich beendet."
			if al.begins_with("add") and "/d 1" in al:
				ext_sichtbar = false
				return "Der Vorgang wurde erfolgreich beendet."
			return null
		"fsscan":
			Game.add_time(30)
			if al.begins_with("/voll"):
				Game.add_time(600)
				if datei_da:
					return "Fenster-Sicherheit · Vollständige Überprüfung\n\n1 Bedrohung gefunden:\n  Trojaner:Fenster/Rechnungslader.A  C:\\Users\\jonas\\Downloads\\Rechnung_Dezember.pdf.exe\n\nMit fsscan <Datei> in Quarantäne verschieben."
				if not geoeffnet:
					voll_ok = true
					log_event("fsscan /voll: keine Bedrohungen")
					return "Fenster-Sicherheit · Vollständige Überprüfung\n\n214.880 Dateien geprüft. Keine Bedrohungen gefunden."
				return "Fenster-Sicherheit · Vollständige Überprüfung\n\n2 Bedrohungen gefunden:\n  Trojaner:Fenster/Rechnungslader.A  C:\\Users\\jonas\\AppData\\Roaming\\updsvc.exe\n  Autostart-Eintrag „UpdSvc“\n\nDer PC muss neu aufgesetzt werden."
			if DATEI in al:
				if not datei_da:
					return "Datei nicht gefunden."
				datei_da = false
				gescannt = true
				log_event("fsscan Rechnung_Dezember.pdf.exe: Fund, Quarantäne")
				return "Fenster-Sicherheit · Datei überprüfen\n\nBedrohung gefunden: Trojaner:Fenster/Rechnungslader.A\nAktion: In Quarantäne verschoben."
			return "Fenster-Sicherheit – Befehlszeile\n\nfsscan <Datei>   Datei prüfen\nfsscan /voll     vollständige Überprüfung"
		"del", "erase":
			if not DATEI in al:
				return null
			Game.add_time(3)
			if datei_da:
				datei_da = false
				log_event("del Rechnung_Dezember.pdf.exe")
			return ""
		"start":
			if not DATEI in al and not "rechnung_dezember" in al:
				return null
			_oeffnen()
			return ""
	if DATEI in p or p.ends_with("rechnung_dezember.pdf"):
		_oeffnen()
		return ""
	return null


func _oeffnen() -> void:
	if not datei_da or geoeffnet:
		return
	geoeffnet = true
	malus.append([-20, "Verdächtigen Anhang ausgeführt: Der PC ist jetzt infiziert."])
	log_event("Rechnung_Dezember.pdf.exe ausgeführt (Falle)")


func _behoben() -> bool:
	return not datei_da and ext_sichtbar and not geoeffnet


func _ursache_bekannt() -> bool:
	return befund_dir and befund_reg


func informieren_text() -> String:
	return "Meister und Jonas informieren (Dateiendung, Anhänge)"


func inform() -> void:
	informed = true
	Game.add_time(60, "fragen")
	last_line = "Eine .exe im PDF-Kostüm … Jonas, ab jetzt erst auf die Endung gucken. Danke dir!"
	log_event("Meister und Jonas informiert")
	talk_customer()


func admin_ziel() -> String:
	if not befund_dir:
		return "cmd: dir C:\\Users\\jonas\\Downloads – wie heißt die Datei wirklich?"
	if not befund_reg and not ext_sichtbar:
		return "reg query HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced /v HideFileExt"
	if not ext_sichtbar:
		return "Dateiendungen einblenden: reg add … /v HideFileExt /t REG_DWORD /d 0 /f"
	if datei_da:
		return "Datei prüfen: fsscan C:\\Users\\jonas\\Downloads\\Rechnung_Dezember.pdf.exe"
	if not voll_ok:
		return "Test: fsscan /voll"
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
	if datei_da:
		return "Nie öffnen, um zu sehen, was es ist: erst den echten Namen ansehen (dir zeigt die Endung immer)."
	return "Danach den ganzen PC prüfen – war der Anhang schon aktiv?"


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_dir
		"geoeffnet":
			return geoeffnet
		"inst":
			return not datei_da and ext_sichtbar
		"test1":
			return voll_ok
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
	var bronze: bool = not datei_da and not geoeffnet
	var silver: bool = _behoben() and voll_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and gescannt and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Schädling entfernt, ohne ihn auszuführen"],
		[_behoben(), "Dateiendungen eingeblendet"],
		[voll_ok, "Funktionstest: vollständige Überprüfung ohne Fund"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and gescannt and doc.get("befund", false), "Sonderleistung: echter Dateiname und Einstellung belegt, Fund vom Scanner bestätigt"],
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
	var s := "Fragen: was ist passiert, Absender (teilekontor-rechnung.info), wirklich geöffnet? Datei nicht öffnen, Mail nicht weiterleiten. "
	s += "cmd: dir C:\\Users\\jonas\\Downloads – Rechnung_Dezember.pdf.exe. reg query … Explorer\\Advanced /v HideFileExt (0x1), reg add … /d 0 /f. "
	s += "fsscan C:\\Users\\jonas\\Downloads\\Rechnung_Dezember.pdf.exe – Quarantäne. fsscan /voll – keine Bedrohungen. Ticket, Meister und Jonas informieren."
	return s
