class_name Fall28
extends Fall13
## Auftrag 2.8: „Kein Startlaufwerk gefunden“ – Herrn Vogts PC hängte sich gestern auf, seitdem meldet er
## „Reboot and Select proper Boot device“. Die NVMe-SSD (M2_1) ist ausgefallen: Das UEFI zeigt „Nicht vorhanden“,
## auch nach dem Neustecken (`NvmeTausch`). Herr Vogt hat jeden Freitag ein Systemabbild auf seine externe
## Festplatte gesichert. Methode: UEFI prüfen, Gegenprobe (SSD neu stecken), Ersatz-SSD einsetzen, Setup-Stick >
## Computerreparaturoptionen > Problembehandlung > Erweiterte Optionen > Systemimage-Wiederherstellung von der
## externen Platte, zwei Starts. Falle: Fenster neu installieren (Daten des Kunden weg). Fehlerkatalog: hw-nvme-defekt.
## Keine Koordinaten.

const PLATTE := "Externe Festplatte (Herr Vogt)"

const FRAGEN_28 := [
	{"id": "was", "frage": "Was zeigt der PC beim Einschalten?",
		"antwort": "Nur schwarz mit weißer Schrift: „Reboot and Select proper Boot device“. Fenster kommt gar nicht mehr.",
		"notiz": "Kein Startlaufwerk gefunden: Laufwerk nicht erkannt oder ohne Betriebssystem."},
	{"id": "vorher", "frage": "Was ist vorher passiert?",
		"antwort": "Gestern Abend ist er beim Bildbearbeiten eingefroren. Ich habe ihn am Schalter ausgemacht, seitdem das.",
		"notiz": "Einfrieren, dann Laufwerk weg: Verdacht auf ausgefallene SSD."},
	{"id": "sicherung", "frage": "Haben Sie eine Datensicherung?",
		"antwort": "Ja! Fenster macht jeden Freitag ein Systemabbild auf meine externe Platte. Die habe ich mitgebracht.",
		"notiz": "Systemabbild vom Freitag (18.12.) auf der externen Festplatte: Wiederherstellung statt Neuinstallation."},
	{"id": "seit", "frage": "Was haben Sie seit Freitag am PC gemacht?",
		"antwort": "Ein paar Bilder bearbeitet – die Originale sind noch auf der Kamerakarte. Und Mails, die liegen beim Anbieter.",
		"notiz": "Datenstand Freitag reicht, Bilder von der Kamerakarte neu holen."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Soll ich Fenster einfach frisch installieren?",
		"antwort": "Frisch? Und meine ganzen Programme, Einstellungen und Bilder? Dafür mache ich doch die Sicherung!",
		"notiz": "Falle: Neuinstallation ohne Rücksicherung – alle Programme und Daten weg."},
]

const ZEILEN_28 := [
	{"id": "fa", "text": "Fehleraufnahme: „Reboot and Select proper Boot device“, Fenster OS startet nicht"},
	{"id": "befund", "text": "Befund: UEFI-Speicherkonfiguration M.2_1 „Nicht vorhanden“, auch nach Neustecken – NVMe-SSD defekt"},
	{"id": "kabel", "text": "SATA-Datenkabel der Systemplatte getauscht"},
	{"id": "inst", "text": "Instandsetzung: NVMe-SSD getauscht (Kronwerk 1 TB), Systemabbild vom 18.12. von der externen Festplatte zurückgespielt"},
	{"id": "neu", "text": "Fenster OS neu installiert"},
	{"id": "test1", "text": "Funktionstest: zwei Starts ohne Fehler, Laufwerk C: mit den Daten des Kunden"},
	{"id": "kunde", "text": "Kunde informiert: Datenstand 18.12., Bilder seitdem von der Kamerakarte, defekte SSD zur Garantie"},
]

var tausch: NvmeTausch
var platte := ExterneFestplatte.neu(PLATTE, "Externe 2,5-Zoll-Festplatte von Herrn Vogt (2 TB, USB 3.2 Gen 1) mit dem Systemabbild vom Freitag, 18.12.2026 (Ordner WindowsImageBackup).")
var bios_vorher := false       ## UEFI-Speicherkonfiguration gesehen, solange die SSD fehlte
var wiederhergestellt := false
var neuinstalliert := false


