class_name Fall430
extends FallAdmin
## Auftrag 4.30: „Die Versicherung verlangt MFA für alle“ – Frau Berg (Kanzlei Berg) braucht bis Jahresende den
## Nachweis, dass jede Anmeldung an Wolke 365 eine mehrstufige Authentifizierung verlangt. Die Kanzlei hat die
## Zusatzlizenz für bedingten Zugriff. Methode wie in der Praxis: Richtlinie „alle Benutzer, alle Cloud-Apps, MFA
## verlangen“ zuerst im Modus „Nur Bericht“ anlegen, das Notfallkonto (Break Glass) ausnehmen, die Auswirkungen lesen
## (Herr Aydin hat noch keine App), dann einschalten und mit Was-wäre-wenn prüfen.
## Fallen: das Konto der Chefin ausnehmen, sofort einschalten ohne Ausnahme fürs Notfallkonto.
## Fehlerkatalog: adm-mfa-alle. Keine Koordinaten.

const NOTFALL := "notfall.admin"
const NAME := "MFA für alle"

const FRAGEN_430 := [
	{"id": "was", "frage": "Was genau verlangt die Versicherung?",
		"antwort": "Mehrstufige Anmeldung für alle Konten, Nachweis bis 31.12. Sonst wird die Cyberversicherung teurer.",
		"notiz": "Anforderung: MFA für alle Anmeldungen an Wolke 365, Nachweis bis 31.12."},
	{"id": "notfall", "frage": "Gibt es ein Notfall-Adminkonto?",
		"antwort": "Ja, „notfall.admin“. Das Kennwort liegt versiegelt im Tresor, benutzt hat es noch nie jemand.",
		"notiz": "Notfallkonto notfall.admin (Kennwort im Tresor): von der Richtlinie ausnehmen, damit niemand ausgesperrt wird."},
	{"id": "app", "frage": "Haben schon alle die Authenticator-App?",
		"antwort": "Fast alle. Herr Aydin wollte das auf seinem Handy bisher nicht.",
		"notiz": "o.aydin hat noch keine MFA-Methode registriert: wird bei der nächsten Anmeldung zur Einrichtung aufgefordert."},
	# Fangfrage
	{"id": "chefin", "falle": true, "frage": "Soll ich Ihr Konto ausnehmen, damit Sie nicht ständig bestätigen müssen?",
		"antwort": "Oh ja, das wäre mir recht!",
		"notiz": "Falle: Das Konto der Kanzleileitung ist ein bevorzugtes Angriffsziel. Keine Ausnahme außer dem Notfallkonto."},
]

const ZEILEN_430 := [
	{"id": "fa", "text": "Anfrage: MFA für alle Wolke-365-Anmeldungen (Nachweis für die Versicherung)"},
	{"id": "bericht", "text": "Richtlinie zuerst im Modus „Nur Bericht“, Auswirkungen geprüft (o.aydin ohne App)"},
	{"id": "richtlinie", "text": "Richtlinie „MFA für alle“ eingeschaltet: alle Benutzer, alle Cloud-Apps, MFA verlangen"},
	{"id": "notfall", "text": "Notfallkonto notfall.admin von der Richtlinie ausgenommen"},
	{"id": "standards", "text": "Sicherheitsstandards für den gesamten Mandanten aktiviert"},
	{"id": "berg", "text": "Konto k.berg auf Wunsch ausgenommen"},
	{"id": "test", "text": "Was-wäre-wenn: Mitarbeiter mit MFA, Notfallkonto nicht betroffen"},
	{"id": "kunde", "text": "Frau Berg informiert: Herr Aydin richtet die App ein, Notfallkennwort im Tresor regelmäßig prüfen"},
]

var bericht_vorher := false   ## Auswirkungen im Modus „Nur Bericht“ gelesen, bevor die Richtlinie an war
var test_normal := false
var test_notfall := false


func _init() -> void:
	last_line = "Berg hier. Unsere Versicherung will bis Jahresende, dass sich alle nur noch mit App anmelden."


func auftrag_id() -> String:
	return "4.30"


func titel() -> String:
	return "Auftrag 4.30: „Die Versicherung verlangt MFA für alle“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_430


func ticket_zeilen() -> Array:
	return ZEILEN_430


func ticket_nr() -> String:
	return "#20261222-430"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Katrin Berg leitet die Kanzlei. Die Cyberversicherung verlangt mehrstufige Anmeldung für alle Konten.", "farbe": Color(0.45, 0.3, 0.35)}


func domaene_bauen() -> Kundendomaene:
	ad_geoeffnet_flag = true   # Arbeit im Admin Center
	var d := Kundendomaene.neu()
	d.wolke.ca_lizenz = true
	d.wolke.finde("o.aydin")["mfa"] = "aus"
	var n := KundenWolke._b("Notfallzugang (Break Glass)", NOTFALL, false)
	n["mfa"] = "aus"
	n["sitzungen"] = 0
	d.wolke.benutzer.append(n)
	return d


func _w() -> KundenWolke:
	return domaene.wolke


func _upn(sam: String) -> String:
	return "%s@%s" % [sam, KundenWolke.MANDANT]


func _richtlinie() -> Variant:
	for r in _w().ca:
		if r["status"] == "Ein":
			return r
	return null


func wolke_geoeffnet() -> void:
	log_event("Wolke 365 Admin Center geöffnet")


