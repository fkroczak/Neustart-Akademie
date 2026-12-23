class_name Fall448
extends FallAdmin
## Auftrag 4.48: „Projektordner Neubau – Rechte nach Konzept“ – Für das Mandat „Neubau Hafenstraße“ gibt es die
## globale Gruppe GG_Projekt_Neubau (t.kaiser, m.vogt) und den Ordner \\SRV-DC01\Projekte\Neubau, auf den bisher nur
## Admins dürfen. Das Berechtigungskonzept der Kanzlei verlangt AGDLP: Konten in globale Gruppen, globale Gruppen in
## lokale Domänengruppen, NTFS-Rechte nur an lokale Domänengruppen. Methode am Admin-PC: `powershell Get-ADGroup
## GG_Projekt_Neubau` (Global), `New-ADGroup -Name DL_Neubau_Aendern -GroupScope DomainLocal`, `Add-ADGroupMember
## DL_Neubau_Aendern -Members GG_Projekt_Neubau`, `icacls \\srv-dc01\projekte\neubau /grant
## "KANZLEI-BERG\DL_Neubau_Aendern:(OI)(CI)M"`, Test: Herr Kaiser legt eine Datei an, Frau Lorenz wird abgewiesen.
## Fallen: Benutzer oder die globale Gruppe direkt in die ACL (Bronze), Vollzugriff (Abzug), DL als globale Gruppe.
## Fehlerbild: adm-agdlp. Keine Koordinaten.

const GG := "gg_projekt_neubau"
const DL := "dl_neubau_aendern"
const TEAM := ["t.kaiser", "m.vogt"]

const FRAGEN_448 := [
	{"id": "was", "frage": "Wer soll in den Ordner Neubau?",
		"antwort": "Das Projektteam Neubau, also Herr Kaiser und Herr Vogt. Die Gruppe dafür hat Ihr Kollege letzte Woche schon angelegt.",
		"notiz": "Team = Gruppe GG_Projekt_Neubau (t.kaiser, m.vogt)."},
	{"id": "recht", "frage": "Was sollen sie im Ordner dürfen?",
		"antwort": "Dateien anlegen, bearbeiten, löschen – normal arbeiten eben. Rechte vergeben sollen sie nicht.",
		"notiz": "Recht: Ändern, nicht Vollzugriff."},
	{"id": "konzept", "frage": "Gibt es bei Ihnen eine Vorgabe, wie Rechte vergeben werden?",
		"antwort": "Ja, in unserem IT-Konzept steht was von „AGDLP“ und „DL_“-Gruppen. Ihr Kollege meinte, das soll immer so laufen.",
		"notiz": "Berechtigungskonzept AGDLP: NTFS nur an lokale Domänengruppen DL_…"},
	# Fangfrage
	{"id": "direkt", "falle": true, "frage": "Ich trage Herrn Kaiser und Herrn Vogt einfach direkt in die Ordnerrechte ein.",
		"antwort": "Und wenn nächsten Monat jemand dazukommt, wieder am Ordner rumfummeln? Ihr Kollege hat gesagt, genau das wollen wir nicht mehr.",
		"notiz": "Falle: Einzelrechte an Benutzer sind nicht pflegbar."},
]

const ZEILEN_448 := [
	{"id": "fa", "text": "Anfrage: Projektteam Neubau braucht Ändern-Rechte auf \\\\SRV-DC01\\Projekte\\Neubau"},
	{"id": "befund", "text": "Befund: GG_Projekt_Neubau ist global (t.kaiser, m.vogt), Ordner bisher nur für Admins"},
	{"id": "direkt", "text": "t.kaiser und m.vogt direkt in die NTFS-Rechte eingetragen"},
	{"id": "inst", "text": "DL_Neubau_Aendern (lokal) angelegt, GG_Projekt_Neubau als Mitglied, NTFS Ändern an DL_Neubau_Aendern"},
	{"id": "test1", "text": "Test: Herr Kaiser legt eine Datei an, Frau Lorenz wird abgewiesen"},
	{"id": "kunde", "text": "Herr Brückner informiert: neue Teammitglieder nur noch in GG_Projekt_Neubau aufnehmen"},
]

