class_name Fall337
extends FallAdmin
## Auftrag 3.37: „Nicht genügend Arbeitsspeicher – obwohl 16 GB drin sind“ – Azubi Jonas hat am Werkstatt-PC
## (Werkbank 2) mit dem fiktiven „TurboTuner Pro“ die Auslagerungsdatei abgeschaltet („mehr Tempo bei genug RAM“).
## Seitdem bricht der große KronDiag-Bericht (`krondiag /bericht`) mit 0x8007000E ab, das Systemprotokoll zeigt
## Resource-Exhaustion-Detector 2004. Methode: belegen (`systeminfo` = Auslagerungsdatei „Nicht verfügbar“,
## `wmic pagefile list` = keine Instanzen, `wmic computersystem get AutomaticManagedPagefile` = FALSE, Ereignis 2004
## über `powershell Get-WinEvent`), Auslagerung wieder vom System verwalten lassen
## (`wmic computersystem set AutomaticManagedPagefile=True`), neu starten (wirkt erst nach dem Start), Bericht
## erneut erstellen. Feste Datei mit 256 MB (`wmic pagefileset … set InitialSize=256,MaximumSize=256`) reicht nicht.
## Fangfrage: RAM nachkaufen. Fehlerbild: os-auslagerung. Koordinaten: Werkbank 2.

const RAM_MB := 16264
const BEDARF_MB := 4096

const FRAGEN_337 := [
	{"id": "was", "frage": "Was genau passiert?",
		"antwort": "Der Jahresbericht in KronDiag bricht ab: „Nicht genügend Arbeitsspeicher“. Dabei hat die Kiste 16 GB!",
		"notiz": "KronDiag-Bericht: nicht genügend Arbeitsspeicher trotz 16 GB."},
	{"id": "wann", "frage": "Seit wann, und hat jemand am PC etwas eingestellt?",
		"antwort": "Seit letzter Woche. Jonas hat da so ein Tuning-Programm laufen lassen, TurboTuner. Danach war er ganz stolz.",
		"notiz": "TurboTuner Pro letzte Woche: Optimierungen am System."},
	{"id": "andere", "frage": "Melden andere Programme auch etwas?",
		"antwort": "Manchmal kommt unten rechts „Ihr Computer hat zu wenig Arbeitsspeicher“, wenn viele Fenster offen sind.",
		"notiz": "Windows-Warnung zu wenig Arbeitsspeicher bei vielen Fenstern."},
	# Fangfrage
	{"id": "ram", "falle": true, "frage": "Dann bestellen wir einfach noch 16 GB RAM dazu.",
		"antwort": "Wieder Geld ausgeben? Letzte Woche ging es doch noch mit den 16 GB.",
		"notiz": "Falle: Hardware kaufen, obwohl es bis letzte Woche reichte."},
]

const ZEILEN_337 := [
	{"id": "fa", "text": "Auftrag: KronDiag-Bericht bricht ab („Nicht genügend Arbeitsspeicher“, 0x8007000E)"},
	{"id": "befund", "text": "Befund: Auslagerungsdatei deaktiviert (TurboTuner), Zusagegrenze = RAM, Ereignis 2004"},
	{"id": "ram", "text": "Arbeitsspeicher auf 32 GB erweitert"},
	{"id": "inst", "text": "Auslagerungsdatei wieder systemverwaltet (AutomaticManagedPagefile), Neustart"},
	{"id": "test1", "text": "Test: KronDiag-Bericht vollständig erstellt"},
	{"id": "kunde", "text": "Meister informiert: Auslagerungsdatei nicht abschalten, Tuning-Programme meiden"},
]

var auto := false
var fest_mb := 0
var wirksam_mb := 0
var befund_sys := false
var befund_wmic := false
var befund_event := false
var fehler_gesehen := false
var test_ok := false


func _init() -> void:
	last_line = "Der Werkstatt-PC an Werkbank 2 meckert über zu wenig Arbeitsspeicher. Mit 16 GB! Kannst du mal schauen?"


