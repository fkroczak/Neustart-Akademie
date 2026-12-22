class_name Kundenkarton
extends Clickable
## Karton mit den bestellten Teilen für die Barebone-Montage (Auftrag 2.6), steht auf der Werkbank
## neben dem PC. [E] öffnet die Teileliste; ein Teil entnehmen merkt es sich in Fall1.werkzeug
## (über Montage.nehmen()). Lokal: Kartonboden bei y = 0, Mitte im Ursprung.

var montage: Montage


func _init(m: Montage) -> void:
	montage = m
	display_name = "Kundenkarton (Teile Auftrag 2.6)"


func _ready() -> void:
	var braun := Color(0.62, 0.47, 0.3)
	Build.box(self, Vector3(0.36, 0.14, 0.26), Vector3(0, 0.07, 0), braun)
	Build.box(self, Vector3(0.362, 0.004, 0.05), Vector3(0, 0.141, 0), Color(0.75, 0.68, 0.5))   # Klebeband
	var l := Build.label(self, "Auftrag #20261222-06\nTeile Montage", Vector3(0, 0.08, -0.131), 32, Color(0.15, 0.12, 0.1), 0.0008)
	l.rotation_degrees.y = 180
	Build.collider(self, Vector3(0.36, 0.14, 0.26), Vector3(0, 0.07, 0))
	prompt_cb = func(_p): return "Kundenkarton – [E] Teil entnehmen (%d übrig)" % _uebrig().size()
	on_interact = func(_p): zeigen()
	inspect_cb = func(): return "Bestellte Teile laut Lieferschein:\n" + "\n".join(Montage.KARTON.map(func(t): return "– %s%s" % [t[0], " (entnommen)" if montage.genommen.has(t[0]) else ""])) + "\nKühler (Tower, 120-mm-Lüfter) steht schon ausgepackt neben dem PC."


func _uebrig() -> Array:
	return Montage.KARTON.filter(func(t): return not montage.genommen.has(t[0]))


func zeigen() -> void:
	var u := _uebrig()
	if u.is_empty():
		Game.msg("Der Karton ist leer – alle Teile entnommen.")
		return
	var t := ""
	var opts: Array = []
	for e in u:
		t += "%s: %s\n\n" % [e[0], e[1]]
		var teil: String = e[0]
		opts.append([teil, func():
			montage.nehmen(teil)
			Game.hud.close_dialog()])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Kundenkarton", t.strip_edges(), opts, "", "Teile entnehmen")
