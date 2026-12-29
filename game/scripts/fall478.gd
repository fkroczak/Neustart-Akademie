class_name Fall478
extends FallAdmin
## Auftrag 4.78: „Mandanten bekommen Mails von einer komischen Adresse“ – Herr Kaiser und Frau Roth wurden angelegt,
## bevor die Domäne kanzlei-berg.de im Mandanten bestätigt war. Ihre primäre Absenderadresse ist deshalb noch
## …@kanzleiberg.wolke365.de; die richtige Adresse steht nur als Alias da. Mandanten halten die Mails für Spam.
## Methode: `powershell Connect-ExchangeOnline`, `Get-Mailbox | Select Name,PrimarySmtpAddress`, `Get-Mailbox t.kaiser |
## Select -ExpandProperty EmailAddresses` (SMTP: groß = primär), `Set-Mailbox t.kaiser -WindowsEmailAddress
## t.kaiser@kanzlei-berg.de` (alte Adresse bleibt Alias), dasselbe für m.roth; Testmail im Gespräch.
## Falle: `-EmailAddresses "SMTP:…"` ersetzt die ganze Liste (alte Adresse weg, Rückläufer, Bronze).
## Fangfrage: Postfach neu anlegen. Fehlerbild: adm-primaere-adresse.

const NAMEN := {"t.kaiser": "Thomas Kaiser", "m.roth": "Miriam Roth"}

const FRAGEN_478 := [
	{"id": "was", "frage": "Was berichten die Mandanten genau?",
		"antwort": "Die Mails von Herrn Kaiser kommen von „kanzleiberg.wolke365.de“. Zwei Mandanten haben angerufen, ob das Phishing ist.",
		"notiz": "Absender mit der Mandanten-Standarddomäne."},
	{"id": "wer", "frage": "Betrifft das nur Herrn Kaiser?",
		"antwort": "Frau Roth ist auch neu, ich weiß es nicht. Bei mir und Frau Lorenz stimmt alles.",
		"notiz": "Vermutlich alle neu angelegten Konten prüfen."},
	{"id": "alt", "frage": "Hat jemand den Mandanten schon die alte Adresse gegeben?",
		"antwort": "Bestimmt, die stand ja als Absender da. Die Antworten an die Adresse dürfen nicht verloren gehen.",
		"notiz": "Alte Adresse muss weiter zustellen."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich lösche die Postfächer und lege sie neu an, dann stimmt alles.",
		"antwort": "Und die Mails der letzten drei Wochen? Nein, bitte nicht.",
		"notiz": "Falle: Daten wären weg."},
]

const ZEILEN_478 := [
	{"id": "fa", "text": "Auftrag: Mails von Herrn Kaiser gehen mit falscher Absenderadresse raus"},
	{"id": "befund", "text": "Befund: primäre Adresse von t.kaiser und m.roth ist …@kanzleiberg.wolke365.de"},
	{"id": "neu", "text": "Postfächer neu angelegt"},
	{"id": "inst", "text": "Primäre Adresse auf …@kanzlei-berg.de gesetzt (t.kaiser, m.roth), alte Adresse bleibt Alias"},
	{"id": "test1", "text": "Test: Testmail kommt beim Mandanten mit kanzlei-berg.de an, Antwort an die alte Adresse wird zugestellt"},
	{"id": "kunde", "text": "Herr Brückner informiert: beide Konten korrigiert"},
]

var verbunden := false
var primaer := {"t.kaiser": "alt", "m.roth": "alt"}
var alias_alt := {"t.kaiser": true, "m.roth": true}
var befund_liste := false
var befund_adr := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Mandanten fragen, warum Herr Kaiser von einer komischen Adresse schreibt. Können Sie sich das ansehen?"


func auftrag_id() -> String:
	return "4.78"


func titel() -> String:
	return "Auftrag 4.78: „Mandanten bekommen Mails von einer komischen Adresse“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_478


func ticket_zeilen() -> Array:
	return ZEILEN_478


func ticket_nr() -> String:
	return "#20261225-478"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func _adr(sam: String, art: String) -> String:
	return sam + ("@kanzlei-berg.de" if art == "neu" else "@kanzleiberg.wolke365.de")


