class_name FensterKonsolen
extends RefCounted
## Verwaltungskonsolen von Fenster OS, aufgebaut und benannt wie unter Windows 11:
## Geräte-Manager (devmgmt.msc), Datenträgerverwaltung (diskmgmt.msc), Computerverwaltung
## (compmgmt.msc), Netzwerkverbindungen (ncpa.cpl), Systeminformationen (msinfo32), Task-Manager,
## Programme und Features (appwiz.cpl), Ereignisanzeige (eventvwr.msc), Dienste (services.msc),
## Systemsteuerung, Systemeigenschaften (sysdm.cpl), Druckverwaltung, Freigegebene Ordner, Remotedesktop.
## Hersteller- und Produktnamen sind fiktiv; Daten kommen, wo es sie gibt, aus der Simulation.

const TEXT := Color(0.1, 0.1, 0.12)
const AKZENT := Color(0.0, 0.37, 0.72)


## Alle Konsolen beim Fenster OS anmelden.
static func registrieren(os) -> void:
	for id in ["powercfg", "devmgmt", "diskmgmt", "compmgmt", "ncpa", "msinfo32", "taskmgr", "appwiz", "eventvwr",
			"services", "control", "sysdm", "printmanagement", "fsmgmt", "mstsc"]:
		var kennung: String = id
		os.app_fabriken[kennung] = func(o): return oeffnen(o, kennung)
	os.app_fabriken["cmd"] = func(o): return FensterCmd.oeffnen(o)
	os.app_fabriken["sicherheit"] = func(o): return FensterSicherheit.oeffnen(o)
	os.app_fabriken["dsa"] = func(o): return FensterAD.oeffnen(o)
	os.app_fabriken["dnsmgmt"] = func(o): return FensterDNS.oeffnen(o)
	os.app_fabriken["gpmc"] = func(o): return FensterGPO.oeffnen(o)
	os.app_fabriken["wolke"] = func(o): return FensterWolke.oeffnen(o)
	os.app_fabriken["geraete"] = func(o): return FensterGeraete.oeffnen(o)
	os.app_fabriken["intranet"] = func(o): return FensterWeb.browser(o)
	os.app_fabriken["regedit"] = func(o): return FensterRegedit.oeffnen(o)
	os.app_fabriken["srvfsrm"] = func(o): return FensterKontingent.oeffnen(o)
	os.app_fabriken["registrar"] = func(o): return FensterMailDns.registrar(o)
	os.app_fabriken["inetmgr"] = func(o): return FensterWeb.manager(o)
	os.app_fabriken["srvfs"] = func(o): return FensterAD.freigaben(o)
	os.app_fabriken["explorer"] = func(o): return oeffnen(o, "explorer")
	os.app_fabriken["desk"] = func(o): return _anzeige(o)
	os.app_fabriken["intl"] = func(o): return _sprache(o)
	os.app_fabriken["projizieren"] = func(o): return _projizieren(o)
	FensterSpeicher.registrieren(os)
	FensterDateien.registrieren(os)
	FensterAudio.registrieren(os)
	FensterDrucker.registrieren(os)
	FensterProxy.registrieren(os)
	FensterLaufzeit.registrieren(os)
	FensterTastaturtest.registrieren(os)
	FensterZeit.registrieren(os)
	FensterServer.registrieren(os)


static func oeffnen(os, id: String) -> FensterOSFenster:
	var e: Array = _eintrag(id)
	var f := FensterOSFenster.new(e[1], e[2])
	f.custom_minimum_size = Vector2(820, 470)
	match id:
		"compmgmt":
			_computerverwaltung(os, f)
		"explorer":
			f.custom_minimum_size = Vector2(620, 0)
			_explorer(os, f)
		"control":
			_systemsteuerung(os, f)
		"sysdm":
			f.custom_minimum_size = Vector2(460, 0)
			_systemeigenschaften(os, f)
		"mstsc":
			f.custom_minimum_size = Vector2(460, 0)
			_remotedesktop(os, f)
		"ncpa":
			f.custom_minimum_size = Vector2(560, 0)
			_netzwerkverbindungen(os, f)
		_:
			f.inhalt.add_child(inhalt(os, id))
	return f


static func _eintrag(id: String) -> Array:
	for b in FensterBefehle.KATALOG:
		if FensterBefehle.KATALOG[b][0] == id:
			return FensterBefehle.KATALOG[b]
	return [id, id, "app", 0]


## Inhalt einer Konsole (auch für die rechte Seite der Computerverwaltung).
static func inhalt(os, id: String) -> Control:
	match id:
		"devmgmt":
			return _geraete_manager(os)
		"diskmgmt":
			return _datentraeger(os)
		"msinfo32":
			return _tabelle(["Element", "Wert"], _systeminfo(os.pc), [260, 460])
		"taskmgr":
			return _task_manager(os)
		"appwiz":
			return _programme(os)
		"eventvwr":
			return _ereignisse(os)
		"services":
			return _dienste(os)
		"powercfg":
			return _energie(os)
		"printmanagement":
			return _druckverwaltung(os)
		"fsmgmt":
			return _tabelle(["Freigabename", "Ordnerpfad", "Typ", "Beschreibung"],
				[["ADMIN$", "C:\\Fenster", "Fenster", "Remoteverwaltung"], ["C$", "C:\\", "Fenster", "Standardfreigabe"], ["IPC$", "", "Fenster", "Remote-IPC"]], [150, 170, 110, 300])
	return Label.new()


# ---------------------------------------------------------------- Bausteine

## Tabelle im Stil der Verwaltungskonsolen (helle Liste mit Spaltenköpfen).
## Platz für Tabellen in Pixeln; die Computerverwaltung setzt ihn für den rechten Bereich kleiner.
static var tabellen_breite: float = 770.0


static func _tabelle(spalten: Array, zeilen: Array, breiten: Array = []) -> Tree:
	var summe := 0.0
	for b in breiten:
		summe += float(b)
	var faktor := minf(1.0, tabellen_breite / summe) if summe > 0.0 else 1.0
	var t := Tree.new()
	t.columns = spalten.size()
	t.column_titles_visible = true
	t.hide_root = true
	t.select_mode = Tree.SELECT_ROW
	t.size_flags_vertical = Control.SIZE_EXPAND_FILL
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.custom_minimum_size = Vector2(0, 160)
	_hell(t)
	for i in spalten.size():
		t.set_column_title(i, spalten[i])
		t.set_column_title_alignment(i, HORIZONTAL_ALIGNMENT_LEFT)
		if i < breiten.size():
			# Mindestbreiten zählen zur Fenstergröße: auf den verfügbaren Platz herunterskalieren
			t.set_column_custom_minimum_width(i, int(breiten[i] * faktor))
			t.set_column_expand(i, i == spalten.size() - 1)
			t.set_column_clip_content(i, true)
	var wurzel := t.create_item()
	for z in zeilen:
		var it := t.create_item(wurzel)
		for i in mini(z.size(), spalten.size()):
			it.set_text(i, str(z[i]))
	return t


static func _hell(t: Tree) -> void:
	t.add_theme_stylebox_override("panel", FensterOSFenster.stil(Color.WHITE, 2, Color(0.85, 0.86, 0.88)))
	t.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	t.add_theme_stylebox_override("selected", FensterOSFenster.stil(Color(0.8, 0.88, 0.98), 2))
	t.add_theme_stylebox_override("selected_focus", FensterOSFenster.stil(Color(0.8, 0.88, 0.98), 2))
	t.add_theme_stylebox_override("title_button_normal", FensterOSFenster.stil(Color(0.96, 0.96, 0.97), 0, Color(0.88, 0.88, 0.9)))
	t.add_theme_stylebox_override("title_button_hover", FensterOSFenster.stil(Color(0.92, 0.93, 0.95), 0, Color(0.88, 0.88, 0.9)))
	t.add_theme_stylebox_override("title_button_pressed", FensterOSFenster.stil(Color(0.9, 0.91, 0.93), 0))
	for k in ["font_color", "title_button_color", "font_selected_color", "font_hovered_color"]:
		t.add_theme_color_override(k, TEXT)
	t.add_theme_color_override("guide_color", Color(0.9, 0.9, 0.92))
	t.add_theme_font_size_override("font_size", 13)
	t.add_theme_font_size_override("title_button_font_size", 13)


