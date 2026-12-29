class_name Fall342
extends FallAdmin
## Auftrag 3.42: „Datei lässt sich nicht löschen – von einem anderen Prozess verwendet“ – Am Werkstatt-PC (Werkbank 2)
## hängt der fiktive Scan-Dienst „KronScan Sync“ (Dienst ScanSync, scansync.exe) an einem fehlerhaften Lieferschein in
## C:\Scans und hält die Datei offen. Löschen und Umbenennen scheitern. Methode: `del` (Fehlermeldung), `openfiles
## /query` (Objektliste nicht aktiv), `openfiles /local on` (wirkt erst nach dem Neustart), Neustart, `openfiles /query
## /v` (scansync.exe), `tasklist /svc /fi "imagename eq scansync.exe"` (Dienst ScanSync), `net stop scansync`, `del`,
## `net start scansync`, `dir C:\Scans`, zum Schluss `openfiles /local off`. Bronze: Prozess mit `taskkill /f` beenden
## und nicht neu starten. Falle: Dienst deaktivieren (`sc config scansync start= disabled`). Fangfrage: Entsperr-Tool
## aus dem Internet. Fehlerbild: os-datei-gesperrt. Koordinaten: Werkbank 2.

const DATEI := "C:\\Scans\\Lieferschein_0815.pdf"

const FRAGEN_342 := [
	{"id": "was", "frage": "Was passiert beim Löschen?",
		"antwort": "„Die Aktion kann nicht abgeschlossen werden, da die Datei in einem anderen Programm geöffnet ist.“ Welches Programm, sagt er nicht. Offen hab ich nichts.",
		"notiz": "Lieferschein_0815.pdf in C:\\Scans lässt sich nicht löschen, Programm unbekannt."},
	{"id": "wann", "frage": "Was ist mit der Datei passiert, bevor das anfing?",
		"antwort": "Der Scanner hat gestern beim Scannen gestockt, dann kam die Datei kaputt an. Der Scan-Abgleich zeigt seitdem dauernd „Wird hochgeladen …“.",
		"notiz": "Scan gestern abgebrochen; Scan-Abgleich hängt seitdem beim Hochladen."},
	{"id": "neustart", "frage": "Haben Sie den PC schon neu gestartet?",
		"antwort": "Zweimal. Danach ging es wieder nicht.",
		"notiz": "Neustart hilft nicht – Dienst öffnet die Datei beim Start erneut."},
	# Fangfrage
	{"id": "tool", "falle": true, "frage": "Ich hole mir so ein Entsperr-Tool aus dem Internet.",
		"antwort": "Auf unseren Werkstatt-PC? Lieber nicht. Geht das nicht mit Bordmitteln?",
		"notiz": "Falle: Fremdsoftware statt Bordmittel."},
]

const ZEILEN_342 := [
	{"id": "fa", "text": "Auftrag: C:\\Scans\\Lieferschein_0815.pdf lässt sich nicht löschen (von anderem Prozess verwendet)"},
	{"id": "befund", "text": "Befund: openfiles /query – scansync.exe (Dienst ScanSync) hält die defekte Datei offen"},
	{"id": "aus", "text": "Dienst ScanSync deaktiviert"},
	{"id": "inst", "text": "Dienst ScanSync beendet, Datei gelöscht, Dienst wieder gestartet; Objektliste wieder aus"},
	{"id": "test1", "text": "Test: Datei weg, ScanSync läuft, neuer Scan wird übernommen"},
	{"id": "kunde", "text": "Meister informiert: hängenden Scan-Abgleich über den Dienst neu starten"},
]

var local_flag := false
var local_wirksam := false
var dienst_laeuft := true
var deaktiviert := false
var hart := false
var datei_da := true
var befund_del := false
var befund_proc := false
var befund_svc := false
var test_ok := false


func _init() -> void:
	last_line = "Ich krieg einen kaputten Lieferschein auf dem Werkstatt-PC nicht gelöscht. Werkbank 2. Der sagt nur „in einem anderen Programm geöffnet“."


func auftrag_id() -> String:
	return "3.42"


func titel() -> String:
	return "Auftrag 3.42: „Datei lässt sich nicht löschen – von einem anderen Prozess verwendet“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_342


func ticket_zeilen() -> Array:
	return ZEILEN_342


func ticket_nr() -> String:
	return "#20261224-342"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder scannt Lieferscheine am Werkstatt-PC ein.", "farbe": Color(0.25, 0.35, 0.3)}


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




## Beim Start wird das Kennzeichen wirksam; der Dienst startet (außer deaktiviert) und öffnet die hängende Datei erneut.
func on_os_started() -> void:
	super()
	local_wirksam = local_flag
	dienst_laeuft = not deaktiviert
	hart = false
	test_ok = false


func _gesperrt() -> bool:
	return datei_da and dienst_laeuft


