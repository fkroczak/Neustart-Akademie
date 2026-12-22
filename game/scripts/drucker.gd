class_name Drucker
extends Node3D
## Netzwerk-Multifunktionsgerät der Werkstatt („Werkstatt-Laser“, Kronwerk LaserPro M400dn, fiktiv: Drucken und
## Scannen in einen Netzwerkordner per SMB) auf einem Unterschrank.
## Im Netz abstrakt simuliert (Game.net.drucker): feste Adresse 10.20.0.20 im VLAN 20 oder DHCP-Adresse; der
## Druckeranschluss der Werkstatt-PCs (anschluss) zeigt auf eine IP. Bedienfeld [E] am Gerät: Status,
## Konfigurationsseite, TCP/IP-Einstellungen. Fall-Hooks: drucker_konfig(), drucker_ip_geaendert(), drucker_testseite().
## Lokal: Vorderseite −Z (Bedienfeld, Papierfach), Rückseite +Z zur Wand, Schrankfuß bei y = 0.

const SCHRANK_H := 0.72
const FEST := "10.20.0.20"
const MAC := "02-1C-7B-40-0D-14"

var ip := FEST
var dhcp := false
var anschluss := FEST          ## Standard-TCP/IP-Port der Werkstatt-PCs
var warteschlange := 0         ## hängende Druckaufträge
var spooler: Druckspooler = null   ## Druckwarteschlange des Werkstatt-PCs mit Aufträgen (6.5), sonst null
var seiten := 18342
## Scan-Ziel im Adressbuch des Geräts (SMB) und das Kennwort des Dienstkontos auf dem Server fs01
var scan_pfad := "\\\\fs01\\scans"
var scan_benutzer := "WERKSTATT\\svc-scan"
var scan_kennwort := "Scan#Werk-2024"
var server_kennwort := "Scan#Werk-2024"
var scan_protokoll: Array = []
var scans := 0
## Druckertreiber am Werkstatt-PC (6.7): Das Gerät spricht PCL 6 und PCL 5e, kein PostScript.
const TREIBER := ["Kronwerk LaserPro 400 PCL6", "Kronwerk LaserPro 200 PCL5", "Kronwerk Universal PS"]
var treiber: String = TREIBER[0]
## Ausgabefach: zuletzt gedruckte Seiten (Beschreibung), neueste zuerst
var ausgabe: Array = []
var geraet: Clickable          ## Gehäuse des Druckers (Kind-Knoten für Klappe und Trommel)
var trommel: DruckerTrommel = null   ## Trommel und Toner hinter der Frontklappe (6.11), sonst null
var _anzeige: Label3D
var _led: MeshInstance3D


