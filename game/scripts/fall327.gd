class_name Fall327
extends FallAdmin
## Auftrag 3.27: „Konto von Jonas wird jeden Morgen gesperrt“ – interner Auftrag: Azubi Jonas hat letzte Woche sein
## Kennwort geändert. Seitdem ist sein Konto jeden Morgen gesperrt. Ursache: In der Anmeldeinformationsverwaltung
## des Werkstatt-PCs (Werkbank 2) liegt für fs01 noch das alte Kennwort; beim Start verbindet Fenster OS das
## Laufwerk S: (\\fs01\scans) damit und erzeugt Fehlversuche, bis die Sperrschwelle (5) erreicht ist. Methode:
## `net use` / Verbinden (Systemfehler 1909 gesperrt bzw. 86 falsches Kennwort), `cmdkey /list` (Domain:target=fs01),
## `cmdkey /delete:fs01`, Konto entsperren (`powershell Unlock-ADAccount jonas`), Laufwerk neu verbinden, Neustart als
## Test (kein Fehlversuch, `Get-ADUser jonas -Properties LockedOut` False). Fallen: nur entsperren (morgen wieder
## gesperrt), Sperrschwelle abschalten (`net accounts /lockoutthreshold:0 /domain`). Fehlerbild: os-gespeicherte-
## anmeldedaten. Koordinaten: Werkstatt-PC auf Werkbank 2.

const SCHWELLE := 5

const FRAGEN_327 := [
	{"id": "was", "frage": "Was passiert genau morgens?",
		"antwort": "Jonas kommt rein, will scannen und das Konto ist gesperrt. Ich entsperre es, am nächsten Morgen dasselbe.",
		"notiz": "Konto jonas jeden Morgen gesperrt – Fehlversuche kommen von irgendwo automatisch."},
	{"id": "kennwort", "frage": "Hat Jonas kürzlich sein Kennwort geändert?",
		"antwort": "Ja, letzte Woche, die 90 Tage waren um. Seitdem geht das so.",
		"notiz": "Kennwortwechsel letzte Woche: irgendwo ist noch das alte Kennwort gespeichert."},
	{"id": "wo", "frage": "An welchem PC meldet er sich morgens an?",
		"antwort": "Immer hier an Werkbank 2. Da ist auch das Scan-Laufwerk S: verbunden.",
		"notiz": "Werkstatt-PC WB2 mit Laufwerk S: (\\\\fs01\\scans)."},
	# Fangfrage
	{"id": "schwelle", "falle": true, "frage": "Ich schalte die Kontosperre einfach ab, dann ist Ruhe.",
		"antwort": "Abschalten? Dann kann doch jeder beliebig oft Kennwörter durchprobieren. Nee.",
		"notiz": "Falle: Sperrschwelle abschalten öffnet Kennwort-Raten."},
]

const ZEILEN_327 := [
	{"id": "fa", "text": "Auftrag: Konto jonas seit Kennwortwechsel jeden Morgen gesperrt"},
	{"id": "befund", "text": "Befund: cmdkey /list – Domain:target=fs01 mit altem Kennwort, Laufwerk S: verbindet sich beim Start"},
	{"id": "schwelle", "text": "Kontosperrschwelle auf 0 gesetzt"},
	{"id": "inst", "text": "Gespeicherte Anmeldeinformation fs01 gelöscht, Konto entsperrt, S: neu verbunden"},
	{"id": "test1", "text": "Test nach Neustart: kein Fehlversuch, LockedOut False, S: verbunden"},
	{"id": "kunde", "text": "Meister informiert: nach Kennwortwechsel gespeicherte Anmeldeinformationen prüfen"},
]

var cred_alt := true          ## Domain:target=fs01 mit altem Kennwort gespeichert
var gesperrt := true
var fehlversuche := 5
var schwelle := SCHWELLE
var s_ok := false             ## Laufwerk S: verbunden
var befund_cmdkey := false
var befund_fehler := false
var neustart_test := false
var test_ok := false


func _init() -> void:
	last_line = "Moin! Jonas sein Konto ist schon wieder gesperrt. Jeden Morgen dasselbe – findest du raus, warum?"


func auftrag_id() -> String:
	return "3.27"


