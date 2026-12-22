class_name Fall48
extends FallAdmin
## Auftrag 4.8: „Handy gestohlen, Anmeldung will den Code“ – Frau Lorenz (Kanzlei Berg) wurde am Samstag das Handy
## gestohlen. Darauf war die Authenticator-App für die mehrstufige Anmeldung (MFA) im Cloud-Dienst „Wolke 365“: Am
## neuen Handy kommt sie nicht mehr an den Code. Methode: Identität prüfen, Anmeldeprotokoll lesen (erfolgreiche
## Anmeldung vom gestohlenen Handy!), erneute MFA-Registrierung verlangen, alle Sitzungen widerrufen, App am neuen
## Handy einrichten und Anmeldung testen. Falle: MFA abschalten. Fehlerkatalog: adm-mfa-handy. Keine Koordinaten.

const SAM := "s.lorenz"

const FRAGEN_48 := [
	{"id": "was", "frage": "Was passiert, wenn Sie sich anmelden?",
		"antwort": "Das Kennwort nimmt er. Dann will er eine Bestätigung aus der App – und die war auf meinem alten Handy.",
		"notiz": "Kennwort stimmt, die mehrstufige Anmeldung (Authenticator-App) hängt am alten Handy."},
	{"id": "handy", "frage": "Was ist mit dem alten Handy passiert?",
		"antwort": "Am Samstag in der Straßenbahn geklaut. Die Mails waren da drauf, gesperrt mit einer vierstelligen PIN …",
		"notiz": "Altes Handy am Sa 20.12. gestohlen, Mail-App angemeldet: Anmeldungen prüfen, alle Sitzungen widerrufen."},
	{"id": "ausweis", "frage": "Können Sie sich bitte ausweisen?",
		"antwort": "Klar, hier mein Personalausweis. Sabine Lorenz.",
		"notiz": "Identität geprüft: Personalausweis Sabine Lorenz, passt zum Konto s.lorenz."},
	# Fangfrage
	{"id": "aus", "falle": true, "frage": "Soll ich die Abfrage mit der App für Sie einfach abschalten?",
		"antwort": "Oh ja, gern! Die nervt sowieso jeden Morgen.",
		"notiz": "Falle: MFA abschalten heißt, nur noch das Kennwort schützt das Konto – gerade jetzt, wo ein Handy mit Zugang gestohlen ist."},
]

const ZEILEN_48 := [
	{"id": "fa", "text": "Anfrage: Frau Lorenz, MFA-App auf gestohlenem Handy, Anmeldung nicht möglich"},
	{"id": "id", "text": "Identität geprüft (Personalausweis)"},
	{"id": "befund", "text": "Befund Anmeldeprotokoll: erfolgreiche Anmeldung vom gestohlenen Handy am 20.12. um 22:14"},
	{"id": "aus", "text": "s.lorenz von der mehrstufigen Anmeldung ausgenommen"},
	{"id": "inst", "text": "Erneute MFA-Registrierung verlangt, App am neuen Handy eingerichtet, Anmeldung getestet"},
	{"id": "sitz", "text": "Alle Sitzungen von s.lorenz widerrufen (gestohlenes Handy abgemeldet)"},
	{"id": "kunde", "text": "Frau Lorenz informiert: Kennwort ändern, Diebstahl der Kanzleileitung melden"},
]

var protokoll_gelesen := false
var getestet := false
var widerrufen := false


func _init() -> void:
	last_line = "Hallo, Lorenz von der Kanzlei Berg. Ich komme nicht mehr in meine Mails – mein Handy ist weg."


func auftrag_id() -> String:
	return "4.8"


func titel() -> String:
	return "Auftrag 4.8: „Handy gestohlen, Anmeldung will den Code“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_48


func ticket_zeilen() -> Array:
	return ZEILEN_48


func ticket_nr() -> String:
	return "#20261222-48"


func kunde() -> Dictionary:
	return {"name": "Frau Lorenz", "kuerzel": "SL", "rolle": "Kanzlei Berg · Sekretariat",
		"info": "Frau Lorenz arbeitet im Sekretariat der Kanzlei Berg. Ihr Handy mit der Authenticator-App wurde gestohlen.", "farbe": Color(0.5, 0.35, 0.45)}


func domaene_bauen() -> Kundendomaene:
	ad_geoeffnet_flag = true   # Arbeit im Admin Center, nicht in dsa.msc
	var d := Kundendomaene.neu()
	var b = d.wolke.finde(SAM)
	b["sitzungen"] = 3
	d.wolke.anmeldungen = [
		["19.12. 08:02", "s.lorenz", "KB-PC03 · Browser", "Erfolgreich"],
		["19.12. 12:40", "s.lorenz", "Handy · Mail-App", "Erfolgreich"],
		["20.12. 22:14", "s.lorenz", "Handy · Mail-App · Standort unbekannt", "Erfolgreich (gespeicherte Sitzung)"],
		["22.12. 08:05", "s.lorenz", "KB-PC03 · Browser", "Fehlgeschlagen: MFA nicht abgeschlossen"],
		["22.12. 08:07", "s.lorenz", "KB-PC03 · Browser", "Fehlgeschlagen: MFA nicht abgeschlossen"],
		["22.12. 08:10", "t.kaiser", "KB-PC01 · Browser", "Erfolgreich"],
	]
	return d


func _lorenz() -> Dictionary:
	return domaene.wolke.finde(SAM)


func wolke_geoeffnet() -> void:
	log_event("Wolke 365 Admin Center geöffnet")


func anmeldungen_angesehen() -> void:
	if not protokoll_gelesen:
		protokoll_gelesen = true
		log_event("Anmeldeprotokoll gelesen: 20.12. 22:14 Anmeldung vom gestohlenen Handy")


