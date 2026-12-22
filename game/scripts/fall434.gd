class_name Fall434
extends FallAdmin
## Auftrag 4.34: „Speichern auf dem Server geht plötzlich nicht mehr“ – Frau Lorenz kann den Schriftsatz nicht in
## \\SRV-DC01\Ablage\Mandanten speichern: „nicht genügend Speicherplatz (0x80070070)“, obwohl D: auf dem Server
## 640 GB frei hat. Ursache: hartes Kontingent (50 GB) des Ressourcen-Managers ist voll, weil der Scanner jeden Scan
## im Eingangsordner bis zu neunmal abgelegt hat. Methode: fsrm.msc /computer=SRV-DC01 (Kontingent, Ereignis 12325),
## Speicherbericht, nur die Kopien löschen (del …\_Scan-Eingang\*Kopie*), mit Freigabe von Frau Berg Grenzwert auf
## 100 GB, hart bleibt, Speichern testen. Fallen: Kontingent löschen oder auf weich stellen, alle Scans löschen
## (heutige sind noch nicht einsortiert). Fehlerkatalog: adm-fsrm-kontingent. Keine Koordinaten.

const SCHRIFTSATZ_GB := 0.02

const FRAGEN_434 := [
	{"id": "was", "frage": "Was genau passiert beim Speichern?",
		"antwort": "Word sagt, auf dem Datenträger ist nicht genügend Speicherplatz. Lokal auf dem Desktop geht es. Und seit Freitag kam vom Server immer so eine Warnmail, die hat keiner verstanden.",
		"notiz": "0x80070070 nur auf \\\\SRV-DC01\\Ablage\\Mandanten, lokal geht es; seit Freitag Warnmails vom Server (85 %)."},
	{"id": "scans", "frage": "Was liegt im Ordner _Scan-Eingang?",
		"antwort": "Da landet alles vom Kopierer. Frau Lorenz sortiert die Scans morgens in die Akten. Die von heute sind aber noch nicht einsortiert!",
		"notiz": "Scan-Eingang: heutige Scans noch nicht einsortiert – nicht alles löschen, nur die doppelten Kopien."},
	{"id": "mehr", "frage": "Darf ich das Kontingent für die Mandantenakten erhöhen?",
		"antwort": "Ja, Herr Kaiser hat schon gesagt: 100 GB sind in Ordnung, die Platte im Server ist ja groß genug. Aber eine Grenze soll es weiter geben.",
		"notiz": "Freigabe Frau Berg: Grenzwert 100 GB, Kontingent bleibt bestehen (hart)."},
	# Fangfrage
	{"id": "weg", "falle": true, "frage": "Sollen wir die Begrenzung einfach ganz abschalten?",
		"antwort": "Hm … dann läuft irgendwann der ganze Server voll, oder? Das hatten wir schon mal.",
		"notiz": "Falle: Ohne Kontingent kann der Scan-Fehler den ganzen Datenträger füllen."},
]

const ZEILEN_434 := [
	{"id": "fa", "text": "Anfrage: Speichern in \\\\SRV-DC01\\Ablage\\Mandanten mit 0x80070070"},
	{"id": "befund", "text": "Befund: hartes Kontingent 50 GB erreicht (Ereignis 12325), Scan-Eingang mit doppelten Kopien"},
	{"id": "kopien", "text": "Doppelte Scan-Kopien im _Scan-Eingang gelöscht, Originale behalten"},
	{"id": "limit", "text": "Kontingent nach Freigabe auf 100 GB (hart) erhöht"},
	{"id": "aus", "text": "Kontingent gelöscht, Speicherplatz unbegrenzt"},
	{"id": "platte", "text": "Neue Festplatte in SRV-DC01 eingebaut"},
	{"id": "test", "text": "Test: Frau Lorenz speichert den Schriftsatz auf dem Server"},
	{"id": "kunde", "text": "Frau Berg informiert: Scanner-Einstellung prüfen lassen, Warnmails beachten"},
]

var befund := false
var bericht := false
var test_ok := false
var test_versucht := false
var falle_aus := false
var scans_weg := false


func _init() -> void:
	last_line = "Berg hier. Frau Lorenz kann seit heute früh nichts mehr auf dem Server speichern – angeblich ist kein Platz mehr!"


func auftrag_id() -> String:
	return "4.34"


func titel() -> String:
	return "Auftrag 4.34: „Speichern auf dem Server geht nicht mehr“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_434


func ticket_zeilen() -> Array:
	return ZEILEN_434


func ticket_nr() -> String:
	return "#20261223-434"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Katrin Berg leitet die Kanzlei. Die Akten liegen auf dem Server SRV-DC01.", "farbe": Color(0.45, 0.3, 0.35)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	d.kontingent = KundenKontingent.neu()
	return d


func _k() -> KundenKontingent:
	return domaene.kontingent


func fsrm_geoeffnet() -> void:
	if _k().aktiv and _k().belegt() >= _k().limit_gb:
		befund = true


func fsrm_ereignisse() -> void:
	befund = true


func bericht_gelesen() -> void:
	bericht = true


func kontingent_geaendert(art: String) -> void:
	var k := _k()
	if (art == "gelöscht" or (art == "geändert" and k.typ == "Weich")) and not falle_aus:
		falle_aus = true
		malus.append([-10, "Kontingent abgeschaltet bzw. weich: Ein Scan-Fehler kann jetzt den ganzen Server füllen."])
	if art == "alle Scans gelöscht" and k.originale_weg and not scans_weg:
		scans_weg = true
		malus.append([-20, "Alle Scans gelöscht – auch die heutigen, noch nicht einsortierten Originale."])


