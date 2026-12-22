class_name KundenWeb
extends RefCounted
## Intranet der Kundendomäne auf SRV-APP01 (Auftrag 4.24, `Kundendomaene.web`, sonst null): Website „Intranet“ mit
## HTTPS-Bindung an ein Serverzertifikat. Zertifikate der internen Zertifizierungsstelle „Kanzlei-Berg-CA“ sind auf
## allen Domänen-PCs vertrauenswürdig (Gruppenrichtlinie); selbstsignierte nicht. Ablaufdaten relativ zum heutigen
## Datum (Tage). Browser-Fehler wie in echten Browsern: NET::ERR_CERT_DATE_INVALID bzw. NET::ERR_CERT_AUTHORITY_INVALID.
## Keine Geometrie.

const HOST := "intranet.kanzlei-berg.local"
const CA := "Kanzlei-Berg-CA"

## Zertifikate im Speicher „Eigene Zertifikate“ des Servers: name, aussteller, ab (Tage), bis (Tage), vertraut
var zertifikate: Array = []
var gebunden := 0   ## Index des an https:443 gebundenen Zertifikats


static func neu() -> KundenWeb:
	var w := KundenWeb.new()
	w.zertifikate = [{"name": HOST, "aussteller": CA, "ab": -372, "bis": -7, "vertraut": true}]
	return w


static func datum(tage: int) -> String:
	var t := Time.get_unix_time_from_system() + tage * 86400.0
	var d := Time.get_datetime_dict_from_unix_time(int(t))
	return "%02d.%02d.%d" % [d["day"], d["month"], d["year"]]


func zert() -> Dictionary:
	return zertifikate[gebunden] if gebunden >= 0 and gebunden < zertifikate.size() else {}


## "ok", "abgelaufen", "unbekannt" (nicht vertrauenswürdige Stelle) oder "name" (falscher Hostname)
func status() -> String:
	var z := zert()
	if z.is_empty():
		return "unbekannt"
	if int(z["bis"]) < 0:
		return "abgelaufen"
	if not z["vertraut"]:
		return "unbekannt"
	if z["name"] != HOST:
		return "name"
	return "ok"


func fehlercode() -> String:
	return {"abgelaufen": "NET::ERR_CERT_DATE_INVALID", "unbekannt": "NET::ERR_CERT_AUTHORITY_INVALID", "name": "NET::ERR_CERT_COMMON_NAME_INVALID"}.get(status(), "")


## Neues Zertifikat im Serverspeicher; liefert den Index.
func erstellen(selbstsigniert: bool) -> int:
	zertifikate.append({"name": HOST, "aussteller": HOST if selbstsigniert else CA, "ab": 0, "bis": 365 if selbstsigniert else 730, "vertraut": not selbstsigniert})
	return zertifikate.size() - 1
