class_name Fall310
extends Fall13
## Auftrag 3.10: „Updates gehen nicht mehr“ – Herr Brandl hat ein „Tuning-Programm“ (TurboTuner Pro) installiert,
## das beim Start den Dienst „Fenster Update“ auf Deaktiviert stellt, damit der PC „schneller“ wird. Seitdem meldet
## Fenster Update Fehler 0x80070422 (der Dienst ist deaktiviert), Sicherheitsupdates fehlen seit Wochen.
## Methode: Fehlercode lesen, services.msc: Starttyp Deaktiviert, Starttyp auf Manuell (Standard), Ursache entfernen
## (appwiz.cpl: TurboTuner Pro deinstallieren, sonst ist der Dienst nach dem nächsten Start wieder aus), Update
## installieren, neu starten, kontrollieren. Falle: PC zurücksetzen. Fehlerkatalog: os-update-dienst.
## Keine Koordinaten.

const DIENST := "Fenster Update"
const TUNER := ["TurboTuner Pro", "Turbotune Software", "02.11.2026", "48,6 MB"]
const UPDATE := "Kumulatives Update 2026-12 für Fenster OS 11.4 (Sicherheitsupdate)"
const FEHLER := "0x80070422"

const FRAGEN_310 := [
	{"id": "was", "frage": "Was genau zeigt der PC an?",
		"antwort": "Unten rechts kommt ständig „Ihr Gerät ist gefährdet, wichtige Updates fehlen“. Wenn ich auf Updates klicke, kommt ein Fehler.",
		"notiz": "Fenster Update scheitert, Sicherheitsupdates fehlen. Fehlercode in Fenster Update lesen."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit Anfang November ungefähr. Davor lief alles automatisch.",
		"notiz": "Seit Anfang November: Was wurde damals installiert oder verändert?"},
	{"id": "programme", "frage": "Haben Sie in der Zeit ein Programm installiert?",
		"antwort": "Ja, den TurboTuner Pro! Der macht den PC schneller, steht in der Werbung. Er schaltet unnötige Dienste ab.",
		"notiz": "„Tuning“-Programm schaltet Dienste ab, vermutlich auch Fenster Update. Ursache entfernen, sonst kommt der Fehler wieder."},
	# Fangfrage
	{"id": "reset", "falle": true, "frage": "Am einfachsten setze ich Fenster OS komplett zurück, okay?",
		"antwort": "Zurücksetzen? Dann sind alle meine Programme weg … das muss doch anders gehen.",
		"notiz": "Falle: Zurücksetzen ist unverhältnismäßig. Erst den Fehlercode lesen und die Ursache suchen."},
]

const ZEILEN_310 := [
	{"id": "fa", "text": "Fehleraufnahme: Fenster Update scheitert mit Fehler 0x80070422, Sicherheitsupdates fehlen seit November"},
	{"id": "befund", "text": "Befund: Dienst „Fenster Update“ Starttyp Deaktiviert, verursacht durch TurboTuner Pro"},
	{"id": "reset", "text": "Fenster OS zurückgesetzt"},
	{"id": "inst", "text": "Dienst „Fenster Update“ auf Starttyp Manuell (Standard), TurboTuner Pro deinstalliert"},
	{"id": "update", "text": "Kumulatives Update 2026-12 installiert, Neustart"},
	{"id": "test1", "text": "Funktionstest: nach Neustart Dienst nicht deaktiviert, Fenster Update „auf dem neuesten Stand“"},
	{"id": "kunde", "text": "Kunde informiert: keine „Tuning“-Programme, Updates nicht abschalten"},
]

var _eingetragen := false
var fehler_gesehen := false    ## 0x80070422 gelesen
var befund := false            ## Starttyp Deaktiviert in services.msc gesehen
var installiert := false
var neustart_offen := false
var kontrolle := false         ## nach dem Neustart „auf dem neuesten Stand“ gesehen
var wieder_aus := false        ## Tuner hat den Dienst nach einem Neustart erneut abgeschaltet


func _init() -> void:
	last_line = "Hallo! Mein PC sagt ständig, wichtige Updates fehlen. Aber installieren geht nicht."


func auftrag_id() -> String:
	return "3.10"


