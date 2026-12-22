class_name Fall77
extends FallAdmin
## Auftrag 7.7: „USV piept – Batterie ersetzen“ – interner Auftrag (Kapitel 7 Server): Der Selbsttest der Online-USV
## im Serverschrank ist heute früh fehlgeschlagen, die Batterie (eingebaut 11/2021) hat nur noch 22 % Kapazität,
## Überbrückung ca. 1 Minute statt 12. Methode: Weboberfläche der USV lesen (Selbsttest, Alter, Laufzeit), Blende
## ab, Pack im laufenden Betrieb tauschen (Online-USV, Last bleibt am Netz), Blende zu, Selbsttest bestanden,
## Installationsdatum setzen, Altbatterie zur Rücknahme. Fallen: nur Alarm stummschalten; USV ausschalten
## (Schrank stromlos, Server hart aus). Fehlerbild: srv-usv-batterie. Netzteil-Auftrag rückt auf 7.8.
## Koordinaten: UsvBatterie an der USV-Front (ServerRack.ups_box, HE 2–3).

const FRAGEN_77 := [
	{"id": "was", "frage": "Was macht die USV genau?",
		"antwort": "Sie piept seit heute früh alle halbe Minute, und im Display steht irgendwas mit Batterie.",
		"notiz": "Akustischer Alarm, Display „Batterie ersetzen“: Weboberfläche bzw. Display lesen."},
	{"id": "alter", "frage": "Wie alt ist die Batterie?",
		"antwort": "Die USV kam beim Umzug Ende 2021, seitdem ist da nichts gemacht worden.",
		"notiz": "Batterie seit 11/2021 – Bleiakkus halten etwa 3–5 Jahre."},
	{"id": "ersatz", "frage": "Haben wir ein Ersatz-Batteriepack?",
		"antwort": "Ja, der Karton steht vor dem Schrank. Kam gestern vom Händler.",
		"notiz": "Ersatz-Batteriepack im Karton vor dem Serverschrank."},
	{"id": "aus", "frage": "Darf der Server dafür aus?",
		"antwort": "Lieber nicht, da laufen gerade zwei Images. Geht das nicht im Betrieb?",
		"notiz": "Kein Wartungsfenster: Online-USV mit Hot-Swap-Batterie im laufenden Betrieb tauschen."},
	# Fangfrage
	{"id": "muell", "falle": true, "frage": "Die alte Batterie kann doch in den Restmüll, oder?",
		"antwort": "Bleiakkus in den Restmüll? Das gibt Ärger. Die nimmt der Händler zurück.",
		"notiz": "Falle: Altbatterien gehören zur Rücknahme (Händler, Sammelstelle), nie in den Hausmüll."},
]

const ZEILEN_77 := [
	{"id": "fa", "text": "Meldung: USV im Serverschrank piept, Display „Batterie ersetzen“"},
	{"id": "befund", "text": "Befund: Selbsttest fehlgeschlagen, Batterie von 11/2021, Kapazität 22 %, Laufzeit ca. 1 min"},
	{"id": "stumm", "text": "Alarm stummgeschaltet, Batterie in Ordnung"},
	{"id": "inst", "text": "Batteriepack im laufenden Betrieb getauscht (Last am Netz, kein Ausfall)"},
	{"id": "test1", "text": "Test: Selbsttest bestanden, Laufzeit 11 min, Installationsdatum 12/2026 gesetzt"},
	{"id": "server", "text": "Server für den Tausch heruntergefahren"},
	{"id": "kunde", "text": "Werkstattleitung informiert: Altbatterie zur Rücknahme, nächster Tausch in etwa 4 Jahren"},
]

var usv: UsvBatterie = null
var web_gelesen := false     ## Weboberfläche mit Alarm gelesen
var stumm := false
var ausfall := false         ## USV ausgeschaltet: Schrank stromlos
var datum := false


func _init() -> void:
	last_line = "Moin! Die USV im Serverschrank piept seit heute früh. Das nervt – und ich glaube, das ist nicht gut."


func auftrag_id() -> String:
	return "7.7"


func titel() -> String:
	return "Auftrag 7.7: „USV piept – Batterie ersetzen“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_77


func ticket_zeilen() -> Array:
	return ZEILEN_77


func ticket_nr() -> String:
	return "#20261222-77"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Die USV im Serverschrank meldet einen Batteriefehler.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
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
	if Game.net and Game.net.rack:
		usv = UsvBatterie.new()
		usv.baue(Game.net.rack)


func _exit_tree() -> void:
	super()
	if is_instance_valid(usv):
		usv.queue_free()


func usv_geaendert(was: String, wert: bool) -> void:
	match was:
		"stumm":
			if not stumm:
				stumm = true
				log_event("USV: akustischer Alarm stummgeschaltet")
		"aus":
			if wert and not ausfall:
				ausfall = true
				malus.append([-20, "USV ausgeschaltet: Server, Switch und Firewall hart ohne Strom."])
			log_event("USV %s" % ("ausgeschaltet (Schrank stromlos)" if wert else "wieder eingeschaltet"))
		"pack_aus":
			log_event("Altes Batteriepack ausgebaut (USV läuft am Netz weiter)")
		"pack_ein":
			log_event("Neues Batteriepack eingesetzt")
		"selbsttest":
			log_event("USV-Selbsttest: %s" % ("bestanden" if wert else "fehlgeschlagen"))
		"datum":
			datum = true
			log_event("Batterie-Installationsdatum gesetzt")
		"display":
			if usv.alarm() and not web_gelesen and usv.pack == "alt":
				web_gelesen = true
				log_event("USV-Display gelesen: Batterie ersetzen, Laufzeit 1 min")


