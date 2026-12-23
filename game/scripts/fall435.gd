class_name Fall435
extends FallAdmin
## Auftrag 4.35: „Antworten aus dem Info-Postfach sieht keiner“ – Kanzlei Berg: Frau Lorenz und Frau Berg
## beantworten gemeinsam info@. Antworten, die Frau Lorenz als info@ sendet, landen nur in ihren eigenen
## „Gesendeten Elementen“ (Standard bei freigegebenen Postfächern), Frau Berg sieht sie nicht und antwortet doppelt.
## Frau Berg hat nur Vollzugriff ohne „Senden als“: Ihre Antworten kommen mit 550 5.7.60 zurück.
## Lösung im Admin Center: Freigegebene Postfächer > Info > „Gesendete Elemente“ (Kopie bei „Senden als“ und
## „Senden im Auftrag“), Frau Berg „Senden als“ geben, Testmail als info@ von beiden. Falle: Frau Berg Vollzugriff
## auf das persönliche Postfach von Frau Lorenz geben. Fehlerkatalog: adm-gesendete-elemente. Keine Koordinaten.

const POSTFACH := "Info"
const LORENZ := "s.lorenz@kanzlei-berg.de"
const BERG := "k.berg@kanzlei-berg.de"

const FRAGEN_435 := [
	{"id": "was", "frage": "Was genau fehlt Ihnen im Info-Postfach?",
		"antwort": "Wenn Frau Lorenz eine Anfrage aus info@ beantwortet, sehe ich das nicht. Dann antworte ich nochmal – das ist peinlich vor den Mandanten.",
		"notiz": "Antworten als info@ fehlen in den Gesendeten Elementen von info@ (nur beim Absender)."},
	{"id": "fehler", "frage": "Kommt bei Ihnen beim Antworten eine Meldung?",
		"antwort": "Ja, wenn ich selbst als info@ antworte, kommt die Mail zurück: irgendwas mit 5.7.60 und „permissions“.",
		"notiz": "Frau Berg: Unzustellbarkeitsbericht 550 5.7.60 – „Senden als“ fehlt."},
	{"id": "berg", "frage": "Soll Frau Berg selbst als info@ antworten dürfen?",
		"antwort": "Ja, natürlich. Ich vertrete Frau Lorenz, wenn sie nicht da ist.",
		"notiz": "Frau Berg bekommt „Senden als“ auf info@."},
	# Fangfrage
	{"id": "lorenz", "falle": true, "frage": "Soll ich Ihnen einfach Zugriff auf das Postfach von Frau Lorenz geben? Dann sehen Sie ihre Gesendeten.",
		"antwort": "Auf ihr persönliches Postfach? Nein, da steht auch Privates und Personalkram drin. Es geht nur um info@.",
		"notiz": "Falle: Zugriff auf persönliche Postfächer nur mit Zustimmung und echtem Grund."},
]

const ZEILEN_435 := [
	{"id": "fa", "text": "Anfrage: Antworten aus info@ fehlen in den Gesendeten von info@ (Frau Berg)"},
	{"id": "ursache", "text": "Ursache: Kopie gesendeter Elemente im freigegebenen Postfach ab Werk aus"},
	{"id": "kopie", "text": "info@: Kopie gesendeter Elemente im Postfach eingeschaltet"},
	{"id": "senden", "text": "Frau Berg „Senden als“ auf info@ gegeben (NDR 5.7.60 behoben)"},
	{"id": "lorenz", "text": "Frau Berg Vollzugriff auf das Postfach von Frau Lorenz gegeben"},
	{"id": "neu", "text": "info@ gelöscht und neu angelegt"},
	{"id": "test", "text": "Test: Testmail als info@ zugestellt, Kopie im Postfach info@"},
	{"id": "kunde", "text": "Frau Berg informiert: gilt für neue Mails, alte Antworten bleiben beim Absender"},
]

var w: KundenWolke = null
var einstellung_gesehen := false
var test_lorenz := false
var test_berg := false
var ndr_gesehen := false
var lorenz_zugriff := false


func _init() -> void:
	last_line = "Guten Tag! Wir arbeiten zu zweit im Info-Postfach und antworten ständig doppelt. Irgendwas stimmt da nicht."


func auftrag_id() -> String:
	return "4.35"


func titel() -> String:
	return "Auftrag 4.35: „Antworten aus dem Info-Postfach sieht keiner“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_435


func ticket_zeilen() -> Array:
	return ZEILEN_435


func ticket_nr() -> String:
	return "#20261223-435"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei und beantwortet mit Frau Lorenz das Info-Postfach.", "farbe": Color(0.35, 0.3, 0.5)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	w = d.wolke
	var p: Dictionary = w.freigegeben[POSTFACH]
	p["kopie_als"] = false
	p["kopie_auftrag"] = false
	p["senden_als"].erase(BERG)
	return d


