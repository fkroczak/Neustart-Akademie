class_name Fall431
extends FallAdmin
## Auftrag 4.31: „Mein Desktop ist leer, alle Dateien weg“ – Frau Lorenz (Kanzlei Berg) wird an ihrem PC (Admin-PC auf
## Werkbank 2 spielt den Kanzlei-PC) mit einem temporären Profil angemeldet: Sie hat den PC gestern während der Updates
## am Schalter ausgemacht, das Profil ließ sich nicht laden. Ihre Dateien liegen unverändert in C:\Users\s.lorenz.
## Methode: Meldung und Ereignis 1511 lesen, echo %userprofile% (C:\Users\TEMP), dir C:\Users (Ordner noch da),
## regedit > ProfileList: Schlüssel exportieren, den Schlüssel ohne .bak löschen, .bak umbenennen, State und RefCount
## auf 0, neu starten, prüfen. Fallen: den .bak-Schlüssel löschen (Zuordnung weg, neues leeres Profil), Dateien in ein
## neues Profil kopieren. Fehlerkatalog: os-temp-profil. Keine Koordinaten.

const BENUTZER := "s.lorenz"
const SID := "S-1-5-21-2087340615-1630982245-3817105472-1107"
const ORDNER := "C:\\Users\\s.lorenz"

const FRAGEN_431 := [
	{"id": "was", "frage": "Was sehen Sie nach der Anmeldung?",
		"antwort": "Einen leeren Desktop mit Standardbild, und unten kam eine Meldung mit „temporäres Profil“. Alle meine Dateien sind weg!",
		"notiz": "Nach der Anmeldung: leerer Desktop, Meldung „temporäres Profil“."},
	{"id": "seit", "frage": "Was ist vorher passiert?",
		"antwort": "Gestern Abend hat er beim Herunterfahren ewig „Updates werden installiert“ angezeigt. Ich habe ihn dann am Schalter ausgemacht.",
		"notiz": "PC während der Update-Installation hart ausgeschaltet: Profil wurde beim nächsten Start nicht geladen."},
	{"id": "gespeichert", "frage": "Haben Sie seit heute früh etwas Neues gespeichert?",
		"antwort": "Ja, einen Brief auf dem Desktop. Ist der jetzt auch weg?",
		"notiz": "Im TEMP-Profil gespeicherter Brief geht beim Abmelden verloren: vorher sichern (z. B. nach C:\\Users\\Public)."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Soll ich Ihnen einfach ein neues Profil anlegen und die Dateien rüberkopieren?",
		"antwort": "Wenn das schneller geht … aber dann sind meine Einstellungen und Signaturen weg, oder?",
		"notiz": "Falle: Neues Profil verliert Einstellungen, Signaturen, Verknüpfungen. Die Zuordnung reparieren genügt."},
]

const ZEILEN_431 := [
	{"id": "fa", "text": "Anfrage: s.lorenz meldet leeren Desktop, Meldung „temporäres Profil“"},
	{"id": "befund", "text": "Befund: Ereignis 1511, %userprofile% = C:\\Users\\TEMP, Ordner C:\\Users\\s.lorenz vorhanden, ProfileList mit SID.bak"},
	{"id": "export", "text": "ProfileList vor der Änderung exportiert"},
	{"id": "reparatur", "text": "ProfileList repariert: Schlüssel ohne .bak gelöscht, .bak umbenannt, State und RefCount auf 0"},
	{"id": "neuprofil", "text": "Neues Profil angelegt und Dateien kopiert"},
	{"id": "daten", "text": "Daten aus der Sicherung zurückgespielt"},
	{"id": "test", "text": "Neustart: Anmeldung mit eigenem Profil, %userprofile% = C:\\Users\\s.lorenz, Dateien da"},
	{"id": "kunde", "text": "Frau Lorenz informiert: PC während Updates nicht ausschalten, Brief vom TEMP-Desktop gesichert"},
]

var profile: ProfilListe
var temp_aktiv := true
var meldung_gesehen := false
var pfad_geprueft := false      ## echo %userprofile% im TEMP-Profil
var ordner_gesehen := false     ## dir C:\Users
var export_vorher := false
var geaendert := false
var bak_geloescht := false
var neu_profil := false         ## nach dem Start ohne Zuordnung: leeres neues Profil
var brief_gesichert := false
var brief_verloren := false
var test_ok := false
var starts := 0


func _init() -> void:
	last_line = "Lorenz, Kanzlei Berg. Ich bringe meinen PC – nach dem Anmelden ist alles weg, der Desktop ist leer!"


func auftrag_id() -> String:
	return "4.31"


func titel() -> String:
	return "Auftrag 4.31: „Desktop leer, alle Dateien weg“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_431


