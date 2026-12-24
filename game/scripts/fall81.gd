class_name Fall81
extends FallNotfall
## Auftrag 8.1: „Alle Dateien auf dem Server heißen .skrypt“ – Notfalltag (Kapitel 8): Azubi Jonas hat am PC auf
## Werkbank 3 einen Mailanhang „Lieferschein_4711.zip“ geöffnet. Die Erpressersoftware (fiktiv: „Schattenkrypt“)
## verschlüsselt über sein Netzlaufwerk die Freigabe \\fs01\daten, solange der PC am Netz hängt (`anteil` wächst
## mit der Spielzeit). Methode wie im Notfallmanagement (BSI-Empfehlungen):
## 1. erkennen: Lage am Werkstatt-PC (Stehpult): verschlüsselte Dateien, geöffnete Dateien auf fs01 = Quelle 10.20.0.57,
## 2. eindämmen: befallenen PC vom Netz trennen (Patchkabel ziehen oder Switch-Port 9 abschalten), NICHT ausschalten
##    (Arbeitsspeicher für die Forensik), Beweise sichern (Foto des Erpresserschreibens), Konto von Jonas zurücksetzen,
## 3. wiederherstellen: erst nach der Eindämmung, aus dem letzten sauberen Punkt (gestern 22:00); „heute 08:45“ ist
##    schon teilweise verschlüsselt (Falle); Gold = nur die verschlüsselten Dateien zurückholen (heutige Arbeit bleibt),
## 4. prüfen und melden: Stichprobe, befallenen PC offline neu aufsetzen, Werkstattleitung: Meldung nach DSGVO binnen
##    72 h, Anzeige bei der Polizei (Zentrale Ansprechstelle Cybercrime). Fallen: Lösegeld, ganzen Server abschalten.
## Fehlerkatalog: not-ransomware. Koordinaten: befallener PC am Stellplatz von Werkbank 3, Switch-Port 9 (Dose WB3-1).

const DATEIEN := 48200          ## Dateien auf \\fs01\daten
const START := 0.18             ## Anteil verschlüsselt bei Fallbeginn
const RATE := 0.00025           ## Anteil je Spielsekunde, solange der PC am Netz hängt (1,5 % je Minute)
const ANTEIL_HEUTE := 0.09      ## so viel war im Punkt „heute 08:45“ schon verschlüsselt
const PORT := 9                 ## Switch-Port der Dose WB3-1
const ENDUNG := ".skrypt"
const NOTIZ := "LIES_MICH_SCHATTENKRYPT.txt"

const FRAGEN_81 := [
	{"id": "was", "frage": "Was genau sehen die Kollegen?",
		"antwort": "Auf dem Laufwerk S: heißen plötzlich alle Dateien „.skrypt“, nichts geht mehr auf. In jedem Ordner liegt so eine LIES_MICH-Datei. Und es werden immer mehr!",
		"notiz": "Dateien auf \\\\fs01\\daten werden laufend verschlüsselt (Endung .skrypt), Erpresserschreiben in jedem Ordner. Läuft noch: Zeitdruck."},
	{"id": "wer", "frage": "Hat jemand heute etwas Ungewöhnliches geöffnet?",
		"antwort": "Jonas sagt, er hat um zwanzig nach acht einen Lieferschein aus einer Mail aufgemacht, da kam aber nur ein kurzes schwarzes Fenster. Er sitzt an Werkbank 3.",
		"notiz": "Verdacht: Anhang Lieferschein_4711.zip am PC von Jonas (Werkbank 3). Quelle am Server bestätigen."},
	{"id": "sicherung", "frage": "Wann lief die letzte Sicherung?",
		"antwort": "Jede Nacht um 22:00 auf das Sicherungs-NAS, seit dem Notfallplan auch morgens um 08:45 eine Zwischensicherung.",
		"notiz": "Punkte: gestern 22:00, heute 08:45 (Zwischensicherung). Anhang um 08:20 geöffnet: Prüfen, welcher Punkt noch sauber ist."},
	{"id": "plan", "frage": "Was steht im Notfallhandbuch?",
		"antwort": "Seite 3: „Befallenes Gerät sofort vom Netz trennen, nicht ausschalten. Wiederanlauf der Dateiablage binnen 45 Minuten.“",
		"notiz": "Notfallhandbuch: Gerät vom Netz, nicht ausschalten; RTO Dateiablage 45 min."},
	# Fangfragen
	{"id": "zahlen", "falle": true, "frage": "Sollen wir das Lösegeld zahlen? Dann ist es schnell vorbei.",
		"antwort": "Bist du verrückt? Dann wissen die, dass wir zahlen, und wer sagt, dass der Schlüssel überhaupt kommt?",
		"notiz": "Falle: Zahlen finanziert die Täter, garantiert nichts und macht zum nächsten Ziel. Polizei und BSI raten ab."},
	{"id": "aus", "falle": true, "frage": "Ich schalte einfach den Server ab, dann kann nichts mehr passieren, oder?",
		"antwort": "Dann steht aber die ganze Werkstatt, nicht nur Jonas. Geht das nicht gezielter?",
		"notiz": "Falle: Den ganzen Server abschalten legt alle lahm. Die Quelle isolieren."},
]

