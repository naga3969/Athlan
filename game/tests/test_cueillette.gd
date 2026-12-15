# version 0.1.1
extends TestCase
## Plantes au sol et cueillette (M4-1, docs/mecaniques/botanique.md) : fiches d'espèces, section
## [plantes] des cartes, E Cueillir et choix de la partie, outil qu'il faut, repousse, sauvegarde.

const MAIN := preload("res://scenes/main.tscn")
# Muguet en (3,1) (fleurs et feuilles), bruyère en (6,1) (tiges), belladone en (9,1) (fruits,
# fleurs, racine) ; héros en (3,2).
const MINI := """
[terrain]
::::::::::::
::::::::::::
::::::::::::
::::::::::::
[objets]
............
............
...@........
............
[plantes]
3,1 : muguet
6,1 : bruyere
9,1 : belladone
"""


func _action(a: String) -> InputEventAction:
	var e := InputEventAction.new()
	e.action = a
	e.pressed = true
	return e


func _reset() -> void:
	Facts.clear()
	WorldItems.clear()
	Plants.clear()
	Botany.reset()
	Inventory.reset_hero()


func _monde() -> Node2D:
	var m := MapData.parse(MINI)
	m.id = "test_cueillette"
	var main: Node2D = MAIN.instantiate()
	main.map_override = m
	add_child(main)
	return main


func _plant(main: Node2D, cell: Vector2i) -> Plant:
	for n in main.world.get_children():
		if n is Plant and n.cell == cell:
			return n
	return null


func _stand(main: Node2D, cell: Vector2i) -> void:
	main.hero.position = main.map.cell_to_feet(cell)
	main.hero.sprite.direction = "up"
	await frames(3)


func test_fiches_d_especes() -> void:
	check(PlantDB.errors().is_empty(), "les fiches de game/plantes/ se lisent : %s" % "; ".join(PlantDB.errors()))
	var sp := PlantDB.species("belladone")
	check_eq(sp.get("name"), "Belladone", "nom de la belladone")
	var parts := []
	for p: Dictionary in sp.get("parts", []):
		parts.append(p["part"])
	check_eq(parts, ["fruit", "fleur", "racine"], "parties dans l'ordre de la fiche")
	check(not str(PlantDB.species("pied_de_veuf").get("danger", "")).is_empty(), "le pied de veuf est dangereux")
	for id in PlantDB.ids():
		for p: Dictionary in PlantDB.species(id)["parts"]:
			check(ItemDB.has(p["item"]), "%s : l'objet « %s » existe" % [id, p["item"]])
	var bad := PlantDB.parse("""
== ortie
nom : Ortie
dessin : plant_muguet
couleur : verte
fleur : objet_inexistant
== sans_rien
nom : Rien
dessin : plant_muguet
== Mauvais
""", "essai.txt")
	var errs: PackedStringArray = bad["errors"]
	check_eq(errs.size(), 7, "sept erreurs signalées (%s)" % "; ".join(errs))
	check(errs.size() > 0 and errs[0].begins_with("essai.txt ligne 5 : champ inconnu"), "à la bonne ligne")
	check(String("\n".join(errs)).contains("objet inconnu « objet_inexistant »"), "objet inconnu signalé")
	check(String("\n".join(errs)).contains("sans partie"), "espèce sans partie signalée")


func test_section_plantes_de_la_carte() -> void:
	var m := MapData.parse(MINI)
	check(m.errors.is_empty(), "carte avec plantes acceptée : %s" % "; ".join(m.errors))
	check_eq(m.plants.get(Vector2i(9, 1)), "belladone", "la belladone est en (9,1)")
	var bad := MapData.parse(MINI.replace("9,1 : belladone", "9,1 : ortie\n6,1 : muguet\n3,2 : forelle\n20,1 : forelle"))
	check_eq(bad.errors.size(), 4, "espèce inconnue, case prise deux fois, case du héros, hors carte (%s)" % "; ".join(bad.errors))
	var real := MapData.load_file("res://maps/auberge.txt")
	check(real.errors.is_empty(), "la carte de l'Aberu reste valide")
	check(real.plants.size() >= 8, "des plantes sont posées autour de l'Aberu")


