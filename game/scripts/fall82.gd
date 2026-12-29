class_name Fall82
extends FallNotfall
## Auftrag 8.2: „Server fs01 ist aus – keiner kann arbeiten“ – Notfalltag (Kapitel 8): Der Rackserver RS-220 (fs01)
## ist um 06:41 ausgefallen, die Systemplatine meldet einen Spannungsfehler am CPU-Spannungsregler; er lässt sich
## nicht mehr einschalten. Ersatz kommt per Herstellerservice erst am nächsten Arbeitstag. Methode nach dem
## Notfallhandbuch (Wiederanlaufplan): Fernwartung lesen (Ereignis, Seriennummer), Kaltstart ohne Erfolg, dann
## Sofortwiederherstellung: fs01 aus dem letzten Punkt als VM direkt auf dem Sicherungs-NAS starten, mit der
## Original-Netzwerkkonfiguration (VLAN 20, 10.20.0.10); Test per ping fs01 vom Werkstatt-PC, Garantiefall melden,
## Kollegen informieren, Rückmigration planen. Fallen: Platten in einen PC umstecken (Fangfrage), auf den Techniker
## warten (Fangfrage), VM im Management-Netz (fs01 bleibt unerreichbar), ältester Punkt.
## Fehlerkatalog: not-serverausfall. Koordinaten: Werkstatt-PC am Stellplatz von Werkbank 2.

const SERIE := "RS220-7K3M91"
const PUNKTE := {"gestern": "gestern 22:00", "woche": "vor 7 Tagen (Wochensicherung)"}
const NETZE := {"vlan20": "VLAN 20 Werkstatt, feste IP 10.20.0.10 wie das Original", "mgmt": "Standardnetz der NAS-VMs (VLAN 23 Management, DHCP)"}

const FRAGEN_82 := [
	{"id": "was", "frage": "Was geht genau nicht?",
		"antwort": "Nichts! Keine Ablage, keine Images, keine Treiber. Der Server im Schrank ist dunkel, nur vorne blinkt eine gelbe LED.",
		"notiz": "fs01 (RS-220) aus, gelbe Status-LED blinkt. Alle Dienste der Ablage stehen."},
	{"id": "seit", "frage": "Seit wann?",
		"antwort": "Die Fernwartung hat um 06:41 eine Mail geschickt. Seit wir um sieben angefangen haben, geht nichts.",
		"notiz": "Ausfall 06:41, vor Arbeitsbeginn. Die Nachtsicherung um 22:00 lief vorher."},
	{"id": "plan", "frage": "Was sagt das Notfallhandbuch zu fs01?",
		"antwort": "Wiederanlauf binnen einer Stunde. Dafür haben wir die Sofortwiederherstellung auf dem Sicherungs-NAS gekauft. Steht alles im Handbuch am Werkstatt-PC.",
		"notiz": "RTO fs01: 60 min. Weg laut Handbuch: Sofortwiederherstellung als VM auf dem Sicherungs-NAS."},
	{"id": "vertrag", "frage": "Haben wir einen Wartungsvertrag für den Server?",
		"antwort": "Ja, Vor-Ort-Service am nächsten Arbeitstag. Dafür brauchen die die Seriennummer.",
		"notiz": "Herstellerservice: Vor-Ort nächster Arbeitstag, Seriennummer aus der Fernwartung."},
	# Fangfragen
	{"id": "platten", "falle": true, "frage": "Ich stecke die Platten einfach in einen PC und hole die Daten so runter, ja?",
		"antwort": "Das ist doch ein RAID mit acht Platten am Controller. Kann ein PC das überhaupt lesen?",
		"notiz": "Falle: RAID-Platten gehören an ihren Controller. Umstecken riskiert die Daten, die Sicherung ist der sichere Weg."},
	{"id": "warten", "falle": true, "frage": "Der Techniker kommt doch morgen. Warten wir einfach?",
		"antwort": "Bis morgen? Dann stehen sechs Leute einen ganzen Tag. Dafür haben wir doch den Notfallplan.",
		"notiz": "Falle: Warten kostet einen Arbeitstag. Der Notfallplan sieht den Wiederanlauf aus der Sicherung vor."},
]

