# version 0.2.0
extends TestCase
## Première petite quête (M3-8) : « Le fer de la jument », jouée de bout en bout par le code
## (le palefrenier la donne, le repère suit le forgeron, le forgeron permet de se servir dans son
## coffre, le fer est rapporté contre un denier) ; la permission `~ permets`, limitée à l'objet et
## au nombre dits (Q28, option b, M3-10) ; le raccourci d'un fer déjà dans le sac.

const CHEST := Vector2i(75, 30)


func _reset() -> void:
	Facts.clear()
	Quests.reset_defs()
	Quests.clear()
	Waypoint.clear()
	WorldItems.clear()
	Inventory.set_hero(null)


## Fait défiler les répliques jusqu'à la prochaine question (ou la fin) et la rend.
func _until_choices(d: Dialogue, st: Dictionary) -> Dictionary:
	while st["kind"] == "line":
		st = d.step()
	return st


## Indice de la réponse qui commence par `start`, -1 si elle n'est pas proposée.
func _option(st: Dictionary, start: String) -> int:
	if st["kind"] != "choices":
		return -1
	for i in st["options"].size():
		if str(st["options"][i]).begins_with(start):
			return i
	return -1


func _chest(main: Node2D) -> Prop:
	for n in main.world.find_children("*", "Prop", true, false):
		if n.container_key == WorldItems.key("auberge", CHEST):
			return n
	return null


func test_permets() -> void:
	_reset()
	var d := Dialogue.parse("== debut\n~ permets auberge 75,30 fer_a_cheval\n~ permets auberge 75,30 fer_a_cheval 1\nForgeron : Sers-toi.\n")
	check(d.errors.is_empty(), "« ~ permets carte x,y objet [N] » lu (%s)" % ", ".join(d.errors))
	for bad in ["~ permets auberge", "~ permets auberge 78 30", "~ permets 75,30", "~ permets auberge 75,30",
			"~ permets auberge 75,30 licorne 1", "~ permets auberge 75,30 fer_a_cheval 0"]:
		check(not Dialogue.parse("== debut\n%s\n" % bad).errors.is_empty(), "mal écrit, signalé : %s" % bad)
	var m := MapData.load_file("res://maps/auberge.txt")
	WorldItems.seed(m)
	var k := WorldItems.key("auberge", CHEST)
	check_eq(WorldItems.container_owner(k), "forgeron", "le coffre de la forge est au forgeron")
	check_eq(int(WorldItems.container(k).get("fer_a_cheval", 0)), 3, "trois fers d'avance")
	check(WorldItems.is_theft(k, "fer_a_cheval"), "avant : prendre un fer, c'est voler")
	d.start()
	d.step()
	check(WorldItems.permitted(k) and Facts.has("permis:" + k + ":fer_a_cheval"), "le forgeron permet : fait retenu")
	check_eq(WorldItems.allowance(k, "fer_a_cheval"), 2, "deux permissions d'un fer s'ajoutent")
	check(not WorldItems.is_theft(k, "fer_a_cheval"), "un fer se prend sans voler")
	check(WorldItems.is_theft(k, "minerai_fer"), "le minerai, lui, se vole toujours (Q28 b)")
	check_eq(WorldItems.container_owner(k), "forgeron", "le coffre reste le sien")
	# La permission est gardée par la sauvegarde.
	var saved := WorldItems.to_dict()
	check_eq(WorldItems.use_allowance(k, "fer_a_cheval", 5), 2, "on n'use que ce qui est permis")
	check(not WorldItems.permitted(k) and WorldItems.is_theft(k, "fer_a_cheval"), "permission épuisée : le fer suivant se vole")
	WorldItems.from_dict(saved)
	check_eq(WorldItems.allowance(k, "fer_a_cheval"), 2, "permission relue d'une sauvegarde")
	_reset()


