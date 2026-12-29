class_name Fall469
extends FallAdmin
## Auftrag 4.69: „Pläne vom Architekten kommen nicht an“ – Herr Kaiser (t.kaiser) betreut den Kanzleiumbau; der
## Architekt schickt Pläne als PDF (48 MB) und bekommt einen Unzustellbarkeitsbericht 550 5.2.3
## RESOLVER.RST.RecipSizeLimit. Das Postfach hat die Standardgrenzen (Senden 35 MB, Empfangen 36 MB). Anhänge wachsen
## durch die Kodierung um rund ein Drittel: 48 MB Datei = etwa 64 MB Nachricht.
## Methode: Unzustellbarkeitsbericht lesen (Gespräch), `powershell Connect-ExchangeOnline`, `Get-Mailbox t.kaiser |
## Format-List MaxSendSize,MaxReceiveSize`, `Set-Mailbox t.kaiser -MaxReceiveSize 70MB` (höchstens 150 MB; 50 MB reicht
## wegen der Kodierung nicht), erneut senden lassen (Gespräch). Für alle Postfächer = Bronze, Fangfrage „zippen“.
## Fehlerbild: adm-mailgroesse. Keine Koordinaten.

const DATEI_MB := 48
const NACHRICHT_MB := 64
const STANDARD_EMPF := 36
const STANDARD_SEND := 35

const FRAGEN_469 := [
	{"id": "was", "frage": "Was bekommt der Architekt zurück?",
		"antwort": "Eine Fehlermail – irgendwas mit „zu groß für diesen Empfänger“. Kleine Mails von ihm kommen an.",
		"notiz": "Nur große Mails scheitern, Fehlermail beim Absender."},
	{"id": "groesse", "frage": "Wie groß sind die Pläne?",
		"antwort": "Das PDF hat 48 Megabyte, sagt er. Bei seinem Anbieter darf er bis 100 Megabyte verschicken.",
		"notiz": "Datei 48 MB, Absender darf bis 100 MB senden."},
	{"id": "wer", "frage": "Wer braucht so große Mails – alle oder nur Herr Kaiser?",
		"antwort": "Nur Herr Kaiser, der macht den Umbau. Die anderen sollen ruhig bei der normalen Grenze bleiben.",
		"notiz": "Nur t.kaiser bekommt eine höhere Grenze."},
	# Fangfrage
	{"id": "zip", "falle": true, "frage": "Der Architekt soll die Pläne einfach zippen, dann passt es.",
		"antwort": "Hat er schon probiert. Das ZIP war 46 Megabyte – PDFs sind schon komprimiert.",
		"notiz": "Falle: ZIP spart bei PDF fast nichts."},
]

const ZEILEN_469 := [
	{"id": "fa", "text": "Auftrag: Mails mit großen Plänen an t.kaiser kommen zurück"},
	{"id": "befund", "text": "Befund: 550 5.2.3 RecipSizeLimit, MaxReceiveSize 36 MB; Nachricht durch Kodierung ca. 64 MB"},
	{"id": "zip", "text": "Architekt schickt die Pläne gezippt"},
	{"id": "inst", "text": "MaxReceiveSize für t.kaiser auf 70 MB erhöht, übrige Postfächer unverändert"},
	{"id": "test1", "text": "Test: Architekt sendet erneut, Pläne kommen an"},
	{"id": "kunde", "text": "Herr Brückner informiert: Grenze gilt nur für Herrn Kaiser, über 150 MB nur per Freigabelink"},
]

var verbunden := false
var empf_kaiser := STANDARD_EMPF
var empf_alle := STANDARD_EMPF
var befund_ndr := false
var befund_mb := false
var test_ok := false
var versuche := 0


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Unser Architekt schickt Herrn Kaiser die Umbaupläne, und die Mail kommt immer zurück. Können Sie das lösen?"


func auftrag_id() -> String:
	return "4.69"


func titel() -> String:
	return "Auftrag 4.69: „Pläne vom Architekten kommen nicht an“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_469


func ticket_zeilen() -> Array:
	return ZEILEN_469


func ticket_nr() -> String:
	return "#20261224-469"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