func _wer(al: String) -> String:
	for s in NAMEN:
		if s in al or s.replace(".", "") in al:
			return s
	return ""


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	var cmdlet := str(args[0]).to_lower()
	if not cmdlet in ["connect-exchangeonline", "get-mailbox", "set-mailbox"]:
		return null
	Game.add_time(8, "netz")
	if cmdlet == "connect-exchangeonline":
		Game.add_time(20, "netz")
		verbunden = true
		log_event("Connect-ExchangeOnline (adm.systemhaus)")
		return "\nAnmeldung als adm.systemhaus@kanzlei-berg.de ... (Mehrstufige Authentifizierung bestätigt)\n----------------------------------------------------------------------------------------\nThis V3 EXO PowerShell module contains new REST API backed Exchange Online cmdlets.\n----------------------------------------------------------------------------------------"
	if not verbunden:
		return "%s : Die Benennung \"%s\" wurde nicht als Name eines Cmdlet, einer Funktion, einer Skriptdatei oder eines ausführbaren\nProgramms erkannt. (Erst mit Connect-ExchangeOnline verbinden.)" % [args[0], args[0]]
	var wer := _wer(al)
	if cmdlet == "get-mailbox":
		if wer == "":
			befund_liste = true
			log_event("Get-Mailbox: primäre Adressen")
			return "\nName           PrimarySmtpAddress\n----           ------------------\nKatrin Berg    k.berg@kanzlei-berg.de\nThomas Kaiser  %s\nSabine Lorenz  s.lorenz@kanzlei-berg.de\nHanna Hahn     h.hahn@kanzlei-berg.de\nMiriam Roth    %s\nInfo           info@kanzlei-berg.de" % [_adr("t.kaiser", primaer["t.kaiser"]), _adr("m.roth", primaer["m.roth"])]
		befund_adr = true
		log_event("EmailAddresses %s" % wer)
		var p: String = primaer[wer]
		var t := "\nSMTP:" + _adr(wer, p)
		if p == "alt":
			t += "\nsmtp:" + _adr(wer, "neu")
		elif alias_alt[wer]:
			t += "\nsmtp:" + _adr(wer, "alt")
		return t
	if wer == "":
		return "Set-Mailbox : Der Vorgang konnte nicht ausgeführt werden, weil das Objekt nicht gefunden wurde."
	if "-windowsemailaddress" in al and "@kanzlei-berg.de" in al:
		primaer[wer] = "neu"
		test_ok = false
		log_event("WindowsEmailAddress %s" % _adr(wer, "neu"))
		return ""
	if "-emailaddresses" in al and "smtp:" + wer + "@kanzlei-berg.de" in al:
		if "@{add" in al:
			return "Set-Mailbox : Die Adresse ist bereits vorhanden."
		primaer[wer] = "neu"
		if alias_alt[wer] and not "wolke365" in al:
			alias_alt[wer] = false
			malus.append([-10, "Adressliste von %s ersetzt – die alte Adresse stellt nicht mehr zu, Antworten der Mandanten kommen zurück." % wer])
			log_event("EmailAddresses ersetzt (%s, Falle)" % wer)
		test_ok = false
		return ""
	return "Set-Mailbox : Keine Änderung. (Beispiel: Set-Mailbox t.kaiser -WindowsEmailAddress t.kaiser@kanzlei-berg.de)"


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testmail von Herrn Kaiser und Frau Roth an einen Mandanten, Antwort an die alte Adresse", testmail])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testmail() -> void:
	Game.add_time(90, "netz")
	var t: Array = []
	for s in ["t.kaiser", "m.roth"]:
		var e := "%s: Absender %s" % [NAMEN[s], _adr(s, primaer[s])]
		if primaer[s] == "neu":
			e += ", Antwort an die alte Adresse " + ("zugestellt" if alias_alt[s] else "550 5.1.10 unzustellbar")
		t.append(e)
	last_line = "Mandant: " + " · ".join(t)
	if _behoben() and not test_ok:
		test_ok = true
		log_event("Testmails: richtige Absender, alte Adresse stellt zu")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (zwei Konten korrigiert)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Kaiser und Roth also. Ich sage den beiden Mandanten, dass die Mails echt waren."
	log_event("Büroleitung informiert (Absenderadressen)")
	talk_customer()


func _behoben() -> bool:
	return primaer["t.kaiser"] == "neu" and primaer["m.roth"] == "neu" and alias_alt["t.kaiser"] and alias_alt["m.roth"]


func _ursache_bekannt() -> bool:
	return befund_liste and befund_adr


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_liste:
		return "powershell Get-Mailbox | Select Name,PrimarySmtpAddress"
	if primaer["t.kaiser"] == "alt":
		return "powershell Set-Mailbox t.kaiser -WindowsEmailAddress t.kaiser@kanzlei-berg.de"
	if primaer["m.roth"] == "alt":
		return "powershell Set-Mailbox m.roth -WindowsEmailAddress m.roth@kanzlei-berg.de"
	if not test_ok:
		return "Gespräch: Testmail"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_liste:
		return "Nicht nur Herrn Kaiser prüfen: Wer wurde noch vor der Domänenbestätigung angelegt?"
	return "SMTP: in Großbuchstaben ist die primäre Adresse. -WindowsEmailAddress setzt sie und lässt die alte als Alias stehen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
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
	var bronze: bool = primaer["t.kaiser"] == "neu"
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("alt") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Herr Kaiser schreibt mit kanzlei-berg.de"],
		[_behoben(), "Beide Konten korrigiert, alte Adressen bleiben Alias"],
		[test_ok, "Funktionstest: Testmail und Antwort an die alte Adresse"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: alle Postfächer und Adresslisten geprüft"],
		[asked.has("alt"), "Weiterverwendung der alten Adresse geklärt"],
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
	var s := "Fragen: was (Absender kanzleiberg.wolke365.de), wer noch (Frau Roth), alte Adresse (muss zustellen). Postfächer nicht neu anlegen. "
	s += "cmd: powershell Connect-ExchangeOnline, Get-Mailbox | Select Name,PrimarySmtpAddress (t.kaiser, m.roth), "
	s += "Get-Mailbox t.kaiser | Select -ExpandProperty EmailAddresses, Set-Mailbox t.kaiser -WindowsEmailAddress t.kaiser@kanzlei-berg.de, ebenso m.roth. "
	s += "Nicht -EmailAddresses \"SMTP:…\" (ersetzt die Liste). Testmail, Ticket, Herrn Brückner informieren."
	return s
