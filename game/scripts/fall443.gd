class_name Fall443
extends FallAdmin
## Auftrag 4.43: „Neuer Empfangs-PC soll in die Domäne“ – Die Kanzlei Berg hat für die neue Kollegin am Empfang
## einen PC gekauft (Werkbank 2, per VPN im Kundennetz, frisch eingerichtet, Name DESKTOP-7QK2M1, Arbeitsgruppe).
## Er soll nach dem Namensschema PC-EMPFANG-02 heißen und in die Domäne kanzlei-berg.local, Computerkonto in die
## OU „Computer“ (dort greifen die Richtlinien der Kanzlei). Stolperstein: Der DNS-Server des PCs ist der Router
## (192.168.50.1), der die AD-Zone nicht kennt – Add-Computer meldet „Domäne konnte nicht kontaktiert werden“.
## Methode: nslookup kanzlei-berg.local (Non-existent domain), Get-DnsClientServerAddress, Set-DnsClientServerAddress
## auf den DC 192.168.50.10, Add-Computer -NewName … -OUPath … -Credential kanzlei-berg\admin, Neustart,
## nltest /sc_verify, Domänenbenutzer anmelden. Fallen: Hosts-Datei statt DNS (Fangfrage), lokalen Admin als
## Anmeldedaten. Quelle: Microsoft Learn „Add-Computer“. Fehlerbild: adm-domaenenbeitritt. Keine Koordinaten.

const DOMAENE := "kanzlei-berg.local"
const NAME_ALT := "DESKTOP-7QK2M1"
const NAME_SOLL := "PC-EMPFANG-02"
const DNS_ROUTER := "192.168.50.1"
const DNS_DC := "192.168.50.10"
const OU_PFAD := "OU=Computer,DC=kanzlei-berg,DC=local"

const FRAGEN_443 := [
	{"id": "name", "frage": "Wie sollen die PCs bei Ihnen heißen?",
		"antwort": "PC-, dann der Platz und eine laufende Nummer. Der alte am Empfang ist PC-EMPFANG-01, der neue also PC-EMPFANG-02.",
		"notiz": "Namensschema: PC-EMPFANG-02."},
	{"id": "wer", "frage": "Wer arbeitet an dem PC?",
		"antwort": "Erst einmal Frau Lorenz, bis die Neue im Januar anfängt. Ihr Konto gibt es ja schon.",
		"notiz": "Test-Anmeldung mit s.lorenz."},
	{"id": "router", "frage": "Hat jemand am PC schon etwas am Netzwerk eingestellt?",
		"antwort": "Nein, der kam so vom Händler. Kabel rein, Internet geht.",
		"notiz": "Werkseinstellung: DHCP vom Router, DNS = Router."},
	# Fangfrage
	{"id": "hosts", "falle": true, "frage": "Ich trage den Server einfach in die Hosts-Datei ein, dann findet der PC die Domäne.",
		"antwort": "Klingt nach Bastelei. Machen das die anderen PCs auch so?",
		"notiz": "Falle: Hosts-Datei ersetzt keinen AD-DNS (SRV-Einträge)."},
]

const ZEILEN_443 := [
	{"id": "fa", "text": "Auftrag: neuen Empfangs-PC als PC-EMPFANG-02 in kanzlei-berg.local aufnehmen"},
	{"id": "befund", "text": "Befund: DNS-Server 192.168.50.1 (Router), nslookup kanzlei-berg.local – Non-existent domain"},
	{"id": "dns", "text": "DNS-Server auf den DC 192.168.50.10 gestellt (Set-DnsClientServerAddress)"},
	{"id": "hosts", "text": "SRV-DC01 in die Hosts-Datei eingetragen"},
	{"id": "inst", "text": "Add-Computer: PC-EMPFANG-02 in kanzlei-berg.local, OU Computer, neu gestartet"},
	{"id": "test1", "text": "Test: nltest /sc_verify NERR_Success, Frau Lorenz an der Domäne angemeldet"},
	{"id": "kunde", "text": "Kunde informiert: PC aufgenommen, Richtlinien der OU Computer greifen"},
]

