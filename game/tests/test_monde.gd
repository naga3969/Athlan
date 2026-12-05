# version 0.2.0
extends TestCase
## Le monde se construit et se comporte : collisions, profondeur, jour/nuit.

const MAIN := preload("res://scenes/main.tscn")
const MINI := """
[terrain]
..........
..........
..........
[objets]
..........
.@...B..L.
..........
"""


func _monde() -> Node2D:
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.parse(MINI)
	add_child(main)
	return main


func test_le_heros_ne_traverse_pas_un_tonneau() -> void:
	var main := _monde()
	await frames(2)
	var barrel: Node2D = main.world.get_node("Barrel")
	main.hero.input_override = Vector2.RIGHT
	await frames(90)
	check(main.hero.position.x < barrel.position.x - 6, "le héros a traversé le tonneau (x=%.1f, tonneau=%.1f)" % [main.hero.position.x, barrel.position.x])
	check(main.hero.position.x > 40, "le héros n'a pas avancé (x=%.1f)" % main.hero.position.x)
	main.queue_free()


func test_tri_en_profondeur_actif() -> void:
	var main := _monde()
	await frames(1)
	check(main.world.y_sort_enabled, "le tri en profondeur doit être actif sur World")
	main.queue_free()


func test_lampes_suivent_la_journee() -> void:
	var main := _monde()
	await frames(2)
	var lamp: Prop = main.world.get_node("LampPost")
	check(lamp.light != null, "le lampadaire doit porter une lumière")
	main.day_night.set_phase(0)
	check(not lamp.light.enabled, "lampe éteinte le jour")
	check(not main.hero.lantern.enabled, "lanterne éteinte le jour")
	main.day_night.set_phase(2)
	check(lamp.light.enabled, "lampe allumée la nuit")
	check(main.hero.lantern.enabled, "lanterne allumée la nuit")
	main.queue_free()


## Ruisseau sur toute la largeur de la première ligne ; roseaux sur la rive.
const RIVE := """
[terrain]
>>>>>>>>>>
..........
..........
[objets]
..........
.i........
....@.....
"""


func _monde_texte(txt: String) -> Node2D:
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.parse(txt)
	add_child(main)
	return main


func test_le_heros_ne_traverse_pas_l_eau() -> void:
	var main := _monde_texte(RIVE)
	await frames(2)
	check_eq(main.water.shape_count(), 1, "une ligne d'eau = une seule forme")
	main.hero.input_override = Vector2.UP
	await frames(90)
	check(main.hero.position.y >= 16, "le héros est entré dans l'eau (y=%.1f)" % main.hero.position.y)
	check(main.hero.position.y < 30, "le héros n'a pas avancé vers l'eau (y=%.1f)" % main.hero.position.y)
	main.queue_free()


func test_on_traverse_les_roseaux() -> void:
	var main := _monde_texte(RIVE)
	await frames(2)
	var reeds: Prop = main.world.get_node("Reeds")
	check(reeds.collision_layer == 0, "les roseaux ne doivent pas bloquer le héros")
	main.queue_free()
