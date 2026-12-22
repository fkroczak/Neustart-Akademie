class_name Fall42
extends FallAdmin
## Auftrag 4.2: „Passwort vergessen, Konto gesperrt“ – Herr Kaiser (Kanzlei Berg) hat nach dem Urlaub sein
## Kennwort vergessen und das Konto mit fünf Fehlversuchen gesperrt (Kontosperrungsrichtlinie). Er steht selbst
## am Tresen. Methode: Identität prüfen (Ausweis), in dsa.msc Kontostatus ansehen, Kennwort zurücksetzen mit
## „Kontosperre aufheben“ und Änderungspflicht, Startkennwort persönlich übergeben. Falle: Wunschkennwort am
## Tresen festlegen. Fehlerkatalog: adm-kennwort-gesperrt. Keine Koordinaten.

const SAM := "t.kaiser"

const FRAGEN_42 := [
	{"id": "was", "frage": "Was passiert, wenn Sie sich anmelden?",
		"antwort": "Erst hieß es „Kennwort falsch“, jetzt „Das Konto wurde gesperrt“. Ich war drei Wochen im Urlaub …",
		"notiz": "Kontosperre nach Fehlversuchen (Kontosperrungsrichtlinie). Kennwort vergessen."},
	{"id": "ausweis", "frage": "Können Sie sich bitte ausweisen?",
		"antwort": "Natürlich, hier ist mein Personalausweis. Thomas Kaiser.",
		"notiz": "Identität geprüft: Personalausweis Thomas Kaiser, passt zum Konto t.kaiser (Rechtsanwalt)."},
	{"id": "andere", "frage": "Betrifft es nur Ihren PC oder auch andere Geräte?",
		"antwort": "Auf dem Handy kommen auch keine Mails mehr. Das Handy fragt ständig nach dem Kennwort.",
		"notiz": "Das Handy versucht es mit dem alten Kennwort weiter: nach dem Zurücksetzen dort neu anmelden, sonst sperrt es das Konto erneut."},
	# Fangfrage
	{"id": "wunsch", "falle": true, "frage": "Welches Kennwort hätten Sie denn gern? Dann stelle ich das gleich ein.",
		"antwort": "Oh, gern „Kaiser2026“, das kann ich mir merken!",
		"notiz": "Falle: Kein Wunschkennwort laut am Tresen vergeben. Startkennwort nach Richtlinie, Änderungspflicht – das eigene Kennwort wählt der Benutzer selbst."},
]

const ZEILEN_42 := [
	{"id": "fa", "text": "Anfrage: Herr Kaiser, Konto t.kaiser gesperrt, Kennwort vergessen"},
	{"id": "id", "text": "Identität geprüft (Personalausweis)"},
	{"id": "befund", "text": "Befund dsa.msc: Konto t.kaiser nach 5 Fehlversuchen gesperrt"},
	{"id": "loesch", "text": "Konto gelöscht und neu angelegt"},
	{"id": "inst", "text": "Kennwort zurückgesetzt, Kontosperre aufgehoben, Änderung bei der nächsten Anmeldung erzwungen"},
	{"id": "kunde", "text": "Herrn Kaiser informiert: am PC neues Kennwort wählen, danach auf dem Handy neu anmelden"},
]

var befund := false   ## Kontostatus (gesperrt) vor dem Zurücksetzen angesehen


func _init() -> void:
	last_line = "Guten Tag, Kaiser von der Kanzlei Berg. Ich komme nicht mehr an meinen PC – gesperrt!"


func auftrag_id() -> String:
	return "4.2"


func titel() -> String:
	return "Auftrag 4.2: „Passwort vergessen, Konto gesperrt“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_42


func ticket_zeilen() -> Array:
	return ZEILEN_42


func ticket_nr() -> String:
	return "#20261222-42"


