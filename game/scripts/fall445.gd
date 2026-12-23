class_name Fall445
extends FallAdmin
## Auftrag 4.45: „Aushilfe soll sich nur am Empfangs-PC anmelden dürfen“ – Die Kanzlei Berg hat für drei Monate eine
## Aushilfe am Empfang (Konto n.kurz, schon angelegt). Wegen der Mandantenakten soll sie sich nur am Empfangs-PC
## PC-EMPFANG-01 anmelden können. Methode: am Admin-PC `powershell Get-ADUser n.kurz -Properties LogonWorkstations`
## bzw. `net user n.kurz /domain` (Arbeitsstationen zugelassen: Alle), `Set-ADUser n.kurz -LogonWorkstations
## PC-EMPFANG-01` (NetBIOS-Name, kein FQDN), Test: `runas /user:kanzlei-berg\n.kurz cmd` am Admin-PC wird abgewiesen
## (1329), Anmeldung am Empfangs-PC (Rückfrage am Telefon) klappt. Fallen: FQDN eintragen (Anmeldung am Empfang
## scheitert), Konto der Kollegin teilen (Fangfrage), Konto deaktivieren. Fehlerbild: adm-anmeldearbeitsstation.
## Keine Koordinaten.

const SAM := "n.kurz"
const PC := "PC-EMPFANG-01"

const FRAGEN_445 := [
	{"id": "was", "frage": "Was genau soll eingeschränkt werden?",
		"antwort": "Frau Kurz hilft drei Monate am Empfang aus. Sie soll sich nur am Empfangs-PC anmelden können, nirgends sonst – wegen der Mandantenakten.",
		"notiz": "n.kurz: Anmeldung nur an PC-EMPFANG-01."},
	{"id": "pc", "frage": "Wie heißt der Empfangs-PC genau?",
		"antwort": "Auf dem Aufkleber steht PC-EMPFANG-01.",
		"notiz": "Computername PC-EMPFANG-01 (NetBIOS-Name)."},
	{"id": "test", "frage": "Ist Frau Kurz gerade da, damit wir die Anmeldung testen können?",
		"antwort": "Ja, sie sitzt vorne. Sagen Sie Bescheid, dann probiert sie es.",
		"notiz": "Anmeldetest am Empfang telefonisch möglich."},
	# Fangfrage
	{"id": "teilen", "falle": true, "frage": "Sie könnte doch einfach mit dem Konto von Frau Lorenz arbeiten.",
		"antwort": "Dann sieht man ja nicht mehr, wer was gemacht hat. Das wollte unser Datenschutzbeauftragter gerade nicht.",
		"notiz": "Falle: geteilte Konten – keine Nachvollziehbarkeit."},
]

const ZEILEN_445 := [
	{"id": "fa", "text": "Anfrage: Konto n.kurz (Aushilfe) nur am Empfangs-PC PC-EMPFANG-01 anmelden"},
	{"id": "befund", "text": "Befund: n.kurz – Arbeitsstationen zugelassen: Alle"},
	{"id": "aus", "text": "Konto n.kurz deaktiviert"},
	{"id": "inst", "text": "Anmeldearbeitsstationen für n.kurz auf PC-EMPFANG-01 beschränkt (Set-ADUser -LogonWorkstations)"},
	{"id": "test1", "text": "Test: runas am Admin-PC abgewiesen, Anmeldung am Empfangs-PC erfolgreich"},
	{"id": "kunde", "text": "Herr Brückner informiert: Frau Kurz meldet sich nur am Empfang an"},
]

var stationen := ""            ## LogonWorkstations, "" = alle
var befund := false
var runas_gesperrt := false    ## Test am Admin-PC: abgewiesen
var empfang_ok := false        ## Anmeldung am Empfang nach der Änderung erfolgreich
var empfang_fehler := false
var deaktiviert := false


func _init() -> void:
	last_line = "Guten Tag, Brückner, Kanzlei Berg. Unsere Aushilfe soll sich nur am Empfangs-PC anmelden können. Geht das?"


func auftrag_id() -> String:
	return "4.45"


func titel() -> String:
	return "Auftrag 4.45: „Aushilfe soll sich nur am Empfangs-PC anmelden dürfen“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_445


func ticket_zeilen() -> Array:
	return ZEILEN_445


func ticket_nr() -> String:
	return "#20261223-445"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	d.benutzer.append(Kundendomaene._b("Nina", "Kurz", SAM, Kundendomaene.OU_MA, ["Alle Mitarbeiter", "Sekretariat"], "Aushilfe Empfang (bis 31.03.)"))
	return d


func ad_geaendert(art: String, sam: String, _detail: String) -> void:
	if sam == SAM and art == "Konto deaktiviert":
		deaktiviert = true


func _liste() -> Array:
	var r: Array = []
	for s in stationen.split(",", false):
		r.append(s.strip_edges().to_upper())
	return r


func _erlaubt(pc: String) -> bool:
	if deaktiviert:
		return false
	return stationen == "" or pc.to_upper() in _liste()


