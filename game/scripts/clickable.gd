class_name Clickable
extends Interactable
## Interactable, dessen Verhalten per Callables verdrahtet wird.

var prompt_cb: Callable
var on_interact: Callable
var on_alt: Callable
var on_hold: Callable
var inspect_cb: Callable
var inspect_text := ""


func get_prompt(player) -> String:
	if prompt_cb.is_valid():
		return prompt_cb.call(player)
	return display_name


func interact(player) -> void:
	if on_interact.is_valid():
		on_interact.call(player)


func interact_alt(player) -> void:
	if on_alt.is_valid():
		on_alt.call(player)


func hold_complete(player) -> void:
	if on_hold.is_valid():
		on_hold.call(player)


func get_inspect_text() -> String:
	if inspect_cb.is_valid():
		return inspect_cb.call()
	return inspect_text if inspect_text != "" else display_name
