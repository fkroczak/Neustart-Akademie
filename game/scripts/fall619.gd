class_name Fall619
extends FallAdmin
## Auftrag 6.19: „Drucker druckt nur noch einseitig“ – Seit der Treiber-Neuinstallation am Werkstatt-PC (Werkbank 2)
## druckt der Werkstatt-Laser Rechnungen mit AGB nur noch einseitig; „Beidseitig drucken“ ist im Druckdialog
## ausgegraut. Der Drucker hat eine eingebaute Duplexeinheit (Konfigurationsseite am Bedienfeld), der neue Treiber kennt
## sie nicht (Geräteeinstellung Config:DuplexUnit = NotInstalled). Methode: `powershell Get-PrintConfiguration
## -PrinterName "Werkstatt-Laser"` (DuplexingMode OneSided), `Get-PrinterProperty … ` (DuplexUnit NotInstalled),
## `Set-PrinterProperty -PrinterName "Werkstatt-Laser" -PropertyName "Config:DuplexUnit" -Value "Installed"`,
## `Set-PrintConfiguration … -DuplexingMode TwoSidedLongEdge`, Testdruck im Gespräch. TwoSidedShortEdge = Rückseite
## steht Kopf (Bronze). Fangfrage: Duplexeinheit nachkaufen. Fehlerbild: peri-duplex. Koordinaten: Werkbank 2.

const DRUCKER := "werkstatt-laser"

const FRAGEN_619 := [
	{"id": "was", "frage": "Was genau ist beim Drucken anders?",
		"antwort": "Die Rechnungen mit den AGB auf der Rückseite kommen jetzt auf zwei Blättern. „Beidseitig“ kann ich nicht mehr anklicken.",
		"notiz": "Beidseitig im Druckdialog ausgegraut, Rechnung auf zwei Blättern."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit Jonas letzte Woche den Druckertreiber neu installiert hat. Wegen dem Papierformat damals.",
		"notiz": "Seit Treiber-Neuinstallation letzte Woche."},
	{"id": "konfig", "frage": "Können Sie am Drucker die Konfigurationsseite drucken?",
		"antwort": "Hier: „Duplexeinheit: eingebaut, OK“. Der Drucker kann es also.",
		"notiz": "Konfigurationsseite: Duplexeinheit eingebaut – Hardware in Ordnung, Treiber kennt sie nicht."},
	# Fangfrage
	{"id": "kaufen", "falle": true, "frage": "Dann bestellen wir eine Duplexeinheit nach.",
		"antwort": "Wofür? Letzte Woche ging es doch noch, und laut der Seite ist eine drin.",
		"notiz": "Falle: Hardware bestellen, obwohl nur der Treiber falsch eingestellt ist."},
]

const ZEILEN_619 := [
	{"id": "fa", "text": "Auftrag: Werkstatt-Laser druckt vom Werkstatt-PC nur einseitig"},
	{"id": "befund", "text": "Befund: Duplexeinheit laut Konfigurationsseite eingebaut, im Treiber Config:DuplexUnit = NotInstalled"},
	{"id": "kaufen", "text": "Duplexeinheit nachbestellt"},
	{"id": "inst", "text": "Treiber: DuplexUnit Installed, Standard TwoSidedLongEdge (lange Kante)"},
	{"id": "test1", "text": "Test: Rechnung mit AGB beidseitig auf einem Blatt, Rückseite richtig herum"},
	{"id": "kunde", "text": "Meister informiert: nach Treiber-Neuinstallation installierte Optionen prüfen"},
]

var einheit := "NotInstalled"
var modus := "OneSided"
var befund_cfg := false
var befund_prop := false
var test_ok := false


func _init() -> void:
	last_line = "Der Laser druckt vom Werkstatt-PC nur noch einseitig. Mein Papierverbrauch! Werkbank 2, guck mal."


func auftrag_id() -> String:
	return "6.19"


func titel() -> String:
	return "Auftrag 6.19: „Drucker druckt nur noch einseitig“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_619


func ticket_zeilen() -> Array:
	return ZEILEN_619


func ticket_nr() -> String:
	return "#20261224-619"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder druckt Rechnungen mit AGB auf der Rückseite.", "farbe": Color(0.25, 0.35, 0.3)}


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



