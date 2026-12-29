class_name Fall623
extends FallAdmin
## Auftrag 6.23: „Sicherungsplatte trennt sich mitten in der Sicherung“ – Am Werkstatt-PC (Werkbank 2) hängen an einem
## 4-Port-USB-Hub ohne Netzteil (busversorgt, zusammen 900 mA) die externe 2,5"-Sicherungsplatte (0,9 A), der
## Flachbettscanner (0,5 A) und der Kartenleser (0,2 A). Läuft die Platte unter Last an, bricht die Spannung ein:
## Fenster meldet „Überspannung am USB-Anschluss“, die Platte verschwindet, die Sicherung bricht ab. Methode: Meldung
## und Aufdrucke lesen (Hub, Platte), Leistung zusammenrechnen, `powershell Get-PnpDevice -PresentOnly:$false
## -Class DiskDrive` (Platte Unknown), Netzteil des Hubs aus dem Karton anschließen oder die Platte direkt hinten an
## USB 3 stecken, Sicherung erneut laufen lassen. Bronze: Scanner und Kartenleser abziehen. Ablenkung: selektives
## USB-Energiesparen abschalten (hilft nicht). Fangfrage: neue Platte. Fehlerbild: peri-usb-hub-strom.
## Koordinaten: Werkbank 2.

const STROM := {"platte": 900, "scanner": 500, "leser": 200}
const HUB_MAX := 900

const FRAGEN_623 := [
	{"id": "was", "frage": "Was passiert genau?",
		"antwort": "Die Sicherung startet, nach ein paar Minuten ist die Platte weg. Unten rechts kommt irgendwas mit „Überspannung am USB-Anschluss“.",
		"notiz": "Platte trennt sich unter Last, Meldung „Überspannung am USB-Anschluss“."},
	{"id": "wo", "frage": "Wo ist die Platte angeschlossen?",
		"antwort": "Am kleinen Verteiler auf dem Tisch, zusammen mit dem Scanner und dem Kartenleser. Hinten am PC kommt man so schlecht ran.",
		"notiz": "Platte, Scanner und Kartenleser zusammen an einem USB-Hub."},
	{"id": "netzteil", "frage": "Hatte der Verteiler ein Netzteil?",
		"antwort": "Kann sein, im Karton war noch so ein kleines Steckernetzteil. Liegt in der Schublade.",
		"notiz": "Hub-Netzteil liegt unbenutzt im Karton."},
	# Fangfrage
	{"id": "platte", "falle": true, "frage": "Die Platte ist bestimmt kaputt, wir kaufen eine neue.",
		"antwort": "Am Notebook vom Chef läuft sie aber einwandfrei durch.",
		"notiz": "Falle: Platte tauschen, obwohl sie woanders funktioniert."},
]

const ZEILEN_623 := [
	{"id": "fa", "text": "Auftrag: Sicherungsplatte am Werkstatt-PC trennt sich während der Sicherung"},
	{"id": "befund", "text": "Befund: busversorgter Hub (900 mA) mit Platte, Scanner und Kartenleser (zusammen 1,6 A) überlastet"},
	{"id": "sparen", "text": "Selektives USB-Energiesparen deaktiviert, damit ist der Fehler behoben"},
	{"id": "inst", "text": "Hub mit eigenem Netzteil betrieben bzw. Platte direkt an USB 3 hinten, alle Geräte angeschlossen"},
	{"id": "test1", "text": "Test: Sicherung vollständig durchgelaufen, Scanner und Kartenleser erreichbar"},
	{"id": "kunde", "text": "Meister informiert: stromhungrige Geräte nicht an einen Hub ohne Netzteil"},
]

var hub_netzteil := false
var platte_direkt := false
var andere_ab := false
var sparen_aus := false
var befund_meldung := false
var befund_aufdruck := false
var befund_pnp := false
var test_ok := false


func _init() -> void:
	last_line = "Die Sicherung am Werkstatt-PC bricht dauernd ab – die Platte verschwindet einfach. Werkbank 2. Kannst du dir das anschauen?"


func auftrag_id() -> String:
	return "6.23"


func titel() -> String:
	return "Auftrag 6.23: „Sicherungsplatte trennt sich mitten in der Sicherung“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_623


func ticket_zeilen() -> Array:
	return ZEILEN_623


func ticket_nr() -> String:
	return "#20261224-623"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder sichert abends die Auftragsdaten auf eine USB-Platte.", "farbe": Color(0.25, 0.35, 0.3)}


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



## Strombedarf am Hub in mA (ohne Netzteil zählt er gegen HUB_MAX).
func last_ma() -> int:
	var s := 0
	if not platte_direkt:
		s += STROM["platte"]
	if not andere_ab:
		s += STROM["scanner"] + STROM["leser"]
	return s


func _stabil() -> bool:
	return hub_netzteil or platte_direkt or last_ma() <= HUB_MAX


