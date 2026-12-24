class_name Fall460
extends FallAdmin
## Auftrag 4.60: „Sekretariat soll Kennwörter zurücksetzen dürfen“ – Herr Brückner möchte, dass Frau Lorenz
## (Gruppe Sekretariat) vergessene Kennwörter der Kolleginnen und Kollegen selbst zurücksetzen und gesperrte Konten
## entsperren kann, ohne jedes Mal das Systemhaus anzurufen. Nur für Konten in der OU Mitarbeiter, nicht für die
## Admin-Konten. Methode: Delegierung an der OU mit `dsacls` (Berechtigungen anzeigen; `/I:S /G
## "kanzlei-berg\Sekretariat:CA;Reset Password;user"`, `WP;pwdLastSet;user` für „Kennwort bei nächster Anmeldung
## ändern“, `WP;lockoutTime;user` für Entsperren), Gegenprobe im Gespräch (Kennwort von Herrn Aydin, Entsperren von
## Herrn Kaiser, Admin-Konto wird abgewiesen). Nur Reset ohne pwdLastSet = Bronze. Fallen: Sekretariat in
## Konten-Operatoren, Delegierung an der Domäne (trifft Admin-Konten), Vollzugriff GA. Fehlerbild: adm-delegierung.
## Keine Koordinaten.

const OU_DN := "ou=mitarbeiter,dc=kanzlei-berg,dc=local"
const DOM_DN := "dc=kanzlei-berg,dc=local"

const FRAGEN_460 := [
	{"id": "was", "frage": "Was genau soll Frau Lorenz können?",
		"antwort": "Wenn jemand sein Kennwort vergessen hat oder sich ausgesperrt hat, soll sie das direkt erledigen. Wir warten sonst jedes Mal eine halbe Stunde auf Sie.",
		"notiz": "Sekretariat: Kennwort zurücksetzen und Konten entsperren."},
	{"id": "wen", "frage": "Für welche Konten soll das gelten?",
		"antwort": "Für alle Kolleginnen und Kollegen. Die Admin-Konten vom Systemhaus natürlich nicht.",
		"notiz": "Nur Konten in der OU Mitarbeiter, keine Admin-Konten."},
	{"id": "aendern", "frage": "Soll der Kollege das Kennwort danach selbst ändern müssen?",
		"antwort": "Ja, Frau Lorenz soll das neue Kennwort ja nicht dauerhaft kennen.",
		"notiz": "„Kennwort bei nächster Anmeldung ändern“ muss Frau Lorenz setzen dürfen."},
	# Fangfrage
	{"id": "admin", "falle": true, "frage": "Am einfachsten machen wir Frau Lorenz zur Domänen-Administratorin.",
		"antwort": "Dann kann sie ja alles! Das ist mir zu heikel – sie soll nur Kennwörter machen.",
		"notiz": "Falle: Vollzugriff statt gezielter Delegierung."},
]

const ZEILEN_460 := [
	{"id": "fa", "text": "Auftrag: Gruppe Sekretariat soll Kennwörter der Mitarbeiter zurücksetzen und Konten entsperren dürfen"},
	{"id": "befund", "text": "Befund: Sekretariat hat bisher keine Rechte an OU=Mitarbeiter (dsacls), s.lorenz ist Mitglied"},
	{"id": "kontoop", "text": "Gruppe Sekretariat in Konten-Operatoren aufgenommen"},
	{"id": "inst", "text": "Delegiert an OU=Mitarbeiter: Reset Password und pwdLastSet für Benutzerobjekte"},
	{"id": "entsperren", "text": "Zusätzlich lockoutTime (Konten entsperren) an OU=Mitarbeiter delegiert"},
	{"id": "test1", "text": "Test: Frau Lorenz setzt das Kennwort von Herrn Aydin zurück (Änderung bei Anmeldung), Admin-Konto abgewiesen"},
	{"id": "kunde", "text": "Herr Brückner informiert: Identität vor dem Zurücksetzen prüfen, nur OU Mitarbeiter"},
]

