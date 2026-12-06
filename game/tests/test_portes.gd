# version 0.1.0
extends TestCase
## Portes et cartes d'intérieur (M2-5) ; forge du maréchal-ferrant (M2-4d).

const MAIN := preload("res://scenes/main.tscn")
## Une maison de bois (porte sur sa 3e case : travées « fdwf », lettre W en (4,3)) et deux portes,
## dont une mal placée (sur l'herbe).
const MINI := """
[terrain]
::::::::::
::::::::::
::::::::::
::::::::::
::::::::::
[objets]
..........
..........
..........
....W.....
.@........
[portes]
4,3 : auberge_salle 6,8
8,4 : auberge_salle 6,8
"""


func _monde() -> Node2D:
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.load_file("res://maps/auberge.txt")
	add_child(main)
	return main


func _case(main: Node2D) -> Vector2i:
	return Vector2i((main.hero.position / float(main.map.cell)).floor())


## Attend que la carte courante soit `id` (au plus `limit` images physiques).
func _attendre_carte(main: Node2D, id: String, limit := 240) -> bool:
	for i in limit:
		if main.map.id == id and not main.travelling:
			return true
		await get_tree().physics_frame
	return false


func test_section_portes() -> void:
	var m := MapData.parse(MINI)
	check_eq(m.doors.size(), 2, "deux lignes de porte lues")
	check_eq(MapData.door_cells("log_house", Vector2i(4, 3)), [Vector2i(4, 3)] as Array[Vector2i], "porte de la maison de bois sur sa 3e case")
	var link: Dictionary = m.doors.get(Vector2i(4, 3), {})
	check_eq(link.get("map", ""), "auberge_salle", "carte de destination")
	check_eq(link.get("door", Vector2i.ZERO), Vector2i(6, 8), "porte d'arrivée")
	check_eq(m.threshold(Vector2i(4, 3)), Vector2i(4, 4), "le seuil est la case devant la porte")
	var bad := false
	for e in m.errors:
		bad = bad or (e.contains("8, 4") or e.contains("(8,4)"))
	check(bad, "une porte sur l'herbe est refusée : %s" % ", ".join(m.errors))
	var m2 := MapData.parse(MINI.replace("8,4 : auberge_salle 6,8", "4,3 auberge_salle"))
	var badly := false
	for e in m2.errors:
		badly = badly or e.begins_with("Porte mal écrite")
	check(badly, "une ligne mal écrite est signalée")


## Chaque porte de chaque carte mène à une porte qui ramène à elle (aller et retour).
func test_portes_reciproques() -> void:
	var n := 0
	for f in DirAccess.get_files_at("res://maps/"):
		if not f.ends_with(".txt"):
			continue
		var m := MapData.load_file("res://maps/" + f)
		check(m.errors.is_empty(), "%s valide : %s" % [f, ", ".join(m.errors)])
		for c: Vector2i in m.doors:
			n += 1
			var link: Dictionary = m.doors[c]
			var path := "res://maps/%s.txt" % link["map"]
			check(FileAccess.file_exists(path), "%s %s : la carte %s existe" % [f, c, link["map"]])
			if not FileAccess.file_exists(path):
				continue
			var other := MapData.load_file(path)
			var back: Dictionary = other.doors.get(link["door"], {})
			check_eq(back.get("map", ""), m.id, "%s %s : la porte d'arrivée ramène à cette carte" % [f, c])
			check_eq(back.get("door", Vector2i(-1, -1)), c, "%s %s : et à cette porte" % [f, c])
	check(n >= 2, "au moins une porte dans chaque sens (%d)" % n)


