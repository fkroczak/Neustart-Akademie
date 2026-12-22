class_name WerkstattDHCP
extends RefCounted
## DHCP-Server der Firewall für das Werkstatt-VLAN 20 (10.20.0.0/24): Adressbereich, Leases, feste Adressen.
## Ist der Bereich voll, bekommt ein neuer Client keine Adresse und vergibt sich selbst eine APIPA-Adresse
## (169.254.x.x). Fenster OS fragt erneut bei „ipconfig /renew“ und von selbst alle 5 Minuten.
## Game.net.dhcp (nur in Fällen, die ihn brauchen; sonst null). Keine Geometrie.

const NETZ := "10.20.0."
const FEST := {1: "Firewall (Gateway)", 10: "FS01 (Werkstatt-Server)", 20: "Drucker Werkstatt"}
const LEASE_STUNDEN := 192   ## 8 Tage

var start := 50
var ende := 60
## Leases: letzte Stelle der Adresse -> [Hostname, MAC, Restlaufzeit]
var leases := {}
var geaendert_um := -1.0
var meine := -1    ## Lease des Werkstatt-PCs im Fall (-1 = keine)


static func voll_belegt() -> WerkstattDHCP:
	var d := WerkstattDHCP.new()
	var namen := ["WB1-PC", "PC-THEKE", "NB-MEISTER", "KUNDE-HOFMANN", "KUNDE-YILMAZ", "KUNDE-PETERSEN",
		"KUNDE-SCHUSTER", "KUNDE-LANGE", "KUNDE-KRUEGER", "KUNDE-VOGEL", "KUNDE-BRANDT"]
	for i in namen.size():
		d.leases[50 + i] = [namen[i], "02-1C-%02X-4E-%02X-%02X" % [i * 7 % 256, i * 13 % 256, 160 + i], "%d Tage" % (7 - i % 6)]
	return d


func groesse() -> int:
	return ende - start + 1


func belegt() -> int:
	return leases.keys().filter(func(k): return k >= start and k <= ende).size()


func frei() -> int:
	return groesse() - belegt()


func ip_text(n: int) -> String:
	return NETZ + str(n)


## Neuer Bereich; Fehlertext oder "".
func bereich_setzen(s: int, e: int) -> String:
	if s < 2 or e > 254 or s > e:
		return "Ungültiger Bereich: Start und Ende müssen im Netz 10.20.0.2 bis 10.20.0.254 liegen."
	for f in FEST:
		if f >= s and f <= e:
			if Game.fall and Game.fall.has_method("dhcp_konflikt"):
				Game.fall.dhcp_konflikt(f)
			return "Der Bereich enthält die feste Adresse %s (%s). Feste Adressen gehören außerhalb des DHCP-Bereichs." % [ip_text(f), FEST[f]]
	start = s
	ende = e
	geaendert_um = Game.fall.game_time if Game.fall else 0.0
	Game.add_time(Peripherie.eingabe_zeit(30))
	if Game.fall:
		Game.fall.log_event("DHCP Werkstatt: Bereich %s – %s (%d Adressen)" % [ip_text(s), ip_text(e), groesse()])
		if Game.fall.has_method("dhcp_geaendert"):
			Game.fall.dhcp_geaendert()
	return ""


## Lease anfordern (DHCPDISCOVER): true = Adresse bekommen.
func anfordern(host: String, mac: String) -> bool:
	if meine >= 0:
		return true
	for n in range(start, ende + 1):
		if not leases.has(n) and not FEST.has(n):
			leases[n] = [host, mac, "8 Tage"]
			meine = n
			if Game.fall:
				Game.fall.log_event("DHCP: %s bekommt %s" % [host, ip_text(n)])
			return true
	return false


## Windows versucht es im APIPA-Zustand alle 5 Minuten von selbst.
func automatisch(host: String, mac: String) -> void:
	if meine < 0 and geaendert_um >= 0.0 and Game.fall and Game.fall.game_time - geaendert_um >= 300.0:
		anfordern(host, mac)
