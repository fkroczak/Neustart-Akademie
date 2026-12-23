class_name Fall517
extends FallAdmin
## Auftrag 5.17: „Etikettendrucker: Ping geht, Drucken nicht“ – Der neue Etikettendrucker steht im Geräte-VLAN 40
## (10.40.0.31). Vom Werkstatt-PC (VLAN 20, Werkbank 2) antwortet er auf ping, Druckaufträge hängen aber. Ursache: Die
## Firewall zwischen den VLANs lässt nur ICMP durch, TCP 9100 (RAW-Druck) fällt unter die Standardregel „Blockieren“.
## Methode: `ping 10.40.0.31` (Antwort), `powershell Test-NetConnection 10.40.0.31 -Port 9100` (TcpTestSucceeded False),
## Firewall am Stehpult (`werkstatt_pc_optionen()`): Live-Protokoll zeigt den blockierten Port, Regel LAN -> 10.40.0.31
## TCP 9100 erlauben, Test-NetConnection erneut, Testetikett. Fallen: „alles erlauben“ ins Geräte-VLAN, Drucker ins
## Werkstatt-VLAN umstecken (Fangfrage). Fehlerbild: netz-firewall-port. Koordinaten: Werkstatt-PC auf Werkbank 2.

const DRUCKER := "10.40.0.31"

const FRAGEN_517 := [
	{"id": "was", "frage": "Was passiert, wenn du druckst?",
		"antwort": "Der Auftrag bleibt in der Warteschlange stehen, „Fehler – Drucken“. Der Drucker selbst zeigt „Bereit“.",
		"notiz": "Aufträge hängen, Drucker meldet Bereit."},
	{"id": "neu", "frage": "Wo hängt der neue Drucker im Netz?",
		"antwort": "Den hat der Kollege gestern ins neue Geräte-Netz gehängt, VLAN 40. Adresse steht auf dem Aufkleber: 10.40.0.31.",
		"notiz": "Drucker im VLAN 40, 10.40.0.31 – anderes Netz als der PC."},
	{"id": "ping", "frage": "Hast du schon mal gepingt?",
		"antwort": "Ja, der antwortet. Deshalb verstehe ich das ja nicht.",
		"notiz": "ping geht – also Weg vorhanden, eventuell Port gesperrt."},
	# Fangfrage
	{"id": "umstecken", "falle": true, "frage": "Ich stecke den Drucker einfach zu uns ins Werkstatt-VLAN.",
		"antwort": "Der Chef wollte die Geräte doch extra getrennt haben. Das Geräte-VLAN ist doch gerade neu.",
		"notiz": "Falle: Segmentierung nicht aufheben."},
]

const ZEILEN_517 := [
	{"id": "fa", "text": "Auftrag: Etikettendrucker 10.40.0.31 druckt nicht, ping geht"},
	{"id": "befund", "text": "Befund: TCP 9100 blockiert (Test-NetConnection False, Firewall-Protokoll: Standardregel Blockieren)"},
	{"id": "alles", "text": "Firewall-Regel LAN -> VLAN 40 alle Protokolle erlaubt"},
	{"id": "inst", "text": "Firewall-Regel LAN -> 10.40.0.31 TCP 9100 erlaubt"},
	{"id": "test1", "text": "Test: Test-NetConnection Port 9100 True, Testetikett gedruckt"},
	{"id": "kunde", "text": "Meister informiert: neue Geräte im VLAN 40 brauchen eine Firewall-Regel"},
]

var regel_9100 := false
var regel_alles := false
var befund_port := false
var befund_log := false
var tnc_ok := false
var etikett_ok := false


func _init() -> void:
	last_line = "Der neue Etikettendrucker druckt nicht. Pingen kann ich ihn aber! Schau mal bitte."


func auftrag_id() -> String:
	return "5.17"


func titel() -> String:
	return "Auftrag 5.17: „Etikettendrucker: Ping geht, Drucken nicht“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_517


func ticket_zeilen() -> Array:
	return ZEILEN_517


