class_name Fall640
extends FallAdmin
## Auftrag 6.40: „USB-Stick vom Kunden taucht nur an diesem PC nicht auf“ – Der Stick bekommt am Werkstatt-PC den
## Laufwerkbuchstaben G:, den er sich bei der ersten Verbindung gemerkt hat. G: ist aber das Netzlaufwerk
## \\fs01\gemeinsam des Benutzers – der Explorer zeigt nur das Netzlaufwerk, der Stick ist unsichtbar. Methode:
## `net use` (G: belegt), `powershell Get-Volume` / `Get-Partition -DiskNumber 1` (Stick mit G:), `Set-Partition
## -DiskNumber 1 -PartitionNumber 1 -NewDriveLetter U`, `dir U:`; Test im Gespräch (Explorer). Notlösung: Netzlaufwerk
## G: trennen (Bronze, Team-Ablage fehlt). Falle: Stick formatieren (Kundendaten weg, −15). Fehlerbild:
## per-laufwerkbuchstabe-belegt.
const FRAGEN_640 := [
	{"id": "was", "frage": "Was passiert beim Einstecken?",
		"antwort": "Es macht „Ding“, aber im Explorer ist kein neues Laufwerk. Am Tresen-PC geht der Stick.",
		"notiz": "Erkannt (Ton), aber kein Laufwerk sichtbar."},
	{"id": "daten", "frage": "Sind wichtige Daten auf dem Stick?",
		"antwort": "Ja, die Fotos und Rechnungen vom Kunden Albers. Die brauchen wir für die Garantie.",
		"notiz": "Kundendaten, nicht löschen."},
	{"id": "laufwerke", "frage": "Welche Netzlaufwerke hast du an diesem PC?",
		"antwort": "S: für Scans und G: für unsere gemeinsame Ablage. G: brauchen wir alle.",
		"notiz": "S: und G: verbunden, G: wird gebraucht."},
	# Fangfrage
	{"id": "kaputt", "falle": true, "frage": "Der USB-Anschluss ist wohl defekt, ich tausche die Front-USB-Platine.",
		"antwort": "Meine Maus steckt da auch und geht.",
		"notiz": "Falle: Anschluss funktioniert."},
]

const ZEILEN_640 := [
	{"id": "fa", "text": "Auftrag: Kunden-USB-Stick am Werkstatt-PC nicht sichtbar"},
	{"id": "befund", "text": "Befund: Stick bekommt G:, G: ist als Netzlaufwerk verbunden"},
	{"id": "kaputt", "text": "Front-USB getauscht"},
	{"id": "inst", "text": "Laufwerkbuchstabe des Sticks auf U: geändert, Netzlaufwerk G: bleibt"},
	{"id": "test1", "text": "Test: Stick erscheint als U:, Daten lesbar, G: weiter verbunden"},
	{"id": "kunde", "text": "Meister informiert: Stick behält künftig U:"},
]

var stick_buchstabe := "G"
var g_netz := true
var formatiert := false
var befund_net := false
var befund_vol := false
var test_ok := false


func _init() -> void:
	last_line = "Der Stick von Herrn Albers taucht an meinem PC einfach nicht auf. Am Tresen geht er. Kannst du nachsehen?"


func auftrag_id() -> String:
	return "6.40"


func titel() -> String:
	return "Auftrag 6.40: „USB-Stick vom Kunden taucht nur an diesem PC nicht auf“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_640


func ticket_zeilen() -> Array:
	return ZEILEN_640


func ticket_nr() -> String:
	return "#20261225-640"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder will Kundendaten vom USB-Stick lesen.", "farbe": Color(0.25, 0.35, 0.3)}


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