const ZEILEN_81 := [
	{"id": "fa", "text": "Notfall: Dateien auf \\\\fs01\\daten werden verschlüsselt (Endung .skrypt, Erpresserschreiben)"},
	{"id": "befund", "text": "Befund: Quelle ist der PC an Werkbank 3 (10.20.0.57, Konto jonas), Mailanhang Lieferschein_4711.zip"},
	{"id": "trennen", "text": "Befallenen PC vom Netz getrennt (nicht ausgeschaltet), Beweise gesichert"},
	{"id": "aus", "text": "Befallenen PC sofort ausgeschaltet"},
	{"id": "zahlen", "text": "Lösegeld bezahlt, Schlüssel angefordert"},
	{"id": "restore", "text": "Verschlüsselte Dateien aus der Sicherung von gestern 22:00 wiederhergestellt"},
	{"id": "restore_heute", "text": "Freigabe aus der Zwischensicherung von heute 08:45 wiederhergestellt"},
	{"id": "neu", "text": "PC an Werkbank 3 offline aus dem Werkstatt-Image neu aufgesetzt, Kennwort von jonas zurückgesetzt"},
	{"id": "test1", "text": "Test: Stichprobe auf \\\\fs01\\daten, keine .skrypt-Dateien mehr, Dateien öffnen sich"},
	{"id": "kunde", "text": "Werkstattleitung informiert: Meldung nach DSGVO binnen 72 h, Anzeige bei der Polizei"},
]

var anteil := START
var quelle := false           ## geöffnete Dateien auf fs01 gelesen: Quelle 10.20.0.57
var lage := false             ## Lage an der Freigabe angesehen
var schreiben := false        ## Erpresserschreiben am befallenen PC gesehen
var foto := false             ## Beweissicherung: Bildschirm fotografiert
var ausgeschaltet := false    ## befallenen PC vor der Neuinstallation ausgeschaltet
var server_aus := false       ## fs01 heruntergefahren (Falle)
var bezahlt := false
var wiederhergestellt := ""   ## "", "heute", "voll", "selektiv"
var heute_verloren := false   ## heutige, unverschlüsselte Änderungen beim Vollrestore überschrieben
var pc_neu := false
var kennwort_neu := false
var stichprobe := false
var _warnstufe := 0


func _init() -> void:
	last_line = "Notfall! Auf dem Server werden gerade alle Dateien verschlüsselt. Hilf uns, schnell!"


func auftrag_id() -> String:
	return "8.1"


func titel() -> String:
	return "Auftrag 8.1: „Alle Dateien auf dem Server heißen .skrypt“"


func richtzeit() -> float:
	return 5400.0


func rto() -> float:
	return 2700.0


func fragen() -> Array:
	return FRAGEN_81


func ticket_zeilen() -> Array:
	return ZEILEN_81


func ticket_nr() -> String:
	return "#20261224-81"


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "jonas"
	return pc


## Befallener PC von Jonas läuft auf Werkbank 3 an Dose WB3-1 (Switch-Port 9, VLAN 20).
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	werkstatt_pc_aufstellen(pc, c13, 2)
	pc.state = OfficePC.S.RUNNING


func _exit_tree() -> void:
	super()
	if Game.net:
		Game.net.abgeschaltet.erase(PORT)


## Hängt der befallene PC noch am Netz (Link, Strom, nicht neu aufgesetzt)?
func am_netz() -> bool:
	if Game.pc == null or Game.net == null or pc_neu:
		return false
	return Game.pc.state != OfficePC.S.OFF and bool(Game.net.pc_status(Game.pc)["link"])


