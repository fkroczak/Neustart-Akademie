class_name Fall523
extends FallAdmin
## Auftrag 5.23: „Netz am Werkstatt-PC bricht alle paar Minuten kurz ab“ – Seit dem Treiber-Update der Netzwerkkarte am
## Werkstatt-PC (Werkbank 2) ist „Energy-Efficient Ethernet“ (IEEE 802.3az, EEE) eingeschaltet. Mit dem älteren
## Switch-Port fällt der Link im Leerlauf alle paar Minuten für zwei, drei Sekunden weg: Kopien brechen ab, Remote-
## Sitzungen trennen sich. Methode: Dauerping (`ping fs01 -t` bzw. `-n 200`: einzelne „Allgemeiner Fehler“),
## Systemprotokoll (`powershell Get-WinEvent -FilterHashtable @{LogName='System';Id=27}`: Verbindung getrennt), Switch-
## Konsole am Stehpult (Link up/down an Gi0/5, EEE aktiv), `Get-NetAdapterAdvancedProperty` und
## `Set-NetAdapterAdvancedProperty -Name Ethernet -DisplayName "Energy-Efficient Ethernet" -DisplayValue Disabled`
## (alternativ EEE am Switch-Port aus), Dauerping erneut. Fallen: Kabel tauschen (ändert nichts), neue Netzwerkkarte
## (Fangfrage). Fehlerbild: netz-eee. Koordinaten: Werkstatt-PC auf Werkbank 2, Switch-Port 5.

const PORT := 5

const FRAGEN_523 := [
	{"id": "was", "frage": "Was genau bricht ab?",
		"antwort": "Alles kurz: Die Kopie auf den Server bricht ab, die Fernwartung trennt sich. Nach ein paar Sekunden geht's wieder.",
		"notiz": "Kurze Aussetzer der Verbindung, danach wieder normal."},
	{"id": "seit", "frage": "Seit wann, und wurde etwas geändert?",
		"antwort": "Seit Montag. Da hat Jonas den neuen Netzwerktreiber vom Hersteller installiert, weil der alte angeblich unsicher war.",
		"notiz": "Neuer NIC-Treiber: Standardwerte der erweiterten Eigenschaften können sich geändert haben."},
	{"id": "wann", "frage": "Passiert das eher bei Arbeit oder in Pausen?",
		"antwort": "Komisch: Wenn ich gerade nichts mache und dann wieder loslege, ist es meistens weg.",
		"notiz": "Aussetzer nach Leerlauf: Energiesparfunktion am Link (EEE) verdächtig."},
	# Fangfrage
	{"id": "karte", "falle": true, "frage": "Ich bestelle eine neue Netzwerkkarte.",
		"antwort": "Für eine Karte, die bis Montag tadellos lief? Schau lieber erst, was sich geändert hat.",
		"notiz": "Falle: Hardware ist in Ordnung – Einstellung nach Treiber-Update."},
]

const ZEILEN_523 := [
	{"id": "fa", "text": "Auftrag: Werkstatt-PC WB2 verliert alle paar Minuten kurz das Netz (seit Treiber-Update)"},
	{"id": "befund", "text": "Befund: Dauerping mit Aussetzern, Ereignis 27 (Verbindung getrennt), Switch Gi0/5 Link up/down, EEE aktiv"},
	{"id": "kabel", "text": "Patchkabel getauscht – Fehler behoben"},
	{"id": "inst", "text": "Energy-Efficient Ethernet an der Netzwerkkarte deaktiviert"},
	{"id": "test1", "text": "Test: Dauerping 200 Pakete ohne Verlust, kein neues Ereignis 27"},
	{"id": "kunde", "text": "Meister informiert: nach Treiber-Updates erweiterte Eigenschaften prüfen"},
]

var eee_nic := true
var eee_switch := true
var kabel_getauscht := false
var befund_ping := false
var befund_ev := false
var befund_sw := false
var befund_nic := false
var test_ok := false


func _init() -> void:
	last_line = "Der Werkstatt-PC an Werkbank 2 verliert dauernd kurz das Netz. Kopien brechen ab, die Fernwartung fliegt raus. Schau mal bitte."


func auftrag_id() -> String:
	return "5.23"


func titel() -> String:
	return "Auftrag 5.23: „Netz am Werkstatt-PC bricht alle paar Minuten kurz ab“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_523


func ticket_zeilen() -> Array:
	return ZEILEN_523


func ticket_nr() -> String:
	return "#20261224-523"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder macht an Werkbank 2 Fernwartungen bei Kunden.", "farbe": Color(0.25, 0.35, 0.3)}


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



func _stabil() -> bool:
	return not eee_nic or not eee_switch


