class_name Fall461
extends FallAdmin
## Auftrag 4.61: „Neuer Kollege: Office-Programme sagen ‚nicht lizenziert‘“ – j.berger wurde von einer Vorlage mit der
## Lizenz „Wolke 365 Basic“ (nur Web-Apps) angelegt; Word und Excel am PC zeigen „Nicht lizenziertes Produkt“. Alle
## zwölf „Wolke 365 Standard“ sind belegt – eine davon hängt noch am gesperrten Konto des ausgeschiedenen p.hahn.
## Methode: `powershell Connect-MgGraph`, `Get-MgUserLicenseDetail -UserId j.berger@…` (BASIC), `Get-MgSubscribedSku`
## (STANDARD 12/12), `Get-MgUser -Filter "accountEnabled eq false"` (p.hahn mit Lizenz), `Set-MgUserLicense -UserId
## p.hahn@… -AddLicenses @() -RemoveLicenses @("<SkuId>")`, bei j.berger STANDARD hinzu und BASIC entfernen, Test im
## Gespräch (Word aktivieren). Beide Lizenzen behalten = Bronze (doppelt bezahlt). Falle: Lizenz einem aktiven Kollegen
## (t.kaiser) wegnehmen; Fangfrage neue Lizenz kaufen. Fehlerbild: adm-lizenz-falsch. Keine Koordinaten.

const SKU := {
	"BASIC": ["3b555118-da6a-4418-894f-7df1e2096870", "WOLKE365_BASIC", 15, "Wolke 365 Basic (Web-Apps)"],
	"STANDARD": ["f245ecc8-75af-4f8e-b61f-27d8114de5f3", "WOLKE365_STANDARD", 12, "Wolke 365 Standard (Desktop-Apps)"],
	"PREMIUM": ["cbdc14ab-d96c-4c30-b9f4-6ada7cdc1d46", "WOLKE365_PREMIUM", 2, "Wolke 365 Premium"],
}
const BELEGT_START := {"BASIC": 4, "STANDARD": 12, "PREMIUM": 2}

const FRAGEN_461 := [
	{"id": "was", "frage": "Was genau sieht Herr Berger?",
		"antwort": "Oben in Word steht „Nicht lizenziertes Produkt“, und speichern geht nicht. Im Browser kann er Mails lesen.",
		"notiz": "Desktop-Office nicht lizenziert, Web geht – Lizenz ohne Desktop-Apps?"},
	{"id": "vorlage", "frage": "Wie wurde sein Konto angelegt?",
		"antwort": "Ich habe das Konto von unserer Aushilfe kopiert, die braucht ja nur den Browser.",
		"notiz": "Konto von der Aushilfe kopiert – deren Lizenz (Basic) übernommen."},
	{"id": "frei", "frage": "Ist bei Ihnen in letzter Zeit jemand ausgeschieden?",
		"antwort": "Herr Hahn, im Juni. Sein Konto ist gesperrt, aber gelöscht haben wir nichts.",
		"notiz": "p.hahn ausgeschieden 06/2026, Konto gesperrt – Lizenz noch zugewiesen?"},
	# Fangfrage
	{"id": "kaufen", "falle": true, "frage": "Dann bestellen wir einfach eine Standard-Lizenz dazu.",
		"antwort": "Noch eine? Wir sind doch nur elf Leute im Büro. Wo sind denn die zwölf hin?",
		"notiz": "Falle: kaufen, obwohl eine Lizenz an einem gesperrten Konto hängt."},
]

const ZEILEN_461 := [
	{"id": "fa", "text": "Auftrag: j.berger – Office am PC „Nicht lizenziertes Produkt“"},
	{"id": "befund", "text": "Befund: j.berger hat nur Basic, Standard 12/12 belegt, davon eine am gesperrten Konto p.hahn"},
	{"id": "kaiser", "text": "Standard-Lizenz von t.kaiser auf j.berger umgehängt"},
	{"id": "inst", "text": "Standard von p.hahn entfernt, j.berger Standard zugewiesen und Basic entfernt"},
	{"id": "test1", "text": "Test: Word bei Herrn Berger aktiviert, Speichern geht"},
	{"id": "kunde", "text": "Herr Brückner informiert: beim Offboarding Lizenzen entfernen, Vorlage passend wählen"},
]

var lic := {"j.berger": ["BASIC"], "p.hahn": ["STANDARD"], "t.kaiser": ["STANDARD"], "s.lorenz": ["STANDARD"], "k.berg": ["PREMIUM"]}
var verbunden := false
var befund_user := false
var befund_sku := false
var befund_frei := false
var kaiser_entzogen := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Unser neuer Kollege Herr Berger kann in Word nichts speichern – „nicht lizenziert“. Können Sie da ran?"


func auftrag_id() -> String:
	return "4.61"