func auftrag_id() -> String:
	return "3.37"


func titel() -> String:
	return "Auftrag 3.37: „Nicht genügend Arbeitsspeicher – obwohl 16 GB drin sind“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_337


func ticket_zeilen() -> Array:
	return ZEILEN_337


func ticket_nr() -> String:
	return "#20261224-337"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder erstellt am Werkstatt-PC die Auswertungen mit KronDiag.", "farbe": Color(0.25, 0.35, 0.3)}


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
	if auto:
		wirksam_mb = 16384
	else:
		wirksam_mb = fest_mb
	test_ok = false


func _bericht_geht() -> bool:
	return wirksam_mb >= BEDARF_MB


func _behoben() -> bool:
	return auto and wirksam_mb >= BEDARF_MB


func _sysinfo() -> String:
	if wirksam_mb == 0 and not befund_sys:
		befund_sys = true
		log_event("systeminfo: Auslagerungsdatei nicht verfügbar, max. virtueller Speicher = RAM")
	var pf := "Nicht verfügbar" if wirksam_mb == 0 else "C:\\pagefile.sys"
	return "\nHostname:                                  WERKSTATT-PC\nBetriebssystemname:                        Fenster OS Pro\nSystemtyp:                                 x64-based PC\nGesamter physischer Speicher:              %s MB\nVerfügbarer physischer Speicher:           9.812 MB\nVirtueller Arbeitsspeicher: Maximale Größe: %s MB\nVirtueller Arbeitsspeicher: Verfügbar:     %s MB\nAuslagerungsdateipfad(e):                  %s" % [
		_tsd(RAM_MB), _tsd(RAM_MB + wirksam_mb), _tsd(9812 + wirksam_mb), pf]


