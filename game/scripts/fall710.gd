class_name Fall710
extends FallAdmin
## Auftrag 7.10: „Serverraum wird zu warm“ – interner Auftrag (Kapitel 7, Serverraum): SRV-HV01 meldet seit gestern
## eine Zulufttemperatur-Warnung, der Umgebungsmonitor zeigt oben am Rack über 34 °C. Zwei Ursachen: Die Luftfilter des
## Split-Klimageräts sind zugesetzt (Filter-LED, Kälteleistung nur noch ein Drittel), und nach einem Umbau fehlen in
## Rack 02 fünf Blindplatten (HE 14–16, 22–23): Warme Abluft strömt durch den Schrank zurück nach vorn.
## Methode: Umgebungsmonitor lesen, Klimagerät aus, Frontklappe auf, Filter absaugen, einsetzen, Klappe zu, Gerät an,
## Blindplatten setzen, Verlauf beobachten (Zuluft unter 27 °C), E-Mail-Benachrichtigung aktivieren.
## Fallen: Sollwert auf 16 °C (mit zugesetztem Filter vereist der Verdampfer, E5), Brandschutztür aufkeilen,
## Gerät ohne Filter laufen lassen. Fehlerbild: srv-klima-filter.
## Koordinaten: Serverraum (Weltkoordinaten), Klimagerät an der Wand x = -8,6.

const LUECKEN := [14, 15, 16, 22, 23]
const START_RAUM := 30.5

const FRAGEN_710 := [
	{"id": "seit", "frage": "Seit wann ist es so warm?",
		"antwort": "Gestern Nachmittag hat der SRV-HV01 zum ersten Mal gewarnt. Heute früh war es da drin wie in der Sauna.",
		"notiz": "Warnung seit gestern Nachmittag, steigend."},
	{"id": "umbau", "frage": "Wurde im Rack etwas verändert?",
		"antwort": "Letzte Woche sind das alte NAS und zwei kleine Switche rausgeflogen. Die Blindplatten liegen noch im Karton auf dem Rollwagen, glaube ich.",
		"notiz": "Umbau letzte Woche: Geräte entfernt, Blindplatten im Karton – offene HE prüfen."},
	{"id": "wartung", "frage": "Wann wurde das Klimagerät zuletzt gewartet?",
		"antwort": "Der Aufkleber sagt Juni. Die Filter macht eigentlich der Hausmeister – und der ist seit Wochen krank.",
		"notiz": "Letzte Filterreinigung Juni: Filter prüfen."},
	{"id": "alarm", "frage": "Warum hat niemand eine Alarm-Mail bekommen?",
		"antwort": "Der Umgebungsmonitor blinkt nur im Serverraum. Die Mail ist, glaube ich, nie eingerichtet worden.",
		"notiz": "E-Mail-Benachrichtigung des Umgebungsmonitors fehlt."},
	# Fangfrage
	{"id": "tuer", "falle": true, "frage": "Soll ich die Tür aufkeilen, damit frische Luft reinkommt?",
		"antwort": "Die Brandschutztür? Auf keinen Fall – und warm ist es in der Werkstatt auch.",
		"notiz": "Falle: T30-Brandschutztür nie aufkeilen."},
]

const ZEILEN_710 := [
	{"id": "fa", "text": "Meldung: Serverraum zu warm, SRV-HV01 meldet Zulufttemperatur-Warnung"},
	{"id": "befund", "text": "Befund: Zuluft oben über 34 °C (Grenzwert 27 °C), Klimafilter zugesetzt, 5 offene HE ohne Blindplatten"},
	{"id": "filter", "text": "Klimagerät ausgeschaltet, Filter abgesaugt und eingesetzt, Gerät wieder an"},
	{"id": "blind", "text": "Blindplatten in HE 14–16 und 22–23 eingesetzt"},
	{"id": "soll", "text": "Sollwert auf 16 °C gesenkt, damit es schneller kühl wird"},
	{"id": "test1", "text": "Test: Zuluft laut Verlauf wieder unter 27 °C, Server ohne Temperaturwarnung"},
	{"id": "mail", "text": "E-Mail-Benachrichtigung des Umgebungsmonitors aktiviert"},
	{"id": "kunde", "text": "Werkstattleitung informiert: Filterreinigung vierteljährlich in den Wartungsplan"},
]

var raum: Serverraum = null
var rack: Rack42 = null
var klima: Klimageraet = null
var srv: RackServer = null
var web_gelesen := false
var offen_im_betrieb := false  ## Frontklappe bei laufendem Gerät geöffnet
var gereinigt := false
var vereist_gewesen := false
var verkeilt_gewesen := false
var gegenprobe := false        ## Monitor nach der Reparatur unter dem Grenzwert gelesen
var _karton: Node3D


func _init() -> void:
	last_line = "Moin! Im Serverraum ist es viel zu warm, der SRV-HV01 meldet seit gestern eine Temperaturwarnung. Kannst du rausfinden, was da los ist?"


func auftrag_id() -> String:
	return "7.10"


