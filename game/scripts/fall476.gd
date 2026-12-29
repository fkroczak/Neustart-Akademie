class_name Fall476
extends FallAdmin
## Auftrag 4.76: „Neuer Buchhaltungs-PC sperrt sich nicht von selbst“ – Der neue PC BUCH-02 ist in die Domäne
## aufgenommen, liegt aber im Standardcontainer CN=Computers. Dort lässt sich kein GPO verknüpfen; das GPO
## „Arbeitsplatz-Standard“ (Computerkonfiguration: Inaktivitätsgrenze 600 s) an OU=Arbeitsplätze erreicht ihn nicht.
## Methode: `gpresult /s BUCH-02 /scope computer /r` (Standort CN=Computers, nur Default Domain Policy),
## `powershell Get-ADComputer BUCH-02`, `Get-GPInheritance -Target "OU=Arbeitsplätze,…"`, `Get-ADComputer BUCH-02 |
## Move-ADObject -TargetPath "OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local"`, `Invoke-GPUpdate -Computer BUCH-02
## -Force`, gpresult erneut; Test im Gespräch (zehn Minuten nicht am PC). Gold zusätzlich `redircmp "OU=Arbeitsplätze,…"`
## (neue Computer landen künftig dort). Fallen: GPO an der Domäne verknüpfen (Bronze, −10), New-GPLink auf CN=Computers
## (geht nicht). Fangfrage: Sperre lokal am PC einstellen. Fehlerbild: adm-computer-container.

const OU_AP := "ou=arbeitsplätze,ou=computer,dc=kanzlei-berg,dc=local"
const DN_ALT := "CN=BUCH-02,CN=Computers,DC=kanzlei-berg,DC=local"
const DN_NEU := "CN=BUCH-02,OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local"

const FRAGEN_476 := [
	{"id": "was", "frage": "Was ist an dem neuen PC anders als an den anderen?",
		"antwort": "Frau Hahn geht zur Kaffeeküche, und der Bildschirm bleibt offen – mit allen Mandantenkonten. Bei den alten PCs sperrt sich das nach zehn Minuten.",
		"notiz": "BUCH-02 sperrt nicht nach 10 min, alte PCs schon."},
	{"id": "wie", "frage": "Wie kam der PC in die Domäne?",
		"antwort": "Den hat Ihr Kollege letzte Woche aufgesetzt und in die Domäne genommen. Seitdem steht er bei Frau Hahn.",
		"notiz": "Beitritt letzte Woche, ohne Angabe einer OU."},
	{"id": "weitere", "frage": "Kommen bald noch weitere neue PCs?",
		"antwort": "Im Januar zwei für die neuen Azubis. Bei denen soll das bitte gleich richtig sein.",
		"notiz": "Weitere PCs im Januar: Standardcontainer umleiten."},
	# Fangfrage
	{"id": "lokal", "falle": true, "frage": "Ich stelle die Sperre einfach direkt an dem PC ein.",
		"antwort": "Und wenn Frau Hahn das wieder ausstellt? Bei den anderen kommt das doch zentral.",
		"notiz": "Falle: lokal statt über die Richtlinie."},
]

const ZEILEN_476 := [
	{"id": "fa", "text": "Auftrag: BUCH-02 sperrt sich nicht nach 10 Minuten wie die übrigen Arbeitsplätze"},
	{"id": "befund", "text": "Befund: BUCH-02 liegt im Container CN=Computers, GPO „Arbeitsplatz-Standard“ greift dort nicht"},
	{"id": "lokal", "text": "Bildschirmsperre lokal an BUCH-02 eingestellt"},
	{"id": "inst", "text": "BUCH-02 in OU Arbeitsplätze verschoben, Richtlinie angewendet"},
	{"id": "test1", "text": "Test: gpresult zeigt „Arbeitsplatz-Standard“, BUCH-02 sperrt nach 10 Minuten"},
	{"id": "kunde", "text": "Herr Brückner informiert: neue PCs bekommen die Richtlinien jetzt automatisch"},
]

var ou := "computers"
var link_dom := false
var angewendet := false
var redir := false
var befund_rsop := false
var befund_ort := false
var befund_gpo := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Der neue PC in der Buchhaltung sperrt sich nicht von selbst, alle anderen schon. Das darf nicht sein."


func auftrag_id() -> String:
	return "4.76"


func titel() -> String:
	return "Auftrag 4.76: „Neuer Buchhaltungs-PC sperrt sich nicht von selbst“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_476


