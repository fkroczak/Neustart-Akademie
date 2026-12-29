class_name Fall479
extends FallAdmin
## Auftrag 4.79: „Frau Hahn soll selbst Leute in die Buchhaltungsgruppe aufnehmen“ – Die Buchhaltung wechselt oft
## Aushilfen; Frau Hahn (h.hahn) soll die Mitglieder der Gruppe Buchhaltung selbst pflegen, ohne Admin-Rechte.
## Methode: `powershell Get-ADGroup Buchhaltung -Properties ManagedBy` (leer), `Set-ADGroup Buchhaltung -ManagedBy h.hahn`
## (nur Eintrag, gibt keine Rechte), `dsacls "CN=Buchhaltung,OU=Gruppen,DC=kanzlei-berg,DC=local" /G
## "kanzlei-berg\h.hahn:WP;member"` (wie „Verwalter kann die Mitgliedschaftsliste aktualisieren“), `dsacls … ` anzeigen;
## Test im Gespräch (Frau Hahn nimmt die Aushilfe a.peters auf, an der Gruppe Domänen-Admins abgewiesen).
## Nur ManagedBy = Bronze. Fallen: h.hahn in Konten-Operatoren (−15), Vollzugriff GA auf die Gruppe (−10).
## Fangfrage: Frau Hahn Domänen-Admin geben. Fehlerbild: adm-gruppe-verwalter.

const DN := "cn=buchhaltung,ou=gruppen,dc=kanzlei-berg,dc=local"

const FRAGEN_479 := [
	{"id": "was", "frage": "Was genau soll Frau Hahn dürfen?",
		"antwort": "Aushilfen in die Buchhaltungsgruppe aufnehmen und wieder rausnehmen. Sonst nichts.",
		"notiz": "Nur Mitglieder der Gruppe Buchhaltung pflegen."},
	{"id": "warum", "frage": "Warum soll das nicht über uns laufen?",
		"antwort": "Im Januar kommen drei Aushilfen für die Jahresabschlüsse, oft kurzfristig. Da will ich nicht jedes Mal ein Ticket.",
		"notiz": "Häufige kurzfristige Wechsel."},
	{"id": "sehen", "frage": "Soll man im Verzeichnis sehen, wer die Gruppe verwaltet?",
		"antwort": "Ja, gern. Dann weiß jeder, an wen er sich wenden muss.",
		"notiz": "Verwalter im Feld ManagedBy eintragen."},
	# Fangfrage
	{"id": "admin", "falle": true, "frage": "Am einfachsten mache ich Frau Hahn zur Domänen-Administratorin.",
		"antwort": "Damit sie alles darf? Auf keinen Fall – nur diese eine Gruppe.",
		"notiz": "Falle: viel zu viele Rechte."},
]

const ZEILEN_479 := [
	{"id": "fa", "text": "Auftrag: Frau Hahn soll die Mitglieder der Gruppe Buchhaltung selbst pflegen"},
	{"id": "befund", "text": "Befund: Gruppe ohne Verwalter, Frau Hahn ohne Schreibrecht auf member"},
	{"id": "ko", "text": "Frau Hahn in die Gruppe Konten-Operatoren aufgenommen"},
	{"id": "inst", "text": "ManagedBy h.hahn, Schreibrecht auf member der Gruppe Buchhaltung (dsacls WP;member)"},
	{"id": "test1", "text": "Test: Frau Hahn nimmt a.peters auf, an Domänen-Admins abgewiesen"},
	{"id": "kunde", "text": "Herr Brückner informiert: Frau Hahn pflegt die Buchhaltungsgruppe selbst"},
]

var managed := false
var recht := false
var ga := false
var ko := false
var befund_gruppe := false
var befund_acl := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Frau Hahn soll künftig selbst Aushilfen in die Buchhaltungsgruppe aufnehmen. Geht das?"


func auftrag_id() -> String:
	return "4.79"


func titel() -> String:
	return "Auftrag 4.79: „Frau Hahn soll selbst Leute in die Buchhaltungsgruppe aufnehmen“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_479


func ticket_zeilen() -> Array:
	return ZEILEN_479


func ticket_nr() -> String:
	return "#20261225-479"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


## Darf Frau Hahn Mitglieder der Gruppe Buchhaltung ändern?
func hahn_darf() -> bool:
	return recht or ga or ko


## Darf Frau Hahn auch an Domänen-Admins?
func hahn_darf_admins() -> bool:
	return false


