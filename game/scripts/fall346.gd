class_name Fall346
extends FallAdmin
## Auftrag 3.46: „Papierkorb ist beschädigt“ – Am Werkstatt-PC (Werkbank 2) kommt beim Löschen im Explorer die Meldung
## „Der Papierkorb auf C:\ ist beschädigt. Möchten Sie den Papierkorb für dieses Laufwerk leeren?“. Nach einem
## Stromausfall beim Löschen ist der Ordner C:\$Recycle.Bin inkonsistent. Im Papierkorb liegt aber noch das Angebot,
## das der Meister braucht.
## Methode: Meister fragen, ob noch etwas im Papierkorb gebraucht wird; Papierkorb öffnen und das Angebot
## wiederherstellen (Gespräch), `dir C:\$Recycle.Bin /a` (verwaister Eintrag), `rd /s /q C:\$Recycle.Bin` (wird beim
## nächsten Löschen neu angelegt; ohne /s: Verzeichnis nicht leer), Testdatei löschen (Gespräch).
## Fallen: Dialog mit „Ja“ bestätigen, bevor das Angebot gesichert ist (Daten weg, Bronze); `chkdsk C: /r` kostet
## Stunden; Fangfrage Neuinstallation. Fehlerbild: os-papierkorb. Koordinaten: Werkstatt-PC auf Werkbank 2.

const SID_ORDNER := "S-1-5-21-3148822041-2205412977-1880637341-1001"

const FRAGEN_346 := [
	{"id": "was", "frage": "Wann kommt die Meldung genau?",
		"antwort": "Bei jedem Löschen im Explorer: „Der Papierkorb auf C:\\ ist beschädigt. Möchten Sie den Papierkorb leeren?“ Ich hab immer Nein gedrückt.",
		"notiz": "Meldung „Papierkorb beschädigt“ bei jedem Löschen, bisher Nein."},
	{"id": "seit", "frage": "Seit wann? Ist etwas vorgefallen?",
		"antwort": "Seit Montag. Da ist der Strom weg, genau als ich einen großen Ordner gelöscht hab.",
		"notiz": "Stromausfall während des Löschens."},
	{"id": "inhalt", "frage": "Liegt im Papierkorb noch etwas, das Sie brauchen?",
		"antwort": "Oh – ja! Das Angebot für den Lagerumbau, Angebot_Lager.xlsx. Das hab ich aus Versehen gelöscht und wollte es zurückholen.",
		"notiz": "Angebot_Lager.xlsx muss vorher gerettet werden."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Das System ist beschädigt, ich setze den PC neu auf.",
		"antwort": "Wegen dem Papierkorb? Da hängt die ganze Werkstattsoftware dran, das dauert doch einen Tag.",
		"notiz": "Falle: Neuinstallation wegen eines Ordners."},
]

const ZEILEN_346 := [
	{"id": "fa", "text": "Auftrag: Meldung „Papierkorb auf C: ist beschädigt“ beim Löschen"},
	{"id": "befund", "text": "Befund: C:\\$Recycle.Bin nach Stromausfall inkonsistent, verwaister Eintrag ohne Metadaten"},
	{"id": "neu", "text": "Windows neu installiert"},
	{"id": "inst", "text": "Angebot_Lager.xlsx wiederhergestellt, danach rd /s /q C:\\$Recycle.Bin, Papierkorb neu angelegt"},
	{"id": "test1", "text": "Test: Testdatei gelöscht, liegt ohne Meldung im Papierkorb"},
	{"id": "kunde", "text": "Meister informiert: alte Papierkorb-Inhalte sind weg, Angebot liegt wieder auf dem Desktop"},
]

var kaputt := true
var angebot := "papierkorb"
var chkdsk := false
var befund_dir := false
var test_ok := false


func _init() -> void:
	last_line = "Jedes Mal, wenn ich am Werkstatt-PC was lösche, kommt eine Meldung, der Papierkorb wär beschädigt. Was ist da los?"


func auftrag_id() -> String:
	return "3.46"


func titel() -> String:
	return "Auftrag 3.46: „Papierkorb ist beschädigt“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_346


func ticket_zeilen() -> Array:
	return ZEILEN_346