var dl_scope := ""             ## "" = fehlt, sonst "DomainLocal" oder "Global"
var dl_mitglieder: Array = []  ## Mitglieder von DL_Neubau_Aendern (kleingeschrieben)
var acl := {}                  ## Prinzipal (kleingeschrieben) -> "M" oder "F" usw.
var befund_gg := false
var befund_acl := false
var test_kaiser := false
var test_lorenz := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Das Projektteam Neubau braucht Zugriff auf seinen Ordner. Bitte so, wie es in unserem IT-Konzept steht."


func auftrag_id() -> String:
	return "4.48"


func titel() -> String:
	return "Auftrag 4.48: „Projektordner Neubau – Rechte nach Konzept“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_448


func ticket_zeilen() -> Array:
	return ZEILEN_448


func ticket_nr() -> String:
	return "#20261223-448"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	return Kundendomaene.neu()


## Darf das Konto im Ordner schreiben?
func darf(sam: String) -> bool:
	for p in acl:
		if not acl[p] in ["M", "F"]:
			continue
		if p == sam:
			return true
		if p == GG and sam in TEAM:
			return true
		if p == DL and sam in TEAM and GG in dl_mitglieder:
			return true
		if p == DL and sam in dl_mitglieder:
			return true
	return false


func _agdlp() -> bool:
	return dl_scope == "DomainLocal" and GG in dl_mitglieder and acl.get(DL, "") == "M" \
		and acl.size() == 1 and dl_mitglieder.size() == 1


func _name(al: String, nach: String) -> String:
	var i := al.find(nach)
	if i < 0:
		return ""
	return al.substr(i + nach.length()).strip_edges().get_slice(" ", 0).replace("\"", "").replace("'", "")


func _icacls_text() -> String:
	var z := "\\\\srv-dc01\\projekte\\neubau KANZLEI-BERG\\Domänen-Admins:(OI)(CI)(F)\n"
	var anzeige := {GG: "GG_Projekt_Neubau", DL: "DL_Neubau_Aendern", "t.kaiser": "t.kaiser", "m.vogt": "m.vogt"}
	for p in acl:
		z += "                             KANZLEI-BERG\\%s:(OI)(CI)(%s)\n" % [anzeige.get(p, p), acl[p]]
	z += "                             NT-AUTORITÄT\\SYSTEM:(OI)(CI)(F)\n\n1 Dateien erfolgreich verarbeitet, bei 0 Dateien ist ein Verarbeitungsfehler aufgetreten."
	return z


