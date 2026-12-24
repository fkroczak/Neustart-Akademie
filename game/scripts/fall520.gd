class_name Fall520
extends FallAdmin
## Auftrag 5.20: „Gäste-WLAN kommt an unseren Server“ – Jonas hat mit dem Handy im Gästenetz (VLAN 30, 10.30.0.0/24)
## die Freigaben von fs01 gesehen. Auf der Firewall-Schnittstelle GAST steht „Erlauben GAST -> beliebig“ VOR „Blockieren
## GAST -> LAN“; die Regeln gelten von oben nach unten, die erste passende gewinnt. Regeln im Fall (`regeln`: Liste aus
## [aktion, ziel, name]), Prüfung `_gast_darf(ziel)`. Methode: Firewall am Stehpult (`werkstatt_pc_optionen()`):
## Live-Protokoll (10.30.0.112 -> 10.20.0.10:445 Erlauben „Internet für Gäste“), Regeln lesen, Sperrregel nach oben
## verschieben (oder Ziel der Erlaubnis auf WAN), Gegenprobe mit dem Gast-Handy (fs01 blockiert, Internet geht).
## Fallen: Erlaubnis löschen (Gäste ohne Internet = Bronze), Gästenetz abschalten (Fangfrage). Fehlerbild:
## netz-firewall-reihenfolge. Koordinaten: Werkstatt-PC auf Werkbank 2.

const FRAGEN_520 := [
	{"id": "was", "frage": "Was genau hast du gesehen?",
		"antwort": "Ich war mit dem Handy im Gäste-WLAN und hab aus Spaß \\\\fs01 eingetippt. Da waren alle Ordner, auch Buchhaltung!",
		"notiz": "Gast-Handy sieht Freigaben von fs01."},
	{"id": "soll", "frage": "Was sollen Gäste dürfen?",
		"antwort": "Nur Internet. Die Kunden im Wartebereich wollen surfen, mehr nicht.",
		"notiz": "Gäste: nur Internet, nichts im Firmennetz."},
	{"id": "regel", "frage": "Hat jemand an der Firewall etwas geändert?",
		"antwort": "Der Meister hat letzte Woche eine Regel gebaut, weil die Gäste kein Internet hatten.",
		"notiz": "Neue Regel letzte Woche – Reihenfolge prüfen."},
	# Fangfrage
	{"id": "aus", "falle": true, "frage": "Wir schalten das Gäste-WLAN einfach ab.",
		"antwort": "Dann beschweren sich die Kunden im Wartebereich. Der Meister will das Gästenetz behalten.",
		"notiz": "Falle: Dienst abschalten statt Regel korrigieren."},
]

const ZEILEN_520 := [
	{"id": "fa", "text": "Auftrag: Gerät im Gäste-WLAN erreicht Freigaben auf fs01"},
	{"id": "befund", "text": "Befund: Regel „Erlauben GAST -> beliebig“ steht vor „Blockieren GAST -> LAN“ (Protokoll: 445 zu fs01 erlaubt)"},
	{"id": "geloescht", "text": "Regel „Internet für Gäste“ gelöscht"},
	{"id": "inst", "text": "Sperrregel GAST -> LAN vor die Internet-Regel gesetzt (bzw. Ziel auf WAN begrenzt)"},
	{"id": "test1", "text": "Test: Gast-Handy erreicht fs01 nicht mehr, Internet geht, Protokoll zeigt Blockieren"},
	{"id": "kunde", "text": "Jonas informiert: Firewall-Regeln gelten von oben nach unten"},
]

## [aktion, ziel, name] von oben nach unten; ziel: "beliebig", "LAN", "WAN".
var regeln: Array = [["Erlauben", "beliebig", "Internet für Gäste"], ["Blockieren", "LAN", "Gäste nicht ins LAN"]]
var befund_log := false
var befund_regeln := false
var test_lan := false
var test_inet := false


func _init() -> void:
	last_line = "Hi, Jonas hier. Ich glaub, wir haben ein Sicherheitsproblem: Mit dem Handy im Gäste-WLAN komme ich auf fs01!"


