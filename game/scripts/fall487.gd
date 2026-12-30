class_name Fall487
extends FallAdmin
## Auftrag 4.87: „Neue Mandatsgruppe: Ordnerrechte greifen bei niemandem“ – Herr Kaiser hat für das Mandat Ostwald
## die Gruppe GG_Mandat_Ostwald angelegt, t.kaiser und s.lorenz aufgenommen und der Gruppe am Ordner
## \\srv-dc01\mandate\ostwald „Ändern“ gegeben. Beim Anlegen blieb der Gruppentyp aber auf „Verteilergruppe“: deren SID
## kommt nie ins Anmeldetoken, also greift der Eintrag bei niemandem. Methode über cmd: `icacls` (Gruppe mit (M)),
## `powershell Get-ADGroup GG_Mandat_Ostwald` (GroupCategory : Distribution), `Get-ADGroupMember`, `Set-ADGroup
## GG_Mandat_Ostwald -GroupCategory Security`; neue Anmeldung der beiden im Gespräch (Token), dann Zugriffstest.
## Notlösung: Benutzer direkt am Ordner berechtigen (Bronze). Falle: Domänen-Benutzer oder Jeder berechtigen (−10).
## Fangfrage: neue Freigabe anlegen. Fehlerbild: adm-verteilergruppe-acl. Keine Koordinaten.

const FRAGEN_487 := [
	{"id": "was", "frage": "Was passiert beim Öffnen des Ordners?",
		"antwort": "„Sie haben keine Berechtigung für den Zugriff auf \\\\srv-dc01\\mandate\\ostwald.“ Bei Herrn Kaiser und bei Frau Lorenz.",
		"notiz": "Zugriff verweigert für beide Mitglieder."},
	{"id": "seit", "frage": "Wie wurde die Gruppe angelegt?",
		"antwort": "Herr Kaiser hat sie gestern selbst angelegt, mit „Neue Gruppe“, und gleich beide reingesetzt.",
		"notiz": "Gruppe gestern von Herrn Kaiser angelegt."},
	{"id": "andere", "frage": "Gehen andere Mandatsordner?",
		"antwort": "Ja, Mandat Berger und Mandat Hahn gehen ganz normal, da ist es genauso eingerichtet.",
		"notiz": "Ältere Mandatsgruppen funktionieren."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich lege für Ostwald einfach eine neue Freigabe an.",
		"antwort": "Dann haben wir zwei Orte für dasselbe Mandat? Herr Kaiser will alles unter „mandate“.",
		"notiz": "Falle: Freigabe ist nicht das Problem."},
]

const ZEILEN_487 := [
	{"id": "fa", "text": "Auftrag: Mitglieder von GG_Mandat_Ostwald kommen nicht in den Mandatsordner"},
	{"id": "befund", "text": "Befund: Recht am Ordner stimmt, Gruppe ist Verteilergruppe (nicht im Anmeldetoken)"},
	{"id": "neu", "text": "Neue Freigabe für das Mandat angelegt"},
	{"id": "inst", "text": "Set-ADGroup GG_Mandat_Ostwald -GroupCategory Security, Benutzer neu angemeldet"},
	{"id": "test1", "text": "Test: Herr Kaiser und Frau Lorenz öffnen und speichern im Ordner"},
	{"id": "kunde", "text": "Herr Brückner informiert: beim Anlegen Gruppentyp Sicherheit wählen"},
]

const GRUPPE := "gg_mandat_ostwald"

var kategorie := "Distribution"
var neu_angemeldet := false
var direkt := false
var zu_weit := false
var befund_acl := false
var befund_cat := false
var befund_member := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Herr Kaiser hat eine Gruppe für das Mandat Ostwald angelegt, aber keiner kommt in den Ordner."


func auftrag_id() -> String:
	return "4.87"


func titel() -> String:
	return "Auftrag 4.87: „Neue Mandatsgruppe: Ordnerrechte greifen bei niemandem“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_487


func ticket_zeilen() -> Array:
	return ZEILEN_487


func ticket_nr() -> String:
	return "#20261229-487"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


