class_name Fall1
extends Node
## Fall 1 (Tutorial): „Der PC geht nicht an“ – Kaltgerätekabel steckt nur halb im Netzteil.
## Verwaltet Spielzeit, Kundengespräch, Ticket, Startzyklen und Bewertung.
## Vorlage für weitere Fälle: Abgeleitete Fälle (z. B. Fall12) überschreiben die Falldaten-Funktionen
## (fragen(), ticket_zeilen(), kunde() …), fehler_einbauen(), evaluate() und _idealer_weg().

const AUFTRAG_ID := "1.1"        ## Eintrag in Auftraege.KATALOG
const TITEL := "Auftrag 1.1: „Der PC geht nicht an“"
const RICHTZEIT := 900.0          ## 15 min Spielzeit
const TIME_SCALE := 1.0           ## Echtzeit; Zeitraffer über Game.speed ([Z])
const START_CLOCK := 9.0 * 3600.0
const AW_MINUTEN := 15
const AW_PREIS := 22.5            ## € netto je angefangene 15 min

const QUESTIONS := [
	{"id": "was", "frage": "Was genau passiert, wenn Sie den Einschaltknopf drücken?",
		"antwort": "Gar nichts. Kein Lämpchen, kein Lüfter – einfach tot.",
		"notiz": "Kein Lebenszeichen: zuerst die Stromversorgung prüfen."},
	{"id": "seit", "frage": "Hat sich vor dem Problem etwas verändert?",
		"antwort": "Ich habe gestern den Schreibtisch umgeräumt und den PC dabei hinten an der Wand entlanggeschoben. Danach ging er nicht mehr an.",
		"notiz": "Umgeräumt und hinten angestoßen: Kabel und Schalter auf der Rückseite prüfen."},
	{"id": "kabel", "frage": "Haben Sie das Netzkabel mitgebracht?",
		"antwort": "Ja, das steckt hinten noch dran. Hab's einfach mit eingepackt.",
		"notiz": "Das Kundenkabel steckt noch hinten am Netzteil."},
	{"id": "daten", "frage": "Sind wichtige Daten auf dem Gerät – gibt es eine Sicherung?",
		"antwort": "Ja, meine ganze Buchhaltung! Gesichert hab ich ehrlich gesagt noch nie ...",
		"notiz": "Datensicherung ansprechen ist professionell (Haftung, DSGVO) – Folgeauftrag möglich."},
	# Fangfragen: unprofessionell oder voreilig, kosten Punkte
	{"id": "kennwort", "falle": true, "frage": "Können Sie mir Ihr Kennwort für den PC aufschreiben?",
		"antwort": "Äh ... muss das wirklich sein? Da sind meine ganzen Bankdaten drauf.",
		"notiz": "Falle: Kennwörter nie erfragen oder notieren (Datenschutz). Für Tests meldet sich der Kunde selbst an oder es gibt ein Testkonto."},
	{"id": "netzteil", "falle": true, "frage": "Soll ich Ihnen gleich ein neues Netzteil einbauen?",
		"antwort": "Was kostet das denn? Ist es denn kaputt?",
		"notiz": "Falle: Erst diagnostizieren, dann Teile tauschen. Methode vor Glück – ein Tausch ohne Befund kostet den Kunden Geld."},
]

const DOC_LINES := [
	{"id": "fa", "text": "Fehleraufnahme: Gerät lässt sich nicht einschalten (Kundenangabe: nach Umräumen)"},
	{"id": "sicht", "text": "Sichtprüfung: Kaltgerätekabel nicht vollständig in Netzteilbuchse eingesteckt"},
	{"id": "psu", "text": "Netzteil getauscht"},
	{"id": "inst", "text": "Instandsetzung: Kaltgerätekabel korrekt und fest gesteckt"},
	{"id": "schalter", "text": "Sichtprüfung/Instandsetzung: Netzteilschalter stand auf O (aus) – auf I gestellt"},
	{"id": "test1", "text": "Funktionstest: Kaltstart mit Bildausgabe, OS-Start i. O., ordnungsgemäß heruntergefahren"},
	{"id": "ram", "text": "Arbeitsspeicher getestet (Speichertest), keine Fehler"},
	{"id": "test2", "text": "Funktionstest wiederholt: komplett abgesteckt, neu verkabelt, 2. Kaltstart i. O."},
	{"id": "mb", "text": "Mainboard defekt – Austausch empfohlen"},
	{"id": "kunde", "text": "Kunde über Fehlerursache informiert"},
]

