class_name Fall361
extends FallAdmin
## Auftrag 3.61: „Kalkulationsprogramm will plötzlich ein Admin-Kennwort“ – Seit Jonas KronKalk „repariert“ hat,
## fragt die Benutzerkontensteuerung bei jedem Start nach Administrator-Anmeldedaten; die Kollegen haben keine. Ursache:
## Kompatibilitätseinstellung „Programm als Administrator ausführen“ für alle Benutzer, gespeichert unter
## HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers (Wert = Pfad, Daten „~ RUNASADMIN“).
## Methode: `kronkalk` starten (Abfrage), `reg query …\Layers` in HKCU (leer) und HKLM (Eintrag), `reg delete … /v
## "C:\Programme\KronKalk\kronkalk.exe" /f`, Start als Benutzer im Gespräch. Falle: den Kollegen Admin-Rechte geben
## (−15), ganzen Layers-Schlüssel löschen (andere Einträge weg, −5). Notlösung: Admin-Kennwort eintippen bei jedem Start
## (Bronze). Fehlerbild: os-runasadmin-layer.
const FRAGEN_361 := [
	{"id": "was", "frage": "Was erscheint beim Start von KronKalk?",
		"antwort": "„Möchten Sie zulassen, dass durch diese App Änderungen an Ihrem Gerät vorgenommen werden?“ – mit Feldern für Benutzer und Kennwort.",
		"notiz": "UAC-Abfrage mit Anmeldedaten."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit Jonas gestern KronKalk „repariert“ hat. Das Programm wollte die Vorlagen nicht speichern.",
		"notiz": "Seit Jonas' Reparaturversuch."},
	{"id": "andere", "frage": "Fragt es bei allen Kollegen?",
		"antwort": "Ja, bei jedem, der sich an diesem PC anmeldet.",
		"notiz": "Alle Benutzer betroffen – nicht nur ein Profil."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "KronKalk ist kaputt, ich installiere es neu.",
		"antwort": "Dann sind meine Kalkulationsvorlagen weg? Jonas hat das schon zweimal gemacht.",
		"notiz": "Falle: Neuinstallation ändert nichts."},
]

const ZEILEN_361 := [
	{"id": "fa", "text": "Auftrag: KronKalk verlangt bei jedem Start Admin-Anmeldedaten"},
	{"id": "befund", "text": "Befund: AppCompatFlags\\Layers in HKLM mit RUNASADMIN für kronkalk.exe"},
	{"id": "neu", "text": "KronKalk neu installiert"},
	{"id": "inst", "text": "Kompatibilitätseintrag für kronkalk.exe in HKLM gelöscht"},
	{"id": "test1", "text": "Test: KronKalk startet als Standardbenutzer ohne Abfrage, Vorlagen speichern geht"},
	{"id": "kunde", "text": "Meister informiert: Programme nicht als Administrator ausführen lassen"},
]

var eintrag := true
var schluessel_weg := false
var admins := false
var befund_start := false
var befund_hkcu := false
var befund_hklm := false
var mit_kennwort := false
var test_ok := false


func _init() -> void:
	last_line = "KronKalk will seit gestern bei jedem Start ein Admin-Kennwort. Das haben wir nicht – und ich will es auch keinem geben. Was ist da los?"


func auftrag_id() -> String:
	return "3.61"


func titel() -> String:
	return "Auftrag 3.61: „Kalkulationsprogramm will plötzlich ein Admin-Kennwort“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_361


func ticket_zeilen() -> Array:
	return ZEILEN_361


func ticket_nr() -> String:
	return "#20261225-361"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder kalkuliert Reparaturen mit KronKalk.", "farbe": Color(0.25, 0.35, 0.3)}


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


