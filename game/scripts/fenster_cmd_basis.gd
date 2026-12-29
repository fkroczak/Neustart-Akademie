class_name FensterCmdBasis
extends RefCounted
## Grundbefehle der Eingabeaufforderung, die auf jedem PC funktionieren, auch ohne eigenen Auftrag:
## interne Befehle von cmd (echo, set, path, cd, dir, type, date /t, time /t, title, start) und gängige
## Programme aus System32 (systeminfo, tasklist, netstat, route print, arp -a, getmac, net use/user/localgroup,
## net start, sc query, powercfg /a und /l, tzutil /g, w32tm /query /status, gpupdate).
## Ausgaben wie unter Windows (deutsche Oberfläche), Hersteller und Produkte fiktiv. Fälle mit eigenen
## Befehlen (Fall-Hook cmd_eigen()) gehen vor; liefert null, wenn der Befehl hier unbekannt ist.
## Arbeitsordner und Umgebungsvariablen gelten je Fenster (Meta "cwd", "env" am cmd-Fenster).

## Kleines Dateisystem für cd und dir: Pfad (klein) -> Einträge [Name, Ordner?, Größe in Bytes]
const ORDNER := {
	"c:\\": [["Programme", true, 0], ["Programme (x86)", true, 0], ["Users", true, 0], ["Windows", true, 0]],
	"c:\\programme": [["Kronwerk", true, 0], ["Weitblick", true, 0], ["PDF-Leser Plus", true, 0]],
	"c:\\programme (x86)": [["Kronwerk Tools", true, 0]],
	"c:\\users": [["Public", true, 0], ["%BENUTZER%", true, 0]],
	"c:\\users\\public": [["Desktop", true, 0], ["Documents", true, 0]],
	"c:\\users\\%benutzer%": [["Desktop", true, 0], ["Documents", true, 0], ["Downloads", true, 0], ["Pictures", true, 0]],
	"c:\\users\\%benutzer%\\desktop": [["Werkstatt-Notizen.txt", false, 1284]],
	"c:\\users\\%benutzer%\\documents": [["Angebot_2026-118.pdf", false, 184320], ["Kundenliste.xlsx", false, 48211]],
	"c:\\users\\%benutzer%\\downloads": [["PDF-Leser-Plus-Setup.exe", false, 96468992]],
	"c:\\users\\%benutzer%\\pictures": [],
	"c:\\windows": [["System32", true, 0], ["Temp", true, 0], ["explorer.exe", false, 5537792], ["notepad.exe", false, 360448]],
	"c:\\windows\\system32": [["drivers", true, 0], ["cmd.exe", false, 323584], ["ipconfig.exe", false, 35840], ["ping.exe", false, 24576],
		["netstat.exe", false, 45056], ["tracert.exe", false, 20480], ["nslookup.exe", false, 98304], ["systeminfo.exe", false, 102400]],
	"c:\\windows\\system32\\drivers": [["etc", true, 0]],
	"c:\\windows\\system32\\drivers\\etc": [["hosts", false, 824], ["networks", false, 407], ["protocol", false, 1358], ["services", false, 17635]],
	"c:\\windows\\temp": [],
}

## Prozesse für tasklist: [Name, PID, Sitzungsname, Sitzung, Speicher in K]
const PROZESSE := [
	["System Idle Process", 0, "Services", 0, 8], ["System", 4, "Services", 0, 144], ["Registry", 112, "Services", 0, 52300],
	["smss.exe", 412, "Services", 0, 1180], ["csrss.exe", 620, "Services", 0, 5420], ["wininit.exe", 704, "Services", 0, 6800],
	["services.exe", 788, "Services", 0, 10240], ["lsass.exe", 812, "Services", 0, 19880], ["svchost.exe", 936, "Services", 0, 28600],
	["svchost.exe", 1012, "Services", 0, 14320], ["spoolsv.exe", 2356, "Services", 0, 13760], ["csrss.exe", 3480, "Console", 1, 5980],
	["winlogon.exe", 3556, "Console", 1, 11200], ["explorer.exe", 4120, "Console", 1, 118400], ["cmd.exe", 6208, "Console", 1, 4950],
	["conhost.exe", 6216, "Console", 1, 18200],
]

