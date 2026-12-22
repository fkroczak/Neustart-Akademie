class_name Fall510
extends FallAdmin
## Auftrag 5.10: „Neuer Platz im Netz quälend langsam“ – interner Auftrag: Am Werkstatt-PC auf Werkbank 2 dauert das
## Kopieren vom Server ewig, ping geht. An Dose WB2-1 hing vorher ein alter Etikettendrucker, für den Switch-Port 5
## fest auf 100 Mbit/s Vollduplex eingestellt wurde. Der PC handelt automatisch aus, erkennt die Geschwindigkeit und
## fällt dabei auf Halbduplex zurück (IEEE 802.3 Clause 28, Parallel Detection): Duplex-Mismatch. Signale:
## ncpa.cpl 100 MBit/s, robocopy wenige MB/s, Switch-Konsole: Port fest 100/voll, FCS-Fehler und Runts steigen.
## Lösung: Port 5 auf Autonegotiation (speed auto / duplex auto), write memory, erneut messen.
## Fallen: Port fest auf 1000 Mbit/s (1000BASE-T braucht Autonegotiation: kein Link), Switch neu starten.
## Fehlerkatalog: net-duplex-mismatch. Koordinaten: Werkstatt-PC am Stellplatz von Werkbank 2 an Dose WB2-1.

const FRAGEN_510 := [
	{"id": "was", "frage": "Was genau ist langsam?",
		"antwort": "Images vom Server ziehen dauert eine Ewigkeit. Webseiten gehen so halbwegs, ping sieht normal aus.",
		"notiz": "Durchsatz schlecht, ping unauffällig: eher Leitung/Port als Name oder Adresse."},
	{"id": "geaendert", "frage": "Hing an dem Platz vorher etwas anderes?",
		"antwort": "Ja, der alte Etikettendrucker. Der kam mit der Aushandlung nicht klar, da hat jemand am Switch den Port fest eingestellt.",
		"notiz": "Switch-Port der Dose WB2-1 wurde für den alten Drucker fest eingestellt (Geschwindigkeit/Duplex)."},
	{"id": "andere", "frage": "Sind andere Plätze auch langsam?",
		"antwort": "Nein, Werkbank 3 zieht die Images ganz normal.",
		"notiz": "Nur dieser Platz: Switch-Port oder Strecke WB2-1, nicht der Server."},
	# Fangfrage
	{"id": "nic", "falle": true, "frage": "Dann tausche ich gleich Netzwerkkarte und Patchkabel, okay?",
		"antwort": "Das Kabel ist neu und die Karte auch … aber wenn Sie meinen.",
		"notiz": "Falle: Erst messen und die Gegenstelle ansehen. Neues Kabel und neue Karte sprechen gegen einen Defekt."},
]

const ZEILEN_510 := [
	{"id": "fa", "text": "Anfrage: Werkbank 2 (Dose WB2-1), Kopieren vom Server sehr langsam, ping unauffällig"},
	{"id": "befund", "text": "Befund: Switch-Port 5 fest 100 Mbit/s Vollduplex, PC Halbduplex (Duplex-Mismatch), FCS-Fehler und Runts steigen"},
	{"id": "nic", "text": "Netzwerkkarte defekt, getauscht"},
	{"id": "inst", "text": "Switch-Port 5 auf Autonegotiation gestellt (speed auto, duplex auto)"},
	{"id": "speichern", "text": "Switch-Konfiguration gespeichert (write memory)"},
	{"id": "test1", "text": "Test: Übertragungsrate 1,0 GBit/s, robocopy vom Server rund 110 MB/s"},
	{"id": "kunde", "text": "Werkstattleitung informiert: Ports nicht fest einstellen, beide Seiten auf Autonegotiation"},
]

var port := 5
var vorher := false           ## langsame Kopie oder 100 MBit/s gesehen
var konsole_gelesen := false  ## Switch-Konsole mit fester Einstellung und Fehlerzählern gesehen
var nachher := false          ## robocopy nach der Behebung schnell
var gespeichert_modus := "100-voll"   ## Startkonfiguration des Switches
var fest_1000 := false


func _init() -> void:
	last_line = "Moin! Der neue Platz auf Werkbank 2 ist im Netz quälend langsam. Kannst du mal schauen?"


func auftrag_id() -> String:
	return "5.10"


func titel() -> String:
	return "Auftrag 5.10: „Neuer Platz im Netz quälend langsam“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_510


func ticket_zeilen() -> Array:
	return ZEILEN_510


func ticket_nr() -> String:
	return "#20261222-510"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der neue Platz auf Werkbank 2 ist im Netz langsam.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


## Werkstatt-PC auf Werkbank 2 an Dose WB2-1; Switch-Port dahinter fest auf 100 Mbit/s Vollduplex.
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
	if Game.net == null:
		return
	port = int(b.duct.jacks[0].get_meta("panel"))
	Game.net.port_modus = {port: "100-voll"}


