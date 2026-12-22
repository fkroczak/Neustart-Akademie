class_name KundenAppServer
extends RefCounted
## Anwendungsserver SRV-APP01 der Kundendomäne (Auftrag 4.13, `Kundendomaene.app`, sonst null). Dort läuft der
## Dienst „KanzleiAkte Sync“ – eingerichtet unter dem persönlichen Konto von Herrn Kaiser. Seit er sein Kennwort
## geändert hat, versucht der Dienst alle 30 Minuten mit dem alten Kennwort zu starten: Nach 5 Fehlversuchen sperrt
## der Domänencontroller das Konto (Ereignis 4740 mit Aufrufercomputername SRV-APP01, vorher 4771 Kerberos-
## Vorauthentifizierung fehlgeschlagen). Behebung: Dienst unter einem eigenen Dienstkonto (Kennwort ohne
## Änderungspflicht, Zugriff auf \\SRV-DC01\Akten über eine Gruppe), Konto entsperren. Keine Geometrie.

const NAME := "SRV-APP01"
const IP_ADRESSE := "192.168.50.20"
const DIENST := "KanzleiAkte Sync"
const DIENST_BESCHR := "Gleicht \\\\SRV-DC01\\Akten mit dem Dokumentenmanagement ab"
const VERSUCH_SEK := 1800.0       ## der Dienst versucht alle 30 Minuten neu zu starten (Wiederherstellungsoption)
const SYSTEM := "Lokales System"
const INHABER := "t.kaiser"        ## ist im Büro und kann sein eigenes Kennwort eintippen

var d                              ## Kundendomaene
var konto := "t.kaiser"            ## „Anmelden als“: Anmeldename oder SYSTEM
var kennwort_ok := false           ## hinterlegtes Kennwort passt zum Konto
var status := "Beendet"
var letzter_fehler := "Fehler 1069: Der Dienst wurde aufgrund eines Anmeldefehlers nicht gestartet."
var timer := 0.0
var dc_ereignisse: Array = []      ## Sicherheitsprotokoll von SRV-DC01: [Ebene, Zeit, Quelle, ID, Beschreibung]
var sperren := 0                   ## Sperrungen durch den Dienst seit Spielbeginn


static func neu(dom) -> KundenAppServer:
	var s := KundenAppServer.new()
	s.d = dom
	for vorher in [85, 55, 25]:      # die Sperren des Vormittags, im Abstand des Neustartversuchs
		s._fehlversuche_protokollieren(s._zeit_text(int(Fall1.START_CLOCK) - vorher * 60 - 17))
	return s


## Datum und Uhrzeit wie im Protokoll, passend zur Uhr in der Taskleiste.
func _zeit_text(sek: int) -> String:
	var dt := Time.get_date_dict_from_system()
	return "%02d.%02d.%d %02d:%02d:%02d" % [dt["day"], dt["month"], dt["year"], sek / 3600 % 24, (sek / 60) % 60, sek % 60]


func _uhr() -> String:
	return _zeit_text(int(Fall1.START_CLOCK + (Game.fall.game_time if Game.fall else 0.0)))


func _fehlversuche_protokollieren(zeit: String) -> void:
	for i in 5:
		dc_ereignisse.append(["Überwachung gescheitert", zeit, "Microsoft-Fenster-Sicherheit", "4771",
			"Fehler bei der Kerberos-Vorauthentifizierung. Kontoname: %s · Clientadresse: ::ffff:%s · Fehlercode: 0x18 (falsches Kennwort)" % [konto, IP_ADRESSE]])
	dc_ereignisse.append(["Überwachung erfolgreich", zeit, "Microsoft-Fenster-Sicherheit", "4740",
		"Ein Benutzerkonto wurde gesperrt. Kontoname: %s · Aufrufercomputername: %s" % [konto, NAME]])


## Spielzeit läuft: Der Dienst versucht neu zu starten und sperrt das Konto, solange das Kennwort nicht passt.
func zeit(delta: float) -> void:
	if status == "Wird ausgeführt" or konto == SYSTEM or kennwort_ok:
		return
	timer += delta
	if timer < VERSUCH_SEK:
		return
	timer = 0.0
	var b = d.finde(konto)
	if b == null or b["gesperrt"]:
		return
	b["gesperrt"] = true
	b["fehlversuche"] = 5
	sperren += 1
	_fehlversuche_protokollieren(_uhr())
	if Game.fall:
		Game.fall.log_event("AD: Konto %s erneut gesperrt (Aufrufer %s)" % [konto, NAME])
		if Game.fall.has_method("konto_gesperrt"):
			Game.fall.konto_gesperrt(konto)


