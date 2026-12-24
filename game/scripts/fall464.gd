class_name Fall464
extends FallAdmin
## Auftrag 4.64: „Neue Kollegin fehlt in ‚Alle Mitarbeiter‘“ – Die Wolke-365-Gruppe „Alle Mitarbeiter“ (alle@kanzlei-berg.de,
## Team-Kanal, Kalender) hat eine dynamische Mitgliedschaft mit der Regel (user.companyName -eq "Kanzlei Berg") -and
## (user.accountEnabled -eq true). Frau Fuchs wurde ohne Firmennamen angelegt und ist deshalb kein Mitglied. Methode:
## `powershell Connect-MgGraph`, `Get-MgGroup -Filter "displayName eq 'Alle Mitarbeiter'" -Property …` (GroupTypes
## DynamicMembership, MembershipRule), `Get-MgGroupMember -GroupId …` (a.fuchs fehlt), `Get-MgUser -UserId … -Property
## CompanyName` (Vergleich mit s.lorenz), `Update-MgUser -UserId a.fuchs@… -CompanyName "Kanzlei Berg"`; die Regel wird
## mit Verzögerung verarbeitet (`DYN_SEK` Spielzeit, „warten“ im Gespräch), dann Testmail an alle@. Fallen:
## `New-MgGroupMember` (bei dynamischen Gruppen nicht erlaubt), Regel aufweichen (Gast und Dienstkonten werden Mitglied,
## Bronze), Fangfrage: Gruppe auf statisch umstellen. Fehlerbild: adm-dynamische-gruppe. Keine Koordinaten.

const GRUPPE_ID := "6f1c2b7e-4a90-4d3b-9c55-2e8b7d41a0c3"
const DYN_SEK := 300.0
const REGEL := "(user.companyName -eq \"Kanzlei Berg\") -and (user.accountEnabled -eq true)"
const REGEL_WEICH := "(user.accountEnabled -eq true)"

## sam -> [Anzeigename, Firmenname, Abteilung, aktiv, Typ]
const KONTEN := {
	"t.kaiser": ["Thomas Kaiser", "Kanzlei Berg", "Rechtsanwälte", true, "Member"],
	"s.lorenz": ["Sabine Lorenz", "Kanzlei Berg", "Empfang", true, "Member"],
	"h.hahn": ["Heike Hahn", "Kanzlei Berg", "Buchhaltung", true, "Member"],
	"a.fuchs": ["Anna Fuchs", "", "Sekretariat", true, "Member"],
	"svc.scan": ["Scan-Dienst", "", "", true, "Member"],
	"stb.krueger": ["Steuerbüro Krüger (Gast)", "", "", true, "Guest"],
}

const FRAGEN_464 := [
	{"id": "was", "frage": "Was fehlt Frau Fuchs genau?",
		"antwort": "Die Rundmails an alle@ kommen bei ihr nicht an, und im Team „Alle Mitarbeiter“ sieht sie den Kanal nicht. Die anderen schon.",
		"notiz": "a.fuchs bekommt keine Mails an alle@ und sieht das Team nicht."},
	{"id": "vorlage", "frage": "Wie haben Sie das Konto von Frau Fuchs angelegt?",
		"antwort": "Im Admin Center, nur Name, Adresse und Abteilung. Die Felder unter „Organisation“ habe ich leer gelassen.",
		"notiz": "Konto ohne Organisationsangaben angelegt (Firmenname leer?)."},
	{"id": "hand", "frage": "Hat schon jemand versucht, sie von Hand in die Gruppe zu nehmen?",
		"antwort": "Ich wollte, aber da gibt es keinen Knopf „Mitglied hinzufügen“. Komisch.",
		"notiz": "Kein Hinzufügen-Knopf – Gruppe mit dynamischer Mitgliedschaft?"},
	# Fangfrage
	{"id": "statisch", "falle": true, "frage": "Ich stelle die Gruppe auf feste Mitglieder um, dann kann ich sie einfach hinzufügen.",
		"antwort": "Und dann pflegen wir jeden Ein- und Austritt wieder von Hand? Genau das wollten wir doch loswerden.",
		"notiz": "Falle: Automatik abschalten statt Attribut pflegen."},
]

