class_name Fall645
extends FallAdmin
## Auftrag 6.45: „Video passt nicht auf den neuen 64-GB-Stick“ – Der Meister will das 6,2 GB große Schulungsvideo
## für den Kunden Albers auf einen neuen Stick (E:) kopieren; der Stick ist ab Werk mit FAT32 formatiert (Dateien
## höchstens 4 GB – 1 Byte). copy meldet „Die Datei ist zu groß für das Zieldateisystem“, obwohl 58 GB frei sind. Auf
## dem Stick liegen schon die Rechnungen für den Kunden. Der Kunde braucht den Stick an seinem Fernseher und am Mac:
## exFAT, nicht NTFS. Methode: `copy` (Fehler), `powershell Get-Volume -DriveLetter E` (FAT32, 58 GB frei),
## `robocopy E:\ C:\Sicherung\Stick /e` (Daten sichern), `format E: /fs:exfat /q`, Daten zurück, Video kopieren,
## Test im Gespräch. Notlösung: NTFS (`convert E: /fs:ntfs` oder format NTFS; Mac/Fernseher nur lesen bzw. gar nicht,
## Bronze). Falle: formatieren ohne Sicherung (Rechnungen weg, −15). Fehlerbild: per-fat32-4gb.
## Koordinaten: Werkstatt-PC WB2.
const FRAGEN_645 := [
	{"id": "was", "frage": "Was passiert beim Kopieren?",
		"antwort": "„Die Datei ist zu groß für das Zieldateisystem.“ Dabei ist der Stick nagelneu und 64 GB groß.",
		"notiz": "Zu groß für das Zieldateisystem."},
	{"id": "daten", "frage": "Ist schon etwas auf dem Stick?",
		"antwort": "Ja, die Rechnungen und das Angebot für Albers. Die müssen mit drauf.",
		"notiz": "Rechnungen auf dem Stick, nicht verlieren."},
	{"id": "geraete", "frage": "Wo will der Kunde den Stick benutzen?",
		"antwort": "Am Fernseher im Besprechungsraum und an seinem Mac.",
		"notiz": "Fernseher und Mac: exFAT."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Der Stick ist gefälscht, wir kaufen einen größeren.",
		"antwort": "Der ist aus dem Fachhandel. Und 58 GB sind laut Explorer frei.",
		"notiz": "Falle: Stick ist in Ordnung."},
]

const ZEILEN_645 := [
	{"id": "fa", "text": "Auftrag: 6,2-GB-Video lässt sich nicht auf den 64-GB-Stick kopieren"},
	{"id": "befund", "text": "Befund: Stick FAT32 (max. 4 GB je Datei), Rechnungen gesichert"},
	{"id": "neu", "text": "Neuen Stick gekauft"},
	{"id": "inst", "text": "Stick mit exFAT formatiert, Rechnungen zurückkopiert, Video kopiert"},
	{"id": "test1", "text": "Test: Video vom Stick abgespielt, Rechnungen vorhanden"},
	{"id": "kunde", "text": "Meister informiert: exFAT für große Dateien und Fernseher/Mac"},
]

var fs := "FAT32"
var gesichert := false
var rechnungen := true
var video := false
var befund_copy := false
var befund_vol := false
var test_ok := false


func _init() -> void:
	last_line = "Das Schulungsvideo für Albers geht nicht auf den neuen Stick. „Zu groß“ – auf einen 64-GB-Stick! Morgen holt er ihn ab."


func auftrag_id() -> String:
	return "6.45"


func titel() -> String:
	return "Auftrag 6.45: „Video passt nicht auf den neuen 64-GB-Stick“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_645


func ticket_zeilen() -> Array:
	return ZEILEN_645


func ticket_nr() -> String:
	return "#20261225-645"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder bereitet Unterlagen für Kunde Albers vor.", "farbe": Color(0.25, 0.35, 0.3)}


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


