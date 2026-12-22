class_name FensterDruckauftraege
extends RefCounted
## Warteschlangenfenster „Werkstatt-Laser“ (aus der Druckverwaltung, Auftrag 6.5): Aufträge mit Status, Besitzer
## und Seiten, „Abbrechen“ für einen Auftrag und „Alle Dokumente abbrechen“. Aufbau wie unter Windows.
## Daten: Drucker.spooler. Keine Koordinaten; Fenster im SubViewport.


static func oeffnen(os, dr: Drucker, fertig: Callable) -> FensterOSFenster:
	var f := FensterAD._dialog(os, "Werkstatt-Laser – Druckwarteschlange", 640.0)
	f.id = "druckauftraege"
	var v := f.inhalt
	var sp: Druckspooler = dr.spooler
	var kopf := FensterKonsolen._label("", 12, Color(0.7, 0.2, 0.1), 600)
	v.add_child(kopf)
	var t := FensterKonsolen._tabelle(["Dokumentname", "Status", "Besitzer", "Seiten"], [], [260, 190, 100, 60])
	t.custom_minimum_size = Vector2(0, 150)
	v.add_child(t)
	var laden := func():
		t.clear()
		var w := t.create_item()
		var liste: Array = sp.auftraege if sp != null and sp.dienst_an else []
		for a in liste:
			var it := t.create_item(w)
			it.set_text(0, a["name"])
			it.set_text(1, a["status"])
			it.set_text(2, a["besitzer"])
			it.set_text(3, str(a["seiten"]))
		kopf.text = dr.status_am_pc() if dr.status_am_pc() != "Bereit" else ""
		if sp != null and not sp.dienst_an:
			kopf.text = "Der Vorgang konnte nicht abgeschlossen werden. Der Druckwarteschlange-Dienst wird nicht ausgeführt."
		fertig.call()
	var k_ab := FensterOSFenster.knopf("Abbrechen")
	k_ab.pressed.connect(func():
		var it := t.get_selected()
		if it == null or sp == null:
			return
		sp.abbrechen(it.get_index())
		laden.call())
	var k_alle := FensterOSFenster.knopf("Alle Dokumente abbrechen")
	k_alle.pressed.connect(func():
		if sp == null:
			return
		for i in range(sp.auftraege.size() - 1, -1, -1):
			sp.abbrechen(i)
		laden.call())
	var k_s := FensterOSFenster.knopf("Schließen")
	k_s.pressed.connect(f.schliessen)
	v.add_child(FensterKonsolen._knopfleiste([k_ab, k_alle, k_s]))
	laden.call()
	f.set_meta("liste", t)
	f.set_meta("felder", {"abbrechen": k_ab, "alle": k_alle, "kopf": kopf})
	FensterAD._zeigen(os, f)
	Game.add_time(10)
	if Game.fall and Game.fall.has_method("warteschlange_angesehen"):
		Game.fall.warteschlange_angesehen()
	return f