var ursache_antwort := "Ach, so einfach! Beim Umräumen hab ich das Kabel wohl halb rausgezogen und den kleinen Schalter hinten umgelegt. Danke für den Hinweis!"

var game_time := 0.0
var finished := false
var asked := {}
var ticket_created := false
var pc_on_bench := false
var carrying := false
## Stellplatz auf dem Tresen (TresenAblage), aktiv nur beim Tragen
var tresen = null
var bench = null               ## Workbench, auf der der PC steht
var informed := false
var case_opened := false
var ever_powered := false
var cycles: Array = []
var cur = null
var unplugged_since := {}
var doc := {}
var malus: Array = []
var schaden_gemeldet := false   ## selbst verursachten Schaden (Schadenskasse) dem Kunden offen gesagt
var events: Array = []
var result: Dictionary = {}
var _pc_tip_shown := false
## Aus den Schubladen genommene Werkzeuge und Verbrauchsmaterial (Name -> true)
var werkzeug := {}
var last_line := "Guten Tag! Mein PC geht einfach nicht mehr an. Gestern lief er noch. Können Sie mal draufschauen?"


# ---------------------------------------------------------------- Falldaten (in abgeleiteten Fällen überschreiben)

func auftrag_id() -> String:
	return AUFTRAG_ID


func titel() -> String:
	return TITEL


func richtzeit() -> float:
	return RICHTZEIT


func fragen() -> Array:
	return QUESTIONS


func ticket_zeilen() -> Array:
	return DOC_LINES


func ticket_nr() -> String:
	return "#20261221-01"


## Kunde: Name, Kürzel fürs Porträt, Rolle/Gerät, Nahansicht, Kleidungsfarbe
func kunde() -> Dictionary:
	return {"name": "Herr Albers", "kuerzel": "HA", "rolle": "Privatkunde · Office-PC",
		"info": "Herr Albers, Privatkunde. Hat seinen Office-PC mitgebracht.", "farbe": Color(0.25, 0.35, 0.55)}


## Ab wann der Kunde über die Ursache informiert werden kann
func _ursache_bekannt() -> bool:
	return ever_powered


## Kundengerät dieses Falls (wird von main.gd am Tresen abgestellt)
func neuer_pc() -> OfficePC:
	return OfficePC.new()


## Fehler am Gerät einbauen. c13 = Kaltgerätestecker des Kundenkabels.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	# Kundenkabel steckt nur halb im Netzteil, Netzteilschalter beim Umräumen auf O gestellt
	c13.insert_into(pc.c14, false, true)
	pc.set_psu(false)


func _process(delta: float) -> void:
	var pc = Game.pc
	for m in Game.monitors:
		m.refresh(pc)
	if finished:
		return
	game_time += delta * TIME_SCALE * Game.speed
	if carrying and Game.player:
		var cam: Camera3D = Game.player.camera
		var yaw: float = Game.player.rotation.y
		var fwd := Vector3(-sin(yaw), 0, -cos(yaw))
		pc.global_position = pc.global_position.lerp(Game.player.global_position + fwd * 0.55 + Vector3(0, 0.72, 0), minf(1.0, delta * 12.0))
		pc.rotation.y = lerp_angle(pc.rotation.y, yaw, minf(1.0, delta * 12.0))
		cam.force_update_transform()
	if cur != null and pc.state == OfficePC.S.RUNNING:
		for m in Game.monitors:
			if m.shows_desktop():
				cur["with_image"] = true
	if Game.hud:
		Game.hud.set_clock(_clock_text(), game_time > richtzeit())
		Game.hud.set_objective(_objective())


func add_time(sec: float) -> void:
	if not finished:
		game_time += sec


func log_event(t: String) -> void:
	events.append([game_time, t])


static func mmss(s: float) -> String:
	var i := int(s)
	return "%02d:%02d" % [i / 60, i % 60]


func _clock_text() -> String:
	var now := int(START_CLOCK + game_time)
	var t := "%02d:%02d Uhr   ·   Arbeitszeit %s / Richtzeit %s" % [now / 3600, (now / 60) % 60, mmss(game_time), mmss(richtzeit())]
	if Game.speed > 1.0:
		t += "      >> ZEITRAFFER x%d  [Z] beendet" % int(Game.speed)
	return t


