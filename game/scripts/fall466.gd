class_name Fall466
extends FallAdmin
## Auftrag 4.66: „Fernwartung landet jedes zweite Mal am falschen PC“ – In der Zone kanzlei-berg.local auf SRV-DC01
## stehen für EMPFANG-01 zwei A-Einträge: der dynamische des neuen Empfangs-PCs (192.168.50.131) und ein statischer,
## den jemand für den alten PC von Hand angelegt hat (192.168.50.123, ohne Zeitstempel). Die .123 hat heute BUCH-03
## (Frau Hahn) per DHCP. Der DNS-Server liefert beide Adressen abwechselnd (Round Robin). Methode am Admin-PC (cmd):
## `nslookup empfang-01` (zwei Adressen), `ping -a 192.168.50.123` (BUCH-03), `powershell Get-DnsServerResourceRecord
## -ComputerName SRV-DC01 -ZoneName kanzlei-berg.local -Name empfang-01` (Timestamp leer = statisch),
## `Remove-DnsServerResourceRecord … -RRType A -Name empfang-01 -RecordData 192.168.50.123 -Force`,
## `ipconfig /flushdns`, Fernwartung dreimal (Gespräch). Gold: Alterung und Aufräumen einschalten
## (`Set-DnsServerZoneAging -Aging $true`, `Set-DnsServerScavenging -ScavengingState $true`). Ohne -RecordData
## verschwindet auch der dynamische Eintrag (Frau Lorenz muss `ipconfig /registerdns`); ein neuer statischer Eintrag
## für die .131 = Bronze. Fangfrage: Empfangs-PC fest auf .123. Fehlerbild: adm-dns-veraltet.

const ALT := "192.168.50.123"
const NEU := "192.168.50.131"
const ZONE := "kanzlei-berg.local"

const FRAGEN_466 := [
	{"id": "was", "frage": "Was passiert genau bei der Fernwartung?",
		"antwort": "Ihr Kollege verbindet sich mit EMPFANG-01 – und jedes zweite Mal fragt plötzlich Frau Hahn aus der Buchhaltung, wer da auf ihren Bildschirm will.",
		"notiz": "Fernwartung auf EMPFANG-01 landet abwechselnd bei BUCH-03 (Frau Hahn)."},
	{"id": "seit", "frage": "Hat sich am Empfang etwas geändert?",
		"antwort": "Im Sommer kam ein neuer Empfangs-PC. Der alte hatte eine feste Adresse, die hat damals jemand von Hand eingetragen. Der neue holt sich alles automatisch.",
		"notiz": "Alter Empfangs-PC hatte feste IP und einen von Hand angelegten DNS-Eintrag – neuer PC per DHCP."},
	{"id": "andere", "frage": "Betrifft das noch andere Rechner?",
		"antwort": "Nicht dass ich wüsste. Die Buchhaltung selbst erreichen Sie ja auch ganz normal.",
		"notiz": "Nur EMPFANG-01 betroffen."},
	# Fangfrage
	{"id": "fest", "falle": true, "frage": "Ich gebe dem Empfangs-PC einfach wieder fest die alte Adresse.",
		"antwort": "Die .123? Hat die nicht inzwischen der PC von Frau Hahn? Dann streiten die sich doch.",
		"notiz": "Falle: feste Adresse, die per DHCP schon vergeben ist."},
]

const ZEILEN_466 := [
	{"id": "fa", "text": "Anfrage: Fernwartung auf EMPFANG-01 landet abwechselnd bei BUCH-03"},
	{"id": "befund", "text": "Befund: zwei A-Einträge für empfang-01, statischer Alteintrag 192.168.50.123 (heute BUCH-03)"},
	{"id": "fest", "text": "EMPFANG-01 fest auf 192.168.50.123 gestellt"},
	{"id": "inst", "text": "Statischen A-Eintrag 192.168.50.123 auf SRV-DC01 gelöscht, dynamischer Eintrag .131 bleibt"},
	{"id": "alterung", "text": "Alterung und Aufräumen veralteter Einträge für die Zone eingeschaltet"},
	{"id": "test1", "text": "Test: DNS-Cache geleert, Fernwartung dreimal auf EMPFANG-01 erfolgreich"},
	{"id": "kunde", "text": "Herr Brückner informiert: von Hand angelegte DNS-Einträge beim Gerätetausch entfernen"},
]

