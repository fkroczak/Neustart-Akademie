class_name Fall485
extends FallAdmin
## Auftrag 4.85: „Neue Kollegin kann ihr Kennwort nicht selbst ändern“ – Frau Roth (m.roth) bekommt seit gestern
## „Ihr Kennwort läuft in 2 Tagen ab“, beim Ändern über Strg+Alt+Entf aber „Zugriff verweigert“. Ihr Konto wurde aus der
## Vorlage vorlage.dienst kopiert (gedacht für Dienstkonten), die „Benutzer kann Kennwort nicht ändern“ setzt; dasselbe
## gilt für j.berger. svc.scan trägt die Einstellung zu Recht. Methode über cmd: `net user m.roth /domain` („Benutzer kann
## Kennwort ändern: Nein“), `powershell Get-ADUser m.roth -Properties CannotChangePassword`, alle betroffenen Konten mit
## `Get-ADUser -Filter * -Properties CannotChangePassword | Where-Object CannotChangePassword`, `Set-ADUser <sam>
## -CannotChangePassword $false` für m.roth und j.berger; Kennwortänderung im Gespräch. Notlösungen: Kennwort als Admin
## zurücksetzen (Admin kennt es, −5) oder PasswordNeverExpires (−10), beides Bronze. Falle: svc.scan ändern (−5).
## Fehlerbild: adm-kennwort-nicht-aenderbar. Keine Koordinaten.

const FRAGEN_485 := [
	{"id": "was", "frage": "Was passiert, wenn Sie das Kennwort ändern wollen?",
		"antwort": "Strg+Alt+Entf, „Kennwort ändern“, altes und neues eingetippt – dann „Zugriff verweigert“.",
		"notiz": "Zugriff verweigert beim Ändern."},
	{"id": "seit", "frage": "Seit wann arbeiten Sie hier, wer hat Ihr Konto angelegt?",
		"antwort": "Seit sechs Wochen. Herr Kaiser hat mein Konto kopiert – „von einer Vorlage“, sagte er.",
		"notiz": "Konto aus einer Vorlage kopiert."},
	{"id": "andere", "frage": "Hat jemand anderes dasselbe Problem?",
		"antwort": "Herr Berger hat neulich auch geflucht. Der hat am selben Tag angefangen.",
		"notiz": "j.berger vermutlich auch betroffen."},
	# Fangfrage
	{"id": "wunsch", "falle": true, "frage": "Sagen Sie mir Ihr Wunschkennwort, dann setze ich es.",
		"antwort": "Das soll doch nur ich wissen, oder?",
		"notiz": "Falle: Kennwörter nie erfragen."},
]

const ZEILEN_485 := [
	{"id": "fa", "text": "Auftrag: Frau Roth kann ihr Kennwort nicht ändern (Zugriff verweigert)"},
	{"id": "befund", "text": "Befund: „Benutzer kann Kennwort nicht ändern“ aus der Vorlage vorlage.dienst, auch bei j.berger"},
	{"id": "neu", "text": "Konto m.roth gelöscht und neu angelegt"},
	{"id": "inst", "text": "Set-ADUser m.roth -CannotChangePassword $false"},
	{"id": "test1", "text": "Test: Frau Roth ändert ihr Kennwort selbst"},
	{"id": "kunde", "text": "Herr Brückner informiert: Benutzer nicht aus der Dienstkonto-Vorlage kopieren"},
]

const BETROFFEN := ["m.roth", "j.berger"]

var cannot := {"m.roth": true, "j.berger": true, "svc.scan": true, "s.lorenz": false, "t.kaiser": false}
var zurueckgesetzt := false
var nie_ab := false
var svc_geaendert := false
var befund_net := false
var befund_ad := false
var befund_liste := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Frau Roth kann ihr Kennwort nicht ändern, dabei läuft es übermorgen ab. Sie bekommt nur „Zugriff verweigert“."


