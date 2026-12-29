class_name Fall348
extends FallAdmin
## Auftrag 3.48: „PDF-Lieferscheine öffnen sich als Zeichensalat im Editor“ – Meister Schröder hat am Werkstatt-PC
## (Werkbank 2) bei „Wie möchten Sie diese Datei öffnen?“ versehentlich den Editor gewählt und „Immer diese App
## verwenden“ angehakt. Seitdem steht unter HKCU …\Explorer\FileExts\.pdf\UserChoice die ProgId
## Applications\notepad.exe; sie geht der systemweiten Zuordnung (.pdf=KronPDF.Document) vor.
## Methode: Lieferschein öffnen (Gespräch: „%PDF-1.7 …“), `assoc .pdf`/`ftype KronPDF.Document` (system­weit richtig),
## `reg query …\UserChoice` (Editor), Standard-App über Einstellungen > Apps > Standard-Apps (`werkstatt_pc_optionen()`)
## oder „Öffnen mit > KronPDF > Immer“ (Gespräch), Lieferschein öffnen und unterschreiben.
## `reg add` auf UserChoice = Zugriff verweigert (Hash-Schutz), `assoc .pdf=…` ändert nichts am Benutzer, KronPDF neu
## installieren = Fangfrage (Zeit, wirkt nicht), Browser als PDF-App = Bronze (keine Unterschrift möglich).
## Fehlerbild: os-pdf-zuordnung. Koordinaten: Werkstatt-PC auf Werkbank 2.
const FRAGEN_348 := [
	{"id": "was", "frage": "Was passiert beim Öffnen?",
		"antwort": "Der Editor geht auf, voller komischer Zeichen. Oben steht irgendwas mit „%PDF“.",
		"notiz": "PDF öffnet im Editor."},
	{"id": "seit", "frage": "Seit wann? Haben Sie etwas angeklickt?",
		"antwort": "Seit gestern. Da kam so ein Fenster „Wie möchten Sie die Datei öffnen?“ – ich hab einfach das Erste genommen und den Haken gelassen.",
		"notiz": "„Immer diese App verwenden“ mit Editor bestätigt."},
	{"id": "wozu", "frage": "Was machen Sie mit den Lieferscheinen?",
		"antwort": "Ich unterschreibe sie digital und schicke sie zurück. Das geht nur im KronPDF.",
		"notiz": "Unterschrift nur in KronPDF – Browser reicht nicht."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich installiere KronPDF einfach neu.",
		"antwort": "Dauert das lange? Ich brauch den Rechner gleich für die Abholung.",
		"notiz": "Falle: Neuinstallation ändert die Benutzerwahl nicht."},
]

const ZEILEN_348 := [
	{"id": "fa", "text": "Auftrag: PDF-Lieferscheine öffnen im Editor"},
	{"id": "befund", "text": "Befund: systemweit .pdf=KronPDF.Document, aber UserChoice des Benutzers auf Applications\\notepad.exe („Immer diese App“)"},
	{"id": "neu", "text": "KronPDF neu installiert, Zuordnung damit repariert"},
	{"id": "inst", "text": "Standard-App für .pdf auf KronPDF gesetzt (Einstellungen > Standard-Apps)"},
	{"id": "test1", "text": "Test: Lieferschein per Doppelklick in KronPDF geöffnet und unterschrieben"},
	{"id": "kunde", "text": "Meister informiert: bei „Immer diese App verwenden“ genau hinsehen"},
]

var app := "editor"
var neu_installiert := false
var assoc_geaendert := false
var befund_assoc := false
var befund_uc := false
var test_ok := false


func _init() -> void:
	last_line = "Seit gestern gehen meine PDF-Lieferscheine im Editor auf, nur Zeichensalat. Kannst du dir das am Werkstatt-PC ansehen?"


func auftrag_id() -> String:
	return "3.48"


func titel() -> String:
	return "Auftrag 3.48: „PDF-Lieferscheine öffnen sich als Zeichensalat im Editor“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_348


func ticket_zeilen() -> Array:
	return ZEILEN_348


func ticket_nr() -> String:
	return "#20261225-348"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder muss die Lieferscheine bis zur Abholung unterschreiben.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Einstellungen > Apps > Standard-Apps (.pdf)", standard_apps]]


const UC := "HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\FileExts\\.pdf\\UserChoice"
const PROGID := {"editor": "Applications\\notepad.exe", "browser": "WeitblickPDF", "kronpdf": "KronPDF.Document"}


func standard_apps() -> void:
	Game.add_time(30, "sicht")
	var namen := {"editor": "Editor", "browser": "Weitblick Browser", "kronpdf": "KronPDF"}
	var t := "Einstellungen · Apps · Standard-Apps\n\nDateityp .pdf\nAktuelle Standard-App: %s\n\nVerfügbare Apps: KronPDF, Weitblick Browser, Editor" % namen[app]
	var opts: Array = []
	if app != "kronpdf":
		opts.append(["Standard für .pdf: KronPDF", _setzen.bind("kronpdf")])
	if app != "browser":
		opts.append(["Standard für .pdf: Weitblick Browser", _setzen.bind("browser")])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Einstellungen")


func _setzen(a: String) -> void:
	Game.add_time(20, "sicht")
	app = a
	test_ok = false
	log_event("Standard-App .pdf: %s" % PROGID[a])
	standard_apps()