func _objective() -> String:
	if not ticket_created:
		return "%s wartet am Tresen. Sprich %s an." % [kunde()["name"], "sie" if str(kunde()["name"]).begins_with("Frau") else "ihn"]
	if carrying:
		if ever_powered:
			return "Stelle den PC an einer Werkbank oder auf dem Tresen ab [E]."
		return "Trage den PC zu einer Werkbank und stelle ihn ab [E]. Welcher Monitor passt zu den Anschlüssen?"
	if not pc_on_bench:
		if ever_powered:
			return "Der PC steht auf dem Tresen. Übergib ihn dem Kunden."
		return "Bring den PC des Kunden in die Werkstatt."
	if not ever_powered:
		return "Finde heraus, warum der PC nicht startet."
	return "Teste das Gerät gründlich, dokumentiere im Ticket [N] und übergib es dem Kunden."


# ---------------------------------------------------------------- Tipp

## Tipp zur aktuellen Lage ([T]): nennt den nächsten sinnvollen Prüfschritt, nicht die Lösung
## auf einmal. Kostet 30 s Spielzeit und wird in der Nachbesprechung protokolliert.
func tipp() -> String:
	if finished:
		return ""
	Game.add_time(30, "tipp")   # Skill Ausschlussverfahren: 15 s
	var t := _tipp_text()
	log_event("Tipp genutzt")
	return t


func _tipp_text() -> String:
	var pc: OfficePC = Game.pc
	if not ticket_created:
		return "Sprich %s am Tresen an [E]. Frag nach, was genau passiert, und nimm dann das Gerät an." % kunde()["name"]
	if carrying:
		return "Stell den PC an einer Werkbank ab. Schau vorher, welche Bildausgänge er hat: Der Monitor muss dazu passen."
	if not pc_on_bench and not ever_powered:
		return "Nimm den PC vom Tresen [E] und trag ihn zu einer Werkbank in der Werkstatt."
	if not ever_powered:
		var schuko = Game.cables["power"].plug_a if Game.cables.has("power") else null
		if schuko != null and schuko.state != "plugged":
			return "Der PC braucht Strom: Steck das Kundenkabel in eine Steckdose im Kabelkanal der Werkbank."
		if pc.c14.plug == null or not pc.c14.plug.seated:
			return "Kein Lebenszeichen: Schau dir die Rückseite in der Nahansicht [F] an. Sitzt das Kaltgerätekabel ganz im Netzteil?"
		if not pc.psu_on:
			return "Kabel steckt fest, aber nichts passiert? Prüf den Schalter am Netzteil auf der Rückseite: I = ein, O = aus."
		return "Drück die Power-Taste vorne am Gehäuse [E]."
	var mit_bild := false
	for c in cycles:
		mit_bild = mit_bild or c["with_image"]
	if not mit_bild:
		return "Ohne Bild kein Funktionstest: Monitor ans Netz (Kabelkanal) und %s, dann neu starten." % _bild_hinweis()
	if pc.state != OfficePC.S.OFF:
		return "Fahr den PC ordnungsgemäß herunter: kurz auf die Power-Taste drücken, nicht 4 s halten."
	if not doc.get("test1", false):
		return "Dokumentiere im Ticket [N] nur, was du wirklich festgestellt und getan hast. Falsche Haken kosten Silber und Gold."
	if not informed:
		return "Erkläre %s die Ursache, bevor du das Gerät übergibst." % kunde()["name"]
	return "Alles erledigt? Bring den PC zum Tresen und übergib ihn."


# ---------------------------------------------------------------- Kunde

