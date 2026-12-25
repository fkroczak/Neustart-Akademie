class_name Fall358
extends FallAdmin
## Auftrag 3.58: „Als Administrator sind die Netzlaufwerke weg“ – Am Werkstatt-PC ist S: (\\fs01\scans) verbunden.
## Die Eingabeaufforderung „als Administrator“ läuft mit dem anderen Token der Benutzerkontensteuerung und sieht die
## Laufwerke nicht („Das System kann den angegebenen Pfad nicht finden“). Das Skript für den Scan-Export muss erhöht
## laufen. Methode: `dir S:` normal (geht) und erhöht (nicht), `net use` in beiden Fenstern, Richtlinie
## `reg add HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System /v EnableLinkedConnections /t REG_DWORD /d 1`,
## Neustart, erneut erhöht prüfen. Notlösung: im erhöhten Fenster `net use S: …` (Bronze, nach jedem Start weg).
## Falle: Benutzerkontensteuerung abschalten (`EnableLUA 0`, −15, Bronze). Fehlerbild: os-linked-connections.
const FRAGEN_358 := [
	{"id": "was", "frage": "Wo fehlen die Laufwerke genau?",
		"antwort": "Im Explorer ist S: da. Aber wenn ich die Eingabeaufforderung als Administrator öffne, gibt es kein S:.",
		"notiz": "S: fehlt nur im erhöhten Fenster."},
	{"id": "warum", "frage": "Wozu brauchst du das erhöhte Fenster?",
		"antwort": "Das Exportskript für die Scans muss als Administrator laufen, sonst darf es nicht in Programme schreiben.",
		"notiz": "Skript braucht Adminrechte und S:."},
	{"id": "immer", "frage": "Ist das jeden Tag so?",
		"antwort": "Jeden Morgen. Jonas verbindet es dann im schwarzen Fenster neu, aber am nächsten Tag ist es wieder weg.",
		"notiz": "Neu verbinden hält nur bis zum Neustart."},
	# Fangfrage
	{"id": "uac", "falle": true, "frage": "Ich schalte die Benutzerkontensteuerung einfach ab.",
		"antwort": "Dann läuft doch alles mit Adminrechten? Auch der Mailanhang von gestern?",
		"notiz": "Falle: Schutz weg."},
]

const ZEILEN_358 := [
	{"id": "fa", "text": "Auftrag: Netzlaufwerke fehlen in der erhöhten Eingabeaufforderung"},
	{"id": "befund", "text": "Befund: getrennte Anmeldetoken (UAC), S: nur im normalen Token verbunden"},
	{"id": "uac", "text": "Benutzerkontensteuerung deaktiviert"},
	{"id": "inst", "text": "EnableLinkedConnections = 1 gesetzt, Neustart"},
	{"id": "test1", "text": "Test: S: erhöht und normal nach Neustart vorhanden, Export läuft"},
	{"id": "kunde", "text": "Meister informiert: neu verbinden ist nicht mehr nötig"},
]

var linked := false
var linked_wirksam := false
var uac_aus := false
var uac_wirksam := false
var hand_erhoeht := false
var befund_normal := false
var befund_erhoeht := false
var test_ok := false


func _init() -> void:
	last_line = "Als Administrator findet die Eingabeaufforderung unser Laufwerk S: nicht. Jeden Morgen dasselbe. Kannst du das dauerhaft lösen?"


func auftrag_id() -> String:
	return "3.58"


func titel() -> String:
	return "Auftrag 3.58: „Als Administrator sind die Netzlaufwerke weg“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_358


func ticket_zeilen() -> Array:
	return ZEILEN_358


func ticket_nr() -> String:
	return "#20261225-358"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder lässt am Werkstatt-PC ein Exportskript als Administrator laufen.", "farbe": Color(0.25, 0.35, 0.3)}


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


const SCHLUESSEL := "hklm\\software\\microsoft\\windows\\currentversion\\policies\\system"


## Sieht ein Fenster (erhöht oder nicht) das Laufwerk S:?
func sieht_s(erhoeht: bool) -> bool:
	if not erhoeht or uac_wirksam:
		return true
	return linked_wirksam or hand_erhoeht


var _naechstes_erhoeht := false


