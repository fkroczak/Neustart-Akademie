class_name Fall425
extends FallAdmin
## Auftrag 4.25: „Werkstudentin kann sich nicht mehr anmelden“ – Lena Weber (l.weber) ist befristet angestellt;
## ihr Konto lief gestern ab („Konto läuft ab: Ende des …“). Der Vertrag ist laut Personalabteilung um ein halbes
## Jahr verlängert. Methode: Eigenschaften (Status „Abgelaufen“, Ablaufdatum), Vertragsende erfragen, Kontoablauf
## auf das neue Vertragsende setzen, Status prüfen. Fallen: Kennwort zurücksetzen; „Nie“ (befristete Konten laufen
## immer ab). Fehlerbild: adm-konto-abgelaufen. Keine Koordinaten (Admin-PC von FallAdmin).

const SAM := "l.weber"
const NEU_TAGE := 181   ## neues Vertragsende laut Personalabteilung

const FRAGEN_425 := [
	{"id": "was", "frage": "Was erscheint bei der Anmeldung?",
		"antwort": "„Das Konto dieses Benutzers ist abgelaufen. Wenden Sie sich an den Systemadministrator.“ Das Kennwort stimmt aber!",
		"notiz": "Meldung „Konto abgelaufen“ – nicht Kennwort, nicht Sperre: Kontoablaufdatum prüfen."},
	{"id": "vertrag", "frage": "Wurde der Vertrag von Frau Weber verlängert? Bis wann?",
		"antwort": "Ja, die Personalabteilung hat um ein halbes Jahr verlängert – bis Ende DATUM. Die Mail habe ich hier.",
		"notiz": "Vertrag verlängert bis Ende DATUM (Mail der Personalabteilung)."},
	{"id": "wer", "frage": "Wer bittet um die Freischaltung?",
		"antwort": "Ich als Büroleitung. Frau Weber sitzt nebenan und wartet.",
		"notiz": "Auftrag von der Büroleitung (berechtigt), nicht von der Werkstudentin selbst."},
	# Fangfrage
	{"id": "nie", "falle": true, "frage": "Soll ich ihr Konto einfach auf „läuft nie ab“ stellen?",
		"antwort": "Hm, dann vergessen wir es vielleicht, wenn sie wirklich geht. Lieber nicht.",
		"notiz": "Falle: Befristete Konten laufen mit dem Vertrag ab – sonst bleiben Zugänge nach dem Ausscheiden offen."},
]

const ZEILEN_425 := [
	{"id": "fa", "text": "Anfrage: Werkstudentin l.weber kann sich nicht anmelden („Konto abgelaufen“)"},
	{"id": "befund", "text": "Befund dsa.msc: Status Abgelaufen, Kontoablauf gestern (Vertragsende)"},
	{"id": "kennwort", "text": "Kennwort zurückgesetzt"},
	{"id": "nie", "text": "Konto auf „läuft nie ab“ gestellt"},
	{"id": "inst", "text": "Kontoablauf auf das neue Vertragsende gesetzt (Mail der Personalabteilung)"},
	{"id": "test1", "text": "Test: Eigenschaften zeigen Status Aktiv"},
	{"id": "kunde", "text": "Büroleitung informiert: bei jeder Verlängerung das IT-Team benachrichtigen"},
]

var befund := false
var getestet := false


func _init() -> void:
	last_line = "Hallo, Brückner von der Kanzlei Berg. Unsere Werkstudentin Frau Weber kommt heute nicht an ihren PC."


func auftrag_id() -> String:
	return "4.25"


func titel() -> String:
	return "Auftrag 4.25: „Werkstudentin kann sich nicht mehr anmelden“"


func richtzeit() -> float:
	return 600.0


func fragen() -> Array:
	var r: Array = []
	for q in FRAGEN_425:
		var k: Dictionary = q.duplicate()
		k["antwort"] = str(k["antwort"]).replace("DATUM", KundenWeb.datum(NEU_TAGE))
		k["notiz"] = str(k["notiz"]).replace("DATUM", KundenWeb.datum(NEU_TAGE))
		r.append(k)
	return r


