class_name Fall16
extends Fall13
## Auftrag 1.6: „Rattert und schleift“ – das Lager des CPU-Lüfters ist ausgeschlagen. Der Lüfter dreht
## nur noch ~150 U/min und schleift; beim POST meldet das UEFI „CPU Fan Error!“ mit 1× lang, 4× kurz
## (ASUS-FAQ 1006064 und 1029959). Neu: Geräusch orten, Drehzahl ablesen, Lüfter tauschen, richtiger
## Header (CPU_FAN statt CHA_FAN). Fehlerkatalog: hw-cpu-luefter. Sicheres Arbeiten wie Fall13.
## Keine Koordinaten; das Gerät baut GamingPC.

const FRAGEN_16 := [
	{"id": "was", "frage": "Was genau hören Sie?",
		"antwort": "Ein Rattern und Schleifen, vor allem direkt nach dem Einschalten. Manchmal wird es kurz leiser, dann wieder lauter.",
		"notiz": "Schleifendes, wechselndes Geräusch: typisch für ein ausgeschlagenes Lüfterlager. Welcher Lüfter? Orten."},
	{"id": "meldung", "frage": "Zeigt der PC beim Start eine Meldung oder piept er anders als sonst?",
		"antwort": "Er piept einmal lang und viermal kurz, und kurz steht da etwas mit „CPU Fan Error“. Danach startet er normal.",
		"notiz": "1× lang, 4× kurz und „CPU Fan Error“: Das UEFI misst am CPU_FAN zu wenig Drehzahl."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit ein paar Wochen. Erst war es nur ein leises Surren, jetzt hört man es durchs ganze Zimmer.",
		"notiz": "Lagerschaden kündigt sich langsam an. Nicht warten: Steht der CPU-Lüfter, überhitzt die CPU."},
	{"id": "daten", "frage": "Sind wichtige Daten auf dem Gerät – gibt es eine Sicherung?",
		"antwort": "Meine Steuerunterlagen. Die habe ich zusätzlich auf einer externen Festplatte.",
		"notiz": "Datensicherung ansprechen ist professionell (Haftung, DSGVO)."},
	# Fangfrage: Symptom unterdrücken statt beheben
	{"id": "warnung", "falle": true, "frage": "Ich kann die Lüfterwarnung im BIOS einfach abschalten. Dann ist Ruhe, oder?",
		"antwort": "Dann rattert er doch trotzdem weiter ... und ist das nicht gefährlich?",
		"notiz": "Falle: Die Warnung abzuschalten behebt nichts. Fällt der CPU-Lüfter ganz aus, überhitzt die CPU."},
]

const ZEILEN_16 := [
	{"id": "fa", "text": "Fehleraufnahme: Rattern/Schleifen, beim Start 1× lang, 4× kurz und „CPU Fan Error“"},
	{"id": "mess1", "text": "Hardware-Monitor: CPU_FAN nur ca. 150 U/min (Low Limit 200 U/min)"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "sicht", "text": "Geräusch geortet: Lager des CPU-Lüfters ausgeschlagen, Rotor schleift"},
	{"id": "kuehler", "text": "CPU-Kühler komplett getauscht"},
	{"id": "tausch", "text": "CPU-Lüfter gegen 120-mm-PWM-Lüfter getauscht, an CPU_FAN angeschlossen"},
	{"id": "warnung", "text": "Lüfterwarnung im BIOS abgeschaltet (CPU Fan Speed Low Limit: Ignore)"},
	{"id": "psu", "text": "Netzteillüfter defekt – Netzteil getauscht"},
	{"id": "test1", "text": "Funktionstest: Kaltstart 1× kurz ohne Lüfterwarnung, leise, OS-Start i. O., ordnungsgemäß heruntergefahren, Gehäuse verschlossen"},
	{"id": "kunde", "text": "Kunde informiert: Lüfterlager verschleißen, bei neuen Geräuschen früh vorbeibringen"},
]

## Lüfterwarnung beim POST beobachtet
var warnung_gesehen := false
## Drehzahl am CPU_FAN im Hardware-Monitor abgelesen (vor dem Tausch)
var drehzahl_gesehen := false


func _init() -> void:
	last_line = "Guten Tag! Mein PC rattert und schleift, man hört ihn durchs ganze Zimmer. Ist der kaputt?"


