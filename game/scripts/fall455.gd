class_name Fall455
extends FallAdmin
## Auftrag 4.55: „Admin-Konten sollen 16-stellige Kennwörter haben“ – Die Cyber-Versicherung der Kanzlei Berg verlangt
## für Konten mit Admin-Rechten mindestens 16 Zeichen; für alle anderen bleibt es bei 10. Die Standard-Domänenrichtlinie
## gilt für alle Konten und kennt höchstens 14 Zeichen. Lösung: abgestufte Kennwortrichtlinie (Fine-Grained Password
## Policy, PSO) per PowerShell: `New-ADFineGrainedPasswordPolicy -Name … -Precedence … -MinPasswordLength 16
## -ComplexityEnabled $true -LockoutThreshold 5 …`, `Add-ADFineGrainedPasswordPolicySubject … -Subjects "Domänen-Admins"`,
## Kontrolle mit `Get-ADUserResultantPasswordPolicy` (Admin: PSO, Mitarbeiter: keine). Lektion: Ein PSO ersetzt alle
## Kennwort- und Sperreinstellungen; ohne -LockoutThreshold gibt es für Admins keine Kontosperre mehr. Fallen:
## Domänenrichtlinie für alle anheben, PSO an eine OU binden (geht nicht). Fehlerbild: adm-pso. Keine Koordinaten.

const GRUPPE := "domänen-admins"
const ADMIN := "adm.systemhaus"

const FRAGEN_455 := [
	{"id": "was", "frage": "Was genau verlangt die Versicherung?",
		"antwort": "Alle Konten mit Admin-Rechten: Kennwörter mit mindestens 16 Zeichen. Für die Mitarbeiter bleibt es bei unseren 10 – mehr will ich den Kolleginnen nicht zumuten.",
		"notiz": "Nur Admin-Konten (Domänen-Admins) 16 Zeichen, alle anderen weiter 10."},
	{"id": "wer", "frage": "Wer hat bei Ihnen Admin-Rechte?",
		"antwort": "Nur Ihr Systemhaus-Konto, glaube ich. Die stehen alle in der Gruppe Domänen-Admins, das haben Sie mir mal gezeigt.",
		"notiz": "Ziel: Gruppe Domänen-Admins (globale Sicherheitsgruppe)."},
	{"id": "sperre", "frage": "Soll für Admins die Kontosperre wie bei allen gelten?",
		"antwort": "Natürlich! Fünf Fehlversuche, dann gesperrt – gerade bei Admins.",
		"notiz": "Sperrschwelle 5 auch im PSO setzen."},
	# Fangfrage
	{"id": "alle", "falle": true, "frage": "Am einfachsten setze ich die Domänenrichtlinie für alle auf 14.",
		"antwort": "Für alle? Dann muss ja jede Kollegin ihr Kennwort ändern. Und 16 sind es dann trotzdem nicht.",
		"notiz": "Falle: Domänenrichtlinie wirkt auf alle und endet bei 14."},
]

const ZEILEN_455 := [
	{"id": "fa", "text": "Auftrag: Kennwörter für Admin-Konten mindestens 16 Zeichen, sonst unverändert 10"},
	{"id": "befund", "text": "Befund: Domänenrichtlinie 10 Zeichen (höchstens 14 möglich), keine abgestufte Kennwortrichtlinie vorhanden"},
	{"id": "domain", "text": "Domänen-Kennwortrichtlinie auf 14 Zeichen angehoben"},
	{"id": "inst", "text": "Abgestufte Kennwortrichtlinie (PSO) mit 16 Zeichen und Komplexität für Domänen-Admins"},
	{"id": "sperre", "text": "Im PSO Sperrschwelle 5 wie in der Domänenrichtlinie gesetzt"},
	{"id": "test1", "text": "Test: Get-ADUserResultantPasswordPolicy – adm.systemhaus mit PSO, Mitarbeiter ohne"},
	{"id": "kunde", "text": "Büroleitung informiert: gilt bei der nächsten Kennwortänderung der Admins"},
]

var psos: Dictionary = {}   ## Name -> {prec, len, komplex, sperre, subjekte []}
var befund_dom := false
var befund_pso := false
var domain_falle := false
var test_admin := false
var test_ma := false


