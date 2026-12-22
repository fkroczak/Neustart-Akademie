class_name Lernkarten
extends CanvasLayer
## Lernkarten-Quiz für die Wissens-Stationen der Praktikumsmappe (RAID, SSD/HDD, TCP/UDP): zeigt je Frage
## mehrere Antworten, der Spieler wählt; richtig führt zur nächsten Karte, nach allen Karten ist die Station
## erledigt. Oberfläche über der Praktikumsmappe. Fragensätze als static, damit sie headless prüfbar sind.

const C_OK := Color(0.5, 0.82, 0.45)
const C_NEIN := Color(0.9, 0.45, 0.4)

## Fragensätze: set-id -> Array aus {frage, optionen:[...], richtig:int}.
const SETS := {
	"raid": [
		{"frage": "Welches RAID bietet keine Ausfallsicherheit, nur mehr Tempo?",
			"optionen": ["RAID 0", "RAID 1", "RAID 5", "RAID 6"], "richtig": 0},
		{"frage": "Wie viele Platten dürfen bei RAID 6 gleichzeitig ausfallen?",
			"optionen": ["keine", "eine", "zwei", "drei"], "richtig": 2},
		{"frage": "Was beschreibt RAID 1?",
			"optionen": ["Striping ohne Redundanz", "Spiegelung auf zwei Platten", "Parität über eine Platte", "nur aneinandergereihte Platten"], "richtig": 1},
		{"frage": "Was gilt für JBOD?",
			"optionen": ["doppelte Parität", "Spiegelung", "keine Redundanz, Platten nur aneinandergereiht", "verteilt Parität"], "richtig": 2},
		{"frage": "Womit sichert RAID 5 die Daten ab?",
			"optionen": ["mit Parität, über die Platten verteilt", "mit einem vollständigen Spiegel", "gar nicht", "mit zwei Paritätsplatten"], "richtig": 0},
	],
	"ssd": [
		{"frage": "Welche Aussage über SSDs stimmt?",
			"optionen": ["haben rotierende Scheiben", "haben keine beweglichen Teile", "brauchen einen Spindelmotor", "arbeiten magnetisch"], "richtig": 1},
		{"frage": "Worauf speichert eine HDD die Daten?",
			"optionen": ["in Flash-Zellen", "magnetisch auf rotierenden Scheiben", "im Arbeitsspeicher", "optisch"], "richtig": 1},
		{"frage": "Was macht NCQ?",
			"optionen": ["verschlüsselt die Platte", "ordnet Zugriffe effizient an", "spiegelt Daten", "kühlt die Platte"], "richtig": 1},
		{"frage": "Warum sind NAS-Festplatten besonders?",
			"optionen": ["sie sind optisch", "für Dauerbetrieb und Vibration im Verbund ausgelegt", "sie sind langsamer als Disketten", "sie brauchen keinen Strom"], "richtig": 1},
		{"frage": "Ein Vorteil von SSD gegenüber HDD?",
			"optionen": ["billiger pro Terabyte", "schneller und robuster ohne Mechanik", "unbegrenzt beschreibbar", "lauter"], "richtig": 1},
	],
	"tcpudp": [
		{"frage": "Welches Protokoll bestätigt empfangene Pakete?",
			"optionen": ["UDP", "TCP", "beide gleich", "keines"], "richtig": 1},
		{"frage": "Wofür eignet sich UDP besonders?",
			"optionen": ["Dateiübertragung", "Streaming und Spiele", "Banküberweisungen", "E-Mail"], "richtig": 1},
		{"frage": "Was stimmt für TCP?",
			"optionen": ["verbindungslos", "verbindungsorientiert, sortiert und bestätigt", "verliert Pakete absichtlich", "ohne Reihenfolge"], "richtig": 1},
		{"frage": "Wofür wird TCP typischerweise genutzt?",
			"optionen": ["nur für Spiele", "Web, Mail und Dateiübertragung", "gar nicht", "nur im LAN"], "richtig": 1},
		{"frage": "Was ist ein Merkmal von UDP?",
			"optionen": ["garantierte Zustellung", "keine Garantie, dass Pakete ankommen", "baut immer eine Verbindung auf", "nummeriert jedes Paket"], "richtig": 1},
	],
}

