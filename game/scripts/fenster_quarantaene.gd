class_name FensterQuarantaene
extends RefCounted
## Seite „Quarantäne“ im Wolke 365 Admin Center (4.37): Nachrichten in Quarantäne mit Grund und Status
## (Kopfzeilen anzeigen, Freigeben, Löschen), Mandantenliste gesperrter Absender (Entfernen, Hinzufügen) und
## Testmail von extern. Daten: `KundenWolke.mailschutz` (`KundenMailschutz`). Keine Koordinaten.

const BREITE := 720


static func seite(_os, f: FensterOSFenster, box: VBoxContainer, w: KundenWolke, zeigen: Callable) -> void:
	box.add_child(FensterKonsolen._label("Quarantäne", 16))
	var m: KundenMailschutz = w.mailschutz
	if m == null:
		box.add_child(FensterKonsolen._label("Keine Nachrichten in Quarantäne.", 12))
		return
	var z: Array = []
	for n in m.nachrichten:
		z.append([n["datum"], n["von"], n["betreff"], n["grund"], n["status"]])
	var t := FensterWolke._tabelle(["Empfangen", "Absender", "Betreff", "Grund", "Status"], z, [110, 215, 200, 160, 95])
	t.custom_minimum_size = Vector2(0, 160)
	box.add_child(t)
	var erg := FensterKonsolen._label("", 12, FensterAD.TEXT, BREITE)
	var nr := func() -> int:
		var it := t.get_selected()
		if it == null:
			return -1
		return it.get_index()
	var k_k := FensterOSFenster.knopf("Kopfzeilen anzeigen")
	k_k.pressed.connect(func():
		var i: int = nr.call()
		if i >= 0:
			erg.text = m.kopfzeilen(i))
	var k_f := FensterOSFenster.knopf("Freigeben")
	k_f.pressed.connect(func():
		var i: int = nr.call()
		if i >= 0:
			var r := m.freigeben(i)
			zeigen.call()
			_ergebnis(f, r))
	var k_l := FensterOSFenster.knopf("Löschen")
	k_l.pressed.connect(func():
		var i: int = nr.call()
		if i >= 0:
			var r := m.loeschen(i)
			zeigen.call()
			_ergebnis(f, r))
	box.add_child(FensterKonsolen._knopfleiste([k_k, k_f, k_l]))
	box.add_child(erg)
	# Sperrliste
	box.add_child(FensterKonsolen._label("Mandantenliste gesperrter Absender", 14, FensterWolke.AKZENT))
	var gl := FensterWolke._tabelle(["Domäne oder Adresse"], m.gesperrt.map(func(g): return [g]), [360])
	gl.custom_minimum_size = Vector2(380, 80)
	box.add_child(gl)
	var ev := VBoxContainer.new()
	var eingabe := FensterAD._feld(ev, "Neuer Eintrag:")
	eingabe.placeholder_text = "Domäne oder Adresse"
	var k_e := FensterOSFenster.knopf("Entfernen")
	k_e.pressed.connect(func():
		var it := gl.get_selected()
		if it != null:
			m.sperre_entfernen(it.get_text(0))
			zeigen.call())
	var k_h := FensterOSFenster.knopf("Hinzufügen")
	k_h.pressed.connect(func():
		if m.sperre_hinzufuegen(eingabe.text):
			zeigen.call())
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_BEGIN
	h.add_child(ev)
	for k in [k_h, k_e]:
		k.size_flags_vertical = Control.SIZE_SHRINK_END
		h.add_child(k)
	box.add_child(h)
	# Test
	box.add_child(FensterKonsolen._label("Testmail von extern", 14, FensterWolke.AKZENT))
	var absender: Array = []
	for n in m.nachrichten:
		if not n["von"] in absender:
			absender.append(n["von"])
	var wahl := OptionButton.new()
	for a in absender:
		wahl.add_item(a)
	var k_t := FensterOSFenster.knopf("Testmail senden")
	var test := FensterKonsolen._label("", 12, FensterWolke.AKZENT, BREITE)
	k_t.pressed.connect(func():
		if wahl.item_count > 0:
			var von: String = wahl.get_item_text(wahl.selected)
			var an := ""
			for n in m.nachrichten:
				if n["von"] == von:
					an = n["an"]
			test.text = m.testmail(von, an))
	var h2 := HBoxContainer.new()
	h2.add_child(wahl)
	h2.add_child(k_t)
	box.add_child(h2)
	box.add_child(test)
	f.set_meta("liste", t)
	f.set_meta("felder", {"tabelle": t, "kopf": k_k, "freigeben": k_f, "loeschen": k_l, "ergebnis": erg,
		"sperrliste": gl, "eingabe": eingabe, "entfernen": k_e, "hinzufuegen": k_h, "absender": wahl, "testmail": k_t, "test": test})


## Ergebnistext über den Neuaufbau der Seite retten.
static func _ergebnis(f: FensterOSFenster, text: String) -> void:
	var felder: Dictionary = f.get_meta("felder", {})
	if felder.has("ergebnis") and is_instance_valid(felder["ergebnis"]):
		(felder["ergebnis"] as Label).text = text