static func _knopfleiste(knoepfe: Array) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	for k in knoepfe:
		h.add_child(k)
	return h


## Beschriftung; mit breite > 0 bricht sie um (feste Breite, sonst rechnet der Container eine Riesenhöhe).
static func _label(t: String, groesse: int = 13, farbe: Color = TEXT, breite: float = 0.0) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	if breite > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = breite
	return l


static func _gaming(pc) -> bool:
	return pc != null and pc.has_method("belastung_umschalten")


# ---------------------------------------------------------------- Hardware

## Gerätedaten des PCs (fiktive Hersteller).
static func hardware(pc) -> Dictionary:
	if _gaming(pc):
		var hw := {"modell": "Aerion X5 (Eigenbau)", "hersteller": "Eigenbau", "board": "Valtor B650 Pro", "cpu": "Arkon X8 7800, 8 Kerne, 4,2 GHz",
			"gpu": "Nordlicht GX 7700", "ram": "32,0 GB", "ssd": "Kronwerk NVMe SSD 1 TB", "gb": 931.51, "bios": "Valtor UEFI 1.42, 12.03.2025"}
		if pc.get("gpu_slot_ok") == false:
			hw["gpu"] = "Arkon Grafik (integriert)"
		var sp = pc.get("speicher")
		if sp != null and sp.system_hdd:
			# Auftrag 2.1: System auf einer 500-GB-HDD (bzw. nach dem Klonen auf der SSD)
			hw["ssd"] = "Kronwerk SSD 500 GB SATA" if sp.boot_quelle() == "ssd" else "Kronwerk HDD 500 GB SATA"
			hw["gb"] = 465.76
		if pc.get("speicherplatz") != null:
			# Auftrag 3.9: kleinere SSD, fast voll
			hw["ssd"] = "Kronwerk NVMe SSD 500 GB"
			hw["gb"] = 465.76
		if pc.get("flashback") != null:
			hw["bios"] = "Valtor UEFI %s" % pc.flashback.version + (", 12.11.2026" if pc.flashback.version == "1.50" else ", 12.03.2025")
		if pc.get("cmos") != null:
			hw["ram"] = "32,0 GB (" + str(pc.cmos.ram_text()).trim_prefix("32 GB ") + ")"
		return hw
	if pc != null and pc.get("bauform") == "alt":
		return {"modell": "Kronwerk M1 (2014)", "hersteller": "Kronwerk", "board": "Kronwerk M1-Board", "cpu": "Arkon A4 3200, 2 Kerne, 3,2 GHz",
			"gpu": "Arkon Onboard-Grafik (VGA, DVI)", "ram": "8,0 GB", "ssd": "Kronwerk SSD 240 GB", "gb": 223.57, "bios": "Kronwerk UEFI 1.12, 14.05.2015"}
	if pc != null and pc.get("bauform") == "usbc":
		return {"modell": "Kronwerk M5 (2026)", "hersteller": "Kronwerk", "board": "Kronwerk M5-Board", "cpu": "Arkon X8 9600, 8 Kerne, 4,2 GHz",
			"gpu": "Arkon Onboard-Grafik (USB-C DP-Alt-Mode)", "ram": "32,0 GB", "ssd": "Kronwerk NVMe SSD 1 TB", "gb": 931.51, "bios": "Kronwerk UEFI 3.01, 02.09.2026"}
	return {"modell": "Kronwerk M3", "hersteller": "Kronwerk", "board": "Kronwerk M3-Board", "cpu": "Arkon X4 5400, 4 Kerne, 3,6 GHz",
		"gpu": "Arkon Onboard-Grafik", "ram": "16,0 GB", "ssd": "Kronwerk SSD 512 GB", "gb": 476.94, "bios": "Kronwerk UEFI 2.07, 05.11.2024"}


## Zweite Festplatte (Daten, D:) – nur sichtbar, wenn das Mainboard sie über SATA erkennt.
static func hdd(pc) -> bool:
	var sp = pc.get("speicher") if pc else null
	return sp != null and not sp.system_hdd and sp.hdd_erkannt()


static func _systeminfo(pc) -> Array:
	var hw := hardware(pc)
	return [["Betriebssystemname", "Fenster OS Pro"], ["Version", "11.4.2610"], ["Systemname", FensterCmd.hostname(pc)],
		["Systemhersteller", hw["hersteller"]], ["Systemmodell", hw["modell"]], ["Prozessor", hw["cpu"]],
		["BIOS-Version/-Datum", hw["bios"]], ["BIOS-Modus", "UEFI"], ["Hauptplatine", hw["board"]],
		["Sicherer Start", "Ein"], ["Installierter physischer Speicher (RAM)", hw["ram"]],
		["Grafik", hw["gpu"]], ["Datenträger", hw["ssd"]]]


static func _geraete_manager(os) -> Control:
	var v := VBoxContainer.new()
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var t := _geraete_baum(os)
	v.add_child(t)
	var eig := FensterOSFenster.knopf("Eigenschaften")
	var upd := FensterOSFenster.knopf("Treiber aktualisieren")
	eig.pressed.connect(func():
		var it: TreeItem = (v.get_child(0) as Tree).get_selected()
		if it == null:
			return
		var problem: String = str(it.get_metadata(0)[1]) if it.get_metadata(0) is Array else ""
		var titel := "Eigenschaften von %s" % it.get_text(0).trim_prefix("(!) ")
		if Game.fall and Game.fall.has_method("geraet_eigenschaften") and Game.fall.geraet_eigenschaften(os, it.get_text(0).trim_prefix("(!) ")):
			return
		if _ist_gpu(os, it):
			os.meldung(titel, os.pc.gpu_treiber.eigenschaften(), "info")
			return
		if _ist_netz(os, it):
			os.meldung(titel, os.pc.netz_treiber.eigenschaften(), "info")
			return
		if _ist_chip(os, it):
			os.meldung(titel, os.pc.chipsatz.eigenschaften(str(it.get_metadata(0)[0])), "fehler" if problem != "" else "info")
			return
		os.meldung(titel, "Gerätestatus\n\n" + (problem if problem != "" else "Das Gerät ist betriebsbereit."), "fehler" if problem != "" else "info"))
	upd.pressed.connect(func():
		var alt: Tree = v.get_child(0)
		var it: TreeItem = alt.get_selected()
		if _ist_gpu(os, it):
			os.meldung("Treiber aktualisieren", os.pc.gpu_treiber.treiber_aktualisieren(), "info")
			_baum_neu(os, v)
			return
		if _ist_chip(os, it):
			os.meldung("Treiber aktualisieren", os.pc.chipsatz.treiber_aktualisieren(), "info")
			_baum_neu(os, v)
			return
		if _ist_netz(os, it):
			Game.add_time(Peripherie.eingabe_zeit(20))
			os.meldung("Treiber aktualisieren", "Die besten Treiber für Ihr Gerät sind bereits installiert.", "info")
			return
		if it == null or not it.get_metadata(0) is Array or os.pc == null or not os.pc.get("nic"):
			os.meldung("Treiber aktualisieren", "Die besten Treiber für Ihr Gerät sind bereits installiert.", "info")
			return
		var text: String = os.pc.nic.treiber_aktualisieren(str(it.get_metadata(0)[0]))
		os.meldung("Treiber aktualisieren", text, "info")
		_baum_neu(os, v))
	var knoepfe := [eig, upd]
	if os.pc != null and os.pc.get("gpu_treiber") != null:
		var dein := FensterOSFenster.knopf("Gerät deinstallieren")
		dein.pressed.connect(func():
			var it: TreeItem = (v.get_child(0) as Tree).get_selected()
			if it == null:
				return
			if not _ist_gpu(os, it):
				os.meldung("Gerät deinstallieren", "„%s“ arbeitet einwandfrei. Ein funktionierendes Gerät zu deinstallieren bringt nichts." % it.get_text(0).trim_prefix("(!) "), "info")
				return
			_deinstallieren_dialog(os, v))
		knoepfe.append(dein)
	if os.pc != null and os.pc.get("netz_treiber") != null:
		var zur := FensterOSFenster.knopf("Vorheriger Treiber")
		zur.pressed.connect(func():
			var it: TreeItem = (v.get_child(0) as Tree).get_selected()
			if it == null:
				return
			if not _ist_netz(os, it) or os.pc.netz_treiber.vorher == "":
				os.meldung("Vorheriger Treiber", "Für dieses Gerät ist kein vorheriger Treiber vorhanden.", "info")
				return
			var f: FensterOSFenster = os.meldung("Treiberpaket zurücksetzen", "Warum setzen Sie den Treiber zurück?\n\n(x) Die vorherige Treiberversion hat besser funktioniert.\n\nVorherige Version: %s" % NetzTreiber.ALT, "warnung")
			var leiste: HBoxContainer = f.inhalt.get_child(f.inhalt.get_child_count() - 1)
			var ja: Button = leiste.get_child(0)
			ja.text = "Ja"
			ja.pressed.connect(func():
				os.meldung("Vorheriger Treiber", os.pc.netz_treiber.zuruecksetzen(), "info")
				_baum_neu(os, v))
			var nein := FensterOSFenster.knopf("Nein")
			nein.pressed.connect(f.schliessen)
			leiste.add_child(nein)
			f.id = "zuruecksetzen"
			f.reset_size())
		knoepfe.append(zur)
	v.add_child(_knopfleiste(knoepfe))
	return v


