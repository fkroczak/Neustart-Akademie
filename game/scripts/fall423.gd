class_name Fall423
extends FallAdmin
## Auftrag 4.23: „Netzlaufwerke weg – Uhr geht falsch“ – Der Empfangs-PC der Kanzlei Berg steht auf Werkbank 2
## (per VPN im Kundennetz). Der Dienst „Zeitgeber“ (w32time) ist deaktiviert, die Systemuhr läuft 11 Minuten vor.
## Kerberos erlaubt höchstens 5 Minuten Abweichung: net use endet mit Systemfehler 1398. Methode: net use, Uhrzeit
## mit dem DC vergleichen (net time \\SRV-DC01), w32tm /query /status (Dienst nicht gestartet), services.msc:
## Zeitgeber auf Automatisch und starten, w32tm /resync, net use erneut. Falle: Kennwort zurücksetzen.
## Fehlerbild: adm-zeitabweichung. Keine Koordinaten (Admin-PC von FallAdmin).

const DIENST := "Zeitgeber"
const VERSATZ := 660   ## Sekunden vor
const FREIGABE := "\\\\srv-dc01\\kanzlei"

const FRAGEN_423 := [
	{"id": "was", "frage": "Was genau geht nicht?",
		"antwort": "Das Laufwerk K: ist weg, und beim Verbinden kommt eine Fehlermeldung mit Zeit und Datum.",
		"notiz": "Netzlaufwerk K: (\\\\SRV-DC01\\Kanzlei) lässt sich nicht verbinden, Meldung zu Zeit/Datum."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit ein paar Tagen. Mein Neffe hat neulich den PC „schneller gemacht“ und Dienste ausgeschaltet.",
		"notiz": "Dienste wurden von Hand abgeschaltet: Zeitsynchronisierung prüfen."},
	{"id": "andere", "frage": "Geht es an den anderen PCs in der Kanzlei?",
		"antwort": "Ja, nur der Empfang hat das Problem.",
		"notiz": "Nur ein Client betroffen: Server und Konto vermutlich in Ordnung."},
	# Fangfrage
	{"id": "kennwort", "falle": true, "frage": "Soll ich einfach Ihr Kennwort zurücksetzen?",
		"antwort": "Mein Kennwort stimmt doch, ich komme ja an den PC.",
		"notiz": "Falle: Das Kennwort ist nicht das Problem. Erst die Fehlermeldung lesen."},
]

const ZEILEN_423 := [
	{"id": "fa", "text": "Anfrage: Empfangs-PC Kanzlei Berg, Netzlaufwerk K: lässt sich nicht verbinden"},
	{"id": "befund", "text": "Befund: Systemfehler 1398, Uhr 11 Minuten vor dem DC, Dienst Zeitgeber deaktiviert"},
	{"id": "kennwort", "text": "Kennwort des Benutzers zurückgesetzt"},
	{"id": "hand", "text": "Uhrzeit von Hand gestellt"},
	{"id": "inst", "text": "Zeitgeber auf Automatisch gestellt und gestartet, w32tm /resync"},
	{"id": "test1", "text": "Test: net use K: erfolgreich, Uhrzeit stimmt mit SRV-DC01 überein"},
	{"id": "kunde", "text": "Kundin informiert: keine Dienste abschalten, Zeitsynchronisierung ist für die Anmeldung nötig"},
]

var fehler_gesehen := false    ## net use mit Systemfehler 1398
var zeit_verglichen := false   ## net time \\SRV-DC01 bei Abweichung
var getestet := false          ## net use nach der Behebung erfolgreich
var hand_gestellt := false


func _init() -> void:
	last_line = "Hallo, Brückner von der Kanzlei Berg. Ich bringe den Empfangs-PC – das Netzlaufwerk ist weg."


func auftrag_id() -> String:
	return "4.23"


func titel() -> String:
	return "Auftrag 4.23: „Netzlaufwerk weg – Uhr geht falsch“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_423


func ticket_zeilen() -> Array:
	return ZEILEN_423


func ticket_nr() -> String:
	return "#20261222-423"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg. Am Empfangs-PC lässt sich K: nicht mehr verbinden.", "farbe": Color(0.3, 0.38, 0.5)}


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	super(pc, c13)
	ad_geoeffnet_flag = true
	pc.uhr_versatz = VERSATZ
	pc.os_benutzer = "empfang"


func on_post_start() -> void:
	super()
	var d := _dienst()
	if not d.is_empty() and not _eingerichtet:
		_eingerichtet = true
		d[2] = ""
		d[3] = "Deaktiviert"


var _eingerichtet := false


func _os() -> FensterOS:
	return Game.hud.bildschirm.os if Game.hud and Game.hud.bildschirm else null


func _dienst() -> Array:
	var os := _os()
	if os:
		for d in os.dienste:
			if d[0] == DIENST:
				return d
	return []


func _laeuft() -> bool:
	var d := _dienst()
	return not d.is_empty() and d[2] == "Wird ausgeführt"


func _automatisch() -> bool:
	var d := _dienst()
	return not d.is_empty() and d[3] == "Automatisch"


func _zeit_ok() -> bool:
	return absi(Game.pc.uhr_versatz) < 300


func _uhr(versatz: int) -> String:
	var t := int(Fall1.START_CLOCK + game_time) + versatz
	var d := Time.get_date_dict_from_system()
	return "%02d.%02d.%d %02d:%02d:%02d" % [d["day"], d["month"], d["year"], t / 3600 % 24, t / 60 % 60, t % 60]


func dienst_geaendert(name_: String, status: String, starttyp: String) -> void:
	if name_ == DIENST:
		log_event("Dienst Zeitgeber: %s, Starttyp %s" % [status if status != "" else "beendet", starttyp])


