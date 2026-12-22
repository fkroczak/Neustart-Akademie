class_name KundenMailDns
extends RefCounted
## Öffentliche DNS-Zone der zweiten Maildomäne berg-partner.de beim fiktiven Registrar „Domainhafen“ (Auftrag 4.33):
## Einträge (A, MX, TXT, CNAME) mit TTL, die Einträge, die Wolke 365 für die Domäne verlangt (`SOLL`), Integritätsprüfung
## wie im Admin Center (`pruefen()`), Zustellweg von extern (`mx_effektiv()`: externe Resolver behalten die alte Antwort
## bis die TTL abgelaufen ist) und SPF-Auswertung beim Empfänger (`spf_ergebnis()`: kein, pass, fail, permerror bei zwei
## SPF-Einträgen). Änderungen melden sich über den Fall-Hook `maildns_geaendert(art, eintrag)`. Keine Koordinaten.

const DOMAIN := "berg-partner.de"
const MX_WOLKE := "berg-partner-de.mail.wolke365.de"
const MX_ALT := "mx01.altmail-hosting.de"
const SPF_WOLKE := "v=spf1 include:spf.wolke365.de -all"
const SPF_ALT := "v=spf1 include:spf.altmail-hosting.de ~all"
const VERIFIZIERUNG := "MS=wl58213907"
const AUTODISCOVER := "autodiscover.wolke365.de"
const WEB_IP := "85.13.150.22"
const TYPEN := ["A", "MX", "TXT", "CNAME"]
## Einträge, die Wolke 365 für Mail verlangt: Typ, Name, Wert, Priorität
const SOLL := [
	{"typ": "MX", "name": "@", "wert": MX_WOLKE, "prio": 0},
	{"typ": "TXT", "name": "@", "wert": SPF_WOLKE, "prio": 0},
	{"typ": "CNAME", "name": "autodiscover", "wert": AUTODISCOVER, "prio": 0},
]

var eintraege: Array = []        ## [{typ, name, wert, prio, ttl}]
var mx_alt_ziel := MX_ALT        ## Antwort, die externe Resolver bis zum Ablauf der TTL noch kennen
var mx_geaendert_um := -100000.0 ## Spielzeit der letzten MX-Änderung
var mx_ttl := 300


static func neu() -> KundenMailDns:
	var z := KundenMailDns.new()
	z.eintraege = [
		{"typ": "A", "name": "@", "wert": WEB_IP, "prio": 0, "ttl": 3600},
		{"typ": "A", "name": "www", "wert": WEB_IP, "prio": 0, "ttl": 3600},
		{"typ": "MX", "name": "@", "wert": MX_ALT, "prio": 10, "ttl": 300},
		{"typ": "TXT", "name": "@", "wert": VERIFIZIERUNG, "prio": 0, "ttl": 3600},
		{"typ": "TXT", "name": "@", "wert": SPF_ALT, "prio": 0, "ttl": 3600},
	]
	return z


static func _zeit() -> float:
	return Game.fall.game_time if Game.fall else 0.0


## Ziel des MX mit der kleinsten Priorität (so stellt ein sendender Server zu).
func mx_aktuell() -> String:
	var best := ""
	var p := 1 << 30
	for e in eintraege:
		if e["typ"] == "MX" and int(e["prio"]) < p:
			p = int(e["prio"])
			best = e["wert"]
	return best


## Zustellziel aus Sicht eines externen Absenders: alte Antwort bis zum Ablauf der TTL.
func mx_effektiv() -> String:
	if _zeit() - mx_geaendert_um < mx_ttl:
		return mx_alt_ziel
	return mx_aktuell()


func mx_rest() -> int:
	return maxi(0, int(ceil(mx_ttl - (_zeit() - mx_geaendert_um))))


func spf_eintraege() -> Array:
	return eintraege.filter(func(e): return e["typ"] == "TXT" and str(e["wert"]).begins_with("v=spf1"))


## SPF-Prüfung beim Empfänger für eine Mail aus Wolke 365.
func spf_ergebnis() -> String:
	var l := spf_eintraege()
	if l.is_empty():
		return "none"
	if l.size() > 1:
		return "permerror"
	return "pass" if "include:spf.wolke365.de" in str(l[0]["wert"]) else "fail"


func verifiziert() -> bool:
	return eintraege.any(func(e): return e["typ"] == "TXT" and e["wert"] == VERIFIZIERUNG)


func website_ok() -> bool:
	return eintraege.any(func(e): return e["typ"] == "A" and e["name"] == "@" and e["wert"] == WEB_IP) \
		and eintraege.any(func(e): return e["typ"] == "A" and e["name"] == "www" and e["wert"] == WEB_IP)


