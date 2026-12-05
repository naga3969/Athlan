# version 0.1.0
# Déclare les actions clavier en code (plus lisible en diff que project.godot).
# Touches physiques (position sur le clavier) : WASD en QWERTY = ZQSD en AZERTY.
# Flèches également. T = changer le moment de la journée.
extends Node

const BINDINGS := {
	"move_up": [KEY_UP, KEY_W],
	"move_down": [KEY_DOWN, KEY_S],
	"move_left": [KEY_LEFT, KEY_A],
	"move_right": [KEY_RIGHT, KEY_D],
	"cycle_time": [KEY_T],
}


func _enter_tree() -> void:
	for action: String in BINDINGS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key: int in BINDINGS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)
