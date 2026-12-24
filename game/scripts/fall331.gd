class_name Fall331
extends FallAdmin
## Auftrag 3.31: „Bei jeder Anmeldung kommt eine Fehlermeldung“ – TurboPutz wurde vom Werkstatt-PC (Werkbank 2)
## entfernt, der Autostart-Eintrag „TurboPutzAgent“ im Run-Schlüssel des Benutzers blieb stehen. Nach jedem Start meldet
## Fenster OS „tpagent.exe nicht gefunden“ (`on_os_started()` merkt die Meldung, `on_monitor_click()` zeigt sie).
## Methode: Meldung lesen, `reg query HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run` (auch HKLM), `dir` auf
## den Pfad, `reg delete … /v TurboPutzAgent /f`, Neustart ohne Meldung. Fallen: ganzen Run-Schlüssel löschen (Wolke Sync
## bzw. Fenster-Sicherheit weg), TurboPutz neu installieren (Fangfrage). Fehlerbild: os-run-schluessel.

const HKCU_RUN := "hkcu\\software\\microsoft\\windows\\currentversion\\run"
const HKLM_RUN := "hklm\\software\\microsoft\\windows\\currentversion\\run"
const PFAD := "C:\\Programme\\TurboPutz\\tpagent.exe"

const FRAGEN_331 := [
	{"id": "was", "frage": "Was steht in der Meldung?",
		"antwort": "Irgendwas mit „tpagent.exe“ wird nicht gefunden. Kommt jedes Mal nach dem Anmelden, ich klick's dann weg.",
		"notiz": "Meldung „tpagent.exe nicht gefunden“ nach jeder Anmeldung."},
	{"id": "seit", "frage": "Seit wann?",
		"antwort": "Seit wir letzte Woche dieses TurboPutz runtergeschmissen haben. Das hat uns ja die Scans gelöscht.",
		"notiz": "Seit der Deinstallation von TurboPutz."},
	{"id": "sonst", "frage": "Was startet bei dir sonst noch automatisch?",
		"antwort": "Wolke Sync für die Dateien und das Sicherheitsprogramm. Die sollen bleiben!",
		"notiz": "Wolke Sync und Fenster-Sicherheit bleiben im Autostart."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich installiere TurboPutz kurz wieder und deinstalliere es sauber.",
		"antwort": "Bloß nicht, das Ding hat uns die Scans gelöscht! Geht das nicht anders?",
		"notiz": "Falle: problematische Software nicht wieder aufspielen."},
]

const ZEILEN_331 := [
	{"id": "fa", "text": "Auftrag: Fehlermeldung „tpagent.exe nicht gefunden“ nach jeder Anmeldung"},
	{"id": "befund", "text": "Befund: Wert TurboPutzAgent im Run-Schlüssel (HKCU) zeigt auf gelöschte tpagent.exe"},
	{"id": "neu", "text": "TurboPutz neu installiert und deinstalliert"},
	{"id": "alles", "text": "Run-Schlüssel des Benutzers komplett gelöscht"},
	{"id": "inst", "text": "Wert TurboPutzAgent mit reg delete entfernt, Wolke Sync und Fenster-Sicherheit unverändert"},
	{"id": "test1", "text": "Test: Neustart und Anmeldung ohne Fehlermeldung"},
	{"id": "kunde", "text": "Meister informiert: Deinstallationsreste im Autostart"},
]

var hkcu := {"WolkeSync": "\"C:\\Programme\\Wolke Sync\\wolkesync.exe\" /background", "TurboPutzAgent": "\"" + PFAD + "\" /silent"}
var hklm := {"FensterSicherheit": "%ProgramFiles%\\Fenster-Sicherheit\\fsicon.exe", "KronDiagTray": "\"C:\\Programme\\KronDiag\\bin\\kdtray.exe\""}
var meldung_offen := false
var meldungen := 0
var starts := 0
var befund_meldung := false
var befund_reg := false
var test_ok := false


func _init() -> void:
	last_line = "Jedes Mal, wenn ich mich am Werkstatt-PC anmelde, kommt so eine Fehlermeldung. Nervt total."


func auftrag_id() -> String:
	return "3.31"


func titel() -> String:
	return "Auftrag 3.31: „Bei jeder Anmeldung kommt eine Fehlermeldung“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_331


func ticket_zeilen() -> Array:
	return ZEILEN_331


func ticket_nr() -> String:
	return "#20261223-331"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder klickt jeden Morgen dieselbe Fehlermeldung weg.", "farbe": Color(0.25, 0.35, 0.3)}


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




func on_os_started() -> void:
	super()
	starts += 1
	meldung_offen = hkcu.has("TurboPutzAgent")
	if starts > 1 and not meldung_offen and _behoben() and not test_ok:
		test_ok = true
		log_event("Neustart: keine Fehlermeldung beim Anmelden")


func on_monitor_click(m) -> void:
	super(m)
	if not meldung_offen or Game.hud.bildschirm == null or Game.hud.bildschirm.os == null:
		return
	meldung_offen = false
	meldungen += 1
	if not befund_meldung:
		befund_meldung = true
		log_event("Meldung beim Anmelden: tpagent.exe nicht gefunden")
	Game.hud.bildschirm.os.meldung(PFAD, "Fenster kann „%s“ nicht finden. Stellen Sie sicher, dass Sie den Namen richtig eingegeben haben, und wiederholen Sie den Vorgang." % PFAD, "warnung")