var alt_da := true
var dyn_da := true
var statisch_neu := false
var cache_alt := true
var aging := false
var scavenging := false
var befund_ns := false
var befund_ptr := false
var befund_rr := false
var _rr := 0
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Wenn Ihr Kollege per Fernwartung auf den Empfangs-PC will, landet er jedes zweite Mal bei Frau Hahn in der Buchhaltung."


func auftrag_id() -> String:
	return "4.66"


func titel() -> String:
	return "Auftrag 4.66: „Fernwartung landet jedes zweite Mal am falschen PC“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_466


func ticket_zeilen() -> Array:
	return ZEILEN_466


func ticket_nr() -> String:
	return "#20261224-466"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func domaene_bauen() -> Kundendomaene:
	return Kundendomaene.neu()


## Adressen, die SRV-DC01 für empfang-01 liefert (Reihenfolge rotiert).
func _adressen() -> Array:
	var r: Array = []
	if dyn_da or statisch_neu:
		r.append(NEU)
	if alt_da:
		r.append(ALT)
	if r.size() == 2 and _rr % 2 == 1:
		r.reverse()
	return r


func _alterung() -> bool:
	return aging and scavenging


func _behoben() -> bool:
	return not alt_da and dyn_da and not statisch_neu


func dns_geleert() -> void:
	if cache_alt:
		cache_alt = false
		log_event("ipconfig /flushdns: alter Eintrag aus dem Cache des Admin-PCs")
	test_ok = false


func _nslookup(name: String) -> String:
	Game.add_time(6, "netz")
	var t := "Server:  srv-dc01.%s\nAddress:  192.168.50.10\n\n" % ZONE
	if name.is_valid_ip_address():
		if name == ALT:
			if not befund_ptr:
				befund_ptr = true
				log_event("nslookup 192.168.50.123: buch-03")
			return t + "Name:    buch-03.%s\nAddress:  %s" % [ZONE, ALT]
		if name == NEU:
			return t + "Name:    empfang-01.%s\nAddress:  %s" % [ZONE, NEU]
		return t + "*** srv-dc01.%s wurde %s nicht gefunden: Non-existent domain" % [ZONE, name]
	var a := _adressen()
	_rr += 1
	if a.is_empty():
		return t + "*** srv-dc01.%s wurde empfang-01.%s nicht gefunden: Non-existent domain" % [ZONE, ZONE]
	if a.size() == 2 and not befund_ns:
		befund_ns = true
		log_event("nslookup empfang-01: zwei Adressen (.131 und .123)")
	if a.size() == 1:
		return t + "Name:    empfang-01.%s\nAddress:  %s" % [ZONE, a[0]]
	return t + "Name:    empfang-01.%s\nAddresses:  %s\n          %s" % [ZONE, a[0], a[1]]


