class_name Fall76
extends FallAdmin
## Auftrag 7.6: „Server ist plötzlich so langsam beim Speichern“ – interner Auftrag (Kapitel 7 Server): Das
## Cache-Schutzmodul (Superkondensator) des RAID-Controllers im RS-220 ist ausgefallen. Ohne Schutz vor Stromausfall
## schaltet der Controller den Schreibcache von Write-Back auf Write-Through: Lesen normal, Schreiben (Images
## sichern) bricht auf einen Bruchteil ein. Methode: Fernwartung lesen (Cache-Schutzmodul FEHLER, Richtlinie
## Write-Through), Wartungsfenster absprechen, ordnungsgemäß herunterfahren, auf den Schienen herausziehen,
## ESD-Armband, Deckel ab, Modul am Controller tauschen (Kabel), zu, einschieben, starten; das neue Modul lädt,
## danach schaltet der Controller selbst auf Write-Back zurück. Falle: „Write-Back erzwingen“ ohne Schutz
## (Datenverlust beim nächsten Stromausfall). Fehlerkatalog: srv-cache-modul. Koordinaten: Modul im Server
## (lokal ServerHw._innen, hinten rechts neben dem Controller).

const LADE_SEK := 300.0   ## Ladezeit des neuen Superkondensators (Spielzeit, stark verkürzt)
const MB_WB := 940        ## Schreibrate mit Write-Back (MB/s)
const MB_WT := 85         ## Schreibrate mit Write-Through

const FRAGEN_76 := [
	{"id": "was", "frage": "Was genau ist langsam?",
		"antwort": "Seit heute früh dauert das Sichern der Kunden-Images ewig. Öffnen geht normal schnell, nur Speichern kriecht.",
		"notiz": "Nur Schreiben langsam, Lesen normal: Schreibcache? Fernwartung lesen."},
	{"id": "fenster", "frage": "Wann darf der Server für eine Reparatur kurz aus?",
		"antwort": "Jetzt gleich ist gut – Mittagspause, keiner zieht Images. Eine Viertelstunde, dann brauchen wir ihn wieder.",
		"notiz": "Wartungsfenster jetzt (Mittagspause), etwa 15 min. Server darf ordnungsgemäß heruntergefahren werden."},
	{"id": "ersatz", "frage": "Haben wir ein Ersatz-Cache-Schutzmodul?",
		"antwort": "Ja, kam heute mit der Post vom Serverhersteller. Liegt im Ersatzteilkarton oben auf dem Schrank.",
		"notiz": "Ersatzmodul im Karton auf dem Serverschrank."},
	# Fangfrage
	{"id": "erzwingen", "falle": true, "frage": "Ich stelle den Cache einfach auf Write-Back um, dann ist er sofort wieder schnell – okay?",
		"antwort": "Und wenn der Strom ausfällt? Dann sind doch die Daten im Cache weg, oder?",
		"notiz": "Falle: Write-Back ohne Cache-Schutz riskiert Datenverlust bei Stromausfall. Modul tauschen."},
]

const ZEILEN_76 := [
	{"id": "fa", "text": "Meldung: Server schreibt seit heute früh sehr langsam, Lesen normal"},
	{"id": "befund", "text": "Befund: Fernwartung – Cache-Schutzmodul ausgefallen, Controller auf Write-Through"},
	{"id": "platte", "text": "Laufwerk 3 im RAID getauscht"},
	{"id": "inst", "text": "Cache-Schutzmodul im Wartungsfenster getauscht (Server ordnungsgemäß heruntergefahren)"},
	{"id": "erzwingen", "text": "Write-Back ohne Cache-Schutz erzwungen"},
	{"id": "test1", "text": "Test: Modul geladen, Cache-Richtlinie Write-Back, Schreibrate wieder normal"},
	{"id": "kunde", "text": "Werkstattleitung informiert: altes Modul zur RMA, Server wieder verfügbar"},
]

