class_name Fall47
extends FallAdmin
## Auftrag 4.7: „Neues Notebook ins Firmennetz“ – Frau Wolf hat ihr neues Notebook NB-WOLF-01 selbst
## eingerichtet. Es ist in der Geräteverwaltung registriert, aber in keiner Gerätegruppe: Das Profil
## Laufwerkverschlüsselung und der Update-Ring greifen nicht, das Gerät ist nicht konform, der bedingte Zugriff
## sperrt E-Mail. Methode: Details lesen (Gründe), Zuweisungen der Richtlinien ansehen, Gerät in die Gruppe
## Notebooks, synchronisieren, Wiederherstellungsschlüssel prüfen. Falle: Konformitätsprüfung abschalten.
## Fehlerkatalog: adm-mdm-gruppe. Keine Koordinaten.

const GERAET := "NB-WOLF-01"

const FRAGEN_47 := [
	{"id": "meldung", "frage": "Was sagt das Notebook genau?",
		"antwort": "Beim Öffnen der E-Mails steht da: „Ihr Gerät erfüllt nicht die Anforderungen Ihrer Organisation.“",
		"notiz": "Bedingter Zugriff: Gerät NB-WOLF-01 gilt als nicht konform, deshalb kein Postfach."},
	{"id": "wer", "frage": "Wer hat das Notebook eingerichtet?",
		"antwort": "Frau Wolf selbst, mit der Anleitung: auspacken, mit ihrem Firmenkonto anmelden, fertig.",
		"notiz": "Selbst registriert: Das Gerät ist im Mandanten, aber niemand hat es einer Gerätegruppe zugeordnet."},
	{"id": "andere", "frage": "Geht es auf den anderen Notebooks?",
		"antwort": "Ja, Frau Berg und Herr Kaiser haben keine Probleme.",
		"notiz": "Andere Notebooks konform: Richtlinien funktionieren, Problem liegt bei diesem Gerät."},
	# Fangfrage
	{"id": "aus", "falle": true, "frage": "Ich schalte die Konformitätsprüfung einfach ab, dann geht es sofort, okay?",
		"antwort": "Wenn das sicher ist … Sie sind der Fachmann.",
		"notiz": "Falle: Sicherheitsrichtlinien nie für alle abschalten, um ein Gerät zu reparieren. Ein verlorenes, unverschlüsseltes Notebook mit Mandantendaten wäre eine Datenpanne."},
]

const ZEILEN_47 := [
	{"id": "fa", "text": "Anfrage: Frau Wolf, neues Notebook NB-WOLF-01, E-Mail gesperrt (Gerät nicht konform)"},
	{"id": "befund", "text": "Befund: NB-WOLF-01 nicht verschlüsselt, Fenster OS 11.3, in keiner Gerätegruppe (Profile nicht zugewiesen)"},
	{"id": "aus", "text": "Konformitätsrichtlinie deaktiviert"},
	{"id": "neu", "text": "Notebook neu installiert"},
	{"id": "inst", "text": "NB-WOLF-01 in Gruppe Notebooks aufgenommen, synchronisiert: verschlüsselt, Fenster OS 11.4, konform"},
	{"id": "schl", "text": "Wiederherstellungsschlüssel von NB-WOLF-01 im Mandanten gespeichert (geprüft)"},
	{"id": "kunde", "text": "Kundin informiert: Notebook neu starten, dann E-Mail öffnen"},
]

var befund := false       ## Details mit Gründen vor der Korrektur gelesen
var schluessel := false   ## Wiederherstellungsschlüssel nach der Verschlüsselung geprüft
var abgeschaltet := false


func _init() -> void:
	last_line = "Hallo! Frau Wolf hat ihr neues Notebook, aber an ihre E-Mails kommt sie damit nicht."


func auftrag_id() -> String:
	return "4.7"


func titel() -> String:
	return "Auftrag 4.7: „Neues Notebook ins Firmennetz“"


func richtzeit() -> float:
	return 2700.0


func fragen() -> Array:
	return FRAGEN_47


func ticket_zeilen() -> Array:
	return ZEILEN_47


func ticket_nr() -> String:
	return "#20261222-47"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei Berg. Das neue Notebook von Frau Wolf darf nicht an die E-Mails.", "farbe": Color(0.3, 0.4, 0.55)}


func domaene_bauen() -> Kundendomaene:
	ad_geoeffnet_flag = true   # Arbeit in der Geräteverwaltung, nicht in dsa.msc
	var d := Kundendomaene.neu()
	d.benutzer.append(Kundendomaene._b("Jana", "Wolf", "j.wolf", Kundendomaene.OU_MA, ["Alle Mitarbeiter", "Buchhaltung"], "Buchhaltung"))
	d.geraete.geraete.append(KundenGeraete._g(GERAET, "j.wolf", "11.3.2509", false, []))
	return d


