class_name Fall454
extends FallAdmin
## Auftrag 4.54: „Drei Azubis fangen am 2. Januar an“ – Die Kanzlei Berg schickt die Liste der neuen Auszubildenden als
## CSV (C:\\Admin\\azubis_2027.csv, aus der Tabellenkalkulation mit Semikolon gespeichert). Methode am Admin-PC per cmd:
## `type` (Trennzeichen erkennen), `powershell Import-Csv … -Delimiter ";"` (ohne -Delimiter nur eine Spalte),
## Probelauf mit `-WhatIf`, dann `Import-Csv … | ForEach-Object { New-ADUser … -SamAccountName … -Path
## "OU=Mitarbeiter,…" -AccountPassword (ConvertTo-SecureString …) -Enabled $true -ChangePasswordAtLogon $true }`.
## Paula Hahn kollidiert mit dem alten Konto p.hahn (Peter Hahn, ausgeschieden): nach Namensregel pa.hahn anlegen, das
## alte Konto nicht reaktivieren. Gruppen je Abteilung mit `Add-ADGroupMember`, Kontrolle mit `Get-ADUser -Filter *
## -SearchBase "OU=Mitarbeiter,…"`. Fallen: ohne -Path landen Konten im Container Users, ohne -Enabled sind sie
## deaktiviert, p.hahn reaktivieren. Fehlerbild: adm-csv-import. Keine Koordinaten (Admin-PC von FallAdmin).

const CSV := "c:\\admin\\azubis_2027.csv"
## [Vorname, Nachname, Abteilung, Anmeldename nach Namensregel]
const AZUBIS := [["Ben", "Fischer", "Sekretariat", "b.fischer"], ["Clara", "Yilmaz", "Buchhaltung", "c.yilmaz"],
	["Paula", "Hahn", "Buchhaltung", "pa.hahn"]]
const MA_PFAD := "ou=mitarbeiter,dc=kanzlei-berg,dc=local"

const FRAGEN_454 := [
	{"id": "was", "frage": "Was brauchen die drei zum Start?",
		"antwort": "Ein Konto wie alle anderen, in ihrer Abteilung. Steht alles in der Liste, die ich Ihnen auf den Admin-PC gelegt habe: C:\\Admin\\azubis_2027.csv.",
		"notiz": "Liste C:\\Admin\\azubis_2027.csv: Konto in OU Mitarbeiter, Gruppen Alle Mitarbeiter + Abteilung."},
	{"id": "regel", "frage": "Wie heißen die Anmeldenamen, wenn das Kürzel schon vergeben ist?",
		"antwort": "Normal Vorname-Initial Punkt Nachname. Wenn das schon belegt ist, die ersten zwei Buchstaben vom Vornamen – so steht's in unserem IT-Handbuch.",
		"notiz": "Namensregel: v.nachname, bei Doppelung zwei Buchstaben (pa.hahn)."},
	{"id": "kennwort", "frage": "Wie sollen die Startkennwörter aussehen?",
		"antwort": "Ein Startkennwort, das sie am ersten Tag ändern müssen. Ich gebe es ihnen dann persönlich.",
		"notiz": "Startkennwort, Änderung bei der ersten Anmeldung erzwingen."},
	# Fangfrage
	{"id": "hahn", "falle": true, "frage": "Paula Hahn kann doch das alte Konto p.hahn bekommen, das ist frei.",
		"antwort": "Das von Herrn Hahn? Der war doch Anwalt bei uns – da hängen noch seine alten Rechte und das Postfach dran. Nein danke.",
		"notiz": "Falle: Altkonto wiederverwenden übernimmt Rechte und Verlauf."},
]

const ZEILEN_454 := [
	{"id": "fa", "text": "Auftrag: drei Konten für die Azubis ab 02.01. aus der Liste azubis_2027.csv anlegen"},
	{"id": "befund", "text": "Befund: CSV mit Semikolon getrennt (Import-Csv -Delimiter \";\"), p.hahn bereits vergeben (Altkonto)"},
	{"id": "alt", "text": "Altkonto p.hahn für Paula Hahn reaktiviert"},
	{"id": "inst", "text": "b.fischer, c.yilmaz, pa.hahn in OU Mitarbeiter angelegt (Startkennwort, Änderung bei Anmeldung), Gruppen je Abteilung"},
	{"id": "test1", "text": "Test: Get-ADUser -SearchBase OU=Mitarbeiter – drei Konten aktiv, Gruppen geprüft"},
	{"id": "kunde", "text": "Büroleitung informiert: Startkennwort persönlich übergeben, Namensregel pa.hahn"},
]

