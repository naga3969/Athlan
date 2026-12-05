# version 0.1.0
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


func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame
