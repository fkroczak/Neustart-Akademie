class_name Fall74
extends FallAdmin
## Auftrag 7.4: „Server meldet Lüfterfehler“ – interner Auftrag (Kapitel 7 Server): Lüftermodul 3 des RS-220
## steht (Lagerschaden), die Fernwartung meldet „Fan Redundancy Lost“. Die Werkbänke ziehen gerade Images vom
## Server, er darf nicht ausgehen. Methode: Fernwartung lesen (Lüfter 3: 0 U/min), Server im Betrieb auf den
## Schienen herausziehen, ESD-Armband, Deckel ab (Intrusion-Meldung ist erwartet), Lüftermodul 3 am orangen Griff
## tauschen, Deckel binnen zwei Minuten wieder zu (Luftführung), einschieben, Redundanz prüfen.
## Fallen: herunterfahren (Ausfallzeit), falschen Lüfter ziehen, Deckel zu lange offen (Schutzabschaltung).
## Fehlerkatalog: srv-luefter. Koordinaten: Server im Schrank (ServerHw).

const DEFEKT := 2   ## Lüfter 3

const FRAGEN_74 := [
	{"id": "was", "frage": "Was meldet der Server?",
		"antwort": "Mail von der Fernwartung: „Fan 3 failure – Fan Redundancy Lost“. Er läuft aber, nur lauter als sonst.",
		"notiz": "BMC: Lüfter 3 ausgefallen, Lüfterredundanz verloren; Server läuft, übrige Lüfter drehen hoch."},
	{"id": "aus", "frage": "Darf der Server für den Tausch kurz aus?",
		"antwort": "Lieber nicht – drei Werkbänke ziehen gerade Images vom Server. Die Lüfter sind doch Hot-Swap, oder?",
		"notiz": "Keine Ausfallzeit: Hot-Swap-Lüfter im laufenden Betrieb tauschen."},
	{"id": "ersatz", "frage": "Haben wir ein Ersatz-Lüftermodul?",
		"antwort": "Ja, oben auf dem Schrank im Ersatzteilkarton.",
		"notiz": "Ersatz-Lüftermodul im Karton auf dem Serverschrank."},
	# Fangfrage
	{"id": "runter", "falle": true, "frage": "Ich fahre ihn trotzdem schnell runter, dann kann ich in Ruhe tauschen, okay?",
		"antwort": "Und die drei Images brechen ab? Dafür hat der Server doch Hot-Swap-Lüfter …",
		"notiz": "Falle: Unnötige Ausfallzeit. Hot-Swap heißt: im Betrieb tauschen, aber zügig."},
]

const ZEILEN_74 := [
	{"id": "fa", "text": "Meldung: BMC RS-220 „Fan 3 failure – Fan Redundancy Lost“"},
	{"id": "befund", "text": "Befund: Fernwartung – Lüfter 3 mit 0 U/min, Lüfter 1, 2, 4 drehen hoch; Lüfter-LED 3 gelb"},
	{"id": "aus", "text": "Server für den Tausch heruntergefahren"},
	{"id": "inst", "text": "Lüftermodul 3 im laufenden Betrieb getauscht (Hot-Swap), Deckel nach unter 2 min wieder geschlossen"},
	{"id": "test1", "text": "Test: Fernwartung alle Lüfter in Ordnung, Redundanz wiederhergestellt, Server eingeschoben"},
	{"id": "kunde", "text": "Werkstattleitung informiert: defektes Modul zur RMA, Intrusion-Meldung erklärt"},
]

var hw: ServerHw = null
var log_gelesen := false
var geprueft := false
var ausgeschaltet := false     ## Ausfallzeit (herunterfahren, hart aus oder Schutzabschaltung)
var thermik := false
var falsch_gezogen := false
var esd_ok := true


func _init() -> void:
	last_line = "Moin! Der Server mailt was von Lüfter 3. Läuft noch, ist aber lauter geworden."


func auftrag_id() -> String:
	return "7.4"