func auftrag_id() -> String:
	return "5.20"


func titel() -> String:
	return "Auftrag 5.20: „Gäste-WLAN kommt an unseren Server“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_520


func ticket_zeilen() -> Array:
	return ZEILEN_520


func ticket_nr() -> String:
	return "#20261224-520"


func kunde() -> Dictionary:
	return {"name": "Jonas", "kuerzel": "JA", "rolle": "Auszubildender (intern)",
		"info": "Jonas hat die Lücke im Gästenetz entdeckt.", "farbe": Color(0.3, 0.3, 0.45)}


func domaene_bauen() -> Kundendomaene:
	return null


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




## Erste passende Regel gewinnt; keine passt = Standardregel Blockieren.
func _gast_darf(ziel: String) -> bool:
	for r in regeln:
		if r[1] == "beliebig" or r[1] == ziel:
			return r[0] == "Erlauben"
	return false


func _passende(ziel: String) -> String:
	for r in regeln:
		if r[1] == "beliebig" or r[1] == ziel:
			return "%s  „%s“" % [r[0], r[2]]
	return "Blockieren  Standardregel"


func werkstatt_pc_optionen() -> Array:
	return [["Firewall: Regeln GAST (VLAN 30)", fw_regeln], ["Firewall: Live-Protokoll", fw_protokoll]]


func fw_regeln() -> void:
	Game.add_time(20, "netz")
	if not befund_regeln:
		befund_regeln = true
		log_event("Firewall-Regeln GAST gelesen")
	var t := "Firewall > Regeln > GAST (10.30.0.0/24) – die erste passende Regel gilt\n\n"
	var n := 1
	for r in regeln:
		t += "%d  %-10s GAST-Netz -> %-10s beliebig   „%s“\n" % [n, r[0], {"beliebig": "beliebig", "LAN": "LAN-Netz", "WAN": "WAN"}[r[1]], r[2]]
		n += 1
	t += "-  Blockieren beliebig  -> beliebig   beliebig   Standardregel"
	var opts: Array = []
	var sperre := _index("Gäste nicht ins LAN")
	if sperre > 0:
		opts.append(["Regel „Gäste nicht ins LAN“ nach oben verschieben", func(): _aendern("hoch")])
	var inet := _index("Internet für Gäste")
	if inet >= 0 and regeln[inet][1] == "beliebig":
		opts.append(["Regel „Internet für Gäste“: Ziel auf WAN ändern", func(): _aendern("wan")])
	if inet >= 0:
		opts.append(["Regel „Internet für Gäste“ löschen", func(): _aendern("loeschen")])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Firewall · Weboberfläche", t, opts, "", "Werkstatt-PC")


func _index(name: String) -> int:
	for i in regeln.size():
		if regeln[i][2] == name:
			return i
	return -1


func _aendern(art: String) -> void:
	Game.add_time(40, "netz")
	match art:
		"hoch":
			var i := _index("Gäste nicht ins LAN")
			var r: Array = regeln[i]
			regeln.remove_at(i)
			regeln.insert(0, r)
			log_event("Firewall: Sperrregel GAST -> LAN nach oben")
		"wan":
			regeln[_index("Internet für Gäste")][1] = "WAN"
			log_event("Firewall: Internet für Gäste nur noch -> WAN")
		"loeschen":
			regeln.remove_at(_index("Internet für Gäste"))
			malus.append([-5, "Internet-Regel gelöscht: Die Gäste haben jetzt gar kein Internet mehr."])
			log_event("Firewall: Regel „Internet für Gäste“ gelöscht (Falle)")
	test_lan = false
	test_inet = false
	fw_regeln()


