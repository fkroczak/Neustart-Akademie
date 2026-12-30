class_name Fall364
extends FallAdmin
## Auftrag 3.64: „Jonas kann die neuen Fotos im gemeinsamen Ordner nicht öffnen“ – Im Ordner C:\Gemeinsam\Fotos
## am Werkstatt-PC (beide arbeiten dort mit eigenem Konto) öffnet Jonas alte Bilder, neue aber nicht („Zugriff
## verweigert“). Der Meister hat in den Ordnereigenschaften „Inhalt verschlüsseln“ angehakt (Dateisystemverschlüsselung):
## alles, was er seither ablegt, ist mit seinem Zertifikat verschlüsselt. Die NTFS-Rechte stimmen. Methode: `icacls`
## (Jonas: Ändern), `cipher C:\Gemeinsam\Fotos` (Ordner und neue Dateien „E“), `cipher /c` auf eine Datei (nur
## werkstatt\schroeder kann entschlüsseln), `cipher /d /s:C:\Gemeinsam\Fotos` im Konto des Meisters (Ordner und Dateien
## entschlüsselt, neue bleiben unverschlüsselt); Test im Gespräch. Notlösung: nur eine Datei entschlüsseln (Bronze).
## Fallen: `takeown` (hilft nicht, −5), `icacls … /grant Jeder:F` (−10). Fehlerbild: os-efs-ordner.
## Koordinaten: Werkstatt-PC WB2.
const FRAGEN_364 := [
	{"id": "was", "frage": "Was passiert, wenn Jonas ein Foto öffnet?",
		"antwort": "Bei den neuen Fotos kommt „Zugriff verweigert“. Die vom Sommer gehen. Bei mir gehen alle.",
		"notiz": "Neue Dateien: Zugriff verweigert, nur für Jonas."},
	{"id": "seit", "frage": "Seit wann ist das so?",
		"antwort": "Seit Anfang Dezember. Da habe ich den Ordner „sicherer gemacht“, das hatte mir der Kunde Albers empfohlen.",
		"notiz": "Meister hat im Dezember etwas am Ordner geändert."},
	{"id": "symbol", "frage": "Sehen die Dateien im Explorer anders aus?",
		"antwort": "Jetzt wo du fragst: Die neuen haben so ein kleines Schloss am Symbol.",
		"notiz": "Schloss-Symbol = verschlüsselt."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Dann bekommt Jonas einfach Vollzugriff für alle auf den Ordner.",
		"antwort": "Jonas darf doch schon ändern. Und alle anderen sollen da nicht rein.",
		"notiz": "Falle: Rechte sind nicht das Problem."},
]

const ZEILEN_364 := [
	{"id": "fa", "text": "Auftrag: Jonas kann neue Fotos in C:\\Gemeinsam\\Fotos nicht öffnen"},
	{"id": "befund", "text": "Befund: NTFS-Rechte stimmen, Ordner und neue Dateien mit dem Zertifikat des Meisters verschlüsselt"},
	{"id": "neu", "text": "Jeder: Vollzugriff auf den Ordner"},
	{"id": "inst", "text": "cipher /d /s:C:\\Gemeinsam\\Fotos im Konto des Meisters, Ordner und Dateien entschlüsselt"},
	{"id": "test1", "text": "Test: Jonas öffnet neue Fotos, neu abgelegte Datei unverschlüsselt"},
	{"id": "kunde", "text": "Meister informiert: Verschlüsselung gilt nur für das eigene Konto"},
]

var ordner_e := true
var dateien_e := 14
var eine_frei := false
var besitz := false
var jeder := false
var befund_icacls := false
var befund_cipher := false
var befund_c := false
var test_ok := false


func _init() -> void:
	last_line = "Jonas kommt an die neuen Fotos im gemeinsamen Ordner nicht ran. Bei mir geht alles. Rechte habe ich ihm doch gegeben!"


func auftrag_id() -> String:
	return "3.64"


func titel() -> String:
	return "Auftrag 3.64: „Jonas kann die neuen Fotos im gemeinsamen Ordner nicht öffnen“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_364


func ticket_zeilen() -> Array:
	return ZEILEN_364


func ticket_nr() -> String:
	return "#20261225-364"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder und Azubi Jonas teilen sich den Werkstatt-PC.", "farbe": Color(0.25, 0.35, 0.3)}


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


const ORDNER_364 := "c:\\gemeinsam\\fotos"


