class_name Fall427
extends FallAdmin
## Auftrag 4.27: „Mandanten bekommen Mails, die ich nie geschrieben habe“ – Herr Kaiser (Kanzlei Berg) hat am
## Sonntagabend auf einer gefälschten Anmeldeseite („Ihr Postfach ist voll“) sein Kennwort eingegeben. Die
## mehrstufige Anmeldung war seit dem Handywechsel im November ausgenommen. Der Angreifer hat sich angemeldet,
## Mandanten eine „neue Bankverbindung“ geschickt und eine versteckte Posteingangsregel angelegt, die Rückfragen in
## den Ordner „RSS-Abonnements“ verschiebt (typisches Muster bei Business-E-Mail-Compromise).
## Methode: Anmeldeprotokoll lesen, Kennwort zurücksetzen UND alle Sitzungen widerrufen (sonst bleibt der Angreifer
## mit seinem Token drin), Regel finden und löschen, MFA wieder verlangen, Anmeldung am Tresen testen, Herrn Kaiser
## auf Mandanten-Warnung und Meldung an die Datenschutzbeauftragte (72 Stunden, Art. 33 DSGVO) hinweisen.
## Fallen: verdächtige Mails löschen (Beweise), nur das Kennwort ändern. Fehlerkatalog: adm-konto-kompromittiert.
## Keine Koordinaten.

const SAM := "t.kaiser"
const REGEL := {"name": ".", "wenn": "Betreff oder Text enthält „Bankverbindung“, „IBAN“ oder „Überweisung“",
	"dann": "In Ordner „RSS-Abonnements“ verschieben, als gelesen markieren, keine weiteren Regeln"}
const ANGREIFER := "Browser · IP 203.0.113.77 · Standort: Ausland"

const FRAGEN_427 := [
	{"id": "was", "frage": "Was ist genau passiert?",
		"antwort": "Zwei Mandanten haben heute früh angerufen: Sie hätten von mir eine Mail mit unserer neuen Bankverbindung bekommen. Die hab ich nie geschrieben!",
		"notiz": "Mandanten erhielten von t.kaiser Mails mit falscher Bankverbindung – Verdacht: Konto übernommen."},
	{"id": "link", "frage": "Haben Sie zuletzt auf einen Link geklickt und Ihr Kennwort eingegeben?",
		"antwort": "Sonntagabend kam eine Mail, mein Postfach sei voll, ich solle mich bestätigen … ich hab mich da kurz angemeldet. Oh nein.",
		"notiz": "Phishing-Mail „Postfach voll“ am So 21.12. abends, Kennwort auf der falschen Seite eingegeben."},
	{"id": "app", "frage": "Fragt die Anmeldung bei Ihnen nach der Authenticator-App?",
		"antwort": "Seit dem Handywechsel im November nicht mehr. Herr Aydin hat das „vorübergehend“ ausgeschaltet.",
		"notiz": "t.kaiser seit November von der MFA ausgenommen: Das Kennwort allein reichte dem Angreifer."},
	# Fangfrage
	{"id": "loeschen", "falle": true, "frage": "Soll ich die gefälschten Mails gleich aus Ihren Gesendeten löschen?",
		"antwort": "Ja, bitte weg damit. Das ist mir so peinlich.",
		"notiz": "Falle: Die Mails sind Beweismittel für Mandanten, Versicherung und Anzeige. Nicht löschen, sichern."},
]

