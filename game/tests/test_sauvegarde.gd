# version 0.1.0
extends TestCase
## Sauvegarde (M3-5) : aller-retour complet (sauvegarder, tout changer, recharger : tout est
## revenu), sauvegarde automatique au passage d'une porte, refus propre d'un fichier illisible,
## menu Échap.

const MAIN := preload("res://scenes/main.tscn")
const SLOT := "user://test_sauvegarde.json"
const AUTO := "user://test_sauvegarde_auto.json"
const CHEST := "auberge:104,25"


func _reset() -> void:
	Facts.clear()
	WorldItems.clear()
	Inventory.reset_hero()
	Townsfolk.reset_schedules()
	Townsfolk.hold = true  # les PNJ restent où on les met
	SaveGame.slot_path = SLOT
	SaveGame.auto_path = AUTO
	for p in [SLOT, AUTO]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


func _end(main: Node) -> void:
	main.queue_free()
	await frames(2)
	_reset()
	Townsfolk.hold = false
	SaveGame.slot_path = "user://essai_sauvegarde.json"  # comme run_tests.gd
	SaveGame.auto_path = "user://essai_sauvegarde_auto.json"


func _action(a: String) -> InputEventAction:
	var e := InputEventAction.new()
	e.action = a
	e.pressed = true
	return e


func _monde() -> Node2D:
	var main: Node2D = MAIN.instantiate()
	add_child(main)
	await frames(3)
	main.debug_menu.set_time_speed(0.0)
	return main


func _ground_ids(map_id: String) -> PackedStringArray:
	var out := PackedStringArray()
	for p: Dictionary in WorldItems.ground(map_id):
		out.append("%s×%d@%d,%d" % [p["id"], p["count"], p["cell"].x, p["cell"].y])
	out.sort()
	return out


func test_aller_retour() -> void:
	_reset()
	var main := await _monde()
	var inv := Inventory.hero()
	# Un état de partie bien à nous.
	main.day_night.day = 3
	main.day_night.set_hour(9.5)
	main.hero.position = Vector2(1480, 470)
	main.hero.sprite.direction = "left"
	Facts.remember("a_parle_aubergiste")
	inv.add("corde", 2)
	inv.purse = Money.parse("2 obs 1 denier")
	inv.unequip("main")
	WorldItems.take_from_container(CHEST, "cuir", 2)
	main.drop_at_hero("pomme")
	Townsfolk.place("innkeeper", "auberge", Vector2i(100, 30), 9.5)
	var npc_before: Dictionary = Townsfolk.to_dict()
	var inv_before := inv.to_dict()
	var ground_before := _ground_ids("auberge")
	check_eq(main.save_game(), "", "la partie se sauvegarde")
	check(FileAccess.file_exists(SLOT), "le fichier est écrit")
	# Tout change : faits, sac, coffre, sol, heure, carte (par une porte : sauvegarde auto).
	Facts.clear()
	Facts.remember("autre_chose")
	Inventory.reset_hero()
	Inventory.hero().add("minerai_fer", 3)
	WorldItems.put_in_container(CHEST, "truite", 1)
	main.drop_at_hero("pain_seigle")
	main.day_night.day = 5
	main.day_night.set_hour(21.0)
	Townsfolk.place("innkeeper", "auberge_salle", Vector2i(3, 3), 21.0)
	await main.go_through(main.door_at(Vector2i(91, 24)))
	check_eq(main.map.id, "auberge_salle", "on est passé dans la salle")
	check(FileAccess.file_exists(AUTO), "passer la porte a fait une sauvegarde automatique")
	check(SaveGame.summary(AUTO).begins_with("Jour 5 — 21 h"), "son résumé dit le jour et l'heure (%s)" % SaveGame.summary(AUTO))
	# Retour à la sauvegarde.
	check_eq(main.load_game(), "", "la sauvegarde se recharge")
	await frames(3)
	check_eq(main.map.id, "auberge", "de retour sur la carte de l'auberge")
	check(main.hero.position.distance_to(Vector2(1480, 470)) < 0.5, "le héros est à sa place (%s)" % main.hero.position)
	check_eq(main.hero.sprite.direction, "left", "il regarde du même côté")
	check_eq(main.day_night.day, 3, "le jour est revenu")
	check(absf(main.day_night.hour - 9.5) < 0.01, "l'heure aussi (%.2f)" % main.day_night.hour)
	check(Facts.has("a_parle_aubergiste") and not Facts.has("autre_chose"), "les faits sont ceux de la sauvegarde")
	var inv2 := Inventory.hero()
	check_eq(inv2.to_dict(), inv_before, "l'inventaire est revenu tel quel (sacs, équipement, bourse)")
	check_eq(inv2.purse, Money.parse("2 obs 1 denier"), "la bourse aussi")
	check_eq(int(WorldItems.container(CHEST).get("cuir", 0)), 0, "le cuir pris dans le coffre n'y est pas revenu")
	check_eq(int(WorldItems.container(CHEST).get("truite", 0)), 0, "la truite déposée après n'y est plus")
	check_eq(_ground_ids("auberge"), ground_before, "les objets au sol sont ceux de la sauvegarde")
	var shown := 0
	for n in main.world.get_children():
		if n is GroundItem and n.pile["id"] == "pomme" and not n.is_queued_for_deletion():
			shown += 1
	check(shown >= 1, "la pomme jetée est dessinée au sol")
	check_eq(Townsfolk.to_dict().get("innkeeper"), npc_before.get("innkeeper"), "l'aubergiste est revenu où il était")
	check(main.town.npcs.has("innkeeper"), "et il est sur la carte")
	check(not main.hero.frozen and not main.day_night.paused, "la partie reprend")
	await _end(main)