func _init() -> void:
	last_line = "Hallo, Brückner von der Kanzlei Berg. Die Versicherung schon wieder: Admin-Konten brauchen jetzt 16-stellige Kennwörter. Geht das?"


func auftrag_id() -> String:
	return "4.55"


func titel() -> String:
	return "Auftrag 4.55: „Admin-Konten sollen 16-stellige Kennwörter haben“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_455


func ticket_zeilen() -> Array:
	return ZEILEN_455


func ticket_nr() -> String:
	return "#20261224-455"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg. Die Cyber-Versicherung verlangt strengere Admin-Kennwörter.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	return Kundendomaene.neu()


func _exit_tree() -> void:
	super()
	Kundendomaene.min_laenge = 10


func _zahl(al: String, name: String, standard: int) -> int:
	var i := al.find(name + " ")
	if i < 0:
		return standard
	return int(al.substr(i + name.length() + 1).strip_edges().get_slice(" ", 0))


func _text(al: String, name: String) -> String:
	var i := al.find(name + " ")
	if i < 0:
		return ""
	var r := al.substr(i + name.length() + 1).strip_edges()
	for q in ["\"", "'"]:
		if r.begins_with(q):
			return r.substr(1).get_slice(q, 0)
	return r.get_slice(" ", 0)


## Originalschreibweise der letzten cmd-Eingabe (Argumente kommen kleingeschrieben an).
var _roh := ""


func cmd_eingabe(eingabe: String) -> void:
	_roh = eingabe


## Wert eines Parameters in der Originalschreibweise.
func _text_roh(name: String) -> String:
	var i := _roh.to_lower().find(name + " ")
	if i < 0:
		return ""
	var r := _roh.substr(i + name.length() + 1).strip_edges()
	for q in ["\"", "'"]:
		if r.begins_with(q):
			return r.substr(1).get_slice(q, 0)
	return r.get_slice(" ", 0)


func _politik_dom() -> String:
	return "\nComplexityEnabled           : True\nDistinguishedName           : DC=kanzlei-berg,DC=local\nLockoutDuration             : 00:30:00\nLockoutThreshold            : 5\nMaxPasswordAge              : 180.00:00:00\nMinPasswordLength           : %d\nPasswordHistoryCount        : 24" % Kundendomaene.min_laenge


func _pso_text(n: String) -> String:
	var p: Dictionary = psos[n]
	return "\nName                : %s\nPrecedence          : %d\nMinPasswordLength   : %d\nComplexityEnabled   : %s\nLockoutThreshold    : %d\nPasswordHistoryCount: 24\nAppliesTo           : {%s}" % [p["name"], p["prec"], p["len"], "True" if p["komplex"] else "False", p["sperre"], ", ".join(p["subjekte"])]


