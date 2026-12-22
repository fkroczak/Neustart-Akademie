class_name Fall212
extends Fall13
## Auftrag 2.12: „PC geht nicht mehr an“ – Mainboard tauschen. Der Kunde hat seinen PC in ein neues Gehäuse
## (für ATX und mATX) umgebaut; ein Abstandshalter saß an einer Stelle ohne Bohrung im Board und hat die Lötseite
## kurzgeschlossen. Jetzt zucken beim Einschalten nur die Lüfter, das Netzteil schaltet sofort ab.
## Methode: Fehlerbild ansehen, Netzteil am Netzteiltester gegenprüfen, Board komplett freilegen (Grafikkarte,
## Kühler, CPU, RAM, M.2, alle Kabel, neun Boardschrauben), herausheben, Brandfleck und falschen Abstandshalter
## finden und entfernen, I/O-Blende tauschen (Nachfolgemodell), Board einbauen, alles umsetzen, Speicherprofil
## im UEFI wieder einschalten, Funktionstest. Falle: neues Board auf den falschen Abstandshalter = zweites totes Board.
## Fehlerkatalog: hw-mainboard-kurzschluss. Keine Koordinaten; Gerät GamingPC, Tausch MainboardTausch.

const FRAGEN_212 := [
	{"id": "was", "frage": "Was passiert, wenn Sie den PC einschalten?",
		"antwort": "Die Lüfter zucken ganz kurz, dann ist sofort Ruhe. Manchmal klackt es dabei im Netzteil.",
		"notiz": "Lüfter zucken, Netzteil schaltet sofort ab: Kurzschlussschutz des Netzteils hat ausgelöst."},
	{"id": "seit", "frage": "Seit wann, und hat sich vorher etwas geändert?",
		"antwort": "Seit Samstag. Ich hab ihn vor drei Wochen in ein neues Gehäuse umgebaut. Lief erst, dann roch es kurz verbrannt.",
		"notiz": "Eigener Gehäusewechsel vor dem Ausfall, kurz Brandgeruch: Kurzschluss im Gehäuse möglich."},
	{"id": "umbau", "frage": "Wie haben Sie das Board ins neue Gehäuse gesetzt?",
		"antwort": "Die Abstandshalter waren schon drin, ich hab das Board einfach draufgeschraubt. Passt ja für ATX und mATX.",
		"notiz": "Abstandshalter nicht geprüft: In Gehäusen für mehrere Formate sitzen Bolzen, unter denen ein ATX-Board keine Bohrung hat."},
	{"id": "freigabe", "frage": "Darf ich das Mainboard tauschen, wenn es defekt ist?",
		"antwort": "Ja, bis 200 € ist okay. Der Händler sagt, mein altes Board gibt es nicht mehr.",
		"notiz": "Freigabe Boardtausch bis 200 €. Altes Modell nicht lieferbar: Nachfolger Valtor B650 Pro II liegt bereit."},
	{"id": "ram", "frage": "Hatten Sie im UEFI etwas eingestellt?",
		"antwort": "Nur das Speicherprofil, damit der RAM mit 6000 läuft.",
		"notiz": "Speicherprofil (DDR5-6000) war aktiv: Ein neues Board startet mit Werkseinstellungen – Profil wieder einschalten."},
	# Fangfrage
	{"id": "alles", "falle": true, "frage": "Dann tausche ich am besten gleich Netzteil, CPU und RAM mit, oder?",
		"antwort": "Muss das sein? Das wird doch richtig teuer …",
		"notiz": "Falle: Nicht auf Verdacht tauschen. Das Netzteil lässt sich am Netzteiltester prüfen."},
]

const ZEILEN_212 := [
	{"id": "fa", "text": "Fehleraufnahme: Lüfter zucken beim Einschalten, Netzteil schaltet sofort ab (Kurzschlussschutz)"},
	{"id": "esd", "text": "Arbeitsschutz: Gerät vom Netz getrennt, mit ESD-Armband gearbeitet"},
	{"id": "nt", "text": "Gegenprobe: Netzteil am Netzteiltester in Ordnung"},
	{"id": "ntneu", "text": "Netzteil getauscht"},
	{"id": "ursache", "text": "Ursache: Abstandshalter ohne Bohrung unter dem Board (Brandfleck Lötseite), Abstandshalter entfernt"},
	{"id": "inst", "text": "Mainboard getauscht (Valtor B650 Pro II), neue I/O-Blende, CPU, RAM, M.2-SSD umgesetzt, verschraubt"},
	{"id": "uefi", "text": "UEFI: Speicherprofil (DDR5-6000) wieder aktiviert"},
	{"id": "cmos", "text": "CMOS-Batterie getauscht"},
	{"id": "test1", "text": "Funktionstest: Kaltstart, POST, OS-Start i. O., heruntergefahren, Gehäuse verschlossen"},
	{"id": "kunde", "text": "Kunde informiert: Kurzschluss durch falschen Abstandshalter, Board getauscht, beim Umbau Lochbild prüfen"},
]

var tausch: MainboardTausch
var gpu: GpuTausch
var kurzschluss := false   ## Startversuch mit Kurzschlussabschaltung selbst gesehen


