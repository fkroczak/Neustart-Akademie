class_name Fall347
extends FallAdmin
## Auftrag 3.47: „Versandetiketten zeigen Text statt Barcode“ – Meister Schröder hat die Barcode-Schrift „Kronwerk
## Barcode 39“ unter seinem eigenen Konto am Werkstatt-PC (Werkbank 2) per Doppelklick installiert. Seit Fenster OS
## Schriften so nur für den angemeldeten Benutzer installiert (Ordner %LOCALAPPDATA%\Microsoft\Windows\Fonts, Eintrag
## unter HKCU), sieht der Druckdienst „KronLabel“ (läuft als LocalSystem) die Schrift nicht: Etiketten zeigen *4711-0815*
## als Klartext.
## Methode: Testetikett (Gespräch), `sc qc KronLabel` (SERVICE_START_NAME LocalSystem), `reg query` auf die Schriftenliste
## in HKLM (fehlt), `dir C:\Users\schroeder\AppData\Local\Microsoft\Windows\Fonts` (KWBC39.TTF), für alle Benutzer
## installieren (Rechtsklick im Gespräch oder `copy … C:\Windows\Fonts` plus `reg add HKLM\…\Fonts`), Dienst neu starten
## (`net stop/start KronLabel`), Testetikett und Scan. Fallen: nur für das eigene Konto installieren (wirkt nicht),
## Gratis-Schrift aus dem Internet (Fangfrage). Fehlerbild: os-schrift-benutzer. Koordinaten: Werkstatt-PC auf Werkbank 2.

const SCHRIFT := "Kronwerk Barcode 39 (TrueType)"
const DATEI := "KWBC39.TTF"

const FRAGEN_347 := [
	{"id": "was", "frage": "Wie sehen die Etiketten aus?",
		"antwort": "Statt dem Strichcode steht da nur *4711-0815* in normaler Schrift. Der Scanner beim Paketdienst kann damit nichts anfangen.",
		"notiz": "Barcode als Klartext – Schrift fehlt beim Drucken."},
	{"id": "seit", "frage": "Seit wann? Wurde etwas installiert?",
		"antwort": "Das neue Versandprogramm läuft seit heute. Die Barcode-Schrift hab ich gestern selbst installiert, Doppelklick und „Installieren“, unter meinem Konto.",
		"notiz": "Schrift per Doppelklick unter dem Konto schroeder installiert."},
	{"id": "vorschau", "frage": "Wie sieht es in der Vorschau aus?",
		"antwort": "Wenn ich mich als ich anmelde, zeigt die Vorschau den Barcode. Gedruckt wird aber über den Druckdienst – und da kommt Text raus.",
		"notiz": "Vorschau unter schroeder ok, Druckdienst druckt Text."},
	# Fangfrage
	{"id": "internet", "falle": true, "frage": "Ich lade eine kostenlose Barcode-Schrift aus dem Internet.",
		"antwort": "Die vom Versanddienst ist doch lizenziert und hat die richtige Prüfziffer. Eine fremde Datei aus dem Netz will ich nicht.",
		"notiz": "Falle: unbekannte Schrift aus dem Internet statt der vorhandenen."},
]

const ZEILEN_347 := [
	{"id": "fa", "text": "Auftrag: Versandetiketten zeigen den Barcode als Klartext"},
	{"id": "befund", "text": "Befund: Schrift nur für Benutzer schroeder installiert, Druckdienst KronLabel läuft als LocalSystem und sieht sie nicht"},
	{"id": "internet", "text": "Barcode-Schrift aus dem Internet installiert"},
	{"id": "inst", "text": "Kronwerk Barcode 39 für alle Benutzer installiert (C:\\Windows\\Fonts, HKLM), Druckdienst neu gestartet"},
	{"id": "test1", "text": "Test: Testetikett mit Barcode gedruckt und mit dem Handscanner gelesen"},
	{"id": "kunde", "text": "Meister informiert: Schriften für Dienste immer für alle Benutzer installieren"},
]

var kopiert := false
var registriert := false
var dienst_neu := false
var eigenes_konto := false
var befund_dienst := false
var befund_reg := false
var befund_dir := false
var test_ok := false


func _init() -> void:
	last_line = "Die Versandetiketten aus dem neuen Programm haben keinen Barcode, nur Text. Kannst du am Werkstatt-PC mal schauen?"


func auftrag_id() -> String:
	return "3.47"


func titel() -> String:
	return "Auftrag 3.47: „Versandetiketten zeigen Text statt Barcode“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_347


func ticket_zeilen() -> Array:
	return ZEILEN_347


func ticket_nr() -> String:
	return "#20261224-347"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder richtet gerade den Paketversand ein.", "farbe": Color(0.25, 0.35, 0.3)}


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


