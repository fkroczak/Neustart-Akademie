class_name Fall19
extends Fall13
## Auftrag 1.9: „Uhrzeit falsch, BIOS-Meldung beim Start“ – die CMOS-Batterie (CR2032) ist nach
## fünf Jahren leer. Der Kunde schaltet abends die Steckdosenleiste aus; ohne Standby-Strom vergisst
## das UEFI Uhrzeit und Einstellungen (Speicherprofil XMP). Beim Start: „CMOS Checksum Bad“,
## „Press F1 to Run SETUP“. Neu: Batterie mit dem Multimeter messen und tauschen, im UEFI-Setup
## (Seite „Main“) Uhr stellen, XMP wieder aktivieren, mit F10 speichern, Kaltstart-Test.
## Fehlerkatalog: bios-cmos-batterie. Sicheres Arbeiten wie Fall13.
## Keine Koordinaten; das Gerät baut GamingPC.

const FRAGEN_19 := [
	{"id": "was", "frage": "Was genau passiert beim Einschalten?",
		"antwort": "Da steht was auf Englisch, „CMOS“ irgendwas, und ich muss F1 drücken. Dann startet er, aber die Uhr steht auf 1. Januar 2024.",
		"notiz": "POST-Meldung CMOS-Prüfsumme/Datum nicht gesetzt: Der CMOS-Inhalt geht verloren. Typisch: leere CMOS-Batterie."},
	{"id": "strom", "frage": "Trennen Sie den PC nachts vom Strom?",
		"antwort": "Ja, ich schalte abends die Steckdosenleiste aus, wegen der Stromkosten.",
		"notiz": "Ohne Standby-Strom hält nur die Knopfzelle Uhr und Einstellungen. Ist sie leer, ist morgens alles weg."},
	{"id": "alter", "frage": "Wie alt ist der PC?",
		"antwort": "Gut fünf Jahre. Aufgemacht hat ihn noch nie jemand.",
		"notiz": "CR2032 halten ohne Standby-Strom einige Jahre. Nach fünf Jahren mit täglich ausgeschalteter Leiste ist sie erschöpft."},
	{"id": "einst", "frage": "Wurde im BIOS damals etwas eingestellt?",
		"antwort": "Der Händler hat den Arbeitsspeicher auf volle Geschwindigkeit gestellt – „XMP“ steht auf der Rechnung.",
		"notiz": "Nach dem Batterietausch sind die Werkseinstellungen aktiv: Speicherprofil wieder auf XMP stellen."},
	{"id": "flash", "falle": true, "frage": "Soll ich zur Sicherheit gleich ein BIOS-Update aufspielen?",
		"antwort": "Wenn das nötig ist … aber hilft das denn gegen die falsche Uhrzeit?",
		"notiz": "Falle: Ein BIOS-Update behebt keine leere Batterie und birgt eigenes Risiko. Erst Ursache prüfen."},
]

const ZEILEN_19 := [
	{"id": "fa", "text": "Fehleraufnahme: POST „CMOS Checksum Bad“, Datum auf 01.01.2024 (Kundenangabe: Steckdosenleiste nachts aus)"},
	{"id": "mess1", "text": "CMOS-Batterie gemessen: 2,1 V (CR2032, Nennspannung 3 V) – leer"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "tausch", "text": "CMOS-Batterie CR2032 erneuert"},
	{"id": "flash", "text": "BIOS-Update durchgeführt"},
	{"id": "board", "text": "Mainboard defekt – Austausch empfohlen"},
	{"id": "zeit", "text": "UEFI: Datum und Uhrzeit gestellt, mit F10 gespeichert"},
	{"id": "xmp", "text": "UEFI: Speicherprofil XMP I (DDR5-6000) wieder aktiviert (laut Rechnung)"},
	{"id": "kalt", "text": "Kaltstart-Test: Netzstecker gezogen, wieder gestartet – Uhrzeit und Einstellungen bleiben erhalten"},
	{"id": "test1", "text": "Funktionstest: Start ohne CMOS-Meldung, Uhrzeit korrekt, ordnungsgemäß heruntergefahren, Gehäuse verschlossen"},
	{"id": "kunde", "text": "Kunde informiert: Knopfzelle war leer, Steckdosenleiste ausschalten ist weiterhin in Ordnung"},
]

