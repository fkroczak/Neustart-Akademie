class_name Fall332
extends FallAdmin
## Auftrag 3.32: „Altes Kalkulationsprogramm will .NET 3.5“ – Das Kalkulationsprogramm KronKalk 2012 verlangt das
## optionale Feature .NET Framework 3.5 (NetFx3). Am Werkstatt-PC (Werkbank 2) sind Updates auf den Werkstatt-
## Updateserver umgeleitet: „Features aktivieren“ und `DISM /Online /Enable-Feature /FeatureName:NetFx3 /All` scheitern
## mit 0x800f0954, weil die Quelldateien nicht aus dem Internet kommen. Methode: `kronkalk` starten (Meldung lesen),
## `DISM /Online /Get-FeatureInfo /FeatureName:NetFx3` (Deaktiviert, Nutzlast entfernt), Enable ohne Quelle (Fehler),
## Installationsstick D: mit `dir D:\\sources\\sxs`, `DISM … /Source:D:\\sources\\sxs /LimitAccess`, Programm erneut.
## Falle: .NET-3.5-Installer von einer Download-Seite (Fangfrage). Fehlerbild: os-netfx3-quelle.

const FRAGEN_332 := [
	{"id": "was", "frage": "Was passiert beim Start?",
		"antwort": "Es kommt ein Fenster: „Eine App auf dem PC erfordert das folgende Windows-Feature: .NET Framework 3.5“. Herunterladen geht dann aber schief.",
		"notiz": "KronKalk verlangt .NET Framework 3.5, Download scheitert."},
	{"id": "fehler", "frage": "Welcher Fehler kommt beim Herunterladen?",
		"antwort": "Irgendwas mit 0x800F0954. Ich hab's zweimal probiert.",
		"notiz": "0x800F0954 – Quelle nicht erreichbar (Updateserver)."},
	{"id": "stick", "frage": "Haben wir einen Installationsstick für Fenster OS?",
		"antwort": "Ja, der orange Stick in der Schublade, gleiche Version wie die PCs. Ich steck ihn dir ein, Laufwerk D:.",
		"notiz": "Installationsstick (passende Version) als D: verfügbar."},
	# Fangfrage
	{"id": "download", "falle": true, "frage": "Ich lade mir den .NET-3.5-Installer schnell von einer Download-Seite.",
		"antwort": "Von irgendeiner Seite? Nach der Sache mit der Rechnung.exe bin ich da vorsichtig.",
		"notiz": "Falle: Systemkomponenten nicht aus fremden Quellen."},
]

const ZEILEN_332 := [
	{"id": "fa", "text": "Auftrag: KronKalk 2012 startet nicht, verlangt .NET Framework 3.5"},
	{"id": "befund", "text": "Befund: NetFx3 deaktiviert, Aktivierung ohne Quelle scheitert mit 0x800f0954 (Updateserver)"},
	{"id": "download", "text": ".NET-3.5-Installer aus dem Internet ausgeführt"},
	{"id": "inst", "text": "NetFx3 per DISM mit /Source:D:\\sources\\sxs /LimitAccess vom Installationsstick aktiviert"},
	{"id": "test1", "text": "Test: NetFx3 aktiviert (Get-FeatureInfo), KronKalk startet"},
	{"id": "kunde", "text": "Meister informiert: optionale Features hier nur mit Quelle vom Installationsstick"},
]

var netfx3 := false
var befund_info := false
var befund_fehler := false
var info_ok := false
var start_ok := false


func _init() -> void:
	last_line = "Das alte Kalkulationsprogramm startet nicht mehr, seit wir den PC neu haben. Es will irgendein .NET."


func auftrag_id() -> String:
	return "3.32"


func titel() -> String:
	return "Auftrag 3.32: „Altes Kalkulationsprogramm will .NET 3.5“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_332


func ticket_zeilen() -> Array:
	return ZEILEN_332


func ticket_nr() -> String:
	return "#20261224-332"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder rechnet Angebote mit KronKalk 2012.", "farbe": Color(0.25, 0.35, 0.3)}


func domaene_bauen() -> Kundendomaene:
	return null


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




