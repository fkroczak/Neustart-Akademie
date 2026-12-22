class_name Fall413
extends FallAdmin
## Auftrag 4.13: „Konto wird ständig gesperrt“ – Herr Kaiser hat am Montag sein Kennwort geändert; seitdem ist
## sein Konto alle halbe Stunde gesperrt. Ursache: Der Dienst „KanzleiAkte Sync“ auf SRV-APP01 läuft unter seinem
## persönlichen Konto mit dem alten Kennwort (`KundenAppServer`). Methode: Sicherheitsprotokoll des DC lesen
## (eventvwr.msc /computer=SRV-DC01, Ereignis 4740: Aufrufercomputername SRV-APP01), Dienste dort ansehen
## (services.msc /computer=SRV-APP01, „Anmelden als“), eigenes Dienstkonto anlegen (ohne Änderungspflicht, Gruppe
## mit Zugriff auf die Akten), Dienst umstellen und starten, dann Herrn Kaiser entsperren und prüfen.
## Entsperren allein hilft nur bis zum nächsten Startversuch (30 Minuten). Falle: Kontosperrung abschalten. Fehlerkatalog: adm-sperrquelle.
## Keine Koordinaten.

const SAM := "t.kaiser"

const FRAGEN_413 := [
	{"id": "was", "frage": "Was passiert genau?",
		"antwort": "Herr Kaiser kann sich immer wieder nicht anmelden: „Konto gesperrt“. Ich entsperre es, und eine halbe Stunde später ist es wieder zu.",
		"notiz": "Wiederkehrende Sperre in festem Takt: Ein Gerät oder Dienst probiert ein falsches Kennwort."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit Montag. Da musste er sein Kennwort ändern – das neue tippt er bestimmt richtig ein, sagt er.",
		"notiz": "Seit der Kennwortänderung: Irgendwo ist noch das alte Kennwort hinterlegt."},
	{"id": "wo", "frage": "Wo ist Herr Kaisers Konto sonst noch eingetragen?",
		"antwort": "Hm … Letztes Jahr hat er den Akten-Abgleich auf dem Server eingerichtet. Mit seinem Konto, er war ja Admin dafür.",
		"notiz": "Verdacht: Dienst oder geplanter Task auf einem Server unter seinem persönlichen Konto."},
	# Fangfrage
	{"id": "abschalten", "falle": true, "frage": "Ich schalte die Kontosperrung einfach ab – dann ist Ruhe, oder?",
		"antwort": "Ist die nicht genau dafür da, dass niemand Kennwörter durchprobieren kann?",
		"notiz": "Falle: Die Sperrrichtlinie schützt vor Kennwortraten. Ursache suchen, nicht den Schutz abschalten."},
]

const ZEILEN_413 := [
	{"id": "fa", "text": "Anfrage: Konto t.kaiser seit der Kennwortänderung wiederholt gesperrt"},
	{"id": "befund", "text": "Befund: DC-Sicherheitsprotokoll Ereignis 4740, Aufrufercomputer SRV-APP01; Dienst „KanzleiAkte Sync“ mit altem Kennwort"},
	{"id": "richtlinie", "text": "Kontosperrungsrichtlinie deaktiviert"},
	{"id": "dienstkonto", "text": "Eigenes Dienstkonto angelegt (ohne Kennwortänderungspflicht, Zugriff auf Akten), Dienst darauf umgestellt und gestartet"},
	{"id": "kaiser", "text": "Dienst mit dem neuen Kennwort von Herrn Kaiser neu eingerichtet"},
	{"id": "test1", "text": "Test: Dienst läuft ohne Fehler, Konto t.kaiser entsperrt und bleibt entsperrt"},
	{"id": "kunde", "text": "Frau Berg informiert: Dienste laufen künftig nie unter persönlichen Konten"},
]

var quelle := false            ## 4740 mit Aufrufercomputer gelesen
var dienst_gesehen := false
var kaiser_selbst := false     ## Dienst mit Herrn Kaisers Kennwort repariert (Notlösung)
var test_ok := false
var entsperrt_vorher := 0      ## entsperrt, solange die Ursache noch lief
var app: KundenAppServer = null


func _init() -> void:
	last_line = "Hallo! Herr Kaiser wird ständig aus seinem Konto ausgesperrt. Ich entsperre und entsperre …"


func auftrag_id() -> String:
	return "4.13"


func titel() -> String:
	return "Auftrag 4.13: „Konto wird ständig gesperrt“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_413


func ticket_zeilen() -> Array:
	return ZEILEN_413


func ticket_nr() -> String:
	return "#20261222-413"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei Berg. Das Konto von Herrn Kaiser wird ständig gesperrt.", "farbe": Color(0.3, 0.4, 0.55)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	var b: Dictionary = d.finde(SAM)
	b["gesperrt"] = true
	b["fehlversuche"] = 5
	app = KundenAppServer.neu(d)
	d.app = app
	return d


func _process(delta: float) -> void:
	super(delta)
	if finished or app == null:
		return
	app.zeit(delta * Game.speed)


func informieren_text() -> String:
	return "Hinweis: Dienste nie unter persönlichen Konten"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Ein eigenes Konto nur für den Dienst – und Herr Kaiser kann sein Kennwort ändern, wann er will. Gut!"
	log_event("Frau Berg informiert (Dienstkonten statt persönlicher Konten)")
	talk_customer()


# ---------------------------------------------------------------- Fall-Hooks

func sperrquelle_gelesen(text: String) -> void:
	if KundenAppServer.NAME in text and not quelle:
		quelle = true
		log_event("Sperrquelle gefunden: Ereignis 4740, Aufrufercomputer %s" % KundenAppServer.NAME)


