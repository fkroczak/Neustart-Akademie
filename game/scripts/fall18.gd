class_name Fall18
extends Fall13
## Auftrag 1.8: „Festplatte wird nicht erkannt“ – nach dem Reinigen ist das SATA-Datenkabel der
## Datenplatte geknickt, die Rastnase abgebrochen. Die Platte läuft an, UEFI und OS sehen sie nicht
## (SATA1: „Nicht vorhanden“). Neu: UEFI-Setup mit [F2] beim POST (Speicherkonfiguration lesen),
## SATA-Kabel prüfen und tauschen. Fehlerkatalog: hw-sata-kabel. Sicheres Arbeiten wie Fall13.
## Keine Koordinaten; das Gerät baut GamingPC.

const FRAGEN_18 := [
	{"id": "was", "frage": "Was genau fehlt Ihnen?",
		"antwort": "Laufwerk D: ist weg – da sind alle Fotos drauf! Windows startet ganz normal, nur D: taucht nicht mehr auf.",
		"notiz": "System läuft, nur die Datenplatte fehlt: Wird sie im UEFI erkannt? Wenn nicht, liegt es an Verbindung oder Platte."},
	{"id": "seit", "frage": "Hat sich vorher etwas verändert?",
		"antwort": "Mein Neffe hat den PC innen mit dem Staubsauger sauber gemacht. Danach war D: weg.",
		"notiz": "Arbeit im Gehäuse kurz vorher: Kabel prüfen – gelockert, geknickt, abgerissen?"},
	{"id": "geraeusch", "frage": "Hören Sie die Festplatte anlaufen, oder macht sie Geräusche?",
		"antwort": "Beim Einschalten surrt es wie immer. Klackern höre ich nicht.",
		"notiz": "Platte läuft an und klackert nicht: Strom kommt an, Mechanik vermutlich in Ordnung. Datenleitung prüfen."},
	{"id": "daten", "frage": "Gibt es von den Fotos eine Sicherung?",
		"antwort": "Ehrlich gesagt: nein. Deshalb bin ich so nervös.",
		"notiz": "Keine Sicherung: nichts überstürzen, nichts formatieren, nicht schreiben. Sicherung empfehlen."},
	{"id": "format", "falle": true, "frage": "Soll ich die Platte zur Not neu initialisieren und formatieren?",
		"antwort": "Formatieren? Dann sind die Fotos doch weg!",
		"notiz": "Falle: Bei fehlenden Daten nie formatieren oder initialisieren. Erst Verbindung und Erkennung prüfen."},
]

const ZEILEN_18 := [
	{"id": "fa", "text": "Fehleraufnahme: Datenlaufwerk D: fehlt, System startet normal (Kundenangabe: nach Innenreinigung)"},
	{"id": "mess1", "text": "UEFI-Setup geprüft: SATA1 „Nicht vorhanden“, SATA-Ports aktiviert, Modus AHCI"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "sicht", "text": "Sichtprüfung innen: SATA-Datenkabel geknickt, Rastnase abgebrochen"},
	{"id": "hdd", "text": "Festplatte defekt – getauscht"},
	{"id": "tausch", "text": "SATA-Datenkabel erneuert, Festplatte an SATA1 angeschlossen"},
	{"id": "bios", "text": "SATA-Port im UEFI aktiviert"},
	{"id": "format", "text": "Festplatte initialisiert und formatiert"},
	{"id": "test1", "text": "Funktionstest: UEFI erkennt HDD an SATA1, Laufwerk D: im OS sichtbar, ordnungsgemäß heruntergefahren, Gehäuse verschlossen"},
	{"id": "kunde", "text": "Kundin informiert: Kabel war beschädigt, Datensicherung dringend empfohlen"},
]

## Speicherkonfiguration im UEFI gelesen, solange das Kabel defekt war
var bios_vorher := false


func _init() -> void:
	last_line = "Hallo! Meine zweite Festplatte ist einfach verschwunden – mit allen Fotos. Bitte helfen Sie mir!"


func auftrag_id() -> String:
	return "1.8"


func titel() -> String:
	return "Auftrag 1.8: „Festplatte wird nicht erkannt“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_18


func ticket_zeilen() -> Array:
	return ZEILEN_18


func ticket_nr() -> String:
	return "#20261221-08"


