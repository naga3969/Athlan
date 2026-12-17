# version 0.1.1
extends TestCase
## Reconnaître les plantes et l'herbier (M4-2, docs/mecaniques/botanique.md § 3) : une plante
## jamais identifiée ne montre que son aspect ; reconnue, elle porte son nom partout, y compris ce
## qu'on a déjà dans le sac ; l'examen use l'exemplaire, réussi ou non ; à force d'en cueillir, on
## la reconnaît ; la connaissance se sauvegarde ; l'onglet Herbier du carnet.

const MAIN := preload("res://scenes/main.tscn")
# Deux muguets, l'un en (3,1), l'autre en (9,1) ; héros en (3,2).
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
9,1 : muguet
6,1 : belladone
"""


func _reset() -> void:
	Facts.clear()
	WorldItems.clear()
	Plants.clear()
	Botany.reset()
	Inventory.reset_hero()


func _monde() -> Node2D:
	var m := MapData.parse(MINI)
	m.id = "test_herbier"
	var main: Node2D = MAIN.instantiate()
	main.map_override = m
	add_child(main)
	return main


func _plant(main: Node2D, cell: Vector2i) -> Plant:
	for n in main.world.get_children():
		if n is Plant and n.cell == cell:
			return n
	return null


func test_fiches_et_savoir_de_depart() -> void:
	_reset()
	check(PlantDB.errors().is_empty(), "les fiches se lisent : %s" % "; ".join(PlantDB.errors()))
	for id in PlantDB.ids():
		var sp := PlantDB.species(id)
		check(not str(sp["aspect"]).is_empty(), "%s a un aspect" % id)
		check(not str(sp["herbarium"]).is_empty(), "%s a sa page d'herbier" % id)
	check_eq(PlantDB.species_of_item("belladone_racine"), {"species": "belladone", "part": "racine"}, "la racine vient de la belladone")
	check(PlantDB.species_of_item("pomme").is_empty(), "une pomme n'est pas une plante cueillie")
	check(Botany.is_known("arnica") and Botany.is_known("millepertuis"), "les plantes du paquetage sont connues")
	check(not Botany.is_known("muguet"), "le muguet ne l'est pas")
	check_eq(ItemDB.name_of("arnica"), "Arnica", "l'arnica du sac porte son nom")
	check_eq(ItemDB.name_of("pomme"), "Pomme", "une pomme reste une pomme")
	check_eq(Botany.count_known(), 2, "deux plantes connues au départ")


func test_inconnue_puis_connue_partout() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	var a := _plant(main, Vector2i(3, 1))
	var b := _plant(main, Vector2i(9, 1))
	check_eq(a.interact.get("verb"), "Cueillir — clochettes blanches", "l'invite ne dit que l'aspect")
	check_eq(a.interact.get("name"), "Clochettes blanches", "la boîte aussi")
	check_eq(a.harvest("fleur"), "", "on cueille sans savoir ce que c'est")
	var inv := Inventory.hero()
	check_eq(inv.count("muguet_fleur"), 1, "les fleurs sont dans le sac")
	check_eq(ItemDB.name_of("muguet_fleur"), "Fleur inconnue (clochettes blanches)", "nom d'un exemplaire inconnu")
	check_eq(ItemDB.name_of("belladone_racine"), "Racine inconnue (clochettes pourpres)", "selon la partie")
	check(Botany.learn("muguet"), "on reconnaît le muguet")
	check(not Botany.learn("muguet"), "une seule fois")
	check(Facts.has("reconnu:muguet"), "le fait « reconnu:muguet » est retenu")
	check_eq(ItemDB.name_of("muguet_fleur"), "Fleurs de muguet", "ce qu'on porte déjà prend son nom")
	await frames(2)
	a.refresh()
	b.refresh()
	check_eq(a.interact.get("verb"), "Cueillir — Muguet", "la plante cueillie porte son nom")
	check_eq(b.interact.get("verb"), "Cueillir — Muguet", "l'autre muguet aussi, sans l'avoir touché")
	check(str(_plant(main, Vector2i(6, 1)).interact.get("verb")).ends_with("clochettes pourpres"), "la belladone reste inconnue")
	main.queue_free()
	await frames(2)
	_reset()


func test_l_examen_use_l_exemplaire() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	var inv := Inventory.hero()
	inv.add("muguet_fleur", 3)
	check_eq(Botany.chance("muguet"), 30, "muguet : compétence 30, difficulté 0")
	check_eq(Botany.chance("belladone"), 0, "belladone : difficulté 3, aucune chance au départ")
	var screen: InventoryScreen = main.inventory_screen
	screen.open()
	for i in screen.rows.size():
		if ItemState.base(screen.rows[i]["id"]) == "muguet_fleur":
			screen.selected = i
	check_eq(screen.primary_verb(), "Examiner", "dans le sac : E Examiner")
	Botany.forced_roll = 100
	screen.do_primary()
	check_eq(inv.count("muguet_fleur"), 2, "raté : l'exemplaire est usé quand même")
	check(not Botany.is_known("muguet"), "et le muguet reste inconnu")
	check(screen.message.contains("sans la reconnaître"), "le sac le dit : « %s »" % screen.message)
	Botany.forced_roll = 30
	for i in screen.rows.size():
		if ItemState.base(screen.rows[i]["id"]) == "muguet_fleur":
			screen.selected = i
	screen.do_primary()
	check_eq(inv.count("muguet_fleur"), 1, "réussi : l'exemplaire est usé aussi")
	check(Botany.is_known("muguet"), "le muguet est reconnu")
	check(screen.message.contains("du muguet"), "le sac le dit : « %s »" % screen.message)
	for i in screen.rows.size():
		if ItemState.base(screen.rows[i]["id"]) == "muguet_fleur":
			screen.selected = i
	check(screen.primary_verb() != "Examiner", "une plante connue ne s'examine plus")
	check(not Botany.examine("muguet_fleur", inv)["ok"], "ni par le code")
	check_eq(inv.count("muguet_fleur"), 1, "et rien n'est usé")
	check(not Botany.examine("belladone_fruit", inv)["ok"], "sans exemplaire, pas d'examen")
	screen.close()
	main.queue_free()
	await frames(2)
	_reset()


func test_a_force_d_en_cueillir() -> void:
	_reset()
	var said := ""
	for i in 14:
		said += Botany.note_harvest("muguet")
	check_eq(said, "", "quatorze cueillettes : rien de reconnu")
	check_eq(Botany.harvests("muguet"), 14, "quatorze cueillettes comptées")
	check_eq(Botany.chance("muguet"), 50, "la difficulté a baissé de deux points")
	check(not Botany.is_known("muguet"), "toujours inconnu")
	var t := Botany.note_harvest("muguet")
	check(Botany.is_known("muguet"), "à la quinzième, on le reconnaît")
	check(t.contains("du muguet"), "et on le dit : « %s »" % t)
	_reset()


func test_la_connaissance_se_sauvegarde() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	Botany.learn("belladone")
	Botany.note_harvest("muguet")
	var text := JSON.stringify(SaveGame.capture(main))
	Botany.reset()
	check(not Botany.is_known("belladone"), "état effacé")
	var back: Dictionary = JSON.parse_string(text)
	SaveGame.restore_state(back)
	check(Botany.is_known("belladone"), "relu : la belladone est connue")
	check(Botany.is_known("arnica"), "les plantes du départ aussi")
	check_eq(Botany.harvests("muguet"), 1, "les cueillettes sont comptées")
	back.erase("botany")
	SaveGame.restore_state(back)
	check(not Botany.is_known("belladone"), "sauvegarde plus ancienne : seulement les plantes du départ")
	check(Botany.is_known("millepertuis"), "dont le millepertuis")
	main.queue_free()
	await frames(2)
	_reset()


func test_l_onglet_herbier() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	var j: QuestJournal = main.journal
	j.open()
	j.set_tab(QuestJournal.TABS.find("herbier"))
	check_eq(j.rows.size(), 2, "deux pages au départ")
	check_eq(j.selected_plant(), "arnica", "rangées par nom : l'arnica d'abord")
	Botany.learn("belladone")
	j.set_tab(QuestJournal.TABS.find("herbier"))
	check_eq(j.rows.size(), 3, "une page de plus")
	check_eq(j.selected_plant(), "arnica", "l'arnica, puis la belladone")
	j.move_selection(1)
	check_eq(j.selected_plant(), "belladone", "on tourne la page")
	check_eq(j.selected_id(), "", "une page d'herbier n'est pas une quête")
	check(not j.can_track() and j.hide_verb().is_empty(), "ni Suivre, ni Masquer")
	await idle_frames(2)
	j.close()
	main.queue_free()
	await frames(2)
	_reset()