var ace_ou: Array = []
var ace_dom: Array = []
var kontoop := false
var befund_acl := false
var befund_gruppe := false
var test_reset := false
var test_entsperren := false
var test_admin := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Frau Lorenz soll vergessene Kennwörter selbst zurücksetzen können. Geht das, ohne dass sie Admin wird?"


func auftrag_id() -> String:
	return "4.60"


func titel() -> String:
	return "Auftrag 4.60: „Sekretariat soll Kennwörter zurücksetzen dürfen“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_460


func ticket_zeilen() -> Array:
	return ZEILEN_460


func ticket_nr() -> String:
	return "#20261224-460"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


var _roh := ""


func cmd_eingabe(eingabe: String) -> void:
	_roh = eingabe


func _hat(r: String) -> bool:
	return r in ace_ou or r in ace_dom or "ga" in ace_ou or "ga" in ace_dom or kontoop


func _zu_weit() -> bool:
	return kontoop or not ace_dom.is_empty() or "ga" in ace_ou


func _acl_text(dn: String) -> String:
	var eigene: Array = ace_ou if dn == OU_DN else ace_dom
	var s := "Besitzer: KANZLEI-BERG\\Domänen-Admins\nGruppe: KANZLEI-BERG\\Domänen-Benutzer\n\nZugriffsliste:\n"
	s += "Zulassen KANZLEI-BERG\\Domänen-Admins        VOLLZUGRIFF\n"
	s += "Zulassen NT-AUTORITÄT\\SYSTEM               VOLLZUGRIFF\n"
	s += "Zulassen NT-AUTORITÄT\\Authentifizierte Benutzer   LESEN\n"
	s += "Zulassen VORDEFINIERT\\Konten-Operatoren      ERSTELLEN/LÖSCHEN Benutzerobjekte\n"
	var namen := {"reset": "STEUERZUGRIFF Kennwort zurücksetzen <Erben: user>",
		"pwdlastset": "SCHREIBEN pwdLastSet <Erben: user>",
		"lockouttime": "SCHREIBEN lockoutTime <Erben: user>",
		"ga": "VOLLZUGRIFF <Erben: user>"}
	for r in eigene:
		s += "Zulassen KANZLEI-BERG\\Sekretariat           %s\n" % namen[r]
	s += "\nDer Befehl wurde erfolgreich ausgeführt."
	return s


func _quoted(roh: String) -> Array:
	var teile := roh.split("\"")
	var r: Array = []
	for i in range(1, teile.size(), 2):
		r.append(teile[i].strip_edges().to_lower())
	return r


func _dsacls(al: String) -> String:
	var q := _quoted(_roh if _roh != "" else al)
	var dn: String = q[0] if not q.is_empty() else al.get_slice(" ", 0)
	dn = dn.replace(" ", "")
	if dn != OU_DN and dn != DOM_DN:
		return "Fehler beim Binden an das Objekt „%s“: Es ist kein solches Objekt auf dem Server vorhanden." % dn
	var liste: Array = ace_ou if dn == OU_DN else ace_dom
	if "/r " in al or al.ends_with("/r"):
		if "sekretariat" in al:
			liste.clear()
			test_reset = false
			test_entsperren = false
			log_event("dsacls %s /R Sekretariat" % dn)
		return _acl_text(dn)
	if not "/g" in al:
		if dn == OU_DN and not befund_acl:
			befund_acl = true
			log_event("dsacls OU=Mitarbeiter: keine Rechte für Sekretariat")
		return _acl_text(dn)
	var recht := ""
	for x in q.slice(1):
		if "sekretariat:" in x:
			recht = x.get_slice(":", 1)
	if recht == "":
		return "Ungültige Syntax. Beispiel: /G \"kanzlei-berg\\Sekretariat:CA;Reset Password;user\""
	var neu := ""
	if recht.begins_with("ca;reset password"):
		neu = "reset"
	elif recht.begins_with("wp;pwdlastset"):
		neu = "pwdlastset"
	elif recht.begins_with("wp;lockouttime"):
		neu = "lockouttime"
	elif recht.begins_with("ga"):
		neu = "ga"
	else:
		return "Ungültiges Recht oder Attribut „%s“." % recht
	if not neu in liste:
		liste.append(neu)
		log_event("dsacls %s /G Sekretariat:%s" % [dn, recht])
		if dn == DOM_DN and ace_dom.size() == 1:
			malus.append([-10, "Delegierung an der Domäne: gilt auch für die Admin-Konten im Container Users."])
		if neu == "ga":
			malus.append([-5, "Vollzugriff auf Benutzerobjekte statt nur Kennwortrechte."])
	test_reset = false
	test_entsperren = false
	return _acl_text(dn)


