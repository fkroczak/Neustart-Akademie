class_name Fall349
extends FallAdmin
## Auftrag 3.49: „Anmeldung: ‚Ihre PIN ist nicht mehr verfügbar‘“ – Am Werkstatt-PC (Werkbank 2) zeigt der
## Anmeldebildschirm für Meister Schröder „Etwas ist passiert, und Ihre PIN ist nicht verfügbar“. Ein Aufräumprogramm hat
## die Berechtigungen des PIN-Speichers (Ngc-Ordner unter C:\Windows\ServiceProfiles\LocalService\AppData\Local\
## Microsoft\Ngc) beschädigt. Kennwort-Anmeldung geht.
## Methode: Anmeldung mit Kennwort (Gespräch), `dir` auf den Ngc-Ordner (Zugriff verweigert), Besitz übernehmen
## (`takeown /f … /r /d j`), Rechte zurücksetzen (`icacls … /reset /t /c`), Ordner leeren (`rd /s /q`), PIN neu
## einrichten und mit PIN anmelden (Gespräch). Nur Kennwort-Anmeldung = Bronze; ganzen LocalService-Ordner löschen =
## Falle (Dienste starten nicht); Fangfrage: Fenster OS neu installieren. Fehlerbild: os-pin-ngc.
## Koordinaten: Werkstatt-PC auf Werkbank 2.
const FRAGEN_349 := [
	{"id": "was", "frage": "Was genau steht auf dem Anmeldebildschirm?",
		"antwort": "„Etwas ist passiert, und Ihre PIN ist nicht verfügbar. Klicken Sie hier, um Ihre PIN erneut einzurichten.“ Der Link macht aber nichts.",
		"notiz": "PIN nicht verfügbar, Neueinrichtung scheitert."},
	{"id": "seit", "frage": "Seit wann? Wurde etwas installiert oder aufgeräumt?",
		"antwort": "Seit Jonas gestern dieses TurboPutz laufen lassen hat. „Berechtigungen optimieren“ oder so.",
		"notiz": "TurboPutz „Berechtigungen optimieren“."},
	{"id": "kennwort", "frage": "Kennen Sie Ihr Kennwort noch?",
		"antwort": "Ja, das hab ich im Kopf. Aber die PIN ist viel schneller, und mit Handschuhen tippe ich ungern lange Kennwörter.",
		"notiz": "Kennwort bekannt – Anmeldung über „Anmeldeoptionen“ möglich."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich setze Fenster OS neu auf, dann ist alles sauber.",
		"antwort": "Wegen einer PIN? Da sind alle meine Programme und Einstellungen drauf!",
		"notiz": "Falle: Neuinstallation."},
]

const ZEILEN_349 := [
	{"id": "fa", "text": "Auftrag: Anmeldung mit PIN am Werkstatt-PC nicht möglich („PIN nicht verfügbar“)"},
	{"id": "befund", "text": "Befund: Ngc-Ordner (PIN-Speicher) nach TurboPutz ohne gültige Berechtigungen, Zugriff verweigert"},
	{"id": "neu", "text": "Fenster OS neu installiert"},
	{"id": "inst", "text": "Ngc-Ordner übernommen, Rechte zurückgesetzt, geleert; PIN neu eingerichtet"},
	{"id": "test1", "text": "Test: Abmelden und mit der neuen PIN angemeldet"},
	{"id": "kunde", "text": "Meister informiert: TurboPutz-Funktion „Berechtigungen optimieren“ nicht verwenden"},
]

const NGC := "c:\\windows\\serviceprofiles\\localservice\\appdata\\local\\microsoft\\ngc"

var besitz := false
var rechte := false
var geleert := false
var pin_neu := false
var localservice_weg := false
var befund_dir := false
var befund_anmeldung := false
var test_ok := false


func _init() -> void:
	last_line = "Am Werkstatt-PC geht meine PIN nicht mehr – da steht, sie ist nicht verfügbar. Kriegst du das wieder hin?"


func auftrag_id() -> String:
	return "3.49"


func titel() -> String:
	return "Auftrag 3.49: „Anmeldung: ‚Ihre PIN ist nicht mehr verfügbar‘“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_349


