class_name Fall340
extends FallAdmin
## Auftrag 3.40: „Daten von der alten SSD: Zugriff verweigert“ – Meister Schröder hat die SSD des ausgemusterten
## Annahme-PCs per USB-Adapter an den Werkstatt-PC (Werkbank 2) gehängt, sie erscheint als D:. Auf D:\Altdaten liegen
## die Angebote der letzten Jahre, aber jeder Zugriff endet mit „Zugriff verweigert“: Besitzer und einziger Berechtigter
## ist das lokale Konto des alten PCs (eine SID, die auf diesem PC niemand kennt), die Vererbung war abgeschaltet.
## Methode: Besitzer zeigen (`dir D:\ /q` – unbekannte SID), Besitz rekursiv übernehmen (`takeown /f D:\Altdaten /r
## /d j`), Rechte setzen (`icacls D:\Altdaten /grant Administratoren:F /t` oder `/reset /t`), nach \\fs01\daten\altpc
## kopieren (`robocopy … /e`). Ohne `/r` bzw. `/d j` bleiben Unterordner gesperrt (nur Teilkopie = Bronze).
## Falle: `/grant Jeder:F`; Fangfrage Datenrettungs-Software kaufen. Fehlerbild: os-fremder-besitzer. Koordinaten: WB2.

const ALT := "d:\\altdaten"
const ZIEL := "\\\\fs01\\daten\\altpc"
const SID_ALT := "S-1-5-21-3015424870-1861230187-2840017755-1001"
const ICH := "WERKSTATT-PC2\\admin.ws"

const FRAGEN_340 := [
	{"id": "was", "frage": "Was passiert, wenn Sie den Ordner öffnen?",
		"antwort": "„Sie verfügen über keine Berechtigung für diesen Ordner.“ Und der Knopf „Fortsetzen“ bringt nur „Zugriff verweigert“.",
		"notiz": "D:\\Altdaten: Zugriff verweigert, auch mit Fortsetzen."},
	{"id": "woher", "frage": "Woher stammt die Platte, und wie hat man sich am alten PC angemeldet?",
		"antwort": "Aus dem alten Annahme-PC. Der war nie in irgendeiner Domäne, da gab es nur das Konto „annahme“. Irgendein Tool hat die Ordner damals „privat“ gemacht.",
		"notiz": "Altes lokales Konto annahme (fremde SID), Ordner „privat“ = Vererbung aus."},
	{"id": "wohin", "frage": "Wohin sollen die Daten?",
		"antwort": "Nach fs01, unter daten\\altpc. Die SSD kommt danach in den Schredder.",
		"notiz": "Ziel \\\\fs01\\daten\\altpc, SSD wird danach vernichtet."},
	# Fangfrage
	{"id": "rettung", "falle": true, "frage": "Ich besorge ein Datenrettungsprogramm, die knacken so etwas.",
		"antwort": "Für 89 Euro? Die Platte ist doch nicht kaputt.",
		"notiz": "Falle: Die Daten sind nicht beschädigt, nur die NTFS-Rechte passen nicht."},
]

const ZEILEN_340 := [
	{"id": "fa", "text": "Auftrag: Angebote von der SSD des alten Annahme-PCs (D:\\Altdaten) nach fs01 übernehmen"},
	{"id": "befund", "text": "Befund: Besitzer und einziger Berechtigter ist das alte lokale Konto (unbekannte SID), Vererbung aus"},
	{"id": "defekt", "text": "SSD defekt, Daten mit Datenrettungsprogramm gelesen"},
	{"id": "inst", "text": "takeown /f D:\\Altdaten /r /d j, icacls D:\\Altdaten /grant Administratoren:F /t (nur Administratoren)"},
	{"id": "test1", "text": "Test: robocopy D:\\Altdaten \\\\fs01\\daten\\altpc /e – alle Dateien kopiert, keine Fehler"},
	{"id": "kunde", "text": "Meister informiert: Daten auf fs01, SSD kann vernichtet werden"},
]

var befund := false
var verweigert := false
var besitz_top := false
var besitz_alle := false
var recht_top := false
var recht_alle := false
var jeder := false
var teil := false
var kopiert := false


func _init() -> void:
	last_line = "Ich hab die SSD vom alten Annahme-PC an den Werkstatt-PC gehängt. Die Angebote da drauf brauchen wir, aber Windows lässt mich nicht rein."


