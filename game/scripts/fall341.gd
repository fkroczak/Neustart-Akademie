class_name Fall341
extends FallAdmin
## Auftrag 3.41: „Messadapter geht nach jedem Update nicht mehr“ – Am Werkstatt-PC (Werkbank 2) hängt der fiktive
## KronDiag-Messadapter KM-200. Fenster Update liefert einen generischen Treiber 1.9 (oem23.inf), der nach jeder
## Updatesuche bzw. jedem Neustart den Herstellertreiber 2.4 (oem17.inf, Paket unter C:\Treiber\kronmess) ersetzt;
## `krondiag /messen` scheitert dann. Methode: `pnputil /enum-devices /connected` (Treiber oem23.inf),
## `pnputil /enum-drivers` (zwei Pakete), Richtlinie „Keine Treiber mit Qualitätsupdates“
## (`reg add HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate /v ExcludeWUDriversInQualityUpdate /t REG_DWORD
## /d 1 /f`), `pnputil /delete-driver oem23.inf /uninstall` (ohne /uninstall: in Verwendung), ggf.
## `pnputil /add-driver C:\Treiber\kronmess\kronmess.inf /install`, Neustart und erneut messen. Nur den Treiber neu
## installieren hält bis zum nächsten Start (Bronze); Falle: Dienst wuauserv deaktivieren (keine Sicherheitsupdates),
## Fangfrage: Treiber von einer Download-Seite. Fehlerbild: os-treiber-update. Koordinaten: Werkbank 2.

const POLICY := "hklm\\software\\policies\\microsoft\\windows\\windowsupdate"

const FRAGEN_341 := [
	{"id": "was", "frage": "Was meldet KronDiag genau?",
		"antwort": "„Messadapter antwortet nicht“. Dann installiert Jonas den Treiber neu, und eine Woche später ist es wieder kaputt.",
		"notiz": "KronDiag: Messadapter antwortet nicht; Neuinstallation hilft nur bis zum nächsten Mal."},
	{"id": "wann", "frage": "Wann geht es immer wieder kaputt?",
		"antwort": "Meistens am Morgen nach dem Patchday. Da hat der PC über Nacht Updates installiert.",
		"notiz": "Nach Updates bzw. Neustart wieder defekt – Fenster Update ersetzt den Treiber?"},
	{"id": "version", "frage": "Welche Treiberversion verlangt der Hersteller?",
		"antwort": "Laut Datenblatt mindestens 2.4. Das Paket liegt unter C:\\Treiber\\kronmess.",
		"notiz": "Hersteller: Treiber ab 2.4, Paket unter C:\\Treiber\\kronmess."},
	# Fangfrage
	{"id": "download", "falle": true, "frage": "Ich hole mir den neuesten Treiber von einer Treiber-Download-Seite.",
		"antwort": "Wir haben doch das Paket vom Hersteller. Wer weiß, was auf so einer Seite noch mitkommt.",
		"notiz": "Falle: Treiber aus unbekannter Quelle."},
]

const ZEILEN_341 := [
	{"id": "fa", "text": "Auftrag: KronDiag-Messadapter KM-200 fällt nach Updates immer wieder aus"},
	{"id": "befund", "text": "Befund: Fenster Update ersetzt Herstellertreiber 2.4 (oem17.inf) durch generischen 1.9 (oem23.inf)"},
	{"id": "dienst", "text": "Dienst Fenster Update deaktiviert"},
	{"id": "inst", "text": "Richtlinie „Keine Treiber mit Qualitätsupdates“ gesetzt, oem23.inf entfernt, Treiber 2.4 aktiv"},
	{"id": "test1", "text": "Test: nach Neustart Treiber 2.4 aktiv, krondiag /messen erfolgreich"},
	{"id": "kunde", "text": "Meister informiert: Treiber für Spezialgeräte nicht über Fenster Update"},
]

var aktiv := "oem23.inf"
var store := ["oem17.inf", "oem23.inf"]
var policy := false
var dienst_aus := false
var befund_dev := false
var befund_store := false
var befund_fehler := false
var neustart_seit_fix := false
var test_ok := false
var gegenprobe := false


