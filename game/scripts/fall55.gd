class_name Fall55
extends FallAdmin
## Auftrag 5.5: „Neuer PC hat kein Netz (IP-Konflikt)“ – interner Auftrag: Azubi Jonas hat am neuen PC auf
## Werkbank 2 eine feste IPv4-Adresse eingetragen, die er für frei hielt: 10.20.0.20 – die Adresse des
## Werkstatt-Lasers. Fenster OS erkennt den Konflikt, verwirft die Adresse und nimmt eine APIPA-Adresse; der
## Drucker druckt weiter. Methode: ipconfig /all (10.20.0.20(Duplikat), DHCP aktiviert: Nein), Gegenstelle finden
## (Netzplan, Bedienfeld des Druckers), IPv4 am PC auf automatisch stellen, ipconfig und ping fs01 prüfen.
## Falle: dem Drucker eine andere Adresse geben. Fehlerbild: net-ip-konflikt.
## Koordinaten: Werkstatt-PC auf Werkbank 2 (Dose WB2-1), Drucker neben dem Serverschrank.

const FRAGEN_55 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Jonas hat den neuen PC für den Empfang eingerichtet. Kein Netz, kein Internet. Das Kabel hat er schon getauscht.",
		"notiz": "Neuer PC ohne Netz, Patchkabel bereits getauscht (Kabel wohl nicht die Ursache)."},
	{"id": "ip", "frage": "Hat Jonas etwas an der Netzwerkkonfiguration eingestellt?",
		"antwort": "Er meinte, er hat eine feste Adresse eingetragen, damit der PC immer gleich erreichbar ist. Welche, weiß ich nicht.",
		"notiz": "Feste IPv4-Adresse am PC von Hand eingetragen."},
	{"id": "drucker", "frage": "Funktionieren die anderen Geräte noch, zum Beispiel der Drucker?",
		"antwort": "Ja, der Laser druckt ganz normal. Die anderen PCs auch.",
		"notiz": "Rest des Netzes in Ordnung, Drucker druckt: nur der neue PC betroffen."},
	# Fangfrage
	{"id": "umstellen", "falle": true, "frage": "Ich gebe dem Drucker einfach eine andere Adresse, dann ist die für den PC frei, okay?",
		"antwort": "Und dann drucken die anderen PCs wieder nicht – wie letzte Woche nach dem Firmware-Update?",
		"notiz": "Falle: Der Drucker hat seine feste Adresse laut Netzplan, alle PCs drucken darauf. Der neue PC muss sich anpassen."},
]

const ZEILEN_55 := [
	{"id": "fa", "text": "Meldung: neuer PC (Werkbank 2) ohne Netzwerk, Kabel bereits getauscht"},
	{"id": "befund", "text": "Befund: ipconfig /all – 10.20.0.20(Duplikat), APIPA 169.254.81.23; 10.20.0.20 gehört dem Werkstatt-Laser"},
	{"id": "kabel", "text": "Patchkabel erneut getauscht"},
	{"id": "druckerip", "text": "Drucker auf eine neue IP-Adresse umgestellt"},
	{"id": "inst", "text": "Feste IP am PC entfernt, IPv4 auf automatisch (DHCP) gestellt"},
	{"id": "test1", "text": "Test: ipconfig zeigt 10.20.0.57 per DHCP, ping fs01 erfolgreich"},
	{"id": "kunde", "text": "Werkstattleitung informiert: feste Adressen nur laut Netzplan, PCs per DHCP"},
]

const FEST_JONAS := "10.20.0.20"

var befund_ip := false        ## ipconfig /all mit „(Duplikat)“ gesehen
var drucker_geprueft := false ## Bedienfeld oder Konfigurationsseite des Druckers angesehen
var drucker_umgestellt := false
var test_ip := false
var test_ping := false
var gemeldet := false


func _init() -> void:
	last_line = "Moin! Jonas hat den neuen Empfangs-PC fertig gemacht, aber der kommt nicht ins Netz."


func auftrag_id() -> String:
	return "5.5"


func titel() -> String:
	return "Auftrag 5.5: „Neuer PC hat kein Netz (IP-Konflikt)“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_55


func ticket_zeilen() -> Array:
	return ZEILEN_55


func ticket_nr() -> String:
	return "#20261222-55"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der neue Empfangs-PC kommt nicht ins Netz.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "empfang"
	pc.ip_fest = FEST_JONAS
	return pc


func _drucker() -> Drucker:
	return Game.net.drucker if Game.net else null


## Werkstatt-PC auf Werkbank 2 an Dose WB2-1 (wie 6.1), Drucker unverändert auf 10.20.0.20.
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


func _exit_tree() -> void:
	super()
	var dr := _drucker()
	if dr:
		dr.dhcp = false
		dr.ip = Drucker.FEST
		dr.anschluss = Drucker.FEST
		dr._anzeige_setzen()


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir. Der neue PC steht auf Werkbank 2."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Der neue PC steht auf Werkbank 2." % ticket_nr())


## Beim ersten Platznehmen meldet Fenster OS den Adresskonflikt (wie Windows nach dem Anmelden).
func on_monitor_click(m) -> void:
	super(m)
	if gemeldet or Game.hud.bildschirm == null or Game.hud.bildschirm.os == null:
		return
	if FensterCmd.ip_daten(Game.pc).has("duplikat"):
		gemeldet = true
		Game.hud.bildschirm.os.meldung("Fenster OS", "Fenster hat einen IP-Adresskonflikt erkannt.\n\nEin anderes Gerät in diesem Netzwerk verwendet die IP-Adresse dieses Computers. Wenden Sie sich an den Netzwerkadministrator.", "warnung")


