class_name Fall450
extends FallAdmin
## Auftrag 4.50: „Webseiten gehen nicht, Intranet schon“ – Die Kanzlei Berg hat letzte Woche den Internetanbieter
## gewechselt. SRV-DC01 löst interne Namen selbst auf, leitet alles andere aber noch an die DNS-Server des alten Anbieters
## (192.0.2.53/.54) weiter – die antworten nicht mehr. ping 8.8.8.8 geht, Namen im Internet nicht (Server failed).
## Methode am Admin-PC (cmd): `nslookup www.teilekontor.de` (Server failed), `nslookup intranet.kanzlei-berg.local` (geht),
## `ping 8.8.8.8` (Leitung in Ordnung), `nslookup www.teilekontor.de 192.0.2.53` (Zeitüberschreitung),
## `powershell Get-DnsServerForwarder -ComputerName SRV-DC01`, `Set-DnsServerForwarder -ComputerName SRV-DC01
## -IPAddress 192.168.50.1` (neuer Router), nslookup erneut, Webseite bei Frau Lorenz. `Add-DnsServerForwarder` lässt die
## toten Einträge stehen (Bronze, langsam). Falle: 8.8.8.8 an allen PCs (Fangfrage). Fehlerbild: adm-dns-weiterleitung.

const EXTERN := "www.teilekontor.de"
const ROUTER := "192.168.50.1"
const ALT := ["192.0.2.53", "192.0.2.54"]
const ERREICHBAR := ["192.168.50.1", "9.9.9.9", "1.1.1.1", "8.8.8.8"]

const FRAGEN_450 := [
	{"id": "was", "frage": "Was geht genau nicht?",
		"antwort": "Keine Webseite lädt, auch die Bank nicht. Das Intranet und die Laufwerke gehen aber ganz normal.",
		"notiz": "Internet-Namen gehen nicht, interne schon."},
	{"id": "aenderung", "frage": "Hat sich am Internetanschluss etwas geändert?",
		"antwort": "Letzte Woche sind wir zu einem neuen Anbieter gewechselt, mit neuem Router. Der hat die gleiche Adresse wie der alte, 192.168.50.1.",
		"notiz": "Anbieterwechsel, neuer Router 192.168.50.1."},
	{"id": "alle", "frage": "Betrifft es alle Arbeitsplätze?",
		"antwort": "Ja, alle. Nur Frau Lorenz' Handy im Gäste-WLAN geht.",
		"notiz": "Alle Domänen-PCs betroffen – zentrale Ursache (DNS am DC)."},
	# Fangfrage
	{"id": "google", "falle": true, "frage": "Ich trage an allen PCs einfach 8.8.8.8 als DNS ein.",
		"antwort": "Und dann finden die PCs noch unseren Server? Der Kollege meinte, das Intranet hängt am eigenen DNS.",
		"notiz": "Falle: Domänen-PCs brauchen den DC als DNS."},
]

const ZEILEN_450 := [
	{"id": "fa", "text": "Anfrage: Webseiten laden an allen PCs nicht, Intranet und Laufwerke gehen"},
	{"id": "befund", "text": "Befund: SRV-DC01 leitet an 192.0.2.53/.54 (alter Anbieter) weiter, keine Antwort; ping 8.8.8.8 geht"},
	{"id": "clients", "text": "DNS an allen PCs auf 8.8.8.8 umgestellt"},
	{"id": "add", "text": "Weiterleitung 192.168.50.1 zusätzlich eingetragen, alte Einträge belassen"},
	{"id": "inst", "text": "DNS-Weiterleitung auf SRV-DC01 auf 192.168.50.1 (neuer Router) umgestellt"},
	{"id": "test1", "text": "Test: nslookup www.teilekontor.de über SRV-DC01 antwortet, Webseite bei Frau Lorenz lädt"},
	{"id": "kunde", "text": "Herr Brückner informiert: Anbieterwechsel betrifft auch die DNS-Weiterleitung des Servers"},
]

var weiterleitungen: Array = ["192.0.2.53", "192.0.2.54"]
var befund_ns := false
var befund_intern := false
var befund_fw := false
var ns_ok := false
var web_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Bei uns lädt keine einzige Webseite mehr. Unser Intranet geht aber!"


func auftrag_id() -> String:
	return "4.50"


func titel() -> String:
	return "Auftrag 4.50: „Webseiten gehen nicht, Intranet schon“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_450


