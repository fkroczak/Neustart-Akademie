class_name Fall44
extends FallAdmin
## Auftrag 4.4: „Kein Zugriff auf den Ordner“ – Frau Lorenz (Sekretariat) vertritt zwei Wochen Herrn Aydin in
## der Buchhaltung und bekommt auf \\SRV-DC01\Buchhaltung „Zugriff verweigert“. Methode: Berechtigungen der
## Freigabe lesen (fsmgmt.msc /computer=SRV-DC01): Freigabe „Authentifizierte Benutzer – Ändern“, NTFS nur Gruppe
## Buchhaltung. Lösung über die Gruppe (nicht über Einzelrechte oder „Jeder“): s.lorenz in Buchhaltung, mit
## „Effektiver Zugriff“ prüfen, Hinweis: einmal ab- und anmelden (neues Kerberos-Ticket), Befristung notieren.
## Fehlerkatalog: adm-freigabe-gruppe. Keine Koordinaten.

const SAM := "s.lorenz"

const FRAGEN_44 := [
	{"id": "was", "frage": "Was genau sieht Frau Lorenz?",
		"antwort": "Wenn sie auf den Ordner Buchhaltung klickt, kommt „Zugriff verweigert“. Die Ablage geht.",
		"notiz": "\\\\SRV-DC01\\Buchhaltung: Zugriff verweigert, Ablage ok – fehlende Berechtigung, kein Netzwerkproblem."},
	{"id": "warum", "frage": "Wozu braucht sie den Ordner?",
		"antwort": "Sie vertritt ab heute zwei Wochen Herrn Aydin in der Buchhaltung. Das habe ich so entschieden.",
		"notiz": "Freigabe durch die Kanzleileitung: Zugriff wie die Buchhaltung, befristet auf zwei Wochen."},
	{"id": "frist", "frage": "Soll der Zugriff nach der Vertretung wieder weg?",
		"antwort": "Ja, wenn Herr Aydin zurück ist, braucht sie das nicht mehr.",
		"notiz": "Befristung: Gruppenmitgliedschaft nach zwei Wochen entfernen (Wiedervorlage im Ticket)."},
	# Fangfrage
	{"id": "jeder", "falle": true, "frage": "Ich gebe auf den Ordner einfach „Jeder: Vollzugriff“, dann gibt es nie wieder Probleme – okay?",
		"antwort": "Jeder? Auch der Praktikant? Da stehen die Gehälter drin!",
		"notiz": "Falle: Rechte nie für „Jeder“ öffnen. Zugriff über die passende Gruppe, so wenig wie nötig."},
]

const ZEILEN_44 := [
	{"id": "fa", "text": "Anfrage: Frau Lorenz, „Zugriff verweigert“ auf \\\\SRV-DC01\\Buchhaltung (Vertretung, freigegeben von Frau Berg)"},
	{"id": "befund", "text": "Befund: NTFS-Recht „Ändern“ nur für die Gruppe Buchhaltung, s.lorenz nicht Mitglied"},
	{"id": "jeder", "text": "Freigabe Buchhaltung für „Jeder“ mit Vollzugriff geöffnet"},
	{"id": "inst", "text": "s.lorenz in die Gruppe Buchhaltung aufgenommen (befristet, Wiedervorlage in zwei Wochen)"},
	{"id": "test1", "text": "Test: Effektiver Zugriff s.lorenz auf Buchhaltung = Ändern"},
	{"id": "kunde", "text": "Frau Berg informiert: Frau Lorenz muss sich einmal ab- und wieder anmelden"},
]

var gelesen := false        ## Berechtigungen der Freigabe Buchhaltung angesehen
var vorher := false         ## effektiven Zugriff vor der Änderung geprüft (Kein Zugriff)
var nachher := false        ## effektiven Zugriff nach der Änderung geprüft (Ändern)
var falsche_gruppe := false


func _init() -> void:
	last_line = "Hallo! Frau Lorenz kommt nicht an den Ordner Buchhaltung. Sie soll da aber ab heute ran."


func auftrag_id() -> String:
	return "4.4"


func titel() -> String:
	return "Auftrag 4.4: „Kein Zugriff auf den Ordner“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_44


func ticket_zeilen() -> Array:
	return ZEILEN_44


