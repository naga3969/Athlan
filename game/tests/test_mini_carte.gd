# version 0.1.0
extends TestCase
## Mini-carte et grande carte (M3-7).

const MAIN := preload("res://scenes/main.tscn")
## Deux cartes reliées par une troisième (aucune porte directe) : le repère passe par l'entre-deux.
const COULOIR := """
[terrain]
::::::
::::::
[objets]
......
.@....
"""


func _monde() -> Node2D:
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.load_file("res://maps/auberge.txt")
	add_child(main)
	return main


func test_image_de_la_carte() -> void:
	var m := MapData.load_file("res://maps/auberge.txt")
	var img := MiniMap.build_image(m)
	check_eq(img.get_size(), Vector2i(m.width, m.height), "un pixel par case")
	var c := MiniMap.colors()
	for k in ["grass", "dirt", "cobble", "water", "shore", "pier", "cliff", "tree", "building", "door", "floor", "wall", "hero", "target"]:
		check(c.has(k), "couleur « %s » au manifeste" % k)
	check_eq(img.get_pixel(91, 24), MiniMap.col("door"), "la porte de l'auberge se voit")
	check_eq(img.get_pixel(91, 22), MiniMap.col("building"), "l'emprise de l'auberge est dessinée")
	check_eq(img.get_pixel(30, 18), MiniMap.col("pier"), "le ponton")
	check_eq(img.get_pixel(5, 14), MiniMap.col("water"), "le large du lac")
	check_eq(img.get_pixel(0, 0), MiniMap.col("cliff"), "le plateau au nord")
	var dirt := int(AssetsDB.manifest()["terrains"]["dirt"]["id"])
	var road := Vector2i(-1, -1)
	for x in range(70, 90):
		var rc := Vector2i(x, 32)
		if m.terrain_at(rc) == dirt and not m.is_occupied(rc):
			road = rc
			break
	check(road.x >= 0 and img.get_pixelv(road) == MiniMap.col("dirt"), "la route (%s)" % road)
	var trees := 0
	for o: Dictionary in m.objects:
		if o["kind"] == "prop" and o["name"] in MiniMap.TREES and img.get_pixelv(o["cell"]) == MiniMap.col("tree_core"):
			trees += 1
	check(trees > 10, "les arbres font des taches (%d)" % trees)
	var inside := MiniMap.build_image(MapData.load_file("res://maps/auberge_salle.txt"))
	check_eq(inside.get_pixel(6, 8), MiniMap.col("door_in"), "dedans : la porte de la salle")
	check_eq(inside.get_pixel(6, 7), MiniMap.col("floor"), "dedans : le plancher")
	check_eq(inside.get_pixel(0, 0).a, 0.0, "dedans : rien hors des murs")


func test_repere_sur_la_carte_et_vers_la_porte() -> void:
	Waypoint.clear()
	var auberge := MapData.load_file("res://maps/auberge.txt")
	var salle := MapData.load_file("res://maps/auberge_salle.txt")
	check_eq(Waypoint.cell_on(auberge), Waypoint.NONE, "pas de repère : rien à montrer")
	Waypoint.set_target("auberge", Vector2i(93, 29), "Ramasser les pommes")
	check_eq(Waypoint.cell_on(auberge, Vector2i(80, 30)), Vector2i(93, 29), "sur sa carte, le repère est sa case")
	# Dans la salle, deux portes mènent dehors : la plus proche du héros est montrée.
	check_eq(Waypoint.cell_on(salle, Vector2i(6, 7)), Vector2i(6, 8), "dedans, près de l'entrée : la porte de la salle")
	check_eq(Waypoint.cell_on(salle, Vector2i(3, 13)), Vector2i(3, 14), "dans la cuisine : la porte de la cuisine")
	Waypoint.set_target("auberge_salle", Vector2i(5, 5))
	check_eq(Waypoint.cell_on(auberge, Vector2i(80, 30)), Vector2i(88, 28), "dehors, vers la salle : la porte la plus proche")
	# Une carte sans porte vers la carte du repère : rien.
	Waypoint.set_target("carte_qui_n_existe_pas", Vector2i(1, 1))
	check_eq(Waypoint.cell_on(auberge), Waypoint.NONE, "pas de chemin : pas de repère")
	# Chemin en deux portes : auberge → salle → couloir (porte ajoutée à la main).
	var couloir := MapData.parse(COULOIR)
	couloir.id = "couloir"
	Waypoint._doors["couloir"] = {Vector2i(1, 0): {"map": "auberge_salle", "door": Vector2i(6, 8)}}
	var salle_doors: Dictionary = Waypoint.doors_of("auberge_salle").duplicate()
	salle_doors[Vector2i(9, 3)] = {"map": "couloir", "door": Vector2i(1, 0)}
	Waypoint._doors["auberge_salle"] = salle_doors
	Waypoint.set_target("couloir", Vector2i(4, 1))
	check_eq(Waypoint._first_doors("auberge"), [Vector2i(91, 24), Vector2i(88, 28)] as Array[Vector2i], "deux portes de l'auberge mènent à la salle, puis au couloir")
	Waypoint._doors.clear()
	Waypoint.clear()
	check(Waypoint.parse_arg("auberge:93,29") and Waypoint.cell == Vector2i(93, 29), "--waypoint lu")
	check(not Waypoint.parse_arg("auberge 93,29"), "--waypoint mal écrit refusé")
	Waypoint.clear()


