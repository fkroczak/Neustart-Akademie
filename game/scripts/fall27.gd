class_name Fall27
extends Fall13
## Auftrag 2.7: „Bunte Streifen auf dem Bild“ – der Grafikspeicher (VRAM) der Karte ist defekt: bunte Streifen und
## Klötzchen, erst unter Last, inzwischen dauerhaft und schon im Startbildschirm (POST) – also vor jedem Treiber.
## Methode: Fehlerbild im POST ansehen, Gegenprobe ohne Karte über die Prozessorgrafik (Monitor an die I/O-Blende),
## Austauschkarte (Garantie, Vorabtausch) einsetzen, 12V-2x6 einrasten, Kaltstart und 10 min Belastungstest.
## Fallen: Grafiktreiber neu installieren, Monitor tauschen. Fehlerkatalog: hw-gpu-vram.
## Keine Koordinaten; das Gerät baut GamingPC, den Tausch GpuTausch.

const LASTTEST_DAUER := 600.0   ## s Spielzeit Belastungstest nach der Reparatur

const FRAGEN_27 := [
	{"id": "was", "frage": "Wie sehen die Bildfehler aus?",
		"antwort": "Bunte Streifen und kleine Klötzchen, mal grün, mal lila. Inzwischen sogar schon, bevor Fenster startet.",
		"notiz": "Bildfehler (Artefakte) schon beim Start vor dem Betriebssystem: Hardware, kein Treiberproblem."},
	{"id": "seit", "frage": "Seit wann, und wann besonders oft?",
		"antwort": "Seit zwei Wochen. Erst nur in Spielen, wenn die Karte warm war – jetzt dauernd.",
		"notiz": "Erst unter Last und Wärme, jetzt dauerhaft: typisch für defekten Grafikspeicher (VRAM)."},
	{"id": "probiert", "frage": "Was haben Sie schon ausprobiert?",
		"antwort": "Treiber neu installiert, zweimal. Beim Kumpel an einem anderen Monitor mit anderem Kabel: gleiche Streifen.",
		"notiz": "Treiber, Monitor und Kabel ausgeschlossen: Fehler wandert mit dem PC – Grafikkarte prüfen."},
	{"id": "garantie", "frage": "Wann und wo haben Sie den PC gekauft?",
		"antwort": "Bei Ihnen, vor 14 Monaten. Die Rechnung habe ich dabei.",
		"notiz": "Gekauft bei uns vor 14 Monaten: Garantie. Austauschkarte vom Hersteller (Vorabtausch) liegt bereit."},
	# Fangfrage
	{"id": "treiber", "falle": true, "frage": "Dann installiere ich erst mal den Grafiktreiber neu, okay?",
		"antwort": "Das hab ich doch schon zweimal gemacht …",
		"notiz": "Falle: Streifen schon im POST-Bild kommen nicht vom Treiber – der lädt erst mit Fenster OS."},
]

const ZEILEN_27 := [
	{"id": "fa", "text": "Fehleraufnahme: bunte Streifen und Klötzchen im Bild, schon im Startbildschirm (POST) vor dem OS"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "gegen", "text": "Gegenprobe: ohne Grafikkarte über die Mainboard-Grafik Bild ohne Streifen"},
	{"id": "treiber", "text": "Grafiktreiber neu installiert"},
	{"id": "monitor", "text": "Monitor defekt – Austausch empfohlen"},
	{"id": "inst", "text": "Grafikkarte getauscht (Austauschkarte Nordlicht GX 7700, Garantie), 12V-2x6 eingerastet"},
	{"id": "test1", "text": "Funktionstest: Kaltstart, Bild über Grafikkarte ohne Streifen, OS-Start i. O., heruntergefahren, Gehäuse verschlossen"},
	{"id": "last", "text": "Belastungstest: 10 min Volllast ohne Bildfehler"},
	{"id": "kunde", "text": "Kunde informiert: Grafikspeicher defekt, Tausch auf Garantie, alte Karte geht an den Hersteller"},
]

var tausch: GpuTausch
var streifen_gesehen := false   ## Artefakte im POST/UEFI selbst gesehen
var gegenprobe := false         ## ohne Karte über die Mainboard-Grafik Bild ohne Streifen
var last_ok := false


