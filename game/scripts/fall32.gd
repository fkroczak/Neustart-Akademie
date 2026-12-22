class_name Fall32
extends Fall13
## Auftrag 3.2: „Bluescreen beim Spielen“ – der Kunde hat für ein neues Spiel einen Beta-Grafiktreiber
## (32.1.0 Beta) als „Neuinstallation“ eingespielt. Unter 3D-Volllast hängt der Treiber: erst setzt Fenster OS
## ihn zurück (Ereignis Display 4101, Bild kurz schwarz), dann Bluescreen VIDEO_TDR_FAILURE (0x116,
## Fehlerursache nlkmd.sys). Im Leerlauf läuft der PC stabil. Lösung: Treiber sauber neu installieren –
## Gerät im Geräte-Manager deinstallieren und den Treiber entfernen, dann den freigegebenen WHQL-Treiber
## vom Werkstatt-Stick. „Treiber aktualisieren“ über der Beta ändert nichts; ohne Entfernen holt Plug and Play
## die Beta beim Neustart zurück. Karte, Netzteil und Fenster OS sind in Ordnung (Ablenkungen im Ticket).
## Fehlerkatalog: os-gpu-treiber-beta. Keine Koordinaten; das Gerät baut GamingPC, den Treiber Grafiktreiber.

const LASTTEST_DAUER := 600.0   ## s Spielzeit Belastungstest nach der Reparatur

const FRAGEN_32 := [
	{"id": "was", "frage": "Was genau passiert, wenn er abstürzt?",
		"antwort": "Beim Spielen nach ein paar Minuten: Das Bild hängt, wird kurz schwarz, dann kommt der blaue Bildschirm. Am Desktop und beim Surfen läuft er stundenlang.",
		"notiz": "Nur unter 3D-Last, im Leerlauf stabil: Grafikkarte, Grafiktreiber oder Stromversorgung unter Last. Fehlerbild unter Last nachstellen."},
	{"id": "seit", "frage": "Seit wann ist das so – haben Sie vorher etwas installiert?",
		"antwort": "Seit letzter Woche. Für das neue Spiel habe ich den allerneuesten Treiber von der Nordlicht-Seite geladen, den Beta-Treiber. Mit „Neuinstallation“ angehakt.",
		"notiz": "Beta-Grafiktreiber als Neuinstallation: Der alte Treiber ist weg, Zurücksetzen geht nicht. Starker Verdacht auf den Treiber."},
	{"id": "code", "frage": "Konnten Sie auf dem Bluescreen etwas lesen?",
		"antwort": "Irgendwas mit VIDEO und TDR. Der war so schnell wieder weg.",
		"notiz": "VIDEO_TDR_FAILURE (0x116): Der Grafiktreiber hat nicht mehr reagiert und ließ sich nicht zurücksetzen. Ereignisanzeige prüfen."},
	{"id": "hw", "frage": "Haben Sie an der Hardware etwas geändert oder übertaktet?",
		"antwort": "Nein. Die Karte ist seit einem Jahr drin und lief immer super. Übertaktet habe ich nichts.",
		"notiz": "Keine Hardwareänderung, kein Übertakten: Das spricht gegen Karte und Netzteil und für den neuen Treiber."},
	# Fangfrage: Teiletausch ohne Befund
	{"id": "tausch", "falle": true, "frage": "Dann ist die Grafikkarte wohl hinüber – bauen wir eine neue ein?",
		"antwort": "Eine neue Karte? Die kostet ja fast so viel wie der ganze PC ...",
		"notiz": "Falle: Ein Bluescreen 0x116 kurz nach einem Treiberwechsel liegt fast immer am Treiber. Erst Software prüfen, dann Teile."},
]