const ZEILEN_464 := [
	{"id": "fa", "text": "Auftrag: a.fuchs ist kein Mitglied der Gruppe „Alle Mitarbeiter“ (alle@)"},
	{"id": "befund", "text": "Befund: dynamische Gruppe mit Regel companyName -eq \"Kanzlei Berg\", bei a.fuchs ist der Firmenname leer"},
	{"id": "hand", "text": "a.fuchs von Hand als Mitglied hinzugefügt"},
	{"id": "inst", "text": "Firmenname „Kanzlei Berg“ bei a.fuchs eingetragen, Regel unverändert"},
	{"id": "test1", "text": "Test: a.fuchs nach der Verarbeitung Mitglied, Testmail an alle@ kommt an"},
	{"id": "kunde", "text": "Herr Brückner informiert: beim Anlegen den Firmennamen ausfüllen"},
]

var firma := {}
var regel := REGEL
var verbunden := false
var befund_gruppe := false
var befund_member := false
var befund_attr := false
var befund_vergleich := false
var geaendert_um := -1.0
var regel_um := -1.0
var weich := false
var hand_versucht := false
var test_ok := false
var _roh := ""


func cmd_eingabe(eingabe: String) -> void:
	_roh = eingabe


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Unsere neue Kollegin Frau Fuchs bekommt die Rundmails an alle@ nicht. Alle anderen schon. Können Sie das prüfen?"
	for s in KONTEN:
		firma[s] = KONTEN[s][1]


func auftrag_id() -> String:
	return "4.64"


func titel() -> String:
	return "Auftrag 4.64: „Neue Kollegin fehlt in ‚Alle Mitarbeiter‘“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_464


func ticket_zeilen() -> Array:
	return ZEILEN_464


func ticket_nr() -> String:
	return "#20261224-464"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


## Passt ein Konto auf die gerade wirksame Regel? Die Verarbeitung braucht `DYN_SEK` nach jeder Änderung.
func _passt(s: String, r: String, f: String) -> bool:
	if not KONTEN[s][3]:
		return false
	if r == REGEL_WEICH:
		return true
	return f == "kanzlei berg"


func mitglied(s: String) -> bool:
	var f: String = str(firma[s]).to_lower()
	var f_alt: String = str(KONTEN[s][1]).to_lower()
	var wirksam_f := f if (geaendert_um >= 0 and game_time >= geaendert_um + DYN_SEK) else f_alt
	if s != "a.fuchs":
		wirksam_f = f_alt
	var r := regel if (regel_um >= 0 and game_time >= regel_um + DYN_SEK) else REGEL
	return _passt(s, r, wirksam_f)


func _verarbeitung_laeuft() -> bool:
	return (geaendert_um >= 0 and game_time < geaendert_um + DYN_SEK) or (regel_um >= 0 and game_time < regel_um + DYN_SEK)