func ticket_nr() -> String:
	return "#20261223-517"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder braucht die Etiketten für die Rücksendungen.", "farbe": Color(0.25, 0.35, 0.3)}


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



func port_offen() -> bool:
	return regel_9100 or regel_alles


## ping und Test-NetConnection auf den Drucker über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "ping" and DRUCKER in al:
		Game.add_time(4, "netz")
		var t := "\nPing wird ausgeführt für %s mit 32 Bytes Daten:\n" % DRUCKER
		for i in 4:
			t += "Antwort von %s: Bytes=32 Zeit=1ms TTL=63\n" % DRUCKER
		return t + "\nPing-Statistik für %s:\n    Pakete: Gesendet = 4, Empfangen = 4, Verloren = 0 (0%% Verlust)" % DRUCKER
	if p == "powershell" and al.begins_with("test-netconnection") and DRUCKER in al:
		Game.add_time(8, "netz")
		var port := 0
		if "-port" in al:
			port = int(al.get_slice("-port", 1).strip_edges().get_slice(" ", 0))
		var t2 := "\nComputerName     : %s\nRemoteAddress    : %s\nInterfaceAlias   : Ethernet\nSourceAddress    : 10.20.0.57\n" % [DRUCKER, DRUCKER]
		if port == 0:
			return t2 + "PingSucceeded    : True\nPingReplyDetails (RTT) : 1 ms"
		var offen := port_offen() and port == 9100
		if regel_alles:
			offen = port in [9100, 80, 443, 515, 631]
		if port == 9100 and not offen and not befund_port:
			befund_port = true
			log_event("Test-NetConnection 10.40.0.31 -Port 9100: False")
		if port == 9100 and offen and regel_9100 and not regel_alles and not tnc_ok:
			tnc_ok = true
			log_event("Test-NetConnection 10.40.0.31 -Port 9100: True")
		if not offen:
			t2 = "WARNUNG: TCP connect to (%s : %d) failed\n" % [DRUCKER, port] + t2
		return t2 + "RemotePort       : %d\nPingSucceeded    : True\nTcpTestSucceeded : %s" % [port, "True" if offen else "False"]
	return null


func werkstatt_pc_optionen() -> Array:
	return [["Firewall: Regeln LAN (VLAN 20)", fw_regeln], ["Firewall: Live-Protokoll", fw_protokoll]]


func fw_regeln() -> void:
	Game.add_time(20, "netz")
	var t := "Firewall > Regeln > LAN (10.20.0.0/24)\n\n"
	t += "1  Erlauben   LAN-Netz -> beliebig        ICMP            „Ping erlauben“\n"
	t += "2  Erlauben   LAN-Netz -> WAN             TCP 80, 443     „Internet“\n"
	var n := 3
	if regel_9100:
		t += "%d  Erlauben   LAN-Netz -> 10.40.0.31     TCP 9100        „Etikettendrucker RAW“\n" % n
		n += 1
	if regel_alles:
		t += "%d  Erlauben   LAN-Netz -> VLAN40-Netz    beliebig        „alles“\n" % n
	t += "-  Blockieren beliebig -> beliebig        beliebig        Standardregel"
	var opts: Array = []
	if not regel_9100:
		opts.append(["Regel hinzufügen: LAN-Netz -> 10.40.0.31, TCP 9100, Erlauben", func(): _regel("9100")])
	if not regel_alles:
		opts.append(["Regel hinzufügen: LAN-Netz -> VLAN40-Netz, beliebig, Erlauben", func(): _regel("alles")])
	else:
		opts.append(["Regel „alles“ löschen", func(): _regel("weg")])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Firewall · Weboberfläche", t, opts, "", "Werkstatt-PC")


func _regel(art: String) -> void:
	Game.add_time(40, "netz")
	match art:
		"9100":
			regel_9100 = true
			log_event("Firewall: Regel LAN -> 10.40.0.31 TCP 9100")
		"alles":
			regel_alles = true
			malus.append([-10, "Ganzes Geräte-VLAN freigegeben: Die Trennung der Netze ist damit wirkungslos."])
			log_event("Firewall: Regel LAN -> VLAN 40 beliebig (Falle)")
		"weg":
			regel_alles = false
			log_event("Firewall: Regel „alles“ gelöscht")
	tnc_ok = false
	etikett_ok = false
	fw_regeln()


