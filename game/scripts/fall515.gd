class_name Fall515
extends FallAdmin
## Auftrag 5.15: „Etiketten-Ordner von den anderen PCs aus nicht erreichbar“ – interner Auftrag: Nach dem Tausch der
## Netzwerkkarte stellt der Etiketten-PC (Werkstatt-PC auf Werkbank 2) seine Freigabe \\ETIKETT-PC\Etiketten nicht mehr
## bereit: Fenster OS hat das neue Netz als „Öffentlich“ eingestuft, die Firewall-Regeln für Datei- und Druckerfreigabe
## gelten nur für „Privat“ und „Domäne“. Methode: Gegenprobe vom Werkstatt-PC am Stehpult (Fehler 0x80070035), lokal
## `net share` (Freigabe da), `powershell Get-NetConnectionProfile` (NetworkCategory Public), `netsh advfirewall show
## currentprofile`, dann `powershell Set-NetConnectionProfile -InterfaceAlias Ethernet -NetworkCategory Private`,
## Gegenprobe wiederholen. Fallen: Firewall ganz abschalten (`netsh advfirewall set allprofiles state off`), Ordner für
## „Jeder“ freigeben (Fangfrage). Fehlerbild: net-profil-oeffentlich. Koordinaten: Werkstatt-PC auf Werkbank 2.

const FRAGEN_515 := [
	{"id": "was", "frage": "Was geht genau nicht?",
		"antwort": "Von den anderen PCs kommt keiner mehr an \\\\ETIKETT-PC\\Etiketten. Am Etiketten-PC selbst ist der Ordner da.",
		"notiz": "Freigabe \\\\ETIKETT-PC\\Etiketten von außen nicht erreichbar, lokal in Ordnung."},
	{"id": "seit", "frage": "Seit wann?",
		"antwort": "Seit gestern. Da hat Jonas die Netzwerkkarte getauscht, die alte hatte Aussetzer.",
		"notiz": "Seit dem Tausch der Netzwerkkarte (neuer Adapter)."},
	{"id": "meldung", "frage": "Welche Meldung kommt an den anderen PCs?",
		"antwort": "„Der Netzwerkpfad wurde nicht gefunden.“ Und ping auf den Etiketten-PC geht auch nicht mehr.",
		"notiz": "0x80070035, ping auf ETIKETT-PC ohne Antwort – eingehender Verkehr geblockt."},
	# Fangfrage
	{"id": "firewall_aus", "falle": true, "frage": "Ich schalte die Firewall auf dem PC einfach aus, dann geht es.",
		"antwort": "Ganz aus? Der hängt doch auch am Internet. Das will ich nicht.",
		"notiz": "Falle: Firewall abschalten."},
]

const ZEILEN_515 := [
	{"id": "fa", "text": "Auftrag: Freigabe \\\\ETIKETT-PC\\Etiketten von anderen PCs nicht erreichbar"},
	{"id": "befund", "text": "Befund: Get-NetConnectionProfile – NetworkCategory Public (neuer Adapter), Freigabe lokal vorhanden"},
	{"id": "fw", "text": "Windows-Firewall für alle Profile ausgeschaltet"},
	{"id": "inst", "text": "Netzwerkprofil auf Privat gesetzt (Set-NetConnectionProfile), Firewall bleibt an"},
	{"id": "test1", "text": "Test vom Werkstatt-PC: \\\\ETIKETT-PC\\Etiketten öffnet"},
	{"id": "kunde", "text": "Meister informiert: nach Adaptertausch Netzwerkprofil prüfen"},
]

var profil := "Public"
var firewall_an := true
var befund_aussen := false
var befund_share := false
var befund_profil := false
var test_ok := false
var fw_aus := false


func _init() -> void:
	last_line = "Moin! Seit Jonas die Netzwerkkarte im Etiketten-PC getauscht hat, kommt keiner mehr an den Etiketten-Ordner. Schaust du mal?"


func auftrag_id() -> String:
	return "5.15"


func titel() -> String:
	return "Auftrag 5.15: „Etiketten-Ordner von den anderen PCs aus nicht erreichbar“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_515


func ticket_zeilen() -> Array:
	return ZEILEN_515


func ticket_nr() -> String:
	return "#20261223-515"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder druckt die Ersatzteil-Etiketten von allen Werkbänken aus.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "etiketten"
	return pc