func isoliert() -> bool:
	return not am_netz()


func _process(delta: float) -> void:
	var vorher := game_time
	super(delta)
	if not finished and not server_aus and am_netz():
		_verschluesseln(game_time - vorher)


## Zeitkosten (add_time) zählen auch: Wer am Netz lange überlegt, verliert mehr Dateien.
func add_time(sec: float) -> void:
	super(sec)
	if not finished and not server_aus and am_netz():
		_verschluesseln(sec)


func _verschluesseln(sek: float) -> void:
	if sek <= 0.0:
		return
	anteil = minf(1.0, anteil + sek * RATE)
	var stufe := int(anteil * 4.0)
	if stufe > _warnstufe:
		_warnstufe = stufe
		Game.msg("Verschlüsselt: %d %% der Dateien auf \\\\fs01\\daten – es werden immer mehr." % int(anteil * 100))


func _dienst_laeuft() -> bool:
	return anteil <= 0.0 and wiederhergestellt != "" and not server_aus and isoliert()


func dateien_verschluesselt() -> int:
	return int(round(anteil * DATEIEN))


func accept_device() -> void:
	super()
	last_line = "Mach, was nötig ist. Die Lage auf dem Server siehst du am Werkstatt-PC am Stehpult, Jonas' PC steht auf Werkbank 3."
	Game.msg("Ticket %s angelegt. Notfall: Werkstatt-PC (Stehpult) für Lage, Switch und Sicherung; Jonas' PC auf Werkbank 3." % ticket_nr())


# ---------------------------------------------------------------- Werkstatt-PC: Notfallkonsole

func werkstatt_pc_optionen() -> Array:
	return [["Notfall: Dateiserver fs01 (Freigabe, geöffnete Dateien)", konsole_server],
		["Notfall: Switch (Ports abschalten)", konsole_switch],
		["Notfall: Datensicherung (Wiederherstellen)", konsole_sicherung],
		["Notfall: Benutzerkonten", konsole_konto]]


func konsole_server() -> void:
	add_time(30)
	lage = true
	var t := "fs01 · Freigabe \\\\fs01\\daten (%s Dateien)\n\n" % _zahl(DATEIEN)
	if server_aus:
		t += "Der Server ist heruntergefahren. Keine Freigabe erreichbar."
	else:
		t += "Verschlüsselt (Endung %s): %s Dateien (%d %%)\n" % [ENDUNG, _zahl(dateien_verschluesselt()), int(anteil * 100)]
		if anteil > 0.0:
			t += "In jedem betroffenen Ordner: %s\n" % NOTIZ
		t += "\nGeöffnete Dateien (Sitzungen):\n"
		if am_netz():
			t += "  jonas      10.20.0.57   %d Dateien zum Schreiben geöffnet (…\\Aufträge\\2026\\*.docx -> *.docx%s)\n" % [180 + int(anteil * 300), ENDUNG]
			t += "  schroeder  10.20.0.21   2 Dateien gelesen\n"
			if not quelle:
				quelle = true
				log_event("fs01: geöffnete Dateien – jonas von 10.20.0.57 schreibt hunderte .skrypt-Dateien")
		else:
			t += "  schroeder  10.20.0.21   2 Dateien gelesen\n  (keine Sitzung mehr von 10.20.0.57)"
	var opts: Array = [["Aktualisieren", konsole_server]]
	if not server_aus:
		opts.append(["Server fs01 herunterfahren (alle Freigaben offline)", _server_abschalten])
	else:
		opts.append(["Server fs01 wieder starten", _server_starten])
	opts.append(["Zurück", Game.hud.close_dialog])
	Game.hud.show_dialog("Werkstatt-PC · fs01", t, opts, "", "Dateiserver")


func _server_abschalten() -> void:
	server_aus = true
	add_time(120)
	malus.append([-10, "Ganzen Dateiserver abgeschaltet statt die Quelle zu isolieren: Die ganze Werkstatt stand still."])
	log_event("fs01 heruntergefahren (alle Freigaben offline)")
	konsole_server()


func _server_starten() -> void:
	server_aus = false
	add_time(300)
	log_event("fs01 wieder gestartet")
	konsole_server()


