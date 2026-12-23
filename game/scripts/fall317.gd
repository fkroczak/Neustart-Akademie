class_name Fall317
extends FallAdmin
## Auftrag 3.17: „Azubi soll keine Admin-Rechte mehr haben“ – interner Auftrag: Nach der TurboPutz-Geschichte (3.14)
## will Meister Schröder am Werkstatt-PC auf Werkbank 2 aufräumen. In der lokalen Gruppe Administratoren stehen
## neben dem deaktivierten Administrator und dem Werkstatt-Admin admin.ws auch Azubi jonas und das gemeinsame
## Konto werkstatt. Methode: `net localgroup Administratoren` lesen, jonas und werkstatt entfernen, beide müssen in
## „Benutzer“ bleiben, mit `net user jonas` prüfen. Fallen: admin.ws entfernen (dann kein aktiver Admin mehr),
## Jonas' Konto deaktivieren oder löschen (Fangfrage), Administrator aktivieren. Fehlerbild: os-lokale-admins.
## Koordinaten: Werkstatt-PC auf Werkbank 2.

const ADMINS := "Administratoren"
const BENUTZER := "Benutzer"
const KONTEN := {
	"Administrator": {"name": "", "aktiv": false, "kommentar": "Vordefiniertes Konto für die Verwaltung des Computers bzw. der Domäne"},
	"admin.ws": {"name": "Werkstatt-Admin", "aktiv": true, "kommentar": "Nur für Installationen, Kennwort im Kennwort-Safe"},
	"jonas": {"name": "Jonas Weber", "aktiv": true, "kommentar": "Azubi"},
	"werkstatt": {"name": "Werkstatt", "aktiv": true, "kommentar": "Gemeinsames Konto an Werkbank 2"},
	"Gast": {"name": "", "aktiv": false, "kommentar": "Vordefiniertes Konto für Gastzugriff"},
}

const FRAGEN_317 := [
	{"id": "was", "frage": "Was genau soll geändert werden?",
		"antwort": "Jonas hat Admin-Rechte bekommen, damit er „mal eben“ was installieren konnte. Das will ich nicht mehr. Admin ist nur noch admin.ws.",
		"notiz": "Nur admin.ws soll lokaler Admin sein. jonas raus aus Administratoren."},
	{"id": "werkstatt", "frage": "Und das gemeinsame Konto werkstatt?",
		"antwort": "Gute Frage – das braucht auch keine Admin-Rechte. Wer was installieren muss, nimmt admin.ws.",
		"notiz": "Auch werkstatt aus Administratoren entfernen, Installationen nur mit admin.ws."},
	{"id": "arbeiten", "frage": "Muss Jonas am PC weiter normal arbeiten können?",
		"antwort": "Natürlich, er soll nur nichts mehr installieren können.",
		"notiz": "jonas bleibt aktiv und in der Gruppe Benutzer."},
	# Fangfrage
	{"id": "loeschen", "falle": true, "frage": "Am einfachsten lösche ich Jonas' Konto und lege es neu an.",
		"antwort": "Und seine Dateien und Einstellungen? Lieber nicht.",
		"notiz": "Falle: Konto löschen verliert Profil und Rechte-Zuordnung (neue SID). Nur die Gruppenmitgliedschaft ändern."},
]

const ZEILEN_317 := [
	{"id": "fa", "text": "Auftrag: lokale Admin-Rechte am Werkstatt-PC aufräumen"},
	{"id": "befund", "text": "Befund: Administratoren = Administrator (deaktiviert), admin.ws, jonas, werkstatt"},
	{"id": "neu", "text": "Konto jonas gelöscht und neu angelegt"},
	{"id": "inst", "text": "jonas und werkstatt aus Administratoren entfernt, bleiben in Benutzer; admin.ws bleibt Admin"},
	{"id": "test1", "text": "Test: net user jonas – nur noch *Benutzer"},
	{"id": "kunde", "text": "Meister informiert: Installationen nur noch mit admin.ws"},
]

var gruppen := {}
var befund := false
var test_ok := false
var admin_weg := false
var deaktiviert := false
var aktiv := {}


func _init() -> void:
	last_line = "Moin! Am PC auf Werkbank 2 haben zu viele Leute Admin-Rechte. Räum das bitte auf – nur noch admin.ws soll Admin sein."


func auftrag_id() -> String:
	return "3.17"


func titel() -> String:
	return "Auftrag 3.17: „Azubi soll keine Admin-Rechte mehr haben“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_317