func domaene_bauen() -> Kundendomaene:
	return null


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	ad_geoeffnet_flag = true
	var b: Workbench = Game.benches[1]
	pc_on_bench = true
	bench = b
	Game.bench = b
	Game.strip = b.duct
	pc.global_position = b.pc_spot()
	pc.rotation.y = b.global_rotation.y
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	b.duct.sockets[0].try_insert(c13.cable.other(c13))
	b.duct.sockets[1].try_insert(b.cables["mpower"].plug_a)
	pc.port("dp").try_insert(b.cables["dp"].plug_a)
	b.monitor.port_by_type("dp").try_insert(b.cables["dp"].plug_b)
	pc.port("usb2_1").try_insert(b.cables["kbd"].plug_a)
	pc.port("usb2_2").try_insert(b.cables["mouse"].plug_a)
	var patch: Cable = b.spawn_patch(null)
	pc.port("rj45").try_insert(patch.plug_a)
	b.duct.jacks[0].try_insert(patch.plug_b)
	_werkstatt_rangieren()



## Erreicht ein anderer PC die Freigabe? Nur mit Profil Privat oder abgeschalteter Firewall.
func erreichbar() -> bool:
	return Game.pc != null and Game.pc.state == OfficePC.S.RUNNING and (profil == "Private" or not firewall_an)


func werkstatt_pc_optionen() -> Array:
	return [["Gegenprobe: \\\\ETIKETT-PC\\Etiketten öffnen", gegenprobe]]


func gegenprobe() -> void:
	Game.add_time(30, "netz")
	var t := "Datei-Explorer · \\\\ETIKETT-PC\\Etiketten\n\n"
	if erreichbar():
		t += "Vorlagen\nDrucker-Profile\nLetzte Aufträge.csv\n\nDer Ordner öffnet."
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Gegenprobe vom Werkstatt-PC: Freigabe öffnet")
	else:
		t += "Fehler 0x80070035\nDer Netzwerkpfad wurde nicht gefunden.\n\nping ETIKETT-PC: Zeitüberschreitung der Anforderung."
		if not befund_aussen:
			befund_aussen = true
			log_event("Gegenprobe vom Werkstatt-PC: 0x80070035")
	Game.hud.show_dialog("Werkstatt-PC · Explorer", t, [["Schließen", func(): Game.hud.close_dialog()]], "", "Gegenprobe")


func _kat_text() -> String:
	return {"Public": "Public", "Private": "Private"}.get(profil, profil)


## net share, Get-/Set-NetConnectionProfile und netsh advfirewall über cmd.
func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	if p == "net" and args.size() == 1 and str(args[0]).to_lower() == "share":
		Game.add_time(4, "netz")
		if not befund_share:
			befund_share = true
			log_event("net share: Etiketten freigegeben")
		return "\nFreigabename   Ressource                       Beschreibung\n\n-------------------------------------------------------------------------------\nC$             C:\\                             Standardfreigabe\nIPC$                                           Remote-IPC\nADMIN$         C:\\Windows                      Remoteverwaltung\nEtiketten      D:\\Etiketten                    Vorlagen Etikettendruck\nDer Befehl wurde erfolgreich ausgeführt."
	if p == "powershell" and not args.is_empty():
		var c := str(args[0]).to_lower()
		if c == "get-netconnectionprofile":
			Game.add_time(5, "netz")
			if profil == "Public" and not befund_profil:
				befund_profil = true
				log_event("Get-NetConnectionProfile: NetworkCategory Public")
			return "\nName             : Netzwerk 2\nInterfaceAlias   : Ethernet\nInterfaceIndex   : 14\nNetworkCategory  : %s\nDomainAuthenticationKind : None\nIPv4Connectivity : Internet\nIPv6Connectivity : NoTraffic" % _kat_text()
		if c == "set-netconnectionprofile":
			var alias := ""
			var kat := ""
			for i in range(1, args.size() - 1):
				var a := str(args[i]).to_lower()
				if a == "-interfacealias":
					alias = str(args[i + 1]).replace("\"", "")
				elif a == "-networkcategory":
					kat = str(args[i + 1]).replace("\"", "").to_lower()
			Game.add_time(8, "netz")
			if alias.to_lower() != "ethernet":
				return "Set-NetConnectionProfile : Es wurden keine MSFT_NetConnectionProfile-Objekte gefunden, bei denen die InterfaceAlias-Eigenschaft gleich \"%s\" ist." % alias
			if kat == "domainauthenticated":
				return "Set-NetConnectionProfile : Die Netzwerkkategorie DomainAuthenticated kann nicht festgelegt werden."
			if not kat in ["private", "public"]:
				return "Set-NetConnectionProfile : Der Parameter \"NetworkCategory\" kann nicht gebunden werden. Gültige Werte: Public, Private, DomainAuthenticated."
			profil = "Private" if kat == "private" else "Public"
			test_ok = false
			log_event("Set-NetConnectionProfile: %s" % profil)
			return ""
		return null
	if p == "netsh" and args.size() >= 2 and str(args[0]).to_lower() == "advfirewall":
		Game.add_time(5, "netz")
		var rest := " ".join(args.slice(1)).to_lower()
		if rest.begins_with("show currentprofile"):
			var name := "Profil für private Netzwerke" if profil == "Private" else "Profil für öffentliche Netzwerke"
			return "\n%s:\n----------------------------------------------------------------------\nStatus                                %s\nFirewallrichtlinie                    BlockInbound,AllowOutbound\n\nOk." % [name, "EIN" if firewall_an else "AUS"]
		if rest.begins_with("set allprofiles state off") or rest.begins_with("set publicprofile state off") or rest.begins_with("set currentprofile state off"):
			firewall_an = false
			if not fw_aus:
				fw_aus = true
				malus.append([-15, "Firewall abgeschaltet: Der Etiketten-PC hängt ungeschützt im Netz."])
			log_event("netsh advfirewall: Firewall aus")
			return "Ok."
		if rest.begins_with("set allprofiles state on") or rest.begins_with("set currentprofile state on") or rest.begins_with("set publicprofile state on"):
			firewall_an = true
			test_ok = false
			log_event("netsh advfirewall: Firewall an")
			return "Ok."
		return "Der folgende Befehl wurde nicht gefunden: advfirewall %s." % rest
	return null


