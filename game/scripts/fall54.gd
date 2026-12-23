class_name Fall54
extends FallAdmin
## Auftrag 5.4: „Das ganze Netz steht“ – interner Auftrag: Seit dem Aufräumen an Werkbank 1 geht in der Werkstatt
## nichts mehr: kein Server, kein Internet. Ein Azubi hat ein übriges Patchkabel von Dose WB1-2 in Dose WB1-3
## gesteckt; beide Dosen sind im Schrank auf den Switch rangiert (Port 2 und 3). Auf dem Switch ist Spanning Tree
## abgeschaltet: Schleife, Broadcast-Sturm, alle Port-LEDs flackern. Methode: ping (Zeitüberschreitung überall),
## Switch-Konsole (Zähler, MAC-Flapping Port 2/3), Patchpanel 2/3 zu den Dosen verfolgen, Kabel ziehen,
## RSTP aktivieren, ping. Falle: Switch neu starten. Fehlerkatalog: net-schleife.
## Koordinaten: Werkstatt-PC am Stellplatz von Werkbank 2, Schleifenkabel auf Werkbank 1.

const FRAGEN_54 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Gar nichts. Kein Server, kein Internet, der Drucker auch nicht. Auf allen Plätzen.",
		"notiz": "Totalausfall im Werkstatt-VLAN auf allen Plätzen: Fehler zentral (Switch/Netz), nicht an einem PC."},
	{"id": "seit", "frage": "Seit wann, was ist vorher passiert?",
		"antwort": "Seit etwa zehn Uhr. Kurz davor hat Jonas an Werkbank 1 aufgeräumt und Kabel eingesteckt.",
		"notiz": "Kurz vor dem Ausfall wurden an Werkbank 1 Kabel umgesteckt."},
	{"id": "lampen", "frage": "Ist am Switch etwas auffällig?",
		"antwort": "Da blinkt alles wie verrückt. Sonst leuchten die Lämpchen ruhig.",
		"notiz": "Alle Port-LEDs flackern im Gleichtakt: typisch für einen Broadcast-Sturm."},
	# Fangfrage
	{"id": "neustart", "falle": true, "frage": "Ich starte einfach den Switch neu, das hilft meistens, okay?",
		"antwort": "Hab ich schon zweimal gemacht. Zwei Minuten geht es, dann steht wieder alles.",
		"notiz": "Falle: Ein Neustart löscht nur die Tabellen, die Schleife bleibt und der Sturm kommt sofort zurück."},
]

const ZEILEN_54 := [
	{"id": "fa", "text": "Anfrage: Totalausfall Werkstattnetz (Server, Internet, Drucker) auf allen Plätzen"},
	{"id": "befund", "text": "Befund: Broadcast-Sturm, MAC-Flapping zwischen Switch-Port 2 und 3 – Schleife über Dosen WB1-2 und WB1-3"},
	{"id": "neustart", "text": "Switch neu gestartet, Fehler behoben"},
	{"id": "switch", "text": "Switch getauscht"},
	{"id": "inst", "text": "Patchkabel zwischen Dose WB1-2 und WB1-3 entfernt"},
	{"id": "stp", "text": "Schleifenschutz: Spanning Tree (RSTP) auf dem Switch aktiviert"},
	{"id": "test1", "text": "Test: ping fs01 und ping auf das Internet erfolgreich, Port-LEDs ruhig"},
	{"id": "kunde", "text": "Werkstattleitung informiert: Dosen nie untereinander verbinden, Spanning Tree bleibt an"},
]

var schleifen_kabel: Cable = null
var konsole_gelesen := false  ## Switch-Konsole während des Sturms ausgewertet
var nachgestellt := false     ## ping im Sturm: Zeitüberschreitung gesehen
var nachher := false          ## ping fs01 nach der Behebung
var rstp_an := false


func _init() -> void:
	last_line = "Moin! Bei uns geht gar nichts mehr. Kein Server, kein Internet, nichts!"


func auftrag_id() -> String:
	return "5.4"


func titel() -> String:
	return "Auftrag 5.4: „Das ganze Netz steht“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_54


