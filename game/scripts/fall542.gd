class_name Fall542
extends FallAdmin
## Auftrag 5.42: „Empfang komplett ohne Netz – seit dem kleinen Switch unter dem Tisch“ – Für den neuen
## Etikettendrucker am Empfang hat Jonas einen kleinen verwalteten Switch aus seiner Bastelkiste unter den Tisch gestellt
## und an Dose E-1 (Gi0/7) gehängt. Der Mini-Switch sendet Spanning-Tree-BPDUs; BPDU Guard (seit 5.41 am Port) hat Gi0/7
## sofort in den Zustand err-disabled gesetzt. Dose E-2 (Gi0/8) ist frei, aber abgeschaltet.
## Methode: Switch-Konsole über den Werkstatt-PC: `show interfaces status` (Gi0/7 err-disabled), `show logging`
## (SPANTREE-2-BLOCK_BPDUGUARD, PM-4-ERR_DISABLE), im Gespräch den Mini-Switch abbauen, PC an E-1, Drucker an E-2,
## Gi0/8 `no shutdown`, Gi0/7 `shutdown` / `no shutdown`, write memory; Test im Gespräch. Falle: BPDU Guard an Gi0/7
## abschalten und den Mini-Switch lassen (Bronze, −10); Port reaktivieren, solange der Mini-Switch hängt (sofort wieder
## err-disabled). Fangfrage: Switch-Port defekt, anderen Port nehmen. Fehlerbild: net-bpduguard-errdisable.
## Koordinaten: Werkstatt-PC auf Werkbank 2 (Konsole), Empfang im Gespräch.
const FRAGEN_542 := [
	{"id": "was", "frage": "Was geht am Empfang nicht mehr?",
		"antwort": "Gar nichts. Der PC hat kein Netz, der neue Etikettendrucker auch nicht. Das Netzwerksymbol hat ein Weltkugel-Zeichen mit Verbot.",
		"notiz": "PC und Drucker am Empfang ohne Netz."},
	{"id": "seit", "frage": "Seit wann? Wurde am Empfang etwas umgebaut?",
		"antwort": "Seit heute früh. Jonas hat den Etikettendrucker angeschlossen und dafür so einen kleinen Switch druntergestellt, weil nur ein Kabel im Tisch liegt.",
		"notiz": "Mini-Switch unter dem Empfangstisch, seit heute früh."},
	{"id": "dosen", "frage": "Wie viele Netzwerkdosen gibt es am Empfang?",
		"antwort": "Zwei, E-1 und E-2. Die zweite war nie belegt, das Kabel reicht aber nur zur ersten.",
		"notiz": "E-2 frei (Gi0/8), längeres Patchkabel nötig."},
	# Fangfrage
	{"id": "port", "falle": true, "frage": "Der Switch-Port ist wohl kaputt. Ich stecke den Empfang auf einen anderen Port.",
		"antwort": "Gestern ging der Port noch. Und morgen ist der andere dann auch kaputt?",
		"notiz": "Falle: Port ist nicht defekt, sondern abgeschaltet."},
]

const ZEILEN_542 := [
	{"id": "fa", "text": "Auftrag: Empfang (PC und Etikettendrucker) ohne Netz"},
	{"id": "befund", "text": "Befund: Gi0/7 err-disabled durch BPDU Guard, BPDUs vom Mini-Switch unter dem Empfangstisch"},
	{"id": "port", "text": "Switch-Port Gi0/7 als defekt gemeldet, Empfang auf anderen Port gelegt"},
	{"id": "inst", "text": "Mini-Switch abgebaut, PC an E-1, Drucker an E-2 (Gi0/8 aktiviert), Gi0/7 reaktiviert, gespeichert"},
	{"id": "test1", "text": "Test: Empfangs-PC im Netz, Testetikett gedruckt"},
	{"id": "kunde", "text": "Meister informiert: keine Fremd-Switches, BPDU Guard bleibt an"},
]

