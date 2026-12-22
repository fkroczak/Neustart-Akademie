class_name Fall410
extends FallAdmin
## Auftrag 4.10: „Ordner für das neue Projektteam“ – die Kanzlei Berg übernimmt ein großes Insolvenzverfahren.
## Frau Berg, Herr Kaiser und Frau Lorenz brauchen einen gemeinsamen Ordner \\SRV-DC01\Insolvenz, alle anderen
## dürfen ihn nicht sehen. Methode wie im Systemhaus üblich: Rechte nie an einzelne Konten, sondern an eine Gruppe
## (dsa.msc „Neue Gruppe“, Mitglieder aufnehmen), Freigabe anlegen (fsmgmt.msc „Neue Freigabe“), Freigaberecht
## „Authentifizierte Benutzer: Ändern“ statt Standard „Jeder: Lesen“, NTFS: Vererbung deaktivieren, geerbtes
## „Domänen-Benutzer: Lesen“ entfernen, Gruppe „Ändern“. Prüfen mit „Effektiver Zugriff“ für ein Mitglied und
## ein Nichtmitglied. Fehlerkatalog: adm-freigabe-neu. Keine Koordinaten.

const FREIGABE := "Insolvenz"
const TEAM := ["k.berg", "t.kaiser", "s.lorenz"]
const FREMD := "o.aydin"

const FRAGEN_410 := [
	{"id": "was", "frage": "Was für einen Ordner brauchen Sie genau?",
		"antwort": "Einen gemeinsamen Ordner „Insolvenz“ auf dem Server. Wir haben ein großes Insolvenzverfahren übernommen.",
		"notiz": "Neue Freigabe \\\\SRV-DC01\\Insolvenz für das Projektteam."},
	{"id": "wer", "frage": "Wer arbeitet im Team und muss dort speichern?",
		"antwort": "Ich selbst, Herr Kaiser und Frau Lorenz. Alle drei müssen Dateien anlegen und ändern können.",
		"notiz": "Team: k.berg, t.kaiser, s.lorenz – Recht „Ändern“. Über eine Gruppe vergeben, nicht einzeln."},
	{"id": "andere", "frage": "Dürfen die anderen Mitarbeiter den Ordner lesen?",
		"antwort": "Nein! Da stehen Gläubigerlisten und Gutachten drin. Herr Aydin aus der Buchhaltung zum Beispiel hat da nichts verloren.",
		"notiz": "Vertraulich: Nichtmitglieder (z. B. o.aydin) kein Zugriff – auch kein Lesen über geerbte Rechte."},
	# Fangfrage
	{"id": "einzeln", "falle": true, "frage": "Ich trage die drei einfach direkt am Ordner ein, ohne Gruppe – geht schneller, okay?",
		"antwort": "Und wenn nächsten Monat eine Referendarin dazukommt? Dann rufen wir wieder an?",
		"notiz": "Falle: Einzelrechte am Ordner sind nicht nachvollziehbar und wachsen wild. Immer über Gruppen."},
]

const ZEILEN_410 := [
	{"id": "fa", "text": "Anfrage: Frau Berg, gemeinsamer Ordner „Insolvenz“ für Berg, Kaiser, Lorenz; vertraulich"},
	{"id": "gruppe", "text": "Sicherheitsgruppe für das Projektteam angelegt, Mitglieder: k.berg, t.kaiser, s.lorenz"},
	{"id": "inst", "text": "Freigabe \\\\SRV-DC01\\Insolvenz angelegt: Freigabe „Authentifizierte Benutzer: Ändern“, NTFS Teamgruppe „Ändern“, Vererbung deaktiviert, Domänen-Benutzer entfernt"},
	{"id": "lesen", "text": "Ordner für alle Mitarbeiter lesbar gelassen"},
	{"id": "test1", "text": "Test: Effektiver Zugriff eines Teammitglieds auf Insolvenz = Ändern"},
	{"id": "test2", "text": "Gegenprobe: Effektiver Zugriff o.aydin (Buchhaltung) auf Insolvenz = kein Zugriff"},
	{"id": "kunde", "text": "Frau Berg informiert: Pfad \\\\SRV-DC01\\Insolvenz, Team einmal ab- und wieder anmelden"},
]