## Integritätsprüfung wie im Admin Center: je Soll-Eintrag [Typ, Name, Wert, Status].
func pruefen() -> Array:
	var l: Array = []
	for s in SOLL:
		var st := "Fehlt"
		match s["typ"]:
			"MX":
				var mx: Array = eintraege.filter(func(e): return e["typ"] == "MX")
				if mx.any(func(e): return e["wert"] == MX_WOLKE):
					st = "OK" if mx.size() == 1 else "Zusätzlicher MX-Eintrag: %s" % ", ".join(mx.filter(func(e): return e["wert"] != MX_WOLKE).map(func(e): return e["wert"]))
				elif not mx.is_empty():
					st = "Falscher Wert: %s" % mx_aktuell()
			"TXT":
				match spf_ergebnis():
					"pass":
						st = "OK"
					"permerror":
						st = "Mehrere SPF-Einträge (nur einer erlaubt)"
					"fail":
						st = "SPF ohne include:spf.wolke365.de"
			"CNAME":
				for e in eintraege:
					if e["typ"] == "CNAME" and e["name"] == "autodiscover":
						st = "OK" if e["wert"] == AUTODISCOVER else "Falscher Wert: %s" % e["wert"]
		l.append([s["typ"], s["name"], s["wert"], st])
	return l


func alles_ok() -> bool:
	return pruefen().all(func(z): return z[3] == "OK")


## vorher = Zielangabe der Zone vor der Änderung, effektiv = was externe Resolver bis dahin kannten.
func _mx_merken(vorher: String, effektiv: String) -> void:
	if mx_aktuell() != vorher:
		mx_alt_ziel = effektiv
		mx_geaendert_um = _zeit()


func hinzufuegen(typ: String, name: String, wert: String, prio: int) -> String:
	name = name.strip_edges().to_lower()
	wert = wert.strip_edges()
	if name == "" or name == DOMAIN:
		name = "@"
	if wert == "":
		return "Bitte einen Wert eingeben."
	if typ == "CNAME" and name == "@":
		return "Ein CNAME ist auf der Domänenspitze (@) nicht erlaubt."
	if typ == "CNAME" and eintraege.any(func(e): return e["name"] == name):
		return "Für „%s“ gibt es schon einen Eintrag: Ein CNAME darf nicht neben anderen Einträgen stehen." % name
	var vorher := mx_aktuell()
	var eff := mx_effektiv()
	eintraege.append({"typ": typ, "name": name, "wert": wert, "prio": prio if typ == "MX" else 0, "ttl": 300 if typ == "MX" else 3600})
	_mx_merken(vorher, eff)
	_melden("Hinzugefügt", eintraege[-1])
	Game.add_time(40)
	return ""


func aendern(i: int, wert: String, prio: int) -> void:
	if i < 0 or i >= eintraege.size():
		return
	var vorher := mx_aktuell()
	var eff := mx_effektiv()
	eintraege[i]["wert"] = wert.strip_edges()
	if eintraege[i]["typ"] == "MX":
		eintraege[i]["prio"] = prio
	_mx_merken(vorher, eff)
	_melden("Geändert", eintraege[i])
	Game.add_time(30)


func loeschen(i: int) -> void:
	if i < 0 or i >= eintraege.size():
		return
	var vorher := mx_aktuell()
	var eff := mx_effektiv()
	var e: Dictionary = eintraege[i]
	eintraege.remove_at(i)
	_mx_merken(vorher, eff)
	_melden("Gelöscht", e)
	Game.add_time(15)


func _melden(art: String, e: Dictionary) -> void:
	if Game.fall:
		Game.fall.log_event("Domainhafen DNS %s: %s %s %s" % [art.to_lower(), e["typ"], e["name"], e["wert"]])
		if Game.fall.has_method("maildns_geaendert"):
			Game.fall.maildns_geaendert(art, e)


## nslookup -type=X DOMAIN [server] wie unter Windows; `autoritativ` = beim Registrar-Nameserver gefragt.
func nslookup(typ: String, name: String, autoritativ: bool) -> String:
	typ = typ.to_upper()
	var n := name.to_lower().trim_suffix(".")
	var kurz := "@" if n == DOMAIN else n.trim_suffix("." + DOMAIN)
	var t := "Server:  %s\nAddress:  %s\n\n" % (["ns1.domainhafen.de", "212.53.80.10"] if autoritativ else ["dns.google", "8.8.8.8"])
	if not autoritativ:
		t += "Nicht autorisierende Antwort:\n"
	var treffer: Array = []
	if typ == "MX" and kurz == "@" and not autoritativ and mx_rest() > 0:
		treffer = [{"typ": "MX", "name": "@", "wert": mx_alt_ziel, "prio": 10}]
	else:
		treffer = eintraege.filter(func(e): return e["typ"] == typ and e["name"] == kurz)
	if treffer.is_empty():
		return t + "*** Für %s sind keine %s-Einträge verfügbar." % [n, typ]
	for e in treffer:
		match typ:
			"MX":
				t += "%s\tMX preference = %d, mail exchanger = %s\n" % [n, int(e["prio"]), e["wert"]]
			"TXT":
				t += "%s\ttext =\n\n\t\"%s\"\n" % [n, e["wert"]]
			"CNAME":
				t += "%s\tcanonical name = %s\n" % [n, e["wert"]]
			_:
				t += "Name:    %s\nAddress:  %s\n" % [n, e["wert"]]
	return t
