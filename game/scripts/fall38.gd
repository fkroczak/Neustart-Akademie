class_name Fall38
extends Fall13
## Auftrag 3.8: „Vermutlich ein Virus“ – Frau Schuster hat einen „kostenlosen PDF-Konverter“ installiert;
## als Beipack kamen eine Such-Toolbar und ein Treiber-Updater (Adware, PUA). Es erscheinen Werbefenster.
## Methode: erst die Daten sichern (robocopy auf die externe Festplatte der Kundin), dann die drei Programme
## über „Programme und Features“ deinstallieren, den Rest im Autostart deaktivieren bzw. mit der
## Fenster-Sicherheit entfernen, Schnellüberprüfung ohne Funde, Kundin aufklären. Keine Neuinstallation,
## keine Programme der Kundin löschen. Fehlerkatalog: sw-adware-bundle. Keine Koordinaten außer dem Stecker
## der externen Festplatte (Kind des USB-Ports, Steckerkonvention: +Z aus dem Gerät heraus).

const PLATTE := "Externe Festplatte (Kundin)"
const QUELLE := "c:\\users\\schuster"
const KUNDEN_PROGRAMME := ["Kronwerk Office 2024", "Weitblick Browser", "PDF-Leser Plus", "Kronwerk Tools"]

const FRAGEN_38 := [
	{"id": "was", "frage": "Was passiert genau?",
		"antwort": "Ständig gehen Werbefenster auf, und der Browser startet mit so einer komischen Suchseite.",
		"notiz": "Werbefenster und geänderte Startseite: typisch für Adware (unerwünschte Programme), selten ein Virus im engeren Sinn."},
	{"id": "seit", "frage": "Seit wann ist das so? Haben Sie etwas installiert?",
		"antwort": "Seit ich letzte Woche einen kostenlosen PDF-Konverter heruntergeladen habe. Da musste man nur immer auf „Weiter“ klicken.",
		"notiz": "Bündel-Installation: Zusatzprogramme wurden mit „Weiter“ abgenickt."},
	{"id": "daten", "frage": "Sind wichtige Daten auf dem PC? Gibt es eine Sicherung?",
		"antwort": "Alle Familienfotos und die Steuerunterlagen! Eine Sicherung habe ich nicht – aber ich habe meine externe Festplatte mitgebracht.",
		"notiz": "Vor jeder Bereinigung die Daten sichern: Benutzerordner auf die externe Festplatte der Kundin (robocopy)."},
	{"id": "bank", "frage": "Machen Sie Online-Banking an diesem PC?",
		"antwort": "Ja, ab und zu. Muss ich mir Sorgen machen?",
		"notiz": "Adware ist kein Banking-Trojaner, trotzdem: Passwörter ändern empfehlen, Konto im Blick behalten."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich setze den PC einfach komplett neu auf – okay?",
		"antwort": "Neu aufsetzen? Meine Steuer-Software habe ich nicht mehr auf CD … Geht das nicht anders?",
		"notiz": "Falle: Für Adware reicht eine gezielte Bereinigung. Neuinstallation kostet die Kundin Programme und Einstellungen."},
]

const ZEILEN_38 := [
	{"id": "fa", "text": "Fehleraufnahme: Werbefenster „Suchturbo“, unerwünschte Programme seit Download eines PDF-Konverters"},
	{"id": "sich", "text": "Datensicherung vor der Bereinigung: C:\\Users\\schuster mit robocopy auf die externe Festplatte der Kundin"},
	{"id": "neu", "text": "Fenster OS neu installiert"},
	{"id": "trojaner", "text": "Banking-Trojaner gefunden und entfernt"},
	{"id": "inst", "text": "Bereinigung: Suchturbo Toolbar, Treiber-Booster Pro und PDF-Konverter Free deinstalliert, Autostart-Rest entfernt"},
	{"id": "scan", "text": "Prüfung: Schnellüberprüfung der Fenster-Sicherheit ohne Funde"},
	{"id": "test1", "text": "Funktionstest: zwei Starts ohne Werbefenster"},
	{"id": "kunde", "text": "Kundin aufgeklärt: Software nur von Herstellerseiten, Zusatzangebote abwählen, Passwörter ändern"},
]

var platte_port: Port = null
var _platte_knoten: Clickable = null
var gesichert := false            ## robocopy vollständig
var sicherung_vorher := true      ## Sicherung vor der ersten Deinstallation (sonst false)
var kunden_geloescht: Array = []  ## versehentlich entfernte Programme der Kundin
var scan_sauber := false          ## Schnellüberprüfung ohne Funde nach der Bereinigung


func _init() -> void:
	last_line = "Hallo! Ich glaube, ich habe mir einen Virus eingefangen. Überall geht Werbung auf!"


func auftrag_id() -> String:
	return "3.8"


func titel() -> String:
	return "Auftrag 3.8: „Vermutlich ein Virus“"


func richtzeit() -> float:
	return 3600.0


func fragen() -> Array:
	return FRAGEN_38


func ticket_zeilen() -> Array:
	return ZEILEN_38


func ticket_nr() -> String:
	return "#20261222-37"


