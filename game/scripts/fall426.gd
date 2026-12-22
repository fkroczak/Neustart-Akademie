class_name Fall426
extends FallAdmin
## Auftrag 4.26: „Neu in der Gruppe – trotzdem Zugriff verweigert“ – Herr Aydin (Buchhaltung) soll ab heute die
## Vorlagen auf \\SRV-DC01\Sekretariat pflegen. Die Hotline hat ihn vor einer Stunde in die Gruppe Sekretariat
## aufgenommen, net use S: endet trotzdem mit Systemfehler 5. Ursache: Die Gruppen stehen im Zugriffstoken und im
## Kerberos-Ticket (TGT) der Anmeldung von heute früh; eine neue Mitgliedschaft wirkt erst mit einem neuen Ticket.
## Methode: Mitgliedschaft in dsa.msc und Effektiven Zugriff prüfen (stimmt), whoami /groups (Gruppe fehlt),
## klist (Ticket von 07:58). Lösung: abmelden und neu anmelden (shutdown /l, logoff, Energiemenü) oder Neustart;
## klist purge holt für Netzwerkzugriffe ein neues Ticket (whoami bleibt bis zur Abmeldung alt).
## Falle: Einzelrecht für o.aydin auf die Freigabe (wirkt sofort, umgeht aber die Gruppenverwaltung).
## Fehlerbild: adm-gruppe-token. Keine Koordinaten (Arbeitsplatz-PC über FallAdmin an Werkbank 2).

const SAM := "o.aydin"
const GRUPPE := "Sekretariat"
const FREIGABE := "\\\\srv-dc01\\sekretariat"
const ANMELDUNG := "07:58"

const FRAGEN_426 := [
	{"id": "was", "frage": "Was genau passiert bei Herrn Aydin?",
		"antwort": "Laufwerk S: lässt sich nicht verbinden: „Zugriff verweigert“. Buchhaltung und Ablage gehen wie immer.",
		"notiz": "\\\\SRV-DC01\\Sekretariat: Zugriff verweigert, andere Freigaben gehen – Berechtigung bzw. Anmeldung, kein Netzproblem."},
	{"id": "wer", "frage": "Wer hat ihn wann berechtigt?",
		"antwort": "Ihre Hotline hat ihn vor einer Stunde in die Gruppe Sekretariat gesteckt. Die Kanzleileitung hat das freigegeben.",
		"notiz": "Gruppenmitgliedschaft Sekretariat seit etwa einer Stunde, freigegeben von Frau Berg."},
	{"id": "anmeldung", "frage": "Hat sich Herr Aydin seitdem neu angemeldet?",
		"antwort": "Nein, der PC läuft seit heute früh um acht. Er sperrt ihn nur, wenn er Kaffee holt.",
		"notiz": "Letzte Anmeldung heute 07:58 – vor der Gruppenänderung."},
	# Fangfrage
	{"id": "direkt", "falle": true, "frage": "Soll ich Herrn Aydin einfach direkt auf den Ordner berechtigen?",
		"antwort": "Wenn das hilft … aber Ihr Kollege sagte, bei uns läuft alles über Gruppen.",
		"notiz": "Falle: Einzelrechte am Benutzer umgehen das Gruppenkonzept und bleiben beim Abteilungswechsel hängen."},
]

const ZEILEN_426 := [
	{"id": "fa", "text": "Anfrage: Herr Aydin, net use S: \\\\SRV-DC01\\Sekretariat – Zugriff verweigert trotz neuer Gruppe"},
	{"id": "befund", "text": "Befund: Mitglied in Sekretariat, Effektiver Zugriff Ändern; whoami /groups ohne Sekretariat (Anmeldung 07:58 vor der Änderung)"},
	{"id": "einzel", "text": "o.aydin direkt auf die Freigabe Sekretariat berechtigt"},
	{"id": "neu", "text": "Gruppenmitgliedschaft war fehlerhaft und wurde neu angelegt"},
	{"id": "inst", "text": "Neues Kerberos-Ticket: Herr Aydin ab- und neu angemeldet (bzw. klist purge)"},
	{"id": "test1", "text": "Test: net use S: \\\\SRV-DC01\\Sekretariat erfolgreich"},
	{"id": "kunde", "text": "Kunde informiert: nach Gruppenänderungen einmal ab- und anmelden"},
]