func test_sauvegarde_illisible_refusee() -> void:
	_reset()
	var main := await _monde()
	Facts.remember("intact")
	var pos: Vector2 = main.hero.position
	var cases := {
		"pas du JSON {": "abîmé",
		"[1, 2, 3]": "abîmé",
		JSON.stringify({"game": "autre", "format": 1}): "pas une partie d'Athlan",
		JSON.stringify({"game": "athlan", "format": 99}): "plus récente",
		JSON.stringify({"game": "athlan", "format": 1, "map": "auberge"}): "il manque",
		JSON.stringify({"game": "athlan", "format": 1, "map": "../secret", "hero": {}, "day": 1, "hour": 1,
			"facts": [], "npcs": {}, "inventory": {}, "world": {}}): "n'existe plus",
	}
	for text: String in cases:
		var f := FileAccess.open(SLOT, FileAccess.WRITE)
		f.store_string(text)
		f.close()
		var err: String = main.load_game()
		check(err.contains(cases[text]), "« %s » est refusé : %s" % [text.left(30), err])
	check(Facts.has("intact"), "la partie en cours n'a pas changé")
	check_eq(main.hero.position, pos, "le héros n'a pas bougé")
	DirAccess.remove_absolute(SLOT)
	check_eq(main.load_game(), "Aucune sauvegarde.", "sans fichier : « Aucune sauvegarde. »")
	# Un objet qui n'existe plus est laissé de côté, le reste se charge.
	check_eq(main.save_game(), "", "sauvegarde")
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SLOT))
	d["inventory"]["main"]["objet_disparu"] = 2
	var f2 := FileAccess.open(SLOT, FileAccess.WRITE)
	f2.store_string(JSON.stringify(d))
	f2.close()
	check_eq(main.load_game(), "", "un objet inconnu n'empêche pas de charger")
	await frames(2)
	check(not Inventory.hero().main.has("objet_disparu"), "il est laissé de côté")
	await _end(main)


func test_menu_echap() -> void:
	_reset()
	var main := await _monde()
	var pm: PauseMenu = main.pause_menu
	pm._unhandled_input(_action("ui_cancel"))
	check(pm.is_open, "Échap ouvre le menu")
	check(main.hero.frozen and main.day_night.paused, "le temps s'arrête, le héros aussi")
	check_eq(pm.row_note(PauseMenu.LOAD), "aucune", "pas encore de sauvegarde")
	check(pm.entries.has(PauseMenu.QUIT), "« Quitter » est là (hors web)")
	pm.select(pm.entries.find(PauseMenu.SAVE))
	pm.activate()
	check(FileAccess.file_exists(SLOT), "« Sauvegarder » écrit le fichier")
	check_eq(pm.message, "Partie sauvegardée.", "le menu le dit")
	check(pm.row_note(PauseMenu.LOAD).begins_with("Jour "), "« Charger » montre le moment sauvegardé")
	pm.do_load(SaveGame.auto_path)
	check(pm.is_open and pm.message_is_error, "charger une sauvegarde auto absente : refusé, le menu reste")
	pm._input(_action("ui_cancel"))
	check(not pm.is_open, "Échap referme le menu")
	check(not main.hero.frozen and not main.day_night.paused, "la partie reprend")
	# Échap dans l'inventaire le ferme, sans ouvrir le menu.
	main.inventory_screen.open()
	pm._unhandled_input(_action("ui_cancel"))
	check(not pm.is_open, "inventaire ouvert : Échap n'ouvre pas le menu")
	main.inventory_screen.close()
	# Charger depuis le menu.
	main.hero.position += Vector2(48, 0)
	Facts.remember("apres_sauvegarde")
	pm.open()
	pm.select(pm.entries.find(PauseMenu.LOAD))
	pm.activate()
	await frames(3)
	check(not Facts.has("apres_sauvegarde"), "« Charger » remet la partie sauvegardée")
	check(main.pause_menu != pm and not main.pause_menu.is_open, "le menu est fermé après le chargement")
	await _end(main)
