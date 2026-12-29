class_name Fall344
extends FallAdmin
## Auftrag 3.44: „Datei-Explorer stürzt bei jedem Rechtsklick ab“ – Am Werkstatt-PC (Werkbank 2) verschwindet der
## Explorer samt Taskleiste, sobald man eine Datei mit rechts anklickt. Ursache: Der Deinstaller von TurboPutz hat die
## Programmdateien gelöscht, aber die Kontextmenü-Erweiterung `TurboPutzShell` unter
## `HKCR\*\shellex\ContextMenuHandlers` stehen lassen; deren Rest-DLL stürzt beim Laden ab.
## Methode: `powershell Get-WinEvent -FilterHashtable @{LogName='Application';Id=1000} -MaxEvents 3`
## (explorer.exe, fehlerhaftes Modul turboputzshell64.dll), `reg query "HKCR\*\shellex\ContextMenuHandlers"`,
## `reg delete "HKCR\*\shellex\ContextMenuHandlers\TurboPutzShell" /f`, Explorer neu starten (`taskkill /f /im explorer.exe`,
## `start explorer`), Rechtsklick-Test (Gespräch). Falle: ganzen Schlüssel ContextMenuHandlers löschen (andere
## Erweiterungen weg); Fangfrage TurboPutz neu installieren. Ohne Explorer-Neustart wirkt die Änderung erst nach der
## Anmeldung. Fehlerbild: os-shellext. Koordinaten: Werkbank 2.

const SCHLUESSEL := "hkcr\\*\\shellex\\contextmenuhandlers"
const EINTRAEGE := ["7-Zip", "FensterSicherheit", "TurboPutzShell"]

const FRAGEN_344 := [
	{"id": "was", "frage": "Was passiert genau?",
		"antwort": "Rechtsklick auf eine Datei – und zack, alle Explorer-Fenster weg, die Taskleiste flackert, dann kommt sie wieder. Linksklick geht.",
		"notiz": "Rechtsklick auf Dateien: Explorer stürzt ab und startet neu."},
	{"id": "seit", "frage": "Seit wann? Wurde etwas installiert oder entfernt?",
		"antwort": "Seit gestern. Jonas hat den TurboPutz deinstalliert, weil Sie gesagt haben, dass der nur Ärger macht.",
		"notiz": "Seit Deinstallation von TurboPutz – Rest einer Kontextmenü-Erweiterung?"},
	{"id": "ordner", "frage": "Auch beim Rechtsklick auf einen Ordner oder den Desktop?",
		"antwort": "Auf den Desktop geht's. Auf Ordner auch. Nur bei Dateien.",
		"notiz": "Nur Dateien (Schlüssel *), nicht Ordner (Directory) – passt zu einer Erweiterung für alle Dateitypen."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich installiere TurboPutz einfach wieder, dann passt die DLL wieder.",
		"antwort": "Den haben wir doch gerade erst rausgeschmissen! Den will ich nicht wiederhaben.",
		"notiz": "Falle: das entfernte Programm wieder installieren, statt den Rest zu entfernen."},
]

const ZEILEN_344 := [
	{"id": "fa", "text": "Auftrag: Datei-Explorer stürzt bei Rechtsklick auf Dateien ab"},
	{"id": "befund", "text": "Befund: Anwendungsfehler 1000 explorer.exe, Modul turboputzshell64.dll (Rest nach Deinstallation)"},
	{"id": "neu", "text": "TurboPutz neu installiert"},
	{"id": "inst", "text": "Kontextmenü-Eintrag TurboPutzShell unter HKCR\\*\\shellex\\ContextMenuHandlers gelöscht, Explorer neu gestartet"},
	{"id": "test1", "text": "Test: Rechtsklick auf Dateien zeigt das Kontextmenü, Einträge 7-Zip und Fenster-Sicherheit vorhanden"},
	{"id": "kunde", "text": "Meister informiert: Reste von Deinstallationen können Shell-Erweiterungen zurücklassen"},
]

var eintraege: Array = EINTRAEGE.duplicate()
var alles_weg := false
var befund_event := false
var befund_reg := false
var test_ok := false