func konsole_switch() -> void:
	add_time(20)
	var aus: bool = Game.net.abgeschaltet.has(PORT)
	var t := "Switch · Port %d (Patchpanel 9 · Dose WB3-1)\n\n" % PORT
	var st: Dictionary = Game.net.pc_status(Game.pc) if Game.pc else {}
	t += "Status: %s\n" % ("administrativ abgeschaltet (shutdown)" if aus else ("verbunden, 1000 Mbit/s, VLAN 20" if st.get("link", false) else "kein Link"))
	t += "MAC-Adresse am Port: %s" % (FensterCmd._mac(Game.pc) if st.get("link", false) else "–")
	var opts: Array = []
	if aus:
		opts.append(["Port %d wieder einschalten (no shutdown)" % PORT, func():
			Game.net.abgeschaltet.erase(PORT)
			add_time(20)
			log_event("Switch: Port %d wieder eingeschaltet" % PORT)
			konsole_switch()])
	else:
		opts.append(["Port %d abschalten (shutdown)" % PORT, port_abschalten])
	opts.append(["Zurück", Game.hud.close_dialog])
	Game.hud.show_dialog("Werkstatt-PC · Switch", t, opts, "", "Switch-Konsole")


func port_abschalten() -> void:
	var vorher := am_netz()
	Game.net.abgeschaltet[PORT] = true
	add_time(20)
	log_event("Switch: Port %d abgeschaltet%s" % [PORT, " – befallener PC isoliert" if vorher else ""])
	konsole_switch()


func konsole_sicherung() -> void:
	add_time(30)
	var t := "Datensicherung · Job „fs01 täglich“ (Sicherungs-NAS, unveränderliche Punkte 14 Tage)\n\n"
	t += "Wiederherstellungspunkte:\n  heute 08:45 (Zwischensicherung)   Erfolgreich, 1.250 geänderte Dateien\n"
	t += "  gestern 22:00                     Erfolgreich\n  vorgestern 22:00                  Erfolgreich\n\n"
	if wiederhergestellt != "":
		t += "Letzte Wiederherstellung: %s\n" % {"heute": "Punkt heute 08:45, ganze Freigabe", "voll": "Punkt gestern 22:00, ganze Freigabe", "selektiv": "Punkt gestern 22:00, nur verschlüsselte Dateien"}[wiederhergestellt]
	t += "Ziel: \\\\fs01\\daten (Original)"
	var opts: Array = [
		["Punkt heute 08:45: ganze Freigabe wiederherstellen", wiederherstellen.bind("heute")],
		["Punkt gestern 22:00: ganze Freigabe wiederherstellen (überschreibt alles)", wiederherstellen.bind("voll")],
		["Punkt gestern 22:00: nur verschlüsselte Dateien zurückholen, .skrypt und LIES_MICH löschen", wiederherstellen.bind("selektiv")],
		["Stichprobe: zehn Dateien auf \\\\fs01\\daten öffnen", stichprobe_machen],
		["Zurück", Game.hud.close_dialog]]
	Game.hud.show_dialog("Werkstatt-PC · Datensicherung", t, opts, "", "Wiederherstellung")


func wiederherstellen(art: String) -> void:
	if server_aus:
		Game.msg("fs01 ist heruntergefahren – das Ziel der Wiederherstellung ist nicht erreichbar.")
		return
	var dauer := 2400.0 if art != "selektiv" else 300.0 + anteil * 1800.0
	var aktiv := am_netz()
	add_time(dauer)
	stichprobe = false
	if aktiv:
		# Die Quelle läuft noch: Zurückgeholte Dateien werden sofort wieder verschlüsselt
		malus.append([-10, "Wiederherstellung gestartet, bevor die Quelle isoliert war: Die Dateien wurden erneut verschlüsselt."])
		log_event("Wiederherstellung (%s) – der befallene PC hängt noch am Netz, die Dateien werden erneut verschlüsselt" % art)
		Game.msg("Wiederherstellung fertig – aber schon während des Kopierens tauchen wieder .skrypt-Dateien auf.")
		anteil = maxf(anteil, 0.3)
		konsole_sicherung()
		return
	wiederhergestellt = art
	if art == "heute":
		anteil = ANTEIL_HEUTE
		log_event("Wiederherstellung aus dem Punkt heute 08:45 – darin waren schon %d %% verschlüsselt" % int(ANTEIL_HEUTE * 100))
		Game.msg("Wiederherstellung fertig – aber %s Dateien tragen weiter die Endung .skrypt: Der Punkt von 08:45 war schon befallen." % _zahl(dateien_verschluesselt()))
	else:
		anteil = 0.0
		heute_verloren = art == "voll"
		log_event("Wiederherstellung aus dem Punkt gestern 22:00 (%s)" % ("ganze Freigabe, heutige Änderungen überschrieben" if art == "voll" else "nur verschlüsselte Dateien"))
		Game.msg("Wiederherstellung fertig: keine .skrypt-Dateien mehr auf \\\\fs01\\daten.")
	konsole_sicherung()