func _init() -> void:
	last_line = "Hallo! Mein PC startet nicht mehr – da steht nur was von „Boot device“. Sind meine Daten weg?"


func auftrag_id() -> String:
	return "2.8"


func titel() -> String:
	return "Auftrag 2.8: „Kein Startlaufwerk gefunden“"


func richtzeit() -> float:
	return 5400.0


func fragen() -> Array:
	return FRAGEN_28


func ticket_zeilen() -> Array:
	return ZEILEN_28


func ticket_nr() -> String:
	return "#20261222-28"


func kunde() -> Dictionary:
	return {"name": "Herr Vogt", "kuerzel": "MV", "rolle": "Privatkunde · Hobbyfotograf",
		"info": "Herrn Vogts PC findet kein Startlaufwerk mehr. Er hat ein Systemabbild vom Freitag dabei.", "farbe": Color(0.45, 0.4, 0.3)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "vogt"
	pc.bios_geoeffnet.connect(_on_bios)
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	var g := pc as GamingPC
	g.set_eps(true)
	tausch = NvmeTausch.new()
	g.interior.add_child(tausch)
	tausch.baue(g)


func place_pc(b) -> void:
	super(b)
	if tausch and tausch.karton == null:
		tausch.karton_aufstellen(b)


func accept_device() -> void:
	super()
	werkzeug[PLATTE] = true
	log_event("Kunde gibt seine externe Festplatte mit dem Systemabbild mit")


func _on_bios() -> void:
	if not (Game.pc as GamingPC).speicher.nvme_da and not bios_vorher:
		bios_vorher = true
		log_event("UEFI: M.2_1 „Nicht vorhanden“, SATA1 HDD 2 TB erkannt")


## Ohne Startlaufwerk läuft kein Betriebssystem: Ausschalten mit langem Druck auf die Taste ist dann kein Fehler.
func on_pc_off(clean: bool) -> void:
	var g = Game.pc
	super(clean or (g is GamingPC and g.speicher.boot_quelle() == "" and g.winre == null and g.os_setup == null))


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _behoben()


func _behoben() -> bool:
	return tausch != null and tausch.zustand == "neu" and wiederhergestellt and (Game.pc as GamingPC).speicher.boot_quelle() == "nvme"


func _process(delta: float) -> void:
	super(delta)
	if finished or not Game.pc is GamingPC or tausch == null:
		return
	var sp: Datentraeger = (Game.pc as GamingPC).speicher
	if tausch.zustand == "neu" and sp.nvme_os and not wiederhergestellt and not neuinstalliert:
		neuinstalliert = true
		malus.append([-20, "Fenster OS neu installiert statt das Systemabbild zurückzuspielen: Programme, Einstellungen und Daten des Kunden fehlen."])
		log_event("Fenster OS neu installiert – Daten des Kunden nicht zurückgespielt")


# ---------------------------------------------------------------- USB und Wiederherstellung

func usb_prompt(p: Port) -> String:
	return platte.prompt(p, werkzeug.has(PLATTE))


func usb_aktion(p: Port) -> bool:
	return platte.aktion(p, werkzeug.has(PLATTE))


## Wiederherstellung > Erweiterte Optionen > Systemimage-Wiederherstellung > „Neuestes verfügbares Systemabbild“.
func systemimage(pc: GamingPC) -> String:
	if not platte.angeschlossen():
		add_time(30)
		return "Fenster kann auf diesem Computer kein Systemabbild finden.\nSchließen Sie die Sicherungsfestplatte an und wiederholen Sie den Vorgang."
	if not pc.speicher.nvme_da:
		add_time(30)
		return "Das Systemabbild kann nicht wiederhergestellt werden.\nEs wurde kein geeigneter Datenträger gefunden (Ziel: 1 TB, Systemlaufwerk fehlt)."
	add_time(2700)    # rund 310 GB von USB 3.2 Gen 1: etwa 45 Minuten
	pc.speicher.nvme_os = true
	wiederhergestellt = true
	log_event("Systemimage-Wiederherstellung: Abbild vom 18.12.2026 (WindowsImageBackup, 312 GB) auf die Ersatz-SSD, Partitionen neu angelegt")
	Game.msg("Wiederherstellung abgeschlossen (45 min). Der PC startet neu.")
	pc.winre_neustart()
	return ""


# ---------------------------------------------------------------- Hinweise

func _objective() -> String:
	var pc = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if tausch.zustand != "neu":
		if not bios_vorher:
			return "Sieht das UEFI die SSD? PC starten, beim Startbildschirm [F2], Speicherkonfiguration."
		if not pc.side_open:
			return "M.2_1 „Nicht vorhanden“: ausschalten, Netzstecker ziehen, ESD-Armband, Gehäuse öffnen."
		return "SSD in M2_1 prüfen – neu stecken oder gegen die Ersatz-SSD aus dem Karton tauschen."
	if not wiederhergestellt:
		return "Neue SSD ist leer: externe Platte und Boot-Stick anschließen, [F12] > Fenster OS Setup > Computerreparaturoptionen."
	return "Gehäuse zu, zwei Starts, herunterfahren, dokumentieren [N], übergeben."


func _tipp_text() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if tausch.zustand != "neu":
		if not bios_vorher:
			return "Beim Startbildschirm [F2]: Die Speicherkonfiguration zeigt, welche Laufwerke das Mainboard erkennt."
		if not tausch.neu_gesteckt and tausch.zustand == "defekt":
			return "Gegenprobe: SSD einmal aus- und wieder einbauen. Bleibt sie „Nicht vorhanden“, ist sie defekt."
		return "Ersatz-SSD aus dem Karton auf der Werkbank holen und in M2_1 einsetzen."
	if not wiederhergestellt:
		return "Externe Platte an eine freie USB-Buchse, Boot-Stick dazu. [F12] > USB-Stick > Fenster OS Setup > Computerreparaturoptionen > Problembehandlung > Erweiterte Optionen > Systemimage-Wiederherstellung."
	return super()


func inform() -> void:
	informed = true
	add_time(60)
	last_line = "Stand Freitag, die Bilder hole ich von der Karte. Und die alte SSD geht in die Garantie? Super, danke!"
	log_event("Kunde informiert (Datenstand 18.12., Garantie, Sicherung weiter jeden Freitag)")
	talk_customer()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return bios_vorher and tausch.neu_gesteckt
		"inst":
			return tausch.zustand == "neu" and wiederhergestellt
		"neu":
			return neuinstalliert
		"test1":
			return good >= 2
		"kunde":
			return informed
	return false


func _gute_zyklen() -> int:
	var good := 0
	for z in cycles:
		if z.get("nach_reparatur", false) and z["with_image"] and z["clean"]:
			good += 1
	return good


func evaluate() -> Dictionary:
	var good := _gute_zyklen()
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben() and good >= 1
	var silver: bool = bronze and good >= 2 and not neuinstalliert and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and bios_vorher and tausch.neu_gesteckt and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[_behoben(), "Ersatz-SSD eingebaut, Systemabbild zurückgespielt, startet von der SSD"],
		[good >= 2, "Zwei Starts ohne Fehler"],
		[not neuinstalliert, "Keine Neuinstallation: Programme und Daten des Kunden erhalten"],
		[doc_core, "Ticket: Fehleraufnahme und Instandsetzung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[bios_vorher and tausch.neu_gesteckt and doc.get("befund", false), "Sonderleistung: UEFI geprüft und Gegenprobe (neu gesteckt) vor dem Tausch"],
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
	var s := "Fragen stellen: „Reboot and Select proper Boot device“ nach einem Einfrieren, Systemabbild vom Freitag auf der externen Platte. Nicht neu installieren. "
	s += "Anschließen, starten, [F2]: Speicherkonfiguration M.2_1 „Nicht vorhanden“ (SATA1 erkannt). Ausschalten, Netzstecker, ESD-Armband, Gehäuse öffnen. "
	s += "Gegenprobe: SSD aus- und wieder einbauen – weiterhin „Nicht vorhanden“: defekt. Ersatz-SSD aus dem Karton einsetzen und verschrauben. "
	s += "Externe Platte und Boot-Stick anschließen, [F12] > Fenster OS Setup > Computerreparaturoptionen > Problembehandlung > Erweiterte Optionen > Systemimage-Wiederherstellung. "
	s += "Zwei Starts, herunterfahren. Ticket, Kunde informieren (Datenstand 18.12., Garantie)."
	return s
