# version 0.2.0
class_name TestCase
extends Node
## Base des tests : chaque méthode test_* est appelée par tests/run_tests.gd.
## Une méthode peut attendre des frames (await) : le lanceur attend sa fin.

var _errors: PackedStringArray = []


func check(cond: bool, msg: String) -> void:
	if not cond:
		_errors.append(msg)


func check_eq(actual, expected, msg: String) -> void:
	if actual != expected:
		_errors.append("%s (obtenu %s, attendu %s)" % [msg, str(actual), str(expected)])


## Attend `n` pas de physique. Après une image lente, plusieurs pas de physique s'enchaînent
## sans aucun `_process` entre eux (jusqu'à 8) : pour voir bouger ce qui vit dans `_process`
## (feu qui vacille, animation, horloge), attendre plutôt `idle_frames`.
func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


## Attend `n` images (`_process` de chaque nœud appelé `n` fois) : sûr même sur une machine
## chargée, contrairement à `frames` (O-2).
func idle_frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame
