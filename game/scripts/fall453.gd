class_name Fall453
extends FallAdmin
## Auftrag 4.53: „Konto aus Versehen gelöscht“ – Beim Aufräumen der Praktikantenkonten wurde gestern das Konto von Ömer
## Aydin (o.aydin, Buchhaltung) gelöscht. Der AD-Papierkorb der Domäne ist aktiv: Das Objekt liegt mit SID, Gruppen und
## Attributen unter „Deleted Objects“. Methode (cmd am Admin-PC): `powershell Get-ADUser o.aydin` (nicht gefunden),
## `Get-ADOptionalFeature -Filter …` (Recycle Bin Feature aktiv), `Get-ADObject -Filter 'samaccountname -eq "o.aydin"'
## -IncludeDeletedObjects`, `Restore-ADObject -Identity <ObjectGUID>` (oder Pipeline), `Get-ADUser o.aydin -Properties
## MemberOf`, Anmeldetest im Gespräch. Falle: Konto neu anlegen (`New-ADUser`: neue SID, keine Gruppen, Bronze; danach
## scheitert die Wiederherstellung am Namen). Fehlerbild: adm-ad-papierkorb.

const SAM := "o.aydin"
const GUID := "4f1c2a7e-93b6-4d0e-a5c1-7e2b9d6f0a38"
const SID := "S-1-5-21-3480137622-1950266361-2917400513-1107"

const FRAGEN_453 := [
	{"id": "was", "frage": "Was ist genau passiert?",
		"antwort": "Unser Praktikant sollte die alten Praktikantenkonten löschen. Dabei hat er wohl auch Herrn Aydin erwischt. Der kommt seit heute früh nicht mehr rein.",
		"notiz": "o.aydin gestern versehentlich gelöscht."},
	{"id": "wann", "frage": "Wann wurde das Konto gelöscht?",
		"antwort": "Gestern Nachmittag, so gegen vier.",
		"notiz": "Gelöscht vor weniger als einem Tag – liegt im Papierkorb, falls aktiv."},
	{"id": "rechte", "frage": "Worauf muss Herr Aydin zugreifen?",
		"antwort": "Auf die Buchhaltung, die Lohnabrechnung und seine Mails. Das hat Wochen gedauert, bis alles eingerichtet war.",
		"notiz": "Gruppen und Rechte müssen wieder genau so sein."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich lege das Konto einfach neu an, gleicher Name.",
		"antwort": "Und dann hat er wieder alle Ordner und Mails? Der Kollege meinte, neu ist nicht gleich alt.",
		"notiz": "Falle: Neues Konto = neue SID, alle Rechte weg."},
]

const ZEILEN_453 := [
	{"id": "fa", "text": "Anfrage: Konto o.aydin versehentlich gelöscht"},
	{"id": "befund", "text": "Befund: AD-Papierkorb aktiv, Objekt o.aydin unter Deleted Objects (gleiche SID)"},
	{"id": "neu", "text": "Konto o.aydin neu angelegt"},
	{"id": "inst", "text": "Konto o.aydin mit Restore-ADObject aus dem AD-Papierkorb wiederhergestellt"},
	{"id": "test1", "text": "Test: Gruppen wieder da (MemberOf), Herr Aydin meldet sich an und öffnet die Buchhaltung"},
	{"id": "kunde", "text": "Herr Brückner informiert: Löschen nur nach Rückfrage, Konten erst deaktivieren"},
]

var original = null
var wiederhergestellt := false
var neu_angelegt := false
var befund_feature := false
var befund_objekt := false
var gruppen_ok := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Herr Aydin kann sich nicht mehr anmelden – sein Konto ist weg! Können Sie das retten?"


func auftrag_id() -> String:
	return "4.53"


func titel() -> String:
	return "Auftrag 4.53: „Konto aus Versehen gelöscht“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_453


func ticket_zeilen() -> Array:
	return ZEILEN_453


func ticket_nr() -> String:
	return "#20261224-453"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	original = d.finde(SAM)
	d.benutzer.erase(original)
	return d


func _aktuell():
	return domaene.finde(SAM) if domaene != null else null


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower()
	var cmdlet := str(args[0]).to_lower()
	match cmdlet:
		"get-adoptionalfeature":
			Game.add_time(5, "netz")
			if not befund_feature:
				befund_feature = true
				log_event("Get-ADOptionalFeature: AD-Papierkorb aktiv")
			return "\nDistinguishedName  : CN=Recycle Bin Feature,CN=Optional Features,CN=Directory Service,CN=Windows NT,CN=Services,\n                     CN=Configuration,DC=kanzlei-berg,DC=local\nEnabledScopes      : {CN=Partitions,CN=Configuration,DC=kanzlei-berg,DC=local, CN=NTDS Settings,CN=SRV-DC01,…}\nName               : Recycle Bin Feature\nRequiredForestMode : Windows2008R2Forest"
		"get-adobject":
			if not SAM in al:
				return null
			Game.add_time(6, "netz")
			if not wiederhergestellt and not "-includedeletedobjects" in al:
				return ""
			if wiederhergestellt:
				return "\nDeleted           :\nDistinguishedName : CN=Ömer Aydin,OU=Mitarbeiter,DC=kanzlei-berg,DC=local\nName              : Ömer Aydin\nObjectClass       : user\nObjectGUID        : %s" % GUID
			if not befund_objekt:
				befund_objekt = true
				log_event("Get-ADObject -IncludeDeletedObjects: o.aydin unter Deleted Objects")
			if "|" in al and "restore-adobject" in al:
				return _restore()
			return "\nDeleted           : True\nDistinguishedName : CN=Ömer Aydin\\0ADEL:%s,CN=Deleted Objects,DC=kanzlei-berg,DC=local\nLastKnownParent   : OU=Mitarbeiter,DC=kanzlei-berg,DC=local\nName              : Ömer Aydin\n                    DEL:%s\nObjectClass       : user\nObjectGUID        : %s\nobjectSid         : %s" % [GUID, GUID, GUID, SID]
		"restore-adobject":
			if not GUID in al:
				return "Restore-ADObject : Das Objekt wurde nicht gefunden. (Identity = ObjectGUID aus Get-ADObject -IncludeDeletedObjects)"
			return _restore()
		"new-aduser":
			if not SAM in al:
				return null
			Game.add_time(10, "netz")
			if _aktuell() != null:
				return "New-ADUser : Das angegebene Konto ist bereits vorhanden."
			var b: Dictionary = Kundendomaene._b("Ömer", "Aydin", SAM, Kundendomaene.OU_MA, [], "")
			domaene.benutzer.append(b)
			neu_angelegt = true
			malus.append([-10, "Konto neu angelegt: neue SID, Gruppen und Rechte von Herrn Aydin sind verloren."])
			log_event("New-ADUser o.aydin (neue SID, Falle)")
			return ""
		"remove-aduser":
			if not SAM in al or _aktuell() == null:
				return null
			domaene.benutzer.erase(_aktuell())
			log_event("Remove-ADUser o.aydin")
			test_ok = false
			gruppen_ok = false
			return ""
		"get-aduser":
			if not SAM in al:
				return null
			Game.add_time(5, "netz")
			var b = _aktuell()
			if b == null:
				return "Get-ADUser : Das Objekt mit der Identität \"o.aydin\" wurde nicht gefunden unter: \"DC=kanzlei-berg,DC=local\"."
			var sid := SID if b == original else "S-1-5-21-3480137622-1950266361-2917400513-1162"
			var t := "\nDistinguishedName : CN=Ömer Aydin,OU=Mitarbeiter,DC=kanzlei-berg,DC=local\nEnabled           : %s\nSamAccountName    : o.aydin\nSID               : %s" % ["True" if b["aktiviert"] else "False", sid]
			if "memberof" in al:
				var g: Array = b["gruppen"]
				t += "\nMemberOf          : {%s}" % ", ".join(g.map(func(x): return "CN=" + x))
				if b == original and not gruppen_ok:
					gruppen_ok = true
					log_event("Get-ADUser o.aydin -Properties MemberOf: Gruppen wieder da")
			return t
	return null