const ZEILEN_82 := [
	{"id": "fa", "text": "Notfall: Dateiserver fs01 (RS-220) seit 06:41 ausgefallen, alle Freigaben weg"},
	{"id": "befund", "text": "Befund: Fernwartung meldet Spannungsfehler am CPU-Spannungsregler, Einschalten scheitert (auch nach Kaltstart)"},
	{"id": "platten", "text": "RAID-Platten in einen PC umgesteckt und Daten ausgelesen"},
	{"id": "vm", "text": "Sofortwiederherstellung: fs01 aus dem Punkt gestern 22:00 als VM auf dem Sicherungs-NAS gestartet (VLAN 20, 10.20.0.10)"},
	{"id": "test1", "text": "Test: ping fs01 vom Werkstatt-PC erfolgreich, Freigaben erreichbar"},
	{"id": "garantie", "text": "Garantiefall beim Hersteller gemeldet (Seriennummer RS220-7K3M91), Techniker kommt nächsten Arbeitstag"},
	{"id": "neu", "text": "Server neu installiert"},
	{"id": "kunde", "text": "Kollegen informiert: Datenstand gestern 22:00, Rückmigration nach der Reparatur außerhalb der Arbeitszeit"},
]

var bmc_gelesen := false
var kaltstart := false
var einschaltversuche := 0
var handbuch := false
var vm_laeuft := false
var vm_punkt := ""
var vm_netz := ""
var test_ok := false
var ping_fehl := false        ## vor dem Wiederanlauf: ping fs01 ohne Antwort gesehen
var garantie := false


func _init() -> void:
	last_line = "Notfall! Der Server ist aus, keiner kann arbeiten. In einer Stunde kommen die ersten Kunden."


func auftrag_id() -> String:
	return "8.2"


func titel() -> String:
	return "Auftrag 8.2: „Server fs01 ist aus – keiner kann arbeiten“"


func richtzeit() -> float:
	return 3600.0


func rto() -> float:
	return 3600.0


func fragen() -> Array:
	return FRAGEN_82


func ticket_zeilen() -> Array:
	return ZEILEN_82


func ticket_nr() -> String:
	return "#20261224-82"


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	werkstatt_pc_aufstellen(pc, c13, 1)


## fs01 erreichbar? Fragt FensterCmd.ping (Ziel „server“).
func server_online() -> bool:
	return vm_laeuft and vm_netz == "vlan20"


func _dienst_laeuft() -> bool:
	return server_online()


func accept_device() -> void:
	super()
	last_line = "Fernwartung, Notfallhandbuch und Sicherung findest du am Werkstatt-PC am Stehpult. Zum Testen steht ein PC auf Werkbank 2."
	Game.msg("Ticket %s angelegt. Notfall: Werkstatt-PC (Stehpult) für Fernwartung, Handbuch und Sicherung; Test-PC auf Werkbank 2." % ticket_nr())


# ---------------------------------------------------------------- Werkstatt-PC

func werkstatt_pc_optionen() -> Array:
	return [["Notfallhandbuch: Wiederanlaufplan fs01", konsole_handbuch],
		["Fernwartung RS-220 (fs01)", konsole_bmc],
		["Datensicherung: Sofortwiederherstellung", konsole_sicherung],
		["Herstellerservice: Garantiefall melden", konsole_service]]


func konsole_handbuch() -> void:
	add_time(60)
	if not handbuch:
		handbuch = true
		log_event("Notfallhandbuch gelesen: Wiederanlaufplan fs01")
	var t := "Notfallhandbuch Werkstatt · Wiederanlaufplan fs01 (Dateiablage, Images, Treiber)\n\n"
	t += "Wiederanlaufzeit (RTO): 60 Minuten · tolerierter Datenverlust (RPO): 24 Stunden\n\n"
	t += "1. Fernwartung prüfen: Ereignisse, Fehlerbild, Seriennummer.\n2. Einmal Kaltstart (Netzteile 30 s stromlos). Kein weiteres Probieren.\n"
	t += "3. Startet der Server nicht: Sofortwiederherstellung – fs01 aus dem letzten Punkt als VM auf dem Sicherungs-NAS starten,\n    Netzwerk wie das Original (VLAN 20, 10.20.0.10), sonst finden die PCs den Server nicht.\n"
	t += "4. Test von einem Arbeitsplatz: ping fs01, Freigabe öffnen.\n5. Garantiefall melden (Vor-Ort-Service nächster Arbeitstag).\n"
	t += "6. Kollegen informieren. Nach der Reparatur: Rückmigration der VM auf den RS-220 außerhalb der Arbeitszeit."
	Game.hud.show_dialog("Werkstatt-PC · Notfallhandbuch", t, [["Zurück", Game.hud.close_dialog]], "", "Wiederanlaufplan")


