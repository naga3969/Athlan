# version 0.1.1
extends TestCase
## Props de la cour de l'auberge (M1-6) : puits, abreuvoir, bottes de foin, banc, enseigne,
## charrette, muret de pierre sèche.

const MAIN := preload("res://scenes/main.tscn")
const COUR_PROPS := ["well", "trough", "hay", "bench", "inn_sign", "cart", "dry_wall"]

const COUR := """
[terrain]
..............
..............
..............
..............
..............
[objets]
..............
.p..a..f..n...
..............
.e..c...mmm...
.......@......
"""


func test_props_de_la_cour_au_manifeste() -> void:
	for n in COUR_PROPS:
		var d := AssetsDB.prop(n)
		check(not d.is_empty(), "%s absent du manifeste" % n)
		if d.is_empty():
			continue
		check(d.get("solid", true), "%s : on bute dessus" % n)
		for key in ["texture", "normal"]:
			check(load(d[key]) != null, "%s : image manquante (%s)" % [n, key])
	for ch in ["p", "a", "f", "n", "e", "c", "m"]:
		check(MapData.OBJECT_CHARS.has(ch), "lettre %s dans la légende des objets" % ch)


func test_le_muret_se_raccorde() -> void:
	# Une case de muret couvre toute la largeur de la case (collision et image) : des murets
	# côte à côte forment un mur continu, sans trou où se faufiler.
	var d := AssetsDB.prop("dry_wall")
	var fp: Array = d["footprint"]
	check_eq(int(fp[0]), -8, "emprise collée au bord gauche de la case")
	check_eq(int(fp[2]), 16, "emprise de toute la largeur de la case")
	var img: Image = (load(d["texture"]) as Texture2D).get_image()
	check_eq(img.get_width(), 16, "image d'une case de large")
	var pivot_y := int(d["pivot"][1])
	for y in range(pivot_y - 10, pivot_y - 1):
		check(img.get_pixel(0, y).a > 0.99 and img.get_pixel(15, y).a > 0.99,
			"pierres jusqu'aux deux bords (ligne %d)" % y)


func test_les_props_se_posent_et_bloquent() -> void:
	var m := MapData.parse(COUR)
	check(m.errors.is_empty(), "carte valide refusée : %s" % ", ".join(m.errors))
	var main: Node2D = MAIN.instantiate()
	main.map_override = m
	add_child(main)
	await frames(2)
	var seen := {}
	for c in main.world.get_children():
		if c is Prop and c.prop_name in COUR_PROPS:
			seen[c.prop_name] = int(seen.get(c.prop_name, 0)) + 1
			var shapes: Array = c.get_children().filter(func(k: Node) -> bool: return k is CollisionShape2D)
			check(not shapes.is_empty(), "%s a une collision" % c.prop_name)
	for n in COUR_PROPS:
		check(seen.has(n), "%s posé dans le monde" % n)
	check_eq(int(seen.get("dry_wall", 0)), 3, "trois cases de muret")
	main.queue_free()


func test_la_cour_de_l_auberge_est_garnie() -> void:
	var m := MapData.load_file("res://maps/auberge.txt")
	check(m.errors.is_empty(), "carte de l'auberge valide : %s" % ", ".join(m.errors))
	var inn := Vector2i(-1, -1)
	var doors: Array[Vector2i] = []
	var placed := {}
	for o in m.objects:
		if o["kind"] == "building":
			doors.append(o["cell"] + Vector2i(0, 1))
			if o["name"] == "inn":
				inn = o["cell"]
		elif o["kind"] == "prop":
			placed[o["name"]] = placed.get(o["name"], []) + [o["cell"]]
	for n in COUR_PROPS:
		check(placed.has(n), "%s posé sur la carte de l'auberge" % n)
	if placed.has("well") and inn.x >= 0:
		var w: Vector2i = placed["well"][0]
		check(absi(w.x - inn.x) <= 8 and absi(w.y - inn.y) <= 6, "le puits est dans la cour (%s, auberge %s)" % [w, inn])
	# rien devant les portes : la case juste sous l'ancrage de chaque bâtiment reste libre
	for o in m.objects:
		if o["kind"] == "prop" and AssetsDB.prop(o["name"]).get("solid", true):
			check(not (o["cell"] in doors), "%s bouche une porte en %s" % [o["name"], o["cell"]])