var hw: ServerHw = null
var modul := "defekt"          ## "ok", "defekt", "leer", "neu" (lädt)
var vorrat := 1                ## Ersatzmodule im Karton
var alt := 0                   ## ausgebautes Modul (RMA)
var ladung := 0.0              ## 0..1, nur "neu"
var erzwungen := false
var log_gelesen := false
var geprueft := false
var hart_aus := false
var im_betrieb := false        ## Modul im laufenden Betrieb angefasst
var esd_ok := true
var _knoten: Clickable = null
var _teile: Array = []
var _led: MeshInstance3D = null


func _init() -> void:
	last_line = "Moin! Der Server ist seit heute früh beim Speichern total lahm. Schaust du mal?"


func auftrag_id() -> String:
	return "7.6"


func titel() -> String:
	return "Auftrag 7.6: „Server schreibt plötzlich langsam“"


func richtzeit() -> float:
	return 1800.0


func fragen() -> Array:
	return FRAGEN_76


func ticket_zeilen() -> Array:
	return ZEILEN_76


func ticket_nr() -> String:
	return "#20261222-76"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der Server schreibt sehr langsam.", "farbe": Color(0.25, 0.35, 0.3)}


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
	if Game.net and Game.net.rack:
		hw = ServerHw.new()
		hw.baue(Game.net.rack)
		for s in ["A1", "A2", "B1", "B2"]:
			hw.bestueckung[s] = "rdimm16"
		hw.zustand = "an"
		hw.ereignisse = [["05:41", "RAID-Controller: Cache-Schutzmodul – Kapazität unter Grenzwert"], ["05:43", "RAID-Controller: Cache-Schutzmodul ausgefallen (Fehler)"], ["05:43", "Virtuelles Laufwerk 0: Cache-Richtlinie Write-Back -> Write-Through (kein Schutz)"]]
		hw._aktualisieren()
		_modul_bauen()


func _exit_tree() -> void:
	super()
	if is_instance_valid(hw):
		hw.queue_free()


## Cache-Schutzmodul neben dem RAID-Controller (hinten rechts von vorn gesehen, neben den Netzteilen).
func _modul_bauen() -> void:
	var innen: Node3D = hw._innen
	var ctrl := Build.box(innen, Vector3(0.07, 0.003, 0.11), Vector3(-0.12, -ServerHw.H / 2 + 0.03, 0.4), Color(0.1, 0.32, 0.18))
	var ctrl_l := Build.label(ctrl, "RAID", Vector3(0, 0.002, 0), 20, Color(0.92, 0.92, 0.9), 0.0004)
	ctrl_l.rotation_degrees.x = -90
	ctrl_l.rotation_degrees.z = 180
	_knoten = Clickable.new()
	_knoten.display_name = "Cache-Schutzmodul (RAID-Controller)"
	_knoten.position = Vector3(-0.04, -ServerHw.H / 2 + 0.018, 0.36)
	innen.add_child(_knoten)
	_teile.append(Build.box(_knoten, Vector3(0.05, 0.022, 0.07), Vector3.ZERO, Color(0.12, 0.12, 0.13)))
	_teile.append(Build.box(_knoten, Vector3(0.036, 0.003, 0.05), Vector3(0, 0.0125, 0), Color(0.85, 0.85, 0.82)))
	# Kabel zum Controller
	_teile.append(Build.box(_knoten, Vector3(0.05, 0.003, 0.004), Vector3(-0.045, -0.006, 0.04), Color(0.9, 0.2, 0.2)))
	_led = Build.led(_knoten, Vector3(0.018, 0.0125, -0.03), 0.003)
	_teile.append(_led)
	Build.collider(_knoten, Vector3(0.055, 0.03, 0.075))
	_knoten.prompt_cb = func(_p): return _prompt()
	_knoten.on_interact = func(_p): benutzen()
	_knoten.inspect_cb = func(): return "Cache-Schutzmodul (Superkondensator) des RAID-Controllers. Fällt der Strom aus, schreibt der Controller seinen Schreibcache mit dieser Energie in einen Flash-Speicher.\nOhne funktionierendes Modul schaltet der Controller von Write-Back (schnell, Cache bestätigt sofort) auf Write-Through (jeder Block erst auf die Platten).\nZustand: %s. LED gelb = Fehler. Nicht Hot-Swap: nur bei ausgeschaltetem Server tauschen." % _zustand_text()
	_aktualisieren()


