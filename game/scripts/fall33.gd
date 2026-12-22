class_name Fall33
extends Fall13
## Auftrag 3.3: „Zufällige Bluescreens“ – ein Bekannter hat den Arbeitsspeicher im UEFI manuell übertaktet
## (DDR5-6800, 1,45 V statt Herstellerprofil XMP I, DDR5-6000). Der Speicher arbeitet nicht mehr fehlerfrei:
## Bluescreens in unregelmäßigen Abständen mit wechselnden Stoppcodes (MEMORY_MANAGEMENT 0x1A,
## IRQL_NOT_LESS_OR_EQUAL 0xA, PAGE_FAULT_IN_NONPAGED_AREA 0x50). Wechselnde Codes sprechen für Hardware,
## nicht für einen bestimmten Treiber; sfc findet nichts. MemTest86+ zeigt Fehler – mit jedem Riegel allein
## ebenso: Die Riegel sind in Ordnung, die Einstellung ist es nicht. Lösung: Speicherprofil zurück auf XMP I,
## danach ein voller Durchlauf ohne Fehler. Fehlerkatalog: os-ram-uebertaktet.
## Keine Koordinaten; das Gerät baut GamingPC, die Einstellung CmosBatterie.ram_oc.

const FRAGEN_33 := [
	{"id": "was", "frage": "Was passiert genau?",
		"antwort": "Mal nach zwanzig Minuten, mal nach zwei Stunden: blauer Bildschirm, dann Neustart. Und jedes Mal steht ein anderer Code drauf.",
		"notiz": "Wechselnde Stoppcodes sprechen eher für instabile Hardware (oft Arbeitsspeicher) als für einen einzelnen Treiber."},
	{"id": "codes", "frage": "Haben Sie die Stoppcodes notiert?",
		"antwort": "Ich habe Fotos: MEMORY_MANAGEMENT, einmal IRQL_NOT_LESS_OR_EQUAL und einmal PAGE_FAULT_IN_NONPAGED_AREA.",
		"notiz": "0x1A, 0xA und 0x50: Alle drei können von fehlerhaftem Arbeitsspeicher kommen. MemTest86+."},
	{"id": "seit", "frage": "Seit wann ist das so – wurde etwas verändert?",
		"antwort": "Seit ein Kumpel im BIOS was „getunt“ hat, damit Spiele flüssiger laufen. Vorher lief er ein Jahr ohne Probleme.",
		"notiz": "Änderung an Takt oder Spannung im UEFI: Einstellungen prüfen, bevor Teile getauscht werden."},
	{"id": "selbst", "frage": "Haben Sie schon selbst etwas versucht?",
		"antwort": "Virenscan, Treiber aktualisiert, und sfc /scannow aus einem Forum. Hat alles nichts gefunden.",
		"notiz": "Software ohne Befund: Die Ursache liegt wahrscheinlich in Hardware oder Firmware-Einstellungen."},
	# Fangfrage: Teiletausch ohne Befund
	{"id": "tausch", "falle": true, "frage": "Dann tauschen wir am besten gleich beide RAM-Riegel, oder?",
		"antwort": "Neue Riegel? Die sind doch erst ein Jahr alt ...",
		"notiz": "Falle: Erst die Ursache klären. Fehler mit jedem Riegel allein deuten auf die Einstellung, nicht auf die Riegel."},
]

