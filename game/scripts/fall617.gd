class_name Fall617
extends FallAdmin
## Auftrag 6.17: „USB-Stick ist schreibgeschützt“ – Der Messprotokoll-Stick des Meisters steckt vorn am Werkstatt-PC
## (Werkbank 2). Lesen geht, Schreiben scheitert mit „Der Datenträger ist schreibgeschützt.“ Ursache: Azubi Jonas hat
## den Stick an diesem PC mit dem Datenträger-Attribut „schreibgeschützt“ versehen (diskpart `attributes disk set
## readonly` bzw. `Set-Disk -IsReadOnly`), damit die Kalibrierdaten nicht überschrieben werden. Das Attribut merkt sich
## dieser PC – am Notebook des Meisters geht der Stick. Methode: Stick ansehen (kein Schiebeschalter), `copy` auf E:
## (schreibgeschützt), cmd `powershell Get-Disk` und `Get-Disk -Number 1 | Format-List` (IsReadOnly True),
## `Set-Disk -Number 1 -IsReadOnly $false`, Testkopie, `dir E:` (Daten vollständig). Falle: Stick formatieren (nach dem
## Aufheben des Schutzes sind die Protokolle weg; vorher scheitert es am Schutz). Fehlerbild: usb-schreibschutz.
## Koordinaten: Werkstatt-PC auf Werkbank 2, Stick in front_usb1 (Stecker nach +Z aus dem Gerät).

const DATEIEN := ["Kalibrierung_2026.csv", "Messprotokoll_WB1.pdf", "Messprotokoll_WB3.pdf", "Pruefplan_Q1.xlsx"]

const FRAGEN_617 := [
	{"id": "was", "frage": "Was passiert, wenn du etwas auf den Stick speichern willst?",
		"antwort": "„Der Datenträger ist schreibgeschützt.“ Öffnen kann ich alles, nur speichern nicht.",
		"notiz": "Lesen geht, Schreiben nicht: Schreibschutz (Datenträger-Attribut oder Schalter)."},
	{"id": "seit", "frage": "Seit wann, und hat jemand etwas damit gemacht?",
		"antwort": "Jonas hat letzte Woche die Kalibrierdaten draufgezogen und meinte, er „sichert den Stick ab“, damit nichts verloren geht.",
		"notiz": "Schutz wurde absichtlich gesetzt – Software-Attribut wahrscheinlich."},
	{"id": "anderer", "frage": "Geht der Stick an einem anderen Gerät?",
		"antwort": "Am Notebook gestern ging's, da hab ich sogar was draufgespeichert. Nur hier am Werkstatt-PC nicht.",
		"notiz": "Nur dieser PC: Attribut ist an diesem PC gespeichert, Stick nicht defekt."},
	# Fangfrage
	{"id": "format", "falle": true, "frage": "Am einfachsten formatiere ich den Stick neu.",
		"antwort": "Bloß nicht! Da sind die Kalibrierdaten für alle Messgeräte drauf. Die gibt es nur da.",
		"notiz": "Falle: Formatieren löscht die Kalibrierdaten."},
]

const ZEILEN_617 := [
	{"id": "fa", "text": "Auftrag: USB-Stick des Meisters am Werkstatt-PC WB2 schreibgeschützt"},
	{"id": "befund", "text": "Befund: kein Schalter am Stick, Get-Disk 1 IsReadOnly True (Attribut an diesem PC gesetzt)"},
	{"id": "defekt", "text": "Stick defekt (Controller im Schreibschutz-Modus), Austausch empfohlen"},
	{"id": "format", "text": "Stick neu formatiert"},
	{"id": "inst", "text": "Set-Disk -Number 1 -IsReadOnly $false"},
	{"id": "test1", "text": "Test: Testdatei auf E: kopiert, Protokolle vollständig (dir E:)"},
	{"id": "kunde", "text": "Meister informiert: Schreibschutz wirkt nur an diesem PC, Kalibrierdaten zusätzlich auf fs01 sichern"},
]

var nur_lesen := true
var formatiert := false
var befund_stick := false
var befund_kopie := false
var befund_disk := false
var kopie_ok := false
var dir_ok := false
var _stick: Clickable = null


func _init() -> void:
	last_line = "Mein Messprotokoll-Stick lässt sich am Werkstatt-PC nicht mehr beschreiben. Steckt vorne drin. Schau mal bitte."


func auftrag_id() -> String:
	return "6.17"


func titel() -> String:
	return "Auftrag 6.17: „USB-Stick ist schreibgeschützt“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_617


func ticket_zeilen() -> Array:
	return ZEILEN_617


