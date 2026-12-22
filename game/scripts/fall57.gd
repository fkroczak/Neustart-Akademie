class_name Fall57
extends FallAdmin
## Auftrag 5.7: „Neuer PC, Dose tot“ – interner Auftrag: Jonas hat auf Werkbank 2 den alten Werkstatt-PC gegen
## einen neuen getauscht; seitdem kein Netz. Auf dem Switch ist Port Security aktiv (eine MAC je Port, gelernt
## „sticky“, Verstoß = Port abschalten). Die neue MAC hat Switch-Port 5 in den Zustand err-disabled gebracht: Port-LED
## aus, am PC kein Link. Methode: ipconfig (Medium getrennt), Strecke Dose WB2-1 > Patchpanel 5 > Switch-Port 5,
## Switch-Konsole (err-disabled, Verstoß mit der neuen MAC), gelernte MAC löschen, Port reaktivieren, Konfiguration
## speichern, ping. Fallen: Port Security abschalten, Switch neu starten (alte MAC steht noch in der gespeicherten
## Konfiguration). Fehlerkatalog: net-portsecurity.
## Koordinaten: Werkstatt-PC am Stellplatz von Werkbank 2 an Dose WB2-1.

const ALTE_MAC := "02-4B-57-0F-22-B1"

const FRAGEN_57 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Der neue PC auf Werkbank 2 hat gar kein Netz. Die anderen Plätze laufen.",
		"notiz": "Nur ein Platz betroffen (Werkbank 2), Rest des Netzes in Ordnung."},
	{"id": "geaendert", "frage": "Was wurde an dem Platz geändert?",
		"antwort": "Jonas hat heute früh den alten PC abgebaut und den neuen angeschlossen. Gleiche Dose, das Kabel hat er sicherheitshalber auch getauscht.",
		"notiz": "Neues Gerät an derselben Dose: neue MAC-Adresse. Kabel schon getauscht."},
	{"id": "sicherheit", "frage": "Gibt es am Switch Sicherheitsfunktionen?",
		"antwort": "Ja, nach dem Vorfall letztes Jahr haben wir Port Security einschalten lassen. Damit keiner fremde Geräte ans Netz hängt.",
		"notiz": "Port Security: jeder Port kennt seine MAC (sticky). Fremde MAC = Port wird abgeschaltet (err-disabled)."},
	# Fangfrage
	{"id": "abschalten", "falle": true, "frage": "Soll ich Port Security einfach abschalten? Dann gibt es das Problem nie wieder.",
		"antwort": "Bloß nicht, das verlangt unsere Versicherung. Es soll nur der neue PC an den Platz.",
		"notiz": "Falle: Port Security bleibt an. Nur die gelernte Adresse wird erneuert."},
]

const ZEILEN_57 := [
	{"id": "fa", "text": "Anfrage: Neuer Werkstatt-PC auf Werkbank 2 ohne Netz (Dose WB2-1)"},
	{"id": "befund", "text": "Befund: Switch-Port 5 durch Port Security abgeschaltet (err-disabled), gelernt war die MAC des alten PCs"},
	{"id": "kabel", "text": "Patchkabel defekt, getauscht"},
	{"id": "inst", "text": "Gelernte MAC an Port 5 gelöscht, Port reaktiviert, neuer PC gelernt"},
	{"id": "aus", "text": "Port Security an Port 5 abgeschaltet"},
	{"id": "speichern", "text": "Switch-Konfiguration gespeichert (neue MAC bleibt nach einem Neustart)"},
	{"id": "test1", "text": "Test: ping fs01 vom neuen PC erfolgreich"},
	{"id": "kunde", "text": "Werkstattleitung informiert: Gerätetausch vorher melden, MAC wird am Switch neu gelernt"},
]