func titel() -> String:
	return "Auftrag 3.10: „Updates gehen nicht mehr“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_310


func ticket_zeilen() -> Array:
	return ZEILEN_310


func ticket_nr() -> String:
	return "#20261222-310"


func kunde() -> Dictionary:
	return {"name": "Herr Brandl", "kuerzel": "KB", "rolle": "Privatkunde · PC",
		"info": "Herr Brandl, Privatkunde. Fenster Update funktioniert seit Wochen nicht mehr.", "farbe": Color(0.45, 0.4, 0.3)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "brandl"
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	(pc as GamingPC).set_eps(true)


func _os() -> FensterOS:
	return Game.hud.bildschirm.os if Game.hud and Game.hud.bildschirm else null


func _dienst() -> Array:
	var os := _os()
	if os:
		for d in os.dienste:
			if d[0] == DIENST:
				return d
	return []


func _tuner_da() -> bool:
	var os := _os()
	return os != null and os.programme.any(func(p): return p[0] == TUNER[0])


func _deaktiviert() -> bool:
	var d := _dienst()
	return not d.is_empty() and d[3] == "Deaktiviert"


func _eintragen() -> void:
	var os := _os()
	if _eingetragen or os == null:
		return
	_eingetragen = true
	if not _tuner_da():
		os.programme.append(TUNER.duplicate())
	var d := _dienst()
	d[2] = ""
	d[3] = "Deaktiviert"


func _exit_tree() -> void:
	var os := _os()
	if os == null:
		return
	os.programme = os.programme.filter(func(p): return p[0] != TUNER[0])
	var d := _dienst()
	if not d.is_empty():
		d[2] = ""
		d[3] = "Manuell"


func _process(delta: float) -> void:
	super(delta)
	if not finished:
		_eintragen()


func on_post_start() -> void:
	super()
	if neustart_offen:
		neustart_offen = false
		installiert = true
		log_event("Neustart: %s abgeschlossen" % UPDATE)
	cur["nach_update"] = installiert
	if _tuner_da() and _eingetragen and not _deaktiviert():
		var d := _dienst()
		d[2] = ""
		d[3] = "Deaktiviert"
		wieder_aus = true
		log_event("TurboTuner Pro beim Start: Dienst „Fenster Update“ wieder deaktiviert")


# ---------------------------------------------------------------- Fall-Hooks aus Fenster OS

func dienste_gelesen() -> void:
	if _deaktiviert() and not befund:
		befund = true
		log_event("services.msc: Fenster Update – Starttyp Deaktiviert")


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
	elif _deaktiviert():
		t = "Bei der Installation von Updates sind Probleme aufgetreten, aber wir versuchen es später noch einmal.\n%s – Fehler %s" % [UPDATE, FEHLER]
		rot = true
		knopf_text = "Erneut versuchen"
		if not fehler_gesehen:
			fehler_gesehen = true
			log_event("Fenster Update: Fehler %s (Dienst deaktiviert)" % FEHLER)
	elif not installiert:
		t = "Updates verfügbar\n%s – Download und Installation ausstehend" % UPDATE
		knopf_text = "Jetzt installieren"
	else:
		t = "Sie sind auf dem neuesten Stand.\nZuletzt geprüft: heute"
		if not kontrolle and not neustart_offen:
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
		if _deaktiviert():
			add_time(20)
			FensterSpeicher._neu_oeffnen(os, f, "update")
			return
		if not installiert:
			add_time(600)   # herunterladen und installieren
			neustart_offen = true
			log_event("Fenster Update: %s installiert, Neustart erforderlich" % UPDATE)
		else:
			add_time(20)
		FensterSpeicher._neu_oeffnen(os, f, "update"))
	f.inhalt.add_child(knopf)
	f.inhalt.add_child(FensterKonsolen._label("Updateverlauf", 15, FensterKonsolen.TEXT))
	var verlauf := "%s – Fehler bei der Installation am 20.12.2026 – %s\nKumulatives Update 2026-11 – Fehler bei der Installation am 15.11.2026 – %s" % [UPDATE, FEHLER, FEHLER]
	if installiert:
		verlauf = "%s – Erfolgreich installiert am 22.12.2026\n" % UPDATE + verlauf
	f.inhalt.add_child(FensterKonsolen._label(verlauf, 12, Color(0.4, 0.4, 0.42), 600))
	f.set_meta("status", status)
	f.set_meta("knopf", knopf)
	return f