func stichprobe_machen() -> void:
	add_time(120)
	if anteil > 0.0 or server_aus:
		Game.msg("Stichprobe: %s" % ("fs01 nicht erreichbar." if server_aus else "4 von 10 Dateien lassen sich nicht öffnen (.skrypt)."))
		return
	stichprobe = true
	log_event("Stichprobe: zehn Dateien geöffnet, alle in Ordnung%s" % (", heutige Änderungen fehlen" if heute_verloren else ""))
	Game.msg("Stichprobe: alle zehn Dateien öffnen sich.%s" % (" Zwei Angebote von heute Vormittag fehlen allerdings (Stand gestern 22:00)." if heute_verloren else ""))
	konsole_sicherung()


func konsole_konto() -> void:
	add_time(20)
	var t := "Benutzerkonten · jonas (Azubi)\n\nAngemeldet an: %s\nKennwort zuletzt geändert: %s" % ["10.20.0.57 (WB3-PC)" if am_netz() else "–", "heute (zurückgesetzt)" if kennwort_neu else "vor 41 Tagen"]
	var opts: Array = []
	if not kennwort_neu:
		opts.append(["Kennwort von jonas zurücksetzen, alle Sitzungen abmelden", kennwort_zuruecksetzen])
	opts.append(["Zurück", Game.hud.close_dialog])
	Game.hud.show_dialog("Werkstatt-PC · Benutzerkonten", t, opts, "", "Konten")


func kennwort_zuruecksetzen() -> void:
	kennwort_neu = true
	add_time(90)
	log_event("Konto jonas: Kennwort zurückgesetzt, Sitzungen abgemeldet")
	konsole_konto()


# ---------------------------------------------------------------- befallener PC (Werkbank 3)

func on_monitor_click(m) -> void:
	if pc_neu or Game.pc.state != OfficePC.S.RUNNING or m != bench.monitor:
		super(m)
		return
	if not schreiben:
		schreiben = true
		log_event("Erpresserschreiben am PC von Jonas gesehen")
	add_time(10)
	var t := "Der Desktop ist schwarz, in der Mitte ein Fenster:\n\n„SCHATTENKRYPT – Ihre Dateien wurden verschlüsselt.\nAlle Dokumente, Bilder und Datenbanken tragen die Endung .skrypt. Ohne unseren Schlüssel sind sie verloren.\nZahlen Sie 0,8 BTC innerhalb von 72 Stunden. Danach verdoppelt sich der Preis.\nAnleitung: %s“\n\n" % NOTIZ
	t += "Unten links ein schwarzes Konsolenfenster: lieferschein.js · Fortschritt %d %%" % int(anteil * 100)
	var opts: Array = []
	if not foto:
		opts.append(["Bildschirm mit dem Handy fotografieren (Beweissicherung)", fotografieren.bind(m)])
	opts.append(["Link zur Zahlungsseite öffnen", func():
		if not bezahlt:
			bezahlt = true
			malus.append([-15, "Zahlungsseite der Erpresser geöffnet: Kontakt mit den Tätern statt Wiederherstellung."])
			log_event("Zahlungsseite der Erpresser geöffnet")
		Game.hud.close_dialog()
		Game.msg("Der Browser öffnet eine Seite mit Countdown und Wallet-Adresse. Das hilft niemandem.")])
	opts.append(["PC offline aus dem Werkstatt-Image neu aufsetzen (Stick)", neu_aufsetzen])
	opts.append(["Am PC Platz nehmen", _platz_nehmen.bind(m)])
	opts.append(["Schließen", Game.hud.close_dialog])
	Game.hud.show_dialog("PC an Werkbank 3 (jonas)", t, opts, "JO", "befallener PC")


func fotografieren(m) -> void:
	foto = true
	add_time(20)
	log_event("Beweissicherung: Erpresserschreiben fotografiert (Uhrzeit, Hinweise der Täter)")
	on_monitor_click(m)