func ticket_zeilen() -> Array:
	return ZEILEN_431


func ticket_nr() -> String:
	return "#20261222-431"


func kunde() -> Dictionary:
	return {"name": "Frau Lorenz", "kuerzel": "SL", "rolle": "Kanzlei Berg · Sekretariat",
		"info": "Sabine Lorenz arbeitet im Sekretariat der Kanzlei Berg. Seit heute früh ist ihr Desktop leer.", "farbe": Color(0.35, 0.42, 0.3)}


func domaene_bauen() -> Kundendomaene:
	ad_geoeffnet_flag = true   # Arbeit am PC selbst
	return Kundendomaene.neu()


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	super(pc, c13)
	pc.os_benutzer = BENUTZER
	profile = ProfilListe.beschaedigt(BENUTZER, SID)


func profilliste() -> ProfilListe:
	return profile


func _os() -> FensterOS:
	return Game.hud.bildschirm.os if Game.hud and Game.hud.bildschirm else null


func on_os_started() -> void:
	super()
	starts += 1
	if starts > 1 and temp_aktiv and not brief_gesichert and not brief_verloren:
		brief_verloren = true
		log_event("Neustart im TEMP-Profil: Der heute gespeicherte Brief ist verloren")
	var pfad := profile.profil_fuer(SID)
	if pfad == "":
		# Zuordnung gelöscht: Fenster OS legt ein neues, leeres Profil an
		neu_profil = true
		temp_aktiv = false
		pfad = ORDNER + ".KANZLEI-BERG"
		profile.schluessel.append({"name": SID, "werte": {"ProfileImagePath": pfad, "State": 0, "RefCount": 0}})
	else:
		temp_aktiv = pfad.ends_with("TEMP")
	var os := _os()
	if os == null:
		return
	if temp_aktiv:
		os.ereignis("Warnung", "Benutzerprofildienst", 1511, "Das lokale Profil von KANZLEI-BERG\\s.lorenz wurde nicht gefunden. Sie werden mit einem temporären Profil angemeldet. Änderungen an diesem Profil gehen beim Abmelden verloren.")
		os.meldung.call_deferred("Temporäres Profil", "Sie wurden mit einem temporären Profil angemeldet.\nSie können nicht auf Ihre Dateien zugreifen, und Dateien, die in diesem Profil erstellt werden, werden beim Abmelden gelöscht. Melden Sie sich ab, und versuchen Sie es später erneut.", "warnung")
	elif neu_profil:
		os.meldung.call_deferred("Willkommen", "Ihr Benutzerprofil wird vorbereitet … Der Desktop ist leer: Es wurde ein neues Profil %s angelegt." % pfad, "info")


func temp_meldung_gelesen() -> void:
	meldung_gesehen = true


func cmd_eigen(prog: String, args: Array) -> Variant:
	var a := " ".join(args)
	match prog:
		"echo":
			if "%userprofile%" in a:
				var p := "C:\\Users\\TEMP" if temp_aktiv else profile.profil_fuer(SID)
				if temp_aktiv:
					pfad_geprueft = true
				elif p == ORDNER and starts > 1 and not neu_profil:
					test_ok = true
					log_event("Test: %userprofile% = " + p)
				add_time(5)
				return p
		"dir":
			if a.begins_with("c:\\users"):
				ordner_gesehen = true
				add_time(10)
				var z := " Verzeichnis von C:\\Users\n\n22.12.2026  08:02    <DIR>          .\n15.03.2024  09:10    <DIR>          Public\n21.12.2026  17:48    <DIR>          s.lorenz\n"
				if temp_aktiv:
					z += "22.12.2026  08:02    <DIR>          TEMP\n"
				if neu_profil:
					z += "22.12.2026  10:15    <DIR>          s.lorenz.KANZLEI-BERG\n"
				return z + "               0 Datei(en)\n   (s.lorenz: 14 862 Dateien, 18,4 GB – Desktop, Dokumente, Signaturen)"
		"copy", "move":
			if "desktop" in a and temp_aktiv:
				brief_gesichert = true
				add_time(20)
				log_event("Brief vom TEMP-Desktop nach C:\\Users\\Public gesichert")
				return "        1 Datei(en) kopiert."
	return null


func registrierung_geaendert(art: String, name: String, _detail: String) -> void:
	if art == "Exportiert":
		if not geaendert:
			export_vorher = true
		return
	geaendert = true
	if art == "Gelöscht" and name.ends_with(".bak"):
		bak_geloescht = true
		malus.append([-20, "Schlüssel %s gelöscht: Die Zuordnung zum Profilordner ist weg, Fenster OS legt ein leeres neues Profil an." % name])


