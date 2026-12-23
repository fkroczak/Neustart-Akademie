class_name Fall330
extends FallAdmin
## Auftrag 3.30: „Kein Internet mehr, seit das VPN-Programm weg ist“ – Meister Schröder hat am Werkstatt-PC (Werkbank 2)
## den fiktiven VPN-Client „TunnelFix“ getestet und wieder deinstalliert. Dessen Layered Service Provider steht noch im
## Winsock-Katalog, die DLL fehlt: ping (ICMP) geht, alles über Sockets (Browser, nslookup, Invoke-WebRequest) scheitert
## mit Fehler 10106. Methode: Fehler lesen, `netsh winsock show catalog` (Eintrag „TunnelFix Layered Service Provider“
## mit fehlendem Anbieterpfad), `netsh winsock reset`, Neustart (`on_os_started()`), Webseite und nslookup erneut.
## Ohne Neustart bleibt der Fehler. `netsh int ip reset` allein hilft nicht. Falle: VPN wieder installieren (Fangfrage).
## Fehlerbild: os-winsock-lsp. Koordinaten: Werkstatt-PC auf Werkbank 2.

const HOST := "www.teilekontor.de"
const FEHLER_10106 := "Der angeforderte Dienstanbieter konnte nicht geladen oder initialisiert werden. (10106)"

const FRAGEN_330 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Der Browser lädt keine Seite, das Mailprogramm findet den Server nicht. Komisch: ping auf 8.8.8.8 geht.",
		"notiz": "Browser und Mail tot, ping geht."},
	{"id": "seit", "frage": "Was wurde zuletzt an dem PC gemacht?",
		"antwort": "Gestern hab ich das VPN-Programm TunnelFix fürs Homeoffice getestet. Gefiel mir nicht, also wieder deinstalliert.",
		"notiz": "TunnelFix VPN installiert und deinstalliert – kurz vor dem Fehler."},
	{"id": "andere", "frage": "Geht das Internet an den anderen PCs?",
		"antwort": "Ja, am Annahme-PC läuft alles.",
		"notiz": "Nur dieser PC – Netz und Firewall in Ordnung."},
	# Fangfrage
	{"id": "vpn", "falle": true, "frage": "Ich installiere TunnelFix einfach wieder, dann geht es bestimmt.",
		"antwort": "Das will ich hier eigentlich nicht mehr drauf haben. Gibt es keinen sauberen Weg?",
		"notiz": "Falle: Software wieder installieren behebt die Ursache nicht."},
]

const ZEILEN_330 := [
	{"id": "fa", "text": "Auftrag: Werkstatt-PC ohne Internet nach Deinstallation von TunnelFix VPN, ping geht"},
	{"id": "befund", "text": "Befund: Fehler 10106, Winsock-Katalog enthält Rest „TunnelFix Layered Service Provider“ (DLL fehlt)"},
	{"id": "vpn", "text": "TunnelFix VPN neu installiert"},
	{"id": "ip", "text": "TCP/IP mit netsh int ip reset zurückgesetzt"},
	{"id": "inst", "text": "Winsock-Katalog mit netsh winsock reset zurückgesetzt, Neustart"},
	{"id": "test1", "text": "Test: Webseite lädt (Invoke-WebRequest Status 200), nslookup antwortet"},
	{"id": "kunde", "text": "Meister informiert: VPN-Reste im Winsock-Katalog, Reset statt Neuinstallation"},
]

var lsp_rest := true
var reset_offen := false
var ip_reset := false
var befund_fehler := false
var befund_katalog := false
var web_ok := false
var ns_ok := false


func _init() -> void:
	last_line = "Mein Rechner kommt nicht mehr ins Internet. Ping geht aber! Kannst du mal schauen?"


func auftrag_id() -> String:
	return "3.30"


func titel() -> String:
	return "Auftrag 3.30: „Kein Internet mehr, seit das VPN-Programm weg ist“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_330


func ticket_zeilen() -> Array:
	return ZEILEN_330


func ticket_nr() -> String:
	return "#20261223-330"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder will am Werkstatt-PC Teile beim Händler bestellen.", "farbe": Color(0.25, 0.35, 0.3)}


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