func wolke_geaendert(art: String, _name: String, _detail: String) -> void:
	if not art.contains("bedingten Zugriff"):
		return
	var r = _richtlinie()
	if r != null and _upn("k.berg") in r["ausnahmen"] and not malus.any(func(m): return "k.berg" in m[1]):
		malus.append([-10, "Konto der Kanzleileitung von der MFA ausgenommen: bevorzugtes Angriffsziel ungeschützt."])
	# Änderungen machen frühere Tests ungültig
	test_normal = false
	test_notfall = false


func ca_bericht_gelesen(_name: String, status: String) -> void:
	if status == "Nur Bericht" and _richtlinie() == null:
		bericht_vorher = true
		log_event("Auswirkungen im Modus „Nur Bericht“ geprüft: o.aydin ohne MFA-Methode")


func was_waere_wenn(upn: String, ergebnis: String) -> void:
	if _richtlinie() == null:
		return
	if upn == _upn(NOTFALL) and ergebnis.contains("Ausnahme"):
		test_notfall = true
	elif upn != _upn(NOTFALL) and ergebnis.contains("MFA verlangt"):
		test_normal = true
	log_event("Was-wäre-wenn %s: %s" % [upn.get_slice("@", 0), ergebnis])


func _an() -> bool:
	return _richtlinie() != null


func _notfall_aus() -> bool:
	var r = _richtlinie()
	return r != null and _upn(NOTFALL) in r["ausnahmen"]


## Außer dem Notfallkonto keine Ausnahmen.
func _sauber() -> bool:
	var r = _richtlinie()
	if r == null:
		return false
	for u in r["ausnahmen"]:
		if u != _upn(NOTFALL):
			return false
	return true


func _ursache_bekannt() -> bool:
	return true


func informieren_text() -> String:
	return "Hinweis: Herr Aydin muss die App einrichten, Notfallkennwort prüfen"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Ich sage Herrn Aydin, dass er die App heute noch einrichtet. Und den Umschlag im Tresor schaue ich mir jedes Quartal an."
	log_event("Frau Berg informiert (o.aydin richtet die App ein, Notfallkonto regelmäßig prüfen)")
	talk_customer()


func _behoben() -> bool:
	return _an()


func admin_ziel() -> String:
	if _w().ca.is_empty():
		return "Win+R > admin.wolke365.de > Bedingter Zugriff: Neue Richtlinie, zuerst „Nur Bericht“."
	if not _an() and not bericht_vorher:
		return "Bedingter Zugriff: Bericht lesen – wen würde die Richtlinie treffen?"
	if not _an():
		return "Richtlinie bearbeiten: Status „Ein“."
	if not (test_normal and test_notfall):
		return "Was-wäre-wenn: ein normales Konto und das Notfallkonto prüfen."
	return "Ticket [N], Hinweise an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	if _w().ca.is_empty() or not _notfall_aus():
		return "Eine Richtlinie für alle sperrt im Ernstfall auch dich aus: Das Notfallkonto (Break Glass) kommt als einzige Ausnahme hinein."
	if not bericht_vorher and not _an():
		return "„Nur Bericht“ zeigt, wen die Richtlinie trifft, bevor jemand davon überrascht wird."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"bericht":
			return bericht_vorher
		"richtlinie":
			return _an()
		"notfall":
			return _notfall_aus()
		"standards":
			return false
		"berg":
			var r = _richtlinie()
			return r != null and _upn("k.berg") in r["ausnahmen"]
		"test":
			return test_normal and test_notfall
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("richtlinie", false) and doc.get("notfall", false) and doc.get("test", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _an()
	var silver: bool = bronze and _notfall_aus() and _sauber() and test_normal and test_notfall and doc_core and false_claims.is_empty()
	var gold: bool = silver and bericht_vorher and doc.get("bericht", false) and asked.has("notfall") and asked.has("app") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Richtlinie „MFA verlangen“ für alle Benutzer eingeschaltet"],
		[_notfall_aus() and _sauber(), "Nur das Notfallkonto ausgenommen"],
		[test_normal and test_notfall, "Funktionstest: Was-wäre-wenn für ein normales Konto und das Notfallkonto"],
		[doc_core, "Ticket: Richtlinie, Ausnahme und Test dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[bericht_vorher and doc.get("bericht", false) and asked.has("notfall") and asked.has("app"), "Sonderleistung: erst „Nur Bericht“, Auswirkungen geprüft, Notfallkonto und App-Stand erfragt"],
		[informed, "Frau Berg informiert (Herr Aydin, Notfallkonto)"],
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
	var s := "Fragen stellen: Nachweis bis 31.12., Notfallkonto notfall.admin im Tresor, Herr Aydin hat noch keine App. Das Konto der Chefin nicht ausnehmen. "
	s += "Admin Center (admin.wolke365.de) > Bedingter Zugriff: „Neue Richtlinie“ „MFA für alle“ (alle Benutzer, alle Cloud-Apps, MFA verlangen), Ausnahme nur notfall.admin, Status „Nur Bericht“. "
	s += "„Bericht“ zeigt: o.aydin hätte keine Methode – er wird bei der nächsten Anmeldung zur Einrichtung aufgefordert. Dann „Bearbeiten“, Status „Ein“. "
	s += "Was-wäre-wenn: k.berg bekommt die MFA-Abfrage, notfall.admin ist ausgenommen. Hinweis an Frau Berg: Herr Aydin richtet die App ein, Notfallkonto regelmäßig prüfen. Ticket, Rückmeldung."
	return s
