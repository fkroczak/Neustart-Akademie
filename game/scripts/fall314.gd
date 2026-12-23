class_name Fall314
extends FallAdmin
## Auftrag 3.14: „Bestellprogramm startet nicht – DLL fehlt“ – interner Auftrag: Azubi Jonas hat am Werkstatt-PC auf
## Werkbank 2 das Aufräumprogramm „PC TurboPutz“ laufen lassen. Es hat das C++-Laufzeitpaket 2015–2022 (x64)
## als „unbenutzt“ entfernt; der Bestellassistent (64 Bit) meldet „VCRUNTIME140.dll nicht gefunden“. Methode:
## Meldung lesen, Programme und Features (x86 da, x64 fehlt), Setup x64 von der Software-Freigabe
## \\fs01\software (cmd), Programm erneut starten. Fallen: DLL von einer Download-Seite (Fangfrage), nur das
## x86-Paket reparieren, Bestellassistent neu installieren (hilft nicht). Fehlerbild: os-laufzeit-fehlt.
## Koordinaten: Werkstatt-PC auf Werkbank 2.

const SHARE := "\\\\fs01\\software"

const FRAGEN_314 := [
	{"id": "was", "frage": "Was passiert, wenn du den Bestellassistenten startest?",
		"antwort": "Sofort ein Fenster: „VCRUNTIME140.dll nicht gefunden“. Mehr nicht.",
		"notiz": "Fehlende Laufzeitbibliothek VCRUNTIME140.dll (C++-Laufzeitpaket)."},
	{"id": "seit", "frage": "Was hast du vorher am PC gemacht?",
		"antwort": "Der PC war so lahm. Ich hab „PC TurboPutz“ laufen lassen, der hat ganz viel unnötiges Zeug gelöscht.",
		"notiz": "Aufräumprogramm hat „unbenutzte“ Pakete entfernt: Programme und Features prüfen."},
	{"id": "bit", "frage": "Ist der Bestellassistent ein 32- oder 64-Bit-Programm?",
		"antwort": "Steht im Info-Fenster: Version 4.2, 64-Bit.",
		"notiz": "64-Bit-Programm: braucht das x64-Laufzeitpaket."},
	# Fangfrage
	{"id": "dll", "falle": true, "frage": "Ich lade die DLL einfach schnell von einer DLL-Download-Seite.",
		"antwort": "Ist das nicht genau das, wovor uns der Meister immer warnt? Fremde Dateien ins System kopieren?",
		"notiz": "Falle: Einzel-DLLs von Download-Seiten sind eine bekannte Schadsoftware-Quelle. Immer das ganze Paket vom Hersteller."},
]

const ZEILEN_314 := [
	{"id": "fa", "text": "Meldung: Bestellassistent startet nicht, VCRUNTIME140.dll nicht gefunden"},
	{"id": "befund", "text": "Befund: C++-Laufzeitpaket 2015–2022 (x64) fehlt (von „PC TurboPutz“ entfernt), x86 vorhanden"},
	{"id": "neu", "text": "Bestellassistent neu installiert"},
	{"id": "inst", "text": "C++-Laufzeitpaket 2015–2022 (x64) von \\\\fs01\\software installiert"},
	{"id": "test1", "text": "Test: Bestellassistent startet, Warenkorb geladen"},
	{"id": "kunde", "text": "Jonas informiert: keine Aufräumprogramme, „PC TurboPutz“ deinstalliert"},
]

var fehler_gesehen := false
var liste_gelesen := false
var x86_repariert := false
var test_ok := false
var putz_weg := false
var _extra: Array = [
	["C++-Laufzeitpaket 2015–2022 (x86)", "Laufzeit-Konsortium", "14.03.2025", "20,1 MB"],
	["PC TurboPutz 3", "TurboPutz Software", "22.12.2026", "48,0 MB"],
	["Teilekontor Bestellassistent", "Teilekontor", "02.09.2026", "126 MB"],
]


func _init() -> void:
	last_line = "Hi! Der Bestellassistent am PC auf Werkbank 2 geht nicht mehr. Irgendeine DLL fehlt. Der Meister will heute noch bestellen …"


func auftrag_id() -> String:
	return "3.14"


func titel() -> String:
	return "Auftrag 3.14: „Bestellprogramm startet nicht – DLL fehlt“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_314


func ticket_zeilen() -> Array:
	return ZEILEN_314


func ticket_nr() -> String:
	return "#20261223-314"