func _zustand_text() -> String:
	return {"ok": "in Ordnung", "defekt": "AUSGEFALLEN", "leer": "nicht gesteckt", "neu": "neu, lädt (%d %%)" % int(ladung * 100.0)}[modul]


func _prompt() -> String:
	var t := "Cache-Schutzmodul (%s)" % _zustand_text()
	if modul == "leer":
		return t + " – [E] Ersatzmodul einsetzen und Kabel anstecken · [F] Nahansicht"
	return t + " – [E] Kabel abziehen, Modul herausnehmen · [F] Nahansicht"


func benutzen() -> void:
	if not hw.deckel_offen:
		return
	if hw.zustand != "aus":
		if not im_betrieb:
			im_betrieb = true
			malus.append([-10, "Cache-Schutzmodul im laufenden Betrieb angefasst: nicht Hot-Swap."])
		Game.msg("Das Modul ist nicht Hot-Swap-fähig. Erst den Server ordnungsgemäß herunterfahren.")
		return
	if not EsdArmband.angelegt:
		esd_ok = false
	if modul != "leer":
		if modul == "defekt":
			alt += 1
		else:
			vorrat += 1
		modul = "leer"
		add_time(45)
		Game.msg("Kabel am Controller abgezogen, Cache-Schutzmodul aus der Halterung genommen.")
		log_event("Cache-Schutzmodul ausgebaut")
	elif vorrat > 0:
		vorrat -= 1
		modul = "neu"
		ladung = 0.0
		add_time(60)
		Game.msg("Neues Cache-Schutzmodul eingesetzt, Kabel am Controller angesteckt.")
		log_event("Neues Cache-Schutzmodul eingesetzt")
	else:
		Game.msg("Kein Ersatzmodul im Karton.")
		return
	geprueft = false
	_aktualisieren()


func _aktualisieren() -> void:
	if _knoten == null:
		return
	for t in _teile:
		t.visible = modul != "leer"
	_knoten.collision_layer = 1 if hw.deckel_offen else 0
	Build.set_led(_led, modul == "defekt" or (modul == "neu" and hw.zustand == "an"), Color(1.0, 0.65, 0.1) if modul == "defekt" else Color(0.3, 0.8, 0.3))


func _process(delta: float) -> void:
	super(delta)
	if finished or hw == null:
		return
	if modul == "neu" and hw.zustand == "an":
		ladung = minf(1.0, ladung + delta * Game.speed / LADE_SEK)
		if ladung >= 1.0:
			modul = "ok"
			hw.ereignis("RAID-Controller: Cache-Schutzmodul geladen, betriebsbereit")
			hw.ereignis("Virtuelles Laufwerk 0: Cache-Richtlinie Write-Through -> Write-Back")
			log_event("Cache-Schutzmodul geladen, Write-Back wieder aktiv")
			_aktualisieren()


## Zeitraffer für Tests: Laden abschließen.
func vorspulen() -> void:
	if modul == "neu" and hw.zustand == "an":
		ladung = 0.999


func server_deckel(_offen: bool, _erlaubt: bool) -> void:
	_aktualisieren()


func server_zustand(z: String) -> void:
	geprueft = false
	_aktualisieren()
	if z == "aus":
		log_event("Server aus (Wartungsfenster)")


## Ordnungsgemäß herunterfahren über die Fernwartung (ACPI) oder hart aus.
func _bmc_aus(hart: bool) -> void:
	if hw.zustand != "an" and not hart:
		return
	if hart:
		if hw.zustand != "aus" and not hart_aus:
			hart_aus = true
			malus.append([-15, "Server hart ausgeschaltet: Dateisysteme nicht sauber geschlossen, Cache-Inhalt ohne Schutz verloren."])
		hw.ausschalten()
	else:
		hw.herunterfahren()


