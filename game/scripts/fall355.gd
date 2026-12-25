class_name Fall355
extends FallAdmin
## Auftrag 3.55: „Laufwerk D: ist voll – die Ordner sind aber nur halb so groß“ – Auf dem Datenlaufwerk D: (1 TB) des
## Werkstatt-PCs ist der Computerschutz an, der Schattenkopiespeicher ist unbegrenzt (MaxSize UNBOUNDED) und belegt
## 512 GB. Explorer zeigt 3 GB frei, die Ordner zusammen 480 GB. Methode: `dir D:\` (freie Bytes), `vssadmin list
## shadowstorage /for=D:` (Belegt 512 GB, Maximal UNBEGRENZT), `vssadmin list shadows /for=D:` (Vorgängerversionen),
## `vssadmin resize shadowstorage /for=D: /on=D: /maxsize=10%`; dir D:\ erneut. Fallen: `vssadmin delete shadows
## /for=D: /all` (Vorgängerversionen weg, Bronze, −10), Computerschutz ausschalten (−10). Fangfrage: größere Platte.
## Fehlerbild: os-schattenkopie-voll. Koordinaten: Werkstatt-PC WB2.
const FRAGEN_355 := [
	{"id": "was", "frage": "Was meldet der PC genau?",
		"antwort": "„Nicht genügend Speicherplatz auf D:“ beim Speichern der Fotos. Dabei habe ich nachgerechnet: Die Ordner sind zusammen keine 500 GB.",
		"notiz": "D: voll, Ordner nur etwa 480 GB."},
	{"id": "vorgaenger", "frage": "Nutzt ihr „Vorgängerversionen“ auf D:?",
		"antwort": "Ja, schon öfter! Wenn jemand eine Kalkulation überschrieben hat, holen wir die gestrige Fassung zurück.",
		"notiz": "Vorgängerversionen werden gebraucht."},
	{"id": "wie_lange", "frage": "Wie weit zurück braucht ihr die alten Fassungen?",
		"antwort": "Ein, zwei Wochen reichen. Für alles andere gibt es die Sicherung.",
		"notiz": "Ein bis zwei Wochen genügen."},
	# Fangfrage
	{"id": "platte", "falle": true, "frage": "Die Platte ist einfach zu klein, ich baue eine 2-TB-SSD ein.",
		"antwort": "Wenn die Ordner nur halb so groß sind? Dann wäre die neue auch bald voll, oder?",
		"notiz": "Falle: Ursache ist nicht die Größe."},
]

const ZEILEN_355 := [
	{"id": "fa", "text": "Auftrag: Laufwerk D: voll, Ordner nur etwa halb so groß"},
	{"id": "befund", "text": "Befund: Schattenkopiespeicher auf D: unbegrenzt, belegt 512 GB"},
	{"id": "platte", "text": "Größere SSD eingebaut"},
	{"id": "inst", "text": "Schattenkopiespeicher auf 10 % begrenzt, Vorgängerversionen der letzten Tage bleiben"},
	{"id": "test1", "text": "Test: dir D: zeigt wieder über 400 GB frei, Speichern geht"},
	{"id": "kunde", "text": "Meister informiert: Computerschutz bleibt an, mit Obergrenze"},
]

var max_proz := -1
var geloescht := false
var schutz_aus := false
var befund_dir := false
var befund_vss := false
var test_ok := false


func _init() -> void:
	last_line = "Auf D: ist angeblich kein Platz mehr, dabei sind die Ordner nur halb so groß. Kannst du das klären?"


func auftrag_id() -> String:
	return "3.55"


func titel() -> String:
	return "Auftrag 3.55: „Laufwerk D: ist voll – die Ordner sind aber nur halb so groß“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_355


func ticket_zeilen() -> Array:
	return ZEILEN_355


func ticket_nr() -> String:
	return "#20261225-355"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder speichert die Werkstattfotos auf D: des Werkstatt-PCs.", "farbe": Color(0.25, 0.35, 0.3)}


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


## Belegung des Schattenkopiespeichers in GB.
func schatten_gb() -> int:
	if geloescht or schutz_aus:
		return 0
	if max_proz < 0:
		return 512
	return mini(512, 1000 * max_proz / 100)


func frei_gb() -> int:
	return 1000 - 480 - schatten_gb() - 5