func ticket_zeilen() -> Array:
	return ZEILEN_317


func ticket_nr() -> String:
	return "#20261223-317"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Am Werkstatt-PC auf Werkbank 2 sind zu viele Konten lokale Admins.", "farbe": Color(0.25, 0.35, 0.3)}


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


	gruppen = {
		ADMINS: ["Administrator", "admin.ws", "jonas", "werkstatt"],
		BENUTZER: ["admin.ws", "jonas", "werkstatt"],
		"Gäste": ["Gast"],
		"Remotedesktopbenutzer": [],
	}
	for k in KONTEN:
		aktiv[k] = KONTEN[k]["aktiv"]


func _gruppe(n: String) -> String:
	var l := n.to_lower()
	if l in ["administratoren", "administrators"]:
		return ADMINS
	if l in ["benutzer", "users"]:
		return BENUTZER
	for g in gruppen:
		if g.to_lower() == l:
			return g
	return ""


func _konto(n: String) -> String:
	var l := n.to_lower()
	for k in KONTEN:
		if k.to_lower() == l:
			return k
	return ""


func _ok() -> String:
	return "Der Befehl wurde erfolgreich ausgeführt."


## net localgroup und net user (Auszug) wie unter Windows.
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "net" or args.is_empty():
		return null
	var sub := str(args[0]).to_lower()
	var rest: Array = args.slice(1)
	Game.add_time(4, "netz")
	if sub == "localgroup":
		return _localgroup(rest)
	if sub == "user":
		return _user(rest)
	return null


func _localgroup(rest: Array) -> String:
	if rest.is_empty():
		var s := "\nAliase für \\\\WERKSTATT-PC2\n\n-------------------------------------------------------------------------------\n"
		for g in gruppen:
			s += "*%s\n" % g
		return s + _ok()
	var g := _gruppe(str(rest[0]))
	if g == "":
		return "Systemfehler 1376 aufgetreten.\n\nDie angegebene lokale Gruppe ist nicht vorhanden."
	if rest.size() == 1:
		if g == ADMINS and not befund:
			befund = true
			log_event("net localgroup Administratoren: Administrator, admin.ws, jonas, werkstatt")
		var s := "Aliasname     %s\nBeschreibung  %s\n\nMitglieder\n\n-------------------------------------------------------------------------------\n" % [g,
			"Administratoren haben uneingeschränkten Vollzugriff auf den Computer bzw. die Domäne." if g == ADMINS else ""]
		for m in gruppen[g]:
			s += "%s\n" % m
		return s + _ok()
	var k := _konto(str(rest[1]))
	var opt := str(rest[rest.size() - 1]).to_lower()
	if k == "":
		return "Systemfehler 1332 aufgetreten.\n\nZwischen Kontennamen und Sicherheitskennungen wurde keine Zuordnung durchgeführt."
	if opt == "/delete" or opt == "/del":
		if not k in gruppen[g]:
			return "Systemfehler 1377 aufgetreten.\n\nDas angegebene Konto ist kein Mitglied der Gruppe."
		gruppen[g].erase(k)
		Game.add_time(10)
		log_event("net localgroup %s %s /delete" % [g, k])
		test_ok = false
		if g == ADMINS and k == "admin.ws" and not admin_weg:
			admin_weg = true
			malus.append([-15, "admin.ws aus Administratoren entfernt: Kein aktives Admin-Konto mehr am PC."])
		return _ok()
	if opt == "/add":
		if k in gruppen[g]:
			return "Systemfehler 1378 aufgetreten.\n\nDas angegebene Konto ist bereits ein Mitglied der Gruppe."
		gruppen[g].append(k)
		Game.add_time(10)
		log_event("net localgroup %s %s /add" % [g, k])
		test_ok = false
		return _ok()
	return "Die Syntax dieses Befehls lautet:\n\nNET LOCALGROUP\n[Gruppenname [/COMMENT:\"Text\"]] [/DOMAIN]\n              Gruppenname {/ADD [/COMMENT:\"Text\"] | /DELETE}  [/DOMAIN]\n              Gruppenname Name [...] {/ADD | /DELETE} [/DOMAIN]"


