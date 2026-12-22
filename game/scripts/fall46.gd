class_name Fall46
extends FallAdmin
## Auftrag 4.6: „Postfach für die neue Kollegin“ – Jana Wolf (Buchhaltung, Konto aus 4.1) braucht ein Postfach
## im Cloud-Dienst „Wolke 365“ und Zugriff auf buchhaltung@kanzlei-berg.de. Alle 5 Lizenzen sind belegt, eine noch
## beim ausgeschiedenen Peter Hahn. Methode: Lizenzübersicht lesen, Hahns Postfach erst in ein freigegebenes
## Postfach umwandeln (Daten bleiben, Frau Lorenz bekommt Zugriff), dann Lizenz frei machen und Frau Wolf
## zuweisen, Vollzugriff und „Senden als“ auf Buchhaltung. Falle: Konto von Herrn Hahn weiterbenutzen.
## Fehlerkatalog: adm-cloud-lizenz. Keine Koordinaten.

const SAM := "j.wolf"
const HAHN := "p.hahn"

const FRAGEN_46 := [
	{"id": "wer", "frage": "Was genau braucht Frau Wolf?",
		"antwort": "E-Mail natürlich. Und sie muss ins Postfach buchhaltung@ schauen und von dort aus antworten.",
		"notiz": "j.wolf: Lizenz und Postfach; buchhaltung@kanzlei-berg.de: Vollzugriff und „Senden als“."},
	{"id": "hahn", "frage": "Was soll mit den E-Mails von Herrn Hahn passieren?",
		"antwort": "Die müssen wir aufheben, da sind Mandantenvorgänge drin. Frau Lorenz soll ab und zu reinschauen.",
		"notiz": "Postfach p.hahn aufbewahren (in freigegebenes Postfach umwandeln), Vollzugriff für s.lorenz."},
	{"id": "kauf", "frage": "Sollen wir zusätzliche Lizenzen kaufen?",
		"antwort": "Nur wenn es nicht anders geht – jede Lizenz kostet jeden Monat.",
		"notiz": "Keine neue Lizenz kaufen, wenn eine frei werden kann."},
	# Fangfrage
	{"id": "konto", "falle": true, "frage": "Frau Wolf kann doch einfach das Konto von Herrn Hahn weiterbenutzen?",
		"antwort": "Dann schreibt sie ja als Herr Hahn … das ist doch nicht richtig, oder?",
		"notiz": "Falle: Konten nie weitergeben. Jede Person hat ihr eigenes Konto (Nachvollziehbarkeit, Datenschutz, Kennwort)."},
]

const ZEILEN_46 := [
	{"id": "fa", "text": "Anfrage: Postfach für Jana Wolf, Zugriff auf buchhaltung@kanzlei-berg.de"},
	{"id": "befund", "text": "Befund: alle 5 Lizenzen belegt, eine davon noch bei Peter Hahn (ausgeschieden 06/2026)"},
	{"id": "kauf", "text": "Zusätzliche Lizenz Wolke 365 Business Standard gekauft"},
	{"id": "hahn", "text": "Postfach Peter Hahn in freigegebenes Postfach umgewandelt (Vollzugriff s.lorenz), Lizenz entfernt"},
	{"id": "inst", "text": "Lizenz an j.wolf zugewiesen, Vollzugriff und Senden als auf buchhaltung@kanzlei-berg.de"},
	{"id": "kunde", "text": "Kundin informiert: freigegebene Postfächer erscheinen in Outlook nach bis zu 60 Minuten automatisch"},
]

var lizenz_vor := false   ## Lizenzübersicht vor der ersten Änderung angesehen
var geaendert := false


func _init() -> void:
	last_line = "Hallo! Frau Wolf ist jetzt im Netz, aber sie hat noch keine E-Mail. Können Sie das einrichten?"


func auftrag_id() -> String:
	return "4.6"


func titel() -> String:
	return "Auftrag 4.6: „Postfach für die neue Kollegin“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_46


func ticket_zeilen() -> Array:
	return ZEILEN_46


func ticket_nr() -> String:
	return "#20261222-46"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei Berg. Die neue Buchhalterin braucht ein Postfach.", "farbe": Color(0.3, 0.4, 0.55)}


func domaene_bauen() -> Kundendomaene:
	ad_geoeffnet_flag = true   # Arbeit im Admin Center, nicht in dsa.msc
	var d := Kundendomaene.neu()
	d.benutzer.append(Kundendomaene._b("Jana", "Wolf", SAM, Kundendomaene.OU_MA, ["Alle Mitarbeiter", "Buchhaltung"], "Buchhaltung"))
	var hahn := KundenWolke._b("Peter Hahn", HAHN, true)
	hahn["aktiv"] = false   # Konto deaktiviert (synchronisiert), Postfach und Lizenz noch da
	d.wolke.benutzer.append(hahn)
	d.wolke.benutzer.append(KundenWolke._b("Jana Wolf", SAM, false))
	return d


func wolke_geoeffnet() -> void:
	log_event("Wolke 365 Admin Center geöffnet")


