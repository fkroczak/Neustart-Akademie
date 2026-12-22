class_name Fall417
extends FallAdmin
## Auftrag 4.17: „Notebook fragt nach dem Wiederherstellungsschlüssel“ – Herr Kaiser ruft vom Amtsgericht an: Nach
## einem Firmware-Update startet sein Notebook nur bis zum Bildschirm der Laufwerkverschlüsselung. Methode: Identität
## prüfen (Rückruf über die Durchwahl aus der Kundenliste, nie nach dem Kennwort fragen), Schlüssel-ID erfragen,
## in der Geräteverwaltung (geraete.wolke365.de) das Gerät mit passender Schlüssel-ID wählen – Herr Kaiser hat noch
## ein altes Notebook im Mandanten –, Schlüssel vorlesen, danach rotieren. Fallen: Kennwort erfragen, Schlüssel per
## Mail, Verschlüsselung abschalten. Fehlerkatalog: adm-wiederherstellungsschluessel. Keine Koordinaten.

const GERAET := "NB-KAISER-01"
const ALT := "NB-KAISER-ALT"

var k: KundenGeraete = null
## Zuletzt angesehener Schlüssel (Gerät) in der Geräteverwaltung
var angesehen := ""
var identitaet := false
var entsperrt := false
var rotiert := false
var falsch_vorgelesen := 0
var _fragen: Array = []


func _init() -> void:
	ad_geoeffnet_flag = true   # gearbeitet wird in der Geräteverwaltung
	last_line = "(Telefon) Kaiser hier, ich stehe vor dem Amtsgericht. Mein Notebook will einen Wiederherstellungsschlüssel!"


func auftrag_id() -> String:
	return "4.17"


func titel() -> String:
	return "Auftrag 4.17: „Notebook fragt nach dem Wiederherstellungsschlüssel“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	if _fragen.is_empty():
		_fragen = [
			{"id": "was", "frage": "Was genau steht auf dem Bildschirm?",
				"antwort": "Blau, „Wiederherstellung der Laufwerkverschlüsselung. Geben Sie den Wiederherstellungsschlüssel für dieses Laufwerk ein.“ Darunter eine lange Kennung.",
				"notiz": "Wiederherstellungsbildschirm der Laufwerkverschlüsselung: 48-stelliger Schlüssel nötig, passend zur Schlüssel-ID."},
			{"id": "id", "frage": "Lesen Sie mir bitte die ersten acht Zeichen der Schlüssel-ID vor.",
				"antwort": "Schlüssel-ID … %s, dann noch mehr Zeichen." % KundenGeraete.id_fuer(GERAET),
				"notiz": "Schlüssel-ID %s: Nur der Schlüssel mit genau dieser ID passt." % KundenGeraete.id_fuer(GERAET)},
			{"id": "seit", "frage": "Was ist vorher passiert?",
				"antwort": "Gestern Abend hat er ein Firmware-Update installiert und neu gestartet. Heute früh kam dann das.",
				"notiz": "Firmware-Update ändert die Messwerte des TPM: Die Verschlüsselung verlangt einmal den Schlüssel."},
			{"id": "rueckruf", "frage": "Ich rufe Sie zur Sicherheit über Ihre Durchwahl aus unserer Kundenliste zurück, ja?",
				"antwort": "(Rückruf auf der hinterlegten Mobilnummer) Ja, Kaiser hier. Danke, dass Sie das so genau nehmen.",
				"notiz": "Identität über die hinterlegte Nummer bestätigt: Herr Kaiser, Kanzlei Berg."},
			# Fangfragen
			{"id": "kennwort", "falle": true, "frage": "Sagen Sie mir zur Bestätigung einfach Ihr Kennwort.",
				"antwort": "Mein Kennwort? Am Telefon? Haben Sie mir nicht selbst beigebracht, das nie zu tun?",
				"notiz": "Falle: Ein Kennwort erfragt man nie, auch nicht zur Identitätsprüfung."},
			{"id": "mail", "falle": true, "frage": "Ich schicke Ihnen den Schlüssel einfach per Mail.",
				"antwort": "Per Mail? Wie soll ich die lesen, das Notebook startet doch nicht. Und am Handy … ist das sicher?",
				"notiz": "Falle: Der Schlüssel entsperrt das ganze Laufwerk. Nur nach Identitätsprüfung mündlich weitergeben."},
		]
	return _fragen


const ZEILEN_417 := [
	{"id": "fa", "text": "Anfrage (telefonisch): NB-KAISER-01 verlangt nach Firmware-Update den Wiederherstellungsschlüssel"},
	{"id": "ident", "text": "Identität per Rückruf über die hinterlegte Nummer geprüft"},
	{"id": "id", "text": "Schlüssel-ID mit dem Eintrag in der Geräteverwaltung abgeglichen"},
	{"id": "abgeschaltet", "text": "Laufwerkverschlüsselung auf dem Notebook abgeschaltet"},
	{"id": "inst", "text": "Wiederherstellungsschlüssel vorgelesen, Notebook startet"},
	{"id": "rot", "text": "Wiederherstellungsschlüssel danach rotiert (alter Schlüssel ungültig)"},
	{"id": "kunde", "text": "Herr Kaiser informiert: vor Firmware-Updates Verschlüsselung anhalten lassen (Systemhaus)"},
]


func ticket_zeilen() -> Array:
	return ZEILEN_417


func ticket_nr() -> String:
	return "#20261222-417"