func test_mini_carte_en_jeu() -> void:
	Waypoint.clear()
	var main := _monde()
	await frames(3)
	var mm: MiniMap = main.mini_map
	check(mm != null and mm.small.visible, "la mini-carte est affichée")
	main.hero.position = main.map.cell_to_feet(Vector2i(80, 30))
	await frames(1)
	var hero_p: Vector2 = mm.small_point(Vector2i(80, 30))["pos"]
	check(mm.frame.grow(-MiniMap.INSET).has_point(hero_p), "le héros est dans le cadre")
	var mid := mm.frame.get_center()
	check(absf(hero_p.x - mid.x) <= 2, "le héros est au milieu, d'ouest en est (%s, %s)" % [hero_p, mid])
	# La carte (51 cases de haut) est moins haute que le cadre (56) : elle y est centrée.
	var v := mm.view_cells()
	check_eq(v.position.y, floorf((main.map.height - v.size.y) * 0.5), "carte moins haute que le cadre : centrée")
	main.hero.position = main.map.cell_to_feet(Vector2i(2, 30))
	check_eq(mm.view_cells().position.x, 0.0, "au bord ouest, la vue s'arrête au bord de la carte")
	main.hero.position = main.map.cell_to_feet(Vector2i(80, 30))
	Waypoint.set_target("auberge", Vector2i(93, 29))
	check_eq(mm.target_cell(), Vector2i(93, 29), "le repère est sur cette carte")
	var tp: Dictionary = mm.small_point(Vector2i(93, 29))
	check(not tp["clamped"], "13 cases à l'est : dans le cadre")
	check_eq(tp["pos"] - hero_p, Vector2(13, -1), "un pixel par case")
	Waypoint.set_target("auberge", Vector2i(6, 27))
	var far: Dictionary = mm.small_point(mm.target_cell())
	check(far["clamped"] and far["pos"].x < hero_p.x, "loin à l'ouest : une pointe au bord gauche")
	# Grande carte : M l'ouvre, le temps s'arrête, M la referme.
	mm.open()
	check(mm.is_open and main.hero.frozen and main.day_night.paused, "grande carte : héros figé, temps arrêté")
	await get_tree().process_frame
	await get_tree().process_frame
	check(mm.big_scale() >= 3, "la carte entière tient, au moins 3 px par case (%d)" % mm.big_scale())
	check(mm.placed_labels.size() >= 5, "des noms de repères sont écrits (%s)" % ", ".join(mm.placed_labels))
	mm.close()
	check(not mm.is_open and not main.hero.frozen and not main.day_night.paused, "refermée : tout repart")
	# Pas de grande carte par-dessus l'inventaire.
	main.inventory_screen.open()
	check(not mm._may_open(), "pas de carte par-dessus l'inventaire")
	main.inventory_screen.close()
	Waypoint.clear()
	main.queue_free()
