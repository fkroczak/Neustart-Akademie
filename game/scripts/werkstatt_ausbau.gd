class_name WerkstattAusbau
extends RefCounted
## Ausbau der Werkstatt mit verdientem Geld (Konzept Abschnitt 11): weitere Arbeitsplätze, bessere
## Messgeräte und Deko für den Kundenbereich. Jedes Teil wird einmal aus der Werkstattkasse gekauft
## und steht danach dauerhaft im Laden (AusbauRaum baut es auf).
## Wirkung: "zeit" verkürzt Arbeitsarten wie bei Werkzeugen (Skills.zeit()), "lohn" erhöht den Lohn
## der Laufkunden um Prozent (Trinkgeld im gemütlicheren Laden), "azubi" bringt je bezahltem
## Laufkunden einen festen Betrag (der Azubi erledigt nebenher Kleinaufträge).
## Marken sind fiktiv. Gekaufte Teile liegen in user://ausbau.cfg. Keine Koordinaten.

const BEREICHE := {"arbeitsplatz": "Arbeitsplätze", "messgeraet": "Messgeräte", "deko": "Deko und Kundenbereich"}

## Höchstens so viel Lohnaufschlag bringt die ganze Deko zusammen.
const LOHN_MAX := 0.15

const KATALOG := [
	# --- Arbeitsplätze
	{"id": "annahmeplatz", "bereich": "arbeitsplatz", "preis": 220, "name": "Zweiter Annahmeplatz am Tresen", "zeit": {"fragen": 0.8, "ticket": 0.8},
		"kurz": "Kundenmonitor, Kartenterminal und Ticket-Scanner auf der rechten Tresenseite.",
		"effekt": "Kundengespräch und Ticket 20 % schneller.",
		"info": "Zweiter Annahmeplatz: Der Kunde sieht auf dem Kundenmonitor mit, was ins Ticket kommt, und bestätigt Fehlerbild und Kostenrahmen direkt.\nDer Barcode-Scanner liest das Etikett am Gerät, das Ticket ist ohne Abtippen gefunden."},
	{"id": "teilemagazin", "bereich": "arbeitsplatz", "preis": 140, "name": "Kleinteilemagazin an der Wand", "zeit": {"schrauben": 0.85},
		"kurz": "Sichtlagerkästen mit Schrauben, Abstandshaltern, Kabelbindern und Jumpern, sortiert und beschriftet.",
		"effekt": "Schrauben, Ein- und Ausbau 15 % schneller.",
		"info": "Kleinteilemagazin mit 16 Sichtlagerkästen: 6-32 UNC (Gehäuse, Netzteil), M3 (Laufwerke, SSD), M2 (M.2), Abstandshalter, Kabelbinder, Jumper.\nWer nicht mehr in der Schraubendose sucht, spart bei jedem Handgriff Zeit."},
	{"id": "azubi_platz", "bereich": "arbeitsplatz", "preis": 450, "name": "Arbeitsplatz für einen Azubi", "azubi": 10,
		"kurz": "Schreibtisch mit PC an der rechten Werkstattwand. Ein Azubi übernimmt Kleinaufträge.",
		"effekt": "Je bezahltem Laufkunden 10 € extra (Updates, Datenübernahmen, Einrichtungen nebenher).",
		"info": "Azubi-Arbeitsplatz: Schreibtisch, PC mit zwei Monitoren, Ablage für Geräte in Arbeit.\nDer Azubi erledigt nebenher Standardaufgaben wie Updates, Datenübernahme auf Neugeräte und Druckereinrichtung – das bringt bei jedem Laufkunden zusätzlichen Umsatz."},
	# --- Messgeräte (Messplatz an der linken Wand)
	{"id": "lastpruefer", "bereich": "messgeraet", "preis": 160, "name": "Netzteil-Lastprüfer Messwerk NLP-850", "zeit": {"messen": 0.8},
		"kurz": "Prüft ATX-Netzteile unter echter Last bis 850 W und zeigt alle Schienen gleichzeitig.",
		"effekt": "Messungen 20 % schneller.",
		"info": "Netzteil-Lastprüfer Messwerk NLP-850 (fiktiv): elektronische Last bis 850 W, Anzeige von +12 V, +5 V, +3,3 V, −12 V und +5 VSB gleichzeitig.\nAnders als ein einfacher Netzteiltester zeigt er, ob die Spannung unter Last aus der ATX-Toleranz fällt (±5 %)."},
	{"id": "waermebild", "bereich": "messgeraet", "preis": 280, "name": "Wärmebildkamera Thermosicht T3", "zeit": {"sicht": 0.8},
		"kurz": "Handliche Wärmebildkamera: heiße Spannungswandler, schlechter Kühlerkontakt und verschmorte Stecker auf einen Blick.",
		"effekt": "Nahansicht [F] 20 % schneller.",
		"info": "Wärmebildkamera Thermosicht T3 (fiktiv), 160 × 120 Pixel, −20 … 400 °C.\nZeigt Temperaturunterschiede als Farbe: ein Stecker mit Übergangswiderstand oder ein Kühler ohne Kontakt fällt sofort auf.\nGlänzende Metallflächen spiegeln Wärme – dort misst sie zu niedrig."},
	{"id": "postkarte", "bereich": "messgeraet", "preis": 45, "name": "POST-Diagnosekarte PCIe", "zeit": {"tipp": 0.5},
		"kurz": "Steckkarte mit zweistelliger Anzeige, die den POST-Code des Mainboards zeigt.",
		"effekt": "Tipps [T] kosten nur die halbe Zeit.",
		"info": "POST-Diagnosekarte für PCIe x1 (fiktiv): zeigt den Fortschritt des Selbsttests als Hex-Code (z. B. 15 = Speicher, 55 = kein RAM, A2 = Laufwerke, AA/A0 = Übergabe ans Betriebssystem).\nHilft, wenn das Board keine Debug-LEDs und keinen Lautsprecher hat."},
	{"id": "qualifizierer", "bereich": "messgeraet", "preis": 320, "name": "Netzwerk-Qualifizierer Linienlicht LQ-10G", "zeit": {"netz": 0.7},
		"kurz": "Prüft Kabelstrecken bis 10 Gbit/s, misst Länge und zeigt den Fehlerort.",
		"effekt": "Netzwerk-Prüfungen 30 % schneller.",
		"info": "Netzwerk-Qualifizierer Linienlicht LQ-10G (fiktiv): prüft, ob eine Strecke 1 bzw. 10 Gbit/s trägt, misst die Länge per Laufzeit und zeigt Unterbrechungen in Metern.\nEin Qualifizierer ist kein Zertifizierer: für eine Abnahme nach Kategorie braucht es ein kalibriertes Messgerät."},
	{"id": "esd_station", "bereich": "messgeraet", "preis": 120, "name": "ESD-Prüfstation mit Ionisator", "zeit": {"esd": 0.6},
		"kurz": "Prüfgerät für Armband und Schuhe mit Ampelanzeige, dazu ein Ionisator für den Messplatz.",
		"effekt": "ESD-Handgriffe 40 % schneller.",
		"info": "ESD-Prüfstation (fiktiv): misst den Widerstand von Armband und Schuhen gegen Erde (Gut-Bereich etwa 0,75 … 35 MΩ) und zeigt grün, gelb oder rot.\nDer Ionisator neutralisiert Ladungen auf Kunststoffteilen, die sich nicht erden lassen."},
	# --- Deko (Kundenbereich)
	{"id": "kaffee", "bereich": "deko", "preis": 180, "name": "Kaffeevollautomat für Wartende", "lohn": 0.04,
		"kurz": "Kaffee, Tee und Wasser für Kundschaft im Wartebereich.",
		"effekt": "Laufkunden zahlen 4 % mehr (Trinkgeld).",
		"info": "Kaffeevollautomat Bohnenwerk Café 2 (fiktiv) auf einem Sideboard neben der Wartebank.\nWer gern wartet, kommt wieder – und rundet beim Bezahlen eher auf."},
	{"id": "sitzecke", "bereich": "deko", "preis": 240, "name": "Sitzecke mit Sesseln", "lohn": 0.03,
		"kurz": "Zwei Sessel und ein runder Tisch mit Prospekten im Kundenbereich.",
		"effekt": "Laufkunden zahlen 3 % mehr.",
		"info": "Sitzecke mit zwei Sesseln, Beistelltisch und Prospekten zu Wartungsverträgen und Datensicherung."},
	{"id": "pflanzen", "bereich": "deko", "preis": 60, "name": "Große Zimmerpflanzen", "lohn": 0.02,
		"kurz": "Zwei große Pflanzen am Durchgang zur Werkstatt.",
		"effekt": "Laufkunden zahlen 2 % mehr.",
		"info": "Zwei große Grünpflanzen in Kübeln am Durchgang. Pflegeleicht, solange niemand Kaffee hineinkippt."},
	{"id": "leuchtschild", "bereich": "deko", "preis": 150, "name": "Leuchtschild im Schaufenster", "lohn": 0.03,
		"kurz": "LED-Schriftzug „Neustart“ mit Einschaltsymbol, von der Straße aus zu sehen.",
		"effekt": "Laufkunden zahlen 3 % mehr.",
		"info": "LED-Leuchtschild „Neustart“ mit dem Ein/Aus-Symbol (IEC 60417-5009) im Schaufenster. Läuft mit 12 V aus einem Steckernetzteil."},
	{"id": "vitrine", "bereich": "deko", "preis": 120, "name": "Vitrine mit Rechnern von früher", "lohn": 0.03,
		"kurz": "Glasvitrine mit einem beigen Tower, Röhrenmonitor und Disketten.",
		"effekt": "Laufkunden zahlen 3 % mehr.",
		"info": "Vitrine mit Rechnern von früher: beiger Tower mit 3,5\"-Diskettenlaufwerk, Röhrenmonitor (CRT, 15 Zoll) und Disketten (1,44 MB).\nGesprächsstoff für Wartende – und ein Grund, warum heute niemand mehr Daten auf Disketten sichert."},
]