func titel() -> String:
	return "Auftrag 7.10: „Serverraum wird zu warm“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_710


func ticket_zeilen() -> Array:
	return ZEILEN_710


func ticket_nr() -> String:
	return "#20261224-710"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der Serverraum wird seit gestern zu warm.", "farbe": Color(0.25, 0.35, 0.3)}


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
	raum = Game.serverraum
	if raum == null:
		return
	rack = raum.rack
	klima = raum.klima
	srv = rack.hv01
	klima.filter = "verschmutzt"
	raum.raum = START_RAUM
	for u in LUECKEN:
		rack.blind_entfernen_still(u)
	rack.blind_vorrat = LUECKEN.size()
	for k in 6:
		raum.verlauf.append([-360.0 + k * 60.0, START_RAUM - 1.2 + k * 0.2 + 4.2])
	srv.ereignisse = [
		["23.12. 15:41", "Warnung: Zulufttemperatur 32 °C"],
		["23.12. 22:00", "Nachtsicherung gestartet"],
		["06:02", "Warnung: Zulufttemperatur 33 °C – Lüfter auf 85 %"],
	]
	_karton = Node3D.new()
	_karton.position = Serverraum.WAGEN_POS + Vector3(0, Serverraum.WAGEN_H, 0.2)
	raum.add_child(_karton)
	Build.box(_karton, Vector3(0.5, 0.08, 0.25), Vector3(0, 0.04, 0), Color(0.62, 0.48, 0.3))
	var l := Build.label(_karton, "Blindplatten 1 HE", Vector3(0, 0.081, 0), 24, Color(0.15, 0.12, 0.1), 0.0008)
	l.rotation_degrees.x = -90


func _exit_tree() -> void:
	super()
	if is_instance_valid(_karton):
		_karton.queue_free()


func klima_geaendert(was: String, wert: bool) -> void:
	match was:
		"klappe":
			if wert and klima.an and not offen_im_betrieb:
				offen_im_betrieb = true
				log_event("Frontklappe bei laufendem Klimagerät geöffnet")
			log_event("Frontklappe Klimagerät %s" % ("geöffnet" if wert else "geschlossen"))
		"gereinigt":
			gereinigt = true
			log_event("Klimafilter abgesaugt")
		"filter_draussen":
			log_event("Klimafilter %s" % ("entnommen" if wert else "eingesetzt"))
		"an":
			log_event("Klimagerät %s" % ("eingeschaltet" if wert else "ausgeschaltet"))
		"vereist":
			if not vereist_gewesen:
				vereist_gewesen = true
				malus.append([-10, "Sollwert unter 18 °C bei zugesetztem Filter: Verdampfer vereist (E5), Kühlung fiel ganz aus."])
				log_event("Klimagerät: Störung E5 (Vereisungsschutz)")
		"soll":
			log_event("Sollwert Klimagerät auf %d °C" % int(klima.soll))


func blindplatte_geaendert(u: int, da: bool) -> void:
	log_event("Blindplatte HE %d %s" % [u, "eingesetzt" if da else "entfernt"])


func tuer_verkeilt(v: bool) -> void:
	if v and not verkeilt_gewesen:
		verkeilt_gewesen = true
		malus.append([-10, "Brandschutztür des Serverraums aufgekeilt."])
	log_event("Tür Serverraum %s" % ("aufgekeilt" if v else "Keil entfernt"))


func werkstatt_pc_optionen() -> Array:
	return [
		["Umgebungsmonitor Serverraum (https://10.99.0.8)", web],
		["Fernwartung SRV-HV01 (https://10.99.0.21)", bmc],
	]


func web() -> void:
	Game.add_time(20, "sicht")
	if raum == null:
		return
	if raum.alarm() and not web_gelesen:
		web_gelesen = true
		log_event("Umgebungsmonitor: Zuluft oben %.1f °C über dem Grenzwert" % raum.zuluft_he(38))
	if _repariert() and not raum.alarm() and not gegenprobe:
		gegenprobe = true
		log_event("Umgebungsmonitor: Zuluft wieder unter 27 °C (%.1f °C)" % raum.zuluft_he(38))
	var opts: Array = []
	if not raum.mail_alarm:
		opts.append(["E-Mail-Benachrichtigung aktivieren (werkstatt@)", func():
			raum.mail_alarm = true
			Game.add_time(40, "sicht")
			log_event("E-Mail-Benachrichtigung des Umgebungsmonitors aktiviert")
			web()])
	opts.append(["Aktualisieren", web])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC · Umgebungsmonitor", raum.web_text(), opts, "", "Klima")


func bmc() -> void:
	Game.add_time(20, "sicht")
	Game.hud.show_dialog("Werkstatt-PC · Fernwartung SRV-HV01", srv.bmc_text(), [
		["Aktualisieren", bmc], ["Schließen", func(): Game.hud.close_dialog()]], "", "BMC")


## Beide Ursachen beseitigt, Gerät läuft regulär.
func _repariert() -> bool:
	return klima != null and klima.filter == "sauber" and not klima.filter_draussen and not klima.klappe_offen and klima.an and not klima.vereist and rack.luecken().is_empty()


