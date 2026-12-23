class_name Fall436
extends FallAdmin
## Auftrag 4.36: „Anmeldung geht nicht – Vertrauensstellung fehlgeschlagen“ – Der Empfangs-PC der Kanzlei Berg
## (Werkbank 2, per VPN im Kundennetz) wurde aus einem zwei Monate alten Image zurückgespielt. Das Kennwort des
## Computerkontos (wechselt alle 30 Tage) passt nicht mehr zu dem im AD: Domänenbenutzer bekommen „Die
## Vertrauensstellung zwischen dieser Arbeitsstation und der primären Domäne konnte nicht hergestellt werden.“
## Angemeldet ist man nur mit dem lokalen Admin. Methode: nltest /sc_verify:kanzlei-berg.local (Status 5
## ERROR_ACCESS_DENIED), Test-ComputerSecureChannel (False), reparieren mit Domänen-Anmeldedaten
## (Test-ComputerSecureChannel -Repair -Credential … oder netdom resetpwd), erneut prüfen, Domänenbenutzer anmelden
## (Abmelden). Fangfrage: Computerkonto löschen. Quelle: Microsoft Learn, „Broken trust relationship between a
## domain-joined device and its domain“. Fehlerbild: adm-vertrauensstellung. Keine Koordinaten.

const DOMAENE := "kanzlei-berg.local"
const BENUTZER := "s.lorenz"
const PC_NAME := "EMPFANG-PC"

const FRAGEN_436 := [
	{"id": "was", "frage": "Was passiert genau bei der Anmeldung?",
		"antwort": "Es kommt: „Die Vertrauensstellung zwischen dieser Arbeitsstation und der primären Domäne konnte nicht hergestellt werden.“ Mit meinem Kennwort komme ich nicht rein.",
		"notiz": "Fehlermeldung Vertrauensstellung: sicherer Kanal zwischen PC und Domäne gestört, nicht das Benutzerkennwort."},
	{"id": "backup", "frage": "Wurde am PC kürzlich etwas zurückgesetzt oder zurückgespielt?",
		"antwort": "Ja! Mein Neffe hat am Wochenende ein Backup zurückgespielt, weil der PC so langsam war. Das war von Oktober.",
		"notiz": "Image von vor zwei Monaten zurückgespielt: altes Computerkontokennwort (wechselt alle 30 Tage)."},
	{"id": "andere", "frage": "Können sich die anderen an ihren PCs anmelden?",
		"antwort": "Ja, nur hier am Empfang geht es nicht.",
		"notiz": "Nur ein PC betroffen: Konto und DC in Ordnung."},
	# Fangfrage
	{"id": "loeschen", "falle": true, "frage": "Soll ich das Computerkonto im AD löschen und den PC neu aufnehmen?",
		"antwort": "Geht das nicht einfacher? Der PC hat ja eigene Gruppen und Drucker, das hat damals lange gedauert.",
		"notiz": "Falle: Löschen verliert Gruppen und Richtlinien des Kontos. Erst den sicheren Kanal reparieren."},
]

const ZEILEN_436 := [
	{"id": "fa", "text": "Anfrage: Empfangs-PC Kanzlei Berg, Domänenanmeldung scheitert (Vertrauensstellung)"},
	{"id": "befund", "text": "Befund: nltest /sc_verify Status 5 ERROR_ACCESS_DENIED, Test-ComputerSecureChannel False"},
	{"id": "ursache", "text": "Ursache: altes Image zurückgespielt, Computerkontokennwort veraltet"},
	{"id": "kennwort", "text": "Kennwort von Frau Lorenz zurückgesetzt"},
	{"id": "loeschen", "text": "Computerkonto gelöscht und PC neu in die Domäne aufgenommen"},
	{"id": "fix", "text": "Sicheren Kanal mit Domänen-Anmeldedaten repariert (Computerkennwort neu gesetzt)"},
	{"id": "test", "text": "Test: sicherer Kanal OK, Frau Lorenz an der Domäne angemeldet"},
	{"id": "kunde", "text": "Kundin informiert: keine alten Images ohne IT zurückspielen"},
]

var kanal_ok := false
var vorher_geprueft := false     ## Diagnose vor der Reparatur (nltest oder Test-ComputerSecureChannel)
var nachher_geprueft := false    ## Prüfung nach der Reparatur
var angemeldet := false          ## Domänenbenutzer nach der Reparatur angemeldet
var anmeldung_fehler := false    ## Anmeldeversuch mit kaputtem Kanal
var ohne_anmeldedaten := false   ## -Repair ohne -Credential versucht