## Speicherort; Tests setzen einen eigenen Pfad.
static var pfad := "user://ausbau.cfg"


static func daten(id: String) -> Dictionary:
	for a in KATALOG:
		if a["id"] == id:
			return a
	return {}


static func im_bereich(bereich: String) -> Array:
	return KATALOG.filter(func(a): return a["bereich"] == bereich)


static func alle_gekauften() -> Array:
	var cf := ConfigFile.new()
	cf.load(pfad)
	return cf.get_value("ausbau", "gekauft", [])


static func gekauft(id: String) -> bool:
	return id in alle_gekauften()


## Zeitfaktor des Ausbaus für eine Arbeitsart (1.0 = keine Wirkung).
static func faktor(art: String) -> float:
	var f := 1.0
	for id in alle_gekauften():
		f *= float(daten(id).get("zeit", {}).get(art, 1.0))
	return f


## Lohnaufschlag der Deko als Faktor (1.0 … 1.0 + LOHN_MAX).
static func lohn_faktor() -> float:
	var p := 0.0
	for id in alle_gekauften():
		p += float(daten(id).get("lohn", 0.0))
	return 1.0 + minf(p, LOHN_MAX)


## Fester Betrag je bezahltem Laufkunden (Azubi-Arbeitsplatz).
static func azubi_betrag() -> int:
	var e := 0
	for id in alle_gekauften():
		e += int(daten(id).get("azubi", 0))
	return e


