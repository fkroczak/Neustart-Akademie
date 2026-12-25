class_name Fall631
extends FallAdmin
## Auftrag 6.31: „Neuer Monitor: alles blass, Schwarz ist grau“ – Am Werkstatt-PC hängt seit gestern ein neuer Monitor
## über HDMI. Der Grafiktreiber gibt über HDMI ab Werk den begrenzten RGB-Bereich (16–235) aus, der Monitor ist im Menü
## fest auf „HDMI-Schwarzwert: Normal“ (voller Bereich 0–255) gestellt. Schwarz kommt deshalb als Dunkelgrau an, Weiß
## nicht ganz weiß: das Bild wirkt ausgewaschen.
## Methode: Graustufenkeil im Gespräch (Feld 0 grau), Gegenprobe mit dem Notebook (sendet vollen Bereich, passt),
## Arkon Grafikzentrale über den Werkstatt-PC (Dynamikbereich „Begrenzt (16–235)“) und Monitormenü im Gespräch. Lösung:
## Treiber auf „Voll (0–255)“ und Monitor auf „Auto“; beide auf begrenzt passt auch (Silber). Voll am PC + „Niedrig“ am
## Monitor = Schwarz verschluckt. Falle: Kontrast und Helligkeit hochdrehen (Bronze, Weiß frisst aus). Fangfrage: Monitor
## umtauschen. Fehlerbild: per-hdmi-rgb-bereich.
## Koordinaten: Werkstatt-PC auf Werkbank 2.
const FRAGEN_631 := [
	{"id": "was", "frage": "Was stört Sie genau am Bild?",
		"antwort": "Alles sieht flau aus, wie durch eine Milchglasscheibe. Schwarze Schrift ist eher dunkelgrau, und die Schaltpläne haben keinen Kontrast.",
		"notiz": "Ausgewaschenes Bild, Schwarz grau."},
	{"id": "seit", "frage": "Seit wann? Wie ist der Monitor angeschlossen?",
		"antwort": "Seit gestern, das ist der neue. Mit dem HDMI-Kabel, das dabei lag. Der alte hing am DisplayPort.",
		"notiz": "Neuer Monitor, HDMI statt DP."},
	{"id": "notebook", "frage": "Haben Sie schon ein anderes Gerät an diesem Monitor ausprobiert?",
		"antwort": "Ja, mein Notebook heute früh, auch über HDMI. Da war das Bild knackig. Komisch, oder?",
		"notiz": "Notebook am gleichen Monitor: Bild gut."},
	# Fangfrage
	{"id": "tausch", "falle": true, "frage": "Der Monitor ist wohl ein Montagsgerät. Ich schicke ihn zurück.",
		"antwort": "Mit dem Notebook sah er doch gut aus. Und auf einen neuen warten wir wieder zwei Wochen.",
		"notiz": "Falle: Monitor ist in Ordnung."},
]

const ZEILEN_631 := [
	{"id": "fa", "text": "Auftrag: Bild am neuen Monitor (HDMI) blass, Schwarz grau"},
	{"id": "befund", "text": "Befund: Treiber sendet über HDMI begrenzten RGB-Bereich (16–235), Monitor erwartet vollen Bereich"},
	{"id": "tausch", "text": "Monitor als defekt zurückgeschickt"},
	{"id": "inst", "text": "Grafiktreiber auf vollen RGB-Bereich (0–255), Monitor HDMI-Schwarzwert auf Auto"},
	{"id": "test1", "text": "Test: Graustufenkeil – Feld 0 schwarz, Felder 2 bis 30 einzeln unterscheidbar"},
	{"id": "kunde", "text": "Meister informiert: Ursache Farbbereich, Monitor in Ordnung"},
]

var pc_bereich := "begrenzt"
var mon_schwarz := "normal"
var kontrast_hoch := false
var befund_keil := false
var befund_pc := false
var befund_mon := false
var test_ok := false


func _init() -> void:
	last_line = "Der neue Monitor am Werkstatt-PC ist eine Enttäuschung – alles blass, als wäre Nebel drüber. Kann man da was machen, oder geht der zurück?"


