class_name Fall615
extends FallAdmin
## Auftrag 6.15: „Einige Tasten gehen nicht mehr“ – Frau Jansen bringt die Tastatur vom Empfang der Praxis am Markt:
## Nach einem umgekippten Kaffee kommen E, R und T nicht mehr an. Methode: Tastatur ansehen (eingetrocknete
## Rückstände), am Werkstatt-PC auf Werkbank 2 Gegenprobe mit dem Tastaturtest – nur die Kundentastatur gesteckt,
## sonst tippt man auf der Werkstatt-Tastatur –, Freigabe für das Ersatzgerät (29 €) holen, abgezogen gegen die
## Ersatztastatur tauschen, erneut testen. Fallen: Tastaturtreiber neu installieren, Test mit der Werkstatt-Tastatur
## („in Ordnung“), Tausch ohne Freigabe. Fehlerbild: peri-tastatur. Koordinaten: KundenTastatur an Werkbank 2.

const FRAGEN_615 := [
	{"id": "was", "frage": "Welche Tasten gehen nicht?",
		"antwort": "E, R und T. Bei „Termin“ kommt nur noch „min“ an. Die anderen gehen, glaube ich.",
		"notiz": "E, R, T ohne Funktion, Rest geht. Benachbarte Tasten = örtlicher Schaden, kein Treiber."},
	{"id": "wann", "frage": "Seit wann, ist etwas passiert?",
		"antwort": "Seit gestern Nachmittag. Ehrlich gesagt ist mir der Kaffee umgekippt. Ich hab sie gleich abgewischt.",
		"notiz": "Flüssigkeit (Kaffee mit Zucker) seit gestern: eingetrocknet, Folienmatrix verklebt."},
	{"id": "ersatz", "frage": "Eine neue Tastatur gleichen Modells kostet 29 €. Soll ich tauschen?",
		"antwort": "Ja, bitte. Reinigen lohnt sich ja wohl nicht, oder?",
		"notiz": "Freigabe Ersatztastatur 29 €. Reinigen lohnt bei Büro-Tastatur mit Folienmatrix nicht."},
	# Fangfrage
	{"id": "treiber", "falle": true, "frage": "Ich installiere erst mal den Tastaturtreiber neu.",
		"antwort": "Wegen drei Tasten? Die anderen gehen doch …",
		"notiz": "Falle: Ein Treiberfehler legt nicht drei benachbarte Tasten lahm. Der Schaden ist mechanisch."},
]

const ZEILEN_615 := [
	{"id": "fa", "text": "Meldung: Tasten E, R, T ohne Funktion (Tastatur Empfang)"},
	{"id": "befund", "text": "Befund: Tastaturtest – E, R, T kommen nicht an; eingetrocknete Rückstände = Flüssigkeitsschaden"},
	{"id": "treiber", "text": "Tastaturtreiber neu installiert"},
	{"id": "inst", "text": "Tastatur gegen Ersatzgerät gleichen Modells getauscht (Freigabe 29 €)"},
	{"id": "test1", "text": "Test: Tastaturtest mit der neuen Tastatur, alle Buchstaben kommen an"},
	{"id": "kunde", "text": "Kundin informiert: Getränke nicht neben die Tastatur, Altgerät entsorgt"},
]

var tastatur: KundenTastatur
var angesehen := false
var test_defekt := false
var test_falsch := false
var test_neu := false
var freigabe := false


func _init() -> void:
	last_line = "Guten Tag! Bei unserer Empfangstastatur gehen ein paar Tasten nicht mehr. Ich hab sie gleich mitgebracht."


func auftrag_id() -> String:
	return "6.15"


func titel() -> String:
	return "Auftrag 6.15: „Einige Tasten gehen nicht mehr“"


func richtzeit() -> float:
	return 720.0


func fragen() -> Array:
	return FRAGEN_615


func ticket_zeilen() -> Array:
	return ZEILEN_615


func ticket_nr() -> String:
	return "#20261223-615"