func titel() -> String:
	return "Auftrag 7.4: „Server meldet Lüfterfehler“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_74


func ticket_zeilen() -> Array:
	return ZEILEN_74


func ticket_nr() -> String:
	return "#20261222-74"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der Server meldet einen Lüfterfehler.", "farbe": Color(0.25, 0.35, 0.3)}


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
		hw = ServerHw.new()
		hw.baue(Game.net.rack)
		for s in ["A1", "A2", "B1", "B2"]:
			hw.bestueckung[s] = "rdimm16"
		hw.luefter[DEFEKT] = "defekt"
		hw.luefter_vorrat = 1
		hw.zustand = "an"
		hw.ereignisse = [["06:12", "Lüfter 3: Drehzahl unter Grenzwert (1200 U/min)"], ["06:14", "Lüfter 3: 0 U/min – Fan failure"], ["06:14", "Lüfterredundanz verloren (Fan Redundancy Lost)"]]
		hw._aktualisieren()


func _exit_tree() -> void:
	super()
	if is_instance_valid(hw):
		hw.queue_free()


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir. Fernwartung am Werkstatt-PC, der Server steckt im Schrank links. Aber bitte nicht ausschalten!"
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Fernwartung am Werkstatt-PC (Stehpult), Server im Schrank links." % ticket_nr())


func server_deckel_im_betrieb() -> bool:
	return true


func server_zustand(z: String) -> void:
	geprueft = false
	if z == "aus" and not ausgeschaltet:
		ausgeschaltet = true
		log_event("Server aus – Ausfallzeit für die Werkbänke")


func server_thermik() -> void:
	thermik = true
	malus.append([-15, "Deckel zu lange offen: thermische Schutzabschaltung, Images abgebrochen."])


func server_luefter(i: int, alt: String, _neu: String) -> void:
	geprueft = false
	if alt == "ok" and not falsch_gezogen:
		falsch_gezogen = true
		malus.append([-10, "Gesundes Lüftermodul %d gezogen: nur noch zwei Lüfter." % (i + 1)])
	if not EsdArmband.angelegt and esd_ok:
		esd_ok = false


func _behoben() -> bool:
	return hw != null and hw.zustand == "an" and hw.luefter.count("ok") == 4


func _sauber() -> bool:
	return _behoben() and not hw.deckel_offen and not hw.ausgezogen


func werkstatt_pc_optionen() -> Array:
	return [["Fernwartung RS-220 (BMC, https://10.99.0.5): Lüfter, Temperaturen, Ereignisse", bmc]]


func bmc() -> void:
	add_time(30)
	var st := "Aus (Standby)" if hw.zustand == "aus" else ("Läuft – in Ordnung" if hw.luefter.count("ok") == 4 and not hw.deckel_offen else "Läuft – WARNUNG")
	var t := "Fernwartung RS-220 · Systemstatus: %s\n\nLüfter:\n" % st
	for i in 4:
		var d := hw.drehzahl(i)
		var z: String = hw.luefter[i]
		t += "  Lüfter %d  %s  %s\n" % [i + 1, ("%d U/min" % d) if d > 0 else "0 U/min", {"ok": "OK", "defekt": "FEHLER", "leer": "nicht vorhanden"}[z] if hw.zustand != "aus" else "–"]
	var red := hw.luefter.count("ok") == 4
	t += "Lüfterredundanz: %s\n" % ("Voll redundant" if red else "VERLOREN")
	if hw.zustand == "an":
		t += "Temperaturen: Einlass 23 °C, CPU 1 %d °C, CPU 2 %d °C\n" % ([54, 52] if red else [63, 60])
	t += "Gehäuse: %s\n\nEreignisprotokoll:\n" % ("OFFEN (Intrusion)" if hw.deckel_offen else "geschlossen")
	for e in hw.ereignisse:
		t += "%s  %s\n" % [e[0], e[1]]
	if not log_gelesen and hw.luefter[DEFEKT] == "defekt":
		log_gelesen = true
		log_event("Fernwartung: Lüfter 3 mit 0 U/min, Redundanz verloren gelesen")
	if _sauber():
		geprueft = true
		log_event("Fernwartung: alle Lüfter in Ordnung, voll redundant")
	var opts: Array = []
	if hw.zustand == "aus":
		opts.append(["Einschalten", func():
			hw.einschalten()
			bmc()])
	opts.append(["Aktualisieren", bmc])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC · Fernwartung RS-220", t, opts, "", "BMC")


