class_name Fall311
extends Fall13
## Auftrag 3.11: „Externe Festplatte wird nicht angezeigt“ – Frau Roths Neffe hat am PC „aufgeräumt“ und in der
## Datenträgerverwaltung den Laufwerkbuchstaben der externen Fotoplatte entfernt. Die Platte meldet sich an (Ton,
## Geräte-Manager), erscheint aber nicht im Explorer. Methode: Platte anschließen, Datenträgerverwaltung
## (diskmgmt.msc): Datenträger 2 online, Volume „Fotos“ NTFS fehlerfrei, aber ohne Buchstaben. Buchstaben
## zuweisen („Laufwerkbuchstaben und -pfade ändern …“), im Explorer prüfen. Falle: Formatieren (Daten weg).
## Fehlerkatalog: os-laufwerkbuchstabe. Keine Koordinaten.

const PLATTE := "Externe Festplatte (Frau Roth)"
const GB := 931.48
const FREI := 402.7

const FRAGEN_311 := [
	{"id": "was", "frage": "Was passiert, wenn Sie die Platte einstecken?",
		"antwort": "Es macht den Ton, als ob was angesteckt wird. Aber im Explorer ist sie nicht da. Früher war das Laufwerk E:.",
		"notiz": "Gerät wird erkannt (Anmeldeton), aber kein Laufwerk im Explorer. Früher E:."},
	{"id": "seit", "frage": "Seit wann ist das so? Hat jemand am PC etwas geändert?",
		"antwort": "Mein Neffe war am Wochenende da und hat „aufgeräumt“, irgendwas mit der Datenträgerverwaltung. Seitdem.",
		"notiz": "Neffe hat in der Datenträgerverwaltung etwas geändert: Laufwerkbuchstabe? Volume?"},
	{"id": "daten", "frage": "Was ist auf der Platte?",
		"antwort": "Alle Familienfotos seit 2009! Eine zweite Kopie habe ich nicht …",
		"notiz": "Einzige Kopie der Familienfotos: nichts formatieren oder initialisieren. Empfehlung: zweite Sicherung."},
	# Fangfrage
	{"id": "format", "falle": true, "frage": "Wenn sie nicht erkannt wird, formatiere ich sie neu, dann geht sie wieder.",
		"antwort": "Formatieren? Dann sind doch die Fotos weg!",
		"notiz": "Falle: Formatieren löscht die Daten. Erst Ursache suchen (Datenträgerverwaltung)."},
]

const ZEILEN_311 := [
	{"id": "fa", "text": "Fehleraufnahme: externe Festplatte wird erkannt, erscheint aber nicht im Explorer (früher E:)"},
	{"id": "befund", "text": "Befund: Datenträgerverwaltung – Volume „Fotos“ NTFS fehlerfrei, ohne Laufwerkbuchstaben"},
	{"id": "defekt", "text": "Externe Festplatte defekt, Austausch empfohlen"},
	{"id": "inst", "text": "Instandsetzung: Laufwerkbuchstabe E: zugewiesen"},
	{"id": "format", "text": "Platte neu formatiert"},
	{"id": "test1", "text": "Funktionstest: Fotos (E:) im Explorer, Ordner lesbar"},
	{"id": "kunde", "text": "Kundin informiert: Fotos zusätzlich sichern (zweite Kopie)"},
]

var platte := ExterneFestplatte.neu(PLATTE, "Externe 2,5-Zoll-Festplatte von Frau Roth (1 TB, USB 3.2 Gen 1), Volume „Fotos“ mit den Familienfotos seit 2009.")
var buchstabe := ""
var formatiert := false
var befund := false       ## Datenträgerverwaltung mit angeschlossener Platte ohne Buchstaben gesehen
var kontrolle := false    ## Explorer zeigt Fotos mit Buchstaben


func _init() -> void:
	last_line = "Hallo! Meine externe Festplatte mit allen Fotos wird am PC nicht mehr angezeigt. Ist sie kaputt?"


func auftrag_id() -> String:
	return "3.11"


func titel() -> String:
	return "Auftrag 3.11: „Externe Festplatte wird nicht angezeigt“"


func richtzeit() -> float:
	return 1200.0


func fragen() -> Array:
	return FRAGEN_311


func ticket_zeilen() -> Array:
	return ZEILEN_311


func ticket_nr() -> String:
	return "#20261222-311"