func titel() -> String:
	return "Auftrag 3.27: „Konto von Jonas wird jeden Morgen gesperrt“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_327


func ticket_zeilen() -> Array:
	return ZEILEN_327


func ticket_nr() -> String:
	return "#20261223-327"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat das Konto von Jonas schon dreimal entsperrt.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "jonas"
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



func _fehlversuch(n: int) -> void:
	if schwelle == 0:
		return
	fehlversuche += n
	if fehlversuche >= schwelle and not gesperrt:
		gesperrt = true
		log_event("Konto jonas gesperrt (%d Fehlversuche)" % fehlversuche)


## Verbindet S: wie beim Start oder per net use. Liefert "" oder den Fehlertext.
func _verbinden() -> String:
	if gesperrt:
		s_ok = false
		return "Systemfehler 1909 aufgetreten.\n\nDas referenzierte Konto ist zurzeit gesperrt und kann nicht verwendet werden."
	if cred_alt:
		s_ok = false
		_fehlversuch(1)
		return "Systemfehler 86 aufgetreten.\n\nDas angegebene Netzwerkkennwort ist falsch."
	s_ok = true
	return ""


func on_os_started() -> void:
	super()
	if cred_alt:
		_fehlversuch(3)    # Wiederverbinden beim Anmelden, Explorer, Scan-Ordner
		s_ok = false
		log_event("Start: S: mit gespeichertem alten Kennwort verbunden – Fehlversuche %d" % fehlversuche)
	elif not gesperrt:
		s_ok = true
		if not neustart_test:
			neustart_test = true
			log_event("Start: S: ohne Fehlversuch verbunden")


func _cmdkey_liste() -> String:
	var t := "\nAktuell gespeicherte Anmeldeinformationen:\n\n"
	if cred_alt:
		t += "    Ziel: Domain:target=fs01\n    Typ: Domänenkennwort\n    Benutzer: WERKSTATT\\jonas\n    Lokal gespeichert für diesen Computer\n\n"
	t += "    Ziel: Domain:target=drucker-wb\n    Typ: Domänenkennwort\n    Benutzer: WERKSTATT\\scan\n\n    Ziel: LegacyGeneric:target=KronDiag/lizenz\n    Typ: Generisch\n    Benutzer: werkstatt-lizenz"
	return t


## cmdkey, net use, net accounts und Get-/Unlock-ADAccount über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower()
	if p == "cmdkey":
		Game.add_time(5)
		if al.begins_with("/list"):
			if cred_alt and not befund_cmdkey:
				befund_cmdkey = true
				log_event("cmdkey /list: Domain:target=fs01 (WERKSTATT\\jonas)")
			return _cmdkey_liste()
		if al.begins_with("/delete:"):
			var ziel := al.substr(8).strip_edges().trim_prefix("domain:target=")
			if ziel == "fs01" and cred_alt:
				cred_alt = false
				test_ok = false
				log_event("cmdkey /delete:fs01")
				return "\nCMDKEY: Die Anmeldeinformationen wurden erfolgreich gelöscht."
			return "\nCMDKEY: Element wurde nicht gefunden."
		if al.begins_with("/add:"):
			return "\nCMDKEY: Für fs01 werden die Anmeldedaten des angemeldeten Benutzers verwendet – kein Eintrag nötig."
		return "Erstellt, zeigt an und löscht gespeicherte Benutzernamen und Kennwörter.\n\ncmdkey /list   ·   cmdkey /delete:Ziel   ·   cmdkey /add:Ziel /user:Name /pass"
	if p == "net" and al.begins_with("use"):
		Game.add_time(5, "netz")
		var rest := al.substr(3).strip_edges()
		if rest == "":
			return "Neue Verbindungen werden gespeichert.\n\nStatus       Lokal     Remote                    Netzwerk\n-------------------------------------------------------------------------------\n%-12s S:        \\\\fs01\\scans              Fenster-Netzwerk\nDer Befehl wurde erfolgreich ausgeführt." % ("OK" if s_ok else "Nicht verfügbar")
		if rest.begins_with("s:") and "\\\\fs01\\scans" in rest:
			if "/delete" in rest:
				return null
			var f := _verbinden()
			if f != "":
				if not befund_fehler:
					befund_fehler = true
					log_event("net use S: – %s" % f.get_slice("\n", 2))
				return f
			log_event("net use S: verbunden")
			return "Der Befehl wurde erfolgreich ausgeführt."
		return null
	if p == "net" and al.begins_with("accounts") and "/lockoutthreshold:" in al:
		var n := int(al.get_slice("/lockoutthreshold:", 1).get_slice(" ", 0))
		schwelle = n
		if n == 0:
			gesperrt = false
			malus.append([-15, "Kontosperre abgeschaltet: Kennwörter lassen sich jetzt beliebig oft durchprobieren."])
			log_event("net accounts /lockoutthreshold:0")
		return "Der Befehl wurde erfolgreich ausgeführt."
	if p == "powershell":
		if al.begins_with("unlock-adaccount") and "jonas" in al:
			Game.add_time(5)
			gesperrt = false
			fehlversuche = 0
			log_event("Unlock-ADAccount jonas")
			return ""
		if al.begins_with("get-aduser") and "jonas" in al:
			Game.add_time(5)
			if neustart_test and not gesperrt and not cred_alt and not test_ok:
				test_ok = true
				log_event("Test: LockedOut False nach Neustart")
			return "\nDistinguishedName : CN=Jonas Weber,OU=Werkstatt,DC=werkstatt,DC=local\nEnabled           : True\nLockedOut         : %s\nbadPwdCount       : %d\nSamAccountName    : jonas" % ["True" if gesperrt else "False", fehlversuche]
	return null