func gesendet_angesehen(postfach: String) -> void:
	if postfach == POSTFACH and not einstellung_gesehen:
		einstellung_gesehen = true
		log_event("Einstellung „Gesendete Elemente“ von info@ angesehen: Kopie aus")


func wolke_geaendert(art: String, upn: String, detail: String) -> void:
	if art == "Postfachberechtigung":
		if upn == LORENZ and BERG in detail and detail.ends_with("ja") and not lorenz_zugriff:
			lorenz_zugriff = true
			malus.append([-10, "Frau Berg Vollzugriff auf das persönliche Postfach von Frau Lorenz gegeben."])
	if art == "Gesendete Elemente":
		test_lorenz = false
		test_berg = false


func testmail_als(postfach: String, upn: String, ergebnis: String) -> void:
	if postfach != POSTFACH:
		return
	if ergebnis.begins_with("Unzustellbar"):
		if upn == BERG:
			ndr_gesehen = true
		return
	if not _kopie_ok():
		return
	if upn == LORENZ:
		test_lorenz = true
	elif upn == BERG:
		test_berg = true


func _p() -> Dictionary:
	return w.freigegeben[POSTFACH]


func _kopie_ok() -> bool:
	return _p().get("kopie_als", false)


func _berg_ok() -> bool:
	return BERG in _p()["senden_als"]


func _behoben() -> bool:
	return _kopie_ok()


func _ursache_bekannt() -> bool:
	return einstellung_gesehen or _kopie_ok()


func informieren_text() -> String:
	return "Hinweis: gilt für neue Mails, alte Antworten bleiben beim Absender"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Also ab jetzt sehen wir beide alles in info@. Die alten Antworten suche ich bei Frau Lorenz – gut zu wissen."
	log_event("Frau Berg informiert (nur neue Mails, alte bleiben beim Absender)")
	talk_customer()


func admin_ziel() -> String:
	if not _kopie_ok():
		return "Admin Center (Win+R admin.wolke365.de) > Freigegebene Postfächer > Info > „Gesendete Elemente“."
	if not _berg_ok():
		return "Frau Berg bekommt den NDR 5.7.60: „Mitglieder verwalten“ > k.berg „Senden als“."
	if not test_lorenz:
		return "„Mitglieder verwalten“ > s.lorenz > „Testmail als Postfach“: Kopie muss in info@ liegen."
	return "Ticket [N], Hinweis an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	if not _kopie_ok():
		return "Mails, die als freigegebenes Postfach gesendet werden, landen ab Werk nur beim Absender. Das lässt sich je Postfach umstellen."
	if not _berg_ok():
		return "5.7.60 heißt: Der Absender darf nicht als diese Adresse senden. Vollzugriff reicht dafür nicht."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"ursache":
			return _ursache_bekannt()
		"kopie":
			return _kopie_ok()
		"senden":
			return _berg_ok()
		"lorenz":
			return lorenz_zugriff
		"neu":
			return false
		"test":
			return test_lorenz or test_berg
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("ursache", false) and doc.get("kopie", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _berg_ok() and test_lorenz and not lorenz_zugriff and doc_core and doc.get("test", false) and false_claims.is_empty()
	var gold: bool = silver and test_berg and _p().get("kopie_auftrag", false) and asked.has("fehler") and asked.has("berg") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[_kopie_ok(), "info@: Kopie gesendeter Elemente eingeschaltet"],
		[_berg_ok(), "Frau Berg darf als info@ senden"],
		[not lorenz_zugriff, "Kein Zugriff auf das persönliche Postfach von Frau Lorenz"],
		[test_lorenz, "Testmail als info@ (Frau Lorenz), Kopie in info@"],
		[doc_core, "Ticket: Anfrage, Ursache und Einstellung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[test_berg and _p().get("kopie_auftrag", false) and asked.has("fehler") and asked.has("berg"), "Sonderleistung: NDR erfragt, Testmail von Frau Berg, auch „im Auftrag“ kopiert"],
		[informed, "Kundin informiert (nur neue Mails)"],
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
	var s := "Fragen: was fehlt (Antworten von Frau Lorenz), ob eine Fehlermeldung kommt (5.7.60), ob Frau Berg als info@ senden soll (ja). "
	s += "Admin Center (Win+R admin.wolke365.de) > Freigegebene Postfächer > Info > „Gesendete Elemente“: beide Kopien einschalten. "
	s += "„Mitglieder verwalten“: k.berg „Senden als“ (Vollzugriff allein reicht nicht zum Senden). "
	s += "Testmail als Postfach von s.lorenz und k.berg: zugestellt, Kopie in info@. "
	s += "Ticket, Hinweis: gilt nur für neue Mails, ältere Antworten liegen weiter beim Absender. Kein Zugriff auf persönliche Postfächer."
	return s