func auftrag_id() -> String:
	return "6.31"


func titel() -> String:
	return "Auftrag 6.31: „Neuer Monitor: alles blass, Schwarz ist grau“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_631


func ticket_zeilen() -> Array:
	return ZEILEN_631


func ticket_nr() -> String:
	return "#20261225-631"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder liest am Werkstatt-PC Schaltpläne und Datenblätter.", "farbe": Color(0.25, 0.35, 0.3)}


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


func werkstatt_pc_optionen() -> Array:
	return [["Arkon Grafikzentrale > Anzeige > Farbe", grafikzentrale]]


## Wie kommt Schwarz an? "grau" (ausgewaschen), "schwarz" (passt), "verschluckt" (dunkle Stufen weg).
func schwarz() -> String:
	var monitor_voll: bool = mon_schwarz == "normal" or (mon_schwarz == "auto" and pc_bereich == "voll")
	if mon_schwarz == "auto":
		return "schwarz"
	if pc_bereich == "begrenzt" and monitor_voll:
		return "grau"
	if pc_bereich == "voll" and not monitor_voll:
		return "verschluckt"
	return "schwarz"


func grafikzentrale() -> void:
	Game.add_time(20, "sicht")
	if not befund_pc:
		befund_pc = true
		log_event("Grafikzentrale: HDMI begrenzt (16–235)")
	var t := "Arkon Grafikzentrale · Anzeige 1 (HDMI, 2560 × 1440, 60 Hz)\n\nFarbformat: RGB 4:4:4\nFarbtiefe: 8 bpc\nDynamikbereich: %s" % ("Voll (0–255)" if pc_bereich == "voll" else "Begrenzt (16–235)")
	var opts: Array = []
	if pc_bereich != "voll":
		opts.append(["Dynamikbereich: Voll (0–255) – Übernehmen", _pc_voll])
	else:
		opts.append(["Dynamikbereich: Begrenzt (16–235) – Übernehmen", _pc_begrenzt])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Arkon Grafikzentrale")


func _pc_voll() -> void:
	Game.add_time(10, "sicht")
	pc_bereich = "voll"
	test_ok = false
	log_event("Treiber: voller Bereich")
	grafikzentrale()


func _pc_begrenzt() -> void:
	Game.add_time(10, "sicht")
	pc_bereich = "begrenzt"
	test_ok = false
	log_event("Treiber: begrenzter Bereich")
	grafikzentrale()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Graustufenkeil (Felder 0 bis 32) auf dem Monitor anzeigen", keil])
	opts.append(["Monitormenü: Bild > HDMI-Schwarzwert (jetzt %s)" % mon_schwarz.capitalize(), monitormenue])
	if not kontrast_hoch:
		opts.append(["Monitormenü: Kontrast auf 100, Helligkeit auf 20", kontrast])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func keil() -> void:
	Game.add_time(45, "sicht")
	if kontrast_hoch and schwarz() == "grau":
		last_line = "Feld 0 ist jetzt fast schwarz, aber die hellen Felder sind alle gleich weiß ausgefressen."
		talk_customer()
		return
	match schwarz():
		"grau":
			last_line = "Feld 0 ist deutlich dunkelgrau, Feld 32 auch nicht viel heller als die Felder davor – flau."
			if not befund_keil:
				befund_keil = true
				log_event("Graustufenkeil: Schwarz grau")
		"verschluckt":
			last_line = "Feld 0 bis 16 sind alle gleich schwarz – die dunklen Stufen sind weg."
		_:
			if kontrast_hoch:
				last_line = "Schwarz ist schwarz, aber die hellen Felder sind alle gleich weiß ausgefressen."
			else:
				last_line = "Feld 0 tiefschwarz, Feld 2, 4, 6 … jedes einzeln zu sehen. Meister: „Jetzt ist es knackig!“"
				if _behoben() and not test_ok:
					test_ok = true
					log_event("Graustufenkeil in Ordnung")
	talk_customer()


