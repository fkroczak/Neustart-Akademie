class_name Fall620
extends FallAdmin
## Auftrag 6.20: „Barcode-Scanner schreibt falsche Zeichen“ – Der USB-Handscanner im Lager arbeitet als Tastatur
## (HID). Nach einem Zurücksetzen auf Werkseinstellungen sendet er die Tasten wie auf einer US-Tastatur; Fenster OS am
## Werkstatt-PC (Werkbank 2) wertet sie mit dem deutschen Layout aus: Y und Z vertauscht, „-“ wird „ß“, „/“ wird „-“.
## Aus KW-Y7/ZB-2027 wird KWßZ7-YBß2027, das Lagerprogramm findet den Artikel nicht. Methode: Testetikett in den Editor
## scannen, Kurzanleitung aus der Schublade, Konfigurationscode „Tastatur Deutsch (QWERTZ)“ scannen, Einbuchen testen.
## Alt-Ziffern-Modus funktioniert, ist aber langsam (Bronze). Falle: Fenster-Layout am PC auf Englisch (USA) stellen
## (alle tippen falsch, Abzug). Fangfrage: neuen Scanner bestellen. Fehlerbild: peri-scanner-layout. Koordinaten: Werkbank 2.

const ETIKETT := "KW-Y7/ZB-2027"

const FRAGEN_620 := [
	{"id": "was", "frage": "Was kommt beim Scannen heraus?",
		"antwort": "Murks. Auf dem Etikett steht KW-Y7/ZB-2027, im Lagerprogramm steht dann KWßZ7-YBß2027. Und dann kommt „Artikel nicht gefunden“.",
		"notiz": "Y/Z vertauscht, - wird ß, / wird - – typisch US-Tastaturbelegung am deutschen Layout."},
	{"id": "seit", "frage": "Seit wann ist das so? Hat jemand etwas am Scanner gemacht?",
		"antwort": "Seit gestern. Der hat dauernd gepiept, da hab ich ihn mit dem Code aus der Anleitung auf Werkseinstellung gesetzt.",
		"notiz": "Scanner gestern auf Werkseinstellungen zurückgesetzt (Werkseinstellung = US-Tastatur)."},
	{"id": "handbuch", "frage": "Wo ist die Anleitung mit den Konfigurationscodes?",
		"antwort": "Die Kurzanleitung liegt hier in der Schublade. Da sind ganz viele Barcodes drin.",
		"notiz": "Kurzanleitung mit Konfigurationsbarcodes vorhanden."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Der Scanner ist wohl hinüber – ich bestelle einen neuen.",
		"antwort": "Der piept doch und liest jedes Etikett. Nur die Zeichen stimmen nicht. Neu kaufen?",
		"notiz": "Falle: Hardware tauschen, obwohl nur die Tastaturbelegung des Scanners falsch ist."},
]

const ZEILEN_620 := [
	{"id": "fa", "text": "Auftrag: Barcode-Scanner im Lager liefert falsche Zeichen (Y/Z, ß statt -)"},
	{"id": "befund", "text": "Befund: Scanner nach Werkseinstellung auf US-Tastatur, PC mit deutschem Layout"},
	{"id": "treiber", "text": "Scannertreiber neu installiert"},
	{"id": "inst", "text": "Konfigurationscode „Tastatur Deutsch (QWERTZ)“ aus der Kurzanleitung gescannt"},
	{"id": "test1", "text": "Test: Etikett KW-Y7/ZB-2027 richtig gelesen, Artikel im Lagerprogramm eingebucht"},
	{"id": "kunde", "text": "Jonas informiert: nach einem Zurücksetzen Tastaturbelegung des Scanners neu einstellen"},
]

var layout := "US"
var alt_modus := false
var os_en := false
var befund_test := false
var test_ok := false


func _init() -> void:
	last_line = "Der Barcode-Scanner im Lager spinnt. Der schreibt nur Quatsch ins Lagerprogramm. Er hängt am Werkstatt-PC auf Werkbank 2."


func auftrag_id() -> String:
	return "6.20"


func titel() -> String:
	return "Auftrag 6.20: „Barcode-Scanner schreibt falsche Zeichen“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_620


func ticket_zeilen() -> Array:
	return ZEILEN_620


func ticket_nr() -> String:
	return "#20261224-620"


func kunde() -> Dictionary:
	return {"name": "Jonas", "kuerzel": "JO", "rolle": "Azubi (intern)",
		"info": "Jonas bucht im Lager die Teile mit dem Handscanner ein.", "farbe": Color(0.35, 0.4, 0.28)}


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


## Was am PC ankommt: Scanner-Belegung gegen das Layout von Fenster OS.
func gelesen() -> String:
	if alt_modus:
		return ETIKETT
	var scanner_us := layout == "US"
	if scanner_us == os_en:
		return ETIKETT
	# US-Tastencodes mit deutschem Layout ausgewertet (bzw. umgekehrt)
	var tausch: Dictionary = {"Y": "Z", "Z": "Y", "-": "ß", "/": "-"} if scanner_us else {"Z": "Y", "Y": "Z", "ß": "-", "-": "/"}
	var r := ""
	for c in ETIKETT:
		r += str(tausch.get(c, c))
	return r