func ticket_zeilen() -> Array:
	return ZEILEN_476


func ticket_nr() -> String:
	return "#20261225-476"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


## Sperrt sich BUCH-02 nach 10 Minuten?
func sperrt() -> bool:
	return angewendet and (ou == "ap" or link_dom)


func _dn() -> String:
	return DN_NEU if ou == "ap" else DN_ALT


func _ou_ap(al: String) -> bool:
	return OU_AP in al or OU_AP.replace("ä", "ae") in al


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	if p == "redircmp":
		if not _ou_ap(al):
			return "Fehler: Ungültiger DN. Beispiel: redircmp \"OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\""
		Game.add_time(8, "netz")
		redir = true
		log_event("redircmp auf OU Arbeitsplätze")
		return "Die Umleitung war erfolgreich."
	if p == "gpresult":
		if not "buch-02" in al:
			return null
		Game.add_time(10, "netz")
		if not befund_rsop:
			befund_rsop = true
			log_event("gpresult BUCH-02: Standort %s" % ou)
		var g := "Default Domain Policy"
		if sperrt():
			g += "\n        Arbeitsplatz-Standard"
		var ort := "OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local" if ou == "ap" else "CN=Computers,DC=kanzlei-berg,DC=local"
		return "\nRSOP-Daten für KANZLEI\\BUCH-02 (Computer)\n    Standort: %s\n    Zuletzt angewendet: %s\n\n    Angewendete Gruppenrichtlinienobjekte\n    -------------------------------------\n        %s" % [ort, "gerade eben" if angewendet else "heute 07:48", g]
	if p != "powershell" or args.is_empty():
		return null
	var cmdlet := str(args[0]).to_lower()
	Game.add_time(8, "netz")
	if cmdlet == "get-adcomputer" and "move-adobject" in al:
		if not "-targetpath" in al:
			return "Move-ADObject : -TargetPath angeben."
		if "cn=computers" in al.substr(al.find("-targetpath")):
			return "Move-ADObject : Das Objekt liegt bereits dort."
		if not _ou_ap(al):
			return "Move-ADObject : Zielcontainer nicht gefunden. Beispiel: -TargetPath \"OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\""
		ou = "ap"
		angewendet = false
		test_ok = false
		log_event("BUCH-02 nach OU Arbeitsplätze verschoben")
		return ""
	if cmdlet == "get-adcomputer":
		if "buch-02" in al:
			befund_ort = true
			log_event("Get-ADComputer BUCH-02: %s" % _dn())
			return "\nDistinguishedName : %s\nDNSHostName       : BUCH-02.kanzlei-berg.local\nEnabled           : True\nName              : BUCH-02" % _dn()
		return "\nName         DistinguishedName\n----         -----------------\nEMPFANG-01   CN=EMPFANG-01,OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\nBUCH-01      CN=BUCH-01,OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\nBUCH-02      %s\nADMIN-PC     CN=ADMIN-PC,OU=Admin,OU=Computer,DC=kanzlei-berg,DC=local" % _dn()
	if cmdlet == "move-adobject":
		if not "buch-02" in al:
			return "Move-ADObject : -Identity \"CN=BUCH-02,CN=Computers,DC=kanzlei-berg,DC=local\" angeben."
		if not _ou_ap(al):
			return "Move-ADObject : -TargetPath \"OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\" angeben."
		if ou == "ap":
			return "Move-ADObject : Das Objekt liegt bereits dort."
		ou = "ap"
		angewendet = false
		test_ok = false
		log_event("BUCH-02 nach OU Arbeitsplätze verschoben")
		return ""
	if cmdlet == "get-gpinheritance":
		befund_gpo = true
		if "cn=computers" in al:
			return "Get-GPInheritance : CN=Computers ist ein Container, keine Organisationseinheit. Hier können keine GPOs verknüpft werden."
		return "\nName                  : Arbeitsplätze\nContainerType         : OU\nGpoLinks              : {Arbeitsplatz-Standard, USB-Speicher sperren}\nInheritedGpoLinks     : {Arbeitsplatz-Standard, USB-Speicher sperren, Default Domain Policy}"
	if cmdlet == "get-gpo":
		befund_gpo = true
		return "\nDisplayName              GpoStatus\n-----------              ---------\nDefault Domain Policy    AllSettingsEnabled\nArbeitsplatz-Standard    AllSettingsEnabled\nUSB-Speicher sperren     AllSettingsEnabled\nLaufwerk G:              AllSettingsEnabled"
	if cmdlet == "new-gplink":
		if "cn=computers" in al:
			return "New-GPLink : Der Container CN=Computers ist keine Organisationseinheit. GPOs lassen sich nur an Domäne, Standort oder OU verknüpfen."
		if "-target dc=kanzlei-berg,dc=local" in al:
			if not link_dom:
				link_dom = true
				angewendet = false
				malus.append([-10, "Arbeitsplatz-Standard an der Domäne verknüpft – gilt jetzt auch für Server und Admin-PC."])
				log_event("New-GPLink an der Domäne (Falle)")
			return "\nDisplayName : Arbeitsplatz-Standard\nEnabled     : True\nTarget      : DC=kanzlei-berg,DC=local"
		return "New-GPLink : Das GPO ist an diesem Ziel bereits verknüpft."
	if cmdlet == "invoke-gpupdate":
		if not "buch-02" in al:
			return "Invoke-GPUpdate : -Computer BUCH-02 angeben."
		Game.add_time(20, "netz")
		angewendet = true
		test_ok = false
		log_event("Invoke-GPUpdate BUCH-02")
		return "Die Aktualisierung der Gruppenrichtlinie auf BUCH-02 wurde angefordert (Computer und Benutzer)."
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Hahn bitten, BUCH-02 zehn Minuten nicht zu benutzen", sperr_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func sperr_test() -> void:
	Game.add_time(630, "sicht")
	if sperrt():
		last_line = "Nach zehn Minuten: „BUCH-02 ist gesperrt. Strg+Alt+Entf zum Entsperren.“ So soll es sein."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Test: BUCH-02 sperrt nach 10 min")
	else:
		last_line = "Zehn Minuten vorbei – der Bildschirm ist immer noch offen."
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Richtlinien für neue PCs)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Gut, dann bekommen die Azubi-PCs im Januar das automatisch. Danke."
	log_event("Büroleitung informiert (Computer-OU)")
	talk_customer()


