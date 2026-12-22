class_name Fall73
extends FallAdmin
## Auftrag 7.3: „Server startet nach RAM-Aufrüstung nicht“ – interner Auftrag (Kapitel 7 Server): Ein Kollege
## hat den RS-220 gestern Abend von 64 auf 128 GB aufgerüstet und dabei zwei ungepufferte ECC-Module (UDIMM)
## aus einer Fehllieferung in A3 und B3 gesteckt. Der Server bleibt im POST stehen (Status-LED gelb).
## Methode: Fernwartung (BMC) am Werkstatt-PC lesen (Ereignisprotokoll: nicht unterstützter DIMM-Typ in A3/B3),
## Server ausschalten, auf den Teleskopschienen herausziehen, ESD-Armband, Deckel ab, Aufkleber lesen
## (PC4-…-E = UDIMM, -R = RDIMM), UDIMMs gegen die richtigen RDIMMs aus dem Ersatzteilkarton tauschen
## (gleiche Plätze, beide CPUs gleich), Deckel zu, einschieben, starten, in der Fernwartung 128 GB prüfen.
## Falle: BIOS zurücksetzen. Fehlerkatalog: srv-ram-udimm. Koordinaten: Server im Schrank (ServerHw).

const FRAGEN_73 := [
	{"id": "was", "frage": "Was genau ist passiert?",
		"antwort": "Jonas hat gestern Abend zwei neue 32-GB-Riegel eingebaut. Seitdem kommt der Server nicht mehr hoch, vorn blinkt es gelb.",
		"notiz": "Seit RAM-Aufrüstung (2 × 32 GB) startet der Server nicht, Status-LED gelb blinkend."},
	{"id": "woher", "frage": "Woher stammen die neuen Module?",
		"antwort": "Aus der Lieferung von gestern. Heute kam noch ein zweites Päckchen mit Speicher, das liegt oben auf dem Schrank.",
		"notiz": "Zwei Lieferungen: eingebaute Module und ein zweites Päckchen – Aufkleber vergleichen."},
	{"id": "dringend", "frage": "Wie dringend ist es?",
		"antwort": "Ziemlich – ohne fs01 haben die Werkbänke keine Images und Treiber. Aber vor Mittag braucht ihn keiner.",
		"notiz": "fs01 (Images, Treiber) fehlt, Wartungsfenster bis Mittag."},
	# Fangfrage
	{"id": "bios", "falle": true, "frage": "Ich setze einfach das BIOS auf Werkseinstellungen zurück, dann erkennt er die Riegel bestimmt, okay?",
		"antwort": "Und dann sind die RAID- und Boot-Einstellungen auch weg? Lieber nicht raten.",
		"notiz": "Falle: Ein Reset ändert nichts am Modultyp, kostet aber Einstellungen. Erst die Fernwartung lesen."},
]

const ZEILEN_73 := [
	{"id": "fa", "text": "Meldung: RS-220 startet nach RAM-Aufrüstung nicht, Status-LED gelb"},
	{"id": "befund", "text": "Befund: Ereignisprotokoll – nicht unterstützter DIMM-Typ in A3 und B3 (UDIMM statt RDIMM)"},
	{"id": "bios", "text": "BIOS auf Werkseinstellungen zurückgesetzt"},
	{"id": "esd", "text": "Server ausgeschaltet, auf Schienen herausgezogen, mit ESD-Armband gearbeitet"},
	{"id": "inst", "text": "UDIMMs aus A3/B3 entfernt, 2 × 32 GB RDIMM (PC4-3200AA-R) in A3 und B3 eingesetzt"},
	{"id": "test1", "text": "Test: POST ohne Fehler, Fernwartung zeigt 128 GB ohne Warnung, Server eingeschoben"},
	{"id": "kunde", "text": "Werkstattleitung informiert: UDIMMs als Fehllieferung zurück, nur RDIMM für den Server bestellen"},
]

var hw: ServerHw = null
var log_gelesen := false
var geprueft := false          ## Fernwartung nach dem Tausch: läuft, 128 GB, keine Warnung
var esd_ok := true             ## alle Modulgriffe mit ESD-Armband
var deckel_unter_strom := false
var hart_aus := false
var gegriffen := false


func _init() -> void:
	last_line = "Moin! Der Server kommt seit der Speicheraufrüstung nicht mehr hoch. Kannst du da mal ran?"


func auftrag_id() -> String:
	return "7.3"


func titel() -> String:
	return "Auftrag 7.3: „Server startet nach RAM-Aufrüstung nicht“"


func richtzeit() -> float:
	return 2400.0


func fragen() -> Array:
	return FRAGEN_73


func ticket_zeilen() -> Array:
	return ZEILEN_73


