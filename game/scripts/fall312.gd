class_name Fall312
extends Fall13
## Auftrag 3.12: „PC wacht nachts von selbst auf“ – Herr Arslans PC geht abends in den Energiesparmodus und ist
## morgens wieder an. Ursache: die empfindliche Maus darf den PC aus dem Standby aktivieren; schon das Vibrieren
## des Schreibtischs (Waschmaschine nebenan) weckt ihn. Methode: powercfg /lastwake (letzte Weckquelle),
## powercfg /devicequery wake_armed (alle Geräte, die wecken dürfen), Geräte-Manager > Maus > Eigenschaften >
## Energieverwaltung: Haken entfernen; Tastatur bleibt (Kunde weckt morgens mit der Tastatur). Gegenprobe mit
## /devicequery. Falle: Energiesparmodus ganz abschalten. Fehlerkatalog: os-standby-maus. Keine Koordinaten.

const MAUS := "HID-konforme Maus"
const TASTATUR := "HID-Tastatur"

const FRAGEN_312 := [
	{"id": "was", "frage": "Was genau passiert?",
		"antwort": "Ich schicke den PC abends in den Energiesparmodus. Morgens läuft er wieder, Lüfter an, Bildschirm hell. Jede Nacht!",
		"notiz": "PC wacht aus dem Standby auf. Weckquelle ermitteln: powercfg /lastwake."},
	{"id": "wo", "frage": "Wo steht der PC? Gibt es Erschütterungen?",
		"antwort": "Im Arbeitszimmer, direkt an der Wand zum Bad. Nachts läuft da oft die Waschmaschine … Ach, und die Maus ist so eine empfindliche Gaming-Maus.",
		"notiz": "Erschütterungen über den Schreibtisch, empfindliche Maus: Maus als Weckquelle wahrscheinlich."},
	{"id": "tastatur", "frage": "Wie wecken Sie den PC morgens?",
		"antwort": "Mit der Leertaste. Das soll bitte so bleiben.",
		"notiz": "Tastatur darf weiter wecken, nur die Maus nicht."},
	# Fangfrage
	{"id": "nie", "falle": true, "frage": "Ich schalte den Energiesparmodus einfach ganz ab, dann ist Ruhe – okay?",
		"antwort": "Dann läuft der PC die ganze Nacht? Das kostet doch Strom. Ich will ihn ja schlafen lassen.",
		"notiz": "Falle: Standby abschalten behebt nicht die Ursache und verschwendet Strom."},
]

const ZEILEN_312 := [
	{"id": "fa", "text": "Fehleraufnahme: PC wacht nachts aus dem Energiesparmodus auf"},
	{"id": "befund", "text": "Befund: powercfg /lastwake – Weckquelle HID-konforme Maus"},
	{"id": "netzteil", "text": "Netzteil defekt (schaltet selbst ein), Austausch empfohlen"},
	{"id": "inst", "text": "Geräte-Manager: Maus darf den PC nicht mehr aus dem Standby aktivieren, Tastatur weiterhin"},
	{"id": "nie", "text": "Energiesparmodus deaktiviert"},
	{"id": "test1", "text": "Gegenprobe: powercfg /devicequery wake_armed listet die Maus nicht mehr"},
	{"id": "kunde", "text": "Kunde informiert: Wecken mit der Tastatur, Maus weckt nicht mehr"},
]

var wecken := {}             ## Gerätename -> darf aus dem Standby wecken
var befund := false          ## /lastwake gelesen
var gegenprobe := false      ## /devicequery wake_armed nach der Änderung, ohne Maus
var standby_aus := false


func _init() -> void:
	last_line = "Hallo! Mein PC geht nachts von selbst wieder an. Spukt es da?"


func auftrag_id() -> String:
	return "3.12"


func titel() -> String:
	return "Auftrag 3.12: „PC wacht nachts von selbst auf“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_312


func ticket_zeilen() -> Array:
	return ZEILEN_312


func ticket_nr() -> String:
	return "#20261222-312"