func _init() -> void:
	last_line = "Am Werkstatt-PC fliegt mir bei jedem Rechtsklick auf eine Datei der ganze Explorer weg. Werkbank 2, schau mal bitte."


func auftrag_id() -> String:
	return "3.44"


func titel() -> String:
	return "Auftrag 3.44: „Datei-Explorer stürzt bei jedem Rechtsklick ab“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_344


func ticket_zeilen() -> Array:
	return ZEILEN_344


func ticket_nr() -> String:
	return "#20261224-344"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder packt Protokolle gern per Rechtsklick in ein Archiv.", "farbe": Color(0.25, 0.35, 0.3)}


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


## Ein neu gestarteter Explorer (oder eine neue Anmeldung) lädt die Erweiterungen neu.
func on_os_started() -> void:
	super()
	_neu_laden()
	test_ok = false


func os_abgemeldet() -> void:
	_neu_laden()
	test_ok = false


## Welche Erweiterungen hat der laufende Explorer geladen? Erst nach Neustart des Explorers gilt der Stand der Registrierung.
var _geladen: Array = EINTRAEGE.duplicate()


func _neu_laden() -> void:
	_geladen = eintraege.duplicate()


func _absturz() -> bool:
	return "TurboPutzShell" in _geladen


func _behoben() -> bool:
	return not "TurboPutzShell" in eintraege and not alles_weg


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower().replace("\"", "")
	var p := prog.to_lower()
	if p == "powershell" and al.begins_with("get-winevent") and ("1000" in al or "application" in al):
		Game.add_time(10, "sicht")
		if not befund_event:
			befund_event = true
			log_event("Get-WinEvent Application 1000: explorer.exe, turboputzshell64.dll")
		var t := "\n   ProviderName: Application Error\n\nTimeCreated          Id LevelDisplayName Message\n-----------          -- ---------------- -------"
		for z in ["08:41:12", "08:39:57", "08:12:03"]:
			t += "\n24.12.2026 %s  1000 Fehler           Name der fehlerhaften Anwendung: explorer.exe, Version: 11.4.2610.1,\n                                          Name des fehlerhaften Moduls: turboputzshell64.dll, Version: 4.2.0.118,\n                                          Ausnahmecode: 0xc0000005, Pfad: C:\\Programme\\TurboPutz\\turboputzshell64.dll" % z
		return t
	if p == "dir" and "turboputz" in al:
		Game.add_time(4, "sicht")
		return "\n Verzeichnis von C:\\Programme\\TurboPutz\n\n24.12.2026  08:02    <DIR>          .\n23.12.2026  16:40           412.672 turboputzshell64.dll\n               1 Datei(en),        412.672 Bytes\n\n(Rest nach der Deinstallation: nur noch die Shell-Erweiterung.)"
	if p == "reg" and SCHLUESSEL in al:
		Game.add_time(8, "sicht")
		if al.begins_with("query"):
			if alles_weg:
				return "FEHLER: Der angegebene Registrierungsschlüssel bzw. Wert wurde nicht gefunden."
			if "TurboPutzShell" in eintraege and not befund_reg:
				befund_reg = true
				log_event("reg query ContextMenuHandlers: TurboPutzShell vorhanden")
			var t := ""
			for e in eintraege:
				t += "\nHKEY_CLASSES_ROOT\\*\\shellex\\ContextMenuHandlers\\%s" % e
			return t
		if al.begins_with("delete"):
			var rest := al.substr(al.find(SCHLUESSEL) + SCHLUESSEL.length()).strip_edges()
			if rest.begins_with("\\turboputzshell"):
				if not "TurboPutzShell" in eintraege:
					return "FEHLER: Der angegebene Registrierungsschlüssel bzw. Wert wurde nicht gefunden."
				eintraege.erase("TurboPutzShell")
				test_ok = false
				log_event("reg delete ContextMenuHandlers\\TurboPutzShell")
				return "Der Vorgang wurde erfolgreich beendet."
			if rest == "" or rest.begins_with("/"):
				if not alles_weg:
					alles_weg = true
					eintraege.clear()
					test_ok = false
					malus.append([-10, "Ganzen Schlüssel ContextMenuHandlers gelöscht: auch 7-Zip und Fenster-Sicherheit fehlen im Kontextmenü."])
					log_event("reg delete ContextMenuHandlers komplett (Falle)")
				return "Der Vorgang wurde erfolgreich beendet."
			return "FEHLER: Der angegebene Registrierungsschlüssel bzw. Wert wurde nicht gefunden."
		return "FEHLER: Ungültige Syntax."
	if p == "taskkill" and "explorer.exe" in al:
		Game.add_time(5, "sicht")
		log_event("taskkill explorer.exe")
		return "ERFOLGREICH: Der Prozess \"explorer.exe\" mit PID 5212 wurde beendet."
	if p == "start" and "explorer" in al:
		Game.add_time(5, "sicht")
		_neu_laden()
		test_ok = false
		log_event("Explorer neu gestartet: Erweiterungen neu geladen")
		return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Meister mit rechts auf eine Datei klicken lassen", rechtsklick])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func rechtsklick() -> void:
	Game.add_time(30, "sicht")
	if _absturz():
		last_line = "Zack – alles weg, Taskleiste flackert. Wie vorher."
		log_event("Rechtsklick: Explorer stürzt ab")
	elif alles_weg:
		last_line = "Kein Absturz mehr. Aber wo ist „Zum Archiv hinzufügen“? Und „Mit Fenster-Sicherheit prüfen“ fehlt auch."
		log_event("Rechtsklick: Menü ohne 7-Zip und Fenster-Sicherheit")
	else:
		last_line = "Menü kommt, „Zum Archiv hinzufügen“ ist da, kein Absturz. Danke!"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Rechtsklick: Kontextmenü vollständig, kein Absturz")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Reste von Deinstallationen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der Deinstaller räumt also nicht mal selbst auf. Na, dann bin ich doppelt froh, dass er weg ist."
	log_event("Meister informiert (Shell-Erweiterung als Rest)")
	talk_customer()