func ticket_zeilen() -> Array:
	return ZEILEN_425


func ticket_nr() -> String:
	return "#20261222-425"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg. Die Werkstudentin kann sich nicht anmelden.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	var b := Kundendomaene._b("Lena", "Weber", SAM, Kundendomaene.OU_MA, ["Alle Mitarbeiter", "Sekretariat"], "Werkstudentin (befristet)")
	b["ablauf_tage"] = -1
	d.benutzer.append(b)
	return d


func ablauf_vorschlaege() -> Array:
	return [NEU_TAGE - 30, NEU_TAGE, 365]


func _b() -> Dictionary:
	return domaene.finde(SAM)


func _richtig() -> bool:
	return _b().get("ablauf_tage") != null and int(_b()["ablauf_tage"]) == NEU_TAGE


func _behoben() -> bool:
	return Kundendomaene.status(_b()) == "Aktiv"


func ad_eigenschaften(sam: String) -> void:
	if sam != SAM:
		return
	if Kundendomaene.status(_b()) == "Abgelaufen" and not befund:
		befund = true
		log_event("Befund: l.weber Status Abgelaufen (Kontoablauf gestern)")
	elif _behoben() and _richtig() and not getestet:
		getestet = true
		log_event("Funktionstest: l.weber Status Aktiv, Ablauf Ende %s" % KundenWeb.datum(NEU_TAGE))


func ad_geaendert(art: String, sam: String, _detail: String) -> void:
	if sam != SAM:
		return
	if art == "Kontoablauf geändert" and _b().get("ablauf_tage") == null:
		malus.append([-10, "Befristetes Konto auf „läuft nie ab“ gestellt"])
	if art == "Kennwort zurückgesetzt":
		malus.append([-5, "Kennwort ohne Grund zurückgesetzt (Ursache war der Kontoablauf)"])


func informieren_text() -> String:
	return "Hinweis: Verlängerungen an die IT melden"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Gut, ich sage der Personalabteilung, dass sie euch bei Verlängerungen gleich Bescheid gibt. Danke!"
	log_event("Büroleitung informiert (Verlängerungen melden)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund or _behoben()


func admin_ziel() -> String:
	if not _behoben():
		return "dsa.msc: l.weber (Mitarbeiter) – Eigenschaften: Status und „Konto läuft ab“ prüfen."
	if not getestet:
		return "Prüfen: Eigenschaften von l.weber erneut öffnen."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund:
		return "„Abgelaufen“ ist weder Kennwort noch Sperre: Eigenschaften zeigen das Ablaufdatum."
	if not _behoben():
		return "Wie lange gilt der neue Vertrag? Frag die Büroleitung, dann „Kontoablauf …“ auf genau dieses Datum."
	return "Eigenschaften erneut öffnen – Status Aktiv? Dann Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"nie":
			return _b().has("ablauf_tage") and _b()["ablauf_tage"] == null
		"inst":
			return _richtig()
		"test1":
			return getestet
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _richtig() and getestet and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and befund and asked.has("vertrag") and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "l.weber kann sich wieder anmelden (Status Aktiv)"],
		[_richtig(), "Kontoablauf = neues Vertragsende"],
		[getestet, "Funktionstest: Eigenschaften geprüft"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[befund and asked.has("vertrag") and doc.get("befund", false), "Sonderleistung: Ursache belegt, Vertragsende erfragt"],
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
	var s := "Fragen: welche Meldung (Konto abgelaufen), wer beauftragt (Büroleitung), bis wann läuft der neue Vertrag? Nicht „läuft nie ab“. "
	s += "dsa.msc, OU Mitarbeiter, l.weber, Eigenschaften: Status Abgelaufen, Konto läuft ab: gestern. Kein Kennwort zurücksetzen – das ist nicht die Ursache. "
	s += "„Kontoablauf …“: Ende des %s (neues Vertragsende). Eigenschaften erneut: Aktiv. Ticket, Büroleitung bitten, Verlängerungen künftig zu melden." % KundenWeb.datum(NEU_TAGE)
	return s
