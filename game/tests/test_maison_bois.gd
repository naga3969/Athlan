# version 0.1.2
extends TestCase
## Maisons tout en bois (M1-5b, Q11 : la pierre est réservée aux bâtiments riches) :
## maison de madriers (`W`) et écurie (`E`), et touche B du menu de débogage.

const MAIN := preload("res://scenes/main.tscn")

## Maison de bois ancrée en (3, 4) (colonnes 2 à 5) et écurie ancrée en (10, 4) (colonnes 8 à 12).
const HAMEAU := """
[terrain]
..............
..............
..............
..............
..............
..............
..............
[objets]
..............
..............
..............
..............
...W......E...
..............
......@.......
"""


func test_maisons_de_bois_au_manifeste() -> void:
	for b_name in ["log_house", "stable"]:
		var d := AssetsDB.building(b_name)
		check(not d.is_empty(), "bâtiment absent du manifeste : " + b_name)
		if d.is_empty():
			continue
		check_eq(d.get("construction"), "log", "%s : tout en madriers" % b_name)
		check_eq(d.get("roof_kind"), "gable", "%s : bâtiment modeste, pignon sur la rue" % b_name)
		var w: int = d["cells"][0]
		check_eq(String(d["ground"]).length(), w, "%s : travées du rez-de-chaussée" % b_name)
		check_eq(String(d["upper"]).length(), w, "%s : travées de l'étage" % b_name)
		for key in ["texture", "normal", "roof", "roof_normal"]:
			var tex: Texture2D = load(d[key])
			check(tex != null, "%s : image manquante (%s)" % [b_name, key])
	check(String(AssetsDB.building("log_house")["ground"]).contains("d"), "la maison de bois a une porte")
	var stable := AssetsDB.building("stable")
	check(String(stable["ground"]).contains("D"), "l'écurie a une porte d'écurie à deux vantaux")
	check(String(stable["upper"]).contains("h"), "l'écurie a une porte de fenil")
	check(Array(stable["lights"]).is_empty(), "pas de fenêtre éclairée la nuit dans une écurie")
	for b_name in ["inn", "house"]:
		check_eq(AssetsDB.building(b_name).get("construction"), "stone", "%s : pierre et colombages" % b_name)


func test_les_maisons_de_bois_se_posent_sur_une_carte() -> void:
	var m := MapData.parse(HAMEAU)
	check(m.errors.is_empty(), "carte valide refusée : %s" % ", ".join(m.errors))
	check_eq(MapData.building_rect("log_house", Vector2i(3, 4)), Rect2i(2, 2, 4, 3), "emprise de la maison de bois")
	check_eq(MapData.building_rect("stable", Vector2i(10, 4)), Rect2i(9, 0, 3, 5), "emprise de l'écurie (vue par son pignon, M2-4c)")
	var names: Array = m.points_of_interest().map(func(p: Dictionary) -> String: return p["name"])
	check("Écurie" in names and "Maison de bois" in names, "les deux bâtiments sont dans « Aller à » : %s" % [names])
	var main: Node2D = MAIN.instantiate()
	main.map_override = m
	add_child(main)
	await frames(2)
	var n := 0
	for c in main.world.get_children():
		if c is Building:
			n += 1
	check_eq(n, 2, "deux bâtiments posés dans le monde")
	main.queue_free()


func test_l_ecurie_remplace_la_dependance_de_l_auberge() -> void:
	var m := MapData.load_file("res://maps/auberge.txt")
	var kinds := []
	var inn := Vector2i(-1, -1)
	for o in m.objects:
		if o["kind"] == "building":
			kinds.append(o["name"])
			if o["name"] == "inn":
				inn = o["cell"]
	check("stable" in kinds, "l'écurie doit être posée près de l'auberge : %s" % [kinds])
	# la maison de notable revient plus loin, à Crest-Ogel (M1-8), mais plus à côté de l'auberge
	for o in m.objects:
		if o["kind"] == "building" and o["name"] == "house":
			check(absi(o["cell"].x - inn.x) > 20, "la maison provisoire a laissé la place à l'écurie (%s)" % o["cell"])


func test_le_menu_de_debogage_s_ouvre_avec_b() -> void:
	var keys := []
	for ev in InputMap.action_get_events("debug_menu"):
		if ev is InputEventKey:
			keys.append((ev as InputEventKey).physical_keycode)
	check_eq(keys, [KEY_B], "menu de débogage sur B (demande d'Antoine), et seulement B")
