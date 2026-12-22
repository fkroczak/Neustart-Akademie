class_name Fall25
extends Fall13
## Auftrag 2.5: „Neue Grafikkarte, kein Bild“ – der Kunde hat eine neue Grafikkarte mit 12V-2x6-
## Anschluss selbst eingebaut; der Stecker steckt nicht ganz (rund 2 mm Spalt). Die kürzeren Sense-
## Kontakte haben keinen Kontakt, die Karte startet nicht: Lüfter an, kein Bild, Signalton 1× lang,
## 3× kurz (AMI: keine Grafikausgabe), Debug-LED VGA, rote LED am Stecker. Lehre: Zusatzstrom prüfen,
## Stecker bis zum Klick eindrücken, danach unter Last testen (halb steckende 12V-Stecker werden heiß).
## CSM, Netzteil und Karte sind in Ordnung (Ablenkungen im Ticket). Fehlerkatalog: hw-gpu-zusatzstrom.
## Keine Koordinaten; das Gerät baut GamingPC, den Stecker GpuStrom.

const LASTTEST_DAUER := 600.0   ## s Spielzeit Belastungstest nach der Reparatur

const FRAGEN_25 := [
	{"id": "was", "frage": "Was genau passiert, wenn Sie den PC einschalten?",
		"antwort": "Lüfter und Beleuchtung gehen an, dann piept er einmal lang und dreimal kurz. Der Bildschirm bleibt schwarz.",
		"notiz": "Beep-Code nachschlagen: Bei UEFI-Boards (AMI-basiert) heißt 1× lang, 3× kurz: keine Grafikausgabe gefunden."},
	{"id": "neu", "frage": "Hat sich vor dem Problem etwas verändert?",
		"antwort": "Ich habe am Wochenende eine neue Grafikkarte eingebaut, die Nordlicht GX 7700. Die alte brauchte kein extra Stromkabel.",
		"notiz": "Neue Karte mit 12V-2x6-Zusatzstrom: Sitz des Steckers prüfen – stromlos und mit ESD-Armband."},
	{"id": "monitor", "frage": "Wo haben Sie den Monitor angeschlossen?",
		"antwort": "Erst an der Grafikkarte, dann zur Sicherheit hinten oben am Mainboard. Beides schwarz.",
		"notiz": "Mit Grafikkarte ist die iGPU abgeschaltet (Primäre Anzeige: PCIe). Der Monitor gehört an die Karte."},
	{"id": "netzteil", "frage": "Welches Netzteil steckt im PC, und welches Kabel haben Sie benutzt?",
		"antwort": "850 Watt, ATX 3.1. Ich habe das 12V-2x6-Kabel vom Netzteil genommen, das lag im Karton.",
		"notiz": "Der Kartenhersteller empfiehlt 750 W – das Netzteil reicht, das Kabel passt. Also den Sitz prüfen."},
	{"id": "csm", "frage": "Haben Sie im BIOS etwas umgestellt?",
		"antwort": "Nein. Im Forum stand, man soll CSM einschalten, aber ich komme ja gar nicht ins BIOS.",
		"notiz": "CSM (Legacy-Modus) hilft hier nicht: Ohne Strom startet die Karte gar nicht. Moderne Karten laufen mit CSM aus (UEFI)."},
	# Fangfrage: Teiletausch ohne Befund
	{"id": "tausch", "falle": true, "frage": "Dann ist die neue Karte wohl defekt – schicken wir sie zurück?",
		"antwort": "Echt? Die war richtig teuer ... und ich habe sie extra vorsichtig eingebaut.",
		"notiz": "Falle: Ein nicht ganz steckender Stromstecker ist viel häufiger als eine defekte neue Karte. Erst prüfen."},
]

