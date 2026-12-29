class_name Fall459
extends FallAdmin
## Auftrag 4.59: „Benutzer in Wolke 365 aus Versehen gelöscht“ – Beim Aufräumen alter Konten hat die Büroleitung gestern
## im Admin Center den Benutzer t.kaiser statt des Praktikantenkontos gelöscht. Mails an Herrn Kaiser kommen mit 550 5.1.10
## zurück, er kann sich nicht anmelden. Gelöschte Benutzer bleiben 30 Tage im Papierkorb, samt Postfach und Lizenzen.
## Methode: `powershell Connect-MgGraph -Scopes User.ReadWrite.All` (Sitzung bleibt im Fall),
## `Get-MgDirectoryDeletedItemAsUser` (Id, DeletedDateTime), `Restore-MgDirectoryDeletedItem -DirectoryObjectId <Id>`,
## Testmail und Anmeldung im Gespräch (alte Mails da). Neues Konto anlegen = Falle (leeres Postfach, danach scheitert die
## Wiederherstellung am Benutzernamen). Fehlerbild: adm-wolke-papierkorb. Keine Koordinaten.

const ID := "8f3c2a71-5d1e-4b9a-a0c4-2e6f9b1d7c35"
const ID_PRAKT := "c41e9d02-77ab-4f10-9b3e-5a2d8c6e0f19"

const FRAGEN_459 := [
	{"id": "was", "frage": "Was genau ist passiert?",
		"antwort": "Ich wollte gestern das alte Praktikantenkonto löschen und hab wohl Herrn Kaiser erwischt. Seit heute früh kommen seine Mails zurück.",
		"notiz": "t.kaiser gestern versehentlich in Wolke 365 gelöscht."},
	{"id": "wann", "frage": "Wann genau war das?",
		"antwort": "Gestern Nachmittag, so gegen vier.",
		"notiz": "Gelöscht gestern ca. 16 Uhr – innerhalb der 30-Tage-Frist."},
	{"id": "mails", "frage": "Braucht er seine alten Mails und Termine?",
		"antwort": "Unbedingt! Da hängen alle Mandantenakten dran, und morgen hat er drei Gerichtstermine im Kalender.",
		"notiz": "Altes Postfach muss zurück, nicht nur ein neues Konto."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich lege ihn schnell neu an, dann kann er gleich wieder mailen.",
		"antwort": "Neu? Und seine ganzen Mails und der Kalender?",
		"notiz": "Falle: Neues Konto = leeres Postfach, Wiederherstellung scheitert danach am Namen."},
]

const ZEILEN_459 := [
	{"id": "fa", "text": "Auftrag: Benutzer t.kaiser in Wolke 365 versehentlich gelöscht, Mails kommen zurück"},
	{"id": "befund", "text": "Befund: t.kaiser im Papierkorb (Gelöschte Benutzer), gelöscht gestern 16:04, Frist 30 Tage"},
	{"id": "neu", "text": "Benutzer t.kaiser neu angelegt"},
	{"id": "inst", "text": "t.kaiser aus dem Papierkorb wiederhergestellt (Restore-MgDirectoryDeletedItem), Postfach und Lizenz zurück"},
	{"id": "test1", "text": "Test: Testmail kommt an, Herr Kaiser sieht seine alten Mails und Termine"},
	{"id": "kunde", "text": "Herr Brückner informiert: Löschen nur nach Rückfrage, Papierkorb 30 Tage"},
]

var verbunden := false
var geloescht := true
var neu_angelegt := false
var befund_pk := false
var testmail_ok := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Ich glaube, ich habe gestern aus Versehen Herrn Kaiser gelöscht. In der Cloud. Hilfe!"


func auftrag_id() -> String:
	return "4.59"


func titel() -> String:
	return "Auftrag 4.59: „Benutzer in Wolke 365 aus Versehen gelöscht“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_459


func ticket_zeilen() -> Array:
	return ZEILEN_459


