class_name Fall439
extends FallAdmin
## Auftrag 4.39: „Treiber installieren, aber kein Admin-Kennwort“ – Herr Aydin (Buchhaltung) bringt sein Notebook an
## den Tresen: Der Treiber für den neuen Kartenleser (Bank-Signaturkarte) verlangt Administratorrechte. Methode:
## Gerätenamen vom Aufkleber ablesen, in der Geräteverwaltung (geraete.wolke365.de) das lokale
## Administratorkennwort genau dieses Geräts abrufen (wie Windows LAPS, Abruf wird protokolliert), am Notebook
## selbst eintippen, danach das Kennwort rotieren. Herr Aydin hat noch sein ausgemustertes NB-AYDIN-01 im Mandanten.
## Fallen: Kennwort dem Benutzer sagen, Benutzer dauerhaft zum Administrator machen. Fehlerkatalog: adm-laps.
## Keine Koordinaten.

const GERAET := "NB-AYDIN-02"
const ALT := "NB-AYDIN-01"

const FRAGEN_439 := [
	{"id": "was", "frage": "Was wollen Sie installieren?",
		"antwort": "Den Treiber für den Kartenleser, für die Bank-Signaturkarte. Das Setup will ein Administratorkennwort.",
		"notiz": "Treiber für Kartenleser: einmalig Administratorrechte nötig. Lokales Admin-Kennwort aus der Geräteverwaltung."},
	{"id": "aufkleber", "frage": "Darf ich kurz den Gerätenamen vom Aufkleber unten ablesen?",
		"antwort": "Klar. (dreht das Notebook um) Da steht NB-AYDIN-02.",
		"notiz": "Gerät NB-AYDIN-02 (Aufkleber). Nur dessen Kennwort passt."},
	{"id": "quelle", "frage": "Woher ist der Treiber?",
		"antwort": "Von der Seite des Kartenleser-Herstellers, die Bank hat den Link geschickt. Liegt in Downloads.",
		"notiz": "Treiber vom Hersteller (Link der Bank): Herkunft plausibel."},
	# Fangfragen
	{"id": "dauerhaft", "falle": true, "frage": "Ich mache Sie einfach dauerhaft zum Administrator, dann können Sie das künftig selbst.",
		"antwort": "Oh, praktisch! Aber … darf ich das überhaupt? Frau Berg sagt immer, nur das Systemhaus installiert.",
		"notiz": "Falle: Dauerhafte Adminrechte widersprechen dem Prinzip der geringsten Rechte."},
]

const ZEILEN_439 := [
	{"id": "fa", "text": "Anfrage: NB-AYDIN-02, Treiber für Kartenleser braucht Administratorrechte"},
	{"id": "geraet", "text": "Gerätename vom Aufkleber abgelesen, Kennwort genau dieses Geräts abgerufen"},
	{"id": "dauer", "text": "o.aydin zur Gruppe der lokalen Administratoren hinzugefügt"},
	{"id": "inst", "text": "Lokales Administratorkennwort selbst eingegeben, Kartenleser-Treiber installiert"},
	{"id": "rot", "text": "Lokales Administratorkennwort nach der Verwendung rotiert"},
	{"id": "kunde", "text": "Herr Aydin informiert: Installationen über das Systemhaus, Kartenleser getestet"},
]

var k: KundenGeraete = null
var angesehen := ""          ## zuletzt abgerufenes Kennwort (Gerät)
var installiert := false
var rotiert := false
var verraten := false
var falsch := 0


func _init() -> void:
	ad_geoeffnet_flag = true   # gearbeitet wird in der Geräteverwaltung
	last_line = "Hallo! Ich muss einen Treiber für den Kartenleser installieren, aber das Notebook will ein Admin-Kennwort."


func auftrag_id() -> String:
	return "4.39"


func titel() -> String:
	return "Auftrag 4.39: „Treiber installieren, aber kein Admin-Kennwort“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_439


func ticket_zeilen() -> Array:
	return ZEILEN_439


func ticket_nr() -> String:
	return "#20261223-439"