func _richtlinie() -> String:
	if hw.zustand != "an":
		return "–"
	return "Write-Back" if modul == "ok" or erzwungen else "Write-Through (kein Cache-Schutz)"


func schreibrate() -> int:
	return MB_WB if hw.zustand == "an" and (modul == "ok" or erzwungen) else MB_WT


func werkstatt_pc_optionen() -> Array:
	return [["Fernwartung RS-220 (BMC, https://10.99.0.5): RAID-Controller, Cache, Ein/Aus", bmc]]


func bmc() -> void:
	add_time(30)
	var st := "Aus (Standby)" if hw.zustand == "aus" else ("Startet …" if hw.zustand == "post" else ("Läuft – in Ordnung" if modul == "ok" and not hw.deckel_offen else "Läuft – WARNUNG"))
	var t := "Fernwartung RS-220 · Systemstatus: %s\n\nRAID-Controller (RAID 6, 8 Laufwerke): Optimal\n" % st
	t += "Cache-Schutzmodul: %s\n" % ({"ok": "OK, geladen 100 %", "defekt": "FEHLER – ausgefallen", "leer": "nicht vorhanden", "neu": "Lädt (%d %%)" % int(ladung * 100.0)}[modul] if hw.zustand == "an" else _zustand_text())
	t += "Schreibcache-Richtlinie: %s%s\n" % [_richtlinie(), " (ERZWUNGEN ohne Schutz!)" if erzwungen and modul != "ok" else ""]
	if hw.zustand == "an":
		t += "Schreibrate (Messung): %d MB/s\n" % schreibrate()
	t += "Gehäuse: %s\n\nEreignisprotokoll:\n" % ("OFFEN (Intrusion)" if hw.deckel_offen else "geschlossen")
	for e in hw.ereignisse:
		t += "%s  %s\n" % [e[0], e[1]]
	if not log_gelesen and modul == "defekt":
		log_gelesen = true
		log_event("Fernwartung: Cache-Schutzmodul ausgefallen, Write-Through gelesen")
	if _sauber() and modul == "ok":
		geprueft = true
		log_event("Fernwartung: Cache-Schutzmodul OK, Write-Back, %d MB/s" % MB_WB)
	var opts: Array = []
	if hw.zustand == "an":
		opts.append(["Ordnungsgemäß herunterfahren (ACPI)", func():
			_bmc_aus(false)
			bmc()])
		opts.append(["Sofort ausschalten (hart)", func():
			_bmc_aus(true)
			bmc()])
		if modul != "ok" and not erzwungen:
			opts.append(["Cache-Richtlinie: Write-Back erzwingen (auch ohne Schutz)", func():
				_erzwingen()
				bmc()])
	elif hw.zustand == "aus":
		opts.append(["Einschalten", func():
			hw.einschalten()
			bmc()])
	opts.append(["Aktualisieren", bmc])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC · Fernwartung RS-220", t, opts, "", "BMC")


func _erzwingen() -> void:
	if erzwungen:
		return
	erzwungen = true
	add_time(20)
	malus.append([-15, "Write-Back ohne Cache-Schutz erzwungen: Bei einem Stromausfall gehen Daten verloren."])
	hw.ereignis("Virtuelles Laufwerk 0: Write-Back ERZWUNGEN (Always Write-Back, kein Cache-Schutz)")
	log_event("Fernwartung: Write-Back ohne Schutz erzwungen")


func _behoben() -> bool:
	return hw != null and modul == "ok" and hw.zustand == "an"


func _sauber() -> bool:
	return hw != null and hw.zustand == "an" and not hw.deckel_offen and not hw.ausgezogen


func _ursache_bekannt() -> bool:
	return log_gelesen