func _erhoeht() -> bool:
	var f = FensterCmd.fenster_aktuell
	return f != null and f.has_meta("erhoeht") and f.get_meta("erhoeht")


func cmd_geoeffnet(f) -> void:
	f.set_meta("erhoeht", _naechstes_erhoeht)
	if _naechstes_erhoeht and f.titel_label:
		f.titel_label.text = "Administrator: Eingabeaufforderung"
	_naechstes_erhoeht = false


func on_os_started() -> void:
	super()
	linked_wirksam = linked
	uac_wirksam = uac_aus
	hand_erhoeht = false
	test_ok = false


## Zweites cmd-Fenster öffnen (starten() holt sonst das vorhandene nach vorn).
func _neues_fenster() -> void:
	var os = Game.hud.bildschirm.os
	var f: FensterOSFenster = FensterCmd.oeffnen(os)
	f.id = "cmd"
	os._fenster_ebene.add_child(f)
	f.reset_size()
	f.position = ((Vector2(FensterOS.BREITE, FensterOS.HOEHE - FensterOS.LEISTE) - f.size) / 2).round() + Vector2(30, 30)
	if f.has_meta("fokus"):
		var feld: LineEdit = f.get_meta("fokus")
		feld.grab_focus()


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "")
	var erh := _erhoeht()
	if p == "dir" and al.begins_with("s:"):
		Game.add_time(5, "sicht")
		if not sieht_s(erh):
			if erh and not befund_erhoeht:
				befund_erhoeht = true
				log_event("dir S: erhöht: Pfad nicht gefunden")
			return "Das System kann den angegebenen Pfad nicht finden."
		if not erh and not befund_normal:
			befund_normal = true
			log_event("dir S: normal: vorhanden")
		return " Verzeichnis von S:\\\n\n%s  07:58    <DIR>          Eingang\n%s  08:12           412.330 Lieferschein_0815.pdf\n               1 Datei(en),        412.330 Bytes" % [_tag_de(), _tag_de()]
	if p == "net" and args.size() >= 1 and str(args[0]).to_lower() == "use":
		Game.add_time(5, "netz")
		if args.size() >= 3 and str(args[1]).to_lower() == "s:":
			if not erh:
				return "Systemfehler 85 aufgetreten.\n\nDer lokale Gerätename wird bereits verwendet."
			if sieht_s(true):
				return "Systemfehler 85 aufgetreten.\n\nDer lokale Gerätename wird bereits verwendet."
			hand_erhoeht = true
			log_event("net use S: im erhöhten Fenster (Notlösung)")
			return "Der Befehl wurde erfolgreich ausgeführt."
		var t := "Neue Verbindungen werden gespeichert.\n\nStatus       Lokal     Remote                    Netzwerk\n-------------------------------------------------------------------------------\n"
		if sieht_s(erh):
			t += "OK           S:        \\\\fs01\\scans              Microsoft Windows Network\n"
		else:
			t += "Es sind keine Einträge in der Liste vorhanden.\n"
		return t + "Der Befehl wurde erfolgreich ausgeführt."
	if p == "powershell" and "start-process" in al and "cmd" in al:
		if not "-verb runas" in al:
			Game.add_time(3, "sicht")
			_naechstes_erhoeht = false
			_neues_fenster()
			return ""
		Game.add_time(5, "sicht")
		log_event("Eingabeaufforderung als Administrator (UAC bestätigt)")
		_naechstes_erhoeht = true
		_neues_fenster()
		return "(Benutzerkontensteuerung: Ja)"
	if p == "whoami" and "/groups" in al:
		Game.add_time(5, "sicht")
		return "VORDEFINIERT\\Administratoren   Alias   S-1-5-32-544   %s\nVerbindliche Beschriftung\\%s Verpflichtungsstufe" % ["Aktivierte Gruppe" if erh else "Nur zum Verweigern verwendete Gruppe", "Hohe" if erh else "Mittlere"]
	if p == "reg" and args.size() >= 2 and SCHLUESSEL in str(args[1]).to_lower().replace("hkey_local_machine", "hklm"):
		var op := str(args[0]).to_lower()
		if op == "query":
			Game.add_time(5, "sicht")
			var t2 := "\nHKEY_LOCAL_MACHINE\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Policies\\System\n    ConsentPromptBehaviorAdmin    REG_DWORD    0x5\n    EnableLUA    REG_DWORD    %s\n" % ["0x0" if uac_aus else "0x1"]
			if linked:
				t2 += "    EnableLinkedConnections    REG_DWORD    0x1\n"
			return t2
		if op == "add":
			if not erh:
				return "FEHLER: Zugriff verweigert."
			if "/v enablelinkedconnections" in al and "/d 1" in al:
				if not "reg_dword" in al:
					return "FEHLER: Ungültiger Wert. (/t REG_DWORD angeben)"
				linked = true
				log_event("EnableLinkedConnections = 1")
				return "Der Vorgang wurde erfolgreich beendet."
			if "/v enablelua" in al and "/d 0" in al:
				if not uac_aus:
					uac_aus = true
					malus.append([-15, "Benutzerkontensteuerung abgeschaltet – jedes Programm läuft jetzt mit vollen Adminrechten."])
					log_event("EnableLUA = 0 (Falle)")
				return "Der Vorgang wurde erfolgreich beendet."
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Exportskript als Administrator laufen lassen", export_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func export_test() -> void:
	Game.add_time(60, "sicht")
	if not sieht_s(true):
		last_line = "Export abgebrochen: Pfad S:\\Eingang nicht gefunden."
	elif uac_wirksam:
		last_line = "Export läuft. Komisch – es kam gar keine Abfrage mehr, ob ich das wirklich will."
	elif hand_erhoeht and not linked_wirksam:
		last_line = "Export läuft. Aber das hat Jonas sonst auch so hinbekommen – morgen ist S: wieder weg, oder?"
	else:
		last_line = "Export läuft, 23 Scans übertragen. Und S: war im Adminfenster einfach da."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Export als Administrator erfolgreich")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (S: auch im Adminfenster, ohne neu verbinden)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Prima. Dann muss Jonas morgens nicht mehr basteln."
	log_event("Meister informiert (EnableLinkedConnections)")
	talk_customer()


