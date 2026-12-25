class_name Fall634
extends FallAdmin
## Auftrag 6.34: „Beim Kundenvortrag sieht der Beamer meine Notizen“ – Am Werkstatt-PC hängen Monitor und Beamer
## (Anzeige 2). Fenster OS erweitert den Desktop; in der KronOffice Präsentation steht „Folien zeigen auf: Anzeige 1“.
## So laufen die Folien auf dem Monitor und die Referentenansicht mit internen Notizen (Einkaufspreise) auf dem Beamer.
## Methode: Probelauf im Gespräch, Anzeigeeinstellungen über den Werkstatt-PC (Anzeige 1 Monitor = Hauptanzeige,
## Anzeige 2 Beamer 1280 × 800, Erweitern), KronOffice > Bildschirmpräsentation einrichten: Folien auf Anzeige 2 (oder
## Automatisch), erneuter Probelauf. Falle: Duplizieren (Folien auf beiden, keine Referentenansicht, Monitor auf
## 1280 × 800 = Bronze). Fangfrage: Beamer defekt. Fehlerbild: per-praesentation-anzeige. Koordinaten: Werkstatt-PC WB2.
const FRAGEN_634 := [
	{"id": "was", "frage": "Was passiert, wenn Sie die Präsentation starten?",
		"antwort": "Auf meinem Bildschirm laufen die Folien groß. Und an der Wand sieht man meine Notizen mit den Einkaufspreisen. Peinlich!",
		"notiz": "Folien auf Monitor, Referentenansicht auf dem Beamer."},
	{"id": "notizen", "frage": "Brauchen Sie die Notizen beim Vortrag?",
		"antwort": "Unbedingt, da stehen meine Stichpunkte und die Zeit. Nur die Kunden sollen sie nicht sehen.",
		"notiz": "Referentenansicht soll bleiben, aber auf dem Monitor."},
	{"id": "wann", "frage": "Wann ist der Vortrag?",
		"antwort": "Morgen um zehn, die Landwirte aus dem Ort. Deshalb übe ich heute.",
		"notiz": "Vortrag morgen, heute Probelauf."},
	# Fangfrage
	{"id": "beamer", "falle": true, "frage": "Der Beamer ist wohl defekt, ich besorge einen anderen.",
		"antwort": "Der zeigt doch ein gestochen scharfes Bild – nur eben das falsche.",
		"notiz": "Falle: Beamer funktioniert."},
]

const ZEILEN_634 := [
	{"id": "fa", "text": "Auftrag: Beamer zeigt beim Vortrag die Referentenansicht statt der Folien"},
	{"id": "befund", "text": "Befund: Desktop erweitert, Präsentation zeigt Folien auf Anzeige 1 (Monitor)"},
	{"id": "beamer", "text": "Beamer als defekt getauscht"},
	{"id": "inst", "text": "KronOffice Präsentation: Folien auf Anzeige 2 (Beamer), Desktop bleibt erweitert"},
	{"id": "test1", "text": "Test: Probelauf – Folien an der Wand, Referentenansicht am Monitor"},
	{"id": "kunde", "text": "Meister informiert: Einstellung in der Präsentation, nicht am Beamer"},
]

var modus := "erweitern"
var folien := 1
var befund_probe := false
var befund_anzeige := false
var befund_praes := false
var test_ok := false


func _init() -> void:
	last_line = "Ich übe gerade meinen Vortrag für morgen – und an der Wand stehen meine Notizen statt der Folien. Kannst du das richten?"


func auftrag_id() -> String:
	return "6.34"


func titel() -> String:
	return "Auftrag 6.34: „Beim Kundenvortrag sieht der Beamer meine Notizen“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_634


func ticket_zeilen() -> Array:
	return ZEILEN_634


func ticket_nr() -> String:
	return "#20261225-634"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hält morgen einen Vortrag für Kunden aus dem Ort.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Einstellungen > System > Anzeige", anzeige], ["KronOffice Präsentation > Bildschirmpräsentation einrichten", praesentation]]


## Was sehen die Zuschauer an der Wand?
func wand() -> String:
	if modus == "duplizieren":
		return "folien"
	if modus == "nur_pc":
		return "nichts"
	if folien == 2 or folien == 0:
		return "folien"
	return "notizen"


