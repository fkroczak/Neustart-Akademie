class_name Fall522
extends FallAdmin
## Auftrag 5.22: „Neuer Access Point im Lager bleibt dunkel“ – Der neue WLAN-Access-Point (PoE+, IEEE 802.3at Klasse 4,
## der Switch reserviert 30,0 W) hängt an Switch-Port 21. Das PoE-Budget des NetLine 24G (110 W) ist durch vier Kameras
## (Klasse 0, je 15,4 W reserviert) und vier Telefone (Klasse 2, je 7,0 W) fast ausgeschöpft: frei 20,4 W, der Port meldet
## „power denied“. Eine der Kameras ist die vergessene Testkamera vom Sommer (Port 20). Methode: Switch-Konsole am Stehpult
## (`werkstatt_pc_optionen()`): `show power inline` (Budget, denied), `show logging` (ILPOWER: insufficient power), Port 20
## `power inline never`, `write memory`, AP startet (zwei Minuten), WLAN-Test im Lager. Fallen: ein Telefon abschalten
## (reicht nicht, Telefon tot), Hofkamera abschalten (Einbruchschutz), neuer Switch (Fangfrage). Fehlerbild: netz-poe-budget.
## Koordinaten: Switch im Serverschrank, Konsole am Werkstatt-PC (Stehpult).

const BUDGET := 110.0
const AP_PORT := 21
const AP_W := 30.0
const AP_START_SEK := 120.0
## Port -> [Gerät, Klasse, reserviert W, verbraucht W]
const GERAETE := {
	13: ["Telefon Tresen", 2, 7.0, 3.9],
	14: ["Telefon Büro", 2, 7.0, 4.1],
	15: ["Telefon Werkstatt", 2, 7.0, 3.8],
	16: ["Telefon Lager", 2, 7.0, 3.6],
	17: ["Kamera Hof (Einbruch)", 0, 15.4, 6.2],
	18: ["Kamera Tor", 0, 15.4, 6.0],
	19: ["Kamera Lager", 0, 15.4, 5.9],
	20: ["Testkamera Regal", 0, 15.4, 5.7],
}

const FRAGEN_522 := [
	{"id": "was", "frage": "Was ist mit dem neuen Access Point?",
		"antwort": "Der Elektriker hat ihn heute früh im Lager an die Decke geschraubt und das Kabel gesteckt. Keine einzige LED geht an.",
		"notiz": "AP komplett dunkel: kein Strom über PoE."},
	{"id": "port", "frage": "Woran hängt er, und was braucht er?",
		"antwort": "Dose Lager-2, die geht auf Switch-Port 21. Laut Datenblatt PoE+, 802.3at.",
		"notiz": "AP an Port 21, PoE+ (Klasse 4, bis 30 W reserviert)."},
	{"id": "kamera", "frage": "Was hängt sonst noch mit PoE am Switch?",
		"antwort": "Die vier Telefone, die Kameras an Hof, Tor und Lager – und die Testkamera vom Sommer am Regal. Die braucht eigentlich keiner mehr.",
		"notiz": "Testkamera Port 20 ist überflüssig – Kandidat zum Abschalten."},
	# Fangfrage
	{"id": "switch", "falle": true, "frage": "Der Switch ist zu klein, wir brauchen einen größeren.",
		"antwort": "Für einen einzigen Access Point einen neuen Switch? Das muss doch anders gehen.",
		"notiz": "Falle: Erst das Budget prüfen – es wird verschwendet."},
]

const ZEILEN_522 := [
	{"id": "fa", "text": "Auftrag: neuer Access Point Lager (Switch-Port 21) ohne Strom"},
	{"id": "befund", "text": "Befund: show power inline – Budget 110 W, frei 20,4 W, Port 21 power denied (benötigt 30 W)"},
	{"id": "defekt", "text": "Access Point defekt, Rücksendung an den Lieferanten"},
	{"id": "inst", "text": "Port 20 (Testkamera, nicht mehr benötigt): power inline never, write memory"},
	{"id": "test1", "text": "Test: Access Point gestartet (30,0 W), WLAN im Lager mit voller Signalstärke"},
	{"id": "kunde", "text": "Meister informiert: PoE-Budget fast voll, Kamera-Klassen prüfen, Testkamera abbauen"},
]