var dns := DNS_ROUTER
var name_pc := NAME_ALT
var name_neu := ""               ## Rename ohne Neustart (wirkt erst nach Neustart)
var beitritt_offen := false      ## Add-Computer erfolgreich, Neustart steht aus
var beigetreten := false
var ou := ""                     ## "Computer" oder "Computers" (Standardcontainer)
var befund_dns := false
var befund_ns := false
var dc_fehler := false           ## Add-Computer mit Router-DNS versucht
var geprueft := false            ## nltest /sc_verify nach dem Beitritt
var angemeldet := false


func _init() -> void:
	last_line = "Guten Tag, Brückner von der Kanzlei Berg. Der neue PC für den Empfang ist da – können Sie ihn bei uns in die Domäne aufnehmen?"


func auftrag_id() -> String:
	return "4.43"


func titel() -> String:
	return "Auftrag 4.43: „Neuer Empfangs-PC soll in die Domäne“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_443


func ticket_zeilen() -> Array:
	return ZEILEN_443


func ticket_nr() -> String:
	return "#20261223-443"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg und bestellt die Geräte.", "farbe": Color(0.3, 0.38, 0.5)}


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	super(pc, c13)
	ad_geoeffnet_flag = true
	pc.os_benutzer = "admin"


func _join_args(a: String, key: String) -> String:
	var i := a.find(key)
	if i < 0:
		return ""
	var rest := a.substr(i + key.length()).strip_edges()
	if rest.begins_with("\""):
		var e := rest.find("\"", 1)
		return rest.substr(1, e - 1) if e > 0 else rest.substr(1)
	var sp := rest.find(" ")
	return rest if sp < 0 else rest.substr(0, sp)


