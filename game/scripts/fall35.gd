class_name Fall35
extends Fall13
## Auftrag 3.5: „Bluescreen unter Last“ – der Bruder der Kundin hat die CPU im UEFI nach einer Anleitung
## manuell übertaktet (5,6 GHz bei 1,40 V). Unter Volllast rechnet ein Kern nach ein bis zwei Minuten falsch:
## Machine Check, Ereignis WHEA-Logger 18 (Komponente Prozessorkern), Bluescreen WHEA_UNCORRECTABLE_ERROR
## (0x124, Microsoft Bug Check 0x124). Im Leerlauf stabil, unter Last sehr heiß – der Kühler ist aber sauber
## (Ablenkung). Lösung: Übertaktung zurücknehmen (F9 Standardwerte oder CPU-Takt Auto) und danach benötigte
## Einstellungen (XMP) wieder setzen. Fehlerkatalog: os-cpu-uebertaktet-whea. Keine Koordinaten.

const LASTTEST_DAUER := 600.0

const FRAGEN_35 := [
	{"id": "was", "frage": "Wann genau stürzt er ab?",
		"antwort": "Beim Spielen und beim Videoschnitt nach ein, zwei Minuten: blauer Bildschirm. Im Browser läuft er tagelang.",
		"notiz": "Nur unter Volllast: Temperatur, Stromversorgung oder Übertaktung. Fehlerbild mit dem Belastungstest nachstellen."},
	{"id": "code", "frage": "Was stand auf dem Bluescreen?",
		"antwort": "WHEA_UNCORRECTABLE_ERROR. Im Internet steht, das ist ein Hardwarefehler. Ist die CPU kaputt?",
		"notiz": "0x124 meldet einen Hardwarefehler, den die CPU selbst erkannt hat. Bei übertakteten Systemen meist die Einstellung, nicht das Bauteil."},
	{"id": "seit", "frage": "Wurde am PC etwas verändert?",
		"antwort": "Mein Bruder hat im BIOS den Prozessor schneller gemacht, mit einer Anleitung aus dem Internet. Für mehr FPS.",
		"notiz": "Manuelle Übertaktung: Takt und Spannung im UEFI prüfen."},
	{"id": "laut", "frage": "Fällt Ihnen beim Spielen sonst etwas auf?",
		"antwort": "Er wird richtig laut und heiß. Früher war er leiser.",
		"notiz": "Mehr Spannung heißt mehr Abwärme. Hohe Temperatur ist hier Folge, nicht Ursache."},
	# Fangfrage
	{"id": "kuehler", "falle": true, "frage": "Dann bauen wir einfach einen größeren Kühler ein, oder?",
		"antwort": "Noch ein Teil kaufen? Der jetzige Kühler war doch gut ...",
		"notiz": "Falle: Ein größerer Kühler kaschiert eine instabile Übertaktung nicht zuverlässig. Erst die Ursache beheben."},
]

const ZEILEN_35 := [
	{"id": "fa", "text": "Fehleraufnahme: Bluescreen WHEA_UNCORRECTABLE_ERROR (0x124) unter Volllast, im Leerlauf stabil"},
	{"id": "whea", "text": "Ereignisanzeige: WHEA-Logger 18, Komponente Prozessorkern (Machine Check Exception)"},
	{"id": "kuehler", "text": "Kühler zu schwach – größeren CPU-Kühler eingebaut"},
	{"id": "befund", "text": "UEFI: CPU manuell übertaktet (5,6 GHz bei 1,40 V)"},
	{"id": "cpu", "text": "CPU defekt – getauscht"},
	{"id": "inst", "text": "Instandsetzung: CPU-Übertaktung im UEFI zurückgenommen (Werkseinstellung), gespeichert (F10)"},
	{"id": "xmp", "text": "Speicherprofil XMP I nach dem Zurücksetzen wieder aktiviert"},
	{"id": "test1", "text": "Funktionstest: 10 min Belastungstest ohne Absturz, Temperatur im grünen Bereich, heruntergefahren"},
	{"id": "kunde", "text": "Kundin informiert: Übertakten nur mit Stabilitätstest und ausreichender Kühlung"},
]

var bsod_gesehen := false
var befund_whea := false
var befund_uefi := false
var last_ok := false
var max_temp_test := 0.0


func _init() -> void:
	last_line = "Hallo! Mein PC stürzt immer beim Spielen ab. Im Internet steht was von Hardwarefehler ..."


func auftrag_id() -> String:
	return "3.5"


func titel() -> String:
	return "Auftrag 3.5: „Bluescreen unter Last“"


func richtzeit() -> float:
	return 2700.0


func fragen() -> Array:
	return FRAGEN_35


func ticket_zeilen() -> Array:
	return ZEILEN_35


func ticket_nr() -> String:
	return "#20261222-21"