func _behoben() -> bool:
	return not datei_da and dienst_laeuft and not deaktiviert


func cmd_eigen(prog: String, args: Array) -> Variant:
	var al := " ".join(args).to_lower()
	var p := prog.to_lower()
	if (p == "del" or p == "ren" or p == "erase") and "lieferschein_0815" in al:
		Game.add_time(6, "sicht")
		if not datei_da:
			return "Das System kann die angegebene Datei nicht finden."
		if _gesperrt():
			if not befund_del:
				befund_del = true
				log_event("%s: Datei von einem anderen Prozess verwendet" % p)
			return "%s\nDer Prozess kann nicht auf die Datei zugreifen, da sie von einem anderen Prozess verwendet wird." % DATEI
		if p == "ren":
			return "Umbenennen ist nicht nötig – Meister Schröder will die Datei loswerden."
		datei_da = false
		test_ok = false
		log_event("del: Lieferschein_0815.pdf gelöscht")
		return ""
	if p == "dir" and "c:\\scans" in al:
		Game.add_time(5, "sicht")
		var t := " Verzeichnis von C:\\Scans\n\n24.12.2026  08:12           412.004 Lieferschein_0814.pdf\n"
		if datei_da:
			t += "23.12.2026  16:47                 0 Lieferschein_0815.pdf\n"
		t += "24.12.2026  09:30           398.211 Lieferschein_0816.pdf\n"
		if _behoben():
			t += "24.12.2026  10:05           401.877 Lieferschein_0817.pdf\n"
			if not test_ok:
				test_ok = true
				log_event("dir C:\\Scans: Datei weg, neuer Scan übernommen")
		return t
	if p == "openfiles":
		Game.add_time(8, "sicht")
		if al.begins_with("/local"):
			if "on" in al.substr(6):
				local_flag = true
				log_event("openfiles /local on (wirkt nach Neustart)")
				return "INFO: Das globale Systemkennzeichen „Objektliste verwalten“ ist jetzt aktiviert.\nDie Änderung wird erst nach dem Neustart des Systems wirksam."
			if "off" in al.substr(6):
				local_flag = false
				log_event("openfiles /local off")
				return "INFO: Das globale Systemkennzeichen „Objektliste verwalten“ ist jetzt deaktiviert.\nDie Änderung wird erst nach dem Neustart des Systems wirksam."
			return "INFO: Das globale Systemkennzeichen „Objektliste verwalten“ ist %s." % ("aktiviert" if local_flag else "deaktiviert")
		if al.begins_with("/query"):
			if not local_wirksam:
				return "INFO: Das globale Systemkennzeichen „Objektliste verwalten“ muss aktiviert sein,\num lokal geöffnete Dateien anzuzeigen (openfiles /local on, danach Neustart).\n\nINFO: Keine freigegebenen Dateien remote geöffnet."
			var t := "\nDateien, die lokal geöffnet sind:\n---------------------------------\nID    Prozessname          Geöffnete Datei (Pfad\\ausführbare Datei)\n====  ===================  ===========================================\n"
			t += "12    explorer.exe         C:\\Windows\\explorer.exe\n36    krondiag.exe         C:\\Programme\\KronDiag\\logs\\diag.log\n"
			if _gesperrt():
				t += "872   scansync.exe         %s\n" % DATEI
				if not befund_proc:
					befund_proc = true
					log_event("openfiles /query: scansync.exe hält Lieferschein_0815.pdf")
			return t
		if al.begins_with("/disconnect"):
			return "INFO: Keine freigegebenen Dateien gefunden, die remote geöffnet sind.\n(/disconnect trennt nur Dateien, die über eine Freigabe geöffnet wurden.)"
		return null
	if p == "tasklist":
		Game.add_time(6, "sicht")
		if "scansync" in al or "/svc" in al:
			if dienst_laeuft and not befund_svc:
				befund_svc = true
				log_event("tasklist /svc: scansync.exe = Dienst ScanSync")
			if not dienst_laeuft:
				return "INFO: Es werden keine Aufgaben mit den angegebenen Kriterien ausgeführt."
			return "\nAbbildname                     PID Dienste\n========================= ======== ============================================\nscansync.exe                  4120 ScanSync"
		return null
	if p == "taskkill" and ("scansync" in al or "4120" in al):
		Game.add_time(5, "sicht")
		if not dienst_laeuft:
			return "FEHLER: Der Prozess wurde nicht gefunden."
		if not "/f" in al:
			return "FEHLER: Der Prozess mit PID 4120 konnte nicht beendet werden.\nUrsache: Dieser Prozess kann nur zwangsweise beendet werden (mit der Option /F)."
		dienst_laeuft = false
		hart = true
		test_ok = false
		log_event("taskkill /f scansync.exe (Dienst hart beendet)")
		return "ERFOLGREICH: Der Prozess mit PID 4120 wurde beendet."
	if (p == "net" and "scansync" in al) or (p == "sc" and "scansync" in al):
		Game.add_time(8, "sicht")
		if (p == "net" and al.begins_with("stop")) or (p == "sc" and al.begins_with("stop")):
			if not dienst_laeuft:
				return "Der Dienst ist nicht gestartet."
			dienst_laeuft = false
			test_ok = false
			log_event("net stop ScanSync")
			return "KronScan Sync wird beendet.\nKronScan Sync wurde erfolgreich beendet."
		if (p == "net" and al.begins_with("start")) or (p == "sc" and al.begins_with("start")):
			if deaktiviert:
				return "Systemfehler 1058 aufgetreten.\n\nDer angegebene Dienst kann nicht gestartet werden. Er ist deaktiviert oder nicht mit aktivierten Geräten verbunden."
			if dienst_laeuft:
				return "Der angeforderte Dienst wurde bereits gestartet."
			dienst_laeuft = true
			test_ok = false
			log_event("net start ScanSync")
			if datei_da:
				return "KronScan Sync wird gestartet.\nKronScan Sync wurde erfolgreich gestartet.\n(Abgleich: Lieferschein_0815.pdf wird hochgeladen …)"
			return "KronScan Sync wird gestartet.\nKronScan Sync wurde erfolgreich gestartet."
		if p == "sc" and al.begins_with("config") and "start=" in al:
			var aus := "disabled" in al
			if aus and not deaktiviert:
				malus.append([-10, "Dienst ScanSync deaktiviert: Scans werden nicht mehr übernommen."])
				log_event("sc config ScanSync start= disabled (Falle)")
			deaktiviert = aus
			return "[SC] ChangeServiceConfig ERFOLG"
		if p == "sc" and al.begins_with("query"):
			return "SERVICE_NAME: ScanSync\n        TYPE               : 10  WIN32_OWN_PROCESS\n        STATE              : %s" % ("4  RUNNING" if dienst_laeuft else "1  STOPPED")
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
	return "Meister informieren (Scan-Abgleich hing an der Datei)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Also hat sich der Scan-Abgleich an dem kaputten Lieferschein festgebissen. Wenn das wieder passiert: Dienst anhalten, Datei weg, Dienst starten. Notiert."
	log_event("Meister informiert (ScanSync)")
	talk_customer()