func auftrag_id() -> String:
	return "3.40"


func titel() -> String:
	return "Auftrag 3.40: „Daten von der alten SSD: Zugriff verweigert“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_340


func ticket_zeilen() -> Array:
	return ZEILEN_340


func ticket_nr() -> String:
	return "#20261224-340"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder will die Angebote vom ausgemusterten Annahme-PC retten.", "farbe": Color(0.25, 0.35, 0.3)}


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


func _pfade(args: Array) -> Array:
	var r: Array = []
	for a in args:
		var s := str(a).replace("\"", "").to_lower()
		if not s.begins_with("/"):
			r.append(s.trim_suffix("\\"))
	return r


func _zugriff_top() -> bool:
	return recht_top or jeder


func _zugriff_alle() -> bool:
	return recht_alle


func _abgelehnt() -> String:
	if not verweigert:
		verweigert = true
		log_event("Zugriff verweigert auf D:\\Altdaten")
	return "Zugriff verweigert"


## dir, takeown, icacls und robocopy auf D:\Altdaten über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower()
	var pf := _pfade(args)
	if p == "dir" and pf.size() > 0 and pf[0] in ["d:", "d:\\"]:
		Game.add_time(5, "sicht")
		if "/q" in al:
			if not befund:
				befund = true
				log_event("dir D:\\ /q: Besitzer von Altdaten ist %s (unbekannt)" % SID_ALT)
			var b := ICH if besitz_top else SID_ALT
			return "\n Datenträger in Laufwerk D: ist ALT-ANNAHME\n Verzeichnis von D:\\\n\n14.02.2025  16:40    <DIR>          %s\n                                     Altdaten\n               0 Datei(en),              0 Bytes\n\n(Besitzer: %s)" % [b, b if besitz_top else "unbekanntes Konto, SID ohne Namen"]
		return "\n Datenträger in Laufwerk D: ist ALT-ANNAHME\n Verzeichnis von D:\\\n\n14.02.2025  16:40    <DIR>          Altdaten\n               0 Datei(en),              0 Bytes\n           211.403.776.000 Bytes frei"
	if p == "dir" and pf.size() > 0 and pf[0].begins_with(ALT):
		Game.add_time(5, "sicht")
		if not _zugriff_top():
			return _abgelehnt()
		if pf[0] != ALT and not _zugriff_alle():
			return _abgelehnt()
		if pf[0] != ALT:
			return "\n Verzeichnis von %s\n\n  138 Datei(en)     71.304.110 Bytes" % pf[0]
		return "\n Verzeichnis von D:\\Altdaten\n\n14.02.2025  16:40    <DIR>          Angebote\n14.02.2025  16:40    <DIR>          Kalkulation\n14.02.2025  16:38            48.230 Preisliste_2025.xlsx\n14.02.2025  16:38            12.904 Kundenliste.csv\n               2 Datei(en),         61.134 Bytes"
	if p == "takeown":
		Game.add_time(8, "netz")
		if not "/f" in al or pf.is_empty() or pf[0] != ALT:
			return "FEHLER: Ungültige Syntax. TAKEOWN /F Datei [/A] [/R [/D J|N]]" if not "/f" in al else "FEHLER: Das System kann die angegebene Datei nicht finden."
		besitz_top = true
		var s := "ERFOLGREICH: Die Datei (oder der Ordner): \"D:\\Altdaten\" gehört jetzt dem Benutzer \"%s\"." % ICH
		if not "/r" in al:
			log_event("takeown D:\\Altdaten: Besitz nur am obersten Ordner")
			return s
		if not ("/d j" in al or "/d y" in al):
			log_event("takeown /r ohne /d j: Unterordner übersprungen")
			return s + "\n\nSie haben keine Berechtigung zum Auflisten des Ordnerinhalts von \"D:\\Altdaten\\Angebote\".\nMöchten Sie diesen Ordner durch Besitzübernahme bearbeiten? [J/N] N\n(Ohne /d J wird jeder gesperrte Unterordner übersprungen.)"
		Game.add_time(25, "netz")
		besitz_alle = true
		log_event("takeown /f D:\\Altdaten /r /d j: Besitz rekursiv übernommen")
		return s + "\nERFOLGREICH: Die Datei (oder der Ordner): \"D:\\Altdaten\\Angebote\" gehört jetzt dem Benutzer \"%s\".\nERFOLGREICH: Die Datei (oder der Ordner): \"D:\\Altdaten\\Kalkulation\" gehört jetzt dem Benutzer \"%s\".\n... (312 Objekte)" % [ICH, ICH]
	if p == "icacls" and pf.size() > 0 and pf[0].begins_with(ALT):
		Game.add_time(6, "netz")
		if args.size() == 1:
			if not besitz_top and not _zugriff_top():
				return "D:\\Altdaten: Zugriff verweigert\n0 Dateien erfolgreich verarbeitet, 1 Dateien nicht verarbeitet."
			var s := "D:\\Altdaten %s:(OI)(CI)(F)\n            NT-AUTORITÄT\\SYSTEM:(OI)(CI)(F)\n" % SID_ALT
			if recht_top:
				s += "            VORDEFINIERT\\Administratoren:(OI)(CI)(F)\n"
			if jeder:
				s += "            Jeder:(OI)(CI)(F)\n"
			return s + "\n1 Dateien erfolgreich verarbeitet, 0 Dateien nicht verarbeitet."
		var fuer_admin := false
		if "/grant" in al:
			var spec := ""
			for i in args.size():
				if str(args[i]).begins_with("/grant") and i + 1 < args.size():
					spec = str(args[i + 1]).replace("\"", "")
			var pr := spec.get_slice(":", 0)
			var recht := spec.get_slice(":", 1).replace("(oi)", "").replace("(ci)", "")
			if pr in ["jeder", "everyone"]:
				if not besitz_top:
					return "D:\\Altdaten: Zugriff verweigert\n0 Dateien erfolgreich verarbeitet, 1 Dateien nicht verarbeitet."
				if not jeder:
					jeder = true
					malus.append([-10, "Jeder: Vollzugriff auf die Altdaten gesetzt."])
					log_event("icacls /grant Jeder:F (zu weit)")
			elif pr in ["administratoren", "administrators", "admin.ws", "werkstatt-pc2\\admin.ws"] and recht in ["f", "m", "(f)", "(m)"]:
				fuer_admin = true
			else:
				return "Ungültiger Parameter: \"%s\"" % spec
		elif "/reset" in al:
			fuer_admin = true
		else:
			return "ICACLS Name [/grant[:r] Sid:Perm[...]] [/reset] [/T] [/C]"
		if not besitz_top:
			return "D:\\Altdaten: Zugriff verweigert\n0 Dateien erfolgreich verarbeitet, 1 Dateien nicht verarbeitet."
		if fuer_admin:
			recht_top = true
		if not "/t" in al:
			log_event("icacls D:\\Altdaten: Recht nur am obersten Ordner")
			return "Bearbeitete Datei: D:\\Altdaten\n1 Dateien erfolgreich verarbeitet, 0 Dateien nicht verarbeitet."
		if not besitz_alle:
			log_event("icacls /t ohne rekursiven Besitz: Unterordner verweigert")
			return "Bearbeitete Datei: D:\\Altdaten\nD:\\Altdaten\\Angebote: Zugriff verweigert\nD:\\Altdaten\\Kalkulation: Zugriff verweigert\n3 Dateien erfolgreich verarbeitet, 309 Dateien nicht verarbeitet."
		Game.add_time(20, "netz")
		if fuer_admin or jeder:
			recht_alle = true
		log_event("icacls D:\\Altdaten %s /t: alle 312 Objekte" % ("/reset" if "/reset" in al else "/grant"))
		return "Bearbeitete Datei: D:\\Altdaten\nBearbeitete Datei: D:\\Altdaten\\Angebote\nBearbeitete Datei: D:\\Altdaten\\Kalkulation\n...\n312 Dateien erfolgreich verarbeitet, 0 Dateien nicht verarbeitet."
	if p in ["robocopy", "xcopy", "copy"] and pf.size() >= 2 and pf[0].begins_with(ALT):
		if pf[1] != ZIEL:
			return "FEHLER 53 (0x00000035) Zugriff auf Zielverzeichnis %s\nDer Netzwerkpfad wurde nicht gefunden. (Ziel laut Meister: \\\\fs01\\daten\\altpc)" % pf[1]
		Game.add_time(60, "netz")
		var kopf := "-------------------------------------------------------------------------------\n   ROBOCOPY     ::     Robustes Dateikopieren\n-------------------------------------------------------------------------------\n  Quelle : D:\\Altdaten\\\n    Ziel : \\\\fs01\\daten\\altpc\\\n\n"
		if not _zugriff_top():
			_abgelehnt()
			return kopf + "2026/12/24 09:14:02 FEHLER 5 (0x00000005) Quellverzeichnis wird gescannt D:\\Altdaten\\\nZugriff verweigert"
		if not _zugriff_alle():
			teil = true
			log_event("robocopy: nur 2 Dateien, Unterordner Zugriff verweigert")
			return kopf + "               Insgesamt   Kopiert   Übersprungen   Fehler\n  Verzeich.:        3         1          0          2\n   Dateien:         2         2          0          0\n\nFEHLER 5 (0x00000005) Zielverzeichnis wird gescannt D:\\Altdaten\\Angebote\\ Zugriff verweigert\nFEHLER 5 (0x00000005) Zielverzeichnis wird gescannt D:\\Altdaten\\Kalkulation\\ Zugriff verweigert"
		Game.add_time(120, "netz")
		teil = true
		if not kopiert:
			kopiert = true
			log_event("robocopy D:\\Altdaten -> \\\\fs01\\daten\\altpc: 310 Dateien, 0 Fehler")
		return kopf + "               Insgesamt   Kopiert   Übersprungen   Fehler\n  Verzeich.:        3         3          0          0\n   Dateien:       310       310          0          0\n     Bytes:    2,14 g    2,14 g          0          0"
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
	return "Meister informieren (Daten auf fs01, SSD kann weg)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	if kopiert:
		last_line = "Alles auf fs01? Super. Dann darf die SSD jetzt in den Schredder."
	else:
		last_line = "Und die Unterordner? Die Angebote liegen doch da drin. So kann ich die SSD noch nicht wegwerfen."
	log_event("Meister informiert (Daten übernommen: %s)" % ("ja" if kopiert else "teilweise"))
	talk_customer()