static func _ist_gpu(os, it: TreeItem) -> bool:
	return it != null and it.get_metadata(0) is Array and str(it.get_metadata(0)[0]) == "gpu" \
		and os.pc != null and os.pc.get("gpu_treiber") != null


static func _ist_chip(os, it: TreeItem) -> bool:
	return it != null and it.get_metadata(0) is Array and Chipsatz.ist_chip(str(it.get_metadata(0)[0])) \
		and os.pc != null and os.pc.get("chipsatz") != null


static func _ist_netz(os, it: TreeItem) -> bool:
	return it != null and it.get_metadata(0) is Array and str(it.get_metadata(0)[0]) == "onboard" \
		and os.pc != null and os.pc.get("netz_treiber") != null


static func _baum_neu(os, v: VBoxContainer) -> void:
	var alt: Tree = v.get_child(0)
	var neu := _geraete_baum(os)
	v.add_child(neu)
	v.move_child(neu, 0)
	alt.queue_free()


## Rückfrage wie unter Windows: „Gerät deinstallieren“ mit Kontrollkästchen zum Entfernen des Treiberpakets.
static func _deinstallieren_dialog(os, v: VBoxContainer) -> void:
	var f: FensterOSFenster = os.meldung("Gerät deinstallieren", "Warnung: Sie sind dabei, dieses Gerät vom System zu deinstallieren.\n\n%s" % Grafiktreiber.KARTE, "warnung")
	var cb := CheckBox.new()
	cb.text = "Versuchen, den Treiber für dieses Gerät zu entfernen"
	cb.add_theme_font_size_override("font_size", 13)
	for k in ["font_color", "font_pressed_color", "font_hover_color", "font_hover_pressed_color", "font_focus_color"]:
		cb.add_theme_color_override(k, TEXT)
	f.inhalt.add_child(cb)
	f.inhalt.move_child(cb, f.inhalt.get_child_count() - 2)
	var leiste: HBoxContainer = f.inhalt.get_child(f.inhalt.get_child_count() - 1)
	var ok: Button = leiste.get_child(0)
	ok.text = "Deinstallieren"
	ok.pressed.connect(func():
		var t: String = os.pc.gpu_treiber.deinstallieren(cb.button_pressed)
		os.meldung("Gerät deinstallieren", t, "info")
		_baum_neu(os, v))
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	leiste.add_child(ab)
	f.id = "deinstallieren"
	f.reset_size()


## Baumansicht des Geräte-Managers; Netzwerkgeräte kommen beim Gaming-PC aus der Simulation (Warnsymbol „(!)“).
static func _geraete_baum(os) -> Tree:
	var pc = os.pc
	var hw := hardware(pc)
	var t := Tree.new()
	t.size_flags_vertical = Control.SIZE_EXPAND_FILL
	t.custom_minimum_size = Vector2(0, 360)
	_hell(t)
	var wurzel := t.create_item()
	wurzel.set_text(0, FensterCmd.hostname(pc))
	var kats := [
		["Audio, Video und Gamecontroller", ["High Definition Audio-Gerät"]],
		["Bildschirmadapter", [hw["gpu"]]],
		["Computer", ["ACPI x64-basierter PC"]],
		["Laufwerke", [hw["ssd"]] + (["Kronwerk HDD 2 TB SATA"] if hdd(pc) else [])],
		["Monitore", ["Generischer PnP-Monitor"]],
		["Netzwerkadapter", ["Kronwerk Gigabit-Netzwerkadapter"]],
		["Prozessoren", [hw["cpu"]]],
		["Systemgeräte", ["PCI-Express-Stammkomplex", "Hochpräzisionsereigniszeitgeber"]],
		["USB-Controller", ["USB 3.20 eXtensible-Hostcontroller", "USB-Root-Hub (USB 3.0)"]],
	]
	if pc != null and pc.has_keyboard():
		kats.insert(4, ["Tastaturen", ["HID-Tastatur"]])
	if pc != null and pc.has_mouse():
		kats.insert(4, ["Mäuse und andere Zeigegeräte", ["HID-konforme Maus"]])
	# Netzwerkgeräte mit Status (Gaming-PC): [Kategorie, Name, Problem, Kennung]
	var netz: Array = pc.nic.geraete() if pc != null and pc.get("nic") != null else []
	if pc != null and pc.get("nic") != null:
		for k in kats:
			if k[0] == "Netzwerkadapter":
				k[1] = []
		pc.nic.geraete_angezeigt()
	if pc != null and pc.get("gpu_slot_ok") == false:
		for k in kats:
			if k[0] == "Bildschirmadapter":
				k[1] = ["Arkon Grafik (integriert)"]
	if Game.fall and Game.fall.has_method("geraete_manager_gelesen"):
		Game.fall.geraete_manager_gelesen()
	if pc != null and pc.get("gpu_treiber") != null:
		for k in kats:
			if k[0] == "Bildschirmadapter":
				k[1] = []
		netz.append(pc.gpu_treiber.geraet())
	if pc != null and pc.get("chipsatz") != null:
		netz.append_array(pc.chipsatz.geraete())
	if netz.any(func(g): return g[0] == "Andere Geräte"):
		kats.insert(0, ["Andere Geräte", []])
	for k in kats:
		var it := t.create_item(wurzel)
		it.set_text(0, k[0])
		var eintraege: Array = k[1].duplicate()
		for g in netz:
			if g[0] == k[0]:
				eintraege.append(g)
		# aufgeklappt: wichtige Kategorien und alles mit simulierten Geräten (Status, Kennung)
		it.collapsed = k[0] not in ["Bildschirmadapter", "Netzwerkadapter", "Andere Geräte"] and not eintraege.any(func(g): return g is Array)
		for g in eintraege:
			var e := t.create_item(it)
			if g is Array:
				e.set_text(0, ("(!) " if g[2] != "" else "") + str(g[1]))
				e.set_metadata(0, [g[3], g[2]])
				if g[2] != "":
					e.set_custom_color(0, Color(0.7, 0.45, 0.0))
			else:
				e.set_text(0, g)
	return t