var root: Control
var frage_label: Label
var fortschritt_label: Label
var feedback: Label
var optionen_box: VBoxContainer
## Buttons der aktuellen Karte
var optionen_btns: Array = []
var fragen: Array = []
var index := 0
var beim_fertig: Callable = Callable()
var beim_schliessen: Callable = Callable()
var _titel := "Lernkarten"


## Vor dem Hinzufügen zum Baum aufrufen: wählt den Fragensatz und den Titel.
func setze_set(set_id: String, titel: String) -> void:
	fragen = SETS.get(set_id, [])
	_titel = titel


func _ready() -> void:
	layer = 22
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = HUD._theme()
	add_child(root)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.05, 0.08, 0.8)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(shade)

	var panel := PanelContainer.new()
	var sb := HUD._sb(HUD.C_BG, Color(0.3, 0.5, 0.75, 0.9), 10, 24)
	sb.border_width_top = 4
	sb.border_color = HUD.C_ACCENT
	panel.add_theme_stylebox_override("panel", sb)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -460
	panel.offset_right = 460
	panel.offset_top = -300
	panel.offset_bottom = 300
	root.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	panel.add_child(v)
	_label(_titel.to_upper(), 28, v, Color(0.65, 0.85, 1.0))
	fortschritt_label = _label("", 15, v, HUD.C_MUTED)
	frage_label = _label("", 20, v, Color(1.0, 0.95, 0.85))
	frage_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	optionen_box = VBoxContainer.new()
	optionen_box.add_theme_constant_override("separation", 8)
	v.add_child(optionen_box)
	feedback = _label("", 16, v, HUD.C_MUTED)
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(fill)
	var unten := HBoxContainer.new()
	v.add_child(unten)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unten.add_child(sp)
	var z := _button("Schließen", unten)
	z.custom_minimum_size = Vector2(150, 44)
	z.pressed.connect(schliessen)

	_zeige_karte()


func _zeige_karte() -> void:
	for b in optionen_box.get_children():
		b.queue_free()
	optionen_btns.clear()
	feedback.text = ""
	if index >= fragen.size():
		return
	var k: Dictionary = fragen[index]
	fortschritt_label.text = "Frage %d von %d" % [index + 1, fragen.size()]
	frage_label.text = k["frage"]
	for i in k["optionen"].size():
		var b := _button(k["optionen"][i], optionen_box)
		b.custom_minimum_size = Vector2(880, 40)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(_antwort.bind(i))
		optionen_btns.append(b)


func _antwort(i: int) -> void:
	var k: Dictionary = fragen[index]
	if i == k["richtig"]:
		optionen_btns[i].modulate = Color(0.6, 1.0, 0.6)
		for b in optionen_btns:
			b.disabled = true
		feedback.text = "Richtig."
		feedback.add_theme_color_override("font_color", C_OK)
		await get_tree().create_timer(0.1).timeout
		index += 1
		if index >= fragen.size():
			_fertig()
		else:
			_zeige_karte()
	else:
		optionen_btns[i].modulate = Color(1.0, 0.7, 0.6)
		optionen_btns[i].disabled = true
		feedback.text = "Nicht richtig – versuch eine andere Antwort."
		feedback.add_theme_color_override("font_color", C_NEIN)


func _fertig() -> void:
	frage_label.text = "Alle Fragen richtig beantwortet. Station abgeschlossen."
	fortschritt_label.text = "%d von %d" % [fragen.size(), fragen.size()]
	feedback.text = ""
	if beim_fertig.is_valid():
		beim_fertig.call()


## Für Tests: direkt die richtige Antwort der aktuellen Karte wählen.
func richtige_antwort() -> int:
	return int(fragen[index]["richtig"]) if index < fragen.size() else -1


func schliessen() -> void:
	if beim_schliessen.is_valid():
		beim_schliessen.call()
	queue_free()


func _label(text: String, size: int, parent: Node, col := HUD.C_TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _button(text: String, parent: Node) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 16)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(b)
	return b
