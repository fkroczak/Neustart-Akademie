class_name FallNotebook
extends Fall1
## Vorlage für Notebook-Aufträge (Kapitel 9): Kundin oder Kunde bringt das Notebook „Kronwerk Pendel 14 G3“
## mit seinem USB-C-Netzteil an den Tresen. Gearbeitet wird an einer Werkbank: [R] Deckel auf/zu, [L] umdrehen,
## [E] Feinarbeit (Unterseite bzw. Display), [E] bei zugeklapptem Notebook aufnehmen. Ersatzteile liegen im Karton
## vor Werkbank 2, daneben der Sammelbehälter für Lithium-Akkus. Abgeleitete Fälle setzen den Fehler in
## notebook_einrichten(), die Teile in ersatzteile() und bewerten in evaluate().
## Koordinaten: Karton und Sammelbehälter lokal zu Werkbank 2 (+X aus Spielersicht links, Vorderkante z = −0,4).

var nb: Notebook
var karton: Clickable
var sammelbox: Clickable
var freigabe := false
var entsorgt := false
var _karton_text: Label3D


func neuer_pc() -> OfficePC:
	nb = Notebook.new()
	nb.os_benutzer = "kunde"
	notebook_einrichten(nb)
	return nb


## Fehler am Notebook setzen (vor dem Einfügen in den Baum).
func notebook_einrichten(_n: Notebook) -> void:
	pass


## Teile im Karton: [[Name im Werkzeug, Beschreibung], …]
func ersatzteile() -> Array:
	return []


## Das Kaltgerätekabel aus main.gd braucht ein Notebook nicht: Es kommt mit seinem USB-C-Netzteil.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	var alt: Cable = c13.cable
	alt.visible = false
	Fall1._set_collision(alt, false)
	alt.process_mode = Node.PROCESS_MODE_DISABLED
	var rest := Transform3D(Basis(Vector3.UP, 0.4), pc.position + Vector3(-0.26, 0, -0.12))
	var nt := nb.netzteil_bauen(pc.get_parent(), rest)
	nt.plug_a.insert_into(nb.c14, true, true)
	_karton_bauen(Game.benches[1])


func _exit_tree() -> void:
	for n in [karton, sammelbox]:
		if is_instance_valid(n):
			n.queue_free()


func _karton_bauen(bank: Workbench) -> void:
	karton = Clickable.new()
	karton.display_name = "Karton Ersatzteile (Notebook)"
	karton.position = Vector3(-0.35, 0.05, -0.62)
	bank.add_child(karton)
	Build.box(karton, Vector3(0.4, 0.1, 0.28), Vector3.ZERO, Color(0.62, 0.48, 0.3))
	Build.collider(karton, Vector3(0.4, 0.1, 0.28))
	_karton_text = Build.label(karton, "Ersatzteile · %s" % Notebook.MODELL, Vector3(0, 0.051, 0), 30, Color(0.15, 0.1, 0.05), 0.0008)
	_karton_text.rotation_degrees = Vector3(-90, 180, 0)
	karton.prompt_cb = func(_p): return "Karton Ersatzteile – [E] Teil entnehmen"
	karton.on_interact = func(_p): karton_dialog()
	karton.inspect_cb = func(): return _karton_ansicht()
	sammelbox = Clickable.new()
	sammelbox.display_name = "Sammelbehälter Lithium-Akkus"
	sammelbox.position = Vector3(0.05, 0.15, -0.62)
	bank.add_child(sammelbox)
	Build.box(sammelbox, Vector3(0.26, 0.3, 0.22), Vector3.ZERO, Color(0.85, 0.55, 0.1))
	Build.box(sammelbox, Vector3(0.27, 0.02, 0.23), Vector3(0, 0.155, 0), Color(0.15, 0.15, 0.15))
	Build.collider(sammelbox, Vector3(0.26, 0.32, 0.22))
	var l := Build.label(sammelbox, "Lithium-Akkus\nPole abkleben!\nin Sand lagern", Vector3(0, 0.02, -0.111), 30, Color(0.1, 0.1, 0.1), 0.0008)
	l.rotation_degrees.y = 180
	sammelbox.prompt_cb = func(_p): return "Sammelbehälter Lithium-Akkus (Stahlfass mit Sand) – %s" % ("[E] Pole abkleben, Altakku einlegen" if _altakku() != "" else "leer bis auf Sand")
	sammelbox.on_interact = func(_p): akku_entsorgen()
	sammelbox.inspect_text = "Brandschutz-Sammelbehälter für Lithium-Akkus: Stahlfass mit Vermiculit/Sand. Beschädigte oder geblähte Akkus mit abgeklebten Polen einzeln einlegen. Der Behälter geht an den Entsorger (Batteriegesetz), nie in den Hausmüll."


