class_name Fall92
extends FallNotebook
## Auftrag 9.2: „Tastatur geht gar nicht mehr“ – Frau Yilmaz (Studentin): Ihr Neffe hat am Wochenende den
## Arbeitsspeicher aufgerüstet, seitdem reagiert keine Taste, das Touchpad schon. Ursache: Das Tastatur-
## Flachbandkabel ist dabei aus der ZIF-Buchse gerutscht und steckt schief nur zur Hälfte, die Verriegelung wurde
## darüber zugeklappt. Methode: eingebaute Tastatur testen (nichts, auch kein F2 im POST), Gegenprobe mit
## USB-Tastatur (geht), stromlos öffnen, mit der Lupe die ZIF-Buchse ansehen, Verriegelung auf, Band gerade
## einschieben, zu, RAM-Sitz prüfen, Test. Fallen: neue Tastatur verkaufen, Treiber, bei geschlossener
## Verriegelung ziehen (Band reißt). Koordinaten: Notebook am Werkbank-Stellplatz.

const FRAGEN_92 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Gar keine Taste. Nicht mal die Lampe für Großschreibung. Das Touchpad geht aber.",
		"notiz": "Komplette Tastatur ohne Funktion, Touchpad geht: Anschluss der Tastatur verdächtig, nicht einzelne Tasten."},
	{"id": "seit", "frage": "Seit wann, hat jemand etwas am Gerät gemacht?",
		"antwort": "Seit Sonntag. Mein Neffe hat mir mehr Arbeitsspeicher eingebaut, er hatte das Notebook unten offen.",
		"notiz": "Direkt nach einem Eingriff: prüfen, was dabei bewegt wurde – Stecker, Flachbandkabel."},
	{"id": "usb", "frage": "Haben Sie es mit einer USB-Tastatur probiert?",
		"antwort": "Ja, die geht. Aber ich will nicht immer eine extra Tastatur mitschleppen.",
		"notiz": "Externe Tastatur geht: Betriebssystem und USB in Ordnung, Fehler an der eingebauten Tastatur oder ihrem Anschluss."},
	# Fangfragen
	{"id": "neu", "falle": true, "frage": "Da muss eine neue Tastatur rein, die kostet 129 €.",
		"antwort": "So teuer? Ist die denn wirklich kaputt?",
		"notiz": "Falle: Erst prüfen. Nach einem Eingriff ist meist nur ein Stecker gelöst."},
	{"id": "treiber", "falle": true, "frage": "Ich installiere den Tastaturtreiber neu.",
		"antwort": "Kann man das machen, wenn keine Taste geht?",
		"notiz": "Falle: Ohne Kontakt kommt beim Treiber nichts an – und im UEFI-Setup, ganz ohne Treiber, reagiert die Tastatur auch nicht."},
]

const ZEILEN_92 := [
	{"id": "fa", "text": "Meldung: eingebaute Tastatur ohne Funktion seit RAM-Aufrüstung, Touchpad geht"},
	{"id": "test0", "text": "Diagnose: eingebaute Tastatur reagiert nicht, Gegenprobe USB-Tastatur funktioniert"},
	{"id": "befund", "text": "Befund: Tastatur-Flachband steckt schief und halb in der ZIF-Buchse"},
	{"id": "treiber", "text": "Tastaturtreiber neu installiert"},
	{"id": "neu", "text": "Tastatur getauscht"},
	{"id": "inst", "text": "Flachband gerade und vollständig eingesteckt, ZIF-Verriegelung geschlossen"},
	{"id": "ram", "text": "Arbeitsspeicher (vom Neffen eingebaut) auf festen Sitz geprüft"},
	{"id": "test1", "text": "Test: eingebaute Tastatur, alle Tasten kommen an"},
	{"id": "kunde", "text": "Kundin informiert (Flachband beim Aufrüsten gelöst)"},
]

var intern_tot := false
var extern_ok := false
var zif_befund := false
var test_ok := false


func _init() -> void:
	last_line = "Hallo! Meine Notebook-Tastatur geht seit dem Wochenende überhaupt nicht mehr. Die Uni-Hausarbeit muss aber bis Freitag fertig sein …"
	ursache_antwort = "Nur ein Stecker? Puh. Ich sag meinem Neffen, dass er auf die kleinen Kabel achten soll."


func auftrag_id() -> String:
	return "9.2"


func titel() -> String:
	return "Auftrag 9.2: „Tastatur geht gar nicht mehr“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_92


func ticket_zeilen() -> Array:
	return ZEILEN_92


func ticket_nr() -> String:
	return "#20261224-92"


func kunde() -> Dictionary:
	return {"name": "Frau Yilmaz", "kuerzel": "AY", "rolle": "Studentin · Notebook",
		"info": "Aylin Yilmaz studiert Bauingenieurwesen. Ihr Neffe hat ihr am Wochenende mehr Arbeitsspeicher eingebaut.", "farbe": Color(0.55, 0.3, 0.4)}


func notebook_einrichten(n: Notebook) -> void:
	n.kb_fpc = "halb"
	n.zif_zu = true
	n.os_benutzer = "yilmaz"