## Dienste: Anzeigename in FensterOS.dienste -> Dienstname wie unter Windows
const DIENSTNAMEN := {"Druckwarteschlange": "Spooler", "DHCP-Client": "Dhcp", "DNS-Client": "Dnscache", "Fenster Update": "wuauserv",
	"Remotedesktopdienste": "TermService", "Zeitgeber": "W32Time"}


## Befehl ausführen; null = hier unbekannt. roh = Eingabe ohne Programmnamen in Originalschreibweise.
static func ausfuehren(os, prog: String, args: Array, roh: String, fenster: FensterOSFenster) -> Variant:
	match prog:
		"echo", "echo.":
			if roh.strip_edges() == "" and prog == "echo":
				return "ECHO ist eingeschaltet (ON)."
			return erweitern(os, fenster, roh.strip_edges())
		"set":
			return _set_befehl(os, fenster, roh.strip_edges())
		"path":
			if roh.strip_edges() == "":
				return "PATH=" + str(_env(os, fenster)["PATH"])
			_env(os, fenster)["PATH"] = erweitern(os, fenster, roh.strip_edges().trim_prefix("="))
			return ""
		"cd", "chdir", "cd..", "cd\\":
			if prog == "cd..":
				roh = ".."
			elif prog == "cd\\":
				roh = "\\"
			return _cd(os, fenster, roh.strip_edges())
		"dir":
			return _dir(os, fenster, args)
		"type":
			return _type(os, fenster, roh.strip_edges())
		"date":
			return ("" if "/t" in args else "Das aktuelle Datum ist: ") + _datum(os)
		"time":
			return ("" if "/t" in args else "Die aktuelle Uhrzeit ist: ") + _uhrzeit(os)
		"title", "color", "rem":
			return ""
		"start":
			if roh.strip_edges() == "":
				return ""
			var fehler: String = os.ausfuehren(roh.strip_edges(), false)
			return fehler
		"systeminfo":
			Game.add_time(5)
			return _systeminfo(os)
		"tasklist":
			return _tasklist()
		"netstat":
			return _netstat(os, args)
		"route":
			if args.is_empty() or args[0] != "print":
				return "Bearbeitet Netzwerk-Routingtabellen.\n\nROUTE [-f] [-p] [-4|-6] Befehl [Ziel] [MASK Netzmaske] [Gateway] [METRIC Metrik] [IF Schnittstelle]\n\n  Befehl   PRINT, ADD, DELETE oder CHANGE"
			return _route(os)
		"arp":
			if not "-a" in args and not "/a" in args and not "-g" in args:
				return "Zeigt und ändert die Tabellen für die Umsetzung von IP-Adressen in physische Adressen (ARP).\n\nARP -a [Adresse] [-N Schnittstelle]"
			return _arp(os)
		"getmac":
			var d := FensterCmd.ip_daten(os.pc)
			var mac := FensterCmd._mac(os.pc) if FensterCmd.adapter_name(os.pc) != "" else "N/V"
			var trans := "\\Device\\Tcpip_{4B571A3C-5E02-4E8A-9C11-7D20A6F3B812}" if d.get("art", "") in ["dhcp", "apipa"] else "Medien getrennt"
			return "\nPhysische Adresse   Transportname\n=================== ==========================================================\n%-19s %s" % [mac, trans]
		"sc":
			return _sc(os, args)
		"powercfg":
			return _powercfg(os, args)
		"tzutil":
			if "/g" in args:
				var tz = os.pc.get("zeitzone") if os.pc else null
				return str(tz) if tz != null else "W. Europe Standard Time"
			if "/l" in args:
				return "(UTC) Koordinierte Weltzeit\nUTC\n\n(UTC+01:00) Amsterdam, Berlin, Bern, Rom, Stockholm, Wien\nW. Europe Standard Time\n\n(UTC+02:00) Athen, Bukarest\nGTB Standard Time"
			return "Zeitzonenprogramm von Fenster OS\n\nSyntax: TZUTIL </? | /g | /s Zeitzonen-ID | /l>\n  /g  Aktuelle Zeitzonen-ID anzeigen\n  /s  Zeitzone festlegen\n  /l  Alle gültigen Zeitzonen-IDs auflisten"
		"w32tm":
			return _w32tm(os, args)
		"gpupdate":
			Game.add_time(10)
			return "Die Richtlinie wird aktualisiert...\n\nDie Aktualisierung der Computerrichtlinie wurde erfolgreich abgeschlossen.\nDie Aktualisierung der Benutzerrichtlinie wurde erfolgreich abgeschlossen."
		"net":
			if args.size() >= 1:
				match str(args[0]):
					"use":
						if args.size() == 1:
							return "Neue Verbindungen werden gespeichert.\n\nEs sind keine Einträge in der Liste."
					"user":
						if args.size() == 1:
							return _net_user_liste(os)
					"localgroup":
						if args.size() == 1:
							return "\nAliase für \\\\%s\n\n-------------------------------------------------------------------------------\n*Administratoren\n*Benutzer\n*Gäste\n*Hauptbenutzer\n*Remotedesktopbenutzer\nDer Befehl wurde erfolgreich ausgeführt." % FensterCmd.hostname(os.pc)
						if args.size() == 2 and str(args[1]) in ["administratoren", "benutzer"]:
							var adm: bool = args[1] == "administratoren"
							return "Aliasname     %s\nBeschreibung  %s\n\nMitglieder\n\n-------------------------------------------------------------------------------\n%s\nDer Befehl wurde erfolgreich ausgeführt." % [
								"Administratoren" if adm else "Benutzer",
								"Administratoren haben uneingeschränkten Vollzugriff auf den Computer." if adm else "Benutzer können keine zufälligen oder beabsichtigten Änderungen am System durchführen.",
								"Administrator\n" + _benutzer(os) if adm else "NT-AUTORITÄT\\Authentifizierte Benutzer\nNT-AUTORITÄT\\INTERAKTIV"]
					"start":
						if args.size() == 1:
							var t := "Die folgenden Fenster-Dienste wurden gestartet:\n\n"
							for d in os.dienste:
								if str(d[2]) == "Wird ausgeführt":
									t += "   %s\n" % d[0]
							return t + "\nDer Befehl wurde erfolgreich ausgeführt."
			return null
	return null