func talk_customer() -> void:
	if finished:
		return
	var opts: Array = []
	if not ticket_created:
		for q in fragen():
			if not asked.has(q["id"]):
				opts.append([frage_text(q), ask_question.bind(q["id"])])
		Annahmeprotokoll.vorschaden()
		if not Annahmeprotokoll.fotografiert:
			opts.append(["Gerät mit dem Kunden ansehen, Vorschäden fotografieren (Annahmeprotokoll)", _vorschaeden_fotografieren])
		opts.append(["> Gerät annehmen und Ticket anlegen", accept_device])
	else:
		if _ursache_bekannt() and not informed:
			opts.append(["Kunden über die Fehlerursache informieren", inform])
		if not Schadenskasse.eintraege().is_empty() and not schaden_gemeldet:
			opts.append(["Kunden offen sagen, was in der Werkstatt beschädigt wurde", _schaden_melden])
		var lbl := "> Gerät übergeben und abrechnen"
		if Game.pc.state != OfficePC.S.OFF:
			lbl += "   (Achtung: Der PC läuft noch!)"
		opts.append([lbl, handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var k := kunde()
	Game.hud.show_dialog(k["name"], last_line, opts, k["kuerzel"], k["rolle"])


## Text einer Kundenfrage im Gespräch; mit dem Skill Fragetechnik II sind Fangfragen markiert.
func frage_text(q: Dictionary) -> String:
	if q.get("falle", false) and Skills.hat("fragetechnik2"):
		return q["frage"] + "   (heikel)"
	return q["frage"]


func ask_question(id: String) -> void:
	for q in fragen():
		if q["id"] == id:
			asked[id] = true
			if q.get("falle", false):
				malus.append([-5, "Fangfrage gestellt: " + q["frage"]])
			Game.add_time(30, "fragen")
			last_line = "„%s“\n\nNotiz: %s" % [q["antwort"], q["notiz"]]
			log_event("Kundenfrage: " + q["frage"])
	talk_customer()


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")   # Ticket tippen: schneller mit besserer Tastatur
	last_line = "Alles klar, ich warte hier vorne. Danke!"
	log_event("Gerät angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket." % ticket_nr())


func inform() -> void:
	informed = true
	add_time(30)
	last_line = ursache_antwort
	log_event("Kunde über Ursache informiert")
	talk_customer()


func _vorschaeden_fotografieren() -> void:
	last_line = Annahmeprotokoll.fotografieren(self)
	talk_customer()


func _schaden_melden() -> void:
	schaden_gemeldet = true
	add_time(90)
	var l: Array = []
	for e in Schadenskasse.eintraege():
		l.append("%s (%s)" % [e["teil"], e["ursache"]])
	log_event("Kunden über selbst verursachten Schaden informiert")
	last_line = "„Gut, dass Sie es mir direkt sagen. Ersetzen Sie das bitte auf Ihre Kosten.“\n\nNotiz: Offen angesprochen: %s. Die Werkstatt trägt %d €." % ["; ".join(l), Schadenskasse.summe()]
	talk_customer()


func handover_dialog() -> void:
	Game.hud.show_dialog("Übergabe", "Gerät jetzt übergeben und abrechnen? Danach wird der Fall bewertet.",
		[["Ja, übergeben", handover], ["Abbrechen", talk_customer]], kunde()["kuerzel"], "Abrechnung")


func handover() -> Dictionary:
	if Game.pc.state != OfficePC.S.OFF:
		Game.pc.cut_power()
	add_time(60)
	log_event("Übergabe und Abrechnung")
	finished = true
	Schadenskasse.abrechnen(self, schaden_gemeldet)
	Schadenskasse.zuruecksetzen()
	Annahmeprotokoll.abrechnen(self)
	result = evaluate()
	var bisher := _bisher_beste()
	if FreiesSpiel.aktiv():
		# Freies Spiel: Lohn in die Werkstattkasse, danach kommt der nächste Kunde
		FreiesSpiel.abrechnen(self, result)
		var fs := _fortschritt_buchen(result, bisher)
		var s := _result_bbcode(result)
		var i := s.find("[b]Kriterien[/b]")
		s = s.insert(i, FreiesSpiel.bbcode() + "\n" + fs) if i >= 0 else s + FreiesSpiel.bbcode() + fs
		Game.hud.show_result(s, FreiesSpiel.naechster.bind(self), result["medal"], "Nächster Kunde")
	else:
		_ergebnis_speichern(result)
		var fs := _fortschritt_buchen(result, bisher)
		var s := _result_bbcode(result)
		var i := s.find("[b]Kriterien[/b]")
		s = s.insert(i, fs) if i >= 0 else s + fs
		Game.hud.show_result(s, restart, result["medal"])
	return result


## Beste frühere Medaille dieses Auftrags ("" = noch nie abgeschlossen). FallTages überschreibt das.
func _bisher_beste() -> String:
	return Auftraege.medaille(auftrag_id())


## Erfahrung und Ruf für das Ergebnis verbuchen (Skills, Ruf); legt xp, stufen, ruf in r ab und
## gibt den Abschnitt „Fortschritt“ für die Nachbesprechung zurück. Wer einen Auftrag ohne
## bessere Medaille wiederholt, bekommt nur ein Viertel der XP; im freien Spiel zählt jeder Kunde voll.
func _fortschritt_buchen(r: Dictionary, bisher: String) -> String:
	var medal: String = r["medal"]
	var wdh: bool = not FreiesSpiel.aktiv() and bisher != "" and Auftraege.RANG.get(bisher, 0) >= Auftraege.RANG.get(medal, 0)
	var x := Skills.xp_fuer(medal, richtzeit() / 60.0, wdh)
	var neu := Skills.gutschreiben(x)
	var ruf := Ruf.verbuchen(medal)
	r["xp"] = x
	r["stufen"] = neu
	r["ruf"] = ruf
	var s := "[b]Fortschritt[/b]  +%d XP%s  ·  Stufe %d" % [x, " (wiederholt, ein Viertel)" if wdh else "", Skills.stufe()]
	if neu > 0:
		s += "  [color=#ffd34d]Neue Stufe! Skillbaum [K]: %d Skillpunkt%s frei[/color]" % [Skills.punkte_frei(), "" if Skills.punkte_frei() == 1 else "e"]
	s += "\n[b]Ruf[/b]  %s%d  ·  %s%s\n\n" % ["+" if ruf >= 0 else "", ruf, Ruf.text(),
		"  [color=#ff9b6b]Reklamation – das spricht sich herum.[/color]" if medal == "keine" else ""]
	return s


## Speichert das Ergebnis (Pflichtauftrag: Auftragsbuch). FallTages überschreibt das.
func _ergebnis_speichern(r: Dictionary) -> void:
	Auftraege.eintragen(auftrag_id(), r["medal"])


func restart() -> void:
	get_tree().reload_current_scene()


# ---------------------------------------------------------------- Werkbank

func pc_prompt(_p) -> String:
	if not pc_on_bench:
		if ticket_created:
			return "PC des Kunden – [E] aufnehmen und in die Werkstatt tragen"
		return "PC des Kunden – erst annehmen (Kunden ansprechen)"
	return "PC-Gehäuse – [R] um 90° drehen · [L] %s · [E] aufnehmen (andere Werkbank)" % ("aufstellen" if Game.pc.liegt else "auf die Seite legen")


func pc_interact(_p) -> void:
	if ticket_created:
		carry_pc()
	else:
		Game.msg("Nimm das Gerät erst offiziell an: Kunden ansprechen und Ticket anlegen.")


func pc_alt(_p) -> void:
	if pc_on_bench:
		Game.pc.drehen()


## [L] PC auf die Seite legen (Seitenteil oben) bzw. wieder aufstellen.
func pc_legen() -> void:
	var pc: OfficePC = Game.pc
	if not pc_on_bench or pc.carried:
		Game.msg("Hinlegen geht nur auf einer Werkbank.")
		return
	if pc.rotating:
		return
	pc.hinlegen()
	if pc.liegt:
		Game.msg("PC auf die Seite gelegt, Seitenteil oben. [L] stellt ihn wieder auf.")
		log_event("PC zum Arbeiten hingelegt")
	else:
		Game.msg("PC wieder aufgestellt.")


## PC aufnehmen: Er folgt dem Spieler, bis er auf einer Werkbank abgestellt wird.
## Steckt noch etwas an der Werkbank, wird es vorher abgezogen (das Kundenkabel bleibt am PC).
func carry_pc() -> void:
	if Game.pc.rotating:
		return
	if carrying or Game.pc.state != OfficePC.S.OFF:
		if Game.pc.state != OfficePC.S.OFF:
			Game.msg("Erst herunterfahren – ein laufender PC wird nicht herumgetragen.")
		return
	var pc: OfficePC = Game.pc
	var pulled := 0
	for p in pc.ports.values():
		if p.plug and p != pc.c14:
			p.plug.pull_out(null)
			pulled += 1
	var cust = pc.c14.plug.cable.other(pc.c14.plug) if pc.c14.plug else null
	if cust != null and cust.state == "plugged":
		cust.pull_out(null)
		pulled += 1
	if cust != null:
		cust.set_rest_local(pc, Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.04, 0.0, 0.28)))
		cust.go_rest()
	pc.aufrichten()
	carrying = true
	pc.carried = true
	_set_collision(pc, false)
	# Stecker, die mit dem PC getragen werden, dürfen den Spieler nicht ausbremsen
	for pl in _mitgetragene_stecker(pc) if Game.player else []:
		Game.player.add_collision_exception_with(pl)
	for b in Game.benches:
		b.set_place_mode(true)
	if tresen:
		tresen.set_place_mode(true)
	add_time(15)
	if pulled > 0:
		Game.msg("%d Kabel abgezogen. PC aufgenommen." % pulled)
	else:
		Game.msg("PC aufgenommen. Stell ihn an einer Werkbank ab – blau markiert ist der Stellplatz.")
	log_event("PC aufgenommen")


