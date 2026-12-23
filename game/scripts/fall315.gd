class_name Fall315
extends FallAdmin
## Auftrag 3.15: „Uhr geht genau eine Stunde nach“ – interner Auftrag: Jonas hat den neuen Werkstatt-PC auf
## Werkbank 2 eingerichtet und bei der Ersteinrichtung „(UTC) Koordinierte Weltzeit“ gewählt. Die Uhrzeit wird
## korrekt vom Zeitserver geholt, aber in der falschen Zone angezeigt: genau eine Stunde zu wenig, Termine der
## Kalender-App stehen eine Stunde verschoben. Methode: Abweichung genau 1 h = Zeitzone, nicht Uhr; tzutil /g
## bzw. Datum und Uhrzeit prüfen, Zone (UTC+01:00) Berlin wählen, „Jetzt synchronisieren“ als Gegenprobe.
## Falle: Automatik aus und Uhr von Hand eine Stunde vorstellen (Systemzeit dann falsch, Zeitabgleich mit dem
## Server stellt sie zurück). Fehlerbild: os-zeitzone. Koordinaten: Werkstatt-PC auf Werkbank 2.

const FRAGEN_315 := [
	{"id": "was", "frage": "Wie viel geht die Uhr falsch?",
		"antwort": "Genau eine Stunde zu wenig. Und die Termine im Kalender stehen auch eine Stunde zu früh.",
		"notiz": "Genau eine Stunde Abweichung, minutengenau: eher Zeitzone als Uhr."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit Jonas den PC gestern neu eingerichtet hat. Vorher war alles richtig.",
		"notiz": "Neu eingerichtet: Zeitzone bei der Ersteinrichtung prüfen."},
	{"id": "andere", "frage": "Stimmt die Uhr an den anderen PCs?",
		"antwort": "Ja, nur der neue ist daneben.",
		"notiz": "Zeitserver in Ordnung, nur dieser PC."},
	# Fangfrage
	{"id": "vorstellen", "falle": true, "frage": "Ich stelle die Uhr einfach eine Stunde vor, fertig.",
		"antwort": "Und das hält dann auch? Die anderen PCs stellen sich doch selber.",
		"notiz": "Falle: Die Uhrzeit (UTC) ist richtig, nur die Zone falsch. Von Hand verstellt ist die Systemzeit falsch."},
]

const ZEILEN_315 := [
	{"id": "fa", "text": "Meldung: Werkstatt-PC Werkbank 2 zeigt genau eine Stunde zu wenig"},
	{"id": "befund", "text": "Befund: Zeitzone „(UTC) Koordinierte Weltzeit“ bei der Ersteinrichtung gewählt, Zeitabgleich in Ordnung"},
	{"id": "manuell", "text": "Uhrzeit manuell eine Stunde vorgestellt"},
	{"id": "inst", "text": "Zeitzone auf (UTC+01:00) Amsterdam, Berlin … gestellt, automatische Zeit an"},
	{"id": "test1", "text": "Gegenprobe: „Jetzt synchronisieren“, Uhrzeit stimmt weiter"},
	{"id": "kunde", "text": "Werkstattleitung informiert, Jonas: Zeitzone bei der Einrichtung prüfen"},
]

var befund := false
var manuell := false
var gegenprobe := false


func _init() -> void:
	last_line = "Moin! Der neue PC auf Werkbank 2 geht eine Stunde nach. Ich hätte fast meinen Termin verpasst."


func auftrag_id() -> String:
	return "3.15"


func titel() -> String:
	return "Auftrag 3.15: „Uhr geht genau eine Stunde nach“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_315


func ticket_zeilen() -> Array:
	return ZEILEN_315


func ticket_nr() -> String:
	return "#20261223-315"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der neue PC auf Werkbank 2 zeigt die falsche Uhrzeit.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	pc.zeitzone = "UTC"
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


## Angezeigte Uhr stimmt (Zone oder von Hand).
func _anzeige_ok() -> bool:
	return FensterZeit.versatz(Game.pc) + Game.pc.uhr_versatz == 0


func _sauber() -> bool:
	return FensterZeit.versatz(Game.pc) == 0 and Game.pc.uhr_versatz == 0 and Game.pc.zeit_auto


func zeit_gelesen(zone: String) -> void:
	if zone == "UTC" and not befund:
		befund = true
		log_event("Datum und Uhrzeit: Zeitzone (UTC) Koordinierte Weltzeit, automatische Zeit an")


func zeitzone_gesetzt(zone: String) -> void:
	gegenprobe = false
	log_event("Zeitzone gesetzt: %s" % FensterZeit.ZONEN[zone][0])