func _rr_tabelle() -> String:
	var t := "\nHostName      RecordType Type  Timestamp            TimeToLive  RecordData\n--------      ---------- ----  ---------            ----------  ----------"
	if alt_da:
		t += "\nempfang-01    A          1                          01:00:00    %s" % ALT
	if statisch_neu:
		t += "\nempfang-01    A          1                          01:00:00    %s" % NEU
	elif dyn_da:
		t += "\nempfang-01    A          1     24.12.2026 08:00:00  00:20:00    %s" % NEU
	return t


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	var p := prog.to_lower()
	if p == "nslookup" and not args.is_empty():
		var n := str(args[0]).to_lower()
		if n.begins_with("empfang-01") or n == ALT or n == NEU:
			return _nslookup(n.get_slice(".", 0) if not n.is_valid_ip_address() else n)
		return null
	if p == "ping" and ("empfang-01" in al or ALT in al):
		Game.add_time(5, "netz")
		var ip: String
		var name: String
		if ALT in al:
			ip = ALT
			name = "BUCH-03.%s" % ZONE if "-a" in al else ALT
			if "-a" in al and not befund_ptr:
				befund_ptr = true
				log_event("ping -a 192.168.50.123: BUCH-03")
		else:
			var a := _adressen()
			_rr += 1
			if a.is_empty() and not cache_alt:
				return "Ping-Anforderung konnte Host \"empfang-01\" nicht finden. Überprüfen Sie den Namen, und versuchen Sie es erneut."
			if alt_da or cache_alt:
				ip = ALT if _rr % 2 == 0 else NEU
			else:
				ip = str(a[0])
			name = "empfang-01.%s" % ZONE
		var t := "\nPing wird ausgeführt für %s [%s] mit 32 Bytes Daten:\n" % [name, ip] if name != ip else "\nPing wird ausgeführt für %s mit 32 Bytes Daten:\n" % ip
		for i in 4:
			t += "Antwort von %s: Bytes=32 Zeit<1ms TTL=128\n" % ip
		return t + "\nPing-Statistik für %s:\n    Pakete: Gesendet = 4, Empfangen = 4, Verloren = 0 (0%% Verlust)" % ip
	if p != "powershell":
		return null
	if not ("dnsserverresourcerecord" in al or "dnsserverzoneaging" in al or "dnsserverscavenging" in al):
		return null
	if not "-computername srv-dc01" in al:
		return "%s : Der DNS-Server läuft auf SRV-DC01: -ComputerName SRV-DC01 angeben." % args[0]
	Game.add_time(8, "netz")
	if al.begins_with("get-dnsserverresourcerecord"):
		if not "-name empfang-01" in al:
			return "Get-DnsServerResourceRecord : Für den Überblick bitte -Name empfang-01 angeben (die Zone hat 214 Einträge)."
		if alt_da and not befund_rr:
			befund_rr = true
			log_event("Get-DnsServerResourceRecord empfang-01: statischer Eintrag .123 ohne Zeitstempel")
		return _rr_tabelle()
	if al.begins_with("remove-dnsserverresourcerecord"):
		if not "-name empfang-01" in al:
			return "Remove-DnsServerResourceRecord : Kein passender Eintrag gefunden."
		if not "-force" in al:
			return "Bestätigung erforderlich: Der Eintrag wird endgültig gelöscht. Mit -Force ohne Rückfrage ausführen."
		if "-recorddata" in al:
			if ALT in al and alt_da:
				alt_da = false
				test_ok = false
				log_event("Remove-DnsServerResourceRecord empfang-01 A 192.168.50.123")
				return ""
			if NEU in al:
				dyn_da = false
				statisch_neu = false
				test_ok = false
				log_event("Remove-DnsServerResourceRecord empfang-01 A 192.168.50.131 (aktueller Eintrag)")
				return ""
			return "Remove-DnsServerResourceRecord : Kein Eintrag mit diesen Daten gefunden."
		alt_da = false
		dyn_da = false
		statisch_neu = false
		test_ok = false
		log_event("Remove-DnsServerResourceRecord empfang-01 ohne -RecordData: beide A-Einträge gelöscht")
		return ""
	if al.begins_with("add-dnsserverresourcerecord"):
		if "empfang-01" in al and NEU in al:
			statisch_neu = true
			dyn_da = false
			test_ok = false
			log_event("Add-DnsServerResourceRecordA empfang-01 192.168.50.131 (statisch)")
			return ""
		return "Add-DnsServerResourceRecordA : Für diesen Auftrag nicht nötig."
	if al.begins_with("set-dnsserverzoneaging"):
		if "-aging $true" in al or "-aging:$true" in al:
			aging = true
			log_event("Set-DnsServerZoneAging kanzlei-berg.local -Aging $true")
		return ""
	if al.begins_with("get-dnsserverzoneaging"):
		return "\nZoneName             : %s\nAgingEnabled         : %s\nNoRefreshInterval    : 7.00:00:00\nRefreshInterval      : 7.00:00:00" % [ZONE, "True" if aging else "False"]
	if al.begins_with("set-dnsserverscavenging"):
		if "-scavengingstate $true" in al or "-scavengingstate:$true" in al:
			scavenging = true
			log_event("Set-DnsServerScavenging -ScavengingState $true")
		return ""
	if al.begins_with("get-dnsserverscavenging"):
		return "\nNoRefreshInterval  : 7.00:00:00\nRefreshInterval    : 7.00:00:00\nScavengingInterval : %s\nScavengingState    : %s" % ["7.00:00:00" if scavenging else "00:00:00", "True" if scavenging else "False"]
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Fernwartung dreimal auf EMPFANG-01 verbinden (Frau Lorenz bestätigt)", fernwartung])
	if not dyn_da and not statisch_neu:
		opts.append(["Frau Lorenz am Empfang „ipconfig /registerdns“ eingeben lassen", registrieren])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func fernwartung() -> void:
	Game.add_time(90, "netz")
	var treffer := 0
	var falsch := 0
	var a := _adressen()
	if alt_da or cache_alt:
		treffer = 2
		falsch = 1
	elif not a.is_empty():
		treffer = 3
	if treffer == 3:
		last_line = "Frau Lorenz: „Dreimal die Anfrage bei mir am Empfang – und Frau Hahn hat Ruhe.“"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Fernwartung dreimal auf EMPFANG-01 erfolgreich")
	elif treffer + falsch == 0:
		last_line = "Ihr Tool meldet: „empfang-01 konnte nicht gefunden werden“. Frau Lorenz sieht gar nichts."
	elif cache_alt and not alt_da:
		last_line = "Immer noch einmal bei Frau Hahn gelandet – Ihr Admin-PC hat sich die alte Adresse wohl gemerkt."
	else:
		last_line = "%d-mal am Empfang, %d-mal bei Frau Hahn. Sie hat schon wieder angerufen." % [treffer, falsch]
	log_event("Fernwartungstest: %d von 3 am Empfang" % treffer)
	talk_customer()