func place_pc(b) -> void:
	if not carrying:
		return
	carrying = false
	pc_on_bench = true
	bench = b
	Game.bench = b
	Game.strip = b.duct
	var pc: OfficePC = Game.pc
	pc.carried = false
	for pl in _mitgetragene_stecker(pc) if Game.player else []:
		Game.player.remove_collision_exception_with(pl)
	for x in Game.benches:
		x.set_place_mode(false)
	if tresen:
		tresen.set_place_mode(false)
	var tw: Tween = pc.create_tween()
	tw.tween_property(pc, "global_position", b.pc_spot(), 0.35)
	tw.parallel().tween_property(pc, "rotation:y", b.global_rotation.y, 0.35)
	tw.tween_callback(func(): _set_collision(pc, true))
	if pc.c14.plug:
		var cust = pc.c14.plug.cable.other(pc.c14.plug)
		if cust != null and cust.state == "rest":
			cust.set_rest(b.schuko_rest())
			cust.go_rest()
	add_time(15)
	log_event("PC auf Werkbank %d gestellt" % b.no)
	Game.msg("PC steht auf Werkbank %d (Monitor: %s). [F] Nahansicht, [R] drehen, [L] hinlegen." % [b.no, b.monitor.model_name])


## PC zurück auf den Tresen stellen (z. B. zur Übergabe). Er hat dort keinen Strom.
func place_pc_tresen(t) -> void:
	if not carrying:
		return
	carrying = false
	pc_on_bench = false
	bench = null
	Game.bench = null
	Game.strip = null
	var pc: OfficePC = Game.pc
	pc.carried = false
	for pl in _mitgetragene_stecker(pc) if Game.player else []:
		Game.player.remove_collision_exception_with(pl)
	for x in Game.benches:
		x.set_place_mode(false)
	t.set_place_mode(false)
	var tw: Tween = pc.create_tween()
	tw.tween_property(pc, "global_position", t.global_position, 0.35)
	tw.parallel().tween_property(pc, "rotation:y", t.global_rotation.y, 0.35)
	tw.tween_callback(func(): _set_collision(pc, true))
	if pc.c14.plug:
		var cust = pc.c14.plug.cable.other(pc.c14.plug)
		if cust != null and cust.state == "rest":
			cust.set_rest(t.schuko_rest())
			cust.go_rest()
	add_time(15)
	log_event("PC auf den Tresen gestellt")
	Game.msg("PC steht auf dem Tresen. Für Tests zurück an eine Werkbank tragen [E].")