func ticket_zeilen() -> Array:
	return ZEILEN_54


func ticket_nr() -> String:
	return "#20261222-54"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Seit zehn Uhr steht das ganze Netz.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


## Werkstatt-PC auf Werkbank 2 an Dose WB2-1; Schleife Dose WB1-2 <-> WB1-3, beide auf den Switch rangiert.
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
	if Game.net == null or Game.net.rack == null:
		return
	var rk: ServerRack = Game.net.rack
	var b1: Workbench = Game.benches[0]
	for j in [1, 2]:
		var n := int(b1.duct.jacks[j].get_meta("panel"))
		if rk.panel[n - 1].plug == null and rk.switch_ports[n - 1].plug == null:
			rk._cable(rk.panel[n - 1], rk.switch_ports[n - 1], Color(0.15, 0.35, 0.8), 0.35)
	schleifen_kabel = b1.spawn_patch(null)
	b1.duct.jacks[1].try_insert(schleifen_kabel.plug_a)
	b1.duct.jacks[2].try_insert(schleifen_kabel.plug_b)
	Game.net.stp = false


func _exit_tree() -> void:
	super()
	if Game.net:
		Game.net.stp = true


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir! Der Werkstatt-PC auf Werkbank 2 ist an, der Schrank ist offen."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. PC auf Werkbank 2, Serverschrank links an der Wand, Switch-Konsole am Werkstatt-PC (Stehpult)." % ticket_nr())


func _schleife_weg() -> bool:
	return Game.net != null and Game.net.schleife().is_empty()


func _behoben() -> bool:
	return Game.net != null and not Game.net.sturm()


func ping_ergebnis(art: String, erreichbar: bool) -> void:
	if art == "lokal":
		return
	if not erreichbar and Game.net.sturm() and not nachgestellt:
		nachgestellt = true
		log_event("ping im Sturm: Zeitüberschreitung")
	if art == "server" and erreichbar and _behoben() and not nachher:
		nachher = true
		log_event("ping fs01: Antwort")


## Seiten am Werkstatt-PC (Stehpult): Konsole des Switches über das Konsolenkabel (außerhalb des Netzes).
func werkstatt_pc_optionen() -> Array:
	return [["Switch-Konsole (Konsolenkabel, seriell)", switch_konsole]]


func switch_konsole() -> void:
	add_time(60)
	var net: Netzwerk = Game.net
	var sturm := net.sturm()
	var sl: Array = net.schleife()
	if sturm and not konsole_gelesen:
		konsole_gelesen = true
		log_event("Switch-Konsole: Broadcast-Sturm, MAC-Flapping Port %d/%d" % [sl[0], sl[1]])
	var t := "NetLine 24G · Konsole 115200 Baud\n\nNetLine# show interfaces counters\n"
	for sp in net.rack.switch_ports:
		var n := int(sp.get_meta("idx"))
		if not net.port_link(sp):
			continue
		var pps := 38
		var bc := "2 %"
		if sturm:
			pps = 148000 if n in sl else 950
			bc = "99 %" if n in sl else "97 %"
		t += "Port %d: up · Eingang %s Pakete/s · davon Broadcast %s\n" % [n, _tausender(pps), bc]
	t += "\nCPU-Last: %s\nSpanning Tree: %s\n" % ["98 %" if sturm else "4 %", "RSTP aktiv" if net.stp else "deaktiviert"]
	if sturm:
		t += "\nNetLine# show logging\n%%SW-4-MACFLAP: MAC 02-1C-0A-4E-0D-A0 pendelt zwischen Port %d und Port %d\n%%SW-4-STORM: Broadcast über 10 000 Pakete/s auf Port %d\n" % [sl[0], sl[1], sl[0]]
	elif not sl.is_empty():
		t += "\nNetLine# show spanning-tree\nPort %d: Root, Weiterleiten · Port %d: Alternate, BLOCKIERT (Schleife)\n" % [sl[0], sl[1]]
	var opts: Array = []
	if not net.stp:
		opts.append(["Spanning Tree (RSTP) aktivieren", rstp_aktivieren])
	opts.append(["Switch neu starten", switch_neustart])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC · Switch-Konsole", t, opts, "", "seriell")