var token_gruppen: Array = []   ## Gruppen im Zugriffstoken (Stand der letzten Anmeldung)
var ticket_gruppen: Array = []  ## Gruppen im Kerberos-Ticket (TGT): Anmeldung oder klist purge
var ticket_zeit := ANMELDUNG
var fehler_gesehen := false     ## net use mit Systemfehler 5
var whoami_alt := false         ## whoami /groups ohne Sekretariat gesehen
var klist_gesehen := false
var mitglied_geprueft := false  ## Effektiver Zugriff o.aydin auf Sekretariat (Ändern) bzw. Eigenschaften
var neu_angemeldet := false
var purge := false
var getestet := false
var einzelrecht := false
var neu_gesteckt := false       ## Gruppe entfernt und wieder hinzugefügt (hilft nicht)


func _init() -> void:
	last_line = "Guten Tag, Aydin von der Kanzlei Berg. Ich komme nicht auf den Sekretariatsordner – obwohl Ihre Hotline mich freigeschaltet hat."


func auftrag_id() -> String:
	return "4.26"


func titel() -> String:
	return "Auftrag 4.26: „Neu in der Gruppe – trotzdem Zugriff verweigert“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_426


func ticket_zeilen() -> Array:
	return ZEILEN_426


func ticket_nr() -> String:
	return "#20261222-426"


func kunde() -> Dictionary:
	return {"name": "Herr Aydin", "kuerzel": "ÖA", "rolle": "Kanzlei Berg · Buchhaltung",
		"info": "Herr Aydin betreut die Buchhaltung der Kanzlei Berg und pflegt ab heute auch die Vorlagen des Sekretariats.", "farbe": Color(0.42, 0.34, 0.28)}


func domaene_bauen() -> Kundendomaene:
	var d := Kundendomaene.neu()
	var b = d.finde(SAM)
	token_gruppen = b["gruppen"].duplicate()
	ticket_gruppen = token_gruppen.duplicate()
	b["gruppen"].append(GRUPPE)   # Hotline vor einer Stunde, nach der Anmeldung
	d.protokoll.append(["Gruppe hinzugefügt", SAM, GRUPPE + " (Hotline, 08:52)"])
	return d


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	super(pc, c13)
	ad_geoeffnet_flag = true
	pc.os_benutzer = SAM


## Neustart des PCs: neue Anmeldung, neues Token und Ticket.
func on_post_start() -> void:
	super()
	if ever_powered and domaene and cycles.size() > 1:
		_neu_anmelden("Neustart")


func _aktuelle_gruppen() -> Array:
	var b = domaene.finde(SAM) if domaene else null
	return b["gruppen"].duplicate() if b != null and b["aktiviert"] else []


func _uhr() -> String:
	var t := int(Fall1.START_CLOCK + game_time)
	return "%02d:%02d" % [t / 3600 % 24, t / 60 % 60]


func _neu_anmelden(wie: String) -> void:
	token_gruppen = _aktuelle_gruppen()
	ticket_gruppen = token_gruppen.duplicate()
	ticket_zeit = _uhr()
	if GRUPPE in token_gruppen and not neu_angemeldet:
		neu_angemeldet = true
		log_event("%s: Herr Aydin neu angemeldet, Token und Kerberos-Ticket mit Gruppe %s" % [wie, GRUPPE])


## Abmelden aus Fenster OS (shutdown /l, logoff, Energiemenü).
func os_abgemeldet() -> void:
	add_time(90)
	_neu_anmelden("Abmelden")
	last_line = "Herr Aydin hat sich neu angemeldet."


## Zugriff mit den Gruppen des Kerberos-Tickets: wie Kundendomaene.zugriff(), aber mit dem Stand des Tickets.
func _zugriff_ticket() -> String:
	var fr = domaene.freigabe_daten(GRUPPE)
	if fr == null:
		return "Kein Zugriff"
	var wer: Array = ticket_gruppen + ["Domänen-Benutzer", SAM]
	var best := "Kein Zugriff"
	for e in fr[3]:
		if e[0] in wer and Kundendomaene.RANG[e[1]] > Kundendomaene.RANG[best]:
			best = e[1]
	var grenze: String = Kundendomaene.FREIGABE_RECHTE[fr[4]]
	return grenze if Kundendomaene.RANG[grenze] < Kundendomaene.RANG[best] else best


