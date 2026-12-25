class_name Fall483
extends FallAdmin
## Auftrag 4.83: „Mandantenordner lässt sich nicht nach außen teilen“ – Herr Kaiser will dem Mandanten Ostwald Bau
## (einkauf@ostwald-bau.de) einen Ordner in der Teamablage „Austausch“ freigeben. Die Ablage meldet: „Ihre Organisation
## erlaubt keine Freigabe für externe Benutzer“. Der Mandant (Wolke 365) erlaubt Gäste (ExternalUserSharingOnly), die
## Website /sites/austausch steht aber auf Disabled. Methode: `powershell Connect-SPOService -Url
## https://kanzleiberg-admin.wolke365.de`, `Get-SPOTenant` (SharingCapability), `Get-SPOSite` (Liste mit Freigabestufe),
## `Set-SPOSite -Identity …/sites/austausch -SharingCapability ExternalUserSharingOnly`; Freigabe im Gespräch.
## Die Website darf nicht mehr erlauben als der Mandant. Fallen: Mandant auf ExternalUserAndGuestSharing („Jeder mit dem
## Link“, −10, Bronze), interne Website öffnen (−10). ExistingExternalUserSharingOnly reicht nicht (neuer Gast).
## Fehlerbild: adm-externe-freigabe.

const FRAGEN_483 := [
	{"id": "was", "frage": "Was genau soll geteilt werden – und mit wem?",
		"antwort": "Der Ordner „Ostwald Bau – Vertrag“ in der Ablage Austausch, für einkauf@ostwald-bau.de.",
		"notiz": "Ordner in /sites/austausch für einen externen Mandanten."},
	{"id": "anonym", "frage": "Darf der Link ohne Anmeldung funktionieren?",
		"antwort": "Auf keinen Fall. Das sind Vertragsentwürfe, der Mandant soll sich ausweisen.",
		"notiz": "Keine anonymen Links, Gast mit Anmeldung."},
	{"id": "andere", "frage": "Welche Ablagen gibt es sonst noch?",
		"antwort": "„Intern“ für uns alle und „Buchhaltung“. Die bleiben natürlich nur für uns.",
		"notiz": "Intern und Buchhaltung bleiben ohne externe Freigabe."},
	# Fangfrage
	{"id": "mail", "falle": true, "frage": "Schicken Sie die Dateien doch einfach als Mail-Anhang.",
		"antwort": "40 Seiten Vertrag mit Änderungen hin und her? Genau das wollten wir loswerden.",
		"notiz": "Falle: Anhänge statt Ablage."},
]

const ZEILEN_483 := [
	{"id": "fa", "text": "Auftrag: Ordner in der Ablage Austausch mit Mandant Ostwald Bau teilen"},
	{"id": "befund", "text": "Befund: Mandant erlaubt Gäste, Website /sites/austausch steht auf Disabled"},
	{"id": "mail", "text": "Dateien per Mail-Anhang verschickt"},
	{"id": "inst", "text": "Set-SPOSite /sites/austausch -SharingCapability ExternalUserSharingOnly"},
	{"id": "test1", "text": "Test: Einladung an einkauf@ostwald-bau.de, Zugriff nur mit Anmeldung"},
	{"id": "kunde", "text": "Herr Brückner informiert: Intern und Buchhaltung bleiben ohne externe Freigabe"},
]

const STUFEN_483 := ["Disabled", "ExistingExternalUserSharingOnly", "ExternalUserSharingOnly", "ExternalUserAndGuestSharing"]
const URL_483 := "https://kanzleiberg.wolke365.de/sites/"

var verbunden := false
var mandant := "ExternalUserSharingOnly"
var sites := {"intern": "Disabled", "austausch": "Disabled", "buchhaltung": "Disabled"}
var intern_offen := false
var mandant_offen := false
var befund_tenant := false
var befund_site := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Herr Kaiser will einem Mandanten einen Ordner freigeben – die Ablage sagt nur „nicht erlaubt“."


