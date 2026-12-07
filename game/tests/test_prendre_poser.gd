# version 0.1.0
extends TestCase
## Prendre et poser (M3-3) : fenêtre du coffre (prendre, déposer, tout prendre, charge), objets au
## sol (ramasser, jeter, retrouvés après rechargement de la carte), ce qui appartient à quelqu'un
## (invite rouge, « Voler », faits retenus).

const MAIN := preload("res://scenes/main.tscn")
# Coffre en (3,1) à personne, coffre du palefrenier en (6,1), coffre plein de minerai en (9,1) ;
# héros en (3,2) ; une pomme au sol en (1,3) ; la faucille du jardinier en (5,3).
const MINI := """
[terrain]
::::::::::::
::::::::::::
::::::::::::
::::::::::::
::::::::::::
[objets]
............
...x..x..x..
...@........
............
............
[contenus]
3,1 : pain_seigle 2, chandelle
6,1 : corde, cuir
9,1 : minerai_fer 20
[au_sol]
1,3 : pomme
5,3 : faucille
[proprietaires]
6,1 : palefrenier
5,3 : jardinier
"""


func _action(a: String) -> InputEventAction:
	var e := InputEventAction.new()
	e.action = a
	e.pressed = true
	return e


func _monde() -> Node2D:
	var m := MapData.parse(MINI)
	m.id = "test_prendre"
	var main: Node2D = MAIN.instantiate()
	main.map_override = m
	add_child(main)
	return main


func _reset() -> void:
	Facts.clear()
	WorldItems.clear()
	Inventory.reset_hero()


func _ground_nodes(main: Node2D) -> Array:
	var out := []
	for n in main.world.get_children():
		if n is GroundItem and not n.is_queued_for_deletion():
			out.append(n)
	return out


func _ground_node(main: Node2D, id: String) -> GroundItem:
	for n in _ground_nodes(main):
		if n.pile["id"] == id:
			return n
	return null


## Place le héros sur une case, tourné vers le haut, et laisse l'interaction choisir sa cible.
func _stand(main: Node2D, cell: Vector2i, face := "up") -> void:
	main.hero.position = main.map.cell_to_feet(cell)
	main.hero.sprite.direction = face
	await frames(3)


func test_prendre_puis_redeposer() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	var inv := Inventory.hero()
	var bread := inv.count("pain_seigle")
	var it: Interaction = main.interaction
	main.hero.sprite.direction = "up"
	await frames(3)
	it._unhandled_input(_action("interact"))
	var cs: ContainerScreen = main.container_screen
	check(cs.is_open, "E sur le coffre ouvre sa fenêtre")
	check(main.hero.frozen and main.day_night.paused, "le héros est figé, le temps arrêté")
	check_eq(cs.rows[ContainerScreen.CHEST].size(), 2, "deux lignes dans le coffre")
	check_eq(cs.primary_verb(), "Prendre", "à personne : « Prendre »")
	var k: String = cs.key
	check_eq(cs.take("pain_seigle", 1), 1, "on prend un pain")
	check_eq(inv.count("pain_seigle"), bread + 1, "il est dans le sac")
	check_eq(int(WorldItems.container(k).get("pain_seigle", 0)), 1, "il en reste un dans le coffre")
	check(cs.message.begins_with("Tu prends"), "un message le dit")
	check_eq(cs.deposit("pain_seigle", 1), 1, "on le redépose")
	check_eq(inv.count("pain_seigle"), bread, "le sac est revenu comme avant")
	check_eq(int(WorldItems.container(k).get("pain_seigle", 0)), 2, "le coffre aussi")
	check_eq(cs.deposit("lettre_cachetee", 1), 0, "un objet de quête ne se dépose pas")
	cs.deposit("pomme", 2)
	check_eq(int(WorldItems.container(k).get("pomme", 0)), 2, "on peut déposer ce qu'on porte")
	check_eq(cs.take_all(), 5, "Tout prendre vide le coffre")
	check(WorldItems.container(k).is_empty(), "le coffre est vide")
	check(not Facts.has("vole:" + k), "prendre dans un coffre à personne n'est pas voler")
	cs._input(_action("inventory"))
	check(not cs.is_open, "Tab referme la fenêtre")
	check(not main.hero.frozen and not main.day_night.paused, "le héros repart, le temps aussi")
	main.queue_free()
	await frames(2)
	# Le coffre vidé reste vide quand la carte est rechargée (elle n'est semée qu'une fois).
	var again := _monde()
	await frames(3)
	check(WorldItems.container(k).is_empty(), "carte rechargée : le coffre est toujours vide")
	again.queue_free()
	await frames(2)
	_reset()


func test_trop_lourd() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	await _stand(main, Vector2i(9, 2))
	main.interaction._unhandled_input(_action("interact"))
	var cs: ContainerScreen = main.container_screen
	check(cs.is_open, "le coffre à minerai s'ouvre")
	var got := cs.take_all()
	var inv := Inventory.hero()
	check(got > 0 and got < 20, "on n'emporte qu'une partie du minerai (%d)" % got)
	check(not inv.can_pick_up(), "jusqu'à être bien trop chargé")
	check_eq(int(WorldItems.container(cs.key).get("minerai_fer", 0)), 20 - got, "le reste est resté dans le coffre")
	check(cs.message.contains("trop lourd"), "un message le dit")
	check_eq(cs.take("minerai_fer", 1), 0, "plus rien ne vient")
	cs.close()
	main.queue_free()
	await frames(2)
	_reset()