## %VARIABLE% wie in cmd ersetzen (Groß-/Kleinschreibung egal); unbekannte bleiben stehen.
static func erweitern(os, fenster: FensterOSFenster, t: String) -> String:
	var env := _env(os, fenster)
	var re := RegEx.new()
	re.compile("%([^%\\s]+)%")
	var aus := t
	for m in re.search_all(t):
		var name := m.get_string(1).to_upper()
		if name == "DATE":
			aus = aus.replace(m.get_string(0), _datum(os))
		elif name == "TIME":
			aus = aus.replace(m.get_string(0), _uhrzeit(os) + ",00")
		elif name == "CD":
			aus = aus.replace(m.get_string(0), arbeitsordner(os, fenster))
		elif env.has(name):
			aus = aus.replace(m.get_string(0), str(env[name]))
	return aus


## Umgebungsvariablen des Fensters (beim ersten Zugriff aus den Standardwerten angelegt).
static func _env(os, fenster: FensterOSFenster) -> Dictionary:
	if fenster != null and fenster.has_meta("env"):
		return fenster.get_meta("env")
	var b := _benutzer(os)
	var env := {
		"ALLUSERSPROFILE": "C:\\ProgramData", "APPDATA": "C:\\Users\\%s\\AppData\\Roaming" % b,
		"COMPUTERNAME": FensterCmd.hostname(os.pc), "COMSPEC": "C:\\Windows\\system32\\cmd.exe",
		"HOMEDRIVE": "C:", "HOMEPATH": "\\Users\\%s" % b, "LOCALAPPDATA": "C:\\Users\\%s\\AppData\\Local" % b,
		"NUMBER_OF_PROCESSORS": "8", "OS": "Windows_NT",
		"PATH": "C:\\Windows\\system32;C:\\Windows;C:\\Windows\\System32\\Wbem;C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\;C:\\Users\\%s\\AppData\\Local\\Microsoft\\WindowsApps" % b,
		"PATHEXT": ".COM;.EXE;.BAT;.CMD;.VBS;.JS;.MSC", "PROCESSOR_ARCHITECTURE": "AMD64",
		"PROGRAMFILES": "C:\\Programme", "PUBLIC": "C:\\Users\\Public", "SYSTEMDRIVE": "C:", "SYSTEMROOT": "C:\\Windows",
		"TEMP": "C:\\Users\\%s\\AppData\\Local\\Temp" % b, "TMP": "C:\\Users\\%s\\AppData\\Local\\Temp" % b,
		"USERDOMAIN": FensterCmd.hostname(os.pc), "USERNAME": b, "USERPROFILE": "C:\\Users\\%s" % b, "WINDIR": "C:\\Windows",
	}
	# Fälle mit eigenem Suchpfad je Fenster (3.22) setzen Meta env_path
	if fenster != null and fenster.has_meta("env_path"):
		env["PATH"] = str(fenster.get_meta("env_path"))
	if fenster != null:
		fenster.set_meta("env", env)
	return env