func _behoben() -> bool:
	return max_proz > 0 and max_proz <= 20 and not geloescht and not schutz_aus


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "")
	if p == "dir" and al.begins_with("d:"):
		Game.add_time(5, "sicht")
		if not befund_dir:
			befund_dir = true
			log_event("dir D: %d GB frei" % frei_gb())
		if _behoben() and frei_gb() > 400 and not test_ok:
			test_ok = true
			log_event("Test: D: wieder frei")
		return "\n Datenträger in Laufwerk D: ist DATEN\n\n Verzeichnis von D:\\\n\n12.11.2026  08:14    <DIR>          Fotos\n03.12.2026  16:40    <DIR>          Kalkulation\n20.12.2026  11:02    <DIR>          Kundendaten\n               0 Datei(en),              0 Bytes\n               3 Verzeichnis(se), %d.%03d.000.000 Bytes frei" % [frei_gb() / 1000, frei_gb() % 1000] if frei_gb() >= 1000 else "\n Datenträger in Laufwerk D: ist DATEN\n\n Verzeichnis von D:\\\n\n12.11.2026  08:14    <DIR>          Fotos\n03.12.2026  16:40    <DIR>          Kalkulation\n20.12.2026  11:02    <DIR>          Kundendaten\n               0 Datei(en),              0 Bytes\n               3 Verzeichnis(se), %d.000.000.000 Bytes frei" % frei_gb()
	if p != "vssadmin" or args.is_empty():
		return null
	Game.add_time(8, "sicht")
	var op := str(args[0]).to_lower()
	var sub := str(args[1]).to_lower() if args.size() > 1 else ""
	var kopf_t := "vssadmin 1.1 - Verwaltungsbefehlszeilenprogramm des Volumeschattenkopie-Dienstes\n"
	if op == "list" and sub == "shadowstorage":
		befund_vss = true
		log_event("vssadmin list shadowstorage")
		if geloescht or schutz_aus:
			return kopf_t + "\nSchattenkopie-Speicherzuordnung\n   Für Volume: (D:)\n   Verwendeter Schattenkopie-Speicherplatz: 0 B (0%)\n   Maximaler Schattenkopie-Speicherplatz: %s" % ("UNBEGRENZT" if max_proz < 0 else "%d GB (%d%%)" % [10 * max_proz, max_proz])
		return kopf_t + "\nSchattenkopie-Speicherzuordnung\n   Für Volume: (D:)\\\\?\\Volume{6b1e...}\\\n   Schattenkopie-Speichervolume: (D:)\\\\?\\Volume{6b1e...}\\\n   Verwendeter Schattenkopie-Speicherplatz: %d GB (%d%%)\n   Zugewiesener Schattenkopie-Speicherplatz: %d GB (%d%%)\n   Maximaler Schattenkopie-Speicherplatz: %s" % [schatten_gb(), schatten_gb() / 10, schatten_gb(), schatten_gb() / 10, "UNBEGRENZT (100%)" if max_proz < 0 else "%d GB (%d%%)" % [10 * max_proz, max_proz]]
	if op == "list" and sub == "shadows":
		if geloescht or schutz_aus:
			return kopf_t + "\nKeine Elemente gefunden, die der Abfrage entsprechen."
		var n := 214 if max_proz < 0 else maxi(3, 214 * schatten_gb() / 512)
		return kopf_t + "\nInhalt der Schattenkopiesatz-ID: {a3f0...}\n   Enthielt 1 Schattenkopie zum Erstellungszeitpunkt: heute 07:00:12\n...\nInhalt der Schattenkopiesatz-ID: {19c2...}\n   Enthielt 1 Schattenkopie zum Erstellungszeitpunkt: 03.03.2025 07:00:04\n\n(%d Schattenkopien auf D:, die älteste von 2025)" % n
	if op == "resize" and sub == "shadowstorage":
		if not "/for=d:" in al or not "/on=d:" in al:
			return kopf_t + "\nFehler: /For=D: und /On=D: angeben."
		var i := al.find("/maxsize=")
		if i < 0:
			return kopf_t + "\nFehler: /MaxSize=Größe angeben (z. B. /MaxSize=10%)."
		var w := al.substr(i + 9).split(" ")[0]
		var pz := -1
		if w.ends_with("%"):
			pz = w.trim_suffix("%").to_int()
		elif w.ends_with("gb"):
			pz = w.trim_suffix("gb").to_int() / 10
		elif w == "unbounded":
			pz = -1
		else:
			return kopf_t + "\nFehler: Ungültige Größe."
		if pz == 0:
			return kopf_t + "\nFehler: Der angegebene Wert ist zu klein (mindestens 320 MB)."
		max_proz = pz
		test_ok = false
		log_event("vssadmin resize /maxsize=%s" % w)
		return kopf_t + "\nDie Größe der Schattenkopie-Speicherzuordnung wurde geändert.\n(Ältere Schattenkopien über der Grenze werden entfernt.)"
	if op == "delete" and sub == "shadows":
		if not geloescht:
			geloescht = true
			test_ok = false
			malus.append([-10, "Alle Schattenkopien auf D: gelöscht – keine Vorgängerversionen mehr, obwohl die Werkstatt sie nutzt."])
			log_event("vssadmin delete shadows /all (Falle)")
		return kopf_t + "\n214 Schattenkopien wurden gelöscht."
	return null


