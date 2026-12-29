class_name Fall353
extends FallAdmin
## Auftrag 3.53: „Explorer zeigt keine Vorschaubilder mehr“ – TurboTuner Pro hat unter HKCU\…\Explorer\Advanced
## den Wert IconsOnly = 1 gesetzt („Immer Symbole statt Miniaturansichten“) und schreibt ihn über den Run-Schlüssel bei
## jeder Anmeldung neu. Im Ordner D:\Fotos zeigt der Explorer nur noch Symbole.
## Methode: Ordner ansehen (Gespräch), Ordneroptionen > Ansicht über den Werkstatt-PC, `reg query …\Explorer\Advanced
## /v IconsOnly`, `reg add … /v IconsOnly /t REG_DWORD /d 0 /f` (wirkt erst nach Explorer-Neustart: `taskkill /im
## explorer.exe /f`, `start explorer`), `reg query …\CurrentVersion\Run`, `reg delete … /v TurboTuner /f` (oder
## TurboTuner deinstallieren); Test nach Neustart im Gespräch. Fallen: ganzen Schlüssel Advanced löschen (−10),
## Miniaturansichten-Cache leeren (hilft nicht). Nur umstellen ohne TurboTuner-Rest = Bronze. Fangfrage: Grafiktreiber
## neu installieren. Fehlerbild: os-iconsonly. Koordinaten: Werkstatt-PC auf Werkbank 2.
const FRAGEN_353 := [
	{"id": "was", "frage": "Was sehen Sie im Fotoordner?",
		"antwort": "Nur noch lauter gleiche Bildsymbole. Früher waren da kleine Vorschauen, da hab ich die Schadensfotos sofort gefunden.",
		"notiz": "Nur Symbole statt Miniaturansichten."},
	{"id": "seit", "frage": "Seit wann? Wurde etwas installiert?",
		"antwort": "Jonas hat letzte Woche so ein Tuning-Programm drübergejagt, „TurboTuner“. Seitdem ist der PC angeblich schneller.",
		"notiz": "TurboTuner Pro letzte Woche."},
	{"id": "neustart", "frage": "Haben Sie schon etwas probiert?",
		"antwort": "Ich hab in den Ordneroptionen was umgestellt, dann ging es. Am nächsten Morgen war es wieder weg.",
		"notiz": "Einstellung kommt nach jeder Anmeldung zurück."},
	# Fangfrage
	{"id": "treiber", "falle": true, "frage": "Das liegt am Grafiktreiber, ich installiere ihn neu.",
		"antwort": "Alles andere sieht doch normal aus. Nur die Vorschauen fehlen.",
		"notiz": "Falle: Grafiktreiber hat damit nichts zu tun."},
]

const ZEILEN_353 := [
	{"id": "fa", "text": "Auftrag: Explorer zeigt in D:\\Fotos nur Symbole statt Vorschaubildern"},
	{"id": "befund", "text": "Befund: IconsOnly = 1 unter Explorer\\Advanced, TurboTuner setzt den Wert bei jeder Anmeldung neu"},
	{"id": "treiber", "text": "Grafiktreiber neu installiert"},
	{"id": "inst", "text": "IconsOnly auf 0, TurboTuner-Eintrag im Run-Schlüssel entfernt"},
	{"id": "test1", "text": "Test: nach Neustart Vorschaubilder in D:\\Fotos"},
	{"id": "kunde", "text": "Meister informiert: keine Tuning-Programme"},
]

var icons_only := true
var explorer_icons := true
var run_da := true
var key_weg := false
var cache_geleert := false
var befund_sicht := false
var befund_reg := false
var befund_run := false
var test_ok := false


func _init() -> void:
	last_line = "Im Explorer sehe ich bei meinen Fotos keine Vorschauen mehr, nur noch Symbole. Und wenn ich es umstelle, ist es morgen wieder weg."


func auftrag_id() -> String:
	return "3.53"


