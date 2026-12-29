class_name WerkstattPoster
extends Node3D
## Poster mit IT-Sprüchen an den Werkstattwänden. Jedes Poster ist anklickbar: [F] Nahansicht erklärt den
## Fachbegriff hinter dem Witz (z. B. TCP gegen UDP). Eigene Texte und Bilder aus Grundformen, keine fremden Motive.
## Koordinaten sind Weltkoordinaten. Poster-Vorderseite zeigt lokal nach +Z (wie Label3D);
## an der Rückwand (z = 4) um 180° gedreht, links (x = -5) um 90°, rechts (x = 5) um −90°. Über den Lochwänden ist kein Platz (Regal).

const RUECKWAND := 3.94
const LINKS := -4.94
const RECHTS := 4.94

## [Position, Drehung Y, Größe, Stil, Titel, Text, Erklärung in der Nahansicht]
## Stil: "hell" = weißes Papier mit Farbband, "dunkel" = schwarzes Motivationsposter mit Bild.
const POSTER := [
	[Vector3(LINKS, 1.62, 2.0), 90.0, Vector2(0.66, 0.92), "hell", "Der TCP-Witz",
		"„Hallo, willst du einen TCP-Witz hören?“\n„Ja, ich will einen TCP-Witz hören.“\n„Okay, ich erzähle dir einen TCP-Witz.“\n„Okay, ich höre mir den TCP-Witz an.“\n„Bist du bereit für den TCP-Witz?“\n„Ja, ich bin bereit …“",
		"TCP (Transmission Control Protocol) ist verbindungsorientiert: erst Drei-Wege-Handschlag (SYN, SYN-ACK, ACK), dann wird jedes Segment bestätigt und bei Verlust neu gesendet. Zuverlässig und in richtiger Reihenfolge, dafür mehr Verwaltungsaufwand.\nBeispiele: HTTPS, E-Mail, SSH, Dateiübertragung."],
	[Vector3(LINKS, 2.42, 2.0), 90.0, Vector2(0.66, 0.52), "hell", "Der UDP-Witz",
		"Ich würde dir ja einen UDP-Witz erzählen …\n… aber ob er ankommt, ist mir egal.",
		"UDP (User Datagram Protocol) ist verbindungslos: kein Handschlag, keine Bestätigung, keine Wiederholung. Pakete können verloren gehen oder vertauscht ankommen. Dafür schnell und schlank.\nBeispiele: DNS-Anfragen, DHCP, Videotelefonie, Online-Spiele, Streaming."],
	[Vector3(-4.15, 1.55, RUECKWAND), 180.0, Vector2(0.72, 0.95), "dunkel", "KABELMANAGEMENT",
		"Es funktioniert.\nNiemand weiß warum.\nNicht anfassen.",
		"Ordentliche Verkabelung spart Zeit bei der Fehlersuche: Kabel beschriften, Patchkabel in passender Länge, Kabelführung und Klett statt Kabelbinder-Knoten. Die Dokumentation (welche Dose an welchem Patchpanel-Port) gehört dazu."],
	[Vector3(LINKS, 1.65, -0.2), 90.0, Vector2(0.5, 0.66), "hell", "IT-Support",
		"Haben Sie es schon\naus- und wieder\neingeschaltet?",
		"Ein Neustart beendet hängende Prozesse, leert den Arbeitsspeicher und lädt Treiber neu. Er ist ein legitimer erster Schritt – aber kein Ersatz für die Ursache: Wer neu startet, notiert vorher das Fehlerbild (Meldung, LEDs, Signaltöne)."],
	[Vector3(3.85, 1.75, RUECKWAND), 180.0, Vector2(0.55, 0.66), "hell", "Binär",
		"Es gibt 10 Arten\nvon Menschen:\nDie, die Binär verstehen,\nund die anderen.",
		"10 im Binärsystem ist 2 im Dezimalsystem (1 × 2 + 0 × 1). IP-Adressen und Subnetzmasken sind Binärzahlen: 255.255.255.0 = 24 Einsen = /24."],
	[Vector3(RECHTS, 2.05, 2.75), -90.0, Vector2(0.52, 0.64), "hell", "DNS-Haiku",
		"Es ist nicht DNS.\nEs kann nicht DNS sein.\n\nEs war DNS.",
		"DNS (Domain Name System) übersetzt Namen wie server.firma.local in IP-Adressen. Fällt die Namensauflösung aus, wirkt „das Internet“ kaputt, obwohl die Verbindung steht. Prüfen: nslookup oder ping auf eine IP-Adresse statt auf einen Namen."],
	[Vector3(-4.15, 2.62, RUECKWAND), 180.0, Vector2(0.9, 0.2), "schild", "",
		"Nirgends ist es so schön wie in 127.0.0.1",
		"127.0.0.1 ist die Loopback-Adresse (localhost): Das Gerät spricht mit sich selbst. Ein ping 127.0.0.1 prüft, ob der TCP/IP-Stapel des eigenen Rechners läuft – ganz ohne Netzwerkkabel."],
]