func kunde() -> Dictionary:
	return {"name": "Herr Kaiser", "kuerzel": "TK", "rolle": "Kanzlei Berg · Rechtsanwalt (am Telefon)",
		"info": "Herr Kaiser, Rechtsanwalt der Kanzlei Berg, ruft an: Sein Notebook verlangt den Wiederherstellungsschlüssel.", "farbe": Color(0.35, 0.3, 0.5)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	k = d.geraete
	k.geraete.append(KundenGeraete._g(ALT, "t.kaiser", "11.3.2509", true, []))
	k.finde(ALT)["sync"] = "vor 412 Tagen"
	return d


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Bitte beeilen Sie sich, die Verhandlung beginnt in 20 Minuten."
	log_event("Anruf angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Herr Kaiser bleibt am Telefon (Tresen). Admin-PC auf Werkbank 2." % ticket_nr())


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created or angesehen == "":
		super()
		return
	var opts: Array = []
	if not entsperrt:
		if not asked.has("rueckruf"):
			opts.append([fragen()[3]["frage"], ask_question.bind("rueckruf")])
		if not asked.has("id"):
			opts.append([fragen()[1]["frage"], ask_question.bind("id")])
		opts.append(["Wiederherstellungsschlüssel von %s vorlesen" % angesehen, vorlesen])
	elif not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func schluessel_angesehen(name: String, vorhanden: bool) -> void:
	if vorhanden:
		angesehen = name


func vorlesen() -> void:
	add_time(90)
	if not asked.has("rueckruf"):
		if not malus.any(func(m): return "Identitätsprüfung" in m[1]):
			malus.append([-15, "Schlüssel ohne Identitätsprüfung herausgegeben – jeder Anrufer könnte sich als Herr Kaiser ausgeben."])
	if angesehen == GERAET and k.finde(GERAET).get("rotiert", 0) == 0:
		entsperrt = true
		last_line = "(tippt) … 48 Ziffern … Enter. Er startet! Fenster OS meldet sich. Sie haben mich gerettet!"
		log_event("Schlüssel von %s vorgelesen: Notebook startet" % angesehen)
	else:
		falsch_vorgelesen += 1
		last_line = "(tippt) … Enter. „Der eingegebene Schlüssel ist falsch.“ Hm. Stimmt die Schlüssel-ID?"
		log_event("Schlüssel von %s vorgelesen: passt nicht" % angesehen)
	talk_customer()


func geraete_geaendert(art: String, name: String, _detail: String) -> void:
	if art == "Schlüssel rotiert" and name == GERAET and entsperrt:
		rotiert = true


func _behoben() -> bool:
	return entsperrt


func _ursache_bekannt() -> bool:
	return entsperrt


func informieren_text() -> String:
	return "Hinweis: vor Firmware-Updates Verschlüsselung anhalten lassen"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Verstanden: Firmware-Updates macht künftig Ihr Haus, mit angehaltener Verschlüsselung. Danke!"
	log_event("Herr Kaiser informiert (Firmware-Updates, Verschlüsselung anhalten)")
	talk_customer()


func admin_ziel() -> String:
	if angesehen == "":
		return "Win+R > geraete.wolke365.de: Gerät von Herrn Kaiser, Wiederherstellungsschlüssel."
	if not entsperrt:
		return "Am Tresen (Telefon): Identität prüfen, Schlüssel-ID vergleichen, Schlüssel vorlesen."
	if not rotiert:
		return "Der Schlüssel ist jetzt bekannt: in der Geräteverwaltung rotieren."
	return "Ticket [N], Hinweis an Herrn Kaiser, Rückmeldung."


func admin_tipp() -> String:
	if not asked.has("rueckruf"):
		return "Am Telefon kann sich jeder als Herr Kaiser ausgeben. Rückruf über die hinterlegte Nummer – nie nach dem Kennwort fragen."
	if not entsperrt and angesehen != GERAET:
		return "Herr Kaiser hat zwei Geräte im Mandanten. Nur der Schlüssel mit der Schlüssel-ID vom Bildschirm passt."
	if entsperrt and not rotiert:
		return "Ein vorgelesener Schlüssel gilt als bekannt: „Schlüssel rotieren“ in der Geräteverwaltung."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"ident":
			return asked.has("rueckruf")
		"id":
			return asked.has("id") and entsperrt
		"inst":
			return entsperrt
		"rot":
			return rotiert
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
	var ident: bool = asked.has("rueckruf") and not asked.has("kennwort")
	var bronze: bool = entsperrt
	var silver: bool = bronze and ident and doc_core and doc.get("ident", false) and false_claims.is_empty()
	var gold: bool = silver and asked.has("id") and falsch_vorgelesen == 0 and rotiert and doc.get("rot", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Notebook startet wieder (richtiger Schlüssel)"],
		[ident, "Identität per Rückruf geprüft, kein Kennwort erfragt"],
		[doc_core and doc.get("ident", false), "Ticket: Anfrage, Identitätsprüfung und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[asked.has("id") and falsch_vorgelesen == 0, "Sonderleistung: Schlüssel-ID abgeglichen, gleich der richtige Schlüssel"],
		[rotiert and doc.get("rot", false), "Sonderleistung: Schlüssel nach dem Herausgeben rotiert"],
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
	var s := "Fragen: was steht auf dem Bildschirm, Schlüssel-ID (erste acht Zeichen), was vorher passiert ist (Firmware-Update). "
	s += "Identität per Rückruf über die hinterlegte Nummer prüfen – nie nach dem Kennwort fragen, den Schlüssel nicht mailen. "
	s += "Admin-PC: Win+R geraete.wolke365.de > Geräte. Herr Kaiser hat zwei Notebooks: NB-KAISER-01 hat die passende Schlüssel-ID, NB-KAISER-ALT nicht. "
	s += "Schlüssel vorlesen, Notebook startet. Danach „Schlüssel rotieren“, denn der Schlüssel ist jetzt bekannt. Ticket; Hinweis: Firmware-Updates mit angehaltener Verschlüsselung."
	return s