static func _set_befehl(os, fenster: FensterOSFenster, roh: String) -> String:
	var env := _env(os, fenster)
	if "=" in roh:
		var name := roh.get_slice("=", 0).strip_edges().to_upper()
		var wert := erweitern(os, fenster, roh.substr(roh.find("=") + 1))
		if name == "":
			return "Die Syntax für den Dateinamen, Verzeichnisnamen oder die Datenträgerbezeichnung ist falsch."
		if wert == "":
			env.erase(name)
		else:
			env[name] = wert
		return ""
	var namen: Array = env.keys()
	namen.sort()
	var zeilen: Array = []
	for n in namen:
		if roh == "" or str(n).begins_with(roh.to_upper()):
			zeilen.append("%s=%s" % [_schreibweise(n), env[n]])
	if zeilen.is_empty():
		return "Die Umgebungsvariable %s ist nicht definiert." % roh
	return "\n".join(zeilen)


## Windows zeigt einige Variablen in gemischter Schreibweise.
static func _schreibweise(n: String) -> String:
	match n:
		"PATH":
			return "Path"
		"COMSPEC":
			return "ComSpec"
		"PATHEXT":
			return "PATHEXT"
		"PROGRAMFILES":
			return "ProgramFiles"
		"SYSTEMROOT":
			return "SystemRoot"
		"SYSTEMDRIVE":
			return "SystemDrive"
		"WINDIR":
			return "windir"
	return n


static func _benutzer(os) -> String:
	return str(os.pc.os_benutzer) if os.pc and os.pc.get("os_benutzer") != null else "benutzer"


## Arbeitsordner des Fensters (Anzeige wie im Prompt).
static func arbeitsordner(os, fenster: FensterOSFenster) -> String:
	if fenster != null and fenster.has_meta("cwd"):
		return str(fenster.get_meta("cwd"))
	return "C:\\Users\\%s" % _benutzer(os)


## Pfad auflösen: absolut oder relativ, ".." und "\" wie in cmd. Liefert die Anzeige-Schreibweise oder "".
static func _aufloesen(os, fenster: FensterOSFenster, ziel: String) -> String:
	var z := ziel.replace("/", "\\").replace("\"", "").strip_edges()
	var basis := arbeitsordner(os, fenster)
	var teile: Array = []
	if z.length() >= 2 and z[1] == ":":
		if z.substr(0, 1).to_lower() != "c":
			return ""
		z = z.substr(2)
		basis = "C:\\"
		if not z.begins_with("\\"):
			z = "\\" + z
	if z.begins_with("\\"):
		basis = "C:\\"
	for t in basis.trim_prefix("C:").split("\\", false):
		teile.append(t)
	for t in z.split("\\", false):
		if t == ".":
			continue
		if t == "..":
			if not teile.is_empty():
				teile.pop_back()
			continue
		# Schreibweise aus dem Verzeichnis übernehmen
		var eltern := "c:\\" + "\\".join(teile).to_lower() if not teile.is_empty() else "c:\\"
		var gefunden := ""
		for e in _eintraege(os, eltern.trim_suffix("\\") if eltern != "c:\\" else eltern):
			if e[1] and str(e[0]).to_lower() == t.to_lower():
				gefunden = e[0]
		if gefunden == "":
			return ""
		teile.append(gefunden)
	return "C:\\" + "\\".join(teile)


static func _schluessel(os, pfad: String) -> String:
	var s := pfad.to_lower()
	if s.length() > 3:
		s = s.trim_suffix("\\")
	return s.replace("c:\\users\\" + _benutzer(os).to_lower(), "c:\\users\\%benutzer%")


static func _eintraege(os, pfad_klein: String) -> Array:
	var s := _schluessel(os, pfad_klein)
	if not ORDNER.has(s):
		return []
	var aus: Array = []
	for e in ORDNER[s]:
		aus.append([str(e[0]).replace("%BENUTZER%", _benutzer(os)), e[1], e[2]])
	return aus