func _user(rest: Array) -> String:
	if rest.is_empty():
		var s := "\nBenutzerkonten für \\\\WERKSTATT-PC2\n\n-------------------------------------------------------------------------------\n"
		for k in KONTEN:
			s += "%-25s" % k
		return s + "\n" + _ok()
	var k := _konto(str(rest[0]))
	if k == "":
		return "Der Benutzername konnte nicht gefunden werden.\n\nWeitere Hilfe erhalten Sie durch Eingabe von NET HELPMSG 2221."
	if rest.size() > 1:
		var o := str(rest[1]).to_lower()
		if o.begins_with("/active:"):
			aktiv[k] = o.ends_with("yes") or o.ends_with("ja")
			log_event("net user %s %s" % [k, o])
			if k in ["jonas", "werkstatt"] and not aktiv[k] and not deaktiviert:
				deaktiviert = true
				malus.append([-10, "Konto %s deaktiviert: Es soll weiter arbeiten können, nur ohne Admin-Rechte." % k])
			if k == "Administrator" and aktiv[k]:
				malus.append([-10, "Vordefinierten Administrator aktiviert: unnötiges, bekanntes Angriffsziel."])
			return _ok()
		if o == "/delete":
			malus.append([-15, "Konto %s gelöscht." % k])
			return _ok()
		return "Die Syntax dieses Befehls lautet:\n\nNET USER\n[Benutzername [Kennwort | *] [Optionen]] [/DOMAIN]"
	var lokale: Array = []
	for g in gruppen:
		if k in gruppen[g]:
			lokale.append("*" + g)
	var s := "Benutzername                       %s\nVollständiger Name                 %s\nBeschreibung                       %s\n" % [k, KONTEN[k]["name"], KONTEN[k]["kommentar"]]
	s += "Konto aktiv                        %s\nKonto abgelaufen                   Nie\n\n" % ("Ja" if aktiv[k] else "Nein")
	s += "Lokale Gruppenmitgliedschaften     %s\nGlobale Gruppenmitgliedschaften    *Kein\n" % "  ".join(lokale)
	if k == "jonas" and _behoben() and not test_ok:
		test_ok = true
		log_event("Test: net user jonas – nur noch *Benutzer")
	return s + _ok()


func _behoben() -> bool:
	var a: Array = gruppen.get(ADMINS, [])
	return not "jonas" in a and not "werkstatt" in a and "admin.ws" in a \
		and "jonas" in gruppen[BENUTZER] and "werkstatt" in gruppen[BENUTZER] and aktiv["jonas"] and aktiv["werkstatt"]


func _ursache_bekannt() -> bool:
	return befund


func informieren_text() -> String:
	return "Meister informieren (Installationen nur mit admin.ws)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Gut so. Ich sag Jonas, dass er für Installationen künftig Bescheid gibt."
	log_event("Meister informiert (nur admin.ws ist lokaler Admin)")
	talk_customer()


func admin_ziel() -> String:
	if not befund:
		return "cmd: net localgroup Administratoren – wer ist lokaler Admin?"
	if not _behoben():
		return "jonas und werkstatt entfernen: net localgroup Administratoren NAME /delete (admin.ws bleibt)."
	if not test_ok:
		return "Prüfen: net user jonas."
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
	if not befund:
		return "net localgroup Administratoren zeigt alle lokalen Admins."
	if not _behoben():
		return "Nur die Gruppenmitgliedschaft ändern – Konten bleiben aktiv und in „Benutzer“."
	return "net user jonas zeigt die lokalen Gruppenmitgliedschaften."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"neu":
			return false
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
	var bronze: bool = not "jonas" in gruppen[ADMINS] and "admin.ws" in gruppen[ADMINS] and aktiv["jonas"]
	var silver: bool = bronze and _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "jonas ist kein lokaler Admin mehr, admin.ws bleibt"],
		[_behoben(), "Auch werkstatt entfernt, beide Konten aktiv und in „Benutzer“"],
		[test_ok, "Funktionstest: net user jonas zeigt nur noch *Benutzer"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Änderung und Test dokumentiert, keine falschen Angaben"],
		[befund and doc.get("befund", false), "Sonderleistung: Ausgangslage mit net localgroup belegt"],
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
	var s := "Fragen: was soll sich ändern (nur admin.ws ist Admin), was ist mit werkstatt (auch raus), muss Jonas weiter arbeiten (ja). Konto nicht löschen. "
	s += "cmd: net localgroup Administratoren – Administrator (deaktiviert), admin.ws, jonas, werkstatt. "
	s += "net localgroup Administratoren jonas /delete, dasselbe für werkstatt; beide bleiben in Benutzer. net user jonas: nur *Benutzer. Ticket, Meister informieren."
	return s