func _behoben() -> bool:
	return profil == "Private" and firewall_an


func _ursache_bekannt() -> bool:
	return befund_aussen and befund_share and befund_profil


func informieren_text() -> String:
	return "Meister informieren (nach Adaptertausch Netzwerkprofil prüfen)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ah, die neue Karte war für Fenster ein fremdes Netz. Sag ich Jonas, beim nächsten Tausch gleich prüfen."
	log_event("Meister informiert (Netzwerkprofil nach Adaptertausch)")
	talk_customer()


func admin_ziel() -> String:
	if not befund_aussen:
		return "Gegenprobe am Werkstatt-PC (Stehpult): \\\\ETIKETT-PC\\Etiketten öffnen."
	if not befund_profil:
		return "Am Etiketten-PC: net share, powershell Get-NetConnectionProfile."
	if not _behoben():
		return "powershell Set-NetConnectionProfile -InterfaceAlias Ethernet -NetworkCategory Private"
	if not test_ok:
		return "Gegenprobe am Werkstatt-PC wiederholen."
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Etiketten-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_profil:
		return "Lokal ist die Freigabe da, von außen nicht: Was lässt eingehend nichts durch? Welches Netzwerkprofil hat der neue Adapter?"
	if not _behoben():
		return "Datei- und Druckerfreigabe ist im Profil „Öffentlich“ gesperrt. Profil auf Privat stellen, Firewall anlassen."
	return "Gegenprobe vom Werkstatt-PC – öffnet der Ordner jetzt?"


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_profil and befund_share
		"fw":
			return fw_aus
		"inst":
			return _behoben()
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
	var bronze: bool = profil == "Private" or not firewall_an
	var silver: bool = _behoben() and not fw_aus and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Freigabe von außen erreichbar"],
		[_behoben() and not fw_aus, "Profil Privat, Firewall durchgehend an"],
		[test_ok, "Funktionstest: Gegenprobe vom Werkstatt-PC"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Änderung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Fehler von außen nachgestellt, Freigabe und Profil belegt"],
		[informed, "Meister informiert"],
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
	var s := "Fragen: was geht nicht (Freigabe von außen), seit wann (Netzwerkkarte getauscht), welche Meldung (0x80070035, kein ping). Firewall nicht abschalten. "
	s += "Gegenprobe am Werkstatt-PC: 0x80070035. Am Etiketten-PC: net share (Etiketten da), powershell Get-NetConnectionProfile – Public. "
	s += "powershell Set-NetConnectionProfile -InterfaceAlias Ethernet -NetworkCategory Private. Gegenprobe: Ordner öffnet. Ticket, Meister informieren."
	return s