static func _datentraeger(os) -> Control:
	var hw := hardware(os.pc)
	var gb: float = hw["gb"]
	var c := gb - 0.1 - 0.75
	var v := VBoxContainer.new()
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var zeilen := [
		["(C:) System", "Einfach", "Basis", "NTFS", "Fehlerfrei (Startpartition, Auslagerungsdatei, Absturzabbild)", _gb(c), _gb(_c_frei(os.pc, c))],
		["(Datenträger 0 Partition 1)", "Einfach", "Basis", "", "Fehlerfrei (EFI-Systempartition)", "100 MB", "100 MB"],
		["(Datenträger 0 Partition 4)", "Einfach", "Basis", "", "Fehlerfrei (Wiederherstellungspartition)", "750 MB", "750 MB"]]
	if hdd(os.pc):
		zeilen.insert(1, ["(D:) Daten", "Einfach", "Basis", "NTFS", "Fehlerfrei (Primäre Partition)", _gb(1863.01), _gb(712.4)])
	# Zusätzliche Datenträger eines Falls (z. B. externe USB-Festplatte): [Tabellenzeile, Kopf, Felder]
	var extra: Array = Game.fall.datentraeger_extra() if Game.fall and Game.fall.has_method("datentraeger_extra") else []
	for x in extra:
		zeilen.append(x[0])
	var tab := _tabelle(["Volume", "Layout", "Typ", "Dateisystem", "Status", "Kapazität", "Freier Speicher"], zeilen,
		[160, 70, 60, 90, 330, 90, 110])
	v.add_child(tab)
	v.set_meta("tabelle", tab)
	if Game.fall and Game.fall.has_method("datentraeger_knoepfe"):
		var k: Array = Game.fall.datentraeger_knoepfe(os, tab)
		if not k.is_empty():
			v.add_child(_knopfleiste(k))
	# Grafische Ansicht: je Datenträger eine Zeile
	v.add_child(_datentraeger_zeile("Datenträger 0\nBasis\n%s\nOnline" % _gb(gb), [["100 MB\nFehlerfrei (EFI)", 60],
		["(C:) System\n%s NTFS\nFehlerfrei (Startpartition)" % _gb(c), 470], ["750 MB\nFehlerfrei (Wiederherst.)", 110]]))
	if hdd(os.pc):
		v.add_child(_datentraeger_zeile("Datenträger 1\nBasis\n%s\nOnline" % _gb(1863.01), [["(D:) Daten\n%s NTFS\nFehlerfrei (Primäre Partition)" % _gb(1863.01), 640]]))
	for x in extra:
		v.add_child(_datentraeger_zeile(x[1], x[2]))
	return v


static func _datentraeger_zeile(kopf: String, felder: Array) -> HBoxContainer:
	var zeile := HBoxContainer.new()
	zeile.custom_minimum_size.y = 64
	zeile.add_theme_constant_override("separation", 2)
	var info := PanelContainer.new()
	info.add_theme_stylebox_override("panel", FensterOSFenster.stil(Color(0.93, 0.94, 0.96), 2))
	info.custom_minimum_size.x = 120
	info.add_child(_label(kopf, 11))
	zeile.add_child(info)
	for p in felder:
		var feld := PanelContainer.new()
		var s := FensterOSFenster.stil(Color.WHITE, 0, Color(0.7, 0.72, 0.75))
		s.border_width_top = 6
		s.border_color = Color(0.1, 0.25, 0.65)
		feld.add_theme_stylebox_override("panel", s)
		feld.custom_minimum_size.x = 40
		feld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		feld.size_flags_stretch_ratio = p[1]
		var l := _label(p[0], 11)
		l.clip_text = true
		feld.add_child(l)
		zeile.add_child(feld)
	return zeile


## Explorer, „Dieser PC“: Laufwerke mit Belegung, wie man sie dem Kunden zeigt.
static func _explorer(os, f: FensterOSFenster) -> void:
	var hw := hardware(os.pc)
	var c: float = hw["gb"] - 0.85
	f.inhalt.add_child(_label("Dieser PC", 15, AKZENT))
	var anzahl: int = (2 if hdd(os.pc) else 1) + (Game.fall.explorer_extra().size() if Game.fall and Game.fall.has_method("explorer_extra") else 0)
	f.inhalt.add_child(_label("Geräte und Laufwerke (%d)" % anzahl, 12, Color(0.42, 0.44, 0.48)))
	var raster := GridContainer.new()
	raster.columns = 2
	raster.add_theme_constant_override("h_separation", 24)
	raster.add_theme_constant_override("v_separation", 12)
	f.inhalt.add_child(raster)
	var laufwerke := [["System (C:)", c, _c_frei(os.pc, c)]]
	if hdd(os.pc):
		laufwerke.append(["Daten (D:)", 1863.01, 712.4])
	if Game.fall and Game.fall.has_method("explorer_extra"):
		laufwerke.append_array(Game.fall.explorer_extra())
	for lw in laufwerke:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		h.add_child(FensterSymbol.neu("festplatte", 36, Color(0.35, 0.38, 0.42)))
		var v := VBoxContainer.new()
		v.add_child(_label(lw[0], 13))
		var balken := ProgressBar.new()
		balken.show_percentage = false
		balken.custom_minimum_size = Vector2(220, 12)
		balken.value = 100.0 * (1.0 - lw[2] / lw[1])
		balken.add_theme_stylebox_override("background", FensterOSFenster.stil(Color(0.88, 0.89, 0.91), 1, Color(0.75, 0.76, 0.78)))
		# wie im Explorer von Windows: unter 10 % frei wird der Balken rot
		var knapp: bool = lw[2] / lw[1] < 0.1
		balken.add_theme_stylebox_override("fill", FensterOSFenster.stil(Color(0.82, 0.18, 0.15) if knapp else Color(0.15, 0.55, 0.9), 1))
		v.add_child(balken)
		v.add_child(_label("%s frei von %s" % [_gb(lw[2]), _gb(lw[1])], 11, Color(0.42, 0.44, 0.48)))
		h.add_child(v)
		h.set_meta("laufwerk", lw[0])
		raster.add_child(h)
	f.set_meta("laufwerke", laufwerke.map(func(x): return x[0]))


## Freier Platz auf C: – aus der Simulation (Auftrag 3.9), sonst ein aufgeräumtes System.
static func _c_frei(pc, c: float) -> float:
	var sp = pc.get("speicherplatz") if pc != null else null
	return sp.frei() if sp != null else c * 0.74


static func _gb(gb: float) -> String:
	return ("%.2f GB" % gb).replace(".", ",")


# ---------------------------------------------------------------- Software und Dienste

const PROJEKTION := {"pc": "Nur PC-Bildschirm", "duplizieren": "Duplizieren", "erweitern": "Erweitern", "zweiter": "Nur zweiter Bildschirm"}
const PROJEKTION_ANZEIGE := {"pc": "Nur auf 1 anzeigen", "duplizieren": "Diese Anzeigen duplizieren", "erweitern": "Diese Anzeigen erweitern", "zweiter": "Nur auf 2 anzeigen"}


static func _projektion_setzen(os, modus: String) -> void:
	if os.pc == null or not "projektion" in os.pc:
		return
	os.pc.projektion = modus
	Game.add_time(5)
	if Game.fall:
		Game.fall.log_event("Projizieren: " + PROJEKTION[modus])
		if Game.fall.has_method("projektion_gesetzt"):
			Game.fall.projektion_gesetzt(modus)