func _behoben() -> bool:
	return installiert


func _good() -> int:
	var good := 0
	for c in cycles:
		if c.get("nach_update", false) and c["with_image"] and c["clean"]:
			good += 1
	return good


func _objective() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if Game.pc.state == OfficePC.S.OFF and not ever_powered:
		return "Anschließen, starten, Fenster Update öffnen (Win+R ms-settings:windowsupdate): Welcher Fehler?"
	if _deaktiviert() and not befund:
		return "Fehler 0x80070422: Dienst prüfen (Win+R services.msc)."
	if _deaktiviert():
		return "Dienst „Fenster Update“: Starttyp auf Manuell – und die Ursache suchen (appwiz.cpl)."
	if not installiert and not neustart_offen:
		return "Fenster Update: Update installieren."
	if neustart_offen:
		return "Neu starten, damit das Update abgeschlossen wird."
	if not kontrolle:
		return "Nach dem Neustart: Fenster Update „auf dem neuesten Stand“? Dienst noch aktiv?"
	return "Herunterfahren, dokumentieren [N], dem Kunden übergeben."


func _tipp_text() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if _deaktiviert() and not fehler_gesehen:
		return "Win+R > ms-settings:windowsupdate: Den Fehlercode lesen. 0x80070422 heißt: Der Update-Dienst ist deaktiviert."
	if _deaktiviert() and not befund:
		return "Win+R > services.msc: Wie steht der Starttyp von „Fenster Update“?"
	if _deaktiviert():
		return "Dienst markieren, „Starttyp …“: Manuell (Standard). Wer hat ihn abgeschaltet? Programme und Features (appwiz.cpl) ansehen."
	if _tuner_da():
		return "Der TurboTuner schaltet den Dienst beim nächsten Start wieder ab. Über appwiz.cpl deinstallieren."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Das „Tuning“ hat also die Updates abgeschaltet? Dann lieber langsam und sicher. Danke!"
	log_event("Kunde informiert (Tuning-Programm, Updates)")
	talk_customer()


func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	match id:
		"fa":
			return fehler_gesehen
		"befund":
			return befund
		"reset":
			return false
		"inst":
			return not _deaktiviert() and not _tuner_da()
		"update":
			return installiert
		"test1":
			return good >= 1 and kontrolle and not _deaktiviert()
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var good := _good()
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false) and doc.get("update", false)
	var in_time := game_time <= richtzeit()
	var dauerhaft: bool = not _deaktiviert() and not _tuner_da()
	var bronze: bool = installiert
	var silver: bool = bronze and dauerhaft and good >= 1 and kontrolle and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and befund and doc.get("befund", false) and asked.has("programme") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Sicherheitsupdate installiert"],
		[dauerhaft, "Ursache beseitigt: Dienst nicht deaktiviert, TurboTuner Pro entfernt"],
		[good >= 1 and kontrolle, "Neustart, Fenster Update „auf dem neuesten Stand“ geprüft"],
		[doc_core, "Ticket: Fehleraufnahme, Instandsetzung und Update dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[befund and doc.get("befund", false), "Sonderleistung: Starttyp „Deaktiviert“ und Verursacher belegt"],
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


func _text_behoben() -> String:
	return "Sicherheitsupdate installiert"


func _idealer_weg() -> String:
	var s := "Fragen: was zeigt der PC, seit wann (Anfang November), welches Programm kam damals dazu (TurboTuner Pro). Nicht zurücksetzen. "
	s += "Starten, Win+R ms-settings:windowsupdate: Fehler 0x80070422 = Dienst deaktiviert. services.msc: „Fenster Update“ Starttyp Deaktiviert. "
	s += "Starttyp auf Manuell (Standard). appwiz.cpl: TurboTuner Pro deinstallieren – sonst schaltet er den Dienst beim nächsten Start wieder ab. "
	s += "Update installieren, neu starten, Fenster Update „auf dem neuesten Stand“, Dienst bleibt aktiv. Ticket, Kunde: keine Tuning-Programme."
	return s