func _user(al: String) -> String:
	for s in KONTEN:
		if s in al:
			return s
	return ""


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower()
	var cmdlet := str(args[0]).to_lower()
	if not (cmdlet.begins_with("connect-mggraph") or "-mg" in cmdlet):
		return null
	Game.add_time(8, "netz")
	if cmdlet == "connect-mggraph":
		Game.add_time(20, "netz")
		verbunden = true
		log_event("Connect-MgGraph (adm.systemhaus)")
		return "Welcome to Microsoft Graph!\n\nConnected via delegated access using adm.systemhaus@kanzlei-berg.de"
	if not verbunden:
		return "%s : Authentication needed. Please call Connect-MgGraph." % args[0]
	match cmdlet:
		"get-mggroup":
			if not "alle mitarbeiter" in al and not GRUPPE_ID in al:
				return "\nDisplayName       Id                                   GroupTypes\n-----------       --                                   ----------\nAlle Mitarbeiter  %s {Unified, DynamicMembership}\nSekretariat       0b7d2f19-5c3e-4b8a-a1d6-93e0c7f4b215 {Unified}\nBuchhaltung       9e4a6c02-17bd-4f3e-8a20-5d1b6f83c947 {Unified}" % GRUPPE_ID
			if not befund_gruppe:
				befund_gruppe = true
				log_event("Get-MgGroup: dynamische Mitgliedschaft, Regel companyName")
			var zeigt := regel if regel_um >= 0 else REGEL
			return "\nDisplayName                   : Alle Mitarbeiter\nId                            : %s\nMail                          : alle@kanzlei-berg.de\nGroupTypes                    : {Unified, DynamicMembership}\nMembershipRule                : %s\nMembershipRuleProcessingState : On%s" % [GRUPPE_ID, zeigt, "\n(Verarbeitung der Mitgliedschaft läuft …)" if _verarbeitung_laeuft() else ""]
		"get-mggroupmember":
			if not GRUPPE_ID in al:
				return "Get-MgGroupMember : Cannot bind argument to parameter 'GroupId'. Id der Gruppe angeben (Get-MgGroup)."
			var t := "\nId                                   DisplayName\n--                                   -----------\n"
			for s in KONTEN:
				if mitglied(s):
					t += "%s %s\n" % [_guid(s), KONTEN[s][0]]
			if not befund_member:
				befund_member = true
				log_event("Get-MgGroupMember: a.fuchs %s" % ("Mitglied" if mitglied("a.fuchs") else "fehlt"))
			return t
		"get-mguser":
			var s := _user(al)
			if s == "":
				return null
			if s == "a.fuchs" and not befund_attr:
				befund_attr = true
				log_event("Get-MgUser a.fuchs: CompanyName leer")
			elif s != "a.fuchs" and KONTEN[s][4] == "Member" and str(firma[s]) != "":
				befund_vergleich = true
			return "\nDisplayName  : %s\nCompanyName  : %s\nDepartment   : %s\nAccountEnabled : %s\nUserType     : %s" % [KONTEN[s][0], firma[s], KONTEN[s][2], "True" if KONTEN[s][3] else "False", KONTEN[s][4]]
		"update-mguser":
			var s := _user(al)
			if s == "":
				return "Update-MgUser : [Request_ResourceNotFound] : Resource does not exist."
			var i := al.find("-companyname")
			if i < 0:
				return ""
			var roh := _roh if _roh.to_lower().find("-companyname") >= 0 else al
			var wert := roh.substr(roh.to_lower().find("-companyname") + 12).strip_edges()
			var j := wert.find(" -")
			if j >= 0:
				wert = wert.substr(0, j)
			wert = wert.strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'")
			firma[s] = wert
			if s == "a.fuchs":
				geaendert_um = game_time
				test_ok = false
			log_event("Update-MgUser %s -CompanyName \"%s\"" % [s, wert])
			return ""
		"new-mggroupmember":
			hand_versucht = true
			log_event("New-MgGroupMember auf dynamische Gruppe versucht")
			return "New-MgGroupMember : Insufficient privileges to complete the operation.\nMitglieder einer Gruppe mit dynamischer Mitgliedschaft können nicht von Hand hinzugefügt werden.\nStatus: 400 (BadRequest)"
		"update-mggroup":
			if not "-membershiprule" in al:
				return ""
			if "companyname" in al:
				return ""
			if not weich:
				weich = true
				regel = REGEL_WEICH
				regel_um = game_time
				malus.append([-10, "Regel aufgeweicht: Gastkonto und Dienstkonten werden Mitglied von „Alle Mitarbeiter“."])
				log_event("Update-MgGroup: Regel nur accountEnabled (Falle)")
			return ""
	return null


