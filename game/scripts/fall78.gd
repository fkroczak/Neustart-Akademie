class_name Fall78
extends FallAdmin
## Auftrag 7.8: „Netzteil-Redundanz verloren“ – interner Auftrag (Kapitel 7 Server, Serverraum): Der
## Virtualisierungsserver SRV-HV01 in Rack 02 meldet seit heute früh „Redundanz verloren“, Netzteil 2 ist ausgefallen
## (Ausgangsspannung), Netzteil 1 trägt die Last allein. Methode: Fernwartung lesen (welches Netzteil?), Rücktür auf,
## am richtigen Netzteil das Kaltgerätekabel ziehen, Hot-Swap-Netzteil tauschen (gleicher Typ PS-800P), Kabel wieder an
## PDU B (Netz), Fernwartung: vollständig redundant, PDU A und B tragen je die halbe Last. Fallen: Kabel am noch
## laufenden Netzteil 1 ziehen (Server hart aus), 550-W-Netzteil aus dem Lager (Typ passt nicht), beide Netzteile an
## dieselbe PDU, Server herunterfahren, USV „zum Test“ ausschalten (Fangfrage). Fehlerbild: srv-psu-redundanz.
## Koordinaten: Serverraum (Weltkoordinaten), Rack 02 = Serverraum.rack, Server = Rack42.hv01 (HE 6–7).

const FRAGEN_78 := [
	{"id": "was", "frage": "Was genau meldet der Server?",
		"antwort": "Die Lampe vorne am SRV-HV01 leuchtet gelb, und die Fernwartung hat um kurz nach fünf eine Mail geschickt: Redundanz verloren.",
		"notiz": "Status-LED gelb, Meldung der Fernwartung: Netzteil-Redundanz verloren (seit ca. 05:12)."},
	{"id": "aus", "frage": "Darf der Server für den Tausch aus?",
		"antwort": "Auf keinen Fall, da laufen alle virtuellen Maschinen drauf. Der hat doch extra zwei Netzteile, oder?",
		"notiz": "Kein Wartungsfenster: Hot-Swap-Netzteil im laufenden Betrieb tauschen."},
	{"id": "ersatz", "frage": "Gibt es ein Ersatznetzteil?",
		"antwort": "Im Karton auf dem Rollwagen im Serverraum. Da liegt auch noch ein älteres aus dem Lager, nimm das passende.",
		"notiz": "Karton auf dem Rollwagen: PS-800P (passend) und ein 550-W-Netzteil aus dem Lager."},
	{"id": "garantie", "frage": "Hat der Server noch Garantie?",
		"antwort": "Ja, Vor-Ort-Garantie bis 2028. Das kaputte Netzteil geht als Garantiefall zurück an Kronwerk.",
		"notiz": "Garantie bis 2028: defektes Netzteil per RMA zurück an den Hersteller."},
	# Fangfrage
	{"id": "usv", "falle": true, "frage": "Soll ich zum Test kurz die USV ausschalten?",
		"antwort": "Bloß nicht! Die USV speist PDU A – und an der hängt gerade das einzige Netzteil, das noch läuft.",
		"notiz": "Falle: Mit einem Netzteil hängt der Server nur an einem Strang. Stromkreise nie „zum Test“ abschalten."},
]

const ZEILEN_78 := [
	{"id": "fa", "text": "Meldung: SRV-HV01 meldet Netzteil-Redundanz verloren (Status-LED gelb)"},
	{"id": "befund", "text": "Befund: Fernwartung zeigt Netzteil 2 Fehler (Ausgang), Netzteil 1 OK an PDU A, Server läuft"},
	{"id": "sicherung", "text": "PDU B ohne Strom, Sicherung im Verteiler zurückgesetzt"},
	{"id": "tausch", "text": "Netzteil 2 im laufenden Betrieb gegen PS-800P getauscht, Kabel wieder an PDU B"},
	{"id": "test1", "text": "Test: Fernwartung zeigt beide Netzteile OK, vollständig redundant, Last auf PDU A und B verteilt"},
	{"id": "aus", "text": "Server für den Tausch heruntergefahren"},
	{"id": "kunde", "text": "Werkstattleitung informiert: defektes Netzteil als Garantiefall (RMA) zurück an den Hersteller"},
]

var raum: Serverraum = null
var rack: Rack42 = null
var srv: RackServer = null
var bmc_gelesen := false
var ausfall := false           ## Server hart aus (falsches Kabel gezogen)
var herunter := false          ## Server geordnet heruntergefahren
var falsch_eingesetzt := false ## 550-W-Netzteil eingesetzt
var _karton: Clickable