func _ursache_bekannt() -> bool:
	return befund_proc and befund_svc


func admin_ziel() -> String:
	if not befund_del:
		return "cmd: del C:\\Scans\\Lieferschein_0815.pdf (Fehler nachstellen)"
	if not befund_proc:
		if not local_flag:
			return "cmd: openfiles /query, ggf. openfiles /local on"
		if not local_wirksam:
			return "Neu starten: shutdown /r /t 0, danach openfiles /query"
		return "cmd: openfiles /query"
	if not befund_svc:
		return "cmd: tasklist /svc /fi \"imagename eq scansync.exe\""
	if datei_da:
		return "net stop scansync, dann del"
	if not dienst_laeuft:
		return "net start scansync"
	if not test_ok:
		return "Kontrolle: dir C:\\Scans"
	if local_flag:
		return "Aufräumen: openfiles /local off"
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
	if not befund_proc:
		return "openfiles zeigt auch lokal geöffnete Dateien – aber erst, wenn die Objektliste aktiviert ist und der PC neu gestartet wurde."
	return "Hinter scansync.exe steckt ein Dienst. Den sauber anhalten, nicht abschießen."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"aus":
			return deaktiviert
		"inst":
			return _behoben() and not local_flag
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
	var bronze: bool = not datei_da and not deaktiviert
	var silver: bool = _behoben() and test_ok and not local_flag and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and not hart and doc.get("befund", false) and asked.has("wann") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Defekte Datei gelöscht"],
		[_behoben(), "Dienst ScanSync läuft wieder (nicht deaktiviert)"],
		[test_ok, "Funktionstest: Datei weg, neuer Scan übernommen"],
		[not local_flag, "Objektliste wieder ausgeschaltet"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and not hart and doc.get("befund", false), "Sonderleistung: Prozess per openfiles gefunden, Dienst sauber angehalten"],
		[asked.has("wann"), "Vorgeschichte erfragt (abgebrochener Scan)"],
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
	var s := "Fragen: was passiert beim Löschen, was war vorher (Scan abgebrochen, Abgleich hängt), Neustart probiert (hilft nicht). Kein Entsperr-Tool. "
	s += "cmd: del – von anderem Prozess verwendet; openfiles /query – Objektliste aus; openfiles /local on, Neustart; openfiles /query – scansync.exe; tasklist /svc – Dienst ScanSync. "
	s += "net stop scansync, del C:\\Scans\\Lieferschein_0815.pdf, net start scansync, dir C:\\Scans; openfiles /local off. Dienst nicht deaktivieren. Ticket, Meister informieren."
	return s