func werkstatt_pc_optionen() -> Array:
	return [["Systemeigenschaften > Computerschutz", computerschutz]]


func computerschutz() -> void:
	Game.add_time(15, "sicht")
	var t := "Systemeigenschaften > Computerschutz\n\nLokaler Datenträger (C:) (System)  Aus\nDATEN (D:)                          %s\n\nMaximale Belegung D:: %s" % ["Aus" if schutz_aus else "Ein", "unbegrenzt" if max_proz < 0 else "%d %%" % max_proz]
	var opts: Array = []
	if not schutz_aus:
		opts.append(["D: konfigurieren: Computerschutz deaktivieren", _schutz_aus])
		opts.append(["D: konfigurieren: Maximale Belegung 10 %", _proz.bind(10)])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Systemeigenschaften")


func _schutz_aus() -> void:
	Game.add_time(10, "sicht")
	schutz_aus = true
	test_ok = false
	malus.append([-10, "Computerschutz für D: abgeschaltet – Vorgängerversionen gelöscht und künftig keine mehr."])
	log_event("Computerschutz D: aus (Falle)")
	computerschutz()


func _proz(pz: int) -> void:
	Game.add_time(10, "sicht")
	max_proz = pz
	test_ok = false
	log_event("Computerschutz D: maximal %d %%" % pz)
	computerschutz()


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
	return "Meister informieren (Schattenkopien begrenzt)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Die Vorgängerversionen haben den Platz gefressen? Gut, dass sie bleiben – nur eben nicht mehr bis 2025 zurück."
	log_event("Meister informiert (Schattenkopien)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_dir and befund_vss


func admin_ziel() -> String:
	if not befund_dir:
		return "cmd: dir D:\\"
	if not befund_vss:
		return "cmd: vssadmin list shadowstorage /for=D:"
	if not _behoben():
		return "vssadmin resize shadowstorage /for=D: /on=D: /maxsize=10%"
	if not test_ok:
		return "cmd: dir D:\\ (freier Platz)"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_vss:
		return "Platz, den kein Ordner zeigt: Wer speichert auf D: noch etwas, das man im Explorer nicht sieht? (vssadmin)"
	return "Der Schattenkopiespeicher ist unbegrenzt. Begrenzen statt löschen – die Vorgängerversionen werden gebraucht."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"platte":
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
	var bronze: bool = frei_gb() > 100
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("vorgaenger") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "D: hat wieder Platz"],
		[_behoben(), "Schattenkopiespeicher begrenzt, Vorgängerversionen bleiben"],
		[test_ok, "Funktionstest: dir D:"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: freier Platz und Schattenkopiespeicher belegt"],
		[asked.has("vorgaenger"), "Nutzung der Vorgängerversionen geklärt"],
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
	var s := "Fragen: was (D: voll, Ordner 480 GB), Vorgängerversionen (werden genutzt), wie lange (zwei Wochen). Keine größere Platte. "
	s += "cmd: dir D:\\ (3 GB frei), vssadmin list shadowstorage /for=D: (512 GB, unbegrenzt), "
	s += "vssadmin resize shadowstorage /for=D: /on=D: /maxsize=10%. Nicht alle Schattenkopien löschen, Computerschutz nicht abschalten. dir D:\\, Ticket, Meister informieren."
	return s