var aus: Dictionary = {}           ## Port -> true: power inline never (laufend)
var gespeichert: Dictionary = {}
var an_seit := -1.0                ## Spielzeit, ab der der AP Strom hat
var befund_poe := false
var befund_log := false
var wlan_ok := false
var telefon_falle := false
var hof_falle := false


func _init() -> void:
	last_line = "Der neue Access Point im Lager bleibt komplett dunkel. Der Elektriker sagt, das Kabel ist in Ordnung. Schau mal bitte."


func auftrag_id() -> String:
	return "5.22"


func titel() -> String:
	return "Auftrag 5.22: „Neuer Access Point im Lager bleibt dunkel“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_522


func ticket_zeilen() -> Array:
	return ZEILEN_522


func ticket_nr() -> String:
	return "#20261224-522"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder will WLAN für die Scanner im Lager.", "farbe": Color(0.25, 0.35, 0.3)}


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



func reserviert() -> float:
	var w := 0.0
	for n in GERAETE:
		if not aus.has(n):
			w += float(GERAETE[n][2])
	return w


func frei() -> float:
	return BUDGET - reserviert()


func ap_hat_strom() -> bool:
	return frei() >= AP_W


func _pruefen() -> void:
	if ap_hat_strom():
		if an_seit < 0:
			an_seit = game_time
			log_event("Switch: Port 21 power on, Access Point bekommt 30,0 W")
	else:
		an_seit = -1.0


func ap_bereit() -> bool:
	return an_seit >= 0 and game_time - an_seit >= AP_START_SEK


func werkstatt_pc_optionen() -> Array:
	return [["Switch-Konsole (NetLine 24G)", switch_konsole]]


func _power_text() -> String:
	var t := "NetLine# show power inline\nAvailable:%.1f(w)  Used:%.1f(w)  Remaining:%.1f(w)\n\n" % [BUDGET, reserviert() + (AP_W if ap_hat_strom() else 0.0), frei() - (AP_W if ap_hat_strom() else 0.0)]
	t += "Interface Admin  Oper       Power  Device                 Class  Max\n                           (Watts)\n--------- ------ ---------- ------ ---------------------- ----- ----\n"
	for n in GERAETE:
		var g: Array = GERAETE[n]
		if aus.has(n):
			t += "Gi0/%-5d off    off        0.0    n/a                    n/a   30.0\n" % n
		else:
			t += "Gi0/%-5d auto   on         %-6.1f %-22s %-5d 30.0\n" % [n, float(g[2]), str(g[0]), int(g[1])]
	if ap_hat_strom():
		t += "Gi0/%-5d auto   on         %-6.1f %-22s %-5d 30.0\n" % [AP_PORT, AP_W, "AP Lager (802.3at)", 4]
	else:
		t += "Gi0/%-5d auto   denied     0.0    Ieee PD                4     30.0\n" % AP_PORT
	return t


func switch_konsole() -> void:
	Game.add_time(60, "netz")
	_pruefen()
	var t := "NetLine 24G · PoE+ · Konsole 115200 Baud\n\n" + _power_text()
	if not ap_hat_strom() and not befund_poe:
		befund_poe = true
		log_event("show power inline: Budget 110 W, frei %.1f W, Port 21 denied" % frei())
	if aus != gespeichert:
		t += "\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show logging", _logging])
	for n in [20, 17, 16]:
		if not aus.has(n):
			opts.append(["Port %d (%s): power inline never" % [n, GERAETE[n][0]], _aus.bind(n)])
	for n in aus:
		opts.append(["Port %d: power inline auto" % n, _an.bind(n)])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Switch-Konsole", t, opts, "", "Werkstatt-PC")


func _logging() -> void:
	Game.add_time(30, "netz")
	var t := "NetLine# show logging | include ILPOWER\n"
	t += "Dec 24 07:12:40: %ILPOWER-7-DETECT: Interface Gi0/21: Power Device detected: IEEE PD\n"
	t += "Dec 24 07:12:41: %ILPOWER-5-POWER_DENY: Interface Gi0/21: inline power denied. Reason: insufficient power (requested 30.0 W, remaining 20.4 W)\n"
	t += "Jul 08 10:03:11: %ILPOWER-5-POWER_GRANTED: Interface Gi0/20: Power granted (15.4 W, class 0)"
	if ap_hat_strom():
		t += "\nDec 24: %ILPOWER-5-POWER_GRANTED: Interface Gi0/21: Power granted (30.0 W, class 4)"
	if not befund_log:
		befund_log = true
		log_event("show logging: Gi0/21 inline power denied, insufficient power")
	Game.hud.show_dialog("Switch-Konsole", t, [["Zurück", switch_konsole]], "", "Werkstatt-PC")