## Win+P „Projizieren“: vier Modi für mehrere Bildschirme.
static func _projizieren(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Projizieren", "monitor")
	f.custom_minimum_size = Vector2(360, 0)
	var aktuell: String = os.pc.projektion if os.pc and "projektion" in os.pc else "pc"
	for m in PROJEKTION:
		var modus: String = m
		var b := FensterOSFenster.knopf(PROJEKTION[modus] + ("   (aktiv)" if modus == aktuell else ""), modus == aktuell)
		b.custom_minimum_size.x = 320
		b.pressed.connect(func():
			_projektion_setzen(os, modus)
			f.schliessen())
		f.inhalt.add_child(b)
	return f


## Anzeigeeinstellungen (desk.cpl): erkannte Bildschirme und „Mehrere Bildschirme“.
static func _anzeige(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Anzeigeeinstellungen", "monitor")
	f.custom_minimum_size = Vector2(560, 0)
	var liste: Array = os.pc.erkannte_bildschirme() if os.pc and os.pc.has_method("erkannte_bildschirme") else []
	var modus: String = os.pc.projektion if os.pc and "projektion" in os.pc else "pc"
	f.text("System > Anzeige", 15, AKZENT)
	f.text("Erkannte Bildschirme: %d" % maxi(liste.size(), 1))
	for i in liste.size():
		f.text("   %d  %s" % [i + 1, liste[i].model_name])
	f.text("Mehrere Bildschirme: %s" % (PROJEKTION_ANZEIGE[modus] if liste.size() > 1 else "–"))
	if Game.fall and Game.fall.has_method("anzeige_gelesen"):
		Game.fall.anzeige_gelesen(liste.size(), modus)
	if os.pc and os.pc.has_method("aufloesung_fuer") and not liste.is_empty():
		_aufloesung_zeile(os, f, liste[0])
	var knoepfe: Array = []
	for m in PROJEKTION_ANZEIGE:
		var mo: String = m
		var b := FensterOSFenster.knopf(PROJEKTION_ANZEIGE[mo])
		b.pressed.connect(func():
			_projektion_setzen(os, mo)
			f.schliessen())
		knoepfe.append(b)
	f.inhalt.add_child(_knopfleiste(knoepfe.slice(0, 2)))
	f.inhalt.add_child(_knopfleiste(knoepfe.slice(2, 4)))
	return f


const AUFLOESUNGEN := ["2560 × 1440", "1920 × 1080", "1280 × 1024", "1280 × 720", "1024 × 768"]


## Bildschirmauflösung des ersten Bildschirms mit Empfehlung (native Auflösung) und Auswahl (6.9).
static func _aufloesung_zeile(os, f: FensterOSFenster, mon) -> void:
	var a: String = os.pc.aufloesung_fuer(mon)
	f.text("Bildschirmauflösung: %s%s" % [a, "  (empfohlen)" if a == mon.nativ() else "   – empfohlen: %s" % mon.nativ()])
	if Game.fall and Game.fall.has_method("aufloesung_gelesen"):
		Game.fall.aufloesung_gelesen(a, mon.nativ())
	var knoepfe: Array = []
	for w in AUFLOESUNGEN:
		var wert: String = w
		if wert == "2560 × 1440" and mon.nativ() != wert:
			continue   # höher als das Panel kann, bietet Fenster OS nicht an
		var b := FensterOSFenster.knopf(wert + (" (empfohlen)" if wert == mon.nativ() else ""))
		b.pressed.connect(func():
			os.pc.aufloesung = "" if wert == mon.nativ() else wert
			Game.add_time(15)
			if Game.fall:
				Game.fall.log_event("Bildschirmauflösung auf %s gestellt" % wert)
				if Game.fall.has_method("aufloesung_gesetzt"):
					Game.fall.aufloesung_gesetzt(wert, mon.nativ())
			mon.refresh(os.pc)
			f.schliessen())
		knoepfe.append(b)
	f.inhalt.add_child(_knopfleiste(knoepfe.slice(0, 2)))
	if knoepfe.size() > 2:
		f.inhalt.add_child(_knopfleiste(knoepfe.slice(2, 4)))


const LAYOUT_NAMEN := {"DEU": "Deutsch (Deutschland) – Tastatur Deutsch", "ENG": "Englisch (USA) – Tastatur US"}


## Sprache und Region (intl.cpl): installierte Tastaturlayouts, Entfernen.
static func _sprache(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Sprache und Region", "zahnrad")
	f.custom_minimum_size = Vector2(560, 0)
	f.text("Zeit und Sprache > Sprache und Region", 15, AKZENT)
	f.text("Bevorzugte Sprachen und Tastaturen (Reihenfolge = Standard):")
	if Game.fall and Game.fall.has_method("layouts_gelesen"):
		Game.fall.layouts_gelesen(os.layouts.duplicate())
	for l in os.layouts:
		var kennung: String = l
		var zeile := HBoxContainer.new()
		zeile.add_theme_constant_override("separation", 10)
		zeile.add_child(_label("   %s%s" % [LAYOUT_NAMEN.get(kennung, kennung), "   (aktiv)" if kennung == os.layout else ""], 13, TEXT, 380))
		if os.layouts.size() > 1:
			var weg := FensterOSFenster.knopf("Entfernen")
			weg.pressed.connect(func():
				os.layouts.erase(kennung)
				if os.layout == kennung:
					os.layout = os.layouts[0]
				Game.add_time(10)
				if Game.fall:
					Game.fall.log_event("Tastaturlayout entfernt: " + LAYOUT_NAMEN.get(kennung, kennung))
					if Game.fall.has_method("layout_entfernt"):
						Game.fall.layout_entfernt(kennung)
				os._aktualisieren()
				f.schliessen())
			zeile.add_child(weg)
		f.inhalt.add_child(zeile)
	f.text("Wechseln: Win+Leertaste oder Alt+Umschalt. Ist nur ein Layout installiert, wechselt nichts versehentlich.", 12, Color(0.4, 0.4, 0.45))
	return f


## Druckverwaltung: Warteschlangen mit Status und Anschluss (Standard-TCP/IP-Port), Testseite, Anschluss ändern (6.1).
static func _druckverwaltung(os) -> Control:
	var dr: Drucker = Game.net.drucker if Game.net else null
	var v := VBoxContainer.new()
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_label("Drucker", 15, AKZENT))
	var zeilen := func() -> Array:
		return [["Werkstatt-Laser", dr.status_am_pc() if dr else "Bereit", str(dr.auftraege_anzahl()) if dr else "0", "IP_" + (dr.anschluss if dr else Drucker.FEST), dr.treiber if dr else Drucker.TREIBER[0]],
			["Fenster Druck als PDF", "Bereit", "0", "PORTPROMPT:", "Fenster Druck als PDF"]]
	var t := _tabelle(["Druckername", "Warteschlangenstatus", "Aufträge", "Anschluss", "Treibername"], zeilen.call(), [140, 220, 70, 130, 200])
	var hinweis := _label("", 12, Color(0.6, 0.35, 0.0), 700)
	var neu_fuellen := func():
		var it := t.get_root().get_first_child()
		var z: Array = zeilen.call()[0]
		for i in z.size():
			it.set_text(i, str(z[i]))
	var test := FensterOSFenster.knopf("Testseite drucken")
	test.pressed.connect(func():
		if dr == null:
			return
		if dr.testseite():
			os.meldung("Werkstatt-Laser", "Die Testseite wurde an den Drucker gesendet.", "info")
		else:
			os.meldung("Werkstatt-Laser", dr.fehler_text(), "fehler")
		neu_fuellen.call())
	var schlange := FensterOSFenster.knopf("Warteschlange öffnen")
	schlange.pressed.connect(func():
		if dr != null:
			FensterDruckauftraege.oeffnen(os, dr, neu_fuellen))
	var feld := LineEdit.new()
	feld.placeholder_text = "Anschluss-IP"
	feld.custom_minimum_size.x = 200
	feld.add_theme_stylebox_override("normal", FensterOSFenster.stil(Color.WHITE, 4, Color(0.7, 0.72, 0.75)))
	feld.add_theme_stylebox_override("focus", FensterOSFenster.stil(Color.WHITE, 4, AKZENT))
	feld.add_theme_color_override("font_color", TEXT)
	var port := FensterOSFenster.knopf("Anschluss ändern")
	port.pressed.connect(func():
		var a := feld.text.strip_edges()
		if not a.is_valid_ip_address():
			hinweis.text = "Bitte eine gültige IPv4-Adresse eingeben."
			return
		if dr:
			dr.anschluss_aendern(a)
			hinweis.text = "Anschluss IP_%s eingerichtet." % a
			neu_fuellen.call())
	feld.text_submitted.connect(func(_x): port.pressed.emit())
	var treiber := FensterOSFenster.knopf("Treiber ändern")
	treiber.pressed.connect(func():
		if dr != null:
			_treiber_dialog(os, dr, neu_fuellen))
	v.add_child(_knopfleiste([test, schlange, treiber, feld, port]))
	v.add_child(hinweis)
	v.add_child(t)
	return v


## Treiber der Druckwarteschlange wählen (6.7): installierte Treiber im Treiberspeicher.
static func _treiber_dialog(os, dr: Drucker, fertig: Callable) -> FensterOSFenster:
	var f := FensterOSFenster.new("Treiber ändern – Werkstatt-Laser", "verwaltung")
	f.id = "druckertreiber"
	f.custom_minimum_size = Vector2(480, 0)
	f.text("Installierte Treiber (Treiberspeicher):", 13, AKZENT)
	f.text("Aktuell: %s" % dr.treiber, 12)
	for t in Drucker.TREIBER:
		var tn: String = t
		var b := FensterOSFenster.knopf(tn, tn == dr.treiber)
		b.pressed.connect(func():
			dr.treiber_setzen(tn)
			f.schliessen()
			fertig.call())
		f.inhalt.add_child(b)
	f.text("Den Treiber wählen, der zu Modell und Druckersprache passt (siehe Konfigurationsseite).", 11, Color(0.4, 0.4, 0.45))
	os._fenster_ebene.add_child(f)
	f.reset_size()
	f.position = ((Vector2(FensterOS.BREITE, FensterOS.HOEHE - FensterOS.LEISTE) - f.size) / 2).round()
	return f


static func _programme(os) -> Control:
	var v := VBoxContainer.new()
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_label("Programm deinstallieren oder ändern", 15, AKZENT))
	v.add_child(_label("Wählen Sie ein Programm aus der Liste aus, und klicken Sie auf „Deinstallieren“."))
	var liste: Array = os.programme
	if Game.fall and Game.fall.has_method("programme_extra"):
		liste = liste + Game.fall.programme_extra()
	var t := _tabelle(["Name", "Herausgeber", "Installiert am", "Größe"], liste, [300, 200, 110, 90])
	var ab := FensterOSFenster.knopf("Deinstallieren")
	ab.pressed.connect(func():
		var it := t.get_selected()
		if it == null:
			return
		var name_ := it.get_text(0)
		os.programme = os.programme.filter(func(p): return p[0] != name_)
		it.free()
		Game.add_time(30)
		if Game.fall:
			Game.fall.log_event("Programm deinstalliert: " + name_)
			if Game.fall.has_method("programm_deinstalliert"):
				Game.fall.programm_deinstalliert(name_))
	v.add_child(_knopfleiste([ab]))
	v.add_child(t)
	return v


static func _dienste(os) -> Control:
	var v := VBoxContainer.new()
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var dr: Drucker = Game.net.drucker if Game.net else null
	var sp: Druckspooler = dr.spooler if dr else null
	if sp:
		for d in os.dienste:
			if d[0] == "Druckwarteschlange":
				d[2] = "Wird ausgeführt" if sp.dienst_an else ""
	var t := _tabelle(["Name", "Beschreibung", "Status", "Starttyp"], os.dienste, [230, 300, 90, 110])
	if Game.fall and Game.fall.has_method("dienste_gelesen"):
		Game.fall.dienste_gelesen()
	var setzen := func(status: String):
		var it := t.get_selected()
		if it == null:
			return
		it.set_text(2, status)
		for d in os.dienste:
			if d[0] == it.get_text(0):
				d[2] = status
		if sp and it.get_text(0) == "Druckwarteschlange":
			sp.dienst_setzen(status != "")
		Game.add_time(5)
	var an := FensterOSFenster.knopf("Starten")
	an.pressed.connect(func():
		var it := t.get_selected()
		if it != null and it.get_text(3) == "Deaktiviert":
			Game.add_time(5)
			os.meldung("Dienste", "Der Dienst „%s“ auf Lokaler Computer konnte nicht gestartet werden.\n\nFehler 1058: Der angegebene Dienst kann nicht gestartet werden. Er ist deaktiviert oder nicht mit aktivierten Geräten verbunden." % it.get_text(0), "fehler")
			return
		setzen.call("Wird ausgeführt")
		if it != null:
			_dienst_hook(it.get_text(0)))
	var aus := FensterOSFenster.knopf("Beenden")
	aus.pressed.connect(func():
		setzen.call("")
		var it := t.get_selected()
		if it != null:
			_dienst_hook(it.get_text(0)))
	var typ := FensterOSFenster.knopf("Starttyp …")
	typ.pressed.connect(func():
		var it := t.get_selected()
		if it != null:
			_starttyp_dialog(os, it.get_text(0), func():
				for d in os.dienste:
					if d[0] == it.get_text(0):
						it.set_text(2, d[2])
						it.set_text(3, d[3])))
	v.add_child(_knopfleiste([an, aus, typ]))
	v.add_child(t)
	v.set_meta("liste", t)
	return v


static func _dienst_hook(name_: String) -> void:
	var os = Game.hud.bildschirm.os if Game.hud and Game.hud.bildschirm else null
	if os == null or Game.fall == null or not Game.fall.has_method("dienst_geaendert"):
		return
	for d in os.dienste:
		if d[0] == name_:
			Game.fall.dienst_geaendert(d[0], d[2], d[3])


## Eigenschaften eines Dienstes, Registerkarte „Allgemein“: Starttyp Automatisch, Manuell oder Deaktiviert.
static func _starttyp_dialog(os, name_: String, fertig: Callable) -> FensterOSFenster:
	var f := FensterAD._dialog(os, "Eigenschaften von %s (Lokaler Computer)" % name_, 440.0)
	f.id = "dienst_starttyp"
	var v := f.inhalt
	var dienst: Array = []
	for d in os.dienste:
		if d[0] == name_:
			dienst = d
	v.add_child(_label("Starttyp:", 12, AKZENT))
	var wahl := OptionButton.new()
	for x in ["Automatisch", "Manuell", "Deaktiviert"]:
		wahl.add_item(x)
		if x == dienst[3]:
			wahl.select(wahl.item_count - 1)
	v.add_child(wahl)
	v.add_child(_label("Dienststatus: %s" % ("Wird ausgeführt" if dienst[2] != "" else "Beendet"), 12))
	var ok := FensterOSFenster.knopf("OK")
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	ok.pressed.connect(func():
		dienst[3] = wahl.get_item_text(wahl.selected)
		if dienst[3] == "Deaktiviert":
			dienst[2] = ""
		Game.add_time(10)
		if Game.fall:
			Game.fall.log_event("Dienst %s: Starttyp %s" % [name_, dienst[3]])
		_dienst_hook(name_)
		f.schliessen()
		fertig.call())
	v.add_child(_knopfleiste([ok, ab]))
	f.set_meta("felder", {"wahl": wahl, "ok": ok})
	FensterAD._zeigen(os, f)
	return f


static func _energie(os) -> Control:
	var v := VBoxContainer.new()
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_label("Energiesparplan auswählen oder anpassen", 15, AKZENT))
	var t := _tabelle(["Energiesparplan", "Status"], [], [300, 200])
	var wurzel := t.get_root()
	for plan in ["Ausbalanciert (empfohlen)", "Höchstleistung", "Energiesparmodus"]:
		var it := t.create_item(wurzel)
		it.set_text(0, plan)
		it.set_text(1, "Aktiv" if plan == os.energieplan else "")
	var aktiv := FensterOSFenster.knopf("Aktivieren")
	aktiv.pressed.connect(func():
		var sel := t.get_selected()
		if sel == null:
			return
		os.energieplan = sel.get_text(0)
		for it in wurzel.get_children():
			it.set_text(1, "Aktiv" if it.get_text(0) == os.energieplan else ""))
	v.add_child(t)
	v.add_child(_knopfleiste([aktiv]))
	var schnell := CheckBox.new()
	schnell.text = "Schnellstart aktivieren (empfohlen)"
	schnell.button_pressed = os.schnellstart
	schnell.add_theme_color_override("font_color", TEXT)
	schnell.add_theme_color_override("font_hover_color", TEXT)
	schnell.add_theme_color_override("font_pressed_color", TEXT)
	schnell.toggled.connect(func(an: bool): os.schnellstart = an)
	v.add_child(schnell)
	v.add_child(_label("Mit Schnellstart fährt der PC nicht ganz herunter (Ruhezustand des Systemkerns).\nBei Hardware- und Treiberproblemen deshalb einen Neustart wählen.", 12, Color(0.42, 0.44, 0.48)))
	return v