const ZEILEN_427 := [
	{"id": "fa", "text": "Anfrage: Mandanten erhalten Mails mit falscher Bankverbindung von t.kaiser"},
	{"id": "befund", "text": "Befund Anmeldeprotokoll: Anmeldung 21.12. 23:41 aus dem Ausland (203.0.113.77), MFA war ausgenommen"},
	{"id": "regel", "text": "Versteckte Posteingangsregel „.“ gefunden und gelöscht (Rückfragen landeten in „RSS-Abonnements“)"},
	{"id": "kw", "text": "Kennwort zurückgesetzt und alle Sitzungen widerrufen"},
	{"id": "mfa", "text": "MFA wieder verlangt, App neu eingerichtet, Anmeldung getestet"},
	{"id": "virus", "text": "Virenscan auf KB-PC01: Schadsoftware entfernt"},
	{"id": "geloescht", "text": "Gefälschte Mails aus den Gesendeten Elementen gelöscht"},
	{"id": "kunde", "text": "Herr Kaiser informiert: Mandanten anrufen und warnen, Vorfall an die Datenschutzbeauftragte melden (72 Stunden)"},
]

var protokoll_gelesen := false
var regel_gesehen := false
var widerrufen := false
var widerrufen_nach_kw := false
var kw_gesetzt := false
var getestet := false


func _init() -> void:
	last_line = "Kaiser, Kanzlei Berg. Bei uns ist was Schlimmes passiert – Mandanten kriegen Mails von mir, die ich nie geschrieben habe."


func auftrag_id() -> String:
	return "4.27"


func titel() -> String:
	return "Auftrag 4.27: „Mails, die ich nie geschrieben habe“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_427


func ticket_zeilen() -> Array:
	return ZEILEN_427


func ticket_nr() -> String:
	return "#20261222-427"