func test_cueillir_choisir_et_repousser() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	await _stand(main, Vector2i(3, 2))
	var it: Interaction = main.interaction
	var muguet := _plant(main, Vector2i(3, 1))
	check(muguet != null and muguet.is_whole(), "le muguet est sur pied")
	check_eq(it.target, muguet, "le héros vise le muguet")
	check(str(muguet.interact.get("verb")).begins_with("Cueillir — "), "invite « Cueillir — … »")
	var inv := Inventory.hero()
	var hour0: float = main.day_night.hour
	it._unhandled_input(_action("interact"))
	check(it.box.has_choices(), "deux parties mûres : la boîte propose le choix")
	check_eq(it.box.choices.size(), 2, "fleurs et feuilles")
	it.box.reveal()
	it.choose(0)
	check(it.showing == null, "le choix fait, la boîte se ferme")
	check_eq(inv.count("muguet_fleur"), 1, "les fleurs sont dans le sac")
	check(not muguet.is_whole(), "la plante prend son dessin « cueillie »")
	check(main.day_night.hour > hour0, "la cueillette a pris un peu de temps")
	check(Facts.has("cueilli:muguet"), "le fait « cueilli:muguet » est retenu")
	await frames(2)
	it._unhandled_input(_action("interact"))
	check(it.showing == null, "une seule partie mûre : cueillie tout de suite, sans boîte")
	check_eq(inv.count("muguet_feuille"), 1, "les feuilles sont dans le sac")
	await frames(2)
	it._unhandled_input(_action("interact"))
	check(it.showing == muguet and it.box.lines.size() > 0, "plus rien : la boîte le dit")
	check(" ".join(it.box.lines).contains("repousser"), "et quand ça repoussera")
	it.close()
	main.day_night.advance(24.0 * 3 + 1.0)
	muguet.refresh()
	check(muguet.is_whole(), "trois jours plus tard, le muguet a repoussé")
	main.queue_free()
	await frames(2)
	_reset()


func test_l_outil_qu_il_faut() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	var inv := Inventory.hero()
	var bell := _plant(main, Vector2i(9, 1))
	check(not inv.has("houlette"), "pas de houlette au départ")
	var t := bell.harvest("racine")
	check(t.contains("houlette"), "sans houlette, pas de racine : « %s »" % t)
	check_eq(inv.count("belladone_racine"), 0, "rien dans le sac")
	check(Plants.is_ripe(bell.plant_key, "racine"), "la racine est toujours là")
	inv.add("houlette")
	check_eq(bell.harvest("racine"), "", "avec la houlette, on lève la racine")
	check_eq(inv.count("belladone_racine"), 1, "la racine est dans le sac")
	check_eq(bell.harvest("fruit"), "", "les baies se cueillent à la main")
	# Les tiges de bruyère : faucille ou couteau (le héros a un couteau au départ).
	var heather := _plant(main, Vector2i(6, 1))
	inv.unequip("main")
	inv.remove("couteau", 9)
	check(not inv.has("couteau"), "plus de couteau")
	check(heather.harvest("tige").contains("faucille"), "sans lame, pas de tiges")
	inv.add("faucille")
	check_eq(heather.harvest("tige"), "", "à la faucille, oui")
	check_eq(inv.count("bruyere"), 1, "les brins sont dans le sac")
	# Repousse par partie : la racine (10 jours) après le fruit (5 jours).
	Plants.clock.advance(24.0 * 5 + 1.0)
	check(Plants.is_ripe(bell.plant_key, "fruit"), "cinq jours : les baies ont repoussé")
	check(not Plants.is_ripe(bell.plant_key, "racine"), "pas encore la racine")
	Plants.clock.advance(24.0 * 5)
	check(Plants.is_ripe(bell.plant_key, "racine"), "dix jours : la racine aussi (elle ne tue pas la plante, Q31 b)")
	main.queue_free()
	await frames(2)
	_reset()


func test_sauvegarde_de_la_repousse() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	var bell := _plant(main, Vector2i(9, 1))
	bell.harvest("fruit")
	var data := SaveGame.capture(main)
	check(data.has("plants"), "la sauvegarde contient les plantes")
	var text := JSON.stringify(data)
	Plants.clear()
	check(Plants.is_ripe(bell.plant_key, "fruit"), "état effacé")
	var back: Dictionary = JSON.parse_string(text)
	Plants.from_dict(back["plants"])
	check(not Plants.is_ripe(bell.plant_key, "fruit"), "relu : les baies sont toujours cueillies")
	check(Plants.is_ripe(bell.plant_key, "fleur"), "les fleurs, elles, sont là")
	back.erase("plants")
	Plants.from_dict(back.get("plants", {}))
	check(Plants.is_ripe(bell.plant_key, "fruit"), "sauvegarde plus ancienne, sans plantes : tout est sur pied")
	main.queue_free()
	await frames(2)
	_reset()
