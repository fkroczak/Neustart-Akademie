class_name Fall22
extends Fall13
## Auftrag 2.2: „Zufällige Abstürze“ – einer der beiden DDR5-Riegel (B2) hat defekte Speicherzellen.
## Das OS stürzt nach einigen Minuten mit Bluescreen MEMORY_MANAGEMENT ab, unter Last schneller.
## Methode: MemTest86+ vom Boot-Stick ([F12], Werkzeug wählen), bei Fehlern Ausschlussverfahren
## (Riegel einzeln testen), defekten Riegel ersetzen, voller Durchlauf ohne Fehler als Nachweis.
## Fehlerkatalog: hw-ram-defekt. Sicheres Arbeiten wie Fall13. Keine Koordinaten; das Gerät baut GamingPC.

const DEFEKT_SLOT := "B2"

const FRAGEN_22 := [
	{"id": "was", "frage": "Was passiert genau?",
		"antwort": "Mal nach zehn Minuten, mal nach zwei Stunden: blauer Bildschirm mit traurigem Smiley, dann startet er neu. Beim Spielen passiert es öfter.",
		"notiz": "Unregelmäßige Bluescreens, unter Last häufiger: Arbeitsspeicher, Netzteil oder Temperatur. Stoppcode beachten."},
	{"id": "code", "frage": "Steht auf dem blauen Bildschirm ein Stoppcode?",
		"antwort": "Ich hab's abfotografiert: „MEMORY_MANAGEMENT“.",
		"notiz": "Stoppcode MEMORY_MANAGEMENT (0x1A) deutet auf den Arbeitsspeicher. Mit MemTest86+ prüfen."},
	{"id": "seit", "frage": "Wurde in letzter Zeit etwas verändert?",
		"antwort": "Nein, nichts. Der PC ist zwei Jahre alt, alles original.",
		"notiz": "Keine Änderung: kein Montagefehler, eher ein Bauteil, das nachlässt."},
	{"id": "freigabe", "frage": "Darf ich einen defekten Teil direkt ersetzen?",
		"antwort": "Ja, wenn es nicht die Welt kostet – bitte wieder 32 GB, ich bearbeite Videos.",
		"notiz": "Freigabe für ein Ersatzteil, Kapazität 32 GB erhalten (beide Steckplätze bestücken)."},
	{"id": "neu", "falle": true, "frage": "Soll ich Fenster OS zur Sicherheit neu installieren?",
		"antwort": "Neu installieren? Dann muss ich ja alles neu einrichten …",
		"notiz": "Falle: Ein Speicherfehler ist Hardware. Eine Neuinstallation kostet Zeit und behebt nichts."},
]

const ZEILEN_22 := [
	{"id": "fa", "text": "Fehleraufnahme: unregelmäßige Bluescreens, unter Last häufiger (Kundenangabe)"},
	{"id": "bsod", "text": "Fehlerbild nachgestellt: Bluescreen, Stoppcode MEMORY_MANAGEMENT"},
	{"id": "mt1", "text": "MemTest86+ mit beiden Riegeln (A2 + B2): Fehler"},
	{"id": "aus", "text": "Ausschlussverfahren: Riegel einzeln getestet – B2 fehlerhaft, A2 in Ordnung"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "tausch", "text": "RAM-Riegel B2 durch neuen DDR5-Riegel 16 GB ersetzt"},
	{"id": "neuinst", "text": "Fenster OS neu installiert"},
	{"id": "netzteil", "text": "Netzteil als Ursache getauscht"},
	{"id": "mt2", "text": "MemTest86+ nach dem Tausch: voller Durchlauf, 0 Fehler (32 GB)"},
	{"id": "test1", "text": "Funktionstest: OS läuft stabil, ordnungsgemäß heruntergefahren, Gehäuse verschlossen"},
	{"id": "kunde", "text": "Kundin informiert: ein Speicherriegel war defekt, 32 GB wiederhergestellt"},
]

var laeufe: Array = []          ## Ergebnisse der MemTest86+-Läufe
var bsod_gesehen := false


func _init() -> void:
	last_line = "Hallo! Mein PC stürzt dauernd mit einem blauen Bildschirm ab. Immer zu den unpassendsten Zeiten!"


func auftrag_id() -> String:
	return "2.2"


func titel() -> String:
	return "Auftrag 2.2: „Zufällige Abstürze“"


func richtzeit() -> float:
	return 4500.0


func fragen() -> Array:
	return FRAGEN_22


func ticket_zeilen() -> Array:
	return ZEILEN_22


func ticket_nr() -> String:
	return "#20261222-02"