static func _cd(os, fenster: FensterOSFenster, ziel: String) -> String:
	if ziel == "" or ziel.to_lower() == "/d":
		return arbeitsordner(os, fenster)
	if ziel.to_lower().begins_with("/d "):
		ziel = ziel.substr(3)
	var p := _aufloesen(os, fenster, ziel)
	if p == "" or not ORDNER.has(_schluessel(os, p)):
		return "Das System kann den angegebenen Pfad nicht finden."
	if fenster != null:
		fenster.set_meta("cwd", p)
	return ""


static func _dir(os, fenster: FensterOSFenster, args: Array) -> String:
	var ziel := ""
	for a in args:
		if not str(a).begins_with("/"):
			ziel = str(a)
	var p := arbeitsordner(os, fenster) if ziel == "" else _aufloesen(os, fenster, ziel)
	var kopf := " Volume in Laufwerk C: hat keine Bezeichnung.\n Volumeseriennummer: 5A3E-91C2\n\n"
	if p == "" or not ORDNER.has(_schluessel(os, p)):
		return kopf + "Datei nicht gefunden"
	var t := kopf + " Verzeichnis von %s\n\n" % p
	var datum := "14.03.2025  09:12"
	var dateien := 0
	var ordner := 0
	var bytes := 0
	if p != "C:\\":
		t += "%s    <DIR>          .\n%s    <DIR>          ..\n" % [datum, datum]
		ordner += 2
	for e in _eintraege(os, p):
		if e[1]:
			t += "%s    <DIR>          %s\n" % [datum, e[0]]
			ordner += 1
		else:
			t += "%s    %14s %s\n" % [datum, _tausender(int(e[2])), e[0]]
			dateien += 1
			bytes += int(e[2])
	t += "%16d Datei(en),%15s Bytes\n%16d Verzeichnis(se), 380 112 994 304 Bytes frei" % [dateien, _tausender(bytes), ordner]
	return t


static func _tausender(n: int) -> String:
	var s := str(n)
	var aus := ""
	while s.length() > 3:
		aus = "." + s.right(3) + aus
		s = s.left(s.length() - 3)
	return s + aus


static func _type(os, fenster: FensterOSFenster, ziel: String) -> String:
	if ziel == "":
		return "Die Syntax des Befehls ist falsch."
	var z := ziel.replace("\"", "")
	var ordner := z.get_base_dir() if "\\" in z else ""
	var name := z.get_file()
	var p := arbeitsordner(os, fenster) if ordner == "" else _aufloesen(os, fenster, ordner)
	if p.to_lower() == "c:\\windows\\system32\\drivers\\etc" and name.to_lower() == "hosts":
		return FensterCmd.hosts_text(os.pc)
	for e in _eintraege(os, p):
		if not e[1] and str(e[0]).to_lower() == name.to_lower():
			if str(e[0]).ends_with(".txt"):
				return "Werkstatt-Notizen\n- Kaltgerätekabel immer auf Sitz prüfen\n- Ticket vor der Übergabe vollständig ausfüllen"
			return "Zugriff verweigert" if str(e[0]).ends_with(".exe") else "(Binärdatei – Inhalt nicht darstellbar)"
	return "Das System kann die angegebene Datei nicht finden."


static func _datum(os) -> String:
	var t: String = os.uhr_text()
	return t.get_slice("\n", 1) if "\n" in t else t


static func _uhrzeit(os) -> String:
	var t: String = os.uhr_text()
	return t.get_slice("\n", 0)