func titel() -> String:
	return "Auftrag 3.53: „Explorer zeigt keine Vorschaubilder mehr“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_353


func ticket_zeilen() -> Array:
	return ZEILEN_353


func ticket_nr() -> String:
	return "#20261225-353"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder sortiert Schadensfotos im Explorer.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Datei-Explorer > Ordneroptionen > Ansicht", ordneroptionen], ["Datenträgerbereinigung: Miniaturansichten", _cache]]


func vorschau() -> bool:
	return not explorer_icons


func ordneroptionen() -> void:
	Game.add_time(15, "sicht")
	var t := "Ordneroptionen > Ansicht\n\n[%s] Immer Symbole statt Miniaturansichten anzeigen\n[x] Erweiterungen bei bekannten Dateitypen ausblenden" % ("x" if icons_only else " ")
	var opts: Array = []
	if icons_only:
		opts.append(["Haken entfernen, Übernehmen", _haken_weg])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Ordneroptionen")


func _haken_weg() -> void:
	Game.add_time(10, "sicht")
	icons_only = false
	explorer_icons = false
	test_ok = false
	log_event("Ordneroptionen: Symbole statt Miniaturansichten aus")
	ordneroptionen()


func _cache() -> void:
	Game.add_time(60, "sicht")
	cache_geleert = true
	log_event("Miniaturansichten-Cache geleert")
	Game.hud.show_dialog("Werkstatt-PC", "Datenträgerbereinigung\n\nMiniaturansichten (38,2 MB) gelöscht.", [["Schließen", func(): Game.hud.close_dialog()]], "", "Datenträgerbereinigung")


func _ist_adv(al: String) -> bool:
	return "explorer\\advanced" in al


