class_name Fall326
extends FallAdmin
## Auftrag 3.26: „Remotedesktop auf den Diagnose-PC geht nicht“ – interner Auftrag: Meister Schröder will sich vom
## Werkstatt-PC am Stehpult per Remotedesktop auf den Diagnose-PC (Werkstatt-PC auf Werkbank 2, Name WB2-DIAG)
## verbinden, mit seinem normalen Konto „schroeder“. Drei Dinge fehlen: Remotedesktop ist aus (fDenyTSConnections = 1),
## die Firewall-Regelgruppe „Remotedesktop“ ist deaktiviert (wer nur den Registrierungswert ändert, schaltet sie
## nicht mit ein), und „schroeder“ ist nicht in der lokalen Gruppe „Remotedesktopbenutzer“. Methode: Gegenprobe vom
## Stehpult (mstsc), `reg query`/`reg add` für fDenyTSConnections, `netsh advfirewall firewall set rule
## group="Remotedesktop" new enable=yes`, `net localgroup Remotedesktopbenutzer schroeder /add`, Gegenprobe.
## Fallen: schroeder zum Administrator machen, Firewall abschalten. Fehlerbild: os-remotedesktop.
## Koordinaten: Werkstatt-PC auf Werkbank 2.

const PC_NAME := "WB2-DIAG"
const TS_KEY := "hklm\\system\\currentcontrolset\\control\\terminal server"

const FRAGEN_326 := [
	{"id": "was", "frage": "Was passiert, wenn du dich verbindest?",
		"antwort": "Remotedesktop sagt, es kann keine Verbindung herstellen. Der Remotezugriff sei nicht aktiviert oder so.",
		"notiz": "mstsc: keine Verbindung – Remotezugriff aus, PC aus oder nicht erreichbar."},
	{"id": "konto", "frage": "Mit welchem Konto meldest du dich an?",
		"antwort": "Mit meinem normalen Konto, schroeder. Admin brauch ich da nicht, ich will nur die Diagnose-Ergebnisse ansehen.",
		"notiz": "Konto schroeder, kein Admin nötig: Gruppe Remotedesktopbenutzer."},
	{"id": "neu", "frage": "Ist der Diagnose-PC neu eingerichtet?",
		"antwort": "Ja, Jonas hat ihn letzte Woche neu aufgesetzt. Beim alten ging es.",
		"notiz": "Neu aufgesetzt: Remotedesktop, Firewall-Regeln und Gruppen sind auf Standard (aus)."},
	# Fangfrage
	{"id": "admin", "falle": true, "frage": "Ich mache dich auf dem PC einfach zum Administrator, dann darfst du dich verbinden.",
		"antwort": "Admin? Ich will doch nur Ergebnisse ansehen. Lass mal lieber.",
		"notiz": "Falle: Für Remotedesktop reicht die Gruppe Remotedesktopbenutzer."},
]

const ZEILEN_326 := [
	{"id": "fa", "text": "Auftrag: Remotedesktop vom Stehpult auf WB2-DIAG (Konto schroeder) geht nicht"},
	{"id": "befund", "text": "Befund: fDenyTSConnections = 1, Firewall-Regelgruppe Remotedesktop deaktiviert, schroeder nicht in Remotedesktopbenutzer"},
	{"id": "admin", "text": "schroeder in die Gruppe Administratoren aufgenommen"},
	{"id": "inst", "text": "Remotedesktop aktiviert, Firewall-Regeln Remotedesktop aktiviert, schroeder in Remotedesktopbenutzer"},
	{"id": "test1", "text": "Test vom Stehpult: mstsc /v:WB2-DIAG als schroeder verbunden"},
	{"id": "kunde", "text": "Meister informiert: Verbindung mit mstsc /v:WB2-DIAG"},
]

var rdp_an := false
var fw_regel := false
var fw_aus := false
var mitglieder: Array = []        ## lokale Gruppe Remotedesktopbenutzer
var admins: Array = ["Administrator", "werkstatt"]
var befund_aussen := false
var befund_reg := false
var befund_fw := false
var befund_gruppe := false
var test_ok := false
var admin_falle := false


func _init() -> void:
	last_line = "Moin! Ich komm vom Stehpult nicht per Remotedesktop auf den neuen Diagnose-PC an Werkbank 2. Kannst du das einrichten?"


func auftrag_id() -> String:
	return "3.26"


func titel() -> String:
	return "Auftrag 3.26: „Remotedesktop auf den Diagnose-PC geht nicht“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_326


func ticket_zeilen() -> Array:
	return ZEILEN_326


func ticket_nr() -> String:
	return "#20261223-326"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder will die Diagnose-Ergebnisse vom Stehpult aus ansehen.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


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



func werkstatt_pc_optionen() -> Array:
	return [["Gegenprobe: Remotedesktop auf WB2-DIAG als schroeder (mstsc /v:WB2-DIAG)", gegenprobe]]


func _erreichbar() -> bool:
	return Game.pc != null and Game.pc.state == OfficePC.S.RUNNING and rdp_an and (fw_regel or fw_aus)


