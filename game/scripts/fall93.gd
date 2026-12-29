class_name Fall93
extends FallNotebook
## Auftrag 9.3: „Display gesprungen, man sieht nur noch die Hälfte“ – Frau Lindner (Architekturbüro) ist die
## Tasche von der Schulter gerutscht. Methode: Gegenprobe am externen Monitor per HDMI (Bild fehlerfrei = Grafik
## und Mainboard heil), Freigabe Panel 119 €, Akku trennen (UEFI-Servicemodus oder Stecker unter der Abdeckung),
## Netzteil ab, Blende mit dem Spudger, vier Panelschrauben, Panel nach vorn kippen, Teilenummer auf dem Aufkleber
## lesen (KW140FHD-30, eDP 30-polig), eDP-Stecker ab, Panel tauschen. Im Karton liegt auch ein 40-poliges
## 144-Hz-Panel für ein anderes Modell (passt nicht). Fallen: Mainboard mittauschen, Grafiktreiber.
## Koordinaten: Notebook am Werkbank-Stellplatz.

const FRAGEN_93 := [
	{"id": "was", "frage": "Was ist passiert?",
		"antwort": "Mir ist die Tasche von der Schulter gerutscht. Seitdem hat das Display links unten einen Sprung und einen schwarzen Fleck, dazu bunte Striche.",
		"notiz": "Sturz, Sprung, schwarzer Fleck, senkrechte Linien: mechanischer Panelschaden."},
	{"id": "extern", "frage": "Haben Sie schon einmal einen externen Monitor angeschlossen?",
		"antwort": "Im Büro am großen Monitor sieht alles ganz normal aus.",
		"notiz": "Extern fehlerfrei: Grafik und Mainboard heil, der Schaden sitzt im Panel. Selbst gegenprüfen."},
	{"id": "ersatz", "frage": "Ein Ersatzpanel kostet 119 € plus Einbau. Darf ich tauschen?",
		"antwort": "Ja, bitte. Ich brauche es bis Montag für eine Präsentation.",
		"notiz": "Freigabe Ersatzpanel 119 € erteilt."},
	# Fangfragen
	{"id": "mainboard", "falle": true, "frage": "Am besten tauschen wir gleich das Mainboard mit, sicher ist sicher.",
		"antwort": "Was kostet das denn zusätzlich?",
		"notiz": "Falle: Am externen Monitor ist alles in Ordnung – das Mainboard ist heil. Ohne Befund keine Teile verkaufen."},
	{"id": "treiber", "falle": true, "frage": "Ich installiere erst einmal den Grafiktreiber neu.",
		"antwort": "Wegen eines Sprungs im Glas?",
		"notiz": "Falle: Ein Sprung ist mechanisch, kein Treiberfehler."},
]

const ZEILEN_93 := [
	{"id": "fa", "text": "Meldung: Display nach Sturz gesprungen, schwarzer Fleck, Farblinien"},
	{"id": "extern", "text": "Gegenprobe: externer Monitor per HDMI zeigt Bild ohne Fehler"},
	{"id": "befund", "text": "Teilenummer am Panel abgelesen: KW140FHD-30 (eDP 30-polig)"},
	{"id": "treiber", "text": "Grafiktreiber neu installiert"},
	{"id": "sicher", "text": "Netzteil getrennt, Akku vor dem Arbeiten abgeschaltet"},
	{"id": "inst", "text": "Panel gegen KW140FHD-30 getauscht (Freigabe 119 €)"},
	{"id": "test1", "text": "Test: neues Panel zeigt Start und Desktop fehlerfrei"},
	{"id": "kunde", "text": "Kundin informiert (Panelbruch durch Sturz)"},
]

var extern_ok := false
var aufkleber := false
var test_ok := false
var gesehen := false


func _init() -> void:
	last_line = "Guten Tag! Mein Notebook ist runtergefallen, jetzt ist der Bildschirm kaputt. Kann man das retten?"
	ursache_antwort = "Also nur das Display. Da bin ich ja froh. Ab jetzt kommt es in die gepolsterte Hülle."


func auftrag_id() -> String:
	return "9.3"


func titel() -> String:
	return "Auftrag 9.3: „Display gesprungen“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_93


func ticket_zeilen() -> Array:
	return ZEILEN_93


func ticket_nr() -> String:
	return "#20261224-93"


func kunde() -> Dictionary:
	return {"name": "Frau Lindner", "kuerzel": "KL", "rolle": "Architekturbüro Lindner · Notebook",
		"info": "Katrin Lindner, Architektin. Ihr Notebook ist aus der Tasche gefallen.", "farbe": Color(0.25, 0.3, 0.5)}


func notebook_einrichten(n: Notebook) -> void:
	n.panel_art = "bruch"
	n.os_benutzer = "lindner"


func ersatzteile() -> Array:
	return [["Panel KW140FHD-30", "Panel KW140FHD-30, 14\" FHD IPS 60 Hz, eDP 30-polig (119 €)"],
		["Panel KW140FHD-40H", "Panel KW140FHD-40H, 14\" FHD IPS 144 Hz, eDP 40-polig (Lager, für Pendel 14 Pro)"]]


func _verbaut(name_: String) -> bool:
	return (name_ == "Panel KW140FHD-30" and nb.panel_art == "neu30") or (name_ == "Panel KW140FHD-40H" and nb.panel_art == "neu40")


func ask_question(id: String) -> void:
	super(id)
	if id == "ersatz":
		freigabe = true