func _aus(n: int) -> void:
	Game.add_time(30, "netz")
	aus[n] = true
	log_event("Switch: Port %d (%s) power inline never" % [n, GERAETE[n][0]])
	if n == 16 and not telefon_falle:
		telefon_falle = true
		malus.append([-5, "Telefon im Lager abgeschaltet – und das Budget reicht trotzdem nicht."])
	if n == 17 and not hof_falle:
		hof_falle = true
		malus.append([-10, "Einbruchkamera am Hof abgeschaltet."])
	_pruefen()
	switch_konsole()


func _an(n: int) -> void:
	Game.add_time(30, "netz")
	aus.erase(n)
	log_event("Switch: Port %d power inline auto" % n)
	_pruefen()
	switch_konsole()


func _speichern() -> void:
	Game.add_time(20, "netz")
	gespeichert = aus.duplicate()
	log_event("Switch: write memory")
	switch_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Meister: WLAN im Lager testen", wlan_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func wlan_test() -> void:
	Game.add_time(120, "netz")
	_pruefen()
	if not ap_hat_strom():
		last_line = "Im Lager ist nichts. Kein WLAN „Werkstatt-Lager“, und am Access Point leuchtet nichts."
	elif not ap_bereit():
		last_line = "Die LED am Access Point blinkt orange – der startet wohl noch."
	else:
		last_line = "LED leuchtet blau, „Werkstatt-Lager“ ist da, volle Balken am Scanner. Bestandsliste lädt. Super!"
		if not wlan_ok:
			wlan_ok = true
			log_event("WLAN-Test im Lager: verbunden, volle Signalstärke")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (PoE-Budget, Testkamera)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Die Kameras reservieren jeweils 15 Watt und brauchen 6? Gut zu wissen. Die Testkamera bau ich morgen ab."
	log_event("Meister informiert (PoE-Budget, Kamera-Klasse 0)")
	talk_customer()


func _behoben() -> bool:
	return ap_hat_strom() and aus.has(20) and gespeichert.has(20)


func _ursache_bekannt() -> bool:
	return befund_poe and befund_log


func admin_ziel() -> String:
	if not befund_poe:
		return "Stehpult: Switch-Konsole, show power inline."
	if not befund_log:
		return "Switch-Konsole: show logging – warum bekommt Port 21 keinen Strom?"
	if not ap_hat_strom():
		return "PoE-Budget freimachen: Welches Gerät braucht keiner mehr?"
	if not gespeichert.has(20) or aus != gespeichert:
		return "Switch-Konsole: write memory"
	if not wlan_ok:
		return "Meister: WLAN im Lager testen (Access Point braucht zwei Minuten)."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not ap_hat_strom():
		return "Der Switch vergibt PoE nach Reservierung, nicht nach Verbrauch. Klasse 0 reserviert volle 15,4 W – eine Kamera, die keiner braucht, kostet Budget."
	return "Speichern, dann den Access Point starten lassen und das WLAN im Lager testen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_poe
		"defekt":
			return false
		"inst":
			return aus.has(20) and gespeichert.has(20)
		"test1":
			return wlan_ok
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
	var bronze: bool = ap_hat_strom()
	var silver: bool = _behoben() and wlan_ok and not hof_falle and not telefon_falle and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Access Point im Lager bekommt Strom"],
		[_behoben() and not hof_falle and not telefon_falle, "Budget über die überflüssige Testkamera freigemacht, gespeichert"],
		[wlan_ok, "Funktionstest: WLAN im Lager mit voller Signalstärke"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: PoE-Budget und Protokoll (power denied) belegt"],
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
	var s := "Fragen: was ist mit dem AP, woran hängt er (Port 21, PoE+), was hängt sonst mit PoE dran (Testkamera überflüssig). Kein neuer Switch. "
	s += "Stehpult, Switch-Konsole: show power inline – 110 W, frei 20,4 W, Port 21 denied. show logging: insufficient power (30 W angefordert). "
	s += "Port 20 (Testkamera) power inline never, write memory. AP startet (zwei Minuten). WLAN im Lager testen. Ticket, Meister informieren (Kamera-Klassen)."
	return s