func informieren_text() -> String:
	return "Meister Schröder informieren (RMA, Server wieder verfügbar)"


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Speichern geht wieder flott. Das alte Modul schicke ich zurück. Danke!"
	log_event("Werkstattleitung informiert (RMA, Server verfügbar)")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return super()
	if not log_gelesen:
		return "Fernwartung am Werkstatt-PC (Stehpult): Was meldet der RAID-Controller?"
	if modul in ["defekt", "leer"]:
		if hw.zustand != "aus":
			return "Wartungsfenster: Server ordnungsgemäß herunterfahren (Fernwartung oder [R] an der Front)."
		if not hw.ausgezogen:
			return "Server auf den Schienen herausziehen ([E] an der Front)."
		if not hw.deckel_offen:
			return "ESD-Armband anlegen, Deckel abnehmen."
		return "Cache-Schutzmodul (LED gelb, neben dem RAID-Controller) tauschen: Ersatz aus dem Karton."
	if hw.deckel_offen:
		return "Deckel aufsetzen."
	if hw.ausgezogen:
		return "Server einschieben."
	if hw.zustand != "an":
		return "Server einschalten und den Start abwarten."
	if modul == "neu":
		return "Das neue Modul lädt – Fernwartung beobachten (Zeitraffer [Z])."
	if not geprueft:
		return "Fernwartung: Write-Back wieder aktiv, Schreibrate normal?"
	return "Dokumentieren [N], Meister Schröder Rückmeldung geben."


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if not log_gelesen:
		return "Nur Schreiben langsam, Lesen normal: Das riecht nach Schreibcache. Die Fernwartung zeigt den RAID-Controller."
	if modul in ["defekt", "leer"]:
		return "Das Cache-Schutzmodul ist nicht Hot-Swap. Wartungsfenster nutzen: ordnungsgemäß herunterfahren, nicht hart aus. Write-Back nie ohne Schutz erzwingen."
	return super()


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"befund":
			return log_gelesen
		"platte":
			return false
		"inst":
			return modul in ["ok", "neu"] and alt > 0 and not hart_aus
		"erzwingen":
			return erzwungen
		"test1":
			return geprueft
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
	var silver: bool = bronze and _sauber() and geprueft and not erzwungen and not hart_aus and doc_core and false_claims.is_empty() and doc.get("test1", false)
	var gold: bool = silver and log_gelesen and doc.get("befund", false) and asked.has("fenster") and esd_ok and not im_betrieb and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Neues Cache-Schutzmodul geladen, Server läuft"],
		[_sauber(), "Deckel zu, Server eingeschoben"],
		[geprueft, "Fernwartung: Write-Back und Schreibrate geprüft"],
		[not erzwungen, "Kein Write-Back ohne Schutz erzwungen"],
		[not hart_aus, "Ordnungsgemäß heruntergefahren"],
		[doc_core and false_claims.is_empty(), "Ticket: Meldung und Tausch dokumentiert, keine falschen Angaben"],
		[log_gelesen and doc.get("befund", false) and asked.has("fenster"), "Sonderleistung: Befund belegt, Wartungsfenster abgesprochen"],
		[esd_ok and not im_betrieb, "Mit ESD-Armband, nur ausgeschaltet getauscht"],
		[informed, "Werkstattleitung informiert"],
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
	var s := "Fragen: Was ist langsam (nur Schreiben), wann darf der Server aus (jetzt, Mittagspause), Ersatz vorhanden. "
	s += "Werkstatt-PC > Fernwartung: Cache-Schutzmodul ausgefallen, Write-Through. Nicht Write-Back erzwingen. "
	s += "Ordnungsgemäß herunterfahren (ACPI), auf den Schienen herausziehen, ESD-Armband, Deckel ab, Modul neben dem RAID-Controller tauschen (Kabel), Deckel zu, einschieben, einschalten. "
	s += "Modul lädt, danach Write-Back von selbst. Fernwartung: Write-Back, Schreibrate normal. Ticket, Rückmeldung, altes Modul zur RMA."
	return s
