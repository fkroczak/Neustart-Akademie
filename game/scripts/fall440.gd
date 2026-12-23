class_name Fall440
extends FallAdmin
## Auftrag 4.40: „Warnung: viele fehlgeschlagene Anmeldungen“ – Wolke 365 hat Frau Berg vor ungewöhnlicher
## Anmeldeaktivität gewarnt. Im Anmeldeprotokoll steht ein Kennwort-Spray (Password Spraying): Von einer Adresse
## aus wurde bei fast allen Konten dasselbe schwache Kennwort probiert. Bei allen mit MFA ist es gescheitert, bei
## der Werkstudentin m.vogt nicht – sie steht seit Mai als „vorübergehende“ Ausnahme in der Richtlinie „MFA für
## alle“. Methode: Protokoll lesen (die eine erfolgreiche Anmeldung finden), Kennwort zurücksetzen, danach Sitzungen
## widerrufen, Ausnahme entfernen (Notfallkonto bleibt), Was-wäre-wenn. Fallen: Widerrufen vor dem Kennwort
## (Angreifer meldet sich neu an), Notfallkonto ebenfalls einbeziehen, Richtlinie abschalten, Fangfrage „alle
## Kennwörter zurücksetzen“. Fehlerbild: adm-kennwort-spray. Keine Koordinaten.

const SAM := "m.vogt"
const NOTFALL := "notfall.admin"
const NAME := "MFA für alle"
const ANGREIFER := "Browser · IP 198.51.100.23 · Standort: Ausland"

const FRAGEN_440 := [
	{"id": "was", "frage": "Was steht genau in der Warnung?",
		"antwort": "„Ungewöhnliche Anmeldeaktivität in Ihrem Mandanten: viele fehlgeschlagene Anmeldungen.“ Heute Nacht. Ist da jemand drin?",
		"notiz": "Warnung: viele fehlgeschlagene Anmeldungen heute Nacht – Anmeldeprotokoll lesen, Erfolge suchen."},
	{"id": "ausnahme", "frage": "Hat jemand eine Ausnahme von der App-Bestätigung?",
		"antwort": "Frau Vogt, die Werkstudentin. Die hatte im Mai kein Diensthandy, da haben wir sie vorübergehend ausgenommen.",
		"notiz": "m.vogt seit Mai von „MFA für alle“ ausgenommen (vorübergehend). Hat sie inzwischen ein Handy?"},
	{"id": "handy", "frage": "Hat Frau Vogt inzwischen ein Diensthandy?",
		"antwort": "Ja, seit Oktober. Sie ist heute ab 10 Uhr im Büro.",
		"notiz": "Diensthandy vorhanden: Ausnahme entfernen, App bei der nächsten Anmeldung einrichten."},
	# Fangfrage
	{"id": "alle", "falle": true, "frage": "Zur Sicherheit setze ich bei allen das Kennwort zurück.",
		"antwort": "Bei allen? Dann kann heute Vormittag keiner arbeiten. Ist das wirklich nötig?",
		"notiz": "Falle: Die anderen Konten sind an der MFA gescheitert. Zurücksetzen nur, wo die Anmeldung erfolgreich war."},
]

const ZEILEN_440 := [
	{"id": "fa", "text": "Meldung: Warnung „viele fehlgeschlagene Anmeldungen“ (Wolke 365)"},
	{"id": "befund", "text": "Befund: Kennwort-Spray von 198.51.100.23, nur m.vogt erfolgreich (MFA-Ausnahme seit Mai)"},
	{"id": "alle", "text": "Kennwörter aller Benutzer zurückgesetzt"},
	{"id": "inst", "text": "m.vogt: Kennwort zurückgesetzt, danach alle Sitzungen widerrufen"},
	{"id": "ausnahme", "text": "Ausnahme m.vogt aus „MFA für alle“ entfernt, Notfallkonto bleibt ausgenommen"},
	{"id": "test", "text": "Was-wäre-wenn m.vogt: MFA verlangt"},
	{"id": "kunde", "text": "Frau Berg informiert: Ausnahmen nur befristet, Frau Vogt richtet heute die App ein"},
]

var protokoll_gelesen := false
var widerrufen := false
var widerrufen_nach_kw := false
var kw_gesetzt := false
var test_ok := false
var notfall_weg := false
var aus_geschaltet := false


func _init() -> void:
	last_line = "Berg hier. Wolke 365 hat uns heute Nacht gewarnt: viele fehlgeschlagene Anmeldungen. Ist da jemand eingebrochen?"