func konsole_bmc() -> void:
	add_time(30)
	if not bmc_gelesen:
		bmc_gelesen = true
		log_event("Fernwartung: Spannungsfehler Systemplatine (VR CPU 1), System aus")
	var t := "Fernwartung RS-220 · Seriennummer %s · Garantie bis 03/2028 (Vor-Ort, nächster Arbeitstag)\n\n" % SERIE
	t += "Status: aus · Status-LED gelb blinkend · Netzteile 1 und 2: OK (Eingang 230 V)\n\nEreignisprotokoll:\n"
	t += "  06:41:07  Systemplatine: Spannungsregler CPU 1 (VR_CPU1) – Fehler, Überstrom\n  06:41:07  System aus (Schutzabschaltung)\n"
	if einschaltversuche > 0:
		t += "  %d Einschaltversuch(e): Einschalten fehlgeschlagen – VR_CPU1 meldet Fehler\n" % einschaltversuche
	if kaltstart:
		t += "  Kaltstart: Netzteile 30 s stromlos, danach Einschalten fehlgeschlagen – VR_CPU1 meldet Fehler\n"
	var opts: Array = [["Einschalten", func():
		einschaltversuche += 1
		add_time(90)
		if einschaltversuche == 3:
			malus.append([-5, "Server immer wieder eingeschaltet: Bei einem Spannungsfehler kann jeder Versuch weitere Bauteile schädigen."])
		log_event("Fernwartung: Einschalten fehlgeschlagen (VR_CPU1)")
		Game.msg("Lüfter drehen kurz hoch, nach zwei Sekunden ist der Server wieder aus. Status-LED gelb.")
		konsole_bmc()]]
	if not kaltstart:
		opts.append(["Kaltstart: Netzteile 30 s stromlos schalten, dann einschalten", kaltstart_machen])
	opts.append(["Zurück", Game.hud.close_dialog])
	Game.hud.show_dialog("Werkstatt-PC · Fernwartung", t, opts, "", "BMC")


func kaltstart_machen() -> void:
	kaltstart = true
	add_time(150)
	log_event("Kaltstart (Netzteile 30 s stromlos): Einschalten weiterhin fehlgeschlagen")
	konsole_bmc()


func konsole_sicherung() -> void:
	add_time(30)
	var t := "Datensicherung · Sicherungs-NAS mit VM-Dienst (Sofortwiederherstellung)\n\n"
	t += "Punkte von fs01:\n  gestern 22:00                   Erfolgreich\n  vorgestern 22:00                Erfolgreich\n  vor 7 Tagen (Wochensicherung)   Erfolgreich\n\n"
	if vm_laeuft:
		t += "VM fs01: läuft seit dem Start · Punkt %s · Netzwerk: %s" % [PUNKTE[vm_punkt], NETZE[vm_netz]]
	else:
		t += "VM fs01: nicht gestartet"
	var opts: Array = []
	if not vm_laeuft:
		opts.append(["Sofortwiederherstellung starten …", _assistent])
		opts.append(["Vollständige Wiederherstellung auf neue Hardware", func():
			add_time(30)
			Game.msg("Dafür fehlt die Hardware: Der Ersatz kommt erst morgen. Die Sofortwiederherstellung braucht keinen eigenen Server.")])
	else:
		opts.append(["VM-Netzwerk ändern …", _netz_dialog])
		opts.append(["VM fs01 stoppen", func():
			vm_laeuft = false
			add_time(60)
			log_event("VM fs01 gestoppt")
			konsole_sicherung()])
	opts.append(["Zurück", Game.hud.close_dialog])
	Game.hud.show_dialog("Werkstatt-PC · Datensicherung", t, opts, "", "Sofortwiederherstellung")


