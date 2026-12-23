class_name Fall51
extends FallAdmin
## Auftrag 5.1: „Internet ja, Server nein“ – interner Auftrag: Werkbank 3 erreicht den Werkstatt-Server FS01
## nicht mehr, Internet geht. Der Praktikant hat im Serverschrank umgesteckt: Patchpanel 9 (Dose WB3-1) liegt
## jetzt auf Switch-Port 18, einem Access-Port im VLAN 30 (Gäste/Quarantäne, nur Internet). Methode: ipconfig
## (10.30.x = Gästenetz), ping fs01 und Internet trennen, Leitung bis zum Switch-Port verfolgen, auf einen Port
## 1–16 (VLAN 20 Werkstatt) umstecken, erneut testen. Falle: Firewall für das Gästenetz öffnen.
## Fehlerkatalog: net-vlan-falscher-port. Koordinaten: PC am Stellplatz von Werkbank 3 (Workbench.pc_spot()).

const FRAGEN_51 := [
	{"id": "was", "frage": "Was genau geht an Werkbank 3 nicht?",
		"antwort": "Der PC kommt nicht an den Werkstatt-Server – keine Images, keine Treiber. Internet geht komischerweise.",
		"notiz": "WB3: FS01 nicht erreichbar, Internet geht. Verbindung besteht also, aber im falschen Netz?"},
	{"id": "seit", "frage": "Seit wann? Wurde etwas umgebaut?",
		"antwort": "Seit gestern. Der Praktikant hat im Schrank aufgeräumt und ein paar Kabel neu gesteckt.",
		"notiz": "Seit gestern, Rangierung im Serverschrank geändert (Praktikant)."},
	{"id": "andere", "frage": "Gehen die anderen Werkbänke?",
		"antwort": "Werkbank 1 geht ganz normal.",
		"notiz": "WB1 in Ordnung: Server, Switch und Firewall laufen. Fehler liegt an der Strecke von WB3."},
	# Fangfrage
	{"id": "fw", "falle": true, "frage": "Ich erlaube in der Firewall einfach Zugriffe vom Gästenetz auf den Server, okay?",
		"antwort": "Dann kommt aber jeder Kunden-PC aus der Quarantäne an unsere Images, oder?",
		"notiz": "Falle: Die Trennung Gäste/Quarantäne ↔ Werkstatt ist Absicht. Nicht die Regel aufweichen, sondern den Port richtig stecken."},
]

const ZEILEN_51 := [
	{"id": "fa", "text": "Anfrage: Werkbank 3 erreicht den Werkstatt-Server FS01 nicht, Internet geht"},
	{"id": "befund", "text": "Befund: PC bekommt 10.30.0.112 (VLAN 30 Gäste), Patchpanel 9 (Dose WB3-1) steckt auf Switch-Port 18"},
	{"id": "fw", "text": "Firewall-Regel Gäste-VLAN zum Server freigegeben"},
	{"id": "nic", "text": "Netzwerkkarte des PCs getauscht"},
	{"id": "inst", "text": "Patchpanel 9 auf einen Switch-Port im VLAN 20 Werkstatt umgesteckt"},
	{"id": "test1", "text": "Test: IP 10.20.0.57, ping fs01 erfolgreich"},
	{"id": "kunde", "text": "Werkstattleitung informiert: Ports 17–22 sind Gäste/Quarantäne, Patchliste beachten"},
]

var befund := false     ## ipconfig im falschen Netz gesehen
var nachher := false    ## ping fs01 nach der Korrektur erfolgreich


func _init() -> void:
	last_line = "Moin! Interner Auftrag: An Werkbank 3 kommt der PC nicht mehr an unseren Server. Schaust du mal?"


func auftrag_id() -> String:
	return "5.1"


func titel() -> String:
	return "Auftrag 5.1: „Internet ja, Server nein“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_51


func ticket_zeilen() -> Array:
	return ZEILEN_51


func ticket_nr() -> String:
	return "#20261222-51"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Werkbank 3 kommt nicht an den Server.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


