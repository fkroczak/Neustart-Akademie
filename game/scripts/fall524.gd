class_name Fall524
extends FallAdmin
## Auftrag 5.24: „Neuer Drucker – nur der Werkstatt-PC erreicht ihn nicht“ – Der Werkstatt-Laser wurde gegen ein
## baugleiches Austauschgerät getauscht (gleiche IP 10.20.0.20, neue MAC 00-1B-A9-7C-21-4E). Am Werkstatt-PC
## (Werkbank 2) steht seit einem alten Druckerproblem ein dauerhafter ARP-Eintrag (netsh … add neighbors, Typ
## „Permanent“, in `arp -a` „statisch“) mit der MAC des alten Geräts: Pakete gehen an eine Adresse, die es nicht mehr
## gibt. Methode: `ping 10.20.0.20` (Zeitüberschreitung), `arp -a` (statisch, alte MAC), MAC vom Aufkleber vergleichen,
## `arp -d 10.20.0.20` (oder `netsh interface ipv4 delete neighbors`), ping erneut, Testseite. `arp -s` mit der neuen
## MAC = Bronze (nächster Tausch, gleiches Problem). `netsh interface ip delete arpcache` leert nur dynamische Einträge.
## Fehlerbild: netz-arp-statisch. Koordinaten: Werkbank 2.

const ZIEL := "10.20.0.20"
const MAC_ALT := "00-1b-a9-3f-08-d2"
const MAC_NEU := "00-1b-a9-7c-21-4e"

const FRAGEN_524 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Seit der Drucker getauscht ist, druckt der Werkstatt-PC nicht mehr. Die anderen PCs drucken ganz normal.",
		"notiz": "Nur dieser PC erreicht den neuen Drucker nicht."},
	{"id": "mac", "frage": "Was steht auf dem Aufkleber des neuen Geräts?",
		"antwort": "Gleiches Modell, gleiche IP 10.20.0.20 eingestellt. Hinten steht MAC 00-1B-A9-7C-21-4E.",
		"notiz": "Neues Gerät: MAC 00-1B-A9-7C-21-4E, IP 10.20.0.20."},
	{"id": "frueher", "frage": "Gab es an diesem PC früher Probleme mit dem Drucker?",
		"antwort": "Vor zwei Jahren war der Drucker an dem PC ständig weg. Jonas hat damals irgendwas mit „arp“ eingetippt, seitdem lief es.",
		"notiz": "Früher Workaround mit ARP – fester Eintrag möglich."},
	# Fangfrage
	{"id": "ip", "falle": true, "frage": "Ich gebe dem neuen Drucker einfach eine andere IP-Adresse.",
		"antwort": "Dann muss ich doch an allen anderen PCs den Anschluss ändern? Die gehen doch!",
		"notiz": "Falle: Problem liegt am einen PC, nicht am Drucker."},
]

const ZEILEN_524 := [
	{"id": "fa", "text": "Auftrag: Werkstatt-PC erreicht den getauschten Drucker 10.20.0.20 nicht, andere PCs schon"},
	{"id": "befund", "text": "Befund: arp -a – statischer Eintrag 10.20.0.20 mit MAC des Altgeräts 00-1B-A9-3F-08-D2"},
	{"id": "treiber", "text": "Druckertreiber neu installiert"},
	{"id": "inst", "text": "Statischen ARP-Eintrag entfernt (arp -d 10.20.0.20), Adresse wird wieder per ARP gelernt"},
	{"id": "test1", "text": "Test: ping 10.20.0.20 ohne Verlust, Testseite gedruckt"},
	{"id": "kunde", "text": "Meister informiert: keine festen ARP-Einträge als Workaround"},
]

## Fester ARP-Eintrag für 10.20.0.20: MAC oder "" (keiner, Adresse wird dynamisch gelernt).
var statisch := MAC_ALT
var gelernt := false
var befund_ping := false
var befund_arp := false
var ping_ok := false
var druck_ok := false


func _init() -> void:
	last_line = "Der neue Drucker ist da, alle drucken – nur der Werkstatt-PC an Werkbank 2 nicht. Schau mal bitte."


