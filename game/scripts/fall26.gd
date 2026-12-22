class_name Fall26
extends Fall13
## Auftrag 2.6: „Neuen PC zusammenbauen“ – Montageauftrag, kein Fehler. Frau Hoffmann hat einen
## Gaming-PC bestellt: Barebone (Gehäuse mit Netzteil und Mainboard Valtor B650 Pro) plus CPU,
## Kühler, RAM-Kit, NVMe-SSD und Grafikkarte im Kundenkarton. Komplettmontage (Montage), erster
## Start, Speicherprofil laut Rechnung (DDR5-6000), Fenster OS vom Werkstatt-Stick installieren,
## Funktions- und Belastungstest, Kabelmanagement. Vergessene Handgriffe zeigen sich wie in den
## Reparaturfällen: ohne F_PANEL keine Reaktion, ohne EPS Kurzstart, ohne 12V-2x6 VGA-Signalton,
## Lüfter an CHA_FAN = „CPU Fan Error!“, ohne Paste Überhitzung im Belastungstest.
## Keine Koordinaten außer dem Kartonplatz auf der Werkbank (lokal zur Werkbank).

const LASTTEST_DAUER := 600.0   ## s Spielzeit Belastungstest
const LASTTEST_MAX := 80.0      ## °C, Höchstwert im Belastungstest
const KARTON_PLATZ := Vector3(-0.62, 0.0, 0.12)   ## lokal zur Werkbank, auf der Matte

const FRAGEN_26 := [
	{"id": "zweck", "frage": "Wofür werden Sie den PC hauptsächlich nutzen?",
		"antwort": "Zum Spielen und für Videoschnitt. Er soll leise sein und lange halten.",
		"notiz": "Dauerlast (Spiele, Videoschnitt): Belastungstest gehört zur Abnahme, Kabelmanagement für die Luftführung."},
	{"id": "teile", "frage": "Was gehört alles zum Auftrag?",
		"antwort": "Alles aus Ihrem Angebot: das Barebone mit Netzteil und Valtor-Mainboard, Prozessor, Kühler, zwei Riegel DDR5-6000, eine 1-TB-SSD und die Nordlicht GX 7700.",
		"notiz": "Laut Rechnung DDR5-6000: Ohne Speicherprofil (XMP/EXPO) im UEFI laufen die Riegel nur mit 4800."},
	{"id": "os", "frage": "Soll das Betriebssystem gleich installiert werden?",
		"antwort": "Ja, bitte Fenster OS. Mein Benutzername soll „hoffmann“ sein.",
		"notiz": "Fenster OS vom Werkstatt-Stick installieren ([F12] Bootmenü, Werkzeugauswahl)."},
	{"id": "daten", "frage": "Gibt es Daten von einem alten Gerät zu übernehmen?",
		"antwort": "Nein, der PC ist komplett neu. Die Fotos liegen in der Cloud.",
		"notiz": "Keine Datenübernahme – das spart Zeit. Trotzdem nachfragen ist professionell."},
	# Fangfrage: Übertakten ohne Auftrag
	{"id": "oc", "falle": true, "frage": "Soll ich den Prozessor gleich übertakten, damit er schneller ist?",
		"antwort": "Hm ... wenn das sicher ist? Davon stand nichts im Angebot.",
		"notiz": "Falle: Übertakten ohne Auftrag kostet Stabilität und ggf. Garantie. Nur das Speicherprofil laut Rechnung einschalten."},
]

