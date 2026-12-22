class_name Clonezilla
extends RefCounted
## Clonezilla live (Open Source) vom Boot-Stick, Modus device-device (Auftrag 2.1): Datenträger 1:1 auf einen
## anderen klonen. Ablauf wie im echten Werkzeug, gekürzt: Modus, Beginner/Expert, Quelle, Ziel,
## im Expert-Modus Parameter -rescue (Lesefehler überspringen statt abbrechen), Sicherheitsabfrage.
## partclone kopiert nur belegte Blöcke. Eine Platte mit nicht lesbaren Sektoren bricht ohne -rescue ab.
## Wer Quelle und Ziel verwechselt, überschreibt die Kundendaten mit der leeren SSD.
## Quellen: clonezilla.org (device-device, Expert mode, „-rescue: continue reading next one when disk
## blocks read errors“). Keine Koordinaten; Anzeige als Text auf dem Monitor über GamingPC.bios_text().

const BELEGT_MB := 320000.0      ## belegte Daten auf der System-HDD
const MB_S := 85.0               ## Lesegeschwindigkeit der alternden HDD
const ABBRUCH_BEI := 0.38        ## erster nicht lesbarer Bereich
const LADEZEIT := 90.0           ## Spielsekunden vom Standard-Stick

var pc = null                    ## GamingPC
var schritt := "laden"           ## laden, modus, assistent, quelle, ziel, rescue, start, kopie, fertig, fehler
var auswahl := 0
var experte := false
var rescue := false
var quelle := ""
var ziel := ""
var fortschritt := 0.0           ## 0 … 1
var _t := 0.0
var meldung := ""


func _init(pc_) -> void:
	pc = pc_


func starten() -> void:
	schritt = "laden"
	_t = 0.0
	auswahl = 0
	meldung = ""
	if Game.fall:
		Game.fall.log_event("Clonezilla live vom Boot-Stick gestartet")


## Verstreichene Spielzeit (aus GamingPC._process, bereits mit Game.speed).
func zeit(sek: float) -> void:
	if schritt == "laden":
		_t += sek
		if _t >= Peripherie.boot_zeit(LADEZEIT):
			schritt = "modus"
	elif schritt == "kopie":
		var mb := BELEGT_MB if quelle == "sda" else 50.0
		fortschritt = minf(1.0, fortschritt + sek * MB_S / mb)
		var sp = pc.speicher
		if quelle == "sda" and sp.smart_defekt and not rescue and fortschritt >= ABBRUCH_BEI:
			fortschritt = ABBRUCH_BEI
			schritt = "fehler"
			auswahl = 0
			meldung = "partclone: Lesefehler auf /dev/sda1 (Sektor 412 113 920) – Input/output error.\nKlonvorgang abgebrochen. Ziel unvollständig."
			if Game.fall:
				Game.fall.log_event("Klon bei %d %% abgebrochen: Lesefehler auf der HDD (ohne -rescue)" % int(ABBRUCH_BEI * 100))
			return
		if fortschritt >= 1.0:
			_fertig()


func _fertig() -> void:
	var sp = pc.speicher
	schritt = "fertig"
	auswahl = 0
	if quelle == "sda":
		sp.ssd_geklont = true
		meldung = "Klon abgeschlossen: /dev/sda -> /dev/sdb.%s" % ("\n%d unlesbare Sektoren übersprungen (-rescue), siehe Log." % sp.smart_werte()["197"] if sp.smart_defekt else "")
		if Game.fall:
			Game.fall.log_event("Klon HDD -> SSD abgeschlossen%s" % (" (mit -rescue, unlesbare Sektoren übersprungen)" if rescue else ""))
	else:
		sp.hdd_geloescht = true
		meldung = "Klon abgeschlossen: /dev/sdb -> /dev/sda.\nDie HDD enthält jetzt den Inhalt der leeren SSD."
		if Game.fall:
			Game.fall.log_event("FEHLER: leere SSD auf die HDD geklont – Kundendaten überschrieben")


## Vorspulen (Tests): Zeit vergeht im Fall und im Werkzeug, höchstens bis zum nächsten Bildschirm.
func vorspulen(sek: float) -> void:
	while sek > 0.0 and schritt in ["laden", "kopie"]:
		var d := minf(10.0, sek)
		Game.add_time(d)
		zeit(d)
		sek -= d