func auftrag_id() -> String:
	return "4.83"


func titel() -> String:
	return "Auftrag 4.83: „Mandantenordner lässt sich nicht nach außen teilen“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_483


func ticket_zeilen() -> Array:
	return ZEILEN_483


func ticket_nr() -> String:
	return "#20261225-483"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


func _stufe(al: String) -> String:
	for s in STUFEN_483:
		if "-sharingcapability " + s.to_lower() in al:
			return s
	return ""


func _site(al: String) -> String:
	for k in sites:
		if "sites/" + k in al:
			return k
	return ""


func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower().replace("\"", "").replace("'", "")
	var cmdlet := str(args[0]).to_lower()
	if not cmdlet in ["connect-sposervice", "get-spotenant", "set-spotenant", "get-sposite", "set-sposite"]:
		return null
	Game.add_time(8, "netz")
	if cmdlet == "connect-sposervice":
		if not "-url" in al or not "admin" in al:
			return "Connect-SPOService : Geben Sie mit -Url die Admin-Adresse an (https://kanzleiberg-admin.wolke365.de)."
		Game.add_time(20, "netz")
		verbunden = true
		log_event("Connect-SPOService (adm.systemhaus)")
		return "\nAnmeldung als adm.systemhaus@kanzlei-berg.de ... (Mehrstufige Authentifizierung bestätigt)"
	if not verbunden:
		return "%s : Es ist keine Verbindung vorhanden. Rufen Sie zuerst Connect-SPOService auf." % args[0]
	match cmdlet:
		"get-spotenant":
			befund_tenant = true
			log_event("Get-SPOTenant: %s" % mandant)
			return "\nSharingCapability                : %s\nDefaultSharingLinkType           : Internal\nRequireAcceptingAccountMatchInvitedAccount : True\nExternalUserExpirationRequired   : True\nExternalUserExpireInDays         : 90" % mandant
		"set-spotenant":
			var st := _stufe(al)
			if st == "":
				return "Set-SPOTenant : Ungültiger Wert für -SharingCapability."
			mandant = st
			if st == "ExternalUserAndGuestSharing" and not mandant_offen:
				mandant_offen = true
				malus.append([-10, "Mandantweit „Jeder mit dem Link“ erlaubt – anonyme Links auf alle Ablagen möglich."])
				log_event("Set-SPOTenant ExternalUserAndGuestSharing (Falle)")
			for k in sites:
				if STUFEN_483.find(sites[k]) > STUFEN_483.find(st):
					sites[k] = st
			test_ok = false
			return ""
		"get-sposite":
			var k := _site(al)
			if k == "":
				befund_site = true
				log_event("Get-SPOSite: Liste")
				var t := "\nUrl                                                Owner                      SharingCapability\n---                                                -----                      -----------------\n"
				for n in sites:
					t += "%s %s %s\n" % [(URL_483 + n).rpad(50), "k.berg@kanzlei-berg.de".rpad(26), sites[n]]
				return t
			if k == "austausch":
				befund_site = true
			log_event("Get-SPOSite %s: %s" % [k, sites[k]])
			return "\nUrl               : %s%s\nSharingCapability : %s\nLockState         : Unlock" % [URL_483, k, sites[k]]
		"set-sposite":
			var k := _site(al)
			if k == "":
				return "Set-SPOSite : Die Website wurde nicht gefunden. (-Identity %saustausch)" % URL_483
			var st := _stufe(al)
			if st == "":
				return "Set-SPOSite : Ungültiger Wert für -SharingCapability."
			if STUFEN_483.find(st) > STUFEN_483.find(mandant):
				return "Set-SPOSite : Die Freigabestufe der Website darf nicht höher sein als die des Mandanten (%s)." % mandant
			sites[k] = st
			if k != "austausch" and st != "Disabled" and not intern_offen:
				intern_offen = true
				malus.append([-10, "Interne Ablage „%s“ für Externe geöffnet." % k])
				log_event("Set-SPOSite %s %s (Falle)" % [k, st])
			else:
				log_event("Set-SPOSite %s: %s" % [k, st])
			test_ok = false
			return ""
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Herr Kaiser teilt den Ordner mit einkauf@ostwald-bau.de", freigabe_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func freigabe_test() -> void:
	Game.add_time(120, "netz")
	var s: String = sites["austausch"]
	match s:
		"Disabled":
			last_line = "„Ihre Organisation erlaubt keine Freigabe für externe Benutzer.“ Wie vorher."
		"ExistingExternalUserSharingOnly":
			last_line = "„Nur Gäste, die schon in Ihrem Verzeichnis sind.“ Ostwald Bau ist neu – geht nicht."
		"ExternalUserSharingOnly":
			last_line = "Einladung an einkauf@ostwald-bau.de verschickt. Der Mandant meldet sich mit Bestätigungscode an und sieht nur diesen Ordner."
			if _behoben() and not test_ok:
				test_ok = true
				log_event("Freigabe an Gast mit Anmeldung")
		_:
			last_line = "Herr Kaiser bekommt einen Link „Jeder mit dem Link“ – der öffnet den Vertrag ohne jede Anmeldung."
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (nur Austausch für Gäste geöffnet)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Gut, dass die anderen Ablagen zu bleiben. Die Gäste laufen nach 90 Tagen ab? Umso besser."
	log_event("Büroleitung informiert (externe Freigabe)")
	talk_customer()


