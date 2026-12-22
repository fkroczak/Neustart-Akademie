class_name Fall415
extends FallAdmin
## Auftrag 4.15: „Datei auf dem Server gelöscht“ – Frau Lorenz hat heute um 08:40 den „Fristenkalender 2027.xlsx“
## in \\SRV-DC01\Ablage\Verwaltung gelöscht; im Papierkorb ist nichts (Netzlaufwerk). Herr Kaiser hat gestern um
## 16:40 noch Fristen eingetragen. Methode: Win+R \\srv-dc01\ablage, Ordner Verwaltung > Eigenschaften >
## Vorgängerversionen, die Schattenkopie vom 22.12. 07:00 öffnen (neueste vor dem Löschen), nur die eine Datei
## zurückkopieren, öffnen und prüfen. Fallen: ganzen Ordner zurücksetzen (Herrn Aydins Rechnungen von 08:55 gehen
## verloren), ältere Version nehmen (Fristen fehlen), Band-Backup vom Wochenende. Fehlerkatalog: adm-vorgaenger.
## Keine Koordinaten.

const ORDNER := "Verwaltung"
const DATEI := "Fristenkalender 2027.xlsx"
const RICHTIG := "21.12.2026 16:40"     ## Stand der Datei in der Schattenkopie vom 22.12. 07:00
const AYDIN := "22.12.2026 08:55"       ## Rechnungsausgang, heute nach der Schattenkopie geändert

const FRAGEN_415 := [
	{"id": "was", "frage": "Was ist passiert?",
		"antwort": "Ich habe aus Versehen den Fristenkalender 2027 gelöscht. Der lag auf dem Server unter Ablage, Ordner Verwaltung.",
		"notiz": "Gelöscht: \\\\SRV-DC01\\Ablage\\Verwaltung\\Fristenkalender 2027.xlsx (Laufwerk G:)."},
	{"id": "wann", "frage": "Wann genau, und wer hat zuletzt daran gearbeitet?",
		"antwort": "Heute früh, so um Viertel vor neun. Herr Kaiser hat gestern Nachmittag noch die neuen Fristen eingetragen, die brauchen wir unbedingt.",
		"notiz": "Gelöscht 22.12. ca. 08:40, letzte Änderung 21.12. nachmittags: Schattenkopie 22.12. 07:00 ist die richtige."},
	{"id": "papierkorb", "frage": "Haben Sie im Papierkorb nachgesehen?",
		"antwort": "Ja, als Erstes. Da ist er nicht.",
		"notiz": "Löschen auf Netzlaufwerken umgeht den Papierkorb: Vorgängerversionen (Schattenkopien) auf dem Server."},
	{"id": "andere", "frage": "Arbeitet heute noch jemand in dem Ordner?",
		"antwort": "Herr Aydin, der macht gerade die Rechnungen fürs Jahresende fertig.",
		"notiz": "Nicht den ganzen Ordner zurücksetzen, sonst gehen Herrn Aydins Änderungen von heute verloren."},
	# Fangfrage
	{"id": "band", "falle": true, "frage": "Soll ich das Band-Backup vom Wochenende zurückspielen?",
		"antwort": "Dauert das nicht ewig? Und dann fehlen doch die Fristen von gestern, oder?",
		"notiz": "Falle: Das Backup vom Wochenende ist älter als die Schattenkopie von heute früh."},
]

const ZEILEN_415 := [
	{"id": "fa", "text": "Anfrage: „Fristenkalender 2027.xlsx“ in \\\\SRV-DC01\\Ablage\\Verwaltung versehentlich gelöscht"},
	{"id": "wieder", "text": "Datei aus der Schattenkopie vom 22.12.2026 07:00 (Stand 21.12. 16:40) zurückkopiert"},
	{"id": "ordner", "text": "Ordner Verwaltung komplett auf eine Vorgängerversion zurückgesetzt"},
	{"id": "band", "text": "Datensicherung vom Wochenende zurückgespielt"},
	{"id": "test1", "text": "Test: Datei geöffnet, Fristen von Herrn Kaiser vom 21.12. vorhanden"},
	{"id": "kunde", "text": "Frau Lorenz informiert: Netzlaufwerk ohne Papierkorb, Vorgängerversionen über Eigenschaften"},
]

var vorgaenger_gesehen := false
var version_gesehen := ""
var ordner_zurueck := false
var test_ok := false
var k: KundenDateien = null


func _init() -> void:
	ad_geoeffnet_flag = true   # gearbeitet wird auf der Freigabe, nicht in dsa.msc
	last_line = "Hallo … mir ist etwas Dummes passiert. Ich habe eine wichtige Datei auf dem Server gelöscht."


func auftrag_id() -> String:
	return "4.15"


func titel() -> String:
	return "Auftrag 4.15: „Datei auf dem Server gelöscht“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_415


func ticket_zeilen() -> Array:
	return ZEILEN_415


func ticket_nr() -> String:
	return "#20261222-415"