func admin_ziel() -> String:
	if not befund_event:
		return "cmd: powershell Get-WinEvent -FilterHashtable @{LogName='Application';Id=1000} -MaxEvents 3"
	if not befund_reg:
		return "cmd: reg query \"HKCR\\*\\shellex\\ContextMenuHandlers\""
	if "TurboPutzShell" in eintraege:
		return "reg delete \"HKCR\\*\\shellex\\ContextMenuHandlers\\TurboPutzShell\" /f"
	if _absturz():
		return "Explorer neu starten: taskkill /f /im explorer.exe, dann start explorer"
	if not test_ok:
		return "Rechtsklick-Test (Gespräch)."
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
	if not befund_event:
		return "Ein Absturz hinterlässt in der Anwendungsprotokoll-Ereignisanzeige die ID 1000 – mit dem Modul, das ihn ausgelöst hat."
	return "Kontextmenü-Erweiterungen für alle Dateien stehen unter HKCR\\*\\shellex\\ContextMenuHandlers. Nur den Rest löschen, dann den Explorer neu starten."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_event
		"neu":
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
	var bronze: bool = not "TurboPutzShell" in eintraege
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund_event and befund_reg and doc.get("befund", false) and asked.has("seit") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Defekte Kontextmenü-Erweiterung entfernt"],
		[_behoben(), "Nur TurboPutzShell gelöscht, andere Erweiterungen erhalten"],
		[test_ok, "Funktionstest: Rechtsklick nach Explorer-Neustart"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[befund_event and befund_reg and doc.get("befund", false), "Sonderleistung: Ereignis 1000 und Registrierung belegt"],
		[asked.has("seit"), "Auslöser erfragt (Deinstallation)"],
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
	var s := "Fragen: was passiert (Rechtsklick auf Dateien), seit wann (TurboPutz deinstalliert), auch Ordner (nein). TurboPutz nicht neu installieren. "
	s += "cmd: powershell Get-WinEvent -FilterHashtable @{LogName='Application';Id=1000} -MaxEvents 3 – explorer.exe, Modul turboputzshell64.dll. "
	s += "reg query \"HKCR\\*\\shellex\\ContextMenuHandlers\", reg delete \"…\\TurboPutzShell\" /f (nicht den ganzen Schlüssel), taskkill /f /im explorer.exe, start explorer. "
	s += "Rechtsklick-Test, Ticket, Meister informieren."
	return s
