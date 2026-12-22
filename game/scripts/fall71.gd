class_name Fall71
extends FallAdmin
## Auftrag 7.1: „Server meldet defektes Laufwerk“ – interner Auftrag (Kapitel 7 Server): Der Rackserver RS-220
## (Dateiablage fs01) meldet per Fernwartung (BMC) ein ausgefallenes Laufwerk; das RAID 6 läuft „Degraded“.
## Methode: Fernwartung am Werkstatt-PC (Ereignisprotokoll, Laufwerksliste mit Seriennummer), Laufwerk
## identifizieren (blaue LED), im laufenden Betrieb genau dieses Laufwerk ziehen (Hot-Swap), Ersatz einsetzen,
## Rebuild abwarten, Status „Optimal“ prüfen. Falle: Server herunterfahren und alle Platten neu stecken.
## Fehlerbild: srv-raid-laufwerk. Koordinaten: Einschübe im Serverschrank (ServerRaid, Kind des Racks).

const SLOT := 4   ## Einschub 5 ist ausgefallen

const FRAGEN_71 := [
	{"id": "was", "frage": "Was genau meldet der Server?",
		"antwort": "Heute früh kam eine Mail von der Fernwartung: „Physical Disk Failed“. Und am Schrank leuchtet was rot.",
		"notiz": "BMC-Meldung: Laufwerk ausgefallen, rote LED an einem Einschub."},
	{"id": "laeuft", "frage": "Läuft die Dateiablage noch?",
		"antwort": "Ja, alles geht ganz normal. Muss ich mir Sorgen machen?",
		"notiz": "fs01 erreichbar: RAID 6 läuft ohne Datenverlust weiter (Degraded), Redundanz ist aber reduziert."},
	{"id": "ersatz", "frage": "Haben wir ein Ersatzlaufwerk da?",
		"antwort": "Im Ersatzteilkoffer am Schrank liegt eins, 2,4 TB SAS, extra dafür gekauft.",
		"notiz": "Ersatzlaufwerk 2,4 TB SAS im Ersatzteilkoffer vorhanden."},
	# Fangfrage
	{"id": "aus", "falle": true, "frage": "Ich fahre den Server runter und stecke alle Platten einmal neu, okay?",
		"antwort": "Alle? Und dann weiß keiner mehr, welche wo saß …",
		"notiz": "Falle: Hot-Swap ist genau dafür da. Nur das ausgefallene Laufwerk tauschen, Server bleibt an."},
]

const ZEILEN_71 := [
	{"id": "fa", "text": "Meldung: BMC RS-220 „Physical Disk Failed“, RAID 6 Degraded"},
	{"id": "befund", "text": "Befund: Ereignisprotokoll – Laufwerk 5 (SN S4K1A7Q4) ausgefallen; per Identifizieren-LED zugeordnet"},
	{"id": "neu", "text": "Server heruntergefahren und alle Laufwerke neu gesteckt"},
	{"id": "inst", "text": "Laufwerk 5 im laufenden Betrieb gegen Ersatz 2,4 TB SAS getauscht (Hot-Swap)"},
	{"id": "test1", "text": "Test: Rebuild abgeschlossen, virtuelles Laufwerk „Optimal“"},
	{"id": "kunde", "text": "Werkstattleitung informiert: Ersatzlaufwerk nachbestellen, defektes zur RMA"},
]

var raid: ServerRaid = null
var log_gelesen := false
var identifiziert := false
var optimal_geprueft := false


func _init() -> void:
	last_line = "Moin! Die Fernwartung vom Server hat heute früh Alarm geschlagen. Da leuchtet was rot im Schrank."


func auftrag_id() -> String:
	return "7.1"


func titel() -> String:
	return "Auftrag 7.1: „Server meldet defektes Laufwerk“"


func richtzeit() -> float:
	return 3600.0


func fragen() -> Array:
	return FRAGEN_71


func ticket_zeilen() -> Array:
	return ZEILEN_71


func ticket_nr() -> String:
	return "#20261222-71"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der Server meldet ein defektes Laufwerk.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


## Werkstatt-PC steht auf Werkbank 2 (wird nicht gebraucht), Laufwerk 5 im Server ist ausgefallen.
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
		raid = ServerRaid.new()
		Game.net.rack.add_child(raid)
		raid.zustand[SLOT] = "defekt"
		raid._leds_setzen()


func _exit_tree() -> void:
	super()
	if is_instance_valid(raid):
		raid.queue_free()


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir. Die Fernwartung erreichst du am Werkstatt-PC, der Server steckt im Schrank."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Fernwartung am Werkstatt-PC (Stehpult), Server im Schrank links." % ticket_nr())


func _getauscht() -> bool:
	return raid != null and not "defekt" in raid.zustand and raid.zustand[SLOT] in ["rebuild", "ok"] and raid.seriennr[SLOT] != ServerRaid.SERIEN[SLOT]


func _optimal() -> bool:
	return raid != null and raid.status() == "Optimal"


func raid_gezogen(i: int, war: String) -> void:
	if war != "defekt":
		malus.append([-15, "Gesundes Laufwerk %d gezogen: RAID %s, die Redundanz war weg." % [i + 1, raid.status()]])


func raid_fertig() -> void:
	pass