## „70MB“, „70 MB“ oder „70000KB“ in MB umrechnen; -1 = unlesbar.
static func _mb_aus(wert: String) -> int:
	var w := wert.to_lower().replace("\"", "").replace("'", "").strip_edges()
	if w.ends_with("gb"):
		return int(w.trim_suffix("gb")) * 1024
	if w.ends_with("mb"):
		return int(w.trim_suffix("mb"))
	if w.ends_with("kb"):
		return int(w.trim_suffix("kb")) / 1024
	if w.is_valid_int():
		return int(w) / (1024 * 1024)
	return -1


func _mb_text(sam: String, name: String, empf: int) -> String:
	return "\nName           : %s\nAlias          : %s\nMaxSendSize    : %d MB (%s bytes)\nMaxReceiveSize : %d MB (%s bytes)" % [name, sam, STANDARD_SEND, _bytes(STANDARD_SEND), empf, _bytes(empf)]


static func _bytes(mb: int) -> String:
	var b := str(mb * 1048576)
	var t := ""
	while b.length() > 3:
		t = "." + b.substr(b.length() - 3) + t
		b = b.substr(0, b.length() - 3)
	return b + t


## Exchange-Online-Cmdlets über cmd (powershell …). Die Verbindung gilt für den Rest des Falls.
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower()
	var cmdlet := str(args[0]).to_lower()
	if cmdlet == "get-mailbox" and "| set-mailbox" in al:
		cmdlet = "set-mailbox-alle"
	if not cmdlet in ["connect-exchangeonline", "get-mailbox", "set-mailbox", "set-mailbox-alle", "disconnect-exchangeonline"]:
		return null
	Game.add_time(8, "netz")
	if cmdlet == "connect-exchangeonline":
		Game.add_time(20, "netz")
		verbunden = true
		log_event("Connect-ExchangeOnline (adm.systemhaus)")
		return "\nAnmeldung als adm.systemhaus@kanzlei-berg.de … (Mehrstufige Authentifizierung bestätigt)\n----------------------------------------------------------------------------------------\nThis V3 EXO PowerShell module contains new REST API backed Exchange Online cmdlets.\n----------------------------------------------------------------------------------------"
	if cmdlet == "disconnect-exchangeonline":
		verbunden = false
		return ""
	if not verbunden:
		return "%s : Die Benennung \"%s\" wurde nicht als Name eines Cmdlet, einer Funktion, einer Skriptdatei oder eines ausführbaren\nProgramms erkannt. (Erst mit Connect-ExchangeOnline verbinden.)" % [args[0], args[0]]
	if cmdlet == "get-mailbox":
		if "kaiser" in al:
			if empf_kaiser == STANDARD_EMPF and not befund_mb:
				befund_mb = true
				log_event("Get-Mailbox t.kaiser: MaxReceiveSize %d MB" % STANDARD_EMPF)
			return _mb_text("t.kaiser", "Thomas Kaiser", empf_kaiser)
		if "lorenz" in al:
			return _mb_text("s.lorenz", "Sabine Lorenz", empf_alle)
		return "\nName           Alias     MaxReceiveSize\n----           -----     --------------\nKatrin Berg    k.berg    %d MB\nHanna Hahn     h.hahn    %d MB\nThomas Kaiser  t.kaiser  %d MB\nSabine Lorenz  s.lorenz  %d MB" % [empf_alle, empf_alle, empf_kaiser, empf_alle]
	if not "-maxreceivesize" in al:
		return ""
	var toks: Array = args.map(func(a): return str(a).to_lower())
	var idx: int = toks.find("-maxreceivesize")
	if idx < 0 or idx + 1 >= toks.size():
		return "Set-Mailbox : Für den Parameter \"MaxReceiveSize\" fehlt ein Argument."
	var w := str(toks[idx + 1])
	if idx + 2 < toks.size() and str(toks[idx + 2]) in ["mb", "kb", "gb"]:
		w += str(toks[idx + 2])
	var mb := _mb_aus(w)
	if mb < 0:
		return "Set-Mailbox : Der Wert \"%s\" kann nicht konvertiert werden. Beispiel: 70MB" % w
	if mb > 150:
		return "Set-Mailbox : Der Wert für MaxReceiveSize darf 150 MB nicht überschreiten."
	if cmdlet == "set-mailbox-alle":
		empf_alle = mb
		empf_kaiser = mb
		test_ok = false
		log_event("MaxReceiveSize für alle Postfächer: %d MB" % mb)
		return ""
	if "kaiser" in al:
		empf_kaiser = mb
		test_ok = false
		log_event("Set-Mailbox t.kaiser -MaxReceiveSize %d MB" % mb)
		return ""
	return "Set-Mailbox : Der Vorgang konnte nicht ausgeführt werden, weil das Objekt nicht gefunden wurde."


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Unzustellbarkeitsbericht des Architekten ansehen", ndr])
	opts.append(["Architekten bitten, die Pläne erneut zu senden", erneut])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func ndr() -> void:
	Game.add_time(45, "sicht")
	befund_ndr = true
	last_line = "Weitergeleitet vom Architekten: „Remote Server returned '550 5.2.3 RESOLVER.RST.RecipSizeLimit; message too large for this recipient'. Message size: %d MB, recipient limit: %d MB.“" % [NACHRICHT_MB, STANDARD_EMPF]
	log_event("Unzustellbarkeitsbericht: 550 5.2.3 RecipSizeLimit, %d MB Nachricht" % NACHRICHT_MB)
	talk_customer()


