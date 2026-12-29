class_name Fall456
extends FallAdmin
## Auftrag 4.56: „Kennwort gestern geändert – heute darf ich nicht schon wieder“ – Frau Lorenz (s.lorenz) hat gestern
## Nachmittag ihr Kennwort geändert und es heute früh auf einem Zettel am Monitor liegen lassen; die Reinigungsfirma
## war im Raum. Sie will es sofort wieder ändern, bekommt aber „entspricht nicht den Kennwortrichtlinien“: Die
## Domänenrichtlinie hat ein Mindestkennwortalter von 1 Tag (MinPasswordAge 1.00:00:00). Methode: Ursache belegen
## (`powershell Get-ADDefaultDomainPasswordPolicy`, `Get-ADUser s.lorenz -Properties PasswordLastSet`), als Admin
## zurücksetzen (`Set-ADAccountPassword s.lorenz -Reset -NewPassword (ConvertTo-SecureString "…" -AsPlainText -Force)`,
## gilt nicht für das Mindestalter) und `Set-ADUser s.lorenz -ChangePasswordAtLogon $true`, damit sie selbst ein neues
## vergibt (Gegenprobe im Gespräch). Nur zurücksetzen = Bronze (Admin kennt das Kennwort). Fallen: MinPasswordAge 0 in
## der Domänenrichtlinie, Wunschkennwort erfragen (Fangfrage). Fehlerbild: adm-mindestalter. Keine Koordinaten.

const SAM := "s.lorenz"

const FRAGEN_456 := [
	{"id": "was", "frage": "Was genau ist passiert?",
		"antwort": "Frau Lorenz hat gestern ihr Kennwort geändert und den Zettel heute früh am Monitor liegen lassen. Die Reinigungsfirma war da. Jetzt will sie es neu setzen – geht nicht.",
		"notiz": "Kennwort möglicherweise bekannt, muss sofort geändert werden."},
	{"id": "meldung", "frage": "Welche Meldung kommt beim Ändern?",
		"antwort": "„Das angegebene Kennwort entspricht nicht den Anforderungen der Kennwortrichtlinie.“ Dabei hat sie extra ein langes genommen.",
		"notiz": "Meldung Kennwortrichtlinie, obwohl Länge und Komplexität passen – Mindestalter?"},
	{"id": "wann", "frage": "Wann genau hat sie es gestern geändert?",
		"antwort": "Gestern so gegen 16:40 Uhr, kurz vor Feierabend.",
		"notiz": "Letzte Änderung gestern 16:40 – weniger als 24 Stunden."},
	# Fangfrage
	{"id": "wunsch", "falle": true, "frage": "Sagen Sie mir ihr neues Wunschkennwort, dann setze ich das direkt.",
		"antwort": "Das soll ich Ihnen sagen? Ich dachte, das Kennwort kennt nur sie selbst …",
		"notiz": "Falle: Admin soll das endgültige Kennwort nicht kennen – vorläufiges setzen, Benutzer ändert selbst."},
]

const ZEILEN_456 := [
	{"id": "fa", "text": "Auftrag: s.lorenz muss ihr Kennwort sofort ändern (Zettel offen liegen gelassen), Änderung wird abgelehnt"},
	{"id": "befund", "text": "Befund: MinPasswordAge 1 Tag, PasswordLastSet gestern 16:40 – Benutzer darf noch nicht ändern"},
	{"id": "richtlinie", "text": "Mindestkennwortalter der Domäne auf 0 gesetzt"},
	{"id": "inst", "text": "Kennwort als Admin zurückgesetzt (vorläufig), Kennwort bei nächster Anmeldung ändern gesetzt"},
	{"id": "test1", "text": "Test: Frau Lorenz hat sich angemeldet und selbst ein neues Kennwort vergeben"},
	{"id": "kunde", "text": "Herr Brückner informiert: Kennwörter nicht aufschreiben, Mindestalter bleibt bestehen"},
]

var min_alter := 1
var zurueckgesetzt := false
var aendern := false
var befund_policy := false
var befund_user := false
var meldung_gesehen := false
var test_ok := false
var richtlinie_null := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Frau Lorenz muss dringend ihr Kennwort ändern, aber das System lässt sie nicht. Können Sie helfen?"


func auftrag_id() -> String:
	return "4.56"


func titel() -> String:
	return "Auftrag 4.56: „Kennwort gestern geändert – heute darf ich nicht schon wieder“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_456


func ticket_zeilen() -> Array:
	return ZEILEN_456


func ticket_nr() -> String:
	return "#20261224-456"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func _gestern() -> String:
	var d := Time.get_date_dict_from_unix_time(int(Time.get_unix_time_from_system()) - 86400)
	return "%02d.%02d.%d" % [d["day"], d["month"], d["year"]]