## Fernwartung (BMC) am Werkstatt-PC.
func werkstatt_pc_optionen() -> Array:
	return [["Fernwartung RS-220 (BMC, https://10.99.0.5): Speicher und Ereignisse", bmc]]


func bmc() -> void:
	add_time(30)
	var st := raid.status()
	if "defekt" in raid.zustand and not log_gelesen:
		log_gelesen = true
	if st == "Optimal" and _getauscht():
		optimal_geprueft = true
	var t := "Fernwartung RS-220 · Speicher · Controller RAID-8i\n\nVirtuelles Laufwerk 0: RAID 6, 8 × 2,4 TB, Status: %s\n\n" % st
	for i in ServerRaid.SLOTS:
		var z: String = raid.zustand[i]
		var name_: String = {"ok": "Online", "defekt": "AUSGEFALLEN", "leer": "fehlt", "rebuild": "Rebuild"}[z]
		t += "Laufwerk %d · SN %s · %s\n" % [i + 1, raid.seriennr[i] if z != "leer" else "–", name_]
	t += "\nEreignisprotokoll:\n21.12. 23:12  Laufwerk 5 (SN S4K1A7Q4): Predictive Failure (Medienfehler steigen)\n22.12. 05:47  Laufwerk 5 (SN S4K1A7Q4): Failed – aus dem Verbund genommen\n22.12. 05:47  Virtuelles Laufwerk 0: Degraded"
	var opts: Array = []
	for i in ServerRaid.SLOTS:
		if raid.zustand[i] == "defekt":
			var slot := i
			opts.append(["Laufwerk %d identifizieren (blaue LED blinkt)" % (i + 1), func(): identifizieren(slot)])
	opts.append(["Aktualisieren", bmc])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC · Fernwartung RS-220", t, opts, "", "BMC")


func identifizieren(i: int) -> void:
	raid.identifiziert = i
	identifiziert = true
	add_time(10)
	log_event("BMC: Laufwerk %d identifizieren" % (i + 1))
	Game.msg("Fernwartung: Einschub %d blinkt jetzt blau." % (i + 1))
	Game.hud.close_dialog()


func _ursache_bekannt() -> bool:
	return log_gelesen or _getauscht()


func informieren_text() -> String:
	return "Hinweis: Ersatzlaufwerk nachbestellen, defektes zur RMA"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Ich bestelle gleich ein neues Ersatzlaufwerk. Und das alte geht zurück an den Händler. Danke!"
	log_event("Werkstattleitung informiert (Ersatz nachbestellen, RMA)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was meldet der Server?"
	if not log_gelesen and not _getauscht():
		return "Fernwartung am Werkstatt-PC (Stehpult): Speicher und Ereignisprotokoll ansehen."
	if not _getauscht():
		return "Ausgefallenes Laufwerk im Schrank tauschen (Hot-Swap, Server bleibt an)."
	if not _optimal():
		return "Rebuild abwarten ([Z] Zeitraffer), Status in der Fernwartung."
	if not optimal_geprueft:
		return "In der Fernwartung prüfen: virtuelles Laufwerk „Optimal“."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was meldet er, läuft die Ablage noch, gibt es Ersatz?"
	if not log_gelesen and not _getauscht():
		return "Die Fernwartung (BMC) zeigt, welches Laufwerk mit welcher Seriennummer ausgefallen ist."
	if not _getauscht():
		return "„Identifizieren“ lässt den richtigen Einschub blau blinken. Nur dieses Laufwerk ziehen, dann Ersatz einsetzen – der Server bleibt an."
	if not _optimal():
		return "Der Rebuild dauert. [Z] spult vor, die gelbe LED blinkt bis zum Ende."
	return "Fernwartung: „Optimal“ prüfen, dann Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return log_gelesen and identifiziert
		"inst":
			return _getauscht()
		"test1":
			return optimal_geprueft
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
	var sauber: bool = raid != null and raid.gezogen_gesund == 0
	var bronze: bool = _getauscht()
	var silver: bool = bronze and _optimal() and optimal_geprueft and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and log_gelesen and identifiziert and sauber and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Ausgefallenes Laufwerk getauscht"],
		[_optimal() and optimal_geprueft, "Funktionstest: Rebuild abgeschlossen, „Optimal“ geprüft"],
		[doc_core, "Ticket: Meldung und Tausch dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[log_gelesen and identifiziert and doc.get("befund", false), "Sonderleistung: Ereignisprotokoll und Identifizieren-LED genutzt"],
		[sauber, "Kein gesundes Laufwerk gezogen"],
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
	var s := "Fragen: was meldet er, läuft die Ablage noch (RAID 6 Degraded, keine Daten weg), gibt es Ersatz? Nicht herunterfahren und alles neu stecken. "
	s += "Fernwartung am Werkstatt-PC: Laufwerk 5, SN S4K1A7Q4, Failed. „Identifizieren“: Einschub 5 blinkt blau, LED rot. "
	s += "Im laufenden Betrieb genau dieses Laufwerk ziehen, Ersatz einsetzen: Rebuild startet (gelbe LED). Nach dem Rebuild in der Fernwartung „Optimal“ prüfen. "
	s += "Ticket mit Seriennummer, Meister: Ersatz nachbestellen, defektes Laufwerk zur RMA."
	return s