func kunde() -> Dictionary:
	return {"name": "Frau Jansen", "kuerzel": "FJ", "rolle": "Praxis am Markt · Empfang",
		"info": "Anke Jansen arbeitet am Empfang einer Arztpraxis. Ihre Tastatur hat Kaffee abbekommen.", "farbe": Color(0.5, 0.35, 0.45)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


func domaene_bauen() -> Kundendomaene:
	return null


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	super(pc, c13)
	ad_geoeffnet_flag = true
	tastatur = KundenTastatur.new().baue(Game.benches[1])


func _exit_tree() -> void:
	super()
	if is_instance_valid(tastatur):
		tastatur.queue_free()


func ask_question(id: String) -> void:
	super(id)
	if id == "ersatz":
		freigabe = true


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke! Ich warte solange vorne."
	log_event("Auftrag angenommen, Ticket angelegt, Tastatur an Werkbank 2 gelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Die Tastatur liegt an Werkbank 2 neben dem Werkstatt-PC." % ticket_nr())


## Steckt am Werkstatt-PC nur die Kundentastatur (die Werkstatt-Tastatur abgezogen)?
func nur_kunde() -> bool:
	var pc = Game.pc
	if pc == null or not tastatur.steckt():
		return false
	var eigene: Cable = Game.benches[1].cables["kbd"]
	return eigene.plug_a == null or eigene.plug_a.port == null


func tastatur_angesehen() -> void:
	if not tastatur.getauscht:
		angesehen = true


func tastaturtest(fehlend: String, _text: String) -> void:
	if nur_kunde():
		if not tastatur.getauscht and "e" in fehlend and "r" in fehlend and "t" in fehlend:
			if not test_defekt:
				test_defekt = true
				log_event("Tastaturtest mit der Kundentastatur: E, R, T kommen nicht an")
		elif tastatur.getauscht and fehlend == "":
			test_neu = true
			log_event("Tastaturtest mit der neuen Tastatur: alle Buchstaben kommen an")
	elif fehlend == "" and not tastatur.getauscht and not test_falsch:
		test_falsch = true
		log_event("Tastaturtest „in Ordnung“ – getippt wurde auf der Werkstatt-Tastatur")


func tastatur_getauscht() -> void:
	test_neu = false
	if not freigabe:
		malus.append([-10, "Ersatztastatur ohne Freigabe der Kundin eingebaut (29 €)."])


func _behoben() -> bool:
	return tastatur.getauscht


func _ursache_bekannt() -> bool:
	return test_defekt or angesehen


func informieren_text() -> String:
	return "Frau Jansen informieren (Flüssigkeitsschaden, Ersatz 29 €)"


func inform() -> void:
	informed = true
	Game.add_time(40, "fragen")
	last_line = "Verstehe, der Kaffee kommt ab jetzt auf den anderen Tisch. Danke für die schnelle Hilfe!"
	log_event("Kundin informiert (Flüssigkeitsschaden, Ersatztastatur)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Frau Jansen am Tresen ansprechen: Welche Tasten gehen nicht?"
	if not tastatur.getauscht:
		if not test_defekt:
			return "Werkbank 2: Tastatur ansehen [F]. Werkstatt-PC: Win+R tastaturtest, dann nur die Kundentastatur anstecken und den Satz abtippen."
		if tastatur.steckt():
			return "Freigabe für den Ersatz holen, Kundentastatur abziehen."
		return "Karton vor der Werkbank [E]: Tastatur gegen das Ersatzgerät tauschen."
	if not test_neu:
		return "Neue Tastatur anstecken (Werkstatt-Tastatur ab) und den Tastaturtest wiederholen."
	return "Werkstatt-Tastatur wieder anstecken, Ticket [N], Kundin informieren, Rückmeldung."


func admin_tipp() -> String:
	if test_falsch and not test_defekt:
		return "Der Test war in Ordnung, weil die Werkstatt-Tastatur noch steckt – getippt wird auf ihr. Erst abziehen, dann nur die Kundentastatur anstecken."
	if not test_defekt and not tastatur.getauscht:
		return "Drei benachbarte Tasten, dazu Kaffee: Das riecht nach Flüssigkeitsschaden. Mit dem Tastaturtest belegen – nur die Kundentastatur gesteckt."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return test_defekt
		"inst":
			return tastatur.getauscht and freigabe
		"test1":
			return test_neu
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
	var bronze: bool = _behoben()
	var silver: bool = bronze and test_neu and freigabe and doc_core and false_claims.is_empty()
	var gold: bool = silver and test_defekt and angesehen and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Tastatur gegen Ersatzgerät getauscht"],
		[test_neu, "Funktionstest: Tastaturtest mit der neuen Tastatur bestanden"],
		[freigabe, "Freigabe der Kundin für das Ersatzteil eingeholt"],
		[doc_core and false_claims.is_empty(), "Ticket: Meldung, Tausch und Test dokumentiert, keine falschen Angaben"],
		[test_defekt and angesehen and doc.get("befund", false), "Sonderleistung: Schaden vor dem Tausch belegt (Sichtprüfung, Tastaturtest)"],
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
	var s := "Fragen: welche Tasten (E, R, T), was ist passiert (Kaffee), Freigabe für die Ersatztastatur (29 €). Keinen Treiber neu installieren. "
	s += "Tastatur ansehen [F]: eingetrocknete Rückstände über E, R, T. Am Werkstatt-PC Win+R tastaturtest öffnen, dann die Werkstatt-Tastatur abziehen und nur die Kundentastatur anstecken: E, R, T kommen nicht an. "
	s += "Kundentastatur abziehen, am Karton gegen das Ersatzgerät tauschen, anstecken, Test wiederholen: alle Buchstaben da. Werkstatt-Tastatur wieder anstecken, Ticket, Kundin informieren."
	return s