func _behoben() -> bool:
	return kopiert and not jeder


func _ursache_bekannt() -> bool:
	return befund and asked.has("woher")


func admin_ziel() -> String:
	if not verweigert and not befund:
		return "cmd: dir D:\\Altdaten – was passiert?"
	if not befund:
		return "Wem gehört der Ordner? dir D:\\ /q"
	if not besitz_alle:
		return "Besitz übernehmen: takeown /f D:\\Altdaten /r /d j"
	if not recht_alle:
		return "Rechte setzen: icacls D:\\Altdaten /grant Administratoren:F /t"
	if not kopiert:
		return "Kopieren: robocopy D:\\Altdaten \\\\fs01\\daten\\altpc /e"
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
		return "NTFS-Rechte reisen mit der Platte. dir /q zeigt den Besitzer – kennt dieser PC das Konto?"
	if not besitz_alle:
		return "Als Administrator darfst du den Besitz übernehmen (takeown). /r für alle Unterordner, /d j beantwortet die Rückfrage."
	if not recht_alle:
		return "Besitz allein reicht nicht: icacls … /grant Administratoren:F /t (oder /reset /t) gibt die Rechte auf alles."
	return "Kopieren und Ergebnis prüfen: 0 Fehler?"


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"defekt":
			return false
		"inst":
			return besitz_alle and recht_alle and not jeder
		"test1":
			return kopiert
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
	var bronze: bool = teil
	var silver: bool = _behoben() and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Daten von D:\\Altdaten nach fs01 kopiert"],
		[kopiert, "Alle Unterordner übernommen (Besitz und Rechte rekursiv)"],
		[not jeder, "Keine zu weiten Rechte (Jeder)"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Kopie dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Besitzer belegt und Herkunft der Platte erfragt"],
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
	var s := "Fragen: was passiert, woher stammt die Platte (lokales Konto des alten PCs), wohin mit den Daten. Kein Datenrettungsprogramm. "
	s += "cmd: dir D:\\ /q – Besitzer ist eine unbekannte SID. takeown /f D:\\Altdaten /r /d j, icacls D:\\Altdaten /grant Administratoren:F /t "
	s += "(oder /reset /t), robocopy D:\\Altdaten \\\\fs01\\daten\\altpc /e – 0 Fehler. Nicht Jeder:F. Ticket, Meister informieren."
	return s
