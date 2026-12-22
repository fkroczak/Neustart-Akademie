class_name Fall420
extends FallAdmin
## Auftrag 4.20: „Bildschirme sollen sich automatisch sperren“ – Routineauftrag der Kanzlei Berg nach dem Besuch des
## Datenschutzbeauftragten: Alle Arbeitsplätze sperren nach spätestens 10 Minuten mit Kennwort. Lösung über eine eigene
## Gruppenrichtlinie (gpmc.msc: „GPO hier erstellen und verknüpfen“ an der OU Mitarbeiter, Editor: Bildschirmschoner
## aktivieren, Kennwortschutz, Zeitlimit 600 Sekunden), danach Gruppenrichtlinienupdate auf die OU und Kontrolle mit
## gpresult /s KB-PC03 /user s.lorenz /r. Fallen: Default Domain Policy bearbeiten, Verknüpfung an der ganzen Domäne.
## Fehlerkatalog: adm-gpo-bildschirmsperre. Keine Koordinaten.

const PCS := {"k.berg": "KB-PC01", "t.kaiser": "KB-PC02", "s.lorenz": "KB-PC03", "o.aydin": "KB-PC04"}
const DDP := "Default Domain Policy"

const FRAGEN_420 := [
	{"id": "was", "frage": "Was genau verlangt der Datenschutzbeauftragte?",
		"antwort": "Unbeaufsichtigte Bildschirme müssen sich von selbst sperren, mit Kennwort. Mandantendaten dürfen nicht offen herumstehen.",
		"notiz": "Automatische Sperre mit Kennwort auf allen Arbeitsplätzen (Datenschutz)."},
	{"id": "zeit", "frage": "Nach wie vielen Minuten soll gesperrt werden?",
		"antwort": "Spätestens nach 10 Minuten. Kürzer nervt die Anwälte bei langen Telefonaten – also genau 10.",
		"notiz": "Zeitlimit 10 Minuten = 600 Sekunden."},
	{"id": "wer", "frage": "Für wen soll das gelten?",
		"antwort": "Für alle Mitarbeiter. Ihre Admin-Konten und die Server lassen Sie bitte so, wie sie sind.",
		"notiz": "Nur OU Mitarbeiter, nicht die ganze Domäne. PC-Namen: KB-PC01 bis KB-PC04 (Frau Lorenz: KB-PC03)."},
	# Fangfrage
	{"id": "ddp", "falle": true, "frage": "Ich trage das einfach in die Default Domain Policy ein, die gilt ja überall – okay?",
		"antwort": "Das klingt praktisch … aber sagten Sie nicht neulich, da gehören nur die Kennwortregeln rein?",
		"notiz": "Falle: Die Default Domain Policy ist für Konto- und Kennwortrichtlinien. Eigene GPO je Zweck, an der passenden OU."},
]

const ZEILEN_420 := [
	{"id": "fa", "text": "Anfrage: automatische Bildschirmsperre nach Vorgabe des Datenschutzbeauftragten"},
	{"id": "gpo", "text": "Neue Gruppenrichtlinie mit der OU Mitarbeiter verknüpft: Bildschirmschoner an, Kennwortschutz, Zeitlimit"},
	{"id": "ddp", "text": "Bildschirmsperre in der Default Domain Policy eingetragen"},
	{"id": "upd", "text": "Gruppenrichtlinienupdate für die OU Mitarbeiter ausgeführt"},
	{"id": "test1", "text": "Test: gpresult /s KB-PC03 /user s.lorenz /r zeigt die neue Richtlinie"},
	{"id": "kunde", "text": "Frau Berg informiert: Sperre nach 10 Minuten, entsperren mit dem eigenen Kennwort"},
]

var gpresult_ok := false
var ddp_bearbeitet := false
var an_domaene := false


func _init() -> void:
	last_line = "Hallo! Unser Datenschutzbeauftragter war da. Die Bildschirme müssen sich automatisch sperren."


func auftrag_id() -> String:
	return "4.20"


func titel() -> String:
	return "Auftrag 4.20: „Bildschirme sollen sich automatisch sperren“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_420


func ticket_zeilen() -> Array:
	return ZEILEN_420


func ticket_nr() -> String:
	return "#20261222-420"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei Berg und setzt die Vorgaben des Datenschutzbeauftragten um.", "farbe": Color(0.3, 0.4, 0.55)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	for sam in PCS:
		var b = d.finde(sam)
		b["pc"] = PCS[sam]
		b["gp_ou"] = b["ou"]
		b["gp_gpos"] = d.gpos_fuer(b["ou"])
	return d


func ad_geaendert(art: String, name: String, detail: String) -> void:
	if art == "GPO erstellt" and detail.ends_with(Kundendomaene.DOMAENE) and not an_domaene:
		an_domaene = true
		malus.append([-5, "Richtlinie mit der ganzen Domäne verknüpft: trifft auch Admin- und Dienstkonten."])
	elif art == "GPO bearbeitet" and name == DDP and not ddp_bearbeitet:
		ddp_bearbeitet = true
		malus.append([-10, "Default Domain Policy verändert: dort gehören nur Konto- und Kennwortrichtlinien hin."])
	if art in ["GPO bearbeitet", "GPO erstellt"]:
		gpresult_ok = false