func ticket_nr() -> String:
	return "#20261222-73"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der Server startet nach der RAM-Aufrüstung nicht.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


## Werkstatt-PC auf Werkbank 2 (nicht gebraucht), Server mit UDIMMs in A3/B3, POST angehalten.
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
	if Game.net and Game.net.rack:
		hw = ServerHw.new()
		hw.baue(Game.net.rack)
		for s in ["A1", "A2", "B1", "B2"]:
			hw.bestueckung[s] = "rdimm16"
		hw.bestueckung["A3"] = "udimm32"
		hw.bestueckung["B3"] = "udimm32"
		hw.vorrat = ["rdimm32", "rdimm32"]
		hw.zustand = "halt"
		hw._aktualisieren()


func _exit_tree() -> void:
	super()
	if is_instance_valid(hw):
		hw.queue_free()


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir. Fernwartung am Werkstatt-PC, der Server steckt im Schrank links. Das zweite Päckchen liegt oben drauf."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Fernwartung am Werkstatt-PC (Stehpult), Server im Schrank links." % ticket_nr())


func _behoben() -> bool:
	return hw != null and hw.zustand == "an" and hw.post_fehler().is_empty() and hw.gb() >= 128


func _sauber() -> bool:
	return _behoben() and hw.warnungen().is_empty() and not hw.ausgezogen and not hw.deckel_offen


func server_zustand(z: String) -> void:
	if z != "an":
		geprueft = false


func server_deckel(offen: bool, erlaubt: bool) -> void:
	if offen and not erlaubt and not deckel_unter_strom:
		deckel_unter_strom = true
		malus.append([-10, "Deckel bei laufendem Server geöffnet (Gehäuseschalter, Standby-Strom)."])


func server_dimm(_s: String, _alt: String, _neu: String) -> void:
	gegriffen = true
	geprueft = false
	if not EsdArmband.angelegt and esd_ok:
		esd_ok = false
		malus.append([-10, "Speichermodul ohne ESD-Armband angefasst."])


## Fernwartung (BMC) am Werkstatt-PC.
func werkstatt_pc_optionen() -> Array:
	return [["Fernwartung RS-220 (BMC, https://10.99.0.5): Status, Speicher, Ereignisse", bmc]]


func bmc() -> void:
	add_time(30)
	var t := "Fernwartung RS-220 · Systemstatus: %s\n\n" % _bmc_status()
	t += "Arbeitsspeicher (%d GB erkannt):\n" % (hw.gb() if hw.zustand == "an" else 0)
	for s in ServerHw.SLOTS:
		var m: String = hw.bestueckung[s]
		if m == "":
			t += "  %s  leer\n" % s
		elif hw.zustand == "an":
			t += "  %s  %d GB DDR4-3200 %s  OK\n" % [s, ServerHw.MODULE[m]["gb"], ServerHw.MODULE[m]["typ"]]
		else:
			t += "  %s  belegt (Status erst nach POST)\n" % s
	for w in (hw.warnungen() if hw.zustand == "an" else []):
		t += "  Warnung: %s\n" % w
	t += "\nEreignisprotokoll:\n21.12. 18:40  Gehäuse geöffnet (Intrusion)\n21.12. 18:52  Gehäuse geschlossen\n21.12. 18:53  Einschalten\n"
	t += "21.12. 18:54  UEFI0107: Nicht unterstützter DIMM-Typ in Steckplatz A3, B3 (UDIMM erkannt, unterstützt: DDR4 RDIMM ECC). System angehalten.\n"
	if hw.zustand == "an":
		t += "heute       POST abgeschlossen, %d GB Arbeitsspeicher" % hw.gb()
		if _behoben() and hw.warnungen().is_empty():
			geprueft = true
			log_event("Fernwartung: Server läuft, %d GB ohne Warnung" % hw.gb())
	if not log_gelesen:
		log_gelesen = true
		log_event("Fernwartung: UEFI0107 nicht unterstützter DIMM-Typ in A3, B3 gelesen")
	var opts: Array = []
	match hw.zustand:
		"aus":
			opts.append(["Einschalten", func(): _bmc_aktion("ein")])
		"an":
			opts.append(["Ordnungsgemäß herunterfahren", func(): _bmc_aktion("runter")])
		_:
			opts.append(["Ausschalten (hart)", func(): _bmc_aktion("aus")])
	opts.append(["Aktualisieren", bmc])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC · Fernwartung RS-220", t, opts, "", "BMC")


func _bmc_status() -> String:
	match hw.zustand:
		"aus":
			return "Aus (Standby)"
		"post":
			return "Startet (POST, Speichertraining)"
		"halt":
			return "KRITISCH – POST angehalten"
	return "Läuft" + (" – Warnung" if not hw.warnungen().is_empty() else " – in Ordnung")


