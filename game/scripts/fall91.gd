class_name Fall91
extends FallNotebook
## Auftrag 9.1: „Akku hält nicht mehr, Touchpad klemmt“ – Herr Petersen (Hausverwaltung) bringt sein vier Jahre
## altes Notebook: Der Akku hat sich aufgebläht (Dauerladung im Büro, Wärme). Methode: Sichtprüfung (Notebook
## kippelt, Touchpad steht vorn hoch, Lade-LED blinkt orange), UEFI-Setup [F2] mit Akku-Informationen (9,7 von
## 54 Wh, ERSETZEN), Freigabe für den Originalakku (89 €), stromlos machen (Netzteil ab, Akkustecker trennen), Akku
## ohne Hebeln herausnehmen, Ersatzakku einsetzen, Bodenschrauben mit richtiger Länge (M2 × 3 über dem Akku),
## Altakku mit abgeklebten Polen in den Lithium-Sammelbehälter, Test im UEFI. Fallen: Abdeckung zudrücken,
## Akku „kalibrieren“, mit Metall hebeln, lange Schraube über dem Akku. Koordinaten: Notebook am Werkbank-Stellplatz.

const FRAGEN_91 := [
	{"id": "was", "frage": "Was genau ist Ihnen aufgefallen?",
		"antwort": "Der Akku hält keine halbe Stunde mehr. Und seit ein paar Tagen klickt das Touchpad ganz schwer, das Notebook kippelt auf dem Schreibtisch.",
		"notiz": "Kurze Laufzeit, Touchpad hebt sich, Gerät kippelt: Verdacht auf geblähten Akku – nicht mehr laden."},
	{"id": "alter", "frage": "Wie alt ist das Gerät, hängt es meist am Netzteil?",
		"antwort": "Gut vier Jahre. Im Büro hängt es eigentlich immer am Strom, auch über Nacht. Und es steht direkt neben der Heizung.",
		"notiz": "Dauerladung auf 100 % und Wärme lassen Li-Ion-Zellen schnell altern und Gas bilden."},
	{"id": "ersatz", "frage": "Ein Ersatzakku (Originalteil, 54 Wh) kostet 89 €. Darf ich tauschen?",
		"antwort": "Ja, bitte. Hauptsache, es ist nicht gefährlich.",
		"notiz": "Freigabe Ersatzakku 89 € erteilt."},
	{"id": "daten", "frage": "Sind Ihre Daten gesichert?",
		"antwort": "Die liegen alle auf dem Server im Büro.",
		"notiz": "Daten auf dem Server – der Akkutausch berührt die SSD ohnehin nicht."},
	# Fangfragen
	{"id": "druecken", "falle": true, "frage": "Ich drücke die Abdeckung einfach wieder zu und schraube sie fest.",
		"antwort": "Geht das denn so einfach? Da ist doch was drunter …",
		"notiz": "Falle: Druck auf einen geblähten Akku kann eine Zelle beschädigen – Kurzschluss, Brand."},
	{"id": "kalibrieren", "falle": true, "frage": "Laden Sie ihn einmal ganz leer und wieder voll, dann ist er kalibriert.",
		"antwort": "Das hab ich letzte Woche schon versucht …",
		"notiz": "Falle: Ein geblähter Akku darf nicht mehr geladen werden. Kalibrieren ändert nichts an verlorener Kapazität."},
]

const ZEILEN_91 := [
	{"id": "fa", "text": "Meldung: kurze Akkulaufzeit, Touchpad klemmt, Gerät kippelt"},
	{"id": "befund", "text": "Befund: Akku gebläht (Sichtprüfung), UEFI: 18 % Restkapazität, Zustand Ersetzen"},
	{"id": "kalib", "text": "Akku kalibriert (vollständig entladen und geladen)"},
	{"id": "sicher", "text": "Vor dem Arbeiten stromlos gemacht: Netzteil ab, Akkustecker getrennt"},
	{"id": "inst", "text": "Akku gegen Originalersatz getauscht (Freigabe 89 €), Schrauben mit richtiger Länge"},
	{"id": "entsorg", "text": "Altakku mit abgeklebten Polen im Lithium-Sammelbehälter"},
	{"id": "test1", "text": "Test: UEFI erkennt neuen Akku (Zustand Gut), Lade-LED weiß, Start mit Bild"},
	{"id": "kunde", "text": "Kunde informiert: Ursache Dauerladung und Wärme, Akku nicht dauerhaft auf 100 %"},
]

