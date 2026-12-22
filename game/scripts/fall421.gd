class_name Fall421
extends FallAdmin
## Auftrag 4.21: „Neues PDF-Programm auf alle Rechner“ – Routineauftrag der Kanzlei Berg: Für die elektronische
## Signatur braucht die Kanzlei ab Januar „Signa Reader 5“, der alte „Belegleser 4“ hat eine Sicherheitslücke und soll
## überall herunter. Verteilung über die Geräteverwaltung (Seite „Apps“): Signa Reader 5 für beide Gerätegruppen
## „Erforderlich“, Belegleser 4 „Deinstallieren“ (Zuweisung entfernen allein deinstalliert nichts), Geräte
## synchronisieren, Installationsstatus prüfen. „Verfügbar“ installiert nicht automatisch.
## Falle: Programm per Fernwartung von Hand auf jedem PC installieren. Fehlerkatalog: adm-app-verteilung. Keine Koordinaten.

const NEU := "Signa Reader 5"
const ALT := "Belegleser 4"
const GRUPPEN := ["Notebooks", "Arbeitsplatz-PCs"]

const FRAGEN_421 := [
	{"id": "was", "frage": "Welches Programm wird gebraucht?",
		"antwort": "Signa Reader 5, für die elektronische Signatur. Unser Kanzleiverbund schreibt das ab Januar vor.",
		"notiz": "Signa Reader 5 auf alle Geräte (liegt schon in der Geräteverwaltung unter Apps)."},
	{"id": "wer", "frage": "Auf welche Geräte soll es?",
		"antwort": "Auf alle – Notebooks und die PCs am Empfang und in der Buchhaltung. Ohne dass jemand selbst klicken muss.",
		"notiz": "Beide Gerätegruppen, Absicht „Erforderlich“ (automatisch), nicht „Verfügbar“."},
	{"id": "alt", "frage": "Was passiert mit dem bisherigen PDF-Programm?",
		"antwort": "Der Belegleser 4? Der Verbund schreibt, der hat eine Sicherheitslücke. Der soll überall runter.",
		"notiz": "Belegleser 4: Absicht „Deinstallieren“ für beide Gruppen – Zuweisung nur entfernen reicht nicht."},
	# Fangfrage
	{"id": "hand", "falle": true, "frage": "Ich installiere das schnell per Fernwartung an jedem Rechner von Hand, okay?",
		"antwort": "Und beim nächsten neuen Notebook wieder? Ich dachte, dafür haben wir die Geräteverwaltung.",
		"notiz": "Falle: Verteilung zentral über die Geräteverwaltung – nachvollziehbar, neue Geräte bekommen die App automatisch."},
]

const ZEILEN_421 := [
	{"id": "fa", "text": "Anfrage: Signa Reader 5 auf alle Geräte, Belegleser 4 entfernen (Sicherheitslücke)"},
	{"id": "neu", "text": "Signa Reader 5: Zuweisung „Erforderlich“ für Notebooks und Arbeitsplatz-PCs"},
	{"id": "alt", "text": "Belegleser 4: Zuweisung „Deinstallieren“ für beide Gruppen"},
	{"id": "hand", "text": "Programm per Fernwartung auf jedem PC von Hand installiert"},
	{"id": "test1", "text": "Test: Installationsstatus – Signa Reader 5 auf allen 4 Geräten installiert, Belegleser 4 entfernt"},
	{"id": "kunde", "text": "Frau Berg informiert: neue Geräte bekommen das Programm automatisch"},
]

var k: KundenGeraete = null
var status_ok := false


func _init() -> void:
	last_line = "Hallo! Wir brauchen ab Januar ein neues PDF-Programm auf allen Rechnern. Geht das zentral?"


func auftrag_id() -> String:
	return "4.21"


func titel() -> String:
	return "Auftrag 4.21: „Neues PDF-Programm auf alle Rechner“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_421


func ticket_zeilen() -> Array:
	return ZEILEN_421