func _init() -> void:
	last_line = "Der Messadapter an Werkbank 2 ist schon wieder tot. Jonas installiert jedes Mal den Treiber neu – kannst du das bitte endlich dauerhaft lösen?"


func auftrag_id() -> String:
	return "3.41"


func titel() -> String:
	return "Auftrag 3.41: „Messadapter geht nach jedem Update nicht mehr“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_341


func ticket_zeilen() -> Array:
	return ZEILEN_341


func ticket_nr() -> String:
	return "#20261224-341"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder misst mit dem KronDiag-Adapter Netzteile und Akkus durch.", "farbe": Color(0.25, 0.35, 0.3)}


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




func version() -> String:
	return "2.4.0.0" if aktiv == "oem17.inf" else ("1.9.0.0" if aktiv == "oem23.inf" else "")


## Beim Start sucht Fenster Update nach Treibern; ohne Richtlinie kommt oem23.inf zurück, und PnP wählt es.
func on_os_started() -> void:
	super()
	var vorher := aktiv
	if not policy and not dienst_aus and not "oem23.inf" in store:
		store.append("oem23.inf")
		log_event("Fenster Update: generischen Treiber 1.9 wieder heruntergeladen")
	if "oem23.inf" in store:
		aktiv = "oem23.inf"
	elif "oem17.inf" in store:
		aktiv = "oem17.inf"
	else:
		aktiv = ""
	if vorher != aktiv:
		log_event("Neustart: Messadapter nutzt %s" % (aktiv if aktiv != "" else "keinen Treiber"))
	neustart_seit_fix = _behoben()
	test_ok = false


func _stabil() -> bool:
	return aktiv == "oem17.inf" and (policy and not "oem23.inf" in store)


func _behoben() -> bool:
	return _stabil() and not dienst_aus