func ticket_zeilen() -> Array:
	return ZEILEN_349


func ticket_nr() -> String:
	return "#20261225-349"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder meldet sich mit Arbeitshandschuhen am liebsten per PIN an.", "farbe": Color(0.25, 0.35, 0.3)}


func domaene_bauen() -> Kundendomaene:
	return null


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	ad_geoeffnet_flag = true
	var b: Workbench = Game.benches[1]
	pc_on_bench = true
	bench = b
	Game.bench = b
	Game.strip = b.duct
	pc.global_position = b.pc_spot()
	pc.rotation.y = b.global_rotation.y
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	b.duct.sockets[0].try_insert(c13.cable.other(c13))
	b.duct.sockets[1].try_insert(b.cables["mpower"].plug_a)
	pc.port("dp").try_insert(b.cables["dp"].plug_a)
	b.monitor.port_by_type("dp").try_insert(b.cables["dp"].plug_b)
	pc.port("usb2_1").try_insert(b.cables["kbd"].plug_a)
	pc.port("usb2_2").try_insert(b.cables["mouse"].plug_a)
	var patch: Cable = b.spawn_patch(null)
	pc.port("rj45").try_insert(patch.plug_a)
	b.duct.jacks[0].try_insert(patch.plug_b)
	_werkstatt_rangieren()


func werkstatt_pc_optionen() -> Array:
	return []


func _ngc(al: String) -> bool:
	return "\\ngc" in al and "localservice" in al


## dir, takeown, icacls und rd auf den PIN-Speicher über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "")
	if p in ["rd", "rmdir"] and "localservice" in al and not _ngc(al):
		Game.add_time(10, "sicht")
		localservice_weg = true
		malus.append([-15, "Ganzen LocalService-Ordner gelöscht – mehrere Dienste starten nicht mehr."])
		log_event("LocalService-Profil gelöscht (Falle)")
		return "Zugriff verweigert: ntuser.dat (wird verwendet)\n(Teile des Ordners wurden gelöscht.)"
	if not _ngc(al):
		return null
	Game.add_time(5, "sicht")
	if p == "dir":
		if not besitz:
			if not befund_dir:
				befund_dir = true
				log_event("dir Ngc: Zugriff verweigert")
			return " Verzeichnis von C:\\Windows\\ServiceProfiles\\LocalService\\AppData\\Local\\Microsoft\\Ngc\n\nDatei nicht gefunden\nZugriff verweigert"
		if geleert:
			return " Verzeichnis von …\\Microsoft\\Ngc\n\n               0 Datei(en),              0 Bytes"
		return " Verzeichnis von …\\Microsoft\\Ngc\n\n<DIR>          {8F3A1C2E-5B7D-4E19-A0C4-2D6B9E7F1A35}\n               0 Datei(en)\n               1 Verzeichnis(se)"
	if p == "takeown":
		if not "/f" in al:
			return "FEHLER: Ungültige Syntax. /F fehlt."
		besitz = true
		log_event("takeown Ngc%s" % (" rekursiv" if "/r" in al else ""))
		return "ERFOLG: Der Besitz der Datei (oder des Ordners) \"C:\\Windows\\ServiceProfiles\\LocalService\\AppData\\Local\\Microsoft\\Ngc\" liegt jetzt beim Benutzer \"WERKSTATT-PC\\systemhaus\"."
	if p == "icacls":
		if not besitz:
			return "C:\\Windows\\ServiceProfiles\\…\\Ngc: Zugriff verweigert\n0 Dateien erfolgreich verarbeitet; Fehler bei 1 Dateien"
		if "/reset" in al:
			rechte = true
			log_event("icacls Ngc /reset")
			return "Bearbeitete Datei: C:\\Windows\\ServiceProfiles\\LocalService\\AppData\\Local\\Microsoft\\Ngc\n3 Dateien erfolgreich verarbeitet; Fehler bei 0 Dateien"
		return "C:\\Windows\\ServiceProfiles\\LocalService\\AppData\\Local\\Microsoft\\Ngc VORDEFINIERT\\Administratoren:(OI)(CI)(F)\n(TurboPutz: alle anderen Einträge entfernt)"
	if p in ["rd", "rmdir"]:
		if not besitz or not rechte:
			return "Zugriff verweigert"
		if not "/s" in al:
			return "Das Verzeichnis ist nicht leer."
		geleert = true
		pin_neu = false
		test_ok = false
		log_event("Ngc-Ordner geleert")
		return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Meister am Anmeldebildschirm die PIN eingeben lassen", pin_test])
	opts.append(["„Anmeldeoptionen“ > Kennwort, Meister meldet sich mit Kennwort an", kennwort_anmeldung])
	if not pin_neu:
		opts.append(["Einstellungen > Konten > Anmeldeoptionen > PIN einrichten", pin_einrichten])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func pin_test() -> void:
	Game.add_time(30, "sicht")
	if pin_neu:
		last_line = "PIN eingetippt – Desktop ist da. Endlich wieder schnell."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Anmeldung mit neuer PIN")
	else:
		last_line = "„Etwas ist passiert, und Ihre PIN ist nicht verfügbar.“"
	talk_customer()