static func _systeminfo(os) -> String:
	var werte := {}
	for z in FensterKonsolen._systeminfo(os.pc):
		werte[z[0]] = z[1]
	var d := FensterCmd.ip_daten(os.pc)
	var dom := Kundendomaene.DOMAENE if Kundendomaene.aktiv and str(os.pc.get("os_benutzer")) == "admin" else "WORKGROUP"
	var zeilen := [
		["Hostname", FensterCmd.hostname(os.pc)], ["Betriebssystemname", werte.get("Betriebssystemname", "Fenster OS Pro")],
		["Betriebssystemversion", "11.4.2610 Build 26100"], ["Betriebssystemhersteller", "Kronwerk Software"],
		["Betriebssystemkonfiguration", "Eigenständige Arbeitsstation"], ["Registrierter Benutzer", _benutzer(os)],
		["Ursprüngliches Installationsdatum", "14.03.2025, 09:12:44"],
		["Systemstartzeit", "%s, %s:00" % [_datum(os), "08:00"]],
		["Systemhersteller", werte.get("Systemhersteller", "")], ["Systemmodell", werte.get("Systemmodell", "")],
		["Systemtyp", "x64-based PC"], ["Prozessor(en)", "1 Prozessor(en) installiert.\n%28s[01]: %s" % ["", werte.get("Prozessor", "")]],
		["BIOS-Version", werte.get("BIOS-Version/-Datum", "")], ["Startgerät", "\\Device\\HarddiskVolume1"],
		["Gebietsschema", "de;Deutsch (Deutschland)"], ["Zeitzone", "(UTC+01:00) Amsterdam, Berlin, Bern, Rom, Stockholm, Wien"],
		["Gesamter physischer Speicher", werte.get("Installierter physischer Speicher (RAM)", "")],
		["Domäne", dom], ["Anmeldeserver", "\\\\" + FensterCmd.hostname(os.pc)],
		["Netzwerkkarte(n)", "1 Netzwerkadapter installiert.\n%28s[01]: %s" % ["", FensterCmd.adapter_name(os.pc) if FensterCmd.adapter_name(os.pc) != "" else "(keiner betriebsbereit)"]],
	]
	if d.get("art", "") in ["dhcp", "apipa"]:
		zeilen.append(["", "%28s     IP-Adresse(n)\n%28s     [01]: %s" % ["", "", d.get("ip", "")]])
	var t := ""
	for z in zeilen:
		t += ("%-28s %s\n" % [z[0] + ":", z[1]]) if z[0] != "" else z[1] + "\n"
	return t.trim_suffix("\n")


static func _tasklist() -> String:
	var t := "\nAbbildname                     PID Sitzungsname       Sitz.-Nr. Speichernutzung\n========================= ======== ================ =========== ===============\n"
	for p in PROZESSE:
		t += "%-25s %8d %-16s %11d %13s K\n" % [str(p[0]).left(25), p[1], p[2], p[3], _tausender(int(p[4]))]
	return t.trim_suffix("\n")


static func _netstat(os, args: Array) -> String:
	var d := FensterCmd.ip_daten(os.pc)
	var alle := false
	var pid := false
	for a in args:
		var s := str(a).trim_prefix("-").trim_prefix("/")
		alle = alle or "a" in s
		pid = pid or "o" in s
	var t := "\nAktive Verbindungen\n\n  Proto  Lokale Adresse         Remoteadresse          Status" + ("           PID" if pid else "") + "\n"
	var zeilen: Array = []
	if alle:
		zeilen.append(["TCP", "0.0.0.0:135", "0.0.0.0:0", "ABHÖREN", 1012])
		zeilen.append(["TCP", "0.0.0.0:445", "0.0.0.0:0", "ABHÖREN", 4])
		zeilen.append(["TCP", "0.0.0.0:49664", "0.0.0.0:0", "ABHÖREN", 812])
	var ip: String = str(d.get("ip", ""))
	if d.get("art", "") == "dhcp" and ip != "":
		if alle:
			zeilen.append(["TCP", ip + ":139", "0.0.0.0:0", "ABHÖREN", 4])
		if int(d.get("vlan", 0)) == 20 and Game.net and int(Game.net.pc_status(os.pc).get("vlan", 0)) == 20:
			zeilen.append(["TCP", ip + ":51734", "10.20.0.10:445", "HERGESTELLT", 4])
	for z in zeilen:
		t += "  %-6s %-22s %-22s %-16s" % [z[0], z[1], z[2], z[3]] + (" %6d" % z[4] if pid else "") + "\n"
	return t.trim_suffix("\n")