func auftrag_id() -> String:
	return "1.6"


func titel() -> String:
	return "Auftrag 1.6: „Rattert und schleift“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_16


func ticket_zeilen() -> Array:
	return ZEILEN_16


func ticket_nr() -> String:
	return "#20261221-06"


func kunde() -> Dictionary:
	return {"name": "Herr Brandt", "kuerzel": "TB", "rolle": "Privatkunde · Gaming-PC",
		"info": "Herr Brandt, Privatkunde. Sein PC macht seit Wochen ein schleifendes Geräusch.", "farbe": Color(0.35, 0.3, 0.6)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "brandt"
	pc.luefter_fehler.connect(_on_luefter_fehler)
	return pc


## Lager des CPU-Lüfters defekt. Stecker, Kühlung, Netzkabel und Schalter in Ordnung.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	(pc as GamingPC).set_eps(true)
	(pc as GamingPC).cpu_luefter.set_zustand("defekt")


func _on_luefter_fehler() -> void:
	if not warnung_gesehen:
		warnung_gesehen = true
		log_event("POST: 1× lang, 4× kurz, „CPU Fan Error!“")


func _process(delta: float) -> void:
	super(delta)
	var pc = Game.pc
	if finished or drehzahl_gesehen or not pc is GamingPC:
		return
	if Game.hud and Game.hud.bildschirm.aktiv and pc.state == OfficePC.S.RUNNING and pc.cpu_luefter.zustand == "defekt":
		drehzahl_gesehen = true
		log_event("Hardware-Monitor: CPU_FAN %d U/min" % pc.cpu_luefter.drehzahl_cpu_fan(pc.cpu_temp))


func _behoben() -> bool:
	return (Game.pc as GamingPC).cpu_luefter.zustand in ["cpu_fan", "cha_fan"]


func on_post_start() -> void:
	super()
	cur["nach_reparatur"] = _behoben()
	cur["ohne_warnung"] = not (Game.pc as GamingPC).cpu_luefter.fan_error()


func _objective() -> String:
	var pc = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var z: String = pc.cpu_luefter.zustand
	if z == "defekt":
		if not warnung_gesehen and not pc.side_open:
			return "Prüfe das Fehlerbild: PC starten, auf Signalton und Meldung achten, am Bildschirm die Lüfterdrehzahl ablesen."
		if not pc.side_open:
			return "Herunterfahren, Netzstecker ziehen, ESD-Armband anlegen, Gehäuse öffnen. Welcher Lüfter schleift?"
		return "Den defekten Lüfter abnehmen und durch einen neuen 120-mm-PWM-Lüfter ersetzen."
	if z == "ab":
		return "Neuen 120-mm-PWM-Lüfter aufclipsen (Schublade „Lüfter & Kühlung“)."
	if z == "neu_lose":
		return "Lüfterkabel an den richtigen Header stecken."
	if pc.side_open:
		return "Lüfter getauscht. Gehäuse schließen, Kaltstart: 1× kurz, keine Warnung, leise."
	return "Teste das Gerät, dokumentiere im Ticket [N] und übergib es dem Kunden."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	var z: String = pc.cpu_luefter.zustand
	if z == "defekt":
		if not pc.side_open:
			if not warnung_gesehen:
				return "Netz und Monitor (an die Grafikkarte) anschließen und starten. Zähl die Signaltöne und lies die Meldung auf dem Bildschirm."
			if pc.state == OfficePC.S.RUNNING and not drehzahl_gesehen:
				return "Setz dich an den Monitor [E]: Der Hardware-Monitor zeigt die Drehzahl am CPU_FAN."
			if pc.state != OfficePC.S.OFF:
				return "Erst ordnungsgemäß herunterfahren, dann Netzstecker ziehen."
			if pc.has_power():
				return "Bevor du ins Gehäuse greifst: Netzstecker ziehen. Dann das ESD-Armband auf der Werkbank anlegen."
			if not EsdArmband.angelegt:
				return "Leg das ESD-Armband an [E], es liegt auf der Werkbank. Dann das Glas-Seitenteil abnehmen."
			return "Nimm das Glas-Seitenteil ab [E]. Mit [R] am Seitenteil drehst du den PC, damit du hineinsehen kannst."
		return "Sieh dir den Lüfter vorn am CPU-Kühler in der Nahansicht [F] an. Abnehmen mit [R]."
	if z == "ab":
		return "Hol einen 120-mm-Lüfter aus der Schublade „Lüfter & Kühlung“ und clips ihn am Kühler auf [E]."
	if z == "neu_lose":
		return "Der CPU-Lüfter gehört an CPU_FAN: Nur dort regelt das Board nach CPU-Temperatur und überwacht die Drehzahl."
	if z == "cha_fan":
		return "Am CHA_FAN1 sieht das UEFI am CPU_FAN keine Drehzahl. Kabel auf CPU_FAN umstecken [E]."
	if pc.side_open:
		return "Glas-Seitenteil anbringen, Netz und Monitor anschließen, Kaltstart."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Ein neuer Lüfter, und er ist wieder leise? Super. Und wenn wieder etwas schleift, komme ich gleich vorbei. Danke!"
	log_event("Kunde über Ursache informiert")
	talk_customer()


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	var pc: GamingPC = Game.pc
	match id:
		"fa":
			return true
		"mess1":
			return drehzahl_gesehen
		"esd":
			return case_opened and esd_ok and strom_ok
		"sicht":
			return case_opened
		"tausch":
			return pc.cpu_luefter.zustand == "cpu_fan"
		"test1":
			return good >= 1 and not pc.side_open
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var pc: GamingPC = Game.pc
	var good := 0
	var nach := false
	for c in cycles:
		if c.get("nach_reparatur", false):
			nach = true
			if c["with_image"] and c["clean"] and c.get("ohne_warnung", false):
				good += 1
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var zu: bool = not pc.side_open
	var header_ok: bool = pc.cpu_luefter.zustand == "cpu_fan"
	var doc_core: bool = doc.get("fa", false) and doc.get("sicht", false) and doc.get("tausch", false)
	var doc_ok: bool = false_claims.is_empty() and doc_core
	var in_time := game_time <= richtzeit()
	var sicher: bool = case_opened and esd_ok and strom_ok
	var bronze: bool = _behoben() and nach
	var silver: bool = bronze and header_ok and good >= 1 and zu and doc_ok and doc.get("test1", false)
	var gold: bool = silver and sicher and doc.get("esd", false) and drehzahl_gesehen and doc.get("mess1", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fehler behoben: neuer Lüfter am CPU-Kühler, Gerät gestartet"],
		[header_ok, "Lüfter am richtigen Header (CPU_FAN)"],
		[good >= 1, "Kaltstart ohne Lüfterwarnung, OS-Start mit Bild, ordnungsgemäß heruntergefahren"],
		[zu, "Gehäuse wieder verschlossen"],
		[doc_core, "Ticket: Fehleraufnahme, Befund und Tausch dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[drehzahl_gesehen and doc.get("mess1", false), "Sonderleistung: Drehzahl vorher im Hardware-Monitor abgelesen und dokumentiert"],
		[sicher and doc.get("esd", false), "Stromlos und mit ESD-Armband gearbeitet, im Ticket dokumentiert"],
		[informed, "Kunde über die Ursache informiert"],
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
	var s := "Fragen stellen: Rattern und Schleifen, beim Start 1× lang, 4× kurz und „CPU Fan Error“ – das UEFI misst am CPU_FAN zu wenig Drehzahl. "
	s += "An der Werkbank anschließen (Monitor an die Grafikkarte), starten, Meldung bestätigen und am Bildschirm im Hardware-Monitor die Drehzahl ablesen (ca. 150 U/min). "
	s += "Herunterfahren, Netzstecker ziehen, ESD-Armband anlegen, Glas-Seitenteil abnehmen. Nahansicht [F]: Der Lüfter am CPU-Kühler taumelt, das Lager ist ausgeschlagen. "
	s += "Kabel von CPU_FAN abziehen, Lüfter abclipsen, neuen 120-mm-PWM-Lüfter aufclipsen (Pfeil in die Lamellen) und an CPU_FAN anschließen – nicht an CHA_FAN. "
	s += "Gehäuse schließen, Kaltstart: 1× kurz, keine Warnung, leise. Kühler und Netzteil sind in Ordnung, die Warnung im BIOS bleibt an. Ticket wahrheitsgemäß, Kunden informieren."
	return s