func _init() -> void:
	last_line = "Hallo! Mein PC geht nicht mehr an. Die Lüfter zucken nur ganz kurz, dann ist Schluss."


func auftrag_id() -> String:
	return "2.12"


func titel() -> String:
	return "Auftrag 2.12: „PC geht nicht mehr an“ – Mainboard tauschen"


func richtzeit() -> float:
	return 5400.0


func fragen() -> Array:
	return FRAGEN_212


func ticket_zeilen() -> Array:
	return ZEILEN_212


func ticket_nr() -> String:
	return "#20261223-12"


func kunde() -> Dictionary:
	return {"name": "Herr Brandt", "kuerzel": "MB", "rolle": "Privatkunde · Gaming-PC",
		"info": "Herr Brandt, Privatkunde. Hat seinen Gaming-PC selbst in ein neues Gehäuse umgebaut, jetzt startet er nicht mehr.", "farbe": Color(0.3, 0.4, 0.5)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "brandt"
	return pc


## Board durch Kurzschluss defekt; Netzteil, CPU, RAM und Kabel in Ordnung.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	var g := pc as GamingPC
	g.set_eps(true)
	tausch = MainboardTausch.new()
	g.interior.add_child(tausch)
	tausch.baue(g)
	# Grafikkarte: Ausbau und Wiedereinbau über GpuTausch (ohne eigenen Karton)
	gpu = GpuTausch.new()
	g.interior.add_child(gpu)
	gpu.baue(g)


func place_pc(b) -> void:
	super(b)
	if tausch and tausch.karton == null:
		tausch.karton_aufstellen(b)


func kurzschluss_gesehen() -> void:
	kurzschluss = true


func brandfleck_gesehen() -> void:
	pass


func _ursache_gefunden() -> bool:
	return not tausch.extra and (tausch.extra_gesehen or tausch.brandfleck)


func _behoben() -> bool:
	var pc = Game.pc
	if tausch == null or not pc is GamingPC or tausch.board != "neu":
		return false
	return pc.cpu_da and not pc.sockel.pins_verbogen and pc.kuehler_montiert and pc.wlp == "neu" and pc.ram_slots_belegt().size() == 2 \
		and pc.speicher.nvme_da and pc.gpu_da and pc.gpu_strom.sitzt and pc.eps_sitzt and pc.netzteil.atx_am_board \
		and tausch.gehaeusekabel and pc.speicher.kabel != "ab"


func on_post_start() -> void:
	super()
	cur["neues_board"] = _behoben()


func _good() -> int:
	var good := 0
	for c in cycles:
		if c["with_image"] and c["clean"] and c.get("neues_board", false):
			good += 1
	return good


func _nt_geprueft() -> bool:
	return Game.pc is GamingPC and Game.pc.netzteil.tester_gelesen and not Game.pc.netzteil.defekt


func _objective() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if not kurzschluss and tausch.board == "alt":
		return "Schließe den PC an und sieh dir an, was beim Einschalten passiert."
	if tausch.board in ["alt", "neu_defekt"]:
		if pc.has_power():
			return "Kurzschlussabschaltung: Netzstecker ziehen, ESD-Armband, Seitenteil ab. Netzteil am Tester prüfen, dann das Board freilegen."
		var h := tausch.hindernisse()
		if not h.is_empty():
			return "Board freilegen – noch dran: %s." % ", ".join(h)
		return "Board herausheben [E] am Mainboard-Tray bzw. an einer Boardkante."
	if tausch.board == "draussen":
		if tausch.extra:
			return "Tray und altes Board genau ansehen [F]: Woher kommt der Kurzschluss?"
		if tausch.blende != "neu":
			return "I/O-Blende des neuen Boards einsetzen (alte vorher heraus)."
		return "Austauschboard aus dem Karton einsetzen."
	if not _behoben():
		if not pc.schrauben.alle_fest("mainboard"):
			return "Neun Boardschrauben festziehen (grüner Bereich), dann alles wieder einbauen."
		if pc.cpu_da and not pc.kuehler_montiert and pc.wlp != "neu":
			return "Die alte Paste ist beim Trennen aufgerissen: mit Isopropanol reinigen, frisch auftragen, dann den Kühler."
		return "CPU, Kühler mit frischer Paste, RAM, M.2-SSD, Grafikkarte und alle Kabel wieder anschließen."
	if pc.side_open:
		return "Gehäuse schließen, Kaltstart, im UEFI [F2] das Speicherprofil wieder einschalten."
	return "Speicherprofil prüfen, Funktionstest, dokumentieren [N], dem Kunden übergeben."


func _tipp_text() -> String:
	var pc: GamingPC = Game.pc
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if tausch.board == "alt" and not _nt_geprueft():
		return "Lüfter zucken und sofort aus = Kurzschlussschutz. Erst das Netzteil ausschließen: ATX-24-Pin ab, an den Netzteiltester (Schublade „Netzteil“), Netzteilschalter auf I."
	if tausch.board in ["alt", "neu_defekt"]:
		return "Board freilegen: Monitorkabel ab, Grafikkarte, Kühler, CPU, RAM, M.2-SSD, ATX, EPS, SATA, Gehäusekabel ab, dann die neun Boardschrauben lösen."
	if tausch.board == "draussen" and tausch.extra:
		return "Zähle die Abstandshalter im Tray: Ein ATX-Board hat neun Bohrungen. Und sieh dir die Lötseite des alten Boards an."
	if tausch.board == "draussen":
		return "Das Nachfolgemodell hat eine andere Anschlussleiste: alte I/O-Blende [R] heraus, neue [E] hinein, dann das Board."
	if not _behoben():
		return "Boardschrauben über Kreuz, im grünen Bereich loslassen. Kühler nur mit frischer Wärmeleitpaste. M2-Schraube nur handfest."
	if not pc.cmos.xmp:
		return "Neues Board = Werkseinstellungen. Im POST [F2], Speicherprofil wieder einschalten, [F10] speichern."
	return super()


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Ein einzelner Abstandshalter? Wahnsinn. Beim nächsten Umbau zähle ich die Bohrungen. Danke!"
	log_event("Kunde informiert (falscher Abstandshalter, Board getauscht)")
	talk_customer()


func _doc_truth(id: String, good: int, _recabled_good: bool) -> bool:
	match id:
		"fa":
			return kurzschluss
		"esd":
			return case_opened and esd_ok and strom_ok
		"nt":
			return _nt_geprueft()
		"ntneu", "cmos":
			return false
		"ursache":
			return _ursache_gefunden()
		"inst":
			return _behoben() and tausch.blende == "neu" and Game.pc.schrauben.alle_fest("mainboard")
		"uefi":
			return Game.pc.cmos.xmp
		"test1":
			return good >= 1 and not Game.pc.side_open
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var pc: GamingPC = Game.pc
	var good := _good()
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, false):
			false_claims.append(l["text"])
	var zu: bool = not pc.side_open
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var sicher: bool = case_opened and esd_ok and strom_ok
	var mit_bild := false
	for c in cycles:
		mit_bild = mit_bild or (c["with_image"] and c.get("neues_board", false))
	var fest: bool = pc.schrauben.alle_fest("mainboard") and pc.schrauben.alle_fest("m2")
	var bronze: bool = _behoben() and mit_bild
	var silver: bool = bronze and good >= 1 and zu and doc_core and false_claims.is_empty() and doc.get("test1", false) \
		and tausch.blende == "neu" and fest
	var extra: bool = _ursache_gefunden() and doc.get("ursache", false) and _nt_geprueft() and doc.get("nt", false) \
		and pc.cmos.xmp and doc.get("uefi", false)
	var gold: bool = silver and sicher and doc.get("esd", false) and extra and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Mainboard getauscht, PC startet mit Bild"],
		[good >= 1, "Kaltstart mit Bild, OS-Start beobachtet, ordnungsgemäß heruntergefahren"],
		[tausch.blende == "neu", "I/O-Blende des neuen Boards eingesetzt"],
		[fest, "Board- und M.2-Schraube fest (Drehmoment im grünen Bereich)"],
		[zu, "Gehäuse wieder verschlossen"],
		[doc_core, "Ticket: Fehleraufnahme und Instandsetzung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[sicher, "Stromlos und mit ESD-Armband im Gehäuse gearbeitet"],
		[_nt_geprueft() and doc.get("nt", false), "Sonderleistung: Netzteil am Tester ausgeschlossen"],
		[_ursache_gefunden() and doc.get("ursache", false), "Sonderleistung: Ursache gefunden (Abstandshalter ohne Bohrung) und beseitigt"],
		[pc.cmos.xmp and doc.get("uefi", false), "Sonderleistung: Speicherprofil im UEFI wieder aktiviert"],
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
	return "Mainboard getauscht, PC startet"


func _idealer_weg() -> String:
	var s := "Fragen: Was passiert beim Einschalten, was wurde vorher geändert (eigener Gehäusewechsel), Freigabe für den Boardtausch, UEFI-Einstellungen. "
	s += "Anschließen, einschalten: Lüfter zucken, Netzteil schaltet ab – Kurzschlussschutz. Stromlos, ESD-Armband, ATX-24-Pin an den Netzteiltester: Netzteil in Ordnung. "
	s += "Board freilegen: Monitorkabel, Grafikkarte, Kühler, CPU, RAM, M.2-SSD, ATX, EPS, SATA und Gehäusekabel ab, neun Boardschrauben lösen, Board herausheben. "
	s += "Lötseite ansehen: Brandfleck. Im Tray zehn statt neun Abstandshalter – den ohne Bohrung herausdrehen. Alte I/O-Blende heraus, neue hinein. "
	s += "Austauschboard einsetzen, über Kreuz im grünen Bereich verschrauben, CPU (Dreieck an Dreieck), frische Paste, Kühler, RAM, M.2 (Schraube handfest), Grafikkarte, alle Kabel bis zum Klick. "
	s += "Gehäuse zu, Kaltstart, im UEFI das Speicherprofil wieder einschalten, OS-Start, Ticket, Kunde: beim Umbau Lochbild und Abstandshalter prüfen."
	return s