const ZEILEN_26 := [
	{"id": "fa", "text": "Auftrag: Montage Gaming-PC aus Barebone und Kundenteilen, Installation Fenster OS"},
	{"id": "esd", "text": "Arbeitsschutz: stromlos und mit ESD-Armband montiert"},
	{"id": "cpu", "text": "CPU eingesetzt (Pin 1 ausgerichtet), Wärmeleitpaste, Kühler montiert, Lüfter an CPU_FAN"},
	{"id": "ram", "text": "RAM laut Handbuch in A2/B2, Speicherprofil XMP I (DDR5-6000) aktiviert"},
	{"id": "oc", "text": "CPU übertaktet (Multiplikator erhöht)"},
	{"id": "m2", "text": "NVMe-SSD 1 TB in M2_1 eingebaut"},
	{"id": "gpu", "text": "Grafikkarte in PCIe-x16, 12V-2x6 eingerastet, EPS und Frontpanel angeschlossen"},
	{"id": "netzteil", "text": "Netzteil getauscht"},
	{"id": "kabel", "text": "Kabelmanagement: Kabel gebündelt und hinter dem Tray geführt"},
	{"id": "os", "text": "Fenster OS installiert, Benutzer hoffmann eingerichtet"},
	{"id": "test1", "text": "Funktionstest: Kaltstart 1× kurz, Bild über Grafikkarte, OS-Start, heruntergefahren, Gehäuse verschlossen"},
	{"id": "last", "text": "Belastungstest: 10 min Volllast, CPU unter 80 °C"},
	{"id": "kunde", "text": "Kundin eingewiesen, Teileliste und Rechnung übergeben"},
]

var montage: Montage
var karton: Kundenkarton
var last_ok := false
var ueberhitzt := false


func _init() -> void:
	last_line = "Guten Tag! Hier ist das Barebone, die restlichen Teile sind im Karton. Bauen Sie mir daraus bitte meinen neuen PC?"


func auftrag_id() -> String:
	return "2.6"


func titel() -> String:
	return "Auftrag 2.6: „Neuen PC zusammenbauen“"


func richtzeit() -> float:
	return 7200.0


func fragen() -> Array:
	return FRAGEN_26


func ticket_zeilen() -> Array:
	return ZEILEN_26


func ticket_nr() -> String:
	return "#20261222-06"


