class_name Fall480
extends FallAdmin
## Auftrag 4.80: „Pflichtangaben fehlen in Mails vom Handy“ – In Outlook am PC hängt jeder seine Signatur mit den
## Pflichtangaben (Amtsgericht, Registernummer) selbst an; Mails vom Handy gehen ohne raus. Lösung ist eine
## Transportregel mit Haftungsausschluss für Mails von innen nach außen, mit Ausnahme, wenn die Pflichtangaben schon
## im Text stehen. Methode: `powershell Connect-ExchangeOnline`, `Get-TransportRule` (keine), `New-TransportRule
## "Pflichtangaben" -FromScope InOrganization -SentToScope NotInOrganization -ApplyHtmlDisclaimerLocation Append
## -ApplyHtmlDisclaimerText "…" -ApplyHtmlDisclaimerFallbackAction Wrap -ExceptIfSubjectOrBodyContainsWords
## "Amtsgericht"`; Testmails vom Handy und aus Outlook im Gespräch. Ohne Ausnahme: doppelte Angaben (Bronze).
## Ohne Bereich: auch interne Mails und eingehende (Bronze). Falle: FallbackAction Reject (Mails mit Verschlüsselung
## kommen zurück, −10). Fangfrage: Handys einsammeln. Fehlerbild: adm-transportregel.

const FRAGEN_480 := [
	{"id": "was", "frage": "Was genau fehlt in den Mails?",
		"antwort": "Unten fehlen Amtsgericht, Registernummer und Geschäftsführung. Die Kammer hat uns darauf hingewiesen.",
		"notiz": "Pflichtangaben fehlen (Handy)."},
	{"id": "outlook", "frage": "Wie ist es bei Mails aus Outlook am PC?",
		"antwort": "Da hat jeder seine Signatur drin, mit allem. Da soll es auf keinen Fall doppelt stehen.",
		"notiz": "PC-Signatur enthält die Angaben schon."},
	{"id": "intern", "frage": "Sollen interne Mails die Angaben auch bekommen?",
		"antwort": "Nein, nur Mails nach draußen. Intern nervt das nur.",
		"notiz": "Nur extern ausgehend."},
	# Fangfrage
	{"id": "handy", "falle": true, "frage": "Am einfachsten verbieten wir Mails vom Handy.",
		"antwort": "Unsere Anwälte sind ständig bei Gericht. Ohne Handy geht hier nichts.",
		"notiz": "Falle: Handy wird gebraucht."},
]

const ZEILEN_480 := [
	{"id": "fa", "text": "Auftrag: Pflichtangaben fehlen in Mails vom Handy"},
	{"id": "befund", "text": "Befund: keine Transportregel, Signatur nur im Outlook am PC"},
	{"id": "handy", "text": "Mailzugriff vom Handy gesperrt"},
	{"id": "inst", "text": "Transportregel „Pflichtangaben“: innen nach außen, anhängen, Ausnahme bei „Amtsgericht“ im Text"},
	{"id": "test1", "text": "Test: Handy-Mail mit Angaben, Outlook-Mail ohne Dopplung, interne Mail ohne"},
	{"id": "kunde", "text": "Herr Brückner informiert: Angaben kommen automatisch, PC-Signatur bleibt"},
]

var verbunden := false
var regel := false
var von_innen := false
var nach_aussen := false
var ausnahme := false
var reject := false
var befund_regeln := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Die Kammer sagt, in Mails von unseren Handys fehlen die Pflichtangaben. Kann man das zentral lösen?"


func auftrag_id() -> String:
	return "4.80"


func titel() -> String:
	return "Auftrag 4.80: „Pflichtangaben fehlen in Mails vom Handy“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_480


func ticket_zeilen() -> Array:
	return ZEILEN_480


func ticket_nr() -> String:
	return "#20261225-480"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


