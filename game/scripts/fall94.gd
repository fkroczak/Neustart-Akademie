class_name Fall94
extends FallNotebook
## Auftrag 9.4: „Display wackelt, links knackt es“ – Herr Kowalski (Außendienst) klappt sein Notebook im Zug
## ständig an einer Ecke auf. Am linken Scharnier sind zwei Schrauben locker, eine ist herausgefallen und liegt
## lose im Gehäuse. Methode: Deckel öffnen (wackelt, kippt nach hinten, Spalt links hinten), umdrehen, Abdeckung
## ab, lose Schraube finden, Schraubensicherung (mittelfest) aufs Gewinde, alle drei M2,5 × 4 festziehen,
## zusammenbauen, Scharniertest. Fallen: Sekundenkleber, zu lange Schraube M2,5 × 8 (Beule in der
## Handballenauflage). Koordinaten: Notebook am Werkbank-Stellplatz.

const FRAGEN_94 := [
	{"id": "was", "frage": "Was ist Ihnen aufgefallen?",
		"antwort": "Das Display wackelt beim Tippen und kippt nach hinten weg. Links hinten knackt es, und das Gehäuse geht da einen Spalt auf.",
		"notiz": "Wackeln, Kippen, Spalt links hinten: linkes Scharnier sitzt nicht mehr fest im Gehäuse."},
	{"id": "seit", "frage": "Seit wann, wie öffnen Sie das Notebook meistens?",
		"antwort": "Schleichend, seit ein paar Wochen. Im Zug klappe ich es dauernd auf und zu, meistens an der linken Ecke.",
		"notiz": "Einseitiges Aufklappen hebelt am linken Scharnier – die Schrauben lockern sich mit der Zeit."},
	{"id": "sturz", "frage": "Ist es heruntergefallen?",
		"antwort": "Nein, nie.",
		"notiz": "Kein Sturz: eher gelockerte Schrauben als ein gebrochenes Scharnier."},
	{"id": "topcase", "frage": "Falls ein Gewinde ausgerissen ist, wird eine neue Handballenauflage fällig (etwa 150 €). Soll ich dann vorher anrufen?",
		"antwort": "Ja, bitte vorher anrufen.",
		"notiz": "Größere Reparatur nur nach Rückruf."},
	# Fangfragen
	{"id": "kleber", "falle": true, "frage": "Ich klebe das Gehäuse an der Stelle einfach mit Sekundenkleber.",
		"antwort": "Hält das denn? Und kann man es dann noch öffnen?",
		"notiz": "Falle: Kleber verdeckt die Ursache (lockere Scharnierschrauben) und macht spätere Reparaturen unmöglich."},
]

const ZEILEN_94 := [
	{"id": "fa", "text": "Meldung: Display wackelt, kippt nach hinten, Spalt am linken Scharnier"},
	{"id": "befund", "text": "Befund: linkes Scharnier – zwei Schrauben locker, eine fehlt (lag lose im Gehäuse)"},
	{"id": "kleber", "text": "Gehäuse am Scharnier verklebt"},
	{"id": "inst", "text": "Scharnierschrauben festgezogen, fehlende Schraube M2,5 × 4 ersetzt"},
	{"id": "sicher", "text": "Schraubensicherung (mittelfest) auf die Scharnierschrauben"},
	{"id": "test1", "text": "Test: Deckel hält in jeder Stellung, kein Spalt, Gehäuse geschlossen"},
	{"id": "kunde", "text": "Kunde informiert: Deckel mittig öffnen, nicht an der Ecke"},
]

var wackeln_gesehen := false
var spalt := false
var befund := false
var test_ok := false


func _init() -> void:
	last_line = "Tag! Bei meinem Notebook wackelt das Display und links knackt es beim Aufklappen. Bevor es ganz abbricht …"
	ursache_antwort = "Nur Schrauben? Super. Ich klappe es ab jetzt in der Mitte auf, versprochen."


func auftrag_id() -> String:
	return "9.4"


func titel() -> String:
	return "Auftrag 9.4: „Display wackelt, links knackt es“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_94


func ticket_zeilen() -> Array:
	return ZEILEN_94


func ticket_nr() -> String:
	return "#20261224-94"


func kunde() -> Dictionary:
	return {"name": "Herr Kowalski", "kuerzel": "MK", "rolle": "Außendienst · Notebook",
		"info": "Marek Kowalski ist viel im Zug unterwegs und arbeitet dort am Notebook.", "farbe": Color(0.4, 0.3, 0.2)}


func notebook_einrichten(n: Notebook) -> void:
	n.scharnier = ["locker", "locker", "fehlt", "fest", "fest", "fest"]
	n.lose_schraube_innen = true
	n.os_benutzer = "kowalski"


func ersatzteile() -> Array:
	return [["Schraubensicherung mittelfest", "Schraubensicherung mittelfest (lösbar), 5 ml"],
		["Schraube M2,5 × 8", "Schraube M2,5 × 8 (aus dem Sortiment)"],
		["Scharnierschraube M2,5 × 4", "Scharnierschraube M2,5 × 4 (Ersatz aus dem Notebook-Set)"]]