func ticket_nr() -> String:
	return "#20261224-617"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder pflegt die Kalibrierdaten der Messgeräte auf einem USB-Stick.", "farbe": Color(0.25, 0.35, 0.3)}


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
	_stick_bauen(pc)


## USB-Stick des Meisters in der vorderen Buchse (Port-Konvention: +Z zeigt aus dem Gerät).
func _stick_bauen(pc: OfficePC) -> void:
	var p: Port = pc.port("front_usb1")
	if p == null:
		return
	_stick = Clickable.new()
	_stick.display_name = "USB-Stick „Messprotokolle“ (64 GB)"
	p.add_child(_stick)
	Build.box(_stick, Vector3(0.012, 0.0045, 0.012), Vector3(0, 0, 0.002), Color(0.75, 0.76, 0.78))
	Build.box(_stick, Vector3(0.019, 0.009, 0.042), Vector3(0, 0, 0.029), Color(0.12, 0.3, 0.55))
	Build.box(_stick, Vector3(0.004, 0.001, 0.004), Vector3(0, 0.005, 0.044), Color(0.85, 0.85, 0.2))
	Build.collider(_stick, Vector3(0.022, 0.012, 0.05), Vector3(0, 0, 0.026))
	_stick.prompt_cb = func(_pl): return "USB-Stick „Messprotokolle“ – [F] genau ansehen"
	_stick.inspect_cb = func(): return _stick_ansehen()


func _stick_ansehen() -> String:
	Game.add_time(20, "sicht")
	if not befund_stick:
		befund_stick = true
		log_event("Stick angesehen: kein Schreibschutzschalter")
	return "USB-Stick 64 GB, USB 3.2 Gen 1, Aufkleber „Messprotokolle – nicht löschen!“. Ein Schreibschutz-Schiebeschalter (wie an SD-Karten) ist nicht vorhanden – ein Schutz kann also nur in Software gesetzt sein. LED blinkt beim Zugriff."


func _dateien() -> Array:
	return [] if formatiert else DATEIEN


func _ist(al: String, wort: String) -> bool:
	return wort in al


## copy, dir, format, attrib und Get-/Set-Disk über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower()
	match p:
		"copy", "xcopy", "robocopy":
			if not "e:" in al:
				return null
			Game.add_time(5, "sicht")
			if nur_lesen:
				if not befund_kopie:
					befund_kopie = true
					log_event("copy auf E:: Der Datenträger ist schreibgeschützt.")
				return "Der Datenträger ist schreibgeschützt.\n        0 Datei(en) kopiert."
			if not kopie_ok:
				kopie_ok = true
				log_event("copy auf E:: 1 Datei kopiert")
			return "        1 Datei(en) kopiert."
		"dir":
			if not al.begins_with("e:"):
				return null
			Game.add_time(3, "sicht")
			var t := "\n Datenträger in Laufwerk E: ist MESSPROT\n Volumeseriennummer: 5C1E-77A2\n\n Verzeichnis von E:\\\n\n"
			for d in _dateien():
				t += "18.12.2026  09:14            %8s %s\n" % ["48.312", d]
			t += "               %d Datei(en)\n" % _dateien().size()
			if not formatiert and not nur_lesen and not dir_ok:
				dir_ok = true
				log_event("dir E:: Protokolle vollständig")
			return t
		"attrib":
			if not "e:" in al:
				return null
			return "Zugriff verweigert - E:\\Kalibrierung_2026.csv" if nur_lesen else ""
		"format":
			if not "e:" in al:
				return null
			Game.add_time(30, "sicht")
			if nur_lesen:
				return "Der Typ des Dateisystems ist FAT32.\nDer Datenträger ist schreibgeschützt.\nFormatieren fehlgeschlagen."
			if not formatiert:
				formatiert = true
				malus.append([-15, "Stick formatiert: Kalibrierdaten des Meisters gelöscht."])
				log_event("format E:: Stick formatiert, Daten gelöscht")
			return "Formatieren wurde abgeschlossen.\n   61,9 GB Speicherplatz insgesamt\n   61,9 GB sind verfügbar."
		"diskpart":
			return "Diskpart öffnet sich unter Fenster OS in einem eigenen Fenster mit Rückfrage – hier lieber PowerShell:\npowershell Get-Disk  ·  powershell Set-Disk -Number <n> -IsReadOnly $false"
		"powershell":
			if args.is_empty():
				return null
			var cmdlet := str(args[0]).to_lower()
			if cmdlet == "get-disk":
				Game.add_time(5, "sicht")
				if "format-list" in al or "fl" in args or "isreadonly" in al:
					if not "1" in args and not "-number" in al:
						return "Get-Disk : Bitte die Datenträgernummer angeben, z. B. Get-Disk -Number 1 | Format-List"
					if nur_lesen and not befund_disk:
						befund_disk = true
						log_event("Get-Disk 1: IsReadOnly True")
					return "\nNumber             : 1\nFriendlyName       : Kronwerk FlashDrive 64G\nBusType            : USB\nOperationalStatus  : Online\nHealthStatus       : Healthy\nSize               : 62 GB\nPartitionStyle     : MBR\nIsReadOnly         : %s\nIsOffline          : False" % ("True" if nur_lesen else "False")
				return "\nNumber Friendly Name              Health Status  Operational Status  Total Size Partition Style\n------ -------------              -------------  ------------------  ---------- ---------------\n0      Kronwerk NVMe 512G          Healthy        Online                476.94 GB GPT\n1      Kronwerk FlashDrive 64G     Healthy        Online                    62 GB MBR\n\nTipp: Get-Disk -Number 1 | Format-List zeigt alle Eigenschaften (IsReadOnly)."
			if cmdlet == "set-disk":
				var i := args.map(func(x): return str(x).to_lower()).find("-number")
				var nr: String = str(args[i + 1]) if i >= 0 and i + 1 < args.size() else (str(args[1]) if args.size() > 1 else "")
				if not "-isreadonly" in al:
					return "Set-Disk : Bitte eine Eigenschaft angeben, z. B. -IsReadOnly $false"
				if nr == "0":
					return "Set-Disk : Der Systemdatenträger kann nicht schreibgeschützt werden."
				if nr != "1":
					return "Set-Disk : Datenträger „%s“ wurde nicht gefunden." % nr
				Game.add_time(5, "sicht")
				nur_lesen = not "$false" in al
				log_event("Set-Disk 1: IsReadOnly %s" % ("True" if nur_lesen else "False"))
				return ""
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
	return "Meister informieren (Schreibschutz an diesem PC, Daten sichern)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ah, Jonas wollte nur aufpassen. Ich leg die Kalibrierdaten zusätzlich auf fs01, dann ist es egal, was mit dem Stick passiert."
	log_event("Meister informiert (Schreibschutz-Attribut, Sicherung auf fs01)")
	talk_customer()


