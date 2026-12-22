class_name Fall210
extends Fall13
## Auftrag 2.10: „Nach dem Umzug kein Bild“ – Herr Yilmaz hat seinen Gaming-PC liegend im Auto transportiert. Die
## schwere Grafikkarte ist vorne ein Stück aus dem PCIe-Slot gerutscht (Halteklammer offen). Das Board erkennt die Karte
## nicht und schaltet auf die Prozessorgrafik: Der PC startet normal (1× kurz), der Monitor an der Karte zeigt
## „Kein Signal“. Methode: Gegenprobe am Mainboard-Ausgang (Bild), Geräte-Manager zeigt nur „Arkon Grafik (integriert)“,
## stromlos und mit ESD-Armband öffnen, Sichtprüfung, Karte gerade eindrücken, Klammer einrasten, Monitor zurück an
## die Karte, Kaltstart, Belastungstest. Fallen: neue Grafikkarte bestellen, Monitor am Mainboard lassen (keine
## Spieleleistung). Fehlerkatalog: hw-gpu-slot. Keine Koordinaten; das Bauteil baut GpuSitz.

const LASTTEST_DAUER := 600.0

const FRAGEN_210 := [
	{"id": "was", "frage": "Was genau passiert beim Einschalten?",
		"antwort": "Lüfter und Beleuchtung gehen an, er piept einmal kurz wie immer. Aber der Monitor sagt „Kein Signal“.",
		"notiz": "1× kurz = POST in Ordnung. Kein Bild am Monitor: Ausgang, Kabel oder Grafikkarte."},
	{"id": "seit", "frage": "Seit wann, und ist vorher etwas passiert?",
		"antwort": "Seit dem Umzug am Samstag. Der PC lag hinten im Auto, gut gepolstert.",
		"notiz": "Transport liegend: schwere Grafikkarte kann aus dem Slot rutschen."},
	{"id": "monitor", "frage": "Wo steckt das Monitorkabel am PC?",
		"antwort": "Unten an der Grafikkarte, wie immer. Kabel und Monitor gehen am Notebook meiner Freundin.",
		"notiz": "Monitor und Kabel in Ordnung (Gegenprobe am Notebook). Ausgang der Karte liefert kein Bild."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Dann ist die Grafikkarte wohl beim Transport kaputtgegangen – ich bestelle eine neue, okay?",
		"antwort": "Puh, die hat 600 Euro gekostet. Kann man das nicht erst prüfen?",
		"notiz": "Falle: Erst prüfen. Nach einem Transport ist ein gelöster Sitz viel häufiger als ein Defekt."},
]

const ZEILEN_210 := [
	{"id": "fa", "text": "Fehleraufnahme: POST 1× kurz, Monitor an der Grafikkarte ohne Signal (nach Transport)"},
	{"id": "gegen", "text": "Gegenprobe: am Mainboard-Ausgang Bild, Geräte-Manager zeigt nur „Arkon Grafik (integriert)“"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "sicht", "text": "Sichtprüfung: Grafikkarte vorne aus dem PCIe-Slot gerutscht, Halteklammer offen"},
	{"id": "karte", "text": "Grafikkarte defekt – neue Karte bestellt"},
	{"id": "inst", "text": "Grafikkarte gerade in den Slot gedrückt, Halteklammer eingerastet, Slotblende verschraubt"},
	{"id": "test1", "text": "Funktionstest: Kaltstart, Bild über die Grafikkarte, OS-Start i. O., heruntergefahren, Gehäuse verschlossen"},
	{"id": "last", "text": "Belastungstest: 10 min Volllast ohne Absturz"},
	{"id": "kunde", "text": "Kunde informiert: PC stehend transportieren, schwere Karten mit Stütze sichern"},
]

var gegenprobe := false   ## Bild am Mainboard-Ausgang gesehen, solange die Karte nicht sitzt
var gm_gelesen := false   ## Geräte-Manager mit integrierter Grafik gesehen
var last_ok := false


func _init() -> void:
	last_line = "Hallo! Seit dem Umzug zeigt mein PC kein Bild mehr. Er läuft aber, glaube ich."


func auftrag_id() -> String:
	return "2.10"


func titel() -> String:
	return "Auftrag 2.10: „Nach dem Umzug kein Bild“"


func richtzeit() -> float:
	return 2400.0


func fragen() -> Array:
	return FRAGEN_210


func ticket_zeilen() -> Array:
	return ZEILEN_210


func ticket_nr() -> String:
	return "#20261222-210"