func auftrag_id() -> String:
	return "5.24"


func titel() -> String:
	return "Auftrag 5.24: „Neuer Drucker – nur der Werkstatt-PC erreicht ihn nicht“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_524


func ticket_zeilen() -> Array:
	return ZEILEN_524


func ticket_nr() -> String:
	return "#20261224-524"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder hat den Werkstatt-Laser gegen ein Austauschgerät getauscht.", "farbe": Color(0.25, 0.35, 0.3)}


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




func erreichbar() -> bool:
	return statisch == "" or statisch == MAC_NEU


func _behoben() -> bool:
	return statisch == ""


func _eigen_ip() -> String:
	return str(FensterCmd.ip_daten(Game.pc).get("ip", "10.20.0.57"))


func _arp_tabelle(nur: String) -> String:
	var t := "\nSchnittstelle: %s --- 0x7\n  Internetadresse       Physische Adresse     Typ\n" % _eigen_ip()
	if nur == "" :
		t += "  10.20.0.1             00-0d-b9-52-11-a0     dynamisch\n"
		t += "  10.20.0.10            00-15-5d-01-0a-10     dynamisch\n"
	if statisch != "":
		t += "  10.20.0.20            %s     statisch\n" % statisch
	elif gelernt:
		t += "  10.20.0.20            %s     dynamisch\n" % MAC_NEU
	if nur == "":
		t += "  10.20.0.255           ff-ff-ff-ff-ff-ff     statisch\n  224.0.0.22            01-00-5e-00-00-16     statisch"
	return t


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "arp":
		Game.add_time(5, "netz")
		if al.begins_with("-a") or al.begins_with("-g"):
			if statisch == MAC_ALT and not befund_arp:
				befund_arp = true
				log_event("arp -a: 10.20.0.20 statisch mit alter MAC %s" % MAC_ALT)
			return _arp_tabelle(ZIEL if ZIEL in al else "")
		if al.begins_with("-d"):
			if ZIEL in al or "*" in al:
				if statisch != "":
					log_event("arp -d: statischer Eintrag für 10.20.0.20 entfernt")
				statisch = ""
				gelernt = false
				ping_ok = false
				return ""
			return "Fehler beim Löschen des ARP-Eintrags: Das Element wurde nicht gefunden."
		if al.begins_with("-s"):
			if args.size() < 3:
				return "Syntax: arp -s Internetadresse Physische_Adresse"
			if str(args[1]) != ZIEL:
				return "Der ARP-Eintrag konnte nicht hinzugefügt werden: Falsche Adresse."
			statisch = str(args[2]).replace(":", "-")
			ping_ok = false
			log_event("arp -s 10.20.0.20 %s (wieder fester Eintrag)" % statisch)
			return ""
		return "Zeigt und ändert die IP-zu-physische-Adresse-Übersetzungstabellen (ARP).\n\nARP -s inet_addr eth_addr\nARP -d inet_addr\nARP -a [inet_addr]"
	if p == "netsh" and "neighbors" in al:
		Game.add_time(5, "netz")
		if "delete" in al:
			if statisch != "":
				log_event("netsh delete neighbors: alle Nachbareinträge entfernt")
			statisch = ""
			gelernt = false
			ping_ok = false
			return "Ok."
		var t := "\nSchnittstelle 7: Ethernet\n\nInternetadresse                               Physische Adresse   Typ\n--------------------------------------------  -----------------   -----------\n10.20.0.1                                     00-0d-b9-52-11-a0   Erreichbar\n"
		if statisch != "":
			t += "10.20.0.20                                    %s   Permanent\n" % statisch
			if statisch == MAC_ALT and not befund_arp:
				befund_arp = true
				log_event("netsh show neighbors: 10.20.0.20 Permanent mit alter MAC")
		elif gelernt:
			t += "10.20.0.20                                    %s   Erreichbar\n" % MAC_NEU
		return t
	if p == "netsh" and "arpcache" in al:
		Game.add_time(5, "netz")
		log_event("netsh delete arpcache: nur dynamische Einträge geleert")
		gelernt = false
		return "Ok."
	if p == "ping" and (ZIEL in al or "werkstatt-laser" in al):
		Game.add_time(4, "netz")
		var kopf := "\nPing wird ausgeführt für %s mit 32 Bytes Daten:\n" % ZIEL
		if not erreichbar():
			if not befund_ping:
				befund_ping = true
				log_event("ping 10.20.0.20: Zeitüberschreitung")
			return kopf + "Zeitüberschreitung der Anforderung.\nZeitüberschreitung der Anforderung.\nZeitüberschreitung der Anforderung.\nZeitüberschreitung der Anforderung.\n\nPing-Statistik für %s:\n    Pakete: Gesendet = 4, Empfangen = 0, Verloren = 4\n    (100%% Verlust)," % ZIEL
		if statisch == "":
			gelernt = true
		if _behoben() and not ping_ok:
			ping_ok = true
			log_event("ping 10.20.0.20: Antwort, ARP dynamisch gelernt")
		var z := "Antwort von %s: Bytes=32 Zeit<1ms TTL=64\n" % ZIEL
		return kopf + z + z + z + z + "\nPing-Statistik für %s:\n    Pakete: Gesendet = 4, Empfangen = 4, Verloren = 0\n    (0%% Verlust)," % ZIEL
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Vom Werkstatt-PC eine Testseite drucken lassen", testseite])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func testseite() -> void:
	Game.add_time(60, "sicht")
	if erreichbar():
		last_line = "Die Testseite ist raus! Endlich."
		if _behoben() and not druck_ok:
			druck_ok = true
			log_event("Testseite vom Werkstatt-PC gedruckt")
	else:
		last_line = "Nichts. In der Warteschlange steht „Fehler – Drucker nicht erreichbar“."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (fester ARP-Eintrag als alter Workaround)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ein fest eingetragener Eintrag mit der alten Gerätenummer – das erklärt's. Sowas schreiben wir uns ins Wiki."
	log_event("Meister informiert (fester ARP-Eintrag)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_arp and asked.has("mac")


func admin_ziel() -> String:
	if not befund_ping:
		return "cmd: ping 10.20.0.20"
	if not befund_arp:
		return "cmd: arp -a – mit welcher MAC wird 10.20.0.20 angesprochen?"
	if not erreichbar():
		return "Festen Eintrag entfernen: arp -d 10.20.0.20"
	if not ping_ok and _behoben():
		return "Prüfen: ping 10.20.0.20"
	if not druck_ok and _behoben():
		return "Testseite mit dem Meister drucken."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_arp:
		return "Gleiche IP, neues Gerät: Mit welcher MAC-Adresse spricht der PC die IP an? arp -a zeigt es."
	if not _behoben():
		return "Ein statischer ARP-Eintrag bleibt auch nach dem Neustart. arp -d löscht ihn, danach lernt der PC die MAC neu."
	return "ping und Testseite bestätigen die Reparatur."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_arp
		"treiber":
			return false
		"inst":
			return _behoben()
		"test1":
			return ping_ok and druck_ok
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
	var bronze: bool = erreichbar()
	var silver: bool = _behoben() and ping_ok and druck_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Werkstatt-PC erreicht den Drucker"],
		[_behoben(), "Kein fester ARP-Eintrag mehr (MAC wird dynamisch gelernt)"],
		[ping_ok and druck_ok, "Funktionstest: ping und Testseite"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: alte MAC in der ARP-Tabelle mit dem Aufkleber verglichen"],
		[informed, "Meister informiert"],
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
	var s := "Fragen: was geht nicht (nur dieser PC), Aufkleber des neuen Geräts (MAC 00-1B-A9-7C-21-4E), frühere Probleme (Workaround mit arp). Drucker-IP nicht ändern. "
	s += "cmd: ping 10.20.0.20 – Zeitüberschreitung; arp -a – 10.20.0.20 statisch mit 00-1b-a9-3f-08-d2 (Altgerät). "
	s += "arp -d 10.20.0.20 (oder netsh interface ipv4 delete neighbors), ping – Antwort, Testseite. Ticket, Meister informieren."
	return s
