class_name Fall14
extends Fall13
## Auftrag 1.4: „Piept und startet nicht“ – nach einer RAM-Aufrüstung sitzt der neue Riegel in
## Steckplatz B2 nicht richtig (Halteklammer offen). Der POST bricht mit dem Speicher-Signalton ab:
## UEFI (AMI-basiert) 1× lang, 2× kurz, Debug-LED DRAM (Quelle: ASUS-FAQ 1029959, Beep-Tabelle).
## Fehlerkatalog: hw-ram-nicht-eingerastet. Sicheres Arbeiten (stromlos, ESD) und Bewertung wie Fall13.
## Keine Koordinaten; das Gerät baut GamingPC.

const FRAGEN_14 := [
	{"id": "was", "frage": "Was genau passiert, wenn Sie den PC einschalten?",
		"antwort": "Die Lüfter laufen, dann piept er: einmal lang, zweimal kurz – immer wieder. Der Bildschirm bleibt schwarz.",
		"notiz": "Beep-Code nachschlagen, nicht raten: Bei UEFI-Boards (AMI-basiert) heißt 1× lang, 2× kurz: Arbeitsspeicher."},
	{"id": "seit", "frage": "Hat sich vor dem Problem etwas verändert?",
		"antwort": "Ich habe gestern einen zweiten 16-GB-Riegel nachgekauft und eingesteckt. Der ging ziemlich schwer rein.",
		"notiz": "RAM nachgerüstet: Sitz der Riegel und der Halteklammern prüfen – stromlos und mit ESD-Armband."},
	{"id": "slot", "frage": "In welchen Steckplatz haben Sie den neuen Riegel gesteckt?",
		"antwort": "In den ganz außen, so wie es im Handbuch für zwei Riegel steht.",
		"notiz": "Laut Handbuch A2 und B2 für Dual-Channel – der Steckplatz stimmt. Also den Sitz prüfen."},
	{"id": "daten", "frage": "Sind wichtige Daten auf dem Gerät – gibt es eine Sicherung?",
		"antwort": "Nur Spiele und ein paar Dokumente. Die Dokumente liegen auch in der Cloud.",
		"notiz": "Datensicherung ansprechen ist professionell (Haftung, DSGVO)."},
	# Fangfrage: Teiletausch ohne Befund
	{"id": "tausch", "falle": true, "frage": "Dann ist der neue Riegel defekt – soll ich gleich einen anderen bestellen?",
		"antwort": "Der ist doch nagelneu ... kann der schon kaputt sein?",
		"notiz": "Falle: Ein nicht eingerasteter Riegel ist viel häufiger als ein defekter. Erst den Sitz prüfen, dann tauschen."},
]

const ZEILEN_14 := [
	{"id": "fa", "text": "Fehleraufnahme: Gerät piept 1× lang, 2× kurz, kein Bild (Kundenangabe: nach RAM-Aufrüstung)"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "ram_defekt", "text": "Neuer RAM-Riegel defekt – ersetzt"},
	{"id": "sicht", "text": "Sichtprüfung innen: RAM-Riegel in Steckplatz B2 nicht eingerastet (Halteklammer offen)"},
	{"id": "slot", "text": "RAM-Riegel in andere Steckplätze umgesteckt"},
	{"id": "inst", "text": "Instandsetzung: Riegel eingedrückt, beide Halteklammern eingerastet"},
	{"id": "cmos", "text": "CMOS zurückgesetzt (Clear CMOS)"},
	{"id": "test1", "text": "Funktionstest: Kaltstart 1× kurz, Bild, OS-Start i. O., ordnungsgemäß heruntergefahren, Gehäuse verschlossen"},
	{"id": "mb", "text": "Mainboard defekt – Austausch empfohlen"},
	{"id": "kunde", "text": "Kunde informiert: Riegel drücken, bis beide Halteklammern hörbar einrasten"},
]

## Speicher-Signalton gehört (Fehlerbild bestätigt)
var piep_gehoert := false


func _init() -> void:
	last_line = "Hallo! Mein PC piept nur noch und startet nicht. Dabei habe ich ihn doch nur aufgerüstet ..."


func auftrag_id() -> String:
	return "1.4"


func titel() -> String:
	return "Auftrag 1.4: „Piept und startet nicht“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_14


func ticket_zeilen() -> Array:
	return ZEILEN_14


func ticket_nr() -> String:
	return "#20261221-04"