func _init() -> void:
	last_line = "Moin! Der SRV-HV01 im Serverraum leuchtet gelb, die Fernwartung meldet „Redundanz verloren“. Schau bitte nach – aber der Server muss laufen!"


func auftrag_id() -> String:
	return "7.8"


func titel() -> String:
	return "Auftrag 7.8: „Netzteil-Redundanz verloren“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_78


func ticket_zeilen() -> Array:
	return ZEILEN_78


func ticket_nr() -> String:
	return "#20261224-78"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der Virtualisierungsserver im Serverraum meldet ein ausgefallenes Netzteil.", "farbe": Color(0.25, 0.35, 0.3)}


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
	srv = rack.hv01
	srv.psu[1]["defekt"] = true
	srv._war_redundant = false
	srv.vorrat = [
		{"da": true, "defekt": false, "watt": 800, "teil": RackServer.NETZTEIL["teil"]},
		{"da": true, "defekt": false, "watt": 550, "teil": "PS-550G (550 W, 80 PLUS Gold, aus dem Lager)"},
	]
	srv.ereignisse = [
		["23.12. 22:00", "Nachtsicherung gestartet"],
		["05:12", "Netzteil 2: Fehler – Ausgangsspannung außerhalb der Toleranz"],
		["05:12", "Netzteil-Redundanz verloren"],
		["05:13", "E-Mail an werkstatt@ gesendet"],
	]
	_karton = Clickable.new()
	_karton.display_name = "Karton: Ersatznetzteile"
	_karton.position = Serverraum.WAGEN_POS + Vector3(0, Serverraum.WAGEN_H, 0.1)
	raum.add_child(_karton)
	Build.box(_karton, Vector3(0.35, 0.16, 0.3), Vector3(0, 0.08, 0), Color(0.62, 0.48, 0.3))
	var l := Build.label(_karton, "Kronwerk PS-800P · Lager", Vector3(0, 0.161, 0), 24, Color(0.15, 0.12, 0.1), 0.0008)
	l.rotation_degrees.x = -90
	Build.collider(_karton, Vector3(0.35, 0.16, 0.3), Vector3(0, 0.08, 0))
	_karton.prompt_cb = func(_p): return "Karton: Ersatznetzteile – [F] Inhalt ansehen"
	_karton.inspect_cb = func(): return _karton_text()


func _karton_text() -> String:
	if srv == null or srv.vorrat.is_empty():
		return "Karton ist leer."
	var t := "Im Karton:\n"
	for q in srv.vorrat:
		t += "- %s\n" % q["teil"]
	return t + "Typenschild am Server: Netzteile %s. Beide Netzteile müssen gleich sein." % RackServer.NETZTEIL["teil"]


func _exit_tree() -> void:
	super()
	if is_instance_valid(_karton):
		_karton.queue_free()


func server_stromlos(s: RackServer) -> void:
	if s == srv and not ausfall:
		ausfall = true
		malus.append([-25, "SRV-HV01 hart ausgeschaltet: Kabel am letzten laufenden Netzteil gezogen."])
		log_event("SRV-HV01 hart aus (kein Netzteil versorgt)")


func server_taste(s: RackServer, ist_an: bool) -> void:
	if s != srv:
		return
	if not ist_an and not herunter:
		herunter = true
		malus.append([-10, "Server ohne Not heruntergefahren: Hot-Swap-Netzteile tauscht man im Betrieb."])
	log_event("SRV-HV01 %s" % ("eingeschaltet" if ist_an else "ausgeschaltet"))


func server_psu(s: RackServer, i: int, ein: bool, q: Dictionary) -> void:
	if s != srv:
		return
	if ein:
		if int(q["watt"]) != RackServer.WATT and not falsch_eingesetzt:
			falsch_eingesetzt = true
			malus.append([-10, "Falsches Netzteil (550 W) eingesetzt: Typ passt nicht zum Server."])
		log_event("Netzteil %d eingesetzt: %s" % [i + 1, q["teil"]])
	else:
		log_event("Netzteil %d herausgezogen%s" % [i + 1, " (defekt)" if q["defekt"] else ""])


func werkstatt_pc_optionen() -> Array:
	return [["Fernwartung SRV-HV01 (https://10.99.0.21): Stromversorgung, Ereignisse", bmc]]