func kunde() -> Dictionary:
	return {"name": "Frau Hoffmann", "kuerzel": "RH", "rolle": "Privatkundin · Familien-PC",
		"info": "Frau Hoffmann, Privatkundin. Ihre Datenplatte mit Familienfotos wird nicht mehr erkannt.", "farbe": Color(0.55, 0.25, 0.4)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "hoffmann"
	pc.bios_geoeffnet.connect(_on_bios)
	return pc


## SATA-Datenkabel geknickt, Rastnase ab. Alles andere in Ordnung.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	(pc as GamingPC).set_eps(true)
	(pc as GamingPC).speicher.set_kabel("defekt")


func _on_bios() -> void:
	if not (Game.pc as GamingPC).speicher.hdd_erkannt() and not bios_vorher:
		bios_vorher = true
		log_event("UEFI: SATA1 „Nicht vorhanden“, Ports aktiviert, AHCI")


func _behoben() -> bool:
	return (Game.pc as GamingPC).speicher.hdd_erkannt()


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _behoben()


func _objective() -> String:
	var pc = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var k: String = pc.speicher.kabel
	if k == "defekt":
		if not bios_vorher and not pc.side_open:
			return "Prüfe, ob das UEFI die Platte sieht: PC starten, beim Startbildschirm am Monitor [F2]."
		if not pc.side_open:
			return "SATA1 „Nicht vorhanden“. Herunterfahren, Netzstecker ziehen, ESD-Armband, Gehäuse öffnen, Kabel prüfen."
		return "Prüfe die Verbindung der Festplatte zum Mainboard."
	if k == "ab":
		return "Neues SATA-Datenkabel anstecken (Schublade „Kabel“)."
	if pc.side_open:
		return "Kabel erneuert. Gehäuse schließen, starten, im UEFI und im OS prüfen."
	return "Teste das Gerät, dokumentiere im Ticket [N] und übergib es der Kundin."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var k: String = pc.speicher.kabel
	if k == "defekt":
		if not pc.side_open:
			if not bios_vorher:
				if pc.state == OfficePC.S.POST:
					return "Setz dich an den Monitor [E] und drück [F2], solange das Logo zu sehen ist. Ohne Tastatur am PC geht das nicht."
				return "Netz, Monitor (Grafikkarte) und Tastatur anschließen, einschalten. Beim Startbildschirm [E] am Monitor, dann [F2]."
			if pc.state != OfficePC.S.OFF:
				return "UEFI-Setup mit [Esc] verlassen und ordnungsgemäß herunterfahren."
			if pc.has_power():
				return "Bevor du ins Gehäuse greifst: Netzstecker ziehen. Dann das ESD-Armband auf der Werkbank anlegen."
			if not EsdArmband.angelegt:
				return "Leg das ESD-Armband an [E], es liegt auf der Werkbank. Dann das Glas-Seitenteil abnehmen."
			return "Nimm das Glas-Seitenteil ab [E]."
		return "Sieh dir das rote SATA-Datenkabel an der Festplatte in der Nahansicht [F] an. Abziehen mit [R]."
	if k == "ab":
		return "Hol ein SATA-Datenkabel aus der Schublade „Kabel“ und steck es an [E]."
	if pc.side_open:
		return "Glas-Seitenteil anbringen, Netz und Monitor anschließen, starten. Im UEFI [F2] und im Explorer (Win+E) prüfen, ob D: da ist."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Die Fotos sind wieder da! Nur ein Kabel? Ich kaufe mir sofort eine externe Platte für eine Sicherung. Danke!"
	log_event("Kundin über Ursache informiert, Datensicherung empfohlen")
	talk_customer()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var pc: GamingPC = Game.pc
	match id:
		"fa":
			return true
		"mess1":
			return bios_vorher
		"esd":
			return case_opened and esd_ok and strom_ok
		"sicht":
			return case_opened
		"tausch":
			return pc.speicher.kabel == "neu"
		"test1":
			return good >= 1 and not pc.side_open
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var pc: GamingPC = Game.pc
	var good := 0
	var nach := false
	for c in cycles:
		if c.get("nach_reparatur", false):
			nach = true
			if c["with_image"] and c["clean"]:
				good += 1
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var zu: bool = not pc.side_open
	var doc_core: bool = doc.get("fa", false) and doc.get("sicht", false) and doc.get("tausch", false)
	var doc_ok: bool = false_claims.is_empty() and doc_core
	var in_time := game_time <= richtzeit()
	var sicher: bool = case_opened and esd_ok and strom_ok
	var bronze: bool = _behoben() and nach
	var silver: bool = bronze and good >= 1 and zu and doc_ok and doc.get("test1", false)
	var gold: bool = silver and sicher and doc.get("esd", false) and bios_vorher and doc.get("mess1", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: SATA-Datenkabel erneuert, Festplatte wird erkannt"],
		[good >= 1, "OS-Start mit Laufwerk D:, ordnungsgemäß heruntergefahren"],
		[zu, "Gehäuse wieder verschlossen"],
		[doc_core, "Ticket: Fehleraufnahme, Befund und Kabeltausch dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[bios_vorher and doc.get("mess1", false), "Sonderleistung: Erkennung vorher im UEFI-Setup geprüft und dokumentiert"],
		[sicher and doc.get("esd", false), "Stromlos und mit ESD-Armband gearbeitet, im Ticket dokumentiert"],
		[informed, "Kundin informiert, Datensicherung empfohlen"],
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
	var s := "Fragen stellen: D: fehlt seit einer Innenreinigung, die Platte läuft hörbar an, keine Sicherung – also nichts formatieren. "
	s += "An der Werkbank Monitor (Grafikkarte) und Tastatur anschließen, einschalten, beim Startbildschirm [F2]: Speicherkonfiguration zeigt SATA1 „Nicht vorhanden“, die Ports sind aktiviert, Modus AHCI. Befund ins Ticket. "
	s += "[Esc], herunterfahren, Netzstecker ziehen, ESD-Armband, Glas-Seitenteil ab. Nahansicht [F]: Das SATA-Datenkabel ist geknickt, die Rastnase abgebrochen. Kabel abziehen, neues aus der Schublade „Kabel“ anstecken. "
	s += "Gehäuse schließen, starten: Das UEFI zeigt die HDD an SATA1, am Desktop ist D: wieder da. Herunterfahren. Platte und BIOS-Einstellungen waren in Ordnung. Ticket wahrheitsgemäß, Datensicherung empfehlen."
	return s
