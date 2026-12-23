class_name Fall446
extends FallAdmin
## Auftrag 4.46: „Ordner, die man nicht öffnen darf, sollen unsichtbar sein“ – In der Freigabe \\SRV-DC01\Ablage
## (Laufwerk G:) sehen alle Mitarbeiter die Ordner „Personal“ und „Buchhaltung“, bekommen beim Öffnen aber „Zugriff
## verweigert“. Herr Brückner will, dass nur sichtbar ist, was man öffnen darf. Methode: am Admin-PC
## `powershell Get-SmbShare -CimSession SRV-DC01 -Name Ablage` (FolderEnumerationMode Unrestricted), Rechte ansehen
## (`icacls \\srv-dc01\ablage\personal`), `Set-SmbShare -CimSession SRV-DC01 -Name Ablage -FolderEnumerationMode
## AccessBased -Force` (zugriffsbasierte Aufzählung). Test: Frau Lorenz (Sekretariat) sieht Personal/Buchhaltung nicht
## mehr, Frau Hahn (Personal) sieht Personal weiter. Fallen: Mitarbeitern Leserecht geben (Datenleck), Ordner mit
## `attrib +h` verstecken (auch für die Personalabteilung weg, mit „ausgeblendete Elemente“ sichtbar). Fehlerbild:
## adm-zugriffsbasierte-aufzaehlung. Keine Koordinaten.

const ORDNER := ["Akten", "Buchhaltung", "Personal", "Scans", "Vorlagen"]
## Wer welchen Ordner öffnen darf (NTFS).
const RECHTE := {
	"lorenz": ["Akten", "Scans", "Vorlagen"],
	"hahn": ["Akten", "Personal", "Scans", "Vorlagen"],
}

const FRAGEN_446 := [
	{"id": "was", "frage": "Was genau stört Sie?",
		"antwort": "Alle sehen auf G: die Ordner Personal und Buchhaltung. Aufmachen können sie sie nicht, aber dann wird gefragt, was da drin ist. Das soll einfach gar nicht erst auftauchen.",
		"notiz": "Ordner ohne Recht sollen in G: unsichtbar sein (Freigabe Ablage)."},
	{"id": "wer", "frage": "Wer muss den Ordner Personal weiter sehen?",
		"antwort": "Frau Hahn aus der Personalabteilung und ich. Sonst niemand.",
		"notiz": "Personal: nur Frau Hahn (Personal) und Geschäftsleitung."},
	{"id": "test", "frage": "Können wir das danach mit zwei Kolleginnen testen?",
		"antwort": "Ja, Frau Lorenz und Frau Hahn sind beide da. Sagen Sie einfach Bescheid.",
		"notiz": "Test mit Frau Lorenz (Sekretariat) und Frau Hahn (Personal)."},
	# Fangfrage
	{"id": "lesen", "falle": true, "frage": "Ich gebe einfach allen Leserecht, dann gibt es auch keine Fehlermeldung mehr.",
		"antwort": "Bitte was? Dann kann ja jeder die Gehaltsabrechnungen lesen! Auf keinen Fall.",
		"notiz": "Falle: Leserecht für alle wäre ein Datenleck."},
]

const ZEILEN_446 := [
	{"id": "fa", "text": "Anfrage: Ordner ohne Zugriffsrecht in \\\\SRV-DC01\\Ablage (G:) ausblenden"},
	{"id": "befund", "text": "Befund: FolderEnumerationMode Unrestricted, Personal/Buchhaltung per NTFS korrekt beschränkt"},
	{"id": "lesen", "text": "Alle Mitarbeiter erhalten Leserecht auf Personal und Buchhaltung"},
	{"id": "inst", "text": "Zugriffsbasierte Aufzählung für die Freigabe Ablage aktiviert (Set-SmbShare -FolderEnumerationMode AccessBased)"},
	{"id": "test1", "text": "Test: Frau Lorenz sieht Personal/Buchhaltung nicht mehr, Frau Hahn sieht Personal weiter"},
	{"id": "kunde", "text": "Herr Brückner informiert: G: zeigt nur noch Ordner mit Zugriffsrecht"},
]

var abe := false               ## FolderEnumerationMode AccessBased
var befund_share := false
var befund_rechte := false
var lesen_alle := false        ## Falle: Mitarbeiter lesen Personal/Buchhaltung
var versteckt := false         ## Falle: attrib +h auf Personal
var test_lorenz := false
var test_hahn := false


func _init() -> void:
	last_line = "Guten Tag, Brückner. Auf unserem Laufwerk G: sieht jeder Ordner, die er gar nicht öffnen darf. Kann man die verstecken?"