func bmc() -> void:
	Game.add_time(20, "sicht")
	if srv == null:
		return
	if not bmc_gelesen and srv.psu[1]["defekt"] and srv.psu[1]["da"]:
		bmc_gelesen = true
		log_event("Fernwartung gelesen: Netzteil 2 Fehler, Netzteil 1 OK")
	var t := srv.bmc_text()
	t += "\nZuordnung (laut Kabel)\n"
	for i in 2:
		var pp = srv.pdu_port(i)
		t += "Netzteil %d: %s\n" % [i + 1, ("PDU %s Steckdose %s" % [rack.pdu_von(pp), pp.short_label]) if pp else "–"]
	Game.hud.show_dialog("Werkstatt-PC · Fernwartung SRV-HV01", t, [
		["Aktualisieren", bmc],
		["Schließen", func(): Game.hud.close_dialog()]], "", "BMC")


func _behoben() -> bool:
	return srv != null and srv.redundant() and srv.an


func _ursache_bekannt() -> bool:
	return bmc_gelesen


func informieren_text() -> String:
	return "Meister Schröder informieren (Tausch, Garantiefall)"


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Wieder grün – und kein Ausfall. Das defekte Netzteil schicke ich als Garantiefall an Kronwerk."
	log_event("Werkstattleitung informiert (RMA)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return super()
	if srv == null:
		return ""
	if not bmc_gelesen:
		return "Fernwartung von SRV-HV01 am Werkstatt-PC (Stehpult) lesen: Welches Netzteil ist ausgefallen?"
	if srv.psu[1]["da"] and srv.psu[1]["defekt"]:
		return "Serverraum, Rack 02 hinten: Kabel von Netzteil 2 abziehen, Netzteil 2 entriegeln und herausziehen."
	if not srv.psu[1]["da"]:
		return "Ersatznetzteil aus dem Karton (gleicher Typ PS-800P) in Schacht 2 einschieben."
	if not srv.redundant():
		return "Kaltgerätekabel wieder in Netzteil 2 stecken (PDU B) – Fernwartung prüfen."
	if rack.tuer_hinten_offen:
		return "Rücktür von Rack 02 schließen, Fernwartung kontrollieren."
	return "Dokumentieren [N], Meister Schröder Rückmeldung geben."


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not bmc_gelesen:
		return "Die Fernwartung zeigt je Netzteil den Zustand. Erst wissen, welches kaputt ist – sonst ziehst du das falsche."
	if srv.psu[1]["defekt"]:
		return "Gelbe LED = Netzteil 2. Nur dessen Kabel ziehen: Netzteil 1 trägt den Server allein."
	return "Neues Netzteil: gleicher Typ wie das andere. Danach Kabel an PDU B, damit A (USV) und B (Netz) getrennt versorgen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return bmc_gelesen
		"tausch":
			return _behoben() and not ausfall and srv.getrennt_versorgt()
		"test1":
			return _behoben() and srv.getrennt_versorgt() and bmc_gelesen
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("tausch", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var getrennt: bool = srv != null and srv.getrennt_versorgt()
	var silver: bool = bronze and getrennt and not ausfall and not herunter and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and bmc_gelesen and doc.get("befund", false) and asked.has("aus") and informed and not rack.tuer_hinten_offen and not falsch_eingesetzt and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Beide Netzteile liefern, Server läuft (redundant)"],
		[getrennt, "Netzteil 1 an PDU A, Netzteil 2 an PDU B (getrennte Stromkreise)"],
		[not ausfall and not herunter, "Kein Ausfall: im laufenden Betrieb getauscht"],
		[doc_core and false_claims.is_empty() and doc.get("test1", false), "Ticket: Tausch und Funktionstest dokumentiert, keine falschen Angaben"],
		[bmc_gelesen and doc.get("befund", false) and asked.has("aus") and not falsch_eingesetzt, "Sonderleistung: Befund belegt, Betrieb abgesprochen, passendes Netzteil"],
		[rack != null and not rack.tuer_hinten_offen, "Rücktür geschlossen"],
		[informed, "Werkstattleitung informiert (Garantiefall)"],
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
	var s := "Fragen: was meldet der Server, darf er aus (nein), Ersatz da, Garantie. "
	s += "Werkstatt-PC > Fernwartung SRV-HV01: Netzteil 2 Fehler, Netzteil 1 OK an PDU A. "
	s += "Serverraum, Rücktür Rack 02: Die gelbe LED sitzt an Netzteil 2 – nur dieses Kabel ziehen, Entriegelung drücken, Netzteil herausziehen. "
	s += "Aus dem Karton das gleiche Modell PS-800P einschieben (nicht das 550-W-Netzteil aus dem Lager), Kabel wieder einstecken: PDU B, damit USV-Strang A und Netz-Strang B getrennt bleiben. "
	s += "Fernwartung: beide OK, vollständig redundant. Rücktür zu, Ticket, Rückmeldung: defektes Netzteil als Garantiefall (RMA)."
	return s