func _dauerping(n: int) -> String:
	Game.add_time(min(n, 300), "netz")
	var t := "\nPing wird ausgeführt für fs01.werkstatt.local [10.20.0.10] mit 32 Bytes Daten:\n"
	var verlust := 0
	var zeilen := 0
	for i in n:
		var aus := not _stabil() and (i % 67 == 40 or i % 67 == 41 or i % 67 == 42)
		if aus:
			verlust += 1
		if zeilen < 14 and (aus or i < 3 or i % 50 == 0):
			t += ("Allgemeiner Fehler.\n" if aus else "Antwort von 10.20.0.10: Bytes=32 Zeit<1ms TTL=128\n")
			zeilen += 1
	t += "…\n\nPing-Statistik für 10.20.0.10:\n    Pakete: Gesendet = %d, Empfangen = %d, Verloren = %d\n    (%d%% Verlust)," % [n, n - verlust, verlust, int(round(100.0 * verlust / n))]
	if verlust > 0 and not befund_ping:
		befund_ping = true
		log_event("Dauerping fs01: %d von %d Paketen verloren (Allgemeiner Fehler)" % [verlust, n])
	if verlust == 0 and n >= 100 and _behoben() and not test_ok:
		test_ok = true
		log_event("Dauerping fs01: %d Pakete ohne Verlust" % n)
	return t


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args)
	if p == "ping" and ("-t" in args or "-n" in args):
		var n := 200
		var i := args.find("-n")
		if i >= 0 and i + 1 < args.size():
			n = clampi(int(str(args[i + 1])), 1, 1000)
		return _dauerping(n)
	if p != "powershell" or args.is_empty():
		return null
	var cmdlet := str(args[0])
	match cmdlet:
		"get-winevent", "get-eventlog":
			Game.add_time(10, "sicht")
			if not "system" in al:
				return "%s : Bitte das Protokoll angeben, z. B. -FilterHashtable @{LogName='System';Id=27}" % args[0]
			var t := "\n   ProviderName: KronNet-Ethernet\n\nTimeCreated          Id LevelDisplayName Message\n-----------          -- ---------------- -------\n"
			for z in ["09:41:12", "09:36:05", "09:29:48", "09:24:31", "09:18:02"]:
				t += "24.12.2026 %s   27 Warnung          Die Netzwerkverbindung „Ethernet“ wurde getrennt.\n" % z
			t += "22.12.2026 07:55:40 1001 Informationen     Treiber KronNet 2.4.118 installiert (Jonas)"
			if not befund_ev:
				befund_ev = true
				log_event("Systemprotokoll: Ereignis 27 alle paar Minuten, Treiber 2.4.118 seit 22.12.")
			return t
		"get-netadapteradvancedproperty":
			Game.add_time(6, "netz")
			if eee_nic and not befund_nic:
				befund_nic = true
				log_event("Get-NetAdapterAdvancedProperty: Energy-Efficient Ethernet Enabled")
			var t := "\nName      DisplayName                  DisplayValue          RegistryKeyword\n----      -----------                  ------------          ---------------\n"
			t += "Ethernet  Energy-Efficient Ethernet    %-22s*EEE\n" % ("Enabled" if eee_nic else "Disabled")
			t += "Ethernet  Flusssteuerung               Rx & Tx aktiviert     *FlowControl\n"
			t += "Ethernet  Jumbo Packet                 Disabled              *JumboPacket\n"
			t += "Ethernet  Geschwindigkeit und Duplex   Automatische Aushandl. *SpeedDuplex"
			return t
		"set-netadapteradvancedproperty":
			if not "energy-efficient" in al and not "*eee" in al:
				return "Set-NetAdapterAdvancedProperty : Keine übereinstimmende Eigenschaft gefunden. (z. B. -DisplayName \"Energy-Efficient Ethernet\")"
			var aus := "disabled" in al or "deaktiviert" in al or "-registryvalue 0" in al
			var an := "enabled" in al.replace("disabled", "") or "-registryvalue 1" in al
			if not (aus or an):
				return "Set-NetAdapterAdvancedProperty : Der Wert ist für diese Eigenschaft nicht gültig (Enabled, Disabled)."
			Game.add_time(15, "netz")
			eee_nic = not aus
			test_ok = false
			log_event("Netzwerkkarte: Energy-Efficient Ethernet %s" % ("Disabled" if aus else "Enabled"))
			return "\n(Netzwerkadapter wird neu gestartet – Verbindung kurz getrennt.)"
	return null


func werkstatt_pc_optionen() -> Array:
	return [["Switch-Konsole (NetLine 24G)", switch_konsole]]


