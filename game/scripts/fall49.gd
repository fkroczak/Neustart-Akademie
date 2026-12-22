class_name Fall49
extends FallAdmin
## Auftrag 4.9: „Neuer Kollege hat kein Laufwerk G:“ – Frau Berg hat das Konto für den neuen Anwalt Max Schulz selbst
## angelegt, aber im Container „Users“ statt in der OU Mitarbeiter. Die Gruppenrichtlinien „Kanzlei – Laufwerke“ und
## „Kanzlei – Drucker“ sind mit der OU verknüpft und greifen bei ihm nicht; die Rechte auf die Freigabe stimmen.
## Methode: gpresult /s KB-PC05 /user m.schulz /r (CN=Users, keine GPOs), gpmc.msc (Verknüpfungen), Konto in
## dsa.msc in die OU Mitarbeiter verschieben, neu anmelden lassen, testen. Falle: GPO mit der Domäne verknüpfen.
## Fehlerkatalog: adm-gpo-ou. Keine Koordinaten.

const SAM := "m.schulz"
const PC := "KB-PC05"

const FRAGEN_49 := [
	{"id": "was", "frage": "Was genau fehlt Herrn Schulz?",
		"antwort": "Er hat kein Laufwerk G: und der Kanzlei-Drucker fehlt auch. Bei allen anderen ist das nach der Anmeldung einfach da.",
		"notiz": "m.schulz: Laufwerk G: und Kanzlei-Drucker fehlen, bei allen anderen automatisch vorhanden (Gruppenrichtlinien)."},
	{"id": "pc", "frage": "An welchem PC arbeitet er?",
		"antwort": "Am KB-PC05, dem neuen am Fenster.",
		"notiz": "Arbeitsplatz KB-PC05 (für gpresult /s KB-PC05)."},
	{"id": "wer", "frage": "Wer hat sein Konto angelegt?",
		"antwort": "Das war ich selbst, letzte Woche. Ich hab's mir bei Ihnen abgeschaut: Name, Kennwort, Gruppen – fertig.",
		"notiz": "Konto von Frau Berg selbst angelegt: Ort des Kontos (OU) prüfen."},
	{"id": "hand", "frage": "Kommt er von Hand an \\\\SRV-DC01\\Ablage?",
		"antwort": "Ja, wenn er den Pfad im Explorer eintippt, geht es.",
		"notiz": "Freigabe von Hand erreichbar: Rechte stimmen, die Laufwerkzuordnung fehlt."},
	# Fangfrage
	{"id": "domaene", "falle": true, "frage": "Ich verknüpfe die Laufwerks-Richtlinie einfach mit der ganzen Domäne, okay?",
		"antwort": "Gilt die dann auch für die Server und Ihr Admin-Konto?",
		"notiz": "Falle: Die Richtlinie gilt dann für alle, auch Admin-Konten. Die Ursache ist der Ort des Kontos, nicht die Verknüpfung."},
]

const ZEILEN_49 := [
	{"id": "fa", "text": "Anfrage: m.schulz ohne Laufwerk G: und Kanzlei-Drucker"},
	{"id": "befund", "text": "Befund gpresult /s KB-PC05 /user m.schulz /r: Konto in CN=Users, keine Kanzlei-Richtlinien angewendet"},
	{"id": "recht", "text": "NTFS-Rechte auf \\\\SRV-DC01\\Ablage für m.schulz ergänzt"},
	{"id": "domain", "text": "Richtlinie „Kanzlei – Laufwerke“ mit der Domäne verknüpft"},
	{"id": "inst", "text": "Konto m.schulz in die OU Mitarbeiter verschoben"},
	{"id": "test1", "text": "Test: Herr Schulz neu angemeldet, Laufwerk G: und Drucker vorhanden"},
	{"id": "kunde", "text": "Frau Berg informiert: neue Konten immer in der OU Mitarbeiter anlegen"},
]

var befund_gp := false     ## gpresult mit RSoP-Daten vor dem Verschieben gesehen
var gpmc_gelesen := false
var getestet := false


func _init() -> void:
	last_line = "Hallo! Unser neuer Anwalt, Herr Schulz, hat kein Laufwerk G: – bei allen anderen ist es da."


func auftrag_id() -> String:
	return "4.9"


func titel() -> String:
	return "Auftrag 4.9: „Neuer Kollege hat kein Laufwerk G:“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_49


func ticket_zeilen() -> Array:
	return ZEILEN_49


func ticket_nr() -> String:
	return "#20261222-49"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei Berg. Dem neuen Anwalt fehlt das Laufwerk G:.", "farbe": Color(0.3, 0.4, 0.55)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	var b := Kundendomaene._b("Max", "Schulz", SAM, "Users", ["Alle Mitarbeiter", "Anwälte"], "Rechtsanwalt")
	b["pc"] = PC
	b["gp_ou"] = "Users"
	d.benutzer.append(b)
	return d