func _drivers() -> String:
	var t := "Microsoft-PnP-Dienstprogramm\n"
	if "oem17.inf" in store:
		t += "\nVeröffentlichter Name:    oem17.inf\nOriginalname:            kronmess.inf\nAnbietername:            Kronwerk Messtechnik\nKlassenname:             Ports (COM & LPT)\nTreiberversion:          03/14/2026 2.4.0.0\nSignaturgebername:       Fenster Hardware Compatibility Publisher\n"
	if "oem23.inf" in store:
		t += "\nVeröffentlichter Name:    oem23.inf\nOriginalname:            usbser_km.inf\nAnbietername:            Fenster Update (generisch)\nKlassenname:             Ports (COM & LPT)\nTreiberversion:          11/02/2026 1.9.0.0\nSignaturgebername:       Fenster Hardware Compatibility Publisher\n"
	return t


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if p == "krondiag" and "/messen" in al:
		Game.add_time(40, "messen")
		if aktiv != "oem17.inf":
			if not befund_fehler:
				befund_fehler = true
				log_event("krondiag /messen: Messadapter antwortet nicht (Treiber %s)" % version())
			return "KronDiag 6.2 – Messung\nSuche Messadapter KM-200 … gefunden an COM4\nFEHLER: Messadapter antwortet nicht.\nTreiber %s – benötigt wird 2.4 oder höher." % (version() if aktiv != "" else "(keiner)")
		if _behoben():
			if not test_ok:
				test_ok = true
				log_event("krondiag /messen erfolgreich")
			if neustart_seit_fix and not gegenprobe:
				gegenprobe = true
				log_event("Gegenprobe nach Neustart: Messung erfolgreich")
		return "KronDiag 6.2 – Messung\nSuche Messadapter KM-200 … gefunden an COM4 (Treiber 2.4.0.0)\nKanal 1  +12 V   12,04 V\nKanal 2  +5 V     5,02 V\nKanal 3  +3,3 V   3,31 V\nMessung abgeschlossen."
	if p == "pnputil":
		Game.add_time(8, "sicht")
		if al.begins_with("/enum-drivers"):
			if store.size() > 1 and not befund_store:
				befund_store = true
				log_event("pnputil /enum-drivers: oem17.inf 2.4 und oem23.inf 1.9")
			return _drivers()
		if al.begins_with("/enum-devices"):
			if aktiv == "oem23.inf" and not befund_dev:
				befund_dev = true
				log_event("pnputil /enum-devices: KM-200 mit oem23.inf (1.9)")
			return "Microsoft-PnP-Dienstprogramm\n\nInstanz-ID:              USB\\VID_1F2A&PID_0200\\KM200-0815\nGerätebeschreibung:      KronDiag-Messadapter KM-200 (COM4)\nKlassenname:             Ports\nStatus:                  Gestartet\nTreibername:             %s\nTreiberversion:          %s" % [aktiv if aktiv != "" else "(keiner)", version()]
		if al.begins_with("/delete-driver"):
			var inf := ""
			for x in ["oem17.inf", "oem23.inf"]:
				if x in al:
					inf = x
			if inf == "" or not inf in store:
				return "Fehler beim Löschen des Treiberpakets: Das Treiberpaket wurde nicht gefunden."
			if inf == aktiv and not "/uninstall" in al and not "/force" in al:
				return "Fehler beim Löschen des Treiberpakets: Mindestens ein Gerät ist derzeit mit der angegebenen INF-Datei installiert."
			store.erase(inf)
			if inf == aktiv:
				aktiv = "oem17.inf" if "oem17.inf" in store else ("oem23.inf" if "oem23.inf" in store else "")
			test_ok = false
			neustart_seit_fix = false
			log_event("pnputil /delete-driver %s (aktiv jetzt: %s)" % [inf, aktiv if aktiv != "" else "keiner"])
			return "Microsoft-PnP-Dienstprogramm\nTreiberpaket wurde erfolgreich deinstalliert.\nTreiberpaket wurde erfolgreich gelöscht."
		if al.begins_with("/add-driver"):
			if not "c:\\treiber\\kronmess" in al:
				return "Fehler: Die angegebene Datei wurde nicht gefunden."
			if not "oem17.inf" in store:
				store.append("oem17.inf")
			if "/install" in al:
				aktiv = "oem17.inf"
			test_ok = false
			neustart_seit_fix = false
			log_event("pnputil /add-driver kronmess.inf%s" % (" /install" if "/install" in al else ""))
			return "Microsoft-PnP-Dienstprogramm\nTreiberpaket wird hinzugefügt: kronmess.inf\nTreiberpaket wurde erfolgreich hinzugefügt.\nVeröffentlichter Name: oem17.inf%s" % ("\nTreiberpaket auf Geräten installiert." if "/install" in al else "")
		return "Ungültige Syntax. pnputil /enum-drivers | /enum-devices | /add-driver | /delete-driver"
	if p == "dir" and "c:\\treiber" in al:
		Game.add_time(4, "sicht")
		return " Verzeichnis von C:\\Treiber\\kronmess\n\n14.03.2026  09:00            12.880 kronmess.inf\n14.03.2026  09:00            41.216 kronmess.sys\n14.03.2026  09:00            10.402 kronmess.cat\n               3 Datei(en)"
	if p == "reg" and POLICY in al:
		Game.add_time(8, "sicht")
		if al.begins_with("query"):
			if not policy:
				return "FEHLER: Der angegebene Registrierungsschlüssel bzw. Wert wurde nicht gefunden."
			return "\nHKEY_LOCAL_MACHINE\\SOFTWARE\\Policies\\Microsoft\\Windows\\WindowsUpdate\n    ExcludeWUDriversInQualityUpdate    REG_DWORD    0x1"
		if al.begins_with("add") and "excludewudriversinqualityupdate" in al:
			var i := al.find("/d ")
			policy = i >= 0 and al.substr(i + 3).strip_edges().get_slice(" ", 0) in ["1", "0x1"]
			log_event("Richtlinie ExcludeWUDriversInQualityUpdate = %d" % (1 if policy else 0))
			return "Der Vorgang wurde erfolgreich beendet."
		if al.begins_with("delete"):
			policy = false
			return "Der Vorgang wurde erfolgreich beendet."
		return "FEHLER: Ungültige Syntax."
	if p == "sc" and "wuauserv" in al:
		Game.add_time(6, "sicht")
		if al.begins_with("config") and "start=" in al:
			var aus := "disabled" in al
			if aus and not dienst_aus:
				malus.append([-10, "Dienst Fenster Update deaktiviert: Der PC bekommt keine Sicherheitsupdates mehr."])
				log_event("sc config wuauserv start= disabled (Falle)")
			dienst_aus = aus
			return "[SC] ChangeServiceConfig ERFOLG"
		if al.begins_with("query") or al.begins_with("qc"):
			return "SERVICE_NAME: wuauserv\n        START_TYPE         : %s" % ("4   DISABLED" if dienst_aus else "3   DEMAND_START")
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func informieren_text() -> String:
	return "Meister informieren (Treiber kommen nicht mehr über Fenster Update)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Sicherheitsupdates laufen weiter, nur Treiber holt sich Fenster nicht mehr selbst. Das ist mir recht – dann bleibt der Adapter, wie er ist."
	log_event("Meister informiert (Treiber nicht über Fenster Update)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_dev and befund_store


func admin_ziel() -> String:
	if not befund_fehler:
		return "cmd: krondiag /messen (Fehler nachstellen)"
	if not befund_dev:
		return "cmd: pnputil /enum-devices /connected"
	if not befund_store:
		return "cmd: pnputil /enum-drivers"
	if not policy:
		return "reg add HKLM\\SOFTWARE\\Policies\\Microsoft\\Windows\\WindowsUpdate /v ExcludeWUDriversInQualityUpdate /t REG_DWORD /d 1 /f"
	if "oem23.inf" in store:
		return "pnputil /delete-driver oem23.inf /uninstall"
	if aktiv != "oem17.inf":
		return "pnputil /add-driver C:\\Treiber\\kronmess\\kronmess.inf /install"
	if not gegenprobe:
		return "Neu starten (shutdown /r /t 0), dann krondiag /messen"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	if Game.pc.state == OfficePC.S.OFF:
		return "Werkstatt-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_store:
		return "Welcher Treiber steckt gerade am Gerät, und welche Pakete liegen im Treiberspeicher? pnputil zeigt beides."
	if not policy:
		return "Fenster Update darf Sicherheitsupdates liefern, aber keine Treiber: Dafür gibt es eine Richtlinie (ExcludeWUDriversInQualityUpdate)."
	return "Solange oem23.inf im Treiberspeicher liegt, nimmt PnP es beim nächsten Start wieder."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"dienst":
			return dienst_aus
		"inst":
			return _behoben()
		"test1":
			return gegenprobe and _behoben()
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
	var bronze: bool = aktiv == "oem17.inf"
	var silver: bool = _behoben() and test_ok and gegenprobe and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and asked.has("wann") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Herstellertreiber 2.4 aktiv"],
		[_behoben(), "Dauerhaft: Richtlinie gesetzt, oem23.inf entfernt, Fenster Update läuft weiter"],
		[gegenprobe, "Funktionstest nach Neustart: Messung erfolgreich"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Gerätetreiber und Treiberspeicher belegt"],
		[asked.has("wann"), "Zusammenhang mit Updates erfragt"],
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
	var s := "Fragen: was meldet KronDiag, wann geht es kaputt (nach Updates), welche Version verlangt der Hersteller. Keinen Treiber von Download-Seiten. "
	s += "cmd: krondiag /messen; pnputil /enum-devices /connected – oem23.inf 1.9; pnputil /enum-drivers – oem17.inf 2.4 und oem23.inf 1.9. "
	s += "reg add HKLM\\SOFTWARE\\Policies\\Microsoft\\Windows\\WindowsUpdate /v ExcludeWUDriversInQualityUpdate /t REG_DWORD /d 1 /f; "
	s += "pnputil /delete-driver oem23.inf /uninstall (Gerät fällt auf oem17.inf zurück); Dienst Fenster Update nicht abschalten. Neustart, krondiag /messen. Ticket, Meister informieren."
	return s