func switch_konsole() -> void:
	Game.add_time(60, "netz")
	var t := "NetLine 24G · Konsole 115200 Baud\n\nNetLine# show logging | include Gi0/5\n"
	if _stabil():
		t += "Dec 24 09:41:12: %LINK-3-UPDOWN: Interface GigabitEthernet0/5, changed state to up\n(seitdem keine neuen Meldungen)\n"
	else:
		for z in ["09:24", "09:29", "09:36", "09:41"]:
			t += "Dec 24 %s: %%LINK-3-UPDOWN: Interface GigabitEthernet0/5, changed state to down\nDec 24 %s: %%LINK-3-UPDOWN: Interface GigabitEthernet0/5, changed state to up\n" % [z, z]
	t += "\nNetLine# show eee status interface gi0/5\nGi0/5  EEE (802.3az): %s   Gegenstelle: %s   LPI-Wechsel: %s\n" % ["enabled" if eee_switch else "disabled", "EEE fähig" if eee_nic else "kein EEE", "1.284" if eee_nic and eee_switch else "0"]
	if not befund_sw and not _stabil():
		befund_sw = true
		log_event("Switch: Gi0/5 Link up/down im Leerlauf, EEE beidseitig aktiv")
	var opts: Array = []
	if eee_switch:
		opts.append(["Port 5: no power efficient-ethernet", func(): _switch_eee(false)])
	else:
		opts.append(["Port 5: power efficient-ethernet", func(): _switch_eee(true)])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Switch-Konsole", t, opts, "", "Werkstatt-PC")


func _switch_eee(an: bool) -> void:
	Game.add_time(30, "netz")
	eee_switch = an
	test_ok = false
	log_event("Switch: Port 5 EEE %s" % ("an" if an else "aus"))
	switch_konsole()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not kabel_getauscht:
		opts.append(["Patchkabel an Werkbank 2 tauschen", _kabel])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func _kabel() -> void:
	Game.add_time(120, "schrauben")
	kabel_getauscht = true
	log_event("Patchkabel an WB2 getauscht (Fehler bleibt)")
	last_line = "Neues Kabel ist drin. … Und da – schon wieder weg. Am Kabel lag's wohl nicht."
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (EEE nach Treiber-Update)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Der neue Treiber hat also das Stromsparen am Netzwerk eingeschaltet. Gut – Jonas soll nach Treiber-Updates die Einstellungen vergleichen."
	log_event("Meister informiert (EEE, Treiber-Update)")
	talk_customer()


func _behoben() -> bool:
	return not eee_nic


func _ursache_bekannt() -> bool:
	return befund_ping and befund_ev and befund_sw


func admin_ziel() -> String:
	if not befund_ping:
		return "cmd: ping fs01 -n 200 (Dauerping)"
	if not befund_ev:
		return "cmd: powershell Get-WinEvent -FilterHashtable @{LogName='System';Id=27}"
	if not befund_sw:
		return "Stehpult: Switch-Konsole, Port 5 ansehen."
	if not _stabil():
		return "cmd: powershell Get-NetAdapterAdvancedProperty – Energiesparfunktion am Link?"
	if not test_ok and _behoben():
		return "Prüfen: ping fs01 -n 200"
	if not _behoben():
		return "Am PC beheben: Set-NetAdapterAdvancedProperty -Name Ethernet -DisplayName \"Energy-Efficient Ethernet\" -DisplayValue Disabled"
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
	if not _stabil():
		return "Aussetzer nach Leerlauf und ein frischer Treiber: Energy-Efficient Ethernet schaltet den Link in Pausen in einen Sparmodus – manche Gegenstellen verlieren dabei den Link."
	return "Dauerping mit mindestens 100 Paketen: Kommt noch ein „Allgemeiner Fehler“?"


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"kabel":
			return false
		"inst":
			return _behoben()
		"test1":
			return test_ok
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
	var bronze: bool = _stabil()
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Verbindung bleibt stabil"],
		[_behoben(), "EEE an der Netzwerkkarte deaktiviert (dort, wo es sich geändert hat)"],
		[test_ok, "Funktionstest: Dauerping ohne Verlust"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Dauerping, Systemprotokoll und Switch-Log belegt"],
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
	var s := "Fragen: was bricht ab, seit wann (Treiber-Update am Montag), eher nach Pausen (ja). Keine neue Karte. "
	s += "cmd: ping fs01 -n 200 – einzelne „Allgemeiner Fehler“; Get-WinEvent System Id 27 – Verbindung alle paar Minuten getrennt. Stehpult, Switch: Gi0/5 up/down, EEE beidseitig. "
	s += "Get-NetAdapterAdvancedProperty – Energy-Efficient Ethernet Enabled; Set-NetAdapterAdvancedProperty -Name Ethernet -DisplayName \"Energy-Efficient Ethernet\" -DisplayValue Disabled. Dauerping ohne Verlust. Ticket, Meister informieren."
	return s
