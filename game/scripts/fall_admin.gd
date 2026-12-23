class_name FallAdmin
extends Fall1
## Vorlage für Administrationsaufträge (Kapitel 4): Die Kundin bestellt am Tresen eine Änderung in ihrer
## Domäne; gearbeitet wird am Admin-PC auf Werkbank 2 (fertig verkabelt, VPN über das Systemhaus-Netz) mit den
## Verwaltungstools (dsa.msc usw.). Kein Kundengerät: Übergabe = Rückmeldung an die Kundin und Abrechnung.
## Abgeleitete Fälle setzen die Domäne in domaene_bauen() und bewerten in evaluate().
## Koordinaten: Admin-PC am Stellplatz der Werkbank (Workbench.pc_spot()).

var domaene: Kundendomaene = null
var ad_geoeffnet_flag := false


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "systemhaus"
	return pc


## Domäne des Falls (Standard: Kanzlei Berg); abgeleitete Fälle ändern Benutzer und Zustände.
func domaene_bauen() -> Kundendomaene:
	return Kundendomaene.neu()


## Statt eines Fehlers: Admin-PC an Werkbank 2 aufstellen und verkabeln, Domäne aktivieren.
func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	domaene = domaene_bauen()
	Kundendomaene.aktiv = domaene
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


func _werkstatt_rangieren() -> void:
	if Game.net == null or Game.net.rack == null:
		return
	var rk: ServerRack = Game.net.rack
	for n in [5, 9]:
		if rk.panel[n - 1].plug == null and rk.switch_ports[n - 1].plug == null:
			rk._cable(rk.panel[n - 1], rk.switch_ports[n - 1], Color(0.15, 0.35, 0.8), 0.35)


func _exit_tree() -> void:
	if Kundendomaene.aktiv == domaene:
		Kundendomaene.aktiv = null


func ad_geoeffnet() -> void:
	if not ad_geoeffnet_flag:
		ad_geoeffnet_flag = true
		log_event("Verzeichnis – Benutzer und Computer geöffnet (%s)" % Kundendomaene.DOMAENE)


func _ursache_bekannt() -> bool:
	return ad_geoeffnet_flag


func talk_customer() -> void:
	if finished:
		return
	var opts: Array = []
	if not ticket_created:
		for q in fragen():
			if not asked.has(q["id"]):
				opts.append([frage_text(q), ask_question.bind(q["id"])])
		opts.append(["> Auftrag annehmen und Ticket anlegen", accept_device])
	else:
		if _ursache_bekannt() and not informed:
			opts.append([informieren_text(), inform])
		opts.append(["> Rückmeldung geben und abrechnen", handover_dialog])
	opts.append(["Gespräch beenden", Game.hud.close_dialog])
	var k := kunde()
	Game.hud.show_dialog(k["name"], last_line, opts, k["kuerzel"], k["rolle"])


func informieren_text() -> String:
	return "Kundin informieren"


func accept_device() -> void:
	ticket_created = true
	Game.add_time(Peripherie.eingabe_zeit(60), "ticket")
	last_line = "Prima, dann warte ich hier vorne. Danke!"
	log_event("Auftrag angenommen, Ticket angelegt")
	Game.hud.close_dialog()
	Game.msg("Ticket %s angelegt. [N] öffnet das Ticket. Dein Admin-PC steht auf Werkbank 2." % ticket_nr())


func handover_dialog() -> void:
	Game.hud.show_dialog("Rückmeldung", "Auftrag abschließen und abrechnen? Danach wird der Fall bewertet.",
		[["Ja, abschließen", handover], ["Abbrechen", talk_customer]], kunde()["kuerzel"], "Abrechnung")


## Der Admin-PC bleibt im Systemhaus: kein Stromtrennen, keine Abzüge dafür.
func handover() -> Dictionary:
	if Game.pc.state != OfficePC.S.OFF:
		Game.pc._off(true)
	return super()


func _objective() -> String:
	if not ticket_created:
		return "%s am Tresen ansprechen: Was genau soll eingerichtet werden?" % kunde()["name"]
	if Game.pc.state == OfficePC.S.OFF:
		return "Admin-PC auf Werkbank 2 einschalten, am Bildschirm Platz nehmen."
	if not ad_geoeffnet_flag:
		return "Win+R > dsa.msc: Verzeichnis – Benutzer und Computer öffnen."
	return admin_ziel()


## Nächster Schritt im Auftrag (abgeleitete Fälle).
func admin_ziel() -> String:
	return "Auftrag erledigen, dokumentieren [N], Rückmeldung am Tresen."


func _tipp_text() -> String:
	if not ticket_created:
		return "Frag nach allem, was du zum Einrichten brauchst: Namen, Abteilung, Namensschema."
	if Game.pc.state == OfficePC.S.OFF:
		return "Admin-PC auf Werkbank 2: Power-Taste, dann auf den Monitor klicken."
	if not ad_geoeffnet_flag:
		return "Am Admin-PC: Win+R, „dsa.msc“, Enter. Die Domäne erreichst du per VPN über das Systemhaus-Netz."
	return admin_tipp()


func admin_tipp() -> String:
	return "Ticket [N] ausfüllen, dann am Tresen Rückmeldung geben."