func kunde() -> Dictionary:
	return {"name": "Frau Lorenz", "kuerzel": "SL", "rolle": "Kanzlei Berg · Sekretariat",
		"info": "Frau Lorenz arbeitet im Sekretariat der Kanzlei Berg und hat eine Datei auf dem Server gelöscht.", "farbe": Color(0.5, 0.35, 0.45)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	k = KundenDateien.neu()
	d.dateien = k
	return d


func informieren_text() -> String:
	return "Hinweis: Netzlaufwerk ohne Papierkorb, Vorgängerversionen"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Rechtsklick, Eigenschaften, Vorgängerversionen – das schreibe ich mir auf. Vielen Dank!"
	log_event("Frau Lorenz informiert (kein Papierkorb auf Netzlaufwerken, Vorgängerversionen)")
	talk_customer()


func vorgaenger_angesehen(o: String) -> void:
	if o == ORDNER and not vorgaenger_gesehen:
		vorgaenger_gesehen = true
		log_event("Vorgängerversionen von Verwaltung angesehen")


func version_geoeffnet(o: String, zeit: String) -> void:
	if o == ORDNER:
		version_gesehen = zeit


func datei_wiederhergestellt(_zeit: String, o: String, name: String) -> void:
	if o == ORDNER and name == DATEI:
		test_ok = false


func ordner_wiederhergestellt(_zeit: String, o: String) -> void:
	if o == ORDNER:
		test_ok = false
		if not ordner_zurueck:
			ordner_zurueck = true
			if not _aydin_ok():
				malus.append([-15, "Ganzen Ordner zurückgesetzt: Herrn Aydins Rechnungen von heute 08:55 sind überschrieben."])


func datei_geoeffnet(o: String, name: String, geaendert: String) -> void:
	if o == ORDNER and name == DATEI and geaendert == RICHTIG and _richtig() and not test_ok:
		test_ok = true
		log_event("Fristenkalender geöffnet: Stand 21.12. 16:40 (Herr Kaiser)")


func _datei() -> Variant:
	return k.finde(ORDNER, DATEI)


func _da() -> bool:
	return _datei() != null


func _richtig() -> bool:
	var d = _datei()
	return d != null and d[1] == RICHTIG


func _aydin_ok() -> bool:
	var d = k.finde(ORDNER, "Rechnungsausgang Dezember.xlsx")
	return d != null and d[1] == AYDIN


func _behoben() -> bool:
	return _da()


func _ursache_bekannt() -> bool:
	return vorgaenger_gesehen


func admin_ziel() -> String:
	if not vorgaenger_gesehen:
		return "Win+R > \\\\srv-dc01\\ablage (Laufwerk G:) > Ordner Verwaltung > Eigenschaften > Vorgängerversionen."
	if not _da():
		return "Die passende Vorgängerversion öffnen und nur die gelöschte Datei zurückkopieren."
	if not _richtig():
		return "Ist das der neueste Stand? Herr Kaiser hat gestern Nachmittag noch Fristen eingetragen."
	if not test_ok:
		return "Die wiederhergestellte Datei öffnen und prüfen."
	return "Ticket [N], Hinweis an Frau Lorenz, Rückmeldung."


func admin_tipp() -> String:
	if not vorgaenger_gesehen:
		return "Auf Netzlaufwerken gibt es keinen Papierkorb. Der Server hält aber Schattenkopien vor: Ordner markieren, „Eigenschaften > Vorgängerversionen“."
	if not _da():
		return "Die neueste Version vor dem Löschen (heute 07:00) öffnen, die Datei markieren und „Kopieren nach“. Nicht den ganzen Ordner wiederherstellen – darin arbeitet heute Herr Aydin."
	if not _richtig():
		return "Die Datei stammt aus einer zu alten Version. Aus der Schattenkopie vom 22.12. 07:00 noch einmal kopieren (ersetzt die Datei)."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"wieder":
			return _richtig() and not ordner_zurueck
		"ordner":
			return ordner_zurueck
		"test1":
			return test_ok
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("wieder", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _da()
	var silver: bool = bronze and _richtig() and _aydin_ok() and test_ok and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and not ordner_zurueck and asked.has("wann") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Fristenkalender wieder im Ordner Verwaltung"],
		[_richtig(), "Neuester Stand vor dem Löschen (21.12. 16:40, Herr Kaiser)"],
		[_aydin_ok(), "Herrn Aydins Änderungen von heute erhalten"],
		[test_ok, "Wiederhergestellte Datei geöffnet und geprüft"],
		[doc_core, "Ticket: Anfrage und Wiederherstellung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[not ordner_zurueck, "Sonderleistung: nur die eine Datei zurückgeholt"],
		[asked.has("wann"), "Geklärt, wann gelöscht und zuletzt geändert wurde"],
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
	var s := "Fragen: was und wo (\\\\SRV-DC01\\Ablage\\Verwaltung), wann gelöscht (heute 08:40) und zuletzt geändert (gestern 16:40, Herr Kaiser), Papierkorb (leer: Netzlaufwerk), arbeitet heute noch jemand im Ordner (Herr Aydin). "
	s += "Admin-PC: Win+R \\\\srv-dc01\\ablage, Ordner Verwaltung > Eigenschaften > Vorgängerversionen: Schattenkopie vom 22.12. 07:00 öffnen, nur „Fristenkalender 2027.xlsx“ zurückkopieren. "
	s += "Nicht den ganzen Ordner wiederherstellen (überschreibt Herrn Aydins Rechnungen von 08:55), kein Band-Backup vom Wochenende. Datei öffnen: Stand 21.12. 16:40. Ticket, Kundin informieren."
	return s
