class_name GpuStrom
extends Node3D
## Zusatzstrom der Grafikkarte im Gaming-PC (Auftrag 2.5): 12V-2x6-Stecker (16-polig: 12 Leistungs-
## kontakte, 4 Sense-Kontakte) an der Kante zur Glasseite, versenkt in einer Aussparung des Kühlers. Die Sense-Kontakte sind beim 12V-2x6 um
## etwa 1,5 mm kürzer als die Leistungskontakte (PCI-SIG CEM 5.1, ATX 3.1): Steckt der Stecker nicht
## ganz, meldet die Karte „kein Kabel“ und startet nicht. Das Board findet dann keine Grafikausgabe
## (Debug-LED VGA, AMI-Signalton 1× lang, 3× kurz). Die Karte zeigt das mit einer roten LED am Stecker.
## Koordinaten: lokal zur Grafikkarte (Mitte des Kühlers), +Y = oben (Backplate), +X = Kante zur Glasseite, −Z = zur Gehäusefront.
## Der Stecker wird waagerecht in −X-Richtung eingesteckt; das Kabel läuft gut 35 mm gerade heraus, erst dann der Bogen.

## Stecker vollständig eingerastet
var sitzt := true
## Sichtprüfung des Steckers bei sitzendem Fehler gemacht (Befund für die Bewertung)
var befund := false
## Auftrag 2.11: Stecker des Netzteilkabels verschmort (saß nie ganz, hoher Übergangswiderstand unter Last)
var verschmort := false
## Neues Kabel aus dem Netzteil-Zubehör eingesetzt
var kabel_neu := false
## Buchse der Karte bei abgezogenem Kabel angesehen
var buchse_geprueft := false
## Verschmortes Kabel nach dem Abziehen wieder angesteckt (Falle)
var alt_wieder := false

const NEUES_KABEL := "12V-2x6-Kabel (Netzteil-Zubehör)"
## Mitte der Steckfläche an der Kartenkante
const ORT := Vector3(0.044, 0.0085, -0.085)
const BRAUN := Color(0.3, 0.17, 0.07)

var pc: GamingPC
var _stecker: MeshInstance3D
var _led: MeshInstance3D

const ROT := Color(1.0, 0.15, 0.1)


func baue(p: GamingPC) -> void:
	pc = p
	_baue_buchse()
	var c := Clickable.new()
	c.display_name = "12V-2x6-Stecker (Grafikkarte)"
	c.position = ORT + Vector3(0.012, 0, 0)
	add_child(c)
	_stecker = Build.box(c, Vector3(0.011, 0.0083, 0.0205), Vector3.ZERO, Color(0.08, 0.08, 0.09))   # sichtbar zeichnet ihn NetzteilKabel
	Build.collider(c, Vector3(0.034, 0.018, 0.03))
	c.prompt_cb = func(_p): return "12V-2x6-Stecker (Grafikkarte) – %s" % ("sitzt fest" if sitzt else "[E] bis zum Einrasten eindrücken")
	c.on_interact = func(_p): einrasten()
	c.inspect_cb = _inspect
	_led = Build.led(self, ORT + Vector3(0.0005, 0.0045, 0.014), 0.003)
	set_sitzt(true)


## Gewinkelte 16-polige Buchse auf der Platinenkante: Rahmen mit Rastnocke, 12 Leistungs- und 4 Sense-Kontakte.
func _baue_buchse() -> void:
	var b := Node3D.new()
	b.position = ORT
	add_child(b)
	var nylon := Color(0.045, 0.045, 0.05)
	# Kragen aus vier Wänden, Kammern dahinter
	Build.box(b, Vector3(0.014, 0.0012, 0.0225), Vector3(-0.003, 0.0066, 0), nylon)
	Build.box(b, Vector3(0.014, 0.0012, 0.0225), Vector3(-0.003, -0.0042, 0), nylon)
	for s in [-1.0, 1.0]:
		Build.box(b, Vector3(0.014, 0.0115, 0.0012), Vector3(-0.003, 0.0012, s * 0.0107), nylon)
	Build.box(b, Vector3(0.004, 0.011, 0.021), Vector3(-0.009, 0.0012, 0), Color(0.02, 0.02, 0.022))
	Build.box(b, Vector3(0.004, 0.0012, 0.005), Vector3(0.001, 0.0078, 0), nylon)   # Rastnocke
	var gold := Color(0.8, 0.66, 0.3)
	for r in 2:
		for i in 6:
			Build.box(b, Vector3(0.006, 0.0009, 0.0009), Vector3(-0.004, (r - 0.5) * 0.003, (i - 2.5) * 0.003), gold)
	for i in 4:
		Build.box(b, Vector3(0.0045, 0.0004, 0.0005), Vector3(-0.0048, 0.0045, (i - 1.5) * 0.002), gold)   # Sense-Kontakte, kürzer
	var l := Build.label(self, "12V-2x6  600 W", ORT + Vector3(-0.012, 0.0144, 0), 14, Color(0.8, 0.8, 0.82), 0.00016)
	l.rotation_degrees = Vector3(-90, 90, 0)


