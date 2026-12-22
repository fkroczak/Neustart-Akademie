class_name Fall45
extends FallAdmin
## Auftrag 4.5: „Intranet nicht erreichbar“ – In der Kanzlei Berg wurde am Wochenende der Intranet-Server
## SRV-APP01 auf neue Hardware umgezogen (neue Adresse 192.168.50.21, dynamisch im DNS registriert). Der von
## Hand angelegte Host-Eintrag „intranet“ zeigt noch auf die alte 192.168.50.20; die alte Kiste ist aus.
## Methode: nslookup/ping mit Namen und IP trennen Namensauflösung und Erreichbarkeit, DNS-Manager zeigt den
## veralteten statischen Eintrag. Lösung: intranet als Alias (CNAME) auf srv-app01 oder A auf .21, Cache leeren
## (ipconfig /flushdns), ping intranet testen, Kundin: PCs neu starten oder bis zu 1 h warten (TTL).
## Falle: hosts-Datei auf allen PCs. Fehlerkatalog: adm-dns-alt. Keine Koordinaten.

const ALT := "192.168.50.20"
const NEU := "192.168.50.21"

const FRAGEN_45 := [
	{"id": "was", "frage": "Was passiert, wenn Sie das Intranet aufrufen?",
		"antwort": "Die Seite lädt ewig, dann kommt „Die Website ist nicht erreichbar“. Seit Montag früh, bei allen.",
		"notiz": "Intranet bei allen Arbeitsplätzen nicht erreichbar, seit Montag – kein Einzelplatzproblem."},
	{"id": "seit", "frage": "Hat sich am Wochenende etwas geändert?",
		"antwort": "Herr Aydin hat den alten Intranet-Server gegen einen neuen getauscht. Der heißt wieder SRV-APP01.",
		"notiz": "Serverumzug am Wochenende: SRV-APP01 auf neuer Hardware (neue IP-Adresse möglich)."},
	{"id": "rest", "frage": "Gehen Laufwerke, Drucker und E-Mail?",
		"antwort": "Ja, das geht alles ganz normal.",
		"notiz": "Netzwerk und Anmeldung funktionieren, nur das Intranet nicht."},
	# Fangfrage
	{"id": "hosts", "falle": true, "frage": "Ich trage die Adresse einfach auf jedem PC in die hosts-Datei ein, okay?",
		"antwort": "Auf allen zwölf PCs? Und beim nächsten Umzug wieder?",
		"notiz": "Falle: Namen gehören zentral ins DNS. hosts-Einträge auf Clients veralten unbemerkt und überstimmen das DNS."},
]

const ZEILEN_45 := [
	{"id": "fa", "text": "Anfrage: Intranet (intranet.kanzlei-berg.local) seit dem Serverumzug bei allen nicht erreichbar"},
	{"id": "befund", "text": "Befund: DNS-Eintrag intranet zeigt auf die alte Adresse 192.168.50.20, SRV-APP01 hat jetzt 192.168.50.21"},
	{"id": "hosts", "text": "hosts-Datei auf allen Arbeitsplätzen ergänzt"},
	{"id": "neustart", "text": "Intranet-Server SRV-APP01 neu gestartet"},
	{"id": "inst", "text": "DNS-Eintrag intranet auf SRV-APP01 (192.168.50.21) korrigiert"},
	{"id": "test1", "text": "Test: DNS-Cache geleert, ping intranet antwortet von 192.168.50.21"},
	{"id": "kunde", "text": "Kundin informiert: PCs neu starten (oder ipconfig /flushdns), sonst gilt der alte Eintrag bis zu 1 Stunde"},
]

var befund_ns := false      ## nslookup intranet vor der Korrektur: alte Adresse gesehen
var server_ok := false      ## SRV-APP01 bzw. 192.168.50.21 antwortet (Server läuft)
var nachher := false        ## ping intranet nach der Korrektur erfolgreich
var geleert := false
var falsch_geloescht := false


func _init() -> void:
	last_line = "Hallo, Berg hier von der Kanzlei. Unser Intranet geht seit Montag nicht mehr – bei niemandem."


func auftrag_id() -> String:
	return "4.5"


func titel() -> String:
	return "Auftrag 4.5: „Intranet nicht erreichbar“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_45


func ticket_zeilen() -> Array:
	return ZEILEN_45


func ticket_nr() -> String:
	return "#20261222-45"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei Berg. Seit dem Serverumzug geht das Intranet nicht.", "farbe": Color(0.3, 0.4, 0.55)}


