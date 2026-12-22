class_name FensterGPO
extends RefCounted
## Gruppenrichtlinienverwaltung (gpmc.msc) der Kundendomäne (Kapitel 4, 4.9): links Gesamtstruktur mit Domäne,
## Organisationseinheiten (OU) und ihren verknüpften Gruppenrichtlinienobjekten, rechts Bereich (Verknüpfungen,
## Sicherheitsfilterung) und Einstellungen. Wie in der echten Konsole erscheinen nur OUs: Container wie „Users“
## lassen sich nicht mit Richtlinien verknüpfen. Daten: Kundendomaene.GPOS. Keine Koordinaten; Fenster im SubViewport.

const AKZENT := Color(0.0, 0.37, 0.72)


static func oeffnen(os) -> FensterOSFenster:
	var f := FensterOSFenster.new("Gruppenrichtlinienverwaltung", "verwaltung")
	f.custom_minimum_size = Vector2(900, 460)
	if not FensterAD.erreichbar(os):
		f.inhalt.add_child(FensterKonsolen._label("Die Domäne %s konnte nicht kontaktiert werden.\n\nNetzwerkverbindung des Admin-PCs prüfen (VPN läuft über das Systemhaus-Netz)." % Kundendomaene.DOMAENE, 13, FensterAD.TEXT, 820))
		return f
	var h := HSplitContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	f.inhalt.add_child(h)
	var baum := Tree.new()
	baum.custom_minimum_size = Vector2(260, 380)
	FensterKonsolen._hell(baum)
	h.add_child(baum)
	var wurzel := baum.create_item()
	wurzel.set_text(0, "Gesamtstruktur: %s" % Kundendomaene.DOMAENE)
	var dom := baum.create_item(wurzel)
	dom.set_text(0, Kundendomaene.DOMAENE)
	dom.set_metadata(0, "ou:")
	_links(baum, dom, "")
	for ou in Kundendomaene.OUS:
		if ou == "Users":
			continue   # Container, keine OU: keine Verknüpfung möglich
		var it := baum.create_item(dom)
		it.set_text(0, ou)
		it.set_metadata(0, "ou:" + ou)
		_links(baum, it, ou)
	var objekte := baum.create_item(dom)
	objekte.set_text(0, "Gruppenrichtlinienobjekte")
	objekte.set_metadata(0, "")
	for n in Kundendomaene.GPOS:
		var it := baum.create_item(objekte)
		it.set_text(0, n)
		it.set_metadata(0, "gpo:" + n)
	var rechts := VBoxContainer.new()
	rechts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rechts.custom_minimum_size.x = 600
	h.add_child(rechts)
	var kopf := FensterKonsolen._label("", 15, AKZENT)
	rechts.add_child(kopf)
	var text := FensterKonsolen._label("", 13, FensterAD.TEXT, 590)
	rechts.add_child(text)
	var zeigen := func(meta: String):
		if meta.begins_with("gpo:"):
			var n := meta.substr(4)
			var g: Dictionary = Kundendomaene.GPOS[n]
			var ou: String = g["ou"]
			kopf.text = n
			text.text = "Bereich\n\nVerknüpfungen:  %s\nSicherheitsfilterung:  Authentifizierte Benutzer\nWMI-Filter:  keiner\n\nEinstellungen\n\n%s" % [
				Kundendomaene.DOMAENE if ou == "" else "%s › %s" % [Kundendomaene.DOMAENE, ou], g["einstellungen"]]
			if Game.fall and Game.fall.has_method("gpo_gelesen"):
				Game.fall.gpo_gelesen(n)
		elif meta.begins_with("ou:"):
			var ou := meta.substr(3)
			kopf.text = ou if ou != "" else Kundendomaene.DOMAENE
			var l: Array = []
			for n in Kundendomaene.GPOS:
				if Kundendomaene.GPOS[n]["ou"] == ou:
					l.append(n)
			text.text = "Verknüpfte Gruppenrichtlinienobjekte:\n\n%s\n\nRichtlinien wirken auf Benutzer und Computer in diesem Container und darunter." % ("\n".join(l.map(func(x): return "  " + x)) if not l.is_empty() else "  (keine)")
	baum.item_selected.connect(func():
		var it := baum.get_selected()
		if it != null and str(it.get_metadata(0)) != "":
			zeigen.call(str(it.get_metadata(0))))
	f.set_meta("baum", baum)
	f.set_meta("zeigen", zeigen)
	f.set_meta("text", text)
	dom.select(0)
	zeigen.call("ou:")
	Game.add_time(15)
	return f