func _process(delta: float) -> void:
	super(delta)
	if finished or nb == null or nb.state == OfficePC.S.OFF:
		return
	for m in Game.monitors:
		if m != nb.display and m.has_power() and (m.shows_desktop() or m.shown.begins_with("post")):
			if not extern_ok and nb.panel_art == "bruch":
				extern_ok = true
				log_event("Gegenprobe: externer Monitor zeigt ein fehlerfreies Bild")
	if nb.panel_art == "neu30" and nb.panel_lage == "drin" and nb.display.shows_desktop() and not test_ok:
		test_ok = true
		log_event("Test: neues Panel zeigt den Desktop fehlerfrei")


func panel_angesehen(bruch: bool) -> void:
	if bruch and not gesehen:
		gesehen = true
		log_event("Display angesehen: Sprung, schwarzer Fleck, Farblinien")


func panel_aufkleber(art: String) -> void:
	if art == "bruch" and not aufkleber:
		aufkleber = true
		log_event("Teilenummer am alten Panel gelesen: KW140FHD-30 (eDP 30-polig)")


func falsches_panel() -> void:
	if not malus.any(func(m): return "40-polig" in m[1]):
		malus.append([-5, "Falsches Panel (40-polig, anderes Modell) aufgelegt – Teilenummer vorher vergleichen."])


func _behoben() -> bool:
	return nb.panel_art == "neu30" and nb.panel_lage == "drin" and nb.edp_steckt


func _ursache_bekannt() -> bool:
	return gesehen or extern_ok


func inform() -> void:
	informed = true
	add_time(30)
	last_line = ursache_antwort
	log_event("Kundin informiert (Panelbruch durch Sturz)")
	talk_customer()


func nb_ziel() -> String:
	if not _behoben():
		if not extern_ok:
			return "Gegenprobe: Notebook per HDMI an den Monitor der Werkbank (Kabelkiste), einschalten."
		if nb.unter_strom():
			return "Stromlos machen: im UEFI [F2] „Akku vorübergehend trennen“ oder den Akkustecker unter der Abdeckung, Netzteil ab."
		if nb.blende == "dran":
			return "Deckel offen, Feinarbeit Display: Blende mit dem Spudger abhebeln."
		if nb.panel_lage == "drin":
			return "Vier Panelschrauben lösen, Panel nach vorn auf die Tastatur kippen."
		if nb.panel_lage == "gekippt" and nb.panel_art == "bruch":
			return "Aufkleber lesen (Teilenummer), eDP-Stecker abziehen, altes Panel herausnehmen."
		return "Passendes Ersatzpanel aus dem Karton auflegen, eDP-Stecker auf, Panel aufstellen."
	if not zusammengebaut():
		return "Panelschrauben eindrehen, Blende aufsetzen."
	if not test_ok:
		return "Netzteil an, einschalten, bis zum Desktop warten."
	return "Ticket [N], Kundin informieren, übergeben."


func nb_tipp() -> String:
	if not extern_ok:
		return "Bevor du ein Panel bestellst: Zeigt ein externer Monitor ein sauberes Bild, sind Grafik und Mainboard in Ordnung."
	if nb.unter_strom():
		return "Ohne die Unterseite zu öffnen: Im UEFI-Setup ([F2] im POST) gibt es „Akku vorübergehend trennen“. Vorher das Netzteil abziehen."
	if nb.panel_lage == "gekippt" and not aufkleber:
		return "Auf der Panelrückseite klebt die Teilenummer [F]. Nur ein Panel mit gleicher Nummer und gleichem Stecker passt."
	return "eDP-Stecker gerade abziehen, nicht an den Adern. Neues Panel genauso anschließen, aufstellen, verschrauben, Blende einclipsen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"extern":
			return extern_ok
		"befund":
			return aufkleber
		"sicher":
			return not nb.unter_strom_gearbeitet and nb.panel_art != "bruch"
		"inst":
			return _behoben() and freigabe
		"test1":
			return test_ok
		"kunde":
			return informed
	return false


func _bronze_text() -> String:
	return "Gebrochenes Panel gegen ein passendes Ersatzpanel getauscht"


func evaluate() -> Dictionary:
	return _bewerten(_behoben(), [
		[zusammengebaut(), "Zusammengebaut: Panel verschraubt, Blende eingeclipst"],
		[not nb.unter_strom_gearbeitet, "Stromlos gearbeitet (Netzteil ab, Akku getrennt)"],
		[freigabe, "Freigabe der Kundin für das Panel eingeholt"],
		[test_ok, "Funktionstest: neues Panel zeigt den Desktop"],
	], [
		[extern_ok and doc.get("extern", false), "Sonderleistung: Gegenprobe am externen Monitor vor dem Tausch"],
		[aufkleber and doc.get("befund", false), "Teilenummer am alten Panel abgeglichen"],
		[informed, "Kundin informiert"],
	], ["fa", "inst", "test1"])


func _idealer_weg() -> String:
	var s := "Fragen: was passiert ist (Sturz), externer Monitor (geht), Freigabe Panel 119 €. Kein Mainboard, kein Treiber. "
	s += "An Werkbank 2 oder 3 per HDMI an den Monitor: Bild fehlerfrei. Im POST [F2]: Netzteil ab, „Akku vorübergehend trennen“. "
	s += "Deckel auf, Feinarbeit Display: Blende mit dem Spudger, vier Schrauben, Panel nach vorn kippen, Aufkleber lesen (KW140FHD-30, 30-polig), eDP-Stecker ab, Panel heraus. "
	s += "Passendes Panel (30-polig, nicht das 40-polige 144-Hz-Panel) auflegen, eDP auf, aufstellen, verschrauben, Blende einclipsen. Netzteil an (Akku wieder zugeschaltet), starten, Desktop prüfen. Ticket, Kundin informieren."
	return s