func _init() -> void:
	last_line = "Hallo! Mein PC zeigt bunte Streifen – inzwischen schon beim Einschalten."


func auftrag_id() -> String:
	return "2.7"


func titel() -> String:
	return "Auftrag 2.7: „Bunte Streifen auf dem Bild“"


func richtzeit() -> float:
	return 2700.0


func fragen() -> Array:
	return FRAGEN_27


func ticket_zeilen() -> Array:
	return ZEILEN_27


func ticket_nr() -> String:
	return "#20261222-07"


func kunde() -> Dictionary:
	return {"name": "Herr Petersen", "kuerzel": "JP", "rolle": "Privatkunde · Gaming-PC",
		"info": "Herr Petersen, Privatkunde. Sein Gaming-PC zeigt bunte Streifen, schon beim Start.", "farbe": Color(0.45, 0.35, 0.25)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "petersen"
	return pc


## Grafikspeicher defekt; Stromstecker, RAM, Netzkabel und Schalter in Ordnung.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	var g := pc as GamingPC
	g.set_eps(true)
	g.gpu_vram_defekt = true
	tausch = GpuTausch.new()
	g.interior.add_child(tausch)
	tausch.baue(g)


func place_pc(b) -> void:
	super(b)
	if tausch and tausch.karton == null:
		tausch.karton_aufstellen(b)


func _behoben() -> bool:
	var pc = Game.pc
	return tausch != null and tausch.neu and pc is GamingPC and pc.gpu_da and pc.gpu_strom.sitzt and not pc.gpu_vram_defekt


func on_post_start() -> void:
	super()
	cur["neue_karte"] = _behoben()


func _process(delta: float) -> void:
	super(delta)
	var pc = Game.pc
	if finished or not pc is GamingPC:
		return
	if not streifen_gesehen and pc.state != OfficePC.S.OFF:
		for m in Game.monitors:
			if m.artefakte:
				streifen_gesehen = true
				log_event("Fehlerbild bestätigt: bunte Streifen schon im %s" % ("Startbildschirm (POST)" if pc.state == OfficePC.S.POST else "Bild"))
				break
	if not gegenprobe and not pc.gpu_da and pc.state == OfficePC.S.RUNNING:
		for m in Game.monitors:
			if m.shows_desktop() and not m.artefakte:
				gegenprobe = true
				log_event("Gegenprobe: ohne Grafikkarte über die Mainboard-Grafik Bild ohne Streifen")
				Game.msg("Gegenprobe: Über die Prozessorgrafik ist das Bild sauber – die Grafikkarte ist defekt.")
				break
	if not last_ok and pc.last and _behoben() and pc.last_zeit >= LASTTEST_DAUER:
		last_ok = true
		log_event("Belastungstest bestanden: %s Volllast ohne Bildfehler" % mmss(pc.last_zeit))
		Game.msg("Belastungstest: 10 min Volllast ohne Bildfehler. Die Austauschkarte läuft.")


func gpu_ausgebaut() -> void:
	pass


func gpu_eingesetzt(_ersatz: bool) -> void:
	pass


func _ursache_bekannt() -> bool:
	return streifen_gesehen or gegenprobe or _behoben()


func _good() -> int:
	var good := 0
	for c in cycles:
		if c["with_image"] and c["clean"] and c.get("neue_karte", false):
			good += 1
	return good


func _objective() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not streifen_gesehen and not _behoben():
		return "Schließe den PC an (Monitor an die Grafikkarte) und sieh dir das Bild beim Start an."
	if not _behoben():
		if pc.state != OfficePC.S.OFF:
			return "Streifen schon im Startbildschirm: Hardware. Herunterfahren, Netzstecker ziehen."
		if not pc.side_open:
			return "ESD-Armband anlegen, Glas-Seitenteil abnehmen, Grafikkarte tauschen."
		if pc.gpu_da and not tausch.ausgebaut:
			return "Monitorkabel von der Karte abziehen, Grafikkarte ausbauen (Schraubendreher)."
		if not pc.gpu_da:
			return "Austauschkarte aus dem Ersatzteilkarton einsetzen – oder vorher die Gegenprobe über die Mainboard-Grafik."
		return "12V-2x6-Stecker der Austauschkarte bis zum Klick aufstecken."
	if pc.side_open:
		return "Gehäuse schließen, Monitor an die Grafikkarte, Kaltstart."
	if not last_ok:
		return "Belastungstest im Startmenü, 10 min ([Z] Zeitraffer). Dann dokumentieren [N] und übergeben."
	return "Ordnungsgemäß herunterfahren, dokumentieren [N], dem Kunden übergeben."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not streifen_gesehen and not _behoben():
		return "Kundenkabel in den Kabelkanal, Monitor an einen Ausgang der Grafikkarte (unten in den Slotblenden), einschalten. Achte schon auf den Startbildschirm."
	if not _behoben() and not gegenprobe and not pc.gpu_da:
		return "Gegenprobe: Monitor an HDMI der I/O-Blende (oben, Mainboard), Netz an, starten. Ohne Karte rechnet die Prozessorgrafik."
	if not _behoben():
		return "Streifen vor dem Treiber = Hardware. Stromlos, ESD-Armband, Seitenteil ab, Monitorkabel ab, Karte ausbauen [E], Austauschkarte aus dem Karton einsetzen, 12V-2x6 einrasten."
	if not last_ok:
		return "Defekter Grafikspeicher zeigt sich oft erst warm: Belastungstest im Startmenü, 10 min ([Z])."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Also wirklich die Karte, nicht der Treiber. Gut, dass das über die Garantie läuft. Danke!"
	log_event("Kunde informiert (Grafikspeicher defekt, Tausch auf Garantie)")
	talk_customer()


func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	match id:
		"fa":
			return streifen_gesehen
		"esd":
			return case_opened and esd_ok and strom_ok
		"gegen":
			return gegenprobe
		"treiber", "monitor":
			return false
		"inst":
			return _behoben()
		"test1":
			return good >= 1 and not Game.pc.side_open
		"last":
			return last_ok
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var good := _good()
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var zu: bool = not Game.pc.side_open
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var sicher: bool = case_opened and esd_ok and strom_ok
	var mit_bild := false
	for c in cycles:
		mit_bild = mit_bild or (c["with_image"] and c.get("neue_karte", false))
	var bronze: bool = _behoben() and mit_bild
	var silver: bool = bronze and good >= 1 and zu and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var extra: bool = streifen_gesehen and gegenprobe and doc.get("gegen", false) and last_ok and doc.get("last", false)
	var gold: bool = silver and sicher and doc.get("esd", false) and extra and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Grafikkarte getauscht, Bild ohne Streifen"],
		[good >= 1, "Kaltstart mit Bild, OS-Start beobachtet, ordnungsgemäß heruntergefahren"],
		[zu, "Gehäuse wieder verschlossen"],
		[doc_core, "Ticket: Fehleraufnahme und Instandsetzung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[sicher, "Stromlos und mit ESD-Armband im Gehäuse gearbeitet"],
		[gegenprobe and doc.get("gegen", false), "Sonderleistung: Gegenprobe über die Mainboard-Grafik"],
		[last_ok and doc.get("last", false), "Sonderleistung: 10 min Belastungstest nach dem Tausch"],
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
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": good, "time": game_time}


func _text_behoben() -> String:
	return "Grafikkarte getauscht, Bild ohne Streifen"


func _idealer_weg() -> String:
	var s := "Fragen: Wie sehen die Fehler aus, seit wann, was wurde probiert (Treiber, anderer Monitor), Garantie? Nicht den Treiber neu installieren. "
	s += "Anschließen, Monitor an die Grafikkarte: Streifen schon im Startbildschirm – vor jedem Treiber, also Hardware. "
	s += "Herunterfahren, Netzstecker ziehen, ESD-Armband, Seitenteil ab, Monitorkabel ab, Karte ausbauen. Gegenprobe: Monitor an HDMI der I/O-Blende, starten – über die Prozessorgrafik ist das Bild sauber. "
	s += "Austauschkarte aus dem Ersatzteilkarton einsetzen, 12V-2x6 bis zum Klick, Gehäuse zu, Monitor an die Karte, Kaltstart ohne Streifen, 10 min Belastungstest. "
	s += "Ticket, Kunde: Grafikspeicher defekt, Tausch auf Garantie, alte Karte geht an den Hersteller."
	return s
