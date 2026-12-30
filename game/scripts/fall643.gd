class_name Fall643
extends FallAdmin
## Auftrag 6.43: „Am Besprechungsfernseher fehlen Taskleiste und Folienränder“ – Der neue Fernseher im
## Besprechungsraum hängt per HDMI am Werkstatt-PC (1920 × 1080). Ab Werk vergrößert er HDMI-Bilder um rund 5 %
## (Overscan, Bildformat „16:9“), dadurch sind Taskleiste, Uhr und die Fußzeilen der Folien abgeschnitten. Methode:
## Randtestbild zeigen (5 % fehlen rundum), Info im Fernsehermenü (1920 × 1080 / 60 Hz, Bildformat 16:9), am Fernseher
## Bildformat „Original (1:1)“ bzw. „Bildpunktgenau“ wählen; Probe mit Präsentation im Gespräch. Notlösung: Unterabtastung
## (Underscan) 5 % in der Grafikzentrale (über werkstatt_pc_optionen): alles sichtbar, aber unscharf (Bronze). Falle:
## Auflösung auf 1280 × 720 senken (noch unschärfer, weiter abgeschnitten, −5). Fehlerbild: hw-tv-overscan.
const FRAGEN_643 := [
	{"id": "was", "frage": "Was genau fehlt auf dem Fernseher?",
		"antwort": "Unten die Taskleiste, rechts die Uhr, und bei den Folien die Fußzeile mit den Seitenzahlen.",
		"notiz": "Ränder rundum abgeschnitten."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit der neue Fernseher hängt. Am alten Beamer war alles da.",
		"notiz": "Seit dem neuen Fernseher."},
	{"id": "anschluss", "frage": "Wie ist der Fernseher angeschlossen?",
		"antwort": "Mit dem HDMI-Kabel vom Werkstatt-PC, so wie vorher der Beamer.",
		"notiz": "HDMI vom Werkstatt-PC."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Der Fernseher ist ungeeignet, wir tauschen ihn gegen einen Monitor.",
		"antwort": "Der ist eine Woche alt und war teuer. Im Laden sah das Bild perfekt aus.",
		"notiz": "Falle: Fernseher ist in Ordnung."},
]

const ZEILEN_643 := [
	{"id": "fa", "text": "Auftrag: Taskleiste und Folienränder am Besprechungsfernseher abgeschnitten"},
	{"id": "befund", "text": "Befund: Fernseher vergrößert HDMI um ca. 5 % (Overscan, Bildformat 16:9)"},
	{"id": "neu", "text": "Fernseher gegen Monitor getauscht"},
	{"id": "inst", "text": "Am Fernseher Bildformat „Original (1:1)“ eingestellt"},
	{"id": "test1", "text": "Test: Randtestbild und Präsentation vollständig und scharf"},
	{"id": "kunde", "text": "Meister informiert: Bildformat am Fernseher, nicht am PC skalieren"},
]

var tv_format := "16:9"
var underscan := 0
var aufloesung := "1920 × 1080"
var befund_rand := false
var befund_tv := false
var befund_gpu := false
var test_ok := false


func _init() -> void:
	last_line = "Der neue Fernseher im Besprechungsraum schneidet alles ab: Taskleiste weg, Fußzeilen der Folien weg. Morgen kommt ein Kunde zur Präsentation."


func auftrag_id() -> String:
	return "6.43"


func titel() -> String:
	return "Auftrag 6.43: „Am Besprechungsfernseher fehlen Taskleiste und Folienränder“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_643


func ticket_zeilen() -> Array:
	return ZEILEN_643


func ticket_nr() -> String:
	return "#20261225-643"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder präsentiert Kunden im Besprechungsraum.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Arkon Grafikzentrale (Anzeige 2: Fernseher)", grafikzentrale]]


func _rand_fehlt() -> int:
	var r := 5 if tv_format == "16:9" else 0
	if aufloesung != "1920 × 1080" and tv_format == "16:9":
		r = 5
	return max(0, r - underscan)


func _scharf() -> bool:
	return underscan == 0 and aufloesung == "1920 × 1080"


func grafikzentrale() -> void:
	Game.add_time(15, "sicht")
	befund_gpu = true
	var t := "Arkon Grafikzentrale · Anzeige 2 (HDMI, „Besprechung TV“)\n\nAuflösung: %s · 60 Hz\nHDMI-Skalierung (Unterabtastung): %d %%\nGPU-Skalierung: aus" % [aufloesung, underscan]
	var opts: Array = []
	if underscan == 0:
		opts.append(["Unterabtastung auf 5 % stellen", _underscan.bind(5)])
	else:
		opts.append(["Unterabtastung auf 0 % zurückstellen", _underscan.bind(0)])
	if aufloesung == "1920 × 1080":
		opts.append(["Auflösung 1280 × 720 wählen", _aufloesung.bind("1280 × 720")])
	else:
		opts.append(["Auflösung 1920 × 1080 wählen (empfohlen)", _aufloesung.bind("1920 × 1080")])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	log_event("Grafikzentrale geöffnet")
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Grafikzentrale")