func ticket_nr() -> String:
	return "#20261224-346"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder räumt gerade seine Dateien auf.", "farbe": Color(0.25, 0.35, 0.3)}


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


func werkstatt_pc_optionen() -> Array:
	return []


## dir, rd und chkdsk auf den Papierkorb über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "")
	if p == "dir" and "$recycle.bin" in al:
		Game.add_time(5, "sicht")
		if not "/a" in al:
			return "\n Volume in Laufwerk C: hat keine Bezeichnung.\n\n Verzeichnis von C:\\\n\nDatei nicht gefunden\n(Der Ordner ist versteckt und ein Systemordner: dir /a)"
		if not kaputt:
			var d := Time.get_date_dict_from_system()
			var now := int(START_CLOCK + game_time)
			return "\n Verzeichnis von C:\\$Recycle.Bin\n\n%02d.%02d.%d  %02d:%02d    <DIR>          %s\n               0 Datei(en)              0 Bytes" % [int(d["day"]), int(d["month"]), int(d["year"]), now / 3600, (now / 60) % 60, SID_ORDNER]
		if SID_ORDNER.to_lower() in al:
			if not befund_dir:
				befund_dir = true
				log_event("dir $Recycle.Bin: $R-Dateien ohne passende $I-Einträge")
			var t := "\n Verzeichnis von C:\\$Recycle.Bin\\%s\n\n" % SID_ORDNER
			if angebot == "papierkorb":
				t += "21.12.2026  16:02            48.211 $IK7Q2LM.xlsx\n21.12.2026  16:02         1.207.552 $RK7Q2LM.xlsx\n"
			t += "21.12.2026  17:44    <DIR>          $RX0Z8PA\n21.12.2026  17:44               544 desktop.ini\n\n(Zum Ordner $RX0Z8PA fehlt die $I-Datei mit den Metadaten – der Löschvorgang wurde unterbrochen.)"
			return t
		return "\n Verzeichnis von C:\\$Recycle.Bin\n\n03.03.2024  10:12    <DIR>          %s\n               0 Datei(en)              0 Bytes\n               1 Verzeichnis(se)" % SID_ORDNER
	if p in ["rd", "rmdir"] and "$recycle.bin" in al:
		Game.add_time(10)
		if not kaputt:
			return "Das System kann die angegebene Datei nicht finden." if not "$recycle.bin" in al else ""
		if not "/s" in al:
			return "Das Verzeichnis ist nicht leer."
		kaputt = false
		test_ok = false
		if angebot == "papierkorb":
			angebot = "weg"
			malus.append([-10, "Papierkorb gelöscht, bevor das Angebot gerettet war."])
			log_event("rd /s /q C:\\$Recycle.Bin – Angebot noch drin, jetzt weg")
		else:
			log_event("rd /s /q C:\\$Recycle.Bin")
		return ""
	if p == "chkdsk" and "/r" in al:
		if not chkdsk:
			chkdsk = true
			Game.add_time(3 * 3600)
			malus.append([-5, "chkdsk /r über Stunden – der Papierkorb ist ein Ordnerproblem, kein Plattenfehler."])
			log_event("chkdsk C: /r (drei Stunden, ohne Wirkung)")
		return "\nDas Volume ist in Verwendung. Die Überprüfung wurde beim nächsten Start durchgeführt:\nEs wurden keine Probleme gefunden.\n(Drei Stunden Prüfung, der Papierkorb meldet weiter einen Fehler.)"
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Im Explorer eine Testdatei löschen", loeschen])
	if kaputt:
		opts.append(["Meldung mit „Ja“ bestätigen (Papierkorb leeren)", ja_leeren])
	opts.append(["Papierkorb öffnen", papierkorb])
	if angebot == "papierkorb":
		opts.append(["Angebot_Lager.xlsx wiederherstellen", wiederherstellen])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func loeschen() -> void:
	Game.add_time(30, "sicht")
	if kaputt:
		last_line = "„Der Papierkorb auf C:\\ ist beschädigt. Möchten Sie den Papierkorb für dieses Laufwerk leeren?“ – Ja / Nein. Ich drück Nein."
		log_event("Löschen: Meldung Papierkorb beschädigt")
	else:
		last_line = "Gelöscht, keine Meldung. Die Testdatei liegt im Papierkorb – und lässt sich wiederherstellen."
		if not test_ok:
			test_ok = true
			log_event("Test: Löschen ohne Meldung, Datei im Papierkorb")
	talk_customer()


