# version 0.10.0
# Déclare les actions clavier en code (plus lisible en diff que project.godot).
# Touches physiques (position sur le clavier) : WASD en QWERTY = ZQSD en AZERTY.
# Flèches également. T = changer le moment de la journée.
# B = menu de débogage (provisoire, demande d'Antoine du 2026-12-05 ; remplace F1 et ²).
# E = interagir (M2-2 ; même place sur AZERTY et QWERTY). Le clic gauche est lu par Interaction.
# Tab ou I = inventaire (M3-2, Tab demandé par Antoine le 2026-12-07) ; X = jeter l'objet choisi.
# R = tout prendre dans un coffre (M3-3).
# M = grande carte (M3-7, proposé). M n'est pas à la même place en AZERTY (à droite du L) qu'en
# QWERTY (à droite du N) : les deux touches physiques ouvrent la carte.
# J = journal des quêtes (M3-6) ; H = masquer ou montrer la quête choisie dans le journal (Q26).
# L = grands livres (M4-11a, Q51).
# Espace = lancer, ferrer (pêche, M4-6a).
# J, H et L sont à la même place en AZERTY et en QWERTY.
extends Node

const BINDINGS := {
	"move_up": [KEY_UP, KEY_W],
	"move_down": [KEY_DOWN, KEY_S],
	"move_left": [KEY_LEFT, KEY_A],
	"move_right": [KEY_RIGHT, KEY_D],
	"cycle_time": [KEY_T],
	"debug_menu": [KEY_B],
	"interact": [KEY_E],
	"inventory": [KEY_TAB, KEY_I],
	"drop_item": [KEY_X],
	"take_all": [KEY_R],
	"map": [KEY_M, KEY_SEMICOLON],
	"journal": [KEY_J],
	"hide_quest": [KEY_H],
	"books": [KEY_L],
	"fish": [KEY_SPACE],
}


func _enter_tree() -> void:
	for action: String in BINDINGS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key: int in BINDINGS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)
