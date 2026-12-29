class_name Fall621
extends FallAdmin
## Auftrag 6.21: „Funkmaus springt und hakt – aber nur manchmal“ – Am Werkstatt-PC (Werkbank 2) steckt der 2,4-GHz-
## Empfänger der neuen Funkmaus hinten direkt neben der USB-3-Sicherungsplatte. Während die Platte schreibt, strahlt die
## USB-3-Leitung (5 Gbit/s) Störungen im 2,4-GHz-Band ab; der Mauszeiger springt und hakt (bekanntes Phänomen, beschrieben
## u. a. im Whitepaper „USB 3.0 Radio Frequency Interference Impact on 2.4 GHz Wireless Devices“, 2012). Ohne Kopie
## läuft die Maus sauber. Methode: Fehlerbild mit und ohne laufende Kopie vergleichen, Empfänger mit dem Verlängerungskabel
## aus der Kabelkiste auf den Tisch (bzw. vorne an USB 2.0) setzen, erneut mit laufender Kopie testen. Ablenkung:
## Batterie (frisch), Treiber. Platte abziehen = Bronze (Sicherung läuft nicht mehr), Empfänger in den Nachbarport an der
## Rückseite = keine Besserung. Fangfrage: neue Maus. Fehlerbild: peri-funk-usb3. Koordinaten: Werkbank 2.

## Wo der Empfänger steckt: „hinten_usb3“ (Start, neben der Platte), „hinten_usb3_2“ (Nachbarport), „vorne_usb2“,
## „verlaengerung“ (Kabel auf dem Tisch, 1,5 m).
const ORTE := {
	"hinten_usb3": "hinten, USB 3 direkt neben der Sicherungsplatte",
	"hinten_usb3_2": "hinten, USB 3 zwei Buchsen weiter",
	"vorne_usb2": "vorne, USB 2.0",
	"verlaengerung": "Verlängerungskabel, Empfänger vorne auf dem Tisch",
}

const FRAGEN_621 := [
	{"id": "was", "frage": "Wie äußert sich das genau?",
		"antwort": "Der Mauszeiger bleibt hängen und springt dann quer über den Bildschirm. Manchmal geht stundenlang alles.",
		"notiz": "Mauszeiger hakt und springt, nicht dauerhaft."},
	{"id": "wann", "frage": "Fällt dir auf, wann es passiert?",
		"antwort": "Hm … am schlimmsten ist es abends, wenn ich die Sicherung auf die externe Platte anwerfe. Aber das hat doch nichts mit der Maus zu tun?",
		"notiz": "Aussetzer vor allem während der Sicherung auf die USB-3-Platte."},
	{"id": "batterie", "frage": "Ist die Batterie der Maus frisch?",
		"antwort": "Die Maus ist zwei Wochen alt, die Batterie war neu drin.",
		"notiz": "Maus und Batterie neu."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Die Maus ist Mist – ich bestelle eine andere.",
		"antwort": "Die hat doch erst zwei Wochen gehalten. Die alte hatte übrigens ein Kabel.",
		"notiz": "Falle: Gerät tauschen, ohne die Ursache zu kennen."},
]

const ZEILEN_621 := [
	{"id": "fa", "text": "Auftrag: Funkmaus am Werkstatt-PC hakt und springt"},
	{"id": "befund", "text": "Befund: Aussetzer nur bei laufender Kopie auf die USB-3-Platte, Empfänger steckte direkt daneben (2,4-GHz-Störung)"},
	{"id": "treiber", "text": "Maustreiber neu installiert"},
	{"id": "inst", "text": "Empfänger mit Verlängerungskabel bzw. vorne an USB 2.0 abgesetzt, Platte bleibt hinten"},
	{"id": "test1", "text": "Test: Maus während laufender Sicherung ohne Aussetzer"},
	{"id": "kunde", "text": "Meister informiert: Funkempfänger nicht neben USB-3-Geräte stecken"},
]

var ort := "hinten_usb3"
var platte_dran := true
var kopie := false
var befund_ruhe := false
var befund_kopie := false
var test_ok := false
var batterie_getauscht := false