func _wert(args: Array, name: String) -> String:
	var low: Array = args.map(func(x): return str(x).to_lower())
	var i := low.find(name)
	if i < 0 or i + 1 >= args.size():
		return ""
	return str(args[i + 1]).replace("\"", "")


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower()
	var cmdlet := str(args[0]).to_lower()
	match cmdlet:
		"get-printconfiguration":
			if not DRUCKER in al:
				return "Get-PrintConfiguration : Der Drucker wurde nicht gefunden. (-PrinterName \"Werkstatt-Laser\")"
			Game.add_time(5, "netz")
			if modus == "OneSided" and not befund_cfg:
				befund_cfg = true
				log_event("Get-PrintConfiguration: DuplexingMode OneSided")
			return "\nPrinterName     ComputerName  Collate  Color  DuplexingMode      PaperSize\n-----------     ------------  -------  -----  -------------      ---------\nWerkstatt-Laser               True     False  %-18s A4" % modus
		"get-printerproperty":
			if not DRUCKER in al:
				return "Get-PrinterProperty : Der Drucker wurde nicht gefunden. (-PrinterName \"Werkstatt-Laser\")"
			Game.add_time(5, "netz")
			if einheit == "NotInstalled" and not befund_prop:
				befund_prop = true
				log_event("Get-PrinterProperty: Config:DuplexUnit NotInstalled")
			return "\nComputerName PrinterName     PropertyName               Type   Value\n------------ -----------     ------------               ----   -----\n             Werkstatt-Laser Config:DuplexUnit          String %s\n             Werkstatt-Laser Config:InstallableTray2    String NotInstalled\n             Werkstatt-Laser Config:Memory              String 512MB" % einheit
		"set-printerproperty":
			if not DRUCKER in al:
				return "Set-PrinterProperty : Der Drucker wurde nicht gefunden. (-PrinterName \"Werkstatt-Laser\")"
			Game.add_time(8, "netz")
			if _wert(args, "-propertyname").to_lower() != "config:duplexunit":
				return "Set-PrinterProperty : Die Eigenschaft wurde nicht gefunden. (-PropertyName \"Config:DuplexUnit\")"
			var v := _wert(args, "-value").to_lower()
			if v == "installed":
				einheit = "Installed"
			elif v == "notinstalled":
				einheit = "NotInstalled"
				modus = "OneSided"
			else:
				return "Set-PrinterProperty : Ungültiger Wert. Gültig: Installed, NotInstalled"
			test_ok = false
			log_event("Set-PrinterProperty Config:DuplexUnit %s" % einheit)
			return ""
		"set-printconfiguration":
			if not DRUCKER in al:
				return "Set-PrintConfiguration : Der Drucker wurde nicht gefunden. (-PrinterName \"Werkstatt-Laser\")"
			if not "-duplexingmode" in al:
				return ""
			Game.add_time(8, "netz")
			var w := _wert(args, "-duplexingmode").to_lower()
			var neu: String = {"onesided": "OneSided", "twosidedlongedge": "TwoSidedLongEdge", "twosidedshortedge": "TwoSidedShortEdge"}.get(w, "")
			if neu == "":
				return "Set-PrintConfiguration : Ungültiger Wert für DuplexingMode. Gültig: OneSided, TwoSidedLongEdge, TwoSidedShortEdge"
			if neu != "OneSided" and einheit != "Installed":
				return "Set-PrintConfiguration : Die Einstellung wird vom Drucker nicht unterstützt. (Duplexeinheit nicht installiert)\n    + CategoryInfo : InvalidArgument"
			modus = neu
			test_ok = false
			log_event("Set-PrintConfiguration DuplexingMode %s" % modus)
			return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Meister eine Rechnung mit AGB drucken lassen", testdruck])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testdruck() -> void:
	Game.add_time(60, "sicht")
	match modus:
		"OneSided":
			last_line = "Wieder zwei Blätter. „Beidseitig“ ist ausgegraut." if einheit != "Installed" else "Zwei Blätter – „Beidseitig“ kann ich jetzt zwar anklicken, aber Standard ist noch einseitig."
		"TwoSidedShortEdge":
			last_line = "Ein Blatt, beidseitig – aber die AGB stehen auf dem Kopf, wenn ich umblättere."
		_:
			last_line = "Ein Blatt, vorne Rechnung, hinten AGB, richtig herum. So muss das!"
			if _behoben() and not test_ok:
				test_ok = true
				log_event("Testdruck: beidseitig, lange Kante")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Treiberoptionen nach Neuinstallation prüfen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der Treiber weiß also nicht von selbst, was im Drucker eingebaut ist. Gut zu wissen, das sag ich Jonas."
	log_event("Meister informiert (installierte Optionen im Treiber)")
	talk_customer()


func _behoben() -> bool:
	return einheit == "Installed" and modus == "TwoSidedLongEdge"


func _ursache_bekannt() -> bool:
	return befund_cfg and befund_prop and asked.has("konfig")


func admin_ziel() -> String:
	if not befund_cfg:
		return "cmd: powershell Get-PrintConfiguration -PrinterName \"Werkstatt-Laser\""
	if not befund_prop:
		return "powershell Get-PrinterProperty -PrinterName \"Werkstatt-Laser\""
	if einheit != "Installed":
		return "Set-PrinterProperty -PrinterName \"Werkstatt-Laser\" -PropertyName \"Config:DuplexUnit\" -Value \"Installed\""
	if modus != "TwoSidedLongEdge":
		return "Set-PrintConfiguration -PrinterName \"Werkstatt-Laser\" -DuplexingMode TwoSidedLongEdge"
	if not test_ok:
		return "Testdruck (Gespräch)."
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
	if not befund_prop:
		return "Ausgegraute Optionen im Druckdialog: Der Treiber glaubt, dass das Zubehör fehlt. Die installierbaren Optionen stehen in den Druckereigenschaften."
	return "Rechnung und AGB werden an der langen Kante gewendet (TwoSidedLongEdge)."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_prop and asked.has("konfig")
		"kaufen":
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
	var bronze: bool = einheit == "Installed" and modus != "OneSided"
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Drucker druckt wieder beidseitig"],
		[_behoben(), "Duplexeinheit im Treiber installiert, Standard lange Kante"],
		[test_ok, "Funktionstest: Rechnung mit AGB auf einem Blatt, richtig herum"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Konfigurationsseite und Treiberoption belegt"],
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
	var s := "Fragen: was ist anders, seit wann (Treiber neu), Konfigurationsseite (Duplexeinheit eingebaut). Nichts nachbestellen. "
	s += "Werkstatt-PC, cmd: powershell Get-PrintConfiguration -PrinterName \"Werkstatt-Laser\" – OneSided; Get-PrinterProperty – Config:DuplexUnit NotInstalled. "
	s += "Set-PrinterProperty … -PropertyName \"Config:DuplexUnit\" -Value \"Installed\"; Set-PrintConfiguration … -DuplexingMode TwoSidedLongEdge. Testdruck, Ticket, Meister informieren."
	return s