## Datum der Schriftdatei (gestern, aus der Systemuhr).
static func _datum() -> String:
	var d := Time.get_date_dict_from_unix_time(int(Time.get_unix_time_from_system()) - 86400)
	return "%02d.%02d.%04d" % [d["day"], d["month"], d["year"]]


func installiert() -> bool:
	return kopiert and registriert


## Sieht der Druckdienst die Schrift? (Schriftenliste wird beim Dienststart gelesen)
func dienst_sieht() -> bool:
	return installiert() and dienst_neu


## sc, net, reg, dir und copy für Druckdienst und Schrift über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "")
	if p == "sc" and "kronlabel" in al:
		Game.add_time(5, "sicht")
		if al.begins_with("qc"):
			if not befund_dienst:
				befund_dienst = true
				log_event("sc qc KronLabel: läuft als LocalSystem")
			return "[SC] QueryServiceConfig ERFOLG\n\nSERVICE_NAME: KronLabel\n        TYPE               : 10  WIN32_OWN_PROCESS\n        START_TYPE         : 2   AUTO_START\n        BINARY_PATH_NAME   : C:\\Programme\\KronLabel\\kronlabelsvc.exe\n        DISPLAY_NAME       : KronLabel Druckdienst\n        SERVICE_START_NAME : LocalSystem"
		if al.begins_with("query"):
			return "\nSERVICE_NAME: KronLabel\n        TYPE               : 10  WIN32_OWN_PROCESS\n        STATE              : 4  RUNNING"
		return null
	if p == "net" and "kronlabel" in al:
		Game.add_time(10, "sicht")
		if al.begins_with("stop"):
			return "KronLabel Druckdienst wird beendet.\nKronLabel Druckdienst wurde erfolgreich beendet."
		if al.begins_with("start"):
			dienst_neu = installiert()
			test_ok = false
			log_event("KronLabel neu gestartet%s" % ("" if installiert() else " (Schrift noch nicht für alle installiert)"))
			return "KronLabel Druckdienst wird gestartet.\nKronLabel Druckdienst wurde erfolgreich gestartet."
		return null
	if p == "reg" and "fonts" in al:
		Game.add_time(5, "sicht")
		if al.begins_with("query"):
			if al.contains("hkcu"):
				return "\nHKEY_CURRENT_USER\\Software\\Microsoft\\Windows NT\\CurrentVersion\\Fonts\n    (keine Werte – angemeldet ist „systemhaus“, die Schrift steht nur im Profil von schroeder)"
			if "barcode" in al or "/v" in al:
				if registriert:
					return "\nHKEY_LOCAL_MACHINE\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\Fonts\n    %s    REG_SZ    %s" % [SCHRIFT, DATEI]
				if not befund_reg:
					befund_reg = true
					log_event("reg query HKLM Fonts: Kronwerk Barcode 39 fehlt")
				return "FEHLER: Der angegebene Registrierungsschlüssel bzw. Wert wurde nicht gefunden."
			return "\nHKEY_LOCAL_MACHINE\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\Fonts\n    Arial (TrueType)    REG_SZ    arial.ttf\n    Consolas (TrueType)    REG_SZ    consola.ttf\n    Segoe UI (TrueType)    REG_SZ    segoeui.ttf\n%s    …" % (("    %s    REG_SZ    %s\n" % [SCHRIFT, DATEI]) if registriert else "")
		if al.begins_with("add") and "hklm" in al:
			if not "barcode" in al or not "kwbc39.ttf" in al:
				return "FEHLER: Name (/v) und Daten (/d) angeben, z. B. /v \"%s\" /t REG_SZ /d %s /f" % [SCHRIFT, DATEI]
			registriert = true
			test_ok = false
			log_event("reg add HKLM Fonts: Kronwerk Barcode 39")
			return "Der Vorgang wurde erfolgreich beendet."
		return null
	if p == "dir" and ("fonts" in al):
		Game.add_time(5, "sicht")
		if "schroeder" in al:
			if not befund_dir:
				befund_dir = true
				log_event("dir Profil schroeder: KWBC39.TTF nur dort")
			return "\n Verzeichnis von C:\\Users\\schroeder\\AppData\\Local\\Microsoft\\Windows\\Fonts\n\n" + _datum() + "  15:12            41.208 KWBC39.TTF\n               1 Datei(en),         41.208 Bytes"
		if "c:\\windows\\fonts" in al:
			if "kwbc" in al:
				return ("\n Verzeichnis von C:\\Windows\\Fonts\n\n" + _datum() + "  15:12            41.208 KWBC39.TTF\n               1 Datei(en)" if kopiert else "Datei nicht gefunden")
			return "\n Verzeichnis von C:\\Windows\\Fonts\n\n…  arial.ttf  consola.ttf  segoeui.ttf%s …" % ("  KWBC39.TTF" if kopiert else "")
		return null
	if p == "copy" and "kwbc39" in al:
		Game.add_time(5, "sicht")
		if not "schroeder" in al:
			return "Das System kann die angegebene Datei nicht finden."
		if "c:\\windows\\fonts" in al:
			kopiert = true
			test_ok = false
			log_event("copy KWBC39.TTF nach C:\\Windows\\Fonts")
			return "        1 Datei(en) kopiert."
		return "        1 Datei(en) kopiert.\n(Zielordner ist nicht C:\\Windows\\Fonts)"
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testetikett aus dem Versandprogramm drucken und scannen", testetikett])
	if not installiert():
		opts.append(["Im Explorer: KWBC39.TTF > Rechtsklick > „Für alle Benutzer installieren“", alle_benutzer])
		if not eigenes_konto:
			opts.append(["KWBC39.TTF doppelklicken > „Installieren“ (als systemhaus)", eigenes])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testetikett() -> void:
	Game.add_time(60, "sicht")
	if dienst_sieht():
		last_line = "Jetzt ist ein richtiger Strichcode drauf. Der Handscanner piept: „4711-0815“."
		if not test_ok:
			test_ok = true
			log_event("Testetikett: Barcode gelesen")
	elif installiert():
		last_line = "Immer noch Text. Der Dienst läuft seit heute früh – merkt der das überhaupt?"
		log_event("Testetikett: Text (Dienst kennt die Schrift noch nicht)")
	else:
		last_line = "Wieder nur „*4711-0815*“ in Arial. Der Scanner piept nicht."
		log_event("Testetikett: Klartext statt Barcode")
	talk_customer()