func lizenzen_angesehen() -> void:
	if not geaendert and not lizenz_vor:
		lizenz_vor = true
		log_event("Lizenzübersicht: 5 von 5 zugewiesen (u. a. p.hahn)")


func wolke_geaendert(_art: String, _upn: String, _detail: String) -> void:
	geaendert = true


func _ursache_bekannt() -> bool:
	return lizenz_vor or _behoben()


func _wolf() -> Dictionary:
	return domaene.wolke.finde(SAM)


func _hahn() -> Dictionary:
	return domaene.wolke.finde(HAHN)


func _upn(sam: String) -> String:
	return "%s@%s" % [sam, KundenWolke.MANDANT]


func _behoben() -> bool:
	return _wolf()["lizenz"] and _upn(SAM) in domaene.wolke.freigegeben["Buchhaltung"]["vollzugriff"]


func _senden() -> bool:
	return _upn(SAM) in domaene.wolke.freigegeben["Buchhaltung"]["senden_als"]


func _hahn_ok() -> bool:
	return _hahn()["postfach"] == "Freigegeben" and not _hahn()["lizenz"]


func _lorenz_hahn() -> bool:
	var p = domaene.wolke.freigegeben.get("Peter Hahn")
	return p != null and _upn("s.lorenz") in p["vollzugriff"]


func _datenverlust() -> bool:
	return domaene.wolke.benutzer.any(func(b): return b["loeschung"])


func informieren_text() -> String:
	return "Hinweis: Postfächer erscheinen in Outlook nach bis zu 60 Minuten"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Bis zu einer Stunde, alles klar. Und Herrn Hahns Mails bleiben – prima!"
	log_event("Frau Berg informiert (automatische Zuordnung in Outlook bis 60 min)")
	talk_customer()


func admin_ziel() -> String:
	if not _behoben():
		if not lizenz_vor:
			return "Win+R > admin.wolke365.de: Lizenzen ansehen."
		if not _hahn_ok():
			return "Postfach Peter Hahn umwandeln, dann seine Lizenz entfernen."
		return "Frau Wolf lizenzieren, Zugriff auf Buchhaltung geben."
	if not _senden() or not _lorenz_hahn():
		return "Freigegebene Postfächer: Senden als für j.wolf, Zugriff für s.lorenz auf Peter Hahn."
	return "Ticket [N], Hinweis an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	if not lizenz_vor and not _behoben():
		return "Im Browser des Admin-PCs: Win+R „admin.wolke365.de“. Unter „Lizenzen“ siehst du, wer welche Lizenz belegt."
	if not _hahn_ok():
		return "Erst umwandeln, dann Lizenz entfernen: Ein freigegebenes Postfach braucht keine Lizenz, ein Benutzerpostfach ohne Lizenz wird nach 30 Tagen gelöscht."
	if not _behoben():
		return "Jetzt ist eine Lizenz frei: Frau Wolf > „Lizenzen verwalten“. Danach unter „Freigegebene Postfächer“ Buchhaltung > Mitglieder."
	return "Zum Antworten aus buchhaltung@ braucht Frau Wolf „Senden als“. Frau Lorenz soll ins Postfach von Herrn Hahn schauen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return lizenz_vor
		"hahn":
			return _hahn_ok() and _lorenz_hahn()
		"inst":
			return _behoben() and _senden()
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	if _datenverlust():
		malus.append([-15, "Lizenz entzogen, ohne das Postfach umzuwandeln: Es wird in 30 Tagen gelöscht."])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _senden() and not _datenverlust() and _hahn_ok() and doc_core and false_claims.is_empty()
	var gold: bool = silver and lizenz_vor and doc.get("befund", false) and _lorenz_hahn() and doc.get("hahn", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Frau Wolf hat Lizenz, Postfach und Zugriff auf buchhaltung@"],
		[_senden(), "„Senden als“ für buchhaltung@"],
		[not _datenverlust() and _hahn_ok(), "Postfach Hahn erhalten (umgewandelt), Lizenz frei gemacht"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[lizenz_vor and doc.get("befund", false), "Sonderleistung: Lizenzlage vorher geprüft und dokumentiert"],
		[_lorenz_hahn(), "Frau Lorenz hat Zugriff auf das Postfach von Herrn Hahn"],
		[informed, "Kundin informiert (Outlook bis zu 60 Minuten)"],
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
	var s := "Fragen: was braucht Frau Wolf, was passiert mit Herrn Hahns Mails, Lizenzen kaufen? Konten nie weitergeben. "
	s += "Win+R „admin.wolke365.de“ > Lizenzen: 5 von 5 belegt, eine bei p.hahn. Aktive Benutzer > Peter Hahn > „In freigegebenes Postfach umwandeln“, danach „Lizenzen verwalten“: Lizenz entfernen. "
	s += "Jana Wolf > Lizenz zuweisen. Freigegebene Postfächer: Buchhaltung > j.wolf mit Vollzugriff und „Senden als“; Peter Hahn > s.lorenz mit Vollzugriff. "
	s += "Ticket, Kundin: Die Postfächer erscheinen in Outlook nach bis zu 60 Minuten von selbst."
	return s