func cmd_eigen(prog: String, args: Array) -> Variant:
	var p := prog.to_lower()
	var al := " ".join(args).to_lower().replace("\"", "")
	if not ORDNER_364 in al and not (p == "dir" and "gemeinsam" in al):
		return null
	match p:
		"icacls":
			Game.add_time(5, "sicht")
			if "/grant" in al and ("jeder" in al or "everyone" in al):
				if not jeder:
					jeder = true
					malus.append([-10, "Jeder: Vollzugriff auf den Fotoordner – hilft gegen Verschlüsselung nicht und öffnet den Ordner für alle."])
					log_event("icacls Jeder:F (Falle)")
				return "Bearbeitete Datei: C:\\Gemeinsam\\Fotos\n1 Dateien erfolgreich verarbeitet, bei 0 Dateien ist ein Verarbeitungsfehler aufgetreten."
			befund_icacls = true
			log_event("icacls: Jonas hat Ändern")
			var t := "C:\\Gemeinsam\\Fotos WERKSTATT\\schroeder:(OI)(CI)(F)\n                      WERKSTATT\\jonas:(OI)(CI)(M)\n                      VORDEFINIERT\\Administratoren:(OI)(CI)(F)\n                      NT-AUTORITÄT\\SYSTEM:(OI)(CI)(F)"
			if jeder:
				t += "\n                      Jeder:(OI)(CI)(F)"
			return t + "\n\n1 Dateien erfolgreich verarbeitet, bei 0 Dateien ist ein Verarbeitungsfehler aufgetreten."
		"takeown":
			Game.add_time(10, "sicht")
			if not besitz:
				besitz = true
				malus.append([-5, "Besitz übernommen – an der Verschlüsselung ändert das nichts."])
				log_event("takeown auf den Fotoordner (Falle)")
			return "ERFOLGREICH: Der Besitzer der Datei (bzw. des Ordners) ist jetzt \"WERKSTATT\\systemhaus\"."
		"dir":
			Game.add_time(3, "sicht")
			return " Verzeichnis von C:\\Gemeinsam\\Fotos\n\n14.08.2026  10:12    4.211.004 Hof_Sommer_01.jpg\n03.12.2026  16:40    3.908.221 Albers_Garantie_01.jpg\n...\n              31 Datei(en)  118.402.551 Bytes"
		"cipher":
			Game.add_time(5, "sicht")
			if "/d" in al:
				if "/s:" in al:
					ordner_e = false
					dateien_e = 0
					test_ok = false
					log_event("cipher /d /s: Ordner und Dateien entschlüsselt")
					return "Verzeichnisse in C:\\Gemeinsam\\ werden entschlüsselt\n\nFotos               [OK]\n\n Dateien in C:\\Gemeinsam\\Fotos\\ werden entschlüsselt\n\nAlbers_Garantie_01.jpg [OK]\n...\n14 Datei(en) [oder Verzeichnis(se)] in 2 Verzeichnis(sen) wurden entschlüsselt."
				if dateien_e > 0 and not eine_frei:
					eine_frei = true
					dateien_e -= 1
					log_event("cipher /d nur eine Datei (Notlösung)")
				return " Dateien in C:\\Gemeinsam\\Fotos\\ werden entschlüsselt\n\nAlbers_Garantie_01.jpg [OK]\n\n1 Datei(en) [oder Verzeichnis(se)] in 1 Verzeichnis(sen) wurden entschlüsselt."
			if "/c" in al:
				befund_c = true
				log_event("cipher /c: nur schroeder")
				if dateien_e == 0:
					return "\n Auflisten von C:\\Gemeinsam\\Fotos\\\nU Albers_Garantie_01.jpg\n  Kompatibilitätsstufe: (keine)"
				return "\n Auflisten von C:\\Gemeinsam\\Fotos\\\nNeue Dateien werden verschlüsselt.\n\nE Albers_Garantie_01.jpg\n  Kompatibilitätsstufe:\n    Windows XP SP1\n\n  Benutzer, die die Datei entschlüsseln können:\n    WERKSTATT\\schroeder(schroeder@WERKSTATT)\n    Zertifikatfingerabdruck: 3F9A 11C2 07B8 6D4E 92A1  0C55 E7F0 1B3D 8842 6A19\n\n  Kein Wiederherstellungszertifikat."
			befund_cipher = true
			log_event("cipher: Ordner %s, %d Dateien E" % ["E" if ordner_e else "U", dateien_e])
			var t2 := "\n Auflisten von C:\\Gemeinsam\\\n%s\n\n%s Fotos\n\n Auflisten von C:\\Gemeinsam\\Fotos\\\n%s\n\nU Hof_Sommer_01.jpg\nU Hof_Sommer_02.jpg\n..." % ["Neue Dateien werden nicht verschlüsselt.", "E" if ordner_e else "U", "Neue Dateien werden verschlüsselt." if ordner_e else "Neue Dateien werden nicht verschlüsselt."]
			if dateien_e > 0:
				t2 += "\n%s Albers_Garantie_01.jpg\nE Albers_Garantie_02.jpg\n...  (%d Dateien mit E)" % ["U" if eine_frei else "E", dateien_e]
			else:
				t2 += "\nU Albers_Garantie_01.jpg\nU Albers_Garantie_02.jpg"
			return t2
	return null


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Jonas öffnet Albers_Garantie_02.jpg und legt ein neues Foto ab", foto_test])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func foto_test() -> void:
	Game.add_time(60, "sicht")
	if dateien_e == 0 and not ordner_e:
		last_line = "Jonas: „Geht! Und mein neues Foto kann der Meister auch öffnen, kein Schloss dran.“"
		if _behoben() and not test_ok:
			test_ok = true
			log_event("Test: Jonas öffnet neue Fotos")
	elif dateien_e == 0:
		last_line = "Jonas: „Die alten gehen jetzt. Aber mein neues Foto hat wieder ein Schloss – und der Meister kommt nicht ran.“"
	elif eine_frei:
		last_line = "Jonas: „Albers_Garantie_01 geht, die 02 nicht. Und die anderen zwölf auch nicht.“"
	else:
		last_line = "Jonas: „Zugriff verweigert.“"
	talk_customer()