func _behoben() -> bool:
	return linked_wirksam and not uac_aus


func _ursache_bekannt() -> bool:
	return befund_normal and befund_erhoeht


func admin_ziel() -> String:
	if not befund_normal:
		return "cmd (normal): dir S:"
	if not befund_erhoeht:
		return "Erhöhtes Fenster: powershell Start-Process cmd -Verb RunAs, dort dir S:"
	if not linked:
		return "Erhöht: reg add …\\Policies\\System /v EnableLinkedConnections /t REG_DWORD /d 1"
	if not linked_wirksam:
		return "Neu starten"
	if not test_ok:
		return "Gespräch: Exportskript als Administrator"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_erhoeht:
		return "Vergleiche dir S: im normalen und im Adminfenster. Die Benutzerkontensteuerung gibt dem Adminfenster ein eigenes Token."
	return "EnableLinkedConnections = 1 teilt die Laufwerke zwischen beiden Token. Wirkt nach einem Neustart. Benutzerkontensteuerung bleibt an."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"uac":
			return uac_aus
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
	var bronze: bool = sieht_s(true)
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("immer") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Skript sieht S: als Administrator"],
		[_behoben(), "Laufwerke geteilt, Benutzerkontensteuerung an"],
		[test_ok, "Funktionstest: Export nach Neustart"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: normal und erhöht verglichen"],
		[asked.has("immer"), "Notlösung des Azubis erfragt"],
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


func _tag_de() -> String:
	var d := Time.get_date_dict_from_system()
	return "%02d.%02d.%04d" % [d["day"], d["month"], d["year"]]


func _tag_en() -> String:
	var d := Time.get_date_dict_from_system()
	return "%s %2d" % [["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"][int(d["month"]) - 1], d["day"]]


func _idealer_weg() -> String:
	var s := "Fragen: wo fehlt S: (nur erhöht), wozu (Exportskript), immer (jeden Morgen neu verbunden). UAC nicht abschalten. "
	s += "cmd: dir S: (geht), cmd als Administrator: dir S: (Pfad nicht gefunden), net use (leer), "
	s += "reg add HKLM\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Policies\\System /v EnableLinkedConnections /t REG_DWORD /d 1, Neustart, "
	s += "erneut erhöht prüfen, Export testen, Ticket, Meister informieren."
	return s