func kunde() -> Dictionary:
	return {"name": "Frau Roth", "kuerzel": "FR", "rolle": "Privatkundin · PC und externe Festplatte",
		"info": "Frau Roth, Privatkundin. Externe Fotoplatte wird nicht mehr angezeigt.", "farbe": Color(0.55, 0.3, 0.35)}


func neuer_pc() -> OfficePC:
	var pc: GamingPC = super()
	pc.os_benutzer = "roth"
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	(pc as GamingPC).set_eps(true)


func accept_device() -> void:
	super()
	werkzeug[PLATTE] = true
	log_event("Kundin gibt ihre externe Festplatte mit")


func usb_prompt(p: Port) -> String:
	return platte.prompt(p, werkzeug.has(PLATTE))


func usb_aktion(p: Port) -> bool:
	return platte.aktion(p, werkzeug.has(PLATTE))


func _erkannt() -> bool:
	return platte.angeschlossen() and Game.pc.state == OfficePC.S.RUNNING


# ---------------------------------------------------------------- Fenster OS

func datentraeger_extra() -> Array:
	if not _erkannt():
		return []
	if buchstabe == "" and not befund and not formatiert:
		befund = true
		log_event("Datenträgerverwaltung: Datenträger 2 online, Volume „Fotos“ NTFS fehlerfrei, kein Laufwerkbuchstabe")
	var name_ := ("(%s) " % buchstabe if buchstabe != "" else "") + ("Neues Volume" if formatiert else "Fotos")
	var frei: float = GB - 0.1 if formatiert else FREI
	return [[[name_, "Einfach", "Basis", "NTFS", "Fehlerfrei (Primäre Partition)", FensterKonsolen._gb(GB), FensterKonsolen._gb(frei)],
		"Datenträger 2\nWechselmedium\n%s\nOnline" % FensterKonsolen._gb(GB),
		[["%s\n%s NTFS\nFehlerfrei (Primäre Partition)" % [name_, FensterKonsolen._gb(GB)], 640]]]]


func datentraeger_knoepfe(os, tab: Tree) -> Array:
	if not _erkannt():
		return []
	var lw := FensterOSFenster.knopf("Laufwerkbuchstaben und -pfade ändern …")
	lw.pressed.connect(func(): _buchstabe_dialog(os, tab))
	var fm := FensterOSFenster.knopf("Formatieren …")
	fm.pressed.connect(func(): _format_dialog(os, tab))
	return [lw, fm]


func _volume_gewaehlt(os, tab: Tree) -> bool:
	var it := tab.get_selected()
	if it == null or not ("Fotos" in it.get_text(0) or "Neues Volume" in it.get_text(0)):
		os.meldung("Datenträgerverwaltung", "Bitte zuerst das Volume auf Datenträger 2 auswählen.", "info")
		return false
	return true


func _buchstabe_dialog(os, tab: Tree) -> FensterOSFenster:
	if not _volume_gewaehlt(os, tab):
		return null
	var f := FensterAD._dialog(os, "Laufwerkbuchstaben und -pfade ändern für Fotos", 440.0)
	f.id = "laufwerkbuchstabe"
	var v := f.inhalt
	v.add_child(FensterKonsolen._label("Zugriff auf dieses Volume über folgende Laufwerkbuchstaben und Pfade:", 12))
	v.add_child(FensterKonsolen._label(buchstabe if buchstabe != "" else "(keine)", 13, FensterKonsolen.AKZENT))
	v.add_child(FensterKonsolen._label("Folgenden Laufwerkbuchstaben zuweisen:", 12))
	var wahl := OptionButton.new()
	for l in ["E:", "F:", "G:", "H:", "X:"]:
		wahl.add_item(l)
	v.add_child(wahl)
	var ok := FensterOSFenster.knopf("Hinzufügen")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		buchstabe = wahl.get_item_text(wahl.selected)
		add_time(15)
		log_event("Datenträgerverwaltung: Laufwerkbuchstabe %s zugewiesen" % buchstabe)
		Game.msg("Fenster OS: Neues Laufwerk %s erkannt." % buchstabe)
		f.schliessen()
		var top: FensterOSFenster = os.oberstes()
		if top != null and top.id == "diskmgmt":
			FensterSpeicher._neu_oeffnen(os, top, "diskmgmt"))
	v.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"wahl": wahl, "ok": ok})
	FensterAD._zeigen(os, f)
	return f