func on_os_started() -> void:
	super()
	if reset_offen:
		reset_offen = false
		lsp_rest = false
		log_event("Neustart: Winsock-Katalog neu geladen")
	web_ok = false
	ns_ok = false


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "netsh" and al.begins_with("winsock"):
		if "show" in al and "catalog" in al:
			return _katalog()
		if "reset" in al:
			Game.add_time(10, "netz")
			reset_offen = true
			log_event("netsh winsock reset")
			return "\nDer Winsock-Katalog wurde erfolgreich zurückgesetzt.\nSie müssen den Computer neu starten, um den Vorgang abzuschließen."
	if p == "netsh" and (al.begins_with("int ip reset") or al.begins_with("interface ip reset")):
		Game.add_time(10, "netz")
		ip_reset = true
		log_event("netsh int ip reset (TCP/IP)")
		return "\nZurücksetzen von Global, OK!\nZurücksetzen von Schnittstelle, OK!\nZurücksetzen von Unicast-Adresse, OK!\nStarten Sie den Computer neu, um diese Aktion abzuschließen."
	if p == "nslookup" and HOST in al:
		Game.add_time(4, "netz")
		if lsp_rest:
			_fehler_gesehen("nslookup")
			return "*** Socket kann nicht erstellt werden: %s" % FEHLER_10106
		if not ns_ok:
			ns_ok = true
			log_event("nslookup %s: Antwort" % HOST)
		return "Server:  fw.werkstatt.local\nAddress:  10.20.0.1\n\nNicht autorisierende Antwort:\nName:    %s\nAddress:  203.0.113.10" % HOST
	if p == "powershell" and (al.begins_with("invoke-webrequest") or al.begins_with("iwr")) and HOST in al:
		Game.add_time(6, "netz")
		if lsp_rest:
			_fehler_gesehen("Invoke-WebRequest")
			return "Invoke-WebRequest : %s\n    + CategoryInfo          : InvalidOperation: (System.Net.HttpWebRequest:HttpWebRequest)\n      [Invoke-WebRequest], WebException" % FEHLER_10106
		if not web_ok:
			web_ok = true
			log_event("Invoke-WebRequest %s: StatusCode 200" % HOST)
		return "\nStatusCode        : 200\nStatusDescription : OK\nContent           : <!DOCTYPE html><html lang=\"de\"><head><title>Teilekontor – Ersatzteile</title>…\nRawContentLength  : 48211"
	return null


func _fehler_gesehen(wo: String) -> void:
	if not befund_fehler:
		befund_fehler = true
		log_event("%s: Fehler 10106 (Dienstanbieter nicht geladen)" % wo)


func _katalog() -> String:
	Game.add_time(8, "netz")
	var t := ""
	var eintraege: Array = []
	if lsp_rest:
		eintraege.append(["TunnelFix Layered Service Provider", "C:\\Program Files\\TunnelFix\\tflsp64.dll", "1004"])
		if not befund_katalog:
			befund_katalog = true
			log_event("Winsock-Katalog: Rest TunnelFix-LSP, DLL fehlt")
	eintraege.append(["Hyper-V RAW", "%SystemRoot%\\system32\\mswsock.dll", "1001"])
	eintraege.append(["MSAFD Tcpip [TCP/IP]", "%SystemRoot%\\system32\\mswsock.dll", "1002"])
	eintraege.append(["MSAFD Tcpip [UDP/IP]", "%SystemRoot%\\system32\\mswsock.dll", "1003"])
	for e in eintraege:
		t += "\nWinsock-Katalog-Anbietereintrag\n------------------------------------------------------\n"
		t += "Eintragstyp:             %s\n" % ("Mehrstufiger Chaineintrag (32)" if "TunnelFix" in e[0] else "Basisdienstanbieter (32)")
		t += "Beschreibung:            %s\n" % e[0]
		t += "Anbieterpfad:            %s\n" % e[1]
		t += "Katalogeintrags-ID:      %s\n" % e[2]
	return t.strip_edges(false, true)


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
	return "Meister informieren (Winsock-Reste des VPN)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ah, das Programm hat sich ins Netzwerk eingeklinkt und beim Deinstallieren den Haken drin gelassen. Gut, dass es dafür einen Reset gibt."
	log_event("Meister informiert (Winsock)")
	talk_customer()


func _behoben() -> bool:
	return not lsp_rest


func _ursache_bekannt() -> bool:
	return befund_fehler and befund_katalog


func admin_ziel() -> String:
	if not befund_fehler:
		return "cmd: powershell Invoke-WebRequest https://%s" % HOST
	if not befund_katalog:
		return "cmd: netsh winsock show catalog"
	if lsp_rest and not reset_offen:
		return "cmd: netsh winsock reset"
	if lsp_rest:
		return "Neu starten (shutdown /r /t 0), damit der Katalog neu geladen wird."
	if not web_ok:
		return "cmd: powershell Invoke-WebRequest https://%s" % HOST
	if not ns_ok:
		return "cmd: nslookup %s" % HOST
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
	if lsp_rest:
		return "ping nutzt ICMP, Browser und nslookup nutzen Winsock. Fehler 10106 heißt: Ein Eintrag im Winsock-Katalog lädt nicht – netsh winsock show catalog."
	return "Nach dem Neustart Webseite und Namensauflösung prüfen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"vpn":
			return false
		"ip":
			return ip_reset
		"inst":
			return not lsp_rest
		"test1":
			return web_ok and ns_ok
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
	var bronze: bool = _behoben()
	var silver: bool = _behoben() and web_ok and ns_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Winsock-Katalog zurückgesetzt und neu gestartet"],
		[web_ok and ns_ok, "Funktionstest: Webseite lädt, nslookup antwortet"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Fehler 10106 und Katalogeintrag als Ursache belegt"],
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
	var s := "Fragen: was geht nicht (Browser, Mail; ping geht), was wurde geändert (TunnelFix installiert und deinstalliert), andere PCs gehen. TunnelFix nicht wieder installieren. "
	s += "cmd: powershell Invoke-WebRequest https://www.teilekontor.de – Fehler 10106. netsh winsock show catalog – Eintrag „TunnelFix Layered Service Provider“, Anbieterpfad existiert nicht mehr. "
	s += "netsh winsock reset, neu starten (shutdown /r /t 0). Invoke-WebRequest – StatusCode 200, nslookup antwortet. Ticket, Meister informieren."
	return s
