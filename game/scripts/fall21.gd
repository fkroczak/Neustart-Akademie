class_name Fall21
extends Fall13
## Auftrag 2.1: „PC wird immer langsamer, klickt“ – die System-HDD (500 GB, sechs Jahre alt) hat wachsende
## SMART-Fehler (ID 5 Reallocated, 197 Pending, 198 Offline Uncorrectable), overall-health trotzdem PASSED.
## Lösung: SMART im OS auslesen, 2,5"-SATA-SSD an SATA2 einbauen, vom Boot-Stick Clonezilla starten ([F12]),
## device-device im Expert-Modus mit -rescue von sda auf sdb klonen, Altplatte ausbauen und dem Kunden
## mitgeben (Datenschutz), Start von der SSD prüfen. Fehlerkatalog: hw-hdd-smart. Sicheres Arbeiten wie Fall13.
## Keine Koordinaten; das Gerät baut GamingPC.

const FRAGEN_21 := [
	{"id": "was", "frage": "Was genau ist Ihnen aufgefallen?",
		"antwort": "Er wird seit Wochen immer langsamer. Der Start dauert ewig, und manchmal klackt es leise im Gehäuse.",
		"notiz": "Langsamer werdend plus Klacken: typisch für eine sterbende Festplatte. SMART-Werte prüfen, bevor man irgendetwas schreibt."},
	{"id": "daten", "frage": "Sind Ihre Daten gesichert?",
		"antwort": "Nein, alles ist nur auf dem PC. Steuerunterlagen, Fotos … Das darf nicht weg sein!",
		"notiz": "Keine Sicherung: Daten zuerst retten (klonen). Nicht neu installieren, keine Reparaturprogramme auf der kranken Platte."},
	{"id": "wunsch", "frage": "Darf ich eine SSD einbauen und das System umziehen?",
		"antwort": "Wenn er dann wieder schnell ist – ja, gern. Die SSD bezahle ich natürlich.",
		"notiz": "Kostenfreigabe für die SSD liegt vor. Klon HDD auf SSD: gleicher Inhalt, viel schneller."},
	{"id": "alt", "frage": "Was soll mit der alten Festplatte passieren?",
		"antwort": "Die nehme ich mit – da sind ja meine Daten drauf.",
		"notiz": "Altplatte gehört dem Kunden und enthält personenbezogene Daten: ausbauen und mitgeben, nicht selbst entsorgen."},
	{"id": "chkdsk", "falle": true, "frage": "Soll ich erst mal eine Fehlerprüfung mit Reparatur (chkdsk /r) laufen lassen?",
		"antwort": "Wenn Sie meinen … dauert das lange?",
		"notiz": "Falle: chkdsk /r liest jeden Sektor und schreibt um – auf einer sterbenden Platte kann das den Rest zerstören. Erst klonen."},
]

const ZEILEN_21 := [
	{"id": "fa", "text": "Fehleraufnahme: zunehmend langsam, Klacken (Kundenangabe), Start dauert sehr lange"},
	{"id": "smart", "text": "SMART ausgelesen: ID 5 Reallocated 184, ID 197 Pending 23, ID 198 Uncorrectable 23 – HDD fällt aus (Status PASSED irreführend)"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "einbau", "text": "SATA-SSD 500 GB eingebaut, an SATA2 angeschlossen (Kostenfreigabe Kunde)"},
	{"id": "chkdsk", "text": "Fehlerprüfung chkdsk /r durchgeführt"},
	{"id": "klon", "text": "Clonezilla device-device (Expert, -rescue): HDD sda auf SSD sdb geklont"},
	{"id": "neuinst", "text": "Fenster OS neu installiert, Daten zurückgespielt"},
	{"id": "ausbau", "text": "Alte HDD ausgebaut, dem Kunden mitgegeben (Datenschutz)"},
	{"id": "test1", "text": "Funktionstest: Start von der SSD, Daten vollständig, ordnungsgemäß heruntergefahren, Gehäuse verschlossen"},
	{"id": "kunde", "text": "Kunde informiert: Platte war am Ausfallen, Datensicherung empfohlen"},
]

var smart_vorher := false