func _init() -> void:
	last_line = "Hallo! Am Empfangs-PC kann ich mich seit Montag nicht mehr anmelden. Es kommt so eine Meldung mit „Vertrauensstellung“."


func auftrag_id() -> String:
	return "4.36"


func titel() -> String:
	return "Auftrag 4.36: „Anmeldung geht nicht – Vertrauensstellung fehlgeschlagen“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_436


func ticket_zeilen() -> Array:
	return ZEILEN_436


func ticket_nr() -> String:
	return "#20261223-436"


func kunde() -> Dictionary:
	return {"name": "Frau Lorenz", "kuerzel": "SL", "rolle": "Kanzlei Berg · Empfang",
		"info": "Frau Lorenz sitzt am Empfang der Kanzlei.", "farbe": Color(0.55, 0.35, 0.4)}


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	super(pc, c13)
	ad_geoeffnet_flag = true
	pc.os_benutzer = "admin"


func _kanal_text() -> String:
	if kanal_ok:
		return "Flags: b0 HAS_IP  HAS_TIMESERV\nVertrauenswürdiger DC-Name \\\\SRV-DC01.%s\nVerbindungsstatus des vertrauenswürdigen DCs Status = 0 0x0 NERR_Success\nStatus der Vertrauensüberprüfung Status = 0 0x0 NERR_Success\nDer Befehl wurde erfolgreich ausgeführt." % DOMAENE
	return "Flags: 0\nVertrauenswürdiger DC-Name\nVerbindungsstatus des vertrauenswürdigen DCs Status = 5 0x5 ERROR_ACCESS_DENIED\nStatus der Vertrauensüberprüfung Status = 5 0x5 ERROR_ACCESS_DENIED\nDer Befehl wurde erfolgreich ausgeführt."


func _geprueft() -> void:
	if kanal_ok:
		if not nachher_geprueft:
			nachher_geprueft = true
			log_event("Sicherer Kanal geprüft: OK")
	elif not vorher_geprueft:
		vorher_geprueft = true
		log_event("Sicherer Kanal geprüft: gestört (Zugriff verweigert)")


func _reparieren(wie: String) -> void:
	Game.add_time(20)
	if not kanal_ok:
		kanal_ok = true
		log_event("Sicherer Kanal repariert (%s), Computerkennwort mit SRV-DC01 neu gesetzt" % wie)


func cmd_eigen(prog: String, args: Array) -> Variant:
	var a := " ".join(args).to_lower()
	match prog:
		"nltest":
			if a.begins_with("/sc_verify"):
				Game.add_time(5)
				_geprueft()
				return _kanal_text()
			if a.begins_with("/sc_reset"):
				Game.add_time(5)
				if kanal_ok:
					return "Flags: 30 HAS_IP  HAS_TIMESERV\nVertrauenswürdiger DC-Name \\\\SRV-DC01.%s\nVerbindungsstatus des vertrauenswürdigen DCs Status = 0 0x0 NERR_Success\nDer Befehl wurde erfolgreich ausgeführt." % DOMAENE
				return "I_NetLogonControl fehlgeschlagen: Status = 5 0x5 ERROR_ACCESS_DENIED\n(Der Kanal wird nur neu aufgebaut. Das veraltete Computerkennwort bleibt falsch.)"
			return "nltest /sc_verify:%s   sicheren Kanal zur Domäne prüfen\nnltest /sc_reset:%s    Kanal neu aufbauen" % [DOMAENE, DOMAENE]
		"powershell":
			if "test-computersecurechannel" in a:
				Game.add_time(5)
				if "-repair" in a:
					if not "-credential" in a:
						ohne_anmeldedaten = true
						return "Test-ComputerSecureChannel : Der sichere Kanal zwischen dem lokalen Computer und der Domäne %s konnte nicht repariert werden.\n(Angemeldet ist ein lokales Konto: Die Domäne nimmt das neue Computerkennwort nur mit Domänen-Anmeldedaten an, z. B. -Credential kanzlei-berg\\admin.)\nFalse" % DOMAENE
					_reparieren("Test-ComputerSecureChannel -Repair")
					return "Anmeldeinformationen für kanzlei-berg\\admin werden verwendet.\nTrue"
				_geprueft()
				return "True" if kanal_ok else "False"
			return "Fenster PowerShell\nBeispiele: powershell Test-ComputerSecureChannel   ·   powershell Test-ComputerSecureChannel -Repair -Credential kanzlei-berg\\admin"
		"netdom":
			if a.begins_with("resetpwd"):
				if not "/userd:" in a:
					return "Syntax: netdom resetpwd /server:SRV-DC01 /userd:kanzlei-berg\\admin /passwordd:*"
				_reparieren("netdom resetpwd")
				return "Das Kennwort des Computerkontos wurde erfolgreich zurückgesetzt.\n\nDer Befehl wurde erfolgreich ausgeführt."
			return null
	return null


