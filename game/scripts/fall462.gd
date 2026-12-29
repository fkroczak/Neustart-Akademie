class_name Fall462
extends FallAdmin
## Auftrag 4.62: „Neuer Kollege hat kein Laufwerk H:“ – Herr Wolf (k.wolf) ist neu in der Kanzlei Berg. Sein Konto
## wurde per PowerShell angelegt, Basisordner und Laufwerk H: fehlen deshalb, und anders als in der Konsole legt
## `Set-ADUser -HomeDirectory` den Ordner auf dem Server nicht an. Methode: Vorlage vergleichen (`powershell Get-ADUser
## s.lorenz -Properties HomeDirectory,HomeDrive`), `Set-ADUser k.wolf -HomeDrive "H:" -HomeDirectory
## "\\srv-dc01\home$\k.wolf"`, Ordner prüfen (`Test-Path`) und anlegen (`New-Item -ItemType Directory -Path …`),
## Recht nur für ihn (`icacls … /grant kanzlei-berg\k.wolf:(OI)(CI)M`), Anmeldetest im Gespräch. Laufwerk von Hand
## verbinden = Bronze (nach der nächsten Anmeldung weg). Fallen: Jeder mit Vollzugriff auf den Ordner, Fangfrage:
## Ordner von Frau Lorenz mitbenutzen. Fehlerbild: adm-basisordner. Keine Koordinaten.

const SAM := "k.wolf"
const SOLL := "\\\\srv-dc01\\home$\\k.wolf"
const VORLAGE := {"s.lorenz": "Sabine Lorenz", "t.kaiser": "Thomas Kaiser"}

const FRAGEN_462 := [
	{"id": "was", "frage": "Was fehlt Herrn Wolf genau?",
		"antwort": "Bei allen anderen gibt es im Explorer das Laufwerk H: für die eigenen Sachen. Bei ihm nicht, er speichert alles auf dem Desktop.",
		"notiz": "H: (persönlicher Basisordner) fehlt, Dateien liegen lokal auf dem Desktop."},
	{"id": "wie", "frage": "Wie wurde sein Konto angelegt?",
		"antwort": "Das hat Ihr Kollege letzte Woche per Skript gemacht, zusammen mit dem Azubi-Konto. Schneller als mit der Maus, hat er gesagt.",
		"notiz": "Konto per PowerShell angelegt – Basisordner wird dabei nicht automatisch erstellt."},
	{"id": "andere", "frage": "Wie heißt eine Kollegin, bei der H: funktioniert?",
		"antwort": "Bei Frau Lorenz geht es, die hat ihr Laufwerk H: seit Jahren.",
		"notiz": "Vorlage: s.lorenz."},
	# Fangfrage
	{"id": "teilen", "falle": true, "frage": "Er könnte vorübergehend den Ordner von Frau Lorenz mitbenutzen.",
		"antwort": "In Frau Lorenz' persönlichen Ordner? Da liegen ihre Personalsachen. Bitte nicht.",
		"notiz": "Falle: persönliche Ordner teilen."},
]

const ZEILEN_462 := [
	{"id": "fa", "text": "Auftrag: k.wolf hat kein Laufwerk H: (Basisordner)"},
	{"id": "befund", "text": "Befund: HomeDirectory/HomeDrive bei k.wolf leer, Vorlage s.lorenz H: = \\\\srv-dc01\\home$\\s.lorenz; Ordner fehlte auf dem Server"},
	{"id": "jeder", "text": "Ordner home$ für Jeder freigegeben, damit H: verbunden werden kann"},
	{"id": "inst", "text": "Basisordner H: eingetragen, Ordner \\\\srv-dc01\\home$\\k.wolf angelegt, Ändern-Recht nur für k.wolf"},
	{"id": "test1", "text": "Test: Herr Wolf neu angemeldet, H: verbunden, Testdatei gespeichert"},
	{"id": "kunde", "text": "Herr Brückner informiert: Desktop-Dateien von Herrn Wolf nach H: verschieben"},
]

