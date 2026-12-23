class_name Fall612
extends FallAdmin
## Auftrag 6.12: „Bildschirm dunkel, aber der PC läuft“ – interner Auftrag: Der Monitor an Werkbank 2 bleibt seit
## heute früh schwarz, obwohl der Werkstatt-PC läuft (Windows-Ton kommt, Betriebs-LED des Monitors leuchtet blau =
## Signal erkannt). Ursache: Hintergrundbeleuchtung des Panels ausgefallen. Methode: LED deuten, Taschenlampe schräg
## ans Panel halten (Bild schwach erkennbar), Kabel ab, Monitor gegen das Ersatzgerät tauschen, Kabel wieder an,
## Bild prüfen, Altgerät zur Garantie (RMA). Falle: Grafiktreiber neu installieren lassen, Bildkabel auf Verdacht
## tauschen. Fehlerbild: peri-backlight. Koordinaten: MonitorTausch an Werkbank 2, PC auf deren Stellplatz.

const FRAGEN_612 := [
	{"id": "was", "frage": "Was genau ist mit dem Bildschirm?",
		"antwort": "Schwarz. Der PC läuft aber, ich hör den Anmeldeton. Und unten am Monitor leuchtet das Lämpchen blau.",
		"notiz": "PC läuft (Ton), Monitor-LED blau = Signal kommt an. Bild selbst nicht sichtbar."},
	{"id": "vorher", "frage": "War vorher etwas auffällig?",
		"antwort": "Gestern hat er beim Einschalten ein paarmal kurz geflackert und war dann wieder normal.",
		"notiz": "Flackern beim Einschalten vorab: typisch für eine sterbende Hintergrundbeleuchtung."},
	{"id": "ersatz", "frage": "Haben wir einen Ersatzmonitor da?",
		"antwort": "Ja, im Karton vor der Werkbank steht das gleiche Modell. Das alte Ding hat noch Garantie.",
		"notiz": "Ersatzmonitor gleichen Modells im Karton, Altgerät mit Garantie: RMA."},
	# Fangfrage
	{"id": "treiber", "falle": true, "frage": "Soll ich zuerst den Grafiktreiber neu installieren?",
		"antwort": "Am Bildschirm, den man nicht sieht? Na, wenn du meinst …",
		"notiz": "Falle: Die LED meldet ein Signal, der PC liefert also Bild. Ein Treiber hilft nicht."},
]

const ZEILEN_612 := [
	{"id": "fa", "text": "Meldung: Monitor an Werkbank 2 schwarz, PC läuft"},
	{"id": "befund", "text": "Befund: Betriebs-LED blau (Signal da), Bild mit Taschenlampe schwach sichtbar = Hintergrundbeleuchtung defekt"},
	{"id": "kabel", "text": "Bildkabel getauscht, danach Bild wieder da"},
	{"id": "inst", "text": "Monitor gegen Ersatzgerät gleichen Modells getauscht, Kaltgeräte- und DP-Kabel wieder angeschlossen"},
	{"id": "test1", "text": "Test: Desktop am Ersatzmonitor hell und scharf"},
	{"id": "kunde", "text": "Meister informiert: Altgerät zur Garantieabwicklung (RMA), Seriennummer notiert"},
]

var tausch: MonitorTausch
var led_gesehen := false
var lampe_bild := false
var getauscht := false
var test_ok := false


func _init() -> void:
	last_line = "Moin! Der Monitor an Werkbank 2 ist seit heute früh schwarz. Der PC läuft aber – kannst du mal schauen?"


func auftrag_id() -> String:
	return "6.12"


func titel() -> String:
	return "Auftrag 6.12: „Bildschirm dunkel, aber der PC läuft“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_612


func ticket_zeilen() -> Array:
	return ZEILEN_612


func ticket_nr() -> String:
	return "#20261222-612"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der Monitor an Werkbank 2 bleibt dunkel.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


func domaene_bauen() -> Kundendomaene:
	return null


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	super(pc, c13)
	ad_geoeffnet_flag = true
	var b: Workbench = Game.benches[1]
	b.monitor.licht_defekt = true
	tausch = MonitorTausch.new().baue(b)


func _monitor() -> Monitor:
	return Game.benches[1].monitor


