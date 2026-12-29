class_name FallNotfall
extends FallAdmin
## Vorlage für Notfalltage (Kapitel 8): Ein Ausfall legt die Werkstatt lahm, jede Minute Stillstand kostet.
## Ablauf wie im IT-Notfallmanagement: erkennen, eindämmen, wiederherstellen, prüfen, melden. Der Stillstand
## läuft ab Fallbeginn, bis `_dienst_laeuft()` zum ersten Mal wahr ist; das Ziel nennt Stillstand und Ausfallkosten.
## Gold verlangt den Wiederanlauf innerhalb der Wiederanlaufzeit (RTO) aus dem Notfallhandbuch.
## Werkstatt-PC: abgeleitete Fälle stellen ihn mit `werkstatt_pc_aufstellen()` auf eine Werkbank (VLAN 20).
## Koordinaten: PC am Stellplatz der Werkbank (Workbench.pc_spot()).

const MITARBEITER := 6        ## Kollegen, die ohne den Dienst nicht arbeiten können
const STUNDENSATZ := 55.0     ## € Ausfall je Person und Stunde (Lohn plus entgangene Aufträge)

var stillstand_ende := -1.0   ## Spielzeit, zu der der Dienst wieder lief (−1 = steht noch)


## Wiederanlaufzeit laut Notfallhandbuch in Sekunden.
func rto() -> float:
	return 1800.0


## Ist der ausgefallene Dienst wieder nutzbar? (abgeleitete Fälle)
func _dienst_laeuft() -> bool:
	return false


func stillstand() -> float:
	return stillstand_ende if stillstand_ende >= 0.0 else game_time


func ausfallkosten() -> int:
	return int(round(stillstand() / 3600.0 * MITARBEITER * STUNDENSATZ))


func in_rto() -> bool:
	return stillstand_ende >= 0.0 and stillstand_ende <= rto()


func _process(delta: float) -> void:
	super(delta)
	if not finished and stillstand_ende < 0.0 and _dienst_laeuft():
		stillstand_ende = game_time
		log_event("Wiederanlauf: Dienst läuft wieder nach %s (RTO %s)" % [mmss(game_time), mmss(rto())])
		Game.msg("Wiederanlauf nach %s Stillstand – die Kollegen können weiterarbeiten." % mmss(game_time))


## Ziel mit Lage oben: Notfall, Stillstand, Ausfallkosten.
func _objective() -> String:
	var kopf := "NOTFALL · Stillstand %s (RTO %s) · Ausfall ca. %d €" % [mmss(stillstand()), mmss(rto()), ausfallkosten()]
	if stillstand_ende >= 0.0:
		kopf = "Wiederanlauf nach %s (RTO %s) · Ausfall ca. %d €" % [mmss(stillstand_ende), mmss(rto()), ausfallkosten()]
	return kopf + "\n" + notfall_ziel()


func notfall_ziel() -> String:
	return "Lage klären, eindämmen, wiederherstellen."


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Heute ist Notfall.", "farbe": Color(0.45, 0.2, 0.18)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


## Werkstatt-PC auf Werkbank `nr` (0–2) aufstellen, verkabeln und über die Dose ins VLAN 20 patchen.
func werkstatt_pc_aufstellen(pc: OfficePC, c13: Plug, nr: int) -> void:
	ad_geoeffnet_flag = true
	var b: Workbench = Game.benches[nr]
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


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(30), "ticket")
	log_event("Notfall angenommen, Ticket angelegt")
	Game.hud.close_dialog()


## Gemeinsame Bewertungsteile: Punkte, Fragen, Abzüge, Abrechnung.
func _ergebnis(medal: String, crit: Array, false_claims: Array) -> Dictionary:
	var points: int = {"gold": 100, "silber": 75, "bronze": 50, "keine": 0}[medal]
	for q in fragen():
		if asked.has(q["id"]) and not q.get("falle", false):
			points += 2
	for m in malus:
		points += m[0]
	var aw := int(ceil(game_time / (AW_MINUTEN * 60.0)))
	return {"medal": medal, "criteria": crit, "false_claims": false_claims, "points": points,
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": 0, "time": game_time}


func _falsche_angaben() -> Array:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	return false_claims


func _rto_kriterium() -> Array:
	return [in_rto(), "Wiederanlauf innerhalb der RTO (%s / %s, Ausfall ca. %d €)" % [mmss(stillstand()), mmss(rto()), ausfallkosten()]]
