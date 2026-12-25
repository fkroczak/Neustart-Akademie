class_name Fall545
extends FallAdmin
## Auftrag 5.45: „Lager-PC fliegt jeden Morgen aus dem Netz“ – Am Lager-PC (Switch-Port Gi0/10) läuft seit dem Update
## die Inventursoftware KronStock mit „Geräte suchen per Broadcast“ alle 10 ms. Der Port hat `storm-control broadcast
## level 1.00` mit `storm-control action shutdown`: Beim Start der Software wird er err-disabled. Methode: Switch-Konsole
## über den Werkstatt-PC: `show interfaces status` (err-disabled), `show logging` (%STORM_CONTROL-3-SHUTDOWN), `show
## storm-control Gi0/10` (broadcast 1.00 %, aktuell 38 %), im Gespräch KronStock: Gerätesuche auf Unicast an den
## Inventurserver stellen; dann `shutdown`/`no shutdown`, write memory nicht nötig (Konfiguration unverändert).
## Notlösung: Port nur wieder einschalten (fällt beim nächsten Start wieder aus, kein Gold). Falle: `no storm-control
## broadcast level` (Schutz weg, Bronze, −10). Fangfrage: Netzwerkkarte defekt. Fehlerbild: net-storm-control.
## Koordinaten: Werkstatt-PC WB2 (Konsole), Lager-PC im Gespräch.
const FRAGEN_545 := [
	{"id": "was", "frage": "Wann genau ist der Lager-PC ohne Netz?",
		"antwort": "Morgens, kurz nachdem ich die Inventur-Software starte. Dann geht bis zum Neustart des Switches gar nichts mehr.",
		"notiz": "Ausfall kurz nach dem Start von KronStock."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit dem Update von KronStock am Montag. Da gab es eine neue Funktion „Geräte automatisch finden“.",
		"notiz": "Seit dem KronStock-Update (neue Gerätesuche)."},
	{"id": "server", "frage": "Woher holt KronStock seine Daten?",
		"antwort": "Vom Inventurserver, 10.20.0.40. Die Handscanner melden sich da auch an.",
		"notiz": "Inventurserver 10.20.0.40."},
	# Fangfrage
	{"id": "nic", "falle": true, "frage": "Die Netzwerkkarte spinnt, ich baue eine neue ein.",
		"antwort": "Und warum geht sie dann bis zur Inventur-Software einwandfrei?",
		"notiz": "Falle: Karte ist in Ordnung."},
]

const ZEILEN_545 := [
	{"id": "fa", "text": "Auftrag: Lager-PC verliert morgens das Netz"},
	{"id": "befund", "text": "Befund: Gi0/10 durch Storm Control (Broadcast 1 %) err-disabled, KronStock sucht Geräte per Broadcast"},
	{"id": "nic", "text": "Netzwerkkarte getauscht"},
	{"id": "inst", "text": "KronStock-Gerätesuche auf Unicast an 10.20.0.40, Gi0/10 wieder eingeschaltet, Storm Control bleibt"},
	{"id": "test1", "text": "Test: KronStock neu gestartet, Port bleibt up, Inventur läuft"},
	{"id": "kunde", "text": "Meister informiert: Gerätesuche per Broadcast bleibt aus"},
]

var err := true
var storm := true
var unicast := false
var befund_status := false
var befund_log := false
var befund_storm := false
var befund_app := false
var test_ok := false


func _init() -> void:
	last_line = "Der Lager-PC ist schon wieder ohne Netz, dritter Morgen in Folge. Erst nach einem Switch-Neustart geht es. Kannst du das klären?"


func auftrag_id() -> String:
	return "5.45"


func titel() -> String:
	return "Auftrag 5.45: „Lager-PC fliegt jeden Morgen aus dem Netz“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_545


func ticket_zeilen() -> Array:
	return ZEILEN_545


func ticket_nr() -> String:
	return "#20261225-545"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder macht morgens am Lager-PC die Inventur.", "farbe": Color(0.25, 0.35, 0.3)}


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
	return [["Switch-Konsole (NetLine 24G)", switch_konsole]]


## Broadcast-Anteil an Gi0/10 in Prozent, solange KronStock läuft.
func broadcast_proz() -> float:
	return 0.2 if unicast else 38.0


func switch_konsole() -> void:
	Game.add_time(15, "netz")
	var t := "NetLine 24G · Konsole\n\nNetLine# show interfaces status\nPort    Name            Status        Vlan\nGi0/5   WB2-Werkstatt   connected     20\nGi0/10  Lager-PC        %s  20\nGi0/12  Lager-Scanner   connected     20" % ("err-disabled" if err else "connected   ")
	if err and not befund_status:
		befund_status = true
		log_event("show interfaces status: Gi0/10 err-disabled")
	var opts: Array = []
	opts.append(["show logging", _logging])
	opts.append(["show storm-control Gi0/10", _storm])
	if err:
		opts.append(["interface Gi0/10: shutdown, no shutdown", _einschalten])
	if storm:
		opts.append(["interface Gi0/10: no storm-control broadcast level", _storm_aus])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Switch-Konsole")


func _zurueck(t: String) -> void:
	Game.hud.show_dialog("Werkstatt-PC", t, [["Zurück", switch_konsole]], "", "Switch-Konsole")


func _logging() -> void:
	Game.add_time(10, "netz")
	if not befund_log:
		befund_log = true
		log_event("show logging: STORM_CONTROL-3-SHUTDOWN")
	_zurueck("NetLine# show logging\n\nDec 25 07:31:02: %LINK-3-UPDOWN: Interface Gi0/10, changed state to up\nDec 25 07:34:18: %STORM_CONTROL-3-SHUTDOWN: A packet storm was detected on Gi0/10. The interface has been disabled.\nDec 25 07:34:18: %PM-4-ERR_DISABLE: storm-control error detected on Gi0/10, putting Gi0/10 in err-disable state")


