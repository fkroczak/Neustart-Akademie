class_name Fall614
extends FallAdmin
## Auftrag 6.14: „Ausdrucke landen als PDF-Datei“ – interner Auftrag: Am Werkstatt-PC auf Werkbank 2 fragt jeder
## Ausdruck nach einem Speicherort. Ursache: „Fenster verwaltet meinen Standarddrucker“ ist an, Azubi Jonas hat
## gestern Prüfprotokolle als PDF gespeichert – seitdem ist der PDF-Drucker Standard (zuletzt benutzt). Methode:
## Einstellungen > Drucker und Scanner (ms-settings:printers), Schalter aus, Werkstatt-Laser als Standard,
## Gegenprobe: einmal als PDF speichern, dann normal drucken – der Ausdruck kommt am Laser an.
## Fallen: PDF-Drucker entfernen (Jonas braucht ihn), Drucker neu installieren. Fehlerbild: per-standarddrucker.
## Koordinaten: Werkstatt-PC auf Werkbank 2.

const FRAGEN_614 := [
	{"id": "was", "frage": "Was passiert, wenn Sie drucken?",
		"antwort": "Statt zu drucken, will der PC, dass ich die Datei irgendwo speichere. Am Laser kommt nichts an.",
		"notiz": "Ausdruck geht an einen PDF-Drucker: Standarddrucker prüfen."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit heute früh. Gestern hat Jonas an dem PC die Prüfprotokolle als PDF gespeichert.",
		"notiz": "Seit Jonas als PDF gespeichert hat: „zuletzt verwendeter Drucker“ als Standard (Fenster verwaltet den Standarddrucker)."},
	{"id": "pdf", "frage": "Braucht jemand den PDF-Drucker?",
		"antwort": "Ja, Jonas macht damit jeden Freitag die Protokolle. Der muss bleiben.",
		"notiz": "PDF-Drucker bleibt installiert."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich installiere den Drucker einfach komplett neu.",
		"antwort": "Dauert das lange? Der Laser druckt doch von den anderen PCs ganz normal.",
		"notiz": "Falle: Der Drucker ist in Ordnung (andere PCs drucken). Neuinstallation ändert die Einstellung nicht."},
]

const ZEILEN_614 := [
	{"id": "fa", "text": "Meldung: Ausdrucke am Werkstatt-PC Werkbank 2 landen als PDF-Datei"},
	{"id": "befund", "text": "Befund: „Fenster verwaltet meinen Standarddrucker“ an, PDF-Drucker als zuletzt verwendeter Standard"},
	{"id": "neu", "text": "Druckertreiber neu installiert"},
	{"id": "inst", "text": "Automatische Verwaltung aus, Werkstatt-Laser als Standarddrucker festgelegt"},
	{"id": "test1", "text": "Gegenprobe: nach einem PDF-Export druckt Strg+P weiter am Werkstatt-Laser"},
	{"id": "kunde", "text": "Werkstattleitung informiert, Jonas: PDF über „Als PDF speichern“, Standard bleibt"},
]

var befund := false
var pdf_danach := false     ## nach der Korrektur einmal als PDF gespeichert
var gegenprobe := false
var pdf_weg := false


func _init() -> void:
	last_line = "Moin! Am PC auf Werkbank 2 will jeder Ausdruck als Datei gespeichert werden. Kriegst du das hin?"


func auftrag_id() -> String:
	return "6.14"


func titel() -> String:
	return "Auftrag 6.14: „Ausdrucke landen als PDF-Datei“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_614


func ticket_zeilen() -> Array:
	return ZEILEN_614


func ticket_nr() -> String:
	return "#20261223-614"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Am PC auf Werkbank 2 landen Ausdrucke als PDF.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	var d := PcDrucker.new()
	d.auto = true
	d.standard = PcDrucker.PDF
	pc.drucker_cfg = d
	return pc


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


func _d() -> PcDrucker:
	return PcDrucker.von(Game.pc)


