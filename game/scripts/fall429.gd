class_name Fall429
extends FallAdmin
## Auftrag 4.29: „Mitarbeiter heute fristlos raus – alle Zugänge sperren“ – Frau Berg (Kanzleileitung) hat Herrn Aydin
## (Buchhaltung) fristlos gekündigt. Er ist noch mit Handy und Mail-App angemeldet. Methode: sofort die Anmeldung
## blockieren UND alle Sitzungen widerrufen, auf dem privaten Handy nur die Firmendaten entfernen (nicht zurücksetzen),
## Postfach in ein freigegebenes umwandeln und Frau Berg Vollzugriff geben, Rechte auf das Buchhaltungs-Postfach
## entziehen, Lizenz freigeben, Domänenkonto deaktivieren, im Anmeldeprotokoll prüfen.
## Fallen: privates Handy komplett zurücksetzen, Konto oder Lizenz ohne Umwandeln löschen. Fehlerkatalog:
## adm-austritt-fristlos. Keine Koordinaten.

const SAM := "o.aydin"
const ANZEIGE := "Ömer Aydin"
const HANDY := "HANDY-AYDIN"

const FRAGEN_429 := [
	{"id": "was", "frage": "Was genau soll passieren?",
		"antwort": "Herr Aydin ist seit heute 9 Uhr fristlos gekündigt. Er darf an nichts mehr heran – sofort.",
		"notiz": "o.aydin fristlos gekündigt: alle Zugänge sofort sperren (Anmeldung und laufende Sitzungen)."},
	{"id": "handy", "frage": "Hat er Firmendaten auf einem Handy?",
		"antwort": "Ja, Mails und die Dateien-App auf seinem privaten Handy. Das Handy gehört ihm.",
		"notiz": "Privates Handy (BYOD) mit Firmen-Apps: nur Firmendaten entfernen, nicht zurücksetzen."},
	{"id": "wer", "frage": "Wer soll seine Mails weiter lesen?",
		"antwort": "Ich selbst. Da laufen noch Mandantenanfragen und Rechnungen auf.",
		"notiz": "Postfach in ein freigegebenes umwandeln, Vollzugriff für k.berg."},
	# Fangfrage
	{"id": "wipe", "falle": true, "frage": "Soll ich sein Handy aus der Ferne komplett zurücksetzen? Dann ist sicher alles weg.",
		"antwort": "Geht das? Dann weg damit!",
		"notiz": "Falle: Zurücksetzen löscht auch private Fotos und Daten – auf einem Privatgerät unzulässig."},
]

const ZEILEN_429 := [
	{"id": "fa", "text": "Anfrage: Austritt o.aydin (fristlos), alle Zugänge sofort sperren"},
	{"id": "sperre", "text": "Wolke 365: Anmeldung blockiert und alle Sitzungen widerrufen"},
	{"id": "handy", "text": "HANDY-AYDIN (privat): Firmendaten entfernt, private Daten unberührt"},
	{"id": "wipe", "text": "HANDY-AYDIN auf Werkseinstellungen zurückgesetzt"},
	{"id": "postfach", "text": "Postfach in freigegebenes Postfach umgewandelt, Vollzugriff k.berg, Lizenz freigegeben"},
	{"id": "buha", "text": "Rechte auf buchhaltung@ (Vollzugriff, Senden als) entzogen"},
	{"id": "ad", "text": "Domänenkonto o.aydin deaktiviert"},
	{"id": "test", "text": "Anmeldeprotokoll geprüft: neue Anmeldeversuche werden abgewiesen"},
	{"id": "kunde", "text": "Frau Berg informiert: Schlüssel, Zugangskarte und gemeinsam genutzte Kennwörter"},
]

var widerrufen := false
var abgewiesen := false   ## Anmeldeversuch nach der Sperre steht im Protokoll
var test_ok := false
var gewiped := false


func _init() -> void:
	last_line = "Berg hier. Ich musste Herrn Aydin heute fristlos kündigen. Er darf an nichts mehr heran – bitte sofort."


func auftrag_id() -> String:
	return "4.29"


func titel() -> String:
	return "Auftrag 4.29: „Mitarbeiter fristlos raus – alle Zugänge sperren“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_429