func test_interieur_de_l_auberge() -> void:
	var m := MapData.load_file("res://maps/auberge_salle.txt")
	check(m.interior, "la salle est un intérieur (plancher)")
	check(m.errors.is_empty(), "salle valide : %s" % ", ".join(m.errors))
	var floor_w := 0
	var floor_h := 0
	for x in m.width:
		floor_w += 1 if m.is_floor(Vector2i(x, 4)) else 0
	for y in m.height:
		floor_h += 1 if m.is_floor(Vector2i(6, y)) else 0
	check_eq(Vector2i(floor_w, floor_h), Vector2i(11, 6), "pièce de 11 × 6 cases, comme l'auberge dehors")
	check(m.is_blocked(Vector2i(0, 4)), "les murs arrêtent le héros")
	var d: Dictionary = AssetsDB.manifest().get("interior", {})
	for k in ["floor", "wall", "sill"]:
		check(d.has(k) and ResourceLoader.exists(d[k]["texture"]), "texture d'intérieur %s" % k)
	check(not MapData.load_file("res://maps/auberge.txt").interior, "dehors n'est pas un intérieur")


## Le critère de fin de M2-5 : on entre en marchant dans la porte, on ressort devant la bonne
## porte, à la bonne place ; l'heure ne change pas en route.
func test_aller_retour() -> void:
	var main := _monde()
	await frames(3)
	main.debug_menu.set_time_speed(0.0)
	main.day_night.set_hour(15.0)
	var door: Door = main.door_at(Vector2i(91, 24))
	check(door != null, "la porte de l'auberge est posée")
	if door == null:
		main.queue_free()
		return
	check_eq(door.sill, Vector2i(91, 25), "seuil sous le porche")
	check_eq(door.interact.get("verb", ""), "Entrer", "invite « Entrer »")
	main.hero.position = main.map.cell_to_feet(door.sill)
	main.hero.input_override = Vector2.UP
	check(await _attendre_carte(main, "auberge_salle"), "en marchant dans la porte, on entre dans la salle")
	check(main.interior != null and main.ground == null, "l'intérieur remplace le sol")
	check_eq(_case(main), Vector2i(6, 7), "on arrive sur le seuil, dedans")
	check_eq(main.hero.sprite.direction, "up", "tourné vers la pièce")
	check(absf(main.day_night.hour - 15.0) < 0.01, "l'heure est gardée (%.2f)" % main.day_night.hour)
	check_eq(main.day_night.time_speed, 0.0, "la vitesse du temps aussi")
	var exit: Door = main.door_at(Vector2i(6, 8))
	check(exit != null and exit.interact.get("verb", "") == "Sortir", "porte de sortie « Sortir »")
	main.hero.sprite.direction = "down"
	await frames(2)
	check_eq(main.interaction.target, exit, "face à la porte, elle est la cible")
	main.interaction.activate()
	check(not main.interaction.box.visible, "pas de boîte de texte pour une porte")
	check(await _attendre_carte(main, "auberge"), "E fait sortir")
	check_eq(_case(main), Vector2i(91, 25), "on ressort devant la bonne porte, sur son seuil")
	check_eq(main.hero.sprite.direction, "down", "tourné vers la cour")
	await frames(20)
	check_eq(main.map.id, "auberge", "on ne rentre pas tout seul en sortant")
	main.queue_free()


func test_forge() -> void:
	var d := AssetsDB.prop("forge")
	check(not d.is_empty(), "forge au manifeste")
	check(d.get("light") is Dictionary, "le foyer porte une lumière (allumée la nuit)")
	check(d.get("chimney") is Array, "la hotte fume")
	check_eq(d.get("interact", {}).get("verb", ""), "Examiner", "on peut l'examiner")
	check_eq(MapData.OBJECT_CHARS.get("g", ""), "forge", "lettre g dans les cartes")
	var m := MapData.load_file("res://maps/auberge.txt")
	var forge := Vector2i(-1, -1)
	var inn := Vector2i(-1, -1)
	for o in m.objects:
		if o["name"] == "forge":
			forge = o["cell"]
		elif o["name"] == "inn":
			inn = o["cell"]
	check(forge.x >= 0, "la forge est posée sur la carte")
	check(absi(forge.x - inn.x) <= 24, "près du complexe de l'Aberu (%s, auberge %s)" % [forge, inn])
	check(not m.is_blocked(forge + Vector2i(0, 2)), "côté route : la route passe devant")
	var p := Prop.new()
	p.setup("forge")
	check(p.light != null and p.light.is_in_group("lamps"), "lumière du foyer dans le groupe des lampes")
	check(p.smoke != null, "fumée de la hotte")
	p.free()