## Kundenkabel am PC: Stecker in der C14-Buchse und das andere Ende, das auf dem PC liegt.
func _mitgetragene_stecker(pc: OfficePC) -> Array:
	var r := []
	if pc.c14.plug:
		r.append(pc.c14.plug)
		var other = pc.c14.plug.cable.other(pc.c14.plug)
		if other != null:
			r.append(other)
	return r


static func _set_collision(n: Node, on: bool) -> void:
	if n is CollisionObject3D:
		n.collision_layer = 1 if on else 0
	for c in n.get_children():
		_set_collision(c, on)


func werkzeug_nehmen(name_: String) -> void:
	if werkzeug.has(name_):
		Game.msg("%s hast du schon dabei." % name_)
		return
	werkzeug[name_] = true
	add_time(5)
	log_event("%s aus der Schublade genommen" % name_)
	Game.msg("%s genommen." % name_)


func on_case_opened() -> void:
	log_event("Gehäuse geöffnet")
	if Game.pc.has_power():
		malus.append([-10, "Gehäuse unter Spannung geöffnet – vorher Netzstecker ziehen!"])
		Game.msg("GEFAHR: Gehäuse geöffnet, während das Gerät am Strom hängt!")
	if not case_opened:
		case_opened = true
		malus.append([-5, "Gehäuse unnötig geöffnet – der Fehler war von außen erkennbar."])
		Game.msg("Achtung: Ohne ESD-Ausrüstung im Gehäuse – Risiko für Bauteile! (ESD-Armband gibt es später im Shop.)")