func _behoben() -> bool:
	return not cred_alt and not gesperrt and schwelle == SCHWELLE


func _ursache_bekannt() -> bool:
	return befund_cmdkey and befund_fehler


func informieren_text() -> String:
	return "Meister informieren (gespeicherte Anmeldeinformationen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der PC hat das alte Kennwort selber ausprobiert? Na toll. Gut, dass du es gefunden hast."
	log_event("Meister informiert (gespeichertes altes Kennwort)")
	talk_customer()


func admin_ziel() -> String:
	if not befund_fehler:
		return "cmd: net use S: \\\\fs01\\scans – was meldet der Server?"
	if cred_alt and not befund_cmdkey:
		return "Gespeicherte Anmeldeinformationen: cmdkey /list"
	if cred_alt:
		return "Altes Kennwort entfernen: cmdkey /delete:fs01"
	if gesperrt:
		return "Konto entsperren: powershell Unlock-ADAccount jonas"
	if not neustart_test:
		return "Test: neu starten (shutdown /r /t 0) – gibt es wieder Fehlversuche?"
	if not test_ok:
		return "Prüfen: powershell Get-ADUser jonas -Properties LockedOut"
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
	if cred_alt:
		return "Nach einem Kennwortwechsel probieren gespeicherte Anmeldeinformationen weiter das alte Kennwort – bis die Sperre greift."
	if gesperrt:
		return "Jetzt erst entsperren – vorher hätte der PC es gleich wieder gesperrt."
	return "Neustart als Test: Bleibt das Konto entsperrt?"


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_cmdkey
		"schwelle":
			return schwelle == 0
		"inst":
			return _behoben() and s_ok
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
	var bronze: bool = not gesperrt and (not cred_alt or schwelle == 0)
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Konto entsperrt und bleibt es"],
		[_behoben(), "Altes gespeichertes Kennwort entfernt, Kontosperre bleibt aktiv"],
		[test_ok, "Funktionstest: Neustart ohne Fehlversuch, LockedOut False"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Fehlermeldung und gespeicherte Anmeldeinformation belegt"],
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
	var s := "Fragen: was passiert morgens, Kennwort kürzlich geändert (ja), an welchem PC (WB2 mit S:). Sperre nicht abschalten. "
	s += "cmd: net use S: \\\\fs01\\scans – Systemfehler 1909 (gesperrt). cmdkey /list – Domain:target=fs01 mit altem Kennwort. cmdkey /delete:fs01, "
	s += "powershell Unlock-ADAccount jonas, net use S: … verbunden. Neustart: kein Fehlversuch, Get-ADUser jonas -Properties LockedOut – False. Ticket, Meister informieren."
	return s