func alle_benutzer() -> void:
	Game.add_time(45, "sicht")
	kopiert = true
	registriert = true
	test_ok = false
	last_line = "Administratorbestätigung, dann „Wird installiert …“. Die Schrift liegt jetzt in C:\\Windows\\Fonts."
	log_event("Schrift für alle Benutzer installiert")
	talk_customer()


func eigenes() -> void:
	Game.add_time(30, "sicht")
	eigenes_konto = true
	last_line = "Installiert – aber wieder nur im eigenen Profil, diesmal von systemhaus. Der Dienst läuft unter keinem der beiden Konten."
	log_event("Schrift nur für systemhaus installiert (wirkt nicht für den Dienst)")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Schriften für alle Benutzer installieren)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also immer Rechtsklick und „für alle Benutzer“. Gut, das schreib ich mir in die Anleitung fürs Versandprogramm."
	log_event("Meister informiert (Schriften für alle Benutzer)")
	talk_customer()


func _behoben() -> bool:
	return dienst_sieht()


func _ursache_bekannt() -> bool:
	return befund_dienst and (befund_reg or befund_dir) and asked.has("seit")


func admin_ziel() -> String:
	if not befund_dienst:
		return "Werkstatt-PC, cmd: sc qc KronLabel (unter welchem Konto?)"
	if not befund_reg and not befund_dir:
		return "cmd: reg query \"HKLM\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\Fonts\" /v \"%s\"" % SCHRIFT
	if not installiert():
		return "Schrift für alle Benutzer installieren"
	if not dienst_neu:
		return "cmd: net stop KronLabel, net start KronLabel"
	if not test_ok:
		return "Gespräch: Testetikett drucken und scannen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_dienst:
		return "Gedruckt wird über einen Dienst. Welches Konto benutzt er – und sieht dieses Konto die Schrift?"
	return "Per Doppelklick installierte Schriften gelten nur für den Benutzer. Für alle installieren, dann den Dienst neu starten."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"internet":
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
	var bronze: bool = installiert()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Schrift für alle Benutzer installiert"],
		[_behoben(), "Druckdienst neu gestartet, sieht die Schrift"],
		[test_ok, "Funktionstest: Etikett mit Barcode, Scanner liest"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Dienstkonto und fehlender Eintrag in HKLM belegt"],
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
	var s := "Fragen: wie sehen die Etiketten aus, seit wann (Schrift gestern per Doppelklick unter schroeder), Vorschau (unter schroeder ok). Keine Schrift aus dem Internet. "
	s += "cmd: sc qc KronLabel – LocalSystem; reg query HKLM …\\Fonts /v \"%s\" – fehlt; dir im Profil von schroeder – KWBC39.TTF. " % SCHRIFT
	s += "Für alle Benutzer installieren (Rechtsklick oder copy nach C:\\Windows\\Fonts plus reg add HKLM), net stop/start KronLabel, Testetikett scannen. Ticket, Meister informieren."
	return s