func kunde() -> Dictionary:
	return {"name": "Herr Kaiser", "kuerzel": "TK", "rolle": "Kanzlei Berg · Rechtsanwalt",
		"info": "Herr Kaiser, Rechtsanwalt in der Kanzlei Berg. Nach dem Urlaub ist sein Konto gesperrt.", "farbe": Color(0.35, 0.35, 0.4)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	var b = d.finde(SAM)
	b["gesperrt"] = true
	b["fehlversuche"] = 5
	return d


func informieren_text() -> String:
	return "Startkennwort persönlich übergeben, Handy-Hinweis"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Also am PC ein eigenes neues Kennwort und dann aufs Handy. Verstanden, danke!"
	log_event("Herrn Kaiser informiert (neues Kennwort selbst wählen, Handy neu anmelden)")
	talk_customer()


func ad_eigenschaften(sam: String) -> void:
	var b = domaene.finde(SAM)
	if sam == SAM and b["gesperrt"] and not befund:
		befund = true
		log_event("Befund: t.kaiser gesperrt (5 Fehlversuche)")


func _identitaet() -> bool:
	return asked.has("ausweis")


func _behoben() -> bool:
	var b = domaene.finde(SAM)
	return b != null and not b["gesperrt"] and b["aktiviert"] and b["kennwort"] != "(gesetzt)"


func ad_geaendert(art: String, sam: String, _detail: String) -> void:
	if sam == SAM and art == "Kennwort zurückgesetzt" and not _identitaet():
		malus.append([-15, "Kennwort zurückgesetzt, ohne die Identität zu prüfen (Social Engineering!)."])


func admin_ziel() -> String:
	if not _identitaet():
		return "Erst die Identität prüfen: Ist das wirklich Herr Kaiser?"
	if not _behoben():
		return "t.kaiser: Eigenschaften (Status), dann „Kennwort zurücksetzen“ mit „Kontosperre aufheben“."
	return "Ticket [N], Startkennwort persönlich übergeben, Rückmeldung."


func admin_tipp() -> String:
	if not _identitaet():
		return "Vor jedem Zurücksetzen: Ausweis zeigen lassen oder Rückruf an die bekannte Nummer."
	if not _behoben():
		return "OU Mitarbeiter > t.kaiser > „Kennwort zurücksetzen“: Startkennwort nach Richtlinie, beide Haken (ändern, Sperre aufheben)."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	var b = domaene.finde(SAM)
	match id:
		"fa":
			return true
		"id":
			return _identitaet()
		"befund":
			return befund
		"inst":
			return _behoben() and b["aendern"]
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var b = domaene.finde(SAM)
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false) and doc.get("id", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _identitaet() and b["aendern"] and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Konto entsperrt, neues Startkennwort gesetzt"],
		[_identitaet(), "Identität vor dem Zurücksetzen geprüft"],
		[b != null and b["aendern"], "Änderung bei der nächsten Anmeldung erzwungen"],
		[doc_core, "Ticket: Anfrage, Identitätsprüfung und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[befund and doc.get("befund", false), "Sonderleistung: Kontostatus vorher geprüft und dokumentiert"],
		[informed, "Herrn Kaiser informiert (eigenes Kennwort, Handy)"],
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
	var s := "Fragen stellen und vor allem die Identität prüfen (Ausweis; am Telefon: Rückruf an die bekannte Nummer). Kein Wunschkennwort am Tresen. "
	s += "Admin-PC, dsa.msc, OU Mitarbeiter, t.kaiser: Eigenschaften zeigen „gesperrt nach 5 Fehlversuchen“. "
	s += "„Kennwort zurücksetzen“: Startkennwort nach Richtlinie, „muss Kennwort ändern“ und „Kontosperre aufheben“ anhaken. "
	s += "Startkennwort persönlich übergeben, Hinweis: Handy mit dem neuen Kennwort neu anmelden, sonst sperrt es das Konto wieder. Ticket, Rückmeldung."
	return s