func _assistent() -> void:
	var opts: Array = []
	for p in ["gestern", "woche"]:
		opts.append(["Punkt %s" % PUNKTE[p], _netz_dialog.bind(p)])
	opts.append(["Abbrechen", konsole_sicherung])
	Game.hud.show_dialog("Sofortwiederherstellung · Schritt 1 von 2", "Welcher Wiederherstellungspunkt soll als VM starten?", opts, "", "Assistent")


func _netz_dialog(p: String = "") -> void:
	var opts: Array = []
	for n in ["mgmt", "vlan20"]:
		opts.append([NETZE[n], vm_starten.bind(p if p != "" else vm_punkt, n)])
	opts.append(["Abbrechen", konsole_sicherung])
	Game.hud.show_dialog("Sofortwiederherstellung · Netzwerk", "Netzwerk der VM fs01:", opts, "", "Assistent")


func vm_starten(p: String, n: String) -> void:
	var neu := not vm_laeuft
	vm_punkt = p
	vm_netz = n
	vm_laeuft = true
	test_ok = false
	add_time(300 if neu else 60)
	log_event("VM fs01 %s: Punkt %s, Netzwerk %s" % ["gestartet" if neu else "umkonfiguriert", PUNKTE[p], "VLAN 20, 10.20.0.10" if n == "vlan20" else "VLAN 23, DHCP"])
	Game.msg("VM fs01 läuft (%s)." % NETZE[n])
	konsole_sicherung()


func konsole_service() -> void:
	add_time(30)
	var t := "Herstellerservice · Garantiefall melden\n\n"
	if garantie:
		t += "Fall 4471-2286 eröffnet für %s: Systemplatine, Vor-Ort-Techniker morgen 08:00 bis 12:00." % SERIE
		Game.hud.show_dialog("Werkstatt-PC · Herstellerservice", t, [["Zurück", Game.hud.close_dialog]], "", "Service")
		return
	t += "Für die Meldung braucht der Hersteller die Seriennummer und das Fehlerbild aus der Fernwartung."
	var opts: Array = []
	if bmc_gelesen:
		opts.append(["Melden: %s, VR_CPU1-Fehler, startet nicht" % SERIE, garantie_melden])
	else:
		t += "\n\nSeriennummer und Fehlerbild stehen in der Fernwartung."
	opts.append(["Zurück", Game.hud.close_dialog])
	Game.hud.show_dialog("Werkstatt-PC · Herstellerservice", t, opts, "", "Service")


func garantie_melden() -> void:
	garantie = true
	add_time(300)
	log_event("Garantiefall gemeldet (%s): Techniker kommt nächsten Arbeitstag" % SERIE)
	konsole_service()


## Hook aus FensterCmd.ping: Test vom Arbeitsplatz.
func ping_ergebnis(art: String, erreichbar: bool) -> void:
	if art != "server":
		return
	if not erreichbar and not ping_fehl:
		ping_fehl = true
		log_event("ping fs01: keine Antwort")
	if erreichbar and server_online() and not test_ok:
		test_ok = true
		log_event("ping fs01: Antwort von 10.20.0.10 (VM auf dem Sicherungs-NAS)")


# ---------------------------------------------------------------- Rückmeldung und Bewertung

func _ursache_bekannt() -> bool:
	return bmc_gelesen


func informieren_text() -> String:
	return "Kollegen informieren: Stand gestern 22:00, Techniker morgen, Rückmigration abends"


func inform() -> void:
	informed = true
	add_time(90)
	last_line = "Stand von gestern Abend reicht, heute früh hat ja keiner gespeichert. Und die Rückmigration machen wir morgen nach Feierabend. Super!"
	log_event("Kollegen informiert: Datenstand gestern 22:00, Techniker morgen, Rückmigration außerhalb der Arbeitszeit")
	talk_customer()