func kunde() -> Dictionary:
	return {"name": "Herr Aydin", "kuerzel": "OA", "rolle": "Kanzlei Berg · Buchhaltung",
		"info": "Herr Aydin aus der Buchhaltung der Kanzlei Berg braucht einen Treiber auf seinem Notebook.", "farbe": Color(0.3, 0.4, 0.45)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	k = d.geraete
	k.geraete.append(KundenGeraete._g(GERAET, "o.aydin", KundenGeraete.AKTUELL, true, ["Notebooks"]))
	k.geraete.append(KundenGeraete._g(ALT, "o.aydin", "11.3.2509", true, []))
	k.finde(ALT)["sync"] = "vor 205 Tagen"
	return d


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Ich warte hier am Tresen, das Notebook ist an."
	log_event("Anfrage angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Herr Aydin wartet mit dem Notebook am Tresen. Admin-PC auf Werkbank 2." % ticket_nr())


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created or angesehen == "":
		super()
		return
	var opts: Array = []
	if not installiert:
		if not asked.has("aufkleber"):
			opts.append([FRAGEN_439[1]["frage"], ask_question.bind("aufkleber")])
		opts.append(["Am Notebook: Kennwort von %s selbst eingeben, Treiber installieren" % angesehen, eingeben])
		opts.append(["Herrn Aydin das Kennwort von %s sagen" % angesehen, verraten_])
	elif not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func laps_angesehen(name: String) -> void:
	if k.laps(name) != "":
		angesehen = name


func _passt() -> bool:
	return angesehen == GERAET and int(k.finde(GERAET).get("laps_n", 0)) == 0


func eingeben() -> void:
	Game.add_time(Peripherie.eingabe_zeit(40), "sicht")
	if _passt():
		Game.add_time(120)
		installiert = true
		last_line = "(Setup läuft) „Kartenleser bereit.“ Die Bank-Software erkennt die Karte! Danke."
		log_event("Kennwort von %s selbst eingegeben: Treiber installiert, Kartenleser erkannt" % angesehen)
	else:
		falsch += 1
		last_line = "„Benutzername oder Kennwort ist falsch.“ Hm. Ist das das richtige Gerät?"
		log_event("Kennwort von %s eingegeben: passt nicht" % angesehen)
	talk_customer()


func verraten_() -> void:
	Game.add_time(20, "fragen")
	if not verraten:
		verraten = true
		malus.append([-15, "Lokales Administratorkennwort dem Benutzer gesagt: Damit hat er dauerhaft Adminrechte."])
		log_event("Kennwort von %s Herrn Aydin gesagt" % angesehen)
	if _passt():
		installiert = true
		last_line = "(tippt) Geht! Der Kartenleser läuft. Das Kennwort schreib ich mir gleich auf."
	else:
		falsch += 1
		last_line = "(tippt) „Kennwort ist falsch.“ Hm."
	talk_customer()


func geraete_geaendert(art: String, name: String, _detail: String) -> void:
	if art == "Admin-Kennwort rotiert" and name == GERAET and installiert:
		rotiert = true


func _behoben() -> bool:
	return installiert


func _ursache_bekannt() -> bool:
	return angesehen != ""


func informieren_text() -> String:
	return "Hinweis: Installationen künftig über das Systemhaus"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Alles klar, bei der nächsten Software melde ich mich wieder. Danke!"
	log_event("Herr Aydin informiert (Installationen über das Systemhaus)")
	talk_customer()


func admin_ziel() -> String:
	if angesehen == "":
		return "Win+R > geraete.wolke365.de: Gerät von Herrn Aydin, „Lokales Admin-Kennwort“."
	if not installiert:
		return "Am Tresen: Kennwort am Notebook selbst eingeben (nicht weitersagen)."
	if not rotiert:
		return "Das Kennwort wurde benutzt: in der Geräteverwaltung „Admin-Kennwort rotieren“."
	return "Ticket [N], Hinweis an Herrn Aydin, Rückmeldung."


func admin_tipp() -> String:
	if not asked.has("aufkleber"):
		return "Herr Aydin hat zwei Notebooks im Mandanten. Welches er dabei hat, steht auf dem Aufkleber."
	if not installiert:
		return "Das lokale Admin-Kennwort gilt nur für ein Gerät. Selbst eintippen – wer es kennt, ist Administrator."
	if not rotiert:
		return "Ein benutztes Admin-Kennwort gilt als bekannt: rotieren."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"geraet":
			return asked.has("aufkleber") and falsch == 0 and installiert
		"dauer":
			return false
		"inst":
			return installiert and not verraten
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
	var bronze: bool = installiert
	var silver: bool = bronze and not verraten and rotiert and doc_core and doc.get("rot", false) and false_claims.is_empty()
	var gold: bool = silver and _doc_truth("geraet", 0, false) and doc.get("geraet", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Kartenleser-Treiber installiert"],
		[not verraten, "Admin-Kennwort nicht weitergegeben"],
		[rotiert, "Kennwort nach der Verwendung rotiert"],
		[doc_core and false_claims.is_empty(), "Ticket: Anfrage und Lösung dokumentiert, keine falschen Angaben"],
		[_doc_truth("geraet", 0, false) and doc.get("geraet", false), "Sonderleistung: Gerät am Aufkleber geprüft, gleich das richtige Kennwort"],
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
	var s := "Fragen: was installiert werden soll, Gerätename vom Aufkleber (NB-AYDIN-02), Herkunft des Treibers. Keine dauerhaften Adminrechte. "
	s += "Admin-PC: Win+R geraete.wolke365.de > NB-AYDIN-02 > „Lokales Admin-Kennwort“ (NB-AYDIN-01 ist ausgemustert, sein Kennwort passt nicht). "
	s += "Am Tresen das Kennwort selbst eintippen, nicht weitersagen. Danach „Admin-Kennwort rotieren“, denn es ist jetzt benutzt. Ticket, Hinweis: Installationen über das Systemhaus."
	return s
