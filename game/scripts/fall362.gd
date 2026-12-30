class_name Fall362
extends FallAdmin
## Auftrag 3.62: „Preise im Export sind tausendmal zu hoch“ – Seit Jonas den Werkstatt-PC „auf Englisch für die
## Lieferanten-Tabellen“ umgestellt hat, schreibt der Exporter von KronKalk Preise wie 1,234.50: Fenster OS liefert als
## Dezimaltrennzeichen „.“ und als Tausendertrennzeichen „,“ (HKCU\Control Panel\International sDecimal/sThousand),
## die Buchhaltung liest 1.234,50 € als 1234 € 50 Cent falsch ein. Methode: `kronkalk /export` (Beispielzeile),
## `reg query "HKCU\Control Panel\International" /v sDecimal` und `/v sThousand`, `reg add … /v sDecimal /t REG_SZ /d ,
## /f` und `… /v sThousand /d . /f`, Export neu (KronKalk liest die Formate beim Start). Nur sDecimal ändern = beide
## Zeichen gleich, Export unbrauchbar. Falle: HKU\.DEFAULT oder HKLM ändern (wirkt nicht), Werte im Export von Hand
## korrigieren (Bronze). Fehlerbild: os-dezimaltrennzeichen.
const FRAGEN_362 := [
	{"id": "was", "frage": "Was ist an den Preisen falsch?",
		"antwort": "Im Export steht „1,234.50“. Die Buchhaltung liest daraus 1,23 € – oder gleich 123.450 €, je nach Laune.",
		"notiz": "Punkt und Komma vertauscht."},
	{"id": "seit", "frage": "Seit wann?",
		"antwort": "Seit Jonas den PC für die englischen Lieferanten-Tabellen „umgestellt“ hat. Die Menüs sind aber noch deutsch.",
		"notiz": "Seit Jonas' Umstellung, Sprache unverändert."},
	{"id": "andere", "frage": "Passiert das an anderen PCs auch?",
		"antwort": "Nein, am Empfang exportiert KronKalk richtig.",
		"notiz": "Nur dieser PC, also Einstellung am PC."},
	# Fangfrage
	{"id": "hand", "falle": true, "frage": "Ich korrigiere die Zahlen im Export einfach von Hand.",
		"antwort": "Jeden Monat 400 Zeilen? Das muss doch anders gehen.",
		"notiz": "Falle: Handarbeit löst nichts."},
]

const ZEILEN_362 := [
	{"id": "fa", "text": "Auftrag: KronKalk-Export mit vertauschten Dezimal- und Tausendertrennzeichen"},
	{"id": "befund", "text": "Befund: HKCU\\Control Panel\\International sDecimal „.“ und sThousand „,“"},
	{"id": "neu", "text": "KronKalk neu installiert"},
	{"id": "inst", "text": "sDecimal auf „,“ und sThousand auf „.“ zurückgesetzt"},
	{"id": "test1", "text": "Test: neuer Export zeigt 1.234,50, Buchhaltung liest richtig ein"},
	{"id": "kunde", "text": "Meister informiert: Zahlenformat nicht für einzelne Tabellen umstellen"},
]

var dez := "."
var tsd := ","
var falsch_ort := false
var hand := false
var befund_export := false
var befund_dez := false
var befund_tsd := false
var test_ok := false


func _init() -> void:
	last_line = "Die Buchhaltung beschwert sich: Im Export von KronKalk stehen die Preise falsch. Aus 1.234,50 € wird Unsinn. Schau mal, was am Werkstatt-PC los ist."


func auftrag_id() -> String:
	return "3.62"


func titel() -> String:
	return "Auftrag 3.62: „Preise im Export sind tausendmal zu hoch“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_362


func ticket_zeilen() -> Array:
	return ZEILEN_362


func ticket_nr() -> String:
	return "#20261225-362"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder rechnet mit KronKalk ab.", "farbe": Color(0.25, 0.35, 0.3)}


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


const KEY_362 := "control panel\\international"