static func _route(os) -> String:
	var d := FensterCmd.ip_daten(os.pc)
	var mac := FensterCmd._mac(os.pc).replace("-", " ").to_lower()
	var t := "===========================================================================\nSchnittstellenliste\n"
	if FensterCmd.adapter_name(os.pc) != "":
		t += " 12...%s ......%s\n" % [mac, FensterCmd.adapter_name(os.pc)]
	t += "  1...........................Software Loopback Interface 1\n===========================================================================\n\nIPv4-Routentabelle\n===========================================================================\nAktive Routen:\n     Netzwerkziel    Netzwerkmaske          Gateway    Schnittstelle Metrik\n"
	var ip: String = str(d.get("ip", ""))
	if d.get("art", "") in ["dhcp", "apipa"] and ip != "":
		var netz := ip.get_slice(".", 0) + "." + ip.get_slice(".", 1) + "." + ip.get_slice(".", 2) + ".0"
		var maske: String = str(d.get("maske", "255.255.255.0"))
		if d.get("art", "") == "apipa":
			netz = "169.254.0.0"
		if str(d.get("gateway", "")) != "":
			t += "%17s %16s %16s %16s %6d\n" % ["0.0.0.0", "0.0.0.0", d["gateway"], ip, 25]
		t += "%17s %16s %16s %16s %6d\n" % [netz, maske, "Auf Verbindung", ip, 281]
		t += "%17s %16s %16s %16s %6d\n" % [ip, "255.255.255.255", "Auf Verbindung", ip, 281]
	t += "%17s %16s %16s %16s %6d\n" % ["127.0.0.0", "255.0.0.0", "Auf Verbindung", "127.0.0.1", 331]
	t += "%17s %16s %16s %16s %6d\n" % ["127.0.0.1", "255.255.255.255", "Auf Verbindung", "127.0.0.1", 331]
	t += "===========================================================================\nStändige Routen:\n  Keine"
	return t


static func _arp(os) -> String:
	var d := FensterCmd.ip_daten(os.pc)
	if not d.get("art", "") in ["dhcp", "apipa"]:
		return "Keine ARP-Einträge gefunden."
	var t := "\nSchnittstelle: %s --- 0xc\n  Internetadresse       Physische Adresse     Typ\n" % d.get("ip", "")
	var gw: String = str(d.get("gateway", ""))
	if gw != "" and FensterCmd.gateway_ok(d):
		t += "  %-21s %-21s %s\n" % [gw, "02-1f-6a-00-00-01", "dynamisch"]
	if int(d.get("vlan", 0)) == 20:
		t += "  %-21s %-21s %s\n" % ["10.20.0.10", "02-1f-6a-00-0a-10", "dynamisch"]
	t += "  %-21s %-21s %s\n  %-21s %-21s %s" % ["224.0.0.22", "01-00-5e-00-00-16", "statisch", "255.255.255.255", "ff-ff-ff-ff-ff-ff", "statisch"]
	return t


static func _sc(os, args: Array) -> String:
	if args.is_empty() or not args[0] in ["query", "queryex"]:
		return "BESCHREIBUNG:\n        SC ist ein Befehlszeilenprogramm für die Kommunikation mit dem\n        Dienststeuerungs-Manager und den Diensten.\nSYNTAX:\n        sc <Server> [Befehl] [Dienstname] <Option1> <Option2>...\n\n        query     Fragt den Status eines Dienstes ab.\n        qc        Fragt die Konfiguration eines Dienstes ab.\n        start     Startet einen Dienst.\n        stop      Beendet einen Dienst."
	var t := ""
	var gesucht := str(args[1]).to_lower() if args.size() > 1 else ""
	for d in os.dienste:
		var name: String = DIENSTNAMEN.get(str(d[0]), str(d[0]).replace(" ", ""))
		var laeuft: bool = str(d[2]) == "Wird ausgeführt"
		if gesucht == "" and not laeuft:
			continue
		if gesucht != "" and name.to_lower() != gesucht:
			continue
		t += "\nSERVICE_NAME: %s\nDISPLAY_NAME: %s\n        TYPE               : 30  WIN32\n        STATE              : %s\n        WIN32_EXIT_CODE    : 0  (0x0)\n        SERVICE_EXIT_CODE  : 0  (0x0)\n        CHECKPOINT         : 0x0\n        WAIT_HINT          : 0x0\n" % [
			name, d[0], "4  RUNNING\n                                (STOPPABLE, NOT_PAUSABLE, IGNORES_SHUTDOWN)" if laeuft else "1  STOPPED"]
	if t == "":
		return "[SC] EnumQueryServicesStatus:OpenService FEHLER 1060:\n\nDer angegebene Dienst ist kein installierter Dienst."
	return t.trim_suffix("\n")


