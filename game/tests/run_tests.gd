# version 0.2.0
extends SceneTree
## Lanceur de tests sans dépendance.
##   godot --headless --path game -s res://tests/run_tests.gd
## Code de sortie 0 = tout passe, 1 = au moins un échec.

const TEST_SLOT := "user://essai_sauvegarde.json"
const TEST_AUTO := "user://essai_sauvegarde_auto.json"

var _passed := 0
var _failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# Les tests ne touchent pas aux sauvegardes du joueur (M3-5 : sauvegarde auto aux portes).
	SaveGame.slot_path = TEST_SLOT
	SaveGame.auto_path = TEST_AUTO
	var files: Array[String] = []
	for f in DirAccess.get_files_at("res://tests"):
		if f.begins_with("test_") and f.ends_with(".gd") and f != "test_case.gd":
			files.append(f)
	files.sort()
	for f in files:
		var script: GDScript = load("res://tests/" + f)
		var suite: TestCase = script.new()
		root.add_child(suite)
		for m in suite.get_method_list():
			var method: String = m["name"]
			if not method.begins_with("test_"):
				continue
			suite._errors = []
			await Callable(suite, method).call()
			if suite._errors.is_empty():
				_passed += 1
				print("  OK    %s :: %s" % [f, method])
			else:
				_failed += 1
				print("  ÉCHEC %s :: %s" % [f, method])
				for e in suite._errors:
					print("        - " + e)
		suite.queue_free()
		await process_frame
	print("\n%d réussi(s), %d échec(s)" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