func _ready() -> void:
	var c := Color(0.86, 0.87, 0.88)
	# Unterschrank 60 × 72 × 45 cm
	Build.solid(self, Vector3(0.6, SCHRANK_H, 0.45), Vector3(0, SCHRANK_H / 2, 0), Color(0.55, 0.57, 0.6))
	Build.box(self, Vector3(0.28, SCHRANK_H - 0.06, 0.004), Vector3(-0.145, SCHRANK_H / 2, -0.227), Color(0.6, 0.62, 0.65))
	Build.box(self, Vector3(0.28, SCHRANK_H - 0.06, 0.004), Vector3(0.145, SCHRANK_H / 2, -0.227), Color(0.6, 0.62, 0.65))
	for x in [-0.02, 0.02]:
		Build.box(self, Vector3(0.008, 0.1, 0.012), Vector3(x, SCHRANK_H / 2 + 0.1, -0.233), Color(0.25, 0.25, 0.27))
	var l := Build.label(self, "Papier A4 · Toner", Vector3(0.145, SCHRANK_H - 0.1, -0.23), 24, Color(0.15, 0.15, 0.15), 0.0009)
	l.rotation_degrees.y = 180
	# Drucker 40 × 28 × 38 cm
	var g := Clickable.new()
	geraet = g
	g.display_name = "Multifunktionsgerät „Werkstatt-Laser“"
	g.position = Vector3(0, SCHRANK_H, 0)
	add_child(g)
	Build.box(g, Vector3(0.4, 0.2, 0.38), Vector3(0, 0.1, 0), c)
	Build.box(g, Vector3(0.4, 0.08, 0.3), Vector3(0, 0.24, 0.04), c)
	# Ausgabefach (Mulde oben) mit einem Blatt
	Build.box(g, Vector3(0.3, 0.004, 0.2), Vector3(0, 0.282, 0.04), Color(0.3, 0.31, 0.33))
	Build.box(g, Vector3(0.21, 0.002, 0.15), Vector3(0, 0.285, 0.05), Color(0.98, 0.98, 0.97))
	# Scanner mit Vorlageneinzug obendrauf (auf Stützen über dem Ausgabefach)
	for x in [-0.19, 0.19]:
		Build.box(g, Vector3(0.02, 0.06, 0.3), Vector3(x, 0.31, 0.04), c)
	Build.box(g, Vector3(0.4, 0.05, 0.34), Vector3(0, 0.365, 0.03), c)
	Build.box(g, Vector3(0.3, 0.03, 0.2), Vector3(0, 0.405, 0.05), Color(0.7, 0.71, 0.73))
	# Papierkassette vorne
	Build.box(g, Vector3(0.36, 0.07, 0.006), Vector3(0, 0.045, -0.192), Color(0.78, 0.79, 0.8))
	Build.box(g, Vector3(0.1, 0.012, 0.01), Vector3(0, 0.07, -0.197), Color(0.3, 0.3, 0.32))
	# Bedienfeld schräg vorne rechts mit Display
	var bf := Node3D.new()
	bf.position = Vector3(-0.1, 0.215, -0.17)
	bf.rotation_degrees.x = -30
	g.add_child(bf)
	Build.box(bf, Vector3(0.16, 0.06, 0.01), Vector3.ZERO, Color(0.2, 0.21, 0.23))
	Build.box(bf, Vector3(0.09, 0.035, 0.002), Vector3(0.025, 0.002, -0.006), Color(0.55, 0.75, 0.9), 0.3)
	_anzeige = Build.label(bf, "", Vector3(0.025, 0.002, -0.0075), 18, Color(0.05, 0.1, 0.2), 0.00028)
	_anzeige.rotation_degrees.y = 180
	_led = Build.led(bf, Vector3(-0.06, 0.015, -0.006), 0.003)
	for i in 3:
		Build.box(bf, Vector3(0.012, 0.008, 0.004), Vector3(-0.065 + i * 0.016, -0.015, -0.006), Color(0.6, 0.6, 0.62))
	var lg := Build.label(g, "KRONWERK  LaserPro M400dn", Vector3(0.08, 0.15, -0.191), 22, Color(0.25, 0.27, 0.3), 0.0007)
	lg.rotation_degrees.y = 180
	# Rückseite: Netzwerk und Netzkabel zur Wand
	Build.box(g, Vector3(0.016, 0.014, 0.004), Vector3(0.12, 0.06, 0.192), Color(0.05, 0.05, 0.05))
	Build.box(self, Vector3(0.006, 0.006, 0.06), Vector3(0.12, SCHRANK_H + 0.06, 0.225), Color(0.15, 0.35, 0.8))
	Build.box(self, Vector3(0.006, SCHRANK_H + 0.06, 0.006), Vector3(0.12, (SCHRANK_H + 0.06) / 2, 0.255), Color(0.15, 0.35, 0.8))
	Build.collider(g, Vector3(0.4, 0.42, 0.38), Vector3(0, 0.21, 0))
	g.prompt_cb = func(_p): return "Multifunktionsgerät „Werkstatt-Laser“ – [E] Bedienfeld"
	g.on_interact = func(_p): bedienfeld()
	g.inspect_cb = func(): return inspect_text()
	_anzeige_setzen()


func inspect_text() -> String:
	return "Netzwerk-Laserdrucker der Werkstatt (Kronwerk LaserPro M400dn, fiktiv), angeschlossen per Netzwerkkabel im VLAN 20.\nNetzwerkdrucker brauchen eine feste Adresse (statisch am Gerät oder als DHCP-Reservierung): Die PCs drucken über einen Standard-TCP/IP-Port auf genau diese IP.\nDisplay: %s" % status_display()


func status_display() -> String:
	return "Bereit · IP %s" % ip


func _anzeige_setzen() -> void:
	if _anzeige:
		_anzeige.text = "Bereit\nIP %s" % ip
	if _led:
		Build.set_led(_led, true, Color(0.2, 1.0, 0.3))


## Antwortet der Drucker unter dieser Adresse?
func erreichbar(ziel: String) -> bool:
	return ziel == ip


## Aufträge in der Warteschlange am PC.
func auftraege_anzahl() -> int:
	return spooler.auftraege.size() if spooler != null else warteschlange


## Fehlertext, wenn die Testseite nicht gedruckt wurde.
func fehler_text() -> String:
	if spooler != null and spooler.status() != "":
		return "Der Auftrag wurde in die Warteschlange gestellt, aber nicht gedruckt: %s." % spooler.status()
	return "Fehler beim Drucken: Der Drucker antwortet nicht (IP_%s)." % anschluss


## Status der Warteschlange am PC (Druckverwaltung).
func status_am_pc() -> String:
	if spooler != null and spooler.status() != "":
		return spooler.status()
	if erreichbar(anschluss):
		return "Bereit"
	return "Fehler – Drucker antwortet nicht"


# ---------------------------------------------------------------- Bedienfeld

