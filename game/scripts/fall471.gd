class_name Fall471
extends FallAdmin
## Auftrag 4.71: „Projektgruppe Neubau: Niemand kann neue Leute aufnehmen“ – Die Wolke-365-Gruppe projekt-neubau
## (Dateiablage, Kalender, Postfach) hatte nur einen Besitzer, den ausgeschiedenen j.fischer; sein Konto wurde
## gelöscht. Seitdem hat die Gruppe keinen Besitzer, Teamleiter Herr Kaiser kann die neue Kollegin Frau Yilmaz
## (r.yilmaz) nicht aufnehmen.
## Methode: `powershell Connect-ExchangeOnline`, `Get-UnifiedGroup -Identity projekt-neubau | Format-List ManagedBy`
## (leer), `Get-UnifiedGroupLinks -Identity projekt-neubau -LinkType Owners|Members`, `Add-UnifiedGroupLinks …
## -LinkType Owners -Links t.kaiser` (Besitzer müssen Mitglied sein, sonst Fehler), nach Rückfrage zweiter Besitzer
## s.lorenz (erst Mitglied, dann Besitzer); Test im Gespräch: Herr Kaiser nimmt Frau Yilmaz selbst auf.
## Frau Yilmaz direkt als Mitglied (Gruppe bleibt ohne Besitzer) = Bronze; `Set-UnifiedGroup -AccessType Public` =
## Falle; Fangfrage: Herrn Kaiser zum globalen Administrator machen. Fehlerbild: adm-gruppe-ohne-besitzer.

const FRAGEN_471 := [
	{"id": "was", "frage": "Was genau klappt nicht?",
		"antwort": "Herr Kaiser will Frau Yilmaz in die Projektgruppe Neubau aufnehmen. Bei ihm steht da nur „Sie haben keine Berechtigung“.",
		"notiz": "Teamleiter kann keine Mitglieder hinzufügen."},
	{"id": "wer", "frage": "Wer hat die Gruppe damals angelegt?",
		"antwort": "Herr Fischer. Der ist seit Oktober weg, sein Konto haben Sie danach gelöscht.",
		"notiz": "Einziger Besitzer j.fischer gelöscht."},
	{"id": "vertretung", "frage": "Soll es neben Herrn Kaiser einen zweiten Besitzer geben?",
		"antwort": "Ja, Frau Lorenz – die vertritt ihn im Urlaub. Sie ist bisher gar nicht in der Gruppe.",
		"notiz": "Zweiter Besitzer s.lorenz (noch kein Mitglied)."},
	# Fangfrage
	{"id": "admin", "falle": true, "frage": "Ich mache Herrn Kaiser zum globalen Administrator, dann kann er alles.",
		"antwort": "Alles? Auch an die Lohnabrechnung und die Postfächer der Partner? Das will Dr. Berg sicher nicht.",
		"notiz": "Falle: viel zu viele Rechte."},
]

const ZEILEN_471 := [
	{"id": "fa", "text": "Auftrag: Projektgruppe Neubau – Teamleiter kann keine Mitglieder aufnehmen"},
	{"id": "befund", "text": "Befund: Gruppe projekt-neubau ohne Besitzer (einziger Besitzer j.fischer gelöscht), Herr Kaiser nur Mitglied"},
	{"id": "admin", "text": "Herrn Kaiser zum globalen Administrator gemacht"},
	{"id": "inst", "text": "Herrn Kaiser als Besitzer eingetragen, Gruppe privat gelassen (Vertretung nach Absprache)"},
	{"id": "test1", "text": "Test: Herr Kaiser hat Frau Yilmaz selbst in die Gruppe aufgenommen"},
	{"id": "kunde", "text": "Herr Brückner informiert: jede Gruppe braucht mindestens zwei Besitzer"},
]

var verbunden := false
var mitglieder: Array = ["t.kaiser", "h.hahn", "o.aydin"]
var besitzer: Array = []
var oeffentlich := false
var befund_owner := false
var befund_links := false
var test_ok := false


func _init() -> void:
	last_line = "Brückner, Kanzlei Berg. Herr Kaiser kann die neue Kollegin nicht in seine Projektgruppe aufnehmen. Können Sie da helfen?"


func auftrag_id() -> String:
	return "4.71"


func titel() -> String:
	return "Auftrag 4.71: „Projektgruppe Neubau: Niemand kann neue Leute aufnehmen“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_471


func ticket_zeilen() -> Array:
	return ZEILEN_471


func ticket_nr() -> String:
	return "#20261225-471"