func _guid(s: String) -> String:
	var h: int = abs(hash(s))
	return "%08x-%04x-4%03x-a%03x-%012x" % [h & 0xffffffff, (h >> 4) & 0xffff, (h >> 8) & 0xfff, (h >> 12) & 0xfff, (h * 7919) & 0xffffffffffff]


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testmail an alle@kanzlei-berg.de schicken, Frau Fuchs fragen", testmail])
	opts.append(["Kurz warten, bis die Mitgliedschaft verarbeitet ist (etwa 5 Minuten)", warten])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testmail() -> void:
	Game.add_time(60, "fragen")
	if mitglied("a.fuchs"):
		last_line = "Frau Fuchs: „Ist da!“"
		if weich:
			last_line += " Aber der Steuerberater ruft an, warum er unsere interne Rundmail bekommt …"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Testmail an alle@ erreicht a.fuchs")
	else:
		last_line = "Frau Fuchs: „Nichts angekommen.“" + (" (Die Mitgliedschaft wird noch verarbeitet.)" if _verarbeitung_laeuft() else "")
	talk_customer()


func warten() -> void:
	Game.add_time(DYN_SEK, "sicht")
	last_line = "Fünf Minuten später."
	log_event("Gewartet (Verarbeitung dynamische Gruppe)")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Firmenname steuert die Gruppe)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Ah, die Gruppe füllt sich über das Feld Firmenname. Dann nehme ich das in unsere Checkliste für neue Kollegen auf."
	log_event("Büroleitung informiert (dynamische Gruppe, Firmenname)")
	talk_customer()


func _behoben() -> bool:
	return str(firma["a.fuchs"]).to_lower() == "kanzlei berg" and not weich


func _ursache_bekannt() -> bool:
	return befund_gruppe and befund_attr and befund_vergleich


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-MgGraph -Scopes Group.Read.All,User.ReadWrite.All"
	if not befund_gruppe:
		return "powershell Get-MgGroup -Filter \"displayName eq 'Alle Mitarbeiter'\" -Property GroupTypes,MembershipRule"
	if not befund_attr:
		return "powershell Get-MgUser -UserId a.fuchs@kanzlei-berg.de -Property CompanyName,Department"
	if not _behoben():
		return "Update-MgUser -UserId a.fuchs@… -CompanyName \"Kanzlei Berg\""
	if not test_ok:
		return "Verarbeitung abwarten, dann Testmail an alle@ (Gespräch)."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_gruppe:
		return "Kein Knopf „Mitglied hinzufügen“? Dann bestimmt eine Regel, wer drin ist. Schau dir die Gruppe an."
	if not befund_attr:
		return "Welche Eigenschaft fragt die Regel ab – und hat Frau Fuchs sie? Vergleiche mit einer Kollegin."
	return "Dynamische Gruppen werden nicht sofort neu berechnet. Kurz warten, dann testen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_gruppe and befund_attr
		"hand":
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
	var bronze: bool = mitglied("a.fuchs") or _behoben()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and asked.has("vorlage") and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Frau Fuchs wird Mitglied von „Alle Mitarbeiter“"],
		[_behoben(), "Firmenname eingetragen, Regel unverändert"],
		[test_ok, "Funktionstest: Testmail an alle@ kommt an"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Regel und Attribut mit einer Kollegin verglichen"],
		[asked.has("vorlage"), "Nach dem Anlegen des Kontos gefragt"],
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
	var s := "Fragen: was fehlt Frau Fuchs, wie wurde das Konto angelegt (Organisation leer), gab es einen Hinzufügen-Knopf (nein = dynamisch). Gruppe nicht auf statisch umstellen. "
	s += "Admin-PC, cmd: powershell Connect-MgGraph; Get-MgGroup … – DynamicMembership, Regel companyName -eq \"Kanzlei Berg\"; Get-MgUser a.fuchs – CompanyName leer, s.lorenz – Kanzlei Berg. "
	s += "Update-MgUser -UserId a.fuchs@… -CompanyName \"Kanzlei Berg\" (nicht die Regel aufweichen, kein New-MgGroupMember). Verarbeitung abwarten, Testmail an alle@. Ticket, Herrn Brückner informieren."
	return s
