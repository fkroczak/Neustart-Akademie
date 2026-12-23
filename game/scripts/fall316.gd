class_name Fall316
extends FallAdmin
## Auftrag 3.16: „Netzlaufwerk ist nach jedem Neustart weg“ – interner Auftrag: Am Werkstatt-PC auf Werkbank 2 fehlt
## nach jedem Neustart das Laufwerk S: (\\fs01\scans), in das der Werkstatt-Laser die Scans legt. Ursache: Die
## Verbindung wurde mit „net use“ angelegt, während die Einstellung „Neue Verbindungen werden nicht gespeichert“
## galt; Windows stellt sie bei der Anmeldung nicht wieder her. Methode: `net use` lesen, `net use S: \\fs01\scans
## /persistent:yes`, neu starten, `net use` bzw. Explorer prüfen. Fallen: Batch-Datei in den Autostart (Fangfrage),
## falscher Buchstabe (Scan-Programm erwartet S:), nur verbinden ohne /persistent:yes. Fehlerbild: os-netzlaufwerk.
## Koordinaten: Werkstatt-PC auf Werkbank 2.

const PFAD := "\\\\fs01\\scans"
const BUCHSTABE := "S:"

const FRAGEN_316 := [
	{"id": "was", "frage": "Was genau fehlt nach dem Neustart?",
		"antwort": "Laufwerk S:, da landen die Scans vom Laser. Ich verbinde es jeden Morgen neu mit net use, abends ist es nach dem Ausschalten wieder weg.",
		"notiz": "S: = \\\\fs01\\scans, wird jeden Morgen von Hand mit net use verbunden, nach Neustart weg."},
	{"id": "wie", "frage": "Wie genau verbinden Sie es?",
		"antwort": "Einfach net use S: \\\\fs01\\scans. Hat Jonas mir so aufgeschrieben.",
		"notiz": "Ohne /persistent – ob gespeichert wird, hängt an der gemerkten Einstellung. net use zeigt sie an."},
	{"id": "buchstabe", "frage": "Muss es S: sein?",
		"antwort": "Ja, das Scan-Programm schaut fest auf S:.",
		"notiz": "Laufwerkbuchstabe S: ist fest vorgegeben."},
	# Fangfrage
	{"id": "batch", "falle": true, "frage": "Ich lege eine Batch-Datei mit net use in den Autostart.",
		"antwort": "Noch so ein Skript, das keiner mehr findet, wenn's mal klemmt? Geht das nicht ordentlich?",
		"notiz": "Falle: Windows merkt sich Verbindungen selbst (/persistent:yes). Autostart-Skripte sind Flickwerk."},
]

const ZEILEN_316 := [
	{"id": "fa", "text": "Meldung: Laufwerk S: (\\\\fs01\\scans) nach jedem Neustart weg"},
	{"id": "befund", "text": "Befund: net use – „Neue Verbindungen werden nicht gespeichert“"},
	{"id": "batch", "text": "Anmeldeskript mit net use im Autostart abgelegt"},
	{"id": "inst", "text": "S: mit net use /persistent:yes neu verbunden"},
	{"id": "test1", "text": "Test: nach Neustart S: wieder da (net use: OK)"},
	{"id": "kunde", "text": "Meister informiert: S: wird jetzt bei der Anmeldung wiederhergestellt"},
]

## Verbindungen: Buchstabe -> {"pfad", "persistent"}
var laufwerke := {}
## gemerkte Einstellung wie „net use /persistent“
var speichern := false
var befund := false
var starts := 0
var test_ok := false
var falscher_buchstabe := false


func _init() -> void:
	last_line = "Moin! Am PC auf Werkbank 2 ist jeden Morgen das Scan-Laufwerk S: weg. Ich verbinde es jedes Mal von Hand neu. Kannst du das dauerhaft machen?"


func auftrag_id() -> String:
	return "3.16"


func titel() -> String:
	return "Auftrag 3.16: „Netzlaufwerk ist nach jedem Neustart weg“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_316


func ticket_zeilen() -> Array:
	return ZEILEN_316


func ticket_nr() -> String:
	return "#20261223-316"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Am PC auf Werkbank 2 fehlt nach jedem Neustart das Scan-Laufwerk S:.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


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


	# gestern von Hand verbunden, nicht gespeichert: beim nächsten Start weg
	laufwerke = {BUCHSTABE: {"pfad": PFAD, "persistent": false}}


func on_os_started() -> void:
	super()
	starts += 1
	for b in laufwerke.keys():
		if not laufwerke[b]["persistent"]:
			laufwerke.erase(b)
	test_ok = false


func _pfad_ok(p: String) -> bool:
	return p.to_lower().trim_suffix("\\") == PFAD