const ZEILEN_32 := [
	{"id": "fa", "text": "Fehleraufnahme: Bluescreen VIDEO_TDR_FAILURE (0x116) unter 3D-Last, Fehlerursache nlkmd.sys; im Leerlauf stabil"},
	{"id": "karte", "text": "Grafikkarte defekt – getauscht"},
	{"id": "befund", "text": "Ereignisanzeige: Display 4101 (Treiber-Reset) und BugCheck 0x116; Grafiktreiber 32.1.0 Beta (nicht WHQL) installiert"},
	{"id": "update", "text": "Grafiktreiber über „Treiber aktualisieren“ auf den neuesten Stand gebracht"},
	{"id": "netzteil", "text": "Netzteil unter Last überfordert – getauscht"},
	{"id": "inst", "text": "Instandsetzung: Grafikkarte im Geräte-Manager deinstalliert, Treiber entfernt, freigegebenen Treiber 31.0.24 WHQL installiert"},
	{"id": "os", "text": "Fenster OS neu installiert"},
	{"id": "test1", "text": "Funktionstest: 10 min Belastungstest (CPU und Grafik) ohne Absturz, Neustart ohne Bluescreen, heruntergefahren"},
	{"id": "kunde", "text": "Kunde informiert: Beta-Treiber sind Vorabversionen, für den Alltag freigegebene Treiber verwenden"},
]

var bsod_gesehen := false
var befund_ereignis := false
var last_ok := false


func _init() -> void:
	last_line = "Moin! Mein PC stürzt beim Zocken immer ab – blauer Bildschirm. Sonst läuft er eigentlich."


func auftrag_id() -> String:
	return "3.2"


func titel() -> String:
	return "Auftrag 3.2: „Bluescreen beim Spielen“"


func richtzeit() -> float:
	return 2700.0


func fragen() -> Array:
	return FRAGEN_32


func ticket_zeilen() -> Array:
	return ZEILEN_32


func ticket_nr() -> String:
	return "#20261222-11"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "TB", "rolle": "Privatkunde · Gaming-PC",
		"info": "Herr Brückner, Privatkunde. Der PC stürzt beim Spielen mit einem Bluescreen ab.", "farbe": Color(0.25, 0.45, 0.35)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "brueckner"
	pc.absturz.connect(_on_absturz)
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	var g := pc as GamingPC
	g.gpu_treiber = Grafiktreiber.neu(g, Grafiktreiber.BETA)
	g.gpu_treiber.geaendert.connect(_on_treiber)


func _treiber() -> Grafiktreiber:
	return (Game.pc as GamingPC).gpu_treiber


func _behoben() -> bool:
	return _treiber().version == Grafiktreiber.WHQL


## Ein Start zählt erst nach der Reparatur; kommt die Beta zurück, zählt der laufende Start nicht mehr.
func _on_treiber() -> void:
	if cur != null and not _behoben():
		cur["nach_reparatur"] = false


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _behoben()


func _on_absturz() -> void:
	if (Game.pc as GamingPC).bsod_code == "VIDEO_TDR_FAILURE" and not bsod_gesehen:
		bsod_gesehen = true


## Hook aus der Ereignisanzeige von Fenster OS.
func ereignisse_angezeigt(liste: Array) -> void:
	if befund_ereignis:
		return
	for e in liste:
		if str(e[3]) == "4101" or (str(e[3]) == "1001" and "0x00000116" in str(e[4])):
			befund_ereignis = true
			log_event("Ereignisanzeige: Treiber-Reset (Display 4101) bzw. BugCheck 0x116 gefunden")
			return


func _process(delta: float) -> void:
	super(delta)
	var pc = Game.pc
	if finished or not pc is GamingPC or last_ok or pc.gpu_treiber == null:
		return
	if pc.last and _behoben() and pc.last_zeit >= LASTTEST_DAUER:
		last_ok = true
		log_event("Belastungstest bestanden: %s unter Volllast ohne Absturz" % mmss(pc.last_zeit))
		Game.msg("Belastungstest: 10 min Volllast ohne Bildaussetzer und ohne Bluescreen.")


