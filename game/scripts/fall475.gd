class_name Fall475
extends FallAdmin
## Auftrag 4.75: „Datenschutz: An den Arbeitsplätzen keine USB-Sticks mehr“ – Der Datenschutzbeauftragte der Kanzlei
## verlangt, dass an den Arbeitsplatz-PCs keine Wechseldatenträger mehr benutzt werden. Der Admin-PC (OU Admin) muss für
## Treiber-Sticks weiter USB-Speicher lesen können.
## Methode: `powershell Get-ADOrganizationalUnit -Filter * | Select DistinguishedName` (OU=Arbeitsplätze und OU=Admin unter
## OU=Computer), `Get-GPO -All`, `New-GPO -Name "USB-Speicher sperren"`, `Set-GPRegistryValue -Name … -Key
## "HKLM\Software\Policies\Microsoft\Windows\RemovableStorageDevices" -ValueName Deny_All -Type DWord -Value 1`
## (Computerrichtlinie; HKCU wirkt in einer Computer-OU nicht), `New-GPLink -Name … -Target "OU=Arbeitsplätze,OU=Computer,
## DC=kanzlei-berg,DC=local"`, `Invoke-GPUpdate -Computer EMPFANG-01 -Force`, `gpresult /s EMPFANG-01 /scope computer /r`;
## Test im Gespräch (Stick am Empfang gesperrt, Admin-PC liest). Fallen: Verknüpfung an der Domäne (Admin-PC und Server
## gesperrt, Bronze, −10), Default Domain Policy bearbeiten (−10). Fangfrage: USB-Ports im BIOS abschalten (Tastaturen).
## Fehlerbild: adm-gpo-usb.

const GPO := "usb-speicher sperren"
const OU_AP := "ou=arbeitsplätze,ou=computer,dc=kanzlei-berg,dc=local"
const KEY := "hklm\\software\\policies\\microsoft\\windows\\removablestoragedevices"

const FRAGEN_475 := [
	{"id": "was", "frage": "Was genau verlangt der Datenschutzbeauftragte?",
		"antwort": "Keine USB-Sticks und externen Platten mehr an den Arbeitsplätzen. Tastatur, Maus und Headset müssen natürlich gehen.",
		"notiz": "Nur Wechseldatenträger sperren, andere USB-Geräte nicht."},
	{"id": "ausnahme", "frage": "Gibt es Ausnahmen?",
		"antwort": "Ihr Systemhaus braucht am Admin-PC Sticks für Treiber. Und an den Server will ich da sowieso nicht ran.",
		"notiz": "Admin-PC (OU Admin) und Server ausnehmen."},
	{"id": "wann", "frage": "Ab wann soll es gelten?",
		"antwort": "Am besten sofort. Frau Lorenz am Empfang hat gerade einen Stick von einem Mandanten bekommen – genau das wollen wir nicht mehr.",
		"notiz": "Sofort, Test am Empfang (EMPFANG-01)."},
	# Fangfrage
	{"id": "bios", "falle": true, "frage": "Am einfachsten schalte ich in jedem PC die USB-Ports im BIOS ab.",
		"antwort": "Und dann gehen Tastatur und Maus nicht mehr? Und Sie laufen durch alle Räume?",
		"notiz": "Falle: sperrt alles, nicht zentral."},
]

const ZEILEN_475 := [
	{"id": "fa", "text": "Auftrag: Wechseldatenträger an den Arbeitsplatz-PCs sperren, Admin-PC ausgenommen"},
	{"id": "befund", "text": "Befund: Computer liegen in OU Arbeitsplätze bzw. OU Admin, bisher keine Richtlinie für Wechseldatenträger"},
	{"id": "ddp", "text": "Sperre in der Default Domain Policy eingetragen"},
	{"id": "inst", "text": "GPO „USB-Speicher sperren“ (Deny_All, Computer) an OU Arbeitsplätze verknüpft, an EMPFANG-01 angewendet"},
	{"id": "test1", "text": "Test: Stick am Empfang „Zugriff verweigert“, Admin-PC liest den Treiber-Stick"},
	{"id": "kunde", "text": "Herr Brückner informiert: gilt an allen Arbeitsplätzen spätestens nach dem nächsten Neustart"},
]