func _behoben() -> bool:
	return server_online()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return bmc_gelesen and kaltstart
		"platten":
			return false
		"vm":
			return server_online() and vm_punkt == "gestern"
		"test1":
			return test_ok and server_online()
		"garantie":
			return garantie
		"neu":
			return false
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var fc := _falsche_angaben()
	var doc_core: bool = doc.get("fa", false) and doc.get("vm", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and vm_punkt == "gestern" and test_ok and doc_core and doc.get("test1", false) and fc.is_empty()
	var gold: bool = silver and bmc_gelesen and kaltstart and doc.get("befund", false) and garantie and doc.get("garantie", false) \
		and informed and in_rto() and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "fs01 läuft wieder (VM im VLAN 20 mit 10.20.0.10)"],
		[vm_punkt == "gestern", "Letzter Punkt verwendet (gestern 22:00)"],
		[test_ok, "Test vom Arbeitsplatz: ping fs01"],
		[doc_core, "Ticket: Ausfall und Wiederanlauf dokumentiert"],
		[fc.is_empty(), "Ticket: keine falschen Angaben"],
		[bmc_gelesen and kaltstart, "Sonderleistung: Fehlerbild belegt, einmal Kaltstart"],
		[garantie, "Sonderleistung: Garantiefall mit Seriennummer gemeldet"],
		[informed, "Kollegen informiert (Datenstand, Rückmigration)"],
		_rto_kriterium(),
		[in_time, "Innerhalb der Richtzeit (%s / %s)" % [mmss(game_time), mmss(richtzeit())]],
	]
	return _ergebnis(medal, crit, fc)


func notfall_ziel() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen: Was ist ausgefallen?"
	if not bmc_gelesen:
		return "Fernwartung am Werkstatt-PC (Stehpult): Warum ist fs01 aus?"
	if not vm_laeuft:
		return "Der RS-220 startet nicht. Notfallhandbuch: Wie kommt fs01 ohne Server zurück?"
	if not server_online():
		return "Die VM läuft, aber die PCs finden fs01 nicht. Netzwerk der VM prüfen."
	if not test_ok:
		return "Vom Test-PC auf Werkbank 2 prüfen: ping fs01."
	return "Garantiefall melden, Ticket [N], Kollegen informieren, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Kurz fragen: was, seit wann, was sagt das Notfallhandbuch, welcher Wartungsvertrag?"
	if not bmc_gelesen:
		return "Am Werkstatt-PC: Fernwartung RS-220 – Ereignisprotokoll und Seriennummer."
	if not kaltstart and not vm_laeuft:
		return "Einmal Kaltstart über die Fernwartung ist Pflicht laut Handbuch – danach nicht weiter probieren."
	if not vm_laeuft:
		return "Datensicherung > Sofortwiederherstellung: Punkt gestern 22:00, Netzwerk wie das Original."
	if not server_online():
		return "Im Management-Netz (VLAN 23) erreicht kein Arbeitsplatz die VM. Netzwerk auf VLAN 20 mit 10.20.0.10 ändern."
	if not test_ok:
		return "Am Test-PC (Werkbank 2) Eingabeaufforderung: ping fs01."
	if not garantie:
		return "Herstellerservice: Garantiefall mit der Seriennummer aus der Fernwartung melden."
	return super()


func _idealer_weg() -> String:
	var t := "Kurz fragen (was, seit wann, Notfallhandbuch, Wartungsvertrag). Fernwartung: VR_CPU1-Fehler, Seriennummer. Einmal Kaltstart, dann nicht weiter probieren. "
	t += "Sofortwiederherstellung: fs01 aus dem Punkt gestern 22:00 als VM auf dem Sicherungs-NAS starten, Netzwerk wie das Original (VLAN 20, 10.20.0.10). "
	t += "Test vom Arbeitsplatz: ping fs01. Garantiefall melden, Kollegen informieren (Datenstand gestern 22:00, Rückmigration nach der Reparatur außerhalb der Arbeitszeit). "
	t += "Keine RAID-Platten in einen PC umstecken, nicht auf den Techniker warten."
	return t