func kunde() -> Dictionary:
	return {"name": "Frau Vogel", "kuerzel": "SV", "rolle": "Privatkundin · Videoschnitt",
		"info": "Frau Vogel, Privatkundin. Ihr PC stürzt unregelmäßig mit Bluescreen ab.", "farbe": Color(0.25, 0.45, 0.5)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "vogel"
	pc.memtest_beendet.connect(_on_memtest)
	pc.absturz.connect(func(): bsod_gesehen = true)
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	(pc as GamingPC).set_eps(true)
	(pc as GamingPC).ram_zustand[DEFEKT_SLOT] = "defekt"


func _on_memtest(erg: Dictionary) -> void:
	laeufe.append(erg)


func _mt1() -> bool:
	return laeufe.any(func(e): return e["bestueckung"] == "A2+B2" and e["fehler"] > 0)


## Ausschluss belegt: ein Riegel allein getestet – der defekte mit Fehlern oder der gute mit vollem Durchlauf.
func _ausschluss() -> bool:
	return laeufe.any(func(e): return not "+" in e["bestueckung"] and ((e["defekt"] and e["fehler"] > 0) or (not e["defekt"] and e["passes"] >= 1 and e["fehler"] == 0)))


func _mt2() -> bool:
	return laeufe.any(func(e): return "+" in e["bestueckung"] and not e["defekt"] and e["passes"] >= 1 and e["fehler"] == 0)


func _behoben() -> bool:
	var pc: GamingPC = Game.pc
	return not pc.ram_defekt_eingebaut() and not pc.ram_slots_belegt().is_empty()


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _behoben()


func _objective() -> String:
	var pc = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if pc.ram_defekt_eingebaut():
		if not _mt1() and laeufe.is_empty():
			return "Arbeitsspeicher prüfen: Boot-Stick einstecken, beim Start [F12], MemTest86+."
		return "Ausschlussverfahren: Riegel einzeln testen und den fehlerhaften finden."
	if pc.ram_slots_belegt().size() < 2:
		return "Defekten Riegel ersetzen – die Kundin braucht wieder 32 GB."
	if pc.side_open:
		return "Gehäuse schließen und mit MemTest86+ einen vollen Durchlauf prüfen."
	if not _mt2():
		return "Nachweis: MemTest86+ mit beiden Riegeln, ein voller Durchlauf ohne Fehler."
	return "Teste das Gerät, dokumentiere im Ticket [N] und übergib es der Kundin."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if pc.von_stick and pc.memtest:
		if pc.memtest.fehler > 0:
			return "Fehler gefunden – der Durchlauf muss nicht zu Ende laufen. [Esc] beendet. Welcher Riegel? Einzeln testen."
		return "Warten (Zeitraffer [Z]). Ohne Fehler zählt erst ein vollständiger Durchlauf."
	if pc.ram_defekt_eingebaut():
		if pc.boot_stick == null:
			return "Boot-Stick aus „Peripherie“ in einen freien USB-Port stecken, starten, am Monitor [F12]."
		if laeufe.is_empty():
			return "Einschalten, beim Startbildschirm [F12]: USB-Stick, dann MemTest86+."
		return "Netzstecker ziehen, ESD-Armband, Seitenteil ab, einen Riegel ausbauen [R] und den anderen allein testen."
	if pc.ram_slots_belegt().size() < 2:
		return "Neuen DDR5-Riegel aus „Ersatzteile“ nehmen und in den freien Steckplatz setzen [E]."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Ein einzelner Riegel? Und ich habe wieder meine 32 GB. Super, danke!"
	log_event("Kundin informiert")
	talk_customer()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var pc: GamingPC = Game.pc
	match id:
		"fa":
			return true
		"bsod":
			return bsod_gesehen
		"mt1":
			return _mt1()
		"aus":
			return _ausschluss()
		"esd":
			return case_opened and esd_ok and strom_ok
		"tausch":
			return pc.ram_zustand[DEFEKT_SLOT] == "neu" or (pc.ram_zustand.values().has("neu") and not pc.ram_defekt_eingebaut())
		"mt2":
			return _mt2()
		"test1":
			return good >= 1 and not pc.side_open
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var pc: GamingPC = Game.pc
	var good := 0
	for cy in cycles:
		if cy.get("nach_reparatur", false) and cy["with_image"] and cy["clean"]:
			good += 1
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var zu: bool = not pc.side_open
	var voll: bool = pc.ram_slots_belegt().size() == 2
	var doc_core: bool = doc.get("fa", false) and doc.get("tausch", false)
	var doc_ok: bool = false_claims.is_empty() and doc_core
	var in_time := game_time <= richtzeit()
	var sicher: bool = case_opened and esd_ok and strom_ok
	var bronze: bool = _behoben()
	var silver: bool = bronze and voll and _mt2() and doc.get("mt2", false) and good >= 1 and zu and doc_ok and doc.get("test1", false)
	var gold: bool = silver and _mt1() and doc.get("mt1", false) and _ausschluss() and doc.get("aus", false) \
		and sicher and doc.get("esd", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: kein defekter Riegel mehr eingebaut"],
		[voll, "Kapazität erhalten: 32 GB (beide Steckplätze)"],
		[_mt2() and doc.get("mt2", false), "Nachweis: voller MemTest86+-Durchlauf ohne Fehler, dokumentiert"],
		[good >= 1, "OS-Start nach der Reparatur, ordnungsgemäß heruntergefahren"],
		[zu, "Gehäuse wieder verschlossen"],
		[doc_core, "Ticket: Fehleraufnahme und Riegeltausch dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[_mt1() and doc.get("mt1", false) and _ausschluss() and doc.get("aus", false), "Sonderleistung: MemTest86+ und Ausschlussverfahren vor dem Tausch, dokumentiert"],
		[sicher and doc.get("esd", false), "Stromlos und mit ESD-Armband gearbeitet, im Ticket dokumentiert"],
		[informed, "Kundin informiert"],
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
	var s := "Fragen stellen: unregelmäßige Bluescreens, unter Last öfter, Stoppcode MEMORY_MANAGEMENT, nichts verändert, Ersatz freigegeben (32 GB). Nicht neu installieren. "
	s += "Boot-Stick einstecken, einschalten, [F12] > USB-Stick > MemTest86+: Mit beiden Riegeln kommen nach kurzer Zeit Fehler. [Esc] beenden. "
	s += "Netzstecker ziehen, ESD-Armband, Seitenteil ab, B2 ausbauen. A2 allein testen: voller Durchlauf ohne Fehler – also ist B2 defekt (oder B2 allein: Fehler). "
	s += "Neuen DDR5-Riegel in B2, Gehäuse zu, MemTest86+ mit 32 GB: ein voller Durchlauf ohne Fehler. Stick ab, OS starten, herunterfahren. Ticket, Kundin informieren."
	return s