func _init() -> void:
	last_line = "Meine neue Funkmaus am Werkstatt-PC spinnt. Mal geht sie, mal hüpft der Zeiger wie verrückt. Schau dir das bitte an, Werkbank 2."


func auftrag_id() -> String:
	return "6.21"


func titel() -> String:
	return "Auftrag 6.21: „Funkmaus springt und hakt – aber nur manchmal“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_621


func ticket_zeilen() -> Array:
	return ZEILEN_621


func ticket_nr() -> String:
	return "#20261224-621"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder arbeitet abends am Werkstatt-PC und lässt dabei die Sicherung laufen.", "farbe": Color(0.25, 0.35, 0.3)}


func domaene_bauen() -> Kundendomaene:
	return null


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	ad_geoeffnet_flag = true
	var b: Workbench = Game.benches[1]
	pc_on_bench = true
	bench = b
	Game.bench = b
	Game.strip = b.duct
	pc.global_position = b.pc_spot()
	pc.rotation.y = b.global_rotation.y
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	b.duct.sockets[0].try_insert(c13.cable.other(c13))
	b.duct.sockets[1].try_insert(b.cables["mpower"].plug_a)
	pc.port("dp").try_insert(b.cables["dp"].plug_a)
	b.monitor.port_by_type("dp").try_insert(b.cables["dp"].plug_b)
	pc.port("usb2_1").try_insert(b.cables["kbd"].plug_a)
	pc.port("usb2_2").try_insert(b.cables["mouse"].plug_a)
	var patch: Cable = b.spawn_patch(null)
	pc.port("rj45").try_insert(patch.plug_a)
	b.duct.jacks[0].try_insert(patch.plug_b)
	_werkstatt_rangieren()


## Stört die USB-3-Leitung den Empfänger? Nur bei laufender Kopie und direkt an der Rückseite neben der Platte.
func stoerung() -> bool:
	return platte_dran and kopie and ort.begins_with("hinten")


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Rückseite ansehen: Was steckt wo?", rueckseite])
	opts.append(["Maus bewegen und einen Ordner verschieben", maus_test])
	if platte_dran:
		opts.append(["Sicherungskopie auf die USB-Platte %s" % ("anhalten" if kopie else "starten"), kopie_umschalten])
	opts.append(["Batterie der Maus tauschen", batterie])
	for o in ORTE:
		if o != ort:
			opts.append(["Empfänger umstecken: %s" % ORTE[o], umstecken.bind(o)])
	if platte_dran:
		opts.append(["Sicherungsplatte abziehen", platte_ab])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func rueckseite() -> void:
	Game.add_time(30, "sicht")
	last_line = "Rückseite: USB-3-Buchsen (blau) – ganz oben die Sicherungsplatte (USB 3, 5 Gbit/s), direkt daneben der kleine Funkempfänger der Maus. Funkempfänger: %s." % ORTE[ort]
	if not platte_dran:
		last_line = "Rückseite: Die Sicherungsplatte ist abgezogen. Funkempfänger: %s." % ORTE[ort]
	log_event("Rückseite angesehen (Empfänger %s)" % ort)
	talk_customer()


func maus_test() -> void:
	Game.add_time(45, "sicht")
	if stoerung():
		last_line = "Der Zeiger hakt, bleibt stehen und springt dann ein Stück weiter. Den Ordner ziehst du dreimal neu."
		if not befund_kopie:
			befund_kopie = true
			log_event("Maustest bei laufender Kopie: Aussetzer")
	else:
		last_line = "Der Zeiger läuft sauber, der Ordner landet beim ersten Versuch." + (" Die Sicherung läuft dabei weiter." if kopie and platte_dran else "")
		if not kopie and not befund_ruhe:
			befund_ruhe = true
			log_event("Maustest ohne Kopie: sauber")
		if kopie and platte_dran and not test_ok and _behoben():
			test_ok = true
			log_event("Test: Maus bei laufender Sicherung ohne Aussetzer")
	talk_customer()