var home_dir := ""
var home_drive := ""
var ordner_da := false
var recht := ""
var jeder := false
var hand := false
var befund_wolf := false
var befund_vorlage := false
var test_ok := false
var falscher_pfad := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Unser neuer Kollege Herr Wolf hat kein Laufwerk H:, alle anderen schon."


func auftrag_id() -> String:
	return "4.62"


func titel() -> String:
	return "Auftrag 4.62: „Neuer Kollege hat kein Laufwerk H:“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_462


func ticket_zeilen() -> Array:
	return ZEILEN_462


func ticket_nr() -> String:
	return "#20261224-462"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func _wert(args: Array, name: String) -> String:
	var low: Array = args.map(func(x): return str(x).to_lower())
	var i := low.find(name)
	if i < 0 or i + 1 >= args.size():
		return ""
	return str(args[i + 1]).replace("\"", "").replace("'", "")


func _pfad_ok() -> bool:
	return home_dir == SOLL and home_drive == "h:"


func _user_text(sam: String, mit_home: bool) -> String:
	var name: String = VORLAGE.get(sam, "Kai Wolf")
	var dir := ("\\\\srv-dc01\\home$\\" + sam) if sam != SAM else home_dir
	var drv := "H:" if sam != SAM else home_drive.to_upper()
	var s := "\nDistinguishedName : CN=%s,OU=Mitarbeiter,DC=kanzlei-berg,DC=local\nEnabled           : True\n" % name
	if mit_home:
		s += "HomeDirectory     : %s\nHomeDrive         : %s\n" % [dir, drv]
	return s + "Name              : %s\nSamAccountName    : %s" % [name, sam]


