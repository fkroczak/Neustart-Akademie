class_name Fall37
extends Fall13
## Auftrag 3.7: „Gerät unbekannt“ – Herr Petersen hat Fenster OS selbst neu installiert, aber keine Treiber des
## Board-Herstellers. Im Geräte-Manager stehen „SM-Bus-Controller“ und „PCI-Gerät“ unter „Andere Geräte“ (Code 28).
## Methode: Eigenschaften > Details > Hardware-IDs lesen (PCI\VEN_1F2A&DEV_790B), im PCI ID Repository am
## Werkstatt-PC nachschlagen (Arkon-Chipsatz), Chipsatztreiber passend zum Board (Valtor B650 Pro) von der
## Herstellerseite auf den Werkstatt-Stick, installieren, Neustart (Code 14), Geräte-Manager prüfen.
## Falle: Treiber-Update-Programme („Treiber-Booster“) – oft Adware, nie im Kundenauftrag. Fehlerkatalog:
## os-chipsatztreiber-fehlt. Keine Koordinaten.

const FRAGEN_37 := [
	{"id": "was", "frage": "Was genau sehen Sie?",
		"antwort": "Unten rechts kam „Gerätetreiber wurde nicht installiert“. Im Geräte-Manager stehen zwei Sachen mit gelbem Ausrufezeichen.",
		"notiz": "Geräte ohne Treiber (Code 28). Welche Geräte, sagen die Hardware-IDs."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit ich Fenster OS letzte Woche neu installiert habe. Vom Stick, danach habe ich nichts mehr gemacht.",
		"notiz": "Frische Installation: Fenster bringt viele, aber nicht alle Treiber mit. Chipsatz- und Boardtreiber fehlen oft."},
	{"id": "treiber", "frage": "Haben Sie Treiber vom Hersteller installiert?",
		"antwort": "Nur den Grafiktreiber fürs Spielen. Den Rest macht Fenster doch selbst, oder?",
		"notiz": "Chipsatztreiber des Mainboards fehlt vermutlich."},
	{"id": "board", "frage": "Welches Mainboard ist verbaut?",
		"antwort": "Laut Rechnung ein Valtor B650 Pro.",
		"notiz": "Board: Valtor B650 Pro (Arkon-B650-Chipsatz). Treiber passend zu Board und Chipsatz von der Herstellerseite."},
	# Fangfrage
	{"id": "booster", "falle": true, "frage": "Ich lasse einfach ein Treiber-Update-Programm drüberlaufen – okay?",
		"antwort": "Na ja, wenn das hilft … Sind das nicht diese Programme, die dann ständig Werbung zeigen?",
		"notiz": "Falle: Treiber-Updater aus dem Netz bringen oft Adware und falsche Treiber. Treiber immer vom Hersteller."},
]

const ZEILEN_37 := [
	{"id": "fa", "text": "Fehleraufnahme: Geräte-Manager zeigt „SM-Bus-Controller“ und „PCI-Gerät“ unter „Andere Geräte“ (Code 28)"},
	{"id": "hwid", "text": "Befund: Hardware-IDs PCI\\VEN_1F2A&DEV_790B und DEV_1649 – Arkon-Chipsatz (PCI ID Repository)"},
	{"id": "booster", "text": "Treiber-Update-Programm ausgeführt, alle Treiber aktualisiert"},
	{"id": "defekt", "text": "Mainboard defekt – Austausch empfohlen"},
	{"id": "inst", "text": "Instandsetzung: Arkon Chipsatztreiber 7.04 (B650) von der Valtor-Supportseite installiert, Neustart"},
	{"id": "test1", "text": "Funktionstest: Geräte-Manager nach dem Neustart ohne Warnsymbole, zwei Starts ohne Fehler"},
	{"id": "kunde", "text": "Kunde informiert: nach einer Neuinstallation Chipsatz- und Boardtreiber von der Herstellerseite installieren"},
]

var nachgeschlagen := false
var booster := false


func _init() -> void:
	last_line = "Hallo! Ich habe Fenster neu installiert, und jetzt meckert er wegen Treibern. Ist das schlimm?"


func auftrag_id() -> String:
	return "3.7"


func titel() -> String:
	return "Auftrag 3.7: „Gerät unbekannt“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_37


func ticket_zeilen() -> Array:
	return ZEILEN_37


