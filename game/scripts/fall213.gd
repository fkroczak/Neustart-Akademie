class_name Fall213
extends Fall13
## Auftrag 2.13: „Power-Taste ohne Reaktion“ – Der Power-Taster im Gehäuse ist verschlissen und schließt nicht
## mehr. Netzteil und Mainboard sind in Ordnung: Die grüne Standby-LED auf dem Board leuchtet. Methode:
## Fehlerbild bestätigen (keine Reaktion), Standby-LED sehen, am Frontpanel-Header die PWRSW-Pins mit dem
## Schraubendreher überbrücken (PC startet = Netzteil und Board in Ordnung), stromlos den Stecker abziehen und
## den Taster mit dem Multimeter auf Durchgang messen (OL), Tastermodul aus dem Ersatzteilkarton tauschen,
## Stecker auf PWRSW, Kaltstart über die Taste vorn. Fallen: neues Netzteil, Reset-Taster als Dauerlösung.
## Fehlerkatalog: hw-power-taster. Koordinaten: siehe PowerTaster.

const FRAGEN_213 := [
	{"id": "was", "frage": "Was passiert, wenn Sie die Taste drücken?",
		"antwort": "Gar nichts. Kein Lüfter, kein Licht. Die Taste hakte schon seit Wochen, man musste sie zweimal drücken.",
		"notiz": "Keine Reaktion; Taste hakte vorher schon: Verschleiß am Taster möglich."},
	{"id": "strom", "frage": "Steckdose und Netzschalter hinten schon geprüft?",
		"antwort": "Ja, die Steckerleiste geht, da hängt auch der Monitor dran. Der Schalter hinten steht auf I.",
		"notiz": "Netz vorhanden, Netzteilschalter an: Standby-Strom prüfen."},
	{"id": "daten", "frage": "Sind wichtige Daten drauf? Wie dringend ist es?",
		"antwort": "Meine ganze Masterarbeit. Ich muss nächste Woche abgeben.",
		"notiz": "Daten wichtig: Festplatte nicht anfassen, schnelle und sichere Reparatur."},
	# Fangfrage
	{"id": "netzteil", "falle": true, "frage": "Das wird das Netzteil sein – soll ich gleich ein neues einbauen?",
		"antwort": "Ohne zu prüfen? Was kostet das denn?",
		"notiz": "Falle: Erst prüfen. Leuchtet die Standby-LED, liefert das Netzteil Strom."},
]

const ZEILEN_213 := [
	{"id": "fa", "text": "Fehleraufnahme: Power-Taste ohne Reaktion, Taste hakte vorher (Kundenangabe)"},
	{"id": "sicht", "text": "Befund: Standby-LED auf dem Mainboard leuchtet, PWRSW-Pins überbrückt – PC startet"},
	{"id": "messung", "text": "Messung: Power-Taster gedrückt ohne Durchgang (OL) – Taster defekt"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "netzteil", "text": "Netzteil defekt – getauscht"},
	{"id": "inst", "text": "Instandsetzung: Power-Tastermodul gegen Ersatzteil getauscht, Stecker auf PWRSW"},
	{"id": "not", "text": "Reset-Taster dauerhaft als Power-Taster umgesteckt"},
	{"id": "test1", "text": "Funktionstest: Einschalten über die Taste vorn, OS-Start, Gehäuse verschlossen"},
	{"id": "kunde", "text": "Kundin informiert: Verschleißteil getauscht, Daten unberührt"},
]

var aus_gesehen := false        ## Fehlerbild bestätigt (Taste ohne Reaktion)
var led_gesehen := false        ## Standby-LED bei offenem Gehäuse gesehen
var _zyklen_vor_tausch := -1


func _init() -> void:
	last_line = "Hallo, mein PC geht gar nicht mehr an. Da passiert einfach nichts, wenn ich drücke."


func auftrag_id() -> String:
	return "2.13"


func titel() -> String:
	return "Auftrag 2.13: „Power-Taste ohne Reaktion“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_213


func ticket_zeilen() -> Array:
	return ZEILEN_213


func ticket_nr() -> String:
	return "#20261223-13"