## Sieht der Explorer den Stick?
func stick_sichtbar() -> bool:
	return not (stick_buchstabe == "G" and g_netz)


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	if p == "net" and args.size() >= 1 and str(args[0]).to_lower() == "use":
		Game.add_time(5, "netz")
		if "g:" in al and "/delete" in al:
			if g_netz:
				g_netz = false
				test_ok = false
				log_event("net use G: /delete (Notlösung)")
			return "G: wurde erfolgreich gelöscht."
		befund_net = true
		log_event("net use: G: belegt")
		var t := "Neue Verbindungen werden gespeichert.\n\nStatus       Lokal     Remote                    Netzwerk\n-------------------------------------------------------------------------------\nOK           S:        \\\\fs01\\scans              Microsoft Windows Network\n"
		if g_netz:
			t += "OK           G:        \\\\fs01\\gemeinsam          Microsoft Windows Network\n"
		return t + "Der Befehl wurde erfolgreich ausgeführt."
	if p == "dir" and args.size() >= 1:
		var lw := str(args[0]).to_lower()
		if lw.begins_with("g:") and g_netz:
			Game.add_time(5, "sicht")
			return " Volume in Laufwerk G: ist gemeinsam (\\\\fs01)\n\n Verzeichnis von G:\\\n\n<DIR>          Auftraege\n<DIR>          Vorlagen\n<DIR>          Lieferanten"
		if lw.begins_with(stick_buchstabe.to_lower() + ":"):
			Game.add_time(5, "sicht")
			if formatiert:
				return " Volume in Laufwerk %s: hat keine Bezeichnung.\n\nDatei nicht gefunden" % stick_buchstabe
			return " Volume in Laufwerk %s: ist ALBERS\n\n Verzeichnis von %s:\\\n\n<DIR>          Fotos_Schaden\n          412.880 Rechnung_2026-117.pdf\n           98.211 Garantieschein.pdf" % [stick_buchstabe, stick_buchstabe]
	if p != "powershell" or args.is_empty():
		return null
	var cmdlet := str(args[0]).to_lower()
	match cmdlet:
		"get-volume":
			Game.add_time(8, "sicht")
			befund_vol = true
			log_event("Get-Volume: Stick auf %s" % stick_buchstabe)
			return "\nDriveLetter FriendlyName FileSystemType DriveType HealthStatus SizeRemaining     Size\n----------- ------------ -------------- --------- ------------ -------------     ----\nC                        NTFS           Fixed     Healthy          312.4 GB 475.7 GB\n%s           ALBERS       FAT32          Removable Healthy           27.9 GB  28.8 GB" % stick_buchstabe
		"get-partition", "get-disk":
			Game.add_time(8, "sicht")
			befund_vol = true
			return "\n   DiskPath: \\\\?\\usbstor#disk&ven_kronwerk&prod_flash...\n\nPartitionNumber  DriveLetter Offset   Size Type\n---------------  ----------- ------   ---- ----\n1                %s           1048576  28.8 GB IFS" % stick_buchstabe
		"set-partition":
			Game.add_time(10, "sicht")
			var m := RegEx.create_from_string("-newdriveletter\\s+([a-z])").search(al)
			if m == null:
				return "Set-Partition : -NewDriveLetter fehlt."
			if not ("-disknumber 1" in al or "-driveletter %s" % stick_buchstabe.to_lower() in al):
				return "Set-Partition : Die Partition wurde nicht gefunden. (-DiskNumber 1 -PartitionNumber 1 oder -DriveLetter angeben)"
			var neu := m.get_string(1).to_upper()
			if neu in ["C", "S"] or (neu == "G" and g_netz):
				return "Set-Partition : Der Laufwerkbuchstabe ist bereits belegt."
			stick_buchstabe = neu
			test_ok = false
			log_event("Stick auf %s: umgestellt" % neu)
			return ""
		"format-volume":
			if not formatiert:
				formatiert = true
				malus.append([-15, "Stick formatiert – die Fotos und Rechnungen des Kunden sind weg."])
				log_event("Format-Volume (Falle)")
			return "\nDriveLetter FriendlyName FileSystemType\n%s                        FAT32" % stick_buchstabe
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Stick ab- und wieder anstecken, Explorer „Dieser PC“ ansehen", explorer_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func explorer_test() -> void:
	Game.add_time(45, "sicht")
	var t := ""
	if not stick_sichtbar():
		t = "Dieser PC: C:, S: (fs01 scans), G: (fs01 gemeinsam). Kein Stick."
	elif formatiert:
		t = "Der Stick ist da – aber leer!"
	else:
		t = "Dieser PC: ALBERS (%s:) mit Fotos und Rechnungen." % stick_buchstabe
		if not g_netz:
			t += " Aber G: mit unserer Ablage ist weg!"
	last_line = t
	if _behoben() and not test_ok:
		test_ok = true
		log_event("Explorer: Stick und G: sichtbar")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Stick hat jetzt U:)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der Stick hat sich G: gemerkt? Kurios. Gut, dass G: bleiben konnte."
	log_event("Meister informiert (Laufwerkbuchstabe)")
	talk_customer()


func _behoben() -> bool:
	return stick_sichtbar() and g_netz and not formatiert


func _ursache_bekannt() -> bool:
	return befund_net and befund_vol


func admin_ziel() -> String:
	if not befund_net:
		return "cmd: net use"
	if not befund_vol:
		return "powershell Get-Volume"
	if not stick_sichtbar():
		return "powershell Set-Partition -DiskNumber 1 -PartitionNumber 1 -NewDriveLetter U"
	if not test_ok:
		return "Gespräch: Stick neu anstecken, Explorer"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_vol:
		return "Der Stick wird erkannt, aber nicht angezeigt. Welche Buchstaben sind schon belegt – und welchen hat der Stick?"
	return "Stick und Netzlaufwerk wollen beide G:. Dem Stick einen freien Buchstaben geben, G: bleibt."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"kaputt":
			return false
		"inst":
			return _behoben() and stick_buchstabe != "G"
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
	var bronze: bool = stick_sichtbar()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("daten") and asked.has("laufwerke") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Stick im Explorer sichtbar"],
		[_behoben(), "Freier Buchstabe für den Stick, G: bleibt"],
		[test_ok, "Funktionstest: Explorer"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Belegung und Volumes belegt"],
		[asked.has("daten") and asked.has("laufwerke"), "Daten und Netzlaufwerke erfragt"],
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
	var s := "Fragen: was (Ton, kein Laufwerk), Daten (wichtig), Laufwerke (S:, G: gebraucht). USB ist nicht defekt. "
	s += "cmd: net use (G: = \\\\fs01\\gemeinsam), powershell Get-Volume (ALBERS auf G:), "
	s += "Set-Partition -DiskNumber 1 -PartitionNumber 1 -NewDriveLetter U, dir U:. G: nicht trennen, Stick nicht formatieren. "
	s += "Explorer prüfen, Ticket, Meister informieren."
	return s
