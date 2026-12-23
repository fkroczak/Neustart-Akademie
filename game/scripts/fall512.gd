class_name Fall512
extends FallAdmin
## Auftrag 5.12: „Nur dieser PC findet fs01 nicht“ – interner Auftrag: Der Werkstatt-PC auf Werkbank 2 erreicht den
## Server fs01 nicht, alle anderen PCs schon; Internet geht. Ursache: Beim Serverumzug im Herbst hat Kollege Martin
## fs01 zum Testen in die Hosts-Datei eingetragen – mit der Adresse des alten Servers 10.20.0.9, der inzwischen
## abgeschaltet ist. Methode wie unter Windows: ping fs01 (Zeitüberschreitung an 10.20.0.9), ping 10.20.0.10 geht,
## nslookup fs01 liefert 10.20.0.10 (nslookup fragt den DNS-Server direkt und liest die Hosts-Datei nicht),
## also Hosts-Datei prüfen (type …\etc\hosts), im Editor als Administrator die Zeilen entfernen, ping fs01.
## Falle: Server neu starten; Eintrag nur auf die neue Adresse ändern (wirkt, veraltet beim nächsten Umzug).
## Fehlerkatalog: net-hosts-datei. Koordinaten: Werkstatt-PC auf Werkbank 2 (Dose WB2-1).

const ALT := "10.20.0.9"
const NEU := "10.20.0.10"
const HOSTS_ALT := "# Hosts-Datei von Fenster OS\n#\n# Ordnet Hostnamen IP-Adressen zu. Einträge hier gehen dem DNS vor.\n# Jede Zeile: IP-Adresse, mindestens ein Leerzeichen, Hostname.\n# Kommentare beginnen mit #.\n#\n# localhost wird vom DNS selbst aufgelöst.\n#    127.0.0.1       localhost\n#    ::1             localhost\n\n# Serverumzug, Test neuer Freigaben – Martin\n10.20.0.9       fs01\n10.20.0.9       fs01.werkstatt.local\n"

const FRAGEN_512 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Am PC auf Werkbank 2 kommt man nicht auf fs01, die Laufwerke bleiben rot. Internet geht.",
		"notiz": "Nur fs01 nicht erreichbar, Internet geht: Leitung steht. Namensauflösung für fs01 prüfen."},
	{"id": "andere", "frage": "Geht es an den anderen PCs?",
		"antwort": "Ja, überall sonst ist fs01 da. Nur dieser eine PC zickt.",
		"notiz": "Server und Netz in Ordnung, Fehler an diesem Client."},
	{"id": "seit", "frage": "Hat an dem PC jemand etwas gemacht?",
		"antwort": "Martin hat damit im Herbst den Serverumzug vorbereitet. Seitdem stand der PC in der Ecke.",
		"notiz": "Serverumzug im Herbst, Testarbeiten an diesem PC: Testeinträge (Hosts-Datei) möglich."},
	# Fangfrage
	{"id": "neustart", "falle": true, "frage": "Ich starte den Server fs01 kurz neu, dann geht es bestimmt – okay?",
		"antwort": "Mitten am Tag? Dann fliegen alle anderen raus, und bei denen geht es doch!",
		"notiz": "Falle: Bei allen anderen PCs geht fs01. Ein Neustart des Servers trifft alle und ändert am Client nichts."},
]

const ZEILEN_512 := [
	{"id": "fa", "text": "Meldung: Werkstatt-PC Werkbank 2 erreicht fs01 nicht, andere PCs schon"},
	{"id": "befund", "text": "Befund: ping fs01 geht an 10.20.0.9 (Zeitüberschreitung), nslookup fs01 liefert 10.20.0.10 – Eintrag in der Hosts-Datei"},
	{"id": "server", "text": "Server fs01 neu gestartet"},
	{"id": "inst", "text": "Testeinträge für fs01 aus der Hosts-Datei entfernt (Editor als Administrator)"},
	{"id": "test1", "text": "Test: ping fs01 antwortet von 10.20.0.10"},
	{"id": "kunde", "text": "Werkstattleitung informiert: Testeinträge nach Umzügen wieder entfernen"},
]