## Get-/Set-ADUser, net user und runas über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var a := " ".join(args)
	var al := a.to_lower()
	match prog.to_lower():
		"powershell":
			if al.begins_with("get-aduser") and SAM in al:
				Game.add_time(5)
				if stationen == "" and "logonworkstations" in al and not befund:
					befund = true
					log_event("Get-ADUser n.kurz: LogonWorkstations leer (alle)")
				return "\nDistinguishedName  : CN=Nina Kurz,OU=Mitarbeiter,DC=kanzlei-berg,DC=local\nEnabled            : %s\nLogonWorkstations  : %s\nName               : Nina Kurz\nSamAccountName     : n.kurz" % ["False" if deaktiviert else "True", stationen]
			if al.begins_with("set-aduser") and SAM in al:
				var i := al.find("-logonworkstations")
				if i < 0:
					return null
				Game.add_time(8)
				var w := a.substr(i + 18).strip_edges().replace("\"", "").replace("'", "").get_slice(" ", 0)
				if w.to_lower() == "$null":
					w = ""
				stationen = w.to_upper()
				empfang_ok = false
				runas_gesperrt = false
				log_event("Set-ADUser n.kurz -LogonWorkstations %s" % (w if w != "" else "(alle)"))
				return ""
			return null
		"net":
			if al.begins_with("user " + SAM):
				Game.add_time(4)
				if not "/domain" in al:
					return "Der Benutzername konnte nicht gefunden werden.\n\n(Lokales Konto – für Domänenkonten: net user n.kurz /domain)"
				if stationen == "" and not befund:
					befund = true
					log_event("net user n.kurz /domain: Arbeitsstationen zugelassen: Alle")
				return "Die Anforderung wird auf einem Domänencontroller für die Domäne kanzlei-berg.local ausgeführt.\n\nBenutzername                    n.kurz\nVollständiger Name              Nina Kurz\nBeschreibung                    Aushilfe Empfang (bis 31.03.)\nKonto aktiv                     %s\nArbeitsstationen zugelassen     %s\nLokale Gruppenmitgliedschaften\nGlobale Gruppenmitgliedschaften *Alle Mitarbeiter     *Sekretariat\nDer Befehl wurde erfolgreich ausgeführt." % ["Nein" if deaktiviert else "Ja", "Alle" if stationen == "" else stationen]
			return null
		"runas":
			if not SAM in al:
				return null
			Game.add_time(20)
			if _erlaubt("ADMIN-PC"):
				return "Geben Sie das Kennwort für \"kanzlei-berg\\n.kurz\" ein:\n%s wird als Benutzer \"kanzlei-berg\\n.kurz\" gestartet...\n(Die Anmeldung an diesem PC ist möglich.)" % (str(args[args.size() - 1]) if args.size() > 1 else "cmd")
			if stationen != "" and not runas_gesperrt:
				runas_gesperrt = true
				log_event("runas n.kurz am Admin-PC: 1329 abgewiesen")
			return "Geben Sie das Kennwort für \"kanzlei-berg\\n.kurz\" ein:\nRUNAS-FEHLER: cmd konnte nicht ausgeführt werden\n1329: Der Benutzer darf sich an diesem Computer nicht anmelden."
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Kurz bitten, sich am Empfangs-PC anzumelden", anmeldung_empfang])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func anmeldung_empfang() -> void:
	Game.add_time(90, "fragen")
	if _erlaubt(PC):
		last_line = "Frau Kurz sagt: Angemeldet, Desktop ist da."
		if stationen != "" and not empfang_ok:
			empfang_ok = true
			log_event("Anmeldetest n.kurz an PC-EMPFANG-01: erfolgreich")
	else:
		last_line = "Frau Kurz sagt: „Ihr Konto ist so konfiguriert, dass Sie diesen Computer nicht verwenden dürfen.“ Hm."
		if not empfang_fehler:
			empfang_fehler = true
			log_event("Anmeldetest n.kurz an PC-EMPFANG-01: abgewiesen (%s)" % stationen)
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (nur am Empfang)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Prima. Und wenn sie mal am anderen PC aushelfen muss, rufe ich Sie an."
	log_event("Kunde informiert (Anmeldung nur am Empfang)")
	talk_customer()


func _behoben() -> bool:
	return not deaktiviert and _liste() == [PC]


func _ursache_bekannt() -> bool:
	return befund


func admin_ziel() -> String:
	if not befund and stationen == "":
		return "cmd: net user n.kurz /domain – wo darf sie sich anmelden?"
	if not _behoben():
		return "powershell Set-ADUser n.kurz -LogonWorkstations PC-EMPFANG-01"
	if not runas_gesperrt:
		return "Test am Admin-PC: runas /user:kanzlei-berg\\n.kurz cmd"
	if not empfang_ok:
		return "Herrn Brückner: Frau Kurz am Empfangs-PC anmelden lassen."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not _behoben():
		return "Das Kontoattribut „Anmelden an“ (LogonWorkstations) nimmt Computernamen ohne Domänenteil, mehrere mit Komma."
	return "Beide Seiten testen: woanders abgewiesen, am Empfang erfolgreich."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"aus":
			return deaktiviert
		"inst":
			return _behoben()
		"test1":
			return runas_gesperrt and empfang_ok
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
	var bronze: bool = stationen != "" and not deaktiviert
	var silver: bool = _behoben() and runas_gesperrt and empfang_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Anmeldung von n.kurz eingeschränkt"],
		[_behoben(), "Genau PC-EMPFANG-01 (NetBIOS-Name), Konto aktiv"],
		[runas_gesperrt and empfang_ok, "Funktionstest: woanders abgewiesen, am Empfang angemeldet"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Änderung und Test dokumentiert, keine falschen Angaben"],
		[befund and doc.get("befund", false), "Sonderleistung: alter Zustand belegt"],
		[informed, "Herr Brückner informiert"],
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
	var s := "Fragen: was soll eingeschränkt werden, genauer PC-Name (PC-EMPFANG-01), ist Frau Kurz zum Testen da. Kein geteiltes Konto. "
	s += "Admin-PC, cmd: net user n.kurz /domain (Arbeitsstationen zugelassen: Alle). powershell Set-ADUser n.kurz -LogonWorkstations PC-EMPFANG-01 (ohne Domänenteil). "
	s += "Test: runas /user:kanzlei-berg\\n.kurz cmd am Admin-PC – 1329; Frau Kurz meldet sich am Empfang an. Ticket, Herrn Brückner informieren."
	return s