## nslookup, Get-/Set-DnsClientServerAddress, Add-Computer, Rename-Computer, nltest über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var a := " ".join(args)
	var al := a.to_lower()
	match prog.to_lower():
		"hostname":
			return name_pc
		"nslookup":
			Game.add_time(5, "netz")
			var ziel := al.strip_edges()
			var server := "Router.kanzlei.box" if dns == DNS_ROUTER else "SRV-DC01.kanzlei-berg.local"
			var t := "Server:  %s\nAddress:  %s\n\n" % [server, dns]
			if dns == DNS_ROUTER and DOMAENE in ziel:
				if not befund_ns:
					befund_ns = true
					log_event("nslookup %s über den Router: Non-existent domain" % ziel)
				return t + "*** %s wurde von %s nicht gefunden: Non-existent domain" % [server, ziel]
			if ziel == DOMAENE or ziel == "srv-dc01." + DOMAENE:
				return t + "Name:    %s\nAddress:  192.168.50.10" % ziel
			return null
		"nltest":
			if al.begins_with("/sc_verify"):
				Game.add_time(5)
				if not beigetreten:
					return "I_NetLogonControl fehlgeschlagen: Status = 1355 0x54b ERROR_NO_SUCH_DOMAIN"
				if not geprueft:
					geprueft = true
					log_event("nltest /sc_verify: NERR_Success")
				return "Flags: b0 HAS_IP  HAS_TIMESERV\nVertrauenswürdiger DC-Name \\\\SRV-DC01.%s\nVerbindungsstatus des vertrauenswürdigen DCs Status = 0 0x0 NERR_Success\nStatus der Vertrauensüberprüfung Status = 0 0x0 NERR_Success\nDer Befehl wurde erfolgreich ausgeführt." % DOMAENE
			return null
		"powershell":
			Game.add_time(5, "netz")
			if al.begins_with("get-dnsclientserveraddress"):
				if dns == DNS_ROUTER and not befund_dns:
					befund_dns = true
					log_event("Get-DnsClientServerAddress: %s (Router)" % dns)
				return "\nInterfaceAlias               Interface Address ServerAddresses\n                             Index     Family\n--------------               --------- ------- ---------------\nEthernet                            12 IPv4    {%s}\nEthernet                            12 IPv6    {}" % dns
			if al.begins_with("set-dnsclientserveraddress"):
				var alias := _join_args(al, "-interfacealias")
				var adr := _join_args(al, "-serveraddresses")
				if alias != "ethernet":
					return "Set-DnsClientServerAddress : Es wurden keine MSFT_DNSClientServerAddress-Objekte gefunden, bei denen die InterfaceAlias-Eigenschaft gleich \"%s\" ist." % alias
				if not adr.is_valid_ip_address():
					return "Set-DnsClientServerAddress : Der Parameter \"ServerAddresses\" erwartet eine IP-Adresse."
				dns = adr
				log_event("DNS-Server: %s" % adr)
				return ""
			if al.begins_with("rename-computer"):
				var n := _join_args(a, "-NewName") if "-NewName" in a else _join_args(al, "-newname").to_upper()
				if n == "":
					return "Rename-Computer : Der Parameter \"NewName\" fehlt."
				name_neu = n.to_upper()
				log_event("Rename-Computer: %s (nach Neustart)" % name_neu)
				return "WARNUNG: Die Änderungen werden nach dem Neustart des Computers %s wirksam." % name_pc
			if al.begins_with("add-computer"):
				if beigetreten or beitritt_offen:
					return "Add-Computer : Der Computer \"%s\" ist bereits Mitglied der Domäne \"%s\"." % [name_pc, DOMAENE]
				var dom := _join_args(al, "-domainname")
				if dom != DOMAENE and dom != "kanzlei-berg":
					return "Add-Computer : Der Parameter \"DomainName\" fehlt oder ist falsch (kanzlei-berg.local)."
				var cred := _join_args(al, "-credential")
				if cred == "":
					return "Add-Computer : Zum Beitreten sind Domänen-Anmeldedaten nötig: -Credential kanzlei-berg\\admin"
				if not cred.begins_with("kanzlei-berg\\"):
					return "Add-Computer : Der Computer \"%s\" konnte der Domäne \"%s\" nicht hinzugefügt werden: Unbekannter Benutzername oder falsches Kennwort.\n(„%s“ ist ein lokales Konto – die Domäne verlangt ein Domänenkonto.)" % [name_pc, DOMAENE, cred]
				if dns != DNS_DC:
					if not dc_fehler:
						dc_fehler = true
						log_event("Add-Computer: Domäne nicht erreichbar (DNS %s)" % dns)
					return "Add-Computer : Der Computer \"%s\" konnte der Domäne \"%s\" nicht hinzugefügt werden: Der angegebene Domänenname existiert nicht oder konnte nicht kontaktiert werden." % [name_pc, DOMAENE]
				var nn := _join_args(a, "-NewName") if "-NewName" in a else _join_args(al, "-newname")
				if nn != "":
					name_neu = nn.to_upper()
				var oup := _join_args(al, "-oupath")
				if oup != "" and oup != OU_PFAD.to_lower():
					return "Add-Computer : Die angegebene Organisationseinheit „%s“ wurde nicht gefunden." % oup
				ou = "Computer" if oup != "" else "Computers"
				beitritt_offen = true
				Game.add_time(30, "netz")
				log_event("Add-Computer: %s, Name %s, Container %s" % [DOMAENE, name_neu if name_neu != "" else name_pc, ou])
				var t2 := "Anmeldeinformationen für %s werden verwendet.\nWARNUNG: Die Änderungen werden nach dem Neustart des Computers %s wirksam." % [cred, name_pc]
				if "-restart" in al and Game.hud and Game.hud.bildschirm:
					Game.hud.bildschirm.os.call_deferred("ausfuehren", "shutdown /r /t 0")
				return t2
			return null
	return null


func on_os_started() -> void:
	super()
	if name_neu != "":
		name_pc = name_neu
	if beitritt_offen and not beigetreten:
		beigetreten = true
		log_event("Neustart: %s ist Mitglied von %s" % [name_pc, DOMAENE])