func auftrag_id() -> String:
	return "4.85"


func titel() -> String:
	return "Auftrag 4.85: „Neue Kollegin kann ihr Kennwort nicht selbst ändern“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_485


func ticket_zeilen() -> Array:
	return ZEILEN_485


func ticket_nr() -> String:
	return "#20261229-485"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func _sam_in(al: String) -> String:
	for s in cannot.keys():
		if s in al:
			return s
	return ""


func _setzen(sam: String, wert: bool) -> void:
	if cannot[sam] == wert:
		return
	cannot[sam] = wert
	test_ok = false
	if sam == "svc.scan" and not svc_geaendert:
		svc_geaendert = true
		malus.append([-5, "Dienstkonto svc.scan geändert – dort ist „Kennwort nicht änderbar“ gewollt."])
		log_event("svc.scan CannotChangePassword geändert (Falle)")
	log_event("Set-ADUser %s -CannotChangePassword %s" % [sam, wert])


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	var p := prog.to_lower()
	if p == "net" and al.begins_with("user ") and "/domain" in al:
		var sam := _sam_in(al)
		if sam == "":
			return null
		Game.add_time(4, "netz")
		if sam == "m.roth":
			befund_net = true
		log_event("net user %s /domain" % sam)
		return "Benutzername                  %s\nKonto aktiv                  Ja\nKennwort läuft ab            %s\nBenutzer kann Kennwort ändern %s\n\nDer Befehl wurde erfolgreich ausgeführt." % [
			sam, "Nie" if (sam == "svc.scan" or (sam == "m.roth" and nie_ab)) else "in 2 Tagen", "Nein" if cannot[sam] else "Ja"]
	if p != "powershell" or args.is_empty():
		return null
	var cmdlet := str(args[0]).to_lower()
	if not cmdlet in ["get-aduser", "set-aduser", "set-adaccountpassword"]:
		return null
	Game.add_time(6, "netz")
	if cmdlet == "get-aduser" and "-filter" in al:
		if not "cannotchangepassword" in al:
			return "(Mit -Properties CannotChangePassword und | Where-Object CannotChangePassword filtern.)"
		befund_liste = true
		log_event("Get-ADUser -Filter * | Where-Object CannotChangePassword")
		var t := "\nSamAccountName CannotChangePassword\n-------------- --------------------\n"
		for s in cannot.keys():
			if cannot[s]:
				t += "%s %s\n" % [s.rpad(14), "True"]
		return t
	var sam := _sam_in(al)
	if sam == "":
		return null
	if cmdlet == "get-aduser":
		if sam == "m.roth" and ("cannotchangepassword" in al or "-properties *" in al):
			befund_ad = true
			log_event("Get-ADUser m.roth: CannotChangePassword %s" % cannot["m.roth"])
		var t := "\nDistinguishedName    : CN=%s,OU=Mitarbeiter,DC=kanzlei-berg,DC=local\nEnabled              : True\nSamAccountName       : %s" % [sam, sam]
		if "cannotchangepassword" in al or "-properties *" in al:
			t += "\nCannotChangePassword : %s" % ("True" if cannot[sam] else "False")
		return t
	if cmdlet == "set-aduser":
		if "-cannotchangepassword $false" in al:
			_setzen(sam, false)
			return ""
		if "-cannotchangepassword $true" in al:
			_setzen(sam, true)
			return ""
		if "-passwordneverexpires $true" in al and sam == "m.roth":
			if not nie_ab:
				nie_ab = true
				test_ok = false
				malus.append([-10, "Kennwort von Frau Roth läuft nie ab – das Problem ist nur verschoben."])
				log_event("PasswordNeverExpires für m.roth (Notlösung)")
			return ""
		return null
	if cmdlet == "set-adaccountpassword":
		if not "-reset" in al:
			return "Set-ADAccountPassword : Ohne -Reset wird das alte Kennwort verlangt."
		if sam == "m.roth" and not zurueckgesetzt:
			zurueckgesetzt = true
			test_ok = false
			malus.append([-5, "Kennwort von Frau Roth als Admin gesetzt – jetzt kennt es jemand anderes."])
			log_event("Set-ADAccountPassword m.roth -Reset (Notlösung)")
		return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Roth ändert ihr Kennwort über Strg+Alt+Entf", aendern_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func aendern_test() -> void:
	Game.add_time(60, "sicht")
	if cannot["m.roth"]:
		last_line = "Wieder „Zugriff verweigert“."
		if zurueckgesetzt:
			last_line += " Mit dem Kennwort von Ihnen komme ich zwar rein, ändern kann ich es aber immer noch nicht."
	else:
		last_line = "„Ihr Kennwort wurde geändert.“ Endlich – und das kenne nur ich."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Frau Roth ändert ihr Kennwort selbst")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Vorlage für Dienstkonten nicht für Mitarbeiter)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Herr Kaiser hat also die Dienstkonto-Vorlage erwischt. Ich sage ihm, dass er für Mitarbeiter die andere nimmt."
	log_event("Büroleitung informiert (Vorlage)")
	talk_customer()