func optionen() -> Array:
	var sp = pc.speicher
	match schritt:
		"modus":
			return [["device-image  (Datenträger als Image speichern)", "image"], ["device-device  (Datenträger direkt klonen)", "device"]]
		"assistent":
			return [["Beginner  (Standardparameter)", false], ["Expert  (eigene Parameter)", true]]
		"quelle", "ziel":
			var l: Array = []
			if sp.hdd_erkannt():
				l.append(["sda  500 GB  HDD (SATA1)", "sda"])
			if sp.ssd_erkannt():
				l.append(["sdb  500 GB  SSD (SATA2)", "sdb"])
			l.append(["sdc  16 GB  USB-Stick (Clonezilla live)", "sdc"])
			if schritt == "ziel":
				l = l.filter(func(o): return o[1] != quelle)
			return l
		"rescue":
			return [["-rescue  Lesefehler überspringen, weiterlesen", true], ["(ohne)  bei Lesefehler abbrechen", false]]
		"start":
			return [["y  Ja, Ziel überschreiben", true], ["n  Nein, abbrechen", false]]
		"fertig":
			return [["poweroff  ausschalten", "aus"], ["reboot  neu starten", "neu"]]
		"fehler":
			return [["Zurück zum Anfang", "neu"]]
	return []


func taste(code: int) -> void:
	var o := optionen()
	if o.is_empty():
		return
	match code:
		KEY_UP:
			auswahl = (auswahl + o.size() - 1) % o.size()
		KEY_DOWN:
			auswahl = (auswahl + 1) % o.size()
		KEY_ENTER, KEY_KP_ENTER:
			Game.add_time(Peripherie.eingabe_zeit(4))
			_waehlen(o[auswahl][1])


func _waehlen(v) -> void:
	meldung = ""
	auswahl = 0
	match schritt:
		"modus":
			if v == "image":
				meldung = "Kein Image-Speicher eingerichtet (Netzlaufwerk/USB-Platte). Für den Umzug: device-device."
			else:
				schritt = "assistent"
		"assistent":
			experte = v
			rescue = false
			schritt = "quelle"
		"quelle":
			if v == "sdc":
				meldung = "Der Boot-Stick selbst ist kein sinnvoller Quell-Datenträger."
			else:
				quelle = v
				schritt = "ziel"
		"ziel":
			if v == "sdc":
				meldung = "Ziel zu klein: 16 GB < 320 GB belegt."
			elif v == "":
				meldung = "Kein Zieldatenträger gefunden."
			else:
				ziel = v
				schritt = "rescue" if experte else "start"
		"rescue":
			rescue = v
			schritt = "start"
		"start":
			if v:
				schritt = "kopie"
				fortschritt = 0.0
				if Game.fall:
					Game.fall.log_event("Clonezilla device-device: %s -> %s%s" % [quelle, ziel, " (-rescue)" if rescue else ""])
			else:
				schritt = "modus"
		"fertig":
			pc.clonezilla_beenden(v == "neu")
		"fehler":
			schritt = "modus"


func text() -> String:
	var s := "Clonezilla live\n\n"
	match schritt:
		"laden":
			return s + "Lade vom USB-Stick ...\n\n(schnellere Boot-Sticks laden schneller)"
		"modus":
			s += "Modus wählen:\n"
		"assistent":
			s += "Assistent:\n"
		"quelle":
			s += "Quell-Datenträger (wird gelesen):\n"
		"ziel":
			s += "Ziel-Datenträger (wird ÜBERSCHRIEBEN):\n"
		"rescue":
			s += "Erweiterte Parameter:\n"
		"start":
			s += "WARNUNG: Alle Daten auf %s werden überschrieben!\nQuelle %s -> Ziel %s%s. Fortfahren?\n" % [ziel, quelle, ziel, "  (-rescue)" if rescue else ""]
		"kopie":
			var rest := (1.0 - fortschritt) * (BELEGT_MB if quelle == "sda" else 50.0) / MB_S
			return s + "partclone: %s -> %s%s\n\n%d %%   Restzeit ca. %d min\n\n(Zeitraffer [Z] – die Arbeitszeit läuft mit)" % [
				quelle, ziel, "  (-rescue)" if rescue else "", int(fortschritt * 100), int(ceil(rest / 60.0))]
		"fertig":
			s += meldung + "\n\n"
		"fehler":
			s += meldung + "\n\n"
	var o := optionen()
	for i in o.size():
		s += "%s %s\n" % [" >" if i == auswahl else "  ", o[i][0]]
	if meldung != "" and not schritt in ["fertig", "fehler"]:
		s += "\n" + meldung
	return s