## assoc, ftype und reg auf die Dateizuordnung über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "")
	if p == "assoc" and ".pdf" in al:
		Game.add_time(5, "sicht")
		if "=" in al:
			assoc_geaendert = true
			log_event("assoc .pdf geändert (wirkt nicht gegen UserChoice)")
			return ".pdf=" + al.split("=")[1].strip_edges() + "\n(Hinweis: Gilt systemweit. Die Auswahl „Immer diese App“ des Benutzers hat Vorrang.)"
		if not befund_assoc:
			befund_assoc = true
			log_event("assoc .pdf: KronPDF.Document")
		return ".pdf=KronPDF.Document"
	if p == "ftype" and "kronpdf" in al:
		Game.add_time(5, "sicht")
		return "KronPDF.Document=\"C:\\Programme\\KronPDF\\kronpdf.exe\" \"%1\""
	if p == "reg" and "userchoice" in al:
		Game.add_time(5, "sicht")
		if al.begins_with("query"):
			if not befund_uc and app == "editor":
				befund_uc = true
				log_event("reg query UserChoice: Editor")
			return "\n%s\n    ProgId    REG_SZ    %s\n    Hash    REG_SZ    q8Rk2LmV0aE=" % [UC, PROGID[app]]
		if al.begins_with("add"):
			return "FEHLER: Zugriff verweigert.\n(Die Benutzerwahl ist mit einem Hash geschützt – über Einstellungen oder „Öffnen mit“ ändern.)"
		if al.begins_with("delete"):
			return "FEHLER: Zugriff verweigert."
		return null
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Lieferschein_4711.pdf per Doppelklick öffnen lassen", oeffnen])
	if app != "kronpdf":
		opts.append(["Rechtsklick > Öffnen mit > KronPDF, „Immer diese App verwenden“", _oeffnen_mit.bind("kronpdf")])
	if app == "editor":
		opts.append(["Rechtsklick > Öffnen mit > Weitblick Browser, „Immer“", _oeffnen_mit.bind("browser")])
	if not neu_installiert:
		opts.append(["KronPDF deinstallieren und neu installieren", neu_installieren])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func oeffnen() -> void:
	Game.add_time(30, "sicht")
	match app:
		"kronpdf":
			last_line = "KronPDF geht auf, der Lieferschein ist da. Unterschrift gesetzt – passt."
			if not test_ok:
				test_ok = true
				log_event("Lieferschein in KronPDF geöffnet und unterschrieben")
		"browser":
			last_line = "Jetzt geht er im Browser auf. Lesen kann ich ihn – aber wo unterschreibe ich hier?"
		_:
			last_line = "Wieder der Editor: „%PDF-1.7 … obj … stream“ und lauter Kästchen."
	talk_customer()


func _oeffnen_mit(a: String) -> void:
	Game.add_time(30, "sicht")
	app = a
	test_ok = false
	log_event("Öffnen mit > Immer: %s" % PROGID[a])
	last_line = "Erledigt – die Datei ging gleich in der gewählten App auf."
	talk_customer()


func neu_installieren() -> void:
	Game.add_time(600, "sicht")
	neu_installiert = true
	malus.append([-5, "KronPDF neu installiert – zehn Minuten ohne Wirkung."])
	last_line = "Zehn Minuten später: „Installation abgeschlossen“. Doppelklick auf den Lieferschein … wieder der Editor."
	log_event("KronPDF neu installiert (wirkt nicht)")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren („Immer diese App verwenden“)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also nicht blind das Erste nehmen. Und wenn doch – Einstellungen, Standard-Apps. Gut zu wissen."
	log_event("Meister informiert (Standard-Apps)")
	talk_customer()


func _behoben() -> bool:
	return app == "kronpdf"


func _ursache_bekannt() -> bool:
	return befund_assoc and befund_uc and asked.has("seit")


func admin_ziel() -> String:
	if not befund_assoc:
		return "Werkstatt-PC, cmd: assoc .pdf"
	if not befund_uc:
		return "cmd: reg query \"HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\FileExts\\.pdf\\UserChoice\""
	if not _behoben():
		return "Stehpult/Einstellungen: Standard-App für .pdf auf KronPDF"
	if not test_ok:
		return "Gespräch: Lieferschein öffnen lassen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_assoc:
		return "Systemweite Zuordnung (assoc) und die Auswahl des Benutzers (UserChoice) sind zwei Dinge."
	return "Die Benutzerwahl ist geschützt: über Einstellungen > Standard-Apps oder „Öffnen mit > Immer“ ändern."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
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
	var bronze: bool = app != "editor"
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "PDFs öffnen wieder in einer PDF-App"],
		[_behoben(), "Standard-App für .pdf ist KronPDF"],
		[test_ok, "Funktionstest: Lieferschein geöffnet und unterschrieben"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: systemweite Zuordnung und Benutzerwahl verglichen"],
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
	var s := "Fragen: was passiert (Editor mit %PDF), seit wann (Dialog, „Immer“ angehakt), wozu (unterschreiben in KronPDF). Nicht neu installieren. "
	s += "cmd: assoc .pdf (KronPDF.Document, systemweit richtig), reg query …\\FileExts\\.pdf\\UserChoice (Editor). "
	s += "Einstellungen > Standard-Apps: .pdf auf KronPDF. Lieferschein öffnen und unterschreiben lassen. Ticket, Meister informieren."
	return s