func ticket_nr() -> String:
	return "#20261224-459"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func _gestern() -> String:
	var d := Time.get_date_dict_from_unix_time(int(Time.get_unix_time_from_system()) - 86400)
	return "%02d.%02d.%d" % [d["day"], d["month"], d["year"]]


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
		"get-mgdirectorydeleteditemasuser":
			var t := "\nId                                   DisplayName      UserPrincipalName              DeletedDateTime\n--                                   -----------      -----------------              ---------------\n"
			if geloescht:
				t += "%s Thomas Kaiser    t.kaiser@kanzlei-berg.de       %s 16:04:37\n" % [ID, _gestern()]
				if not befund_pk:
					befund_pk = true
					log_event("Get-MgDirectoryDeletedItemAsUser: t.kaiser gelöscht gestern 16:04")
			t += "%s Paul Neumann     p.neumann@kanzlei-berg.de      01.08.2026 09:12:03" % ID_PRAKT
			return t
		"restore-mgdirectorydeleteditem":
			if ID in al:
				if not geloescht:
					return "Restore-MgDirectoryDeletedItem : Resource '%s' does not exist." % ID
				if neu_angelegt:
					return "Restore-MgDirectoryDeletedItem : Another object with the same value for property userPrincipalName already exists.\nStatus: 400 (BadRequest)"
				geloescht = false
				log_event("Restore-MgDirectoryDeletedItem: t.kaiser wiederhergestellt")
				return "\nId                                   DeletedDateTime\n--                                   ---------------\n%s" % ID
			if ID_PRAKT in al:
				malus.append([-5, "Altes Praktikantenkonto wiederhergestellt."])
				return "\nId                                   DeletedDateTime\n--                                   ---------------\n%s" % ID_PRAKT
			return "Restore-MgDirectoryDeletedItem : Resource does not exist or one of its queried reference-property objects are not present."
		"new-mguser":
			if "kaiser" in al and not neu_angelegt and geloescht:
				neu_angelegt = true
				malus.append([-10, "t.kaiser neu angelegt: leeres Postfach, alte Mails und Termine fehlen."])
				log_event("New-MgUser t.kaiser (Falle)")
				return "\nDisplayName   Id                                   UserPrincipalName\n-----------   --                                   -----------------\nThomas Kaiser 0b7f… t.kaiser@kanzlei-berg.de"
			return "New-MgUser : Another object with the same value for property userPrincipalName already exists."
		"get-mguser":
			if "kaiser" in al:
				if geloescht and not neu_angelegt:
					return "Get-MgUser : [Request_ResourceNotFound] : Resource 't.kaiser@kanzlei-berg.de' does not exist."
				return "\nDisplayName   Id                                   Mail                      UserPrincipalName\n-----------   --                                   ----                      -----------------\nThomas Kaiser %s t.kaiser@kanzlei-berg.de  t.kaiser@kanzlei-berg.de" % (ID if not geloescht else "0b7f…")
			return null
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testmail an t.kaiser@kanzlei-berg.de schicken", testmail])
	opts.append(["Herrn Kaiser anmelden lassen", anmelden])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testmail() -> void:
	Game.add_time(60, "sicht")
	if geloescht and not neu_angelegt:
		last_line = "Zurück: „550 5.1.10 RESOLVER.ADR.RecipientNotFound; Recipient t.kaiser@kanzlei-berg.de not found“."
	else:
		last_line = "Die Testmail ist angekommen."
		if not geloescht and not testmail_ok:
			testmail_ok = true
			log_event("Testmail an t.kaiser angekommen")
	talk_customer()


func anmelden() -> void:
	Game.add_time(90, "sicht")
	if not geloescht:
		last_line = "Herr Kaiser ist drin – alle Mails da, und die Gerichtstermine morgen stehen auch im Kalender."
		if testmail_ok and not test_ok:
			test_ok = true
			log_event("Herr Kaiser angemeldet: alte Mails und Termine vorhanden")
	elif neu_angelegt:
		last_line = "Er kommt rein, aber das Postfach ist leer. Kein Kalender, nichts. Das darf doch nicht wahr sein!"
	else:
		last_line = "„Dieses Benutzerkonto ist nicht vorhanden.“"
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Papierkorb 30 Tage, Löschen nach Rückfrage)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "30 Tage Papierkorb – gut zu wissen. Löschen mache ich ab jetzt nur noch mit Ihnen am Telefon."
	log_event("Büroleitung informiert (Papierkorb 30 Tage)")
	talk_customer()


func _behoben() -> bool:
	return not geloescht and not neu_angelegt


func _ursache_bekannt() -> bool:
	return befund_pk and asked.has("wann")


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-MgGraph -Scopes User.ReadWrite.All"
	if not befund_pk:
		return "cmd: powershell Get-MgDirectoryDeletedItemAsUser"
	if geloescht:
		return "powershell Restore-MgDirectoryDeletedItem -DirectoryObjectId <Id von t.kaiser>"
	if not test_ok:
		return "Prüfen: Testmail und Anmeldung (Gespräch)."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if geloescht:
		return "Gelöschte Benutzer liegen 30 Tage im Papierkorb – mit Postfach. Nicht neu anlegen, sondern wiederherstellen."
	return "Testmail und Anmeldung zeigen, ob das alte Postfach zurück ist."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_pk
		"neu":
			return neu_angelegt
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
	var bronze: bool = not geloescht or neu_angelegt
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Herr Kaiser kann wieder mailen"],
		[_behoben(), "Altes Konto mit Postfach wiederhergestellt (nicht neu angelegt)"],
		[test_ok, "Funktionstest: Testmail und Anmeldung mit alten Daten"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Papierkorb und Löschzeitpunkt belegt"],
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
	var s := "Fragen: was ist passiert, wann (gestern 16 Uhr, Frist 30 Tage), braucht er alte Mails (ja). Nicht neu anlegen. "
	s += "Admin-PC, cmd: powershell Connect-MgGraph -Scopes User.ReadWrite.All; Get-MgDirectoryDeletedItemAsUser – t.kaiser mit Id. "
	s += "Restore-MgDirectoryDeletedItem -DirectoryObjectId 8f3c2a71-…; Testmail, Herr Kaiser meldet sich an (Mails, Termine). Ticket, Herrn Brückner informieren."
	return s