func auftrag_id() -> String:
	return "4.40"


func titel() -> String:
	return "Auftrag 4.40: „Warnung: viele fehlgeschlagene Anmeldungen“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_440


func ticket_zeilen() -> Array:
	return ZEILEN_440


func ticket_nr() -> String:
	return "#20261223-440"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Katrin Berg leitet die Kanzlei. Wolke 365 hat vor ungewöhnlicher Anmeldeaktivität gewarnt.", "farbe": Color(0.45, 0.3, 0.35)}


func domaene_bauen() -> Kundendomaene:
	ad_geoeffnet_flag = true   # Arbeit im Admin Center
	var d := Kundendomaene.neu()
	var w := d.wolke
	w.ca_lizenz = true
	var n := KundenWolke._b("Notfallzugang (Break Glass)", NOTFALL, false)
	n["mfa"] = "aus"
	n["sitzungen"] = 0
	w.benutzer.append(n)
	var v := KundenWolke._b("Mara Vogt", SAM, true)
	v["mfa"] = "aus"
	v["sitzungen"] = 2
	w.benutzer.append(v)
	w.ca = [{"name": NAME, "ausnahmen": [_upn(NOTFALL), _upn(SAM)], "status": "Ein"}]
	var l: Array = [["22.12. 17:41", "m.vogt", "KB-PC04 · Browser", "Erfolgreich (nur Kennwort, MFA ausgenommen)"]]
	var min := 2
	for u in ["k.berg", "t.kaiser", "s.lorenz", "o.aydin", NOTFALL, "m.vogt"]:
		var erg := "Fehlgeschlagen: falsches Kennwort"
		if u == "m.vogt":
			erg = "Erfolgreich (nur Kennwort, MFA ausgenommen)"
		elif u == "t.kaiser":
			erg = "Fehlgeschlagen: MFA nicht bestätigt (Kennwort richtig)"
		l.append(["23.12. 03:%02d" % (10 + min), u, ANGREIFER, erg])
		min += 1
	l.append(["23.12. 03:31", "m.vogt", ANGREIFER, "Erfolgreich (gespeicherte Sitzung)"])
	l.append(["23.12. 07:52", "s.lorenz", "KB-PC03 · Browser", "Erfolgreich"])
	w.anmeldungen = l
	return d


func _w() -> KundenWolke:
	return domaene.wolke


func _upn(sam: String) -> String:
	return "%s@%s" % [sam, KundenWolke.MANDANT]


func _vogt() -> Dictionary:
	return _w().finde(SAM)


func wolke_geoeffnet() -> void:
	log_event("Wolke 365 Admin Center geöffnet")


func anmeldungen_angesehen() -> void:
	if not protokoll_gelesen:
		protokoll_gelesen = true
		log_event("Anmeldeprotokoll: 03:12–03:17 Kennwort-Spray von 198.51.100.23, Erfolg nur bei m.vogt")


func mfa_angesehen(_upn: String) -> void:
	pass


func wolke_geaendert(art: String, upn: String, _detail: String) -> void:
	if art.contains("bedingten Zugriff"):
		test_ok = false
		var r = _w().ca_finde(NAME)
		if r == null or r["status"] != "Ein":
			if not aus_geschaltet:
				aus_geschaltet = true
				malus.append([-15, "Richtlinie „MFA für alle“ abgeschaltet oder gelöscht: Der Spray hätte jetzt bei allen Erfolg."])
		elif not _upn(NOTFALL) in r["ausnahmen"] and not notfall_weg:
			notfall_weg = true
			malus.append([-10, "Notfallkonto aus der Ausnahme genommen: Fällt die MFA aus, kommt niemand mehr in den Mandanten."])
		return
	if upn != _upn(SAM):
		return
	match art:
		"Alle Sitzungen widerrufen":
			widerrufen = true
			if kw_gesetzt:
				widerrufen_nach_kw = true
		"Kennwort zurückgesetzt":
			kw_gesetzt = true
			if widerrufen and not widerrufen_nach_kw:
				_angreifer_wieder()


func _angreifer_wieder() -> void:
	_vogt()["sitzungen"] += 1
	_w().anmeldungen.append(["23.12. jetzt", "m.vogt", ANGREIFER, "Erfolgreich (nur Kennwort, MFA ausgenommen)"])
	log_event("Angreifer hat sich nach dem Widerrufen mit dem alten Kennwort neu angemeldet")