const ZEILEN_33 := [
	{"id": "fa", "text": "Fehleraufnahme: unregelmäßige Bluescreens mit wechselnden Stoppcodes (MEMORY_MANAGEMENT, IRQL_NOT_LESS_OR_EQUAL, PAGE_FAULT_IN_NONPAGED_AREA)"},
	{"id": "sfc", "text": "Systemdateien geprüft (sfc /scannow): keine Integritätsverletzungen"},
	{"id": "ram", "text": "Beide RAM-Riegel defekt – ersetzt"},
	{"id": "mt1", "text": "MemTest86+ mit dem eingestellten Speichertakt: Fehler"},
	{"id": "befund", "text": "UEFI: Speicher manuell übertaktet (DDR5-6800, 1,45 V) statt Herstellerprofil XMP I (DDR5-6000)"},
	{"id": "neu", "text": "Fenster OS neu installiert"},
	{"id": "inst", "text": "Instandsetzung: Speicherprofil auf XMP I (DDR5-6000, Herstellerangabe) zurückgestellt, gespeichert (F10)"},
	{"id": "mt2", "text": "MemTest86+ nach der Änderung: voller Durchlauf, 0 Fehler (32 GB)"},
	{"id": "test1", "text": "Funktionstest: Neustart bis zum Desktop ohne Bluescreen, ordnungsgemäß heruntergefahren"},
	{"id": "kunde", "text": "Kunde informiert: Speicher nur mit dem Herstellerprofil betreiben, manuelle Übertaktung macht das System instabil"},
]

var laeufe: Array = []          ## Ergebnisse der MemTest86+-Läufe
var codes_gesehen := {}         ## Stoppcodes der beobachteten Bluescreens
var befund_uefi := false
var sfc_gelaufen := false


func _init() -> void:
	last_line = "Hi! Mein PC kriegt ständig Bluescreens – und jedes Mal steht was anderes drauf."


func auftrag_id() -> String:
	return "3.3"


func titel() -> String:
	return "Auftrag 3.3: „Zufällige Bluescreens“"


func richtzeit() -> float:
	return 3600.0


func fragen() -> Array:
	return FRAGEN_33


func ticket_zeilen() -> Array:
	return ZEILEN_33


func ticket_nr() -> String:
	return "#20261222-14"


