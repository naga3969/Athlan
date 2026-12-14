# version 0.3.0
extends SceneTree
## Lanceur de tests sans dépendance.
##   godot --headless --path game -s res://tests/run_tests.gd
##   godot --headless --path game -s res://tests/run_tests.gd -- test_inventaire
##   godot --headless --path game -s res://tests/run_tests.gd -- inventaire::test_poids
## Après `--`, chaque filtre choisit un fichier (« test_inventaire », « test_inventaire.gd » ou
## « inventaire ») et, après `::`, un seul test de ce fichier. Sans filtre, tout passe.
## Code de sortie 0 = tout passe, 1 = au moins un échec.
##
## Un fichier qui ne se charge pas (erreur de syntaxe) compte comme un échec au lieu de figer le
## lanceur (O-1). Un test qui dure plus de TEST_TIMEOUT_S secondes arrête tout, en le nommant.

const TEST_SLOT := "user://essai_sauvegarde.json"
const TEST_AUTO := "user://essai_sauvegarde_auto.json"
## Délai d'un seul test : le plus long dure quelques secondes.
const TEST_TIMEOUT_S := 120

var _passed := 0
var _failed := 0
## Test en cours (« fichier :: méthode ») et heure limite, surveillés dans `_process`.
var _current := ""
var _deadline_ms := 0


func _initialize() -> void:
	_run.call_deferred()


## Chien de garde : appelé à chaque image, même quand le test attend (await).
func _process(_delta: float) -> bool:
	if _current != "" and Time.get_ticks_msec() > _deadline_ms:
		print("  DÉLAI %s (plus de %d s) : arrêt" % [_current, TEST_TIMEOUT_S])
		print("\n%d réussi(s), %d échec(s), arrêté sur un délai dépassé" % [_passed, _failed + 1])
		quit(1)
		_current = ""
	return false


## Filtres de la ligne de commande : { fichier.gd: [méthodes] } (liste vide = toutes).
static func parse_filters(args: PackedStringArray) -> Dictionary:
	var filters := {}
	for a in args:
		var parts := a.split("::", false, 1)
		if parts.is_empty():
			continue
		var f := parts[0].strip_edges()
		if not f.ends_with(".gd"):
			f += ".gd"
		if not f.begins_with("test_"):
			f = "test_" + f
		var methods: Array = filters.get(f, [])
		if parts.size() > 1:
			methods.append(parts[1].strip_edges())
		elif not filters.has(f):
			methods = []
		filters[f] = methods
	return filters


func _fail(label: String, msg: String) -> void:
	_failed += 1
	print("  ÉCHEC %s" % label)
	print("        - " + msg)


func _run() -> void:
	# Les tests ne touchent pas aux sauvegardes du joueur (M3-5 : sauvegarde auto aux portes).
	SaveGame.slot_path = TEST_SLOT
	SaveGame.auto_path = TEST_AUTO
	var filters := parse_filters(OS.get_cmdline_user_args())
	var files: Array[String] = []
	for f in DirAccess.get_files_at("res://tests"):
		if f.begins_with("test_") and f.ends_with(".gd") and f != "test_case.gd":
			if filters.is_empty() or filters.has(f):
				files.append(f)
	files.sort()
	for f in filters:
		if not files.has(f):
			_fail(f, "aucun fichier de test de ce nom dans game/tests")
	for f in files:
		var script := load("res://tests/" + f) as GDScript
		if script == null or not script.can_instantiate():
			_fail(f, "le fichier ne se charge pas (erreur de syntaxe ? voir SCRIPT ERROR plus haut)")
			continue
		var suite := script.new() as TestCase
		if suite == null:
			_fail(f, "le fichier ne décrit pas un TestCase (extends TestCase)")
			continue
		root.add_child(suite)
		var wanted: Array = filters.get(f, [])
		var found: Array = []
		for m in suite.get_method_list():
			var method: String = m["name"]
			if not method.begins_with("test_"):
				continue
			if not wanted.is_empty() and not wanted.has(method):
				continue
			found.append(method)
			suite._errors = []
			_current = "%s :: %s" % [f, method]
			_deadline_ms = Time.get_ticks_msec() + TEST_TIMEOUT_S * 1000
			await Callable(suite, method).call()
			_current = ""
			if suite._errors.is_empty():
				_passed += 1
				print("  OK    %s :: %s" % [f, method])
			else:
				_failed += 1
				print("  ÉCHEC %s :: %s" % [f, method])
				for e in suite._errors:
					print("        - " + e)
		for w in wanted:
			if not found.has(w):
				_fail("%s :: %s" % [f, w], "aucun test de ce nom dans le fichier")
		suite.queue_free()
		await process_frame
	print("\n%d réussi(s), %d échec(s)" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