var gpo_da := false
var wert_hklm := false
var wert_hkcu := false
var link := ""
var ddp := false
var angewendet := false
var befund_ou := false
var befund_gpo := false
var befund_rsop := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Unser Datenschutzbeauftragter will, dass an den Arbeitsplätzen keine USB-Sticks mehr gehen. Machen Sie das?"


func auftrag_id() -> String:
	return "4.75"


func titel() -> String:
	return "Auftrag 4.75: „Datenschutz: An den Arbeitsplätzen keine USB-Sticks mehr“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_475


func ticket_zeilen() -> Array:
	return ZEILEN_475


func ticket_nr() -> String:
	return "#20261225-475"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


## Ist USB-Speicher am Empfangs-PC gesperrt?
func empfang_gesperrt() -> bool:
	if ddp and angewendet:
		return true
	return gpo_da and wert_hklm and link != "" and angewendet


## Ist USB-Speicher am Admin-PC gesperrt?
func admin_gesperrt() -> bool:
	return (ddp or (gpo_da and wert_hklm and link == "domain")) and angewendet


func _ou_ap(al: String) -> bool:
	return OU_AP in al or OU_AP.replace("ä", "ae") in al


## GroupPolicy- und AD-Cmdlets sowie gpresult über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	if p == "gpresult":
		if not "empfang-01" in al:
			return null
		Game.add_time(10, "netz")
		befund_rsop = true
		var g := "Default Domain Policy"
		if empfang_gesperrt() and not ddp:
			g += "\n        USB-Speicher sperren"
		log_event("gpresult EMPFANG-01 (Computer)")
		return "\nRSOP-Daten für KANZLEI\\EMPFANG-01 (Computer)\n    Standort: OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\n    Zuletzt angewendet: %s\n\n    Angewendete Gruppenrichtlinienobjekte\n    -------------------------------------\n        %s" % ["gerade eben" if angewendet else "heute 07:52", g]
	if p != "powershell" or args.is_empty():
		return null
	var cmdlet := str(args[0]).to_lower()
	Game.add_time(8, "netz")
	if cmdlet == "get-adorganizationalunit":
		befund_ou = true
		log_event("OUs gelesen")
		return "\nDistinguishedName\n-----------------\nOU=Mitarbeiter,DC=kanzlei-berg,DC=local\nOU=Computer,DC=kanzlei-berg,DC=local\nOU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\nOU=Admin,OU=Computer,DC=kanzlei-berg,DC=local\nOU=Domain Controllers,DC=kanzlei-berg,DC=local"
	if cmdlet == "get-adcomputer":
		befund_ou = true
		return "\nName         DistinguishedName\n----         -----------------\nEMPFANG-01   CN=EMPFANG-01,OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\nBUCH-01      CN=BUCH-01,OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\nSEK-01       CN=SEK-01,OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\nADMIN-PC     CN=ADMIN-PC,OU=Admin,OU=Computer,DC=kanzlei-berg,DC=local\nSRV-DC01     CN=SRV-DC01,OU=Domain Controllers,DC=kanzlei-berg,DC=local"
	if cmdlet == "get-gpo":
		befund_gpo = true
		var t := "\nDisplayName              GpoStatus\n-----------              ---------\nDefault Domain Policy    AllSettingsEnabled\nBildschirmsperre         AllSettingsEnabled\nLaufwerk G:              AllSettingsEnabled"
		if gpo_da:
			t += "\nUSB-Speicher sperren     AllSettingsEnabled"
		return t
	if cmdlet == "new-gpo":
		if not GPO in al:
			return "New-GPO : -Name \"USB-Speicher sperren\" angeben."
		if gpo_da:
			return "New-GPO : Ein GPO mit dem Namen \"USB-Speicher sperren\" existiert bereits."
		gpo_da = true
		log_event("New-GPO USB-Speicher sperren")
		return "\nDisplayName      : USB-Speicher sperren\nDomainName       : kanzlei-berg.local\nGpoStatus        : AllSettingsEnabled\nCreationTime     : heute"
	if cmdlet == "set-gpregistryvalue":
		if not "deny_all" in al:
			return "Set-GPRegistryValue : -ValueName Deny_All angeben."
		if "default domain policy" in al:
			if not ddp:
				ddp = true
				angewendet = false
				malus.append([-10, "Sperre in der Default Domain Policy – gilt für alle Rechner, auch Admin-PC und Server."])
				log_event("Default Domain Policy geändert (Falle)")
			return "\nDisplayName : Default Domain Policy\n(Eintrag Deny_All gesetzt)"
		if not GPO in al:
			return "Set-GPRegistryValue : Das GPO wurde nicht gefunden. (-Name \"USB-Speicher sperren\")"
		if not gpo_da:
			return "Set-GPRegistryValue : GPO \"USB-Speicher sperren\" existiert nicht. Erst New-GPO."
		if not "removablestoragedevices" in al:
			return "Set-GPRegistryValue : Schlüssel ...\\Policies\\Microsoft\\Windows\\RemovableStorageDevices angeben."
		if "hkcu" in al:
			wert_hkcu = true
			log_event("Deny_All unter HKCU (Benutzerrichtlinie)")
		elif "hklm" in al:
			wert_hklm = true
			angewendet = false
			log_event("Deny_All unter HKLM")
		return "\nDisplayName : USB-Speicher sperren\nKey         : %s\nValueName   : Deny_All\nValue       : 1 (DWord)" % ("HKLM\\Software\\Policies\\Microsoft\\Windows\\RemovableStorageDevices" if wert_hklm else "HKCU\\Software\\Policies\\Microsoft\\Windows\\RemovableStorageDevices")
	if cmdlet == "new-gplink":
		if not GPO in al:
			return "New-GPLink : -Name \"USB-Speicher sperren\" angeben."
		if not gpo_da:
			return "New-GPLink : GPO nicht gefunden."
		if _ou_ap(al):
			link = "ou"
		elif "ou=admin" in al:
			return "New-GPLink : (verknüpft an OU=Admin – das ist genau die Ausnahme. Verknüpfung nicht angelegt.)"
		elif "-target dc=kanzlei-berg,dc=local" in al:
			if link != "domain":
				link = "domain"
				malus.append([-10, "GPO an der Domäne verknüpft – auch Admin-PC und Server sperren USB-Speicher."])
				log_event("New-GPLink an der Domäne (Falle)")
		else:
			return "New-GPLink : -Target ungültig. Beispiel: \"OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\""
		angewendet = false
		log_event("New-GPLink %s" % link)
		return "\nGpoId       : 6f2b0c1e-...\nDisplayName : USB-Speicher sperren\nEnabled     : True\nTarget      : %s" % ("OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local" if link == "ou" else "DC=kanzlei-berg,DC=local")
	if cmdlet == "invoke-gpupdate":
		if not "empfang-01" in al:
			return "Invoke-GPUpdate : -Computer EMPFANG-01 angeben."
		Game.add_time(20, "netz")
		angewendet = true
		test_ok = false
		log_event("Invoke-GPUpdate EMPFANG-01")
		return "Die Aktualisierung der Gruppenrichtlinie auf EMPFANG-01 wurde angefordert (Computer und Benutzer)."
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Lorenz am Empfang einen USB-Stick anstecken lassen, Admin-PC mit Treiber-Stick prüfen", usb_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func usb_test() -> void:
	Game.add_time(90, "sicht")
	var e := "Empfang: „Auf E:\\ kann nicht zugegriffen werden. Zugriff verweigert.“" if empfang_gesperrt() else "Empfang: Der Stick öffnet sich, Frau Lorenz sieht die Mandantendateien."
	var a := "Admin-PC: Treiber-Stick ebenfalls gesperrt!" if admin_gesperrt() else "Admin-PC: Treiber-Stick lesbar."
	last_line = e + " " + a
	if _behoben() and not test_ok:
		test_ok = true
		log_event("USB-Test: Empfang gesperrt, Admin-PC frei")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (gilt nach Neustart überall)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ab dem nächsten Neustart an allen Arbeitsplätzen, Empfang schon jetzt. Das schreibe ich dem Datenschutzbeauftragten so."
	log_event("Büroleitung informiert (USB-Sperre)")
	talk_customer()