func ticket_nr() -> String:
	return "#20261222-421"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei Berg. Der Kanzleiverbund schreibt ein neues PDF-Programm vor.", "farbe": Color(0.3, 0.4, 0.55)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	k = d.geraete
	k.apps = [
		{"name": ALT, "herausgeber": "Papyra Software", "version": "4.2.1", "zuweisungen": {"Notebooks": "Erforderlich", "Arbeitsplatz-PCs": "Erforderlich"}},
		{"name": NEU, "herausgeber": "Signa Systems", "version": "5.0.3", "zuweisungen": {}},
	]
	for g in k.geraete:
		g["apps"] = [ALT]
	return d


func geraete_geaendert(art: String, _name: String, _detail: String) -> void:
	if art in ["App-Zuweisung", "Synchronisiert"]:
		status_ok = false


func app_status_gelesen(name: String) -> void:
	if name == NEU and _installiert():
		status_ok = true
		log_event("Installationsstatus: Signa Reader 5 auf allen Geräten installiert")


func _neu_ok() -> bool:
	var a := k.app(NEU)
	for gr in GRUPPEN:
		if a["zuweisungen"].get(gr, "") != "Erforderlich":
			return false
	return true


func _alt_ok() -> bool:
	var a := k.app(ALT)
	for gr in GRUPPEN:
		if a["zuweisungen"].get(gr, "") != "Deinstallieren":
			return false
	return true


func _installiert() -> bool:
	for g in k.geraete:
		if not NEU in g["apps"] or ALT in g["apps"]:
			return false
	return true


func _behoben() -> bool:
	return _neu_ok()


func _ursache_bekannt() -> bool:
	return _behoben()


func informieren_text() -> String:
	return "Hinweis: neue Geräte bekommen das Programm automatisch"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Wunderbar – und beim nächsten neuen Notebook ist es gleich mit drauf. Danke!"
	log_event("Frau Berg informiert (zentrale Verteilung)")
	talk_customer()


func admin_ziel() -> String:
	if not _neu_ok():
		return "Win+R geraete.wolke365.de > Apps > Signa Reader 5 > Zuweisungen: beide Gruppen „Erforderlich“."
	if not _alt_ok():
		return "Belegleser 4 > Zuweisungen: beide Gruppen „Deinstallieren“."
	if not _installiert():
		return "Geräte > jedes Gerät synchronisieren."
	if not status_ok:
		return "Apps > Signa Reader 5 > Installationsstatus."
	return "Ticket [N], Hinweis an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	if not _neu_ok():
		return "„Verfügbar“ heißt: Benutzer installiert selbst im Unternehmensportal. Automatisch installiert nur „Erforderlich“."
	if not _alt_ok():
		return "Eine Zuweisung entfernen deinstalliert nichts. Dafür gibt es die Absicht „Deinstallieren“."
	if not _installiert():
		return "Zuweisungen wirken erst, wenn das Gerät synchronisiert."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"neu":
			return _neu_ok()
		"alt":
			return _alt_ok()
		"hand":
			return false
		"test1":
			return status_ok and _installiert()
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
	var silver: bool = bronze and _alt_ok() and _installiert() and status_ok and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and asked.has("wer") and asked.has("alt") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[_neu_ok(), "Signa Reader 5 „Erforderlich“ für beide Gruppen"],
		[_alt_ok(), "Belegleser 4 „Deinstallieren“ für beide Gruppen"],
		[_installiert(), "Alle Geräte synchronisiert: neu drauf, alt runter"],
		[status_ok, "Installationsstatus geprüft"],
		[doc_core, "Ticket: Anfrage, neue und alte App dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[asked.has("wer") and asked.has("alt"), "Sonderleistung: Zielgeräte und Altprogramm erfragt"],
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
	var s := "Fragen: welches Programm (Signa Reader 5), für welche Geräte (alle, automatisch), was mit dem alten (Belegleser 4 runter). "
	s += "geraete.wolke365.de > Apps: Signa Reader 5 > Zuweisungen: Notebooks und Arbeitsplatz-PCs „Erforderlich“. "
	s += "Belegleser 4 > Zuweisungen: beide „Deinstallieren“ (Zuweisung entfernen deinstalliert nichts). "
	s += "Geräte synchronisieren, Installationsstatus prüfen. Ticket, Hinweis an Frau Berg: neue Geräte bekommen das Programm automatisch."
	return s
