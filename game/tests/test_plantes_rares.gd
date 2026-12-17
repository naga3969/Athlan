# version 0.1.0
extends TestCase
## Plantes rares (M4-4, docs/mecaniques/botanique.md § 1 et § 4) : une plante rare n'a pas
## d'invite tant qu'on ne l'a pas repérée (jet de Botanique + Perception − 10 × rareté) ; repérée
## une fois pour toutes, sauvegardé ; l'aubépine au-dessus de la gorge ; les gants pour le pied de veuf.

const MAIN := preload("res://scenes/main.tscn")
# Pied de veuf en (6,1), aubépine en (12,1) ; héros en (2,3), loin des deux.
const MINI := """
[terrain]
::::::::::::::::
::::::::::::::::
::::::::::::::::
::::::::::::::::
::::::::::::::::
[objets]
................
................
................
..@.............
................
[plantes]
6,1 : pied_de_veuf
12,1 : aubepine
"""


func _reset() -> void:
	Facts.clear()
	WorldItems.clear()
	Plants.clear()
	Botany.reset()
	Inventory.reset_hero()


func _monde() -> Node2D:
	var m := MapData.parse(MINI)
	m.id = "test_plantes_rares"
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


func test_fiches_des_plantes_rares() -> void:
	check(PlantDB.errors().is_empty(), "les fiches se lisent : %s" % "; ".join(PlantDB.errors()))
	check(PlantDB.is_rare("aubepine"), "l'aubépine est rare")
	check(PlantDB.is_rare("pied_de_veuf"), "le pied de veuf est rare")
	check(not PlantDB.is_rare("muguet"), "le muguet ne l'est pas")
	check_eq(Botany.spot_chance("aubepine"), 20, "chance de repérer l'aubépine : 30 − 10 × 1")
	check_eq(Botany.spot_chance("pied_de_veuf"), 10, "et le pied de veuf : 30 − 10 × 2")
	var parts := []
	for p: Dictionary in PlantDB.species("aubepine")["parts"]:
		parts.append(p["part"])
	check_eq(parts, ["fleur", "feuille", "fruit"], "l'aubépine donne fleurs, feuilles et fruits")
	check(ItemDB.has("gants"), "les gants existent")
	var bad := PlantDB.parse("""
== ortie
nom : Ortie
dessin : plant_muguet
fleur : muguet_fleur
aspect : feuilles qui piquent
rare : beaucoup
""", "essai.txt")
	var errs: PackedStringArray = bad["errors"]
	check_eq(errs.size(), 1, "une rareté illisible est refusée (%s)" % "; ".join(errs))
	check(errs.size() > 0 and errs[0].begins_with("essai.txt ligne 7 : rareté"), "à la bonne ligne")


func test_invisible_puis_reperee() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	var it: Interaction = main.interaction
	var pied := _plant(main, Vector2i(6, 1))
	check(pied != null and pied.is_hidden(), "le pied de veuf est caché au départ")
	check(pied.interact.is_empty(), "pas d'invite tant qu'il n'est pas repéré")
	# Loin : pas d'essai.
	Botany.forced_roll = 1
	check(not pied.try_spot(main.hero.global_position), "trop loin pour le repérer")
	# Devant lui, jet raté : toujours rien à cueillir.
	Botany.forced_roll = 100
	await _stand(main, Vector2i(6, 2))
	pied.try_spot(main.hero.global_position)
	await frames(2)
	check(pied.is_hidden(), "jet raté : toujours caché")
	check(it.target == null, "le héros, juste devant, ne vise rien")
	# Le délai : un nouveau jet n'est permis qu'une demi-heure de jeu plus tard.
	Botany.forced_roll = 1
	check(not pied.try_spot(main.hero.global_position), "pas de nouvel essai tout de suite")
	main.day_night.advance(Plant.SPOT_RETRY_HOURS + 0.05)
	check(pied.try_spot(main.hero.global_position), "une demi-heure plus tard, repéré")
	check(not pied.is_hidden() and Plants.is_spotted(pied.plant_key), "repéré une fois pour toutes")
	check(Facts.has("repere:pied_de_veuf"), "le fait « repere:pied_de_veuf » est retenu")
	await frames(3)
	check_eq(it.target, pied, "le héros le vise maintenant")
	check(str(pied.interact.get("verb", "")).begins_with("Cueillir sans gants"), "invite « Cueillir sans gants — … »")
	main.queue_free()
	await frames(2)
	_reset()


