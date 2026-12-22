class_name Fall52
extends FallAdmin
## Auftrag 5.2: „Netz ist plötzlich langsam“ – interner Auftrag: Auf Werkbank 2 dauert das Laden der Images
## vom Werkstatt-Server zehnmal so lange wie sonst. Das Patchkabel zwischen PC und Dose WB2-1 war in der
## Schublade eingeklemmt: Adernpaar 7/8 unterbrochen, die Netzwerkkarten handeln nur 100 Mbit/s aus
## (Gigabit braucht alle vier Paare). Methode: Kopierrate messen (robocopy), Übertragungsrate in ncpa.cpl
## ablesen, Kabel mit dem Kabeltester prüfen, tauschen, erneut messen. Falle: gleich den Switch tauschen.
## Fehlerkatalog: net-kabel-100mbit. Koordinaten: PC am Stellplatz von Werkbank 2 (Workbench.pc_spot()).

const FRAGEN_52 := [
	{"id": "was", "frage": "Was genau ist langsam?",
		"antwort": "Ein Windows-Image vom Server ziehen dauert fast zehn Minuten. Sonst ist das in einer Minute durch.",
		"notiz": "Kopieren von FS01 etwa zehnmal langsamer als üblich – typisch für 100 statt 1000 Mbit/s."},
	{"id": "seit", "frage": "Seit wann, ist etwas passiert?",
		"antwort": "Seit heute früh. Gestern hat die Schublade an Werkbank 2 geklemmt, da lag das Netzwerkkabel drin.",
		"notiz": "Patchkabel an WB2 war in der Schublade eingeklemmt – mechanischer Schaden möglich."},
	{"id": "andere", "frage": "Sind die anderen Werkbänke auch langsam?",
		"antwort": "Nein, Werkbank 1 ist normal schnell.",
		"notiz": "Nur WB2 betroffen: Switch und Server in Ordnung, Fehler auf der Strecke von WB2."},
	# Fangfrage
	{"id": "switch", "falle": true, "frage": "Ich tausche gleich den Switch, der ist bestimmt hinüber, okay?",
		"antwort": "Den ganzen Switch? Dann steht die Werkstatt eine Stunde still – und Werkbank 1 geht doch.",
		"notiz": "Falle: Erst messen und die Strecke eingrenzen. Der Switch läuft für alle anderen Plätze."},
]

const ZEILEN_52 := [
	{"id": "fa", "text": "Anfrage: Werkbank 2, Kopieren vom Werkstatt-Server etwa zehnmal langsamer"},
	{"id": "befund", "text": "Befund: Übertragungsrate 100 MBit/s; Kabeltester: Patchkabel WB2, Ader 7 und 8 ohne Durchgang"},
	{"id": "switch", "text": "Switch getauscht"},
	{"id": "nic", "text": "Netzwerkkarte auf 100 Mbit/s fest eingestellt"},
	{"id": "inst", "text": "Patchkabel PC – Dose WB2-1 gegen ein neues Cat-6A-Kabel getauscht"},
	{"id": "test1", "text": "Test: Übertragungsrate 1,0 GBit/s, Kopieren vom Server wieder rund 110 MB/s"},
	{"id": "kunde", "text": "Werkstattleitung informiert: Kabel nicht in Schubladen führen, gequetschtes Kabel entsorgt"},
]

var gemessen := false    ## Kopierrate oder Übertragungsrate bei 100 Mbit/s gesehen
var getestet := false    ## Kabeltester hat das defekte Kabel gefunden
var nachher := false     ## nach dem Tausch 1 Gbit/s gemessen
var altes_kabel: Cable = null


func _init() -> void:
	last_line = "Moin! Werkbank 2 ist heute total lahm im Netz. Images vom Server ziehen dauert ewig."


func auftrag_id() -> String:
	return "5.2"


func titel() -> String:
	return "Auftrag 5.2: „Netz ist plötzlich langsam“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_52


func ticket_zeilen() -> Array:
	return ZEILEN_52


func ticket_nr() -> String:
	return "#20261222-52"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Werkbank 2 ist im Netz langsam.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


## Werkstatt-PC auf Werkbank 2 an Dose WB2-1 (Patchpanel 5 > Switch-Port 5); Patchkabel Ader 7/8 offen.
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
	altes_kabel = b.spawn_patch(null)
	altes_kabel.adern_offen = [7, 8]
	pc.port("rj45").try_insert(altes_kabel.plug_a)
	b.duct.jacks[0].try_insert(altes_kabel.plug_b)
	_werkstatt_rangieren()


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke dir. Der PC steht auf Werkbank 2."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Der PC steht auf Werkbank 2." % ticket_nr())


func _status() -> Dictionary:
	return Game.net.pc_status(Game.pc) if Game.net else {}


