class_name FensterBefehle
extends RefCounted
## Befehlsstarter von Fenster OS: Was man in „Ausführen“ (Win+R), in die Suche im Startmenü
## oder in die Eingabeaufforderung tippt, heißt wie unter Windows (cmd, diskmgmt.msc, appwiz.cpl …),
## damit das Gelernte am echten Arbeitsplatz funktioniert. Name, Logo und Hersteller bleiben fiktiv.

## befehl -> [App-Kennung, Anzeigename, Symbol, Kapitel]
const KATALOG := {
	"explorer": ["explorer", "Explorer", "ordner", 1],
	"cmd": ["cmd", "Eingabeaufforderung", "konsole", 2],
	"control": ["control", "Systemsteuerung", "zahnrad", 2],
	"msinfo32": ["msinfo32", "Systeminformationen", "info", 2],
	"devmgmt.msc": ["devmgmt", "Geräte-Manager", "verwaltung", 2],
	"diskmgmt.msc": ["diskmgmt", "Datenträgerverwaltung", "festplatte", 2],
	"ncpa.cpl": ["ncpa", "Netzwerkverbindungen", "netz", 2],
	"compmgmt.msc": ["compmgmt", "Computerverwaltung", "verwaltung", 2],
	"taskmgr": ["taskmgr", "Task-Manager", "monitor", 3],
	"powercfg.cpl": ["powercfg", "Energieoptionen", "power", 3],
	"appwiz.cpl": ["appwiz", "Programme und Features", "zahnrad", 3],
	"eventvwr.msc": ["eventvwr", "Ereignisanzeige", "verwaltung", 3],
	"services.msc": ["services", "Dienste", "zahnrad", 3],
	"cleanmgr": ["cleanmgr", "Datenträgerbereinigung", "festplatte", 3],
	"ms-settings:windowsupdate": ["update", "Fenster Update", "zahnrad", 3],
	"ms-settings:storagesense": ["speicher", "Einstellungen – Speicher", "festplatte", 3],
	"sysdm.cpl": ["sysdm", "Systemeigenschaften", "monitor", 4],
	"printmanagement.msc": ["printmanagement", "Druckverwaltung", "verwaltung", 4],
	"fsmgmt.msc": ["fsmgmt", "Freigegebene Ordner", "ordner", 5],
	"mstsc": ["mstsc", "Remotedesktopverbindung", "monitor", 6],
	"desk.cpl": ["desk", "Anzeigeeinstellungen", "monitor", 6],
	"intl.cpl": ["intl", "Sprache und Region", "zahnrad", 6],
	"mmsys.cpl": ["mmsys", "Sound", "monitor", 6],
	"ms-settings:privacy-microphone": ["mikrofon", "Einstellungen – Mikrofon", "zahnrad", 6],
	"ms-settings:printers": ["drucker_einst", "Einstellungen – Drucker und Scanner", "zahnrad", 6],
	"inetcpl.cpl": ["inetcpl", "Internetoptionen", "netz", 5],
	"tastaturtest": ["tastaturtest", "Tastaturtest (Werkstatt)", "app", 6],
	"bestellassistent": ["bestellassistent", "Teilekontor Bestellassistent", "app", 3],
	"timedate.cpl": ["datumzeit", "Datum und Uhrzeit", "zahnrad", 3],
	"www.teilekontor.de": ["weitblick", "Weitblick Browser", "netz", 5],
	"besprechungen": ["besprechung", "Besprechungen", "netz", 6],
	"hwmon": ["hwmon", "Hardware-Monitor", "monitor", 1],
	"smart": ["smart", "Laufwerksdiagnose (smartctl)", "festplatte", 2],
	"fenstersicherheit": ["sicherheit", "Fenster-Sicherheit", "info", 3],
	"dsa.msc": ["dsa", "Verzeichnis – Benutzer und Computer", "verwaltung", 4],
	"dnsmgmt.msc": ["dnsmgmt", "DNS-Manager", "verwaltung", 4],
	"gpmc.msc": ["gpmc", "Gruppenrichtlinienverwaltung", "verwaltung", 4],
	"admin.wolke365.de": ["wolke", "Wolke 365 Admin Center", "netz", 4],
	"geraete.wolke365.de": ["geraete", "Wolke 365 Geräteverwaltung", "netz", 4],
	"intranet.kanzlei-berg.local": ["intranet", "Intranet Kanzlei Berg", "netz", 4],
	"inetmgr": ["inetmgr", "Webserver-Manager", "verwaltung", 4],
	"regedit": ["regedit", "Registrierungs-Editor", "verwaltung", 4],
	"fsrm.msc": ["srvfsrm", "Ressourcen-Manager für Dateiserver", "verwaltung", 4],
	"dns.domainhafen.de": ["registrar", "Domainhafen DNS-Verwaltung", "netz", 4],
}

