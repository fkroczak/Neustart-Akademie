class_name Fall64
extends FallAdmin
## Auftrag 6.4: „Tastatur schreibt z statt y“ – interner Auftrag: Am Werkstatt-PC auf Werkbank 2 sind y und z
## vertauscht, Umlaute fehlen, „/“ wird zu „&“. Ein zweites Tastaturlayout „Englisch (USA)“ ist installiert und
## wurde mit Alt+Umschalt versehentlich aktiviert (Taskleiste zeigt „ENG“). Methode: Fehlerbild nachstellen,
## Sprachanzeige in der Taskleiste, Win+Leertaste, Sprache und Region (intl.cpl): überflüssiges Layout entfernen.
## Falle: neue Tastatur. Fehlerbild: os-tastaturlayout. Koordinaten: PC am Stellplatz von Werkbank 2.

const FRAGEN_64 := [
	{"id": "was", "frage": "Was genau tippt die Tastatur falsch?",
		"antwort": "Statt y kommt z und umgekehrt. Und ö, ä, ü gehen gar nicht mehr.",
		"notiz": "y/z vertauscht, Umlaute fehlen: typisch für ein englisches Tastaturlayout (QWERTY)."},
	{"id": "seit", "frage": "Seit wann, hast du irgendwas gedrückt?",
		"antwort": "Seit heute Mittag. Ich hab nur schnell mit Alt und Umschalt was markieren wollen.",
		"notiz": "Alt+Umschalt wechselt unter Windows das Eingabelayout."},
	{"id": "andere", "frage": "Geht die Tastatur an einem anderen PC normal?",
		"antwort": "Keine Ahnung, hab ich nicht probiert.",
		"notiz": "Gegenprobe offen – die Tastatur selbst ist vermutlich in Ordnung."},
	# Fangfrage
	{"id": "neu", "falle": true, "frage": "Ich tausche einfach die Tastatur, okay?",
		"antwort": "Die ist doch erst ein paar Wochen alt …",
		"notiz": "Falle: Die Hardware ist in Ordnung, das Layout in Fenster OS ist falsch eingestellt."},
]

const ZEILEN_64 := [
	{"id": "fa", "text": "Anfrage: Tastatur am Werkstatt-PC vertauscht y und z, Umlaute fehlen"},
	{"id": "befund", "text": "Befund: Taskleiste zeigt „ENG“ – Layout Englisch (USA) aktiv, versehentlich mit Alt+Umschalt gewechselt"},
	{"id": "tausch", "text": "Tastatur getauscht"},
	{"id": "inst", "text": "Layout auf Deutsch, überflüssiges Layout Englisch (USA) entfernt"},
	{"id": "test1", "text": "Test: y, z, Umlaute und Sonderzeichen werden richtig geschrieben"},
	{"id": "kunde", "text": "Jonas informiert: Alt+Umschalt bzw. Win+Leertaste wechseln das Layout"},
]

var nachgestellt := false   ## falsches Zeichen beim Tippen gesehen („ipconfig &all“)
var befund_eng := false     ## Layout ENG in intl.cpl bzw. Taskleiste erkannt
var entfernt := false
var getestet := false


func _init() -> void:
	last_line = "Hi, ich bin Jonas. Meine Tastatur spinnt: Statt y kommt z!"


func auftrag_id() -> String:
	return "6.4"


func titel() -> String:
	return "Auftrag 6.4: „Tastatur schreibt z statt y“"


func richtzeit() -> float:
	return 900.0


func fragen() -> Array:
	return FRAGEN_64


func ticket_zeilen() -> Array:
	return ZEILEN_64


func ticket_nr() -> String:
	return "#20261222-64"