const KEY_361 := "appcompatflags\\layers"
const EXE_361 := "C:\\Programme\\KronKalk\\kronkalk.exe"


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	if p == "kronkalk" or (p == "start" and "kronkalk" in al):
		Game.add_time(10, "sicht")
		befund_start = true
		log_event("KronKalk gestartet: %s" % ("Abfrage" if eintrag else "ohne Abfrage"))
		if eintrag:
			return "Benutzerkontensteuerung: „Möchten Sie zulassen, dass durch diese App Änderungen an Ihrem Gerät vorgenommen werden?“\nKronKalk 7 · Kronwerk Software\nGeben Sie den Benutzernamen und das Kennwort eines Administrators ein.\n(abgebrochen)"
		return "KronKalk 7 wird gestartet ... Kalkulation „Reparatur Standard“ geladen."
	if p == "net" and args.size() >= 3 and str(args[0]).to_lower() == "localgroup" and "administratoren" in al and "/add" in al:
		Game.add_time(5, "sicht")
		if not admins:
			admins = true
			malus.append([-15, "Benutzer zu Administratoren gemacht – nur damit ein Programm startet."])
			log_event("Benutzer in Administratoren (Falle)")
		return "Der Befehl wurde erfolgreich ausgeführt."
	if p != "reg" or args.size() < 2:
		return null
	if not KEY_361 in al:
		return null
	var op := str(args[0]).to_lower()
	var hklm := "hklm" in al or "hkey_local_machine" in al
	Game.add_time(8, "sicht")
	if op == "query":
		if not hklm:
			befund_hkcu = true
			log_event("reg query HKCU Layers: leer")
			return "\nHKEY_CURRENT_USER\\Software\\Microsoft\\Windows NT\\CurrentVersion\\AppCompatFlags\\Layers\n"
		befund_hklm = true
		log_event("reg query HKLM Layers")
		if schluessel_weg:
			return "FEHLER: Der angegebene Registrierungsschlüssel bzw. Wert wurde nicht gefunden."
		var t := "\nHKEY_LOCAL_MACHINE\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\AppCompatFlags\\Layers\n"
		t += "    C:\\Programme\\KronScan\\scanagent.exe    REG_SZ    ~ HIGHDPIAWARE\n"
		if eintrag:
			t += "    %s    REG_SZ    ~ RUNASADMIN\n" % EXE_361
		return t
	if op == "delete":
		if not hklm:
			return "FEHLER: Der angegebene Registrierungsschlüssel bzw. Wert wurde nicht gefunden."
		if not "/f" in al:
			return "Registrierungswert löschen (Ja/Nein)? (abgebrochen – mit /f ohne Rückfrage)"
		if "/v" in al:
			if "kronkalk" in al and eintrag:
				eintrag = false
				test_ok = false
				log_event("RUNASADMIN für kronkalk.exe gelöscht")
				return "Der Vorgang wurde erfolgreich beendet."
			return "FEHLER: Der angegebene Registrierungsschlüssel bzw. Wert wurde nicht gefunden."
		if not schluessel_weg:
			schluessel_weg = true
			eintrag = false
			test_ok = false
			malus.append([-5, "Ganzen Layers-Schlüssel gelöscht – auch die DPI-Einstellung des Scan-Agenten ist weg."])
			log_event("Layers-Schlüssel gelöscht (Falle)")
		return "Der Vorgang wurde erfolgreich beendet."
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Meister startet KronKalk mit seinem Konto und speichert eine Vorlage", start_test])
	if not mit_kennwort and eintrag:
		opts.append(["Admin-Kennwort bei jedem Start für ihn eintippen", _kennwort])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func start_test() -> void:
	Game.add_time(60, "sicht")
	if eintrag and not admins:
		last_line = "Wieder die Abfrage mit Benutzer und Kennwort. Ich komme nicht rein."
	elif admins:
		last_line = "Startet – aber nur, weil ich jetzt Administrator bin. Das wollte ich nicht!"
	else:
		last_line = "KronKalk startet ohne Abfrage, die Vorlage „Reparatur Standard“ ist gespeichert."
		if schluessel_weg:
			last_line += " Nur der Scan-Agent sieht jetzt winzig aus."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("KronKalk startet als Standardbenutzer")
	talk_customer()


func _kennwort() -> void:
	Game.add_time(60, "sicht")
	mit_kennwort = true
	log_event("Admin-Kennwort eingetippt (Notlösung)")
	last_line = "Mit deinem Kennwort ging es jetzt. Und morgen früh? Und bei den anderen?"
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Kompatibilitätseintrag entfernt)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Jonas hatte also „Als Administrator ausführen“ für alle Benutzer angehakt. Das sag ich ihm."
	log_event("Meister informiert (RUNASADMIN)")
	talk_customer()


func _behoben() -> bool:
	return not eintrag and not admins and not schluessel_weg


func _ursache_bekannt() -> bool:
	return befund_start and befund_hklm


func admin_ziel() -> String:
	if not befund_start:
		return "cmd: kronkalk"
	if not befund_hklm:
		return "cmd: reg query \"HKLM\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\AppCompatFlags\\Layers\""
	if eintrag:
		return "cmd: reg delete … Layers /v \"%s\" /f" % EXE_361
	if not test_ok:
		return "Gespräch: KronKalk als Standardbenutzer starten"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_hklm:
		return "„Als Administrator ausführen“ kann man je Programm festlegen – für einen Benutzer oder für alle. Wo speichert Fenster das?"
	return "Unter HKLM\\…\\AppCompatFlags\\Layers steht RUNASADMIN für kronkalk.exe. Nur diesen Wert löschen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return not eintrag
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
	var bronze: bool = not eintrag or mit_kennwort or admins
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and befund_hkcu and asked.has("andere") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "KronKalk lässt sich wieder starten"],
		[_behoben(), "Nur der RUNASADMIN-Eintrag entfernt, keine Admin-Rechte"],
		[test_ok, "Funktionstest: Start als Standardbenutzer"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: HKCU und HKLM verglichen"],
		[befund_hkcu and asked.has("andere"), "Alle Benutzer betroffen, HKCU geprüft"],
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
	var s := "Fragen: was (UAC mit Anmeldedaten), seit (Jonas' Reparatur), andere (alle Benutzer). Keine Neuinstallation. "
	s += "cmd: kronkalk (Abfrage), reg query HKCU\\…\\AppCompatFlags\\Layers (leer), reg query HKLM\\…\\Layers (~ RUNASADMIN), "
	s += "reg delete HKLM\\…\\Layers /v \"%s\" /f. Nicht den ganzen Schlüssel, keine Admin-Rechte. " % EXE_361
	s += "Start als Meister testen, Ticket, Meister informieren."
	return s