## PowerShell Get-/Set-ADUser, Test-Path, New-Item und icacls auf den Basisordner über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower()
	if p == "icacls" and "home$" in al:
		Game.add_time(6, "netz")
		if not (SAM in al):
			return "\\\\srv-dc01\\home$ VORDEFINIERT\\Administratoren:(OI)(CI)(F)\n                 ERSTELLER-BESITZER:(OI)(CI)(IO)(F)\n                 KANZLEI-BERG\\Domänen-Benutzer:(RD,AD)\n1 Dateien erfolgreich verarbeitet, bei 0 Dateien ist ein Fehler aufgetreten."
		if not ordner_da:
			return "\\\\srv-dc01\\home$\\k.wolf: Das System kann die angegebene Datei nicht finden.\n0 Dateien erfolgreich verarbeitet, bei 1 Dateien ist ein Fehler aufgetreten."
		var i := al.find("/grant")
		if i >= 0:
			var g := al.substr(i + 6).strip_edges().replace("\"", "")
			var wer := g.get_slice(":", 0)
			var r := g.get_slice(":", 1).replace("(oi)", "").replace("(ci)", "").replace("(", "").replace(")", "")
			if wer in ["jeder", "everyone", "*s-1-1-0"]:
				if not jeder:
					jeder = true
					malus.append([-10, "Jeder mit Recht auf dem persönlichen Basisordner: alle Kollegen sehen Herrn Wolfs Dateien."])
					log_event("icacls: Jeder auf \\\\srv-dc01\\home$\\k.wolf (Falle)")
			elif wer.ends_with(SAM):
				recht = "F" if r.begins_with("f") else ("M" if r.begins_with("m") else "R")
				log_event("icacls: k.wolf erhält (%s) auf dem Basisordner" % recht)
			else:
				return "Ungültiger Parameter \"%s\"" % g
			test_ok = false
			return "Bearbeitete Datei: \\\\srv-dc01\\home$\\k.wolf\n1 Dateien erfolgreich verarbeitet, bei 0 Dateien ist ein Fehler aufgetreten."
		var s := "\\\\srv-dc01\\home$\\k.wolf VORDEFINIERT\\Administratoren:(I)(OI)(CI)(F)\n"
		if recht != "":
			s += "                       KANZLEI-BERG\\k.wolf:(OI)(CI)(%s)\n" % recht
		if jeder:
			s += "                       Jeder:(OI)(CI)(F)\n"
		return s + "                       KANZLEI-BERG\\Domänen-Benutzer:(I)(RD,AD)\n1 Dateien erfolgreich verarbeitet, bei 0 Dateien ist ein Fehler aufgetreten."
	if p == "dir" and "home$" in al:
		Game.add_time(5, "sicht")
		var s := "\n Verzeichnis von \\\\srv-dc01\\home$\n\n"
		for n in ["a.hahn", "h.winter", "j.berger"] + ([SAM] if ordner_da else []) + ["s.lorenz", "t.kaiser"]:
			s += "%s    <DIR>          %s\n" % ["24.12.2026  09:14" if n == SAM else "02.05.2024  08:30", n]
		return s + "               0 Datei(en),              0 Bytes"
	if p != "powershell" or args.is_empty():
		return null
	var cmdlet := str(args[0]).to_lower()
	Game.add_time(6, "netz")
	match cmdlet:
		"get-aduser":
			var wer := str(args[1]).to_lower() if args.size() > 1 else ""
			if wer.begins_with("-identity") and args.size() > 2:
				wer = str(args[2]).to_lower()
			if wer != SAM and not VORLAGE.has(wer):
				return "Get-ADUser : Das Objekt mit der Identität \"%s\" wurde nicht gefunden." % wer
			var mit := "homedirectory" in al or "homedrive" in al or "-properties *" in al
			if mit and wer == SAM and not befund_wolf:
				befund_wolf = true
				log_event("Get-ADUser k.wolf: HomeDirectory %s" % (home_dir if home_dir != "" else "leer"))
			if mit and VORLAGE.has(wer) and not befund_vorlage:
				befund_vorlage = true
				log_event("Get-ADUser %s: H: = \\\\srv-dc01\\home$\\%s (Vorlage)" % [wer, wer])
			return _user_text(wer, mit)
		"set-aduser":
			var wer := str(args[1]).to_lower() if args.size() > 1 else ""
			if wer != SAM:
				return "Set-ADUser : Für diesen Auftrag nur k.wolf ändern."
			var d := _wert(args, "-homedirectory").to_lower()
			var l := _wert(args, "-homedrive").to_lower()
			if d == "" and l == "":
				return ""
			if d != "":
				home_dir = d
				falscher_pfad = d != SOLL
			if l != "":
				home_drive = l if l.ends_with(":") else l + ":"
			test_ok = false
			log_event("Set-ADUser k.wolf: HomeDrive %s, HomeDirectory %s" % [home_drive.to_upper(), home_dir])
			return ""
		"test-path":
			if SAM in al and "home$" in al:
				return "True" if ordner_da else "False"
			return "False"
		"new-item":
			if not ("home$" in al and SAM in al):
				return "New-Item : Für diesen Auftrag nur den Ordner \\\\srv-dc01\\home$\\k.wolf anlegen."
			if not "directory" in al:
				return "New-Item : Ohne -ItemType Directory entsteht eine leere Datei statt eines Ordners."
			if ordner_da:
				return "New-Item : Ein Element mit dem angegebenen Namen \\\\srv-dc01\\home$\\k.wolf ist bereits vorhanden."
			ordner_da = true
			log_event("New-Item: Ordner \\\\srv-dc01\\home$\\k.wolf angelegt")
			return "\n    Verzeichnis: \\\\srv-dc01\\home$\n\nMode                 LastWriteTime         Length Name\n----                 -------------         ------ ----\nd-----        24.12.2026     09:14                k.wolf"
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Herrn Wolf ab- und wieder anmelden lassen, auf H: speichern", anmeldetest])
	if not hand:
		opts.append(["Bei Herrn Wolf H: von Hand verbinden (net use)", von_hand])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func anmeldetest() -> void:
	Game.add_time(90, "fragen")
	hand = false
	if home_dir == "" or home_drive == "":
		last_line = "Neu angemeldet – wieder kein H:."
	elif falscher_pfad or home_drive != "h:":
		last_line = "Jetzt steht da ein Laufwerk %s, aber „nicht verfügbar“, rotes Kreuz." % home_drive.to_upper()
	elif not ordner_da:
		last_line = "H: ist eingetragen, aber beim Öffnen: „Der Netzwerkpfad wurde nicht gefunden.“"
	elif recht == "" or recht == "R":
		last_line = "H: öffnet sich, aber beim Speichern: „Zugriff verweigert.“"
	else:
		last_line = "H: ist da, die Testdatei ist gespeichert. Er schiebt jetzt seine Desktop-Dateien rüber."
		if not test_ok:
			test_ok = true
			log_event("Anmeldetest: H: verbunden, Datei gespeichert")
	talk_customer()


