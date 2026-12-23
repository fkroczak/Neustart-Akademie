class_name Fall447
extends FallAdmin
## Auftrag 4.47: „Drucker im Sekretariat ist jeden Montag weg“ – Der neue Netzwerkdrucker DRUCKER-SEK der Kanzlei
## Berg bezieht seine Adresse per DHCP von SRV-DC01. Die PCs drucken über einen Standard-TCP/IP-Anschluss auf
## 192.168.50.60; nach dem Wochenende (Lease 8 Tage abgelaufen, Drucker übers Wochenende aus) bekommt er eine andere
## Adresse (zuletzt .117). Methode: am Admin-PC `powershell Get-DhcpServerv4Scope -ComputerName SRV-DC01`,
## `Get-DhcpServerv4Lease -ComputerName SRV-DC01 -ScopeId 192.168.50.0` (MAC des Druckers, alter Eintrag DRUCKER-ALT
## als Ablenkung), `Add-DhcpServerv4Reservation … -IPAddress 192.168.50.60 -ClientId <MAC> -Name DRUCKER-SEK`,
## Drucker neu starten lassen (holt .60), Testdruck. Fallen: Anschluss an allen PCs auf .117 ändern (nächste Woche
## wieder weg, Bronze), Reservierung mit der MAC des Altgeräts, Lease-Dauer auf unbegrenzt. Fehlerbild:
## adm-dhcp-reservierung. Keine Koordinaten.

const SCOPE := "192.168.50.0"
const ZIEL := "192.168.50.60"
const MAC := "3c-2a-f4-11-7e-90"
const MAC_ALT := "00-1b-a9-52-04-c3"

const FRAGEN_447 := [
	{"id": "was", "frage": "Was passiert genau?",
		"antwort": "Montags druckt im Sekretariat nichts. Letzte Woche hat jemand an jedem PC was umgestellt, dann ging es wieder – bis heute.",
		"notiz": "Drucker nach dem Wochenende nicht erreichbar, Anschlüsse schon einmal umgestellt."},
	{"id": "aus", "frage": "Wird der Drucker übers Wochenende ausgeschaltet?",
		"antwort": "Ja, Freitag Abend geht bei uns alles aus. Strom sparen.",
		"notiz": "Drucker übers Wochenende aus – Lease kann ablaufen."},
	{"id": "alt", "frage": "Gab es vorher einen anderen Drucker?",
		"antwort": "Ja, der alte steht noch im Keller. Der neue kam vor drei Wochen.",
		"notiz": "Altgerät DRUCKER-ALT steht noch in den Leases – nicht verwechseln."},
	# Fangfrage
	{"id": "pcs", "falle": true, "frage": "Ich stelle den Anschluss an allen PCs einfach auf die neue Adresse um.",
		"antwort": "Das hat der Kollege letzte Woche auch gemacht. Und heute geht es wieder nicht.",
		"notiz": "Falle: Anschlüsse umstellen behebt die Ursache nicht."},
]

const ZEILEN_447 := [
	{"id": "fa", "text": "Anfrage: DRUCKER-SEK nach jedem Wochenende nicht erreichbar"},
	{"id": "befund", "text": "Befund: Drucker per DHCP, Lease abgelaufen, jetzt 192.168.50.117 statt .60; keine Reservierung"},
	{"id": "pcs", "text": "Druckeranschluss an allen PCs auf 192.168.50.117 geändert"},
	{"id": "unbegrenzt", "text": "Lease-Dauer des Bereichs auf unbegrenzt gesetzt"},
	{"id": "inst", "text": "DHCP-Reservierung 192.168.50.60 für DRUCKER-SEK (MAC 3c-2a-f4-11-7e-90) angelegt, Drucker neu gestartet"},
	{"id": "test1", "text": "Test: Drucker hat 192.168.50.60, Testseite aus dem Sekretariat gedruckt"},
	{"id": "kunde", "text": "Herr Brückner informiert: Drucker behält seine Adresse dauerhaft"},
]

var drucker_ip := "192.168.50.117"
var reservierung := {}         ## MAC -> IP
var pcs_umgestellt := false
var unbegrenzt := false
var befund_lease := false
var befund_scope := false
var neu_gestartet := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Unser Drucker im Sekretariat ist schon wieder weg. Jeden Montag dasselbe!"


func auftrag_id() -> String:
	return "4.47"


func titel() -> String:
	return "Auftrag 4.47: „Drucker im Sekretariat ist jeden Montag weg“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_447


func ticket_zeilen() -> Array:
	return ZEILEN_447


func ticket_nr() -> String:
	return "#20261223-447"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	return Kundendomaene.neu()


func _anschluss() -> String:
	return "192.168.50.117" if pcs_umgestellt else ZIEL


func _mac(s: String) -> String:
	return s.strip_edges().replace(":", "-").replace("\"", "").replace("'", "").to_lower()