func _behoben() -> bool:
	return _stabil() and not andere_ab


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	if prog.to_lower() == "powershell" and al.begins_with("get-pnpdevice"):
		Game.add_time(8, "sicht")
		if not _stabil() and not befund_pnp:
			befund_pnp = true
			log_event("Get-PnpDevice: Sicherungsplatte Status Unknown (getrennt)")
		var st := "OK     " if _stabil() else "Unknown"
		return "\nStatus     Class           FriendlyName                          InstanceId\n------     -----           ------------                          ----------\n%s    DiskDrive       Kronwerk Portable 2TB USB Device      USBSTOR\\DISK&VEN_KRONWERK&PROD_PORTABLE\nOK         DiskDrive       Kronwerk NVMe 512 GB                   SCSI\\DISK&VEN_NVME\nOK         USB             Generischer USB-Hub                    USB\\VID_1F2A&PID_0610\\5&1" % st
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Sicherung starten und zusehen", sicherung])
	opts.append(["Aufdrucke lesen: Hub und Platte", aufdrucke])
	if not hub_netzteil:
		opts.append(["Netzteil aus dem Karton am Hub anschließen (5 V, 2,5 A)", netzteil])
	if not platte_direkt:
		opts.append(["Platte direkt hinten an USB 3 stecken", direkt])
	if not andere_ab:
		opts.append(["Scanner und Kartenleser vom Hub abziehen", abziehen])
	else:
		opts.append(["Scanner und Kartenleser wieder anstecken", anstecken])
	if not sparen_aus:
		opts.append(["Energieoptionen: selektives USB-Energiesparen deaktivieren", sparen])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func sicherung() -> void:
	if _stabil():
		Game.add_time(120, "sicht")
		last_line = "Sicherung: 38,2 GB, 0 Fehler, abgeschlossen. Die Platte bleibt da."
		if andere_ab:
			last_line += " Nur der Scanner fehlt jetzt halt."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Sicherung vollständig durchgelaufen")
	else:
		Game.add_time(240, "sicht")
		last_line = "Nach vier Minuten klackert die Platte, dann unten rechts: „Überspannung am USB-Anschluss – Ein USB-Gerät hat die Leistungsgrenze des Anschlusses überschritten.“ Sicherung abgebrochen."
		if not befund_meldung:
			befund_meldung = true
			log_event("Sicherung abgebrochen: Überspannung am USB-Anschluss")
	talk_customer()


func aufdrucke() -> void:
	Game.add_time(40, "sicht")
	befund_aufdruck = true
	last_line = "Hub unten: „Bus-powered max. 900 mA total · DC IN 5V“ – die Buchse ist leer. Platte: „5 V, 0,9 A“. Scanner: „5 V, 0,5 A“, Kartenleser „0,2 A“."
	log_event("Aufdrucke: Hub 900 mA, Platte 0,9 A, Scanner 0,5 A, Kartenleser 0,2 A")
	talk_customer()


func netzteil() -> void:
	Game.add_time(45, "sicht")
	hub_netzteil = true
	test_ok = false
	last_line = "Netzteil steckt, am Hub leuchtet jetzt eine zweite blaue LED: „Power“."
	log_event("Hub-Netzteil angeschlossen")
	talk_customer()


func direkt() -> void:
	Game.add_time(60, "sicht")
	platte_direkt = true
	test_ok = false
	last_line = "Platte steckt hinten in der blauen USB-3-Buchse. Das Kabel reicht gerade so."
	log_event("Platte direkt an USB 3 hinten")
	talk_customer()


func abziehen() -> void:
	Game.add_time(20, "sicht")
	andere_ab = true
	test_ok = false
	last_line = "Scanner und Kartenleser abgezogen. Am Hub hängt nur noch die Platte."
	log_event("Scanner und Kartenleser abgezogen")
	talk_customer()


func anstecken() -> void:
	Game.add_time(20, "sicht")
	andere_ab = false
	test_ok = false
	last_line = "Scanner und Kartenleser stecken wieder am Hub."
	talk_customer()


func sparen() -> void:
	Game.add_time(60, "sicht")
	sparen_aus = true
	last_line = "Selektives USB-Energiesparen: Deaktiviert. Gespeichert."
	log_event("Selektives USB-Energiesparen deaktiviert (ohne Wirkung)")
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Hub braucht sein Netzteil)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der kleine Verteiler kann also nur so viel Strom geben, wie er selbst bekommt. Netzteil bleibt jetzt dran, schreib ich drauf."
	log_event("Meister informiert (busversorgter Hub)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_meldung and befund_aufdruck


func admin_ziel() -> String:
	if not befund_meldung:
		return "Sicherung starten und beobachten (Gespräch)."
	if not befund_aufdruck:
		return "Aufdrucke von Hub und Platte lesen (Gespräch)."
	if not _stabil():
		return "Hub mit Netzteil versorgen oder Platte direkt anschließen (Gespräch)."
	if andere_ab:
		return "Scanner und Kartenleser wieder anstecken (Gespräch)."
	if not test_ok:
		return "Sicherung erneut laufen lassen (Gespräch)."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_aufdruck:
		return "„Überspannung am USB-Anschluss“ heißt: Ein Anschluss liefert nicht genug Strom. Was hängt alles am Hub, und wie viel darf er?"
	return "Ein Hub ohne Netzteil teilt sich den Strom eines einzigen USB-Anschlusses."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"sparen":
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
	var bronze: bool = _stabil()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("wo") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Platte bleibt während der Sicherung verbunden"],
		[_behoben(), "Alle Geräte angeschlossen, Strom reicht"],
		[test_ok, "Funktionstest: Sicherung vollständig"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Meldung und Strombedarf belegt"],
		[asked.has("wo"), "Anschluss der Platte erfragt"],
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
	var s := "Fragen: was passiert (Überspannung am USB-Anschluss), wo hängt die Platte (Hub mit Scanner und Kartenleser), gab es ein Netzteil (Karton). Keine neue Platte. "
	s += "Sicherung starten – Abbruch; Aufdrucke: Hub 900 mA gesamt, Platte 0,9 A + Scanner 0,5 A + Kartenleser 0,2 A = 1,6 A. "
	s += "Hub-Netzteil anschließen oder Platte direkt an USB 3; USB-Energiesparen ist nicht die Ursache. Sicherung erneut, Ticket, Meister informieren."
	return s