func _pc_hat_netz() -> bool:
	return Game.pc != null and FensterCmd.ip_daten(Game.pc)["art"] == "dhcp"


func _behoben() -> bool:
	return _pc_hat_netz()


func _sauber() -> bool:
	var dr := _drucker()
	return _behoben() and Game.pc.ip_fest == "" and dr != null and dr.ip == Drucker.FEST and not dr.dhcp


func cmd_eingabe(eingabe: String) -> void:
	var e := eingabe.strip_edges().to_lower()
	if e.begins_with("ipconfig") and "/all" in e and FensterCmd.ip_daten(Game.pc).has("duplikat") and not befund_ip:
		befund_ip = true
		log_event("Befund ipconfig /all: 10.20.0.20(Duplikat), APIPA 169.254.81.23")


func ipconfig_ausgefuehrt(d: Dictionary) -> void:
	if d.get("art", "") == "dhcp" and not d.get("statisch", false) and _sauber():
		test_ip = true


func ping_ergebnis(art: String, erreichbar: bool) -> void:
	if art == "server" and erreichbar and _sauber():
		test_ping = true


func drucker_bedienfeld(ip: String) -> void:
	if not drucker_geprueft:
		drucker_geprueft = true
		log_event("Bedienfeld Werkstatt-Laser: IPv4 %s (manuell)" % ip)


func drucker_konfig(_ist_dhcp: bool) -> void:
	drucker_geprueft = true


func drucker_ip_geaendert(adresse: String, _ist_dhcp: bool) -> void:
	if adresse != Drucker.FEST and not drucker_umgestellt:
		drucker_umgestellt = true
		malus.append([-15, "Drucker umgestellt: Alle anderen PCs drucken auf 10.20.0.20 und erreichen ihn nicht mehr."])


func ip_geaendert(neu: String) -> void:
	if neu == Drucker.FEST:
		malus.append([-5, "Wieder die Adresse des Druckers eingetragen."])


func _ursache_bekannt() -> bool:
	return befund_ip or _sauber()


func informieren_text() -> String:
	return "Hinweis: feste Adressen nur laut Netzplan"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Verstehe – der PC hat sich die Adresse vom Drucker geschnappt. Ich zeig Jonas den Netzplan am Whiteboard. Danke!"
	log_event("Werkstattleitung informiert (feste Adressen nur laut Netzplan, PCs per DHCP)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was ist mit dem neuen PC?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	if not _behoben():
		return "Warum hat der PC kein Netz? cmd: ipconfig /all."
	if not _sauber():
		return "PC per DHCP, Drucker auf 10.20.0.20 – so sieht es der Netzplan vor."
	if not (test_ip and test_ping):
		return "Funktionstest: ipconfig und ping fs01."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was geht nicht, wurde am PC etwas eingestellt, laufen die anderen Geräte?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 2: Power-Taste, dann auf den Monitor klicken."
	if not befund_ip and not _behoben():
		return "ipconfig /all zeigt alle Adressen und ob DHCP aktiv ist. „(Duplikat)“ heißt: Ein anderes Gerät hat dieselbe Adresse."
	if not _sauber():
		return "Wer hat 10.20.0.20? Netzplan am Whiteboard oder Bedienfeld des Druckers. Dann ncpa.cpl > Eigenschaften (IPv4) > automatisch."
	return "ipconfig und ping fs01 als Test, dann Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_ip
		"kabel":
			return false
		"druckerip":
			return drucker_umgestellt
		"inst":
			return Game.pc.ip_fest == "" and _behoben()
		"test1":
			return test_ip and test_ping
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
	var silver: bool = bronze and _sauber() and test_ip and test_ping and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and befund_ip and drucker_geprueft and not drucker_umgestellt and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Neuer PC hat wieder Netz"],
		[_sauber(), "PC per DHCP, Drucker behält 10.20.0.20"],
		[test_ip and test_ping, "Funktionstest: ipconfig und ping fs01"],
		[doc_core, "Ticket: Meldung und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[befund_ip and drucker_geprueft and doc.get("befund", false), "Sonderleistung: Konflikt belegt (ipconfig /all) und Gegenstelle geprüft"],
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
	var s := "Fragen: was geht nicht, wurde am PC etwas eingestellt (feste Adresse!), laufen die anderen Geräte? Den Drucker nicht umstellen. "
	s += "PC auf Werkbank 2: Fenster OS meldet einen IP-Adresskonflikt. ipconfig /all: 10.20.0.20(Duplikat), Autokonfiguration 169.254.81.23(Bevorzugt), DHCP aktiviert: Nein. "
	s += "Netzplan bzw. Bedienfeld des Druckers: 10.20.0.20 ist der Werkstatt-Laser. ncpa.cpl > Eigenschaften (IPv4) > „IP-Adresse automatisch beziehen“. "
	s += "Test: ipconfig zeigt 10.20.0.57, ping fs01 antwortet. Ticket, Meister: feste Adressen nur laut Netzplan, PCs per DHCP."
	return s