func erneut() -> void:
	Game.add_time(120, "sicht")
	versuche += 1
	if empf_kaiser >= NACHRICHT_MB:
		last_line = "Herr Kaiser: „Da sind sie – drei Pläne, alles lesbar.“"
		if not test_ok:
			test_ok = true
			log_event("Test: Pläne bei t.kaiser angekommen (%d MB Grenze)" % empf_kaiser)
	else:
		last_line = "Wieder zurück: „550 5.2.3 … message too large for this recipient. Message size: %d MB, recipient limit: %d MB.“" % [NACHRICHT_MB, empf_kaiser]
		log_event("Erneut gesendet: zu groß (Grenze %d MB)" % empf_kaiser)
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Grenze nur für Herrn Kaiser, Freigabelink)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Verstanden: Herr Kaiser kann jetzt größere Pläne bekommen, die anderen nicht. Und richtig große Sachen künftig als Link."
	log_event("Büroleitung informiert (Grenze, Kodierung, Freigabelink)")
	talk_customer()


func _behoben() -> bool:
	return empf_kaiser >= NACHRICHT_MB and empf_alle == STANDARD_EMPF


func _ursache_bekannt() -> bool:
	return befund_ndr and befund_mb and asked.has("groesse")


func admin_ziel() -> String:
	if not befund_ndr:
		return "Gespräch: Unzustellbarkeitsbericht ansehen"
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_mb:
		return "powershell Get-Mailbox t.kaiser | Format-List MaxSendSize,MaxReceiveSize"
	if empf_kaiser < NACHRICHT_MB:
		return "powershell Set-Mailbox t.kaiser -MaxReceiveSize <Größe> (Kodierung: rund ein Drittel mehr)"
	if not test_ok:
		return "Gespräch: Architekten erneut senden lassen"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_mb:
		return "Jedes Postfach hat eine Empfangsgrenze. Der Unzustellbarkeitsbericht nennt Nachrichtengröße und Grenze."
	return "Anhänge werden für den Versand kodiert und wachsen dabei um rund ein Drittel. Nur das Postfach von Herrn Kaiser anheben."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"zip":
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
	var bronze: bool = empf_kaiser >= NACHRICHT_MB
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("wer") and versuche <= 1 and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Pläne können bei Herrn Kaiser ankommen"],
		[_behoben(), "Grenze nur für Herrn Kaiser angehoben, übrige Postfächer unverändert"],
		[test_ok, "Funktionstest: Architekt sendet erneut, Pläne kommen an"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Bericht, Grenze und Nachrichtengröße belegt"],
		[asked.has("wer") and versuche <= 1, "Umfang geklärt, Architekt nur einmal erneut bemüht"],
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
	var s := "Fragen: was kommt zurück, wie groß (48 MB), wer braucht das (nur Herr Kaiser). Nicht zippen lassen. "
	s += "Bericht lesen: 550 5.2.3, Nachricht %d MB, Grenze %d MB. Admin-PC, cmd: powershell Connect-ExchangeOnline; Get-Mailbox t.kaiser | Format-List MaxSendSize,MaxReceiveSize. " % [NACHRICHT_MB, STANDARD_EMPF]
	s += "Set-Mailbox t.kaiser -MaxReceiveSize 70MB (50 MB reicht wegen der Kodierung nicht, nicht für alle). Architekten erneut senden lassen. Ticket, Herrn Brückner informieren."
	return s