var neue_gruppen: Array = []
var freigabe_da := false
var test_mitglied := false   ## Effektiver Zugriff eines Teammitglieds = Ändern (nach der letzten Änderung)
var test_fremd := false      ## Effektiver Zugriff eines Nichtmitglieds = kein Zugriff
var falsche_gruppe := false


func _init() -> void:
	last_line = "Hallo! Wir haben ein großes Insolvenzverfahren übernommen und brauchen einen eigenen Ordner fürs Team."


func auftrag_id() -> String:
	return "4.10"


func titel() -> String:
	return "Auftrag 4.10: „Ordner für das neue Projektteam“"


func richtzeit() -> float:
	return 1500.0


func fragen() -> Array:
	return FRAGEN_410


func ticket_zeilen() -> Array:
	return ZEILEN_410


func ticket_nr() -> String:
	return "#20261222-410"


func kunde() -> Dictionary:
	return {"name": "Frau Berg", "kuerzel": "KB", "rolle": "Kanzlei Berg · Kanzleileitung",
		"info": "Frau Berg leitet die Kanzlei Berg. Neues Projektteam für ein Insolvenzverfahren.", "farbe": Color(0.3, 0.4, 0.55)}


func informieren_text() -> String:
	return "Hinweis: Pfad \\\\SRV-DC01\\Insolvenz, Team einmal ab- und anmelden"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Backslash SRV-DC01 Backslash Insolvenz – und vorher einmal ab- und anmelden. Gebe ich weiter. Danke!"
	log_event("Frau Berg informiert (Pfad, neu anmelden)")
	talk_customer()


func ad_geaendert(art: String, sam: String, detail: String) -> void:
	match art:
		"Gruppe erstellt":
			neue_gruppen.append(sam)
		"Freigabe erstellt":
			if sam.to_lower() == FREIGABE.to_lower():
				freigabe_da = true
	if art in ["Gruppe hinzugefügt", "Gruppe entfernt", "NTFS", "NTFS entfernt", "Vererbung deaktiviert", "Freigabeberechtigung", "Aktiviert", "Deaktiviert"]:
		test_mitglied = false
		test_fremd = false
	if art == "Gruppe hinzugefügt" and detail in ["Domänen-Admins"]:
		falsche_gruppe = true
		malus.append([-10, "Zu viele Rechte: %s in „%s“." % [sam, detail]])


func zugriff_geprueft(sam: String, freigabe: String, z: String) -> void:
	if freigabe.to_lower() != FREIGABE.to_lower():
		return
	if sam in TEAM and z == "Ändern":
		test_mitglied = true
	elif sam not in TEAM and sam != "adm.systemhaus" and z == "Kein Zugriff":
		test_fremd = true


func _fr() -> Variant:
	return domaene.freigabe_daten(FREIGABE)


func _team_ok() -> bool:
	if _fr() == null:
		return false
	for s in TEAM:
		if domaene.zugriff(s, FREIGABE) != "Ändern":
			return false
	return true


func _fremd_gesperrt() -> bool:
	for b in domaene.benutzer:
		if b["sam"] not in TEAM and b["sam"] != "adm.systemhaus" and domaene.zugriff(b["sam"], FREIGABE) != "Kein Zugriff":
			return false
	return true


func _behoben() -> bool:
	return _team_ok() and _fremd_gesperrt()


## Neue Gruppe mit genau dem Team als Mitglieder.
func _teamgruppe() -> String:
	for g in neue_gruppen:
		var m: Array = domaene.mitglieder(g)
		m.sort()
		var t: Array = TEAM.duplicate()
		t.sort()
		if m == t:
			return g
	return ""


## Rechte nur über die Teamgruppe: kein NTFS-Eintrag für einzelne Konten, Teamgruppe mit „Ändern“.
func _ueber_gruppe() -> bool:
	var fr = _fr()
	var g := _teamgruppe()
	if fr == null or g == "":
		return false
	var gruppe_aendern := false
	for e in fr[3]:
		if domaene.finde(e[0]) != null:
			return false
		if e[0] == g and Kundendomaene.RANG[e[1]] >= Kundendomaene.RANG["Ändern"]:
			gruppe_aendern = true
	return gruppe_aendern


func _ursache_bekannt() -> bool:
	return freigabe_da