var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 404
	for p in POSTER:
		_poster(p)


func _poster(d: Array) -> void:
	var c := Clickable.new()
	c.position = d[0]
	c.rotation_degrees.y = d[1]
	add_child(c)
	var g: Vector2 = d[2]
	var stil: String = d[3]
	var titel: String = d[4]
	var text: String = d[5]
	c.display_name = "Poster „%s“" % (titel if titel != "" else "127.0.0.1")
	c.inspect_text = "%s\n\n%s" % [text.replace("\n", " "), d[6]]
	c.prompt_cb = func(_p): return c.display_name
	Build.collider(c, Vector3(g.x, g.y, 0.02), Vector3(0, 0, 0.01))
	var dunkel := stil == "dunkel"
	match stil:
		"schild":
			# Emailleschild in Hausfarbe
			Build.box(c, Vector3(g.x, g.y, 0.008), Vector3(0, 0, 0.004), Color(0.3, 0.42, 0.58))
			Build.box(c, Vector3(g.x - 0.03, g.y - 0.03, 0.002), Vector3(0, 0, 0.009), Color(0.92, 0.92, 0.9))
			Build.box(c, Vector3(g.x - 0.05, g.y - 0.05, 0.002), Vector3(0, 0, 0.0095), Color(0.3, 0.42, 0.58))
			Build.label(c, text, Vector3(0, 0, 0.012), 34, Color(1, 1, 1), 0.0011)
			return
		_:
			# Wechselrahmen: dünne Alu-Leiste, Papier, beim dunklen Poster schwarzer Grund
			Build.box(c, Vector3(g.x + 0.02, g.y + 0.02, 0.012), Vector3(0, 0, 0.006), Color(0.6, 0.62, 0.64))
			Build.box(c, Vector3(g.x, g.y, 0.002), Vector3(0, 0, 0.013), Color(0.06, 0.06, 0.07) if dunkel else Color(0.97, 0.96, 0.93))
	if dunkel:
		# Motivationsposter-Format: Bild oben mit weißem Rand, großer Titel, Spruch darunter
		var bild := Vector2(g.x - 0.14, g.y * 0.5)
		var by := g.y / 2 - 0.07 - bild.y / 2
		Build.box(c, Vector3(bild.x + 0.012, bild.y + 0.012, 0.001), Vector3(0, by, 0.0145), Color(0.9, 0.9, 0.9))
		Build.box(c, Vector3(bild.x, bild.y, 0.001), Vector3(0, by, 0.0155), Color(0.2, 0.22, 0.26))
		_kabelsalat(c, Vector3(0, by, 0.016), bild)
		Build.label(c, titel, Vector3(0, by - bild.y / 2 - 0.07, 0.016), 64, Color(1, 1, 1), 0.0011)
		Build.label(c, text, Vector3(0, by - bild.y / 2 - 0.2, 0.016), 40, Color(0.85, 0.85, 0.85), 0.0009)
		return
	# Helles Poster: Farbband mit Titel, Text, kleines Bildmotiv
	var farbe: Color = [Color(0.3, 0.42, 0.58), Color(0.85, 0.45, 0.15), Color(0.25, 0.55, 0.35), Color(0.6, 0.25, 0.45)][absi(hash(titel)) % 4]
	Build.box(c, Vector3(g.x, 0.08, 0.001), Vector3(0, g.y / 2 - 0.04, 0.0145), farbe)
	Build.label(c, titel.to_upper(), Vector3(0, g.y / 2 - 0.04, 0.0155), 48, Color(1, 1, 1), 0.0011)
	var tl := Build.label(c, text, Vector3(0, 0.0 if g.y > 0.7 else -0.01, 0.0155), 36, Color(0.12, 0.12, 0.15), 0.0009)
	tl.width = (g.x - 0.06) / 0.0009
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	match titel:
		"IT-Support":
			_einschaltsymbol(c, Vector3(0, -g.y / 2 + 0.1, 0.015), farbe)
		"Der UDP-Witz":
			# Ein Paket fliegt los, eines geht verloren
			Build.box(c, Vector3(0.05, 0.035, 0.002), Vector3(-0.2, -g.y / 2 + 0.06, 0.015), farbe)
			Build.box(c, Vector3(0.12, 0.004, 0.001), Vector3(-0.1, -g.y / 2 + 0.06, 0.015), farbe)
			var weg := Build.box(c, Vector3(0.05, 0.035, 0.002), Vector3(0.16, -g.y / 2 + 0.05, 0.015), farbe)
			weg.rotation_degrees.z = -25
			weg.material_override = Build.glow(Color(farbe.r, farbe.g, farbe.b, 0.35), false)