static func _tausender(n: int) -> String:
	var s := str(n)
	if s.length() > 3:
		s = s.substr(0, s.length() - 3) + "." + s.substr(s.length() - 3)
	return s


func rstp_aktivieren() -> void:
	Game.net.stp = true
	rstp_an = true
	add_time(Peripherie.eingabe_zeit(40))
	log_event("Switch: Spanning Tree (RSTP) aktiviert")
	switch_konsole()


func switch_neustart() -> void:
	add_time(120)
	malus.append([-5, "Switch neu gestartet: Die Schleife bleibt, der Sturm kommt sofort zurück."])
	log_event("Switch neu gestartet")
	Game.msg("Switch startet neu … zwei Minuten später flackern die LEDs wieder." if Game.net.sturm() else "Switch startet neu.")
	Game.hud.close_dialog()


func _ursache_bekannt() -> bool:
	return konsole_gelesen or _schleife_weg()


func informieren_text() -> String:
	return "Hinweis: Dosen nie untereinander verbinden, Spanning Tree bleibt an"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Ein einziges Kabel legt alles lahm? Das erkläre ich Jonas gleich. Danke!"
	log_event("Werkstattleitung informiert (Schleife, Spanning Tree)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was geht nicht?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	if not _behoben() and not konsole_gelesen:
		return "Eingrenzen: ping, Switch-LEDs im Schrank, Switch-Konsole am Werkstatt-PC."
	if not _schleife_weg():
		return "Die Schleife finden: Switch-Port > Patchpanel > Dose, das Kabel ziehen."
	if not nachher:
		return "Testen: ping fs01."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was genau, seit wann und was wurde vorher gemacht, was zeigt der Switch?"
	if not _behoben() and not konsole_gelesen:
		return "Alle Plätze tot, alle LEDs flackern: Broadcast-Sturm. Die Switch-Konsole am Werkstatt-PC zeigt, welche Ports betroffen sind."
	if not _schleife_weg():
		var sl: Array = Game.net.schleife()
		return "Port %d und %d hängen am Patchpanel %d und %d. Verfolge sie zu den Dosen: Dort steckt ein Kabel, das eine Schleife bildet." % [sl[0], sl[1], sl[0], sl[1]]
	if not rstp_an:
		return "Schleife weg. Damit das nicht wieder passiert: In der Switch-Konsole Spanning Tree (RSTP) aktivieren."
	return "Mit „ping fs01“ testen und das Ergebnis ins Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return konsole_gelesen
		"inst":
			return _schleife_weg()
		"stp":
			return rstp_an
		"test1":
			return nachher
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
	var bronze: bool = _schleife_weg()
	var silver: bool = bronze and nachher and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and konsole_gelesen and doc.get("befund", false) and rstp_an and doc.get("stp", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Schleife entfernt, Werkstattnetz läuft"],
		[nachher, "Funktionstest: ping fs01 erfolgreich"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[konsole_gelesen and doc.get("befund", false), "Sonderleistung: Sturm und Ports in der Switch-Konsole belegt"],
		[rstp_an, "Sonderleistung: Schleifenschutz (RSTP) aktiviert"],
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
	var s := "Fragen: was geht nicht (alles, alle Plätze), seit wann und was wurde vorher gemacht (Kabel an Werkbank 1), wie sieht der Switch aus? Nicht neu starten. "
	s += "„ping fs01“: Zeitüberschreitung, auch das Gateway. Im Schrank flackern alle Port-LEDs. Switch-Konsole am Werkstatt-PC: 148.000 Pakete/s, 99 % Broadcast auf Port 2 und 3, MAC-Flapping zwischen beiden. "
	s += "Port 2 und 3 führen über Patchpanel 2 und 3 zu den Dosen WB1-2 und WB1-3. Dort steckt ein Patchkabel von Dose zu Dose: ziehen. Sofort ruhige LEDs. "
	s += "In der Konsole Spanning Tree (RSTP) aktivieren, damit der Switch künftige Schleifen selbst blockiert. „ping fs01“: Antwort. Ticket, Meister informieren."
	return s