func talk_customer() -> void:
	if finished:
		return
	if not ticket_created:
		super()
		return
	var opts: Array = []
	opts.append(["Testetikett in den Editor scannen", editor_test])
	opts.append(["Kurzanleitung: Code „Tastatur Deutsch (QWERTZ)“ scannen", konfig.bind("DE")])
	opts.append(["Kurzanleitung: Code „Werkseinstellungen“ scannen", konfig.bind("US")])
	if not alt_modus:
		opts.append(["Kurzanleitung: Code „Alt-Ziffernblock-Modus (alle Zeichen)“ scannen", alt_ein])
	if not os_en:
		opts.append(["Fenster-Tastaturlayout am Werkstatt-PC auf Englisch (USA) stellen", os_englisch])
	opts.append(["Jonas einen Artikel im Lagerprogramm einbuchen lassen", einbuchen])
	if not informed:
		opts.append([informieren_text(), inform])
	opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var kd := kunde()
	Game.hud.show_dialog(kd["name"], last_line, opts, kd["kuerzel"], kd["rolle"])


func editor_test() -> void:
	Game.add_time(40, "sicht")
	var g := gelesen()
	last_line = "Etikett: %s – im Editor steht: %s" % [ETIKETT, g]
	if g != ETIKETT and not befund_test:
		befund_test = true
		log_event("Editor-Test: %s statt %s" % [g, ETIKETT])
	elif g == ETIKETT and alt_modus:
		last_line += " (die Zeichen kommen einzeln und langsam hintereinander)"
	talk_customer()


func konfig(neu: String) -> void:
	Game.add_time(30, "sicht")
	layout = neu
	if neu == "US":
		alt_modus = false
	test_ok = false
	last_line = "Der Scanner piept dreimal – Konfiguration übernommen."
	log_event("Konfigurationscode gescannt: %s" % ("Tastatur Deutsch (QWERTZ)" if neu == "DE" else "Werkseinstellungen (US)"))
	talk_customer()


func alt_ein() -> void:
	Game.add_time(30, "sicht")
	alt_modus = true
	test_ok = false
	last_line = "Der Scanner piept dreimal – Alt-Ziffernblock-Modus aktiv."
	log_event("Konfigurationscode: Alt-Ziffernblock-Modus")
	talk_customer()


func os_englisch() -> void:
	Game.add_time(60, "netz")
	os_en = true
	test_ok = false
	malus.append([-10, "Fenster-Layout auf Englisch (USA): Jetzt tippen alle am Werkstatt-PC falsche Zeichen."])
	last_line = "Moment … jetzt schreibt die Tastatur hier aber auch Z statt Y. Das geht so nicht."
	log_event("Fenster-Tastaturlayout auf Englisch (USA) gestellt (Falle)")
	talk_customer()


func einbuchen() -> void:
	Game.add_time(60, "fragen")
	if gelesen() != ETIKETT:
		last_line = "„Artikel %s nicht gefunden.“" % gelesen()
	elif alt_modus:
		last_line = "Klappt, aber jedes Etikett braucht zwei Sekunden, bis es drin ist. Bei 300 Teilen am Tag nervt das."
	elif os_en:
		last_line = "Der Artikel ist gebucht. Aber meine Bemerkung tippe ich jetzt mit vertauschtem Y und Z."
	else:
		last_line = "Gefunden, Bestand gebucht. Zack, so soll das!"
		if not test_ok:
			test_ok = true
			log_event("Einbuchen: KW-Y7/ZB-2027 gefunden")
	talk_customer()


func informieren_text() -> String:
	return "Jonas informieren (Tastaturbelegung nach Werkseinstellung)"


func inform() -> void:
	informed = true
	Game.add_time(30, "fragen")
	last_line = "Ach, der Scanner ist für den PC einfach eine Tastatur – und ab Werk eine amerikanische. Ich kleb mir den Code an die Wand."
	log_event("Jonas informiert (Scanner = Tastatur, Belegung)")
	talk_customer()


func _behoben() -> bool:
	return layout == "DE" and not alt_modus and not os_en


func admin_ziel() -> String:
	if not befund_test:
		return "Gespräch: Testetikett in den Editor scannen."
	if not _behoben():
		return "Kurzanleitung: Konfigurationscode für die Tastaturbelegung."
	if not test_ok:
		return "Einbuchen testen (Gespräch)."
	return "Dokumentieren [N], Jonas Rückmeldung geben."


func _objective() -> String:
	if not ticket_created:
		return super()
	return admin_ziel()


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not befund_test:
		return "Ein Handscanner meldet sich am PC als Tastatur. Vergleiche, welche Zeichen vertauscht sind."
	return "Y/Z und ß – das ist eine amerikanische Tastaturbelegung. Die stellt man am Scanner um, nicht am PC."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_test and asked.has("seit")
		"treiber":
			return false
		"inst":
			return layout == "DE"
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
	var bronze: bool = gelesen() == ETIKETT
	var silver: bool = _behoben() and test_ok and doc_core and false_claims.is_empty()
	var gold: bool = silver and befund_test and asked.has("seit") and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Etikett wird richtig gelesen"],
		[_behoben(), "Scanner auf deutsche Belegung, PC unverändert"],
		[test_ok, "Funktionstest: Artikel im Lagerprogramm eingebucht"],
		[doc_core and false_claims.is_empty(), "Ticket: Auftrag, Lösung und Test dokumentiert, keine falschen Angaben"],
		[befund_test and asked.has("seit") and doc.get("befund", false), "Sonderleistung: Fehlerbild im Editor belegt, Ursache (Werkseinstellung) erfragt"],
		[informed, "Jonas informiert"],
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
	var s := "Fragen: was kommt heraus, seit wann (Werkseinstellung), wo ist die Anleitung. Keinen neuen Scanner bestellen. "
	s += "Testetikett in den Editor scannen: Y/Z vertauscht, ß statt - = US-Belegung. Konfigurationscode „Tastatur Deutsch (QWERTZ)“ scannen, "
	s += "nicht das Fenster-Layout am PC ändern. Alt-Ziffernblock-Modus geht, ist aber langsam. Einbuchen testen, Ticket, Jonas informieren."
	return s