func ersatzteile() -> Array:
	return [["Ersatztastatur Pendel 14 (DE)", "Ersatztastatur Pendel 14, deutsches Layout (129 €)"]]


func tastatur_getestet(extern: bool, ok: bool) -> void:
	if extern and ok:
		extern_ok = true
	elif not extern and not ok and not nb.kb_neu and nb.kb_fpc != "voll":
		intern_tot = true
	elif not extern and ok and nb.tastatur_intern():
		test_ok = true


func zif_angesehen(zustand: String) -> void:
	if zustand == "halb" and not zif_befund:
		zif_befund = true
		log_event("Lupe: Tastatur-Flachband steckt schief und halb, Verriegelung darüber zu")


func _behoben() -> bool:
	return nb.tastatur_intern()


func _ursache_bekannt() -> bool:
	return zif_befund


func inform() -> void:
	informed = true
	add_time(30)
	last_line = ursache_antwort
	log_event("Kundin informiert (Flachband beim Aufrüsten gelöst)")
	talk_customer()


func nb_ziel() -> String:
	if not _behoben():
		if not intern_tot:
			return "Deckel öffnen [R], einschalten, auf der eingebauten Tastatur Testtext tippen [E]."
		if not extern_ok:
			return "Gegenprobe: USB-Tastatur der Werkbank an den USB-A-Port des Notebooks, dann [R] an der Tastatur tippen."
		if nb.boden != "ab":
			return "Herunterfahren, Netzteil ab, umdrehen [L], Abdeckung öffnen, Akkustecker trennen."
		if not zif_befund:
			return "Mit der Lupe die ZIF-Buchse der Tastatur ansehen."
		return "Verriegelung aufklappen, Flachband gerade einschieben (Pinzette), Verriegelung zu."
	if not zusammengebaut():
		return "Akkustecker auf, Abdeckung aufsetzen, Schrauben in richtiger Länge eindrehen."
	if not test_ok:
		return "Einschalten und die eingebaute Tastatur testen [E]."
	return "Ticket [N], Kundin informieren, übergeben."


func nb_tipp() -> String:
	if not intern_tot:
		return "Erst das Fehlerbild sicher feststellen: eingebaute Tastatur testen, dann mit der USB-Tastatur gegenprüfen."
	if not extern_ok:
		return "Geht eine USB-Tastatur? Dann sind Windows und USB in Ordnung – der Fehler sitzt an der eingebauten Tastatur oder ihrem Kabel."
	if nb.boden != "ab":
		return "Der Neffe hatte das Notebook unten offen. Dort steckt das Tastatur-Flachband in einer ZIF-Buchse. Stromlos öffnen und nachsehen."
	if not zif_befund:
		return "Lupe auf die ZIF-Buchse der Tastatur (vorn rechts auf dem Board)."
	if nb.zif_zu and nb.kb_fpc == "halb":
		return "Nie bei geschlossener Verriegelung am Flachband ziehen. Erst die Klappe mit dem Spudger hochklappen."
	return "Band gerade bis zur blauen Kante einschieben, Verriegelung zuklappen. Dann gleich den RAM-Sitz mit der Lupe prüfen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"test0":
			return intern_tot and extern_ok
		"befund":
			return zif_befund
		"neu":
			return nb.kb_neu
		"inst":
			return _behoben() and not nb.kb_neu
		"ram":
			return nb.ram_geprueft
		"test1":
			return test_ok
		"kunde":
			return informed
	return false


func _bronze_text() -> String:
	return "Eingebaute Tastatur funktioniert wieder"


func evaluate() -> Dictionary:
	return _bewerten(_behoben(), [
		[zusammengebaut(), "Wieder zusammengebaut: Abdeckung zu, Schrauben in richtiger Länge, Akku angeschlossen"],
		[not nb.unter_strom_gearbeitet, "Stromlos am Flachband gearbeitet (Netzteil ab, Akku getrennt)"],
		[test_ok, "Funktionstest: alle Tasten der eingebauten Tastatur kommen an"],
	], [
		[intern_tot and extern_ok and zif_befund and doc.get("befund", false), "Sonderleistung: Fehler eingegrenzt (eingebaut tot, USB geht, Lupe an der ZIF-Buchse)"],
		[nb.ram_geprueft, "Arbeit des Neffen mitgeprüft: RAM sitzt fest"],
		[informed, "Kundin informiert"],
	], ["fa", "inst", "test1"])


func _idealer_weg() -> String:
	var s := "Fragen: was geht nicht (gar keine Taste), was ist passiert (RAM-Aufrüstung, unten offen), USB-Tastatur probiert (geht). Keine neue Tastatur, kein Treiber. "
	s += "Einschalten, eingebaut tippen [E]: nichts. USB-Tastatur der Werkbank anstecken, [R]: geht. Herunterfahren, Netzteil ab, umdrehen, Magnetmatte, Schrauben, Abdeckung mit dem Spudger, Akkustecker trennen. "
	s += "Lupe auf die ZIF-Buchse: Band steckt schief und halb. Verriegelung aufklappen, Band mit der Pinzette gerade einschieben, zuklappen. RAM-Sitz prüfen. Akku an, zusammenbauen, testen, Ticket, Kundin informieren."
	return s