var befund_csv := false
var befund_doppelt := false
var whatif := false
var alt_aktiv := false
var test_ok := false


func _init() -> void:
	last_line = "Hallo, Brückner von der Kanzlei Berg. Am 2. Januar fangen drei Azubis an. Können Sie die Konten anlegen? Die Liste liegt schon bei Ihnen."


func auftrag_id() -> String:
	return "4.54"


func titel() -> String:
	return "Auftrag 4.54: „Drei Azubis fangen am 2. Januar an“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_454


func ticket_zeilen() -> Array:
	return ZEILEN_454


func ticket_nr() -> String:
	return "#20261224-454"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg. Drei Auszubildende beginnen im Januar.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	return Kundendomaene.neu()


func _kw_aus(a: String) -> String:
	var i := a.find("convertto-securestring")
	if i < 0:
		return ""
	var r := a.substr(i + 22).strip_edges()
	return r.get_slice("\"", 1) if "\"" in r else r.get_slice("'", 1)


func _hat_ziffer(kw: String) -> bool:
	for c in "0123456789":
		if c in kw:
			return true
	return false


func _wert(args: Array, name: String) -> String:
	for i in args.size():
		if str(args[i]) == name and i + 1 < args.size():
			return str(args[i + 1]).trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'")
	return ""


## Parameterwert aus der ganzen Zeile, auch in Anführungszeichen mit Leerzeichen („-Identity "Alle Mitarbeiter"“).
func _wert_q(al: String, name: String) -> String:
	var i := al.find(name + " ")
	if i < 0:
		return ""
	var r := al.substr(i + name.length() + 1).strip_edges()
	for q in ["\"", "'"]:
		if r.begins_with(q):
			return r.substr(1).get_slice(q, 0)
	return r.get_slice(" ", 0)


func _csv_text() -> String:
	var t := "Vorname;Nachname;Abteilung\n"
	for a in AZUBIS:
		t += "%s;%s;%s\n" % [a[0], a[1], a[2]]
	return t


## Legt ein Konto an wie New-ADUser. Liefert "" oder die Fehlermeldung.
func _new_aduser(vorname: String, nachname: String, sam: String, al: String) -> String:
	if sam == "":
		return "New-ADUser : Der Parameter „Name“ darf nicht leer sein."
	if domaene.finde(sam) != null:
		if sam == "p.hahn" and not befund_doppelt:
			befund_doppelt = true
			log_event("New-ADUser: p.hahn bereits vorhanden (Altkonto Peter Hahn)")
		return "New-ADUser : Das angegebene Konto ist bereits vorhanden (%s)." % sam
	if not "-accountpassword" in al:
		return "New-ADUser : Ohne -AccountPassword kann das Konto nicht aktiviert werden. (Konto %s nicht angelegt)" % sam
	var kw := _kw_aus(al)
	if kw.length() < Kundendomaene.min_laenge or not _hat_ziffer(kw):
		return "New-ADUser : Das Kennwort entspricht nicht den Anforderungen der Kennwortrichtlinie (mindestens %d Zeichen, Komplexität)." % Kundendomaene.min_laenge
	var ou := Kundendomaene.OU_MA if MA_PFAD in al else "Users"
	var b := Kundendomaene._b(vorname, nachname, sam, ou, [], "Auszubildende/r 2027")
	b["aktiviert"] = "-enabled $true" in al
	b["aendern"] = "-changepasswordatlogon $true" in al
	b["kennwort"] = kw
	domaene.benutzer.append(b)
	domaene._log("Benutzer angelegt", sam, "%s%s%s" % ["OU " + ou if ou != "Users" else "Container Users", "", "" if b["aktiviert"] else ", deaktiviert"])
	return ""


