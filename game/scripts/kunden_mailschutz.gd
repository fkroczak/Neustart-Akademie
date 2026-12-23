class_name KundenMailschutz
extends RefCounted
## Mailschutz des Wolke-365-Mandanten (4.37): Quarantäne und Mandantenliste gesperrter Absender, aufgebaut wie
## die Sicherheitsportale echter Cloud-Mails. Nachrichten von gesperrten Absendern (Domäne oder Adresse) und
## erkannte Phishing-Mails landen in der Quarantäne; ein Administrator kann sie ansehen (Kopfzeilen mit SPF,
## DKIM, DMARC), freigeben oder löschen. `testmail(von)` zeigt, was mit einer neuen Mail dieses Absenders passiert.
## Hängt an `KundenWolke.mailschutz` (sonst null). Fall-Hooks `mailschutz_geaendert(art, detail)`,
## `kopfzeilen_gelesen(nr)`. Keine Koordinaten.

var nachrichten: Array = []   ## {nr, datum, von, an, betreff, grund, spf, dkim, ip, phish, status}
var gesperrt: Array = []      ## Domänen oder Adressen


## Nachricht für die Quarantäne anlegen.
func nachricht(datum: String, von: String, an: String, betreff: String, grund: String, spf: String, dkim: String, ip: String, phish: bool) -> void:
	nachrichten.append({"nr": nachrichten.size(), "datum": datum, "von": von, "an": an, "betreff": betreff,
		"grund": grund, "spf": spf, "dkim": dkim, "ip": ip, "phish": phish, "status": "Quarantäne"})


static func domaene(adresse: String) -> String:
	return adresse.get_slice("@", 1).to_lower() if "@" in adresse else adresse.to_lower()


## Passender Eintrag der Sperrliste für eine Adresse, sonst "".
func sperre_fuer(adresse: String) -> String:
	for g in gesperrt:
		var e: String = str(g).to_lower()
		if e == adresse.to_lower() or e == domaene(adresse):
			return g
	return ""


func kopfzeilen(nr: int) -> String:
	var n: Dictionary = nachrichten[nr]
	var d := domaene(n["von"])
	var dmarc := "pass" if n["spf"] == "pass" and n["dkim"] == "pass" else "fail"
	var t := "Return-Path: <%s>\nReceived: from mail.%s ([%s])\nFrom: %s\nTo: %s\nSubject: %s\n" % [n["von"], d, n["ip"], n["von"], n["an"], n["betreff"]]
	t += "Authentication-Results: spf=%s (sender IP is %s) smtp.mailfrom=%s; dkim=%s header.d=%s; dmarc=%s header.from=%s\n" % [n["spf"], n["ip"], d, n["dkim"], d, dmarc, d]
	t += "X-Quarantaene-Grund: %s" % n["grund"]
	Game.add_time(Peripherie.eingabe_zeit(30))
	if Game.fall and Game.fall.has_method("kopfzeilen_gelesen"):
		Game.fall.kopfzeilen_gelesen(nr)
	return t


func freigeben(nr: int) -> String:
	var n: Dictionary = nachrichten[nr]
	if n["status"] != "Quarantäne":
		return "Die Nachricht ist nicht mehr in Quarantäne (%s)." % n["status"]
	n["status"] = "Freigegeben"
	Game.add_time(Peripherie.eingabe_zeit(15))
	_melden("freigegeben", str(nr))
	return "Freigegeben: „%s“ wurde an %s zugestellt." % [n["betreff"], n["an"]]


func loeschen(nr: int) -> String:
	var n: Dictionary = nachrichten[nr]
	if n["status"] != "Quarantäne":
		return "Die Nachricht ist nicht mehr in Quarantäne (%s)." % n["status"]
	n["status"] = "Gelöscht"
	Game.add_time(Peripherie.eingabe_zeit(10))
	_melden("geloescht", str(nr))
	return "Gelöscht: „%s“." % n["betreff"]


func sperre_entfernen(eintrag: String) -> void:
	if eintrag in gesperrt:
		gesperrt.erase(eintrag)
		Game.add_time(Peripherie.eingabe_zeit(15))
		_melden("entsperrt", eintrag)


func sperre_hinzufuegen(eintrag: String) -> bool:
	var e := eintrag.strip_edges().to_lower()
	if e == "" or e in gesperrt or not "." in e:
		return false
	gesperrt.append(e)
	Game.add_time(Peripherie.eingabe_zeit(20))
	_melden("gesperrt", e)
	return true


## Was passiert mit einer neuen Mail dieses Absenders?
func testmail(von: String, an: String) -> String:
	Game.add_time(Peripherie.eingabe_zeit(40))
	var s := sperre_fuer(von)
	var t := ""
	if s != "":
		t = "Testmail von %s: in Quarantäne – Grund „Gesperrter Absender (Mandantenliste: %s)“. Nicht zugestellt." % [von, s]
	else:
		t = "Testmail von %s: zugestellt an den Posteingang von %s. spf=pass, dkim=pass, dmarc=pass." % [von, an]
	_melden("testmail", "%s|%s" % [von, "zugestellt" if s == "" else "quarantaene"])
	return t


func _melden(art: String, detail: String) -> void:
	if Game.fall and Game.fall.has_method("mailschutz_geaendert"):
		Game.fall.mailschutz_geaendert(art, detail)
