class_name Fall356
extends FallAdmin
## Auftrag 3.56: „Zeichenprogramm kann nicht mehr in ‚Dokumente‘ speichern“ – Am Werkstatt-PC ist seit einer
## Sicherheitsvorgabe der überwachte Ordnerzugriff von Fenster-Sicherheit an. KronCAD (C:\Programme\KronCAD\kroncad.exe)
## ist keine zugelassene App und darf nicht in Dokumente schreiben; das Programm meldet nur „Datei nicht gefunden“.
## Methode: Speichertest im Gespräch, `powershell Get-MpPreference | Select EnableControlledFolderAccess,
## ControlledFolderAccessAllowedApplications`, `Get-WinEvent -LogName "Microsoft-Windows-Windows Defender/Operational"`
## (Ereignis 1123: blockiert kroncad.exe), `Add-MpPreference -ControlledFolderAccessAllowedApplications
## "C:\Programme\KronCAD\kroncad.exe"`; Speichertest. Falle: Schutz abschalten (`Set-MpPreference
## -EnableControlledFolderAccess Disabled`, Bronze, −10). Notlösung: in C:\Temp speichern (keine Lösung).
## Fangfrage: KronCAD neu installieren. Fehlerbild: os-ordnerzugriff. Koordinaten: Werkstatt-PC WB2.
const FRAGEN_356 := [
	{"id": "was", "frage": "Was passiert beim Speichern?",
		"antwort": "KronCAD sagt „Datei nicht gefunden“. In meine Dokumente kommt nichts an. Auf dem USB-Stick geht es.",
		"notiz": "Speichern in Dokumente scheitert mit irreführender Meldung."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit Montag. Da hat der Datenschutzberater was am Virenschutz eingestellt, wegen Erpressungstrojanern.",
		"notiz": "Seit neuer Schutzeinstellung (Ransomware)."},
	{"id": "meldung", "frage": "Kam unten rechts eine Meldung von Fenster-Sicherheit?",
		"antwort": "Ja, irgendwas mit „Unzulässige Änderungen blockiert“. Die habe ich weggeklickt.",
		"notiz": "Benachrichtigung: unzulässige Änderungen blockiert."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "KronCAD ist kaputt, ich installiere es neu.",
		"antwort": "Das dauert den halben Tag mit Lizenz und Bibliotheken. Und es funktioniert ja sonst alles.",
		"notiz": "Falle: Programm ist in Ordnung."},
]

const ZEILEN_356 := [
	{"id": "fa", "text": "Auftrag: KronCAD kann nicht in Dokumente speichern"},
	{"id": "befund", "text": "Befund: Überwachter Ordnerzugriff aktiv, Ereignis 1123 blockiert kroncad.exe"},
	{"id": "neu", "text": "KronCAD neu installiert"},
	{"id": "inst", "text": "kroncad.exe als zugelassene App eingetragen, Ordnerschutz bleibt an"},
	{"id": "test1", "text": "Test: Zeichnung in Dokumente gespeichert und wieder geöffnet"},
	{"id": "kunde", "text": "Meister informiert: weitere Programme ggf. ebenso zulassen"},
]

var cfa := true
var erlaubt := false
var falsch_erlaubt := false
var befund_test := false
var befund_pref := false
var befund_ereignis := false
var test_ok := false


func _init() -> void:
	last_line = "KronCAD kann plötzlich nicht mehr speichern, angeblich „Datei nicht gefunden“. Auf dem Stick geht es. Kannst du mal schauen?"


func auftrag_id() -> String:
	return "3.56"


func titel() -> String:
	return "Auftrag 3.56: „Zeichenprogramm kann nicht mehr in ‚Dokumente‘ speichern“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_356


func ticket_zeilen() -> Array:
	return ZEILEN_356


func ticket_nr() -> String:
	return "#20261225-356"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder zeichnet am Werkstatt-PC Halterungen mit KronCAD.", "farbe": Color(0.25, 0.35, 0.3)}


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


## Darf KronCAD in Dokumente schreiben?
func speichern_ok() -> bool:
	return not cfa or erlaubt


