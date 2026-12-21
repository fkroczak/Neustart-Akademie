class_name Interactable
extends StaticBody3D
## Basisklasse für alles, was der Spieler anvisieren und benutzen kann.

var display_name := ""
## true = Taste gedrückt halten löst hold_complete() aus (z. B. Power-Taste 4 s).
var supports_hold := false
## Wurde schon einmal per Nahansicht inspiziert (kostet einmalig Zeit).
var inspected := false


func get_prompt(_player) -> String:
	return display_name


func interact(_player) -> void:
	pass


func interact_alt(_player) -> void:
	pass


func hold_complete(_player) -> void:
	pass


func get_inspect_text() -> String:
	return display_name
