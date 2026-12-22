class_name Fall432
extends FallAdmin
## Auftrag 4.32: „Neuer Farblaser – bei Herrn Kaiser fehlt er“ – Der neue Farblaser im Sekretariat wird per
## Gruppenrichtlinie „Kanzlei – Farblaser“ verteilt; die Sicherheitsfilterung lässt nur die Gruppe „Farbdruck“ zu
## (teure Farbseiten). Herr Kaiser soll ab heute auch farbig drucken. Methode: gpresult /s NB-KAISER-01 /user
## kanzlei\\t.kaiser /r (GPO „Verweigert (Sicherheit)“), in gpmc.msc die Sicherheitsfilterung lesen, t.kaiser in
## dsa.msc der Gruppe Farbdruck hinzufügen; die Mitgliedschaft wirkt erst nach neuer Anmeldung (Token), dann erneut
## gpresult. Fallen: Sicherheitsfilterung auf „Authentifizierte Benutzer“ (alle drucken farbig), Drucker von Hand
## installieren. Fehlerkatalog: adm-gpo-sicherheitsfilter. Keine Koordinaten.

const SAM := "t.kaiser"
const PC := "NB-KAISER-01"
const GPO := "Kanzlei – Farblaser"
const GRUPPE := "Farbdruck"

const FRAGEN_432 := [
	{"id": "was", "frage": "Was genau fehlt bei Herrn Kaiser?",
		"antwort": "Der neue Farblaser aus dem Sekretariat taucht bei ihm einfach nicht auf. Bei mir und Frau Lorenz ist er da.",
		"notiz": "Farblaser fehlt nur bei t.kaiser, bei k.berg und s.lorenz vorhanden."},
	{"id": "wer", "frage": "Wer soll den Farblaser überhaupt nutzen dürfen?",
		"antwort": "Nur wer Mandantenpräsentationen macht – also ich, Frau Lorenz und ab heute Herr Kaiser. Die Farbseiten sind teuer.",
		"notiz": "Farbdruck bewusst eingeschränkt: Zugriff nur über die Gruppe, nicht für alle."},
	{"id": "abmelden", "frage": "Kann sich Herr Kaiser gleich einmal ab- und wieder anmelden?",
		"antwort": "Klar, er sitzt im Büro. Rufen Sie ihn einfach an, wenn es so weit ist.",
		"notiz": "t.kaiser kann sich nach der Änderung neu anmelden (neues Token mit der Gruppe)."},
	# Fangfrage
	{"id": "hand", "falle": true, "frage": "Soll ich ihm den Drucker einfach von Hand einrichten?",
		"antwort": "Wenn das hält … beim letzten Mal war er nach dem Notebook-Tausch wieder weg.",
		"notiz": "Falle: Von Hand eingerichtet geht beim nächsten Gerätetausch verloren; die Richtlinie soll es regeln."},
]

const ZEILEN_432 := [
	{"id": "fa", "text": "Anfrage: Farblaser fehlt bei t.kaiser (NB-KAISER-01)"},
	{"id": "befund", "text": "Befund gpresult: „Kanzlei – Farblaser“ gefiltert, Verweigert (Sicherheit); Filter = Gruppe Farbdruck"},
	{"id": "gruppe", "text": "t.kaiser der Gruppe Farbdruck hinzugefügt"},
	{"id": "alle", "text": "Sicherheitsfilterung auf Authentifizierte Benutzer umgestellt"},
	{"id": "hand", "text": "Drucker auf NB-KAISER-01 von Hand installiert"},
	{"id": "test", "text": "Nach neuer Anmeldung: gpresult zeigt „Kanzlei – Farblaser“ angewendet"},
	{"id": "kunde", "text": "Frau Berg informiert: Farbdruck weiter nur über die Gruppe Farbdruck"},
]

var befund := false       ## gpresult mit dem gefilterten GPO gelesen
var filter_gelesen := false
var neu_angemeldet := false
var test_ok := false
var fuer_alle := false


func _init() -> void:
	last_line = "Berg hier. Herr Kaiser soll ab heute auch auf den neuen Farblaser drucken – aber bei ihm ist er nicht da."


func auftrag_id() -> String:
	return "4.32"


func titel() -> String:
	return "Auftrag 4.32: „Neuer Farblaser – bei Herrn Kaiser fehlt er“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_432


func ticket_zeilen() -> Array:
	return ZEILEN_432


func ticket_nr() -> String:
	return "#20261222-432"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Katrin Berg leitet die Kanzlei. Der neue Farblaser soll nur für einige Mitarbeitende verfügbar sein.", "farbe": Color(0.45, 0.3, 0.35)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	d.gruppen[GRUPPE] = "Sicherheitsgruppe – Global · Sicherheitsfilterung GPO „Kanzlei – Farblaser“"
	d.gpos[GPO] = {"ou": Kundendomaene.OU_MA, "teil": "Benutzer", "filter": [GRUPPE], "sperre": {},
		"einstellungen": "Benutzerkonfiguration › Einstellungen › Drucker:\n  \\\\SRV-DC01\\Farblaser-Sekretariat (freigegebener Drucker, nicht Standard)"}
	for sam in ["k.berg", "s.lorenz"]:
		d.finde(sam)["gruppen"].append(GRUPPE)
	var pcs := {"k.berg": "NB-BERG-01", "t.kaiser": PC, "s.lorenz": "PC-EMPFANG", "o.aydin": "PC-BUCHHALTUNG"}
	for sam in pcs:
		var b = d.finde(sam)
		b["pc"] = pcs[sam]
		b["token"] = b["gruppen"].duplicate()
		b["gp_ou"] = b["ou"]
		b["gp_gpos"] = d.gpos_fuer(b["ou"], b)
	return d


