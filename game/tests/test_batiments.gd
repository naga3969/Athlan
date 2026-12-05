# version 0.1.0
extends TestCase
## Bâtiments modulaires pierre et bois (M1-4) : auberge (`A`) et maison (`H`).

const MAIN := preload("res://scenes/main.tscn")

## Maison de 4 × 3 cases ancrée en (4, 4) : emprise colonnes 3 à 6, lignes 2 à 4.
const RUE := """
[terrain]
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
....H.....
..........
....@.....
"""


func _monde(txt: String) -> Node2D:
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.parse(txt)
	add_child(main)
	return main


func test_batiments_au_manifeste() -> void:
	for b_name in ["inn", "house"]:
		var d := AssetsDB.building(b_name)
		check(not d.is_empty(), "bâtiment absent du manifeste : " + b_name)
		if d.is_empty():
			continue
		var w: int = d["cells"][0]
		var h: int = d["cells"][1]
		## façade assemblée travée par travée : une lettre par case de large, à chaque étage
		check_eq(String(d["ground"]).length(), w, "%s : travées du rez-de-chaussée" % b_name)
		check_eq(String(d["upper"]).length(), w, "%s : travées de l'étage" % b_name)
		check(String(d["ground"]).contains("d"), "%s : il faut une porte" % b_name)
		check_eq(Vector2(d["footprint"][2], d["footprint"][3]), Vector2(w, h) * 16.0, "%s : emprise = cases" % b_name)
		for key in ["texture", "normal", "roof", "roof_normal"]:
			var tex: Texture2D = load(d[key])
			check(tex != null, "%s : image manquante (%s)" % [b_name, key])
			if tex:
				check_eq(tex.get_size(), Vector2(d["size"][0], d["size"][1]), "%s : taille de %s" % [b_name, key])
	check(AssetsDB.building("inn")["cells"][0] > AssetsDB.building("house")["cells"][0], "l'auberge est plus large que la maison")


func test_emprise_reservee() -> void:
	var m := MapData.parse(RUE)
	check(m.errors.is_empty(), "carte valide refusée : %s" % ", ".join(m.errors))
	check_eq(MapData.building_rect("house", Vector2i(4, 4)), Rect2i(3, 2, 4, 3), "emprise de la maison")
	check(m.is_occupied(Vector2i(3, 2)) and m.is_occupied(Vector2i(6, 4)), "coins de l'emprise réservés")
	check(not m.is_occupied(Vector2i(7, 4)) and not m.is_occupied(Vector2i(4, 5)), "rien hors de l'emprise")


func test_mauvais_emplacements_signales() -> void:
	## sur l'eau
	var eau := MapData.parse("[terrain]\n......\n..~...\n......\n......\n[objets]\n......\n......\n..H...\n.....@\n")
	check(not eau.errors.is_empty(), "un bâtiment sur l'eau doit être signalé")
	## hors de la carte (l'emprise déborde en haut)
	var bord := MapData.parse("[terrain]\n......\n......\n[objets]\n..H...\n.....@\n")
	check(not bord.errors.is_empty(), "un bâtiment hors de la carte doit être signalé")
	## un tonneau dans les murs
	var tonneau := MapData.parse("[terrain]\n......\n......\n......\n......\n[objets]\n..B...\n......\n..H...\n.....@\n")
	check(not tonneau.errors.is_empty(), "un objet dans un bâtiment doit être signalé")


func test_le_heros_bute_sur_la_facade() -> void:
	var main := _monde(RUE)
	await frames(2)
	var house: Building = main.world.get_node("House")
	check(house != null and house.walls != null and house.roof != null, "maison construite avec murs et toit")
	main.hero.input_override = Vector2.UP
	await frames(120)
	var facade := 5 * 16
	check(main.hero.position.y >= facade, "le héros est entré dans la maison (y=%.1f, façade=%d)" % [main.hero.position.y, facade])
	check(main.hero.position.y < facade + 12, "le héros n'a pas atteint la façade (y=%.1f)" % main.hero.position.y)
	main.queue_free()


func test_le_heros_longe_la_maison() -> void:
	## Arrivé contre le mur ouest, il ne passe pas ; au-delà du coin, il passe.
	var main := _monde(RUE)
	await frames(2)
	main.hero.position = Vector2(1 * 16 + 8, 3 * 16 + 8)
	main.hero.input_override = Vector2.RIGHT
	await frames(120)
	check(main.hero.position.x < 3 * 16, "le héros a traversé le mur ouest (x=%.1f)" % main.hero.position.x)
	main.hero.position = Vector2(1 * 16 + 8, 1 * 16 + 8)
	await frames(120)
	check(main.hero.position.x > 7 * 16, "le héros devrait passer derrière la maison (x=%.1f)" % main.hero.position.x)
	main.queue_free()


func test_fenetres_allumees_la_nuit() -> void:
	var main := _monde(RUE)
	await frames(2)
	var house: Building = main.world.get_node("House")
	check(house.lights.size() > 0, "la maison a des fenêtres éclairées")
	main.day_night.set_phase(0)
	check(house.lights.all(func(l): return not l.enabled), "fenêtres éteintes le jour")
	main.day_night.set_phase(2)
	check(house.lights.all(func(l): return l.enabled), "fenêtres allumées la nuit")
	main.queue_free()


func test_bac_a_sable_a_son_auberge() -> void:
	var m := MapData.load_file("res://maps/bac_a_sable.txt")
	var names := []
	for o in m.objects:
		if o["kind"] == "building":
			names.append(o["name"])
	check(names.has("inn"), "l'auberge doit être sur la carte de test")
	check(names.has("house"), "une maison doit être sur la carte de test")