## Womit das OS gerade bedient werden kann: "maus" (Klicken), "tastatur" (Windows-Taste,
## Pfeile, Enter) oder "" (nichts angeschlossen). Mit Maus wird geklickt, auch wenn die Tastatur steckt.
func os_eingabe() -> String:
	if Game.pc.has_mouse():
		return "maus"
	if Game.pc.has_keyboard():
		return "tastatur"
	return ""


## [E] am Monitor: Mit Desktop setzt man sich an den PC (Bildschirmmodus), sonst Statusmeldung.
func on_monitor_click(m) -> void:
	if m.shows_desktop() or (m.zeigt_firmware() and Game.pc.has_method("bios_taste")):
		Game.hud.bildschirm.betreten(m)
		if os_eingabe() == "":
			Game.msg("Weder Maus noch Tastatur angeschlossen – kein Mauszeiger, keine Tastenanschläge. Das OS lässt sich nicht bedienen.")
		elif os_eingabe() == "tastatur":
			Game.msg("Keine Maus: Startmenü über die Windows-Taste, Auswahl mit Pfeiltasten und Enter.")
	else:
		Game.msg("%s: %s" % [m.model_name, m.status_text()])


func _os_shutdown() -> void:
	Game.hud.close_dialog()
	add_time(Peripherie.eingabe_zeit(10))
	log_event("OS: Herunterfahren gewählt")
	Game.pc.request_shutdown()


func _os_restart() -> void:
	Game.hud.close_dialog()
	add_time(Peripherie.eingabe_zeit(10))
	log_event("OS: Neustart gewählt")
	Game.pc.request_restart()


## Welcher Bildausgang des Kunden-PCs passt an welche Werkbank.
func _bild_hinweis() -> String:
	match Game.pc.get("bauform") if Game.pc else "standard":
		"alt":
			return "per VGA oder DVI-D anschließen – der ältere PC hat kein HDMI/DP, das passt nur an den Monitor von Werkbank 1"
		"usbc":
			return "per USB-C-Kabel an einen USB-C-Ausgang mit DP-Symbol anschließen – Bild nur über USB-C, passt an den Monitor von Werkbank 3"
	return "per HDMI oder DisplayPort ans Mainboard anschließen (kein VGA/DVI am Gerät, USB-C nur Daten)"


func open_ticket() -> void:
	if finished:
		return
	if not ticket_created:
		Game.msg("Noch kein Ticket – erst den Kunden ansprechen und das Gerät annehmen.")
		return
	var k := kunde()
	Game.hud.show_ticket("Ticket %s · %s · %s" % [ticket_nr(), k["name"], str(k["rolle"]).split(" · ")[-1]], ticket_zeilen(), doc, save_doc)


func save_doc(d: Dictionary) -> void:
	if d != doc:
		Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
		log_event("Ticket dokumentiert")
	doc = d


# ---------------------------------------------------------------- Ereignisse

func on_plug_changed(plug, inserted: bool) -> void:
	if not inserted:
		unplugged_since[plug.cable.kind] = true
	var where: String = plug.port.label_text if plug.port else ""
	log_event(("%s eingesteckt/angedrückt: %s" % [plug.label_text, where]) if inserted else ("%s gezogen" % plug.label_text))


func on_post_start() -> void:
	ever_powered = true
	cur = {"with_image": false, "clean": false,
		"recabled": unplugged_since.has("power") and unplugged_since.has("video")}
	cycles.append(cur)
	unplugged_since.clear()
	log_event("PC eingeschaltet (POST)")


func on_os_started() -> void:
	log_event("Betriebssystem gestartet")


func on_pc_off(clean: bool) -> void:
	if cur != null:
		cur["clean"] = clean
		cur = null
	if clean:
		log_event("Ordnungsgemäß heruntergefahren")
	else:
		log_event("Hart ausgeschaltet / Strom getrennt")
		malus.append([-5, "Gerät hart ausgeschaltet bzw. im Betrieb vom Strom getrennt."])


# ---------------------------------------------------------------- Bewertung

func _doc_truth(id: String, good: int, recabled_good: bool) -> bool:
	match id:
		"fa":
			return true
		"sicht", "inst", "schalter":
			return ever_powered
		"test1":
			return good >= 1
		"test2":
			return recabled_good
		"kunde":
			return informed
	return false


## Pflichtzeilen im Ticket (ohne sie kein Silber).
func _doc_core() -> bool:
	return doc.get("fa", false) and doc.get("inst", false) and doc.get("schalter", false)