func kunde() -> Dictionary:
	return {"name": "Frau Engel", "kuerzel": "LE", "rolle": "Privatkundin · Gaming-PC",
		"info": "Frau Engel, Privatkundin. Bluescreen WHEA_UNCORRECTABLE_ERROR beim Spielen, seit ihr Bruder im BIOS etwas verstellt hat.", "farbe": Color(0.55, 0.25, 0.35)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "engel"
	pc.absturz.connect(func():
		if (Game.pc as GamingPC).bsod_code == "WHEA_UNCORRECTABLE_ERROR":
			bsod_gesehen = true)
	pc.bios_geoeffnet.connect(func():
		if (Game.pc as GamingPC).cmos.cpu_oc and not befund_uefi:
			befund_uefi = true
			log_event("UEFI-Befund: CPU manuell übertaktet (5,6 GHz, 1,40 V)"))
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	var g := pc as GamingPC
	g.bios_seite = "main"
	g.cmos.cpu_oc = true
	g.cmos.gespeichert.connect(func():
		if cur != null:
			cur["nach_reparatur"] = _behoben())


func _behoben() -> bool:
	return not (Game.pc as GamingPC).cmos.cpu_oc


## Hook aus der Ereignisanzeige von Fenster OS.
func ereignisse_angezeigt(liste: Array) -> void:
	if befund_whea:
		return
	for e in liste:
		if str(e[2]) == "WHEA-Logger" and str(e[3]) == "18":
			befund_whea = true
			log_event("Ereignisanzeige: WHEA-Logger 18 (Prozessorkern) gefunden")
			return


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _behoben()


func _process(delta: float) -> void:
	super(delta)
	var pc = Game.pc
	if finished or not pc is GamingPC or last_ok:
		return
	if pc.last and _behoben():
		max_temp_test = maxf(max_temp_test, pc.cpu_temp)
		if pc.last_zeit >= LASTTEST_DAUER:
			last_ok = true
			log_event("Belastungstest bestanden: %s Volllast, CPU max. %d °C" % [mmss(pc.last_zeit), roundi(max_temp_test)])
			Game.msg("Belastungstest: 10 min Volllast ohne Absturz, CPU max. %d °C." % roundi(max_temp_test))


func _objective() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not _behoben():
		if not bsod_gesehen:
			return "Schließe den PC an und stelle das Fehlerbild nach: Belastungstest im Startmenü."
		return "WHEA 0x124 unter Last: Ereignisanzeige lesen und im UEFI ([F2] beim Start) Takt und Spannung prüfen."
	if not pc.cmos.xmp:
		return "Standardwerte geladen – das Speicherprofil steht jetzt auf Auto. XMP I wieder einschalten."
	if not last_ok:
		return "10 min Belastungstest: Hält er jetzt durch?"
	return "Herunterfahren, dokumentieren [N] und übergeben."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not _behoben():
		if not bsod_gesehen:
			return "Am Desktop Startmenü > Belastungstest. Temperatur und Takt stehen oben im Bild."
		if not befund_whea:
			return "Win+X > Ereignisanzeige: Was meldet der WHEA-Logger?"
		if not pc.bios_offen:
			return "Beim Start [F2]: Auf der Seite „Main“ steht der CPU-Takt."
		return "CPU-Takt „Manuell“: Zeile wählen und [Enter] (Auto) oder [F9] Standardwerte – dann [F10]."
	if not pc.cmos.xmp:
		return "Nach [F9] steht das Speicherprofil auf Auto. Beim Start [F2], Speicherprofil wählen, [Enter], [F10]."
	if not last_ok:
		return "Startmenü > Belastungstest, 10 min laufen lassen ([Z] Zeitraffer)."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Also war die CPU gar nicht kaputt? Ich sage meinem Bruder, er soll das nur mit Stabilitätstest machen. Danke!"
	log_event("Kundin über Ursache informiert")
	talk_customer()


func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var pc: GamingPC = Game.pc
	match id:
		"fa":
			return true
		"whea":
			return befund_whea
		"befund":
			return befund_uefi
		"inst":
			return _behoben()
		"xmp":
			return pc.cmos.xmp
		"test1":
			return last_ok and good >= 1 and max_temp_test < 85.0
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
	var silver: bool = bronze and last_ok and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and bsod_gesehen and befund_whea and doc.get("whea", false) and befund_uefi and doc.get("befund", false) \
		and pc.cmos.xmp and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: CPU wieder mit Werkseinstellung, Start mit Bild"],
		[last_ok, "10 min Belastungstest nach der Reparatur ohne Absturz"],
		[doc_core, "Ticket: Fehleraufnahme und Instandsetzung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[bsod_gesehen, "Sonderleistung: Fehlerbild unter Last nachgestellt"],
		[befund_whea and doc.get("whea", false), "Sonderleistung: WHEA-Ereignis gelesen und dokumentiert"],
		[befund_uefi and doc.get("befund", false), "Sonderleistung: Übertaktung im UEFI belegt und dokumentiert"],
		[pc.cmos.xmp, "Speicherprofil XMP I wieder aktiv (volle Speicherleistung)"],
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
	var s := "Fragen stellen: Absturz nur unter Last, Stoppcode WHEA_UNCORRECTABLE_ERROR, der Bruder hat im BIOS übertaktet, PC wird laut und heiß. "
	s += "Anschließen, Belastungstest: Temperatur über 90 °C, nach ein bis zwei Minuten Bluescreen 0x124. Ereignisanzeige: WHEA-Logger 18, Prozessorkern. "
	s += "Beim Start [F2]: CPU-Takt manuell 5,6 GHz bei 1,40 V. [F9] Standardwerte (oder CPU-Takt auf Auto), danach XMP I wieder einschalten, [F10]. "
	s += "10 min Belastungstest ohne Absturz, Temperatur deutlich niedriger. Kühler und CPU bleiben drin. Ticket, Kundin informieren."
	return s
