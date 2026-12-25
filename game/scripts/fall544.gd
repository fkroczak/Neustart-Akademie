class_name Fall544
extends FallAdmin
## Auftrag 5.44: „Dose WB3-3: Link-LED leuchtet, aber kein Netz“ – Nach der Paketanalyse letzte Woche steht auf dem
## Switch noch `monitor session 1 source interface Gi0/24 both` mit `destination interface Gi0/11` (Dose WB3-3), und das
## wurde gespeichert. Ein SPAN-Zielport leitet keinen normalen Verkehr weiter: Link ja, DHCP nein (169.254…).
## Sitzung 2 (Gi0/23 = Telefonanlage -> Gi0/16, Mitschnittgerät der Werkstatt) muss bleiben.
## Methode: Test im Gespräch (Link, APIPA), Switch-Konsole über den Werkstatt-PC: `show interfaces status` (Gi0/11
## „monitoring“), `show monitor session all`, `no monitor session 1`, write memory; erneut testen.
## Notlösung: Dose WB3-4 benutzen (Bronze). Falle: `no monitor session all` (Mitschnitt weg, −10). Fangfrage: Dose neu
## auflegen. Fehlerbild: net-span-ziel. Koordinaten: Werkstatt-PC WB2 (Konsole), neuer PC an WB3 im Gespräch.
const FRAGEN_544 := [
	{"id": "was", "frage": "Was genau geht an der Dose nicht?",
		"antwort": "Das Lämpchen an der Netzwerkkarte leuchtet, aber der neue Test-PC bekommt keine Adresse. An der Dose daneben geht es.",
		"notiz": "Link da, keine IP; Nachbardose geht."},
	{"id": "zuletzt", "frage": "Was wurde zuletzt an dieser Dose gemacht?",
		"antwort": "Letzte Woche hatten wir da den Analyse-Laptop dran, für den Mitschnitt vom Server-Uplink. Seitdem steckte da nichts.",
		"notiz": "Paketanalyse an WB3-3 letzte Woche."},
	{"id": "mitschnitt", "frage": "Laufen noch andere Mitschnitte auf dem Switch?",
		"antwort": "Ja, das Mitschnittgerät für die Telefonanlage an Port 16. Das muss bleiben, wegen der Reklamationen.",
		"notiz": "Sitzung zur Telefonanlage (Gi0/16) bleibt."},
	# Fangfrage
	{"id": "dose", "falle": true, "frage": "Die Dose ist bestimmt kaputt, ich lege sie neu auf.",
		"antwort": "Der Kabeltester sagt doch, alle acht Adern sind in Ordnung. Und das Lämpchen leuchtet.",
		"notiz": "Falle: Verkabelung ist in Ordnung."},
]

const ZEILEN_544 := [
	{"id": "fa", "text": "Auftrag: Dose WB3-3 hat Link, aber kein Netz"},
	{"id": "befund", "text": "Befund: Gi0/11 ist Zielport der Spiegelsitzung 1 aus der Paketanalyse (Status monitoring)"},
	{"id": "dose", "text": "Dose WB3-3 neu aufgelegt"},
	{"id": "inst", "text": "monitor session 1 entfernt, Sitzung 2 (Telefonanlage) bleibt, write memory"},
	{"id": "test1", "text": "Test: PC an WB3-3 bekommt Adresse, ping fs01"},
	{"id": "kunde", "text": "Meister informiert: Spiegelsitzungen nach Analysen wieder entfernen"},
]

var sitzung1 := true
var sitzung2 := true
var gespeichert := false
var nachbar := false
var befund_test := false
var befund_status := false
var befund_monitor := false
var test_ok := false


func _init() -> void:
	last_line = "An Werkbank 3 bekommt der Test-PC an Dose drei kein Netz, obwohl die Lampe leuchtet. Schau mal, was da los ist."


func auftrag_id() -> String:
	return "5.44"


func titel() -> String:
	return "Auftrag 5.44: „Dose WB3-3: Link-LED leuchtet, aber kein Netz“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_544


func ticket_zeilen() -> Array:
	return ZEILEN_544


func ticket_nr() -> String:
	return "#20261225-544"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder richtet an Werkbank 3 einen Test-PC ein.", "farbe": Color(0.25, 0.35, 0.3)}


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


## Leitet Gi0/11 normalen Verkehr weiter?
func port_ok() -> bool:
	return not sitzung1


func _ungespeichert() -> bool:
	return (not sitzung1 or not sitzung2) and not gespeichert


func switch_konsole() -> void:
	Game.add_time(15, "netz")
	var t := "NetLine 24G · Konsole\n\nNetLine# show interfaces status\nPort    Name             Status       Vlan\nGi0/9   WB3-1            notconnect   20\nGi0/11  WB3-3            %s   20\nGi0/12  WB3-4            notconnect   20\nGi0/16  Mitschnitt-Tel   %s   20\nGi0/23  Telefonanlage    connected    20\nGi0/24  Uplink-Server    connected    trunk" % ["monitoring" if sitzung1 else "connected ", "monitoring" if sitzung2 else "connected "]
	if sitzung1 and not befund_status:
		befund_status = true
		log_event("show interfaces status: Gi0/11 monitoring")
	if _ungespeichert():
		t += "\n\nHinweis: laufende Konfiguration nicht gespeichert (write memory)."
	var opts: Array = []
	opts.append(["show monitor session all", _monitor])
	if sitzung1:
		opts.append(["no monitor session 1", _weg1])
	if sitzung1 or sitzung2:
		opts.append(["no monitor session all", _alle_weg])
	opts.append(["write memory", _speichern])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC", t, opts, "", "Switch-Konsole")