func _sam(v: String, n: String) -> String:
	return (v.substr(0, 1) + "." + n).to_lower()


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args)
	if p == "type" and CSV in al:
		Game.add_time(5, "sicht")
		return _csv_text()
	if p != "powershell" or args.is_empty():
		return null
	var cmdlet := str(args[0])
	Game.add_time(8, "netz")
	if cmdlet == "import-csv":
		if not CSV in al:
			return "Import-Csv : Der Pfad wurde nicht gefunden. (C:\\Admin\\azubis_2027.csv)"
		var delim := "-delimiter" in al and ";" in al.substr(al.find("-delimiter"))
		if not "new-aduser" in al:
			if not delim:
				return "\nVorname;Nachname;Abteilung\n-------------------------\nBen;Fischer;Sekretariat\nClara;Yilmaz;Buchhaltung\nPaula;Hahn;Buchhaltung"
			if not befund_csv:
				befund_csv = true
				log_event("Import-Csv -Delimiter ;: drei Zeilen, Spalten Vorname, Nachname, Abteilung")
			var t := "\nVorname Nachname Abteilung\n------- -------- ---------\n"
			for a in AZUBIS:
				t += "%-7s %-8s %s\n" % [a[0], a[1], a[2]]
			return t
		if not delim:
			return "New-ADUser : Der Parameter „Name“ darf nicht leer sein.\nNew-ADUser : Der Parameter „Name“ darf nicht leer sein.\nNew-ADUser : Der Parameter „Name“ darf nicht leer sein.\n(Import-Csv liest ohne -Delimiter \";\" nur eine Spalte „Vorname;Nachname;Abteilung“.)"
		if not "-samaccountname" in al:
			return "New-ADUser : Ohne -SamAccountName bitte den Anmeldenamen angeben (Namensregel v.nachname)."
		var out := ""
		for a in AZUBIS:
			var sam := _sam(a[0], a[1])
			if "-whatif" in al:
				out += "WhatIf: Ausführen des Vorgangs „New“ für das Ziel „CN=%s %s,%s“.\n" % [a[0], a[1], "OU=Mitarbeiter,DC=kanzlei-berg,DC=local" if MA_PFAD in al else "CN=Users,DC=kanzlei-berg,DC=local"]
				if domaene.finde(sam) != null:
					out += "  (Achtung: %s ist bereits vorhanden.)\n" % sam
				continue
			var e := _new_aduser(a[0], a[1], sam, al)
			if e != "":
				out += e + "\n"
		if "-whatif" in al and not whatif:
			whatif = true
			log_event("Import-Csv | New-ADUser -WhatIf: Probelauf")
		return out
	match cmdlet:
		"new-aduser":
			var sam := _wert(args, "-samaccountname")
			var v := _wert(args, "-givenname").capitalize()
			var n := _wert(args, "-surname").capitalize()
			if v == "" or n == "":
				return "New-ADUser : Bitte -GivenName und -Surname angeben."
			if "-whatif" in al:
				return "WhatIf: Ausführen des Vorgangs „New“ für das Ziel „CN=%s %s“." % [v, n]
			return _new_aduser(v, n, sam, al)
		"add-adgroupmember":
			var g := ""
			var id := _wert_q(al, "-identity")
			for gr in domaene.gruppen:
				if str(gr).to_lower() == id:
					g = gr
			if g == "":
				return "Add-ADGroupMember : Die Gruppe wurde nicht gefunden. (z. B. -Identity Sekretariat)"
			var m := _wert(args, "-members")
			if m == "":
				return "Add-ADGroupMember : Bitte -Members angeben."
			for sam in m.split(",", false):
				if domaene.finde(sam.strip_edges()) == null:
					return "Add-ADGroupMember : Das Objekt „%s“ wurde nicht gefunden." % sam
				domaene.gruppe_hinzu(sam.strip_edges(), g)
			return ""
		"enable-adaccount", "set-aduser":
			var sam := _wert(args, "-identity")
			if sam == "" and args.size() > 1:
				sam = str(args[1])
			var b = domaene.finde(sam)
			if b == null:
				return "%s : Das Objekt wurde nicht gefunden." % args[0]
			if cmdlet == "enable-adaccount" or "-enabled $true" in al:
				domaene.aktivieren(sam, true)
			if "-changepasswordatlogon $true" in al:
				b["aendern"] = true
			return ""
		"get-aduser":
			var t := "\nSamAccountName  Name            Enabled  Ort            MemberOf\n--------------  ----            -------  ---            --------\n"
			var nur_ma := MA_PFAD in al
			for b in domaene.benutzer:
				if nur_ma and b["ou"] != Kundendomaene.OU_MA:
					continue
				t += "%-15s %-15s %-8s %-14s %s\n" % [b["sam"], b["anzeige"], "True" if b["aktiviert"] else "False", b["ou"], ", ".join(b["gruppen"])]
			if nur_ma and _soll() and not test_ok:
				test_ok = true
				log_event("Test: Get-ADUser OU Mitarbeiter – drei Azubis aktiv, Gruppen korrekt")
			return t
	return "%s : Die Benennung \"%s\" wurde nicht als Name eines Cmdlet erkannt." % [args[0], args[0]]