func werkstatt_pc_optionen() -> Array:
	return [["USV-Netzwerkkarte (https://10.99.0.6): Status, Selbsttest, Batterie", web]]


func web() -> void:
	add_time(20)
	var t := usv.web_text()
	if not web_gelesen and usv.pack == "alt" and not usv.aus:
		web_gelesen = true
		log_event("USV-Weboberfläche: Selbsttest fehlgeschlagen, Batterie 11/2021, 22 %, 1 min")
	var opts: Array = []
	if not usv.aus:
		opts.append(["Selbsttest starten", func():
			usv.test_starten()
			web()])
		if usv.alarm() and not usv.alarm_stumm:
			opts.append(["Akustischen Alarm stummschalten", func():
				usv.stummschalten()
				web()])
		if usv.pack == "neu" and usv.install_datum != "12/2026":
			opts.append(["Batterie-Installationsdatum auf heute setzen", func():
				usv.datum_setzen()
				web()])
	opts.append(["Aktualisieren", web])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC · USV-Netzwerkkarte", t, opts, "", "USV")


func _behoben() -> bool:
	return usv != null and usv.pack == "neu" and not usv.aus


func _sauber() -> bool:
	return _behoben() and not usv.blende_ab and usv.selbsttest == "bestanden"


func _ursache_bekannt() -> bool:
	return web_gelesen


func informieren_text() -> String:
	return "Meister Schröder informieren (Altbatterie, nächster Tausch)"


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Ruhe im Schrank! Die alte Batterie bringe ich nachher zum Händler. Danke!"
	log_event("Werkstattleitung informiert (Rücknahme, nächster Tausch)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return super()
	if not web_gelesen:
		return "USV prüfen: Display ([F] an der USV-Front) oder Weboberfläche am Werkstatt-PC (Stehpult)."
	if usv.pack == "alt":
		return "Batteriepack tauschen: Frontblende der USV abnehmen, Pack herausziehen (im laufenden Betrieb)."
	if usv.pack == "leer":
		return "Neues Pack aus dem Karton vor dem Schrank einschieben."
	if usv.blende_ab:
		return "Frontblende aufsetzen."
	if usv.selbsttest != "bestanden":
		return "Weboberfläche: Selbsttest starten – erst dann verschwindet die Meldung."
	if not datum:
		return "Weboberfläche: Batterie-Installationsdatum auf heute setzen."
	return "Dokumentieren [N], Meister Schröder Rückmeldung geben."


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not web_gelesen:
		return "Die USV-Weboberfläche zeigt Selbsttest, Batteriealter und Laufzeit. Stummschalten löst nichts."
	if usv.pack != "neu":
		return "Online-USV: Das Batteriepack ist im laufenden Betrieb tauschbar. Nicht die USV ausschalten – dann ist der ganze Schrank stromlos."
	return "Nach dem Tausch: Selbsttest starten, Installationsdatum setzen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return web_gelesen
		"stumm":
			return false
		"inst":
			return _behoben() and usv.alt_ausgebaut and not ausfall
		"test1":
			return usv.selbsttest == "bestanden" and datum
		"server":
			return false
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
	var bronze: bool = _behoben()
	var getestet: bool = usv != null and usv.selbsttest == "bestanden"
	var silver: bool = bronze and _sauber() and not ausfall and doc_core and false_claims.is_empty() and doc.get("test1", false) and datum
	var gold: bool = silver and web_gelesen and doc.get("befund", false) and asked.has("aus") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Neues Batteriepack eingesetzt, USV läuft"],
		[usv != null and not usv.blende_ab, "Frontblende aufgesetzt"],
		[getestet and datum, "Selbsttest bestanden, Installationsdatum gesetzt"],
		[not ausfall, "Kein Ausfall: im laufenden Betrieb getauscht"],
		[doc_core and false_claims.is_empty(), "Ticket: Meldung und Tausch dokumentiert, keine falschen Angaben"],
		[web_gelesen and doc.get("befund", false) and asked.has("aus"), "Sonderleistung: Befund belegt, Betrieb abgesprochen"],
		[informed, "Werkstattleitung informiert"],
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
	var s := "Fragen: was meldet die USV, wie alt ist die Batterie (11/2021), Ersatz da, darf der Server aus (nein). "
	s += "Werkstatt-PC > USV-Weboberfläche: Selbsttest fehlgeschlagen, Kapazität 22 %, Laufzeit 1 min. Nicht nur stummschalten. "
	s += "Online-USV: Frontblende ab, Batteriestecker trennen, Pack herausziehen, neues Pack einschieben und verbinden – die Last bleibt am Netz. Nie die USV ausschalten (Schrank stromlos). "
	s += "Blende auf, Selbsttest bestanden (Laufzeit 11 min), Installationsdatum setzen. Ticket, Rückmeldung: Altbatterie zur Rücknahme, nächster Tausch in etwa 4 Jahren."
	return s
