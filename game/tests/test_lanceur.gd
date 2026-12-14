# version 0.1.0
extends TestCase
## Le lanceur de tests lui-même (O-1, O-2) : filtres de la ligne de commande, attente d'images.

const RUNNER := preload("res://tests/run_tests.gd")

var _images := 0


func _tick() -> void:
	_images += 1


func test_filtres_de_la_ligne_de_commande() -> void:
	check_eq(RUNNER.parse_filters(PackedStringArray()), {}, "sans filtre : tout")
	check_eq(RUNNER.parse_filters(PackedStringArray(["test_inventaire.gd"])),
		{"test_inventaire.gd": []}, "nom complet du fichier")
	check_eq(RUNNER.parse_filters(PackedStringArray(["inventaire"])),
		{"test_inventaire.gd": []}, "nom court : « test_ » et « .gd » ajoutés")
	check_eq(RUNNER.parse_filters(PackedStringArray(["inventaire::test_a", "test_inventaire::test_b"])),
		{"test_inventaire.gd": ["test_a", "test_b"]}, "deux tests d'un même fichier")
	check_eq(RUNNER.parse_filters(PackedStringArray(["temps", "coffres::test_x"])),
		{"test_temps.gd": [], "test_coffres.gd": ["test_x"]}, "deux fichiers, l'un entier")


## Après une image lente, des pas de physique s'enchaînent sans `_process` : `idle_frames`
## attend de vraies images (cause du test du feu instable, O-2).
func test_idle_frames_attend_des_images() -> void:
	get_tree().process_frame.connect(_tick)
	await get_tree().process_frame
	OS.delay_msec(150)
	_images = 0
	await idle_frames(3)
	check(_images >= 3, "trois images passées après une image lente (%d)" % _images)
	get_tree().process_frame.disconnect(_tick)