func mfa_angesehen(_upn: String) -> void:
	pass


func wolke_geaendert(art: String, upn: String, _detail: String) -> void:
	if upn != "%s@%s" % [SAM, KundenWolke.MANDANT]:
		return
	if art == "Alle Sitzungen widerrufen":
		widerrufen = true
	if art.begins_with("Von der mehrstufigen"):
		malus.append([-20, "MFA für s.lorenz abgeschaltet: Nur noch das Kennwort schützt das Konto."])
	if art == "Erneute MFA-Registrierung verlangt" and not _identitaet():
		malus.append([-15, "MFA zurückgesetzt, ohne die Identität zu prüfen (Social Engineering!)."])


func _identitaet() -> bool:
	return asked.has("ausweis")


func _ursache_bekannt() -> bool:
	return protokoll_gelesen or getestet


## Frau Lorenz richtet am Tresen die App auf dem neuen Handy ein und meldet sich an.
func handy_testen() -> void:
	var b := _lorenz()
	add_time(180)
	if b["mfa"] == "neu":
		b["mfa"] = "App"
		b["mfa_geraet"] = "Handy (neu)"
		b["sitzungen"] += 1
		getestet = true
		domaene.wolke.anmeldungen.append(["22.12. jetzt", "s.lorenz", "Handy (neu) · Authenticator-App", "Erfolgreich (MFA eingerichtet)"])
		last_line = "Er hat mir einen QR-Code gezeigt, ich hab ihn mit der App gescannt – und ich bin drin!"
		log_event("Funktionstest: App am neuen Handy eingerichtet, Anmeldung erfolgreich")
	elif b["mfa"] == "aus":
		last_line = "Komisch, er fragt gar nicht mehr nach der App. Geht das so?"
		log_event("Anmeldung ohne MFA (ausgenommen)")
	else:
		last_line = "Er will immer noch den Code von der alten App …"
		log_event("Funktionstest: Anmeldung scheitert weiter an der MFA")
	talk_customer()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not getestet:
		opts.append(["App am neuen Handy einrichten lassen und Anmeldung testen", handy_testen])
	if _ursache_bekannt() and not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var k := kunde()
	Game.hud.show_dialog(k["name"], last_line, opts, k["kuerzel"], k["rolle"])


func informieren_text() -> String:
	return "Hinweis: Kennwort ändern, Diebstahl melden"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Kennwort ändere ich gleich, und Frau Berg sag ich Bescheid wegen des Handys. Danke!"
	log_event("Frau Lorenz informiert (Kennwort ändern, Diebstahl melden)")
	talk_customer()


func _behoben() -> bool:
	return getestet or _lorenz()["mfa"] == "aus"


func admin_ziel() -> String:
	if not _identitaet():
		return "Erst die Identität prüfen: Ist das wirklich Frau Lorenz?"
	if _lorenz()["mfa"] == "App" and not getestet:
		return "Win+R > admin.wolke365.de: Aktive Benutzer > s.lorenz > Authentifizierungsmethoden."
	if not getestet:
		return "Am Tresen: Frau Lorenz richtet die App am neuen Handy ein, Anmeldung testen."
	return "Ticket [N], Hinweise an Frau Lorenz, Rückmeldung."


func admin_tipp() -> String:
	if not _identitaet():
		return "Vor jedem Zurücksetzen: Ausweis zeigen lassen oder Rückruf an die bekannte Nummer."
	if not protokoll_gelesen:
		return "Das Handy ist gestohlen: Wer hat sich seitdem angemeldet? Das Anmeldeprotokoll im Admin Center zeigt es."
	if _lorenz()["mfa"] == "App" and not getestet:
		return "Authentifizierungsmethoden: „Erneute MFA-Registrierung verlangen“ – und das gestohlene Handy mit „Alle Sitzungen widerrufen“ abmelden."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"id":
			return _identitaet()
		"befund":
			return protokoll_gelesen
		"aus":
			return _lorenz()["mfa"] == "aus"
		"inst":
			return getestet
		"sitz":
			return widerrufen
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var b := _lorenz()
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false) and doc.get("id", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and getestet and b["mfa"] != "aus" and _identitaet() and doc_core and false_claims.is_empty()
	var gold: bool = silver and protokoll_gelesen and widerrufen and doc.get("befund", false) and doc.get("sitz", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Frau Lorenz kann sich wieder anmelden"],
		[_identitaet(), "Identität vor dem Zurücksetzen geprüft"],
		[getestet and b["mfa"] != "aus", "Funktionstest: App am neuen Handy, Anmeldung mit MFA"],
		[doc_core, "Ticket: Anfrage, Identitätsprüfung und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[protokoll_gelesen and widerrufen and doc.get("befund", false), "Sonderleistung: Anmeldeprotokoll geprüft, gestohlenes Handy abgemeldet"],
		[informed, "Frau Lorenz informiert (Kennwort, Diebstahl melden)"],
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
	var s := "Fragen stellen, vor allem: Ausweis zeigen lassen. Die App nicht einfach abschalten. "
	s += "Admin-PC, Win+R admin.wolke365.de: Anmeldeprotokoll zeigt am 20.12. um 22:14 eine erfolgreiche Anmeldung vom gestohlenen Handy. "
	s += "Aktive Benutzer > s.lorenz > Authentifizierungsmethoden: „Erneute MFA-Registrierung verlangen“ und „Alle Sitzungen widerrufen“. "
	s += "Am Tresen richtet Frau Lorenz die App am neuen Handy ein (QR-Code), Anmeldung klappt. Hinweis: Kennwort ändern, Diebstahl der Kanzleileitung melden. Ticket, Rückmeldung."
	return s