func ticket_zeilen() -> Array:
	return ZEILEN_450


func ticket_nr() -> String:
	return "#20261224-450"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	return Kundendomaene.neu()


## Löst SRV-DC01 Internet-Namen auf? Ja, sobald ein erreichbarer Weiterleiter eingetragen ist.
func extern_ok() -> bool:
	for w in weiterleitungen:
		if w in ERREICHBAR:
			return true
	return weiterleitungen.is_empty()   # ohne Weiterleitung fragt der DNS-Server die Stammhinweise


func _arg(al: String, name: String) -> String:
	var i := al.find(name)
	if i < 0:
		return ""
	return al.substr(i + name.length()).strip_edges()


func _ips(s: String) -> Array:
	var r: Array = []
	for t in s.replace(",", " ").replace("\"", " ").replace("'", " ").replace("(", " ").replace(")", " ").replace("@", " ").split(" ", false):
		if t.is_valid_ip_address():
			r.append(t)
		elif t.begins_with("-"):
			break
	return r


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "nslookup" and not args.is_empty():
		var name := str(args[0]).to_lower()
		if name.ends_with("kanzlei-berg.local") or not "." in name or name.is_valid_ip_address():
			if name.begins_with("intranet") and not befund_intern:
				befund_intern = true
				log_event("nslookup intranet: interne Namen gehen")
			return null
		return _nslookup(name, str(args[1]) if args.size() > 1 else "")
	if p == "ping" and ("8.8.8.8" in al or EXTERN in al):
		Game.add_time(4, "netz")
		if EXTERN in al and not extern_ok():
			return "Ping-Anforderung konnte Host \"%s\" nicht finden. Überprüfen Sie den Namen, und versuchen Sie es erneut." % EXTERN
		var ip := "8.8.8.8" if "8.8.8.8" in al else "203.0.113.10"
		var t := "\nPing wird ausgeführt für %s mit 32 Bytes Daten:\n" % (ip if ip == "8.8.8.8" else "%s [%s]" % [EXTERN, ip])
		for i in 4:
			t += "Antwort von %s: Bytes=32 Zeit=14ms TTL=117\n" % ip
		return t + "\nPing-Statistik für %s:\n    Pakete: Gesendet = 4, Empfangen = 4, Verloren = 0 (0%% Verlust)" % ip
	if p != "powershell" or not "dnsserverforwarder" in al:
		return null
	if not "-computername srv-dc01" in al:
		return "%s : Der DNS-Server läuft auf SRV-DC01: -ComputerName SRV-DC01 angeben." % args[0]
	Game.add_time(6, "netz")
	if al.begins_with("get-dnsserverforwarder"):
		if weiterleitungen.any(func(w): return w in ALT) and not befund_fw:
			befund_fw = true
			log_event("Get-DnsServerForwarder: 192.0.2.53, 192.0.2.54 (alter Anbieter)")
		var liste := "{" + ", ".join(weiterleitungen) + "}" if not weiterleitungen.is_empty() else "{}"
		return "\nUseRootHint        : True\nTimeout(s)         : 3\nEnableReordering   : True\nIPAddress          : %s\nReorderedIPAddress : %s" % [liste, liste]
	var ips := _ips(_arg(al, "-ipaddress"))
	if al.begins_with("set-dnsserverforwarder"):
		if ips.is_empty():
			return "Set-DnsServerForwarder : Parameter -IPAddress fehlt."
		weiterleitungen = ips
		log_event("Set-DnsServerForwarder: %s" % ", ".join(ips))
		_tests_zurueck()
		return ""
	if al.begins_with("add-dnsserverforwarder"):
		if ips.is_empty():
			return "Add-DnsServerForwarder : Parameter -IPAddress fehlt."
		for i in ips:
			if not i in weiterleitungen:
				weiterleitungen.append(i)
		log_event("Add-DnsServerForwarder: %s" % ", ".join(ips))
		_tests_zurueck()
		return ""
	if al.begins_with("remove-dnsserverforwarder"):
		for i in ips:
			weiterleitungen.erase(i)
		log_event("Remove-DnsServerForwarder: %s" % ", ".join(ips))
		_tests_zurueck()
		return ""
	return null


