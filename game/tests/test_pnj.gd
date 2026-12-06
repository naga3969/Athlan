# version 0.1.1
extends TestCase
## Les PNJ se déplacent (M2-7) : emploi du temps, chemin sur la grille, passage des portes,
## héros qui barre la route, saut hors de vue, menu de débogage.

const MAIN := preload("res://scenes/main.tscn")
## Une maison de bois au milieu (cases 3 à 6, lignes 1 à 3) entre le PNJ (à gauche) et sa destination.
const MINI := """
[terrain]
::::::::::::
::::::::::::
::::::::::::
::::::::::::
::::::::::::
::::::::::::
[objets]
............
............
............
.....W......
............
..@.........
"""
## Un couloir de 3 cases de large, pour tester le héros qui barre la route.
const COULOIR := """
[terrain]
%%%%%%%%%%%%%%
%%%%%%%%%%%%%%
%%%%%%%%%%%%%%
%%%%%%%%%%%%%%
::::::::::::::
::::::::::::::
::::::::::::::
[objets]
..............
..............
..............
..............
..............
..............
.@............
"""


func _essai(text: String, schedule: String) -> Node2D:
	var s := Schedule.parse(schedule)
	check(s.errors.is_empty(), "emploi du temps d'essai : %s" % ", ".join(s.errors))
	var list: Array[Schedule] = [s]
	Townsfolk.use(list)
	var m := MapData.parse(text)
	m.id = "essai"
	var main: Node2D = MAIN.instantiate()
	main.map_override = m
	add_child(main)
	main.debug_menu.set_time_speed(0.0)
	return main


## Le PNJ présent sur la carte (le premier venu, ou celui qui porte ce nom au manifeste : depuis M2-8,
## plusieurs habitants peuvent être là).
func _pnj(main: Node2D, npc_name := "") -> Npc:
	for n in main.world.get_children():
		if n is Npc and not n.is_queued_for_deletion() and (npc_name == "" or n.npc_name == npc_name):
			return n
	return null


## Attend que `cond` soit vrai (au plus `limit` images physiques).
func _attendre(cond: Callable, limit := 600) -> bool:
	for i in limit:
		if cond.call():
			return true
		await get_tree().physics_frame
	return cond.call()


## Attend `n` images (pas seulement des pas de physique : une grande carte en fait plusieurs par image).
func _images(n: int) -> void:
	for i in n:
		await get_tree().process_frame


## Charge une autre carte en gardant l'heure (comme une porte), temps arrêté.
func _changer_de_carte(main: Node2D, path: String) -> void:
	var h: float = main.day_night.hour
	main.load_map(MapData.load_file(path))
	main.day_night.set_hour(h)
	main.debug_menu.set_time_speed(0.0)


func _fin(main: Node2D) -> void:
	main.queue_free()
	Townsfolk.reset_schedules()
	Townsfolk.show_paths = false


func test_emploi_du_temps_lu() -> void:
	var s := Schedule.load_file("res://pnj/aubergiste.txt")
	check(s.errors.is_empty(), "aubergiste.txt est valide : %s" % ", ".join(s.errors))
	check_eq(s.character, "innkeeper", "personnage au manifeste")
	check(s.entries.size() >= 4, "au moins quatre tranches")
	check_eq(s.entries[0]["map"], "auberge", "le matin, il est dehors (écurie)")
	check_eq(s.entries[s.index_at(12.5)]["map"], "auberge_salle", "le jour, dans la salle commune")
	check(s.entries[s.index_at(23.0)]["hide"], "la nuit, il monte se coucher")
	check_eq(s.index_at(3.0), s.entries.size() - 1, "à 3 h, c'est encore la tranche de la veille")
	check_eq(s.entries[0]["facing"], "up", "regard « haut »")
	for e in s.entries:
		var m := MapData.load_file("res://maps/%s.txt" % e["map"])
		check(m.errors.is_empty(), "carte %s" % e["map"])
		check(WalkGrid.new(m).is_walkable(e["cell"]), "ligne %d : la case %s est libre" % [e["line"], e["cell"]])
	var bad := Schedule.parse("personnage : innkeeper\n25 h : auberge 1,1 : rien\n6 h : auberge 1 : rien\n7 h : auberge 1,1 dessus : rien\n8 h auberge\n")
	check_eq(bad.errors.size(), 5, "quatre lignes fautives et aucune tranche valide signalées : %s" % ", ".join(bad.errors))
	check(Schedule.parse("6 h : auberge 1,1 : rien").errors.size() == 1, "le personnage est obligatoire")