func kunde() -> Dictionary:
	return {"name": "Herr Kaya", "kuerzel": "MK", "rolle": "Privatkunde · Gaming-PC",
		"info": "Herr Kaya, Privatkunde. Unregelmäßige Bluescreens mit wechselnden Stoppcodes, seit jemand im BIOS etwas „getunt“ hat.", "farbe": Color(0.5, 0.35, 0.2)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "kaya"
	pc.memtest_beendet.connect(func(erg: Dictionary): laeufe.append(erg))
	pc.absturz.connect(func(): codes_gesehen[(Game.pc as GamingPC).bsod_code] = true)
	pc.bios_geoeffnet.connect(_on_bios)
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	var g := pc as GamingPC
	g.bios_seite = "main"
	g.cmos.ram_oc = true
	g.cmos.gespeichert.connect(_on_gespeichert)


func _on_bios() -> void:
	if (Game.pc as GamingPC).cmos.ram_oc and not befund_uefi:
		befund_uefi = true
		log_event("UEFI-Befund: Speicher manuell übertaktet (DDR5-6800, 1,45 V)")


func _on_gespeichert() -> void:
	if cur != null:
		cur["nach_reparatur"] = _behoben()


## Hook aus der Eingabeaufforderung von Fenster OS.
func sfc_ausgefuehrt() -> void:
	sfc_gelaufen = true


func _behoben() -> bool:
	return not (Game.pc as GamingPC).cmos.ram_oc


func _mt1() -> bool:
	return laeufe.any(func(e): return e.get("oc", false) and e["fehler"] > 0)


func _mt2() -> bool:
	return laeufe.any(func(e): return "+" in e["bestueckung"] and not e.get("oc", false) and not e["defekt"] and e["passes"] >= 1 and e["fehler"] == 0)


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _behoben()


func _objective() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not _behoben():
		if laeufe.is_empty() and not befund_uefi:
			return "Arbeitsspeicher prüfen: Boot-Stick einstecken, beim Start [F12], MemTest86+. Und: Was wurde im UEFI „getunt“?"
		return "Prüfe im UEFI-Setup ([F2] beim Start) das Speicherprofil."
	if not _mt2():
		return "Nachweis: MemTest86+ mit beiden Riegeln, ein voller Durchlauf ohne Fehler."
	return "Starte das System, fahre es herunter, dokumentiere [N] und übergib das Gerät."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if pc.von_stick and pc.memtest:
		if pc.memtest.fehler > 0:
			return "Fehler gefunden. [Esc] beendet. Defekter Riegel – oder läuft der Speicher außerhalb seiner Spezifikation?"
		return "Warten (Zeitraffer [Z]). Ohne Fehler zählt erst ein vollständiger Durchlauf."
	if not _behoben():
		if not befund_uefi:
			if pc.boot_stick == null and laeufe.is_empty():
				return "Boot-Stick in einen freien USB-Port, starten, [F12] > MemTest86+. Oder beim Start [F2]: Was steht beim Speicherprofil?"
			return "Beim Start [F2]: Auf der Seite „Main“ steht das Speicherprofil."
		return "Manuell DDR5-6800 bei 1,45 V – die Riegel sind für DDR5-6000 (XMP I) spezifiziert. Zeile wählen, [Enter], [F10]."
	if not _mt2():
		if pc.boot_stick == null:
			return "Boot-Stick einstecken, beim Start [F12] > MemTest86+, einen vollen Durchlauf abwarten."
		return "Beim Start [F12] > USB-Stick > MemTest86+, einen vollen Durchlauf abwarten (Zeitraffer [Z])."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Also waren die Riegel gar nicht kaputt? Dann sage ich meinem Kumpel, er soll die Finger vom BIOS lassen. Danke!"
	log_event("Kunde über Ursache informiert")
	talk_customer()


func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var pc: GamingPC = Game.pc
	match id:
		"fa":
			return true
		"sfc":
			return sfc_gelaufen
		"mt1":
			return _mt1()
		"befund":
			return befund_uefi
		"inst":
			return _behoben() and pc.cmos.xmp
		"mt2":
			return _mt2()
		"test1":
			return good >= 1 and not pc.side_open
		"kunde":
			return informed
	return false


func _gute_zyklen() -> int:
	var good := 0
	for c in cycles:
		if c.get("nach_reparatur", false) and c["with_image"] and c["clean"]:
			good += 1
	return good


func evaluate() -> Dictionary:
	var pc: GamingPC = Game.pc
	var good := _gute_zyklen()
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben() and good >= 1
	var silver: bool = bronze and _mt2() and doc.get("mt2", false) and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and _mt1() and doc.get("mt1", false) and befund_uefi and doc.get("befund", false) and pc.cmos.xmp and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: Speicher wieder im Herstellerprofil, Start ohne Bluescreen"],
		[_mt2() and doc.get("mt2", false), "Nachweis: voller MemTest86+-Durchlauf ohne Fehler, dokumentiert"],
		[doc_core, "Ticket: Fehleraufnahme und Instandsetzung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[_mt1() and doc.get("mt1", false), "Sonderleistung: Fehler vorher mit MemTest86+ belegt"],
		[befund_uefi and doc.get("befund", false), "Sonderleistung: Ursache im UEFI belegt und dokumentiert"],
		[pc.cmos.xmp, "Speicherprofil XMP I erhalten (Herstellerangabe, volle Leistung)"],
		[informed, "Kunde über die Ursache informiert"],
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
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": good, "time": game_time}


func _idealer_weg() -> String:
	var s := "Fragen stellen: unregelmäßige Bluescreens mit wechselnden Stoppcodes, seit ein Bekannter im BIOS „getunt“ hat; Software-Prüfungen ohne Befund. Keine Teile auf Verdacht tauschen. "
	s += "Boot-Stick einstecken, [F12] > MemTest86+: Nach kurzer Zeit Fehler. Beim nächsten Start [F2]: Speicherprofil „Manuell DDR5-6800, 1,45 V“ – die Riegel sind für DDR5-6000 (XMP I) ausgelegt. "
	s += "Zeile wählen, [Enter] auf XMP I, [F10]. MemTest86+ erneut: ein voller Durchlauf ohne Fehler mit 32 GB. Stick ab, bis zum Desktop starten, herunterfahren. "
	s += "Ticket wahrheitsgemäß, Kunden informieren: Übertakten nur mit Stabilitätstest, im Zweifel das Herstellerprofil."
	return s