func kunde() -> Dictionary:
	return {"name": "Herr Kaiser", "kuerzel": "TK", "rolle": "Kanzlei Berg · Rechtsanwalt",
		"info": "Thomas Kaiser ist Anwalt in der Kanzlei Berg. Mandanten haben von seiner Adresse Mails mit falscher Bankverbindung bekommen.",
		"farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	ad_geoeffnet_flag = true   # Arbeit im Admin Center, nicht in dsa.msc
	var d := Kundendomaene.neu()
	var b = d.wolke.finde(SAM)
	b["mfa"] = "aus"
	b["sitzungen"] = 3
	b["regeln"] = [REGEL.duplicate()]
	d.wolke.anmeldungen = [
		["21.12. 08:12", "t.kaiser", "KB-PC01 · Browser", "Erfolgreich"],
		["21.12. 17:55", "t.kaiser", "Handy · Mail-App", "Erfolgreich"],
		["21.12. 23:41", "t.kaiser", ANGREIFER, "Erfolgreich (nur Kennwort, MFA ausgenommen)"],
		["22.12. 02:13", "t.kaiser", ANGREIFER, "Erfolgreich (gespeicherte Sitzung)"],
		["22.12. 07:58", "s.lorenz", "KB-PC03 · Browser", "Erfolgreich"],
		["22.12. 08:04", "t.kaiser", "KB-PC01 · Browser", "Erfolgreich"],
	]
	return d


func _kaiser() -> Dictionary:
	return domaene.wolke.finde(SAM)


func _upn() -> String:
	return "%s@%s" % [SAM, KundenWolke.MANDANT]


func wolke_geoeffnet() -> void:
	log_event("Wolke 365 Admin Center geöffnet")


func anmeldungen_angesehen() -> void:
	if not protokoll_gelesen:
		protokoll_gelesen = true
		log_event("Anmeldeprotokoll gelesen: 21.12. 23:41 und 22.12. 02:13 Anmeldungen aus dem Ausland")


func mfa_angesehen(_upn: String) -> void:
	pass


func mail_einstellungen_angesehen(upn: String) -> void:
	if upn == _upn() and not _kaiser()["regeln"].is_empty() and not regel_gesehen:
		regel_gesehen = true
		log_event("E-Mail-Einstellungen t.kaiser: Posteingangsregel „.“ verschiebt Mails mit „Bankverbindung“ nach „RSS-Abonnements“")


func wolke_geaendert(art: String, upn: String, _detail: String) -> void:
	if upn != _upn():
		return
	match art:
		"Alle Sitzungen widerrufen":
			widerrufen = true
			if kw_gesetzt:
				widerrufen_nach_kw = true
		"Kennwort zurückgesetzt":
			kw_gesetzt = true
			# Widerrufen vor dem Zurücksetzen: Der Angreifer kann sich mit dem alten Kennwort neu anmelden.
			if widerrufen and not widerrufen_nach_kw:
				_angreifer_wieder()
		"Von der mehrstufigen Anmeldung ausgenommen":
			malus.append([-10, "MFA für t.kaiser erneut ausgenommen: Genau das hat den Angriff möglich gemacht."])


## Sitzungen vor dem Kennwortwechsel widerrufen: Der Angreifer kennt das alte Kennwort und war zwischendurch wieder drin.
func _angreifer_wieder() -> void:
	var b := _kaiser()
	b["sitzungen"] += 1
	domaene.wolke.anmeldungen.append(["22.12. jetzt", "t.kaiser", ANGREIFER, "Erfolgreich (nur Kennwort, MFA ausgenommen)"])
	log_event("Angreifer hat sich nach dem Widerrufen mit dem alten Kennwort neu angemeldet")


func _angreifer_draussen() -> bool:
	return kw_gesetzt and widerrufen_nach_kw


func _regel_weg() -> bool:
	return _kaiser()["regeln"].is_empty()


func _ursache_bekannt() -> bool:
	return protokoll_gelesen or asked.has("link")


## Herr Kaiser meldet sich am Tresen mit dem vorläufigen Kennwort an.
func anmeldung_testen() -> void:
	var b := _kaiser()
	add_time(180)
	if not b["kennwort_neu"]:
		last_line = "Mein altes Kennwort geht noch ganz normal. Muss das nicht geändert werden?"
		log_event("Funktionstest: Anmeldung mit altem Kennwort – Kennwort nicht zurückgesetzt")
	elif b["mfa"] == "neu":
		b["mfa"] = "App"
		b["mfa_geraet"] = "Handy"
		b["kennwort_neu"] = false
		b["sitzungen"] += 1
		getestet = true
		domaene.wolke.anmeldungen.append(["22.12. jetzt", "t.kaiser", "Handy · Authenticator-App", "Erfolgreich (Kennwort geändert, MFA eingerichtet)"])
		last_line = "Neues Kennwort vergeben, QR-Code gescannt, und jetzt fragt er wieder nach der App. Gut so."
		log_event("Funktionstest: neues Kennwort gesetzt, MFA eingerichtet, Anmeldung erfolgreich")
	else:
		b["kennwort_neu"] = false
		last_line = "Ich musste ein neues Kennwort setzen – aber nach der App fragt er immer noch nicht."
		log_event("Funktionstest: Anmeldung nur mit Kennwort, MFA weiter ausgenommen")
	talk_customer()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not getestet:
		opts.append(["Herrn Kaiser neu anmelden lassen und Anmeldung testen", anmeldung_testen])
	if _ursache_bekannt() and not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var k := kunde()
	Game.hud.show_dialog(k["name"], last_line, opts, k["kuerzel"], k["rolle"])


func informieren_text() -> String:
	return "Hinweis: Mandanten warnen, Datenschutzvorfall melden"


func inform() -> void:
	informed = true
	add_time(60)
	last_line = "Ich rufe die Mandanten gleich an, bevor jemand überweist. Und Frau Berg meldet das an unsere Datenschutzbeauftragte."
	log_event("Herr Kaiser informiert (Mandanten warnen, Meldung binnen 72 Stunden)")
	talk_customer()


func _behoben() -> bool:
	return _angreifer_draussen() and _regel_weg()


func admin_ziel() -> String:
	if not protokoll_gelesen:
		return "Win+R > admin.wolke365.de: Wer hat sich bei t.kaiser angemeldet? Anmeldeprotokoll."
	if not kw_gesetzt:
		return "Aktive Benutzer > t.kaiser: Kennwort zurücksetzen."
	if not widerrufen_nach_kw and not getestet:
		return "Authentifizierungsmethoden: Alle Sitzungen widerrufen, MFA wieder verlangen."
	if not _regel_weg():
		return "E-Mail-Einstellungen von t.kaiser: Was hat der Angreifer im Postfach eingerichtet?"
	if not getestet:
		return "Am Tresen: Herr Kaiser meldet sich neu an, Anmeldung testen."
	return "Ticket [N], Hinweise an Herrn Kaiser, Rückmeldung."


func admin_tipp() -> String:
	if not protokoll_gelesen:
		return "Konto übernommen? Das Anmeldeprotokoll zeigt, wann und von wo sich jemand angemeldet hat."
	if kw_gesetzt and not widerrufen_nach_kw:
		return "Neues Kennwort allein reicht nicht: Wer schon angemeldet ist, bleibt es. „Alle Sitzungen widerrufen“."
	if widerrufen and not kw_gesetzt:
		return "Sitzungen widerrufen, aber das alte Kennwort gilt noch: Der Angreifer meldet sich einfach neu an."
	if not regel_gesehen:
		return "Angreifer verstecken Rückfragen der Mandanten gern mit einer Posteingangsregel. E-Mail-Einstellungen ansehen."
	if _kaiser()["mfa"] == "aus":
		return "MFA ist für t.kaiser ausgenommen: „Erneute MFA-Registrierung verlangen“."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return protokoll_gelesen
		"regel":
			return regel_gesehen and _regel_weg()
		"kw":
			return _angreifer_draussen()
		"mfa":
			return getestet
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var b := _kaiser()
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("kw", false) and doc.get("regel", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and getestet and b["mfa"] == "App" and doc_core and doc.get("mfa", false) and false_claims.is_empty()
	var gold: bool = silver and protokoll_gelesen and doc.get("befund", false) and asked.has("link") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[_angreifer_draussen(), "Angreifer ausgesperrt: Kennwort zurückgesetzt, danach alle Sitzungen widerrufen"],
		[_regel_weg(), "Versteckte Posteingangsregel gelöscht"],
		[getestet and b["mfa"] == "App", "Funktionstest: neue Anmeldung mit Kennwort und App (MFA)"],
		[doc_core and doc.get("mfa", false), "Ticket: Anfrage, Kennwort/Sitzungen, Regel und MFA dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[protokoll_gelesen and doc.get("befund", false) and asked.has("link"), "Sonderleistung: Einfallstor (Phishing, Anmeldung aus dem Ausland) belegt"],
		[informed, "Herr Kaiser informiert (Mandanten warnen, Meldung an die Datenschutzbeauftragte)"],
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
	var s := "Fragen stellen: Phishing-Mail „Postfach voll“ am Sonntag, MFA seit November ausgenommen. Die gefälschten Mails nicht löschen, sie sind Beweise. "
	s += "Admin-PC, Win+R admin.wolke365.de: Das Anmeldeprotokoll zeigt Anmeldungen aus dem Ausland (21.12. 23:41, 22.12. 02:13). "
	s += "Aktive Benutzer > t.kaiser: Kennwort zurücksetzen, dann unter Authentifizierungsmethoden „Alle Sitzungen widerrufen“ und „Erneute MFA-Registrierung verlangen“ – nur das Kennwort zu ändern lässt den Angreifer mit seiner Sitzung drin. "
	s += "E-Mail-Einstellungen: Die Regel „.“ verschiebt Rückfragen zur Bankverbindung nach „RSS-Abonnements“ – löschen. "
	s += "Am Tresen meldet sich Herr Kaiser neu an (neues Kennwort, App). Hinweis: Mandanten anrufen und warnen, Vorfall binnen 72 Stunden an die Datenschutzbeauftragte (Art. 33 DSGVO). Ticket, Rückmeldung."
	return s