func _objective() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not _behoben():
		if not bsod_gesehen and not befund_ereignis:
			return "Schließe den PC an und stelle das Fehlerbild nach: Belastungstest im Startmenü (CPU und Grafik)."
		if _treiber().version == "":
			return "Treiber ist entfernt. Werkstatt-Stick einstecken und im Geräte-Manager den freigegebenen Treiber installieren."
		return "VIDEO_TDR_FAILURE: Prüfe Ereignisanzeige und Grafiktreiber (Geräte-Manager, Win+X) und installiere den Treiber sauber neu."
	if not last_ok:
		return "Treiber 31.0.24 ist drauf. Jetzt 10 min Belastungstest: Hält er durch?"
	return "Neu starten, herunterfahren, dokumentieren [N] und das Gerät übergeben."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not _behoben():
		if pc.state != OfficePC.S.RUNNING:
			return "Kundenkabel in die Steckdose, Monitor an die Grafikkarte, Tastatur und Maus an USB. Dann starten."
		if not bsod_gesehen and not befund_ereignis:
			return "Am Desktop läuft er stabil. Starte im Startmenü den Belastungstest und beobachte das Bild."
		if not _treiber().befund_version:
			return "Win+X > Geräte-Manager > Bildschirmadapter > Eigenschaften: Welche Treiberversion ist installiert?"
		if _treiber().version == Grafiktreiber.BETA:
			return "„Treiber aktualisieren“ stuft nicht herunter. Gerät deinstallieren und „Versuchen, den Treiber zu entfernen“ anhaken."
		if pc.boot_stick == null:
			return "Fenster OS nutzt jetzt den Basisanzeigeadapter. Werkstatt-Stick (Boot-Stick) in eine freie USB-Buchse stecken."
		return "Geräte-Manager > Bildschirmadapter > Treiber aktualisieren: Er findet den Treiber auf dem Stick (\\Treiber\\GPU)."
	if not last_ok:
		return "Belastungstest im Startmenü starten und 10 min laufen lassen ([Z] Zeitraffer)."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Also lag es am Beta-Treiber und nicht an der Karte? Dann warte ich künftig auf den normalen Treiber. Danke!"
	log_event("Kunde über Ursache informiert")
	talk_customer()


func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var t := _treiber()
	match id:
		"fa":
			return true
		"befund":
			return befund_ereignis and t.befund_version
		"inst":
			return t.sauber()
		"test1":
			return last_ok and good >= 1 and not (Game.pc as GamingPC).side_open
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
	var t := _treiber()
	var good := _gute_zyklen()
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben() and good >= 1
	var silver: bool = bronze and last_ok and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and bsod_gesehen and befund_ereignis and t.befund_version and doc.get("befund", false) and t.sauber() and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: freigegebener Grafiktreiber installiert, Neustart mit Bild"],
		[last_ok, "10 min Belastungstest nach der Reparatur ohne Absturz"],
		[doc_core, "Ticket: Fehleraufnahme und Instandsetzung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[bsod_gesehen, "Sonderleistung: Fehlerbild unter Last nachgestellt (Stoppcode gelesen)"],
		[befund_ereignis and t.befund_version and doc.get("befund", false), "Sonderleistung: Ereignisanzeige und Treiberversion geprüft und dokumentiert"],
		[t.sauber(), "Sonderleistung: Beta sauber entfernt (nicht mehr im Treiberspeicher)"],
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
	var s := "Fragen stellen: Absturz nur beim Spielen, im Leerlauf stabil, seit einem Beta-Grafiktreiber mit „Neuinstallation“, keine Hardwareänderung. "
	s += "An der Werkbank anschließen, am Desktop den Belastungstest starten: Bild kurz schwarz (Treiber-Reset), dann Bluescreen VIDEO_TDR_FAILURE mit nlkmd.sys. "
	s += "Ereignisanzeige: Display 4101 und BugCheck 0x116. Geräte-Manager > Bildschirmadapter > Eigenschaften: Treiber 32.1.0 Beta, nicht WHQL, Zurücksetzen nicht möglich. "
	s += "„Treiber aktualisieren“ hilft nicht. Gerät deinstallieren mit „Versuchen, den Treiber zu entfernen“, Werkstatt-Stick einstecken, Treiber aktualisieren: 31.0.24 WHQL vom Stick. "
	s += "10 min Belastungstest ohne Absturz, Neustart, herunterfahren. Karte und Netzteil bleiben drin. Ticket wahrheitsgemäß, Kunden informieren: Beta-Treiber nur zum Testen."
	return s