func _init() -> void:
	last_line = "Guten Tag. Mein PC ist inzwischen so langsam, dass ich kaum noch arbeiten kann. Und er klackt manchmal."


func auftrag_id() -> String:
	return "2.1"


func titel() -> String:
	return "Auftrag 2.1: „PC wird immer langsamer, klickt“"


func richtzeit() -> float:
	return 5400.0


func fragen() -> Array:
	return FRAGEN_21


func ticket_zeilen() -> Array:
	return ZEILEN_21


func ticket_nr() -> String:
	return "#20261222-01"


func kunde() -> Dictionary:
	return {"name": "Herr Albrecht", "kuerzel": "KA", "rolle": "Privatkunde · Steuern und Fotos",
		"info": "Herr Albrecht, Privatkunde. Sein PC wird immer langsamer und klackt; keine Datensicherung.", "farbe": Color(0.35, 0.3, 0.55)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "albrecht"
	pc.smart_ausgelesen.connect(_on_smart)
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	(pc as GamingPC).set_eps(true)
	(pc as GamingPC).speicher.system_hdd = true
	(pc as GamingPC).speicher.smart_defekt = true


func _on_smart() -> void:
	if not (Game.pc as GamingPC).speicher.ssd_geklont:
		smart_vorher = true


func _behoben() -> bool:
	var sp: Datentraeger = (Game.pc as GamingPC).speicher
	return sp.ssd_geklont and not sp.hdd_geloescht and sp.boot_quelle() == "ssd"


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _behoben()


func _objective() -> String:
	var pc = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var sp: Datentraeger = pc.speicher
	if sp.hdd_geloescht:
		return "Die Kundendaten sind überschrieben. Dokumentiere ehrlich und übergib das Gerät."
	if not sp.ssd:
		if not smart_vorher:
			return "Ursache prüfen: PC starten, im Startmenü „smart“ suchen (Laufwerksdiagnose) oder in cmd smartctl -H -A /dev/sda."
		return "HDD fällt aus: SSD einbauen (Netz trennen, ESD, Gehäuse öffnen)."
	if not sp.ssd_erkannt() and not sp.ssd_geklont:
		return "SSD anschließen: SATA-Strom vom Netzteil und SATA-Datenkabel an SATA2."
	if not sp.ssd_geklont:
		return "System klonen: Boot-Stick einstecken, beim Start [F12], Clonezilla device-device HDD auf SSD."
	if sp.hdd_da:
		return "Klon fertig. Alte HDD abklemmen (SATA-Strom, Datenkabel) und ausbauen (Netz trennen, ESD), sie geht an den Kunden zurück."
	if pc.side_open:
		return "Gehäuse schließen, von der SSD starten und prüfen."
	return "Teste das Gerät, dokumentiere im Ticket [N] und übergib es mit der Altplatte dem Kunden."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var sp: Datentraeger = pc.speicher
	if not sp.ssd:
		if not smart_vorher:
			return "Monitor (Grafikkarte), Tastatur und Netz anschließen, starten. Am Desktop [Win], „smart“ tippen, Enter: „Laufwerksdiagnose (smartctl)“. Auf die Rohwerte von ID 5, 197 und 198 achten."
		if pc.state != OfficePC.S.OFF:
			return "Ordnungsgemäß herunterfahren. Nichts auf der kranken Platte reparieren – erst die Daten retten."
		if pc.has_power():
			return "Netzstecker ziehen, ESD-Armband anlegen, Glas-Seitenteil abnehmen."
		return "SSD aus „Ersatzteile“ und ein SATA-Datenkabel aus „Kabel“ nehmen, dann am 2,5\"-Schacht [E] einbauen."
	if not sp.ssd_erkannt() and not sp.ssd_geklont:
		return "An der SSD den SATA-Stromstecker [E] aufstecken und das Datenkabel [E] an SSD und SATA2 stecken."
	if not sp.ssd_geklont:
		if pc.boot_stick == null:
			return "Boot-Stick aus der Schublade „Peripherie“ nehmen und in einen freien USB-Port stecken [E]."
		if pc.von_stick:
			return "Clonezilla: device-device, Expert, Quelle sda (HDD), Ziel sdb (SSD), Parameter -rescue – sonst bricht der Klon an den defekten Sektoren ab."
		return "Gehäuse zu, Netz an, einschalten und beim Startbildschirm am Monitor [F12]: USB-Stick wählen."
	if sp.hdd_da:
		return "Clonezilla mit poweroff beenden, Netzstecker ziehen, ESD-Armband. An der HDD SATA-Strom und Datenkabel abziehen [R], dann die HDD ausbauen [R]. Ohne Altplatte startet der PC von der SSD."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "So schnell war er nicht mal neu! Und die alte Platte nehme ich mit. Eine externe Sicherung kaufe ich mir auch."
	log_event("Kunde informiert, Altplatte übergeben, Datensicherung empfohlen")
	talk_customer()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var pc: GamingPC = Game.pc
	var sp: Datentraeger = pc.speicher
	match id:
		"fa":
			return true
		"smart":
			return smart_vorher
		"esd":
			return case_opened and esd_ok and strom_ok
		"einbau":
			return sp.ssd
		"klon":
			return sp.ssd_geklont
		"ausbau":
			return not sp.hdd_da
		"test1":
			return good >= 1 and not pc.side_open
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var pc: GamingPC = Game.pc
	var sp: Datentraeger = pc.speicher
	var good := 0
	for cy in cycles:
		if cy.get("nach_reparatur", false) and cy["with_image"] and cy["clean"]:
			good += 1
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	if sp.hdd_geloescht and not malus.any(func(m): return "überschrieben" in m[1]):
		malus.append([-40, "Quelle und Ziel verwechselt: Kundendaten mit der leeren SSD überschrieben."])
	var zu: bool = not pc.side_open
	var doc_core: bool = doc.get("fa", false) and doc.get("einbau", false) and doc.get("klon", false)
	var doc_ok: bool = false_claims.is_empty() and doc_core
	var in_time := game_time <= richtzeit()
	var sicher: bool = case_opened and esd_ok and strom_ok
	var bronze: bool = _behoben()
	var silver: bool = bronze and good >= 1 and zu and doc_ok and doc.get("test1", false)
	var gold: bool = silver and sicher and doc.get("esd", false) and smart_vorher and doc.get("smart", false) \
		and not sp.hdd_da and doc.get("ausbau", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "System auf die SSD geklont, startet von der SSD"],
		[not sp.hdd_geloescht, "Kundendaten erhalten"],
		[good >= 1, "Start von der SSD bis zum Desktop, ordnungsgemäß heruntergefahren"],
		[zu, "Gehäuse wieder verschlossen"],
		[doc_core, "Ticket: Fehleraufnahme, SSD-Einbau und Klon dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[smart_vorher and doc.get("smart", false), "Sonderleistung: SMART-Werte vorher ausgelesen und dokumentiert"],
		[not sp.hdd_da and doc.get("ausbau", false), "Altplatte ausgebaut und dem Kunden mitgegeben (Datenschutz)"],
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
	var s := "Fragen stellen: langsamer werdend, Klacken, keine Sicherung, SSD freigegeben, Altplatte nimmt der Kunde mit. Kein chkdsk /r auf einer sterbenden Platte. "
	s += "Starten (dauert lange), Startmenü > Laufwerksdiagnose: overall PASSED, aber ID 5, 197 und 198 mit hohen und wachsenden Rohwerten – die Platte fällt aus. Befund ins Ticket. "
	s += "Herunterfahren, Netzstecker ziehen, ESD-Armband, Seitenteil ab, SSD in den 2,5\"-Schacht (SATA-Strom, Datenkabel an SATA2). "
	s += "Seitenteil zu, Netz an, Boot-Stick in einen freien USB-Port, einschalten, [F12] > USB-Stick. Clonezilla: device-device, Expert, Quelle sda (HDD), Ziel sdb (SSD), -rescue, bestätigen. Wartezeit mit [Z] überbrücken. "
	s += "poweroff, Netzstecker ziehen, HDD ausbauen. Starten: von der SSD in Sekunden am Desktop. Herunterfahren, Ticket, Altplatte und Hinweis auf Datensicherung an den Kunden."
	return s
