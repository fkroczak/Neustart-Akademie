class_name FensterCmd
extends RefCounted
## Eingabeaufforderung von Fenster OS (cmd). Befehle und Ausgaben wie unter Windows, damit man sie
## am echten Arbeitsplatz wiedererkennt: ipconfig, ping, chkdsk, sfc /scannow, hostname, whoami,
## shutdown, cls, help, exit; GUI-Befehle (diskmgmt.msc …) öffnen die Konsole wie unter Windows.
## Netzwerkdaten kommen aus der Simulation (Game.net): VLAN, Link, Uplink.

const SCHWARZ := Color(0.05, 0.05, 0.06)
const HELL := Color(0.8, 0.8, 0.8)
const MAX_ZEILEN := 400


## Fenster der Eingabeaufforderung, in dem gerade ein Befehl läuft (für Fälle mit eigener Umgebung je Fenster, 3.22).
static var fenster_aktuell: FensterOSFenster = null


## Fenster der Eingabeaufforderung bauen.
static func oeffnen(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Eingabeaufforderung", "konsole")
	f.custom_minimum_size = Vector2(760, 430)
	var grund := PanelContainer.new()
	grund.add_theme_stylebox_override("panel", FensterOSFenster.stil(SCHWARZ, 2))
	grund.size_flags_vertical = Control.SIZE_EXPAND_FILL
	f.inhalt.add_child(grund)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	grund.add_child(v)
	var rollen := ScrollContainer.new()
	rollen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rollen.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(rollen)
	var ausgabe := Label.new()
	ausgabe.add_theme_font_override("font", schrift())
	ausgabe.add_theme_font_size_override("font_size", 13)
	ausgabe.add_theme_color_override("font_color", HELL)
	ausgabe.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rollen.add_child(ausgabe)
	var zeile := HBoxContainer.new()
	zeile.add_theme_constant_override("separation", 0)
	v.add_child(zeile)
	var prompt := Label.new()
	prompt.add_theme_font_override("font", schrift())
	prompt.add_theme_font_size_override("font_size", 13)
	prompt.add_theme_color_override("font_color", HELL)
	zeile.add_child(prompt)
	var feld := LineEdit.new()
	feld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	feld.add_theme_font_override("font", schrift())
	feld.add_theme_font_size_override("font_size", 13)
	feld.add_theme_color_override("font_color", HELL)
	feld.add_theme_color_override("caret_color", HELL)
	var leer := StyleBoxEmpty.new()
	feld.add_theme_stylebox_override("normal", leer)
	feld.add_theme_stylebox_override("focus", leer)
	zeile.add_child(feld)
	f.set_meta("fokus", feld)
	f.set_meta("ausgabe", ausgabe)
	var start := "Fenster OS [Version 11.4.2610]\n(c) Kronwerk Software. Alle Rechte vorbehalten.\n\n"
	ausgabe.text = start
	prompt.text = _pfad(os) + ">"
	feld.text_submitted.connect(func(t: String):
		feld.text = ""
		var zeile_vorher := prompt.text
		var antwort := ausfuehren(os, t, f)
		prompt.text = FensterCmdBasis.arbeitsordner(os, f) + ">"   # cd wechselt den Arbeitsordner
		if antwort == "\f":
			ausgabe.text = ""
		else:
			ausgabe.text += zeile_vorher + t + "\n" + antwort + ("\n" if antwort != "" else "")
		var zeilen := ausgabe.text.split("\n")
		if zeilen.size() > MAX_ZEILEN:
			ausgabe.text = "\n".join(zeilen.slice(zeilen.size() - MAX_ZEILEN))
		rollen.set_deferred("scroll_vertical", 1000000))
	if Game.fall and Game.fall.has_method("cmd_geoeffnet"):
		Game.fall.cmd_geoeffnet(f)   # z. B. Umgebung des neuen Fensters (3.22)
	return f


## smartctl (smartmontools, Open Source): liest die SMART-Werte der System-HDD.
## Der Bericht steht in der Eingabeaufforderung, nicht im Vollbild.
static func smart(pc) -> String:
	if pc == null or not pc.has_method("smart_verfuegbar") or not pc.smart_verfuegbar():
		return "smartctl 7.4 (smartmontools)\n/dev/sda: Gerätetyp nicht erkannt. Mit -d den Typ angeben (z. B. -d nvme)."
	pc.smart_anzeigen()
	var t: String = pc.speicher.smart_text()
	pc.smart_offen = false
	var zeilen := t.split("\n")
	return "smartctl 7.4 (smartmontools)\n=== START OF READ SMART DATA SECTION ===\n" + "\n".join(zeilen.slice(1))


## Eingabeaufforderung öffnen und gleich einen Befehl ausführen (Startmenü-Eintrag einer Kommandozeilen-App).
static func oeffnen_mit(os, befehl: String) -> FensterOSFenster:
	var f := oeffnen(os)
	var feld: LineEdit = f.get_meta("fokus")
	feld.text_submitted.emit.call_deferred(befehl)
	return f


static func schrift() -> Font:
	var s := SystemFont.new()
	s.font_names = PackedStringArray(["Consolas", "Cascadia Mono", "DejaVu Sans Mono", "Liberation Mono", "monospace"])
	return s


static func _pfad(os) -> String:
	return "C:\\Users\\%s" % (str(os.pc.os_benutzer) if os.pc else "benutzer")


## Einen Befehl ausführen und die Ausgabe liefern ("\f" = Bildschirm löschen).
static func ausfuehren(os, eingabe: String, fenster: FensterOSFenster = null) -> String:
	fenster_aktuell = fenster
	var z: Array = FensterBefehle.zerlegen(eingabe)
	var prog: String = z[0]
	var args: Array = z[1]
	if prog == "":
		return ""
	if Game.fall and Game.fall.has_method("cmd_eingabe"):
		Game.fall.cmd_eingabe(eingabe)
	if prog in ["shutdown"] or FensterBefehle.finden(prog) != null:
		return os.ausfuehren(eingabe, false)   # protokolliert selbst
	if Game.fall:
		Game.fall.log_event("cmd: " + eingabe.strip_edges())
	os.meldungen.append(eingabe.strip_edges())
	os.befehl_ausgefuehrt.emit(eingabe.strip_edges())
	Game.add_time(2)
	if Game.fall and Game.fall.has_method("cmd_eigen"):
		var eigen = Game.fall.cmd_eigen(prog, args)
		if eigen != null:
			return str(eigen)
	match prog:
		"cls":
			return "\f"
		"exit":
			if fenster:
				fenster.schliessen()
			return ""
		"help", "hilfe":
			return "Befehle (Auswahl):\nCD         Zeigt den Namen des aktuellen Verzeichnisses an bzw. wechselt es.\nCHKDSK     Überprüft einen Datenträger und zeigt einen Statusbericht an.\nCLS        Löscht den Bildschirminhalt.\nDATE       Zeigt das Datum an (/t).\nDEL        Löscht Dateien (z. B. %systemroot%\\system32\\spool\\printers\\*.*).\nDIR        Listet die Dateien und Unterverzeichnisse eines Verzeichnisses auf.\nECHO       Zeigt Meldungen an, z. B. echo %PATH%.\nEXIT       Beendet die Eingabeaufforderung.\nGETMAC     Zeigt die MAC-Adresse der Netzwerkkarte.\nGPRESULT   Zeigt die angewendeten Gruppenrichtlinien (/s Computer /user Name /r).\nHOSTNAME   Zeigt den Computernamen an.\nIPCONFIG   Zeigt die IP-Konfiguration an (/all, /flushdns, /displaydns).\nNET        Dienste, Konten und Verbindungen (net start, net user, net use).\nNETSTAT    Zeigt aktive Verbindungen und offene Ports (-ano).\nNSLOOKUP   Fragt einen DNS-Server nach einem Namen.\nPATH       Zeigt den Suchpfad für Programme an.\nPING       Prüft, ob ein anderer Computer erreichbar ist.\nPOWERCFG   Energieschemas und Standbymodi (/l, /a).\nROUTE      Zeigt die Routingtabelle (route print).\nSC         Fragt Dienste ab (sc query).\nSET        Zeigt oder setzt Umgebungsvariablen.\nTRACERT    Zeigt den Weg (Hops) zu einem Ziel.\nROBOCOPY   Kopiert Dateien und Verzeichnisse (Datensicherung).\nSFC        Überprüft die Systemdateien (/scannow).\nSHUTDOWN   Fährt den Computer herunter oder startet ihn neu.\nSYSTEMINFO Zeigt die Systemkonfiguration an.\nTASKLIST   Zeigt die laufenden Prozesse an.\nTIME       Zeigt die Uhrzeit an (/t).\nTYPE       Zeigt den Inhalt einer Textdatei an.\nVER        Zeigt die Version von Fenster OS an.\nWHOAMI     Zeigt den angemeldeten Benutzer an.\n\nKonsolen starten wie unter Windows, z. B. diskmgmt.msc, devmgmt.msc, appwiz.cpl."
		"smartctl":
			return smart(os.pc)
		"robocopy":
			if Game.fall and Game.fall.has_method("robocopy"):
				return Game.fall.robocopy(args)
			if args.size() < 2:
				return "ROBOCOPY Quelle Ziel [/E]\n  /E  kopiert Unterverzeichnisse, auch leere."
			return "FEHLER 3 (0x00000003) Zielverzeichnis wird erstellt %s\nDas System kann den angegebenen Pfad nicht finden." % args[1]
		"ver":
			return "\nFenster OS [Version 11.4.2610]"
		"hostname":
			return hostname(os.pc)
		"whoami":
			return "%s\\%s" % [hostname(os.pc).to_lower(), str(os.pc.os_benutzer) if os.pc else "benutzer"]
		"ipconfig":
			if "/flushdns" in args:
				if Kundendomaene.aktiv:
					Kundendomaene.aktiv.dns.cache_leeren()
				if Game.fall and Game.fall.has_method("dns_geleert"):
					Game.fall.dns_geleert()
				return "\nFenster-OS-IP-Konfiguration\n\nDer DNS-Auflösungscache wurde geleert."
			if "/release" in args:
				Game.add_time(5)
				if Game.net:
					Game.net.fremd_lease = false
				return "\nFenster-OS-IP-Konfiguration\n\nEthernet-Adapter Ethernet:\n\n   Verbindungsspezifisches DNS-Suffix:\n   IPv4-Adresse wurde freigegeben (0.0.0.0)."
			if "/renew" in args:
				Game.add_time(10)
				if Game.net and int(Game.net.pc_status(os.pc).get("vlan", 0)) == 20 and str(os.pc.get("ip_fest")) == "":
					Game.net.fremd_lease = Game.net.fremd_dhcp_aktiv()
					if Game.fall and Game.fall.has_method("dhcp_erneuert"):
						Game.fall.dhcp_erneuert(Game.net.fremd_lease)
				if Game.net and Game.net.dhcp and int(Game.net.pc_status(os.pc).get("vlan", 0)) == 20:
					if not Game.net.dhcp.anfordern(hostname(os.pc), _mac(os.pc)):
						return "\nFenster-OS-IP-Konfiguration\n\nBeim Erneuern der Schnittstelle Ethernet ist folgender Fehler aufgetreten:\nDas Zeitlimit für die Semaphore wurde erreicht."
				return ipconfig(os.pc, false)
			if "/displaydns" in args:
				if Kundendomaene.aktiv:
					return Kundendomaene.aktiv.dns.displaydns()
				return "\nFenster-OS-IP-Konfiguration\n"
			return ipconfig(os.pc, "/all" in args)
		"gpresult":
			return FensterGPO.gpresult(args)
		"nslookup":
			return nslookup(os.pc, str(args[0]) if not args.is_empty() else "")
		"ping":
			if args.is_empty():
				return "Syntax: ping [-n Anzahl] Zielname"
			return ping(os.pc, str(args[args.size() - 1]))
		"net":
			var nb = FensterCmdBasis.ausfuehren(os, "net", args, "", fenster)   # net use, net user, net localgroup, net start
			if nb != null:
				return str(nb)
			return net_befehl(args)
		"del", "erase":
			return del_befehl(args)
		"tracert":
			return tracert(os.pc, str(args[args.size() - 1]) if not args.is_empty() else "")
		"chkdsk":
			Game.add_time(90)    # schreibgeschützte Prüfung einer SSD: rund 1–2 Minuten
			return chkdsk()
		"sfc":
			if not "/scannow" in args:
				return "Syntax: sfc /scannow\n  /scannow  Überprüft alle geschützten Systemdateien und repariert sie, wenn möglich."
			Game.add_time(600)   # sfc /scannow dauert real etwa 10 Minuten
			if Game.fall and Game.fall.has_method("sfc_ausgefuehrt"):
				Game.fall.sfc_ausgefuehrt()
			return sfc()
	# Grundbefehle (echo, set, cd, dir, systeminfo, netstat …), die auf jedem PC gehen
	var roh := eingabe.strip_edges()
	roh = roh.substr(roh.find(" ") + 1) if " " in roh else ""
	var basis = FensterCmdBasis.ausfuehren(os, prog, args, roh, fenster)
	if basis != null:
		return str(basis)
	return "Der Befehl \"%s\" ist entweder falsch geschrieben oder\nkonnte nicht gefunden werden." % eingabe.strip_edges().split(" ")[0]


## nslookup fragt den DNS-Server direkt (ohne Cache). Mit Kundendomäne: SRV-DC01 per VPN.
static func nslookup(pc, name: String) -> String:
	if name == "":
		return "Syntax: nslookup Name\n(Der interaktive Modus wird hier nicht unterstützt.)"
	var d := ip_daten(pc)
	if d.get("art", "") != "dhcp":
		return "DNS request timed out.\n    timeout was 2 seconds.\nServer:  UnKnown\nAddress:  %s\n\n*** Zeitüberschreitung bei Anforderung an UnKnown." % d.get("dns", "")
	var t := ""
	var da := dns_art(str(d.get("dns", "")))
	if da == "keiner" and not Kundendomaene.aktiv:
		t = "DNS request timed out.\n    timeout was 2 seconds.\nServer:  UnKnown\nAddress:  %s\n\nDNS request timed out.\n    timeout was 2 seconds.\n*** Zeitüberschreitung bei Anforderung an UnKnown." % d["dns"]
	elif Kundendomaene.aktiv and (KundenDNS.kurzname(name) != "" or name.begins_with("192.168.50.")):
		t = Kundendomaene.aktiv.dns.nslookup(name)
	else:
		var r := _ziel(name, d)
		t = "Server:  UnKnown\nAddress:  %s\n\n" % d["dns"]
		if r.is_empty() or r[1] == "lokal":
			t += "*** %s wurde von UnKnown nicht gefunden: Non-existent domain" % name
		else:
			t += "Nicht autorisierende Antwort:\nName:    %s\nAddress:  %s" % [name, r[0]]
	if Game.fall and Game.fall.has_method("nslookup_ausgefuehrt"):
		Game.fall.nslookup_ausgefuehrt(name, t)
	return t


static func hostname(pc) -> String:
	return "PC-%s" % (str(pc.os_benutzer).to_upper() if pc else "WERKSTATT")


## DNS-Server im Werkstattnetz: Firewall 10.20.0.1 / 10.30.0.1 (löst interne und Internet-Namen auf),
## öffentlicher Resolver (Dokumentationsadresse, nur Internet-Namen), alles andere antwortet nicht (5.6).
const DNS_OEFFENTLICH := "203.0.113.53"


static func dns_art(dns: String) -> String:
	if dns in ["10.20.0.1", "10.30.0.1"]:
		return "intern"
	if dns == DNS_OEFFENTLICH:
		return "extern"
	return "keiner"


static func _intern_name(z: String) -> bool:
	return not "." in z or z.ends_with(".werkstatt.local") or z.ends_with(".gast.local")


## IP-Daten aus dem Netzwerkstatus: {art, ip, maske, gateway, dns}. art: "getrennt", "apipa", "dhcp".
## Ein fest eingetragener DNS-Server (OfficePC.dns_fest) ersetzt den vom DHCP gelieferten.
static func ip_daten(pc) -> Dictionary:
	var d := _ip_daten(pc)
	var dns_f: String = str(pc.get("dns_fest")) if pc != null and pc.get("dns_fest") != null else ""
	if dns_f != "" and d.get("art", "") == "dhcp":
		d["dns"] = dns_f
		d["dns_statisch"] = true
	return d


static func _ip_daten(pc) -> Dictionary:
	if pc != null and adapter_name(pc) == "":
		return {"art": "kein_adapter"}
	if pc == null or Game.net == null:
		return {"art": "getrennt"}
	var st: Dictionary = Game.net.pc_status(pc)
	if not st["link"]:
		return {"art": "getrennt"}
	match int(st["vlan"]):
		20:
			var fest: String = str(pc.get("ip_fest")) if pc != null and pc.get("ip_fest") != null else ""
			if fest != "":
				var dr: Drucker = Game.net.drucker
				if dr != null and dr.ip == fest:
					# Adresskonflikt (5.5): Fenster OS verwirft die Adresse und nimmt eine APIPA-Adresse, wie Windows
					return {"art": "apipa", "ip": "169.254.81.23", "maske": "255.255.0.0", "gateway": "", "dns": "", "vlan": 20, "duplikat": fest}
				var gw: String = str(pc.get("gw_fest")) if pc.get("gw_fest") != null else "10.20.0.1"
				var sf = pc.get("suffix_fest")
				return {"art": "dhcp", "statisch": true, "ip": fest, "maske": "255.255.255.0", "gateway": gw, "dns": "10.20.0.1",
					"suffix": str(sf) if sf != null else "", "kurz_aus": sf != null and str(sf) == "", "vlan": 20}
			if Game.net.fremd_lease:
				# Lease vom fremden DHCP-Server (Heimrouter, 5.9)
				return {"art": "dhcp", "ip": "192.168.178.23", "maske": "255.255.255.0", "gateway": "192.168.178.1", "dns": "192.168.178.1", "suffix": "heimnetz", "vlan": 20, "fremd": true}
			if Game.net.dhcp != null:
				var dh: WerkstattDHCP = Game.net.dhcp
				dh.automatisch(hostname(pc), _mac(pc))
				if dh.meine < 0:
					return {"art": "apipa", "ip": "169.254.81.23", "maske": "255.255.0.0", "gateway": "", "dns": "", "vlan": 20}
				return {"art": "dhcp", "ip": dh.ip_text(dh.meine), "maske": "255.255.255.0", "gateway": "10.20.0.1", "dns": "10.20.0.1", "suffix": "werkstatt.local", "vlan": 20}
			return {"art": "dhcp", "ip": "10.20.0.57", "maske": "255.255.255.0", "gateway": "10.20.0.1", "dns": "10.20.0.1", "suffix": "werkstatt.local", "vlan": 20}
		30:
			return {"art": "dhcp", "ip": "10.30.0.112", "maske": "255.255.255.0", "gateway": "10.30.0.1", "dns": "10.30.0.1", "suffix": "gast.local", "vlan": 30}
	# Link, aber kein DHCP-Server im Netz: automatische private Adresse (APIPA)
	return {"art": "apipa", "ip": "169.254.81.23", "maske": "255.255.0.0", "gateway": "", "dns": ""}


## Name des Netzwerkadapters, den das OS nutzt ("" = keiner funktioniert, z. B. Code 10).
static func adapter_name(pc) -> String:
	if pc != null and pc.has_method("nic_name"):
		return pc.nic_name()
	return "Kronwerk Gigabit-Netzwerkadapter"


## Jede Netzwerkkarte hat ihre eigene MAC-Adresse.
static func _mac(pc) -> String:
	return "02-6E-77-30-91-A4" if adapter_name(pc) == Netzwerkkarte.KARTE else "02-4B-57-1A-3C-5E"


static func ipconfig(pc, alles: bool) -> String:
	var d := ip_daten(pc)
	if Game.fall and Game.fall.has_method("ipconfig_ausgefuehrt"):
		Game.fall.ipconfig_ausgefuehrt(d)
	var t := "\nFenster-OS-IP-Konfiguration\n\n"
	if alles:
		t += "   Hostname  . . . . . . . . . . . . : %s\n   Knotentyp . . . . . . . . . . . . : Hybrid\n\n" % hostname(pc)
	if d["art"] == "kein_adapter":
		return t   # kein betriebsbereiter Adapter: ipconfig listet nichts
	t += "Ethernet-Adapter Ethernet:\n\n"
	if d["art"] == "getrennt":
		t += "   Medienstatus. . . . . . . . . . . : Medium getrennt\n   Verbindungsspezifisches DNS-Suffix:\n"
		if alles:
			t += "   Beschreibung. . . . . . . . . . . : %s\n   Physische Adresse . . . . . . . . : %s\n   DHCP aktiviert. . . . . . . . . . : Ja\n" % [adapter_name(pc), _mac(pc)]
		return t
	t += "   Verbindungsspezifisches DNS-Suffix: %s\n" % d.get("suffix", "")
	if alles:
		var dhcp_an: bool = not d.get("statisch", false) and not d.has("duplikat")
		t += "   Beschreibung. . . . . . . . . . . : %s\n   Physische Adresse . . . . . . . . : %s\n   DHCP aktiviert. . . . . . . . . . : %s\n   Autokonfiguration aktiviert . . . : Ja\n" % [adapter_name(pc), _mac(pc), "Ja" if dhcp_an else "Nein"]
	t += "   Verbindungslokale IPv6-Adresse  . : fe80::4b57:1aff:fe3c:5e%12\n"
	if d.has("duplikat") and alles:
		t += "   IPv4-Adresse  . . . . . . . . . . : %s(Duplikat)\n   Autokonfiguration IPv4-Adresse  . : %s(Bevorzugt)\n" % [d["duplikat"], d["ip"]]
	elif d["art"] == "apipa":
		t += "   Autokonfiguration IPv4-Adresse  . : %s\n" % d["ip"]
	else:
		t += "   IPv4-Adresse  . . . . . . . . . . : %s\n" % d["ip"]
	t += "   Subnetzmaske  . . . . . . . . . . : %s\n" % d["maske"]
	t += "   Standardgateway . . . . . . . . . : %s\n" % d["gateway"]
	if alles:
		if d["art"] == "dhcp" and not d.get("statisch", false):
			t += "   DHCP-Server . . . . . . . . . . . : %s\n" % d["gateway"]
			if d.get("fremd", false):
				t += "   Lease erhalten. . . . . . . . . . : Dienstag, 22. Dezember 2026 08:12:40\n"
		t += "   DNS-Server  . . . . . . . . . . . : %s\n" % d["dns"]
	return t


## Ziel auflösen: [ip, art] mit art "gateway", "server", "internet", "lokal"; [] = Name unbekannt.
static func _ziel(ziel: String, d: Dictionary) -> Array:
	var z := ziel.to_lower()
	if z in ["localhost", "127.0.0.1"]:
		return ["127.0.0.1", "lokal"]
	if z == str(d.get("gateway", "-")):
		return [z, "gateway"]
	# Kundennetz per VPN (Kapitel 4): Namen über den DNS-Cache bzw. SRV-DC01
	if Kundendomaene.aktiv and d.get("art", "") == "dhcp":
		if z.begins_with("192.168.50."):
			return [z, "kunde"]
		if KundenDNS.kurzname(z) != "":
			var ip := Kundendomaene.aktiv.dns.aufloesen(z)
			return [ip, "kunde"] if ip != "" else []
	# Namen brauchen einen DNS-Server, der antwortet (5.6); der öffentliche kennt keine internen Namen
	if not z.is_valid_ip_address() and d.get("art", "") == "dhcp" and not d.get("dns", "") in ["", "10.20.0.1", "10.30.0.1"]:
		var da := dns_art(str(d["dns"]))
		if da == "keiner" or (da == "extern" and _intern_name(z)):
			return []
	# Ohne DNS-Suffix hängt Fenster OS nichts an Kurznamen an: „fs01“ findet der DNS nicht, „fs01.werkstatt.local“ schon (5.14)
	if d.get("kurz_aus", false) and not "." in z and not z.is_valid_ip_address():
		return []
	var dr: Drucker = Game.net.drucker if Game.net else null
	if dr != null and (z in ["werkstatt-laser", "werkstatt-laser.werkstatt.local", Drucker.FEST] or z == dr.ip):
		return [z if z.is_valid_ip_address() else Drucker.FEST, "drucker"]
	if z in ["fs01", "fs01.werkstatt.local", "10.20.0.10"]:
		return ["10.20.0.10", "server"]
	if z.is_valid_ip_address():
		return [z, "server" if z.begins_with("10.") else "internet"]
	if "." in z and d.get("art", "") == "dhcp" and Game.net.uplink_ok():
		return ["203.0.113.10", "internet"]   # Adressbereich für Dokumentation (RFC 5737)
	return []


const HOSTS_PFAD := "C:\\Windows\\System32\\drivers\\etc\\hosts"
const HOSTS_STANDARD := "# Hosts-Datei von Fenster OS\n#\n# Ordnet Hostnamen IP-Adressen zu. Einträge hier gehen dem DNS vor.\n# Jede Zeile: IP-Adresse, mindestens ein Leerzeichen, Hostname.\n# Kommentare beginnen mit #.\n#\n# localhost wird vom DNS selbst aufgelöst.\n#    127.0.0.1       localhost\n#    ::1             localhost\n"


static func hosts_text(pc) -> String:
	var h: String = str(pc.get("hosts_datei")) if pc != null and pc.get("hosts_datei") != null else ""
	return h if h != "" else HOSTS_STANDARD


## IP-Adresse aus der Hosts-Datei für einen Namen, sonst "" (5.12).
static func hosts_ip(pc, name: String) -> String:
	var n := name.to_lower()
	for zeile in hosts_text(pc).split("\n"):
		var z := zeile.get_slice("#", 0).strip_edges().replace("\t", " ")
		if z == "":
			continue
		var teile := Array(z.split(" ", false))
		if teile.size() >= 2 and str(teile[0]).is_valid_ip_address():
			for t in teile.slice(1):
				if str(t).to_lower() == n:
					return str(teile[0])
	return ""


static func ping(pc, ziel: String) -> String:
	var d := ip_daten(pc)
	var r := _ziel(ziel, d)
	var h := hosts_ip(pc, ziel) if not ziel.is_valid_ip_address() else ""
	if h != "":
		# Hosts-Datei geht dem DNS vor (5.12); eine alte Adresse antwortet nicht mehr
		r = [h, "server" if h == "10.20.0.10" else ("alt" if h.begins_with("10.") else "internet")]
	if not ziel.is_valid_ip_address() and Game.fall and Game.fall.has_method("ping_name"):
		Game.fall.ping_name(ziel.to_lower(), not r.is_empty(), r[1] if not r.is_empty() else "")
	if r.is_empty():
		return "Ping-Anforderung konnte Host \"%s\" nicht finden. Überprüfen Sie den Namen, und versuchen Sie es erneut." % ziel
	var ip: String = r[0]
	var kopf := "\nPing wird ausgeführt für %s mit 32 Bytes Daten:\n" % (ip if ip == ziel else "%s [%s]" % [ziel, ip])
	if r[1] != "lokal" and d["art"] != "dhcp":
		_melden(r[1], false)
		return kopf + "PING: Fehler bei der Übertragung. Allgemeiner Fehler.\n".repeat(4) + _statistik(ip, 0)
	if d.get("fremd", false) and r[1] != "lokal":
		# Fremde Lease (5.9): Der Heimrouter antwortet selbst, kennt aber weder Server noch Internet (kein WAN)
		if r[1] == "gateway":
			_melden(r[1], true)
			return kopf + ("Antwort von %s: Bytes=32 Zeit<1ms TTL=64\n" % ip).repeat(4) + _statistik(ip, 4, "<1ms")
		_melden(r[1], false)
		return kopf + "Antwort von 192.168.178.1: Zielnetz nicht erreichbar.\n".repeat(4) + _statistik(ip, 4)
	if r[1] in ["internet", "gateway"] and not gateway_ok(d) and not Game.net.sturm():
		# Gateway antwortet nicht auf ARP: Fenster OS meldet wie Windows „Zielhost nicht erreichbar“ von der eigenen Adresse
		_melden(r[1], false)
		return kopf + ("Antwort von %s: Zielhost nicht erreichbar.\n" % d["ip"]).repeat(4) + _statistik(ip, 4)
	var erreichbar := true
	var zeit := "<1ms"
	var ttl := 128
	match r[1]:
		"gateway":
			ttl = 64
		"drucker":
			ttl = 64
			erreichbar = int(d.get("vlan", 0)) == 20 and Game.net.drucker.erreichbar(ip)
		"server":
			erreichbar = int(d.get("vlan", 0)) == 20   # Gäste-VLAN darf nicht auf den Werkstatt-Server
			if Game.fall and Game.fall.has_method("server_online"):
				erreichbar = erreichbar and Game.fall.server_online()   # Notfall 8.2: fs01 ausgefallen
		"alt":
			erreichbar = false   # Adresse aus der Hosts-Datei: der alte Server ist abgeschaltet
		"internet":
			erreichbar = Game.net.uplink_ok()
			zeit = "=12ms"
			ttl = 117
		"kunde":
			erreichbar = Kundendomaene.aktiv.dns.ist_online(ip)
			zeit = "=18ms"   # über den VPN-Tunnel
			ttl = 127
	if Game.net.sturm() and r[1] != "lokal":
		erreichbar = false   # Broadcast-Sturm: Netz überlastet (5.4)
	_melden(r[1], erreichbar)
	if r[1] == "kunde" and Game.fall and Game.fall.has_method("kunde_ping"):
		Game.fall.kunde_ping(ziel, ip, erreichbar)
	var t := kopf
	for i in 4:
		t += ("Antwort von %s: Bytes=32 Zeit%s TTL=%d\n" % [ip, zeit, ttl]) if erreichbar else "Zeitüberschreitung der Anforderung.\n"
	return t + _statistik(ip, 4 if erreichbar else 0, zeit)


static func _spooler() -> Druckspooler:
	return Game.net.drucker.spooler if Game.net and Game.net.drucker else null


## net start / net stop für den Dienst Druckwarteschlange („spooler“), wie unter Windows (6.5).
static func net_befehl(args: Array) -> String:
	if args.is_empty() or not args[0] in ["start", "stop"]:
		return "Die Syntax dieses Befehls lautet:\n\nNET\n    [ ACCOUNTS | COMPUTER | CONFIG | CONTINUE | FILE | GROUP | HELP |\n      HELPMSG | LOCALGROUP | PAUSE | SESSION | SHARE | START |\n      STATISTICS | STOP | TIME | USE | USER | VIEW ]"
	if args.size() < 2:
		return "Die Syntax dieses Befehls lautet:\n\nNET STOP\nDienst"
	var dienst := " ".join(args.slice(1)).replace("\"", "")
	if not dienst in ["spooler", "druckwarteschlange"]:
		return "Der Dienstname ist ungültig.\n\nWeitere Hilfe erhalten Sie, indem Sie NET HELPMSG 2185 eingeben."
	var sp := _spooler()
	var an: bool = args[0] == "start"
	var laeuft: bool = sp.dienst_an if sp else true
	if an == laeuft:
		return "Der angeforderte Dienst wurde bereits gestartet." if an else "Der Druckwarteschlange-Dienst wurde nicht gestartet."
	if sp:
		sp.dienst_setzen(an)
	return "Druckwarteschlange wird %s.\nDruckwarteschlange wurde erfolgreich %s." % (["gestartet", "gestartet"] if an else ["beendet", "beendet"])


## del: nur der Spool-Ordner ist hier sinnvoll; andere Pfade gibt es auf dem Werkstatt-PC nicht.
static func del_befehl(args: Array) -> String:
	var pfad := ""
	for a in args:
		if not str(a).begins_with("/"):
			pfad = str(a)
	if pfad == "":
		return "Die Syntax für den Dateinamen, Verzeichnisnamen oder die Datenträgerbezeichnung ist falsch."
	var p := pfad.replace("%systemroot%", "c:\\windows").replace("%windir%", "c:\\windows")
	if "spool\\printers" in p:
		var sp := _spooler()
		if sp == null:
			return "Die Datei wurde nicht gefunden."
		return sp.dateien_loeschen()
	return "Die Datei \"%s\" wurde nicht gefunden." % pfad


## Liegt das Standardgateway im Werkstatt-VLAN auf der Firewall? Ein falsch eingetragenes (z. B. der alte Router .254)
## antwortet nicht (5.8). Gäste-VLAN und Kundennetz: immer richtig.
static func gateway_ok(d: Dictionary) -> bool:
	if int(d.get("vlan", 0)) != 20:
		return true
	return str(d.get("gateway", "")) == "10.20.0.1"


## tracert wie unter Windows: Hops bis zum Ziel; mit falschem Gateway endet es sofort am eigenen PC (5.8).
static func tracert(pc, ziel: String) -> String:
	if ziel == "":
		return "Syntax: tracert Zielname"
	var d := ip_daten(pc)
	var r := _ziel(ziel, d)
	if r.is_empty():
		return "Der Zielname %s konnte nicht aufgelöst werden." % ziel
	Game.add_time(15)
	var ip: String = r[0]
	var t := "\nRouteverfolgung zu %s über maximal 30 Hops\n\n" % (ip if ip == ziel else "%s [%s]" % [ziel, ip])
	var ok := true
	if r[1] == "lokal":
		t += "  1    <1 ms    <1 ms    <1 ms  %s\n" % ip
	elif d.get("art", "") != "dhcp":
		t += "Übertragung fehlgeschlagen. Allgemeiner Fehler.\n"
		ok = false
	elif Game.net.sturm():
		t += "  1     *        *        *     Zeitüberschreitung der Anforderung.\n  2     *        *        *     Zeitüberschreitung der Anforderung.\n"
		ok = false
	elif r[1] in ["server", "drucker"] or (r[1] == "gateway" and gateway_ok(d)):
		t += "  1    <1 ms    <1 ms    <1 ms  %s\n" % ip
	elif r[1] == "internet" or r[1] == "gateway":
		if not gateway_ok(d):
			t += "  1  %s  meldet: Zielhost nicht erreichbar.\n" % d["ip"]
			ok = false
		elif not Game.net.uplink_ok():
			t += "  1    <1 ms    <1 ms    <1 ms  %s\n  2     *        *        *     Zeitüberschreitung der Anforderung.\n" % d["gateway"]
			ok = false
		else:
			t += "  1    <1 ms    <1 ms    <1 ms  %s\n  2     6 ms     5 ms     6 ms  198.51.100.1\n  3    11 ms    12 ms    11 ms  198.51.100.77\n  4    12 ms    12 ms    12 ms  %s\n" % [d["gateway"], ip]
	else:
		t += "  1    18 ms    18 ms    19 ms  %s\n" % ip
	t += "\nAblaufverfolgung beendet."
	if Game.fall and Game.fall.has_method("tracert_ausgefuehrt"):
		Game.fall.tracert_ausgefuehrt(r[1], ok)
	return t


## Der laufende Fall kann Ping-Ergebnisse als Funktionstest werten (Auftrag 2.3).
static func _melden(art: String, erreichbar: bool) -> void:
	if Game.fall and Game.fall.has_method("ping_ergebnis"):
		Game.fall.ping_ergebnis(art, erreichbar)


static func _statistik(ip: String, empfangen: int, zeit: String = "<1ms") -> String:
	var t := "\nPing-Statistik für %s:\n    Pakete: Gesendet = 4, Empfangen = %d, Verloren = %d\n    (%d%% Verlust)," % [ip, empfangen, 4 - empfangen, (4 - empfangen) * 25]
	if empfangen > 0:
		var ms := int(zeit.trim_prefix("=").trim_suffix("ms")) if zeit.begins_with("=") else 0
		t += "\nCa. Zeitangaben in Millisek.:\n    Minimum = %dms, Maximum = %dms, Mittelwert = %dms" % [ms, ms + (1 if ms > 0 else 0), ms]
	return t


static func chkdsk() -> String:
	return "Der Typ des Dateisystems ist NTFS.\nVolumebezeichnung: System\n\nWARNUNG! Der Parameter /F wurde nicht angegeben.\nCHKDSK wird im schreibgeschützten Modus ausgeführt.\n\nPhase 1: Die Basisdateisystemstruktur wird überprüft ...\nPhase 2: Die Dateinamensverknüpfung wird überprüft ...\nPhase 3: Sicherheitsbeschreibungen werden überprüft ...\n\nDas Dateisystem wurde überprüft. Es wurden keine Probleme festgestellt.\nKeine weiteren Aktionen erforderlich.\n\n 498 935 807 KB Speicherplatz auf dem Datenträger insgesamt\n 371 204 112 KB frei"


static func sfc() -> String:
	return "\nDie Systemüberprüfung wird gestartet. Dieser Vorgang wird einige Zeit in Anspruch nehmen.\n\nDie Überprüfungsphase der Systemüberprüfung wird gestartet.\nÜberprüfung 100 % abgeschlossen.\n\nDer Fenster-Ressourcenschutz hat keine Integritätsverletzungen gefunden."