func cmd_eigen(prog: String, args: Array) -> Variant:
	var a := " ".join(args).to_lower()
	match prog:
		"net":
			if args.size() >= 1 and str(args[0]).to_lower() == "time":
				if not _zeit_ok() and not zeit_verglichen:
					zeit_verglichen = true
					log_event("net time: SRV-DC01 %s, PC %s" % [_uhr(0), _uhr(Game.pc.uhr_versatz)])
				return "Aktuelle Zeit an \\\\SRV-DC01 ist %s.\n\nDer Befehl wurde erfolgreich ausgeführt." % _uhr(0)
			if args.size() >= 1 and str(args[0]).to_lower() == "use":
				if args.size() < 3:
					return "Neue Verbindungen werden gespeichert.\n\nEs sind keine Einträge in der Liste."
				if not FREIGABE in a:
					return "Systemfehler 67 aufgetreten.\n\nDer Netzwerkname wurde nicht gefunden."
				if not _zeit_ok():
					if not fehler_gesehen:
						fehler_gesehen = true
						log_event("net use K: Systemfehler 1398 (Zeitabweichung)")
					return "Systemfehler 1398 aufgetreten.\n\nDie Zeit und/oder das Datum unterscheiden sich zwischen dem Client und dem Server."
				if not getestet:
					getestet = true
					log_event("Funktionstest: net use K: erfolgreich")
				return "Der Befehl wurde erfolgreich ausgeführt."
			return null
		"time":
			return _uhr(Game.pc.uhr_versatz).split(" ")[1].substr(0, 5)
		"w32tm":
			if a.begins_with("/query /status"):
				if not _laeuft():
					return "Der folgende Fehler ist aufgetreten: Der Dienst wurde nicht gestartet. (0x80070426)"
				return "Sprungindikator: 0(keine Warnung)\nStratum: 4 (Sekundärreferenz - synchr. über (S)NTP)\nQuelle: SRV-DC01.kanzlei-berg.local\nLetzte erfolgreiche Synchronisierungszeit: %s" % _uhr(Game.pc.uhr_versatz)
			if a.begins_with("/resync"):
				if not _laeuft():
					return "Der folgende Fehler ist aufgetreten: Der Dienst wurde nicht gestartet. (0x80070426)"
				Game.add_time(5)
				if Game.pc.uhr_versatz != 0:
					Game.pc.uhr_versatz = 0
					log_event("w32tm /resync: Uhr mit SRV-DC01 synchronisiert")
				return "Befehl zur Neusynchronisierung wird an den lokalen Computer gesendet...\nDer Befehl wurde erfolgreich ausgeführt."
			return "w32tm /query /status   Status der Zeitsynchronisierung\nw32tm /resync          Uhr sofort mit der Zeitquelle abgleichen"
	return null


func informieren_text() -> String:
	return "Hinweis: Zeitsynchronisierung nicht abschalten"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Fünf Minuten reichen schon? Das sage ich meinem Neffen. Danke!"
	log_event("Kunde informiert (Zeitgeber nötig, keine Dienste abschalten)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return fehler_gesehen or zeit_verglichen or _zeit_ok()


func admin_ziel() -> String:
	if not _zeit_ok():
		return "Am PC: net use K: %s – Fehlermeldung lesen, Uhrzeit mit dem Server vergleichen (net time \\\\SRV-DC01)." % FREIGABE
	if not _automatisch():
		return "Uhr stimmt – aber bleibt das so? Dienst Zeitgeber in services.msc prüfen (Starttyp)."
	if not getestet:
		return "Prüfen: net use K: %s" % FREIGABE
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not fehler_gesehen:
		return "In der Eingabeaufforderung: net use K: %s – die Meldung nennt die Ursache." % FREIGABE
	if not _zeit_ok() and not _laeuft():
		return "Kerberos erlaubt 5 Minuten Abweichung. w32tm braucht den Dienst Zeitgeber: services.msc, Starttyp Automatisch, Starten, dann w32tm /resync."
	if not _zeit_ok():
		return "Dienst läuft: w32tm /resync gleicht die Uhr mit dem Domänencontroller ab."
	return "net use K: erneut – dann Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return fehler_gesehen and zeit_verglichen
		"inst":
			return _automatisch() and _laeuft() and _zeit_ok()
		"test1":
			return getestet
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
	var bronze: bool = _zeit_ok() and _laeuft()
	var silver: bool = bronze and _automatisch() and getestet and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and fehler_gesehen and zeit_verglichen and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Uhr synchronisiert, Zeitgeber läuft"],
		[_automatisch(), "Zeitgeber startet automatisch (bleibt nach dem Neustart synchron)"],
		[getestet, "Funktionstest: net use K: erfolgreich"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[fehler_gesehen and zeit_verglichen and doc.get("befund", false), "Sonderleistung: Fehler 1398 und Zeitvergleich belegt und dokumentiert"],
		[informed, "Kunde informiert"],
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
	var s := "Fragen: was geht nicht (K: mit Meldung zu Zeit/Datum), seit wann (Neffe hat Dienste abgeschaltet), nur dieser PC? Kein Kennwort auf Verdacht zurücksetzen. "
	s += "cmd: net use K: \\\\srv-dc01\\kanzlei – Systemfehler 1398. net time \\\\SRV-DC01 zeigt: Die Uhr des PCs läuft 11 Minuten vor, Kerberos erlaubt 5. "
	s += "w32tm /query /status: Dienst nicht gestartet. services.msc: Zeitgeber auf Automatisch, Starten. w32tm /resync. Nicht von Hand stellen – ohne Dienst läuft die Uhr wieder weg. "
	s += "net use K: erneut: erfolgreich. Ticket, Kunden informieren."
	return s