func drucker_einst_gelesen(d: PcDrucker) -> void:
	if d.auto and d.standard == PcDrucker.PDF and not befund:
		befund = true
		log_event("Drucker und Scanner: PDF-Drucker ist Standard, „Fenster verwaltet meinen Standarddrucker“ an")


func drucker_einstellung(t: String) -> void:
	gegenprobe = false
	pdf_danach = false
	if t.ends_with(PcDrucker.PDF) and t.begins_with("Drucker entfernt") and not pdf_weg:
		pdf_weg = true
		malus.append([-10, "PDF-Drucker entfernt: Jonas braucht ihn jeden Freitag für die Protokolle."])


func pc_gedruckt(ziel: String, ok: bool) -> void:
	if not _sauber():
		return
	if ziel == PcDrucker.PDF:
		pdf_danach = true
	elif ziel == PcDrucker.LASER and ok and pdf_danach and not gegenprobe:
		gegenprobe = true
		log_event("Gegenprobe: nach dem PDF-Export druckt Strg+P am Werkstatt-Laser")


func _behoben() -> bool:
	return _d().standard == PcDrucker.LASER


func _sauber() -> bool:
	return _behoben() and not _d().auto


func _ursache_bekannt() -> bool:
	return befund


func informieren_text() -> String:
	return "Meister Schröder informieren (Standarddrucker, Hinweis für Jonas)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ah, der PC hat sich den PDF-Drucker gemerkt. Ich sag Jonas Bescheid. Danke!"
	log_event("Werkstattleitung informiert (Standarddrucker, automatische Verwaltung aus)")
	talk_customer()


func admin_ziel() -> String:
	if not befund:
		return "Am PC: Einstellungen > Drucker und Scanner (Win+R ms-settings:printers)."
	if not _sauber():
		return "„Fenster verwaltet meinen Standarddrucker“ aus, Werkstatt-Laser als Standard."
	if not gegenprobe:
		return "Gegenprobe: einmal „Als PDF speichern“, dann normal drucken (Strg+P)."
	return "Dokumentieren [N], Meister Schröder Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund:
		return "Druckt der Laser von anderen PCs, liegt es an diesem PC: Welcher Drucker ist hier Standard?"
	if not _sauber():
		return "Solange Fenster den Standarddrucker verwaltet, wird der zuletzt benutzte Drucker Standard – nach dem nächsten PDF wieder der PDF-Drucker. Schalter aus, dann Laser als Standard."
	return "Erst als PDF speichern, dann normal drucken: Kommt der Ausdruck am Laser an, ist es dauerhaft behoben."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"neu":
			return false
		"inst":
			return _sauber()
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
	var bronze: bool = _behoben()
	var silver: bool = bronze and _sauber() and not pdf_weg and gegenprobe and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and befund and doc.get("befund", false) and asked.has("seit") and asked.has("pdf") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Werkstatt-Laser ist Standarddrucker"],
		[_sauber(), "„Fenster verwaltet meinen Standarddrucker“ aus (bleibt dauerhaft)"],
		[not pdf_weg, "PDF-Drucker bleibt für Jonas installiert"],
		[gegenprobe, "Gegenprobe: nach PDF-Export druckt Strg+P am Laser"],
		[doc_core and false_claims.is_empty(), "Ticket: Meldung und Lösung dokumentiert, keine falschen Angaben"],
		[befund and doc.get("befund", false), "Sonderleistung: Ursache (zuletzt verwendeter Drucker) belegt"],
		[asked.has("seit") and asked.has("pdf"), "Vorgeschichte und PDF-Bedarf erfragt"],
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
	var s := "Fragen: was passiert (Speicherort statt Ausdruck), seit wann (Jonas hat als PDF gespeichert), wird der PDF-Drucker gebraucht (ja). Nicht neu installieren. "
	s += "Am PC: Win+R ms-settings:printers – PDF-Drucker ist Standard, „Fenster verwaltet meinen Standarddrucker“ ist an. Schalter aus, Werkstatt-Laser „Als Standard“. "
	s += "Gegenprobe: „Als PDF speichern“, danach Strg+P – der Ausdruck kommt am Laser an. Ticket, Rückmeldung, Hinweis an Jonas."
	return s