func kunde() -> Dictionary:
	return {"name": "Jonas", "kuerzel": "JA", "rolle": "Auszubildender (intern)",
		"info": "Jonas ist Azubi im ersten Lehrjahr. Am Werkstatt-PC tippt seine Tastatur falsch.", "farbe": Color(0.3, 0.3, 0.45)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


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
	_layout_fehler()


func _os() -> FensterOS:
	return Game.hud.bildschirm.os if Game.hud and Game.hud.bildschirm else null


func _layout_fehler() -> void:
	var o := _os()
	if o:
		o.layouts = ["DEU", "ENG"]
		o.layout = "ENG"


func on_os_started() -> void:
	super()
	if not entfernt and _os() and _os().layouts.size() < 2:
		_layout_fehler()


func _exit_tree() -> void:
	super()
	var o := _os()
	if o:
		o.layouts = ["DEU"]
		o.layout = "DEU"


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Danke! Der PC steht auf Werkbank 2."
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Der PC steht auf Werkbank 2." % ticket_nr())


func _behoben() -> bool:
	return _os() != null and _os().layout == "DEU"


func _sauber() -> bool:
	return _behoben() and _os().layouts == ["DEU"]


## Eingabeaufforderung meldet unbekannte Befehle; mit vertauschten Zeichen ist das der Beleg.
func cmd_eingabe(zeile: String) -> void:
	if _os() and _os().layout == "ENG" and "&" in zeile and not nachgestellt:
		nachgestellt = true
		log_event("Fehlerbild nachgestellt: „%s“" % zeile)
	elif _sauber() and "/all" in zeile and not getestet:
		getestet = true
		log_event("Test: „%s“ richtig geschrieben" % zeile)


func layout_gewechselt(_l: String) -> void:
	pass


func layouts_gelesen(liste: Array) -> void:
	if "ENG" in liste and not befund_eng:
		befund_eng = true
		log_event("Sprache und Region: Englisch (USA) installiert")


func layout_entfernt(kennung: String) -> void:
	if kennung == "ENG":
		entfernt = true


func _ursache_bekannt() -> bool:
	return befund_eng or _behoben()


func informieren_text() -> String:
	return "Hinweis: Alt+Umschalt/Win+Leertaste wechseln das Layout"


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Ach so, Alt und Umschalt! Gut, dass es jetzt nur noch Deutsch gibt."
	log_event("Jonas informiert (Tastaturlayout)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return "Jonas am Tresen ansprechen: Was tippt die Tastatur falsch?"
	if Game.pc.state == OfficePC.S.OFF:
		return "PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	if not _behoben():
		return "Fehlerbild nachstellen (z. B. in cmd tippen), Taskleiste rechts unten ansehen, Sprache und Region (intl.cpl)."
	if not _sauber():
		return "Überflüssiges Layout in Sprache und Region (intl.cpl) entfernen."
	if not getestet:
		return "Testen: in cmd „ipconfig /all“ tippen."
	return "Ticket [N], Jonas informieren, Rückmeldung."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach: was genau, seit wann, was wurde gedrückt?"
	if not _behoben():
		return "Rechts unten neben der Uhr steht „ENG“. Win+Leertaste wechselt das Layout, intl.cpl zeigt alle installierten."
	if not _sauber():
		return "Solange zwei Layouts installiert sind, kann Alt+Umschalt wieder wechseln. In intl.cpl „Englisch (USA)“ entfernen."
	return "In cmd „ipconfig /all“ tippen: Kommt der Schrägstrich richtig an, ist alles gut. Dann Ticket."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund_eng and nachgestellt
		"inst":
			return _sauber()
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
	var bronze: bool = _behoben()
	var silver: bool = _sauber() and getestet and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and nachgestellt and befund_eng and doc.get("befund", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Layout wieder Deutsch"],
		[_sauber(), "Überflüssiges Layout entfernt (kein versehentliches Wechseln mehr)"],
		[getestet, "Funktionstest: Text mit y, z und Sonderzeichen getippt"],
		[doc_core, "Ticket: Anfrage und Lösung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[nachgestellt and befund_eng and doc.get("befund", false), "Sonderleistung: Fehlerbild nachgestellt und Ursache belegt"],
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
	var s := "Fragen: was genau (y/z, Umlaute), seit wann und was gedrückt (Alt+Umschalt)? Nicht auf Verdacht die Tastatur tauschen. "
	s += "Am PC nachstellen: In cmd wird aus „ipconfig /all“ „ipconfig &all“, aus y wird z. Rechts unten in der Taskleiste steht „ENG“. "
	s += "Win+Leertaste stellt sofort auf Deutsch. In Sprache und Region (intl.cpl) „Englisch (USA)“ entfernen, damit Alt+Umschalt nicht mehr wechseln kann. "
	s += "Gegentest „ipconfig /all“, Ticket, Jonas die Tastenkombination erklären."
	return s