func test_le_fer_de_la_jument_en_jeu() -> void:
	_reset()
	var main: Node2D = preload("res://scenes/main.tscn").instantiate()
	main.map_override = MapData.load_file("res://maps/auberge.txt")
	add_child(main)
	await frames(2)
	var j: QuestJournal = main.journal
	Quests.clear()  # la quête des pommes a pu commencer à l'apparition du héros
	Facts.clear()
	main.hero.position = main.map.cell_to_feet(Vector2i(104, 29))
	var inv := Inventory.hero()
	var q := Quest.load_file("res://quetes/fer_jument.txt")
	check(q.errors.is_empty(), "fer_jument.txt valide (%s)" % ", ".join(q.errors))
	# 1. Le palefrenier donne la quête.
	var pal := Dialogue.load_file("res://dialogues/palefrenier.txt")
	var forge := Dialogue.load_file("res://dialogues/forgeron.txt")
	check(pal.errors.is_empty() and forge.errors.is_empty(), "dialogues valides (%s)" % ", ".join(pal.errors + forge.errors))
	pal.start()
	var st := _until_choices(pal, pal.step())
	var i := _option(st, "Et la jument")
	check(i >= 0, "le palefrenier parle de la jument")
	check_eq(_option(st, "Voilà un fer"), -1, "rien à rendre encore")
	st = _until_choices(pal, pal.choose(i))
	check(not Quests.states.has("fer_jument"), "« Pas maintenant » reste possible : pas encore commencée")
	pal.choose(_option(st, "J'y vais"))
	check(Quests.running("fer_jument"), "« J'y vais » : la quête commence (~ quete)")
	j.tend()
	check_eq(Quests.state("fer_jument")["stage"], "forgeron", "première étape : trouver le forgeron")
	check_eq(Quests.tracked, "fer_jument", "suivie")
	var notice: ExchangeNotice = main.interaction.notice
	check(notice.lines.any(func(l: Dictionary) -> bool: return l["change"].get("head", "") == "Nouvelle quête"), "notification « Nouvelle quête »")
	# 2. Le repère suit le forgeron, à la forge comme à l'auberge.
	Townsfolk.place("smith", "auberge", Vector2i(73, 31))
	Quests.sync_waypoint()
	check_eq([Waypoint.map_id, Waypoint.cell, Waypoint.radius], ["auberge", Vector2i(73, 31), 0], "repère sur le forgeron, à sa forge")
	Townsfolk.place("smith", "auberge_salle", Vector2i(8, 3))
	Quests.sync_waypoint()
	check_eq([Waypoint.map_id, Waypoint.cell], ["auberge_salle", Vector2i(8, 3)], "il est allé manger : le repère le suit dans la salle")
	# 3. Avant sa permission, son coffre se vole.
	var chest := _chest(main)
	check(chest != null, "le coffre de la forge est sur la carte")
	if chest == null:
		main.queue_free()
		await frames(1)
		_reset()
		return
	chest.refresh_owner()
	check(chest.interact.get("danger", false) and chest.owner_name == "forgeron", "avant : invite rouge, « Voler »")
	# 4. Le forgeron permet de se servir.
	forge.start()
	st = _until_choices(forge, forge.step())
	i = _option(st, "La jument de l'Aberu")
	check(i >= 0, "on peut lui parler de la jument")
	var s2 := _until_choices(forge, forge.choose(i))
	check(Facts.has("fer_permis") and WorldItems.permitted(chest.container_key), "le forgeron permet de se servir dans son coffre")
	check_eq(_option(s2, "La jument de l'Aberu"), -1, "il ne le répète pas")
	j.tend()
	check_eq(Quests.state("fer_jument")["stage"], "coffre", "étape : le coffre")
	check(not Waypoint.active(), "pas de repère : le texte suffit (Q27)")
	# 5. Prendre un fer dans le coffre, sans voler.
	main.hero.position = main.map.cell_to_feet(CHEST + Vector2i(0, 1))
	main.hero.sprite.direction = "up"
	await frames(3)
	check(not chest.interact.get("danger", false), "l'invite n'est plus rouge")
	main.interaction.activate(chest)
	var cs: ContainerScreen = main.container_screen
	check(cs.is_open and cs.owner_name == "forgeron", "le coffre s'ouvre ; il reste au forgeron")
	cs.selected[ContainerScreen.CHEST] = cs.rows[ContainerScreen.CHEST].map(func(r: Dictionary) -> String: return r["id"]).find("fer_a_cheval")
	check_eq(cs.primary_verb(), "Prendre", "sur les fers : « Prendre »")
	check_eq(ContainerScreen.permit_label(1, 3), "1 permis", "la ligne dit « 1 permis »")
	check(cs.take_all_steals(), "« Tout prendre » volerait : « Tout voler »")
	check_eq(cs.take("fer_a_cheval", 1), 1, "on prend un fer")
	check(cs.message.begins_with("Tu prends"), "« Tu prends », pas « Tu voles »")
	check(not Facts.has("vole:forgeron"), "ce n'est pas un vol")
	# Un fer de plus, ou le minerai : c'est voler (Q28, option b).
	check_eq(cs.primary_verb(), "Voler", "le fer suivant n'est plus permis : « Voler »")
	check_eq(cs.take("fer_a_cheval", 1), 1, "on en prend un second")
	check(cs.message.begins_with("Tu voles") and Facts.has("vole:forgeron"), "le second est volé")
	check_eq(cs.deposit("fer_a_cheval", 1), 1, "on le repose (le vol reste retenu)")
	cs.close()
	chest.refresh_owner()
	check(chest.interact.get("danger", false), "plus rien de permis : l'invite redevient rouge")
	j.tend()
	check_eq(Quests.state("fer_jument")["stage"], "rapporter", "fer en poche : le rapporter")
	Townsfolk.place("stableboy", "auberge", Vector2i(102, 27))
	Quests.sync_waypoint()
	check_eq([Waypoint.map_id, Waypoint.cell], ["auberge", Vector2i(102, 27)], "repère sur le palefrenier")
	# 6. Le palefrenier prend le fer et paie la course.
	var purse := inv.purse
	pal.start()
	st = _until_choices(pal, pal.step())
	i = _option(st, "Voilà un fer")
	check(i >= 0, "on peut lui donner le fer")
	check_eq(_option(st, "Et la jument"), -1, "il ne redonne pas la quête")
	_until_choices(pal, pal.choose(i))
	check(Facts.has("fer_rapporte") and not inv.has("fer_a_cheval"), "le fer est donné")
	check_eq(inv.purse - purse, Money.unit_value("denier"), "un denier reçu")
	j.tend()
	check_eq(Quests.state("fer_jument")["status"], "reussie", "quête réussie")
	check(not Waypoint.active(), "plus de repère")
	check_eq(Quests.state("fer_jument")["history"], ["forgeron", "coffre", "rapporter"], "le carnet garde les trois pages")
	Townsfolk.clear()
	main.queue_free()
	await frames(1)
	_reset()


func test_un_fer_deja_en_poche() -> void:
	_reset()
	Quests.here_map = ""
	Inventory.set_hero(Inventory.new())
	Inventory.hero().add("fer_a_cheval", 1)
	Quests.start("fer_jument")
	check_eq(Quests.state("fer_jument")["stage"], "rapporter", "un fer déjà dans le sac : on file chez le palefrenier")
	Inventory.hero().remove("fer_a_cheval", 1)
	Quests.update()
	check_eq(Quests.state("fer_jument")["stage"], "coffre", "fer perdu en route : retour au coffre")
	_reset()