func monitormenue() -> void:
	Game.add_time(20, "sicht")
	if not befund_mon:
		befund_mon = true
		log_event("Monitormenü: HDMI-Schwarzwert %s" % mon_schwarz)
	var t := "Monitormenü · Bild\n\nEingang: HDMI 1\nHDMI-Schwarzwert: %s\n(Auto = nach Signal, Normal = 0–255, Niedrig = 16–235)" % mon_schwarz.capitalize()
	var opts: Array = []
	for w in ["auto", "normal", "niedrig"]:
		if w != mon_schwarz:
			opts.append(["HDMI-Schwarzwert: %s" % w.capitalize(), _mon_setzen.bind(w)])
	opts.append(["Zurück", talk_customer])
	Game.hud.show_dialog("Monitor", t, opts, "", "Monitormenü")


func _mon_setzen(w: String) -> void:
	Game.add_time(10, "sicht")
	mon_schwarz = w
	test_ok = false
	log_event("Monitor: HDMI-Schwarzwert %s" % w)
	monitormenue()


func kontrast() -> void:
	Game.add_time(20, "sicht")
	kontrast_hoch = true
	test_ok = false
	malus.append([-5, "Kontrast und Helligkeit verbogen – Schwarz dunkler, aber helle Stufen fressen aus."])
	last_line = "Kontrast 100, Helligkeit 20. Dunkler ist es jetzt – aber die hellen Bereiche sind ganz weiß."
	log_event("Kontrast/Helligkeit verstellt (Falle)")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Farbbereich, Monitor in Ordnung)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also lag es an einer Einstellung, nicht am Monitor. Gut, dass ich den nicht eingepackt habe."
	log_event("Meister informiert (RGB-Bereich)")
	talk_customer()


func _behoben() -> bool:
	return schwarz() == "schwarz" and not kontrast_hoch


func _ursache_bekannt() -> bool:
	return befund_keil and befund_pc and asked.has("notebook")


func admin_ziel() -> String:
	if not befund_keil:
		return "Gespräch: Graustufenkeil anzeigen"
	if not befund_pc:
		return "Werkstatt-PC: Arkon Grafikzentrale > Anzeige > Farbe"
	if pc_bereich != "voll":
		return "Grafikzentrale: Dynamikbereich Voll (0–255)"
	if mon_schwarz != "auto":
		return "Gespräch: Monitormenü HDMI-Schwarzwert Auto"
	if not test_ok:
		return "Gespräch: Graustufenkeil prüfen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_keil:
		return "Ein Graustufenkeil zeigt, wo Schwarz und Weiß ankommen. Am Notebook war das Bild gut – was sendet der PC anders?"
	return "Über HDMI gibt es zwei RGB-Bereiche (0–255 und 16–235). Sender und Monitor müssen dasselbe meinen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"tausch":
			return false
		"inst":
			return _behoben() and pc_bereich == "voll" and mon_schwarz == "auto"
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
	var bronze: bool = _behoben() or kontrast_hoch
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and pc_bereich == "voll" and mon_schwarz == "auto" and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Bild wirkt wieder kontrastreich"],
		[_behoben(), "Sender und Monitor im gleichen RGB-Bereich, Regler unverändert"],
		[test_ok, "Funktionstest: Graustufenkeil"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Graustufenkeil, Notebook-Gegenprobe und Treibereinstellung belegt"],
		[pc_bereich == "voll" and mon_schwarz == "auto", "Voller Bereich am PC, Monitor auf Auto"],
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
	var s := "Fragen: was stört (flau, Schwarz grau), seit wann (neuer Monitor über HDMI), anderes Gerät (Notebook gut). Monitor nicht zurückschicken. "
	s += "Graustufenkeil (Feld 0 grau), Arkon Grafikzentrale: Dynamikbereich Begrenzt (16–235) auf Voll (0–255), Monitormenü HDMI-Schwarzwert auf Auto. "
	s += "Kontrast und Helligkeit nicht verbiegen. Graustufenkeil erneut, Ticket, Meister informieren."
	return s