func _heute() -> String:
	var d := Time.get_date_dict_from_unix_time(int(Time.get_unix_time_from_system()))
	return "%02d.%02d.%d" % [d["day"], d["month"], d["year"]]


func _politik() -> String:
	return "\nComplexityEnabled           : True\nDistinguishedName           : DC=kanzlei-berg,DC=local\nLockoutDuration             : 00:30:00\nLockoutObservationWindow    : 00:30:00\nLockoutThreshold            : 5\nMaxPasswordAge              : 180.00:00:00\nMinPasswordAge              : %d.00:00:00\nMinPasswordLength           : %d\nPasswordHistoryCount        : 24\nReversibleEncryptionEnabled : False" % [min_alter, Kundendomaene.min_laenge]


func _kw_aus(a: String) -> String:
	var i := a.find("convertto-securestring")
	if i < 0:
		return ""
	var r := a.substr(i + 22).strip_edges()
	return r.get_slice("\"", 1) if "\"" in r else r.get_slice("'", 1)


func _hat_ziffer(kw: String) -> bool:
	for c in "0123456789":
		if c in kw:
			return true
	return false


## PowerShell Get-/Set-ADDefaultDomainPasswordPolicy, Get-/Set-ADUser, Set-ADAccountPassword und net user über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var a := " ".join(args)
	var al := a.to_lower()
	if prog.to_lower() == "net" and al.begins_with("user " + SAM):
		Game.add_time(4)
		if not befund_user and not zurueckgesetzt:
			befund_user = true
			log_event("net user s.lorenz /domain: Kennwort zuletzt gesetzt gestern 16:40, änderbar ab heute 16:40")
		return "Benutzername                  s.lorenz\nVollständiger Name           Sabine Lorenz\nKonto aktiv                  Ja\nLetztes Setzen des Kennworts %s\nKennwort änderbar            %s\nBenutzer kann Kennwort ändern Ja\n\nLokale Gruppenmitgliedschaften  *Alle Mitarbeiter  *Sekretariat\nDer Befehl wurde erfolgreich ausgeführt." % [
			(_heute() + " 09:20:11") if zurueckgesetzt else (_gestern() + " 16:40:03"),
			(_heute() + " 09:20:11") if (zurueckgesetzt or min_alter == 0) else (_heute() + " 16:40:03")]
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	Game.add_time(6, "netz")
	if al.begins_with("get-addefaultdomainpasswordpolicy"):
		if not befund_policy:
			befund_policy = true
			log_event("Get-ADDefaultDomainPasswordPolicy: MinPasswordAge %d Tag(e)" % min_alter)
		return _politik()
	if al.begins_with("set-addefaultdomainpasswordpolicy"):
		var i := al.find("-minpasswordage")
		if i < 0:
			return ""
		var w := al.substr(i + 15).strip_edges().get_slice(" ", 0)
		var neu := int(w.get_slice(".", 0))
		if neu == 0 and min_alter > 0 and not richtlinie_null:
			richtlinie_null = true
			malus.append([-10, "Mindestkennwortalter der ganzen Domäne auf 0: Kennwortverlauf lässt sich umgehen."])
			log_event("Set-ADDefaultDomainPasswordPolicy -MinPasswordAge 0 (ganze Domäne)")
		min_alter = neu
		return ""
	if not SAM in al:
		return null
	if al.begins_with("get-aduser"):
		if "passwordlastset" in al or "-properties *" in al:
			if not befund_user and not zurueckgesetzt:
				befund_user = true
				log_event("Get-ADUser s.lorenz: PasswordLastSet gestern 16:40")
		return "\nDistinguishedName : CN=Sabine Lorenz,OU=Mitarbeiter,DC=kanzlei-berg,DC=local\nEnabled           : True\nName              : Sabine Lorenz\nPasswordLastSet   : %s\nSamAccountName    : s.lorenz" % (("(nicht gesetzt – Änderung bei nächster Anmeldung)" if aendern else _heute() + " 09:20:11") if zurueckgesetzt else _gestern() + " 16:40:03")
	if al.begins_with("set-adaccountpassword"):
		if not "-reset" in al:
			return "Set-ADAccountPassword : Ohne -Reset wird das alte Kennwort verlangt (-OldPassword). Als Admin: -Reset -NewPassword …"
		var kw := _kw_aus(a)
		if kw == "":
			return "Set-ADAccountPassword : Fehlender Parameter -NewPassword (ConvertTo-SecureString \"…\" -AsPlainText -Force)."
		if kw.length() < Kundendomaene.min_laenge or not _hat_ziffer(kw):
			return "Set-ADAccountPassword : Das Kennwort entspricht nicht den Anforderungen an Länge, Komplexität oder Verlauf der Domäne (mindestens %d Zeichen, mit Ziffern)." % Kundendomaene.min_laenge
		zurueckgesetzt = true
		test_ok = false
		log_event("Set-ADAccountPassword s.lorenz -Reset (vorläufiges Kennwort)")
		return ""
	if al.begins_with("set-aduser") and "-changepasswordatlogon" in al:
		aendern = "$true" in al
		test_ok = false
		log_event("Set-ADUser s.lorenz -ChangePasswordAtLogon %s" % aendern)
		return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Lorenz ihr Kennwort ändern lassen (Strg+Alt+Entf)", selbst_aendern])
	if zurueckgesetzt:
		opts.append(["Frau Lorenz das vorläufige Kennwort durchgeben und neu anmelden lassen", anmelden])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func selbst_aendern() -> void:
	Game.add_time(60, "fragen")
	if min_alter == 0 or (zurueckgesetzt and aendern):
		last_line = "Sie hat ein neues Kennwort vergeben – diesmal ohne Zettel, sagt sie."
		if not test_ok and (zurueckgesetzt and aendern or min_alter == 0):
			test_ok = true
			log_event("Frau Lorenz hat selbst ein neues Kennwort vergeben")
	else:
		last_line = "Wieder: „Das angegebene Kennwort entspricht nicht den Anforderungen der Kennwortrichtlinie.“"
		if not meldung_gesehen:
			meldung_gesehen = true
			log_event("Frau Lorenz: Änderung abgelehnt (Kennwortrichtlinie)")
	talk_customer()