func _behoben() -> bool:
	return ou == "ap" and not link_dom and angewendet


func _ursache_bekannt() -> bool:
	return befund_rsop and befund_ort and befund_gpo


func admin_ziel() -> String:
	if not befund_rsop:
		return "cmd: gpresult /s BUCH-02 /scope computer /r"
	if not befund_ort:
		return "powershell Get-ADComputer BUCH-02"
	if ou != "ap":
		return "powershell Get-ADComputer BUCH-02 | Move-ADObject -TargetPath \"OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\""
	if not angewendet:
		return "powershell Invoke-GPUpdate -Computer BUCH-02 -Force"
	if not test_ok:
		return "Gespräch: Sperrtest an BUCH-02"
	if not redir:
		return "Für neue PCs: redircmp \"OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\""
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if ou != "ap":
		return "Wo liegt BUCH-02 im Verzeichnis? Am Standardcontainer CN=Computers kann man keine GPOs verknüpfen."
	return "Neue Computer landen ohne Angabe im Container CN=Computers. redircmp ändert das Ziel."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"lokal":
			return false
		"inst":
			return _behoben()
		"test1":
			return test_ok and befund_rsop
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
	var bronze: bool = sperrt()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and redir and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "BUCH-02 sperrt nach 10 Minuten"],
		[_behoben(), "BUCH-02 in OU Arbeitsplätze, kein GPO an der Domäne"],
		[test_ok, "Funktionstest: Sperre nach 10 Minuten"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Standort mit gpresult und Get-ADComputer belegt, GPO-Verknüpfung geprüft"],
		[redir, "Neue Computer per redircmp in OU Arbeitsplätze"],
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
	var s := "Fragen: was ist anders (keine Sperre), wie kam er in die Domäne (ohne OU), weitere PCs (Januar). Nicht lokal einstellen. "
	s += "cmd: gpresult /s BUCH-02 /scope computer /r (Standort CN=Computers), powershell Get-ADComputer BUCH-02, Get-GPInheritance an OU Arbeitsplätze. "
	s += "Get-ADComputer BUCH-02 | Move-ADObject -TargetPath \"OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\", Invoke-GPUpdate -Computer BUCH-02 -Force, gpresult erneut. "
	s += "redircmp \"OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\" für künftige PCs. Nicht an der Domäne verknüpfen. Sperrtest, Ticket, Herrn Brückner informieren."
	return s