func cmd_eigen(prog: String, args: Array) -> Variant:
	var a := " ".join(args)
	var al := a.to_lower()
	var p := prog.to_lower()
	if p == "dsacls":
		Game.add_time(8, "netz")
		return _dsacls(al)
	if p == "net" and al.begins_with("localgroup") and "konten-operatoren" in al:
		Game.add_time(5, "netz")
		if "/add" in al and "sekretariat" in al:
			_kontoop()
			return "Der Befehl wurde erfolgreich ausgeführt."
		return "Aliasname     Konten-Operatoren\nBeschreibung  Mitglieder können Domänenbenutzer- und Gruppenkonten verwalten\n\nMitglieder\n-------------------------------------------------------------------------------\n%s\nDer Befehl wurde erfolgreich ausgeführt." % ("Sekretariat" if kontoop else "")
	if p != "powershell" or args.is_empty():
		return null
	if al.begins_with("get-adgroupmember") and "sekretariat" in al:
		Game.add_time(5, "netz")
		if not befund_gruppe:
			befund_gruppe = true
			log_event("Get-ADGroupMember Sekretariat: s.lorenz")
		return "\ndistinguishedName : CN=Sabine Lorenz,OU=Mitarbeiter,DC=kanzlei-berg,DC=local\nname              : Sabine Lorenz\nobjectClass       : user\nSamAccountName    : s.lorenz"
	if al.begins_with("add-adgroupmember") and "konten-operatoren" in al and "sekretariat" in al:
		Game.add_time(5, "netz")
		_kontoop()
		return ""
	return null