func _schluessel(al: String) -> String:
	var a := al.replace("hkey_current_user", "hkcu").replace("hkey_local_machine", "hklm").replace("\"", "")
	if HKCU_RUN in a:
		return "hkcu"
	if HKLM_RUN in a:
		return "hklm"
	return ""


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "dir" and "turboputz" in al:
		Game.add_time(4, "sicht")
		return " Datenträger in Laufwerk C: ist System\n\n Verzeichnis von C:\\Programme\n\nDatei nicht gefunden"
	if p != "reg" or args.is_empty():
		return null
	var k := _schluessel(al)
	if k == "":
		return null
	var werte: Dictionary = hkcu if k == "hkcu" else hklm
	var name := "HKEY_CURRENT_USER" if k == "hkcu" else "HKEY_LOCAL_MACHINE"
	var pfad := name + "\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"
	var befehl := str(args[0]).to_lower()
	if befehl == "query":
		Game.add_time(6, "sicht")
		var t := "\n" + pfad + "\n"
		for w in werte.keys():
			t += "    %-20s REG_SZ    %s\n" % [w, werte[w]]
		if k == "hkcu" and werte.has("TurboPutzAgent") and not befund_reg:
			befund_reg = true
			log_event("reg query HKCU Run: TurboPutzAgent zeigt auf %s" % PFAD)
		return t
	if befehl == "delete":
		if not "/f" in al:
			return "Wert ... löschen (Ja/Nein)? Nein\n(Ohne /f fragt reg nach – im Skript mit /f bestätigen.)"
		if "/v" in al:
			var v := al.get_slice("/v", 1).strip_edges().get_slice(" ", 0).replace("\"", "")
			for w in werte.keys():
				if str(w).to_lower() == v:
					werte.erase(w)
					Game.add_time(5, "sicht")
					log_event("reg delete %s Run /v %s" % [k.to_upper(), w])
					if w != "TurboPutzAgent":
						malus.append([-10, "Autostart-Eintrag %s gelöscht, der gebraucht wird." % w])
					test_ok = false
					return "Der Vorgang wurde erfolgreich beendet."
			return "FEHLER: Der angegebene Registrierungsschlüssel bzw. Wert wurde nicht gefunden."
		# ganzer Schlüssel
		Game.add_time(5, "sicht")
		var weg := werte.size()
		werte.clear()
		if weg > 0:
			malus.append([-15, "Ganzen Run-Schlüssel %s gelöscht: Auch benötigte Autostarts sind weg." % k.to_upper()])
		log_event("reg delete %s Run /f (ganzer Schlüssel, Falle)" % k.to_upper())
		test_ok = false
		return "Der Vorgang wurde erfolgreich beendet."
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func informieren_text() -> String:
	return "Meister informieren (Rest im Autostart)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Das Programm war also weg, nur der Startbefehl stand noch drin. Gut, dass Wolke Sync noch läuft."
	log_event("Meister informiert (Run-Schlüssel)")
	talk_customer()


func _behoben() -> bool:
	return not hkcu.has("TurboPutzAgent") and hkcu.has("WolkeSync") and hklm.size() == 2


func _ursache_bekannt() -> bool:
	return befund_meldung and befund_reg


func admin_ziel() -> String:
	if not befund_meldung:
		return "Am Werkstatt-PC Platz nehmen und die Meldung lesen."
	if not befund_reg:
		return "cmd: reg query HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"
	if hkcu.has("TurboPutzAgent"):
		return "cmd: reg delete HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run /v TurboPutzAgent /f"
	if not test_ok:
		return "Neu starten (shutdown /r /t 0) und prüfen, ob die Meldung weg ist."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if hkcu.has("TurboPutzAgent"):
		return "Was beim Anmelden startet, steht in den Run-Schlüsseln unter HKCU und HKLM. Nur den einen Wert löschen, nicht den Schlüssel."
	return "Neu starten und prüfen, ob die Meldung ausbleibt."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"alles":
			return not hkcu.has("WolkeSync")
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
	var bronze: bool = not hkcu.has("TurboPutzAgent")
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[not hkcu.has("TurboPutzAgent"), "Autostart-Rest von TurboPutz entfernt"],
		[_behoben(), "Nur dieser Wert gelöscht, Wolke Sync und Fenster-Sicherheit starten weiter"],
		[test_ok, "Funktionstest: Neustart ohne Fehlermeldung"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Meldung und Run-Eintrag als Ursache belegt"],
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
	var s := "Fragen: was steht in der Meldung (tpagent.exe), seit wann (TurboPutz deinstalliert), was soll weiter starten. TurboPutz nicht wieder installieren. "
	s += "Am PC die Meldung lesen. cmd: reg query HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run – TurboPutzAgent zeigt auf eine gelöschte Datei (dir bestätigt). "
	s += "reg delete … /v TurboPutzAgent /f – nur diesen Wert, nicht den Schlüssel. Neustart: keine Meldung. Ticket, Meister informieren."
	return s