func kunde() -> Dictionary:
	return {"name": "Frau Hoffmann", "kuerzel": "JH", "rolle": "Privatkundin · Montageauftrag",
		"info": "Frau Hoffmann, Privatkundin. Hat einen Gaming-PC zur Montage bestellt (Barebone + Teile).", "farbe": Color(0.55, 0.35, 0.5)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "hoffmann"
	pc.temperatur_alarm.connect(_on_temperatur_alarm)
	return pc


## Barebone: Netzteil und Mainboard verbaut, alles andere im Karton. Kaltgerätekabel liegt bei.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	var g := pc as GamingPC
	montage = Montage.new()
	g.interior.add_child(montage)
	montage.baue(g)
	g.montage = montage
	g.bios_seite = "main"
	montage.barebone()


func place_pc(b) -> void:
	super(b)
	if karton == null:
		karton = Kundenkarton.new(montage)
		b.add_child(karton)
		karton.position = KARTON_PLATZ + Vector3(0, Workbench.TOP, 0)


func _on_temperatur_alarm(grad: float) -> void:
	if grad >= 95.0 and not ueberhitzt:
		ueberhitzt = true
		log_event("Überhitzung im Belastungstest: CPU %d °C" % roundi(grad))


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = montage.komplett()


func _process(delta: float) -> void:
	super(delta)
	var pc = Game.pc
	if finished or not pc is GamingPC or last_ok:
		return
	if pc.last and pc.kuehlung_ok() and pc.last_zeit >= LASTTEST_DAUER and pc.max_temp_last < LASTTEST_MAX:
		last_ok = true
		log_event("Belastungstest bestanden: %s unter Last, max. %d °C" % [mmss(pc.last_zeit), roundi(pc.max_temp_last)])
		Game.msg("Belastungstest: 10 min Volllast, höchstens %d °C. Der neue PC läuft stabil." % roundi(pc.max_temp_last))


func _offen_liste() -> Array:
	var pc: GamingPC = Game.pc
	var o: Array = []
	if not montage.cpu:
		o.append("CPU einsetzen")
	if pc.wlp != "neu":
		o.append("Wärmeleitpaste")
	if not pc.kuehler_montiert:
		o.append("Kühler montieren")
	if not pc.cpu_luefter.am_cpu_fan():
		o.append("Lüfterkabel an CPU_FAN")
	if montage.ram_gesteckt.size() < 2:
		o.append("RAM in A2/B2")
	if not montage.nvme:
		o.append("NVMe-SSD")
	if not montage.gpu:
		o.append("Grafikkarte")
	if not pc.gpu_strom.sitzt:
		o.append("12V-2x6")
	if not pc.eps_sitzt:
		o.append("EPS")
	if not montage.frontpanel:
		o.append("Frontpanel")
	return o


func _objective() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var o := _offen_liste()
	if not o.is_empty():
		if not pc.side_open:
			return "Montage: ESD-Armband anlegen, Glas-Seitenteil abnehmen, Teile aus dem Kundenkarton einbauen."
		return "Montage offen: %s." % ", ".join(o)
	if pc.side_open:
		return "Montage fertig. Gehäuse schließen, Netz und Monitor an die Grafikkarte, erster Start."
	if not pc.speicher.nvme_os:
		return "Fenster OS vom Werkstatt-Stick installieren: Stick einstecken, [F12] Bootmenü. Vorher im UEFI [F2] das Speicherprofil prüfen."
	if not last_ok:
		return "Abnahme: Belastungstest im Startmenü, 10 min. Dann herunterfahren, dokumentieren [N], übergeben."
	return "Teste das Gerät, dokumentiere im Ticket [N] und übergib es der Kundin."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var o := _offen_liste()
	if not o.is_empty():
		if not pc.side_open:
			if pc.has_power():
				return "Montiert wird stromlos: Kaltgerätekabel aus der Steckdose. ESD-Armband anlegen, dann das Glas-Seitenteil abnehmen."
			return "Leg das ESD-Armband an [E] und nimm das Glas-Seitenteil ab. Die Teile liegen im Kundenkarton neben dem PC."
		match o[0]:
			"CPU einsetzen":
				return "Nimm die CPU aus dem Karton und setz sie in den Sockel: goldenes Dreieck auf das Dreieck am Rahmen, ohne Druck."
			"Wärmeleitpaste":
				return "Vor dem Kühler: Wärmeleitpaste (Schublade „Kleinteile“) erbsengroß auf die CPU."
			"Kühler montieren":
				return "Der Kühler steht neben dem PC. Neue Kühler haben eine Schutzfolie auf der Bodenplatte: erst abziehen [R], dann [E] montieren, Schrauben über Kreuz."
			"Lüfterkabel an CPU_FAN":
				return "Das Lüfterkabel am Kühler gehört an CPU_FAN – nur dort überwacht das UEFI die Drehzahl."
			"RAM in A2/B2":
				return "Zwei Riegel: laut Handbuch in A2 und B2 (Dual-Channel). Kerbe ausrichten, eindrücken, bis beide Klammern klicken."
			"NVMe-SSD":
				return "Die M.2-SSD kommt in M2_1 unter der CPU: schräg einstecken, flach drücken, verschrauben."
			"Grafikkarte":
				return "Grafikkarte in den oberen PCIe-x16-Steckplatz, an der Slotblende verschrauben (Schraubendreher)."
		return "Noch offen: %s. Prüf die Stecker in der Nahansicht [F]." % ", ".join(o)
	if pc.side_open:
		return "Gehäuse schließen, Kaltgerätekabel einstecken, Monitor an die Grafikkarte, Power-Taste."
	if not pc.speicher.nvme_os:
		if not pc.cmos.xmp:
			return "Im POST [F2] drücken: Speicherprofil XMP I (DDR5-6000) laut Rechnung einschalten, [F10] speichern."
		return "Boot-Stick (Schublade „Peripherie“) einstecken, im POST [F12], Start vom Stick, „Fenster OS Setup“ wählen."
	if not last_ok:
		return "Für Spiele und Videoschnitt: Belastungstest im Startmenü 10 min laufen lassen ([Z] Zeitraffer)."
	return super()


func inform() -> void:
	informed = true
	add_time(60)
	last_line = "Wow, der ist ja richtig ordentlich verkabelt! Und das Speicherprofil ist auch schon an? Super, danke für die Erklärung."
	log_event("Kundin eingewiesen")
	talk_customer()


func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var pc: GamingPC = Game.pc
	match id:
		"fa":
			return true
		"esd":
			return case_opened and esd_ok and strom_ok
		"cpu":
			return montage.cpu and pc.wlp == "neu" and pc.kuehler_montiert and pc.cpu_luefter.am_cpu_fan()
		"ram":
			return montage.ram_gesteckt.size() == 2 and pc.cmos.xmp
		"m2":
			return montage.nvme
		"gpu":
			return montage.gpu and pc.gpu_strom.sitzt and pc.eps_sitzt and montage.frontpanel
		"kabel":
			return montage.kabel_gebunden
		"os":
			return pc.speicher.nvme_os
		"test1":
			return good >= 1 and not pc.side_open
		"last":
			return last_ok
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var pc: GamingPC = Game.pc
	var good := 0
	for c in cycles:
		if c.get("nach_reparatur", false) and c["with_image"] and c["clean"]:
			good += 1
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var zu: bool = not pc.side_open
	var doc_core: bool = doc.get("fa", false) and doc.get("cpu", false) and doc.get("m2", false) and doc.get("gpu", false) and doc.get("os", false)
	var in_time := game_time <= richtzeit()
	var sicher: bool = case_opened and esd_ok and strom_ok
	var bronze: bool = montage.komplett() and pc.speicher.nvme_os
	var silver: bool = bronze and good >= 1 and zu and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var extra: bool = sicher and pc.cmos.xmp and montage.kabel_gebunden and last_ok and doc.get("last", false) and doc.get("ram", false) and doc.get("kabel", false)
	var gold: bool = silver and extra and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[montage.komplett(), "Montage komplett: CPU, Paste, Kühler an CPU_FAN, RAM A2/B2, NVMe, Grafikkarte, EPS, 12V-2x6, Frontpanel"],
		[pc.speicher.nvme_os, "Fenster OS installiert"],
		[good >= 1, "Kaltstart mit Bild, OS-Start beobachtet, ordnungsgemäß heruntergefahren"],
		[zu, "Gehäuse wieder verschlossen"],
		[doc_core, "Ticket: Auftrag, Montage und Installation dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[sicher, "Sonderleistung: stromlos und mit ESD-Armband montiert"],
		[pc.cmos.xmp and doc.get("ram", false), "Sonderleistung: Speicherprofil laut Rechnung (DDR5-6000) aktiviert und dokumentiert"],
		[montage.kabel_gebunden and doc.get("kabel", false), "Sonderleistung: Kabelmanagement"],
		[last_ok and doc.get("last", false), "Sonderleistung: 10 min Belastungstest unter 80 °C"],
		[informed, "Kundin eingewiesen"],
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


func _text_behoben() -> String:
	return "Montage komplett, Fenster OS installiert"


func _idealer_weg() -> String:
	var s := "Fragen stellen: Nutzung (Spiele, Videoschnitt), Teile laut Rechnung (DDR5-6000), OS und Benutzername. Nicht übertakten. "
	s += "Stromlos und mit ESD-Armband: Glas-Seitenteil ab. CPU einsetzen (Dreieck an Dreieck, ohne Druck, Hebel zu), Wärmeleitpaste erbsengroß, Kühler über Kreuz verschrauben, Lüfterkabel an CPU_FAN. "
	s += "RAM in A2 und B2, NVMe-SSD in M2_1, Grafikkarte in den oberen PCIe-x16-Steckplatz und verschrauben. EPS 4+4, 12V-2x6 bis zum Klick, Frontpanel an F_PANEL laut Handbuch. Kabel mit Kabelbindern hinter dem Tray bündeln. "
	s += "Gehäuse zu, Monitor an die Grafikkarte, erster Start: [F2] ins UEFI, XMP I einschalten, [F10]. Boot-Stick, [F12], „Fenster OS Setup“, Laufwerk 0 wählen. "
	s += "Nach der Installation: Desktop prüfen, 10 min Belastungstest (unter 80 °C), ordnungsgemäß herunterfahren. Ticket wahrheitsgemäß, Kundin einweisen, übergeben."
	return s