static func _powercfg(os, args: Array) -> String:
	var a := str(args[0]).replace("-", "/") if not args.is_empty() else ""
	match a:
		"/a", "/availablesleepstates":
			var t := "Die folgenden Standbymodusfunktionen sind auf diesem System verfügbar:\n    Standby (S3)\n    Ruhezustand\n    Hybrider Standbymodus\n"
			t += "    Schnellstart\n" if os.schnellstart else ""
			t += "\nDie folgenden Standbymodusfunktionen sind auf diesem System nicht verfügbar:\n    Standby (S1)\n        Die Systemfirmware unterstützt diesen Standbymodus nicht.\n\n    Standby (S2)\n        Die Systemfirmware unterstützt diesen Standbymodus nicht."
			if not os.schnellstart:
				t += "\n\n    Schnellstart\n        Schnellstart ist in den Energieoptionen deaktiviert."
			return t
		"/l", "/list":
			var t := "\nEnergieschemas vorhanden (* Aktiv)\n-----------------------------------\n"
			for plan in [["381b4222-f694-41f0-9685-ff5bb260df2e", "Ausbalanciert"], ["8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c", "Höchstleistung"], ["a1841308-3541-4fab-bc81-f71556f20b4a", "Energiesparmodus"]]:
				t += "GUID des Energieschemas: %s  (%s)%s\n" % [plan[0], plan[1], " *" if str(os.energieplan).begins_with(plan[1]) else ""]
			return t.trim_suffix("\n")
		"/lastwake":
			return "Verlaufszähler für Reaktivierung - 0\nVerlaufsindex für Reaktivierung - 0\nReaktivierungsquelle: Unbekannt"
	return "POWERCFG /BEFEHL [ARGUMENTE]\n\n  /L   Listet alle Energieschemas auf.\n  /A   Listet die verfügbaren Standbymodusfunktionen auf.\n  /LASTWAKE  Zeigt an, wodurch das System zuletzt reaktiviert wurde."


static func _w32tm(os, args: Array) -> String:
	var dienst_an := false
	for d in os.dienste:
		if str(d[0]) == "Zeitgeber":
			dienst_an = str(d[2]) == "Wird ausgeführt"
	if not dienst_an:
		return "Folgender Fehler ist aufgetreten: Der Dienst wurde nicht gestartet. (0x80070426)"
	var online: bool = FensterCmd.ip_daten(os.pc).get("art", "") == "dhcp"
	if "/resync" in args:
		Game.add_time(5)
		if not online:
			return "Befehl zum erneuten Synchronisieren wird an den lokalen Computer gesendet.\nDer Computer wurde nicht synchronisiert, da keine Zeitdaten verfügbar waren."
		return "Befehl zum erneuten Synchronisieren wird an den lokalen Computer gesendet.\nDer Befehl wurde erfolgreich ausgeführt."
	if "/query" in args and "/status" in args and not online:
		return "Sprungindikator: 3(nicht synchronisiert)\nStratum: 0 (nicht angegeben)\nPräzision: -23 (119.209ns pro Tick)\nStammverzögerung: 0.0000000s\nStammabweichung: 10.0000000s\nReferenz-ID: 0x00000000 (nicht angegeben)\nLetzte erfolgr. Synchronisierungszeit: nicht angegeben\nQuelle: Local CMOS Clock\nAbrufintervall: 10 (1024s)"
	if "/query" in args and "/status" in args:
		return "Sprungindikator: 0(keine Warnung)\nStratum: 3 (Sekundärreferenz - synchronisiert über (S)NTP)\nPräzision: -23 (119.209ns pro Tick)\nStammverzögerung: 0.0210312s\nStammabweichung: 0.0389843s\nReferenz-ID: 0x0A140001 (Quell-IP: 10.20.0.1)\nLetzte erfolgr. Synchronisierungszeit: %s %s:00\nQuelle: 10.20.0.1\nAbrufintervall: 10 (1024s)" % [_datum(os), _uhrzeit(os)]
	return "w32tm [/? | /register | /unregister ]\n  /query /status   Zeigt den Status des Zeitdienstes.\n  /resync          Synchronisiert die Uhr sofort mit der Zeitquelle."


static func _net_user_liste(os) -> String:
	return "\nBenutzerkonten für \\\\%s\n\n-------------------------------------------------------------------------------\n%-25s%-25s%-25s\n%-25s%-25s\nDer Befehl wurde erfolgreich ausgeführt." % [
		FensterCmd.hostname(os.pc), "Administrator", _benutzer(os), "DefaultAccount", "Gast", "WDAGUtilityAccount"]