func _exit_tree() -> void:
	super()
	var m := _monitor()
	if m:
		m.licht_defekt = false
		m.beleuchtet = false
	if is_instance_valid(tausch):
		tausch.queue_free()


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir! Ersatzgerät steht im Karton vor der Werkbank, eine Taschenlampe liegt auf der Matte."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Monitor an Werkbank 2, Nahansicht [F]." % ticket_nr())


## Dunkler Monitor: nicht hinsetzen, sondern Zustand melden; nach dem Tausch zählt das Hinsetzen als Bildtest.
func on_monitor_click(m) -> void:
	if m == _monitor() and m.licht_defekt and m.has_power():
		Game.msg("%s: fast schwarz. Betriebs-LED leuchtet %s." % [m.model_name, "blau" if m._led_blau() else "orange"])
		monitor_dunkel_gesehen(m)
		return
	if m == _monitor() and getauscht and m.shows_desktop() and not test_ok:
		test_ok = true
		log_event("Test: Desktop am Ersatzmonitor hell und scharf")
	super(m)


func monitor_dunkel_gesehen(m) -> void:
	if m == _monitor() and m._led_blau() and not led_gesehen:
		led_gesehen = true
		log_event("Monitor fast schwarz, Betriebs-LED blau (Signal erkannt)")


func taschenlampe(bild: bool) -> void:
	if bild and not lampe_bild and not getauscht:
		lampe_bild = true
		log_event("Taschenlampe: Desktop schwach erkennbar – Panel arbeitet, Hintergrundbeleuchtung aus")


func monitor_getauscht() -> void:
	getauscht = true
	test_ok = false


func _behoben() -> bool:
	var m := _monitor()
	return getauscht and not m.licht_defekt and m.has_power() and m.shows_desktop()


func _ursache_bekannt() -> bool:
	return lampe_bild


func informieren_text() -> String:
	return "Meister informieren (Garantie/RMA)"


func inform() -> void:
	informed = true
	add_time(40)
	last_line = "Hintergrundbeleuchtung, alles klar. Ich melde das Gerät beim Händler an, Seriennummer hast du ja notiert."
	log_event("Meister informiert (Hintergrundbeleuchtung, RMA)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was ist mit dem Bildschirm?"
	if not getauscht:
		if not lampe_bild:
			return "Monitor an Werkbank 2 ansehen: LED deuten, Taschenlampe schräg ans Panel halten."
		if tausch.kabel_dran() > 0:
			return "Monitor schwenken [R], Kaltgerätekabel und DP-Kabel abziehen."
		return "Karton vor der Werkbank [E]: Monitor gegen das Ersatzgerät tauschen."
	if not _behoben():
		return "Kaltgerätekabel und DP-Kabel am Ersatzmonitor wieder anstecken."
	if not test_ok:
		return "Bild prüfen: am Monitor [E]."
	return "Ticket [N], Meister informieren, Rückmeldung."


func admin_tipp() -> String:
	if not lampe_bild and not getauscht:
		return "Blaue LED heißt: Der Monitor bekommt ein Signal. Mit der Taschenlampe schräg aufs Panel leuchten – sieht man ein schwaches Bild?"
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return lampe_bild and led_gesehen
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
	var bronze: bool = _behoben()
	var silver: bool = bronze and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and lampe_bild and led_gesehen and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Ersatzmonitor angeschlossen, Bild da"],
		[test_ok, "Funktionstest: Desktop am Ersatzmonitor geprüft"],
		[doc_core, "Ticket: Meldung, Tausch und Test dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[lampe_bild and led_gesehen and doc.get("befund", false), "Sonderleistung: Hintergrundbeleuchtung vor dem Tausch belegt (LED, Taschenlampe)"],
		[informed, "Meister informiert (Garantie/RMA)"],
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
	var s := "Fragen stellen: PC läuft (Ton), Monitor-LED blau, gestern Flackern. Nicht auf Verdacht Treiber oder Kabel tauschen. "
	s += "Monitor ansehen [F]: fast schwarz, LED blau = Signal kommt an. Taschenlampe schräg ans Panel: Der Desktop ist schwach zu sehen – das LCD arbeitet, die Hintergrundbeleuchtung ist ausgefallen. "
	s += "Monitor schwenken [R], Kaltgeräte- und DP-Kabel abziehen, am Karton gegen das Ersatzgerät tauschen, Kabel wieder anstecken, Bild prüfen. "
	s += "Meister informieren: Altgerät zur Garantie (RMA), Seriennummer notiert. Ticket, Rückmeldung."
	return s