func _nslookup(name: String, server: String) -> String:
	Game.add_time(5, "netz")
	if server != "" and server != "srv-dc01" and server != "192.168.50.10":
		if server in ERREICHBAR:
			return "Server:  %s\nAddress:  %s\n\nNicht autorisierende Antwort:\nName:    %s\nAddress:  203.0.113.10" % [server, server, name]
		return "DNS request timed out.\n    timeout was 2 seconds.\nServer:  UnKnown\nAddress:  %s\n\n*** Zeitüberschreitung bei Anforderung an UnKnown." % server
	var t := "Server:  srv-dc01.kanzlei-berg.local\nAddress:  192.168.50.10\n\n"
	if not extern_ok():
		if not befund_ns:
			befund_ns = true
			log_event("nslookup %s: Server failed" % name)
		return t + "*** srv-dc01.kanzlei-berg.local wurde von %s nicht gefunden: Server failed" % name
	if name == EXTERN and _behoben() and not ns_ok:
		ns_ok = true
		log_event("nslookup %s über SRV-DC01: Antwort" % name)
	return t + "Nicht autorisierende Antwort:\nName:    %s\nAddress:  203.0.113.10" % name


func _tests_zurueck() -> void:
	ns_ok = false
	web_ok = false


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Lorenz eine Webseite öffnen lassen", webtest])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func webtest() -> void:
	Game.add_time(60, "fragen")
	if not extern_ok():
		last_line = "Frau Lorenz: „Diese Website ist nicht erreichbar – DNS_PROBE_FINISHED_BAD_CONFIG.“"
	elif weiterleitungen.any(func(w): return w in ALT):
		last_line = "Frau Lorenz: Geht, aber jede neue Seite hängt erst ein paar Sekunden."
	else:
		last_line = "Frau Lorenz: Läuft! Die Bankseite ist auch sofort da."
		if _behoben() and not web_ok:
			web_ok = true
			log_event("Webseite bei Frau Lorenz lädt")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (DNS-Weiterleitung nach Anbieterwechsel)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der Server hat also noch beim alten Anbieter nachgefragt. Daran denkt man beim Wechsel natürlich nicht."
	log_event("Kunde informiert (DNS-Weiterleitung)")
	talk_customer()


func _behoben() -> bool:
	if weiterleitungen.is_empty():
		return true
	for w in weiterleitungen:
		if not w in ERREICHBAR:
			return false
	return true


func _ursache_bekannt() -> bool:
	return befund_ns and befund_fw


func admin_ziel() -> String:
	if not befund_ns:
		return "cmd: nslookup www.teilekontor.de"
	if not befund_fw:
		return "cmd: powershell Get-DnsServerForwarder -ComputerName SRV-DC01"
	if not _behoben():
		return "cmd: powershell Set-DnsServerForwarder -ComputerName SRV-DC01 -IPAddress 192.168.50.1"
	if not ns_ok:
		return "cmd: nslookup www.teilekontor.de"
	if not web_ok:
		return "Am Tresen: Frau Lorenz eine Webseite öffnen lassen."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not _behoben():
		return "Interne Namen beantwortet SRV-DC01 selbst, alles andere fragt er bei seinen Weiterleitungen nach. Wohin zeigen die nach dem Anbieterwechsel?"
	return "nslookup über SRV-DC01 erneut und eine Webseite am Arbeitsplatz testen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"clients":
			return false
		"add":
			return extern_ok() and not _behoben()
		"inst":
			return _behoben() and weiterleitungen == [ROUTER]
		"test1":
			return ns_ok and web_ok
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
	var bronze: bool = extern_ok()
	var silver: bool = _behoben() and ns_ok and web_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Internet-Namen werden wieder aufgelöst"],
		[_behoben(), "Tote Weiterleitungen des alten Anbieters entfernt"],
		[ns_ok and web_ok, "Funktionstest: nslookup über SRV-DC01, Webseite am Arbeitsplatz"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Server failed und alte Weiterleitung belegt"],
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
	var s := "Fragen: was geht (intern ja, Internet-Namen nein), was hat sich geändert (Anbieterwechsel, Router 192.168.50.1), alle PCs betroffen. Kein 8.8.8.8 an den PCs. "
	s += "Admin-PC, cmd: nslookup www.teilekontor.de – Server failed, ping 8.8.8.8 geht. powershell Get-DnsServerForwarder -ComputerName SRV-DC01 – 192.0.2.53/.54 vom alten Anbieter. "
	s += "Set-DnsServerForwarder -ComputerName SRV-DC01 -IPAddress 192.168.50.1. nslookup erneut, Webseite bei Frau Lorenz. Ticket, Herrn Brückner informieren."
	return s