## Werkstatt-PC auf Werkbank 3, an Dose WB3-1; im Schrank liegt Patchpanel 9 auf Switch-Port 18 (VLAN 30).
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	ad_geoeffnet_flag = true
	var b: Workbench = Game.benches[2]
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
	if Game.net and Game.net.rack:
		var rk: ServerRack = Game.net.rack
		var n := int(b.duct.jacks[0].get_meta("panel"))
		rk._cable(rk.panel[n - 1], rk.switch_ports[17], Color(0.15, 0.35, 0.8), 0.4)


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir. Der PC steht auf Werkbank 3, der Schrank ist offen."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Der PC steht auf Werkbank 3, der Serverschrank links an der Wand." % ticket_nr())


func _vlan() -> int:
	return int(Game.net.pc_status(Game.pc)["vlan"]) if Game.net else 0


func _behoben() -> bool:
	return _vlan() == 20 and Game.net.uplink_ok()


func ipconfig_ausgefuehrt(d: Dictionary) -> void:
	if int(d.get("vlan", 0)) == 30 and not befund:
		befund = true
		log_event("ipconfig: 10.30.0.112 – Gästenetz (VLAN 30)")


func ping_ergebnis(art: String, erreichbar: bool) -> void:
	if art == "server" and erreichbar and _behoben():
		if not nachher:
			log_event("ping fs01: Antwort von 10.20.0.10")
		nachher = true


func _ursache_bekannt() -> bool:
	return befund or _behoben()


func informieren_text() -> String:
	return "Hinweis: Ports 17–22 sind Gäste/Quarantäne, Patchliste beachten"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Ah, deshalb! Ich häng die Patchliste gleich an den Schrank und erklär's dem Praktikanten."
	log_event("Werkstattleitung informiert (VLAN-Belegung, Patchliste)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was geht an Werkbank 3 nicht?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 3 einschalten, am Bildschirm Platz nehmen."
	if not befund and not _behoben():
		return "IP-Konfiguration prüfen: cmd > ipconfig, ping fs01."
	if not _behoben():
		return "Leitung verfolgen: Dose WB3-1 > Patchpanel > Switch-Port. Welches VLAN?"
	if not nachher:
		return "Testen: ping fs01 am PC auf Werkbank 3."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: seit wann, was wurde geändert, gehen andere Plätze?"
	if not befund and not _behoben():
		return "„ipconfig“ zeigt, in welchem Netz der PC ist: 10.20.x = Werkstatt, 10.30.x = Gäste/Quarantäne."
	if not _behoben():
		return "Im Serverschrank: Welcher Switch-Port hängt an Patchpanel 9? Ports 17–22 sind VLAN 30. Auf einen freien Port 1–16 umstecken."
	return "Nach dem Umstecken bekommt der PC eine neue Adresse. Teste mit „ping fs01“."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"inst":
			return _behoben()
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
	var bronze: bool = _behoben()
	var silver: bool = bronze and nachher and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and befund and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Werkbank 3 im VLAN 20 Werkstatt, Uplink in Ordnung"],
		[nachher, "Funktionstest: ping fs01 erfolgreich"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[befund and doc.get("befund", false), "Sonderleistung: falsches Netz mit ipconfig belegt und dokumentiert"],
		[informed, "Werkstattleitung informiert (VLAN-Belegung)"],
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
	var s := "Fragen: was geht nicht, was wurde geändert, gehen andere Plätze? Firewall-Trennung nicht aufweichen. "
	s += "PC auf Werkbank 3: „ipconfig“ zeigt 10.30.0.112 (Gästenetz), „ping fs01“ läuft ins Leere, Internet geht. "
	s += "Serverschrank: Dose WB3-1 = Patchpanel 9, das Patchkabel steckt auf Switch-Port 18 (VLAN 30). Auf einen freien Port 1–16 umstecken. "
	s += "Erneut „ipconfig“ (10.20.0.57) und „ping fs01“: Antwort. Ticket, Meister: Ports 17–22 sind Gäste/Quarantäne, Patchliste aushängen."
	return s