## „Anmelden als“ setzen. kw = eingegebenes Kennwort; bei Herrn Kaiser tippt er es selbst ein (kw = "*selbst*").
func anmelden_setzen(neu_konto: String, kw: String) -> String:
	status = "Beendet"
	timer = 0.0
	if neu_konto == SYSTEM:
		konto = SYSTEM
		kennwort_ok = true
		Game.add_time(Peripherie.eingabe_zeit(20))
		_log("Anmelden als: Lokales System")
		return ""
	var b = d.finde(neu_konto)
	if b == null:
		return "Das Konto wurde nicht gefunden."
	konto = b["sam"]
	kennwort_ok = (kw == "*selbst*" and konto == INHABER) or (kw != "" and kw == str(b["kennwort"]))
	Game.add_time(Peripherie.eingabe_zeit(40))
	_log("Anmelden als: %s\\%s%s" % [Kundendomaene.NETBIOS, konto, "" if kennwort_ok else " (Kennwort passt nicht)"])
	return ""


## Dienst starten: Anmeldung prüfen, dann Zugriff auf die Aktenablage.
func starten() -> String:
	Game.add_time(15)
	if konto != SYSTEM:
		var b = d.finde(konto)
		if b["gesperrt"]:
			letzter_fehler = "Fehler 1909: Das angegebene Konto ist gesperrt und kann nicht für die Anmeldung verwendet werden."
		elif not kennwort_ok:
			letzter_fehler = "Fehler 1069: Der Dienst wurde aufgrund eines Anmeldefehlers nicht gestartet."
		elif b["aendern"]:
			letzter_fehler = "Fehler 1907: Das Kennwort des Benutzers muss vor der ersten Anmeldung geändert werden."
		elif not b["aktiviert"]:
			letzter_fehler = "Fehler 1331: Das Konto ist deaktiviert."
		else:
			letzter_fehler = ""
		if letzter_fehler != "":
			status = "Beendet"
			_log("Start fehlgeschlagen – " + letzter_fehler)
			return letzter_fehler
	status = "Wird ausgeführt"
	letzter_fehler = "" if akten_zugriff() else "Synchronisierung: Zugriff verweigert auf \\\\SRV-DC01\\Akten."
	_log("Dienst gestartet" + ((" – " + letzter_fehler) if letzter_fehler != "" else ""))
	return letzter_fehler


func akten_zugriff() -> bool:
	if konto == SYSTEM:
		return false      # Computerkonto SRV-APP01$ steht nicht in den NTFS-Rechten der Akten
	return d.zugriff(konto, "Akten") in ["Ändern", "Vollzugriff"]


func funktioniert() -> bool:
	return status == "Wird ausgeführt" and letzter_fehler == "" and akten_zugriff()


func dienst_zeilen() -> Array:
	var als := SYSTEM if konto == SYSTEM else "%s\\%s" % [Kundendomaene.NETBIOS, konto]
	return [
		[DIENST, DIENST_BESCHR, status, "Automatisch", als],
		["Druckwarteschlange", "Verwaltet Druckaufträge", "Wird ausgeführt", "Automatisch", SYSTEM],
		["Fenster Update", "Lädt Updates herunter und installiert sie", "Wird ausgeführt", "Manuell (Trigger)", SYSTEM],
		["Remotedesktopdienste", "Ermöglicht Remoteverbindungen", "Wird ausgeführt", "Manuell", "Netzwerkdienst"],
		["Fenster-Zeitgeber", "Synchronisiert die Uhr mit dem Domänencontroller", "Wird ausgeführt", "Automatisch", "Lokaler Dienst"],
	]


func _log(t: String) -> void:
	if Game.fall:
		Game.fall.log_event("%s, Dienst „%s“: %s" % [NAME, DIENST, t])
		if Game.fall.has_method("dienst_geaendert"):
			Game.fall.dienst_geaendert(t)