## Get-/New-ADGroup, Add-/Get-ADGroupMember und icacls über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	match prog.to_lower():
		"powershell":
			if al.begins_with("get-adgroup ") or al.begins_with("get-adgroup\t"):
				var g := al.substr(12).strip_edges().get_slice(" ", 0).replace("\"", "")
				Game.add_time(5)
				if g == GG:
					if not befund_gg:
						befund_gg = true
						log_event("Get-ADGroup GG_Projekt_Neubau: Global")
					return "\nDistinguishedName : CN=GG_Projekt_Neubau,CN=Users,DC=kanzlei-berg,DC=local\nGroupCategory     : Security\nGroupScope        : Global\nName              : GG_Projekt_Neubau\nSamAccountName    : GG_Projekt_Neubau"
				if g == DL and dl_scope != "":
					return "\nDistinguishedName : CN=DL_Neubau_Aendern,CN=Users,DC=kanzlei-berg,DC=local\nGroupCategory     : Security\nGroupScope        : %s\nName              : DL_Neubau_Aendern\nSamAccountName    : DL_Neubau_Aendern" % dl_scope
				return "Get-ADGroup : Das Verzeichnisobjekt \"%s\" wurde nicht gefunden." % g
			if al.begins_with("new-adgroup") and DL in al:
				Game.add_time(8)
				if dl_scope != "":
					return "New-ADGroup : Die angegebene Gruppe ist bereits vorhanden."
				if "-groupscope domainlocal" in al:
					dl_scope = "DomainLocal"
				elif "-groupscope global" in al or "-groupscope universal" in al:
					dl_scope = "Global" if "global" in al else "Universal"
				else:
					return "New-ADGroup : Der Parameter -GroupScope fehlt (DomainLocal, Global oder Universal)."
				log_event("New-ADGroup DL_Neubau_Aendern (%s)" % dl_scope)
				return ""
			if al.begins_with("add-adgroupmember") and DL in al:
				if dl_scope == "":
					return "Add-ADGroupMember : Das Verzeichnisobjekt \"DL_Neubau_Aendern\" wurde nicht gefunden."
				Game.add_time(6)
				var m := _name(al, "-members")
				for x in m.split(",", false):
					x = x.strip_edges()
					if x in [GG, "t.kaiser", "m.vogt", "s.lorenz"] and not x in dl_mitglieder:
						dl_mitglieder.append(x)
						log_event("Add-ADGroupMember DL_Neubau_Aendern %s" % x)
				return ""
			if al.begins_with("get-adgroupmember"):
				Game.add_time(5)
				var g2 := al.substr(17).strip_edges().get_slice(" ", 0).replace("\"", "")
				var liste: Array = []
				if g2 == GG:
					liste = TEAM.duplicate()
				elif g2 == DL:
					for x in dl_mitglieder:
						if x == GG and "-recursive" in al:
							liste.append_array(TEAM)
						else:
							liste.append("GG_Projekt_Neubau" if x == GG else x)
				else:
					return null
				var t := "\nname               objectClass\n----               -----------\n"
				for x in liste:
					t += "%-18s %s\n" % [x, "group" if x == "GG_Projekt_Neubau" else "user"]
				return t
			return null
		"icacls":
			if not "projekte\\neubau" in al:
				return null
			Game.add_time(5)
			if not "/grant" in al:
				if not befund_acl:
					befund_acl = true
					log_event("icacls Neubau: nur Admins")
				return _icacls_text()
			var i := al.find("/grant")
			var rest := al.substr(i + 6).strip_edges().replace("\"", "")
			var wer := rest.get_slice(":", 0).trim_prefix("kanzlei-berg\\")
			var recht := "M"
			if ")f" in rest or "(f)" in rest:
				recht = "F"
			elif ")rx" in rest or "(rx)" in rest or ")r" in rest:
				recht = "RX"
			if wer == DL and dl_scope == "":
				return "Ungültiger Parameter: Zuordnung zwischen Kontennamen und Sicherheitskennungen wurde nicht durchgeführt."
			if not wer in [GG, DL, "t.kaiser", "m.vogt"]:
				return "Zuordnung zwischen Kontennamen und Sicherheitskennungen wurde nicht durchgeführt."
			acl[wer] = recht
			test_kaiser = false
			test_lorenz = false
			if recht == "F":
				malus.append([-5, "Vollzugriff: Projektmitglieder können selbst Rechte vergeben."])
			log_event("icacls Neubau /grant %s:%s" % [wer, recht])
			return "Bearbeitete Datei: \\\\srv-dc01\\projekte\\neubau\n1 Dateien erfolgreich verarbeitet, bei 0 Dateien ist ein Verarbeitungsfehler aufgetreten."
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Herrn Kaiser eine Datei im Ordner Neubau anlegen lassen", test_kaiser_datei])
	opts.append(["Frau Lorenz den Ordner Neubau öffnen lassen", test_lorenz_ordner])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func test_kaiser_datei() -> void:
	Game.add_time(60, "fragen")
	if darf("t.kaiser"):
		last_line = "Herr Kaiser: „Notiz Baugenehmigung.docx“ gespeichert. Klappt!"
		if _agdlp() and not test_kaiser:
			test_kaiser = true
			log_event("Test: t.kaiser legt Datei an")
	else:
		last_line = "Herr Kaiser: Zugriff verweigert."
	talk_customer()