func _underscan(w: int) -> void:
	Game.add_time(15, "sicht")
	underscan = w
	test_ok = false
	log_event("Unterabtastung %d %%" % w)
	grafikzentrale()


func _aufloesung(a: String) -> void:
	Game.add_time(15, "sicht")
	if a != "1920 × 1080" and aufloesung == "1920 × 1080":
		malus.append([-5, "Auflösung gesenkt – unscharf und trotzdem abgeschnitten."])
		log_event("Auflösung 1280 × 720 (Falle)")
	aufloesung = a
	test_ok = false
	grafikzentrale()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Randtestbild auf dem Fernseher zeigen", randtest])
	opts.append(["Fernsehermenü: Info aufrufen", tv_info])
	if tv_format == "16:9":
		opts.append(["Fernsehermenü: Bildformat „Original (1:1)“ wählen", _format.bind("original")])
	else:
		opts.append(["Fernsehermenü: Bildformat „16:9“ wählen", _format.bind("16:9")])
	opts.append(["Probe: Präsentation mit Fußzeilen zeigen", praes_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func randtest() -> void:
	Game.add_time(45, "sicht")
	befund_rand = true
	var r := _rand_fehlt()
	if r > 0:
		last_line = "Auf dem Testbild fehlen rundum die äußeren Markierungen: Die 5-%-Linie liegt genau am Bildrand, die 2-%-Linie ist weg."
	else:
		last_line = "Alle Randmarkierungen sind zu sehen, die 1-Pixel-Linie ganz außen auch%s." % ("" if _scharf() else " – aber verwaschen")
	log_event("Randtestbild: %d %% fehlen" % r)
	talk_customer()


func tv_info() -> void:
	Game.add_time(30, "sicht")
	befund_tv = true
	last_line = "Fernsehermenü > Info: HDMI 2 · %s · 60 Hz · Bildformat: %s" % [aufloesung, "16:9" if tv_format == "16:9" else "Original (1:1)"]
	log_event("Fernseher-Info gelesen")
	talk_customer()


func _format(f: String) -> void:
	Game.add_time(30, "sicht")
	tv_format = f
	test_ok = false
	log_event("Fernseher Bildformat %s" % f)
	last_line = "Bildformat am Fernseher: %s." % ("Original (1:1)" if f == "original" else "16:9")
	talk_customer()


func praes_test() -> void:
	Game.add_time(60, "sicht")
	if _rand_fehlt() > 0:
		last_line = "Die Fußzeile mit den Seitenzahlen fehlt wieder, unten ist keine Taskleiste."
	elif not _scharf():
		last_line = "Alles drauf – aber die Schrift wirkt weich, kleine Tabellen sind schwer zu lesen."
	else:
		last_line = "Perfekt: Fußzeilen, Seitenzahlen und die Taskleiste sind da, die Schrift ist gestochen scharf."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Präsentation vollständig und scharf")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Bildformat am Fernseher)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der Fernseher hat also wie früher die Röhren-Geräte den Rand weggeschnitten. Mit „Original“ passt es. Merk ich mir für den nächsten."
	log_event("Meister informiert (Overscan)")
	talk_customer()


func _behoben() -> bool:
	return tv_format == "original" and _scharf()


func _ursache_bekannt() -> bool:
	return befund_rand and befund_tv


func admin_ziel() -> String:
	if not befund_rand:
		return "Gespräch: Randtestbild zeigen"
	if not befund_tv:
		return "Gespräch: Fernsehermenü Info"
	if tv_format != "original":
		return "Gespräch: Bildformat „Original (1:1)“ am Fernseher"
	if not _scharf():
		return "Grafikzentrale: Unterabtastung 0 %, 1920 × 1080"
	if not test_ok:
		return "Gespräch: Probe mit Präsentation"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_tv:
		return "Fernseher vergrößern Bilder an HDMI oft ein Stück (Overscan). Was zeigt ein Randtestbild, was sagt das Fernsehermenü?"
	return "Am Fernseher das Bildformat „Original (1:1)“ wählen. Am PC verkleinern macht das Bild nur unscharf."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return tv_format == "original"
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
	var bronze: bool = _rand_fehlt() == 0
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("seit") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Alles auf dem Fernseher sichtbar"],
		[_behoben(), "Bildformat am Fernseher, keine Skalierung am PC"],
		[test_ok, "Funktionstest: Präsentation vollständig und scharf"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Randtestbild und Fernseher-Info belegt"],
		[asked.has("seit"), "Vergleich mit dem alten Beamer erfragt"],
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
	var s := "Fragen: was (Taskleiste, Fußzeilen), seit (neuer Fernseher), anschluss (HDMI). Kein Gerätetausch. "
	s += "Randtestbild (5 % fehlen), Fernsehermenü Info (1920 × 1080, Bildformat 16:9), Bildformat „Original (1:1)“. "
	s += "Keine Unterabtastung in der Grafikzentrale, Auflösung nicht senken. Präsentation testen, Ticket, Meister informieren."
	return s
