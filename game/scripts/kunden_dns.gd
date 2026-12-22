class_name KundenDNS
extends RefCounted
## DNS der Kundendomäne (Kapitel 4): Forward-Lookupzone kanzlei-berg.local auf dem Domänencontroller SRV-DC01
## mit Host- (A) und Aliaseinträgen (CNAME), eingeschaltete Rechner je IP und der DNS-Auflösungscache des
## Admin-PCs. Wie unter Windows: nslookup fragt den Server direkt, ping und Programme nutzen den Cache
## (Gültigkeitsdauer TTL 3600 s), ipconfig /flushdns leert ihn. Keine Geometrie.

const ZONE := "kanzlei-berg.local"
const TTL := 3600

## Einträge der Zone: {name, typ ("A", "CNAME", "NS", "SOA"), daten, statisch}
var eintraege: Array = []
## Eingeschaltete Rechner im Kundennetz: IP -> Hostname
var online := {
	"192.168.50.10": "SRV-DC01",
	"192.168.50.21": "SRV-APP01",
	"192.168.50.30": "NAS01",
	"192.168.50.40": "DRUCKER-EG",
}
## Cache des Admin-PCs: FQDN -> [IP, gültig bis Spielzeit]
var cache := {}


static func neu() -> KundenDNS:
	var d := KundenDNS.new()
	d.eintraege = [
		{"name": "(identisch mit übergeordnetem Ordner)", "typ": "SOA", "daten": "[42], srv-dc01.%s., hostmaster.%s." % [ZONE, ZONE], "statisch": true},
		{"name": "(identisch mit übergeordnetem Ordner)", "typ": "NS", "daten": "srv-dc01.%s." % ZONE, "statisch": true},
		{"name": "srv-dc01", "typ": "A", "daten": "192.168.50.10", "statisch": true},
		{"name": "srv-app01", "typ": "A", "daten": "192.168.50.21", "statisch": false},
		{"name": "nas01", "typ": "A", "daten": "192.168.50.30", "statisch": true},
		{"name": "drucker-eg", "typ": "A", "daten": "192.168.50.40", "statisch": true},
		{"name": "intranet", "typ": "CNAME", "daten": "srv-app01.%s." % ZONE, "statisch": true},
	]
	return d


## Kurzname oder FQDN -> FQDN in Kleinbuchstaben ohne abschließenden Punkt.
static func fqdn(name: String) -> String:
	var n := name.strip_edges().to_lower().trim_suffix(".")
	if not "." in n:
		n += "." + ZONE
	return n


## Kurzname innerhalb der Zone ("" = nicht in der Zone).
static func kurzname(name: String) -> String:
	var n := fqdn(name)
	if n.ends_with("." + ZONE):
		return n.trim_suffix("." + ZONE)
	return ""


func finde(kurz: String) -> Variant:
	for e in eintraege:
		if e["name"] == kurz:
			return e
	return null


## Fragt den DNS-Server: [IP, Kette der Aliasnamen] oder [] (Name existiert nicht).
func abfrage(name: String) -> Array:
	var aliase: Array = []
	var n := fqdn(name)
	for i in 5:   # CNAME-Ketten auflösen
		var e = finde(kurzname(n))
		if e == null:
			return []
		if e["typ"] == "A":
			return [e["daten"], aliase, n]
		if e["typ"] != "CNAME":
			return []
		aliase.append(n)
		n = fqdn(e["daten"])
	return []


## Auflösung wie ping/Browser: erst der Cache, dann der Server (Ergebnis kommt in den Cache).
func aufloesen(name: String) -> String:
	var n := fqdn(name)
	var jetzt := _jetzt()
	if cache.has(n) and cache[n][1] > jetzt:
		return cache[n][0]
	var r := abfrage(n)
	if r.is_empty():
		return ""
	cache[n] = [r[0], jetzt + TTL]
	return r[0]


func cache_leeren() -> void:
	cache.clear()


func ist_online(ip: String) -> bool:
	return online.has(ip)


static func _jetzt() -> float:
	return Game.fall.game_time if Game.fall else 0.0


## Ausgabe von nslookup (fragt den Server, nicht den Cache).
func nslookup(name: String) -> String:
	var t := "Server:  srv-dc01.%s\nAddress:  192.168.50.10\n\n" % ZONE
	var n := fqdn(name)
	if name.is_valid_ip_address():
		for e in eintraege:
			if e["typ"] == "A" and e["daten"] == name:
				return t + "Name:    %s.%s\nAddress:  %s" % [e["name"], ZONE, name]
		return t + "*** %s wurde von srv-dc01.%s nicht gefunden: Non-existent domain" % [name, ZONE]
	var r := abfrage(n)
	if r.is_empty():
		return t + "*** %s wurde von srv-dc01.%s nicht gefunden: Non-existent domain" % [n, ZONE]
	t += "Name:    %s\nAddress:  %s" % [r[2], r[0]]
	if not r[1].is_empty():
		t += "\nAliases:  %s" % "\n          ".join(r[1])
	return t


## ipconfig /displaydns
func displaydns() -> String:
	var t := "\nFenster-OS-IP-Konfiguration\n"
	var jetzt := _jetzt()
	for n in cache:
		if cache[n][1] <= jetzt:
			continue
		t += "\n    %s\n    ----------------------------------------\n" % n
		t += "    Eintragsname . . . . . : %s\n    Eintragstyp. . . . . . : 1\n    Gültigkeitsdauer . . . : %d\n" % [n, int(cache[n][1] - jetzt)]
		t += "    Datenlänge . . . . . . : 4\n    Abschnitt. . . . . . . : Antwort\n    (Host-)A-Eintrag . . . : %s\n" % cache[n][0]
	return t


# ---------------------------------------------------------------- Änderungen (DNS-Manager)

func setzen(kurz: String, typ: String, daten: String) -> String:
	kurz = kurz.strip_edges().to_lower()
	if kurz == "" or " " in kurz:
		return "Der Name ist ungültig."
	if typ == "A" and not daten.strip_edges().is_valid_ip_address():
		return "Die IP-Adresse ist ungültig."
	if typ == "CNAME":
		daten = fqdn(daten) + "."
		if abfrage(daten).is_empty():
			return "Der Zielhost %s ist in der Zone nicht vorhanden." % daten
	var e = finde(kurz)
	var art := "geändert"
	if e == null:
		e = {"name": kurz, "typ": typ, "daten": "", "statisch": true}
		eintraege.append(e)
		art = "angelegt"
	elif e["typ"] != typ:
		return "Für „%s“ gibt es bereits einen Eintrag vom Typ %s. Diesen zuerst löschen." % [kurz, e["typ"]]
	e["daten"] = daten.strip_edges()
	Game.add_time(Peripherie.eingabe_zeit(30))
	_melden("Eintrag " + art, kurz, "%s %s" % [typ, e["daten"]])
	return ""


func loeschen(kurz: String) -> void:
	var e = finde(kurz)
	if e == null or e["typ"] in ["SOA", "NS"]:
		return
	eintraege.erase(e)
	Game.add_time(10)
	_melden("Eintrag gelöscht", kurz, "%s %s" % [e["typ"], e["daten"]])


func _melden(art: String, kurz: String, detail: String) -> void:
	if Game.fall:
		Game.fall.log_event("DNS: %s %s – %s" % [art, kurz, detail])
		if Game.fall.has_method("dns_geaendert"):
			Game.fall.dns_geaendert(art, kurz, detail)