func ticket_zeilen() -> Array:
	return ZEILEN_429


func ticket_nr() -> String:
	return "#20261222-429"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Katrin Berg leitet die Kanzlei. Herr Aydin aus der Buchhaltung ist seit heute fristlos gekündigt.", "farbe": Color(0.45, 0.3, 0.35)}


func domaene_bauen() -> Kundendomaene:
	ad_geoeffnet_flag = true   # Arbeit vor allem im Admin Center
	var d := Kundendomaene.neu()
	var b = d.wolke.finde(SAM)
	b["sitzungen"] = 2
	d.geraete.geraete.append(KundenGeraete.handy(HANDY, SAM))
	d.wolke.anmeldungen = [
		["22.12. 07:41", "o.aydin", "PC-BUCHHALTUNG · Browser", "Erfolgreich"],
		["22.12. 07:55", "o.aydin", "Handy · Wolke 365 Dateien", "Erfolgreich"],
		["22.12. 09:20", "o.aydin", "Handy · Mail-App", "Erfolgreich (gespeicherte Sitzung)"],
		["22.12. 09:31", "k.berg", "NB-BERG-01 · Browser", "Erfolgreich"],
	]
	return d


func _w() -> KundenWolke:
	return domaene.wolke


func _b() -> Dictionary:
	return _w().finde(SAM)


func _upn() -> String:
	return "%s@%s" % [SAM, KundenWolke.MANDANT]


func _handy() -> Dictionary:
	return domaene.geraete.finde(HANDY)


func wolke_geoeffnet() -> void:
	log_event("Wolke 365 Admin Center geöffnet")


func mfa_angesehen(_upn: String) -> void:
	pass


func wolke_geaendert(art: String, upn: String, _detail: String) -> void:
	if upn == _upn():
		if art == "Alle Sitzungen widerrufen":
			widerrufen = true
		if art == "Lizenz entfernt" and _b()["loeschung"]:
			malus.append([-15, "Lizenz entzogen, ohne das Postfach umzuwandeln: Postfach wird in 30 Tagen gelöscht."])
	_zugang_pruefen()


func ad_geaendert(art: String, sam: String, _detail: String) -> void:
	if sam == SAM and art == "Gelöscht":
		malus.append([-20, "Domänenkonto gelöscht statt deaktiviert: Daten und Zuordnungen gehen verloren."])


func geraete_geaendert(art: String, name: String, detail: String) -> void:
	if art == "Zurücksetzen" and detail == "Privat":
		gewiped = true
		malus.append([-25, "Privates Handy von %s komplett zurückgesetzt: private Daten gelöscht (unzulässig)." % ANZEIGE])


## Nach Sperre und Widerruf versucht sein Handy sich neu anzumelden – und wird abgewiesen.
func _zugang_pruefen() -> void:
	if abgewiesen or _b()["aktiv"] or not widerrufen:
		return
	abgewiesen = true
	_w().anmeldungen.append(["22.12. jetzt", "o.aydin", "Handy · Mail-App", "Fehlgeschlagen: Anmeldung blockiert"])


func anmeldungen_angesehen() -> void:
	if abgewiesen and not test_ok:
		test_ok = true
		log_event("Anmeldeprotokoll: neuer Anmeldeversuch von o.aydin abgewiesen")


func _gesperrt() -> bool:
	return not _b()["aktiv"] and widerrufen


func _postfach_ok() -> bool:
	var b := _b()
	var fp = _w().freigegeben.get(ANZEIGE)
	return b["postfach"] == "Freigegeben" and not b["lizenz"] and fp != null and ("k.berg@" + KundenWolke.MANDANT) in fp["vollzugriff"]


func _buha_ok() -> bool:
	var p: Dictionary = _w().freigegeben["Buchhaltung"]
	return not _upn() in p["vollzugriff"] and not _upn() in p["senden_als"]


func _handy_ok() -> bool:
	return _handy()["zustand"] == "Firmendaten entfernt"


func _ad_aus() -> bool:
	var a = domaene.finde(SAM)
	return a != null and not a["aktiviert"]


func _ursache_bekannt() -> bool:
	return true