func os_abgemeldet() -> void:
	Game.add_time(60)
	var os: FensterOS = Game.hud.bildschirm.os if Game.hud and Game.hud.bildschirm else null
	if beigetreten:
		Game.pc.os_benutzer = "kanzlei-berg\\s.lorenz"
		if not angemeldet:
			angemeldet = true
			log_event("Funktionstest: s.lorenz an %s angemeldet" % name_pc)
		if os:
			var gp := "Laufwerk G: verbunden, Kanzlei-Drucker zugeordnet." if ou == "Computer" else "Hinweis: Computer liegt im Standardcontainer „Computers“ – Richtlinien der OU Computer greifen nicht."
			os.call_deferred("meldung", "Anmeldung", "KANZLEI-BERG\\s.lorenz ist angemeldet.\n" + gp, "info")
	elif os:
		os.call_deferred("meldung", "Anmeldung", "Es gibt keine Domäne. Nur lokale Konten (admin).", "fehler")


func informieren_text() -> String:
	return "Herrn Brückner informieren (PC aufgenommen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Sehr gut. Dann kann Frau Lorenz morgen gleich los."
	log_event("Kunde informiert (PC-EMPFANG-02 in der Domäne)")
	talk_customer()


func _behoben() -> bool:
	return beigetreten


func _ursache_bekannt() -> bool:
	return befund_dns and befund_ns


func admin_ziel() -> String:
	if not befund_ns and dns == DNS_ROUTER:
		return "cmd: nslookup kanzlei-berg.local – findet der PC die Domäne?"
	if dns != DNS_DC:
		return "DNS auf den DC: powershell Set-DnsClientServerAddress -InterfaceAlias Ethernet -ServerAddresses 192.168.50.10"
	if not beitritt_offen and not beigetreten:
		return "powershell Add-Computer -DomainName kanzlei-berg.local -NewName PC-EMPFANG-02 -OUPath \"OU=Computer,DC=kanzlei-berg,DC=local\" -Credential kanzlei-berg\\admin"
	if not beigetreten:
		return "Neu starten (shutdown /r /t 0)."
	if not angemeldet:
		return "nltest /sc_verify:kanzlei-berg.local, dann abmelden – Frau Lorenz meldet sich an."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if dns != DNS_DC:
		return "Domänenmitglieder brauchen den DC als DNS-Server: Nur er kennt die Einträge, über die der PC den DC findet."
	if not beigetreten:
		return "Mit -OUPath landet das Computerkonto gleich in der richtigen OU, -NewName benennt ihn mit um."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"dns":
			return dns == DNS_DC
		"hosts":
			return false
		"inst":
			return beigetreten and name_pc == NAME_SOLL and ou == "Computer"
		"test1":
			return geprueft and angemeldet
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
	var bronze: bool = beigetreten
	var richtig: bool = beigetreten and name_pc == NAME_SOLL and ou == "Computer"
	var silver: bool = richtig and geprueft and angemeldet and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and doc.get("dns", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "PC ist Mitglied von kanzlei-berg.local"],
		[richtig, "Name PC-EMPFANG-02, Computerkonto in der OU Computer"],
		[geprueft and angemeldet, "Funktionstest: sicherer Kanal, Domänenbenutzer angemeldet"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Beitritt und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: DNS-Problem vor dem Beitritt belegt"],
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
	var s := "Fragen: Namensschema (PC-EMPFANG-02), wer arbeitet daran (s.lorenz), Netzwerk vom Händler (DNS = Router). Keine Hosts-Datei. "
	s += "cmd: nslookup kanzlei-berg.local – Non-existent domain; powershell Get-DnsClientServerAddress – 192.168.50.1. "
	s += "powershell Set-DnsClientServerAddress -InterfaceAlias Ethernet -ServerAddresses 192.168.50.10. "
	s += "powershell Add-Computer -DomainName kanzlei-berg.local -NewName PC-EMPFANG-02 -OUPath \"OU=Computer,DC=kanzlei-berg,DC=local\" -Credential kanzlei-berg\\admin, neu starten. "
	s += "nltest /sc_verify (NERR_Success), abmelden: Frau Lorenz meldet sich an. Ticket, Herrn Brückner informieren."
	return s
