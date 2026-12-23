class_name Fall511
extends FallAdmin
## Auftrag 5.11: „Neue Dose für Werkbank 3 auflegen“ – interner Auftrag: Für den vierten Platz an Werkbank 3
## ist ein S/FTP-Verlegekabel Cat 7 vom Patchpanel (Port 12, nach T568B aufgelegt) bis in den Brüstungskanal
## gezogen. Das Keystone-Modul liegt offen auf der Matte. Aufgabe: in der Feinarbeit-Ansicht abmanteln,
## Schirm auflegen, die acht Adern nach T568B mit dem LSA-Werkzeug auflegen, Modul einsetzen, den PC über
## die neue Dose anschließen und testen. Falle: Dose nach T568A (Paare 1/2 und 3/6 gekreuzt) – geht dank
## Auto-MDIX, ist aber falsch. Fehlerkatalog: net-dose-auflegen. Koordinaten: Modul auf der Matte von
## Werkbank 3 (lokal x = 0,45, z = 0,02), PC am Stellplatz (Workbench.pc_spot()).

const FRAGEN_511 := [
	{"id": "was", "frage": "Was genau soll an Werkbank 3 gemacht werden?",
		"antwort": "Das Kabel für den vierten Platz liegt, im Schrank ist es auf Patchpanel 12 aufgelegt. Fehlt nur noch die Dose WB3-4. Der PC soll dann darüber laufen.",
		"notiz": "Neue Dose WB3-4 auflegen, Gegenseite Patchpanel Port 12. PC auf WB3 danach über WB3-4 anschließen."},
	{"id": "norm", "frage": "Nach welcher Norm ist das Patchpanel aufgelegt?",
		"antwort": "Bei uns ist alles T568B, steht auch auf dem Panel. Bitte die Dose genauso.",
		"notiz": "Werkstatt-Norm T568B: 1 weiß-orange, 2 orange, 3 weiß-grün, 4 blau, 5 weiß-blau, 6 grün, 7 weiß-braun, 8 braun."},
	{"id": "kabel", "frage": "Welches Kabel ist verlegt?",
		"antwort": "S/FTP, Cat 7 Verlegekabel. Genug Reserve im Kanal, falls du einmal neu ansetzen musst.",
		"notiz": "S/FTP (Paarfolien + Gesamtgeflecht): Schirm 360° auf den Bügel. Etwas Reserve zum Kürzen."},
	# Fangfrage
	{"id": "crimp", "falle": true, "frage": "Ich crimpe einfach einen RJ45-Stecker ans Verlegekabel, das geht schneller, okay?",
		"antwort": "Am starren Verlegekabel? Das hält nicht und gehört nicht in eine feste Installation. Bitte eine richtige Dose.",
		"notiz": "Falle: Starre Verlegekabel enden auf Dose oder Patchpanel (LSA), nicht auf gecrimpten Steckern."},
]

const ZEILEN_511 := [
	{"id": "fa", "text": "Auftrag: Datendose WB3-4 auflegen (Patchpanel Port 12), PC Werkbank 3 anschließen"},
	{"id": "inst", "text": "Keystone-Modul Cat 6A an WB3-4 nach T568B aufgelegt, Schirm aufgelegt, eingesetzt"},
	{"id": "crimp", "text": "RJ45-Stecker direkt auf das Verlegekabel gecrimpt"},
	{"id": "a", "text": "Dose nach T568A aufgelegt"},
	{"id": "test1", "text": "Test: PC an WB3-4 mit 1 GBit/s, ping fs01 erfolgreich"},
	{"id": "protokoll", "text": "Messprotokoll: Belegung 1:1, Entdrillung höchstens 13 mm, Schirm aufgelegt"},
	{"id": "kunde", "text": "Werkstattleitung informiert, Dose WB3-4 in die Patchliste eingetragen"},
]

var dose: LsaDose
var nachher := false     ## ping fs01 über die neue Dose erfolgreich


func _init() -> void:
	last_line = "Moin! Interner Auftrag: Der vierte Platz an Werkbank 3 braucht noch seine Dose. Kabel liegt schon."


func auftrag_id() -> String:
	return "5.11"


func titel() -> String:
	return "Auftrag 5.11: „Neue Dose für Werkbank 3 auflegen“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_511


func ticket_zeilen() -> Array:
	return ZEILEN_511


func ticket_nr() -> String:
	return "#20261222-511"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Für Werkbank 3 ist eine neue Datendose fällig.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


## PC auf Werkbank 3 mit Strom, Monitor und Eingabe; Patchkabel nur am PC. Dose WB3-4 offen, Modul auf der Matte.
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
	dose = LsaDose.new()
	dose.position = Vector3(0.45, Workbench.TOP, 0.02)
	b.add_child(dose)
	dose.an_dose(b.duct.jacks[3])
	if Game.net and Game.net.rack:
		var rk: ServerRack = Game.net.rack
		var n := int(b.duct.jacks[3].get_meta("panel"))
		rk._cable(rk.panel[n - 1], rk.switch_ports[n - 1], Color(0.15, 0.35, 0.8), 0.35)


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir. Modul und Werkzeug liegen an Werkbank 3."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Das offene Keystone-Modul liegt auf der Matte von Werkbank 3 neben dem Kabeltester." % ticket_nr())


func _status() -> Dictionary:
	return Game.net.pc_status(Game.pc) if Game.net else {}