func _arg(a: String, name: String) -> String:
	var i := a.find(name)
	if i < 0:
		return ""
	return a.substr(i + name.length()).strip_edges().get_slice(" ", 0).replace("\"", "").replace("'", "")


func _lease_text() -> String:
	var t := "\nIPAddress       ScopeId         ClientId             HostName          AddressState  LeaseExpiryTime\n"
	t += "---------       -------         --------             --------          ------------  ---------------\n"
	t += "192.168.50.103  192.168.50.0    a8-5e-45-21-9c-01    PC-EMPFANG-01     Active        30.12.2026 08:02\n"
	t += "192.168.50.108  192.168.50.0    a8-5e-45-21-9c-17    PC-SEK-01         Active        30.12.2026 08:05\n"
	t += "192.168.50.112  192.168.50.0    f0-9f-c2-7a-10-44    PC-BERG-01        Active        30.12.2026 08:31\n"
	var z := "%-15s" % drucker_ip
	var st := "ActiveReservation" if reservierung.get(MAC, "") == drucker_ip else "Active"
	t += "%s 192.168.50.0    %s    DRUCKER-SEK       %-13s 30.12.2026 07:58\n" % [z, MAC, st]
	t += "192.168.50.60   192.168.50.0    %s    DRUCKER-ALT       Expired       03.12.2026 17:12\n" % MAC_ALT
	return t


## DHCP-Cmdlets über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell":
		return null
	var a := " ".join(args)
	var al := a.to_lower()
	if not al.contains("dhcpserverv4"):
		return null
	if not "-computername srv-dc01" in al:
		return "%s : Fehler beim Abrufen der Daten vom DHCP-Server. Der RPC-Server ist nicht verfügbar.\n(Der DHCP-Server läuft auf SRV-DC01: -ComputerName SRV-DC01)" % args[0]
	Game.add_time(6)
	if al.begins_with("get-dhcpserverv4scope"):
		if not befund_scope:
			befund_scope = true
			log_event("Get-DhcpServerv4Scope: 192.168.50.50–200, Lease 8 Tage")
		return "\nScopeId         SubnetMask      Name           State    StartRange      EndRange        LeaseDuration\n-------         ----------      ----           -----    ----------      --------        -------------\n192.168.50.0    255.255.255.0   Kanzlei LAN    Active   192.168.50.50   192.168.50.200  %s" % ("Unbegrenzt" if unbegrenzt else "8.00:00:00")
	if al.begins_with("set-dhcpserverv4scope") and "-leaseduration" in al:
		if not unbegrenzt:
			unbegrenzt = true
			malus.append([-10, "Lease-Dauer unbegrenzt: Adressen alter Geräte werden nie mehr frei."])
			log_event("Set-DhcpServerv4Scope -LeaseDuration unbegrenzt (Falle)")
		return ""
	if al.begins_with("get-dhcpserverv4lease"):
		if not befund_lease:
			befund_lease = true
			log_event("Get-DhcpServerv4Lease: DRUCKER-SEK %s, %s" % [drucker_ip, MAC])
		return _lease_text()
	if al.begins_with("get-dhcpserverv4reservation"):
		if reservierung.is_empty():
			return ""
		var t := "\nIPAddress       ScopeId         ClientId             Name          Type\n---------       -------         --------             ----          ----\n"
		for m in reservierung:
			t += "%-15s 192.168.50.0    %s    %-13s Both\n" % [reservierung[m], m, "DRUCKER-SEK" if m == MAC else "DRUCKER-ALT"]
		return t
	if al.begins_with("add-dhcpserverv4reservation"):
		var ip := _arg(al, "-ipaddress")
		var cid := _mac(_arg(al, "-clientid"))
		if ip == "" or cid == "":
			return "Add-DhcpServerv4Reservation : Parameter fehlt: -IPAddress und -ClientId (MAC mit Bindestrichen)."
		if not ip.begins_with("192.168.50.") or int(ip.get_slice(".", 3)) < 50 or int(ip.get_slice(".", 3)) > 200:
			return "Add-DhcpServerv4Reservation : Fehler beim Erstellen der Reservierung %s im Bereich %s. Die angegebene IP-Adresse liegt nicht im Adressbereich des Bereichs." % [ip, SCOPE]
		if ip in reservierung.values():
			return "Add-DhcpServerv4Reservation : Für die IP-Adresse %s besteht bereits eine Reservierung." % ip
		reservierung[cid] = ip
		log_event("Add-DhcpServerv4Reservation %s für %s" % [ip, cid])
		return ""
	if al.begins_with("remove-dhcpserverv4reservation"):
		var cid2 := _mac(_arg(al, "-clientid"))
		var ip2 := _arg(al, "-ipaddress")
		for m in reservierung.keys():
			if m == cid2 or reservierung[m] == ip2:
				reservierung.erase(m)
				log_event("Remove-DhcpServerv4Reservation %s" % m)
		return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Drucker aus- und wieder einschalten lassen", drucker_neustart])
	opts.append(["Frau Lorenz eine Testseite drucken lassen", testdruck])
	if not pcs_umgestellt:
		opts.append(["Druckeranschluss an allen PCs auf .117 umstellen (Fernwartung)", pcs_umstellen])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func drucker_neustart() -> void:
	Game.add_time(120, "fragen")
	if reservierung.has(MAC):
		drucker_ip = reservierung[MAC]
	neu_gestartet = true
	test_ok = false
	last_line = "Ist wieder an. Im Display steht jetzt %s." % drucker_ip
	log_event("Drucker neu gestartet: %s" % drucker_ip)
	talk_customer()


