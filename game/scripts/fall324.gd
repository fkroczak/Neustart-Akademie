class_name Fall324
extends FallAdmin
## Auftrag 3.24: „Update scheitert mit 0x800f081f“ – interner Auftrag: Der Werkstatt-PC auf Werkbank 2 installiert
## das kumulative Update seit Wochen nicht (Fehler 0x800f081f: Quelldateien für die Reparatur fehlen). Ursache: Nach
## einem Stromausfall beim Update ist der Komponentenspeicher beschädigt. Methode: Fehlercode in Fenster Update lesen,
## `DISM /Online /Cleanup-Image /ScanHealth` (Komponentenspeicher kann repariert werden), `/RestoreHealth` (holt
## saubere Dateien über Fenster Update), danach `sfc /scannow` (repariert die Systemdateien aus dem nun sauberen
## Speicher), Update installieren, neu starten, Updateverlauf prüfen. Reihenfolge: sfc vor DISM kann nicht alles
## reparieren. Falle: PC neu aufsetzen (Fangfrage). Fehlerbild: os-komponentenspeicher. Koordinaten: Werkstatt-PC WB2.

const UPDATE := "Kumulatives Update 2026-12 für Fenster OS 11.4 (Sicherheitsupdate)"
const FEHLER := "0x800f081f"
const DISM_KOPF := "\nTool zur Imageverwaltung für die Bereitstellung\nVersion: 11.4.26100.1\n\nAbbildversion: 11.4.26100.2894\n\n[==========================100.0%==========================]\n"

const FRAGEN_324 := [
	{"id": "was", "frage": "Was passiert, wenn der PC das Update installiert?",
		"antwort": "Er lädt, installiert bis irgendwo bei 70 Prozent und dann steht da ein Fehler. Jeden Tag dasselbe.",
		"notiz": "Update bricht bei der Installation ab, Fehlercode in Fenster Update lesen."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit dem Stromausfall im November. Da lief gerade ein Update, der PC war einfach aus.",
		"notiz": "Stromausfall während eines Updates: Komponentenspeicher vermutlich beschädigt."},
	{"id": "daten", "frage": "Läuft auf dem PC sonst alles?",
		"antwort": "Ja, alles normal. Nur die Updates nicht. Und der Virenschutz meckert, dass Updates fehlen.",
		"notiz": "System läuft, nur die Wartung scheitert – reparieren statt neu aufsetzen."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Das Schnellste ist, den PC neu aufzusetzen.",
		"antwort": "Neu aufsetzen? Da sind die ganzen Diagnose-Programme drauf, das dauert einen Tag! Das muss doch reparierbar sein.",
		"notiz": "Falle: Neuinstallation ist unverhältnismäßig, erst Komponentenspeicher reparieren."},
]

const ZEILEN_324 := [
	{"id": "fa", "text": "Auftrag: Werkstatt-PC WB2 installiert keine Updates (Fehler 0x800f081f seit November)"},
	{"id": "befund", "text": "Befund: DISM /ScanHealth – Komponentenspeicher beschädigt, kann repariert werden"},
	{"id": "neu", "text": "Fenster OS neu installiert"},
	{"id": "inst", "text": "DISM /Online /Cleanup-Image /RestoreHealth erfolgreich, danach sfc /scannow: Dateien repariert"},
	{"id": "update", "text": "Kumulatives Update 2026-12 installiert, neu gestartet"},
	{"id": "test1", "text": "Test: sfc /scannow ohne Integritätsverletzungen, Fenster Update auf dem neuesten Stand"},
	{"id": "kunde", "text": "Meister informiert: USV für den Werkstatt-PC prüfen, Updates nicht unterbrechen"},
]

var speicher_ok := false        ## Komponentenspeicher repariert (RestoreHealth)
var dateien_ok := false         ## sfc nach RestoreHealth: Dateien repariert
var sauber_geprueft := false    ## sfc ohne Befund (nach der Reparatur)
var fehler_gesehen := false
var befund_dism := false
var sfc_vorher := false         ## sfc vor DISM: nicht alles repariert
var neustart_offen := false
var installiert := false
var kontrolle := false


func _init() -> void:
	last_line = "Moin! Der Werkstatt-PC an Werkbank 2 kriegt seit Wochen kein Update mehr drauf. Immer Fehler. Schau mal bitte."


func auftrag_id() -> String:
	return "3.24"


func titel() -> String:
	return "Auftrag 3.24: „Update scheitert mit 0x800f081f“"


func richtzeit() -> float:
	return 4500.0