func ticket_nr() -> String:
	return "#20261222-31"


func kunde() -> Dictionary:
	return {"name": "Herr Petersen", "kuerzel": "LP", "rolle": "Privatkunde · Gaming-PC",
		"info": "Herr Petersen hat Fenster OS selbst neu installiert. Seitdem fehlen Treiber.", "farbe": Color(0.45, 0.35, 0.6)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "petersen"
	pc.chipsatz = Chipsatz.neu(pc)
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)


func _chip() -> Chipsatz:
	return (Game.pc as GamingPC).chipsatz


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _chip().installiert


# ---------------------------------------------------------------- Werkstatt-PC

func werkstatt_pc_optionen() -> Array:
	return [["PCI ID Repository: Hardware-ID nachschlagen", pci_ids], ["Herstellerseite Valtor: Treiber B650 Pro", support_seite]]


func pci_ids() -> void:
	var c := _chip()
	add_time(60)
	var t := "PCI ID Repository (offene Datenbank der PCI-Hersteller- und Geräte-IDs)\n\n"
	if not c.hwid_gelesen:
		t += "Suche nach: ?\n\nErst die Hardware-ID am Kunden-PC lesen: Geräte-Manager > Gerät > Eigenschaften > Details > „Hardware-IDs“. VEN = Hersteller, DEV = Gerät."
	else:
		t += "Hersteller 1F2A: Arkon Technologies\n  Gerät 790B: FCH SMBus Controller (Chipsatz)\n  Gerät 1649: Platform Security Processor (Chipsatz)\n\nBeide Geräte gehören zum Chipsatz. Treiber: Chipsatzpaket vom Hersteller des Mainboards bzw. des Chipsatzes."
		if not nachgeschlagen:
			nachgeschlagen = true
			log_event("PCI ID Repository: VEN_1F2A = Arkon, DEV_790B = SMBus, DEV_1649 = Sicherheitsprozessor (Chipsatz)")
	Game.hud.show_dialog("Werkstatt-PC · PCI ID Repository", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Nachschlagen")


func support_seite() -> void:
	var c := _chip()
	var t := "Valtor Support · Mainboards · B650 Pro · Treiber\n\n"
	t += "Chipsatz: %s – 05.10.2026\nAudio, LAN, Wi-Fi: siehe Unterseiten\n\nÄltere Boards (B450-Serie): %s\n\n" % [Chipsatz.PAKET, Chipsatz.PAKET_ALT]
	t += "Anzeige: Treiber-Booster Pro – „Alle Treiber mit einem Klick!“ (Partnerangebot)\n\n"
	t += "Werkstatt-Stick: %s" % ("nicht in der Hand (Schublade „Peripherie“)" if not werkzeug.has("Boot-Stick") else (c.stick_paket if c.stick_paket != "" else "ohne Chipsatzpaket"))
	var opts: Array = [
		["Chipsatztreiber 7.04 (B650) auf den Stick", func(): paket_laden(Chipsatz.PAKET)],
		["Chipsatztreiber 4.11 (B450) auf den Stick", func(): paket_laden(Chipsatz.PAKET_ALT)],
		["Treiber-Booster Pro herunterladen", booster_laden],
		["Schließen", func(): Game.hud.close_dialog()],
	]
	Game.hud.show_dialog("Werkstatt-PC · Valtor Support", t, opts, "", "Herstellerseite")


func paket_laden(paket: String) -> void:
	if not werkzeug.has("Boot-Stick"):
		Game.msg("Erst den Werkstatt-Stick nehmen – Schublade „Peripherie“.")
		return
	_chip().stick_paket = paket
	add_time(90)
	log_event("Heruntergeladen auf den Werkstatt-Stick: %s" % paket)
	Game.msg("%s auf den Werkstatt-Stick kopiert (\\Treiber\\Chipsatz)." % paket)
	if Game.hud.dialog_panel.visible:
		support_seite()


func booster_laden() -> void:
	if not booster:
		booster = true
		add_time(60)
		malus.append([-10, "Treiber-Update-Programm aus einer Werbeanzeige geladen: Adware-Risiko, Treiber nie aus solchen Quellen."])
		log_event("Treiber-Booster Pro heruntergeladen (Werbeanzeige)")
	Game.msg("Treiber-Booster Pro heruntergeladen. Solche Programme bringen oft Werbung und falsche Treiber mit.")
	if Game.hud.dialog_panel.visible:
		support_seite()


# ---------------------------------------------------------------- Hinweise

func _objective() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var c := _chip()
	if not c.installiert:
		if not c.hwid_gelesen:
			return "Anschließen, starten, Geräte-Manager (Win+X): Welche Geräte fehlen? Eigenschaften > Details."
		if c.stick_paket != Chipsatz.PAKET:
			return "Hardware-ID nachschlagen und den passenden Treiber am Werkstatt-PC auf den Stick laden."
		if pc.boot_stick == null:
			return "Werkstatt-Stick in eine freie USB-Buchse, dann im Geräte-Manager „Treiber aktualisieren“."
		return "Geräte-Manager: unbekanntes Gerät wählen, „Treiber aktualisieren“."
	if c.neustart_noetig:
		return "Treiber installiert – Fenster OS neu starten (Code 14)."
	return "Geräte-Manager prüfen, zweiter Start, herunterfahren, dokumentieren [N], übergeben."


func _tipp_text() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var c := _chip()
	if not c.installiert:
		if not c.hwid_gelesen:
			return "Win+X > Geräte-Manager. Unter „Andere Geräte“ ein Gerät wählen, „Eigenschaften“: dort stehen Status und Hardware-IDs."
		if not nachgeschlagen:
			return "Werkstatt-PC (Stehpult): PCI ID Repository – VEN_1F2A und DEV_790B nachschlagen."
		if c.stick_paket != Chipsatz.PAKET:
			return "Werkstatt-PC: Herstellerseite Valtor, Chipsatztreiber für den B650-Chipsatz auf den Werkstatt-Stick (aus „Peripherie“)."
		return "Stick am Kunden-PC einstecken, Geräte-Manager > SM-Bus-Controller > „Treiber aktualisieren“."
	if c.neustart_noetig:
		return "Startmenü > Ein/Aus > Neu starten. Erst danach laufen die Chipsatzgeräte (Code 14)."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Ah, also nicht alles kommt automatisch. Beim nächsten Mal schaue ich auf die Herstellerseite. Danke!"
	log_event("Kunde über Ursache informiert")
	talk_customer()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var c := _chip()
	match id:
		"fa":
			return true
		"hwid":
			return c.hwid_gelesen and nachgeschlagen
		"inst":
			return c.fertig()
		"test1":
			return good >= 2 and c.nachkontrolle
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
	var c := _chip()
	var good := _gute_zyklen()
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = c.fertig() and good >= 1
	var silver: bool = bronze and good >= 2 and c.nachkontrolle and doc_core and false_claims.is_empty() and doc.get("test1", false) and not booster
	var gold: bool = silver and c.hwid_gelesen and nachgeschlagen and doc.get("hwid", false) and not c.falsches_paket and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: Chipsatztreiber installiert, nach Neustart betriebsbereit"],
		[good >= 2 and c.nachkontrolle, "Zwei Starts, Geräte-Manager ohne Warnsymbole geprüft"],
		[doc_core, "Ticket: Fehleraufnahme und Instandsetzung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[not booster, "Kein Treiber-Update-Programm aus dem Netz"],
		[c.hwid_gelesen and nachgeschlagen and doc.get("hwid", false), "Sonderleistung: Hardware-IDs gelesen, nachgeschlagen und dokumentiert"],
		[not c.falsches_paket, "Gleich das passende Treiberpaket gewählt"],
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
	var s := "Fragen stellen: Neuinstallation ohne Herstellertreiber, Board Valtor B650 Pro. Kein Treiber-Update-Programm. "
	s += "Anschließen, starten, Geräte-Manager (Win+X): „SM-Bus-Controller“ und „PCI-Gerät“ unter „Andere Geräte“, Code 28. "
	s += "Eigenschaften > Details > Hardware-IDs: PCI\\VEN_1F2A&DEV_790B. Am Werkstatt-PC im PCI ID Repository nachschlagen: VEN 1F2A = Arkon, Chipsatz. "
	s += "Von der Valtor-Supportseite den Chipsatztreiber 7.04 für den B650 auf den Werkstatt-Stick (das B450-Paket kennt die IDs nicht). "
	s += "Stick einstecken, „Treiber aktualisieren“, Neustart (Code 14), Geräte-Manager prüfen, zweiter Start, herunterfahren. Ticket, Kunden informieren."
	return s