func anzeige() -> void:
	Game.add_time(15, "sicht")
	if not befund_anzeige:
		befund_anzeige = true
		log_event("Anzeige: erweitert, Beamer = Anzeige 2")
	var namen := {"nur_pc": "Nur PC-Bildschirm", "duplizieren": "Duplizieren", "erweitern": "Erweitern"}
	var t := "System > Anzeige\n\n[1] Kronwerk 27\" (Hauptanzeige) %s\n[2] Beamer KP-400, 1280 × 800\n\nMehrere Bildschirme: %s" % ["1280 × 800" if modus == "duplizieren" else "2560 × 1440", namen[modus]]
	var opts: Array = []
	for m in ["erweitern", "duplizieren", "nur_pc"]:
		if m != modus:
			opts.append(["Mehrere Bildschirme: %s" % namen[m], _modus.bind(m)])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Einstellungen")


func _modus(m: String) -> void:
	Game.add_time(10, "sicht")
	modus = m
	test_ok = false
	log_event("Anzeige: %s" % m)
	anzeige()


func praesentation() -> void:
	Game.add_time(15, "sicht")
	if not befund_praes:
		befund_praes = true
		log_event("Präsentation: Folien auf Anzeige %d" % folien)
	var namen := ["Automatisch", "Anzeige 1 (Kronwerk 27\")", "Anzeige 2 (Beamer KP-400)"]
	var t := "Bildschirmpräsentation einrichten\n\nFolien zeigen auf: %s\nReferentenansicht verwenden: Ja (auf dem anderen Bildschirm)" % namen[folien]
	var opts: Array = []
	for i in 3:
		if i != folien:
			opts.append(["Folien zeigen auf: %s" % namen[i], _folien.bind(i)])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "KronOffice Präsentation")


func _folien(i: int) -> void:
	Game.add_time(10, "sicht")
	folien = i
	test_ok = false
	log_event("Folien auf %s" % ["Automatisch", "Anzeige 1", "Anzeige 2"][i])
	praesentation()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Probelauf: Präsentation starten (F5), Wand und Monitor ansehen", probelauf])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func probelauf() -> void:
	Game.add_time(60, "sicht")
	match wand():
		"notizen":
			last_line = "Wand: Referentenansicht mit „Einkauf 412 €, Marge…“. Monitor: die Folie groß. Genau verkehrt herum."
			if not befund_probe:
				befund_probe = true
				log_event("Probelauf: Notizen an der Wand")
		"nichts":
			last_line = "Die Wand bleibt dunkel, der Beamer meldet „Kein Signal“."
		_:
			if modus == "duplizieren":
				last_line = "Wand: Folien. Monitor: dieselben Folien, unscharf in 1280 × 800 – und meine Notizen sind weg."
			else:
				last_line = "Wand: Folien. Monitor: Referentenansicht mit Notizen, nächster Folie und Uhr. So ist es richtig."
				if _behoben() and not test_ok:
					test_ok = true
					log_event("Probelauf: Folien an der Wand, Notizen am Monitor")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Einstellung in der Präsentation)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also liegt es an der Präsentation, nicht am Beamer. Dann kann morgen nichts mehr schiefgehen."
	log_event("Meister informiert (Folienbildschirm)")
	talk_customer()


func _behoben() -> bool:
	return modus == "erweitern" and folien != 1


func _ursache_bekannt() -> bool:
	return befund_probe and befund_anzeige and befund_praes


func admin_ziel() -> String:
	if not befund_probe:
		return "Gespräch: Probelauf"
	if not befund_anzeige:
		return "Werkstatt-PC: Einstellungen > Anzeige"
	if not befund_praes:
		return "KronOffice Präsentation > Bildschirmpräsentation einrichten"
	if not _behoben():
		return "Folien auf den Beamer, Desktop erweitert lassen"
	if not test_ok:
		return "Gespräch: erneuter Probelauf"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_praes:
		return "Zwei Bildschirme, zwei Ansichten. Wer entscheidet, wo die Folien laufen – Fenster OS oder die Präsentation?"
	return "Desktop erweitert lassen (sonst keine Referentenansicht), in der Präsentation die Folien auf den Beamer legen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"beamer":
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
	var bronze: bool = wand() == "folien"
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("notizen") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Folien an der Wand"],
		[_behoben(), "Desktop erweitert, Folien auf dem Beamer, Referentenansicht am Monitor"],
		[test_ok, "Funktionstest: Probelauf"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Probelauf, Anzeige und Präsentationseinstellung belegt"],
		[asked.has("notizen"), "Bedarf an der Referentenansicht geklärt"],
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
	var s := "Fragen: was passiert (Notizen an der Wand), Notizen nötig (ja), wann (morgen). Beamer ist nicht defekt. "
	s += "Probelauf, Anzeige (erweitert, Beamer = Anzeige 2), Präsentation einrichten: Folien auf Anzeige 2. "
	s += "Nicht duplizieren (keine Referentenansicht, Monitor unscharf). Erneuter Probelauf, Ticket, Meister informieren."
	return s