func teil_nehmen(name_: String) -> void:
	super(name_)
	if name_ == "Scharnierschraube M2,5 × 4":
		nb.schrauben_25 += 1


func spalt_gesehen() -> void:
	if not spalt:
		spalt = true
		log_event("Sichtprüfung: Spalt am linken Scharnier, Deckel wackelt")


func boden_geoeffnet() -> void:
	if nb.scharnier_lose() and not befund:
		befund = true
		log_event("Befund: linkes Scharnier – zwei Schrauben locker, eine fehlt")


func deckel_geoeffnet() -> void:
	if not nb.scharnier_lose() and nb.boden == "zu" and nb.boden_richtig() and not test_ok:
		test_ok = true
		log_event("Scharniertest: Deckel hält in jeder Stellung, kein Spalt")


func _process(delta: float) -> void:
	super(delta)
	if not wackeln_gesehen and nb != null and nb.deckel_offen and nb.scharnier_lose():
		wackeln_gesehen = true


func _behoben() -> bool:
	return not nb.scharnier_lose()


func _gesichert() -> bool:
	return nb.scharnier_gesichert[0] and nb.scharnier_gesichert[1] and nb.scharnier_gesichert[2]


func _ursache_bekannt() -> bool:
	return befund


func inform() -> void:
	informed = true
	add_time(30)
	last_line = ursache_antwort
	log_event("Kunde informiert (Scharnierschrauben, mittig aufklappen)")
	talk_customer()


func nb_ziel() -> String:
	if not _behoben():
		if not wackeln_gesehen:
			return "Deckel öffnen [R] und das Notebook ansehen [F]."
		if nb.boden != "ab":
			return "Deckel zu, umdrehen [L], Feinarbeit: Bodenschrauben lösen, Abdeckung abhebeln."
		return "Linkes Scharnier: lose Schraube aufnehmen, Schraubensicherung auftragen, drei Schrauben festziehen."
	if not zusammengebaut():
		return "Abdeckung aufsetzen, Bodenschrauben in richtiger Länge eindrehen, umdrehen."
	if not test_ok:
		return "Scharniertest: Deckel öffnen [R]."
	return "Ticket [N], Kunden informieren, übergeben."


func nb_tipp() -> String:
	if not wackeln_gesehen:
		return "Klapp das Notebook auf und schau hin, wo es knackt. Ein Spalt am Scharnier zeigt, dass es innen nicht mehr fest sitzt."
	if nb.boden != "ab":
		return "Die Scharniere sind von unten verschraubt. Dafür muss die Bodenabdeckung ab – mit Magnetmatte, die Schrauben haben zwei Längen."
	if nb.lose_schraube_innen:
		return "Es klappert im Gehäuse: Die fehlende Scharnierschraube liegt lose drin. Aufnehmen, sie passt wieder (M2,5 × 4)."
	if not _gesichert():
		return "Damit sich die Schrauben nicht wieder lösen: lockere erst herausdrehen [Rechtsklick], Schraubensicherung (mittelfest) aufs Gewinde, wieder eindrehen. Keine längere Schraube nehmen!"
	return "Zusammenbauen und den Deckel testen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"inst":
			return _behoben()
		"sicher":
			return _gesichert()
		"test1":
			return test_ok
		"kunde":
			return informed
	return false


func _bronze_text() -> String:
	return "Linkes Scharnier wieder fest verschraubt"


func evaluate() -> Dictionary:
	return _bewerten(_behoben(), [
		[zusammengebaut(), "Wieder zusammengebaut: Abdeckung zu, alle Schrauben in richtiger Länge"],
		[test_ok, "Funktionstest: Deckel hält in jeder Stellung, kein Spalt"],
	], [
		[befund and doc.get("befund", false), "Befund dokumentiert (zwei locker, eine fehlte)"],
		[_gesichert() and doc.get("sicher", false), "Sonderleistung: Schraubensicherung auf alle drei Scharnierschrauben"],
		[informed, "Kunde informiert"],
	], ["fa", "inst", "test1"])


func _idealer_weg() -> String:
	var s := "Fragen: was knackt, wie wird geöffnet (an der linken Ecke), Sturz (nein), Rückruf bei ausgerissenem Gewinde. Kein Kleber. "
	s += "Deckel öffnen: wackelt, kippt nach hinten, Spalt links hinten. Zuklappen, umdrehen, Magnetmatte, zehn Bodenschrauben, Abdeckung mit dem Spudger. "
	s += "Lose Schraube aus dem Gehäuse aufnehmen. Linkes Scharnier: lockere Schrauben herausdrehen, Schraubensicherung (mittelfest) aufs Gewinde, alle drei M2,5 × 4 festziehen – keine 8-mm-Schraube. "
	s += "Abdeckung aufsetzen, Schrauben in richtiger Länge, umdrehen, Deckel öffnen: hält, kein Spalt. Ticket, Kunden informieren."
	return s
