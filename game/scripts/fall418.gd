class_name Fall418
extends FallAdmin
## Auftrag 4.18: „Neuer Nachname nach der Hochzeit“ – Routineauftrag der Kanzlei Berg: Sabine Lorenz heißt jetzt
## Sabine Hoffmann. Anmeldename und Anzeigename in der Domäne (dsa.msc: Eigenschaften > Umbenennen, Namensschema
## v.nachname) und Benutzername in Wolke 365 (s.hoffmann@) ändern; die alte Adresse bleibt als zusätzliche Adresse,
## damit Mandanten-Mails an s.lorenz@ weiter ankommen. Rechte und Gruppen bleiben, weil es dasselbe Konto ist.
## Fallen: neues Konto anlegen und altes löschen, alte Adresse entfernen. Fehlerkatalog: adm-namensaenderung.
## Keine Koordinaten.

const ALT_SAM := "s.lorenz"
const NEU_SAM := "s.hoffmann"
const ALT_UPN := "s.lorenz@kanzlei-berg.de"
const NEU_UPN := "s.hoffmann@kanzlei-berg.de"

const FRAGEN_418 := [
	{"id": "was", "frage": "Was genau soll geändert werden?",
		"antwort": "Ich habe geheiratet und heiße jetzt Hoffmann. Die Anmeldung, mein Name in den Mails und die Adresse sollen stimmen.",
		"notiz": "Neuer Nachname Hoffmann: Domäne (Anmeldename, Anzeigename) und Wolke 365 (Benutzername, Adresse)."},
	{"id": "schema", "frage": "Wie sollen Anmeldename und Adresse aussehen?",
		"antwort": "Wie bei allen: erster Buchstabe vom Vornamen, Punkt, Nachname. Also s.hoffmann.",
		"notiz": "Namensschema v.nachname: s.hoffmann (Domäne) und s.hoffmann@kanzlei-berg.de."},
	{"id": "alt", "frage": "Was ist mit Mails an Ihre alte Adresse?",
		"antwort": "Die steht noch auf Visitenkarten und in Schriftsätzen. Die Mails müssen weiter bei mir ankommen!",
		"notiz": "Alte Adresse s.lorenz@ als zusätzliche Adresse behalten, Testmail von extern."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Am einfachsten lege ich ein neues Konto an und lösche das alte, ja?",
		"antwort": "Und meine Mails, meine Ordner, meine Rechte auf die Akten? Das klingt nach viel Ärger.",
		"notiz": "Falle: Ein neues Konto verliert Postfach, Gruppen und Rechte. Umbenennen behält alles."},
]

const ZEILEN_418 := [
	{"id": "fa", "text": "Anfrage: Namensänderung Sabine Lorenz in Sabine Hoffmann"},
	{"id": "ad", "text": "Domäne: Konto umbenannt in Sabine Hoffmann, Anmeldename s.hoffmann (Gruppen und Rechte unverändert)"},
	{"id": "wolke", "text": "Wolke 365: Benutzername s.hoffmann@kanzlei-berg.de, Anzeigename Sabine Hoffmann"},
	{"id": "alias", "text": "Alte Adresse s.lorenz@kanzlei-berg.de bleibt als zusätzliche Adresse"},
	{"id": "neu", "text": "Neues Konto s.hoffmann angelegt, altes Konto gelöscht"},
	{"id": "test1", "text": "Test: Mail von extern an s.lorenz@ und s.hoffmann@ kommt bei ihr an"},
	{"id": "kunde", "text": "Frau Hoffmann informiert: Anmeldung ab sofort mit s.hoffmann, Kennwort bleibt"},
]

var w: KundenWolke = null
var test_alt := false
var test_neu := false
var ad_geloescht := false


func _init() -> void:
	last_line = "Hallo! Ich heiße seit Samstag Hoffmann. Können Sie das in allen Systemen ändern?"


func auftrag_id() -> String:
	return "4.18"


func titel() -> String:
	return "Auftrag 4.18: „Neuer Nachname nach der Hochzeit“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_418


func ticket_zeilen() -> Array:
	return ZEILEN_418


func ticket_nr() -> String:
	return "#20261222-418"