func kunde() -> Dictionary:
	return {"name": "Frau Okafor", "kuerzel": "NO", "rolle": "Privatkundin · Gaming-PC",
		"info": "Frau Okafor, Studentin. Der PC reagiert nicht mehr auf die Power-Taste.", "farbe": Color(0.4, 0.3, 0.55)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "okafor"
	return pc


## Taster defekt; Netzteil, Kabel und Mainboard in Ordnung.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	var g := pc as GamingPC
	g.set_eps(true)
	var pt := PowerTaster.new()
	g.interior.add_child(pt)
	pt.baue(g, -GamingPC.GW / 2 + 0.006)
	pt.defekt = true
	g.power_taster = pt


func place_pc(b) -> void:
	super(b)
	var pt := _pt()
	if pt and pt.karton == null:
		pt.karton_aufstellen(b)


func _pt() -> PowerTaster:
	return (Game.pc as GamingPC).power_taster if Game.pc is GamingPC else null


func power_ohne_reaktion() -> void:
	var pc: GamingPC = Game.pc
	if not aus_gesehen and pc.has_power():
		aus_gesehen = true
		log_event("Fehlerbild bestätigt: Power-Taste ohne Reaktion (Netzstrom vorhanden)")
	if pc.side_open and pc.has_power() and not led_gesehen:
		led_gesehen = true
		log_event("Standby-LED auf dem Mainboard leuchtet grün: Netzteil liefert Standby-Strom")


## PowerTaster.tauschen(): Starts danach zählen für den Funktionstest.
func taster_getauscht() -> void:
	if _zyklen_vor_tausch < 0:
		_zyklen_vor_tausch = cycles.size()


func _gute_nach_tausch() -> int:
	if _zyklen_vor_tausch < 0:
		return 0
	var n := 0
	for i in range(_zyklen_vor_tausch, cycles.size()):
		var c: Dictionary = cycles[i]
		if c["with_image"] and c["clean"]:
			n += 1
	return n


func _behoben() -> bool:
	var pt := _pt()
	return pt != null and not pt.blockiert()


func _objective() -> String:
	var pc = Game.pc
	var pt := _pt()
	if not ticket_created or carrying or not pc_on_bench or pt == null:
		return super()
	if pt.blockiert() and not pt.neu:
		if not aus_gesehen:
			return "Bestätige das Fehlerbild: Netzkabel an, Power-Taste drücken."
		if not pc.side_open:
			return "Netzstecker ziehen, ESD-Armband, Glas-Seitenteil ab. Dann mit Netz prüfen: Leuchtet die Standby-LED?"
		if not pt.ueberbrueckt:
			return "Netzteil oder Taster? Am Header F_PANEL die PWRSW-Pins kurz überbrücken."
		if not pt.gemessen_defekt:
			return "Herunterfahren, Netzstecker ziehen, Power-Stecker abziehen und den Taster durchmessen."
		return "Tastermodul aus dem Ersatzteilkarton tauschen."
	if pt.ab:
		return "Stecker des neuen Tasters auf PWRSW."
	if pc.side_open:
		return "Gehäuse schließen, Netz an, über die Taste vorn starten."
	return "Starten über die Taste vorn, herunterfahren, dokumentieren [N], übergeben."


func _tipp_text() -> String:
	var pc = Game.pc
	var pt := _pt()
	if not ticket_created or carrying or not pc_on_bench or pt == null:
		return super()
	if pt.blockiert() and not pt.neu:
		if not pt.ueberbrueckt:
			return "Liefert das Netzteil Standby-Strom (grüne LED auf dem Board), trennt man Netzteil und Taster so: Schraubendreher aus „Werkzeug“, am F_PANEL die zwei PWRSW-Pins kurz überbrücken."
		if not pt.gemessen_defekt:
			return "Startet der PC über die Pins, liegt es am Taster. Stromlos den Stecker abziehen [R] und mit dem Multimeter durchmessen [R]."
		return "Ersatzteilkarton auf der Werkbank: Tastermodul entnehmen, am Modul hinter der Front tauschen (stromlos)."
	return super()


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Nur der Schalter? Und die Masterarbeit ist noch drauf? Puh, danke!"
	log_event("Kundin informiert (Taster verschlissen, Daten unberührt)")
	talk_customer()


func _doc_truth(id: String, good: int, recabled_good: bool) -> bool:
	var pt := _pt()
	match id:
		"sicht":
			return pt.ueberbrueckt
		"messung":
			return pt.gemessen_defekt
		"inst":
			return pt.neu and not pt.ab
		"not":
			return pt.notloesung
		"test1":
			return _gute_nach_tausch() >= 1 and not Game.pc.side_open
		"netzteil":
			return false
	return super(id, good, recabled_good)


func evaluate() -> Dictionary:
	var r: Dictionary = super()
	var pt := _pt()
	var bronze := _behoben()
	var echt: bool = pt.neu and not pt.ab and _gute_nach_tausch() >= 1
	var methode: bool = pt.ueberbrueckt and pt.gemessen_defekt and doc.get("sicht", false) and doc.get("messung", false)
	var medal: String = r["medal"]
	if not bronze:
		medal = "keine"
	elif not echt:
		medal = "bronze"
	elif medal == "bronze" and r["false_claims"].is_empty() and doc.get("inst", false) and doc.get("test1", false) and not Game.pc.side_open:
		medal = "silber"
	if medal == "gold" and not methode:
		medal = "silber"
	r["criteria"][0] = [bronze, _text_behoben()]
	r["criteria"][1] = [echt, "Neuer Taster, Kaltstart über die Taste vorn mit Bild und OS-Start"]
	r["criteria"].append([methode, "Sonderleistung: Pins überbrückt (Netzteil und Board ok) und Taster durchgemessen, dokumentiert"])
	var punkte := {"gold": 100, "silber": 75, "bronze": 50, "keine": 0}
	r["points"] += punkte[medal] - punkte[r["medal"]]
	r["medal"] = medal
	return r


func _text_behoben() -> String:
	return "Fehler behoben: PC lässt sich wieder einschalten"


func _idealer_weg() -> String:
	var s := "Fragen: keine Reaktion, Taste hakte vorher, Steckdose und Netzschalter in Ordnung, Daten wichtig. "
	s += "An der Werkbank anschließen, Taste drücken: nichts. Netzstecker ziehen, ESD-Armband, Glas-Seitenteil ab, Netz wieder an: Die grüne Standby-LED leuchtet, das Netzteil liefert Standby-Strom. "
	s += "Schraubendreher: am F_PANEL die zwei PWRSW-Pins kurz überbrücken – der PC startet. Netzteil und Mainboard sind in Ordnung. "
	s += "Herunterfahren, Netzstecker ziehen, Power-Stecker abziehen, Multimeter auf Durchgang: Taste gedrückt = OL, der Taster ist defekt. "
	s += "Tastermodul aus dem Ersatzteilkarton einsetzen, Stecker auf PWRSW, Gehäuse schließen, Kaltstart über die Taste vorn. Kein neues Netzteil, Reset-Taster nur als Notlösung."
	return s