static func _task_manager(os) -> Control:
	var pc = os.pc
	var last: bool = pc != null and pc.get("last") == true
	var zeilen := [["Desktopfenster-Manager", "Wird ausgeführt", "1 %", "68,4 MB"], ["Explorer", "Wird ausgeführt", "0 %", "92,1 MB"],
		["Fenster-Sicherheit", "Wird ausgeführt", "0 %", "41,7 MB"], ["Druckwarteschlange", "Wird ausgeführt", "0 %", "6,2 MB"]]
	if last:
		zeilen.insert(0, ["Kronwerk Belastungstest", "Wird ausgeführt", "98 %", "512,0 MB"])
	var v := VBoxContainer.new()
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var t := _tabelle(["Name", "Status", "CPU", "Arbeitsspeicher"], zeilen, [300, 160, 80, 130])
	var ende := FensterOSFenster.knopf("Task beenden")
	ende.pressed.connect(func():
		var it := t.get_selected()
		if it == null:
			return
		if it.get_text(0) == "Kronwerk Belastungstest" and pc and pc.get("last"):
			pc.belastung_umschalten()
		it.free())
	v.add_child(t)
	v.add_child(_knopfleiste([ende]))
	FensterSicherheit.autostart_bereich(os, v)
	return v


static func _ereignisse(os) -> Control:
	var v := VBoxContainer.new()
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_label("Fenster-Protokolle › System – %d Ereignisse" % os.ereignisse.size(), 13, AKZENT))
	var zeilen: Array = []
	for i in range(os.ereignisse.size() - 1, -1, -1):
		zeilen.append(os.ereignisse[i])
	var t := _tabelle(["Ebene", "Datum und Uhrzeit", "Quelle", "Ereignis-ID", "Beschreibung"], zeilen, [100, 140, 120, 80, 300])
	if Game.fall and Game.fall.has_method("ereignisse_angezeigt"):
		Game.fall.ereignisse_angezeigt(os.ereignisse)
	v.add_child(t)
	return v


