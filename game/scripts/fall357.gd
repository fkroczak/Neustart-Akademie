class_name Fall357
extends FallAdmin
## Auftrag 3.57: „Export-Skript vom Lieferanten läuft nicht“ – Der Lieferant hat per Mail ein PowerShell-Skript
## geschickt (C:\Skripte\export_preise.ps1), das abends die Preisliste exportiert. Am Werkstatt-PC ist die
## Ausführungsrichtlinie LocalMachine = Restricted; zusätzlich trägt die Datei die Internet-Markierung (Zone 3).
## Methode: `powershell -File C:\Skripte\export_preise.ps1` („Die Ausführung von Skripts ist auf diesem System
## deaktiviert“), `Get-ExecutionPolicy -List`, `Set-ExecutionPolicy RemoteSigned -Scope LocalMachine` (dann: „nicht
## digital signiert“, weil aus dem Internet), Skript lesen (`type`), `Unblock-File -Path C:\Skripte\export_preise.ps1`;
## erneut ausführen. Fallen: Unrestricted bzw. Bypass für LocalMachine (Bronze, −10), Skript ungelesen entsperren (kein
## Gold). Fangfrage: Skript als Administrator per Doppelklick. Fehlerbild: os-ausfuehrungsrichtlinie.
## Koordinaten: Werkstatt-PC WB2.
const FRAGEN_357 := [
	{"id": "was", "frage": "Was passiert, wenn das Skript startet?",
		"antwort": "Ein schwarzes Fenster blitzt kurz auf, dann nichts. Die Preisliste wird nicht erstellt.",
		"notiz": "Skript läuft nicht, Fenster schließt sofort."},
	{"id": "woher", "frage": "Woher kommt das Skript?",
		"antwort": "Vom Lieferanten Teilekontor, per Mail als Anhang. Ich habe es in C:\\Skripte gespeichert.",
		"notiz": "Aus dem Internet (Mailanhang)."},
	{"id": "inhalt", "frage": "Weißt du, was das Skript genau macht?",
		"antwort": "Es soll die Preise aus unserem Warenwirtschaftsordner als CSV exportieren. Reingeschaut habe ich nicht.",
		"notiz": "Inhalt noch nicht geprüft."},
	# Fangfrage
	{"id": "admin", "falle": true, "frage": "Ich starte es einfach per Rechtsklick „Als Administrator“.",
		"antwort": "Und wenn da was Falsches drinsteht? Und das läuft doch abends automatisch, da klickt keiner.",
		"notiz": "Falle: Richtlinie bleibt, Inhalt ungeprüft."},
]

const ZEILEN_357 := [
	{"id": "fa", "text": "Auftrag: Export-Skript des Lieferanten läuft nicht"},
	{"id": "befund", "text": "Befund: Ausführungsrichtlinie Restricted, Skript aus dem Internet markiert"},
	{"id": "frei", "text": "Ausführungsrichtlinie auf Unrestricted gesetzt"},
	{"id": "inst", "text": "Richtlinie RemoteSigned (LocalMachine), Skript gelesen und entsperrt"},
	{"id": "test1", "text": "Test: Skript läuft, preise.csv erstellt"},
	{"id": "kunde", "text": "Meister informiert: neue Skripte vor dem Entsperren prüfen lassen"},
]

var policy := "Restricted"
var markiert := true
var gelesen := false
var befund_fehler := false
var befund_policy := false
var test_ok := false


func _init() -> void:
	last_line = "Der Lieferant hat uns ein Skript für die Preisliste geschickt. Das läuft aber nicht. Kannst du das zum Laufen bringen?"


func auftrag_id() -> String:
	return "3.57"


func titel() -> String:
	return "Auftrag 3.57: „Export-Skript vom Lieferanten läuft nicht“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_357


func ticket_zeilen() -> Array:
	return ZEILEN_357


func ticket_nr() -> String:
	return "#20261225-357"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat vom Lieferanten ein Export-Skript bekommen.", "farbe": Color(0.25, 0.35, 0.3)}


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


const SKRIPT := "c:\\skripte\\export_preise.ps1"


## Ergebnis eines Skriptstarts: "ok", "richtlinie" oder "signatur".
func lauf() -> String:
	if policy == "Restricted" or policy == "AllSigned":
		return "richtlinie"
	if policy == "RemoteSigned" and markiert:
		return "signatur"
	return "ok"