func _format_dialog(os, tab: Tree) -> FensterOSFenster:
	if not _volume_gewaehlt(os, tab):
		return null
	var f := FensterAD._dialog(os, "Volume formatieren", 440.0)
	f.id = "formatieren"
	f.inhalt.add_child(FensterKonsolen._label("Durch das Formatieren dieses Volumes werden alle darauf befindlichen Daten gelöscht. Sichern Sie alle Daten, die Sie behalten möchten, bevor Sie das Volume formatieren. Möchten Sie den Vorgang fortsetzen?", 12, FensterKonsolen.TEXT, 400))
	var ok := FensterOSFenster.knopf("OK")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		if not formatiert:
			formatiert = true
			add_time(60)
			malus.append([-30, "Fotoplatte formatiert: Die einzige Kopie der Familienfotos ist gelöscht."])
			log_event("Datenträgerverwaltung: Volume formatiert – alle Fotos gelöscht")
		f.schliessen())
	f.inhalt.add_child(FensterKonsolen._knopfleiste([ok, ab]))
	f.set_meta("felder", {"ok": ok})
	FensterAD._zeigen(os, f)
	return f


func explorer_extra() -> Array:
	if not _erkannt() or buchstabe == "":
		return []
	if not formatiert and not kontrolle:
		kontrolle = true
		log_event("Explorer: Fotos (%s) sichtbar" % buchstabe)
	var name_ := ("Neues Volume" if formatiert else "Fotos") + " (%s)" % buchstabe
	return [[name_, GB, GB - 0.1 if formatiert else FREI]]


# ---------------------------------------------------------------- Bewertung

func _behoben() -> bool:
	return buchstabe != "" and not formatiert


func _objective() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if Game.pc.state != OfficePC.S.RUNNING:
		return "Anschließen, starten, Platte an eine freie USB-Buchse."
	if not platte.angeschlossen():
		return "Externe Festplatte an eine freie USB-Buchse stecken."
	if buchstabe == "":
		return "Datenträgerverwaltung (Win+X oder diskmgmt.msc): Wie sieht die Platte aus?"
	if not kontrolle:
		return "Explorer (Win+E): Ist die Platte jetzt zu sehen?"
	return "Herunterfahren, dokumentieren [N], der Kundin übergeben."


func _tipp_text() -> String:
	if not ticket_created or carrying or not pc_on_bench:
		return super()
	if buchstabe == "" and platte.angeschlossen():
		return "Gerät wird erkannt, Explorer zeigt nichts: In diskmgmt.msc fehlt oft nur der Laufwerkbuchstabe. Volume markieren, „Laufwerkbuchstaben und -pfade ändern …“. Nie formatieren!"
	return super()


func inform() -> void:
	informed = true
	add_time(45)
	last_line = "Die Fotos sind alle da? Gott sei Dank! Ich kaufe gleich eine zweite Platte für eine Kopie."
	log_event("Kundin informiert (zweite Sicherung der Fotos)")
	talk_customer()


func _doc_truth(id: String, _good: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return befund
		"defekt":
			return false
		"inst":
			return buchstabe == "E:" and not formatiert
		"format":
			return formatiert
		"test1":
			return kontrolle and not formatiert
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
	var aus: bool = Game.pc.state == OfficePC.S.OFF
	var bronze: bool = _behoben()
	var silver: bool = bronze and kontrolle and aus and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var gold: bool = silver and buchstabe == "E:" and befund and doc.get("befund", false) and asked.has("seit") and asked.has("daten") and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Platte wieder erreichbar, Fotos erhalten"],
		[kontrolle, "Funktionstest im Explorer"],
		[aus, "PC ordentlich heruntergefahren"],
		[doc_core, "Ticket: Fehleraufnahme und Instandsetzung dokumentiert"],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[befund and doc.get("befund", false) and buchstabe == "E:", "Sonderleistung: Befund belegt, wieder der gewohnte Buchstabe E:"],
		[informed, "Kundin informiert (zweite Kopie)"],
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
	var s := "Fragen: Was passiert beim Einstecken (Ton, früher E:), wer hat etwas geändert (Neffe, Datenträgerverwaltung), was ist drauf (einzige Kopie der Fotos). "
	s += "PC starten, Platte anschließen, diskmgmt.msc: Datenträger 2 online, „Fotos“ NTFS fehlerfrei, aber ohne Buchstaben. "
	s += "„Laufwerkbuchstaben und -pfade ändern …“: E: wie gewohnt. Explorer: Fotos (E:) sichtbar. Niemals formatieren oder initialisieren. "
	s += "Herunterfahren, Ticket, Kundin: zweite Kopie der Fotos anlegen."
	return s
