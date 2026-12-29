class_name Fall363
extends FallAdmin
## Auftrag 3.63: „Setup bricht ab: Temporärer Ordner nicht verfügbar“ – Jonas hatte für Tests eine RAM-Disk R: und
## TEMP/TMP des Meisters auf R:\Temp umgestellt; die RAM-Disk ist deinstalliert, die Variablen in HKCU\Environment
## blieben. Das Setup des KronDiag-Updates bricht ab (Fehler 2203, „R:\Temp nicht verfügbar“). Fenster OS nimmt für den
## temporären Ordner zuerst TMP, dann TEMP (GetTempPath) – nur TEMP zu ändern reicht nicht. Methode: `krondiag_setup`
## (Abbruch), `echo %TEMP%`/`echo %TMP%`, `dir R:\`, `reg query HKCU\Environment`, `setx TMP …` und `setx TEMP …` auf
## %USERPROFILE%\AppData\Local\Temp (setx wirkt erst in neuen Programmen, das offene Fenster zeigt weiter R:), Setup
## erneut. Notlösung: `subst R: C:\Temp` (Bronze, nach Neustart weg). Falle: `reg delete HKCU\Environment /f` (auch PATH
## des Benutzers weg, −10). Fehlerbild: os-temp-pfad.
const FRAGEN_363 := [
	{"id": "was", "frage": "Was meldet das Setup?",
		"antwort": "„Fehler 2203. Der temporäre Ordner R:\\Temp ist nicht verfügbar.“ Dann ist es weg.",
		"notiz": "Fehler 2203, R:\\Temp."},
	{"id": "seit", "frage": "Was hat sich am PC zuletzt geändert?",
		"antwort": "Jonas hatte so eine RAM-Disk ausprobiert, „damit alles schneller geht“. Die hat er letzte Woche wieder runtergeworfen.",
		"notiz": "RAM-Disk R: entfernt."},
	{"id": "andere", "frage": "Geht das Setup bei einem anderen Benutzer?",
		"antwort": "Jonas hat es mit seinem Konto versucht – da lief es durch.",
		"notiz": "Nur beim Meister: Benutzereinstellung."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Dann setze ich den PC neu auf.",
		"antwort": "Für ein Update? Bloß nicht, da ist alles eingerichtet.",
		"notiz": "Falle: Neuinstallation unnötig."},
]

const ZEILEN_363 := [
	{"id": "fa", "text": "Auftrag: KronDiag-Setup bricht mit Fehler 2203 ab"},
	{"id": "befund", "text": "Befund: TEMP und TMP in HKCU\\Environment zeigen auf R:\\Temp (RAM-Disk entfernt)"},
	{"id": "neu", "text": "Fenster OS neu installiert"},
	{"id": "inst", "text": "TMP und TEMP mit setx auf %USERPROFILE%\\AppData\\Local\\Temp gesetzt"},
	{"id": "test1", "text": "Test: KronDiag-Setup läuft durch"},
	{"id": "kunde", "text": "Meister informiert: Testprogramme vollständig zurückbauen"},
]

var temp := "R:\\Temp"
var tmp := "R:\\Temp"
var subst := false
var env_weg := false
var befund_setup := false
var befund_echo := false
var befund_reg := false
var test_ok := false


func _init() -> void:
	last_line = "Das Update von KronDiag bricht jedes Mal ab, irgendwas mit „temporärer Ordner“. Bei Jonas ging es. Schau mal, ich brauche die neue Version heute."


func auftrag_id() -> String:
	return "3.63"


func titel() -> String:
	return "Auftrag 3.63: „Setup bricht ab: Temporärer Ordner nicht verfügbar“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_363


func ticket_zeilen() -> Array:
	return ZEILEN_363


func ticket_nr() -> String:
	return "#20261225-363"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder will KronDiag aktualisieren.", "farbe": Color(0.25, 0.35, 0.3)}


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


const LOKAL_363 := "C:\\Users\\systemhaus\\AppData\\Local\\Temp"


func _wirksam() -> String:
	if tmp != "":
		return tmp
	if temp != "":
		return temp
	return "C:\\Windows\\Temp"


