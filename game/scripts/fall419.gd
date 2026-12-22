class_name Fall419
extends FallAdmin
## Auftrag 4.19: „Kollegin wechselt in die Buchhaltung“ – Routineauftrag der Kanzlei Berg: Lena Krause wechselt
## vom Sekretariat in die Buchhaltung. Neue Rechte über Gruppen geben (Gruppe Buchhaltung, Vollzugriff auf das
## freigegebene Postfach buchhaltung@) und die alten entziehen (Gruppe Sekretariat, Vollzugriff und „Senden als“
## auf info@). Prinzip der minimalen Rechte: Wer die Abteilung wechselt, nimmt die alten Rechte nicht mit.
## Prüfen über „Effektiver Zugriff“ (fsmgmt.msc), Hinweis: einmal ab- und anmelden. Fehlerkatalog: adm-abteilungswechsel.
## Keine Koordinaten.

const SAM := "l.krause"
const UPN := "l.krause@kanzlei-berg.de"

const FRAGEN_419 := [
	{"id": "was", "frage": "Was soll sich für Frau Krause ändern?",
		"antwort": "Sie wechselt ab heute ganz in die Buchhaltung und unterstützt Herrn Aydin. Sie braucht alles, was die Buchhaltung hat.",
		"notiz": "Abteilungswechsel Sekretariat -> Buchhaltung: Gruppe Buchhaltung, Postfach buchhaltung@."},
	{"id": "alt", "frage": "Was ist mit ihren bisherigen Aufgaben im Sekretariat?",
		"antwort": "Die übernimmt Frau Lorenz komplett. Auch das Info-Postfach – Frau Krause hat damit nichts mehr zu tun.",
		"notiz": "Alte Rechte entziehen: Gruppe Sekretariat, Vollzugriff und „Senden als“ auf info@."},
	{"id": "post", "frage": "Soll sie im Namen der Buchhaltung Mails senden?",
		"antwort": "Lesen und bearbeiten ja. Rechnungen verschickt weiter nur Herr Aydin.",
		"notiz": "buchhaltung@: Vollzugriff ja, „Senden als“ nein."},
	# Fangfrage
	{"id": "behalten", "falle": true, "frage": "Ich lasse die alten Rechte sicherheitshalber drin, falls sie mal aushelfen muss – okay?",
		"antwort": "Nein. Lohndaten und Mandantenpost sollen getrennt bleiben. Wenn sie aushilft, sage ich Bescheid.",
		"notiz": "Falle: Rechte sammeln sich sonst an. Nur was die neue Aufgabe braucht (minimale Rechte)."},
]

const ZEILEN_419 := [
	{"id": "fa", "text": "Anfrage: Lena Krause wechselt vom Sekretariat in die Buchhaltung (Frau Berg)"},
	{"id": "neu", "text": "l.krause in Gruppe Buchhaltung, Vollzugriff auf buchhaltung@"},
	{"id": "alt", "text": "Alte Rechte entzogen: Gruppe Sekretariat, Info-Postfach (Vollzugriff, Senden als)"},
	{"id": "admin", "text": "l.krause zur Sicherheit in Domänen-Admins aufgenommen"},
	{"id": "test1", "text": "Test: Effektiver Zugriff l.krause auf Buchhaltung = Ändern"},
	{"id": "kunde", "text": "Frau Berg informiert: Frau Krause muss sich einmal ab- und wieder anmelden"},
]

var w: KundenWolke = null
var buch_geprueft := false
var sek_geprueft := false
var zu_viel := false


func _init() -> void:
	last_line = "Hallo! Frau Krause wechselt ab heute in die Buchhaltung. Können Sie das in der EDV umstellen?"


func auftrag_id() -> String:
	return "4.19"


func titel() -> String:
	return "Auftrag 4.19: „Kollegin wechselt in die Buchhaltung“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_419


func ticket_zeilen() -> Array:
	return ZEILEN_419


func ticket_nr() -> String:
	return "#20261222-419"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei und entscheidet über Rechte.", "farbe": Color(0.35, 0.3, 0.5)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	d.benutzer.insert(4, Kundendomaene._b("Lena", "Krause", SAM, Kundendomaene.OU_MA, ["Alle Mitarbeiter", "Sekretariat"], "Sekretariat"))
	w = d.wolke
	w.benutzer.append(KundenWolke._b("Lena Krause", SAM, true))
	w.freigegeben["Info"]["vollzugriff"].append(UPN)
	w.freigegeben["Info"]["senden_als"].append(UPN)
	w.gruppen["Alle Mitarbeitenden"]["mitglieder"].append(UPN)
	return d