static func _tsd(n: int) -> String:
	var s := str(n)
	return s if s.length() <= 3 else s.substr(0, s.length() - 3) + "." + s.substr(s.length() - 3)


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "systeminfo":
		Game.add_time(10, "sicht")
		return _sysinfo()
	if p == "krondiag" and "/bericht" in al:
		Game.add_time(90 if _bericht_geht() else 45, "sicht")
		if not _bericht_geht():
			if not fehler_gesehen:
				fehler_gesehen = true
				log_event("krondiag /bericht: 0x8007000E nicht genügend Arbeitsspeicher")
			return "KronDiag 6.2 – Jahresbericht 2026\nDaten werden geladen … 2.411 Aufträge\nDiagramme werden erstellt …\nFEHLER 0x8007000E: Nicht genügend Arbeitsspeicher für diesen Vorgang.\n(Zusagegrenze erreicht: %s von %s MB)" % [_tsd(RAM_MB + wirksam_mb), _tsd(RAM_MB + wirksam_mb)]
		if _behoben() and not test_ok:
			test_ok = true
			log_event("krondiag /bericht: Jahresbericht vollständig erstellt")
		return "KronDiag 6.2 – Jahresbericht 2026\nDaten werden geladen … 2.411 Aufträge\nDiagramme werden erstellt …\nBericht gespeichert: C:\\Users\\systemhaus\\Documents\\Jahresbericht_2026.pdf (38 Seiten)"
	if p == "wmic":
		Game.add_time(6, "sicht")
		if al.begins_with("pagefile list") or al.begins_with("pagefile get"):
			if wirksam_mb == 0:
				if not befund_wmic:
					befund_wmic = true
					log_event("wmic pagefile list: keine Instanzen (keine Auslagerungsdatei)")
				return "Keine Instanzen verfügbar."
			return "AllocatedBaseSize=%d\nCurrentUsage=1210\nName=C:\\pagefile.sys\nPeakUsage=2380" % wirksam_mb
		if al.begins_with("computersystem get automaticmanagedpagefile"):
			return "AutomaticManagedPagefile\n%s" % ("TRUE" if auto else "FALSE")
		if al.begins_with("computersystem") and "set" in al and "automaticmanagedpagefile" in al:
			auto = "true" in al.substr(al.find("automaticmanagedpagefile"))
			test_ok = false
			log_event("wmic computersystem set AutomaticManagedPagefile=%s" % ("True" if auto else "False"))
			return "Eigenschaftsaktualisierung für \\\\WERKSTATT-PC\\ROOT\\CIMV2:Win32_ComputerSystem.Name=\"WERKSTATT-PC\"\nEigenschaftsaktualisierung erfolgreich."
		if al.begins_with("pagefileset"):
			if auto:
				return "FEHLER: Die Auslagerungsdatei wird vom System verwaltet (AutomaticManagedPagefile=TRUE)."
			var i := al.find("maximumsize=")
			if i >= 0:
				fest_mb = int(al.substr(i + 12).get_slice(",", 0).get_slice(" ", 0))
				log_event("wmic pagefileset: feste Auslagerungsdatei %d MB" % fest_mb)
			return "Eigenschaftsaktualisierung erfolgreich."
		return null
	if p == "powershell" and al.begins_with("get-winevent"):
		Game.add_time(8, "sicht")
		if not befund_event:
			befund_event = true
			log_event("Systemprotokoll: Resource-Exhaustion-Detector 2004")
		return "\n   ProviderName: Microsoft-Windows-Resource-Exhaustion-Detector\n\nTimeCreated          Id LevelDisplayName Message\n-----------          -- ---------------- -------\n23.12.2026 15:41   2004 Warnung          Fenster hat einen Zustand mit wenig virtuellem Arbeitsspeicher\n                                         erkannt. Folgende Programme haben den meisten virtuellen\n                                         Speicher belegt: krondiag.exe (11.902 MB), weitblick.exe (2.114 MB)"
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
	return "Meister informieren (Auslagerungsdatei bleibt an, kein TurboTuner)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also ist die Auslagerungsdatei kein alter Zopf, sondern der Puffer für Spitzen. Ich sag Jonas, er soll den TurboTuner runterwerfen."
	log_event("Meister informiert (Auslagerungsdatei, Tuning-Programme)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return (befund_sys or befund_wmic) and befund_event


func admin_ziel() -> String:
	if not fehler_gesehen:
		return "cmd: krondiag /bericht (Fehler nachstellen)"
	if not (befund_sys or befund_wmic):
		return "cmd: systeminfo bzw. wmic pagefile list"
	if not auto:
		return "wmic computersystem set AutomaticManagedPagefile=True"
	if wirksam_mb == 0:
		return "Neu starten: shutdown /r /t 0"
	if not test_ok:
		return "Bericht erneut erstellen: krondiag /bericht"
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
	if not (befund_sys or befund_wmic):
		return "„Nicht genügend Arbeitsspeicher“ heißt oft: Zusagegrenze erreicht. Die Grenze ist RAM plus Auslagerungsdatei – wie groß ist die?"
	if not auto:
		return "Am sichersten lässt man Fenster die Größe verwalten: AutomaticManagedPagefile."
	return "Die Auslagerungsdatei wird beim Start angelegt."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_sys or befund_wmic
		"ram":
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
	var bronze: bool = _bericht_geht()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Auslagerungsdatei aktiv, Bericht hat genug Speicher"],
		[_behoben(), "Auslagerungsdatei vom System verwaltet (AutomaticManagedPagefile), nach Neustart wirksam"],
		[test_ok, "Funktionstest: KronDiag-Bericht vollständig erstellt"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: fehlende Auslagerungsdatei und Ereignis 2004 belegt"],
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
	var s := "Fragen: was passiert, seit wann und wer hat etwas eingestellt (TurboTuner), andere Meldungen. Kein RAM bestellen. "
	s += "cmd: krondiag /bericht (0x8007000E), systeminfo – Auslagerungsdatei nicht verfügbar, wmic pagefile list – keine Instanzen, powershell Get-WinEvent – Ereignis 2004. "
	s += "wmic computersystem set AutomaticManagedPagefile=True, shutdown /r /t 0, krondiag /bericht erneut. "
	s += "Ticket, Meister informieren."
	return s