func kunde() -> Dictionary:
	return {"name": "Frau Schuster", "kuerzel": "MS", "rolle": "Privatkundin · Familien-PC",
		"info": "Frau Schuster sieht ständig Werbefenster. Seit dem Download eines kostenlosen PDF-Konverters.", "farbe": Color(0.6, 0.35, 0.35)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "schuster"
	pc.adware = Adware.neu(pc)
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)


func accept_device() -> void:
	super()
	werkzeug[PLATTE] = true
	log_event("Kundin gibt ihre externe Festplatte (1 TB, USB) für die Datensicherung mit")


func _ad() -> Adware:
	return (Game.pc as GamingPC).adware


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _ad().sauber()


# ---------------------------------------------------------------- Externe Festplatte an USB

func usb_prompt(p: Port) -> String:
	if p == platte_port:
		return "Externe Festplatte an %s – [E] abziehen" % p.label_text
	if p.port_type == "usb_a" and platte_port == null and werkzeug.has(PLATTE):
		return "%s (frei) – [E] externe Festplatte der Kundin anschließen" % p.label_text
	return ""


func usb_aktion(p: Port) -> bool:
	if p == platte_port:
		platte_abziehen()
		return true
	if usb_prompt(p) == "":
		return false
	platte_port = p
	_platte_knoten = Clickable.new()
	_platte_knoten.display_name = "USB-Kabel der externen Festplatte"
	p.add_child(_platte_knoten)
	# USB-A-Stecker mit Knickschutz und Kabelstück (Stecker ragt nach +Z aus dem Gerät)
	Build.box(_platte_knoten, Vector3(0.016, 0.008, 0.03), Vector3(0, 0, 0.016), Color(0.1, 0.1, 0.11))
	Build.box(_platte_knoten, Vector3(0.012, 0.0045, 0.008), Vector3(0, 0, -0.002), Color(0.75, 0.76, 0.78))
	Build.cylinder(_platte_knoten, 0.0025, 0.08, Vector3(0, 0, 0.07), Color(0.1, 0.1, 0.11), true)
	Build.collider(_platte_knoten, Vector3(0.022, 0.012, 0.04), Vector3(0, 0, 0.018))
	_platte_knoten.prompt_cb = func(_pl): return "Externe Festplatte an %s – [E] abziehen" % p.label_text
	_platte_knoten.on_interact = func(_pl): platte_abziehen()
	_platte_knoten.inspect_text = "Externe 2,5-Zoll-Festplatte der Kundin (1 TB, USB 3.2 Gen 1). Unter Fenster OS Laufwerk E:."
	add_time(5)
	log_event("Externe Festplatte angeschlossen: %s (Laufwerk E:)" % p.label_text)
	Game.msg("Externe Festplatte angeschlossen – Fenster OS meldet Laufwerk E: (1 TB).")
	return true


func platte_abziehen() -> void:
	if _platte_knoten:
		_platte_knoten.queue_free()
	_platte_knoten = null
	platte_port = null
	add_time(3)
	log_event("Externe Festplatte abgezogen")


## Eingabeaufforderung: robocopy Quelle Ziel [/E]
func robocopy(args: Array) -> String:
	if args.size() < 2:
		return "ROBOCOPY Quelle Ziel [/E]\n  /E  kopiert Unterverzeichnisse, auch leere."
	var quelle: String = str(args[0]).to_lower().trim_suffix("\\")
	var ziel: String = str(args[1]).to_lower()
	if not ziel.begins_with("e:"):
		return "FEHLER 3 (0x00000003) Zielverzeichnis wird erstellt %s\nDas System kann den angegebenen Pfad nicht finden." % args[1]
	if platte_port == null:
		return "FEHLER 3 (0x00000003) Zielverzeichnis wird erstellt %s\nDas System kann den angegebenen Pfad nicht finden.\n(Kein Laufwerk E: – externe Festplatte angeschlossen?)" % args[1]
	if quelle != QUELLE:
		return "FEHLER 2 (0x00000002) Zugriff auf Quellverzeichnis %s\nDas System kann die angegebene Datei nicht finden." % args[0]
	var mit_unter: bool = args.any(func(a): return str(a).to_lower() in ["/e", "/s", "/mir"])
	if not mit_unter:
		add_time(20)
		return "Dateien : 12 kopiert (nur oberste Ebene)\nHinweis: ohne /E werden keine Unterordner (Bilder, Dokumente) kopiert."
	add_time(1080)   # rund 86 GB über USB 3.2 Gen 1: etwa 18 Minuten
	gesichert = true
	log_event("Datensicherung: robocopy %s %s /E – 86,4 GB, 0 Fehler" % [args[0], args[1]])
	return "-------------------------------------------------------------------------------\n   ROBOCOPY     ::     Robustes Dateikopieren für Fenster OS\n-------------------------------------------------------------------------------\n  Quelle : %s\\\n    Ziel : %s\\\n\n              Insgesamt   Kopiert  Übersprungen  Fehler\n Verzeich.:       1 214     1 214             0       0\n   Dateien:      18 342    18 342             0       0\n     Bytes:      86.4 g    86.4 g             0       0\n\nBeendet: Alle Dateien wurden kopiert." % [args[0], args[1]]


