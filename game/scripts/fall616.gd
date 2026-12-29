class_name Fall616
extends FallAdmin
## Auftrag 6.16: „Drucker will Papier, das wir nicht haben“ – Nach der Neuinstallation des Druckertreibers am Werkstatt-PC
## (Werkbank 2) steht das Standard-Papierformat auf Letter (Vorgabe des US-Treiberpakets). Der Werkstatt-Laser hält jeden
## Auftrag an und zeigt „Papier einlegen: Letter, Fach 1“, im Fach liegt A4. Methode: Anzeige am Drucker im Gespräch
## ansehen, cmd `powershell Get-Printer` und `Get-PrintConfiguration -PrinterName "Werkstatt-Laser"` (PaperSize Letter),
## `Set-PrintConfiguration -PrinterName "Werkstatt-Laser" -PaperSize A4`, erneut lesen, Rechnung drucken lassen.
## Bronze: am Drucker „Papierformat ignorieren“ (druckt Letter auf A4, unterer Rand abgeschnitten, Fangfrage im Text) oder
## Auftrag mit OK von Hand fortsetzen. Fehlerbild: drucker-papierformat. Koordinaten: Werkstatt-PC auf Werkbank 2.

const DRUCKER := "werkstatt-laser"

const FRAGEN_616 := [
	{"id": "was", "frage": "Was zeigt der Drucker an?",
		"antwort": "„Papier einlegen: Letter, Fach 1“. Ich hab doch Papier drin – ganz normales A4!",
		"notiz": "Drucker verlangt Letter, im Fach liegt A4."},
	{"id": "seit", "frage": "Seit wann, und wurde etwas geändert?",
		"antwort": "Seit heute früh. Jonas hat gestern den Druckertreiber neu installiert, weil das Duplex nicht ging.",
		"notiz": "Treiber neu installiert – Standardeinstellungen des Treibers prüfen."},
	{"id": "andere", "frage": "Drucken die anderen PCs normal?",
		"antwort": "Ja, vom Tresen geht alles. Nur hier von Werkbank 2.",
		"notiz": "Nur ein PC betroffen – Einstellung am PC, nicht am Drucker."},
	# Fangfrage
	{"id": "ignorieren", "falle": true, "frage": "Ich stelle am Drucker einfach „Papierformat ignorieren“ ein.",
		"antwort": "Und dann? Bei den Rechnungen fehlt dann unten die Bankverbindung, das hatten wir schon mal.",
		"notiz": "Falle: Letter ist kürzer und breiter – Ränder stimmen nicht."},
]

const ZEILEN_616 := [
	{"id": "fa", "text": "Auftrag: Drucker verlangt Letter-Papier bei Druck von Werkbank 2"},
	{"id": "befund", "text": "Befund: Get-PrintConfiguration PaperSize Letter (Vorgabe nach Treiber-Neuinstallation)"},
	{"id": "ignor", "text": "Am Drucker „Papierformat ignorieren“ eingeschaltet"},
	{"id": "inst", "text": "Set-PrintConfiguration -PaperSize A4 für Werkstatt-Laser"},
	{"id": "test1", "text": "Test: Rechnung auf A4 gedruckt, Fußzeile mit Bankverbindung vollständig"},
	{"id": "kunde", "text": "Meister informiert: nach Treiberinstallation Druckeinstellungen prüfen"},
]

var format := "Letter"
var ignorieren := false
var befund_anzeige := false
var befund_cfg := false
var druck_ok := false


func _init() -> void:
	last_line = "Der Drucker will auf einmal anderes Papier! Ich kann keine Rechnung mehr drucken. Schau mal bitte."


func auftrag_id() -> String:
	return "6.16"


func titel() -> String:
	return "Auftrag 6.16: „Drucker will Papier, das wir nicht haben“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_616


func ticket_zeilen() -> Array:
	return ZEILEN_616


func ticket_nr() -> String:
	return "#20261224-616"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder druckt die Rechnungen an Werkbank 2.", "farbe": Color(0.25, 0.35, 0.3)}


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



func _druckt() -> bool:
	return format == "A4" or ignorieren