func _platz_nehmen(m) -> void:
	Game.hud.close_dialog()
	super.on_monitor_click(m)
	if Game.hud.bildschirm != null and Game.hud.bildschirm.os != null:
		Game.hud.bildschirm.os.meldung("SCHATTENKRYPT", "Ihre Dateien wurden verschlüsselt (Endung .skrypt).\nZahlen Sie 0,8 BTC innerhalb von 72 Stunden.\nAnleitung: %s\n\nlieferschein.js · Fortschritt %d %%" % [NOTIZ, int(anteil * 100)], "fehler")


func neu_aufsetzen() -> void:
	if am_netz():
		Game.hud.close_dialog()
		Game.msg("Erst vom Netz trennen: Solange der PC am Netz hängt, verschlüsselt er weiter – und ein frisches System würde sofort wieder angreifbar.")
		return
	pc_neu = true
	add_time(1800)
	log_event("PC an Werkbank 3 offline aus dem Werkstatt-Image neu aufgesetzt (Datenträger gelöscht)")
	Game.hud.close_dialog()
	Game.msg("Neuinstallation fertig: frisches Fenster OS, keine Spur von lieferschein.js. Der PC darf wieder ans Netz.")


func on_pc_off(clean: bool) -> void:
	if cur != null:
		cur["clean"] = clean
		cur = null
	if pc_neu or finished:
		return
	if not ausgeschaltet:
		ausgeschaltet = true
		malus.append([-5, "Befallenen PC ausgeschaltet: Spuren im Arbeitsspeicher (Prozess, Schlüssel) für die Forensik verloren. Besser: vom Netz trennen, laufen lassen."])
		log_event("Befallener PC %s ausgeschaltet" % ("ordnungsgemäß" if clean else "hart"))


# ---------------------------------------------------------------- Rückmeldung und Bewertung

func _ursache_bekannt() -> bool:
	return quelle or schreiben


func informieren_text() -> String:
	return "Meldung: Datenschutzverletzung binnen 72 h melden, Anzeige bei der Polizei"


func inform() -> void:
	informed = true
	add_time(120)
	last_line = "72 Stunden, Aufsichtsbehörde – stimmt, da sind Kundendaten drauf. Ich rufe gleich die Datenschutzbeauftragte an, und die Anzeige geht an die Zentrale Ansprechstelle Cybercrime. Danke!"
	log_event("Werkstattleitung informiert: Meldung nach Art. 33 DSGVO binnen 72 h, Anzeige bei der Polizei")
	talk_customer()


func _behoben() -> bool:
	return anteil <= 0.0 and wiederhergestellt in ["voll", "selektiv"] and not server_aus and isoliert()


func _quelle_sauber() -> bool:
	return pc_neu


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return quelle or schreiben
		"trennen":
			return isoliert() and not ausgeschaltet and foto
		"aus":
			return ausgeschaltet
		"zahlen":
			return false
		"restore":
			return wiederhergestellt in ["voll", "selektiv"]
		"restore_heute":
			return wiederhergestellt == "heute"
		"neu":
			return pc_neu and kennwort_neu
		"test1":
			return stichprobe
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var fc := _falsche_angaben()
	var doc_core: bool = doc.get("fa", false) and doc.get("restore", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and pc_neu and stichprobe and doc_core and doc.get("test1", false) and fc.is_empty() and not bezahlt
	var gold: bool = silver and wiederhergestellt == "selektiv" and quelle and not ausgeschaltet and foto and kennwort_neu \
		and doc.get("befund", false) and doc.get("trennen", false) and doc.get("neu", false) and informed and in_rto() and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Quelle isoliert, Dateien aus einem sauberen Punkt wiederhergestellt"],
		[pc_neu, "Befallenen PC offline neu aufgesetzt"],
		[stichprobe, "Stichprobe: Dateien öffnen sich"],
		[doc_core, "Ticket: Notfall und Wiederherstellung dokumentiert"],
		[fc.is_empty(), "Ticket: keine falschen Angaben"],
		[quelle, "Quelle am Server belegt (geöffnete Dateien: jonas, 10.20.0.57)"],
		[not ausgeschaltet and foto, "Sonderleistung: vom Netz getrennt statt ausgeschaltet, Beweise gesichert"],
		[wiederhergestellt == "selektiv", "Sonderleistung: nur verschlüsselte Dateien zurückgeholt, heutige Arbeit erhalten"],
		[kennwort_neu, "Konto von Jonas zurückgesetzt"],
		[informed, "Werkstattleitung: Meldepflicht (72 h) und Anzeige angesprochen"],
		_rto_kriterium(),
		[in_time, "Innerhalb der Richtzeit (%s / %s)" % [mmss(game_time), mmss(richtzeit())]],
	]
	return _ergebnis(medal, crit, fc)