func _behoben() -> bool:
	return sites["austausch"] == "ExternalUserSharingOnly" and not intern_offen and mandant != "ExternalUserAndGuestSharing"


func _ursache_bekannt() -> bool:
	return befund_tenant and befund_site


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-SPOService -Url https://kanzleiberg-admin.wolke365.de"
	if not befund_tenant:
		return "powershell Get-SPOTenant"
	if not befund_site:
		return "powershell Get-SPOSite"
	if sites["austausch"] != "ExternalUserSharingOnly":
		return "Set-SPOSite -Identity %saustausch -SharingCapability ExternalUserSharingOnly" % URL_483
	if not test_ok:
		return "Gespräch: Herr Kaiser teilt den Ordner"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_site:
		return "Freigaben nach außen gibt es zweimal: für den ganzen Mandanten und je Website. Beide ansehen."
	return "Nur die Website Austausch auf ExternalUserSharingOnly – Gäste mit Anmeldung, keine anonymen Links."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"mail":
			return false
		"inst":
			return sites["austausch"] == "ExternalUserSharingOnly"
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
	var bronze: bool = STUFEN_483.find(sites["austausch"]) >= 2
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("anonym") and asked.has("andere") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Ordner lässt sich extern teilen"],
		[_behoben(), "Nur Austausch für Gäste mit Anmeldung geöffnet"],
		[test_ok, "Funktionstest: Einladung an den Mandanten"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Mandant und Websites verglichen"],
		[asked.has("anonym") and asked.has("andere"), "Anonyme Links und andere Ablagen geklärt"],
		[informed, "Büroleitung informiert"],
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
	var s := "Fragen: was (Ordner in Austausch, Mandant Ostwald Bau), anonym (nein), andere (Intern, Buchhaltung bleiben zu). Keine Mail-Anhänge. "
	s += "cmd: powershell Connect-SPOService -Url https://kanzleiberg-admin.wolke365.de, Get-SPOTenant (ExternalUserSharingOnly), "
	s += "Get-SPOSite (alle Disabled), Set-SPOSite -Identity %saustausch -SharingCapability ExternalUserSharingOnly. " % URL_483
	s += "Mandant nicht auf ExternalUserAndGuestSharing, andere Ablagen nicht öffnen. Freigabe testen, Ticket, Herrn Brückner informieren."
	return s
