class_name Fall452
extends FallAdmin
## Auftrag 4.52: „Azubi darf sich nur zu Arbeitszeiten anmelden“ – Die minderjährige Auszubildende Lea Wagner (l.wagner)
## soll sich nur Montag bis Freitag von 7 bis 18 Uhr anmelden können (Jugendarbeitsschutz, Kanzleiregel). Anmeldezeiten
## des Kontos im Fall (`zeiten`: leer = immer, sonst Tage und Stunden). Methode (cmd am Admin-PC): `net user l.wagner
## /domain` (Erlaubte Anmeldezeiten: Immer), `net user l.wagner /times:Mo-Fr,07-18 /domain` (auch M-F,7am-6pm), erneut
## anzeigen, Anmeldetest im Gespräch (8:00 geht, 19:30 abgewiesen). Ohne /domain: Benutzer lokal nicht gefunden.
## Fallen: Konto abends von Hand deaktivieren (Fangfrage), Samstag mit erlauben (Bronze). Fehlerbild: adm-anmeldezeiten.

const SAM := "l.wagner"

const FRAGEN_452 := [
	{"id": "was", "frage": "Was genau soll eingestellt werden?",
		"antwort": "Frau Wagner ist 16 und bei uns in der Ausbildung. Sie soll nur Montag bis Freitag zwischen 7 und 18 Uhr an den PC kommen – auch nicht von zu Hause.",
		"notiz": "l.wagner: Mo–Fr 7–18 Uhr."},
	{"id": "warum", "frage": "Gibt es einen Anlass?",
		"antwort": "Sie hat letzten Sonntag abends noch Akten bearbeitet, aus Fleiß. Darf sie aber nicht, sie ist minderjährig.",
		"notiz": "Jugendarbeitsschutz: keine Arbeit am Wochenende und abends."},
	{"id": "konto", "frage": "Wie lautet ihr Anmeldename?",
		"antwort": "l.wagner, steht auf ihrem Ausweis.",
		"notiz": "Konto l.wagner."},
	# Fangfrage
	{"id": "hand", "falle": true, "frage": "Ich deaktiviere das Konto einfach jeden Abend und aktiviere es morgens wieder.",
		"antwort": "Jeden Tag? Das schaffen wir doch nie. Und wenn es mal vergessen wird, steht sie morgens vor verschlossener Tür.",
		"notiz": "Falle: Handarbeit statt Kontoeinstellung."},
]

const ZEILEN_452 := [
	{"id": "fa", "text": "Anfrage: Anmeldezeiten für l.wagner (Auszubildende, minderjährig)"},
	{"id": "befund", "text": "Befund: l.wagner hatte „Erlaubte Anmeldezeiten: Immer“"},
	{"id": "hand", "text": "Konto wird abends deaktiviert und morgens aktiviert"},
	{"id": "inst", "text": "Anmeldezeiten l.wagner auf Montag bis Freitag 07:00–18:00 gesetzt"},
	{"id": "test1", "text": "Test: Anmeldung 8:00 möglich, 19:30 abgewiesen"},
	{"id": "kunde", "text": "Herr Brückner informiert: Anmeldezeiten gelten an allen Domänen-PCs"},
]

## Leer = immer; sonst {"werktage": bool, "samstag": bool, "von": int, "bis": int}.
var zeiten := {}
var befund_user := false
var test_frueh := false
var test_spaet := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Unsere Auszubildende soll sich nur noch zu den Arbeitszeiten anmelden können. Geht das?"


func auftrag_id() -> String:
	return "4.52"


func titel() -> String:
	return "Auftrag 4.52: „Azubi darf sich nur zu Arbeitszeiten anmelden“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_452


func ticket_zeilen() -> Array:
	return ZEILEN_452


func ticket_nr() -> String:
	return "#20261224-452"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	return Kundendomaene.neu()


## Darf l.wagner sich zu dieser Zeit anmelden? tag 0 = Montag … 6 = Sonntag.
func darf(tag: int, stunde: float) -> bool:
	if zeiten.is_empty():
		return true
	var tag_ok: bool = (tag <= 4 and zeiten["werktage"]) or (tag == 5 and zeiten["samstag"])
	return tag_ok and stunde >= zeiten["von"] and stunde < zeiten["bis"]


func _stunde(z: String, pm: String) -> int:
	var h := int(z)
	if pm == "pm" and h < 12:
		h += 12
	return h


## /times:Wert wie net user: Tage (Mo-Fr, M-F, Montag-Freitag, Mo-Sa …) und Stunden (07-18, 7am-6pm, 07:00-18:00).
func _times(wert: String) -> Variant:
	if wert == "all" or wert == "alle":
		return {}
	if wert == "" :
		return null
	var re := RegEx.new()
	re.compile("(\\d{1,2})(?::00)?(am|pm)?-(\\d{1,2})(?::00)?(am|pm)?")
	var m := re.search(wert)
	if m == null:
		return null
	var tage := wert.get_slice(",", 0)
	var werktage := tage in ["mo-fr", "m-f", "montag-freitag", "monday-friday", "mo-sa", "m-sa", "montag-samstag"]
	var samstag := tage in ["mo-sa", "m-sa", "montag-samstag"]
	if not werktage:
		return null
	return {"werktage": true, "samstag": samstag, "von": _stunde(m.get_string(1), m.get_string(2)), "bis": _stunde(m.get_string(3), m.get_string(4))}