var port := 5                 ## Switch-Port hinter Dose WB2-1
var konsole_gelesen := false  ## Switch-Konsole mit err-disabled gesehen
var nachgestellt := false     ## ping ohne Link gesehen
var nachher := false          ## ping fs01 nach der Behebung
var gespeichert := false      ## write memory nach dem Neulernen
var abgeschaltet := false     ## Port Security abgeschaltet (Falle)
var gelernt := ""             ## MAC, die der Port zuletzt gelernt hat


func _init() -> void:
	last_line = "Moin! Jonas hat den neuen PC auf Werkbank 2 angeschlossen, aber der hat kein Netz."


func auftrag_id() -> String:
	return "5.7"


func titel() -> String:
	return "Auftrag 5.7: „Neuer PC, Dose tot“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_57


func ticket_zeilen() -> Array:
	return ZEILEN_57


func ticket_nr() -> String:
	return "#20261222-57"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der neue PC auf Werkbank 2 hat kein Netz.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


## Werkstatt-PC auf Werkbank 2 an Dose WB2-1; Switch-Port dahinter steht nach dem Tausch auf err-disabled.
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
	if Game.net == null:
		return
	port = int(b.duct.jacks[0].get_meta("panel"))
	Game.net.port_security = {}
	for n in range(1, 23):
		Game.net.port_security[n] = {"aktiv": true, "sticky": "", "errdisabled": false, "verstoesse": 0, "gespeichert": ""}
	var ps: Dictionary = Game.net.port_security[port]
	ps["sticky"] = ALTE_MAC
	ps["gespeichert"] = ALTE_MAC
	ps["errdisabled"] = true
	ps["verstoesse"] = 1
	ps["letzte"] = FensterCmd._mac(pc)


func _exit_tree() -> void:
	super()
	if Game.net:
		Game.net.port_security = {}


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir! Der neue PC steht auf Werkbank 2 und ist an."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. PC auf Werkbank 2, Serverschrank links an der Wand, Switch-Konsole am Werkstatt-PC (Stehpult)." % ticket_nr())


func _ps() -> Dictionary:
	return Game.net.port_security.get(port, {})


## Der neue PC hat an Dose WB2-1 (Switch-Port 5) wieder Link.
func _behoben() -> bool:
	return Game.net != null and not Game.net.gesperrt(port) and Game.net.mac_an(port) == FensterCmd._mac(Game.pc)


func _sicher() -> bool:
	var ps := _ps()
	return not ps.is_empty() and ps["aktiv"] and ps["sticky"] == FensterCmd._mac(Game.pc)


func port_security_gelernt(n: int, mac: String) -> void:
	if n == port:
		gelernt = mac
		log_event("Switch-Port %d hat MAC %s gelernt" % [n, mac])


func port_security_verstoss(n: int, mac: String) -> void:
	if n == port:
		log_event("Switch-Port %d erneut abgeschaltet: Verstoß durch %s" % [n, mac])


func ping_ergebnis(art: String, erreichbar: bool) -> void:
	if art == "lokal":
		return
	if not erreichbar and not _behoben() and not nachgestellt:
		nachgestellt = true
		log_event("ping ohne Link: Medium getrennt")
	if art == "server" and erreichbar and _behoben() and not nachher:
		nachher = true
		log_event("ping fs01: Antwort")


## Seiten am Werkstatt-PC (Stehpult): Konsole des Switches über das Konsolenkabel (außerhalb des Netzes).
func werkstatt_pc_optionen() -> Array:
	return [["Switch-Konsole (Konsolenkabel, seriell)", switch_konsole]]