func _bmc_aktion(a: String) -> void:
	match a:
		"ein":
			hw.einschalten()
		"runter":
			hw.herunterfahren()
		"aus":
			hw.ausschalten()
	add_time(10)
	bmc()


func _ursache_bekannt() -> bool:
	return log_gelesen


func informieren_text() -> String:
	return "Meister Schröder informieren (Fehllieferung UDIMM zurück)"


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "UDIMM statt RDIMM – sah ja gleich aus. Gut, die gehen zurück, und Jonas zeige ich den Aufkleber. Danke!"
	log_event("Werkstattleitung informiert (UDIMM zurück, nur RDIMM bestellen)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return super()
	if not log_gelesen:
		return "Fernwartung am Werkstatt-PC (Stehpult) öffnen: Warum hält der Server an?"
	if hw.post_fehler().size() > 0:
		if hw.zustand != "aus" and not hw.deckel_offen:
			return "Server ausschalten (Fernwartung oder [R] an der Front)."
		if not hw.ausgezogen:
			return "Server auf den Teleskopschienen herausziehen ([E] an der Front)."
		if not EsdArmband.angelegt:
			return "ESD-Armband oben auf dem Schrank anlegen."
		if not hw.deckel_offen:
			return "Gehäusedeckel abnehmen."
		return "Module in A3 und B3: Aufkleber lesen [F], UDIMMs entnehmen, RDIMMs aus dem Karton einsetzen."
	if hw.gb() < 128:
		return "Die 32-GB-RDIMMs aus dem Karton in A3 und B3 einsetzen."
	if hw.deckel_offen or hw.ausgezogen:
		return "Deckel aufsetzen, Server einschieben."
	if hw.zustand != "an":
		return "Server einschalten und den POST abwarten ([Z] Zeitraffer)."
	if not geprueft:
		return "Fernwartung: 128 GB ohne Warnung prüfen."
	return "Dokumentieren [N], Meister Schröder Rückmeldung geben."


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not log_gelesen:
		return "Der Server sagt in der Fernwartung (BMC) genau, warum er anhält – Werkstatt-PC am Stehpult."
	if hw.post_fehler().size() > 0:
		return "UEFI0107: falscher Modultyp. Auf dem Aufkleber steht nach PC4-3200AA ein Buchstabe: R = RDIMM (richtig), E = UDIMM. Server aus, herausziehen, ESD-Armband, Deckel ab, tauschen."
	if not hw.warnungen().is_empty():
		return "Bestückungsregel: je CPU erst A1/A2 bzw. B1/B2, dann A3/B3 – beide CPUs gleich viel Speicher."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return log_gelesen
		"esd":
			return gegriffen and esd_ok and not deckel_unter_strom
		"inst":
			return _behoben() and hw.bestueckung["A3"] == "rdimm32" and hw.bestueckung["B3"] == "rdimm32"
		"test1":
			return geprueft and _sauber()
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _sauber() and geprueft and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var sicher: bool = esd_ok and not deckel_unter_strom
	var gold: bool = silver and log_gelesen and doc.get("befund", false) and sicher and doc.get("esd", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Server läuft mit 128 GB (nur RDIMM)"],
		[_behoben() and hw.warnungen().is_empty(), "Bestückung nach Regel (A3/B3, beide CPUs gleich)"],
		[_behoben() and not hw.ausgezogen and not hw.deckel_offen, "Deckel zu, Server eingeschoben"],
		[geprueft, "Fernwartung nach dem Tausch geprüft"],
		[doc_core, "Ticket: Meldung und Tausch dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[log_gelesen and doc.get("befund", false), "Sonderleistung: Ursache aus dem Ereignisprotokoll belegt"],
		[sicher and doc.get("esd", false), "Ausgeschaltet geöffnet, mit ESD-Armband gearbeitet"],
		[informed, "Werkstattleitung informiert"],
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
	var s := "Fragen: was passiert ist (Aufrüstung), woher die Module stammen (zwei Lieferungen), Wartungsfenster. Kein BIOS-Reset auf Verdacht. "
	s += "Werkstatt-PC > Fernwartung: UEFI0107 nicht unterstützter DIMM-Typ in A3, B3. Server ausschalten, auf den Schienen herausziehen, ESD-Armband, Deckel ab. "
	s += "Aufkleber: PC4-3200AA-E = UDIMM (ECC, ungepuffert), PC4-3200AA-R = RDIMM. UDIMMs aus A3/B3, RDIMMs aus dem Karton in A3/B3. "
	s += "Deckel zu, einschieben, einschalten, POST abwarten, Fernwartung: 128 GB ohne Warnung. Ticket, Rückmeldung: UDIMMs als Fehllieferung zurück."
	return s