static func _links(baum: Tree, eltern: TreeItem, ou: String) -> void:
	for n in Kundendomaene.GPOS:
		if Kundendomaene.GPOS[n]["ou"] == ou:
			var it := baum.create_item(eltern)
			it.set_text(0, "› " + n)
			it.set_metadata(0, "gpo:" + n)


## gpresult wie unter Windows: /s Computer /user Domäne\Name /r. Ohne den richtigen Computer gibt es keine RSoP-Daten.
static func gpresult(args: Array) -> String:
	var d: Kundendomaene = Kundendomaene.aktiv
	var low: Array = args.map(func(a): return str(a).to_lower())
	if not "/r" in low:
		return "GPRESULT [/S System [/U Benutzername [/P [Kennwort]]]] [/USER Zielbenutzer] /R\n\n  /S     Remotecomputer\n  /USER  Benutzer, dessen RSoP-Daten angezeigt werden\n  /R     Zusammenfassung der RSoP-Daten"
	var system := ""
	var sam := ""
	for i in low.size():
		if low[i] == "/s" and i + 1 < low.size():
			system = low[i + 1]
		if low[i] == "/user" and i + 1 < low.size():
			sam = str(low[i + 1]).get_slice("\\", 1) if "\\" in low[i + 1] else low[i + 1]
	if d == null:
		return "INFO: Der Benutzer hat keine RSoP-Daten."
	var b = d.finde(sam) if sam != "" else null
	if b == null:
		return "FEHLER: Der Benutzer \"%s\" wurde nicht gefunden." % sam if sam != "" else "INFO: Der Benutzer \"admin-pc\\techniker\" hat keine RSoP-Daten.\n(Der Admin-PC ist kein Mitglied der Domäne: /S Computer /USER Name angeben.)"
	if system == "" or system.to_upper() != str(b.get("pc", "")).to_upper():
		if Game.fall and Game.fall.has_method("gpresult"):
			Game.fall.gpresult(sam, false)
		return "INFO: Der Benutzer \"%s\\%s\" hat keine RSoP-Daten%s." % [Kundendomaene.NETBIOS.to_lower(), sam, "" if system == "" else " auf %s" % system.to_upper()]
	var ou: String = b.get("gp_ou", b["ou"])
	var dn := "CN=%s,%s,DC=kanzlei-berg,DC=local" % [b["anzeige"], "CN=Users" if ou == "Users" else "OU=" + ou]
	var ang: Array = []
	for n in Kundendomaene.GPOS:
		var g: Dictionary = Kundendomaene.GPOS[n]
		if g["teil"] == "Benutzer" and (g["ou"] == "" or g["ou"] == ou):
			ang.append(n)
	var t := "\nFenster OS-Richtlinienergebnis (RSoP)\n\nBENUTZEREINSTELLUNGEN\n---------------------\n    %s\n" % dn
	t += "    Letzte Anwendung der Gruppenrichtlinie: %s\n    Gruppenrichtlinie wurde angewendet von: %s.%s\n    Computer: %s\n\n" % [b.get("gp_zeit", "22.12.2026 um 08:12:40"), Kundendomaene.DC, Kundendomaene.DOMAENE, str(b.get("pc", "")).to_upper()]
	t += "    Angewendete Gruppenrichtlinienobjekte\n    -------------------------------------\n"
	t += ("\n".join(ang.map(func(x): return "        " + x)) if not ang.is_empty() else "        Nicht zutreffend") + "\n\n"
	t += "    Die folgenden Gruppenrichtlinien wurden nicht angewendet, da sie herausgefiltert wurden\n    ---------------------------------------------------------------------------------------\n        Default Domain Policy\n            Filterung:  Nicht angewendet (Leer)\n\n"
	t += "    Der Benutzer ist Mitglied der folgenden Sicherheitsgruppen\n    ----------------------------------------------------------\n        Domänen-Benutzer\n"
	for g in b["gruppen"]:
		t += "        %s\n" % g
	if Game.fall and Game.fall.has_method("gpresult"):
		Game.fall.gpresult(sam, true)
	return t