func _zeiten_text() -> String:
	if zeiten.is_empty():
		return "Immer"
	var t := "Montag    %02d:00 - %02d:00\n" % [zeiten["von"], zeiten["bis"]]
	for d in ["Dienstag", "Mittwoch", "Donnerstag", "Freitag"]:
		t += "                             %-9s %02d:00 - %02d:00\n" % [d, zeiten["von"], zeiten["bis"]]
	if zeiten["samstag"]:
		t += "                             %-9s %02d:00 - %02d:00\n" % ["Samstag", zeiten["von"], zeiten["bis"]]
	return t.strip_edges(false, true)


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	if prog.to_lower() != "net" or args.size() < 2 or str(args[0]).to_lower() != "user" or str(args[1]).to_lower() != SAM:
		return null
	if not "/domain" in al:
		return "Der Benutzername konnte nicht gefunden werden.\n\nWeitere Hilfe erhalten Sie durch Eingabe von NET HELPMSG 2221.\n(l.wagner ist ein Domänenkonto: /domain anhängen)"
	Game.add_time(5, "netz")
	var i := al.find("/times:")
	if i >= 0:
		var wert := al.substr(i + 7).strip_edges().get_slice(" ", 0)
		var z = _times(wert)
		if z == null:
			return "Ungültige Anmeldezeit: %s\n\nBeispiel: net user l.wagner /times:Mo-Fr,07-18 /domain\nDer Befehl wurde nicht erfolgreich ausgeführt." % wert
		zeiten = z
		test_frueh = false
		test_spaet = false
		log_event("net user l.wagner /times:%s" % wert)
		return "Der Befehl wurde erfolgreich ausgeführt."
	if not befund_user and zeiten.is_empty():
		befund_user = true
		log_event("net user l.wagner: Anmeldezeiten Immer")
	var t := "Die Anforderung wird auf einem Domänencontroller für die Domäne kanzlei-berg.local ausgeführt.\n\n"
	t += "Benutzername                 l.wagner\nVollständiger Name           Lea Wagner\nBeschreibung                 Auszubildende\nKonto aktiv                  Ja\nKonto abgelaufen             Nie\n\n"
	t += "Erlaubte Arbeitsstationen    Alle\n"
	t += "Erlaubte Anmeldezeiten       %s\n\n" % _zeiten_text()
	t += "Lokale Gruppenmitgliedschaften\nGlobale Gruppenmitgliedschaften *Domänen-Benutzer *Sekretariat\nDer Befehl wurde erfolgreich ausgeführt."
	return t


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Anmeldetest: Frau Wagner Dienstag 8:00 (Testuhr)", func(): anmeldetest(1, 8.0)])
	opts.append(["Anmeldetest: Frau Wagner Dienstag 19:30 (Testuhr)", func(): anmeldetest(1, 19.5)])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func anmeldetest(tag: int, stunde: float) -> void:
	Game.add_time(60, "fragen")
	var ok := darf(tag, stunde)
	if ok:
		last_line = "Frau Wagner (%s): Angemeldet, der Desktop ist da." % _uhr(stunde)
	else:
		last_line = "Frau Wagner (%s): „Aufgrund von Kontoeinschränkungen können Sie sich zurzeit nicht anmelden.“" % _uhr(stunde)
	if _behoben():
		if stunde < 12.0 and ok and not test_frueh:
			test_frueh = true
			log_event("Anmeldetest 8:00: möglich")
		if stunde > 18.0 and not ok and not test_spaet:
			test_spaet = true
			log_event("Anmeldetest 19:30: abgewiesen")
	talk_customer()


func _uhr(h: float) -> String:
	return "%d:%02d" % [int(h), int((h - int(h)) * 60)]


func informieren_text() -> String:
	return "Herrn Brückner informieren (Anmeldezeiten)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Das gilt an jedem PC in der Domäne, auch per Fernzugriff. Und wenn sie mal länger bleiben muss, melden wir uns bei Ihnen."
	log_event("Kunde informiert (Anmeldezeiten)")
	talk_customer()


func _behoben() -> bool:
	return not zeiten.is_empty() and not zeiten["samstag"] and zeiten["von"] == 7 and zeiten["bis"] == 18


func _ursache_bekannt() -> bool:
	return befund_user


func admin_ziel() -> String:
	if not befund_user:
		return "cmd: net user l.wagner /domain"
	if not _behoben():
		return "cmd: net user l.wagner /times:Mo-Fr,07-18 /domain"
	if not test_frueh:
		return "Am Tresen: Anmeldetest 8:00."
	if not test_spaet:
		return "Am Tresen: Anmeldetest 19:30."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not _behoben():
		return "Anmeldezeiten sind eine Eigenschaft des Kontos: net user … /times: setzt sie für die ganze Domäne."
	return "Beide Seiten testen: innerhalb der Zeit anmelden, außerhalb abgewiesen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_user
		"hand":
			return false
		"inst":
			return _behoben()
		"test1":
			return test_frueh and test_spaet
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false) and doc.get("test1", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = not darf(1, 19.5) and not darf(6, 10.0)
	var silver: bool = _behoben() and test_frueh and test_spaet and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Abends und sonntags keine Anmeldung mehr"],
		[_behoben(), "Genau Montag bis Freitag 7–18 Uhr"],
		[test_frueh and test_spaet, "Anmeldetest: 8:00 geht, 19:30 abgewiesen"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Ausgangszustand des Kontos geprüft"],
		[informed, "Herr Brückner informiert"],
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
	var s := "Fragen: was soll gelten (Mo–Fr 7–18 Uhr), Anlass, Anmeldename. Konto nicht täglich von Hand sperren. "
	s += "Admin-PC, cmd: net user l.wagner /domain – Erlaubte Anmeldezeiten: Immer. net user l.wagner /times:Mo-Fr,07-18 /domain, erneut anzeigen. "
	s += "Anmeldetest 8:00 (geht) und 19:30 (abgewiesen). Ticket, Herrn Brückner informieren."
	return s