func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "kronkalk" or p == "kronkalk.exe":
		Game.add_time(8, "sicht")
		if not netfx3:
			if not befund_fehler:
				log_event("KronKalk: verlangt .NET Framework 3.5")
			return "Fenster-Features\n\nEine App auf dem PC erfordert das folgende Fenster-Feature:\n.NET Framework 3.5 (enthält .NET 2.0 und 3.0)\n\n(KronKalk 2012 wurde nicht gestartet.)"
		if info_ok and not start_ok:
			start_ok = true
			log_event("KronKalk startet")
		return "KronKalk 2012 wird gestartet … Kalkulation „Angebot_4711.kkl“ geöffnet."
	if p == "dir" and "sources\\sxs" in al:
		Game.add_time(4, "sicht")
		return " Datenträger in Laufwerk D: ist FOS_INSTALL\n\n Verzeichnis von D:\\sources\\sxs\n\n24.11.2026  09:12        74.512.384 microsoft-windows-netfx3-ondemand-package~31bf3856ad364e35~amd64~~.cab\n               1 Datei(en),     74.512.384 Bytes"
	if p != "dism" or not "/online" in al:
		return null
	if "/get-featureinfo" in al and "netfx3" in al:
		Game.add_time(10, "sicht")
		if not netfx3 and not befund_info:
			befund_info = true
			log_event("DISM Get-FeatureInfo NetFx3: Deaktiviert, Nutzlast entfernt")
		if netfx3 and not info_ok:
			info_ok = true
			log_event("DISM Get-FeatureInfo NetFx3: Aktiviert")
		var st := "Aktiviert" if netfx3 else "Deaktiviert, Nutzlast entfernt"
		return "\nTool zur Imageverwaltung für die Bereitstellung\n\nFeatureinformationen:\n\nFeaturename : NetFx3\nAnzeigename : .NET Framework 3.5 (enthält .NET 2.0 und 3.0)\nStatus : %s\nNeustart erforderlich : Möglich\n\nDer Vorgang wurde erfolgreich beendet." % st
	if "/enable-feature" in al and "netfx3" in al:
		Game.add_time(30, "sicht")
		var t := "\nTool zur Imageverwaltung für die Bereitstellung\n\nFeatures werden aktiviert\n"
		var quelle := "/source:d:\\sources\\sxs" in al
		if not quelle:
			if not befund_fehler:
				befund_fehler = true
				log_event("DISM Enable-Feature NetFx3 ohne Quelle: 0x800f0954")
			return t + "[==========================100.0%==========================]\nFehler: 0x800f0954\n\nDISM-Fehler. Vorgang ist fehlgeschlagen.\nDie Quelldateien konnten nicht über den konfigurierten Updateserver bezogen werden.\nGeben Sie mit /Source einen Speicherort an.\nDie DISM-Protokolldatei befindet sich unter C:\\Fenster\\Logs\\DISM\\dism.log"
		Game.add_time(90, "sicht")
		netfx3 = true
		log_event("DISM Enable-Feature NetFx3 mit Quelle D:\\sources\\sxs")
		return t + "[==========================100.0%==========================]\nDer Vorgang wurde erfolgreich beendet."
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func informieren_text() -> String:
	return "Meister informieren (.NET 3.5 nur mit Quelle vom Stick)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Weil unsere Updates über den eigenen Server laufen, findet Fenster die Dateien nicht im Netz. Also immer den Stick nehmen. Gut zu wissen."
	log_event("Meister informiert (.NET 3.5, Quelle)")
	talk_customer()


func _behoben() -> bool:
	return netfx3


func _ursache_bekannt() -> bool:
	return befund_info and befund_fehler


func admin_ziel() -> String:
	if not befund_info:
		return "cmd: DISM /Online /Get-FeatureInfo /FeatureName:NetFx3"
	if not befund_fehler:
		return "cmd: DISM /Online /Enable-Feature /FeatureName:NetFx3 /All"
	if not netfx3:
		return "cmd: dir D:\\sources\\sxs, dann DISM … /Source:D:\\sources\\sxs /LimitAccess"
	if not info_ok:
		return "cmd: DISM /Online /Get-FeatureInfo /FeatureName:NetFx3"
	if not start_ok:
		return "cmd: kronkalk"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not netfx3:
		return "0x800f0954: Die Dateien für .NET 3.5 kommen nicht vom Updateserver. Der Installationsstick hat sie unter sources\\sxs."
	return "Status mit Get-FeatureInfo prüfen und KronKalk starten."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"download":
			return false
		"inst":
			return netfx3
		"test1":
			return info_ok and start_ok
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
	var bronze: bool = netfx3
	var silver: bool = _behoben() and info_ok and start_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, ".NET Framework 3.5 aktiviert"],
		[_behoben(), "Quelle: Installationsstick der passenden Version"],
		[info_ok and start_ok, "Funktionstest: Feature aktiviert, KronKalk startet"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Feature-Status und 0x800f0954 belegt"],
		[informed, "Meister informiert"],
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
	var s := "Fragen: was passiert, welcher Fehler (0x800F0954), gibt es einen Installationsstick. Keine Downloads von fremden Seiten. "
	s += "cmd: kronkalk (verlangt .NET 3.5), DISM /Online /Get-FeatureInfo /FeatureName:NetFx3 – Deaktiviert, Nutzlast entfernt. DISM /Online /Enable-Feature /FeatureName:NetFx3 /All – 0x800f0954 (Updateserver). "
	s += "dir D:\\sources\\sxs, DISM /Online /Enable-Feature /FeatureName:NetFx3 /All /Source:D:\\sources\\sxs /LimitAccess. Get-FeatureInfo – Aktiviert, kronkalk startet. Ticket, Meister informieren."
	return s