## Bild für das Kabelmanagement-Poster: bunte, kreuz und quer liegende Kabel vor einem Switch.
func _kabelsalat(c: Node3D, mitte: Vector3, bild: Vector2) -> void:
	Build.box(c, Vector3(bild.x * 0.8, 0.05, 0.001), mitte + Vector3(0, bild.y * 0.3, 0.0005), Color(0.12, 0.12, 0.13))
	for i in 8:
		Build.box(c, Vector3(0.022, 0.014, 0.001), mitte + Vector3(-bild.x * 0.35 + i * bild.x * 0.1, bild.y * 0.3, 0.001), Color(0.35, 0.35, 0.38))
	var farben := [Color(0.2, 0.45, 0.9), Color(0.95, 0.8, 0.1), Color(0.9, 0.25, 0.2), Color(0.3, 0.75, 0.35), Color(0.95, 0.95, 0.95), Color(0.95, 0.55, 0.15)]
	for i in 22:
		var k := Build.box(c, Vector3(_rng.randf_range(0.12, 0.4), 0.007, 0.001),
			mitte + Vector3(_rng.randf_range(-bild.x * 0.3, bild.x * 0.3), _rng.randf_range(-bild.y * 0.42, bild.y * 0.22), 0.001 + i * 0.0001),
			farben[i % farben.size()])
		k.rotation_degrees.z = _rng.randf_range(-80, 80)


## Ein/Aus-Symbol (IEC 60417-5009): Kreis mit Lücke oben und senkrechtem Strich.
func _einschaltsymbol(c: Node3D, p: Vector3, farbe: Color) -> void:
	for i in 14:
		var w := deg_to_rad(40 + i * 20.0)
		var seg := Build.box(c, Vector3(0.014, 0.006, 0.001), p + Vector3(sin(w), cos(w), 0) * 0.04, farbe)
		seg.rotation.z = -w + PI / 2
	Build.box(c, Vector3(0.007, 0.045, 0.001), p + Vector3(0, 0.025, 0), farbe)