func test_objet_jete_puis_ramasse() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	var inv := Inventory.hero()
	var apples := inv.count("pomme")
	check(_ground_node(main, "pomme") != null, "la pomme de la carte est posée au sol")
	# Jeter depuis l'écran d'inventaire : la pomme se pose aux pieds du héros.
	var scr: InventoryScreen = main.inventory_screen
	scr.open()
	scr.set_tab(scr.tabs.find("nourriture"))
	var row := -1
	for i in scr.rows.size():
		if scr.rows[i]["id"] == "pomme":
			row = i
	scr.move_selection(row)
	check_eq(scr.selected_id(), "pomme", "la pomme est choisie")
	scr.do_drop()
	scr.do_drop()
	scr.close()
	check_eq(inv.count("pomme"), apples - 2, "deux pommes de moins dans le sac")
	var here: Vector2i = main.hero_cell()
	var piles := []
	for p: Dictionary in WorldItems.ground("test_prendre"):
		if p["cell"] == here:
			piles.append(p)
	check_eq(piles.size(), 1, "une seule pile aux pieds du héros")
	check_eq(int(piles[0]["count"]) if piles.size() == 1 else 0, 2, "de deux pommes")
	check_eq(_ground_nodes(main).size(), 3, "trois piles au sol : la pomme, la faucille, les pommes jetées")
	main.queue_free()
	await frames(2)
	# Carte rechargée (on est entré dans un bâtiment et ressorti) : les pommes sont toujours là.
	var again := _monde()
	await frames(3)
	check_eq(_ground_nodes(again).size(), 3, "après rechargement, les trois piles sont là")
	var mine: GroundItem = null
	for n in _ground_nodes(again):
		if n.pile["cell"] == here:
			mine = n
	check(mine != null, "les pommes jetées sont à leur place")
	check_eq(mine.interact["verb"], "Ramasser", "invite « Ramasser »")
	check(not mine.interact.get("danger", false), "pas en rouge : elles sont au héros")
	# On les ramasse avec E.
	await _stand(again, here + Vector2i(0, 1))
	check_eq(again.interaction.target, mine, "face aux pommes, elles sont la cible")
	again.interaction._unhandled_input(_action("interact"))
	check_eq(inv.count("pomme"), apples, "les deux pommes sont revenues dans le sac")
	check(not again.interaction.box.visible, "ramasser n'ouvre pas de boîte")
	await frames(2)
	check_eq(_ground_nodes(again).size(), 2, "la pile a disparu du sol")
	check_eq(WorldItems.ground("test_prendre").size(), 2, "et de l'état du monde")
	again.queue_free()
	await frames(2)
	_reset()


func test_vol_retenu() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	var it: Interaction = main.interaction
	await _stand(main, Vector2i(6, 2))
	check(it.target is Prop and it.target.owner_name == "palefrenier", "le coffre du palefrenier est la cible")
	check(it.prompt.danger, "son invite est en rouge")
	it._unhandled_input(_action("interact"))
	var cs: ContainerScreen = main.container_screen
	check(cs.is_open, "sa fenêtre s'ouvre")
	check_eq(cs.primary_verb(), "Voler", "on ne prend pas : on vole")
	check(not Facts.has("vole:palefrenier"), "ouvrir n'est pas encore voler")
	cs.set_column(ContainerScreen.BAG)
	cs.deposit("pomme", 1)
	check(not Facts.has("vole:palefrenier"), "déposer n'est pas voler")
	cs.set_column(ContainerScreen.CHEST)
	cs.take("corde", 1)
	check(Facts.has("vole:palefrenier"), "le vol est retenu (vole:palefrenier)")
	check(Facts.has("vole:test_prendre:6,1"), "et l'endroit (vole:carte:x,y)")
	check(cs.message.begins_with("Tu voles"), "le message dit « voles »")
	cs.close()
	# La faucille du jardinier, au sol.
	var sickle := _ground_node(main, "faucille")
	check_eq(sickle.interact["verb"], "Voler", "la faucille du jardinier : « Voler »")
	check(sickle.interact.get("danger", false), "en rouge")
	await _stand(main, Vector2i(5, 4))
	check_eq(it.target, sickle, "face à la faucille, elle est la cible")
	it._unhandled_input(_action("interact"))
	check(Inventory.hero().count("faucille") >= 1, "elle est dans le sac")
	check(Facts.has("vole:jardinier"), "le vol est retenu (vole:jardinier)")
	# La pomme à personne : ramasser n'est pas voler.
	await frames(2)
	await _stand(main, Vector2i(1, 4))
	it._unhandled_input(_action("interact"))
	check(not Facts.has("vole:test_prendre:1,3"), "ramasser une pomme à personne n'est pas voler")
	main.queue_free()
	await frames(2)
	_reset()


func test_inventaire_ferme_pendant_le_coffre() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	main.hero.sprite.direction = "up"
	await frames(3)
	main.interaction._unhandled_input(_action("interact"))
	check(main.container_screen.is_open, "le coffre est ouvert")
	check(not main.inventory_screen._may_open(), "le sac ne s'ouvre pas par-dessus")
	main.container_screen.close()
	check(main.inventory_screen._may_open(), "il s'ouvre de nouveau une fois le coffre fermé")
	main.queue_free()
	await frames(2)
	_reset()