## Wirksame Richtlinie eines Benutzers: PSO mit der kleinsten Rangfolge, die ihn (direkt oder über eine Gruppe) trifft.
func _resultierend(sam: String) -> Variant:
	var b = domaene.finde(sam)
	if b == null:
		return null
	var best = null
	for n in psos:
		var p: Dictionary = psos[n]
		var trifft := false
		for subj in p["subjekte"]:
			if str(subj).to_lower() == sam or str(subj) in b["gruppen"]:
				trifft = true
		if trifft and (best == null or p["prec"] < psos[best]["prec"]):
			best = n
	return best


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args)
	var cmdlet := str(args[0])
	Game.add_time(8, "netz")
	match cmdlet:
		"get-addefaultdomainpasswordpolicy":
			if not befund_dom:
				befund_dom = true
				log_event("Get-ADDefaultDomainPasswordPolicy: MinPasswordLength %d" % Kundendomaene.min_laenge)
			return _politik_dom()
		"set-addefaultdomainpasswordpolicy":
			if not "-minpasswordlength" in al:
				return ""
			var n := _zahl(al, "-minpasswordlength", 0)
			if n > 14:
				return "Set-ADDefaultDomainPasswordPolicy : Der Wert %d liegt außerhalb des gültigen Bereichs (0–14). Längere Kennwörter für einzelne Gruppen: abgestufte Kennwortrichtlinie." % n
			if n != Kundendomaene.min_laenge:
				Kundendomaene.min_laenge = n
				if n > 10 and not domain_falle:
					domain_falle = true
					malus.append([-10, "Domänenrichtlinie für alle auf %d Zeichen angehoben: alle Mitarbeiter betroffen." % n])
				log_event("Set-ADDefaultDomainPasswordPolicy: MinPasswordLength %d" % n)
			return ""
		"get-adfinegrainedpasswordpolicy":
			if psos.is_empty():
				if not befund_pso:
					befund_pso = true
					log_event("Get-ADFineGrainedPasswordPolicy: keine vorhanden")
				return ""
			var t := ""
			for n in psos:
				t += _pso_text(n) + "\n"
			return t
		"new-adfinegrainedpasswordpolicy":
			var name := _text(al, "-name")
			if name == "":
				return "New-ADFineGrainedPasswordPolicy : Der Parameter „Name“ fehlt."
			if not "-precedence" in al:
				return "New-ADFineGrainedPasswordPolicy : Der Parameter „Precedence“ fehlt (Rangfolge, z. B. 10)."
			if psos.has(name):
				return "New-ADFineGrainedPasswordPolicy : Die Richtlinie „%s“ ist bereits vorhanden." % name
			var lng := _zahl(al, "-minpasswordlength", 7)
			psos[name] = {"name": _text_roh("-name"), "prec": _zahl(al, "-precedence", 1), "len": lng,
				"komplex": not "-complexityenabled $false" in al, "sperre": _zahl(al, "-lockoutthreshold", 0), "subjekte": []}
			log_event("New-ADFineGrainedPasswordPolicy %s: %d Zeichen, Sperrschwelle %d" % [psos[name]["name"], lng, psos[name]["sperre"]])
			return ""
		"set-adfinegrainedpasswordpolicy":
			var name := _text(al, "-identity")
			if name == "" and args.size() > 1:
				name = str(args[1])
			if not psos.has(name):
				return "Set-ADFineGrainedPasswordPolicy : Die Richtlinie wurde nicht gefunden."
			var p: Dictionary = psos[name]
			p["len"] = _zahl(al, "-minpasswordlength", p["len"])
			p["sperre"] = _zahl(al, "-lockoutthreshold", p["sperre"])
			if "-complexityenabled" in al:
				p["komplex"] = "-complexityenabled $true" in al
			log_event("Set-ADFineGrainedPasswordPolicy %s: %d Zeichen, Sperrschwelle %d" % [name, p["len"], p["sperre"]])
			return ""
		"add-adfinegrainedpasswordpolicysubject":
			var name := _text(al, "-identity")
			if name == "" and args.size() > 1:
				name = str(args[1])
			if not psos.has(name):
				return "Add-ADFineGrainedPasswordPolicySubject : Die Richtlinie „%s“ wurde nicht gefunden." % name
			var subj := _text(al, "-subjects")
			if subj.begins_with("ou=") or subj in ["mitarbeiter", "users"]:
				return "Add-ADFineGrainedPasswordPolicySubject : Abgestufte Kennwortrichtlinien gelten nur für Benutzer und globale Sicherheitsgruppen, nicht für Organisationseinheiten."
			var treffer := ""
			for g in domaene.gruppen:
				if str(g).to_lower() == subj:
					treffer = g
			if treffer == "" and domaene.finde(subj) != null:
				treffer = subj
			if treffer == "":
				return "Add-ADFineGrainedPasswordPolicySubject : Das Objekt „%s“ wurde nicht gefunden." % subj
			if not treffer in psos[name]["subjekte"]:
				psos[name]["subjekte"].append(treffer)
				log_event("PSO %s gilt jetzt für %s" % [psos[name]["name"], treffer])
			return ""
		"get-aduserresultantpasswordpolicy":
			var sam := _text(al, "-identity")
			if sam == "" and args.size() > 1:
				sam = str(args[1])
			if domaene.finde(sam) == null:
				return "Get-ADUserResultantPasswordPolicy : Das Objekt wurde nicht gefunden."
			var n = _resultierend(sam)
			if _soll():
				if sam == ADMIN and n != null and not test_admin:
					test_admin = true
					log_event("Get-ADUserResultantPasswordPolicy %s: %s" % [sam, psos[n]["name"]])
				elif sam != ADMIN and n == null and not test_ma:
					test_ma = true
					log_event("Get-ADUserResultantPasswordPolicy %s: keine (Domänenrichtlinie)" % sam)
			return "" if n == null else _pso_text(n)
		"get-adgroupmember":
			return "\nname            SamAccountName\n----            --------------\nSystemhaus Admin adm.systemhaus"
	return "%s : Die Benennung \"%s\" wurde nicht als Name eines Cmdlet erkannt." % [args[0], args[0]]