func _monitor() -> void:
	Game.add_time(10, "netz")
	var t := "NetLine# show monitor session all\n"
	if sitzung1:
		t += "\nSession 1\n---------\nType                : Local Session\nSource Ports        : Both: Gi0/24\nDestination Ports   : Gi0/11\n    Encapsulation   : Native\n    Ingress         : Disabled"
		if not befund_monitor:
			befund_monitor = true
			log_event("show monitor: Sitzung 1 mit Ziel Gi0/11")
	if sitzung2:
		t += "\n\nSession 2\n---------\nType                : Local Session\nSource Ports        : Both: Gi0/23\nDestination Ports   : Gi0/16\n    Encapsulation   : Native\n    Ingress         : Disabled"
	if not sitzung1 and not sitzung2:
		t += "\nNo SPAN configuration is present."
	Game.hud.show_dialog("Werkstatt-PC", t, [["Zurück", switch_konsole]], "", "Switch-Konsole")


func _weg1() -> void:
	Game.add_time(10, "netz")
	sitzung1 = false
	test_ok = false
	log_event("no monitor session 1")
	switch_konsole()


func _alle_weg() -> void:
	Game.add_time(10, "netz")
	if sitzung2:
		malus.append([-10, "Alle Spiegelsitzungen gelöscht – der Mitschnitt der Telefonanlage für die Reklamationen läuft nicht mehr."])
		log_event("no monitor session all (Falle)")
	sitzung1 = false
	sitzung2 = false
	test_ok = false
	switch_konsole()


func _speichern() -> void:
	Game.add_time(10, "netz")
	gespeichert = not sitzung1 or not sitzung2
	log_event("Switch: write memory")
	switch_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Test-PC an Dose WB3-3: ipconfig /renew, ping fs01", dosen_test])
	if not nachbar:
		opts.append(["Test-PC einfach an Dose WB3-4 umstecken", umstecken])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func dosen_test() -> void:
	Game.add_time(60, "netz")
	if port_ok():
		last_line = "Test-PC an WB3-3: Link, Adresse 10.20.0.117, ping fs01: Antwort in 1 ms. Die Dose geht wieder."
		if not test_ok:
			test_ok = true
			log_event("Test: WB3-3 bekommt Adresse")
	elif nachbar:
		last_line = "Zurück an WB3-3: wieder 169.254.81.23. An WB3-4 läuft er – aber an WB3-3 hängt morgen der Kunden-PC."
	else:
		last_line = "Link 1 Gbit/s, aber ipconfig zeigt 169.254.81.23. ping fs01: Zeitüberschreitung."
		if not befund_test:
			befund_test = true
			log_event("Test: Link, aber APIPA")
	talk_customer()


func umstecken() -> void:
	Game.add_time(30, "sicht")
	nachbar = true
	last_line = "An WB3-4 bekommt der Test-PC sofort eine Adresse. Und WB3-3?"
	log_event("Test-PC an WB3-4 umgesteckt")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Spiegelsitzung entfernt)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Die Sitzung vom Mitschnitt war das also. Ich schreibe auf die Analyse-Checkliste: Sitzung danach wieder löschen."
	log_event("Meister informiert (SPAN)")
	talk_customer()


func _behoben() -> bool:
	return port_ok()


func _ursache_bekannt() -> bool:
	return befund_test and befund_monitor


func admin_ziel() -> String:
	if not befund_test:
		return "Gespräch: Test-PC an WB3-3 prüfen"
	if not befund_monitor:
		return "Switch-Konsole: show interfaces status, show monitor session all"
	if sitzung1:
		return "Switch-Konsole: no monitor session 1 (Sitzung 2 bleibt)"
	if not gespeichert:
		return "Switch-Konsole: write memory"
	if not test_ok:
		return "Gespräch: Test an WB3-3"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_monitor:
		return "Link ja, Daten nein, und letzte Woche lief dort ein Mitschnitt. Was macht ein Switch mit dem Zielport einer Spiegelung?"
	return "Ein SPAN-Zielport bekommt nur die Kopie. Nur Sitzung 1 entfernen, die Telefonanlage bleibt, dann speichern."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"dose":
			return false
		"inst":
			return _behoben() and sitzung2 and gespeichert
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
	var bronze: bool = port_ok() or nachbar
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and gespeichert and sitzung2 and asked.has("mitschnitt") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Test-PC hat Netz"],
		[_behoben(), "Spiegelsitzung 1 entfernt, Dose WB3-3 geht"],
		[test_ok, "Funktionstest: Adresse und ping an WB3-3"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Status monitoring und Spiegelsitzung belegt"],
		[gespeichert and sitzung2 and asked.has("mitschnitt"), "Gespeichert, Mitschnitt der Telefonanlage bleibt"],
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
	var s := "Fragen: was (Link, keine IP), zuletzt (Paketanalyse an WB3-3), andere Mitschnitte (Telefonanlage, Gi0/16). Dose ist in Ordnung. "
	s += "Test an WB3-3 (169.254…), Switch-Konsole: show interfaces status (Gi0/11 monitoring), show monitor session all (Sitzung 1: Gi0/24 -> Gi0/11), "
	s += "no monitor session 1 (nicht all), write memory. Erneut testen, Ticket, Meister informieren."
	return s
