# version 0.1.0
extends TestCase
## Entrée du village de Crest-Ogel (M1-8) : lavoir couvert, potager, clôture de piquets,
## et les premières maisons qu'on rejoint en marchant vers l'est depuis l'auberge.

const MAIN := preload("res://scenes/main.tscn")
const VILLAGE_PROPS := ["wash_house", "vegetable_patch", "fence"]
const HOUSES := ["house", "log_house"]
## Objets qu'on traverse à pied (les autres sont comptés comme des obstacles, par prudence).
const WALKABLE_PROPS := ["reeds", "pebbles", "vegetable_patch"]

const VILLAGE := """
[terrain]
..............
..............
..............
..............
..............
[objets]
..............
......j.......
.l........kkk.
..............
.......@......
"""


func test_props_du_village_au_manifeste() -> void:
	for n in VILLAGE_PROPS:
		var d := AssetsDB.prop(n)
		check(not d.is_empty(), "%s absent du manifeste" % n)
		if d.is_empty():
			continue
		for key in ["texture", "normal"]:
			check(load(d[key]) != null, "%s : image manquante (%s)" % [n, key])
	check(AssetsDB.prop("wash_house").get("solid", true), "on bute sur le lavoir")
	check(AssetsDB.prop("fence").get("solid", true), "on bute sur la clôture")
	check(not AssetsDB.prop("vegetable_patch").get("solid", true), "on marche dans le potager")
	for ch in ["l", "j", "k"]:
		check(MapData.OBJECT_CHARS.has(ch), "lettre %s dans la légende des objets" % ch)


func test_la_cloture_se_raccorde() -> void:
	# Une case de clôture couvre toute la largeur de la case : les lisses touchent les deux bords,
	# et la collision ne laisse pas de trou entre deux cases voisines.
	var d := AssetsDB.prop("fence")
	var fp: Array = d["footprint"]
	check_eq(int(fp[0]), -8, "emprise collée au bord gauche de la case")
	check_eq(int(fp[2]), 16, "emprise de toute la largeur de la case")
	var img: Image = (load(d["texture"]) as Texture2D).get_image()
	check_eq(img.get_width(), 16, "image d'une case de large")
	var rails := 0
	for y in img.get_height():
		if img.get_pixel(0, y).a > 0.99 and img.get_pixel(15, y).a > 0.99:
			rails += 1
	check(rails >= 4, "deux lisses jusqu'aux deux bords (%d lignes)" % rails)


func test_les_props_du_village_se_posent() -> void:
	var m := MapData.parse(VILLAGE)
	check(m.errors.is_empty(), "carte valide refusée : %s" % ", ".join(m.errors))
	var main: Node2D = MAIN.instantiate()
	main.map_override = m
	add_child(main)
	await frames(2)
	var seen := {}
	for c in main.world.get_children():
		if c is Prop and c.prop_name in VILLAGE_PROPS:
			seen[c.prop_name] = int(seen.get(c.prop_name, 0)) + 1
			var shapes: Array = c.get_children().filter(func(k: Node) -> bool: return k is CollisionShape2D)
			if c.prop_name == "vegetable_patch":
				check(shapes.is_empty(), "le potager ne bloque pas")
			else:
				check(not shapes.is_empty(), "%s a une collision" % c.prop_name)
	for n in VILLAGE_PROPS:
		check(seen.has(n), "%s posé dans le monde" % n)
	check_eq(int(seen.get("fence", 0)), 3, "trois cases de clôture")
	main.queue_free()


## Cases atteignables à pied depuis le départ (4 voisins).
func _atteignables(m: MapData) -> Dictionary:
	var blocked := {}
	for o in m.objects:
		if o["kind"] == "prop" and not (o["name"] in WALKABLE_PROPS):
			blocked[o["cell"]] = true
	var seen := {m.spawn: true}
	var todo: Array[Vector2i] = [m.spawn]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = c + d
			if n.x < 0 or n.y < 0 or n.x >= m.width or n.y >= m.height or seen.has(n):
				continue
			if m.is_blocked(n) or m.is_occupied(n) or blocked.has(n):
				continue
			seen[n] = true
			todo.append(n)
	return seen


func test_on_rejoint_crest_ogel_en_marchant_vers_l_est() -> void:
	var m := MapData.load_file("res://maps/auberge.txt")
	check(m.errors.is_empty(), "carte de l'auberge valide : %s" % ", ".join(m.errors))
	var inn := Vector2i(-1, -1)
	for o in m.objects:
		if o["kind"] == "building" and o["name"] == "inn":
			inn = o["cell"]
	check(inn.x >= 0, "auberge sur la carte")
	var seen := _atteignables(m)
	var houses := 0
	var placed := {}
	for o in m.objects:
		var cell: Vector2i = o["cell"]
		if cell.x <= inn.x + 20:
			continue
		if o["kind"] == "building" and o["name"] in HOUSES:
			houses += 1
			var door := cell + Vector2i.DOWN
			check(seen.has(door), "porte de la maison %s inatteignable depuis l'auberge" % cell)
		elif o["kind"] == "prop":
			placed[o["name"]] = int(placed.get(o["name"], 0)) + 1
	check(houses >= 2 and houses <= 4, "2 à 4 maisons à l'entrée du village (%d)" % houses)
	for n in VILLAGE_PROPS:
		check(placed.has(n), "%s posé à Crest-Ogel" % n)
	# un repère du menu de débogage mène au village
	var named := false
	for l in m.landmarks:
		named = named or String(l["name"]).begins_with("Crest-Ogel")
	check(named, "repère « Crest-Ogel » dans [reperes]")