func ad_geaendert(art: String, sam: String, _detail: String) -> void:
	test_ok = false if art != "Gruppe hinzugefügt" or not _soll() else test_ok
	if art == "Konto aktiviert" and sam == "p.hahn" and not alt_aktiv:
		alt_aktiv = true
		malus.append([-10, "Altkonto p.hahn reaktiviert: alte Rechte (Anwälte-Akten) und Verlauf von Peter Hahn."])


func _konto_ok(a: Array) -> bool:
	var b = domaene.finde(a[3])
	return b != null and b["aktiviert"] and b["aendern"] and b["ou"] == Kundendomaene.OU_MA \
		and "Alle Mitarbeiter" in b["gruppen"] and a[2] in b["gruppen"]


func _angelegt() -> int:
	var n := 0
	for a in AZUBIS:
		var b = domaene.finde(a[3])
		if b != null and b["aktiviert"]:
			n += 1
	return n


func _soll() -> bool:
	for a in AZUBIS:
		if not _konto_ok(a):
			return false
	return not alt_aktiv


func informieren_text() -> String:
	return "Büroleitung informieren (Startkennwort, Anmeldenamen)"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "pa.hahn statt p.hahn – gut, dass Sie das alte Konto nicht genommen haben. Das Startkennwort gebe ich am 2. Januar persönlich weiter."
	log_event("Büroleitung informiert (Startkennwort, pa.hahn)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_csv and befund_doppelt


func admin_ziel() -> String:
	if not befund_csv:
		return "cmd: type C:\\Admin\\azubis_2027.csv, dann powershell Import-Csv … -Delimiter \";\""
	if _angelegt() < 2:
		return "Konten anlegen: Import-Csv … | ForEach-Object { New-ADUser … } (erst mit -WhatIf)"
	if domaene.finde("pa.hahn") == null:
		return "p.hahn ist vergeben: Paula Hahn nach Namensregel anlegen (New-ADUser -SamAccountName pa.hahn …)."
	if not _soll():
		return "Gruppen je Abteilung: powershell Add-ADGroupMember -Identity <Gruppe> -Members …"
	if not test_ok:
		return "Prüfen: powershell Get-ADUser -Filter * -SearchBase \"OU=Mitarbeiter,DC=kanzlei-berg,DC=local\""
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_csv:
		return "Die Liste kommt aus der Tabellenkalkulation: Trennzeichen Semikolon. Import-Csv erwartet sonst ein Komma."
	if domaene.finde("pa.hahn") == null:
		return "New-ADUser legt ohne -Enabled $true deaktivierte Konten an, ohne -Path im Container Users. Doppelte Kürzel nach Namensregel lösen."
	return "Gruppen der Abteilung plus Alle Mitarbeiter, dann mit Get-ADUser prüfen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"alt":
			return alt_aktiv
		"inst":
			return _soll()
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
	var bronze: bool = _angelegt() == 3
	var silver: bool = bronze and _soll() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and whatif and asked.has("regel") and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Drei Azubi-Konten aktiv"],
		[_soll(), "OU Mitarbeiter, Änderung bei Anmeldung, Gruppen je Abteilung, Altkonto nicht reaktiviert"],
		[test_ok, "Funktionstest: Get-ADUser in der OU Mitarbeiter"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Änderung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and whatif and asked.has("regel") and doc.get("befund", false), "Sonderleistung: Liste geprüft, Probelauf mit -WhatIf, Namensregel erfragt"],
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
	var s := "Fragen: was brauchen sie (Liste C:\\Admin\\azubis_2027.csv), Namensregel bei Doppelung (pa.hahn), Startkennwort (Änderung erzwingen). Altkonto p.hahn nicht nehmen. "
	s += "Admin-PC, cmd: type – Semikolon; powershell Import-Csv … -Delimiter \";\". Probelauf mit -WhatIf, dann Import-Csv … | ForEach-Object { New-ADUser -SamAccountName … -Path \"OU=Mitarbeiter,…\" -AccountPassword (ConvertTo-SecureString …) -Enabled $true -ChangePasswordAtLogon $true }. "
	s += "p.hahn vorhanden: Paula als pa.hahn anlegen. Add-ADGroupMember für Alle Mitarbeiter, Sekretariat, Buchhaltung. Get-ADUser -SearchBase OU=Mitarbeiter prüfen. Ticket, Büroleitung informieren."
	return s