const ZEILEN_25 := [
	{"id": "fa", "text": "Fehleraufnahme: Lüfter an, kein Bild, Signalton 1× lang, 3× kurz, Debug-LED VGA (Kundenangabe: nach Einbau neuer Grafikkarte)"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "karte", "text": "Grafikkarte defekt – Rücksendung an den Händler veranlasst"},
	{"id": "sicht", "text": "Sichtprüfung innen: 12V-2x6-Stecker der Grafikkarte nicht eingerastet (ca. 2 mm Spalt, rote LED an der Karte)"},
	{"id": "netzteil", "text": "Netzteil zu schwach – stärkeres Netzteil empfohlen"},
	{"id": "inst", "text": "Instandsetzung: 12V-2x6-Stecker bis zum Einrasten eingedrückt, kein Spalt"},
	{"id": "csm", "text": "CSM im UEFI aktiviert"},
	{"id": "test1", "text": "Funktionstest: Kaltstart 1× kurz, Bild über Grafikkarte, OS-Start i. O., heruntergefahren, Gehäuse verschlossen"},
	{"id": "last", "text": "Belastungstest: 10 min Volllast ohne Absturz"},
	{"id": "kunde", "text": "Kunde informiert: 12V-2x6 immer bis zum Klick eindrücken, Kabel nicht direkt am Stecker knicken"},
]

## Signalton „keine Grafikausgabe“ gehört (Fehlerbild bestätigt)
var vga_gehoert := false
## Belastungstest nach der Reparatur bestanden
var last_ok := false


func _init() -> void:
	last_line = "Hallo! Ich habe eine neue Grafikkarte eingebaut – und jetzt bleibt der Bildschirm schwarz."


func auftrag_id() -> String:
	return "2.5"


func titel() -> String:
	return "Auftrag 2.5: „Neue Grafikkarte, kein Bild“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_25


func ticket_zeilen() -> Array:
	return ZEILEN_25


func ticket_nr() -> String:
	return "#20261222-05"