var ping_alt := false        ## ping fs01 ging an die alte Adresse
var ip_ok := false           ## ping auf 10.20.0.10 erfolgreich
var ns_richtig := false      ## nslookup fs01 liefert die neue Adresse, während ping die alte nimmt
var hosts_gelesen := false
var test_ok := false
var admin_editor := false    ## Editor mit Administratorrechten geöffnet
var _editor_offen: FensterOSFenster = null


func _init() -> void:
	last_line = "Moin! Der PC auf Werkbank 2 findet unseren fs01 nicht. Bei allen anderen geht's. Schaust du mal?"


func auftrag_id() -> String:
	return "5.12"


func titel() -> String:
	return "Auftrag 5.12: „Nur dieser PC findet fs01 nicht“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_512


func ticket_zeilen() -> Array:
	return ZEILEN_512


func ticket_nr() -> String:
	return "#20261223-512"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der PC auf Werkbank 2 erreicht den Server fs01 nicht.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	pc.hosts_datei = HOSTS_ALT
	return pc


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


func _fs01() -> String:
	return FensterCmd.hosts_ip(Game.pc, "fs01")


# ---------------------------------------------------------------- Fenster OS

func ping_ergebnis(art: String, erreichbar: bool) -> void:
	if art == "alt" and not ping_alt:
		ping_alt = true
		log_event("ping fs01: Zeitüberschreitung an %s" % ALT)
	elif art == "server" and erreichbar and _fs01() == ALT and not ip_ok:
		ip_ok = true
		log_event("ping %s: Antwort – der Server läuft" % NEU)


func ping_name(ziel: String, _aufgeloest: bool, _art: String) -> void:
	if ziel.begins_with("fs01") and _fs01() != ALT and FensterCmd.hosts_ip(Game.pc, ziel) in ["", NEU]:
		test_ok = true


func nslookup_ausgefuehrt(name: String, t: String) -> void:
	if name.to_lower().begins_with("fs01") and NEU in t and _fs01() == ALT and not ns_richtig:
		ns_richtig = true
		log_event("nslookup fs01: %s – der DNS-Server kennt die neue Adresse" % NEU)


func cmd_eigen(prog: String, args: Array) -> Variant:
	var a := " ".join(args).to_lower()
	if prog in ["type", "more"] and "hosts" in a:
		_hosts_gelesen()
		return FensterCmd.hosts_text(Game.pc)
	if prog in ["notepad", "notepad.exe"] and "hosts" in a:
		editor(Game.hud.bildschirm.os, false)
		return ""
	return null


func _hosts_gelesen() -> void:
	if not hosts_gelesen:
		hosts_gelesen = true
		log_event("Hosts-Datei gelesen: fs01 -> %s" % _fs01() if _fs01() != "" else "Hosts-Datei gelesen")


## Editor mit der Hosts-Datei; Speichern nur mit Administratorrechten.
func editor(os, admin: bool) -> FensterOSFenster:
	if _editor_offen != null and is_instance_valid(_editor_offen):
		_editor_offen.schliessen()
	_hosts_gelesen()
	if admin:
		admin_editor = true
	var f := FensterAD._dialog(os, "hosts – Editor%s" % (" (Administrator)" if admin else ""), 720.0)
	f.id = "editor_hosts"
	_editor_offen = f
	var te := TextEdit.new()
	te.text = FensterCmd.hosts_text(Game.pc)
	te.custom_minimum_size = Vector2(680, 300)
	te.add_theme_color_override("font_color", FensterAD.TEXT)
	te.add_theme_color_override("caret_color", FensterAD.TEXT)
	te.add_theme_stylebox_override("normal", FensterOSFenster.stil(Color(1, 1, 1), 2))
	f.inhalt.add_child(te)
	var meldung := FensterKonsolen._label("", 12, Color(0.7, 0.1, 0.1), 680)
	var sp := FensterOSFenster.knopf("Speichern")
	var adm := FensterOSFenster.knopf("Als Administrator öffnen")
	adm.visible = false
	sp.pressed.connect(func():
		if not admin:
			meldung.text = "Zugriff verweigert: %s\nDie Datei ist schreibgeschützt für Standardbenutzer. Editor als Administrator ausführen." % FensterCmd.HOSTS_PFAD
			adm.visible = true
			log_event("hosts speichern: Zugriff verweigert (ohne Administratorrechte)")
			return
		Game.pc.hosts_datei = te.text
		add_time(20)
		test_ok = false
		meldung.add_theme_color_override("font_color", FensterAD.TEXT)
		meldung.text = "Gespeichert."
		log_event("Hosts-Datei gespeichert: fs01 -> %s" % (_fs01() if _fs01() != "" else "(kein Eintrag, DNS)")))
	adm.pressed.connect(func():
		add_time(10)
		log_event("Benutzerkontensteuerung: Editor als Administrator bestätigt")
		editor(os, true))
	var zu := FensterOSFenster.knopf("Schließen")
	zu.pressed.connect(f.schliessen)
	f.inhalt.add_child(FensterKonsolen._knopfleiste([sp, adm, zu]))
	f.inhalt.add_child(meldung)
	f.set_meta("felder", {"text": te, "speichern": sp, "admin": adm, "meldung": meldung})
	add_time(10)
	FensterAD._zeigen(os, f)
	return f