func titel() -> String:
	return "Auftrag 4.61: „Neuer Kollege: Office-Programme sagen ‚nicht lizenziert‘“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_461


func ticket_zeilen() -> Array:
	return ZEILEN_461


func ticket_nr() -> String:
	return "#20261224-461"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func belegt(s: String) -> int:
	var n: int = BELEGT_START[s]
	for u in ["j.berger", "p.hahn", "t.kaiser", "s.lorenz", "k.berg"]:
		var start_hat: bool = (u == "j.berger" and s == "BASIC") or (u == "p.hahn" and s == "STANDARD") or (u in ["t.kaiser", "s.lorenz"] and s == "STANDARD") or (u == "k.berg" and s == "PREMIUM")
		var hat: bool = s in lic[u]
		if hat and not start_hat:
			n += 1
		elif start_hat and not hat:
			n -= 1
	return n


func _user(al: String) -> String:
	for u in lic:
		if u in al:
			return u
	return ""


func _sku_aus(teil: String) -> Array:
	var r: Array = []
	for s in SKU:
		if SKU[s][0] in teil:
			r.append(s)
	return r


func _lizenz_text(u: String) -> String:
	var t := "\nSkuPartNumber      SkuId\n-------------      -----\n"
	for s in lic[u]:
		t += "%-18s %s\n" % [SKU[s][1], SKU[s][0]]
	return t


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower()
	var cmdlet := str(args[0]).to_lower()
	if not (cmdlet.begins_with("connect-mggraph") or "-mg" in cmdlet):
		return null
	Game.add_time(8, "netz")
	if cmdlet == "connect-mggraph":
		Game.add_time(20, "netz")
		verbunden = true
		log_event("Connect-MgGraph (adm.systemhaus)")
		return "Welcome to Microsoft Graph!\n\nConnected via delegated access using adm.systemhaus@kanzlei-berg.de"
	if not verbunden:
		return "%s : Authentication needed. Please call Connect-MgGraph." % args[0]
	match cmdlet:
		"get-mgsubscribedsku":
			var t := "\nSkuPartNumber      SkuId                                ConsumedUnits PrepaidUnits\n-------------      -----                                ------------- ------------\n"
			for s in SKU:
				t += "%-18s %s %13d %s\n" % [SKU[s][1], SKU[s][0], belegt(s), "{Enabled=%d}" % SKU[s][2]]
			if not befund_sku:
				befund_sku = true
				log_event("Get-MgSubscribedSku: STANDARD %d/12 belegt" % belegt("STANDARD"))
			return t
		"get-mguserlicensedetail":
			var u := _user(al)
			if u == "":
				return "Get-MgUserLicenseDetail : [Request_ResourceNotFound] : Resource does not exist."
			if u == "j.berger" and not befund_user:
				befund_user = true
				log_event("Get-MgUserLicenseDetail j.berger: %s" % ", ".join(lic[u]))
			return _lizenz_text(u)
		"get-mguser":
			if "accountenabled eq false" in al:
				if not befund_frei:
					befund_frei = true
					log_event("Get-MgUser accountEnabled eq false: p.hahn (gesperrt) mit %s" % (", ".join(lic["p.hahn"]) if not lic["p.hahn"].is_empty() else "keiner Lizenz"))
				return "\nDisplayName  UserPrincipalName          AccountEnabled AssignedLicenses\n-----------  -----------------          -------------- ----------------\nPeter Hahn   p.hahn@kanzlei-berg.de     False          %s" % ("{%s}" % SKU["STANDARD"][0] if "STANDARD" in lic["p.hahn"] else "{}")
			var u2 := _user(al)
			if u2 != "":
				return "\nDisplayName  UserPrincipalName              AccountEnabled\n-----------  -----------------              --------------\n%-12s %s@kanzlei-berg.de  %s" % [u2, u2, "False" if u2 == "p.hahn" else "True"]
			return null
		"set-mguserlicense":
			var u := _user(al)
			if u == "":
				return "Set-MgUserLicense : [Request_ResourceNotFound] : Resource does not exist."
			var ia := al.find("-addlicenses")
			var ir := al.find("-removelicenses")
			var teil_add := ""
			var teil_rem := ""
			if ia >= 0:
				teil_add = al.substr(ia, (ir - ia) if ir > ia else -1)
			if ir >= 0:
				teil_rem = al.substr(ir, (ia - ir) if ia > ir else -1)
			if ia < 0 or ir < 0:
				return "Set-MgUserLicense : Cannot bind parameter. Es müssen -AddLicenses und -RemoveLicenses angegeben werden (leer: @())."
			var add := _sku_aus(teil_add)
			var rem := _sku_aus(teil_rem)
			for s in add:
				if not s in lic[u] and belegt(s) >= SKU[s][2]:
					return "Set-MgUserLicense : License assignment failed because there are no available licenses for %s.\nStatus: 400 (BadRequest)" % SKU[s][1]
			for s in rem:
				if s in lic[u]:
					lic[u].erase(s)
					log_event("Set-MgUserLicense %s: %s entfernt" % [u, SKU[s][1]])
					if u == "t.kaiser" and s == "STANDARD" and not kaiser_entzogen:
						kaiser_entzogen = true
						malus.append([-10, "Lizenz einem aktiven Anwalt entzogen: Herr Kaiser kann nicht mehr arbeiten."])
			for s in add:
				if not s in lic[u]:
					lic[u].append(s)
					log_event("Set-MgUserLicense %s: %s zugewiesen" % [u, SKU[s][1]])
			test_ok = false
			return "\nDisplayName  Id                                   UserPrincipalName\n-----------  --                                   -----------------\n%-12s 4e1a…  %s@kanzlei-berg.de" % [u, u]
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Herrn Berger Word neu starten und anmelden lassen", word_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func word_test() -> void:
	Game.add_time(90, "fragen")
	if "STANDARD" in lic["j.berger"] or "PREMIUM" in lic["j.berger"]:
		last_line = "„Produkt aktiviert – Wolke 365 Standard“. Speichern geht." + (" Aber Herr Kaiser ruft gerade an: Bei ihm steht jetzt „nicht lizenziert“!" if kaiser_entzogen else "")
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Word bei j.berger aktiviert")
	else:
		last_line = "Wieder „Nicht lizenziertes Produkt“."
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Offboarding: Lizenzen entfernen)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Verstehe, das gesperrte Konto von Herrn Hahn hat die ganze Zeit eine Lizenz belegt. Beim nächsten Austritt nehmen wir die Lizenz gleich mit raus."
	log_event("Büroleitung informiert (Lizenzen beim Offboarding, Vorlage)")
	talk_customer()