func _geht() -> bool:
	return Kundendomaene.RANG[_zugriff_ticket()] >= Kundendomaene.RANG["Ändern"]


func cmd_eigen(prog: String, args: Array) -> Variant:
	var a := " ".join(args).to_lower()
	match prog:
		"whoami":
			if "/groups" in a:
				if not GRUPPE in token_gruppen and not whoami_alt:
					whoami_alt = true
					log_event("whoami /groups: Sekretariat fehlt im Token (Anmeldung %s)" % ANMELDUNG)
				var s := "GRUPPENINFORMATIONEN\n--------------------\n\nGruppenname                                Typ\n"
				for g in ["Jeder", "VORDEFINIERT\\Benutzer", "NT-AUTORITÄT\\Authentifizierte Benutzer", "KANZLEI-BERG\\Domänen-Benutzer"]:
					s += "%-42s Bekannte Gruppe\n" % g
				for g in token_gruppen:
					s += "%-42s Gruppe\n" % ("KANZLEI-BERG\\" + str(g))
				return s
			return "kanzlei-berg\\" + SAM
		"klist":
			if "purge" in a:
				Game.add_time(3)
				ticket_gruppen = _aktuelle_gruppen()
				ticket_zeit = _uhr()
				if GRUPPE in ticket_gruppen and not purge:
					purge = true
					log_event("klist purge: Kerberos-Tickets gelöscht, neues TGT mit Gruppe Sekretariat")
				return "Aktuelle Anmelde-ID ist 0:0x3e7a1\n\tAlle Tickets werden gelöscht:\n\tTickets wurden gelöscht!"
			if not klist_gesehen:
				klist_gesehen = true
				log_event("klist: Ticket vom %s" % ticket_zeit)
			return "Aktuelle Anmelde-ID ist 0:0x3e7a1\n\nZwischengespeicherte Tickets: (2)\n\n#0>\tClient: %s @ KANZLEI-BERG.LOCAL\n\tServer: krbtgt/KANZLEI-BERG.LOCAL @ KANZLEI-BERG.LOCAL\n\tStartzeit: %s\n\tEndzeit: %s (+10 h)\n\n#1>\tClient: %s @ KANZLEI-BERG.LOCAL\n\tServer: cifs/SRV-DC01.kanzlei-berg.local @ KANZLEI-BERG.LOCAL\n\tStartzeit: %s" % [SAM, ticket_zeit, ticket_zeit, SAM, ticket_zeit]
		"logoff":
			_abmelden_os()
			return ""
		"net":
			if args.size() >= 1 and str(args[0]).to_lower() == "use":
				if args.size() < 3:
					return "Neue Verbindungen werden gespeichert.\n\nStatus  Lokal  Remote\n-----------------------------------------\nOK      G:     \\\\SRV-DC01\\Ablage\nOK      B:     \\\\SRV-DC01\\Buchhaltung\nDer Befehl wurde erfolgreich ausgeführt."
				if not FREIGABE in a:
					return "Systemfehler 67 aufgetreten.\n\nDer Netzwerkname wurde nicht gefunden."
				if not _geht():
					if not fehler_gesehen:
						fehler_gesehen = true
						log_event("net use S: Systemfehler 5 (Zugriff verweigert)")
					return "Systemfehler 5 aufgetreten.\n\nZugriff verweigert"
				if not getestet:
					getestet = true
					log_event("Funktionstest: net use S: erfolgreich")
				return "Der Befehl wurde erfolgreich ausgeführt."
	return null


func _abmelden_os() -> void:
	var os: FensterOS = Game.hud.bildschirm.os if Game.hud and Game.hud.bildschirm else null
	if os:
		os.abmelden()
	else:
		os_abgemeldet()