func informieren_text() -> String:
	return "Hinweis: Schlüssel, Zugangskarte, gemeinsame Kennwörter"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Schlüssel und Karte hole ich mir zurück. Und das Kennwort vom Bankportal ändere ich heute noch."
	log_event("Frau Berg informiert (Schlüssel, Zugangskarte, gemeinsam genutzte Kennwörter)")
	talk_customer()


func _behoben() -> bool:
	return _gesperrt()


func admin_ziel() -> String:
	if not _gesperrt():
		return "Win+R > admin.wolke365.de: o.aydin – Anmeldung blockieren und alle Sitzungen widerrufen."
	if not _handy_ok():
		return "Win+R > geraete.wolke365.de: HANDY-AYDIN (privat) – Firmendaten entfernen."
	if not _postfach_ok():
		return "Postfach umwandeln, Frau Berg Vollzugriff geben, Lizenz freigeben."
	if not _buha_ok():
		return "Freigegebene Postfächer > Buchhaltung: Rechte von o.aydin entziehen."
	if not _ad_aus():
		return "dsa.msc: Domänenkonto o.aydin deaktivieren."
	if not test_ok:
		return "Anmeldeprotokoll prüfen: Wird er abgewiesen?"
	return "Ticket [N], Hinweise an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	if not _b()["aktiv"] and not widerrufen:
		return "Blockiert heißt: keine neue Anmeldung. Sein Handy hat aber noch eine Sitzung – „Alle Sitzungen widerrufen“."
	if _gesperrt() and not _handy_ok():
		return "Sein Handy ist privat: „Firmendaten entfernen“ löscht nur Firmen-Apps und -Daten, „Zurücksetzen“ alles."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"sperre":
			return _gesperrt()
		"handy":
			return _handy_ok()
		"wipe":
			return gewiped
		"postfach":
			return _postfach_ok()
		"buha":
			return _buha_ok()
		"ad":
			return _ad_aus()
		"test":
			return test_ok
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("sperre", false) and doc.get("postfach", false) and doc.get("test", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _gesperrt()
	var sauber: bool = _postfach_ok() and _buha_ok() and _handy_ok() and not gewiped
	var silver: bool = bronze and sauber and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ad_aus() and asked.has("handy") and asked.has("wer") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Sofort ausgesperrt: Anmeldung blockiert und alle Sitzungen widerrufen"],
		[_handy_ok() and not gewiped, "Privates Handy: nur Firmendaten entfernt"],
		[_postfach_ok() and _buha_ok(), "Postfach umgewandelt (Vollzugriff Frau Berg, Lizenz frei), Buchhaltungs-Postfach entzogen"],
		[test_ok, "Funktionstest: Anmeldeversuch im Protokoll abgewiesen"],
		[doc_core, "Ticket: Sperre, Postfach und Test dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[_ad_aus() and asked.has("handy") and asked.has("wer"), "Sonderleistung: auch das Domänenkonto deaktiviert, Gerät und Postfach-Nachfolge erfragt"],
		[informed, "Frau Berg informiert (Schlüssel, Karte, gemeinsame Kennwörter)"],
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
	var s := "Fragen stellen: fristlos, privates Handy mit Firmen-Apps, Frau Berg liest seine Mails weiter. Das Handy nicht zurücksetzen. "
	s += "Admin Center (admin.wolke365.de) > o.aydin: „Anmeldung blockieren“ und unter Authentifizierungsmethoden „Alle Sitzungen widerrufen“ – zuerst, denn sein Handy ist noch angemeldet. "
	s += "Geräteverwaltung (geraete.wolke365.de): HANDY-AYDIN „Firmendaten entfernen“. "
	s += "Postfach „In freigegebenes Postfach umwandeln“, unter Freigegebene Postfächer Frau Berg Vollzugriff geben und seine Rechte auf Buchhaltung entziehen, dann die Lizenz entfernen. "
	s += "dsa.msc: Domänenkonto deaktivieren (nicht löschen). Anmeldeprotokoll: Sein neuer Versuch wird abgewiesen. Hinweis an Frau Berg: Schlüssel, Zugangskarte, gemeinsam genutzte Kennwörter. Ticket, Rückmeldung."
	return s