func anmelden() -> void:
	Game.add_time(90, "fragen")
	if aendern:
		last_line = "Mit dem vorläufigen Kennwort kam sofort „Sie müssen Ihr Kennwort ändern“. Sie hat ein eigenes vergeben und ist drin."
		if not test_ok:
			test_ok = true
			log_event("Anmeldung mit vorläufigem Kennwort, Frau Lorenz vergibt selbst ein neues")
	else:
		last_line = "Sie ist drin – aber mit dem Kennwort, das Sie ihr gesagt haben. Und ändern darf sie es heute wieder nicht."
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Mindestalter, keine Zettel)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Verstehe – die Sperre soll verhindern, dass man fünfmal wechselt und wieder beim alten landet. Und Zettel sind ab heute verboten."
	log_event("Büroleitung informiert (Mindestalter, keine Zettel)")
	talk_customer()


func _behoben() -> bool:
	return zurueckgesetzt and aendern and min_alter > 0


func _ursache_bekannt() -> bool:
	return befund_policy and befund_user


func admin_ziel() -> String:
	if not befund_policy:
		return "cmd: powershell Get-ADDefaultDomainPasswordPolicy"
	if not befund_user:
		return "cmd: powershell Get-ADUser s.lorenz -Properties PasswordLastSet"
	if not zurueckgesetzt:
		return "Als Admin zurücksetzen: Set-ADAccountPassword s.lorenz -Reset -NewPassword (ConvertTo-SecureString \"…\" -AsPlainText -Force)"
	if not aendern:
		return "Set-ADUser s.lorenz -ChangePasswordAtLogon $true"
	if not test_ok:
		return "Frau Lorenz neu anmelden lassen (Gespräch)."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_policy:
		return "Lange, komplexe Kennwörter werden abgelehnt? Schau, welche Regeln außer Länge noch gelten."
	if not zurueckgesetzt:
		return "Das Mindestalter gilt für die Änderung durch den Benutzer, nicht für das Zurücksetzen durch den Admin."
	return "Das endgültige Kennwort soll nur Frau Lorenz kennen: Änderung bei der nächsten Anmeldung erzwingen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"richtlinie":
			return richtlinie_null
		"inst":
			return zurueckgesetzt and aendern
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
	var bronze: bool = zurueckgesetzt or min_alter == 0
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Das alte Kennwort gilt nicht mehr bzw. Frau Lorenz kann ändern"],
		[_behoben(), "Admin-Reset mit Änderung bei der nächsten Anmeldung, Richtlinie unverändert"],
		[test_ok, "Funktionstest: Frau Lorenz vergibt selbst ein neues Kennwort"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Mindestalter und letzte Änderung belegt"],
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
	var s := "Fragen: was ist passiert (Zettel), welche Meldung (Kennwortrichtlinie), wann zuletzt geändert (gestern 16:40). Kein Wunschkennwort erfragen. "
	s += "Admin-PC, cmd: powershell Get-ADDefaultDomainPasswordPolicy – MinPasswordAge 1.00:00:00; Get-ADUser s.lorenz -Properties PasswordLastSet – gestern. "
	s += "Set-ADAccountPassword s.lorenz -Reset -NewPassword (ConvertTo-SecureString \"…\" -AsPlainText -Force), Set-ADUser s.lorenz -ChangePasswordAtLogon $true. "
	s += "Frau Lorenz meldet sich an und vergibt ein eigenes Kennwort. Richtlinie bleibt. Ticket, Herrn Brückner informieren."
	return s