# ---------------------------------------------------------------- Zusammengesetzte Konsolen

static func _computerverwaltung(os, f: FensterOSFenster) -> void:
	var h := HSplitContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	f.inhalt.add_child(h)
	var baum := Tree.new()
	baum.custom_minimum_size = Vector2(220, 380)
	_hell(baum)
	h.add_child(baum)
	var rechts := VBoxContainer.new()
	rechts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rechts.custom_minimum_size.x = 560
	h.add_child(rechts)
	var wurzel := baum.create_item()
	wurzel.set_text(0, "Computerverwaltung (Lokal)")
	var gruppen := [["System", [["Ereignisanzeige", "eventvwr"], ["Freigegebene Ordner", "fsmgmt"], ["Geräte-Manager", "devmgmt"]]],
		["Datenspeicher", [["Datenträgerverwaltung", "diskmgmt"]]], ["Dienste und Anwendungen", [["Dienste", "services"]]]]
	for g in gruppen:
		var gi := baum.create_item(wurzel)
		gi.set_text(0, g[0])
		for e in g[1]:
			var ei := baum.create_item(gi)
			ei.set_text(0, e[0])
			ei.set_metadata(0, e[1])
	baum.item_selected.connect(func():
		var id = baum.get_selected().get_metadata(0)
		if id == null:
			return
		for c in rechts.get_children():
			c.queue_free()
		tabellen_breite = 540.0
		rechts.add_child(inhalt(os, str(id)))
		tabellen_breite = 770.0)
	rechts.add_child(_label("Wählen Sie links ein Element aus, z. B. „Datenträgerverwaltung“ oder „Geräte-Manager“.", 13, TEXT, 540))
	f.set_meta("baum", baum)


static func _systemsteuerung(os, f: FensterOSFenster) -> void:
	f.custom_minimum_size = Vector2(620, 0)
	f.text("Einstellungen des Computers anpassen", 16, AKZENT)
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 30)
	f.inhalt.add_child(g)
	for e in [["Programme und Features", "appwiz.cpl"], ["Geräte-Manager", "devmgmt.msc"], ["Netzwerkverbindungen", "ncpa.cpl"],
			["System", "sysdm.cpl"], ["Computerverwaltung", "compmgmt.msc"], ["Dienste", "services.msc"],
			["Ereignisanzeige", "eventvwr.msc"], ["Druckverwaltung", "printmanagement.msc"]]:
		var b := LinkButton.new()
		b.text = e[0]
		b.add_theme_color_override("font_color", AKZENT)
		b.add_theme_font_size_override("font_size", 14)
		var befehl: String = e[1]
		b.pressed.connect(func(): os.ausfuehren(befehl))
		g.add_child(b)


static func _netzwerkverbindungen(os, f: FensterOSFenster) -> void:
	var d := FensterCmd.ip_daten(os.pc)
	if d["art"] == "kein_adapter":
		f.inhalt.add_child(_label("Keine Netzwerkverbindungen vorhanden.\nEin Adapter, der nicht startet oder keinen Treiber hat, erscheint hier nicht – Geräte-Manager prüfen (devmgmt.msc)."))
		f.set_meta("status", "kein Adapter")
		return
	var status := "Netzwerkkabel wurde entfernt"
	match d["art"]:
		"dhcp":
			status = str(d["suffix"]) if str(d["suffix"]) != "" else "Netzwerk"
		"apipa":
			status = "Nicht identifiziertes Netzwerk"
	if d.has("duplikat"):
		status += " · IP-Adresskonflikt erkannt"
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	f.inhalt.add_child(h)
	h.add_child(FensterSymbol.neu("netz" if d["art"] != "getrennt" else "netz_aus", 40, AKZENT))
	var rate := ""
	if d["art"] == "dhcp" and Game.net:
		var m := int(Game.net.pc_status(os.pc).get("mbit", 1000))
		rate = "\nÜbertragungsrate: %s" % ("1,0 GBit/s" if m >= 1000 else "%d MBit/s" % m)
		if Game.fall and Game.fall.has_method("rate_angezeigt"):
			Game.fall.rate_angezeigt(m)
	var l := _label("Ethernet\n%s\n%s%s" % [status, FensterCmd.adapter_name(os.pc), rate])
	h.add_child(l)
	var det := FensterOSFenster.knopf("Details …")
	det.pressed.connect(func(): os.meldung("Netzwerkverbindungsdetails", FensterCmd.ipconfig(os.pc, true).strip_edges(), "info"))
	var eig := FensterOSFenster.knopf("Eigenschaften (IPv4) …")
	eig.pressed.connect(func(): ipv4_dialog(os, func():
		f.schliessen()
		os.starten("ncpa")))
	f.inhalt.add_child(_knopfleiste([det, eig]))
	f.set_meta("status", status)