func _ok(pfad: String) -> bool:
	return pfad.to_lower().begins_with("c:") or (subst and pfad.to_lower().begins_with("r:"))


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	if p == "krondiag_setup" or (p == "start" and "krondiag_setup" in al):
		Game.add_time(30, "sicht")
		befund_setup = true
		var w := _wirksam()
		log_event("KronDiag-Setup mit Temp %s" % w)
		if _ok(w):
			return "KronDiag 5.2 Setup ... Dateien entpackt nach %s\\KD52\nInstallation abgeschlossen." % w
		return "KronDiag 5.2 Setup\nFehler 2203: Der temporäre Ordner %s ist nicht verfügbar. Setup wird beendet." % w
	if p == "echo":
		if "%temp%" in al or "%tmp%" in al:
			Game.add_time(3, "sicht")
			befund_echo = true
			log_event("echo %TEMP%/%TMP% im offenen Fenster")
			return "R:\\Temp"
		return null
	if p == "dir" and al.begins_with("r:"):
		Game.add_time(3, "sicht")
		if subst:
			return " Datenträger in Laufwerk R: ist Windows\n Verzeichnis von R:\\\n\n0 Datei(en)"
		return "Das System kann das angegebene Laufwerk nicht finden."
	if p == "subst" and al.begins_with("r:"):
		Game.add_time(5, "sicht")
		if not subst:
			subst = true
			test_ok = false
			log_event("subst R: C:\\Temp (Notlösung)")
		return ""
	if p == "setx" and args.size() >= 2:
		var name := str(args[0]).to_lower()
		if not name in ["temp", "tmp"]:
			return null
		Game.add_time(5, "sicht")
		var wert := " ".join(args.slice(1)).replace("\"", "")
		if "/m" in al:
			return "FEHLER: Zugriff verweigert. (Systemvariablen nur als Administrator – und die stimmen schon.)"
		wert = wert.replacen("%userprofile%", "C:\\Users\\systemhaus")
		if name == "temp":
			temp = wert
		else:
			tmp = wert
		test_ok = false
		log_event("setx %s %s" % [name, wert])
		return "ERFOLG: Der angegebene Wert wurde gespeichert."
	if p != "reg" or args.size() < 2 or not "hkcu\\environment" in al:
		return null
	var op := str(args[0]).to_lower()
	Game.add_time(6, "sicht")
	if op == "query":
		befund_reg = true
		log_event("reg query HKCU\\Environment")
		if env_weg:
			return "FEHLER: Der angegebene Registrierungsschlüssel bzw. Wert wurde nicht gefunden."
		var t := "\nHKEY_CURRENT_USER\\Environment\n    Path    REG_EXPAND_SZ    %USERPROFILE%\\AppData\\Local\\Programs\\KronTools;\n"
		t += "    TEMP    REG_EXPAND_SZ    %s\n    TMP    REG_EXPAND_SZ    %s\n" % [temp, tmp]
		return t
	if op == "delete" and "/f" in al and not "/v" in al:
		if not env_weg:
			env_weg = true
			temp = ""
			tmp = ""
			test_ok = false
			malus.append([-10, "Ganzen Umgebungsschlüssel des Benutzers gelöscht – auch der eigene PATH-Eintrag für KronTools ist weg."])
			log_event("reg delete HKCU\\Environment (Falle)")
		return "Der Vorgang wurde erfolgreich beendet."
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Meister startet das KronDiag-Update selbst", setup_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func setup_test() -> void:
	Game.add_time(60, "sicht")
	if _ok(_wirksam()):
		last_line = "Das Setup läuft durch, KronDiag 5.2 startet."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("KronDiag-Setup läuft durch")
	else:
		last_line = "Wieder „Fehler 2203“, diesmal mit %s." % _wirksam()
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (TEMP/TMP zurückgesetzt)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Die RAM-Disk war weg, aber die Umleitung nicht. Jonas soll beim nächsten Test aufschreiben, was er umstellt."
	log_event("Meister informiert (TEMP)")
	talk_customer()


func _behoben() -> bool:
	return temp.to_lower().begins_with("c:") and tmp.to_lower().begins_with("c:") and not subst and not env_weg


func _ursache_bekannt() -> bool:
	return befund_setup and befund_reg


func admin_ziel() -> String:
	if not befund_setup:
		return "cmd: krondiag_setup"
	if not befund_reg:
		return "cmd: reg query HKCU\\Environment"
	if not tmp.to_lower().begins_with("c:"):
		return "cmd: setx TMP \"%USERPROFILE%\\AppData\\Local\\Temp\""
	if not temp.to_lower().begins_with("c:"):
		return "cmd: setx TEMP \"%USERPROFILE%\\AppData\\Local\\Temp\""
	if not test_ok:
		return "Gespräch: Meister startet das Update"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_reg:
		return "Welchen temporären Ordner bekommt ein Programm? Das steht in Umgebungsvariablen des Benutzers – reg query HKCU\\Environment."
	return "Programme nehmen zuerst TMP, dann TEMP. Beide mit setx zurücksetzen; setx wirkt erst in neu gestarteten Programmen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return temp.to_lower().begins_with("c:") and tmp.to_lower().begins_with("c:")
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
	var bronze: bool = _ok(_wirksam())
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and befund_echo and asked.has("andere") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Setup läuft wieder"],
		[_behoben(), "TMP und TEMP im Benutzerprofil korrigiert"],
		[test_ok, "Funktionstest: Update installiert"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Setup-Fehler und Registrierung belegt"],
		[befund_echo and asked.has("andere"), "Variablen geprüft, anderen Benutzer verglichen"],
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
	var s := "Fragen: was (Fehler 2203, R:\\Temp), seit (RAM-Disk entfernt), andere (Jonas geht). Keine Neuinstallation. "
	s += "cmd: krondiag_setup, echo %TEMP%, reg query HKCU\\Environment (TEMP und TMP auf R:\\Temp), "
	s += "setx TMP \"%USERPROFILE%\\AppData\\Local\\Temp\" und setx TEMP \"%USERPROFILE%\\AppData\\Local\\Temp\" (TMP hat Vorrang). "
	s += "Kein subst, nicht den ganzen Schlüssel löschen. Setup erneut, Ticket, Meister informieren."
	return s