func _ist_run(al: String) -> bool:
	return "currentversion\\run" in al


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "")
	if p == "reg" and not args.is_empty():
		var op := str(args[0]).to_lower()
		Game.add_time(6, "sicht")
		if _ist_adv(al):
			if op == "query":
				if key_weg:
					return "FEHLER: Der angegebene Registrierungsschlüssel bzw. Wert wurde nicht gefunden."
				befund_reg = true
				log_event("reg query Advanced: IconsOnly %d" % (1 if icons_only else 0))
				return "\nHKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced\n    IconsOnly    REG_DWORD    0x%d" % (1 if icons_only else 0)
			if op == "add":
				if not "iconsonly" in al:
					return null
				if not "/d 0" in al:
					return "Der Vorgang wurde erfolgreich beendet."
				icons_only = false
				test_ok = false
				log_event("reg add IconsOnly 0")
				return "Der Vorgang wurde erfolgreich beendet."
			if op == "delete":
				if "/v" in al:
					return "Der Vorgang wurde erfolgreich beendet."
				if not key_weg:
					key_weg = true
					icons_only = false
					malus.append([-10, "Ganzen Schlüssel Explorer\\Advanced gelöscht – alle Explorer-Einstellungen des Benutzers auf Standard."])
					log_event("reg delete Advanced (Falle)")
				return "Der Vorgang wurde erfolgreich beendet."
		if _ist_run(al):
			if op == "query":
				befund_run = true
				log_event("reg query Run")
				var t := "\nHKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Run\n    OneSync    REG_SZ    C:\\Programme\\OneSync\\onesync.exe /background"
				if run_da:
					t += "\n    TurboTuner    REG_SZ    C:\\Programme\\TurboTuner\\tt.exe /apply-profile"
				return t
			if op == "delete":
				if "turbotuner" in al and run_da:
					run_da = false
					test_ok = false
					log_event("reg delete Run TurboTuner")
					return "Der Vorgang wurde erfolgreich beendet."
				return "FEHLER: Der angegebene Registrierungsschlüssel bzw. Wert wurde nicht gefunden."
		return null
	if p == "taskkill" and "explorer.exe" in al:
		Game.add_time(3, "sicht")
		log_event("taskkill explorer.exe")
		return "ERFOLGREICH: Der Prozess \"explorer.exe\" mit PID 6120 wurde beendet."
	if p == "start" and "explorer" in al:
		Game.add_time(5, "sicht")
		explorer_icons = icons_only
		log_event("Explorer neu gestartet")
		return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["D:\\Fotos im Explorer öffnen", ordner])
	opts.append(["PC neu starten, anmelden, D:\\Fotos öffnen", neustart_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func _ordner_text() -> String:
	if vorschau():
		return "D:\\Fotos: Vorschaubilder der Schadensfotos – Display, Gehäuse, Platine."
	return "D:\\Fotos: 214 gleiche Bildsymbole, keine Vorschau."


func ordner() -> void:
	Game.add_time(20, "sicht")
	last_line = _ordner_text()
	if not vorschau() and not befund_sicht:
		befund_sicht = true
		log_event("D:\\Fotos: nur Symbole")
	talk_customer()


func neustart_test() -> void:
	Game.add_time(120, "sicht")
	if run_da:
		icons_only = true
		log_event("Anmeldung: TurboTuner setzt IconsOnly = 1")
	explorer_icons = icons_only
	last_line = "Nach dem Neustart. " + _ordner_text()
	if vorschau() and _behoben() and not test_ok:
		test_ok = true
		log_event("Nach Neustart: Vorschaubilder da")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (keine Tuning-Programme)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "TurboTuner fliegt runter, und Jonas installiert so was nicht mehr ohne zu fragen."
	log_event("Meister informiert (TurboTuner)")
	talk_customer()


func _behoben() -> bool:
	return vorschau() and not run_da and not key_weg


func _ursache_bekannt() -> bool:
	return befund_sicht and befund_reg and befund_run


func admin_ziel() -> String:
	if not befund_sicht:
		return "Gespräch: D:\\Fotos ansehen"
	if not befund_reg:
		return "Werkstatt-PC, cmd: reg query \"HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced\" /v IconsOnly"
	if not befund_run:
		return "cmd: reg query \"HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run\""
	if run_da:
		return "cmd: reg delete …\\Run /v TurboTuner /f"
	if not vorschau():
		return "IconsOnly auf 0 und Explorer neu starten (oder Ordneroptionen)"
	if not test_ok:
		return "Gespräch: Neustart und D:\\Fotos öffnen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_run:
		return "Die Einstellung kommt nach jeder Anmeldung zurück. Wer schreibt sie – und wo startet das?"
	return "IconsOnly auf 0, den TurboTuner-Eintrag aus dem Run-Schlüssel nehmen, dann nach einem Neustart prüfen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"treiber":
			return false
		"inst":
			return not icons_only and not run_da and not key_weg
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
	var bronze: bool = vorschau()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and not cache_geleert and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Vorschaubilder wieder da"],
		[_behoben(), "IconsOnly 0, TurboTuner-Autostart entfernt, Schlüssel nicht gelöscht"],
		[test_ok, "Funktionstest: Vorschau nach Neustart"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Symbole, IconsOnly und Run-Eintrag belegt"],
		[not cache_geleert, "Kein unnötiges Cache-Leeren"],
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
	var s := "Fragen: was im Ordner (nur Symbole), seit wann (TurboTuner), schon probiert (kommt wieder). Grafiktreiber ist es nicht. "
	s += "Ordner ansehen, cmd: reg query …\\Explorer\\Advanced /v IconsOnly (1), reg query …\\CurrentVersion\\Run (TurboTuner /apply-profile). "
	s += "reg delete …\\Run /v TurboTuner /f, reg add …\\Advanced /v IconsOnly /t REG_DWORD /d 0 /f, taskkill /im explorer.exe /f, start explorer. "
	s += "Schlüssel nicht löschen, Cache nicht leeren. Neustart-Test, Ticket, Meister informieren."
	return s