func was_waere_wenn(upn: String, ergebnis: String) -> void:
	log_event("Was-wäre-wenn %s: %s" % [upn.get_slice("@", 0), ergebnis])
	if upn == _upn(SAM) and ergebnis.contains("MFA verlangt") and _ausnahme_weg():
		test_ok = true


func _angreifer_draussen() -> bool:
	return kw_gesetzt and widerrufen_nach_kw and _vogt()["sitzungen"] == 0


func _ausnahme_weg() -> bool:
	var r = _w().ca_finde(NAME)
	return r != null and r["status"] == "Ein" and not _upn(SAM) in r["ausnahmen"]


func _behoben() -> bool:
	return _angreifer_draussen()


func _ursache_bekannt() -> bool:
	return protokoll_gelesen or asked.has("ausnahme")


func informieren_text() -> String:
	return "Frau Berg informieren (Ausnahmen befristen, Frau Vogt richtet die App ein)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Gut, dass es nur ein Konto war. Ich gebe Frau Vogt Bescheid, und Ausnahmen gibt es künftig nur mit Enddatum."
	log_event("Frau Berg informiert (Ausnahmen befristen, App-Einrichtung)")
	talk_customer()


func admin_ziel() -> String:
	if not protokoll_gelesen:
		return "Win+R > admin.wolke365.de > Anmeldeprotokoll: Gibt es eine erfolgreiche Anmeldung des Angreifers?"
	if not _angreifer_draussen():
		return "m.vogt: erst Kennwort zurücksetzen, dann alle Sitzungen widerrufen."
	if not _ausnahme_weg():
		return "Bedingter Zugriff: m.vogt aus den Ausnahmen von „MFA für alle“ nehmen (Notfallkonto bleibt)."
	if not test_ok:
		return "Was-wäre-wenn für m.vogt."
	return "Ticket [N], Frau Berg Rückmeldung."


func admin_tipp() -> String:
	if not protokoll_gelesen:
		return "Viele Fehlschläge sind nicht das Problem – gefährlich ist der eine Erfolg dazwischen."
	if kw_gesetzt and not _angreifer_draussen():
		return "Ein neues Kennwort beendet keine laufende Sitzung: alle Sitzungen widerrufen."
	if not _ausnahme_weg():
		return "Warum ging es bei m.vogt durch? Sie steht als Ausnahme in der MFA-Richtlinie."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return protokoll_gelesen
		"alle":
			return false
		"inst":
			return _angreifer_draussen()
		"ausnahme":
			return _ausnahme_weg() and not notfall_weg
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
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _angreifer_draussen()
	var silver: bool = bronze and _ausnahme_weg() and not notfall_weg and not aus_geschaltet and doc_core and doc.get("ausnahme", false) and false_claims.is_empty()
	var gold: bool = silver and protokoll_gelesen and doc.get("befund", false) and test_ok and doc.get("test", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Angreifer ausgesperrt (Kennwort neu, danach Sitzungen widerrufen)"],
		[_ausnahme_weg() and not notfall_weg and not aus_geschaltet, "MFA-Ausnahme von m.vogt entfernt, Notfallkonto und Richtlinie unverändert"],
		[doc_core and false_claims.is_empty(), "Ticket: Meldung und Maßnahmen dokumentiert, keine falschen Angaben"],
		[protokoll_gelesen and doc.get("befund", false), "Sonderleistung: Kennwort-Spray im Protokoll belegt"],
		[test_ok, "Was-wäre-wenn: m.vogt muss jetzt MFA bestätigen"],
		[informed, "Kundin informiert"],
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
	var s := "Fragen: was steht in der Warnung, wer hat eine MFA-Ausnahme (m.vogt seit Mai), hat sie inzwischen ein Handy (ja). Nicht alle Kennwörter zurücksetzen. "
	s += "Admin Center > Anmeldeprotokoll: 03:12–03:17 dasselbe Muster bei allen Konten von 198.51.100.23 (Kennwort-Spray), Erfolg nur bei m.vogt. "
	s += "m.vogt: Kennwort zurücksetzen, danach alle Sitzungen widerrufen (umgekehrt meldet sich der Angreifer neu an). "
	s += "Bedingter Zugriff: m.vogt aus den Ausnahmen nehmen, Notfallkonto bleibt. Was-wäre-wenn m.vogt: MFA verlangt. Ticket, Rückmeldung: Ausnahmen nur befristet."
	return s