func _behoben() -> bool:
	return empfang_gesperrt() and not admin_gesperrt() and not ddp and link == "ou"


func _ursache_bekannt() -> bool:
	return befund_ou and befund_gpo


func admin_ziel() -> String:
	if not befund_ou:
		return "cmd: powershell Get-ADOrganizationalUnit -Filter * | Select DistinguishedName"
	if not gpo_da:
		return "powershell New-GPO -Name \"USB-Speicher sperren\""
	if not wert_hklm:
		return "powershell Set-GPRegistryValue … -Key \"HKLM\\Software\\Policies\\Microsoft\\Windows\\RemovableStorageDevices\" -ValueName Deny_All -Type DWord -Value 1"
	if link == "":
		return "powershell New-GPLink -Name \"USB-Speicher sperren\" -Target \"OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\""
	if not angewendet:
		return "powershell Invoke-GPUpdate -Computer EMPFANG-01 -Force"
	if not test_ok:
		return "Gespräch: USB-Test am Empfang und am Admin-PC"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not wert_hklm:
		return "Die Rechner liegen in einer Computer-OU: Die Sperre gehört in die Computerkonfiguration (HKLM), Deny_All = 1 sperrt alle Wechseldatenträger."
	return "Verknüpfen nur an OU=Arbeitsplätze, dann mit Invoke-GPUpdate sofort am Empfang anwenden und mit gpresult prüfen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"ddp":
			return ddp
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
	var bronze: bool = empfang_gesperrt()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and befund_rsop and asked.has("ausnahme") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "USB-Speicher am Empfang gesperrt"],
		[_behoben(), "Eigenes GPO an OU Arbeitsplätze, Admin-PC frei"],
		[test_ok, "Funktionstest: Stick am Empfang und am Admin-PC"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: OU-Struktur und vorhandene GPOs geprüft"],
		[befund_rsop and asked.has("ausnahme"), "Ausnahme geklärt, Anwendung mit gpresult belegt"],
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
	var s := "Fragen: was genau (nur Wechseldatenträger), Ausnahmen (Admin-PC, Server), ab wann (sofort, Empfang). Nicht im BIOS abschalten. "
	s += "cmd: powershell Get-ADOrganizationalUnit (OU Arbeitsplätze, OU Admin), Get-GPO -All, New-GPO -Name \"USB-Speicher sperren\", "
	s += "Set-GPRegistryValue -Key \"HKLM\\Software\\Policies\\Microsoft\\Windows\\RemovableStorageDevices\" -ValueName Deny_All -Type DWord -Value 1, "
	s += "New-GPLink -Target \"OU=Arbeitsplätze,OU=Computer,DC=kanzlei-berg,DC=local\", Invoke-GPUpdate -Computer EMPFANG-01 -Force, gpresult /s EMPFANG-01 /scope computer /r. "
	s += "Nicht an der Domäne verknüpfen, Default Domain Policy nicht ändern. USB-Test, Ticket, Herrn Brückner informieren."
	return s