func kunde() -> Dictionary:
	return {"name": "Herr Brückner", "kuerzel": "HB", "rolle": "Kanzlei Berg · Büroleitung",
		"info": "Herr Brückner leitet das Büro der Kanzlei Berg.", "farbe": Color(0.3, 0.38, 0.5)}


## Wert hinter -Links (Komma-Liste, Domäne abgeschnitten).
static func _links(args: Array) -> Array:
	var toks: Array = args.map(func(a): return str(a).to_lower().replace("\"", "").replace("'", ""))
	for i in toks.size():
		if toks[i] == "-links" and i + 1 < toks.size():
			var r: Array = []
			for x in str(toks[i + 1]).split(","):
				r.append(x.strip_edges().split("@")[0])
			return r
	return []


static func _linktyp(al: String) -> String:
	if "-linktype owners" in al:
		return "owners"
	if "-linktype members" in al:
		return "members"
	return ""


## Exchange-Online-Cmdlets über cmd (powershell …). Die Verbindung gilt für den Rest des Falls.
func cmd_eigen(prog: String, args: Array) -> Variant:
	if prog.to_lower() != "powershell" or args.is_empty():
		return null
	var al := " ".join(args).to_lower()
	var cmdlet := str(args[0]).to_lower()
	if not cmdlet in ["connect-exchangeonline", "get-unifiedgroup", "get-unifiedgrouplinks", "add-unifiedgrouplinks", "remove-unifiedgrouplinks", "set-unifiedgroup", "disconnect-exchangeonline"]:
		return null
	Game.add_time(8, "netz")
	if cmdlet == "connect-exchangeonline":
		Game.add_time(20, "netz")
		verbunden = true
		log_event("Connect-ExchangeOnline (adm.systemhaus)")
		return "\nAnmeldung als adm.systemhaus@kanzlei-berg.de … (Mehrstufige Authentifizierung bestätigt)\n----------------------------------------------------------------------------------------\nThis V3 EXO PowerShell module contains new REST API backed Exchange Online cmdlets.\n----------------------------------------------------------------------------------------"
	if cmdlet == "disconnect-exchangeonline":
		verbunden = false
		return ""
	if not verbunden:
		return "%s : Die Benennung \"%s\" wurde nicht als Name eines Cmdlet, einer Funktion, einer Skriptdatei oder eines ausführbaren\nProgramms erkannt. (Erst mit Connect-ExchangeOnline verbinden.)" % [args[0], args[0]]
	if not "projekt-neubau" in al and not "neubau" in al:
		return "%s : Die Gruppe wurde nicht gefunden. (-Identity projekt-neubau)" % args[0]
	if cmdlet == "get-unifiedgroup":
		if besitzer.is_empty() and not befund_owner:
			befund_owner = true
			log_event("Get-UnifiedGroup projekt-neubau: ManagedBy leer")
		return "\nDisplayName          : Projekt Neubau\nPrimarySmtpAddress   : projekt-neubau@kanzlei-berg.de\nAccessType           : %s\nManagedBy            : {%s}\nGroupMemberCount     : %d" % ["Public" if oeffentlich else "Private", ", ".join(besitzer), mitglieder.size()]
	if cmdlet == "get-unifiedgrouplinks":
		var lt := _linktyp(al)
		if lt == "":
			return "Get-UnifiedGroupLinks : Der Parameter -LinkType fehlt (Owners oder Members)."
		var liste: Array = besitzer if lt == "owners" else mitglieder
		if lt == "owners" and besitzer.is_empty() and not befund_links:
			befund_links = true
			log_event("Get-UnifiedGroupLinks Owners: keine Besitzer")
		if liste.is_empty():
			return "\n(keine Einträge)"
		var t := "\nName          RecipientType\n----          -------------"
		for n in liste:
			t += "\n%-13s UserMailbox" % n
		return t
	if cmdlet == "set-unifiedgroup":
		if "-accesstype public" in al:
			oeffentlich = true
			malus.append([-10, "Projektgruppe öffentlich gemacht – jeder in der Kanzlei kann beitreten und die Akten lesen."])
			log_event("Set-UnifiedGroup -AccessType Public (Falle)")
			return ""
		return ""
	var lt2 := _linktyp(al)
	var namen := _links(args)
	if lt2 == "" or namen.is_empty():
		return "%s : -LinkType (Owners/Members) und -Links angeben." % args[0]
	for n in namen:
		if not n in ["t.kaiser", "s.lorenz", "r.yilmaz", "h.hahn", "o.aydin", "j.fischer"]:
			return "%s : Der Empfänger \"%s\" wurde nicht gefunden." % [args[0], n]
		if n == "j.fischer":
			return "%s : Der Empfänger \"j.fischer\" wurde nicht gefunden." % args[0]
	if cmdlet == "add-unifiedgrouplinks":
		for n in namen:
			if lt2 == "owners":
				if not n in mitglieder:
					return "Add-UnifiedGroupLinks : Only Members can be added as Owners. Please add %s as a Member first." % n
				if not n in besitzer:
					besitzer.append(n)
					log_event("Besitzer hinzugefügt: %s" % n)
			else:
				if not n in mitglieder:
					mitglieder.append(n)
					log_event("Mitglied hinzugefügt: %s" % n)
		test_ok = false
		return ""
	for n in namen:
		if lt2 == "owners":
			besitzer.erase(n)
		else:
			if n in besitzer:
				return "Remove-UnifiedGroupLinks : %s ist Besitzer. Erst als Besitzer entfernen." % n
			mitglieder.erase(n)
	log_event("Entfernt (%s): %s" % [lt2, ", ".join(namen)])
	return ""


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Herrn Kaiser Frau Yilmaz selbst aufnehmen lassen", kaiser_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func kaiser_test() -> void:
	Game.add_time(60, "sicht")
	if "t.kaiser" in besitzer:
		if not "r.yilmaz" in mitglieder:
			mitglieder.append("r.yilmaz")
		last_line = "Herr Kaiser: „Jetzt gibt es den Knopf ‚Mitglieder hinzufügen‘. Frau Yilmaz ist drin und sieht die Pläne.“"
		if not test_ok:
			test_ok = true
			log_event("Test: t.kaiser nimmt r.yilmaz selbst auf")
	elif "r.yilmaz" in mitglieder:
		last_line = "Herr Kaiser: „Frau Yilmaz ist jetzt drin, schön. Aber nächste Woche kommt der Praktikant – und ich kann immer noch niemanden aufnehmen.“"
	else:
		last_line = "Herr Kaiser: „Wieder ‚Sie haben keine Berechtigung‘.“"
	talk_customer()


