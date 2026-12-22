class_name EsdArmband
extends Clickable
## ESD-Erdungsarmband einer Werkbank: liegt auf der ESD-Matte, Spiralkabel zum Erdungspunkt (Druckknopf
## an der Vorderkante). Mit 1-MΩ-Schutzwiderstand, wie in der EPA üblich (DIN EN 61340-5-1).
## [E] legt es an bzw. ab. Entfernt sich der Spieler weiter als das Spiralkabel reicht, löst es sich.
## Lokal (als Kind einer Werkbank): Ursprung auf der Matte, y = 0 = Mattenoberkante.

## Reichweite des Spiralkabels (gestreckt) in Metern
const REICHWEITE := 1.8

## Trägt der Spieler gerade ein geerdetes Armband? Nur eins im Spiel, daher statisch.
static var angelegt := false
static var _traeger: EsdArmband = null

var _band: MeshInstance3D
var _kabel: Array = []


func _ready() -> void:
	display_name = "ESD-Armband"
	Build.collider(self, Vector3(0.09, 0.04, 0.09), Vector3(0, 0.02, 0))
	_band = Build.cylinder(self, 0.032, 0.014, Vector3(0, 0.007, 0), Color(0.15, 0.3, 0.75))
	Build.cylinder(self, 0.012, 0.016, Vector3(0, 0.008, 0.03), Color(0.7, 0.72, 0.75))
	# Spiralkabel bis zum Erdungspunkt an der Vorderkante (Druckknopf)
	for i in 8:
		var k := Build.cylinder(self, 0.008, 0.003, Vector3(0.0, 0.004, 0.06 + i * 0.012), Color(0.1, 0.1, 0.12))
		k.rotation_degrees.x = 70
		_kabel.append(k)
	Build.box(self, Vector3(0.025, 0.012, 0.03), Vector3(0, 0.006, 0.16), Color(0.85, 0.75, 0.1))
	var l := Build.label(self, "ESD", Vector3(0, 0.0135, 0.16), 24, Color(0.1, 0.1, 0.1), 0.0004)
	l.rotation_degrees.x = -90
	prompt_cb = func(_p): return "ESD-Armband – [E] %s" % ("ablegen" if _traeger == self else "anlegen")
	on_interact = func(_p): umschalten()
	inspect_text = "ESD-Erdungsarmband mit Spiralkabel zum Erdungspunkt der Werkbank.\nEin 1-MΩ-Widerstand im Kabel leitet statische Ladung langsam ab und schützt dich bei Berührung mit Spannung.\nVor jedem Griff ins Gehäuse anlegen; vorher das Gerät vom Netz trennen."


static func zuruecksetzen() -> void:
	angelegt = false
	_traeger = null
	EsdLadung.zuruecksetzen()


func umschalten() -> void:
	if _traeger == self:
		ablegen("ESD-Armband abgelegt.")
		return
	if _traeger != null:
		_traeger.ablegen("")
	angelegt = true
	_traeger = self
	_band.visible = false
	Game.add_time(10, "esd")
	if Game.fall:
		Game.fall.log_event("ESD-Armband angelegt")
	Game.msg("ESD-Armband angelegt und geerdet. Du kannst jetzt Bauteile berühren.")


func ablegen(meldung: String) -> void:
	angelegt = false
	_traeger = null
	_band.visible = true
	if Game.fall:
		Game.fall.log_event("ESD-Armband abgelegt")
	if meldung != "":
		Game.msg(meldung)


func _process(_d: float) -> void:
	if _traeger == self and Game.player and Game.player.global_position.distance_to(global_position) > REICHWEITE:
		ablegen("Zu weit weg – das ESD-Armband ist vom Handgelenk gerutscht und liegt wieder auf der Werkbank.")