## net use wie unter Windows (Auszug): Liste, Verbinden mit /persistent, /delete, /persistent allein.
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "net" or args.is_empty() or str(args[0]).to_lower() != "use":
		return null
	var rest: Array = args.slice(1)
	var pers = null
	var loeschen := false
	var teile: Array = []
	for a in rest:
		var s := str(a).to_lower()
		if s.begins_with("/persistent:"):
			var w := s.trim_prefix("/persistent:")
			if not w in ["yes", "no", "ja", "nein"]:
				return "Die Option %s ist unzulässig.\n\nWeitere Hilfe erhalten Sie durch Eingabe von NET HELPMSG 3952." % a
			pers = w in ["yes", "ja"]
		elif s == "/delete" or s == "/d":
			loeschen = true
		else:
			teile.append(str(a))
	Game.add_time(5, "netz")
	if teile.is_empty() and pers == null and not loeschen:
		return _liste()
	if pers != null:
		speichern = pers
	if teile.is_empty():
		log_event("net use /persistent:%s" % ("yes" if speichern else "no"))
		return "Der Befehl wurde erfolgreich ausgeführt."
	var lw := str(teile[0]).to_upper()
	if loeschen:
		if not laufwerke.has(lw):
			return "Die Netzwerkverbindung konnte nicht gefunden werden.\n\nWeitere Hilfe erhalten Sie durch Eingabe von NET HELPMSG 2250."
		laufwerke.erase(lw)
		log_event("net use %s /delete" % lw)
		return "%s wurde erfolgreich gelöscht." % lw
	if teile.size() < 2 or not lw.ends_with(":") or lw.length() != 2:
		return "Die Syntax dieses Befehls lautet:\n\nNET USE\n[Gerätename | *] [\\\\Computername\\Freigabename[\\Volume] [Kennwort | *]]\n        [/PERSISTENT:{YES | NO}] [/DELETE]"
	if laufwerke.has(lw):
		return "Systemfehler 85 aufgetreten.\n\nDer lokale Gerätename wird bereits verwendet."
	if not _pfad_ok(str(teile[1])):
		return "Systemfehler 53 aufgetreten.\n\nDer Netzwerkpfad wurde nicht gefunden."
	laufwerke[lw] = {"pfad": PFAD, "persistent": speichern}
	Game.add_time(10, "netz")
	log_event("net use %s %s (%s)" % [lw, PFAD, "gespeichert" if speichern else "nicht gespeichert"])
	if lw != BUCHSTABE and not falscher_buchstabe:
		falscher_buchstabe = true
	return "Der Befehl wurde erfolgreich ausgeführt."


func _liste() -> String:
	var s := "Neue Verbindungen werden %sgespeichert.\n\n" % ("" if speichern else "nicht ")
	if not speichern and not befund:
		befund = true
		log_event("net use: Neue Verbindungen werden nicht gespeichert")
	if laufwerke.is_empty():
		return s + "Es sind keine Einträge in der Liste.\n"
	s += "\nStatus       Lokal     Remote                    Netzwerk\n\n"
	s += "-------------------------------------------------------------------------------\n"
	for b in laufwerke:
		s += "OK           %s        %s              Fenster-Netzwerk\n" % [b, laufwerke[b]["pfad"]]
	if starts >= 2 and _behoben() and not test_ok:
		test_ok = true
		log_event("Test nach Neustart: S: verbunden (net use OK)")
	return s + "Der Befehl wurde erfolgreich ausgeführt.\n"


## Explorer „Dieser PC“: Netzlaufwerke
func explorer_extra() -> Array:
	var l: Array = []
	for b in laufwerke:
		l.append(["scans (\\\\fs01) (%s)" % b, 1800.0, 612.0])
	if starts >= 2 and _behoben() and not test_ok:
		test_ok = true
		log_event("Test nach Neustart: S: im Explorer")
	return l


func _behoben() -> bool:
	return laufwerke.has(BUCHSTABE) and laufwerke[BUCHSTABE]["persistent"]


func _ursache_bekannt() -> bool:
	return befund


func informieren_text() -> String:
	return "Meister informieren (S: wird jetzt gespeichert)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Prima, dann spar ich mir morgens das Getippe. Den Zettel von Jonas werf ich weg."
	log_event("Meister informiert (S: dauerhaft verbunden)")
	talk_customer()


func admin_ziel() -> String:
	if not befund:
		return "cmd: net use – welche Verbindungen gibt es, werden neue gespeichert?"
	if not _behoben():
		return "S: dauerhaft verbinden: net use S: %s /persistent:yes" % PFAD
	if starts < 2 or not test_ok:
		return "Neu starten (shutdown /r /t 0) und danach prüfen: net use oder Explorer."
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
	if not befund:
		return "net use ohne Parameter zeigt die Verbindungen und ob neue gespeichert werden."
	if not _behoben():
		return "/persistent:yes speichert die Verbindung und merkt sich die Einstellung für künftige Verbindungen."
	return "Ob es hält, zeigt erst ein Neustart."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"batch":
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
	var bronze: bool = _behoben()
	var silver: bool = bronze and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund and doc.get("befund", false) and informed and in_time and not falscher_buchstabe
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "S: mit /persistent:yes verbunden"],
		[test_ok, "Funktionstest: S: nach einem Neustart wieder da"],
		[doc_core and false_claims.is_empty(), "Ticket: Meldung, Lösung und Test dokumentiert, keine falschen Angaben"],
		[befund and doc.get("befund", false), "Sonderleistung: Ursache mit net use belegt"],
		[not falscher_buchstabe, "Kein falscher Laufwerkbuchstabe verbunden"],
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
	var s := "Fragen: was fehlt (S: = \\\\fs01\\scans), wie wird verbunden (net use ohne /persistent), muss es S: sein (ja). Kein Skript in den Autostart. "
	s += "cmd: net use – „Neue Verbindungen werden nicht gespeichert“, keine Einträge. net use S: \\\\fs01\\scans /persistent:yes. "
	s += "Neu starten (shutdown /r /t 0), danach net use: OK S:. Ticket, Meister informieren."
	return s