func ja_leeren() -> void:
	Game.add_time(30, "sicht")
	kaputt = false
	test_ok = false
	if angebot == "papierkorb":
		angebot = "weg"
		malus.append([-10, "Papierkorb geleert, bevor das Angebot gerettet war."])
		log_event("Meldung mit Ja bestätigt – Angebot im Papierkorb gelöscht")
		last_line = "Ja gedrückt, Meldung weg. Moment – war da nicht noch mein Angebot drin?"
	else:
		log_event("Meldung mit Ja bestätigt – Papierkorb geleert")
		last_line = "Ja gedrückt, der Papierkorb ist leer und die Meldung weg."
	talk_customer()


func papierkorb() -> void:
	Game.add_time(30, "sicht")
	if angebot == "papierkorb":
		last_line = "Im Papierkorb: „Angebot_Lager.xlsx – gelöscht am 21.12.2026 16:02, Ursprung C:\\Users\\systemhaus\\Desktop“. Der große Ordner von Montag fehlt in der Liste."
	elif angebot == "weg":
		last_line = "Der Papierkorb ist leer. Das Angebot ist weg … dann muss ich die Firma anrufen."
	else:
		last_line = "Der Papierkorb ist leer%s." % (" bis auf die Testdatei" if test_ok else "")
	talk_customer()


func wiederherstellen() -> void:
	Game.add_time(30, "sicht")
	angebot = "desktop"
	last_line = "Angebot_Lager.xlsx liegt wieder auf dem Desktop. Ich mach es gleich auf – ja, alles drin."
	log_event("Angebot_Lager.xlsx wiederhergestellt")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Papierkorb neu angelegt, alter Inhalt weg)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Gut, dass du gefragt hast, bevor du ihn geleert hast. Der Rest im Papierkorb war eh Müll."
	log_event("Meister informiert (Papierkorb neu)")
	talk_customer()


func _behoben() -> bool:
	return not kaputt and angebot == "desktop"


func _ursache_bekannt() -> bool:
	return befund_dir and asked.has("seit")


func admin_ziel() -> String:
	if not asked.has("inhalt") and angebot == "papierkorb":
		return "Meister fragen: wird im Papierkorb noch etwas gebraucht?"
	if angebot == "papierkorb":
		return "Gespräch: Papierkorb öffnen, Angebot wiederherstellen"
	if not befund_dir:
		return "Werkstatt-PC, cmd: dir C:\\$Recycle.Bin /a"
	if kaputt:
		return "cmd: rd /s /q C:\\$Recycle.Bin"
	if not test_ok:
		return "Gespräch: Testdatei im Explorer löschen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if angebot == "papierkorb":
		return "Bevor der Papierkorb geleert wird: Liegt darin noch etwas, das gebraucht wird?"
	return "Der Papierkorb ist nur ein versteckter Ordner je Laufwerk. Gelöscht wird er beim nächsten Löschen neu angelegt."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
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
	var bronze: bool = not kaputt
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Papierkorb funktioniert wieder"],
		[_behoben(), "Angebot vorher gerettet, Papierkorb neu angelegt"],
		[test_ok, "Funktionstest: Löschen ohne Meldung"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: verwaister Eintrag belegt, Stromausfall erfragt"],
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
	var s := "Fragen: wann die Meldung kommt, seit wann (Stromausfall beim Löschen), liegt noch etwas Wichtiges im Papierkorb (das Angebot). Nicht neu installieren, kein chkdsk /r. "
	s += "Papierkorb öffnen, Angebot_Lager.xlsx wiederherstellen. cmd: dir C:\\$Recycle.Bin /a und den Benutzerordner ansehen (Eintrag ohne $I-Datei). "
	s += "rd /s /q C:\\$Recycle.Bin, Testdatei löschen – ohne Meldung. Ticket, Meister informieren."
	return s