func _karton_ansicht() -> String:
	var l: Array = []
	for t in ersatzteile():
		l.append("%s%s" % [t[1], " (entnommen)" if werkzeug.has(t[0]) else ""])
	return "Ersatzteile aus dem Lager:\n" + ("\n".join(l) if not l.is_empty() else "leer")


func karton_dialog() -> void:
	var opts: Array = []
	for t in ersatzteile():
		if not werkzeug.has(t[0]) and not _verbaut(t[0]):
			opts.append(["%s entnehmen" % t[1], teil_nehmen.bind(t[0])])
	opts.append(["Schließen", Game.hud.close_dialog])
	Game.hud.show_dialog("Karton Ersatzteile", "Was brauchst du?" if opts.size() > 1 else "Der Karton ist leer.", opts, "ET", "Lager")


## Wurde ein Teil schon eingebaut? (dann nicht noch einmal anbieten)
func _verbaut(_name: String) -> bool:
	return false


func teil_nehmen(name_: String) -> void:
	werkzeug[name_] = true
	Game.add_time(15, "sicht")
	log_event("Ersatzteil entnommen: %s" % name_)
	Game.msg("%s entnommen – in der Feinarbeit steht es jetzt in der Werkzeugleiste." % name_)
	Game.hud.close_dialog()


func _altakku() -> String:
	for n in ["Altakku (gebläht)", "Altakku"]:
		if werkzeug.has(n):
			return n
	return ""


func akku_entsorgen() -> void:
	var n := _altakku()
	if n == "":
		Game.msg("Hier kommen nur ausgebaute Lithium-Akkus hinein.")
		return
	werkzeug.erase(n)
	entsorgt = true
	Game.add_time(40, "sicht")
	Game.msg("Pole mit Isolierband abgeklebt, Akku einzeln in den Sand gelegt, Deckel zu.")
	log_event("Altakku mit abgeklebten Polen in den Lithium-Sammelbehälter gelegt")


# ---------------------------------------------------------------- Bedienung am Gerät

func pc_prompt(_p) -> String:
	if not pc_on_bench:
		if ticket_created:
			return "Notebook – [E] aufnehmen und in die Werkstatt tragen · [R] Deckel %s" % ("zuklappen" if nb.deckel_offen else "öffnen")
		return "Notebook des Kunden – erst annehmen (Kunden ansprechen)"
	if nb.liegt:
		return "Notebook (umgedreht) – [E] Feinarbeit an der Unterseite · [L] wieder umdrehen"
	if nb.deckel_offen:
		return "Notebook – [E] Feinarbeit am Display · [R] Deckel zuklappen"
	return "Notebook – [E] aufnehmen (andere Werkbank) · [R] Deckel öffnen · [L] umdrehen (Unterseite)"


func pc_interact(p) -> void:
	if pc_on_bench and (nb.liegt or nb.deckel_offen):
		nb.feinarbeit()
		return
	super(p)


func pc_alt(_p) -> void:
	if nb.liegt:
		Game.msg("Erst wieder umdrehen [L].")
		return
	nb.deckel(not nb.deckel_offen)