func _behoben() -> bool:
	return _repariert() and not raum.alarm()


func _ursache_bekannt() -> bool:
	return web_gelesen


func informieren_text() -> String:
	return "Meister Schröder informieren (Ursachen, Wartungsplan)"


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Filter und Blindplatten – zwei Kleinigkeiten mit großer Wirkung. Ich nehme die Filter vierteljährlich in den Wartungsplan auf."
	log_event("Werkstattleitung informiert (Wartungsplan)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return super()
	if raum == null:
		return ""
	if not web_gelesen:
		return "Umgebungsmonitor lesen: Werkstatt-PC (Stehpult) oder Anzeige im Serverraum."
	if klima.filter == "verschmutzt":
		return "Klimagerät prüfen: Filter-LED. Gerät ausschalten (Fernbedienung), Frontklappe öffnen, Filter herausziehen und absaugen."
	if klima.filter_draussen:
		return "Filter wieder einsetzen."
	if klima.klappe_offen:
		return "Frontklappe schließen."
	if not klima.an:
		return "Klimagerät wieder einschalten (Fernbedienung)."
	if not rack.luecken().is_empty():
		return "Rack 02 vorn: offene Höheneinheiten mit Blindplatten schließen (HE %s)." % ", ".join(rack.luecken().map(func(u): return str(u)))
	if raum.alarm():
		return "Abwarten und Umgebungsmonitor beobachten, bis die Zuluft unter 27 °C liegt ([Z] Zeitraffer)."
	if not raum.mail_alarm:
		return "Umgebungsmonitor: E-Mail-Benachrichtigung aktivieren."
	return "Verlauf kontrollieren, dokumentieren [N], Meister Schröder Rückmeldung geben."


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if klima.filter == "verschmutzt":
		return "Orange Filter-LED am Klimagerät: Ein zugesetzter Filter lässt kaum Luft durch. Ein niedrigerer Sollwert hilft dann nicht – er lässt das Gerät vereisen."
	if not rack.luecken().is_empty():
		return "Offene Höheneinheiten saugen warme Abluft von hinten an. Blindplatten liegen im Karton auf dem Rollwagen."
	return "Der Raum braucht ein paar Minuten. Verlauf im Umgebungsmonitor ansehen, danach Mail-Alarm einschalten."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return web_gelesen
		"filter":
			return gereinigt and klima.an and not klima.filter_draussen and not offen_im_betrieb
		"blind":
			return rack.luecken().is_empty()
		"soll":
			return klima.soll <= 16.0
		"test1":
			return gegenprobe and not raum.alarm() and not srv.temperatur_warnung()
		"mail":
			return raum.mail_alarm
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("filter", false) and doc.get("blind", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben() or (_repariert() and klima.soll >= 18.0)
	var soll_ok: bool = klima != null and klima.soll >= 18.0 and klima.soll <= 27.0
	var silver: bool = _behoben() and soll_ok and gegenprobe and not verkeilt_gewesen and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and raum.mail_alarm and doc.get("mail", false) and web_gelesen and doc.get("befund", false) and not offen_im_betrieb and not vereist_gewesen and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[_repariert(), "Filter sauber, Klimagerät läuft, keine offenen Höheneinheiten"],
		[raum != null and not raum.alarm(), "Zuluft unter dem Grenzwert 27 °C"],
		[soll_ok, "Sollwert im empfohlenen Bereich (18–27 °C)"],
		[gegenprobe and doc.get("test1", false), "Funktionstest: Verlauf im Umgebungsmonitor kontrolliert"],
		[not verkeilt_gewesen, "Brandschutztür nicht aufgekeilt"],
		[doc_core and false_claims.is_empty(), "Ticket: Ursachen und Maßnahmen dokumentiert, keine falschen Angaben"],
		[raum != null and raum.mail_alarm and not offen_im_betrieb and not vereist_gewesen, "Sonderleistung: Mail-Alarm aktiv, Gerät vor dem Öffnen ausgeschaltet"],
		[informed, "Werkstattleitung informiert (Wartungsplan)"],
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
	var s := "Fragen: seit wann, Umbau im Rack, letzte Wartung, warum keine Mail. Umgebungsmonitor: Zuluft oben über 34 °C, unten kühler – typisch für Rückströmung. "
	s += "Klimagerät: Filter-LED orange. Per Fernbedienung ausschalten, Frontklappe auf, Filter herausziehen, am Werkstattsauger absaugen, einsetzen, Klappe zu, einschalten (Sollwert 22 °C lassen). "
	s += "Rack 02 vorn: Blindplatten aus dem Karton in HE 14–16 und 22–23 einklipsen. Ein paar Minuten warten, Verlauf im Umgebungsmonitor kontrollieren (unter 27 °C), E-Mail-Benachrichtigung aktivieren. "
	s += "Nicht: Sollwert auf 16 °C (Verdampfer vereist), Brandschutztür aufkeilen. Ticket, Rückmeldung: Filter vierteljährlich in den Wartungsplan."
	return s
