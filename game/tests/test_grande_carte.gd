# version 0.1.2
extends TestCase
## Grande carte de l'auberge (M1-7) : carte par défaut, valide, d'un seul tenant.

const MAIN := preload("res://scenes/main.tscn")
const PATH := "res://maps/auberge.txt"
## Objets qu'on traverse à pied (les autres sont comptés comme des obstacles, par prudence).
const WALKABLE_PROPS := ["reeds", "pebbles"]


func _carte() -> MapData:
	return MapData.load_file(PATH)


## Cases atteignables à pied depuis le départ (4 voisins), sans eau, falaise, bâtiment ni obstacle.
func _atteignables(m: MapData) -> Dictionary:
	var blocked := {}
	for o in m.objects:
		if o["kind"] == "prop" and not (o["name"] in WALKABLE_PROPS) and AssetsDB.prop(o["name"]).get("solid", true):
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


func test_carte_auberge_valide() -> void:
	var m := _carte()
	check(m.errors.is_empty(), "erreurs : %s" % ", ".join(m.errors))
	check(m.width >= 90 and m.height >= 45, "carte trop petite : %d × %d" % [m.width, m.height])
	var names := {}
	for o in m.objects:
		names[o["name"]] = true
	for n in ["inn", "lamp_post"]:
		check(names.has(n), "il manque %s sur la carte" % n)
	# M2-7 : l'aubergiste n'est plus une lettre de la carte, son emploi du temps l'y fait passer.
	check(Townsfolk.manages("innkeeper", "auberge"), "l'aubergiste passe par la carte de l'auberge")


func test_route_traverse_la_carte_d_ouest_en_est() -> void:
	var m := _carte()
	var seen := _atteignables(m)
	var west := false
	var east := false
	for y in m.height:
		west = west or seen.has(Vector2i(0, y))
		east = east or seen.has(Vector2i(m.width - 1, y))
	check(west, "on ne peut pas rejoindre le bord ouest depuis le départ")
	check(east, "on ne peut pas rejoindre le bord est (vers Crest-Ogel) depuis le départ")


func test_on_peut_aller_au_bord_du_lac_et_a_la_porte() -> void:
	var m := _carte()
	var seen := _atteignables(m)
	var shore := false
	for c: Vector2i in seen:
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = c + d
			if n.x >= 0 and n.y >= 0 and n.x < m.width and n.y < m.height and m.is_water(n):
				shore = true
	check(shore, "aucune berge atteignable")
	for o in m.objects:
		if o["kind"] == "building":
			var door: Vector2i = o["cell"] + Vector2i.DOWN
			check(seen.has(door), "porte de %s inatteignable (case %s)" % [o["name"], door])


func test_carte_par_defaut_et_camera_bornee() -> void:
	var main: Node2D = MAIN.instantiate()
	add_child(main)
	await frames(2)
	check_eq(Vector2i(main.map.width, main.map.height), Vector2i(_carte().width, _carte().height), "la carte par défaut doit être auberge.txt")
	check_eq(main.camera.limit_right, main.map.width * main.map.cell, "borne droite de la caméra")
	check_eq(main.camera.limit_bottom, main.map.height * main.map.cell, "borne basse de la caméra")
	main.queue_free()