func domaene_bauen() -> Kundendomaene:
	ad_geoeffnet_flag = true   # kein dsa.msc nötig: Ziele kommen aus admin_ziel()
	var d := Kundendomaene.neu()
	var e = d.dns.finde("intranet")
	e["typ"] = "A"
	e["daten"] = ALT
	return d


func dns_geoeffnet() -> void:
	log_event("DNS-Manager geöffnet (SRV-DC01)")


func _ursache_bekannt() -> bool:
	return befund_ns or _behoben()


func _intranet_ip() -> String:
	var r := domaene.dns.abfrage("intranet")
	return r[0] if not r.is_empty() else ""


func _behoben() -> bool:
	return _intranet_ip() == NEU and domaene.dns.finde("srv-app01") != null


func nslookup_ausgefuehrt(name: String, ausgabe: String) -> void:
	if KundenDNS.kurzname(name) == "intranet" and ALT in ausgabe and not befund_ns:
		befund_ns = true
		log_event("nslookup intranet: 192.168.50.20 (alte Adresse)")


func kunde_ping(ziel: String, ip: String, erreichbar: bool) -> void:
	if ip == NEU and erreichbar:
		server_ok = true
	if KundenDNS.kurzname(ziel) == "intranet" and erreichbar and _behoben():
		if not nachher:
			log_event("ping intranet: Antwort von %s" % ip)
		nachher = true


func dns_geleert() -> void:
	geleert = true


func dns_geaendert(art: String, kurz: String, _detail: String) -> void:
	nachher = false
	if art == "Eintrag gelöscht" and kurz in ["srv-app01", "srv-dc01"]:
		falsch_geloescht = true
		malus.append([-15, "Falschen DNS-Eintrag gelöscht: %s." % kurz])


func informieren_text() -> String:
	return "Hinweis: PCs neu starten, alter Eintrag gilt sonst bis zu 1 Stunde"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Neu starten oder kurz warten – gut, sage ich allen. Vielen Dank!"
	log_event("Frau Berg informiert (DNS-Cache, TTL 1 Stunde)")
	talk_customer()


func admin_ziel() -> String:
	if not befund_ns and not _behoben():
		return "Namensauflösung prüfen: cmd > nslookup intranet, ping srv-app01."
	if not _behoben():
		return "DNS-Eintrag korrigieren: Win+R > dnsmgmt.msc > kanzlei-berg.local > intranet."
	if not nachher:
		return "Testen: ipconfig /flushdns, dann ping intranet."
	return "Ticket [N], Hinweis an Frau Berg, Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_ns and not _behoben():
		return "Trenne Name und Erreichbarkeit: Welche Adresse liefert „nslookup intranet“? Antwortet der Server unter seinem eigenen Namen srv-app01?"
	if not _behoben():
		return "intranet zeigt auf die alte Adresse. Im DNS-Manager den Eintrag korrigieren – am saubersten als Alias (CNAME) auf srv-app01."
	if not nachher:
		return "ping nutzt den DNS-Cache des PCs. „ipconfig /flushdns“ leert ihn, dann „ping intranet“."
	return "Die Arbeitsplätze haben den alten Eintrag noch bis zu einer Stunde im Cache. Sag das der Kundin."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_ns
		"inst":
			return _behoben()
		"test1":
			return nachher and geleert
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
	var silver: bool = bronze and not falsch_geloescht and nachher and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and befund_ns and server_ok and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "intranet zeigt auf SRV-APP01 (192.168.50.21)"],
		[not falsch_geloescht, "Keine anderen DNS-Einträge beschädigt"],
		[nachher, "Funktionstest: ping intranet erfolgreich"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[befund_ns and server_ok and doc.get("befund", false), "Sonderleistung: Ursache mit nslookup und ping belegt und dokumentiert"],
		[informed, "Kundin informiert (Cache, bis zu 1 Stunde)"],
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
	var s := "Fragen: seit wann, was hat sich geändert (Serverumzug), was geht noch. Keine hosts-Einträge auf Clients. "
	s += "Admin-PC, cmd: „nslookup intranet“ liefert 192.168.50.20, „ping intranet“ läuft ins Leere, „ping srv-app01“ antwortet von 192.168.50.21: Der Server läuft, nur der Name zeigt falsch. "
	s += "dnsmgmt.msc: Eintrag intranet (statisch, A 192.168.50.20) löschen und als Alias (CNAME) auf srv-app01.kanzlei-berg.local neu anlegen – dann zieht er beim nächsten Umzug mit. "
	s += "„ipconfig /flushdns“, „ping intranet“: Antwort von 192.168.50.21. Ticket, Kundin: PCs neu starten, sonst gilt der alte Eintrag bis zum Ablauf der TTL (1 Stunde)."
	return s