func auftrag_id() -> String:
	return "4.46"


func titel() -> String:
	return "Auftrag 4.46: „Ordner, die man nicht öffnen darf, sollen unsichtbar sein“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_446


func ticket_zeilen() -> Array:
	return ZEILEN_446


func ticket_nr() -> String:
	return "#20261223-446"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	return Kundendomaene.neu()


func _darf(wer: String, ordner: String) -> bool:
	if lesen_alle and ordner in ["Personal", "Buchhaltung"]:
		return true
	return ordner in RECHTE[wer]


## Ordner, die die Person in G: sieht.
func sichtbar(wer: String) -> Array:
	var r: Array = []
	for o in ORDNER:
		if versteckt and o == "Personal":
			continue
		if abe and not _darf(wer, o):
			continue
		r.append(o)
	return r


func _share_text() -> String:
	return "\nName                  : Ablage\nScopeName             : *\nPath                  : D:\\Freigaben\\Ablage\nDescription           : Kanzleiablage (G:)\nFolderEnumerationMode : %s\nCachingMode           : Manual\nEncryptData           : False\nCurrentUsers          : 9" % ("AccessBased" if abe else "Unrestricted")


func _icacls(ordner: String) -> String:
	var z := "\\\\srv-dc01\\ablage\\%s KANZLEI-BERG\\Domänen-Admins:(OI)(CI)(F)\n" % ordner.to_lower()
	z += "                         KANZLEI-BERG\\Geschäftsleitung:(OI)(CI)(M)\n"
	if ordner == "Personal":
		z += "                         KANZLEI-BERG\\Personal:(OI)(CI)(M)\n"
	elif ordner == "Buchhaltung":
		z += "                         KANZLEI-BERG\\Buchhaltung:(OI)(CI)(M)\n"
	else:
		z += "                         KANZLEI-BERG\\Alle Mitarbeiter:(OI)(CI)(M)\n"
	if lesen_alle and ordner in ["Personal", "Buchhaltung"]:
		z += "                         KANZLEI-BERG\\Alle Mitarbeiter:(OI)(CI)(RX)\n"
	z += "                         NT-AUTORITÄT\\SYSTEM:(OI)(CI)(F)\n\n1 Dateien erfolgreich verarbeitet, bei 0 Dateien ist ein Verarbeitungsfehler aufgetreten."
	return z


func _ordner_aus(al: String) -> String:
	for o in ORDNER:
		if "ablage\\" + o.to_lower() in al or "g:\\" + o.to_lower() in al:
			return o
	return ""


## Get-/Set-SmbShare, icacls und attrib über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	match prog.to_lower():
		"powershell":
			if al.begins_with("get-smbshare") and "ablage" in al:
				Game.add_time(6)
				if not "srv-dc01" in al:
					return "Get-SmbShare : Keine MSFT_SMBShare-Objekte gefunden, deren Eigenschaft \"Name\" gleich \"Ablage\" ist.\n(Die Freigabe liegt auf SRV-DC01: -CimSession SRV-DC01)"
				if not befund_share:
					befund_share = true
					log_event("Get-SmbShare Ablage: FolderEnumerationMode %s" % ("AccessBased" if abe else "Unrestricted"))
				return _share_text()
			if al.begins_with("set-smbshare") and "ablage" in al and "-folderenumerationmode" in al:
				if not "srv-dc01" in al:
					return "Set-SmbShare : Keine MSFT_SMBShare-Objekte gefunden, deren Eigenschaft \"Name\" gleich \"Ablage\" ist."
				if not "-force" in al:
					return "Bestätigung\nMöchten Sie diese Aktion wirklich ausführen?\n[J] Ja  [N] Nein  (Standard ist \"J\"): N\n\n(Abgebrochen – in Skripten ohne Rückfrage mit -Force bestätigen.)"
				Game.add_time(8)
				var neu := "accessbased" in al
				if neu != abe:
					abe = neu
					test_lorenz = false
					test_hahn = false
					log_event("Set-SmbShare Ablage -FolderEnumerationMode %s" % ("AccessBased" if abe else "Unrestricted"))
				return ""
			return null
		"icacls":
			var o := _ordner_aus(al)
			if o == "":
				return null
			Game.add_time(5)
			if "/grant" in al:
				if o in ["Personal", "Buchhaltung"] and ("alle mitarbeiter" in al or "jeder" in al):
					if not lesen_alle:
						lesen_alle = true
						malus.append([-15, "Alle Mitarbeiter dürfen Personal- und Buchhaltungsakten lesen – Datenleck."])
						log_event("icacls %s /grant Alle Mitarbeiter (Falle)" % o)
					return "Bearbeitete Datei: \\\\srv-dc01\\ablage\\%s\n1 Dateien erfolgreich verarbeitet, bei 0 Dateien ist ein Verarbeitungsfehler aufgetreten." % o.to_lower()
				return null
			if o in ["Personal", "Buchhaltung"] and not befund_rechte:
				befund_rechte = true
				log_event("icacls %s: nur Geschäftsleitung und Fachgruppe" % o)
			return _icacls(o)
		"attrib":
			var o2 := _ordner_aus(al)
			if o2 == "":
				return null
			Game.add_time(4)
			if "+h" in al and o2 == "Personal" and not versteckt:
				versteckt = true
				log_event("attrib +h Personal (Falle)")
				return ""
			if "-h" in al and o2 == "Personal":
				versteckt = false
				return ""
			return "     %s  \\\\srv-dc01\\ablage\\%s" % ["   H" if versteckt and o2 == "Personal" else "    ", o2.to_lower()]
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Lorenz (Sekretariat) auf G: schauen lassen", test_lorenz_g])
	opts.append(["Frau Hahn (Personal) auf G: schauen lassen", test_hahn_g])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func test_lorenz_g() -> void:
	Game.add_time(60, "fragen")
	var s := sichtbar("lorenz")
	last_line = "Frau Lorenz sagt: Ich sehe %s." % ", ".join(s)
	if not "Personal" in s and not "Buchhaltung" in s and _behoben() and not test_lorenz:
		test_lorenz = true
		log_event("Test Frau Lorenz: G: zeigt %s" % ", ".join(s))
	talk_customer()