func _schulz() -> Dictionary:
	return domaene.finde(SAM)


func gpresult(sam: String, mit_daten: bool) -> void:
	if sam == SAM and mit_daten and _schulz()["gp_ou"] == "Users" and not befund_gp:
		befund_gp = true
		log_event("Befund gpresult KB-PC05: m.schulz in CN=Users, keine Kanzlei-Richtlinien")


func gpo_gelesen(_name: String) -> void:
	if not gpmc_gelesen:
		gpmc_gelesen = true
		log_event("gpmc.msc: Richtlinien mit der OU Mitarbeiter verknüpft")


func _behoben() -> bool:
	return _schulz()["ou"] == Kundendomaene.OU_MA


## Frau Berg ruft Herrn Schulz an: ab- und wieder anmelden, dann werden die Benutzerrichtlinien neu angewendet.
func neu_anmelden() -> void:
	var b := _schulz()
	add_time(120)
	b["gp_ou"] = b["ou"]
	b["gp_zeit"] = "22.12.2026 um 09:%02d:10" % (int(game_time / 60.0) % 60)
	if _behoben():
		getestet = true
		last_line = "Er hat sich neu angemeldet: Laufwerk G: ist da, der Drucker auch. Super!"
		log_event("Funktionstest: Herr Schulz neu angemeldet, G: und Drucker vorhanden")
	else:
		last_line = "Er hat sich ab- und angemeldet. Immer noch kein G:."
		log_event("Herr Schulz neu angemeldet: weiter kein G:")
	talk_customer()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Herrn Schulz bitten, sich ab- und wieder anzumelden", neu_anmelden])
	if _ursache_bekannt() and not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var k := kunde()
	Game.hud.show_dialog(k["name"], last_line, opts, k["kuerzel"], k["rolle"])


func _ursache_bekannt() -> bool:
	return befund_gp or _behoben()


func informieren_text() -> String:
	return "Hinweis: neue Konten in der OU Mitarbeiter anlegen"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Ah, deshalb fragt die Konsole nach dem Ordner. Beim nächsten Mal lege ich ihn unter „Mitarbeiter“ an. Danke!"
	log_event("Frau Berg informiert (neue Konten in der OU Mitarbeiter)")
	talk_customer()


func admin_ziel() -> String:
	if not _behoben():
		return "Warum greifen die Richtlinien bei m.schulz nicht? cmd: gpresult, gpmc.msc, dsa.msc."
	if not getestet:
		return "Am Tresen: Herr Schulz soll sich ab- und wieder anmelden."
	return "Ticket [N], Hinweis an Frau Berg, Rückmeldung."


func admin_tipp() -> String:
	if not befund_gp and not _behoben():
		return "gpresult /s KB-PC05 /user m.schulz /r zeigt, welche Richtlinien bei ihm angekommen sind – und wo sein Konto liegt."
	if not _behoben():
		return "Die Kanzlei-Richtlinien hängen an der OU Mitarbeiter (gpmc.msc). Wo liegt sein Konto in dsa.msc?"
	if not getestet:
		return "Benutzerrichtlinien greifen bei der nächsten Anmeldung: Herrn Schulz neu anmelden lassen."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_gp
		"recht", "domain":
			return false
		"inst":
			return _behoben()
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
	var bronze: bool = _behoben()
	var silver: bool = bronze and getestet and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and befund_gp and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Konto m.schulz in der OU Mitarbeiter"],
		[getestet, "Funktionstest: neu angemeldet, Laufwerk G: und Drucker da"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[befund_gp and doc.get("befund", false), "Sonderleistung: Ursache mit gpresult belegt"],
		[informed, "Frau Berg informiert (neue Konten in der OU Mitarbeiter)"],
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
	var s := "Fragen: was fehlt, an welchem PC (KB-PC05), wer hat das Konto angelegt, kommt er von Hand auf die Ablage (Rechte stimmen)? Die Richtlinie nicht mit der Domäne verknüpfen. "
	s += "Admin-PC, cmd: gpresult /s KB-PC05 /user m.schulz /r – CN=Users, angewendete Gruppenrichtlinienobjekte: Nicht zutreffend. gpmc.msc: „Kanzlei – Laufwerke“ und „Kanzlei – Drucker“ hängen an der OU Mitarbeiter. "
	s += "dsa.msc: Container Users > m.schulz > Verschieben > Mitarbeiter. Herr Schulz meldet sich neu an: G: und Drucker sind da. "
	s += "Ticket, Hinweis an Frau Berg: neue Konten immer in der OU Mitarbeiter anlegen."
	return s