func _exit_tree() -> void:
	super()
	if Game.net:
		Game.net.port_modus = {}


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir! Der PC steht auf Werkbank 2 und ist an. Teste ruhig mit robocopy vom fs01."
	log_event("Auftrag angenommen, Ticket angelegt")


func _modus() -> String:
	return Game.net.port_modus.get(port, "auto") if Game.net else "auto"


func _status() -> Dictionary:
	return Game.net.pc_status(Game.pc) if Game.net else {}


func _behoben() -> bool:
	var st := _status()
	return _modus() == "auto" and st.get("link", false) and int(st.get("mbit", 0)) >= 1000


func rate_angezeigt(m: int) -> void:
	if m == 100 and not vorher:
		vorher = true
		log_event("ncpa.cpl: Übertragungsrate 100 MBit/s")


func robocopy(args: Array) -> String:
	if args.size() < 2:
		return "ROBOCOPY Quelle Ziel [Datei]\n  Beispiel: robocopy \\\\fs01\\images C:\\images win11.wim"
	var quelle: String = str(args[0])
	var st := _status()
	if not quelle.begins_with("\\\\fs01") or not st.get("link", false) or int(st.get("vlan", 0)) != 20:
		return "FEHLER 53 (0x00000035) Quellverzeichnis wird abgerufen %s\nDer Netzwerkpfad wurde nicht gefunden." % quelle
	var halb: bool = st.get("duplex", "Voll") == "Halb"
	var mbs := 112.4 if int(st.get("mbit", 1000)) >= 1000 else 11.3
	if halb:
		mbs = 1.7
	var sek := int(5200.0 / mbs)
	if halb:
		sek = 120   # nach zwei Minuten mit Strg+C abgebrochen
	Game.add_time(sek)
	if halb and not vorher:
		vorher = true
		log_event("robocopy vom fs01: 1,7 MB/s (Wiederholungen)")
	elif _behoben() and not nachher:
		nachher = true
		log_event("robocopy vom fs01: 112,4 MB/s")
	var t := "-------------------------------------------------------------------------------\n   ROBOCOPY     ::     Robustes Dateikopieren\n-------------------------------------------------------------------------------\n  Quelle : %s\\\n    Ziel : %s\\\n  Dateien : win11.wim\n\n" % [quelle, str(args[1])]
	if halb:
		t += "  Netzwerkfehler beim Lesen, Wiederholung in 1 Sekunde …\n  Netzwerkfehler beim Lesen, Wiederholung in 1 Sekunde …\n\n  ^C – nach 2 Minuten abgebrochen: 204 MB von 5,20 GB kopiert (Rest geschätzt 49 Minuten)\n\n  Geschwindigkeit : 1,7 MB/Sek."
		return t
	t += "              Insgesamt   Kopiert\n  Dateien :         1         1\n    Bytes :    5.20 g    5.20 g\n   Zeiten :   %d:%02d:%02d\n\n  Geschwindigkeit : %s MB/Sek." % [sek / 3600, (sek / 60) % 60, sek % 60, str(mbs).replace(".", ",")]
	return t


func werkstatt_pc_optionen() -> Array:
	return [["Switch-Konsole (Konsolenkabel, seriell)", switch_konsole]]


func switch_konsole() -> void:
	add_time(60)
	var net: Netzwerk = Game.net
	var t := "NetLine 24G · Konsole 115200 Baud\n\nNetLine# show interfaces status\n"
	var zeilen: Array = []
	for sp in net.rack.switch_ports:
		var n := int(sp.get_meta("idx"))
		var pm: String = net.port_modus.get(n, "auto")
		if pm == "1000-voll":
			zeilen.append("Port %d: notconnect · fest 1000/voll" % n)
		elif net.port_link(sp):
			var v := int(ServerRack.vlan_of(n)[0])
			zeilen.append("Port %d: connected · %s · %s" % [n, "fest 100/voll" if pm == "100-voll" else "a-1000/a-voll", ("VLAN %d" % v) if v > 0 else "Trunk"])
	t += "\n".join(zeilen) + "\n"
	var pm5 := _modus()
	if pm5 == "100-voll":
		var minuten := int(game_time / 60.0)
		t += "\nNetLine# show interfaces %d counters errors\nFCS-Fehler: %d · Runts: %d · Late Collisions: 0\n(Zähler steigen: Gegenstelle sendet im Halbduplex)\n" % [port, 18344 + minuten * 731, 2911 + minuten * 112]
		if not konsole_gelesen:
			konsole_gelesen = true
			log_event("Switch-Konsole: Port %d fest 100/voll, FCS-Fehler und Runts steigen" % port)
	t += "\nGespeicherte Konfiguration Port %d: %s\n" % [port, {"auto": "speed auto / duplex auto", "100-voll": "speed 100 / duplex full", "1000-voll": "speed 1000 / duplex full"}[gespeichert_modus]]
	var opts: Array = [
		["Port %d: speed auto / duplex auto" % port, func(): _setzen("auto")],
		["Port %d: speed 1000 / duplex full (fest)" % port, func(): _setzen("1000-voll")],
		["Konfiguration speichern (write memory)", speichern],
		["Switch neu starten", switch_neustart],
		["Schließen", func(): Game.hud.close_dialog()],
	]
	Game.hud.show_dialog("Werkstatt-PC · Switch-Konsole", t, opts, "", "seriell")