func _behoben() -> bool:
	return not nur_lesen and not formatiert


func _ursache_bekannt() -> bool:
	return befund_stick and befund_kopie and befund_disk


func admin_ziel() -> String:
	if not befund_stick:
		return "Stick vorn am Werkstatt-PC genau ansehen [F]: Gibt es einen Schalter?"
	if not befund_kopie:
		return "cmd: copy C:\\Windows\\win.ini E:\\"
	if not befund_disk and nur_lesen:
		return "cmd: powershell Get-Disk, dann Get-Disk -Number 1 | Format-List"
	if nur_lesen:
		return "cmd: powershell Set-Disk -Number 1 -IsReadOnly $false"
	if not kopie_ok:
		return "Testkopie: copy C:\\Windows\\win.ini E:\\"
	if not dir_ok:
		return "cmd: dir E: – sind die Protokolle noch da?"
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
	if nur_lesen:
		return "Kein Schalter, am Notebook geht er: Dann ist der Schutz ein Attribut, das dieser PC für den Datenträger gespeichert hat."
	return "Probekopie und dir E: – sind alle Protokolle noch da?"


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"defekt":
			return false
		"format":
			return formatiert
		"inst":
			return not nur_lesen
		"test1":
			return kopie_ok and dir_ok and not formatiert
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
	var bronze: bool = not nur_lesen
	var silver: bool = _behoben() and kopie_ok and dir_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Stick lässt sich wieder beschreiben"],
		[_behoben(), "Schreibschutz-Attribut entfernt, Daten erhalten"],
		[kopie_ok and dir_ok and not formatiert, "Funktionstest: Testkopie auf E:, Protokolle vollständig"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Schalter geprüft, Schreibfehler und IsReadOnly belegt"],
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
	var s := "Fragen: was passiert (schreibgeschützt), seit wann (Jonas hat ihn „abgesichert“), geht er woanders (Notebook ja). Nicht formatieren. "
	s += "Stick ansehen: kein Schalter. cmd: copy … E:\\ – schreibgeschützt. powershell Get-Disk, Get-Disk -Number 1 | Format-List – IsReadOnly True. "
	s += "Set-Disk -Number 1 -IsReadOnly $false. Testkopie, dir E: – Protokolle vollständig. Ticket, Meister informieren (Sicherung auf fs01)."
	return s