func _behoben() -> bool:
	return policy == "RemoteSigned" and not markiert


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	if p == "type" and SKRIPT in al:
		Game.add_time(30, "sicht")
		gelesen = true
		log_event("Skript gelesen")
		return "# Teilekontor Preisexport 1.2\n$quelle = \"D:\\Warenwirtschaft\\artikel.db\"\n$ziel   = \"D:\\Export\\preise.csv\"\nImport-Module .\\TkExport.psm1\nExport-TkPreise -Quelle $quelle -Ziel $ziel -Format CSV\nWrite-Output \"Export fertig: $ziel\""
	if p != "powershell" or args.is_empty():
		return null
	var cmdlet := str(args[0]).to_lower()
	Game.add_time(8, "sicht")
	if (cmdlet == "-file" or cmdlet == SKRIPT or cmdlet == ".\\export_preise.ps1") and "export_preise" in al:
		match lauf():
			"richtlinie":
				if not befund_fehler:
					befund_fehler = true
					log_event("Skript: Ausführung deaktiviert")
				return "C:\\Skripte\\export_preise.ps1 kann nicht geladen werden, da die Ausführung von Skripts auf diesem System\ndeaktiviert ist. Weitere Informationen finden Sie unter \"about_Execution_Policies\".\n    + CategoryInfo          : Sicherheitsfehler: (:) [], PSSecurityException\n    + FullyQualifiedErrorId : UnauthorizedAccess"
			"signatur":
				return "C:\\Skripte\\export_preise.ps1 kann nicht geladen werden. Die Datei ist nicht digital signiert. Sie können dieses\nSkript im aktuellen System nicht ausführen. (Die Datei stammt aus dem Internet.)\n    + FullyQualifiedErrorId : UnauthorizedAccess"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Skript gelaufen")
		return "Export fertig: D:\\Export\\preise.csv  (2.418 Artikel)"
	match cmdlet:
		"get-executionpolicy":
			befund_policy = true
			log_event("Get-ExecutionPolicy -List: LocalMachine %s" % policy)
			return "\n        Scope ExecutionPolicy\n        ----- ---------------\nMachinePolicy       Undefined\n   UserPolicy       Undefined\n      Process       Undefined\n  CurrentUser       Undefined\n LocalMachine    %s" % policy
		"set-executionpolicy":
			var neu := ""
			for w in ["unrestricted", "bypass", "remotesigned", "allsigned", "restricted"]:
				if w in al:
					neu = w
					break
			if neu == "":
				return "Set-ExecutionPolicy : Richtlinie angeben (RemoteSigned, AllSigned, ...)."
			if "-scope process" in al:
				return "(Gilt nur für diese Sitzung – der geplante Abendlauf startet eine neue.)"
			policy = {"unrestricted": "Unrestricted", "bypass": "Bypass", "remotesigned": "RemoteSigned", "allsigned": "AllSigned", "restricted": "Restricted"}[neu]
			test_ok = false
			log_event("Set-ExecutionPolicy %s" % policy)
			if policy in ["Unrestricted", "Bypass"]:
				malus.append([-10, "Ausführungsrichtlinie %s für den ganzen Rechner – jedes Skript aus jeder Quelle läuft jetzt ungeprüft." % policy])
			return ""
		"unblock-file":
			if not "export_preise" in al:
				return null
			markiert = false
			test_ok = false
			log_event("Unblock-File export_preise.ps1%s" % ("" if gelesen else " (ungelesen)"))
			return ""
		"get-item", "get-content":
			if "zone.identifier" in al or "-stream" in al:
				return "\n[ZoneTransfer]\nZoneId=3\nHostUrl=https://www.teilekontor.de/download/export_preise.ps1" if markiert else "Get-Content : Der Datenstrom \"Zone.Identifier\" wurde nicht gefunden."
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
	return "Meister informieren (Skripte vor dem Entsperren prüfen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Verstanden: Skripte aus Mails nur entsperren, wenn jemand reingeschaut hat. Den Abendlauf richte ich ein."
	log_event("Meister informiert (Ausführungsrichtlinie)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_fehler and befund_policy


func admin_ziel() -> String:
	if not befund_fehler:
		return "cmd: powershell -File C:\\Skripte\\export_preise.ps1"
	if not befund_policy:
		return "powershell Get-ExecutionPolicy -List"
	if policy != "RemoteSigned":
		return "powershell Set-ExecutionPolicy RemoteSigned -Scope LocalMachine"
	if not gelesen:
		return "cmd: type C:\\Skripte\\export_preise.ps1 (vor dem Entsperren lesen)"
	if markiert:
		return "powershell Unblock-File -Path C:\\Skripte\\export_preise.ps1"
	if not test_ok:
		return "Skript erneut ausführen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_policy:
		return "Das Fenster blitzt nur auf. Starte das Skript in cmd mit powershell -File, dann siehst du die Meldung."
	return "RemoteSigned für den Rechner reicht für eigene Skripte. Das Skript aus der Mail erst lesen, dann gezielt entsperren."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"frei":
			return policy == "Unrestricted"
		"inst":
			return _behoben() and gelesen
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
	var bronze: bool = lauf() == "ok"
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and gelesen and asked.has("woher") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Skript läuft"],
		[_behoben(), "RemoteSigned, Skript gezielt entsperrt"],
		[test_ok, "Funktionstest: Export erstellt"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Fehlermeldung und Richtlinien belegt"],
		[gelesen and asked.has("woher"), "Herkunft erfragt, Skript vor dem Entsperren gelesen"],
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
	var s := "Fragen: was (Fenster blitzt), woher (Mailanhang), Inhalt (ungeprüft). Nicht per Doppelklick als Administrator. "
	s += "cmd: powershell -File C:\\Skripte\\export_preise.ps1 (Ausführung deaktiviert), Get-ExecutionPolicy -List (LocalMachine Restricted), "
	s += "Set-ExecutionPolicy RemoteSigned -Scope LocalMachine (nun: nicht signiert, aus dem Internet), type … (Inhalt prüfen), "
	s += "Unblock-File -Path C:\\Skripte\\export_preise.ps1. Nicht Unrestricted/Bypass. Erneut ausführen, Ticket, Meister informieren."
	return s