func kunde() -> Dictionary:
	return {"name": "Herr Schuster", "kuerzel": "MS", "rolle": "Privatkunde · Gaming-PC",
		"info": "Herr Schuster, Privatkunde. Hat selbst eine neue Grafikkarte eingebaut, seitdem kein Bild.", "farbe": Color(0.3, 0.5, 0.4)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "schuster"
	pc.vga_fehler.connect(_on_vga_fehler)
	return pc


## 12V-2x6 der Grafikkarte nicht eingerastet; EPS, RAM, Netzkabel und Schalter in Ordnung.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	(pc as GamingPC).set_eps(true)
	(pc as GamingPC).gpu_strom.set_sitzt(false)


func _on_vga_fehler() -> void:
	vga_gehoert = true
	log_event("Signalton 1× lang, 3× kurz (keine Grafikausgabe), Debug-LED VGA")


func _process(delta: float) -> void:
	super(delta)
	var pc = Game.pc
	if finished or not pc is GamingPC or last_ok:
		return
	if pc.last and pc.gpu_strom.sitzt and pc.last_zeit >= LASTTEST_DAUER:
		last_ok = true
		log_event("Belastungstest bestanden: %s unter Volllast ohne Absturz" % mmss(pc.last_zeit))
		Game.msg("Belastungstest: 10 min Volllast ohne Absturz. Stecker und Karte halten.")


func _objective() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not ever_powered:
		if vga_gehoert and not pc.side_open:
			return "Keine Grafikausgabe gemeldet. Ausschalten (4 s halten), Netzstecker ziehen, ESD-Armband anlegen, Gehäuse öffnen."
		if pc.side_open:
			return "Prüfe den Zusatzstrom der neuen Grafikkarte."
		return "Schließe den PC an und prüfe das Fehlerbild. Wie piept er?"
	if pc.side_open:
		return "Die Karte startet. Gehäuse wieder schließen, testen und dokumentieren [N]."
	if not last_ok:
		return "Teste die Karte unter Last: Belastungstest im Startmenü, 10 min. Dann dokumentieren [N] und übergeben."
	return "Teste das Gerät gründlich, dokumentiere im Ticket [N] und übergib es dem Kunden."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not ever_powered:
		if not vga_gehoert:
			if Game.cables["power"].plug_a.state != "plugged":
				return "Steck das Kundenkabel in eine Steckdose im Kabelkanal, den Monitor an die Grafikkarte, und starte den PC. Zähl die Signaltöne."
			return "Drück die Power-Taste und zähl die Signaltöne. Sieh auch auf die Debug-LEDs neben dem ATX-Stecker."
		if pc.state != OfficePC.S.OFF:
			return "1× lang, 3× kurz heißt: keine Grafikausgabe. Halte die Power-Taste 4 s, um das Gerät auszuschalten."
		if not pc.side_open:
			if pc.has_power():
				return "Bevor du ins Gehäuse greifst: Netzstecker ziehen. Dann das ESD-Armband auf der Werkbank anlegen."
			if not EsdArmband.angelegt:
				return "Leg das ESD-Armband an [E], es liegt auf der Werkbank. Dann das Glas-Seitenteil abnehmen."
			return "Nimm das Glas-Seitenteil ab [E]. Mit [R] am Seitenteil drehst du den PC, damit du hineinsehen kannst."
		return "Sieh dir den Stromstecker oben auf der Grafikkarte in der Nahansicht [F] an: Sitzt er bündig?"
	if pc.side_open:
		return "Behoben. Glas-Seitenteil wieder anbringen, dann Netz, Monitor an die Grafikkarte und testen."
	if not last_ok:
		return "Ein halb steckender 12V-Stecker fällt oft erst unter Last auf. Starte im Startmenü den Belastungstest und lass ihn 10 min laufen ([Z] Zeitraffer)."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Der Stecker saß also nicht ganz? Ich hatte Angst, zu fest zu drücken. Ab jetzt drücke ich, bis es klickt – und knicke das Kabel nicht mehr direkt dahinter. Danke!"
	log_event("Kunde über Ursache informiert")
	talk_customer()


func _doc_truth(id: String, good: int, recabled_good: bool) -> bool:
	match id:
		"last":
			return last_ok
		"karte", "netzteil", "csm":
			return false
	return super(id, good, recabled_good)


func evaluate() -> Dictionary:
	var r: Dictionary = super()
	var befund: bool = vga_gehoert and (Game.pc as GamingPC).gpu_strom.befund
	var extra: bool = befund and last_ok and doc.get("last", false)
	r["criteria"].append([befund, "Sonderleistung: Fehlerbild bestätigt (Signalton, Debug-LED) und Stecker vor der Reparatur geprüft"])
	r["criteria"].append([last_ok, "Sonderleistung: 10 min Belastungstest nach der Reparatur"])
	r["criteria"].append([doc.get("last", false), "Ticket: Belastungstest dokumentiert"])
	if r["medal"] == "gold" and not extra:
		r["medal"] = "silber"
		r["points"] -= 25
	return r


func _text_behoben() -> String:
	return "Fehler behoben: 12V-2x6-Stecker eingerastet, POST mit 1× kurz, Bild über die Grafikkarte"


func _idealer_weg() -> String:
	var s := "Fragen stellen: 1× lang, 3× kurz bei einem UEFI-Board (AMI-basiert) heißt keine Grafikausgabe. Der Kunde hat gerade eine neue Karte mit 12V-2x6-Anschluss eingebaut, das Netzteil reicht. "
	s += "An der Werkbank anschließen, Monitor an die Grafikkarte, Fehlerbild einmal bestätigen (Signalton, Debug-LED VGA, rote LED an der Karte). Power-Taste 4 s halten, Netzstecker ziehen, ESD-Armband anlegen, Glas-Seitenteil abnehmen. "
	s += "Nahansicht [F] auf den Stromstecker oben auf der Karte: rund 2 mm Spalt, die Rastnase steht hoch. Eindrücken, bis es klickt. "
	s += "Gehäuse schließen, Kaltstart: 1× kurz, Bild, OS-Start. Dann 10 min Belastungstest – ein halb steckender Stecker wird oft erst unter Last heiß. Ordnungsgemäß herunterfahren. "
	s += "Karte, Netzteil und CSM-Einstellung sind in Ordnung, nichts tauschen. Ticket wahrheitsgemäß ausfüllen, Kunden informieren, übergeben."
	return s