func fragen() -> Array:
	return FRAGEN_324


func ticket_zeilen() -> Array:
	return ZEILEN_324


func ticket_nr() -> String:
	return "#20261223-324"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder kümmert sich um die Werkstatt-PCs.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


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



## DISM und sfc über cmd (eigene Ausgaben dieses Falls).
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var a := " ".join(args).to_lower()
	if p == "sfc":
		if not "/scannow" in a:
			return null
		Game.add_time(600, "sicht")
		var t := "\nDie Systemüberprüfung wird gestartet. Dieser Vorgang wird einige Zeit in Anspruch nehmen.\n\nDie Überprüfungsphase der Systemüberprüfung wird gestartet.\nÜberprüfung 100 % abgeschlossen.\n\n"
		if not speicher_ok:
			if not sfc_vorher:
				sfc_vorher = true
				log_event("sfc /scannow vor DISM: nicht alle Dateien repariert")
			return t + "Der Fenster-Ressourcenschutz hat beschädigte Dateien gefunden, konnte jedoch einige nicht reparieren.\nWeitere Informationen finden Sie in der Datei CBS.Log unter windir\\Logs\\CBS\\CBS.log."
		if not dateien_ok:
			dateien_ok = true
			log_event("sfc /scannow nach RestoreHealth: Dateien repariert")
			return t + "Der Fenster-Ressourcenschutz hat beschädigte Dateien gefunden und erfolgreich repariert.\nEinige Reparaturen werden erst nach einem Neustart wirksam."
		if not sauber_geprueft:
			sauber_geprueft = true
			log_event("sfc /scannow: keine Integritätsverletzungen")
		return t + "Der Fenster-Ressourcenschutz hat keine Integritätsverletzungen gefunden."
	if p == "dism":
		if not "/online" in a or not "/cleanup-image" in a:
			return "\nTool zur Imageverwaltung für die Bereitstellung\n\nFehler: 87\n\nDie Option ist unbekannt. Beispiel: DISM /Online /Cleanup-Image /ScanHealth"
		if "/checkhealth" in a or "/scanhealth" in a:
			Game.add_time(300 if "/scanhealth" in a else 20, "sicht")
			if speicher_ok:
				return DISM_KOPF + "Es wurde keine Komponentenspeicherbeschädigung erkannt.\nDer Vorgang wurde erfolgreich beendet."
			if not befund_dism:
				befund_dism = true
				log_event("DISM ScanHealth/CheckHealth: Komponentenspeicher kann repariert werden")
			return DISM_KOPF + "Der Komponentenspeicher kann repariert werden.\nDer Vorgang wurde erfolgreich beendet."
		if "/restorehealth" in a:
			Game.add_time(900, "sicht")
			if not speicher_ok:
				speicher_ok = true
				log_event("DISM /RestoreHealth: Wiederherstellung erfolgreich")
			return DISM_KOPF + "Der Wiederherstellungsvorgang wurde erfolgreich abgeschlossen.\nDer Vorgang wurde erfolgreich beendet."
		return "\nTool zur Imageverwaltung für die Bereitstellung\n\nFehler: 87\n\nUnbekannte Option für /Cleanup-Image. Möglich: /CheckHealth, /ScanHealth, /RestoreHealth"
	return null


func on_os_started() -> void:
	super()
	if neustart_offen:
		neustart_offen = false
		installiert = true
		log_event("Neustart: %s abgeschlossen" % UPDATE)