func os_abgemeldet() -> void:
	Game.add_time(60)
	var os: FensterOS = Game.hud.bildschirm.os if Game.hud and Game.hud.bildschirm else null
	if kanal_ok:
		Game.pc.os_benutzer = "kanzlei-berg\\" + BENUTZER
		if not angemeldet:
			angemeldet = true
			log_event("Funktionstest: s.lorenz an der Domäne angemeldet, Laufwerk K: verbunden")
		if os:
			os.call_deferred("meldung", "Anmeldung", "KANZLEI-BERG\\s.lorenz ist angemeldet.\nLaufwerk K: (\\\\SRV-DC01\\Kanzlei) verbunden, Drucker zugeordnet.", "info")
	else:
		anmeldung_fehler = true
		log_event("Anmeldung s.lorenz: Vertrauensstellung fehlgeschlagen")
		if os:
			os.call_deferred("meldung", "Anmeldung", "Die Vertrauensstellung zwischen dieser Arbeitsstation und der primären Domäne konnte nicht hergestellt werden.\n\n(Wieder mit dem lokalen Konto „admin“ angemeldet.)", "fehler")


func informieren_text() -> String:
	return "Hinweis: keine alten Images ohne IT zurückspielen"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Der PC hat ein eigenes Kennwort bei der Domäne? Das wusste ich nicht. Ich sage meinem Neffen Bescheid. Danke!"
	log_event("Kundin informiert (Computerkennwort, keine alten Images)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return vorher_geprueft or kanal_ok


func admin_ziel() -> String:
	if not kanal_ok and not vorher_geprueft:
		return "Am PC (cmd): nltest /sc_verify:%s – prüft den sicheren Kanal zur Domäne." % DOMAENE
	if not kanal_ok:
		return "Reparieren mit Domänen-Anmeldedaten: powershell Test-ComputerSecureChannel -Repair -Credential kanzlei-berg\\admin"
	if not angemeldet:
		return "Prüfen: nltest /sc_verify erneut, dann abmelden (Startmenü > Energie > Abmelden) – Frau Lorenz meldet sich an."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not kanal_ok:
		return "Jeder Domänen-PC hat ein Computerkennwort, das er alle 30 Tage selbst wechselt. Ein altes Image bringt das alte Kennwort mit. Repariert wird es mit Domänen-Anmeldedaten, ohne Neuaufnahme."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return vorher_geprueft
		"ursache":
			return asked.has("backup")
		"fix":
			return kanal_ok
		"test":
			return angemeldet
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("fix", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = kanal_ok
	var silver: bool = bronze and angemeldet and doc_core and doc.get("test", false) and false_claims.is_empty()
	var gold: bool = silver and vorher_geprueft and nachher_geprueft and doc.get("befund", false) and asked.has("backup") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[kanal_ok, "Sicherer Kanal repariert (ohne Neuaufnahme)"],
		[angemeldet, "Funktionstest: Domänenbenutzer angemeldet"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[vorher_geprueft and nachher_geprueft and doc.get("befund", false), "Sonderleistung: Kanal vor und nach der Reparatur geprüft, Befund dokumentiert"],
		[asked.has("backup"), "Ursache erfragt (altes Image)"],
		[informed, "Kundin informiert"],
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
	var s := "Fragen: genaue Meldung, ob etwas zurückgespielt wurde (Image von Oktober), ob andere PCs betroffen sind. "
	s += "Am PC (lokaler Admin) in cmd: nltest /sc_verify:kanzlei-berg.local (Status 5 ERROR_ACCESS_DENIED) bzw. powershell Test-ComputerSecureChannel (False). "
	s += "Reparieren mit Domänen-Anmeldedaten: powershell Test-ComputerSecureChannel -Repair -Credential kanzlei-berg\\admin (oder netdom resetpwd). "
	s += "nltest /sc_verify erneut (NERR_Success), abmelden: Frau Lorenz meldet sich an, K: verbunden. "
	s += "Kein Löschen des Computerkontos, kein Kennwort-Reset der Benutzerin. Hinweis: alte Images bringen das alte Computerkennwort mit."
	return s