var gesehen := false
var info_alt := false
var info_neu := false
var start_neu := false


func _init() -> void:
	last_line = "Guten Tag! Mein Notebook hält mit dem Akku kaum noch durch, und irgendwas stimmt mit dem Touchpad nicht."
	ursache_antwort = "Aufgebläht? Gut, dass ich es gebracht habe. Ich häng es ab jetzt nicht mehr Tag und Nacht an die Steckdose."


func auftrag_id() -> String:
	return "9.1"


func titel() -> String:
	return "Auftrag 9.1: „Akku hält nicht mehr, Touchpad klemmt“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_91


func ticket_zeilen() -> Array:
	return ZEILEN_91


func ticket_nr() -> String:
	return "#20261224-91"


func kunde() -> Dictionary:
	return {"name": "Herr Petersen", "kuerzel": "HP", "rolle": "Hausverwaltung Petersen · Notebook",
		"info": "Jens Petersen führt eine kleine Hausverwaltung. Sein Notebook steht im Büro meist am Netzteil.", "farbe": Color(0.3, 0.4, 0.35)}


func notebook_einrichten(n: Notebook) -> void:
	n.akku_zustand = "geblaeht"
	n.akku_wh = 9.7
	n.akku_zyklen = 1043
	n.ladung = 0.42
	n.os_benutzer = "petersen"


func ersatzteile() -> Array:
	return [["Ersatzakku 54 Wh", "Ersatzakku Kronwerk PN54, 54 Wh (Originalteil, 89 €)"]]


func _verbaut(name_: String) -> bool:
	return name_ == "Ersatzakku 54 Wh" and nb.akku_neu


func ask_question(id: String) -> void:
	super(id)
	if id == "ersatz":
		freigabe = true


func blaehung_gesehen() -> void:
	if not gesehen:
		gesehen = true
		log_event("Sichtprüfung: Notebook kippelt, Touchpad steht hoch – Akku gebläht")


func akku_info_gelesen(zust: String) -> void:
	if zust == "ERSETZEN" and not nb.akku_neu and not info_alt:
		info_alt = true
		log_event("UEFI: Akku 9,7 von 54 Wh (18 %), Zustand ERSETZEN")
	elif zust == "Gut" and nb.akku_neu and not info_neu:
		info_neu = true
		log_event("UEFI: neuer Akku erkannt, Zustand Gut")


func akku_getauscht() -> void:
	if not freigabe:
		malus.append([-10, "Ersatzakku ohne Freigabe des Kunden eingebaut (89 €)."])


func on_post_start() -> void:
	super()
	if nb.akku_neu and zusammengebaut() and nb.akku_zustand == "gut":
		start_neu = true


func _behoben() -> bool:
	return nb.akku_neu and nb.akku_ort == "drin" and nb.akku_steckt and nb.akku_zustand == "gut"


func _ursache_bekannt() -> bool:
	return gesehen or info_alt


func inform() -> void:
	informed = true
	add_time(40)
	last_line = ursache_antwort
	log_event("Kunde informiert (geblähter Akku, Dauerladung und Wärme)")
	talk_customer()


func nb_ziel() -> String:
	if not _behoben():
		if not info_alt:
			return "Notebook ansehen [F], Netzteil anstecken, einschalten und im POST [F2] die Akku-Informationen lesen."
		if nb.unter_strom():
			return "Stromlos machen: herunterfahren, Netzteil ab. Dann umdrehen [L], Bodenschrauben lösen, Abdeckung abhebeln, Akkustecker trennen."
		if nb.akku_ort == "drin":
			return "Feinarbeit Unterseite: Akkustecker ab, vier Akkuschrauben, Akku mit der Hand herausheben."
		return "Ersatzakku aus dem Karton vor Werkbank 2, einsetzen, verschrauben, Stecker auf."
	if not zusammengebaut():
		return "Zusammenbauen: Abdeckung aufsetzen, zehn Schrauben in der richtigen Länge (M2 × 3 über dem Akku)."
	if not entsorgt:
		return "Altakku in den Lithium-Sammelbehälter vor Werkbank 2 (Pole abkleben)."
	if not info_neu:
		return "Netzteil an, einschalten, [F2]: Akku-Informationen prüfen."
	return "Ticket [N], Kunden informieren, Notebook am Tresen übergeben."