func _behoben() -> bool:
	return lic["j.berger"] == ["STANDARD"] and not "STANDARD" in lic["p.hahn"] and not kaiser_entzogen


func _ursache_bekannt() -> bool:
	return befund_user and befund_sku and befund_frei


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-MgGraph -Scopes User.ReadWrite.All"
	if not befund_user:
		return "powershell Get-MgUserLicenseDetail -UserId j.berger@kanzlei-berg.de"
	if not befund_sku:
		return "powershell Get-MgSubscribedSku (freie Lizenzen?)"
	if not befund_frei:
		return "Gesperrte Konten mit Lizenz: Get-MgUser -Filter \"accountEnabled eq false\" -Property DisplayName,AssignedLicenses"
	if not _behoben():
		return "Set-MgUserLicense: Standard von p.hahn entfernen, j.berger Standard hinzu und Basic weg"
	if not test_ok:
		return "Herrn Berger Word starten lassen (Gespräch)."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_sku:
		return "Welche Lizenz hat Herr Berger, und wie viele Standard-Lizenzen sind noch frei?"
	if not befund_frei:
		return "Gesperrte Konten behalten ihre Lizenz, bis man sie entfernt."
	return "Set-MgUserLicense braucht immer beide Parameter: -AddLicenses @{SkuId=\"…\"} und -RemoveLicenses @(\"…\")."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"kaiser":
			return kaiser_entzogen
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
	var bronze: bool = ("STANDARD" in lic["j.berger"] or "PREMIUM" in lic["j.berger"]) and not kaiser_entzogen
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Herr Berger hat eine Lizenz mit Desktop-Apps (ohne sie einem Kollegen wegzunehmen)"],
		[_behoben(), "Standard von p.hahn freigegeben, j.berger nur Standard (Basic entfernt)"],
		[test_ok, "Funktionstest: Word aktiviert, Speichern geht"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Lizenz, Belegung und gesperrtes Konto belegt"],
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
	var s := "Fragen: was sieht Herr Berger, wie wurde das Konto angelegt (Vorlage Aushilfe), wer ist ausgeschieden (p.hahn). Keine Lizenz nachkaufen. "
	s += "Admin-PC, cmd: powershell Connect-MgGraph; Get-MgUserLicenseDetail -UserId j.berger@… – Basic; Get-MgSubscribedSku – Standard 12/12; Get-MgUser -Filter \"accountEnabled eq false\" – p.hahn mit Standard. "
	s += "Set-MgUserLicense -UserId p.hahn@… -AddLicenses @() -RemoveLicenses @(\"<Standard>\"); Set-MgUserLicense -UserId j.berger@… -AddLicenses @{SkuId=\"<Standard>\"} -RemoveLicenses @(\"<Basic>\"). "
	s += "Herr Berger startet Word: aktiviert. Ticket, Herrn Brückner informieren."
	return s
