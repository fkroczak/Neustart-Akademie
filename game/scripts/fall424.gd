class_name Fall424
extends FallAdmin
## Auftrag 4.24: „Intranet zeigt eine Sicherheitswarnung“ – Das HTTPS-Zertifikat des Intranets auf SRV-APP01
## (`Kundendomaene.web`) ist seit 7 Tagen abgelaufen: Alle Browser zeigen NET::ERR_CERT_DATE_INVALID, die
## Mitarbeiter klicken „Weiter (unsicher)“. Methode: Seite öffnen, Zertifikat anzeigen (Gültig bis), im
## Webserver-Manager (inetmgr) ein Domänenzertifikat der internen CA erstellen und an https:443 binden, Seite neu
## laden. Fallen: Warnung übergehen; selbstsigniertes Zertifikat (dann NET::ERR_CERT_AUTHORITY_INVALID).
## Fehlerbild: adm-zertifikat-abgelaufen. Keine Koordinaten (Admin-PC von FallAdmin).

const FRAGEN_424 := [
	{"id": "was", "frage": "Was genau erscheint?",
		"antwort": "„Ihre Verbindung ist nicht privat“. Wir klicken dann immer auf Erweitert und Weiter.",
		"notiz": "Zertifikatswarnung im Browser; Mitarbeiter übergehen sie – Sicherheitsrisiko, Gewöhnungseffekt."},
	{"id": "seit", "frage": "Seit wann?",
		"antwort": "Seit letzter Woche, ungefähr seit Dienstag.",
		"notiz": "Seit etwa einer Woche: Ablaufdatum des Zertifikats prüfen."},
	{"id": "alle", "frage": "Betrifft es alle PCs?",
		"antwort": "Ja, alle. Auch am Handy im WLAN.",
		"notiz": "Alle Clients: Ursache liegt am Server (Zertifikat), nicht am einzelnen PC."},
	# Fangfrage
	{"id": "ignorieren", "falle": true, "frage": "Sagen Sie den Kollegen einfach, sie sollen die Warnung wegklicken.",
		"antwort": "Das machen wir ja schon. Aber ist das nicht gefährlich?",
		"notiz": "Falle: Warnungen wegklicken trainiert genau das Verhalten, das Angreifer ausnutzen."},
]

const ZEILEN_424 := [
	{"id": "fa", "text": "Anfrage: Intranet zeigt „Ihre Verbindung ist nicht privat“ an allen PCs"},
	{"id": "befund", "text": "Befund: NET::ERR_CERT_DATE_INVALID, Serverzertifikat seit 7 Tagen abgelaufen"},
	{"id": "selbst", "text": "Selbstsigniertes Zertifikat eingebunden"},
	{"id": "ausnahme", "text": "Ausnahme im Browser hinzugefügt"},
	{"id": "inst", "text": "Neues Domänenzertifikat der Kanzlei-Berg-CA erstellt und an https:443 gebunden"},
	{"id": "test1", "text": "Test: Intranet öffnet ohne Warnung, Zertifikat gültig"},
	{"id": "kunde", "text": "Kunde informiert: Warnungen nicht wegklicken, Ablauf im Kalender vormerken"},
]

var zert_gesehen := false     ## Zertifikat mit Ablaufdatum angesehen, solange abgelaufen
var warnung_gesehen := false
var getestet := false         ## Seite nach dem Binden ohne Warnung geöffnet
var unsicher := false         ## „Weiter (unsicher)“ geklickt
var selbst := false           ## selbstsigniertes Zertifikat gebunden


func _init() -> void:
	last_line = "Hallo, Brückner von der Kanzlei Berg. Unser Intranet bringt seit einer Woche so eine rote Warnung."


func auftrag_id() -> String:
	return "4.24"


func titel() -> String:
	return "Auftrag 4.24: „Intranet zeigt eine Sicherheitswarnung“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_424


func ticket_zeilen() -> Array:
	return ZEILEN_424


func ticket_nr() -> String:
	return "#20261222-424"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg. Das Intranet zeigt eine Zertifikatswarnung.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	d.web = KundenWeb.neu()
	return d


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	super(pc, c13)
	ad_geoeffnet_flag = true