func _stick_text() -> String:
	var t := " Datenträger in Laufwerk E: ist ALBERS\n Volumeseriennummer: 6A1E-3C07\n\n Verzeichnis von E:\\\n\n"
	if rechnungen:
		t += "02.12.2026  09:14           412.877 Rechnung_2026-118.pdf\n02.12.2026  09:15           388.102 Angebot_Wartung.pdf\n"
	if video:
		t += "29.12.2026  11:40     6.657.931.264 Schulung_KronDiag.mp4\n"
	if not rechnungen and not video:
		t += "Datei nicht gefunden\n"
	return t


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "")
	match p:
		"copy":
			if not "schulung" in al or not "e:" in al:
				return null
			Game.add_time(10, "sicht")
			befund_copy = true
			if fs == "FAT32":
				log_event("copy: zu groß für FAT32")
				return "Die Datei ist zu groß für das Zieldateisystem.\n        0 Datei(en) kopiert."
			Game.add_time(120, "sicht")
			video = true
			test_ok = false
			log_event("Video kopiert (%s)" % fs)
			return "        1 Datei(en) kopiert."
		"dir":
			if not al.begins_with("e:"):
				return null
			Game.add_time(3, "sicht")
			return _stick_text()
		"robocopy":
			if al.begins_with("e:") and "c:\\sicherung" in al:
				Game.add_time(20, "sicht")
				if rechnungen:
					gesichert = true
					log_event("Rechnungen gesichert")
				return "-------------------------------------------------------------------------------\n   ROBOCOPY     ::     Robustes Dateikopieren\n-------------------------------------------------------------------------------\n\n              Insgesamt   Kopiert\n   Dateien:           %d         %d" % [2 if rechnungen else 0, 2 if rechnungen else 0]
			if al.begins_with("c:\\sicherung") and "e:" in al:
				Game.add_time(20, "sicht")
				if gesichert:
					rechnungen = true
					test_ok = false
					log_event("Rechnungen zurückkopiert")
				return "              Insgesamt   Kopiert\n   Dateien:           %d         %d" % [2 if gesichert else 0, 2 if gesichert else 0]
			return null
		"format":
			if not al.begins_with("e:"):
				return null
			Game.add_time(20, "sicht")
			var neu := "NTFS"
			if "exfat" in al:
				neu = "exFAT"
			elif "fat32" in al:
				neu = "FAT32"
			if rechnungen and not gesichert:
				malus.append([-15, "Stick ohne Sicherung formatiert – die Rechnungen für Albers sind weg."])
				log_event("Formatiert ohne Sicherung (Falle)")
			fs = neu
			rechnungen = false
			video = false
			test_ok = false
			log_event("format E: /fs:%s" % neu)
			return "Neuen Datenträger in Laufwerk E: einlegen\nQuickFormat wird ausgeführt...\nDateisystemstrukturen werden erstellt.\nFormatieren beendet.\n  62,5 GB Speicherplatz auf dem Datenträger insgesamt.\n  62,4 GB sind verfügbar."
		"convert":
			if not al.begins_with("e:") or not "ntfs" in al:
				return null
			Game.add_time(30, "sicht")
			if fs == "FAT32":
				fs = "NTFS"
				test_ok = false
				log_event("convert E: /fs:ntfs")
			return "Der Typ des Dateisystems ist FAT32.\nDas Laufwerk wird nach NTFS konvertiert.\nKonvertierung abgeschlossen."
		"powershell":
			if not "get-volume" in al:
				return null
			Game.add_time(5, "sicht")
			befund_vol = true
			log_event("Get-Volume E: %s" % fs)
			var frei := "58.1 GB" if not video else "51.9 GB"
			return "\nDriveLetter FriendlyName FileSystemType DriveType HealthStatus SizeRemaining     Size\n----------- ------------ -------------- --------- ------------ -------------     ----\nE           ALBERS       %-14s Removable Healthy           %s 58.4 GB" % [fs, frei]
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Stick am Fernseher und am Test-Mac ausprobieren", stick_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func stick_test() -> void:
	Game.add_time(120, "sicht")
	if not video:
		last_line = "Ohne Video brauchen wir es gar nicht zu probieren."
	elif fs == "NTFS":
		last_line = "Der Fernseher meldet „Kein unterstütztes Gerät“. Am Mac geht das Video, aber die Rechnungen lassen sich nicht ändern."
	elif not rechnungen:
		last_line = "Das Video läuft am Fernseher und am Mac. Aber wo sind die Rechnungen für Albers?"
	else:
		last_line = "Video läuft am Fernseher und am Mac, die Rechnungen sind auch da. Perfekt."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Test: Fernseher und Mac")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (FAT32-Grenze, exFAT)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Vier Gigabyte pro Datei – das erklärt es. Neue Sticks formatiere ich ab jetzt gleich mit exFAT."
	log_event("Meister informiert (exFAT)")
	talk_customer()


func _behoben() -> bool:
	return fs == "exFAT" and video and rechnungen


func _ursache_bekannt() -> bool:
	return befund_copy and befund_vol


func admin_ziel() -> String:
	if not befund_copy:
		return "cmd: copy C:\\Videos\\Schulung_KronDiag.mp4 E:\\"
	if not befund_vol:
		return "cmd: powershell Get-Volume -DriveLetter E"
	if fs == "FAT32" and not gesichert:
		return "cmd: robocopy E:\\ C:\\Sicherung\\Stick /e"
	if fs != "exFAT":
		return "cmd: format E: /fs:exfat /q"
	if not rechnungen:
		return "cmd: robocopy C:\\Sicherung\\Stick E:\\ /e"
	if not video:
		return "cmd: copy C:\\Videos\\Schulung_KronDiag.mp4 E:\\"
	if not test_ok:
		return "Gespräch: Fernseher und Mac testen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_vol:
		return "Platz ist genug. Welches Dateisystem hat der Stick, und wie groß darf dort eine einzelne Datei sein?"
	return "FAT32 erlaubt höchstens 4 GB je Datei. Erst sichern, dann exFAT (Fernseher und Mac), Daten zurück, Video kopieren."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt() and gesichert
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
	var bronze: bool = video
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("geraete") and asked.has("daten") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Video auf dem Stick"],
		[_behoben(), "exFAT, Rechnungen erhalten, Video drauf"],
		[test_ok, "Funktionstest: Fernseher und Mac"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Fehler und Dateisystem belegt, vorher gesichert"],
		[asked.has("geraete") and asked.has("daten"), "Zielgeräte und vorhandene Daten erfragt"],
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
	var s := "Fragen: was (zu groß für das Zieldateisystem), Daten (Rechnungen), Geräte (Fernseher, Mac). Stick ist nicht gefälscht. "
	s += "cmd: copy (Fehler), powershell Get-Volume -DriveLetter E (FAT32, 58 GB frei), robocopy E:\\ C:\\Sicherung\\Stick /e, "
	s += "format E: /fs:exfat /q, robocopy C:\\Sicherung\\Stick E:\\ /e, Video kopieren. Fernseher und Mac testen, Ticket, Meister informieren."
	return s