func cmd_eigen(prog: String, args: Array) -> Variant:
	if not prog in ["del", "erase"]:
		return null
	var a := " ".join(args).to_lower().replace("\"", "")
	if not "_scan-eingang" in a:
		return null
	if not a.begins_with("\\\\srv-dc01\\ablage\\mandanten\\_scan-eingang") and not a.begins_with("g:\\mandanten\\_scan-eingang"):
		return "Das System kann den angegebenen Pfad nicht finden."
	var k := _k()
	if "kopie" in a:
		var gb := k.kopien_loeschen()
		return "1.412 Dateien gelöscht (%.1f GB)." % gb if gb > 0.0 else "Die Datei wurde nicht gefunden."
	if a.ends_with("\\*") or a.ends_with("\\*.*") or a.ends_with("\\*.pdf"):
		var gb2 := k.alle_scans_loeschen()
		return "Alle Dateien im Ordner gelöscht (%.1f GB)." % gb2
	return null


## Frau Lorenz speichert den Schriftsatz erneut (Anruf über den Tresen).
func lorenz_speichern() -> void:
	add_time(90)
	test_versucht = true
	var fehler := _k().speichern(SCHRIFTSATZ_GB)
	if fehler == "":
		_k().ordner["Akten 2026"] = float(_k().ordner["Akten 2026"]) + SCHRIFTSATZ_GB
		test_ok = true
		last_line = "Frau Lorenz sagt: gespeichert! Der Schriftsatz liegt jetzt in der Akte."
	else:
		last_line = "Frau Lorenz sagt: wieder dieselbe Meldung – „nicht genügend Speicherplatz“."
	log_event("Frau Lorenz speichert auf dem Server: %s" % ("gespeichert" if fehler == "" else "0x80070070"))
	talk_customer()


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Frau Lorenz bitten, erneut zu speichern", lorenz_speichern])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func informieren_text() -> String:
	return "Erklären: Kontingent voll durch doppelte Scans"


func inform() -> void:
	informed = true
	add_time(60)
	last_line = "Ach, deswegen die Warnmails! Ich lasse den Kopierer-Service die Scan-Einstellung prüfen."
	log_event("Frau Berg informiert (Kontingent, doppelte Scans, Warnmails)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund


func _behoben() -> bool:
	return _k().speichern(SCHRIFTSATZ_GB) == ""


func _sauber() -> bool:
	var k := _k()
	return k.aktiv and k.typ == "Hart" and k.limit_gb <= 100.0 and k.doppelte_gb == 0.0 and not k.originale_weg


func admin_ziel() -> String:
	if not befund:
		return "Win+R: fsrm.msc /computer=SRV-DC01 – Kontingente der Freigabe ansehen"
	if not bericht:
		return "Ressourcen-Manager: Speicherbericht erstellen – was belegt den Platz?"
	if _k().doppelte_gb > 0.0:
		return "cmd: nur die Kopien löschen, z. B. del \"\\\\SRV-DC01\\Ablage\\Mandanten\\_Scan-Eingang\\*Kopie*\""
	if not test_ok:
		return "Am Tresen: Frau Lorenz erneut speichern lassen."
	return "Ticket [N], Frau Berg informieren, Rückmeldung."


func admin_tipp() -> String:
	if not befund:
		return "Ein Netzlaufwerk kann „voll“ sein, obwohl der Server Platz hat: Kontingente begrenzen einzelne Ordner."
	if bericht and _k().doppelte_gb > 0.0:
		return "Die Kopien heißen „… - Kopie (n).pdf“ – ein Platzhalter mit „Kopie“ trifft nur diese."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	var k := _k()
	match id:
		"fa":
			return true
		"befund":
			return befund
		"kopien":
			return k.doppelte_gb == 0.0 and not k.originale_weg
		"limit":
			return k.aktiv and k.typ == "Hart" and k.limit_gb > 50.0 and k.limit_gb <= 100.0
		"aus":
			return not k.aktiv
		"platte":
			return false
		"test":
			return test_ok
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("kopien", false) and doc.get("test", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and _sauber() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund and bericht and doc.get("befund", false) and asked.has("scans") and asked.has("mehr") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Speichern auf dem Server geht wieder"],
		[_sauber(), "Nur Kopien gelöscht, Kontingent bleibt hart (höchstens 100 GB)"],
		[test_ok, "Funktionstest: Frau Lorenz speichert den Schriftsatz"],
		[doc_core, "Ticket: Anfrage, Bereinigung und Test dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[befund and bericht and asked.has("scans") and asked.has("mehr"), "Sonderleistung: Ursache belegt (Kontingent, Bericht) und Freigaben geklärt"],
		[informed, "Frau Berg informiert"],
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
	var s := "Fragen stellen: Was liegt im Scan-Eingang (heutige Scans noch nicht einsortiert), darf das Kontingent wachsen (100 GB, Grenze bleibt). "
	s += "Win+R: fsrm.msc /computer=SRV-DC01 – hartes Kontingent 50 GB erreicht, Ereignis 12325. Speicherbericht: 17,6 GB doppelte „- Kopie (n).pdf“ im _Scan-Eingang. "
	s += "cmd: del \"\\\\SRV-DC01\\Ablage\\Mandanten\\_Scan-Eingang\\*Kopie*\" (nicht *.*). Kontingent bearbeiten: 100 GB, hart, Warnung 85 %. "
	s += "Frau Lorenz erneut speichern lassen, Ticket, Frau Berg auf die Scanner-Einstellung und die Warnmails hinweisen."
	return s