func _web() -> KundenWeb:
	return domaene.web


func intranet_geoeffnet(st: String) -> void:
	if st != "ok" and not warnung_gesehen:
		warnung_gesehen = true
		log_event("Intranet: %s" % _web().fehlercode())
	if st == "ok" and _richtig() and not getestet:
		getestet = true
		log_event("Funktionstest: Intranet ohne Warnung")


func zertifikat_angesehen(z: Dictionary) -> void:
	if int(z.get("bis", 0)) < 0 and not zert_gesehen:
		zert_gesehen = true
		log_event("Zertifikat angesehen: gültig bis %s (abgelaufen)" % KundenWeb.datum(int(z["bis"])))


func web_geaendert(art: String) -> void:
	match art:
		"unsicher_weiter":
			if not unsicher:
				unsicher = true
				malus.append([-5, "Zertifikatswarnung selbst übergangen"])
		"binden":
			if _web().zert().get("aussteller", "") != KundenWeb.CA and not selbst:
				selbst = true
				malus.append([-10, "Selbstsigniertes Zertifikat gebunden: Browser warnen weiter (NET::ERR_CERT_AUTHORITY_INVALID)"])


func _richtig() -> bool:
	return _web().status() == "ok"


func _ursache_bekannt() -> bool:
	return warnung_gesehen or zert_gesehen or _richtig()


func informieren_text() -> String:
	return "Hinweis: Warnungen ernst nehmen, Ablauf vormerken"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Also nicht mehr wegklicken, sondern melden. Und der Ablauf kommt in den Kalender. Danke!"
	log_event("Kunde informiert (Warnungen melden, Ablauf vormerken)")
	talk_customer()


func admin_ziel() -> String:
	if not warnung_gesehen:
		return "Win+R: https://intranet.kanzlei-berg.local – Warnung ansehen, „Zertifikat anzeigen“."
	if not _richtig():
		return "Win+R: inetmgr – neues Zertifikat der internen CA erstellen und an https:443 binden."
	if not getestet:
		return "Prüfen: Intranet erneut öffnen."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not zert_gesehen and not _richtig():
		return "Im Browser „Zertifikat anzeigen“: Gültig bis … – der Fehlercode nennt die Ursache (DATE_INVALID)."
	if not _richtig() and _web().status() == "unbekannt":
		return "Selbstsigniert vertraut kein PC. „Domänenzertifikat erstellen“ – der internen CA vertrauen alle Domänen-PCs."
	if not _richtig():
		return "Webserver-Manager: „Domänenzertifikat erstellen …“, neue Zeile wählen, „An https:443 binden“."
	return "Intranet neu öffnen – dann Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return warnung_gesehen and zert_gesehen
		"selbst":
			return selbst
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
	var bronze: bool = _richtig()
	var silver: bool = bronze and getestet and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and warnung_gesehen and zert_gesehen and doc.get("befund", false) and informed and in_time and not unsicher
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Gültiges Domänenzertifikat an https:443 gebunden"],
		[getestet, "Funktionstest: Intranet ohne Warnung"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[warnung_gesehen and zert_gesehen and doc.get("befund", false), "Sonderleistung: Fehlercode und Ablaufdatum belegt und dokumentiert"],
		[not unsicher, "Warnung nicht selbst übergangen"],
		[informed, "Kunde informiert"],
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
	var s := "Fragen: was erscheint (Verbindung nicht privat), seit wann (etwa eine Woche), alle PCs (ja – also der Server)? Nicht zum Wegklicken raten. "
	s += "Win+R https://intranet.kanzlei-berg.local: NET::ERR_CERT_DATE_INVALID, „Zertifikat anzeigen“: seit 7 Tagen abgelaufen. "
	s += "Win+R inetmgr (SRV-APP01): „Domänenzertifikat erstellen“ bei der Kanzlei-Berg-CA – ihr vertrauen alle Domänen-PCs; selbstsigniert vertraut keiner. Neues Zertifikat an https:443 binden. "
	s += "Intranet erneut öffnen: sicher. Ticket, Kunden informieren: Warnungen melden statt wegklicken, Ablaufdatum vormerken."
	return s