var mini_dran := true
var drucker_e2 := false
var gi7_err := true
var gi8_aktiv := false
var bpdu_aus := false
var gespeichert := false
var aenderung := false
var befund_status := false
var befund_log := false
var test_ok := false


func _init() -> void:
	last_line = "Am Empfang geht gar nichts mehr – kein Netz, auch der neue Etikettendrucker nicht. Jonas hat heute früh was umgebaut. Schau bitte."


func auftrag_id() -> String:
	return "5.42"


func titel() -> String:
	return "Auftrag 5.42: „Empfang komplett ohne Netz – seit dem kleinen Switch unter dem Tisch“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_542


func ticket_zeilen() -> Array:
	return ZEILEN_542


func ticket_nr() -> String:
	return "#20261225-542"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder betreut auch den Empfang vorne im Laden.", "farbe": Color(0.25, 0.35, 0.3)}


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


func _gi7_up() -> bool:
	return not gi7_err


func pc_online() -> bool:
	return _gi7_up()


func drucker_online() -> bool:
	if drucker_e2:
		return gi8_aktiv
	return _gi7_up() and mini_dran


func _pruefen_bpdu() -> void:
	# Hängt der Mini-Switch mit BPDU Guard an Gi0/7, geht der Port sofort wieder in err-disabled.
	if mini_dran and not bpdu_aus and not gi7_err:
		gi7_err = true
		log_event("Gi0/7 sofort wieder err-disabled (Mini-Switch hängt noch)")


func switch_konsole() -> void:
	Game.add_time(15, "netz")
	if not befund_status and gi7_err:
		befund_status = true
		log_event("show interfaces status: Gi0/7 err-disabled")
	var t := "NetLine 24G · Konsole\n\nNetLine# show interfaces status\nPort    Name              Status        Vlan\nGi0/5   WB2-Werkstatt-PC  connected     20\nGi0/7   Empfang-E1        %s 20\nGi0/8   Empfang-E2        %s 20\n" % ["err-disabled " if gi7_err else ("connected    "), ("connected    " if drucker_e2 else "notconnect   ") if gi8_aktiv else "disabled     "]
	if aenderung and not gespeichert:
		t += "\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show logging", _logging])
	opts.append(["interface Gi0/7: shutdown, no shutdown", _reaktivieren])
	if not gi8_aktiv:
		opts.append(["interface Gi0/8: no shutdown", _gi8])
	if not bpdu_aus:
		opts.append(["interface Gi0/7: no spanning-tree bpduguard enable", _bpdu_aus])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Switch-Konsole")


func _logging() -> void:
	Game.add_time(10, "netz")
	var t := "NetLine# show logging\n\nDec 25 07:41:12: %LINK-3-UPDOWN: Interface Gi0/7, changed state to up\nDec 25 07:41:13: %SPANTREE-2-BLOCK_BPDUGUARD: Received BPDU on port Gi0/7 with BPDU Guard enabled. Disabling port.\nDec 25 07:41:13: %PM-4-ERR_DISABLE: bpduguard error detected on Gi0/7, putting Gi0/7 in err-disable state"
	if not befund_log:
		befund_log = true
		log_event("show logging: BPDU Guard an Gi0/7")
	Game.hud.show_dialog("Werkstatt-PC", t, [["Zurück", switch_konsole]], "", "Switch-Konsole")


func _reaktivieren() -> void:
	Game.add_time(15, "netz")
	gi7_err = false
	test_ok = false
	log_event("Gi0/7 shutdown / no shutdown")
	_pruefen_bpdu()
	switch_konsole()


func _gi8() -> void:
	Game.add_time(10, "netz")
	gi8_aktiv = true
	aenderung = true
	gespeichert = false
	test_ok = false
	log_event("Gi0/8 no shutdown")
	switch_konsole()