func informieren_text() -> String:
	return "Meister informieren (Ordnerverschlüsselung)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Verschlüsseln heißt also: nur ich. Für gemeinsame Ordner nehme ich lieber die Rechte, die du gezeigt hast."
	log_event("Meister informiert (EFS)")
	talk_customer()


func _behoben() -> bool:
	return dateien_e == 0 and not ordner_e and not jeder


func _ursache_bekannt() -> bool:
	return befund_icacls and befund_c


func admin_ziel() -> String:
	if not befund_icacls:
		return "cmd: icacls C:\\Gemeinsam\\Fotos"
	if not befund_cipher:
		return "cmd: cipher C:\\Gemeinsam\\Fotos"
	if not befund_c:
		return "cmd: cipher /c C:\\Gemeinsam\\Fotos\\Albers_Garantie_01.jpg"
	if dateien_e > 0 or ordner_e:
		return "cmd: cipher /d /s:C:\\Gemeinsam\\Fotos"
	if not test_ok:
		return "Gespräch: Jonas öffnet die Fotos"
	return "Dokumentieren [N], Meister Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_c:
		return "Rechte stimmen, trotzdem „Zugriff verweigert“ – und ein Schloss am Symbol. Wer kann die Dateien entschlüsseln? (cipher /c)"
	return "Im Konto des Meisters cipher /d /s: auf den Ordner – dann sind Ordner und Dateien entschlüsselt, neue bleiben es auch."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return _ursache_bekannt()
		"neu":
			return jeder
		"inst":
			return dateien_e == 0 and not ordner_e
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
	var bronze: bool = dateien_e < 14
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and _ursache_bekannt() and doc.get("befund", false) and befund_cipher and asked.has("symbol") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Jonas kommt an Fotos"],
		[_behoben(), "Ordner und Dateien entschlüsselt, keine Rechte aufgeweicht"],
		[test_ok, "Funktionstest: Jonas öffnet und legt ab"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[_ursache_bekannt() and doc.get("befund", false), "Sonderleistung: Rechte und Entschlüsselungsberechtigte belegt"],
		[befund_cipher and asked.has("symbol"), "Verschlüsselungsstatus des Ordners geprüft, Schloss erfragt"],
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
	var s := "Fragen: was (neue Fotos: Zugriff verweigert), seit (Ordner „sicherer gemacht“), Symbol (Schloss). Keine Rechte aufweichen. "
	s += "cmd: icacls C:\\Gemeinsam\\Fotos (Jonas: Ändern), cipher C:\\Gemeinsam\\Fotos (Ordner E, neue Dateien E), "
	s += "cipher /c auf eine Datei (nur schroeder), cipher /d /s:C:\\Gemeinsam\\Fotos. Jonas testet, Ticket, Meister informieren."
	return s