func test_reperer_en_passant() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	var aub := _plant(main, Vector2i(12, 1))
	check(aub != null and aub.is_hidden(), "l'aubépine est cachée au départ")
	Botany.forced_roll = 1
	await idle_frames(20)
	check(aub.is_hidden(), "le héros est loin : elle le reste")
	await _stand(main, Vector2i(11, 3))
	await idle_frames(30)
	check(not aub.is_hidden(), "en passant près d'elle, le héros la remarque")
	check(str(aub.interact.get("verb", "")).begins_with("Cueillir — "), "elle a son invite")
	check_eq(aub.harvest("fleur"), "", "on cueille ses fleurs")
	check_eq(Inventory.hero().count("aubepine_fleur"), 1, "les fleurs sont dans le sac")
	main.queue_free()
	await frames(2)
	_reset()


func test_les_gants() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	var pied := _plant(main, Vector2i(6, 1))
	Plants.spot(pied.plant_key)
	pied.refresh()
	check(pied.interact.get("danger", false), "sans gants, l'invite est rouge")
	var inv := Inventory.hero()
	inv.add("gants")
	pied.refresh()
	check(not pied.interact.get("danger", false), "avec des gants dans le sac, elle ne l'est plus")
	check(str(pied.interact.get("verb", "")).begins_with("Cueillir — "), "invite ordinaire")
	inv.remove("gants", 1)
	pied.refresh()
	check(pied.interact.get("danger", false), "les gants posés, de nouveau rouge")
	main.queue_free()
	await frames(2)
	_reset()


func test_sauvegarde_du_reperage() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	var aub := _plant(main, Vector2i(12, 1))
	var pied := _plant(main, Vector2i(6, 1))
	Plants.spot(aub.plant_key)
	aub.harvest("fleur")
	var text := JSON.stringify(SaveGame.capture(main))
	Plants.clear()
	check(not Plants.is_spotted(aub.plant_key), "état effacé")
	var back: Dictionary = JSON.parse_string(text)
	Plants.from_dict(back["plants"])
	check(Plants.is_spotted(aub.plant_key), "relu : l'aubépine est repérée")
	check(not Plants.is_spotted(pied.plant_key), "le pied de veuf, non")
	check(not Plants.is_ripe(aub.plant_key, "fleur"), "et ses fleurs sont toujours cueillies")
	check_eq(Plants.to_dict()[Plants.SPOTTED_KEY], [aub.plant_key], "la liste des repérées est écrite à part")
	Plants.from_dict({})
	check(not Plants.is_spotted(aub.plant_key), "sauvegarde plus ancienne : rien de repéré")
	main.queue_free()
	await frames(2)
	_reset()


func test_sur_la_carte_de_l_aberu() -> void:
	var real := MapData.load_file("res://maps/auberge.txt")
	check(real.errors.is_empty(), "la carte de l'Aberu reste valide : %s" % "; ".join(real.errors))
	check_eq(real.plants.get(Vector2i(76, 7)), "aubepine", "l'aubépine pousse à la sortie de la gorge")
	check_eq(real.plants.get(Vector2i(104, 46)), "pied_de_veuf", "le pied de veuf, dans la forêt du sud")
	check(int(real.contents.get(Vector2i(104, 25), {}).get("gants", 0)) >= 1, "des gants dans le coffre du palefrenier")