func _setzen(modus: String) -> void:
	Game.net.port_modus[port] = modus
	add_time(Peripherie.eingabe_zeit(30))
	if modus == "1000-voll" and not fest_1000:
		fest_1000 = true
		malus.append([-5, "Port fest auf 1000 Mbit/s: 1000BASE-T braucht Autonegotiation, der Platz hatte keinen Link."])
	log_event("Switch: Port %d %s" % [port, "speed auto / duplex auto" if modus == "auto" else "fest 1000/voll (kein Link)"])
	switch_konsole()


func speichern() -> void:
	gespeichert_modus = _modus()
	add_time(Peripherie.eingabe_zeit(20))
	log_event("Switch: Konfiguration gespeichert")
	switch_konsole()


## Neustart lädt die gespeicherte Konfiguration.
func switch_neustart() -> void:
	add_time(120)
	malus.append([-5, "Switch neu gestartet: zwei Minuten lang war das ganze Werkstattnetz weg."])
	Game.net.port_modus[port] = gespeichert_modus
	log_event("Switch neu gestartet (gespeicherte Konfiguration geladen)")
	Game.msg("Switch startet neu … Port %d: %s." % [port, "Autonegotiation" if gespeichert_modus == "auto" else "wieder fest eingestellt"])
	Game.hud.close_dialog()


func _ursache_bekannt() -> bool:
	return konsole_gelesen


func informieren_text() -> String:
	return "Hinweis: Ports nicht fest einstellen"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Beide Seiten automatisch – merke ich mir. Und der alte Drucker kommt eh weg. Danke!"
	log_event("Werkstattleitung informiert (Duplex-Mismatch, Autonegotiation)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was ist langsam?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	if not _behoben() and not konsole_gelesen:
		return "Messen: robocopy \\\\fs01\\images C:\\images win11.wim, Übertragungsrate in ncpa.cpl, dann die Switch-Konsole am Werkstatt-PC."
	if not _behoben():
		return "Port %d auf Autonegotiation stellen (speed auto / duplex auto)." % port
	if gespeichert_modus != "auto":
		return "Konfiguration speichern (write memory)."
	if not nachher:
		return "Erneut messen: robocopy vom fs01."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was genau ist langsam, hing an dem Platz vorher etwas anderes, sind andere Plätze betroffen?"
	if not _behoben() and not konsole_gelesen:
		return "ping kommt durch, große Kopien nicht: Das passt zu einer Gegenstelle, die anders arbeitet. Die Switch-Konsole zeigt Einstellung und Fehlerzähler von Port %d." % port
	if not _behoben():
		return "Eine Seite fest, die andere automatisch = Halbduplex gegen Vollduplex. Beide Seiten auf Autonegotiation."
	if gespeichert_modus != "auto":
		return "Ohne „write memory“ ist die feste Einstellung nach dem nächsten Switch-Neustart zurück."
	return "Mit robocopy erneut messen und das Ergebnis ins Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return konsole_gelesen
		"nic":
			return false
		"inst":
			return _modus() == "auto"
		"speichern":
			return gespeichert_modus == "auto"
		"test1":
			return nachher
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and nachher and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and vorher and konsole_gelesen and doc.get("befund", false) and gespeichert_modus == "auto" and doc.get("speichern", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Port %d auf Autonegotiation: 1 GBit/s Vollduplex" % port],
		[nachher, "Funktionstest: robocopy wieder schnell"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[vorher and konsole_gelesen and doc.get("befund", false), "Sonderleistung: vorher gemessen, Duplex-Mismatch in der Switch-Konsole belegt"],
		[gespeichert_modus == "auto", "Konfiguration gespeichert (übersteht einen Neustart)"],
		[informed, "Werkstattleitung informiert"],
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
	var s := "Fragen: was ist langsam (große Kopien, ping normal), hing vorher etwas anderes an der Dose (alter Drucker, Port fest eingestellt), andere Plätze (nein). "
	s += "Messen: robocopy \\\\fs01\\images C:\\images win11.wim (1,7 MB/s mit Wiederholungen), ncpa.cpl 100 MBit/s. "
	s += "Switch-Konsole am Werkstatt-PC: Port 5 fest 100/voll, FCS-Fehler und Runts steigen – der PC handelt aus und fällt auf Halbduplex zurück (Duplex-Mismatch). "
	s += "Port 5: speed auto / duplex auto, write memory. Nicht fest auf 1000 (1000BASE-T braucht Autonegotiation), Switch nicht neu starten. "
	s += "Erneut robocopy: rund 110 MB/s. Ticket, Meister: beide Seiten automatisch."
	return s