func _pfad_ok(al: String) -> bool:
	return "c:\\programme\\kroncad\\kroncad.exe" in al


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	var cmdlet := str(args[0]).to_lower()
	match cmdlet:
		"get-mppreference":
			Game.add_time(8, "sicht")
			befund_pref = true
			log_event("Get-MpPreference: Ordnerschutz %s" % ("an" if cfa else "aus"))
			var apps := "{}"
			if erlaubt:
				apps = "{C:\\Programme\\KronCAD\\kroncad.exe}"
			elif falsch_erlaubt:
				apps = "{C:\\Programme\\KronCAD}"
			return "\nEnableControlledFolderAccess              : %d\nControlledFolderAccessAllowedApplications : %s\nControlledFolderAccessProtectedFolders    : {}" % [1 if cfa else 0, apps]
		"get-winevent":
			Game.add_time(10, "sicht")
			if not "defender" in al:
				return "\n(Kein passendes Protokoll. Beispiel: -LogName \"Microsoft-Windows-Windows Defender/Operational\")"
			befund_ereignis = true
			log_event("Ereignis 1123 gelesen")
			return "\nTimeCreated        Id   Message\n-----------        --   -------\nheute 08:41:07   1123   Der überwachte Ordnerzugriff hat C:\\Programme\\KronCAD\\kroncad.exe daran gehindert,\n                        Änderungen am Speicher vorzunehmen. Ziel: C:\\Users\\schroeder\\Documents\\Halter_04.kcd\nheute 08:12:55   1123   Der überwachte Ordnerzugriff hat C:\\Programme\\KronCAD\\kroncad.exe daran gehindert, ...\nMontag 16:02:10  5007   Konfiguration geändert: EnableControlledFolderAccess 0 -> 1"
		"add-mppreference":
			Game.add_time(8, "sicht")
			if not "controlledfolderaccessallowedapplications" in al:
				return null
			if _pfad_ok(al):
				erlaubt = true
				test_ok = false
				log_event("kroncad.exe zugelassen")
			elif "kroncad" in al:
				falsch_erlaubt = true
				log_event("Ordner statt Programmdatei zugelassen")
			return ""
		"set-mppreference":
			Game.add_time(8, "sicht")
			if "enablecontrolledfolderaccess" in al and ("disabled" in al or " 0" in al):
				if cfa:
					cfa = false
					test_ok = false
					malus.append([-10, "Überwachten Ordnerzugriff abgeschaltet – der Schutz gegen Erpressungstrojaner ist weg."])
					log_event("Ordnerschutz abgeschaltet (Falle)")
				return ""
			if "enablecontrolledfolderaccess" in al and ("enabled" in al or " 1" in al):
				cfa = true
				return ""
			return null
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["KronCAD: Zeichnung in Dokumente speichern und wieder öffnen", speichertest])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func speichertest() -> void:
	Game.add_time(45, "sicht")
	if speichern_ok():
		last_line = "Halter_05.kcd liegt in Dokumente, lässt sich öffnen. " + ("Der Ordnerschutz ist aus." if not cfa else "Ordnerschutz bleibt an.")
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Speichertest erfolgreich")
	else:
		last_line = "KronCAD: „Datei nicht gefunden: C:\\Users\\schroeder\\Documents\\Halter_05.kcd“. Unten rechts: „Unzulässige Änderungen blockiert“."
		if not befund_test:
			befund_test = true
			log_event("Speichertest: blockiert")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (KronCAD zugelassen, Schutz bleibt)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also bleibt der Schutz an, und KronCAD steht auf der Liste. Wenn noch ein Programm meckert, melde ich mich."
	log_event("Meister informiert (Ordnerzugriff)")
	talk_customer()


func _behoben() -> bool:
	return cfa and erlaubt


func _ursache_bekannt() -> bool:
	return befund_test and befund_pref and befund_ereignis


func admin_ziel() -> String:
	if not befund_test:
		return "Gespräch: Speichertest"
	if not befund_pref:
		return "cmd: powershell Get-MpPreference | Select EnableControlledFolderAccess,ControlledFolderAccessAllowedApplications"
	if not befund_ereignis:
		return "powershell Get-WinEvent -LogName \"Microsoft-Windows-Windows Defender/Operational\" -MaxEvents 5"
	if not _behoben():
		return "powershell Add-MpPreference -ControlledFolderAccessAllowedApplications \"C:\\Programme\\KronCAD\\kroncad.exe\""
	if not test_ok:
		return "Gespräch: Speichertest"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_ereignis:
		return "Auf den Stick geht es, in Dokumente nicht – und am Virenschutz wurde etwas eingestellt. Was schützt Dokumente vor Programmen?"
	return "Überwachter Ordnerzugriff: das Programm (die .exe) zulassen, nicht den Schutz abschalten."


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
	var bronze: bool = speichern_ok()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("seit") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "KronCAD speichert wieder"],
		[_behoben(), "kroncad.exe zugelassen, Ordnerschutz bleibt an"],
		[test_ok, "Funktionstest: Speichern und Öffnen"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Speichertest, Einstellung und Ereignis 1123 belegt"],
		[asked.has("seit"), "Auslöser (neue Schutzeinstellung) erfragt"],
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
	var s := "Fragen: was (Datei nicht gefunden), seit wann (Virenschutz geändert), Meldung (unzulässige Änderungen blockiert). Nicht neu installieren. "
	s += "Speichertest, powershell Get-MpPreference (EnableControlledFolderAccess 1), Get-WinEvent Defender/Operational (1123 kroncad.exe), "
	s += "Add-MpPreference -ControlledFolderAccessAllowedApplications \"C:\\Programme\\KronCAD\\kroncad.exe\". Schutz nicht abschalten. Speichertest, Ticket, Meister informieren."
	return s