func fw_protokoll() -> void:
	Game.add_time(30, "netz")
	var t := "Firewall > Protokoll > Live-Ansicht (Filter: GAST)\n\n"
	t += "10:14:02  GAST  10.30.0.112:50311 -> 203.0.113.10:443  TCP  %s\n" % _passende("WAN")
	t += "10:14:37  GAST  10.30.0.112:50322 -> 10.20.0.10:445    TCP  %s\n" % _passende("LAN")
	t += "10:14:38  GAST  10.30.0.112:50323 -> 10.20.0.10:445    TCP  %s" % _passende("LAN")
	if _gast_darf("LAN") and not befund_log:
		befund_log = true
		log_event("Protokoll: Gast -> fs01:445 erlaubt durch „Internet für Gäste“")
	Game.hud.show_dialog("Firewall · Live-Protokoll", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Werkstatt-PC")


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Jonas mit dem Handy \\\\fs01 öffnen lassen", test_fs01])
	opts.append(["Jonas mit dem Handy eine Webseite öffnen lassen", test_web])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func test_fs01() -> void:
	Game.add_time(45, "fragen")
	if _gast_darf("LAN"):
		last_line = "Da sind sie wieder, alle Ordner von fs01. Buchhaltung, Personal …"
	else:
		last_line = "„Netzwerkpfad nicht gefunden.“ Kein Zugriff mehr!"
		if _behoben() and not test_lan:
			test_lan = true
			log_event("Gegenprobe: Gast-Handy erreicht fs01 nicht")
	talk_customer()


func test_web() -> void:
	Game.add_time(30, "fragen")
	if _gast_darf("WAN"):
		last_line = "Webseite lädt ganz normal."
		if _behoben() and not test_inet:
			test_inet = true
			log_event("Gegenprobe: Gast-Handy hat Internet")
	else:
		last_line = "Nichts lädt mehr. Die Kunden im Wartebereich werden sich freuen …"
	talk_customer()


func informieren_text() -> String:
	return "Jonas erklären, warum die Reihenfolge der Regeln zählt"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Die Firewall nimmt die erste Regel, die passt – und „beliebig“ passt halt auf alles. Also Sperren nach oben. Verstanden!"
	log_event("Jonas informiert (Regelreihenfolge)")
	talk_customer()


func _behoben() -> bool:
	return not _gast_darf("LAN") and _gast_darf("WAN")


func _ursache_bekannt() -> bool:
	return befund_log and befund_regeln


func admin_ziel() -> String:
	if not befund_log:
		return "Stehpult: Firewall – Live-Protokoll ansehen."
	if not befund_regeln:
		return "Stehpult: Firewall – Regeln GAST lesen."
	if _gast_darf("LAN"):
		return "Stehpult: Sperrregel vor die Internet-Regel setzen (oder Ziel auf WAN)."
	if not test_lan:
		return "Jonas mit dem Handy \\\\fs01 öffnen lassen."
	if not test_inet:
		return "Jonas mit dem Handy eine Webseite öffnen lassen."
	return "Dokumentieren [N], Jonas Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if _gast_darf("LAN"):
		return "Die Sperrregel ist da – aber wird sie je erreicht? Firewalls prüfen von oben nach unten."
	return "Mit dem Gast-Handy beides prüfen: fs01 gesperrt, Internet offen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"geloescht":
			return _index("Internet für Gäste") < 0
		"inst":
			return _behoben()
		"test1":
			return test_lan and test_inet
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false) and doc.get("test1", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = not _gast_darf("LAN")
	var silver: bool = _behoben() and test_lan and test_inet and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Gästenetz kommt nicht mehr ins LAN"],
		[_behoben(), "Gäste behalten Internet"],
		[test_lan and test_inet, "Gegenprobe mit dem Gast-Handy: fs01 gesperrt, Internet geht"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Protokoll und Regelreihenfolge als Ursache belegt"],
		[informed, "Jonas informiert"],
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
	var s := "Fragen: was gesehen (\\\\fs01 vom Gast-Handy), was sollen Gäste dürfen (nur Internet), wer hat was geändert. Gästenetz nicht abschalten. "
	s += "Stehpult, Firewall: Live-Protokoll – 10.30.0.112 -> 10.20.0.10:445 erlaubt durch „Internet für Gäste“. Regeln GAST: Erlauben -> beliebig steht vor Blockieren -> LAN. "
	s += "Sperrregel nach oben (oder Ziel der Erlaubnis auf WAN). Gegenprobe: fs01 gesperrt, Webseite lädt. Ticket, Jonas die Reihenfolge erklären."
	return s