func bedienfeld() -> void:
	Game.add_time(10)
	if Game.fall and Game.fall.has_method("drucker_bedienfeld"):
		Game.fall.drucker_bedienfeld(ip)
	var t := "Display:  %s\n\nTCP/IPv4:  %s\nAdresse:  %s\nSubnetzmaske:  255.255.255.0\nGateway:  10.20.0.1\n\nZähler: %d Seiten" % [status_display(), "DHCP (automatisch)" if dhcp else "Manuell", ip, seiten]
	var opts: Array = [
		["Scannen > In Ordner (%s)" % scan_pfad, func(): scannen(); bedienfeld()],
		["Ausgabefach ansehen", ausgabefach],
		["Berichte > Konfigurationsseite drucken", konfigseite],
		["Berichte > Scan-Protokoll", protokoll_zeigen],
	]
	if trommel != null:
		t = trommel.display_zusatz(t)
		opts.append_array(trommel.optionen())
	opts.append(["Einstellungen > Netzwerk > TCP/IPv4", tcpip])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-Laser · Bedienfeld", t, opts, "", "Kronwerk LaserPro M400dn")


func konfigseite() -> void:
	Game.add_time(40)
	seiten += 1
	var t := "KONFIGURATIONSSEITE · Kronwerk LaserPro M400dn\n\nFirmware: 2026.11.3 (Update am 20.12.2026, Netzwerk auf Werkseinstellungen)\nHostname: WERKSTATT-LASER\nMAC-Adresse: %s\nIPv4-Konfiguration: %s\nIPv4-Adresse: %s\nSubnetzmaske: 255.255.255.0\nStandardgateway: 10.20.0.1\n%s\nDruckersprachen: PCL 6, PCL 5e (kein PostScript)\nDuplexeinheit: installiert · Fach 2: 500 Blatt\nRAW-Port 9100: aktiv · IPP: aktiv\nGedruckte Seiten: %d" % [MAC, "DHCP" if dhcp else "Manuell", ip, "DHCP-Server: 10.20.0.1 · Lease: 8 Tage" if dhcp else "", seiten]
	if Game.fall and Game.fall.has_method("drucker_konfig"):
		Game.fall.drucker_konfig(dhcp)
	Game.hud.show_dialog("Werkstatt-Laser · Konfigurationsseite", t, [["Zurück zum Bedienfeld", bedienfeld], ["Schließen", func(): Game.hud.close_dialog()]], "", "ausgedruckt")


func tcpip() -> void:
	Game.add_time(10)
	var t := "TCP/IPv4-Konfiguration\n\nAktuell: %s, %s\n\nFeste Adresse der Werkstatt-Laser laut Netzplan (Whiteboard): 10.20.0.20\nDHCP-Bereich der Firewall: 10.20.0.50 – 10.20.0.60" % ["DHCP" if dhcp else "Manuell", ip]
	Game.hud.show_dialog("Werkstatt-Laser · TCP/IPv4", t, [
		["Manuell: 10.20.0.20 / 255.255.255.0 / Gateway 10.20.0.1", func(): manuell_setzen(FEST); tcpip()],
		["Manuell: 10.20.0.55 / 255.255.255.0 / Gateway 10.20.0.1", func(): manuell_setzen("10.20.0.55"); tcpip()],
		["Automatisch (DHCP)", func(): dhcp_setzen(); tcpip()],
		["Zurück zum Bedienfeld", bedienfeld],
	], "", "Einstellungen")


func manuell_setzen(adresse: String) -> void:
	dhcp = false
	ip = adresse
	Game.add_time(Peripherie.eingabe_zeit(60))
	_anzeige_setzen()
	_geaendert()


func dhcp_setzen() -> void:
	dhcp = true
	ip = "10.20.0.63"
	Game.add_time(30)
	_anzeige_setzen()
	_geaendert()


func _geaendert() -> void:
	if Game.fall:
		Game.fall.log_event("Drucker: TCP/IPv4 %s, %s" % ["DHCP" if dhcp else "manuell", ip])
		if Game.fall.has_method("drucker_ip_geaendert"):
			Game.fall.drucker_ip_geaendert(ip, dhcp)


# ---------------------------------------------------------------- Scannen (SMB)

## Ein Blatt in den Netzwerkordner scannen; true = Datei liegt auf dem Server.
func scannen() -> bool:
	Game.add_time(45)
	var ok := scan_kennwort == server_kennwort
	var uhr := "Nr. %03d" % (scan_protokoll.size() + 41)
	if ok:
		scans += 1
		scan_protokoll.append("%s  Scan an %s  OK  (SCAN_%04d.pdf)" % [uhr, scan_pfad, scans])
		Game.msg("Werkstatt-Laser: Scan gesendet – SCAN_%04d.pdf liegt in %s." % [scans, scan_pfad])
	else:
		scan_protokoll.append("%s  Scan an %s  FEHLER 0x2F  SMB: STATUS_LOGON_FAILURE (Benutzer %s)" % [uhr, scan_pfad, scan_benutzer])
		Game.msg("Werkstatt-Laser: Senden fehlgeschlagen – Fehler 0x2F (Anmeldung am Zielordner).")
	if Game.fall:
		Game.fall.log_event("Scan an %s: %s" % [scan_pfad, "OK" if ok else "Fehler 0x2F"])
		if Game.fall.has_method("drucker_scan"):
			Game.fall.drucker_scan(ok)
	return ok


