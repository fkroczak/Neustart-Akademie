class_name Subnetz
extends RefCounted
## IPv4-Subnetz-Rechenlogik für die Praktikumsstation „IP-Adressen und Subnetting".
## Rechnet aus IP-Adresse und Präfix die Netzadresse, erste/letzte nutzbare Adresse, Broadcast und
## die Zahl der nutzbaren Hosts (2^Hostbits − 2, fachlich korrekt). Reine Logik, keine Oberfläche,
## damit sie headless geprüft werden kann. Aufgaben stammen aus der ITM-Praktikumsmappe.

## Aufgaben aus der Mappe: Adresse und Präfix (die dort teils als Dezimalmaske /24, /22, /25 angegeben sind).
const AUFGABEN := [
	{"ip": "10.168.12.0", "praefix": 24},
	{"ip": "172.16.0.36", "praefix": 24},
	{"ip": "10.3.10.255", "praefix": 24},
	{"ip": "11.4.11.0", "praefix": 22},
	{"ip": "12.5.12.0", "praefix": 22},
	{"ip": "192.168.11.192", "praefix": 25},
]


static func ip_zu_int(s: String) -> int:
	var t := s.strip_edges().split(".")
	if t.size() != 4:
		return -1
	var w := 0
	for teil in t:
		if not teil.is_valid_int():
			return -1
		var n := int(teil)
		if n < 0 or n > 255:
			return -1
		w = (w << 8) | n
	return w


static func int_zu_ip(i: int) -> String:
	return "%d.%d.%d.%d" % [(i >> 24) & 255, (i >> 16) & 255, (i >> 8) & 255, i & 255]


## Subnetzmaske als 32-Bit-Zahl zum Präfix (0–32).
static func maske(praefix: int) -> int:
	if praefix <= 0:
		return 0
	return ((0xFFFFFFFF << (32 - praefix)) & 0xFFFFFFFF) if praefix < 32 else 0xFFFFFFFF


## Lösung zu IP + Präfix: Netzadresse, erste/letzte Host-IP, Broadcast (als Text) und Hostzahl (int).
static func loesung(ip: String, praefix: int) -> Dictionary:
	var a := ip_zu_int(ip)
	var m := maske(praefix)
	var netz := a & m
	var broadcast := netz | (~m & 0xFFFFFFFF)
	var hostbits := 32 - praefix
	var hosts := 0
	var erste := netz
	var letzte := broadcast
	if hostbits >= 2:
		hosts = (1 << hostbits) - 2
		erste = netz + 1
		letzte = broadcast - 1
	return {
		"maske": int_zu_ip(m),
		"netz": int_zu_ip(netz),
		"erste": int_zu_ip(erste),
		"letzte": int_zu_ip(letzte),
		"broadcast": int_zu_ip(broadcast),
		"hosts": hosts,
	}


## Prüft die Eingaben (Dictionary mit netz, erste, letzte, broadcast, hosts als Text) gegen die Lösung.
## Liefert je Feld bool und zusätzlich "alles".
static func pruefen(ip: String, praefix: int, eingaben: Dictionary) -> Dictionary:
	var l := loesung(ip, praefix)
	var r := {}
	for feld in ["netz", "erste", "letzte", "broadcast"]:
		r[feld] = ip_zu_int(str(eingaben.get(feld, ""))) == ip_zu_int(l[feld])
	var h := str(eingaben.get("hosts", "")).strip_edges()
	r["hosts"] = h.is_valid_int() and int(h) == l["hosts"]
	r["alles"] = r["netz"] and r["erste"] and r["letzte"] and r["broadcast"] and r["hosts"]
	return r