func _acl_text() -> String:
	var t := "\nZugriffsliste:\nZulassen KANZLEI-BERG\\Domänen-Admins           VOLLZUGRIFF\nZulassen NT-AUTORITÄT\\SYSTEM                 VOLLZUGRIFF\nZulassen NT-AUTORITÄT\\Authentifizierte Benutzer  SPEZIELLER ZUGRIFF\n                                          LESEN"
	if ga:
		t += "\nZulassen KANZLEI-BERG\\h.hahn                 VOLLZUGRIFF"
	if recht:
		t += "\nZulassen KANZLEI-BERG\\h.hahn                 EIGENSCHAFT SCHREIBEN  für member"
	return t + "\nDer Befehl wurde erfolgreich ausgeführt."


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	if p == "dsacls":
		Game.add_time(8, "netz")
		if not DN in al:
			return "Ungültiger Objektname. (Beispiel: dsacls \"CN=Buchhaltung,OU=Gruppen,DC=kanzlei-berg,DC=local\")"
		if "/g" in al:
			if not "h.hahn" in al:
				return "Ungültiger Sicherheitsprinzipal."
			if ":ga" in al:
				if not ga:
					ga = true
					test_ok = false
					malus.append([-10, "Vollzugriff auf die Gruppe – Frau Hahn kann die Gruppe auch umbenennen, löschen und Rechte vergeben."])
					log_event("dsacls GA für h.hahn (Falle)")
			elif "wp;member" in al:
				recht = true
				test_ok = false
				log_event("dsacls WP;member für h.hahn")
			else:
				return "Ungültige Berechtigung. (Beispiel: /G \"kanzlei-berg\\h.hahn:WP;member\")"
			return _acl_text()
		befund_acl = true
		log_event("dsacls Buchhaltung gelesen")
		return "Besitzer: KANZLEI-BERG\\Domänen-Admins" + _acl_text()
	if p != "powershell" or args.is_empty():
		return null
	var cmdlet := str(args[0]).to_lower()
	Game.add_time(8, "netz")
	match cmdlet:
		"get-adgroup":
			if not "buchhaltung" in al:
				return null
			befund_gruppe = true
			log_event("Get-ADGroup Buchhaltung")
			return "\nDistinguishedName : CN=Buchhaltung,OU=Gruppen,DC=kanzlei-berg,DC=local\nGroupScope        : Global\nManagedBy         : %s\nName              : Buchhaltung" % ("CN=Hanna Hahn,OU=Mitarbeiter,DC=kanzlei-berg,DC=local" if managed else "")
		"set-adgroup":
			if "buchhaltung" in al and "-managedby" in al and "h.hahn" in al:
				managed = true
				test_ok = false
				log_event("Set-ADGroup -ManagedBy h.hahn")
				return ""
			return null
		"add-adgroupmember":
			if "konten-operatoren" in al or "account operators" in al:
				if "h.hahn" in al and not ko:
					ko = true
					test_ok = false
					malus.append([-15, "Frau Hahn in Konten-Operatoren – sie kann jetzt fast alle Konten und Gruppen der Domäne ändern."])
					log_event("h.hahn in Konten-Operatoren (Falle)")
				return ""
			return null
		"get-adgroupmember":
			if "buchhaltung" in al:
				return "\nname          SamAccountName\n----          --------------\nHanna Hahn    h.hahn\nKatrin Berg   k.berg"
			return null
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Hahn: Aushilfe a.peters in die Buchhaltung aufnehmen, dann bei Domänen-Admins versuchen", rechte_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func rechte_test() -> void:
	Game.add_time(90, "fragen")
	var a := "Buchhaltung: a.peters hinzugefügt." if hahn_darf() else "Buchhaltung: „Zugriff verweigert“."
	if managed and not hahn_darf():
		a += " Obwohl sie als Verwalterin eingetragen ist."
	var b := " Domänen-Admins: „Zugriff verweigert“." if not ko else " Domänen-Admins: abgewiesen – aber das Konto von Herrn Kaiser konnte sie zurücksetzen!"
	last_line = "Frau Hahn: " + a + b
	if _behoben() and not test_ok:
		test_ok = true
		log_event("Test: Aufnahme klappt, Admins abgewiesen")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Frau Hahn pflegt die Gruppe)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Gut, dann trägt Frau Hahn im Januar die Aushilfen selbst ein. Ich sage ihr, dass sie sie im März auch wieder rausnimmt."
	log_event("Büroleitung informiert (Gruppenverwalter)")
	talk_customer()


func _behoben() -> bool:
	return recht and not ga and not ko


func _ursache_bekannt() -> bool:
	return befund_gruppe and befund_acl


func admin_ziel() -> String:
	if not befund_gruppe:
		return "cmd: powershell Get-ADGroup Buchhaltung -Properties ManagedBy"
	if not managed:
		return "powershell Set-ADGroup Buchhaltung -ManagedBy h.hahn"
	if not recht:
		return "dsacls \"CN=Buchhaltung,OU=Gruppen,DC=kanzlei-berg,DC=local\" /G \"kanzlei-berg\\h.hahn:WP;member\""
	if not test_ok:
		return "Gespräch: Frau Hahn testet"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not managed:
		return "Der Verwalter steht im Feld ManagedBy. Das allein gibt aber noch kein Recht."
	return "Schreibrecht nur auf das Attribut member dieser Gruppe: dsacls … /G \"kanzlei-berg\\h.hahn:WP;member\"."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"ko":
			return ko
		"inst":
			return managed and _behoben()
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
	var bronze: bool = managed or hahn_darf()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and managed and asked.has("sehen") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Frau Hahn als Verwalterin eingetragen"],
		[_behoben(), "Nur Schreibrecht auf member, keine weiteren Rechte"],
		[test_ok, "Funktionstest: Aufnahme und Abweisung"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Gruppe und Zugriffsliste geprüft"],
		[managed and asked.has("sehen"), "Verwalter im Verzeichnis sichtbar (ManagedBy)"],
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
	var s := "Fragen: was (nur Mitglieder pflegen), warum (Aushilfen), sichtbar (ManagedBy). Keine Domänen-Admin-Rechte. "
	s += "cmd: powershell Get-ADGroup Buchhaltung -Properties ManagedBy, Set-ADGroup Buchhaltung -ManagedBy h.hahn, "
	s += "dsacls \"CN=Buchhaltung,OU=Gruppen,DC=kanzlei-berg,DC=local\" /G \"kanzlei-berg\\h.hahn:WP;member\", dsacls zum Prüfen. "
	s += "Nicht Konten-Operatoren, kein Vollzugriff. Test mit Frau Hahn, Ticket, Herrn Brückner informieren."
	return s