func pc_legen() -> void:
	if not pc_on_bench or nb.carried:
		Game.msg("Umdrehen geht nur auf einer Werkbank.")
		return
	if nb.rotating:
		return
	var vorher := nb.liegt
	nb.hinlegen()
	if nb.liegt != vorher:
		Game.msg("Notebook umgedreht – %s" % ("Unterseite oben. [E] Feinarbeit." if nb.liegt else "wieder richtig herum."))
		log_event("Notebook %s" % ("umgedreht (Unterseite oben)" if nb.liegt else "wieder aufgestellt"))


func carry_pc() -> void:
	if nb.liegt or nb.deckel_offen:
		Game.msg("Erst zuklappen und richtig herum legen, dann tragen.")
		return
	super()


# ---------------------------------------------------------------- Ablauf

func _objective() -> String:
	if not ticket_created:
		return super()
	if carrying:
		return "Stell das Notebook an einer Werkbank ab [E]."
	if not pc_on_bench:
		if finished_ready():
			return "Das Notebook steht auf dem Tresen. Übergib es."
		return "Bring das Notebook in die Werkstatt an eine Werkbank."
	return nb_ziel()


## Nächster Schritt (abgeleitete Fälle).
func nb_ziel() -> String:
	return "Reparieren, testen, dokumentieren [N], übergeben."


func finished_ready() -> bool:
	return ever_powered


func _tipp_text() -> String:
	if not ticket_created:
		return "Sprich %s am Tresen an [E]. Frag nach den Anzeichen und hol die Freigabe für Ersatzteile, bevor du sie einbaust." % kunde()["name"]
	if carrying:
		return "Stell das Notebook an einer Werkbank ab."
	if not pc_on_bench:
		return "Nimm das Notebook vom Tresen [E] und trag es an eine Werkbank."
	return nb_tipp()


func nb_tipp() -> String:
	return "Erst stromlos machen: Netzteil ab, Akku trennen. Dann in der Feinarbeit Schritt für Schritt."


## Gerät wieder vollständig zusammengebaut (alle Schrauben mit richtiger Länge, alles gesteckt).
func zusammengebaut() -> bool:
	return nb.boden == "zu" and nb.boden_richtig() and nb.akku_ort == "drin" and nb.akku_schrauben_drin() == 4 \
		and nb.akku_steckt and nb.panel_lage == "drin" and nb.blende == "dran" and nb.panel_schrauben_drin() == 4 \
		and nb.tastatur_intern() and not nb.scharnier_lose()


## Bewertung nach dem gemeinsamen Muster. kriterien: [[bool, Text], …] in Reihenfolge Bronze, Silber, Gold.
func _bewerten(bronze: bool, silber_extra: Array, gold_extra: Array, kern: Array) -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core := true
	for k in kern:
		doc_core = doc_core and doc.get(k, false)
	var in_time := game_time <= richtzeit()
	var silber := bronze and doc_core and false_claims.is_empty()
	for c in silber_extra:
		silber = silber and c[0]
	var gold := silber and in_time
	for c in gold_extra:
		gold = gold and c[0]
	var medal := "gold" if gold else ("silber" if silber else ("bronze" if bronze else "keine"))
	var crit: Array = [[bronze, _bronze_text()]]
	crit += silber_extra
	crit.append([doc_core and false_claims.is_empty(), "Ticket: Meldung, Reparatur und Test dokumentiert, keine falschen Angaben"])
	crit += gold_extra
	crit.append([in_time, "Innerhalb der Richtzeit (%s / %s)" % [mmss(game_time), mmss(richtzeit())]])
	var points: int = {"gold": 100, "silber": 75, "bronze": 50, "keine": 0}[medal]
	for q in fragen():
		if asked.has(q["id"]) and not q.get("falle", false):
			points += 2
	for m in malus:
		points += m[0]
	var aw := int(ceil(game_time / (AW_MINUTEN * 60.0)))
	return {"medal": medal, "criteria": crit, "false_claims": false_claims, "points": points,
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": 0, "time": game_time}


func handover() -> Dictionary:
	if _altakku() != "":
		malus.append([-5, "Ausgebauter Lithium-Akku offen auf der Werkbank liegen gelassen (Brandgefahr) – gehört in den Sammelbehälter."])
	return super()
