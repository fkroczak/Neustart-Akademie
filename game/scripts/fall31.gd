class_name Fall31
extends Fall13
## Auftrag 3.1: „Bluescreen nach SSD-Tausch“ – das System wurde von der alten HDD auf eine 2,5"-SATA-SSD
## geklont und lief. Danach hat jemand im UEFI den SATA-Modus von AHCI auf RAID gestellt. Fenster OS
## wurde im AHCI-Modus installiert und lädt den RAID-Treiber beim Start nicht: Bluescreen
## INACCESSIBLE_BOOT_DEVICE (0x7B), Neustartschleife (Microsoft: Bug Check 0x7B, u. a. nach Änderung
## des Speichercontroller-Modus). Lösung: Modus zurück auf AHCI – keine Neuinstallation, die SSD ist
## in Ordnung. Ein CMOS-Reset hilft auch, verwirft aber das Speicherprofil (XMP).
## Fehlerkatalog: os-ahci-raid. Keine Koordinaten; das Gerät baut GamingPC.

const FRAGEN_31 := [
	{"id": "was", "frage": "Was genau passiert beim Einschalten?",
		"antwort": "Das Logo kommt, er fängt an zu laden – dann ein blauer Bildschirm, und er startet neu. Immer wieder.",
		"notiz": "Bluescreen schon beim Start: Stoppcode ablesen. Er verrät die Richtung."},
	{"id": "seit", "frage": "Hat sich vor dem Problem etwas verändert?",
		"antwort": "Mein Neffe hat letzte Woche die alte Festplatte gegen eine SSD getauscht und alles rübergeklont. Danach lief er super schnell.",
		"notiz": "Nach dem Klon lief das System – die SSD und der Klon sind also in Ordnung."},
	{"id": "bios", "frage": "Hat danach noch jemand etwas im BIOS umgestellt?",
		"antwort": "Ja, er hat noch etwas mit RAID eingestellt. Das soll SSDs schneller machen, hat er gesagt. Seitdem geht es nicht mehr.",
		"notiz": "Controller-Modus AHCI auf RAID geändert: Das installierte System hat keinen RAID-Treiber geladen. Typisch für INACCESSIBLE_BOOT_DEVICE."},
	{"id": "daten", "frage": "Sind wichtige Daten auf dem Gerät – gibt es eine Sicherung?",
		"antwort": "Alle Fotos der Kinder! Eine Sicherung habe ich nicht. Bitte nichts löschen.",
		"notiz": "Keine Sicherung: alles vermeiden, was Daten kostet (Neuinstallation). Datensicherung anbieten."},
	# Fangfrage: Neuinstallation ohne Befund
	{"id": "neu", "falle": true, "frage": "Dann installiere ich Fenster OS einfach neu, oder?",
		"antwort": "Neu installieren? Sind dann nicht die Fotos weg?!",
		"notiz": "Falle: Neuinstallation löscht die Daten und ist unnötig – die Ursache ist eine Einstellung im UEFI."},
]

const ZEILEN_31 := [
	{"id": "fa", "text": "Fehleraufnahme: Bluescreen beim Start, Stoppcode INACCESSIBLE_BOOT_DEVICE (0x7B), Neustartschleife"},
	{"id": "ssd", "text": "SSD defekt – ersetzt"},
	{"id": "befund", "text": "UEFI geprüft: SATA-Modus auf RAID umgestellt, System im AHCI-Modus installiert"},
	{"id": "neu", "text": "Fenster OS neu installiert"},
	{"id": "inst", "text": "Instandsetzung: SATA-Modus im UEFI auf AHCI zurückgestellt, gespeichert (F10)"},
	{"id": "treiber", "text": "RAID-Treiber nachinstalliert"},
	{"id": "xmp", "text": "Übrige UEFI-Einstellungen (Speicherprofil XMP) unverändert erhalten"},
	{"id": "test1", "text": "Funktionstest: zwei Kaltstarts ohne Bluescreen bis zum Desktop, Laufwerk C: mit Daten, heruntergefahren"},
	{"id": "kunde", "text": "Kundin informiert: Controller-Modus nur mit passendem Treiber ändern, RAID bringt bei einer SSD keinen Vorteil"},
]

var bsod_gesehen := false
var befund_uefi := false


func _init() -> void:
	last_line = "Hallo! Mein PC zeigt beim Starten nur noch einen blauen Bildschirm und startet dann neu."


func auftrag_id() -> String:
	return "3.1"


func titel() -> String:
	return "Auftrag 3.1: „Bluescreen nach SSD-Tausch“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_31


func ticket_zeilen() -> Array:
	return ZEILEN_31


func ticket_nr() -> String:
	return "#20261222-07"


