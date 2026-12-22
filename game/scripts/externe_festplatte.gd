class_name ExterneFestplatte
extends RefCounted
## Externe USB-Festplatte eines Kunden, die ein Fall an eine freie USB-A-Buchse des Gaming-PC stecken lässt
## (über die Fall-Hooks `usb_prompt()`/`usb_aktion()`). Baut den Stecker mit Kabelstück an der Buchse; der Stecker
## ragt nach +Z aus dem Gerät (Port-Konvention). Erstmals für Auftrag 2.8 (Systemabbild auf der Platte).

var name := "Externe Festplatte"
var beschreibung := ""
var port: Port = null
var _knoten: Clickable = null


static func neu(name_: String, beschreibung_: String) -> ExterneFestplatte:
	var e := ExterneFestplatte.new()
	e.name = name_
	e.beschreibung = beschreibung_
	return e


func angeschlossen() -> bool:
	return port != null and is_instance_valid(port)


## Prompt für eine Buchse; hat = Platte liegt beim Spieler (Fall1.werkzeug).
func prompt(p: Port, hat: bool) -> String:
	if p == port:
		return "%s an %s – [E] abziehen" % [name, p.label_text]
	if p.port_type == "usb_a" and port == null and hat:
		return "%s (frei) – [E] %s anschließen" % [p.label_text, name]
	return ""


func aktion(p: Port, hat: bool) -> bool:
	if p == port:
		abziehen()
		return true
	if prompt(p, hat) == "":
		return false
	port = p
	_knoten = Clickable.new()
	_knoten.display_name = "USB-Kabel: " + name
	p.add_child(_knoten)
	Build.box(_knoten, Vector3(0.016, 0.008, 0.03), Vector3(0, 0, 0.016), Color(0.1, 0.1, 0.11))
	Build.box(_knoten, Vector3(0.012, 0.0045, 0.008), Vector3(0, 0, -0.002), Color(0.75, 0.76, 0.78))
	Build.cylinder(_knoten, 0.0025, 0.08, Vector3(0, 0, 0.07), Color(0.1, 0.1, 0.11), true)
	Build.collider(_knoten, Vector3(0.022, 0.012, 0.04), Vector3(0, 0, 0.018))
	_knoten.prompt_cb = func(_pl): return "%s an %s – [E] abziehen" % [name, p.label_text]
	_knoten.on_interact = func(_pl): abziehen()
	_knoten.inspect_text = beschreibung
	Game.add_time(5)
	if Game.fall:
		Game.fall.log_event("%s angeschlossen: %s" % [name, p.label_text])
	Game.msg("%s angeschlossen (%s)." % [name, p.label_text])
	return true


func abziehen() -> void:
	if is_instance_valid(_knoten):
		_knoten.queue_free()
	_knoten = null
	port = null
	Game.add_time(3)
	if Game.fall:
		Game.fall.log_event("%s abgezogen" % name)