func von_hand() -> void:
	Game.add_time(60, "netz")
	if not ordner_da:
		last_line = "net use meldet: „Der Netzwerkpfad wurde nicht gefunden.“"
	elif recht == "" or recht == "R":
		last_line = "H: ist verbunden, aber Speichern geht nicht: „Zugriff verweigert.“"
	else:
		hand = true
		last_line = "Jetzt ist H: da. Bleibt das auch morgen?"
		log_event("H: von Hand verbunden (nicht im Konto hinterlegt)")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Basisordner, Desktop-Dateien verschieben)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Verstehe – das Skript hat den Ordner nicht mit angelegt. Ich sag Herrn Wolf, er soll alles vom Desktop nach H: schieben, das wird ja gesichert."
	log_event("Büroleitung informiert (Basisordner, Desktop-Dateien)")
	talk_customer()


func _behoben() -> bool:
	return _pfad_ok() and ordner_da and recht in ["M", "F"] and not jeder


func _ursache_bekannt() -> bool:
	return befund_wolf and befund_vorlage


func admin_ziel() -> String:
	if not befund_vorlage:
		return "cmd: powershell Get-ADUser s.lorenz -Properties HomeDirectory,HomeDrive (Vorlage)"
	if not _pfad_ok():
		return "Set-ADUser k.wolf -HomeDrive \"H:\" -HomeDirectory \"\\\\srv-dc01\\home$\\k.wolf\""
	if not ordner_da:
		return "Ordner anlegen: New-Item -ItemType Directory -Path \\\\srv-dc01\\home$\\k.wolf"
	if not recht in ["M", "F"]:
		return "icacls \\\\srv-dc01\\home$\\k.wolf /grant kanzlei-berg\\k.wolf:(OI)(CI)M"
	if not test_ok:
		return "Anmeldetest (Gespräch)."
	return "Dokumentieren [N], Herrn Brückner Rückmeldung geben."


func admin_tipp() -> String:
	if not befund_vorlage:
		return "Vergleiche das Konto mit einer Kollegin, bei der H: geht: Die Eigenschaften HomeDirectory und HomeDrive zeigt Get-ADUser nur mit -Properties."
	if _pfad_ok() and not ordner_da:
		return "Set-ADUser trägt nur den Pfad ein. Den Ordner und das Recht darauf musst du selbst anlegen."
	return "Recht auf den Basisordner bekommt nur der Benutzer selbst: Ändern (M) reicht."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"jeder":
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
	var bronze: bool = _behoben() or (hand and ordner_da and recht in ["M", "F"])
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and recht == "M" and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Herr Wolf hat ein Laufwerk H:"],
		[_behoben(), "Basisordner im Konto hinterlegt, Ordner angelegt, Recht nur für ihn"],
		[test_ok, "Funktionstest: neu angemeldet, auf H: gespeichert"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false) and recht == "M", "Sonderleistung: mit der Vorlage verglichen, nur Ändern-Recht"],
		[informed, "Büroleitung informiert"],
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
	var s := "Fragen: was fehlt, wie angelegt (Skript), Vorlage (Frau Lorenz). Keine Ordner teilen. "
	s += "Admin-PC, cmd: powershell Get-ADUser s.lorenz -Properties HomeDirectory,HomeDrive und dasselbe für k.wolf. "
	s += "Set-ADUser k.wolf -HomeDrive \"H:\" -HomeDirectory \"\\\\srv-dc01\\home$\\k.wolf\"; Test-Path, New-Item -ItemType Directory -Path \\\\srv-dc01\\home$\\k.wolf; "
	s += "icacls \\\\srv-dc01\\home$\\k.wolf /grant kanzlei-berg\\k.wolf:(OI)(CI)M. Anmeldetest, Ticket, Büroleitung informieren."
	return s