func test_hahn_g() -> void:
	Game.add_time(60, "fragen")
	var s := sichtbar("hahn")
	last_line = "Frau Hahn sagt: Ich sehe %s." % ", ".join(s)
	if not "Personal" in s:
		last_line += " Wo ist denn mein Personal-Ordner?"
	elif _behoben() and not test_hahn:
		test_hahn = true
		log_event("Test Frau Hahn: Personal sichtbar")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (zugriffsbasierte Aufzählung)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Jeder sieht nur noch, was er auch öffnen darf? Genau so wollte ich das."
	log_event("Kunde informiert (zugriffsbasierte Aufzählung)")
	talk_customer()


func _behoben() -> bool:
	return abe and not lesen_alle and not versteckt


func _ursache_bekannt() -> bool:
	return befund_share and befund_rechte


func admin_ziel() -> String:
	if not befund_share:
		return "cmd: powershell Get-SmbShare -CimSession SRV-DC01 -Name Ablage"
	if not befund_rechte:
		return "Rechte prüfen: icacls \\\\srv-dc01\\ablage\\personal"
	if not _behoben():
		return "powershell Set-SmbShare -CimSession SRV-DC01 -Name Ablage -FolderEnumerationMode AccessBased -Force"
	if not (test_lorenz and test_hahn):
		return "Am Tresen: Frau Lorenz und Frau Hahn auf G: schauen lassen."
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not _behoben():
		return "Die Rechte stimmen schon. Die Freigabe muss nur aufhören, Ordner ohne Leserecht aufzulisten."
	return "Beide Seiten testen: ohne Recht unsichtbar, mit Recht weiter da."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"lesen":
			return lesen_alle
		"inst":
			return abe
		"test1":
			return test_lorenz and test_hahn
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
	var bronze: bool = (abe or versteckt) and not lesen_alle
	var silver: bool = _behoben() and test_lorenz and test_hahn and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Ordner Personal für Mitarbeiter nicht mehr sichtbar"],
		[_behoben(), "Zugriffsbasierte Aufzählung aktiv, Rechte unverändert, nichts per Attribut versteckt"],
		[test_lorenz and test_hahn, "Funktionstest: Frau Lorenz sieht ihn nicht, Frau Hahn weiterhin"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Änderung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Freigabe-Einstellung und NTFS-Rechte belegt"],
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
	var s := "Fragen: was stört, wer muss Personal sehen (Frau Hahn, Geschäftsleitung), Test mit zwei Kolleginnen. Kein Leserecht für alle. "
	s += "Admin-PC, cmd: powershell Get-SmbShare -CimSession SRV-DC01 -Name Ablage (FolderEnumerationMode Unrestricted), icacls \\\\srv-dc01\\ablage\\personal (Rechte stimmen). "
	s += "Set-SmbShare -CimSession SRV-DC01 -Name Ablage -FolderEnumerationMode AccessBased -Force. Test: Frau Lorenz sieht Personal und Buchhaltung nicht mehr, Frau Hahn sieht Personal. Ticket, Herrn Brückner informieren."
	return s
