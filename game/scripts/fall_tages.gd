class_name FallTages
extends Fall1
## Tagesauftrag: Laufkunde mit einem oder mehreren bereits bekannten Fehlern
## (Game.tagesauftrag aus Tagesauftraege.fuer_tag()). Nutzt Ablauf und Bewertung von Fall1;
## Kunde, Richtzeit, Ticket-Wahrheit und Lohn kommen aus dem Tagesauftrag.
## Ergebnis geht nicht ins Auftragsbuch, sondern in Tagesauftraege (Kasse, erledigt).

const URSACHE_SATZ := {
	"hw-kaltgeraet-lose": "das Kabel hinten nur halb drinsteckte",
	"hw-netzteilschalter-aus": "der kleine Schalter am Netzteil auf Aus stand",
}

var auftrag: Dictionary = {}
var fehler: Array = []
## Ausgezahlter Lohn nach der Übergabe
var lohn := 0


func _init() -> void:
	auftrag = Game.tagesauftrag
	fehler = auftrag.get("fehler", [])
	last_line = "Hallo! Mein Rechner geht nicht mehr an. Können Sie da schnell mal draufschauen?"
	var saetze := []
	for f in fehler:
		saetze.append(URSACHE_SATZ.get(f, "das die Ursache war"))
	ursache_antwort = "Ach so, dass %s! Danke, das merke ich mir." % " und ".join(saetze)


func hat(id: String) -> bool:
	return fehler.has(id)


func titel() -> String:
	if FreiesSpiel.aktiv():
		return "Laufkunde: %s" % auftrag.get("titel", "")
	return "Tagesauftrag %d: %s" % [auftrag.get("nr", 1), auftrag.get("titel", "")]


func richtzeit() -> float:
	return float(auftrag.get("richtzeit", 15)) * 60.0


func ticket_nr() -> String:
	if FreiesSpiel.aktiv():
		return "#%s-F%d" % [Tagesauftraege.heute().replace("-", ""), auftrag.get("nr", 1)]
	return "#%s-T%d" % [str(auftrag.get("datum", "")).replace("-", ""), auftrag.get("nr", 1)]


func kunde() -> Dictionary:
	var name_: String = auftrag.get("kunde", "Laufkunde")
	var teile := name_.split(" ")
	var bez := "Kundin" if name_.begins_with("Frau") else "Kunde"
	var rolle := "%s · %s" % [auftrag.get("art", "Privatkunde"), auftrag.get("geraet", "Office-PC")]
	return {"name": name_, "kuerzel": (teile[0].substr(0, 1) + teile[teile.size() - 1].substr(0, 1)).to_upper(),
		"rolle": rolle, "schild": "%s (%s)" % [name_, bez],
		"info": "%s, %s. Hat den PC mitgebracht." % [name_, rolle], "farbe": Color(0.35, 0.3, 0.45)}


## Gelegentlich ein älterer PC (VGA/DVI) oder ein moderner (Bild nur über USB-C).
func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.bauform = str(auftrag.get("anschluss", "standard"))
	return pc


## Baut nur die Fehler dieses Kunden ein.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	c13.insert_into(pc.c14, not hat("hw-kaltgeraet-lose"), true)
	pc.set_psu(not hat("hw-netzteilschalter-aus"))


func _doc_truth(id: String, good: int, recabled_good: bool) -> bool:
	match id:
		"sicht", "inst":
			return ever_powered and hat("hw-kaltgeraet-lose")
		"schalter":
			return ever_powered and hat("hw-netzteilschalter-aus")
	return super(id, good, recabled_good)


func _doc_core() -> bool:
	return doc.get("fa", false) \
		and (doc.get("inst", false) or not hat("hw-kaltgeraet-lose")) \
		and (doc.get("schalter", false) or not hat("hw-netzteilschalter-aus"))


func _doc_core_text() -> String:
	return "Ticket: Fehleraufnahme und jede gefundene Ursache dokumentiert"


func _bronze_text() -> String:
	return "Fehler behoben: Gerät startet"


func _bisher_beste() -> String:
	return Tagesauftraege.medaille(auftrag)


func _ergebnis_speichern(r: Dictionary) -> void:
	lohn = Tagesauftraege.eintragen(auftrag, r["medal"])
	r["lohn"] = lohn


func _extra_bbcode(_r: Dictionary) -> String:
	if FreiesSpiel.aktiv():
		return ""   # Lohn steht im Schicht-Abschnitt
	return "\n[b]Lohn:[/b] %d €    [b]Werkstattkasse:[/b] %d €\n" % [lohn, Tagesauftraege.kasse()]


func _idealer_weg() -> String:
	var s := "Fragen stellen, Gerät annehmen, Rückseite in der Nahansicht [F] prüfen. "
	for id in fehler:
		var f := Fehlerkatalog.nach_id(id)
		s += "%s %s " % [f.get("pruefweg", ""), f.get("loesung", "")]
	s += "An einer Werkbank mit passendem Monitor starten, OS-Start abwarten, ordnungsgemäß herunterfahren. "
	s += "Nur dokumentieren, was wirklich gefunden wurde: Bei diesem Kunden waren es %d Fehler. Kunden informieren, übergeben." % fehler.size()
	return s
