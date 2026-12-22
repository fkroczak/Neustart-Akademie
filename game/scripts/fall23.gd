class_name Fall23
extends Fall13
## Auftrag 2.3: „Kein Internet“ – der Onboard-LAN-Controller ist nach einem Gewitter (Überspannung über
## das LAN-Kabel) defekt: keine Link-LED, Geräte-Manager Code 10, ipconfig listet keinen Adapter.
## Methode: Schicht 1 von außen nach innen prüfen (Link-LED, Kabeltester, Switch-Port), dann Geräte-Manager.
## Lösung: PCIe-Netzwerkkarte in den freien x1-Steckplatz, Treiber vom Werkstatt-Stick (online geht ja nicht),
## defekten Onboard-Controller im UEFI deaktivieren, Funktionstest mit ipconfig und ping.
## Fehlerkatalog: hw-nic-onboard. Sicheres Arbeiten wie Fall13. Keine Koordinaten; das Gerät baut GamingPC.

const FRAGEN_23 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Seit vorgestern kein Internet am PC. Handy und Laptop gehen im WLAN ganz normal.",
		"notiz": "Nur der PC betroffen, andere Geräte gehen: Router und Anschluss sind in Ordnung. Fehler am PC oder seinem Kabel."},
	{"id": "led", "frage": "Leuchtet hinten am Netzwerkanschluss etwas?",
		"antwort": "Da hat sonst immer was Grünes geblinkt. Jetzt ist es dunkel.",
		"notiz": "Link-LED aus: Schicht 1 – Kabel, Gegenstelle oder Netzwerkchip."},
	{"id": "gewitter", "frage": "Ist vorher etwas passiert?",
		"antwort": "Vorgestern Nacht war ein heftiges Gewitter. Danach ging's nicht mehr.",
		"notiz": "Gewitter: Überspannung kann über das LAN-Kabel den Netzwerkchip zerstören."},
	{"id": "freigabe", "frage": "Darf ich eine Netzwerkkarte einbauen, falls der Anschluss defekt ist?",
		"antwort": "Ja, gern – Hauptsache kein neues Mainboard, das wäre mir zu teuer.",
		"notiz": "Freigabe für eine PCIe-Netzwerkkarte statt Mainboardtausch."},
	{"id": "router", "falle": true, "frage": "Soll ich Ihnen einen neuen Router mitgeben?",
		"antwort": "Einen Router? Handy und Laptop gehen doch …",
		"notiz": "Falle: Andere Geräte gehen, der Router ist nicht die Ursache."},
]

const ZEILEN_23 := [
	{"id": "fa", "text": "Fehleraufnahme: kein Netzwerk am PC, Link-LED aus, andere Geräte gehen (Kundenangabe)"},
	{"id": "nach", "text": "Fehlerbild nachgestellt: ipconfig ohne Adapter, ping „Allgemeiner Fehler“"},
	{"id": "kabel", "text": "Kabeltester: Patchkabel in Ordnung (Adern 1–8 durchgängig)"},
	{"id": "dm", "text": "Geräte-Manager: Onboard-Netzwerkcontroller Code 10 – Gerät startet nicht"},
	{"id": "router", "text": "Router der Kundin als Ursache ermittelt"},
	{"id": "treiber_alt", "text": "Onboard-Treiber neu installiert – Fehler damit behoben"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "einbau", "text": "PCIe-Netzwerkkarte 2,5 GbE eingebaut, Treiber installiert"},
	{"id": "uefi", "text": "Defekten Onboard-LAN-Controller im UEFI deaktiviert"},
	{"id": "ping", "text": "Funktionstest: ipconfig zeigt DHCP-Adresse, ping auf Gateway/Internet erfolgreich"},
	{"id": "test1", "text": "Funktionstest: OS-Start, ordnungsgemäß heruntergefahren, Gehäuse verschlossen"},
	{"id": "kunde", "text": "Kundin informiert: Netzwerkchip defekt (Überspannung), Netzwerkkarte eingebaut"},
]

var nachgestellt := false        ## ping ohne Adapter („Allgemeiner Fehler“) vor der Reparatur
var kabel_vorher := false        ## Kabeltester vor dem Einbau der Karte
var ping_ok := false             ## erfolgreicher ping über die neue Karte