func registrieren() -> void:
	Game.add_time(60, "netz")
	dyn_da = true
	test_ok = false
	last_line = "Frau Lorenz: „Registrierung der DNS-Ressourceneinträge … wurde eingeleitet.“"
	log_event("EMPFANG-01: ipconfig /registerdns")
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (Handeinträge beim Gerätetausch entfernen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ein Eintrag von Hand, der nie abläuft – und Jahre später ruft man bei der Buchhaltung an. Das kommt auf die Checkliste für den Gerätetausch."
	log_event("Herr Brückner informiert (DNS-Handeinträge)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_rr and (befund_ptr or befund_ns)


func admin_ziel() -> String:
	if not befund_ns:
		return "cmd: nslookup empfang-01"
	if not befund_rr:
		return "cmd: powershell Get-DnsServerResourceRecord -ComputerName SRV-DC01 -ZoneName kanzlei-berg.local -Name empfang-01"
	if alt_da:
		return "Remove-DnsServerResourceRecord -ComputerName SRV-DC01 -ZoneName kanzlei-berg.local -RRType A -Name empfang-01 -RecordData 192.168.50.123 -Force"
	if not dyn_da and not statisch_neu:
		return "Dynamischen Eintrag neu registrieren lassen (Gespräch: ipconfig /registerdns)."
	if cache_alt:
		return "cmd: ipconfig /flushdns (Admin-PC kennt noch die alte Adresse)"
	if not test_ok:
		return "Fernwartung dreimal testen (Gespräch)."
	return "Dokumentieren [N], Herrn Brückner Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_rr:
		return "Abwechselnd richtig und falsch klingt nach zwei Adressen für einen Namen. Was liefert der DNS-Server?"
	if alt_da:
		return "Der Eintrag ohne Zeitstempel ist statisch – den räumt der Server nie selbst ab. Nur ihn löschen (-RecordData)."
	return "Alterung (Zone) und Aufräumen (Server) verhindern künftig veraltete dynamische Einträge."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_rr
		"fest":
			return false
		"inst":
			return _behoben()
		"alterung":
			return _alterung()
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
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false) and doc.get("test1", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = not alt_da and (dyn_da or statisch_neu)
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _alterung() and doc.get("alterung", false) and _ursache_bekannt() and doc.get("befund", false) and asked.has("seit") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "empfang-01 zeigt nur noch auf den Empfangs-PC"],
		[_behoben(), "Nur der statische Alteintrag gelöscht, dynamischer Eintrag bleibt (kein neuer Handeintrag)"],
		[test_ok, "Funktionstest: Cache geleert, Fernwartung dreimal am Empfang"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_alterung() and doc.get("alterung", false), "Sonderleistung: Alterung und Aufräumen eingeschaltet"],
		[_ursache_bekannt() and doc.get("befund", false), "Zwei Einträge und statischen Alteintrag belegt"],
		[asked.has("seit"), "Ursache erfragt (alter PC mit fester Adresse)"],
		[informed, "Herr Brückner informiert"],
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
	var s := "Fragen: was passiert (abwechselnd Frau Hahn), was hat sich geändert (alter PC mit fester Adresse, Eintrag von Hand). Keine feste Adresse vergeben. "
	s += "cmd: nslookup empfang-01 – zwei Adressen; ping -a 192.168.50.123 – BUCH-03; powershell Get-DnsServerResourceRecord -ComputerName SRV-DC01 -ZoneName kanzlei-berg.local -Name empfang-01 – .123 ohne Zeitstempel. "
	s += "Remove-DnsServerResourceRecord … -RRType A -Name empfang-01 -RecordData 192.168.50.123 -Force (ohne -RecordData ist auch der richtige weg), ipconfig /flushdns, Fernwartung dreimal. "
	s += "Gold: Set-DnsServerZoneAging -ComputerName SRV-DC01 -Name kanzlei-berg.local -Aging $true und Set-DnsServerScavenging -ComputerName SRV-DC01 -ScavengingState $true. Ticket, Herrn Brückner informieren."
	return s