## Eigenschaften von Internetprotokoll, Version 4 (TCP/IPv4): automatisch (DHCP) oder feste Adresse (5.5).
static func ipv4_dialog(os, fertig: Callable) -> FensterOSFenster:
	var pc = os.pc
	var f := FensterAD._dialog(os, "Eigenschaften von Internetprotokoll, Version 4 (TCP/IPv4)", 460.0)
	f.id = "ipv4"
	var v := f.inhalt
	var fest: String = str(pc.get("ip_fest")) if pc != null and pc.get("ip_fest") != null else ""
	var gruppe := ButtonGroup.new()
	var auto := FensterAD._haken(v, "IP-Adresse automatisch beziehen", fest == "")
	auto.button_group = gruppe
	var manuell := FensterAD._haken(v, "Folgende IP-Adresse verwenden:", fest != "")
	manuell.button_group = gruppe
	var feld := LineEdit.new()
	feld.text = fest
	feld.placeholder_text = "IP-Adresse, z. B. 10.20.0.30"
	feld.add_theme_stylebox_override("normal", FensterOSFenster.stil(Color.WHITE, 4, Color(0.7, 0.72, 0.75)))
	feld.add_theme_color_override("font_color", TEXT)
	v.add_child(feld)
	v.add_child(_label("Subnetzmaske: 255.255.255.0", 12))
	v.add_child(_label("Standardgateway:", 12))
	var gw_feld := LineEdit.new()
	gw_feld.text = str(pc.get("gw_fest")) if pc != null and pc.get("gw_fest") != null else "10.20.0.1"
	gw_feld.placeholder_text = "Standardgateway"
	gw_feld.add_theme_stylebox_override("normal", FensterOSFenster.stil(Color.WHITE, 4, Color(0.7, 0.72, 0.75)))
	gw_feld.add_theme_color_override("font_color", TEXT)
	v.add_child(gw_feld)
	var dns_f: String = str(pc.get("dns_fest")) if pc != null and pc.get("dns_fest") != null else ""
	var gruppe_dns := ButtonGroup.new()
	var dns_auto := FensterAD._haken(v, "DNS-Serveradresse automatisch beziehen", dns_f == "")
	dns_auto.button_group = gruppe_dns
	var dns_manuell := FensterAD._haken(v, "Folgende DNS-Serveradressen verwenden:", dns_f != "")
	dns_manuell.button_group = gruppe_dns
	var dns_feld := LineEdit.new()
	dns_feld.text = dns_f
	dns_feld.placeholder_text = "Bevorzugter DNS-Server"
	dns_feld.add_theme_stylebox_override("normal", FensterOSFenster.stil(Color.WHITE, 4, Color(0.7, 0.72, 0.75)))
	dns_feld.add_theme_color_override("font_color", TEXT)
	v.add_child(dns_feld)
	var hinweis := _label("", 12, Color(0.7, 0.2, 0.1))
	v.add_child(hinweis)
	var ok := FensterOSFenster.knopf("OK")
	ok.pressed.connect(func():
		var neu := ""
		if manuell.button_pressed:
			neu = feld.text.strip_edges()
			if not neu.is_valid_ip_address() or not neu.begins_with("10.20.0."):
				hinweis.text = "Ungültige Adresse für dieses Netz (10.20.0.x)."
				return
		var gw_neu := gw_feld.text.strip_edges()
		if manuell.button_pressed and (not gw_neu.is_valid_ip_address() or not gw_neu.begins_with("10.20.0.")):
			hinweis.text = "Das Standardgateway muss im selben Netz liegen (10.20.0.x)."
			return
		var dns_neu := ""
		if dns_manuell.button_pressed:
			dns_neu = dns_feld.text.strip_edges()
			if not dns_neu.is_valid_ip_address():
				hinweis.text = "Ungültige Adresse für den DNS-Server."
				return
		if pc.get("dns_fest") != null and pc.dns_fest != dns_neu:
			pc.dns_fest = dns_neu
			if Game.fall:
				Game.fall.log_event("TCP/IPv4: DNS-Server %s" % ("automatisch" if dns_neu == "" else "fest " + dns_neu))
				if Game.fall.has_method("dns_server_geaendert"):
					Game.fall.dns_server_geaendert(dns_neu)
		if manuell.button_pressed and pc.get("gw_fest") != null and pc.gw_fest != gw_neu:
			pc.gw_fest = gw_neu
			if Game.fall:
				Game.fall.log_event("TCP/IPv4: Standardgateway %s" % gw_neu)
				if Game.fall.has_method("gateway_geaendert"):
					Game.fall.gateway_geaendert(gw_neu)
		pc.ip_fest = neu
		Game.add_time(Peripherie.eingabe_zeit(30))
		if Game.fall:
			Game.fall.log_event("TCP/IPv4: %s" % ("automatisch (DHCP)" if neu == "" else "feste Adresse " + neu))
			if Game.fall.has_method("ip_geaendert"):
				Game.fall.ip_geaendert(neu)
		f.schliessen()
		fertig.call())
	var ab := FensterOSFenster.knopf("Abbrechen")
	ab.pressed.connect(f.schliessen)
	v.add_child(_knopfleiste([ok, ab]))
	f.set_meta("felder", {"auto": auto, "manuell": manuell, "ip": feld, "gateway": gw_feld, "ok": ok, "dns_auto": dns_auto, "dns_manuell": dns_manuell, "dns": dns_feld})
	FensterAD._zeigen(os, f)
	return f


static func _systemeigenschaften(os, f: FensterOSFenster) -> void:
	f.text("Computername", 15, AKZENT)
	f.text("Folgende Informationen werden zur Identifizierung des Computers im Netzwerk verwendet.")
	var name_l := f.text("Vollständiger Computername:   %s" % FensterCmd.hostname(os.pc))
	f.text("Arbeitsgruppe:   WORKGROUP")
	var hinweis := f.text("", 12, Color(0.6, 0.35, 0.0))
	var feld := LineEdit.new()
	feld.placeholder_text = "Neuer Computername"
	feld.add_theme_stylebox_override("normal", FensterOSFenster.stil(Color.WHITE, 4, Color(0.7, 0.72, 0.75)))
	feld.add_theme_stylebox_override("focus", FensterOSFenster.stil(Color.WHITE, 4, AKZENT))
	feld.add_theme_color_override("font_color", TEXT)
	f.inhalt.add_child(feld)
	f.set_meta("fokus", feld)
	var aendern := FensterOSFenster.knopf("Ändern …")
	aendern.pressed.connect(func():
		var n := feld.text.strip_edges().to_upper()
		if n.length() < 1 or n.length() > 15 or " " in n:
			hinweis.text = "Der Computername darf höchstens 15 Zeichen lang sein und keine Leerzeichen enthalten."
			return
		os.neuer_computername = n
		name_l.text = "Vollständiger Computername:   %s (nach Neustart: %s)" % [FensterCmd.hostname(os.pc), n]
		hinweis.text = "Starten Sie den Computer neu, um die Änderungen zu übernehmen.")
	feld.text_submitted.connect(func(_t): aendern.pressed.emit())
	f.inhalt.add_child(_knopfleiste([aendern]))


static func _remotedesktop(os, f: FensterOSFenster) -> void:
	f.text("Remotedesktopverbindung", 15, AKZENT)
	var feld := LineEdit.new()
	feld.placeholder_text = "Computer: z. B. fs01"
	feld.add_theme_stylebox_override("normal", FensterOSFenster.stil(Color.WHITE, 4, Color(0.7, 0.72, 0.75)))
	feld.add_theme_stylebox_override("focus", FensterOSFenster.stil(Color.WHITE, 4, AKZENT))
	feld.add_theme_color_override("font_color", TEXT)
	f.inhalt.add_child(feld)
	f.set_meta("fokus", feld)
	var verb := FensterOSFenster.knopf("Verbinden", true)
	verb.pressed.connect(func():
		var d := FensterCmd.ip_daten(os.pc)
		var ziel := feld.text.strip_edges().to_lower()
		if ziel in ["fs01", "fs01.werkstatt.local", "10.20.0.10"] and int(d.get("vlan", 0)) == 20:
			os.meldung("Remotedesktopverbindung", "Verbindung mit fs01 wird hergestellt … Der Server-Desktop folgt mit Kapitel 6.", "info")
		else:
			os.meldung("Remotedesktopverbindung", "Remotedesktop kann aus einem der folgenden Gründe keine Verbindung mit dem Remotecomputer herstellen:\n1) Der Remotezugriff auf den Server ist nicht aktiviert.\n2) Der Remotecomputer ist ausgeschaltet.\n3) Der Remotecomputer ist nicht im Netzwerk verfügbar.", "fehler"))
	feld.text_submitted.connect(func(_t): verb.pressed.emit())
	f.inhalt.add_child(_knopfleiste([verb]))