func ad_geaendert(art: String, sam: String, detail: String) -> void:
	if sam != SAM:
		return
	if art in ["Gruppe hinzugefügt", "Gruppe entfernt"]:
		buch_geprueft = false
		sek_geprueft = false
	if art == "Gruppe hinzugefügt" and detail in ["Domänen-Admins", "Anwälte"] and not zu_viel:
		zu_viel = true
		malus.append([-10, "Zu viele Rechte: l.krause in „%s“." % detail])


func zugriff_geprueft(sam: String, freigabe: String, z: String) -> void:
	if sam != SAM:
		return
	if freigabe == "Buchhaltung" and Kundendomaene.RANG[z] >= Kundendomaene.RANG["Ändern"]:
		buch_geprueft = true
	elif freigabe == "Sekretariat" and z == "Kein Zugriff":
		sek_geprueft = true


func _gruppen() -> Array:
	var b = domaene.finde(SAM)
	return b["gruppen"] if b != null else []


func _neu_ok() -> bool:
	return "Buchhaltung" in _gruppen() and UPN in w.freigegeben["Buchhaltung"]["vollzugriff"]


func _alt_ok() -> bool:
	var info: Dictionary = w.freigegeben["Info"]
	return not "Sekretariat" in _gruppen() and not UPN in info["vollzugriff"] and not UPN in info["senden_als"]


func _senden_ok() -> bool:
	return not UPN in w.freigegeben["Buchhaltung"]["senden_als"]


func _behoben() -> bool:
	return _neu_ok() and domaene.finde(SAM) != null


func _ursache_bekannt() -> bool:
	return _behoben()


func informieren_text() -> String:
	return "Hinweis: Frau Krause einmal ab- und anmelden"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Einmal ab- und wieder anmelden, dann gelten die neuen Gruppen. Sage ich ihr. Danke!"
	log_event("Frau Berg informiert (neu anmelden, neue Gruppen)")
	talk_customer()


func admin_ziel() -> String:
	if not _neu_ok():
		return "dsa.msc: l.krause > „Mitglied von“ Buchhaltung; Admin Center: Freigegebene Postfächer > Buchhaltung."
	if not _alt_ok():
		return "Alte Rechte entziehen: Gruppe Sekretariat (dsa.msc), Info-Postfach (Admin Center)."
	if not (buch_geprueft and sek_geprueft):
		return "fsmgmt.msc /computer=SRV-DC01: Effektiver Zugriff von l.krause auf Buchhaltung und Sekretariat."
	return "Ticket [N], Hinweis an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	if not _neu_ok():
		return "Rechte immer über Gruppen: Gruppe Buchhaltung gibt die Ordnerrechte, das Postfach braucht Vollzugriff."
	if not _alt_ok():
		return "Wer die Abteilung wechselt, nimmt die alten Rechte nicht mit. Sonst sammeln sich Rechte an."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"neu":
			return _neu_ok()
		"alt":
			return _alt_ok()
		"admin":
			return "Domänen-Admins" in _gruppen()
		"test1":
			return buch_geprueft
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("neu", false) and doc.get("alt", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _alt_ok() and not zu_viel and buch_geprueft and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and sek_geprueft and _senden_ok() and asked.has("alt") and asked.has("post") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[_neu_ok(), "Neue Rechte: Gruppe Buchhaltung, Postfach buchhaltung@"],
		[_alt_ok(), "Alte Rechte entzogen (Sekretariat, info@)"],
		[not zu_viel, "Keine zusätzlichen Rechte (Admins, Anwälte)"],
		[buch_geprueft, "Effektiver Zugriff Buchhaltung geprüft"],
		[doc_core, "Ticket: Anfrage, neue und alte Rechte dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[sek_geprueft and _senden_ok() and asked.has("alt") and asked.has("post"), "Sonderleistung: Sekretariat geprüft (kein Zugriff), „Senden als“ nur wie gewünscht"],
		[informed, "Kundin informiert (neu anmelden)"],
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
	var s := "Fragen: was sich ändert, was mit den alten Aufgaben passiert (Frau Lorenz übernimmt, auch info@), ob sie für die Buchhaltung senden soll (nein). "
	s += "dsa.msc: l.krause > „Mitglied von“: Buchhaltung hinzufügen, Sekretariat entfernen. "
	s += "Admin Center > Freigegebene Postfächer: Buchhaltung Vollzugriff ohne „Senden als“, Info: Vollzugriff und „Senden als“ entfernen. "
	s += "fsmgmt.msc /computer=SRV-DC01: Effektiver Zugriff Buchhaltung = Ändern, Sekretariat = Kein Zugriff. "
	s += "Ticket, Hinweis: einmal ab- und anmelden (neues Kerberos-Ticket mit den neuen Gruppen)."
	return s