func kunde() -> Dictionary:
	return {"name": "Herr Krüger", "kuerzel": "HK", "rolle": "Privatkunde · Gaming-PC",
		"info": "Herr Krüger, Privatkunde. Hat seinen Gaming-PC nach einer RAM-Aufrüstung mitgebracht.", "farbe": Color(0.55, 0.45, 0.2)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "krueger"
	pc.ram_fehler.connect(_on_ram_fehler)
	return pc


## Neuer Riegel in B2 nicht eingerastet; EPS, Netzkabel und Schalter in Ordnung.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	(pc as GamingPC).set_eps(true)
	(pc as GamingPC).set_ram_lose("B2", true)


func _on_ram_fehler() -> void:
	piep_gehoert = true
	log_event("Signalton 1× lang, 2× kurz (Arbeitsspeicher), Debug-LED DRAM")


func _objective() -> String:
	var pc = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not ever_powered:
		if piep_gehoert and not pc.side_open:
			return "Speicherfehler gemeldet. Ausschalten (4 s halten), Netzstecker ziehen, ESD-Armband anlegen, Gehäuse öffnen."
		if pc.side_open:
			return "Prüfe die RAM-Riegel und ihre Halteklammern."
		return "Schließe den PC an und prüfe das Fehlerbild. Wie piept er?"
	if pc.side_open:
		return "Der PC startet. Gehäuse wieder schließen, testen und dokumentieren [N]."
	return "Teste das Gerät gründlich, dokumentiere im Ticket [N] und übergib es dem Kunden."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not ever_powered:
		if not piep_gehoert:
			if Game.cables["power"].plug_a.state != "plugged":
				return "Steck das Kundenkabel in eine Steckdose im Kabelkanal und starte den PC. Hör genau auf die Signaltöne."
			return "Drück die Power-Taste und zähl die Signaltöne: lang und kurz. Die Tabelle der Beep-Codes verrät das Bauteil."
		if pc.state != OfficePC.S.OFF:
			return "1× lang, 2× kurz heißt Arbeitsspeicher. Halte die Power-Taste 4 s, um das Gerät auszuschalten."
		if not pc.side_open:
			if pc.has_power():
				return "Bevor du ins Gehäuse greifst: Netzstecker ziehen. Dann das ESD-Armband auf der Werkbank anlegen."
			if not EsdArmband.angelegt:
				return "Leg das ESD-Armband an [E], es liegt auf der Werkbank. Dann das Glas-Seitenteil abnehmen."
			return "Nimm das Glas-Seitenteil ab [E]. Mit [R] am Seitenteil drehst du den PC, damit du hineinsehen kannst."
		return "Sieh dir die RAM-Riegel in der Nahansicht [F] an: Sind bei beiden die Halteklammern zu?"
	if pc.side_open:
		return "Behoben. Glas-Seitenteil wieder anbringen, dann Netz, Monitor (an die Grafikkarte) und testen."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Ach, der saß gar nicht richtig? Ich hatte Angst, zu fest zu drücken. Beim nächsten Mal drücke ich, bis beide Klammern klicken. Danke!"
	log_event("Kunde über Ursache informiert")
	talk_customer()


func _text_behoben() -> String:
	return "Fehler behoben: RAM-Riegel eingerastet, POST mit 1× kurz"


func _idealer_weg() -> String:
	var s := "Fragen stellen: 1× lang, 2× kurz bei einem UEFI-Board (AMI-basiert) heißt Arbeitsspeicher. Der Kunde hat gerade einen Riegel nachgerüstet, laut Handbuch in A2/B2 – der Steckplatz stimmt. "
	s += "An der Werkbank anschließen und das Fehlerbild einmal bestätigen (Signalton, Debug-LED DRAM). Power-Taste 4 s halten, Netzstecker ziehen, ESD-Armband anlegen, Glas-Seitenteil abnehmen. "
	s += "Nahansicht [F] auf die Riegel: Der in B2 steht schief, die obere Halteklammer ist offen. Eindrücken, bis beide Klammern einrasten. "
	s += "Gehäuse schließen, Netz und Monitor an die Grafikkarte, Kaltstart: 1× kurz, Bild, OS-Start, ordnungsgemäß herunterfahren. "
	s += "Riegel, Mainboard und BIOS-Einstellungen sind in Ordnung, nichts tauschen. Ticket wahrheitsgemäß ausfüllen, Kunden informieren, übergeben."
	return s