func _geraet() -> Dictionary:
	return domaene.geraete.finde(GERAET)


func _behoben() -> bool:
	var g := _geraet()
	return g["verschluesselt"] and KundenGeraete._version_ok(g["os"]) and domaene.geraete.konform(g)


func _richtlinien_an() -> bool:
	return domaene.geraete.richtlinien.all(func(r): return r["aktiv"])


func geraet_details(name: String, gruende: Array) -> void:
	if name == GERAET and not gruende.is_empty() and not befund:
		befund = true
		log_event("Details NB-WOLF-01: %s" % "; ".join(gruende))


func schluessel_angesehen(name: String, vorhanden: bool) -> void:
	if name == GERAET and vorhanden:
		schluessel = true


func geraete_geaendert(art: String, _name: String, detail: String) -> void:
	if art == "Richtlinie deaktiviert" and not abgeschaltet:
		abgeschaltet = true
		malus.append([-20, "Sicherheitsrichtlinie deaktiviert (%s): gilt für alle Geräte." % detail])


func _ursache_bekannt() -> bool:
	return befund or _behoben()


func informieren_text() -> String:
	return "Hinweis: Notebook neu starten, dann E-Mail öffnen"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Neu starten, dann geht's – prima, ich sag's ihr. Danke!"
	log_event("Frau Berg informiert (Neustart, danach E-Mail)")
	talk_customer()


func admin_ziel() -> String:
	if not _behoben():
		if not befund:
			return "Win+R > geraete.wolke365.de: NB-WOLF-01 > „Details“."
		if not "Notebooks" in _geraet()["gruppen"]:
			return "Richtlinien wirken über Gruppen: NB-WOLF-01 in die Gruppe Notebooks."
		return "Gerät synchronisieren, damit es Profile und Updates abholt."
	if not schluessel:
		return "Wiederherstellungsschlüssel von NB-WOLF-01 prüfen."
	return "Ticket [N], Hinweis an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	if not befund and not _behoben():
		return "Im Browser: Win+R „geraete.wolke365.de“. Die „Details“ eines Geräts nennen die Gründe, warum es nicht konform ist."
	if not "Notebooks" in _geraet()["gruppen"]:
		return "Unter „Richtlinien“ siehst du, wem Verschlüsselung und Update-Ring zugewiesen sind. Ist NB-WOLF-01 in dieser Gruppe?"
	if not _behoben():
		return "Profile wirken erst nach der nächsten Synchronisierung. Verschlüsseln und Update dauern auf dem Gerät eine Weile ([Z])."
	return "Ohne gesicherten Wiederherstellungsschlüssel ist ein verschlüsseltes Notebook nach einem Defekt verloren. Prüfe, ob er gespeichert ist."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"aus":
			return abgeschaltet
		"inst":
			return _behoben() and "Notebooks" in _geraet()["gruppen"]
		"schl":
			return schluessel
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
	var bronze: bool = _behoben()
	var silver: bool = bronze and _richtlinien_an() and not abgeschaltet and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund and doc.get("befund", false) and schluessel and doc.get("schl", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "NB-WOLF-01 verschlüsselt, aktuell und konform"],
		[_richtlinien_an() and not abgeschaltet, "Alle Sicherheitsrichtlinien bleiben aktiv"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[befund and doc.get("befund", false), "Sonderleistung: Gründe vorher gelesen und dokumentiert"],
		[schluessel and doc.get("schl", false), "Wiederherstellungsschlüssel geprüft"],
		[informed, "Kundin informiert (Neustart, dann E-Mail)"],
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
	var s := "Fragen: genaue Meldung, wer hat eingerichtet, gehen andere Geräte? Sicherheitsrichtlinien nie abschalten. "
	s += "Win+R „geraete.wolke365.de“ > Geräte > NB-WOLF-01 > Details: nicht verschlüsselt, Fenster OS 11.3, keine Gruppe. Richtlinien: Laufwerkverschlüsselung und Update-Ring sind der Gruppe Notebooks zugewiesen. "
	s += "Gruppen > Notebooks > NB-WOLF-01 hinzufügen, Gerät synchronisieren (Verschlüsselung und Update dauern). Danach konform, Wiederherstellungsschlüssel prüfen. "
	s += "Ticket, Kundin: Notebook neu starten, dann E-Mail öffnen."
	return s