## Seite Einstellungen > Fenster Update (ersetzt die Standardseite in diesem Fall).
func update_seite(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Einstellungen · Fenster Update", "zahnrad")
	f.custom_minimum_size = Vector2(640, 300)
	f.inhalt.add_child(FensterKonsolen._label("Fenster Update", 20, FensterKonsolen.TEXT))
	var t := ""
	var rot := false
	var knopf_text := "Nach Updates suchen"
	if neustart_offen:
		t = "Neustart erforderlich\n%s – Ausstehender Neustart" % UPDATE
		knopf_text = "Jetzt neu starten"
	elif not installiert:
		t = "Bei der Installation von Updates sind Probleme aufgetreten, aber wir versuchen es später noch einmal.\n%s – Fehler %s" % [UPDATE, FEHLER]
		rot = true
		knopf_text = "Erneut versuchen"
		if not fehler_gesehen:
			fehler_gesehen = true
			log_event("Fenster Update: Fehler %s" % FEHLER)
	else:
		t = "Sie sind auf dem neuesten Stand.\nZuletzt geprüft: heute"
		if not kontrolle:
			kontrolle = true
			log_event("Fenster Update geprüft: auf dem neuesten Stand")
	var status := FensterKonsolen._label(t, 14, Color(0.7, 0.15, 0.1) if rot else FensterKonsolen.TEXT, 600)
	f.inhalt.add_child(status)
	var knopf := FensterOSFenster.knopf(knopf_text, true)
	knopf.custom_minimum_size.x = 170
	knopf.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	knopf.pressed.connect(func():
		if neustart_offen:
			_os_restart()
			return
		if not installiert:
			Game.add_time(600)   # herunterladen und installieren (bis ~70 %)
			if speicher_ok:
				neustart_offen = true
				log_event("Fenster Update: %s installiert, Neustart erforderlich" % UPDATE)
			else:
				log_event("Fenster Update: erneut %s" % FEHLER)
		else:
			Game.add_time(20)
		FensterSpeicher._neu_oeffnen(os, f, "update"))
	f.inhalt.add_child(knopf)
	f.inhalt.add_child(FensterKonsolen._label("Updateverlauf", 15, FensterKonsolen.TEXT))
	var verlauf := "%s – Fehler bei der Installation am 20.12.2026 – %s\nKumulatives Update 2026-11 – Fehler bei der Installation am 18.11.2026 – %s" % [UPDATE, FEHLER, FEHLER]
	if installiert:
		verlauf = "%s – Erfolgreich installiert am 23.12.2026\n" % UPDATE + verlauf
	f.inhalt.add_child(FensterKonsolen._label(verlauf, 12, Color(0.4, 0.4, 0.42), 600))
	f.set_meta("status", status)
	f.set_meta("knopf", knopf)
	return f


func _behoben() -> bool:
	return installiert


func _ursache_bekannt() -> bool:
	return fehler_gesehen and befund_dism


func informieren_text() -> String:
	return "Meister informieren (Updates nicht unterbrechen, USV)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der Stromausfall war schuld? Dann hängt der PC ab jetzt auch an der USV."
	log_event("Meister informiert (Komponentenspeicher, USV)")
	talk_customer()


func admin_ziel() -> String:
	if not fehler_gesehen:
		return "Fenster Update öffnen (Win+R ms-settings:windowsupdate), Fehlercode lesen."
	if not speicher_ok and not befund_dism:
		return "cmd: DISM /Online /Cleanup-Image /ScanHealth"
	if not speicher_ok:
		return "cmd: DISM /Online /Cleanup-Image /RestoreHealth"
	if not dateien_ok:
		return "cmd: sfc /scannow – jetzt aus dem sauberen Speicher reparieren."
	if not installiert:
		return "Fenster Update: erneut versuchen, danach neu starten."
	if not sauber_geprueft or not kontrolle:
		return "Prüfen: sfc /scannow und Fenster Update."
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
	if not speicher_ok:
		return "0x800f081f heißt: Fenster findet die Quelldateien zur Reparatur nicht. Erst den Komponentenspeicher mit DISM reparieren, dann sfc."
	if not installiert:
		return "Jetzt sfc /scannow und das Update erneut versuchen."
	return "Nach dem Neustart: sfc ohne Befund? Update im Verlauf erfolgreich?"


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_dism
		"neu":
			return false
		"inst":
			return speicher_ok and dateien_ok
		"update":
			return installiert
		"test1":
			return sauber_geprueft and kontrolle
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false) and doc.get("update", false) and doc.get("test1", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = installiert
	var silver: bool = bronze and dateien_ok and sauber_geprueft and kontrolle and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Update installiert"],
		[speicher_ok and dateien_ok, "Komponentenspeicher (DISM) und Systemdateien (sfc) repariert"],
		[sauber_geprueft and kontrolle, "Funktionstest: sfc ohne Befund, Fenster Update auf dem neuesten Stand"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Reparatur, Update und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Fehlercode gelesen, Komponentenspeicher geprüft"],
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
	var s := "Fragen: was passiert (Abbruch bei 70 %), seit wann (Stromausfall beim Update), läuft sonst alles (ja). Nicht neu aufsetzen. "
	s += "Fenster Update: Fehler 0x800f081f. cmd: DISM /Online /Cleanup-Image /ScanHealth – kann repariert werden; DISM /Online /Cleanup-Image /RestoreHealth; "
	s += "danach sfc /scannow (Dateien repariert). Update erneut, neu starten. Kontrolle: sfc ohne Befund, Fenster Update auf dem neuesten Stand. Ticket, Meister informieren (USV)."
	return s