func switch_konsole() -> void:
	add_time(60)
	var net: Netzwerk = Game.net
	var t := "NetLine 24G · Konsole 115200 Baud\n\nNetLine# show interfaces status\n"
	var zeilen: Array = []
	for sp in net.rack.switch_ports:
		var n := int(sp.get_meta("idx"))
		if net.gesperrt(n):
			zeilen.append("Port %d: err-disabled (psecure-violation)" % n)
		elif net.port_link(sp):
			var v := int(ServerRack.vlan_of(n)[0])
			zeilen.append("Port %d: connected · %s" % [n, ("VLAN %d" % v) if v > 0 else "Trunk (Uplink zur Firewall)"])
	t += "\n".join(zeilen) + "\n"
	var ps := _ps()
	if not ps.is_empty():
		t += "\nNetLine# show port-security interface %d\nPort Security: %s · Zustand: %s · Verletzungsmodus: Shutdown\nMaximale MAC-Adressen: 1 · Gelernte Adresse (sticky): %s\nVerstöße: %d%s\n" % [
			port, "aktiv" if ps["aktiv"] else "deaktiviert", "err-disabled" if net.gesperrt(port) else "secure-up",
			ps["sticky"] if ps["sticky"] != "" else "– (lernt die nächste Adresse)", ps["verstoesse"],
			(" · letzte fremde Adresse: %s" % ps["letzte"]) if ps.has("letzte") else ""]
		if ps["verstoesse"] > 0:
			t += "\nNetLine# show logging\n%%PSECURE-2-VIOLATION: Verstoß auf Port %d durch MAC %s, Port abgeschaltet\n" % [port, ps.get("letzte", "?")]
		t += "Gespeicherte Konfiguration: sticky %s an Port %d\n" % [ps["gespeichert"] if ps["gespeichert"] != "" else "–", port]
	if net.gesperrt(port) and not konsole_gelesen:
		konsole_gelesen = true
		log_event("Switch-Konsole: Port %d err-disabled, Port-Security-Verstoß" % port)
	var opts: Array = []
	if not ps.is_empty() and ps["aktiv"]:
		opts.append(["Gelernte Adresse an Port %d löschen" % port, mac_loeschen])
		opts.append(["Port %d reaktivieren (shutdown / no shutdown)" % port, reaktivieren])
		opts.append(["Port Security an Port %d abschalten" % port, abschalten])
	opts.append(["Konfiguration speichern (write memory)", speichern])
	opts.append(["Switch neu starten", switch_neustart])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC · Switch-Konsole", t, opts, "", "seriell")


func mac_loeschen() -> void:
	_ps()["sticky"] = ""
	add_time(Peripherie.eingabe_zeit(30))
	log_event("Switch: gelernte Adresse an Port %d gelöscht (clear port-security sticky)" % port)
	switch_konsole()


func reaktivieren() -> void:
	_ps()["errdisabled"] = false
	add_time(Peripherie.eingabe_zeit(30))
	log_event("Switch: Port %d reaktiviert" % port)
	Game.net._port_security_pruefen()
	switch_konsole()


func abschalten() -> void:
	var ps := _ps()
	ps["aktiv"] = false
	ps["errdisabled"] = false
	if not abgeschaltet:
		abgeschaltet = true
		malus.append([-10, "Port Security abgeschaltet: Am Platz kann jetzt jedes fremde Gerät ins Werkstattnetz."])
	add_time(Peripherie.eingabe_zeit(30))
	log_event("Switch: Port Security an Port %d abgeschaltet" % port)
	switch_konsole()


func speichern() -> void:
	for n in Game.net.port_security:
		var ps: Dictionary = Game.net.port_security[n]
		ps["gespeichert"] = ps["sticky"]
	gespeichert = _sicher()
	add_time(Peripherie.eingabe_zeit(20))
	log_event("Switch: Konfiguration gespeichert")
	switch_konsole()


## Neustart lädt die gespeicherte Konfiguration: steht dort noch die alte MAC, ist der Port gleich wieder zu.
func switch_neustart() -> void:
	add_time(120)
	malus.append([-5, "Switch neu gestartet: zwei Minuten lang war das ganze Werkstattnetz weg."])
	for n in Game.net.port_security:
		var ps: Dictionary = Game.net.port_security[n]
		ps["sticky"] = ps["gespeichert"]
		ps["errdisabled"] = false
	log_event("Switch neu gestartet (gespeicherte Konfiguration geladen)")
	Game.net._port_security_pruefen()
	Game.msg("Switch startet neu … Port %d ist danach %s." % [port, "wieder abgeschaltet" if Game.net.gesperrt(port) else "verbunden"])
	Game.hud.close_dialog()