func test_chemin_autour_d_un_batiment() -> void:
	var m := MapData.parse(MINI)
	var g := WalkGrid.new(m)
	check(not g.is_walkable(Vector2i(5, 2)), "le bâtiment bloque")
	var p := g.find(Vector2i(1, 2), Vector2i(10, 2))
	check(not p.is_empty(), "un chemin existe")
	for c in p:
		check(not m.is_occupied(c), "le chemin ne traverse pas le bâtiment (%s)" % c)
	check_eq(p[0], Vector2i(1, 2), "départ")
	check_eq(p[p.size() - 1], Vector2i(10, 2), "arrivée")
	# Décors solides : le puits de la salle… l'emprise du comptoir de l'auberge bloque ses cases.
	var salle := MapData.load_file("res://maps/auberge_salle.txt")
	var gs := WalkGrid.new(salle)
	check(not gs.is_walkable(Vector2i(3, 4)), "le comptoir bloque")
	check(not gs.is_walkable(Vector2i(6, 8)), "la porte elle-même n'est pas une case de marche")
	check(gs.is_walkable(salle.threshold(Vector2i(6, 8))), "son seuil, si")


func test_arrivee_a_l_heure() -> void:
	var main := _essai(MINI, "personnage : innkeeper\n6 h : essai 1,2 : attend\n12 h : essai 10,2 gauche : arrive\n")
	await frames(2)
	var n := _pnj(main)
	check(n != null, "l'aubergiste est placé par son emploi du temps")
	if n == null:
		_fin(main)
		return
	main.debug_menu.set_hour(11.0)
	await frames(2)
	check_eq(n.cell(), Vector2i(1, 2), "à 11 h, il attend à gauche")
	main.debug_menu.set_hour(12.0)
	await frames(2)
	check(n.is_walking(), "à 12 h, il part")
	var ok := await _attendre(func() -> bool: return not n.is_walking(), 900)
	check(ok, "il arrive")
	check_eq(n.cell(), Vector2i(10, 2), "à destination, derrière la maison")
	check_eq(n.sprite.direction, "left", "tourné comme le dit l'emploi du temps")
	var st: Dictionary = Townsfolk.states["innkeeper"]
	check(st["arrived"], "l'état le dit arrivé")
	_fin(main)


func test_le_heros_barre_la_route() -> void:
	var main := _essai(COULOIR, "personnage : innkeeper\n6 h : essai 1,5 : attend\n12 h : essai 12,5 : arrive\n")
	main.debug_menu.set_hour(11.0)
	await frames(2)
	var n := _pnj(main)
	var hero: Hero = main.hero
	hero.position = main.map.cell_to_feet(Vector2i(4, 5))
	main.debug_menu.set_hour(12.0)
	await frames(85)
	check(n.position.x < hero.position.x - 8, "il s'arrête devant le héros")
	check(not n.sprite.walking, "il attend sans marcher")
	var ok := await _attendre(func() -> bool: return n.cell() == Vector2i(12, 5) and not n.is_walking(), 900)
	check(ok, "puis il le contourne et arrive (case %s)" % n.cell())
	_fin(main)


func test_le_heros_plante_sur_l_arrivee() -> void:
	var main := _essai(COULOIR, "personnage : innkeeper\n6 h : essai 1,5 : attend\n12 h : essai 6,5 : arrive\n")
	main.debug_menu.set_hour(11.0)
	await frames(2)
	var n := _pnj(main)
	main.hero.position = main.map.cell_to_feet(Vector2i(6, 5))
	main.debug_menu.set_hour(12.0)
	var ok := await _attendre(func() -> bool: return Townsfolk.states["innkeeper"]["arrived"], 600)
	check(ok, "il finit par s'arrêter à côté du héros au lieu d'attendre sans fin")
	check(n.cell().x < 6, "sans lui marcher dessus")
	_fin(main)