func _restore() -> String:
	Game.add_time(8, "netz")
	if wiederhergestellt:
		return "Restore-ADObject : Das Objekt wurde nicht gefunden."
	if _aktuell() != null:
		return "Restore-ADObject : Ein Versuch wurde unternommen, ein Objekt zur Verzeichnisdienst hinzuzufügen, dessen Name bereits verwendet wird.\n(o.aydin existiert schon – das neu angelegte Konto zuerst entfernen)"
	domaene.benutzer.append(original)
	wiederhergestellt = true
	log_event("Restore-ADObject: o.aydin wiederhergestellt (gleiche SID, Gruppen)")
	return ""


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Herrn Aydin anmelden und die Buchhaltung öffnen lassen", anmeldetest])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func anmeldetest() -> void:
	Game.add_time(90, "fragen")
	var b = _aktuell()
	if b == null:
		last_line = "Herr Aydin: „Der Benutzername oder das Kennwort ist falsch.“"
	elif domaene.zugriff(SAM, "Buchhaltung") == "Kein Zugriff":
		last_line = "Herr Aydin: Anmelden geht, aber „Zugriff verweigert“ auf die Buchhaltung. Und Outlook will ein neues Profil."
	else:
		last_line = "Herr Aydin: Alles wieder da – Buchhaltung, Lohn, meine Mails. Danke!"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Anmeldetest: Herr Aydin öffnet die Buchhaltung")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (AD-Papierkorb, erst deaktivieren)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Zum Glück war der Papierkorb an. Künftig deaktivieren wir Konten erst und löschen frühestens nach ein paar Wochen."
	log_event("Kunde informiert (AD-Papierkorb)")
	talk_customer()


func _behoben() -> bool:
	return wiederhergestellt and _aktuell() == original


func _ursache_bekannt() -> bool:
	return befund_feature and befund_objekt


func admin_ziel() -> String:
	if not befund_feature:
		return "cmd: powershell Get-ADOptionalFeature -Filter 'name -like \"Recycle*\"'"
	if not befund_objekt:
		return "cmd: powershell Get-ADObject -Filter 'samaccountname -eq \"o.aydin\"' -IncludeDeletedObjects"
	if not wiederhergestellt:
		return "cmd: powershell Restore-ADObject -Identity <ObjectGUID>"
	if not gruppen_ok:
		return "cmd: powershell Get-ADUser o.aydin -Properties MemberOf"
	if not test_ok:
		return "Am Tresen: Herrn Aydin anmelden lassen."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not wiederhergestellt:
		return "Ein neues Konto bekommt eine neue SID – Rechte hängen an der SID. Gelöschte Objekte liegen bei aktivem AD-Papierkorb noch unter „Deleted Objects“."
	return "Gruppen prüfen und Herrn Aydin testen lassen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return neu_angelegt
		"inst":
			return _behoben()
		"test1":
			return gruppen_ok and test_ok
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
	var bronze: bool = _aktuell() != null
	var silver: bool = _behoben() and gruppen_ok and test_ok and not neu_angelegt and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Herr Aydin kann sich wieder anmelden"],
		[_behoben(), "Originalkonto aus dem AD-Papierkorb (gleiche SID, Gruppen)"],
		[gruppen_ok and test_ok, "Funktionstest: Gruppen geprüft, Buchhaltung geöffnet"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Papierkorb und gelöschtes Objekt geprüft"],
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
	var s := "Fragen: was ist passiert, wann gelöscht, welche Rechte braucht Herr Aydin. Nicht neu anlegen. "
	s += "Admin-PC, cmd: powershell Get-ADUser o.aydin (nicht gefunden), Get-ADOptionalFeature – Recycle Bin Feature aktiv, Get-ADObject -Filter 'samaccountname -eq \"o.aydin\"' -IncludeDeletedObjects – Deleted True, ObjectGUID. "
	s += "Restore-ADObject -Identity <ObjectGUID>, Get-ADUser o.aydin -Properties MemberOf (Buchhaltung). Herr Aydin meldet sich an und öffnet die Buchhaltung. Ticket, Herrn Brückner informieren."
	return s