## Kurzformen, die Windows ebenfalls annimmt
const ALIASE := {
	"explorer.exe": "explorer", "cmd.exe": "cmd", "control.exe": "control", "msinfo32.exe": "msinfo32", "taskmgr.exe": "taskmgr",
	"eventvwr": "eventvwr.msc", "mstsc.exe": "mstsc", "devmgmt": "devmgmt.msc", "diskmgmt": "diskmgmt.msc",
	"compmgmt": "compmgmt.msc", "cleanmgr.exe": "cleanmgr", "services": "services.msc", "dsa": "dsa.msc", "dnsmgmt": "dnsmgmt.msc", "gpmc": "gpmc.msc",
	"https://admin.wolke365.de": "admin.wolke365.de", "http://admin.wolke365.de": "admin.wolke365.de",
	"https://geraete.wolke365.de": "geraete.wolke365.de",
	"https://intranet.kanzlei-berg.local": "intranet.kanzlei-berg.local", "intranet": "intranet.kanzlei-berg.local",
	"https://intranet": "intranet.kanzlei-berg.local", "inetmgr.exe": "inetmgr", "regedit.exe": "regedit", "fsrm": "fsrm.msc",
	"https://dns.domainhafen.de": "dns.domainhafen.de", "http://dns.domainhafen.de": "dns.domainhafen.de",
	"ms-settings:dateandtime": "timedate.cpl", "timedate": "timedate.cpl",
	"teilekontor.de": "www.teilekontor.de", "https://www.teilekontor.de": "www.teilekontor.de",
	"http://www.teilekontor.de": "www.teilekontor.de", "weitblick": "www.teilekontor.de", "inetcpl": "inetcpl.cpl",
}


## Eingabe in Programm und Argumente zerlegen; Groß-/Kleinschreibung egal wie unter Windows.
static func zerlegen(eingabe: String) -> Array:
	var teile := eingabe.strip_edges().split(" ", false)
	if teile.is_empty():
		return ["", []]
	var prog := teile[0].to_lower()
	prog = ALIASE.get(prog, prog)
	var args: Array = []
	for i in range(1, teile.size()):
		args.append(teile[i].to_lower())
	return [prog, args]


## Eintrag zum Programmnamen oder null.
static func finden(prog: String) -> Variant:
	return KATALOG.get(ALIASE.get(prog, prog))


## Suche im Startmenü: Treffer im Anzeigenamen oder im Befehl. Liefert [befehl, eintrag]-Paare.
static func suchen(text: String, gebaut: Callable) -> Array:
	var t := text.strip_edges().to_lower()
	var treffer: Array = []
	if t == "":
		return treffer
	for b in KATALOG:
		var e: Array = KATALOG[b]
		if not gebaut.call(e[0]):
			continue
		if str(b).begins_with(t) or str(e[1]).to_lower().contains(t):
			treffer.append([b, e])
	if "ausführen".begins_with(t) or "run".begins_with(t):
		treffer.append(["run", ["run", "Ausführen", "ausfuehren", 1]])
	if "herunterfahren".begins_with(t) or "shutdown".begins_with(t):
		treffer.append(["shutdown /s /t 0", ["shutdown", "Herunterfahren", "power", 1]])
	return treffer


## shutdown wie unter Windows: /s herunterfahren, /r neu starten, /t Sekunden, /a abbrechen.
## Liefert [aktion, sekunden] oder ["fehler", meldung].
static func shutdown_auswerten(args: Array) -> Array:
	var aktion := ""
	var sek := 30   # Windows-Vorgabe ohne /t
	var i := 0
	while i < args.size():
		var a: String = args[i].replace("-", "/")
		match a:
			"/s":
				aktion = "aus"
			"/r":
				aktion = "neu"
			"/a":
				aktion = "abbrechen"
			"/l":
				aktion = "abmelden"
				sek = 0
			"/t":
				if i + 1 >= args.size() or not str(args[i + 1]).is_valid_int():
					return ["fehler", "Ungültiger Wert für /t."]
				sek = clampi(int(args[i + 1]), 0, 315360000)
				i += 1
			"/f":
				pass
			_:
				return ["fehler", "Ungültiger Parameter: %s" % args[i]]
		i += 1
	if aktion == "":
		return ["fehler", "Syntax: shutdown /s | /r | /a [/t Sekunden]\n  /s  Computer herunterfahren\n  /r  Computer neu starten\n  /a  geplantes Herunterfahren abbrechen\n  /l  abmelden\n  /t  Zeitlimit in Sekunden (Standard 30)"]
	return [aktion, sek]