func _storm() -> void:
	Game.add_time(10, "netz")
	var t := "NetLine# show storm-control Gi0/10\n\nInterface  Filter State   Upper     Lower     Current   Action\n---------  -------------  --------  --------  --------  --------\n"
	if storm:
		t += "Gi0/10     %s  1.00%%     1.00%%     %s  shutdown" % ["Blocking     " if err else "Forwarding   ", "0.00%   " if err else "%.2f%%   " % (broadcast_proz() if _laeuft() else 0.1)]
		if not befund_storm:
			befund_storm = true
			log_event("show storm-control: Broadcast 1 %, Aktion shutdown")
	else:
		t += "Gi0/10     inactive       100.00%  100.00%  -         -"
	_zurueck(t)


var _kronstock := false


func _laeuft() -> bool:
	return _kronstock and not err


func _einschalten() -> void:
	Game.add_time(10, "netz")
	err = false
	_kronstock = false
	test_ok = false
	log_event("Gi0/10 shutdown / no shutdown")
	switch_konsole()


func _storm_aus() -> void:
	Game.add_time(10, "netz")
	storm = false
	test_ok = false
	malus.append([-10, "Storm Control an Gi0/10 entfernt – ein Broadcast-Sturm von diesem Port legt jetzt das ganze VLAN 20 lahm."])
	log_event("no storm-control broadcast level (Falle)")
	switch_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Lager-PC: KronStock > Einstellungen > Gerätesuche ansehen", app_einstellungen])
	opts.append(["Lager-PC: KronStock starten, Inventur zehn Minuten laufen lassen", kronstock_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func app_einstellungen() -> void:
	Game.add_time(20, "sicht")
	if not befund_app:
		befund_app = true
		log_event("KronStock: Gerätesuche per Broadcast alle 10 ms")
	var t := "KronStock > Einstellungen > Gerätesuche\n\nModus: %s\nIntervall: %s\nInventurserver: 10.20.0.40" % ["Unicast an Inventurserver" if unicast else "Broadcast (automatisch finden)", "60 s" if unicast else "10 ms"]
	var opts: Array = []
	if not unicast:
		opts.append(["Modus: Unicast an Inventurserver 10.20.0.40, Intervall 60 s", _unicast])
	opts.append(["Zurück", talk_customer])
	Game.hud.show_dialog("Lager-PC", t, opts, "", "KronStock")


func _unicast() -> void:
	Game.add_time(15, "sicht")
	unicast = true
	test_ok = false
	log_event("KronStock: Unicast an 10.20.0.40")
	app_einstellungen()


func kronstock_test() -> void:
	Game.add_time(600, "sicht")
	if err:
		last_line = "KronStock: „Inventurserver nicht erreichbar“. Der Port ist noch abgeschaltet."
	else:
		_kronstock = true
		if storm and broadcast_proz() > 1.0:
			err = true
			_kronstock = false
			last_line = "Nach drei Minuten: „Inventurserver nicht erreichbar“. Der Port ist wieder abgeschaltet."
		elif not storm and not unicast:
			last_line = "Die Inventur läuft. Am Werkstatt-PC ruckelt aber alles, die Switch-LEDs flackern wie verrückt."
		else:
			last_line = "Zehn Minuten Inventur, alle Scanner melden sich, der Port bleibt oben."
			if _behoben() and not test_ok:
				test_ok = true
				log_event("Test: KronStock läuft, Port bleibt up")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Gerätesuche per Broadcast aus)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Die neue Funktion hat also das Netz geflutet. Ich schreibe dem Hersteller, dass das ab Werk nicht so laufen sollte."
	log_event("Meister informiert (Storm Control)")
	talk_customer()


func _behoben() -> bool:
	return not err and storm and unicast


func _ursache_bekannt() -> bool:
	return befund_status and befund_log and befund_app


func admin_ziel() -> String:
	if not befund_status:
		return "Switch-Konsole: show interfaces status"
	if not befund_log:
		return "Switch-Konsole: show logging"
	if not befund_app:
		return "Gespräch: KronStock-Einstellungen ansehen"
	if not unicast:
		return "KronStock: Gerätesuche auf Unicast"
	if err:
		return "Switch-Konsole: Gi0/10 shutdown / no shutdown"
	if not test_ok:
		return "Gespräch: KronStock zehn Minuten laufen lassen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_log:
		return "Der Switch schaltet den Port ab, nicht die Karte. Warum? Das steht im Switch-Protokoll."
	return "Storm Control schützt das Netz – die Ursache ist die Software. Gerätesuche auf Unicast, dann den Port wieder einschalten."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"nic":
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
	var bronze: bool = not err
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and befund_storm and asked.has("server") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Lager-PC hat wieder Netz"],
		[_behoben(), "Broadcast-Suche abgestellt, Storm Control bleibt"],
		[test_ok, "Funktionstest: Inventur zehn Minuten"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: err-disabled, Protokoll und Gerätesuche belegt"],
		[befund_storm and asked.has("server"), "Grenzwert gelesen, Inventurserver erfragt"],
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
	var s := "Fragen: wann (nach dem Start von KronStock), seit wann (Update mit Gerätesuche), Server (10.20.0.40). Netzwerkkarte ist in Ordnung. "
	s += "Switch-Konsole: show interfaces status (Gi0/10 err-disabled), show logging (STORM_CONTROL-3-SHUTDOWN), show storm-control Gi0/10. "
	s += "KronStock: Gerätesuche auf Unicast an 10.20.0.40, dann Gi0/10 shutdown / no shutdown. Storm Control nicht entfernen. Inventur testen, Ticket, Meister informieren."
	return s