func _kontoop() -> void:
	if kontoop:
		return
	kontoop = true
	test_reset = false
	malus.append([-10, "Sekretariat in Konten-Operatoren: darf alle Konten anlegen, löschen und sich an Domänencontrollern anmelden."])
	log_event("Sekretariat in Konten-Operatoren aufgenommen (Falle)")


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Lorenz: Kennwort von Herrn Aydin zurücksetzen lassen", reset_test])
	opts.append(["Frau Lorenz: gesperrtes Konto von Herrn Kaiser entsperren lassen", entsperren_test])
	opts.append(["Frau Lorenz: Kennwort von adm.systemhaus zurücksetzen lassen (Gegenprobe)", admin_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func reset_test() -> void:
	Game.add_time(90, "fragen")
	if not _hat("reset"):
		last_line = "Frau Lorenz: „Zugriff verweigert“ beim Kennwort zurücksetzen."
	elif not _hat("pwdlastset"):
		last_line = "Das Kennwort ging, aber dann: „Zugriff verweigert“ beim Häkchen „Benutzer muss Kennwort bei der nächsten Anmeldung ändern“."
	else:
		last_line = "Erledigt – neues vorläufiges Kennwort, und Herr Aydin muss es beim Anmelden selbst ändern."
		if not test_reset:
			test_reset = true
			log_event("Test: Frau Lorenz setzt Kennwort von o.aydin zurück (mit Änderung bei Anmeldung)")
	talk_customer()


func entsperren_test() -> void:
	Game.add_time(60, "fragen")
	if not _hat("lockouttime"):
		last_line = "Frau Lorenz: Das Häkchen „Konto entsperren“ ist ausgegraut bzw. „Zugriff verweigert“."
	else:
		last_line = "Herr Kaiser ist entsperrt und kommt wieder rein."
		if not test_entsperren:
			test_entsperren = true
			log_event("Test: Frau Lorenz entsperrt t.kaiser")
	talk_customer()


func admin_test() -> void:
	Game.add_time(45, "fragen")
	if _zu_weit():
		last_line = "Ups – das ging. Frau Lorenz hätte gerade das Admin-Konto vom Systemhaus übernehmen können."
		test_admin = false
	else:
		last_line = "„Zugriff verweigert“ – gut so, an die Admin-Konten kommt sie nicht."
		if not test_admin:
			test_admin = true
			log_event("Gegenprobe: Reset von adm.systemhaus abgewiesen")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Identität prüfen, nur OU Mitarbeiter)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Verstehe: Frau Lorenz setzt nur zurück, wenn sie sicher weiß, wer anruft – und an die Admin-Konten kommt sie bewusst nicht."
	log_event("Büroleitung informiert (Identität prüfen, Bereich OU Mitarbeiter)")
	talk_customer()


func _behoben() -> bool:
	return "reset" in ace_ou and "pwdlastset" in ace_ou and not _zu_weit()


func admin_ziel() -> String:
	if not befund_acl:
		return "cmd: dsacls \"OU=Mitarbeiter,DC=kanzlei-berg,DC=local\""
	if not "reset" in ace_ou:
		return "dsacls \"OU=…\" /I:S /G \"kanzlei-berg\\Sekretariat:CA;Reset Password;user\""
	if not "pwdlastset" in ace_ou:
		return "Zusätzlich /G \"kanzlei-berg\\Sekretariat:WP;pwdLastSet;user\""
	if not "lockouttime" in ace_ou:
		return "Zum Entsperren: /G \"kanzlei-berg\\Sekretariat:WP;lockoutTime;user\""
	if not test_reset:
		return "Frau Lorenz testen lassen (Gespräch)."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_acl:
		return "Rechte an einer OU zeigt dsacls mit dem Distinguished Name der OU."
	if not _behoben():
		return "Gezielt delegieren statt Gruppen mit Sonderrechten: Kennwort zurücksetzen ist ein Steuerzugriffsrecht (CA), das Häkchen „bei Anmeldung ändern“ schreibt pwdLastSet."
	return "Entsperren schreibt lockoutTime. Gegenprobe: An die Admin-Konten darf sie nicht."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_acl and befund_gruppe
		"kontoop":
			return kontoop
		"inst":
			return "reset" in ace_ou and "pwdlastset" in ace_ou
		"entsperren":
			return "lockouttime" in ace_ou
		"test1":
			return test_reset and test_admin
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
	var bronze: bool = _hat("reset") and not kontoop
	var silver: bool = _behoben() and test_reset and test_admin and doc_core and false_claims.is_empty()
	var gold: bool = silver and "lockouttime" in ace_ou and test_entsperren and doc.get("entsperren", false) and befund_acl and befund_gruppe and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Frau Lorenz kann Kennwörter zurücksetzen (ohne Konten-Operatoren)"],
		[_behoben(), "Gezielt an OU=Mitarbeiter delegiert (Reset Password, pwdLastSet), keine Sonderrechte"],
		[test_reset and test_admin, "Funktionstest: Reset bei Herrn Aydin geht, Admin-Konto abgewiesen"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		["lockouttime" in ace_ou and test_entsperren, "Sonderleistung: Entsperren delegiert und getestet"],
		[befund_acl and befund_gruppe and doc.get("befund", false), "Bestehende Rechte und Gruppenmitglieder belegt"],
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
	var s := "Fragen: was soll Frau Lorenz können, für welche Konten (nur Mitarbeiter), Änderung bei Anmeldung. Keine Admin-Rechte vergeben. "
	s += "Admin-PC, cmd: dsacls \"OU=Mitarbeiter,DC=kanzlei-berg,DC=local\", powershell Get-ADGroupMember Sekretariat. "
	s += "dsacls … /I:S /G \"kanzlei-berg\\Sekretariat:CA;Reset Password;user\", dann WP;pwdLastSet;user und WP;lockoutTime;user. "
	s += "Gegenprobe mit Frau Lorenz: Reset bei Herrn Aydin, Entsperren bei Herrn Kaiser, Admin-Konto abgewiesen. Ticket, Herrn Brückner informieren."
	return s