func nb_tipp() -> String:
	if not info_alt:
		return "Ein Akku, der kaum durchhält, und ein hochstehendes Touchpad: Schau dir das Notebook genau an [F]. Die Firmware zeigt im UEFI-Setup ([F2] im POST, Tastatur [E]) die Restkapazität."
	if nb.unter_strom() and nb.akku_ort == "drin":
		return "Vor dem Öffnen: Netzteil abziehen. Unter der Abdeckung als Erstes den Akkustecker trennen – erst dann ist das Board stromlos."
	if nb.akku_ort == "drin" and nb.boden == "ab":
		return "Den geblähten Akku nie hebeln: Stecker ab, vier Schrauben raus, dann gerade mit der Hand herausheben."
	if not nb.boden_richtig() and nb.boden == "zu":
		return "Über dem Akku gehören die kurzen Schrauben (M2 × 3) hin – eine lange drückt in die Zellen. Die Magnetmatte aus der Werkzeugschublade hält die Reihenfolge."
	return "Altakku entsorgen, im UEFI den neuen Akku prüfen, dokumentieren, Kunden informieren."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return gesehen and info_alt
		"sicher":
			return not nb.unter_strom_gearbeitet and nb.akku_neu
		"inst":
			return _behoben() and freigabe and nb.boden_richtig()
		"entsorg":
			return entsorgt
		"test1":
			return info_neu
		"kunde":
			return informed
	return false


func _bronze_text() -> String:
	return "Geblähter Akku gegen den Ersatzakku getauscht und angeschlossen"


func evaluate() -> Dictionary:
	return _bewerten(_behoben(), [
		[zusammengebaut(), "Wieder zusammengebaut: Abdeckung zu, alle Schrauben in richtiger Länge"],
		[not nb.unter_strom_gearbeitet, "Stromlos gearbeitet (Netzteil ab, Akkustecker vor allem anderen getrennt)"],
		[freigabe, "Freigabe des Kunden für den Ersatzakku eingeholt"],
		[entsorgt, "Altakku fachgerecht entsorgt (Pole abgeklebt, Lithium-Sammelbehälter)"],
		[info_neu, "Funktionstest: UEFI meldet den neuen Akku mit Zustand Gut"],
	], [
		[gesehen and info_alt and doc.get("befund", false), "Sonderleistung: Befund vor dem Tausch belegt (Sichtprüfung und UEFI-Akkuinfo)"],
		[informed, "Kunde über Ursache und Laden informiert"],
	], ["fa", "inst", "test1"])


func _idealer_weg() -> String:
	var s := "Fragen: Anzeichen (kurze Laufzeit, Touchpad, kippelt), Nutzung (immer am Netz, Heizung), Freigabe Ersatzakku 89 €. Nicht zudrücken, nicht kalibrieren. "
	s += "Notebook ansehen [F]: Boden gewölbt, Touchpad steht hoch. Netzteil an, einschalten, im POST [F2]: 9,7 von 54 Wh, ERSETZEN. Herunterfahren, Netzteil ab. "
	s += "Umdrehen [L], Magnetmatte nehmen, zehn Schrauben lösen, Abdeckung mit dem Spudger an der Scharnierseite abhebeln. Akkustecker zuerst trennen, vier Akkuschrauben, Akku gerade herausheben (kein Metall). "
	s += "Ersatzakku aus dem Karton einsetzen, verschrauben, Stecker auf, Abdeckung aufsetzen, Schrauben zurück (M2 × 3 über dem Akku). Altakku mit abgeklebten Polen in den Sammelbehälter. "
	s += "Netzteil an, [F2]: neuer Akku Zustand Gut, Lade-LED weiß. Ticket, Kunden informieren, übergeben."
	return s