func zugriff_geprueft(sam: String, freigabe: String, z: String) -> void:
	if sam == SAM and freigabe == GRUPPE and Kundendomaene.RANG[z] >= Kundendomaene.RANG["Ändern"] and not mitglied_geprueft:
		mitglied_geprueft = true
		log_event("Effektiver Zugriff o.aydin auf Sekretariat: %s (Server-Seite stimmt)" % z)


func ad_geaendert(art: String, sam: String, detail: String) -> void:
	if art == "NTFS" and sam == GRUPPE and (SAM in detail or "Jeder" in detail) and not einzelrecht:
		einzelrecht = true
		malus.append([-10, "Einzelrecht statt Gruppe: %s auf Sekretariat." % detail])
	if art == "Gruppe hinzugefügt" and sam == SAM and detail == GRUPPE:
		neu_gesteckt = true


func informieren_text() -> String:
	return "Hinweis: nach Gruppenänderungen ab- und anmelden"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Ach, deshalb sagt die Hotline immer „einmal abmelden“! Danke."
	log_event("Kunde informiert (neue Gruppe wirkt erst nach neuer Anmeldung)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return whoami_alt or klist_gesehen or neu_angemeldet or purge


func _neues_ticket() -> bool:
	return GRUPPE in ticket_gruppen


func admin_ziel() -> String:
	if not fehler_gesehen and not _neues_ticket():
		return "Am PC von Herrn Aydin: net use S: %s – Meldung lesen." % FREIGABE
	if not _neues_ticket():
		return "Server-Seite prüfen (Gruppe, Effektiver Zugriff), dann am PC: whoami /groups – welche Gruppen kennt die Anmeldung?"
	if not getestet:
		return "Prüfen: net use S: %s" % FREIGABE
	return "Ticket [N], Rückmeldung am Tresen."


func admin_tipp() -> String:
	if not fehler_gesehen:
		return "In der Eingabeaufforderung: net use S: %s" % FREIGABE
	if not mitglied_geprueft and not whoami_alt:
		return "fsmgmt.msc /computer=SRV-DC01 > Sekretariat > Berechtigungen > Effektiver Zugriff für o.aydin. Stimmt der Server, liegt es am PC."
	if not _neues_ticket():
		return "Gruppen stehen im Ticket der Anmeldung (whoami /groups, klist). Neues Ticket: abmelden (shutdown /l) oder klist purge."
	return "net use S: erneut – dann Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return whoami_alt and (mitglied_geprueft or fehler_gesehen)
		"einzel":
			return einzelrecht
		"inst":
			return neu_angemeldet or purge
		"test1":
			return getestet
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
	var bronze: bool = _geht()
	var sauber: bool = (neu_angemeldet or purge) and not einzelrecht
	var silver: bool = bronze and sauber and getestet and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and whoami_alt and mitglied_geprueft and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Herr Aydin erreicht \\\\SRV-DC01\\Sekretariat"],
		[sauber, "Über die Gruppe gelöst (neues Ticket, kein Einzelrecht)"],
		[getestet, "Funktionstest: net use S: erfolgreich"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[whoami_alt and mitglied_geprueft and doc.get("befund", false), "Sonderleistung: Server-Seite geprüft, alter Token mit whoami belegt und dokumentiert"],
		[informed, "Kunde informiert"],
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
	var s := "Fragen: was geht nicht (nur S:), wer hat wann berechtigt (vor einer Stunde), neu angemeldet? (nein, seit 07:58). "
	s += "Server-Seite: dsa.msc zeigt die Gruppe Sekretariat, Effektiver Zugriff = Ändern – der Server ist richtig eingestellt. "
	s += "Am PC: net use S: \\\\srv-dc01\\sekretariat = Systemfehler 5. whoami /groups: Sekretariat fehlt – das Zugriffstoken und das Kerberos-Ticket (klist) stammen von der Anmeldung um 07:58. "
	s += "Lösung: abmelden und neu anmelden (shutdown /l), danach net use S: erfolgreich. klist purge wirkt für Netzwerkzugriffe ebenfalls sofort. "
	s += "Kein Einzelrecht für o.aydin, keine Gruppe neu stecken. Ticket, Kunden informieren: nach Gruppenänderungen einmal ab- und anmelden."
	return s
