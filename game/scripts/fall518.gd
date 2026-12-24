class_name Fall518
extends FallAdmin
## Auftrag 5.18: „Große Dateien kommen nie auf dem Server an“ – Jonas hat am Werkstatt-PC (Werkbank 2) nach einem
## Forumstipp „Jumbo Packet = 9014 Bytes“ an der Netzwerkkarte eingestellt. Der Switch arbeitet mit 1500 Bytes und
## verwirft größere Rahmen: ping und kleine Dateien gehen, große Kopien auf \\fs01 brechen ab (Fehler 64).
## Methode: `ping fs01 -f -l 1472` (Antwort) gegen `-f -l 8000` (Zeitüberschreitung statt „müsste fragmentiert werden“),
## `netsh interface ipv4 show subinterfaces` (MTU 9000), `powershell Get-NetAdapterAdvancedProperty -Name Ethernet`
## (Jumbo Packet 9014 Bytes), `Set-NetAdapterAdvancedProperty … -DisplayName "Jumbo Packet" -DisplayValue "Disabled"`,
## Kopie erneut. Notlösung `netsh … set subinterface … mtu=1500` = Bronze (Treibereinstellung bleibt falsch).
## Falle: Jumbo Frames am ganzen Switch (Fangfrage). Fehlerbild: netz-jumbo-mtu. Koordinaten: Werkstatt-PC auf Werkbank 2.

const SERVER := ["fs01", "fs01.werkstatt.local", "10.20.0.10"]

const FRAGEN_518 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Kleine Dateien kopiere ich ganz normal auf fs01. Bei dem großen Teilekatalog, 2 GB, hängt es und dann kommt „Netzwerkname nicht mehr verfügbar“.",
		"notiz": "Kleine Dateien gehen, große Kopie bricht ab (Fehler 64)."},
	{"id": "seit", "frage": "Seit wann ist das so? Hast du was verändert?",
		"antwort": "Seit gestern … da hab ich einen Tipp aus einem Forum ausprobiert, damit Kopien schneller gehen. Irgendwas mit Paketgröße an der Netzwerkkarte.",
		"notiz": "Gestern Netzwerkkarte „getunt“ (Paketgröße)."},
	{"id": "andere", "frage": "Geht es an anderen PCs?",
		"antwort": "Ja, am Annahme-PC läuft die gleiche Kopie problemlos durch.",
		"notiz": "Nur dieser PC betroffen – Netz und Server in Ordnung."},
	# Fangfrage
	{"id": "switch", "falle": true, "frage": "Dann stellen wir eben den ganzen Switch auf Jumbo Frames um.",
		"antwort": "Geht das denn mit allen Geräten? Der Meister hat gesagt, am Switch fasst keiner was an ohne ihn.",
		"notiz": "Falle: Jumbo Frames müssten Ende-zu-Ende auf allen Geräten passen."},
]

const ZEILEN_518 := [
	{"id": "fa", "text": "Auftrag: große Kopien vom Werkstatt-PC auf fs01 brechen ab"},
	{"id": "befund", "text": "Befund: Jumbo Packet 9014 Bytes an der Netzwerkkarte, MTU 9000; ping -f -l 8000 Zeitüberschreitung"},
	{"id": "switch", "text": "Switch auf Jumbo Frames umgestellt"},
	{"id": "netsh", "text": "MTU per netsh auf 1500 gesetzt, Treibereinstellung unverändert"},
	{"id": "inst", "text": "Jumbo Packet an der Netzwerkkarte deaktiviert (MTU 1500)"},
	{"id": "test1", "text": "Test: ping -f -l 1472 Antwort, 2-GB-Kopie auf fs01 erfolgreich"},
	{"id": "kunde", "text": "Jonas informiert: Jumbo Frames nur, wenn alle Geräte im Netz sie können"},
]

var jumbo := true
var netsh_mtu := 0
var befund_ping := false
var befund_nic := false
var ping_ok := false
var kopie_ok := false


func _init() -> void:
	last_line = "Hi, Jonas hier. Der große Teilekatalog kommt einfach nicht auf den Server. Kleine Sachen gehen aber!"


func auftrag_id() -> String:
	return "5.18"


func titel() -> String:
	return "Auftrag 5.18: „Große Dateien kommen nie auf dem Server an“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_518


func ticket_zeilen() -> Array:
	return ZEILEN_518


func ticket_nr() -> String:
	return "#20261223-518"