func _behoben() -> bool:
	var st := _status()
	return st.get("link", false) and int(st.get("vlan", 0)) == 20 and int(st.get("mbit", 0)) == 1000


func _messung(m: int) -> void:
	if m == 100 and not gemessen:
		gemessen = true
		log_event("Messung: nur 100 Mbit/s")
	elif m == 1000 and _behoben():
		nachher = true


func rate_angezeigt(m: int) -> void:
	_messung(m)


## robocopy \\fs01\images C:\images: Kopierrate nach Link-Geschwindigkeit (5,2 GB Image).
func robocopy(args: Array) -> String:
	if args.size() < 2:
		return "ROBOCOPY Quelle Ziel [Datei]\n  Beispiel: robocopy \\\\fs01\\images C:\\images win11.wim"
	var quelle: String = str(args[0])
	if not quelle.begins_with("\\\\fs01"):
		return "FEHLER 53 (0x00000035) Quellverzeichnis wird abgerufen %s\nDer Netzwerkpfad wurde nicht gefunden." % quelle
	var st := _status()
	if not st.get("link", false) or int(st.get("vlan", 0)) != 20:
		return "FEHLER 53 (0x00000035) Quellverzeichnis wird abgerufen %s\nDer Netzwerkpfad wurde nicht gefunden." % quelle
	var m := int(st.get("mbit", 1000))
	var mbs := 112.4 if m >= 1000 else 11.3
	var sek := int(5200.0 / mbs)
	Game.add_time(sek)
	_messung(m)
	return "-------------------------------------------------------------------------------\n   ROBOCOPY     ::     Robustes Dateikopieren\n-------------------------------------------------------------------------------\n  Quelle : %s\\\n    Ziel : %s\\\n  Dateien : win11.wim\n\n              Insgesamt   Kopiert\n  Dateien :         1         1\n    Bytes :    5.20 g    5.20 g\n   Zeiten :   0:%02d:%02d\n\n  Geschwindigkeit : %s MB/Sek." % [quelle, str(args[1]), sek / 60, sek % 60, str(mbs).replace(".", ",")]


func kabel_defekt(_offen: Array) -> void:
	if not getestet:
		getestet = true


func _ursache_bekannt() -> bool:
	return getestet or _behoben()


func informieren_text() -> String:
	return "Hinweis: Kabel nicht durch Schubladen führen, altes Kabel entsorgt"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Ein Kabel! Und ich wollte schon einen neuen Switch bestellen. Danke!"
	log_event("Werkstattleitung informiert (gequetschtes Kabel)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Meister Schröder am Tresen ansprechen: Was ist langsam?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	if not gemessen and not _behoben():
		return "Messen: ncpa.cpl (Übertragungsrate) oder robocopy vom Server."
	if not _behoben():
		return "Patchkabel mit dem Kabeltester prüfen und tauschen."
	if not nachher:
		return "Nach dem Tausch erneut messen."
	return "Ticket [N], Hinweis an den Meister, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was genau ist langsam, seit wann, alle oder nur ein Platz?"
	if not gemessen and not _behoben():
		return "Win+R „ncpa.cpl“ zeigt die Übertragungsrate. Oder miss: „robocopy \\\\fs01\\images C:\\images win11.wim“."
	if not _behoben():
		return "100 MBit/s statt 1 GBit/s: Meist fehlt ein Adernpaar. Kabel an beiden Enden abziehen und in den Kabeltester stecken."
	return "Mit neuem Kabel nochmal messen und das Ergebnis ins Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return gemessen and getestet
		"inst":
			return _behoben() and (altes_kabel == null or not is_instance_valid(altes_kabel) or altes_kabel.plug_a.port != Game.pc.port("rj45"))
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
	var gold: bool = silver and gemessen and getestet and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Werkbank 2 wieder mit 1 GBit/s im Werkstatt-VLAN"],
		[nachher, "Funktionstest: Rate bzw. Kopiergeschwindigkeit nach dem Tausch gemessen"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[gemessen and getestet and doc.get("befund", false), "Sonderleistung: vorher gemessen, Kabel geprüft, dokumentiert"],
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
	var s := "Fragen: was ist langsam, seit wann (Schublade), betrifft es nur Werkbank 2? Nicht auf Verdacht den Switch tauschen. "
	s += "PC: Win+R „ncpa.cpl“ zeigt 100 MBit/s statt 1,0 GBit/s, „robocopy \\\\fs01\\images C:\\images win11.wim“ nur rund 11 MB/s. "
	s += "Patchkabel an PC und Dose abziehen, in den Kabeltester: Ader 7 und 8 ohne Durchgang. Gigabit braucht alle vier Paare, mit drei handeln die Karten 100 Mbit/s aus. "
	s += "Neues Patchkabel aus der Werkbank, erneut messen: 1,0 GBit/s, rund 110 MB/s. Ticket, Meister informieren, altes Kabel entsorgen."
	return s