func _bpdu_aus() -> void:
	Game.add_time(10, "netz")
	bpdu_aus = true
	aenderung = true
	gespeichert = false
	test_ok = false
	malus.append([-10, "BPDU Guard abgeschaltet und Fremd-Switch gelassen – eine Schleife am Empfang legt das Netz lahm."])
	log_event("BPDU Guard an Gi0/7 aus (Falle)")
	switch_konsole()


func _speichern() -> void:
	Game.add_time(10, "netz")
	gespeichert = true
	log_event("Switch: write memory")
	switch_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Am Empfang: PC-Netz und Testetikett prüfen", empfang_test])
	if mini_dran:
		opts.append(["Am Empfang: Mini-Switch abbauen, PC an E-1, Drucker mit neuem Kabel an E-2", umbauen])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func empfang_test() -> void:
	Game.add_time(60, "netz")
	var a := "PC: Netz da, Warenwirtschaft läuft." if pc_online() else "PC: kein Netz."
	var b := "Etikettendrucker: Testetikett kommt." if drucker_online() else "Etikettendrucker: „Keine Verbindung zum Drucker“."
	last_line = a + " " + b
	if _behoben() and not test_ok:
		test_ok = true
		log_event("Empfang: PC und Drucker im Netz")
	talk_customer()


func umbauen() -> void:
	Game.add_time(180, "schrauben")
	mini_dran = false
	drucker_e2 = true
	test_ok = false
	last_line = "Mini-Switch ist weg. PC hängt an E-1, der Drucker mit einem neuen 5-m-Kabel an E-2."
	log_event("Mini-Switch abgebaut, Drucker an E-2")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (keine Fremd-Switches)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Kein Bastel-Switch mehr ans Netz, lieber die zweite Dose. Das kriegt Jonas schriftlich."
	log_event("Meister informiert (Fremd-Switch)")
	talk_customer()


func _behoben() -> bool:
	return not mini_dran and drucker_e2 and gi8_aktiv and not gi7_err and not bpdu_aus


func _ursache_bekannt() -> bool:
	return befund_status and befund_log and asked.has("seit")


func admin_ziel() -> String:
	if not befund_status:
		return "Werkstatt-PC, Switch-Konsole: show interfaces status"
	if not befund_log:
		return "Switch-Konsole: show logging"
	if mini_dran:
		return "Gespräch: Mini-Switch abbauen, Drucker an E-2"
	if not gi8_aktiv:
		return "Switch-Konsole: Gi0/8 no shutdown"
	if gi7_err:
		return "Switch-Konsole: Gi0/7 shutdown, no shutdown"
	if not gespeichert:
		return "Switch-Konsole: write memory"
	if not test_ok:
		return "Gespräch: Empfang testen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_log:
		return "Warum hat der Switch den Port abgeschaltet? Das Protokoll sagt es – und unter dem Empfangstisch steht die Antwort."
	return "Erst den Auslöser entfernen, dann den Port reaktivieren. BPDU Guard bleibt an; für den Drucker gibt es Dose E-2."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"port":
			return false
		"inst":
			return _behoben() and gespeichert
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
	var bronze: bool = pc_online() and drucker_online()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and gespeichert and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Empfang wieder im Netz"],
		[_behoben(), "Mini-Switch weg, Drucker an E-2, BPDU Guard bleibt an"],
		[test_ok, "Funktionstest: PC und Testetikett"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: err-disabled und BPDU-Guard-Meldung belegt, Auslöser erfragt"],
		[gespeichert, "Switch-Konfiguration gespeichert"],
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
	var s := "Fragen: was geht nicht (PC und Drucker), seit wann (Mini-Switch unter dem Tisch), Dosen (E-2 frei). Port ist nicht defekt. "
	s += "Switch: show interfaces status (Gi0/7 err-disabled), show logging (BPDU Guard). Mini-Switch abbauen, PC an E-1, Drucker an E-2. "
	s += "Gi0/8 no shutdown, Gi0/7 shutdown / no shutdown, write memory. BPDU Guard nicht abschalten. Test am Empfang, Ticket, Meister informieren."
	return s