func _darf() -> bool:
	return "schroeder" in mitglieder or "schroeder" in admins


func gegenprobe() -> void:
	Game.add_time(40, "netz")
	var t := "Remotedesktopverbindung · WB2-DIAG · Benutzer: werkstatt\\schroeder\n\n"
	if not _erreichbar():
		t += "Remotedesktop kann aus einem der folgenden Gründe keine Verbindung mit dem Remotecomputer herstellen:\n1) Der Remotezugriff auf den Server ist nicht aktiviert.\n2) Der Remotecomputer ist ausgeschaltet.\n3) Der Remotecomputer ist nicht im Netzwerk verfügbar."
		if not befund_aussen:
			befund_aussen = true
			log_event("Gegenprobe mstsc: keine Verbindung")
	elif not _darf():
		t += "Die Verbindung wurde verweigert, da das Benutzerkonto nicht zur Remoteanmeldung berechtigt ist."
		log_event("Gegenprobe mstsc: Konto nicht berechtigt")
	else:
		t += "Verbunden. Desktop von WB2-DIAG, angemeldet als schroeder.\n(Die lokale Sitzung am Diagnose-PC wurde gesperrt.)"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Gegenprobe mstsc: verbunden als schroeder")
	Game.hud.show_dialog("Werkstatt-PC · Remotedesktop", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Gegenprobe")


## reg, netsh advfirewall firewall, net localgroup und netstat über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var a := " ".join(args)
	var al := a.to_lower().replace("\"", "")
	if p == "reg":
		if not TS_KEY in al.replace("hkey_local_machine", "hklm"):
			return null
		Game.add_time(5)
		if al.begins_with("query"):
			if not rdp_an and not befund_reg:
				befund_reg = true
				log_event("reg query: fDenyTSConnections 0x1")
			return "\nHKEY_LOCAL_MACHINE\\System\\CurrentControlSet\\Control\\Terminal Server\n    fDenyTSConnections    REG_DWORD    0x%d\n" % (0 if rdp_an else 1)
		if al.begins_with("add") and "/v fdenytsconnections" in al:
			var i := al.find("/d ")
			var w := al.substr(i + 3).strip_edges().get_slice(" ", 0) if i >= 0 else ""
			if w != "0" and w != "1":
				return "FEHLER: Ungültige Syntax. Beispiel: reg add \"HKLM\\System\\CurrentControlSet\\Control\\Terminal Server\" /v fDenyTSConnections /t REG_DWORD /d 0 /f"
			rdp_an = w == "0"
			test_ok = false
			log_event("fDenyTSConnections = %s" % w)
			return "Der Vorgang wurde erfolgreich beendet."
		return null
	if p == "netsh" and al.begins_with("advfirewall"):
		Game.add_time(5, "netz")
		if "firewall set rule group=remotedesktop new enable=yes" in al:
			fw_regel = true
			test_ok = false
			log_event("Firewall-Regelgruppe Remotedesktop aktiviert")
			return "\n3 Regel(n) wurden aktualisiert.\nOk."
		if "firewall set rule group=remotedesktop new enable=no" in al:
			fw_regel = false
			return "\n3 Regel(n) wurden aktualisiert.\nOk."
		if "firewall show rule" in al and "remotedesktop" in al:
			if not fw_regel and not befund_fw:
				befund_fw = true
				log_event("Firewall: Regeln Remotedesktop deaktiviert")
			var j := "Ja" if fw_regel else "Nein"
			var t := ""
			for r in [["Remotedesktop - Benutzermodus (TCP eingehend)", "TCP"], ["Remotedesktop - Benutzermodus (UDP eingehend)", "UDP"], ["Remotedesktop - Schatten (TCP eingehend)", "TCP"]]:
				t += "\nRegelname:                            %s\n----------------------------------------------------------------------\nAktiviert:                            %s\nRichtung:                             Eingehend\nProfile:                              Domäne,Privat\nGruppierung:                          Remotedesktop\nProtokoll:                            %s\nLokaler Port:                         3389\nAktion:                               Zulassen\n" % [r[0], j, r[1]]
			return t + "Ok."
		if al.begins_with("advfirewall set allprofiles state off"):
			fw_aus = true
			malus.append([-15, "Firewall abgeschaltet statt die Regelgruppe Remotedesktop zu aktivieren."])
			return "Ok."
		return null
	if p == "net" and al.begins_with("localgroup"):
		Game.add_time(4)
		var rest := al.substr(10).strip_edges()
		var gruppe := ""
		var liste: Array = []
		if rest.begins_with("remotedesktopbenutzer"):
			gruppe = "Remotedesktopbenutzer"
			liste = mitglieder
		elif rest.begins_with("administratoren"):
			gruppe = "Administratoren"
			liste = admins
		else:
			return null
		var teile := rest.split(" ", false)
		if teile.size() >= 3 and teile[2] in ["/add", "/delete"]:
			var wer := str(teile[1])
			if wer != "schroeder" and wer != "jonas":
				return "Systemfehler 1332 aufgetreten.\n\nKeine Zuordnung zwischen Kontennamen und Sicherheitskennungen wurde durchgeführt.\n(Unbekanntes Konto „%s“.)" % wer
			if teile[2] == "/add":
				if wer in liste:
					return "Systemfehler 1378 aufgetreten.\n\nDer angegebene Kontoname ist bereits ein Mitglied der Gruppe."
				liste.append(wer)
				if gruppe == "Administratoren" and not admin_falle:
					admin_falle = true
					malus.append([-15, "schroeder zum lokalen Administrator gemacht – Remotedesktopbenutzer reicht."])
			else:
				if not wer in liste:
					return "Systemfehler 1377 aufgetreten.\n\nDer angegebene Kontoname ist kein Mitglied der Gruppe."
				liste.erase(wer)
			test_ok = false
			log_event("net localgroup %s %s %s" % [gruppe, wer, teile[2]])
			return "Der Befehl wurde erfolgreich ausgeführt."
		if gruppe == "Remotedesktopbenutzer" and not "schroeder" in mitglieder and not befund_gruppe:
			befund_gruppe = true
			log_event("net localgroup Remotedesktopbenutzer: schroeder fehlt")
		var t := "Aliasname     %s\nBeschreibung  %s\n\nMitglieder\n\n-------------------------------------------------------------------------------\n" % [gruppe, "Die Mitglieder dieser Gruppe erhalten das Recht, sich remote anzumelden." if gruppe == "Remotedesktopbenutzer" else "Administratoren haben vollständigen und uneingeschränkten Zugriff auf den Computer bzw. die Domäne."]
		for m in liste:
			t += str(m) + "\n"
		return t + "Der Befehl wurde erfolgreich ausgeführt."
	if p == "netstat":
		Game.add_time(4, "netz")
		var t2 := "\nAktive Verbindungen\n\n  Proto  Lokale Adresse         Remoteadresse          Status\n  TCP    0.0.0.0:135            0.0.0.0:0              ABHÖREN\n  TCP    0.0.0.0:445            0.0.0.0:0              ABHÖREN\n"
		if rdp_an:
			t2 += "  TCP    0.0.0.0:3389           0.0.0.0:0              ABHÖREN\n"
		return t2 + "  TCP    0.0.0.0:5040           0.0.0.0:0              ABHÖREN"
	return null


func _behoben() -> bool:
	return rdp_an and fw_regel and not fw_aus and "schroeder" in mitglieder and not admin_falle


func _ursache_bekannt() -> bool:
	return befund_aussen and befund_reg and befund_gruppe


func informieren_text() -> String:
	return "Meister informieren (mstsc /v:WB2-DIAG)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Läuft! Und ich bin kein Admin – auch gut so."
	log_event("Meister informiert (Remotedesktop eingerichtet)")
	talk_customer()


func admin_ziel() -> String:
	if not befund_aussen:
		return "Gegenprobe am Werkstatt-PC (Stehpult): mstsc /v:WB2-DIAG."
	if not rdp_an:
		return "Am Diagnose-PC: reg query/add „HKLM\\System\\CurrentControlSet\\Control\\Terminal Server“ /v fDenyTSConnections"
	if not fw_regel:
		return "Firewall: netsh advfirewall firewall set rule group=\"Remotedesktop\" new enable=yes"
	if not "schroeder" in mitglieder:
		return "net localgroup Remotedesktopbenutzer schroeder /add"
	if not test_ok:
		return "Gegenprobe am Werkstatt-PC wiederholen."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Diagnose-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not rdp_an:
		return "Auf einem neu aufgesetzten PC ist Remotedesktop aus. Der Schalter ist der Registrierungswert fDenyTSConnections."
	if not fw_regel:
		return "Der Registrierungswert allein öffnet die Firewall nicht. Regelgruppe „Remotedesktop“ aktivieren."
	if not "schroeder" in mitglieder:
		return "Ohne Adminrechte darf sich nur anmelden, wer in „Remotedesktopbenutzer“ ist."
	return "Gegenprobe vom Stehpult."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_reg and (befund_fw or fw_regel) and befund_gruppe
		"admin":
			return admin_falle
		"inst":
			return _behoben()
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
	var bronze: bool = rdp_an and (fw_regel or fw_aus) and _darf()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Remotedesktop als schroeder möglich"],
		[_behoben(), "Ohne Adminrechte und mit Firewall: Regelgruppe und Remotedesktopbenutzer"],
		[test_ok, "Funktionstest: Gegenprobe vom Stehpult"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Einrichtung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: alle drei Ursachen belegt"],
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
	var s := "Fragen: was meldet mstsc, welches Konto (schroeder, kein Admin), neu aufgesetzt (ja). Nicht zum Admin machen. Gegenprobe vom Stehpult: keine Verbindung. "
	s += "Am Diagnose-PC: reg query … /v fDenyTSConnections (0x1), reg add … /d 0 /f; netsh advfirewall firewall set rule group=\"Remotedesktop\" new enable=yes; "
	s += "net localgroup Remotedesktopbenutzer schroeder /add. Gegenprobe: verbunden. Ticket, Meister informieren."
	return s