func _admin_pso() -> Variant:
	return _resultierend(ADMIN)


func _wirkt() -> bool:
	var n = _admin_pso()
	return n != null and int(psos[n]["len"]) >= 16


func _soll() -> bool:
	var n = _admin_pso()
	return _wirkt() and psos[n]["komplex"] and Kundendomaene.min_laenge == 10 and _resultierend("t.kaiser") == null


func _sperre_ok() -> bool:
	var n = _admin_pso()
	return n != null and int(psos[n]["sperre"]) > 0 and int(psos[n]["sperre"]) <= 10


func informieren_text() -> String:
	return "Büroleitung informieren (gilt ab der nächsten Kennwortänderung)"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Verstehe: Die Regel greift, wenn das Admin-Kennwort das nächste Mal geändert wird. Ich schreib das dem Makler so."
	log_event("Büroleitung informiert (PSO, nächste Kennwortänderung)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_dom and befund_pso


func admin_ziel() -> String:
	if not befund_dom:
		return "cmd: powershell Get-ADDefaultDomainPasswordPolicy"
	if not befund_pso:
		return "cmd: powershell Get-ADFineGrainedPasswordPolicy -Filter *"
	if psos.is_empty():
		return "powershell New-ADFineGrainedPasswordPolicy -Name Admins16 -Precedence 10 -MinPasswordLength 16 -ComplexityEnabled $true -LockoutThreshold 5"
	if not _wirkt():
		return "powershell Add-ADFineGrainedPasswordPolicySubject -Identity <PSO> -Subjects \"Domänen-Admins\""
	if not (test_admin and test_ma):
		return "Prüfen: Get-ADUserResultantPasswordPolicy -Identity adm.systemhaus und t.kaiser"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not _wirkt():
		return "Die Domänenrichtlinie gilt für alle und endet bei 14 Zeichen. Für eine Gruppe gibt es abgestufte Kennwortrichtlinien (PSO)."
	if not _sperre_ok():
		return "Ein PSO ersetzt alle Kennwort- und Sperreinstellungen: Ohne LockoutThreshold gibt es für Admins keine Sperre mehr."
	return "Wirksame Richtlinie für einen Admin und eine Mitarbeiterin abfragen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"domain":
			return Kundendomaene.min_laenge == 14
		"inst":
			return _soll()
		"sperre":
			return _sperre_ok()
		"test1":
			return test_admin and test_ma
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
	var bronze: bool = _wirkt()
	var silver: bool = bronze and _soll() and test_admin and test_ma and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and _sperre_ok() and doc.get("befund", false) and doc.get("sperre", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Admin-Konten brauchen 16 Zeichen"],
		[_soll(), "Nur Domänen-Admins betroffen, Komplexität an, Domänenrichtlinie unverändert"],
		[test_admin and test_ma, "Funktionstest: wirksame Richtlinie für Admin und Mitarbeiter geprüft"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Änderung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and _sperre_ok() and doc.get("befund", false), "Sonderleistung: Ausgangslage belegt, Kontosperre im PSO beibehalten"],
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
	var s := "Fragen: was genau (nur Admins 16), wer ist Admin (Domänen-Admins), Kontosperre auch für Admins (5). Domänenrichtlinie nicht anheben. "
	s += "Admin-PC, cmd: powershell Get-ADDefaultDomainPasswordPolicy (10, höchstens 14), Get-ADFineGrainedPasswordPolicy -Filter * (keine). "
	s += "New-ADFineGrainedPasswordPolicy -Name Admins16 -Precedence 10 -MinPasswordLength 16 -ComplexityEnabled $true -LockoutThreshold 5; Add-ADFineGrainedPasswordPolicySubject -Identity Admins16 -Subjects \"Domänen-Admins\". "
	s += "Get-ADUserResultantPasswordPolicy für adm.systemhaus (Admins16) und t.kaiser (keine). Ticket, Büroleitung informieren (gilt ab nächster Änderung)."
	return s