func kunde() -> Dictionary:
	return {"name": "Herr Yilmaz", "kuerzel": "EY", "rolle": "Privatkunde · Gaming-PC",
		"info": "Herr Yilmaz, Privatkunde. Nach dem Umzug zeigt sein Gaming-PC kein Bild mehr.", "farbe": Color(0.35, 0.45, 0.55)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "yilmaz"
	return pc


## Grafikkarte aus dem Slot gerutscht; Strom, RAM, Netzkabel und Schalter in Ordnung.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	var g := pc as GamingPC
	g.set_eps(true)
	g.gpu_sitz.set_sitzt(false)


func _behoben() -> bool:
	var pc = Game.pc
	return pc is GamingPC and pc.gpu_slot_ok


func on_post_start() -> void:
	super()
	cur["karte"] = _behoben()


func _process(delta: float) -> void:
	super(delta)
	var pc = Game.pc
	if finished or not pc is GamingPC:
		return
	if not gegenprobe and not pc.gpu_slot_ok and pc.state == OfficePC.S.RUNNING:
		for m in Game.monitors:
			if m.shows_desktop():
				gegenprobe = true
				log_event("Gegenprobe: Bild am Mainboard-Ausgang (Prozessorgrafik)")
	if not last_ok and pc.last and pc.gpu_slot_ok and pc.last_zeit >= LASTTEST_DAUER:
		last_ok = true
		log_event("Belastungstest bestanden: %s unter Volllast ohne Absturz" % mmss(pc.last_zeit))
		Game.msg("Belastungstest: 10 min Volllast ohne Absturz.")


## Geräte-Manager geöffnet (Hook aus FensterKonsolen._geraete_baum).
func geraete_manager_gelesen() -> void:
	if not Game.pc.gpu_slot_ok and not gm_gelesen:
		gm_gelesen = true
		log_event("Geräte-Manager: Bildschirmadapter nur „Arkon Grafik (integriert)“, keine Nordlicht-Karte")


func _good() -> int:
	var good := 0
	for c in cycles:
		if c["with_image"] and c["clean"] and c.get("karte", false):
			good += 1
	return good


func _objective() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not _behoben():
		if pc.state != OfficePC.S.OFF and not gegenprobe:
			return "Kein Signal an der Karte, aber 1× kurz: Gegenprobe am Mainboard-Ausgang (HDMI oben an der I/O-Blende)."
		if pc.state != OfficePC.S.OFF:
			return "Bild über die Prozessorgrafik: Wird die Karte erkannt? Geräte-Manager, dann herunterfahren."
		if not pc.side_open:
			return "Netzstecker ziehen, ESD-Armband anlegen, Glas-Seitenteil abnehmen, Sitz der Karte prüfen."
		return "Grafikkarte im PCIe-Slot ansehen [F] und gerade eindrücken [E]."
	if pc.side_open:
		return "Gehäuse schließen, Monitor an die Grafikkarte, Kaltstart."
	if not last_ok:
		return "Belastungstest im Startmenü, 10 min ([Z] Zeitraffer). Dann dokumentieren [N] und übergeben."
	return "Ordnungsgemäß herunterfahren, dokumentieren [N], dem Kunden übergeben."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not _behoben() and not gegenprobe:
		return "1× kurz heißt: POST in Ordnung. Steck den Monitor testweise an HDMI der I/O-Blende (Mainboard). Ohne erkannte Karte rechnet die Prozessorgrafik."
	if not _behoben():
		return "Das Board erkennt die Karte nicht. Nach einem Transport rutscht eine schwere Karte gern aus dem Slot: stromlos, ESD-Armband, Seitenteil ab, Nahansicht [F] auf den Slot."
	if pc.side_open:
		return "Gehäuse schließen, Monitorkabel zurück an die Grafikkarte – sonst bleibt die Spieleleistung aus."
	if not last_ok:
		return "Unter Last prüfen, ob die Karte jetzt stabil sitzt: Belastungstest im Startmenü, 10 min ([Z])."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Einfach rausgerutscht? Und ich dachte schon … Nächstes Mal transportiere ich ihn stehend. Danke!"
	log_event("Kunde informiert (Karte aus dem Slot gerutscht, Transporttipps)")
	talk_customer()


func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	match id:
		"fa":
			return true
		"gegen":
			return gegenprobe and gm_gelesen
		"esd":
			return case_opened and esd_ok and strom_ok
		"sicht":
			return Game.pc.gpu_sitz.befund
		"karte":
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
		mit_bild = mit_bild or (c["with_image"] and c.get("karte", false))
	var bronze: bool = _behoben() and mit_bild
	var silver: bool = bronze and good >= 1 and zu and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var extra: bool = gegenprobe and gm_gelesen and doc.get("gegen", false) and Game.pc.gpu_sitz.befund and last_ok and doc.get("last", false)
	var gold: bool = silver and sicher and doc.get("esd", false) and extra and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Grafikkarte sitzt, Bild über die Karte"],
		[good >= 1, "Kaltstart mit Bild über die Karte, OS-Start, ordnungsgemäß heruntergefahren"],
		[zu, "Gehäuse wieder verschlossen"],
		[doc_core, "Ticket: Fehleraufnahme und Instandsetzung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[sicher, "Stromlos und mit ESD-Armband im Gehäuse gearbeitet"],
		[gegenprobe and gm_gelesen and doc.get("gegen", false), "Sonderleistung: Gegenprobe am Mainboard-Ausgang und Geräte-Manager"],
		[last_ok and doc.get("last", false), "Sonderleistung: 10 min Belastungstest"],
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
	return "Grafikkarte sitzt, Bild über die Karte"


func _idealer_weg() -> String:
	var s := "Fragen: was passiert (1× kurz, kein Signal), seit wann (Umzug, liegend transportiert), wo steckt der Monitor (an der Karte, Kabel und Monitor gehen). Keine neue Karte bestellen. "
	s += "Anschließen: POST normal, an der Karte kein Signal. Gegenprobe: Monitor an HDMI der I/O-Blende – Bild über die Prozessorgrafik, Geräte-Manager zeigt nur „Arkon Grafik (integriert)“: Die Karte wird nicht erkannt. "
	s += "Herunterfahren, Netzstecker ziehen, ESD-Armband, Seitenteil ab. Nahansicht auf den Slot: Karte vorne angehoben, Klammer offen. Gerade eindrücken, bis die Klammer einrastet, Slotblende verschrauben. "
	s += "Gehäuse zu, Monitor zurück an die Karte, Kaltstart, 10 min Belastungstest. Ticket, Kunde: PC stehend transportieren."
	return s