# ---------------------------------------------------------------- Bewertung

func _behoben() -> bool:
	return _fs01() in ["", NEU]


func _sauber() -> bool:
	return _fs01() == "" and FensterCmd.hosts_ip(Game.pc, "fs01.werkstatt.local") == ""


func _ursache_bekannt() -> bool:
	return hosts_gelesen


func informieren_text() -> String:
	return "Meister Schröder informieren (Testeinträge in der Hosts-Datei)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Die Hosts-Datei, die alte Falle! Ich sag Martin, er soll Testeinträge künftig wieder rausnehmen. Danke!"
	log_event("Werkstattleitung informiert (Hosts-Datei nach dem Umzug)")
	talk_customer()


func admin_ziel() -> String:
	if not hosts_gelesen:
		return "Am PC: ping fs01, ping 10.20.0.10 und nslookup fs01 vergleichen."
	if not _behoben():
		return "Hosts-Datei: notepad C:\\Windows\\System32\\drivers\\etc\\hosts – Testeinträge entfernen (als Administrator)."
	if not test_ok:
		return "Testen: ping fs01."
	return "Dokumentieren [N], Meister Schröder Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not hosts_gelesen:
		return "nslookup fragt den DNS-Server direkt. Liefert er die richtige Adresse, ping aber eine andere, steht der Name in der Hosts-Datei (type C:\\Windows\\System32\\drivers\\etc\\hosts)."
	if not _sauber():
		return "Die Zeilen mit fs01 löschen statt die Adresse zu ändern – sonst veraltet der Eintrag beim nächsten Umzug wieder. Speichern geht nur mit Administratorrechten."
	return "ping fs01 muss jetzt von 10.20.0.10 antworten."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return hosts_gelesen and (ping_alt or ns_richtig)
		"server":
			return false
		"inst":
			return _sauber()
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
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _sauber() and test_ok and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and ping_alt and ns_richtig and hosts_gelesen and doc.get("befund", false) and asked.has("andere") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "fs01 wird wieder richtig aufgelöst"],
		[_sauber(), "Testeinträge entfernt (Auflösung wieder über DNS)"],
		[test_ok, "Test: ping fs01 antwortet"],
		[doc_core, "Ticket: Meldung und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[ping_alt and ns_richtig, "Sonderleistung: ping und nslookup verglichen (Hosts-Datei statt DNS)"],
		[hosts_gelesen and doc.get("befund", false), "Befund belegt"],
		[informed, "Werkstattleitung informiert"],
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
	var s := "Fragen: was geht nicht (nur fs01), andere PCs ok, Martin hat den PC für den Serverumzug benutzt. Den Server nicht neu starten. "
	s += "Am PC: ping fs01 geht an 10.20.0.9 und läuft in die Zeitüberschreitung, ping 10.20.0.10 antwortet, nslookup fs01 liefert 10.20.0.10. "
	s += "nslookup liest die Hosts-Datei nicht – also type C:\\Windows\\System32\\drivers\\etc\\hosts: Testeinträge fs01 -> 10.20.0.9. "
	s += "notepad …\\etc\\hosts, Speichern verweigert: als Administrator öffnen, beide fs01-Zeilen löschen, speichern. ping fs01: Antwort von 10.20.0.10. Ticket, Rückmeldung."
	return s