func kunde() -> Dictionary:
	return {"name": "Frau Hoffmann", "kuerzel": "SH", "rolle": "Kanzlei Berg · Sekretariat",
		"info": "Frau Hoffmann (bisher Lorenz) arbeitet im Sekretariat der Kanzlei Berg und hat geheiratet.", "farbe": Color(0.5, 0.35, 0.45)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	w = d.wolke
	return d


func ad_geaendert(art: String, sam: String, _detail: String) -> void:
	if art == "Gelöscht":
		if sam == ALT_SAM or sam == NEU_SAM:
			ad_geloescht = true


func wolke_geaendert(art: String, upn: String, detail: String) -> void:
	if art == "Benutzername geändert":
		test_alt = false
		test_neu = false
	elif art == "Testmail von extern":
		var ok: bool = detail == "zugestellt" and _wolke_ok()
		if upn == ALT_UPN and ok:
			test_alt = true
			log_event("Testmail an die alte Adresse s.lorenz@: bei Frau Hoffmann angekommen")
		elif upn == NEU_UPN and ok:
			test_neu = true


func _ad() -> Variant:
	return domaene.finde(NEU_SAM)


func _ad_ok() -> bool:
	var b = _ad()
	return b != null and b["nachname"] == "Hoffmann" and b["anzeige"] == "Sabine Hoffmann" and domaene.finde(ALT_SAM) == null and "Sekretariat" in b["gruppen"]


func _wolke_ok() -> bool:
	var b = w.finde(NEU_UPN)
	return b != null and b["anzeige"] == "Sabine Hoffmann" and b["postfach"] == "Benutzer"


func _alias_ok() -> bool:
	return w.alias_zu(ALT_UPN) == NEU_UPN


func _behoben() -> bool:
	return _ad_ok() and _wolke_ok()


func _ursache_bekannt() -> bool:
	return _behoben()


func informieren_text() -> String:
	return "Hinweis: Anmeldung mit s.hoffmann, Kennwort bleibt"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Also ab sofort s.hoffmann, gleiches Kennwort, und die alte Adresse funktioniert weiter. Wunderbar, danke!"
	log_event("Frau Hoffmann informiert (neuer Anmeldename, Kennwort bleibt)")
	talk_customer()


func admin_ziel() -> String:
	if not _ad_ok():
		return "dsa.msc: Sabine Lorenz > Eigenschaften > Umbenennen (Namensschema v.nachname)."
	if not _wolke_ok():
		return "Win+R admin.wolke365.de > Aktive Benutzer > „Benutzername ändern“."
	if not (test_alt and test_neu):
		return "Testmail von extern an die alte und die neue Adresse (Teams und Gruppen, unten)."
	return "Ticket [N], Hinweis an Frau Hoffmann, Rückmeldung."


func admin_tipp() -> String:
	if not _ad_ok():
		return "Umbenennen behält Gruppen, Rechte und Kennwort. Ein neues Konto wäre ein anderes Objekt ohne alles."
	if not _wolke_ok():
		return "Im Admin Center: Benutzer markieren, „Benutzername ändern“: Anzeigename und s.hoffmann."
	if not _alias_ok():
		return "Die alte Adresse steht noch auf Visitenkarten: als zusätzliche Adresse behalten."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"ad":
			return _ad_ok()
		"wolke":
			return _wolke_ok()
		"alias":
			return _alias_ok()
		"neu":
			return ad_geloescht
		"test1":
			return test_alt and test_neu
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("ad", false) and doc.get("wolke", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _alias_ok() and test_alt and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and test_neu and asked.has("alt") and doc.get("alias", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[_ad_ok(), "Domäne: umbenannt in s.hoffmann, Gruppen erhalten"],
		[_wolke_ok(), "Wolke 365: s.hoffmann@, Anzeigename Sabine Hoffmann"],
		[_alias_ok(), "Alte Adresse s.lorenz@ bleibt erreichbar"],
		[test_alt, "Testmail an die alte Adresse kommt an"],
		[doc_core, "Ticket: Anfrage, Domäne und Wolke 365 dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[test_neu and asked.has("alt") and doc.get("alias", false), "Sonderleistung: beide Adressen getestet, Alias dokumentiert"],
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
	var s := "Fragen: was ändern, Namensschema (s.hoffmann), was mit Mails an die alte Adresse passiert (müssen ankommen). Kein neues Konto. "
	s += "dsa.msc: Sabine Lorenz > Eigenschaften > Umbenennen: Nachname Hoffmann, Anmeldename s.hoffmann – Gruppen, Rechte und Kennwort bleiben. "
	s += "admin.wolke365.de > Aktive Benutzer > „Benutzername ändern“: Sabine Hoffmann, s.hoffmann, alte Adresse als zusätzliche Adresse behalten. "
	s += "Testmail von extern an s.lorenz@ und s.hoffmann@. Ticket, Kundin: Anmeldung mit s.hoffmann, Kennwort bleibt."
	return s