func dienste_angezeigt() -> void:
	if not dienst_gesehen:
		dienst_gesehen = true
		log_event("Dienste auf %s: „%s“ läuft als %s\\%s" % [KundenAppServer.NAME, KundenAppServer.DIENST, Kundendomaene.NETBIOS, app.konto])


func kennwort_selbst(sam: String) -> void:
	if sam == SAM and not kaiser_selbst:
		kaiser_selbst = true
		log_event("Herr Kaiser hat sein Kennwort im Dienst hinterlegt (persönliches Konto bleibt Dienstkonto)")


func dienst_geaendert(_t: String) -> void:
	test_ok = false


func ad_geaendert(art: String, sam: String, _detail: String) -> void:
	if art == "Konto entsperrt" and sam == SAM and not app.funktioniert():
		entsperrt_vorher += 1
		if entsperrt_vorher == 1:
			Game.msg("Entsperrt – aber die Ursache läuft noch. In spätestens 30 Minuten ist das Konto wieder gesperrt.")
	if art in ["Gruppe hinzugefügt", "Gruppe entfernt", "Konto deaktiviert"]:
		test_ok = false


func ad_eigenschaften(sam: String) -> void:
	if sam == SAM and _behoben():
		test_ok = true
		log_event("Test: Konto t.kaiser nicht gesperrt, Dienst läuft")


func konto_gesperrt(sam: String) -> void:
	if sam == SAM:
		test_ok = false


# ---------------------------------------------------------------- Zustand

func _kaiser() -> Dictionary:
	return Kundendomaene.aktiv.finde(SAM)


func _dienstkonto() -> bool:
	return app.konto != SAM and app.konto != KundenAppServer.SYSTEM and not app.konto in ["k.berg", "s.lorenz", "o.aydin", "adm.systemhaus"]


func _behoben() -> bool:
	return app.funktioniert() and not _kaiser()["gesperrt"]


func _ursache_bekannt() -> bool:
	return quelle or dienst_gesehen


func admin_ziel() -> String:
	if not quelle:
		return "Woher kommt die Sperre? Sicherheitsprotokoll des DC: Win+R eventvwr.msc /computer=SRV-DC01, Ereignis 4740."
	if not dienst_gesehen:
		return "Aufrufercomputer SRV-APP01: dort die Dienste ansehen (services.msc /computer=SRV-APP01)."
	if not app.funktioniert():
		return "Dienst umstellen: eigenes Dienstkonto statt persönlichem Konto, Zugriff auf die Akten, dann starten."
	if _kaiser()["gesperrt"]:
		return "Ursache behoben: jetzt Herrn Kaiser entsperren (dsa.msc > Eigenschaften > Konto entsperren)."
	if not test_ok:
		return "Prüfen: Eigenschaften von Thomas Kaiser – nicht gesperrt, Dienst läuft."
	return "Ticket [N], Hinweis an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	if not quelle:
		return "Die Sperre protokolliert der Domänencontroller: eventvwr.msc /computer=SRV-DC01, Sicherheit, Ereignis 4740 auswählen – dort steht der Aufrufercomputername."
	if not dienst_gesehen:
		return "Auf SRV-APP01 läuft etwas mit dem alten Kennwort: services.msc /computer=SRV-APP01, Spalte „Anmelden als“."
	if not app.funktioniert():
		return "dsa.msc: Neuer Benutzer z. B. svc-akte, Haken „Kennwort bei nächster Anmeldung ändern“ weg, Mitglied von „Anwälte“ (Zugriff auf Akten). Dann im Dienst „Anmelden als“ mit diesem Kennwort, Starten."
	return super()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return quelle and dienst_gesehen
		"dienstkonto":
			return _dienstkonto() and app.funktioniert()
		"kaiser":
			return app.konto == SAM and kaiser_selbst and app.funktioniert()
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
	var doc_core: bool = doc.get("fa", false) and (doc.get("dienstkonto", false) or doc.get("kaiser", false))
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and test_ok and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and _dienstkonto() and quelle and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[app.funktioniert(), "Dienst „KanzleiAkte Sync“ läuft ohne Fehler"],
		[not _kaiser()["gesperrt"], "Konto t.kaiser entsperrt"],
		[test_ok, "Nach der Lösung geprüft: nicht gesperrt, Dienst läuft"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[quelle and doc.get("befund", false), "Sperrquelle über Ereignis 4740 gefunden und dokumentiert"],
		[_dienstkonto(), "Sonderleistung: eigenes Dienstkonto statt persönlichem Konto"],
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
	var s := "Fragen: Sperre im Takt seit der Kennwortänderung, Konto auch auf dem Server eingetragen. Sperrrichtlinie nicht abschalten. "
	s += "Admin-PC: eventvwr.msc /computer=SRV-DC01 > Sicherheit > Ereignis 4740: Aufrufercomputername SRV-APP01 (davor 4771, falsches Kennwort). "
	s += "services.msc /computer=SRV-APP01: „KanzleiAkte Sync“ läuft als KANZLEI-BERG\\t.kaiser, Fehler 1069. "
	s += "dsa.msc: Dienstkonto svc-akte anlegen (ohne Kennwortänderungspflicht), Mitglied von „Anwälte“. Dienst: Anmelden als svc-akte, Kennwort, Starten. "
	s += "Erst dann Herrn Kaiser entsperren, Eigenschaften prüfen. Ticket, Kundin: Dienste nie unter persönlichen Konten."
	return s