func _doc_core_text() -> String:
	return "Ticket: Fehleraufnahme, Kabel und Netzteilschalter dokumentiert"


func _bronze_text() -> String:
	return "Fehler behoben: Gerät startet (Kaltgerätekabel fest gesteckt, Netzteilschalter auf I)"


func evaluate() -> Dictionary:
	var good := 0
	var recabled_good := false
	for c in cycles:
		if c["with_image"] and c["clean"]:
			good += 1
			if good >= 2 and c["recabled"]:
				recabled_good = true
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], good, recabled_good):
			false_claims.append(l["text"])
	var doc_core: bool = _doc_core()
	var doc_ok: bool = false_claims.is_empty() and doc_core
	var in_time := game_time <= richtzeit()
	var bronze := ever_powered
	var silver: bool = bronze and good >= 1 and doc_ok and doc.get("test1", false)
	var gold: bool = silver and recabled_good and doc.get("test2", false) and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, _bronze_text()],
		[good >= 1, "Kaltstart mit Bildausgabe, OS-Start beobachtet, ordnungsgemäß heruntergefahren"],
		[doc_core, _doc_core_text()],
		[false_claims.is_empty(), "Ticket: keine falschen Angaben"],
		[doc.get("test1", false), "Ticket: Funktionstest dokumentiert"],
		[recabled_good, "Sonderleistung: komplett abgesteckt, neu verkabelt, 2. Kaltstart mit Bild i. O."],
		[doc.get("test2", false), "Ticket: Wiederholungstest dokumentiert"],
		[informed, "Kunde über die Ursache informiert"],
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
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": good, "time": game_time}


## Zusätzlicher Abschnitt in der Nachbesprechung (z. B. Lohn im Tagesauftrag).
func _extra_bbcode(_r: Dictionary) -> String:
	return ""


func _result_bbcode(r: Dictionary) -> String:
	var colors := {"gold": "#ffd34d", "silber": "#d8dde3", "bronze": "#d08a4e", "keine": "#ff6b6b"}
	var names := {"gold": "GOLD", "silber": "SILBER", "bronze": "BRONZE", "keine": "NICHT BEHOBEN – Reklamation"}
	var s := "[center][b][font_size=20]%s[/font_size][/b]\n[font_size=28][color=%s]%s[/color][/font_size][/center]\n\n" % [titel(), colors[r["medal"]], names[r["medal"]]]
	s += "[b]Kriterien[/b]\n"
	for c in r["criteria"]:
		s += "[color=%s]%s[/color]  %s\n" % ["#7be07b" if c[0] else "#ff7b7b", "[+]" if c[0] else "[  ]", c[1]]
	for fc in r["false_claims"]:
		s += "[color=#ff7b7b]Falsche Angabe im Ticket:[/color] %s\n" % fc
	if not malus.is_empty():
		s += "\n[b]Abzüge[/b]\n"
		for m in malus:
			s += "[color=#ff9b6b]%d[/color]  %s\n" % [m[0], m[1]]
	s += "\n[b]Punkte:[/b] %d    [b]Abrechnung:[/b] %d AW à %d min = %.2f € netto\n" % [r["points"], r["aw"], AW_MINUTEN, r["preis"]]
	s += "\n[b]Dein Ablauf (Spielzeit)[/b]\n"
	var start := maxi(0, events.size() - 22)
	for i in range(start, events.size()):
		s += "%s  %s\n" % [mmss(events[i][0]), events[i][1]]
	s += _extra_bbcode(r)
	s += "\n[b]Idealer Weg[/b]\n" + _idealer_weg()
	return s


func _idealer_weg() -> String:
	var s := "Offene Fragen stellen, Gerät annehmen, Sichtprüfung der Rückseite (Nahansicht [F]): Kaltgerätekabel sitzt nicht ganz -> andrücken, Netzteilschalter steht auf O -> auf I stellen. "
	s += "An einer Werkbank mit passendem Monitor arbeiten, Monitor ans Netz (Kabelkanal), Monitor %s, Tastatur/Maus an USB. " % _bild_hinweis()
	s += "Starten, OS-Start abwarten, ordnungsgemäß herunterfahren. Alles abstecken, neu verkabeln, zweiter Kaltstart. "
	s += "Gehäuse bleibt zu. Ticket wahrheitsgemäß dokumentieren, Kunden auf die Ursache hinweisen, übergeben."
	return s