func test_lorenz_ordner() -> void:
	Game.add_time(60, "fragen")
	if darf("s.lorenz"):
		last_line = "Frau Lorenz: Oh, ich komme rein. Soll das so sein?"
	else:
		last_line = "Frau Lorenz: „Sie verfügen nicht über die Berechtigung.“ Gut so, oder?"
		if _agdlp() and not test_lorenz:
			test_lorenz = true
			log_event("Test: s.lorenz abgewiesen")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (neue Mitglieder nur in GG_Projekt_Neubau)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also wer ins Team kommt, kommt in die GG-Gruppe, und am Ordner muss nie wieder jemand was machen. Verstanden."
	log_event("Kunde informiert (AGDLP)")
	talk_customer()


func _behoben() -> bool:
	return _agdlp()


func _ursache_bekannt() -> bool:
	return befund_gg and befund_acl


func admin_ziel() -> String:
	if not befund_gg:
		return "cmd: powershell Get-ADGroup GG_Projekt_Neubau – welcher Bereich?"
	if not befund_acl:
		return "icacls \\\\srv-dc01\\projekte\\neubau"
	if dl_scope == "":
		return "powershell New-ADGroup -Name DL_Neubau_Aendern -GroupScope DomainLocal -GroupCategory Security"
	if not GG in dl_mitglieder:
		return "powershell Add-ADGroupMember DL_Neubau_Aendern -Members GG_Projekt_Neubau"
	if acl.get(DL, "") != "M":
		return "icacls \\\\srv-dc01\\projekte\\neubau /grant \"KANZLEI-BERG\\DL_Neubau_Aendern:(OI)(CI)M\""
	if not (test_kaiser and test_lorenz):
		return "Am Tresen: Herr Kaiser legt eine Datei an, Frau Lorenz probiert den Ordner."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not _agdlp():
		return "AGDLP: Account in Global, Global in Domain Local, Permission an Domain Local. Nur die DL-Gruppe steht am Ordner."
	return "Beide Seiten testen: Team darf schreiben, andere nicht."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"direkt":
			return acl.has("t.kaiser") and acl.has("m.vogt")
		"inst":
			return _agdlp()
		"test1":
			return test_kaiser and test_lorenz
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
	var bronze: bool = darf("t.kaiser") and darf("m.vogt") and not darf("s.lorenz")
	var silver: bool = _agdlp() and test_kaiser and test_lorenz and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Projektteam kann im Ordner arbeiten, andere nicht"],
		[_agdlp(), "Nach AGDLP: GG_Projekt_Neubau in DL_Neubau_Aendern (lokal), nur die DL-Gruppe mit Ändern am Ordner"],
		[test_kaiser and test_lorenz, "Funktionstest: Herr Kaiser schreibt, Frau Lorenz wird abgewiesen"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Änderung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Gruppenbereich und Ausgangsrechte belegt"],
		[informed, "Herr Brückner informiert"],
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
	var s := "Fragen: wer (GG_Projekt_Neubau), welches Recht (Ändern), gibt es eine Vorgabe (AGDLP). Keine Einzelrechte. "
	s += "Admin-PC, cmd: powershell Get-ADGroup GG_Projekt_Neubau (Global), icacls \\\\srv-dc01\\projekte\\neubau. New-ADGroup -Name DL_Neubau_Aendern -GroupScope DomainLocal -GroupCategory Security, "
	s += "Add-ADGroupMember DL_Neubau_Aendern -Members GG_Projekt_Neubau, icacls … /grant \"KANZLEI-BERG\\DL_Neubau_Aendern:(OI)(CI)M\". Test: Herr Kaiser schreibt, Frau Lorenz abgewiesen. Ticket, Herrn Brückner informieren."
	return s