func _init() -> void:
	last_line = "Hallo! Mein PC kommt nicht mehr ins Internet. Am Router liegt's nicht, das Handy geht."


func auftrag_id() -> String:
	return "2.3"


func titel() -> String:
	return "Auftrag 2.3: „Kein Internet“"


func richtzeit() -> float:
	return 2700.0


func fragen() -> Array:
	return FRAGEN_23


func ticket_zeilen() -> Array:
	return ZEILEN_23


func ticket_nr() -> String:
	return "#20261222-03"


func kunde() -> Dictionary:
	return {"name": "Frau Kaya", "kuerzel": "AK", "rolle": "Privatkundin · Homeoffice",
		"info": "Frau Kaya, Privatkundin. Ihr PC kommt seit einem Gewitter nicht mehr ins Netz.", "farbe": Color(0.55, 0.35, 0.45)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "kaya"
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	var g := pc as GamingPC
	g.set_eps(true)
	g.nic.onboard_defekt = true
	g.bios_seite = "main"
	g.nic.geaendert.connect(_on_nic_geaendert)
	_werkstatt_rangieren()


## Die Werkbank-Dosen WBx-1 sind in diesem Auftrag auf den Switch rangiert (bekannt gute Gegenstelle).
func _werkstatt_rangieren() -> void:
	if Game.net == null or Game.net.rack == null:
		return
	var rk: ServerRack = Game.net.rack
	for n in [5, 9]:
		if rk.panel[n - 1].plug == null and rk.switch_ports[n - 1].plug == null:
			rk._cable(rk.panel[n - 1], rk.switch_ports[n - 1], Color(0.15, 0.35, 0.8), 0.35)


## Meldung der Eingabeaufforderung (FensterCmd.ping).
func ping_ergebnis(art: String, erreichbar: bool) -> void:
	var pc: GamingPC = Game.pc
	if not erreichbar and pc.nic.adapter_name() == "" and not nachgestellt:
		nachgestellt = true
		log_event("ping ohne Netzwerkadapter: „Allgemeiner Fehler“")
	if erreichbar and art in ["gateway", "internet"] and pc.nic.adapter_name() == Netzwerkkarte.KARTE and not ping_ok:
		ping_ok = true
		log_event("ping über die neue Netzwerkkarte erfolgreich (%s)" % ("Gateway" if art == "gateway" else "Internet"))


## Meldung des Kabeltesters.
func kabel_geprueft() -> void:
	if not (Game.pc as GamingPC).nic.pcie:
		kabel_vorher = true


func _behoben() -> bool:
	var pc: GamingPC = Game.pc
	return pc.nic.pcie and pc.nic.treiber


## Treiber im laufenden Betrieb installiert: dieser Start zählt als Start nach der Reparatur.
func _on_nic_geaendert() -> void:
	if _behoben() and cur != null:
		cur["nach_reparatur"] = true


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _behoben()


func _objective() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not pc.nic.pcie:
		if not pc.nic.befund_code10:
			return "Netzwerk prüfen: Link-LED, Kabel (Kabeltester), im OS ipconfig und Geräte-Manager."
		return "Onboard-Controller defekt: Netzwerkkarte in den freien PCIe-x1-Steckplatz einbauen."
	if not pc.nic.treiber:
		return "Treiber für die Netzwerkkarte installieren: Geräte-Manager, Treiber aktualisieren."
	if pc.cmos.onboard_lan:
		return "Defekten Onboard-LAN-Controller im UEFI deaktivieren ([F2] beim Start)."
	if not ping_ok:
		return "Funktionstest: Kabel an die Netzwerkkarte, ipconfig und ping auf Gateway oder Internet."
	return "Teste das Gerät, dokumentiere im Ticket [N] und übergib es der Kundin."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not pc.nic.pcie:
		if not kabel_vorher:
			return "Patchkabel in den Kabeltester auf der Matte stecken (Master und Remote), [E] prüft die Adern."
		if not pc.nic.befund_code10:
			return "Kabel ist gut, Dose WB-1 ist rangiert. Im OS: Win+X > Geräte-Manager, Netzwerkadapter ansehen."
		return "Netzstecker ziehen, ESD-Armband, Seitenteil ab. Karte aus „Ersatzteile“, Schraubendreher aus „Werkzeug“."
	if not pc.nic.treiber:
		return "Online suchen geht ohne Netz nicht: Boot-Stick einstecken (Ordner \\Treiber), dann im Geräte-Manager „Treiber aktualisieren“."
	if pc.cmos.onboard_lan:
		return "Beim Start [F2], Zeile „Onboard-LAN-Controller“ mit [Enter] umschalten, [F10] speichern."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Der Blitz hat den Netzwerkchip erwischt? Gut, dass es nur eine Karte war. Danke!"
	log_event("Kundin informiert")
	talk_customer()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var pc: GamingPC = Game.pc
	match id:
		"fa":
			return true
		"nach":
			return nachgestellt
		"kabel":
			return kabel_vorher
		"dm":
			return pc.nic.befund_code10
		"esd":
			return case_opened and esd_ok and strom_ok
		"einbau":
			return _behoben()
		"uefi":
			return not pc.cmos.onboard_lan
		"ping":
			return ping_ok
		"test1":
			return good >= 1 and not pc.side_open
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var pc: GamingPC = Game.pc
	var good := 0
	for cy in cycles:
		if cy.get("nach_reparatur", false) and cy["with_image"] and cy["clean"]:
			good += 1
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var zu: bool = not pc.side_open
	var doc_core: bool = doc.get("fa", false) and doc.get("einbau", false)
	var doc_ok: bool = false_claims.is_empty() and doc_core
	var in_time := game_time <= richtzeit()
	var sicher: bool = case_opened and esd_ok and strom_ok
	var bronze: bool = _behoben()
	var silver: bool = bronze and ping_ok and doc.get("ping", false) and good >= 1 and zu and doc_ok and doc.get("test1", false)
	var sonder: bool = kabel_vorher and doc.get("kabel", false) and pc.nic.befund_code10 and doc.get("dm", false)
	var uefi: bool = not pc.cmos.onboard_lan and doc.get("uefi", false)
	var gold: bool = silver and sonder and uefi and sicher and doc.get("esd", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: Netzwerkkarte eingebaut, Treiber installiert"],
		[ping_ok and doc.get("ping", false), "Nachweis: ping über die neue Karte erfolgreich, dokumentiert"],
		[good >= 1, "OS-Start nach der Reparatur, ordnungsgemäß heruntergefahren"],
		[zu, "Gehäuse wieder verschlossen"],
		[doc_core, "Ticket: Fehleraufnahme und Einbau dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[sonder, "Sonderleistung: Kabel getestet und Code 10 im Geräte-Manager belegt, dokumentiert"],
		[uefi, "Defekten Onboard-Controller im UEFI deaktiviert, dokumentiert"],
		[sicher and doc.get("esd", false), "Stromlos und mit ESD-Armband gearbeitet, im Ticket dokumentiert"],
		[informed, "Kundin informiert"],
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
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": good, "time": game_time}


func _idealer_weg() -> String:
	var s := "Fragen stellen: nur der PC betroffen, Link-LED aus, Gewitter vorher, Netzwerkkarte freigegeben. Keinen Router anbieten. "
	s += "Patchkabel im Kabeltester prüfen (in Ordnung), PC an die rangierte Dose WB-1: Link-LED bleibt aus. Im OS: ipconfig zeigt keinen Adapter, ping „Allgemeiner Fehler“, Geräte-Manager: Onboard-Controller mit Code 10. "
	s += "Herunterfahren, Netzstecker ziehen, ESD-Armband, Seitenteil ab, PCIe-Netzwerkkarte in den x1-Steckplatz. Beim Start [F2]: Onboard-LAN deaktivieren, [F10]. "
	s += "Boot-Stick einstecken, Geräte-Manager > Ethernet-Controller > Treiber aktualisieren. Kabel an die Karte, ipconfig (10.20.0.57) und ping auf Gateway und Internet. Herunterfahren, Gehäuse zu, Ticket, Kundin informieren."
	return s