func _ursache_bekannt() -> bool:
	return konsole_gelesen


func informieren_text() -> String:
	return "Hinweis: Gerätetausch vorher melden, MAC wird neu gelernt"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Also beim nächsten Tausch vorher Bescheid geben, dann wird der Port vorbereitet. Gut zu wissen, danke!"
	log_event("Werkstattleitung informiert (Port Security, Gerätetausch melden)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was geht nicht?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	if not _behoben() and not konsole_gelesen:
		return "Eingrenzen: ipconfig, Strecke Dose WB2-1 > Patchpanel > Switch, Switch-Konsole am Werkstatt-PC."
	if not _behoben():
		return "Den Port wieder öffnen – für den neuen PC, nicht für alle."
	if not nachher:
		return "Testen: ping fs01."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was genau, was wurde am Platz geändert, gibt es Sicherheitsfunktionen am Switch?"
	if not _behoben() and not konsole_gelesen:
		return "Die Dose WB2-1 führt über Patchpanel %d auf Switch-Port %d. Dessen LED bleibt aus, obwohl der PC läuft. Die Switch-Konsole am Werkstatt-PC zeigt den Zustand." % [port, port]
	if not _behoben():
		return "err-disabled durch Port Security: Der Port kennt noch die MAC des alten PCs. Erst die gelernte Adresse löschen, dann den Port reaktivieren."
	if not gespeichert and _sicher():
		return "Der Port hat den neuen PC gelernt. Ohne „write memory“ steht nach dem nächsten Switch-Neustart wieder die alte MAC drin."
	return "Mit „ping fs01“ testen und das Ergebnis ins Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return konsole_gelesen
		"inst":
			return _behoben() and _sicher()
		"aus":
			return abgeschaltet
		"speichern":
			return gespeichert and _sicher() and _ps()["gespeichert"] == _ps()["sticky"]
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
	var doc_core: bool = doc.get("fa", false) and (doc.get("inst", false) or doc.get("aus", false))
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _sicher() and nachher and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and konsole_gelesen and doc.get("befund", false) and _doc_truth("speichern", 0, false) and doc.get("speichern", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Neuer PC hat wieder Link an Dose WB2-1"],
		[_sicher(), "Port Security bleibt aktiv, der neue PC ist gelernt"],
		[nachher, "Funktionstest: ping fs01 erfolgreich"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[konsole_gelesen and doc.get("befund", false), "Sonderleistung: err-disabled und Verstoß in der Switch-Konsole belegt"],
		[_doc_truth("speichern", 0, false), "Sonderleistung: Konfiguration gespeichert (übersteht einen Neustart)"],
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
	var s := "Fragen: was geht nicht (nur Werkbank 2), was wurde geändert (neuer PC, Kabel schon getauscht), Sicherheitsfunktionen (Port Security). "
	s += "ipconfig: Medium getrennt. Dose WB2-1 > Patchpanel 5 > Switch-Port 5: LED aus. Switch-Konsole am Werkstatt-PC: Port 5 err-disabled (psecure-violation), "
	s += "gelernt ist die MAC des alten PCs, Verstoß durch die neue. Gelernte Adresse löschen, Port reaktivieren (shutdown / no shutdown): Der Port lernt den neuen PC. "
	s += "Konfiguration speichern (write memory), sonst kommt nach dem nächsten Neustart die alte MAC zurück. Port Security nicht abschalten, Switch nicht neu starten. "
	s += "„ping fs01“: Antwort. Ticket, Meister: Gerätetausch künftig vorher melden."
	return s