func _behoben() -> bool:
	return not cannot["m.roth"] and not zurueckgesetzt and not nie_ab and not svc_geaendert


func _ursache_bekannt() -> bool:
	return (befund_net or befund_ad) and befund_liste


func admin_ziel() -> String:
	if not befund_net and not befund_ad:
		return "cmd: net user m.roth /domain"
	if cannot["m.roth"]:
		return "powershell Set-ADUser m.roth -CannotChangePassword $false"
	if not befund_liste:
		return "powershell Get-ADUser -Filter * -Properties CannotChangePassword | Where-Object CannotChangePassword"
	if cannot["j.berger"]:
		return "powershell Set-ADUser j.berger -CannotChangePassword $false"
	if not test_ok:
		return "Gespräch: Frau Roth ändert ihr Kennwort"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if cannot["m.roth"]:
		return "„Zugriff verweigert“ beim eigenen Kennwort: Darf der Benutzer es überhaupt ändern? net user zeigt es."
	return "Das Konto kam aus einer Vorlage. Wer wurde noch daraus kopiert? Dienstkonten wie svc.scan bleiben, wie sie sind."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return not cannot["m.roth"]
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
	var bronze: bool = not cannot["m.roth"] or zurueckgesetzt or nie_ab
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var alle: bool = not cannot["j.berger"]
	var gold: bool = silver and alle and _ursache_bekannt() and doc.get("befund", false) and asked.has("seit") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Frau Roth kommt mit dem Ablauf zurecht"],
		[_behoben(), "Einstellung korrigiert, kein Admin-Kennwort, kein Nie-Ablauf"],
		[test_ok, "Funktionstest: Kennwort selbst geändert"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[alle and befund_liste and doc.get("befund", false), "Sonderleistung: alle Konten aus der Vorlage gefunden und korrigiert"],
		[asked.has("seit"), "Herkunft des Kontos erfragt"],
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
	var s := "Fragen: was (Zugriff verweigert), seit (aus Vorlage kopiert), andere (Herr Berger). Kein Wunschkennwort. "
	s += "cmd: net user m.roth /domain (Benutzer kann Kennwort ändern: Nein), powershell Get-ADUser m.roth -Properties CannotChangePassword, "
	s += "Set-ADUser m.roth -CannotChangePassword $false, Get-ADUser -Filter * -Properties CannotChangePassword | Where-Object CannotChangePassword, "
	s += "Set-ADUser j.berger -CannotChangePassword $false (svc.scan bleibt). Kein Reset, kein Nie-Ablauf. "
	s += "Frau Roth ändert ihr Kennwort, Ticket, Herrn Brückner informieren."
	return s
