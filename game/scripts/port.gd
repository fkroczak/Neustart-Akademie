class_name Port
extends Interactable
## Eine Buchse an einem Gerät. Lokale +Z-Achse zeigt aus dem Gerät heraus.

var port_type := ""      ## Steckertyp, der hineinpasst (z. B. "hdmi", "c13")
var label_text := ""
var device: Node = null
var video := false       ## liefert/empfängt Bildsignal
var info := ""
var plug = null          ## eingesteckter Plug oder null


func accepts(p) -> bool:
	return p.connector == port_type


func try_insert(p, full := true) -> bool:
	if plug != null:
		Game.msg("%s ist bereits belegt." % label_text)
		return false
	if not accepts(p):
		Game.msg("Passt nicht: %s lässt sich nicht in %s stecken." % [p.label_text, label_text])
		Game.add_time(5)
		return false
	p.insert_into(self, full)
	return true


func get_prompt(player) -> String:
	if plug:
		return plug.get_prompt(player)
	if player.held_plug:
		return "[E] %s einstecken in: %s" % [player.held_plug.label_text, label_text]
	return label_text + " (frei)"


func interact(player) -> void:
	if plug:
		plug.interact(player)
		return
	if player.held_plug == null:
		Game.msg("%s – frei. Nimm zuerst einen passenden Stecker in die Hand." % label_text)
		return
	var p = player.held_plug
	if try_insert(p, true):
		player.held_plug = null


func interact_alt(player) -> void:
	if plug:
		plug.interact_alt(player)


func get_inspect_text() -> String:
	var t := label_text
	if info != "":
		t += "\n" + info
	if plug:
		t += "\n\nEingesteckt: " + plug.get_inspect_text()
	else:
		t += "\n\nZustand: frei"
	return t