var kaltstart_ok := false


func _init() -> void:
	last_line = "Guten Tag! Mein PC zeigt jeden Morgen eine BIOS-Meldung und die Uhr steht auf 2024. Können Sie da mal schauen?"


func auftrag_id() -> String:
	return "1.9"


func titel() -> String:
	return "Auftrag 1.9: „Uhrzeit falsch, BIOS-Meldung beim Start“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_19


func ticket_zeilen() -> Array:
	return ZEILEN_19


func ticket_nr() -> String:
	return "#20261221-09"


func kunde() -> Dictionary:
	return {"name": "Herr Nowak", "kuerzel": "JN", "rolle": "Privatkunde · Home-Office",
		"info": "Herr Nowak, Privatkunde. Sein PC meldet beim Start einen CMOS-Fehler und vergisst die Uhrzeit.", "farbe": Color(0.3, 0.45, 0.25)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "nowak"
	pc.bios_seite = "main"
	return pc


## Knopfzelle leer, CMOS bereits verloren (Kunde hat den PC vom Strom getrennt gebracht).
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	var g := pc as GamingPC
	g.set_eps(true)
	g.cmos.batterie = "leer"
	g.cmos.loeschen()


func _behoben() -> bool:
	var c: CmosBatterie = (Game.pc as GamingPC).cmos
	return c.batterie == "neu" and c.zeit_gesetzt and not c.fehler


func on_post_start() -> void:
	super()
	var c: CmosBatterie = (Game.pc as GamingPC).cmos
	cur["nach_reparatur"] = _behoben()
	if _behoben() and c.strom_weg_seit_speichern and not kaltstart_ok:
		kaltstart_ok = true
		log_event("Kaltstart nach Netztrennung: keine CMOS-Meldung, Uhrzeit stimmt")


func _objective() -> String:
	var pc = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var c: CmosBatterie = pc.cmos
	if c.batterie == "leer":
		if not pc.side_open:
			return "Ursache prüfen: Hält die CMOS-Batterie noch? Netzstecker ziehen, ESD-Armband, Gehäuse öffnen."
		return "CMOS-Batterie messen (Multimeter) und tauschen."
	if c.batterie == "ab":
		return "Neue CR2032 einsetzen (Schublade „Lüfter & Kühlung“)."
	if pc.side_open:
		return "Batterie erneuert. Gehäuse schließen, starten, im UEFI-Setup Uhr und Speicherprofil einstellen."
	if c.fehler or not c.zeit_gesetzt:
		return "Starten und beim Startbildschirm [F1]: Uhr stellen, XMP aktivieren, [F10] speichern."
	return "Teste das Gerät (auch nach Netztrennung), dokumentiere im Ticket [N] und übergib es dem Kunden."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var c: CmosBatterie = pc.cmos
	if c.batterie == "leer":
		if pc.state != OfficePC.S.OFF:
			return "Erst ordnungsgemäß herunterfahren. Uhrzeit nur neu stellen hilft nicht: nach der nächsten Netztrennung ist sie wieder weg."
		if pc.has_power():
			return "Netzstecker ziehen, ESD-Armband anlegen, Glas-Seitenteil abnehmen. Die Knopfzelle sitzt über der Grafikkarte, hinter dem CPU-Kühler."
		if not pc.side_open:
			return "ESD-Armband anlegen [E] und das Glas-Seitenteil abnehmen."
		if not Game.fall.werkzeug.has("Multimeter") or not c.leer_gemessen:
			return "Multimeter aus der Schublade „Werkzeug“ nehmen und die Knopfzelle messen [E]. Unter 2,5 V ist sie leer."
		return "Knopfzelle herausnehmen [R], neue CR2032 aus „Lüfter & Kühlung“ einsetzen [E]."
	if c.batterie == "ab":
		return "Neue CR2032 aus der Schublade „Lüfter & Kühlung“ nehmen und einsetzen [E], Pluspol oben."
	if pc.side_open:
		return "Seitenteil anbringen, Netz, Monitor (Grafikkarte) und Tastatur anschließen, einschalten."
	if c.fehler or not c.zeit_gesetzt or not c.xmp:
		if pc.state == OfficePC.S.POST:
			return "Am Monitor [E] Platz nehmen, [F1] bzw. [F2]: Zeile wählen mit Pfeiltasten, [Enter] ändert, [F10] speichert."
		return "Einschalten und beim Startbildschirm am Monitor [F1]. Uhr stellen und Speicherprofil XMP I wählen (siehe Rechnung)."
	if not kaltstart_ok:
		return "Prüfe, ob die Einstellungen halten: herunterfahren, Netzstecker ziehen, wieder einstecken und starten."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Nur eine Knopfzelle? Und ich darf die Leiste weiter ausschalten? Prima, vielen Dank!"
	log_event("Kunde über Ursache informiert")
	talk_customer()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var pc: GamingPC = Game.pc
	var c: CmosBatterie = pc.cmos
	match id:
		"fa":
			return true
		"mess1":
			return c.leer_gemessen
		"esd":
			return case_opened and esd_ok and strom_ok
		"tausch":
			return c.batterie == "neu"
		"zeit":
			return c.zeit_gesetzt
		"xmp":
			return c.xmp
		"kalt":
			return kaltstart_ok
		"test1":
			return good >= 1 and not pc.side_open
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var pc: GamingPC = Game.pc
	var c: CmosBatterie = pc.cmos
	var good := 0
	for cy in cycles:
		if cy.get("nach_reparatur", false) and cy["with_image"] and cy["clean"]:
			good += 1
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var zu: bool = not pc.side_open
	var gemessen: bool = c.leer_gemessen
	var doc_core: bool = doc.get("fa", false) and doc.get("tausch", false) and doc.get("zeit", false)
	var doc_ok: bool = false_claims.is_empty() and doc_core
	var in_time := game_time <= richtzeit()
	var sicher: bool = case_opened and esd_ok and strom_ok
	var bronze: bool = _behoben()
	var silver: bool = bronze and good >= 1 and zu and c.xmp and doc_ok and doc.get("xmp", false) and doc.get("test1", false)
	var gold: bool = silver and sicher and doc.get("esd", false) and gemessen and doc.get("mess1", false) \
		and kaltstart_ok and doc.get("kalt", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: CR2032 erneuert, Uhr gestellt und gespeichert"],
		[good >= 1, "Neustart ohne CMOS-Meldung bis zum Desktop, ordnungsgemäß heruntergefahren"],
		[c.xmp, "Einstellungen wiederhergestellt: Speicherprofil XMP I"],
		[zu, "Gehäuse wieder verschlossen"],
		[doc_core, "Ticket: Fehleraufnahme, Batterietausch und Uhrzeit dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[gemessen and doc.get("mess1", false), "Sonderleistung: Batteriespannung vorher gemessen und dokumentiert"],
		[kaltstart_ok and doc.get("kalt", false), "Sonderleistung: Kaltstart-Test nach Netztrennung"],
		[sicher and doc.get("esd", false), "Stromlos und mit ESD-Armband gearbeitet, im Ticket dokumentiert"],
		[informed, "Kunde informiert"],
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
	var s := "Fragen stellen: CMOS-Meldung und Datum 2024 nach jeder Nacht, Steckdosenleiste wird ausgeschaltet, PC fünf Jahre alt, Händler hatte XMP eingestellt. "
	s += "Uhr nur neu stellen reicht nicht: Ohne Standby-Strom hält allein die Knopfzelle die Einstellungen. "
	s += "Netzstecker ziehen, ESD-Armband, Glas-Seitenteil ab. Multimeter (DC 20 V) an die CR2032: 2,1 V statt 3 V – leer. Herausnehmen, neue CR2032 mit Pluspol oben einsetzen. "
	s += "Gehäuse zu, starten: „CMOS Checksum Bad“ ist normal, der CMOS war ja ohne Batterie. [F1], Datum/Uhrzeit stellen, Speicherprofil XMP I, [F10] speichern. "
	s += "Kaltstart-Test: herunterfahren, Netzstecker ziehen, wieder einstecken, starten – keine Meldung, Uhr stimmt. Ticket wahrheitsgemäß, Kunde informieren: Leiste ausschalten ist in Ordnung."
	return s
