# version 0.1.0
extends TestCase
## Grand lac et cabane du pêcheur (M2-3b) : ponton praticable, eau autour infranchissable,
## planches choisies selon les voisins, cabane et objets de la rive sur la carte.

const MAIN := preload("res://scenes/main.tscn")

const PETIT_LAC := """[terrain]
.....
.~~~.
.~=~.
.~=~.
.....

[objets]
.....
.....
.....
.....
@....
"""


func test_le_ponton_se_parcourt_mais_pas_l_eau() -> void:
	var m := MapData.parse(PETIT_LAC)
	check(m.errors.is_empty(), "erreurs : %s" % ", ".join(m.errors))
	check(m.is_pier(Vector2i(2, 2)) and m.is_pier(Vector2i(2, 3)), "les cases `=` sont du ponton")
	check(m.is_water(Vector2i(2, 2)), "il y a de l'eau sous le ponton (dessinée par le shader)")
	check(not m.is_blocked(Vector2i(2, 2)), "on marche sur le ponton")
	check(m.is_blocked(Vector2i(1, 2)), "l'eau à côté du ponton reste infranchissable")
	# la collision de l'eau ne couvre aucune case de ponton
	var body := WaterBody.new()
	body.setup(m)
	for cs: CollisionShape2D in body.get_children():
		var r := Rect2(cs.position - cs.shape.size / 2.0, cs.shape.size)
		for p: Vector2i in [Vector2i(2, 2), Vector2i(2, 3)]:
			var center := (Vector2(p) + Vector2(0.5, 0.5)) * m.cell
			check(not r.has_point(center), "la collision de l'eau couvre le ponton (case %s)" % p)
	body.free()


func test_planches_selon_les_voisins() -> void:
	var m := MapData.parse(PETIT_LAC)
	var tiles := {}
	for t in m.pier_tiles():
		tiles[t["cell"]] = t["name"]
	check_eq(tiles.size(), 2, "une planche par case de ponton")
	# bout du ponton : bords ouest + est + bout = 7 ; ligne 2 paire -> variante 0
	check_eq(tiles.get(Vector2i(2, 2)), "jetty_7_0", "planche du bout")
	check_eq(tiles.get(Vector2i(2, 3)), "jetty_3_1", "planche du milieu")
	for e in 8:
		for v in 2:
			var d := AssetsDB.prop("jetty_%d_%d" % [e, v])
			check(not d.is_empty(), "planche jetty_%d_%d au manifeste" % [e, v])
			check(d.get("flat", false) and not d.get("solid", true), "planche à plat et traversable")


func test_rive_du_grand_lac_sur_la_carte() -> void:
	var m := MapData.load_file("res://maps/auberge.txt")
	check(m.errors.is_empty(), "erreurs : %s" % ", ".join(m.errors))
	var names := {}
	for o in m.objects:
		names[o["name"]] = true
	for n in ["fisher_hut", "boat", "net_rack"]:
		check(names.has(n), "il manque %s sur la carte" % n)
	check(m.pier_tiles().size() >= 8, "un ponton d'au moins 8 cases")
	# le lac ferme la carte à l'ouest : de l'eau sur le bord ouest, sur plusieurs lignes
	var west := 0
	for y in m.height:
		if m.is_water(Vector2i(0, y)):
			west += 1
	check(west >= 8, "le grand lac doit toucher le bord ouest (%d lignes)" % west)
	# on rejoint le bout du ponton à pied depuis la rive
	var tip := Vector2i(-1, -1)
	for t in m.pier_tiles():
		if int(t["name"].split("_")[1]) & MapData.PIER_END:
			tip = t["cell"]
	var c := tip
	while c.y < m.height and m.is_pier(c):
		c.y += 1
	check(c.y < m.height and not m.is_blocked(c), "le ponton aboutit sur la terre ferme (case %s)" % c)


func test_le_ponton_est_dessine_sous_le_heros() -> void:
	var main: Node2D = MAIN.instantiate()
	add_child(main)
	await frames(2)
	var found := 0
	for n in main.world.get_children():
		if n is Prop and String(n.prop_name).begins_with("jetty_"):
			found += 1
			check(n.z_index < main.hero.z_index, "planche dessinée sous le héros")
	check_eq(found, main.map.pier_tiles().size(), "une planche par case de ponton dans le monde")
	main.queue_free()