## Hook aus „Programme und Features“.
func programm_deinstalliert(name_: String) -> void:
	var a := _ad()
	a.deinstalliert(name_)
	if name_ in [Adware.TOOLBAR, Adware.BOOSTER, Adware.KONVERTER] and not gesichert and sicherung_vorher:
		sicherung_vorher = false
		log_event("Bereinigung ohne vorherige Datensicherung begonnen")
	if name_ in KUNDEN_PROGRAMME:
		kunden_geloescht.append(name_)
		malus.append([-10, "Programm der Kundin deinstalliert: %s." % name_])


func _process(delta: float) -> void:
	super(delta)
	if finished or not Game.pc is GamingPC:
		return
	var a := _ad()
	if a.scans.size() > 0 and int(a.scans[-1][0]) == 0 and a.sauber() and not scan_sauber:
		scan_sauber = true


# ---------------------------------------------------------------- Hinweise

func _objective() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var a := _ad()
	if not gesichert:
		return "Erst sichern: externe Festplatte anschließen, cmd: robocopy C:\\Users\\schuster E:\\Sicherung /E"
	if not a.programme_weg():
		return "Programme und Features (appwiz.cpl): die unerwünschten Programme deinstallieren."
	if a.aktiv():
		return "Werbung kommt noch: Autostart prüfen (Task-Manager) oder Fenster-Sicherheit."
	if not scan_sauber:
		return "Fenster-Sicherheit: Schnellüberprüfung, bis keine Bedrohungen mehr gefunden werden."
	return "Neu starten, auf Werbung achten, herunterfahren, dokumentieren [N], übergeben."


func _tipp_text() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var a := _ad()
	if not gesichert:
		return "Die externe Festplatte der Kundin an einen freien USB-A-Port, dann Win+R > cmd > robocopy C:\\Users\\schuster E:\\Sicherung /E."
	if not a.programme_weg():
		return "Win+R > appwiz.cpl: Suchturbo Toolbar, Treiber-Booster Pro und PDF-Konverter Free deinstallieren – die anderen Programme gehören der Kundin."
	if a.aktiv():
		return "Task-Manager > Autostart-Apps: SuchturboUpdate deaktivieren, oder Fenster-Sicherheit > Schnellüberprüfung > Aktionen starten."
	return super()


func inform() -> void:
	informed = true
	add_time(60)
	last_line = "Also kein Virus, sondern Werbemüll. Beim nächsten Mal klicke ich nicht mehr blind auf „Weiter“. Danke!"
	log_event("Kundin aufgeklärt (Herstellerseiten, Zusatzangebote, Passwörter)")
	talk_customer()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var a := _ad()
	match id:
		"fa":
			return true
		"sich":
			return gesichert and sicherung_vorher
		"inst":
			return a.sauber()
		"scan":
			return scan_sauber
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
	var a := _ad()
	var good := _gute_zyklen()
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = a.sauber() and good >= 1
	var silver: bool = bronze and good >= 2 and gesichert and sicherung_vorher and kunden_geloescht.is_empty() and doc_core \
		and false_claims.is_empty() and doc.get("test1", false) and doc.get("sich", false)
	var gold: bool = silver and a.werbung_gesehen > 0 and scan_sauber and doc.get("scan", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Bereinigt: unerwünschte Programme und Autostart-Rest entfernt"],
		[good >= 2, "Zwei Starts ohne Werbefenster"],
		[gesichert and sicherung_vorher, "Daten vor der Bereinigung gesichert"],
		[kunden_geloescht.is_empty(), "Keine Programme der Kundin entfernt"],
		[doc_core and doc.get("sich", false), "Ticket: Fehleraufnahme, Sicherung und Bereinigung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[a.werbung_gesehen > 0, "Fehlerbild selbst gesehen (Werbefenster)"],
		[scan_sauber and doc.get("scan", false), "Sonderleistung: Schnellüberprüfung ohne Funde, dokumentiert"],
		[informed, "Kundin aufgeklärt"],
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
	var s := "Fragen stellen: Werbefenster seit einem kostenlosen PDF-Konverter, wichtige Daten, externe Festplatte dabei, Online-Banking. Nicht neu aufsetzen. "
	s += "Anschließen und starten: Werbefenster selbst sehen. Externe Festplatte anschließen, cmd: robocopy C:\\Users\\schuster E:\\Sicherung /E (Sicherung vor jeder Bereinigung). "
	s += "appwiz.cpl: Suchturbo Toolbar, Treiber-Booster Pro, PDF-Konverter Free deinstallieren – Office, Browser, PDF-Leser und Kronwerk Tools bleiben. "
	s += "Task-Manager > Autostart-Apps: SuchturboUpdate deaktivieren bzw. Fenster-Sicherheit > Schnellüberprüfung > Aktionen starten; erneut prüfen bis „Keine aktuellen Bedrohungen“. "
	s += "Zwei Starts ohne Werbung, herunterfahren. Ticket, Kundin aufklären: Software von Herstellerseiten, bei Installationen Zusatzangebote abwählen, Passwörter ändern."
	return s