func zeit_manuell(sek: int) -> void:
	gegenprobe = false
	if not manuell:
		manuell = true
		log_event("Uhrzeit von Hand um %+d h verstellt" % (sek / 3600))


func zeit_synchronisiert(vorher: int) -> void:
	if vorher != 0:
		log_event("Zeitabgleich: von Hand verstellte Uhr springt um %d h zurück" % (vorher / 3600))
	if _sauber() and not gegenprobe:
		gegenprobe = true
		log_event("Gegenprobe: synchronisiert, Uhrzeit stimmt weiter")


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog in ["tzutil", "tzutil.exe"]:
		var a := " ".join(args)
		Game.add_time(5)
		if a.to_lower().begins_with("/g"):
			var z := FensterZeit.zone(Game.pc)
			zeit_gelesen(z)
			return z
		if a.to_lower().begins_with("/s"):
			var z := a.substr(2).strip_edges().trim_prefix("\"").trim_suffix("\"")
			if not FensterZeit.ZONEN.has(z):
				return "Fehler: Die angegebene Zeitzonen-ID ist ungültig."
			Game.pc.zeitzone = z
			zeitzone_gesetzt(z)
			return ""
		if a.to_lower().begins_with("/l"):
			var t := ""
			for k in FensterZeit.ZONEN:
				t += "%s\n%s\n\n" % [FensterZeit.ZONEN[k][0], k]
			return t
	if prog == "w32tm" and "/resync" in " ".join(args).to_lower():
		if not Game.pc.zeit_auto:
			return "Der Computer wurde nicht synchronisiert, da keine Zeitdaten verfügbar waren."
		FensterZeit.synchronisieren(Game.pc)
		return "Befehl zum erneuten Synchronisieren wird an lokalen Computer gesendet.\nDer Befehl wurde erfolgreich ausgeführt."
	return null


func _behoben() -> bool:
	return _anzeige_ok()


func _ursache_bekannt() -> bool:
	return befund


func informieren_text() -> String:
	return "Meister Schröder informieren (Zeitzone, Hinweis für Jonas)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Zeitzone, na klar. Ich sag Jonas, er soll bei der Einrichtung genauer hinschauen. Danke!"
	log_event("Werkstattleitung informiert (Zeitzone)")
	talk_customer()


func admin_ziel() -> String:
	if not befund:
		return "Am PC: Datum und Uhrzeit prüfen (Win+R timedate.cpl oder cmd: tzutil /g)."
	if not _sauber():
		return "Zeitzone (UTC+01:00) Berlin wählen, automatische Zeit an lassen."
	if not gegenprobe:
		return "Gegenprobe: „Jetzt synchronisieren“."
	return "Dokumentieren [N], Meister Schröder Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund:
		return "Geht eine Uhr minutengenau um volle Stunden falsch, stimmt meist die Zeit, aber nicht die Zeitzone."
	if not _sauber():
		return "Nicht die Uhr verstellen: Die Zeitzone ist falsch. Danach bleibt der Zeitabgleich mit dem Server richtig."
	return "„Jetzt synchronisieren“: Bleibt die Uhrzeit richtig, ist es dauerhaft behoben."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"manuell":
			return manuell
		"inst":
			return _sauber()
		"test1":
			return gegenprobe
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _anzeige_ok()
	var silver: bool = bronze and _sauber() and gegenprobe and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and befund and doc.get("befund", false) and asked.has("seit") and not manuell and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Uhrzeit wird richtig angezeigt"],
		[_sauber(), "Zeitzone richtig, Systemzeit nicht verstellt, automatische Zeit an"],
		[gegenprobe, "Gegenprobe: synchronisiert, Uhrzeit bleibt richtig"],
		[doc_core and false_claims.is_empty(), "Ticket: Meldung und Lösung dokumentiert, keine falschen Angaben"],
		[befund and doc.get("befund", false) and not manuell, "Sonderleistung: Zeitzone als Ursache belegt, Uhr nie von Hand verstellt"],
		[asked.has("seit") and informed, "Vorgeschichte erfragt, Werkstattleitung informiert"],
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
	var s := "Fragen: wie viel (genau 1 h), seit wann (Neueinrichtung), andere PCs (richtig). Nicht die Uhr vorstellen. "
	s += "Am PC: cmd tzutil /g zeigt UTC, bzw. Win+R timedate.cpl. Zeitzone (UTC+01:00) Amsterdam, Berlin … wählen, automatische Zeit an lassen. "
	s += "Gegenprobe: „Jetzt synchronisieren“ (oder w32tm /resync) – die Uhr bleibt richtig. Ticket, Hinweis an Jonas."
	return s