func informieren_text() -> String:
	return "Herrn Brückner informieren (mindestens zwei Besitzer je Gruppe)"


func inform() -> void:
	informed = true
	Game.add_time(45, "fragen")
	last_line = "Zwei Besitzer pro Gruppe, verstanden. Und beim nächsten Austritt schauen wir vorher, wo jemand Besitzer ist."
	log_event("Büroleitung informiert (zwei Besitzer)")
	talk_customer()


func _behoben() -> bool:
	return "t.kaiser" in besitzer and not oeffentlich


func _ursache_bekannt() -> bool:
	return (befund_owner or befund_links) and asked.has("wer")


func admin_ziel() -> String:
	if not verbunden:
		return "cmd: powershell Connect-ExchangeOnline"
	if not befund_owner and not befund_links:
		return "powershell Get-UnifiedGroupLinks -Identity projekt-neubau -LinkType Owners"
	if not _behoben():
		return "powershell Add-UnifiedGroupLinks -Identity projekt-neubau -LinkType Owners -Links t.kaiser"
	if not test_ok:
		return "Gespräch: Herr Kaiser nimmt Frau Yilmaz selbst auf"
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not befund_owner and not befund_links:
		return "Wer darf in einer Wolke-365-Gruppe Mitglieder aufnehmen? Schau dir die Besitzer an."
	return "Besitzer müssen zuerst Mitglied sein: erst -LinkType Members, dann -LinkType Owners."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"admin":
			return false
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
	var bronze: bool = "r.yilmaz" in mitglieder
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and "s.lorenz" in besitzer and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Frau Yilmaz ist in der Projektgruppe"],
		[_behoben(), "Herr Kaiser ist Besitzer, Gruppe bleibt privat"],
		[test_ok, "Funktionstest: Herr Kaiser nimmt selbst auf"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: fehlende Besitzer belegt, Vorgeschichte erfragt"],
		[asked.has("vertretung") and "s.lorenz" in besitzer, "Vertretung als zweiter Besitzer"],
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
	var s := "Fragen: was klappt nicht (keine Berechtigung), wer hat angelegt (j.fischer, gelöscht), Vertretung (s.lorenz). Keine Admin-Rolle vergeben. "
	s += "cmd: powershell Connect-ExchangeOnline; Get-UnifiedGroupLinks -Identity projekt-neubau -LinkType Owners (leer). "
	s += "Add-UnifiedGroupLinks … -LinkType Owners -Links t.kaiser; s.lorenz erst als Members, dann als Owners. Herr Kaiser nimmt Frau Yilmaz selbst auf. Ticket, Herrn Brückner informieren."
	return s
