# version 0.1.0
extends TestCase
## Toitures (M1-5) : toit de face pour l'auberge, pignon pour la maison (Q11),
## et toit qui s'efface quand le héros passe derrière.

const MAIN := preload("res://scenes/main.tscn")

## Maison de 4 × 3 cases ancrée en (4, 6) : emprise colonnes 3 à 6, lignes 4 à 6.
## Les lignes 0 à 3 sont libres : on peut passer derrière.
const RUE := """
[terrain]
..........
..........
..........
..........
..........
..........
..........
..........
..........
[objets]
..........
..........
..........
..........
..........
..........
....H.....
..........
....@.....
"""


func _monde() -> Node2D:
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.parse(RUE)
	add_child(main)
	return main


func test_formes_et_matieres_au_manifeste() -> void:
	var inn := AssetsDB.building("inn")
	var house := AssetsDB.building("house")
	check_eq(inn.get("roof_kind"), "front", "l'auberge, bâtiment important, montre son toit de face")
	check_eq(house.get("roof_kind"), "gable", "la maison montre son pignon")
	check_eq(inn.get("roof_material"), "shingle", "auberge : bardeaux de mélèze")
	check_eq(house.get("roof_material"), "sod", "maison : toit végétalisé")
	for d: Dictionary in [inn, house]:
		var rr: Array = d.get("roof_rect", [])
		check(rr.size() == 4 and rr[2] > 0 and rr[3] > 0, "rectangle du toit au manifeste")
		if rr.size() == 4:
			## le toit est au-dessus de la façade : il ne descend pas jusqu'au sol
			check(rr[1] + rr[3] < -40, "le toit doit être en haut du bâtiment (bas à %d)" % (rr[1] + rr[3]))
			check(rr[2] >= d["cells"][0] * 16, "le toit couvre toute la largeur")


func test_le_toit_cache_seulement_ce_qui_est_derriere() -> void:
	var main := _monde()
	await frames(2)
	var house: Building = main.world.get_node("House")
	var pivot := house.position
	check(house.roof_hides(pivot + Vector2(0, -52)), "juste derrière la maison, le héros est sous le toit")
	check(house.roof_hides(pivot + Vector2(0, -20)), "dans la maison (passe-muraille), le toit s'efface")
	check(not house.roof_hides(pivot + Vector2(0, 20)), "devant la façade, le toit reste")
	check(not house.roof_hides(pivot + Vector2(0, -400)), "loin derrière, le toit reste")
	check(not house.roof_hides(pivot + Vector2(120, -52)), "à côté de la maison, le toit reste")
	main.queue_free()


func test_le_toit_s_efface_et_revient() -> void:
	var main := _monde()
	await frames(2)
	var house: Building = main.world.get_node("House")
	check_eq(house.roof.modulate.a, 1.0, "toit opaque au départ (héros devant)")
	## le héros se glisse derrière la maison (ligne 3, au-dessus de l'emprise)
	main.hero.position = Vector2(4 * 16 + 8, 3 * 16 + 12)
	await frames(60)
	check(house.roof_hides(main.hero.position), "le héros est derrière la maison (y=%.1f)" % main.hero.position.y)
	check(house.roof.modulate.a <= Building.ROOF_HIDDEN_ALPHA + 0.01, "le toit doit s'effacer (a=%.2f)" % house.roof.modulate.a)
	check_eq(house.walls.modulate.a, 1.0, "les murs restent opaques")
	## il revient devant
	main.hero.position = Vector2(4 * 16 + 8, 8 * 16 + 8)
	await frames(60)
	check_eq(house.roof.modulate.a, 1.0, "le toit revient quand le héros est ressorti")
	main.queue_free()