func _kaiser() -> Dictionary:
	return domaene.finde(SAM)


func _angewendet() -> bool:
	return GPO in _kaiser()["gp_gpos"]


func gpresult(sam: String, ok: bool) -> void:
	if sam != SAM or not ok:
		return
	if not _angewendet():
		befund = true
		log_event("gpresult: „Kanzlei – Farblaser“ für t.kaiser verweigert (Sicherheit)")
	elif neu_angemeldet:
		test_ok = true
		log_event("gpresult: „Kanzlei – Farblaser“ für t.kaiser angewendet")


func gpo_gelesen(name: String) -> void:
	if name == GPO:
		filter_gelesen = true


func ad_geaendert(art: String, name: String, detail: String) -> void:
	if art == "GPO Sicherheitsfilterung" and name == GPO and detail == "Authentifizierte Benutzer" and not fuer_alle:
		fuer_alle = true
		malus.append([-15, "Sicherheitsfilterung auf alle Benutzer gestellt: Jeder bekommt den teuren Farblaser."])
	if art == "Gelöscht" and name == SAM:
		malus.append([-20, "Konto von Herrn Kaiser gelöscht."])


## Herr Kaiser meldet sich ab und wieder an (Anruf): neues Token, Gruppenrichtlinien werden neu angewendet.
func kaiser_neu_anmelden() -> void:
	var b := _kaiser()
	add_time(180)
	b["token"] = b["gruppen"].duplicate()
	b["gp_ou"] = b["ou"]
	b["gp_gpos"] = domaene.gpos_fuer(b["ou"], b)
	b["gp_zeit"] = "22.12.2026 um 09:%02d:10" % (int(game_time / 60.0) % 60)
	neu_angemeldet = true
	last_line = "Herr Kaiser sagt: abgemeldet, wieder angemeldet – und jetzt ist der Farblaser in seiner Druckerliste!" if _angewendet() else "Herr Kaiser hat sich neu angemeldet. Der Farblaser ist immer noch nicht da."
	log_event("Herr Kaiser hat sich ab- und wieder angemeldet (%s)" % ("Farblaser da" if _angewendet() else "Farblaser fehlt"))
	talk_customer()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Herrn Kaiser anrufen: bitte ab- und wieder anmelden", kaiser_neu_anmelden])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var k := kunde()
	Game.hud.show_dialog(k["name"], last_line, opts, k["kuerzel"], k["rolle"])


func informieren_text() -> String:
	return "Hinweis: Farbdruck weiter nur über die Gruppe"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Gut, dann sage ich Bescheid, wenn noch jemand farbig drucken soll – und Sie nehmen ihn in die Gruppe."
	log_event("Frau Berg informiert (Farbdruck über die Gruppe Farbdruck)")
	talk_customer()


func _gruppe_ok() -> bool:
	return GRUPPE in _kaiser()["gruppen"]


func _filter_ok() -> bool:
	return domaene.gpos[GPO].get("filter", []) == [GRUPPE]


func _behoben() -> bool:
	return _angewendet()


func admin_ziel() -> String:
	if not befund:
		return "cmd: gpresult /s %s /user kanzlei\\t.kaiser /r – welche Richtlinien kommen an?" % PC
	if not _gruppe_ok():
		return "gpmc.msc: Sicherheitsfilterung von „%s“ ansehen; dsa.msc: t.kaiser in die Gruppe." % GPO
	if not _angewendet():
		return "Am Tresen: Herrn Kaiser anrufen – ab- und wieder anmelden."
	if not test_ok:
		return "gpresult erneut: Ist „%s“ jetzt angewendet?" % GPO
	return "Ticket [N], Hinweis an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	if not befund:
		return "gpresult zeigt auch, welche Richtlinien herausgefiltert wurden – und warum."
	if _gruppe_ok() and not _angewendet():
		return "Gruppenmitgliedschaften stehen im Anmeldetoken: Erst nach neuer Anmeldung wirkt die Gruppe – auch für Gruppenrichtlinien."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"gruppe":
			return _gruppe_ok()
		"alle":
			return fuer_alle
		"hand":
			return false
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
	var doc_core: bool = doc.get("fa", false) and doc.get("gruppe", false) and doc.get("test", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _gruppe_ok() and _filter_ok() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund and filter_gelesen and doc.get("befund", false) and asked.has("wer") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Farblaser kommt bei Herrn Kaiser per Richtlinie an"],
		[_gruppe_ok() and _filter_ok(), "Über die Gruppe Farbdruck gelöst, Sicherheitsfilterung unverändert"],
		[test_ok, "Funktionstest: gpresult nach neuer Anmeldung"],
		[doc_core, "Ticket: Anfrage, Gruppe und Test dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[befund and filter_gelesen and asked.has("wer"), "Sonderleistung: Ursache belegt (gpresult, Sicherheitsfilterung) und Berechtigung geklärt"],
		[informed, "Frau Berg informiert"],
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
	var s := "Fragen stellen: Farblaser nur für ausgewählte Mitarbeitende, Herr Kaiser kann sich neu anmelden. Nicht von Hand installieren. "
	s += "cmd: gpresult /s NB-KAISER-01 /user kanzlei\\t.kaiser /r – „Kanzlei – Farblaser“ steht unter den herausgefilterten GPOs: Verweigert (Sicherheit). "
	s += "gpmc.msc: Sicherheitsfilterung = Gruppe Farbdruck (nicht auf Authentifizierte Benutzer umstellen). dsa.msc: t.kaiser der Gruppe Farbdruck hinzufügen. "
	s += "Gruppen stehen im Anmeldetoken: Herr Kaiser meldet sich ab und wieder an, danach zeigt gpresult das GPO als angewendet. Ticket, Rückmeldung."
	return s