func _repariert() -> bool:
	return profile.profil_fuer(SID) == ORDNER and profile.finde(SID + ".bak") == null


func _behoben() -> bool:
	return _repariert() and starts > 1 and not temp_aktiv and not neu_profil


func _ursache_bekannt() -> bool:
	return true


func informieren_text() -> String:
	return "Hinweis: während Updates nicht ausschalten"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Verstanden: Wenn „Updates werden installiert“ steht, lasse ich ihn einfach laufen. Und der Brief ist wirklich noch da?"
	log_event("Frau Lorenz informiert (nicht während Updates ausschalten)")
	talk_customer()


func admin_ziel() -> String:
	if temp_aktiv and not (pfad_geprueft and ordner_gesehen):
		return "Am PC: Welches Profil ist geladen? cmd: echo %userprofile%, dir C:\\Users."
	if temp_aktiv and not brief_gesichert:
		return "Brief vom TEMP-Desktop sichern: copy desktop\\brief.docx C:\\Users\\Public."
	if not _repariert():
		return "Win+R > regedit: ProfileList – exportieren, Schlüssel ohne .bak löschen, .bak umbenennen, State/RefCount 0."
	if not _behoben():
		return "Neu starten (shutdown /r /t 0), dann echo %userprofile% prüfen."
	if not test_ok:
		return "cmd: echo %userprofile% – eigener Profilordner?"
	return "Ticket [N], Hinweis an Frau Lorenz, Rückmeldung."


func admin_tipp() -> String:
	if temp_aktiv and not pfad_geprueft:
		return "Ein leerer Desktop heißt nicht, dass die Daten weg sind. Welcher Profilordner ist gerade geladen?"
	if not _repariert():
		return "Zwei Schlüssel mit derselben SID, einer mit .bak: Der .bak-Schlüssel zeigt auf das echte Profil. Den anderen löschen, .bak umbenennen."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return pfad_geprueft and ordner_gesehen
		"export":
			return export_vorher
		"reparatur":
			return _repariert()
		"neuprofil":
			return neu_profil
		"daten":
			return false
		"test":
			return test_ok
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("reparatur", false) and doc.get("test", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var silver: bool = bronze and test_ok and doc_core and false_claims.is_empty() and not bak_geloescht
	var gold: bool = silver and export_vorher and doc.get("export", false) and pfad_geprueft and ordner_gesehen and doc.get("befund", false) \
		and brief_gesichert and asked.has("seit") and asked.has("gespeichert") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Eigenes Profil lädt wieder (ProfileList repariert, Neustart)"],
		[test_ok, "Funktionstest: %userprofile% = C:\\Users\\s.lorenz nach dem Neustart"],
		[doc_core, "Ticket: Anfrage, Reparatur und Test dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[export_vorher and pfad_geprueft and ordner_gesehen, "Sonderleistung: Befund belegt (TEMP, Ordner vorhanden) und Registrierung vorher gesichert"],
		[brief_gesichert, "Heute gespeicherten Brief vom TEMP-Desktop gerettet"],
		[informed, "Frau Lorenz informiert (nicht während Updates ausschalten)"],
		[in_time, "Innerhalb der Richtzeit (%s / %s)" % [mmss(game_time), mmss(richtzeit())]],
	]
	var points: int = {"gold": 100, "silber": 75, "bronze": 50, "keine": 0}[medal]
	for q in fragen():
		if asked.has(q["id"]) and not q.get("falle", false):
			points += 2
	if brief_verloren:
		points -= 10
	for m in malus:
		points += m[0]
	var aw := int(ceil(game_time / (AW_MINUTEN * 60.0)))
	return {"medal": medal, "criteria": crit, "false_claims": false_claims, "points": points,
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": 0, "time": game_time}


func _idealer_weg() -> String:
	var s := "Fragen stellen: PC gestern während der Updates ausgeschaltet, heute ein Brief auf dem TEMP-Desktop gespeichert. Kein neues Profil anlegen. "
	s += "cmd: echo %userprofile% zeigt C:\\Users\\TEMP, dir C:\\Users zeigt den unveränderten Ordner s.lorenz – die Daten sind da. Brief nach C:\\Users\\Public kopieren, bevor neu gestartet wird. "
	s += "regedit > ProfileList: erst exportieren. Die SID gibt es zweimal: Der Schlüssel ohne .bak zeigt auf TEMP – löschen; den .bak-Schlüssel umbenennen (Endung weg), State und RefCount auf 0. "
	s += "Neu starten, echo %userprofile% = C:\\Users\\s.lorenz. Hinweis: Während „Updates werden installiert“ nicht ausschalten. Ticket, Rückmeldung."
	return s