func pcs_umstellen() -> void:
	Game.add_time(600, "netz")
	pcs_umgestellt = true
	malus.append([-5, "Anschlüsse an jedem PC umgestellt statt die Ursache am DHCP-Server zu beheben."])
	last_line = "Alle sieben PCs umgestellt? Genau wie letzte Woche …"
	log_event("Druckeranschluss an allen PCs auf .117 (Falle)")
	talk_customer()


func testdruck() -> void:
	Game.add_time(60, "fragen")
	if _anschluss() == drucker_ip:
		last_line = "Frau Lorenz: Testseite ist raus!"
		if drucker_ip == ZIEL and reservierung.get(MAC, "") == ZIEL and not test_ok:
			test_ok = true
			log_event("Testseite aus dem Sekretariat gedruckt (%s)" % drucker_ip)
	else:
		last_line = "Frau Lorenz: „Fehler beim Drucken.“ Steht nur in der Warteschlange."
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (feste Adresse per Reservierung)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der Server merkt sich jetzt, welche Adresse der Drucker kriegt? Endlich."
	log_event("Kunde informiert (DHCP-Reservierung)")
	talk_customer()


func _behoben() -> bool:
	return reservierung.get(MAC, "") == ZIEL and drucker_ip == ZIEL and not pcs_umgestellt


func _ursache_bekannt() -> bool:
	return befund_lease and befund_scope


func admin_ziel() -> String:
	if not befund_scope:
		return "cmd: powershell Get-DhcpServerv4Scope -ComputerName SRV-DC01"
	if not befund_lease:
		return "powershell Get-DhcpServerv4Lease -ComputerName SRV-DC01 -ScopeId 192.168.50.0"
	if reservierung.get(MAC, "") != ZIEL:
		return "Add-DhcpServerv4Reservation -ComputerName SRV-DC01 -ScopeId 192.168.50.0 -IPAddress 192.168.50.60 -ClientId <MAC von DRUCKER-SEK> -Name DRUCKER-SEK"
	if drucker_ip != ZIEL:
		return "Am Tresen: Drucker neu starten lassen, damit er die Reservierung holt."
	if not test_ok:
		return "Am Tresen: Frau Lorenz eine Testseite drucken lassen."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if reservierung.get(MAC, "") != ZIEL:
		return "Drucker gehören an eine feste Adresse. Eine Reservierung bindet die Adresse an die MAC – die richtige MAC steht in der Lease-Liste beim Hostnamen."
	return "Die Reservierung greift erst, wenn der Drucker neu nach einer Adresse fragt."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_lease
		"pcs":
			return pcs_umgestellt
		"unbegrenzt":
			return unbegrenzt
		"inst":
			return _behoben() and neu_gestartet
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
	var bronze: bool = _anschluss() == drucker_ip
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time and not unbegrenzt
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Drucken geht wieder"],
		[_behoben(), "Reservierung 192.168.50.60 für die MAC von DRUCKER-SEK, Anschlüsse unverändert"],
		[test_ok, "Funktionstest: Testseite aus dem Sekretariat"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Bereich und Lease belegt"],
		[informed, "Herr Brückner informiert"],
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
	var s := "Fragen: was passiert, Drucker übers Wochenende aus (Lease läuft ab), gab es ein Altgerät (DRUCKER-ALT). Anschlüsse nicht umstellen. "
	s += "Admin-PC, cmd: powershell Get-DhcpServerv4Scope -ComputerName SRV-DC01 (8 Tage Lease), Get-DhcpServerv4Lease … -ScopeId 192.168.50.0 (DRUCKER-SEK .117, MAC 3c-2a-f4-11-7e-90). "
	s += "Add-DhcpServerv4Reservation -ComputerName SRV-DC01 -ScopeId 192.168.50.0 -IPAddress 192.168.50.60 -ClientId 3c-2a-f4-11-7e-90 -Name DRUCKER-SEK. Drucker neu starten lassen (.60), Testseite. Ticket, Herrn Brückner informieren."
	return s