func notfall_ziel() -> String:
	var lagezeile := "Verschlüsselt: %d %% der Dateien auf fs01%s" % [int(anteil * 100), " – es werden mehr!" if am_netz() and not server_aus else ""]
	if not ticket_created:
		return lagezeile + "\nMeister Schröder am Tresen: Was ist los?"
	if am_netz():
		return lagezeile + "\nQuelle finden und vom Netz trennen – nicht ausschalten."
	if not _behoben():
		return lagezeile + "\nQuelle ist isoliert. Jetzt aus einem sauberen Punkt wiederherstellen (Werkstatt-PC, Datensicherung)."
	if not pc_neu:
		return "Dateien sind zurück. Den befallenen PC offline neu aufsetzen, bevor er wieder ans Netz darf."
	if not stichprobe:
		return "Stichprobe auf \\\\fs01\\daten: Öffnen sich die Dateien?"
	return "Ticket [N], Meister informieren (Meldepflicht), Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Kurz fragen, was los ist und wer was geöffnet hat – jede Minute verschlüsselt weitere Dateien."
	if am_netz() and not quelle:
		return "Am Werkstatt-PC (Stehpult): fs01 > geöffnete Dateien zeigt, von welcher Adresse die Verschlüsselung kommt."
	if am_netz():
		return "Die Quelle ist 10.20.0.57 an Werkbank 3: Patchkabel am PC ziehen oder Switch-Port 9 abschalten. Nicht ausschalten – der Arbeitsspeicher ist ein Beweismittel."
	if not foto and not pc_neu:
		return "Bevor der PC neu aufgesetzt wird: Erpresserschreiben fotografieren (Klick auf den Monitor an Werkbank 3)."
	if not _behoben():
		return "Der Punkt von heute 08:45 lag schon nach Beginn der Verschlüsselung. Gestern 22:00 ist sauber – am besten nur die verschlüsselten Dateien zurückholen."
	if not pc_neu:
		return "Der PC an Werkbank 3 darf erst nach einer Neuinstallation wieder ans Netz: Monitor anklicken, offline neu aufsetzen."
	if not kennwort_neu:
		return "Das Konto von Jonas könnte mitgelesen worden sein: Kennwort zurücksetzen (Werkstatt-PC, Benutzerkonten)."
	if not stichprobe:
		return "Stichprobe: Dateien auf der Freigabe öffnen."
	if not informed:
		return "Kundendaten betroffen: Meldung an die Aufsichtsbehörde binnen 72 Stunden (Art. 33 DSGVO), Anzeige bei der Polizei."
	return super()


func _idealer_weg() -> String:
	var t := "Kurz fragen (was, wer hat etwas geöffnet, Sicherung, Notfallhandbuch). Am Werkstatt-PC fs01 > geöffnete Dateien: jonas von 10.20.0.57 schreibt .skrypt-Dateien. "
	t += "Sofort eindämmen: Patchkabel am PC an Werkbank 3 ziehen oder Switch-Port 9 abschalten – nicht ausschalten, nicht den ganzen Server. Erpresserschreiben fotografieren, kein Kontakt zu den Tätern. "
	t += "Wiederherstellen erst nach der Eindämmung, aus dem letzten sauberen Punkt (gestern 22:00; heute 08:45 war schon befallen) und nur die verschlüsselten Dateien, damit die unverschlüsselte Arbeit von heute bleibt. "
	t += "Kennwort von Jonas zurücksetzen, PC offline neu aufsetzen, Stichprobe. Werkstattleitung: Meldung nach Art. 33 DSGVO binnen 72 h, Anzeige bei der Zentralen Ansprechstelle Cybercrime. Ticket."
	return t


static func _zahl(n: int) -> String:
	var s := str(n)
	var r := ""
	while s.length() > 3:
		r = "." + s.substr(s.length() - 3) + r
		s = s.substr(0, s.length() - 3)
	return s + r