func kopie_umschalten() -> void:
	Game.add_time(20, "sicht")
	kopie = not kopie
	last_line = "Sicherung läuft: Kopie auf die USB-Platte, 380 MB/s." if kopie else "Sicherung angehalten."
	log_event("Sicherungskopie %s" % ("gestartet" if kopie else "angehalten"))
	talk_customer()


func batterie() -> void:
	Game.add_time(30, "schrauben")
	batterie_getauscht = true
	last_line = "Neue Batterie drin. Die alte zeigt am Multimeter 1,55 V – die war noch voll."
	log_event("Batterie getauscht (alte voll)")
	talk_customer()


func umstecken(neu: String) -> void:
	Game.add_time(30 if neu != "verlaengerung" else 60, "schrauben")
	ort = neu
	test_ok = false
	last_line = "Empfänger steckt jetzt: %s." % ORTE[neu]
	if neu == "verlaengerung":
		last_line = "Verlängerungskabel aus der Kabelkiste in USB 2.0 hinten, Empfänger liegt vorne auf dem Tisch, gut einen Meter vom Gehäuse weg."
	log_event("Empfänger umgesteckt: %s" % ORTE[neu])
	talk_customer()


func platte_ab() -> void:
	Game.add_time(20, "schrauben")
	platte_dran = false
	kopie = false
	test_ok = false
	last_line = "Platte abgezogen. Und wo soll die Sicherung jetzt hin?"
	log_event("Sicherungsplatte abgezogen")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (USB 3 stört 2,4-GHz-Funk)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Die schnelle Platte funkt der Maus dazwischen? Verrückt. Dann bleibt der Empfänger vorne, die Platte hinten."
	log_event("Meister informiert (USB-3-Störung)")
	talk_customer()


func _behoben() -> bool:
	return platte_dran and not ort.begins_with("hinten")


func admin_ziel() -> String:
	if not befund_kopie:
		return "Gespräch: Maus mit und ohne laufende Sicherung testen."
	if not _behoben():
		return "Empfänger weg von der USB-3-Platte (Verlängerung oder vorne USB 2.0)."
	if not test_ok:
		return "Maus bei laufender Sicherung testen."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_kopie:
		return "Ein Fehler, der nur manchmal auftritt: Was läuft gerade nebenher? Teste mit und ohne Sicherung."
	if not _behoben():
		return "USB 3 sendet mit 5 Gbit/s und strahlt im 2,4-GHz-Band. Der Funkempfänger braucht Abstand, nicht der Nachbarport."
	return "Gegenprobe unter den Bedingungen, in denen der Fehler auftrat: Sicherung läuft."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_kopie and befund_ruhe
		"treiber":
			return false
		"inst":
			return _behoben()
		"test1":
			return test_ok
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
	var bronze: bool = not stoerung() and (not platte_dran or not ort.begins_with("hinten"))
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund_kopie and befund_ruhe and asked.has("wann") and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Maus läuft ohne Aussetzer"],
		[_behoben(), "Empfänger abgesetzt, Sicherungsplatte bleibt angeschlossen"],
		[test_ok, "Funktionstest bei laufender Sicherung"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[befund_kopie and befund_ruhe and doc.get("befund", false), "Sonderleistung: Fehlerbild mit und ohne Kopie verglichen"],
		[asked.has("wann"), "Nach dem Zeitpunkt der Aussetzer gefragt"],
		[informed, "Meister informiert"],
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
	var s := "Fragen: wie äußert es sich, wann passiert es (bei der Sicherung), Batterie (neu). Keine neue Maus bestellen. "
	s += "Rückseite: Empfänger direkt neben der USB-3-Platte. Maus ohne Kopie sauber, mit laufender Kopie Aussetzer = 2,4-GHz-Störung durch USB 3. "
	s += "Empfänger mit Verlängerungskabel auf den Tisch oder vorne an USB 2.0 – der Nachbarport hinten hilft nicht, Platte abziehen verhindert die Sicherung. "
	s += "Gegenprobe bei laufender Sicherung, Ticket, Meister informieren."
	return s