## PC läuft über WB3-4 mit Link im VLAN 20.
func _ueber_dose() -> bool:
	var nic: Port = Game.pc.port("rj45")
	if nic.plug == null or dose == null or not dose.eingesetzt:
		return false
	var o = nic.plug.cable.other(nic.plug)
	return o != null and o.port == dose.jack


func _behoben() -> bool:
	var st := _status()
	return _ueber_dose() and st.get("link", false) and int(st.get("vlan", 0)) == 20


func ping_ergebnis(art: String, erreichbar: bool) -> void:
	if art == "server" and erreichbar and _behoben():
		if not nachher:
			log_event("ping fs01 über WB3-4: Antwort von 10.20.0.10")
		nachher = true


func _fachgerecht() -> bool:
	return dose != null and dose.eingesetzt and dose.wiremap()["norm"] == "B" and dose.entdrillung() <= LsaDose.ENTDRILL_MAX and dose.schirm_ok()


func _ursache_bekannt() -> bool:
	return true


func informieren_text() -> String:
	return "Hinweis: Dose WB3-4 in die Patchliste (Patchpanel 12)"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Sauber. Ich trag WB3-4 auf Patchpanel 12 in die Liste ein."
	log_event("Werkstattleitung informiert (Patchliste WB3-4)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was soll an Werkbank 3 passieren?"
	if dose and not dose.eingesetzt:
		return "Keystone-Modul auf der Matte von Werkbank 3: [E] Nahansicht, Adern nach T568B auflegen."
	if not _ueber_dose():
		return "PC mit einem Patchkabel an die neue Dose WB3-4 anschließen."
	if not _behoben():
		return "Kein Link über WB3-4: Patchkabel ziehen, Modul an der Dose ausrasten [R] und die Belegung prüfen."
	if not nachher:
		return "Testen: ping fs01 am PC auf Werkbank 3."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach Norm und Kabeltyp, bevor du anfängst."
	if dose and dose.mantel_mm == 0:
		return "Abmantler an die Markierung 30 bis 40 mm. Kürzer erreicht die vorderen Klemmen nicht, länger lässt die Paare zu weit unverdrillt."
	if dose and not dose.eingesetzt:
		return "Unter jeder Klemme stehen zwei Farbreihen: A oben, B unten. Die Werkstatt nutzt B. Paare erst kurz vor der Klemme aufdrillen."
	if not _ueber_dose():
		return "Patchkabel vom PC in die Dose WB3-4 im Brüstungskanal stecken, dann ipconfig und ping fs01."
	return "„ping fs01“ belegt den Funktionstest; Ergebnis und Messwerte ins Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"inst":
			return dose != null and dose.eingesetzt and dose.wiremap()["norm"] == "B" and dose.schirm_ok()
		"a":
			return dose != null and dose.wiremap()["norm"] == "A"
		"test1":
			return nachher and int(_status().get("mbit", 0)) == 1000
		"protokoll":
			return _fachgerecht()
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and (doc.get("inst", false) or doc.get("a", false))
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and nachher and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and _fachgerecht() and doc.get("protokoll", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var w: Dictionary = dose.wiremap() if dose else {"norm": ""}
	var crit: Array = [
		[bronze, "PC an der neuen Dose WB3-4 im Werkstatt-VLAN"],
		[nachher, "Funktionstest: ping fs01 über WB3-4"],
		[doc_core, "Ticket: Auftrag und Ausführung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[w["norm"] == "B", "Sonderleistung: Belegung nach T568B wie das Patchpanel (%s)" % ("gekreuzt, T568A" if w["norm"] == "A" else ("1:1" if w["norm"] == "B" else "fehlerhaft"))],
		[dose != null and dose.entdrillung() <= LsaDose.ENTDRILL_MAX and dose.mantel_mm > 0, "Sonderleistung: Entdrillung höchstens 13 mm (%d mm)" % (roundi(dose.entdrillung()) if dose else 0)],
		[dose != null and dose.schirm_ok(), "Sonderleistung: Schirm 360° auf dem Bügel"],
		[informed, "Werkstattleitung informiert (Patchliste)"],
		[in_time, "Innerhalb der Richtzeit (%s / %s)" % [mmss(game_time), mmss(richtzeit())]],
	]
	var points: int = {"gold": 100, "silber": 75, "bronze": 50, "keine": 0}[medal]
	for q in fragen():
		if asked.has(q["id"]) and not q.get("falle", false):
			points += 2
	for m in malus:
		points += m[0]
	if dose:
		points -= 2 * dose.neu_aufgelegt
	var aw := int(ceil(game_time / (AW_MINUTEN * 60.0)))
	return {"medal": medal, "criteria": crit, "false_claims": false_claims, "points": points,
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": 0, "time": game_time}


func _idealer_weg() -> String:
	var s := "Fragen: was soll gemacht werden, welche Norm (T568B), welches Kabel (S/FTP)? Nicht auf das Verlegekabel crimpen. "
	s += "Modul auf der Matte: abmanteln an der Markierung 30 bis 40 mm, Schirmgeflecht über den Mantel zurücklegen, Paarfolien kürzen. "
	s += "Paare erst an der Klemme aufdrillen (höchstens 13 mm), jede Ader nach der B-Reihe einlegen und mit dem LSA-Werkzeug eindrücken – nicht abisolieren, das Werkzeug schneidet den Überstand ab. "
	s += "Kabelbinder über das Geflecht am Schirmbügel, Staubkappe, Modul in die Dose WB3-4 einrasten. "
	s += "PC per Patchkabel an WB3-4, „ipconfig“ und „ping fs01“. Ticket mit Messprotokoll, Meister: Dose in die Patchliste."
	return s