func kunde() -> Dictionary:
	return {"name": "Jonas", "kuerzel": "JA", "rolle": "Auszubildender (intern)",
		"info": "Jonas legt den Teilekatalog für die Werkstatt auf fs01 ab.", "farbe": Color(0.3, 0.3, 0.45)}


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




## Wirksame MTU der Schnittstelle: netsh-Wert, sonst aus der Treibereinstellung.
func mtu() -> int:
	if netsh_mtu > 0:
		return netsh_mtu
	return 9000 if jumbo else 1500


## Große Rahmen kommen nur durch, wenn die MTU zum Switch (1500) passt.
func passt() -> bool:
	return mtu() <= 1500


func _ist_server(al: String) -> bool:
	for s in SERVER:
		if s in al:
			return true
	return false


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "ping" and _ist_server(al) and "-l" in al:
		return _ping(al)
	if p == "netsh" and "subinterface" in al:
		if "show" in al:
			Game.add_time(5, "netz")
			var t := "\n       MTU  MediaSenseState   Bytes eingehend  Bytes ausgehend  Schnittstelle\n"
			t += "----------  ---------------  ---------------  ---------------  -------------\n"
			t += "4294967295                1                0            31842  Loopback Pseudo-Interface 1\n"
			t += "%10d                1        284126733        139482201  Ethernet" % mtu()
			return t
		if "set" in al and "mtu=" in al:
			var n := int(al.get_slice("mtu=", 1).get_slice(" ", 0))
			if n < 576 or n > 9000:
				return "Der Parameter ist falsch."
			Game.add_time(10, "netz")
			netsh_mtu = n
			if n < 1400:
				malus.append([-5, "MTU unnötig klein gesetzt: Jedes Paket wird zerstückelt, das Netz wird langsamer."])
			log_event("netsh: MTU der Schnittstelle Ethernet = %d" % n)
			_tests_zurueck()
			return "OK."
	if p == "powershell" and al.begins_with("get-netadapteradvancedproperty"):
		Game.add_time(6, "netz")
		if not befund_nic:
			befund_nic = jumbo
			if jumbo:
				log_event("Get-NetAdapterAdvancedProperty: Jumbo Packet 9014 Bytes")
		var t2 := "\nName      DisplayName                  DisplayValue          RegistryKeyword\n"
		t2 += "----      -----------                  ------------          ---------------\n"
		t2 += "Ethernet  Flusssteuerung               Rx & Tx aktiviert     *FlowControl\n"
		t2 += "Ethernet  Interrupt-Moderation         Aktiviert             *InterruptModeration\n"
		t2 += "Ethernet  Jumbo Packet                 %-22s*JumboPacket\n" % ("9014 Bytes" if jumbo else "Disabled")
		t2 += "Ethernet  Geschwindigkeit und Duplex   Automatische Aushandl. *SpeedDuplex"
		return t2
	if p == "powershell" and al.begins_with("set-netadapteradvancedproperty"):
		if not "jumbo" in al:
			return "Set-NetAdapterAdvancedProperty : Keine übereinstimmende Eigenschaft gefunden."
		var aus := "disabled" in al or "deaktiviert" in al or "1514" in al
		var an := "9014" in al
		if not (aus or an):
			return "Set-NetAdapterAdvancedProperty : Der Wert ist für diese Eigenschaft nicht gültig."
		Game.add_time(15, "netz")
		jumbo = an
		log_event("Netzwerkkarte: Jumbo Packet %s" % ("9014 Bytes" if an else "Disabled"))
		_tests_zurueck()
		return "\n(Netzwerkadapter wird neu gestartet – Verbindung kurz getrennt.)"
	if p == "copy" and _ist_server(al):
		Game.add_time(40, "netz")
		if not passt():
			log_event("Kopie auf fs01 abgebrochen (Fehler 64)")
			return "Der angegebene Netzwerkname ist nicht mehr verfügbar.\n        0 Datei(en) kopiert."
		Game.add_time(30, "netz")
		if not kopie_ok:
			kopie_ok = true
			log_event("2-GB-Kopie auf fs01 erfolgreich")
		return "        1 Datei(en) kopiert."
	return null