func _ursache_bekannt() -> bool:
	return log_gelesen


func informieren_text() -> String:
	return "Meister Schröder informieren (RMA, Intrusion-Meldung)"


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Läuft wieder leise. Das alte Modul schicke ich ein – und die Intrusion-Mail ignoriere ich diesmal. Danke!"
	log_event("Werkstattleitung informiert (RMA, Intrusion-Meldung)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return super()
	if not log_gelesen:
		return "Fernwartung am Werkstatt-PC (Stehpult): welcher Lüfter?"
	if hw.zustand == "aus":
		return "Server ist aus – einschalten ([R] an der Front oder Fernwartung)."
	if hw.luefter.count("ok") < 4:
		if not hw.ausgezogen:
			return "Server im Betrieb auf den Schienen herausziehen ([E] an der Front)."
		if not hw.deckel_offen:
			return "ESD-Armband anlegen, Deckel abnehmen – im Betrieb, zügig arbeiten."
		return "Lüftermodul 3 (LED gelb) am orangen Griff herausziehen, Ersatz aus dem Karton einsetzen."
	if hw.deckel_offen:
		return "Deckel sofort wieder aufsetzen (Luftführung)."
	if hw.ausgezogen:
		return "Server einschieben."
	if not geprueft:
		return "Fernwartung: alle Lüfter in Ordnung, Redundanz wiederhergestellt?"
	return "Dokumentieren [N], Meister Schröder Rückmeldung geben."


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not log_gelesen:
		return "Die Fernwartung zeigt Drehzahlen je Lüfter. Erst schauen, welcher steht – dann erst den Server anfassen."
	if hw.luefter.count("ok") < 4:
		return "Orange Griffe = Hot-Swap: Lüfter dürfen im Betrieb getauscht werden. Mit offenem Deckel fehlt aber die Luftführung – nach etwa 2 min schaltet der Server ab."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return log_gelesen
		"aus":
			return ausgeschaltet
		"inst":
			return _behoben() and not ausgeschaltet
		"test1":
			return geprueft and _sauber()
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and (doc.get("inst", false) or doc.get("aus", false))
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _sauber() and geprueft and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and not ausgeschaltet and not falsch_gezogen and esd_ok and log_gelesen and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Alle vier Lüfter laufen, Server an"],
		[_behoben() and _sauber(), "Deckel zu, Server eingeschoben"],
		[geprueft, "Fernwartung: Redundanz wiederhergestellt geprüft"],
		[doc_core, "Ticket: Meldung und Tausch dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[not ausgeschaltet, "Ohne Ausfallzeit (Hot-Swap im Betrieb)"],
		[not falsch_gezogen and esd_ok, "Nur das defekte Modul gezogen, mit ESD-Armband"],
		[log_gelesen and doc.get("befund", false), "Sonderleistung: Lüfter in der Fernwartung bestimmt"],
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
	var s := "Fragen: Meldung, ob der Server aus darf (nein), Ersatz vorhanden. Nicht herunterfahren. "
	s += "Werkstatt-PC > Fernwartung: Lüfter 3 0 U/min, Redundanz verloren. Server im Betrieb auf den Schienen herausziehen, ESD-Armband, Deckel ab (Intrusion-Meldung ist erwartet). "
	s += "Lüftermodul 3 (gelbe LED) am orangen Griff ziehen, Ersatz einsetzen – dreht sofort an. Deckel binnen 2 min zu, einschieben. "
	s += "Fernwartung: alle Lüfter OK, voll redundant. Ticket, Rückmeldung: Modul zur RMA, Intrusion-Meldung erklärt."
	return s