## Lohn eines Laufkunden mit Ausbau: Deko-Aufschlag und Azubi-Betrag (nur wenn er überhaupt zahlt).
static func lohn(euro: int) -> int:
	if euro <= 0:
		return euro
	return roundi(euro * lohn_faktor()) + azubi_betrag()


## Teil aus der Werkstattkasse kaufen. Rückgabe: "" bei Erfolg, sonst der Grund.
static func kaufen(id: String) -> String:
	var a := daten(id)
	if a.is_empty():
		return "Unbekanntes Teil."
	if gekauft(id):
		return "Schon gekauft."
	var preis: int = a["preis"]
	var k := ConfigFile.new()
	k.load(Peripherie.kasse_pfad)
	var euro := int(k.get_value("kasse", "euro", 0))
	if euro < preis:
		return "Zu wenig in der Werkstattkasse: %d € von %d €. Tagesaufträge und freies Spiel bringen Geld." % [euro, preis]
	k.set_value("kasse", "euro", euro - preis)
	k.save(Peripherie.kasse_pfad)
	var cf := ConfigFile.new()
	cf.load(pfad)
	var liste: Array = cf.get_value("ausbau", "gekauft", [])
	liste.append(id)
	cf.set_value("ausbau", "gekauft", liste)
	cf.save(pfad)
	return ""


static func zuruecksetzen() -> void:
	ConfigFile.new().save(pfad)