func kunde() -> Dictionary:
	return {"name": "Frau Yilmaz", "kuerzel": "AY", "rolle": "Privatkundin · Gaming-PC",
		"info": "Frau Yilmaz, Privatkundin. Seit einer Änderung im BIOS startet der PC nur bis zum Bluescreen.", "farbe": Color(0.45, 0.3, 0.55)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "yilmaz"
	pc.absturz.connect(_on_absturz)
	pc.bios_geoeffnet.connect(_on_bios)
	return pc


## Nach [F10] startet der POST neu: dieser Start zählt bereits mit der neuen Einstellung.
func _on_gespeichert() -> void:
	if cur != null:
		cur["nach_reparatur"] = _behoben()


## System auf der geklonten SATA-SSD, alte HDD ausgebaut, kein NVMe; SATA-Modus auf RAID.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	var g := pc as GamingPC
	g.bios_seite = "main"
	var sp: Datentraeger = g.speicher
	sp.system_hdd = true
	sp.nvme_da = false
	sp.ssd_fertig()
	sp.ssd_geklont = true
	sp.hdd_ausblenden()
	sp.os_sata_modus = "AHCI"
	g.cmos.sata_modus = "RAID"
	g.cmos.gespeichert.connect(_on_gespeichert)


func _on_absturz() -> void:
	if (Game.pc as GamingPC).bsod_code == "INACCESSIBLE_BOOT_DEVICE":
		bsod_gesehen = true


func _on_bios() -> void:
	if (Game.pc as GamingPC).cmos.sata_modus == "RAID" and not befund_uefi:
		befund_uefi = true
		log_event("UEFI-Befund: SATA-Modus RAID")


func _behoben() -> bool:
	var pc: GamingPC = Game.pc
	return pc.cmos.sata_modus == pc.speicher.os_sata_modus


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _behoben()


func _objective() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not _behoben():
		if not bsod_gesehen:
			return "Schließe den PC an (Monitor an die Grafikkarte, Tastatur) und beobachte den Start. Welcher Stoppcode?"
		return "INACCESSIBLE_BOOT_DEVICE: Prüfe im UEFI-Setup ([F2] beim Start) die Speichereinstellungen."
	if pc.side_open:
		return "Gehäuse wieder schließen, testen und dokumentieren [N]."
	return "Teste mit zwei Kaltstarts, dokumentiere im Ticket [N] und übergib das Gerät."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not _behoben():
		if not bsod_gesehen:
			if Game.cables["power"].plug_a.state != "plugged":
				return "Steck das Kundenkabel in eine Steckdose, den Monitor an die Grafikkarte und die Tastatur an USB. Dann starten und den Bluescreen lesen."
			return "Starte den PC und lies den Stoppcode auf dem Bluescreen."
		if not pc.bios_offen:
			return "0x7B heißt: Das System erreicht sein Startlaufwerk nicht – oft nach einer Änderung des Controller-Modus. Beim Start [F2] drücken."
		return "Auf der Seite „Main“ steht der SATA-Modus. Das System wurde mit AHCI installiert: Zeile wählen, [Enter], dann [F10]."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Also war die SSD gar nicht kaputt – nur die Einstellung? Und die Fotos sind alle noch da. Ich sage meinem Neffen, er soll da nichts mehr umstellen. Danke!"
	log_event("Kundin über Ursache informiert")
	talk_customer()


func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var pc: GamingPC = Game.pc
	match id:
		"fa":
			return true
		"befund":
			return befund_uefi
		"inst":
			return _behoben()
		"xmp":
			return pc.cmos.xmp
		"test1":
			return good >= 2 and not pc.side_open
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
	var silver: bool = bronze and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and bsod_gesehen and befund_uefi and doc.get("befund", false) and pc.cmos.xmp and doc.get("xmp", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: SATA-Modus wieder AHCI, Start bis zum Desktop ohne Bluescreen"],
		[good >= 2, "Zwei Kaltstarts mit Bild, ordnungsgemäß heruntergefahren"],
		[doc_core, "Ticket: Fehleraufnahme und Instandsetzung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[bsod_gesehen, "Sonderleistung: Fehlerbild bestätigt (Stoppcode gelesen)"],
		[befund_uefi and doc.get("befund", false), "Sonderleistung: Ursache im UEFI belegt und dokumentiert"],
		[pc.cmos.xmp and doc.get("xmp", false), "Sonderleistung: Übrige Einstellungen erhalten (kein CMOS-Reset)"],
		[informed, "Kundin über die Ursache informiert"],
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
	var s := "Fragen stellen: Bluescreen beim Start, nach dem Klon lief alles, danach wurde im BIOS „RAID“ eingestellt. Wichtige Fotos, keine Sicherung – also nichts neu installieren. "
	s += "An der Werkbank Monitor an die Grafikkarte und Tastatur anschließen, starten, Stoppcode lesen: INACCESSIBLE_BOOT_DEVICE (0x7B). "
	s += "Beim nächsten Start [F2]: SATA-Modus RAID. Das System wurde im AHCI-Modus installiert und hat keinen RAID-Treiber geladen. Zeile wählen, [Enter] auf AHCI, [F10]. "
	s += "Kein CMOS-Reset nötig – dann bliebe auch das Speicherprofil erhalten. Zwei Kaltstarts bis zum Desktop, Laufwerk C: prüfen, ordnungsgemäß herunterfahren. "
	s += "SSD, Klon und Treiber sind in Ordnung. Ticket wahrheitsgemäß ausfüllen, Kundin informieren und eine Datensicherung empfehlen."
	return s