func _zahl() -> String:
	return "1" + tsd + "234" + dez + "50"


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	if p == "kronkalk" and "/export" in al:
		Game.add_time(20, "sicht")
		befund_export = true
		log_event("kronkalk /export: %s" % _zahl())
		var t := "KronKalk 7 · Export nach C:\\Export\\rechnungen.csv ...\nBeispielzeile: R-2026-0412;Netzteiltausch;%s\n" % _zahl()
		if dez == tsd:
			t += "Warnung: Dezimal- und Tausendertrennzeichen sind gleich – Export abgebrochen."
		else:
			t += "412 Zeilen exportiert."
		return t
	if p != "reg" or args.size() < 2 or not KEY_362 in al:
		return null
	var op := str(args[0]).to_lower()
	var hkcu := al.begins_with(op + " hkcu") or "hkey_current_user" in al
	Game.add_time(8, "sicht")
	var wert := ""
	if "/v sdecimal" in al:
		wert = "sdecimal"
	elif "/v sthousand" in al:
		wert = "sthousand"
	if op == "query":
		if not hkcu:
			return "\nHKEY_USERS\\.DEFAULT\\Control Panel\\International\n    sDecimal    REG_SZ    ,\n    sThousand    REG_SZ    .\n\n(Gilt für den Anmeldebildschirm, nicht für den angemeldeten Benutzer.)"
		var t := "\nHKEY_CURRENT_USER\\Control Panel\\International\n"
		if wert != "sthousand":
			befund_dez = true
			t += "    sDecimal    REG_SZ    %s\n" % dez
		if wert != "sdecimal":
			befund_tsd = true
			t += "    sThousand    REG_SZ    %s\n" % tsd
		if wert == "":
			t += "    LocaleName    REG_SZ    de-DE\n"
		log_event("reg query International: sDecimal %s, sThousand %s" % [dez, tsd])
		return t
	if op == "add":
		if wert == "":
			return null
		var i := al.find("/d ")
		if i < 0:
			return "FEHLER: Ungültige Syntax. /d Wert angeben."
		var d := al.substr(i + 3).strip_edges().get_slice(" ", 0)
		if not hkcu:
			if not falsch_ort:
				falsch_ort = true
				malus.append([-5, "Zahlenformat außerhalb des Benutzerprofils geändert – wirkt für Frau Schröders Programme nicht."])
				log_event("International außerhalb HKCU geändert (wirkungslos)")
			return "Der Vorgang wurde erfolgreich beendet."
		if wert == "sdecimal":
			dez = d
		else:
			tsd = d
		test_ok = false
		log_event("reg add %s = %s" % [wert, d])
		return "Der Vorgang wurde erfolgreich beendet."
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Buchhaltung liest den neuen Export ein", import_test])
	if not hand:
		opts.append(["Preise im Export von Hand korrigieren", _hand])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func import_test() -> void:
	Game.add_time(90, "sicht")
	if dez == "," and tsd == ".":
		last_line = "Die Buchhaltung meldet: 412 Rechnungen eingelesen, Summen stimmen. 1.234,50 € sind 1.234,50 €."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Export in der Buchhaltung richtig eingelesen")
	elif dez == tsd:
		last_line = "Der Export bricht ab: Dezimal- und Tausendertrennzeichen sind gleich."
	elif hand:
		last_line = "Die von Hand korrigierte Datei geht. Und nächsten Monat wieder dasselbe."
	else:
		last_line = "Wieder Unsinn: Die Buchhaltung liest „%s“ falsch." % _zahl()
	talk_customer()


func _hand() -> void:
	Game.add_time(600, "sicht")
	hand = true
	log_event("Preise von Hand korrigiert (Notlösung)")
	last_line = "Zehn Minuten Suchen und Ersetzen – die Datei stimmt jetzt. Einmal."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Zahlenformat zurückgesetzt)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Jonas hat also nur die Trennzeichen getauscht, nicht die Sprache. Für englische Tabellen soll er das Importformat in der Tabelle wählen."
	log_event("Meister informiert (Trennzeichen)")
	talk_customer()


func _behoben() -> bool:
	return dez == "," and tsd == "." and not falsch_ort


func _ursache_bekannt() -> bool:
	return befund_export and befund_dez and befund_tsd


func admin_ziel() -> String:
	if not befund_export:
		return "cmd: kronkalk /export"
	if not befund_dez or not befund_tsd:
		return "cmd: reg query \"HKCU\\Control Panel\\International\""
	if dez != ",":
		return "cmd: reg add \"HKCU\\Control Panel\\International\" /v sDecimal /t REG_SZ /d , /f"
	if tsd != ".":
		return "cmd: reg add \"HKCU\\Control Panel\\International\" /v sThousand /t REG_SZ /d . /f"
	if not test_ok:
		return "Gespräch: Buchhaltung liest den neuen Export ein"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_dez:
		return "Programme holen Dezimal- und Tausendertrennzeichen aus den Regionaleinstellungen des Benutzers. Wo stehen die?"
	return "sDecimal und sThousand unter HKCU\\Control Panel\\International – beide zurücksetzen, sonst sind die Zeichen gleich."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return dez == "," and tsd == "."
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
	var bronze: bool = (dez == "," and tsd == ".") or hand
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("andere") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Export wird richtig eingelesen"],
		[_behoben(), "Beide Trennzeichen im Benutzerprofil zurückgesetzt"],
		[test_ok, "Funktionstest: Buchhaltung liest den Export ein"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Export und beide Registrierungswerte belegt"],
		[asked.has("andere"), "Andere PCs verglichen"],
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
	var s := "Fragen: was (1,234.50), seit (Jonas' Umstellung), andere (Empfang exportiert richtig). Keine Handarbeit. "
	s += "cmd: kronkalk /export, reg query \"HKCU\\Control Panel\\International\" (sDecimal „.“, sThousand „,“), "
	s += "reg add … /v sDecimal /t REG_SZ /d , /f und reg add … /v sThousand /t REG_SZ /d . /f. Nicht HKU\\.DEFAULT. "
	s += "Export neu, Buchhaltung testet, Ticket, Meister informieren."
	return s