## Was steht unter einer Mail? art: handy, outlook, intern, eingehend
func fuss(art: String) -> String:
	var hat_sig := art == "outlook"
	if not regel:
		return "mit" if hat_sig else "ohne"
	var trifft := true
	if von_innen and art == "eingehend":
		trifft = false
	if nach_aussen and art == "intern":
		trifft = false
	if ausnahme and hat_sig:
		trifft = false
	if trifft:
		return "doppelt" if hat_sig else "mit"
	return "mit" if hat_sig else "ohne"


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	var cmdlet := str(args[0]).to_lower()
	if not cmdlet in ["connect-exchangeonline", "get-transportrule", "new-transportrule", "set-transportrule", "remove-transportrule"]:
		return null
	Game.add_time(8, "netz")
	if cmdlet == "connect-exchangeonline":
		Game.add_time(20, "netz")
		verbunden = true
		log_event("Connect-ExchangeOnline (adm.systemhaus)")
		return "\nAnmeldung als adm.systemhaus@kanzlei-berg.de ... (Mehrstufige Authentifizierung bestätigt)\n----------------------------------------------------------------------------------------\nThis V3 EXO PowerShell module contains new REST API backed Exchange Online cmdlets.\n----------------------------------------------------------------------------------------"
	if not verbunden:
		return "%s : Die Benennung \"%s\" wurde nicht als Name eines Cmdlet, einer Funktion, einer Skriptdatei oder eines ausführbaren\nProgramms erkannt. (Erst mit Connect-ExchangeOnline verbinden.)" % [args[0], args[0]]
	match cmdlet:
		"get-transportrule":
			befund_regeln = true
			log_event("Get-TransportRule")
			if not regel:
				return ""
			return "\nName           State    Mode     Priority\n----           -----    ----     --------\nPflichtangaben Enabled  Enforce  0\n\nFromScope                          : %s\nSentToScope                        : %s\nExceptIfSubjectOrBodyContainsWords : %s\nApplyHtmlDisclaimerFallbackAction  : %s" % ["InOrganization" if von_innen else "-", "NotInOrganization" if nach_aussen else "-", "{Amtsgericht}" if ausnahme else "{}", "Reject" if reject else "Wrap"]
		"new-transportrule", "set-transportrule":
			if cmdlet == "new-transportrule":
				if regel:
					return "New-TransportRule : Eine Regel mit dem Namen \"Pflichtangaben\" ist bereits vorhanden."
				if not "-applyhtmldisclaimertext" in al:
					return "New-TransportRule : Keine Aktion angegeben (-ApplyHtmlDisclaimerText)."
				regel = true
			elif not regel:
				return "Set-TransportRule : Die Regel wurde nicht gefunden."
			if "-fromscope inorganization" in al:
				von_innen = true
			if "-senttoscope notinorganization" in al:
				nach_aussen = true
			if "-exceptifsubjectorbodycontainswords" in al and "amtsgericht" in al:
				ausnahme = true
			if "-applyhtmldisclaimerfallbackaction reject" in al:
				if not reject:
					reject = true
					malus.append([-10, "Ersatzaktion Reject – verschlüsselte Mails, an die nichts angehängt werden kann, werden abgewiesen."])
					log_event("FallbackAction Reject (Falle)")
			elif "-applyhtmldisclaimerfallbackaction" in al:
				reject = false
			test_ok = false
			log_event("%s Pflichtangaben" % args[0])
			return ""
		"remove-transportrule":
			regel = false
			von_innen = false
			nach_aussen = false
			ausnahme = false
			test_ok = false
			return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testmails: vom Handy nach außen, aus Outlook nach außen, intern, eine eingehende", testmail])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func _wort(f: String) -> String:
	return {"mit": "Angaben da", "ohne": "keine Angaben", "doppelt": "Angaben doppelt"}[f]


func testmail() -> void:
	Game.add_time(120, "netz")
	last_line = "Handy -> extern: %s · Outlook -> extern: %s · intern: %s · eingehend vom Mandanten: %s" % [_wort(fuss("handy")), _wort(fuss("outlook")), _wort(fuss("intern")), _wort(fuss("eingehend"))]
	if _behoben() and not test_ok:
		test_ok = true
		log_event("Testmails: nur Handy-Mails nach außen ergänzt")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Pflichtangaben automatisch)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Wunderbar. Dann schreibe ich der Kammer, dass es zentral geregelt ist – auch für die Handys."
	log_event("Büroleitung informiert (Transportregel)")
	talk_customer()


func _behoben() -> bool:
	return fuss("handy") == "mit" and fuss("outlook") == "mit" and fuss("intern") == "ohne" and fuss("eingehend") == "ohne" and not reject


func _ursache_bekannt() -> bool:
	return befund_regeln


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_regeln:
		return "powershell Get-TransportRule"
	if not regel:
		return "powershell New-TransportRule \"Pflichtangaben\" -FromScope InOrganization -SentToScope NotInOrganization -ApplyHtmlDisclaimerText …"
	if not _behoben():
		return "Set-TransportRule \"Pflichtangaben\": Bereich und Ausnahme -ExceptIfSubjectOrBodyContainsWords \"Amtsgericht\""
	if not test_ok:
		return "Gespräch: Testmails"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not regel:
		return "Eine Transportregel hängt Text an jede passende Mail, egal von welchem Gerät. Bereich: von innen nach außen."
	return "Mails aus Outlook haben die Angaben schon: Ausnahme, wenn „Amtsgericht“ im Text steht. Ersatzaktion Wrap, nicht Reject."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"handy":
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
	var bronze: bool = fuss("handy") == "mit"
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("outlook") and asked.has("intern") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Handy-Mails tragen die Pflichtangaben"],
		[_behoben(), "Nur nach außen, keine Dopplung, Wrap"],
		[test_ok, "Funktionstest: vier Testmails"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: vorhandene Regeln geprüft"],
		[asked.has("outlook") and asked.has("intern"), "Dopplung und interne Mails geklärt"],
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
	var s := "Fragen: was fehlt (Pflichtangaben), Outlook (Signatur schon da), intern (nein). Handys nicht sperren. "
	s += "cmd: powershell Connect-ExchangeOnline, Get-TransportRule, New-TransportRule \"Pflichtangaben\" -FromScope InOrganization -SentToScope NotInOrganization "
	s += "-ApplyHtmlDisclaimerLocation Append -ApplyHtmlDisclaimerText \"…\" -ApplyHtmlDisclaimerFallbackAction Wrap -ExceptIfSubjectOrBodyContainsWords \"Amtsgericht\". "
	s += "Testmails (Handy, Outlook, intern, eingehend), Ticket, Herrn Brückner informieren."
	return s