func admin_ziel() -> String:
	if _teamgruppe() == "":
		return "Gruppe fürs Team anlegen (dsa.msc > „Neue Gruppe“) und Berg, Kaiser, Lorenz aufnehmen („Mitglied von“)."
	if _fr() == null:
		return "Freigabe anlegen: Win+R > fsmgmt.msc /computer=SRV-DC01 > „Neue Freigabe“ (Name: Insolvenz)."
	if not _behoben():
		return "Berechtigungen der Freigabe Insolvenz: nur die Teamgruppe darf ändern, alle anderen kein Zugriff."
	if not (test_mitglied and test_fremd):
		return "Prüfen: Effektiver Zugriff für ein Teammitglied und für o.aydin."
	return "Ticket [N], Hinweis an Frau Berg (Pfad, neu anmelden), Rückmeldung."


func admin_tipp() -> String:
	if _teamgruppe() == "":
		return "Rechte nie an einzelne Konten: erst eine Sicherheitsgruppe (z. B. „Team Insolvenz“) anlegen, dann bei jedem Teammitglied unter „Mitglied von“ hinzufügen."
	if _fr() == null:
		return "Freigaben des Servers: Win+R „fsmgmt.msc /computer=SRV-DC01“, „Neue Freigabe“, Name „Insolvenz“. Achte auf die Freigabeberechtigung."
	var fr = _fr()
	if fr[4] == "Jeder: Lesen":
		return "Die Freigabeberechtigung „Jeder: Lesen“ begrenzt alle auf Lesen – egal, was im NTFS steht. Besser: „Authentifizierte Benutzer: Ändern“, gesteuert wird über NTFS."
	if not _fremd_gesperrt():
		return "Der neue Ordner erbt „Domänen-Benutzer: Lesen“ von D:\\Daten. Vererbung deaktivieren, dann den Eintrag entfernen."
	if not _team_ok():
		return "Teamgruppe im NTFS mit „Ändern“ hinzufügen."
	return "Gruppen gelten erst nach einer neuen Anmeldung (Kerberos-Ticket). Sag das der Kundin – und den Pfad."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"gruppe":
			return _teamgruppe() != ""
		"inst":
			var fr = _fr()
			return _behoben() and _ueber_gruppe() and fr != null and fr[4] == Kundendomaene.FREIGABE_STANDARD
		"lesen":
			return _fr() != null and domaene.zugriff(FREMD, FREIGABE) != "Kein Zugriff"
		"test1":
			return test_mitglied
		"test2":
			return test_fremd
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("inst", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var gruppe: bool = _ueber_gruppe() and not falsche_gruppe
	var silver: bool = bronze and gruppe and test_mitglied and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and test_fremd and doc.get("test2", false) and doc.get("gruppe", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[_team_ok(), "Team (Berg, Kaiser, Lorenz) kann im Ordner Insolvenz ändern"],
		[_fr() != null and _fremd_gesperrt(), "Alle anderen ohne Zugriff (vertraulich)"],
		[gruppe, "Rechte über eine Teamgruppe, keine Einzelrechte"],
		[test_mitglied, "Effektiven Zugriff eines Teammitglieds geprüft"],
		[doc_core, "Ticket: Anfrage und Einrichtung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[test_fremd and doc.get("test2", false), "Sonderleistung: Gegenprobe mit einem Nichtmitglied"],
		[informed, "Kundin informiert (Pfad, neu anmelden)"],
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
	var s := "Fragen: Name des Ordners, wer im Team ist und ändern muss, ob andere lesen dürfen (nein). Keine Einzelrechte am Ordner. "
	s += "dsa.msc: „Neue Gruppe“ (z. B. Team Insolvenz), bei Berg, Kaiser, Lorenz unter „Mitglied von“ aufnehmen. "
	s += "fsmgmt.msc /computer=SRV-DC01: „Neue Freigabe“ Insolvenz mit „Authentifizierte Benutzer: Ändern“ (Standard „Jeder: Lesen“ begrenzt alle auf Lesen). "
	s += "Berechtigungen: Vererbung deaktivieren, geerbtes „Domänen-Benutzer: Lesen“ entfernen, Teamgruppe „Ändern“. "
	s += "Effektiver Zugriff: Teammitglied Ändern, o.aydin kein Zugriff. Ticket, Kundin: Pfad \\\\SRV-DC01\\Insolvenz, Team einmal neu anmelden."
	return s