func kennwort_anmeldung() -> void:
	Game.add_time(40, "sicht")
	befund_anmeldung = true
	last_line = "Mit Kennwort klappt es. Mühsam, aber geht."
	log_event("Anmeldung mit Kennwort möglich")
	talk_customer()


func pin_einrichten() -> void:
	Game.add_time(45, "sicht")
	if geleert and rechte:
		pin_neu = true
		test_ok = false
		last_line = "„PIN einrichten“ – Meister tippt zweimal seine neue PIN. „Ihre PIN wurde eingerichtet.“"
		log_event("PIN neu eingerichtet")
	else:
		last_line = "„Etwas ist schiefgegangen. Versuchen Sie es später erneut.“ (0x80090016)"
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (TurboPutz „Berechtigungen optimieren“)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "„Berechtigungen optimieren“ – klingt gut, macht kaputt. Das sag ich Jonas."
	log_event("Meister informiert (TurboPutz)")
	talk_customer()


func _behoben() -> bool:
	return pin_neu and not localservice_weg


func _ursache_bekannt() -> bool:
	return befund_dir and asked.has("seit")


func admin_ziel() -> String:
	if not befund_dir:
		return "Werkstatt-PC, cmd: dir auf den Ngc-Ordner"
	if not besitz:
		return "cmd: takeown /f …\\Microsoft\\Ngc /r /d j"
	if not rechte:
		return "cmd: icacls …\\Microsoft\\Ngc /reset /t /c"
	if not geleert:
		return "cmd: rd /s /q …\\Microsoft\\Ngc"
	if not pin_neu:
		return "Gespräch: PIN neu einrichten"
	if not test_ok:
		return "Gespräch: mit PIN anmelden"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_dir:
		return "Die PIN liegt im Ngc-Ordner unter dem Profil von LocalService. Kommt man da noch dran?"
	return "Besitz übernehmen, Rechte zurücksetzen, nur den Ngc-Ordner leeren – dann lässt sich die PIN neu einrichten."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return _behoben()
		"test1":
			return test_ok
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false) and doc.get("test1", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben() or befund_anmeldung
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Meister kann sich wieder anmelden"],
		[_behoben(), "PIN neu eingerichtet, LocalService-Profil unberührt"],
		[test_ok, "Funktionstest: Anmeldung mit PIN"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: gesperrten PIN-Speicher belegt, Auslöser erfragt"],
		[informed, "Meister informiert"],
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
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": 0, "time": game_time}


func _idealer_weg() -> String:
	var s := "Fragen: was steht da (PIN nicht verfügbar), seit wann (TurboPutz „Berechtigungen optimieren“), Kennwort bekannt (ja). Nicht neu installieren. "
	s += "cmd: dir …\\Microsoft\\Ngc (Zugriff verweigert), takeown /f … /r /d j, icacls … /reset /t /c, rd /s /q … (nur Ngc, nicht LocalService). "
	s += "PIN neu einrichten, mit PIN anmelden. Ticket, Meister informieren."
	return s
