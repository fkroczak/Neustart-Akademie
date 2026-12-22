class_name Fall428
extends FallAdmin
## Auftrag 4.28: „Assistentin soll meinen Kalender pflegen“ – Frau Berg (Kanzleileitung) möchte, dass Frau Lorenz
## ihre Termine einträgt und Besprechungsanfragen annimmt, wenn sie bei Gericht ist. Ihre Mails und privaten Termine
## gehen niemanden etwas an. Methode: Anforderung genau erfragen, im Admin Center unter Aktive Benutzer > Kalender
## s.lorenz als Stellvertretung eintragen (private Elemente aus), Testtermin anlegen lassen.
## Falle: Vollzugriff auf das ganze Postfach (zu viele Rechte, Mandantengeheimnis). Fehlerkatalog: adm-kalender-stellvertretung.
## Keine Koordinaten.

const CHEFIN := "k.berg"
const ASSISTENZ := "s.lorenz"

const FRAGEN_428 := [
	{"id": "was", "frage": "Was genau soll Frau Lorenz in Ihrem Kalender können?",
		"antwort": "Termine eintragen und verschieben. Und wenn ich bei Gericht bin, soll sie Besprechungsanfragen für mich annehmen.",
		"notiz": "s.lorenz soll Termine anlegen/ändern und Besprechungsanfragen bearbeiten: Stellvertretung."},
	{"id": "mails", "frage": "Soll Frau Lorenz auch Ihre E-Mails lesen können?",
		"antwort": "Nein! Da stehen Mandantensachen drin. Nur der Kalender.",
		"notiz": "Kein Zugriff auf das Postfach (Mandantengeheimnis): nur Kalenderberechtigung, kein Vollzugriff."},
	{"id": "privat", "frage": "Haben Sie private Termine im Kalender?",
		"antwort": "Ja, Arzttermine und so. Die sind als privat markiert – die soll sie bitte nicht sehen.",
		"notiz": "Private Elemente für die Stellvertretung nicht freigeben."},
	# Fangfrage
	{"id": "voll", "falle": true, "frage": "Soll ich Frau Lorenz einfach Vollzugriff auf Ihr Postfach geben? Dann geht sicher alles.",
		"antwort": "Na ja … wenn man das so macht?",
		"notiz": "Falle: Vollzugriff öffnet das ganze Postfach mit allen Mails – viel mehr als verlangt (minimale Rechte)."},
]

const ZEILEN_428 := [
	{"id": "fa", "text": "Anfrage: Frau Lorenz soll den Kalender von Frau Berg pflegen"},
	{"id": "stell", "text": "Kalender k.berg: s.lorenz als Stellvertretung (Besprechungsanfragen), private Elemente nicht sichtbar"},
	{"id": "bearb", "text": "Kalender k.berg: s.lorenz als Bearbeiter (ohne Besprechungsanfragen)"},
	{"id": "voll", "text": "Vollzugriff auf das Postfach k.berg für s.lorenz eingerichtet"},
	{"id": "test", "text": "Funktionstest: Frau Lorenz hat einen Testtermin im Kalender von Frau Berg angelegt"},
	{"id": "kunde", "text": "Frau Berg informiert: private Termine immer als „privat“ markieren"},
]

var kalender_gesehen := false
var getestet := false
var privat_gesehen := false


func _init() -> void:
	last_line = "Berg, guten Tag. Ich möchte, dass Frau Lorenz meinen Kalender führt – ich komme da einfach nicht mehr hinterher."


func auftrag_id() -> String:
	return "4.28"


func titel() -> String:
	return "Auftrag 4.28: „Assistentin soll meinen Kalender pflegen“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_428


func ticket_zeilen() -> Array:
	return ZEILEN_428


func ticket_nr() -> String:
	return "#20261222-428"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Katrin Berg leitet die Kanzlei. Frau Lorenz aus dem Sekretariat soll ihren Kalender pflegen.", "farbe": Color(0.45, 0.3, 0.35)}


func domaene_bauen() -> Kundendomaene:
	ad_geoeffnet_flag = true   # Arbeit im Admin Center, nicht in dsa.msc
	return Kundendomaene.neu()


func _w() -> KundenWolke:
	return domaene.wolke


func _stufe() -> int:
	return _w().kalender_stufe(CHEFIN, ASSISTENZ)


func _voll() -> bool:
	return ("%s@%s" % [ASSISTENZ, KundenWolke.MANDANT]) in _w().finde(CHEFIN)["vollzugriff"]


func _privat() -> bool:
	return ("%s@%s" % [ASSISTENZ, KundenWolke.MANDANT]) in _w().finde(CHEFIN)["kalender_privat"]


func wolke_geoeffnet() -> void:
	log_event("Wolke 365 Admin Center geöffnet")


func kalender_angesehen(upn: String) -> void:
	if upn.begins_with(CHEFIN + "@") and not kalender_gesehen:
		kalender_gesehen = true
		log_event("Kalenderberechtigungen von k.berg geöffnet")