## Clickable am Stecker (die Verkabelung übernimmt Abziehen und Aufsetzen).
func stecker_clickable() -> Clickable:
	return _stecker.get_parent()


func _inspect() -> String:
	if verschmort:
		befund = true
		return "12V-2x6-Stecker des Netzteilkabels: an den äußeren Kontakten braun verfärbt und leicht angeschmolzen, riecht verbrannt. Rund 1 mm Spalt – er saß nie ganz.\nUrsache: Ein nicht ganz steckender Stecker hat einen hohen Übergangswiderstand; unter Volllast (bis 600 W, rund 50 A auf 12 V) werden die Kontakte heiß.\nVerschmorte Kabel nie weiterverwenden. Mit gezogenem Netzstecker [R] abziehen und die Buchse der Karte prüfen."
	if not sitzt:
		befund = true
	var s := "12V-2x6-Stecker, 16-polig (12 Leistungs- und 4 Sense-Kontakte), Zusatzstrom der Grafikkarte, bis 600 W.\n"
	s += "Die Sense-Kontakte sind kürzer: Nur ein ganz eingerasteter Stecker meldet der Karte, dass ein Kabel steckt.\n"
	s += "Ein halb steckender Stecker kann unter Last heiß werden – immer bis zum Klick eindrücken, kein Spalt.\n"
	if sitzt:
		s += "Zustand: eingerastet, kein Spalt zwischen Stecker und Buchse"
	else:
		s += "Zustand: NICHT eingerastet – rund 2 mm Spalt, die Rastnase steht hoch%s" % (", rote LED an der Karte leuchtet" if pc.state != OfficePC.S.OFF else "")
	return s


## Nahansicht des abgezogenen Steckers: Buchse der Grafikkarte (2.11).
func inspect_ab() -> String:
	if verschmort:
		buchse_geprueft = true
		return "Kabel abgezogen. Buchse an der Grafikkarte: Kontakte blank, Kunststoff leicht gebräunt, nicht verformt, nichts geschmolzen – die Karte kann bleiben.\nAm abgezogenen Stecker: zwei Kontakte schwarz, Gehäuse angeschmolzen. Dieses Kabel nicht wieder stecken (Ersatz: Originalkabel aus dem Netzteil-Zubehör)."
	return "12V-2x6-Stecker – abgezogen. Er hängt lose vor der Karte; zum Anstecken gerade aufsetzen und bis zum Klick eindrücken."


func tausch_moeglich() -> bool:
	return verschmort and Game.fall != null and Game.fall.werkzeug.has(NEUES_KABEL)


## Verschmortes Kabel gegen das neue tauschen (modulares Netzteil: beide Enden). Der neue Stecker hängt danach lose vor der Karte.
func kabel_tauschen() -> void:
	Game.fall.werkzeug.erase(NEUES_KABEL)
	verschmort = false
	kabel_neu = true
	Game.add_time(90)
	if pc.verkabelung:
		pc.verkabelung.gpu_stecker_farbe(false)
	if Game.fall:
		Game.fall.log_event("Verschmortes 12V-2x6-Kabel gegen das Originalkabel aus dem Netzteil-Zubehör getauscht")
	Game.msg("Altes Kabel am Netzteil und an der Karte ab, neues 12V-2x6-Kabel am Netzteil gesteckt. Jetzt an der Karte aufsetzen [E] und bis zum Klick eindrücken.")


func set_verschmort(v: bool) -> void:
	verschmort = v
	if pc and pc.verkabelung:
		pc.verkabelung.gpu_stecker_farbe(v)


func set_sitzt(s: bool) -> void:
	sitzt = s
	if s and pc and pc.verkabelung:
		pc.verkabelung.gpu_ab = false
	if _stecker:
		_stecker.position = Vector3(0.0 if s else 0.002, 0, 0)
	led_aktualisieren()


func led_aktualisieren() -> void:
	if _led:
		Build.set_led(_led, not sitzt and pc != null and pc.state != OfficePC.S.OFF, ROT)


func einrasten() -> void:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return
	pc.eingriff.emit("gpu_strom")
	if sitzt:
		Game.msg("Der 12V-2x6-Stecker sitzt bereits fest.")
		return
	set_sitzt(true)
	Game.add_time(15)
	if Game.fall:
		Game.fall.log_event("12V-2x6-Stecker der Grafikkarte eingerastet")
	Game.msg("Klick – 12V-2x6-Stecker sitzt bündig, kein Spalt mehr.")