## Kommen die Mitglieder in den Ordner?
func zugriff() -> bool:
	return (kategorie == "Security" and neu_angemeldet) or direkt or zu_weit


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	if p == "icacls" and "mandate\\ostwald" in al:
		Game.add_time(6, "netz")
		if "/grant" in al:
			if "jeder" in al or "everyone" in al or "domänen-benutzer" in al or "domain users" in al:
				if not zu_weit:
					zu_weit = true
					test_ok = false
					malus.append([-10, "Ordner für alle Mitarbeitenden geöffnet – Mandatsakten Ostwald sind jetzt für jeden lesbar."])
					log_event("icacls: alle berechtigt (Falle)")
			elif "t.kaiser" in al or "s.lorenz" in al:
				if not direkt:
					direkt = true
					test_ok = false
					log_event("icacls: Benutzer direkt (Notlösung)")
			else:
				return null
			return "Bearbeitete Datei: \\\\srv-dc01\\mandate\\ostwald\n1 Dateien erfolgreich verarbeitet, bei 0 Dateien ist ein Verarbeitungsfehler aufgetreten."
		befund_acl = true
		log_event("icacls: GG_Mandat_Ostwald (M)")
		var t := "\\\\srv-dc01\\mandate\\ostwald KANZLEI-BERG\\GG_Mandat_Ostwald:(OI)(CI)(M)\n"
		t += "                            KANZLEI-BERG\\Domänen-Admins:(OI)(CI)(F)\n                            NT-AUTORITÄT\\SYSTEM:(OI)(CI)(F)\n"
		if direkt:
			t += "                            KANZLEI-BERG\\t.kaiser:(OI)(CI)(M)\n"
		if zu_weit:
			t += "                            Jeder:(OI)(CI)(M)\n"
		return t + "\n1 Dateien erfolgreich verarbeitet, bei 0 Dateien ist ein Verarbeitungsfehler aufgetreten."
	if p != "powershell" or args.is_empty() or not GRUPPE in al:
		return null
	var cmdlet := str(args[0]).to_lower()
	Game.add_time(6, "netz")
	match cmdlet:
		"get-adgroup":
			befund_cat = true
			log_event("Get-ADGroup: GroupCategory %s" % kategorie)
			return "\nDistinguishedName : CN=GG_Mandat_Ostwald,OU=Gruppen,DC=kanzlei-berg,DC=local\nGroupCategory     : %s\nGroupScope        : Global\nName              : GG_Mandat_Ostwald\nSamAccountName    : GG_Mandat_Ostwald" % kategorie
		"get-adgroupmember":
			befund_member = true
			log_event("Get-ADGroupMember: t.kaiser, s.lorenz")
			return "\nname            SamAccountName objectClass\n----            -------------- -----------\nThomas Kaiser   t.kaiser       user\nSabine Lorenz   s.lorenz       user"
		"set-adgroup":
			if "-groupcategory" in al and "security" in al:
				if kategorie != "Security":
					kategorie = "Security"
					neu_angemeldet = false
					test_ok = false
					log_event("Set-ADGroup -GroupCategory Security")
				return ""
			return null
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Herr Kaiser öffnet den Ordner und speichert eine Notiz", zugriff_test])
	opts.append(["Herr Kaiser und Frau Lorenz melden sich ab und wieder an", _neu_anmelden])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func zugriff_test() -> void:
	Game.add_time(60, "sicht")
	if zugriff():
		last_line = "Herr Kaiser: „Ordner auf, Notiz gespeichert.“ Frau Lorenz kommt auch rein."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Test: Mitglieder kommen in den Ordner")
	elif kategorie == "Security":
		last_line = "Immer noch „keine Berechtigung“. Herr Kaiser ist seit heute früh angemeldet."
	else:
		last_line = "„Sie haben keine Berechtigung für den Zugriff auf \\\\srv-dc01\\mandate\\ostwald.“"
	talk_customer()


func _neu_anmelden() -> void:
	Game.add_time(90, "sicht")
	neu_angemeldet = true
	log_event("Mitglieder neu angemeldet")
	last_line = "Beide haben sich ab- und wieder angemeldet."
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Gruppentyp Sicherheit)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Verteilergruppe und Sicherheitsgruppe – das Feld hat Herr Kaiser wohl übersehen. Ich gebe es weiter."
	log_event("Büroleitung informiert (Gruppentyp)")
	talk_customer()


func _behoben() -> bool:
	return kategorie == "Security" and neu_angemeldet and not zu_weit and not direkt


func _ursache_bekannt() -> bool:
	return befund_acl and befund_cat


func admin_ziel() -> String:
	if not befund_acl:
		return "cmd: icacls \\\\srv-dc01\\mandate\\ostwald"
	if not befund_cat:
		return "powershell Get-ADGroup GG_Mandat_Ostwald"
	if kategorie != "Security":
		return "powershell Set-ADGroup GG_Mandat_Ostwald -GroupCategory Security"
	if not neu_angemeldet:
		return "Gespräch: Mitglieder neu anmelden lassen"
	if not test_ok:
		return "Gespräch: Herr Kaiser öffnet den Ordner"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_cat:
		return "Das Recht am Ordner stimmt. Taucht die Gruppe überhaupt im Anmeldetoken auf? Welchen Gruppentyp hat sie?"
	return "Verteilergruppen haben keine Wirkung auf Rechte: Set-ADGroup -GroupCategory Security, dann neu anmelden lassen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return false
		"inst":
			return kategorie == "Security" and neu_angemeldet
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
	var bronze: bool = zugriff()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var sonder: bool = _ursache_bekannt() and befund_member and doc.get("befund", false)
	var gold: bool = silver and sonder and asked.has("seit") and asked.has("andere") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Mitglieder kommen in den Ordner"],
		[_behoben(), "Gruppe als Sicherheitsgruppe, Rechte nur über die Gruppe"],
		[test_ok, "Funktionstest: Öffnen und Speichern nach neuer Anmeldung"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[sonder, "Sonderleistung: Ordnerrecht, Gruppentyp und Mitglieder belegt"],
		[asked.has("seit") and asked.has("andere"), "Anlage der Gruppe und Vergleich erfragt"],
		[informed, "Büroleitung informiert"],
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
	var s := "Fragen: was (keine Berechtigung), seit (Gruppe gestern angelegt), andere (ältere Mandate gehen). Keine neue Freigabe. "
	s += "cmd: icacls \\\\srv-dc01\\mandate\\ostwald (Gruppe mit Ändern), powershell Get-ADGroup GG_Mandat_Ostwald (Distribution), "
	s += "Get-ADGroupMember, Set-ADGroup GG_Mandat_Ostwald -GroupCategory Security. Beide neu anmelden, Zugriff testen, Ticket, Herrn Brückner informieren."
	return s