func test_passage_d_une_porte() -> void:
	Townsfolk.reset_schedules()
	Townsfolk.place("innkeeper", "auberge_salle", Vector2i(3, 3), 12.0)
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.load_file("res://maps/auberge_salle.txt")
	add_child(main)
	main.debug_menu.set_time_speed(0.0)
	await _images(2)
	main.hero.position = main.map.cell_to_feet(Vector2i(9, 3))  # loin de la porte
	var n := _pnj(main, "innkeeper")
	check(n != null and not n.asleep, "l'aubergiste est dans la salle")
	main.debug_menu.set_hour(5.6)  # il part soigner les chevaux
	var st: Dictionary = Townsfolk.states["innkeeper"]
	var out := await _attendre(func() -> bool: return st["map"] == "auberge", 900)
	check(out, "il franchit la porte de la salle")
	check(_pnj(main, "innkeeper") == null, "il a quitté la carte")
	check_eq(st["cell"], Vector2i(91, 25), "il est sur le seuil de la porte de l'auberge, dehors")
	check(not st["arrived"], "pas encore arrivé à l'écurie")
	# Le héros sort à son tour : l'aubergiste reprend sa marche depuis le seuil.
	_changer_de_carte(main, "res://maps/auberge.txt")
	main.hero.position = main.map.cell_to_feet(Vector2i(90, 29))
	await _images(5)
	n = _pnj(main, "innkeeper")
	check(n != null, "dehors, l'aubergiste est là")
	if n != null:
		check(n.is_walking(), "il marche vers l'écurie")
		var ok := await _attendre(func() -> bool: return not n.is_walking(), 1200)
		check(ok and n.cell() == Vector2i(101, 27), "il arrive devant l'écurie (%s)" % n.cell())
	_fin(main)


func test_saut_hors_de_vue_et_coucher() -> void:
	Townsfolk.reset_schedules()
	Townsfolk.place("innkeeper", "auberge", Vector2i(101, 27), 6.0)
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.load_file("res://maps/auberge.txt")
	add_child(main)
	main.debug_menu.set_time_speed(0.0)
	main.debug_menu.set_hour(6.0)
	await _images(2)
	main.hero.position = main.map.cell_to_feet(Vector2i(30, 30))  # très loin à l'ouest
	await _images(1)
	main.debug_menu.set_hour(7.1)
	await _images(2)
	var n := _pnj(main, "innkeeper")
	check(n != null and n.cell() == Vector2i(95, 29) and not n.is_walking(), "hors de vue, il saute au puits")
	main.debug_menu.set_hour(8.1)
	await _images(2)
	check(_pnj(main, "innkeeper") == null, "hors de vue, il entre dans l'auberge sans marcher")
	check_eq(Townsfolk.states["innkeeper"]["map"], "auberge_salle", "il est dans la salle")
	main.debug_menu.set_hour(23.0)
	await _images(2)
	check(Townsfolk.states["innkeeper"]["hidden"], "la nuit, il est couché")
	_changer_de_carte(main, "res://maps/auberge_salle.txt")
	await _images(2)
	n = _pnj(main, "innkeeper")
	check(n != null and n.asleep and not n.visible, "dans la salle, il n'est pas visible")
	check(n != null and not n.is_in_group("interactable"), "on ne peut pas lui parler")
	_fin(main)


func test_menu_de_debogage() -> void:
	Townsfolk.reset_schedules()
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.load_file("res://maps/auberge_salle.txt")
	add_child(main)
	await frames(2)
	main.debug_menu.set_show_paths(true)
	check(Townsfolk.show_paths and main.debug_menu.paths_box.button_pressed, "case « Chemins des PNJ » cochée")
	check(main.debug_menu.npc_report().contains("Aubergiste"), "le menu dit où est l'aubergiste")
	main.debug_menu.set_show_paths(false)
	check(not Townsfolk.show_paths, "décochée")
	_fin(main)