func _ping(al: String) -> String:
	Game.add_time(5, "netz")
	var n := 32
	var teile := al.split(" ", false)
	var i := teile.find("-l")
	if i >= 0 and i + 1 < teile.size():
		n = int(teile[i + 1])
	var df := "-f" in teile
	var ip := "10.20.0.10"
	var t := "\nPing wird ausgeführt für fs01.werkstatt.local [%s] mit %d Bytes Daten:\n" % [ip, n]
	var zeile := ""
	var ok := 0
	if df and n + 28 > mtu():
		zeile = "Paket müsste fragmentiert werden, DF-Flag ist jedoch gesetzt.\n"
	elif (df or not passt()) and n + 28 > 1500:
		zeile = "Zeitüberschreitung der Anforderung.\n"
		if not befund_ping:
			befund_ping = true
			log_event("ping -f -l %d: Zeitüberschreitung (großer Rahmen verworfen)" % n)
	else:
		zeile = "Antwort von %s: Bytes=%d Zeit<1ms TTL=128\n" % [ip, n]
		ok = 4
		if df and n == 1472 and passt() and _behoben() and not ping_ok:
			ping_ok = true
			log_event("ping -f -l 1472: Antwort")
	for k in 4:
		t += zeile
	return t + "\nPing-Statistik für %s:\n    Pakete: Gesendet = 4, Empfangen = %d, Verloren = %d (%d%% Verlust)" % [ip, ok, 4 - ok, (4 - ok) * 25]


func _tests_zurueck() -> void:
	kopie_ok = false
	ping_ok = false


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func informieren_text() -> String:
	return "Jonas erklären, warum Jumbo Frames hier nicht gehen"


func inform() -> void:
	informed = true
	Game.add_time(40, "fragen")
	last_line = "Also bringt das nur was, wenn Switch, Server und alle PCs dieselbe Größe können. Und sonst fliegen die großen Pakete einfach weg. Okay, kein Forums-Tuning mehr."
	log_event("Jonas informiert (Jumbo Frames)")
	talk_customer()


func _behoben() -> bool:
	return not jumbo and (netsh_mtu == 0 or netsh_mtu == 1500)


func _ursache_bekannt() -> bool:
	return befund_ping and befund_nic


func admin_ziel() -> String:
	if not befund_ping:
		return "cmd: ping fs01 -f -l 1472 und ping fs01 -f -l 8000 vergleichen."
	if not befund_nic:
		return "cmd: powershell Get-NetAdapterAdvancedProperty -Name Ethernet"
	if not passt():
		return "cmd: Jumbo Packet der Netzwerkkarte mit Set-NetAdapterAdvancedProperty auf Disabled stellen."
	if not ping_ok:
		return "cmd: ping fs01 -f -l 1472"
	if not kopie_ok:
		return "cmd: copy C:\\Werkstatt\\Teilekatalog.zip \\\\fs01\\daten"
	return "Dokumentieren [N], Jonas Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not passt():
		return "Kleine Pakete gehen, große nicht: Mit ping -f -l (nicht fragmentieren, Größe) findest du die größte Paketgröße, die durchkommt."
	return "Nach der Änderung mit ping -f -l 1472 und der großen Kopie prüfen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"switch":
			return false
		"netsh":
			return netsh_mtu == 1500 and jumbo
		"inst":
			return not jumbo
		"test1":
			return ping_ok and kopie_ok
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
	var bronze: bool = passt() and kopie_ok
	var silver: bool = _behoben() and ping_ok and kopie_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Große Kopie auf fs01 läuft durch"],
		[_behoben(), "Ursache an der Netzwerkkarte behoben (Jumbo Packet aus, MTU 1500)"],
		[ping_ok and kopie_ok, "Funktionstest: ping -f -l 1472 und 2-GB-Kopie"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: MTU-Problem mit ping -f -l und Adaptereinstellung belegt"],
		[informed, "Jonas informiert"],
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
	var s := "Fragen: was geht nicht (große Dateien), was wurde geändert (Forumstipp Paketgröße), andere PCs gehen. Switch nicht anfassen. "
	s += "cmd: ping fs01 -f -l 1472 (Antwort), ping fs01 -f -l 8000 – Zeitüberschreitung: Der PC schickt große Rahmen, der Switch verwirft sie. netsh interface ipv4 show subinterfaces – MTU 9000. "
	s += "powershell Get-NetAdapterAdvancedProperty -Name Ethernet – Jumbo Packet 9014 Bytes. Set-NetAdapterAdvancedProperty -Name Ethernet -DisplayName \"Jumbo Packet\" -DisplayValue \"Disabled\". "
	s += "ping -f -l 1472 und die Kopie erneut. Ticket, Jonas erklären, dass Jumbo Frames Ende-zu-Ende passen müssen."
	return s