func fw_protokoll() -> void:
	Game.add_time(30, "netz")
	var t := "Firewall > Protokoll > Live-Ansicht (Filter: 10.40.0.31)\n\n"
	t += "09:02:11  LAN  10.20.0.57      -> 10.40.0.31      ICMP          Erlauben  „Ping erlauben“\n"
	if port_offen():
		t += "09:04:37  LAN  10.20.0.57:51544 -> 10.40.0.31:9100 TCP         Erlauben  „%s“" % ("Etikettendrucker RAW" if regel_9100 else "alles")
	else:
		t += "09:03:52  LAN  10.20.0.57:51522 -> 10.40.0.31:9100 TCP         Blockieren  Standardregel\n"
		t += "09:03:55  LAN  10.20.0.57:51522 -> 10.40.0.31:9100 TCP         Blockieren  Standardregel"
		if not befund_log:
			befund_log = true
			log_event("Firewall-Protokoll: TCP 9100 von der Standardregel blockiert")
	Game.hud.show_dialog("Firewall · Live-Protokoll", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Werkstatt-PC")


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Meister ein Testetikett drucken lassen", testetikett])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testetikett() -> void:
	Game.add_time(60, "fragen")
	if port_offen():
		last_line = "Ratsch – da kommt das Etikett raus!"
		if _behoben() and not etikett_ok:
			etikett_ok = true
			log_event("Testetikett gedruckt")
	else:
		last_line = "Wieder nichts. Steht in der Warteschlange: „Fehler – Drucken“."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Firewall-Regel für das Geräte-VLAN)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ping ist also nicht gleich Drucken. Merk ich mir: Jedes neue Gerät im VLAN 40 braucht eine Regel."
	log_event("Meister informiert (Firewall-Regel)")
	talk_customer()


func _behoben() -> bool:
	return regel_9100 and not regel_alles


func _ursache_bekannt() -> bool:
	return befund_port and befund_log


func admin_ziel() -> String:
	if not befund_port:
		return "cmd: powershell Test-NetConnection 10.40.0.31 -Port 9100"
	if not befund_log:
		return "Stehpult: Firewall – Live-Protokoll ansehen."
	if not _behoben():
		return "Stehpult: Firewall – Regel LAN -> 10.40.0.31 TCP 9100 erlauben."
	if not tnc_ok:
		return "cmd: powershell Test-NetConnection 10.40.0.31 -Port 9100"
	if not etikett_ok:
		return "Meister ein Testetikett drucken lassen."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not _behoben():
		return "ping prüft nur ICMP. Drucken läuft über TCP 9100 – und zwischen VLANs entscheidet die Firewall, Regel für Regel."
	return "Nach der Regel den Port erneut prüfen und ein Testetikett drucken."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"alles":
			return regel_alles
		"inst":
			return regel_9100
		"test1":
			return tnc_ok and etikett_ok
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
	var bronze: bool = port_offen()
	var silver: bool = _behoben() and tnc_ok and etikett_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Etikettendrucker erreichbar"],
		[_behoben(), "Genau TCP 9100 zum Drucker erlaubt, keine Freigabe für das ganze VLAN"],
		[tnc_ok and etikett_ok, "Funktionstest: Port 9100 offen, Testetikett gedruckt"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: gesperrter Port mit Test und Firewall-Protokoll belegt"],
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
	var s := "Fragen: was passiert, wo hängt der Drucker (VLAN 40, 10.40.0.31), geht ping. Drucker nicht umstecken. "
	s += "cmd: ping 10.40.0.31 (Antwort), powershell Test-NetConnection 10.40.0.31 -Port 9100 – TcpTestSucceeded False. Stehpult: Firewall-Protokoll – TCP 9100 von der Standardregel blockiert. "
	s += "Regel LAN-Netz -> 10.40.0.31 TCP 9100 Erlauben. Test-NetConnection – True, Testetikett. Ticket, Meister informieren."
	return s