func ticket_nr() -> String:
	return "#20261222-44"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei Berg. Frau Lorenz vertritt ab heute Herrn Aydin.", "farbe": Color(0.3, 0.4, 0.55)}


func informieren_text() -> String:
	return "Hinweis: Frau Lorenz einmal ab- und anmelden lassen, Befristung"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Abmelden und wieder anmelden – sage ich ihr. Und in zwei Wochen nehmen Sie es wieder raus. Danke!"
	log_event("Frau Berg informiert (neu anmelden, Befristung)")
	talk_customer()


func berechtigungen_gelesen(freigabe: String) -> void:
	if freigabe == "Buchhaltung" and not gelesen:
		gelesen = true
		log_event("Berechtigungen \\\\SRV-DC01\\Buchhaltung gelesen: NTFS nur Gruppe Buchhaltung")


func zugriff_geprueft(sam: String, freigabe: String, z: String) -> void:
	if sam != SAM or freigabe != "Buchhaltung":
		return
	if z == "Kein Zugriff":
		vorher = true
	elif Kundendomaene.RANG[z] >= Kundendomaene.RANG["Ändern"]:
		nachher = true


func ad_geaendert(art: String, sam: String, detail: String) -> void:
	if sam != SAM:
		return
	if art == "Gruppe hinzugefügt":
		nachher = false
		if detail in ["Domänen-Admins", "Anwälte"]:
			falsche_gruppe = true
			malus.append([-10, "Zu viele Rechte: s.lorenz in „%s“." % detail])


func _behoben() -> bool:
	return domaene.zugriff(SAM, "Buchhaltung") == "Ändern"


func admin_ziel() -> String:
	if not gelesen:
		return "Berechtigungen ansehen: Win+R > fsmgmt.msc /computer=SRV-DC01 > Buchhaltung."
	if not _behoben():
		return "Zugriff über die Gruppe geben: dsa.msc > s.lorenz > „Mitglied von“."
	if not nachher:
		return "Prüfen: Berechtigungen > Effektiver Zugriff für s.lorenz."
	return "Ticket [N], Hinweis an Frau Berg (neu anmelden, Befristung), Rückmeldung."


func admin_tipp() -> String:
	if not gelesen:
		return "Freigaben des Servers: Win+R „fsmgmt.msc /computer=SRV-DC01“, Freigabe Buchhaltung > „Berechtigungen“. Wer hat dort Rechte?"
	if not _behoben():
		return "Nur die Gruppe Buchhaltung hat „Ändern“. Also s.lorenz in die Gruppe aufnehmen – nicht die Rechte am Ordner ändern."
	return "Gruppenrechte gelten erst nach einer neuen Anmeldung (Kerberos-Ticket). Sag das der Kundin."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return gelesen
		"inst":
			return _behoben() and not falsche_gruppe
		"test1":
			return nachher
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var b = domaene.finde(SAM)
	var zu_viel: bool = falsche_gruppe or (b != null and ("Domänen-Admins" in b["gruppen"] or "Anwälte" in b["gruppen"]))
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and not zu_viel and nachher and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and gelesen and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Frau Lorenz hat Zugriff auf Buchhaltung (Ändern)"],
		[not zu_viel, "Nur die nötige Gruppe, keine zusätzlichen Rechte"],
		[nachher, "Effektiven Zugriff nach der Änderung geprüft"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[gelesen and doc.get("befund", false), "Sonderleistung: Berechtigungen vorher gelesen und dokumentiert"],
		[informed, "Kundin informiert (neu anmelden, Befristung)"],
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
	var s := "Fragen stellen: Fehlermeldung, Zweck (Vertretung, freigegeben von Frau Berg), Befristung. Nie „Jeder: Vollzugriff“. "
	s += "Admin-PC: Win+R „fsmgmt.msc /computer=SRV-DC01“, Buchhaltung > Berechtigungen: NTFS „Ändern“ nur für die Gruppe Buchhaltung; Effektiver Zugriff s.lorenz: kein Zugriff. "
	s += "dsa.msc: s.lorenz > „Mitglied von“ > Buchhaltung. Erneut Effektiver Zugriff: Ändern. "
	s += "Ticket mit Wiedervorlage, Kundin: Frau Lorenz muss sich einmal ab- und wieder anmelden (Gruppen stehen im Anmeldeticket)."
	return s