func kunde() -> Dictionary:
	return {"name": "Herr Arslan", "kuerzel": "HA", "rolle": "Privatkunde · PC",
		"info": "Herr Arslan, Privatkunde. Der PC wacht jede Nacht aus dem Energiesparmodus auf.", "farbe": Color(0.3, 0.4, 0.5)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "arslan"
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	(pc as GamingPC).set_eps(true)
	wecken = {MAUS: true, TASTATUR: true, _nic(pc): true}


func _nic(pc = null) -> String:
	var g = pc if pc != null else Game.pc
	var n: String = g.nic_name() if g is GamingPC else ""
	return n if n != "" else "Kronwerk Gigabit-Netzwerkadapter"


func _armed() -> Array:
	var a: Array = []
	for k in wecken:
		if wecken[k]:
			a.append(k)
	return a


# ---------------------------------------------------------------- Fenster OS

func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog != "powercfg":
		return null
	var a := " ".join(args).to_lower().replace("-", "/")
	if a.begins_with("/lastwake"):
		if not befund:
			befund = true
			log_event("powercfg /lastwake: Weckquelle %s" % MAUS)
		return "Verlauf der Aktivierung - Anzahl - 1\nVerlaufsinformationen der Aktivierung [0]\n  Anzahl der Aktivierungsquellen - 1\n  Aktivierungsquelle [0]\n    Typ: Gerät\n    Instanzpfad: HID\\VID_2F1A&PID_0D77&MI_00\\7&1B2C3D4&0&0000\n    Anzeigename: \n    Beschreibung: %s\n    Hersteller: (Standardsystemgeräte)" % MAUS
	if a.begins_with("/devicequery wake_armed"):
		var l := _armed()
		if befund and not wecken[MAUS] and not gegenprobe:
			gegenprobe = true
			log_event("powercfg /devicequery wake_armed: %s" % ", ".join(l))
		return "\n".join(l) if not l.is_empty() else "KEINE"
	if a.begins_with("/change standby-timeout-ac 0") or a.begins_with("/change standby/timeout/ac 0"):
		_standby_abschalten()
		return ""
	if a.begins_with("/devicedisablewake"):
		var name_ := " ".join(args.slice(1)).trim_prefix("\"").trim_suffix("\"")
		if wecken.has(name_):
			_setzen(name_, false)
			return ""
		return "Ungültige Parameter -- versuchen Sie \"/?\" für Hilfe"
	return "POWERCFG /LASTWAKE              Letzte Weckquelle anzeigen\nPOWERCFG /DEVICEQUERY wake_armed  Geräte, die den Computer aktivieren dürfen\nPOWERCFG /DEVICEDISABLEWAKE \"Gerät\"  Gerät darf nicht mehr wecken"


func _setzen(name_: String, an: bool) -> void:
	if wecken.get(name_, an) == an:
		return
	wecken[name_] = an
	gegenprobe = false
	add_time(10)
	log_event("%s: Aktivieren aus dem Standby %s" % [name_, "erlaubt" if an else "verboten"])


func _standby_abschalten() -> void:
	if not standby_aus:
		standby_aus = true
		add_time(10)
		malus.append([-10, "Energiesparmodus abgeschaltet: Der PC läuft jetzt jede Nacht durch."])
		log_event("Energiesparmodus deaktiviert")


func geraet_eigenschaften(os, name_: String) -> bool:
	if not wecken.has(name_):
		return false
	var f := FensterAD._dialog(os, "Eigenschaften von %s – Energieverwaltung" % name_, 460.0)
	f.id = "energieverwaltung"
	var cb := FensterAD._haken(f.inhalt, "Gerät kann den Computer aus dem Standbymodus aktivieren", wecken[name_])
	if name_ == _nic():
		f.inhalt.add_child(FensterKonsolen._label("Nur Magic Packet kann den Computer aus dem Standbymodus aktivieren: Ja", 12))
	var ok := FensterOSFenster.knopf("OK")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		_setzen(name_, cb.button_pressed)
		f.schliessen())
	f.inhalt.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"wecken": cb, "ok": ok})
	FensterAD._zeigen(os, f)
	return true


# ---------------------------------------------------------------- Bewertung

func _behoben() -> bool:
	return not wecken.get(MAUS, true)


func _objective() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if Game.pc.state != OfficePC.S.RUNNING:
		return "Anschließen (Tastatur und Maus), starten, Eingabeaufforderung öffnen."
	if not befund:
		return "cmd: powercfg /lastwake – was hat den PC geweckt?"
	if not _behoben():
		return "Geräte-Manager (devmgmt.msc): Maus > Eigenschaften > Energieverwaltung."
	if not gegenprobe:
		return "Gegenprobe: powercfg /devicequery wake_armed."
	return "Herunterfahren, dokumentieren [N], dem Kunden übergeben."


func _tipp_text() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not befund:
		return "„powercfg /lastwake“ in cmd nennt die letzte Weckquelle, „powercfg /devicequery wake_armed“ alle Geräte, die wecken dürfen."
	if not _behoben():
		return "devmgmt.msc > Mäuse und andere Zeigegeräte > HID-konforme Maus > Eigenschaften: Haken „Gerät kann den Computer aus dem Standbymodus aktivieren“ entfernen. Tastatur behalten."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Also morgens einfach die Leertaste, und nachts bleibt er aus. Danke!"
	log_event("Kunde informiert (Tastatur weckt, Maus nicht)")
	talk_customer()


func _doc_truth(id: String, _good: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"netzteil":
			return false
		"inst":
			return _behoben() and wecken.get(TASTATUR, false)
		"nie":
			return standby_aus
		"test1":
			return gegenprobe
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
	var aus: bool = Game.pc.state == OfficePC.S.OFF
	var tast: bool = wecken.get(TASTATUR, false)
	var bronze: bool = _behoben()
	var silver: bool = bronze and tast and not standby_aus and gegenprobe and aus and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and befund and doc.get("befund", false) and asked.has("wo") and asked.has("tastatur") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Maus weckt den PC nicht mehr"],
		[tast, "Tastatur weckt weiterhin (Wunsch des Kunden)"],
		[not standby_aus, "Energiesparmodus bleibt an"],
		[gegenprobe, "Gegenprobe mit powercfg /devicequery wake_armed"],
		[aus, "PC ordentlich heruntergefahren"],
		[doc_core and false_claims.is_empty(), "Ticket: Fehleraufnahme und Instandsetzung, keine falschen Angaben"],
		[befund and doc.get("befund", false), "Sonderleistung: Weckquelle mit powercfg /lastwake belegt"],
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
	var s := "Fragen: was passiert, wo steht der PC (Erschütterungen, empfindliche Maus), wie weckt der Kunde ihn morgens (Tastatur). "
	s += "Starten, cmd: powercfg /lastwake = HID-konforme Maus. powercfg /devicequery wake_armed zeigt Maus, Tastatur, Netzwerkkarte. "
	s += "devmgmt.msc > Maus > Eigenschaften > Energieverwaltung: Haken weg (oder powercfg /devicedisablewake \"HID-konforme Maus\"). Tastatur bleibt. "
	s += "Gegenprobe mit /devicequery, herunterfahren, Ticket. Nicht den Energiesparmodus abschalten."
	return s