func wolke_geaendert(art: String, upn: String, detail: String) -> void:
	if not upn.begins_with(CHEFIN + "@"):
		return
	if art == "Postfachberechtigung" and ASSISTENZ in detail and detail.ends_with("ja"):
		malus.append([-15, "Vollzugriff auf das Postfach von Frau Berg vergeben: Frau Lorenz kann alle Mails lesen."])
	if art == "Kalenderberechtigung" and ASSISTENZ in detail and "private Elemente" in detail:
		malus.append([-10, "Private Termine von Frau Berg für Frau Lorenz freigegeben."])


## Frau Lorenz legt (per Telefon) einen Testtermin im Kalender von Frau Berg an.
func termin_testen() -> void:
	add_time(120)
	var s := _stufe()
	if s >= 3 or _voll():
		getestet = true
		var teile: Array = ["Frau Lorenz sagt: Testtermin „Mandantengespräch“ für Donnerstag ist eingetragen."]
		if s == 4:
			teile.append("Und meine Besprechungsanfragen landen jetzt auch bei ihr.")
		if _privat() or _voll():
			privat_gesehen = true
			teile.append("Sie sieht allerdings auch meinen Arzttermin am Freitag … das wollte ich nicht.")
		last_line = " ".join(teile)
		log_event("Funktionstest: Testtermin von s.lorenz angelegt%s" % (", private Termine sichtbar" if privat_gesehen else ""))
	elif s == 2:
		last_line = "Frau Lorenz kann meine Termine sehen, aber nichts eintragen."
		log_event("Funktionstest: s.lorenz hat nur Leserechte")
	else:
		last_line = "Frau Lorenz sieht bei mir nur „Gebucht“ – eintragen kann sie nichts."
		log_event("Funktionstest: s.lorenz sieht nur frei/gebucht")
	talk_customer()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not getestet:
		opts.append(["Frau Lorenz einen Testtermin eintragen lassen", termin_testen])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var k := kunde()
	Game.hud.show_dialog(k["name"], last_line, opts, k["kuerzel"], k["rolle"])


func informieren_text() -> String:
	return "Hinweis: private Termine als „privat“ markieren"


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Gut zu wissen – dann setze ich bei den Arztterminen immer das Schloss."
	log_event("Frau Berg informiert (private Termine markieren)")
	talk_customer()


func _behoben() -> bool:
	return _stufe() >= 3 or _voll()


func admin_ziel() -> String:
	if not _behoben():
		return "Win+R > admin.wolke365.de: Aktive Benutzer > k.berg > Kalender."
	if not getestet:
		return "Am Tresen: Frau Lorenz einen Testtermin eintragen lassen."
	return "Ticket [N], Rückmeldung an Frau Berg."


func admin_tipp() -> String:
	if not asked.has("was"):
		return "Erst genau fragen, was Frau Lorenz können soll: lesen, eintragen, Besprechungsanfragen?"
	if _voll():
		return "Vollzugriff öffnet das ganze Postfach. Für den Kalender reicht die Kalenderberechtigung."
	if _behoben() and _stufe() == 3:
		return "Bearbeiter dürfen Termine eintragen, bekommen aber keine Besprechungsanfragen. Dafür gibt es die Stellvertretung."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"stell":
			return _stufe() == 4 and not _privat()
		"bearb":
			return _stufe() == 3
		"voll":
			return _voll()
		"test":
			return getestet
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("test", false) and (doc.get("stell", false) or doc.get("bearb", false))
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var minimal: bool = _stufe() >= 3 and not _voll() and not _privat()
	var silver: bool = bronze and minimal and getestet and doc_core and false_claims.is_empty()
	var gefragt: bool = asked.has("was") and asked.has("mails") and asked.has("privat")
	var gold: bool = silver and _stufe() == 4 and gefragt and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Frau Lorenz kann Termine im Kalender von Frau Berg eintragen"],
		[minimal, "Minimale Rechte: nur Kalender, kein Vollzugriff, private Termine verborgen"],
		[getestet, "Funktionstest: Testtermin von Frau Lorenz"],
		[doc_core, "Ticket: Anfrage, Berechtigung und Test dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[_stufe() == 4 and gefragt, "Sonderleistung: Anforderung genau erfragt, Stellvertretung mit Besprechungsanfragen"],
		[informed, "Frau Berg informiert (private Termine markieren)"],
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
	var s := "Genau fragen: Termine eintragen und Besprechungsanfragen annehmen, aber keine Mails und keine privaten Termine. Keinen Vollzugriff auf das Postfach geben. "
	s += "Admin-PC, Win+R admin.wolke365.de: Aktive Benutzer > k.berg > Kalender: s.lorenz als „Stellvertretung“, Haken „private Elemente“ aus, Speichern. "
	s += "Frau Lorenz einen Testtermin eintragen lassen. Hinweis an Frau Berg: private Termine als „privat“ markieren. Ticket, Rückmeldung."
	return s