func protokoll_zeigen() -> void:
	Game.add_time(15)
	var t := "Scan-Protokoll (letzte Aufträge)\n\n"
	t += "\n".join(scan_protokoll.slice(maxi(0, scan_protokoll.size() - 8))) if not scan_protokoll.is_empty() else "(leer)"
	t += "\n\nFehler 0x2F = Anmeldung am SMB-Ziel abgelehnt: Benutzername oder Kennwort im Adressbuch stimmt nicht."
	if Game.fall and Game.fall.has_method("scan_protokoll_gelesen"):
		Game.fall.scan_protokoll_gelesen(scan_protokoll.any(func(z): return "0x2F" in z))
	Game.hud.show_dialog("Werkstatt-Laser · Scan-Protokoll", t, [["Zurück zum Bedienfeld", bedienfeld], ["Schließen", func(): Game.hud.close_dialog()]], "", "Berichte")


# ---------------------------------------------------------------- am PC

## Testseite über den Anschluss des PCs; true = gedruckt.
func testseite() -> bool:
	Game.add_time(30)
	var ok := erreichbar(anschluss) and (spooler == null or spooler.status() == "")
	if spooler != null and spooler.blockiert():
		spooler.auftraege.append({"name": "Testseite", "besitzer": "werkstatt", "seiten": 1, "status": "", "defekt": false})
	if ok:
		seiten += 1 + auftraege_anzahl()
		warteschlange = 0
		if spooler != null:
			spooler.auftraege.clear()
		_ausgeben()
	if Game.fall:
		Game.fall.log_event("Testseite: %s" % ("gedruckt" if ok else "Fehler, Drucker antwortet nicht"))
		if Game.fall.has_method("drucker_testseite"):
			Game.fall.drucker_testseite(ok)
	return ok


## Was im Ausgabefach landet, hängt vom Treiber ab (6.7).
func _ausgeben() -> void:
	var t := ""
	match treiber:
		"Kronwerk Universal PS":
			seiten += 13
			t = "14 Seiten Zeichensalat: „%!PS-Adobe-3.0 … %%Creator: Kronwerk Universal … /showpage“ – der PostScript-Code ist als Text gedruckt."
		"Kronwerk LaserPro 200 PCL5":
			t = "Testseite lesbar. Darauf: „Treiber: Kronwerk LaserPro 200 PCL5 · Duplexeinheit: nicht installiert · Fach 2: nicht verfügbar“."
		_:
			t = "Testseite sauber. Darauf: „Treiber: Kronwerk LaserPro 400 PCL6 · Duplexeinheit: installiert · Fach 2: 500 Blatt“."
	if trommel != null:
		t = trommel.muster(t)
	ausgabe.push_front(t)


func ausgabefach() -> void:
	Game.add_time(10)
	if Game.fall and Game.fall.has_method("ausgabe_angesehen"):
		Game.fall.ausgabe_angesehen(ausgabe[0] if not ausgabe.is_empty() else "")
	var t := "Ausgabefach (oben auf dem Gerät):\n\n"
	if ausgabe.is_empty():
		t += "leer"
	for i in mini(ausgabe.size(), 3):
		t += "%s %s\n\n" % ["Oben:" if i == 0 else "Darunter:", ausgabe[i]]
	Game.hud.show_dialog("Werkstatt-Laser · Ausgabefach", t, [["Zurück zum Bedienfeld", bedienfeld], ["Schließen", func(): Game.hud.close_dialog()]], "", "Papier")


## Treiber der Warteschlange am PC wechseln (Druckverwaltung).
func treiber_setzen(t: String) -> void:
	treiber = t
	Game.add_time(Peripherie.eingabe_zeit(60))
	if Game.fall:
		Game.fall.log_event("Druckertreiber am PC: " + t)
		if Game.fall.has_method("drucker_treiber"):
			Game.fall.drucker_treiber(t)


func anschluss_aendern(adresse: String) -> void:
	anschluss = adresse
	Game.add_time(Peripherie.eingabe_zeit(45))
	if Game.fall:
		Game.fall.log_event("Druckeranschluss am PC: IP_%s" % adresse)
		if Game.fall.has_method("drucker_anschluss"):
			Game.fall.drucker_anschluss(adresse)