func kunde() -> Dictionary:
	return {"name": "Jonas", "kuerzel": "JO", "rolle": "Azubi (intern)",
		"info": "Jonas ist Azubi in der Werkstatt. Am PC auf Werkbank 2 startet der Bestellassistent nicht.", "farbe": Color(0.3, 0.45, 0.35)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	pc.laufzeit_x64 = false
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	ad_geoeffnet_flag = true
	var b: Workbench = Game.benches[1]
	pc_on_bench = true
	bench = b
	Game.bench = b
	Game.strip = b.duct
	pc.global_position = b.pc_spot()
	pc.rotation.y = b.global_rotation.y
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	b.duct.sockets[0].try_insert(c13.cable.other(c13))
	b.duct.sockets[1].try_insert(b.cables["mpower"].plug_a)
	pc.port("dp").try_insert(b.cables["dp"].plug_a)
	b.monitor.port_by_type("dp").try_insert(b.cables["dp"].plug_b)
	pc.port("usb2_1").try_insert(b.cables["kbd"].plug_a)
	pc.port("usb2_2").try_insert(b.cables["mouse"].plug_a)
	var patch: Cable = b.spawn_patch(null)
	pc.port("rj45").try_insert(patch.plug_a)
	b.duct.jacks[0].try_insert(patch.plug_b)
	_werkstatt_rangieren()


func _behoben() -> bool:
	return Game.pc.laufzeit_x64


## Programme und Features: Pakete dieses PCs (x64 erst nach der Installation).
func programme_extra() -> Array:
	liste_gelesen = liste_gelesen or not _behoben()
	var l: Array = _extra.duplicate()
	if _behoben():
		l.push_front(["C++-Laufzeitpaket 2015–2022 (x64)", "Laufzeit-Konsortium", "23.12.2026", "25,4 MB"])
	return l


func programm_deinstalliert(name_: String) -> void:
	_extra = _extra.filter(func(p): return p[0] != name_)
	if name_.begins_with("PC TurboPutz") and not putz_weg:
		putz_weg = true
	elif name_.begins_with("C++-Laufzeitpaket") or name_.begins_with("Teilekontor"):
		malus.append([-5, "%s deinstalliert: Das hilft nicht weiter." % name_])


func programm_gestartet(_name: String, ok: bool) -> void:
	if not ok and not fehler_gesehen:
		fehler_gesehen = true
		log_event("Bestellassistent: „VCRUNTIME140.dll nicht gefunden“ (Application Popup 26)")
	if ok and _behoben() and not test_ok:
		test_ok = true
		log_event("Test: Bestellassistent startet")


func laufzeit_installiert(arch: String, art: String) -> void:
	log_event("Setup %s: %s" % [FensterLaufzeit.PAKET % arch, art])
	if arch == "x86":
		x86_repariert = true


func cmd_eigen(prog: String, args: Array) -> Variant:
	var a := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "dir" and a.trim_suffix("\\").begins_with(SHARE):
		Game.add_time(5, "netz")
		return "\n Verzeichnis von %s\n\n14.11.2026  09:12        25.640.856 vc_redist.x64.exe\n14.11.2026  09:12        13.837.672 vc_redist.x86.exe\n02.09.2026  15:40       131.220.480 Teilekontor_Bestellassistent_4.2.msi\n               3 Datei(en),    170.699.008 Bytes\n" % SHARE
	if p.begins_with(SHARE + "\\"):
		var datei := p.trim_prefix(SHARE + "\\")
		var os = Game.hud.bildschirm.os
		if datei == "vc_redist.x64.exe":
			FensterLaufzeit.setup(os, "x64")
			return ""
		if datei == "vc_redist.x86.exe":
			FensterLaufzeit.setup(os, "x86")
			return ""
		if datei.begins_with("teilekontor"):
			Game.add_time(90)
			log_event("Bestellassistent neu installiert (Laufzeitpaket fehlt weiter)")
			return "Teilekontor Bestellassistent 4.2: Installation abgeschlossen."
	return null


func _ursache_bekannt() -> bool:
	return fehler_gesehen and liste_gelesen


func informieren_text() -> String:
	return "Jonas: keine Aufräumprogramme, TurboPutz deinstallieren"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Okay, okay, kein TurboPutz mehr. Und wenn's lahm ist, frag ich vorher. Danke!"
	log_event("Jonas informiert (keine Aufräumprogramme)")
	talk_customer()


func admin_ziel() -> String:
	if not fehler_gesehen:
		return "Am PC: Bestellassistent starten (Win+R bestellassistent) und die Meldung lesen."
	if not liste_gelesen:
		return "Was hat TurboPutz entfernt? Win+R appwiz.cpl."
	if not _behoben():
		return "Setup x64 von der Software-Freigabe: cmd, dir %s" % SHARE
	if not test_ok:
		return "Test: Bestellassistent erneut starten."
	return "Dokumentieren [N], Jonas Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not liste_gelesen:
		return "VCRUNTIME140.dll gehört zum C++-Laufzeitpaket. Programme und Features zeigt, was installiert ist."
	if not _behoben():
		return "Ein 64-Bit-Programm braucht das x64-Paket – das x86-Paket ist da, hilft aber nicht. Setups liegen auf %s." % SHARE
	return "Bestellassistent starten: Lädt der Warenkorb, ist es behoben."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return fehler_gesehen and liste_gelesen
		"neu":
			return false
		"inst":
			return _behoben()
		"test1":
			return test_ok
		"kunde":
			return informed and putz_weg
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and test_ok and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and _doc_truth("befund", 0, false) and doc.get("befund", false) and putz_weg and informed and asked.has("seit") and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "C++-Laufzeitpaket (x64) installiert"],
		[test_ok, "Test: Bestellassistent startet"],
		[doc_core and false_claims.is_empty(), "Ticket: Meldung und Lösung dokumentiert, keine falschen Angaben"],
		[_doc_truth("befund", 0, false) and doc.get("befund", false), "Sonderleistung: Ursache in Programme und Features belegt"],
		[putz_weg, "Sonderleistung: Aufräumprogramm deinstalliert"],
		[asked.has("seit") and informed, "Vorgeschichte erfragt, Jonas informiert"],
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
	var s := "Fragen: was passiert (VCRUNTIME140.dll fehlt), was vorher war (PC TurboPutz), 32 oder 64 Bit (64). Keine DLL von Download-Seiten. "
	s += "Am PC: Win+R bestellassistent – Meldung lesen. appwiz.cpl: x86-Laufzeitpaket da, x64 fehlt. "
	s += "cmd: dir \\\\fs01\\software, dann \\\\fs01\\software\\vc_redist.x64.exe – Installieren. Bestellassistent startet. "
	s += "TurboPutz deinstallieren, Ticket, Jonas: keine Aufräumprogramme."
	return s