func gpresult(sam: String, mit_daten: bool) -> void:
	var g := _gpo()
	if mit_daten and g != "" and g in domaene.finde(sam).get("gp_gpos", []) and PCS.has(sam):
		gpresult_ok = true
		log_event("gpresult %s: Richtlinie „%s“ angewendet" % [sam, g])


## Name der Richtlinie mit wirksamer Bildschirmsperre (an, Kennwort, 1–600 s), "" = keine.
func _gpo() -> String:
	for n in domaene.gpos:
		var sp: Dictionary = domaene.gpos[n]["sperre"]
		if sp.get("aktiv", false) and sp.get("kennwort", false) and sp.get("sekunden", 0) > 0 and sp.get("sekunden", 0) <= 600:
			return n
	return ""


func _ou_ok() -> bool:
	var g := _gpo()
	return g != "" and g != DDP and domaene.gpos[g]["ou"] == Kundendomaene.OU_MA


func _aktualisiert() -> bool:
	var g := _gpo()
	if g == "":
		return false
	for sam in PCS:
		if not g in domaene.finde(sam).get("gp_gpos", []):
			return false
	return true


func _behoben() -> bool:
	var g := _gpo()
	return g != "" and domaene.gpos[g]["ou"] in ["", Kundendomaene.OU_MA]


func _ursache_bekannt() -> bool:
	return _behoben()


func informieren_text() -> String:
	return "Hinweis: Sperre nach 10 Minuten, Kennwort"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Nach 10 Minuten gesperrt, entsperren mit dem eigenen Kennwort – und mit Win+L geht es sofort. Sage ich allen."
	log_event("Frau Berg informiert (Sperre nach 10 Minuten, Win+L)")
	talk_customer()


func admin_ziel() -> String:
	if not _behoben():
		return "gpmc.msc: OU Mitarbeiter > „GPO hier erstellen und verknüpfen“, dann „Bearbeiten“ (Bildschirmschoner)."
	if not _aktualisiert():
		return "gpmc.msc: OU Mitarbeiter > „Gruppenrichtlinienupdate“."
	if not gpresult_ok:
		return "cmd: gpresult /s KB-PC03 /user s.lorenz /r"
	return "Ticket [N], Hinweis an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	if not _behoben():
		return "Eigene GPO je Zweck, an der OU Mitarbeiter. Editor: Bildschirmschoner an, Kennwortschutz an, Zeitlimit in Sekunden."
	if not _aktualisiert():
		return "Richtlinien greifen erst bei der nächsten Anmeldung – oder per Gruppenrichtlinienupdate auf die OU."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"gpo":
			return _ou_ok()
		"ddp":
			return ddp_bearbeitet
		"upd":
			return _aktualisiert()
		"test1":
			return gpresult_ok
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("gpo", false) and doc.get("upd", false)
	var in_time := game_time <= richtzeit()
	var genau: bool = _gpo() != "" and domaene.gpos[_gpo()]["sperre"]["sekunden"] == 600
	var bronze: bool = _behoben()
	var silver: bool = bronze and _ou_ok() and not ddp_bearbeitet and _aktualisiert() and gpresult_ok and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and genau and asked.has("zeit") and asked.has("wer") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[_behoben(), "Bildschirmsperre mit Kennwort nach höchstens 10 Minuten"],
		[_ou_ok(), "Eigene Richtlinie an der OU Mitarbeiter"],
		[not ddp_bearbeitet, "Default Domain Policy unverändert"],
		[_aktualisiert(), "Gruppenrichtlinienupdate auf die OU"],
		[gpresult_ok, "Kontrolle mit gpresult"],
		[doc_core, "Ticket: Anfrage, Richtlinie und Update dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[genau and asked.has("zeit") and asked.has("wer"), "Sonderleistung: Vorgaben erfragt, genau 600 Sekunden"],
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
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": 0, "time": game_time}


func _idealer_weg() -> String:
	var s := "Fragen: was genau verlangt ist (Sperre mit Kennwort), nach wie vielen Minuten (genau 10), für wen (alle Mitarbeiter, keine Admins und Server). "
	s += "gpmc.msc: OU Mitarbeiter > „GPO hier erstellen und verknüpfen“ (z. B. „Kanzlei – Bildschirmsperre“) > Bearbeiten: Bildschirmschoner aktivieren, Kennwortschutz, Zeitlimit 600 Sekunden. "
	s += "Default Domain Policy nicht anfassen. Gruppenrichtlinienupdate auf die OU, Kontrolle: gpresult /s KB-PC03 /user s.lorenz /r. "
	s += "Ticket, Hinweis an Frau Berg (10 Minuten, Win+L sperrt sofort)."
	return s