## Get-Printer, Get-/Set-PrintConfiguration über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower()
	var cmdlet := str(args[0]).to_lower()
	match cmdlet:
		"get-printer":
			Game.add_time(5, "netz")
			return "\nName                     ComputerName  Type   DriverName                  PortName        Shared\n----                     ------------  ----   ----------                  --------        ------\nWerkstatt-Laser                        Local  Kronwerk LX-400 PCL6        IP_10.20.0.20   False\nFenster PDF-Drucker                    Local  Fenster PDF Print           PORTPROMPT:     False"
		"get-printconfiguration":
			if not DRUCKER in al:
				return "Get-PrintConfiguration : Der Drucker wurde nicht gefunden. (-PrinterName \"Werkstatt-Laser\")"
			Game.add_time(5, "netz")
			if format == "Letter" and not befund_cfg:
				befund_cfg = true
				log_event("Get-PrintConfiguration: PaperSize Letter")
			return "\nPrinterName     ComputerName  Collate  Color  DuplexingMode    PaperSize\n-----------     ------------  -------  -----  -------------    ---------\nWerkstatt-Laser               True     False  TwoSidedLongEdge %s" % format
		"set-printconfiguration":
			if not DRUCKER in al:
				return "Set-PrintConfiguration : Der Drucker wurde nicht gefunden. (-PrinterName \"Werkstatt-Laser\")"
			if not "-papersize" in al:
				return ""
			Game.add_time(8, "netz")
			var i := args.map(func(x): return str(x).to_lower()).find("-papersize")
			var wert: String = str(args[i + 1]) if i >= 0 and i + 1 < args.size() else ""
			match wert.to_lower():
				"a4":
					format = "A4"
				"letter":
					format = "Letter"
				_:
					return "Set-PrintConfiguration : Der Wert „%s“ ist für PaperSize ungültig. Gültig: A4, A5, Letter, Legal …" % wert
			log_event("Set-PrintConfiguration: PaperSize %s" % format)
			return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Anzeige am Drucker ansehen", anzeige])
	if not ignorieren:
		opts.append(["Am Drucker „Papierformat ignorieren“ einschalten", _ignorieren])
	opts.append(["Meister eine Rechnung drucken lassen", testdruck])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func anzeige() -> void:
	Game.add_time(30, "sicht")
	if format == "Letter" and not ignorieren:
		last_line = "Am Drucker: „Papier einlegen: Letter (216 × 279 mm), Fach 1 – Auftrag von WB2-PC angehalten“. Im Fach: A4 (210 × 297 mm)."
		if not befund_anzeige:
			befund_anzeige = true
			log_event("Druckeranzeige: Papier einlegen Letter, Fach 1")
	else:
		last_line = "Am Drucker: „Bereit“. Fach 1: A4."
	talk_customer()


func _ignorieren() -> void:
	Game.add_time(60, "netz")
	ignorieren = true
	log_event("Drucker: Papierformat ignorieren eingeschaltet (Notlösung)")
	last_line = "Im Menü des Druckers eingestellt: „Papierformat ignorieren: Ein“."
	talk_customer()


func testdruck() -> void:
	Game.add_time(60, "fragen")
	if format == "A4":
		last_line = "Da kommt die Rechnung – sauber auf A4, unten steht die Bankverbindung. Perfekt."
		if not druck_ok:
			druck_ok = true
			log_event("Rechnung auf A4 gedruckt")
	elif ignorieren:
		last_line = "Jetzt druckt er – aber unten ist die Bankverbindung abgeschnitten, und rechts ist ein breiter Rand."
	else:
		last_line = "Wieder nichts. Der Drucker piept und will Letter."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Papierformat nach Treiberinstallation)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ah, der Treiber bringt seine US-Vorgaben mit. Jonas soll künftig nach der Installation die Druckeinstellungen prüfen."
	log_event("Meister informiert (Papierformat)")
	talk_customer()


func _behoben() -> bool:
	return format == "A4" and not ignorieren


func _ursache_bekannt() -> bool:
	return befund_anzeige and befund_cfg


func admin_ziel() -> String:
	if not befund_anzeige:
		return "Am Tresen beim Meister: Anzeige am Drucker ansehen."
	if not befund_cfg:
		return "cmd: powershell Get-PrintConfiguration -PrinterName \"Werkstatt-Laser\""
	if not _behoben():
		return "cmd: powershell Set-PrintConfiguration -PrinterName \"Werkstatt-Laser\" -PaperSize A4"
	if not druck_ok:
		return "Meister eine Rechnung drucken lassen."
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
		return "Nur dieser PC ist betroffen: Das Papierformat kommt mit dem Auftrag vom Treiber am PC, nicht vom Drucker."
	return "Eine Rechnung drucken lassen und die Fußzeile prüfen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"ignor":
			return ignorieren
		"inst":
			return format == "A4"
		"test1":
			return druck_ok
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
	var bronze: bool = _druckt()
	var silver: bool = _behoben() and druck_ok and not ignorieren and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Rechnungen kommen wieder aus dem Drucker"],
		[_behoben(), "Standard-Papierformat des Druckers am PC auf A4"],
		[druck_ok, "Funktionstest: Rechnung auf A4 gedruckt, Ränder vollständig"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Anzeige am Drucker und Druckkonfiguration belegt"],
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
	var s := "Fragen: was zeigt der Drucker, seit wann (Treiber neu installiert), drucken andere PCs. Nicht „Papierformat ignorieren“. "
	s += "Anzeige am Drucker: Papier einlegen Letter. Werkstatt-PC, cmd: powershell Get-PrintConfiguration -PrinterName \"Werkstatt-Laser\" – PaperSize Letter. "
	s += "Set-PrintConfiguration -PrinterName \"Werkstatt-Laser\" -PaperSize A4, erneut lesen. Rechnung drucken lassen: A4, Fußzeile vollständig. Ticket, Meister informieren."
	return s
